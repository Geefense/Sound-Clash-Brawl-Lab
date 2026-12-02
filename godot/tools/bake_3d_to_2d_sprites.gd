extends SceneTree
## Bakes the rigged Feedback GLB (feedback_rigged_v2.glb) into crisp, flat-shaded,
## ink-outlined 2D fighting-game sprites, without a GPU.
##
## Why software: this authoring container has no GL/Vulkan driver (no libGL, no libvulkan,
## no X server, no package repos), so a SubViewport in --headless produces blank pixels.
## The baker therefore does exactly what the GPU would: it samples the embedded clips at
## stepped keys, skins the mesh with the 28-bone Mixamo skeleton, projects it through a
## fixed fight-angle camera, and rasterises flat cel bands + a dark ink silhouette into a
## transparent RGBA image. Pixel output is CPU-only and reproducible.
##
## Usage:
##   godot --headless --path . -s tools/bake_3d_to_2d_sprites.gd
##   godot --headless --path . -s tools/bake_3d_to_2d_sprites.gd -- --only=Idle_10 --keys=1
##
## Outputs: assets/sprites/feedback_baked/<Clip>_<n>.png + qa/feedback_baked_measure.json

const GLB_PATH := "res://qa/_bake_input/feedback_rigged_v2.glb"
const OUT_DIR := "res://assets/sprites/feedback_baked"
const MEASURE_PATH := "res://qa/feedback_baked_measure.json"

# --- canvas / camera (one fixed camera for every frame: shared world->pixel scale) -----------
const FRAME_W := 512
const FRAME_H := 768
const SUPER := 2                       # supersample factor, box-downsampled at the end
# Long lens from far back: near-orthographic like a 2.5D fighting game, so a step toward
# camera barely changes screen height and the soles never appear to sink into the sand.
const CAM_FOV := 12.0
const CAM_EYE := Vector3(0.0, 1.05, 10.2)
const CAM_LOOK := Vector3(0.0, 0.86, 0.0)
const CAM_UP := Vector3.UP
const MODEL_YAW := 0.95                # radians: a 3/4 view toward screen-right, like arcade 2.5D
const LIGHT_DIR := Vector3(-0.40, 0.80, 0.45)   # key from front-left-above
const BAND_EDGES := [0.26, 0.60]       # N.L thresholds for the three cel bands
const BAND_GAIN := [0.68, 0.86, 1.06]  # flat arcade colour bands (lifted: the albedo is dark)
const COLOR_LIFT := 1.10               # gentle exposure lift so the Night grade starts from arcade-bright ink
const INK := Color(0.055, 0.042, 0.075, 1.0)
const OUTLINE_PX := 3                  # dark ink silhouette width at final resolution
const INK_INNER := 0.72                # inner contour darkening of the figure's own pixels
const TARGET_HEIGHT_M := 1.542         # Feedback's standing height (project model)
# The embedded clips carry root motion: `Shot_and_Blown_Back` travels metres and `Stylish_Walk`
# steps out of a fixed camera entirely. A fighting-game sprite is baked IN PLACE — gameplay owns
# displacement — so the hips' horizontal travel is locked to the rest column and only the vertical
# bob is kept. Without this, five poses baked completely empty.
const HIPS_BONE := "mixamorig_Hips"
const LOCK_ROOT_XZ := true
# Several clips also TURN the root (the guard and the jab are authored facing the other way), so a
# raw bake shows the same character twice, back to front. Each pose is therefore yaw-aligned to the
# first baked pose using the hips' own forward vector: the body's rotation inside the pose is kept
# intact, the presentation direction is shared. This is a Y rotation, never a mirror — the mic hand
# stays the mic hand. `--raw-facing` keeps the clips' own direction."

# --- stepped key poses per embedded clip (fractions of the clip length) ----------------------
const CLIP_KEYS := {
	"Idle_10": [0.06, 0.30, 0.55, 0.80],
	"Walking": [0.0, 0.25, 0.50, 0.75],
	"Walk_Backward": [0.0, 0.34, 0.67],
	"Running": [0.0, 0.25, 0.50, 0.75],
	"Stylish_Walk": [0.10, 0.35, 0.60, 0.85],
	"penguin_walk": [0.10, 0.35, 0.60, 0.85],
	"Block4": [0.10, 0.35, 0.60, 0.85],
	"Left_Jab_from_Guard": [0.15, 0.30, 0.42, 0.68],
	"Charged_Upward_Slash": [0.25, 0.45, 0.58, 0.75],
	"Spartan_Kick": [0.15, 0.32, 0.45, 0.70],
	"Skill_03": [0.15, 0.40, 0.60, 0.85],
	"Hit_Reaction": [0.10, 0.28, 0.50, 0.75],
	"Shot_and_Blown_Back": [0.20, 0.45, 0.65, 0.85],
	"falling_down": [0.20, 0.45, 0.70, 0.92],
	"FunnyDancing_01": [0.05, 0.20, 0.35, 0.50],
}

var _skel: Skeleton3D
var _mi: MeshInstance3D
var _skin: Skin
var _verts: PackedVector3Array
var _normals: PackedVector3Array
var _uvs: PackedVector2Array
var _bones: PackedInt32Array
var _weights: PackedFloat32Array
var _indices: PackedInt32Array
var _tex: Image
var _skin_mats: Array[Transform3D] = []
var _globals: Array[Transform3D] = []
var _cam_xform: Transform3D
var _proj: Projection
var _clip_names: PackedStringArray = []
var _anims := {}
var _dbg := false
var _dbg_flag := false
var _yaw := MODEL_YAW
var _normalise_facing := true
var _base_yaw := INF
var _pose_yaw := 0.0


func _initialize() -> void:
	var only := ""
	var key_limit := -1
	_dbg_flag = OS.get_cmdline_user_args().has("--debug")
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--only="):
			only = arg.substr(7)
		elif arg.begins_with("--keys="):
			key_limit = int(arg.substr(7))
		elif arg.begins_with("--yaw="):
			_yaw = float(arg.substr(6))
		elif arg == "--raw-facing":
			_normalise_facing = false

	var t0 := Time.get_ticks_msec()
	var packed := load(GLB_PATH) as PackedScene
	if packed == null:
		push_error("baker: cannot load %s" % GLB_PATH)
		quit(1)
		return
	var scene := packed.instantiate()
	root.add_child(scene)
	if not _wire(scene):
		quit(1)
		return

	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var frames: Array[Dictionary] = []
	var clips: Array = _clip_names
	if only != "":
		clips = []
		for n in only.split(","):
			if _anims.has(n):
				clips.append(n)
	if clips.is_empty():
		push_error("baker: no clips selected")
		quit(1)
		return

	for clip in clips:
		var keys: Array = CLIP_KEYS.get(clip, [0.25, 0.5, 0.75])
		if key_limit > 0:
			keys = keys.slice(0, key_limit)
		var length: float = _anims[clip].length
		for k in keys.size():
			var frac: float = keys[k]
			var t := frac * length
			_pose(clip, t)
			var px := _render_frame()
			var file := "%s_%02d.png" % [_slug(clip), k + 1]
			var path := "%s/%s" % [OUT_DIR, file]
			var err: int = (px.image as Image).save_png(ProjectSettings.globalize_path(path))
			if err != OK:
				push_error("baker: save failed for %s (%d)" % [path, err])
			var stats := _measure(px.image)
			stats["clip"] = clip
			stats["key"] = k + 1
			stats["fraction"] = frac
			stats["time"] = snappedf(t, 0.001)
			stats["file"] = file
			stats["yaw"] = _yaw
			stats["ground_row"] = px.ground_row
			frames.append(stats)
			if not stats.alpha:
				push_error("baker: %s key %d baked an EMPTY frame (pose outside the camera)" % [clip, k + 1])
			print("baked %-28s key %d  t=%5.3fs  h=%3dpx  sole_row=%3d  w=%3d" % [clip, k + 1, t, stats.height, stats.sole_row, stats.width])

	var doc := {
		"source": "feedback_rigged_v2.glb",
		"canvas": [FRAME_W, FRAME_H],
		"supersample": SUPER,
		"camera": {"eye": _v(CAM_EYE), "look": _v(CAM_LOOK), "fov": CAM_FOV, "yaw": _yaw},
		"target_height_m": TARGET_HEIGHT_M,
		"ground_row": _ground_anchor(frames),
		"camera_ground_row": frames[0].ground_row if frames.size() > 0 else -1,
		"m_per_px": _m_per_px(frames),
		"frames": frames,
	}
	var f := FileAccess.open(MEASURE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(doc, "  "))
		f.close()
	print("baker: %d frames in %.1fs -> %s" % [frames.size(), (Time.get_ticks_msec() - t0) / 1000.0, OUT_DIR])
	print("baker: m_per_px=%.9f  ground_row=%d" % [doc.m_per_px, doc.ground_row])
	quit(0)


# --- wiring ---------------------------------------------------------------------------------

func _v(v: Vector3) -> Array:
	return [v.x, v.y, v.z]


func _slug(clip: String) -> String:
	return clip.to_lower().replace(" ", "_")


func _wire(scene: Node) -> bool:
	var skels := scene.find_children("*", "Skeleton3D", true, false)
	if skels.is_empty():
		push_error("baker: no Skeleton3D")
		return false
	_skel = skels[0] as Skeleton3D
	var meshes := scene.find_children("*", "MeshInstance3D", true, false)
	if meshes.is_empty():
		push_error("baker: no MeshInstance3D")
		return false
	_mi = meshes[0] as MeshInstance3D
	_skin = _mi.skin
	if _skin == null:
		push_error("baker: mesh has no skin")
		return false
	var ap := scene.find_child("AnimationPlayer", true, false) as AnimationPlayer
	if ap == null:
		push_error("baker: no AnimationPlayer")
		return false
	for n in ap.get_animation_list():
		_anims[n] = ap.get_animation(n)
		_clip_names.append(n)
	_clip_names.sort()

	var mesh := _mi.mesh
	var arrays := mesh.surface_get_arrays(0)
	_verts = arrays[Mesh.ARRAY_VERTEX]
	_normals = arrays[Mesh.ARRAY_NORMAL]
	_uvs = arrays[Mesh.ARRAY_TEX_UV]
	_bones = arrays[Mesh.ARRAY_BONES]
	_weights = arrays[Mesh.ARRAY_WEIGHTS]
	_indices = arrays[Mesh.ARRAY_INDEX]
	if _bones.is_empty() or _weights.is_empty():
		push_error("baker: mesh has no skinning attributes")
		return false
	# glTF packs bones/weights per vertex as 4 ints/floats; normalise to per-vertex stride.
	var stride := _bones.size() / _verts.size()
	if stride != 4:
		print("baker: bone stride %d (unexpected, continuing)" % stride)

	var mat := mesh.surface_get_material(0) as BaseMaterial3D
	if mat and mat.albedo_texture:
		var img := mat.albedo_texture.get_image()
		if img:
			_tex = img
			if _tex.is_compressed():
				_tex.decompress()
			if _tex.get_format() != Image.FORMAT_RGBA8:
				_tex.convert(Image.FORMAT_RGBA8)
	print("baker: mesh verts=%d tris=%d binds=%d bone_stride=%d tex=%s mi_xform=%s" % [
		_verts.size(), _indices.size() / 3, _skin.get_bind_count(), stride,
		str("%dx%d" % [_tex.get_width(), _tex.get_height()]) if _tex else "none", _mi.transform])

	var cam := Transform3D(Basis(), CAM_EYE).looking_at(CAM_LOOK, CAM_UP)
	_cam_xform = cam.affine_inverse()
	# Projection.create_perspective takes FOV in DEGREES (C++ signature), not radians.
	_proj = Projection.create_perspective(CAM_FOV, float(FRAME_W) / float(FRAME_H), 0.05, 60.0)
	if _dbg_flag:
		_debug_skin(mesh)
	return true


func _debug_skin(mesh: Mesh) -> void:
	print("debug: mesh aabb=", mesh.get_aabb())

	print("debug: rest pose wired for %d bones" % _skel.get_bone_count())


# --- animation sampling (direct track evaluation: deterministic, no player lifecycle) --------

func _resolve_global(b: int, lpos: Array[Vector3], lrot: Array[Quaternion], lscl: Array[Vector3], globals: Array[Transform3D], done: PackedByteArray) -> Transform3D:
	if done[b] == 1:
		return globals[b]
	var local := Transform3D(Basis(lrot[b]).scaled(lscl[b]), lpos[b])
	var p := _skel.get_bone_parent(b)
	if p >= 0 and p < globals.size():
		local = _resolve_global(p, lpos, lrot, lscl, globals, done) * local
	globals[b] = local
	done[b] = 1
	return local


func _bone_index(sub: String) -> int:
	# "bone_pose/12/rotation" -> 12 ; plain "bones/12/..." (4.x rest tracks) also handled.
	var parts := sub.split("/")
	if parts.size() >= 2 and parts[1].is_valid_int():
		return int(parts[1])
	return -1


func _pose(clip: String, t: float) -> void:
	var anim: Animation = _anims[clip]
	var nb := _skel.get_bone_count()
	# local bone transforms start at the skeleton's rest pose, then the clip overrides them
	var lpos: Array[Vector3] = []
	var lrot: Array[Quaternion] = []
	var lscl: Array[Vector3] = []
	for b in nb:
		var rest := _skel.get_bone_rest(b)
		lpos.append(rest.origin)
		lrot.append(rest.basis.get_rotation_quaternion())
		lscl.append(rest.basis.get_scale())
	var applied := 0
	for tr in anim.get_track_count():
		var sub := String(anim.track_get_path(tr).get_concatenated_subnames())
		# The glTF importer targets one typed track per bone, addressed by the BONE NAME on
		# the Skeleton3D ("Armature/Skeleton3D:mixamorig_Head"), not by "bones/<idx>".
		# Older/other imports use numeric bone paths; both are accepted here.
		var b := -1
		if sub.begins_with("bone_pose") or sub.begins_with("bones"):
			b = _bone_index(sub)
		else:
			b = _skel.find_bone(sub)
		if b < 0 or b >= _skel.get_bone_count():
			continue
		match anim.track_get_type(tr):
			Animation.TYPE_POSITION_3D:
				lpos[b] = anim.position_track_interpolate(tr, t)
			Animation.TYPE_ROTATION_3D:
				lrot[b] = anim.rotation_track_interpolate(tr, t)
			Animation.TYPE_SCALE_3D:
				lscl[b] = anim.scale_track_interpolate(tr, t)
		applied += 1
	if applied == 0:
		push_warning("baker: clip %s applied 0 bone tracks" % clip)
	if LOCK_ROOT_XZ:
		var hips := _skel.find_bone(HIPS_BONE)
		if hips >= 0:
			var rest_hips := _skel.get_bone_rest(hips)
			var hp: Vector3 = lpos[hips]
			hp.x = rest_hips.origin.x
			hp.z = rest_hips.origin.z
			lpos[hips] = hp
	# Local -> global bone transforms, computed here instead of through Skeleton3D:
	# in --headless the skeleton only refreshes its cached globals during tree processing,
	# so reading get_bone_global_pose() after setting poses would return the rest pose.
	var globals: Array[Transform3D] = []
	globals.resize(nb)
	var done := PackedByteArray()
	done.resize(nb)
	for b in nb:
		_resolve_global(b, lpos, lrot, lscl, globals, done)
	_globals = globals
	var hips := _skel.find_bone(HIPS_BONE)
	if hips >= 0:
		var fwd: Vector3 = globals[hips].basis * Vector3(0.0, 0.0, 1.0)
		if Vector2(fwd.x, fwd.z).length() > 0.0001:
			_pose_yaw = atan2(fwd.x, fwd.z)
	if _dbg_flag:
		print("debug: pose %s t=%.3f applied=%d hand=%s hips=%s" % [clip, t, applied, _globals[8].origin, _globals[0].origin])
	# skinning matrices: current global bone pose * inverse bind pose
	_skin_mats.clear()
	for i in _skin.get_bind_count():
		# The glTF importer leaves bind_bone at -1 and relies on bind order == bone order.
		var bone := _skin.get_bind_bone(i)
		if bone < 0:
			bone = i
		_skin_mats.append(globals[bone] * _skin.get_bind_pose(i))

# --- projection & rasterisation -------------------------------------------------------------

func _render_frame() -> Dictionary:
	var ss_w := FRAME_W * SUPER
	var ss_h := FRAME_H * SUPER
	if _base_yaw == INF:
		_base_yaw = _pose_yaw
	var turn := _yaw
	if _normalise_facing:
		turn += _base_yaw - _pose_yaw
	var yaw := Transform3D(Basis(Vector3.UP, turn), Vector3.ZERO)
	var n := _verts.size()
	var sx := PackedFloat32Array()
	var sy := PackedFloat32Array()
	var sz := PackedFloat32Array()
	var sw := PackedFloat32Array()
	sx.resize(n)
	sy.resize(n)
	sz.resize(n)
	sw.resize(n)
	var wpos := PackedVector3Array()
	var wnor := PackedVector3Array()
	wpos.resize(n)
	wnor.resize(n)

	var light := LIGHT_DIR.normalized()
	var aspect := float(FRAME_W) / float(FRAME_H)
	for v in n:
		var p := _verts[v]
		var nrm := _normals[v]
		var acc := Vector3.ZERO
		var nacc := Vector3.ZERO
		var base := v * 4
		for k in 4:
			var wgt := _weights[base + k]
			if wgt <= 0.0:
				continue
			var bi := _bones[base + k]
			if bi < 0 or bi >= _skin_mats.size():
				continue
			var m := _skin_mats[bi]
			acc += (m * p) * wgt
			nacc += (m.basis * nrm) * wgt
		if acc == Vector3.ZERO:
			acc = p
			nacc = nrm
		acc = yaw * acc
		nacc = (yaw.basis * nacc).normalized()
		wpos[v] = acc
		wnor[v] = nacc
		var vp: Vector3 = _cam_xform * acc
		var clip: Vector4 = _proj * Vector4(vp.x, vp.y, vp.z, 1.0)
		if clip.w <= 0.0001:
			sw[v] = -1.0
			continue
		var inv_w: float = 1.0 / clip.w
		sx[v] = (clip.x * inv_w * 0.5 + 0.5) * ss_w
		sy[v] = (0.5 - clip.y * inv_w * 0.5) * ss_h
		sz[v] = clip.z * inv_w
		sw[v] = inv_w

	var color := PackedByteArray()
	color.resize(ss_w * ss_h * 4)
	color.fill(0)
	var depth := PackedFloat32Array()
	depth.resize(ss_w * ss_h)
	depth.fill(INF)
	var ink := PackedByteArray()
	ink.resize(ss_w * ss_h)

	var tris := _indices.size() / 3
	for t in tris:
		var a := _indices[t * 3]
		var b := _indices[t * 3 + 1]
		var c := _indices[t * 3 + 2]
		if sw[a] <= 0.0 or sw[b] <= 0.0 or sw[c] <= 0.0:
			continue
		var x0 := sx[a]
		var y0 := sy[a]
		var x1 := sx[b]
		var y1 := sy[b]
		var x2 := sx[c]
		var y2 := sy[c]
		var area := (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
		if area <= 0.0001:
			# back-facing (or degenerate) in this winding; keep both faces for thin cloth
			if area > -0.0001:
				continue
		var minx := int(floor(min(x0, min(x1, x2))))
		var maxx := int(ceil(max(x0, max(x1, x2))))
		var miny := int(floor(min(y0, min(y1, y2))))
		var maxy := int(ceil(max(y0, max(y1, y2))))
		minx = clampi(minx, 0, ss_w - 1)
		maxx = clampi(maxx, 0, ss_w - 1)
		miny = clampi(miny, 0, ss_h - 1)
		maxy = clampi(maxy, 0, ss_h - 1)
		if maxx < minx or maxy < miny:
			continue
		# flat cel shading for the whole triangle
		var nrm_t := ((wnor[a] + wnor[b] + wnor[c]) / 3.0)
		if nrm_t.length_squared() < 0.000001:
			continue
		var lit := absf(nrm_t.normalized().dot(light))
		var band := BAND_GAIN[2]
		if lit < BAND_EDGES[0]:
			band = BAND_GAIN[0]
		elif lit < BAND_EDGES[1]:
			band = BAND_GAIN[1]
		var u := (_uvs[a] + _uvs[b] + _uvs[c]) / 3.0
		var col := _sample(u) * band * COLOR_LIFT
		col.a = 1.0
		var cr := int(clampf(col.r, 0.0, 1.0) * 255.0)
		var cg := int(clampf(col.g, 0.0, 1.0) * 255.0)
		var cb := int(clampf(col.b, 0.0, 1.0) * 255.0)

		var inv_area := 1.0 / (area if absf(area) > 0.0001 else 0.0001)
		var w0 := sw[a]
		var w1 := sw[b]
		var w2 := sw[c]
		for py in range(miny, maxy + 1):
			var fy := float(py) + 0.5
			for px in range(minx, maxx + 1):
				var fx := float(px) + 0.5
				var l0 := ((x1 - fx) * (y2 - fy) - (x2 - fx) * (y1 - fy)) * inv_area
				if l0 < 0.0:
					continue
				var l1 := ((x2 - fx) * (y0 - fy) - (x0 - fx) * (y2 - fy)) * inv_area
				if l1 < 0.0:
					continue
				var l2 := 1.0 - l0 - l1
				if l2 < 0.0:
					continue
				var iw := l0 * w0 + l1 * w1 + l2 * w2
				if iw <= 0.0:
					continue
				var pz := (l0 * sz[a] + l1 * sz[b] + l2 * sz[c]) / iw
				var o := py * ss_w + px
				if pz >= depth[o]:
					continue
				depth[o] = pz
				var o4 := o * 4
				color[o4] = cr
				color[o4 + 1] = cg
				color[o4 + 2] = cb
				color[o4 + 3] = 255
				ink[o] = 1

	if not _dbg:
		_dbg = true
		var lo := Vector2(INF, INF)
		var hi := Vector2(-INF, -INF)
		var bad := 0
		for v in n:
			if sw[v] <= 0.0:
				bad += 1
				continue
			lo = Vector2(minf(lo.x, sx[v]), minf(lo.y, sy[v]))
			hi = Vector2(maxf(hi.x, sx[v]), maxf(hi.y, sy[v]))
		print("debug: screen=[%s .. %s] ss=%dx%d clipped_verts=%d" % [lo, hi, ss_w, ss_h, bad])
	var img := Image.create_from_data(ss_w, ss_h, false, Image.FORMAT_RGBA8, color)
	img.resize(FRAME_W, FRAME_H, Image.INTERPOLATE_BILINEAR)
	var out := _ink_pass(img)
	return {"image": out, "ground_row": _ground_row()}


func _sample(uv: Vector2) -> Color:
	if _tex == null:
		return Color(0.72, 0.30, 0.34)
	var w := _tex.get_width()
	var h := _tex.get_height()
	var x := clampi(int(uv.x * w), 0, w - 1)
	var y := clampi(int(uv.y * h), 0, h - 1)
	return _tex.get_pixel(x, y)


func _ground_row() -> int:
	var vp: Vector3 = _cam_xform * Vector3.ZERO
	var clip: Vector4 = _proj * Vector4(vp.x, vp.y, vp.z, 1.0)
	if clip.w <= 0.0001:
		return FRAME_H - 1
	var y: float = (0.5 - clip.y / clip.w * 0.5) * FRAME_H
	return clampi(int(round(y)), 0, FRAME_H - 1)


## 2-3 px dark ink silhouette around the figure, plus a subtle inner contour so the
## flat bands read like hand-inked 2.5D fighting-game art.
func _ink_pass(src: Image) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var data := src.get_data()
	var mask := PackedByteArray()
	mask.resize(w * h)
	for i in w * h:
		mask[i] = 1 if data[i * 4 + 3] > 110 else 0
	# dilate silhouette by OUTLINE_PX (two box passes approximate a round ink line)
	var grown := mask.duplicate()
	for _pass in 2:
		var prev := grown.duplicate()
		for y in h:
			for x in w:
				if prev[y * w + x] == 1:
					continue
				var hit := false
				for dy in range(-2, 3):
					var yy: int = y + dy
					if yy < 0 or yy >= h:
						continue
					for dx in range(-2, 3):
						var xx: int = x + dx
						if xx < 0 or xx >= w:
							continue
						if prev[yy * w + xx] == 1:
							hit = true
							break
					if hit:
						break
				if hit:
					grown[y * w + x] = 1
	# inner contour: darken figure pixels that touch the outside
	var out := PackedByteArray()
	out.resize(w * h * 4)
	var ir := int(INK.r * 255.0)
	var ig := int(INK.g * 255.0)
	var ib := int(INK.b * 255.0)
	for y in h:
		for x in w:
			var o := y * w + x
			var o4 := o * 4
			var inside := mask[o] == 1
			if inside:
				var edge := false
				for dy in [-1, 1]:
					var yy: int = y + int(dy)
					if yy < 0 or yy >= h:
						edge = true
						break
					if mask[yy * w + x] == 0:
						edge = true
						break
				if not edge:
					for dx in [-1, 1]:
						var xx: int = x + int(dx)
						if xx < 0 or xx >= w:
							edge = true
							break
						if mask[y * w + xx] == 0:
							edge = true
							break
				var k := INK_INNER if edge else 1.0
				out[o4] = int(data[o4] * k)
				out[o4 + 1] = int(data[o4 + 1] * k)
				out[o4 + 2] = int(data[o4 + 2] * k)
				out[o4 + 3] = data[o4 + 3]
			elif grown[o] == 1:
				out[o4] = ir
				out[o4 + 1] = ig
				out[o4 + 2] = ib
				out[o4 + 3] = 255
			else:
				out[o4] = 0
				out[o4 + 1] = 0
				out[o4 + 2] = 0
				out[o4 + 3] = 0
	return Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out)


func _measure(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var minx := w
	var miny := h
	var maxx := -1
	var maxy := -1
	var opaque := 0
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a > 0.35:
				opaque += 1
				minx = mini(minx, x)
				maxx = maxi(maxx, x)
				miny = mini(miny, y)
				maxy = maxi(maxy, y)
	if maxy < 0:
		return {"width": 0, "height": 0, "sole_row": -1, "ink_ok": false, "alpha": false}
	var ink := 0
	for y in range(miny, maxy + 1):
		for x in range(minx, maxx + 1):
			var c := img.get_pixel(x, y)
			if c.a > 0.9 and c.r < 0.16 and c.g < 0.14 and c.b < 0.18:
				ink += 1
	return {
		"width": maxx - minx + 1,
		"height": maxy - miny + 1,
		"top_row": miny,
		"sole_row": maxy,
		"left": minx,
		"right": maxx,
		"opaque_px": opaque,
		"ink_px": ink,
		"ink_ok": ink > 200,
		"alpha": opaque > 1000,
	}


func _ground_anchor(frames: Array[Dictionary]) -> int:
	# The canvas anchor is the idle pose's lowest drawn row: a fixed camera means every
	# other frame lands on the same plane, so nothing floats or sinks between moves.
	for f in frames:
		if f.clip == "Idle_10" and f.key == 1 and f.sole_row > 0:
			return f.sole_row
	if frames.size() > 0:
		return frames[0].sole_row
	return FRAME_H - 1


func _m_per_px(frames: Array[Dictionary]) -> float:
	for f in frames:
		if f.clip == "Idle_10" and f.key == 1 and f.height > 0:
			return TARGET_HEIGHT_M / float(f.height)
	if frames.size() > 0 and frames[0].height > 0:
		return TARGET_HEIGHT_M / float(frames[0].height)
	return 0.0

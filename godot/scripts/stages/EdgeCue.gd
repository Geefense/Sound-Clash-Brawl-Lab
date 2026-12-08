class_name MatchEdgeCue
extends Node3D
## PART XXXV B (2026-12-08) — `&edge_cue=1`: make the end of the stage readable.
##
## The owner's report: "At the corner, Feedback looks stuck in the middle of the screen." PART
## XXXIV measured why — the camera sits on the pair's midpoint, so with L!ckshot pinned on the
## 1210 limit the whole fight is drawn within ~50 px of the frame centre and there is no
## drawing on screen that says "this is the end of the walkable sand". The limit itself is
## invisible: `BaseFighter.STAGE_LEFT/RIGHT` are numbers, not art.
##
## This node draws ONE soft light column standing just OUTSIDE each limit, on the sand, in the
## world: it pans, dollies and leans with the camera like every other prop, fighters occlude it,
## and it is nowhere near the HUD bands. It brightens as a body closes on that limit, is at full
## strength while a body is pinned against it, and fades out once both bodies walk away.
##
## Presentation only. It reads `STAGE_LEFT`/`STAGE_RIGHT` and the two fighters' X and writes
## nothing: no position, no state, no limit, no camera value, no combat value. With the flag
## absent the node is never built and the match is the shipped build exactly.
##
## It also publishes `window.SC_EDGE` on the web build, so a signed-out capture reads the same
## numbers the picture shows (band strength, band screen X, both bodies' distance to each limit,
## the live camera and its clamp).

const PX_PER_M := 140.0
const FLOOR_PX := 600.0
const CENTER_PX := 640.0

## A body within this many pixels of a limit starts to bring the cue up. 170 px ≈ 1.2 m: about
## one walk-cycle's worth of warning before the input stops producing movement.
const PROXIMITY_PX := 170.0
## The band starts this far OUTSIDE the limit, so a body standing exactly on the limit (whose
## silhouette is ~0.25 m each side of its centre) never covers it.
const BAND_INNER_M := 0.30
## How wide the light pool is, measured outward from the limit.
const BAND_WIDTH_M := 0.65
## Taller than a 1.54 m fighter, so the column still reads above a head that is on the limit.
const BAND_HEIGHT_M := 1.55
## Behind the fighting plane (z 0) and in front of the backdrop: the bodies occlude it.
const BAND_Z := -0.30
## Full strength is deliberately short of opaque: this is a soft light, not a wall.
const PEAK_ALPHA := 0.62
## Not quite a level glow — a slow breath so it reads as light rather than as a painted decal.
const PULSE_HZ := 0.80
const PULSE_DEPTH := 0.16
const BAND_COLOR := Color(1.0, 0.78, 0.42)

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var bands: Array[MeshInstance3D] = []
var _materials: Array[StandardMaterial3D] = []
## -1.0 is the left limit, +1.0 the right one: the outward direction of each band.
var _sides: Array[float] = []
var _intensity: Array[float] = [0.0, 0.0]
var _clock := 0.0


func setup(arena_node: Node) -> void:
	name = "MatchEdgeCue"
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	_build(-1.0, BaseFighter.STAGE_LEFT)
	_build(1.0, BaseFighter.STAGE_RIGHT)
	_apply_intensity(0.0, 0.0)


func _build(side: float, limit_px: float) -> void:
	var band := MeshInstance3D.new()
	band.name = "EdgeBand%s" % ("L" if side < 0.0 else "R")
	band.mesh = _band_mesh()
	band.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	# Depth test stays ON (the default): a body standing on the limit hides the band behind it.
	mat.albedo_color = Color(BAND_COLOR.r, BAND_COLOR.g, BAND_COLOR.b, 0.0)
	band.material_override = mat
	# The mesh is authored in 0..1 local units and scaled here, so the same arrays serve both
	# sides; x is mirrored by the negative scale on the left.
	band.scale = Vector3(BAND_WIDTH_M * side, BAND_HEIGHT_M, 1.0)
	band.position = Vector3(
		Arena3D.px_to_world_x(limit_px) + BAND_INNER_M * side,
		0.0,
		BAND_Z)
	add_child(band)
	bands.append(band)
	_materials.append(mat)
	_sides.append(side)


## A 1×1 quad grid with a soft profile baked into per-vertex alpha: bright through the middle of
## the band, gone at both edges, full at the sand and faded out before the top. No texture, no
## shader — the web build compiles not one extra shader for this.
func _band_mesh() -> ArrayMesh:
	const COLS := 8
	const ROWS := 6
	var verts := PackedVector3Array()
	var colors := PackedColorArray()
	var indices := PackedInt32Array()
	for r in ROWS + 1:
		var v := float(r) / float(ROWS)
		# Vertical profile: solid up to 45 % of the height, then a smooth fade to nothing.
		var v_alpha := 1.0 - smoothstep(0.45, 1.0, v)
		for c in COLS + 1:
			var u := float(c) / float(COLS)
			# Horizontal profile: a shallow bell across the pool, zero at both rims.
			var u_alpha := 1.0 - smoothstep(0.55, 1.0, absf(u - 0.45) / 0.55)
			verts.append(Vector3(u, v, 0.0))
			colors.append(Color(BAND_COLOR.r, BAND_COLOR.g, BAND_COLOR.b, u_alpha * v_alpha))
	for r in ROWS:
		for c in COLS:
			var i := r * (COLS + 1) + c
			indices.append_array([i, i + 1, i + COLS + 2, i, i + COLS + 2, i + COLS + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = verts
	arrays[Mesh.ARRAY_COLOR] = colors
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


func _process(delta: float) -> void:
	_clock += delta
	var left := _proximity(BaseFighter.STAGE_LEFT, -1.0)
	var right := _proximity(BaseFighter.STAGE_RIGHT, 1.0)
	_intensity[0] = left
	_intensity[1] = right
	_apply_intensity(left, right)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.SC_EDGE=%s" % JSON.stringify(_payload()), true)


## How strongly the cue should show for one limit. `1.0` when either body is on it, easing to
## `0.0` at `PROXIMITY_PX` away. A body walking in from mid-stage brings it up over ~0.3 s of
## walk, which is the whole point: the edge is visible before the input stops.
func _proximity(limit_px: float, _side: float) -> float:
	var nearest := PROXIMITY_PX
	for fighter in [p1, p2]:
		if fighter == null:
			continue
		nearest = minf(nearest, absf(fighter.global_position.x - limit_px))
	return 1.0 - smoothstep(0.0, PROXIMITY_PX, nearest)


func _apply_intensity(left: float, right: float) -> void:
	var breath := 1.0 - PULSE_DEPTH * 0.5 + PULSE_DEPTH * 0.5 * sin(TAU * PULSE_HZ * _clock)
	_write_band(0, left * PEAK_ALPHA * breath)
	_write_band(1, right * PEAK_ALPHA * breath)


func _write_band(index: int, alpha: float) -> void:
	if index >= _materials.size():
		return
	var mat := _materials[index]
	mat.albedo_color = Color(BAND_COLOR.r, BAND_COLOR.g, BAND_COLOR.b, alpha)
	var band := bands[index]
	band.visible = alpha > 0.002


## Same JSON the test-only read-out uses. Screen X is the live camera's own projection of the
## limit line at the sand (`unproject_position`), so "where the edge is drawn" is measured, not
## assumed.
func _payload() -> Dictionary:
	var camera_x := 0.0
	var dolly := 0.0
	var left_screen := 0.0
	var right_screen := 0.0
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	if arena3d != null:
		var cam: Camera3D = arena3d.get("camera")
		if cam != null:
			camera_x = cam.global_position.x
			dolly = cam.global_position.z
			left_screen = cam.unproject_position(
				Vector3(Arena3D.px_to_world_x(BaseFighter.STAGE_LEFT), 0.0, 0.0)).x
			right_screen = cam.unproject_position(
				Vector3(Arena3D.px_to_world_x(BaseFighter.STAGE_RIGHT), 0.0, 0.0)).x
	var x1 := p1.global_position.x if p1 != null else 0.0
	var x2 := p2.global_position.x if p2 != null else 0.0
	return {
		"left_px": BaseFighter.STAGE_LEFT,
		"right_px": BaseFighter.STAGE_RIGHT,
		"left_screen_x": snappedf(left_screen, 0.1),
		"right_screen_x": snappedf(right_screen, 0.1),
		"camera_x_m": snappedf(camera_x, 0.001),
		"camera_min_m": Arena3D.CAMERA_MIN_X,
		"camera_max_m": Arena3D.CAMERA_MAX_X,
		"dolly_m": snappedf(dolly, 0.001),
		"p1_x": snappedf(x1, 0.01),
		"p2_x": snappedf(x2, 0.01),
		"p1_to_left_px": snappedf(absf(x1 - BaseFighter.STAGE_LEFT), 0.01),
		"p1_to_right_px": snappedf(absf(x1 - BaseFighter.STAGE_RIGHT), 0.01),
		"p2_to_left_px": snappedf(absf(x2 - BaseFighter.STAGE_LEFT), 0.01),
		"p2_to_right_px": snappedf(absf(x2 - BaseFighter.STAGE_RIGHT), 0.01),
		"left_strength": snappedf(_intensity[0], 0.001),
		"right_strength": snappedf(_intensity[1], 0.001),
	}

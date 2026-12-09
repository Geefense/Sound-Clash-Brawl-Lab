class_name FighterBillboard3D
extends Node3D
## 2.5D fallback for a roster entry with no 3D upload (L!kkle Moore, AGENTS.md §9 item 43).
##
## The fighter's existing `AnimatedSprite2D` is hidden by `BaseFighter.set_3d_presentation()`
## and its current frame is mirrored onto a camera-facing quad on the 3D fighting plane. That
## keeps the approved sprite art, the y 592 sole alignment and the whole shared FSM, while the
## arena, lights, camera and impact notes are true 3D. When his `.glb` arrives he moves to
## `FighterModel3D` with no combat change.
##
## The quad is a `MeshInstance3D` + unshaded `StandardMaterial3D` in billboard mode, NOT a
## `Sprite3D`. In the shipped Web build (single-threaded WebGL2 / GL Compatibility) a `Sprite3D`
## never rasterises — its node is visible, in the frustum, with a live texture and matching
## layers, and nothing appears — while the same textured quad mesh draws normally. Found by the
## `&dbg=N` bisect on 2026-12-03 (variants 1 and 2 drew, every Sprite3D variant stayed blank).

const PX_PER_M := 140.0
## Adult 3D models are authored at 1.55 m; the billboard keeps the roster's relative scale
## (L!kkle Moore is 82 % of an adult) instead of inheriting the 2D framing.
const ADULT_HEIGHT := 1.55

var fighter: BaseFighter = null
var quad: MeshInstance3D = null
var mat: StandardMaterial3D = null
var triangles: int = 0
var model_height: float = 0.0
var _mesh: ArrayMesh = null
var _texture: Texture2D = null
var _anim: StringName = &""
var _frame: int = -1
var _flip: bool = false
## PART XXXII: how many refreshes found no texture for the pose they were asked for, and the
## last pose that missed. Read-only diagnostics for `&qa_scale=1`; nothing acts on them.
var _lookup_misses: int = 0
var _last_missing: StringName = &""
## Placement, in texture pixels, exactly as `Sprite3D` would read them: `centered` puts the
## texture centre on the node origin, then `offset` shifts it. y is UP.
var _offset := Vector2.ZERO
var _centered := true
var _pixel_size := 0.01
## Texture row (fraction-free, in decoded pixels) that must sit on the sand, or -1.0 when the
## drawing is not sole-anchored and the authored 2D offset decides the height. `&fighter=2d`
## fills this from `Match2DArt.sole_row()`, which is measured from the drawing's alpha bounds
## (the pitcher chain from its own sole pivots), so every grounded frame stands ON y 0
## instead of inheriting the 2D camera's 8 px reaction lift.
var _sole_row := -1.0
## PART XXI P4 — the `&qa_tune=1` display multiplier in force for the drawing on screen, and the
## tuner version that produced it. Read from `MatchTuneTuner` on every layout; 1.0 whenever the
## tuner was not asked for, so a normal run is byte-for-byte what it was before the tuner.
var _tune_version := -1
## The tuner's ghost: a second quad carrying the fighter's standing idle, semi-transparent, laid
## out on the same sole and pivot as the live drawing.
var _ghost_quad: MeshInstance3D = null
var _ghost_mat: StandardMaterial3D = null
var _ghost_texture: Texture2D = null
var _ghost_pixel_size := 0.0
var _ghost_sole_row := -1.0
var _ghost_offset_x := 0.0
var _ghost_on := false

## 2026-12-03 — real match 2D Feedback (`FighterRoster.USE_2D_FEEDBACK`, `&fighter=2d`).
## With `match_2d` on this node IS the 2D illustrated fighter in the real match: the
## fighter's own current sprite frame is drawn at the 1.542 m figure `FighterModel3D`
## measures on this arena, with the drawn sole on the sand. Which frame is on screen is
## still `BaseFighter`'s 2D sprite — the 8-drawing pitcher chain during K — so nothing
## here reads or writes a combat value.
var match_2d := false
## PART XXXVII (2026-12-09) — `&groove=1`: the idle/CROUCH breathing cycle on the VISIBLE body.
## The 2D match hides the fighter's `AnimatedSprite2D`, and the groove `BaseFighter`
## `_apply_visual_polish()` writes into it therefore never reached the screen. With this flag on,
## `_process` asks the fighter for `visible_groove_scale()` and `_place()` lays the quad out with
## that vertical scale about the measured sole row. Off by default; with it off `_groove_scale`
## stays 1.0 and `_place()` is the shipped arithmetic, unchanged.
var _groove_on := false
var _groove_scale := 1.0
## `FighterModel3D.measured_height()` for Feedback on the real TestArena, in metres.
const MATCH_2D_HEIGHT := 1.542
const FIGHTER_ART_SCALE := 1.24


func bind(target: BaseFighter, _key: StringName = &"") -> bool:
	fighter = target
	quad = MeshInstance3D.new()
	quad.name = "FighterBillboard"
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	quad.extra_cull_margin = 8.0        # billboard rotation can otherwise cull at the edges
	_mesh = _unit_quad()
	quad.mesh = _mesh
	mat = StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	mat.billboard_keep_scale = true
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA_SCISSOR
	mat.alpha_scissor_threshold = 0.22
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	quad.material_override = mat
	add_child(quad)
	# PART XXXVII: an opt-in candidate, read once per bind. `QaFlags` is false in headless and
	# without the exact `&groove=1`, so a normal match (and every existing check) keeps the
	# static body it already had.
	_groove_on = QaFlags.is_on("groove")
	# PART XXXII (2026-12-07): the quad was refreshed by `_process` polling alone, behind a latch
	# on (animation, frame, flip, tune). Every pose this game draws as ONE drawing — K's plant
	# and its palm, J, guard — changes the ANIMATION name without ever emitting `frame_changed`,
	# so the poll is the only thing that can ever notice them. If a poll does not arrive (the
	# fighter frozen in hitstop, a capture freeze, a frame the Web build drops) the quad keeps the
	# drawing it already had and Feedback stays on his idle painting for the whole attack, which
	# is exactly what a signed-out `&fighter=2d` match showed. The sprite emits
	# `animation_changed` from its own `play()`, driven by the fighter's physics tick, so the
	# drawing now lands on the frame that chose it no matter what `_process` does. The poll stays
	# as a backstop for a live tuner scale and for a texture that was not ready yet.
	if not fighter.sprite.animation_changed.is_connected(_on_sprite_pose_changed):
		fighter.sprite.animation_changed.connect(_on_sprite_pose_changed)
	if not fighter.sprite.frame_changed.is_connected(_on_sprite_pose_changed):
		fighter.sprite.frame_changed.connect(_on_sprite_pose_changed)
	_refresh(true)
	return mat.albedo_texture != null


func describe() -> Dictionary:
	return {
		"key": String(fighter.fighter_key) if fighter != null else "",
		"triangles": 2,
		"bones": 0,
		"rigged": false,
		"height": model_height,
		"billboard": true,
		"match_2d": match_2d,
	}


func triangle_count() -> int:
	return triangles


## True while the quad is drawing the fighter's mirrored frame (`facing < 0`). Read by the
## headless side-swap check so a mirror that silently stopped applying cannot pass.
func is_mirrored() -> bool:
	return mat != null and mat.uv1_scale.x < 0.0


## The drawn body's sole height in metres above the fighter origin: the quad's bottom edge is
## `position.y - scale.y * 0.5`, and the filling of the frame above it is the 2D sprite's own
## offset. Used by the checks that every pitcher drawing and hit reaction stays on the sand.
func drawn_bottom_m() -> float:
	if quad == null:
		return 0.0
	return quad.position.y - quad.scale.y * 0.5


## World y of the measured sole row (0.0 when the drawing is sole-anchored, -1.0 when the
## authored offset is in charge). The headless checks assert this is on the sand.
func drawn_sole_m() -> float:
	if quad == null or _sole_row < 0.0 or mat == null or mat.albedo_texture == null:
		return -1.0
	var h := float(mat.albedo_texture.get_height())
	return quad.position.y + (h * 0.5 - _sole_row) * _drawn_pixel_size() * _groove_len()


## The metres-per-decoded-pixel the quad was actually laid out with: the authored size, times the
## tuner's display multiplier (1.0 unless `&qa_tune=1`/`&tune=` asked for one). `_place()` and the
## measurements here read the same value, so a tuned drawing cannot be measured against a sole it
## was not seated with.
func _drawn_pixel_size() -> float:
	if fighter == null or fighter.sprite == null:
		return _pixel_size
	return _pixel_size * MatchTuneTuner.multiplier(fighter.fighter_key,
		fighter.sprite.animation)


func model_source_label() -> String:
	return "2D sprite billboard (no 3D upload yet)"


## Forced refresh from the sprite's own pose signals (see `bind()`): the one-frame drawings
## arrive here on the tick that selected them instead of waiting for the next poll.
func _on_sprite_pose_changed() -> void:
	_refresh(true)


func _process(_delta: float) -> void:
	_refresh(false)
	# PART XXXVII: the groove moves every frame without changing animation, frame or flip, so it
	# cannot ride the refresh latch above — the latch is exactly why the body looked frozen
	# between poses. `_step_groove()` re-lays the same drawing out; it never re-selects one.
	if _groove_on:
		_step_groove()


## Carry the fighter's visible idle cycle onto the quad. One `_place()` per frame is a few
## vector ops, and the early-out keeps the cost at zero while the curve sits on its extremum.
func _step_groove() -> void:
	if fighter == null or quad == null or mat == null or mat.albedo_texture == null:
		return
	var next_scale := fighter.visible_groove_scale()
	if absf(next_scale - _groove_scale) < 0.00001:
		return
	_groove_scale = next_scale
	_place()


func _refresh(force: bool) -> void:
	if fighter == null or quad == null or fighter.sprite == null:
		return
	var frames := fighter.sprite.sprite_frames
	if frames == null:
		return
	var anim := fighter.sprite.animation
	var frame := fighter.sprite.frame
	# A frame index left over from a longer animation must never be read as a missing drawing:
	# clamp it into this animation's own range before the lookup below.
	var frame_count := frames.get_frame_count(anim)
	if frame_count <= 0:
		return
	frame = clampi(frame, 0, frame_count - 1)
	# PART XXI P2: the mirror is `facing` composed with the drawing's own AUTHORED orientation.
	# Both packs paint their reaction poses facing −X under a +X idle, so mirroring on `facing`
	# alone showed a struck fighter with his back to his opponent. `mirrored_for()` is the one
	# rule the 2D sprite's `flip_h` reads too.
	var flip := Match2DArt.mirrored_for(fighter.fighter_key, anim, fighter.facing)
	# PART XXI P4: a live scale change from the tuner has to re-lay this drawing out even though
	# its animation and frame did not change.
	var tune := MatchTuneTuner.version()
	if not force and anim == _anim and frame == _frame and flip == _flip \
			and tune == _tune_version:
		if _ghost_on:
			_place_ghost()
		return
	_tune_version = tune
	var texture := frames.get_frame_texture(anim, frame)
	if texture == null:
		# A frame can still be unready when the arena binds this node. Do not latch the
		# anim/frame/flip triple until a texture exists, or the early-out above would skip this
		# frame forever and the body would never be drawn.
		# PART XXXII: record the miss (`&qa_scale=1` prints it) instead of failing silently, so a
		# quad that is left holding an older drawing can be named from the page instead of
		# guessed at.
		_anim = &""
		_lookup_misses += 1
		_last_missing = StringName("%s/%d" % [String(anim), frame])
		return
	_anim = anim
	_frame = frame
	_flip = flip
	# `&perf=1`: one entry per distinct drawing, so the overlay can say which art first
	# appeared on which frame — the texture upload and the material's shader compile land in
	# that frame's time. Inert (one static bool read) when the overlay is not asked for.
	if PerfProbe.enabled:
		PerfProbe.first_draw(String(fighter.fighter_key), String(anim))
	# PART XXXVII candidate (`&mips=1`): hand the sampler a mipmapped copy of this drawing. The
	# copy keeps the base dimensions, so `metres_per_px()` below, the sole row and the quad size
	# are the same numbers the shipped path uses; flag off returns `texture` unchanged.
	texture = Match2DArt.mip_texture(texture)
	mat.albedo_texture = texture
	if match_2d:
		_refresh_match_2d()
		_place()
		_texture = texture
		return
	# Normalise to the 3D plane instead of the old 2D camera framing: the roster's relative
	# stand height decides the target, so the kid stays visibly smaller than an adult.
	var relative := clampf(float(fighter.stand_size.y) / 160.0, 0.5, 1.25)
	model_height = ADULT_HEIGHT * relative
	_pixel_size = model_height / maxf(float(texture.get_height()), 1.0)
	_centered = false
	_offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
	_place()
	_texture = texture


## The 2D illustrated fighter: the drawn sole on y 0, every drawing at the fighter's ONE
## locked pixel scale. Both numbers come from the fighter's own 2D transform, not from new art:
##   the offset is copied from the 2D sprite, so the sole lands exactly where the 2D sprite
##   puts it (with y negated: the 2D sprite is y-down, this plane is y-up);
##   metres per pixel = `Match2DArt.LOCKED_PX_PER_M` (1.542 m over the standing drawing's own
##   body pixels) times that sheet's export zoom, corrected for the import cap. It is measured
##   once from the standing drawing and is the same for every pose, so the body matches the
##   1.542 m `FighterModel3D` measures on the real TestArena while a crouch, a jump, a K lean
##   frame or a body lying on the sand keeps its own drawn proportions.
func _refresh_match_2d() -> void:
	var anim := fighter.sprite.animation
	model_height = MATCH_2D_HEIGHT
	# PART XVII P2: ONE locked metres-per-pixel for the whole fighter, applied to every
	# drawing. Nothing here reads the pose's own height any more — no `pitcher_box_figure_`, no
	# `_anim_base_scale` re-fit — so K's lean frames are shorter than its upright ones, C stays
	# shorter than idle, W keeps the arc's own proportions and the KO lies on the sand at its
	# real length instead of being stretched back to a standing 1.542 m.
	# PART XIX (2026-12-05): the size comes from the drawing's AUTHORED longest side
	# (`Match2DArt.NATIVE`) — never from the imported texture and never from a 1536 default,
	# which is what drew every 512 px drawing at 3x.
	_pixel_size = Match2DArt.metres_per_px(fighter.fighter_key, anim, mat.albedo_texture)
	if _pixel_size <= 0.0:
		# A roster entry with no locked scale yet (the kid's placeholder art) keeps the older
		# per-animation placement: its one adjudicated height, unchanged.
		var scale := fighter.get("_anim_base_scale") as Vector2
		if scale == null or scale.y <= 0.0:
			scale = fighter.sprite.scale
		var figure := FighterRoster.ADULT_RENDER_HEIGHT * FIGHTER_ART_SCALE / maxf(scale.y, 0.0001)
		_pixel_size = MATCH_2D_HEIGHT / maxf(figure, 1.0)
	_centered = true
	_offset = Vector2(fighter.sprite.offset.x, -fighter.sprite.offset.y)
	# The measured sole row (a fraction of the canvas) is what seats the drawing on the sand.
	# PART XVII P2: a drawing the table does not list is measured from its own alpha (cached per
	# texture, warmed behind LOADING), so the locked scale cannot leave a grab, a tumble or a
	# ground K.O. hanging on an offset that was authored for a different pixel scale.
	var sole := Match2DArt.sole_row_for(fighter.fighter_key, anim, mat.albedo_texture)
	_sole_row = sole * float(mat.albedo_texture.get_height()) if sole > 0.0 else -1.0


## Lay the quad out from the texture-pixel placement above. The mesh is a centred quad, so the
## node position is the texture centre: top-left = offset - size/2 (y-up), and the quad hangs
## down from there.
## The vertical scale currently on the quad: the idle cycle when `&groove=1` asked for it and
## 1.0 in every other case. `_place()` and `drawn_sole_m()` read this one number, so a grooved
## frame can never be measured against a sole it was not laid out with.
func _groove_len() -> float:
	return _groove_scale if _groove_on else 1.0


func _place() -> void:
	if quad == null or _mesh == null or mat.albedo_texture == null:
		return
	var w := float(mat.albedo_texture.get_width())
	var h := float(mat.albedo_texture.get_height())
	# PART XXI P4: the tuner's multiplier is applied to the SAME pixel size the sole is seated
	# with, so a tuned drawing grows and shrinks about its own sole (and about the origin on x,
	# i.e. its pivot) and can never slide or float. 1.0 without `&qa_tune=1`.
	var px := _pixel_size * MatchTuneTuner.multiplier(fighter.fighter_key,
		fighter.sprite.animation)
	# PART XXXVII: the idle cycle shrinks the drawing vertically only, about the measured sole
	# row, so the shoes stay on the sand and the body compresses into the knees. 1.0 with the
	# flag off, which makes the arithmetic below identical to the shipped layout.
	var groove := _groove_len()
	var size := Vector2(w, h) * px
	var left := _offset.x - (w * 0.5 if _centered else 0.0)
	var top := _offset.y + (h * 0.5 if _centered else 0.0)
	var where := Vector3(left * px + size.x * 0.5,
		top * px - size.y * 0.5, 0.0)
	# A measured sole row wins over the authored centre: put that row exactly on y 0. The
	# groove scales that row's offset, not the row itself: row `_sole_row` still lands on y 0.
	if _sole_row >= 0.0:
		where.y = (_sole_row - h * 0.5) * px * groove
	# Facing mirror is about the fighter's own origin, not the texture's centre: a drawing
	# whose body sits off-centre in its canvas must not jump to the other side of the
	# opponent when it turns (the hit-reaction side warp). The texture itself mirrors through
	# the UV flip below, which is the only mirroring Godot's billboard keeps. Only the 2D
	# match asks for this; the older roster fallback keeps its authored placement untouched.
	if _flip and match_2d:
		where.x = -where.x
	quad.position = where
	# The mesh is a unit quad, so the node scale carries the texture's size.
	# `billboard_keep_scale` keeps that scale when the quad turns to face the camera.
	quad.scale = Vector3(size.x, size.y * groove, 1.0)
	# Face mirroring is a UV flip, NOT a negative X on the node scale.
	# 2026-12-04: billboarding rebuilds the model-view basis from the camera and applies the node
	# scale through `length()` terms, which are always positive — so `scale.x = -size.x` drew the
	# drawing unmirrored on desktop and not at all under the compatibility renderer. `uv1_scale`
	# is a fragment-side transform and survives billboarding, so the fighter turns to face his
	# opponent on both sides of a side swap, exactly as the 2D sprite's `flip_h` mirrors it in
	# place (the drawn rect never moves; the silhouette mirrors inside it).
	var mirror := -1.0 if _flip else 1.0
	mat.uv1_scale = Vector3(mirror, 1.0, 1.0)
	mat.uv1_offset = Vector3(1.0 if _flip else 0.0, 0.0, 0.0)


## PART XXI P4 — the tuner's ghost. `on` shows a second, semi-transparent quad carrying the
## fighter's standing idle drawing (`texture`), laid out with the same rule as `_place()`: the
## sole row on Y = 0 and the drawing's own pivot column on the fighter's origin, so the ghost and
## the live drawing can be compared for head and body size without either one moving. Nothing
## here is read by combat, and with the tuner off the quad never exists.
func set_idle_ghost(on: bool, texture: Texture2D, pixel_size: float, sole_row: float,
		offset_x: float) -> void:
	_ghost_on = on
	_ghost_texture = texture
	_ghost_pixel_size = pixel_size
	_ghost_sole_row = sole_row
	_ghost_offset_x = offset_x
	if on and texture != null and pixel_size > 0.0:
		_ensure_ghost()
	if _ghost_quad != null:
		_ghost_quad.visible = on and texture != null and pixel_size > 0.0
		if _ghost_quad.visible:
			_ghost_mat.albedo_texture = texture
			_place_ghost()


func _ensure_ghost() -> void:
	if _ghost_quad != null:
		return
	_ghost_quad = MeshInstance3D.new()
	_ghost_quad.name = "FighterGhost"
	_ghost_quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ghost_quad.extra_cull_margin = 8.0
	_ghost_quad.mesh = _mesh
	_ghost_mat = StandardMaterial3D.new()
	_ghost_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_ghost_mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	_ghost_mat.billboard_keep_scale = true
	# Alpha BLEND, not scissor: the ghost is a see-through reference, not a cut-out body.
	_ghost_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_ghost_mat.albedo_color = Color(0.55, 0.95, 1.0, 0.38)
	_ghost_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	_ghost_mat.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	_ghost_mat.no_depth_test = false
	_ghost_quad.material_override = _ghost_mat
	add_child(_ghost_quad)
	_ghost_quad.visible = false


func _place_ghost() -> void:
	if _ghost_quad == null or _ghost_mat == null or _ghost_texture == null or _ghost_pixel_size <= 0.0:
		return
	var w := float(_ghost_texture.get_width())
	var h := float(_ghost_texture.get_height())
	var size := Vector2(w, h) * _ghost_pixel_size
	var where := Vector3(0.0, 0.0, 0.0)
	if _ghost_sole_row >= 0.0:
		where.y = (_ghost_sole_row - h * 0.5) * _ghost_pixel_size
	# The idle's own authored pivot column, mirrored the same way the live drawing is.
	where.x = _ghost_offset_x * _ghost_pixel_size
	var mirror := 1.0
	if _flip:
		where.x = -where.x
		mirror = -1.0
	# A hair in front of the fighting plane so the ghost reads over the body it is compared with.
	where.z = 0.012
	_ghost_quad.position = where
	_ghost_quad.scale = Vector3(size.x, size.y, 1.0)
	_ghost_mat.uv1_scale = Vector3(mirror, 1.0, 1.0)
	_ghost_mat.uv1_offset = Vector3(1.0 if mirror < 0.0 else 0.0, 0.0, 0.0)


## Every distinct drawing this billboard can be asked to show, in sheet order: the fighter's
## own SpriteFrames (K's eight chain animations included, once the chain sheet is built) with
## each texture counted once. The warm pass walks this list, so nothing has to know which
## animation names a fighter owns.
func drawings() -> Array:
	var out: Array = []
	if fighter == null or fighter.sprite == null or fighter.sprite.sprite_frames == null:
		return out
	var frames := fighter.sprite.sprite_frames
	var seen := {}
	for anim in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			var tex := frames.get_frame_texture(anim, i)
			if tex == null:
				continue
			var id := tex.get_instance_id()
			if seen.has(id):
				continue
			seen[id] = true
			out.append(tex)
	return out


## 2026-12-04 (`&perf=1` preload/warm): draw every one of those drawings once through this
## billboard's own quad and material, behind the LOADING overlay. That is what makes the first
## appearance of a drawing mid-match free: the texture is already uploaded and the unshaded
## billboard material has already been compiled for it. A drawn frame is awaited every few
## uploads so the GPU actually sees them; headless has no renderer, so it only assigns them.
## The fighter's current drawing is put back before this returns.
func warm_drawings() -> int:
	if mat == null:
		return 0
	var list := drawings()
	if list.is_empty():
		return 0
	var live := DisplayServer.get_name() != "headless"
	var previous := mat.albedo_texture
	var steps := 0
	for entry in list:
		# PART XXXVII: behind LOADING the candidate's mip chain is built here, not on the first
		# fight frame that shows the drawing. Flag off returns the drawing unchanged.
		mat.albedo_texture = Match2DArt.mip_texture(entry as Texture2D)
		# Measure this drawing's sole row here, behind LOADING, so the first frame that needs it
		# never pays for the alpha scan mid-round.
		Match2DArt.sole_row_for(fighter.fighter_key, anim_for_texture(entry as Texture2D), entry)
		steps += 1
		# PART XVII P1: one upload per frame. Each 6 MB upload is a synchronous driver call that
		# also has to compile the material's shader variant, and four of them inside a single frame
		# is long enough for a Chromebook's compositor to decide the tab has hung and stop drawing
		# the LOADING overlay. A frame per drawing is the same total work in ~1.5 s of very cheap
		# frames instead of a burst the GPU watchdog can kill.
		if live:
			await get_tree().process_frame
	if previous != null:
		mat.albedo_texture = previous
	# Force the next refresh to lay this frame out again, so the quad cannot be left holding
	# the last warmed drawing's placement.
	_anim = &""
	return steps


## The animation a drawing belongs to, for the warm pass's sole measurement. Any name works:
## the row is cached by texture, and the table only answers per animation, so the measurement
## walks every animation the sheet holds and takes the first that names this texture.
func anim_for_texture(tex: Texture2D) -> StringName:
	if tex == null or fighter == null or fighter.sprite == null \
			or fighter.sprite.sprite_frames == null:
		return &""
	var frames := fighter.sprite.sprite_frames
	for anim in frames.get_animation_names():
		for i in frames.get_frame_count(anim):
			if frames.get_frame_texture(anim, i) == tex:
				return anim
	return &""


## A unit quad (+Z facing, UVs the right way up) as an `ArrayMesh` rather than a `PrimitiveMesh`:
## the body here is the fighter's own illustrated frame, not programmer art, and the audit that
## forbids primitives on characters must keep applying to everything else.
func _unit_quad() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-0.5, -0.5, 0.0), Vector3(0.5, -0.5, 0.0),
		Vector3(0.5, 0.5, 0.0), Vector3(-0.5, 0.5, 0.0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

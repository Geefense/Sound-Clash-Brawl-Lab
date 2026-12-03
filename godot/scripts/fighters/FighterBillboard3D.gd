class_name FighterBillboard3D
extends Node3D
## 2.5D fallback for a roster entry with no 3D upload (L!kkle Moore, AGENTS.md §9 item 43).
##
## The fighter's existing `AnimatedSprite2D` is hidden by `BaseFighter.set_3d_presentation()`
## and its current frame is mirrored onto a camera-facing `Sprite3D` on the 3D fighting plane.
## That keeps the approved sprite art, the y 592 sole alignment and the whole shared FSM,
## while the arena, lights, camera and impact notes are true 3D. When his `.glb` arrives he
## moves to `FighterModel3D` with no combat change.

const PX_PER_M := 140.0
## Adult 3D models are authored at 1.55 m; the billboard keeps the roster's relative scale
## (L!kkle Moore is 82 % of an adult) instead of inheriting the 2D framing.
const ADULT_HEIGHT := 1.55

var fighter: BaseFighter = null
var sprite: Sprite3D = null
var triangles: int = 0
var model_height: float = 0.0
var _texture: Texture2D = null
var _anim: StringName = &""
var _frame: int = -1
var _flip: bool = false

## 2026-12-03 — real match 2D Feedback (`FighterRoster.USE_2D_FEEDBACK`, `&fighter=2d`).
## With `match_2d` on this node IS the 2D illustrated fighter in the real match: the
## fighter's own current sprite frame is drawn at the 1.542 m figure `FighterModel3D`
## measures on this arena, with the drawn sole on the sand. Which frame is on screen is
## still `BaseFighter`'s 2D sprite — the 8-drawing pitcher chain during K — so nothing
## here reads or writes a combat value.
var match_2d := false
## `FighterModel3D.measured_height()` for Feedback on the real TestArena, in metres.
const MATCH_2D_HEIGHT := 1.542
const FIGHTER_ART_SCALE := 1.24


func bind(target: BaseFighter, _key: StringName = &"") -> bool:
	fighter = target
	sprite = Sprite3D.new()
	sprite.name = "FighterBillboard"
	sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	sprite.shaded = false
	sprite.double_sided = true
	sprite.transparent = true
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = 0.22
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.centered = false
	sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sprite)
	_refresh(true)
	return sprite.texture != null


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


func model_source_label() -> String:
	return "2D sprite billboard (no 3D upload yet)"


func _process(_delta: float) -> void:
	if fighter != null and fighter.fighter_key == &"feedback" and Engine.get_process_frames() % 120 == 0:
		var msg := "m2d=%s vis=%s tree=%s pos=%s sprpos=%s size=%s ps=%.5f off=%s cen=%s fvis=%s anim=%s/%d" % [
			match_2d, visible, is_visible_in_tree(), global_position, sprite.position,
			str(sprite.texture.get_size()) if sprite.texture != null else "null",
			sprite.pixel_size, sprite.offset, sprite.centered,
			fighter.sprite.visible, fighter.sprite.animation, fighter.sprite.frame]
		JavaScriptBridge.eval("console.log('[qa2d] " + msg + "')", true)
	_refresh(false)


func _refresh(force: bool) -> void:
	if fighter == null or sprite == null or fighter.sprite == null:
		return
	var frames := fighter.sprite.sprite_frames
	if frames == null:
		return
	var anim := fighter.sprite.animation
	var frame := fighter.sprite.frame
	var flip := fighter.facing < 0
	if not force and anim == _anim and frame == _frame and flip == _flip:
		return
	var texture := frames.get_frame_texture(anim, frame)
	if texture == null:
		# A frame can still be unready when the arena binds this node (the web export
		# streams the sheet in). Do not latch the anim/frame/flip triple until a texture
		# exists, or the early-out above would skip this frame forever and the body would
		# never be drawn.
		_anim = &""
		return
	_anim = anim
	_frame = frame
	_flip = flip
	sprite.texture = texture
	sprite.flip_h = flip
	if match_2d:
		_refresh_match_2d()
		_texture = texture
		return
	# Normalise to the 3D plane instead of the old 2D camera framing: the roster's relative
	# stand height decides the target, so the kid stays visibly smaller than an adult.
	var relative := clampf(float(fighter.stand_size.y) / 160.0, 0.5, 1.25)
	model_height = ADULT_HEIGHT * relative
	sprite.pixel_size = model_height / maxf(float(texture.get_height()), 1.0)
	sprite.offset = Vector2(-texture.get_width() * 0.5, -texture.get_height())
	_texture = texture


## The 2D illustrated fighter: the drawn sole on y 0, every frame the same on-screen
## figure. Both numbers come from the fighter's own 2D transform, not from new art:
##   the offset is copied verbatim, so the sole lands exactly where the 2D sprite puts it;
##   figure px = ADULT_RENDER_HEIGHT × FIGHTER_ART_SCALE / scale.y — the 151 px figure
##   every BaseFighter animation is authored to draw at, the 8-drawing pitcher chain
##   included — so no drawing is bigger or smaller than the one before it and the whole
##   body matches the 1.542 m `FighterModel3D` measures on the real TestArena.
func _refresh_match_2d() -> void:
	# TEMP diagnostic: red and lifted, so a visible body proves this branch runs.
	sprite.no_depth_test = true
	sprite.render_priority = 1
	sprite.position = Vector3(0.0, 0.75, 0.0)
	sprite.modulate = Color(1.0, 0.25, 0.25)
	var scale := fighter.get("_anim_base_scale") as Vector2
	if scale == null or scale.y <= 0.0:
		scale = fighter.sprite.scale
	var figure := (FighterRoster.ADULT_RENDER_HEIGHT * FIGHTER_ART_SCALE
		/ maxf(scale.y, 0.0001))
	model_height = MATCH_2D_HEIGHT
	sprite.pixel_size = MATCH_2D_HEIGHT / maxf(figure, 1.0)
	sprite.centered = true
	sprite.offset = fighter.sprite.offset

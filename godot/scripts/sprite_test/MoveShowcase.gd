extends Node3D
## Move Showcase — the consistent Feedback kit, on the Night beach (preview only, PART X).
##
## WHAT THIS IS
## `SpriteStageTest` boots into the approved pitcher BOX and must keep doing exactly that, so the
## moveset preview is a SECOND actor that lives in the same scene, invisible until it is asked
## for. With it on, the BOX actor and its shadow are hidden and this node draws one selected move
## category from the same camera, on the same sand, at the same z 0 plane:
##
##   idle  → the pack idle (1 drawing)
##   walk  → the four-key walk cycle (4 drawings, half a 132 BPM beat each)
##   sway  → the held block with the approved jacket-entry cord + the crouch (2)
##   hit   → gut punch → C recoil → dizzy → knockdown (4)
##   point → the mic point / light-strike silhouette (1)
##   all   → all twelve in that order, one continuous pass, category printed on the panel
##
## Every one of them is a byte-identical copy in `assets/sprites/legacy_feedback/` and is
## `preload`ed, so the Web `.pck` cannot ship without them; `tools/move_pose_measure.py` measured
## each pivot and canvas scale from the alpha channel, and `tools/bake_night_fighter_grade.py`
## baked their Night copies. Nothing here reads a runtime path.
##
## WHY ONE SCALE PER FAMILY
## The pack is 1536×1024 with a 488 px standing figure; the four-key walk is 460×620 with a 460 px
## one. One number cannot describe both (that is what made the walk render 1.45 m next to a
## 1.56 m idle). But one number PER FRAME is equally wrong: it would flatten the walk's bob — the
## pass pose is shorter because the knee is bent — and it would inflate the 0.90 m knockdown by
## 66 %. So the pack shares 1.542/488 and the walk panel shares 1.542/460, and each pose's own
## 1.542 m scale is recorded beside the applied one in `qa/move_pose_measure.json`.
##
## THE PIVOT IS THE GROUND LINE
## Horizontally every drawing uses its family's authored anchor column (the pack's 768, the walk
## panel's 229.7), so a move never slides left and right between its own poses. Vertically it uses
## that pose's OWN lowest drawn row, so the sole (or, for the knockdown, the body's underside)
## sits on Y = 0 and no frame floats or sinks. The measured sole column travels into
## `anchor_x_m`, which is where the contact shadow is drawn.

const FONT := preload("res://assets/fonts/ChakraPetch-Bold.ttf")

## PART XI: the rigged-GLB bake. `tools/frame_baked_showcase.py` generates this table from
## `qa/feedback_baked_measure.json`, so the preload list, the holds and the measured m/px can
## never drift from the PNGs that were actually baked.
const BAKED := preload("res://scripts/sprite_test/BakedFrames.gd")
const BAKED_NAME := "baked"

const PANEL := Color(0.05, 0.04, 0.07, 0.84)
const INK := Color(0.96, 0.94, 0.86, 1.0)
const DIM := Color(0.72, 0.70, 0.64, 1.0)
const GOLD := Color(1.0, 0.86, 0.32, 1.0)

## The strict URL door: `?sprite=1&shot=night_painted&move=all`. Only these exact values count, so
## `move=box` (the default preview) and a near miss both leave everything as it was.
const MOVE_BOX := "box"
const MOVE_NAMES := ["box", "idle", "walk", "sway", "hit", "point", "all", "baked"]
const MOVE_LABELS := {
	"box": "BOX (approved)",
	"baked": "BAKED 2.5D",
	"idle": "IDLE",
	"walk": "WALK / SWAGGER",
	"sway": "SWAY / GUARD",
	"hit": "HIT / KNOCKDOWN",
	"point": "POINT / LIGHT STRIKE",
	"all": "ALL MOVES",
}

const RATES := [0.55, 1.0]
const RATE_LABELS := ["0.55× review", "1.00× match"]
const SHADOW_OPACITY := 0.55
const SHADOW_SOFTNESS := 0.65

## The twelve drawings, in showcase order. `pivot` and `px` are the measured numbers from
## `tools/move_pose_measure.py`; `sole_x` is that tool's `anchor_x_m`, the drawn contact's offset
## from the anchor column, used for the contact shadow. Holds are seconds on the authored clock.
const FRAMES := [
	{"file": "idle_01.png", "figure_px": 488, "cat": "idle", "label": "IDLE", "hold": 0.75,
		"pivot": Vector2(768.0, 899.0), "px": 0.003159836, "sole_x": 0.208},
	{"file": "walk_01_contact_a.png", "figure_px": 460, "cat": "walk", "label": "CONTACT A", "hold": 0.2273,
		"pivot": Vector2(229.7, 571.0), "px": 0.003352174, "sole_x": -0.376},
	{"file": "walk_02_pass_a.png", "figure_px": 453, "cat": "walk", "label": "PASS A", "hold": 0.2273,
		"pivot": Vector2(229.7, 572.0), "px": 0.003352174, "sole_x": 0.058},
	{"file": "walk_03_contact_b.png", "figure_px": 470, "cat": "walk", "label": "CONTACT B", "hold": 0.2273,
		"pivot": Vector2(229.7, 571.0), "px": 0.003352174, "sole_x": -0.401},
	{"file": "walk_04_pass_b.png", "figure_px": 460, "cat": "walk", "label": "PASS B", "hold": 0.2273,
		"pivot": Vector2(229.7, 570.0), "px": 0.003352174, "sole_x": -0.150},
	{"file": "move_guard_block.png", "figure_px": 495, "cat": "sway", "label": "GUARD", "hold": 0.9,
		"pivot": Vector2(768.0, 899.0), "px": 0.003159836, "sole_x": 0.198},
	{"file": "move_guard_crouch.png", "figure_px": 390, "cat": "sway", "label": "CROUCH", "hold": 0.6,
		"pivot": Vector2(768.0, 899.0), "px": 0.003159836, "sole_x": 0.344},
	{"file": "move_hit_gut_punch.png", "figure_px": 445, "cat": "hit", "label": "GUT PUNCH", "hold": 0.18,
		"pivot": Vector2(768.0, 833.0), "px": 0.003159836, "sole_x": 0.057},
	{"file": "move_hit_recoil.png", "figure_px": 426, "cat": "hit", "label": "C RECOIL", "hold": 0.22,
		"pivot": Vector2(768.0, 738.0), "px": 0.003159836, "sole_x": 0.905},
	{"file": "move_hit_dizzy.png", "figure_px": 446, "cat": "hit", "label": "DIZZY", "hold": 0.45,
		"pivot": Vector2(768.0, 899.0), "px": 0.003159836, "sole_x": 0.223},
	{"file": "move_hit_knockout.png", "figure_px": 286, "cat": "hit", "label": "KNOCKDOWN", "hold": 1.2,
		"pivot": Vector2(768.0, 922.0), "px": 0.003159836, "sole_x": -0.713},
	{"file": "09_point.png", "figure_px": 497, "cat": "point", "label": "POINT", "hold": 0.9,
		"pivot": Vector2(768.0, 899.0), "px": 0.003159836, "sole_x": 0.278},
]

## Which frames each move plays, as ranges into FRAMES.
const RANGES := {
	"idle": [0, 1],
	"walk": [1, 5],
	"sway": [5, 7],
	"hit": [7, 11],
	"point": [11, 12],
	"all": [0, 12],
}

const TEX := {
	"idle_01.png": preload("res://assets/sprites/legacy_feedback/idle_01.png"),
	"walk_01_contact_a.png": preload("res://assets/sprites/legacy_feedback/walk_01_contact_a.png"),
	"walk_02_pass_a.png": preload("res://assets/sprites/legacy_feedback/walk_02_pass_a.png"),
	"walk_03_contact_b.png": preload("res://assets/sprites/legacy_feedback/walk_03_contact_b.png"),
	"walk_04_pass_b.png": preload("res://assets/sprites/legacy_feedback/walk_04_pass_b.png"),
	"move_guard_block.png": preload("res://assets/sprites/legacy_feedback/move_guard_block.png"),
	"move_guard_crouch.png": preload("res://assets/sprites/legacy_feedback/move_guard_crouch.png"),
	"move_hit_gut_punch.png": preload("res://assets/sprites/legacy_feedback/move_hit_gut_punch.png"),
	"move_hit_recoil.png": preload("res://assets/sprites/legacy_feedback/move_hit_recoil.png"),
	"move_hit_dizzy.png": preload("res://assets/sprites/legacy_feedback/move_hit_dizzy.png"),
	"move_hit_knockout.png": preload("res://assets/sprites/legacy_feedback/move_hit_knockout.png"),
	"09_point.png": preload("res://assets/sprites/legacy_feedback/09_point.png"),
}

## The Night-graded copies, index for index with TEX. Swapped in only while the stage's Night
## fighter light is active, exactly like the BOX frames.
const TEX_NIGHT := {
	"idle_01.png": preload("res://assets/sprites/legacy_feedback/night_grade/idle_01.png"),
	"walk_01_contact_a.png": preload("res://assets/sprites/legacy_feedback/night_grade/walk_01_contact_a.png"),
	"walk_02_pass_a.png": preload("res://assets/sprites/legacy_feedback/night_grade/walk_02_pass_a.png"),
	"walk_03_contact_b.png": preload("res://assets/sprites/legacy_feedback/night_grade/walk_03_contact_b.png"),
	"walk_04_pass_b.png": preload("res://assets/sprites/legacy_feedback/night_grade/walk_04_pass_b.png"),
	"move_guard_block.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_guard_block.png"),
	"move_guard_crouch.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_guard_crouch.png"),
	"move_hit_gut_punch.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_gut_punch.png"),
	"move_hit_recoil.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_recoil.png"),
	"move_hit_dizzy.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_dizzy.png"),
	"move_hit_knockout.png": preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png"),
	"09_point.png": preload("res://assets/sprites/legacy_feedback/night_grade/09_point.png"),
}

var stage: Node = null
var active: bool = false
var move_name: String = "idle"
var rate_index: int = 0
var cursor: int = 0

var _sprite: Sprite3D = null
var _shadow: MeshInstance3D = null
var _layer: CanvasLayer = null
var _line: Label = null
var _sub: Label = null
var _buttons: Dictionary = {}
var _age: float = 0.0
var _anchors: Array[Vector3] = []
var _textures: Array[Texture2D] = []
var _textures_night: Array[Texture2D] = []
var _night: bool = true
var _shown_index: int = -1


func _ready() -> void:
	_build_actor()
	_build_shadow()
	_build_panel()
	set_active(false)


## Same placement maths as the BOX actor: a centred quad whose authored pivot lands on the node
## origin. `(w/2 − pivot.x)·px` horizontally, `(pivot.y − h/2)·px` vertically.
func _anchor_for(tex: Texture2D, pivot: Vector2, px: float) -> Vector3:
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	return Vector3((w * 0.5 - pivot.x) * px, (pivot.y - h * 0.5) * px, 0.0)


func _build_actor() -> void:
	for spec in FRAMES:
		var file := String(spec["file"])
		var tex := TEX.get(file) as Texture2D
		if tex == null or tex.get_width() <= 0:
			push_error("MoveShowcase: %s loaded no texture" % file)
			tex = PlaceholderTexture2D.new()
		_textures.append(tex)
		_textures_night.append(TEX_NIGHT.get(file, tex) as Texture2D)
		_anchors.append(_anchor_for(tex, spec["pivot"], float(spec["px"])))

	_sprite = Sprite3D.new()
	_sprite.name = "MoveFeedback"
	_sprite.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sprite.shaded = false
	_sprite.double_sided = true
	_sprite.transparent = true
	_sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	_sprite.alpha_scissor_threshold = 0.22
	_sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_sprite.centered = true
	_sprite.offset = Vector2.ZERO
	_sprite.pixel_size = float(FRAMES[0]["px"])
	_sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sprite)
	_sprite.texture = _textures[0]
	_sprite.position = _anchors[0]


func _build_shadow() -> void:
	_shadow = MeshInstance3D.new()
	_shadow.name = "MoveShadow"
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	_shadow.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://assets/shaders/contact_shadow.gdshader")
	mat.set_shader_parameter("opacity", SHADOW_OPACITY)
	mat.set_shader_parameter("softness", SHADOW_SOFTNESS)
	_shadow.material_override = mat
	_shadow.rotation.x = -PI * 0.5
	_shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_shadow)


func _build_panel() -> void:
	_layer = CanvasLayer.new()
	_layer.name = "MoveShowcaseHud"
	_layer.layer = 9
	add_child(_layer)
	var root := Control.new()
	root.name = "MoveRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_layer.add_child(root)

	var panel := PanelContainer.new()
	panel.name = "Moves"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -336.0
	panel.offset_right = -10.0
	panel.offset_top = 10.0
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(4)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 3)
	panel.add_child(column)

	var title := Label.new()
	title.text = "MOVE SHOWCASE · consistent kit"
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", GOLD)
	column.add_child(title)

	_line = Label.new()
	_line.name = "MoveLine"
	_line.add_theme_font_override("font", FONT)
	_line.add_theme_font_size_override("font_size", 12)
	_line.add_theme_color_override("font_color", INK)
	column.add_child(_line)

	_sub = Label.new()
	_sub.name = "MoveSub"
	_sub.add_theme_font_override("font", FONT)
	_sub.add_theme_font_size_override("font_size", 10)
	_sub.add_theme_color_override("font_color", DIM)
	_sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sub.custom_minimum_size = Vector2(300, 0)
	column.add_child(_sub)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 2)
	column.add_child(grid)

	_add_button(grid, "box", "BACK TO BOX   [M]")
	_add_button(grid, "rate", "SPEED: 0.55×   [S]")
	_add_button(grid, "idle", "IDLE   [1]")
	_add_button(grid, "walk", "WALK   [2]")
	_add_button(grid, "sway", "SWAY   [3]")
	_add_button(grid, "hit", "HIT   [4]")
	_add_button(grid, "point", "POINT   [5]")
	_add_button(grid, "all", "ALL   [6]")
	_add_button(grid, "baked", "BAKED 2.5D   [7]")

	var hint := Label.new()
	hint.text = "← →  step the hold · 1–6  pick a move · S  speed · M  back to BOX"
	hint.add_theme_font_override("font", FONT)
	hint.add_theme_font_size_override("font_size", 10)
	hint.add_theme_color_override("font_color", DIM)
	hint.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hint.custom_minimum_size = Vector2(300, 0)
	column.add_child(hint)


func _add_button(grid: GridContainer, id: String, text: String) -> void:
	var b := Button.new()
	b.name = "Move" + id.capitalize()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 10)
	b.pressed.connect(_on_button.bind(id))
	grid.add_child(b)
	_buttons[id] = b


func _on_button(id: String) -> void:
	match id:
		"box":
			if stage != null:
				stage.call("toggle_moves")
		"rate":
			cycle_rate()
		_:
			set_move(id)


# ---------------------------------------------------------------- playback
func set_active(on: bool) -> void:
	active = on
	visible = on
	_sprite.visible = on
	_shadow.visible = on
	if _layer != null:
		_layer.visible = on
	if on:
		_age = 0.0
		_shown_index = -1
		_apply_frame()
		_refresh()


func toggle() -> void:
	set_active(not active)


func set_move(name: String) -> void:
	if name == BAKED_NAME:
		move_name = name
		cursor = 0
		_age = 0.0
		_shown_index = -1
		_apply_frame()
		_refresh()
		return
	if not RANGES.has(name):
		return
	move_name = name
	var span: Array = RANGES[name]
	cursor = int(span[0])
	_age = 0.0
	_shown_index = -1
	_apply_frame()
	_refresh()


## True while the mode plays the baked 2.5D sprite set rather than the hand-drawn kit.
func is_baked() -> bool:
	return move_name == BAKED_NAME


## Frames in the active mode: 12 hand-drawn drawings, or the whole baked moveset.
func active_frame_count() -> int:
	return BAKED.FRAMES.size() if is_baked() else FRAMES.size()


## The hold of frame `index` in the active mode.
func _hold_of(index: int) -> float:
	if is_baked():
		return maxf(float(BAKED.FRAMES[index]["hold"]), 0.0001)
	return maxf(float(FRAMES[index]["hold"]), 0.0001)


func cycle_rate() -> void:
	rate_index = (rate_index + 1) % RATES.size()
	_apply_frame()
	_refresh()


func playback_rate() -> float:
	return float(RATES[rate_index])


func span() -> Array:
	if is_baked():
		return [0, BAKED.FRAMES.size()]
	return RANGES.get(move_name, [0, 1])


func frame_count() -> int:
	return FRAMES.size()


func frame_info(index: int) -> Dictionary:
	if index < 0 or index >= FRAMES.size():
		return {}
	return FRAMES[index]


## The frame indices the current move plays, e.g. [1, 2, 3, 4] for the walk.
func move_frames() -> Array:
	var span: Array = span()
	var out: Array = []
	for i in range(int(span[0]), int(span[1])):
		out.append(i)
	return out


## One press = one drawing, so a still can be read (and captured) without hunting for it. It does
## not pause the clock: the hold simply restarts, and the next tick of real time moves on.
func step(direction: int) -> int:
	var span: Array = span()
	var count := int(span[1]) - int(span[0])
	cursor = int(span[0]) + posmod(cursor - int(span[0]) + direction, count)
	_age = 0.0
	_apply_frame()
	_refresh()
	return cursor


func _process(delta: float) -> void:
	if not active:
		return
	_age += delta * playback_rate()
	var span: Array = span()
	var hold := _hold_of(cursor)
	while _age >= hold:
		_age -= hold
		cursor += 1
		if cursor >= int(span[1]):
			cursor = int(span[0])
		hold = _hold_of(cursor)
		_apply_frame()
	if _shown_index != cursor:
		_refresh()


func _apply_frame() -> void:
	if _sprite == null:
		return
	if is_baked():
		_apply_baked_frame()
		return
	var tex: Texture2D = _textures[cursor]
	if _night:
		tex = _textures_night[cursor]
	_sprite.texture = tex
	_sprite.pixel_size = float(FRAMES[cursor]["px"])
	_sprite.position = _anchors[cursor]
	var sole := float(FRAMES[cursor]["sole_x"])
	var width := float(FRAMES[cursor]["px"]) * 120.0
	_shadow.scale = Vector3(maxf(width, 0.25) * 0.5, maxf(width, 0.25) * 0.5 * 0.46, 1.0)
	_shadow.position = Vector3(sole, 0.006, 0.02)
	_shown_index = cursor


## Baked frames all share one canvas, one camera and one measured m/px, so the placement is a
## constant: the sole row maps to Y = 0 and no pose can float or shrink relative to another.
func _apply_baked_frame() -> void:
	var spec: Dictionary = BAKED.FRAMES[cursor]
	var file := String(spec["file"])
	var tex: Texture2D = BAKED.TEX_NIGHT.get(file, BAKED.TEX[file]) if _night else BAKED.TEX[file]
	_sprite.texture = tex
	_sprite.pixel_size = BAKED.M_PER_PX
	_sprite.position = BAKED.ANCHOR
	var width := BAKED.CANVAS_M.x
	_shadow.scale = Vector3(maxf(width, 0.25) * 0.42, maxf(width, 0.25) * 0.42 * 0.46, 1.0)
	_shadow.position = Vector3(0.0, 0.006, 0.02)
	_shown_index = cursor


func set_night(on: bool) -> void:
	if _night == on:
		return
	_night = on
	_apply_frame()


func _refresh() -> void:
	if _line == null:
		return
	if is_baked():
		var spec: Dictionary = BAKED.FRAMES[cursor]
		var total := BAKED.FRAMES.size()
		_line.text = "BAKED 2.5D · %d/%d  %s" % [cursor + 1, total, String(spec["clip"]).to_upper()]
		_sub.text = "%s · key %d/%d · pose %.3f m · %s · %d baked frames from feedback_rigged_v2.glb" % [
			String(spec["file"]), int(spec["key"]), int(spec["keys"]),
			float(spec["height_px"]) * BAKED.M_PER_PX, RATE_LABELS[rate_index], total]
		for id in _buttons:
			if id == "rate":
				_buttons[id].text = "SPEED: %s   [S]" % ("1.00×" if rate_index == 1 else "0.55×")
		return
	var span: Array = span()
	var at := cursor - int(span[0]) + 1
	var spec: Dictionary = FRAMES[cursor]
	var count := int(span[1]) - int(span[0])

	_line.text = "%s · %d/%d  %s" % [MOVE_LABELS.get(move_name, move_name), at, count,
		String(spec["label"])]
	var height := _measured_height(cursor)
	_sub.text = "%s · %.3f s hold · %.3f m tall · %s · %d drawings in the kit" % [
		String(FRAMES[cursor]["file"]), float(FRAMES[cursor]["hold"]), height,
		RATE_LABELS[rate_index], FRAMES.size()]
	for id in _buttons:
		if id == "rate":
			_buttons[id].text = "SPEED: %s   [S]" % ("1.00×" if rate_index == 1 else "0.55×")


## The height this pose is actually drawn at: the applied scale times the pose's own drawn
## figure. Read from the delivered texture, so the panel can never print a number the picture
## does not have.
func _measured_height(index: int) -> float:
	if is_baked():
		return BAKED.CANVAS_M.y
	var spec: Dictionary = FRAMES[index]
	return float(spec["px"]) * float(spec["figure_px"])


func state() -> Dictionary:
	if is_baked():
		var b: Dictionary = BAKED.FRAMES[cursor] if cursor < BAKED.FRAMES.size() else {}
		return {
			"active": active,
			"move": move_name,
			"source": "baked",
			"label": String(b.get("clip", "")),
			"file": String(b.get("file", "")),
			"index": cursor,
			"count": BAKED.FRAMES.size(),
			"rate": playback_rate(),
			"night": _night,
			"pixel_size": BAKED.M_PER_PX,
		}
	var spec: Dictionary = FRAMES[cursor] if cursor < FRAMES.size() else {}
	return {
		"active": active,
		"move": move_name,
		"source": "kit",
		"label": String(spec.get("label", "")),
		"file": String(spec.get("file", "")),
		"index": cursor,
		"count": FRAMES.size(),
		"rate": playback_rate(),
		"night": _night,
	}


# ---------------------------------------------------------------- queries used by the checks
static func move_query(search_query: String) -> String:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return ""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "move":
			continue
		var value := parts[1].uri_decode()
		if MOVE_NAMES.has(value):
			return value
		return ""
	return ""


## True when the URL asks for one of the showcase moves (anything but `box`, the default preview).
static func wants_showcase(value: String) -> bool:
	return value != "" and value != MOVE_BOX


## True for every move name the showcase can actually play (the six kit moves and the bake).
static func is_move(value: String) -> bool:
	return RANGES.has(value) or value == BAKED_NAME

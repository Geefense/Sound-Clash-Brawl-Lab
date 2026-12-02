extends CanvasLayer
## Compact preview HUD for `SpriteStageTest` (preview only). No `class_name`: the production
## export strips this file, and a global class would leave it registered in the shared cache.
##
## Every diagnostic control is an on-screen Button or Slider so the test can be driven by touch
## on a Chromebook or an iPhone; the keyboard shortcut is printed on the button. The panel is
## built ONCE (`_ready`), and `refresh()` / `refresh_status()` only rewrite text, so playback
## never allocates Controls. Shortcuts avoid F4/F6/F7/F8/F10 and the browser's own F-keys.
##
## The status line and the captured contact strip live at the bottom, clear of the fighter's
## head at the fight camera.

const FONT := preload("res://assets/fonts/ChakraPetch-Bold.ttf")

## The dual-row LED band inside the delivered 2172×724 canvas (measured alpha bbox: columns
## 107…2066, rows 265…460). Cropping to it keeps the preview a thin stereo meter instead of a
## 724 px tall card of empty transparency, and both LED rows stay inside the region.
const VU_REGION := Rect2(107, 265, 1960, 196)

const PANEL := Color(0.05, 0.04, 0.07, 0.84)
const INK := Color(0.96, 0.94, 0.86, 1.0)
const DIM := Color(0.72, 0.70, 0.64, 1.0)
const GOLD := Color(1.0, 0.86, 0.32, 1.0)

var stage: Node = null
## The scene's own `preload` of the delivered LED VU bar; `SpriteStageTest._build_hud` assigns
## it before the HUD enters the tree, so one texture object is shared by the scene and its check.
var vu_texture: Texture2D = null

var _buttons: Dictionary = {}
var _panel: PanelContainer = null
var _restore: Button = null
var _legend: Label = null
## True when the control panel and the meter are drawn (O collapses them for a capture).
var hud_visible: bool = true
var _load: Label = null
var _status: Label = null
var _variant: Label = null
var _sheet: TextureRect = null
var _sheet_caption: Label = null
var _vu: TextureRect = null
var _vu_caption: Label = null
## PART V: the practice drill's own panel. The review controls are hidden while the drill runs,
## so the only things on the frame are the two touch buttons and the attempt readout.
var _drill_panel: PanelContainer = null
var _drill_attempt: Label = null
var _drill_result: Label = null
var _drill_counts: Label = null
var _drill_mode: bool = false
var _drill_rects: Button = null
## PART W: the gym overlay's five layer switches. The panel exists only while the overlay is
## on; the master button lives in the review grid, so the HUD stays unchanged when it is off.
var _overlay_panel: PanelContainer = null
var _overlay_layer_buttons: Dictionary = {}


func _ready() -> void:
	layer = 8
	var root := Control.new()
	root.name = "HudRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var panel := PanelContainer.new()
	panel.name = "Controls"
	panel.position = Vector2(10, 10)
	_panel = panel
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
	title.text = "SPRITE STAGE TEST · illustrated Feedback on the 3D beach"
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", GOLD)
	column.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 2)
	column.add_child(grid)

	_add_button(grid, "stage", "Q")
	_add_button(grid, "sand", "A")
	_add_button(grid, "booth", "E")
	_add_button(grid, "speakers", "Y")
	_add_button(grid, "walls", "R")
	_add_button(grid, "deck", "D")
	_add_button(grid, "camera", "C")
	_add_button(grid, "shadow", "V")
	_add_button(grid, "light", "L")
	_add_button(grid, "footwork", "F")
	_add_button(grid, "sprite", "G")
	_add_button(grid, "flip", "X")
	_add_button(grid, "filter", "T")
	_add_button(grid, "pause", "SPACE")
	_add_button(grid, "speed", "S")
	# The timing comparison is a first-class touch control (PART T): A is the default, B holds the
	# peak knee lift one tick longer, and the 4311 fallback is URL-only on purpose.
	_add_button(grid, "timing", "K")
	_add_button(grid, "prev", "←")
	_add_button(grid, "next", "→")
	_add_button(grid, "ghost", "H")
	_add_button(grid, "capture", "P")
	_add_button(grid, "hud", "O")
	# PART X: the moveset preview. Opening it hides the BOX actor; the panel it brings has its own
	# touch buttons, so the review controls here stay exactly as they were.
	_add_button(grid, "moves", "M")
	# PART XI: the rigged-GLB bake, one press away from the hand-drawn kit.
	_add_button(grid, "baked", "7")
	_add_button(grid, "overlay", "U")

	_add_slider(column, "manual speed (m/s)", 0.0, 3.0, 0.01,
		float(stage.get("manual_speed")) if stage != null else 1.62, _on_manual_speed)
	_add_slider(column, "ellipse offset x (m)", -0.6, 0.6, 0.01,
		float(stage.get("ellipse_offset")) if stage != null else 0.0, _on_ellipse_offset)
	_add_slider(column, "ellipse size (m)", 0.15, 1.4, 0.01,
		float(stage.get("ellipse_size")) if stage != null else 0.45, _on_ellipse_size)
	_add_slider(column, "ellipse opacity", 0.0, 1.0, 0.01,
		float(stage.get("ellipse_opacity")) if stage != null else 0.55, _on_ellipse_opacity)

	var legend := Label.new()
	legend.name = "Legend"
	legend.text = "FX OFF · one actor · fight camera · NIGHT · BOX-only loop. R = 2D Jamaican walls, Y = 3D towers. A = sand, Q = backdrop (toggle them apart to inspect the shoreline). D = reserved DJ-deck footprint (off). 1–8 = hold a still frame and report its tick. S = 0.55× review → 1.00× full match → 0.25× close review, where the knee-lift settle is one tick per step (four ticks at 0.25×). O = hide the HUD for a clean capture. Touch or keys; no F-keys are bound."
	legend.add_theme_font_override("font", FONT)
	legend.add_theme_font_size_override("font_size", 10)
	legend.add_theme_color_override("font_color", DIM)
	# Wrapped to the same width as the status line. As one unwrapped line it forced the panel to
	# 807 px of the 1280 px frame — the debug panel covered two thirds of the stage it exists to
	# show, including the whole screen footprint of the left speaker wall.
	legend.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	legend.custom_minimum_size = Vector2(470, 0)
	_legend = legend
	column.add_child(legend)

	# Frame/template readout: "FRAMES 10/10 PNGs · all imported". It is the one line that says the
	# illustrated art actually made it into the build — an empty or 0×0 texture can never draw.
	_load = Label.new()
	_load.name = "Frames"
	_load.add_theme_font_override("font", FONT)
	_load.add_theme_font_size_override("font_size", 10)
	_load.add_theme_color_override("font_color", GOLD)
	column.add_child(_load)

	_status = Label.new()
	_status.name = "Status"
	_status.add_theme_font_override("font", FONT)
	_status.add_theme_font_size_override("font_size", 12)
	_status.add_theme_color_override("font_color", INK)
	# Inside the panel, directly under PAUSE / RATE / PREV / NEXT. As a free label at y 700 of the
	# stretched layer it was clipped below the Web preview's visible area, so the pose / tick /
	# playback-speed readout the buttons drive could not be read in the browser at all. Wrapping
	# keeps the panel no wider than its own legend.
	_status.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_status.custom_minimum_size = Vector2(470, 0)
	column.add_child(_status)

	# Which timing variant is playing, and the authored tick range of the drawing on screen — the
	# number a review quotes, regardless of whether it is watched at 0.25x or 1.00x.
	_variant = Label.new()
	_variant.name = "Variant"
	_variant.text = "TIMING A · 3222"
	_variant.add_theme_font_override("font", FONT)
	_variant.add_theme_font_size_override("font_size", 11)
	_variant.add_theme_color_override("font_color", GOLD)
	_variant.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_variant.custom_minimum_size = Vector2(470, 0)
	column.add_child(_variant)

	# Delivered dual-row LED VU bar (owner request, 2026-11-29). A static, read-only preview in
	# the bottom-left corner: below the control panel, clear of the contact-sheet strip on the
	# right, and outside every button and slider rect — it reports the delivered art, and it is
	# never a control. `VU_REGION` crops the canvas to the two LED rows.
	_vu_caption = Label.new()
	_vu_caption.name = "VuCaption"
	_vu_caption.add_theme_font_override("font", FONT)
	_vu_caption.add_theme_font_size_override("font_size", 10)
	_vu_caption.add_theme_color_override("font_color", DIM)
	if vu_texture != null:
		_vu_caption.text = "LED VU · dual row L/R · led_vu_bar.png %d×%d" % [
			vu_texture.get_width(), vu_texture.get_height()]
		var band := AtlasTexture.new()
		band.atlas = vu_texture
		band.region = VU_REGION
		_vu = TextureRect.new()
		_vu.name = "VuMeter"
		_vu.texture = band
		_vu.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		_vu.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		_vu.position = Vector2(10, 540)
		_vu.size = Vector2(300, 30)
		_vu.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
		_vu.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(_vu)
	else:
		_vu_caption.text = "LED VU · led_vu_bar.png MISSING"
	_vu_caption.position = Vector2(10, 576)
	root.add_child(_vu_caption)

	# The way back from `toggle_hud`: with the panel and the meter collapsed this single button is
	# all that is drawn, so a touch-only Chromebook or iPhone can restore the controls too.
	_restore = Button.new()
	_restore.name = "ShowHud"
	_restore.custom_minimum_size = Vector2(132, 22)
	_restore.focus_mode = Control.FOCUS_NONE
	_restore.add_theme_font_override("font", FONT)
	_restore.add_theme_font_size_override("font_size", 10)
	_restore.position = Vector2(10, 10)
	_restore.visible = false
	_restore.text = "SHOW HUD   [O]"
	_restore.pressed.connect(toggle_hud)
	root.add_child(_restore)

	_build_drill_panel(root)
	_build_overlay_panel(root)

	_sheet = TextureRect.new()
	_sheet.name = "ContactSheet"
	_sheet.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_sheet.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT
	_sheet.size = Vector2(640, 90)
	_sheet.position = Vector2(628, 600)
	_sheet.visible = false
	root.add_child(_sheet)

	_sheet_caption = Label.new()
	_sheet_caption.add_theme_font_override("font", FONT)
	_sheet_caption.add_theme_font_size_override("font_size", 10)
	_sheet_caption.add_theme_color_override("font_color", DIM)
	_sheet_caption.position = Vector2(628, 694)
	root.add_child(_sheet_caption)

	refresh()


## The drill's on-screen controls. Two large buttons and three lines of readout, deliberately
## thumb-sized: BOX is the real K action and RESET re-marks the fighters and flips the spacing.
func _build_drill_panel(root: Control) -> void:
	var panel := PanelContainer.new()
	panel.name = "Drill"
	# Left of Feedback and above the sand at his feet: the second button can never float off the
	# panel the way a 620 px row did inside a 1280 px frame.
	panel.position = Vector2(10, 300)
	panel.custom_minimum_size = Vector2(470, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(4)
	style.content_margin_left = 10
	style.content_margin_right = 10
	style.content_margin_top = 8
	style.content_margin_bottom = 8
	panel.add_theme_stylebox_override("panel", style)
	panel.visible = false
	_drill_panel = panel
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)

	var title := Label.new()
	title.text = "BOX PRACTICE · FEEDBACK vs STATIONARY DEFENDER"
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", 12)
	title.add_theme_color_override("font_color", GOLD)
	column.add_child(title)

	_drill_attempt = Label.new()
	_drill_attempt.name = "DrillAttempt"
	_drill_attempt.add_theme_font_override("font", FONT)
	_drill_attempt.add_theme_font_size_override("font_size", 11)
	_drill_attempt.add_theme_color_override("font_color", DIM)
	_drill_attempt.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_drill_attempt.custom_minimum_size = Vector2(450, 0)
	column.add_child(_drill_attempt)

	_drill_result = Label.new()
	_drill_result.name = "DrillResult"
	_drill_result.add_theme_font_override("font", FONT)
	_drill_result.add_theme_font_size_override("font_size", 15)
	_drill_result.add_theme_color_override("font_color", INK)
	_drill_result.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_drill_result.custom_minimum_size = Vector2(450, 0)
	column.add_child(_drill_result)

	_drill_counts = Label.new()
	_drill_counts.name = "DrillCounts"
	_drill_counts.add_theme_font_override("font", FONT)
	_drill_counts.add_theme_font_size_override("font_size", 10)
	_drill_counts.add_theme_color_override("font_color", DIM)
	_drill_counts.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_drill_counts.custom_minimum_size = Vector2(450, 0)
	column.add_child(_drill_counts)

	# Stacked full-width buttons: a thumb can hit either one on a phone, and neither can
	# overflow the panel.
	var stack := VBoxContainer.new()
	stack.add_theme_constant_override("separation", 6)
	column.add_child(stack)
	stack.add_child(_drill_button("THROW THE BOX   [K]", true, _on_drill_box, 450.0))
	stack.add_child(_drill_button("RESET / CHANGE SPACING   [R]", false, _on_drill_reset, 450.0))
	_drill_rects = _drill_button("PROPOSED RECTS: OFF   [P]", false, _on_drill_rects, 450.0)
	stack.add_child(_drill_rects)


func _drill_button(text: String, primary: bool, handler: Callable, width: float) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(width, 46)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 15)
	b.add_theme_color_override("font_color", Color(0.05, 0.04, 0.07) if primary else INK)
	if primary:
		var style := StyleBoxFlat.new()
		style.bg_color = GOLD
		style.set_corner_radius_all(3)
		b.add_theme_stylebox_override("normal", style)
	b.pressed.connect(handler)
	return b


func _on_drill_box() -> void:
	if stage != null:
		stage.call("drill_press_box")


func _on_drill_reset() -> void:
	if stage != null:
		stage.call("drill_reset")


func _on_drill_rects() -> void:
	if stage != null:
		stage.call("drill_toggle_rects")


## The drill switch's own label, rewritten by the drill's refresh (never per frame).
func set_drill_rects(on: bool) -> void:
	if _drill_rects != null:
		_drill_rects.text = "PROPOSED RECTS: %s   [P]" % _on_off(on)
		_drill_rects.add_theme_color_override("font_color", GOLD if on else INK)


## The overlay's own touch panel. It sits clear of the review panel and the VU strip, and it
## only appears with the overlay, so the OFF state draws nothing new.
func _build_overlay_panel(root: Control) -> void:
	var panel := PanelContainer.new()
	panel.name = "OverlayLayers"
	panel.position = Vector2(510, 560)
	panel.custom_minimum_size = Vector2(320, 0)
	var style := StyleBoxFlat.new()
	style.bg_color = PANEL
	style.set_corner_radius_all(4)
	style.content_margin_left = 8
	style.content_margin_right = 8
	style.content_margin_top = 6
	style.content_margin_bottom = 6
	panel.add_theme_stylebox_override("panel", style)
	panel.visible = false
	_overlay_panel = panel
	root.add_child(panel)

	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	panel.add_child(column)

	var title := Label.new()
	title.text = "GYM OVERLAY · layers · [U] off"
	title.add_theme_font_override("font", FONT)
	title.add_theme_font_size_override("font_size", 11)
	title.add_theme_color_override("font_color", GOLD)
	column.add_child(title)

	var grid := GridContainer.new()
	grid.columns = 2
	grid.add_theme_constant_override("h_separation", 4)
	grid.add_theme_constant_override("v_separation", 4)
	column.add_child(grid)
	_add_overlay_layer(grid, "bounds", "BOXES")
	_add_overlay_layer(grid, "feet", "FEET + SHADOW")
	_add_overlay_layer(grid, "rear_heel", "REAR HEEL")
	_add_overlay_layer(grid, "soles", "SOLE ROWS")
	_add_overlay_layer(grid, "pose_hud", "POSE HUD")
	_add_overlay_layer(grid, "proposed", "PROPOSED")


func _add_overlay_layer(grid: GridContainer, id: String, label: String) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(150, 34)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 11)
	b.add_theme_color_override("font_color", INK)
	b.pressed.connect(_on_overlay_layer.bind(id))
	grid.add_child(b)
	_overlay_layer_buttons[id] = b


func _on_overlay_layer(id: String) -> void:
	if stage != null:
		stage.call("toggle_overlay_layer", id)


## Switch the panel that is drawn. The review controls belong to the loop; the drill gets its
## own two buttons, so no timing or stage gate is reachable while the drill is live.
func set_drill_mode(on: bool) -> void:
	_drill_mode = on
	_apply_hud_visible()


## Four lines, in draw order: settings, attempt, result, counts. Called from the drill's own
## tick (about 10 Hz), never per frame.
func refresh_drill(lines: PackedStringArray) -> void:
	if lines.size() < 4:
		return
	if _drill_attempt != null:
		_drill_attempt.text = lines[0] + "\n" + lines[1]
	if _drill_result != null:
		_drill_result.text = lines[2]
		var result := lines[2]
		_drill_result.add_theme_color_override("font_color",
			GOLD if result.begins_with("LANDED") else (DIM if result.begins_with("MISS") else INK))
	if _drill_counts != null:
		_drill_counts.text = lines[3]


func _add_button(grid: GridContainer, id: String, key_hint: String) -> void:
	var b := Button.new()
	b.custom_minimum_size = Vector2(164, 22)
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_override("font", FONT)
	b.add_theme_font_size_override("font_size", 10)
	b.add_theme_color_override("font_color", INK)
	b.pressed.connect(_on_button.bind(id))
	grid.add_child(b)
	_buttons[id] = b


func _add_slider(parent: VBoxContainer, label: String, lo: float, hi: float, step: float,
		initial: float, handler: Callable) -> void:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	parent.add_child(row)
	var name_label := Label.new()
	name_label.text = label
	name_label.custom_minimum_size = Vector2(132, 0)
	name_label.add_theme_font_override("font", FONT)
	name_label.add_theme_font_size_override("font_size", 10)
	name_label.add_theme_color_override("font_color", DIM)
	row.add_child(name_label)
	var slider := HSlider.new()
	slider.min_value = lo
	slider.max_value = hi
	slider.step = step
	slider.custom_minimum_size = Vector2(150, 18)
	slider.focus_mode = Control.FOCUS_NONE
	# Value first, THEN the signal: setting it must not look like a user drag (that would
	# silently switch footwork to MANUAL on boot).
	slider.value = initial
	slider.value_changed.connect(handler)
	row.add_child(slider)


func _on_button(id: String) -> void:
	if stage == null:
		return
	match id:
		"stage": stage.call("toggle_stage")
		"sand": stage.call("toggle_sand")
		"deck": stage.call("toggle_deck_footprint")
		"booth": stage.call("toggle_booth")
		"speakers": stage.call("toggle_speakers")
		"walls": stage.call("toggle_speaker_walls")
		"camera": stage.call("cycle_camera")
		"shadow": stage.call("cycle_shadow")
		"light": stage.call("cycle_light")
		"footwork": stage.call("cycle_footwork")
		"sprite": stage.call("cycle_tint")
		"flip": stage.call("toggle_flip")
		"filter": stage.call("toggle_filter")
		"pause": stage.call("toggle_pause")
		"speed": stage.call("toggle_speed")
		"timing": stage.call("cycle_box_variant")
		"prev": stage.call("step_frame", -1)
		"next": stage.call("step_frame", 1)
		"ghost": stage.call("toggle_ghost")
		"capture": stage.call("capture_sheet")
		"hud": toggle_hud()
		"overlay": stage.call("toggle_overlay")
		"moves": stage.call("toggle_moves")
		"baked": stage.call("toggle_baked")


func _on_manual_speed(v: float) -> void:
	if stage != null:
		stage.call("set_manual_speed", v)


func _on_ellipse_offset(v: float) -> void:
	if stage != null:
		stage.call("set_ellipse_offset", v)


func _on_ellipse_size(v: float) -> void:
	if stage != null:
		stage.call("set_ellipse_size", v)


func _on_ellipse_opacity(v: float) -> void:
	if stage != null:
		stage.call("set_ellipse_opacity", v)


## Rewrite every button label from the controller's state. Called on a setting change only.
func refresh() -> void:
	if stage == null:
		return
	if _load != null:
		_load.text = String(stage.get("_load_summary"))
	var camera_mode: int = int(stage.get("camera_mode"))
	var shadow_mode: int = int(stage.get("shadow_mode"))
	var footwork: int = int(stage.get("footwork"))
	var tint_mode: int = int(stage.get("tint_mode"))
	var light_mode: int = int(stage.get("light_mode"))
	_set_button("stage", "BACKDROP: %s" % _pick(stage.get("stage_mode"), ["BEACH", "FLAT"]), "Q")
	_set_button("sand", "SAND: %s" % _on_off(stage.get("sand_on")), "A")
	_set_button("deck", "DECK FOOTPRINT: %s" % _on_off(stage.get("deck_footprint_on")), "D")
	_set_button("booth", "BOOTH: %s" % _on_off(stage.get("booth_on")), "E")
	_set_button("speakers", "3D TOWERS: %s" % _on_off(stage.get("speakers_on")), "Y")
	_set_button("walls", "2D WALLS: %s" % _on_off(stage.get("speaker_walls_on")), "R")
	_set_button("camera", "CAMERA: %s" % ["FIGHT 30°", "LONG 16°", "ORTHO"][camera_mode], "C")
	_set_button("shadow", "SHADOW: %s" % ["NONE", "CAST", "ELLIPSE"][shadow_mode], "V")
	_set_button("light", "LIGHT: %s" % ["AFTERNOON", "SUNSET", "NIGHT"][light_mode], "L")
	_set_button("footwork", "FOOTWORK: %s" % ["AUTHORED", "MEASURED", "MANUAL"][footwork], "F")
	_set_button("sprite", "SPRITE: %s" % ["UNSHADED", "PRESET TINT"][tint_mode], "G")
	_set_button("flip", "P2 FLIP: %s" % _on_off(stage.get("flip_p2")), "X")
	_set_button("filter", "FILTER: %s" % ["LINEAR", "NEAREST"][1 if stage.get("nearest_filter") else 0], "T")
	_set_button("pause", "PAUSE: %s" % _on_off(stage.get("paused")), "SPACE")
	var rate := float(stage.call("playback_rate"))
	var rate_name := "0.55× REVIEW"
	if is_equal_approx(rate, 1.0):
		rate_name = "1.00× MATCH"
	elif is_equal_approx(rate, 0.25):
		rate_name = "0.25× CLOSE"
	_set_button("speed", "RATE: %s" % rate_name, "S")
	_set_button("timing", "TIMING: %s" % stage.call("box_variant_label"), "K")
	# The showcase's own panel names the move it is playing; this button only says whether it is on.
	var moves_on := bool(stage.get("move_on"))
	var move_name := String(stage.call("move_state").get("move", "")) if moves_on else ""
	_set_button("moves", "MOVES: %s" % ("ON · " + move_name.to_upper() if moves_on else "OFF"), "M")
	_set_button("baked", "BAKED 2.5D: %s" % _on_off(moves_on and move_name == "baked"), "7")
	# One drawing per press, and it pauses first, so a touch-only review can walk the pose set.
	_set_button("prev", "◀ PREV DRAWING", "←")
	_set_button("next", "NEXT DRAWING ▶", "→")
	_set_button("ghost", "GHOST 30%%: %s" % _on_off(stage.get("ghost_on")), "H")
	_set_button("capture", "CAPTURE CONTACT SHEET", "P")
	_set_button("hud", "HUD: %s" % _on_off(hud_visible), "O")
	var overlay_on := bool(stage.get("overlay_on"))
	_set_button("overlay", "OVERLAY: %s" % _on_off(overlay_on), "U")
	var layers: Dictionary = {}
	if overlay_on:
		var state: Dictionary = stage.call("overlay_state")
		layers = state.get("layers", {})
	for id in _overlay_layer_buttons:
		var b: Button = _overlay_layer_buttons[id]
		var shown := String(id).replace("_", " ").to_upper()
		var on := bool(layers.get(id, true))
		b.text = "%s: %s" % [shown, _on_off(on)]
		b.add_theme_color_override("font_color", GOLD if on else DIM)
	_apply_hud_visible()


func _pick(value: Variant, names: Array) -> String:
	return String(names[clampi(int(value), 0, names.size() - 1)])


func _on_off(value: Variant) -> String:
	return "ON" if bool(value) else "OFF"


func _set_button(id: String, text: String, key_hint: String) -> void:
	var b: Button = _buttons.get(id)
	if b == null:
		return
	b.text = "%s   [%s]" % [text, key_hint]


## Capture affordance (owner request, 2026-11-29). The screenshot the owner asked for shows
## Feedback flanked by the two stage walls, and the control panel is wider than the left stack's
## entire screen footprint. This collapses the panel and the meter to one restore button; the
## button or O brings everything back. Playback and the gates are untouched.
func toggle_hud() -> void:
	set_hud_visible(not hud_visible)


## Set the HUD rather than toggle it: the Night shot hides it, and a toggle would flip it back
## on if the shot is requested twice.
func set_hud_visible(on: bool) -> void:
	hud_visible = on
	_apply_hud_visible()
	if stage != null:
		stage.call("_refresh_hud")


## A shot has to be pixel-free of the preview's own UI, including the restore button the O
## toggle leaves behind. `capture_clean` says so; it never changes what O does.
var capture_clean: bool = false


func set_capture_clean(on: bool) -> void:
	capture_clean = on
	_apply_hud_visible()


func _apply_hud_visible() -> void:
	var review := hud_visible and not _drill_mode
	if _panel != null:
		_panel.visible = review
	if _overlay_panel != null:
		_overlay_panel.visible = review and stage != null and bool(stage.get("overlay_on"))
	if _vu != null:
		_vu.visible = review
	if _vu_caption != null:
		_vu_caption.visible = review
	if _drill_panel != null:
		_drill_panel.visible = hud_visible and _drill_mode
	if _restore != null:
		_restore.visible = not hud_visible and not capture_clean


## Live readout: animation, frame index, tick, camera/shadow, speed, loop length.
func refresh_status(line: String) -> void:
	if _status != null:
		_status.text = line
	if _variant != null and stage != null:
		_variant.text = String(stage.call("variant_line"))


func show_sheet(texture: Texture2D, caption: String) -> void:
	if _sheet == null:
		return
	_sheet.texture = texture
	_sheet.visible = texture != null
	if _sheet_caption != null:
		_sheet_caption.text = caption

class_name MatchTuneTuner
extends Node
## `&qa_tune=1` — the owner's live Chromebook scale tuner (PART XXI P4, 2026-12-05).
##
## Inert without its parameter: nothing constructs this node unless the URL asked for it.
## STRICTLY DISPLAY-ONLY. It multiplies the size a drawing is DRAWN at, about the fighter's own
## sole and pivot, and nothing else: no hitbox, hurtbox, attack rect, damage, hitstun, hitstop,
## spacing, frame timing, animation speed or sole position is read or written here, and the
## multipliers live in this node's own table (never in `Match2DArt`, never in the roster).
##
## What the owner gets on a Chromebook, without a console:
##   * per-fighter, per-slot `-` / `+` buttons, 0.01 a press, clamped to [0.80, 1.20], for the
##     standing idle, I, J, K, C (crouch), S (guard), HIT (every struck drawing), W (jump) and
##     the KO drawing of BOTH fighters;
##   * a GHOST toggle that draws the active fighter's standing idle semi-transparently over the
##     live drawing, on the same sole and pivot, so head and body size can be compared by eye;
##   * a large on-screen readout: the active animation, its multiplier and the figure's height in
##     metres for each fighter, plus a RESET button;
##   * `&tune=K:0.95,HIT:0.9,feedback.W:1.05` URL values (bare slots hit both fighters, the
##     `fighter.slot` form targets one) that load on startup, update live,
##     and a clean copy-pasteable `tune=…` line of everything that is not 1.00, drawn on screen
##     and printed once whenever it changes.
##
## The scale is applied in `FighterBillboard3D._place()`, which is also where the sole is seated
## on Y = 0.0: the same `pixel_size * multiplier` is used for the size and for the sole term, so
## the drawing grows/shrinks about its own sole and never slides or floats.

## One entry per row of the panel, in the order the owner asked for: the standing drawings, the
## attacks, then the three reaction groups — S (guard), HIT (every struck drawing) and W (jump).
const SLOTS: Array[StringName] = [&"idle", &"I", &"J", &"K", &"C", &"S", &"HIT", &"W", &"KO"]
## Slot → the roster/2D animation names it scales. K is Feedback's eight-drawing pitcher chain
## (plus the plain BOX frames), so one multiplier has to cover the whole chain or the kick would
## change size mid-move. S, HIT and W are the same idea for a state rather than a move: every
## drawing that state can show shares one multiplier, so a guard, a recoil or a jump cannot
## change size part-way through.
const SLOT_ANIMS := {
	&"idle": [&"idle"],
	&"I": [&"sky_fist", &"upper_box"],
	&"J": [&"open_slap", &"jab"],
	&"K": [&"box_chain_0", &"box_chain_1", &"box_chain_2", &"box_chain_3", &"box_chain_4",
		&"box_chain_5", &"box_chain_6", &"box_chain_7",
		&"box_startup", &"box_active", &"box_recovery",
		&"sonic_clap_windup", &"sonic_clap_impact"],
	&"C": [&"crouch"],
	&"S": [&"block", &"guard_entry", &"guard_recovery"],
	&"HIT": [&"hitstun", &"hit_recoil", &"hit_dizzy", &"dizzy", &"gut_punch",
		&"launched", &"tumble", &"knockdown"],
	&"W": [&"jump", &"fire_air"],
	&"KO": [&"ko"],
}
## The owner's range after the first playtest: an 0.80-1.20 window is enough to correct a
## drawing's size without letting a typo or a held button turn a fighter into a giant.
const MIN_SCALE := 0.80
const MAX_SCALE := 1.20
const STEP := 0.01
## The shipping default of every slot: unchanged. A tuned run never writes this.
const DEFAULT_SCALE := 1.0

## THE live table: `key` → `slot` → multiplier. Static so the billboard, which is a Node3D deep
## inside the yard, can read it without a signal and without knowing who owns the panel.
static var _scales: Dictionary = {}
static var _version: int = 0
static var _ghost: bool = false

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var readout: Label = null
var panel: Control = null
var row_labels := {}
var ghost_button: Button = null
var _crown: Dictionary = {}
var _printed := ""


static func reset_all() -> void:
	_scales = {}
	_version += 1


static func multiplier(key: StringName, anim: StringName) -> float:
	var base := String(anim).trim_suffix("_left")
	for slot in SLOT_ANIMS:
		if base in _anim_strings(slot):
			return float(_scales.get(key, {}).get(slot, DEFAULT_SCALE))
	return DEFAULT_SCALE


static func version() -> int:
	return _version


static func ghost_enabled() -> bool:
	return _ghost


static func _anim_strings(slot: StringName) -> Array:
	var out: Array = []
	for one in SLOT_ANIMS[slot]:
		out.append(String(one))
	return out


## `&tune=feedback.K:0.95,lickshot.idle:0.90` or the short `&tune=K:0.95,HIT:0.9` —
## `<fighter>.<slot>:<multiplier>` or `<slot>:<multiplier>`, whitespace ignored. A bare slot
## applies to BOTH fighters, which is what an owner comparing the pair by eye usually wants.
## Slot names are matched case-insensitively (`hit`, `Hit`, `HIT`). Unknown fighters, unknown
## slots and non-numeric values are dropped individually, so a typo can never silently retune
## something else. Values are clamped to the panel's range.
static func apply_spec(spec: String) -> Array:
	var out: Array = []
	for piece in spec.split(",", false):
		var pair := piece.split(":", false)
		if pair.size() != 2:
			continue
		var who_slot := pair[0].strip_edges().split(".", false)
		var number := pair[1].strip_edges()
		if who_slot.is_empty() or who_slot.size() > 2 or not number.is_valid_float():
			continue
		var slot := canonical_slot(StringName(who_slot[who_slot.size() - 1].strip_edges()))
		if slot == &"":
			continue
		var who := ""
		if who_slot.size() == 2:
			who = who_slot[0].to_lower()
			if not (who in ["feedback", "lickshot"]):
				continue
		var targets: Array = [StringName(who)] if who != "" \
			else [&"feedback", &"lickshot"]
		var value := clampf(number.to_float(), MIN_SCALE, MAX_SCALE)
		for key in targets:
			if not _scales.has(key):
				_scales[key] = {}
			_scales[key][slot] = value
			out.append([String(key), slot, value])
	_version += 1
	return out


## `HIT` → `HIT`, `hit` → `HIT`, `w` → `W`, anything unrecognised → `""`.
static func canonical_slot(name: StringName) -> StringName:
	var raw := String(name).strip_edges().to_upper()
	if raw == "IDLE":
		return &"idle"
	for slot in SLOTS:
		if String(slot).to_upper() == raw:
			return slot
	return &""


static func set_scale(key: StringName, slot: StringName, value: float) -> void:
	if not _scales.has(key):
		_scales[key] = {}
	_scales[key][slot] = clampf(value, MIN_SCALE, MAX_SCALE)
	_version += 1


static func scale_for(key: StringName, slot: StringName) -> float:
	return float(_scales.get(key, {}).get(slot, DEFAULT_SCALE))


## Everything that is not 1.00, as the one line the owner can hand back: `tune=feedback.K:0.95,…`
static func tuned_spec() -> String:
	var parts: Array[String] = []
	for key in [&"feedback", &"lickshot"]:
		for slot in SLOTS:
			var value := scale_for(key, slot)
			if absf(value - DEFAULT_SCALE) > 0.0001:
				parts.append("%s.%s:%.2f" % [String(key), String(slot), value])
	return "tune=" + ",".join(parts) if not parts.is_empty() else "tune="


func setup(arena_node: Node, spec: String = "") -> void:
	name = "MatchTuneTuner"
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	if spec != "":
		var applied := apply_spec(spec)
		print("[tune] loaded %d value(s): %s" % [applied.size(), tuned_spec()])
	_build_ui()
	_update()


func _process(_delta: float) -> void:
	_update()


## The payload the page reads (`window.SC_TUNE`), mirroring what is drawn on screen.
func report() -> Dictionary:
	return {
		"spec": tuned_spec(),
		"ghost": _ghost,
		"p1": _row(p1),
		"p2": _row(p2),
	}


func _row(f: BaseFighter) -> Dictionary:
	var out := {"key": "", "anim": "", "slot": "", "metres_per_px": 0.0,
		"figure_m": 0.0, "multiplier": 1.0}
	if f == null or f.sprite == null:
		return out
	var anim := f.sprite.animation
	out["key"] = String(f.fighter_key)
	out["anim"] = String(anim)
	var slot := slot_for(anim)
	out["slot"] = String(slot)
	out["multiplier"] = multiplier(f.fighter_key, anim)
	var art = _billboard_for(f)
	if art == null or art.quad == null or art.mat == null or art.mat.albedo_texture == null:
		return out
	var tex: Texture2D = art.mat.albedo_texture
	var h := float(maxi(tex.get_height(), 1))
	var metres := float(art.quad.scale.y) / h
	var sole_row = art.get("_sole_row")
	var sole := float(sole_row) / h if sole_row != null and float(sole_row) >= 0.0 else 1.0
	var crown := _crown_frac(tex)
	out["figure_m"] = maxf(sole - crown, 0.0) * float(art.quad.scale.y)
	out["metres_per_px"] = metres
	return out


func _billboard_for(f: BaseFighter) -> Node:
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		return null
	for side in arena3d.models:
		var model = arena3d.models[side]
		if model != null and model.get("fighter") == f:
			return model
	return null


static func slot_for(anim: StringName) -> StringName:
	var base := String(anim).trim_suffix("_left")
	for slot in SLOT_ANIMS:
		if base in _anim_strings(slot):
			return slot
	return &""


# ---- the panel -------------------------------------------------------------------------
func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "TuneLayer"
	layer.layer = 92
	add_child(layer)
	readout = Label.new()
	readout.name = "TuneReadout"
	readout.position = Vector2(14, 112)
	readout.add_theme_font_size_override("font_size", 20)
	readout.add_theme_color_override("font_color", Color(1.0, 0.99, 0.62))
	readout.add_theme_color_override("font_outline_color", Color(0, 0, 0, 1.0))
	readout.add_theme_constant_override("outline_size", 7)
	layer.add_child(readout)
	# The panel sits down the left edge, clear of the health bars and the key strip. Both fighters
	# are laid out SIDE BY SIDE: one column each keeps the whole control set inside a 720-row
	# canvas, which a single 12-row list overflowed (its GHOST/RESET footer fell off the bottom
	# edge of a Chromebook's viewport).
	var box := PanelContainer.new()
	box.name = "TunePanel"
	box.position = Vector2(14, 244)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.03, 0.03, 0.05, 0.86)
	bg.set_content_margin_all(8)
	box.add_theme_stylebox_override("panel", bg)
	layer.add_child(box)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 4)
	box.add_child(column)
	panel = column
	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 20)
	column.add_child(columns)
	for pair in [[p1, "P1"], [p2, "P2"]]:
		var f: BaseFighter = pair[0]
		if f == null:
			continue
		var stack := VBoxContainer.new()
		stack.add_theme_constant_override("separation", 2)
		stack.custom_minimum_size = Vector2(236, 0)
		columns.add_child(stack)
		var header := Label.new()
		header.text = "%s  %s" % [String(pair[1]), String(f.fighter_key).to_upper()]
		header.add_theme_font_size_override("font_size", 17)
		header.add_theme_color_override("font_color", Color(0.75, 0.95, 1.0))
		stack.add_child(header)
		for slot in SLOTS:
			stack.add_child(_slot_row(f.fighter_key, slot))
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	column.add_child(footer)
	ghost_button = Button.new()
	ghost_button.text = "GHOST OFF"
	ghost_button.add_theme_font_size_override("font_size", 18)
	ghost_button.pressed.connect(_toggle_ghost)
	footer.add_child(ghost_button)
	var reset := Button.new()
	reset.text = "RESET"
	reset.add_theme_font_size_override("font_size", 18)
	reset.pressed.connect(_on_reset)
	footer.add_child(reset)


func _slot_row(key: StringName, slot: StringName) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	var name_label := Label.new()
	name_label.text = String(slot)
	name_label.custom_minimum_size = Vector2(42, 0)
	name_label.add_theme_font_size_override("font_size", 17)
	row.add_child(name_label)
	var minus := Button.new()
	minus.text = "-"
	minus.custom_minimum_size = Vector2(44, 30)
	minus.add_theme_font_size_override("font_size", 19)
	minus.pressed.connect(_nudge.bind(key, slot, -STEP))
	row.add_child(minus)
	var value := Label.new()
	value.text = "1.00"
	value.custom_minimum_size = Vector2(58, 0)
	value.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	value.add_theme_font_size_override("font_size", 19)
	row.add_child(value)
	var plus := Button.new()
	plus.text = "+"
	plus.custom_minimum_size = Vector2(44, 30)
	plus.add_theme_font_size_override("font_size", 19)
	plus.pressed.connect(_nudge.bind(key, slot, STEP))
	row.add_child(plus)
	row_labels["%s.%s" % [String(key), String(slot)]] = value
	return row


func _nudge(key: StringName, slot: StringName, delta: float) -> void:
	set_scale(key, slot, snappedf(scale_for(key, slot) + delta, STEP))
	_update()


func _toggle_ghost() -> void:
	_ghost = not _ghost
	_version += 1
	ghost_button.text = "GHOST ON" if _ghost else "GHOST OFF"
	_update()


func _on_reset() -> void:
	reset_all()
	_update()


func _update() -> void:
	if readout == null:
		return
	for pair in [[p1, "P1"], [p2, "P2"]]:
		var f: BaseFighter = pair[0]
		if f == null:
			continue
		var row := _row(f)
		row["side"] = pair[1]
		_paint_ghost(f)
	var lines: Array[String] = []
	for pair in [[p1, "P1"], [p2, "P2"]]:
		var f: BaseFighter = pair[0]
		if f == null or f.sprite == null:
			continue
		var art = _billboard_for(f)
		var anim := f.sprite.animation
		var mult := multiplier(f.fighter_key, anim)
		var slot := slot_for(anim)
		var metres := 0.0
		if art != null and art.quad != null and art.mat != null and art.mat.albedo_texture != null:
			var tex: Texture2D = art.mat.albedo_texture
			var h := float(maxi(tex.get_height(), 1))
			var sole_row = art.get("_sole_row")
			var sole := float(sole_row) / h if sole_row != null and float(sole_row) >= 0.0 else 1.0
			metres = maxf(sole - _crown_frac(tex), 0.0) * float(art.quad.scale.y)
		lines.append("%s %s  %s%s  x%.2f   figure %.3f m" % [
			String(pair[1]), String(f.fighter_key).to_upper(), String(anim),
			"(slot %s)" % String(slot) if slot != &"" else "", mult, metres])
	lines.append("TUNED: %s" % tuned_spec())
	lines.append("ghost: %s   (buttons 0.01, %.2f-%.2f)" % [
		"ON" if _ghost else "OFF", MIN_SCALE, MAX_SCALE])
	var text := "\n".join(lines)
	readout.text = text
	for key in row_labels:
		var parts := String(key).split(".")
		var value := scale_for(StringName(parts[0]), StringName(parts[1]))
		(row_labels[key] as Label).text = "%.2f" % value
		(row_labels[key] as Label).add_theme_color_override("font_color",
			Color(1.0, 0.85, 0.4) if absf(value - DEFAULT_SCALE) > 0.0001 else Color(0.9, 0.95, 0.95))
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.SC_TUNE=%s" % JSON.stringify(report()), true)
	var spec := tuned_spec()
	if spec != _printed:
		_printed = spec
		print("[tune] %s" % spec)


## Push the ghost state to both billboards: their own standing idle drawing, semi-transparent,
## on the same sole and pivot as the live drawing (see `FighterBillboard3D.set_idle_ghost`).
func _paint_ghost(f: BaseFighter) -> void:
	var art = _billboard_for(f)
	if art == null or not art.has_method("set_idle_ghost"):
		return
	var texture := _idle_texture(f)
	var pixel_size := 0.0
	var sole := -1.0
	if texture != null:
		var native := Match2DArt.native_max_for(f.fighter_key, &"idle")
		var decoded := float(maxi(texture.get_width(), texture.get_height()))
		var px_per_m := Match2DArt.px_per_metre(f.fighter_key, &"idle")
		if native > 0.0 and decoded > 0.0 and px_per_m > 0.0:
			pixel_size = (native / decoded) / px_per_m
		var row := Match2DArt.sole_row(f.fighter_key, &"idle")
		if row > 0.0:
			sole = row * float(texture.get_height())
		if pixel_size > 0.0:
			pixel_size *= scale_for(f.fighter_key, &"idle")
	var offset_x: float = float(f.anim_offset.get(&"idle", BaseFighter.ANIM_OFFSET_DEFAULT).x)
	art.set_idle_ghost(_ghost, texture, pixel_size, sole, offset_x)


func _idle_texture(f: BaseFighter) -> Texture2D:
	var frames := f.sprite.sprite_frames if f.sprite != null else null
	if frames == null or not frames.has_animation(&"idle") or frames.get_frame_count(&"idle") == 0:
		return null
	var tex := frames.get_frame_texture(&"idle", 0)
	if tex == null:
		return null
	return tex


func _crown_frac(tex: Texture2D) -> float:
	var id := tex.get_instance_id()
	if _crown.has(id):
		return float(_crown[id])
	var row := -1.0
	var img := tex.get_image()
	if img != null and img.get_height() > 0:
		var w := img.get_width()
		var y := 0
		while y < img.get_height() and row < 0.0:
			var x := 0
			while x < w:
				if img.get_pixel(x, y).a >= 0.22:
					row = float(y) / float(img.get_height())
					break
				x += 2
			y += 1
	_crown[id] = row
	return row

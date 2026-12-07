class_name MatchScaleReadout
extends Node
## `&qa_scale=1` — the match's own on-screen size readout (PART XIX, 2026-12-05).
##
## Inert without the parameter: nothing constructs this node unless the URL asked for it, and it
## reads presentation values only. It exists because the giant-sprite regression could not be
## closed from the repository alone — headless measures one thing, the shipped WebGL build drew
## another, and the page published no numbers. This publishes them:
##
##   window.SC_SCALE = {viewport:[w,h], p1:{…}, p2:{…}}
##
## with, per fighter: the billboard node in use, whether it is the 2D match path, the active
## animation and frame, the drawing's file and decoded size, its AUTHORED longest side
## (`Match2DArt.NATIVE`), the standing px/m and the sheet zoom in force, the quad's scale in
## metres, the drawn figure in metres (alpha box at the billboard's own 0.22 scissor) and where
## the sole row sits. The same lines are drawn over the match at the top left, so a signed-out
## screenshot carries them without a console.
##
## Cost: one `get_image()` scan per distinct drawing, cached by texture instance, and one payload
## per PUBLISH_FRAMES. Nothing is measured per frame after a drawing has been seen once.

const PUBLISH_FRAMES := 20
const ALPHA := 0.22

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var label: Label = null
## Instance id → the drawing's crown row as a fraction of the canvas. Measured once.
var _crown: Dictionary = {}
var _frames := 0
var _payload: Dictionary = {"viewport": [0, 0], "p1": {}, "p2": {}}
## PART XXV P4 (2026-12-06) — the readout also carries what the PAGE made of the canvas: its
## backing-store size, its CSS size and `devicePixelRatio`. At 1280x720 the shipped page hands
## the game a much smaller canvas than the window (measured 432x498 CSS, 540x623 backing at
## dpr 1.25), so the game's 1280x720 render is resampled by the browser. These three numbers are
## the only way to see a Chromebook's own values without a console.
var _canvas: Dictionary = {}
var _stretch := ""
## The last published pose pair, so a change is published on the frame it happens.
var _last_signature := ""


func setup(arena_node: Node) -> void:
	name = "MatchScaleReadout"
	_stretch = "%s/%s %dx%d" % [String(ProjectSettings.get_setting("display/window/stretch/mode",
		"disabled")), String(ProjectSettings.get_setting("display/window/stretch/aspect", "keep")),
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)),
		int(ProjectSettings.get_setting("display/window/size/viewport_height", 0))]
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	var layer := CanvasLayer.new()
	layer.name = "ScaleReadoutLayer"
	layer.layer = 90
	arena_node.add_child(layer)
	label = Label.new()
	label.name = "ScaleReadout"
	label.position = Vector2(14, 92)
	label.add_theme_font_size_override("font_size", 14)
	label.add_theme_color_override("font_color", Color(1.0, 0.98, 0.55))
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
	label.add_theme_constant_override("outline_size", 5)
	layer.add_child(label)
	_update()


func _process(_delta: float) -> void:
	_frames += 1
	# PART XXXII (2026-12-07): a drawing that CHANGES is published on the frame it changes, not
	# on the next 20-frame boundary. At the shipped build's ~8 fps a 20-frame wait is up to 2.5 s,
	# which is longer than a whole 9 / 4 / 18 BOX (0.52 s): the old cadence sampled K once, at
	# whatever pose happened to be there, and a stale quad and an idle-sprite pose could not be
	# told apart from a sample that never landed inside the attack. The heartbeat stays for the
	# case nothing changes. Presentation only, and only with `&qa_scale=1`.
	var sig := _signature()
	if sig != _last_signature or _frames % PUBLISH_FRAMES == 0:
		_last_signature = sig
		_update()


## What the quad is showing right now, for both fighters: enough to tell a stale quad (the
## sprite's animation moved, the bound drawing did not) from a fighter whose own animation never
## left idle. Cheap: three string reads and six numbers, no texture work.
func _signature() -> String:
	var parts: Array[String] = []
	for pair in [[p1, "p1"], [p2, "p2"]]:
		var f: BaseFighter = pair[0]
		if f == null or f.sprite == null:
			parts.append("%s:-" % String(pair[1]))
			continue
		var art = arena.get("arena3d").models.get(String(pair[1])) if arena != null \
			and arena.get("arena3d") != null else null
		var bound := ""
		if art != null and art.mat != null and art.mat.albedo_texture != null:
			bound = String(art.mat.albedo_texture.resource_path).get_file()
		parts.append("%s:%s/%d:%s" % [String(pair[1]), String(f.sprite.animation),
			f.sprite.frame, bound])
	return "|".join(parts)


## The payload as published, for the headless check.
func report() -> Dictionary:
	return _payload


func _update() -> void:
	var size := get_viewport().get_visible_rect().size if get_viewport() != null else Vector2.ZERO
	_payload["viewport"] = [int(size.x), int(size.y)]
	var lines: Array[String] = []
	lines.append("SCALE  viewport %dx%d  stretch %s" % [int(size.x), int(size.y), _stretch])
	_read_canvas()
	if not _canvas.is_empty():
		lines.append("CANVAS backing %dx%d  css %dx%d  dpr %.2f" % [
			int(_canvas["backing"][0]), int(_canvas["backing"][1]),
			int(_canvas["css"][0]), int(_canvas["css"][1]), float(_canvas["dpr"])])
	for pair in [[p1, "p1"], [p2, "p2"]]:
		var row := _row(pair[0], String(pair[1]))
		_payload[String(pair[1])] = row
		lines.append(_line(String(pair[1]), row))
	label.text = "\n".join(lines)
	if OS.has_feature("web"):
		JavaScriptBridge.eval("window.SC_SCALE=%s" % JSON.stringify(_payload), true)


func _row(f: BaseFighter, side: String) -> Dictionary:
	var out := {"side": side, "key": "", "art": "none", "match_2d": false, "anim": "",
		"frame": 0, "attack_tick": -1, "drawing": "", "bound": "", "decoded": "",
		"native": 0.0, "px_per_m": 0.0, "quad": [0.0, 0.0], "canvas_m": 0.0,
		"figure_m": 0.0, "sole_frac": -1.0, "drawn_sole_m": -1.0, "lookup_misses": 0,
		"last_missing": ""}
	if f == null or f.sprite == null:
		return out
	out["key"] = String(f.fighter_key)
	out["anim"] = String(f.sprite.animation)
	out["frame"] = f.sprite.frame
	# PART XXXII: the attack tick the combat FSM is on, beside the drawing the quad is actually
	# showing, so a capture can name the frame BOX is frozen on (plant 5-8, palm 9-12, follow 13).
	out["attack_tick"] = f.attack_tick() if f.has_method("attack_tick") else -1
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		return out
	var art = arena3d.models.get(side)
	if art == null or art.quad == null or art.mat == null or art.mat.albedo_texture == null:
		return out
	out["art"] = String(art.name)
	out["match_2d"] = bool(art.match_2d)
	var tex: Texture2D = art.mat.albedo_texture
	var anim := StringName(out["anim"])
	out["drawing"] = String(tex.resource_path)
	# PART XXXII: the drawing the QUAD is bound to, by file name, and how many refreshes could not
	# resolve the pose they were asked for. A stale quad reads as `bound` not matching `anim`.
	out["bound"] = String(tex.resource_path).get_file()
	out["lookup_misses"] = int(art.get("_lookup_misses"))
	out["last_missing"] = String(art.get("_last_missing"))
	out["decoded"] = "%dx%d" % [tex.get_width(), tex.get_height()]
	out["native"] = Match2DArt.native_max_for(f.fighter_key, anim)
	# PART XXV P1: the density IN FORCE, not the pack's standing basis — a drawing on a measured
	# `DRAWING_FIGURE` exception (the Sonic Clap impact at 196.65) must not be reported at the
	# 328.84 every other drawing of his uses, or the readout contradicts the quad beside it.
	out["px_per_m"] = Match2DArt.drawing_px_per_metre(f.fighter_key, anim)
	out["quad"] = [art.quad.scale.x, art.quad.scale.y]
	var canvas_m := float(art.quad.scale.y)
	var h := float(maxi(tex.get_height(), 1))
	var crown := _crown_frac(tex)
	var sole_row = art.get("_sole_row")
	var sole := float(sole_row) / h if sole_row != null and float(sole_row) >= 0.0 else -1.0
	out["canvas_m"] = canvas_m
	out["sole_frac"] = sole
	out["drawn_sole_m"] = float(art.drawn_sole_m()) if art.has_method("drawn_sole_m") else -1.0
	# The drawing's own figure: crown row to sole row when the billboard seats one, else crown to
	# the canvas bottom. Both are measured from the decoded alpha, once per texture.
	var bottom := sole if sole > 0.0 else 1.0
	out["figure_m"] = maxf(bottom - crown, 0.0) * canvas_m if crown >= 0.0 else 0.0
	return out


func _line(side: String, row: Dictionary) -> String:
	if String(row.get("art", "none")) == "none":
		return "%s  %s  (no billboard)" % [side.to_upper(), String(row.get("key", ""))]
	return "%s %s %s/%d tick %d bound %s %s native %.0f px/m %.0f quad %.2fx%.2fm fig %.3fm sole %s m" % [
		side.to_upper(), String(row["key"]), String(row["anim"]), int(row["frame"]),
		int(row["attack_tick"]), String(row["bound"]), String(row["decoded"]),
		float(row["native"]), float(row["px_per_m"]),
		float(row["quad"][0]), float(row["quad"][1]), float(row["figure_m"]),
		"%.3f" % float(row["drawn_sole_m"])]


## The page's canvas geometry, read only on the web build. Kept out of the per-fighter path and
## refreshed with the same PUBLISH_FRAMES cadence, so it costs two DOM reads a few times a second.
func _read_canvas() -> void:
	if not OS.has_feature("web"):
		return
	# Numbers, one eval each: a JSON string round-trip came back unusable from the deployed build,
	# and three small scalar reads are both cheaper and harder to break.
	var w := _js_number("(function(){var c=document.querySelector('canvas');return c?c.width:0;})()")
	var h := _js_number("(function(){var c=document.querySelector('canvas');return c?c.height:0;})()")
	var cw := _js_number("(function(){var c=document.querySelector('canvas');return " \
		+ "c?Math.round(c.getBoundingClientRect().width):0;})()")
	var ch := _js_number("(function(){var c=document.querySelector('canvas');return " \
		+ "c?Math.round(c.getBoundingClientRect().height):0;})()")
	var dpr := _js_number("window.devicePixelRatio||1")
	if w <= 0.0:
		return
	_canvas = {"backing": [int(w), int(h)], "css": [int(cw), int(ch)], "dpr": dpr}
	_payload["canvas"] = _canvas
	_payload["stretch"] = _stretch


## A JS eval result as a number, whether the bridge hands back a float, an int or a string.
func _js_number(js: String) -> float:
	var raw: Variant = JavaScriptBridge.eval(js, true)
	if raw is float or raw is int:
		return float(raw)
	if raw is String or raw is StringName:
		return float(String(raw))
	return 0.0


## Crown row (first row with a pixel at the billboard's scissor threshold) as a fraction of the
## canvas height, cached per texture. -1.0 when the image cannot be read.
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
				if img.get_pixel(x, y).a >= ALPHA:
					row = float(y) / float(img.get_height())
					break
				x += 2
			y += 1
	_crown[id] = row
	return row

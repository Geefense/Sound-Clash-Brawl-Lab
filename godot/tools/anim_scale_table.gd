extends SceneTree
## PART XXIV P1 (2026-12-06) — the scale table behind "L!ckshot shrinks in his super".
##
## Every drawing either fighter can put on the billboard, one line each, with the numbers the
## billboard actually uses:
##   authored  the PNG's own pixel size, read from the IHDR (an import cap cannot hide it);
##   decoded   what the texture holds after import (`size_limit`), so the cap factor is visible;
##   native    `Match2DArt.NATIVE` — the authored longest side the scale is measured against;
##   px/m      `Match2DArt.drawing_px_per_metre()` — the drawing's OWN pixels per metre in use
##             (the standing basis, the sheet's export zoom, or a `DRAWING_FIGURE` figure), the
##             same answer the billboard's metres-per-pixel divides by;
##   body      the drawing's alpha box height in AUTHORED pixels, measured at the material's
##             0.22 scissor threshold, not the canvas height;
##   metres    body / px/m — the height the drawing is actually drawn at;
##   sole      the alpha-bottom row as a fraction of the canvas (the row seated on y 0).
## A drawing whose body is drawn far from the fighter's standing height in a NEUTRAL pose is the
## signature of a canvas that was authored at a different density; this table makes that visible
## instead of leaving it to a screenshot.
##
## Run from OUTSIDE the project directory (the editor mounts its CWD as `res://`):
##   godot --headless --path godot --script res://tools/anim_scale_table.gd
## Prints SCALETABLE lines and a per-fighter summary; exit code is always 0 (it measures, it does
## not judge — `native_size_audit.gd` is the one that fails).

const SCISSOR := 0.22


func _initialize() -> void:
	var names: Array = []
	for key in [&"feedback", &"lickshot"]:
		var rows := _rows_for(key)
		print("\n=== %s (standing basis %.2f px/m) ===" % [String(key).to_upper(),
			float(Match2DArt.LOCKED_PX_PER_M.get(key, 0.0))])
		print("%-22s %-52s %-11s %-11s %7s %8s %6s %7s %8s" % [
			"anim", "drawing", "authored", "decoded", "native", "px/m", "body", "metres", "sole"])
		for row in rows:
			print("%-22s %-52s %-11s %-11s %7d %8.2f %6d %7.3f %8.3f" % [
				row["anim"], row["path"].get_file(), row["authored"], row["decoded"],
				int(row["native"]), row["px_m"], row["body"], row["metres"], row["sole"]])
			names.append("%s.%s" % [String(key), row["anim"]])
		print("SCALETABLE %s: %d drawing line(s)" % [String(key).to_upper(), rows.size()])
	print("\nSCALETABLE %d drawing line(s) over %d fighter(s)." % [names.size(), 2])
	quit(0)


## Unique (anim, drawing) pairs from every table that can put a drawing on the billboard.
func _rows_for(key: StringName) -> Array:
	var pairs: Dictionary = {}
	var data: Dictionary = FighterRoster.profile(key)
	for anim in data.get("frames", {}):
		for p in data["frames"][anim]:
			pairs["%s\t%s" % [anim, p]] = true
	var art: Dictionary = Match2DArt.art_table(key)
	for anim in art:
		var entry: Dictionary = art[anim]
		var single: Variant = entry.get("texture", null)
		if single is Texture2D:
			pairs["%s\t%s" % [anim, String(single.resource_path)]] = true
		for t in entry.get("textures", []):
			if t is Texture2D:
				pairs["%s\t%s" % [anim, String(t.resource_path)]] = true
	if art.has(&"box_chain_0"):
		for i in FighterRoster.PITCHER_BOX_FILES.size():
			pairs["box_chain_%d\t%s" % [i, FighterRoster.PITCHER_BOX_DIR + FighterRoster.PITCHER_BOX_FILES[i]]] = true
	var out: Array = []
	for pair in pairs:
		var parts: PackedStringArray = String(pair).split("\t")
		var anim := StringName(parts[0])
		var path := parts[1]
		var tex := _texture(path)
		var authored := _png_size(path)
		var row := {
			"anim": String(anim), "path": path, "authored": "%dx%d" % [authored.x, authored.y],
			"decoded": "missing", "native": Match2DArt.native_max_for(key, anim),
			"px_m": Match2DArt.drawing_px_per_metre(key, anim), "body": 0, "metres": 0.0, "sole": -1.0,
		}
		if tex != null:
			row["decoded"] = "%dx%d" % [tex.get_width(), tex.get_height()]
			var body := _alpha_body(tex)
			row["body"] = body["height"]
			row["sole"] = body["sole"]
			if row["px_m"] > 0.0:
				row["metres"] = float(body["height"]) / row["px_m"]
		out.append(row)
	out.sort_custom(func(a, b): return String(a["anim"]) + String(a["path"]) < String(b["anim"]) + String(b["path"]))
	return out


func _texture(path: String) -> Texture2D:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex != null:
		return tex
	if ResourceLoader.exists(path):
		return ResourceLoader.load(path) as Texture2D
	return null


## Alpha box height in AUTHORED pixels and the alpha-bottom row as a fraction of the canvas.
## Authored, not decoded: the body is compared against `px/m`, which is authored pixels too.
func _alpha_body(tex: Texture2D) -> Dictionary:
	var img := tex.get_image()
	if img == null:
		return {"height": 0, "sole": -1.0}
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var stretched := float(maxi(_png_size(tex.resource_path).x, _png_size(tex.resource_path).y)) \
		/ float(maxi(w, h))
	var top := -1
	var bottom := -1
	var y := 0
	while y < h and top < 0:
		if _row_has_alpha(img, w, y):
			top = y
		y += 1
	y = h - 1
	while y >= 0 and bottom < 0:
		if _row_has_alpha(img, w, y):
			bottom = y
		y -= 1
	if top < 0 or bottom < 0:
		return {"height": 0, "sole": -1.0}
	return {
		"height": int(round(float(bottom - top + 1) * stretched)),
		"sole": float(bottom + 1) / float(h),
	}


func _row_has_alpha(img: Image, w: int, y: int) -> bool:
	for x in w:
		if img.get_pixel(x, y).a >= SCISSOR:
			return true
	return false


func _png_size(res_path: String) -> Vector2i:
	var f := FileAccess.open(ProjectSettings.globalize_path(res_path), FileAccess.READ)
	if f == null:
		return Vector2i.ZERO
	var head := f.get_buffer(24)
	f.close()
	if head.size() < 24:
		return Vector2i.ZERO
	var w := (head[16] << 24) | (head[17] << 16) | (head[18] << 8) | head[19]
	var h := (head[20] << 24) | (head[21] << 16) | (head[22] << 8) | head[23]
	return Vector2i(w, h)

extends SceneTree
## PART XXV P3 (2026-12-06) — `godot/qa/reaction_facing_sheet.png`: every reaction drawing of
## both fighters, with the side it was PAINTED toward, as a labelled contact sheet the owner can
## correct.
##
## The sheet is built from `Match2DArt.AUTHORED_FACING` — the one table the flip rule reads — and
## from the drawings the roster/art table actually install, so a name in the table that no longer
## has a drawing is reported as MISSING rather than quietly dropped.
##
## Legend on every tile:
##   the label    FIGHTER  ANIM  and the authored side (+X or -X)
##   the arrow    drawn under the figure, pointing the way the drawing is painted
##   the frame    green = authored +X, blue = authored -X, amber = UNSURE
##   "?"          after the label = the author could not be read with confidence (UNSURE)
##
## The text is drawn with a built-in 3x5 bitmap font because the cloud runner has no GPU and
## therefore no `Font`/`CanvasItem` drawing; every glyph below is a literal bitmap.
##
## Run from OUTSIDE the project directory:
##   godot --headless --path godot --script res://tools/reaction_facing_sheet.gd

const OUT := "res://qa/reaction_facing_sheet.png"
const TILE := Vector2i(340, 268)
const FIGURE_H := 186
const COLS := 5
const PAD := 8
const GLYPH_W := 3
const GLYPH_H := 5
const TEXT_SCALE := 2
const GREEN := Color(0.35, 0.95, 0.45)
const BLUE := Color(0.45, 0.7, 1.0)
const AMBER := Color(1.0, 0.72, 0.2)
const BG := Color(0.08, 0.08, 0.10, 1.0)
const INK := Color(0.92, 0.92, 0.86)

## Names whose drawn side this pass could not read with confidence. Empty: every drawing below
## was read off its own silhouette (hat brim / face profile / leading arm for a standing
## reaction, the head end for a body on the sand) and matched `facing_audit`'s 2D section.
const UNSURE := ["tumble"]

const GLYPHS := {
	"A": ["010", "101", "111", "101", "101"], "B": ["110", "101", "110", "101", "110"],
	"C": ["011", "100", "100", "100", "011"], "D": ["110", "101", "101", "101", "110"],
	"E": ["111", "100", "110", "100", "111"], "F": ["111", "100", "110", "100", "100"],
	"G": ["011", "100", "101", "101", "011"], "H": ["101", "101", "111", "101", "101"],
	"I": ["111", "010", "010", "010", "111"], "J": ["001", "001", "001", "101", "010"],
	"K": ["101", "101", "110", "101", "101"], "L": ["100", "100", "100", "100", "111"],
	"M": ["101", "111", "111", "101", "101"], "N": ["101", "111", "111", "111", "101"],
	"O": ["010", "101", "101", "101", "010"], "P": ["110", "101", "110", "100", "100"],
	"Q": ["010", "101", "101", "111", "011"], "R": ["110", "101", "110", "101", "101"],
	"S": ["011", "100", "010", "001", "110"], "T": ["111", "010", "010", "010", "010"],
	"U": ["101", "101", "101", "101", "011"], "V": ["101", "101", "101", "010", "010"],
	"W": ["101", "101", "111", "111", "101"], "X": ["101", "101", "010", "101", "101"],
	"Y": ["101", "101", "010", "010", "010"], "Z": ["111", "001", "010", "100", "111"],
	"0": ["111", "101", "101", "101", "111"], "1": ["010", "110", "010", "010", "111"],
	"2": ["110", "001", "010", "100", "111"], "3": ["110", "001", "010", "001", "110"],
	"4": ["101", "101", "111", "001", "001"], "5": ["111", "100", "110", "001", "110"],
	"6": ["011", "100", "111", "101", "111"], "7": ["111", "001", "010", "010", "010"],
	"8": ["111", "101", "111", "101", "111"], "9": ["111", "101", "111", "001", "110"],
	" ": ["000", "000", "000", "000", "000"], "-": ["000", "000", "111", "000", "000"],
	"+": ["000", "010", "111", "010", "000"], ".": ["000", "000", "000", "000", "010"],
	":": ["000", "010", "000", "010", "000"], "?": ["110", "001", "010", "000", "010"],
	"!": ["010", "010", "010", "000", "010"], "/": ["001", "001", "010", "100", "100"],
}

var _missing: Array[String] = []


func _initialize() -> void:
	var tiles: Array = []
	for key in [&"feedback", &"lickshot"]:
		var table: Dictionary = Match2DArt.AUTHORED_FACING.get(key, {})
		var names: Array = table.keys()
		names.sort()
		for anim in names:
			var facing := float(table[anim])
			var path := _drawing_path(key, anim)
			if path == "":
				_missing.append("%s.%s has no drawing the match installs" % [key, anim])
				continue
			var img := _image(path)
			if img == null:
				_missing.append("%s.%s drawing cannot be read" % [key, anim])
				continue
			tiles.append({"key": key, "anim": anim, "facing": facing, "image": img,
				"file": path.get_file(), "unsure": anim in UNSURE})
	var cols: int = mini(COLS, maxi(tiles.size(), 1))
	var rows := int(ceil(float(tiles.size()) / float(cols)))
	var out := Image.create(cols * (TILE.x + PAD) + PAD, rows * (TILE.y + PAD) + PAD,
		false, Image.FORMAT_RGBA8)
	out.fill(BG)
	for i in tiles.size():
		var tile: Dictionary = tiles[i]
		var at := Vector2i(PAD + (i % cols) * (TILE.x + PAD), PAD + (i / cols) * (TILE.y + PAD))
		_tile(out, at, tile)
	for line in _missing:
		print("FACINGSHEET MISSING %s" % line)
	print("FACINGSHEET %d tile(s), %d missing, %d unsure" % [tiles.size(), _missing.size(),
		tiles.filter(func(t): return bool(t["unsure"])).size()])
	var abs := ProjectSettings.globalize_path(OUT)
	if out.save_png(abs) != OK:
		print("FACINGSHEET FAIL cannot write %s" % abs)
		quit(1)
		return
	print("FACINGSHEET wrote %s (%dx%d)" % [abs, out.get_width(), out.get_height()])
	quit(0)


func _tile(out: Image, at: Vector2i, tile: Dictionary) -> void:
	var accent: Color = AMBER if bool(tile["unsure"]) else (GREEN if float(tile["facing"]) > 0.0 else BLUE)
	_rect(out, Rect2i(at, TILE), accent)
	var img: Image = tile["image"]
	var box := _alpha_box(img)
	if box.size.x <= 0:
		return
	var crop := img.get_region(box)
	var scale := float(FIGURE_H) / float(crop.get_height())
	var w := maxi(int(round(float(crop.get_width()) * scale)), 1)
	var big := crop.duplicate() as Image
	big.resize(w, FIGURE_H, Image.INTERPOLATE_BILINEAR)
	var x := at.x + (TILE.x - w) / 2
	var y := at.y + 6
	out.blit_rect(big, Rect2i(Vector2i.ZERO, big.get_size()), Vector2i(x, y))
	# The arrow: a shaft and a head pointing the way the drawing was painted, under the figure.
	var mid := at.y + FIGURE_H + 12
	var cx := at.x + TILE.x / 2
	var dir: int = 1 if float(tile["facing"]) > 0.0 else -1
	for step in 26:
		out.set_pixel(cx - 13 * dir + step * dir, mid, accent)
		out.set_pixel(cx - 13 * dir + step * dir, mid + 1, accent)
	for step in 6:
		out.set_pixel(cx + 13 * dir - step * dir, mid - step, accent)
		out.set_pixel(cx + 13 * dir - step * dir, mid + step, accent)
	var side := "+X" if float(tile["facing"]) > 0.0 else "-X"
	var label := "%s %s %s%s" % [String(tile["key"]).to_upper(), String(tile["anim"]).to_upper(),
		side, "?" if bool(tile["unsure"]) else ""]
	_text(out, Vector2i(at.x + 6, at.y + TILE.y - 26), label, INK)
	_text(out, Vector2i(at.x + 6, at.y + TILE.y - 14), String(tile["file"]).to_upper(), accent)


func _rect(out: Image, box: Rect2i, colour: Color) -> void:
	for x in range(box.position.x, box.position.x + box.size.x):
		for y in [box.position.y, box.position.y + box.size.y - 1]:
			if x >= 0 and x < out.get_width() and y >= 0 and y < out.get_height():
				out.set_pixel(x, y, colour)
	for y in range(box.position.y, box.position.y + box.size.y):
		for x in [box.position.x, box.position.x + box.size.x - 1]:
			if x >= 0 and x < out.get_width() and y >= 0 and y < out.get_height():
				out.set_pixel(x, y, colour)


func _text(out: Image, at: Vector2i, text: String, colour: Color) -> void:
	var cursor := at.x
	for ch in text:
		var glyph: Array = GLYPHS.get(String(ch).to_upper(), GLYPHS["?"])
		for row in GLYPH_H:
			var bits: String = glyph[row]
			for col in GLYPH_W:
				if bits[col] != "1":
					continue
				for s in TEXT_SCALE:
					for t in TEXT_SCALE:
						var px := cursor + col * TEXT_SCALE + s
						var py := at.y + row * TEXT_SCALE + t
						if px >= 0 and px < out.get_width() and py >= 0 and py < out.get_height():
							out.set_pixel(px, py, colour)
		cursor += (GLYPH_W + 1) * TEXT_SCALE


## The drawing an animation installs: the art table first (it replaces the roster's frames),
## then the roster's own frame list.
func _drawing_path(key: StringName, anim: StringName) -> String:
	var art: Dictionary = Match2DArt.art_table(key)
	if art.has(anim):
		var entry: Dictionary = art[anim]
		var single: Variant = entry.get("texture", null)
		if single is Texture2D:
			return String(single.resource_path)
		var list: Array = entry.get("textures", [])
		if not list.is_empty() and list[0] is Texture2D:
			return String(list[0].resource_path)
	var data: Dictionary = FighterRoster.profile(key)
	var frames: Dictionary = data.get("frames", {})
	if frames.is_empty() and bool(data.get("uses_scene_frames", false)):
		frames = _scene_frames()
	for name in frames:
		if StringName(name) == anim and not frames[name].is_empty():
			return String(frames[name][0])
	return ""


func _scene_frames() -> Dictionary:
	var out: Dictionary = {}
	var packed := ResourceLoader.load("res://scenes/BaseFighter.tscn") as PackedScene
	if packed == null:
		return out
	var node := packed.instantiate()
	if node == null:
		return out
	var sprite := node.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null:
		for anim in sprite.sprite_frames.get_animation_names():
			var tex := sprite.sprite_frames.get_frame_texture(anim, 0)
			if tex != null:
				out[StringName(anim)] = [String(tex.resource_path)]
	node.free()
	return out


func _image(path: String) -> Image:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex == null and ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	return img


func _alpha_box(img: Image) -> Rect2i:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := -1
	var x1 := -1
	var y0 := -1
	var y1 := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a < 0.22:
				continue
			if x0 < 0 or x < x0:
				x0 = x
			if x1 < x:
				x1 = x
			if y0 < 0:
				y0 = y
			y1 = y
	if y0 < 0:
		return Rect2i()
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

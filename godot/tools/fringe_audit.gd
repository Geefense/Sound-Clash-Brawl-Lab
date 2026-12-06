extends SceneTree
## PART XXV P2 (2026-12-06) — the white-fringe metric: how many edge pixels carry paper.
##
## The billboard draws every drawing with `TRANSPARENCY_ALPHA_SCISSOR` at 0.22, so an
## anti-aliased rim pixel at alpha 0.5 is rasterised fully OPAQUE at its stored RGB. Where the
## keying pass left the paper's white in the colour channels, that rim draws as a white outline.
## `tools/edge_defringe.gd` already fixed four drawings by hand; this measures the whole 2D cast
## so the rest can be found without eyeballing screenshots.
##
## The metric is deliberately narrow, and every threshold is an integer:
##   * EDGE: alpha strictly between EDGE_EMPTY (0.02) and EDGE_OPAQUE (0.98) — a pixel that is
##     not drawn and not solid — AND within EDGE_RADIUS (3 px, Chebyshev) of a pixel whose alpha
##     is below EDGE_EMPTY, i.e. on the outline rather than inside an interior hole;
##   * NEAR-WHITE: min(r, g, b) >= 0.85 of 255 — all three channels high;
##   * BRIGHTER than the MEDIAN luma of the SOLID pixels within MEDIAN_RADIUS (5 px), so a rim on
##     a dark trouser or a navy vest is not counted just for being brighter than the paper.
## Both radii are Chebyshev (square), the same neighbourhood `edge_defringe.gd` bleeds through.
## Luma is the integer Rec.709 weight (2126, 7152, 722)/10000, so two runs on the same file give
## exactly the same number and a changed file cannot land on the other side of a float rounding.
##
## Run from OUTSIDE the project directory, one pack at a time (a run stops after --limit files so
## a batch always finishes inside a tool timeout; the progress file makes the next run resume):
##
##   godot --headless --path godot --script res://tools/fringe_audit.gd -- --pack=feedback
##   godot --headless --path godot --script res://tools/fringe_audit.gd -- --pack=lickshot
##
## Writes res://qa/fringe_counts.json for every file it has ever measured. Files already at zero
## are skipped on later runs (their row is kept).

const EDGE_EMPTY := 0.02
const EDGE_OPAQUE := 0.98
const EDGE_RADIUS := 3
const MEDIAN_RADIUS := 5
const WHITE_MIN := 0.85

const PROGRESS := "res://qa/fringe_counts.json"


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var pack := ""
	var limit := 0
	for arg in args:
		if arg.begins_with("--pack="):
			pack = arg.trim_prefix("--pack=")
		elif arg.begins_with("--limit="):
			limit = int(arg.trim_prefix("--limit="))
	var progress := _load_progress()
	var files := _drawings(pack)
	var done := 0
	var total := 0
	for key in files:
		for path in files[key]:
			total += 1
			var row: Dictionary = progress.get(path, {})
			if int(row.get("fringe", -1)) == 0:
				continue
			if limit > 0 and done >= limit:
				_save_progress(progress)
				print("FRINGE BATCH stopped after %d file(s); %d left in this pack" %
					[done, _remaining(files, progress)])
				quit(0)
				return
			var measured := _measure(path)
			done += 1
			if measured.is_empty():
				print("FRINGE MISSING %s" % path)
				continue
			progress[path] = measured
			_save_progress(progress)
			print("FRINGE %-8s %-58s edge %5d of %6d body px  ->  fringe %4d (%s)"
				% [key, path.get_file(), measured["edge"], measured["body"],
					measured["fringe"], "%.2f %%" % measured["pct"]])
	_save_progress(progress)
	var rows := _summary(progress)
	print("\nFRINGE %d file(s) measured, %d still carrying a white rim, %d rim pixels total."
		% [rows["files"], rows["dirty"], rows["pixels"]])
	print("FRINGE wrote %s" % ProjectSettings.globalize_path(PROGRESS))
	quit(0)


func _remaining(files: Dictionary, progress: Dictionary) -> int:
	var left := 0
	for key in files:
		for path in files[key]:
			if int(progress.get(path, {}).get("fringe", -1)) != 0:
				left += 1
	return left


func _summary(progress: Dictionary) -> Dictionary:
	var dirty := 0
	var pixels := 0
	for path in progress:
		var n := int(progress[path].get("fringe", 0))
		pixels += n
		if n > 0:
			dirty += 1
	return {"files": progress.size(), "dirty": dirty, "pixels": pixels}


## path -> counts. `fringe` is the answer; the rest is the context that justifies it.
func _measure(path: String) -> Dictionary:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex == null and ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	if tex == null:
		return {}
	var img := tex.get_image()
	if img == null:
		return {}
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var body := 0
	var edge := 0
	var fringe := 0
	var edge_list: Array[int] = []
	for i in w * h:
		var a: int = data[i * 4 + 3]
		if a >= int(EDGE_OPAQUE * 255.0):
			body += 1
		elif a > int(EDGE_EMPTY * 255.0):
			edge += 1
			edge_list.append(i)
	for i in edge_list:
		var x := i % w
		var y := i / w
		if not _near_transparent(data, w, h, x, y):
			continue
		var o := i * 4
		var r: int = data[o]
		var g: int = data[o + 1]
		var b: int = data[o + 2]
		if mini(r, mini(g, b)) < int(WHITE_MIN * 255.0):
			continue
		var mine := _luma(r, g, b)
		var median := _opaque_median(data, w, h, x, y)
		if median < 0:
			continue
		if mine > median:
			fringe += 1
	return {
		"canvas": "%dx%d" % [w, h], "body": body, "edge": edge, "fringe": fringe,
		"pct": (100.0 * float(fringe) / float(maxi(edge, 1))),
	}


func _pixel(data: PackedByteArray, w: int, x: int, y: int) -> int:
	return (y * w + x) * 4


func _alpha(data: PackedByteArray, w: int, x: int, y: int) -> int:
	return data[_pixel(data, w, x, y) + 3]


## True when a pixel at (x, y) has an undrawn neighbour within EDGE_RADIUS.
func _near_transparent(data: PackedByteArray, w: int, h: int, x: int, y: int) -> bool:
	var cut := int(EDGE_EMPTY * 255.0)
	for dy in range(-EDGE_RADIUS, EDGE_RADIUS + 1):
		var py: int = y + dy
		if py < 0 or py >= h:
			continue
		for dx in range(-EDGE_RADIUS, EDGE_RADIUS + 1):
			var px: int = x + dx
			if px < 0 or px >= w:
				continue
			if _alpha(data, w, px, py) <= cut:
				return true
	return false


## Median luma (0..255) of the SOLID pixels within MEDIAN_RADIUS, or -1 when there are none.
func _opaque_median(data: PackedByteArray, w: int, h: int, x: int, y: int) -> int:
	var solid := int(EDGE_OPAQUE * 255.0)
	var values: Array[int] = []
	for dy in range(-MEDIAN_RADIUS, MEDIAN_RADIUS + 1):
		var py: int = y + dy
		if py < 0 or py >= h:
			continue
		for dx in range(-MEDIAN_RADIUS, MEDIAN_RADIUS + 1):
			var px: int = x + dx
			if px < 0 or px >= w:
				continue
			if _alpha(data, w, px, py) < solid:
				continue
			var o := _pixel(data, w, px, py)
			values.append(_luma(data[o], data[o + 1], data[o + 2]))
	if values.is_empty():
		return -1
	values.sort()
	return values[values.size() / 2]


func _luma(r: int, g: int, b: int) -> int:
	return (2126 * r + 7152 * g + 722 * b) / 10000


func _load_progress() -> Dictionary:
	if not FileAccess.file_exists(PROGRESS):
		return {}
	var f := FileAccess.open(PROGRESS, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}


func _save_progress(progress: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa"))
	var f := FileAccess.open(PROGRESS, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(progress, "\t", true))
	f.close()


## key -> [drawing paths], from every table that can put a drawing on the billboard: the roster's
## own frames, `Match2DArt.art_table`, Feedback's scene `SpriteFrames` and the K pitcher chain.
func _drawings(only: String) -> Dictionary:
	var out: Dictionary = {}
	for key in [&"feedback", &"lickshot"]:
		if only != "" and only != String(key):
			continue
		var paths: Array[String] = []
		var data: Dictionary = FighterRoster.profile(key)
		var frames: Dictionary = data.get("frames", {})
		if frames.is_empty() and bool(data.get("uses_scene_frames", false)):
			frames = _scene_frames()
		for anim in frames:
			for p in frames[anim]:
				_add(paths, String(p))
		var art: Dictionary = Match2DArt.art_table(key)
		for anim in art:
			var entry: Dictionary = art[anim]
			var single: Variant = entry.get("texture", null)
			if single is Texture2D:
				_add(paths, String(single.resource_path))
			for t in entry.get("textures", []):
				if t is Texture2D:
					_add(paths, String(t.resource_path))
		if art.has(&"box_chain_0") or key == &"feedback":
			for i in FighterRoster.PITCHER_BOX_FILES.size():
				_add(paths, FighterRoster.PITCHER_BOX_DIR + FighterRoster.PITCHER_BOX_FILES[i])
		paths.sort()
		out[key] = paths
	return out


func _add(paths: Array[String], path: String) -> void:
	if path == "" or path.ends_with("_df.png"):
		return
	if not paths.has(path):
		paths.append(path)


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
		var frames := sprite.sprite_frames
		for anim in frames.get_animation_names():
			var paths: Array = []
			for i in frames.get_frame_count(anim):
				var tex := frames.get_frame_texture(anim, i)
				if tex != null and String(tex.resource_path) != "":
					var path := String(tex.resource_path)
					if not paths.has(path):
						paths.append(path)
			if not paths.is_empty():
				out[StringName(anim)] = paths
	node.free()
	return out

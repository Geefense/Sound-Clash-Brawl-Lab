extends SceneTree
## PART XX (2026-12-05) — the standing-basis check: no drawing may be missing from the
## native-size table.
##
## `BaseFighter` sizes every 2D-match drawing from `Match2DArt.NATIVE` (that drawing's AUTHORED
## longest side), never from the imported texture, because the legacy reactions import with a
## 768 px cap and reading the texture size off those drew them at half size. A drawing that has no
## entry therefore silently falls back to the 1536 default and is drawn 3x too big — exactly the
## regression PART XIX chased. This tool walks every animation a 2D-match fighter can actually
## draw, from the three places that name a drawing (the roster's `frames`, `Match2DArt.art_table`
## and the K pitcher chain), and fails when one is missing or names the wrong authored size.
##
## Run from outside the project directory:
##   godot --headless --path godot --script res://tools/native_size_audit.gd
## Prints NATIVESIZE OK … / NATIVESIZE FAIL … and exits non-zero on any missing or wrong entry.

var _missing: Array[String] = []
var _wrong: Array[String] = []
var _checked := 0
var _skipped: Array[String] = []


func _initialize() -> void:
	for key in FighterRoster.ORDER:
		if not Match2DArt.NATIVE.has(key):
			_skipped.append(String(key))
			continue
		var required := _required_drawings(key)
		var table: Dictionary = Match2DArt.NATIVE[key]
		for anim in required:
			if not table.has(anim):
				_missing.append("%s.%s -> %s" % [key, anim, ", ".join(required[anim])])
				continue
			var want := float(table[anim])
			for path in required[anim]:
				var size := _png_size(String(path))
				if size == Vector2i.ZERO:
					_missing.append("%s.%s -> %s (file missing)" % [key, anim, path])
					continue
				_checked += 1
				var longest := float(maxi(size.x, size.y))
				if absf(longest - want) > 0.5:
					_wrong.append("%s.%s -> %s is %d px, table says %d"
						% [key, anim, path, int(longest), int(want)])

	for name in _skipped:
		print("NATIVESIZE SKIP %s: no 2D-match art table (drawn through the legacy path)" % name)
	for line in _missing:
		print("NATIVESIZE MISSING %s" % line)
	for line in _wrong:
		print("NATIVESIZE WRONG %s" % line)
	if _missing.is_empty() and _wrong.is_empty():
		print("NATIVESIZE OK: %d drawing(s) checked, every one has its authored size in Match2DArt.NATIVE."
			% _checked)
		quit(0)
		return
	print("NATIVESIZE FAIL: %d missing, %d wrong (of %d checked)." % [_missing.size(), _wrong.size(), _checked])
	quit(1)


## anim -> array of drawing paths, from every table that can put a drawing on the billboard.
func _required_drawings(key: StringName) -> Dictionary:
	var required: Dictionary = {}
	var data: Dictionary = FighterRoster.profile(key)
	var frames: Dictionary = data.get("frames", {})
	for anim in frames:
		var paths: Array = []
		for p in frames[anim]:
			paths.append(String(p))
		required[anim] = paths
	var art: Dictionary = Match2DArt.art_table(key)
	for anim in art:
		var entry: Dictionary = art[anim]
		var paths: Array = required.get(anim, [])
		var single: Variant = entry.get("texture", null)
		if single is Texture2D and String(single.resource_path) != "":
			paths.append(String(single.resource_path))
		for t in entry.get("textures", []):
			if t is Texture2D and String(t.resource_path) != "":
				paths.append(String(t.resource_path))
		if not paths.is_empty():
			required[anim] = paths
	# K's pitcher chain is installed by the roster, not by a `frames` key. Only the fighter whose art
	# table carries the chain draws it — `_apply_box_chain_frame()` answers for that one only.
	if art.has(&"box_chain_0"):
		for i in FighterRoster.PITCHER_BOX_FILES.size():
			required[&"box_chain_%d" % i] = [FighterRoster.PITCHER_BOX_DIR + FighterRoster.PITCHER_BOX_FILES[i]]
	return required


## A PNG's authored pixel size straight from its IHDR, so an import cap cannot hide it.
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

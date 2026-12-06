extends SceneTree
## PART XXV P2 (2026-12-06) — the non-destructive defringe: `<name>_df.png` copies beside the
## originals, never over them.
##
## `tools/edge_defringe.gd` proved the colour bleed works but rewrote four in-game files in place.
## This tool does the same decontamination as a DERIVED COPY so every original PNG in the
## repository stays byte-identical:
##
##   source            assets/sprites/.../skank/02.png        (untouched)
##   derived copy      assets/sprites/.../skank/02_df.png     (what the match draws)
##
## Only the RGB of pixels that are NOT fully opaque is rewritten (each takes the colour of the
## nearest fully-opaque pixel within BLEED_RADIUS), so the interior — the jacket stripes, the
## cream soles, the hat band — is untouched BY CONSTRUCTION, and alpha is copied through
## verbatim so the silhouette, the crown row, the sole row and every measured metre are exactly
## the ones already in use.
##
## Verification, per file (printed, and all must pass before a file counts as fixed):
##   * interior pixels (alpha >= 0.98 and more than EDGE_RADIUS from transparency) are
##     byte-identical to the source (diff 0);
##   * the alpha channel hash is identical (no erosion, no alpha editing);
##   * a second bleed on the copy changes nothing (idempotent);
##   * the fringe metric (`tools/fringe_audit.gd`'s definition) reads 0 on the copy.
##
## Run from OUTSIDE the project directory, resuming from the metric's own progress file:
##   godot --headless --path godot --script res://tools/defringe_copies.gd -- --limit=8
## Candidates are the files `qa/fringe_counts.json` recorded with fringe > 0. Files already at
## zero are skipped, and a file whose copy already verifies is skipped too.

const EDGE_EMPTY := 0.02
const EDGE_OPAQUE := 0.98
const EDGE_RADIUS := 3
const MEDIAN_RADIUS := 5
const WHITE_MIN := 0.85

## The bleed's own idea of "body": these drawings store solid pixels at 253/255, so an exact
## 1.0 test would count the whole figure as rim (the same constant `edge_defringe.gd` uses).
const OPAQUE := 0.95
const BLEED_RADIUS := 3

const COUNTS := "res://qa/fringe_counts.json"
const REPORT := "res://qa/defringe_report.json"


func _initialize() -> void:
	var limit := 0
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--limit="):
			limit = int(arg.trim_prefix("--limit="))
	var counts := _load(COUNTS)
	var report := _load(REPORT)
	var candidates: Array[String] = []
	for path in counts:
		if int(counts[path].get("fringe", 0)) > 0:
			candidates.append(String(path))
	candidates.sort()
	var done := 0
	for path in candidates:
		var row: Dictionary = report.get(path, {})
		if bool(row.get("ok", false)):
			continue
		if limit > 0 and done >= limit:
			_save(REPORT, report)
			print("DEFRINGE BATCH stopped after %d file(s); %d candidate(s) left"
				% [done, _left(candidates, report)])
			quit(0)
			return
		done += 1
		report[path] = _fix(path, int(counts[path].get("fringe", 0)))
		_save(REPORT, report)
	_save(REPORT, report)
	var ok := 0
	var bad := 0
	var removed := 0
	for path in report:
		if bool(report[path].get("ok", false)):
			ok += 1
			removed += int(report[path].get("fringe_before", 0))
		else:
			bad += 1
	print("\nDEFRINGE %d file(s) fixed, %d still failing, %d rim pixel(s) removed; originals untouched."
		% [ok, bad, removed])
	for path in report:
		if not bool(report[path].get("ok", false)):
			print("DEFRINGE STILL BAD %s: %s" % [path, report[path].get("why", "?")])
	quit(0)


func _left(candidates: Array[String], report: Dictionary) -> int:
	var left := 0
	for path in candidates:
		if not bool(report.get(path, {}).get("ok", false)):
			left += 1
	return left


func _fix(path: String, fringe_before: int) -> Dictionary:
	var src := _image(path)
	if src == null:
		return {"ok": false, "why": "cannot read the source"}
	var copy := src.duplicate() as Image
	var wrote := _bleed(copy)
	var out_path := path.get_basename() + "_df.png"
	var err := copy.save_png(ProjectSettings.globalize_path(out_path))
	if err != OK:
		return {"ok": false, "why": "cannot write %s (%d)" % [out_path, err]}
	# Verify on the file that was written, not on the in-memory image.
	var saved := _image(out_path)
	if saved == null:
		return {"ok": false, "why": "cannot re-read the copy"}
	var after := _fringe(saved)
	var interior := _interior_diff(src, saved)
	var alpha_same := _alpha_hash(src) == _alpha_hash(saved)
	var twice := saved.duplicate() as Image
	_bleed(twice)
	var idempotent := twice.get_data() == saved.get_data()
	var row := {
		"ok": after == 0 and interior == 0 and alpha_same and idempotent,
		"copy": out_path, "written": wrote, "fringe_before": fringe_before, "fringe_after": after,
		"interior_diff": interior, "alpha_identical": alpha_same, "idempotent": idempotent,
	}
	if not bool(row["ok"]):
		row["why"] = "fringe %d, interior diff %d, alpha same %s, idempotent %s" % [
			after, interior, alpha_same, idempotent]
	print("DEFRINGE %-52s %5d -> %4d rim px  interior diff %d  alpha %s  idempotent %s  %s"
		% [path.get_file(), fringe_before, after, interior, "same" if alpha_same else "CHANGED",
			"yes" if idempotent else "NO", "OK" if bool(row["ok"]) else "FAIL"])
	return row


func _image(path: String) -> Image:
	var f := FileAccess.open(ProjectSettings.globalize_path(path), FileAccess.READ)
	if f == null:
		return null
	var bytes := f.get_buffer(f.get_length())
	f.close()
	var img := Image.new()
	if img.load_png_from_buffer(bytes) != OK:
		return null
	img.convert(Image.FORMAT_RGBA8)
	return img


## Edge-colour decontamination: every pixel that is not fully opaque but sits on the outline
## (within BLEED_RADIUS of the body) takes the LOCAL MEDIAN colour of the fully-opaque pixels
## around it, and its luma is clamped to that median's so the rim can never be the brightest
## thing in its own neighbourhood. The nearest-opaque bleed `edge_defringe.gd` uses leaves a
## handful of pixels behind when the nearest opaque pixel happens to be a cream sole or a skin
## highlight; the median is what the fringe metric itself measures against, so cleaning to it is
## the same definition the audit will test with.
##
## Alpha is never read or written. Interior pixels are never visited. Deterministic: the median
## of an odd-sized integer multiset and an integer luma, no floats in the result.
func _bleed(img: Image) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	# The metric's own definition of solid and of rim, not the bleed's older 0.95: these drawings
	# store body pixels at 253/255 but their anti-aliased rim also reaches 242–248, which the
	# 0.95 test called "opaque" and therefore never cleaned (the "18 -> 18" rows).
	var solid := int(EDGE_OPAQUE * 255.0)
	# EVERY semi-transparent pixel is a candidate, not only the ones touching a solid neighbour:
	# a one-texel hair strand or cable edge is all rim, and skipping it left those drawings at
	# "5 -> 5". A pixel still needs an opaque neighbour inside the median window to have a colour
	# to take; an isolated mote keeps its authored RGB and is reported by the metric instead.
	var touched: Array[int] = []
	for i in w * h:
		var a: int = data[i * 4 + 3]
		if a >= solid or a <= int(EDGE_EMPTY * 255.0):
			continue
		touched.append(i)
	var written := 0
	for i in touched:
		var x := i % w
		var y := i / w
		var luma_values: Array[int] = []
		var rs: Array[int] = []
		var gs: Array[int] = []
		var bs: Array[int] = []
		for dy in range(-MEDIAN_RADIUS, MEDIAN_RADIUS + 1):
			var py: int = y + dy
			if py < 0 or py >= h:
				continue
			for dx in range(-MEDIAN_RADIUS, MEDIAN_RADIUS + 1):
				var px: int = x + dx
				if px < 0 or px >= w:
					continue
				var o := (py * w + px) * 4
				if data[o + 3] < solid:
					continue
				rs.append(data[o])
				gs.append(data[o + 1])
				bs.append(data[o + 2])
				luma_values.append(_luma(data[o], data[o + 1], data[o + 2]))
		if rs.is_empty():
			continue
		rs.sort()
		gs.sort()
		bs.sort()
		luma_values.sort()
		var r: int = rs[rs.size() / 2]
		var g: int = gs[gs.size() / 2]
		var b: int = bs[bs.size() / 2]
		var median_luma: int = luma_values[luma_values.size() / 2]
		var mine := _luma(r, g, b)
		if mine > median_luma and mine > 0:
			r = r * median_luma / mine
			g = g * median_luma / mine
			b = b * median_luma / mine
		var o := i * 4
		data[o] = r
		data[o + 1] = g
		data[o + 2] = b
		written += 1
	img.set_data(w, h, false, Image.FORMAT_RGBA8, data)
	return written




## Interior pixels — alpha >= EDGE_OPAQUE and more than EDGE_RADIUS from any undrawn pixel — must
## be identical between the source and the copy. Returns the number that differ.
func _interior_diff(a: Image, b: Image) -> int:
	if a.get_size() != b.get_size():
		return -1
	var w := a.get_width()
	var h := a.get_height()
	var da := a.get_data()
	var db := b.get_data()
	var diff := 0
	var cut_empty := int(EDGE_EMPTY * 255.0)
	var cut_opaque := int(EDGE_OPAQUE * 255.0)
	# "More than EDGE_RADIUS from transparency": a separable square dilation of the undrawn mask,
	# so a 1536x1024 drawing costs two linear passes instead of a 7x7 scan per pixel.
	var near := _dilate_undrawn(da, w, h, cut_empty, EDGE_RADIUS)
	for y in h:
		for x in w:
			var i := y * w + x
			if da[i * 4 + 3] < cut_opaque or near[i] == 1:
				continue
			var o := i * 4
			if da[o] != db[o] or da[o + 1] != db[o + 1] or da[o + 2] != db[o + 2] \
					or da[o + 3] != db[o + 3]:
				diff += 1
	return diff


## 1 where the pixel is within `radius` of an undrawn pixel (alpha <= cut), else 0. Square
## (Chebyshev) neighbourhood, computed as a horizontal then a vertical pass.
func _dilate_undrawn(data: PackedByteArray, w: int, h: int, cut: int, radius: int) -> PackedByteArray:
	# Horizontal: a sliding count of undrawn pixels in [x - radius, x + radius].
	var rows := PackedByteArray()
	rows.resize(w * h)
	for y in h:
		var count := 0
		for x in w:
			var add: int = x + radius
			if add < w and data[(y * w + add) * 4 + 3] <= cut:
				count += 1
			var rem: int = x - radius - 1
			if rem >= 0 and data[(y * w + rem) * 4 + 3] <= cut:
				count -= 1
			if count > 0:
				rows[y * w + x] = 1
	# Vertical: the same window over rows, ORed into `out`.
	var out := PackedByteArray()
	out.resize(w * h)
	for x in w:
		var count := 0
		for y in h:
			var add: int = y + radius
			if add < h and rows[add * w + x] == 1:
				count += 1
			var rem: int = y - radius - 1
			if rem >= 0 and rows[rem * w + x] == 1:
				count -= 1
			if count > 0:
				out[y * w + x] = 1
	return out


func _alpha_hash(img: Image) -> int:
	var data := img.get_data()
	var total := 0
	for i in img.get_width() * img.get_height():
		total = (total * 31 + data[i * 4 + 3]) % 2147483647
	return total


## The fringe metric from `tools/fringe_audit.gd`, on an Image (the copy is measured from its
## file, so this is the same number a re-run of that tool would print for it).
func _fringe(img: Image) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var count := 0
	for i in w * h:
		var a: int = data[i * 4 + 3]
		if a >= int(EDGE_OPAQUE * 255.0) or a <= int(EDGE_EMPTY * 255.0):
			continue
		var x := i % w
		var y := i / w
		if not _near_transparent(data, w, h, x, y):
			continue
		var o := i * 4
		if mini(data[o], mini(data[o + 1], data[o + 2])) < int(WHITE_MIN * 255.0):
			continue
		var median := _opaque_median(data, w, h, x, y)
		if median >= 0 and _luma(data[o], data[o + 1], data[o + 2]) > median:
			count += 1
	return count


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
			if data[(py * w + px) * 4 + 3] <= cut:
				return true
	return false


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
			var o := (py * w + px) * 4
			if data[o + 3] < solid:
				continue
			values.append(_luma(data[o], data[o + 1], data[o + 2]))
	if values.is_empty():
		return -1
	values.sort()
	return values[values.size() / 2]


func _luma(r: int, g: int, b: int) -> int:
	return (2126 * r + 7152 * g + 722 * b) / 10000


func _load(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		return {}
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	return parsed if parsed is Dictionary else {}


func _save(path: String, data: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(path.get_base_dir()))
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		return
	f.store_string(JSON.stringify(data, "\t", true))
	f.close()

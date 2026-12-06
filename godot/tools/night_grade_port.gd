extends SceneTree
## PART XXV P2 (2026-12-06) — `bake_night_fighter_grade.py` in GDScript, so a defringed copy can
## be re-graded without Python (this runner has no numpy or Pillow).
##
## The port is line-for-line the Python tool's `grade()`: the same constants, the same order
## (cool shadows → highlight knee with the jacket's red protected → the height-weighted string
## -light rim → the Clarks cap and sand bounce), the same `body_axis_x()` cluster rule for the
## rim's horizontal weight, the same `shifted()` neighbourhood, the same `ALPHA_CUT` band that
## keeps the transparent padding's authored RGB. No resize happens, so no resampler choice is
## involved (`Image.INTERPOLATE_LANCZOS` has nothing to do here).
##
## THE GATE. `--check` re-bakes one frame from the same source the shipped bake used and compares
## it against the shipped PNG byte for byte per channel:
##
##   godot --headless --path godot --script res://tools/night_grade_port.gd -- --check
##
## It passes when the maximum per-channel difference is <= 2/255 on at least 99.9 % of pixels.
## If it does not, NO frame may be re-baked by this port (the Python tool remains the authority
## and the shipped frames stay as they are). `--bake=<file>` writes `res://assets/sprites/
## legacy_feedback/night_grade/<file>` and is refused unless the gate passes.

const REFERENCE_HEIGHT_M := 1.542
const PIVOT_SIZE_WINDUP := REFERENCE_HEIGHT_M / 1204.0
const PIVOT_SIZE_PACK := REFERENCE_HEIGHT_M / 488.0
const PIVOT_SIZE_PRECONTACT := REFERENCE_HEIGHT_M / 433.0
const PIVOT_SIZE_WALK := REFERENCE_HEIGHT_M / 460.0

## (output file, source under res://, pivot x, pivot y, pixel size) — copied from the Python
## FRAMES table. Kept complete so this tool can re-bake any frame the Python tool can.
const FRAMES := [
	["box_01_knee_lift.png", "res://assets/sprites/legacy_feedback/box_01_knee_lift.png", 424.0, 1406.0, PIVOT_SIZE_WINDUP],
	["box_01_knee_lift_lean50.png", "res://assets/sprites/legacy_feedback/box_01_knee_lift_lean50.png", 424.0, 1406.0, PIVOT_SIZE_WINDUP],
	["box_01_knee_lift_lean100.png", "res://assets/sprites/legacy_feedback/box_01_knee_lift_lean100.png", 424.0, 1406.0, PIVOT_SIZE_WINDUP],
	["box_02_stride_out.png", "res://assets/sprites/legacy_feedback/box_02_stride_out.png", 220.0, 1351.0, PIVOT_SIZE_WINDUP],
	["box_03_plant.png", "res://assets/sprites/legacy_feedback/box_03_plant.png", 218.5, 1356.0, PIVOT_SIZE_WINDUP],
	["box_03b_precontact.png", "res://assets/sprites/legacy_feedback/box_03b_precontact.png", 740.5, 743.0, PIVOT_SIZE_PRECONTACT],
	["box_04_contact.png", "res://assets/sprites/legacy_feedback/box_04_contact.png", 901.0, 898.0, PIVOT_SIZE_PACK],
	["box_05_followthrough.png", "res://assets/sprites/legacy_feedback/box_05_followthrough.png", 912.0, 900.0, PIVOT_SIZE_PACK],
	["idle_01.png", "res://assets/sprites/legacy_feedback/idle_01.png", 768.0, 900.0, PIVOT_SIZE_PACK],
	["16_gut_punch.png", "res://assets/sprites/feedback/aligned/16_gut_punch.png", 768.0, 900.0, PIVOT_SIZE_PACK],
	["walk_01_contact_a.png", "res://assets/sprites/legacy_feedback/walk_01_contact_a.png", 229.7, 571.0, PIVOT_SIZE_WALK],
	["walk_02_pass_a.png", "res://assets/sprites/legacy_feedback/walk_02_pass_a.png", 229.7, 572.0, PIVOT_SIZE_WALK],
	["walk_03_contact_b.png", "res://assets/sprites/legacy_feedback/walk_03_contact_b.png", 229.7, 571.0, PIVOT_SIZE_WALK],
	["walk_04_pass_b.png", "res://assets/sprites/legacy_feedback/walk_04_pass_b.png", 229.7, 570.0, PIVOT_SIZE_WALK],
	["move_guard_block.png", "res://assets/sprites/legacy_feedback/move_guard_block.png", 768.0, 899.0, PIVOT_SIZE_PACK],
	["move_guard_crouch.png", "res://assets/sprites/legacy_feedback/move_guard_crouch.png", 768.0, 899.0, PIVOT_SIZE_PACK],
	["move_hit_gut_punch.png", "res://assets/sprites/legacy_feedback/move_hit_gut_punch.png", 768.0, 833.0, PIVOT_SIZE_PACK],
	["move_hit_recoil.png", "res://assets/sprites/legacy_feedback/move_hit_recoil.png", 768.0, 738.0, PIVOT_SIZE_PACK],
	["move_hit_dizzy.png", "res://assets/sprites/legacy_feedback/move_hit_dizzy.png", 768.0, 899.0, PIVOT_SIZE_PACK],
	["move_hit_knockout.png", "res://assets/sprites/legacy_feedback/move_hit_knockout.png", 768.0, 922.0, PIVOT_SIZE_PACK],
	["09_point.png", "res://assets/sprites/legacy_feedback/09_point.png", 768.0, 899.0, PIVOT_SIZE_PACK],
]

const OUT_DIR := "res://assets/sprites/legacy_feedback/night_grade/"
## The frame the gate is measured on: a baked drawing whose SOURCE the defringe pass never
## touched, so the comparison is against the same pixels the Python tool graded.
const CHECK_FRAME := "move_hit_gut_punch.png"

const HIGHLIGHT_AMOUNT := 0.30
const HIGHLIGHT_START := 0.58
const HIGHLIGHT_FULL := 0.92
const HIGHLIGHT_RED_PROTECT := 0.82
const SHADOW_GAIN := [0.82, 0.94, 1.16]
const SHADOW_START := 0.14
const SHADOW_END := 0.46
const RIM_COLOUR := [1.0, 0.72, 0.42]
const RIM_AMOUNT := 0.34
const RIM_WORLD_M := 0.005
const RIM_FEATHER := 0.62
const RIM_BOTTOM_M := 0.94
const RIM_TOP_M := 1.14
const RIM_AXIS_FULL_M := 0.30
const RIM_AXIS_GONE_M := 0.46
const SHOE_TOP_M := 0.30
const SHOE_FADE_M := 0.135
const SHOE_CAP_LUMA := 0.60
const SHOE_CAP_KNEE := 0.38
const SHOE_WARM_COLOUR := [0.55, 0.33, 0.18]
const SHOE_WARM_AMOUNT := 0.085
const SHOE_WARM_FADE_M := 0.22
const ALPHA_CUT := 0.22
const LUMA := [0.2126, 0.7152, 0.0722]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var bake := ""
	for arg in args:
		if arg.begins_with("--bake="):
			bake = arg.trim_prefix("--bake=")
	if "--check" in args or bake == "":
		if not _check():
			quit(1)
			return
	if bake == "":
		quit(0)
		return
	if not _check():
		print("NIGHTGRADE refuse to bake %s: the port did not pass its gate" % bake)
		quit(1)
		return
	quit(0 if _bake(bake) else 1)


func _check() -> bool:
	var frame := _frame(CHECK_FRAME)
	if frame.is_empty():
		print("NIGHTGRADE FAIL no frame table entry for %s" % CHECK_FRAME)
		return false
	var src := _image(String(frame[1]))
	if src == null:
		print("NIGHTGRADE FAIL cannot read %s" % frame[1])
		return false
	var baked := grade(src, float(frame[2]), float(frame[3]), float(frame[4]))
	var shipped := _image(OUT_DIR + String(frame[0]))
	if shipped == null:
		print("NIGHTGRADE FAIL cannot read the shipped bake")
		return false
	if shipped.get_width() != src.get_width() or shipped.get_height() != src.get_height():
		print("NIGHTGRADE FAIL canvas mismatch")
		return false
	var a := baked.get_data()
	var b := shipped.get_data()
	var total := src.get_width() * src.get_height()
	var worst := 0
	var over := 0
	var beyond := 0
	for i in total:
		var o := i * 4
		var d: int = maxi(maxi(absi(a[o] - b[o]), absi(a[o + 1] - b[o + 1])), absi(a[o + 2] - b[o + 2]))
		worst = maxi(worst, d)
		if d > 2:
			over += 1
		if d > 0:
			beyond += 1
	var pct := 100.0 * float(over) / float(total)
	print("NIGHTGRADE check %s %dx%d: max channel diff %d/255, %d px (%f %%) over 2/255, %d px differ at all"
		% [frame[0], src.get_width(), src.get_height(), worst, over, pct, beyond])
	var ok := pct <= 0.1
	print("NIGHTGRADE gate %s (needs <= 2/255 on >= 99.9 %% of pixels)" % ("PASSED" if ok else "FAILED"))
	return ok


func _bake(name: String) -> bool:
	var frame := _frame(name)
	if frame.is_empty():
		print("NIGHTGRADE no frame table entry for %s" % name)
		return false
	var src := _image(String(frame[1]))
	if src == null:
		return false
	var baked := grade(src, float(frame[2]), float(frame[3]), float(frame[4]))
	var path := ProjectSettings.globalize_path(OUT_DIR + name)
	if baked.save_png(path) != OK:
		print("NIGHTGRADE cannot write %s" % path)
		return false
	print("NIGHTGRADE baked %s from %s" % [path, frame[1]])
	return true


func _frame(name: String) -> Array:
	for frame in FRAMES:
		if String(frame[0]) == name:
			return frame
	return []


## `bake_night_fighter_grade.py`'s `grade()`, operation for operation.
func grade(src: Image, pivot_x: float, pivot_y: float, px: float) -> Image:
	var w := src.get_width()
	var h := src.get_height()
	var data := src.get_data()
	var r := PackedFloat32Array()
	var g := PackedFloat32Array()
	var b := PackedFloat32Array()
	var a := PackedFloat32Array()
	var luma := PackedFloat32Array()
	r.resize(w * h)
	g.resize(w * h)
	b.resize(w * h)
	a.resize(w * h)
	luma.resize(w * h)
	for i in w * h:
		var o := i * 4
		r[i] = float(data[o]) / 255.0
		g[i] = float(data[o + 1]) / 255.0
		b[i] = float(data[o + 2]) / 255.0
		a[i] = float(data[o + 3]) / 255.0
		luma[i] = r[i] * LUMA[0] + g[i] * LUMA[1] + b[i] * LUMA[2]
	# 1. Cooler shadows.
	for i in w * h:
		var dark: float = 1.0 - _smoothstep(SHADOW_START, SHADOW_END, luma[i])
		r[i] = r[i] * (1.0 + (SHADOW_GAIN[0] - 1.0) * dark)
		g[i] = g[i] * (1.0 + (SHADOW_GAIN[1] - 1.0) * dark)
		b[i] = b[i] * (1.0 + (SHADOW_GAIN[2] - 1.0) * dark)
	# 2 + 3. Highlights down, red protected.
	for i in w * h:
		var knee := _smoothstep(HIGHLIGHT_START, HIGHLIGHT_FULL, luma[i])
		var redness: float = clampf((r[i] - maxf(g[i], b[i])) / maxf(r[i], 1e-3), 0.0, 1.0)
		var protect: float = 1.0 - HIGHLIGHT_RED_PROTECT * _smoothstep(0.12, 0.50, redness)
		var scale: float = 1.0 - HIGHLIGHT_AMOUNT * knee * protect
		r[i] = r[i] * scale
		g[i] = g[i] * scale
		b[i] = b[i] * scale
	# 4. The height-weighted rim.
	var step_x := maxi(1, int(round(RIM_WORLD_M / px * 0.9)))
	var step_y := maxi(1, int(round(RIM_WORLD_M / px * 0.7)))
	var wide := maxi(2, int(round(RIM_WORLD_M / px * 2.6)))
	var edge := PackedFloat32Array()
	var inner := PackedFloat32Array()
	edge.resize(w * h)
	inner.resize(w * h)
	for i in w * h:
		edge[i] = 0.0
		inner[i] = 0.0
	for offset in [[0, step_x], [0, -step_x], [step_y, 0], [-step_y, 0], [step_y, step_x],
			[-step_y, -step_x]]:
		_max_with_shift(edge, a, w, h, int(offset[0]), int(offset[1]))
	for offset in [[0, wide], [0, -wide], [wide, 0], [-wide, 0], [wide, wide], [-wide, -wide]]:
		_max_with_shift(inner, a, w, h, int(offset[0]), int(offset[1]))
	var axis_x := _body_axis_x(a, w, h)
	for y in h:
		var height_m: float = (pivot_y - float(y)) * px
		var top := _smoothstep(RIM_BOTTOM_M, RIM_TOP_M, height_m)
		var shoe_row: float = 1.0 - _smoothstep(SHOE_FADE_M, SHOE_TOP_M, height_m)
		var warm_row: float = 1.0 - _smoothstep(0.0, SHOE_WARM_FADE_M, height_m)
		for x in w:
			var i := y * w + x
			if top > 0.0:
				var ring: float = clampf(edge[i] - RIM_FEATHER * inner[i], 0.0, 1.0)
				var axis: float = 1.0 - _smoothstep(RIM_AXIS_FULL_M, RIM_AXIS_GONE_M,
					absf(float(x) - axis_x) * px)
				var skin: bool = (r[i] - b[i]) > 0.18 and (g[i] - b[i]) > 0.10 \
					and luma[i] > 0.32
				var rim: float = clampf(ring * top * axis * (0.0 if skin else 1.0) * RIM_AMOUNT,
					0.0, 1.0)
				if rim > 0.0:
					r[i] = r[i] * (1.0 - rim) + RIM_COLOUR[0] * rim
					g[i] = g[i] * (1.0 - rim) + RIM_COLOUR[1] * rim
					b[i] = b[i] * (1.0 - rim) + RIM_COLOUR[2] * rim
			# 5. Clarks.
			var luma2: float = r[i] * LUMA[0] + g[i] * LUMA[1] + b[i] * LUMA[2]
			var capped: float = SHOE_CAP_LUMA + maxf(luma2 - SHOE_CAP_LUMA, 0.0) * SHOE_CAP_KNEE
			var shoe_scale: float = capped / maxf(luma2, 1e-4)
			var tan_w: float = clampf((r[i] - b[i]) / 0.22, 0.0, 1.0)
			var shoe: float = shoe_row * tan_w
			var k: float = 1.0 + (shoe_scale - 1.0) * shoe
			r[i] = r[i] * k
			g[i] = g[i] * k
			b[i] = b[i] * k
			var warm: float = SHOE_WARM_AMOUNT * shoe * warm_row
			r[i] = r[i] * (1.0 - warm) + SHOE_WARM_COLOUR[0] * warm
			g[i] = g[i] * (1.0 - warm) + SHOE_WARM_COLOUR[1] * warm
			b[i] = b[i] * (1.0 - warm) + SHOE_WARM_COLOUR[2] * warm
	var out := PackedByteArray()
	out.resize(w * h * 4)
	for i in w * h:
		var o := i * 4
		if a[i] < ALPHA_CUT:
			out[o] = data[o]
			out[o + 1] = data[o + 1]
			out[o + 2] = data[o + 2]
		else:
			out[o] = int(round(clampf(r[i], 0.0, 1.0) * 255.0))
			out[o + 1] = int(round(clampf(g[i], 0.0, 1.0) * 255.0))
			out[o + 2] = int(round(clampf(b[i], 0.0, 1.0) * 255.0))
		out[o + 3] = data[o + 3]
	var img := Image.create_from_data(w, h, false, Image.FORMAT_RGBA8, out)
	return img


## out[i] = max(out[i], 1 - alpha[i shifted by (dy, dx)]), zero-filled outside the canvas.
func _max_with_shift(out: PackedFloat32Array, alpha: PackedFloat32Array, w: int, h: int, dy: int, dx: int) -> void:
	for y in h:
		var sy: int = y + dy
		if sy < 0 or sy >= h:
			continue
		for x in w:
			var sx: int = x + dx
			if sx < 0 or sx >= w:
				continue
			var value: float = 1.0 - alpha[sy * w + sx]
			if value > out[y * w + x]:
				out[y * w + x] = value


## The Python `body_axis_x()`: the midpoint of the two widest sole clusters in the bottom 32 %
## of the figure, where a cluster is a run of occupied COLUMNS separated by more than 12 px.
func _body_axis_x(alpha: PackedFloat32Array, w: int, h: int) -> float:
	var top := -1
	var bottom := -1
	for y in h:
		for x in w:
			if alpha[y * w + x] >= ALPHA_CUT:
				if top < 0:
					top = y
				bottom = y
				break
	if top < 0:
		return float(w) * 0.5
	var band_top: int = bottom - int(0.32 * float(bottom - top))
	var occupied: Array[int] = []
	for x in w:
		var any := false
		for y in range(band_top, bottom + 1):
			if alpha[y * w + x] >= ALPHA_CUT:
				any = true
				break
		if any:
			occupied.append(x)
	if occupied.is_empty():
		return float(w) * 0.5
	var clusters: Array = []
	var start: int = occupied[0]
	var prev: int = occupied[0]
	for c in occupied:
		if c - prev > 12:
			clusters.append([start, prev])
			start = c
		prev = c
	clusters.append([start, prev])
	clusters.sort_custom(func(p, q): return (p[1] - p[0]) > (q[1] - q[0]))
	var sum := 0.0
	var count: int = mini(2, clusters.size())
	for i in count:
		sum += (float(clusters[i][0]) + float(clusters[i][1])) * 0.5
	return sum / float(maxi(count, 1))


func _smoothstep(edge0: float, edge1: float, x: float) -> float:
	var t: float = clampf((x - edge0) / (edge1 - edge0), 0.0, 1.0)
	return t * t * (3.0 - 2.0 * t)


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

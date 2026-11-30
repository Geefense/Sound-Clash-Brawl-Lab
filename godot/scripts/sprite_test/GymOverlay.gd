extends CanvasLayer
## Preview-only gym overlay (review loop, `U` or `&overlay=1`). OFF at boot.
##
## It draws over the illustrated BOX loop on the same fight camera: the collision, hurt and
## active attack rectangles the MATCH reads (not a second copy of the numbers), a marker for
## each foot and the contact shadow's own anchor, a rear-heel line that stays fixed while poses
## are stepped, the lowest opaque row of each foot measured from the drawing, and a pose HUD.
##
## Nothing here is gameplay. The rectangles are read from the shipped `BaseFighter` data at
## enable time; the feet are measured from each PNG's alpha channel once and cached by file
## name; the overlay is invisible and does not process while off. It is never built in the
## drill or the match (`SpriteStageTest.start_drill()` turns it off, and the match never loads
## this scene). Both BOX timing chains (A · 3222 and B · 4212) use the same timeline entries, so
## the same layers follow either chain.
##
## Alpha measurement mirrors `tools/box_pose_measure.py`: a foot is an 8-connected opaque blob
## of at least 2500 px in the bottom 32 % of the figure, its sole is the run of pixels in its
## lowest 12 rows, and the scene's own pivot row is the ground line. The rear foot is the one
## with the smaller sole centre (the drawings face right), and its heel is that sole's back
## edge. The hat is the topmost narrow run inside the feet's span; the shoulder is the widest
## row in the upper torso band, so the oversized palm cannot be mistaken for the hat.

const FONT := preload("res://assets/fonts/ChakraPetch-Bold.ttf")
const ALPHA_CUT := 0.22
const SHOE_MIN_AREA := 2500
const BAND_FRACTION := 0.32
const SOLE_ROWS := 12
const PX_PER_M := 140.0

const INK := Color(0.97, 0.95, 0.88, 1.0)
const MUTED := Color(0.72, 0.71, 0.66, 1.0)
const PANEL := Color(0.04, 0.035, 0.05, 0.84)
const BODY_COLOUR := Color(0.28, 0.82, 1.0, 1.0)
const HURT_COLOUR := Color(0.45, 1.0, 0.48, 1.0)
const ATTACK_COLOUR := Color(1.0, 0.32, 0.42, 1.0)
const FOOT_COLOUR := Color(1.0, 0.86, 0.30, 1.0)
const SHADOW_COLOUR := Color(0.78, 0.52, 1.0, 1.0)
const HEEL_COLOUR := Color(1.0, 0.60, 0.18, 1.0)
const SOLE_COLOUR := Color(0.38, 1.0, 0.95, 1.0)
## Proposal colours (PART X). Deliberately outside the shipped-box palette: orange = proposed
## hurt, ice blue = per-tick FOLLOW, lavender = FIXED across the active window.
const PROPOSED_HURT_COLOUR := Color(1.0, 0.58, 0.16, 1.0)
const FOLLOW_COLOUR := Color(0.55, 0.88, 1.0, 1.0)
const FIXED_COLOUR := Color(0.82, 0.62, 1.0, 1.0)

const POSE_NAMES := [
	"knee lift", "knee lift · 50 % lean", "knee lift · 100 % lean",
	"stride out", "plant", "pre-contact", "palm contact", "follow-through",
	"rest · follow-through",
]
## Which authored phase a loop entry belongs to, for the readout.
const POSE_PHASES := [
	"startup", "startup", "startup", "startup", "startup", "startup", "active",
	"recovery", "rest",
]

var stage: Node = null
var on: bool = false
## True while the BOX practice drill's `?rects=1` mode is showing the overlay. Then only the
## proposals are painted (the review boolean/feet/HUD layers would measure the drill's own
## drawing in the wrong state), and the defender's measured hurt box joins them.
var drill_mode: bool = false
var show_bounds: bool = true
var show_feet: bool = true
var show_rear_heel: bool = true
var show_soles: bool = true
var show_pose_hud: bool = true
var show_proposed: bool = true

var _painter = null
var _cache: Dictionary = {}
var _palm_cache: Dictionary = {}
var _body_size := Vector2(60, 160)
var _body_pos := Vector2(0, -80)
var _stand_size := Vector2(60, 160)
var _crouch_size := Vector2(60, 96)
var _box: Dictionary = {}
var _data_ready: bool = false
## The rear heel's world x when the line was locked, and the drawing it was locked on.
var _rear_heel_lock_x: float = 0.0
var _rear_heel_lock_m: float = 0.0
var _rear_heel_lock_name: String = ""
var _last_cursor: int = -1
var _last_metrics: Dictionary = {}
var _notice: String = ""


class Painter:
	extends Control
	var host = null

	func _draw() -> void:
		if host != null:
			host.paint(self)


func _ready() -> void:
	layer = 7
	_painter = Painter.new()
	_painter.name = "OverlayPainter"
	_painter.host = self
	_painter.set_anchors_preset(Control.PRESET_FULL_RECT)
	_painter.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_painter)
	visible = false
	set_process(false)


## Called by the stage. Enabling locks the rear-heel line on the knee-lift drawing; turning a
## layer back on re-locks it to the pose on screen, which is how a new reference is chosen.
func set_on(value: bool) -> void:
	on = value
	visible = value
	set_process(value)
	if value:
		_ensure_data()
		if stage != null:
			_ensure_metrics(int(stage.get("_cursor")))
		_lock_rear_heel()
		_notice = ""
	if _painter != null:
		_painter.queue_redraw()


func set_overlay_layer(id: String, value: bool) -> void:
	match id:
		"bounds":
			show_bounds = value
		"feet":
			show_feet = value
		"rear_heel":
			show_rear_heel = value
			if value:
				_lock_rear_heel()
		"soles":
			show_soles = value
		"pose_hud":
			show_pose_hud = value
		"proposed":
			show_proposed = value
	if _painter != null:
		_painter.queue_redraw()


func layer_state() -> Dictionary:
	return {
		"bounds": show_bounds, "feet": show_feet, "rear_heel": show_rear_heel,
		"soles": show_soles, "pose_hud": show_pose_hud, "proposed": show_proposed,
	}


func _process(_delta: float) -> void:
	if not on or stage == null:
		return
	var cursor := int(stage.get("_cursor"))
	if cursor != _last_cursor:
		_ensure_metrics(cursor)
		_last_cursor = cursor
	if _painter != null:
		_painter.queue_redraw()


# ---------------------------------------------------------------- drill hooks
## The attack tick the DRILL is on, or the review loop's own tick. One accessor so the palm
## proposal follows the real combat tick in the drill and the playback tick in the review.
func _active_tick() -> int:
	if stage == null:
		return 0
	if stage.has_method("overlay_tick"):
		return int(stage.call("overlay_tick"))
	return int(stage.get("tick"))


## Only the proposals are painted in the drill: Feedback's per-drawing HURT, the palm ATTACK,
## and the defender's own measured HURT. No review-only layer guesses at the drill's state.
func _paint_drill(p: Control) -> void:
	var camera: Camera3D = stage.get("camera")
	if camera == null or not camera.is_inside_tree():
		return
	_ensure_data()
	var cursor := int(stage.get("_cursor"))
	var px_sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	var pivots: Array = stage.get("_pivots")
	if cursor < 0 or cursor >= px_sizes.size() or cursor >= pivots.size():
		return
	var px := px_sizes[cursor]
	var pivot: Vector2 = pivots[cursor]
	var root_x := float(stage.get("root_x"))
	var metrics := _ensure_metrics(cursor)
	# Feedback's measured HURT for the BOX drawing on screen (the ready stance uses the drill's
	# own idle art, which is not one of these eight drawings).
	var idle := stage.has_method("overlay_drill_idle") and bool(stage.call("overlay_drill_idle"))
	var body: Dictionary = metrics.get("proposed_body", {})
	if not idle and not body.is_empty():
		var r := _screen_match(camera, root_x, _canvas_rect(body, px, pivot))
		p.draw_rect(r, Color(PROPOSED_HURT_COLOUR.r, PROPOSED_HURT_COLOUR.g,
			PROPOSED_HURT_COLOUR.b, 0.05), true)
		p.draw_rect(r, PROPOSED_HURT_COLOUR, false, 2.0)
		var mrect := match_rect(body, px, pivot)
		_label(p, r.position + Vector2(2, 13),
			"PROPOSED HURT d%d/8 · %d×%d @ (%d,%d)" % [
				mini(cursor, 7) + 1, int(round(mrect.size.x)), int(round(mrect.size.y)),
				int(round(mrect.position.x)), int(round(mrect.position.y))],
			PROPOSED_HURT_COLOUR, 10)
	# The defender's own measured HURT, drawn even when no attack is running.
	if stage.has_method("drill_proposed_defender"):
		var d: Dictionary = stage.call("drill_proposed_defender")
		if not d.is_empty():
			var dr := _screen_match(camera, float(d["root_x"]), d["rect"] as Rect2)
			p.draw_rect(dr, Color(PROPOSED_HURT_COLOUR.r, PROPOSED_HURT_COLOUR.g,
				PROPOSED_HURT_COLOUR.b, 0.09), true)
			p.draw_rect(dr, PROPOSED_HURT_COLOUR, false, 2.0)
			var drect: Rect2 = d["rect"]
			_label(p, Vector2(dr.position.x + 2, dr.end.y - 6),
				"PROPOSED HURT (defender) · %d×%d @ (%d,%d)" % [
					int(round(drect.size.x)), int(round(drect.size.y)),
					int(round(drect.position.x)), int(round(drect.position.y))],
				PROPOSED_HURT_COLOUR, 10)
	# The palm ATTACK proposal only on the attack's own active ticks.
	var tick := _active_tick()
	var startup := int(_box.get("startup", 9))
	if tick < startup or tick >= startup + int(_box.get("active", 4)):
		return
	var props := attack_proposals()
	if props.is_empty():
		return
	var follow_rect: Rect2 = props["fixed"]
	for entry in props["follow"]:
		if int(entry["tick"]) == tick:
			follow_rect = entry["rect"]
			break
	var fs := _screen_match(camera, root_x, follow_rect)
	var xs := _screen_match(camera, root_x, props["fixed"] as Rect2)
	p.draw_rect(fs, Color(FOLLOW_COLOUR.r, FOLLOW_COLOUR.g, FOLLOW_COLOUR.b, 0.05), true)
	p.draw_rect(fs, FOLLOW_COLOUR, false, 3.0)
	_draw_dashed_rect(p, xs, FIXED_COLOUR, 2.0, 7.0)
	_label(p, fs.position + Vector2(2, 13),
		"PROPOSED PALM · %d×%d @ (%d,%d) · active ticks %d-%d" % [
			int(round(follow_rect.size.x)), int(round(follow_rect.size.y)),
			int(round(follow_rect.position.x)), int(round(follow_rect.position.y)),
			startup, startup + int(_box.get("active", 4)) - 1],
		FOLLOW_COLOUR, 10)
	_label(p, Vector2(xs.position.x + 2, xs.end.y - 5), "PROPOSED FIXED · one palm held",
		FIXED_COLOUR, 10)


## The overlay's own alpha measurement and canvas→match projection, exposed so the drill's
## `?rects=1` mode uses exactly the numbers this overlay paints (one implementation, no drift).
func measured_body(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {}
	var m := _cached_measure(tex)
	var body: Dictionary = m.get("proposed_body", {})
	return body.duplicate()


func palm_rect_for(tex: Texture2D, px: float, pivot: Vector2) -> Rect2:
	var palm := _palm_for(tex)
	if palm.is_empty():
		return Rect2()
	return _canvas_rect(palm, px, pivot)


func match_rect(canvas: Dictionary, px: float, pivot: Vector2) -> Rect2:
	if canvas.is_empty():
		return Rect2()
	return _canvas_rect(canvas, px, pivot)


# ---------------------------------------------------------------- live data
func _ensure_data() -> void:
	if _data_ready:
		return
	_data_ready = true
	# The shipped fighter's own tables. `new()` is not in the tree, so `_ready` (input actions,
	# signals, HUD wiring) never runs; this reads the declared `attacks` / hurt sizes only.
	var bf := BaseFighter.new()
	if bf != null:
		_stand_size = bf.stand_size
		_crouch_size = bf.crouch_size
		if bf.attacks.has(&"strong"):
			_box = (bf.attacks[&"strong"] as Dictionary).duplicate(true)
		bf.free()
	# The collision body is a scene shape, not `stand_size`; read it from the shipped scene.
	var packed := load("res://scenes/BaseFighter.tscn") as PackedScene
	if packed != null:
		var inst := packed.instantiate()
		var body := inst.get_node_or_null("Body") as CollisionShape2D
		if body != null and body.shape is RectangleShape2D:
			_body_size = (body.shape as RectangleShape2D).size
			_body_pos = body.position
		inst.free()


func _metrics_for_cursor(cursor: int) -> Dictionary:
	return _ensure_metrics(cursor)


func _ensure_metrics(cursor: int) -> Dictionary:
	if stage == null:
		return {}
	var textures: Array = stage.get("_textures")
	if cursor < 0 or cursor >= textures.size():
		return {}
	var tex := textures[cursor] as Texture2D
	if tex == null:
		return {}
	_last_metrics = _cached_measure(tex)
	return _last_metrics


## One alpha pass per file, but an EMPTY result is not kept: in the exported Web build a
## texture can still be undecoded when the drill boots, and caching that empty pass would make
## every later measurement of the drawing impossible.
func _cached_measure(tex: Texture2D) -> Dictionary:
	var key := tex.resource_path.get_file()
	if key == "":
		key = str(tex.get_instance_id())
	if _cache.has(key) and not (_cache[key] as Dictionary).is_empty():
		return _cache[key]
	var m := _measure(tex)
	if not m.is_empty():
		_cache[key] = m
	return m


## One alpha-channel pass per drawing, then cached. Reads the drawing the sprite actually
## displays (a Night-graded copy has the same alpha and the same file name).
func _measure(tex: Texture2D) -> Dictionary:
	var img := tex.get_image()
	if img == null or img.is_empty():
		return {}
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var cut := int(round(ALPHA_CUT * 255.0))
	var row_min := PackedInt32Array()
	var row_max := PackedInt32Array()
	row_min.resize(h)
	row_max.resize(h)
	row_min.fill(w)
	row_max.fill(-1)
	var top := -1
	var bottom := -1
	for y in h:
		var base := y * w * 4
		var mn := w
		var mx := -1
		for x in w:
			if data[base + x * 4 + 3] >= cut:
				if x < mn:
					mn = x
				if x > mx:
					mx = x
		if mx >= 0:
			row_min[y] = mn
			row_max[y] = mx
			if top < 0:
				top = y
			bottom = y
	if top < 0:
		return {"file": tex.resource_path.get_file(), "empty": true}
	var figure_h := bottom - top + 1
	var band_top := bottom - int(BAND_FRACTION * float(figure_h))
	var feet := _feet(data, w, h, band_top, bottom)
	feet.sort_custom(func(a, b): return float(a["centre"]) < float(b["centre"]))
	var rear: Dictionary = feet[0] if not feet.is_empty() else {}
	var lead: Dictionary = feet[feet.size() - 1] if feet.size() > 1 else rear
	var hat := _hat(row_min, row_max, top, bottom, rear, lead)
	var shoulder := _shoulder(row_min, row_max, top, bottom, rear, lead)
	var proposed_body := _proposed_body(data, w, h, top, bottom, feet)
	return {
		"file": tex.resource_path.get_file(),
		"canvas": Vector2i(w, h),
		"top": top,
		"bottom": bottom,
		"feet": feet,
		"rear": rear,
		"lead": lead,
		"rear_heel_col": float(rear.get("x_min", 0.0)),
		"hat_x": float(hat.get("x", 0.0)),
		"hat_row": int(hat.get("row", top)),
		"shoulder_x": float(shoulder.get("x", 0.0)),
		"shoulder_row": int(shoulder.get("row", top)),
		"proposed_body": proposed_body,
	}


## The feet: 8-connected runs in the bottom band, grouped by union-find. The mic cord's floor
## loop is thin, so the 2500 px area floor drops it exactly as the Python check does.
func _feet(data: PackedByteArray, w: int, h: int, band_top: int, bottom: int) -> Array:
	var cut := int(round(ALPHA_CUT * 255.0))
	var parent := PackedInt32Array()
	var all_runs: Array = []
	var prev: Array = []
	for y in range(maxi(band_top, 0), bottom + 1):
		var runs: Array = []
		var x := 0
		var base := y * w * 4
		while x < w:
			if data[base + x * 4 + 3] >= cut:
				var start := x
				while x < w and data[base + x * 4 + 3] >= cut:
					x += 1
				runs.append([start, x - 1])
			else:
				x += 1
		var current: Array = []
		for r in runs:
			var comp := -1
			var seen: Array = []
			for p in prev:
				if not (r[1] < p[0] or r[0] > p[1]):
					var root := _find(parent, int(p[2]))
					if comp < 0:
						comp = root
					elif root != comp and not seen.has(root):
						comp = _union(parent, comp, root)
						seen.append(root)
			if comp < 0:
				comp = parent.size()
				parent.append(comp)
			comp = _find(parent, comp)
			all_runs.append([y, r[0], r[1], comp])
			current.append([r[0], r[1], comp])
		prev = current
	var stats: Dictionary = {}
	for run in all_runs:
		var root := _find(parent, int(run[3]))
		if not stats.has(root):
			stats[root] = {"area": 0, "x_min": w, "x_max": -1, "low": 0, "runs": []}
		var s: Dictionary = stats[root]
		s["area"] = int(s["area"]) + int(run[2]) - int(run[1]) + 1
		s["x_min"] = mini(int(s["x_min"]), int(run[1]))
		s["x_max"] = maxi(int(s["x_max"]), int(run[2]))
		s["low"] = maxi(int(s["low"]), int(run[0]))
		(s["runs"] as Array).append(run)
	var feet: Array = []
	for root in stats:
		var s: Dictionary = stats[root]
		if int(s["area"]) < SHOE_MIN_AREA:
			continue
		var low := int(s["low"])
		var sole_area := 0
		var sole_sum := 0.0
		var sole_min := w
		var sole_max := -1
		for run in s["runs"]:
			if int(run[0]) < low - SOLE_ROWS + 1:
				continue
			var a := int(run[0])
			var b := int(run[1])
			var c := int(run[2])
			var length := c - b + 1
			sole_area += length
			sole_sum += (float(b) + float(c)) * 0.5 * float(length)
			sole_min = mini(sole_min, b)
			sole_max = maxi(sole_max, c)
		if sole_area == 0:
			continue
		feet.append({
			"centre": sole_sum / float(sole_area),
			"x_min": sole_min,
			"x_max": sole_max,
			"low": low,
			"width": sole_max - sole_min + 1,
			"area": int(s["area"]),
		})
	return feet


func _find(parent: PackedInt32Array, i: int) -> int:
	var n := i
	while n >= 0 and n < parent.size() and parent[n] != n:
		parent[n] = parent[parent[n]]
		n = parent[n]
	return n


func _union(parent: PackedInt32Array, a: int, b: int) -> int:
	var ra := _find(parent, a)
	var rb := _find(parent, b)
	if ra == rb:
		return ra
	if ra < rb:
		parent[rb] = ra
		return ra
	parent[ra] = rb
	return rb


## The hat: the widest row in the crown band, measured only over the body's own column range
## (rear heel to 80 % of the way to the lead sole). The contact drawing's oversized palm is the
## topmost thing in the canvas and lies outside that range, so it cannot become the "hat".
func _hat(row_min: PackedInt32Array, row_max: PackedInt32Array, top: int, bottom: int,
		rear: Dictionary, lead: Dictionary) -> Dictionary:
	if rear.is_empty():
		return {"x": 0.0, "row": top}
	var span := maxf(float(lead.get("x_max", rear.get("x_max", 0))) - float(rear.get("x_min", 0)), 1.0)
	var lo := int(rear.get("x_min", 0))
	var hi := int(float(lo) + span * 0.80)
	var h := bottom - top + 1
	var start := top
	var finish := top + maxi(10, int(0.14 * float(h)))
	var best_row := start
	var best_width := -1
	var best_min := 0
	var best_max := 0
	for y in range(maxi(start, 0), mini(finish, row_min.size() - 1) + 1):
		if row_max[y] < 0:
			continue
		var mn := maxi(row_min[y], lo)
		var mx := mini(row_max[y], hi)
		if mx < mn:
			continue
		if mx - mn > best_width:
			best_width = mx - mn
			best_row = y
			best_min = mn
			best_max = mx
	if best_width < 0:
		return {"x": (float(row_min[top]) + float(row_max[top])) * 0.5, "row": top}
	return {"x": (float(best_min) + float(best_max)) * 0.5, "row": best_row}


## The shoulder: the widest row just below the crown band, over the torso's own columns
## (rear heel to 65 % of the way to the lead sole), so the raised arm does not drag the landmark
## out to the hand.
func _shoulder(row_min: PackedInt32Array, row_max: PackedInt32Array, top: int, bottom: int,
		rear: Dictionary, lead: Dictionary) -> Dictionary:
	if rear.is_empty():
		return {"x": 0.0, "row": top}
	var span := maxf(float(lead.get("x_max", rear.get("x_max", 0))) - float(rear.get("x_min", 0)), 1.0)
	var lo := int(rear.get("x_min", 0))
	var hi := int(float(lo) + span * 0.65)
	var h := bottom - top + 1
	var start := top + int(0.16 * float(h))
	var finish := top + int(0.36 * float(h))
	var best_row := start
	var best_width := -1
	var best_min := 0
	var best_max := 0
	for y in range(maxi(start, 0), mini(finish, row_min.size() - 1) + 1):
		if row_max[y] < 0:
			continue
		var mn := maxi(row_min[y], lo)
		var mx := mini(row_max[y], hi)
		if mx < mn:
			continue
		if mx - mn > best_width:
			best_width = mx - mn
			best_row = y
			best_min = mn
			best_max = mx
	if best_width < 0:
		return {"x": 0.0, "row": start}
	return {"x": (float(best_min) + float(best_max)) * 0.5, "row": best_row}


## The proposed HURT bounds: head/hat to feet, with the extended arm, palm and mic cord left
## out. The feet's own x range gives the stance; a central run in the hips/legs band gives the
## torso; a central run in the crown band gives the hat/hair. The central run is the one that
## contains the stance centre, so a raised hand or the oversized palm (a separate run) cannot
## widen the box, and the thin cable is never a run of its own at those heights.
func _proposed_body(data: PackedByteArray, w: int, h: int, top: int, bottom: int,
		feet: Array) -> Dictionary:
	if feet.is_empty():
		return {}
	var cut := int(round(ALPHA_CUT * 255.0))
	var fl := w
	var fr := -1
	for f in feet:
		fl = mini(fl, int(f["x_min"]))
		fr = maxi(fr, int(f["x_max"]))
	if fr < fl:
		return {}
	var cx := (fl + fr) / 2
	var fh := bottom - top + 1
	var tl := w
	var tr := -1
	for y in range(top + int(0.55 * float(fh)), mini(top + int(0.75 * float(fh)), bottom) + 1):
		var run := _row_run(data, w, y, cx, cut)
		if not run.is_empty():
			tl = mini(tl, run[0])
			tr = maxi(tr, run[1])
	# The hat sits over the TORSO, not necessarily over the stance centre: a lunge's feet can be
	# far forward, and using their midpoint would miss the crown entirely. The torso run's own
	# centre is the body's vertical axis, so the crown run is the one that contains that.
	var hcx := (tl + tr) / 2 if tr >= 0 else cx
	var hl := w
	var hr := -1
	var ht := -1
	for y in range(top, mini(top + int(0.15 * float(fh)), bottom) + 1):
		# Nearest crown run, not "must contain": the hat can sit a little off the torso axis,
		# while a raised hand or the palm is far enough away to be rejected by the distance cap.
		var run := _row_run_near(data, w, y, hcx, cut, int(0.12 * float(w)))
		if run.is_empty():
			continue
		if ht < 0:
			ht = y
		hl = mini(hl, run[0])
		hr = maxi(hr, run[1])
	var left := mini(fl, hl if hr >= 0 else fl)
	var right := maxi(fr, hr if hr >= 0 else fr)
	if tr >= 0:
		left = mini(left, tl)
		right = maxi(right, tr)
	var body_bottom := bottom
	for f in feet:
		body_bottom = maxi(body_bottom, int(f["low"]))
	return {
		"left": left, "right": right, "top": ht if ht >= 0 else top, "bottom": body_bottom,
	}


## The opaque run on row `y` that contains column `cx`, or an empty array. Runs are how the
## body's own silhouette is separated from an arm or a palm that happens to sit beside it.
func _row_run_near(data: PackedByteArray, w: int, y: int, cx: int, cut: int,
		max_dist: int) -> PackedInt32Array:
	var best := PackedInt32Array()
	var best_d := max_dist + 1
	var x := 0
	var base := y * w * 4
	while x < w:
		if data[base + x * 4 + 3] >= cut:
			var start := x
			while x < w and data[base + x * 4 + 3] >= cut:
				x += 1
			var d := absi((start + x - 1) / 2 - cx)
			if d < best_d:
				best_d = d
				best = PackedInt32Array([start, x - 1])
		else:
			x += 1
	return best


func _row_run(data: PackedByteArray, w: int, y: int, cx: int, cut: int) -> PackedInt32Array:
	var x := 0
	var base := y * w * 4
	while x < w:
		if data[base + x * 4 + 3] >= cut:
			var start := x
			while x < w and data[base + x * 4 + 3] >= cut:
				x += 1
			if start <= cx and x - 1 >= cx:
				return PackedInt32Array([start, x - 1])
		else:
			x += 1
	return PackedInt32Array()


## The oversized palm, from its own skin component. The palm is the largest skin run in the
## contact drawing; cutting that component at its midpoint along x and keeping the right half
## gives "middle of the palm to the fingertips" without the wrist, heel, sleeve or arm. The
## full component height is used so the box covers the palm's height, not just the fingers.
func _palm_for(tex: Texture2D) -> Dictionary:
	if tex == null:
		return {}
	var key := tex.resource_path.get_file()
	if key == "":
		key = str(tex.get_instance_id())
	if _palm_cache.has(key) and not (_palm_cache[key] as Dictionary).is_empty():
		return _palm_cache[key]
	var rect := _measure_palm(tex)
	if not rect.is_empty():
		_palm_cache[key] = rect
	return rect


func _is_skin(data: PackedByteArray, i: int) -> bool:
	if data[i + 3] < 140:
		return false
	var r := int(data[i])
	var g := int(data[i + 1])
	var b := int(data[i + 2])
	return r > 120 and g > 55 and b < 180 and r > g + 25 and g > b + 8 and r > b + 50


func _measure_palm(tex: Texture2D) -> Dictionary:
	var img := tex.get_image()
	if img == null or img.is_empty():
		return {}
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var parent := PackedInt32Array()
	var all_runs: Array = []
	var prev: Array = []
	for y in h:
		var runs: Array = []
		var x := 0
		var base := y * w * 4
		while x < w:
			if _is_skin(data, base + x * 4):
				var start := x
				while x < w and _is_skin(data, base + x * 4):
					x += 1
				runs.append([start, x - 1])
			else:
				x += 1
		var current: Array = []
		for r in runs:
			var comp := -1
			for p in prev:
				if not (r[1] < p[0] or r[0] > p[1]):
					var root := _find(parent, int(p[2]))
					if comp < 0:
						comp = root
					elif root != comp:
						comp = _union(parent, comp, root)
			if comp < 0:
				comp = parent.size()
				parent.append(comp)
			comp = _find(parent, comp)
			all_runs.append([y, r[0], r[1], comp])
			current.append([r[0], r[1], comp])
		prev = current
	var stats: Dictionary = {}
	for run in all_runs:
		var root := _find(parent, int(run[3]))
		if not stats.has(root):
			stats[root] = {"area": 0, "x_min": w, "x_max": -1, "y_min": h, "y_max": -1}
		var st: Dictionary = stats[root]
		st["area"] = int(st["area"]) + int(run[2]) - int(run[1]) + 1
		st["x_min"] = mini(int(st["x_min"]), int(run[1]))
		st["x_max"] = maxi(int(st["x_max"]), int(run[2]))
		st["y_min"] = mini(int(st["y_min"]), int(run[0]))
		st["y_max"] = maxi(int(st["y_max"]), int(run[0]))
	var best: Dictionary = {}
	for root in stats:
		var st: Dictionary = stats[root]
		if best.is_empty() or int(st["area"]) > int(best["area"]):
			best = st
	if best.is_empty() or int(best["area"]) < 3500:
		return {}
	var x_min := int(best["x_min"])
	var x_max := int(best["x_max"])
	var cut := x_min + (x_max - x_min) / 2
	return {
		"left": cut, "right": x_max, "top": int(best["y_min"]),
		"bottom": int(best["y_max"]), "area": int(best["area"]),
	}


## A canvas-space proposed rect → the 140 px = 1 m match space, relative to the actor origin.
## `y` is the top edge and is negative upward, exactly like `hitbox_pos` in `BaseFighter`.
func _canvas_rect(canvas: Dictionary, px: float, pivot: Vector2) -> Rect2:
	var left := float(canvas.get("left", 0))
	var right := float(canvas.get("right", 0))
	var top := float(canvas.get("top", 0))
	var bottom := float(canvas.get("bottom", 0))
	return Rect2(
		Vector2((left - pivot.x) * px * PX_PER_M, -(pivot.y - top) * px * PX_PER_M),
		Vector2((right - left + 1.0) * px * PX_PER_M, (bottom - top + 1.0) * px * PX_PER_M))


func _screen_match(camera: Camera3D, root_x: float, r: Rect2) -> Rect2:
	# Match space uses 2D y: negative is UP. World space is 3D: positive is up. The shipped
	# attack rect does the same flip (`-pos.y / PX_PER_M`); forgetting it drew the proposals
	# under the sand instead of over the fighter.
	# `r` is top-based in 2D (y −215, height 215), so its world rect starts at the BOTTOM
	# (−(top + height)) and grows upward; starting at −top would put the box in the sky.
	var world := Rect2(
		Vector2(root_x + r.position.x / PX_PER_M,
			-(r.position.y + r.size.y) / PX_PER_M), r.size / PX_PER_M)
	return _screen_rect(camera, world)


func _drawing_for_tick(tick: int) -> int:
	if stage == null:
		return -1
	var starts: PackedInt32Array = stage.get("_start_ticks")
	for i in range(1, starts.size() - 1):
		if tick < starts[i]:
			return i - 1
	return starts.size() - 2


func _current_attack_match() -> Rect2:
	var size: Vector2 = _box.get("hitbox_size", Vector2(108, 54))
	var pos: Vector2 = _box.get("hitbox_pos", Vector2(96, -125))
	return Rect2(pos - size * 0.5, size)


## Both proposals, tick by tick, from the texture the timeline actually displays on each
## active tick. In this art all four active ticks hold one contact drawing, so FOLLOW and
## FIXED are the same rect; the code still measures each tick so that cannot be assumed.
func attack_proposals() -> Dictionary:
	if stage == null or _box.is_empty():
		return {}
	var startup := int(_box.get("startup", 9))
	var active := int(_box.get("active", 4))
	var textures: Array = stage.get("_textures")
	var px_sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	var pivots: Array = stage.get("_pivots")
	var follow: Array = []
	for t in range(startup, startup + active):
		var index := _drawing_for_tick(t)
		if index < 0 or index >= textures.size() or index >= px_sizes.size() or index >= pivots.size():
			continue
		var palm := _palm_for(textures[index] as Texture2D)
		if palm.is_empty():
			continue
		follow.append({"tick": t, "rect": _canvas_rect(palm, px_sizes[index], pivots[index])})
	if follow.is_empty():
		return {}
	var fixed: Rect2 = follow[0]["rect"]
	var same := true
	for entry in follow:
		var r: Rect2 = entry["rect"]
		fixed = fixed.merge(r)
		if not r.position.is_equal_approx((follow[0]["rect"] as Rect2).position) \
				or not r.size.is_equal_approx((follow[0]["rect"] as Rect2).size):
			same = false
	var current := _current_attack_match()
	var hit := fixed.intersection(current)
	var overlap := 100.0 * maxf(0.0, hit.size.x) * maxf(0.0, hit.size.y) \
		/ maxf(fixed.size.x * fixed.size.y, 0.001)
	return {
		"ticks": follow.map(func(e): return int(e["tick"])),
		"follow": follow, "fixed": fixed, "current": current,
		"same": same, "overlap": overlap, "tip": fixed.end.x - current.end.x,
	}


# ---------------------------------------------------------------- rear heel lock
## Locked on the knee-lift drawing (the planted rear Clarks the lean settles over). The line is
## a world x, so stepping poses does not move it; toggling the layer off/on re-locks it to the
## pose on screen.
func _lock_rear_heel() -> void:
	if stage == null:
		return
	var cursor := int(stage.get("_cursor"))
	var metrics := {}
	if cursor <= 2:
		metrics = _ensure_metrics(cursor)
	else:
		metrics = _ensure_metrics(0)
	if metrics.is_empty() or (metrics.get("rear", {}) as Dictionary).is_empty():
		_notice = "rear heel not detected"
		return
	var px := float((stage.get("_pixel_sizes") as PackedFloat32Array)[cursor if cursor <= 2 else 0])
	var pivot: Vector2 = (stage.get("_pivots") as Array)[cursor if cursor <= 2 else 0]
	var col := float((metrics["rear"] as Dictionary)["x_min"])
	_rear_heel_lock_x = float(stage.get("root_x")) + (col - pivot.x) * px
	_rear_heel_lock_m = (col - pivot.x) * px
	_rear_heel_lock_name = String(POSE_NAMES[cursor if cursor <= 2 else 0])
	_notice = ""


func _current_metrics() -> Dictionary:
	if stage == null:
		return {}
	return _ensure_metrics(int(stage.get("_cursor")))


func rear_heel_lock_x() -> float:
	return _rear_heel_lock_x


# ---------------------------------------------------------------- paint
func paint(p: Control) -> void:
	if not on or stage == null:
		return
	if drill_mode:
		_paint_drill(p)
		return
	var camera: Camera3D = stage.get("camera")
	if camera == null or not camera.is_inside_tree():
		return
	var cursor := int(stage.get("_cursor"))
	var px_sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	var pivots: Array = stage.get("_pivots")
	if cursor < 0 or cursor >= px_sizes.size():
		return
	var px := px_sizes[cursor]
	var pivot: Vector2 = pivots[cursor]
	var metrics := _current_metrics()
	var root_x := float(stage.get("root_x"))
	var ppu := _screen_px_per_m(camera)
	if show_bounds:
		_paint_bounds(p, camera, root_x)
	if show_proposed:
		_paint_proposed(p, camera, metrics, px, pivot, root_x)
	if show_feet:
		_paint_feet(p, camera, metrics, px, pivot, root_x)
	if show_rear_heel:
		_paint_rear_heel(p, camera, metrics, px, pivot, root_x, ppu)
	if show_soles:
		_paint_soles(p, camera, metrics, px, pivot, root_x)
	if show_pose_hud:
		_paint_pose_hud(p, metrics, px, pivot, root_x, ppu)


func _screen_px_per_m(camera: Camera3D) -> float:
	var a := camera.unproject_position(Vector3(0.0, 0.0, 0.0))
	var b := camera.unproject_position(Vector3(1.0, 0.0, 0.0))
	return absf(b.x - a.x)


func _screen_world(camera: Camera3D, x: float, y: float) -> Vector2:
	return camera.unproject_position(Vector3(x, y, 0.0))


func _screen_rect(camera: Camera3D, world: Rect2) -> Rect2:
	var a := _screen_world(camera, world.position.x, world.position.y)
	var b := _screen_world(camera, world.end.x, world.end.y)
	return Rect2(a, b - a).abs()


## The three rectangles the match reads. The collision body and the hurtbox both stand on the
## actor's own feet; the BOX hitbox is only drawn while the authored active ticks are running.
func _paint_bounds(p: Control, camera: Camera3D, root_x: float) -> void:
	# The scene's Body shape is centred at y −80 with a 160 px height, so its bottom edge is the
	# actor's origin (world y 0). hurt_rect() is the same span: 0 … stand_size.y.
	# The scene's Body is CENTRED on `_body_pos`; placing its left edge at that x shifted the
	# 60 px pushbox 30 px to the right of the hurtbox. Centre it, exactly like hurt_rect().
	var body_world := Rect2(
		Vector2(root_x + (_body_pos.x - _body_size.x * 0.5) / PX_PER_M, 0.0),
		_body_size / PX_PER_M)
	var hurt_world := Rect2(Vector2(root_x - _stand_size.x * 0.5 / PX_PER_M, 0.0),
		Vector2(_stand_size.x / PX_PER_M, _stand_size.y / PX_PER_M))
	_draw_box(p, _screen_rect(camera, body_world), BODY_COLOUR,
		"COLLISION %.0f×%.0f px · body pushbox" % [_body_size.x, _body_size.y], Vector2(2, -4))
	# Same rect as the body today (stand_size = the scene's 60×160), so the hurt outline is
	# dashed at the exact authored rectangle instead of being hidden under the collision fill.
	_draw_hurt_box(p, _screen_rect(camera, hurt_world), HURT_COLOUR,
		"HURT %.0f×%.0f px · hurt_rect()" % [_stand_size.x, _stand_size.y])

	var tick := int(stage.get("tick"))
	var startup := int(_box.get("startup", 9))
	var active := int(_box.get("active", 4))
	var attack_on := tick >= startup and tick < startup + active
	if not _box.is_empty():
		var size: Vector2 = _box.get("hitbox_size", Vector2(108, 54))
		var pos: Vector2 = _box.get("hitbox_pos", Vector2(96, -125))
		var centre := Vector2(root_x + pos.x / PX_PER_M, -pos.y / PX_PER_M)
		var attack_world := Rect2(centre - size * 0.5 / PX_PER_M, size / PX_PER_M)
		var label := "ATTACK %.0f×%.0f px @ (%0.0f,%0.0f) · ACTIVE %d–%d" % [
			size.x, size.y, pos.x, pos.y, startup, startup + active - 1,
		]
		# Only on the authored active ticks: no faint preview when the window is closed. The
		# label sits to the RIGHT of the box, clear of the body-box labels at the same height.
		if attack_on:
			var r := _screen_rect(camera, attack_world)
			_draw_box(p, r, ATTACK_COLOUR, "", Vector2.ZERO)
			_label(p, Vector2(r.end.x + 6.0, r.position.y + 13.0), label, ATTACK_COLOUR, 10)


func _draw_box(p: Control, r: Rect2, colour: Color, label: String, label_off: Vector2) -> void:
	p.draw_rect(r, Color(colour.r, colour.g, colour.b, 0.10), true)
	p.draw_rect(r, colour, false, 2.0)
	if label != "":
		_label(p, r.position + label_off, label, colour, 11)


## A readable caption over the painted stage: a small dark plate behind the glyphs, so a label
## crossing the palm, the rack or the sand still reads at a glance.
func _label(p: Control, pos: Vector2, text: String, colour: Color, size: int) -> void:
	var measured := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, size)
	p.draw_rect(Rect2(pos + Vector2(-2, -size), measured + Vector2(4, size * 0.45)),
		Color(0.04, 0.035, 0.05, 0.74), true)
	p.draw_string(FONT, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1, size, colour)


func _draw_hurt_box(p: Control, r: Rect2, colour: Color, label: String) -> void:
	var fill := Color(colour.r, colour.g, colour.b, 0.06)
	p.draw_rect(r, fill, true)
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		p.draw_dashed_line(corners[i], corners[(i + 1) % 4], colour, 2.0, 6.0)
	_label(p, r.position + Vector2(2, 13), label, colour, 11)


## The two proposals. HURT is one box for the pose on screen, measured from that drawing's
## body runs (head/hat to feet, no arm/palm/cable). ATTACK is the palm's right half on the
## active ticks: FOLLOW for the tick being drawn and FIXED as the union of all four. Both are
## orange/blue/lavender and prefixed PROPOSED so they can never be mistaken for shipped data.
func _paint_proposed(p: Control, camera: Camera3D, metrics: Dictionary, px: float,
		pivot: Vector2, root_x: float) -> void:
	if metrics.is_empty():
		return
	var cursor := int(stage.get("_cursor")) if stage != null else 0
	var body: Dictionary = metrics.get("proposed_body", {})
	if not body.is_empty():
		var r := _screen_match(camera, root_x, _canvas_rect(body, px, pivot))
		p.draw_rect(r, Color(PROPOSED_HURT_COLOUR.r, PROPOSED_HURT_COLOUR.g,
			PROPOSED_HURT_COLOUR.b, 0.05), true)
		p.draw_rect(r, PROPOSED_HURT_COLOUR, false, 2.0)
		var mrect := match_rect(body, px, pivot)
		_label(p, r.position + Vector2(2, 13),
			"PROPOSED HURT d%d/8 · %d×%d @ (%d,%d)" % [
				mini(cursor, 7) + 1, int(round(mrect.size.x)), int(round(mrect.size.y)),
				int(round(mrect.position.x)), int(round(mrect.position.y))],
			PROPOSED_HURT_COLOUR, 10)
	var tick := _active_tick()
	var startup := int(_box.get("startup", 9))
	if tick < startup or tick >= startup + int(_box.get("active", 4)):
		return
	var props := attack_proposals()
	if props.is_empty():
		return
	var follow_rect: Rect2 = props["fixed"]
	for entry in props["follow"]:
		if int(entry["tick"]) == tick:
			follow_rect = entry["rect"]
			break
	var fs := _screen_match(camera, root_x, follow_rect)
	var xs := _screen_match(camera, root_x, props["fixed"] as Rect2)
	p.draw_rect(fs, Color(FOLLOW_COLOUR.r, FOLLOW_COLOUR.g, FOLLOW_COLOUR.b, 0.05), true)
	p.draw_rect(fs, FOLLOW_COLOUR, false, 3.0)
	_draw_dashed_rect(p, xs, FIXED_COLOUR, 2.0, 7.0)
	_label(p, fs.position + Vector2(2, 13),
		"PROPOSED FOLLOW · %d×%d @ (%d,%d) · %.1f%% overlap · tip %+.1f px" % [
			int(round(follow_rect.size.x)), int(round(follow_rect.size.y)),
			int(round(follow_rect.position.x)), int(round(follow_rect.position.y)),
			float(props["overlap"]), float(props["tip"])],
		FOLLOW_COLOUR, 10)
	var fixed_note := "PROPOSED FIXED · same rect (one palm held)" if bool(props["same"]) \
		else "PROPOSED FIXED · union of ticks %s" % str(props["ticks"])
	_label(p, Vector2(xs.position.x + 2, xs.end.y - 5), fixed_note, FIXED_COLOUR, 10)


func _draw_dashed_rect(p: Control, r: Rect2, colour: Color, width: float, dash: float) -> void:
	var corners := [r.position, Vector2(r.end.x, r.position.y), r.end, Vector2(r.position.x, r.end.y)]
	for i in 4:
		p.draw_dashed_line(corners[i], corners[(i + 1) % 4], colour, width, dash)


## A marker on each foot's measured sole centre, plus the line the contact shadow is actually
## anchored to (the shadow's own `anchor_x`, not a guessed sole).
func _paint_feet(p: Control, camera: Camera3D, metrics: Dictionary, px: float, pivot: Vector2,
		root_x: float) -> void:
	if metrics.is_empty():
		return
	var feet: Array = metrics.get("feet", [])
	var labels := ["REAR", "LEAD"]
	for i in feet.size():
		var f: Dictionary = feet[i]
		var point := _screen_world(camera, root_x + (float(f["centre"]) - pivot.x) * px,
			(pivot.y - float(f["low"])) * px)
		p.draw_circle(point, 4.0, FOOT_COLOUR)
		p.draw_line(point - Vector2(8, 0), point + Vector2(8, 0), FOOT_COLOUR, 1.0)
		p.draw_line(point - Vector2(0, 8), point + Vector2(0, 8), FOOT_COLOUR, 1.0)
		var caption: String = labels[i] if i < labels.size() else "FOOT %d" % i
		_label(p, point + Vector2(9, -7), caption, FOOT_COLOUR, 10)
	var state: Dictionary = stage.call("shadow_state")
	var anchor_x := float(state.get("anchor_x", 0.0))
	var ground := _screen_world(camera, root_x + anchor_x, 0.0)
	var top := _screen_world(camera, root_x + anchor_x, 0.30)
	p.draw_line(ground, top, SHADOW_COLOUR, 2.0)
	p.draw_line(ground - Vector2(10, 0), ground + Vector2(10, 0), SHADOW_COLOUR, 2.0)
	_label(p, ground + Vector2(12, -28),
		"SHADOW ANCHOR %+0.3f m · tick %s" % [anchor_x, str(state.get("tick", 0))],
		SHADOW_COLOUR, 10)


## The rear-heel line. It is a world x locked when the overlay came on (or when layer 3 was
## re-enabled), so stepping poses shows the drift instead of dragging the line along with it.
func _paint_rear_heel(p: Control, camera: Camera3D, metrics: Dictionary, px: float,
		pivot: Vector2, root_x: float, ppu: float) -> void:
	var ground := _screen_world(camera, _rear_heel_lock_x, 0.0)
	var crown := _screen_world(camera, _rear_heel_lock_x, 1.85)
	p.draw_dashed_line(ground, crown, HEEL_COLOUR, 1.5, 7.0)
	p.draw_line(ground - Vector2(9, 0), ground + Vector2(9, 0), HEEL_COLOUR, 2.0)
	_label(p, crown + Vector2(6, -4),
		"REAR HEEL LOCK · %s · drift %+0.0f px @ %.0f px/m" % [_rear_heel_lock_name,
			_rear_heel_drift_px(metrics, px, pivot, root_x, ppu), ppu],
		HEEL_COLOUR, 10)


## The current drawing's rear heel against the locked line, in screen px. This is the lean /
## drift the line exists to measure, not the actor's own walk offset.
func _rear_heel_drift_m(metrics: Dictionary, px: float, pivot: Vector2, root_x: float) -> float:
	if metrics.is_empty() or (metrics.get("rear", {}) as Dictionary).is_empty():
		return 0.0
	var col := float((metrics["rear"] as Dictionary)["x_min"])
	return root_x + (col - pivot.x) * px - _rear_heel_lock_x


func _rear_heel_drift_px(metrics: Dictionary, px: float, pivot: Vector2, root_x: float,
		ppu: float) -> float:
	if metrics.is_empty() or (metrics.get("rear", {}) as Dictionary).is_empty():
		return 0.0
	var col := float((metrics["rear"] as Dictionary)["x_min"])
	var current := root_x + (col - pivot.x) * px
	return (current - _rear_heel_lock_x) * ppu


## The lowest opaque row of each foot, drawn where it actually is, with a connector down to
## the sand. The gap is in screen px, so what the eye sees is what the label says.
func _paint_soles(p: Control, camera: Camera3D, metrics: Dictionary, px: float, pivot: Vector2,
		root_x: float) -> void:
	if metrics.is_empty():
		return
	var feet: Array = metrics.get("feet", [])
	for i in feet.size():
		var f: Dictionary = feet[i]
		var a := _screen_world(camera, root_x + (float(f["x_min"]) - pivot.x) * px,
			(pivot.y - float(f["low"])) * px)
		var b := _screen_world(camera, root_x + (float(f["x_max"]) - pivot.x) * px,
			(pivot.y - float(f["low"])) * px)
		p.draw_line(a, b, SOLE_COLOUR, 1.5)
		var mid := (a + b) * 0.5
		var ground := _screen_world(camera, root_x + (float(f["centre"]) - pivot.x) * px, 0.0)
		p.draw_dashed_line(mid, ground, Color(SOLE_COLOUR.r, SOLE_COLOUR.g, SOLE_COLOUR.b, 0.7),
			1.0, 4.0)
		var gap := maxf(0.0, ground.y - mid.y)
		_label(p, mid + Vector2(2, 14),
			"SOLE row %d · gap %0.1f px" % [int(f["low"]), gap],
			SOLE_COLOUR, 10)


## Tick, pose, chain and the two upper-body offsets from the CURRENT pose's rear heel. The
## values are source-drawing px (the same unit `box_pose_measure.json` reports), and the world
## offset of the lock is shown next to them so the two units cannot be confused.
func _paint_pose_hud(p: Control, metrics: Dictionary, px: float, pivot: Vector2, root_x: float,
		ppu: float) -> void:
	var cursor := int(stage.get("_cursor"))
	var tick := int(stage.get("tick"))
	var chain := String(stage.call("box_variant_label"))
	var active := tick >= int(_box.get("startup", 9)) \
		and tick < int(_box.get("startup", 9)) + int(_box.get("active", 4))
	var lines: Array = []
	lines.append("POSE %s · drawing %d/7 · %s" % [
		POSE_NAMES[clampi(cursor, 0, POSE_NAMES.size() - 1)], mini(cursor, 7) + 1,
		POSE_PHASES[clampi(cursor, 0, POSE_PHASES.size() - 1)],
	])
	lines.append("ART %s" % String(stage.call("art_chain_label")))
	lines.append("MATCH %s" % String(stage.call("match_chain_label")))
	lines.append("TIMING %s · tick %d %s" % [chain, tick, "· ACTIVE" if active else "· inactive"])
	if not metrics.is_empty():
		var heel := float(metrics.get("rear_heel_col", 0.0))
		var hat := float(metrics.get("hat_x", heel)) - heel
		var shoulder := float(metrics.get("shoulder_x", heel)) - heel
		lines.append("FROM REAR HEEL · hat %+0.1f px · shoulder %+0.1f px" % [hat, shoulder])
		var rear: Dictionary = metrics.get("rear", {})
		var lead: Dictionary = metrics.get("lead", {})
		lines.append("SOLES · rear row %d · lead row %d · draw px %0.5f" % [
			int(rear.get("low", 0)), int(lead.get("low", 0)), px])
		lines.append("REAR HEEL LOCK · drift %+0.3f m = %+0.0f px @ %.0f px/m" % [
			_rear_heel_drift_m(metrics, px, pivot, root_x),
			_rear_heel_drift_px(metrics, px, pivot, root_x, ppu), ppu])
		var body: Dictionary = metrics.get("proposed_body", {})
		if not body.is_empty():
			var br := _canvas_rect(body, px, pivot)
			lines.append("PROP HURT d%d/8 · %d×%d @ (%d,%d)" % [
				mini(cursor, 7) + 1, int(round(br.size.x)), int(round(br.size.y)),
				int(round(br.position.x)), int(round(br.position.y))])
		var props := attack_proposals()
		if not props.is_empty():
			var fr: Rect2 = props["fixed"]
			for entry in props["follow"]:
				if int(entry["tick"]) == tick:
					fr = entry["rect"]
					break
			lines.append("PROP FOLLOW t%d · %d×%d @ (%d,%d) · %.1f%% ov · tip %+.1f" % [
				tick, int(round(fr.size.x)), int(round(fr.size.y)),
				int(round(fr.position.x)), int(round(fr.position.y)),
				float(props["overlap"]), float(props["tip"])])
			lines.append("PROP FIXED · %s" % ("same rect (one palm held)"
				if bool(props["same"]) else "union of t%s" % str(props["ticks"])))
	else:
		lines.append("POSE LANDMARKS · not measured yet")
	if _notice != "":
		lines.append("NOTE · " + _notice)
	var width := 470.0
	var line_h := 15.0
	var height := 12.0 + line_h * float(lines.size())
	var at := Vector2(p.size.x - width - 10.0, 10.0)
	p.draw_rect(Rect2(at, Vector2(width, height)), PANEL, true)
	p.draw_rect(Rect2(at, Vector2(width, height)), Color(1, 0.86, 0.32, 0.65), false, 1.0)
	for i in lines.size():
		p.draw_string(FONT, at + Vector2(8, 14 + i * line_h), String(lines[i]),
			HORIZONTAL_ALIGNMENT_LEFT, -1, 11, INK if i < 2 else MUTED)


# ---------------------------------------------------------------- checks
## Everything the headless suite reads without a GPU: live box data, the two foot blobs, the
## rear-heel lock, the layers and the token table.
func probe() -> Dictionary:
	var m := _current_metrics()
	var tick := int(stage.get("tick")) if stage != null else 0
	var startup := int(_box.get("startup", 9))
	var active := int(_box.get("active", 4))
	var px := 0.0
	var pivot := Vector2.ZERO
	if stage != null:
		var cursor := int(stage.get("_cursor"))
		var sizes: PackedFloat32Array = stage.get("_pixel_sizes")
		var pivots: Array = stage.get("_pivots")
		if cursor >= 0 and cursor < sizes.size() and cursor < pivots.size():
			px = sizes[cursor]
			pivot = pivots[cursor]
	return {
		"attack_active": tick >= startup and tick < startup + active,
		"on": on,
		"layers": layer_state(),
		"data_ready": _data_ready,
		"body_size": _body_size,
		"body_pos": _body_pos,
		"stand_size": _stand_size,
		"crouch_size": _crouch_size,
		"box": _box.duplicate(true),
		"rear_heel_lock_x": _rear_heel_lock_x,
		"metrics": m,
		"proposed_body_rect": _canvas_rect(m.get("proposed_body", {}), px, pivot)
			if not (m.get("proposed_body", {}) as Dictionary).is_empty() else Rect2(),
		"proposals": attack_proposals(),
		"drift_m": _rear_heel_drift_m(m, px, pivot, float(stage.get("root_x")) if stage != null else 0.0),
		"body_rect": Rect2(Vector2(_body_pos.x - _body_size.x * 0.5, 0.0), _body_size),
		"hurt_rect": Rect2(Vector2(-_stand_size.x * 0.5, 0.0), _stand_size),
		"art_chain": String(stage.call("art_chain_label")) if stage != null else "",
		"match_chain": String(stage.call("match_chain_label")) if stage != null else "",
		"cache_size": _cache.size(),
		"painter": _painter != null,
	}


static func overlay_query(search_query: String) -> bool:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return false
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "overlay":
			continue
		return parts[1].uri_decode() == "1"
	return false

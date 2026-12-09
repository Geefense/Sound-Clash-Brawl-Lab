class_name MatchQaCapture
extends CanvasLayer
## PART XXXVI B (2026-12-09) — `&qa_capture=open`: the first 10 seconds of a normal round,
## recorded and summarised. The owner reported that the opening idles look soft and choppy on
## the Chromebook, and asked which of three things a visible step follows: an animation update,
## a change in the drawn body's position, or a slow rendered frame.
##
## INERT BY DEFAULT. The node does not exist unless the URL says exactly `qa_capture=open`
## (`make()` returns null for every other value, including `1`, `true`, a near miss and no
## parameter), so a shipped match allocates nothing, records nothing and draws nothing. It
## reads fighter presentation state only: no combat value, hitbox, timer, input, camera or
## round value is written by this file. Normal speed and manual controls stay in force; this
## is a read-only recorder plus one text block after the window closes.
##
## What one row holds (per rendered frame):
##   t_ms       milliseconds since the round's clock started
##   frame_ms   that frame's wall time, i.e. the same number `&perf=1` shows
##   ticks      physics ticks since the start (60 per second on a healthy machine)
##   p*_anim    index into `anim_names`: the animation the fighter's sprite is playing
##   p*_frame   the sprite's current frame inside that animation
##   p*_frames  how many frames that animation has (1 = a single still drawing)
##   p*_state   the fighter's FSM state id
##   p*_bob     the idle groove lift the 2D sprite node carries this frame, in px (`sprite.position.y`,
##              negative = lifted). This is `BaseFighter._apply_visual_polish()`'s eighth-note pop.
##   p*_squash  `sprite.scale.y / _anim_base_scale.y` — the squash half of the same groove (1.0 = none)
##   p*_drawn_y the quad the billboard actually draws, centre y, in screen px
##   p*_sx / p*_sy / p*_h  that quad's centre on screen and its drawn height, in screen px
##
## The trace is exposed at `window.SC_CAPTURE` in the Web build: `summary` holds the numbers the
## on-screen block shows, `cols` holds one array per column name, `anim_names` decodes the
## animation ids. It is published once, when the window closes, so the recording itself never
## calls into JavaScript while the match runs.

## The exact flag and value. Only this pair opens the recorder.
const FLAG := "qa_capture"
const VALUE := "open"
## The recording window the owner asked for.
const SECONDS := 10.0
## 10 s of frames with headroom for a slow start; 1 200 rows is 120 fps for the whole window.
const MAX_FRAMES := 1200
## Where the summary block sits, matching `PerfOverlay`'s own top-left readout column.
const LABEL_AT := Vector2(14.0, 84.0)

const COLUMNS := [
	"t_ms", "frame_ms", "ticks",
	"p1_anim", "p1_frame", "p1_frames", "p1_state", "p1_bob", "p1_squash",
	"p1_drawn_y", "p1_sx", "p1_sy", "p1_h",
	"p2_anim", "p2_frame", "p2_frames", "p2_state", "p2_bob", "p2_squash",
	"p2_drawn_y", "p2_sx", "p2_sy", "p2_h",
]

var arena: Node = null
var label: Label = null
## The trace columns, one plain Array per name in `COLUMNS`. Plain Arrays are reference types,
## so a sample writes in place and nothing is allocated after `_ready`.
var _cols: Dictionary = {}
var _anim_names: Array[String] = []
var _n := 0
var _elapsed := 0.0
var _tick0 := 0
var _running := false
var _done := false
var _ended_early := false
var _p1: BaseFighter = null
var _p2: BaseFighter = null
var _rounds: Node = null
## The drawn quad per fighter, so a sample never searches the yard again.
var _quad_cache: Dictionary = {}
var _published := false


## The one place the URL is read. A missing key, `1`, `true`, `Open` or a near miss is off.
static func wants(search_query: String) -> bool:
	return query_value(search_query, FLAG) == VALUE


## `?qa_capture=open` → a ready-to-add recorder; anything else → null. `TestArena` adds the
## returned node, and only that branch ever exists in the tree.
static func make(search_query: String, arena_node: Node, rounds_node: Node) -> Node:
	if not wants(search_query):
		return null
	var cap := MatchQaCapture.new()
	cap.name = "QaCapture"
	cap.arena = arena_node
	cap._rounds = rounds_node
	return cap


## The same `&key=value` parse the rest of the boot flags use (TestArena.query_value /
## Arena3D.query_value), copied so this file has no dependency on a script with no class name.
static func query_value(search_query: String, name: String) -> String:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return ""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() == 2 and parts[0].uri_decode() == name:
			return parts[1].uri_decode()
	return ""


func _ready() -> void:
	layer = 9
	if arena != null:
		_p1 = arena.get("p1") as BaseFighter
		_p2 = arena.get("p2") as BaseFighter
	if _rounds == null and arena != null:
		_rounds = arena.get("rounds") as Node
	for col in COLUMNS:
		var rows: Array = []
		rows.resize(MAX_FRAMES)
		_cols[col] = rows
	label = Label.new()
	label.position = LABEL_AT
	label.add_theme_font_size_override("font_size", 11)
	label.add_theme_color_override("font_color", Color(0.72, 1.0, 0.78))
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.9))
	label.add_theme_constant_override("outline_size", 4)
	label.visible = false
	add_child(label)


## The window opens on the first frame the round clock is actually draining: the same moment
## the HUD's 60 starts, so the announce, the LOADING overlay and the title screen are never
## part of the trace. A round that ends inside the window closes it early and says so.
func _process(delta: float) -> void:
	if _done or _p1 == null:
		return
	if not _running:
		if _rounds == null or not bool(_rounds.call("clock_running")):
			return
		_running = true
		_tick0 = Engine.get_physics_frames()
		_elapsed = 0.0
	_elapsed += delta
	_sample(delta)
	var round_live := _rounds != null and bool(_rounds.call("clock_running"))
	if _n >= MAX_FRAMES or _elapsed >= SECONDS:
		_finish(false)
	elif not round_live:
		_ended_early = true
		_finish(true)


func _sample(delta: float) -> void:
	var at := _n
	_put("t_ms", at, _elapsed * 1000.0)
	_put("frame_ms", at, delta * 1000.0)
	_put("ticks", at, float(Engine.get_physics_frames() - _tick0))
	_sample_fighter(_p1, at, "p1")
	_sample_fighter(_p2, at, "p2")
	_n += 1


func _sample_fighter(f: BaseFighter, at: int, prefix: String) -> void:
	if f == null:
		return
	var anim := &""
	var frame := 0
	var frames := 0
	if f.sprite != null:
		anim = f.sprite.animation
		frame = f.sprite.frame
		if f.sprite.sprite_frames != null:
			frames = f.sprite.sprite_frames.get_frame_count(anim)
		var base: Vector2 = f.get("_anim_base_scale") as Vector2
		var squash := 1.0 if base == null or base.y <= 0.0 else f.sprite.scale.y / base.y
		_put(prefix + "_squash", at, squash)
		_put(prefix + "_bob", at, f.sprite.position.y)
	_put(prefix + "_anim", at, float(_anim_index(anim)))
	_put(prefix + "_frame", at, float(frame))
	_put(prefix + "_frames", at, float(frames))
	_put(prefix + "_state", at, float(f.state))
	# What is actually drawn. In `&fighter=2d` the billboard holds one quad; a 3D body has
	# none, and its three screen columns stay at -1 so a report can never read a 0 as "on the
	# left edge of the screen".
	var drawn := _drawn_quad(f)
	if drawn == null:
		_put(prefix + "_drawn_y", at, -1.0)
		_put(prefix + "_sx", at, -1.0)
		_put(prefix + "_sy", at, -1.0)
		_put(prefix + "_h", at, -1.0)
		return
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		_put(prefix + "_drawn_y", at, snappedf(drawn.global_position.y, 0.0001))
		_put(prefix + "_sx", at, -1.0)
		_put(prefix + "_sy", at, -1.0)
		_put(prefix + "_h", at, -1.0)
		return
	var centre := drawn.global_position
	var half := Vector3(0.0, drawn.scale.y * 0.5, 0.0)
	var top := cam.unproject_position(centre + half)
	var bottom := cam.unproject_position(centre - half)
	var screen := cam.unproject_position(centre)
	_put(prefix + "_drawn_y", at, snappedf(centre.y, 0.0001))
	_put(prefix + "_sx", at, snappedf(screen.x, 0.01))
	_put(prefix + "_sy", at, snappedf(screen.y, 0.01))
	_put(prefix + "_h", at, snappedf(absf(top.y - bottom.y), 0.01))


## The quad this fighter is drawn through, or null for a skinned 3D body. `Arena3D` keeps the
## art node itself (`models["p1"]`, `model_for()`) rather than a child of the fighter, so the
## lookup goes through it. Cached: the node only changes when a round rebuilds the yard.
func _drawn_quad(f: BaseFighter) -> Node3D:
	var cached := _quad_cache.get(f) as Node3D
	if cached != null and is_instance_valid(cached):
		return cached
	var yard: Node = arena.get("arena3d") if arena != null else null
	if yard == null:
		return null
	var model := yard.call("model_for", f) as Node3D
	if model == null:
		return null
	var quad := model.get("quad") as Node3D
	if quad != null:
		_quad_cache[f] = quad
	return quad


func _put(col: String, at: int, value: float) -> void:
	var rows: Array = _cols[col]
	rows[at] = value


func _anim_index(anim: StringName) -> int:
	var name := String(anim)
	var found := _anim_names.find(name)
	if found >= 0:
		return found
	_anim_names.append(name)
	return _anim_names.size() - 1


func is_complete() -> bool:
	return _done


func frames_recorded() -> int:
	return _n


## The numbers the on-screen block shows and `window.SC_CAPTURE.summary` carries.
func summary() -> Dictionary:
	var ms := _slice("frame_ms", _n)
	var duration := _elapsed
	var out := {
		"seconds": snappedf(duration, 0.01),
		"frames": _n,
		"fps": snappedf(float(_n) / duration, 0.1) if duration > 0.0 else 0.0,
		"ended_early": _ended_early,
		"p50_ms": 0.0, "p95_ms": 0.0, "p99_ms": 0.0, "max_ms": 0.0, "mean_ms": 0.0,
		"over_20": 0, "over_33": 0, "over_50": 0,
		"p1_anim_steps": 0, "p1_draw_steps": 0, "p1_pos_steps": 0,
		"p1_bob_range_px": 0.0, "p1_frames_per_anim": 0,
		"slow_with_change": 0, "slow_without_change": 0,
		"worst_at_ms": 0.0, "worst_p1_anim": "", "worst_p1_frame": 0,
		"source": "no data",
	}
	if ms.is_empty():
		return out
	var sorted := ms.duplicate()
	sorted.sort()
	var mean := 0.0
	var over20 := 0
	var over33 := 0
	var over50 := 0
	var worst := 0.0
	var worst_at := -1
	for i in _n:
		var v := float(ms[i])
		mean += v
		if v > 20.0:
			over20 += 1
		if v > 33.0:
			over33 += 1
		if v > 50.0:
			over50 += 1
		if v > worst:
			worst = v
			worst_at = i
	out["mean_ms"] = snappedf(mean / float(_n), 0.01)
	out["p50_ms"] = snappedf(_percentile(sorted, 50.0), 0.01)
	out["p95_ms"] = snappedf(_percentile(sorted, 95.0), 0.01)
	out["p99_ms"] = snappedf(_percentile(sorted, 99.0), 0.01)
	out["max_ms"] = snappedf(worst, 0.01)
	out["over_20"] = over20
	out["over_33"] = over33
	out["over_50"] = over50
	# What moved, and whether a slow frame arrived with that movement or without it.
	var anim_steps := 0
	var draw_steps := 0
	var pos_steps := 0
	var slow_with := 0
	var slow_without := 0
	var bob_lo := INF
	var bob_hi := -INF
	for i in _n:
		var changed := false
		if i > 0:
			if int(_cols["p1_anim"][i]) != int(_cols["p1_anim"][i - 1]) \
					or int(_cols["p1_frame"][i]) != int(_cols["p1_frame"][i - 1]):
				anim_steps += 1
				changed = true
			if absf(float(_cols["p1_sy"][i]) - float(_cols["p1_sy"][i - 1])) > 0.05 \
					or absf(float(_cols["p1_h"][i]) - float(_cols["p1_h"][i - 1])) > 0.05:
				draw_steps += 1
				changed = true
			if absf(float(_cols["p1_sx"][i]) - float(_cols["p1_sx"][i - 1])) > 0.25:
				pos_steps += 1
		var bob := float(_cols["p1_bob"][i])
		bob_lo = minf(bob_lo, bob)
		bob_hi = maxf(bob_hi, bob)
		if float(ms[i]) > 33.0:
			if changed:
				slow_with += 1
			else:
				slow_without += 1
	out["p1_anim_steps"] = anim_steps
	out["p1_draw_steps"] = draw_steps
	out["p1_pos_steps"] = pos_steps
	out["p1_bob_range_px"] = snappedf(maxf(0.0, bob_hi - bob_lo), 0.01)
	out["p1_frames_per_anim"] = int(_cols["p1_frames"][0]) if _n > 0 else 0
	out["slow_with_change"] = slow_with
	out["slow_without_change"] = slow_without
	if worst_at >= 0:
		out["worst_at_ms"] = snappedf(float(_cols["t_ms"][worst_at]), 0.1)
		var names := _anim_names
		var idx := int(_cols["p1_anim"][worst_at])
		out["worst_p1_anim"] = names[idx] if idx >= 0 and idx < names.size() else ""
		out["worst_p1_frame"] = int(_cols["p1_frame"][worst_at])
	out["source"] = _source_line(anim_steps, draw_steps, pos_steps, over33, slow_with, slow_without)
	return out


## The verdict the owner asked for: does a visible step follow the animation, the position, or
## the renderer? Written as words so a screenshot of the block answers the question.
func _source_line(anim_steps: int, draw_steps: int, pos_steps: int, over33: int,
		slow_with: int, slow_without: int) -> String:
	var moves: Array[String] = []
	if anim_steps > 0:
		moves.append("animation")
	if draw_steps > 0:
		moves.append("drawing")
	if pos_steps > 0:
		moves.append("position")
	if moves.is_empty() and over33 == 0:
		return "still image, steady frames: motion comes from the pose only"
	if moves.is_empty():
		return "still image, no drawing change: steps are rendered frames only"
	if over33 == 0:
		return "steps follow " + " + ".join(moves) + ", frames are steady"
	if slow_without > slow_with:
		return "mostly rendered frames (" + str(over33) + " over 33 ms, " + str(moves.size()) \
			+ " kind(s) of change)"
	return "steps follow " + " + ".join(moves) + " and slow frames"


func _percentile(sorted: Array, pct: float) -> float:
	if sorted.is_empty():
		return 0.0
	var idx := clampi(int(round((pct / 100.0) * float(sorted.size() - 1))), 0, sorted.size() - 1)
	return float(sorted[idx])


func _slice(col: String, count: int) -> Array:
	var out: Array = []
	var rows: Array = _cols[col]
	for i in count:
		out.append(rows[i])
	return out


func summary_lines() -> Array[String]:
	var s := summary()
	var lines: Array[String] = []
	lines.append("CAPTURE  %.1f s  %d frames  %.1f fps%s" % [
		float(s["seconds"]), int(s["frames"]), float(s["fps"]),
		"  (round ended early)" if bool(s["ended_early"]) else ""])
	lines.append("frames  p50 %.1f  p95 %.1f  p99 %.1f  max %.1f ms" % [
		float(s["p50_ms"]), float(s["p95_ms"]), float(s["p99_ms"]), float(s["max_ms"])])
	lines.append("over 20 ms %d   over 33 ms %d   over 50 ms %d" % [
		int(s["over_20"]), int(s["over_33"]), int(s["over_50"])])
	lines.append("p1 idle: %d frame changes · %d drawing changes · bob range %.2f px" % [
		int(s["p1_anim_steps"]), int(s["p1_draw_steps"]), float(s["p1_bob_range_px"])])
	lines.append("step source: " + String(s["source"]))
	return lines


func _finish(early: bool) -> void:
	if _done:
		return
	_done = true
	_ended_early = early
	var lines := summary_lines()
	label.text = "\n".join(lines)
	label.visible = true
	_publish()


## The Web-only mirror of the trace. Published once, when the window closes: one small object
## for the summary, then one array per column, so no single evaluation carries the whole trace
## and nothing is re-stringified while the match runs. `OS.has_feature("web")` keeps every
## desktop and headless run out of it entirely.
func _publish() -> void:
	if _published or not OS.has_feature("web"):
		return
	_published = true
	JavaScriptBridge.eval("window.SC_CAPTURE={cols:{},anim_names:%s,summary:%s};" % [
		JSON.stringify(_anim_names), JSON.stringify(summary())], true)
	for col in COLUMNS:
		JavaScriptBridge.eval("window.SC_CAPTURE.cols.%s=%s;" % [
			col, JSON.stringify(_slice(col, _n))], true)

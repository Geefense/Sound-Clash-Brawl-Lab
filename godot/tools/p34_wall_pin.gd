extends SceneTree
## PART XXXIV A2 (2026-12-08) — the "stuck-looking movement", measured tick by tick.
##
## DIAGNOSTIC ONLY. Nothing in this file (or in the `&p34trace=1` hook it pairs with) changes a
## shipped value: not the walk speed, BODY_GAP, the wall limits, the jump arc, the pass height,
## the camera clamp or a move. It adds one probe and one inert-by-default trace.
##
## The symptom the owner reported: holding forward looks like the fighter is stuck while the
## stage slides. PART XXXIII measured three different situations that produce that look:
##   1. in pushbox contact mid-stage, both bodies move in the world and the camera follows
##      their midpoint, so there is no RELATIVE motion on screen to read;
##   2. at the wall, with L!ckshot already on the 1210 limit, Feedback is pinned at 1146 and
##      `dx1` is 0 for a run of ticks while the camera still creeps toward its clamp;
##   3. against a retreating defender, both bodies travel at the same speed and the gap never
##      closes.
## This probe reproduces each one from controlled inputs and records, per physics tick, the
## numbers that decide it — for both bodies and the camera:
##
##   x1/x2      world X (arena px)              sx1/sx2   screen X through the LIVE Camera3D
##   cam        camera world X (m)              cam_z     camera dollied distance (m)
##   fx         a FIXED stage point (stage-centre column, 640 px) on the fighting plane, in
##              screen px — so "the stage moved this much" is arithmetic, not an impression
##   framed     the camera's own clamped target (`_framed_x`, m) and the clamp it is held to
##   gap/overlap  pushbox centre distance, and max(0, BODY_GAP - gap)
##   push1/push2  the separation correction the arena ACTUALLY applied to each body this tick
##              (sum of `landing_debug` rows for the tick: split branch and landing resolve)
##   dx1/dsx1/dcam  world, screen and camera displacement this tick
##   rel_sx     screen displacement of the pair relative to each other (|dsx1 - dsx2|) — the
##              cue a player reads as "I am getting somewhere"
##
## Run (headless, from inside the godot project):
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p34_wall_pin.gd
##   ... --script res://tools/p34_wall_pin.gd -- --case=pin_right
##   ... --script res://tools/p34_wall_pin.gd -- --jump-fwd=282 --jump-pass=0.1
##
## `--jump-fwd=` / `--jump-pass=` are test-only, exactly like `&jumpfwd=` / `&jumppass=`: with no
## argument the shipped 220 px/s and 0.30 m are used and the log says so. They are applied by
## this probe directly on both fighters, so it runs against 062d3d0 without Agent 1's branch.
##
## Writes `res://qa/p34-move/wall_pin.json` and `res://qa/p34-move/wall_pin_rows.csv`.

const QAMatch := preload("res://tools/qa_match.gd")
const OUT_DIR := "res://qa/p34-move"
const JSON_PATH := "res://qa/p34-move/wall_pin.json"
const CSV_PATH := "res://qa/p34-move/wall_pin_rows.csv"
const PX_PER_M := 140.0
const CENTER_PX := 640.0
const FLOOR_Y := 600.0
const BODY_GAP := 64.0
const STAGE_LEFT := 70.0
const STAGE_RIGHT := 1210.0
const MAX_TICKS := 240
## A "still" tick is one where forward is held and the body did not move at all in world X.
const STILL_EPS := 0.005

## `x1`/`x2` are arena px; `move1`/`move2` are the held direction each body is given every tick.
const CASES := [
	# 1. The wall pin: L!ckshot already on the right limit, Feedback walks into him.
	{"name": "pin_right", "x1": 1050.0, "x2": STAGE_RIGHT, "move1": 1.0, "move2": 0.0, "ticks": 150},
	{"name": "pin_left", "x1": 230.0, "x2": STAGE_LEFT, "move1": -1.0, "move2": 0.0, "ticks": 150},
	# 2. The same push with no wall in reach: mid-stage, defender parked.
	{"name": "push_parked_mid", "x1": 470.0, "x2": 700.0, "move1": 1.0, "move2": 0.0, "ticks": 150},
	{"name": "push_parked_mid_left", "x1": 810.0, "x2": 580.0, "move1": -1.0, "move2": 0.0, "ticks": 150},
	# 3. One body against the wall, the other well out of reach: the wall clamp alone.
	{"name": "solo_wall_right", "x1": 900.0, "x2": 400.0, "move1": 1.0, "move2": 0.0, "ticks": 150},
	{"name": "solo_wall_left", "x1": 380.0, "x2": 880.0, "move1": -1.0, "move2": 0.0, "ticks": 150},
	# 4. The open-stage control: forward walk with nobody in the way.
	{"name": "open_walk", "x1": 380.0, "x2": 1150.0, "move1": 1.0, "move2": 0.0, "ticks": 70},
	# 5. A jump that comes down in the wall corner: the capped landing resolve, at the limit.
	{"name": "jump_corner_right", "x1": 1050.0, "x2": STAGE_RIGHT, "move1": 1.0, "move2": 0.0,
		"ticks": 140, "jump_at_contact": true},
	{"name": "jump_corner_left", "x1": 230.0, "x2": STAGE_LEFT, "move1": -1.0, "move2": 0.0,
		"ticks": 140, "jump_at_contact": true},
]

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cam3d: Camera3D = null
var cam2d: Camera2D = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var report := {"build": "PART XXXIV wall-pin probe", "cases": [], "notes": []}
var only_case := ""
var jump_fwd_arg := 0.0
var jump_pass_arg := -1.0
var max_ticks_arg := 0
var trace_arg := false
## Rows are appended by the arena's deferred separation and appear exactly one `await
## physics_frame` later (measured: the row whose `frame` is 48 is present on the tick the
## probe prints as frame 49), so a plain cursor is the exact per-tick drain.
var _debug_cursor := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var text := String(arg)
		if text.begins_with("--case="):
			only_case = text.substr(7)
		elif text.begins_with("--jump-fwd="):
			jump_fwd_arg = float(text.substr(11))
		elif text.begins_with("--jump-pass="):
			jump_pass_arg = float(text.substr(12))
		elif text.begins_with("--ticks="):
			max_ticks_arg = int(text.substr(8))
		elif text == "--trace":
			trace_arg = true
	_run()


func _run() -> void:
	arena = await QAMatch.boot(self, &"feedback", &"lickshot", 0, false)
	if arena == null:
		print("FAIL: no arena")
		quit(1)
		return
	p1 = arena.p1
	p2 = arena.p2
	arena.fighter_2d = true
	var arena3d: Node = arena.get("arena3d")
	if arena3d != null:
		cam3d = arena3d.get("camera") as Camera3D
	cam2d = arena.get("camera") as Camera2D
	# No air swing, no sparring AI, no scripted QA sequence: this is a controlled push test.
	var swing = arena.get("air_swing")
	if swing != null and swing is Node:
		(swing as Node).set_physics_process(false)
		(swing as Node).set_process(false)
	if arena.sparring != null:
		arena.sparring.set_process(false)
		arena.sparring.set_physics_process(false)
		if arena.sparring.has_method("set_mode"):
			arena.sparring.set_mode(0)
	# The separation rows are what name the branch that moved a body. Off by default in the
	# shipped build, switched on here (a read-only recorder that stores at most 20000 rows).
	arena.set("landing_debug_on", true)
	arena.set("landing_debug", [])
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	p2.command = cmd2

	_apply_overrides()
	# `--trace` runs the `&p34trace=1` read-out through its own setter, so the console lines a
	# browser run will produce are proven headlessly (the web build is the only one that reads a
	# query string). Nothing else about the run changes.
	if trace_arg and arena.has_method("qa_set_p34_trace"):
		arena.call("qa_set_p34_trace", true)

	report["info"] = {
		"start_sha": _git_head(),
		"fighter_2d": bool(arena.fighter_2d),
		"jump_forward_speed": p1.jump_forward_speed,
		"jump_pass_height": p1.jump_pass_height,
		"jump_apex_height": p1.jump_apex_height,
		"jump_air_ticks": p1.jump_air_ticks,
		"walk_speed": p1.walk_speed,
		"p2_walk_speed": p2.walk_speed,
		"body_gap": BODY_GAP,
		"stage_limits": [STAGE_LEFT, STAGE_RIGHT],
		"camera_clamp_m": _camera_clamp(),
		"p34_trace": trace_arg,
		"overrides": {
			"jump_fwd": jump_fwd_arg if jump_fwd_arg > 0.0 else 0.0,
			"jump_pass": jump_pass_arg if jump_pass_arg >= 0.0 else -1.0,
			"note": "0 / -1 means the shipped value was used",
		},
	}
	print("\n=== P34 WALL-PIN PROBE ===")
	print("walk %.0f px/s  jump fwd %.0f px/s  pass %.2f m  apex %.2f m / %d ticks  gap %.0f px" % [
		p1.walk_speed, p1.jump_forward_speed, p1.jump_pass_height, p1.jump_apex_height,
		p1.jump_air_ticks, BODY_GAP])

	for spec in CASES:
		if only_case != "" and String(spec["name"]) != only_case:
			continue
		var result: Dictionary = await _case(spec)
		report["cases"].append(result)

	_print_table()
	_write()
	await QAMatch.close(self, arena)
	quit(0)


func _apply_overrides() -> void:
	if jump_fwd_arg <= 0.0 and jump_pass_arg < 0.0:
		print("[p34] no jump override: shipped %.0f px/s forward, %.2f m pass" % [
			p1.jump_forward_speed, p1.jump_pass_height])
		return
	for f in [p1, p2]:
		if f == null:
			continue
		if jump_fwd_arg > 0.0:
			f.jump_forward_speed = jump_fwd_arg
		if jump_pass_arg >= 0.0:
			f.jump_pass_height = jump_pass_arg
	print("[p34] TEST OVERRIDE: jump forward %.1f px/s, pass height %.3f m (apex %.2f m and %d air ticks unchanged)" % [
		p1.jump_forward_speed, p1.jump_pass_height, p1.jump_apex_height, p1.jump_air_ticks])


func _camera_clamp() -> Array:
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	if arena3d == null:
		return []
	return [float(arena3d.get("CAMERA_MIN_X")), float(arena3d.get("CAMERA_MAX_X"))]


# =========================================================================
func _case(spec: Dictionary) -> Dictionary:
	var name := String(spec["name"])
	var x1_start := float(spec["x1"])
	var x2_start := float(spec["x2"])
	var move1 := float(spec["move1"])
	var move2 := float(spec["move2"])
	var ticks := int(spec.get("ticks", MAX_TICKS))
	if max_ticks_arg > 0:
		ticks = max_ticks_arg
	var jump_at_contact := bool(spec.get("jump_at_contact", false))

	cmd1.move_x = 0.0
	cmd1.set(&"jump", false)
	cmd2.move_x = 0.0
	cmd2.set(&"jump", false)
	p1.reset_for_round(Vector2(x1_start, FLOOR_Y))
	p2.reset_for_round(Vector2(x2_start, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	for i in 8:
		await physics_frame
	# Anything the settle ticks recorded is not this case's.
	_drain_push_rows()

	var dir := 1.0 if move1 > 0.0 else -1.0
	var limit_px := STAGE_RIGHT if dir > 0.0 else STAGE_LEFT
	var rows: Array = []
	var prev_x1 := p1.global_position.x
	var prev_x2 := p2.global_position.x
	var prev_sx1 := _screen_x(prev_x1)
	var prev_sx2 := _screen_x(prev_x2)
	var prev_cam := cam3d.position.x if cam3d != null else 0.0
	var jump_pressed := false
	var push_rows: Array = []
	var first_contact := -1
	var landing_started := -1

	cmd1.move_x = move1
	cmd2.move_x = move2

	var t := 0
	while t < ticks:
		t += 1
		# One jump press, on the tick the two bodies are in pushbox range (or on tick 1 for a
		# jump that must land in the corner from further out).
		var gap_now := absf(p1.global_position.x - p2.global_position.x)
		var grounded: bool = p1.state == BaseFighter.State.IDLE or p1.state == BaseFighter.State.WALK
		if jump_at_contact and not jump_pressed and grounded and gap_now <= BODY_GAP + 6.0:
			cmd1.set(&"jump", true)
			jump_pressed = true
		else:
			cmd1.set(&"jump", false)
		await physics_frame

		var x1 := p1.global_position.x
		var x2 := p2.global_position.x
		var sx1 := _screen_x(x1)
		var sx2 := _screen_x(x2)
		var cam := cam3d.position.x if cam3d != null else 0.0
		var cam_z := cam3d.position.z if cam3d != null else 0.0
		var gap := absf(x1 - x2)
		var overlap := maxf(0.0, BODY_GAP - gap)
		var corrections := _drain_push_rows()
		# The gap BEFORE the arena's separation touched it: this is the state the push actually
		# had to fix, and the post-separation `gap` is always back at 64 px when it did.
		var gap_pre := gap
		if not corrections.is_empty():
			gap_pre = float(corrections[corrections.size() - 1].get("gap_p", gap))
		var overlap_pre := maxf(0.0, BODY_GAP - gap_pre)
		push_rows.append_array(corrections)
		var push1 := 0.0
		var push2 := 0.0
		var branches: Array = []
		for row in corrections:
			push1 += float(row.get("move1", 0.0))
			push2 += float(row.get("move2", 0.0))
			var branch := String(row.get("branch", ""))
			if not branches.has(branch):
				branches.append(branch)
		if first_contact < 0 and (overlap_pre > 0.0 or not corrections.is_empty()):
			first_contact = t
		if landing_started < 0 and p1.state == BaseFighter.State.JUMP:
			landing_started = t

		var row := {
			"i": t,
			"s1": BaseFighter.STATE_LABEL[p1.state],
			"s2": BaseFighter.STATE_LABEL[p2.state],
			"x1": snappedf(x1, 0.01),
			"x2": snappedf(x2, 0.01),
			"sx1": sx1,
			"sx2": sx2,
			"cam": snappedf(cam, 0.0001),
			"cam_z": snappedf(cam_z, 0.0001),
			"framed": _framed_x(),
			"fx": _screen_x(CENTER_PX),
			"lim": limit_px,
			"lsx": _screen_x(limit_px),
			"sole1": snappedf(p1.sole_height_m(), 0.004),
			"gap": snappedf(gap, 0.01),
			"gap_pre": snappedf(gap_pre, 0.01),
			"overlap": snappedf(overlap, 0.01),
			"overlap_pre": snappedf(overlap_pre, 0.01),
			"push1": snappedf(push1, 0.001),
			"push2": snappedf(push2, 0.001),
			"push_n": corrections.size(),
			"branch": ",".join(branches),
			"intent1": move1,
			"intent2": move2,
			"dx1": snappedf(x1 - prev_x1, 0.01),
			"dx2": snappedf(x2 - prev_x2, 0.01),
			"dsx1": snappedf(sx1 - prev_sx1, 0.1),
			"dsx2": snappedf(sx2 - prev_sx2, 0.1),
			"rel_sx": snappedf(absf(sx1 - prev_sx1) - absf(sx2 - prev_sx2), 0.1),
			"dcam": snappedf(cam - prev_cam, 0.0001),
		}
		rows.append(row)
		prev_x1 = x1
		prev_x2 = x2
		prev_sx1 = sx1
		prev_sx2 = sx2
		prev_cam = cam

	cmd1.move_x = 0.0
	cmd1.set(&"jump", false)
	cmd2.move_x = 0.0

	return {
		"case": name,
		"dir": move1,
		"start_x1": x1_start,
		"start_x2": x2_start,
		"ticks": rows.size(),
		"first_contact_tick": first_contact,
		"jump_at_contact": jump_at_contact,
		"jump_pressed": jump_pressed,
		"summary": _summarize(rows, move1),
		"landing_resolve_rows": _resolve_rows(push_rows),
		"rows": rows,
	}


## Everything the owner's question needs, from the rows and from the corrections the arena
## actually applied — never from a rule this file assumes.
func _summarize(rows: Array, move1: float) -> Dictionary:
	if rows.is_empty():
		return {}
	# The "still" run: forward held and the body did not move in world X at all.
	var best_start := -1
	var best_len := 0
	var run_start := -1
	var run_len := 0
	for row in rows:
		var still := absf(float(row["dx1"])) <= STILL_EPS and absf(float(row["intent1"])) > 0.0
		if still:
			if run_start < 0:
				run_start = int(row["i"])
			run_len += 1
			if run_len > best_len:
				best_len = run_len
				best_start = run_start
		else:
			run_start = -1
			run_len = 0
	var contact_rows: Array = []
	for row in rows:
		if float(row["overlap_pre"]) > 0.0 or float(row["push_n"]) > 0.0:
			contact_rows.append(row)
	var first: Dictionary = rows[0]
	var last: Dictionary = rows[rows.size() - 1]
	var sum_dx1 := 0.0
	var sum_dsx1 := 0.0
	var sum_dx2 := 0.0
	var sum_dsx2 := 0.0
	var sum_rel := 0.0
	var sum_push1 := 0.0
	var sum_push2 := 0.0
	var max_push := 0.0
	for row in contact_rows:
		sum_dx1 += absf(float(row["dx1"]))
		sum_dsx1 += absf(float(row["dsx1"]))
		sum_dx2 += absf(float(row["dx2"]))
		sum_dsx2 += absf(float(row["dsx2"]))
		sum_rel += absf(float(row["rel_sx"]))
		sum_push1 += absf(float(row["push1"]))
		sum_push2 += absf(float(row["push2"]))
		max_push = maxf(max_push, maxf(absf(float(row["push1"])), absf(float(row["push2"]))))
	# The open-walk control: every tick P1 is in WALK, whether or not anything is in the way.
	var walk_world := 0.0
	var walk_screen := 0.0
	var walk_ticks := 0
	for row in rows:
		if String(row["s1"]) == "WALK":
			walk_world += absf(float(row["dx1"]))
			walk_screen += absf(float(row["dsx1"]))
			walk_ticks += 1
	var n := float(contact_rows.size())
	var still_rows: Array = []
	if best_start >= 0:
		for row in rows:
			if int(row["i"]) >= best_start and int(row["i"]) < best_start + best_len:
				still_rows.append(row)
	var still_cam := 0.0
	var still_stage := 0.0
	var still_screen := 0.0
	if still_rows.size() >= 2:
		still_cam = absf(float(still_rows[still_rows.size() - 1]["cam"]) - float(still_rows[0]["cam"]))
		still_stage = absf(float(still_rows[still_rows.size() - 1]["fx"]) - float(still_rows[0]["fx"]))
		for row in still_rows:
			still_screen += absf(float(row["dsx1"]))
	return {
		"world_travel_x1": snappedf(absf(float(last["x1"]) - float(first["x1"])), 0.1),
		"screen_travel_sx1": snappedf(absf(float(last["sx1"]) - float(first["sx1"])), 0.1),
		"stage_point_screen_travel": snappedf(absf(float(last["fx"]) - float(first["fx"])), 0.1),
		"final_x1": snappedf(float(last["x1"]), 0.01),
		"final_screen_x1": float(last["sx1"]),
		"final_x2": snappedf(float(last["x2"]), 0.01),
		"distance_to_limit_px": snappedf(absf(float(last["x1"]) - float(last["lim"])), 0.01),
		"walk_ticks": walk_ticks,
		"walk_world_px_per_tick": snappedf(walk_world / float(walk_ticks), 0.001) if walk_ticks > 0 else 0.0,
		"walk_screen_px_per_tick": snappedf(walk_screen / float(walk_ticks), 0.001) if walk_ticks > 0 else 0.0,
		"walk_screen_ratio": snappedf(walk_screen / walk_world, 0.001) if walk_world > 0.0 else 0.0,
		"contact_ticks": contact_rows.size(),
		"contact_world_px_per_tick_x1": snappedf(sum_dx1 / n, 0.001) if n > 0.0 else 0.0,
		"contact_world_px_per_tick_x2": snappedf(sum_dx2 / n, 0.001) if n > 0.0 else 0.0,
		"contact_screen_px_per_tick_x1": snappedf(sum_dsx1 / n, 0.001) if n > 0.0 else 0.0,
		"contact_screen_px_per_tick_x2": snappedf(sum_dsx2 / n, 0.001) if n > 0.0 else 0.0,
		"contact_relative_screen_px_per_tick": snappedf(sum_rel / n, 0.001) if n > 0.0 else 0.0,
		"contact_world_speed_px_s": snappedf(sum_dx1 / n * 60.0, 0.1) if n > 0.0 else 0.0,
		"contact_screen_speed_px_s": snappedf(sum_dsx1 / n * 60.0, 0.1) if n > 0.0 else 0.0,
		"contact_push_total_x1": snappedf(sum_push1, 0.01),
		"contact_push_total_x2": snappedf(sum_push2, 0.01),
		"contact_push_max_tick": snappedf(max_push, 0.01),
		"longest_still_run": best_len,
		"still_run_start_tick": best_start,
		"still_run_end_tick": best_start + best_len - 1 if best_start >= 0 else -1,
		"still_camera_travel_m": snappedf(still_cam, 0.0001),
		"still_stage_point_screen_travel": snappedf(still_stage, 0.1),
		"still_screen_travel_sx1": snappedf(still_screen, 0.1),
	}


func _resolve_rows(push_rows: Array) -> Array:
	var out: Array = []
	for row in push_rows:
		if String(row.get("branch", "")) == "resolve":
			out.append(row)
	return out


## The arena's separation rows for the physics tick that just finished.
func _drain_push_rows() -> Array:
	var debug: Array = arena.get("landing_debug") if arena != null else []
	var out: Array = []
	while _debug_cursor < debug.size():
		out.append(debug[_debug_cursor])
		_debug_cursor += 1
	return out


func _framed_x() -> float:
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	if arena3d == null:
		return 0.0
	var value = arena3d.get("_framed_x")
	return snappedf(float(value), 0.0001) if value != null else 0.0


func _screen_x(px: float) -> float:
	if cam3d == null or not cam3d.is_inside_tree():
		return 0.0
	var at := Vector3((px - CENTER_PX) / PX_PER_M, 0.0, 0.0)
	return snappedf(cam3d.unproject_position(at).x, 0.1)


func _git_head() -> String:
	var f := FileAccess.open("res://../.git/HEAD", FileAccess.READ)
	if f == null:
		return "062d3d0"
	var line := String(f.get_as_text()).strip_edges()
	f.close()
	return line


func _print_table() -> void:
	print("\n%-22s %5s %5s  %8s %8s %8s %8s  %6s %6s %8s  %s" % [
		"case", "still", "cont", "world/t", "screen/t", "rel/t", "push/t", "x1", "x2",
		"screen/s", "branch"])
	for result in report["cases"]:
		var s: Dictionary = result["summary"]
		var branches := ""
		for row in result["rows"]:
			var b := String(row.get("branch", ""))
			if b != "" and not branches.contains(b):
				branches += ("," if branches != "" else "") + b
		print("%-22s %5d %5d  %8.3f %8.3f %8.3f %8.3f  %6.1f %6.1f %8.1f  %s" % [
			String(result["case"]), int(s["longest_still_run"]), int(s["contact_ticks"]),
			float(s["contact_world_px_per_tick_x1"]), float(s["contact_screen_px_per_tick_x1"]),
			float(s["contact_relative_screen_px_per_tick"]),
			float(s["contact_push_total_x1"]) / maxf(1.0, float(s["contact_ticks"])),
			float(s["final_x1"]), float(s["final_x2"]),
			float(s["contact_screen_speed_px_s"]), branches])
		print("    still run t=%d..%d  camera +%.4f m  stage point +%.1f px  contact world %.0f px/s  screen %.1f px/s" % [
			int(s["still_run_start_tick"]), int(s["still_run_end_tick"]),
			float(s["still_camera_travel_m"]), float(s["still_stage_point_screen_travel"]),
			float(s["contact_world_speed_px_s"]), float(s["contact_screen_speed_px_s"])])
		print("    walk ticks %d: world %.3f px/t, screen %.3f px/t (%.0f %% of world)" % [
			int(s["walk_ticks"]), float(s["walk_world_px_per_tick"]),
			float(s["walk_screen_px_per_tick"]), float(s["walk_screen_ratio"]) * 100.0])


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	report["notes"] = [
		"Diagnostic only: no walk speed, BODY_GAP, wall limit, jump, camera or separation constant is written.",
		"`fx` is the stage-centre column (640 px) projected with the live camera: a fixed stage point.",
		"`push1`/`push2` are the sum of the arena's own `landing_debug` rows for that tick (split / resolve).",
		"`rel_sx` = |dsx1| - |dsx2|: the pair's screen motion relative to each other, the cue a player reads.",
		"`still` = forward held and dx1 == 0 for that tick.",
	]
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	var csv := FileAccess.open(CSV_PATH, FileAccess.WRITE)
	if csv != null:
		csv.store_line("case,i,s1,s2,x1,x2,sx1,sx2,cam,cam_z,framed,fx,lim,lsx,sole1,gap,gap_pre,overlap,overlap_pre,push1,push2,push_n,branch,intent1,intent2,dx1,dx2,dsx1,dsx2,rel_sx,dcam")
		for result in report["cases"]:
			for row in result["rows"]:
				csv.store_line("%s,%d,%s,%s,%.2f,%.2f,%.1f,%.1f,%.4f,%.4f,%.4f,%.1f,%.0f,%.1f,%.4f,%.2f,%.2f,%.2f,%.2f,%.3f,%.3f,%d,%s,%.0f,%.0f,%.2f,%.2f,%.1f,%.1f,%.1f,%.4f" % [
					String(result["case"]), int(row["i"]), String(row["s1"]), String(row["s2"]),
					float(row["x1"]), float(row["x2"]), float(row["sx1"]), float(row["sx2"]),
					float(row["cam"]), float(row["cam_z"]), float(row["framed"]), float(row["fx"]),
					float(row["lim"]), float(row["lsx"]), float(row["sole1"]), float(row["gap"]),
					float(row["gap_pre"]), float(row["overlap"]), float(row["overlap_pre"]),
					float(row["push1"]), float(row["push2"]),
					int(row["push_n"]), String(row["branch"]), float(row["intent1"]),
					float(row["intent2"]), float(row["dx1"]), float(row["dx2"]),
					float(row["dsx1"]), float(row["dsx2"]), float(row["rel_sx"]),
					float(row["dcam"])])
		csv.close()
	print("\n[p34] wrote %s and %s" % [JSON_PATH, CSV_PATH])

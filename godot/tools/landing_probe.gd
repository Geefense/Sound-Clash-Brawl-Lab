extends SceneTree
## PART XXIX (2026-12-06) — what a landing on L!ckshot actually does to Feedback, measured.
##
## Run with:
##   godot --headless --path godot --script res://tools/landing_probe.gd
##
## Replays the owner's hold-forward-and-jump run (PART XXVIII's right-wall trace) through the same
## `p1_right` + `p1_jump` InputMap actions, and records, for every tick the arena's push
## separation moved a body: the branch that ran, where both bodies stood before and after it, the
## gap, and the per-body displacement. The per-jump summaries from `MatchStagingTrace` sit beside
## them, so "how far was he thrown back on contact" can be read without inferring it from a frame.
##
## Two setups, the same 96 px gap and the same input:
##   mid_stage  Feedback at L!ckshot's jump-2 takeoff geometry, L!ckshot free to retreat,
##   wall       the same gap with L!ckshot already pinned on the right movement limit (1210).
## Each setup runs twice: with the shipped separation (flag off) and with `&landing_cap=1`'s cap.
##
## Writes `res://qa/p29-move/landing_probe.json`. Nothing here changes a shipped value; the cap is
## only ever switched on by `&landing_cap=1` or by this tool.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/p29-move/landing_probe.json"
const MAX_TICKS := 900
const LIMIT_RIGHT := 1210.0
const WALL_GAP := 96.0
## Only pushes that are actually snaps get kept, plus every capped-resolve row: the ordinary
## drift push is 1.8 px/tick and would bury the interesting rows.
const SNAP_PX := 3.2

var report := {"build": "PART XXIX landing probe", "cases": {}}


func _initialize() -> void:
	_run()


func _run() -> void:
	# The owner's run, both walls: PART XXVIII's right-wall trace and its mirror. Jump 2 is the
	# retreating mid-stage landing; jump 6 is the same controls with L!ckshot pinned at the wall.
	for flag in [false, true]:
		await _case("shipped_right_%s" % _tag(flag), "right", 420.0, 860.0, flag)
		await _case("shipped_left_%s" % _tag(flag), "left", 860.0, 420.0, flag)
	# A controlled pair at one 96 px gap: L!ckshot free to retreat, then the same gap with him
	# already pinned on the movement limit, so the wall is the only difference.
	for flag in [false, true]:
		await _case("free_96_%s" % _tag(flag), "right", 599.69, 695.99, flag)
		await _case("pinned_96_%s" % _tag(flag), "right", LIMIT_RIGHT - WALL_GAP, LIMIT_RIGHT, flag)
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/p29-move"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		quit(1)
		return
	f.store_string(JSON.stringify(report))
	f.close()
	print("\n[wrote] %s" % JSON_PATH)
	quit(0)


static func _tag(flag: bool) -> String:
	return "cap" if flag else "plain"


func _case(name: String, mode: String, x1: float, x2: float, cap_on: bool) -> void:
	var arena = await QAMatch.boot(self, &"feedback", &"lickshot", 1, false)
	if arena == null:
		print("FAIL: no arena for %s" % name)
		return
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	arena.qa_set_landing_cap(cap_on)
	arena.landing_debug_on = true
	arena.landing_debug.clear()
	var trace := MatchStagingTrace.new()
	arena.add_child(trace)
	# The trace resets both bodies to the shipped face-off for its wall; the case then re-places
	# them, so a controlled start is possible without touching the driver.
	trace.setup(arena, mode)
	p1.reset_for_round(Vector2(x1, 600.0))
	p2.reset_for_round(Vector2(x2, 600.0))
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	trace.set("_prev_x1", p1.global_position.x)
	trace.set("_prev_x2", p2.global_position.x)
	trace.started = true

	var ticks := 0
	while ticks < MAX_TICKS and not trace.done:
		await physics_frame
		ticks += 1

	var rows: Array = []
	for row in trace.rows:
		rows.append({
			"i": row["i"], "s1": row["s1"], "s2": row["s2"], "in1": row["in1"],
			"vx1": row["vx1"], "dx1": row["dx1"], "sep1": row["sep1"], "x1": row["x1"],
			"in2": row["in2"], "dx2": row["dx2"], "sep2": row["sep2"], "x2": row["x2"],
			"gap": row["gap"], "sol1": row["sol1"],
		})
	var pushes: Array = []
	for push in arena.landing_debug:
		var big := absf(float(push["move1"])) > SNAP_PX or absf(float(push["move2"])) > SNAP_PX
		if big or String(push["branch"]) == "resolve":
			pushes.append(push)
	report["cases"][name] = {
		"mode": mode,
		"start_x1": snappedf(x1, 0.01),
		"start_x2": snappedf(x2, 0.01),
		"start_gap": snappedf(absf(x2 - x1), 0.01),
		"cap": cap_on,
		"ticks": ticks,
		"timed_out": not trace.done,
		"jumps": trace.jumps,
		"pushes": pushes,
		"rows": rows,
	}
	print("[%s] %d ticks, %d jumps, crossed %s, %d snap pushes" % [
		name, ticks, trace.jumps.size(),
		str(trace.jumps.size() > 0 and bool(trace.jumps[trace.jumps.size() - 1].get("crossed", false))),
		pushes.size()])
	for jump in trace.jumps:
		print("   J%d t%d->%d  contact t%s gap %s  dx_contact %s px/s=%s  landed %s" % [
			int(jump["n"]), int(jump["takeoff_tick"]), int(jump.get("landing_tick", -1)),
			str(jump.get("contact_tick", -1)), str(jump.get("contact_gap", -1)),
			str(jump.get("vx_after_contact", 0)),
			str(snappedf(float(jump.get("vx_after_contact", 0)) / 60.0, 0.01)),
			str(jump.get("landed_state", "?"))])
	await QAMatch.close(self, arena)

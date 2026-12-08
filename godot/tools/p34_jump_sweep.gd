extends SceneTree
## PART XXXIV A1 (2026-12-08) — the jump-over, swept one axis at a time.
##
## Question: from the 160 px face-off where a held-forward jump currently lands SHORT of a
## parked L!ckshot, what is the SMALLEST change that lets Feedback land on the far side in BOTH
## directions — and is it a lower airborne pass height, or more forward air travel?
##
## It boots the real `TestArena.tscn` (QAMatch, P2 in DUMMY), switches on `fighter_2d` exactly
## like the `&fighter=2d` link, and drives P1 with the same `BaseFighter.Command` a held key
## produces: direction held, one-tick jump press, direction released on the first grounded tick
## so the row records the LANDING rather than a walk afterwards. Nothing about the jump arc, the
## camera, BODY_GAP, the stage bounds or any combat value is written by this tool: the only two
## variables it sets are `jump_pass_height` and `jump_forward_speed`, through the arena's own
## `qa_set_jump_overrides()` (the same pair the `&jump_pass=` / `&jump_fwd=` URL flags drive).
##
## Sweeps (parked defender 160 px away, both directions):
##   A. pass height only  : 0.30 (shipped) 0.25 0.20 0.15 0.10 0.05 0.02 0.00 at 220 px/s
##   B. forward speed only: 220 (shipped) 230 240 250 265 282 300 at 0.30 m
##   C. combined grid     : only if neither axis alone crosses in both directions
##
## Extra cases, shipped vs the winning setting: retreating defender, defender pinned at the wall
## behind him, a neutral (straight-up) jump, and an open forward jump with nobody within reach.
##
## Output:
##   res://qa/p34-jump/jump_sweep_summary.csv   one row per trial
##   res://qa/p34-jump/jump_sweep_ticks.csv     one row per tick for the traced trials
##   res://qa/p34-jump/jump_sweep.json          the same plus the winner and the extras
##
## Run: godot --headless --path godot --script res://tools/p34_jump_sweep.gd

const QAMatch := preload("res://tools/qa_match.gd")
const OUT_DIR := "res://qa/p34-jump"
const CSV_SUMMARY := "res://qa/p34-jump/jump_sweep_summary.csv"
const CSV_TICKS := "res://qa/p34-jump/jump_sweep_ticks.csv"
const JSON_PATH := "res://qa/p34-jump/jump_sweep.json"

const CENTER_PX := 640.0
const FLOOR_Y := 600.0
const FACE_GAP := 160.0
const MAX_TICKS := 200
const SETTLE_AFTER_LAND := 26
const SHIPPED_PASS := 0.30
const SHIPPED_FWD := 220.0

const PASS_SWEEP := [0.30, 0.25, 0.20, 0.15, 0.10, 0.05, 0.02, 0.0]
const FWD_SWEEP := [220.0, 230.0, 240.0, 250.0, 265.0, 282.0, 300.0]
## Boundary hunt around the coarse winner, so "smallest" is a measured edge, not a grid cell.
const PASS_FINE := [0.14, 0.13, 0.12, 0.11, 0.09, 0.08]
const FWD_FINE := [232.0, 236.0]
## Face-offs the crossing should still read sensibly at, shipped vs each single-axis winner.
const GAP_SWEEP := [120.0, 160.0, 200.0, 260.0]
## Only reached when neither single axis works on its own.
const COMBINED_PASS := [0.25, 0.20, 0.15, 0.10, 0.05]
const COMBINED_FWD := [230.0, 240.0, 250.0, 260.0, 280.0]

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var summary: Array = []
var tick_rows: Array = []
var report := {"winner": {}, "axes": {}, "extras": {}, "notes": []}


func _initialize() -> void:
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
	var swing = arena.get("air_swing")
	if swing != null and swing is Node:
		(swing as Node).set_physics_process(false)
		(swing as Node).set_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	p2.command = cmd2
	if arena.sparring != null:
		arena.sparring.set_process(false)
		arena.sparring.set_physics_process(false)
		if arena.sparring.has_method("set_mode"):
			arena.sparring.set_mode(0)          # DUMMY: L!ckshot only moves when this tool says so

	print("\n=== PART XXXIV A1 — JUMP-OVER SWEEP ===")
	var boot: Dictionary = arena.qa_jump_state()
	report["boot"] = boot
	print("boot with NO flag: pass height %.3f m, forward %.1f px/s, apex %.2f m / %d ticks" % [
		float(boot["pass_height_m"]), float(boot["forward_speed"]), float(boot["apex_m"]),
		int(boot["air_ticks"])])

	# --- A: pass height alone -------------------------------------------------------------
	var axis_a: Array = []
	for pass_m in PASS_SWEEP:
		for dir in [1, -1]:
			var t := await _trial(int(dir), float(pass_m), SHIPPED_FWD, "parked", false)
			axis_a.append(t)
	report["axes"]["pass_only"] = axis_a
	_print_axis("A. pass height only (forward %.0f px/s)" % SHIPPED_FWD, PASS_SWEEP, axis_a, "pass_m")

	# --- B: forward speed alone ------------------------------------------------------------
	var axis_b: Array = []
	for fwd in FWD_SWEEP:
		for dir in [1, -1]:
			var t := await _trial(int(dir), SHIPPED_PASS, float(fwd), "parked", false)
			axis_b.append(t)
	report["axes"]["fwd_only"] = axis_b
	_print_axis("B. forward speed only (pass %.2f m)" % SHIPPED_PASS, FWD_SWEEP, axis_b, "fwd")

	# --- pick the single-axis winners ------------------------------------------------------
	var pass_win := _first_ok(axis_a, "pass_m", 0.30, -1.0)     # largest pass that works
	var fwd_win := _first_ok(axis_b, "fwd", 220.0, 1.0)         # smallest speed that works
	print("\nA winner (largest pass height that crosses both ways): %s" % (
		"None" if pass_win < 0.0 else "%.2f m" % pass_win))
	print("B winner (smallest forward speed that crosses both ways): %s" % (
		"None" if fwd_win < 0.0 else "%.0f px/s" % fwd_win))

	# --- C: combined grid, only when a single axis cannot do it ----------------------------
	var combined: Array = []
	var combo_win := {}
	if pass_win < 0.0 and fwd_win < 0.0:
		for pass_m in COMBINED_PASS:
			for fwd in COMBINED_FWD:
				var ok := true
				var rows: Array = []
				for dir in [1, -1]:
					var t := await _trial(int(dir), float(pass_m), float(fwd), "parked", false)
					rows.append(t)
					combined.append(t)
					if not bool(t["crossed"]):
						ok = false
				if ok:
					combo_win = {"pass_m": pass_m, "fwd": fwd}
					break
			if not combo_win.is_empty():
				break
		report["axes"]["combined"] = combined
		if not combo_win.is_empty():
			print("C winner (smallest combined pair): pass %.2f m, forward %.0f px/s" % [
				float(combo_win["pass_m"]), float(combo_win["fwd"])])
		else:
			print("C: no combined pair in the grid crossed both ways")

	if not combo_win.is_empty():
		report["winner"] = {"axis": "combined", "pass_m": combo_win["pass_m"], "fwd": combo_win["fwd"]}
	elif pass_win >= 0.0:
		report["winner"] = {"axis": "pass_only", "pass_m": pass_win, "fwd": SHIPPED_FWD}
	elif fwd_win >= 0.0:
		report["winner"] = {"axis": "fwd_only", "pass_m": SHIPPED_PASS, "fwd": fwd_win}
	else:
		report["winner"] = {"axis": "none"}
	var win_pass := float(report["winner"].get("pass_m", SHIPPED_PASS))
	var win_fwd := float(report["winner"].get("fwd", SHIPPED_FWD))

	# --- boundary hunt + face-off table ----------------------------------------------------
	var fine: Array = []
	for pass_m in PASS_FINE:
		for dir in [1, -1]:
			fine.append(await _trial(int(dir), float(pass_m), SHIPPED_FWD, "parked", false))
	report["axes"]["pass_boundary"] = fine
	_print_axis("A-boundary. pass height 0.15 -> 0.08 (forward %.0f px/s)" % SHIPPED_FWD,
		PASS_FINE, fine, "pass_m")
	var fwd_fine_rows: Array = []
	for fwd in FWD_FINE:
		for dir in [1, -1]:
			fwd_fine_rows.append(await _trial(int(dir), SHIPPED_PASS, float(fwd), "parked", false))
	report["axes"]["fwd_boundary"] = fwd_fine_rows
	_print_axis("B-boundary. forward speed 230 -> 240 (pass %.2f m)" % SHIPPED_PASS,
		FWD_FINE, fwd_fine_rows, "fwd")

	# --- can the landing shove be spread instead of one 30 px tick? ------------------------
	var cap_rows: Array = []
	if String(report["winner"]["axis"]) != "none":
		for dir in [1, -1]:
			cap_rows.append(await _trial(int(dir), win_pass, win_fwd, "parked", true,
				FACE_GAP, true))
		report["snap_cap"] = cap_rows
		print("\nSNAP MITIGATION (`&landing_cap=1`, the existing PART XXIX cap, at the winner setting):")
		for r in cap_rows:
			print("  %+d crossed %-5s snap %.1f @t%d  travel %.1f  rest_off %+.1f  push %.1f/%.1f" % [
				int(r["dir"]), str(r["crossed"]), float(r["max_dx1"]), int(r["snap_tick"]),
				float(r["land_travel"]), float(r["rest_off_centre"]), float(r["push1_max"]),
				float(r["push2_max"])])
		arena.qa_set_landing_cap(false)

	var gap_rows := {}
	for tag in ["shipped", "pass_only", "fwd_only"]:
		var gp := SHIPPED_PASS
		var gf := SHIPPED_FWD
		if tag == "pass_only":
			if pass_win < 0.0:
				continue
			gp = pass_win
		elif tag == "fwd_only":
			if fwd_win < 0.0:
				continue
			gf = fwd_win
		var rows: Array = []
		for gap in GAP_SWEEP:
			for dir in [1, -1]:
				rows.append(await _trial(int(dir), gp, gf, "parked", false, float(gap)))
		gap_rows[tag] = {"pass_m": gp, "fwd": gf, "rows": rows}
	report["gaps"] = gap_rows
	print("\nFACE-OFFS (parked, +X: crossed? (rest_off, snap)):")
	for gap in GAP_SWEEP:
		var line := "  gap %5.0f px:" % gap
		for tag in gap_rows.keys():
			var r := _find_gap(gap_rows[tag]["rows"], int(gap), 1)
			line += "  %s %s (%+.1f, %.1f)" % [String(tag),
				"cross" if bool(r.get("crossed", false)) else "block",
				float(r.get("rest_off_centre", 0.0)), float(r.get("max_dx1", 0.0))]
		print(line)

	# --- exercised settings: traces, extras, confinement -----------------------------------
	# Traces of the shipped 160 px failure and of the winner, both directions.
	for dir in [1, -1]:
		await _trial(int(dir), SHIPPED_PASS, SHIPPED_FWD, "parked", true)
		if String(report["winner"]["axis"]) != "none":
			await _trial(int(dir), win_pass, win_fwd, "parked", true)

	var extras := {}
	for tag in ["baseline", "candidate"]:
		var pass_m := SHIPPED_PASS
		var fwd := SHIPPED_FWD
		if tag == "candidate":
			if String(report["winner"]["axis"]) == "none":
				continue
			pass_m = win_pass
			fwd = win_fwd
		var bucket := {}
		for case_name in ["retreat", "pinned", "neutral", "open"]:
			var rows: Array = []
			for dir in [1, -1]:
				rows.append(await _trial(int(dir), pass_m, fwd, String(case_name), true))
			bucket[case_name] = rows
		extras[tag] = {"pass_m": pass_m, "fwd": fwd, "cases": bucket}
	report["extras"] = extras
	_print_extras(extras)

	# --- apex / airtime confirmation at the winner -----------------------------------------
	var win_trace: Array = []
	for row in summary:
		if bool(row.get("trace", false)) and is_equal_approx(float(row["pass_m"]), win_pass) \
				and is_equal_approx(float(row["fwd"]), win_fwd) and String(row["case"]) == "parked":
			win_trace.append(row)
	report["winner"]["apex_m"] = win_trace[0]["apex_m"] if win_trace.size() > 0 else null
	report["winner"]["air_ticks"] = win_trace[0]["air_ticks"] if win_trace.size() > 0 else null

	_write()
	await QAMatch.close(self, arena)
	quit(0)


## Largest (or smallest) value whose BOTH directions crossed. `direction` -1 keeps the largest
## value that works, +1 the smallest. -1.0 / -1.0 means nothing worked.
func _first_ok(rows: Array, key: String, _base: float, direction: float) -> float:
	var ok_values: Array = []
	var seen_values: Array = []
	for r in rows:
		seen_values.append(float(r[key]))
	for value in _unique(seen_values):
		var all := true
		for dir in [1, -1]:
			var hit := false
			for r in rows:
				if is_equal_approx(float(r[key]), float(value)) and int(r["dir"]) == dir:
					hit = bool(r["crossed"])
					break
			if not hit:
				all = false
		if all:
			ok_values.append(float(value))
	if ok_values.is_empty():
		return -1.0
	ok_values.sort()
	return float(ok_values[0]) if direction > 0.0 else float(ok_values[ok_values.size() - 1])


func _find_gap(rows: Array, gap: int, dir: int) -> Dictionary:
	for r in rows:
		if int(r["gap_requested"]) == gap and int(r["dir"]) == dir:
			return r
	return {}


func _unique(values: Array) -> Array:
	var out: Array = []
	for v in values:
		var seen := false
		for o in out:
			if is_equal_approx(float(o), float(v)):
				seen = true
				break
		if not seen:
			out.append(v)
	return out


# =========================================================================
## One jump. `case_name` is `parked`, `retreat` (defender holds away), `pinned` (defender starts
## on the stage limit behind him), `neutral` (straight-up jump) or `open` (defender 400 px away).
func _trial(dir: int, pass_m: float, fwd: float, case_name: String, trace: bool,
		gap: float = FACE_GAP, cap: bool = false) -> Dictionary:
	arena.qa_set_jump_overrides(pass_m, fwd)
	arena.qa_set_landing_cap(cap)
	var live: Dictionary = arena.qa_jump_state()
	var dbg_start: int = arena.landing_debug.size()
	arena.landing_debug_on = true

	var x1 := CENTER_PX - gap * 0.5
	var x2 := CENTER_PX + gap * 0.5
	if case_name == "pinned":
		# The wall BEHIND the defender: +X trial pins him on the right limit, mirrored for -X.
		x2 = BaseFighter.STAGE_RIGHT
		x1 = x2 - gap
	elif case_name == "open":
		x1 = CENTER_PX - 200.0
		x2 = CENTER_PX + 200.0
	if dir < 0:
		x1 = 1280.0 - x1
		x2 = 1280.0 - x2
	_place(x1, x2)
	await _settle(6)

	var takeoff_x1 := p1.global_position.x
	var takeoff_x2 := p2.global_position.x
	var side0 := signf(takeoff_x1 - takeoff_x2)
	var jump_dir := 0.0 if case_name == "neutral" else float(dir)

	# Takeoff: direction held, jump pressed for one tick — the same command a held key makes.
	cmd1.move_x = jump_dir
	cmd1.set(&"jump", true)
	if case_name == "retreat":
		cmd2.move_x = float(dir)      # away from P1, in the direction P1 is jumping
	await physics_frame
	cmd1.set(&"jump", false)

	var pass_height := p1.jump_pass_height
	var ticks := 0
	var apex := 0.0
	var side_switch_tick := -1
	var pass_begin_tick := -1
	var pass_end_tick := -1
	var pass_end_rel := 0
	var land_tick := -1
	var air_ticks := -1
	var land_x1 := 0.0
	var land_x2 := 0.0
	var land_gap := 0.0
	var rest_x1 := 0.0
	var rest_x2 := 0.0
	var rest_gap := 0.0
	var max_dx1 := 0.0
	var max_dx2 := 0.0
	var snap_tick := -1
	var snap_dir := 0
	var backward := 0
	var rows: Array = []
	var last_x1 := takeoff_x1
	var last_x2 := takeoff_x2
	var min_gap := 1e9
	var left_stage := false
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		var x1n := p1.global_position.x
		var x2n := p2.global_position.x
		var dx1 := x1n - last_x1
		var dx2 := x2n - last_x2
		if absf(dx1) > max_dx1:
			max_dx1 = absf(dx1)
			snap_tick = ticks
			snap_dir = int(signf(dx1))
		max_dx2 = maxf(max_dx2, absf(dx2))
		if jump_dir != 0.0 and dx1 * jump_dir < -0.05:
			backward += 1
		if x1n < BaseFighter.STAGE_LEFT - 0.01 or x1n > BaseFighter.STAGE_RIGHT + 0.01:
			left_stage = true
		min_gap = minf(min_gap, absf(x1n - x2n))
		apex = maxf(apex, p1.sole_height_m())
		if side_switch_tick < 0 and signf(x1n - x2n) != side0:
			side_switch_tick = ticks
		if pass_begin_tick < 0 and p1.state == BaseFighter.State.JUMP \
				and p1.sole_height_m() > pass_height:
			pass_begin_tick = ticks
		if pass_end_tick < 0 and pass_begin_tick > 0 and p1.sole_height_m() <= pass_height:
			pass_end_tick = ticks
			pass_end_rel = int(signf(x1n - x2n))
		if land_tick < 0 and ticks > 2 and p1.state != BaseFighter.State.JUMP and p1.is_on_floor():
			land_tick = ticks
			air_ticks = ticks
			land_x1 = x1n
			land_x2 = x2n
			land_gap = absf(x1n - x2n)
			cmd1.move_x = 0.0        # record the landing, not the walk after it
		if trace:
			rows.append({
				"trial": "%s d%+d pass%.2f fwd%.0f" % [case_name, dir, pass_m, fwd],
				"t": ticks,
				"x1": snappedf(x1n, 0.1),
				"x2": snappedf(x2n, 0.1),
				"gap": snappedf(absf(x1n - x2n), 0.1),
				"rel": int(signf(x1n - x2n)),
				"sole_m": snappedf(p1.sole_height_m(), 0.003),
				"s1": BaseFighter.STATE_LABEL[p1.state],
				"dx1": snappedf(dx1, 0.01),
				"dx2": snappedf(dx2, 0.01),
				"collision": not (p1.sole_height_m() > pass_height or p2.sole_height_m() > pass_height),
			})
		last_x1 = x1n
		last_x2 = x2n
		if land_tick > 0 and ticks - land_tick >= SETTLE_AFTER_LAND:
			break
		if case_name == "retreat" and absf(x2n - last_x2) < 0.01 and ticks > 20:
			cmd2.move_x = 0.0
	rest_x1 = last_x1
	rest_x2 = last_x2
	rest_gap = absf(rest_x1 - rest_x2)
	cmd1.move_x = 0.0
	cmd2.move_x = 0.0

	# What the arena's own push separation did to each body, from its own debug rows.
	var push1 := 0.0
	var push2 := 0.0
	var push_ticks := 0
	var dbg_rows: Array = arena.landing_debug.slice(dbg_start)
	for d in dbg_rows:
		var m1 := absf(float(d.get("move1", 0.0)))
		var m2 := absf(float(d.get("move2", 0.0)))
		if m1 > 0.05 or m2 > 0.05:
			push_ticks += 1
		push1 = maxf(push1, m1)
		push2 = maxf(push2, m2)

	var far_side := signf(rest_x1 - rest_x2) == -side0
	var crossed := far_side and rest_gap >= 60.0 and land_tick > 0
	var outcome := "crossed"
	if not crossed:
		if left_stage:
			outcome = "out_of_bounds"
		elif case_name == "open":
			outcome = "no_contact"
		elif case_name == "retreat":
			outcome = "defender_escaped"
		elif land_gap < 60.0:
			outcome = "landed_overlapping"
		else:
			outcome = "blocked_short"

	var row := {
		"case": case_name,
		"dir": dir,
		"pass_m": pass_m if pass_m >= 0.0 else SHIPPED_PASS,
		"fwd": fwd if fwd > 0.0 else SHIPPED_FWD,
		"live_pass_m": snappedf(float(live.get("pass_height_m", 0.0)), 0.001),
		"live_fwd": snappedf(float(live.get("forward_speed", 0.0)), 0.01),
		"gap_requested": gap,
		"gap_takeoff": snappedf(absf(takeoff_x1 - takeoff_x2), 0.1),
		"apex_m": snappedf(apex, 0.003),
		"air_ticks": air_ticks,
		"side_switch_tick": side_switch_tick,
		"pass_begin_tick": pass_begin_tick,
		"pass_end_tick": pass_end_tick,
		"pass_end_rel": pass_end_rel,
		"land_tick": land_tick,
		"land_x1": snappedf(land_x1, 0.1),
		"land_travel": snappedf(land_x1 - takeoff_x1, 0.1),
		"land_gap": snappedf(land_gap, 0.1),
		"land_off_centre": snappedf((land_x1 - land_x2) * float(dir), 0.1),
		"rest_x1": snappedf(rest_x1, 0.1),
		"rest_x2": snappedf(rest_x2, 0.1),
		"rest_gap": snappedf(rest_gap, 0.1),
		"rest_off_centre": snappedf((rest_x1 - rest_x2) * float(dir), 0.1),
		"defender_moved": snappedf(rest_x2 - takeoff_x2, 0.1),
		"min_gap": snappedf(min_gap, 0.1),
		"max_dx1": snappedf(max_dx1, 0.01),
		"snap_tick": snap_tick,
		"snap_dir": snap_dir,
		"max_dx2": snappedf(max_dx2, 0.01),
		"backward_ticks": backward,
		"push1_max": snappedf(push1, 0.01),
		"push2_max": snappedf(push2, 0.01),
		"push_ticks": push_ticks,
		"left_stage": left_stage,
		"crossed": crossed,
		"far_side": far_side,
		"outcome": outcome,
		"trace": trace,
		"cap": cap,
	}
	summary.append(row)
	if trace:
		tick_rows.append_array(rows)
	return row


func _place(x1: float, x2: float) -> void:
	cmd1.set(&"jump", false)
	cmd1.move_x = 0.0
	cmd2.set(&"jump", false)
	cmd2.move_x = 0.0
	p1.reset_for_round(Vector2(x1, FLOOR_Y))
	p2.reset_for_round(Vector2(x2, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)


func _settle(ticks: int) -> void:
	for i in ticks:
		await physics_frame


# =========================================================================
func _print_axis(title: String, _values: Array, rows: Array, key: String) -> void:
	print("\n%s" % title)
	print("  %-10s %-3s %-8s %-6s %-6s %-7s %-8s %-8s %-7s %-7s" % [
		key, "dir", "crossed", "switch", "land", "travel", "land_off", "rest_off", "snap", "apex"])
	for r in rows:
		print("  %-10.2f %+d   %-8s %-6d %-6d %-7.1f %-8.1f %-8.1f %-7.1f %-7.2f" % [
			float(r[key]), int(r["dir"]), str(r["crossed"]), int(r["side_switch_tick"]),
			int(r["land_tick"]), float(r["land_travel"]), float(r["land_off_centre"]),
			float(r["rest_off_centre"]), float(r["max_dx1"]), float(r["apex_m"])])


func _print_extras(extras: Dictionary) -> void:
	print("\nEXTRA CASES (shipped vs candidate):")
	for tag in extras.keys():
		var bucket: Dictionary = extras[tag]
		print("  [%s] pass %.2f m, forward %.0f px/s" % [
			tag, float(bucket["pass_m"]), float(bucket["fwd"])])
		for case_name in bucket["cases"].keys():
			for r in bucket["cases"][case_name]:
				print("    %-8s %+d  %-19s rest_off %+7.1f  gap %5.1f  push %.1f/%.1f  back %d" % [
					String(case_name), int(r["dir"]), String(r["outcome"]),
					float(r["rest_off_centre"]), float(r["rest_gap"]),
					float(r["push1_max"]), float(r["push2_max"]), int(r["backward_ticks"])])


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	var cols := ["case", "dir", "pass_m", "fwd", "gap_requested", "gap_takeoff", "apex_m",
		"air_ticks", "side_switch_tick", "pass_begin_tick", "pass_end_tick", "pass_end_rel",
		"land_tick", "land_x1", "land_travel", "land_gap", "land_off_centre", "rest_x1",
		"rest_x2", "rest_gap", "rest_off_centre", "defender_moved", "min_gap", "max_dx1",
		"snap_tick", "snap_dir", "max_dx2", "backward_ticks", "push1_max", "push2_max",
		"push_ticks", "left_stage", "crossed", "far_side", "outcome", "trace", "cap"]
	var f := FileAccess.open(CSV_SUMMARY, FileAccess.WRITE)
	if f != null:
		f.store_line(",".join(cols))
		for r in summary:
			var cells: Array = []
			for c in cols:
				cells.append(str(r.get(c, "")))
			f.store_line(",".join(cells))
		f.close()
	var g := FileAccess.open(CSV_TICKS, FileAccess.WRITE)
	if g != null:
		g.store_line("trial,t,x1,x2,gap,rel,sole_m,s1,dx1,dx2,collision")
		for r in tick_rows:
			g.store_line("%s,%d,%.1f,%.1f,%.1f,%d,%.3f,%s,%.2f,%.2f,%s" % [
				String(r["trial"]).replace(",", ";"), int(r["t"]), float(r["x1"]), float(r["x2"]),
				float(r["gap"]), int(r["rel"]), float(r["sole_m"]), String(r["s1"]),
				float(r["dx1"]), float(r["dx2"]), str(r["collision"])])
		g.close()
	report["notes"] = [
		"Air swing is OFF and no attack input is given: these are pure jump-over trials.",
		"Direction is held only during the arc and released on the first grounded tick, so land_* is the landing and rest_* is after the arena's own push separation settles.",
		"crossed = final bodies on the opposite side from takeoff AND a settled gap of at least 60 px.",
		"land_off_centre / rest_off_centre are signed in the jumper's travel direction: positive means PAST the defender's centre.",
		"snap = max_dx1, the largest single-tick displacement of the jumper over the whole trial (takeoff speed included).",
		"push1_max / push2_max are the largest per-tick push the arena's separation applied to P1 / P2.",
		"apex_m and air_ticks are measured from sole height and the first grounded tick.",
	]
	var h := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if h != null:
		h.store_string(JSON.stringify(report, "  "))
		h.close()
	print("\n[wrote] %s, %s, %s" % [CSV_SUMMARY, CSV_TICKS, JSON_PATH])

extends SceneTree
## PART XXVII (2026-12-06) — reproduce the owner's jump-over test on the shipped build.
##
## Run with:
##   godot --headless --path godot --script res://tools/jumpover_matrix.gd
##
## The owner crossed L!ckshot eight times in manual play: seven after L!ckshot had backed up
## until he could not move, one mid-stage. This tool plays exactly those three situations with
## the shipped jump, collision and camera — air swing OFF, no attack input — and records where
## both bodies are, when L!ckshot stops moving, and where Feedback is when airborne pass-through
## ends. It boots the REAL `TestArena.tscn` through `QAMatch` and drives the FSM with the same
## `BaseFighter.Command` a human press produces.
##
## Cases, per direction and per jump speed:
##   parked   L!ckshot stands mid-stage and never moves (dummy AI, frozen).
##   backing  L!ckshot walks away from Feedback from the first tick; the trial records the tick
##            he reaches the movement limit and stops.
##   pinned   L!ckshot starts already on the movement limit.
##
## Speeds: the shipped default (whatever the roster says, 220 px/s) and the Part 3 variant
## (260 px/s), each applied to P1 for that trial only and restored afterwards.
##
## Output: `res://qa/jumpover_matrix.json`.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/jumpover_matrix.json"
const FLOOR_Y := 600.0
const CENTER_X := 640.0
const PX_PER_M := 140.0
const GAPS := [120, 160, 200, 260]
const CASES := ["parked", "backing", "pinned"]
const SPEEDS := [0.0, 260.0]       # 0 = the shipped roster value
const MAX_TICKS := 180

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var report := {"speed_default": 0.0, "pass_height_m": 0.0, "limits_px": [], "trials": [],
	"notes": []}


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
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	p2.command = cmd2
	if arena.sparring != null:
		arena.sparring.set_process(false)
		arena.sparring.set_physics_process(false)
		if arena.sparring.has_method("set_mode"):
			arena.sparring.set_mode(0)          # DUMMY: L!ckshot only moves when this tool says so
	report["speed_default"] = p1.jump_forward_speed
	report["pass_height_m"] = p1.jump_pass_height
	report["limits_px"] = [BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT]

	for dir in [1, -1]:
		for speed_value in SPEEDS:
			for case_value in CASES:
				for gap_value in GAPS:
					var t := await _trial(int(dir), float(speed_value), String(case_value),
						int(gap_value), false)
					report["trials"].append(t)
	# One full trace per direction for the two interesting cases at the failing gap.
	for dir in [1, -1]:
		for case_value in ["parked", "backing", "pinned"]:
			var trace := await _trial(int(dir), 0.0, String(case_value), 160, true)
			report["trials"].append(trace)

	for dir in [1, -1]:
		report["retreat_%s" % ("right" if dir == 1 else "left")] = await _retreat(int(dir))
	_print_table()
	_write()
	await QAMatch.close(self, arena)
	quit(0)


func _print_table() -> void:
	print("\n=== JUMP-OVER REPRODUCTION (air swing off, no attack input) ===")
	print("shipped forward speed %.0f px/s, pass-through height %.2f m, limits %s px" % [
		float(report["speed_default"]), float(report["pass_height_m"]), str(report["limits_px"])])
	for dir in [1, -1]:
		for speed_value in SPEEDS:
			for case_value in CASES:
				var speed := "default" if float(speed_value) == 0.0 else "%.0f" % float(speed_value)
				var line := "%-2s %7s %-8s:" % ["+X" if dir == 1 else "-X", speed, String(case_value)]
				for gap_value in GAPS:
					var t := _find(int(dir), float(speed_value), String(case_value), int(gap_value))
					line += "  %d:%s" % [gap_value, String(t.get("outcome", "?"))]
				print(line)
	print("\nwhere the crossing stops (gap 160, shipped speed):")
	for dir in [1, -1]:
		for case_value in CASES:
			var t := _find(int(dir), 0.0, String(case_value), 160)
			if t.is_empty():
				continue
			print("   %+d %-8s takeoff x1 %.1f x2 %.1f | p2 retreat %.1f px (stop tick %d, wall %s) | pass ends tick %d at x1 %.1f (rel %+d) | rest x1 %.1f crossed %s" % [
				dir, String(case_value), float(t["takeoff_x1"]), float(t["takeoff_x2"]),
				float(t["p2_retreat_px"]), int(t["p2_stop_tick"]), str(t["p2_at_wall"]),
				int(t["pass_end_tick"]), float(t["pass_end_x1"]), int(t["pass_end_rel"]),
				float(t["rest_x1"]), str(t["crossed"])])
	for key in ["retreat_right", "retreat_left"]:
		var r: Dictionary = report.get(key, {})
		if not r.is_empty():
			print("   retreat %-5s: L!ckshot from x %.1f stopped at x %.1f after %d ticks (%.2f s), %.1f px" % [
				key.substr(8), float(r["start_x"]), float(r["stop_x"]), int(r["ticks"]),
				float(r["ticks"]) / 60.0, float(r["travelled_px"])])


func _find(dir: int, speed: float, case_name: String, gap: int) -> Dictionary:
	for t in report["trials"]:
		if int(t["dir"]) == dir and is_equal_approx(float(t["speed"]), speed) \
				and String(t["case"]) == case_name and int(t["gap_requested"]) == gap \
				and not bool(t.get("trace", false)):
			return t
	return {}


# =========================================================================
func _trial(dir: int, speed: float, case_name: String, gap: int, trace: bool) -> Dictionary:
	var base_speed := p1.jump_forward_speed
	if speed > 0.0:
		p1.jump_forward_speed = speed
	# Positions: `dir` > 0 means Feedback travels +X with L!ckshot on his right.
	var x1 := CENTER_X - float(gap) * 0.5
	var x2 := x1 + float(gap)
	if case_name == "pinned":
		# Built for +X, then mirrored below like every other case, so the -X trial really does
		# test the left wall.
		x2 = BaseFighter.STAGE_RIGHT
		x1 = x2 - float(gap)
	if dir < 0:
		# Mirror the whole setup about the stage centre so the left wall is the one tested.
		x1 = 1280.0 - x1
		x2 = 1280.0 - x2
	_place(x1, x2)
	await _settle(6)
	var takeoff_x1 := p1.global_position.x
	var takeoff_x2 := p2.global_position.x
	var takeoff_side := signf(takeoff_x1 - takeoff_x2)
	var wall_x := BaseFighter.STAGE_RIGHT if dir > 0 else BaseFighter.STAGE_LEFT
	# L!ckshot backs away from Feedback from the first tick (the retreat the owner watched).
	if case_name == "backing":
		cmd2.move_x = float(dir)          # away from P1, in the direction P1 is jumping
	# Takeoff: hold the direction and press once, exactly like a player's W with D held.
	cmd1.move_x = float(dir)
	cmd1.set(&"jump", true)
	await physics_frame
	cmd1.set(&"jump", false)
	cmd1.move_x = float(dir)

	var pass_height := p1.jump_pass_height
	var rows: Array = []
	var apex := 0.0
	var side_switch_tick := -1
	var pass_begin_tick := -1
	var pass_end_tick := -1
	var pass_end_x1 := 0.0
	var pass_end_rel := 0
	var land_tick := -1
	var actionable := -1
	var min_gap := 1e9
	var p2_stop_tick := -1
	var p2_stop_x := 0.0
	var last_p2 := p2.global_position.x
	var p2_moved := false
	var ticks := 0
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		apex = maxf(apex, p1.sole_height_m())
		var x1_now := p1.global_position.x
		var x2_now := p2.global_position.x
		min_gap = minf(min_gap, absf(x1_now - x2_now))
		if absf(x2_now - last_p2) > 0.05:
			p2_moved = true
		elif case_name == "backing" and p2_moved and p2_stop_tick < 0:
			p2_stop_tick = ticks
			p2_stop_x = x2_now
			cmd2.move_x = 0.0
		last_p2 = x2_now
		if case_name == "backing" and p2_stop_tick < 0 and is_equal_approx(x2_now, wall_x):
			p2_stop_tick = ticks
			p2_stop_x = x2_now
			cmd2.move_x = 0.0
		if side_switch_tick < 0 and signf(x1_now - x2_now) != takeoff_side:
			side_switch_tick = ticks
		# Airborne pass-through: it BEGINS when the sole first rises above the pass height and
		# ENDS on the descent, the first tick the sole is back at or below it. `pass_end_*`
		# records that re-entry — the moment grounded collision applies again.
		if pass_begin_tick < 0 and p1.state == BaseFighter.State.JUMP \
				and p1.sole_height_m() > pass_height:
			pass_begin_tick = ticks
		if pass_end_tick < 0 and pass_begin_tick > 0 \
				and p1.sole_height_m() <= pass_height:
			pass_end_tick = ticks
			pass_end_x1 = x1_now
			pass_end_rel = int(signf(x1_now - x2_now))
		var row := {
			"t": ticks,
			"x1": snappedf(x1_now, 0.1),
			"x2": snappedf(x2_now, 0.1),
			"gap": snappedf(absf(x1_now - x2_now), 0.1),
			"rel": int(signf(x1_now - x2_now)),
			"sole_m": snappedf(p1.sole_height_m(), 0.003),
			"s1": BaseFighter.STATE_LABEL[p1.state],
			"s2": BaseFighter.STATE_LABEL[p2.state],
			"face1": p1.facing,
			"collision": not (p1.sole_height_m() > pass_height or p2.sole_height_m() > pass_height),
		}
		if trace:
			rows.append(row)
		if land_tick < 0 and ticks > 2 and p1.state != BaseFighter.State.JUMP and p1.is_on_floor():
			land_tick = ticks
		if land_tick > 0 and p1.state == BaseFighter.State.IDLE:
			actionable = ticks
			break
	# `p2_stop_tick` means "the tick his retreat reached the movement limit", so a retreat that
	# was still running when the arc ended reports -1 and the distance he had covered instead.
	var p2_retreat_px := absf(p2.global_position.x - takeoff_x2)
	var p2_at_wall := absf(wall_x - p2.global_position.x) <= 0.6
	if case_name == "backing" and p2_stop_tick < 0 and not p2_at_wall:
		p2_stop_tick = -1
	cmd2.move_x = 0.0
	cmd1.move_x = 0.0
	var crossed := side_switch_tick >= 0
	var rest_x1 := p1.global_position.x
	var rest_x2 := p2.global_position.x
	var outcome := "crossed" if crossed else ("pinned_still_blocked"
		if case_name == "pinned" else "pushbox_block")
	var out := {
		"case": case_name,
		"dir": dir,
		"speed": speed,
		"gap_requested": gap,
		"gap_actual": snappedf(absf(takeoff_x1 - takeoff_x2), 0.1),
		"takeoff_x1": snappedf(takeoff_x1, 0.1),
		"takeoff_x2": snappedf(takeoff_x2, 0.1),
		"apex_m": snappedf(apex, 0.003),
		"p2_stop_tick": p2_stop_tick,
		"p2_stop_x": snappedf(p2_stop_x, 0.1),
		"p2_stop_from_wall_px": snappedf(absf(wall_x - p2_stop_x), 0.1),
		"p2_retreat_px": snappedf(p2_retreat_px, 0.1),
		"p2_at_wall": p2_at_wall,
		"pass_begin_tick": pass_begin_tick,
		"pass_end_tick": pass_end_tick,
		"pass_end_x1": snappedf(pass_end_x1, 0.1),
		"pass_end_rel": pass_end_rel,
		"side_switch_tick": side_switch_tick,
		"land_tick": land_tick,
		"actionable_tick": actionable,
		"min_gap_px": snappedf(min_gap, 0.1),
		"rest_x1": snappedf(rest_x1, 0.1),
		"rest_x2": snappedf(rest_x2, 0.1),
		"rest_gap_px": snappedf(absf(rest_x1 - rest_x2), 0.1),
		"p1_at_wall": absf(wall_x - rest_x1) <= 0.6,
		"crossed": crossed,
		"outcome": outcome,
		"trace": trace,
		"rows": rows,
	}
	p1.jump_forward_speed = base_speed
	return out


## How long L!ckshot's retreat takes and where it ends, with Feedback standing still — the
## number behind the owner's "he backed up until he couldn't move".
func _retreat(dir: int) -> Dictionary:
	var x2 := CENTER_X + 120.0
	var x1 := x2 - 160.0
	if dir < 0:
		x1 = 1280.0 - x1
		x2 = 1280.0 - x2
	_place(x1, x2)
	await _settle(6)
	var start_x := p2.global_position.x
	var wall_x := BaseFighter.STAGE_RIGHT if dir > 0 else BaseFighter.STAGE_LEFT
	cmd2.move_x = float(dir)
	var ticks := 0
	var still := 0
	var last := start_x
	while ticks < 240:
		ticks += 1
		await physics_frame
		var x := p2.global_position.x
		if absf(x - last) < 0.05:
			still += 1
			if still >= 3:
				break
		else:
			still = 0
		last = x
	cmd2.move_x = 0.0
	return {
		"dir": dir,
		"start_x": snappedf(start_x, 0.1),
		"stop_x": snappedf(p2.global_position.x, 0.1),
		"wall_x": wall_x,
		"at_wall": absf(wall_x - p2.global_position.x) <= 0.6,
		"ticks": ticks,
		"travelled_px": snappedf(absf(p2.global_position.x - start_x), 0.1),
	}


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


func _write() -> void:
	report["notes"] = [
		"Air swing is OFF and no attack input is given: these are pure jump-over trials.",
		"`pass_end_tick` is the first tick in JUMP whose sole is at or below jump_pass_height (0.30 m).",
		"`pass_end_rel` is sign(p1.x - p2.x) at that tick: -1 still short of L!ckshot, +1 already past.",
		"`p2_stop_tick` only means something for the `backing` case: the trial holds his retreat input until he reaches the limit.",
		"Rows are per physics tick; the traced trials keep every row.",
	]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("\n[wrote] %s (%.1f KB)" % [JSON_PATH,
		float(FileAccess.get_file_as_bytes(JSON_PATH).size()) / 1024.0])

extends SceneTree
## PART XXVI (2026-12-06) — the feedback jump-in / wake-up cross-up / standing jump-over matrix.
##
## Run with:
##   godot --headless --path godot --script res://tools/crossup_matrix.gd
##
## It boots the REAL `TestArena.tscn` once (round controller off, sparring AI paused), parks
## L!ckshot, drives Feedback through the shipped FSM with the shipped jump numbers, and records
## one row per physics tick. The preview air mic swing (`&airswing=1`) is switched on in-process
## with `BaseFighter.arm_air_swing()` — the same hook the URL arms — so every row below measures
## the code the deployed build runs, not a copy of it.
##
## Nothing here writes a hitbox, damage, hitstun, hitstop, spacing, timing or input binding. The
## only writes are the two things a test needs: where the two bodies stand before a trial, and,
## for the Part 3 variants, ONE jump number on P1 (`jump_pass_height`, `jump_forward_speed` or
## `jump_apex_height`) — always restored afterwards.
##
## Output: `res://qa/crossup_matrix.json` (all 108 matrix summaries, 18 full traces, the Part 0
## baseline and the Part 3 variants) plus a printed summary table.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/crossup_matrix.json"
const FLOOR_Y := 600.0
const CENTER_X := 640.0
const PX_PER_M := 140.0
const GAPS := [80, 120, 160, 200, 260, 320]
const PLACES := ["mid", "jumper_wall", "defender_wall"]
const SCENARIOS := ["front", "wakeup", "over"]
const MAX_TICKS := 160
## Air tick each scenario opens its swing on. The arc's apex is tick 22-23 and the descent runs
## 23-44, so a front jump-in swings at 26; a wake-up wants the blow as L!ckshot stands (the
## knockdown hold is 36 ticks), so 34. The standing jump-over keeps the same 26 so its swing is
## comparable with the front case.
## A 26-tick (apex) swing was measured to pass ABOVE a standing hurtbox: the torso-anchored box
## rides the body's 0.75 m lift, so it only re-enters L!ckshot's 1.16 m standing box below a sole
## height of about 0.58 m (tick 33). All three scenarios therefore swing at 34, which is still in
## the descent and 8-10 ticks before landing.
const SWING_START := {"front": 34, "wakeup": 34, "over": 34}

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var sparring: Node = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var report := {"baseline": {}, "hud": {}, "trials": [], "variants": [], "guard": [], "notes": []}
var _rows := 0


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
	sparring = arena.sparring
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	p2.command = cmd2
	if sparring != null:
		sparring.set_process(false)
		sparring.set_physics_process(false)

	_baseline()
	_hud()
	for scenario_value in SCENARIOS:
		for dir_value in [1, -1]:
			for place_value in PLACES:
				for gap_value in GAPS:
					var scenario := String(scenario_value)
					var place := String(place_value)
					var dir := int(dir_value)
					var keep: bool = dir == 1 and place == "mid"
					var trial := await _trial(scenario, int(gap_value), place, dir, false, keep)
					report["trials"].append(trial)
	print("\n=== MATRIX (P1 Feedback jumping over/into parked L!ckshot) ===")
	for scenario_value in SCENARIOS:
		for place_value in PLACES:
			for dir_value in [1, -1]:
				var scenario := String(scenario_value)
				var place := String(place_value)
				var dir := int(dir_value)
				var line := "%s %s %s:" % [scenario, place, "+X" if dir == 1 else "-X"]
				for gap in GAPS:
					var t := _find(scenario, place, int(dir), int(gap))
					line += "  %d:%s" % [gap, String(t.get("outcome", "?"))]
				print(line)

	await _guard_replay()
	await _variants()
	_write()
	print("\n=== PART 0 BASELINE ===")
	for k in report["baseline"]:
		print("   %s: %s" % [k, str(report["baseline"][k])])
	await QAMatch.close(self, arena)
	quit(0)


# =========================================================================
# Part 0 — live baseline
# =========================================================================
func _baseline() -> void:
	var b: Dictionary = report["baseline"]
	b["jump_apex_m_roster"] = p1.jump_apex_height
	b["jump_air_ticks_roster"] = p1.jump_air_ticks
	b["jump_forward_speed_px_s"] = p1.jump_forward_speed
	b["gravity_px_s2_derived"] = snappedf(p1.gravity, 0.1)
	b["takeoff_speed_px_s"] = snappedf(p1.jump_velocity, 0.1)
	b["jump_pass_height_m"] = p1.jump_pass_height
	b["stand_size_px"] = [p1.stand_size.x, p1.stand_size.y]
	b["stand_size_m"] = [snappedf(p1.stand_size.x / PX_PER_M, 0.001),
		snappedf(p1.stand_size.y / PX_PER_M, 0.001)]
	b["lickshot_stand_size_px"] = [p2.stand_size.x, p2.stand_size.y]
	b["hurt_rect_is_stand_size"] = true     # hurt_rect() returns stand_size unless crouching/drill
	b["body_gap_px"] = arena.BODY_GAP
	b["stage_bounds_px"] = [BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT]
	b["knockdown_hold_ticks"] = BaseFighter.KNOCKDOWN_FALL_TICKS
	b["knockdown_invulnerable"] = true      # receive_strike ignores every hit while KNOCKDOWN
	b["hitstop_ticks"] = {"jab": 4, "strong": 6, "tump": 6, "upper_box": 6}
	# Forward and backward jump: takeoff through the FSM, then measure where it goes.
	var fwd := await _measure_jump(1)
	for k in fwd:
		b["forward_" + k] = fwd[k]
	var back := await _measure_jump(-1)
	for k in back:
		b["back_" + k] = back[k]
	b["jump_apex_m_measured"] = fwd["apex_m"]
	b["jump_apex_px_measured"] = snappedf(float(fwd["apex_m"]) * PX_PER_M, 0.1)
	b["apex_tick"] = fwd["apex_tick"]
	b["takeoff_tick"] = fwd["takeoff_tick"]
	b["airtime_ticks"] = fwd["airtime_ticks"]
	b["landing_recovery_ticks"] = fwd["landing_recovery_ticks"]
	# Camera and framing at neutral, measured live at 1280x720.
	var cam: Camera3D = arena.arena3d.camera
	_place_pair(608.0, 672.0, 1)
	await _settle(40)
	b["camera_dolly_m"] = snappedf(arena.arena3d.camera_distance(), 0.01)
	b["camera_fov_deg"] = snappedf(cam.fov, 0.01)
	b["camera_y_m"] = snappedf(cam.position.y, 0.01)
	b["camera_x_m"] = snappedf(cam.position.x, 0.01)
	var sole_row: float = cam.unproject_position(Vector3(Arena3D.px_to_world_x(p1.global_position.x), 0.0, 0.0)).y
	var crown_row: float = cam.unproject_position(Vector3(Arena3D.px_to_world_x(p1.global_position.x), 1.542, 0.0)).y
	var crown_air: float = cam.unproject_position(Vector3(Arena3D.px_to_world_x(p1.global_position.x), 1.479, 0.0)).y
	b["screen_px_per_m"] = snappedf(absf(crown_row - sole_row) / 1.542, 0.1)
	b["foot_line_row"] = snappedf(sole_row, 0.1)
	b["standing_crown_row"] = snappedf(crown_row, 0.1)
	b["standing_sole_row"] = snappedf(sole_row, 0.1)
	b["standing_figure_px"] = snappedf(absf(sole_row - crown_row), 0.1)
	b["airborne_drawing_px"] = snappedf(absf(sole_row - crown_air), 0.1)
	b["jump_lock_active"] = arena.arena3d.jump_lock_active()


## One jump, measured from the press to the first actionable grounded tick. `dir` +1 is a
## forward moving jump, -1 a backward one; the opponent stands 320 px away so nothing touches.
## Each call boots its OWN arena: a shared arena carried the previous arc's landing state into
## the next measurement (measured once, and the two arcs came out identical), and one clean boot
## per arc is the cheapest way to make the number trustworthy.
func _measure_jump(dir: int) -> Dictionary:
	var local = await QAMatch.boot(self, &"feedback", &"lickshot", 0, false)
	if local == null:
		return {}
	var l1: BaseFighter = local.p1
	var l2: BaseFighter = local.p2
	l1.use_local_input = false
	l2.use_local_input = false
	if local.sparring != null:
		local.sparring.set_process(false)
		local.sparring.set_physics_process(false)
	var lcmd := BaseFighter.Command.new()
	l1.command = lcmd
	l2.command = BaseFighter.Command.new()
	l1.reset_for_round(Vector2(640.0, 600.0))
	l2.reset_for_round(Vector2(960.0, 600.0))
	l1.velocity = Vector2.ZERO
	for i in 20:
		await physics_frame
	var start_x := l1.global_position.x
	lcmd.move_x = float(dir)
	lcmd.set(&"jump", true)
	await physics_frame
	lcmd.set(&"jump", false)
	lcmd.move_x = 0.0
	var apex_m := 0.0
	var apex_tick := 0
	var first_air := -1
	var land_tick := -1
	var actionable := -1
	var landing_x := start_x
	var samples := {}
	var ticks := 0
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		if first_air < 0 and l1.sole_height_m() > 0.005:
			first_air = ticks
		if l1.sole_height_m() > apex_m:
			apex_m = l1.sole_height_m()
			apex_tick = ticks
		if ticks in [1, 2, 3, 4, 5, 12, 20, 28, 36, 42] and l1.state == BaseFighter.State.JUMP:
			samples[str(ticks)] = [snappedf(l1.velocity.x, 0.1), snappedf(l1.global_position.x, 0.1)]
		if land_tick < 0 and ticks > 2 and l1.state != BaseFighter.State.JUMP and l1.is_on_floor():
			land_tick = ticks
			landing_x = l1.global_position.x
		if land_tick > 0 and l1.state == BaseFighter.State.IDLE:
			actionable = ticks
			break
	await QAMatch.close(self, local)
	return {
		"start_x": snappedf(start_x, 0.1),
		"apex_m": snappedf(apex_m, 0.003),
		"apex_tick": apex_tick,
		"takeoff_tick": first_air,
		"airtime_ticks": land_tick,
		"landing_recovery_ticks": actionable - land_tick if actionable > 0 else -1,
		"travel_px": snappedf(absf(landing_x - start_x), 0.1),
		"travel_signed_px": snappedf(landing_x - start_x, 0.1),
		"speed_px_s": snappedf(absf(landing_x - start_x) / maxf(float(land_tick) / 60.0, 0.001), 0.1),
		"velocity_x_samples": samples,
	}


func _hud() -> void:
	## The HUD's own rectangles at 1280x720, read from the layout source of truth rather than
	## from a screenshot: `TestHud.bar_rect()` / `bottom_layout()` are the same functions `_draw`
	## uses, and the timer / AI panel / pip rectangles are their documented call-site constants.
	var hud = load("res://scripts/ui/TestHud.gd").new()
	var bar_l: Rect2 = hud.bar_rect(1280.0, false)
	var bar_r: Rect2 = hud.bar_rect(1280.0, true)
	var name_l: Rect2 = hud.name_rect(bar_l)
	var bottom: Dictionary = hud.bottom_layout(Vector2(1280.0, 720.0))
	hud.free()
	var out := {
		"canvas": [1280, 720],
		"timer": [560.0, 14.0, 160.0, 66.0],
		"ai_panel": [464.0, 66.0, 352.0, 50.0],
		"side_markers_band": [22.0, 132.0, 1236.0, 16.0],
		"meter_left": [bar_l.position.x, bar_l.position.y, bar_l.size.x, bar_l.size.y],
		"meter_right": [bar_r.position.x, bar_r.position.y, bar_r.size.x, bar_r.size.y],
		"name_band": [name_l.position.x, name_l.position.y, name_l.size.x, name_l.size.y],
		"key_bar": [bottom["bar"].position.x, bottom["bar"].position.y,
			bottom["bar"].size.x, bottom["bar"].size.y],
	}
	report["hud"] = out
	print("\n=== HUD RECTANGLES AT 1280x720 (from the layout source of truth) ===")
	print("   timer bottom %.0f (screenshot estimate 77)" % (float(out["timer"][1]) + float(out["timer"][3])))
	print("   AI panel bottom %.0f (estimate 113)" % (float(out["ai_panel"][1]) + float(out["ai_panel"][3])))
	print("   side markers rows %.0f-%.0f (estimate 145-150)" % [out["side_markers_band"][1],
		float(out["side_markers_band"][1]) + float(out["side_markers_band"][3])])
	print("   meters %.0f-%.0f, key bar top %.0f" % [bar_l.position.y,
		bar_l.position.y + bar_l.size.y, bottom["bar"].position.y])


# =========================================================================
# Trials
# =========================================================================
func _trial(scenario: String, gap: int, place: String, dir: int, guard: bool,
		keep_trace: bool) -> Dictionary:
	var pos: Array = _pair_positions(gap, place, dir)
	_place_pair(float(pos[0]), float(pos[1]), dir)
	if scenario == "wakeup":
		# Reproducible knockdown: the SAME legal transition a strike uses (IDLE -> KNOCKDOWN),
		# with no damage and no state assigned behind the FSM's back.
		p2.change_state(BaseFighter.State.KNOCKDOWN)
		p2.state_frame = 0
	cmd2.guard = guard
	await _settle(4)
	p1.arm_air_swing()
	p1.qa_aw_start = int(SWING_START[scenario])
	p1.qa_aw_active = 4
	var takeoff_x := p1.global_position.x
	var takeoff_other_x := p2.global_position.x
	var takeoff_side := signf(takeoff_x - p2.global_position.x)
	var health_before := p2.health
	var facing_takeoff := p1.facing
	var rows: Array = []
	var apex := 0.0
	var side_switch_tick := -1
	var first_overlap_tick := -1
	var hit_tick := -1
	var hit_side := 0
	var land_tick := -1
	var actionable := -1
	var min_gap := 1e9
	var min_crown_row := 1e9
	var wall_touch := false
	var facing_changed_air := false
	var stun_left_at_actionable := -1
	var hits := 0
	var blocked := false
	var parried := false
	await _takeoff(dir)
	var ticks := 0
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		apex = maxf(apex, p1.sole_height_m())
		min_gap = minf(min_gap, absf(p1.global_position.x - p2.global_position.x))
		if p1.global_position.x <= BaseFighter.STAGE_LEFT + 0.6 \
				or p1.global_position.x >= BaseFighter.STAGE_RIGHT - 0.6:
			wall_touch = true
		if p1.state == BaseFighter.State.JUMP and p1.facing != facing_takeoff:
			facing_changed_air = true
		if side_switch_tick < 0 and signf(p1.global_position.x - p2.global_position.x) != takeoff_side:
			side_switch_tick = ticks
		var swing := p1.air_swing_rect()
		var pull := 0.0
		if swing.size.x > 0.0:
			pull = swing.intersection(p2.hurt_rect()).get_area()
		if first_overlap_tick < 0 and pull > 0.0:
			first_overlap_tick = ticks
			hit_side = int(signf(p1.global_position.x - p2.global_position.x))
		if hit_tick < 0 and p2.health < health_before:
			hit_tick = ticks
		if p2.state == BaseFighter.State.HITSTUN and bool(p2._stun_is_block):
			blocked = true
		if int(p2._parry_flash_ticks) > 0:
			parried = true
		if p2.state == BaseFighter.State.HITSTUN:
			hits = maxi(hits, 1)
		if land_tick < 0 and ticks > 2 and p1.state != BaseFighter.State.JUMP and p1.is_on_floor():
			land_tick = ticks
		var row := _row(ticks)
		min_crown_row = minf(min_crown_row, float(row["crown_row"]))
		if keep_trace:
			rows.append(row)
		if land_tick > 0 and p1.state == BaseFighter.State.IDLE:
			actionable = ticks
			if p2.state == BaseFighter.State.HITSTUN:
				stun_left_at_actionable = maxi(0, int(p2._stun_frames) - p2.state_frame)
			if not keep_trace:
				rows.append(row)          # one settle row so a strip ends on the sand
			break
	var crossed := side_switch_tick >= 0
	var outcome := _outcome(crossed, hit_tick, hit_side, int(takeoff_side), blocked, parried,
		wall_touch, scenario, gap)
	var t := {
		"scenario": scenario,
		"place": place,
		"dir": dir,
		"gap_requested": gap,
		"gap_actual": snappedf(absf(takeoff_x - takeoff_other_x), 0.1),
		"outcome": outcome,
		"crossed": crossed,
		"side_switch_tick": side_switch_tick,
		"hit_tick": hit_tick,
		"hit_side": hit_side,
		"hit": hit_tick > 0,
		"blocked": blocked,
		"parried": parried,
		"apex_m": snappedf(apex, 0.003),
		"land_tick": land_tick,
		"actionable_tick": actionable,
		"hitstun_left_at_actionable": stun_left_at_actionable,
		"min_gap_px": snappedf(min_gap, 0.1),
		"rest_gap_px": snappedf(absf(p1.global_position.x - p2.global_position.x), 0.1),
		"rest_x1": snappedf(p1.global_position.x, 0.1),
		"rest_x2": snappedf(p2.global_position.x, 0.1),
		"facing_takeoff": facing_takeoff,
		"facing_landing": p1.facing,
		"facing_changed_in_air": facing_changed_air,
		"min_crown_row": snappedf(min_crown_row, 0.1) if min_crown_row < 1e8 else -1.0,
		"wall_touched": wall_touch,
		"swing_hits": hits,
		"first_overlap_tick": first_overlap_tick,
		"rows": rows if keep_trace else [],
	}
	return t


func _row(tick: int) -> Dictionary:
	var cam: Camera3D = arena.arena3d.camera
	var swing := p1.air_swing_rect()
	var pull := 0.0
	if swing.size.x > 0.0:
		pull = swing.intersection(p2.hurt_rect()).get_area()
	var wp: Vector3 = Arena3D.px_to_world(p1.global_position)
	var height := 1.479 if p1.state == BaseFighter.State.JUMP else 1.542
	var row := {
		"t": tick,
		"x1": snappedf(p1.global_position.x, 0.1),
		"x2": snappedf(p2.global_position.x, 0.1),
		"gap": snappedf(absf(p1.global_position.x - p2.global_position.x), 0.1),
		"rel": int(signf(p1.global_position.x - p2.global_position.x)),
		"sole_m": snappedf(p1.sole_height_m(), 0.003),
		"sole_row": snappedf(cam.unproject_position(wp).y, 0.1),
		"crown_row": snappedf(cam.unproject_position(Vector3(wp.x, wp.y + height, 0.0)).y, 0.1),
		"face1": p1.facing,
		"face2": p2.facing,
		"s1": BaseFighter.STATE_LABEL[p1.state],
		"s2": BaseFighter.STATE_LABEL[p2.state],
		"swing": swing.size.x > 0.0,
		"swing_x": snappedf(swing.position.x, 0.1) if swing.size.x > 0.0 else 0.0,
		"swing_w": swing.size.x,
		"overlap_px2": snappedf(pull, 1.0),
	}
	return row


func _outcome(crossed: bool, hit_tick: int, hit_side: int, takeoff_side: int, blocked: bool,
		parried: bool, wall_touch: bool, scenario: String, _gap: int) -> String:
	if hit_tick > 0 and blocked:
		return "blocked"
	if parried:
		return "parried"
	if hit_tick > 0:
		if hit_side == int(takeoff_side):
			return "front_hit"
		return "far_side_hit"
	if crossed:
		return "crossed_whiff"
	if wall_touch:
		return "wall_fail"
	if scenario == "over":
		return "pushbox_block"
	return "whiff"


func _pair_positions(gap: int, place: String, dir: int) -> Array:
	var x1 := 0.0
	var x2 := 0.0
	match place:
		"mid":
			x1 = CENTER_X - float(gap) * 0.5
			x2 = x1 + float(gap)
		"jumper_wall":
			x1 = BaseFighter.STAGE_LEFT
			x2 = x1 + float(gap)
		_:
			x2 = BaseFighter.STAGE_RIGHT
			x1 = x2 - float(gap)
	if dir < 0:
		x1 = 1280.0 - x1
		x2 = 1280.0 - x2
	return [x1, x2]


func _place_pair(x1: float, x2: float, dir: int) -> void:
	cmd1.set(&"jump", false)
	cmd1.move_x = 0.0
	cmd1.guard = false
	cmd2.set(&"jump", false)
	cmd2.move_x = 0.0
	cmd2.guard = false
	p1.reset_for_round(Vector2(x1, FLOOR_Y))
	p2.reset_for_round(Vector2(x2, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	# `dir` only names which way the test intends to travel; the facing comes from the bodies.


func _settle(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _takeoff(dir: int) -> void:
	cmd1.move_x = float(dir)
	cmd1.set(&"jump", true)
	await physics_frame
	cmd1.set(&"jump", false)
	cmd1.move_x = 0.0


# =========================================================================
# The cross-up guard replay: same setup twice, guard applied BEFORE the first impact tick
# =========================================================================
func _guard_replay() -> void:
	print("\n=== CROSS-UP GUARD REPLAY (identical setup, guard before the first impact tick) ===")
	# Three arms: no guard; S held (the shipped rule, parry window live); S held with the beat
	# service detached, so `_parry_window_open()` cannot fire and the plain block is the reading.
	for arm in [["no_guard", false, false], ["guard", true, false], ["guard_no_beat", true, true]]:
		var label := String(arm[0])
		if bool(arm[2]):
			p2.beat_service = null
		var t := await _trial("wakeup", 120, "mid", 1, bool(arm[1]), label == "guard_no_beat")
		p2.beat_service = arena.beat
		t["arm"] = label
		t["guard_held"] = bool(arm[1])
		report["guard"].append(t)
		print("   %-13s outcome %-16s hit %-5s blocked %-5s parried %-5s crossed %s  hit side %+d" % [
			label, String(t["outcome"]), str(t["hit"]), str(t["blocked"]), str(t["parried"]),
			str(t["crossed"]), int(t["hit_side"])])


# =========================================================================
# Part 3 — one variable at a time
# =========================================================================
func _variants() -> void:
	print("\n=== PART 3 VARIANTS (each default OFF; the shipped jump is restored after) ===")
	var pass_base := p1.jump_pass_height
	var fwd_base := p1.jump_forward_speed
	var apex_base := p1.jump_apex_height
	# V1: pass-through removed. Does the pushbox stop the crossing?
	p1.jump_pass_height = 9.9      # no body is ever this high: the pass rule is OFF, not free
	for gap in [80, 120, 160, 200]:
		var t := await _trial("over", int(gap), "mid", 1, false, false)
		t["variant"] = "V1 pass-through OFF (jump_pass_height 0.0)"
		report["variants"].append(t)
		print("   V1 pass OFF gap %3d: %-15s crossed %-5s min gap %.1f" % [
			gap, String(t["outcome"]), str(t["crossed"]), float(t["min_gap_px"])])
	p1.jump_pass_height = pass_base
	# V2: forward speed alone, at the gaps the shipped arc cannot cross.
	for speed in [240.0, 245.0, 250.0, 255.0, 260.0, 300.0, 340.0]:
		p1.jump_forward_speed = speed
		var line := "   V2 forward %.0f px/s:" % speed
		for gap in [160, 200, 260]:
			var t := await _trial("over", int(gap), "mid", 1, false, false)
			t["variant"] = "V2 jump_forward_speed %.0f" % speed
			report["variants"].append(t)
			line += "  %d:%s(rest gap %.0f)" % [gap, String(t["outcome"]), float(t["rest_gap_px"])]
		print(line)
	p1.jump_forward_speed = fwd_base
	# V3: clearance alone, in +0.10 m steps, only if V1/V2 left a gap that needs it.
	for apex_m in [0.85, 0.95]:
		p1.jump_apex_height = apex_m
		p1._apply_jump_arc()
		var t := await _trial("over", 160, "mid", 1, false, false)
		t["variant"] = "V3 jump_apex_height %.2f" % apex_m
		report["variants"].append(t)
		print("   V3 apex %.2f m, gap 160: %-15s apex reached %.3f m, crossed %s" % [
			apex_m, String(t["outcome"]), float(t["apex_m"]), str(t["crossed"])])
	p1.jump_apex_height = apex_base
	p1._apply_jump_arc()
	print("   restored: pass %.2f m, forward %.0f px/s, apex %.2f m" % [
		p1.jump_pass_height, p1.jump_forward_speed, p1.jump_apex_height])


# =========================================================================
func _find(scenario: String, place: String, dir: int, gap: int) -> Dictionary:
	for t in report["trials"]:
		if String(t["scenario"]) == scenario and String(t["place"]) == place \
				and int(t["dir"]) == dir and int(t["gap_requested"]) == gap:
			return t
	return {}


func _write() -> void:
	report["notes"] = [
		"Rows are per physics tick from takeoff to the first actionable grounded tick.",
		"sole_row / crown_row are live camera unprojections at 1280x720.",
		"crown uses the airborne drawing (1.479 m) while in JUMP, the standing figure (1.542 m) otherwise.",
		"The swing box is anchored to the torso: offset (34,-118) px from the feet origin, size 96x46.",
		"Swing damage/hitstun are TEMP values from J (8 / 14 ticks); knockback is zero.",
	]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("\n[wrote] %s (%.1f KB)" % [JSON_PATH, float(FileAccess.get_file_as_bytes(JSON_PATH).size()) / 1024.0])

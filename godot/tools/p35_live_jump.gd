extends SceneTree
## PART XXXV A1 (2026-12-08) — the jump-over against the LIVE L!ckshot AI.
##
## The PART XXXIV sweep asked a PARKED dummy. The owner then played the deployed build and
## reported that `&jump_fwd=250` "still didn't reliably clear L!ckshot in a regular match".
## This tool boots the real `TestArena.tscn` with the sparring controller running the shipped
## default mode (1, Counter-Puncher) and jumps at him, so every trial is played against the
## opponent a real match actually has.
##
## It writes no combat value: the only three things it sets are `jump_pass_height`,
## `jump_forward_speed` and `jump_apex_height` through the arena's own
## `qa_set_jump_overrides()` — the same knobs `&jump_pass=`, `&jump_fwd=` and `&jumpapex=` drive.
##
## Modes (`--mode=` after the `--`):
##   sweep    requested gap 60..260 in 20 px steps, both directions, N trials each, LIVE AI.
##   apex     the same subset at the shipped arc vs apex +0.10 m vs +0.20 m (attempt 2).
##   regular  a real round (RoundController on), repeated deliberate jumps, HUD/camera read-out.
##   explain  per-tick rows for the 160 px live case at 220 and 250 px/s, next to the parked case.
##
## Run (headless, from the `godot` directory):
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . \
##       --script res://tools/p35_live_jump.gd -- --mode=sweep --trials=30

const QAMatch := preload("res://tools/qa_match.gd")
const HudRef := preload("res://scripts/ui/TestHud.gd")
const OUT_DIR := "res://qa/p35-jump"
var out_dir := OUT_DIR

const CENTER_PX := 640.0
const FLOOR_Y := 600.0
const MAX_TICKS := 150
const SETTLE := 6
const SETTLE_AFTER_LAND := 24
const GAP_SWEEP := [60.0, 80.0, 100.0, 120.0, 140.0, 160.0, 180.0, 200.0, 220.0, 240.0, 260.0]
const APEX_SWEEP := [0.75, 0.85, 0.95]
const SHIPPED_PASS := 0.30
const SHIPPED_FWD := 220.0

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var mode := "sweep"
var trials := 30
var ai_mode := 1
var seed_value := 20261208
var forced_apex := 0.0
var forced_fwd := 0.0
var forced_pass := 0.30
var parked := false
var cross_guard := false
var cross_hold := false
var cross_latch := false
var gap_filter: Array = []
var trace_gap := -1.0
var tag := ""
var rows: Array = []
var tick_rows: Array = []
var report := {"mode": "", "ai_mode": 1, "trials": 0, "rows": [], "summary": {}, "notes": []}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var text := String(arg)
		if text.begins_with("--mode="):
			mode = text.substr(7)
		elif text.begins_with("--trials="):
			trials = maxi(1, int(text.substr(9)))
		elif text.begins_with("--ai="):
			ai_mode = int(text.substr(5))
		elif text.begins_with("--seed="):
			seed_value = int(text.substr(7))
		elif text.begins_with("--apex="):
			forced_apex = float(text.substr(7))
		elif text.begins_with("--fwd="):
			forced_fwd = float(text.substr(6))
		elif text.begins_with("--pass="):
			forced_pass = float(text.substr(7))
		elif text.begins_with("--gaps="):
			for part in text.substr(7).split(","):
				if String(part).strip_edges() != "":
					gap_filter.append(float(part))
		elif text.begins_with("--trace-gap="):
			trace_gap = float(text.substr(12))
		elif text == "--cross":
			cross_guard = true
			cross_hold = true
			cross_latch = true
		elif text == "--hold":
			cross_guard = true
			cross_hold = true
		elif text == "--latch":
			cross_guard = true
			cross_latch = true
		elif text.begins_with("--tag="):
			tag = text.substr(6)
		elif text.begins_with("--out="):
			out_dir = text.substr(6)
		elif text == "--parked":
			parked = true
	_run()


func _run() -> void:
	var live_ai := 0 if parked else ai_mode
	arena = await QAMatch.boot(self, &"feedback", &"lickshot", live_ai, mode == "regular")
	if arena == null:
		print("FAIL: no arena")
		quit(1)
		return
	p1 = arena.p1
	p2 = arena.p2
	arena.fighter_2d = true
	arena.qa_set_jump_cross_parts(cross_hold, cross_latch)
	var swing = arena.get("air_swing")
	if swing != null and swing is Node:
		(swing as Node).set_physics_process(false)
		(swing as Node).set_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	# `--parked` turns the sparring controller off entirely (the PART XXXIV situation);
	# otherwise it keeps ticking and owns P2's command exactly as it does in a real match.
	if parked:
		p2.command = cmd2
		if arena.sparring != null:
			arena.sparring.set_process(false)
			arena.sparring.set_physics_process(false)
			arena.sparring.set_mode(0)
	elif arena.sparring != null and arena.sparring.brain != null:
		arena.sparring.decision_seed = seed_value
		arena.sparring.brain.setup(arena.sparring.profile, seed_value)

	print("\n=== PART XXXV A1 — LIVE JUMP-OVER (%s) ===" % mode)
	print("AI mode %d (%s), parked=%s, jump_cross hold=%s latch=%s, trials/gap/dir=%d, seed=%d" % [
		live_ai, "off" if parked else String(arena.sparring.mode_name()), str(parked),
		str(cross_hold), str(cross_latch), trials, seed_value])
	var boot: Dictionary = arena.qa_jump_state()
	print("boot arc: apex %.3f m, air %d ticks, forward %.1f px/s, pass %.3f m, gravity %.0f, v0 %.0f" % [
		float(boot["apex_m"]), int(boot["air_ticks"]), float(boot["forward_speed"]),
		float(boot["pass_height_m"]), float(boot["gravity"]), p1.jump_velocity])

	match mode:
		"regular":
			await _regular()
		"explain":
			await _explain()
		"apex":
			await _apex()
		_:
			await _sweep()

	report["mode"] = mode
	report["ai_mode"] = live_ai
	report["parked"] = parked
	report["trials"] = rows.size()
	report["rows"] = rows
	report["summary"] = _summarise(rows)
	_write()
	await QAMatch.close(self, arena)
	quit(0)


# =========================================================================
# sweep — 60..260 px, both directions, live AI
# =========================================================================
func _sweep() -> void:
	var pass_m := forced_pass if forced_pass > 0.0 else SHIPPED_PASS
	for fwd in ([forced_fwd] if forced_fwd > 0.0 else [SHIPPED_FWD, 250.0, 282.0]):
		var apex := forced_apex if forced_apex > 0.0 else 0.0
		print("\n--- forward %.0f px/s, pass %.2f m, apex %s ---" % [
			fwd, pass_m, ("shipped" if apex <= 0.0 else "%.2f m" % apex)])
		for gap in (gap_filter if not gap_filter.is_empty() else GAP_SWEEP):
			for dir in [1, -1]:
				var bucket: Array = []
				for i in trials:
					_settle_seed(i)
					var tr := trace_gap > 0.0 and is_equal_approx(float(gap), trace_gap)
					var r := await _trial(int(dir), pass_m, float(fwd), float(gap), apex, tr)
					bucket.append(r)
				_print_gap_line(float(gap), int(dir), bucket, fwd)


func _apex() -> void:
	print("\n--- attempt 2: apex, forward speed and airtime held at the shipped values ---")
	for apex in APEX_SWEEP:
		for gap in [100.0, 140.0, 160.0, 200.0, 240.0]:
			for dir in [1, -1]:
				var bucket: Array = []
				for i in trials:
					_settle_seed(i)
					var r := await _trial(int(dir), SHIPPED_PASS, SHIPPED_FWD, float(gap), apex, false)
					bucket.append(r)
				_print_gap_line(float(gap), int(dir), bucket, SHIPPED_FWD, apex)


# =========================================================================
# regular — a real round, repeated deliberate jumps, camera/HUD read-out
# =========================================================================
func _regular() -> void:
	# Wait for FIGHTING: the 60 s clock only runs there, and the announce must not be jumped in.
	var rc = arena.get_node_or_null("RoundController")
	var guard := 0
	while rc != null and int(rc.phase) != 2 and guard < 600:
		guard += 1
		await physics_frame
	print("round phase %s, clock %.2f s, mode %s" % [
		str(rc.phase) if rc != null else "none", float(rc.clock) if rc != null else -1.0,
		arena.sparring.mode_name() if arena.sparring != null else "off"])
	arena.qa_set_jump_trace(true)
	arena.qa_set_jump_overrides(SHIPPED_PASS, 220.0, 0.0)
	var hud: Dictionary = _hud_snapshot()
	print("HUD rects: P1 bar %s name %s · P2 bar %s name %s · clock %s" % [
		str(hud["bar1"]), str(hud["name1"]), str(hud["bar2"]), str(hud["name2"]),
		str(hud["clock"])])
	for i in 8:
		_place(CENTER_PX - 80.0, CENTER_PX + 80.0)
		await _settle(SETTLE)
		await _jump(1, SHIPPED_PASS, 220.0, 0.0, true)
		await _settle(40)          # let the AI take its turn back before the next jump
	var after: Dictionary = _hud_snapshot()
	print("HUD after 8 jumps: P1 bar %s · clock %s (camera x %.3f, fov %.1f)" % [
		str(after["bar1"]), str(after["clock"]), arena.arena3d.camera.position.x,
		arena.arena3d.camera.fov])


# =========================================================================
# explain — per-tick rows, live vs parked, 160 px, 220 and 250 px/s
# =========================================================================
func _explain() -> void:
	for gap in (gap_filter if not gap_filter.is_empty() else [160.0]):
		for fwd in ([forced_fwd] if forced_fwd > 0.0 else [220.0, 250.0]):
			for live in [true, false]:
				# The parked half disables the sparring controller for this one trial and puts it back.
				if not live:
					parked = true
					arena.sparring.set_process(false)
					arena.sparring.set_physics_process(false)
					arena.sparring.set_mode(0)
					p2.command = cmd2
				var r := await _trial(1, forced_pass, fwd, float(gap), forced_apex, true)
				print("  explain gap %.0f %s fwd %.0f: gap0 %.1f apex %.2f pass %d..%d switch %d land %s gap %.1f def_moved %.1f out %s" % [
					gap, "live" if live else "parked", fwd, float(r["gap_takeoff"]),
					float(r["apex"]), int(r["pass_in"]), int(r["pass_out"]),
					int(r["switch"]), String(r["land_side"]), float(r["land_gap"]),
					float(r["defender_moved"]), String(r["outcome"])])
				if not live:
					parked = false
					arena.sparring.set_process(true)
					arena.sparring.set_physics_process(true)
					arena.sparring.set_mode(1)
					arena.sparring.brain.reset_for_round()


# =========================================================================
func _settle_seed(i: int) -> void:
	if parked or arena.sparring == null or arena.sparring.brain == null:
		return
	arena.sparring.decision_seed = seed_value + i * 7919
	arena.sparring.brain.setup(arena.sparring.profile, arena.sparring.decision_seed)
	arena.sparring.brain.reset_for_round()


func _trial(dir: int, pass_m: float, fwd: float, gap: float, apex: float,
		trace: bool) -> Dictionary:
	var row := await _jump(dir, pass_m, fwd, apex, trace, gap)
	return row


## Place, settle, jump, follow the arc, settle, and report. Returns one row.
func _jump(dir: int, pass_m: float, fwd: float, apex: float, trace: bool,
		gap: float = 160.0) -> Dictionary:
	arena.qa_set_jump_overrides(pass_m, fwd, apex)
	if arena.sparring != null and not parked:
		arena.sparring.brain.reset_for_round()
	var dbg_start: int = arena.landing_debug.size()
	arena.landing_debug_on = true

	var x1 := CENTER_PX - gap * 0.5
	var x2 := CENTER_PX + gap * 0.5
	if dir < 0:
		x1 = 1280.0 - x1
		x2 = 1280.0 - x2
	_place(x1, x2)
	await _settle(SETTLE)

	var takeoff_x1 := p1.global_position.x
	var takeoff_x2 := p2.global_position.x
	var side0 := signf(takeoff_x1 - takeoff_x2)
	var gap0 := absf(takeoff_x1 - takeoff_x2)
	# The defender's own drift while the player is still settling: the behaviour class.
	var pre_move := takeoff_x2 - x2

	cmd1.move_x = float(dir)
	cmd1.set(&"jump", true)
	await physics_frame
	cmd1.set(&"jump", false)

	var pass_height := p1.jump_pass_height
	var ticks := 0
	var apex_m := 0.0
	var switch_tick := -1
	var pass_in := -1
	var pass_out := -1
	var land_tick := -1
	var land_x1 := 0.0
	var land_x2 := 0.0
	var land_gap := 0.0
	var max_dx1 := 0.0
	var max_dx2 := 0.0
	var p2_attacking := false
	var p2_attack_tick := -1
	var hit := false
	var local_rows: Array = []
	var last_x1 := takeoff_x1
	var last_x2 := takeoff_x2
	var min_gap := 1e9
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		var x1n := p1.global_position.x
		var x2n := p2.global_position.x
		var dx1 := x1n - last_x1
		var dx2 := x2n - last_x2
		max_dx1 = maxf(max_dx1, absf(dx1))
		max_dx2 = maxf(max_dx2, absf(dx2))
		min_gap = minf(min_gap, absf(x1n - x2n))
		apex_m = maxf(apex_m, p1.sole_height_m())
		if switch_tick < 0 and signf(x1n - x2n) != side0:
			switch_tick = ticks
		if pass_in < 0 and p1.state == BaseFighter.State.JUMP \
				and p1.sole_height_m() > pass_height:
			pass_in = ticks
		if pass_out < 0 and pass_in > 0 and p1.sole_height_m() <= pass_height:
			pass_out = ticks
		if p2.state in [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE] \
				and not p2_attacking:
			p2_attacking = true
			p2_attack_tick = ticks
		if p1.state in [BaseFighter.State.HITSTUN, BaseFighter.State.KNOCKDOWN]:
			hit = true
		if land_tick < 0 and ticks > 2 and p1.state != BaseFighter.State.JUMP \
				and p1.is_on_floor():
			land_tick = ticks
			land_x1 = x1n
			land_x2 = x2n
			land_gap = absf(x1n - x2n)
			cmd1.move_x = 0.0
		if trace:
			local_rows.append({
				"trial": "g%.0f fwd%.0f %s" % [gap, fwd, "live" if not parked else "parked"],
				"t": ticks,
				"x1": snappedf(x1n, 0.1), "x2": snappedf(x2n, 0.1),
				"gap": snappedf(absf(x1n - x2n), 0.1),
				"sole": snappedf(p1.sole_height_m(), 0.003),
				"s1": BaseFighter.STATE_LABEL[p1.state],
				"s2": BaseFighter.STATE_LABEL[p2.state],
				"dx1": snappedf(dx1, 0.01), "dx2": snappedf(dx2, 0.01),
				"immune": p1.sole_height_m() > pass_height,
				"gflag": bool(arena.get("_jump_cross_hold")),
				"gblock": p2.jump_passed_over,
				"pmv": snappedf(p2.command.move_x, 0.01),
			})
		last_x1 = x1n
		last_x2 = x2n
		if land_tick > 0 and ticks - land_tick >= SETTLE_AFTER_LAND:
			break
	if land_tick < 0:
		land_tick = ticks

	cmd1.move_x = 0.0
	var rest_x1 := last_x1
	var rest_x2 := last_x2
	var rest_gap := absf(rest_x1 - rest_x2)
	var land_side := "far" if signf(land_x1 - land_x2) != side0 else "near"
	var rest_side := "far" if signf(rest_x1 - rest_x2) != side0 else "near"

	var push1 := 0.0
	var push2 := 0.0
	var push_ticks := 0
	for d in arena.landing_debug.slice(dbg_start):
		var m1 := absf(float(d.get("move1", 0.0)))
		var m2 := absf(float(d.get("move2", 0.0)))
		if m1 > 0.05 or m2 > 0.05:
			push_ticks += 1
		push1 = maxf(push1, m1)
		push2 = maxf(push2, m2)

	var crossed := rest_side == "far" and rest_gap >= 60.0 and land_tick > 0
	var outcome := "crossed"
	if hit:
		outcome = "interrupted"
	elif not crossed:
		if land_side == "far" and land_gap >= 60.0:
			outcome = "pushed_back"
		elif land_gap < 60.0:
			outcome = "landed_overlapping"
		else:
			outcome = "blocked_short"

	# Positive `closing` means the defender moved TOWARD Feedback, whichever side he started on.
	var closing := -pre_move * float(dir)
	var behaviour := "standing"
	if closing > 8.0:
		behaviour = "approaching"
	elif closing < -8.0:
		behaviour = "retreating"
	if p2_attacking:
		behaviour += "+attacking"

	var row := {
		"dir": dir,
		"gap_requested": gap,
		"gap_takeoff": snappedf(gap0, 0.1),
		"pass_m": pass_m,
		"fwd": fwd,
		"apex_cfg": apex,
		"apex": snappedf(apex_m, 0.003),
		"pass_in": pass_in,
		"pass_out": pass_out,
		"pass_ticks": maxi(0, pass_out - pass_in),
		"switch": switch_tick,
		"land_tick": land_tick,
		"land_side": land_side,
		"land_gap": snappedf(land_gap, 0.1),
		"rest_side": rest_side,
		"rest_gap": snappedf(rest_gap, 0.1),
		"rest_off": snappedf((rest_x1 - rest_x2) * float(dir), 0.1),
		"min_gap": snappedf(min_gap, 0.1),
		"defender_moved": snappedf(rest_x2 - takeoff_x2, 0.1),
		"pre_move": snappedf(pre_move, 0.1),
		"closing": snappedf(closing, 0.1),
		"behaviour": behaviour,
		"jump_cross_hold": cross_hold,
		"jump_cross_latch": cross_latch,
		"p2_attack_tick": p2_attack_tick,
		"max_dx1": snappedf(max_dx1, 0.01),
		"max_dx2": snappedf(max_dx2, 0.01),
		"push1_max": snappedf(push1, 0.01),
		"push2_max": snappedf(push2, 0.01),
		"push_ticks": push_ticks,
		"crossed": crossed,
		"outcome": outcome,
	}
	rows.append(row)
	if trace:
		tick_rows.append_array(local_rows)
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
	if arena.sparring != null and not parked:
		arena.sparring.brain.reset_for_round()


func _settle(ticks: int) -> void:
	for i in ticks:
		await physics_frame


# =========================================================================
func _hud_snapshot() -> Dictionary:
	var out := {"bar1": Rect2(), "name1": Rect2(), "bar2": Rect2(), "name2": Rect2(),
		"clock": Vector2.ZERO}
	var hud = arena.get("hud")
	if hud == null:
		return out
	var width := 0.0
	if hud.get("bar_width") != null:
		width = float(hud.bar_width)
	var bar: Rect2 = HudRef.bar_rect(width, false)
	out["bar1"] = bar
	out["name1"] = HudRef.name_rect(bar)
	var bar2: Rect2 = HudRef.bar_rect(width, true)
	out["bar2"] = bar2
	out["name2"] = HudRef.name_rect(bar2)
	return out


func _print_gap_line(gap: float, dir: int, bucket: Array, fwd: float, apex: float = 0.0) -> void:
	var crossed := 0
	var behaviours := {}
	var outcomes := {}
	var switches := 0
	var gapsum := 0.0
	for r in bucket:
		if bool(r["crossed"]):
			crossed += 1
		gapsum += float(r["gap_takeoff"])
		behaviours[String(r["behaviour"])] = int(behaviours.get(String(r["behaviour"]), 0)) + 1
		outcomes[String(r["outcome"])] = int(outcomes.get(String(r["outcome"]), 0)) + 1
		if int(r["switch"]) >= 0:
			switches += 1
	print("  gap %5.0f  dir %+d  crossed %2d/%2d  switch %2d  actual %5.1f  apex %.2f  %s  %s" % [
		gap, dir, crossed, bucket.size(), switches, gapsum / maxf(1.0, float(bucket.size())),
		apex if apex > 0.0 else float(bucket[0]["apex"]) if bucket.size() > 0 else 0.0,
		str(behaviours), str(outcomes)])


func _summarise(all: Array) -> Dictionary:
	var out := {}
	for r in all:
		var key := "%.0f/%+.0f" % [float(r["gap_requested"]), float(r["fwd"])]
		var cell: Dictionary = out.get(key, {"n": 0, "crossed": 0, "switches": 0,
			"land_far": 0, "push2": 0.0})
		cell["n"] = int(cell["n"]) + 1
		if bool(r["crossed"]):
			cell["crossed"] = int(cell["crossed"]) + 1
		if int(r["switch"]) >= 0:
			cell["switches"] = int(cell["switches"]) + 1
		if String(r["land_side"]) == "far":
			cell["land_far"] = int(cell["land_far"]) + 1
		cell["push2"] = maxf(float(cell["push2"]), float(r["push2_max"]))
		out[key] = cell
	return out


func _suffix() -> String:
	return "" if tag == "" else "_" + tag


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(out_dir if out_dir.begins_with("/") \
		else ProjectSettings.globalize_path(out_dir))
	var stem := out_dir + "/p35_live_jump" + _suffix()
	var f := FileAccess.open(stem + ".csv", FileAccess.WRITE)
	if f != null:
		f.store_line("dir,gap_requested,gap_takeoff,pass_m,fwd,apex_cfg,apex,pass_in,pass_out,pass_ticks,switch,land_tick,land_side,land_gap,rest_side,rest_gap,rest_off,min_gap,defender_moved,pre_move,closing,behaviour,jump_cross_hold,jump_cross_latch,p2_attack_tick,max_dx1,max_dx2,push1_max,push2_max,push_ticks,crossed,outcome")
		for r in rows:
			var cells: Array = []
			for c in r.keys():
				cells.append(str(r[c]))
			f.store_line(",".join(cells))
		f.close()
	var g := FileAccess.open(stem + "_ticks.csv", FileAccess.WRITE)
	if g != null:
		g.store_line("trial,t,x1,x2,gap,sole,s1,s2,dx1,dx2,immune,gflag,gblock,pmv")
		for r in tick_rows:
			g.store_line("%s,%d,%.1f,%.1f,%.1f,%.3f,%s,%s,%.2f,%.2f,%s,%s,%s,%.2f" % [
				String(r["trial"]).replace(",", ";"), int(r["t"]), float(r["x1"]),
				float(r["x2"]), float(r["gap"]), float(r["sole"]), String(r["s1"]),
				String(r["s2"]), float(r["dx1"]), float(r["dx2"]), str(r["immune"]),
				str(r.get("gflag", "")), str(r.get("gblock", "")), float(r.get("pmv", 0.0))])
		g.close()
	report["notes"] = [
		"Live trials keep the sparring controller running the shipped default mode (1, Counter-Puncher): every defender decision is the game's own, with a per-trial seed.",
		"parked/crossed is judged on the SETTLED bodies, exactly like PART XXXIV, so the two reports are directly comparable.",
		"apex_cfg 0 means the shipped 0.75 m arc; the apex column is the measured sole height.",
		"pass_in/pass_out are the ticks the sole was above jump_pass_height; only those ticks are push-free.",
	]
	var h := FileAccess.open(stem + ".json", FileAccess.WRITE)
	if h != null:
		h.store_string(JSON.stringify(report, "  "))
		h.close()
	print("\n[wrote] %s.csv, %s_ticks.csv, %s.json" % [stem, stem, stem])

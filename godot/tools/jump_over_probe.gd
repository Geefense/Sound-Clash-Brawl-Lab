extends SceneTree
## PART XXXIII A1 (2026-12-07) — the owner's hold-forward-and-jump playtest, measured.
##
## Question this answers: when Feedback holds forward into L!ckshot and jumps, do the fighters
## MOVE while the stage LOOKS static, and at which tick does a failed crossing stop, for what
## reason?
##
## It boots the real `TestArena.tscn` (QAMatch), switches on `fighter_2d` exactly like the
## `&fighter=2d` link, and drives P1 with the same `BaseFighter.Command` a held key produces:
## forward held, one-tick jump press, re-pressed the tick he is grounded again. It records one
## row per physics tick AFTER the arena's deferred push separation:
##
##   x1/x2    world X (px, arena columns)          sx1/sx2  screen X through the LIVE Camera3D
##   cam      3D camera world X (m)                cam2d    the 2D HUD camera X
##   fx       a FIXED stage point: stage-centre column (640 px) on the fighting plane, screen X
##   wx/wfx   wall body centre and its face (px)   wsx/wfx_sx  their screen X
##   lim/lsx  the movement limit and its screen X
##   sole1/2  sole height (m)                      pass1/2  above `jump_pass_height`?
##   gap      pushbox centre distance (px)         overlap  max(0, BODY_GAP - gap) — separation
##   collision whether the pushed pushboxes are live this tick
##   dx1/dsx1 world and SCREEN displacement this tick; dcam the camera's displacement
##
## Two attempts per situation, no tuning: parked defender and retreating defender, mid-stage and
## against each wall. Nothing about jump, collision, camera or timing is changed.
##
## Run: godot --headless --path godot --script res://tools/jump_over_probe.gd
## Writes `qa/p33-move/jump_over_probe.json` and `qa/p33-move/jump_over_rows.csv`.

const QAMatch := preload("res://tools/qa_match.gd")
const OUT_DIR := "res://qa/p33-move"
const JSON_PATH := "res://qa/p33-move/jump_over_probe.json"
const CSV_PATH := "res://qa/p33-move/jump_over_rows.csv"
const PX_PER_M := 140.0
const CENTER_PX := 640.0
const FLOOR_Y := 600.0
const BODY_GAP := 64.0
const MAX_TICKS := 300
const STAGE_LEFT := 70.0
const STAGE_RIGHT := 1210.0
const WALL_LEFT_PX := 20.0
const WALL_RIGHT_PX := 1260.0
const WALL_HALF_PX := 20.0

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cam3d: Camera3D = null
var cam2d: Camera2D = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var report := {"trials": [], "notes": []}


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
	# The deployed link is `&fighter=2d`: same physics, the 2D billboard draws the body.
	arena.fighter_2d = true
	var arena3d: Node = arena.get("arena3d")
	if arena3d != null:
		cam3d = arena3d.get("camera") as Camera3D
	cam2d = arena.get("camera") as Camera2D
	# Air swing must not fire: this is a pure jump-over, no attack input.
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
			arena.sparring.set_mode(0)

	report["info"] = {
		"start_sha": "416d704ac11d311164b0d3b5af1870a705fd43d2",
		"fighter_2d": bool(arena.fighter_2d),
		"jump_forward_speed": p1.jump_forward_speed,
		"jump_velocity": p1.jump_velocity,
		"gravity": p1.gravity,
		"jump_air_ticks": p1.jump_air_ticks,
		"jump_pass_height": p1.jump_pass_height,
		"walk_speed": p1.walk_speed,
		"p2_walk_speed": p2.walk_speed,
		"body_gap": BODY_GAP,
		"stage_limits": [STAGE_LEFT, STAGE_RIGHT],
		"warmup": {"jump_apex_height": p1.jump_apex_height},
	}

	var scenarios := [
		{"name": "mid_right", "dir": 1, "x1": 560.0, "x2": 720.0},
		{"name": "mid_left", "dir": -1, "x1": 720.0, "x2": 560.0},
		{"name": "wall_right", "dir": 1, "x1": 1010.0, "x2": STAGE_RIGHT},
		{"name": "wall_left", "dir": -1, "x1": 270.0, "x2": STAGE_LEFT},
	]
	for scenario in scenarios:
		for defender in ["parked", "retreat"]:
			var trial: Dictionary = await _trial(String(scenario["name"]), int(scenario["dir"]),
				String(defender), float(scenario["x1"]), float(scenario["x2"]))
			report["trials"].append(trial)

	_parallax_note()
	_print_summary()
	_write()
	await QAMatch.close(self, arena)
	quit(0)


# =========================================================================
func _trial(name: String, dir: int, defender: String, x1_start: float,
		x2_start: float) -> Dictionary:
	cmd1.set(&"jump", false)
	cmd1.move_x = 0.0
	cmd2.set(&"jump", false)
	cmd2.move_x = 0.0
	p1.reset_for_round(Vector2(x1_start, FLOOR_Y))
	p2.reset_for_round(Vector2(x2_start, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	for i in 8:
		await physics_frame

	var wall_px := WALL_RIGHT_PX if dir > 0 else WALL_LEFT_PX
	var face_px := wall_px - WALL_HALF_PX if dir > 0 else wall_px + WALL_HALF_PX
	var limit_px := STAGE_RIGHT if dir > 0 else STAGE_LEFT
	var takeoff_side := signf(p1.global_position.x - p2.global_position.x)
	var rows: Array = []
	var jumps: Array = []
	var jump_open := false
	var jump_index := 0
	var prev_x1 := p1.global_position.x
	var prev_x2 := p2.global_position.x
	var prev_sx1 := _screen_x(prev_x1)
	var prev_sx2 := _screen_x(prev_x2)
	var prev_cam := cam3d.position.x if cam3d != null else 0.0
	var apex := 0.0
	var min_gap := 1e9
	var pass_begin := -1
	var pass_end := -1
	var pass_end_rel := 0
	var pass_end_x1 := 0.0
	var first_overlap_air := -1
	var blocked_tick := -1
	var blocked_reason := ""
	var land_tick := -1
	var crossed_at := -1
	var press_cooldown := 0

	# Hold forward from the first tick, exactly like the playtest.
	cmd1.move_x = float(dir)
	if defender == "retreat":
		cmd2.move_x = float(dir)

	var t := 0
	while t < MAX_TICKS:
		t += 1
		press_cooldown = maxi(0, press_cooldown - 1)
		var grounded: bool = p1.state == BaseFighter.State.IDLE or p1.state == BaseFighter.State.WALK
		if grounded and not p1.input_locked and press_cooldown == 0 and not jump_open:
			cmd1.set(&"jump", true)
			press_cooldown = 2
		else:
			cmd1.set(&"jump", false)
		await physics_frame

		var x1 := p1.global_position.x
		var x2 := p2.global_position.x
		var sx1 := _screen_x(x1)
		var sx2 := _screen_x(x2)
		var cam := cam3d.position.x if cam3d != null else 0.0
		var gap := absf(x1 - x2)
		var overlap := maxf(0.0, BODY_GAP - gap)
		var above1 := p1.sole_height_m() > p1.jump_pass_height
		var above2 := p2.sole_height_m() > p2.jump_pass_height
		apex = maxf(apex, p1.sole_height_m())
		min_gap = minf(min_gap, gap)
		var in_jump: bool = p1.state == BaseFighter.State.JUMP

		if in_jump and not jump_open:
			jump_open = true
			jump_index += 1
			jumps.append({
				"n": jump_index, "takeoff_tick": t,
				"x1": snappedf(x1, 0.1), "x2": snappedf(x2, 0.1),
				"gap": snappedf(gap, 0.1),
				"cam": snappedf(cam, 0.0001),
				"screen_x1": sx1, "screen_x2": sx2,
				"wall_screen_x": _screen_x(face_px),
			})
		if in_jump and above1 and pass_begin < 0:
			pass_begin = t
		# Descent re-entry: the first airborne tick the sole is back at or under the pass height.
		if in_jump and pass_begin > 0 and pass_end < 0 and not above1:
			pass_end = t
			pass_end_x1 = x1
			pass_end_rel = int(signf(x1 - x2))
			if pass_end_rel == int(takeoff_side) and blocked_tick < 0:
				blocked_tick = t
				# Why: is the lander already against the stage limit, or is the pushbox the wall?
				if absf(x1 - limit_px) <= 0.6:
					blocked_reason = "stage_limit+pinned_defender"
				elif overlap > 0.0:
					blocked_reason = "pushbox_separation"
				else:
					blocked_reason = "arc_too_short"
		if in_jump and overlap > 0.0 and first_overlap_air < 0 and above1:
			first_overlap_air = t
		if not in_jump and jump_open:
			jump_open = false
			jumps[jumps.size() - 1]["land_tick"] = t
			jumps[jumps.size() - 1]["land_x1"] = snappedf(x1, 0.1)
			jumps[jumps.size() - 1]["land_gap"] = snappedf(gap, 0.1)
			jumps[jumps.size() - 1]["land_screen_x1"] = sx1
			jumps[jumps.size() - 1]["land_cam"] = snappedf(cam, 0.0001)
			jumps[jumps.size() - 1]["crossed"] = int(signf(x1 - x2)) != int(takeoff_side)
			if land_tick < 0:
				land_tick = t
		if crossed_at < 0 and int(signf(x1 - x2)) != int(takeoff_side) \
				and (p1.state == BaseFighter.State.IDLE or p1.state == BaseFighter.State.WALK):
			crossed_at = t

		rows.append({
			"i": t,
			"jn": jump_index,
			"s1": BaseFighter.STATE_LABEL[p1.state],
			"s2": BaseFighter.STATE_LABEL[p2.state],
			"x1": snappedf(x1, 0.01),
			"x2": snappedf(x2, 0.01),
			"sx1": sx1,
			"sx2": sx2,
			"cam": snappedf(cam, 0.0001),
			"cam2d_x": snappedf(cam2d.global_position.x, 0.01) if cam2d != null else 0.0,
			"zoom": snappedf(cam2d.zoom.x, 0.0001) if cam2d != null else 0.0,
			"fx": _screen_x(CENTER_PX),
			"wx": wall_px,
			"wfx": face_px,
			"wsx": _screen_x(face_px),
			"lim": limit_px,
			"lsx": _screen_x(limit_px),
			"sole1": snappedf(p1.sole_height_m(), 0.004),
			"sole2": snappedf(p2.sole_height_m(), 0.004),
			"gap": snappedf(gap, 0.01),
			"overlap": snappedf(overlap, 0.01),
			"pass1": above1,
			"pass2": above2,
			"collision": not (above1 or above2),
			"intent1": float(cmd1.move_x),
			"intent2": float(cmd2.move_x),
			"dx1": snappedf(x1 - prev_x1, 0.01),
			"dsx1": snappedf(sx1 - prev_sx1, 0.1),
			"dx2": snappedf(x2 - prev_x2, 0.01),
			"dsx2": snappedf(sx2 - prev_sx2, 0.1),
			"dcam": snappedf(cam - prev_cam, 0.0001),
		})
		prev_x1 = x1
		prev_x2 = x2
		prev_sx1 = sx1
		prev_sx2 = sx2
		prev_cam = cam
		if crossed_at >= 0:
			break

	cmd1.move_x = 0.0
	cmd1.set(&"jump", false)
	cmd2.move_x = 0.0

	var first: Dictionary = rows[0] if not rows.is_empty() else {}
	var last: Dictionary = rows[rows.size() - 1] if not rows.is_empty() else {}
	var world_travel := absf(float(last.get("x1", 0.0)) - float(first.get("x1", 0.0)))
	var screen_travel := absf(float(last.get("sx1", 0.0)) - float(first.get("sx1", 0.0)))
	var cam_travel := absf(float(last.get("cam", 0.0)) - float(first.get("cam", 0.0)))
	var stage_travel := absf(float(last.get("fx", 0.0)) - float(first.get("fx", 0.0)))
	var max_screen_step := 0.0
	var max_world_step := 0.0
	for row in rows:
		max_screen_step = maxf(max_screen_step, absf(float(row["dsx1"])))
		max_world_step = maxf(max_world_step, absf(float(row["dx1"])))

	return {
		"case": name,
		"dir": dir,
		"defender": defender,
		"ticks": rows.size(),
		"takeoff_x1": float(first.get("x1", 0.0)),
		"takeoff_x2": float(first.get("x2", 0.0)),
		"apex_m": snappedf(apex, 0.004),
		"min_gap_px": snappedf(min_gap, 0.01),
		"pass_begin_tick": pass_begin,
		"pass_end_tick": pass_end,
		"pass_end_x1": snappedf(pass_end_x1, 0.1),
		"pass_end_rel": pass_end_rel,
		"first_air_overlap_tick": first_overlap_air,
		"blocked_tick": blocked_tick,
		"blocked_reason": blocked_reason,
		"land_tick": land_tick,
		"crossed_at_tick": crossed_at,
		"crossed": crossed_at >= 0,
		"defender_moved_px": snappedf(absf(float(last.get("x2", 0.0)) - float(first.get("x2", 0.0))), 0.1),
		"defender_at_wall": absf(float(last.get("x2", 0.0)) - limit_px) <= 0.6,
		"world_travel_x1": snappedf(world_travel, 0.1),
		"screen_travel_sx1": snappedf(screen_travel, 0.1),
		"stage_point_screen_travel": snappedf(stage_travel, 0.1),
		"camera_travel_m": snappedf(cam_travel, 0.0001),
		"max_screen_step": snappedf(max_screen_step, 0.1),
		"max_world_step": snappedf(max_world_step, 0.1),
		"jumps": jumps,
		"rows": rows,
	}


func _screen_x(px: float) -> float:
	if cam3d == null or not cam3d.is_inside_tree():
		return 0.0
	var at := Vector3((px - CENTER_PX) / PX_PER_M, 0.0, 0.0)
	return snappedf(cam3d.unproject_position(at).x, 0.1)


## The existing prototype, quantified on the camera travel each trial actually produced. Not a new
## system: `Arena3D.parallax_layout()` is the shipped arithmetic behind `&parallax=<px>`.
func _parallax_note() -> void:
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	if arena3d == null:
		return
	var trials: Array = report["trials"]
	var widest := 0.0
	var widest_case := ""
	for trial in trials:
		var travel := float(trial["camera_travel_m"])
		if travel > widest:
			widest = travel
			widest_case = String(trial["case"]) + "/" + String(trial["defender"])
	var saved: float = float(arena3d.call("parallax_strength"))
	arena3d.call("set_parallax_strength", 2.0)
	var layout: Dictionary = arena3d.call("parallax_layout", widest)
	arena3d.call("set_parallax_strength", saved)
	report["parallax"] = {
		"prototype": "&parallax=1 (2.0 painted px per metre, default OFF)",
		"worst_case": widest_case,
		"camera_travel_m": snappedf(widest, 0.0001),
		"layout": layout,
	}


func _print_summary() -> void:
	print("\n=== JUMP-OVER PROBE (fighter_2d, air swing off) ===")
	var info: Dictionary = report["info"]
	print("speed %.0f px/s, jump v %.1f, gravity %.1f, pass height %.2f m, body gap %.0f px" % [
		float(info["jump_forward_speed"]), float(info["jump_velocity"]),
		float(info["gravity"]), float(info["jump_pass_height"]), float(info["body_gap"])])
	print("\ncase/defender        crossed  when          world  screen  stage-pt  camera(m)  blocked")
	for trial in report["trials"]:
		print("%-16s %-7s %-6s %8.1f %7.1f %8.1f %9.3f   %s @%d" % [
			"%s/%s" % [String(trial["case"]), String(trial["defender"])],
			str(trial["crossed"]),
			("t=%d" % int(trial["crossed_at_tick"])) if bool(trial["crossed"]) else "-",
			float(trial["world_travel_x1"]), float(trial["screen_travel_sx1"]),
			float(trial["stage_point_screen_travel"]), float(trial["camera_travel_m"]),
			String(trial["blocked_reason"]), int(trial["blocked_tick"])])


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUT_DIR))
	report["notes"] = [
		"P1 holds forward and re-presses jump the tick he lands, like the playtest.",
		"`fx` is the stage-centre column (640 px) on the fighting plane, projected with the live camera: a fixed stage point.",
		"`overlap` is max(0, 64 - gap): how much pushbox separation the arena had to apply that tick.",
		"`blocked_tick` is the first descent tick (sole back under 0.30 m) on which P1 is still short of the far side.",
		"No jump, collision, camera or timing constant is changed anywhere in this probe.",
	]
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	# Flat CSV of every row, for the record.
	var csv := FileAccess.open(CSV_PATH, FileAccess.WRITE)
	if csv != null:
		csv.store_line("case,defender,i,jn,s1,s2,x1,x2,sx1,sx2,cam,cam2d_x,zoom,fx,wx,wfx,wsx,lim,lsx,sole1,sole2,gap,overlap,pass1,pass2,collision,intent1,intent2,dx1,dsx1,dx2,dsx2,dcam")
		for trial in report["trials"]:
			for row in trial["rows"]:
				csv.store_line("%s,%s,%d,%d,%s,%s,%.2f,%.2f,%.1f,%.1f,%.4f,%.2f,%.4f,%.1f,%.0f,%.0f,%.1f,%.0f,%.1f,%.4f,%.4f,%.2f,%.2f,%s,%s,%s,%.0f,%.0f,%.2f,%.1f,%.2f,%.1f,%.4f" % [
					String(trial["case"]), String(trial["defender"]), int(row["i"]), int(row["jn"]),
					String(row["s1"]), String(row["s2"]), float(row["x1"]), float(row["x2"]),
					float(row["sx1"]), float(row["sx2"]), float(row["cam"]), float(row["cam2d_x"]),
					float(row["zoom"]), float(row["fx"]), float(row["wx"]), float(row["wfx"]),
					float(row["wsx"]), float(row["lim"]), float(row["lsx"]), float(row["sole1"]),
					float(row["sole2"]), float(row["gap"]), float(row["overlap"]),
					str(row["pass1"]), str(row["pass2"]), str(row["collision"]),
					float(row["intent1"]), float(row["intent2"]), float(row["dx1"]),
					float(row["dsx1"]), float(row["dx2"]), float(row["dsx2"]), float(row["dcam"])])
		csv.close()
	print("\n[wrote] %s and %s" % [JSON_PATH, CSV_PATH])

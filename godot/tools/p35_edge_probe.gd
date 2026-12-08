extends SceneTree
## PART XXXV B (2026-12-08) — "at the corner, Feedback looks stuck in the middle of the screen".
##
## DIAGNOSTIC + CUE VERIFICATION PROBE. It changes no gameplay value at all: not the walk speed,
## BODY_GAP, the two limits, the camera follow/clamp or a move. It boots the real
## `TestArena.tscn` through `qa_match.boot()`, drives P1 with the shipped `Command` the arena
## already uses, and records one row per physics tick:
##
##   x1/x2            world X, arena px
##   sx1/sx2          screen X through the LIVE Camera3D (unproject_position on the sand)
##   cam / cam_z      camera world X (m) and its dollied distance (m)
##   framed           the camera's clamped target (`_framed_x`, m)
##   cam_min/max      `Arena3D.CAMERA_MIN_X/MAX_X` — the lens clamp
##   sleft/sright     the PROJECTED stage boundaries (both limits, both sides, every tick)
##   fx               a fixed stage point (stage-centre column, 640 px) in screen px
##   gap/gap_pre      pushbox centre distance before and after separation
##   push1/push2      the correction the arena actually applied to each body this tick
##   dx1/dx2          world displacement this tick
##   dsx1/dsx2        screen displacement this tick
##   rel_sx           |dsx1| − |dsx2|: the only screen motion a player reads as closing distance
##   cueL/cueR        the `&edge_cue=1` band strength the picture is actually drawn with
##   dlim1/dlim2      each body's distance to the limit this case walks into (px)
##   still            1 when forward is held and the body did not move in world X
##
## Run (headless, from inside the godot project):
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p35_edge_probe.gd
##   ... --case=pin_right
##   ... --case=approach_right --ticks=240
##
## Writes `res://qa/p35-edge/edge_probe.json` and `res://qa/p35-edge/edge_rows.csv`.

const QAMatch := preload("res://tools/qa_match.gd")
const OUT_DIR := "res://qa/p35-edge"
const JSON_PATH := "res://qa/p35-edge/edge_probe.json"
const CSV_PATH := "res://qa/p35-edge/edge_rows.csv"
const PX_PER_M := 140.0
const CENTER_PX := 640.0
const FLOOR_Y := 600.0
const BODY_GAP := 64.0
const STAGE_LEFT := 70.0
const STAGE_RIGHT := 1210.0
const STILL_EPS := 0.005
## The canonical canvas the project draws into (`project.godot`: 1280x720, stretch
## `canvas_items`/`keep`). Every screen value in this report is in this canvas; a window of
## another size scales it uniformly, which the report states instead of re-measuring.
const CANVAS := Vector2(1280.0, 720.0)

## `move1` is the held direction P1 is given every tick; `x1`/`x2` are arena px.
const CASES := [
	# The owner's corner: L!ckshot pinned on the right limit, Feedback walks into him.
	{"name": "pin_right", "x1": 1050.0, "x2": STAGE_RIGHT, "move1": 1.0, "ticks": 240},
	{"name": "pin_left", "x1": 230.0, "x2": STAGE_LEFT, "move1": -1.0, "ticks": 240},
	# The wall alone: nobody in reach, so the cue must carry the whole message.
	{"name": "solo_right", "x1": 700.0, "x2": 260.0, "move1": 1.0, "ticks": 240},
	{"name": "solo_left", "x1": 580.0, "x2": 1020.0, "move1": -1.0, "ticks": 240},
	# Control: pushbox contact mid-stage. The cue must stay OFF (both limits far away).
	{"name": "push_mid", "x1": 470.0, "x2": 700.0, "move1": 1.0, "ticks": 150},
	# Control: walking away from the limit the cue was just lighting up.
	{"name": "leave_right", "x1": 1180.0, "x2": 1100.0, "move1": -1.0, "ticks": 150},
]

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cam3d: Camera3D = null
var cmd1 := BaseFighter.Command.new()
var cmd2 := BaseFighter.Command.new()
var report := {"build": "PART XXXV edge probe", "cases": [], "notes": []}
var only_case := ""
var max_ticks_arg := 0
var cue_arg := true
var _debug_cursor := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var text := String(arg)
		if text.begins_with("--case="):
			only_case = text.substr(7)
		elif text.begins_with("--ticks="):
			max_ticks_arg = int(text.substr(8))
		elif text == "--no-cue":
			cue_arg = false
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
	var swing = arena.get("air_swing")
	if swing != null and swing is Node:
		(swing as Node).set_physics_process(false)
		(swing as Node).set_process(false)
	if arena.sparring != null:
		arena.sparring.set_process(false)
		arena.sparring.set_physics_process(false)
		if arena.sparring.has_method("set_mode"):
			arena.sparring.set_mode(0)
	arena.set("landing_debug_on", true)
	arena.set("landing_debug", [])
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	p2.command = cmd2
	if cue_arg and arena.has_method("qa_enable_edge_cue"):
		arena.call("qa_enable_edge_cue")

	var view := _viewport_facts()
	report["info"] = {
		"start_sha": _git_head(),
		"fighter_2d": bool(arena.fighter_2d),
		"walk_speed": p1.walk_speed,
		"body_gap": BODY_GAP,
		"stage_limits": [STAGE_LEFT, STAGE_RIGHT],
		"camera_clamp_m": [Arena3D.CAMERA_MIN_X, Arena3D.CAMERA_MAX_X],
		"camera_distance_m": arena3d.get("CAMERA_DISTANCE") if arena3d != null else 0.0,
		"camera_follow": arena3d.get("CAMERA_FOLLOW") if arena3d != null else 0.0,
		"cue": cue_arg,
		"viewport": view,
	}
	print("\n=== P35 EDGE PROBE ===")
	print("walk %.0f px/s  gap %.0f px  limits %.0f/%.0f  camera clamp %.3f/%.3f m" % [
		p1.walk_speed, BODY_GAP, STAGE_LEFT, STAGE_RIGHT,
		Arena3D.CAMERA_MIN_X, Arena3D.CAMERA_MAX_X])
	print("viewport: %s" % JSON.stringify(view))

	for spec in CASES:
		if only_case != "" and String(spec["name"]) != only_case:
			continue
		var result: Dictionary = await _case(spec)
		report["cases"].append(result)
		_print_case(result)

	_write()
	await QAMatch.close(self, arena)
	quit(0)


## What the project's own stretch settings do at the two window sizes the owner asked about.
## `canvas_items` + `keep` means the 1280x720 canvas is drawn into the window with ONE uniform
## scale and letterboxed, so a 1366x768 window is the same picture at 1.0672x — no re-framing,
## no different crop. That is stated from the live settings, not assumed.
func _viewport_facts() -> Dictionary:
	var root_window := root
	var facts := {
		"canvas": [CANVAS.x, CANVAS.y],
		"visible_rect": [root_window.get_visible_rect().size.x, root_window.get_visible_rect().size.y],
		"content_scale_size": [root_window.content_scale_size.x, root_window.content_scale_size.y],
		"content_scale_mode": root_window.content_scale_mode,
		"content_scale_aspect": root_window.content_scale_aspect,
		"windows": {},
	}
	var mode_canvas := root_window.content_scale_mode == Window.CONTENT_SCALE_MODE_CANVAS_ITEMS
	var aspect_keep := root_window.content_scale_aspect == Window.CONTENT_SCALE_ASPECT_KEEP
	for size in [Vector2i(1280, 720), Vector2i(1366, 768)]:
		var sx := float(size.x) / CANVAS.x
		var sy := float(size.y) / CANVAS.y
		var factor := minf(sx, sy) if (mode_canvas and aspect_keep) else 1.0
		facts["windows"]["%dx%d" % [size.x, size.y]] = {
			"uniform_scale": snappedf(factor, 0.00001),
			"letterbox_x_px": snappedf((float(size.x) - CANVAS.x * factor) * 0.5, 0.01),
			"letterbox_y_px": snappedf((float(size.y) - CANVAS.y * factor) * 0.5, 0.01),
			"frame_centre_x_px": snappedf(float(size.x) * 0.5, 0.01),
		}
	return facts


func _case(spec: Dictionary) -> Dictionary:
	var name := String(spec["name"])
	var x1_start := float(spec["x1"])
	var x2_start := float(spec["x2"])
	var move1 := float(spec["move1"])
	var ticks := int(spec.get("ticks", 240))
	if max_ticks_arg > 0:
		ticks = max_ticks_arg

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
	_drain_push_rows()

	var dir := 1.0 if move1 > 0.0 else -1.0
	var limit_px := STAGE_RIGHT if dir > 0.0 else STAGE_LEFT
	var rows: Array = []
	var prev_x1 := p1.global_position.x
	var prev_sx1 := _screen_x(prev_x1)
	var prev_sx2 := _screen_x(p2.global_position.x)
	var prev_cam := cam3d.position.x if cam3d != null else 0.0
	var cue: Node = arena.get("edge_cue")

	cmd1.move_x = move1

	var t := 0
	while t < ticks:
		t += 1
		await physics_frame
		var x1 := p1.global_position.x
		var x2 := p2.global_position.x
		var sx1 := _screen_x(x1)
		var sx2 := _screen_x(x2)
		var cam := cam3d.position.x if cam3d != null else 0.0
		var cam_z := cam3d.position.z if cam3d != null else 0.0
		var gap_pre := absf(x1 - x2)
		var corrections := _drain_push_rows()
		if not corrections.is_empty():
			gap_pre = float(corrections[corrections.size() - 1].get("gap_p", gap_pre))
		var gap := absf(x1 - x2)
		var push1 := 0.0
		var push2 := 0.0
		for row in corrections:
			push1 += float(row.get("move1", 0.0))
			push2 += float(row.get("move2", 0.0))
		var cue_l := 0.0
		var cue_r := 0.0
		if cue != null:
			var intensity: Array = cue.get("_intensity")
			cue_l = float(intensity[0])
			cue_r = float(intensity[1])
		var band := _band_screen()
		rows.append({
			"i": t,
			"bl0": band["left_inner"],
			"bl1": band["left_outer"],
			"br0": band["right_inner"],
			"br1": band["right_outer"],
			"btop": band["top_y"],
			"bbot": band["base_y"],
			"s1": BaseFighter.STATE_LABEL[p1.state],
			"x1": snappedf(x1, 0.01),
			"x2": snappedf(x2, 0.01),
			"sx1": sx1,
			"sx2": sx2,
			"cam": snappedf(cam, 0.0001),
			"cam_z": snappedf(cam_z, 0.0001),
			"framed": _framed_x(),
			"cam_min": snappedf(Arena3D.CAMERA_MIN_X, 0.0001),
			"cam_max": snappedf(Arena3D.CAMERA_MAX_X, 0.0001),
			"sleft": _screen_x(STAGE_LEFT),
			"sright": _screen_x(STAGE_RIGHT),
			"fx": _screen_x(CENTER_PX),
			"lim": limit_px,
			"dlim1": snappedf(absf(x1 - limit_px), 0.01),
			"dlim2": snappedf(absf(x2 - limit_px), 0.01),
			"gap": snappedf(gap, 0.01),
			"gap_pre": snappedf(gap_pre, 0.01),
			"push1": snappedf(push1, 0.001),
			"push2": snappedf(push2, 0.001),
			"push_n": corrections.size(),
			"dx1": snappedf(x1 - prev_x1, 0.01),
			"dsx1": snappedf(sx1 - prev_sx1, 0.1),
			"dsx2": snappedf(sx2 - prev_sx2, 0.1),
			"rel_sx": snappedf(absf(sx1 - prev_sx1) - absf(sx2 - prev_sx2), 0.1),
			"dcam": snappedf(cam - prev_cam, 0.0001),
			"cueL": snappedf(cue_l, 0.001),
			"cueR": snappedf(cue_r, 0.001),
			"still": 1 if absf(x1 - prev_x1) <= STILL_EPS else 0,
		})
		prev_x1 = x1
		prev_sx1 = sx1
		prev_sx2 = sx2
		prev_cam = cam

	cmd1.move_x = 0.0

	return {
		"case": name,
		"dir": move1,
		"start_x1": x1_start,
		"start_x2": x2_start,
		"limit_px": limit_px,
		"ticks": rows.size(),
		"summary": _summarize(rows, move1),
		"rows": rows,
	}


func _summarize(rows: Array, move1: float) -> Dictionary:
	if rows.is_empty():
		return {}
	var first: Dictionary = rows[0]
	var last: Dictionary = rows[rows.size() - 1]
	# Longest run of "forward held, body did not move in world X".
	var best_start := -1
	var best_len := 0
	var run_start := -1
	var run_len := 0
	for row in rows:
		if int(row["still"]) == 1:
			if run_start < 0:
				run_start = int(row["i"])
			run_len += 1
			if run_len > best_len:
				best_len = run_len
				best_start = run_start
		else:
			run_start = -1
			run_len = 0
	# When the cue first becomes visible, and what it is at rest.
	var cue_on_tick := -1
	var cue_side := "R" if move1 > 0.0 else "L"
	for row in rows:
		var v := float(row["cueR"]) if move1 > 0.0 else float(row["cueL"])
		if v > 0.05:
			cue_on_tick = int(row["i"])
			break
	var cue_first := 0.0
	var cue_max := 0.0
	var cue_max_l := 0.0
	var cue_max_r := 0.0
	for row in rows:
		var v := float(row["cueR"]) if move1 > 0.0 else float(row["cueL"])
		cue_max = maxf(cue_max, v)
		cue_max_l = maxf(cue_max_l, float(row["cueL"]))
		cue_max_r = maxf(cue_max_r, float(row["cueR"]))
	# The band is only lit by a body within PROXIMITY_PX; report where that starts.
	var stop_rows: Array = []
	if best_start >= 0:
		for row in rows:
			if int(row["i"]) >= best_start and int(row["i"]) < best_start + best_len:
				stop_rows.append(row)
	var stop_cam := 0.0
	var stop_stage := 0.0
	var stop_cue := 0.0
	if stop_rows.size() >= 2:
		stop_cam = absf(float(stop_rows[stop_rows.size() - 1]["cam"]) - float(stop_rows[0]["cam"]))
		stop_stage = absf(float(stop_rows[stop_rows.size() - 1]["fx"]) - float(stop_rows[0]["fx"]))
		var v := float(stop_rows[stop_rows.size() - 1]["cueR"]) if move1 > 0.0 else float(stop_rows[stop_rows.size() - 1]["cueL"])
		stop_cue = v
	if cue_on_tick > 0:
		cue_first = float(rows[cue_on_tick - 1]["cueR"]) if move1 > 0.0 else float(rows[cue_on_tick - 1]["cueL"])
	var body_screen := float(last["sx1"])
	var edge_screen := float(last["sright"]) if move1 > 0.0 else float(last["sleft"])
	return {
		"world_travel_x1": snappedf(absf(float(last["x1"]) - float(first["x1"])), 0.1),
		"screen_travel_sx1": snappedf(absf(float(last["sx1"]) - float(first["sx1"])), 0.1),
		"stage_point_screen_travel": snappedf(absf(float(last["fx"]) - float(first["fx"])), 0.1),
		"final_x1": snappedf(float(last["x1"]), 0.01),
		"final_x2": snappedf(float(last["x2"]), 0.01),
		"final_screen_x1": body_screen,
		"frame_centre_offset_px": snappedf(body_screen - CANVAS.x * 0.5, 0.1),
		"edge_screen_x_at_rest": edge_screen,
		"edge_to_frame_centre_px": snappedf(edge_screen - CANVAS.x * 0.5, 0.1),
		"edge_to_body_px": snappedf(edge_screen - body_screen, 0.1),
		"distance_to_limit_px": snappedf(absf(float(last["x1"]) - float(last["lim"])), 0.01),
		"distance_to_limit_m": snappedf(absf(float(last["x1"]) - float(last["lim"])) / PX_PER_M, 0.001),
		"gap_at_rest_px": snappedf(float(last["gap"]), 0.01),
		"longest_still_run": best_len,
		"still_run_start_tick": best_start,
		"still_run_end_tick": best_start + best_len - 1 if best_start >= 0 else -1,
		"still_camera_travel_m": snappedf(stop_cam, 0.0001),
		"still_stage_point_slide_px": snappedf(stop_stage, 0.1),
		"still_cue": snappedf(stop_cue, 0.001),
		"cue_side": cue_side,
		"cue_first_tick": cue_on_tick,
		"cue_first_value": snappedf(cue_first, 0.001),
		"cue_max": snappedf(cue_max, 0.001),
		"cue_max_left": snappedf(cue_max_l, 0.001),
		"cue_max_right": snappedf(cue_max_r, 0.001),
		"cue_at_rest": snappedf(stop_cue, 0.001),
		"cue_at_rest_left": snappedf(float(last["cueL"]), 0.001),
		"cue_at_rest_right": snappedf(float(last["cueR"]), 0.001),
		"band_screen_at_rest": {
			"left_inner": float(last["bl0"]), "left_outer": float(last["bl1"]),
			"right_inner": float(last["br0"]), "right_outer": float(last["br1"]),
			"top_y": float(last["btop"]), "base_y": float(last["bbot"]),
		},
		"camera_at_clamp": absf(float(last["cam"]) - float(last["cam_max"])) < 0.001
			or absf(float(last["cam"]) - float(last["cam_min"])) < 0.001,
		"camera_x_at_rest_m": snappedf(float(last["cam"]), 0.0001),
		"dolly_at_rest_m": snappedf(float(last["cam_z"]), 0.0001),
	}


func _print_case(result: Dictionary) -> void:
	var s: Dictionary = result["summary"]
	print("\n--- %s ---" % result["case"])
	print("  P1 %s → x %.2f (%.1f px from the %.0f limit, %.3f m)" % [
		"right" if float(result["dir"]) > 0.0 else "left",
		float(s.get("final_x1", 0.0)), float(s.get("distance_to_limit_px", 0.0)),
		float(result["limit_px"]), float(s.get("distance_to_limit_m", 0.0))])
	print("  screen: body x %.1f (%.1f px off frame centre), limit x %.1f (%.1f px off), edge−body %.1f px" % [
		float(s.get("final_screen_x1", 0.0)), float(s.get("frame_centre_offset_px", 0.0)),
		float(s.get("edge_screen_x_at_rest", 0.0)), float(s.get("edge_to_frame_centre_px", 0.0)),
		float(s.get("edge_to_body_px", 0.0))])
	print("  still run %d ticks (t%d…t%d), stage slid %.1f px while still, camera moved %.3f m" % [
		int(s.get("longest_still_run", 0)), int(s.get("still_run_start_tick", -1)),
		int(s.get("still_run_end_tick", -1)), float(s.get("still_stage_point_slide_px", 0.0)),
		float(s.get("still_camera_travel_m", 0.0))])
	print("  cue: first lit t%d (%.3f), max L/R %.3f/%.3f, at rest L/R %.3f/%.3f" % [
		int(s.get("cue_first_tick", -1)), float(s.get("cue_first_value", 0.0)),
		float(s.get("cue_max_left", 0.0)), float(s.get("cue_max_right", 0.0)),
		float(s.get("cue_at_rest_left", 0.0)), float(s.get("cue_at_rest_right", 0.0))])


## The cue's own projected geometry, from the LIVE Camera3D: where each band's inner and outer
## edges are drawn on the sand, and the screen rows of its base and top. The same numbers a
## compositing pass needs, so a still can be placed from measurement instead of by eye.
func _band_screen() -> Dictionary:
	if cam3d == null:
		return {"left_inner": 0.0, "left_outer": 0.0, "right_inner": 0.0, "right_outer": 0.0,
			"top_y": 0.0, "base_y": 0.0}
	var z := -0.30
	var left_limit := Arena3D.px_to_world_x(STAGE_LEFT)
	var right_limit := Arena3D.px_to_world_x(STAGE_RIGHT)
	var l_in := left_limit - 0.30
	var l_out := left_limit - 0.95
	var r_in := right_limit + 0.30
	var r_out := right_limit + 0.95
	return {
		"left_inner": snappedf(cam3d.unproject_position(Vector3(l_in, 0.0, z)).x, 0.1),
		"left_outer": snappedf(cam3d.unproject_position(Vector3(l_out, 0.0, z)).x, 0.1),
		"right_inner": snappedf(cam3d.unproject_position(Vector3(r_in, 0.0, z)).x, 0.1),
		"right_outer": snappedf(cam3d.unproject_position(Vector3(r_out, 0.0, z)).x, 0.1),
		"top_y": snappedf(cam3d.unproject_position(Vector3(r_in, 1.55, z)).y, 0.1),
		"base_y": snappedf(cam3d.unproject_position(Vector3(r_in, 0.0, z)).y, 0.1),
	}


func _screen_x(px: float) -> float:
	if cam3d == null:
		return 0.0
	return snappedf(cam3d.unproject_position(
		Vector3(Arena3D.px_to_world_x(px), 0.0, 0.0)).x, 0.1)


func _framed_x() -> float:
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	if arena3d == null:
		return 0.0
	return snappedf(float(arena3d.get("_framed_x")), 0.0001)


func _drain_push_rows() -> Array:
	var debug: Array = arena.get("landing_debug") if arena != null else []
	var out: Array = []
	while _debug_cursor < debug.size():
		out.append(debug[_debug_cursor])
		_debug_cursor += 1
	return out


func _git_head() -> String:
	var out: Array = []
	var code := OS.execute("git", ["-c", "safe.directory=*", "rev-parse", "HEAD"], out, true)
	if code == 0 and out.size() > 0:
		return String(out[0]).strip_edges().substr(0, 7)
	return ""


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(OUT_DIR)
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f != null:
		f.store_string(JSON.stringify(report, "  "))
		f.close()
	var csv := FileAccess.open(CSV_PATH, FileAccess.WRITE)
	if csv == null:
		return
	var cols := ["case", "i", "s1", "x1", "x2", "sx1", "sx2", "cam", "cam_z", "framed",
		"cam_min", "cam_max", "sleft", "sright", "fx", "lim", "dlim1", "dlim2", "gap", "gap_pre",
		"push1", "push2", "dx1", "dsx1", "dsx2", "rel_sx", "dcam", "cueL", "cueR", "still",
		"bl0", "bl1", "br0", "br1", "btop", "bbot"]
	csv.store_line(",".join(cols))
	for result in report["cases"]:
		for row in result["rows"]:
			var cells: Array = [result["case"]]
			for c in cols:
				if c == "case":
					continue
				cells.append(str(row.get(c, "")))
			csv.store_line(",".join(cells))
	csv.close()
	print("\nWROTE %s and %s" % [JSON_PATH, CSV_PATH])

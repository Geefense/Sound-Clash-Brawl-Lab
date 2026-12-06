extends SceneTree
## PART XXVIII (2026-12-06) — the owner's playtest, replayed headlessly at a true 60 Hz.
##
## Run with:
##   godot --headless --path godot --script res://tools/staging_replay.gd
##
## Boots the real `TestArena.tscn` with the shipped Counter-Puncher AI, adds
## `MatchStagingTrace` and lets it drive the same `p1_right` / `p1_left` + `p1_jump` actions a
## keyboard would: hold forward, jump again the moment Feedback lands, stop on the first
## crossing. One run per wall, each starting from the shipped 440 px face-off (the left run is
## mirrored about the stage centre, so only the wall behind L!ckshot differs).
##
## Writes `res://qa/staging_replay.json`: every tick of both runs plus a per-jump summary and a
## whole-run total, so the numbers exist independently of the browser's frame rate. The browser
## run of the same URL produces the same rows in `window.SC_ROWS`; this file is the record.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/staging_replay.json"
const MAX_TICKS := 4000          # 66 s: a run that has not crossed by then failed to cross
const WALL_LEFT_PX := 20.0
const WALL_RIGHT_PX := 1260.0

var report := {"build": "PART XXVIII staging replay", "runs": {}}


func _initialize() -> void:
	_run()


func _run() -> void:
	for mode in ["right", "left"]:
		await _one(String(mode))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		quit(1)
		return
	f.store_string(JSON.stringify(report))
	f.close()
	print("\n[wrote] %s" % JSON_PATH)
	quit(0)


func _one(mode: String) -> void:
	var arena = await QAMatch.boot(self, &"feedback", &"lickshot", 1, false)
	if arena == null:
		print("FAIL: no arena")
		return
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var trace := MatchStagingTrace.new()
	arena.add_child(trace)
	trace.setup(arena, mode)
	if mode == "left":
		p1.reset_for_round(Vector2(860.0, 600.0))
		p2.reset_for_round(Vector2(420.0, 600.0))
		p1.face_toward(p2.global_position.x)
		p2.face_toward(p1.global_position.x)
	trace.started = true

	var ticks := 0
	while ticks < MAX_TICKS and not trace.done:
		await physics_frame
		ticks += 1

	var entry := {
		"mode": mode,
		"ticks": ticks,
		"timed_out": not trace.done,
		"jumps": trace.jumps,
		"rows": trace.rows,
		"info": {
			"jump_forward_speed": p1.jump_forward_speed,
			"jump_apex_height": p1.jump_apex_height,
			"jump_air_ticks": p1.jump_air_ticks,
			"jump_velocity": snappedf(p1.jump_velocity, 0.1),
			"gravity": snappedf(p1.gravity, 0.1),
			"walk_speed": p1.walk_speed,
			"p2_walk_speed": p2.walk_speed,
			"ai_mode": arena.sparring.mode_name(),
			"ai_preset": String(arena.sparring.profile_id()),
		},
	}
	entry["total"] = _total(trace, mode)
	report["runs"][mode] = entry
	var t: Dictionary = entry["total"]
	print("[%s] %d ticks, %d jumps, crossed %s | world p1 %+.1f / p2 %+.1f px, camera %+.1f px" % [
		mode, ticks, trace.jumps.size(), str(t["crossed"]), float(t["p1_travel_px"]),
		float(t["p2_travel_px"]), float(t["camera_travel_px"])])
	print("      screen p1 %s, p2 %s; marker->p2 %s px; wall tick %s" % [
		str(t["screen_x_p1"]), str(t["screen_x_p2"]), str(t["marker_to_p2_screen_px"]),
		str(t["wall_reached_tick"])])
	await QAMatch.close(self, arena)


## Whole-run totals: who moved, how far, when the pair reached the wall, and what L!ckshot asked
## for versus what the world gave him.
func _total(trace: MatchStagingTrace, mode: String) -> Dictionary:
	var rows: Array = trace.rows
	if rows.is_empty():
		return {}
	var first: Dictionary = rows[0]
	var last: Dictionary = rows[rows.size() - 1]
	var p1_travel := float(last["x1"]) - float(first["x1"])
	var p2_travel := float(last["x2"]) - float(first["x2"])
	var cam_travel := float(last["cam"]) - float(first["cam"])
	var cam2d_travel := float(last["cam2d"]) - float(first["cam2d"])
	# Sum of L!ckshot's requested movement (his own Command × his walk speed) against the world
	# displacement he actually got, tick by tick.
	var requested := 0.0
	var actual := 0.0
	var wall_reached := -1
	var marker_reached_p2 := -1
	var limit_px := BaseFighter.STAGE_RIGHT if mode == "right" else BaseFighter.STAGE_LEFT
	for row in rows:
		requested += float(row["in2"]) * trace.p2.walk_speed / 60.0
		actual += float(row["dx2"])
		if wall_reached < 0 and absf(float(row["x2"]) - limit_px) < 0.6:
			wall_reached = int(row["i"])
		if marker_reached_p2 < 0 and absf(float(row["lsx"]) - float(row["sx2"])) < 12.0:
			marker_reached_p2 = int(row["i"])
	var wall_row: Dictionary = rows[mini(maxi(wall_reached, 0), rows.size() - 1)]
	# Screen-space travel of each thing, so "looks pinned" can be compared with "moved 790 px".
	var sx1_min := 1e9
	var sx1_max := -1e9
	var sx2_min := 1e9
	var sx2_max := -1e9
	var marker_gap_first := 0.0
	var marker_gap_wall := 0.0
	for index in rows.size():
		var row: Dictionary = rows[index]
		sx1_min = minf(sx1_min, float(row["sx1"]))
		sx1_max = maxf(sx1_max, float(row["sx1"]))
		sx2_min = minf(sx2_min, float(row["sx2"]))
		sx2_max = maxf(sx2_max, float(row["sx2"]))
		if index == 0:
			marker_gap_first = float(row["lsx"]) - float(row["sx2"])
		if index == mini(maxi(wall_reached, 0), rows.size() - 1):
			marker_gap_wall = float(row["lsx"]) - float(row["sx2"])
	return {
		"screen_x_p1": [snappedf(sx1_min, 0.1), snappedf(sx1_max, 0.1)],
		"screen_x_p2": [snappedf(sx2_min, 0.1), snappedf(sx2_max, 0.1)],
		"screen_travel_p1_px": snappedf(sx1_max - sx1_min, 0.1),
		"screen_travel_p2_px": snappedf(sx2_max - sx2_min, 0.1),
		"marker_to_p2_screen_px": [snappedf(marker_gap_first, 0.1), snappedf(marker_gap_wall, 0.1)],
		"p1_travel_px": snappedf(p1_travel, 0.1),
		"p2_travel_px": snappedf(p2_travel, 0.1),
		"camera_travel_px": snappedf(cam_travel * 140.0, 0.1),
		"camera2d_travel_px": snappedf(cam2d_travel, 0.1),
		"p2_requested_px": snappedf(requested, 0.1),
		"p2_actual_px": snappedf(actual, 0.1),
		"wall_reached_tick": wall_reached,
		"marker_on_p2_tick": marker_reached_p2,
		"at_wall": {
			"tick": int(wall_row["i"]),
			"x1": wall_row["x1"],
			"x2": wall_row["x2"],
			"cam": wall_row["cam"],
			"lsx": wall_row["lsx"],
			"sx2": wall_row["sx2"],
			"wsx": wall_row["wsx"],
			"wfsx": wall_row["wfsx"],
		},
		"first": {"x1": first["x1"], "x2": first["x2"], "cam": first["cam"],
			"cam2d": first["cam2d"], "lsx": first["lsx"], "sx1": first["sx1"], "sx2": first["sx2"]},
		"last": {"x1": last["x1"], "x2": last["x2"], "cam": last["cam"],
			"cam2d": last["cam2d"], "lsx": last["lsx"], "sx1": last["sx1"], "sx2": last["sx2"]},
		"crossed": (float(last["x1"]) - float(last["x2"])) * (1.0 if mode == "right" else -1.0) > 0.0,
	}

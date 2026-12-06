extends SceneTree
## PART XXVII (2026-12-06) — the invisible corners, measured.
##
## Run with:
##   godot --headless --path godot --script res://tools/bounds_probe.gd
##
## Walks Feedback into both movement limits with L!ckshot out of the way and records what
## actually stops him, where the camera is when he gets there, and whether the camera's own
## clamp is a separate limit or the same one. It reads the shipped build: no limit, camera,
## collision or jump value is written anywhere in this file.
##
## The two walls are real static bodies in `TestArena.tscn` (`WallLeft` at x 20 and `WallRight`
## at x 1260, both 40 px wide), so a 60 px-wide fighter's centre stops at 70 / 1210 —
## `BaseFighter.STAGE_LEFT` / `STAGE_RIGHT`. The probe reports the wall faces it finds so the
## number is not taken on trust.
##
## Output: `res://qa/bounds_probe.json`.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/bounds_probe.json"
const PX_PER_M := 140.0
const CENTER_X := 640.0
const FLOOR_Y := 600.0
const MAX_TICKS := 260

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var cmd1 := BaseFighter.Command.new()
var report := {}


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
	p2.command = BaseFighter.Command.new()
	if arena.sparring != null:
		arena.sparring.set_process(false)
		arena.sparring.set_physics_process(false)
		if arena.sparring.has_method("set_mode"):
			arena.sparring.set_mode(0)

	report["limits_px"] = [BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT]
	report["limits_m"] = [snappedf((BaseFighter.STAGE_LEFT - CENTER_X) / PX_PER_M, 0.001),
		snappedf((BaseFighter.STAGE_RIGHT - CENTER_X) / PX_PER_M, 0.001)]
	report["fighter_half_width_px"] = p1.stand_size.x * 0.5
	report["camera_clamp_m"] = [snappedf(Arena3D.CAMERA_MIN_X, 0.001),
		snappedf(Arena3D.CAMERA_MAX_X, 0.001)]
	report["walls"] = _walls()

	# L!ckshot out of the way: stand him on the OPPOSITE wall for each walk, so Feedback never
	# touches him and the stop is the stage, not the 64 px body gap. (A first pass parked him
	# mid-stage and measured Feedback stopping 64 px short of the wall — pushing L!ckshot to
	# the wall ahead of him, which is exactly the pushbox talking, not the boundary.)
	await _walk("right", BaseFighter.STAGE_LEFT)
	await _walk("left", BaseFighter.STAGE_RIGHT)
	# Camera limit check: both bodies at one wall, so the pair's midpoint is at the bound.
	await _camera_pair("right")
	await _camera_pair("left")

	_write()
	await QAMatch.close(self, arena)
	quit(0)


## The two static walls the fighter collides with, read from the scene tree.
func _walls() -> Array:
	var out := []
	for node in arena.get_children():
		var body := node as StaticBody2D
		if body == null or String(body.name) == "Floor":
			continue
		var entry := {"name": String(body.name), "x": body.global_position.x}
		for child in body.get_children():
			var shape := child as CollisionShape2D
			if shape == null or shape.shape == null:
				continue
			var rect := shape.shape as RectangleShape2D
			if rect != null:
				entry["shape"] = [rect.size.x, rect.size.y]
				entry["left"] = body.global_position.x - rect.size.x * 0.5
				entry["right"] = body.global_position.x + rect.size.x * 0.5
		out.append(entry)
	return out


func _walk(direction: String, other_x: float) -> void:
	var dir := 1.0 if direction == "right" else -1.0
	cmd1.set(&"jump", false)
	cmd1.move_x = 0.0
	var start_x := CENTER_X
	p1.reset_for_round(Vector2(start_x, FLOOR_Y))
	p2.reset_for_round(Vector2(other_x, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	await _settle(10)
	var last_x := p1.global_position.x
	var still := 0
	var stop_tick := -1
	cmd1.move_x = dir
	var ticks := 0
	var samples := []
	while ticks < MAX_TICKS:
		ticks += 1
		await physics_frame
		var x := p1.global_position.x
		if absf(x - last_x) < 0.05:
			still += 1
			if still >= 3 and stop_tick < 0:
				stop_tick = ticks
				break
		else:
			still = 0
		last_x = x
		if ticks in [1, 10, 20, 40, 60]:
			samples.append([ticks, snappedf(x, 0.1)])
	var stop_x := p1.global_position.x
	var cam: Camera3D = arena.arena3d.camera
	var sole_row: float = cam.unproject_position(
		Vector3(Arena3D.px_to_world_x(stop_x), 0.0, 0.0)).y
	var crown_row: float = cam.unproject_position(
		Vector3(Arena3D.px_to_world_x(stop_x), 1.542, 0.0)).y
	var entry := {
		"direction": direction,
		"start_x": snappedf(start_x, 0.1),
		"other_x": snappedf(p2.global_position.x, 0.1),
		"stop_tick": stop_tick,
		"stop_x": snappedf(stop_x, 0.1),
		"stop_x_m": snappedf((stop_x - CENTER_X) / PX_PER_M, 0.001),
		"stop_state": BaseFighter.STATE_LABEL[p1.state],
		"limit_px": BaseFighter.STAGE_RIGHT if dir > 0.0 else BaseFighter.STAGE_LEFT,
		"at_limit": absf(stop_x - (BaseFighter.STAGE_RIGHT if dir > 0.0
			else BaseFighter.STAGE_LEFT)) <= 0.6,
		"state_frame": p1.state_frame,
		"velocity_x": snappedf(p1.velocity.x, 0.1),
		"camera_x_m": snappedf(cam.global_position.x, 0.001),
		"camera_at_limit": is_equal_approx(cam.global_position.x, Arena3D.CAMERA_MIN_X) \
			or is_equal_approx(cam.global_position.x, Arena3D.CAMERA_MAX_X),
		"camera_distance_m": snappedf(arena.arena3d.camera_distance(), 0.001),
		"camera_fov": snappedf(cam.fov, 0.01),
		"sole_row": snappedf(sole_row, 0.1),
		"crown_row": snappedf(crown_row, 0.1),
		"walk_samples": samples,
	}
	report["walk_" + direction] = entry
	print("[%s] stopped at x %.1f px (%.3f m) tick %d, state %s, camera %.3f m (%s), limit? %s" % [
		direction, stop_x, float(entry["stop_x_m"]), stop_tick, String(entry["stop_state"]),
		float(entry["camera_x_m"]), "at clamp" if bool(entry["camera_at_limit"]) else "free",
		str(entry["at_limit"])])
	cmd1.move_x = 0.0


## Both bodies against one wall: the pair's midpoint sits on the bound, so the camera should
## reach its own clamp — or not, which is the question.
func _camera_pair(direction: String) -> void:
	var dir := 1.0 if direction == "right" else -1.0
	var wall_x := BaseFighter.STAGE_RIGHT if dir > 0.0 else BaseFighter.STAGE_LEFT
	p1.reset_for_round(Vector2(wall_x - dir * arena.BODY_GAP, FLOOR_Y))
	p2.reset_for_round(Vector2(wall_x, FLOOR_Y))
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	cmd1.move_x = 0.0
	await _settle(24)
	var cam: Camera3D = arena.arena3d.camera
	var mid_px := (p1.global_position.x + p2.global_position.x) * 0.5
	report["camera_pair_" + direction] = {
		"p1_x": snappedf(p1.global_position.x, 0.1),
		"p2_x": snappedf(p2.global_position.x, 0.1),
		"mid_x_m": snappedf((mid_px - CENTER_X) / PX_PER_M, 0.001),
		"camera_x_m": snappedf(cam.global_position.x, 0.001),
		"camera_clamp_m": snappedf(Arena3D.CAMERA_MIN_X if dir < 0.0
			else Arena3D.CAMERA_MAX_X, 0.001),
		"camera_at_clamp": is_equal_approx(cam.global_position.x, Arena3D.CAMERA_MIN_X) \
			or is_equal_approx(cam.global_position.x, Arena3D.CAMERA_MAX_X),
		"camera_distance_m": snappedf(arena.arena3d.camera_distance(), 0.001),
	}
	print("[pair %s] mid %.3f m, camera %.3f m, clamp %.3f, at clamp %s" % [
		direction, float(report["camera_pair_" + direction]["mid_x_m"]),
		float(report["camera_pair_" + direction]["camera_x_m"]),
		float(report["camera_pair_" + direction]["camera_clamp_m"]),
		str(report["camera_pair_" + direction]["camera_at_clamp"])])


func _settle(ticks: int) -> void:
	for i in ticks:
		await physics_frame


func _write() -> void:
	report["notes"] = [
		"The walls are static bodies in TestArena.tscn; the walk code does not clamp.",
		"stop_x is where the centre of a 60 px-wide fighter rests against the 40 px wall.",
		"camera_x_m is the live Camera3D X; the clamp is Arena3D.CAMERA_MIN_X / CAMERA_MAX_X.",
	]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("\n[wrote] %s" % JSON_PATH)

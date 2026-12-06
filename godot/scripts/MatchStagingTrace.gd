class_name MatchStagingTrace
extends Node
## `&qa_trace=1` / `&qa_auto=right|left` — the owner's browser playtest, recorded tick by tick
## (PART XXVIII, 2026-12-06).
##
## The 2026-12-06 playtest: hold forward into L!ckshot and jump at him with air swing off.
## Both fighters look pinned in place, L!ckshot looks like he walks on the spot, the backdrop
## never moves, and the `&qa_lim` marker creeps toward his back until he can be jumped.
##
## This node exists to separate *what moves on screen* from *what moves in the world* without
## guessing. It writes one row per physics tick, after the arena's deferred push separation, and
## publishes the rows to `window.SC_ROWS`; a per-jump summary goes to `window.SC_JUMPS` and the
## loaded constants to `window.SC_INFO`, so a signed-out browser capture can read the same
## numbers the picture was drawn from.
##
## Every row carries: the raw forward input, Feedback's velocity as the FSM wrote it and his
## actual world displacement for the tick (`dx`, i.e. after the push separation and any wall
## collision), both bodies' world X and their projected screen X, L!ckshot's requested and
## actual movement, the live camera X, and the wall: its world X, the face of the 40 px
## StaticBody2D, the movement-limit X the marker quad is built on, and the screen X all three
## project to.
##
## `&qa_auto=right|left` replays the same controls: it presses the same `p1_right` / `p1_left`
## and `p1_jump` InputMap actions the keyboard drives, holding forward and jumping again the
## moment Feedback lands, until he is on the far side of L!ckshot. It exists because this
## cloud browser presents roughly one frame every 1.4 s, which cannot deliver a 60 Hz key
## press; the input values read by the fighter are the same ones a held key produces.
##
## Inert without `&qa_trace=1` / `&qa_auto=…`: TestArena never builds this node.

## 2D→3D mapping the arena and the marker use (Arena3D.PX_PER_M, centre column).
const PX_PER_M := 140.0
const CENTER_PX := 640.0
## The two 40 px StaticBody2D walls in TestArena.tscn and the body-centre stops the simulation
## clamps to (BaseFighter.STAGE_LEFT / STAGE_RIGHT).
const WALL_RIGHT_PX := 1260.0
const WALL_LEFT_PX := 20.0
const WALL_HALF_PX := 20.0
const LIMIT_RIGHT_PX := 1210.0
const LIMIT_LEFT_PX := 70.0
## Row every this many ticks, so a 600-tick run costs ~30 JS calls instead of 600.
const FLUSH_TICKS := 20
const MAX_ROWS := 8000

var arena: Node
var p1: BaseFighter = null
var p2: BaseFighter = null
var cam3d: Camera3D = null
var cam2d: Camera2D = null
var lines: Node = null

## "" = record only; "right" / "left" = replay the playtest toward that wall.
var mode := ""
## `&qa_wait=1`: hold the run (and the round reset) until the page sets `window.SC_GO = 1`, so a
## browser capture can start the run on cue instead of racing a 30 s replay.
var wait_for_go := false
var _go := false
var rounds: Node = null
## +1 = the right wall, -1 = the left wall. Set by `mode`.
var side := 1

var rows: Array = []
var jumps: Array = []
var done := false
var started := false

var _tick := 0
var _published := 0
var _since_flush := 0
var _pending := {}
var _prev_x1 := 0.0
var _prev_x2 := 0.0
var _prev_state := -1
var _jump: Dictionary = {}
var _jump_open := false
## Auto-driver state: one-tick jump press, so `is_action_just_pressed` sees exactly one press.
var _press_ticks := 0
var _jump_cooldown := 0
var _held_action: StringName = &""


func setup(arena_node: Node, drive: String = "", wait := false) -> void:
	name = "MatchStagingTrace"
	arena = arena_node
	mode = drive
	wait_for_go = wait
	side = -1 if mode == "left" else 1
	p1 = arena_node.p1
	p2 = arena_node.p2
	var arena3d: Node = arena_node.get("arena3d")
	if arena3d != null:
		cam3d = arena3d.get("camera") as Camera3D
	cam2d = arena_node.get("camera") as Camera2D
	# A run always opens on the shipped mid-stage face-off, whatever the boot frames did.
	if p1 != null and p2 != null:
		p1.reset_for_round(Vector2(420.0, 600.0))
		p2.reset_for_round(Vector2(860.0, 600.0))
		if side < 0:
			p1.reset_for_round(Vector2(860.0, 600.0))
			p2.reset_for_round(Vector2(420.0, 600.0))
		p1.face_toward(p2.global_position.x)
		p2.face_toward(p1.global_position.x)
	_prev_x1 = p1.global_position.x if p1 != null else 0.0
	_prev_x2 = p2.global_position.x if p2 != null else 0.0
	_prev_state = p1.state if p1 != null else -1
	# After the RoundController has reset both bodies, so the mirrored start is not overwritten.
	rounds = arena_node.get("rounds")
	if rounds != null and rounds.has_signal("round_started"):
		rounds.round_started.connect(_on_round_started)
	_publish_info()


## `&qa_auto=left` starts the mirror of the shipped face-off (Feedback 860, L!ckshot 420), so
## both runs begin at the same mid-stage 440 px spread and only the wall behind L!ckshot differs.
func _on_round_started(_round_index: int) -> void:
	if done or mode != "left" or p1 == null or p2 == null:
		return
	p1.global_position.x = 860.0
	p2.global_position.x = 420.0
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	_prev_x1 = p1.global_position.x
	_prev_x2 = p2.global_position.x


func _physics_process(_delta: float) -> void:
	if not started or p1 == null or p2 == null:
		return
	# `&qa_wait=1`: nothing is recorded and no round is reset until the page says go, so the
	# capture starts on a live frame instead of wherever the boot left the two bodies.
	if wait_for_go and not _go:
		if not _go_pressed():
			return
		_go = true
		if rounds != null and rounds.has_method("start_match"):
			rounds.start_match()
	_drive_auto()
	if not done:
		_capture_intent()
		call_deferred("_record")


func _go_pressed() -> bool:
	if not OS.has_feature("web"):
		return true
	return bool(JavaScriptBridge.eval("!!window.SC_GO", true))


# =========================================================================
# The same controls, applied through the same InputMap actions
# =========================================================================
func _drive_auto() -> void:
	if mode == "":
		return
	if done:
		_release_held()
		return
	var want: StringName = &"p1_right" if side > 0 else &"p1_left"
	if _held_action != want:
		_release_held()
		Input.action_press(want)
		_held_action = want
	# A press is released one tick later: BaseFighter reads `is_action_just_pressed`, and a
	# press that stayed down would jump again on the landing tick.
	if _press_ticks > 0:
		_press_ticks -= 1
		if _press_ticks == 0:
			Input.action_release(&"p1_jump")
	_jump_cooldown = maxi(0, _jump_cooldown - 1)
	var grounded: bool = p1.state == BaseFighter.State.IDLE or p1.state == BaseFighter.State.WALK
	if grounded and not p1.input_locked and _press_ticks == 0 and _jump_cooldown == 0:
		Input.action_press(&"p1_jump")
		_press_ticks = 1
		_jump_cooldown = 4


func _release_held() -> void:
	if _held_action != &"":
		Input.action_release(_held_action)
		_held_action = &""
	Input.action_release(&"p1_jump")


## Feedback has landed on the far side of L!ckshot, on the sand. The crossing is decided at the
## landing (the jump arc), not in mid-air, so a jump that passes over and comes back down on the
## same side is not a crossing.
func _has_crossed() -> bool:
	if p1.state != BaseFighter.State.IDLE and p1.state != BaseFighter.State.WALK:
		return false
	var delta := p1.global_position.x - p2.global_position.x
	return (side > 0 and delta > 10.0) or (side < 0 and delta < -10.0)


# =========================================================================
# One row per physics tick
# =========================================================================
func _capture_intent() -> void:
	_pending = {
		"s1": BaseFighter.STATE_LABEL[p1.state],
		"s2": BaseFighter.STATE_LABEL[p2.state],
		"in1": float(p1.command.move_x),
		"jp": bool(p1.command.jump),
		"vx1": p1.velocity.x,
		"vx2": p2.velocity.x,
		"in2": float(p2.command.move_x),
		"pre1": p1.global_position.x,
		"pre2": p2.global_position.x,
		"state": p1.state,
	}


func _record() -> void:
	if _pending.is_empty() or p1 == null or p2 == null:
		return
	var x1 := p1.global_position.x
	var x2 := p2.global_position.x
	# `dx` is the whole tick's world displacement (own move + separation); `sep` is only the
	# half the arena's deferred push separation added after the FSM had already moved.
	var dx1 := x1 - _prev_x1
	var dx2 := x2 - _prev_x2
	var sep1 := x1 - float(_pending["pre1"])
	var sep2 := x2 - float(_pending["pre2"])
	var wall_px := WALL_RIGHT_PX if side > 0 else WALL_LEFT_PX
	var face_px := wall_px - WALL_HALF_PX if side > 0 else wall_px + WALL_HALF_PX
	var limit_px := LIMIT_RIGHT_PX if side > 0 else LIMIT_LEFT_PX
	var cam_m := cam3d.position.x if cam3d != null else 0.0
	var row := {
		"i": _tick,
		"s1": _pending["s1"],
		"s2": _pending["s2"],
		"in1": _pending["in1"],
		"jp": _pending["jp"],
		"vx1": snappedf(float(_pending["vx1"]), 0.1),
		"dx1": snappedf(dx1, 0.01),
		"sep1": snappedf(sep1, 0.01),
		"x1": snappedf(x1, 0.01),
		"sx1": _screen_x(x1, 0.0),
		"in2": _pending["in2"],
		"vx2": snappedf(float(_pending["vx2"]), 0.1),
		"dx2": snappedf(dx2, 0.01),
		"sep2": snappedf(sep2, 0.01),
		"x2": snappedf(x2, 0.01),
		"sx2": _screen_x(x2, 0.0),
		"gap": snappedf(absf(x2 - x1), 0.01),
		"sol1": snappedf(p1.sole_height_m(), 0.001),
		"cam": snappedf(cam_m, 0.0001),
		"cam2d": snappedf(cam2d.global_position.x, 0.01) if cam2d != null else 0.0,
		"zoom": snappedf(cam2d.zoom.x, 0.0001) if cam2d != null else 0.0,
		"dist": snappedf(cam3d.position.z, 0.0001) if cam3d != null else 0.0,
		"wall": wall_px,
		"wface": face_px,
		"lim": limit_px,
		"wsx": _screen_x(wall_px, 0.0),
		"wfsx": _screen_x(face_px, 0.0),
		"lsx": _screen_x(limit_px, 0.0),
	}
	if rows.size() < MAX_ROWS:
		rows.append(row)
	_track_jump(row)
	_prev_x1 = x1
	_prev_x2 = x2
	_prev_state = int(_pending["state"])
	_pending = {}
	_tick += 1
	_since_flush += 1
	# The crossing is checked AFTER the row and the jump summary are stored, so the landing that
	# ends the run is always in the file.
	if not done and _has_crossed():
		done = true
		_release_held()
		_publish()
		return
	if _since_flush >= FLUSH_TICKS:
		_publish()
	else:
		_publish_jumps()


## Screen X of a 2D arena column on the fighting plane, through the live Camera3D — the same
## projection the renderer uses for the billboards and for the marker quad.
func _screen_x(px: float, y_m: float) -> float:
	if cam3d == null or not cam3d.is_inside_tree():
		return 0.0
	var at := Vector3((px - CENTER_PX) / PX_PER_M, y_m, 0.0)
	return snappedf(cam3d.unproject_position(at).x, 0.1)


# =========================================================================
# Per-jump summary: takeoff → contact → landing
# =========================================================================
func _track_jump(row: Dictionary) -> void:
	var was_airborne := _jump_open
	var state_name := String(row["s1"])
	if not was_airborne and bool(row["jp"]) and state_name == "JUMP":
		_jump_open = true
		_jump = {
			"n": jumps.size() + 1,
			"takeoff_tick": int(row["i"]),
			"in_at_takeoff": row["in1"],
			"x1_at_takeoff": row["x1"],
			"x2_at_takeoff": row["x2"],
			"vx_takeoff": row["vx1"],
			"cam_at_takeoff": row["cam"],
			"marker_at_takeoff": row["lsx"],
			"wall_at_takeoff": row["wsx"],
			"gap_min": row["gap"],
			"req2": 0.0,
			"act2": 0.0,
			"sep_ticks": 0,
			"vx_before_contact": row["vx1"],
			"vx_after_contact": row["vx1"],
			"contact_tick": -1,
			"contact_x1": 0.0,
			"contact_gap": 0.0,
		}
	if _jump_open:
		_jump["gap_min"] = minf(float(_jump["gap_min"]), float(row["gap"]))
		_jump["req2"] = float(_jump["req2"]) + float(row["in2"]) * p2.walk_speed / 60.0
		_jump["act2"] = float(_jump["act2"]) + float(row["dx2"])
		# The actual world velocity of the last airborne tick, before any push separation moves
		# him: this is what "velocity before the collision" means for a landing on L!ckshot.
		_jump["vx_before_contact"] = snappedf(float(row["dx1"]) * 60.0, 0.1)
		if absf(float(row["sep1"])) > 0.001 or absf(float(row["sep2"])) > 0.001:
			_jump["sep_ticks"] = int(_jump["sep_ticks"]) + 1
			if int(_jump["contact_tick"]) < 0:
				_jump["contact_tick"] = int(row["i"])
				_jump["contact_x1"] = row["x1"]
				_jump["contact_gap"] = row["gap"]
				_jump["vx_after_contact"] = snappedf(float(row["dx1"]) * 60.0, 0.1)
	if was_airborne and state_name != "JUMP":
		_jump_open = false
		var crossed := (float(row["x1"]) - float(row["x2"])) * side > 0.0
		_jump["landing_tick"] = int(row["i"])
		_jump["landed_state"] = state_name
		_jump["x1_at_land"] = row["x1"]
		_jump["x2_at_land"] = row["x2"]
		_jump["gap_at_land"] = row["gap"]
		_jump["sx1_at_land"] = row["sx1"]
		_jump["sx2_at_land"] = row["sx2"]
		_jump["cam_at_land"] = row["cam"]
		_jump["marker_at_land"] = row["lsx"]
		_jump["wall_at_land"] = row["wsx"]
		_jump["crossed"] = crossed
		_jump["travel_x1"] = snappedf(float(row["x1"]) - float(_jump["x1_at_takeoff"]), 0.01)
		_jump["travel_x2"] = snappedf(float(row["x2"]) - float(_jump["x2_at_takeoff"]), 0.01)
		jumps.append(_jump)
		_jump = {}


# =========================================================================
# Publishing
# =========================================================================
func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var fresh: Array = rows.slice(_published)
	_published = rows.size()
	if not fresh.is_empty():
		JavaScriptBridge.eval(
			"window.SC_ROWS=(window.SC_ROWS||[]).concat(%s);" % JSON.stringify(fresh), true)
	_publish_jumps()


func _publish_jumps() -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval(
		"window.SC_JUMPS=%s;window.SC_DONE=%s;" % [JSON.stringify(jumps), "true" if done else "false"],
		true)


func _publish_info() -> void:
	if not OS.has_feature("web"):
		return
	var sparring: Node = arena.get("sparring") if arena != null else null
	var arena3d: Node = arena.get("arena3d") if arena != null else null
	var info := {
		"mode": mode,
		"side": side,
		"p1_key": String(p1.fighter_key) if p1 != null else "",
		"p2_key": String(p2.fighter_key) if p2 != null else "",
		"jump_forward_speed": p1.jump_forward_speed if p1 != null else 0.0,
		"jump_apex_height": p1.jump_apex_height if p1 != null else 0.0,
		"jump_air_ticks": p1.jump_air_ticks if p1 != null else 0,
		"jump_velocity": p1.jump_velocity if p1 != null else 0.0,
		"gravity": p1.gravity if p1 != null else 0.0,
		"walk_speed": p1.walk_speed if p1 != null else 0.0,
		"p2_walk_speed": p2.walk_speed if p2 != null else 0.0,
		"air_swing": arena.air_swing != null if arena != null else false,
		"qa_park": arena.get("_qa_park") if arena != null else 0.0,
		"time_scale": Engine.time_scale,
		"ai_mode": sparring.mode_name() if sparring != null else "",
		"ai_index": sparring.mode_index() if sparring != null else -1,
		"ai_preset": String(sparring.profile_id()) if sparring != null else "",
		"plate": arena3d.night_plate_path() if arena3d != null else "",
		"wall_right_px": WALL_RIGHT_PX,
		"limit_right_px": LIMIT_RIGHT_PX,
		"wall_left_px": WALL_LEFT_PX,
		"limit_left_px": LIMIT_LEFT_PX,
		"px_per_m": PX_PER_M,
	}
	JavaScriptBridge.eval("window.SC_INFO=%s;" % JSON.stringify(info), true)

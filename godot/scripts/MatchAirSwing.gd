class_name MatchAirSwing
extends Node
## `&airswing=1` — the preview air mic swing's per-tick recorder (PART XXVI, 2026-12-06).
##
## Two jobs, both read-only for the fight: it arms Feedback's temporary swing volume once
## (`BaseFighter.arm_air_swing()`) and it records one row per physics tick from takeoff to the
## first grounded frame, publishing the trace to `window.SC_AW` so a signed-out capture can
## measure the arc without OCR or a keyboard. Nothing here writes a position, a state, a
## timer, a hitbox or a damage value; the swing itself lives in `BaseFighter`.
##
## Inert without its parameter: `TestArena` only builds this node when the URL asked for it.

## One jump is ~44 ticks; 240 rows covers a jump plus its landing and a settled second.
const MAX_ROWS := 240
## Standing figure height and the airborne drawing's height, in metres, both sunk to the sole.
## Used only to report a crown row; the live audits already use these two numbers.
const STAND_HEIGHT_M := 1.542
const AIR_HEIGHT_M := 1.479

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var rows: Array = []
var _armed := false
var _published := false
var _takeoff_x := 0.0
var _takeoff_side := 0.0
var _first_side_change := -1
var _hit_tick := -1


func setup(arena_node: Node) -> void:
	name = "MatchAirSwing"
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	if p1 == null or p2 == null:
		return
	p1.arm_air_swing()


func _physics_process(_delta: float) -> void:
	if p1 == null or p2 == null or _published:
		return
	if not p1.qa_air_swing:
		return
	var jumping := p1.state == BaseFighter.State.JUMP
	if jumping and not _armed:
		_armed = true
		_takeoff_x = p1.global_position.x
		_takeoff_side = signf(_takeoff_x - p2.global_position.x)
	if not _armed:
		return
	if rows.size() >= MAX_ROWS:
		_finish()
		return
	var row := _row()
	rows.append(row)
	if _first_side_change < 0 and float(row["rel"]) != _takeoff_side:
		_first_side_change = int(row["t"])
	if _hit_tick < 0 and bool(row["swing_hit"]):
		_hit_tick = int(row["t"])
	if not jumping:
		_finish()


func _row() -> Dictionary:
	var swing := p1.air_swing_rect()
	var side := signf(p1.global_position.x - p2.global_position.x)
	var pull := 0.0
	if swing.size.x > 0.0:
		pull = swing.intersection(p2.hurt_rect()).get_area()
	return {
		"t": p1.state_frame,
		"x1": snappedf(p1.global_position.x, 0.1),
		"x2": snappedf(p2.global_position.x, 0.1),
		"gap": snappedf(absf(p1.global_position.x - p2.global_position.x), 0.1),
		"rel": side,
		"sole_m": snappedf(p1.sole_height_m(), 0.001),
		"sole_row": snappedf(_row_of(p1), 0.1),
		"crown_row": snappedf(_row_of_y(p1, _height_of(p1)), 0.1),
		"mic_row": snappedf(_row_of_rect_top(swing), 0.1),
		"face1": p1.facing,
		"face2": p2.facing,
		"s1": BaseFighter.STATE_LABEL[p1.state],
		"s2": BaseFighter.STATE_LABEL[p2.state],
		"swing": swing.size.x > 0.0,
		"swing_hit": swing.size.x > 0.0 and pull > 0.0,
		"swing_x": snappedf(swing.position.x, 0.1) if swing.size.x > 0.0 else 0.0,
		"hurt_overlap_px2": snappedf(pull, 1.0),
	}


func _finish() -> void:
	_published = true
	var payload := {
		"rows": rows,
		"summary": {
			"takeoff_x": snappedf(_takeoff_x, 0.1),
			"takeoff_side": _takeoff_side,
			"side_change_tick": _first_side_change,
			"hit_tick": _hit_tick,
			"swings": p1._aw_swings,
			"landing_tick": rows.size() - 1,
			"aw_start": p1.qa_aw_start,
			"aw_active": p1.qa_aw_active,
			"aw_offset": [p1.qa_aw_offset.x, p1.qa_aw_offset.y],
			"aw_size": [p1.qa_aw_size.x, p1.qa_aw_size.y],
		},
	}
	if OS.has_feature("web"):
		var body := JSON.stringify(payload)
		JavaScriptBridge.eval("window.SC_AW=%s" % body, true)
	print("[airswing] %d rows, side change on tick %d, hit on tick %d (start %d, active %d)" % [
		rows.size(), _first_side_change, _hit_tick, p1.qa_aw_start, p1.qa_aw_active])


## The fighter's own origin row on screen, i.e. the sole row at the height it is drawn.
func _row_of(f: BaseFighter) -> float:
	return _row_of_y(f, 0.0)


func _row_of_y(f: BaseFighter, height_m: float) -> float:
	var cam := _camera()
	if cam == null:
		return -1.0
	var wp: Vector3 = Arena3D.px_to_world(f.global_position)
	return cam.unproject_position(Vector3(wp.x, wp.y + height_m, 0.0)).y


func _row_of_rect_top(rect: Rect2) -> float:
	if rect.size.x <= 0.0:
		return -1.0
	var cam := _camera()
	if cam == null:
		return -1.0
	return cam.unproject_position(Arena3D.px_to_world(Vector2(rect.get_center().x, rect.position.y))).y


func _height_of(f: BaseFighter) -> float:
	return AIR_HEIGHT_M if f.state == BaseFighter.State.JUMP else STAND_HEIGHT_M


func _camera() -> Camera3D:
	if arena == null or arena.arena3d == null:
		return null
	return arena.arena3d.camera

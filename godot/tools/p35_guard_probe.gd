extends SceneTree
## PART XXXV diagnostic: does the `&jump_cross=1` back-walk rule actually answer YES while the
## body is over the jumper? Prints the exact inputs the rule reads, per tick, for one jump.

const QAMatch := preload("res://tools/qa_match.gd")
const CENTER_PX := 640.0
const FLOOR_Y := 600.0

var arena: Node = null
var cmd1 := BaseFighter.Command.new()
var half := 50.0
var hold := true
var latch := true


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		var text := String(arg)
		if text.begins_with("--gap="):
			half = float(text.substr(6)) * 0.5
		elif text == "--latch-only":
			hold = false
		elif text == "--hold-only":
			latch = false
	_run()


func _run() -> void:
	arena = await QAMatch.boot(self, &"feedback", &"lickshot", 1, false)
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	arena.fighter_2d = true
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = cmd1
	arena.qa_set_jump_cross_parts(hold, latch)
	print("guard after arm: p1=%s p2=%s" % [str(p1.jump_cross_guard), str(p2.jump_cross_guard)])
	arena.qa_set_jump_overrides(0.30, 220.0, 0.0)
	var x1 := CENTER_PX - half
	var x2 := CENTER_PX + half
	p1.reset_for_round(Vector2(x1, FLOOR_Y))
	p2.reset_for_round(Vector2(x2, FLOOR_Y))
	p1.face_toward(x2)
	p2.face_toward(x1)
	# Exactly what a sweep trial does before it settles: a fresh AI decision state.
	arena.sparring.brain.reset_for_round()
	for i in 6:
		await physics_frame
	var g0 := absf(p1.global_position.x - p2.global_position.x)
	print("takeoff gap %.1f, p2 guard flag %s, opponent set %s" % [
		g0, str(p2.jump_cross_guard), str(p2.duel_opponent != null)])
	cmd1.move_x = 1.0
	cmd1.set(&"jump", true)
	await physics_frame
	cmd1.set(&"jump", false)
	for t in 44:
		await physics_frame
		var d := p1.sole_height_m()
		var blocked := p2._jump_over_blocks_backwalk(p2.command.move_x)
		print("t%02d  p1.sole %.3f  dx %+6.1f  p2.move_x %+.0f  p2.%s  blocked=%s" % [
			t + 1, d, p2.global_position.x - p1.global_position.x, p2.command.move_x,
			BaseFighter.STATE_LABEL[p2.state], str(blocked)])
	await QAMatch.close(self, arena)
	quit(0)

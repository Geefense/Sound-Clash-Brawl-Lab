extends SceneTree
## Jump headroom input (PART S): how high does the shipped fighter actually go?
##
## The sprite stage has no jump, so "does a jump fit the framing" needs the match's own number, not
## a guess. This boots the real 3D match through the QA harness, launches p1 with the fighter's own
## `jump_velocity` under its own `gravity`, and records the highest body point it reaches in world
## metres. Read the figure into `sprite_stage_check.gd` (JUMP_APEX_M) and the camera headroom check
## compares it against the frame.

const QAMatch := preload("res://tools/qa_match.gd")
const PX_PER_M := 140.0


func _initialize() -> void:
	_run()


func _run() -> void:
	var arena = await QAMatch.boot(self, &"feedback", &"lickshot", 2)
	var p1: BaseFighter = arena.p1
	p1.input_locked = false
	p1.use_local_input = false
	var start: float = p1.global_position.y
	# Clear the floor and the FSM first, so `_tick_jump` is what is driving the body.
	p1.state = BaseFighter.State.JUMP
	p1.velocity.y = p1.jump_velocity
	var peak := start
	var frames := 0
	for i in 240:
		await physics_frame
		frames += 1
		peak = minf(peak, p1.global_position.y)
		if frames > 4 and p1.is_on_floor() and p1.global_position.y >= start - 1.0:
			break
	var rise_px: float = start - peak
	print("[jump] jump_velocity %.0f px/s  gravity %.0f px/s^2  flight %d frames" % [
		p1.jump_velocity, p1.gravity, frames])
	print("[jump] ground y %.1f px, apex y %.1f px, rise %.1f px = %.3f m (%.0f px per m)" % [
		start, peak, rise_px, rise_px / PX_PER_M, PX_PER_M])
	print("[jump] crown at apex: %.3f m above the sand (fighter is 1.542 m tall)" % [
		rise_px / PX_PER_M + 1.542])
	await QAMatch.close(self, arena)
	quit(0)

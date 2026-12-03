class_name MatchQaSequence
extends Node
## `&qa_seq=1` — a deterministic capture sequence for the real match (2026-12-04).
##
## Inert without its parameter: nothing constructs this node unless the URL asked for it. It
## presses the same `Command` fields the sparring controller and the InputMap fill — no hitbox,
## hurtbox, damage, hitstun, hitstop, spacing or timing value is read for a write.
##
## The sequence, run once the round's attack gate opens (`RoundController.Phase.FIGHTING`):
##   1. Feedback throws K (BOX) twice, so the first and second use of that chain are both on
##      screen and both measured.
##   2. L!ckshot lands a light hit on Feedback, twice.
##   3. L!ckshot lands a heavy hit on Feedback, twice.
##   4. Feedback blocks a heavy, twice (guard held, exactly as holding S does).
##   5. Feedback is K.O.'d, so round 2 starts on its own.
##
## Every step is staged at the 160 px neutral spacing the reach checks already use, waits for
## its attack to finish, records the defender's health delta, and publishes its name into
## `window.SC_QA` so a capture harness knows which action is on screen without OCR. Feedback is
## driven from here for the duration (local input off, restored at the end) and the sparring
## controller is paused, because P2's command is the sparring controller's to write otherwise.

enum Stage { WAIT_GATE, STAGE, FIRE, WATCH, SETTLE, WAIT_ROUND2, FINISHED }

## The 160 px spacing `_check_heavy_reach`/`_check_punch_reach` land at on the real arena.
const SPACING := 160.0
const LEVEL_X := 500.0
const FLOOR_Y := 600.0
## Frames the press is held while waiting for the attack to be accepted (a press can land on a
## tick the fighter cannot act on).
const FIRE_TICKS := 10
## Quiet frames after the attack ends, so the next step starts from a settled stance.
const SETTLE_TICKS := 12
## Hard cap on one step, so a whiffed stage can never hang the capture.
const STEP_TIMEOUT := 120
## Frames to wait for round 2 after the K.O. (round over 2.4 s + announce 1.8 s at 60 fps).
const ROUND2_TIMEOUT := 600

const STEPS := [
	{"tag": "feedback_k_1", "actor": &"p1", "move": "heavy", "guard": false, "ko": false},
	{"tag": "feedback_k_2", "actor": &"p1", "move": "heavy", "guard": false, "ko": false},
	{"tag": "lickshot_light_1", "actor": &"p2", "move": "light", "guard": false, "ko": false},
	{"tag": "lickshot_light_2", "actor": &"p2", "move": "light", "guard": false, "ko": false},
	{"tag": "lickshot_heavy_1", "actor": &"p2", "move": "heavy", "guard": false, "ko": false},
	{"tag": "lickshot_heavy_2", "actor": &"p2", "move": "heavy", "guard": false, "ko": false},
	{"tag": "feedback_block_heavy_1", "actor": &"p2", "move": "heavy", "guard": true, "ko": false},
	{"tag": "feedback_block_heavy_2", "actor": &"p2", "move": "heavy", "guard": true, "ko": false},
	{"tag": "feedback_ko", "actor": &"p2", "move": "heavy", "guard": false, "ko": true},
]

var p1: BaseFighter = null
var p2: BaseFighter = null
var rounds: RoundController = null
var sparring: Node = null

var done := false
var stage: int = Stage.WAIT_GATE
var index := 0
var current_tag: String = "wait_gate"
var log: Array = []

var _ticks := 0
## Worst rendered-frame time, in milliseconds, seen during the current step. `_physics_process`
## can run several times per drawn frame, so this samples the process delta (the frame the
## player actually saw) and keeps the worst one.
var _step_max_ms := 0.0
var _defender_health := 0
var _saw_block := false
var _saw_hitstun := false
var _started := false
var _cmd1 := BaseFighter.Command.new()
var _cmd2 := BaseFighter.Command.new()


func setup(arena_node: Node) -> void:
	name = "MatchQaSequence"
	p1 = arena_node.p1
	p2 = arena_node.p2
	rounds = arena_node.rounds
	sparring = arena_node.sparring
	if p1 == null or p2 == null:
		done = true
		return
	# Feedback is driven by the script table below. Restored when the sequence finishes.
	p1.use_local_input = false
	p1.command = _cmd1
	p2.command = _cmd2
	_blank(_cmd1)
	_blank(_cmd2)
	if sparring != null:
		sparring.set_process(false)
		sparring.set_physics_process(false)
	_publish()


func is_done() -> bool:
	return done


## One entry per step: {tag, actor, move, damage, blocked, hitstun, started}.
func log_entries() -> Array:
	return log.duplicate()


func _physics_process(_delta: float) -> void:
	if done:
		return
	_ticks += 1
	_step_max_ms = maxf(_step_max_ms, get_process_delta_time() * 1000.0)
	match stage:
		Stage.WAIT_GATE:
			_wait_gate()
		Stage.STAGE:
			_stage_step()
		Stage.FIRE:
			_fire_step()
		Stage.WATCH:
			_watch_step()
		Stage.SETTLE:
			_settle_step()
		Stage.WAIT_ROUND2:
			_wait_round2()


func _wait_gate() -> void:
	if rounds == null or rounds.phase != RoundController.Phase.FIGHTING:
		return
	# A few frames after FIGHT! so neither fighter is still landing the round-reset pose.
	if _ticks < 12:
		return
	if not (_settled(p1) and _settled(p2)):
		return
	_ticks = 0
	stage = Stage.STAGE


func _stage_step() -> void:
	var step: Dictionary = STEPS[index]
	current_tag = String(step["tag"])
	# `BaseFighter._physics_process` allocates a fresh `Command` every tick while `input_locked`
	# (the round announce), so the scripted instances are installed HERE, once the gate is open,
	# instead of only in `setup()`.
	p1.command = _cmd1
	p2.command = _cmd2
	_blank(_cmd1)
	_blank(_cmd2)
	_place()
	_blank(_cmd1)
	_cmd1.guard = bool(step["guard"])
	var attacker: BaseFighter = p1 if step["actor"] == &"p1" else p2
	var defender: BaseFighter = p2 if attacker == p1 else p1
	_saw_block = false
	_saw_hitstun = false
	_started = false
	if bool(step["ko"]):
		# Stage the K.O. itself: one point of health left, so the heavy that lands next is
		# lethal. No damage number, resist or state rule is changed.
		p1.health = 1
		p1.health_changed.emit(p1.health, p1.max_health)
	# After the staging above, so the K.O. step's damage is the strike's and not the staging's.
	_defender_health = int(defender.health)
	_publish()
	_ticks = 0
	stage = Stage.FIRE


func _fire_step() -> void:
	var step: Dictionary = STEPS[index]
	var attacker: BaseFighter = p1 if step["actor"] == &"p1" else p2
	var cmd := _cmd1 if attacker == p1 else _cmd2
	_blank(cmd)
	cmd.guard = bool(step["guard"])
	cmd.set(String(step["move"]), true)
	if attacker.attack_tick() >= 0:
		_started = true
		# One press, one attack: a field left true would fire a second (and third) attack the
		# moment the first one returns to IDLE, which made every step repeat K until the cap.
		_blank(cmd)
		_ticks = 0
		stage = Stage.WATCH
		return
	if _ticks > FIRE_TICKS:
		_record(attacker)
		_ticks = 0
		stage = Stage.SETTLE


func _watch_step() -> void:
	var step: Dictionary = STEPS[index]
	var attacker: BaseFighter = p1 if step["actor"] == &"p1" else p2
	var defender: BaseFighter = p2 if attacker == p1 else p1
	# `guarding` is cleared by the state change into HITSTUN, so the block reading comes from the
	# stun's own block flag (read-only) plus the state the fighter is in.
	if bool(defender.get("_stun_is_block")) and defender.state == BaseFighter.State.HITSTUN:
		_saw_block = true
	if defender.state == BaseFighter.State.HITSTUN:
		_saw_hitstun = true
	var attacker_done := attacker.attack_tick() < 0 and _settled(attacker)
	if (attacker_done and _ticks > 8) or _ticks > STEP_TIMEOUT:
		_record(attacker)
		_ticks = 0
		stage = Stage.WAIT_ROUND2 if bool(step["ko"]) else Stage.SETTLE


func _settle_step() -> void:
	_blank(_cmd1)
	_blank(_cmd2)
	if _ticks < SETTLE_TICKS:
		return
	_ticks = 0
	index += 1
	if index >= STEPS.size():
		stage = Stage.WAIT_ROUND2
		return
	stage = Stage.STAGE


func _wait_round2() -> void:
	if rounds != null and rounds.round_index >= 1:
		_finish()
		return
	if _ticks > ROUND2_TIMEOUT:
		_finish()


func _finish() -> void:
	done = true
	stage = Stage.FINISHED
	current_tag = "round_2"
	_blank(_cmd1)
	_blank(_cmd2)
	if p1 != null:
		p1.use_local_input = true
	if sparring != null:
		sparring.set_process(true)
		sparring.set_physics_process(true)
	print("[qa_seq] done: %d steps, round_index %d, banner '%s'" % [
		log.size(), rounds.round_index if rounds != null else -1,
		rounds.banner if rounds != null else ""])
	_publish()


func _record(attacker: BaseFighter) -> void:
	var step: Dictionary = STEPS[index]
	var defender: BaseFighter = p2 if attacker == p1 else p1
	var entry := {
		"tag": current_tag,
		"actor": String(step["actor"]),
		"move": String(step["move"]),
		"damage": _defender_health - int(defender.health),
		"blocked": _saw_block,
		"hitstun": _saw_hitstun,
		"started": _started,
		"max_ms": _step_max_ms,
	}
	_step_max_ms = 0.0
	log.append(entry)
	print("[qa_seq] %-24s dmg %2d  blocked %s  hitstun %s" % [
		current_tag, entry["damage"], str(_saw_block), str(_saw_hitstun)])


func _settled(fighter: BaseFighter) -> bool:
	return fighter != null and fighter.attack_tick() < 0 \
		and fighter.state in [BaseFighter.State.IDLE, BaseFighter.State.WALK, BaseFighter.State.CROUCH]


## Both bodies at the neutral spacing the reach checks use, facing each other. Staging only:
## the round's own separation step never moves a body that is 160 px away.
func _place() -> void:
	p1.velocity = Vector2.ZERO
	p2.velocity = Vector2.ZERO
	p1.global_position = Vector2(LEVEL_X, FLOOR_Y)
	p2.global_position = Vector2(LEVEL_X + SPACING, FLOOR_Y)
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)


## Clear every field of a Command in place. No allocation per tick: the same instances are
## reused for the whole sequence.
func _blank(cmd: BaseFighter.Command) -> void:
	cmd.move_x = 0.0
	cmd.jump = false
	cmd.guard = false
	cmd.crouch = false
	cmd.light = false
	cmd.heavy = false
	cmd.tump = false
	cmd.upper_box = false
	cmd.taunt = false
	cmd.grab = false


## Mirror the step name into the page, so a capture harness can screenshot each action without
## reading pixels or guessing at wall-clock timings.
func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var payload := {
		"tag": current_tag,
		"step": index,
		"steps": STEPS.size(),
		"done": done,
		"phase": int(rounds.phase) if rounds != null else -1,
		"banner": rounds.banner if rounds != null else "",
		"round_index": rounds.round_index if rounds != null else -1,
		"log": log,
	}
	JavaScriptBridge.eval("window.SC_QA=%s" % JSON.stringify(payload), true)

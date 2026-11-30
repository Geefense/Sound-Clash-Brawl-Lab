extends Node3D
## BOX practice drill (preview only: `?sprite=1&shot=night_painted&drill=1`).
##
## The owner's ask: control Feedback, press K, and throw the approved pitcher BOX at a
## stationary defender on the painted Night stage — with the REAL heavy input and the REAL
## combat resolution. So nothing here re-implements a hit. `p1` and `p2` are the shipped
## `BaseFighter.tscn`, the throw is a real K key event through the shipped `p1_heavy` action,
## and the shipped BOX data decides everything: 9 startup / 4 active / 18 recovery, the
## 108 x 54 px hitbox at x 96, 15 damage, 22 ticks of hitstun, the 260 px/s knockback and the
## 6-tick hitstop on both bodies (`BaseFighter.HITSTOP_TICKS[&"strong"]`).
##
## What this node adds is only what a practice drill needs:
##
##   * the pose track. The seven drawings of the approved sequence are selected from the
##     ATTACK's own state frame, not from a second clock: startup frame 0…8 walks the knee-lift
##     settle (0/1/2), the stride (3–5) and the plant (6–8), the first active frame is the palm
##     contact drawing, and recovery is the follow-through. So the palm reaches contact on
##     combat tick 9 in the default A · 333 timing, and a hitstop freeze holds the contact
##     drawing for exactly as long as the simulation is frozen.
##   * a stationary, non-attacking defender. It has no input, no AI and no guard; its hurtbox
##     is the shipped 70 x 170 px rectangle, and its illustrated idle → hitstun poses are read
##     from its own state, so the recoil on screen is the one the combat rules produced.
##   * two repeatable attempts, set from the attack's own reach rather than from a guess:
##     160 px is the live suite's neutral spacing (inside the hitbox), and Reset re-marks both
##     fighters at 196 px, where the hurtbox's near edge is 11 px past the hitbox's far edge.
##     Reset flips between the two, so attempt 1 lands, attempt 2 misses, and pressing it again
##     brings attempt 1 back.
##
## The stage keeps its approved fight camera, painted Night plate, graded drawings and contact
## shadow: this node drives the stage's own `sprite` node and `_apply_contact_shadow()`, and
## only adds the defender's sprite and shadow. No spark, note, callout or shockwave is built.
##
## No shared combat timing, hitbox, damage or hitstop value is changed for this drill.

const FIGHTER_SCENE := preload("res://scenes/BaseFighter.tscn")
## The two drill-only drawings, graded with the same bake the seven BOX frames use
## (`tools/bake_night_fighter_grade.py`): the delivered idle (the aligned pack's `01_idle`,
## byte for byte) and the delivered hitstun pose. Without them the ready stance and the
## defender would sit on a different night value than the BOX.
const TEX_IDLE_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/idle_01.png")
const TEX_HITSTUN_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/16_gut_punch.png")

## The arena's own units: `BaseFighter` lives on the 140 px = 1 m stage with the floor line at
## y 600. The drill maps that plane onto this preview's z 0 fighter line, so the illustrated
## actor and the defender stand where a match would put them.
const PX_PER_M := 140.0
const FLOOR_Y := 600.0
const START_X := 640.0

## The attack's own reach, not a new one. BOX's hitbox is 108 px wide centred at x 96, so its
## far edge is 150 px from the attacker; the defender's hurtbox is 70 px wide (±35), so a
## contact needs 7 px … 185 px of separation.
##   160 px — the live suite's neutral spacing, comfortably inside.
##   196 px — the hurtbox's near edge (161 px) is 11 px beyond the hitbox's far edge (150 px).
const IN_REACH_PX := 160.0
const OUT_OF_REACH_PX := 196.0

## ---- PROPOSED RECTS (`?rects=1`, drill only; OFF by default) -------------------------------
## The switch swaps the shipped BOX attack rect for the measured palm and gives the defender a
## hurt box from its own drawing's alpha. Damage, hitstun, hitstop and the 9 / 4 / 18 window do
## not change; with the switch off nothing here is applied and the drill is the da93fcc drill.
## The two spacings are re-derived from the measured rects so the palm lands with at least half
## its area on the defender at attempt 1 and misses by a clear margin at attempt 2.
const RECTS_HIT_OVERLAP := 0.60
const RECTS_MISS_MARGIN := 24.0

## The aligned pack's own grounding (the manifest's 1536 x 1024 canvas, 488 px standing figure,
## anchor row 900) — the same one-pixel-scale-per-art-set rule the preview loop documents.
const PACK_FIGURE_PX := 488.0
const PACK_PIXEL_SIZE := 1.542 / 488.0
const PACK_PIVOT := Vector2(768.0, 900.0)
## The drawing index that is not a BOX drawing: the ready stance (and every non-attack state).
const IDLE_DRAWING := 7

## The contact shadow the preview already draws for the actor at Night, reused for the defender.
const SHADOW_INK := Color(0.15, 0.11, 0.08, 1.0)
const DEFENDER_SOLE_M := 0.20
const SHADOW_Z := 0.02
const SHADOW_CORE_OPACITY := 0.72
const SHADOW_WIDE_OPACITY := 0.26

## ---- CANDIDATE (owner review): the BACK Clarks' contact shadow --------------------------------
## The approved contact shadow follows the LEAD sole from tick 9, so the back shoe has no cast
## shadow of its own and its sole edge meets bare sand. This second, fainter ellipse is drawn
## only while the lead sole carries the BOX, and only under the part of the back sole that is on
## the sand.
##
## Measured from the shipped drawings' own alpha with the bottom-band, per-column method in
## `tools/box_pose_measure.py`: the GROUNDED span is the run of sole columns whose lowest row is
## within 2 cm of that drawing's own pivot row. Everything outside that span stays bare sand, so
## a lifted toe or heel keeps its visible gap.
##   drawing 5, box_04_contact: grounded canvas x 563–611 (pivot x 901)
##       toe tip 557 is 2.8 cm up, heel edge 614 is 1.9 cm up, mid-sole 3 px above the pivot row
##   drawing 6, box_05_followthrough: grounded canvas x 573–598 (pivot x 912)
##       toe up 4–6 cm, heel up 12 cm — the foot is pivoting on the ball by then
##
## The quad lies flat on the sand, so `z` is its seat depth: pulling it back a little lifts its FAR
## edge on screen, which is what makes it meet the sole edge instead of floating in front of the
## shoe. Opacity is well under the lead core's 0.72 so the lead foot keeps the strongest shadow.
## Width is the grounded span exactly (48 and 26 canvas px); depth is longer than it is wide
## because this camera sees the sand almost edge-on, so the pool's near edge is the only part of
## it the shoe does not cover.
const REAR_SHADOW := {
	5: {"anchor": -0.992, "half_w": 0.085, "half_h": 0.075, "z": 0.030},
	6: {"anchor": -1.032, "half_w": 0.050, "half_h": 0.060, "z": 0.030},
}
const REAR_SHADOW_OPACITY := 0.36
## Tighter than the lead's wide layer (0.95), so the falloff is quick.
const REAR_SHADOW_SOFTNESS := 0.50
const REAR_SHADOW_Y := 0.0075

## The drill's own InputMap prefix. BaseFighter's local-input poll asks for `<prefix><suffix>`
## on every command, so the drill registers that set and binds exactly ONE event: K on the heavy
## action. The real heavy input path runs unchanged (K → action → latch → `_start_attack(&"strong")`),
## and because no movement, jump, guard, crouch, taunt or grab action has an event, Feedback
## stays on his mark with the shared `p1_*` defaults untouched. Nothing in BaseFighter.gd changed
## for this drill.
const DRILL_PREFIX := "drill_"
const TEX_POINT := preload("res://assets/sprites/legacy_feedback/09_point.png")
const DRILL_LIGHT := "drill_light"
const DRILL_HEAVY := "drill_heavy"
const DRILL_INPUTS := ["left", "right", "jump", "guard", "light", "heavy", "tump",
	"upper_box", "crouch", "taunt", "grab"]

var stage: Node3D = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var world: Node2D = null
var defender_sprite: Sprite3D = null
var defender_core: MeshInstance3D = null
var defender_wide: MeshInstance3D = null
## The candidate back-shoe contact shadow (see REAR_SHADOW).
var rear_shadow: MeshInstance3D = null

## `[{index, texture, anchor, px, pose, start}, …]` — the stage's own seven approved drawings,
## handed over at build so the drill can never place the art differently from the review loop.
var _drawings: Array = []
## Which spacing the next attempt starts from. FALSE = in reach (attempt 1).
var _out_of_reach: bool = false

## `?rects=1` / the drill's HUD button. OFF at boot, so a plain drill link is unchanged.
var rects_on: bool = false
## The shipped BOX rect, kept aside so switching the proposals off restores it exactly.
var _shipped_strong: Dictionary = {}
## One measured HURT rect per BOX drawing (index-aligned with `_drawings`), in match px
## relative to Feedback's root, measured from that drawing's own alpha by the overlay.
var _hurt_rects: Array = []
## The palm's proposed ATTACK rect (middle of the palm to the fingertips) and the defender's
## own measured HURT rect, both match px relative to their fighter's root.
var _palm_rect: Rect2 = Rect2()
var _defender_rect: Rect2 = Rect2()
## The two spacings `&rects=1` uses; recomputed from the measured rects at boot.
var _rects_hit_px: float = IN_REACH_PX
var _rects_miss_px: float = OUT_OF_REACH_PX
## The Web export can still be decoding a texture when the drill boots, so a boot-time
## measurement may come back empty. Retrying is throttled and stops as soon as one pass has
## every rect; the headless/editor run measures on the first pass.
var _rect_try_tick: int = -1000
## QA-only `?hold=<tick>`: freeze both fighters the moment the BOX reaches that tick so a
## capture can be taken on the contact frame. Off (−1) by default; the drill is unchanged.
var hold_tick: int = -1
var _held: bool = false
## TEMPORARY input debug (removed before the fix is committed): raw key events, actions that
## fired and the fighter's state/animation, drawn in the drill HUD.
var _dbg_key: String = "-"
var _dbg_actions: PackedStringArray = PackedStringArray()
var _dbg_ticks: int = 0
var _dbg_trace: String = "-"
var _dbg_cmd: String = "-"
var _dbg_point: bool = false
var _dbg_light_cmd: bool = false
var _dbg_seq: String = ""

var _throws: int = 0
var _landed: int = 0
var _misses: int = 0
var _attempt_hits: int = 0
var _attempt_damage: int = 0
var _total_hits: int = 0
var _max_hitstop: int = 0
var _result: String = ""
var _attempt_active: bool = false
var _attempt_serial: int = 0
var _was_boxing: bool = false
var _drawn_index: int = IDLE_DRAWING

## One entry per combat tick of the current attempt. It is how the headless suite proves the
## drawings follow the attack's ticks — the pose is recorded with the state frame it was drawn
## from, not inferred afterwards.
var _attempt_log: Array = []
var _log_ticks: int = 0

var _hud_ticks: int = 0
var _queued_press: bool = false
var _release_in: int = 0


func _ready() -> void:
	# After p1/p2: the drill reads the state they just ticked, so a pose change lands on the
	# combat tick that caused it instead of one frame later.
	process_priority = 100
	_drawings = stage.call("box_drill_drawings")
	_build_world()
	_build_defender_visual()
	_build_rear_shadow()
	get_tree().physics_frame.connect(_flush_queued_press)
	var query: String = stage.call("_web_search_query")
	rects_on = bool(stage.get_script().rects_query(query))
	for pair in query.trim_prefix("?").split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() == 2 and parts[0].uri_decode() == "hold":
			hold_tick = int(parts[1].uri_decode())
	_apply_rects(false)
	_reset_marks()


# ---------------------------------------------------------------- construction
## The 2D simulation floor. Only the collision line matters: the camera, lights and drawings are
## the stage's own.
func _build_world() -> void:
	world = Node2D.new()
	world.name = "DrillWorld"
	add_child(world)

	var floor_body := StaticBody2D.new()
	floor_body.name = "DrillFloor"
	floor_body.position = Vector2(START_X, FLOOR_Y + 20.0)
	floor_body.collision_layer = 1
	floor_body.collision_mask = 0
	var floor_shape := CollisionShape2D.new()
	var rect := RectangleShape2D.new()
	rect.size = Vector2(2400.0, 40.0)
	floor_shape.shape = rect
	floor_body.add_child(floor_shape)
	world.add_child(floor_body)
	_register_input()

	# Feedback: the real local-input fighter on the drill's own action set (only heavy is bound).
	p1 = FIGHTER_SCENE.instantiate()
	p1.name = "DrillFeedback"
	p1.input_prefix = DRILL_PREFIX
	p1.use_local_input = true
	p1.position = Vector2(START_X, FLOOR_Y)
	world.add_child(p1)
	p1.set_3d_presentation(true)
	p1.strike_resolved.connect(_on_strike_resolved)
	p1.state_changed.connect(func(old_s: int, new_s: int) -> void:
		_dbg_seq += "%d>%d(L%dJ%dF%dvy%.0f) " % [old_s, new_s,
			1 if p1.command.light else 0, 1 if p1.command.jump else 0,
			1 if p1.is_on_floor() else 0, p1.velocity.y])

	# The defender: no input, no AI, no guard. A stationary body with the shipped hurtbox.
	p2 = FIGHTER_SCENE.instantiate()
	p2.name = "DrillDefender"
	p2.input_prefix = "p2_"
	p2.use_local_input = false
	p2.input_locked = true
	p2.position = Vector2(START_X + IN_REACH_PX, FLOOR_Y)
	world.add_child(p2)
	p2.set_3d_presentation(true)

	p1.duel_opponent = p2
	p2.duel_opponent = p1


## Bind K for BOX and J for the illustrated point.
func _register_input() -> void:
	for suffix in DRILL_INPUTS:
		var action: String = DRILL_PREFIX + String(suffix)
		if not InputMap.has_action(action):
			InputMap.add_action(action)
	if InputMap.action_get_events(DRILL_HEAVY).is_empty():
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_K
		ev.keycode = KEY_K
		InputMap.action_add_event(DRILL_HEAVY, ev)
	if InputMap.action_get_events(DRILL_LIGHT).is_empty():
		var ev := InputEventKey.new()
		ev.physical_keycode = KEY_J
		ev.keycode = KEY_J
		InputMap.action_add_event(DRILL_LIGHT, ev)
	if InputMap.action_get_events(DRILL_LIGHT).size() > 0:
		print("DRILL light binding: ", InputMap.action_get_events(DRILL_LIGHT)[0].as_text())


## The defender's drawing and its contact shadow. The actor's own sprite and shadow are the
## stage's, driven in `_update_feedback`.
func _build_defender_visual() -> void:
	defender_sprite = Sprite3D.new()
	defender_sprite.name = "DrillDefenderSprite"
	stage.call("_style_sprite", defender_sprite)
	add_child(defender_sprite)

	defender_core = stage.call("_make_shadow_quad", "DrillDefenderShadowCore",
		SHADOW_CORE_OPACITY, 0.86)
	defender_wide = stage.call("_make_shadow_quad", "DrillDefenderShadowWide",
		SHADOW_WIDE_OPACITY, 0.95)
	for quad in [defender_core, defender_wide]:
		var mat := (quad as MeshInstance3D).material_override as ShaderMaterial
		if mat != null:
			mat.set_shader_parameter("shadow_colour", SHADOW_INK)


# ---------------------------------------------------------------- marks and attempts
## Reset: re-mark both fighters, clear both healths and states through the shipped
## `reset_for_round`, and FLIP the spacing. `reset_for_round` is the match controller's own
## reset, so nothing here can leave a stale hitbox, buffered press or hitstop behind.
func _reset_marks() -> void:
	var gap := spacing_target_px()
	Input.action_release(DRILL_HEAVY)
	Input.action_release(DRILL_LIGHT)
	_queued_press = false
	_release_in = 0
	p1.reset_for_round(Vector2(START_X, FLOOR_Y))
	p2.reset_for_round(Vector2(START_X + gap, FLOOR_Y))
	p1.set_facing(1)
	p2.set_facing(-1)
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	_attempt_active = false
	_was_boxing = false
	_result = ""
	_attempt_hits = 0
	_attempt_damage = 0
	_max_hitstop = 0
	_attempt_log.clear()
	_attempt_ticks_clear()
	_update_feedback()
	_update_defender()
	_refresh_hud()


func _attempt_ticks_clear() -> void:
	_log_ticks = 0


## The HUD button and the check both come through here. The press is delivered at the start of
## the next physics frame as a real K key event, so it is the shipped InputMap action — not a
## private shortcut into the FSM.
func press_box() -> void:
	if not is_ready():
		return
	ensure_rects()
	if p1.state == BaseFighter.State.ATTACK_STARTUP or p1.state == BaseFighter.State.ATTACK_ACTIVE:
		return
	_queued_press = true


func _release_hold() -> void:
	if not _held:
		return
	_held = false
	if p1 != null:
		p1.set_physics_process(true)
	if p2 != null:
		p2.set_physics_process(true)


func reset_drill() -> void:
	_release_hold()
	_out_of_reach = not _out_of_reach
	_reset_marks()


func _flush_queued_press() -> void:
	if not _queued_press:
		return
	_queued_press = false
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_K
	ev.keycode = KEY_K
	ev.pressed = true
	Input.parse_input_event(ev)
	_release_in = 2


func _release_press() -> void:
	var ev := InputEventKey.new()
	ev.physical_keycode = KEY_K
	ev.keycode = KEY_K
	ev.pressed = false
	Input.parse_input_event(ev)


func spacing_target_px() -> float:
	if rects_on:
		return _rects_miss_px if _out_of_reach else _rects_hit_px
	return OUT_OF_REACH_PX if _out_of_reach else IN_REACH_PX


func spacing_px() -> float:
	return absf(p2.global_position.x - p1.global_position.x)


func in_reach() -> bool:
	return not _out_of_reach


## True when the shipped BOX hitbox, at the attacker's latched facing, would touch the shipped
## defender hurtbox at the marks as they are now. Pure geometry, read from the live nodes.
func hitbox_would_land() -> bool:
	var a: Dictionary = p1.attacks[&"strong"]
	var size: Vector2 = a["hitbox_size"]
	var pos: Vector2 = a["hitbox_pos"]
	var centre := p1.global_position + Vector2(pos.x * float(p1.facing), pos.y)
	return Rect2(centre - size * 0.5, size).intersects(p2.hurt_rect())


func is_ready() -> bool:
	return p1.state == BaseFighter.State.IDLE and p2.state == BaseFighter.State.IDLE \
		and p1.is_on_floor() and not _attempt_active


## True while the ready stance (or the point) is on screen: the overlay paints no measured
## BOX HURT box then, because the stage cursor is parked on drawing 0, not on that stance.
func is_idle_drawing() -> bool:
	return _drawn_index == IDLE_DRAWING


func is_attempt_done() -> bool:
	return _attempt_serial > 0 and not _attempt_active and _result != ""


# ---------------------------------------------------------------- tick
func _input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k != null and k.pressed and not k.echo:
		_dbg_key = "kc %d pk %d u %d" % [k.keycode, k.physical_keycode, k.unicode]


func _debug_actions() -> void:
	if _dbg_ticks <= 0:
		_dbg_actions.clear()
	_dbg_ticks = 180
	_dbg_ticks -= 1
	if Input.is_action_just_pressed(DRILL_LIGHT):
		_dbg_trace = ""
		_dbg_seq = "J: "
		_dbg_light_cmd = false
	if p1 != null:
		var cmd = p1.get("command")
		if cmd != null:
			_dbg_cmd = "L%d H%d" % [1 if cmd.light else 0, 1 if cmd.heavy else 0]
			_dbg_light_cmd = _dbg_light_cmd or cmd.light
		if int(p1.state) != 0:
			_dbg_trace = "st%d %s f%d" % [int(p1.state), String(p1.get("_attack_id")),
				int(p1.state_frame)]
		_dbg_point = _dbg_point or (p1.get("sprite") != null \
			and p1.get("sprite").get("texture") == TEX_POINT)
	for suffix in DRILL_INPUTS:
		var action: String = DRILL_PREFIX + String(suffix)
		if Input.is_action_just_pressed(action) or Input.is_action_pressed(action):
			var tag := action + ("↓" if Input.is_action_just_pressed(action) else "·")
			if not _dbg_actions.has(tag):
				_dbg_actions.append(tag)
				if _dbg_actions.size() > 4:
					_dbg_actions.remove_at(0)


func _physics_process(_delta: float) -> void:
	_debug_actions()
	ensure_rects()
	# The attempt counters are BOX counters: J's point/poke runs the shipped light attack but is
	# not one of the two BOX attempts, so it must not log, count or change the spacing verdict.
	var attack_id: StringName = p1.get("_attack_id")
	var boxing: bool = p1.state in [BaseFighter.State.ATTACK_STARTUP,
		BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY] and attack_id == &"strong"
	if boxing and not _was_boxing:
		_begin_attempt()
	if not boxing and _was_boxing:
		_finish_attempt()
	_was_boxing = boxing
	if hold_tick >= 0 and not _held and combat_tick() >= hold_tick:
		_held = true
		p1.set_physics_process(false)
		p2.set_physics_process(false)

	_update_feedback()
	_update_defender()
	if _attempt_active:
		_log_tick()

	if _release_in > 0:
		_release_in -= 1
		if _release_in == 0:
			_release_press()

	if _hud_ticks % 6 == 0:
		_refresh_hud()
	_hud_ticks += 1


func _begin_attempt() -> void:
	_attempt_active = true
	_attempt_serial += 1
	_throws += 1
	_attempt_hits = 0
	_attempt_damage = 0
	_max_hitstop = 0
	_result = ""
	_attempt_log.clear()


func _finish_attempt() -> void:
	_attempt_active = false
	if _attempt_hits > 0:
		_result = "LANDED"
		_landed += 1
	else:
		_result = "MISS"
		_misses += 1
	_refresh_hud()


func _on_strike_resolved(attacker: BaseFighter, target: BaseFighter, result: Dictionary) -> void:
	if attacker != p1 or target != p2:
		return
	if bool(result.get("ignored", false)) or bool(result.get("parried", false)):
		return
	_attempt_hits += 1
	_total_hits += 1
	_attempt_damage += int(result.get("damage", 0))
	# The signal fires right after the attacker and the defender were both frozen, so this reads
	# the freeze the shipped resolution actually applied (6 ticks for a heavy contact).
	_max_hitstop = maxi(_max_hitstop, int(p1.get("_hitstop_frames")))
	_max_hitstop = maxi(_max_hitstop, int(p2.get("_hitstop_frames")))


func _log_tick() -> void:
	_attempt_log.append({
		"tick": _log_ticks,
		"state": int(p1.state),
		"frame": p1.state_frame,
		"drawing": _drawn_index,
		"hitstop": maxi(int(p1.get("_hitstop_frames")), int(p2.get("_hitstop_frames"))),
		"defender_state": int(p2.state),
		"defender_health": p2.health,
		"defender_drawing": _defender_texture_name(),
		"defender_sprite_x": defender_sprite.position.x if defender_sprite != null else 0.0,
		"hurt_p1": p1.hurt_override if p1 != null else Rect2(),

	})
	_log_ticks += 1


# ---------------------------------------------------------------- drawings
## The authored BOX tick the simulation is on right now, or −1 when Feedback is not throwing.
## Read from the attack's OWN frame data and the fighter's own state frame, so the drawing can
## never disagree with the hitbox (the first active tick is tick `startup`, whatever it is).
func combat_tick() -> int:
	var attack_id: StringName = p1.get("_attack_id")
	if not p1.attacks.has(attack_id):
		return -1
	var a: Dictionary = p1.attacks[attack_id]
	match p1.state:
		BaseFighter.State.ATTACK_STARTUP:
			return p1.state_frame
		BaseFighter.State.ATTACK_ACTIVE:
			return int(a["startup"]) + p1.state_frame
		BaseFighter.State.ATTACK_RECOVERY:
			return int(a["startup"]) + int(a["active"]) + p1.state_frame
	return -1


## Which of the seven drawings holds an authored tick: the stage's own `FRAMES` start ticks.
func drawing_for_tick(tick: int) -> int:
	var found := 0
	for i in _drawings.size():
		if tick >= int(_drawings[i]["start"]):
			found = i
	return found


## The switch, read at boot and toggled from the drill's own button / P. It is only allowed
## between attempts, so a live attack can never have its rect changed under it.
func _rects_measured() -> bool:
	return _palm_rect.size.x > 0.0 and _defender_rect.size.x > 0.0 \
		and _hurt_rects.size() > 5 and (_hurt_rects[5] as Rect2).size.x > 0.0


## Measure the rects once the drawings can actually be read. Called from the drill's own
## tick; a failed pass waits 20 ticks before trying again.
func ensure_rects() -> void:
	if not rects_on or p1 == null or _rects_measured():
		return
	var now := Engine.get_physics_frames()
	if now - _rect_try_tick < 20:
		return
	_rect_try_tick = now
	_apply_rects(false)
	# A boot-time pass can come back partial (the Web build may still be decoding the
	# drawings) and leave the defender on the fallback spacing. Once the rects are real, put
	# the marks where the measured values say, but never move a running attempt.
	if _rects_measured() and not _attempt_active and is_ready():
		_reset_marks()
		_refresh_hud()


func toggle_rects() -> void:
	if p1 == null or _attempt_active or p1.state in [BaseFighter.State.ATTACK_STARTUP,
			BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]:
		return
	rects_on = not rects_on
	_apply_rects(true)
	_refresh_hud()


## Measure once, then apply (or clear) the drill-only overrides. With the switch OFF the shipped
## BOX rect is put back from `_shipped_strong` and both overrides are empty, so the drill is
## exactly the da93fcc drill.
func _apply_rects(re_mark: bool) -> void:
	# Measure once, at boot: the imported texture's decoded image is the full drawing then, and
	# the rects cannot change afterwards. A toggle only re-applies those measured values.
	if _hurt_rects.is_empty() or _palm_rect.size.x <= 0.0 or _defender_rect.size.x <= 0.0:
		_measure_rects()
	if p1 != null and p1.attacks.has(&"strong"):
		var hit: Dictionary = p1.attacks[&"strong"]
		if rects_on and _palm_rect.size.x > 0.0:
			hit["hitbox_size"] = _palm_rect.size
			hit["hitbox_pos"] = _palm_rect.position + _palm_rect.size * 0.5
		else:
			hit["hitbox_size"] = _shipped_strong.get("hitbox_size", Vector2(108, 54))
			hit["hitbox_pos"] = _shipped_strong.get("hitbox_pos", Vector2(96, -125))
	if p2 != null:
		p2.hurt_override = _defender_rect if rects_on else Rect2()
	_sync_actor_hurt()
	if re_mark:
		_out_of_reach = false
		_reset_marks()


## One alpha pass per drawing through the overlay's own measurement (its cache is keyed by
## file), projected with each drawing's authored scale and pivot. The palm comes from the
## delivery drawing, not the graded copy, so the skin run is measured on the same pixels the
## overlay measured the proposal on.
func _measure_rects() -> void:
	_hurt_rects.clear()
	_palm_rect = Rect2()
	_defender_rect = Rect2()
	if p1 != null and _shipped_strong.is_empty():
		_shipped_strong = (p1.attacks[&"strong"] as Dictionary).duplicate(true)
	var overlay = stage.get("overlay")
	if overlay == null or stage == null:
		return
	var textures: Array = stage.get("_textures")
	var pivots: Array = stage.get("_pivots")
	var sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	for i in _drawings.size():
		if i >= textures.size() or i >= pivots.size() or i >= sizes.size():
			_hurt_rects.append(Rect2())
			continue
		var body: Dictionary = overlay.call("measured_body", textures[i] as Texture2D)
		var hurt: Rect2 = overlay.call("match_rect", body, float(sizes[i]), pivots[i])
		_hurt_rects.append(hurt)
	var defender_body: Dictionary = overlay.call("measured_body", TEX_IDLE_NIGHT)
	_defender_rect = overlay.call("match_rect", defender_body, PACK_PIXEL_SIZE, PACK_PIVOT)
	var contact := drawing_for_tick(int((p1.attacks[&"strong"] as Dictionary).get("startup", 9)))
	if contact >= 0 and contact < textures.size() and contact < pivots.size() and contact < sizes.size():
		_palm_rect = overlay.call("palm_rect_for", textures[contact] as Texture2D,
			float(sizes[contact]), pivots[contact])
	# The two spacings the measured rects ask for. HIT puts 60 % of the palm's width (its whole
	# height) on the defender; MISS leaves a 24 px gap past the fingertips, over the 20 px ask.
	if _palm_rect.size.x > 0.0 and _defender_rect.size.x > 0.0:
		var def_left := _defender_rect.position.x
		_rects_hit_px = snappedf(_palm_rect.end.x - def_left - _palm_rect.size.x * RECTS_HIT_OVERLAP, 0.01)
		_rects_miss_px = snappedf(_palm_rect.end.x - def_left + RECTS_MISS_MARGIN, 0.01)


## Feedback's own HURT is the measured box of the drawing on screen while the proposals are on;
## with the switch off it is cleared and `hurt_rect()` reads the shipped 60 x 160 again.
func _sync_actor_hurt() -> void:
	if p1 == null:
		return
	if rects_on and _drawn_index >= 0 and _drawn_index < _hurt_rects.size():
		p1.hurt_override = _hurt_rects[_drawn_index]
	else:
		p1.hurt_override = Rect2()


## How much of the palm's own area sits on the defender's hurt box at attempt 1's authored
## marks (not after a knockback), and the gap past its far edge at attempt 2.
func rects_report() -> Dictionary:
	var overlap := 0.0
	var margin := 0.0
	if _palm_rect.size.x > 0.0 and _defender_rect.size.x > 0.0:
		var def_left_a := _rects_hit_px + _defender_rect.position.x
		var overlap_w := maxf(0.0, _palm_rect.end.x - def_left_a)
		var top := maxf(_palm_rect.position.y, _defender_rect.position.y)
		var bottom := minf(_palm_rect.end.y, _defender_rect.end.y)
		var overlap_h := maxf(0.0, bottom - top)
		overlap = 100.0 * overlap_w * overlap_h / maxf(_palm_rect.size.x * _palm_rect.size.y, 0.001)
		margin = (_rects_miss_px + _defender_rect.position.x) - _palm_rect.end.x
	return {
		"on": rects_on, "hit_px": _rects_hit_px, "miss_px": _rects_miss_px,
		"palm": _palm_rect, "defender": _defender_rect, "hurt": _hurt_rects.duplicate(),
		"overlap_pct": overlap, "margin_px": margin,
	}


func defender_proposed_rect() -> Rect2:
	return _defender_rect if rects_on else Rect2()


func defender_proposed_world_x() -> float:
	return world_x(p2) if p2 != null else 0.0


## The BOX hitbox as match space relative to Feedback (the live data, after any override).
func _attack_rect() -> Rect2:
	if p1 == null or not p1.attacks.has(&"strong"):
		return Rect2()
	var size: Vector2 = p1.attacks[&"strong"]["hitbox_size"]
	var pos: Vector2 = p1.attacks[&"strong"]["hitbox_pos"]
	return Rect2(pos - size * 0.5, size)


func _update_feedback() -> void:
	var s: Sprite3D = stage.get("sprite")
	if s == null or _drawings.is_empty():
		return
	var tick := combat_tick()
	# `p1.get()` comes back untyped, so this needs its types stated: `:=` on the old one-line
	# version does not compile, and a script that does not compile never starts the drill at all.
	var attack_id: StringName = p1.get("_attack_id")
	var pointing: bool = tick >= 0 and attack_id == &"jab"
	if pointing:
		# The illustrated point holds for the WHOLE light attack — 4 startup, 3 active and 9
		# recovery ticks — so J reads as one poke instead of a three-tick flash, and the ready
		# stance comes back when the attack ends.
		_drawn_index = IDLE_DRAWING
		s.texture = TEX_POINT
		s.pixel_size = PACK_PIXEL_SIZE
		s.position = _anchor_for(TEX_POINT, PACK_PIVOT, PACK_PIXEL_SIZE)
		stage.set("_cursor", 0)
		stage.set("_frame_age", 0.0)
	elif tick >= 0 and not pointing:
		var index := drawing_for_tick(tick)
		_drawn_index = index
		var d: Dictionary = _drawings[index]
		s.texture = d["texture"]
		s.pixel_size = float(d["px"])
		s.position = d["anchor"]
		stage.set("_cursor", index)
		stage.set("_frame_age", _frame_age_for(index, tick))
	else:
		_drawn_index = IDLE_DRAWING
		s.texture = TEX_IDLE_NIGHT
		s.pixel_size = PACK_PIXEL_SIZE
		s.position = _anchor_for(TEX_IDLE_NIGHT, PACK_PIVOT, PACK_PIXEL_SIZE)
		# The stage's contact shadow is driven by its cursor/age pair. The knee-lift beat's own
		# entry stands on the planted rear Clarks, which is the ready stance's shadow too.
		stage.set("_cursor", 0)
		stage.set("_frame_age", 0.0)
	_sync_actor_hurt()
	stage.call("_apply_contact_shadow")
	_apply_rear_contact_shadow(-1 if pointing else tick)


## The cursor/frame-age pair that makes the stage's own `authored_tick()` read `tick`, so the
## approved two-tick shadow handover at tick 9 lands on the same tick here.
func _frame_age_for(index: int, tick: int) -> float:
	var starts: PackedInt32Array = stage.get("_start_ticks")
	var durations: PackedFloat32Array = stage.get("_durations")
	if index < 0 or index + 1 >= starts.size():
		return 0.0
	var start := starts[index]
	var span := maxi(starts[index + 1] - start, 1)
	var hold := maxf(durations[index], 0.0001)
	return float(tick - start) / float(span) * hold


## The drawing the defender sprite is actually showing, for the suite's log.
func _defender_texture_name() -> String:
	if defender_sprite == null or defender_sprite.texture == null:
		return ""
	return defender_sprite.texture.resource_path.get_file()


func _update_defender() -> void:
	if defender_sprite == null or p2 == null:
		return
	var tex := TEX_IDLE_NIGHT
	match p2.state:
		BaseFighter.State.HITSTUN, BaseFighter.State.KNOCKDOWN, BaseFighter.State.KO, \
				BaseFighter.State.THROWN:
			tex = TEX_HITSTUN_NIGHT
	defender_sprite.texture = tex
	defender_sprite.pixel_size = PACK_PIXEL_SIZE
	var x := world_x(p2)
	defender_sprite.position = Vector3(x, 0.0, 0.0) + _anchor_for(tex, PACK_PIVOT, PACK_PIXEL_SIZE)
	_place_defender_shadow(x)


## The candidate's back-Clarks ellipse: the same contact-shadow shader as everything else, its own
## opacity and softness so it can be faint and tight without touching the approved lead shadow.
func _build_rear_shadow() -> void:
	rear_shadow = stage.call("_make_shadow_quad", "DrillRearContactShadow",
		REAR_SHADOW_OPACITY, REAR_SHADOW_SOFTNESS)
	var mat := rear_shadow.material_override as ShaderMaterial
	if mat != null:
		mat.set_shader_parameter("shadow_colour", SHADOW_INK)
	rear_shadow.visible = false


## Drawn only on the two drawings that put the lead sole on the sand; `tick` < 0 means Feedback is
## not throwing (ready stance), which already carries the stage's own shadow on the back foot.
func _apply_rear_contact_shadow(tick: int) -> void:
	if rear_shadow == null:
		return
	var spec: Dictionary = REAR_SHADOW.get(_drawn_index, {})
	if tick < 0 or spec.is_empty():
		rear_shadow.visible = false
		return
	rear_shadow.visible = true
	rear_shadow.scale = Vector3(float(spec["half_w"]), float(spec["half_h"]), 1.0)
	rear_shadow.position = Vector3(float(spec["anchor"]), REAR_SHADOW_Y, float(spec["z"]))


func _place_defender_shadow(x: float) -> void:
	var core_len := maxf(DEFENDER_SOLE_M * 1.45, 0.26)
	var wide_len := DEFENDER_SOLE_M * 2.60
	if defender_core != null:
		defender_core.scale = Vector3(core_len * 0.5, core_len * 0.5 * 0.46, 1.0)
		defender_core.position = Vector3(x, 0.008, SHADOW_Z)
	if defender_wide != null:
		defender_wide.scale = Vector3(wide_len * 0.5, wide_len * 0.5 * 0.42, 1.0)
		defender_wide.position = Vector3(x, 0.005, SHADOW_Z)


func world_x(fighter: BaseFighter) -> float:
	return (fighter.global_position.x - START_X) / PX_PER_M


func _anchor_for(tex: Texture2D, pivot: Vector2, px: float) -> Vector3:
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	return Vector3((w * 0.5 - pivot.x) * px, (pivot.y - h * 0.5) * px, 0.0)


# ---------------------------------------------------------------- readouts
## The four HUD lines, in draw order: settings, attempt, result, counts.
func hud_lines() -> PackedStringArray:
	var lines := PackedStringArray()
	var anim := "?"
	if p1 != null and p1.get("sprite") != null:
		anim = String(p1.get("sprite").get("animation"))
	lines.append("DBG key %s · act %s · cmd %s · st %d %s · anim %s/%d" % [_dbg_key,
		",".join(_dbg_actions), _dbg_cmd, int(p1.state), String(p1.get("_attack_id")), anim,
		int(p1.state_frame)])
	lines.append("DBG trace [%s] point %d lightcmd %d · seq %s · hp %d/%d · p2 st %d" % [
		_dbg_trace, 1 if _dbg_point else 0, 1 if _dbg_light_cmd else 0, _dbg_seq,
		int(p1.health), int(p1.max_health), int(p2.state)])
	lines.append("DBG floor %d vy %.0f jump %d guard %d" % [1 if p1.is_on_floor() else 0,
		p1.velocity.y, 1 if Input.is_action_just_pressed(DRILL_PREFIX + "jump") else 0,
		1 if Input.is_action_pressed(DRILL_PREFIX + "guard") else 0])
	lines.append("TIMING A · 333 · 9 startup / 4 active / 18 recovery · painted NIGHT · FX off · RECTS %s"
		% ("ON" if rects_on else "OFF"))
	var gap := spacing_px()
	var attempt := "1 OF 2 · IN REACH"
	if is_equal_approx(gap, OUT_OF_REACH_PX):
		attempt = "2 OF 2 · OUT OF REACH"
	elif not is_equal_approx(gap, IN_REACH_PX):
		# A landed BOX shoves the defender back, so the marks are no longer the authored pair
		# until Reset puts them back.
		attempt = "RE-MARK · press Reset"
	lines.append("ATTEMPT %s · %.0f px (%.2f m) · %s" % [attempt, gap,
		gap / PX_PER_M, "BOX lands" if hitbox_would_land() else "BOX whiffs"])
	match _result:
		"LANDED":
			lines.append("LANDED · %d damage · hitstop %d ticks · Reset for the clean miss"
				% [_attempt_damage, _max_hitstop])
		"MISS":
			lines.append("MISS · follow-through completed · Reset to bring attempt 1 back")
		_:
			lines.append("READY · press K to throw the BOX" if is_ready() else "SETTLING…")
	if rects_on:
		var report := rects_report()
		lines.append("THROWS %d · L %d · M %d · palm %d×%d · %.0f%% on defender · miss margin %.1f px" % [
			_throws, _landed, _misses, int(round(_palm_rect.size.x)), int(round(_palm_rect.size.y)),
			float(report["overlap_pct"]), float(report["margin_px"])])
	else:
		lines.append("THROWS %d · LANDED %d · MISS %d · one hit per landed BOX" % [_throws, _landed, _misses])
	return lines


func _refresh_hud() -> void:
	if stage == null:
		return
	var hud = stage.get("hud")
	if hud != null and hud.has_method("refresh_drill"):
		hud.call("refresh_drill", hud_lines())
		if hud.has_method("set_drill_rects"):
			hud.call("set_drill_rects", rects_on)


## Everything the headless suite reads, in one call.
func probe() -> Dictionary:
	return {
		"result": _result,
		"throws": _throws,
		"landed": _landed,
		"misses": _misses,
		"attempt_hits": _attempt_hits,
		"attempt_damage": _attempt_damage,
		"total_hits": _total_hits,
		"max_hitstop": _max_hitstop,
		"out_of_reach": _out_of_reach,
		"spacing_px": spacing_px(),
		"would_land": hitbox_would_land(),
		"ready": is_ready(),
		"rects": rects_report(),
		"hurt_p1": p1.hurt_rect() if p1 != null else Rect2(),
		"hurt_p2": p2.hurt_rect() if p2 != null else Rect2(),
		"attack_rect": _attack_rect(),
		"drill_on": true,
		"log": _attempt_log.duplicate(),
	}

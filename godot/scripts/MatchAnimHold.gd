class_name MatchAnimHold
extends Node
## `&qa_anim=idle,crouch,jump` — hold Feedback in each named animation, in a real match
## (PART XVI B5, 2026-12-04). Inert without its parameter: nothing constructs this node unless
## the URL asked for it, and it presses the same `Command` fields the keyboard and the sparring
## controller fill. No hitbox, hurtbox, damage, hitstun, hitstop, spacing or timing value is
## read for a write.
##
## Why it exists: synthetic key events do not reach the Web build, so a capture harness cannot
## press C, S or W. This hook drives the fighter from inside the game instead, one name at a
## time, and publishes which one is on screen (`window.SC_ANIM`) so a screenshot can be filed
## under the right pose without OCR.
##
## Names, all case-insensitive:
##   idle · walk · crouch (C) · guard or block (S) · jump (W) · back (A) ·
##   j/light · k/heavy · l/tump · i/upper · taunt/t
## PART XXV P3 (2026-12-06) — the reaction drawings, held for a capture without touching state,
## health or timers (`BaseFighter.qa_pin_anim`):
##   hit · recoil · dizzy · launch · tumble · knock · ko
## `&qa_side=left|right` puts the opponent on that side of the driven fighter, so every reaction
## can be captured on both sides; it is a position, not a facing value, so the fighter turns the
## way the game says he should and the flip rule is what is being photographed.
## Anything else is ignored (and reported once as unknown).

## Frames one name is held before the next. 54 at 60 Hz is 0.9 s — long enough for a jump's
## full arc and for an attack to finish, short enough to cycle a list quickly.
const HOLD_TICKS := 54
## The 160 px spacing the reach checks land at, so the camera frames Feedback alone.
const SPACING := 160.0
const LEVEL_X := 500.0
const FLOOR_Y := 600.0

var p1: BaseFighter = null
var p2: BaseFighter = null
## The fighter this hook drives. `&qa_anim=` drives P1 (Feedback), `&qa_anim2=` drives P2
## (L!ckshot); everything else about the hook is identical (PART XIX).
var driven: BaseFighter = null
var other: BaseFighter = null
var slot := 0
var names: Array[StringName] = []
var index := 0
var ticks := 0
var current: StringName = &""
var cycles := 0

## Which side of the driven fighter the parked opponent stands on (`&qa_side=`).
var _side := 1
var _cmd := BaseFighter.Command.new()
var _sparring: Node = null
var _unknown: Array[String] = []
## Returned instead of a fresh `{}` every tick: this runs at 60 Hz and must not allocate.
static var _empty_plan := {}


func setup(arena_node: Node, list: Array[StringName], which: String = "p1", side: int = 1) -> void:
	name = "MatchAnimHold" if which != "p2" else "MatchAnimHold2"
	slot = 1 if which == "p2" else 0
	# `&qa_side=left` puts the opponent on the driven fighter's −X side.
	_side = -1 if side < 0 else 1
	p1 = arena_node.p1
	p2 = arena_node.p2
	driven = p2 if slot == 1 else p1
	# The opponent stands on the side the driven fighter is facing, so the capture reads as a
	# face-off: P1 faces +X, P2 faces −X.
	other = p1 if slot == 1 else p2
	_sparring = arena_node.get("sparring")
	names = list
	if driven == null or names.is_empty():
		queue_free()
		return
	driven.use_local_input = false
	driven.command = _cmd
	if _sparring != null:
		_sparring.set_process(false)
		_sparring.set_physics_process(false)
	if other != null:
		other.use_local_input = false
		_blank()
		other.command = _cmd
		other.global_position = Vector2(LEVEL_X + SPACING * _side, FLOOR_Y)
	_begin()


func is_done() -> bool:
	return false


## The name on screen right now, for a capture harness that reads the page.
func current_name() -> String:
	return String(current)


func _physics_process(_delta: float) -> void:
	if driven == null or names.is_empty():
		return
	ticks += 1
	var step := _plan(current, ticks)
	_blank()
	if step.has("move_x"):
		_cmd.move_x = float(step["move_x"])
	if step.has("crouch"):
		_cmd.crouch = true
	if step.has("guard"):
		_cmd.guard = true
	if step.has("press"):
		_cmd.set(step["press"], true)
	driven.command = _cmd
	# The reaction names hold a drawing instead of pressing a button. Re-applied every tick so a
	# real state change (landing, a round tick) cannot put the fighter's own pose back mid-hold.
	var pin: StringName = StringName(step.get("pin", ""))
	driven.qa_pin_anim = pin
	if pin != &"" and driven.sprite != null and driven.sprite.animation != pin:
		driven.call("_play_state_anim")
	if ticks >= HOLD_TICKS:
		index += 1
		if index >= names.size():
			index = 0
			cycles += 1
		_begin()


func _begin() -> void:
	ticks = 0
	current = names[index]
	if driven != null and not KNOWN.has(String(current).to_lower()):
		driven.qa_pin_anim = &""
	driven.global_position = Vector2(LEVEL_X, FLOOR_Y)
	driven.velocity = Vector2.ZERO
	_blank()
	driven.command = _cmd
	if String(current).to_lower() not in KNOWN and String(current) not in _unknown:
		_unknown.append(String(current))
		print("[qa_anim] unknown name '%s' (known: %s)" % [current, ", ".join(KNOWN.keys())])
	print("[qa_anim] %s (%d/%d)" % [current, index + 1, names.size()])
	_publish()


const KNOWN := {
	"idle": {}, "walk": {"move_x": 1.0}, "back": {"move_x": -1.0},
	"crouch": {"crouch": true}, "guard": {"guard": true}, "block": {"guard": true},
	"jump": {"press": "jump"}, "j": {"press": "light"}, "light": {"press": "light"},
	"k": {"press": "heavy"}, "heavy": {"press": "heavy"},
	"l": {"press": "tump"}, "tump": {"press": "tump"},
	"i": {"press": "upper_box"}, "upper": {"press": "upper_box"},
	"taunt": {"press": "taunt"}, "t": {"press": "taunt"},
	# PART XXV P3: presentation-only pose holds for the facing contact sheet.
	"hit": {"pin": "hitstun"}, "hitstun": {"pin": "hitstun"},
	"recoil": {"pin": "hit_recoil"}, "dizzy": {"pin": "hit_dizzy"},
	"launch": {"pin": "launched"}, "tumble": {"pin": "tumble"},
	"knock": {"pin": "knockdown"}, "knockdown": {"pin": "knockdown"},
	"ko": {"pin": "ko"},
}


## A press only lands on the second frame of the hold, so the state machine sees a fresh
## "just pressed" edge after the fighter has been released from the previous name.
func _plan(anim: StringName, tick: int) -> Dictionary:
	var key := String(anim).to_lower()
	if not KNOWN.has(key):
		return _empty_plan
	var plan: Dictionary = KNOWN[key]
	if not plan.has("press"):
		return plan
	return plan if tick == 2 else _empty_plan


func _blank() -> void:
	_cmd.move_x = 0.0
	_cmd.jump = false
	_cmd.guard = false
	_cmd.crouch = false
	_cmd.light = false
	_cmd.heavy = false
	_cmd.tump = false
	_cmd.upper_box = false
	_cmd.taunt = false
	_cmd.grab = false


func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var payload := {"name": String(current), "index": index, "count": names.size(),
		"cycles": cycles}
	JavaScriptBridge.eval("window.SC_%s=%s" % ["ANIM2" if slot == 1 else "ANIM",
		JSON.stringify(payload)], true)

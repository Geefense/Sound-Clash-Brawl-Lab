extends SceneTree
## PART XVI B5 check: `&qa_anim=<names>` really holds each named animation in a real match.
##
## Run: godot --headless --path godot --script res://tools/qa_anim_hold_check.gd
##
## Boots the real arena with the 2D match on, starts the hold exactly as the URL hook does, and
## asserts that each name reaches the animation it claims to: crouch → `crouch`, guard →
## `guard_entry`/`block`, jump → `jump`, k → the pitcher chain, l → the Sparta kick, idle stays
## idle, walk plays `walk`. Also asserts the hook is inert when it is not asked for.

const NAMES: Array[StringName] = [&"idle", &"crouch", &"guard", &"jump", &"k", &"l", &"walk",
	&"hit", &"ko"]

var _checks := 0
var _fails := 0


func _initialize() -> void:
	call_deferred("_run")


func _check(ok: bool, label: String, detail: String = "") -> void:
	_checks += 1
	if not ok:
		_fails += 1
	print("%s  %s%s" % ["PASS" if ok else "FAIL", label, (" — " + detail) if detail != "" else ""])


func _run() -> void:
	var arena_script = load("res://scripts/TestArena.gd")
	_check(arena_script.parse_qa_anim("").is_empty(), "`&qa_anim` is inert without its parameter")
	var two: Array = arena_script.parse_qa_anim("?qa_anim=crouch,jump")
	_check(two.size() == 2 and two[1] == &"jump", "`&qa_anim=crouch,jump` parses into two names")
	_check(arena_script.parse_qa_anim("?qa_anim=").is_empty()
			and arena_script.parse_qa_anim("?not_qa_anim=crouch").is_empty(),
		"a bare or near-miss parameter holds nothing")
	# PART XXV P3: `&qa_side=left|right` — the parked opponent's side for a hold capture.
	_check(arena_script.parse_qa_side("") == 1
			and arena_script.parse_qa_side("?qa_side=right") == 1
			and arena_script.parse_qa_side("?qa_side=LEFT") == -1
			and arena_script.parse_qa_side("?not_qa_side=left") == 1,
		"`&qa_side=left` puts the opponent on -X and everything else leaves it on +X")

	FighterRoster.USE_2D_FEEDBACK = true
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
	arena.fighter_2d = true
	var rounds := arena.get_node_or_null("RoundController")
	if rounds != null:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	for i in 8:
		await physics_frame
	var p1: BaseFighter = arena.p1
	_check(p1 != null, "the real arena boots a Feedback body")
	arena.start_anim_hold(NAMES.duplicate())
	await physics_frame
	_check(arena.anim_hold != null, "`start_anim_hold` installs the hold node")
	var seen := {}
	for name in NAMES:
		seen[name] = {}
	# Six seconds of ticks: each name holds 54 ticks, so the whole list cycles well inside it.
	for i in 700:
		await physics_frame
		var cur := String(arena.anim_hold_name())
		if cur == "" or p1.sprite == null:
			continue
		var anim := String(p1.sprite.animation)
		if seen.has(StringName(cur)):
			seen[StringName(cur)][anim] = true
	var want := {
		&"crouch": ["crouch"],
		&"guard": ["guard_entry", "block"],
		&"jump": ["jump"],
		&"k": ["box_chain_0", "box_chain_1", "box_chain_2", "box_chain_3", "box_chain_4",
			"box_chain_5", "box_chain_6", "box_chain_7", "box_active"],
		&"l": ["sparta_startup", "clarks_kick", "sparta_recovery"],
		&"walk": ["walk"],
		# PART XXV P3: the pose pin holds the reaction drawing itself, so the name maps to the
		# very animation the sheet photographed.
		&"hit": ["hitstun"],
		&"ko": ["ko"],
	}
	for name in want.keys():
		var got: Dictionary = seen.get(name, {})
		var hit := false
		for candidate in want[name]:
			if got.has(candidate):
				hit = true
		_check(hit, "`&qa_anim=%s` reaches its drawing" % name,
			", ".join(got.keys()) if not got.is_empty() else "never held")
	_check(seen[&"idle"].has("idle"), "`&qa_anim=idle` holds the standing idle",
		", ".join(seen[&"idle"].keys()))
	print("\n%d checks, %d FAIL%s" % [_checks, _fails, "" if _fails == 0 else "S"])
	arena.queue_free()
	await process_frame
	quit(1 if _fails > 0 else 0)

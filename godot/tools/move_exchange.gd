extends SceneTree
## PART XXIX C (2026-12-06) — every intended move, run as a real exchange.
##
##   godot --headless --path godot --script res://tools/move_exchange.gd
##
## For each attacker (Feedback, L!ckshot) this boots the REAL `TestArena.tscn` and drives P1
## with the shipped `p1_*` input actions, recording every physics tick:
##
##   * the four attacks (J jab, K BOX, L tump, I upper box) against a standing defender at the
##     neutral 160 px separation, against the same defender holding guard (the shipped
##     `SparringController.manual_guard` toggle, the G key), and from 260 px where every one of
##     them must whiff;
##   * the U grab → throw at 80 px, which is inside `BaseFighter.GRAB_RANGE`;
##   * the T taunt, to see the hype the move actually pays.
##
## Nothing here assigns `state`, calls `change_state` or edits a hitbox: a press travels the
## same startup / active / recovery path a keyboard press does, and contact is decided by the
## game's own `_poll_hitbox` and `receive_strike`.
##
## Writes `res://qa/p29-combat/move_exchange.json`.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/p29-combat/move_exchange.json"

const CENTER_X := 640.0
const FLOOR_Y := 600.0
## The neutral centre-to-centre separation the live match suite measures; every shipped
## attack is authored to land from here.
const GAP := 160.0
## Far enough that every shipped attack must whiff (the longest reach is ~198 px + a 31 px
## half body).
const WHIFF_GAP := 260.0
## Inside `BaseFighter.GRAB_RANGE` (96 px centre-to-centre).
const THROW_GAP := 80.0
const CASE_TICKS := 120
const THROW_TICKS := 90
const TAUNT_TICKS := 150
const SETTLE_TICKS := 6

const MOVES := [
	{"id": &"jab", "action": "p1_light", "key": "J", "label": "Jab (light)"},
	{"id": &"strong", "action": "p1_heavy", "key": "K", "label": "BOX (heavy)"},
	{"id": &"tump", "action": "p1_tump", "key": "L", "label": "Tump (kick)"},
	{"id": &"upper_box", "action": "p1_upper_box", "key": "I", "label": "Upper Box"},
]
const ATTACKERS := [&"feedback", &"lickshot"]

var report := {"build": "PART XXIX C move exchange", "gap": GAP, "whiff_gap": WHIFF_GAP,
	"throw_gap": THROW_GAP, "cases": [],
	"after": [], "after_rows": []}


func _initialize() -> void:
	_run()


func _run() -> void:
	FighterRoster.p29_move_override = false
	for attacker in ATTACKERS:
		for move in MOVES:
			await _attack_case(attacker, move, "stand", GAP, false, "cases", true)
			await _attack_case(attacker, move, "guard", GAP, true, "cases", true)
			await _attack_case(attacker, move, "whiff", WHIFF_GAP, false, "cases", true)
		await _throw_case(attacker, "cases", true)
		await _taunt_case(attacker, "cases", true)
	# AFTER: `&p29_move=1` for the whole suite, summaries only, so any unrelated drift shows.
	FighterRoster.p29_move_override = true
	for attacker in ATTACKERS:
		for move in MOVES:
			await _attack_case(attacker, move, "stand", GAP, false, "after", false)
			await _attack_case(attacker, move, "guard", GAP, true, "after", false)
		await _throw_case(attacker, "after", false)
		await _taunt_case(attacker, "after", false)
	# The chosen gap, with rows: L!ckshot's J, whose animation names are the fix. The contact
	# numbers must be identical to the same cases in `cases` — the fix is a drawing, not a hit.
	await _attack_case(&"lickshot", MOVES[0], "after_stand", GAP, false, "after_rows", true)
	await _attack_case(&"lickshot", MOVES[0], "after_guard", GAP, true, "after_rows", true)
	FighterRoster.p29_move_override = null
	_write()
	quit(0)


func _boot(attacker: StringName) -> Array:
	var defender: StringName = &"lickshot" if attacker == &"feedback" else &"feedback"
	var arena = await QAMatch.boot(self, attacker, defender, 0, false)
	if arena == null:
		print("FAIL: no arena for %s" % attacker)
		return []
	return [arena, arena.p1, arena.p2, defender]


# =========================================================================
# Attacks
# =========================================================================
func _attack_case(attacker: StringName, move: Dictionary, kind: String, gap: float,
		guard: bool, bucket: String, rows_on: bool) -> void:
	var boot := await _boot(attacker)
	if boot.is_empty():
		return
	var arena = boot[0]
	var p1: BaseFighter = boot[1]
	var p2: BaseFighter = boot[2]
	var defender: StringName = boot[3]
	_stage(p1, p2, gap)
	arena.sparring.manual_guard = guard
	for i in SETTLE_TICKS:
		await physics_frame

	var start_health: int = p2.health
	var max_health: int = p2.health
	var hits := _watch_hits(p1)
	var rows: Array = []
	var started_tick := -1
	var active_rows := 0
	var overlap_rows := 0
	var first_contact_gap := 0.0
	var guard_held := p2.guarding

	QAMatch.press(self, String(move["action"]), 1)
	for t in CASE_TICKS:
		await physics_frame
		var p1_state := String(BaseFighter.STATE_LABEL[p1.state])
		var live := p1.state == BaseFighter.State.ATTACK_ACTIVE
		var vol: Rect2 = p1.attack_volume() if live else Rect2()
		var overlap := live and vol.intersects(p2.hurt_rect())
		if started_tick < 0 and p1.state in [BaseFighter.State.ATTACK_STARTUP,
				BaseFighter.State.ATTACK_ACTIVE]:
			started_tick = t
		if live:
			active_rows += 1
		if overlap:
			overlap_rows += 1
			if first_contact_gap == 0.0:
				first_contact_gap = absf(p2.global_position.x - p1.global_position.x)
		rows.append({
			"t": t,
			"p1": p1_state,
			"f": p1.state_frame,
			"id": String(p1.get("_attack_id")),
			"vol": [snappedf(vol.position.x, 0.1), snappedf(vol.size.x, 0.1),
				snappedf(vol.position.y, 0.1), snappedf(vol.size.y, 0.1)] if live else [],
			"ov": overlap,
			"p2": String(BaseFighter.STATE_LABEL[p2.state]),
			"guard": p2.guarding,
			"hp": p2.health,
			"hs": int(p1.get("_hitstop_frames")),
			"gap": snappedf(absf(p2.global_position.x - p1.global_position.x), 0.1),
		})
		if t > 90:
			break

	var profile: Dictionary = p1.attacks.get(move["id"], {})
	report[bucket].append({
		"kind": kind,
		"attacker": String(attacker),
		"defender": String(defender),
		"move": String(move["id"]),
		"key": String(move["key"]),
		"label": String(move["label"]),
		"guard": guard,
		"gap": gap,
		"frame_data": _frame_data(profile),
		"art": _art(p1, move["id"]),
		"started": started_tick >= 0,
		"start_tick": started_tick,
		"active_rows": active_rows,
		"overlap_rows": overlap_rows,
		"first_contact_gap": snappedf(first_contact_gap, 0.1),
		"guard_held": guard_held,
		"hits": hits,
		"health_before": start_health,
		"health_after": p2.health,
		"health_max": max_health,
		"damage_taken": start_health - p2.health,
		"p2_end_state": String(BaseFighter.STATE_LABEL[p2.state]),
		"p1_end_x": snappedf(p1.global_position.x, 0.1),
		"rows": rows if rows_on else [],
	})
	print("[%s %s %s] start t%d, active %d, overlap %d, hits %d, dmg %d" % [
		attacker, move["key"], kind, started_tick, active_rows, overlap_rows,
		hits.size(), start_health - p2.health])
	await QAMatch.close(self, arena)


# =========================================================================
# Throw (U) and taunt (T)
# =========================================================================
func _throw_case(attacker: StringName, bucket: String, rows_on: bool) -> void:
	var boot := await _boot(attacker)
	if boot.is_empty():
		return
	var arena = boot[0]
	var p1: BaseFighter = boot[1]
	var p2: BaseFighter = boot[2]
	var defender: StringName = boot[3]
	_stage(p1, p2, THROW_GAP)
	for i in SETTLE_TICKS:
		await physics_frame
	var start_health: int = p2.health
	var events: Array = []
	var on_grab := func(_a: BaseFighter, _v: BaseFighter) -> void:
		events.append({"t": int(_a.get("_tick_count")), "event": "grab"})
	var on_throw := func(_a: BaseFighter, _v: BaseFighter, kind: StringName) -> void:
		events.append({"t": int(_a.get("_tick_count")), "event": "throw_%s" % kind})
	p1.grab_connected.connect(on_grab)
	p1.throw_connected.connect(on_throw)
	var rows: Array = []
	QAMatch.press(self, "p1_grab", 1)
	for t in THROW_TICKS:
		await physics_frame
		rows.append({
			"t": t,
			"p1": String(BaseFighter.STATE_LABEL[p1.state]),
			"f": p1.state_frame,
			"p2": String(BaseFighter.STATE_LABEL[p2.state]),
			"hp": p2.health,
			"gap": snappedf(absf(p2.global_position.x - p1.global_position.x), 0.1),
			"p1x": snappedf(p1.global_position.x, 0.1),
		})
	report[bucket].append({
		"kind": "throw",
		"attacker": String(attacker),
		"defender": String(defender),
		"move": "throw",
		"key": "U",
		"label": "Grab → throw",
		"guard": false,
		"gap": THROW_GAP,
		"frame_data": _throw_data(p1),
		"art": {"startup": String(p1._state_anims.get("grab", &"")),
			"active": String(p1._state_anims.get("throw_release", &"")),
			"recovery": String(p1._state_anims.get("throw_release", &"")),
			"frames_present": {}},
		"started": not events.is_empty(),
		"start_tick": int(events[0]["t"]) if not events.is_empty() else -1,
		"events": events,
		"hits": [],
		"health_before": start_health,
		"health_after": p2.health,
		"health_max": start_health,
		"damage_taken": start_health - p2.health,
		"p2_end_state": String(BaseFighter.STATE_LABEL[p2.state]),
		"rows": rows if rows_on else [],
	})
	print("[%s U throw] events %s, dmg %d, p2 %s" % [attacker, str(events),
		start_health - p2.health, BaseFighter.STATE_LABEL[p2.state]])
	await QAMatch.close(self, arena)


func _taunt_case(attacker: StringName, bucket: String, rows_on: bool) -> void:
	var boot := await _boot(attacker)
	if boot.is_empty():
		return
	var arena = boot[0]
	var p1: BaseFighter = boot[1]
	var p2: BaseFighter = boot[2]
	var defender: StringName = boot[3]
	_stage(p1, p2, GAP)
	for i in SETTLE_TICKS:
		await physics_frame
	var hype_before: int = p1.hype
	var rows: Array = []
	var peak := 0
	QAMatch.press(self, "p1_taunt", 1)
	for t in TAUNT_TICKS:
		await physics_frame
		peak = maxi(peak, p1.hype)
		if t % 10 == 0 or p1.state != BaseFighter.State.TAUNT:
			rows.append({"t": t, "p1": String(BaseFighter.STATE_LABEL[p1.state]),
				"hype": p1.hype})
		if t > 20 and p1.state != BaseFighter.State.TAUNT:
			break
	report[bucket].append({
		"kind": "taunt",
		"attacker": String(attacker),
		"defender": String(defender),
		"move": "taunt",
		"key": "T",
		"label": "Taunt (skank)",
		"guard": false,
		"gap": GAP,
		"frame_data": {"roster_taunt_hype": int(p1._taunt_hype),
			"on_beat_hype": int(p1.ON_BEAT_HYPE)},
		"art": {"startup": String(p1._taunt_sequence[0]) if not p1._taunt_sequence.is_empty()
			else "skank", "active": "", "recovery": "", "frames_present": {}},
		"started": true,
		"start_tick": 0,
		"health_before": 0, "health_after": 0, "health_max": 0, "damage_taken": 0,
		"hits": [],
		"hype_before": hype_before,
		"hype_peak": peak,
		"hype_gained": peak - hype_before,
		"p2_end_state": String(BaseFighter.STATE_LABEL[p2.state]),
		"rows": rows if rows_on else [],
	})
	print("[%s T taunt] hype %d -> %d" % [attacker, hype_before, peak])
	await QAMatch.close(self, arena)


# =========================================================================
func _watch_hits(p1: BaseFighter) -> Array:
	var hits: Array = []
	var on_strike := func(_a: BaseFighter, _t: BaseFighter, result: Dictionary) -> void:
		hits.append({
			"tick": int(_a.get("_tick_count")),
			"attack_id": String(result.get("attack_id", &"")),
			"damage": int(result.get("damage", 0)),
			"blocked": bool(result.get("blocked", false)),
			"on_beat": bool(result.get("on_beat", false)),
			"counter": bool(result.get("counter", false)),
			"ko": bool(result.get("ko", false)),
			"ignored": bool(result.get("ignored", false)),
		})
	p1.strike_resolved.connect(on_strike)
	return hits


func _stage(p1: BaseFighter, p2: BaseFighter, gap: float) -> void:
	p1.reset_for_round(Vector2(CENTER_X - gap * 0.5, FLOOR_Y))
	p2.reset_for_round(Vector2(CENTER_X + gap * 0.5, FLOOR_Y))
	p1.set_facing(1)
	p2.set_facing(-1)
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)


func _frame_data(profile: Dictionary) -> Dictionary:
	return {
		"startup": int(profile.get("startup", 0)),
		"active": int(profile.get("active", 0)),
		"recovery": int(profile.get("recovery", 0)),
		"damage": int(profile.get("damage", 0)),
		"blocked_damage": int(profile.get("blocked_damage", 0)),
		"hitstun": int(profile.get("hitstun", 0)),
		"knockback": _vec(profile.get("knockback", Vector2.ZERO)),
		"knockdown": bool(profile.get("knockdown", false)),
		"hitbox_pos": _vec(profile.get("hitbox_pos", Vector2.ZERO)),
		"hitbox_size": _vec(profile.get("hitbox_size", Vector2.ZERO)),
		"advance": float(profile.get("advance", 0.0)),
		"projectile": not (profile.get("projectile", {}) as Dictionary).is_empty(),
		"low_profile": bool(profile.get("low_profile", false)),
	}


func _throw_data(p1: BaseFighter) -> Dictionary:
	return {
		"hold": int(p1._grab_hold_ticks),
		"recovery": int(p1._grab_recovery_ticks),
		"forward_damage": int(p1._throw_forward_damage),
		"back_damage": int(p1._throw_back_damage),
		"forward_launch": _vec(p1._throw_forward_launch),
		"back_launch": _vec(p1._throw_back_launch),
	}


func _vec(v: Vector2) -> Array:
	return [float(v.x), float(v.y)]


func _art(f: BaseFighter, id: StringName) -> Dictionary:
	var out := {"frames_present": {}}
	var profile: Dictionary = f.attacks.get(id, {})
	for phase in ["startup", "active", "recovery"]:
		var anim := StringName(profile.get("anim_%s" % phase, &""))
		out[phase] = String(anim)
		var has := false
		if anim != &"" and f.sprite != null and f.sprite.sprite_frames != null:
			has = f.sprite.sprite_frames.has_animation(anim) \
				and f.sprite.sprite_frames.get_frame_count(anim) > 0
		out["frames_present"][phase] = has
	return out


func _write() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/p29-combat"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("\n[wrote] %s (%d cases)" % [JSON_PATH, (report["cases"] as Array).size()])

extends SceneTree
## Facing + clip audit (playtest fix 2026-11-24, issue 1 steps 6 and 8).
## Run with: godot --headless --path godot --script res://tools/facing_audit.gd
##
## For every roster fighter, every uploaded Mixamo take and both facings, this measures:
##   * the `VisualPivot` yaw,
##   * the body's world forward (pivot facing composed with the take's own hips yaw),
##   * the hips yaw the take bakes in (the "root/hips rotation" audit of step 6),
##   * the angle between the forward and the nearest ±X axis.
## A take whose body forward leaves the ±5° band fails, so a clip with baked root rotation
## cannot hide behind a correct pivot. Finally it checks all 9 pairings (including the three
## mirror matches) put the two fighters on opposite facings.
## Exit code is non-zero when any check fails.

const FIGHTERS := [&"feedback", &"lickshot", &"young_selecta"]
## The acceptance set from the playtest brief, by roster role.
const ROLES := [&"idle", &"walk", &"crouch_walk", &"light", &"strong", &"tump", &"upper_box",
	&"special", &"block", &"hit", &"stun", &"stumble", &"taunt", &"knockdown", &"getup", &"victory"]
## Samples inside each take: enough to catch a turn that happens mid-clip.
const SAMPLES := 8
const TOLERANCE_DEG := 5.0

var _fails := 0
var _checks := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	await _audit_fighters()
	await _audit_2d_facing()
	await _audit_pairings()
	await _audit_pairing_probes()
	print("\n%d checks, %d FAIL%s" % [_checks, _fails, "" if _fails == 0 else "S"])
	print("ALL FACING CHECKS PASSED" if _fails == 0 else "FACING CHECKS FAILED")
	quit(1 if _fails > 0 else 0)


func _check(ok: bool, label: String, detail: String = "") -> void:
	_checks += 1
	if not ok:
		_fails += 1
		print("FAIL  %s%s" % [label, (" — " + detail) if detail != "" else ""])


func _make_fighter(key: StringName) -> BaseFighter:
	var scene := load("res://scenes/BaseFighter.tscn") as PackedScene
	var f := scene.instantiate() as BaseFighter
	f.use_local_input = false
	root.add_child(f)
	await process_frame
	f.set_3d_presentation(true)
	f.apply_fighter_profile(key)
	return f


func _audit_fighters() -> void:
	print("=== FACING AUDIT: 3 fighters x every take x both facings ===")
	for key in FIGHTERS:
		var fighter := await _make_fighter(key)
		var model := FighterModel3D.new()
		root.add_child(model)
		if not model.bind(fighter, key):
			print("FAIL  %s: could not bind a 3D model" % key)
			_fails += 1
			continue
		await process_frame
		print("\n-- %s  pivot offset = %+.1f deg  authored forward = (%+.2f, %+.2f)"
			% [key, model.model_forward_yaw_offset_deg,
				model.authored_forward().x, model.authored_forward().z])
		for role in ROLES:
			var clip: String = String(model.clips.get(role, ""))
			if clip == "":
				continue
			var anim := model.animation.get_animation(clip)
			if anim == null:
				_checks += 1
				_fails += 1
				print("FAIL  %s / role %s: no animation named %s" % [key, role, clip])
				continue
			for facing in [1, -1]:
				model.set_facing(facing)
				model.animation.play(clip, 0.0)
				model.animation.advance(0.0)
				var worst := 0.0
				var worst_hips := 0.0
				var worst_at := 0.0
				for s in SAMPLES:
					var t := anim.length * (float(s) / float(SAMPLES))
					model.animation.seek(t, true)
					model.animation.advance(0.0)
					# The game does this every frame in `_process`; the sampler has to do it too
					# or it would measure the raw take instead of the shipped result.
					model._lock_root_yaw()
					model._compensate_clip_yaw()
					var fwd := model.world_forward()
					var err := rad_to_deg(acos(clampf(absf(fwd.x), 0.0, 1.0)))
					if err > worst:
						worst = err
						worst_at = t
					worst_hips = maxf(worst_hips, absf(rad_to_deg(model.hips_yaw_delta())))
				var ok := worst <= TOLERANCE_DEG
				print("   %-11s %-26s facing=%+d  worst off±X=%5.1f deg @%.2fs  hips_yaw=%5.1f deg  %s"
					% [String(role), clip, facing, worst, worst_at, worst_hips, "OK" if ok else "WRONG"])
				_check(ok, "%s / %s / facing %+d left the ±5° band (%.1f deg)" % [key, clip, facing, worst])
		# Pivot invariants: neither the 3D root nor the pose pivot may carry facing.
		_check(is_zero_approx(model.rotation.y), "%s: 3D fighter root was rotated" % key)
		_check(is_zero_approx(model._pivot.rotation.y), "%s: PosePivot carried yaw" % key)
		model.set_facing(-1)
		var neg := model.facing_yaw_deg()
		model.set_facing(1)
		var pos := model.facing_yaw_deg()
		_check(absf(wrapf(absf(neg - pos) - 180.0, -360.0, 360.0)) < 0.01,
			"%s: facing flip is not exactly 180° (%.1f vs %.1f)" % [key, pos, neg])
		model.queue_free()
		fighter.queue_free()
	await process_frame


## Bug 1 (2026-11-25): the RENDERED body must point at the opponent, measured from the rig's
## own world-space bones, in both slots of all nine matchups — idle, after an attack, after a
## hitstop, and after the sides swap. The toe is the trusted live vector; the chest is the
## live shoulder normal; the head is the calibrated neutral head direction. Each probe is
## averaged over six frames so the idle's footwork and head glance cannot make a single
## frame decide the result.
func _audit_pairing_probes() -> void:
	print("\n=== BONE-FACING PROBES: 9 pairings x both slots x 4 moments ===")
	for i in FIGHTERS.size():
		for j in FIGHTERS.size():
			var a := await _make_fighter(FIGHTERS[i])
			var b := await _make_fighter(FIGHTERS[j])
			a.position = Vector2(420, 600)
			b.position = Vector2(860, 600)
			a.duel_opponent = b
			b.duel_opponent = a
			a.state = BaseFighter.State.IDLE
			b.state = BaseFighter.State.IDLE
			a.set_facing(1)
			b.set_facing(-1)
			a._face_opponent()
			b._face_opponent()
			var am := FighterModel3D.new()
			var bm := FighterModel3D.new()
			root.add_child(am)
			root.add_child(bm)
			am.bind(a, FIGHTERS[i])
			bm.bind(b, FIGHTERS[j])
			for n in 20:
				await process_frame
			var tag := "%s vs %s" % [FIGHTERS[i], FIGHTERS[j]]
			await _probe_slot(tag + " idle", a, am)
			await _probe_slot(tag + " idle", b, bm)
			for pair in [[a, am], [b, bm]]:
				var f: BaseFighter = pair[0]
				f._attack_id = &"jab"
				f._attack = f.attacks[&"jab"]
				f.change_state(BaseFighter.State.ATTACK_STARTUP)
			for n in 36:
				await physics_frame
			await _probe_slot(tag + " after attack", a, am)
			await _probe_slot(tag + " after attack", b, bm)
			a._hitstop_frames = 3
			b._hitstop_frames = 3
			for n in 5:
				await physics_frame
			await _probe_slot(tag + " after hitstop", a, am)
			await _probe_slot(tag + " after hitstop", b, bm)
			a.position = Vector2(860, 600)
			b.position = Vector2(420, 600)
			a._face_opponent()
			b._face_opponent()
			for n in 8:
				await process_frame
			await _probe_slot(tag + " after slot swap", a, am)
			await _probe_slot(tag + " after slot swap", b, bm)
			am.queue_free()
			bm.queue_free()
			a.queue_free()
			b.queue_free()
			await process_frame


## Average the three live probes for one fighter, then require each to point at the
## opponent's side inside the ±5° band. `fighter.facing` is the expected sign, so a slot swap
## is checked the same way as the opening stance.
func _probe_slot(tag: String, fighter: BaseFighter, model: FighterModel3D) -> void:
	var toe_sum := Vector3.ZERO
	var chest_sum := Vector3.ZERO
	var head_sum := Vector3.ZERO
	for n in 6:
		await physics_frame
		var p: Dictionary = model.facing_probes()
		toe_sum += p["toe"]
		chest_sum += p["chest"]
		head_sum += p["head"]
	var expected := Vector3(float(fighter.facing), 0.0, 0.0)
	var limit := cos(deg_to_rad(TOLERANCE_DEG))
	for entry in [["toe", toe_sum], ["chest", chest_sum], ["head", head_sum]]:
		var v: Vector3 = entry[1]
		var ok := v.length() > 0.0001 and v.normalized().dot(expected) >= limit
		_checks += 1
		if not ok:
			_fails += 1
			print("FAIL  %s: %s forward (%+.2f, %+.2f) is not within %.0f° of %+dX"
				% [tag, entry[0], v.x, v.z, TOLERANCE_DEG, fighter.facing])


## All 9 pairings, mirror matches included: the two fighters must stand on opposite ±X.
## PART XXI P2 — the 2D illustrated fighters' own facing contract, state by state.
##
## The owner's live report was "backward hit reactions": a struck fighter showed his back to his
## opponent. Two things were wrong, and this section tests both:
##
##   1. THE DRAWINGS. Both packs paint their reaction poses facing −X under a +X idle, so
##      mirroring on `facing` alone pointed the pose the wrong way. Every reaction drawing must
##      be CLASSIFIED in `Match2DArt.AUTHORED_FACING` (a new one cannot silently default) and
##      `mirrored_for()` must resolve to "mirror exactly when the drawing disagrees with the
##      fighter's facing".
##   2. THE LATCH. `_face_opponent()` only runs in the turnable states, and HITSTUN, KNOCKDOWN
##      and KO are not among them, so a defender who had been crossed up kept his old facing
##      through the whole reaction. Struck from the left and struck from the right — including
##      with his back turned — the defender must end up facing the attacker.
##
## The staged cases drive the real `_play_state_anim()` through real states, then read the same
## two presentation values the match ships: the sprite's `flip_h` and the billboard's UV mirror.
const REACTIONS_2D: Array[StringName] = [
	&"hitstun", &"hit_recoil", &"hit_dizzy", &"block",
	&"launched", &"tumble", &"knockdown", &"ko",
]


func _audit_2d_facing() -> void:
	print("\n=== 2D SPRITE FACING: both fighters, both sides, every reaction state ===")
	for key in [&"feedback", &"lickshot"]:
		var table: Dictionary = Match2DArt.AUTHORED_FACING.get(key, {})
		for anim in REACTIONS_2D:
			_check(table.has(anim),
				"%s / %s: the reaction drawing is classified in AUTHORED_FACING" % [key, anim],
				"authored %+d" % int(Match2DArt.authored_facing(key, anim)))
		var fighter := await _make_fighter(key)
		fighter.apply_match_2d_art()
		await process_frame
		var billboard := FighterBillboard3D.new()
		root.add_child(billboard)
		billboard.match_2d = true
		billboard.bind(fighter)
		await process_frame
		_check(billboard.mat != null, "%s: the 2D billboard carries a material" % key)
		for facing in [1, -1]:
			for anim in REACTIONS_2D:
				_stage_reaction(fighter, anim)
				fighter.set_facing(facing)
				billboard._refresh(true)
				var want: bool = Match2DArt.mirrored_for(key, anim, facing)
				var authored: float = Match2DArt.authored_facing(key, anim)
				var label := "%s / %s / facing %+d" % [key, anim, facing]
				_check(fighter.sprite.animation == anim,
					"%s: the state plays the %s drawing" % [label, anim],
					String(fighter.sprite.animation))
				_check(want == ((facing < 0) != (authored < 0.0)),
					"%s: the mirror rule is facing composed with the drawing's authored side" % label)
				_check(fighter.sprite.flip_h == want,
					"%s: the 2D sprite mirrors the way the drawing needs" % label,
					"flip_h %s, authored %+d" % [str(fighter.sprite.flip_h), int(authored)])
				_check(billboard.is_mirrored() == want,
					"%s: the billboard draws the same orientation as the sprite" % label,
					"uv mirrored %s" % str(billboard.is_mirrored()))
		# 2. Struck from each side, including with his back turned.
		var attacker := await _make_fighter(&"feedback" if key != &"feedback" else &"lickshot")
		for side in [-1, 1]:
			for start_facing in [side, -side]:
				fighter.health = fighter.max_health
				fighter.state = BaseFighter.State.IDLE
				fighter.state_frame = 0
				fighter.global_position = Vector2(640.0, 600.0)
				attacker.global_position = Vector2(640.0 + float(side) * 100.0, 600.0)
				fighter.set_facing(start_facing)
				var attack := {"damage": 5, "blocked_damage": 2, "knockback": Vector2(120, 0),
					"knockdown": false, "hitstun": 8}
				fighter.receive_strike(attacker, {"target": fighter, "attack_id": &"light",
					"attack": attack, "input_beat": {"on_beat": false}, "contact_beat": {}})
				billboard._refresh(true)
				var where := "from the %s" % ("left" if side < 0 else "right")
				_check(fighter.facing == side,
					"%s: struck %s (started facing %+d) the fighter turns to the attacker"
						% [key, where, start_facing], "facing %+d" % fighter.facing)
				_check(billboard.is_mirrored() == Match2DArt.mirrored_for(
						key, fighter.sprite.animation, fighter.facing),
					"%s: struck %s, the reaction drawing points at the attacker" % [key, where],
					"%s mirrored %s" % [String(fighter.sprite.animation),
						str(billboard.is_mirrored())])
		# PART XXV P3: the K.O. is the last reaction a match shows, and it is entered from a
		# real strike rather than a staged state, so it gets its own from-each-side case.
		for side in [-1, 1]:
			fighter.health = 1
			fighter.state = BaseFighter.State.IDLE
			fighter.state_frame = 0
			fighter.global_position = Vector2(640.0, 600.0)
			attacker.global_position = Vector2(640.0 + float(side) * 100.0, 600.0)
			fighter.set_facing(-side)
			fighter.receive_strike(attacker, {"target": fighter, "attack_id": &"strong",
				"attack": {"damage": 99, "knockdown": true, "knockback": Vector2(180, 0),
					"hitstun": 8},
				"input_beat": {"on_beat": false}, "contact_beat": {}})
			billboard._refresh(true)
			var ko_where := "from the %s" % ("left" if side < 0 else "right")
			_check(fighter.facing == side,
				"%s: K.O.'d %s the body still points at the attacker" % [key, ko_where],
				"facing %+d" % fighter.facing)
			_check(billboard.is_mirrored() == Match2DArt.mirrored_for(
					key, fighter.sprite.animation, fighter.facing),
				"%s: K.O.'d %s, the downed drawing lies the way the table says" % [key, ko_where],
				"%s mirrored %s" % [String(fighter.sprite.animation),
					str(billboard.is_mirrored())])
		attacker.queue_free()
		billboard.queue_free()
		fighter.queue_free()
		await process_frame


## Put the fighter into the state that plays `anim`, through the production state machine, so
## `_play_state_anim()` — not the audit — decides the drawing and the mirror.
func _stage_reaction(f: BaseFighter, anim: StringName) -> void:
	# Neutral first, WITHOUT transition legality: this section stages one reaction after another
	# on the same body (KL from K.O. is not a legal transition and would silently keep the last
	# state, which is exactly what made the first run of this audit lie).
	f.state = BaseFighter.State.IDLE
	f.state_frame = 0
	f._hitstun_anim = &""
	f._stun_is_block = false
	match anim:
		# The production chooser: the hit's attack id and whether it landed on the guard pick
		# the reaction drawing (`_match_2d_reaction`), so the audit does not hand-pick frames.
		&"hitstun":
			f._begin_stun(8, false, &"light")
		&"hit_recoil":
			f._begin_stun(8, false, &"strong")
		&"hit_dizzy":
			f._begin_stun(8, true, &"strong")
		&"block":
			f._begin_stun(8, true, &"light")
		&"knockdown":
			f.state = BaseFighter.State.KNOCKDOWN
			f._play_state_anim()
		&"ko":
			f.state = BaseFighter.State.KO
			f._play_state_anim()
		&"launched":
			f.state = BaseFighter.State.THROWN
			f.state_frame = 0
			f._play_state_anim()
		&"tumble":
			f.state = BaseFighter.State.THROWN
			f.state_frame = BaseFighter.THROW_SPIN_TICKS + 1
			f._play_state_anim()


func _audit_pairings() -> void:
	print("\n=== PAIRINGS: 9 fighter combinations ===")
	for i in FIGHTERS.size():
		for j in FIGHTERS.size():
			var a := await _make_fighter(FIGHTERS[i])
			var b := await _make_fighter(FIGHTERS[j])
			a.position = Vector2(420, 600)
			b.position = Vector2(860, 600)
			a.duel_opponent = b
			b.duel_opponent = a
			a.state = BaseFighter.State.IDLE
			b.state = BaseFighter.State.IDLE
			# Spawn facing, then the auto-face rule that runs every tick.
			a.set_facing(1)
			b.set_facing(-1)
			a._face_opponent()
			b._face_opponent()
			var rule_ok := a.facing == 1 and b.facing == -1
			var am := FighterModel3D.new()
			var bm := FighterModel3D.new()
			root.add_child(am)
			root.add_child(bm)
			am.bind(a, FIGHTERS[i])
			bm.bind(b, FIGHTERS[j])
			await process_frame
			am.set_facing(a.facing)
			bm.set_facing(b.facing)
			var af := am.world_forward()
			var bf := bm.world_forward()
			var facing_ok := af.x > 0.99 and bf.x < -0.99
			print("   %-14s vs %-14s  P1=(%+.2f,%+.2f) P2=(%+.2f,%+.2f)  %s"
				% [FIGHTERS[i], FIGHTERS[j], af.x, af.z, bf.x, bf.z,
					"OK" if (rule_ok and facing_ok) else "WRONG"])
			_check(rule_ok and facing_ok,
				"pairing %s vs %s did not face each other" % [FIGHTERS[i], FIGHTERS[j]])
			am.queue_free()
			bm.queue_free()
			a.queue_free()
			b.queue_free()
			await process_frame

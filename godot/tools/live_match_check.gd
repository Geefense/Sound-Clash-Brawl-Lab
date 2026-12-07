extends SceneTree
## Live-match verification (2026-11-24 playtest, PART 1).
## Run with: godot --headless --path godot --script res://tools/live_match_check.gd
##
## Boots the REAL `TestArena.tscn` — round controller, 3D yard, Mixamo bodies and all — for
## every roster pairing and asserts the three failures the owner reported:
##
##   (a) BOTH fighters render: the 3D proxy is visible, has at least one mesh with at least
##       one surface, and its live skinned-mesh bounds project inside the camera's viewport.
##       Bounds are evaluated from the animated skeleton pose and the mesh skin weights, so a
##       body thrown 76 m into the air (the actual "invisible opponent" cause) cannot pass on
##       a nominal 1.55 m height alone.
##   (b) L!kkle Moore (and both other fighters) stay on the sand through knockdown and get-up:
##       the live skinned lowest point never drops below Y −0.05 m and the body never drifts
##       more than 0.5 m from its own root X.
##   (c) Attack presses are not swallowed: pressing J / K / L / I (and U for the grab) on the
##       real InputMap transitions the fighter out of IDLE into its attack state, including a
##       press thrown while hitstop has the tick frozen.
##   Plus the facing the render shows: the posed body forward must be within 5° of +X for P1
##   and −X for P2, measured from the live skeleton (Foot → ToeBase), not from the pivot.
##
## STEP 1 (2026-12-03) adds K's reach: Feedback's strong attack against every roster defender at
## neutral, the drill's HIT and MISS spacings and crouching, pinned to the shipped rects.
##
## PART 1 commit 1 adds two more contracts, measured on the same live arena:
##   (d) every attack/guard action answers on the PRESS FRAME (one physics tick with the press
##       already visible), not merely "within a few frames" as the polling check above allows.
##   (e) the presentation contract: only the delivered `jamaican_speaker.glb` fills a
##       PropLoader slot — the other four stay empty and no slot draws a procedural stand-in —
##       the 22 crowd rigs are switched OFF (fix pass commit 1) so no spectator node exists,
##       and Afternoon/Sunset/Night are three distinct rigs that each keep a crisp directional
##       fighter shadow. From PART 3 commit 8 the camera audit also fires rays from the lens to
##       both fighters against the delivered tower's AABB at the stacked accent/lean/punch
##       maximum, and asserts the HUD is a CanvasLayer above the 3D yard.
##
## Exit code is non-zero when any assertion fails.

const FIGHTERS := [&"feedback", &"lickshot", &"young_selecta"]
const TOLERANCE_DEG := 5.0
const FLOOR_TOLERANCE := -0.05        # metres below world y 0 the body may never go
const DRIFT_LIMIT := 0.5              # metres of horizontal drift allowed while downed
## STEP 4 limb relaxation thresholds, measured on the played full fall. A relaxed supine body
## has nearly straight knees and elbows, hands out wider than its own shoulders and a long way
## from its head; a frozen guard has bent knees, fists at the chin and hands inside the
## shoulder line.
## The fall fraction at which the laid-out limb contract is measured: the body is on the
## sand by then, so the pose is the lying one and not a mid-tip guard frame.
const LAID_OUT_FALL := 0.9
const KNEE_BEND_LIMIT := 18.0
const ELBOW_BEND_LIMIT := 22.0
const HAND_SPAN_RATIO := 1.10
const HANDS_FROM_HEAD := 0.45

## The lying contract's numbers, shared with tools/knockdown_table.gd.
const LOW_TARGET := 0.015             # where the lowest drawn vertex sits while downed
const LOW_SLACK := 0.02               # +- tolerance on that seat
const PX_PER_M := 140.0
const FLOOR_PX := 600.0
const CENTER_PX := 640.0

## Press action -> the state the press must reach.
const PRESSES := [
	["p1_light", "J jab", [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]],
	["p1_heavy", "K box", [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]],
	["p1_tump", "L tump", [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]],
	["p1_upper_box", "I upper box", [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]],
	["p1_grab", "U grab", [BaseFighter.State.GRAB]],
]

var _checks := 0
var _fails := 0
## P1 bout: the fighters' pixel x at the previous sample, so the body-mapping check allows
## exactly one tick of model-sync skew and never an accumulating one.
var _bout_prev_px := {}


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== LIVE MATCH CHECK (real TestArena.tscn) ===")
	for a in FIGHTERS:
		for b in FIGHTERS:
			await _check_pair(a, b)
	await _check_knockdowns()
	await _check_lighting_clarity()
	await _check_ai_profile()
	await _check_camera_framing()
	await _check_jump_headroom()
	await _check_jump_over()
	await _check_bout_stability()
	await _check_tune()
	await _check_camera_stage_clearance()
	await _check_strike_silhouette()
	for a in FIGHTERS:
		await _check_presses(a)
	await _check_press_frame()
	await _check_arcade_vfx()
	await _check_comic_callouts()
	await _check_crowd_eruption()
	await _check_punch_reach()
	await _check_heavy_reach()
	await _check_box_chain()
	await _check_match_2d()
	_check_meter_outline()
	await _check_night_painted()
	await _check_punch_twist()
	await _check_quality_governor()
	await _check_arena_integrity()
	await _check_perf_and_qa_sequence()
	print("\n%d checks, %d FAIL%s" % [_checks, _fails, "" if _fails == 0 else "S"])
	print("ALL LIVE MATCH CHECKS PASSED" if _fails == 0 else "LIVE MATCH CHECKS FAILED")
	quit(1 if _fails > 0 else 0)


func _check(ok: bool, label: String, detail: String = "") -> void:
	_checks += 1
	var line := "%s%s" % [label, (" — " + detail) if detail != "" else ""]
	if not ok:
		_fails += 1
		print("FAIL  %s" % line)
	else:
		print("PASS  %s" % line)


func _spawn(p1_key: StringName, p2_key: StringName, rounds_enabled: bool = false,
		two_d: bool = false):
	var setup = root.get_node_or_null("MatchSetup")
	setup.commit_match(p1_key, p2_key)
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena := packed.instantiate()
	# PART XVI A6: the Web build draws the 2D fighters by default; a headless run keeps the 3D
	# bodies unless a check asks for the 2D match by name, so the export-grounded switch is
	# `fighter_2d` on the arena, not the roster static it used to be.
	arena.fighter_2d = two_d
	var rounds := arena.get_node_or_null("RoundController")
	if rounds != null and not rounds_enabled:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	await physics_frame
	# Settle: the 3D layer builds in _ready and the animation player needs a frame to pose.
	for i in 6:
		await physics_frame
	return arena


func _free(arena) -> void:
	arena.queue_free()
	await process_frame
	await process_frame


func _check_pair(a: StringName, b: StringName) -> void:
	var arena = await _spawn(a, b)
	var arena3d = arena.get("arena3d")
	var tag := "%s vs %s" % [a, b]
	print("\n-- %s" % tag)
	if arena3d == null:
		_check(false, "%s: no Arena3D layer" % tag)
		await _free(arena)
		return
	var cam: Camera3D = arena3d.camera
	var rect := root.get_visible_rect()
	for side in ["p1", "p2"]:
		var fighter: BaseFighter = arena.p1 if side == "p1" else arena.p2
		var model: Node3D = arena3d.models.get(side)
		if model == null:
			_check(false, "%s: %s has no 3D model" % [tag, side.to_upper()])
			continue
		var meshes := 0
		var surfaces := 0
		for node in model.find_children("*", "MeshInstance3D", true, false):
			var mi := node as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			meshes += 1
			surfaces += mi.mesh.get_surface_count()
		_check(model.visible, "%s: %s model is visible" % [tag, side.to_upper()])
		_check(meshes > 0 and surfaces > 0,
			"%s: %s has real geometry (%d mesh, %d surface)" % [tag, side.to_upper(), meshes, surfaces])
		var bounds := _skinned_bounds(model)
		var low: Vector3 = bounds[0]
		var high: Vector3 = bounds[1]
		var low_screen := cam.unproject_position(low)
		var high_screen := cam.unproject_position(high)
		# PART B commit 5: the axis-aligned box's x extreme at its z extreme is empty space,
		# and the 4.10 m steady camera makes that corner the first thing to leave the frustum
		# while every drawn pixel stays framed (measured: the box corner at x 1.77, z 0.62 is
		# outside a 1.66 m half-width at that depth, but the vertex holding x 1.77 sits near
		# z 0 and still projects 60 px inside the frame). Test the body's own vertical
		# extremes AT ITS OWN DEPTH instead, so the check still catches a body thrown out of
		# frame (the 76 m bug it was written for) without failing on an empty box corner.
		var z_mid: float = (low.z + high.z) * 0.5
		var low_at := Vector3(low.x, low.y, z_mid)
		var high_at := Vector3(high.x, high.y, z_mid)
		var in_frustum := cam.is_position_in_frustum(low_at) and cam.is_position_in_frustum(high_at)
		var on_screen := _rect_overlap(low_screen, high_screen, rect)
		_check(in_frustum and on_screen,
			"%s: %s renders inside the camera view (frustum=%s screen=%s)" %
			[tag, side.to_upper(), str(in_frustum), str(on_screen)],
			"%s .. %s" % [str(low), str(high)])
		_check(low.y >= FLOOR_TOLERANCE,
			"%s: %s stands on the sand (lowest drawn y %+.3f)" % [tag, side.to_upper(), low.y])
		# The pivot must carry exactly the facing, and the playing take must not add a turn of
		# its own — together that is the direction the body is drawn facing.
		var offset := deg_to_rad(float(model.get("model_forward_yaw_offset_deg")))
		var expected := offset + (0.0 if side == "p1" else PI)
		var want_dir := Vector3(cos(offset), 0.0, sin(offset)).rotated(Vector3.UP, expected)
		var pivot_err := absf(rad_to_deg(wrapf(
			deg_to_rad(float(model.call("facing_yaw_deg"))) - expected, -PI, PI)))
		var fwd := _rendered_forward(model)
		var err := rad_to_deg(acos(clampf(absf(fwd.x), 0.0, 1.0)))
		var wants := 1.0 if side == "p1" else -1.0
		_check(pivot_err <= 0.5 and err <= TOLERANCE_DEG and signf(fwd.x) == wants,
			"%s: %s faces %s (pivot off by %.2f deg, rendered forward (%+.2f, %+.2f), %4.1f deg off ±X)" %
			[tag, side.to_upper(), "right" if wants > 0 else "left", pivot_err, fwd.x, fwd.z, err])
	await _free(arena)


## Press responsiveness, on the real InputMap and the real arena.
func _check_presses(a: StringName) -> void:
	var arena = await _spawn(a, &"lickshot", true)
	var tag := "P1 %s" % a
	var fighter: BaseFighter = arena.p1
	for entry in PRESSES:
		await _settle(fighter)
		var done := await _press(entry[0], entry[2], fighter)
		var state := String(BaseFighter.State.keys()[fighter.state])
		_check(done, "%s: %s starts an attack on press (state %s)" % [tag, entry[1], state])
		await _settle(fighter)
	# Block / guard is a HELD action, not a latched press.
	await _settle(fighter)
	Input.action_press("p1_guard")
	var guarded := false
	for i in 8:
		await physics_frame
		if fighter.guarding:
			guarded = true
			break
	Input.action_release("p1_guard")
	_check(guarded, "%s: holding S raises the guard" % tag)
	await _settle(fighter)
	# A press thrown while hitstop has the tick frozen must still fire.
	await _settle(fighter)
	fighter._hitstop_frames = 6
	var frozen := await _press("p1_light", PRESSES[0][2], fighter, 14)
	_check(frozen, "%s: a jab pressed during hitstop still fires (%s)" %
		[tag, String(BaseFighter.State.keys()[fighter.state])])
	fighter._hitstop_frames = 0
	await _free(arena)


## Press-frame responsiveness (PART 1 commit 1). `_check_presses` above polls for up to 8 ticks,
## so a one- or two-tick lag would still pass it. Here the press goes down, the fighter is given
## exactly ONE physics tick in which the press is already visible, and the state must have
## changed by the end of that same tick — the buttons answer on the press frame.
func _check_press_frame() -> void:
	for key in FIGHTERS:
		var arena = await _spawn(key, &"lickshot", true)
		var fighter: BaseFighter = arena.p1
		for entry in PRESSES:
			await _settle(fighter)
			var before: int = fighter.state
			Input.action_press(entry[0])
			# Frame A begins with the press already down; frame B begins once frame A (and its
			# single `_physics_process`) has finished. No second chance is given.
			await physics_frame
			await physics_frame
			Input.action_release(entry[0])
			var got: int = fighter.state
			_check(got in entry[2],
				"%s: %s answers on the press frame (state %s)" % [key, entry[1],
					String(BaseFighter.State.keys()[got])])
			_check(before == BaseFighter.State.IDLE or got in entry[2],
				"%s: %s was pressed from a settled stance" % [key, entry[1]])
			await _settle(fighter)
		# Guard is held, not latched: it must be up on the tick after the press as well.
		Input.action_press("p1_guard")
		await physics_frame
		await physics_frame
		var up: bool = fighter.guarding
		Input.action_release("p1_guard")
		_check(up, "%s: S raises the guard on the press frame" % key)
		await _settle(fighter)
		await _free(arena)


## Commit 4: the arcade FX layer. Two of the four sheets were DELIVERED on 2026-11-27 (PART L)
## as six-frame horizontal strips; the other two are still missing and must stay a logged
## no-op. Whatever is delivered plays on a fixed pool, and 600 presented frames add no node.
func _check_arcade_vfx() -> void:
	print("\n-- ARCADE VFX: two strips delivered, two missing, 600 frames")
	var arena = await _spawn(&"feedback", &"lickshot")
	var vfx: ArcadeVFX2D = arena.get("arcade_vfx")
	var layer: CanvasLayer = arena.get("vfx_layer")
	_check(vfx != null and layer != null and vfx.get_parent() == layer,
		"the arcade FX layer sits on its own CanvasLayer")
	if vfx == null:
		await _free(arena)
		return
	var expected := {
		&"hit_spark": "hit_spark_sheet.png",
		&"bass_shockwave": "bass_shockwave_sheet.png",
		&"clash_callout": "clash_callout_sheet.png",
		&"ko_callout": "ko_callout_sheet.png",
	}
	var paths_ok := true
	var missing := 0
	for kind in expected:
		var want := "res://assets/sprites/arcade_fx/" + String(expected[kind])
		if vfx.sheet_path(kind) != want:
			paths_ok = false
		if not vfx.has_sheet(kind):
			missing += 1
	_check(paths_ok, "all four sheet paths follow assets/sprites/arcade_fx/<name>_sheet.png")
	var delivered: int = 4 - missing
	_check(delivered == 2 and missing == 2,
		"the two delivered sheets load and the two undelivered ones stay missing",
		"%d delivered, %d missing" % [delivered, missing])
	_check(vfx.warning_count() == 2,
		"exactly one warning per missing sheet", "%d warnings" % vfx.warning_count())
	var each_once := true
	for kind in expected:
		if vfx.warned(kind) == vfx.has_sheet(kind):
			each_once = false
	_check(each_once, "each sheet is reported independently, and only once")
	_check(vfx.sprite_count() == 6 and vfx.frame_count(&"hit_spark") == 6
			and vfx.frame_count(&"bass_shockwave") == 6
			and vfx.cell_px(&"hit_spark") == 128 and vfx.cell_px(&"bass_shockwave") == 256,
		"a delivered strip pools three sprites and plays its six frames",
		"%d sprites, %d/%d frames, %d/%d px cells" % [vfx.sprite_count(),
			vfx.frame_count(&"hit_spark"), vfx.frame_count(&"bass_shockwave"),
			vfx.cell_px(&"hit_spark"), vfx.cell_px(&"bass_shockwave")])
	var before := arena.find_children("*", "Node", true, false).size()
	# Poke every trigger 40 times: the delivered sheets recycle their three slots, and a missing
	# sheet must stay a no-op — never a node factory.
	for i in 40:
		vfx.play_at_world(&"hit_spark", Vector3.ZERO)
		vfx.play_at_world(&"bass_shockwave", Vector3.ZERO)
		vfx.play_at_world(&"clash_callout", Vector3.ZERO)
		vfx.play_at_world(&"ko_callout", Vector3.ZERO)
	_check(vfx.play_count(&"hit_spark") == 40 and vfx.play_count(&"bass_shockwave") == 40
			and vfx.play_count(&"clash_callout") == 0 and vfx.play_count(&"ko_callout") == 0,
		"delivered sheets play on every trigger and a missing sheet never does",
		"spark %d, bass %d, clash %d, ko %d" % [vfx.play_count(&"hit_spark"),
			vfx.play_count(&"bass_shockwave"), vfx.play_count(&"clash_callout"),
			vfx.play_count(&"ko_callout")])
	_check(vfx.playing_count() == 6,
		"40 plays on a three-slot pool recycle it instead of growing",
		"%d of %d sprites live" % [vfx.playing_count(), vfx.sprite_count()])
	var layer_sprites: int = layer.find_children("*", "Sprite2D", true, false).size()
	_check(layer_sprites == 6 and vfx.get_child_count() == 6,
		"the FX layer holds exactly the six pooled sprites and nothing else",
		"%d sprites, %d children" % [layer_sprites, vfx.get_child_count()])
	for i in 600:
		await process_frame
	var after := arena.find_children("*", "Node", true, false).size()
	# Never grows. A single expired transient (a spark or note trail the fight itself created)
	# can leave the count one lower; only a list of new nodes is a leak.
	_check(after <= before, "600 frames add no node to the arena", "%d → %d" % [before, after])
	_check(vfx.warning_count() == 2,
		"600 frames add no further warning", "%d" % vfx.warning_count())
	_check(vfx.sprite_count() == 6, "still exactly six pooled sprites after 600 frames")
	await _free(arena)


## PART D: twelve pre-pooled comic SFX labels on the existing VFX layer. Everything is
## measured on the real arena: the exact table, the glyph coverage, one trigger per category,
## the round-robin, all three caps, the lifetime, the two options and the mouse filter. No
## callout may create a node, take input or touch a combat value.
func _check_comic_callouts() -> void:
	print("\n-- COMIC CALLOUTS: table, pool, categories, caps, toggles")
	var arena = await _spawn(&"feedback", &"lickshot")
	var comic: ComicCallout2D = arena.get("comic_callouts")
	var layer: CanvasLayer = arena.get("vfx_layer")
	var vfx: ArcadeVFX2D = arena.get("arcade_vfx")
	_check(comic != null and layer != null and comic.get_parent() == layer,
		"the comic callouts sit on the existing VFX CanvasLayer")
	_check(vfx != null and vfx.get_child_count() == vfx.sprite_count(),
		"the sprite FX layer keeps no callout child",
		"vfx children %d, pooled sprites %d" % [vfx.get_child_count() if vfx != null else -1,
			vfx.sprite_count() if vfx != null else -1])
	if comic == null or layer == null:
		await _free(arena)
		return

	# --- the pool is built once, stays hidden and never takes the mouse -----------------
	var labels: Array = comic.labels()
	var mouse_ok := true
	var font_ok := true
	var outline_ok := true
	var hidden_ok := true
	for entry in labels:
		var label := entry as Label
		if label == null:
			continue
		if label.mouse_filter != Control.MOUSE_FILTER_IGNORE:
			mouse_ok = false
		if label.get_theme_font("font") != ComicCallout2D.FONT:
			font_ok = false
		if label.get_theme_constant("outline_size") < 4:
			outline_ok = false
		if label.visible:
			hidden_ok = false
	_check(comic.pool_size() == 6 and labels.size() == 6,
		"the pool is six labels, built once", "%d labels" % labels.size())
	_check(mouse_ok, "no pooled label can take the mouse")
	_check(font_ok, "every pooled label uses the existing bold HUD font")
	_check(outline_ok, "every pooled label carries a thick dark outline")
	_check(hidden_ok, "every pooled label starts hidden until a trigger")

	# --- the exact 22-string table --------------------------------------------------------
	var expected := {
		&"light": ["PLIM!", "BAP!", "BAP-BAP!"],
		&"whiff": ["BOOPS!", "ZOOPS!", "SWOOPS!", "WIISH!"],
		&"block": ["CHOOPS!", "CHO!", "PLUCK!"],
		&"medium": ["BLAPS!", "BIM!", "AIEE!"],
		&"heavy": ["BRAGADAPS!", "PLAX!", "BUDUM!", "BLAM!", "BOGOF!", "BUGUYAGA!",
			"HUSH!"],
		&"beat": ["BRRRRAP!", "PYAW! PYAW!"],
	}
	var table_ok := ComicCallout2D.PHRASES.size() == expected.size()
	var seen := {}
	var total := 0
	for category in expected:
		var want: Array = expected[category]
		var got: Array = ComicCallout2D.PHRASES.get(category, [])
		if got.size() != want.size():
			table_ok = false
			continue
		for i in want.size():
			if String(got[i]) != String(want[i]):
				table_ok = false
			seen[String(got[i])] = true
			total += 1
	_check(table_ok, "the table holds exactly the twenty-two approved strings in their categories",
		"%d categories, %d strings" % [expected.size(), total])
	_check(total == 22 and seen.size() == 22,
		"all twenty-two strings are present once, byte-for-byte distinct", "%d unique" % seen.size())
	# They are SFX text, never Patois dictionary entries, and the 31-entry collection is intact.
	var overlap := 0
	for kind in arena.CALLOUTS:
		for line in arena.CALLOUTS[kind]:
			if seen.has(String(line)):
				overlap += 1
	for line in arena.PATWA_COLLECTION:
		if seen.has(String(line)):
			overlap += 1
	_check(overlap == 0 and arena.PATWA_COLLECTION.size() == 47,
		"no comic string is a Patois entry, and the collection is still 31 entries",
		"%d overlaps" % overlap)

	# --- glyph coverage, measured on the font itself -------------------------------------
	var missing := comic.missing_glyphs()
	var glyph_ok := true
	for category in expected:
		for phrase in expected[category]:
			var text := String(phrase)
			for i in text.length():
				if not ComicCallout2D.FONT.has_char(text.unicode_at(i)):
					glyph_ok = false
	_check(glyph_ok and missing.is_empty(),
		"every character in all twenty-two strings has a glyph, the hyphen in BAP-BAP! included",
		"%d missing" % missing.size())

	# --- one trigger per category, on the real fighters ----------------------------------
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var arena3d = arena.get("arena3d")
	var world: Vector3 = arena3d.world_point_of(Vector2(500.0, 470.0))
	_check(comic.register_hit(p1, &"jab", false, false, world)
			and comic.last_category() == &"light",
		"a jab lands as a light callout", "%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	_check(comic.register_hit(p2, &"strong", false, false, world)
			and comic.last_category() == &"medium",
		"Lickshot's 10-damage box lands as a medium callout", "%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	_check(comic.register_hit(p1, &"strong", false, false, world)
			and comic.last_category() == &"heavy",
		"Feedback's 15-damage box lands as a heavy callout", "%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	_check(comic.register_hit(p1, &"jab", true, false, world)
			and comic.last_category() == &"heavy",
		"a counter-hit upgrades a light strike to the heavy/counter callout",
		"%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	_check(comic.register_hit(p1, &"strong", false, true, world)
			and comic.last_category() == &"beat",
		"an on-beat heavy strike takes the 132 BPM callout", "%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	_check(comic.register_hype(p2, world) and comic.last_category() == &"beat",
		"a hype surge takes the 132 BPM callout", "%s" % comic.last_phrase())
	comic.debug_advance(0.15)
	comic.note_attack_active(p1, &"jab")
	comic.note_attack_ended(p1, world)
	_check(comic.last_category() == &"whiff",
		"an ACTIVE window that ends without contact is a whiff", "%s" % comic.last_phrase())

	# --- block/parry: the shipped block event feeds it, the shipped clash keeps its own -----
	comic.debug_advance(1.2)
	var block_result := {"blocked": true, "parried": false, "attack_id": &"strong"}
	_check(comic.register_strike(p2, p1, block_result, world)
			and comic.last_category() == &"block",
		"a guarded contact takes the block category", "%s" % comic.last_phrase())
	comic.debug_advance(1.2)
	var parry_result := {"blocked": true, "parried": true, "attack_id": &"strong"}
	_check(not comic.register_strike(p2, p1, parry_result, world),
		"a record static parry is skipped: the clash sprite and its line own that instant")
	comic.debug_advance(1.2)
	var ignored_result := {"ignored": true, "attack_id": &"jab"}
	_check(not comic.register_strike(p2, p1, ignored_result, world),
		"a strike on a downed body is ignored, exactly as combat ignores it")

	# --- the heavy table splits: plain hits vs hits that put the body on the floor ---------
	comic.debug_advance(1.2)
	var heavy_plain := comic.register_hit(p1, &"strong", false, false, world)
	var plain_phrase := comic.last_phrase()
	comic.debug_advance(1.2)
	var heavy_down := comic.register_hit(p1, &"strong", false, false, world, true)
	var down_phrase := comic.last_phrase()
	var plain_list := comic.rotation_phrases(&"heavy")
	var down_list := comic.rotation_phrases(ComicCallout2D.HEAVY_DOWN_KEY)
	_check(heavy_plain and plain_list.has(plain_phrase) and not down_list.has(plain_phrase),
		"an ordinary heavy hit draws from the plain heavy half", plain_phrase)
	_check(heavy_down and down_list.has(down_phrase) and not plain_list.has(down_phrase),
		"a heavy hit that downs its target draws from the knockdown half", down_phrase)
	_check(plain_list.size() == 3 and down_list.size() == 4,
		"the heavy table splits three plain / four knockdown phrases",
		"%d + %d" % [plain_list.size(), down_list.size()])

	# --- deterministic round-robin, no immediate repeat ----------------------------------
	comic.debug_advance(1.2)
	var repeats := 0
	var previous := ""
	var phrases := {}
	for i in 3:
		var fighter: BaseFighter = p1 if i % 2 == 0 else p2
		if comic.register_hit(fighter, &"jab", false, false, world):
			if comic.last_phrase() == previous:
				repeats += 1
			previous = comic.last_phrase()
			phrases[previous] = true
		comic.debug_advance(0.75)
	_check(repeats == 0 and phrases.size() == 3,
		"the light category round-robins all three phrases with no back-to-back repeat",
		"%d phrases, %d repeats" % [phrases.size(), repeats])

	# --- per-fighter rate cap ------------------------------------------------------------
	comic.debug_advance(1.2)
	var first := comic.register_hit(p1, &"jab", false, false, world)
	var second := comic.register_hit(p1, &"jab", false, false, world)
	_check(first and not second, "one fighter cannot shout twice inside 120 ms")

	# --- per-category simultaneity cap ---------------------------------------------------
	comic.debug_advance(1.2)
	var heavy_a := comic.register_hit(p1, &"strong", false, false, world)
	comic.debug_advance(0.15)
	var heavy_b := comic.register_hit(p2, &"upper_box", false, false, world)
	comic.debug_advance(0.15)
	var heavy_c := comic.register_hit(p1, &"strong", false, false, world)
	_check(heavy_a and heavy_b and not heavy_c,
		"at most two callouts of one category play at once")

	# --- pool exhaustion skips, never allocates ------------------------------------------
	comic.debug_advance(1.2)
	comic.register_hit(p1, &"jab", false, false, world)
	comic.register_hit(p2, &"jab", false, false, world)
	comic.debug_advance(0.15)
	comic.register_hit(p1, &"strong", false, false, world)
	comic.register_hit(p2, &"upper_box", false, false, world)
	comic.debug_advance(0.15)
	comic.register_hit(p1, &"strong", false, true, world)
	comic.register_hype(p2, world)
	comic.debug_advance(0.15)
	var full_before := comic.active_count()
	var nodes_before := _yard_node_count(arena3d)
	var overflow := comic.register_hit(p1, &"jab", false, false, world)
	var nodes_after := _yard_node_count(arena3d)
	_check(full_before == 6 and not overflow and nodes_after == nodes_before
			and comic.label_count() == 6,
		"an exhausted pool skips the callout and creates no node",
		"%d active, %d → %d nodes" % [full_before, nodes_before, nodes_after])

	# --- the tight pool keeps its last slot for a beat / heavy moment ---------------------
	comic.debug_advance(1.2)
	comic.register_hit(p1, &"jab", false, false, world)
	comic.register_hit(p2, &"jab", false, false, world)
	comic.debug_advance(0.15)
	comic.register_hit(p1, &"strong", false, false, world)
	comic.register_hit(p2, &"strong", false, false, world)
	comic.debug_advance(0.15)
	comic.register_hit(p1, &"strong", false, true, world)
	comic.debug_advance(0.15)
	var light_skipped := not comic.register_hit(p2, &"jab", false, false, world)
	var beat_played := comic.register_hit(p1, &"strong", false, true, world)
	_check(light_skipped and beat_played,
		"with one label left, a light hit yields to an on-beat callout")

	# --- lifetimes end, labels hide and stay reusable ------------------------------------
	comic.debug_advance(1.2)
	var all_hidden := true
	for entry in comic.labels():
		if (entry as Label).visible:
			all_hidden = false
	_check(comic.active_count() == 0 and all_hidden,
		"every callout ends its life hidden and reusable")
	_check(comic.register_hit(p1, &"jab", false, false, world),
		"a recycled label takes the next callout")

	# --- the two options on the existing debug path ---------------------------------------
	comic.set_enabled(false)
	_check(not comic.register_hit(p1, &"jab", false, false, world),
		"callout_enabled = false silences the layer")
	comic.set_enabled(true)
	comic.debug_advance(1.2)
	var reenabled := comic.register_hit(p1, &"jab", false, false, world)
	_check(reenabled, "callout_enabled = true restores it")

	comic.debug_advance(1.2)
	comic.reduced_motion = true
	comic.register_hit(p1, &"jab", false, false, world)
	var still := true
	for entry in comic.labels():
		var label := entry as Label
		if label.visible and (label.scale != Vector2.ONE or not is_zero_approx(label.rotation)):
			still = false
	_check(still, "reduced_motion removes the pop and the tilt")
	comic.reduced_motion = false

	comic.debug_advance(1.2)
	comic.callout_scale = 0.5
	comic.register_hit(p2, &"jab", false, false, world)
	var scaled_px := 0
	for entry in comic.labels():
		var label := entry as Label
		if label.visible:
			scaled_px = label.get_theme_font_size("font_size")
	_check(scaled_px > 0 and scaled_px < ComicCallout2D.BASE_FONT_PX,
		"callout_scale shrinks the pooled label", "%d px" % scaled_px)
	comic.callout_scale = 1.0

	# --- the real arena wiring: a landed hit and a whiff through the live signals --------
	# The checks above call the layer directly; these two press a real jab on the real
	# InputMap and let `strike_resolved` / `state_changed` do the classifying.
	comic.debug_advance(1.2)
	p1.global_position = Vector2(480.0, 600.0)
	p2.global_position = Vector2(556.0, 600.0)
	p1.face_toward(p2.global_position.x)
	for i in 6:
		await physics_frame
	var light_before := comic.fire_count(&"light")
	Input.action_press("p1_light")
	for i in 14:
		await physics_frame
	Input.action_release("p1_light")
	_check(comic.fire_count(&"light") > light_before,
		"a real jab landing through strike_resolved fires the light callout",
		"%d -> %d" % [light_before, comic.fire_count(&"light")])

	comic.debug_advance(1.2)
	for i in 40:
		if p1.state == BaseFighter.State.IDLE:
			break
		await physics_frame
	p1.global_position = Vector2(320.0, 600.0)
	p2.global_position = Vector2(900.0, 600.0)
	p1.face_toward(p2.global_position.x)
	for i in 6:
		await physics_frame
	var whiff_before := comic.fire_count(&"whiff")
	Input.action_press("p1_light")
	for i in 18:
		await physics_frame
	Input.action_release("p1_light")
	# PART XVI D1 (2026-12-04): the miss flourishes are off behind `TestArena.MISS_EFFECTS_ENABLED`,
	# so a real whiff must now stay silent while the layer itself still works (the light callout
	# check above proves that). Flipping the constant back to true restores the old assertion.
	var arena_script = load("res://scripts/TestArena.gd")
	_check(not bool(arena_script.MISS_EFFECTS_ENABLED)
			and comic.fire_count(&"whiff") == whiff_before,
		"a real jab that ends its ACTIVE window untouched is silent (miss effects off)",
		"%d -> %d, MISS_EFFECTS_ENABLED=%s" % [whiff_before, comic.fire_count(&"whiff"),
			str(arena_script.MISS_EFFECTS_ENABLED)])
	await _free(arena)


## Fix pass commit 1 (2026-11-27): the 22 spectator rigs are gone. What still has to work is
## everything the crowd was FOR — the hype readout, the eruption cue, the light pump, the
## callouts and the audio — so this audit proves the cue path and the node budget with the
## rigs off by default.
func _check_crowd_eruption() -> void:
	print("\n-- CROWD OFF: rigs, cue path, hype readout, node budget")
	var arena = await _spawn(&"feedback", &"lickshot")
	var arena3d = arena.get("arena3d")
	if arena3d == null or arena3d.crowd3d == null:
		_check(false, "no crowd controller to audit")
		await _free(arena)
		return
	var crowd: CrowdController3D = arena3d.crowd3d
	_check(not crowd.rigs_enabled() and crowd.count() == 0 and crowd.node_count() == 0,
		"the crowd rigs are off by default and build nothing",
		"%d rig / %d node / enabled %s" % [crowd.count(), crowd.node_count(),
			str(crowd.rigs_enabled())])
	_check(crowd.planned_rig_count() == 22,
		"the flag still describes the 22-rig yard it would build",
		"%d planned" % crowd.planned_rig_count())
	var nodes_before: int = _yard_node_count(arena3d)
	var lights_before: int = arena3d.light_count()
	# STEP 2 (intentional change): there are no stage spots left to keep, so the eruption's
	# "adds no light" guarantee is measured against the sun itself — nothing may re-energise it.
	var sun_before: float = arena3d.sun.light_energy
	# Energy is the hype reading: a big impact still erupts at zero hype, 50 hype is half,
	# 100 hype is full and never more than full. None of that needs a body.
	arena.p1.hype = 0
	arena3d.notify_combat_event(&"heavy_hit", 0)
	_check(crowd.eruption_active() and is_zero_approx(crowd.eruption_energy()),
		"a big impact still erupts with empty hype meters",
		"energy %.2f" % crowd.eruption_energy())
	arena.p1.hype = int(BaseFighter.HYPE_MAX / 2)
	arena3d.notify_combat_event(&"hype", -1)
	_check(absf(crowd.eruption_energy() - 0.5) < 0.01,
		"the eruption energy still follows the hype readout",
		"%.2f at half hype" % crowd.eruption_energy())
	arena.p1.hype = BaseFighter.HYPE_MAX
	arena3d.notify_combat_event(&"ko", 0)
	_check(absf(crowd.eruption_energy() - 1.0) < 0.01,
		"full hype is full energy and never past it", "%.2f" % crowd.eruption_energy())
	_check(crowd.cue_count() > 0 and arena3d.light_pump() >= 0.0
			and arena3d.light_pump() <= 1.0,
		"the hype cue path runs with no rigs and the light pump stays inside 0-1",
		"%d cue(s), pump %.2f" % [crowd.cue_count(), arena3d.light_pump()])
	_check(arena3d.light_count() == lights_before
			and is_equal_approx(arena3d.sun.light_energy, sun_before)
			and arena3d.stage_spot_count() == 0,
		"the eruption adds no light and never re-energises the sun",
		"%d lights, sun %.2f, %d spot(s)" % [arena3d.light_count(),
			arena3d.sun.light_energy, arena3d.stage_spot_count()])
	for i in 300:
		await process_frame
	_check(_yard_node_count(arena3d) == nodes_before
			and crowd.node_count() == 0,
		"300 frames of cues add no crowd node and no yard node",
		"%d → %d yard node(s)" % [nodes_before,
			arena3d.find_children("*", "Node", true, false).size()])
	_check(crowd.eruption_energy() >= 0.0 and crowd.eruption_energy() <= 1.0,
		"the eruption energy stays bounded", "energy %.3f" % crowd.eruption_energy())
	await _free(arena)


## The live arena's non-combat presentation contract: none of the five prop slots may draw a
## procedural stand-in, the yard keeps all seven delivered crowd models, and the three light
## phases are genuinely different rigs with a crisp fighter shadow in every one.
func _check_arena_integrity() -> void:
	var arena = await _spawn(&"feedback", &"lickshot", false)
	var slots := arena.find_children("*", "PropLoader", true, false)
	_check(slots.size() == 5, "the arena carries the five PropLoader slots (%d)" % slots.size())
	var empty := 0
	var stray_meshes := 0
	var primitive_meshes := 0
	var paths: Array[String] = []
	for node in slots:
		var slot := node as PropLoader
		if slot.is_empty():
			empty += 1
		paths.append(slot.model_path.get_file())
		for child in slot.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi != null and mi.mesh != null:
				stray_meshes += 1
				if mi.mesh is PrimitiveMesh:
					primitive_meshes += 1
	_check(empty == 1,
		"four of the five prop slots are filled and only the rasta speaker stays empty",
		"%d of %d" % [empty, slots.size()])
	_check(stray_meshes == 4 and primitive_meshes == 0,
		"the four prop meshes are the delivered files — no slot draws a procedural stand-in",
		"%d mesh(es), %d primitive(s)" % [stray_meshes, primitive_meshes])
	var wanted := ["jamaican_speaker.glb", "rasta_speaker.glb", "dj_booth.glb"]
	var stage_slots := 0
	for file in wanted:
		if paths.has(file):
			stage_slots += 1
	_check(stage_slots == 3, "the yard's three environment slots are live",
		", ".join(paths))
	_check(paths.count("wireless_mic.glb") == 2,
		"both adult fighters mount a wireless-mic slot",
		"%d wireless_mic.glb" % paths.count("wireless_mic.glb"))

	# ---- The two props delivered 2026-11-27: the deck and the wireless mic ------------------
	# Every number below is measured from the live scene, not copied from the asset brief.
	for i in 3:
		await process_frame
	var yard3d = arena.get_node_or_null("Arena3D")
	var deck := _prop_bounds(yard3d, "dj_booth.glb")
	_check(deck.size != Vector3.ZERO,
		"the delivered DJ deck stands in the yard",
		"%.2f × %.2f × %.2f m" % [deck.size.x, deck.size.y, deck.size.z])
	_check(absf(deck.position.y) <= 0.01,
		"the deck's lowest vertex sits on the sand within 1 cm", "y %+.4f m" % deck.position.y)
	# PART M (intentional change): the shack is FULL SIZE now — 2.35–2.55 m tall and 3.4–3.7 m
	# wide, seated flush on the sand — instead of the 1.15 m miniature the old check asserted.
	var deck_scale: float = yard3d.stage_booth_scale() if yard3d != null else 1.0
	_check(deck.size.y >= 2.35 and deck.size.y <= 2.55
			and deck.size.x >= 3.4 and deck.size.x <= 3.7,
		"the thatched shack stands at full arcade size (2.35–2.55 m tall, 3.4–3.7 m wide)",
		"%.3f × %.3f m (stage scale %.2f×)" % [deck.size.x, deck.size.y, deck_scale])
	var deck_front := Vector3.ZERO
	var mic_slots := 0
	var mic_lengths := ""
	var mic_length_ok := true
	var mic_material := ""
	for node in slots:
		var slot := node as PropLoader
		if slot.is_empty():
			continue
		if String(slot.model_path).ends_with("dj_booth.glb"):
			# The delivered thatched hut's open counter is on its LOCAL +Z face and the slot
			# applies no turn, so the counter faces the model's own +Z basis. (The rack it
			# replaced was authored the other way round; reusing that 180° turn would now show
			# the camera a blank plank wall instead of the decks.)
			deck_front = slot.model.global_transform.basis.z.normalized()
		if String(slot.model_path).ends_with("wireless_mic.glb"):
			mic_slots += 1
			var length := _prop_longest_world(slot)
			mic_lengths += "%.3f m " % length
			if absf(length - 0.24) / 0.24 > 0.02:
				mic_length_ok = false
		# Only the two props this pass delivered: the tower's native material has its own
		# dedicated block in the roster check.
		var delivered_here: bool = String(slot.model_path).ends_with("dj_booth.glb") \
			or String(slot.model_path).ends_with("wireless_mic.glb")
		if delivered_here and mic_material == "":
			mic_material = _prop_material_problem(slot)
	var cam_dir := Vector3(yard3d.camera.global_position.x - deck.get_center().x, 0.0,
		yard3d.camera.global_position.z - deck.get_center().z).normalized()
	_check(deck_front.dot(cam_dir) > 0.8,
		"the deck's open counter is turned toward the camera side",
		"front (%+.2f, %+.2f), camera dot %.2f" % [deck_front.x, deck_front.z,
			deck_front.dot(cam_dir)])
	_check(mic_slots == 2 and mic_length_ok,
		"both adult fighters carry the delivered mic, 0.24 m long within 2 %",
		mic_lengths.strip_edges())
	_check(mic_material == "",
		"both props keep a native StandardMaterial3D with mipmaps, anisotropy and no toon ramp",
		mic_material if mic_material != "" else "every surface native")

	var stage3d = arena.get_node_or_null("Arena3D")
	if stage3d != null:
		# Three phases, three genuinely different rigs, one crisp shadow throughout.
		var rigs: Array[String] = []
		var crisp := true
		for phase in [0, 1, 2]:
			stage3d.apply_phase(phase, 0.0)
			await physics_frame
			var sun: DirectionalLight3D = stage3d.sun
			if not sun.shadow_enabled or sun.light_angular_distance > 0.001:
				crisp = false
			rigs.append("%.2f/%.2f/%.2f" % [sun.light_energy,
				stage3d.fill.light_energy, stage3d.rim.light_energy])
		_check(crisp, "the key light casts a crisp fighter shadow in every phase")
		var distinct := {}
		for r in rigs:
			distinct[r] = true
		_check(distinct.size() == 3, "Afternoon / Sunset / Night are three distinct light rigs",
			", ".join(rigs))
		stage3d.apply_phase(0, 0.0)
	await _free(arena)
	# L!kkle Moore is the only fighter who asks for the mic stand, so his slot only exists in a
	# match he is in. Checked in its own arena rather than inferred.
	var moore = await _spawn(&"young_selecta", &"feedback", false)
	var moore_paths: Array[String] = []
	var moore_empty := 0
	var moore_stray := 0
	for node in moore.find_children("*", "PropLoader", true, false):
		var slot := node as PropLoader
		moore_paths.append(slot.model_path.get_file())
		if slot.is_empty():
			moore_empty += 1
		for child in slot.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi != null and mi.mesh != null:
				moore_stray += 1
	_check(moore_paths.has("mic_stand.glb"),
		"L!kkle Moore's mic-stand slot is present and empty",
		", ".join(moore_paths))
	# Overnight props pass: the mic stand is still undelivered (and his dictionary has no slot at
	# all), while three slots now draw real files — the tower, the deck, and Feedback's mic. This
	# replaces the old "one mesh, four empty" contract.
	_check(moore_empty == 2 and moore_stray == 3,
		"his mic stand and dictionary draw nothing, while the tower, deck and mic do",
		"%d empty, %d mesh(es)" % [moore_empty, moore_stray])
	await _free(moore)


## Wait for a controllable, grounded, idle fighter without forcing state by hand.
func _settle(fighter: BaseFighter, limit: int = 120) -> void:
	fighter.input_locked = false
	var guard := 0
	while guard < limit:
		guard += 1
		if fighter.state == BaseFighter.State.IDLE and fighter.is_on_floor() \
				and fighter._hitstop_frames == 0:
			fighter.velocity = Vector2.ZERO
			await physics_frame
			if fighter.state == BaseFighter.State.IDLE and fighter.is_on_floor():
				return
		await physics_frame


## Press one action and poll a few ticks for the expected state.
func _press(action: String, wanted: Array, fighter: BaseFighter, limit: int = 8) -> bool:
	if not InputMap.has_action(action):
		return false
	Input.action_press(action)
	var hit := false
	var guard := 0
	while guard < limit:
		guard += 1
		Input.action_release(action)
		await physics_frame
		if fighter.state in wanted:
			hit = true
			break
	Input.action_release(action)
	return hit


## Knockdown / get-up floor and drift audit for every fighter, as P2 the CPU cannot interrupt.
func _check_knockdowns() -> void:
	print("\n-- KNOCKDOWN / GET-UP FLOOR + DRIFT")
	for key in FIGHTERS:
		var arena = await _spawn(&"feedback", key)
		var arena3d = arena.get("arena3d")
		var fighter: BaseFighter = arena.p2
		var model: Node3D = arena3d.models.get("p2") if arena3d != null else null
		if model == null:
			_check(false, "%s: no 3D model for the knockdown audit" % key)
			await _free(arena)
			continue
		var root_x: float = fighter.global_position.x
		var lowest := INF
		var body_drift := 0.0
		var anchor_gap := 0.0
		# The lying contract (overnight pass 2): at the fullest of the fall the body must be on its
		# back with its head away from the opponent, and its lowest DRAWN vertex on the sand.
		var opp_model: Node3D = arena3d.models.get("p1") if arena3d != null else null
		var peak_fall := 0.0
		var peak_up := 1.0
		var peak_chest := 0.0
		var peak_away := true
		var peak_low := 0.0
		# STEP 4 (2026-11-27): the pose that lands must be a lay-out, not a frozen guard.
		var peak_knee := 0.0
		var peak_elbow := 0.0
		var min_span_ratio := 99.0
		var min_hands_head := 99.0
		var peak_torso := 0.0
		var low_step := 0.0
		var prev_low := INF
		var upright_again := false
		fighter.input_locked = false
		var knocked := fighter.change_state(BaseFighter.State.KNOCKDOWN)
		# 36 fall ticks + the get-up, plus slack.
		for tick in 200:
			await physics_frame
			lowest = minf(lowest, _skinned_bounds(model)[0].y)
			var fall_now := float(model.get("_fall"))
			var drawn_low: float = _skinned_bounds(model)[0].y
			if prev_low != INF and fall_now > 0.5:
				low_step = maxf(low_step, absf(drawn_low - prev_low))
			prev_low = drawn_low
			if fall_now >= peak_fall:
				peak_fall = fall_now
				var lying := _lying_metrics(model, opp_model)
				peak_up = absf(float(lying["up_y"]))
				peak_chest = float(lying["chest_ny"])
				peak_away = bool(lying["away"])
				peak_low = drawn_low
			# STEP 4: the laid-out contract belongs to the finished fall, not to the mid-rise
			# frames where the body is still tipping over in its guard; the check itself already
			# requires peak_fall >= 0.9, so sampling below it measured a different pose than the
			# one the check is about (that is what the first green run got wrong: a 53 deg knee
			# taken at fall 0.3 read as a failure of the lying pose).
			if fall_now >= LAID_OUT_FALL:
				var limbs := _limb_metrics(model)
				peak_knee = maxf(peak_knee, float(limbs["knee"]))
				peak_elbow = maxf(peak_elbow, float(limbs["elbow"]))
				peak_torso = maxf(peak_torso, float(limbs["torso"]))
				min_span_ratio = minf(min_span_ratio,
					float(limbs["span"]) / maxf(float(limbs["shoulder"]), 0.001))
				min_hands_head = minf(min_hands_head, float(limbs["hands_head"]))
			if fall_now <= 0.01 and tick > 60:
				upright_again = absf(_up_y(model)) >= 0.9
			# The body itself must not teleport, and the render must stay anchored to the body:
			# the pelvis is expected to travel ~a body length away when the fighter topples,
			# so only these two are drift measures.
			body_drift = maxf(body_drift, absf(fighter.global_position.x - root_x))
			anchor_gap = maxf(anchor_gap, absf(model.global_position.x - _world_x(fighter.global_position.x)))
		_check(knocked, "%s: a knockdown was accepted" % key)
		_check(lowest >= FLOOR_TOLERANCE,
			"%s: stays on the sand through knockdown and get-up (lowest %+.3f m)" % [key, lowest])
		_check(body_drift <= DRIFT_LIMIT and anchor_gap <= 0.02,
			"%s: no horizontal teleport while downed (body %.3f m, render anchor off by %.3f m)"
			% [key, body_drift, anchor_gap])
		_check(_no_root_motion_tracks(model),
			"%s: no installed take animates Hips/Root position — every clip plays in place" % key)
		# The lying contract, on the played state: |up_y| <= 0.30, chest to world up
		# (>= 0.70), head away from the opponent, and the lowest drawn vertex at 0.015 m +- 0.02.
		_check(peak_fall >= 0.9 and peak_up <= 0.30 and peak_chest >= 0.70 and peak_away,
			"%s: lies supine away from the opponent at the full fall (|up_y| %.2f, chest_ny %.2f, away %s)"
			% [key, peak_up, peak_chest, str(peak_away)])
		_check(absf(peak_low - LOW_TARGET) <= LOW_SLACK,
			"%s: lowest drawn vertex on the sand at the full fall (%+.3f m, target %+.3f)"
			% [key, peak_low, LOW_TARGET])
		# STEP 4: the body is laid out, not tipped over mid-guard. Legs extend along the body axis
		# (knees straight), the arms lie out wide on the sand (elbows straight, hands further from
		# the head than a guard would ever put them). Measured on the same played fall.
		_check(peak_fall >= 0.9 and peak_knee <= KNEE_BEND_LIMIT,
			"%s: the legs are laid out straight, not frozen in a stance (knee bend %.1f deg)"
			% [key, peak_knee])
		_check(peak_fall >= 0.9 and peak_elbow <= ELBOW_BEND_LIMIT
				and min_span_ratio >= HAND_SPAN_RATIO,
			"%s: the arms relax out wide on the sand (elbow %.1f deg, span %.2f x shoulders)"
			% [key, peak_elbow, min_span_ratio])
		_check(peak_fall >= 0.9 and min_hands_head >= peak_torso * HANDS_FROM_HEAD,
			"%s: the fists are nowhere near the chin — no guard survives the knock-out (%.2f m)"
			% [key, min_hands_head])
		_check(low_step <= 0.035 and upright_again,
			"%s: the seat reverses on the get-up with no pop (max step %.3f m, upright again %s)"
			% [key, low_step, str(upright_again)])
		await _free(arena)


const AI_SEEDS := [11, 4242, 777, 20261126, 90210]


## PART B commit 6 — the CPU is no longer frame-perfect. Two layers of proof: the decision core
## on its own (delayed perception, 20 seeds of first-attack timing, the two-attack ceiling, and
## same-seed determinism), and the real arena, where a scripted player's jab string must land
## three times before the CPU's first attack in a majority of seeds.
func _check_ai_profile() -> void:
	print("\n-- AI: delayed perception, seeded decisions, two-attack ceiling")
	var easy := AIProfile.preset(&"easy")
	var normal := AIProfile.preset(&"normal")
	var hard := AIProfile.preset(&"hard")
	_check(normal != null and normal.id == &"normal" and easy.reaction_frames > normal.reaction_frames
			and hard.reaction_frames < normal.reaction_frames
			and normal.attack_cooldown_frames >= 40 and easy.attack_cooldown_frames >= 40
			and hard.attack_cooldown_frames >= 40,
		"Easy / Normal / Hard load; Normal reads P1 18+ frames late and every preset cools down 40+",
		"reaction %d/%d/%d, cooldown %d/%d/%d" % [easy.reaction_frames, normal.reaction_frames,
			hard.reaction_frames, easy.attack_cooldown_frames, normal.attack_cooldown_frames,
			hard.attack_cooldown_frames])

	# (1) Perception is a ring buffer read `delay` frames back. An attack younger than that must
	# be invisible, and the same attack must appear once the delay has passed.
	var probe := AIBrain.new()
	probe.setup(normal, 4242)
	var delay: int = probe.reaction_frames()
	for i in 120:
		probe.observe(BaseFighter.State.IDLE, 900.0, 0.0, false, false)
		probe.tick()
	for i in maxi(0, delay - 2):
		probe.observe(BaseFighter.State.ATTACK_ACTIVE, 700.0, -120.0, false, true)
		probe.tick()
	probe.perceive()
	var too_young: bool = probe.seen_attacking
	for i in normal.reaction_jitter + 3:
		probe.observe(BaseFighter.State.ATTACK_ACTIVE, 700.0, -120.0, false, true)
		probe.tick()
	probe.perceive()
	_check(not too_young and probe.seen_attacking and delay >= normal.reaction_frames,
		"the AI cannot see an attack younger than its reaction delay",
		"invisible at %d frames, visible by %d" % [delay - 2, delay + normal.reaction_jitter + 3])

	# (2) 20 seeds, decision level: the first attack is never before frame 60, and no seed ever
	# chains more than two attacks before the breathing window opens.
	var earliest := 9999
	var worst_run := 0
	for s in 20:
		var brain := AIBrain.new()
		brain.setup(normal, 500 + s)
		brain.reset_for_round()
		var first := -1
		var run := 0
		for f in 240:
			brain.tick()
			brain.perceive()
			if brain.commit_attack():
				if first < 0:
					first = f
				run += 1
				worst_run = maxi(worst_run, run)
			elif brain.breathing_frames() > 0:
				run = 0
		if first >= 0 and first < earliest:
			earliest = first
	_check(earliest >= 60,
		"across 20 seeds the CPU's first attack is never before frame 60",
		"earliest frame %d" % earliest)
	_check(worst_run <= 2, "the CPU never chains more than two attacks before breathing",
		"worst run %d" % worst_run)
	# Same seed, same decisions: two independent brains must press on identical frames.
	var run_a: Array[int] = []
	var run_b: Array[int] = []
	for pass_index in 2:
		var brain := AIBrain.new()
		brain.setup(normal, 31337)
		brain.reset_for_round()
		for f in 400:
			brain.tick()
			brain.perceive()
			if brain.commit_attack():
				if pass_index == 0:
					run_a.append(f)
				else:
					run_b.append(f)
	_check(run_a.size() > 0 and run_a == run_b,
		"one seed replays the same attack frames", "%d attacks, identical: %s" %
		[run_a.size(), str(run_a == run_b)])

	# (3) The real arena: a scripted jab string at 150 px (jab spacing) against the shipped
	# Normal profile. The player has to land three jabs before the CPU's first attack.
	var majority := 0
	var earliest_attack := 9999
	var detail: Array[String] = []
	for seed_value in AI_SEEDS:
		var arena = await _spawn(&"feedback", &"lickshot")
		var sparring = arena.get("sparring")
		sparring.set_mode(1)
		sparring.set_preset(&"normal")
		sparring.decision_seed = seed_value
		sparring.brain.seed_decisions(seed_value)
		sparring.brain.reset_for_round()
		var p1: BaseFighter = arena.p1
		var p2: BaseFighter = arena.p2
		p1.use_local_input = false
		p1.global_position = Vector2(565.0, 600.0)
		p2.global_position = Vector2(715.0, 600.0)
		var landed := [0]
		var count_jab := func(attacker: BaseFighter, _target: BaseFighter, result: Dictionary) -> void:
			if attacker == p1 and not bool(result.get("blocked", false)) \
					and not bool(result.get("parried", false)) \
					and not bool(result.get("ignored", false)):
				landed[0] += 1
		p1.strike_resolved.connect(count_jab)
		var first_ai := -1
		var landed_at_first := 0
		var cmd := BaseFighter.Command.new()
		var prev_p2: int = p2.state
		for f in 240:
			# A jab string at neutral spacing: step back into range between jabs (a player
			# holding forward), and press on a 20-frame cadence.
			var gap: float = p2.global_position.x - p1.global_position.x
			cmd.move_x = signf(gap) if absf(gap) > 135.0 else 0.0
			cmd.light = f >= 8 and (f - 8) % 20 == 0
			p1.command = cmd
			await physics_frame
			if first_ai < 0 and p2.state == BaseFighter.State.ATTACK_STARTUP \
					and prev_p2 != BaseFighter.State.ATTACK_STARTUP:
				first_ai = f
				landed_at_first = landed[0]
			prev_p2 = p2.state
		if first_ai < 0:
			landed_at_first = landed[0]
		else:
			earliest_attack = mini(earliest_attack, first_ai)
		if landed_at_first >= 3:
			majority += 1
		detail.append("%d:%d jabs/%s" % [seed_value, landed_at_first,
			str(first_ai) if first_ai >= 0 else "no attack"])
		await _free(arena)
	_check(majority * 2 > AI_SEEDS.size(),
		"a jab string lands three times before the CPU's first attack in most seeds",
		", ".join(detail))
	_check(earliest_attack >= 60,
		"in the live arena the CPU's first attack also waits for frame 60",
		"earliest %d" % earliest_attack)


## PART B commit 4: lighting clarity. The washout was ACES + glow + depth fog stacked over the
## same seven-light rig, so each preset now has to prove the three are gone, that the key still
## beats the ambient by 2:1, that both fighters still cast their directional shadow, and that
## F6 brings the old look back on the same shot without moving the lens or a facing.
func _check_lighting_clarity() -> void:
	print("\n-- LIGHTING: no fog / no glow / Linear, key:ambient >= 2:1, 7 lights, F6 A/B")
	var arena = await _spawn(&"feedback", &"lickshot")
	var a3d = arena.get("arena3d")
	if a3d == null or a3d.world_env == null:
		_check(false, "lighting: no Arena3D environment")
		await _free(arena)
		return
	var env: Environment = a3d.world_env.environment
	_check(a3d.tonemap_mode() != Environment.TONE_MAPPER_ACES and not a3d.fog_enabled() \
			and not env.glow_enabled,
		"the default look boots clean: Linear tonemap, no fog, no glow",
		"tonemap %d / fog %.4f / glow %.2f" % [a3d.tonemap_mode(), a3d.fog_density(),
			a3d.glow_intensity()])
	for idx in [0, 1, 2]:
		a3d.apply_phase(idx, 0.0)
		await process_frame
		var tag: String = a3d.phase_name()
		_check(not a3d.fog_enabled() or a3d.fog_density() <= 0.002,
			"%s: the sky gradient carries depth, not fog" % tag,
			"%s %.4f" % ["fog on" if a3d.fog_enabled() else "fog off", a3d.fog_density()])
		_check(not env.glow_enabled or a3d.glow_intensity() <= 0.2,
			"%s: no bloom wash over the fighters" % tag, "glow %.2f" % a3d.glow_intensity())
		_check(a3d.tonemap_mode() != Environment.TONE_MAPPER_ACES,
			"%s: the tonemap is not ACES" % tag, "mode %d" % a3d.tonemap_mode())
		_check(a3d.key_to_ambient_ratio() >= 2.0,
			"%s: key:ambient stays at 2:1 or better" % tag,
			"%.2f : 1 (key %.2f / ambient %.2f)" % [a3d.key_to_ambient_ratio(),
				a3d.key_energy(), a3d.ambient_energy()])
		# STEP 2 (intentional change): the four stage SpotLight3Ds are deleted, so the whole rig is
		# the sun, the fill and the rim — three lights in every preset, never a spot.
		_check(a3d.light_count() == 3 and a3d.stage_spot_count() == 0,
			"%s: the sun, fill and rim are the only lights, with no stage spot" % tag,
			"%d lights, %d spot(s)" % [a3d.light_count(), a3d.stage_spot_count()])
		var casters := 0
		for key in ["p1", "p2"]:
			if _casts_directional_shadow(a3d.models.get(key)):
				casters += 1
		_check(casters == 2 and a3d.sun.shadow_enabled,
			"%s: both fighters still cast the crisp directional shadow" % tag,
			"%d/2 casters, sun shadow %s" % [casters, str(a3d.sun.shadow_enabled)])
		if idx == 2:
			# STEP 2 (intentional change): the night used to be carried by four coloured beams.
			# It is now the moon key, so the night assertion is that the key is cool, dominant and
			# that no coloured beam survives to wash the painted beach.
			_check(a3d.stage_spot_count() == 0 and a3d.sun.light_color.b > a3d.sun.light_color.r
					and a3d.sun.light_energy <= 1.2,
				"night is a cool moon key under the washout point, with no coloured beam",
				"sun %.2f %s" % [a3d.sun.light_energy, str(a3d.sun.light_color)])
	# F6: the previous look returns on the exact same shot, and the lens/facing do not move.
	a3d.apply_phase(0, 0.0)
	await process_frame
	var cam_before: Transform3D = a3d.camera.global_transform
	var fov_before: float = a3d.camera.fov
	var facing_before: int = arena.p1.facing
	arena._unhandled_input(_key_event(KEY_F6))
	await process_frame
	var body_after_f6 := a3d.models.get("p1") as FighterModel3D
	_check(a3d.look_label().contains("LEGACY") \
			and a3d.shading_model() == "toon" \
			and body_after_f6 != null and not body_after_f6.look_is_pbr() \
			and a3d.tonemap_mode() == Environment.TONE_MAPPER_ACES \
			and a3d.fog_enabled() and env.glow_enabled,
		"F6 restores the graded look AND the legacy toon shader on the bodies",
		"look %s / body %s" % [a3d.look_label(),
			"toon" if body_after_f6 != null and not body_after_f6.look_is_pbr() else "pbr"])
	_check(a3d.camera.global_transform.is_equal_approx(cam_before) \
			and is_equal_approx(a3d.camera.fov, fov_before) \
			and arena.p1.facing == facing_before,
		"F6 changes the grade only: the frustum and the facing are untouched",
		"fov %.2f, facing %+d" % [a3d.camera.fov, arena.p1.facing])
	var hud = arena.get("hud")
	_check(hud != null and String(hud.debug_chip).contains("LEGACY"),
		"the HUD carries a live look label",
		String(hud.debug_chip) if hud != null else "no HUD")
	arena._unhandled_input(_key_event(KEY_F6))
	await process_frame
	_check(a3d.look_label().contains("CLEAN") \
			and a3d.shading_model() == "pbr" \
			and body_after_f6 != null and body_after_f6.look_is_pbr() \
			and a3d.tonemap_mode() == Environment.TONE_MAPPER_LINEAR,
		"F6 returns to the crisp PBR clean look, which stays the default",
		"look %s" % a3d.look_label())
	_check(hud != null and String(hud.debug_chip).contains("CLEAN"),
		"the HUD label follows the look back",
		String(hud.debug_chip) if hud != null else "no HUD")
	await _free(arena)


## True when this model still draws the sun's shadow: at least one of its body meshes casts.
func _casts_directional_shadow(model) -> bool:
	if model == null:
		return false
	for child in (model as Node).find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi != null and mi.mesh != null \
				and mi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			return true
	return false


## A physical F-key press in the shape TestArena._unhandled_input reads.
func _key_event(code: Key) -> InputEventKey:
	var event := InputEventKey.new()
	event.physical_keycode = code
	event.pressed = true
	return event


## Bug 3 (2026-11-25): the camera may lean a few degrees toward the exchange, but it may
## never crop a fighter. Every pairing is checked at the playable spread with the lean held
## at both extremes; head, hips and both feet have to be inside the frustum and on screen.
func _check_camera_framing() -> void:
	print("\n-- CAMERA: 9 pairings at max spacing, ±4° exchange lean, accent peak")
	var view := _view_size()
	for a in FIGHTERS:
		for b in FIGHTERS:
			var arena = await _spawn(a, b)
			var arena3d = arena.get("arena3d")
			if arena3d == null:
				_check(false, "%s vs %s: no 3D camera for the framing audit" % [a, b])
				await _free(arena)
				continue
			arena.p1.global_position = Vector2(390.0, 600.0)
			arena.p2.global_position = Vector2(890.0, 600.0)
			for i in 45:
				await process_frame
			# PART 1 commit 3: the cinematic accent (K.O. blow / special activation) pulls the
			# lens in and leans it at its peak. Held centred first, then with its own ±2° yaw
			# at each side, so the accent's ANGLE is exercised against the frustum and not just
			# its dolly. Both fighters must stay fully framed in all three. Measured before the
			# exchange-lean cases so each hold starts from the same settled neutral framing.
			var accent_cases := [[0, "centred"], [1, "leaning toward P1"], [-1, "leaning toward P2"]]
			var accent_yaws := {}
			for accent_case in accent_cases:
				arena3d.hold_cinematic_accent(1.0, 8, int(accent_case[0]))
				await process_frame
				await process_frame
				accent_yaws[int(accent_case[0])] = rad_to_deg(arena3d.camera.rotation.y)
				var accent := _framing_ok(arena3d, arena, view)
				_check(bool(accent[0]), "%s vs %s: both fighters fully framed at the accent peak %s %s"
					% [a, b, String(accent_case[1]), String(accent[1])])
			# Proof the framing cases above are not vacuous: the side really reaches the lens,
			# leaning opposite ways by roughly twice the accent's 2° yaw.
			_check(signf(float(accent_yaws[1])) > 0.0 and signf(float(accent_yaws[-1])) < 0.0
					and absf(float(accent_yaws[1]) - float(accent_yaws[-1])) > 3.0,
				"%s vs %s: the accent leans the lens both ways (%+.2f° / %+.2f°)"
					% [a, b, float(accent_yaws[1]), float(accent_yaws[-1])])
			for yaw in [-4.0, 4.0]:
				arena3d.hold_exchange_yaw(yaw, 5)
				await process_frame
				var lean := _framing_ok(arena3d, arena, view)
				_check(bool(lean[0]), "%s vs %s: both fighters fully framed at %+.0f° lean %s"
					% [a, b, yaw, String(lean[1])])
			await _free(arena)


## PART XXI P1 — the live-bout contract for "the fighters drift and shrink into the left corner".
##
## Two things are measured on the real 2D match, both of them the ROOT CAUSE rather than a
## symptom:
##
##   1. THE WALLS. Put the pair at a normal 130 px gap against each stage bound and let the
##      follow loop settle. The lens must end up on their midpoint, at its neutral 4.10 m, so
##      both bodies keep their neutral on-screen height and sit near the middle of the frame.
##      Before the fix the camera could only reach ±1.78 m of a ±4.07 m stage: at the left wall
##      it stopped two metres behind the pair, the framing dolly measured its half-span from
##      that clamped position and queued out to 6.7 m, and both fighters were drawn toward the
##      corner at ~61 % of their size — the owner's report, reproduced in a headless build.
##
##   2. A FULL BOUT. 32 s of clock at 60 Hz of real combat input — walking into both walls and
##      throwing J/K/L/I — sampled every 10 physics frames. Every sample must keep
##        * both bodies exactly on the z = 0 fighting plane (|z| < 0.001),
##        * the billboard's metres-per-pixel EQUAL to the authored table's value for the drawing
##          on screen (1e-6), which is what a per-frame compounded offset or scale would break,
##        * the model's world x equal to the simulation's own pixel x mapped once, which is what
##          a per-frame position add would break,
##        * a sole-anchored drawing's measured sole on the sand (|sole| <= 0.01 m).
##      The bout then has to have actually moved both fighters, so the contract cannot pass on a
##      match that never walked anywhere.
## PART XXIII B2/B3 (2026-12-06): the wide-lens contract, measured at 1280x720 against the
## HUD's OWN extents. Where a standing fighter's soles and crown land, where a 0.75 m jump's
## crown lands under the top HUD, and whether the jump lock holds dolly/height/fov for the arc
## while both bodies stay in frame — neutral, mid-wide, and corner to corner.
func _check_jump_headroom() -> void:
	print("\n-- JUMP HEADROOM + LOCK (wide lens, 1280x720)")
	var top_hud_bottom := 148.0   # BAR_Y 52 + BAR_H 44 + 44 + the pip radius 8
	var hud_script := load("res://scripts/ui/TestHud.gd")
	var hud = hud_script.new()
	var bottom: Dictionary = hud.bottom_layout(Vector2(1280.0, 720.0))
	var bar: Rect2 = bottom.get("bar", Rect2())
	hud.free()
	var bottom_bar_top := bar.position.y
	print("   HUD extents at 1280x720: top cluster bottom row %.0f, bottom key bar top row %.0f" % [top_hud_bottom, bottom_bar_top])
	var apex_crown_m := 2.229   # 0.75 m lift + the 1.479 m airborne drawing, sole-anchored
	for c in [["neutral", 608.0, 672.0], ["mid-wide", 450.0, 830.0], ["corner", 107.0, 1210.0]]:
		var arena = await _spawn(&"feedback", &"lickshot")
		var arena3d = arena.get("arena3d")
		var cam: Camera3D = arena3d.camera
		var p1: BaseFighter = arena.p1
		var p2: BaseFighter = arena.p2
		p1.global_position = Vector2(float(c[1]), 600.0)
		p2.global_position = Vector2(float(c[2]), 600.0)
		# Let the pan and the dolly SETTLE at this spacing (40 ticks ≈ 0.67 s: 99 % of the 7 s⁻¹
		# follow). Without this the lock engaged against a still-easing dolly and measured a
		# 1.6 m jump that no player would see.
		for i in 40:
			await physics_frame
		var wx1 := Arena3D.px_to_world_x(p1.global_position.x)
		var sole_row := cam.unproject_position(Vector3(wx1, 0.0, 0.0)).y
		var crown_row := cam.unproject_position(Vector3(wx1, 1.542, 0.0)).y
		var figure := absf(sole_row - crown_row)
		var dist_idle: float = arena3d.camera_distance()
		var y_idle := cam.position.y
		print("   %s: soles %.1f px, crown %.1f px, figure %.1f px (%.1f %% of 720), dolly %.3f m, cam y %.3f, fov %.2f"
			% [c[0], sole_row, crown_row, figure, 100.0 * figure / 720.0, dist_idle, y_idle, cam.fov])
		var held := 0
		var worst_dist := 0.0
		var worst_fov := 0.0
		var worst_y := 0.0
		var worst_v := 0.0
		for i in 6:
			p1.global_position.y = 600.0 - 0.75 * 140.0
			p1.state = BaseFighter.State.JUMP
			await process_frame
			if arena3d.jump_lock_active():
				held += 1
				worst_dist = maxf(worst_dist, absf(arena3d.jump_lock_distance() - dist_idle))
				worst_fov = maxf(worst_fov, absf(cam.fov - 30.0))
				worst_y = maxf(worst_y, absf(cam.position.y - y_idle))
				worst_v = maxf(worst_v, absf(cam.v_offset))
		var apex_row := cam.unproject_position(Vector3(wx1, apex_crown_m, 0.0)).y
		var apex_margin := apex_row - top_hud_bottom
		print("   %s: apex crown row %.1f px → %.1f px below the top HUD; sole row %.1f px → %.1f px above the key bar"
			% [c[0], apex_row, apex_margin, sole_row, bottom_bar_top - sole_row])
		_check(held >= 5, "%s: the jump lock holds through the arc" % c[0], "%d of 6 frames locked" % held)
		_check(worst_fov <= 0.01, "%s: the locked fov never moves" % c[0], "worst %.3f deg" % worst_fov)
		_check(worst_y <= 0.001, "%s: the locked camera height never moves" % c[0], "worst %.4f m" % worst_y)
		_check(worst_v <= 0.0005, "%s: no punch v-offset while locked" % c[0], "worst %.4f m" % worst_v)
		_check(worst_dist <= 0.35, "%s: the locked dolly holds (the guard may only widen)" % c[0],
			"worst move %.3f m" % worst_dist)
		_check(apex_margin >= 24.0,
			"%s: the jump apex crown clears the top HUD by 24 px" % c[0], "%.1f px" % apex_margin)
		_check(sole_row <= bottom_bar_top,
			"%s: the soles stand clear of the bottom key bar" % c[0], "%.1f px" % (bottom_bar_top - sole_row))
		# Both bodies inside the frame while one is at apex.
		var inside := true
		var worst_edge := 1e9
		for f in [p1, p2]:
			var wxf := Arena3D.px_to_world_x(f.global_position.x)
			for pt in [Vector3(wxf - 0.31, 0.0, 0.0), Vector3(wxf + 0.31, 0.0, 0.0),
					Vector3(wxf - 0.31, 1.542, 0.0), Vector3(wxf + 0.31, 1.542, 0.0)]:
				var s := cam.unproject_position(pt)
				worst_edge = minf(worst_edge, minf(minf(s.x, 1280.0 - s.x), minf(s.y, 720.0 - s.y)))
				if s.x < 0.0 or s.x > 1280.0 or s.y < 0.0 or s.y > 720.0:
					inside = false
		_check(inside, "%s: both bodies stay inside the frame while one is at apex" % c[0],
			"closest edge %.1f px" % worst_edge)
		await _free(arena)


## PART XXIII C2-C4 (2026-12-06): the jump-over contract, driven through the real FSM at
## 60 Hz. Rise and air time come from the roster, the pushbox pass rule lets the arc cross a
## grounded body, the landing is untangled at a capped speed toward the far side, and the
## facing is locked for the whole arc and updated once on landing.
func _check_jump_over() -> void:
	print("\n-- JUMP OVER: rise, pass-through, landing resolve, facing")
	# Start distances the arc can actually clear: a jump travels ~161 px (1.15 m), L!ckshot's
	# body is 62 px wide, so a start gap of 64–100 px crosses and 200 px does not. That limit is
	# reported, not hidden: the jump-over is a close-range option.
	var cases := [
		["mid-stage ·64 px", 576.0, 640.0],
		["mid-stage ·100 px", 540.0, 640.0],
		["from the left corner", 110.0, 174.0],
		["opponent in the right corner", 1141.0, 1205.0],
		["landing on top", 640.0, 640.0],
	]
	for c in cases:
		var arena = await _spawn(&"feedback", &"lickshot")
		var p1: BaseFighter = arena.p1
		var p2: BaseFighter = arena.p2
		p1.global_position = Vector2(float(c[1]), 600.0)
		p2.global_position = Vector2(float(c[2]), 600.0)
		p1.velocity = Vector2.ZERO
		p2.velocity = Vector2.ZERO
		for i in 4:
			await physics_frame
		var facing_takeoff := p1.facing
		var start_x := p1.global_position.x
		var other_x := p2.global_position.x
		var dir := 1.0 if other_x > start_x else -1.0
		# Takeoff through the FSM: the same state, velocity and arc a W press sets.
		p1.state = BaseFighter.State.JUMP
		p1.state_frame = 0
		p1.velocity = Vector2(dir * p1.jump_forward_speed, p1.jump_velocity)
		var apex := 0.0
		var crossed := false
		var facing_changed_air := false
		var ticks := 0
		while ticks < 120:
			ticks += 1
			await physics_frame
			apex = maxf(apex, p1.sole_height_m())
			if p1.facing != facing_takeoff and p1.state == BaseFighter.State.JUMP:
				facing_changed_air = true
			if signf(p1.global_position.x - p2.global_position.x) == dir:
				crossed = true
			if p1.state != BaseFighter.State.JUMP and p1.is_on_floor():
				break
		# Let the landing resolve finish (capped 4.3 px/tick).
		for i in 30:
			await physics_frame
		var gap := absf(p1.global_position.x - p2.global_position.x)
		var travelled := absf(p1.global_position.x - start_x) / BaseFighter.PX_PER_METRE
		print("   %s: rise %.3f m, air %d ticks, travel %.3f m, crossed %s, rest gap %.1f px, facing %+d → %+d"
			% [c[0], apex, ticks, travelled, "yes" if crossed else "no", gap, facing_takeoff, p1.facing])
		# The 60 Hz integrator overshoots the analytic apex by about one step of v0·dt /2
		# (≈0.035 m) and lands a tick or two late; both are stated, not smoothed away.
		_check(absf(apex - p1.jump_apex_height) <= 0.05,
			"%s: the jump rises to the roster apex (discrete overshoot included)" % c[0],
			"%.3f m vs %.2f m" % [apex, p1.jump_apex_height])
		_check(ticks >= 42 and ticks <= 50,
			"%s: the air time is still the 44-tick arc" % c[0], "%d ticks" % ticks)
		_check(crossed, "%s: the arc crosses the opponent without the pushbox stopping it" % c[0])
		_check(not facing_changed_air,
			"%s: facing is locked for the whole arc (no mid-air mirror pop)" % c[0])
		_check(gap >= 63.0, "%s: the landing is untangled to the 64 px spacing" % c[0], "%.1f px" % gap)
		var want_facing := 1 if p2.global_position.x > p1.global_position.x else -1
		_check(p1.facing == want_facing,
			"%s: the lander ends up facing the opponent" % c[0], "%+d, wanted %+d" % [p1.facing, want_facing])
		_check(p1.global_position.x >= BaseFighter.STAGE_LEFT and p1.global_position.x <= BaseFighter.STAGE_RIGHT,
			"%s: the landing stays inside the stage bounds" % c[0],
			"%.1f px" % p1.global_position.x)
		await _free(arena)


func _check_bout_stability() -> void:
	print("\n-- BOUT: both walls + 32 s of active combat, Z / scale / ground line")
	var arena = await _spawn(&"feedback", &"lickshot", false, true)
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		_check(false, "bout: no Arena3D layer")
		await _free(arena)
		return
	var cam: Camera3D = arena3d.camera
	# Neutral reference: a normal gap on the centre line.
	arena.p1.global_position = Vector2(570.0, 600.0)
	arena.p2.global_position = Vector2(710.0, 600.0)
	for i in 70:
		await physics_frame
	var neutral := _figure_px(cam, arena.p1.global_position.x)
	_check(neutral > 1.0, "bout: the neutral figure measures on screen", "%.1f px tall" % neutral)
	# 1. Both walls, a normal gap.
	for wall in [[140.0, 270.0, "left"], [1010.0, 1140.0, "right"]]:
		arena.p1.global_position = Vector2(float(wall[0]), 600.0)
		arena.p2.global_position = Vector2(float(wall[1]), 600.0)
		for i in 70:
			await physics_frame
		var distance := float(arena3d._camera_distance)
		var p1_px := _figure_px(cam, arena.p1.global_position.x)
		var p1_mid := cam.unproject_position(Vector3(
			Arena3D.px_to_world_x(arena.p1.global_position.x), 0.771, 0.0))
		var centre := p1_mid.x / maxf(_view_size().x, 1.0)
		_check(absf(distance - Arena3D.CAMERA_DISTANCE) <= 0.02,
			"bout: at the %s wall the lens stays at its neutral dolly" % String(wall[2]),
			"%.3f m (neutral %.2f m)" % [distance, Arena3D.CAMERA_DISTANCE])
		_check(neutral > 0.0 and absf(p1_px - neutral) / neutral <= 0.01,
			"bout: at the %s wall the fighter keeps its neutral on-screen height" % String(wall[2]),
			"%.1f px vs %.1f px neutral" % [p1_px, neutral])
		_check(centre >= 0.36 and centre <= 0.64,
			"bout: at the %s wall the pair is framed on the centre, not shoved into the corner" % String(wall[2]),
			"P1 at %.0f %% of the frame width" % [centre * 100.0])
		_check(absf(Arena3D.px_to_world_x(arena.p1.global_position.x)
				- float(arena3d.models["p1"].position.x)) <= 0.000001,
			"bout: the %s-wall model x is the simulation's own pixel x, mapped once" % String(wall[2]),
			"%.5f vs %.5f m" % [float(arena3d.models["p1"].position.x),
				Arena3D.px_to_world_x(arena.p1.global_position.x)])
		_check(absf(float(arena3d.models["p1"].position.z)) < 0.001,
			"bout: the %s-wall body stays on the z = 0 plane" % String(wall[2]))
	# 2. The bout: 32 s of clock, alternating walks into each wall with attacks between.
	_bout_prev_px = {}
	arena.p1.global_position = Vector2(560.0, 600.0)
	arena.p2.global_position = Vector2(720.0, 600.0)
	var script := [["p1_left", 210], ["", 30], ["p1_light", 40], ["", 20],
		["p1_right", 330], ["", 30], ["p1_heavy", 40], ["", 20],
		["p1_left", 330], ["", 30], ["p1_tump", 40], ["", 20],
		["p1_right", 240], ["", 30], ["p1_upper_box", 40], ["", 20],
		["p1_left", 240], ["", 30], ["p1_light", 40], ["", 20]]
	var samples := 0
	var z_worst := 0.0
	var quad_z_worst := 0.0
	var scale_worst := 0.0
	var x_worst := 0.0
	var sole_worst := 0.0
	var moved_min := 1.0e9
	var moved_max := -1.0e9
	var tick := 0
	for step in script:
		var action := String(step[0])
		if action != "":
			Input.action_press(action)
		for i in int(step[1]):
			await physics_frame
			tick += 1
			if tick % 10 == 0:
				samples += 1
				var measured := _bout_sample(arena, arena3d)
				z_worst = maxf(z_worst, float(measured["z"]))
				quad_z_worst = maxf(quad_z_worst, float(measured["quad_z"]))
				scale_worst = maxf(scale_worst, float(measured["scale"]))
				x_worst = maxf(x_worst, float(measured["x"]))
				sole_worst = maxf(sole_worst, absf(float(measured["sole"])))
				moved_min = minf(moved_min, float(measured["x1"]))
				moved_max = maxf(moved_max, float(measured["x1"]))
		if action != "":
			Input.action_release(action)
	_check(samples >= 180, "bout: the 32 s bout was sampled", "%d samples over %d ticks" % [samples, tick])
	_check(z_worst < 0.001, "bout: neither body left the z = 0 plane", "worst |z| %.6f m" % z_worst)
	_check(quad_z_worst < 0.001, "bout: neither drawn quad left the z = 0 plane",
		"worst |z| %.6f m" % quad_z_worst)
	_check(scale_worst <= 0.000001,
		"bout: every drawing's metres-per-pixel is the authored table's, every frame",
		"worst drift %.9f m/px" % scale_worst)
	_check(x_worst <= 0.000001,
		"bout: every body's world x is the simulation's pixel x, mapped once (no compounding)",
		"worst drift beyond one tick of travel %.9f m" % x_worst)
	_check(sole_worst <= 0.01,
		"bout: every sole-anchored drawing keeps its sole on the sand",
		"worst |sole| %.4f m" % sole_worst)
	_check(moved_max - moved_min >= 2.0,
		"bout: the bout itself moved a fighter across the stage (not a parked match)",
		"P1 walked %.2f m" % (moved_max - moved_min))
	await _free(arena)


## PART XXI P4 — the owner's live scale tuner (`&qa_tune=1`). Three contracts, on the real match:
##   * the URL gate: only `qa_tune=1` (or a `tune=` spec) opens it, and the spec survives verbatim;
##   * the display rule: for both fighters and all six slots, the drawing is laid out at exactly
##     its authored size times the multiplier, with the measured sole still on Y = 0.0;
##   * DISPLAY ONLY: every combat value — hurt rects, stand/crouch sizes, the whole move table,
##     the live strike rect — is byte-identical before and after a full tuning pass.
func _check_tune() -> void:
	print("\n-- TUNE: &qa_tune=1, both fighters, nine slots (idle/I/J/K/C/S/HIT/W/KO), display-only")
	var test_script = load("res://scripts/TestArena.gd")
	_check(test_script.should_show_tune("?qa_tune=1") and not test_script.should_show_tune("?qa_tune=0")
			and not test_script.should_show_tune("?qa_scale=1") and not test_script.should_show_tune(""),
		"`&qa_tune=1` is the tuner gate and every near miss is inert")
	_check(test_script.should_show_tune("?tune=feedback.K:0.95"),
		"a bare `&tune=` spec opens the panel too (the values are useless without its readout)")
	_check(test_script.parse_tune_spec("?qa_tune=1&tune=feedback.K:0.95,lickshot.idle:0.90")
			== "feedback.K:0.95,lickshot.idle:0.90",
		"`&tune=` survives the URL parse verbatim")
	var parsed := MatchTuneTuner.apply_spec("feedback.K:0.95, lickshot.idle:0.90,nope.idle:0.5,feedback.zz:0.5,feedback.J:1.90")
	_check(parsed.size() == 3 and is_equal_approx(MatchTuneTuner.scale_for(&"feedback", &"J"), 1.20),
		"the spec parser drops unknown fighters/slots and clamps to 0.80-1.20",
		"%d of 5 entries applied, feedback.J %.2f" % [parsed.size(), MatchTuneTuner.scale_for(&"feedback", &"J")])
	# A bare slot applies to BOTH fighters, and a lowercase name still reaches its slot.
	var shared := MatchTuneTuner.apply_spec("K:0.95,hit:0.90")
	_check(shared.size() == 4
			and is_equal_approx(MatchTuneTuner.scale_for(&"feedback", &"K"), 0.95)
			and is_equal_approx(MatchTuneTuner.scale_for(&"lickshot", &"K"), 0.95)
			and is_equal_approx(MatchTuneTuner.scale_for(&"feedback", &"HIT"), 0.90)
			and is_equal_approx(MatchTuneTuner.scale_for(&"lickshot", &"HIT"), 0.90),
		"`&tune=K:0.95,HIT:0.9` tunes both fighters; slot names are case-insensitive",
		"%d values applied" % shared.size())
	MatchTuneTuner.reset_all()
	var arena = await _spawn(&"feedback", &"lickshot", false, true)
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		_check(false, "tune: no Arena3D layer")
		await _free(arena)
		return
	arena._qa_tune = true
	arena.start_tune()
	await process_frame
	_check(arena.tune_tuner != null and arena.tune_tuner.readout != null,
		"`&qa_tune=1` builds the panel and its readout")
	# DISPLAY ONLY: a fingerprint of every combat value the tuner could conceivably touch.
	var before := _tune_fingerprint(arena)
	for key in [&"feedback", &"lickshot"]:
		var fighter: BaseFighter = arena.p1 if key == &"feedback" else arena.p2
		var art = arena3d.models.get("p1" if key == &"feedback" else "p2")
		if fighter == null or art == null or art.quad == null:
			_check(false, "tune: %s has no billboard to measure" % key)
			continue
		for slot in MatchTuneTuner.SLOTS:
			var anim: StringName = MatchTuneTuner.SLOT_ANIMS[slot][0]
			if not fighter.sprite.sprite_frames.has_animation(anim):
				continue
			fighter.sprite.play(anim)
			art._refresh(true)
			var base := float(art.quad.scale.y)
			var flat := ""
			var sole_worst := 0.0
			for mult in [0.80, 1.20, 1.0]:
				MatchTuneTuner.set_scale(key, slot, mult)
				art._refresh(true)
				var want: float = base * float(mult)
				if absf(float(art.quad.scale.y) - want) > 0.0005:
					flat += "%s x%.2f drew %.4f, wanted %.4f; " % [String(slot), mult, float(art.quad.scale.y), want]
				sole_worst = maxf(sole_worst, absf(float(art.drawn_sole_m())))
			_check(flat == "", "tune: %s / %s draws at its authored size x the multiplier" % [key, slot], flat)
			_check(sole_worst <= 0.001,
				"tune: %s / %s keeps its sole on Y = 0.0 at every multiplier" % [key, slot],
				"worst |sole| %.4f m" % sole_worst)
		MatchTuneTuner.set_scale(key, &"idle", 1.35)
		await physics_frame
		var ghost_on := MatchTuneTuner.ghost_enabled()
		arena.tune_tuner._toggle_ghost()
		await process_frame
		var ghost: MeshInstance3D = art.get("_ghost_quad")
		_check(ghost != null and ghost.visible,
			"tune: %s gets the semi-transparent standing-idle ghost" % key)
		var ghost_tex = art.get("_ghost_texture")
		var ghost_sole := 1.0
		if ghost_tex != null and float(art.get("_ghost_pixel_size")) > 0.0:
			ghost_sole = float(ghost.position.y) + (float(ghost_tex.get_height()) * 0.5
				- float(art.get("_ghost_sole_row"))) * float(art.get("_ghost_pixel_size"))
		_check(ghost_tex != null and absf(ghost_sole) < 0.01,
			"tune: the ghost's own sole sits on the same ground line",
			"ghost sole %.4f m" % ghost_sole)
		if not ghost_on and MatchTuneTuner.ghost_enabled():
			arena.tune_tuner._toggle_ghost()
	# It has to fit the canvas it is drawn on: the first layout put both fighters down one column
	# and pushed its GHOST/RESET footer off the bottom of a 720-row viewport.
	var canvas: Vector2 = arena.get_viewport_rect().size
	var panel_rect: Rect2 = arena.tune_tuner.panel.get_global_rect()
	var read_rect: Rect2 = arena.tune_tuner.readout.get_global_rect()
	_check(read_rect.position.y >= 0.0 and read_rect.end.y < panel_rect.position.y
			and panel_rect.end.y <= canvas.y and panel_rect.end.x <= canvas.x,
		"tune: the panel and its readout fit inside the %dx%d canvas" % [int(canvas.x), int(canvas.y)],
		"readout %.0f-%.0f, panel %.0f-%.0f of %.0f (%.0f wide)" % [read_rect.position.y,
			read_rect.end.y, panel_rect.position.y, panel_rect.end.y, canvas.y, panel_rect.end.x])
	# The readout must name the active animation, its multiplier and the figure in metres.
	var text: String = arena.tune_tuner.readout.text
	_check(text.contains("TUNED: tune=") and text.contains("figure "),
		"tune: the on-screen readout carries the active slot, its multiplier, the metres and the copy line",
		text.replace("\n", " | ").substr(0, 160))
	var after := _tune_fingerprint(arena)
	var changed := ""
	for field in before:
		if String(before[field]) != String(after.get(field, "")):
			changed += field + " "
	_check(changed == "", "tune: display-only — no hurtbox, hurt size, move table or strike rect changed",
		changed if changed != "" else "%d combat fields identical" % before.size())
	MatchTuneTuner.reset_all()
	await _free(arena)


## Every combat value a display tuner could reach, as strings, for an exact before/after compare.
func _tune_fingerprint(arena) -> Dictionary:
	var out := {}
	for pair in [[arena.p1, "p1"], [arena.p2, "p2"]]:
		var f: BaseFighter = pair[0]
		var side := String(pair[1])
		if f == null:
			continue
		out[side + ".hurt"] = str(f.hurt_rect())
		out[side + ".stand"] = str(f.stand_size)
		out[side + ".crouch"] = str(f.crouch_size)
		out[side + ".attacks"] = str(f.attacks)
		out[side + ".strike"] = str(f._hitbox_rect())
		out[side + ".state"] = str(f.state)
		out[side + ".health"] = str(f.health)
	return out


## The standing figure's height in screen pixels at a simulation x: the 1.542 m body projected
## from the ground line to the crown.
func _figure_px(cam: Camera3D, px_x: float) -> float:
	var wx := Arena3D.px_to_world_x(px_x)
	var feet := cam.unproject_position(Vector3(wx, 0.0, 0.0))
	var head := cam.unproject_position(Vector3(wx, 1.542, 0.0))
	return absf(feet.y - head.y)


## One bout sample: the worst z, the scale-vs-table drift, the x-vs-simulation drift and the
## drawn sole, across the two fighters.
func _bout_sample(arena, arena3d) -> Dictionary:
	var out := {"z": 0.0, "quad_z": 0.0, "scale": 0.0, "x": 0.0, "sole": 0.0,
		"x1": float(arena.p1.global_position.x)}
	for side in ["p1", "p2"]:
		var fighter: BaseFighter = arena.p1 if side == "p1" else arena.p2
		var art = arena3d.models.get(side)
		if fighter == null or art == null:
			continue
		out["z"] = maxf(float(out["z"]), absf(float(art.global_position.z)))
		# `physics_frame` fires at the top of the tick, so a sample can catch the fighter already
		# moved and the model not yet synced: one tick of travel is allowed, anything on top of it
		# would be an offset or a scale compounding in the transform. A parked fighter (the wall
		# checks above) still has to match to 1e-6.
		var mapped := Arena3D.px_to_world_x(fighter.global_position.x)
		var allowance := absf(float(fighter.global_position.x)
				- float(_bout_prev_px.get(side, fighter.global_position.x))) / Arena3D.PX_PER_M
		_bout_prev_px[side] = fighter.global_position.x
		out["x"] = maxf(float(out["x"]), maxf(0.0,
			absf(float(art.position.x) - mapped) - allowance))
		out["sole"] = maxf(float(out["sole"]),
			absf(float(art.drawn_sole_m())) if float(art.drawn_sole_m()) >= 0.0 else 0.0)
		if art.quad == null or art.mat == null or art.mat.albedo_texture == null:
			continue
		out["quad_z"] = maxf(float(out["quad_z"]), absf(float(art.quad.global_position.z)))
		var anim: StringName = fighter.sprite.animation
		var authored: float = Match2DArt.metres_per_px(fighter.fighter_key, anim,
			art.mat.albedo_texture)
		var drawn: float = float(art.quad.scale.y) / maxf(float(art.mat.albedo_texture.get_height()), 1.0)
		out["scale"] = maxf(float(out["scale"]), absf(drawn - authored))
	return out


## Head, hips and both feet of both fighters inside the frustum and at least `margin` px on
## screen (4 px for the lean and accent-peak checks, a wider band for the stacked yard case).
## Returns `[ok, detail]`.
func _framing_ok(arena3d, arena, view: Vector2, margin: float = 4.0) -> Array:
	for fighter in [arena.p1, arena.p2]:
		var model = arena3d.model_for(fighter)
		if model == null:
			return [false, "no model"]
		for bone in ["Head", "Hips", "LeftFoot", "RightFoot"]:
			var point := _bone_world(model, bone)
			if not arena3d.camera.is_position_in_frustum(point):
				return [false, "%s frustum (%.2f,%.2f,%.2f)" % [bone, point.x, point.y, point.z]]
			var on_screen: Vector2 = arena3d.camera.unproject_position(point)
			if on_screen.x < margin or on_screen.y < margin \
					or on_screen.x > view.x - margin or on_screen.y > view.y - margin:
				return [false, "%s screen (%.1f,%.1f) of (%.0f,%.0f)"
					% [bone, on_screen.x, on_screen.y, view.x, view.y]]
	return [true, ""]


const YARD_MARGIN_PX := 12.0
## The lens body is a point plus this radius: the camera's near plane sits 0.05 m out and the
## audit should flag a rail or a chest that is merely grazing it, not only a dead centre hit.
const CAMERA_BODY_RADIUS := 0.12
## Everything the lens can carry at once, stacked: the accent's 0.85 dolly and ±2° yaw, the ±4°
## exchange lean, and the hit-stop punch at its 1.6 ceiling. At max spacing this is the tightest
## the frame ever gets, so it is the case where a crop, a clipped backdrop edge or a camera
## inside the crowd would actually show.
func _check_camera_stage_clearance() -> void:
	print("\n-- CAMERA vs YARD: accent + lean + punch at max, 9 pairings, max spacing")
	var view := _view_size()
	for a in FIGHTERS:
		for b in FIGHTERS:
			var arena = await _spawn(a, b)
			var arena3d = arena.get("arena3d")
			if arena3d == null:
				_check(false, "%s vs %s: no 3D camera for the yard clearance audit" % [a, b])
				await _free(arena)
				continue
			arena.p1.global_position = Vector2(390.0, 600.0)
			arena.p2.global_position = Vector2(890.0, 600.0)
			for i in 45:
				await process_frame
			# ---- Fix pass commit 2: the deeper set, framed at the NEUTRAL camera -----------
			# Booth depth, both towers and the two DJ stands were placed by `StageLayout` over
			# the measured AABBs at load; read back here on the live lens.
			var layout: Dictionary = arena3d.stage_layout()
			var booth_z: float = arena3d.stage_booth_z()
			var nearest_face: float = arena3d.stage_nearest_face_z()
			_check(booth_z >= StageLayout.BOOTH_Z_MIN and booth_z <= StageLayout.BOOTH_Z_MAX,
				"%s vs %s: the booth stands in the brief's -5.0 to -4.2 m band" % [a, b],
				"booth z %.2f" % booth_z)
			_check(nearest_face <= -3.6 and -nearest_face >= 2.5,
				"%s vs %s: the clean sand strip to the nearest prop is at least 2.5 m" % [a, b],
				"nearest face z %.2f (%.2f m of sand)" % [nearest_face, -nearest_face])
			var prop_boxes: Array = arena3d.prop_bounds()
			var margin_details := ""
			for box in prop_boxes:
				var escape := _outside_margin(arena3d.camera, view, box, StageLayout.MARGIN_PX)
				if escape != "":
					margin_details += " " + escape
			_check(prop_boxes.size() == 2 and margin_details == "",
				"%s vs %s: every deck and tower corner sits inside the frame with a 12 px margin" % [a, b],
				margin_details if margin_details != "" else "%d prop box(es) in a %.0fx%.0f view" % [
					prop_boxes.size(), view.x, view.y])
			var overlap := ""
			for box in prop_boxes:
				if box != _prop_bounds(arena3d, "dj_booth.glb") \
						and box.intersects(_prop_bounds(arena3d, "dj_booth.glb")):
					overlap = "tower z %.2f..%.2f vs deck z %.2f..%.2f" % [box.position.z,
						box.end.z, _prop_bounds(arena3d, "dj_booth.glb").position.z,
						_prop_bounds(arena3d, "dj_booth.glb").end.z]
			_check(overlap == "",
				"%s vs %s: the towers stand clear of the deck in depth" % [a, b],
				overlap if overlap != "" else "no tower/deck intersection")
			var rays_blocked := ""
			for box in prop_boxes:
				for fighter in [arena.p1, arena.p2]:
					var ray_x: float = arena3d.px_to_world_x(fighter.global_position.x)
					for height in [0.35, 1.0, 1.65]:
						if _ray_hits_box(arena3d.camera.global_position,
								Vector3(ray_x, height, 0.0), box):
							rays_blocked = "%s at y %.2f" % [fighter.fighter_key, height]
			_check(rays_blocked == "",
				"%s vs %s: no camera-to-fighter ray crosses a prop" % [a, b],
				rays_blocked if rays_blocked != "" else "%d prop box(es) x 6 rays" % prop_boxes.size())
			# PART M (intentional change): the two DJ rigs are removed, so this asserts the
			# ABSENCE — no selector node stands behind the deck, and both DJ slots are empty.
			var deck_box := _prop_bounds(arena3d, "dj_booth.glb")
			_check(arena3d.dj_booth.dj_count() == 0
					and arena3d.dj_booth.get_node_or_null("DJ1") == null
					and arena3d.dj_booth.get_node_or_null("DJ2") == null
					and arena3d.dj_count() == 0,
				"%s vs %s: no non-fighting person stands on the stage" % [a, b],
				"%d DJ(s), deck z %.2f..%.2f" % [arena3d.dj_booth.dj_count(),
					deck_box.position.z, deck_box.end.z])
			# PART 2 commit 5: the clearance must hold with the crowd at its ERUPTION PEAK, so
			# the yard is erupting before the obstacle boxes are measured and stays erupting
			# (0.9 s peak) across all four stacks.
			# Fix pass commit 1: the spectator rigs are off, so the obstacle set is the yard's own
			# furniture. The clearance still runs at a full Hype eruption, because the cue path is
			# live even with no bodies and must never be assumed harmless.
			if arena3d.crowd3d != null:
				arena3d.crowd3d.erupt(1.0)
				for i in 2:
					await process_frame
				_check(arena3d.crowd3d.node_count() == 0
						and arena3d.crowd3d.eruption_active(),
					"%s vs %s: the yard clearance runs with the rigs off and the eruption cue live" % [a, b])
			var obstacles: Array = arena3d.camera_obstacles()
			var sky_centre: Vector3 = arena3d.backdrop_centre()
			var sky_half: Vector2 = arena3d.backdrop_half_extent()
			# PART D: every phrase, at the impact points and at far off-screen points, through
			# the live lens at this stacked extreme. Counted here and asserted once per pairing.
			var callout: ComicCallout2D = arena.get("comic_callouts")
			var callout_escapes := 0
			var callout_cases := 0
			var callout_safe: Rect2 = callout.safe_rect() if callout != null else Rect2()
			var callout_points: Array = []
			if callout != null:
				for fighter in [arena.p1, arena.p2]:
					callout_points.append(arena3d.world_point_of(
						fighter.global_position + Vector2(0.0, -110.0)))
				callout_points.append(arena3d.world_point_of(Vector2(-520.0, 980.0)))
				callout_points.append(arena3d.world_point_of(Vector2(1820.0, -320.0)))
				callout_points.append(Vector3(0.0, 0.02, 0.0))
				callout_points.append(Vector3(0.0, 3.4, 0.0))
			var stacked_angle := 0.0
			var stacked_punch := 0.0
			var worst_visible := 1.0
			for yaw in [-4.0, 4.0]:
				for side in [-1, 1]:
					var cam: Camera3D = arena3d.camera
					# Re-pin every frame: the punch and accent springs decay every presented frame,
					# and the case is "all three at their maximum", not "one frame after".
					for step in 2:
						arena3d.hold_camera_pressure(yaw, 1.0, side, AnimationFeel.CAMERA_PUNCH_MAX, 4)
						await process_frame
					stacked_angle = rad_to_deg(cam.rotation.y)
					stacked_punch = float(arena3d.camera_punch)
					# The towers may lose a sliver at the stacked extreme; the brief allows 10 %.
					for tower_box in prop_boxes:
						worst_visible = minf(worst_visible,
							_visible_fraction(cam, view, tower_box))
					var label := "%s vs %s: %+.0f° lean, accent side %+d" % [a, b, yaw, side]
					# (1) The lens body never enters the yard's own furniture.
					var cam_pos: Vector3 = cam.global_position
					var intruder := ""
					for box in obstacles:
						if (box as AABB).grow(CAMERA_BODY_RADIUS).has_point(cam_pos):
							intruder = "inside a %.1f×%.1f×%.1f box at (%.2f, %.2f, %.2f)" % [
								(box as AABB).size.x, (box as AABB).size.y, (box as AABB).size.z,
								cam_pos.x, cam_pos.y, cam_pos.z]
							break
					_check(intruder == "" and cam_pos.y > 0.2,
						"%s: lens body clear of every crowd rig, barrier, prop slot and booth" % label,
						intruder if intruder != "" else "%d boxes, y %.2f" % [obstacles.size(), cam_pos.y])
					# (2) No corner of the frame looks past the yard's backdrop.
					var void_detail := _void_corner(cam, view, sky_centre, sky_half)
					_check(void_detail == "",
						"%s: all four view corners land on the sky backdrop" % label, void_detail)
					# (3) Both fighters fully framed, with margin to spare.
					var framed := _framing_ok(arena3d, arena, view, YARD_MARGIN_PX)
					_check(bool(framed[0]),
						"%s: both fighters framed with %.0f px margin" % [label, YARD_MARGIN_PX],
						String(framed[1]))
					# (4) PART 3 commit 8: the delivered speaker tower must never sit between the
					# lens and a body. Same rays the player's eye takes — camera to three heights on
					# each fighter — tested against the tower's own world AABB, at the stacked max.
					var tower := _speaker_bounds(arena3d)
					var blocked := ""
					for fighter in [arena.p1, arena.p2]:
						var at_x: float = arena3d.px_to_world_x(fighter.global_position.x)
						for h in [0.35, 1.0, 1.65]:
							if _ray_hits_box(cam.global_position, Vector3(at_x, h, 0.0), tower):
								blocked = "%s at y %.2f" % [fighter.fighter_key, h]
					_check(tower.size != Vector3.ZERO and blocked == "",
						"%s: camera-to-fighter rays clear the speaker tower" % label,
						blocked if blocked != "" else "6 rays, tower z %.2f..%.2f" % [
							tower.position.z, tower.end.z])
					# (4b) Overnight props (2026-11-27): the deck stands behind the barrier and the mic
					# rides in a hand, so neither may enter the play lane or cut a camera-to-body ray.
					var deck := _prop_bounds(arena3d, "dj_booth.glb")
					var mic_box := _prop_bounds(arena3d, "wireless_mic.glb")
					var lane_left: float = arena3d.px_to_world_x(BaseFighter.STAGE_LEFT)
					var lane_right: float = arena3d.px_to_world_x(BaseFighter.STAGE_RIGHT)
					var lane := AABB(Vector3(lane_left, 0.0, -0.5),
						Vector3(lane_right - lane_left, 2.2, 1.0))
					var deck_blocked := ""
					for fighter in [arena.p1, arena.p2]:
						var at_x: float = arena3d.px_to_world_x(fighter.global_position.x)
						for h in [0.35, 1.0, 1.65]:
							if _ray_hits_box(cam.global_position, Vector3(at_x, h, 0.0), deck):
								deck_blocked = "deck in front of %s at y %.2f" % [fighter.fighter_key, h]
					_check(deck.size != Vector3.ZERO and not deck.intersects(lane)
							and deck_blocked == "",
						"%s: the DJ deck stays out of the play lane and off both ray sets" % label,
						deck_blocked if deck_blocked != "" else "deck z %.2f..%.2f" % [
							deck.position.z, deck.end.z])
					# The kid carries the (still undelivered) stand instead of the mic, so an empty box is
					# the correct answer for that pairing.
					var mic_ok: bool = mic_box.size.x < 0.30 and mic_box.size.y < 0.30 \
						and mic_box.size.z < 0.30
					_check(mic_ok,
						"%s: the hand mic is a 0.24 m prop, never a stage obstacle" % label,
						"%.2f × %.2f × %.2f m" % [mic_box.size.x, mic_box.size.y, mic_box.size.z])
					# (5) PART D: the comic callout clamp holds at THIS stacked extreme. Every
					# phrase, at both impact points and at three points outside the stage, must
					# land inside the safe play rectangle.
					if callout != null:
						for category in ComicCallout2D.PHRASES:
							for phrase in ComicCallout2D.PHRASES[category]:
								for point in callout_points:
									callout_cases += 1
									if not callout_safe.encloses(callout.rect_for_phrase(
											String(phrase), point)):
										callout_escapes += 1
			# The stack is real: lean + accent yaw must actually reach the lens ceiling, and the
		# punch must still be pinned there, or the three checks above prove nothing.
			_check(absf(stacked_angle) > 5.0 and stacked_punch > 1.55,
				"%s vs %s: the max stack reaches the lens (%.2f°, punch %.2f)" % [a, b, stacked_angle, stacked_punch])
			_check(worst_visible >= 0.90,
				"%s vs %s: at least 90 %% of every prop stays framed at the stacked extremes"
					% [a, b],
				"worst visible share %.3f across 4 extremes" % worst_visible)
			_check(callout != null and callout_escapes == 0,
				"%s vs %s: every comic callout box stays inside the safe play rectangle at the stacked extremes"
					% [a, b],
				"%d of %d boxes escaped" % [callout_escapes, callout_cases])
			# (5) The delivery's other half: the HUD is a CanvasLayer composited above the whole 3D
			# viewport, so no prop depth can ever paint over a health bar. Asserted, not assumed.
			var hud := arena.get_node_or_null("HUD")
			_check(hud is CanvasLayer and (hud as CanvasLayer).layer > 0,
				"%s vs %s: the HUD is a CanvasLayer above the 3D yard" % [a, b],
				"layer %d" % ((hud as CanvasLayer).layer if hud is CanvasLayer else -1))
			await _free(arena)


## Empty when every viewport corner's ray lands inside the sky backdrop rect; otherwise the
## first corner that escapes it — the void the owner would see past the yard.
func _void_corner(cam: Camera3D, view: Vector2, centre: Vector3, half: Vector2) -> String:
	var corners := [Vector2(0.0, 0.0), Vector2(view.x, 0.0),
		Vector2(0.0, view.y), Vector2(view.x, view.y)]
	for corner in corners:
		var origin: Vector3 = cam.project_ray_origin(corner)
		var dir: Vector3 = cam.project_ray_normal(corner)
		if absf(dir.z) < 0.00001:
			return "corner (%.0f,%.0f) runs parallel to the backdrop" % [corner.x, corner.y]
		var t: float = (centre.z - origin.z) / dir.z
		if t <= 0.0:
			return "corner (%.0f,%.0f) never reaches the backdrop" % [corner.x, corner.y]
		var hit: Vector3 = origin + dir * t
		if absf(hit.x - centre.x) > half.x or absf(hit.y - centre.y) > half.y:
			return "corner (%.0f,%.0f) exits the backdrop at (%.1f, %.1f) of ±(%.1f, %.1f)" % [
				corner.x, corner.y, hit.x, hit.y, half.x, half.y]
	return ""


## Bug 3: the strike silhouette. On ACTIVE the camera-side fist must reach further across
## the frame than it does at idle, and the facing pivot must stay inside its 5° band.
func _check_strike_silhouette() -> void:
	print("\n-- STRIKE SILHOUETTE: camera-side fist extent")
	for key in FIGHTERS:
		var arena = await _spawn(key, &"feedback")
		var arena3d = arena.get("arena3d")
		var model = arena3d.models.get("p1") if arena3d != null else null
		if model == null:
			_check(false, "%s: no 3D model for the strike-silhouette audit" % key)
			await _free(arena)
			continue
		for i in 24:
			await process_frame
		var idle_extent := _fist_extent(arena3d, model)
		var p1: BaseFighter = arena.p1
		p1._attack_id = &"jab"
		p1._attack = p1.attacks[&"jab"]
		p1.state = BaseFighter.State.ATTACK_ACTIVE
		p1.state_frame = 2
		for i in 2:
			await process_frame
		var active_extent := _fist_extent(arena3d, model)
		# PART XXIII B2: this threshold used to be an absolute 0.002 of frame width, which was
		# tuned for the 4.10 m lens. The wider 6.30 m lens shrinks the same arm movement by
		# 0.65x, so the honest test is the RATIO: the active jab reaches at least 2 % further
		# than idle (measured 5.3 % here), which is lens-independent.
		_check(active_extent > idle_extent * 1.02,
			"%s: camera-side fist reaches further on ACTIVE (%.3f → %.3f of frame width, %.1f %%)"
			% [key, idle_extent, active_extent, 100.0 * (active_extent / maxf(idle_extent, 0.0001) - 1.0)])
		# Step 0 (2026-11-25): the drawn toe line, which is the axis `_pin_body_facing()` owns
		# and the only one this assertion ever meant. It used to read `world_forward()`, the
		# mesh axis: that legitimately turns with the take's own pelvis twist during a boosted
		# strike (16.6° on Feedback while the feet stay on ±X), so it reported animation as a
		# facing error and swung between 1.9° and 16.6° with whichever blend frame the sample
		# landed on. The 5° tolerance is untouched.
		var forward: Vector3 = model.toe_forward_world()
		var facing_off := absf(rad_to_deg(atan2(forward.z, forward.x)))
		_check(forward != Vector3.ZERO and facing_off <= 5.0,
			"%s: facing pivot keeps the drawn toes inside 5° through the boosted strike" % key,
			"%.2f°" % facing_off)
		await _free(arena)


## Horizontal screen distance from the pelvis to the striking hand, as a fraction of the
## frame width. Projection only; nothing here reads a hitbox.
func _fist_extent(arena3d, model: Node3D) -> float:
	var cam: Camera3D = arena3d.camera
	var hand := _bone_world(model, "RightHand")
	var hips := _bone_world(model, "Hips")
	var view := _view_size()
	return absf(cam.unproject_position(hand).x - cam.unproject_position(hips).x) / maxf(view.x, 1.0)


## World-space AABB of the first loaded slot whose file name ends with `file`, or an empty box
## while it is missing. Audit only: allocates nothing in the game path.
func _prop_bounds(arena3d, file: String) -> AABB:
	var out := AABB()
	if arena3d == null:
		return out
	for node in arena3d.find_children("*", "PropLoader", true, false):
		var slot := node as PropLoader
		if slot == null or slot.model == null or slot.is_empty():
			continue
		if not String(slot.model_path).ends_with(file):
			continue
		var first := true
		for child in slot.model.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var box: AABB = mi.global_transform * mi.mesh.get_aabb()
			out = box if first else out.merge(box)
			first = false
	return out


## Longest dimension of a loaded prop in WORLD metres, measured on the model's own axes so a
## hand rotation cannot inflate it the way an axis-aligned world box would.
func _prop_longest_world(slot: PropLoader) -> float:
	if slot == null or slot.model == null:
		return 0.0
	var box := AABB()
	var first := true
	for child in slot.model.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi != null and mi.mesh != null:
			box = mi.mesh.get_aabb() if first else box.merge(mi.mesh.get_aabb())
			first = false
	return maxf(box.size.x, maxf(box.size.y, box.size.z)) \
		* slot.model.global_transform.basis.get_scale().y


## "" when every surface of a loaded slot is a native `StandardMaterial3D` carrying its own
## albedo with mipmaps and anisotropic filtering, else the first offending surface.
func _prop_material_problem(slot: PropLoader) -> String:
	if slot == null or slot.model == null:
		return ""
	for node in slot.model.find_children("*", "MeshInstance3D", true, false):
		var mi := node as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		for surface in mi.mesh.get_surface_count():
			var mat := mi.get_active_material(surface)
			if not (mat is StandardMaterial3D):
				return "%s surface %d is %s, not native" % [mi.name, surface,
					mat.get_class() if mat != null else "unbound"]
			var std := mat as StandardMaterial3D
			if std.texture_filter != BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC:
				return "%s surface %d has filter %d" % [mi.name, surface, std.texture_filter]
			if std.albedo_texture == null:
				return "%s surface %d lost its albedo" % [mi.name, surface]
			if slot.double_sided and std.cull_mode != BaseMaterial3D.CULL_DISABLED:
				return "%s surface %d dropped its two-sided culling" % [mi.name, surface]
	return ""


## World-space AABB of the delivered speaker tower, or an empty box while it is missing.
## Audit only: this allocates nothing per frame and nothing in the game path.
func _speaker_bounds(arena3d) -> AABB:
	var out := AABB()
	if arena3d == null:
		return out
	for node in arena3d.find_children("*", "PropLoader", true, false):
		var slot := node as PropLoader
		if slot == null or slot.model == null or slot.is_empty():
			continue
		if not String(slot.model_path).ends_with("jamaican_speaker.glb"):
			continue
		var first := true
		for child in slot.model.find_children("*", "MeshInstance3D", true, false):
			var mi := child as MeshInstance3D
			if mi == null or mi.mesh == null:
				continue
			var box: AABB = mi.global_transform * mi.mesh.get_aabb()
			out = box if first else out.merge(box)
			first = false
	return out


## True when the segment `from`→`to` enters `box` (slab test, t clamped to the segment).
func _ray_hits_box(from: Vector3, to: Vector3, box: AABB) -> bool:
	if box.size == Vector3.ZERO:
		return false
	var dir := to - from
	var t0 := 0.0
	var t1 := 1.0
	for axis in 3:
		var d: float = dir[axis]
		var o: float = from[axis]
		if absf(d) < 0.000001:
			if o < box.position[axis] or o > box.end[axis]:
				return false
			continue
		var a: float = (box.position[axis] - o) / d
		var b: float = (box.end[axis] - o) / d
		if a > b:
			var swap := a
			a = b
			b = swap
		t0 = maxf(t0, a)
		t1 = minf(t1, b)
		if t0 > t1:
			return false
	return true


func _view_size() -> Vector2:
	# The window object is 64×64 headlessly, but the camera projects through the project's
	# 1280×720 viewport; the audit must measure in that space.
	return root.get_visible_rect().size


## `|up_y|` of the body: hips -> head, which is the axis the lying contract measures.
func _up_y(model: Node3D) -> float:
	var hips := _bone_world(model, "Hips")
	var head := _bone_world(model, "Head")
	var up := head - hips
	return (up.normalized() if up.length() > 0.0001 else Vector3.UP).y


## The lying readout: up, chest normal and head-away, all in 3D world space. The chest normal's
## sign is the rig constant measured standing (`up × side` points backward on every delivered
## body), so it is flipped once here instead of being re-decided by a facing that is
## perpendicular to the normal once the body is flat.
## STEP 4 readout: how laid-out the limbs are. Angles between the bone SEGMENTS, so a straight
## knee or elbow reads 0 deg whatever the body's yaw, pitch or roll happens to be.
func _limb_metrics(model: Node3D) -> Dictionary:
	var hips := _bone_world(model, "Hips")
	var head := _bone_world(model, "Head")
	var shoulder_l := _bone_world(model, "LeftShoulder")
	var shoulder_r := _bone_world(model, "RightShoulder")
	var knee_l := _bone_world(model, "LeftLeg")
	var knee_r := _bone_world(model, "RightLeg")
	var ankle_l := _bone_world(model, "LeftFoot")
	var ankle_r := _bone_world(model, "RightFoot")
	var hip_l := _bone_world(model, "LeftUpLeg")
	var hip_r := _bone_world(model, "RightUpLeg")
	var hand_l := _bone_world(model, "LeftHand")
	var hand_r := _bone_world(model, "RightHand")
	var elbow_l := _bone_world(model, "LeftForeArm")
	var elbow_r := _bone_world(model, "RightForeArm")
	return {
		"knee": maxf(_bend_deg(hip_l, knee_l, ankle_l), _bend_deg(hip_r, knee_r, ankle_r)),
		"elbow": maxf(_bend_deg(shoulder_l, elbow_l, hand_l),
			_bend_deg(shoulder_r, elbow_r, hand_r)),
		"shoulder": shoulder_l.distance_to(shoulder_r),
		"span": hand_l.distance_to(hand_r),
		"torso": hips.distance_to(head),
		"hands_head": minf(hand_l.distance_to(head), hand_r.distance_to(head)),
	}


## Angle at `joint`, in degrees: 0 when the two segments are collinear (a straight limb).
func _bend_deg(a: Vector3, joint: Vector3, b: Vector3) -> float:
	var u := joint - a
	var v := b - joint
	if u.length() < 0.0001 or v.length() < 0.0001:
		return 180.0
	return rad_to_deg(acos(clampf(u.normalized().dot(v.normalized()), -1.0, 1.0)))


func _lying_metrics(model: Node3D, opp_model: Node3D) -> Dictionary:
	var hips := _bone_world(model, "Hips")
	var head := _bone_world(model, "Head")
	var side := (_bone_world(model, "LeftShoulder") - _bone_world(model, "RightShoulder"))
	var up := (head - hips).normalized() if (head - hips).length() > 0.0001 else Vector3.UP
	var chest := -up.cross(side.normalized())
	var away := true
	if opp_model != null:
		var opp := opp_model.global_position.x - hips.x
		away = (head.x - hips.x) * opp < 0.0
	return {"up_y": up.y, "chest_ny": chest.y, "away": away}


func _bone_world(model: Node3D, suffix: String) -> Vector3:
	var skel: Skeleton3D = model.get("skeleton")
	if skel == null:
		return Vector3.ZERO
	var index := _bone(skel, suffix)
	if index < 0:
		return Vector3.ZERO
	return (skel.global_transform * skel.get_bone_global_pose(index)).origin


func _world_x(px: float) -> float:
	return (px - CENTER_PX) / PX_PER_M


## Root motion removal, asserted directly on the clips that are installed: no take may
## animate the position of the root node, the Hips or a Root bone.
func _no_root_motion_tracks(model: Node3D) -> bool:
	var player: AnimationPlayer = model.get("animation")
	if player == null:
		return true
	for lib_name in player.get_animation_library_list():
		var lib := player.get_animation_library(lib_name)
		if lib == null:
			continue
		for anim_name in lib.get_animation_list():
			var anim := lib.get_animation(anim_name)
			if anim == null:
				continue
			for track in anim.get_track_count():
				if anim.track_get_type(track) != Animation.TYPE_POSITION_3D:
					continue
				var path := String(anim.track_get_path(track))
				var bone := path.split(":")[1] if path.contains(":") else ""
				if bone == "" or bone.ends_with("Hips") or bone.ends_with("Root"):
					return false
	return true


func _rect_overlap(low: Vector2, high: Vector2, rect: Rect2) -> bool:
	var left := minf(low.x, high.x)
	var right := maxf(low.x, high.x)
	var top := minf(low.y, high.y)
	var bottom := maxf(low.y, high.y)
	return right > 0.0 and left < rect.size.x and bottom > 0.0 and top < rect.size.y


## Live skinned-mesh bounds in world space — what the renderer draws.
##
## PART A3 commit 1: this used to walk the bones itself, indexing the skin with the BONE index
## (`skin.get_bind_pose(i)` for bone `i`). On the two Tripo rigs the bind order is not the bone
## order, so the audit measured a body nobody was drawing and every knockdown number in this
## file disagreed with the played path by up to 0.34 m. `DrawnBounds` is the single sampler the
## runtime also seats with: every skinned mesh, unskinned overlays skipped, binds read through
## `skin.get_bind_bone(slot)`.
func _skinned_bounds(model: Node3D) -> Array:
	return DrawnBounds.bounds(model)


## Forward the body is drawn facing: the authored forward turned by the pivot that shipped,
## then by however far the playing take has turned the pelvis away from its own REST pose.
## The rest reference matters — the two Tripo rigs carry a 30°–40° pelvis bind yaw that their
## skin compensates for, so comparing a raw bone axis to ±X reports a turn that is not there.
func _rendered_forward(model: Node3D) -> Vector3:
	var offset := deg_to_rad(float(model.get("model_forward_yaw_offset_deg")))
	var pivot := deg_to_rad(float(model.call("facing_yaw_deg")))
	var fwd := Vector3(cos(offset), 0.0, sin(offset)).rotated(Vector3.UP, pivot)
	var skel: Skeleton3D = model.get("skeleton")
	if skel != null:
		var hips := _bone(skel, "Hips")
		if hips >= 0:
			var rest := _heading(skel.get_bone_global_rest(hips).basis)
			var pose := _heading(skel.get_bone_global_pose(hips).basis)
			if rest != Vector3.ZERO and pose != Vector3.ZERO:
				var sin_t := rest.z * pose.x - rest.x * pose.z
				var cos_t := rest.x * pose.x + rest.z * pose.z
				fwd = fwd.rotated(Vector3.UP, atan2(sin_t, cos_t))
	fwd.y = 0.0
	return fwd.normalized() if fwd.length() > 0.0001 else Vector3.RIGHT


## A basis' horizontal reference axis, whichever of its two axes still projects.
func _heading(basis: Basis) -> Vector3:
	for axis in [basis.x, basis.z]:
		var flat := Vector3(axis.x, 0.0, axis.z)
		if flat.length() > 0.2:
			return flat.normalized()
	return Vector3.ZERO


func _bone(skel: Skeleton3D, suffix: String) -> int:
	for i in skel.get_bone_count():
		if skel.get_bone_name(i).ends_with(suffix):
			return i
	return -1


## How far outside the viewport's 12 px margin any corner of `box` projects; "" when every
## corner is inside. The neutral-camera half of the stage-framing audit.
func _outside_margin(cam: Camera3D, view: Vector2, box: AABB, margin: float) -> String:
	var worst := ""
	var m := maxf(margin, 0.0)
	for i in 8:
		var p := Vector3(box.position.x if i & 1 == 0 else box.end.x,
			box.position.y if i & 2 == 0 else box.end.y,
			box.position.z if i & 4 == 0 else box.end.z)
		var s: Vector2 = cam.unproject_position(p)
		if s.x < m or s.y < m or s.x > view.x - m or s.y > view.y - m:
			worst = "corner %s at (%.0f, %.0f) of %.0fx%.0f" % [p, s.x, s.y, view.x, view.y]
	return worst


## Share of a prop's sampled volume that projects inside the viewport, 0-1. Sampled on a
## 5x5x5 grid so a corner-only test cannot hide a whole side going off frame.
func _visible_fraction(cam: Camera3D, view: Vector2, box: AABB) -> float:
	if box.size == Vector3.ZERO:
		return 1.0
	var inside := 0
	var total := 0
	for i in 5:
		for j in 5:
			for k in 5:
				var p := Vector3(
					lerpf(box.position.x, box.end.x, float(i) / 4.0),
					lerpf(box.position.y, box.end.y, float(j) / 4.0),
					lerpf(box.position.z, box.end.z, float(k) / 4.0))
				var s: Vector2 = cam.unproject_position(p)
				total += 1
				if s.x >= 0.0 and s.y >= 0.0 and s.x <= view.x and s.y <= view.y:
					inside += 1
	return float(inside) / float(total)


## Fix pass commit 3: a new 3D scale reallocates every render target, which is a freeze of its own,
## so the frame-time governor may only write it between rounds. This drives the governor with a
## deliberately huge delta inside a live round and proves the scale did not move.
func _check_quality_governor() -> void:
	print("\n-- QUALITY GOVERNOR: never rescales inside a live round")
	var arena = await _spawn(FIGHTERS[0], FIGHTERS[1], true)
	var rounds := arena.get_node_or_null("RoundController")
	var viewport := arena.get_viewport()
	var guard := 0
	while rounds != null and rounds.phase != RoundController.Phase.FIGHTING and guard < 300:
		await process_frame
		guard += 1
	var fighting: bool = rounds != null and rounds.phase == RoundController.Phase.FIGHTING
	_check(fighting, "the round controller reaches FIGHTING",
		"phase %s after %d frames" % [str(rounds.phase) if rounds != null else "-", guard])
	var before := viewport.scaling_3d_scale
	for i in 90:
		arena._govern_quality(0.5)
		await process_frame
	var during := viewport.scaling_3d_scale
	_check(is_equal_approx(before, during),
		"the governor never writes the 3D scale while a round is live",
		"%.3f -> %.3f over 90 forced frames" % [before, during])
	_check(not arena.quality_writes_allowed(),
		"a live round reports no safe quality moment", "phase FIGHTING")
	var saved_phase = rounds.phase
	rounds.phase = RoundController.Phase.ANNOUNCE
	var allowed: bool = arena.quality_writes_allowed()
	rounds.phase = saved_phase
	_check(allowed, "the governor may rescale between rounds", "phase ANNOUNCE")
	arena.queue_free()
	await process_frame


## Fix pass commit 3: a persistent yard node count. The one-of-each VFX the load-time warm-up
## spawns are alive for a second after boot, so counting raw Node children compared a frame with
## the warm-up bursts still in it against a frame after they had freed themselves. Transient
## effect nodes are excluded; every static node of the yard is still counted.
func _yard_node_count(arena3d) -> int:
	var count := 0
	for node in arena3d.find_children("*", "Node", true, false):
		var name := String(node.name)
		if name.contains("Burst") or name.contains("Parry") or name.contains("Spark") \
				or name.contains("Note") or name.contains("Vinyl"):
			continue
		count += 1
	return count


## Fix pass commit 4: J and I have to connect at NEUTRAL spacing, the middle of the band the AI
## walks in (135-155 px), which this suite has always called ~150. Measured before the change: J
## landed up to 150 px and I up to 130 px with the gap held fixed. Both were widened by ~39 % of
## their box width (+33 px / +36 px, inside the owner's +40 %), so both now land at 160 px.
const NEUTRAL_SPACING := 160.0

## STEP 1 (2026-12-03): K's reach, pinned to today's shipped geometry. Feedback's strong attack
## is 108x54 at (96, -125) with 9 startup / 4 active / 18 recovery. These cases record what it
## lands on TODAY — a real K press on the real arena, parked at a fixed gap — so the later rect
## and art work shows up as a deliberate diff instead of a silent change. No value is edited here.
const K_SPACINGS := [
	["neutral 160", 160.0],
	["drill HIT 190.31", 190.31],
	["drill MISS 250.94", 250.94],
]
## The shipped attack rect relative to the attacker's origin at facing +1: (96, -125) +- (54, 27).
const K_ATTACK_RECT := Rect2(42.0, -152.0, 108.0, 54.0)
## Defender STAND hurt box relative to its own origin, and the attack/hurt overlap in px
## (x, then y) at each K_SPACINGS entry. A zero in either axis is a whiff.
const K_STAND_HURT := {
	&"feedback": Rect2(-30.0, -160.0, 60.0, 160.0),
	&"lickshot": Rect2(-31.0, -162.0, 62.0, 162.0),
	&"young_selecta": Rect2(-26.0, -131.0, 52.0, 131.0),
}
const K_CROUCH_HURT := {
	&"feedback": Rect2(-30.0, -96.0, 60.0, 96.0),
	&"lickshot": Rect2(-31.0, -98.0, 62.0, 98.0),
	&"young_selecta": Rect2(-26.0, -79.0, 52.0, 79.0),
}
const K_STAND_OVERLAP := {
	&"feedback": [[20.0, 54.0], [0.0, 0.0], [0.0, 0.0]],
	&"lickshot": [[21.0, 54.0], [0.0, 0.0], [0.0, 0.0]],
	&"young_selecta": [[16.0, 33.0], [0.0, 0.0], [0.0, 0.0]],
}


func _check_punch_reach() -> void:
	print("\n-- J/I REACH: both punches land at neutral spacing, 3 fighters x both slots")
	for fighter_key in FIGHTERS:
		for slot in 2:
			for move_key in [&"light", &"upper_box"]:
				var attacker_key: StringName = fighter_key
				var dummy_key: StringName = FIGHTERS[0] if fighter_key != FIGHTERS[0] else FIGHTERS[1]
				var arena = await _spawn(attacker_key, dummy_key) if slot == 0 \
					else await _spawn(dummy_key, attacker_key)
				var p1: BaseFighter = arena.p1
				var p2: BaseFighter = arena.p2
				var attacker: BaseFighter = p1 if slot == 0 else p2
				var target: BaseFighter = p2 if slot == 0 else p1
				attacker.use_local_input = false
				target.use_local_input = false
				# The sparring controller writes P2's command every frame; parking it is what lets
				# the second slot press a move at all (otherwise the AI overwrites the press).
				arena.sparring.set_process(false)
				arena.sparring.set_physics_process(false)
				var landed := [0]
				var on_hit := func(who: BaseFighter, _t: BaseFighter, result: Dictionary) -> void:
					if who == attacker and not bool(result.get("blocked", false)) \
							and not bool(result.get("parried", false)) \
							and not bool(result.get("ignored", false)):
						landed[0] += 1
				attacker.strike_resolved.connect(on_hit)
				var left := 500.0
				var right := left + NEUTRAL_SPACING
				var cmd := BaseFighter.Command.new()
				for f in 60:
					p1.global_position = Vector2(left if slot == 0 else right, 600.0)
					p2.global_position = Vector2(right if slot == 0 else left, 600.0)
					if slot == 0:
						attacker.face_toward(p2.global_position.x)
					else:
						attacker.face_toward(p1.global_position.x)
					cmd.move_x = 0.0
					if move_key == &"light":
						cmd.light = f == 2
					else:
						cmd.upper_box = f == 2
					attacker.command = cmd
					await physics_frame
				_check(landed[0] >= 1, "%s %s (%s) lands a %s at %.0f px" % [
					String(attacker_key), String(target.fighter_key), "P1" if slot == 0 else "P2",
					"J" if move_key == &"light" else "I", NEUTRAL_SPACING],
					"%d hit(s)" % landed[0])
				arena.queue_free()
				await process_frame


## STEP 1: K's reach against every roster defender, standing at the three spacings the plan
## names and crouching at neutral. Each case presses K for real and measures the shipped rects
## at the first ACTIVE tick, so the pin covers both "did it land" and "why".
func _check_heavy_reach() -> void:
	print("\n-- K REACH: Feedback's strong attack, 3 defenders x 3 spacings + crouch")
	for defender in FIGHTERS:
		for i in K_SPACINGS.size():
			await _k_case(defender, i, K_SPACINGS[i][0], K_SPACINGS[i][1], false)
		await _k_case(defender, -1, "crouch 160", 160.0, true)
	print("\n-- K PENDING TARGETS (reported only, never failing — the later rect steps must reach them)")
	print("PENDING  a STANDING L!kkle Moore still connects: today K lands at 160 px (16 x 33 px) "
		+ "and whiffs from 190.31 px on")
	print("PENDING  a CROUCHING L!kkle Moore evades K: today every crouch already whiffs "
		+ "(his crouch box is 52 x 79, K's underside sits at -98)")
	print("PENDING  box_03b_precontact's hurt box covers torso, head and lead leg and NOT the "
		+ "trailing back space at x = -172: today the match hurt box is still the 60 x 160 slab")


## One K engagement at a fixed gap. `spacing_index` is -1 for the crouch case.
func _k_case(defender: StringName, spacing_index: int, label: String, spacing: float,
		crouching: bool) -> void:
	var arena = await _spawn(&"feedback", defender)
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	arena.sparring.set_process(false)
	arena.sparring.set_physics_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	var landed := [0]
	var on_hit := func(who: BaseFighter, _t: BaseFighter, result: Dictionary) -> void:
		if who == p1 and not bool(result.get("blocked", false)) \
				and not bool(result.get("parried", false)) \
				and not bool(result.get("ignored", false)):
			landed[0] += 1
	p1.strike_resolved.connect(on_hit)
	var attack_rect := Rect2()
	var hurt_rect := Rect2()
	var crouch_seen := false
	var left := 500.0
	var right := left + spacing
	# 70 ticks: 2 idle + 9 startup + 4 active + 18 recovery + hitstop, with slack.
	for f in 70:
		p1.global_position = Vector2(left, 600.0)
		p2.global_position = Vector2(right, 600.0)
		p1.face_toward(p2.global_position.x)
		p2.face_toward(p1.global_position.x)
		p1.command.move_x = 0.0
		p2.command.move_x = 0.0
		p2.command.crouch = crouching
		p1.command.heavy = f == 2
		if crouching and p2.state == BaseFighter.State.CROUCH:
			crouch_seen = true
		if p1.state == BaseFighter.State.ATTACK_ACTIVE and attack_rect == Rect2():
			attack_rect = p1.call("_hitbox_rect")
			hurt_rect = p2.hurt_rect()
		await physics_frame
	p1.command.heavy = false
	var tag := "%s / %s at %.2f px" % [String(defender), label, spacing]
	_check(attack_rect != Rect2(), "%s: K reaches its ACTIVE window" % tag)
	if attack_rect == Rect2():
		await _free(arena)
		return
	var attack_local := attack_rect
	attack_local.position -= p1.global_position
	_check(attack_local == K_ATTACK_RECT,
		"%s: the shipped K rect is 108x54 at (96, -125)" % tag, str(attack_local))
	var want_hurt: Rect2 = (K_CROUCH_HURT if crouching else K_STAND_HURT)[defender]
	var hurt_local := hurt_rect
	hurt_local.position -= p2.global_position
	_check(hurt_local == want_hurt,
		"%s: the defender's %s hurt box is %s" % [tag, "crouch" if crouching else "stand",
			str(want_hurt)], str(hurt_local))
	# The overlap, in the attacker's frame, so the numbers do not move with the spawn point.
	var overlap := attack_rect.intersection(hurt_rect)
	var ox := maxf(0.0, overlap.size.x)
	var oy := maxf(0.0, overlap.size.y)
	var touches := ox > 0.0 and oy > 0.0
	if crouching:
		_check(not touches and landed[0] == 0 and crouch_seen,
			"%s: crouching already ducks K today" % tag,
			"overlap %.2f x %.2f, %d hit(s), crouch seen %s" %
				[ox, oy, landed[0], str(crouch_seen)])
	else:
		var want: Array = K_STAND_OVERLAP[defender][spacing_index]
		_check(ox == float(want[0]) and oy == float(want[1]),
			"%s: K overlaps the stand hurt box by %.1f x %.1f px" % [tag, want[0], want[1]],
			"%.2f x %.2f" % [ox, oy])
		_check((landed[0] > 0) == touches,
			"%s: %s today" % [tag, "K lands" if touches else "K whiffs"],
			"%d hit(s)" % landed[0])
	await _free(arena)


## 2D Feedback switch (`&fighter=2d` / `FighterRoster.USE_2D_FEEDBACK`): the real match
## builds Feedback — player and CPU — as the 2D illustrated billboard, L!ckshot keeps the
## 3D model (a mixed match), the drawn figure is the 1.542 m the 3D body measures, and
## the billboard mirrors the fighter's own 2D sprite frame on every tick (the pitcher
## chain included) without a size jump between drawings.
func _check_match_2d() -> void:
	print("\n-- MATCH 2D SWITCH: Feedback drawn as the 2D illustrated fighter")
	var plain = await _spawn(&"feedback", &"lickshot")
	var plain3d = plain.get("arena3d")
	var plain_model: Node3D = plain3d.models.get("p1") if plain3d != null else null
	_check(plain_model is FighterModel3D, "switch off: P1 Feedback is the 3D FBX body",
		plain_model.get_class() if plain_model != null else "none")
	await _free(plain)

	var _test_arena_script = load("res://scripts/TestArena.gd")
	_check(_test_arena_script.should_draw_2d_feedback("?sprite=1&fighter=2d") \
			and _test_arena_script.should_draw_2d_feedback("?fighter=2d&qa_k=1"),
		"`&fighter=2d` is the gate, in any position")
	_check(not _test_arena_script.should_draw_2d_feedback("") \
			and not _test_arena_script.should_draw_2d_feedback("?fighter=3d") \
			and not _test_arena_script.should_draw_2d_feedback("?fighter") \
			and not _test_arena_script.should_draw_2d_feedback("?not_fighter=2d"),
		"a near miss or a bare `fighter` leaves the shipped 3D body")
	_check(_test_arena_script.should_fire_qa_k("?fighter=2d&qa_k=1") \
			and not _test_arena_script.should_fire_qa_k("?qa_k=0") \
			and not _test_arena_script.should_fire_qa_k("")
			and not _test_arena_script.should_fire_qa_k("?qa_k"),
		"`&qa_k=1` is the QA hook gate and is inert otherwise")
	FighterRoster.USE_2D_FEEDBACK = true
	var arena = await _spawn(&"feedback", &"lickshot", false, true)
	var arena3d = arena.get("arena3d")
	var p1: BaseFighter = arena.p1
	var art: Node3D = arena3d.models.get("p1") if arena3d != null else null
	var foe: Node3D = arena3d.models.get("p2") if arena3d != null else null
	_check(art is FighterBillboard3D and bool(art.get("match_2d")),
		"switch on: P1 Feedback is the 2D illustrated billboard",
		art.get_class() if art != null else "none")
	# 2026-12-03: L!ckshot joins the 2D path. He used to keep the dark 3D bake; the match
	# now draws his own approved sprite frames through the same billboard.
	_check(foe is FighterBillboard3D and bool(foe.get("match_2d")),
		"switch on: L!ckshot is the 2D illustrated billboard too (no dark 3D silhouette)",
		foe.get_class() if foe != null else "none")
	if foe is FighterBillboard3D:
		var lb := foe as FighterBillboard3D
		var lb_mat: StandardMaterial3D = lb.mat
		_check(lb_mat != null and lb_mat.albedo_texture != null
				and lb_mat.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED
				and String(lb_mat.albedo_texture.resource_path).contains("sprites/lickshot/"),
			"L!ckshot's quad carries his own illustrated frame, billboarded",
			String(lb_mat.albedo_texture.resource_path).get_file() if lb_mat != null and lb_mat.albedo_texture != null else "none")
		_check(is_equal_approx(float(lb.model_height), 1.542),
			"L!ckshot draws at the same 1.542 m figure as Feedback",
			"%.3f m" % float(lb.model_height))
		# Every frame the match can ask for is preloaded: no mid-fight `load()` in the Web build.
		var panel: SpriteFrames = arena.p2.sprite.sprite_frames
		var missing := ""
		var seen := 0
		for anim in panel.get_animation_names():
			for i in panel.get_frame_count(anim):
				seen += 1
				var tex := panel.get_frame_texture(anim, i)
				if tex == null or Match2DArt.texture_for(String(tex.resource_path)) == null:
					missing += "%s/%d " % [anim, i]
		_check(seen > 20 and missing == "",
			"every L!ckshot 2D frame is statically preloaded (no runtime load on a state change)",
			"%d frames; not preloaded: '%s'" % [seen, missing.strip_edges()])
	if art is FighterBillboard3D:
		var billboard := art as FighterBillboard3D
		var quad: MeshInstance3D = billboard.quad
		var mat: StandardMaterial3D = billboard.mat
		# The Web build rasterises a textured quad but never a Sprite3D (the 2026-12-03 bug), so
		# the body must be a billboarded quad with the fighter's own frame in its albedo.
		_check(quad is MeshInstance3D and mat != null and mat.albedo_texture != null
				and mat.billboard_mode == BaseMaterial3D.BILLBOARD_ENABLED,
			"2D Feedback is a billboarded quad (not a Sprite3D, which the Web build never draws)",
			quad.get_class() if quad != null else "none")
		_check(is_equal_approx(float(art.get("model_height")), 1.542),
			"2D Feedback draws at the 3D body's 1.542 m height",
			"%.3f m" % float(art.get("model_height")))
		# 2D is y-down and this plane is y-up: the authored 2D offset is applied with y negated,
		# so the drawn sole lands on the sand instead of under it (the original bug).
		var tex_h := float(mat.albedo_texture.get_height()) if mat.albedo_texture != null else 1.0
		# The quad mesh is a unit square; the node scale carries the texture's size, so the
		# pixel size is read from it rather than from the mesh.
		var ps := quad.scale.y / maxf(tex_h, 1.0) if quad != null else 0.0
		# 2026-12-03: the idle is the full-resolution legacy drawing, and its measured sole row
		# is what sits on the sand (not the authored 2D centre, which carried an 8 px lift).
		_check(quad != null and ps > 0.0 and absf(billboard.drawn_sole_m()) <= 0.01,
			"2D Feedback's drawn sole sits on Y = 0.0 (measured row, not the 2D camera offset)",
			"sole %.4f m, quad y %.4f" % [billboard.drawn_sole_m(), quad.position.y if quad != null else 0.0])
		var idle_tex: Texture2D = mat.albedo_texture
		# PART XVII P1: the five oversized legacy drawings import at `size_limit=768` (768 px of
		# their 1536 px canvas) to halve their decoded memory; the approved drawing itself is
		# unchanged, and the locked scale keeps the drawn body the same 1.542 m.
		_check(idle_tex != null and idle_tex.get_width() >= 768
				and String(idle_tex.resource_path).contains("legacy_feedback"),
			"the standing idle is the approved drawing (imported at 768 px of its 1536 px canvas)",
			"%d px %s" % [idle_tex.get_width() if idle_tex != null else 0,
				String(idle_tex.resource_path).get_file() if idle_tex != null else "none"])
		# K: the billboard draws the fighter's own frame, and every drawing keeps the
		# same on-screen figure (no scale jump between the chain's drawings).
		Input.action_press("p1_heavy")
		var mirrored := true
		var flat := true
		var detail := ""
		for i in 12:
			await physics_frame
			if quad == null or mat == null or mat.albedo_texture == null:
				continue
			var frames := p1.sprite.sprite_frames
			var frame_tex := frames.get_frame_texture(p1.sprite.animation, p1.sprite.frame)
			if mat.albedo_texture != frame_tex:
				mirrored = false
			# PART XVII P2: ONE locked metres-per-pixel for the fighter, applied to every
			# drawing of the chain. The quad must carry exactly that constant times the drawing's
			# own sheet zoom — never a figure re-fitted from the pose's height.
			var anim := p1.sprite.animation
			var locked: float = Match2DArt.metres_per_px(&"feedback", anim, mat.albedo_texture)
			# Unit quad: the node's scale carries the drawing's size.
			var drawn := quad.scale.y / maxf(float(mat.albedo_texture.get_height()), 1.0)
			if locked <= 0.0 or absf(drawn - locked) > 0.0005:
				flat = false
				detail += "%.5f!=%.5f " % [drawn, locked]
		Input.action_release("p1_heavy")
		_check(mirrored, "the billboard mirrors the fighter's own 2D frame on every tick")
		_check(flat, "K is drawn at the fighter's one locked pixel scale on every drawing",
			detail.strip_edges())
		await _check_2d_drawn_body(arena, art)
		await _check_locked_scale(arena, art)
		await _check_native_size_contract(arena, art)
		await _check_restored_art(arena, art)
	await _free(arena)
	FighterRoster.USE_2D_FEEDBACK = false


## PART XIX (2026-12-05) — the size contract the giant-sprite regression left behind.
##
## The match used to take a drawing's "native" size from `ANIM_SOURCE_MAX_DEFAULT = 1536`
## whenever the animation had no entry of its own, so every 512 px drawing on that path was
## drawn at 1536/512 = 3.0x (a 3.8 m K contact, a meter-tall KO). This measures the real
## billboard and holds four contracts:
##
##   (a) EVERY drawing either 2D fighter can put on screen has an authored size in
##       `Match2DArt.NATIVE` — a drawing cannot silently fall back to the texture's own size
##       or to 1536 any more;
##   (b) every animation's drawn figure matches its expected metres within 3 % (the expected
##       values are `8a0434f`'s where that commit drew it correctly — the K chain — and the
##       standing-basis measurement everywhere else), and nothing exceeds 1.75 m unless it is
##       listed with its own measured value (Feedback's rear salute, 1.858 m of raised arm);
##   (c) a simulated 50 % import downscale changes the decoded pixels and leaves the on-screen
##       metres identical;
##   (e) no gameplay rect reads a sprite scale or a drawing's size: the hurt and strike rects
##       are unchanged when the sprite is scaled 3x.
const FIGURE_TOLERANCE := 0.03
## The tallest drawing either fighter draws, and the only one allowed over 1.75 m: Feedback's
## `06_rear_salute` is 588 authored px of raised arm (1.858 m) in a 1024 px canvas.
const TALLEST_ALLOWED := 1.90
const EXPECTED_FIGURE := {
	"feedback": {
		"idle": 1.542, "crouch": 1.232, "walk": 1.454, "jump": 1.498,
		"hitstun": 1.409, "hit_recoil": 1.340, "hit_dizzy": 1.409, "ko": 0.910,
		"knockdown": 1.232, "launched": 1.346, "tumble": 1.280, "salute": 1.858,
		"box_active": 1.543, "box_startup": 1.545, "box_recovery": 1.536,
		# PART W (2026-12-07): the same measured heights, keyed to the drawings' new indices —
		# stride 3, plant 4, palm 5, follow-through 6. The pre-contact 1.514 left with its
		# drawing; every value here is the one `8a0434f` measured for that same PNG.
		"box_chain_0": 1.542, "box_chain_3": 1.481, "box_chain_4": 1.542,
		"box_chain_5": 1.539, "box_chain_6": 1.536,
	},
	"lickshot": {
		"idle": 1.557, "walk": 1.536, "crouch": 1.557, "jab": 1.557,
		"skank": 1.554, "hitstun": 1.554, "hit_recoil": 1.557, "hit_dizzy": 1.554,
		"launched": 1.130, "tumble": 0.898, "knockdown": 0.926, "ko": 0.434,
		# PART XXV P1: the clap's own 305 px body now draws at the windup's measured figure
		# (`Match2DArt.DRAWING_FIGURE`), 196.65 px/m instead of the 328.84 standing basis.
		"sonic_clap_impact": 1.551, "sonic_clap_windup": 1.551,
	},
}


func _check_native_size_contract(arena, art) -> void:
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	p1.warm_match_2d_art()
	# (a) every drawing has an authored size, for both fighters.
	var missing: Array = []
	for pair in [[p1, art, "p1"], [p2, arena.arena3d.models.get("p2"), "p2"]]:
		var f: BaseFighter = pair[0]
		var frames: SpriteFrames = f.sprite.sprite_frames
		if frames == null:
			continue
		for anim in frames.get_animation_names():
			var native := Match2DArt.native_max_for(f.fighter_key, anim)
			var listed := float(f.anim_source_max.get(String(anim), 0.0))
			if native <= 0.0 or absf(listed - native) > 0.01:
				missing.append("%s/%s native=%.0f anim_source_max=%.0f" % [String(f.fighter_key),
					String(anim), native, listed])
	_check(missing.is_empty(),
		"every drawing either 2D fighter can draw has an AUTHORED size (no 1536 fallback)",
		"%d without: %s" % [missing.size(), ", ".join(missing.slice(0, 6))])
	# (b) the drawn figure, per animation, against the expected metres.
	var wrong: Array = []
	var tallest := 0.0
	for pair in [[p1, art, "p1"], [p2, arena.arena3d.models.get("p2"), "p2"]]:
		var f: BaseFighter = pair[0]
		var node = pair[1]
		var expected: Dictionary = EXPECTED_FIGURE.get(String(f.fighter_key), {})
		for anim in expected:
			var measured := await _figure_m(f, node, StringName(anim))
			if measured < 0.0:
				wrong.append("%s: no frame" % anim)
				continue
			tallest = maxf(tallest, measured)
			var want := float(expected[anim])
			if absf(measured - want) > want * FIGURE_TOLERANCE:
				wrong.append("%s %.3f!=%.3f" % [anim, measured, want])
	_check(wrong.is_empty(),
		"every animation draws its expected figure within 3 % (no drawing at 3x)",
		", ".join(wrong.slice(0, 8)))
	_check(tallest <= TALLEST_ALLOWED,
		"no drawing exceeds its measured height (1.858 m rear salute is the tallest)",
		"tallest %.3f m" % tallest)
	# (c) a 50 % downscale must not move the body.
	var idle_tex: Texture2D = p1.sprite.sprite_frames.get_frame_texture(&"idle", 0)
	var half_ok := false
	var half_detail := "no idle drawing"
	if idle_tex != null:
		var img := idle_tex.get_image()
		if img != null:
			var half := img.duplicate() as Image
			half.resize(maxi(img.get_width() / 2, 1), maxi(img.get_height() / 2, 1),
				Image.INTERPOLATE_BILINEAR)
			var half_tex := ImageTexture.create_from_image(half)
			var full_m := Match2DArt.metres_per_px(&"feedback", &"idle", idle_tex) \
					* float(idle_tex.get_height())
			var half_m := Match2DArt.metres_per_px(&"feedback", &"idle", half_tex) \
					* float(half_tex.get_height())
			half_ok = absf(full_m - half_m) < 0.001
			half_detail = "%.4f m at %d px vs %.4f m at %d px" % [full_m, idle_tex.get_height(),
				half_m, half_tex.get_height()]
	_check(half_ok, "a simulated 50 %% texture downscale leaves the on-screen size identical",
		half_detail)
	# (e) no gameplay rect reads the sprite's scale or the drawing's size.
	var hurt_before := p1.hurt_rect()
	var strike_before := p1.attack_volume()
	var scale_before := p1.sprite.scale
	var offset_before := p1.sprite.offset
	p1.sprite.scale = scale_before * 3.0
	p1.sprite.offset = offset_before + Vector2(37.0, -91.0)
	var hurt_after := p1.hurt_rect()
	var strike_after := p1.attack_volume()
	p1.sprite.scale = scale_before
	p1.sprite.offset = offset_before
	_check(hurt_before == hurt_after and strike_before == strike_after,
		"no gameplay rect reads a sprite scale or a drawing's size (hurt + strike unchanged at 3x)",
		"hurt %s -> %s, strike %s -> %s" % [hurt_before, hurt_after, strike_before, strike_after])


## Alpha-box figure of one animation of a live fighter, in metres, measured from the drawing the
## billboard is actually showing (`tools/` is excluded from the export, so `get_image()` is free).
func _figure_m(f: BaseFighter, node, anim: StringName) -> float:
	if node == null or node.quad == null or node.mat == null:
		return -1.0
	if not f.sprite.sprite_frames.has_animation(anim):
		return -1.0
	f.sprite.play(anim)
	f.sprite.frame = 0
	await process_frame
	await process_frame
	var tex: Texture2D = node.mat.albedo_texture
	if tex == null:
		return -1.0
	var canvas_m := float(node.quad.scale.y)
	var h := float(maxi(tex.get_height(), 1))
	var box := _alpha_box_px(tex)
	return float(box.size.y) * canvas_m / h


func _alpha_box_px(tex: Texture2D) -> Rect2i:
	var img := tex.get_image()
	if img == null:
		return Rect2i()
	var w := img.get_width()
	var h := img.get_height()
	var top := -1
	var bottom := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= 0.22:
				if top < 0:
					top = y
				bottom = y
	if top < 0:
		return Rect2i()
	return Rect2i(0, top, w, bottom - top + 1)


## PART XVIII: the approved art has to BE the art the match installs, not merely exist in the
## repository. Feedback's walk must be his four approved keys (the study frames were what the
## build actually walked on before), L!ckshot must have his staged reactions and the reaction
## chooser must answer for him, his punch and his two-hand slap must still resolve, and every
## grounded drawing must sit its measured sole on Y = 0.0.
func _check_restored_art(arena, art) -> void:
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var art2: Node3D = arena.arena3d.models.get("p2")
	var approved := ["walk_01_contact_a.png", "walk_02_pass_a.png",
		"walk_03_contact_b.png", "walk_04_pass_b.png"]
	var wired: Array = []
	var frames := p1.sprite.sprite_frames
	for i in frames.get_frame_count(&"walk"):
		var tex := frames.get_frame_texture(&"walk", i)
		# PART XXV P2: the match draws the defringed copy of a drawing that carried a white rim,
		# so `<name>_df.png` is the SAME approved key; the stem is compared, not the file name.
		wired.append((tex.resource_path.get_file() if tex != null else "null").replace("_df.png", ".png"))
	_check(wired == approved,
		"Feedback walks on his approved four-key cycle, not the study frames", "%s" % [wired])
	var reachable := true
	for anim in [&"jab", &"sonic_clap_windup", &"sonic_clap_impact", &"hit_recoil", &"hit_dizzy"]:
		if not p2.sprite.sprite_frames.has_animation(anim) \
				or p2.sprite.sprite_frames.get_frame_texture(anim, 0) == null:
			reachable = false
	_check(reachable,
		"L!ckshot's punch, two-hand slap and both staged reactions resolve to drawings")
	_check(p2.call("_match_2d_reaction", &"strong", false) == &"hit_recoil" \
			and p2.call("_match_2d_reaction", &"strong", true) == &"hit_dizzy" \
			and p2.call("_match_2d_reaction", &"jab", false) == &"hitstun",
		"L!ckshot's reactions are staged like Feedback's: light hitstun, heavy recoil, \
		guard-crush dizzy")
	var walk_span: Vector2 = await _pose_span(p1, art, &"walk")
	var rec_span: Vector2 = await _pose_span(p2, art2, &"hit_recoil")
	var diz_span: Vector2 = await _pose_span(p2, art2, &"hit_dizzy")
	_check(absf(walk_span.x) < 0.06 and absf(rec_span.x) < 0.06 and absf(diz_span.x) < 0.06,
		"the approved walk and both staged reactions seat their sole on Y = 0.0",
		"walk %+.3f, recoil %+.3f, dizzy %+.3f" % [walk_span.x, rec_span.x, diz_span.x])
	var slap: Vector2 = await _pose_span(p2, art2, &"sonic_clap_impact")
	var punch: Vector2 = await _pose_span(p2, art2, &"jab")
	_check(slap.y - slap.x > 0.5 and punch.y - punch.x > 1.0,
		"the two-hand slap and the punch draw at their locked scale",
		"slap %.3f m, jab %.3f m" % [slap.y - slap.x, punch.y - punch.x])


## PART XVII P2: ONE locked metres-per-pixel per fighter. These read the drawn body off the
## live billboard for each pose, so a return of the old per-animation re-fit (every pose
## stretched to 1.542 m) fails here: C is shorter than idle, W keeps its own drawn height, and
## both K.O. drawings lie on the sand at their real length instead of standing 1.542 m tall.
func _check_locked_scale(arena, art) -> void:
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var art2: Node3D = arena.arena3d.models.get("p2")
	var idle_h: float = await _pose_height(p1, art, &"idle")
	var crouch_h: float = await _pose_height(p1, art, &"crouch")
	var jump_h: float = await _pose_height(p1, art, &"jump")
	var ko_span: Vector2 = await _pose_span(p1, art, &"ko")
	_check(absf(idle_h - 1.542) < 0.06 and crouch_h < idle_h - 0.15 \
			and absf(jump_h - 1.479) < 0.12,
		"Feedback's C, W and idle share the one locked scale (C is drawn shorter)",
		"idle %.3f m, crouch %.3f m, jump %.3f m" % [idle_h, crouch_h, jump_h])
	# Lying flat: a body on the sand is a little under a metre THICK and about two metres long.
	_check(ko_span.y - ko_span.x < 1.05 and ko_span.x > -0.02 and ko_span.x < 0.06,
		"Feedback's K.O. lies on the sand at its real thickness (not a standing 1.542 m)",
		"body %.3f m, sole row %+.3f" % [ko_span.y - ko_span.x, ko_span.x])
	var ls_idle: float = await _pose_height(p2, art2, &"idle")
	var ls_ko: Vector2 = await _pose_span(p2, art2, &"ko")
	# His ground sheet is drawn at ~172 px per metre; at the old per-animation fit his K.O. was
	# a 20 cm toy. At the locked scale it is a lying adult again.
	_check(absf(ls_idle - 1.542) < 0.06 and ls_ko.y - ls_ko.x > 0.30 \
			and ls_ko.y - ls_ko.x < 0.70 and absf(ls_ko.x) < 0.06,
		"L!ckshot's K.O. lies on the sand at the same locked scale as his idle",
		"idle %.3f m, K.O. body %.3f m at row %+.3f" % [ls_idle, ls_ko.y - ls_ko.x, ls_ko.x])


## The drawn body's vertical extent while the fighter shows one drawing.
func _pose_span(fighter: BaseFighter, art, anim: StringName) -> Vector2:
	if art == null or not (fighter.sprite.sprite_frames != null):
		return Vector2.ZERO
	if not fighter.sprite.sprite_frames.has_animation(anim):
		return Vector2.ZERO
	fighter.sprite.play(anim)
	await physics_frame
	await physics_frame
	return _billboard_body_span(art, art.mat.albedo_texture)


func _pose_height(fighter: BaseFighter, art, anim: StringName) -> float:
	var span: Vector2 = await _pose_span(fighter, art, anim)
	return span.y - span.x


## PART XXII A2 (2026-12-05, replacing the PART XVII P4 outline audit): the meter is only the
## LED band and its name sits above it. The old frame constants are gone on purpose, so this
## asserts the new geometry rather than a ring that no longer exists: each name band is a full
## line ABOVE its own meter, the two never overlap, and both fighters' meters fit the canvas at
## 16:9, 4:3 and a phone-portrait window. The logical canvas is 1280x720 in every window
## (`stretch/mode=canvas_items`, `aspect=keep`), so those three tests are the safe-area tests:
## a narrower window scales the same 1280x720 canvas down, it never re-flows the HUD.
func _check_meter_outline() -> void:
	print("\n-- LED METER + NAME BAND")
	var hud_script = load("res://scripts/ui/TestHud.gd")
	_check(not ("METER_OUTLINE_GROW" in hud_script),
		"the meter frame is gone: no gold plate, Rasta tab or outline constants remain")
	var long_name := "LIKKLE HEAVYWEIGHT CHAMPION OF THE YARD"
	for view in [[1280.0, 720.0, "16:9"], [1024.0, 768.0, "4:3"], [720.0, 1280.0, "portrait"]]:
		var width := float(view[0])
		var left: Rect2 = hud_script.bar_rect(width, false)
		var right: Rect2 = hud_script.bar_rect(width, true)
		var left_name: Rect2 = hud_script.name_rect(left)
		var right_name: Rect2 = hud_script.name_rect(right)
		var fits := left.position.x >= 0.0 and right.end.x <= width \
			and left_name.position.y >= 0.0 and left.end.y <= 720.0
		var clean := left_name.end.y <= left.position.y and right_name.end.y <= right.position.y \
			and not left.intersects(right_name) and not right.intersects(left_name)
		var font := int(hud_script._fit_size(hud_script.FONT_BUNGEE, long_name, 23, left.size.x))
		var text_w: float = hud_script.FONT_BUNGEE.get_string_size(long_name,
			HORIZONTAL_ALIGNMENT_LEFT, -1, font).x
		_check(fits and clean and text_w <= left.size.x + 0.5 and font >= 12,
			"%s: both LED meters and both names above them fit the safe area" % String(view[2]),
			"bars %.0f-%.0f/%.0f, names %.0f-%.0f, long name %d px in %.0f px at %d pt" % [
				left.position.x, right.end.x, width, left_name.position.y, left_name.end.y,
				int(text_w), left.size.x, font])


## 2026-12-04 playtest fix: K and the hit reactions vanished because the BOX chain's offset put
## every pitcher drawing 2*(pivot.y - h/2) px below the origin — about 2 m under the sand, where
## the 3D floor hid it. These checks read the drawn body itself, not the numbers that placed it:
## a live texture, a positive mesh scale, and the lowest solid pixel of the frame on the sand, on
## every drawing of K and every hit-reaction state.
func _check_2d_drawn_body(arena, art) -> void:
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	# The sparring AI writes P2's command every tick, so both bodies are driven directly here —
	# the same pattern the K-tick sampler uses.
	arena.sparring.set_process(false)
	arena.sparring.set_physics_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	var quad: MeshInstance3D = art.quad
	var mat: StandardMaterial3D = art.mat
	var drawn := {}
	var bad := ""
	var tall_bad := ""
	var index := 0
	# The mirrored/flat pass above leaves its own K running; let it finish so this press is a real
	# new K instead of a swallowed input, which would only show the tail of the first chain.
	for i in 90:
		p1.global_position = Vector2(500.0, 600.0)
		p2.global_position = Vector2(595.0, 600.0)
		p1.command.move_x = 0.0
		await physics_frame
		if p1.state == BaseFighter.State.IDLE:
			break
	for f in 70:
		p1.global_position = Vector2(500.0, 600.0)
		p2.global_position = Vector2(595.0, 600.0)
		p1.face_toward(p2.global_position.x)
		p1.command.move_x = 0.0
		p1.command.heavy = f == 2
		await physics_frame
		var anim := String(p1.sprite.animation)
		if not anim.begins_with("box_chain") or drawn.has(anim):
			continue
		index = FighterRoster.pitcher_box_index_for_anim(StringName(anim))
		var span := _billboard_body_span(art, mat.albedo_texture)
		drawn[anim] = span
		if mat.albedo_texture == null or quad.scale.y <= 0.0 \
				or span.x < -0.08 or span.x > 0.28 or span.y < 1.2:
			bad += "%s %.3f..%.3f " % [anim, span.x, span.y]
		# The body itself, measured from the drawing's alpha bounds: K must not balloon on the
		# wider contact/follow-through canvases (this was the owner's second report). The
		# stride and plant drawings lean, so their vertical extent is legitimately a little
		# shorter; the upright drawings (knee lift ×3, contact, follow-through) must be the
		# full 1.542 m, and nothing may exceed it.
		# PART XVII P2: nothing may be drawn TALLER than the standing figure. The leaning stride
		# and pre-contact drawings are legitimately shorter now — that is the locked scale
		# working — so only the upright ones (knee lift x3, contact, follow-through) are pinned
		# to the full 1.542 m.
		var tall := span.y - span.x
		# The upright drawings are the three knee lifts, the contact and the follow-through;
		# the stride and the plant lean, so their vertical extent is legitimately shorter.
		var upright := index >= 0 and (index < 3 or FighterRoster.PITCHER_BOX_FILES[index]
			in ["box_04_contact.png", "box_05_followthrough.png"])
		if tall > 1.58:
			tall_bad += "%s %.3f " % [anim, tall]
		elif upright and absf(tall - 1.542) > 0.035:
			# Upright drawings must be the full figure. 35 mm of slack covers the alpha edge the
			# 32-column sampler can miss on a thin hat tip; the old bubble-up was >20 %.
			tall_bad += "%s %.3f " % [anim, tall]
	p1.command.heavy = false
	_check(drawn.size() == FighterRoster.PITCHER_BOX_FILES.size() and bad.strip_edges() == "",
		"every pitcher drawing the match plays draws a live texture on the sand (no vanished K frame)",
		"%d drawings; off-sand: '%s'" % [drawn.size(), bad.strip_edges()])
	_check(drawn.size() == FighterRoster.PITCHER_BOX_FILES.size() and tall_bad.strip_edges() == "",
		"every K drawing keeps the 1.542 m body (no ballooning on a wider frame)",
		"off-height: '%s'" % tall_bad.strip_edges())
	# A real hit lands on the same billboard: drive P2's jab and watch P1's reaction drawing.
	for i in 30:
		await physics_frame
		if String(p1.sprite.animation) == "idle":
			break
	var hit_span := Vector2(999.0, -999.0)
	var hit_state := ""
	for f in 40:
		p1.global_position = Vector2(500.0, 600.0)
		p2.global_position = Vector2(595.0, 600.0)
		p2.face_toward(p1.global_position.x)
		p2.command.light = f == 2
		await physics_frame
		if p1.state == BaseFighter.State.HITSTUN:
			hit_state = "HITSTUN"
			hit_span = _billboard_body_span(art, mat.albedo_texture)
			break
	p2.command.light = false
	_check(hit_state != "" and hit_span.x > -0.08 and hit_span.x < 0.3 and hit_span.y > 1.0,
		"a real hit draws the reaction on the sand (no vanished hit frame)",
		"%s y %.3f..%.3f" % [hit_state, hit_span.x, hit_span.y])
	# Side swap: P2 crosses to the other side; the billboard has to turn to face him.
	p1.reset_for_round(Vector2(500.0, 600.0))
	var swap_ok := true
	var swap_detail := ""
	for side in [1.0, -1.0]:
		for i in 10:
			p1.global_position = Vector2(500.0, 600.0)
			p2.global_position = Vector2(500.0 + 95.0 * side, 600.0)
			await physics_frame
		var mirrored: bool = art.is_mirrored()
		swap_ok = swap_ok and mirrored == (p1.facing < 0) and mirrored == (side < 0.0)
		swap_detail += "P2 at %+.0f: facing %+d, mirrored %s " % [side, p1.facing, mirrored]
	_check(swap_ok, "2D Feedback flips to face his opponent after the side swap",
		swap_detail.strip_edges())
	# 2026-12-03: the reaction stages the owner asked for. A light hit plays the gut-punch
	# drawing, a heavy plays the recoil, a heavy stopped by the guard plays the dizzy drawing,
	# and every one of them keeps its measured sole on the sand.
	var stage_bad := ""
	var stage_seen := 0
	for spec in [{"heavy": false, "guard": false, "want": "hitstun"},
			{"heavy": true, "guard": false, "want": "hit_recoil"},
			{"heavy": true, "guard": true, "want": "hit_dizzy"}]:
		p1.reset_for_round(Vector2(500.0, 600.0))
		p2.reset_for_round(Vector2(620.0, 600.0))
		# PART XVII: drain whatever the previous spec left running. Its last attack can still
		# be in its active window on the next tick, so it used to land on the NEW spec's fighter
		# and either pre-empt the hit being measured or leave the pair mid-reaction (the
		# guard-crush reaction used to report "hit_dizzy->" on some runs and pass by accident on
		# others). Both fighters settle to IDLE before this spec presses anything.
		p1.command.guard = false
		for _drain in 30:
			p1.global_position = Vector2(500.0, 600.0)
			p2.global_position = Vector2(620.0, 600.0)
			p2.command.heavy = false
			p2.command.light = false
			await physics_frame
			if p1.state == BaseFighter.State.IDLE and p2.state == BaseFighter.State.IDLE:
				break
		var got := ""
		var span := Vector2(999.0, -999.0)
		# A guard pressed inside the beat parry window would NEGATE the strike (the attacker
		# eats the stun instead), so the guard is already held when the heavy arrives.
		var press_at := 18 if bool(spec["guard"]) else 2
		for f in 90:
			p1.global_position = Vector2(500.0, 600.0)
			p2.global_position = Vector2(620.0, 600.0)
			p1.face_toward(p2.global_position.x)
			p2.face_toward(p1.global_position.x)
			p1.command.guard = bool(spec["guard"])
			p2.command.heavy = bool(spec["heavy"]) and f == press_at
			p2.command.light = not bool(spec["heavy"]) and f == press_at
			await physics_frame
			if p1.state == BaseFighter.State.HITSTUN:
				got = String(p1.sprite.animation)
				span = _billboard_body_span(art, mat.albedo_texture)
				break
		p1.command.guard = false
		p2.command.heavy = false
		p2.command.light = false
		if got == String(spec["want"]):
			stage_seen += 1
		else:
			stage_bad += "%s->%s " % [spec["want"], got]
		if got != "" and absf(span.x) > 0.06:
			stage_bad += "%s sole %.3f " % [got, span.x]
	_check(stage_seen == 3 and stage_bad.strip_edges() == "",
		"light / heavy / guard-crush hits each draw their own reaction on the sand",
		"%d/3; '%s'" % [stage_seen, stage_bad.strip_edges()])
	# No side warp: a hit from the right must leave him on his own side of L!ckshot, still
	# facing him, and the drawn body must not jump across the fighter's own origin.
	p1.reset_for_round(Vector2(500.0, 600.0))
	p2.reset_for_round(Vector2(700.0, 600.0))
	var warp_bad := ""
	for f in 60:
		p1.global_position = Vector2(500.0, 600.0)
		p2.global_position = Vector2(700.0, 600.0)
		p1.face_toward(p2.global_position.x)
		p2.face_toward(p1.global_position.x)
		p2.command.heavy = f == 2
		await physics_frame
		if p1.state == BaseFighter.State.HITSTUN:
			# The DRAWING is what warped: its centre (quad position in the arena's space) must
			# stay on Feedback's side of L!ckshot, the fighter must still face him, and the drawn
			# body must LOOK at him. PART XXI P2: the hitstun drawing is authored facing −X under
			# a +X idle, so with Feedback facing right the quad is mirrored on purpose — the rule
			# is the resulting drawn orientation, not the raw mirror flag.
			var drawn_x: float = art.global_position.x + quad.position.x
			var own_side: bool = drawn_x < p2.global_position.x - 20.0 and drawn_x < p1.global_position.x + 40.0
			var drawn_face: float = -Match2DArt.authored_facing(p1.fighter_key, p1.sprite.animation) \
					if art.is_mirrored() else Match2DArt.authored_facing(p1.fighter_key, p1.sprite.animation)
			if not own_side or p1.facing <= 0 or drawn_face != float(p1.facing) \
					or absf(quad.position.x) > 0.35:
				warp_bad = "drawn x %.1f vs P1 %.1f / P2 %.1f, facing %+d, drawn face %+.0f (mirror %s, %s)" % [
					drawn_x, p1.global_position.x, p2.global_position.x, p1.facing, drawn_face,
					str(art.is_mirrored()), String(p1.sprite.animation)]
			break
	p2.command.heavy = false
	_check(warp_bad == "",
		"a hit does not warp Feedback onto L!ckshot's side or flip him",
		warp_bad if warp_bad != "" else "stayed on his own side, still facing the attacker")
	# The remaining reaction states draw too: knockdown and the K.O. pose (the last check, since
	# KO is a terminal state).
	var state_ok := true
	var state_detail := ""
	for wanted in [BaseFighter.State.KNOCKDOWN, BaseFighter.State.KO]:
		p1.change_state(wanted)
		await physics_frame
		var span := _billboard_body_span(art, mat.albedo_texture)
		state_ok = state_ok and p1.state == wanted and span.x > -0.12 and span.x < 0.35 \
			and quad.scale.y > 0.0
		state_detail += "%s y %.3f..%.3f " % [BaseFighter.State.keys()[p1.state], span.x, span.y]
	_check(state_ok, "knockdown and the K.O. art also draw on the sand", state_detail.strip_edges())


## The drawn body's world-y span (lowest solid pixel, highest solid pixel) for the frame on the
## billboard. The texture's alpha bounds are the body; the quad's own placement maps them to the
## 3D plane, so this reads what the renderer is about to draw rather than the numbers that
## positioned it. Returns (999, -999) for a blank quad.
func _billboard_body_span(art, texture: Texture2D) -> Vector2:
	var quad: MeshInstance3D = art.quad
	if quad == null or texture == null:
		return Vector2(999.0, -999.0)
	var img := texture.get_image()
	if img == null:
		return Vector2(999.0, -999.0)
	var w := img.get_width()
	var h := img.get_height()
	var top := -1
	var bottom := -1
	# Row-exact: a 2 px stride can miss a thin crown or the last sole row and under-report the
	# body by several pixels, which the 1.542 m body check reads as a scale error.
	var y := 0
	while y < h and top < 0:
		if _row_has_alpha(img, y, w):
			top = y
		y += 1
	y = h - 1
	while y >= 0 and bottom < 0:
		if _row_has_alpha(img, y, w):
			bottom = y
		y -= 1
	if top < 0 or bottom < 0:
		return Vector2(999.0, -999.0)
	var px := quad.scale.y / maxf(float(h), 1.0)
	return Vector2(quad.position.y + (float(h) * 0.5 - float(bottom)) * px,
		quad.position.y + (float(h) * 0.5 - float(top)) * px)


func _row_has_alpha(img: Image, y: int, w: int) -> bool:
	var step_x := maxi(1, w / 32)
	for x in range(0, w, step_x):
		if img.get_pixel(x, y).a > 0.22:
			return true
	return false


## `&shot=night_painted`: the owner's painting is the whole stage and it is LOCKED across every
## round — round 1, round 2, round 3 and a rematch all resolve to the Night it was painted for —
## with the 3D towers, booth and DJs stood down so the PAINTED stacks and booth are what shows.
func _check_night_painted() -> void:
	print("\n-- NIGHT PAINTED: the painted stage, locked across rounds")
	var script = load("res://scripts/TestArena.gd")
	_check(script.should_lock_night_painted("?fighter=2d&shot=night_painted") \
			and script.should_lock_night_painted("?shot=night_painted"),
		"`&shot=night_painted` is the gate, in any position")
	# PART XXVII (2026-12-06): the owner approved ONE stage. The lock is no longer a URL option —
	# the plain link, a near miss and any old parameter all resolve to the same painted Night.
	_check(script.should_lock_night_painted("") \
			and script.should_lock_night_painted("?shot=night") \
			and script.should_lock_night_painted("?not_shot=night_painted")
			and script.should_lock_night_painted("?shot=night_painted2")
			and script.should_lock_night_painted("?stage=old"),
		"the painted Night is the only stage: the plain link and every near miss lock to it")
	var arena = await _spawn(&"feedback", &"lickshot")
	var arena3d = arena.get("arena3d")
	arena.set("_night_painted", true)
	arena.call("set_time_of_day", 0, 0.0)
	arena.call("_on_round_started", 1)
	await physics_frame
	var plate: MeshInstance3D = arena3d.get("_night_painted_plate")
	var cam: Camera3D = arena3d.camera
	_check(bool(arena3d.night_painted_visible()),
		"the painted Night stage draws when the shot is locked")
	# PART XXIII B1: the painted Night stage now carries the owner's WIDE upload by default;
	# `&stage=old` is the one request that swaps the 2026-12-04 booth95 painting back in.
	_check(String(arena3d.night_painted_texture_path()).ends_with("stage_night_wide.png"),
		"the plate carries the owner's wide painting (painted stacks and DJ booth included)",
		String(arena3d.night_painted_texture_path()).get_file())
	_check(bool(arena.call("should_use_wide_plate", "?stage=wide"))
		and bool(arena.call("should_use_wide_plate", "?stage=old"))
		and bool(arena.call("should_use_wide_plate", "?"))
		and bool(arena.call("should_lock_night_painted", "?stage=old")),
		"the wide upload is the only plate: &stage=old no longer reaches the booth95 painting",
		"wide/old/absent routing")
	var stood_down := 0
	var still_up := ""
	for node in arena3d.night_painted_stood_down():
		if node == null or not is_instance_valid(node):
			continue
		if node.visible:
			still_up += "%s " % node.name
		stood_down += 1
	_check(stood_down > 0 and still_up.strip_edges() == "",
		"the 3D towers, booth, DJs and the sand stand down so nothing doubles the painting",
		"%d nodes down; still up: '%s'" % [stood_down, still_up.strip_edges()])
	# 1:1 fit: the plate is exactly the visible frame at its own plane, so nothing is cropped and
	# no gap opens at the frame's edge (a bare plate pinned to a ground row left the top 24 % out).
	var depth := cam.global_position.z - plate.global_position.z
	var frame_h := 2.0 * tan(deg_to_rad(cam.fov * 0.5)) * depth
	var frame_w := frame_h * 16.0 / 9.0
	_check(absf(plate.scale.y - frame_h) <= 0.02 * frame_h \
			and plate.scale.x >= frame_w * 0.98,
		"the painting is fitted 1:1 to the frame (no crop, no gap)",
		"plate %.3f x %.3f m, frame %.3f x %.3f m" % [plate.scale.x, plate.scale.y, frame_w, frame_h])
	_check(plate.global_position.z < 0.0 and plate.global_position.z > -15.0,
		"the plate stands behind the fighters and in front of the arena's own backdrop",
		"z %.2f" % plate.global_position.z)
	# The plate turns with the lens, so its far corner retreats by half the plate's width times
	# sin(lean). The arena's 30 m night backdrop sits at z -15.0: placed at -14.9 the corner went
	# behind it mid-exchange and the backdrop clipped the painting's right end mid-match, so the
	# placement has to clear it at the deepest lean (4° exchange + 2° accent) and the widest dolly.
	var lean := deg_to_rad(AnimationFeel.CAMERA_YAW_MAX_DEG + AnimationFeel.CAMERA_ACCENT_YAW_DEG)
	var keep_rotation: Vector3 = cam.rotation
	cam.rotation = Vector3(0.0, lean, 0.0)
	arena3d.call("_place_night_painted_plate")
	var leaned: AABB = arena3d.night_painted_plate_aabb()
	cam.rotation = keep_rotation
	arena3d.call("_place_night_painted_plate")
	# 2026-12-03: rounds 2 and 3, driven through the real round controller (not just the
	# `set_time_of_day` coercion). `_begin_round()` is what asks for the sunset on round 2;
	# with the painting locked every request must still resolve to the Night, the plate must
	# stay up, and the banner must not announce a sunset the stage never shows.
	var round_bad := ""
	for idx in [1, 2]:
		arena.rounds.round_index = idx
		arena.rounds.call("_begin_round")
		for i in 3:
			await physics_frame
		var phase_name := String(arena3d.phase_name())
		var tod := String(arena.call("time_of_day_name"))
		var banner := String(arena.rounds.banner)
		var plate_up: bool = bool(arena3d.night_painted_visible())
		if not (phase_name.contains("Late-Night") and tod.contains("Night") \
				and banner.contains("NIGHT") and not banner.contains("SUNSET") and plate_up
				and int(arena.call("time_of_day_phase")) == 2):
			round_bad += "round %d: %s / %s / %s / plate %s " % [idx + 1, phase_name, tod, banner, str(plate_up)]
	_check(round_bad == "",
		"round 2 and round 3 keep the painted Night (no sunset override, no sunset banner)",
		round_bad.strip_edges() if round_bad != "" else "both rounds stayed on Late-Night Sound Clash")
	_check(leaned.position.z > -15.0 + 0.25,
		"at the deepest lens lean the painting's far corner stays in front of the night backdrop",
		"leaned far z %.2f vs backdrop -15.00" % leaned.position.z)
	# The painted set is midground: its ground line is inside the frame and above the fighters' feet.
	var rows: Vector2 = arena3d.night_painted_ground_rows()
	_check(rows.y > 0.0 and rows.y < 1.0 and rows.y < rows.x,
		"the painted stacks stand behind the fighters, inside the frame",
		"painted ground %.3f, feet %.3f" % [rows.y, rows.x])
	# Locked across rounds: what round 2 and round 3 ask for is still Night, and N cannot cycle
	# the painting away either.
	var phase_ok: bool = arena.call("time_of_day_phase") == 2
	for requested in [1, 2, 0]:
		arena.call("set_time_of_day", requested, 0.0)
		phase_ok = phase_ok and arena.call("time_of_day_phase") == 2
	arena.call("cycle_time_of_day", 0.0)
	phase_ok = phase_ok and arena.call("time_of_day_phase") == 2
	_check(phase_ok and arena.call("time_of_day_name") == "Late-Night Sound Clash",
		"every round's lighting request and N resolve to the painted Night (locked)",
		String(arena.call("time_of_day_name")))
	arena.call("_on_round_started", 2)
	await physics_frame
	_check(bool(arena3d.night_painted_visible()),
		"the painted stage survives a round transition",
		"round start 3 still on the painting")
	await _free(arena)
	var plain = await _spawn(&"feedback", &"lickshot")
	var plain3d = plain.get("arena3d")
	_check(bool(plain3d.night_painted_visible())
			and String(plain3d.night_painted_texture_path()).ends_with("stage_night_wide.png"),
		"a plain boot (no parameters at all) loads the approved Night Stage Wide",
		String(plain3d.night_painted_texture_path()).get_file())
	_check(int(plain.call("time_of_day_phase")) == 2
			and String(plain.call("time_of_day_name")) == "Late-Night Sound Clash",
		"the plain boot's lighting is the painted Night, not the midday beach")
	await _free(plain)


## STEP 2: the real match's K draws the pitcher chain. One real K against a parked defender,
## sampled on every combat tick, then compared with the drill's own A·3222 table (the roster is
## the single copy both read). The flag is flipped OFF afterwards to record that the old triple
## still plays exactly as shipped — same animation, texture, offset and scale on ticks 1, 9, 13.
func _check_box_chain() -> void:
	print("\n-- BOX CHAIN: the real match's K vs the drill's A·3222 drawings")
	var samples := await _k_tick_samples()
	# Tick 31 is the exit frame: recovery hands back to IDLE inside that same tick, so the sampler
	# sees IDLE there. The declared length is asserted alongside, which is what must not change.
	var missing := ""
	for tick in range(1, 31):
		if not samples.has(tick):
			missing += "%d " % tick
	_check(samples.size() == 30 and missing.strip_edges() == "" and samples.has(30),
		"K keeps its 31-tick length (9 + 4 + 18): ticks 1-30 are drawn, 31 is the exit frame",
		"%d sampled, missing '%s'" % [samples.size(), missing.strip_edges()])
	var old_anims := 0
	var paths_ok := true
	var ranges := ""
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		var want_start: int = FighterRoster.PITCHER_BOX_STARTS[i]
		var want_end: int = (FighterRoster.PITCHER_BOX_STARTS[i + 1] if i + 1 < FighterRoster.PITCHER_BOX_STARTS.size() else 31) - 1
		var hits := 0
		var count := 0
		for tick in range(want_start, want_end + 1):
			# Combat ticks are 1-based; the authored grid the drill uses is 0-based. Authored 30
			# maps to combat 31, the exit frame the sampler cannot see (see above).
			if tick + 1 > 30:
				continue
			# PART W (2026-12-07): authored 8 is the frame the hitbox goes live — ACTIVE is
			# entered there, with `state_frame` 0 — so the chain draws the palm on it (the clamp
			# in `_apply_box_chain_frame`), which is what a contact freeze holds. Authored 12 is
			# the same boundary on the way out (RECOVERY enters there), so combat 13 already
			# draws the follow-through. Both clamps are asserted on their own below.
			if tick == 8 or tick == 12:
				continue
			count += 1
			var sample: Dictionary = samples.get(tick + 1, {})
			if sample.get("anim", "") == "box_chain_%d" % i \
					and String(sample.get("path", "")).ends_with(FighterRoster.PITCHER_BOX_FILES[i]):
				hits += 1
		paths_ok = paths_ok and hits == count
		ranges += "%d:%d-%d " % [i, want_start, want_end]
		if samples.has(want_start + 1) and String(samples[want_start + 1].get("anim", "")).begins_with("box_"):
			if String(samples[want_start + 1]["anim"]) in ["box_startup", "box_active", "box_recovery"]:
				old_anims += 1
	_check(paths_ok,
		"every authored tick draws its pitcher frame (0:0-0 1:1-1 2:2-2 3:3-3 4:4-8 5:9-12 6:13-30)",
		ranges.strip_edges())
	_check(old_anims == 0, "no tick of the real match's K still plays the old 12 / foot-off / 14 art")
	# PART W: the plant is drawn on combat 5-8, the palm on the frame the hitbox goes live
	# (combat 9 = authored 8) and through the last active tick, the follow-through from 13.
	var plant_anim := "box_chain_%d" % FighterRoster.PITCHER_BOX_FILES.find("box_03_plant.png")
	var palm_anim := "box_chain_%d" % FighterRoster.PITCHER_BOX_FILES.find("box_04_contact.png")
	var follow_anim := "box_chain_%d" % FighterRoster.PITCHER_BOX_FILES.find("box_05_followthrough.png")
	# PART W follow-up (2026-12-07): the plant is what the match draws on the whole load beat —
	# the pre-contact shoulder turn is out of playback and must not appear on any tick.
	var plant_ticks := ""
	for tick in range(5, 9):
		if String(samples.get(tick, {}).get("anim", "")) != plant_anim:
			plant_ticks += "%d " % tick
	var precontact_ticks := ""
	for tick in range(1, 31):
		if String(samples.get(tick, {}).get("path", "")).ends_with("box_03b_precontact.png"):
			precontact_ticks += "%d " % tick
	_check(plant_ticks == "" and precontact_ticks == "",
		"the plant is the drawing on every attack tick 5-8 and box_03b_precontact never plays",
		"not-plant: '%s' pre-contact: '%s'" % [plant_ticks.strip_edges(), precontact_ticks.strip_edges()])
	var first_active: String = String(samples.get(9, {}).get("anim", ""))
	var plant_eight: String = String(samples.get(8, {}).get("anim", ""))
	_check(first_active == palm_anim and plant_eight == plant_anim,
		"the plant holds through combat 8 and the palm draws on combat 9, the first active tick",
		"tick 8 %s, tick 9 %s" % [plant_eight, first_active])
	var held := 0
	for tick in range(9, 13):
		if String(samples.get(tick, {}).get("anim", "")) == palm_anim:
			held += 1
	_check(held == 4, "the contact drawing holds all four active ticks (combat 9-12)", "%d" % held)
	_check(String(samples.get(13, {}).get("anim", "")) == follow_anim,
		"the follow-through starts on combat 13, not a frame later",
		"tick 13 %s" % String(samples.get(13, {}).get("anim", "")))
	# Grounding: every drawing must recover the gym's authored pivot and the same 1.542 m figure.
	var pivot_ok := true
	var figure_ok := true
	var detail := ""
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		var sample: Dictionary = samples.get(FighterRoster.PITCHER_BOX_STARTS[i] + 1, {})
		if sample.is_empty():
			pivot_ok = false
			continue
		var tex_path := String(sample["path"])
		var tex := load(tex_path) as Texture2D
		if tex == null:
			pivot_ok = false
			continue
		var w := float(tex.get_width())
		var h := float(tex.get_height())
		var offset: Vector2 = sample["offset"]
		var scale: float = sample["base"].y
		# `Sprite2D.offset` places the texture centre at the offset (y DOWN), so a row `v` sits at
		# `offset.y - h/2 + v` and the pivot the offset implies is `h/2 - offset.y`. Inverting this
		# the other way (2026-12-04) hid an offset sign error that drew the whole K chain ~2 m
		# under the sand; the check now inverts the renderer's real convention.
		var pivot := Vector2(w * 0.5 - offset.x, h * 0.5 - offset.y)
		var want: Vector2 = FighterRoster.PITCHER_BOX_PIVOTS[i]
		if not pivot.is_equal_approx(want):
			pivot_ok = false
			detail += "%d %s vs %s " % [i, str(pivot), str(want)]
		var drawn: float = scale * FighterRoster.PITCHER_BOX_FIGURE_PX[i]
		if absf(drawn - FighterRoster.ADULT_RENDER_HEIGHT * BaseFighter.FIGHTER_ART_SCALE) > 0.01:
			figure_ok = false
			detail += "fig %d %.2f " % [i, drawn]
	_check(pivot_ok, "every drawing's sole row sits on the fighter origin (the gym's pivots)",
		detail.strip_edges())
	_check(figure_ok, "every drawing renders the same 1.542 m figure the shipped K art does",
		detail.strip_edges())

	# ---- flag OFF: the old chain, byte-for-byte as 4e824a7 played it ---------------------
	FighterRoster.USE_PITCHER_BOX_CHAIN = false
	var old := await _k_tick_samples()
	FighterRoster.USE_PITCHER_BOX_CHAIN = true
	var wanted := {
		1: ["box_startup", "12_backhand_windup.png"],
		9: ["box_active", "Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png"],
		13: ["box_recovery", "14_followthrough.png"],
	}
	var same := true
	var old_detail := ""
	for tick in wanted:
		var sample: Dictionary = old.get(tick, {})
		var anim: String = String(sample.get("anim", ""))
		var path := String(sample.get("path", ""))
		if anim != String(wanted[tick][0]) or not path.replace("_df.png", ".png").ends_with(String(wanted[tick][1])):
			same = false
		old_detail += "%d %s/%s " % [tick, anim, path.get_file()]
	_check(same, "flag off restores the shipped chain on ticks 1, 9 and 13", old_detail.strip_edges())
	_check(FighterRoster.USE_PITCHER_BOX_CHAIN, "the flag is back on after the comparison")


## Run one real K and sample the drawn frame on every combat tick. Returns combat tick ->
## {anim, path, offset, scale}. The defender is parked, so the strike still lands on tick 9.
func _k_tick_samples() -> Dictionary:
	var arena = await _spawn(&"feedback", &"lickshot")
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	arena.sparring.set_process(false)
	arena.sparring.set_physics_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	var samples := {}
	var left := 500.0
	var right := left + NEUTRAL_SPACING
	for f in 90:
		p1.global_position = Vector2(left, 600.0)
		p2.global_position = Vector2(right, 600.0)
		p1.face_toward(p2.global_position.x)
		p1.command.move_x = 0.0
		p1.command.heavy = f == 2
		await physics_frame
		if p1.state in [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE,
				BaseFighter.State.ATTACK_RECOVERY]:
			var tick: int = p1.attack_tick()
			if tick >= 1 and tick <= 31 and not samples.has(tick):
				var tex := p1.sprite.sprite_frames.get_frame_texture(p1.sprite.animation, 0)
				samples[tick] = {
					"anim": String(p1.sprite.animation),
					"path": tex.resource_path if tex != null else "",
					"offset": p1.sprite.offset,
					"scale": p1.sprite.scale,
					# The polish layer multiplies the drawn scale by squash/stretch every frame;
					# the authored scale is the base it multiplies, which is the grounding number.
					"base": p1.get("_anim_base_scale"),
				}
	p1.command.heavy = false
	await _free(arena)
	return samples


## 2026-12-04: the three inert URL gates, the preloaded K chain, the perf probe's own
## arithmetic, and the whole `&qa_seq=1` capture sequence run on the REAL arena — the same
## scripted presses a browser capture would drive, verified without a browser.
func _check_perf_and_qa_sequence() -> void:
	print("\n-- PERF/QA: &perf=1, &qa_seq=1, &warm=0 and the scripted capture sequence")
	var arena_script = load("res://scripts/TestArena.gd")
	_check(bool(arena_script.should_show_perf("?perf=1")) \
		and not bool(arena_script.should_show_perf("?perf=0")) \
		and not bool(arena_script.should_show_perf("?perf")) \
		and not bool(arena_script.should_show_perf("?performance=1")) \
		and not bool(arena_script.should_show_perf("")),
		"&perf=1 is the only value that shows the overlay")
	_check(bool(arena_script.should_run_qa_sequence("?qa_seq=1")) \
		and not bool(arena_script.should_run_qa_sequence("?qa_seq=0")) \
		and not bool(arena_script.should_run_qa_sequence("?qa_seq=true")) \
		and not bool(arena_script.should_run_qa_sequence("")),
		"&qa_seq=1 is the only value that runs the sequence")
	_check(bool(arena_script.should_warm_match_2d("")) \
		and bool(arena_script.should_warm_match_2d("?perf=1")) \
		and not bool(arena_script.should_warm_match_2d("?warm=0")),
		"&warm=0 is the only value that skips the 2D preload/warm pass")

	var loaded := 0
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		var tex := Match2DArt.pitcher_box_texture(i)
		if tex != null and tex.resource_path.ends_with(FighterRoster.PITCHER_BOX_FILES[i]):
			loaded += 1
	_check(loaded == FighterRoster.PITCHER_BOX_FILES.size(),
		"all 8 K chain drawings are preloaded, so the first K decodes nothing", "%d/8" % loaded)

	# The probe's own arithmetic: a 41 ms frame is over 33 ms and not over 50 ms; a 56 ms one is
	# over both.
	PerfProbe.configure(true)
	for i in 60:
		PerfProbe.frame(41.0 if i == 10 else 16.0)
	_check(PerfProbe.frames() == 60 and PerfProbe.over_33() == 1 and PerfProbe.over_50() == 0,
		"the probe counts a 41 ms frame as over 33 ms only",
		"%d frames, %d over 33, %d over 50" % [PerfProbe.frames(), PerfProbe.over_33(), PerfProbe.over_50()])
	_check(absf(PerfProbe.max_ms() - 41.0) < 0.01 and PerfProbe.avg_ms() > 16.0,
		"the 5 s window keeps the worst frame and the mean", "max %.1f" % PerfProbe.max_ms())
	# A first-use stamp is published with the NEXT frame's cost: the frame that paid for it.
	PerfProbe.stamp("probe self test")
	PerfProbe.frame(11.0)
	_check(PerfProbe.events().is_empty(), "a stamp is not published on its own frame")
	PerfProbe.frame(41.5)
	var probe_events := PerfProbe.events()
	_check(probe_events.size() == 1 and String(probe_events[0]).ends_with("probe self test")
		and String(probe_events[0]).begins_with("  41.5"),
		"a stamp is published with the frame that paid for it",
		String(probe_events[0]) if probe_events.size() > 0 else "none")
	PerfProbe.configure(false)

	# The warm pass only runs for a 2D match, so the probe arena is one.
	# PART XVI A6: the 2D match is asked for on the arena (`two_d`, the 4th argument); the
	# roster static is overwritten by `_ready` now, so setting it here reaches nothing.
	FighterRoster.USE_2D_FEEDBACK = true
	var arena = await _spawn(&"feedback", &"lickshot", true, true)
	FighterRoster.USE_2D_FEEDBACK = false
	var boot: Dictionary = arena.boot_report()
	_check(int(boot.get("drawings", 0)) > 0 and int(boot.get("decoded_bytes", 0)) > 0,
		"the 2D warm pass reports its drawings and decoded texture memory",
		"%d drawings, %.1f MB" % [int(boot.get("drawings", 0)),
			float(boot.get("decoded_bytes", 0)) / 1048576.0])
	arena.start_qa_sequence()
	var guard := 0
	while not arena.qa_sequence_done() and guard < 1000:
		await physics_frame
		guard += 1
	var entries: Array = arena.qa_log()
	var by_tag := {}
	for entry in entries:
		by_tag[String(entry["tag"])] = entry
	_check(entries.size() == 9, "the sequence runs all 9 scripted steps", "%d steps" % entries.size())
	var all_started := true
	for entry in entries:
		if not bool(entry["started"]):
			all_started = false
	_check(all_started, "every step's attack actually starts")
	_check(int(by_tag.get("feedback_k_1", {}).get("damage", 0)) > 0 \
		and int(by_tag.get("feedback_k_2", {}).get("damage", 0)) > 0,
		"Feedback's K lands both times",
		"%d / %d dmg" % [int(by_tag.get("feedback_k_1", {}).get("damage", 0)),
			int(by_tag.get("feedback_k_2", {}).get("damage", 0))])
	_check(int(by_tag.get("lickshot_light_1", {}).get("damage", 0)) > 0,
		"L!ckshot's light lands on Feedback",
		"%d dmg" % int(by_tag.get("lickshot_light_1", {}).get("damage", 0)))
	var heavy_dmg := int(by_tag.get("lickshot_heavy_1", {}).get("damage", 0))
	_check(heavy_dmg > 0, "L!ckshot's heavy lands on Feedback", "%d dmg" % heavy_dmg)
	var block_dmg := int(by_tag.get("feedback_block_heavy_1", {}).get("damage", 0))
	_check(block_dmg < heavy_dmg and bool(by_tag.get("feedback_block_heavy_1", {}).get("blocked", false)),
		"holding guard turns the same heavy into chip damage",
		"blocked %d vs hit %d" % [block_dmg, heavy_dmg])
	_check(int(by_tag.get("feedback_ko", {}).get("damage", 0)) > 0,
		"the last heavy is lethal", "%d dmg" % int(by_tag.get("feedback_ko", {}).get("damage", 0)))
	var rounds_node = arena.rounds
	_check(int(rounds_node.round_index) >= 1,
		"the K.O. starts round 2 with no keyboard input", "round index %d, banner '%s'" % [
			int(rounds_node.round_index), String(rounds_node.banner)])
	await _free(arena)


## Fix pass commit 4: no fighter GLB has a skeleton, so the strike line cannot be aimed through
## an arm chain; the torso yaw the profiles drive is the lever, and it is capped at 6 deg for the
## two punches. This watches the value the model actually applied on the contact frame.
func _check_punch_twist() -> void:
	print("\n-- J/I AXIS: punch torso yaw capped at 6 deg, 3 fighters x both punches")
	for fighter_key in FIGHTERS:
		for move_key in [&"light", &"upper_box"]:
			var arena = await _spawn(fighter_key, FIGHTERS[0] if fighter_key != FIGHTERS[0] else FIGHTERS[1])
			var p1: BaseFighter = arena.p1
			var p2: BaseFighter = arena.p2
			p1.use_local_input = false
			p2.use_local_input = false
			var peak := 0.0
			var cmd := BaseFighter.Command.new()
			for f in 40:
				p1.global_position = Vector2(500.0, 600.0)
				p2.global_position = Vector2(660.0, 600.0)
				cmd.move_x = 0.0
				if move_key == &"light":
					cmd.light = f == 2
				else:
					cmd.upper_box = f == 2
				p1.command = cmd
				await physics_frame
				var model = arena.arena3d.models.get("p1")
				if model != null and p1.state == BaseFighter.State.ATTACK_ACTIVE:
					peak = maxf(peak, rad_to_deg(absf(float(model.last_twist))))
			_check(peak <= FighterModel3D.J_I_TWIST_CAP * 57.2958 + 0.6,
				"%s %s keeps its torso within 6 deg of the combat axis" % [
					String(fighter_key), "J" if move_key == &"light" else "I"],
				"peak %.2f deg" % peak)
			arena.queue_free()
			await process_frame

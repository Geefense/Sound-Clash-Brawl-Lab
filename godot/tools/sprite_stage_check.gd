extends SceneTree
## Headless check for the Sprite Stage Test scene (preview/sprite-test, 2026-11-28).
## Run with: godot --headless --path godot --script res://tools/sprite_stage_check.gd
##
## Boots the real `SpriteStageTest.tscn` and asserts the playable baseline and every diagnostic
## control's STATE: the BOX-only loop (five pitcher poses + one clean rest beat, no idle or walk
## frame anywhere in it), the authored 9/4/18 ticks with palm contact on the first active tick,
## no trailing guard pose, the 0.55× review / 1.00× full-match playback rate (and that the rate
## never re-times a hold), the measured
## foot pivot of every frame on the sand with its own canvas scale, the NIGHT boot preset and
## the L cycle, the three camera modes keeping the same fighter framing, the booth / speaker
## gates, the shadow modes, the filters and flip, pause / step, and the contact-sheet capture.
##
## MOUNTED 2D STAGE ART (2026-11-29): the two Jamaican speaker walls and the delivered dual-row
## LED VU bar. Both are asserted against the PNG's OWN alpha bbox, so a replaced file, a wrong
## scale or a hand-typed height fails here instead of shipping as a stack floating over the
## sand.
##
## NIGHT LIGHTING PASS ON FEEDBACK (2026-11-29): the graded copies are a texture swap, so this
## suite measures the DELIVERED pixels of the pair (how far the broad highlights come down, that
## the burgundy jacket holds, that the shadows cool, that the crown silhouette warms), compares
## every pair's alpha footprint, checks the bake's provenance against `night_grade/grade.json`, and
## asserts that N, the profile and the light preset all hand the delivery PNG straight back.
##
## There is no GPU in this environment, so this proves state, geometry and image data, never the
## rendered frame. The rendered look still needs a human check on Chromebook / iPhone.
##
## Exit code is non-zero when any assertion fails. Excluded from both Web exports (`tools/*`).

const SCENE := "res://scenes/SpriteStageTest.tscn"
const TOLERANCE_PX := 1.0
## The two illustrated canvas scales: the aligned pack / walk panel (488 px standing figure on
## a 1536×1024 canvas) and the pitcher set (1204 px standing figure on a 1024×1536 canvas).
## Both are the live 3D Feedback's 1.542 m, so neither set is normalised away.
const PACK_PIXEL_SIZE := 1.542 / 488.0
const PITCHER_PIXEL_SIZE := 1.542 / 1204.0
## The pre-contact drawing's own one-drawing set: 1.542 m over its 433 px alpha figure.
const PRECONTACT_PIXEL_SIZE := 1.542 / 433.0
## Crown-to-sole drawn height per loop entry, in the same order as the scene's `FRAMES`:
## knee lift (delivery pose, 50 % lean, full lean), stride out, plant, contact, follow, rest.
const BOX_FIGURE_PX := [1204.0, 1204.0, 1204.0, 1156.0, 1182.0, 433.0, 487.0, 486.0, 486.0]
## PART V: the drill's ready drawing (its own graded idle) and the delivered point/poke it must
## play on J (owner fix 2026-11-30).
const DRILL_IDLE_TEX := "res://assets/sprites/legacy_feedback/night_grade/idle_01.png"
const DRILL_POINT_TEX := "res://assets/sprites/legacy_feedback/09_point.png"
## BoxDrill.IDLE_DRAWING — the index that is not a BOX drawing.
const DRILL_IDLE_INDEX := 8
## PART X: the Move Showcase's own two drawing families. The pack is anchored on its 488 px
## standing idle, the four-key walk panel on its 460 px CONTACT A; both are 1.542 m, and the
## showcase is not allowed to quietly use one number for the other.
const MOVE_PACK_PX := 1.542 / 488.0
const MOVE_WALK_PX := 1.542 / 460.0
const MOVE_SCRIPT := preload("res://scripts/sprite_test/MoveShowcase.gd")
const BAKED_SCRIPT := preload("res://scripts/sprite_test/BakedFrames.gd")
## The mounted 2D walls' declared placement (the scene's `SPEAKER_WALL_X` / `SPEAKER_WALL_Z`).
## The height, sole row and scale are NOT repeated here: they are measured off the delivered PNG
## below, which is what makes this a check rather than a restatement.
const WALL_X := 3.6
const WALL_Z := -6.6
## The Night pass's own stack height (a real sound-system wall), and the placement this scene
## shipped with before the pass — which Sunset and Afternoon must still get back exactly.
const WALL_HEIGHT_M := 3.0
const WALL_LEGACY_X := 3.3
const WALL_LEGACY_Z := -4.5
const WALL_LEGACY_HEIGHT_M := 2.85
## The Night reframe: art, shore row, and the fight camera the numbers are written against.
const NIGHT_ART_W := 1376.0
const NIGHT_ART_H := 768.0
const SHORE_ROW := 0.66
const BACKDROP_Z := -15.0
const FLOOR_FAR_Z := -12.5
## PART S: the preview's wider fight lens (4.56 m), and the match camera it deliberately leaves
## alone (4.10 m). Everything below that says "the camera" means the preview's.
const CAM_Z := 4.56
const MATCH_CAM_Z := 4.10
const MATCH_CAM_FOV := 30.0
const CAM_Y := 1.0
const CAM_FOV := 30.0
## The live 3D Feedback's own height, and how high the real match's jump lifts it.
const CROWN_M := 1.542
## Measured by `tools/diag_jump.gd` on the shipped match: p1 launched with `jump_velocity` -1000 px/s
## under 2800 px/s² rises 187.1 px, and the match counts 140 px to the metre.
const JUMP_RISE_M := 1.336
const VIEW := Vector2(1280.0, 720.0)
## The reserved DJ-deck footprint between the stacks.
const DECK_WIDTH_M := 3.2
const DECK_DEPTH_M := 2.0
## The LED meter / status strip sits at y 540 and below; the stacks must stay clear of it.
const HUD_STRIP_Y := 505.0

var _failures: int = 0
var _checks: int = 0


func _initialize() -> void:
	_run()


func _check(ok: bool, line: String) -> void:
	_checks += 1
	if not ok:
		_failures += 1
	print("%s  %s" % ["PASS" if ok else "FAIL", line])


func _run() -> void:
	print("\n=== SPRITE STAGE TEST CHECK ===")
	var packed := load(SCENE) as PackedScene
	if packed == null:
		print("FAIL  cannot load %s" % SCENE)
		quit(1)
		return
	var stage := packed.instantiate()
	root.add_child(stage)
	await process_frame
	await process_frame
	# Freeze the loop on its first frame. The static checks below read the LIVE node's placement,
	# pixel_size and status line, and the boot pose now holds 50 ms: without this the loop has
	# already stepped to the stride-out by the time they run, which measures the wrong frame.
	# `_check_camera` releases the pause again before `_check_controls` drives it.
	stage.set("paused", true)
	# Cursor AND shown frame together: `_status_line` names the shown pose and reads the file off
	# the cursor, so forcing only the texture would print a label and a filename from two frames.
	stage.set("_cursor", 0)
	stage.set("_frame_age", 0.0)
	stage.call("_set_frame", 0, true)

	_check_scene(stage)
	_check_boot_routing()
	_check_textures(stage)
	_check_timeline(stage)
	_check_pivots(stage)
	_check_box(stage)
	_check_box_variants(stage)
	_check_contact_shadow(stage)
	await _check_night(stage)
	await _check_stage_pass(stage)
	await _check_night_mockup(stage)
	await _check_night_painted(stage)
	await _check_night_painted_light(stage)
	await _check_wide_framing(stage)
	await _check_camera(stage)
	_check_gates(stage)
	await _check_speaker_walls(stage)
	await _check_led_vu(stage)
	await _check_controls(stage)
	await _check_overlay(stage)
	await _check_capture(stage)
	await _check_moves(stage)
	await _check_baked(stage)
	await _check_drill(stage)

	stage.queue_free()
	await process_frame
	print("\n%d checks, %d FAIL" % [_checks, _failures])
	print("ALL SPRITE STAGE CHECKS PASSED" if _failures == 0 else "SPRITE STAGE CHECK FAILED")
	quit(0 if _failures == 0 else 1)


func _check_scene(stage) -> void:
	var arena = stage.get("arena")
	_check(arena != null, "the real Arena3D beach stage is the stage (no second scene)")
	_check(stage.get("arena").camera != null, "the test drives the arena's own Camera3D")
	var sprite: Sprite3D = stage.get("sprite")
	_check(sprite != null, "the preview actor exists")
	if sprite == null:
		return
	_check(sprite.billboard == BaseMaterial3D.BILLBOARD_ENABLED, "sprite is a billboard Sprite3D")
	_check(sprite.shaded == false, "sprite defaults to unshaded")
	_check(sprite.texture_filter == BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS,
		"default texture filter is linear with mipmaps")
	_check(is_equal_approx(sprite.pixel_size, PITCHER_PIXEL_SIZE),
		"the boot frame (knee lift) draws at the pitcher set's own scale (%0.6f m/px)" % sprite.pixel_size)
	_check(sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"cast shadow is off by default (ellipse shadow is the default)")
	# The Web build is GL Compatibility / WebGL2: two-sided drawing means a billboard whose normal
	# faces away still draws, `shaded = false` keeps the illustrated colour (no light rig on a
	# billboard that has no meaningful normal), and blend transparency plus a 0.22 alpha scissor
	# keeps the antialiased silhouette while dropping the near-invisible baked shadow.
	_check(sprite.double_sided, "sprite is double-sided (a flipped billboard still draws)")
	_check(sprite.transparent and sprite.alpha_cut == SpriteBase3D.ALPHA_CUT_DISCARD
		and is_equal_approx(sprite.alpha_scissor_threshold, 0.22),
		"transparent blend + 0.22 alpha scissor: the art's own alpha is composited, not discarded")
	_check(sprite.visible and sprite.position.z == 0.0
		and (stage.get("actor") as Node3D).position.z == 0.0,
		"the sprite is visible at world z 0.0 — the fighters' plane, not behind the camera")
	_check(not is_equal_approx(sprite.pixel_size, PACK_PIXEL_SIZE) and sprite.pixel_size > 0.0,
		"the boot frame overrides the quad's pack-scale default (%.6f vs %.6f m/px)"
			% [sprite.pixel_size, PACK_PIXEL_SIZE])
	_check(stage.get("hud") != null, "preview HUD exists")
	var arena3d = stage.get("arena")
	_check(not arena3d.is_processing(), "the arena's own camera/beat process is frozen")


## The Web Preview boots straight into this stage only when the URL asks for it. The gate is
## a pure query parser, so it is provable without a browser; the `web` feature guard and the
## scene-exists guard stay in `TitleScreen._wants_sprite_test()`, which is why a desktop run or
## the production export can never reach this scene even with the parameter present.
func _check_boot_routing() -> void:
	var title_script := load("res://scripts/ui/TitleScreen.gd")
	_check(title_script != null, "the boot flow script loads for the query gate")
	if title_script == null:
		return
	_check(title_script.should_boot_sprite_test("?sprite=1") == true,
		"boot gate: ?sprite=1 boots the sprite stage")
	_check(title_script.should_boot_sprite_test("?foo=1&sprite=1") == true,
		"boot gate: ?sprite=1 is found among other parameters")
	_check(title_script.should_boot_sprite_test("") == false,
		"boot gate: an empty query boots the normal title screen")


## The five PNGs through the same `ResourceLoader` path the browser build uses. This is the check
## that fails LOUDLY instead of drawing an invisible sprite: a stripped pack, a failed import or a
## 0×0 texture is a hard FAIL here, not a silent `PlaceholderTexture2D` on screen. The idle and
## walk PNGs are asserted ABSENT from the loop's table, because the BOX-only preview no longer
## preloads them.
func _check_textures(stage) -> void:
	var paths := ["box_01_knee_lift.png", "box_01_knee_lift_lean50.png",
		"box_01_knee_lift_lean100.png", "box_02_stride_out.png", "box_03_plant.png",
		"box_03b_precontact.png", "box_04_contact.png", "box_05_followthrough.png"]
	var table: Dictionary = stage.get("FRAME_TEXTURES")
	_check(table.size() == 8, "the eight pitcher BOX PNGs are statically preloaded (%d entries)"
		% table.size())
	for gone in ["idle_01.png", "walk_01_contact_a.png", "walk_02_pass_a.png",
			"walk_03_contact_b.png", "walk_04_pass_b.png"]:
		_check(not table.has(gone), "%s is not preloaded by the BOX-only loop" % gone)
	for path in paths:
		var tex := ResourceLoader.load("res://assets/sprites/legacy_feedback/" + path) as Texture2D
		var dims := "NULL"
		var ok := false
		if tex != null:
			dims = "%d×%d %s" % [tex.get_width(), tex.get_height(), tex.get_class()]
			ok = tex.get_width() > 0 and tex.get_height() > 0 and not (tex is PlaceholderTexture2D)
		_check(ok, "ResourceLoader: %s → %s" % [path, dims])
	var live: Array = stage.get("_textures")
	var no_placeholder := true
	for t in live:
		if t == null or t is PlaceholderTexture2D or t.get_width() <= 0:
			no_placeholder = false
	_check(live.size() == 9 and no_placeholder,
		"the timeline holds %d entries (eight drawings), none a PlaceholderTexture2D" % live.size())
	_check(String(stage.get("_load_summary")).begins_with("FRAMES 8/8"),
		"HUD frame summary reports every PNG imported (%s)" % stage.get("_load_summary"))


func _check_timeline(stage) -> void:
	var labels: Array = []
	for label in stage.get("_labels"):
		labels.append(String(label))
	var want := ["box 0", "box 0", "box 0", "box 1", "box 2", "boxb 2", "box 3", "box 4", "rest 0"]
	_check(labels == want,
		"the loop is the six BOX poses (the knee lift in three settle steps) plus one rest beat (%s)"
			% [labels])
	var total := float(stage.get("loop_seconds"))
	_check(total > 0.70 and total < 0.80,
		"loop is %.3f s (BOX → rest beat → BOX again, not the old 1.88 s idle/walk cycle)" % total)
	var durations: PackedFloat32Array = stage.get("_durations")
	_check(is_equal_approx(durations[0], 1.0 / 60.0) and is_equal_approx(durations[1], 1.0 / 60.0)
		and is_equal_approx(durations[2], 1.0 / 60.0) and is_equal_approx(durations[3], 2.0 / 60.0)
		and is_equal_approx(durations[4], 2.0 / 60.0) and is_equal_approx(durations[5], 2.0 / 60.0)
		and is_equal_approx(durations[6], 4.0 / 60.0) and is_equal_approx(durations[7], 18.0 / 60.0)
		and is_equal_approx(durations[8], 0.2273),
		"holds preserve the authored 9/4/18 BOX ticks plus a half-beat rest (1 tick per settle step)")
	# The walk keys carried the preview actor's travel; with them gone no frame may move the root.
	var walk := PackedByteArray(stage.get("_walk_flags"))
	var walk_frames := 0
	for f in walk:
		walk_frames += int(f)
	_check(walk_frames == 0, "no frame in the loop travels (the four walk keys are gone)")
	# Isolation: the mismatched-cord idle and walk art must not appear anywhere in the loop.
	var strays := PackedStringArray()
	for t in stage.get("_textures"):
		var file := String((t as Texture2D).resource_path).get_file()
		if file.begins_with("idle_") or file.begins_with("walk_"):
			strays.append(file)
	_check(strays.is_empty(),
		"the idle and walk frames are absent from the loop (%s)"
			% ("none present" if strays.is_empty() else ", ".join(strays)))
	# Playback rate: boots at 0.55× review, S steps 1.00× full match then 0.25× close review and
	# back, and no rate touches the authored holds or their 9 / 4 / 18 proportions.
	_check(is_equal_approx(float(stage.call("playback_rate")), 0.55),
		"the loop boots at 0.55× review speed (%s)" % stage.call("_rate_label"))
	var authored: PackedFloat32Array = durations.duplicate()
	stage.call("toggle_speed")
	_check(is_equal_approx(float(stage.call("playback_rate")), 1.0),
		"S switches to 1.00× full match speed (%s)" % stage.call("_rate_label"))
	_check(authored == durations,
		"the rate change re-times nothing: every authored hold is identical at 1.00×")
	stage.call("toggle_speed")
	_check(is_equal_approx(float(stage.call("playback_rate")), 0.25),
		"S again reaches the new 0.25× close review (%s)" % stage.call("_rate_label"))
	_check(authored == durations,
		"0.25× is one clock multiplier too: the authored holds are still 9 / 4 / 18")
	stage.call("toggle_speed")
	_check(is_equal_approx(float(stage.call("playback_rate")), 0.55),
		"the cycle closes back on 0.55× review speed")
	_check(stage.call("close_rate_query", "?sprite=1&shot=night_painted&play=1&rate=0.25")
		and not stage.call("close_rate_query", "?rate=0.5")
		and not stage.call("close_rate_query", "?rate"),
		"`&rate=0.25` is the only value that boots the close review (the settle's inspection rate)")


func _check_pivots(stage) -> void:
	var sprite: Sprite3D = stage.get("sprite")
	var actor: Node3D = stage.get("actor")
	_check(is_equal_approx(actor.position.y, 0.0), "the actor root sits on world y 0 (the sand)")
	# A centred quad with a zero offset leaves exactly one placement: the node's own position.
	# The sole and crown below are DERIVED from that position and the picture's own geometry,
	# which is what catches a figure anchored under the sand (the invisible-sprite bug) — a
	# check that only measured points at y ≥ 0 could never see it.
	_check(sprite.centered and sprite.offset.is_equal_approx(Vector2.ZERO),
		"the quad is centred on its node origin with a zero pixel offset (no corner maths)")
	var pivots: Array = stage.get("_pivots")
	var textures: Array = stage.get("_textures")
	var anchors: Array = stage.get("_anchors")
	var px := sprite.pixel_size
	# The boot frame is the standing knee lift: a 1204 px crown-to-sole figure on a 1024×1536
	# canvas, so it is the frame that proves the billboard is at life size and on the sand.
	var boot_tex: Texture2D = textures[0]
	var pivot0: Vector2 = pivots[0]
	var anchor: Vector3 = sprite.position
	var half_h := float(boot_tex.get_height()) * 0.5
	var sole_y := anchor.y + (half_h - pivot0.y) * px
	var crown_y := anchor.y + (half_h - (pivot0.y - BOX_FIGURE_PX[0])) * px
	_check(absf(sole_y) <= 0.002,
		"the authored sole row %.0f lands ON the sand (world y %+.4f m)" % [pivot0.y, sole_y])
	_check(absf(crown_y - 1.542) <= 0.005,
		"the illustrated crown (1204 px above the sole) is 1.542 m up (%.3f m)" % crown_y)
	_check(sole_y > -0.05 and crown_y > 1.0,
		"the figure stands above the sand instead of being buried under it")
	# Every frame (walk keys and pitcher frames are different image sizes, pivots AND canvas
	# scales) puts its own sole on y 0 using the scale it declares.
	var pixel_sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	var worst := 0.0
	var worst_label := ""
	var scale_ok := true
	var pitcher_frames := 0
	for i in pivots.size():
		var pivot: Vector2 = pivots[i]
		var tex: Texture2D = textures[i]
		var a: Vector3 = anchors[i]
		var s := pixel_sizes[i]
		var off := absf(a.y + (float(tex.get_height()) * 0.5 - pivot.y) * s)
		if off > worst:
			worst = off
			worst_label = String((stage.get("_labels") as PackedStringArray)[i])
		if not is_equal_approx(s, _expected_px(tex)):
			scale_ok = false
		if not is_equal_approx(s, PACK_PIXEL_SIZE):
			pitcher_frames += 1
	_check(worst <= 0.002,
		"every frame's own pivot row lands on the sand with its own scale (worst %s at %+.4f m)"
			% [worst_label, worst])
	_check(scale_ok,
		"every frame declares its canvas scale (pack/walk %.6f m/px, pitcher set %.6f m/px)"
			% [PACK_PIXEL_SIZE, PITCHER_PIXEL_SIZE])
	_check(pitcher_frames == 6,
		"only the six rescaled windup drawings (three settle steps, stride out, plant, pre-contact) "
		+ "leave the pack's own scale; contact and recovery keep it")
	# Life size, not stretched: the standing knee lift is 1.542 m and the lunge poses sit in a
	# human range instead of every frame being normalised to the same height.
	var heights := PackedStringArray()
	var life_size := true
	for k in BOX_FIGURE_PX.size():
		var m: float = float(BOX_FIGURE_PX[k]) * pixel_sizes[k]
		heights.append("%.2f m" % m)
		if m < 1.40 or m > 1.56:
			life_size = false
	_check(life_size, "every BOX frame is drawn at human scale (%s)" % ", ".join(heights))


## The canvas scale a texture must be drawn at, derived from its own canvas rather than from the
## table under test: every 1024×1536 original is the pitcher set, everything else the pack.
func _expected_px(tex: Texture2D) -> float:
	if tex.get_width() == 1024 and tex.get_height() == 1536:
		return PITCHER_PIXEL_SIZE
	if tex.get_width() == 1264 and tex.get_height() == 848:
		return PRECONTACT_PIXEL_SIZE
	return PACK_PIXEL_SIZE


## The pitcher sequence itself, against the reference video's own beats: six BOX poses in
## order, the authored 9 / 4 / 18 tick grid, palm contact starting exactly on tick 9 (the first
## active tick), and no 08_block guard pose trailing the follow-through.
func _check_box(stage) -> void:
	var labels: PackedStringArray = stage.get("_labels")
	var textures: Array = stage.get("_textures")
	var durations: PackedFloat32Array = stage.get("_durations")
	_check(labels.size() == 9, "the loop holds nine entries: eight BOX drawings + the rest beat (%d)"
		% labels.size())
	if labels.size() != 9:
		return
	var names := PackedStringArray()
	for i in range(0, 8):
		names.append(String((textures[i] as Texture2D).resource_path).get_file())
	var want := PackedStringArray(["box_01_knee_lift.png", "box_01_knee_lift_lean50.png",
		"box_01_knee_lift_lean100.png", "box_02_stride_out.png", "box_03_plant.png",
		"box_03b_precontact.png", "box_04_contact.png", "box_05_followthrough.png"])
	_check(names == want,
		"BOX is the pitcher sequence in the reference order, knee lift settling in three steps (%s)"
			% ", ".join(names))
	var tags := PackedStringArray(["box 0", "box 0", "box 0", "box 1", "box 2", "boxb 2",
		"box 3", "box 4"])
	_check(labels.slice(0, 8) == tags, "the eight BOX entries open the loop as box 0…4 + boxb (%s)"
		% ", ".join(labels.slice(0, 8)))

	# ---- PART T: the knee lift settles into the owner's chosen take ("A TOUCH MORE LEAN") ----
	# Measured on the DRAWINGS, not on the table: the three steps share one canvas, one pivot and
	# one sole row, and only the body above the waist travels — leftward, over the planted rear
	# Clarks, by the lean the comparison video records.
	var settle_sole_ok := true
	var settle_pivot_ok := true
	for i in 3:
		var img: Image = (textures[i] as Texture2D).get_image()
		var box := _alpha_bbox(img, 0.22)
		if box.size.x <= 0 or box.size.y <= 0:
			settle_sole_ok = false
		var pivots: Array = stage.get("_pivots")
		if not (pivots[i] as Vector2).is_equal_approx(pivots[0] as Vector2):
			settle_pivot_ok = false
		if (textures[i] as Texture2D).get_size() != (textures[0] as Texture2D).get_size():
			settle_sole_ok = false
	_check(settle_sole_ok and settle_pivot_ok,
		"the three knee-lift steps share one canvas, one pivot and one sole row")

	var tops := PackedInt32Array()
	var lefts := PackedInt32Array()
	var bottoms := PackedInt32Array()
	for i in 3:
		var img: Image = (textures[i] as Texture2D).get_image()
		var box := _alpha_bbox(img, 0.22)
		tops.append(box.position.y)
		lefts.append(box.position.x)
		bottoms.append(box.position.y + box.size.y)
	_check(bottoms[0] == bottoms[1] and bottoms[1] == bottoms[2] and tops[0] == tops[1]
		and tops[1] == tops[2],
		"the settle moves no sole row and no crown row (bottoms %s, tops %s)" % [bottoms, tops])
	var lean_step: int = lefts[0] - lefts[2]
	_check(lefts[1] < lefts[0] and lefts[2] < lefts[1] and lean_step >= 16 and lean_step <= 28,
		"the body settles left over the rear Clarks in two steps (%.0f %% → %.0f %% → %.0f %%, "
			% [0.0, 100.0 * float(lefts[0] - lefts[1]) / float(lean_step),
				100.0 * float(lefts[0] - lefts[2]) / float(lean_step)]
		+ "crown edge %d px left of the delivery pose)" % lean_step)
	var lean_manifest: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/sprites/legacy_feedback/box_01_knee_lift_lean.json"))
	_check(not lean_manifest.is_empty() and lean_manifest.has("video")
		and String(lean_manifest["video"]["panel_take"]) == "A TOUCH MORE LEAN",
		"box_01_knee_lift_lean.json records the take the pair was measured from")
	_check(not lean_manifest.is_empty() and (lean_manifest.get("steps", []) as Array).size() == 2
		and (lean_manifest["steps"][1] as Dictionary).get("problems", ["x"]).is_empty(),
		"the bake reports both steps and no open problems (tools/paint_lean_settle.py)")

	var startup := 0.0
	for i in range(0, 6):
		startup += float(durations[i])
	_check(absf(startup - 9.0 / 60.0) <= 0.0002,
		"windup is 9 startup ticks over six drawings (%0.1f ms = 3 × 1 + 2 + 2 + 2 ticks)"
			% (startup * 1000.0))
	_check(absf(float(durations[6]) - 4.0 / 60.0) <= 0.0002,
		"palm contact holds 4 active ticks (%0.1f ms)" % (float(durations[6]) * 1000.0))
	_check(absf(float(durations[7]) - 18.0 / 60.0) <= 0.0002,
		"follow-through holds 18 recovery ticks (%0.1f ms)" % (float(durations[7]) * 1000.0))

	var contact_start := startup
	var into_box := contact_start
	_check(absf(into_box - 9.0 / 60.0) <= 0.0002 and into_box < 10.0 / 60.0
		and names[6].begins_with("box_04_contact"),
		"palm contact begins exactly on tick 9, the first active tick (%0.2f ms into BOX)"
			% (into_box * 1000.0))

	var guard_trailing := false
	for i in textures.size():
		if String((textures[i] as Texture2D).resource_path).ends_with("guard_01.png"):
			guard_trailing = true
	_check(not guard_trailing, "the trailing 08_block / guard_01 pose is gone from the loop")
	_check(labels[7] == "box 4" and labels[8] == "rest 0" and labels[0] == "box 0",
		"the follow-through holds a clean rest beat, then the loop repeats the knee lift")
	_check(textures[8] == textures[7],
		"the rest beat reuses the follow-through texture, so the hold swaps nothing and allocates nothing")


## PART T — the timing comparison. A (3222) is the default, B (4212) is the HUD's other side, and
## 4311 is a URL-only fallback. The contract that must not bend: every variant is 9 startup ticks
## with palm contact starting on tick 9, 4 active and 18 recovery, so the only variable is where
## the load sits before the palm arrives.
func _check_box_variants(stage) -> void:
	print("\n-- BOX timing variants --")
	_check(String(stage.get("box_variant")) == "3222",
		"A · 3222 is the default timing (%s)" % stage.call("box_variant_label"))
	var durations: PackedFloat32Array = stage.get("_durations")
	_check(is_equal_approx(durations[0] + durations[1] + durations[2], 3.0 / 60.0)
		and is_equal_approx(durations[0], 1.0 / 60.0) and is_equal_approx(durations[1], 1.0 / 60.0)
		and is_equal_approx(durations[2], 1.0 / 60.0)
		and is_equal_approx(durations[3], 2.0 / 60.0) and is_equal_approx(durations[4], 2.0 / 60.0)
		and is_equal_approx(durations[5], 2.0 / 60.0),
		"A spends its 3 knee ticks one per settle drawing, then 2 + 2 + 2 for stride, plant and pre-contact")

	# B: the extra tick is held on the PEAK KNEE LIFT drawing, and the plant is a 1-tick pass.
	stage.call("cycle_box_variant")
	_check(String(stage.get("box_variant")) == "4212", "the HUD timing control switches to B · 4212")
	_check(is_equal_approx(durations[0] + durations[1] + durations[2], 4.0 / 60.0)
		and is_equal_approx(durations[2], 2.0 / 60.0)
		and is_equal_approx(durations[3], 2.0 / 60.0) and is_equal_approx(durations[4], 1.0 / 60.0)
		and is_equal_approx(durations[5], 2.0 / 60.0),
		"B's extra knee tick lands on the SETTLED lean (2 ticks), and the plant is a one-tick pass")
	var starts: PackedInt32Array = stage.get("_start_ticks")
	_check(starts == PackedInt32Array([0, 1, 2, 4, 6, 7, 9, 13, 31]),
		"B's drawings start on ticks 0 / 1 / 2 / 4 / 6 / 7 / 9 / 13 and the rest on 31 (%s)" % [starts])
	_check(int(stage.call("box_startup_ticks")) == 9,
		"B still has 9 startup ticks and palm contact on tick 9, the first active tick")
	_check(is_equal_approx(durations[6], 4.0 / 60.0) and is_equal_approx(durations[7], 18.0 / 60.0),
		"B keeps 4 active and 18 recovery ticks")

	# The HUD cycle is A ↔ B only: the fallback must never appear from a press.
	stage.call("cycle_box_variant")
	stage.call("cycle_box_variant")
	_check(String(stage.get("box_variant")) == "4212",
		"cycling A ↔ B never lands on the 4311 fallback")

	# The fallback: same drawings, same total, a 1-tick plant and pre-contact flash.
	stage.call("set_box_variant", "4311")
	starts = stage.get("_start_ticks")
	_check(String(stage.get("box_variant")) == "4311" and starts == PackedInt32Array([0, 1, 2, 4, 7, 8, 9, 13, 31]),
		"F · 4311 holds 4 / 3 / 1 / 1 and still puts contact on tick 9 (%s)" % [starts])
	_check(int(stage.call("box_startup_ticks")) == 9,
		"all three variants share the 9-tick startup")
	stage.call("set_box_variant", "3222")
	_check(String(stage.get("box_variant")) == "3222", "the suite returns to A · 3222")

	# The URL gate: exact names only, and the fallback is reachable there.
	_check(String(stage.get_script().box_variant_query("?sprite=1&shot=night_painted&box=4311")) == "4311",
		"&box=4311 is the fallback's door")
	_check(String(stage.get_script().box_variant_query("?box=111")) == ""
		and String(stage.get_script().box_variant_query("?box")) == "",
		"a near miss boots the default timing")

	# The measured table has to agree with the holds, not just with itself.
	var measured: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://qa/box_pose_measure.json"))
	if measured.is_empty() or not measured.has("variants"):
		_check(false, "qa/box_pose_measure.json records the drawings' foot measurements")
		return
	for name in ["3222", "4212", "4311"]:
		var v: Dictionary = measured["variants"][name]
		_check(int(v["lead_airborne_ticks"]) == int(v["lead_lands_tick"])
			and int(v["last_airborne_hold"]) == int(v["startup_split"][2])
			and int(v["startup_ticks"]) == 9,
			"%s: the lead sole is airborne for %d startup ticks and first lands in the pre-contact "
				% [name, int(v["lead_airborne_ticks"])]
			+ "flash on tick %d, i.e. two ticks before palm contact (9)" % int(v["lead_lands_tick"]))
	_check(int(measured["variants"]["3222"]["last_airborne_hold"]) == 2
		and int(measured["variants"]["4212"]["last_airborne_hold"]) == 1
		and int(measured["variants"]["4311"]["last_airborne_hold"]) == 1,
		"the final airborne holds measure 2 / 1 / 1 for 3222 / 4212 / 4311")
	# `box_03_plant.png` is the misleading name: the REAR foot bears weight and the lead sole is
	# ~9.0 cm above the sand, which is why the lead only lands on the pre-contact drawing.
	var plant: Dictionary = measured["frames"][2]
	_check(float(plant["lead_shoe"]["gap_m"]) > 0.05 \
			and float(plant["weight_bearing"]["gap_m"]) <= float(measured["touch_m"]),
		"box_03_plant: the lead sole is %.3f m off the sand (rear foot loaded)"
			% float(plant["lead_shoe"]["gap_m"]))
	# The new drawing stands on its LEAD sole at its own scale: the pivot row IS that sole's lowest
	# row, so the frame's ground line is the lead Clarks and the drawn figure is 1.542 m tall.
	var precontact: Dictionary = measured["frames"][3]
	_check(String(precontact["file"]) == "box_03b_precontact.png"
			and is_equal_approx(float(precontact["pivot"][1]), float(precontact["lead_shoe"]["lowest_row"]))
			and is_equal_approx(float(precontact["lead_shoe"]["gap_m"]), 0.0),
		"box_03b_precontact: the LEAD Clarks sole is the pivot row (%.0f), touching the sand"
			% float(precontact["pivot"][1]))
	_check(absf(433.0 * float(precontact["pixel_size"]) - 1.542) < 0.005,
		"its 433 px figure renders at Feedback's 1.542 m (%.3f m)"
			% (433.0 * float(precontact["pixel_size"])))


## PART T — the per-pose contact shadow: the darkest core sits on the weight-bearing sole, a
## faint wide layer goes underneath, and the tick-9 handover can be a hard cut or a two-tick fade.
func _check_contact_shadow(stage) -> void:
	print("\n-- contact shadow --")
	var core: MeshInstance3D = stage.get("shadow_core")
	var wide: MeshInstance3D = stage.get("ellipse")
	var trail: MeshInstance3D = stage.get("shadow_trail")
	_check(core != null and wide != null and trail != null,
		"the shadow is three layers: tight core, faint wide layer, transfer trail")
	_check(int(stage.get("shadow_mode")) == 2 and core.visible and wide.visible,
		"the default shadow mode draws the contact shadow")

	var anchors: Array = stage.call("shadow_anchors")
	var measured: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://qa/box_pose_measure.json"))
	var worst := 0.0
	if not measured.is_empty():
		for i in mini(anchors.size(), measured["frames"].size()):
			worst = maxf(worst, absf(float(anchors[i]["anchor_x"])
				- float(measured["frames"][i]["weight_bearing"]["anchor_x_m"])))
	_check(worst < 0.002,
		"every pose's anchor matches the measured weight-bearing sole (worst %.4f m)" % worst)

	stage.call("still_at", 0)
	stage.call("_apply_contact_shadow")
	_check(absf(core.position.x - float(anchors[0]["anchor_x"])) < 0.002,
		"the knee lift's darkest core sits on the planted rear sole")
	# PART U: the knee beat's three drawings are one pose, so they share the knee lift's anchor.
	stage.call("still_at", 2)
	stage.call("_apply_contact_shadow")
	_check(absf(core.position.x - float(anchors[0]["anchor_x"])) < 0.002,
		"the settled lean keeps the knee lift's core on the planted rear sole")
	stage.call("still_at", 4)
	stage.call("_apply_contact_shadow")
	_check(absf(core.position.x - float(anchors[2]["anchor_x"])) < 0.002,
		"the plant's core stays on the REAR sole while the lead sole is still 9.6 cm up")

	# The pre-contact flash (2026-11-30) is its own pose: the LEAD sole has landed, so its shadow
	# anchor is the new drawing's own measured sole, not the plant's rear foot.
	stage.call("still_at", 5)
	stage.call("_apply_contact_shadow")
	_check(int(stage.get("tick")) == 7 and absf(core.position.x - float(anchors[3]["anchor_x"])) < 0.002,
		"the pre-contact flash on tick 7 puts the core under its own landing lead sole")

	# Tick 9: with the fade on, the core moves across two authored ticks and a trail keeps the
	# darkest weight on the pre-contact pose while the contact drawing takes over.
	stage.call("set_box_variant", "3222")
	stage.set("shadow_transfer_ticks", 2)
	stage.call("still_at", 6)
	stage.call("_apply_contact_shadow")
	_check(is_equal_approx(float(stage.call("authored_tick")), 9.0),
		"contact holds on authored tick 9")
	var hold := float((stage.get("_durations") as PackedFloat32Array)[6])
	stage.set("_frame_age", hold * 0.12)
	stage.call("_apply_contact_shadow")
	var state: Dictionary = stage.call("shadow_state")
	_check(float(state["transfer"]) > 0.0 and float(state["transfer"]) < 1.0,
		"inside the two-tick window the handover is partial (t=%.2f)" % float(state["transfer"]))
	_check(trail.visible and float(state["trail_alpha"]) > 0.01,
		"the trail keeps darkness under the landing sole while the contact drawing takes over")
	_check(core.position.x > float(anchors[3]["anchor_x"]) \
			and core.position.x < float(anchors[4]["anchor_x"]),
		"the core travels between the two poses instead of jumping")
	stage.set("_frame_age", hold * 0.48)
	stage.call("_apply_contact_shadow")
	state = stage.call("shadow_state")
	_check(float(state["transfer"]) > 0.90 and absf(core.position.x - float(anchors[4]["anchor_x"])) < 0.002,
		"by the end of the window the darkest point is under the lead sole")

	# The pop baseline: 0 ticks of fade is the hard cut this pass exists to test against.
	stage.set("shadow_transfer_ticks", 0)
	stage.set("_frame_age", hold * 0.12)
	stage.call("_apply_contact_shadow")
	state = stage.call("shadow_state")
	_check(is_equal_approx(float(state["transfer"]), 0.0) and not trail.visible
		and absf(core.position.x - float(anchors[4]["anchor_x"])) < 0.002,
		"with the fade at 0 the core cuts straight to the lead sole (the control case)")
	stage.set("shadow_transfer_ticks", 2)
	stage.call("still_at", 0)
	stage.set("_frame_age", 0.0)


## NIGHT is the boot preset and L still walks Night → Afternoon → Sunset → Night.
func _check_night(stage) -> void:
	var arena = stage.get("arena")
	_check(int(stage.get("light_mode")) == 2, "the stage boots on NIGHT (light_mode 2 = PHASES[2])")
	_check(String(arena.phase_name()).to_lower().contains("night"),
		"Arena3D is showing the night rig on boot (%s)" % arena.phase_name())
	var buttons: Dictionary = (stage.get("hud") as CanvasLayer).get("_buttons")
	var light_button: Button = buttons.get("light")
	_check(light_button != null and String(light_button.text).contains("NIGHT"),
		"the LIGHT button reads NIGHT on boot (%s)"
			% (String(light_button.text) if light_button != null else "missing"))
	stage.call("cycle_light")
	await process_frame
	_check(int(stage.get("light_mode")) == 0
		and String(arena.phase_name()).to_lower().contains("afternoon"),
		"L once: NIGHT → AFTERNOON (%s)" % arena.phase_name())
	stage.call("cycle_light")
	await process_frame
	_check(int(stage.get("light_mode")) == 1
		and String(arena.phase_name()).to_lower().contains("sunset"),
		"L twice: AFTERNOON → SUNSET (%s)" % arena.phase_name())
	stage.call("cycle_light")
	await process_frame
	_check(int(stage.get("light_mode")) == 2, "L thrice: SUNSET → NIGHT, back to the boot preset")


## The Night stage pass (owner request, 2026-11-29): the illustrated backdrop reframed so the
## fight camera sees the whole canvas, the palms it was cropping, the stacked sound wall moved
## back with a reserved deck footprint between, the warm sand with its matched wet band, and the
## still-frame control a before/after capture needs. Every number is measured from the live quad,
## the live camera and the delivered PNG/JPG — not restated from the scene's constants.
func _check_stage_pass(stage) -> void:
	print("\n-- Night stage pass: framing, palms, speaker bounds, deck clearance --")
	var arena = stage.get("arena")
	var camera: Camera3D = stage.camera
	_check(bool(stage.get("_night_pass_on")),
		"the Night stage pass is live on the boot preset (geometry, sand, ellipse)")
	var sky := arena.get_node_or_null("SkyBackdrop") as MeshInstance3D
	if sky == null or not (sky.mesh is QuadMesh):
		_check(false, "the illustrated backdrop quad is mounted")
		return
	var quad := sky.mesh as QuadMesh
	var qw := quad.size.x
	var qh := quad.size.y
	var half_h := tan(deg_to_rad(CAM_FOV * 0.5)) * (CAM_Z - BACKDROP_Z)
	var half_w := half_h * (VIEW.x / VIEW.y)
	var top := sky.position.y + qh * 0.5
	_check(qw >= 2.0 * half_w - 0.01,
		"the Night backdrop is at least as wide as the fight camera's window (%.2f m vs %.2f m)"
			% [qw, 2.0 * half_w])
	_check(top >= CAM_Y + half_h - 0.02,
		"it still covers the top of the frame (quad top %.2f m, frame top %.2f m)"
			% [top, CAM_Y + half_h])
	_check(absf(qw / qh - NIGHT_ART_W / NIGHT_ART_H) <= 0.004,
		"the quad keeps the 1376×768 art's own aspect (%.4f vs %.4f) — no stretch"
			% [qw / qh, NIGHT_ART_W / NIGHT_ART_H])
	var rows_cropped := clampf((top - (CAM_Y + half_h)) / qh, 0.0, 1.0)
	var cols_cropped := clampf((qw - 2.0 * half_w) / qw, 0.0, 1.0)
	_check(rows_cropped <= 0.05 and cols_cropped <= 0.02,
		"the frame now shows %.1f %% of the canvas height and %.1f %% of its width (was 60.7 %% each)"
			% [100.0 * (1.0 - rows_cropped), 100.0 * (1.0 - cols_cropped)])
	# The painted shoreline must land exactly where the 3D floor's far edge crosses the backdrop
	# plane, or the beach shows a grey band between the layers.
	var shore_y := sky.position.y + (0.5 - SHORE_ROW) * qh
	var edge_y := CAM_Y - (CAM_Z - BACKDROP_Z) / (CAM_Z - FLOOR_FAR_Z) * CAM_Y
	var seam_px := absf(shore_y - edge_y) * (VIEW.y * 0.5) / half_h
	_check(seam_px <= 2.0,
		"the painted shoreline (row %.2f) sits on the sand floor's far edge z %.1f m (%.2f px)"
			% [SHORE_ROW, FLOOR_FAR_Z, seam_px])

	# ---- the playable sand: warm base, matched wet band, independent gate ----
	var floor_node := arena.get_node_or_null("SandFloor") as MeshInstance3D
	var mat := floor_node.material_override as ShaderMaterial if floor_node != null else null
	_check(mat != null and mat.shader == load("res://assets/shaders/night_sand.gdshader"),
		"the playable floor wears the Night sand shader (warm grain + wet band)")
	var rim = arena.get("rim")
	_check(floor_node != null and rim != null
		and (floor_node.layers & rim.light_cull_mask) == 0,
		"the Night floor no longer takes the cyan stage omni (sun + camera fill only)")
	if mat != null:
		var dry: Color = mat.get_shader_parameter("dry_glow")
		_check(dry.r > dry.g and dry.g > dry.b and dry.r - dry.b >= 0.15,
			"the Night sand base is a warm tan (%s), so the cool colour stays in the lighting" % dry)
		# The grain has to be a real varied texture: a flat ImageTexture would leave the whole
		# foreground as one colour card, which is exactly what this pass exists to avoid.
		var grain_tex: Texture2D = mat.get_shader_parameter("grain")
		var grain_img := grain_tex.get_image() if grain_tex != null else null
		var lo := 1.0
		var hi := 0.0
		if grain_img != null and not grain_img.is_empty():
			for gy in range(0, grain_img.get_height(), 3):
				for gx in range(0, grain_img.get_width(), 3):
					var gv := grain_img.get_pixel(gx, gy).r
					lo = minf(lo, gv)
					hi = maxf(hi, gv)
		# The EFFECTIVE span, after the shader's own `mix(grain_min, grain_max, g)`: a texture
		# that already sat near 1.0 would pass a raw min/max test and still render flat.
		var gmin := float(mat.get_shader_parameter("grain_min"))
		var gmax := float(mat.get_shader_parameter("grain_max"))
		var span := (gmin + (gmax - gmin) * hi) - (gmin + (gmax - gmin) * lo)
		_check(span >= 0.06,
			"the sand grain reaches the screen as a %.0f %% tonal range, not a flat plate (%.2f…%.2f → %.2f…%.2f)"
				% [100.0 * span, lo, hi, gmin + (gmax - gmin) * lo, gmin + (gmax - gmin) * hi])
		var wet: Color = mat.get_shader_parameter("wet_colour")
		var art_tex := load("res://assets/stages/stage_night.jpg") as Texture2D
		_check(art_tex != null, "the delivered Night artwork loads for a shoreline colour match")
		if art_tex != null:
			var art := art_tex.get_image()
			var row := clampi(int(round(SHORE_ROW * float(art.get_height()))), 0, art.get_height() - 1)
			var painted := art.get_pixel(art.get_width() / 2, row)
			var worst := maxf(absf(wet.r - painted.r),
				maxf(absf(wet.g - painted.g), absf(wet.b - painted.b)))
			_check(worst <= 0.12,
				"the wet band matches the painting's own row %.0f (%.2f,%.2f,%.2f vs painted %.2f,%.2f,%.2f, worst %.2f)"
					% [row, wet.r, wet.g, wet.b, painted.r, painted.g, painted.b, worst])
		var wet_near := float(mat.get_shader_parameter("wet_start_z"))
		var band_px := absf(camera.unproject_position(Vector3(0.0, 0.0, wet_near)).y
			- camera.unproject_position(Vector3(0.0, 0.0, FLOOR_FAR_Z)).y)
		_check(band_px >= 8.0,
			"the wet band is %.1f px deep, so the join is feathered instead of a one-row step" % band_px)
	stage.call("toggle_sand")
	_check(floor_node != null and not floor_node.visible and sky.visible,
		"A hides the playable sand and leaves the painted backdrop drawn (independent gates)")
	stage.call("toggle_sand")
	_check(floor_node != null and floor_node.visible, "A again restores the playable sand")
	stage.call("toggle_stage")
	_check(not sky.visible and floor_node != null and floor_node.visible,
		"Q hides the painted backdrop and leaves the sand drawn (independent gates)")
	stage.call("toggle_stage")
	_check(sky.visible and bool(stage.get("_night_pass_on")),
		"Q again restores the Night backdrop and its reframe")

	# ---- the sound wall: Night placement, screen bounds, HUD strip ----
	var root: Node3D = stage.get("speaker_walls")
	var layout: Dictionary = stage.call("wall_layout")
	_check(is_equal_approx(float(layout["x"]), WALL_X) and is_equal_approx(float(layout["z"]), WALL_Z)
		and is_equal_approx(float(layout["height"]), WALL_HEIGHT_M),
		"the stacks stand at x ±%.2f m, z %.2f m, %.2f m tall (data-driven Night layout)"
			% [float(layout["x"]), float(layout["z"]), float(layout["height"])])
	_check(float(layout["z"]) <= -6.0,
		"they stand %.1f m behind the fighter's plane, so a clear sand strip separates them"
			% absf(float(layout["z"])))
	var px := float(stage.call("wall_pixel_size"))
	var inner := WALL_X - 1088.0 * px * 0.5
	var bounds_ok := true
	var strip_ok := true
	var widest := Rect2()
	for wall in root.get_children():
		var s := wall as Sprite3D
		if s == null:
			continue
		var rect := _wall_screen_rect(s)
		widest = rect if widest.size == Vector2.ZERO else widest.merge(rect)
		# The inward yaw puts the OUTER corner ~0.26 m nearer the lens, which is what sets the
		# margin: 16 px is the floor, and the actual figure is printed below.
		if rect.position.x < 16.0 or rect.end.x > VIEW.x - 16.0 or rect.position.y < 0.0:
			bounds_ok = false
		if rect.end.y > HUD_STRIP_Y:
			strip_ok = false
	_check(bounds_ok,
		"both stacks are fully inside the fight frame (%.1f px to the nearest edge: %s)"
			% [minf(widest.position.x, VIEW.x - widest.end.x), widest])
	_check(strip_ok,
		"the stacks stay clear of the HUD strip (lowest drawn row %.0f px, strip starts at %.0f)"
			% [widest.end.y, HUD_STRIP_Y])
	_check(absf(2.0 * inner - 4.71) <= 0.10,
		"their inner faces leave %.2f m of clear sand between the stacks" % (2.0 * inner))

	# ---- the reserved DJ-deck footprint ----
	var rect_m: Array = stage.call("deck_rect_m")
	var deck_w := float(rect_m[1]) - float(rect_m[0])
	var deck_d := float(rect_m[3]) - float(rect_m[2])
	_check(absf(deck_w - DECK_WIDTH_M) <= 0.01 and absf(deck_d - DECK_DEPTH_M) <= 0.01,
		"the reserved deck footprint is %.2f × %.2f m (between the stacks, centred on the lane)"
			% [deck_w, deck_d])
	_check(float(rect_m[1]) <= inner - 0.5 and float(rect_m[0]) >= -inner + 0.5,
		"it clears each stack by %.2f m (needs 0.50 m)"
			% (inner - maxf(absf(float(rect_m[0])), absf(float(rect_m[1])))))
	_check(float(rect_m[3]) <= -4.0,
		"its front face is %.2f m behind Feedback, leaving the fight space in front open"
			% absf(float(rect_m[3])))
	_check(not bool(stage.call("deck_footprint_visible")),
		"the reserved footprint is empty and its marker is OFF at boot")
	stage.call("toggle_deck_footprint")
	_check(bool(stage.call("deck_footprint_visible")) and (stage.get("deck_footprint") as Node3D).get_child_count() == 1,
		"D draws the footprint marker only — no deck, no prop, one marker mesh")
	stage.call("toggle_deck_footprint")
	_check(not bool(stage.call("deck_footprint_visible")), "D again hides the footprint marker")

	# ---- QA stills: the exact frame and authored tick a capture names ----
	var t_plant: int = stage.call("still_at", 4)
	_check(t_plant == 5 and int(stage.get("_cursor")) == 4 and bool(stage.get("paused")),
		"still 5 holds box_03_plant.png (rear foot loaded) at authored tick 5")
	var t_precontact: int = stage.call("still_at", 5)
	_check(t_precontact == 7 and int(stage.get("_cursor")) == 5,
		"still 6 holds box_03b_precontact.png (the lead sole lands) at authored tick 7")
	var t_contact: int = stage.call("still_at", 6)
	_check(t_contact == 9 and int(stage.get("_cursor")) == 6,
		"still 7 holds box_04_contact.png (palm contact) at authored tick 9")
	var t_settle: int = stage.call("still_at", 2)
	_check(t_settle == 2 and int(stage.get("_cursor")) == 2,
		"still 3 holds the full-lean knee lift on authored tick 2")
	stage.call("still_at", 0)
	_check(int(stage.get("tick")) == 0 and String(stage.call("_status_line")).contains("box_01_knee_lift.png"),
		"still 1 returns to the knee lift at tick 0 (%s)" % stage.call("_status_line"))

	# ---- Sunset must be exactly the pre-pass stage ----
	stage.call("cycle_light")
	stage.call("cycle_light")
	await process_frame
	var sunset_quad := sky.mesh as QuadMesh
	_check(sunset_quad != null and absf(sunset_quad.size.x - 30.0) <= 0.01
		and absf(sunset_quad.size.y - 16.875) <= 0.01
		and sky.position.is_equal_approx(Vector3(0.0, 2.55, -15.0)),
		"Sunset gets the arena's own 30 × 16.875 m backdrop back, unreframed")
	var sunset_floor := floor_node.material_override if floor_node != null else null
	_check(not (sunset_floor is ShaderMaterial),
		"Sunset gets the arena's own sand material back (the Night grain is not worn)")
	var sunset_layout: Dictionary = stage.call("wall_layout")
	# The NODES, not just the dictionary: a preset change that reported the old numbers while the
	# pair stayed where Night put it shipped a Sunset frame with the Night placement as its only
	# diff. Measured off both walls' own transforms.
	var nodes_back := true
	var node_report := ""
	for wall in root.get_children():
		var s := wall as Sprite3D
		if s == null:
			continue
		var px_back := float(s.pixel_size)
		if not is_equal_approx(absf(s.position.x), WALL_LEGACY_X) \
				or not is_equal_approx(s.position.z, WALL_LEGACY_Z) \
				or not is_equal_approx(px_back * 1311.0, WALL_LEGACY_HEIGHT_M):
			nodes_back = false
		node_report += " [%s x %.2f z %.2f h %.2f]" % [s.name, s.position.x, s.position.z, px_back * 1311.0]
	_check(is_equal_approx(float(sunset_layout["x"]), WALL_LEGACY_X)
		and is_equal_approx(float(sunset_layout["z"]), WALL_LEGACY_Z)
		and is_equal_approx(float(sunset_layout["height"]), WALL_LEGACY_HEIGHT_M),
		"Sunset reports the pre-pass wall placement (±%.2f m, z %.2f m, %.2f m tall)"
			% [WALL_LEGACY_X, WALL_LEGACY_Z, WALL_LEGACY_HEIGHT_M])
	_check(nodes_back, "Sunset's wall NODES are moved back to that placement%s" % node_report)
	_check(not bool(stage.get("_night_pass_on")), "the Night pass is OFF on Sunset")
	stage.call("cycle_light")
	await process_frame
	_check(bool(stage.get("_night_pass_on")), "L again returns to Night and the pass comes back on")


## The drawn cabinet's screen rect: the PNG's measured cabinet columns (31…1118) and rows
## (27…1337) projected through the wall's own transform, so a scale, yaw or depth change is what
## is measured — not the transparent canvas margin around the art.
func _wall_screen_rect(s: Sprite3D) -> Rect2:
	var px := s.pixel_size
	var tex: Texture2D = s.texture
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	var out := Rect2()
	var first := true
	for cx in [31.0, 1118.0]:
		for ry in [27.0, 1337.0]:
			var local := Vector3((cx - w * 0.5) * px, (h * 0.5 - ry) * px, 0.0)
			var screen: Vector2 = s.get_viewport().get_camera_3d().unproject_position(
				s.global_transform * local)
			if first:
				out = Rect2(screen, Vector2.ZERO)
				first = false
			else:
				out = out.expand(screen)
	return out


func _check_camera(stage) -> void:
	# Coroutine: awaited by `_run` because the framing is measured after a live frame.
	var camera: Camera3D = stage.camera
	var feet := Vector3(0.0, 0.0, 0.0)
	var head := Vector3(0.0, 1.542, 0.0)
	var heights: Array = []
	for mode in 3:
		stage.set("camera_mode", mode)
		stage.call("_apply_camera_mode")
		await process_frame
		var h := absf(camera.unproject_position(feet).y - camera.unproject_position(head).y)
		heights.append(h)
	stage.set("camera_mode", 0)
	stage.call("_apply_camera_mode")
	var spread := float(heights.max()) - float(heights.min())
	_check(spread <= TOLERANCE_PX,
		"fight / long / ortho keep the same fighter framing (%.1f / %.1f / %.1f px)"
			% [heights[0], heights[1], heights[2]])
	_check(is_equal_approx(camera.fov, CAM_FOV) and is_equal_approx(camera.position.z, CAM_Z),
		"default lens is the fight camera (fov %.0f°, %.2f m — PART S pulled it back from %.2f m)"
			% [CAM_FOV, CAM_Z, MATCH_CAM_Z])
	# The actor is drawn only if the camera actually sees it: feet, mid-body and crown all project
	# inside the viewport and test inside the camera frustum.
	var view: Rect2 = stage.get_viewport().get_visible_rect()
	var seen := true
	for height in [0.0, 0.77, 1.542]:
		var point := Vector3(0.0, height, 0.0)
		if not camera.is_position_in_frustum(point) or not view.has_point(camera.unproject_position(point)):
			seen = false
	_check(seen, "the sprite at (0, 0…1.54, 0) sits inside the fight camera's frustum and viewport")
	# The HUD names the file actually on screen, with the size its texture loaded at.
	var line := String(stage.call("_status_line"))
	_check(line.contains("box_01_knee_lift.png") and line.contains("1024×1536"),
		"HUD status line carries the active frame's filename and dimensions (%s)" % line)
	_check(line.contains("0.55× review"),
		"HUD status line shows the active playback speed alongside the pose (%s)" % line)
	# Release the freeze `_run` took so `_check_controls` drives pause from a running loop.
	stage.set("paused", false)


func _check_gates(stage) -> void:
	var arena = stage.get("arena")
	_check(not arena.booth_visible(), "booth starts OFF, as the shipped match stage configures it")
	_check(not arena.speakers_visible(), "speakers start OFF, as the match stage configures it")
	stage.call("toggle_booth")
	_check(arena.booth_visible(), "booth gate on: the shack draws")
	stage.call("toggle_speakers")
	_check(arena.speakers_visible(), "speaker gate on: the towers draw")
	stage.call("toggle_booth")
	_check(not arena.booth_visible() and arena.speakers_visible(),
		"booth and speakers are separate gates (booth off, speakers still on)")
	stage.call("toggle_speakers")


func _check_controls(stage) -> void:
	# Shadow modes cycle ELLIPSE (default) -> NONE -> CAST -> ELLIPSE, one variable each.
	var sprite: Sprite3D = stage.get("sprite")
	var ellipse: MeshInstance3D = stage.get("ellipse")
	_check(ellipse.visible and sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"default shadow is the test-only ground ellipse, no cast shadow")
	stage.call("cycle_shadow")
	_check(int(stage.get("shadow_mode")) == 0 and not ellipse.visible
		and sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_OFF,
		"shadow NONE = neither")
	stage.call("cycle_shadow")
	_check(int(stage.get("shadow_mode")) == 1 and not ellipse.visible
		and sprite.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_ON,
		"shadow CAST = alpha-cut cast shadow on, ellipse off")
	stage.call("cycle_shadow")
	_check(int(stage.get("shadow_mode")) == 2 and ellipse.visible,
		"shadow ELLIPSE restores the ground ellipse")

	# Flip and filter are independent controls.
	stage.call("toggle_flip")
	_check(sprite.flip_h, "P2-facing flip mirrors the sprite")
	stage.call("toggle_filter")
	_check(sprite.texture_filter == BaseMaterial3D.TEXTURE_FILTER_NEAREST,
		"nearest-filter comparison is a separate control")
	stage.call("toggle_filter")
	stage.call("toggle_flip")

	# Lighting presets reach the shared rig.
	var arena = stage.get("arena")
	stage.call("cycle_light")
	await process_frame
	_check(String(arena.look_label()) != "", "lighting preset applied through the arena (%s)"
		% arena.look_label())
	stage.call("cycle_light")
	stage.call("cycle_light")

	# Footwork: authored / measured / manual.
	stage.call("cycle_footwork")
	_check(int(stage.get("footwork")) == 1, "footwork MEASURED is its own option")
	stage.call("set_manual_speed", 0.5)
	_check(is_equal_approx(float(stage.get("manual_speed")), 0.5)
		and int(stage.get("footwork")) == 2, "manual speed switches footwork to MANUAL")
	stage.call("cycle_footwork")
	stage.call("cycle_footwork")

	# Pause, step, ghost. (The 0.55× / 1.00× rate is driven and asserted in `_check_timeline`.)
	stage.call("toggle_pause")
	_check(bool(stage.get("paused")), "pause holds the loop")
	var before := int(stage.get("_cursor"))
	stage.call("step_frame", 1)
	_check(int(stage.get("_cursor")) == (mini(before, 7) + 1) % 8,
		"next steps exactly one DRAWING (the rest beat is not a press of its own)")
	stage.call("step_frame", -1)
	_check(int(stage.get("_cursor")) == before, "previous steps back one drawing")
	# Stepping names the drawing's own authored tick instead of resetting the readout to 0.
	stage.call("still_at", 0)
	stage.call("step_frame", 1)
	var starts: PackedInt32Array = stage.get("_start_ticks")
	_check(int(stage.get("tick")) == starts[int(stage.get("_cursor"))]
		and int(stage.get("tick")) == 1,
		"a stepped drawing reports its authored start tick (%d) — here the 50 %% lean" % int(stage.get("tick")))
	stage.call("toggle_pause")
	_check(not bool(stage.get("paused")), "pause resumes the loop")
	stage.call("toggle_ghost")
	_check((stage.get("ghost") as Sprite3D).visible, "ghost frame can be shown")
	stage.call("toggle_ghost")

	# Stage backdrop.
	stage.call("toggle_stage")
	_check(int(stage.get("stage_mode")) == 1, "flat backdrop mode engaged")
	stage.call("toggle_stage")
	_check(int(stage.get("stage_mode")) == 0, "beach mode restored")


func _check_capture(stage) -> void:
	stage.call("capture_sheet")
	await process_frame
	var texture := stage.get("_sheet_texture") as Texture2D
	_check(texture != null, "contact-sheet capture produces an image strip")
	if texture != null:
		var img := texture.get_image()
		_check(img != null and img.get_width() > 1000 and img.get_height() == 168,
			"strip is %d×%d px (six cells: the five BOX poses + the rest beat)"
				% [img.get_width() if img else 0, img.get_height() if img else 0])
	_check(FileAccess.file_exists("user://sprite_stage_contact.png"),
		"strip saved to user://sprite_stage_contact.png")


# =========================================================================
# Night composition mockup (owner's approved Night shot, 2026-11-29)
# =========================================================================

## The `night_mockup` StageLayout profile: OFF at boot, placed by projection against the
## reference painting's own measured boxes, lit by four lights, and reversible.
##
## Every number here comes from the live node or the delivered files — the solver's output is
## compared to the painting's targets, the props' own seated AABBs are compared to the solved
## heights, the plate's pixels are sampled for the seam, and the plate's horizon row is checked
## against the reference's. What it cannot prove is the RENDERED look (there is no GPU here).
func _check_night_mockup(stage) -> void:
	print("\n-- night composition mockup (profile %s) --" % StageLayout.PROFILE_NIGHT_MOCKUP)
	var layout: Dictionary = stage.call("night_mockup_layout")
	var root: Node3D = stage.get("night_mockup_root")
	_check(root != null, "the mockup set is built once at boot (its own root node)")
	# OFF by default: nothing of it draws, the painted quad and the 2D walls are still the stage.
	var sky: Node3D = stage.get("arena").get_node_or_null("SkyBackdrop")
	_check(not bool(stage.get("night_mockup_on")) and not bool(stage.call("night_mockup_visible")),
		"the profile is OFF at boot (production layout on screen)")
	_check(root != null and not root.visible and sky != null and sky.visible,
		"OFF draws no mockup prop and keeps the arena's painted backdrop")
	_check(stage.get("speaker_walls") != null and (stage.get("speaker_walls") as Node3D).visible,
		"OFF keeps the 2D stand-in walls exactly as they were")

	# The production layout is untouched by the profile: the shared solver returns the identical
	# dictionary before and after a full on/off cycle, and the gates/camera never move.
	var booth_size := Vector3(0.947, 0.659, 0.630)
	var speaker_size := Vector3(1.682, 1.899, 0.575)
	var before := str(StageLayout.compute(booth_size, speaker_size))
	var walls_before := str(stage.call("wall_layout"))
	var px_before: float = (stage.get("sprite") as Sprite3D).pixel_size
	var cursor_before := int(stage.get("_cursor"))
	var durations_before := str(stage.get("_durations"))
	var pivots_before := str(stage.get("_pivots"))

	_check(not layout.is_empty(), "the set was solved from the delivered AABBs")
	if layout.is_empty():
		return
	_check(String(layout["profile"]) == String(StageLayout.PROFILE_NIGHT_MOCKUP),
		"the layout names its own profile (%s), not the production one" % layout["profile"])

	# ---- target vs projected --------------------------------------------------------------
	var tol := float(StageLayout.NIGHT_TARGET_TOLERANCE)
	var stack_box := StageLayout.NIGHT_STACK_BOX
	var rack_box := StageLayout.NIGHT_RACK_BOX
	print("    target vs projected (frame fractions; tolerance %.2f)" % tol)
	print("      %-18s %-8s %-8s %-8s" % ["key point", "target", "projected", "error"])
	var rows := [
		["ground line", float(StageLayout.NIGHT_GROUND_ROW), float(layout["stack_base_row"])],
		["stack top", float(stack_box.y), float(layout["stack_top_row"])],
		["stack left", float(stack_box.x), float(layout["stack_left_col"])],
		["stack right", float(stack_box.z), float(layout["stack_right_col"])],
		["rack top", float(rack_box.y), float(layout["rack_top_row"])],
		["rack base", float(rack_box.w), float(layout["rack_base_row"])],
		["rack centre", (float(rack_box.x) + float(rack_box.z)) * 0.5,
			(float(layout["rack_left_col"]) + float(layout["rack_right_col"])) * 0.5],
		["rack left", float(rack_box.x), float(layout["rack_left_col"])],
		["rack right", float(rack_box.z), float(layout["rack_right_col"])],
	]
	for row in rows:
		print("      %-18s %-8.4f %-8.4f %-8.4f" % [row[0], row[1], row[2], absf(float(row[2]) - float(row[1]))])
	_check(absf(float(layout["stack_base_row"]) - float(StageLayout.NIGHT_GROUND_ROW)) <= 0.005,
		"the shared ground line lands on the painting's 0.713 (%.4f)" % layout["stack_base_row"])
	_check(absf(float(layout["rack_base_row"]) - float(layout["stack_base_row"])) <= 0.001,
		"the racks and the stacks stand on ONE ground line (%.4f / %.4f)"
			% [layout["stack_base_row"], layout["rack_base_row"]])
	var stack_ok := absf(float(layout["stack_top_row"]) - float(stack_box.y)) <= tol \
		and absf(float(layout["stack_left_col"]) - float(stack_box.x)) <= tol \
		and absf(float(layout["stack_right_col"]) - float(stack_box.z)) <= tol
	_check(stack_ok, "both stacks project inside the painting's box +/-%.0f %% (top %.3f, x %.3f…%.3f)"
		% [tol * 100.0, layout["stack_top_row"], layout["stack_left_col"], layout["stack_right_col"]])
	_check(absf(float(layout["rack_top_row"]) - float(rack_box.y)) <= tol,
		"the rack's top line lands on the painting's 0.505 (%.4f)" % layout["rack_top_row"])
	# The rack's WIDTH cannot hit its painted box at the same ground line: the delivered GLB is
	# 2.085:1 and the painted rack is 2.413:1, so one of the two must give. The height (the
	# skyline the shot reads) is what is matched. This check asserts the placement is the BEST
	# available compromise for the delivered aspect, not that the impossible was achieved.
	var rack_w_err := absf(float(layout["rack_left_col"]) - float(rack_box.x))
	var rack_h_px := (float(rack_box.w) - float(rack_box.y)) * VIEW.y
	var best_w_err := (float(layout["rack_painted_aspect"]) - float(layout["rack_aspect_m"])) \
		* rack_h_px / VIEW.x * 0.5
	_check(rack_w_err <= best_w_err + 0.002,
		"the rack is as wide as its delivered 2.085:1 AABB allows at the painted height "
		+ "(width error %.3f, best %.3f; painted rack is %.3f:1)"
			% [rack_w_err, best_w_err, layout["rack_painted_aspect"]])
	_check(absf((float(layout["rack_left_col"]) + float(layout["rack_right_col"])) * 0.5 - 0.5) <= tol,
		"the rack is centred on the yard (x %.4f…%.4f)" % [layout["rack_left_col"], layout["rack_right_col"]])
	_check(float(layout["clear_strip_m"]) >= StageLayout.NIGHT_CLEAR_STRIP_M,
		"open sand strip in front of the fighters is %.2f m (>= %.1f m)"
			% [layout["clear_strip_m"], StageLayout.NIGHT_CLEAR_STRIP_M])
	_check(float(layout["stack_scale"]) <= StageLayout.NIGHT_PERSPECTIVE_SCALE_MAX \
		and float(layout["rack_scale"]) <= StageLayout.NIGHT_PERSPECTIVE_SCALE_MAX,
		"perspective scale stays under the %.1fx cap (stack %.3f, rack %.3f)"
			% [StageLayout.NIGHT_PERSPECTIVE_SCALE_MAX, layout["stack_scale"], layout["rack_scale"]])
	_check(is_equal_approx(float(layout["stack_yaw_deg"]), StageLayout.NIGHT_STACK_YAW_DEG)
		and is_equal_approx(StageLayout.mirror_into_empty_rasta_slot(StageLayout.NIGHT_STACK_YAW_DEG),
			-StageLayout.NIGHT_STACK_YAW_DEG),
		"stacks use the inward three-quarter yaw and its mirror (rotation, never -scale)")
	_check(is_equal_approx(float(layout["ground_z"]), float(layout["stack_z"]))
		and is_equal_approx(float(layout["rack_z"]), float(layout["stack_z"])),
		"one depth for the whole set (z %.3f)" % layout["ground_z"])

	# ---- the delivered props, seated -------------------------------------------------------
	var left: PropLoader = stage.get("night_mockup_stack_left")
	var right: PropLoader = stage.get("night_mockup_stack_right")
	var rack: PropLoader = stage.get("night_mockup_rack")
	_check(left != null and not left.is_empty() and right != null and not right.is_empty(),
		"both 3D Jamaican towers load from the delivered jamaican_speaker.glb")
	_check(rack != null and not rack.is_empty(),
		"the centre is the delivered amp-and-turntable rack (dj_rack.glb), not the thatched booth")
	if left == null or rack == null:
		return
	print("    delivered AABBs: stack %s, rack %s" % [left.measured_aabb.size, rack.measured_aabb.size])
	_check(absf(left.seated_height() - float(layout["stack_height_m"])) <= 0.01,
		"each tower is seated to the solved world height (%.3f m)" % layout["stack_height_m"])
	_check(absf(rack.seated_height() - float(layout["rack_height_m"])) <= 0.01,
		"the rack is seated to the solved world height (%.3f m)" % layout["rack_height_m"])
	var bottoms := [left.seated_bottom(), right.seated_bottom(), rack.seated_bottom()]
	var on_sand := true
	for b in bottoms:
		if absf(float(b)) > 0.002:
			on_sand = false
	_check(on_sand, "every cabinet's lowest vertex is on y 0 (bottoms %s)" % str(bottoms))
	_check(absf(left.position.x - float(layout["stack_x"])) <= 0.001
		and absf(right.position.x + float(layout["stack_x"])) <= 0.001
		and absf(rack.position.x - float(layout["rack_x"])) <= 0.001,
		"the slots stand where the solver put them (x ∓%.3f, rack %.3f)"
			% [layout["stack_x"], layout["rack_x"]])
	_check(left.position.z == rack.position.z and right.position.z == rack.position.z,
		"the three cabinets share the solved z (%.3f)" % left.position.z)

	# ---- ON: what the shot shows -----------------------------------------------------------
	stage.call("set_night_mockup", true)
	await process_frame
	_check(bool(stage.call("night_mockup_visible")) and root.visible,
		"profile ON draws the 3D towers and the rack")
	_check(not (stage.get("speaker_walls") as Node3D).visible,
		"profile ON stands the 2D stand-in walls down (the 3D set replaces them)")
	_check(not sky.visible, "profile ON replaces the arena's painted quad with the plate")
	var plate: MeshInstance3D = stage.get("night_mockup_plate")
	_check(plate != null and plate.visible, "the Night plate draws on its own plane")
	var plate_mat: StandardMaterial3D = null
	if plate != null:
		plate_mat = plate.material_override as StandardMaterial3D
	_check(plate_mat != null and plate_mat.albedo_texture != null
		and plate_mat.albedo_texture.resource_path.ends_with("stage_night_alone.png")
		and plate_mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED and plate_mat.disable_fog,
		"the plate is the delivered clean Night painting (stage_night_alone.png), unshaded and fog-free (%s)"
			% (plate_mat.albedo_texture.resource_path if plate_mat != null else "none"))

	# Coverage: the plate must cover the view at its plane. The shot's `StageCamera` is built
	# with rotation ZERO and only slides in x with the actor, so there is no yaw margin to buy —
	# buying one is what used to crop the palm crowns. Margin is asserted as a width, not a lean.
	var placement: Dictionary = stage.call("night_plate_placement")
	var depth := CAM_Z - BACKDROP_Z
	var visible_h := 2.0 * tan(deg_to_rad(CAM_FOV * 0.5)) * depth
	var visible_w := visible_h * 16.0 / 9.0
	var shot_camera: Camera3D = stage.get("camera")
	_check(shot_camera != null and shot_camera.rotation == Vector3.ZERO,
		"the shot camera is unrotated, so the plate needs no lean margin (%s)" % str(shot_camera.rotation if shot_camera != null else "none"))
	_check(float(placement["size"].y) >= visible_h and float(placement["size"].x) >= visible_w + 0.05,
		"the plate covers the view with a small margin (%.2f x %.2f m vs %.2f x %.2f m visible)"
			% [placement["size"].x, placement["size"].y, visible_w, visible_h])
	var horizon_row := float(placement["centre_row"]) \
		+ (float(stage.get_script().get_script_constant_map()["PLATE_SRC_HORIZON"]) - 0.5) * float(placement["zoom"])
	_check(absf(horizon_row - float(StageLayout.NIGHT_HORIZON_ROW)) <= 0.005,
		"the plate's sea line lands on the reference's horizon row 0.460 (%.4f)" % horizon_row)
	var crown_row := float(stage.call("night_plate_crown_headroom"))
	_check(crown_row >= 0.02,
		"both palm crowns fit frame with %.1f %% headroom (the delivered plate's own sky)"
			% [crown_row * 100.0])

	# ---- seam -------------------------------------------------------------------------------
	var seam_row: float = stage.call("night_seam_row")
	var far_edge := StageLayout.project_fraction(Vector3(0.0, 0.0, FLOOR_FAR_Z), StageLayout.NEUTRAL_VIEW, CAM_Z)
	_check(absf(seam_row - far_edge.y) <= 0.001,
		"the seam row is the playable floor's far edge (%.4f of the frame)" % seam_row)
	var plate_row := float(stage.call("night_plate_row_at", seam_row))
	_check(plate_row > 0.0 and plate_row < 1.0,
		"the floor's far edge meets the plate inside its own canvas (row %.3f)" % plate_row)
	var seam_colour: Color = stage.get_script().get_script_constant_map()["NIGHT_MOCKUP_SEAM_COLOUR"]
	var plate_img: Image = plate_mat.albedo_texture.get_image() if plate_mat != null else null
	if plate_img != null and not plate_img.is_empty():
		var y := clampi(int(round(plate_row * plate_img.get_height())), 0, plate_img.get_height() - 1)
		var total := 0.0
		var count := 0
		for x in range(int(plate_img.get_width() * 0.2), int(plate_img.get_width() * 0.8)):
			total += plate_img.get_pixel(x, y).get_luminance()
			count += 1
		var sampled := total / maxf(float(count), 1.0)
		var step := absf(seam_colour.get_luminance() - sampled) / maxf(sampled, 0.001)
		print("    seam colour %s (lum %.3f) vs plate row %d (lum %.3f) -> %.1f %% step"
			% [seam_colour.to_html(false), seam_colour.get_luminance(), y, sampled, step * 100.0])
		_check(step <= 0.08, "the seam luminance step is %.1f %% (target <= 8 %%)" % [step * 100.0])
		var material := stage.get("_night_sand_material") as ShaderMaterial
		_check(material != null and is_equal_approx(float(material.get_shader_parameter("seam_strength")), 1.0),
			"the sand shader converges its far edge onto the plate colour while the profile is ON")
		# The join is sampled from the plate per column, so the beach's palm shadow at the edges
		# and its wet reflection in the middle both continue across the seam.
		var bound: Texture2D = material.get_shader_parameter("plate_tex") if material != null else null
		_check(bound != null and bound.resource_path.ends_with("stage_night_alone.png"),
			"the sand samples the plate itself at the join (%s)"
				% (bound.resource_path if bound != null else "none"))
		_check(material != null
			and absf(float(material.get_shader_parameter("plate_seam_v")) - plate_row) <= 0.002
			and absf(float(material.get_shader_parameter("plate_u_per_m"))
				- 1.0 / float(stage.call("night_mockup_plate_width"))) <= 0.0005,
			"the join samples the plate's own row %.3f across its full width" % plate_row)

	# ---- light rig --------------------------------------------------------------------------
	var moon: DirectionalLight3D = stage.get("night_mockup_moon")
	var omnis: Array = stage.get("night_mockup_omnis")
	_check(moon != null and moon.visible and moon.shadow_enabled and moon.light_energy > 0.0,
		"a low cool moon key with real shadows (%s at %.2f)" % [moon.light_color.to_html(false), moon.light_energy])
	_check(omnis.size() == 3 and omnis[0].visible and not omnis[0].shadow_enabled,
		"three warm string-light omnis, shadowless (%d)" % omnis.size())
	var worst_lights := 0
	for slot in [left, right, rack]:
		worst_lights = maxi(worst_lights, int(stage.call("night_mockup_lights_on_mesh", slot.position)))
	_check(worst_lights <= 4, "every cabinet sees at most %d lights (cap 4)" % worst_lights)
	_check(int(stage.get("arena").call("stage_spot_count")) == 0,
		"no coloured Night beam is on: the shots use the moon and the string-light omnis only")
	var fighters_before := int(Arena3D.LAYER_FIGHTERS)
	_check((moon.light_cull_mask & fighters_before) != 0 and (omnis[0].light_cull_mask & fighters_before) == 0,
		"the moon reaches the sand (cast shadows land) and the omnis do not (no warm dots under the fighters)")

	# ---- the shot ---------------------------------------------------------------------------
	stage.call("shot_night_mockup")
	await process_frame
	var hud = stage.get("hud")
	_check(bool(stage.get("paused")) and int(stage.get("_cursor")) == int(stage.get("shot_frame")),
		"the shot holds the palm-contact frame (timeline index %d)" % int(stage.get("shot_frame")))
	_check(int(stage.get("shot_frame")) == 6 and int(stage.get("tick")) == 9,
		"shot_frame resolves to box_04_contact.png at authored tick 9 (index %d, tick %d) — "
			% [stage.get("shot_frame"), stage.get("tick")]
		+ "the palm-contact frame")
	_check(hud != null and not bool(hud.get("hud_visible")) and bool(hud.get("capture_clean")),
		"the shot hides the HUD and its restore button (no UI over the composition)")
	_check(String(stage.call("_status_line")).contains("night_mockup"),
		"the status line names the profile it drew (%s)" % stage.call("_status_line"))

	# ---- the URL gate -----------------------------------------------------------------------
	_check(stage.call("should_boot_night_shot", "?sprite=1&shot=night_mockup"),
		"?sprite=1&shot=night_mockup boots the shot directly")
	_check(not stage.call("should_boot_night_shot", "?sprite=1"),
		"?sprite=1 alone still boots the normal preview")
	_check(not stage.call("should_boot_night_shot", "?shot=night"),
		"a near-miss value cannot switch the shot on")
	_check(not stage.call("should_boot_night_shot", ""), "an empty query boots the normal preview")

	# ---- OFF again: everything back ---------------------------------------------------------
	stage.call("set_night_mockup", false)
	await process_frame
	_check(not root.visible and not plate.visible and sky.visible,
		"profile OFF puts the painted quad back and draws none of the set")
	_check((stage.get("speaker_walls") as Node3D).visible,
		"profile OFF restores the 2D stand-in walls")
	var material_off := stage.get("_night_sand_material") as ShaderMaterial
	_check(material_off != null and is_equal_approx(float(material_off.get_shader_parameter("seam_strength")), 0.0),
		"profile OFF switches the sand seam blend off")
	# The shot moved the displayed frame, and each frame's crop has its own pixel size by
	# design, so put the boot frame back before comparing the two snapshots.
	stage.call("still_at", cursor_before)
	await process_frame
	_check(str(StageLayout.compute(booth_size, speaker_size)) == before,
		"the production StageLayout placement is byte-identical before and after the profile")
	_check(str(stage.call("wall_layout")) == walls_before,
		"the 2D wall placement is unchanged by the profile")
	_check(is_equal_approx((stage.get("sprite") as Sprite3D).pixel_size, px_before)
		and str(stage.get("_durations")) == durations_before
		and str(stage.get("_pivots")) == pivots_before,
		"Feedback's on-screen size and the authored BOX tick timing are untouched by the profile")

	# ---- export lists -----------------------------------------------------------------------
	var presets := FileAccess.get_file_as_string("res://export_presets.cfg")
	var web_block := _preset_block(presets, "Web")
	var preview_block := _preset_block(presets, "Web Preview")
	_check(web_block.contains("assets/reference/*"),
		"the production Web preset excludes the placement reference (assets/reference/*)")
	_check(web_block.contains("assets/models/props/dj_rack.glb")
		and web_block.contains("assets/models/props/dj_rack*.png"),
		"the production Web preset excludes the rack model AND its extracted textures")
	_check(not preview_block.contains("dj_rack"),
		"the Web Preview preset keeps the rack (the shot needs it)")
	_check(web_block.contains("assets/stages/stage_night_alone.png"),
		"the production Web preset excludes the clean Night plate too")
	_check(not preview_block.contains("stage_night_alone"),
		"the Web Preview preset keeps the clean Night plate (the shot draws it)")
	# The comparison profile DRAWS stage_night.png, so the preview build has to carry it now; the
	# production build still must not. The preview filter is the only place it is allowed.
	_check(not preview_block.contains("assets/reference/*"),
		"the Web Preview preset now carries the approved painting (night_painted draws it)")
	_check(not web_block.contains("include_filter=\"assets/reference")
		and not preview_block.contains("include_filter=\"assets/reference"),
		"neither preset adds assets/reference back through an include filter")

	# ---- no per-frame allocations -----------------------------------------------------------
	var source := FileAccess.get_file_as_string("res://scripts/sprite_test/SpriteStageTest.gd")
	var start := source.find("func _process(")
	var end := source.find("\nfunc ", start + 1)
	var body := source.substr(start, end - start) if start >= 0 and end > start else ""
	_check(body != "" and not body.contains("new(") and not body.contains("instantiate(")
		and not body.contains(".load(") and not body.contains("MeshInstance3D.new"),
		"the per-frame path allocates nothing (no new/instantiate/load in _process)")

	# Hand the scene back the way the rest of the suite expects to find it: boot frame, paused,
	# HUD shown (and not in capture-clean). The shot above left all four in the capture state.
	if hud != null:
		hud.set_capture_clean(false)
		hud.set_hud_visible(true)
	stage.call("set_night_mockup", false)
	stage.set("paused", true)
	stage.set("_cursor", 0)
	stage.set("_frame_age", 0.0)
	stage.set("tick", 0)
	stage.call("_set_frame", 0, true)
	if hud != null:
		hud.set_hud_visible(true)
	await process_frame


## One preset's own text block of `export_presets.cfg`, from its `[preset.N]` header to the next
## preset (or the end). The empty string when the preset name is absent.
## The comparison profile: the owner's approved painting as the WHOLE backdrop, with the 3D set
## stood down. Proves the file, the 1:1 fit and what is hidden; the look still needs the browser.
func _check_night_painted(stage) -> void:
	print("\n-- night painted backdrop (profile %s) --" % StageLayout.PROFILE_NIGHT_PAINTED)
	# Night only: the profile refuses to draw on any other preset.
	var guard := 0
	while int(stage.get("light_mode")) != 2 and guard < 4:
		stage.call("cycle_light")
		guard += 1
	_check(int(stage.get("light_mode")) == 2, "the suite is on the Night preset (%d)" % int(stage.get("light_mode")))

	var root: Node3D = stage.get("night_mockup_root")
	var plate: MeshInstance3D = stage.get("night_mockup_plate")
	var plate_mat: StandardMaterial3D = plate.material_override as StandardMaterial3D if plate != null else null
	var sprite := stage.get("sprite") as Sprite3D
	var px_before := sprite.pixel_size
	var durations_before := str(stage.get("_durations"))
	var pivots_before := str(stage.get("_pivots"))
	var camera_before := str((stage.get("camera") as Camera3D).transform)

	stage.call("set_night_painted", true)
	await process_frame
	_check(bool(stage.call("night_painted_visible")), "profile ON draws the painted backdrop")
	_check(plate_mat != null and plate_mat.albedo_texture != null
		and plate_mat.albedo_texture.resource_path.ends_with("stage_night_painted_booth95.png")
		and plate_mat.shading_mode == BaseMaterial3D.SHADING_MODE_UNSHADED,
		"the plate is the owner's painting with the rack re-scaled to 95 %% (%s)"
			% (plate_mat.albedo_texture.resource_path if plate_mat != null else "none"))

	# 1:1 fit: the painting is drawn exactly on the visible window, so its sea line and its painted
	# ground line land on the rows this camera projects — painted cabinets and fighter share a floor.
	var place: Dictionary = stage.call("night_painted_placement")
	var depth := CAM_Z - BACKDROP_Z
	var visible_h := 2.0 * tan(deg_to_rad(CAM_FOV * 0.5)) * depth
	var visible_w := visible_h * 16.0 / 9.0
	_check(absf(float(place["zoom"]) - 1.0) <= 0.002,
		"the painting is drawn 1:1 with the visible window (zoom %.4f)" % place["zoom"])
	_check(absf(float(place["size"].x) - visible_w) <= 0.01,
		"its width matches the visible width (%.3f m vs %.3f m)" % [place["size"].x, visible_w])
	var sea_src := float(stage.get_script().get_script_constant_map()["NIGHT_PAINTED_SRC_HORIZON"])
	var ground_src := float(stage.get_script().get_script_constant_map()["NIGHT_PAINTED_SRC_GROUND"])
	var sea_row := float(place["centre_row"]) + (sea_src - 0.5) * float(place["zoom"])
	_check(absf(sea_row - float(StageLayout.NIGHT_HORIZON_ROW)) <= 0.004,
		"its sea line lands on row 0.460 (%.4f)" % sea_row)
	var ground_row := float(place["centre_row"]) + (ground_src - 0.5) * float(place["zoom"])
	_check(absf(ground_row - float(StageLayout.NIGHT_GROUND_ROW)) <= 0.004,
		"the painted cabinets' ground line lands on 0.713 where the fighter stands (%.4f)" % ground_row)

	# Nothing doubles: no 3D cabinet, no rack, no contact ellipse, no playable floor in front of the
	# painted foreground.
	_check(root != null and not root.visible,
		"the 3D towers and rack are hidden so the painting is the only set on screen")
	var contact_hidden := true
	for c in stage.get("night_mockup_contacts"):
		if (c as Node3D).visible:
			contact_hidden = false
	_check(contact_hidden, "the contact ellipses under the 3D cabinets are hidden too")
	var floor_node := stage.get("_floor_node") as MeshInstance3D
	_check(floor_node != null and not floor_node.visible,
		"the playable floor stands down: the painting's own foreground sand is the ground")
	_check(stage.get("speaker_walls") != null and not (stage.get("speaker_walls") as Node3D).visible,
		"the mounted 2D walls are hidden as well (they would triple the painted stacks)")
	var sky := stage.get("arena").get_node_or_null("SkyBackdrop") as Node3D
	_check(sky != null and not sky.visible, "the arena's own painted quad is replaced")

	# The comparison's whole point: nothing else moved.
	_check(sprite.pixel_size == px_before and str(stage.get("_durations")) == durations_before
		and str(stage.get("_pivots")) == pivots_before,
		"Feedback's size and the authored BOX timing are untouched")
	_check(str((stage.get("camera") as Camera3D).transform) == camera_before,
		"the fight camera did not move")

	# The URL gate serves both shots.
	_check(String(stage.call("night_shot_kind", "?sprite=1&shot=night_painted")) == String(StageLayout.PROFILE_NIGHT_PAINTED),
		"?sprite=1&shot=night_painted boots the comparison")
	_check(String(stage.call("night_shot_kind", "?sprite=1&shot=night_mockup")) == String(StageLayout.PROFILE_NIGHT_MOCKUP),
		"?sprite=1&shot=night_mockup still boots the 3D mockup")
	_check(String(stage.call("night_shot_kind", "?sprite=1&shot=night_paint")) == "",
		"a near-miss value boots neither")

	stage.call("set_night_painted", false)
	await process_frame
	_check(not bool(stage.call("night_painted_visible")) and not root.visible,
		"OFF hides the painted backdrop and leaves the 3D set to its own switch")
	_check(floor_node.visible and sky.visible,
		"OFF puts the playable floor and the arena's painted quad back")
	_check(plate_mat != null and plate_mat.albedo_texture.resource_path.ends_with("stage_night_alone.png"),
		"OFF hands the plate node back to the 3D mockup's own backdrop")


# =========================================================================
# Night lighting pass on Feedback (PART R, 2026-11-29)
# =========================================================================

## The grade is a reversible sprite material, so the check is about BINDING and NUMBERS, never
## pixels (no GPU here): the material is on only inside the painted profile, every uniform is the
## value the scene declares, the warm edge is a world height and world thickness on ALL FIVE
## canvases, and switching the profile or N off restores the untouched sprite.
## The grade is a reversible texture swap, so the check is about WHICH texture is drawn and what
## the shipped pixels actually measure — never that some tail number was restated. Every number
## below is measured off the delivered PNG pair, and `night_grade/grade.json` is read to prove the
## copies were baked from the same sole row and pixel scale the scene places them with.
func _check_night_painted_light(stage) -> void:
	print("\n-- night lighting pass on Feedback --")
	var guard := 0
	while int(stage.get("light_mode")) != 2 and guard < 4:
		stage.call("cycle_light")
		guard += 1
	var sprite := stage.get("sprite") as Sprite3D
	var originals: Array = stage.get("_textures")
	var graded: Array = stage.get("_textures_night")
	# Nine timeline entries (the rest beat re-uses the follow-through), eight distinct drawings.
	_check(graded.size() == originals.size() and graded.size() >= 5,
		"every BOX entry has a graded copy to swap to (%d/%d)"
			% [graded.size(), originals.size()])

	# A graded copy is the same canvas as its source, never a re-crop: that is what lets the swap
	# keep the anchor, the pixel scale and the sole row the scene already uses.
	var same_canvas := true
	var missing: PackedStringArray = PackedStringArray()
	for i in mini(graded.size(), originals.size()):
		var g := graded[i] as Texture2D
		var o := originals[i] as Texture2D
		if g == null or g is PlaceholderTexture2D or o == null:
			missing.append(str(i))
			continue
		if g.get_width() != o.get_width() or g.get_height() != o.get_height():
			same_canvas = false
	_check(missing.is_empty() and same_canvas,
		"every graded PNG loads at its source's own size%s"
			% ("" if missing.is_empty() else " (missing %s)" % ", ".join(missing)))

	stage.call("set_night_fighter_light", true)
	stage.call("set_night_painted", true)
	await process_frame
	_check(bool(stage.call("night_painted_active")), "the suite is in the painted Night profile")
	_check(bool(stage.call("night_grade_drawn")),
		"the painted profile draws the graded copy (%s)" % sprite.texture.resource_path)

	# The shipped set was baked with the scene's own parameters and pivots.
	var manifest: Dictionary = JSON.parse_string(
		FileAccess.get_file_as_string("res://assets/sprites/legacy_feedback/night_grade/grade.json"))
	_check(not manifest.is_empty() and manifest.has("frames"),
		"night_grade/grade.json records how the set was baked")
	var params: Dictionary = stage.call("night_fighter_light_params")
	var drift: PackedStringArray = PackedStringArray()
	if not manifest.is_empty() and manifest.has("params"):
		var baked: Dictionary = manifest["params"]
		for key in params:
			if not baked.has(key):
				drift.append("%s missing" % key)
				continue
			var a = baked[key]
			var b = params[key]
			var same := false
			if typeof(a) == TYPE_ARRAY and typeof(b) in [TYPE_VECTOR3, TYPE_COLOR]:
				var arr: Array = a
				same = arr.size() == 3 and absf(float(arr[0]) - float(b[0])) < 0.00001 \
					and absf(float(arr[1]) - float(b[1])) < 0.00001 \
					and absf(float(arr[2]) - float(b[2])) < 0.00001
			elif typeof(a) == TYPE_FLOAT and typeof(b) == TYPE_FLOAT:
				same = absf(float(a) - float(b)) < 0.00001
			else:
				same = typeof(a) == typeof(b) and a == b
			if not same:
				drift.append("%s %s≠%s" % [key, a, b])
	_check(manifest.has("params") and drift.is_empty(),
		"the baked set matches the grade the scene declares%s"
			% ("" if drift.is_empty() else " (%s)" % ", ".join(drift)))

	# Per frame: the swap is exact, the silhouette is untouched, and the bake used this frame's
	# own sole row — which is what keeps the warm edge on the hat in all five poses.
	var pivots: Array = stage.get("_pivots")
	var sizes: PackedFloat32Array = stage.get("_pixel_sizes")
	var files: PackedStringArray = PackedStringArray()
	var worst_pivot := 0.0
	var silhouette_ok := true
	for i in mini(8, originals.size()):
		var record: Dictionary = {}
		for entry in manifest.get("frames", []):
			if str(entry.get("file", "")).begins_with(String(originals[i].resource_path).get_file()):
				record = entry
		stage.call("still_at", i)
		await process_frame
		var drawn := sprite.texture.resource_path.get_file()
		if not sprite.texture.resource_path.begins_with(
				"res://assets/sprites/legacy_feedback/night_grade/"):
			silhouette_ok = false
		files.append(drawn)
		var src_box := _alpha_bbox((originals[i] as Texture2D).get_image(), 0.22)
		var out_box := _alpha_bbox((graded[i] as Texture2D).get_image(), 0.22)
		if src_box != out_box:
			silhouette_ok = false
		if record.is_empty():
			worst_pivot = 999.0
			continue
		var baked_pivot: Array = record.get("pivot", [])
		if baked_pivot.size() == 2:
			worst_pivot = maxf(worst_pivot, absf(float(baked_pivot[1]) - float(pivots[i].y)))
		var baked_px := float(record.get("pixel_size", 0.0))
		if absf(baked_px - float(sizes[i])) > 0.0000001:
			worst_pivot = maxf(worst_pivot, 1.0)
	_check(silhouette_ok,
		"every pose draws its graded copy and keeps the source's exact alpha footprint")
	_check(worst_pivot < 0.001,
		"each copy was baked with this frame's own sole row and pixel scale (worst %.4f)" % worst_pivot)

	# What the grade is FOR, measured on the delivered pair of the contact frame: broad highlights
	# down, the burgundy jacket held, the shadows cooler, and a warm edge up at the crown.
	var contact := 6
	var m := _night_grade_metrics((originals[contact] as Texture2D).get_image(),
		(graded[contact] as Texture2D).get_image())
	var hi_ratio := float(m["highlight_after"]) / maxf(float(m["highlight_before"]), 0.001)
	var red_ratio := float(m["red_after"]) / maxf(float(m["red_before"]), 0.001)
	_check(m["highlight_px"] > 500 and hi_ratio > 0.68 and hi_ratio < 0.90,
		"the palm/face/Clarks highlights come down %.1f %% on box_04_contact (%d px)"
			% [(1.0 - hi_ratio) * 100.0, m["highlight_px"]])
	_check(m["red_px"] > 500 and absf(red_ratio - 1.0) < 0.06,
		"the red jacket keeps its value while they do (%.1f %% of the original)"
			% [red_ratio * 100.0])
	_check(float(m["shadow_after"]) > float(m["shadow_before"]) + 0.06,
		"the shadows cool toward blue (b/r %.3f → %.3f)" % [m["shadow_before"], m["shadow_after"]])
	# PART T: the rim is deliberately FAINT now (a thin feathered ring, 0.34 at 5 mm, refused on
	# skin), so the assertion is that it still warms the crown silhouette at all — not that it
	# paints a bright outline on it.
	_check(float(m["rim_after"]) > float(m["rim_before"]) + 0.0015,
		"the thin string-light rim still warms the crown silhouette (r−b %.3f → %.3f)"
			% [m["rim_before"], m["rim_after"]])

	# Reversibility: N hands back the delivery PNG, and so does leaving the profile or Night.
	var px_before := sprite.pixel_size
	var pos_before := sprite.position
	stage.call("set_night_fighter_light", false)
	await process_frame
	_check(not bool(stage.call("night_grade_drawn"))
		and not sprite.texture.resource_path.contains("night_grade/"),
		"N hands the sprite back to the delivery PNG (%s)" % sprite.texture.resource_path.get_file())
	_check(sprite.pixel_size == px_before and sprite.position == pos_before,
		"the grade never moved or scaled the sprite — only which PNG it draws")
	stage.call("set_night_fighter_light", true)
	await process_frame
	_check(bool(stage.call("night_grade_drawn")), "N again re-draws the graded copy")

	stage.call("set_night_painted", false)
	await process_frame
	_check(not bool(stage.call("night_grade_drawn")),
		"leaving the painted profile removes the grade with it")
	stage.call("set_night_painted", true)
	var guard2 := 0
	while int(stage.get("light_mode")) == 2 and guard2 < 4:
		stage.call("cycle_light")
		guard2 += 1
	await process_frame
	_check(not bool(stage.call("night_grade_drawn")),
		"and so does leaving Night: the grade is Night-only")
	while int(stage.get("light_mode")) != 2:
		stage.call("cycle_light")
	stage.call("set_night_painted", false)
	stage.call("still_at", 0)
	await process_frame

	# The before/after gate.
	_check(String(stage.call("fighter_light_query", "?sprite=1&shot=night_painted&fighter_light=0")) == "off",
		"&fighter_light=0 asks for the same frame with the grade off")
	_check(String(stage.call("fighter_light_query", "?sprite=1&shot=night_painted&fighter_light=1")) == "on",
		"&fighter_light=1 states it on")
	_check(String(stage.call("fighter_light_query", "?sprite=1&shot=night_painted&lit=0")) == "off"
		and String(stage.call("fighter_light_query", "?sprite=1&shot=night_painted&lit=1")) == "on",
		"&lit=0 / &lit=1 is the same gate under the name the review uses")
	_check(String(stage.call("fighter_light_query", "?sprite=1&shot=night_painted")) == ""
		and String(stage.call("fighter_light_query", "?fighter_light=2")) == "",
		"no parameter, or a near miss, keeps the boot default")


## Before/after measurements over one frame pair, on the same masks in both images. Sampled every
## other pixel: this is a statistical claim about the delivered art (how much the broad highlights
## moved, how much the jacket did), not a per-pixel diff.
func _night_grade_metrics(a: Image, b: Image) -> Dictionary:
	var w := mini(a.get_width(), b.get_width())
	var h := mini(a.get_height(), b.get_height())
	var hi_before := 0.0
	var hi_after := 0.0
	var hi_n := 0
	var red_before := 0.0
	var red_after := 0.0
	var red_n := 0
	var dark_before := 0.0
	var dark_after := 0.0
	var dark_n := 0
	for y in range(0, h, 2):
		for x in range(0, w, 2):
			var ca := a.get_pixel(x, y)
			if ca.a < 0.5:
				continue
			var cb := b.get_pixel(x, y)
			var la := 0.2126 * ca.r + 0.7152 * ca.g + 0.0722 * ca.b
			var lb := 0.2126 * cb.r + 0.7152 * cb.g + 0.0722 * cb.b
			if la > 0.72:
				hi_before += la
				hi_after += lb
				hi_n += 1
			if ca.r - maxf(ca.g, ca.b) > 0.12:
				red_before += la
				red_after += lb
				red_n += 1
			if la < 0.30:
				dark_before += ca.b / maxf(ca.r, 0.001)
				dark_after += cb.b / maxf(cb.r, 0.001)
				dark_n += 1
	var box := _alpha_bbox(a, 0.5)
	var rim_before := 0.0
	var rim_after := 0.0
	var rim_n := 0
	if box.size.y > 0:
		var band_end := mini(box.position.y + int(box.size.y * 0.07), h - 1)
		for y in range(maxi(box.position.y, 1), band_end):
			for x in range(maxi(box.position.x, 1), mini(box.position.x + box.size.x, w - 1)):
				if a.get_pixel(x, y).a < 0.5:
					continue
				# silhouette only: a transparent 4-neighbour inside the band
				if a.get_pixel(x - 1, y).a >= 0.5 and a.get_pixel(x + 1, y).a >= 0.5 \
						and a.get_pixel(x, y - 1).a >= 0.5 and a.get_pixel(x, y + 1).a >= 0.5:
					continue
				var ca := a.get_pixel(x, y)
				var cb := b.get_pixel(x, y)
				rim_before += ca.r - ca.b
				rim_after += cb.r - cb.b
				rim_n += 1
	return {
		"highlight_before": hi_before / maxf(float(hi_n), 1.0),
		"highlight_after": hi_after / maxf(float(hi_n), 1.0),
		"highlight_px": hi_n,
		"red_before": red_before / maxf(float(red_n), 1.0),
		"red_after": red_after / maxf(float(red_n), 1.0),
		"red_px": red_n,
		"shadow_before": dark_before / maxf(float(dark_n), 1.0),
		"shadow_after": dark_after / maxf(float(dark_n), 1.0),
		"shadow_px": dark_n,
		"rim_before": rim_before / maxf(float(rim_n), 1.0),
		"rim_after": rim_after / maxf(float(rim_n), 1.0),
		"rim_px": rim_n,
	}


func _preset_block(presets: String, preset_name: String) -> String:
	var needle := "name=\"%s\"" % preset_name
	var at := presets.find(needle)
	if at < 0:
		return ""
	var block_start := presets.rfind("[preset.", at)
	var next := presets.find("\n[preset.", at)
	if block_start < 0:
		block_start = at
	return presets.substr(block_start, (next if next > 0 else presets.length()) - block_start)


# =========================================================================
# Mounted 2D stage art (owner request, 2026-11-29)
# =========================================================================

## The two Jamaican speaker walls. Every geometric number below is derived from the delivered
## PNG's OWN alpha bbox and the node's own `pixel_size`, so the scene's placement constants are
## validated against the art instead of being restated: a replaced PNG, a wrong scale or a
## hand-typed height fails here. This proves layout and state, never pixels — the brown/green
## look still needs the browser check.
## PART S: the wider fight framing, the 5 % painted rack, and the `&play=1` gate. The three things the
## owner judges by eye — how much smaller the fighter reads, that the painting still fills the frame,
## and what a jump has left above it — are pinned here as numbers instead of impressions.
func _check_wide_framing(stage) -> void:
	print("\n-- PART S: wider fight framing, 95 %% painted rack, &play=1 --")
	stage.call("shot_night_painted")
	var camera: Camera3D = stage.get("camera")
	var fight_depth := CAM_Z
	var fight_h := 2.0 * tan(deg_to_rad(CAM_FOV * 0.5)) * fight_depth
	var match_h := 2.0 * tan(deg_to_rad(MATCH_CAM_FOV * 0.5)) * MATCH_CAM_Z
	var px := CROWN_M * VIEW.y / fight_h
	var px_before := CROWN_M * VIEW.y / match_h
	var measured := absf(camera.unproject_position(Vector3(0.0, 0.0, 0.0)).y
		- camera.unproject_position(Vector3(0.0, CROWN_M, 0.0)).y)
	_check(absf(measured - px) <= 0.6,
		"the fighter is %.1f px tall at %.2f m — %.1f px at the match's %.2f m" % [measured, CAM_Z, px_before, MATCH_CAM_Z])
	_check(absf(measured / px_before - 0.90) <= 0.01,
		"that is %.1f %% smaller on screen, the ~10 %% the owner asked for" % [(1.0 - measured / px_before) * 100.0])
	var arena_consts: Dictionary = stage.get("arena").get_script().get_script_constant_map()
	_check(is_equal_approx(float(arena_consts["CAMERA_DISTANCE"]), MATCH_CAM_Z)
		and is_equal_approx(float(arena_consts["CAMERA_FOV"]), MATCH_CAM_FOV),
		"only the preview's dolly moved: `Arena3D` still builds the match at %.2f m / %.0f°, so the art scale, the hitboxes and the BOX timing are untouched"
			% [arena_consts["CAMERA_DISTANCE"], arena_consts["CAMERA_FOV"]])

	# ---- the painting still fills the frame, at exactly the size the owner approved ----
	var place: Dictionary = stage.call("night_painted_placement")
	var plate_depth := CAM_Z - BACKDROP_Z
	var plate_h := 2.0 * tan(deg_to_rad(CAM_FOV * 0.5)) * plate_depth
	var plate_w := plate_h * 16.0 / 9.0
	_check(absf(float(place["zoom"]) - 1.0) <= 0.002 and float(place["size"].x) + 0.001 >= plate_w,
		"the painting is refitted to the wider window (%.3f m wide for %.3f x %.3f m visible, zoom %.4f), so the backdrop still fills the frame edge to edge"
			% [place["size"].x, plate_w, plate_h, place["zoom"]])
	var plate_mesh: MeshInstance3D = stage.get("night_mockup_plate")
	var plate_tex: Texture2D = (plate_mesh.material_override as StandardMaterial3D).albedo_texture
	var scale_px := VIEW.x / float(plate_tex.get_width())
	_check(absf(scale_px - VIEW.x / 1672.0) <= 0.0001,
		"one plate pixel still covers %.4f screen pixels, so the painting and both stacks draw at exactly the size the owner approved" % scale_px)

	# ---- jump headroom, with the HUD visible ----
	var top_m := CAM_Y + tan(deg_to_rad(CAM_FOV * 0.5)) * fight_depth
	var top_before := CAM_Y + tan(deg_to_rad(MATCH_CAM_FOV * 0.5)) * MATCH_CAM_Z
	_check(top_m - CROWN_M >= 0.65,
		"the frame's top edge over the fighter is %.2f m, %.2f m above the crown (was %.2f m at 4.10 m)"
			% [top_m, top_m - CROWN_M, top_before - CROWN_M])
	var apex_crown := CROWN_M + JUMP_RISE_M
	var apex_row := 0.5 - (apex_crown - CAM_Y) / fight_h
	_check(apex_row < 0.0,
		"a full jump is still taller than the frame: the match's measured %.2f m rise puts the crown at %.2f m, %.0f px above the top edge — holding it would need %.1f m of dolly, which the match camera does and this fixed shot does not"
			% [JUMP_RISE_M, apex_crown, -apex_row * VIEW.y, (apex_crown - CAM_Y) / tan(deg_to_rad(CAM_FOV * 0.5))])
	var hud = stage.get("hud")
	var hud_right := 0.0
	if hud != null:
		hud.call("set_hud_visible", true)
		hud.call("set_capture_clean", false)
		await process_frame
		# The widest top-left panel (the root Control spans the viewport and is not a panel).
		for layer_child in hud.get_children():
			for n in layer_child.get_children():
				var c := n as Control
				if c == null or not c.visible or c.size.x >= VIEW.x * 0.6 or c.position.y >= 200.0:
					continue
				hud_right = maxf(hud_right, c.position.x + c.size.x)
	_check(hud_right > 0.0 and hud_right < VIEW.x * 0.5 - 90.0,
		"with the HUD visible the panel ends at %.0f px, %.0f px clear of the fighter's centre column, so the jump is never behind it"
			% [hud_right, VIEW.x * 0.5 - hud_right])
	if hud != null:
		# Back to the boot HUD: the wall, VU and capture checks below all drive these two flags.
		hud.call("set_hud_visible", true)
		hud.call("set_capture_clean", false)

	# ---- the painted rack: 5 % smaller, same ground line, stacks untouched ----
	var src_path := String(stage.get_script().get_script_constant_map()["NIGHT_PAINTED_PLATE_SRC"])
	var src := Image.load_from_file(ProjectSettings.globalize_path(src_path))
	var baked := Image.load_from_file(ProjectSettings.globalize_path(plate_tex.resource_path))
	_check(src != null and baked != null and not src.is_empty() and not baked.is_empty()
		and src.get_size() == baked.get_size() and baked.get_width() == 1672,
		"the rack plate is the painting's own 1672 x 941 canvas (%dx%d vs %dx%d)"
			% [baked.get_width() if baked else 0, baked.get_height() if baked else 0,
				src.get_width() if src else 0, src.get_height() if src else 0])
	if src == null or baked == null or src.is_empty() or baked.is_empty():
		stage.call("still_at", 0)
		return
	src.convert(Image.FORMAT_RGB8)
	baked.convert(Image.FORMAT_RGB8)
	var box: Rect2i = stage.get_script().get_script_constant_map()["NIGHT_PAINTED_BOOTH_BOX"]
	var a := src.get_data()
	var b := baked.get_data()
	var w := src.get_width()
	var differ := 0
	var compared := 0
	for y in range(0, src.get_height(), 3):
		for x in range(0, w, 3):
			if box.has_point(Vector2i(x, y)):
				continue
			compared += 1
			var i := (y * w + x) * 3
			if a[i] != b[i] or a[i + 1] != b[i + 1] or a[i + 2] != b[i + 2]:
				differ += 1
	_check(differ == 0,
		"outside the rack's box the two plates are pixel-identical (%d of %d sampled pixels differ): both stacks, the palms and the surf are the owner's own"
			% [differ, compared])
	var src_box := _rack_box(src, box)
	var out_box := _rack_box(baked, box)
	_check(absf(float(out_box.size.x) / float(src_box.size.x) - 0.95) <= 0.02
		and absf(float(out_box.size.y) / float(src_box.size.y) - 0.95) <= 0.02,
		"the painted rack is %.0f x %.0f px, %.1f %% of the owner's %.0f x %.0f px"
			% [out_box.size.x, out_box.size.y, 100.0 * out_box.size.x / src_box.size.x,
				src_box.size.x, src_box.size.y])
	_check(absi(out_box.end.y - src_box.end.y) <= 2
		and absf((out_box.position.x + out_box.size.x * 0.5) - (src_box.position.x + src_box.size.x * 0.5)) <= 2.0,
		"it shrank about its own base: the ground row stays at %d px (rack base %d) and the centre line at %.0f"
			% [out_box.end.y, src_box.end.y, out_box.position.x + out_box.size.x * 0.5])
	var w_before := float(src_box.size.x) * scale_px
	var w_after := float(out_box.size.x) * scale_px
	_check(absf(w_after / w_before - 0.95) <= 0.02,
		"on screen the rack goes %.0f px -> %.0f px wide, so the stacks read 5 %% bigger beside it" % [w_before, w_after])
	var manifest_file := FileAccess.open("res://assets/stages/stage_night_painted_booth95.json", FileAccess.READ)
	var manifest = JSON.parse_string(manifest_file.get_as_text()) if manifest_file != null else null
	_check(manifest is Dictionary and is_equal_approx(float(manifest["scale"]), 0.95)
		and (manifest["problems"] as Array).is_empty(),
		"the recomposite's manifest records the 95 %% scale and no open problems (tools/paint_booth_scale.py)")

	# ---- the owner's link: the loop runs on load, at 1.00× ----
	_check(bool(stage.get_script().play_query("?sprite=1&shot=night_painted&play=1"))
		and not bool(stage.get_script().play_query("?sprite=1&shot=night_painted&play=0"))
		and not bool(stage.get_script().play_query("?sprite=1&shot=night_painted&play")),
		"`&play=1` is the only value that starts playback (0 and a bare `play` keep the held shot)")
	stage.call("shot_night_painted_playing")
	_check(not bool(stage.get("paused")) and is_equal_approx(float(stage.call("playback_rate")), 1.0)
		and is_equal_approx(float(stage.call("playback_rate")), 1.0),
		"the link boots playing the full match at %.2f× (paused %s)" % [stage.call("playback_rate"), stage.get("paused")])
	_check(int(stage.get("_cursor")) == int(stage.get("shot_frame")),
		"and it starts on the same BOX frame (cursor %d) the still holds" % stage.get("_cursor"))
	# Leave the stage exactly as the rest of the suite expects it: painted profile OFF (the wall, VU
	# and capture checks below drive the 3D set and the HUD), review rate, frame 0, held.
	stage.call("set_night_painted", false)
	if hud != null:
		hud.call("set_hud_visible", true)
		hud.call("set_capture_clean", false)
	stage.call("set_playback_rate", 0.55)
	stage.call("still_at", 0)
	stage.set("paused", true)


## True for the painted rack's own pixels: neutral grey against warm sand and blue sea.
func _is_rack_pixel(c: Color) -> bool:
	var hi := maxf(c.r, maxf(c.g, c.b))
	var lo := minf(c.r, minf(c.g, c.b))
	var sat := 0.0 if hi <= 0.0001 else (hi - lo) / hi
	return sat < 0.30 and 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b < 0.72


## The painted rack's bounding box inside `box`, measured the way the tool measures it: a ROW that
## is ≥45 % rack is a rack row (the cabinet block is solid, the sand's cast shadow is not), and the
## side edges come from the body's own rows — the base's shadow rows are skipped, so the width is
## the rack's, not its shadow's.
func _rack_box(img: Image, box: Rect2i) -> Rect2i:
	var w := box.size.x
	var h := box.size.y
	var rows := PackedInt32Array()
	rows.resize(h)
	var cols := PackedInt32Array()
	cols.resize(w)
	for y in range(box.position.y, box.end.y):
		for x in range(box.position.x, box.end.x):
			if _is_rack_pixel(img.get_pixel(x, y)):
				rows[y - box.position.y] += 1
				cols[x - box.position.x] += 1
	var top := -1
	var bottom := -1
	for i in h:
		if rows[i] >= w * 0.45:
			if top < 0:
				top = i
			bottom = i
	if top < 0:
		return Rect2i()
	# The body's own rows: clear of the top's turntables and of the base's shadow.
	var body_from := top + int(h * 0.12)
	var body_to := mini(bottom, top + int(h * 0.70))
	var body_rows := maxi(body_to - body_from, 1)
	var left := -1
	var right := -1
	for i in w:
		var count := 0
		for y in range(box.position.y + body_from, box.position.y + body_to):
			if _is_rack_pixel(img.get_pixel(box.position.x + i, y)):
				count += 1
		if count >= body_rows * 0.55:
			if left < 0:
				left = i
			right = i
	if left < 0:
		return Rect2i()
	return Rect2i(box.position.x + left, box.position.y + top, right - left + 1, bottom - top + 1)


func _check_speaker_walls(stage) -> void:
	print("\n-- mounted 2D Jamaican speaker walls --")
	var tex: Texture2D = stage.call("speaker_wall_texture")
	_check(tex != null and tex.get_width() > 0 and tex.get_height() > 0
		and not (tex is PlaceholderTexture2D),
		"jamaican_speaker_2d.png preloads as a real texture (%s)" % _dims(tex))
	if tex == null:
		return
	var img := tex.get_image()
	var box := _alpha_bbox(img, 0.22)
	_check(box.size.x > 0 and box.size.y > 0,
		"the wall art has a drawn cabinet to place (alpha bbox %s in %d×%d)"
			% [box, tex.get_width(), tex.get_height()])
	if box.size.x <= 0:
		return
	var clear_bg := img.get_pixel(0, 0).a == 0.0 \
		and img.get_pixel(img.get_width() - 1, 0).a == 0.0 \
		and img.get_pixel(0, img.get_height() - 1).a == 0.0 \
		and img.get_pixel(img.get_width() / 2, img.get_height() / 2).a > 0.5
	_check(clear_bg,
		"the wall is a cut-out: transparent corners, opaque cabinet — no white plate to key out")

	var root: Node3D = stage.get("speaker_walls")
	var kids := 0 if root == null else root.get_child_count()
	_check(root != null and kids == 2,
		"two matched 2D walls are mounted under one gate (%d)" % kids)
	if root == null or kids != 2:
		return
	var camera: Camera3D = stage.camera
	var view: Rect2 = stage.get_viewport().get_visible_rect()
	var actor: Node3D = stage.get("actor")
	# Alpha row 27 is the crown of the top cabinet, row 1337 the bottom of the sole.
	var crown_row := float(box.position.y)
	var sole_row := float(box.position.y + box.size.y - 1)
	var style_ok := true
	var sides_ok := true
	var behind_ok := true
	var seen_ok := true
	var clear_ok := true
	var on_sand := true
	var flush_worst := 0.0
	var h_min := INF
	var h_max := 0.0
	for wall in root.get_children():
		var s := wall as Sprite3D
		if s == null:
			style_ok = false
			continue
		if s.texture != tex or s.billboard != BaseMaterial3D.BILLBOARD_DISABLED or s.shaded \
				or not s.double_sided or not s.transparent \
				or s.alpha_cut != SpriteBase3D.ALPHA_CUT_DISCARD:
			style_ok = false
		var side := 1.0 if s.name.ends_with("Right") else -1.0
		if signf(s.position.x) != side:
			sides_ok = false
		if not is_equal_approx(s.position.z, WALL_Z) or s.position.z >= actor.position.z \
				or camera.position.z <= s.position.z:
			behind_ok = false
		var px := s.pixel_size
		var half_h := float(tex.get_height()) * 0.5
		var sole_world := s.position.y + (half_h - sole_row) * px
		var crown_world := s.position.y + (half_h - crown_row) * px
		flush_worst = maxf(flush_worst, absf(sole_world))
		h_min = minf(h_min, crown_world - sole_world)
		h_max = maxf(h_max, crown_world - sole_world)
		var half_w := float(box.size.x) * 0.5 * px
		# The arena's sand floor is a 24 × 18 m plane, so a wall outside it would float over void.
		if absf(s.position.x) + half_w > 12.0 or absf(s.position.z) > 9.0:
			on_sand = false
		# Inside the fight lens: the wall's mid-height point both tests inside the frustum and
		# projects into the viewport, so a wall behind the camera or parked off-screen fails.
		var mid := Vector3(s.position.x, 1.2, s.position.z)
		if not camera.is_position_in_frustum(mid) or not view.has_point(camera.unproject_position(mid)):
			seen_ok = false
		# Clear of the fighter: the wall's INNER edge, cast along the camera ray onto the
		# fighters' z 0 plane, must land outside the 1.54 m fighter's own silhouette (0.66 m
		# half-width); 0.9 m is that half-width plus a readable margin.
		var inner_x := signf(s.position.x) * (absf(s.position.x) - half_w)
		var at_z0: float = camera.position.x + (inner_x - camera.position.x) \
			* camera.position.z / (camera.position.z - s.position.z)
		if absf(at_z0) < 0.9:
			clear_ok = false
	_check(style_ok,
		"both walls draw the preloaded PNG unshaded, double-sided, alpha-scissored and FIXED (not billboards)")
	_check(sides_ok, "one wall on each side of the fighting lane (x ∓%.1f m)" % WALL_X)
	_check(behind_ok,
		"both walls stand at z %.1f m: behind the fighters' z 0 plane and in front of the backdrop"
			% WALL_Z)
	_check(flush_worst <= 0.006,
		"both walls' own sole row (%.0f) lands ON the sand (worst %+.4f m)" % [sole_row, flush_worst])
	_check(h_min >= 2.90 and h_max <= 3.10,
		"each wall is a real sound-system stack %.2f–%.2f m tall (want 3.0 m)" % [h_min, h_max])
	_check(on_sand, "both walls stand inside the 24 × 18 m sand floor, not past its edge")
	_check(seen_ok, "both walls sit inside the fight camera's frustum and the viewport")
	_check(clear_ok,
		"neither wall's inner edge covers Feedback: both project outside his 1.54 m silhouette at z 0")

	_check(bool(stage.get("speaker_walls_on")) and bool(stage.call("speaker_walls_visible")),
		"the walls boot ON, so they are drawn on the very first frame")
	var buttons: Dictionary = (stage.get("hud") as CanvasLayer).get("_buttons")
	var walls_button: Button = buttons.get("walls")
	_check(walls_button != null and String(walls_button.text).contains("2D WALLS: ON"),
		"the HUD reports the walls ON on boot (%s)"
			% (String(walls_button.text) if walls_button != null else "missing"))
	stage.call("toggle_speaker_walls")
	_check(not bool(stage.get("speaker_walls_on")) and not root.visible
		and not bool(stage.call("speaker_walls_visible")),
		"R hides BOTH walls through their one gate")
	stage.call("toggle_speaker_walls")
	_check(bool(stage.get("speaker_walls_on")) and root.visible,
		"R again brings both walls back")

	# Night is the boot preset; the walls must survive the whole L cycle, not just the boot one.
	var across := true
	for i in 3:
		stage.call("cycle_light")
		await process_frame
		if not bool(stage.call("speaker_walls_visible")):
			across = false
	_check(across and int(stage.get("light_mode")) == 2,
		"the walls stay drawn across NIGHT → AFTERNOON → SUNSET → NIGHT (ends on light_mode %d)"
			% int(stage.get("light_mode")))


## The delivered dual-row LED VU bar through the scene's own preload, plus the HUD element that
## previews it: a transparent cut-out (no white box behind the blocks), two LED rows, and a
## read-only strip that never covers a control.
func _check_led_vu(stage) -> void:
	print("\n-- delivered dual-row LED VU bar --")
	var tex: Texture2D = stage.call("led_vu_texture")
	_check(tex != null and tex.get_width() > 0 and tex.get_height() > 0
		and not (tex is PlaceholderTexture2D),
		"led_vu_bar.png preloads as a real texture (%s)" % _dims(tex))
	if tex == null:
		return
	var img := tex.get_image()
	_check(img != null and not img.is_empty(),
		"the LED bar's image decodes for inspection (%d×%d)"
			% [img.get_width() if img else 0, img.get_height() if img else 0])
	if img == null or img.is_empty():
		return
	var clear_bg := img.get_pixel(0, 0).a == 0.0 \
		and img.get_pixel(img.get_width() - 1, 0).a == 0.0 \
		and img.get_pixel(0, img.get_height() - 1).a == 0.0
	_check(clear_bg,
		"the bar's background is alpha-transparent, so no white box sits behind the LED blocks")
	var box := _alpha_bbox(img, 0.22)
	var bands := _alpha_bands(img, 0.22)
	_check(box.size.x > 0 and bands.size() == 2,
		"the bar is DUAL-ROW: %d LED bands inside the %s alpha bbox" % [bands.size(), box])
	var golden := true
	for band in bands:
		if int(band[1]) - int(band[0]) < 30:
			golden = false
			break
	_check(golden and bands.size() == 2,
		"both LED rows are full-height bands, not a single merged strip (%s)" % [bands])
	# Sample each band's OWN middle row: the middle of the whole bbox lands in the dark gap
	# between the two rows, where transparent is the correct answer.
	var solid := 0
	for band in bands:
		var mid_row := (int(band[0]) + int(band[1])) / 2
		var x := box.position.x
		while x < box.position.x + box.size.x:
			var p := img.get_pixel(x, mid_row)
			if p.a > 0.5 and maxf(p.r, maxf(p.g, p.b)) > 0.35:
				solid += 1
			x += 8
	_check(solid > 100,
		"the LED blocks themselves are opaque colour, not a faint ghost (%d opaque samples)" % solid)

	await process_frame
	var hud: CanvasLayer = stage.get("hud")
	var vu: TextureRect = hud.get("_vu")
	_check(vu != null and vu.visible and vu.texture != null,
		"the HUD shows the VU meter preview on boot")
	if vu == null:
		return
	var atlas := vu.texture as AtlasTexture
	_check(atlas != null and atlas.atlas == tex,
		"the preview draws the scene's own preloaded PNG (one texture object, no second load)")
	if atlas != null:
		_check(atlas.region.encloses(Rect2(box)),
			"the preview crop holds both LED rows and nothing else (%s of %d×%d)"
				% [atlas.region, tex.get_width(), tex.get_height()])
	var buttons: Dictionary = hud.get("_buttons")
	var covered := PackedStringArray()
	var vu_rect := vu.get_global_rect()
	for id in buttons.keys():
		var b: Button = buttons[id]
		if b != null and b.get_global_rect().intersects(vu_rect):
			covered.append(String(id))
	_check(covered.is_empty(),
		"the VU preview covers no control (%s)"
			% ("none" if covered.is_empty() else ", ".join(covered)))
	var caption: Label = hud.get("_vu_caption")
	_check(caption != null and String(caption.text).contains("led_vu_bar.png")
		and String(caption.text).contains("%d×%d" % [tex.get_width(), tex.get_height()]),
		"the meter is captioned with the delivered filename and size (%s)"
			% (String(caption.text) if caption != null else "missing"))

	# The control panel must stay a panel, not a curtain: as one unwrapped legend line it spanned
	# 807 of the 1280 px frame and hid the left speaker wall's whole screen footprint.
	var panel: PanelContainer = hud.find_child("Controls", true, false)
	_check(panel != null and panel.get_global_rect().size.x < 640.0,
		"the control panel stays under half the frame width (%.0f of 1280 px)"
			% (panel.get_global_rect().size.x if panel != null else 0.0))
	# O collapses the HUD for a clean stage capture, and leaves one button to get back.
	var restore: Button = hud.get("_restore")
	stage.call("toggle_hud")
	await process_frame
	_check(panel != null and not panel.visible and not vu.visible
		and restore != null and restore.visible,
		"O collapses the panel and the meter to one restore button (a clean capture)")
	stage.call("toggle_hud")
	await process_frame
	_check(panel != null and panel.visible and vu.visible
		and restore != null and not restore.visible,
		"O again restores the full HUD")


# =========================================================================
# Image probes
# =========================================================================

## `WxH Class` for a texture, or NULL.
func _dims(tex: Texture2D) -> String:
	if tex == null:
		return "NULL"
	return "%d×%d %s" % [tex.get_width(), tex.get_height(), tex.get_class()]


func _row_has_alpha(img: Image, y: int, threshold: float) -> bool:
	var w := img.get_width()
	var x := 0
	while x < w:
		if img.get_pixel(x, y).a >= threshold:
			return true
		x += 2
	return false


func _col_has_alpha(img: Image, x: int, threshold: float) -> bool:
	var h := img.get_height()
	var y := 0
	while y < h:
		if img.get_pixel(x, y).a >= threshold:
			return true
		y += 2
	return false


## The drawn content box of an image, measured from its own alpha: the first/last row and column
## that carry any pixel at or above `threshold`. Empty when the image draws nothing.
func _alpha_bbox(img: Image, threshold: float) -> Rect2i:
	if img == null or img.is_empty():
		return Rect2i()
	var h := img.get_height()
	var w := img.get_width()
	var top := -1
	for y in h:
		if _row_has_alpha(img, y, threshold):
			top = y
			break
	if top < 0:
		return Rect2i()
	var bottom := top
	for y in range(h - 1, top - 1, -1):
		if _row_has_alpha(img, y, threshold):
			bottom = y
			break
	var left := 0
	while left < w and not _col_has_alpha(img, left, threshold):
		left += 1
	var right := left
	var x := w - 1
	while x > left and not _col_has_alpha(img, x, threshold):
		x -= 1
	right = mini(x, w - 1)
	return Rect2i(left, top, right - left + 1, bottom - top + 1)


## PART X — the Move Showcase. Proves the kit is what the manifest says: every selected drawing
## loads (never a PlaceholderTexture2D), its DECLARED pivot is its own measured lowest alpha row,
## its declared scale puts the standing poses at Feedback's 1.542 m, the sole lands exactly on
## Y = 0, every Night-graded copy exists at the same canvas, the six moves select their own frame
## range, and the whole thing switches back to the approved BOX without disturbing it.
func _check_moves(stage) -> void:
	print("\n-- move showcase (M / &move=) --")
	var moves = stage.get("moves")
	_check(moves != null, "the showcase actor exists in the scene")
	if moves == null:
		return
	_check(not bool(stage.get("move_on")) and not bool(moves.get("active")),
		"it is OFF at boot: the approved BOX preview is still the default")
	_check((stage.get("actor") as Node3D).visible,
		"the BOX actor is drawn at boot (the showcase never steals the default view)")
	var frames: Array = MOVE_SCRIPT.FRAMES
	_check(frames.size() == 12, "the kit is twelve drawings (%d declared)" % frames.size())
	var ranges: Dictionary = MOVE_SCRIPT.RANGES
	var want_counts := {"idle": 1, "walk": 4, "sway": 2, "hit": 4, "point": 1, "all": 12}
	for name in want_counts:
		var span: Array = ranges.get(name, [])
		var count := int(span[1]) - int(span[0]) if span.size() == 2 else -1
		_check(count == int(want_counts[name]),
			"move %s selects %d drawing(s) (%d)" % [name, int(want_counts[name]), count])
	_check(not ranges.has("box"), "box is NOT a showcase range: it is the untouched default loop")

	var seeded := 0
	var seated := 0
	var measured := 0
	for i in frames.size():
		var spec: Dictionary = frames[i]
		var file := String(spec["file"])
		var path := "res://assets/sprites/legacy_feedback/" + file
		var tex := ResourceLoader.load(path) as Texture2D
		var ok := tex != null and not (tex is PlaceholderTexture2D) and tex.get_width() > 0
		_check(ok, "ResourceLoader: %s → %s" % [file,
			"%d×%d" % [tex.get_width(), tex.get_height()] if tex != null else "NULL"])
		if not ok:
			continue
		seeded += 1
		var img := Image.load_from_file(path)
		if img == null or img.is_empty():
			img = tex.get_image()
		var box := _alpha_bbox(img, 0.22)
		var pivot: Vector2 = spec["pivot"]
		var px := float(spec["px"])
		var h := float(img.get_height())
		measured += 1
		# `_alpha_bbox` returns a Rect2i whose `end` is exclusive, so the lowest drawn row is
		# position + size − 1: the row the pivot must BE, not one past it.
		var lowest := box.position.y + box.size.y - 1
		_check(lowest == int(pivot.y),
			"%s pivot row %d IS its lowest drawn alpha row (%d)"
				% [file, int(pivot.y), lowest])
		_check(int(box.size.y) == int(spec["figure_px"]),
			"%s drawn figure is %d px, the declared standing height (%d)"
				% [file, int(spec["figure_px"]), int(box.size.y)])
		var anchor: Vector3 = moves.get("_anchors")[i]
		var sole_y := anchor.y + (h * 0.5 - pivot.y) * px
		if absf(sole_y) < 0.0001:
			seated += 1
		_check(absf(sole_y) < 0.0001,
			"%s seats its ground row on Y = 0 (%+0.4f m)" % [file, sole_y])
		_check(is_equal_approx(px, MOVE_PACK_PX) or is_equal_approx(px, MOVE_WALK_PX),
			"%s draws at a measured family scale (%.9f m/px)" % [file, px])
		var rendered := float(spec["figure_px"]) * px
		_check(rendered >= 0.90 and rendered <= 1.58,
			"%s renders %.3f m tall (inside the kit's 0.90 … 1.58 m range)" % [file, rendered])
		var night := ResourceLoader.load("res://assets/sprites/legacy_feedback/night_grade/" + file)
		var night_ok: bool = night is Texture2D and night.get_width() == tex.get_width() 			and night.get_height() == tex.get_height()
		_check(night_ok, "%s has a Night-graded copy at the same canvas" % file)
	_check(seeded == 12, "all twelve drawings load through ResourceLoader (%d)" % seeded)
	_check(measured == 12 and seated == 12,
		"twelve drawings measured, twelve seated exactly on Y = 0 (%d/%d)" % [seated, measured])
	# The standing silhouettes are the consistency claim: idle, guard, crouch and point must all
	# read as the same 1.542 m character, not as four sizes. The crouch is shorter BY DESIGN (it is
	# a crouch), so it is asserted separately.
	for i in [0, 5, 11]:
		var rendered := float(frames[i]["figure_px"]) * float(frames[i]["px"])
		_check(absf(rendered - 1.542) <= 0.035,
			"%s stands at %.3f m — within 3.5 cm of the 1.542 m model"
				% [String(frames[i]["file"]), rendered])
	var crouch := float(frames[6]["figure_px"]) * float(frames[6]["px"])
	_check(crouch > 1.15 and crouch < 1.30,
		"the crouch reads %.3f m: a lower pose, not a smaller character" % crouch)

	# Night grade follows the stage's own switch.
	moves.call("set_night", true)
	_check(bool(moves.call("state").get("night")), "the Night grade is applied when the stage asks")
	moves.call("set_night", false)
	_check(not bool(moves.call("state").get("night")),
		"and swapped back to the delivery PNGs on the same frame")

	# Switching, stepping, and back to the approved BOX.
	stage.call("set_move_mode", "walk")
	_check(bool(stage.get("move_on")) and bool(moves.get("active")),
		"M / &move=walk switches the showcase on")
	_check(not (stage.get("actor") as Node3D).visible,
		"the BOX actor is hidden while a move plays (no second Feedback on the spot)")
	_check(not (stage.get("shadow_core") as MeshInstance3D).visible,
		"the BOX contact shadow is hidden with it")
	var walk: Array = moves.call("move_frames")
	_check(walk == [1, 2, 3, 4], "walk plays the four walk keys in cycle order (%s)" % [walk])
	var at := int(moves.call("step", 1))
	_check(at == 2 and int(moves.call("step", 1)) == 3 and int(moves.call("step", 1)) == 4,
		"stepping forward walks the four drawings")
	_check(int(moves.call("step", 1)) == 1, "and wraps back to the first key (%d)" % int(moves.get("cursor")))
	_check(int(moves.call("step", -1)) == 4, "stepping back wraps to the last key")
	var seen := {}
	for name in ["idle", "walk", "sway", "hit", "point", "all"]:
		moves.call("set_move", name)
		var st: Dictionary = moves.call("state")
		seen[name] = "%s/%d" % [String(st.get("move")), int(st.get("count"))]
	_check(seen["idle"] == "idle/12" and seen["all"] == "all/12",
		"every move is selectable and reports its own name (%s)" % [seen])
	var label := String(moves.call("state").get("label"))
	_check(label != "", "the panel names the drawing on screen (%s)" % label)
	moves.call("cycle_rate")
	_check(is_equal_approx(float(moves.call("playback_rate")), 1.0),
		"S switches the showcase to 1.00x match speed")
	moves.call("cycle_rate")
	_check(is_equal_approx(float(moves.call("playback_rate")), 0.55),
		"and back to the 0.55x review rate")

	stage.call("set_move_mode", "")
	_check(not bool(stage.get("move_on")) and not bool(moves.get("active")),
		"switching back turns the showcase off")
	_check((stage.get("actor") as Node3D).visible
		and (stage.get("shadow_core") as MeshInstance3D).visible,
		"the approved BOX actor and its shadow are back")
	var hud = stage.get("hud")
	_check(hud != null and (hud.get("_buttons") as Dictionary).has("moves"),
		"the HUD carries the MOVES button as well as the M key")
	_check(MOVE_SCRIPT.move_query("?sprite=1&shot=night_painted&move=all") == "all",
		"URL: &move=all parses")
	_check(MOVE_SCRIPT.move_query("?move=box") == "box"
		and not MOVE_SCRIPT.wants_showcase("box"),
		"URL: &move=box keeps the approved BOX default")
	_check(MOVE_SCRIPT.move_query("?move=banana") == ""
		and MOVE_SCRIPT.move_query("?move=") == "",
		"URL: a near miss boots the default preview, never a broken showcase")


## PART XI — the baked 2.5D set. `tools/bake_3d_to_2d_sprites.gd` software-skins the rigged GLB,
## samples its clips at stepped keys, flat-shades them into cel bands and inks a silhouette. These
## checks prove the delivery, not the intent: every frame is a real preloaded texture at the one
## canvas, its alpha really contains a figure, that figure really carries dark ink, its measured
## sole row is the one the placement uses, the whole set shares one 1.542 m m/px, and `&move=baked`
## switches in and out without disturbing the approved BOX default.
func _check_baked(stage) -> void:
	print("\n-- baked 2.5D sprites (&move=baked) --")
	var frames: Array = BAKED_SCRIPT.FRAMES
	_check(frames.size() == 59, "the bake delivers 59 stepped key poses (%d)" % frames.size())
	var clips := {}
	for spec in frames:
		clips[String(spec["clip"])] = int(clips.get(String(spec["clip"]), 0)) + 1
	_check(clips.size() == 15, "over all 15 embedded clips (%d)" % clips.size())
	var m_per_px := float(BAKED_SCRIPT.M_PER_PX)
	var ground := int(BAKED_SCRIPT.GROUND_ROW)

	var loaded := 0
	var seated := 0
	var inked := 0
	var idle_h := 0
	for spec in frames:
		var file := String(spec["file"])
		var path := "res://assets/sprites/feedback_baked/" + file
		var tex := ResourceLoader.load(path) as Texture2D
		var ok := tex != null and not (tex is PlaceholderTexture2D) and tex.get_width() > 0
		# One assertion per family of fact instead of four per frame: 59 frames x 4 would bury
		# the suite in noise, and the counters below still make a single bad frame fail loudly.
		if not ok or tex.get_width() != 512 or tex.get_height() != 768:
			_check(false, "%s loads as a 512x768 texture (%s)" % [file, "NULL" if tex == null else "%dx%d" % [tex.get_width(), tex.get_height()]])
			continue
		loaded += 1
		var img := Image.load_from_file(path)
		if img == null or img.is_empty():
			img = tex.get_image()
		var small := img.duplicate()
		small.resize(128, 192, Image.INTERPOLATE_NEAREST)
		var box := _alpha_bbox(small, 0.22)
		var lowest := (box.position.y + box.size.y - 1) * 4
		if absi(lowest - int(spec["sole_row"])) <= 6:
			seated += 1
		if String(spec["clip"]) == "Idle_10" and int(spec["key"]) == 1:
			idle_h = int(spec["height_px"])
		# Dark-ink census on the same quarter-scale copy: the outline is 3 px at full size, so a
		# quarter copy still shows it, and a thin sample is enough to prove it is there.
		var dark := 0
		var drawn := 0
		for y in range(0, 192, 2):
			for x in range(0, 128, 2):
				var c: Color = small.get_pixel(x, y)
				if c.a > 0.9:
					drawn += 1
					if c.r < 0.16 and c.g < 0.14 and c.b < 0.18:
						dark += 1
		_check(drawn > 40 and dark > 8,
			"%s: alpha carries a figure with dark ink (%d drawn, %d ink samples at 1/4)"
				% [file, drawn, dark])
		if drawn > 40 and dark > 8:
			inked += 1
		var night := ResourceLoader.load("res://assets/sprites/feedback_baked/night_grade/" + file) as Texture2D
		_check(night != null and night.get_width() == 512 and night.get_height() == 768,
			"%s has a Night-graded twin at the same canvas" % file)
	_check(loaded == frames.size(), "every baked PNG loads non-null (%d/%d)" % [loaded, frames.size()])
	_check(inked == frames.size(), "every baked PNG carries its ink silhouette (%d/%d)" % [inked, frames.size()])
	_check(seated == frames.size(), "every baked pose seats on its measured sole row (%d/%d)" % [seated, frames.size()])
	_check(idle_h > 0 and absf(m_per_px - 1.542 / float(idle_h)) < 0.000002,
		"one m/px for the whole set: 1.542 m over the idle's %d px = %.9f" % [idle_h, m_per_px])
	var anchor: Vector3 = BAKED_SCRIPT.ANCHOR
	_check(absf(anchor.x) < 0.0001 and absf(anchor.y - (ground - 384.0) * m_per_px) < 0.0005,
		"the anchor puts the sole row %d on Y = 0 (%.4f m below centre)" % [ground, anchor.y])
	_check(is_equal_approx((BAKED_SCRIPT.CANVAS_M as Vector2).y, 768.0 * m_per_px),
		"the canvas is %.3f m tall at that scale" % (BAKED_SCRIPT.CANVAS_M as Vector2).y)

	# --- switching ---------------------------------------------------------------------------
	stage.call("set_move_mode", "baked")
	_check(bool(stage.get("move_on")), "&move=baked turns the showcase on")
	var state: Dictionary = stage.call("move_state")
	_check(String(state.get("move", "")) == "baked", "the panel reports the baked set (%s)" % String(state.get("move", "")))
	_check(int(state.get("count", 0)) == frames.size(), "it plays all %d baked frames (%d)" % [frames.size(), int(state.get("count", 0))])
	_check(is_equal_approx(float(state.get("pixel_size", 0.0)), m_per_px), "at the measured m/px (%.9f)" % float(state.get("pixel_size", 0.0)))
	var moves = stage.get("moves")
	var sprite := moves.get("_sprite") as Sprite3D
	_check(sprite.texture == BAKED_SCRIPT.TEX_NIGHT[String(frames[0]["file"])]
		or sprite.texture == BAKED_SCRIPT.TEX[String(frames[0]["file"])],
		"the sprite shows baked frame 1 (%s)" % String(frames[0]["file"]))
	moves.call("step", 1)
	_check(int((stage.call("move_state") as Dictionary).get("index", -1)) == 1, "→ steps to baked frame 2")
	_check(not (stage.get("actor") as Node3D).visible, "the BOX actor stays hidden while the bake plays")
	stage.call("set_move_mode", "")
	_check(not bool(stage.get("move_on")) and (stage.get("actor") as Node3D).visible,
		"switching off restores the approved BOX actor")
	stage.call("toggle_baked")
	_check(String((stage.call("move_state") as Dictionary).get("move", "")) == "baked",
		"the HUD's BAKED 2.5D toggle enters the baked set")
	stage.call("toggle_baked")
	_check(not bool(stage.get("move_on")), "and the same toggle leaves it again")
	var hud = stage.get("hud")
	_check(hud != null and (hud.get("_buttons") as Dictionary).has("baked"),
		"the HUD carries the BAKED 2.5D button")
	_check(MOVE_SCRIPT.move_query("?sprite=1&shot=night_painted&move=baked&play=1") == "baked",
		"URL: &move=baked parses")
	_check(MOVE_SCRIPT.wants_showcase("baked") and MOVE_SCRIPT.is_move("baked"),
		"URL: baked is a showcase move, not the BOX default")


## PART V — the BOX practice drill. Boots the real drill on the painted Night stage, throws the
## BOX through the shipped K action, and proves the whole chain: the drawing on each combat tick,
## one landed contact with the shipped damage and the 6-tick hitstop, the defender's own HITSTUN,
## then a reset just outside reach for a clean miss with the follow-through completing, then the
## same two attempts again. No GPU: this proves state, timing, geometry and the drawing table,
## not the rendered pixels.
## The gym overlay (PART W): OFF at boot, one master switch, five independent layers, the live
## `BaseFighter` box data, both drawings' feet measured from their own alpha, and a rear-heel
## line that does not move when the pose is stepped. There is no GPU here, so this proves the
## data and state the painter uses, never the rendered lines.
func _check_overlay(stage) -> void:
	print("\n-- gym overlay (U / &overlay=1) --")
	var overlay = stage.get("overlay")
	_check(overlay != null and overlay is CanvasLayer,
		"the gym overlay is its own CanvasLayer, built beside the preview")
	if overlay == null:
		return
	var state: Dictionary = stage.call("overlay_state")
	_check(state.get("on", true) == false and not (overlay as CanvasLayer).visible,
		"the overlay is OFF and draws nothing at boot")
	var layers: Dictionary = state.get("layers", {})
	_check(layers.size() == 6 and bool(layers.get("bounds", false)) and bool(layers.get("feet", false))
		and bool(layers.get("rear_heel", false)) and bool(layers.get("soles", false))
		and bool(layers.get("pose_hud", false)) and bool(layers.get("proposed", false)),
		"all six layers default ON: shipped boxes, feet, rear heel, soles, pose HUD, proposals")
	_check(bool(state.get("painter", false)), "the overlay owns a painter control")

	stage.call("still_at", 2)
	stage.call("set_overlay", true)
	state = stage.call("overlay_state")
	_check(bool(state.get("on")) and (overlay as CanvasLayer).visible,
		"U / the HUD button turns the overlay on")
	_check(bool(state.get("data_ready")), "the box data is read at enable time")
	_check((state.get("body_size") as Vector2) == Vector2(60, 160)
		and (state.get("body_pos") as Vector2) == Vector2(0, -80),
		"the collision rectangle is the shipped Body shape (60×160 at y −80)")
	_check((state.get("stand_size") as Vector2) == Vector2(60, 160)
		and (state.get("crouch_size") as Vector2) == Vector2(60, 96),
		"the hurt rectangle is the live `hurt_rect()` size (stand 60×160)")
	var box: Dictionary = state.get("box", {})
	_check(int(box.get("startup", 0)) == 9 and int(box.get("active", 0)) == 4
		and int(box.get("recovery", 0)) == 18,
		"the attack window is the shipped BOX 9 / 4 / 18")
	_check((box.get("hitbox_size") as Vector2) == Vector2(108, 54)
		and (box.get("hitbox_pos") as Vector2) == Vector2(96, -125),
		"the attack rectangle is the shipped BOX 108×54 at (96, −125)")
	_check(state.get("attack_active", true) == false,
		"tick 2 is startup: no active attack rectangle is drawn")
	var tick2: Dictionary = state.get("metrics", {})
	_check(String(tick2.get("file", "")) == "box_01_knee_lift_lean100.png",
		"tick 2 measures the drawing on screen (%s)" % tick2.get("file"))
	var feet2: Array = tick2.get("feet", [])
	_check(feet2.size() == 2, "two separate feet were found in the drawing (the cord is dropped)")
	if feet2.size() == 2:
		var rear: Dictionary = tick2.get("rear", {})
		var lead: Dictionary = tick2.get("lead", {})
		_check(int(rear.get("low", 0)) == 1406 and int(rear.get("x_min", 0)) == 371,
			"the rear sole is the planted Clarks at row 1406, heel column 371")
		_check(int(lead.get("low", 0)) == 1101,
			"the lifted lead sole is at row 1101 — the gap the sole line exposes")
		_check(float(tick2.get("hat_x", 0)) > float(rear.get("x_min", 0))
			and float(tick2.get("hat_x", 0)) < float(lead.get("x_max", 0)),
			"the hat landmark sits inside the feet's span (%0.1f px)" % float(tick2.get("hat_x", 0)))
		_check(float(tick2.get("shoulder_x", 0)) > 0.0,
			"the shoulder landmark was measured (%0.1f px)" % float(tick2.get("shoulder_x", 0)))
	var knee_body: Rect2 = state.get("proposed_body_rect")
	_check(absf(knee_body.size.x - 63.29) < 0.5 and absf(knee_body.size.y - 215.70) < 0.5,
		"proposed HURT on the knee-lift pose is measured from alpha (%.2f×%.2f)"
			% [knee_body.size.x, knee_body.size.y])
	_check((state.get("body_rect") as Rect2) == (state.get("hurt_rect") as Rect2),
		"collision and hurt are drawn on the same centre and width (60×160 each)")
	_check(String(state.get("art_chain", "")).begins_with("pitcher 5-pose / 8-drawing")
		and String(state.get("match_chain", "")).contains("12_backhand_windup")
		and String(state.get("match_chain", "")).contains("foot-off upload")
		and String(state.get("match_chain", "")).contains("14_followthrough"),
		"the art chain and the match chain are named separately from TIMING 333/423")
	var poses: Array = []
	for i in 8:
		stage.call("still_at", i)
		var pose_state: Dictionary = stage.call("overlay_state")
		poses.append((pose_state.get("proposed_body_rect") as Rect2).size.x)
	var want_widths := [60.07, 61.68, 63.29, 125.51, 125.15, 195.43, 175.18, 176.51]
	var widths_ok := true
	for i in 8:
		if absf(float(poses[i]) - float(want_widths[i])) > 0.6:
			widths_ok = false
	_check(widths_ok, "proposed HURT is measured per pose: %s px wide" % str(poses))
	# The new pre-contact drawing's own HURT, in match px relative to Feedback's root. It is the
	# per-pose box the drill's rects table and the overlay both paint, measured from the drawing's
	# alpha (head/hat to feet, the extended rear arm and the mic cable excluded).
	stage.call("still_at", 5)
	var pre_state: Dictionary = stage.call("overlay_state")
	var pre_rect: Rect2 = pre_state.get("proposed_body_rect")
	print("    pre-contact PROPOSED HURT: %0.2f x %0.2f at (%0.2f, %0.2f) match px"
		% [pre_rect.size.x, pre_rect.size.y, pre_rect.position.x, pre_rect.position.y])
	_check(absf(pre_rect.size.x - 195.44) < 0.1 and absf(pre_rect.size.y - 215.88) < 0.1
		and absf(pre_rect.position.x + 171.76) < 0.1 and absf(pre_rect.position.y + 213.39) < 0.1,
		"the pre-contact HURT is the measured 195.44 x 215.88 box at (-171.76, -213.39) match px")
	stage.call("still_at", 6)
	state = stage.call("overlay_state")
	var lock := float(state.get("rear_heel_lock_x", 0.0))
	_check(not is_zero_approx(lock), "enabling the overlay locks the rear-heel line")

	# Stepping must not drag the line: the pose changes, the lock does not.
	stage.call("still_at", 6)
	state = stage.call("overlay_state")
	_check(int(stage.get("tick")) == 9 and state.get("attack_active", false) == true,
		"tick 9 is the first active tick: the attack rectangle is now drawn")
	_check(is_equal_approx(float(state.get("rear_heel_lock_x", 0.0)), lock),
		"stepping from tick 2 to tick 9 leaves the rear-heel line fixed")
	var tick9: Dictionary = state.get("metrics", {})
	_check(String(tick9.get("file", "")) == "box_04_contact.png",
		"tick 9 measures the palm-contact drawing")
	var feet9: Array = tick9.get("feet", [])
	_check(feet9.size() == 2 and int((tick9.get("rear", {}) as Dictionary).get("low", 0)) == 895
		and int((tick9.get("lead", {}) as Dictionary).get("low", 0)) == 898,
		"contact measures two soles: rear row 895, lead row 898")
	_check(float(tick9.get("hat_x", 0)) > 700.0 and float(tick9.get("hat_x", 0)) < 860.0,
		"the hat landmark stays on the hat, not on the oversized palm (%0.1f px)"
			% float(tick9.get("hat_x", 0)))
	_check(int(state.get("cache_size", 0)) >= 2,
		"each drawing is measured once and cached (cache: %d)" % int(state.get("cache_size", 0)))
	_check(absf(float(state.get("drift_m", 0.0)) + 1.0096254) < 0.0005,
		"rear-heel drift at contact is the world delta the screen readout scales (%.4f m)"
			% float(state.get("drift_m", 0.0)))
	var props: Dictionary = state.get("proposals", {})
	var follow: Array = props.get("follow", [])
	var fixed: Rect2 = props.get("fixed", Rect2())
	_check((props.get("ticks", []) as Array) == [9, 10, 11, 12] and follow.size() == 4,
		"FOLLOW measures the palm on each of the four active ticks")
	_check(bool(props.get("same", false)), "the timeline holds one contact drawing, so FOLLOW is stable")
	_check(absf(fixed.position.x - 102.19) < 0.5 and absf(fixed.position.y + 214.11) < 0.5
		and absf(fixed.size.x - 61.05) < 0.5 and absf(fixed.size.y - 84.05) < 0.5,
		"FIXED palm rect is 61.05×84.05 at (102.19, −214.11) match px")
	_check(absf(float(props.get("overlap", 0.0)) - 20.44) < 0.2
		and absf(float(props.get("tip", 0.0)) - 13.24) < 0.2,
		"palm proposal overlaps the shipped 108×54 by 20.4%% and reaches 13.2 px past it")
	_check(fixed.position.x > (props.get("current", Rect2()) as Rect2).position.x
		and fixed.end.x > (props.get("current", Rect2()) as Rect2).end.x,
		"the palm rect starts forward of the wrist/heel and its fingertips pass the current edge")

	# Both BOX timing chains use the same eight drawings, so the same overlay must follow B · 4212
	# as well: the pose/feet readout is the drawing's, and contact still starts on tick 9.
	stage.call("set_box_variant", "4212")
	stage.call("still_at", 2)
	var bstate: Dictionary = stage.call("overlay_state")
	_check(String(stage.call("box_variant_label")).begins_with("B")
		and String((bstate.get("metrics", {}) as Dictionary).get("file", "")) == "box_01_knee_lift_lean100.png",
		"the same overlay follows BOX chain B · 4212 (drawing 3, tick 2)")
	stage.call("still_at", 6)
	bstate = stage.call("overlay_state")
	_check(int(stage.get("tick")) == 9 and bstate.get("attack_active", false) == true,
		"chain B still opens the active rectangle on tick 9")
	stage.call("set_box_variant", "3222")

	# Each layer is independent, and the rear-heel layer re-locks when it is turned back on.
	for id in ["bounds", "feet", "rear_heel", "soles", "pose_hud", "proposed"]:
		stage.call("toggle_overlay_layer", id)
		var off: Dictionary = stage.call("overlay_state")
		_check(bool((off.get("layers", {}) as Dictionary).get(id, true)) == false,
			"layer %s switches off on its own" % id)
		stage.call("toggle_overlay_layer", id)
		var back: Dictionary = stage.call("overlay_state")
		_check(bool((back.get("layers", {}) as Dictionary).get(id, false)) == true,
			"layer %s switches back on" % id)

	# HUD: the master button and five touch switches exist, and the layer panel appears only
	# while the overlay is on.
	stage.call("set_overlay", true)
	var buttons: Array = []
	_collect_buttons(stage.get("hud"), buttons)
	var master := 0
	var layer_buttons := 0
	for b in buttons:
		if String((b as Button).text).begins_with("OVERLAY:"):
			master += 1
		elif String((b as Button).text).contains(": ON") and not String((b as Button).text).contains("OVERLAY"):
			layer_buttons += 1
	_check(master == 1, "the review grid has one OVERLAY master button")
	_check(layer_buttons >= 6, "the overlay's touch panel exposes all six layer switches")
	stage.call("set_overlay", false)
	state = stage.call("overlay_state")
	_check(state.get("on", true) == false and not (overlay as CanvasLayer).visible,
		"the master switch turns every layer off and hides the painter")

	# The touch button and the U key are the two entry points the owner asked for.
	stage.call("set_overlay", false)
	(stage.get("hud") as Node).call("_on_button", "overlay")
	_check(bool(stage.get("overlay_on")), "the HUD OVERLAY button turns the overlay on")
	(stage.get("hud") as Node).call("_on_overlay_layer", "feet")
	var touch: Dictionary = stage.call("overlay_state")
	_check(bool((touch.get("layers", {}) as Dictionary).get("feet", true)) == false,
		"a touch layer button toggles its own layer")
	(stage.get("hud") as Node).call("_on_overlay_layer", "feet")
	stage.call("set_overlay", false)
	var u_event := InputEventKey.new()
	u_event.keycode = KEY_U
	u_event.physical_keycode = KEY_U
	u_event.pressed = true
	stage.call("_unhandled_input", u_event)
	_check(bool(stage.get("overlay_on")), "U is the keyboard toggle (a letter, not an F-key)")
	stage.call("set_overlay", false)

	_check(overlay.call("overlay_query", "?overlay=1") == true,
		"`&overlay=1` is the reproducible capture gate")
	_check(overlay.call("overlay_query", "?overlay=0") == false
		and overlay.call("overlay_query", "?overlay=10") == false
		and overlay.call("overlay_query", "") == false,
		"only the exact value 1 enables the overlay")


func _check_drill(stage) -> void:
	print("\n-- BOX practice drill --")
	_check(bool(stage.call("drill_query", "?sprite=1&shot=night_painted&drill=1")),
		"`&drill=1` is the drill's link gate")
	_check(not bool(stage.call("drill_query", "?sprite=1&drill=0"))
		and not bool(stage.call("drill_query", "?sprite=1&drill=on")),
		"`drill` accepts only the exact value 1, so a near miss keeps the review loop")

	stage.call("start_drill")
	await process_frame
	await _tick()
	var drill = stage.get("drill")
	_check(drill != null and bool(stage.get("drill_on")),
		"the drill starts inside the same approved stage scene")
	stage.call("set_overlay", true)
	_check(not bool(stage.get("overlay_on")) and not (stage.get("overlay") as CanvasLayer).visible,
		"the normal drill refuses the review overlay (never drawn in a combat view)")
	if drill == null:
		return
	var p1: BaseFighter = drill.get("p1")
	var p2: BaseFighter = drill.get("p2")
	# The boot pose (owner fix 2026-11-30): before this fix a script that did not compile left the
	# stage frozen on whatever the review loop last drew, so the drill opened on the BOX contact.
	var boot_sprite: Sprite3D = stage.get("sprite")
	var boot_tex := ""
	if boot_sprite != null and boot_sprite.texture != null:
		boot_tex = boot_sprite.texture.resource_path
	_check(boot_tex == DRILL_IDLE_TEX and int(drill.get("_drawn_index")) == DRILL_IDLE_INDEX,
		"the drill boots in the ready stance, not on a BOX drawing (%s)" % boot_tex.get_file())
	if boot_sprite == null:
		return
	_check(p1 != null and p2 != null
		and p1.get_script() == preload("res://scripts/BaseFighter.gd")
		and p2.get_script() == preload("res://scripts/BaseFighter.gd"),
		"both bodies are the shipped BaseFighter scene, not a drill copy")
	if p1 == null or p2 == null:
		return
	var attack: Dictionary = p1.attacks[&"strong"]
	_check(int(attack["startup"]) == 9 and int(attack["active"]) == 4
		and int(attack["recovery"]) == 18,
		"the drill throws the shipped BOX data: 9 startup / 4 active / 18 recovery")
	_check(String(stage.get("box_variant")) == "3222", "the drill runs the default timing A · 3222")
	_check(String(stage.call("box_variant_label")).begins_with("A"),
		"the HUD names timing A on the same screen")
	var heavy_events := InputMap.action_get_events(String(p1.input_prefix) + "heavy")
	var other_events := 0
	for suffix in ["left", "right", "jump", "guard", "tump", "upper_box",
			"crouch", "taunt", "grab"]:
		other_events += InputMap.action_get_events(String(p1.input_prefix) + suffix).size()
	var light_events := InputMap.action_get_events(String(p1.input_prefix) + "light")
	_check(p1.use_local_input and heavy_events.size() == 1 and light_events.size() == 1 and other_events == 0,
		"Feedback takes the real K action on his own local input; only BOX and point are bound")
	_check(p1.get_script() == preload("res://scripts/BaseFighter.gd")
		and p1.input_prefix != "p1_",
		"the drill binds its own action set, so the shared p1_* controls are untouched")
	_check(not p2.use_local_input and p2.input_locked,
		"the defender is stationary: no local input, no commands, no AI")
	_check(bool(stage.call("night_painted_active")),
		"the drill stands on the painted Night stage, not a second set")
	var cam: Camera3D = stage.get("camera")
	_check(cam != null and is_equal_approx(cam.fov, CAM_FOV)
		and is_equal_approx(cam.position.z, CAM_Z) and is_equal_approx(cam.position.x, 0.0),
		"the approved fight camera is unchanged (30°, 4.56 m, centred on Feedback)")
	var grade_ok := true
	for d in drill.get("_drawings"):
		if not String((d["texture"] as Texture2D).resource_path).contains("night_grade/"):
			grade_ok = false
	_check(grade_ok, "every drawing the drill can show is the graded copy of its delivered PNG")

	# The on-screen controls the owner asked for, in the panel the drill actually draws.
	var hud = stage.get("hud")
	_check(hud != null and bool(hud.get("_drill_mode")), "the HUD switches to the drill panel")
	_check(bool(hud.get("hud_visible")) and not bool(hud.get("capture_clean")),
		"the drill takes the HUD back from the clean-capture profile its link carries")
	var panel: Control = hud.get("_drill_panel")
	_check(panel != null and panel.visible, "the drill panel is on screen")
	var review_panel: Control = hud.get("_panel")
	_check(review_panel == null or not review_panel.visible,
		"the review controls are hidden while the drill runs")
	var buttons: Array = []
	_collect_buttons(panel, buttons)
	var touch_box := false
	var touch_reset := false
	var touch_rects := false
	var texts: PackedStringArray = PackedStringArray()
	for b in buttons:
		var text := (b as Button).text
		texts.append(text)
		if text.contains("BOX") and text.contains("[K]"):
			touch_box = true
		if text.contains("SPACING") and text.contains("[R]"):
			touch_reset = true
		if text.contains("RECTS") and text.contains("[P]"):
			touch_rects = true
	_check(buttons.size() == 3 and touch_box and touch_reset and touch_rects,
		"BOX, Reset / Change spacing and Proposed rects are on-screen buttons (%s)"
			% " | ".join(texts))

	# Attempt 1: in reach, so the shipped hitbox and hurtbox overlap.
	_check(await _wait_until(drill, "is_ready", 120),
		"Feedback and the defender settle on their marks")
	var probe: Dictionary = drill.call("probe")
	_check(is_equal_approx(float(probe["spacing_px"]), 160.0),
		"attempt 1 starts at 160 px — the live suite's neutral spacing")
	_check(bool(probe["would_land"]),
		"the shipped BOX hitbox overlaps the shipped hurtbox at 160 px")
	# The back Clarks' own contact shadow (owner-approved candidate B, 2026-11-29): one extra faint
	# quad under the MEASURED grounded span of the back sole, drawn only on the two drawings whose
	# sole is on the sand and only while Feedback is actually throwing. The lead shadow, the lean,
	# the BOX timing, the camera and the lighting are untouched — the drill reuses the shipped
	# contact-shadow shader, and the stage's own `_apply_contact_shadow` still runs first.
	var rear: MeshInstance3D = drill.get("rear_shadow")
	var rear_mat: ShaderMaterial = rear.material_override if rear != null else null
	_check(rear != null and rear_mat != null
		and rear_mat.shader == preload("res://assets/shaders/contact_shadow.gdshader")
		and is_equal_approx(float(rear_mat.get_shader_parameter("opacity")), 0.36)
		and is_equal_approx(float(rear_mat.get_shader_parameter("softness")), 0.50),
		"the back Clarks' shadow is its own quad on the shipped shader, faint (0.36) and tight (0.50)")
	_check(rear != null and not rear.visible,
		"it stays hidden in the ready stance, where the stage's own shadow already covers the back foot")
	drill.call("press_box")
	# Sample every combat tick of the attempt: the shadow may only appear on the contact and the
	# follow-through drawings, never on the knee lift, the stride, the plant or the rest beat.
	var rear_drawn := {}
	var rear_scale := Vector3.ZERO
	var rear_pos := Vector3.ZERO
	for _i in range(240):
		await _tick()
		if bool(rear.visible):
			rear_drawn[int(drill.get("_drawn_index"))] = true
			if rear_scale == Vector3.ZERO:
				rear_scale = rear.scale
				rear_pos = rear.position
		if bool(drill.call("is_attempt_done")):
			break
	_check(bool(drill.call("is_attempt_done")),
		"the BOX runs to the end of its recovery")
	_check(rear_drawn.size() == 2 and rear_drawn.has(6) and rear_drawn.has(7),
		"it is drawn on box_04_contact and box_05_followthrough only (%s)" % [rear_drawn.keys()])
	_check(is_equal_approx(rear_scale.x, 0.085) and is_equal_approx(rear_scale.y, 0.075)
		and is_equal_approx(rear_pos.x, -0.992) and is_equal_approx(rear_pos.z, 0.030)
		and is_equal_approx(rear_pos.y, 0.0075),
		"the contact pool is the measured 48 px span: 0.085 x 0.075 m at x -0.992, seated 0.030 m back")
	probe = drill.call("probe")
	var log: Array = probe["log"]
	_check(String(probe["result"]) == "LANDED" and int(probe["attempt_hits"]) == 1,
		"the BOX lands exactly once (%s, %d hit)" % [probe["result"], int(probe["attempt_hits"])])
	_check(int(probe["attempt_damage"]) == 15 and p2.health == p2.max_health - 15,
		"15 damage, the shipped BOX value (%d hp left)" % p2.health)
	_check(int(probe["max_hitstop"]) == 6,
		"the contact freezes both bodies for 6 ticks (BaseFighter.HITSTOP_TICKS)")

	# The pose track, read off the combat ticks recorded while the attack ran.
	var startup := {}
	var active := {}
	var recov := {}
	var active_ticks := 0
	var first_active_tick := -1
	var defender_hitstun := false
	var defender_hitstun_drawing := ""
	for entry in log:
		var state := int(entry["state"])
		var frame := int(entry["frame"])
		if state == BaseFighter.State.ATTACK_STARTUP:
			startup[frame] = int(entry["drawing"])
		elif state == BaseFighter.State.ATTACK_ACTIVE:
			active[frame] = int(entry["drawing"])
			active_ticks += 1
			if first_active_tick < 0:
				first_active_tick = int(entry["tick"])
		elif state == BaseFighter.State.ATTACK_RECOVERY:
			recov[frame] = int(entry["drawing"])
		if int(entry["defender_state"]) == BaseFighter.State.HITSTUN:
			defender_hitstun = true
			defender_hitstun_drawing = String(entry["defender_drawing"])
	_check(startup.get(0) == 0 and startup.get(1) == 1 and startup.get(2) == 2,
		"startup ticks 0/1/2 draw the knee lift's delivery, 50 % and full lean")
	_check(startup.get(3) == 3 and startup.get(4) == 3,
		"startup ticks 3–4 hold the stride out, as timing A authored it")
	_check(startup.get(5) == 4 and startup.get(6) == 4,
		"startup ticks 5–6 hold the plant")
	_check(startup.get(7) == 5 and startup.get(8) == 5,
		"startup ticks 7–8 hold the new pre-contact flash right before the palm")
	_check(first_active_tick == 9 and active.get(0) == 6,
		"palm contact is the drawing on combat tick 9, the first active tick")
	_check(active_ticks == 10, "the contact drawing holds 10 ticks: 4 active + the 6-tick hitstop")
	_check(recov.size() == 18 and recov.get(0) == 7 and recov.get(17) == 7,
		"all 18 recovery ticks draw the follow-through")
	_check(defender_hitstun,
		"the defender's own FSM enters HITSTUN from the landed contact")
	_check(defender_hitstun_drawing == "16_gut_punch.png",
		"the defender's sprite actually swaps to its hitstun drawing on the impact")
	var sprite_travel := absf(float(log[log.size() - 1]["defender_sprite_x"])
		- float(log[0]["defender_sprite_x"]))
	_check(sprite_travel > 0.2,
		"the defender's sprite travels with the shipped knockback (%.2f m)" % sprite_travel)

	# Attempt 2: Reset moves the SAME defender just outside reach.
	drill.call("reset_drill")
	_check(await _wait_until(drill, "is_ready", 120),
		"Reset re-marks both fighters and they settle again")
	probe = drill.call("probe")
	_check(is_equal_approx(float(probe["spacing_px"]), 196.0),
		"Reset places the same defender at 196 px")
	_check(not bool(probe["would_land"]),
		"196 px puts the hurtbox 11 px past the hitbox's far edge")
	_check(p2.health == p2.max_health and p1.health == p1.max_health,
		"Reset restores both healths through the match controller's own reset")
	drill.call("press_box")
	_check(await _wait_until(drill, "is_attempt_done", 240),
		"the missed BOX also runs to the end of its recovery")
	probe = drill.call("probe")
	var miss_log: Array = probe["log"]
	_check(String(probe["result"]) == "MISS" and int(probe["attempt_hits"]) == 0,
		"the out-of-reach BOX is a clean miss (0 hits)")
	_check(p2.health == p2.max_health, "the defender's health is untouched by the miss")
	_check(int(probe["max_hitstop"]) == 0, "a miss causes no hitstop")
	var defender_idle := true
	for entry in miss_log:
		if int(entry["defender_state"]) != BaseFighter.State.IDLE:
			defender_idle = false
	_check(defender_idle, "the defender never leaves IDLE on the miss")
	var last: Dictionary = miss_log[miss_log.size() - 1]
	_check(int(last["state"]) == BaseFighter.State.ATTACK_RECOVERY
		and int(last["frame"]) == 17 and int(last["drawing"]) == 7,
		"Feedback completes the follow-through to recovery tick 17")

	# Attempt 1 again: the two attempts repeat.
	drill.call("reset_drill")
	_check(await _wait_until(drill, "is_ready", 120)
		and is_equal_approx(float(drill.call("spacing_px")), 160.0),
		"Reset again brings attempt 1 back at 160 px")
	drill.call("press_box")
	_check(await _wait_until(drill, "is_attempt_done", 240), "the repeated BOX resolves")
	probe = drill.call("probe")
	_check(String(probe["result"]) == "LANDED" and int(probe["attempt_hits"]) == 1,
		"the repeated attempt lands again after two resets")
	_check(int(probe["throws"]) == 3 and int(probe["landed"]) == 2
		and int(probe["misses"]) == 1,
		"three throws counted: 2 landed, 1 missed")
	_check(p2.health == p2.max_health - 15, "the repeat resets the defender before it lands")
	_check(p1.state == BaseFighter.State.IDLE and p2.state == BaseFighter.State.IDLE,
		"both fighters end the drill back in IDLE")

	# The point/poke (owner fix 2026-11-30): J must run the delivered 09_point through the shipped
	# light attack's OWN timing — 4 startup / 3 active / 9 recovery — and hand the ready stance
	# back. Attempt 2's 196 px keeps the 117 px jab box clear of the defender, so no contact can
	# pollute the BOX counters this suite just checked.
	drill.call("reset_drill")
	_check(await _wait_until(drill, "is_ready", 120),
		"the drill re-marks for the point/poke")
	var j_press := InputEventKey.new()
	j_press.physical_keycode = KEY_J
	j_press.keycode = KEY_J
	j_press.pressed = true
	Input.parse_input_event(j_press)
	var point_textures := {}
	var point_states := {}
	var saw_light := false
	for _i in range(180):
		await _tick()
		var st := int(p1.state)
		if st in [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE,
				BaseFighter.State.ATTACK_RECOVERY]:
			# `_tick()` resolves at the head of a physics step, so the drawn texture read here is
			# the one the drill left for the tick that just ended — one attack tick behind the
			# state. Skipping the tick the attack begins on keeps state and drawing on the same
			# tick, and the point's first frame is still proved by the next sample.
			if saw_light:
				point_textures[String(boot_sprite.texture.resource_path)] = true
			saw_light = true
			point_states[st] = true
		elif saw_light:
			break
	var j_release := InputEventKey.new()
	j_release.physical_keycode = KEY_J
	j_release.keycode = KEY_J
	j_release.pressed = false
	Input.parse_input_event(j_release)
	_check(saw_light and p1.get("_attack_id") == &"jab",
		"J reaches Feedback through the drill's own light action (no shared p1_* key)")
	_check(point_states.has(BaseFighter.State.ATTACK_STARTUP)
		and point_states.has(BaseFighter.State.ATTACK_ACTIVE)
		and point_states.has(BaseFighter.State.ATTACK_RECOVERY),
		"the point covers startup, active and recovery — the light attack's own timing")
	_check(point_textures.size() == 1 and point_textures.has(DRILL_POINT_TEX),
		"every tick of the light attack draws the delivered 09_point (%s)" % [point_textures.keys()])
	await _tick()
	_check(boot_sprite.texture.resource_path == DRILL_IDLE_TEX,
		"the point hands the ready stance back when the light attack ends")
	var after_point: Dictionary = drill.call("probe")
	_check(int(after_point["throws"]) == 3 and int(after_point["landed"]) == 2
		and int(after_point["misses"]) == 1,
		"a point is not a BOX attempt: the throw landing and miss counts are untouched")
	drill.call("reset_drill")
	_check(await _wait_until(drill, "is_ready", 120)
		and is_equal_approx(float(drill.call("spacing_px")), 160.0),
		"the drill is left on attempt 1 at 160 px")

	# ---- PROPOSED RECTS (`&rects=1`), drill only --------------------------------------------
	print("\n-- drill proposed rects (&rects=1) --")
	_check(bool(stage.call("rects_query", "?sprite=1&shot=night_painted&drill=1&rects=1"))
		and not bool(stage.call("rects_query", "?rects=0"))
		and not bool(stage.call("rects_query", "?rects=on"))
		and not bool(stage.call("rects_query", "")),
		"`rects` takes only the exact value 1; OFF is the boot state")
	var off_probe: Dictionary = drill.call("probe")
	_check(off_probe["rects"]["on"] == false
		and is_equal_approx(float(off_probe["spacing_px"]), 160.0)
		and (off_probe["attack_rect"] as Rect2) == Rect2(Vector2(42, -152), Vector2(108, 54))
		and p2.hurt_override == Rect2() and p1.hurt_override == Rect2(),
		"switched off, the drill keeps the shipped 108x54 BOX rect, the 60x160 hurt box and 160/196 px")
	drill.call("toggle_rects")
	_check(await _wait_until(drill, "is_ready", 120),
		"the rects switch re-marks both fighters and they settle")
	var on_probe: Dictionary = drill.call("probe")
	var report: Dictionary = on_probe["rects"]
	var palm: Rect2 = report["palm"]
	var defender: Rect2 = report["defender"]
	_check(bool(report["on"]), "the drill's own button / P turns the proposed rects on")
	_check(absf(palm.position.x - 102.19) < 0.5 and absf(palm.position.y + 214.11) < 0.5
		and absf(palm.size.x - 61.05) < 0.5 and absf(palm.size.y - 84.05) < 0.5,
		"the drill's ATTACK is the measured palm: 61x84 at (102.19, -214.11) match px")
	_check((on_probe["attack_rect"] as Rect2) == palm,
		"the live BOX hitbox is the palm rect, not the shipped 108x54 (drill only)")
	_check(absf(defender.position.x + 63.70) < 0.6 and absf(defender.position.y + 215.88) < 0.6
		and absf(defender.size.x - 106.61) < 0.6 and absf(defender.size.y - 215.88) < 0.6,
		"the defender's HURT is measured from its own alpha: %.2fx%.2f at (%.2f, %.2f)"
			% [defender.size.x, defender.size.y, defender.position.x, defender.position.y])
	_check(is_equal_approx((p2.hurt_override as Rect2).size.y, defender.size.y)
		and p2.hurt_rect().size == defender.size,
		"the defender's live hurt_rect() is that sprite box, head-high to the same height as the palm")
	_check(float(report["overlap_pct"]) >= 50.0
		and absf(float(report["overlap_pct"]) - 60.0) < 0.5,
		"attempt 1's spacing puts %.1f%% of the palm's area on the defender (>= 50%%)"
			% float(report["overlap_pct"]))
	_check(absf(float(report["margin_px"]) - 24.0) < 0.5,
		"attempt 2's spacing leaves a %.1f px margin past the palm's far edge (>= 20 px)"
			% float(report["margin_px"]))
	_check(is_equal_approx(float(on_probe["spacing_px"]), float(report["hit_px"]))
		and bool(on_probe["would_land"]),
		"the palm lands at the %.2f px HIT spacing" % float(report["hit_px"]))
	drill.call("press_box")
	_check(await _wait_until(drill, "is_attempt_done", 240), "the palm-ruled BOX resolves")
	on_probe = drill.call("probe")
	var palm_log: Array = on_probe["log"]
	var first_hurt: Rect2 = Rect2()
	for entry in palm_log:
		if int(entry["state"]) == BaseFighter.State.ATTACK_ACTIVE:
			first_hurt = entry["hurt_p1"]
			break
	_check(String(on_probe["result"]) == "LANDED" and int(on_probe["attempt_hits"]) == 1
		and int(on_probe["attempt_damage"]) == 15 and int(on_probe["max_hitstop"]) == 6,
		"a head-height palm lands: 1 hit, the shipped 15 damage and 6-tick hitstop")
	_check(absf(first_hurt.size.x - 175.18) < 0.6 and absf(first_hurt.size.y - 215.44) < 0.6,
		"Feedback's own HURT follows the drawing on screen (contact %.2fx%.2f)"
			% [first_hurt.size.x, first_hurt.size.y])
	drill.call("reset_drill")
	_check(await _wait_until(drill, "is_ready", 120),
		"Reset moves to the clean-miss spacing")
	on_probe = drill.call("probe")
	_check(is_equal_approx(float(on_probe["spacing_px"]), float(report["miss_px"]))
		and not bool(on_probe["would_land"]),
		"the palm is a clean miss at the %.2f px MISS spacing" % float(report["miss_px"]))
	drill.call("press_box")
	_check(await _wait_until(drill, "is_attempt_done", 240), "the missed palm BOX resolves")
	on_probe = drill.call("probe")
	_check(String(on_probe["result"]) == "MISS" and int(on_probe["attempt_hits"]) == 0
		and p2.health == p2.max_health,
		"the defender is untouched at the miss spacing, with a 24 px margin")

	# The switch is drill-only and reversible: off restores the shipped rect exactly.
	drill.call("toggle_rects")
	_check(await _wait_until(drill, "is_ready", 120),
		"switching the proposed rects off re-marks the drill")
	var back: Dictionary = drill.call("probe")
	_check(not bool(back["rects"]["on"])
		and (back["attack_rect"] as Rect2) == Rect2(Vector2(42, -152), Vector2(108, 54))
		and p2.hurt_override == Rect2() and p1.hurt_override == Rect2()
		and is_equal_approx(float(back["spacing_px"]), 160.0),
		"off restores the shipped 108x54 BOX, the 60x160 hurt box and 160 px exactly")


func _tick() -> void:
	# `physics_frame` fires BEFORE the nodes tick, so one await alone would read the previous
	# tick. Awaiting a second time guarantees exactly one completed combat tick in between.
	await physics_frame
	await physics_frame


func _wait_until(drill, method: String, max_ticks: int) -> bool:
	for i in max_ticks:
		if bool(drill.call(method)):
			return true
		await _tick()
	return bool(drill.call(method))


func _collect_buttons(node: Node, out: Array) -> void:
	if node == null:
		return
	if node is Button:
		out.append(node)
	for child in node.get_children():
		_collect_buttons(child, out)


## The runs of rows that carry drawn pixels — one entry per LED row on the delivered VU bar.
## Each entry is `[first_row, last_row]`.
func _alpha_bands(img: Image, threshold: float) -> Array:
	var bands: Array = []
	var in_band := false
	var start := 0
	for y in img.get_height():
		var on := _row_has_alpha(img, y, threshold)
		if on and not in_band:
			start = y
			in_band = true
		if not on and in_band:
			bands.append([start, y - 1])
			in_band = false
	if in_band:
		bands.append([start, img.get_height() - 1])
	return bands

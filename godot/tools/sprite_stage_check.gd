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
## There is no GPU in this environment, so this proves state and geometry, never pixels. The
## rendered look still needs a human check on Chromebook / iPhone.
##
## Exit code is non-zero when any assertion fails. Excluded from both Web exports (`tools/*`).

const SCENE := "res://scenes/SpriteStageTest.tscn"
const TOLERANCE_PX := 1.0
## The two illustrated canvas scales: the aligned pack / walk panel (488 px standing figure on
## a 1536×1024 canvas) and the pitcher set (1204 px standing figure on a 1024×1536 canvas).
## Both are the live 3D Feedback's 1.542 m, so neither set is normalised away.
const PACK_PIXEL_SIZE := 1.542 / 488.0
const PITCHER_PIXEL_SIZE := 1.542 / 1204.0
const BOX_FIGURE_PX := [1204.0, 1156.0, 1182.0, 487.0, 486.0]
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
const CAM_Z := 4.10
const CAM_Y := 1.0
const CAM_FOV := 30.0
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
	await _check_night(stage)
	await _check_stage_pass(stage)
	await _check_camera(stage)
	_check_gates(stage)
	await _check_speaker_walls(stage)
	await _check_led_vu(stage)
	await _check_controls(stage)
	await _check_capture(stage)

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
	var paths := ["box_01_knee_lift.png", "box_02_stride_out.png", "box_03_plant.png",
		"box_04_contact.png", "box_05_followthrough.png"]
	var table: Dictionary = stage.get("FRAME_TEXTURES")
	_check(table.size() == 5, "the five pitcher BOX PNGs are statically preloaded (%d entries)"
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
	_check(live.size() == 6 and no_placeholder,
		"the timeline holds %d entries (five drawings), none a PlaceholderTexture2D" % live.size())
	_check(String(stage.get("_load_summary")).begins_with("FRAMES 5/5"),
		"HUD frame summary reports every PNG imported (%s)" % stage.get("_load_summary"))


func _check_timeline(stage) -> void:
	var labels: Array = []
	for label in stage.get("_labels"):
		labels.append(String(label))
	var want := ["box 0", "box 1", "box 2", "box 3", "box 4", "rest 0"]
	_check(labels == want,
		"the loop is the five BOX poses plus one rest beat, and nothing else (%s)" % [labels])
	var total := float(stage.get("loop_seconds"))
	_check(total > 0.70 and total < 0.80,
		"loop is %.3f s (BOX → rest beat → BOX again, not the old 1.88 s idle/walk cycle)" % total)
	var durations: PackedFloat32Array = stage.get("_durations")
	_check(is_equal_approx(durations[0], 3.0 / 60.0) and is_equal_approx(durations[3], 4.0 / 60.0)
		and is_equal_approx(durations[4], 18.0 / 60.0) and is_equal_approx(durations[5], 0.2273),
		"holds preserve the authored 9/4/18 BOX ticks plus a half-beat rest")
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
	# Playback rate: boots at 0.55× review speed, S flips to 1.00× full match, and neither rate
	# touches the authored holds or their 9 / 4 / 18 proportions.
	_check(bool(stage.get("review_speed"))
		and is_equal_approx(float(stage.call("playback_rate")), 0.55),
		"the loop boots at 0.55× review speed (%s)" % stage.call("_rate_label"))
	var authored: PackedFloat32Array = durations.duplicate()
	stage.call("toggle_speed")
	_check(not bool(stage.get("review_speed"))
		and is_equal_approx(float(stage.call("playback_rate")), 1.0),
		"S switches to 1.00× full match speed (%s)" % stage.call("_rate_label"))
	_check(authored == durations,
		"the rate change re-times nothing: every authored hold is identical at 1.00×")
	stage.call("toggle_speed")
	_check(bool(stage.get("review_speed"))
		and is_equal_approx(float(stage.call("playback_rate")), 0.55),
		"S again returns to 0.55× review speed")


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
	_check(pitcher_frames == 3,
		"only the three 1024×1536 windup poses rescale; idle, walk, contact and recovery keep the pack's")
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
	return PACK_PIXEL_SIZE


## The pitcher sequence itself, against the reference video's own beats: five BOX poses in
## order, the authored 9 / 4 / 18 tick grid, palm contact starting exactly on tick 9 (the first
## active tick), and no 08_block guard pose trailing the follow-through.
func _check_box(stage) -> void:
	var labels: PackedStringArray = stage.get("_labels")
	var textures: Array = stage.get("_textures")
	var durations: PackedFloat32Array = stage.get("_durations")
	_check(labels.size() == 6, "the loop holds six entries: five BOX poses + the rest beat (%d)"
		% labels.size())
	if labels.size() != 6:
		return
	var names := PackedStringArray()
	for i in range(0, 5):
		names.append(String((textures[i] as Texture2D).resource_path).get_file())
	var want := PackedStringArray(["box_01_knee_lift.png", "box_02_stride_out.png",
		"box_03_plant.png", "box_04_contact.png", "box_05_followthrough.png"])
	_check(names == want,
		"BOX is the five-pose pitcher sequence in the reference order (%s)" % ", ".join(names))
	var tags := PackedStringArray(["box 0", "box 1", "box 2", "box 3", "box 4"])
	_check(labels.slice(0, 5) == tags, "the five BOX entries open the loop as box 0…4 (%s)"
		% ", ".join(labels.slice(0, 5)))

	var startup := float(durations[0]) + float(durations[1]) + float(durations[2])
	_check(absf(startup - 9.0 / 60.0) <= 0.0002,
		"windup is 9 startup ticks over three poses (%0.1f ms = 3 × 50 ms)" % (startup * 1000.0))
	_check(absf(float(durations[3]) - 4.0 / 60.0) <= 0.0002,
		"palm contact holds 4 active ticks (%0.1f ms)" % (float(durations[3]) * 1000.0))
	_check(absf(float(durations[4]) - 18.0 / 60.0) <= 0.0002,
		"follow-through holds 18 recovery ticks (%0.1f ms)" % (float(durations[4]) * 1000.0))

	var contact_start := startup
	var into_box := contact_start
	_check(absf(into_box - 9.0 / 60.0) <= 0.0002 and into_box < 10.0 / 60.0
		and names[3].begins_with("box_04_contact"),
		"palm contact begins exactly on tick 9, the first active tick (%0.2f ms into BOX)"
			% (into_box * 1000.0))

	var guard_trailing := false
	for i in textures.size():
		if String((textures[i] as Texture2D).resource_path).ends_with("guard_01.png"):
			guard_trailing = true
	_check(not guard_trailing, "the trailing 08_block / guard_01 pose is gone from the loop")
	_check(labels[4] == "box 4" and labels[5] == "rest 0" and labels[0] == "box 0",
		"the follow-through holds a clean rest beat, then the loop repeats the knee lift")
	_check(textures[5] == textures[4],
		"the rest beat reuses the follow-through texture, so the hold swaps nothing and allocates nothing")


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
	var t_plant: int = stage.call("still_at", 2)
	_check(t_plant == 6 and int(stage.get("_cursor")) == 2 and bool(stage.get("paused")),
		"still 3 holds box_03_plant.png (the lead foot lands) at authored tick 6")
	var t_contact: int = stage.call("still_at", 3)
	_check(t_contact == 9 and int(stage.get("_cursor")) == 3,
		"still 4 holds box_04_contact.png (palm contact) at authored tick 9")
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
	_check(camera.fov == 30.0 and is_equal_approx(camera.position.z, 4.10),
		"default lens is the match fight camera (fov 30°, 4.10 m)")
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
	_check(int(stage.get("_cursor")) == (before + 1) % 6, "next frame steps one key at a time")
	stage.call("step_frame", -1)
	_check(int(stage.get("_cursor")) == before, "previous frame steps back")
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
# Mounted 2D stage art (owner request, 2026-11-29)
# =========================================================================

## The two Jamaican speaker walls. Every geometric number below is derived from the delivered
## PNG's OWN alpha bbox and the node's own `pixel_size`, so the scene's placement constants are
## validated against the art instead of being restated: a replaced PNG, a wrong scale or a
## hand-typed height fails here. This proves layout and state, never pixels — the brown/green
## look still needs the browser check.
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

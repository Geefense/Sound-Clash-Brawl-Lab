extends SceneTree
## PART W — K's plant hold, measured in the real match (`preview/sprite-test`, 2026-12-04).
##
## Owner request: hold the plant drawing on authored BOX ticks 5–8, show the palm on 9–12 and start
## the follow-through at 13, keeping all eight pitcher drawings and leaving 9 / 4 / 18, the BOX
## hitbox, damage and hitstop untouched.
##
## This probe plays ONE real K in the playable Night match (`TestArena.tscn`, painted Night locked)
## against a parked defender, and logs every frame that lands on authored tick 5…13:
## the combat tick, the animation name, the ACTUAL displayed texture path and its size, the sprite
## offset/scale the chain applied, and the attacker's live hitstop counter. Repeats are the point:
## a hit freezes `state_frame`, so one authored tick is drawn for several frames while the counter
## counts down.
##
## Run:
##   godot --headless --path godot --script res://tools/box_hold_probe.gd \
##       -- --case=hit   --out=/tmp/box_hit.json
##   godot --headless --path godot --script res://tools/box_hold_probe.gd \
##       -- --case=whiff --out=/tmp/box_whiff.json
##
## `--case=hit` parks the defender at 160 px (inside BOX's 7…185 px contact band) and `--case=whiff`
## at 196 px (11 px past the hitbox's far edge), the same two spacings the BOX drill uses. Only the
## spacing is set by hand: the attack is the shipped K command, and every outcome — hit, miss,
## hitstop — is the shared combat resolver's.

const LEFT_X := 500.0
const FLOOR_Y := 600.0
const HIT_SPACING := 160.0
const WHIFF_SPACING := 196.0
## Authored (0-based) ticks are one behind the combat tick on the same frame, so authored 4 is
## combat tick 5: logging 4..13 covers the owner's ticks 5-13 inclusive.
const AUTHORED_LO := 4
const AUTHORED_HI := 13

var _case := "hit"
var _out := ""
var _rows: Array = []
var _summary := {}


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="):
			_case = arg.substr(7)
		elif arg.begins_with("--out="):
			_out = arg.substr(6)
	call_deferred("_run")


func _run() -> void:
	var spacing := HIT_SPACING if _case == "hit" else WHIFF_SPACING
	var setup = root.get_node_or_null("MatchSetup")
	if setup == null:
		printerr("BOX_PROBE FAIL: no MatchSetup autoload")
		quit(2)
		return
	setup.commit_match(&"feedback", &"lickshot")
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
	var rounds := arena.get_node_or_null("RoundController")
	if rounds != null:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	await physics_frame
	for i in 8:
		await physics_frame

	# Painted Night, the stage the owner calls Night Stage Wide. Same call the `&shot=` gate makes.
	var arena3d = arena.get("arena3d")
	var night := false
	if arena3d != null and arena3d.has_method("set_night_painted"):
		arena3d.set_night_painted(true)
		night = bool(arena3d.night_painted_visible())

	# Park the defender: no input, no AI, no sparring — the same passive body the drill uses.
	var sparring = arena.get("sparring")
	if sparring != null:
		sparring.set_process(false)
		sparring.set_physics_process(false)
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	p1.use_local_input = false
	p2.use_local_input = false
	p2.input_locked = true
	p1.reset_for_round(Vector2(LEFT_X, FLOOR_Y))
	p2.reset_for_round(Vector2(LEFT_X + spacing, FLOOR_Y))
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	await physics_frame

	var hp_before := p2.health
	var pressed_frame := -1
	var attack_started := false
	for f in 120:
		# Re-pin the pair every frame so knockback cannot drift the spacing mid-attack.
		p1.global_position = Vector2(LEFT_X, FLOOR_Y)
		p2.global_position = Vector2(LEFT_X + spacing, FLOOR_Y)
		p1.command.move_x = 0.0
		p1.command.heavy = f == 4
		if f == 4:
			pressed_frame = f
		await physics_frame
		var attacking: bool = p1.state in [BaseFighter.State.ATTACK_STARTUP,
				BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]
		var frozen: bool = int(p1.get("_hitstop_frames")) > 0
		if attacking or frozen:
			attack_started = true
			var tick: int = p1.attack_tick()
			var authored: int = clampi(tick - 1, 0, 30)
			if authored >= AUTHORED_LO and authored <= AUTHORED_HI:
				_rows.append(_sample(f, p1, p2, tick, authored))
		elif attack_started:
			break
	p1.command.heavy = false

	var frozen_rows := 0
	var first_frozen := ""
	for row in _rows:
		if int(row["hitstop"]) > 0:
			frozen_rows += 1
			if first_frozen == "":
				# Combat tick first: authored ticks are one behind, and the owner reads combat ticks.
				first_frozen = "combat tick %d (authored %d) %s" % [int(row["attack_tick"]),
					int(row["authored"]), String(row["texture"])]
	var hit := p2.health < hp_before
	_summary = {
		"case": _case,
		"spacing_px": spacing,
		"night_painted": night,
		"fighter_2d": bool(arena.get("fighter_2d")),
		"p2_hp_before": hp_before,
		"p2_hp_after": p2.health,
		"hit": hit,
		"damage": hp_before - p2.health,
		"attack_ticks": p1.attack_tick(),
		"box_timing": [int(p1.attack_data()["startup"]) if p1.has_method("attack_data") else 9, 4, 18],
		"hitstop_rows": frozen_rows,
		"first_frozen_row": first_frozen,
		"authored_range": [AUTHORED_LO, AUTHORED_HI],
		"starts": FighterRoster.PITCHER_BOX_STARTS.duplicate(),
		"files": FighterRoster.PITCHER_BOX_FILES.duplicate(),
	}

	_print_table(_rows, _summary)
	if _out != "":
		DirAccess.make_dir_recursive_absolute(_out.get_base_dir())
		var fh := FileAccess.open(_out, FileAccess.WRITE)
		if fh != null:
			fh.store_string(JSON.stringify({"summary": _summary, "rows": _rows}, "  "))
			fh.close()
			print("BOX_PROBE WROTE %s" % _out)
	arena.queue_free()
	await process_frame
	quit(0)


func _sample(f: int, p1: BaseFighter, p2: BaseFighter, tick: int, authored: int) -> Dictionary:
	var tex: Texture2D = null
	if p1.sprite != null and p1.sprite.sprite_frames != null:
		tex = p1.sprite.sprite_frames.get_frame_texture(p1.sprite.animation, p1.sprite.frame)
	return {
		"frame": f,
		"state": BaseFighter.State.keys()[p1.state],
		"state_frame": p1.state_frame,
		"attack_tick": tick,
		"authored": authored,
		"anim": String(p1.sprite.animation) if p1.sprite != null else "",
		# The REAL displayed texture, resolved through the animation actually playing.
		"texture": tex.resource_path.get_file() if tex != null else "",
		"texture_path": tex.resource_path if tex != null else "",
		"tex_size": [tex.get_width(), tex.get_height()] if tex != null else [0, 0],
		"offset": [p1.sprite.offset.x, p1.sprite.offset.y] if p1.sprite != null else [0.0, 0.0],
		"scale": [p1.sprite.scale.x, p1.sprite.scale.y] if p1.sprite != null else [0.0, 0.0],
		"hitstop": int(p1.get("_hitstop_frames")),
		"p2_hp": p2.health,
		"p2_state": BaseFighter.State.keys()[p2.state],
	}


func _print_table(rows: Array, summary: Dictionary) -> void:
	print("\n== BOX PROBE case=%s spacing=%s px night=%s 2d=%s ==" % [
		String(summary["case"]), str(summary["spacing_px"]),
		str(summary["night_painted"]), str(summary["fighter_2d"])])
	print("starts=%s" % str(summary["starts"]))
	print("frame | tick | authored | anim              | texture                     | offset            | scale  | hitstop | hp")
	for row in rows:
		print("%5d | %4d | %8d | %-17s | %-27s | %-17s | %.4f | %7d | %d" % [
			int(row["frame"]), int(row["attack_tick"]), int(row["authored"]),
			String(row["anim"]), String(row["texture"]),
			"(%.1f, %.1f)" % [float(row["offset"][0]), float(row["offset"][1])],
			float(row["scale"][0]), int(row["hitstop"]), int(row["p2_hp"])])
	print("RESULT hit=%s damage=%d hp %d→%d frozen_rows=%d first_frozen=%s" % [
		str(summary["hit"]), int(summary["damage"]), int(summary["p2_hp_before"]),
		int(summary["p2_hp_after"]), int(summary["hitstop_rows"]),
		String(summary["first_frozen_row"])])

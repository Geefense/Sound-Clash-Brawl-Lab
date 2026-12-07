extends SceneTree
## PART XXXII — the drawing that is actually on the fighter in the playable 2D match.
##
## The owner sees Feedback stuck on his idle painting for the whole of K (BOX), for J and for
## guard in the browser (`?fighter=2d`), while walk animates and K still lands and deals damage.
## `tools/box_hold_probe.gd` already proves what `BaseFighter._apply_box_chain_frame()` SELECTS
## (the sprite's animation name and its frame texture), and it passes: plant on ticks 5-8, palm on
## 9-12, follow-through from 13, six frozen palm frames. So the sprite is right and the question
## is what reaches the screen.
##
## On the 2D path the screen is `FighterBillboard3D`: it polls `fighter.sprite` and copies the
## current frame texture onto its quad's material (`mat.albedo_texture`). This check therefore
## asserts on THAT texture, not on the animation name, for every tick of K (hit and whiff), J,
## guard and walk. It also records whether the quad still agrees with the sprite, which is the
## one invariant that fails when the billboard stops following the fighter.
##
## Run (from `godot/`):
##   godot --headless --path . --script res://tools/billboard_quad_check.gd
##   godot --headless --path . --script res://tools/billboard_quad_check.gd -- --case=k_hit
##
## Exit status: 0 when every assertion passes, 1 when one fails (each failure is named).

const LEFT_X := 500.0
const FLOOR_Y := 600.0
## BOX's contact band is 7...185 px from the origin: 160 lands, 360 is a clean whiff.
const HIT_SPACING := 160.0
const WHIFF_SPACING := 360.0
## One physics frame longer than K's 9 + 4 + 18 plus the six frozen frames.
const MAX_TICKS := 90

var _fails := 0
var _checks := 0
var _case := ""
var _rows: Array = []


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="):
			_case = arg.substr(7)
	call_deferred("_run")


func _run() -> void:
	print("\n== BILLBOARD QUAD CHECK ==")
	if _case == "" or _case == "all":
		for name in ["k_hit", "k_whiff", "j", "guard", "walk", "baseline"]:
			await _run_case(name)
	else:
		await _run_case(_case)
	print("\n== RESULT: %d checks, %d failed ==" % [_checks, _fails])
	if _fails == 0:
		print("BILLBOARD_QUAD_CHECK PASS")
		quit(0)
	else:
		print("BILLBOARD_QUAD_CHECK FAIL (%d)" % _fails)
		quit(1)


func _run_case(name: String) -> void:
	if name == "k_hit":
		await _case_k(name, HIT_SPACING, true)
	elif name == "k_whiff":
		await _case_k(name, WHIFF_SPACING, false)
	elif name == "j":
		await _case_jab()
	elif name == "guard":
		await _case_guard()
	elif name == "walk":
		await _case_walk()
	elif name == "baseline":
		await _case_baseline()


# ---------------------------------------------------------------------------
# The arena, the 2D switch and the billboard
# ---------------------------------------------------------------------------

## The real Night match with `fighter_2d` ON — the same switch `&fighter=2d` sets in the Web
## build. Returns the arena, or null (after naming the failure) when the 2D path did not build.
func _spawn(spacing: float) -> Node:
	var setup = root.get_node_or_null("MatchSetup")
	if setup == null:
		_fail("no MatchSetup autoload")
		return null
	setup.commit_match(&"feedback", &"lickshot")
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
	# Before `add_child`: `TestArena._ready()` reads the export and sets the roster static.
	arena.fighter_2d = true
	var rounds = arena.get_node_or_null("RoundController")
	if rounds != null:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	await physics_frame
	for i in 8:
		await physics_frame
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		_fail("%s: no Arena3D layer" % _case)
		arena.queue_free()
		return null
	if arena3d.has_method("set_night_painted"):
		arena3d.set_night_painted(true)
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
	return arena


## The billboard that draws `side`, from the arena's own model table.
func _billboard(arena: Node, side: String) -> FighterBillboard3D:
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		return null
	return arena3d.models.get(side) as FighterBillboard3D


func _fighter(arena: Node, side: String) -> BaseFighter:
	return arena.p1 if side == "p1" else arena.p2


## The drawing actually on the fighter at this instant: the texture bound to the billboard
## quad's material, named the same way as the sprite's own frame texture.
func _quad_texture(bb: FighterBillboard3D) -> String:
	if bb == null or bb.mat == null:
		return "<no-material>"
	var tex: Texture2D = bb.mat.albedo_texture
	if tex == null:
		return "<none>"
	return _tex_name(tex)


func _tex_name(tex: Texture2D) -> String:
	if tex == null:
		return "<none>"
	var path := tex.resource_path
	if path == "":
		return "<id:%d>" % int(tex.get_instance_id())
	return path.get_file()


## The texture `BaseFighter` selected for the sprite this instant.
func _sprite_texture(fighter: BaseFighter) -> String:
	if fighter == null or fighter.sprite == null or fighter.sprite.sprite_frames == null:
		return "<none>"
	var tex := fighter.sprite.sprite_frames.get_frame_texture(
		fighter.sprite.animation, fighter.sprite.frame)
	return _tex_name(tex)


func _sample(fighter: BaseFighter, bb: FighterBillboard3D) -> Dictionary:
	var tex := ""
	var anim := &""
	var frame := -1
	if fighter.sprite != null:
		anim = fighter.sprite.animation
		frame = fighter.sprite.frame
	return {
		"state": BaseFighter.State.keys()[fighter.state],
		"state_frame": fighter.state_frame,
		"tick": fighter.attack_tick(),
		"anim": String(anim),
		"sprite_tex": _sprite_texture(fighter),
		"quad_tex": _quad_texture(bb),
		"quad_visible": bb.quad.visible if bb != null and bb.quad != null else false,
		"hitstop": int(fighter.get("_hitstop_frames")),
		"health": int(fighter.health),
	}


# ---------------------------------------------------------------------------
# K — hit and whiff
# ---------------------------------------------------------------------------

func _case_k(name: String, spacing: float, expect_hit: bool) -> void:
	print("\n-- case %s (spacing %d px, %s) --" % [
		name, int(spacing), "hit" if expect_hit else "whiff"])
	_case = name
	var arena = await _spawn(spacing)
	if arena == null:
		return
	var bb := _billboard(arena, "p1")
	_check(bb != null, "%s: P1 is drawn by FighterBillboard3D" % name)
	if bb == null:
		arena.queue_free()
		return
	_check(bool(bb.get("match_2d")), "%s: the billboard is in 2D-match mode" % name)
	_check(bb.mat != null, "%s: the billboard quad has a material" % name)
	_check(_quad_texture(bb) != "<none>" and _quad_texture(bb) != "<no-material>",
		"%s: a drawing is bound to the quad before K (got %s)" % [name, _quad_texture(bb)])

	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var hp_before := int(p2.health)
	var rows: Array = []
	var started := false
	var frozen_rows := 0
	for f in MAX_TICKS:
		# Re-pin the pair so knockback cannot drift the spacing out of the contact band.
		p1.global_position = Vector2(LEFT_X, FLOOR_Y)
		p2.global_position = Vector2(LEFT_X + spacing, FLOOR_Y)
		p1.command.move_x = 0.0
		p1.command.heavy = f == 4
		await physics_frame
		var attacking: bool = p1.state in [BaseFighter.State.ATTACK_STARTUP,
				BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]
		var frozen: bool = int(p1.get("_hitstop_frames")) > 0
		if attacking or frozen:
			started = true
			var row: Dictionary = _sample(p1, bb)
			row["frame"] = f
			row["p2_state"] = BaseFighter.State.keys()[p2.state]
			row["p2_health"] = int(p2.health)
			rows.append(row)
			if frozen:
				frozen_rows += 1
		elif started:
			break
	p1.command.heavy = false
	_rows = rows
	_print_table(rows)

	# 1. The billboard must agree with the sprite on every single tick. This is the invariant
	#    that fails when the quad keeps an old drawing.
	var disagree := 0
	var first_disagreement := ""
	for row in rows:
		if String(row["sprite_tex"]) != String(row["quad_tex"]):
			disagree += 1
			if first_disagreement == "":
				first_disagreement = "frame %d (%s, tick %d): sprite %s but quad holds %s" % [
					int(row["frame"]), String(row["state"]), int(row["tick"]),
					String(row["sprite_tex"]), String(row["quad_tex"])]
	_check(disagree == 0, "%s: the quad draws the sprite's own drawing on every tick%s" % [
		name, "" if disagree == 0 else " — %d disagreement(s), first %s" % [
			disagree, first_disagreement]])

	# 2. The quad is visible with a live texture throughout.
	var hidden := 0
	for row in rows:
		if not bool(row["quad_visible"]) or String(row["quad_tex"]) == "<none>":
			hidden += 1
	_check(hidden == 0, "%s: the quad stays visible with a texture (%d bad frames)" % [name, hidden])

	# 3. The approved sequence, read off the quad: plant 5-8, palm 9-12, follow-through 13+.
	var box: Dictionary = p1.attack_data()
	var startup := int(box.get("startup", 9))
	var active := int(box.get("active", 4))
	for window in [[5, 8, "plant"], [9, 12, "palm"], [13, 14, "follow-through"]]:
		var lo := int(window[0])
		var hi := int(window[1])
		var bad := 0
		var seen := 0
		var got := {}
		for row in rows:
			var tick := int(row["tick"])
			if tick < lo or tick > hi:
				continue
			seen += 1
			got[String(row["quad_tex"])] = true
			if String(row["quad_tex"]) != _box_file_for_tick(tick, startup, active):
				bad += 1
		_check(seen > 0 and bad == 0,
			"%s: quad shows the %s drawing (%s) on combat ticks %d-%d (%d frames, got %s)" % [
				name, String(window[2]), _box_file_for_tick(lo, startup, active), lo, hi, seen,
				str(got.keys())])

	# 4. The first frozen frame and all six hitstop frames hold the palm.
	var palm := _box_file_for_tick(startup, startup, active)
	if expect_hit:
		_check(frozen_rows == 6, "%s: exactly six frozen frames (got %d)" % [name, frozen_rows])
		var frozen_bad := 0
		for row in rows:
			if int(row["hitstop"]) > 0 and String(row["quad_tex"]) != palm:
				frozen_bad += 1
		_check(frozen_rows > 0 and frozen_bad == 0,
			"%s: every frozen hitstop frame shows %s (%d bad)" % [name, palm, frozen_bad])
	else:
		_check(frozen_rows == 0, "%s: a whiff never freezes (got %d frozen frames)" % [
			name, frozen_rows])
		var p2_states := {}
		for row in rows:
			p2_states[String(row["p2_state"])] = true
		_check(not p2_states.has("HITSTUN") and not p2_states.has("KNOCKDOWN"),
			"%s: the defender is never hit (%s)" % [name, str(p2_states.keys())])

	# 5. Combat is untouched: 15 damage on a hit, none on a whiff.
	var damage := hp_before - int(p2.health)
	if expect_hit:
		_check(damage == 15, "%s: K deals 15 (got %d)" % [name, damage])
	else:
		_check(damage == 0, "%s: the whiff deals 0 (got %d)" % [name, damage])

	arena.queue_free()
	await process_frame
	await process_frame


## The drawing K shows on a COMBAT tick, exactly as `BaseFighter._apply_box_chain_frame()`
## selects it: startup draws authored `tick - 1`, and the ACTIVE/RECOVERY boundaries are clamped
## to their first authored contact tick (the PART W palm-first fix). Combat tick `startup` is
## therefore the palm, which is the tick a hit freezes on.
func _box_file_for_tick(tick: int, startup: int, active: int) -> String:
	var authored := clampi(tick - 1, 0, 30)
	if tick >= startup + active:
		authored = startup + active
	elif tick >= startup:
		authored = startup
	var index := FighterRoster.pitcher_box_index_for_tick(authored)
	return String(FighterRoster.PITCHER_BOX_FILES[index])


# ---------------------------------------------------------------------------
# J, guard, walk — the same quad-vs-sprite invariant, without a pose name table
# ---------------------------------------------------------------------------

func _case_jab() -> void:
	print("\n-- case j (J jab, 160 px) --")
	_case = "j"
	var arena = await _spawn(HIT_SPACING)
	if arena == null:
		return
	var bb := _billboard(arena, "p1")
	if bb == null:
		_fail("j: P1 is not drawn by a FighterBillboard3D")
		arena.queue_free()
		return
	var p1: BaseFighter = arena.p1
	var idle_tex := _quad_texture(bb)
	var rows: Array = []
	var started := false
	for f in 60:
		p1.global_position = Vector2(LEFT_X, FLOOR_Y)
		p1.command.light = f == 4
		await physics_frame
		var attacking: bool = p1.state in [BaseFighter.State.ATTACK_STARTUP,
				BaseFighter.State.ATTACK_ACTIVE, BaseFighter.State.ATTACK_RECOVERY]
		if attacking:
			started = true
			var row: Dictionary = _sample(p1, bb)
			row["frame"] = f
			rows.append(row)
		elif started:
			break
	p1.command.light = false
	_rows = rows
	_print_table(rows)
	_check(rows.size() > 0, "j: the jab played (%d frames)" % rows.size())
	var disagree := _disagreements(rows)
	_check(disagree == 0, "j: the quad follows the sprite on every jab frame (%d bad)" % disagree)
	var distinct := {}
	for row in rows:
		distinct[String(row["quad_tex"])] = true
	_check(distinct.size() > 0 and not (distinct.size() == 1 and distinct.has(idle_tex)),
		"j: the quad leaves the idle drawing for J (idle %s, saw %s)" % [
			idle_tex, str(distinct.keys())])
	arena.queue_free()
	await process_frame
	await process_frame


func _case_guard() -> void:
	print("\n-- case guard (guard held, 160 px) --")
	_case = "guard"
	var arena = await _spawn(HIT_SPACING)
	if arena == null:
		return
	var bb := _billboard(arena, "p1")
	if bb == null:
		_fail("guard: P1 is not drawn by a FighterBillboard3D")
		arena.queue_free()
		return
	var p1: BaseFighter = arena.p1
	var idle_tex := _quad_texture(bb)
	var rows: Array = []
	for f in 40:
		p1.global_position = Vector2(LEFT_X, FLOOR_Y)
		p1.command.guard = true
		await physics_frame
		if f >= 8:
			var row: Dictionary = _sample(p1, bb)
			row["frame"] = f
			rows.append(row)
	p1.command.guard = false
	_rows = rows
	_print_table(rows)
	var disagree := _disagreements(rows)
	_check(disagree == 0, "guard: the quad follows the sprite while guarding (%d bad)" % disagree)
	var distinct := {}
	for row in rows:
		distinct[String(row["quad_tex"])] = true
	_check(distinct.size() > 0 and not (distinct.size() == 1 and distinct.has(idle_tex)),
		"guard: the quad leaves the idle drawing for guard (idle %s, saw %s)" % [
			idle_tex, str(distinct.keys())])
	arena.queue_free()
	await process_frame
	await process_frame


func _case_walk() -> void:
	print("\n-- case walk (walking away, 160 px) --")
	_case = "walk"
	var arena = await _spawn(HIT_SPACING)
	if arena == null:
		return
	var bb := _billboard(arena, "p1")
	if bb == null:
		_fail("walk: P1 is not drawn by a FighterBillboard3D")
		arena.queue_free()
		return
	var p1: BaseFighter = arena.p1
	var rows: Array = []
	for f in 40:
		p1.command.move_x = -1.0
		await physics_frame
		if f >= 8:
			var row: Dictionary = _sample(p1, bb)
			row["frame"] = f
			rows.append(row)
	p1.command.move_x = 0.0
	_rows = rows
	_print_table(rows)
	var disagree := _disagreements(rows)
	_check(disagree == 0, "walk: the quad follows the sprite while walking (%d bad)" % disagree)
	var distinct := {}
	for row in rows:
		distinct[String(row["quad_tex"])] = true
	_check(distinct.size() > 1, "walk: the walk still animates (%d distinct drawings)" % distinct.size())
	arena.queue_free()
	await process_frame
	await process_frame


func _disagreements(rows: Array) -> int:
	var bad := 0
	for row in rows:
		if String(row["sprite_tex"]) != String(row["quad_tex"]):
			bad += 1
	return bad


# ---------------------------------------------------------------------------
# Combat baseline — J, K and L at 160 / 190.31 / 250.94 px
# ---------------------------------------------------------------------------

## Grounded J, K and L on the real arena against L!ckshot, at the three spacings the reach
## checks name. Each entry is the damage the defender loses from one press. K's three rows are
## the same numbers `live_match_check._check_heavy_reach()` pins; this table adds J and L at
## 190.31 and 250.94 so a drawing change cannot quietly move a hurt box, a reach or a damage
## value. Recorded from `8d50d9d` and asserted from then on.
const BASELINE_SPACINGS := [160.0, 190.31, 250.94]
const BASELINE := {
	"J": [8, 0, 0],
	"K": [15, 0, 0],
	"L": [15, 0, 0],
}


func _case_baseline() -> void:
	print("\n-- case baseline (grounded J/K/L, damage per press) --")
	_case = "baseline"
	print("move | spacing | damage | verdict")
	for move in ["J", "K", "L"]:
		var got: Array = []
		for spacing in BASELINE_SPACINGS:
			var damage := await _one_press(move, float(spacing))
			got.append(damage)
			print("%4s | %7.2f | %6d | %s" % [move, float(spacing), damage,
				"hit" if damage > 0 else "whiff"])
		var want: Array = BASELINE[move]
		_check(got == want, "baseline: %s damage %s matches the shipped %s" % [
			move, str(got), str(want)])


## One press of one move at a fixed gap. Returns the defender's health loss.
func _one_press(move: String, spacing: float) -> int:
	var arena = await _spawn(spacing)
	if arena == null:
		return -1
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var hp_before := int(p2.health)
	for f in 60:
		p1.global_position = Vector2(LEFT_X, FLOOR_Y)
		p2.global_position = Vector2(LEFT_X + spacing, FLOOR_Y)
		p1.command.move_x = 0.0
		if f == 4:
			if move == "J":
				p1.command.light = true
			elif move == "K":
				p1.command.heavy = true
			else:
				p1.command.tump = true
		await physics_frame
		if f == 4:
			p1.command.light = false
			p1.command.heavy = false
			p1.command.tump = false
	var damage := hp_before - int(p2.health)
	arena.queue_free()
	await process_frame
	await process_frame
	return damage


# ---------------------------------------------------------------------------
# Reporting
# ---------------------------------------------------------------------------

func _check(ok: bool, line: String) -> void:
	_checks += 1
	if ok:
		print("PASS  " + line)
	else:
		_fails += 1
		print("FAIL  " + line)


func _fail(line: String) -> void:
	_check(false, line)


func _print_table(rows: Array) -> void:
	if rows.is_empty():
		print("(no frames sampled)")
		return
	print("frame | state           | sf | tick | hitstop | sprite drawing               | quad drawing                 | agree")
	for row in rows:
		print("%5d | %-15s | %2d | %4d | %7d | %-28s | %-28s | %s" % [
			int(row["frame"]), String(row["state"]), int(row["state_frame"]), int(row["tick"]),
			int(row["hitstop"]), String(row["sprite_tex"]), String(row["quad_tex"]),
			"yes" if String(row["sprite_tex"]) == String(row["quad_tex"]) else "NO"])

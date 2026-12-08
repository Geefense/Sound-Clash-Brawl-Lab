extends SceneTree
## PART XXXIII — what C actually does in the playable 2D match, measured on the quad.
##
## The owner reports an "oversized crouching move". This probe answers four questions with the
## real Night match (`arena.fighter_2d = true`, the same switch `&fighter=2d` sets):
##   1. which STATE holding C enters, on which tick, and which drawing reaches the quad;
##   2. whether any ATTACK can start while C is held (the FSM's `State.CROUCH` row is the
##      authority — this measures it);
##   3. what the drawing is drawn at, in metres: the quad's own node scale, the alpha body
##      height and the body WIDTH, against the standing idle measured the same way;
##   4. where the drawn sole sits relative to the fighter's origin.
##
## It changes nothing: no art, no pivot, no scale, no timing. Exit code is always 0 — it
## measures and prints a CROUCHROW line per sampled tick plus a summary.
##
## Run (from `godot/`):
##   godot --headless --path . --script res://tools/crouch_probe.gd
##   godot --headless --path . --script res://tools/crouch_probe.gd -- --case=attack

const LEFT_X := 500.0
const FLOOR_Y := 600.0
const SPACING := 260.0
const SCISSOR := 0.22

var _case := ""
var _bbox_cache: Dictionary = {}
var _fails := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--case="):
			_case = arg.substr(7)
	call_deferred("_run")


func _run() -> void:
	print("\n== CROUCH PROBE (%s) ==" % ("all" if _case == "" else _case))
	if _case == "" or _case == "all":
		for name in ["hold", "attack", "landmarks", "candidate"]:
			await _run_case(name)
	else:
		await _run_case(_case)
	print("\nCROUCH_PROBE DONE (%d failed)" % _fails)
	quit(1 if _fails > 0 else 0)


func _run_case(name: String) -> void:
	if name == "hold":
		await _case_hold()
	elif name == "attack":
		await _case_attack()
	elif name == "landmarks":
		_case_landmarks()
	elif name == "candidate":
		await _case_candidate()


# ---------------------------------------------------------------------------
# The real match, 2D path on
# ---------------------------------------------------------------------------

func _spawn() -> Node:
	var setup = root.get_node_or_null("MatchSetup")
	if setup == null:
		print("CROUCH_PROBE FAIL: no MatchSetup autoload")
		return null
	setup.commit_match(&"feedback", &"lickshot")
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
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
		print("CROUCH_PROBE FAIL: no Arena3D layer")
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
	p2.reset_for_round(Vector2(LEFT_X + SPACING, FLOOR_Y))
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)
	await physics_frame
	return arena


func _billboard(arena: Node) -> FighterBillboard3D:
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		return null
	return arena3d.models.get("p1") as FighterBillboard3D


func _tex_name(tex: Texture2D) -> String:
	if tex == null:
		return "<none>"
	var path := tex.resource_path
	return path.get_file() if path != "" else "<id:%d>" % int(tex.get_instance_id())


func _quad_texture(bb: FighterBillboard3D) -> String:
	if bb == null or bb.mat == null:
		return "<no-material>"
	return _tex_name(bb.mat.albedo_texture)


func _sprite_texture(fighter: BaseFighter) -> String:
	if fighter == null or fighter.sprite == null or fighter.sprite.sprite_frames == null:
		return "<none>"
	return _tex_name(fighter.sprite.sprite_frames.get_frame_texture(
		fighter.sprite.animation, fighter.sprite.frame))


## Alpha body box of a drawing at the material's 0.22 scissor, in the drawing's own pixels.
func _bbox(tex: Texture2D) -> Rect2i:
	if tex == null:
		return Rect2i()
	var key := int(tex.get_instance_id())
	if _bbox_cache.has(key):
		return _bbox_cache[key]
	var img := tex.get_image()
	if img == null:
		return Rect2i()
	if img.is_compressed():
		img.decompress()
	var w := img.get_width()
	var h := img.get_height()
	var x0 := w
	var y0 := h
	var x1 := -1
	var y1 := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= SCISSOR:
				if x < x0:
					x0 = x
				if x > x1:
					x1 = x
				if y < y0:
					y0 = y
				if y > y1:
					y1 = y
	var box := Rect2i(x0, y0, maxi(x1 - x0 + 1, 0), maxi(y1 - y0 + 1, 0))
	_bbox_cache[key] = box
	return box


func _blank(f: BaseFighter) -> void:
	f.command.move_x = 0.0
	f.command.jump = false
	f.command.guard = false
	f.command.crouch = false
	f.command.light = false
	f.command.heavy = false
	f.command.tump = false
	f.command.upper_box = false
	f.command.taunt = false
	f.command.grab = false


## Everything the screen can be asked about this instant.
func _sample(f: BaseFighter, bb: FighterBillboard3D, tick: int, note: String) -> Dictionary:
	var tex: Texture2D = bb.mat.albedo_texture if bb != null and bb.mat != null else null
	var px := float(bb.get("_pixel_size")) if bb != null else 0.0
	var scale := Vector2.ZERO
	if bb != null and bb.quad != null:
		scale = Vector2(bb.quad.scale.x, bb.quad.scale.y)
	var box := _bbox(tex)
	var h := float(tex.get_height()) if tex != null else 0.0
	var body_h := float(box.size.y) * px
	var body_w := float(box.size.x) * px
	# The drawn sole, measured from the quad's own placement: row (box bottom) in world y.
	# Quad is centred on its node position, y-up, so texture row r sits at
	#   position.y + (h/2 - r) * px.  Report the body's top and bottom EDGES.
	var sole_y := NAN
	var crown_y := NAN
	if tex != null and bb != null and bb.quad != null:
		var centre := float(bb.quad.position.y)
		var half := float(tex.get_height()) * 0.5
		sole_y = centre + (half - float(box.position.y + box.size.y)) * px
		crown_y = centre + (half - float(box.position.y)) * px
	var row := {
		"tick": tick,
		"note": note,
		"state": BaseFighter.State.keys()[f.state],
		"state_frame": f.state_frame,
		"attack_tick": f.attack_tick(),
		"anim": String(f.sprite.animation) if f.sprite != null else "",
		"sprite_tex": _sprite_texture(f),
		"quad_tex": _quad_texture(bb),
		"canvas_px": Vector2i(tex.get_width(), tex.get_height()) if tex != null else Vector2i.ZERO,
		"px_m": px,
		"quad_m": scale,
		"body_px": Vector2i(box.size.x, box.size.y),
		"body_m": Vector2(body_w, body_h),
		"crown_m": crown_y,
		"sole_m": sole_y,
		"origin_m": float(f.global_position.y),
	}
	print("CROUCHROW " + JSON.stringify(_clean(row)))
	return row


func _clean(row: Dictionary) -> Dictionary:
	var out := {}
	for k in row:
		var v: Variant = row[k]
		if v is float and is_nan(v):
			out[k] = null
		elif v is Vector2 or v is Vector2i:
			out[k] = str(v)
		else:
			out[k] = v
	return out


# ---------------------------------------------------------------------------
# hold — what C does, tick by tick, and how it returns
# ---------------------------------------------------------------------------

func _case_hold() -> void:
	print("\n-- case hold: 3 ticks idle, C held 10 ticks, C released 5 ticks --")
	var arena: Node = await _spawn()
	if arena == null:
		return
	var bb := _billboard(arena)
	var p1: BaseFighter = arena.p1
	if bb == null:
		print("CROUCH_PROBE FAIL: P1 is not a FighterBillboard3D")
		arena.queue_free()
		return
	var rows: Array = []
	_blank(p1)
	for i in 3:
		await physics_frame
		rows.append(_sample(p1, bb, i, "idle"))
	for i in 10:
		p1.command.crouch = true
		await physics_frame
		rows.append(_sample(p1, bb, 3 + i, "C held"))
	p1.command.crouch = false
	for i in 5:
		await physics_frame
		rows.append(_sample(p1, bb, 13 + i, "C released"))
	_summarise(rows)
	arena.queue_free()


# ---------------------------------------------------------------------------
# attack — can any attack start while C is held?
# ---------------------------------------------------------------------------

func _case_attack() -> void:
	print("\n-- case attack: C held, every attack key pressed in turn --")
	var arena: Node = await _spawn()
	if arena == null:
		return
	var bb := _billboard(arena)
	var p1: BaseFighter = arena.p1
	if bb == null:
		print("CROUCH_PROBE FAIL: P1 is not a FighterBillboard3D")
		arena.queue_free()
		return
	var pressed := [
		["light", "J"], ["heavy", "K"], ["tump", "L"], ["upper_box", "I"],
		["guard", "S"], ["jump", "W"], ["taunt", "T"], ["grab", "U"],
	]
	var rows: Array = []
	var attacks_started := 0
	var states_seen := {}
	for i in 26:
		_blank(p1)
		p1.command.crouch = true
		var note := "C held"
		# One key per pair of ticks, after the crouch has settled on tick 2.
		var slot := (i - 3) / 2
		if i >= 3 and slot < pressed.size():
			p1.command[pressed[slot][0]] = true
			note = "C + %s" % String(pressed[slot][1])
		await physics_frame
		var row := _sample(p1, bb, i, note)
		rows.append(row)
		states_seen[String(row["state"])] = true
		if int(row["attack_tick"]) >= 0:
			attacks_started += 1
	print("CROUCHATTACK states seen while C held: %s" % str(states_seen.keys()))
	print("CROUCHATTACK ticks with a live attack_tick() while C held: %d" % attacks_started)
	print("CROUCHATTACK drawings on the quad while C held: %s" % str(
		_drawings(rows)))
	_summarise(rows)
	arena.queue_free()


func _drawings(rows: Array) -> Array:
	var out: Array = []
	for row in rows:
		var name := String(row["quad_tex"])
		if not out.has(name):
			out.append(name)
	return out


func _summarise(rows: Array) -> void:
	var by_anim := {}
	for row in rows:
		var key := "%s | %s" % [String(row["state"]), String(row["quad_tex"])]
		if not by_anim.has(key):
			by_anim[key] = {
				"ticks": [],
				"body_m": row["body_m"],
				"quad_m": row["quad_m"],
				"px_m": row["px_m"],
				"crown_m": row["crown_m"],
				"sole_m": row["sole_m"],
				"anim": row["anim"],
			}
		by_anim[key]["ticks"].append(int(row["tick"]))
	for key in by_anim:
		var e: Dictionary = by_anim[key]
		print("CROUCHSUM %-34s anim=%-8s ticks=%s px/m=%.2f quad=%s body_m=%s crown=%s sole=%s" % [
			key, String(e["anim"]), str(e["ticks"]), float(e["px_m"]), str(e["quad_m"]),
			str(e["body_m"]),
			"null" if e["crown_m"] == null else "%.3f" % float(e["crown_m"]),
			"null" if e["sole_m"] == null else "%.3f" % float(e["sole_m"])])


# ---------------------------------------------------------------------------
# landmarks — the two drawings' own pixels, at the one locked px/m
# ---------------------------------------------------------------------------

func _case_landmarks() -> void:
	print("\n-- case landmarks: idle vs crouch, in the drawing's own pixels --")
	var px: float = Match2DArt.LOCKED_PX_PER_M.get(&"feedback", 0.0)
	print("CROUCHLAND locked px/m = %.4f  (1.542 m over the standing body)" % px)
	for pair in [
		["idle", Match2DArt.FEEDBACK_ART[&"idle"]["texture"]],
		["crouch", Match2DArt.FEEDBACK_ART[&"crouch"]["texture"]],
	]:
		var anim := StringName(pair[0])
		var tex: Texture2D = pair[1]
		var box := _bbox(tex)
		var h := float(tex.get_height())
		var w := float(tex.get_width())
		# Widest row and its y fraction: the structural row that decides how wide the pose
		# reads on screen (an extended arm or a spread stance, not the head).
		var img := tex.get_image()
		if img.is_compressed():
			img.decompress()
		var widest := 0
		var widest_y := 0
		for y in range(box.position.y, box.position.y + box.size.y):
			var count := 0
			for x in range(box.position.x, box.position.x + box.size.x):
				if img.get_pixel(x, y).a >= SCISSOR:
					count += 1
			if count > widest:
				widest = count
				widest_y = y
		var sole := Match2DArt.sole_row_for(&"feedback", anim, tex)
		print("CROUCHLAND %-7s file=%-24s canvas=%dx%d body_px=%dx%d body_m=%.3f x %.3f  crown_m=%.3f sole_row=%.3f (%.1f px) sole_m_from_canvas_top=%.3f widest_row=%d (y=%.2f of body) widest_px=%d (%.3f m)" % [
			String(anim), tex.resource_path.get_file(), int(w), int(h),
			box.size.x, box.size.y,
			float(box.size.x) / px, float(box.size.y) / px,
			float(box.size.y) / px,
			sole, sole * h, sole,
			widest_y,
			float(widest_y - box.position.y) / float(maxi(box.size.y, 1)),
			widest, float(widest) / px])


# ---------------------------------------------------------------------------
# candidate — the tighter C drawing, on the real quad, against the shipped one
# ---------------------------------------------------------------------------

const CANDIDATE_FILE := "07_crouch_tight_v1.png"


func _check(label: String, ok: bool, detail: String) -> void:
	if not ok:
		_fails += 1
	print("CROUCHCAND %s %-46s %s" % ["PASS" if ok else "FAIL", label, detail])


## PART XXXIV: `&crouch_cand=1` is the only way the match shows the candidate. This case proves
## (a) the art table swaps ONLY the crouch entry when the static is armed, and (b) the drawing the
## billboard binds is the candidate, seated on the same sole row at the same scale as the shipped
## C drawing, with only its width changed.
func _case_candidate() -> void:
	print("\n-- case candidate: the tighter C drawing on the quad, versus the shipped one --")
	# (a) the table, armed and unarmed, without touching a scene.
	Match2DArt.crouch_candidate = false
	var plain: Dictionary = Match2DArt.art_table(&"feedback")
	_check("unarmed table IS the shipped table", plain == Match2DArt.FEEDBACK_ART,
		"crouch=%s" % String(plain[&"crouch"]["texture"].resource_path.get_file()))
	Match2DArt.crouch_candidate = true
	var armed: Dictionary = Match2DArt.art_table(&"feedback")
	var shipped_n: int = Match2DArt.FEEDBACK_ART.size()
	var same_others := true
	for anim in Match2DArt.FEEDBACK_ART:
		if anim == &"crouch":
			continue
		if armed[anim] != Match2DArt.FEEDBACK_ART[anim]:
			same_others = false
	_check("armed table swaps ONLY crouch", same_others and armed.size() == shipped_n,
		"%d entries, others identical=%s" % [armed.size(), str(same_others)])
	_check("armed crouch IS the candidate",
		armed[&"crouch"]["texture"] == Match2DArt.FEEDBACK_CROUCH_CANDIDATE,
		String(armed[&"crouch"]["texture"].resource_path.get_file()))
	# `TestArena.gd` has no `class_name` and cannot be PRELOADED from a tool (its class body
	# touches project autoloads), but it loads fine at runtime; the parser is reached that way.
	var arena_script = load("res://scripts/TestArena.gd")
	_check("`&crouch_cand=1` is the only arming value",
		arena_script != null
			and arena_script.should_use_crouch_candidate("?fighter=2d&crouch_cand=1")
			and not arena_script.should_use_crouch_candidate("?fighter=2d")
			and not arena_script.should_use_crouch_candidate("?crouch_cand=0")
			and not arena_script.should_use_crouch_candidate("?crouch_cand=true"),
		"1 arms, everything else is inert")
	Match2DArt.crouch_candidate = false

	# (b) the quad, in the real Night match with the 2D path on.
	var arena: Node = await _spawn()
	if arena == null:
		return
	var bb := _billboard(arena)
	var p1: BaseFighter = arena.p1
	if bb == null:
		_check("P1 is a billboard", false, "no FighterBillboard3D")
		arena.queue_free()
		return
	_blank(p1)
	p1.command.crouch = true
	for i in 4:
		await physics_frame
	var before := _sample(p1, bb, 0, "shipped C")
	# The same swap `apply_match_2d_art()` makes when the static is armed: one frame texture.
	var frames := p1.sprite.sprite_frames
	while frames.get_frame_count(&"crouch") > 0:
		frames.remove_frame(&"crouch", 0)
	frames.add_frame(&"crouch", Match2DArt.FEEDBACK_CROUCH_CANDIDATE, 1.0)
	# The billboard re-binds its texture when the fighter's ANIMATION changes, not when a frame of
	# the animation it is already playing is swapped underneath it. Leaving C and pressing it again
	# is what a real `&crouch_cand=1` boot does anyway (the table is installed before the first
	# frame), and it makes the quad read the new frame.
	p1.command.crouch = false
	await physics_frame
	p1.command.crouch = true
	for i in 3:
		await physics_frame
	var after := _sample(p1, bb, 1, "candidate C")

	_check("shipped C drawing on the quad", String(before["quad_tex"]) == "07_crouch_full.png",
		String(before["quad_tex"]))
	_check("candidate C drawing on the quad", String(after["quad_tex"]) == CANDIDATE_FILE,
		String(after["quad_tex"]))
	_check("sprite and quad agree", String(after["sprite_tex"]) == String(after["quad_tex"]),
		"sprite=%s quad=%s" % [String(after["sprite_tex"]), String(after["quad_tex"])])
	_check("same canvas", before["canvas_px"] == after["canvas_px"],
		"%s vs %s" % [str(before["canvas_px"]), str(after["canvas_px"])])
	_check("same quad node scale", before["quad_m"] == after["quad_m"],
		"%s vs %s" % [str(before["quad_m"]), str(after["quad_m"])])
	_check("same px/m", is_equal_approx(float(before["px_m"]), float(after["px_m"])),
		"%.4f" % float(after["px_m"]))
	var sole_delta := absf(float(after["sole_m"]) - float(before["sole_m"]))
	_check("sole on the same ground line", sole_delta < 0.002, "delta %.5f m" % sole_delta)
	_check("same drawn height",
		absf(float(after["body_m"].y) - float(before["body_m"].y)) < 0.002,
		"%.3f m vs %.3f m" % [float(before["body_m"].y), float(after["body_m"].y)])
	_check("narrower drawn body", float(after["body_m"].x) < float(before["body_m"].x) - 0.1,
		"%.3f m vs %.3f m" % [float(before["body_m"].x), float(after["body_m"].x)])
	_check("still State.CROUCH", String(after["state"]) == "CROUCH", String(after["state"]))
	print("CROUCHCAND body_m %s -> %s  (quad %s -> %s, sole %.4f -> %.4f m)" % [
		str(before["body_m"]), str(after["body_m"]),
		str(before["quad_m"]), str(after["quad_m"]),
		float(before["sole_m"]), float(after["sole_m"])])
	arena.queue_free()

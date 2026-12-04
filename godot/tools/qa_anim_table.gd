extends SceneTree
## PART XVI (`&qa_anim` / Feedback C·S·W): the measured animation table, headless.
##
## Run: godot --headless --path godot --script res://tools/qa_anim_table.gd
##
## Boots the REAL TestArena with the `&fighter=2d` switch on, drives Feedback through every
## state the real match can show, and prints, per drawing:
##   * which file plays, its decoded size and the alpha box measured from that image,
##   * the pack scale (`ANIM_SCALE × cap ratio × FIGHTER_ART_SCALE`) and offset BaseFighter used,
##   * the billboard's metres-per-pixel, the drawn figure in metres, and where the drawn sole
##     sits relative to the sand,
##   * the quad's aspect against the source drawing's aspect (a stretched pose shows up here).
##
## This tool lives under tools/, which the export preset excludes, so `get_image()` here never
## reaches the shipped build (the match itself reads no pixels — see PART XVI A2).

const CAPTURES := [
	{"tag": "idle", "ticks": 26, "cmd": {}},
	{"tag": "walk", "ticks": 26, "cmd": {"move_x": 1.0}},
	{"tag": "crouch_C", "ticks": 26, "cmd": {"crouch": true}},
	{"tag": "guard_S", "ticks": 26, "cmd": {"guard": true}},
	{"tag": "jump_W", "ticks": 44, "cmd": {"jump_on": 1}},
	{"tag": "K_heavy", "ticks": 34, "cmd": {"heavy_on": 1}},
	{"tag": "L_tump", "ticks": 30, "cmd": {"tump_on": 1}},
	{"tag": "J_light", "ticks": 20, "cmd": {"light_on": 1}},
	{"tag": "I_upper", "ticks": 30, "cmd": {"upper_box_on": 1}},
	{"tag": "taunt_T", "ticks": 70, "cmd": {"taunt_on": 1}},
]

var _rows := {}
var _seen := {}
var _order: Array[String] = []
var _camera: Camera3D = null


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	FighterRoster.USE_2D_FEEDBACK = true
	var setup = root.get_node_or_null("MatchSetup")
	if setup != null:
		setup.commit_match(&"feedback", &"lickshot")
		setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
	# PART XVI A6: the 2D match is the export's default now, so the probe asks for it on the
	# arena rather than through the roster static `_ready` overwrites.
	arena.fighter_2d = true
	var rounds := arena.get_node_or_null("RoundController")
	if rounds != null:
		rounds.enabled = false
	root.add_child(arena)
	await process_frame
	await physics_frame
	for i in 6:
		await physics_frame
	var arena3d = arena.get("arena3d")
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var art: Node3D = arena3d.models.get("p1") if arena3d != null else null
	_camera = arena3d.camera if arena3d != null else null
	if art == null or p1 == null:
		print("PROBE FAIL: no 2D billboard  arena3d=%s p1=%s models=%s 2d=%s" % [
			str(arena3d != null), str(p1 != null),
			str(arena3d.models.keys() if arena3d != null else []),
			str(FighterRoster.USE_2D_FEEDBACK)])
		quit(1)
		return
	arena.sparring.set_process(false)
	arena.sparring.set_physics_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	var cmd1 := BaseFighter.Command.new()
	var cmd2 := BaseFighter.Command.new()
	p1.command = cmd1
	p2.command = cmd2
	print("PROBE  Feedback 2D billboard  texture=%s" % String(art.name))
	print("%-9s %-16s %-9s %-5s %-5s %-9s %-9s %-8s %-8s %-7s %-6s %-6s" % [
		"state", "anim", "file", "tex", "figH", "scale.y", "px_m", "drawn_m", "sole_m", "aspect", "y_sole", "y_crown"])

	for cap in CAPTURES:
		_blank(cmd1)
		var tick := 0
		var on_key := ""
		for k in ["jump_on", "heavy_on", "tump_on", "light_on", "upper_box_on", "taunt_on"]:
			if cap["cmd"].has(k):
				on_key = k
		while tick < int(cap["ticks"]):
			_blank(cmd1)
			cmd1.move_x = float(cap["cmd"].get("move_x", 0.0))
			cmd1.crouch = bool(cap["cmd"].get("crouch", false))
			cmd1.guard = bool(cap["cmd"].get("guard", false))
			if on_key != "":
				var field := on_key.trim_suffix("_on")
				cmd1.set(field, tick == 2)
			p1.command = cmd1
			await physics_frame
			_tick += 1
			_sample(p1, art, String(cap["tag"]))
			tick += 1
		# Let the state settle before the next capture.
		_blank(cmd1)
		p1.command = cmd1
		for i in 14:
			await physics_frame
	# Hit reactions and KO, driven by L!ckshot landing a heavy on Feedback.
	_blank(cmd2)
	p2.command = cmd2
	var ko_started := false
	for round_i in 6:
		cmd2.heavy = round_i == 2
		cmd2.move_x = 1.0 if round_i < 2 else 0.0
		p2.command = cmd2
		for i in 40:
			await physics_frame
			_sample(p1, art, "reaction")
		if p1.state == BaseFighter.State.KO or p1.health <= 0:
			ko_started = true
			break
	for i in 40:
		await physics_frame
		_sample(p1, art, "KO")
	# PART XVI B1/C2: L!ckshot's own table, REPORT ONLY. Same columns, so the two fighters can be
	# read side by side; nothing here writes a scale, an offset or a sole row.
	var art2: Node3D = arena3d.models.get("p2") if arena3d != null else null
	if art2 != null and p2 != null:
		print("\nPROBE  L!ckshot 2D billboard  texture=%s" % String(art2.name))
		var lic_caps := [
			{"tag": "LIC idle", "cmd": {}, "ticks": 3},
			{"tag": "LIC walk", "cmd": {"move_x": 1.0}, "ticks": 20},
			{"tag": "LIC crouch", "cmd": {"crouch": true}, "ticks": 6},
			{"tag": "LIC jump", "cmd": {"jump_on": true}, "ticks": 10},
			{"tag": "LIC taunt", "cmd": {"taunt_on": true}, "ticks": 24},
			{"tag": "LIC K", "cmd": {"heavy_on": true}, "ticks": 10},
			{"tag": "LIC L", "cmd": {"tump_on": true}, "ticks": 8},
		]
		for cap in lic_caps:
			_blank(cmd2)
			var lic_tick := 0
			var lic_key := ""
			for k in ["jump_on", "heavy_on", "tump_on", "light_on", "upper_box_on", "taunt_on"]:
				if cap["cmd"].has(k):
					lic_key = k
			while lic_tick < int(cap["ticks"]):
				_blank(cmd2)
				cmd2.move_x = float(cap["cmd"].get("move_x", 0.0))
				cmd2.crouch = bool(cap["cmd"].get("crouch", false))
				cmd2.guard = bool(cap["cmd"].get("guard", false))
				if lic_key != "":
					cmd2.set(lic_key.trim_suffix("_on"), lic_tick == 2)
				p2.command = cmd2
				await physics_frame
				_sample(p2, art2, String(cap["tag"]))
				lic_tick += 1
			_blank(cmd2)
			p2.command = cmd2
			for i in 14:
				await physics_frame
	print("")
	for key in _order:
		print(_rows[key])
	print("\nPROBE total distinct drawings: %d   ko=%s" % [_order.size(), str(ko_started)])
	arena.queue_free()
	await process_frame
	quit(0)


var _tick := 0


func _blank(c: BaseFighter.Command) -> void:
	c.move_x = 0.0
	c.jump = false
	c.guard = false
	c.crouch = false
	c.light = false
	c.heavy = false
	c.tump = false
	c.upper_box = false
	c.taunt = false
	c.grab = false


func _sample(p1: BaseFighter, art, tag: String) -> void:
	var frames: SpriteFrames = p1.sprite.sprite_frames
	if frames == null:
		return
	var anim := p1.sprite.animation
	var tex: Texture2D = frames.get_frame_texture(anim, p1.sprite.frame)
	if tex == null:
		return
	var quad: MeshInstance3D = art.quad
	var mat: StandardMaterial3D = art.mat
	if quad == null or mat == null or mat.albedo_texture == null:
		return
	# Only measure a frame the billboard has actually laid out: the quad's size still belongs to
	# the previous drawing until `_refresh` runs for this one, and mixing the two reads a
	# metres-per-pixel that no frame ever had.
	if mat.albedo_texture != tex:
		return
	var frame := p1.sprite.frame
	var key := "%s|%s|%d" % [tag, String(anim), frame]
	if _seen.has(key):
		return
	_seen[key] = true
	var tex_h := float(tex.get_height())
	var px := quad.scale.y / maxf(tex_h, 1.0)
	var img: Image = tex.get_image()
	var box := _solid_box(img, 0.22)
	var used_h := float(box.size.y)
	var drawn := used_h * px
	var aspect_src := float(tex.get_width()) / maxf(tex_h, 1.0)
	var aspect_quad := quad.scale.x / maxf(quad.scale.y, 0.00001)
	# Where the drawing actually is on the match camera: the sole row's screen y and the
	# crown's, so "bigger" and "sunk" become numbers instead of impressions.
	var sole_screen := -1.0
	var crown_screen := -1.0
	var match_cam: Camera3D = _camera
	if match_cam != null and quad != null:
		var h := tex_h
		var sole_px := float(box.position.y + box.size.y) - (h * 0.5)
		var crown_px := float(box.position.y) - (h * 0.5)
		var centre: Vector3 = quad.global_position
		sole_screen = match_cam.unproject_position(centre + Vector3(0, -sole_px * px, 0)).y
		crown_screen = match_cam.unproject_position(centre + Vector3(0, -crown_px * px, 0)).y
	var sole_frac := float(box.position.y + box.size.y) / maxf(tex_h, 1.0)
	var fig_frac := used_h / maxf(tex_h, 1.0)
	var line := "%-9s %-16s %-22s %-4d %-4d %-9.4f %-9.5f %-8.3f %-8.3f %-7.4f %-6.1f %-6.1f  f=%-8d sole=%.6f fig=%.6f" % [
		tag, String(anim), String(tex.resource_path).get_file(), int(tex.get_width()), int(used_h),
		float(p1.get("_anim_base_scale").y), px, drawn, art.drawn_sole_m(), aspect_src,
		sole_screen, crown_screen, frame, sole_frac, fig_frac]
	_rows[key] = line
	_order.append(key)


## The alpha box at the same threshold the billboard scissors at (0.22), measured on the
## decoded image. `get_used_rect()` alone reports the full canvas on the hand-keyed frames,
## whose background keeps a few near-zero alpha pixels.
func _solid_box(img: Image, threshold: float) -> Rect2i:
	if img == null:
		return Rect2i()
	var w := img.get_width()
	var h := img.get_height()
	var top := -1
	var bottom := -1
	var left := -1
	var right := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= threshold:
				if top < 0:
					top = y
				bottom = y
				if left < 0 or x < left:
					left = x
				if x > right:
					right = x
	if top < 0:
		return Rect2i()
	return Rect2i(left, top, right - left + 1, bottom - top + 1)

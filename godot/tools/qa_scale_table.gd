extends SceneTree
## PART XIX (2026-12-05) — the BEFORE/AFTER scale table, measured off the live billboard.
##
## Run: godot --headless --path godot --script res://tools/qa_scale_table.gd -- --out=/path/x.json
##
## Boots the REAL TestArena on the 2D branch (the Web build's default: `TestArena.gd` 608-610),
## warms both fighters so Feedback's eight-drawing K chain and both sheets exist, then plays
## EVERY animation, frame by frame, on each fighter and reads the numbers the node itself laid
## out (`FighterBillboard3D._refresh_match_2d()` / `_place()`):
##   file, decoded size, `anim_source_max` value and whether it was an explicit entry,
##   the quad's own scale in metres, the metres-per-decoded-pixel that scale implies,
##   the drawing's alpha figure at the billboard's 0.22 scissor, and the sole row's Y.
## Nothing here writes a scale, an offset or a table — it is a measuring tool — and tools/ is
## excluded from the export preset, so `get_image()` never reaches the shipped build.
##
## It is deliberately version-agnostic: it reads the quad's transform instead of re-deriving
## PART XVII's maths, so the same script measures `8a0434f`, `b9f5375` and this branch and the
## three columns are directly comparable.

var _out_path := "user://scale_table.json"


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--out="):
			_out_path = arg.trim_prefix("--out=")
	call_deferred("_run")


func _run() -> void:
	FighterRoster.USE_2D_FEEDBACK = true
	var setup = root.get_node_or_null("MatchSetup")
	if setup != null:
		setup.commit_match(&"feedback", &"lickshot")
		setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	var arena = packed.instantiate()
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
	if arena3d == null or p1 == null or p2 == null:
		print("PROBE FAIL: no arena3d/p1/p2")
		quit(1)
		return
	arena.sparring.set_process(false)
	arena.sparring.set_physics_process(false)
	p1.use_local_input = false
	p2.use_local_input = false
	p1.command = BaseFighter.Command.new()
	p2.command = BaseFighter.Command.new()
	p1.set_physics_process(false)
	p2.set_physics_process(false)
	# Warm exactly what the LOADING overlay warms: both sheets' drawings and K's chain. Feedback's
	# chain lives on a private copy of his sheet, so this is what puts `box_chain_0..7` into
	# `sprite_frames` for the sweep below.
	p1.warm_match_2d_art()
	for art_key in ["p1", "p2"]:
		var art = arena3d.models.get(art_key)
		if art != null and art.has_method("warm_drawings"):
			art.warm_drawings()
	await process_frame

	var report := {
		"commit": OS.get_environment("QA_COMMIT"),
		"label": OS.get_environment("QA_LABEL"),
		"fighters": {},
		"viewport": {
			"width": root.get_visible_rect().size.x,
			"height": root.get_visible_rect().size.y,
			"display": DisplayServer.get_name(),
		},
	}
	for pair in [[p1, "p1"], [p2, "p2"]]:
		var f: BaseFighter = pair[0]
		var art = arena3d.models.get(pair[1])
		report["fighters"][String(f.fighter_key)] = await _table_for(f, art)
	var file := FileAccess.open(_out_path, FileAccess.WRITE)
	if file != null:
		file.store_string(JSON.stringify(report, "\t"))
		file.close()
		print("WROTE %s" % _out_path)
	else:
		print("PROBE FAIL: cannot write %s" % _out_path)
	arena.queue_free()
	await process_frame
	quit(0)


func _table_for(f: BaseFighter, art) -> Dictionary:
	var out := {"anims": {}, "default_native": f.anim_source_max_default,
		"match_2d": bool(art.match_2d) if art != null else false,
		"art": String(art.name) if art != null else ""}
	var frames: SpriteFrames = f.sprite.sprite_frames
	if art == null or frames == null:
		return out
	var names: Array = frames.get_animation_names()
	names.sort()
	for anim in names:
		var rows: Array = []
		var count := frames.get_frame_count(anim)
		for i in count:
			var tex: Texture2D = frames.get_frame_texture(anim, i)
			if tex == null:
				continue
			# Drive the live sprite, then let the billboard's own `_process` lay the frame out.
			f.sprite.play(anim)
			f.sprite.frame = i
			await process_frame
			await process_frame
			rows.append(_measure(f, art, StringName(anim), tex, i))
		out["anims"][String(anim)] = rows
	return out


func _measure(f: BaseFighter, art, anim: StringName, tex: Texture2D, frame: int) -> Dictionary:
	var key := String(anim)
	var explicit := f.anim_source_max.has(key)
	var canvas_m := float(art.quad.scale.y) if art.quad != null else 0.0
	var h := float(tex.get_height())
	var pixel := canvas_m / maxf(h, 1.0)
	var box := _alpha_box(tex)
	var sole_row = art.get("_sole_row")
	return {
		"frame": frame,
		"file": String(tex.resource_path),
		"file_w": int(tex.get_width()),
		"file_h": int(h),
		"decoded_max": float(maxi(tex.get_width(), tex.get_height())),
		"native": float(f.anim_source_max.get(key, f.anim_source_max_default)),
		"source": "table" if explicit else "default",
		"quad_x_m": float(art.quad.scale.x) if art.quad != null else 0.0,
		"quad_y_m": canvas_m,
		"pixel_m": pixel,
		"px_per_m": 1.0 / pixel if pixel > 0.0 else 0.0,
		"alpha_px": box.size.y,
		"figure_m": float(box.size.y) * pixel,
		"alpha_top": box.position.y,
		"sprite_offset": [f.sprite.offset.x, f.sprite.offset.y],
		"drawn_sole_m": art.drawn_sole_m() if art.has_method("drawn_sole_m") else -1.0,
		"drawn_bottom_m": art.drawn_bottom_m() if art.has_method("drawn_bottom_m") else -1.0,
		"sole_row": float(sole_row) if sole_row != null else -1.0,
	}


## Alpha box at the billboard's own scissor threshold, from the decoded image.
func _alpha_box(tex: Texture2D) -> Rect2i:
	var img := tex.get_image()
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
			if img.get_pixel(x, y).a >= 0.22:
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

extends SceneTree
## PART XXXVII A — the `&mips=1` candidate, proven without a browser.
##
## The billboard's material has asked for `LINEAR_WITH_MIPMAPS` since it was written, and every
## fighter PNG imports with `mipmaps/generate=false`. This tool proves the four things the
## candidate must satisfy:
##
##   (a) the SHIPPED binding is the drawing itself: one mip level, the imported texture, no copy;
##   (b) with the flag on the billboard binds a mipmapped copy — same base size, more than one
##       level — and NOTHING in the layout moved: metres per decoded pixel, the drawn sole and
##       the quad scale are the same numbers as the flag-off run;
##   (c) the copy is built once: after 120 more physics ticks (2 s of idle) the same instance is
##       still bound and the cache has not grown, so the sampler cannot re-upload per frame;
##   (d) with the flag set back to off the match binds the shipped drawing again.
##
## Run headless from inside the godot project:
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p37_mips_check.gd

const QAMatch := preload("res://tools/qa_match.gd")
const IDLE_PATH := "res://assets/sprites/legacy_feedback/night_grade/idle_01.png"
const LS_IDLE_PATH := "res://assets/sprites/lickshot/idle_celebration_stance_df.png"
const TICKS_2S := 120

var Art: Script = null
var failures := 0
var checks := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== P37 MIPS CHECK ===")
	Art = load("res://scripts/fighters/Match2DArt.gd")
	if Art == null:
		print("FAIL: cannot load res://scripts/fighters/Match2DArt.gd")
		quit(1)
		return
	Engine.max_fps = 60

	# (a) what ships.
	var idle: Texture2D = load(IDLE_PATH)
	var ls_idle: Texture2D = load(LS_IDLE_PATH)
	_expect(idle != null and idle.get_width() == 1536 and idle.get_height() == 1024,
		"Feedback idle is the 1536x1024 night_grade drawing")
	_expect(ls_idle != null and ls_idle.get_width() == 279 and ls_idle.get_height() == 523,
		"L!ckshot idle is the 279x523 celebration stance")
	for tex in [idle, ls_idle]:
		var img := (tex as Texture2D).get_image()
		_expect(img != null and not img.has_mipmaps(),
			"%s imports with no mip chain (shipped state)" % tex.resource_path.get_file())
	var base_img := idle.get_image()
	var bleed := _transparent_rgb(base_img)
	print("  info transparent texels carrying bled RGB: %d of %d (fix_alpha_border)"
		% [bleed, base_img.get_width() * base_img.get_height()])

	# (b) flag off: the drawing itself.
	Art.set_mips_for_test(false)
	Art.forget_mips()
	var off := await _boot()
	if off.is_empty():
		quit(1)
		return
	_expect(int(off["albedo_id"]) == idle.get_instance_id(),
		"flag off binds the imported idle texture (no copy)")
	_expect(not (off["albedo"] as Texture2D).get_image().has_mipmaps(),
		"flag off: the bound texture has one level, as it ships")

	# (c) flag on: same layout, a real mip chain, built once.
	Art.set_mips_for_test(true)
	Art.forget_mips()
	var on := await _boot()
	if on.is_empty():
		quit(1)
		return
	var on_tex: Texture2D = on["albedo"]
	_expect(int(on["albedo_id"]) != idle.get_instance_id(), "flag on binds a mipmapped copy")
	_expect(on_tex.get_width() == off["albedo"].get_width()
			and on_tex.get_height() == off["albedo"].get_height(),
		"the copy keeps the base size %dx%d" % [int(on_tex.get_width()), int(on_tex.get_height())])
	var on_img := on_tex.get_image()
	_expect(on_img.has_mipmaps(), "the copy carries a mip chain")
	print("  info mip levels: %d (base %dx%d)"
		% [on_img.get_mipmap_count(), on_img.get_width(), on_img.get_height()])
	for pair in [["pixel_size", 0.0000001], ["sole_m", 0.000001], ["quad_x", 0.000001],
			["quad_y", 0.000001]]:
		var key: String = pair[0]
		_expect(absf(float(on[key]) - float(off[key])) <= float(pair[1]),
			"%s unchanged by the copy (off %.7f, on %.7f)" % [key, float(off[key]), float(on[key])])
	_expect(String(off["anim"]) == "idle" and String(on["anim"]) == "idle",
		"both runs are showing the idle animation")
	var stats: Dictionary = Art.mip_stats()
	print("  info mips built: %d textures, %.2f MB base + %.2f MB mips, %.1f ms"
		% [int(stats["textures"]), float(stats["base_bytes"]) / 1048576.0,
			float(stats["mip_bytes"]) / 1048576.0, float(stats["build_ms"])])

	# The idle is one drawing: 2 s later it must be the same bound texture, still mipmapped.
	var first_id := int(on["albedo_id"])
	var built := int(stats["textures"])
	var first_tex: Texture2D = on["albedo"]
	for i in TICKS_2S:
		await physics_frame
	var late_tex: Texture2D = _albedo(on["billboard"])
	_expect(late_tex != null and late_tex.get_instance_id() == first_id,
		"2 s later the billboard still binds the same drawing (one idle texture)")
	_expect(late_tex != null and late_tex.get_image().has_mipmaps(),
		"2 s later the bound copy still carries its mip chain")
	var grown: Dictionary = Art.mip_stats()
	_expect(int(grown["textures"]) == built,
		"no texture was re-built during the 2 s window (%d, was %d)"
		% [int(grown["textures"]), built])
	_expect(first_tex.get_instance_id() == late_tex.get_instance_id(),
		"the first visible frame and the later frame show the same texture instance")
	await QAMatch.close(self, on["arena"])

	# (d) back to off.
	Art.set_mips_for_test(false)
	Art.forget_mips()
	var back := await _boot()
	if back.is_empty():
		quit(1)
		return
	_expect(int(back["albedo_id"]) == idle.get_instance_id(),
		"flag removed: the shipped drawing is bound again")
	await QAMatch.close(self, back["arena"])
	_finish()


## Boot the real match in its 2D presentation and report what P1's billboard drew.
func _boot() -> Dictionary:
	var arena = await QAMatch.boot(self, &"feedback", &"lickshot", 0, true, true)
	if arena == null:
		print("FAIL: no arena")
		return {}
	var models = arena.arena3d.models if arena.arena3d != null else {}
	if not models.has("p1"):
		print("FAIL: no p1 billboard")
		await QAMatch.close(self, arena)
		return {}
	var billboard = models["p1"]
	var tex: Texture2D = _albedo(billboard)
	if tex == null:
		print("FAIL: the billboard has no albedo texture")
		await QAMatch.close(self, arena)
		return {}
	var quad: MeshInstance3D = billboard.quad
	return {
		"arena": arena,
		"billboard": billboard,
		"albedo": tex,
		"albedo_id": tex.get_instance_id(),
		"anim": String(arena.p1.sprite.animation),
		"pixel_size": float(billboard._drawn_pixel_size()),
		"sole_m": float(billboard.drawn_sole_m()),
		"quad_x": float(quad.scale.x),
		"quad_y": float(quad.scale.y),
	}


func _albedo(billboard) -> Texture2D:
	if billboard == null or billboard.mat == null:
		return null
	return billboard.mat.albedo_texture


## Texels that are fully transparent but still carry colour: the import's alpha-border fix bled
## the body outward, which is what stops mip levels pulling the silhouette toward black.
func _transparent_rgb(img: Image) -> int:
	if img == null:
		return 0
	var n := 0
	for y in range(0, img.get_height(), 4):
		for x in range(0, img.get_width(), 4):
			var c := img.get_pixel(x, y)
			if c.a <= 0.0 and (c.r > 0.008 or c.g > 0.008 or c.b > 0.008):
				n += 1
	return n


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("  ok   %s" % what)
	else:
		failures += 1
		print("  FAIL %s" % what)


func _finish() -> void:
	print("\n%d checks, %d failures" % [checks, failures])
	print("P37 MIPS: %s" % ("ALL PASSED" if failures == 0 else "FAILURES"))
	quit(0 if failures == 0 else 1)

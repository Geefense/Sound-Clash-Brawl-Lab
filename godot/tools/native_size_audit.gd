extends SceneTree
## PART XX (2026-12-05), extended PART XXIV P1 (2026-12-06) — the standing-basis check: no
## drawing may be missing from the native-size table, and no drawing may be drawn at a pixel
## density of its own invention.
##
## `BaseFighter` sizes every 2D-match drawing from `Match2DArt.NATIVE` (that drawing's AUTHORED
## longest side), never from the imported texture, because the legacy reactions import with a
## 768 px cap and reading the texture size off those drew them at half size. A drawing that has no
## entry therefore silently falls back to the 1536 default and is drawn 3x too big — exactly the
## regression PART XIX chased. This tool walks every animation a 2D-match fighter can actually
## draw, from the three places that name a drawing (the roster's `frames`, `Match2DArt.art_table`
## and the K pitcher chain), and fails when one is missing or names the wrong authored size.
##
## PART XXIV P1 adds the second half of the same contract, which the super-scale pass showed was
## never checked: the pixels-per-metre a drawing is DRAWN at. Every drawing must sit on its pack's
## standing basis (`Match2DArt.LOCKED_PX_PER_M`) or be listed in `PX_PER_M_EXCEPTIONS` below with
## its measured value, so a drawing cannot quietly acquire a scale nobody signed off on. The
## exceptions are the sheets that were exported at their own pixel density (L!ckshot's reaction and
## ground sheets, Feedback's 512 px 2026-11-18 set and his 1024x1536 pitcher family); their values
## are measured, not copied from the table that computes them, so changing `SHEET_ZOOM` or
## `DRAWING_FIGURE` without re-measuring fails this audit.
##
## Run from outside the project directory:
##   godot --headless --path godot --script res://tools/native_size_audit.gd
## Prints NATIVESIZE OK … / NATIVESIZE FAIL … and exits non-zero on any missing or wrong entry.
## `anim_scale_table.gd` prints the same drawings with their measured body heights.

var _missing: Array[String] = []
var _wrong: Array[String] = []
var _px_wrong: Array[String] = []
var _checked := 0
var _anims := 0
var _skipped: Array[String] = []
var _required: Dictionary = {}

## Drawings whose authoring density is EXCEPTIONAL and measured, in that drawing's own authored
## pixels per metre. Everything not listed here must equal the fighter's standing basis.
## Measured 2026-12-06 from the drawings themselves (see `anim_scale_table.gd`):
##   * `feedback.hand_reach` — the 2026-11-18 upload set draws a 512 px body, so that sheet's
##     standing density is 512 / 1.542 = 332.04 px/m, not the legacy 488 px basis.
##   * Feedback's K pitcher family — 1024x1536 and 1264x848 uploads that carry their own
##     crown-to-sole figure (`DRAWING_FIGURE`): 1204 px = 1.542 m is 780.80 px/m; the 1264-wide
##     stride frame is 433 px = 1.542 m, 280.80 px/m; the foot-off-ground contact is 1202 px =
##     1.542 m, 779.51 px/m.
##   * L!ckshot's reaction and ground sheets are exported at their own density and zoomed back
##     onto his body: skank (365 px canvas, 357 px figure) 229.74 px/m; hit-stun / airborne
##     (411 and 401 px canvases) 259.34 px/m; the ground sheet (339 px canvas) 170.68 px/m.
const PX_PER_M_EXCEPTIONS := {
	&"feedback": {
		&"hand_reach": 332.04,
		&"box_active": 779.51,
		&"box_chain_0": 780.80, &"box_chain_1": 780.80, &"box_chain_2": 780.80,
		&"box_chain_3": 780.80, &"box_chain_4": 780.80, &"box_chain_5": 280.80,
	},
	&"lickshot": {
		&"skank": 229.74,
		&"hitstun": 259.34, &"launched": 259.34, &"tumble": 259.34,
		&"knockdown": 170.68, &"ko": 170.68,
	},
}

## PART XXV P1 (2026-12-06) — drawings whose density is re-established from their OWN measured
## body instead of the pack's standing basis, and the numbers that justify it. This is the
## strictest form of the exception: every value below is re-measured off the PNG on each run, so
## if the file is re-exported, cropped or replaced the audit fails instead of quietly drawing the
## drawing at a density nobody signed off on.
##   `body_px`   the drawing's alpha box height at the material's 0.22 scissor, in AUTHORED px
##   `metres`    the drawn height that body must have — the height the drawing's own pack draws
##               that figure at, taken from `figure_of` rather than typed in
##   `px_per_m`  body_px / metres, the density the billboard will use
##   `figure_of` the drawing whose measured figure is the target (the animation before it), so
##               the target cannot drift when that drawing changes
## L!ckshot's Sonic Clap impact is the case: the artist exported the clap on a canvas sized to
## the shockwave, so its 305 px body is 60 % of the windup's 510 px body and it drew at 0.928 m.
const AUTHORED_DENSITY := {
	&"lickshot": {
		&"sonic_clap_impact": {
			"body_px": 305.0,
			"px_per_m": 196.65,
			"metres": 1.551,
			"figure_of": &"sonic_clap_windup",
			"reason": "the two-hand clap was exported on a 512x307 canvas sized to its shockwave; its 305 px body is the whole figure, so that figure draws at the windup's measured 1.551 m (196.65 px/m) instead of the 328.84 px/m standing basis",
		},
	},
}

## A drawing's density is compared to its expected value within this many px/m.
const PX_TOLERANCE := 0.5
## A measured body may differ from the exception by this many authored px (an anti-aliased
## re-export moves the 0.22 alpha row by a pixel, which is not a scale change).
const BODY_PX_TOLERANCE := 1.0
## The drawn height the exception targets may differ from `figure_of`'s measured figure by this
## many metres (the same one-pixel tolerance, expressed at the target density).
const FIGURE_TOLERANCE := 0.006

## The scene whose `Sprite` node carries Feedback's own `SpriteFrames`. His roster entry is
## `uses_scene_frames: true` with an EMPTY `frames` table, so before PART XXIV the audit walked
## only his `art_table` (8 animations) and the K chain and never looked at the other 31
## animations he can actually draw — the whole 17-pose pack plus the 2026-11-18 set.
const FIGHTER_SCENE := "res://scenes/BaseFighter.tscn"


func _initialize() -> void:
	for key in FighterRoster.ORDER:
		if not Match2DArt.NATIVE.has(key):
			_skipped.append(String(key))
			continue
		var required := _required_drawings(key)
		_required[key] = required
		var table: Dictionary = Match2DArt.NATIVE[key]
		for anim in required:
			_anims += 1
			if not table.has(anim):
				_missing.append("%s.%s -> %s" % [key, anim, ", ".join(required[anim])])
				continue
			var want := float(table[anim])
			for path in required[anim]:
				var size := _png_size(String(path))
				if size == Vector2i.ZERO:
					_missing.append("%s.%s -> %s (file missing)" % [key, anim, path])
					continue
				_checked += 1
				var longest := float(maxi(size.x, size.y))
				if absf(longest - want) > 0.5:
					_wrong.append("%s.%s -> %s is %d px, table says %d"
					% [key, anim, path, int(longest), int(want)])
				_check_px_per_metre(key, anim, String(path))

	for name in _skipped:
		print("NATIVESIZE SKIP %s: no 2D-match art table (drawn through the legacy path)" % name)
	for line in _missing:
		print("NATIVESIZE MISSING %s" % line)
	for line in _wrong:
		print("NATIVESIZE WRONG %s" % line)
	for line in _px_wrong:
		print("NATIVESIZE PX/M %s" % line)
	if _missing.is_empty() and _wrong.is_empty() and _px_wrong.is_empty():
		print("NATIVESIZE OK: %d animation(s) / %d drawing(s) checked — every one has its authored size in Match2DArt.NATIVE and draws at its pack's standing basis or a measured exception."
			% [_anims, _checked])
		quit(0)
		return
	print("NATIVESIZE FAIL: %d missing, %d wrong size, %d wrong px/m (of %d animation(s) / %d drawing(s))."
		% [_missing.size(), _wrong.size(), _px_wrong.size(), _anims, _checked])
	quit(1)


## The pixel density a drawing is actually drawn at, in that drawing's OWN authored pixels per
## metre — the same answer the billboard uses.
func _px_per_metre(key: StringName, anim: StringName) -> float:
	return Match2DArt.drawing_px_per_metre(key, anim)


func _check_px_per_metre(key: StringName, anim: StringName, path: String) -> void:
	var measured := _px_per_metre(key, anim)
	if measured <= 0.0:
		_px_wrong.append("%s.%s -> no pixels-per-metre at all" % [key, anim])
		return
	var authored: Dictionary = AUTHORED_DENSITY.get(key, {}).get(anim, {})
	if not authored.is_empty():
		_check_authored_density(key, anim, path, authored)
	var basis := float(Match2DArt.LOCKED_PX_PER_M.get(key, 0.0))
	var exception: Variant = PX_PER_M_EXCEPTIONS.get(key, {}).get(anim, null)
	var expected := basis
	var label := "basis"
	if exception != null:
		expected = float(exception)
		label = "exception"
	if not authored.is_empty():
		expected = float(authored["px_per_m"])
		label = "measured exception"
	if absf(measured - expected) > PX_TOLERANCE:
		_px_wrong.append("%s.%s draws at %.2f px/m, expected %s %.2f"
			% [key, anim, measured, label, expected])


## Re-measure an `AUTHORED_DENSITY` exception off the drawing itself: its alpha box, the table
## entry that implements it, the arithmetic that must hold between them, and the target height
## taken from the frame before it. Any drift is a failure, not a warning.
func _check_authored_density(key: StringName, anim: StringName, path: String, authored: Dictionary) -> void:
	var body := _authored_body_px(key, anim, path)
	if body <= 0.0:
		_px_wrong.append("%s.%s -> the drawing could not be measured at all" % [key, anim])
		return
	var want_body := float(authored["body_px"])
	if absf(body - want_body) > BODY_PX_TOLERANCE:
		_px_wrong.append("%s.%s measures a %d px body, the exception says %d (re-measure the entry)"
			% [key, anim, int(body), int(want_body)])
	var metres := float(authored["metres"])
	var px_m := float(authored["px_per_m"])
	if absf(px_m - want_body / metres) > PX_TOLERANCE:
		_px_wrong.append("%s.%s exception arithmetic: %d px / %.3f m is %.2f px/m, not %.2f"
			% [key, anim, int(want_body), metres, want_body / metres, px_m])
	var figure: Array = Match2DArt.DRAWING_FIGURE.get(key, {}).get(anim, [])
	if figure.size() != 2 or absf(float(figure[0]) - want_body) > 0.01 \
			or absf(float(figure[1]) - metres) > 0.0005:
		_px_wrong.append("%s.%s DRAWING_FIGURE does not carry the measured [body_px, metres] = [%d, %.3f]"
			% [key, anim, int(want_body), metres])
	var ref: StringName = authored["figure_of"]
	var ref_metres := _drawn_figure_m(key, ref)
	if ref_metres <= 0.0:
		_px_wrong.append("%s.%s target frame %s could not be measured" % [key, anim, ref])
	elif absf(ref_metres - metres) > FIGURE_TOLERANCE:
		_px_wrong.append("%s.%s targets %.3f m from %s, but that frame now draws %.3f m"
			% [key, anim, metres, ref, ref_metres])
	print("NATIVESIZEDENSITY %s.%s: body %d px, %.2f px/m, %.3f m (target frame %s draws %.3f m) — %s"
		% [key, anim, int(body), px_m, metres, ref, ref_metres, authored["reason"]])


## A drawing's alpha box height in AUTHORED pixels at the material's 0.22 scissor. Measured on
## the decoded texture and scaled back up by the import-cap ratio, so a change to the import
## limit cannot move this number.
func _authored_body_px(key: StringName, anim: StringName, path: String) -> float:
	var tex := _texture(path)
	if tex == null:
		return 0.0
	var img := tex.get_image()
	if img == null:
		return 0.0
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var top := -1
	var bottom := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= SOLE_ALPHA:
				if top < 0:
					top = y
				bottom = y
				break
	if top < 0:
		return 0.0
	var size := _png_size(path)
	var stretch := float(maxi(size.x, size.y)) / float(maxi(w, h))
	return float(bottom - top + 1) * stretch


## The metres one animation's drawing actually draws its alpha box at, on the live size rule.
func _drawn_figure_m(key: StringName, anim: StringName) -> float:
	var paths: Array = _required.get(key, {}).get(anim, [])
	if paths.is_empty():
		return 0.0
	var path := String(paths[0])
	var tex := _texture(path)
	if tex == null:
		return 0.0
	var body := _authored_body_px(key, anim, path)
	return body * Match2DArt.metres_per_px(key, anim, tex)


func _texture(path: String) -> Texture2D:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex != null:
		return tex
	if ResourceLoader.exists(path):
		return ResourceLoader.load(path) as Texture2D
	return null


## anim -> array of drawing paths, from every table that can put a drawing on the billboard.
func _required_drawings(key: StringName) -> Dictionary:
	var required: Dictionary = {}
	var data: Dictionary = FighterRoster.profile(key)
	# A fighter either names its frames in the roster, or draws the scene's own SpriteFrames.
	var frames: Dictionary = data.get("frames", {})
	if frames.is_empty() and bool(data.get("uses_scene_frames", false)):
		frames = _scene_frames()
	for anim in frames:
		var paths: Array = []
		for p in frames[anim]:
			paths.append(String(p))
		required[anim] = paths
	# `apply_match_2d_art()` REMOVES every frame the scene/roster installed and adds the table's,
	# so an animation the table carries draws the table's drawing and nothing else. Feedback's
	# `crouch` (572 px crisp crop) and `jump` (502 px) are exactly that case: their 1536 px
	# scene frames are superseded, and the authored size belongs to the drawing actually drawn.
	var art: Dictionary = Match2DArt.art_table(key)
	for anim in art:
		var entry: Dictionary = art[anim]
		var paths: Array = []
		var single: Variant = entry.get("texture", null)
		if single is Texture2D and String(single.resource_path) != "":
			paths.append(String(single.resource_path))
		for t in entry.get("textures", []):
			if t is Texture2D and String(t.resource_path) != "":
				paths.append(String(t.resource_path))
		if not paths.is_empty():
			required[anim] = paths
	# K's pitcher chain is installed by the roster, not by a `frames` key. Only the fighter whose art
	# table carries the chain draws it — `_apply_box_chain_frame()` answers for that one only.
	if art.has(&"box_chain_0"):
		for i in FighterRoster.PITCHER_BOX_FILES.size():
			required[&"box_chain_%d" % i] = [FighterRoster.PITCHER_BOX_DIR + FighterRoster.PITCHER_BOX_FILES[i]]
	return required


## anim -> drawing paths from `BaseFighter.tscn`'s own `SpriteFrames`, for the fighter whose
## animations live in the scene rather than in the roster.
func _scene_frames() -> Dictionary:
	var out: Dictionary = {}
	var packed := ResourceLoader.load(FIGHTER_SCENE) as PackedScene
	if packed == null:
		return out
	var node := packed.instantiate()
	if node == null:
		return out
	var sprite := node.get_node_or_null("Sprite") as AnimatedSprite2D
	if sprite != null and sprite.sprite_frames != null:
		var frames := sprite.sprite_frames
		for anim in frames.get_animation_names():
			var paths: Array = []
			for i in frames.get_frame_count(anim):
				var tex := frames.get_frame_texture(anim, i)
				if tex != null and String(tex.resource_path) != "":
					var path := String(tex.resource_path)
					if not paths.has(path):
						paths.append(path)
			if not paths.is_empty():
				out[StringName(anim)] = paths
	node.free()
	return out


## The scissor the billboard material draws every drawing at — the alpha threshold a "body"
## pixel means here, the same one `anim_scale_table.gd` and the material use.
const SOLE_ALPHA := 0.22


## A PNG's authored pixel size straight from its IHDR, so an import cap cannot hide it.
func _png_size(res_path: String) -> Vector2i:
	var f := FileAccess.open(ProjectSettings.globalize_path(res_path), FileAccess.READ)
	if f == null:
		return Vector2i.ZERO
	var head := f.get_buffer(24)
	f.close()
	if head.size() < 24:
		return Vector2i.ZERO
	var w := (head[16] << 24) | (head[17] << 16) | (head[18] << 8) | head[19]
	var h := (head[20] << 24) | (head[21] << 16) | (head[22] << 8) | head[23]
	return Vector2i(w, h)

extends SceneTree
## PART XXV P2 (2026-12-06) — what the billboard's alpha scissor does to a rim, at the match
## camera, for scissor 0.22 (today's default), 0.35 and 0.50.
##
## The material draws every drawing with `TRANSPARENCY_ALPHA_SCISSOR`: the fragment is either
## fully drawn at its stored RGB or not drawn at all, decided by the SAMPLED alpha. That is
## reproducible without a GPU — sample the texture bilinearly at the on-screen size exactly as a
## linear filter would, threshold the sampled alpha, and you have the drawn pixels. Then enlarge
## 3x with nearest neighbour so the result is visible.
##
## Two drawings are shown side by side, each at the three thresholds:
##   * `skank/02.png` (L!ckshot, taunt) — one of the drawings the fringe metric found dirty;
##   * `guard_stance.png` — a clean one from the same pack.
## and, in the last column, the defringed copy (`skank/02_df.png`) at 0.22, which is what the
## match now draws.
##
## Alpha-to-coverage and alpha hash are NOT tested here because they do not exist in this build:
## the Web export is the GL Compatibility renderer (`rendering/renderer/rendering_method` in
## project.godot), and Godot 4 only implements `ALPHA_ANTIALIASED` (alpha to coverage) and
## `ALPHA_HASH` in the Forward+ and Mobile renderers; under Compatibility they fall back to the
## scissor path. The tool prints the project's own renderer so that claim is checked, not assumed.
##
## Run from OUTSIDE the project directory:
##   godot --headless --path godot --script res://tools/scissor_crops.gd
## Writes godot/qa/alpha_scissor.png.

const SCREEN_PX_PER_M := 206.3
const ENLARGE := 3
const GAP := 10
const PAD := 4
const THRESHOLDS := [0.22, 0.35, 0.50]

const ROWS := [
	{"label": "skank 02 (had fringe)", "path": "res://assets/sprites/lickshot/skank/02.png",
		"copy": "res://assets/sprites/lickshot/skank/02_df.png", "metres": 1.537},
	{"label": "guard stance (clean)", "path": "res://assets/sprites/lickshot/guard_stance.png",
		"copy": "", "metres": 1.557},
	# The biggest measured fringe in the cast: Feedback's L kick contact drawing had 1000 rim
	# pixels of 4882 edge pixels at full decoded size.
	{"label": "clarks kick (1000 px)",
		"path": "res://assets/sprites/feedback/selected-frames-2026-11-18/04_clarks-kick.png",
		"copy": "res://assets/sprites/feedback/selected-frames-2026-11-18/04_clarks-kick_df.png",
		"metres": 1.557},
]


func _initialize() -> void:
	print("SCISSOR renderer %s / %s" % [
		String(ProjectSettings.get_setting("rendering/renderer/rendering_method", "?")),
		String(ProjectSettings.get_setting("rendering/renderer/rendering_method.web", "?"))])
	for row in ROWS:
		var cells: Array = []
		for t in THRESHOLDS:
			cells.append(_cell(String(row["path"]), float(t), float(row["metres"])))
		if String(row["copy"]) != "":
			cells.append(_cell(String(row["copy"]), 0.22, float(row["metres"])))
		var width := 0
		var height := 0
		for cell in cells:
			width += int(cell["image"].get_width()) + GAP
			height = maxi(height, int(cell["image"].get_height()))
		var out := Image.create(width, height + GAP, false, Image.FORMAT_RGBA8)
		out.fill(Color(0.07, 0.07, 0.09, 1.0))
		var x := 0
		for cell in cells:
			var img: Image = cell["image"]
			out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, 0))
			# a 1 px mark under each cell's own alpha bottom, so a sole that moved would show
			var floor_y: int = clampi(int(cell["floor"]), 0, out.get_height() - 1)
			for lx in range(x, mini(x + img.get_width(), out.get_width())):
				out.set_pixel(lx, floor_y, Color(1.0, 0.82, 0.35, 1.0))
			x += img.get_width() + GAP
		var file := "res://qa/alpha_scissor_%s.png" % String(row["label"]).get_slice(" ", 0)
		var abs := ProjectSettings.globalize_path(file)
		if out.save_png(abs) != OK:
			print("SCISSOR FAIL cannot write %s" % abs)
			continue
		print("SCISSOR wrote %s (%dx%d)" % [abs, out.get_width(), out.get_height()])
	print("SCISSOR columns, left to right: 0.22, 0.35, 0.50 on the ORIGINAL, then 0.22 on the _df copy")
	quit(0)


## One drawing, sampled at the match camera's size (bilinear) and then thresholded exactly as the
## scissor material does, enlarged ENLARGE x with nearest neighbour.
func _cell(path: String, threshold: float, metres: float) -> Dictionary:
	var src := _drawing(path)
	if src == null:
		print("SCISSOR missing %s" % path)
		return {"image": Image.create(1, 1, false, Image.FORMAT_RGBA8), "floor": 0}
	var box := _alpha_box(src)
	var crop := src.get_region(Rect2i(
		maxi(box.position.x - PAD, 0), maxi(box.position.y - PAD, 0),
		mini(box.size.x + PAD * 2, src.get_width() - maxi(box.position.x - PAD, 0)),
		mini(box.size.y + PAD * 2, src.get_height() - maxi(box.position.y - PAD, 0))))
	var screen_h := metres * SCREEN_PX_PER_M
	var ratio := screen_h / float(box.size.y)
	var w := maxi(int(round(float(crop.get_width()) * ratio)), 1)
	var h := maxi(int(round(float(crop.get_height()) * ratio)), 1)
	var sampled := crop.duplicate() as Image
	sampled.resize(w, h, Image.INTERPOLATE_BILINEAR)
	# What the scissor material draws: sampled alpha >= threshold -> opaque at the stored RGB.
	var drawn := Image.create(w, h, false, Image.FORMAT_RGBA8)
	var cut := int(threshold * 255.0)
	var kept := 0
	for y in h:
		for x in w:
			var c := sampled.get_pixel(x, y)
			if c.a * 255.0 >= cut:
				drawn.set_pixel(x, y, Color(c.r, c.g, c.b, 1.0))
				kept += 1
			else:
				drawn.set_pixel(x, y, Color(0, 0, 0, 0))
	var big := drawn.duplicate() as Image
	big.resize(w * ENLARGE, h * ENLARGE, Image.INTERPOLATE_NEAREST)
	print("SCISSOR %-44s %.2f -> %d drawn px of %d (%.1f %%)  drawn %.3f m -> %.1f px tall"
		% [path.get_file(), threshold, kept, w * h, 100.0 * float(kept) / float(w * h),
			metres, screen_h])
	return {"image": big, "floor": int(round(float(box.size.y + PAD) * ratio)) * ENLARGE}


func _drawing(path: String) -> Image:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex == null and ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	if tex == null:
		return null
	var img := tex.get_image()
	if img == null:
		return null
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	return img


func _alpha_box(img: Image) -> Rect2i:
	var w := img.get_width()
	var h := img.get_height()
	var x0 := -1
	var x1 := -1
	var y0 := -1
	var y1 := -1
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a < 0.22:
				continue
			if x0 < 0 or x < x0:
				x0 = x
			if x1 < x:
				x1 = x
			if y0 < 0:
				y0 = y
			y1 = y
	if y0 < 0:
		return Rect2i()
	return Rect2i(x0, y0, x1 - x0 + 1, y1 - y0 + 1)

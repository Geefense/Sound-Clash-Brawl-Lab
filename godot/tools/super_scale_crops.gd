extends SceneTree
## PART XXV P1 (2026-12-06) — the Sonic Clap's windup and impact at the MATCH CAMERA, side by
## side, 3x nearest enlargement, so the owner can judge the re-densified frame's softness.
##
## This is a COMPOSITE, not a rendered frame: the cloud runner has no GPU, so it draws each
## drawing at the pixel size the match camera gives it (the same metres, the same screen
## pixels per metre), with the GPU's own filter (bilinear, no mipmaps — what
## `TEXTURE_FILTER_LINEAR` with mipmaps off does), then enlarges the result 3x with nearest
## neighbour so the sampled pixels are visible as blocks. Nothing is resampled for looks;
## the intermediate size is the honest on-screen size.
##
## Run from OUTSIDE the project directory:
##   godot --headless --path godot --script res://tools/super_scale_crops.gd
## Writes godot/qa/super_scale_crop.png and prints the numbers behind it.

## Screen pixels per metre at the match camera's neutral fighter depth (1280x720, fov 30,
## dolly 6.450 m, fighter plane 0.55 m nearer): 720 / (2 * 5.90 * tan(15 deg)) = 206.3, which is
## the measured 321.2 px neutral figure over 1.557 m. The camera is not touched by this file.
const SCREEN_PX_PER_M := 206.3
const ENLARGE := 3
const GAP := 24
const FLOOR_MARGIN := 16
const MARGIN := 4

const PANELS := [
	{"name": "windup", "path": "res://assets/sprites/lickshot/sonic_clap_windup.png",
		"metres": 1.5509},
	{"name": "impact", "path": "res://assets/sprites/lickshot/sonic_clap_impact.png",
		"metres": 1.5509},
]


func _initialize() -> void:
	var panels: Array = []
	var total_w := 0
	var max_h := 0
	for spec in PANELS:
		var img := _drawing(String(spec["path"]))
		if img == null:
			print("CROP missing %s" % spec["path"])
			quit(1)
			return
		var box := _alpha_box(img)
		var crop := img.get_region(Rect2i(
			maxi(box.position.x - MARGIN, 0),
			maxi(box.position.y - MARGIN, 0),
			mini(box.size.x + MARGIN * 2, img.get_width() - maxi(box.position.x - MARGIN, 0)),
			mini(box.size.y + MARGIN * 2, img.get_height() - maxi(box.position.y - MARGIN, 0))))
		var metres := float(spec["metres"])
		var screen_h := metres * SCREEN_PX_PER_M
		var ratio := screen_h / float(box.size.y)
		var w := maxi(int(round(float(crop.get_width()) * ratio)), 1)
		var h := maxi(int(round(float(crop.get_height()) * ratio)), 1)
		var on_screen := crop.duplicate() as Image
		on_screen.resize(w, h, Image.INTERPOLATE_BILINEAR)
		var big := on_screen.duplicate() as Image
		big.resize(w * ENLARGE, h * ENLARGE, Image.INTERPOLATE_NEAREST)
		# The drawing's own alpha bottom was MARGIN rows into the crop; keep the panel's floor
		# line under that row so both drawings share one sand line.
		var floor_px := int(round((float(box.size.y + MARGIN) * ratio))) * ENLARGE
		panels.append({"image": big, "floor": floor_px, "view": h * ENLARGE,
			"name": spec["name"], "ratio": ratio,
			"source_px_per_screen_px": 1.0 / ratio, "metres": metres})
		total_w += big.get_width()
		max_h = maxi(max_h, h)
	total_w += GAP * (panels.size() - 1)

	var out := Image.create(total_w, max_h * ENLARGE + FLOOR_MARGIN, false, Image.FORMAT_RGBA8)
	out.fill(Color(0.07, 0.07, 0.09, 1.0))
	var x := 0
	for panel in panels:
		var img: Image = panel["image"]
		var floor: int = panel["floor"]
		var top := max_h * ENLARGE - int(panel["view"])
		out.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, top))
		# one bright row under the drawing's alpha bottom: the Y = 0 the billboard seats on.
		var line := clampi(top + floor, 0, out.get_height() - 1)
		for lx in range(x, x + img.get_width()):
			out.set_pixel(lx, line, Color(1.0, 0.82, 0.35, 1.0))
		print("CROP %-7s %dx%d drawn at %.3f m -> %.1f px tall on screen (%.4f screen px per source px)"
			% [panel["name"], img.get_width() / ENLARGE, img.get_height() / ENLARGE,
				panel["metres"], panel["metres"] * SCREEN_PX_PER_M, panel["ratio"]])
		x += img.get_width() + GAP
	var abs := ProjectSettings.globalize_path("res://qa/super_scale_crop.png")
	var err := out.save_png(abs)
	if err != OK:
		print("CROP FAIL cannot write %s (%d)" % [abs, err])
		quit(1)
		return
	print("CROP wrote %s  (%dx%d, %dx nearest; LEFT windup, RIGHT impact; gold row = Y 0)"
		% [abs, out.get_width(), out.get_height(), ENLARGE])
	quit(0)


## The drawing as RGBA8, keyed the way the billboard sees it.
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


## Alpha box at the material's own 0.22 scissor.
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

extends SceneTree
## PART XXI P3 (2026-12-05) — the white cutout outline on Feedback's idle / I / J and L!ckshot's
## idle, and the repeatable fix for it.
##
## Run from OUTSIDE the project directory (the Godot editor mounts its CWD as `res://`, so a
## tool run from inside `godot/` cannot see the real PNGs; the same rule `pack_smoke.gd` uses):
##
##   godot --headless --path godot --script res://tools/edge_defringe.gd -- --check
##   godot --headless --path godot --script res://tools/edge_defringe.gd -- --apply
##
## WHAT WAS WRONG. The billboard draws each drawing with `TRANSPARENCY_ALPHA_SCISSOR` at 0.22,
## so every pixel at alpha >= 0.22 is drawn OPAQUE at its stored RGB. On these four drawings the
## silhouette's anti-aliased rim carries WHITE RGB — the paper the poses were painted on, left
## in the colour channels by the keying/cropping pass (and, on L!ckshot's idle, by the 512 px
## seat that resampled the fresh cutout). A rim pixel at alpha 0.5 is therefore rasterised as
## opaque white: the white outline the owner sees around the idle, I (upper box) and J
## (open slap), and around L!ckshot's idle.
##
## WHAT THIS DOES, AND WHAT IT DOES NOT. Only the COLOUR of pixels that are not fully opaque is
## rewritten: each such pixel takes the colour of the nearest fully-opaque pixel (a colour
## "bleed" across the rim, the standard decontamination), so a rim pixel becomes the colour of
## the body it borders instead of paper white. Fully opaque pixels are never written, so interior
## white — Feedback's cream sleeve stripes and Wallabee soles, L!ckshot's shoes — is untouched,
## and no luminance threshold is used anywhere. ALPHA IS NEVER MODIFIED, so every drawing's
## dimensions, alpha bounds, crown row, sole row and pivot are byte-for-byte the same as before;
## `native_size_audit` measures the same pixels and the match's metres do not move.
##
## The original uploads stay untouched: these four files are the derived, in-game copies.

## The drawings the owner named: Feedback's idle, I (`sky_fist`), J (`open_slap`) and L!ckshot's
## idle. Paths are the files the 2D match actually preloads (`Match2DArt`, `FighterRoster`).
const TARGETS := [
	"res://assets/sprites/legacy_feedback/night_grade/idle_01.png",
	"res://assets/sprites/feedback/selected-frames-2026-11-18/05_sky-fist.png",
	"res://assets/sprites/feedback/selected-frames-2026-11-18/03_open-palm-slap.png",
	"res://assets/sprites/lickshot/idle_celebration_stance.png",
]
## How far across the rim a colour is allowed to travel, in pixels. Three covers an anti-aliased
## cutout AND the one-texel band a linear-filtered scissor samples, and never reaches an interior
## hole in a drawing this size.
const BLEED_RADIUS := 3
## "Opaque" for the bleed is the scissor's own idea of body, not 1.0: these drawings store their
## solid pixels at 253/255 (0.992), so an exact 1.0 test would count the whole figure as rim —
## which is exactly the false reading this constant fixes.
const OPAQUE := 0.95
## The audit's own definition of "white-ish": all three channels high and no hue to speak of. A
## resampled fringe is a blend of body and paper, so 0.70 is the floor that still catches it.
const WHITE_MIN := 0.70
const WHITE_SPREAD := 0.12
## Below this alpha a pixel is not drawn at all; its RGB still bleeds into the silhouette under
## the material's linear filter, so a white one shows as an outline.
const EMPTY := 0.02


func _initialize() -> void:
	var apply := "--apply" in OS.get_cmdline_user_args()
	print("\n=== EDGE DEFRINGE (%s) ===" % ("apply" if apply else "check only"))
	var bad := 0
	for path in TARGETS:
		var abs := ProjectSettings.globalize_path(path)
		var img := Image.new()
		var err := img.load(abs)
		if err != OK:
			print("FAIL  cannot read %s (%d)" % [path, err])
			bad += 1
			continue
		img.convert(Image.FORMAT_RGBA8)
		var before := _audit(img)
		print("\n%s  %dx%d" % [path.get_file(), img.get_width(), img.get_height()])
		print("   body pixels       %5d  (%s of the canvas)" % [before["body"], _pct(before["body"], img.get_width() * img.get_height())])
		print("   semi-transparent  %5d  (%s of the body)" % [before["edge"], _pct(before["edge"], before["body"])])
		print("     white-ish       %5d  (%s of them)" % [before["edge_white"], _pct(before["edge_white"], before["edge"])])
		print("   empty-with-white next to the body %5d" % before["void_white"])
		print("   mean rim RGB      (%d, %d, %d) of 255" % [int(before["mean"].x * 255.0),
			int(before["mean"].y * 255.0), int(before["mean"].z * 255.0)])
		if not apply:
			continue
		var wrote := _defringe(img)
		var after := _audit(img)
		print("   -> rewrote the RGB of %d non-opaque pixel(s)" % wrote)
		print("   after: white-ish rim %d, empty-with-white %d, mean rim RGB (%d, %d, %d)" % [
			after["edge_white"], after["void_white"], int(after["mean"].x * 255.0),
			int(after["mean"].y * 255.0), int(after["mean"].z * 255.0)])
		if after["alpha_hash"] != before["alpha_hash"]:
			print("FAIL  %s: the alpha channel changed" % path.get_file())
			bad += 1
			continue
		if after["body"] != before["body"] or after["edge"] != before["edge"]:
			print("FAIL  %s: the silhouette's pixel counts changed" % path.get_file())
			bad += 1
			continue
		var save_err := img.save_png(abs)
		if save_err != OK:
			print("FAIL  %s: cannot write (%d)" % [path.get_file(), save_err])
			bad += 1
			continue
		print("   saved")
	print("\nEDGE DEFRINGE %s" % ("FAILED" if bad > 0 else "OK"))
	quit(1 if bad > 0 else 0)


func _pct(part: int, whole: int) -> String:
	if whole <= 0:
		return "0 %"
	return "%.1f %%" % (100.0 * float(part) / float(whole))


## Counts, for the whole image: the rim (0 < a < 1), how much of it is white-ish, its mean RGB,
## and a hash of the alpha channel so the caller can prove `_defringe()` did not touch alpha.
func _audit(img: Image) -> Dictionary:
	var w := img.get_width()
	var h := img.get_height()
	var data := img.get_data()
	var solid := PackedByteArray()
	solid.resize(w * h)
	var body := 0
	var edge := 0
	var edge_white := 0
	var void_white := 0
	var sum := Vector3.ZERO
	var alpha_hash := 0
	for i in w * h:
		var a: int = data[i * 4 + 3]
		alpha_hash = (alpha_hash * 31 + a) % 2147483647
		solid[i] = 1 if a >= int(OPAQUE * 255.0) else 0
		if a <= int(EMPTY * 255.0):
			continue
		body += 1
		if a >= int(OPAQUE * 255.0):
			continue
		edge += 1
		var c := Color8(data[i * 4], data[i * 4 + 1], data[i * 4 + 2])
		sum += Vector3(c.r, c.g, c.b)
		if _is_white(c):
			edge_white += 1
	# The undrawn band the linear filter samples across the silhouette.
	for y in h:
		for x in w:
			var i := y * w + x
			if data[i * 4 + 3] > int(EMPTY * 255.0):
				continue
			if data[i * 4] < int(WHITE_MIN * 255.0) or data[i * 4 + 1] < int(WHITE_MIN * 255.0) \
					or data[i * 4 + 2] < int(WHITE_MIN * 255.0):
				continue
			if _has_solid_neighbour(solid, w, h, x, y):
				void_white += 1
	return {
		"body": body, "edge": edge, "edge_white": edge_white, "void_white": void_white,
		"mean": (sum / float(maxi(edge, 1))),
		"alpha_hash": alpha_hash,
	}


## True when a solid body pixel sits within `BLEED_RADIUS` of (x, y).
func _has_solid_neighbour(solid: PackedByteArray, w: int, h: int, x: int, y: int) -> bool:
	for dy in range(-BLEED_RADIUS, BLEED_RADIUS + 1):
		var py: int = y + dy
		if py < 0 or py >= h:
			continue
		for dx in range(-BLEED_RADIUS, BLEED_RADIUS + 1):
			var px: int = x + dx
			if px < 0 or px >= w:
				continue
			if solid[py * w + px] == 1:
				return true
	return false


func _is_white(c: Color) -> bool:
	var lo: float = minf(c.r, minf(c.g, c.b))
	var hi: float = maxf(c.r, maxf(c.g, c.b))
	return lo >= WHITE_MIN and (hi - lo) <= WHITE_SPREAD


## Colour bleed: multi-source breadth-first from every fully-opaque pixel, at most
## `BLEED_RADIUS` steps, writing only the RGB of pixels that are not fully opaque.
func _defringe(img: Image) -> int:
	var w := img.get_width()
	var h := img.get_height()
	var source := {}
	var frontier: Array[Vector2i] = []
	for y in h:
		for x in w:
			if img.get_pixel(x, y).a >= OPAQUE:
				source[Vector2i(x, y)] = img.get_pixel(x, y)
				frontier.append(Vector2i(x, y))
	var written := 0
	for step in BLEED_RADIUS:
		var next: Array[Vector2i] = []
		for point in frontier:
			var colour: Color = source[point]
			# 8-connected, so the belt reached is exactly the Chebyshev `BLEED_RADIUS` the audit
			# measures (a 4-connected walk would leave the diagonal notches uncleaned).
			for delta in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
					Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]:
				var n: Vector2i = point + delta
				if n.x < 0 or n.y < 0 or n.x >= w or n.y >= h:
					continue
				if source.has(n):
					continue
				source[n] = colour
				next.append(n)
				var px := img.get_pixel(n.x, n.y)
				if px.a < OPAQUE:
					img.set_pixel(n.x, n.y, Color(colour.r, colour.g, colour.b, px.a))
					written += 1
				elif px.a <= EMPTY:
					# Not drawn, but its RGB is what the linear filter mixes into the silhouette.
					img.set_pixel(n.x, n.y, Color(colour.r, colour.g, colour.b, px.a))
					written += 1
		frontier = next
	return written

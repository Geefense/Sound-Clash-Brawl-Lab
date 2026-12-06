extends SceneTree
## PART XXV P4 (2026-12-06) — the Stage 4 measurement pass. REPORTS ONLY: this tool changes no
## import flag, no material, no texture and no canvas setting. It writes `qa/stage4_report.json`
## and prints the same numbers.
##
## Sections, matching the brief:
##   4.1 canvas / HiDPI   — the project's own viewport, stretch mode and aspect, and the source
##                          pixels the match actually draws per screen pixel (the dolly basis).
##   4.2 filtering        — per-drawing source-to-screen ratio at the match camera, decode size,
##                          RGBA8 VRAM with and without a mip chain.
##   4.3 compression      — every sprite texture group's import compress mode, and whether any is
##                          VRAM-compressed.
##   4.4 colour           — mean saturation and mean luminance over OPAQUE pixels only, per
##                          drawing and per pack, plus every frame more than 15 % off its pack's
##                          idle. Colour space stated: the numbers are computed on the 8-bit
##                          sRGB-encoded PNG values the shader receives (the billboard material is
##                          unshaded and its albedo is read as sRGB), so they describe what the
##                          artist painted, not linear light.
##   4.5 audio            — every stream a match can play, with format and size.
##
## Run from OUTSIDE the project directory:
##   godot --headless --path godot --script res://tools/stage4_report.gd

const OUT_JSON := "res://qa/stage4_report.json"
## Screen pixels per metre at the match camera, measured in Stage 0: the neutral standing figure
## is 321.2 px of 720 for 1.5479 m. Every ratio below divides a drawing's authored px/m by it.
const SCREEN_PX_PER_M := 207.5
const CAMERA_DOLLY_M := 6.450
const V50_PACKS := [&"feedback", &"lickshot"]

var _rows: Array = []
var _scene_frames: Dictionary = {}


func _initialize() -> void:
	_project()
	_drawings()
	_audio()
	_write()
	quit(0)


func _project() -> void:
	print("\n=== 4.1 CANVAS / HIDPI ===")
	print("viewport %dx%d  stretch %s  aspect %s  mode %s" % [
		int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)),
		int(ProjectSettings.get_setting("display/window/size/viewport_height", 0)),
		String(ProjectSettings.get_setting("display/window/stretch/mode", "disabled")),
		String(ProjectSettings.get_setting("display/window/stretch/aspect", "keep")),
		String(ProjectSettings.get_setting("display/window/stretch/scale_mode", "fractional"))])
	print("canvas width/height override: %dx%d" % [
		int(ProjectSettings.get_setting("display/window/size/window_width_override", 0)),
		int(ProjectSettings.get_setting("display/window/size/window_height_override", 0))])
	print("screen basis: 1 m = %.1f px at dolly %.3f m (321.2 px neutral figure / 1.5479 m)" % [
		SCREEN_PX_PER_M, CAMERA_DOLLY_M])


## Every drawing either fighter installs, with its import flags, decoded size, source-to-screen
## ratio, VRAM and colour statistics.
func _drawings() -> void:
	print("\n=== 4.2 / 4.3 / 4.4 DRAWINGS ===")
	print("%-46s %-10s %-6s %-5s %-7s %-6s %s" % ["drawing", "decoded", "ratio", "mips", "compress",
		"sat", "lum"])
	for key in V50_PACKS:
		for anim in _anims(key):
			for path in _paths(key, anim):
				_rows.append(_row(key, anim, path))
	var packs := {}
	for row in _rows:
		if not packs.has(row["pack"]):
			packs[row["pack"]] = {"n": 0, "sat": 0.0, "lum": 0.0}
		packs[row["pack"]]["n"] += 1
		packs[row["pack"]]["sat"] += float(row["sat"])
		packs[row["pack"]]["lum"] += float(row["lum"])
	print("\n--- PACK MEANS (opaque pixels, sRGB-encoded 8-bit) ---")
	for key in packs:
		var p: Dictionary = packs[key]
		var n := maxf(float(p["n"]), 1.0)
		p["sat_mean"] = float(p["sat"]) / n
		p["lum_mean"] = float(p["lum"]) / n
		print("%-10s %3d drawing(s)  saturation %.3f  luminance %.3f" % [key, p["n"],
			p["sat_mean"], p["lum_mean"]])
	print("\n--- OUTLIERS: more than 15 % off the pack's own idle ---")
	var idle := {}
	for row in _rows:
		if String(row["anim"]) == "idle":
			idle[row["pack"]] = row
	for row in _rows:
		var base: Dictionary = idle.get(row["pack"], {})
		if base.is_empty():
			continue
		var ds := absf(float(row["sat"]) - float(base["sat"])) / maxf(float(base["sat"]), 0.001)
		var dl := absf(float(row["lum"]) - float(base["lum"])) / maxf(float(base["lum"]), 0.001)
		if ds <= 0.15 and dl <= 0.15:
			continue
		print("%-10s %-18s sat %.3f (%+.0f %%)  lum %.3f (%+.0f %%)  %s" % [row["pack"],
			String(row["anim"]), float(row["sat"]), ds * 100.0, float(row["lum"]), dl * 100.0,
			String(row["drawing"]).get_file()])
	print("\n--- 4.2 RATIOS at the match camera (1.0 = one source pixel per screen pixel) ---")
	for row in _rows:
		if String(row["anim"]) in ["idle", "sonic_clap_impact"]:
			print("%-10s %-18s authored %.2f px/m  screen %.2f px/m  ratio %.3f (%s)  VRAM %.2f MB%s" % [
				row["pack"], String(row["anim"]), float(row["px_per_m"]), SCREEN_PX_PER_M,
				float(row["ratio"]), "MINIFIED" if float(row["ratio"]) < 1.0 else "MAGNIFIED",
				float(row["vram_mb"]), "  +%.2f MB mips" % float(row["vram_mips_mb"])])


func _row(key: StringName, anim: StringName, path: String) -> Dictionary:
	var tex: Texture2D = Match2DArt.texture_for(path)
	if tex == null and ResourceLoader.exists(path):
		tex = ResourceLoader.load(path) as Texture2D
	var flags := _import_flags(path)
	var w := 0
	var h := 0
	var sat := 0.0
	var lum := 0.0
	if tex != null:
		w = tex.get_width()
		h = tex.get_height()
		var stats := _colour(tex)
		sat = stats[0]
		lum = stats[1]
	var px_per_m := Match2DArt.drawing_px_per_metre(key, anim)
	var vram := float(w * h * 4) / 1048576.0
	return {"pack": String(key), "anim": String(anim), "drawing": path, "decoded": "%dx%d" % [w, h],
		"compress": flags.get("compress/mode", "?"), "mips": flags.get("mipmaps/generate", "?"),
		"detect_3d": flags.get("detect_3d/compress_to", "?"),
		"fix_alpha_border": flags.get("process/fix_alpha_border", "?"),
		"srgb": flags.get("process/srgb_handling", "n/a"),
		"px_per_m": px_per_m, "ratio": SCREEN_PX_PER_M / maxf(px_per_m, 0.001),
		"vram_mb": vram, "vram_mips_mb": vram * 0.3333, "sat": sat, "lum": lum}


## Import flags come from the `.import` sidecar, which is what the exporter reads.
func _import_flags(path: String) -> Dictionary:
	var out := {}
	var file := ProjectSettings.globalize_path(path) + ".import"
	if not FileAccess.file_exists(file):
		return out
	var text := FileAccess.get_file_as_string(file)
	for line in text.split("\n"):
		var cut := line.find("=")
		if cut <= 0:
			continue
		var name := line.substr(0, cut).strip_edges()
		if not (name.begins_with("compress/") or name.begins_with("mipmaps/")
				or name.begins_with("detect_3d/") or name.begins_with("process/")):
			continue
		out[name] = line.substr(cut + 1).strip_edges().trim_prefix("\"").trim_suffix("\"")
	return out


## Mean saturation (HSV S) and mean luminance (Rec.709 on the sRGB values) over pixels at
## alpha >= 0.98 only, so the anti-aliased rim cannot drag either number down.
func _colour(tex: Texture2D) -> Array:
	var img := tex.get_image()
	if img == null:
		return [0.0, 0.0]
	img = img.duplicate() as Image
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	var step := maxi(1, int(sqrt(float(w * h) / 40000.0)))
	var sat := 0.0
	var lum := 0.0
	var n := 0
	for y in range(0, h, step):
		for x in range(0, w, step):
			var c := img.get_pixel(x, y)
			if c.a < 0.98:
				continue
			var maxc := maxf(c.r, maxf(c.g, c.b))
			var minc := minf(c.r, minf(c.g, c.b))
			sat += 0.0 if maxc <= 0.0001 else (maxc - minc) / maxc
			lum += 0.2126 * c.r + 0.7152 * c.g + 0.0722 * c.b
			n += 1
	if n == 0:
		return [0.0, 0.0]
	return [sat / float(n), lum / float(n)]


func _anims(key: StringName) -> Array:
	var names: Array = []
	for name in Match2DArt.art_table(key):
		names.append(name)
	for name in _frames_of(key):
		if not (name in names):
			names.append(name)
	return names


## The roster's own frame lists, or — for a fighter whose drawings live in the scene — the
## `BaseFighter.tscn` sprite frames. Without this fallback Feedback's whole K and L chain was
## missing from the report, which is exactly the pack the brief asks about.
func _frames_of(key: StringName) -> Dictionary:
	var frames: Dictionary = FighterRoster.profile(key).get("frames", {})
	if not frames.is_empty():
		return frames
	if _scene_frames.is_empty():
		var packed := ResourceLoader.load("res://scenes/BaseFighter.tscn") as PackedScene
		if packed != null:
			var node := packed.instantiate()
			var sprite := node.get_node_or_null("Sprite") as AnimatedSprite2D
			if sprite != null and sprite.sprite_frames != null:
				for anim in sprite.sprite_frames.get_animation_names():
					var list: Array = []
					for i in sprite.sprite_frames.get_frame_count(anim):
						var tex := sprite.sprite_frames.get_frame_texture(anim, i)
						if tex != null:
							list.append(String(tex.resource_path))
					_scene_frames[StringName(anim)] = list
			node.free()
	return _scene_frames


func _paths(key: StringName, anim: StringName) -> Array:
	var out: Array = []
	var art: Dictionary = Match2DArt.art_table(key)
	if art.has(anim):
		var entry: Dictionary = art[anim]
		var single: Variant = entry.get("texture", null)
		if single is Texture2D:
			out.append(String(single.resource_path))
		for tex in entry.get("textures", []):
			if tex is Texture2D and not (String(tex.resource_path) in out):
				out.append(String(tex.resource_path))
	for path in _frames_of(key).get(anim, []):
		if not (String(path) in out):
			out.append(String(path))
	return out


func _audio() -> void:
	print("\n=== 4.5 AUDIO STREAMS ===")
	var total := 0
	for dir in ["res://assets/audio"]:
		var found := _walk(dir)
		for path in found:
			var f := FileAccess.open(path, FileAccess.READ)
			var size := 0
			if f != null:
				size = f.get_length()
				f.close()
			total += size
			print("%-52s %-5s %8.1f KB" % [path.get_file(), path.get_extension().to_upper(),
				float(size) / 1024.0])
	print("total %.2f MB; the match's own beat plays on one `Music` stream, and\n" % (float(total) /
		1048576.0) + "`SoundClashAudio.PREWARM_KEYS` resolves the nine FX cues at boot.")


func _walk(dir: String) -> Array:
	var out: Array = []
	var d := DirAccess.open(dir)
	if d == null:
		return out
	for file in d.get_files():
		if file.get_extension().to_lower() in ["mp3", "wav", "ogg"]:
			out.append(dir.path_join(file))
	for sub in d.get_directories():
		out.append_array(_walk(dir.path_join(sub)))
	return out


func _write() -> void:
	var payload := {
		"viewport": [int(ProjectSettings.get_setting("display/window/size/viewport_width", 0)),
			int(ProjectSettings.get_setting("display/window/size/viewport_height", 0))],
		"stretch": String(ProjectSettings.get_setting("display/window/stretch/mode", "disabled")),
		"aspect": String(ProjectSettings.get_setting("display/window/stretch/aspect", "keep")),
		"screen_px_per_m": SCREEN_PX_PER_M,
		"dolly_m": CAMERA_DOLLY_M,
		"rows": _rows,
	}
	var abs := ProjectSettings.globalize_path(OUT_JSON)
	var f := FileAccess.open(abs, FileAccess.WRITE)
	if f == null:
		print("STAGE4 FAIL cannot write %s" % abs)
		return
	f.store_string(JSON.stringify(payload, "  "))
	f.close()
	print("\nSTAGE4 wrote %s (%d drawing row(s))" % [abs, _rows.size()])

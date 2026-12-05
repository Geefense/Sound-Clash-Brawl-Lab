extends SceneTree
## PART XX P0 (2026-12-05) — the DEPLOY GATE: smoke-test the exported `index.pck` itself.
##
## Why this exists: on 2026-12-05 the deployed preview drew L!ckshot at ~5 m. The cause was not
## the scale code at all — the `Web Preview` preset's `exclude_filter` dropped
## `assets/sprites/lickshot/hitstun_recoil.png`, `Match2DArt.gd`'s `preload` of it failed, the
## whole dependent chain (`FighterRoster` → `BaseFighter` → `SoundClashAudio` → `Match2DArt`)
## failed to compile, `apply_match_2d_art()` never ran, and the billboard fell back to its
## 0.01 m/px default. Every source-tree check passed; only the SHIPPED BYTES were broken.
##
## So this tool checks the shipped bytes. It runs OUTSIDE the pack (tools/ is excluded from
## every export), points Godot at the built `index.pck` with `--main-pack`, and then:
##   1. walks the pack's own file table (DirAccess("res://") inside the mounted pack);
##   2. `load()`s every script and every scene/resource the pack ships — a `preload` of a file
##      the export dropped makes the dependent script return null here, exactly as it did in
##      the browser ("Parse Error: Preload file ... does not exist" / "Failed to compile
##      depended scripts");
##   3. optionally scans the SOURCE tree for every `preload("res://…")` / `load("res://…")`
##      string literal and asks the pack whether it resolves — this is what names the exact
##      missing path and catches runtime `load()` calls that a compile cannot see.
##
## Usage (the file lives outside the pack, so the path is a plain filesystem path):
##   godot --headless --main-pack build/index.pck \
##       --script godot/tools/pack_smoke.gd -- \
##       --src=godot --label="Web Preview" --json=/tmp/pack_smoke.json
##
## Exit status: 0 = pack is complete, 1 = at least one compile/load/missing-path failure.
## Every failure is printed as `PACKSMOKE FAIL: <reason>`; the workflow step fails before
## publishing. Nothing here writes project state — it only reads the pck.

var _src := ""
var _json_path := ""
var _label := "pack"
var _failures: Array[String] = []
var _checked := 0
var _scripts := 0
var _scenes := 0
var _literals := 0


func _initialize() -> void:
	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--src="):
			_src = arg.trim_prefix("--src=")
		elif arg.begins_with("--json="):
			_json_path = arg.trim_prefix("--json=")
		elif arg.begins_with("--label="):
			_label = arg.trim_prefix("--label=")
	call_deferred("_run")


func _fail(reason: String) -> void:
	_failures.append(reason)
	print("PACKSMOKE FAIL: ", reason)


func _run() -> void:
	# Godot also mounts the CURRENT DIRECTORY as res://, so running this from inside the
	# project folder would resolve a file the export dropped straight off the disk and report a
	# broken pack as healthy — measured on 2026-12-05: the deliberately-broken pack passed from
	# inside `godot/` and failed from outside it. `tools/` is excluded from every preset, so its
	# presence at res:// proves the source tree leaked into the mount.
	if DirAccess.open("res://tools") != null or FileAccess.file_exists("res://tools/pack_smoke.gd"):
		_fail("the source project is mounted at res:// as well as the pack — run this from OUTSIDE "
			+ "the project directory (cd to the build folder or /tmp first)")
		_finish([])
		return
	var entries := _walk_pack()
	if entries.is_empty():
		_fail("the pack exposes no files at res:// — is --main-pack pointed at an exported .pck?")
		_finish(entries)
		return

	# A remap (.png.import / .gd.remap / .tscn.remap …) names a resource the game loads by its
	# AUTHORED path, so that authored path is what has to resolve.
	var candidates := {}
	for path in entries:
		var text := String(path)
		if text.ends_with(".remap") or text.ends_with(".import"):
			candidates[text.trim_suffix(".remap").trim_suffix(".import")] = true
	candidates.erase("res://project.binary")
	candidates.erase("res://global_script_class_cache.cfg")
	var ordered: Array = candidates.keys()
	ordered.sort()
	for path in ordered:
		_checked += 1
		var text := String(path)
		if not ResourceLoader.exists(text):
			_fail("missing from the pack: %s" % text)
			continue
		var res = load(text)
		if res == null:
			if text.ends_with(".gd"):
				_scripts += 1
				_fail("script did not compile: %s (a preload the export dropped reports its own path on the line above)" % text)
			elif text.ends_with(".tscn"):
				_fail("scene did not load: %s" % text)
			else:
				_fail("resource did not load: %s" % text)
			continue
		if text.ends_with(".gd"):
			_scripts += 1
		elif text.ends_with(".tscn"):
			_scenes += 1
			var packed := res as PackedScene
			if packed == null or not packed.can_instantiate():
				_fail("scene cannot be instantiated: %s" % text)

	# The boot scene itself: every export must be able to open its own main scene.
	var main_scene := String(ProjectSettings.get_setting("application/run/main_scene", ""))
	if main_scene == "":
		_fail("project.godot has no main scene")
	elif not ResourceLoader.exists(main_scene):
		_fail("main scene missing from the pack: %s" % main_scene)
	elif load(main_scene) == null:
		_fail("main scene did not load: %s" % main_scene)

	if _src != "":
		_scan_source(_src, candidates)
	_finish(entries)


## Every file the mounted pack exposes, recursively. `.godot/imported/*.ctex` are included: they
## are the shipped texture bodies and are counted, just never loaded by an authored name.
func _walk_pack() -> Array:
	var out: Array = []
	var stack: Array = ["res://"]
	while not stack.is_empty():
		var dir_path := String(stack.pop_back())
		var d := DirAccess.open(dir_path)
		if d == null:
			continue
		for f in d.get_files():
			out.append(dir_path.path_join(f))
		for sub in d.get_directories():
			stack.append(dir_path.path_join(sub))
	out.sort()
	return out


## Every `preload("res://…")` / `load("res://…")` / `ResourceLoader.load("res://…")` literal in
## the source tree, resolved against the PACK. This is the check that names the file the export
## filter ate, and it covers `load()` calls that only happen at runtime.
func _scan_source(root: String, shipped: Dictionary) -> void:
	var files: Array = []
	_collect_gd(root, files)
	files.sort()
	for file in files:
		var rel := String(file).trim_prefix(root).trim_prefix("/")
		# tools/ and qa/ are excluded from every preset and never shipped, so their own
		# literals are not this gate's business. Only a script the pack actually carries can
		# bring a missing dependency into the build.
		if not shipped.has("res://" + rel):
			continue
		var f := FileAccess.open(String(file), FileAccess.READ)
		if f == null:
			_fail("cannot read source script: %s" % file)
			continue
		var text := f.get_as_text()
		f.close()
		for path in _resource_literals(text):
			_literals += 1
			if not ResourceLoader.exists(path):
				_fail("%s references %s, which the pack does not contain" % [rel, path])


func _collect_gd(dir_path: String, out: Array) -> void:
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	for f in d.get_files():
		if f.ends_with(".gd"):
			out.append(dir_path.path_join(f))
	for sub in d.get_directories():
		_collect_gd(dir_path.path_join(sub), out)


## Extract `res://` paths out of preload()/load() string literals without a regex engine.
func _resource_literals(text: String) -> Array:
	var out: Array = []
	for entry in ["preload(\"res://", "load(\"res://"]:
		var needle := String(entry)
		var from := 0
		while true:
			var at: int = text.find(needle, from)
			if at < 0:
				break
			var start: int = at + needle.length() - "res://".length()
			var end: int = text.find("\"", start)
			if end > start:
				var path := text.substr(start, end - start)
				if not out.has(path):
					out.append(path)
			from = end if end > start else start + 1
	return out


func _finish(entries: Array) -> void:
	print("PACKSMOKE %s: %d pack file(s), %d resource path(s) checked, %d script(s), "
		% [_label, entries.size(), _checked, _scripts]
		+ "%d scene(s), %d load() literal(s), %d failure(s)"
		% [_scenes, _literals, _failures.size()])
	if _json_path != "":
		var f := FileAccess.open(_json_path, FileAccess.WRITE)
		if f != null:
			f.store_string(JSON.stringify({
				"label": _label,
				"pack_files": entries.size(),
				"checked": _checked,
				"scripts": _scripts,
				"scenes": _scenes,
				"literals": _literals,
				"failures": _failures,
			}, "  "))
			f.close()
	if _failures.is_empty():
		print("PACKSMOKE OK: every shipped script compiled and every referenced path resolved.")
		quit(0)
	else:
		print("PACKSMOKE BROKEN: %d failure(s) — do not publish this build." % _failures.size())
		quit(1)

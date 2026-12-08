extends SceneTree
## PART XXXV B — the `&edge_cue=1` gate, proven without a browser.
##
## Checks (a) the URL parse, (b) that the shipped build never builds the node, (c) that with the
## flag the node exists and its two bands STAND OUTSIDE the movement limits (so no fighter can
## cover them and nothing is drawn inside the walkable sand), and (d) that the node writes no
## gameplay value: both fighters keep their exact positions across ticks with the cue on.
##
## Run headless from inside the godot project:
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p35_edge_flag_check.gd

const QAMatch := preload("res://tools/qa_match.gd")
## `TestArena.gd` has no `class_name` and references autoloads, so it can only be compiled once
## the tree exists: a runtime `load()` in `_run()`, never a `preload` at parse time.
var ArenaScript: Script = null

const CASES := [
	{"query": "", "want": false},
	{"query": "?fighter=2d&shot=night_painted&stage=wide", "want": false},
	{"query": "?edge_cue=0", "want": false},
	{"query": "?edge_cue=true", "want": false},
	{"query": "?edge_cue=", "want": false},
	{"query": "?edgecue=1", "want": false},
	{"query": "?edge_cue1", "want": false},
	{"query": "?edge_cue=1", "want": true},
	{"query": "?fighter=2d&shot=night_painted&stage=wide&edge_cue=1", "want": true},
	{"query": "?edge_cue=1&edge_cue=0", "want": true},
]

var failures := 0
var checks := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== P35 EDGE FLAG CHECK ===")
	ArenaScript = load("res://scripts/TestArena.gd")
	if ArenaScript == null:
		print("FAIL: cannot load res://scripts/TestArena.gd")
		quit(1)
		return
	for spec in CASES:
		var got := bool(ArenaScript.should_show_edge_cue(String(spec["query"])))
		_expect(got == bool(spec["want"]),
			"%s → edge_cue %s (want %s)" % [spec["query"], got, spec["want"]])

	# (b) the shipped build: the node is not built and no band exists.
	var arena_off := await QAMatch.boot(self, &"feedback", &"lickshot", 0, false)
	if arena_off == null:
		print("FAIL: no arena")
		quit(1)
		return
	_expect(not bool(arena_off.get("_edge_cue")), "shipped build: _edge_cue is false")
	_expect(arena_off.get("edge_cue") == null, "shipped build: edge_cue node is null")
	await QAMatch.close(self, arena_off)

	# (c)/(d) the flag on: two bands, both outside the limits, and no position writing.
	var arena := await QAMatch.boot(self, &"feedback", &"lickshot", 0, false)
	arena.call("qa_enable_edge_cue")
	await physics_frame
	var cue: Node = arena.get("edge_cue")
	_expect(cue != null, "flag on: edge_cue node exists")
	if cue == null:
		_finish()
		return
	var bands: Array = cue.get("bands")
	var sides: Array = cue.get("_sides")
	_expect(bands.size() == 2, "two bands built (got %d)" % bands.size())
	var limits := [BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT]
	for i in bands.size():
		var band: Node3D = bands[i]
		var side := float(sides[i])
		var limit_px := float(limits[0] if side < 0.0 else limits[1])
		var limit_m := (limit_px - 640.0) / 140.0
		var inner_m := band.position.x
		var outer_m := band.position.x + band.scale.x
		var outside := (inner_m <= limit_m and outer_m <= limit_m) if side < 0.0 \
			else (inner_m >= limit_m and outer_m >= limit_m)
		_expect(outside, "band %d lies entirely outside the %.0f limit (%.3f…%.3f m vs %.3f m)" % [
			i, limit_px, minf(inner_m, outer_m), maxf(inner_m, outer_m), limit_m])
		_expect(band.position.z < 0.0,
			"band %d sits behind the fighting plane (z %.2f)" % [i, band.position.z])

	# The cue must not write a position: hold both bodies still and compare.
	var p1: BaseFighter = arena.p1
	var p2: BaseFighter = arena.p2
	var x1 := p1.global_position.x
	var x2 := p2.global_position.x
	for i in 10:
		await physics_frame
	_expect(is_equal_approx(p1.global_position.x, x1) and is_equal_approx(p2.global_position.x, x2),
		"cue on: neither body moved without input")
	_expect(is_equal_approx(p2.global_position.x, x2),
		"cue on: p2 did not drift")

	# Strength responds to a body's distance and never exceeds one.
	p1.global_position.x = BaseFighter.STAGE_RIGHT
	await physics_frame
	var intensity: Array = cue.get("_intensity")
	_expect(float(intensity[1]) > 0.9, "body on the right limit lights the right band (%.3f)" % float(intensity[1]))
	_expect(float(intensity[1]) <= 1.0, "right band strength is clamped")
	p1.global_position.x = 640.0
	await physics_frame
	intensity = cue.get("_intensity")
	_expect(float(intensity[1]) < 0.01, "mid-stage body leaves the right band dark (%.3f)" % float(intensity[1]))

	await QAMatch.close(self, arena)
	_finish()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("PASS  %s" % what)
	else:
		failures += 1
		print("FAIL  %s" % what)


func _finish() -> void:
	print("\n%d checks, %d failed" % [checks, failures])
	quit(0 if failures == 0 else 1)

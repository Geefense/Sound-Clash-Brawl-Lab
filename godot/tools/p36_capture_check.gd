extends SceneTree
## PART XXXVI B — the `&qa_capture=open` gate and recorder, proven without a browser.
##
## Checks (a) the URL parse, (b) that the shipped build builds no recorder node and draws no
## readout, (c) that with the flag the recorder collects a full 10 s window of rows and the
## summary values agree with the rows, and (d) that it writes no gameplay value: the round
## length, the walk/jump speeds and the round clock all keep their shipped behaviour.
##
## Run headless from inside the godot project:
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p36_capture_check.gd

const QAMatch := preload("res://tools/qa_match.gd")
## `QaCapture.gd` has a `class_name`, but a fresh worktree has no global class cache until the
## project has been imported once, so it is loaded at runtime as well.
var CapScript: Script = null

const CASES := [
	{"query": "", "want": false},
	{"query": "?fighter=2d&shot=night_painted&stage=wide", "want": false},
	{"query": "?qa_capture=1", "want": false},
	{"query": "?qa_capture=true", "want": false},
	{"query": "?qa_capture=", "want": false},
	{"query": "?qa_capture=Open", "want": false},
	{"query": "?qacapture=open", "want": false},
	{"query": "?qa_capture=open", "want": true},
	{"query": "?fighter=2d&shot=night_painted&stage=wide&qa_capture=open", "want": true},
	{"query": "?qa_capture=open&qa_capture=1", "want": true},
]

var failures := 0
var checks := 0


func _initialize() -> void:
	_run()


func _run() -> void:
	print("\n=== P36 CAPTURE CHECK ===")
	CapScript = load("res://scripts/sprite_test/QaCapture.gd")
	if CapScript == null:
		print("FAIL: cannot load res://scripts/sprite_test/QaCapture.gd")
		quit(1)
		return
	# Sane frame pacing: a headless loop would otherwise render thousands of frames a second
	# and fill the 1 200-row ring before a tenth of the window had elapsed.
	Engine.max_fps = 60

	# (a) the parse.
	for spec in CASES:
		var got := bool(CapScript.wants(String(spec["query"])))
		_expect(got == bool(spec["want"]),
			"%s → qa_capture %s (want %s)" % [spec["query"], got, spec["want"]])

	# (b) the shipped build: no node, no label, nothing recorded.
	var arena_off := await QAMatch.boot(self, &"feedback", &"lickshot", 0, true)
	if arena_off == null:
		print("FAIL: no arena")
		quit(1)
		return
	_expect(arena_off.get_node_or_null("QaCapture") == null,
		"shipped build: no QaCapture node in the tree")
	_expect(CapScript.make("", arena_off, arena_off.get("rounds")) == null,
		"shipped build: make(\"\") is null")
	_expect(CapScript.make("?qa_capture=1", arena_off, arena_off.get("rounds")) == null,
		"shipped build: make(\"?qa_capture=1\") is null")
	await QAMatch.close(self, arena_off)

	# (c) the flag on: one recorder, a full window, numbers that agree with the rows. The
	# shipped Web match draws the 2D illustrated fighters (`fighter_2d` on the arena), so the
	# same switch puts the billboard in place here; a 3D body would leave the screen columns at
	# their documented -1 "not drawn this way".
	var arena := await QAMatch.boot(self, &"feedback", &"lickshot", 0, true, true)
	var rounds: Node = arena.get("rounds")
	var cap: Node = CapScript.make("?qa_capture=open", arena, rounds)
	_expect(cap != null, "flag on: make() builds a recorder")
	if cap == null or rounds == null:
		_finish()
		return
	arena.add_child(cap)
	_expect(arena.get_node_or_null("QaCapture") != null, "flag on: the node is in the tree")
	_expect(cap.get("label") != null and not bool(cap.get("label").get("visible")),
		"flag on: the readout is hidden before the window closes")
	var walk_before: float = arena.p1.walk_speed
	var jump_before: float = arena.p1.jump_forward_speed
	var round_seconds: float = rounds.round_seconds
	var budget := 1100
	var waited := 0
	while not bool(cap.call("is_complete")) and waited < budget:
		await process_frame
		waited += 1
	_expect(bool(cap.call("is_complete")), "flag on: the window closed (%d frames waited)" % waited)
	var summary: Dictionary = cap.call("summary")
	var frames := int(summary["frames"])
	var seconds := float(summary["seconds"])
	print("[p36] summary: %s" % JSON.stringify(summary))
	_expect(frames >= 540, "a full 10 s window has rows (got %d, want >= 540)" % frames)
	_expect(seconds >= 9.5 and seconds <= 11.0,
		"the window is ~10 s (got %.2f s)" % seconds)
	_expect(float(summary["p95_ms"]) > 0.0, "p95 is a real measurement")
	_expect(float(summary["max_ms"]) >= float(summary["p95_ms"]), "max >= p95")
	_expect(float(summary["p99_ms"]) >= float(summary["p95_ms"]), "p99 >= p95")
	_expect(int(summary["over_33"]) <= frames, "over_33 cannot exceed the frame count")
	_expect(int(summary["over_20"]) >= int(summary["over_33"]), "over_20 >= over_33")
	_expect(int(summary["p1_frames_per_anim"]) >= 1, "the p1 animation frame count was recorded")
	_expect(String(summary["source"]) != "", "the step-source verdict is a real sentence")
	_expect(bool(cap.get("label").get("visible")), "flag on: the readout is shown after 10 s")
	var lines: Array = cap.call("summary_lines")
	_expect(lines.size() >= 4, "the block has its 5 lines (got %d)" % lines.size())
	# The rows themselves: physics ticks advance, the animation name decodes, the screen
	# columns are real numbers for a 2D match.
	var cols: Dictionary = cap.get("_cols")
	var ticks: Array = cols["ticks"]
	_expect(float(ticks[frames - 1]) > float(ticks[0]), "physics ticks advance across the window")
	_expect(int(cols["p1_anim"][0]) >= 0, "p1 animation index recorded")
	_expect(float(cols["p1_sy"][0]) > 0.0, "p1 screen y is a projected position")
	_expect(float(cols["p1_h"][0]) > 1.0, "p1 drawn height is measured in screen px")
	_expect(int(cols["p2_anim"][0]) >= 0, "p2 animation index recorded")

	# (d) no gameplay value was written. The clock drained by the recording window, which is
	# the proof that normal speed was kept: a capture that paused or slowed the match would
	# leave the clock near 60.
	_expect(is_equal_approx(float(rounds.round_seconds), round_seconds),
		"round length unchanged (%.1f s)" % float(rounds.round_seconds))
	var clock_now: float = rounds.clock
	_expect(clock_now < 55.0 and clock_now > 40.0,
		"the 60 s clock drained at normal speed (now %.1f s)" % clock_now)
	_expect(is_equal_approx(arena.p1.walk_speed, walk_before), "p1 walk speed unchanged")
	_expect(is_equal_approx(arena.p1.jump_forward_speed, jump_before),
		"p1 jump speed unchanged")
	await QAMatch.close(self, arena)
	_finish()


func _expect(ok: bool, what: String) -> void:
	checks += 1
	if ok:
		print("  ok   %s" % what)
	else:
		failures += 1
		print("  FAIL %s" % what)


func _finish() -> void:
	print("\n%d checks, %d failures" % [checks, failures])
	print("P36 CAPTURE: %s" % ("ALL PASSED" if failures == 0 else "FAILURES"))
	quit(0 if failures == 0 else 1)

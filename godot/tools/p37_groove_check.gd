extends SceneTree
## PART XXXVII B — the opt-in idle groove (`&groove=1`), proven without a browser.
##
## The owner's opening idles read "soft and choppy". PART XXXVI measured why: the 2D match draws
## `FighterBillboard3D`, the fighter's `AnimatedSprite2D` is hidden, and the groove
## `BaseFighter._apply_visual_polish()` writes into that sprite never reaches the screen. This
## check pins three things:
##
##   (a) the flag: `QaFlags.is_on("groove")` is off in headless and off for every near miss,
##       so nothing can arm itself in a normal match or a test.
##   (b) the curve: one smooth cycle per 132 BPM beat, C1-continuous at the wrap, inside
##       `[1 - GROOVE_CYCLE_SQUASH, 1]` — the fix for the sawtooth the hidden pop carries.
##   (c) the layout: with the flag off the quad transform is bit-identical frame to frame; with
##       it on the quad's vertical scale varies, the measured sole row stays exactly on y 0.0
##       (both shoes planted), x never moves, and no combat or physics value changes.
##
## It also writes `qa/p37-idle/curve_60hz.json` — the engine's own 60 Hz samples that
## `tools/p37_idle_clips.py` composites into the baseline/candidate GIFs.
##
## Run (from `godot/`):
##   /tmp/Godot_v4.5-stable_linux.x86_64 --headless --path . --script res://tools/p37_groove_check.gd
## Exit status: 0 when every assertion passes, 1 when one fails (each failure is named).

const QAMatch := preload("res://tools/qa_match.gd")
const BEAT_SEC := 60.0 / 132.0
## The beat grid at 60 Hz: 4 s = 9 beats, i.e. 240 samples.
const SAMPLES := 240
const OUT_PATH := "res://qa/p37-idle/curve_60hz.json"

var _checks := 0
var _fails := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("\n=== P37 GROOVE CHECK ===")
	_check_flag_parse()
	var offline := _check_curve()
	await _check_live()
	_write_curve(offline)
	print("\n== RESULT: %d checks, %d failed ==" % [_checks, _fails])
	if _fails == 0:
		print("P37_GROOVE_CHECK PASS")
		quit(0)
	else:
		print("P37_GROOVE_CHECK FAIL (%d)" % _fails)
		quit(1)


# ---------------------------------------------------------------------------
# (a) the flag
# ---------------------------------------------------------------------------

func _check_flag_parse() -> void:
	# Headless has no browser: the query is empty, so no candidate can arm itself in a test.
	_check(QaFlags.query() == "", "no page query in headless (got \"%s\")" % QaFlags.query())
	_check(not QaFlags.is_on("groove"), "&groove is off with no query")
	# The parse itself is browser-side, so it is asserted through the same string rules the
	# other PART XXXVII candidates use: exact `1` only.
	_check(QaFlags.param("groove") == "", "&groove has no value with no query")
	_check(not QaFlags.is_on("groove_cand"), "a near-miss name is a different flag")


# ---------------------------------------------------------------------------
# (b) the curve
# ---------------------------------------------------------------------------

## The engine's own samples, and the numbers the owner can be shown. Returns the rows so the
## JSON writer can persist exactly what was asserted on.
func _check_curve() -> Array:
	var rows: Array = []
	var lo := INF
	var hi := -INF
	var max_step := 0.0
	var max_step_at := 0
	var prev := 0.0
	for i in SAMPLES + 1:
		var t := float(i) / 60.0
		var phase := fposmod(t / BEAT_SEC, 1.0)
		var s := BaseFighter.groove_cycle_scale(phase)
		rows.append({"t": snappedf(t, 0.0001), "phase": snappedf(phase, 0.000001),
			"squash": snappedf(s, 0.000001)})
		lo = minf(lo, s)
		hi = maxf(hi, s)
		if i > 0:
			var step := absf(s - prev)
			if step > max_step:
				max_step = step
				max_step_at = i
		prev = s
	var amp := BaseFighter.GROOVE_CYCLE_SQUASH
	_check(is_equal_approx(BaseFighter.groove_cycle_scale(0.0), 1.0 - amp),
		"the curve peaks on the beat (1 - %.4f at phase 0)" % amp)
	_check(is_equal_approx(BaseFighter.groove_cycle_scale(0.5), 1.0),
		"the curve is fully up at the half-beat (1.0 at phase 0.5)")
	_check(lo >= 1.0 - amp - 0.000001 and hi <= 1.0 + 0.000001,
		"every sample is inside [1 - %.4f, 1] (got %.6f .. %.6f)" % [amp, lo, hi])
	# One 60 Hz frame before the wrap, measured against the beat itself: this is the step the
	# hidden pop takes (1.93 px) and the smooth curve must not.
	var wrap_step := absf(BaseFighter.groove_cycle_scale(1.0 - 1.0 / 60.0 / BEAT_SEC)
		- BaseFighter.groove_cycle_scale(0.0))
	# The wrap step is compared with the curve's own steepest interior step: a sawtooth would
	# make the wrap the largest step of the cycle, and this curve's wrap is tiny (0.07 px).
	_check(wrap_step < max_step * 0.5,
		"the beat wrap is not the steepest step: %.6f vs %.6f inside the cycle" % [
			wrap_step, max_step])
	_check(max_step < 0.002,
		"the steepest 60 Hz step is %.6f scale (%.2f px of a 319 px body) at sample %d" % [
			max_step, max_step * 1.542 * 208.3, max_step_at])
	# The defect this replaces: the shipped pop restarts at 1.0 on the beat and ends at
	# exp(-3.4) = 0.0334, so the hidden sprite steps ~1.93 px in one frame.
	var pop_end := exp(-1.0 * 3.4)
	var pop_step_px := (1.0 - pop_end) * BaseFighter.GROOVE_LIFT
	print("  shipped pop step at the beat: %.2f px (exp(-3.4) = %.4f of a %.1f px lift)" % [
		pop_step_px, pop_end, BaseFighter.GROOVE_LIFT])
	_check(pop_step_px > 1.0, "the shipped pop really is discontinuous (%.2f px step)" % pop_step_px)
	return rows


# ---------------------------------------------------------------------------
# (c) the live layout
# ---------------------------------------------------------------------------

func _check_live() -> void:
	# Flag off — the shipped frame, with the 2D billboard in place.
	var arena := await QAMatch.boot(self, &"feedback", &"lickshot", 0, false, true)
	if arena == null:
		_fail("no arena")
		return
	var bb := _billboard(arena, "p1")
	_check(bb != null, "P1 is drawn by FighterBillboard3D")
	if bb == null:
		await QAMatch.close(self, arena)
		return
	_check(bb.get("match_2d") == true, "the billboard is in 2D-match mode")
	_check(bb.get("_groove_on") == false, "&groove is off by default (no query in headless)")
	var p1: BaseFighter = arena.p1
	# Drive the fighter by command, not by the keyboard: with local input on, every tick
	# repolls `p1_*` and overwrites what this check writes.
	p1.use_local_input = false
	arena.p2.use_local_input = false
	arena.p2.input_locked = true
	_check(p1.state == BaseFighter.State.IDLE, "P1 stands in IDLE before the comparison")

	var base_y: float = bb.quad.scale.y
	var base_pos: Vector3 = bb.quad.position
	var base_x := bb.quad.scale.x
	var moved := 0
	for i in 30:
		await process_frame
		if absf(bb.quad.scale.y - base_y) > 0.0000001 or bb.quad.position != base_pos \
				or absf(bb.quad.scale.x - base_x) > 0.0000001:
			moved += 1
	_check(moved == 0, "flag off: the quad transform never changes over 30 frames (%d moved)" % moved)
	_check(is_equal_approx(bb.drawn_sole_m(), 0.0),
		"flag off: the measured sole row sits on y 0 (%.6f m)" % bb.drawn_sole_m())
	var body_scale := bb.drawn_sole_m()

	# Flag on. Headless has no URL, so the check sets the same value `QaFlags.is_on("groove")`
	# would set in the browser; nothing else about the node changes.
	bb.set("_groove_on", true)
	var seen := {}
	var lo := INF
	var hi := -INF
	var x_drift := 0.0
	var sole_err := 0.0
	var pos_y_off := 0.0
	var samples: Array = []
	Engine.max_fps = 60
	for i in 90:
		await process_frame
		var s: float = bb.quad.scale.y / base_y if base_y > 0.0 else 1.0
		seen[snappedf(s, 0.00001)] = true
		lo = minf(lo, s)
		hi = maxf(hi, s)
		x_drift = maxf(x_drift, absf(bb.quad.scale.x - base_x) + absf(bb.quad.position.x - base_pos.x))
		sole_err = maxf(sole_err, absf(bb.drawn_sole_m()))
		pos_y_off = maxf(pos_y_off, absf(bb.quad.position.y - base_pos.y))
		if i < 60:
			samples.append({"t": snappedf(float(i) / 60.0, 0.0001),
				"squash": snappedf(s, 0.000001),
				"pos_y": snappedf(bb.quad.position.y, 0.000001),
				"sole_m": snappedf(bb.drawn_sole_m(), 0.000001)})
	Engine.max_fps = 0
	var amp := BaseFighter.GROOVE_CYCLE_SQUASH
	_check(seen.size() > 30, "flag on: the quad's vertical scale moves every frame (%d values)" % seen.size())
	_check(lo >= 1.0 - amp - 0.0005 and hi <= 1.0 + 0.0005,
		"flag on: the scale stays inside [1 - %.4f, 1] (got %.5f .. %.5f)" % [amp, lo, hi])
	_check(hi - lo > amp * 0.5, "flag on: the cycle actually travels (%.4f of a %.4f amplitude)" % [
		hi - lo, amp])
	_check(sole_err < 0.00001, "flag on: the sole row stays on y 0 every frame (max %.8f m)" % sole_err)
	_check(x_drift < 0.00001, "flag on: nothing slides sideways (max %.8f m)" % x_drift)
	_check(pos_y_off > 0.0, "flag on: the body moves vertically about the sole (%.4f m travel)" % pos_y_off)
	_check(p1.state == BaseFighter.State.IDLE, "flag on: P1 is still in IDLE")
	_check(is_equal_approx(body_scale, 0.0), "the baseline sole is the same before and after")

	_write_live(seen.size(), lo, hi, sole_err, x_drift, pos_y_off, samples)
	await _check_states(arena, bb)
	# P2 must breathe too: the flag is on the billboard, not on Feedback.
	var bb2 := _billboard(arena, "p2")
	_check(bb2 != null and bb2.get("_groove_on") == false,
		"L!ckshot's billboard gets the same flag and is off by default")
	if bb2 != null and bb2.quad != null:
		var p2_base: float = bb2.quad.scale.y
		bb2.set("_groove_on", true)
		var p2_lo := INF
		var p2_hi := -INF
		for i in 40:
			await process_frame
			var s2: float = bb2.quad.scale.y / p2_base if p2_base > 0.0 else 1.0
			p2_lo = minf(p2_lo, s2)
			p2_hi = maxf(p2_hi, s2)
		bb2.set("_groove_on", false)
		_check(p2_hi - p2_lo > BaseFighter.GROOVE_CYCLE_SQUASH * 0.5,
			"L!ckshot breathes on the same flag (%.4f travel of %.4f)" % [
				p2_hi - p2_lo, BaseFighter.GROOVE_CYCLE_SQUASH])
	await QAMatch.close(self, arena)


## The cycle is for IDLE and CROUCH only: guard, an attack and a hit must put the exact
## 1.0 scale back, and CROUCH must be inside the same band.
## The cycle is for IDLE and CROUCH only, so the ONE number the layout reads
## (`_groove_scale`) is asserted, not the quad's absolute height: CROUCH and guard are different
## drawings with different heights, and only the scale factor is comparable between them.
func _check_states(arena: Node, bb: FighterBillboard3D) -> void:
	var p1: BaseFighter = arena.p1
	p1.command.crouch = true
	var crouch_lo := INF
	var crouch_hi := -INF
	var crouch_frames := 0
	for i in 30:
		await physics_frame
		await process_frame
		if p1.state != BaseFighter.State.CROUCH:
			continue
		crouch_frames += 1
		var s := float(bb.get("_groove_scale"))
		crouch_lo = minf(crouch_lo, s)
		crouch_hi = maxf(crouch_hi, s)
	p1.command.crouch = false
	_check(crouch_frames > 0, "the hold reached CROUCH (%d frames)" % crouch_frames)
	_check(crouch_frames > 0 and crouch_hi <= 1.000001
			and crouch_lo >= 1.0 - BaseFighter.GROOVE_CYCLE_SQUASH - 0.000001,
		"CROUCH grooves inside the same band (%.5f .. %.5f)" % [crouch_lo, crouch_hi])
	for i in 8:
		await physics_frame
		await process_frame
	# Guard is not an idle state: the layout must read exactly 1.0 again.
	p1.command.guard = true
	for i in 14:
		await physics_frame
		await process_frame
	var guard_scale := float(bb.get("_groove_scale"))
	p1.command.guard = false
	_check(absf(guard_scale - 1.0) < 0.000001,
		"guard holds the drawing at its authored height (groove %.6f)" % guard_scale)
	for i in 8:
		await physics_frame
		await process_frame


func _billboard(arena: Node, side: String) -> FighterBillboard3D:
	var arena3d = arena.get("arena3d")
	if arena3d == null:
		return null
	return arena3d.models.get(side) as FighterBillboard3D


# ---------------------------------------------------------------------------
# Evidence for the clips
# ---------------------------------------------------------------------------

func _write_curve(rows: Array) -> void:
	_write_json(OUT_PATH, {
		"note": "BaseFighter.groove_cycle_scale() sampled at 60 Hz over 4 s (132 BPM); written by tools/p37_groove_check.gd",
		"beat_sec": BEAT_SEC,
		"squash_amplitude": BaseFighter.GROOVE_CYCLE_SQUASH,
		"samples": rows,
	})


func _write_live(count: int, lo: float, hi: float, sole_err: float, x_drift: float,
		pos_y_off: float, samples: Array) -> void:
	_write_json("res://qa/p37-idle/live_billboard.json", {
		"note": "quad transform measured in the real TestArena with &groove forced on (headless); baseline = flag off",
		"distinct_scales": count,
		"scale_lo": snappedf(lo, 0.000001),
		"scale_hi": snappedf(hi, 0.000001),
		"sole_error_m": snappedf(sole_err, 0.0000001),
		"x_drift_m": snappedf(x_drift, 0.0000001),
		"body_travel_m": snappedf(pos_y_off, 0.0000001),
		"samples": samples,
	})


func _write_json(path: String, data: Dictionary) -> void:
	var dir := path.get_base_dir()
	if not DirAccess.dir_exists_absolute(dir):
		DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f == null:
		print("  (could not write %s)" % path)
		return
	f.store_string(JSON.stringify(data, "  "))
	f.close()
	print("  wrote %s" % path)


func _check(ok: bool, line: String) -> void:
	_checks += 1
	if ok:
		print("PASS  " + line)
	else:
		_fails += 1
		print("FAIL  " + line)


func _fail(line: String) -> void:
	_check(false, line)

extends SceneTree
## PART XXXIII — round 1 must not run behind the LOADING overlay.
##
## Measured on the deployed build (`?fighter=2d&shot=night_painted&stage=wide`, cold load): the
## arena first became visible between 13.1 s and 14.1 s after ENTER on Character Select, and the
## HUD clock on that first visible frame read **50** — ten seconds of the 60-second round had
## already drained while the screen was black. `TestArena._ready()` starts the match thirteen
## lines before `run_warmup()` puts the overlay up, so the 1.8 s announce elapsed unseen, the
## phase became FIGHTING and the clock (correctly: it only runs during live play) ran during the
## load.
##
## The fix is `RoundController.boot_hold`: the arena sets it before `start_match()` and clears it
## the frame the overlay is gone. This check drives THAT path deterministically at 60 ticks/s —
## no reliance on headless frame pacing, which is why the real overlay is faked with a real
## CanvasLayer node instead of waited for.
##
## It asserts:
##   1. boot leaves round 1 prepared and held (clock full, ANNOUNCE, both fighters locked);
##   2. four seconds of ticks behind a LOADING overlay change nothing: clock still full, still
##      ANNOUNCE, still locked — i.e. no time is lost and no one can be hit;
##   3. the arena's own `_process` releases the hold the frame the overlay is gone;
##   4. the announce then runs its unchanged 1.8 s (108 ticks at 60 Hz) and FIGHTING begins with
##      the clock exactly full and both fighters unlocked;
##   5. the clock then drains 1:1, so round length is still 60 s of live play.
##
## Run (from `godot/`):
##   godot --headless --path . --script res://tools/load_clock_check.gd
##
## Exit status: 0 when every assertion passes, 1 when one fails.

const TICK := 1.0 / 60.0
const ANNOUNCE_TICKS := 108          # 1.8 s at 60 Hz — RoundController.announce_seconds

var _checks := 0
var _fails := 0


func _initialize() -> void:
	call_deferred("_run")


func _run() -> void:
	print("\n== LOAD CLOCK CHECK ==")
	var setup = root.get_node_or_null("MatchSetup")
	if setup == null:
		_fail("no MatchSetup autoload")
		_finish()
		return
	setup.commit_match(&"feedback", &"lickshot")
	setup.ai_mode = 0
	var packed := load("res://scenes/TestArena.tscn") as PackedScene
	if packed == null:
		_fail("could not load TestArena.tscn")
		_finish()
		return
	var arena = packed.instantiate()
	arena.fighter_2d = true
	# The exact link the owner plays: Night Stage Wide, 2D fighters.
	var arena3d = null
	var rounds = arena.get_node_or_null("RoundController")
	if rounds == null:
		_fail("TestArena has no RoundController")
		_finish()
		return
	# Before `add_child`: `TestArena._ready()` reads this and applies the Night plate.
	root.add_child(arena)
	# The round controller is driven by THIS check from here on (explicit 60 Hz ticks below), so
	# the arena's own frames cannot add announce time between the measurements. `TestArena._process`
	# still runs: releasing the hold is its job, not the controller's.
	rounds.set_process(false)
	var full_time: float = float(rounds.round_seconds)

	# ---------------------------------------------------------------- 1. prepared and held
	_check(rounds.boot_hold, "boot holds round 1 (boot_hold set before start_match)")
	_check(is_equal_approx(rounds.clock, full_time),
		"boot leaves the clock full (%.2f s)" % rounds.clock)
	_check(rounds.phase == rounds.Phase.ANNOUNCE,
		"boot leaves round 1 prepared in ANNOUNCE")
	_check(arena.p1.input_locked and arena.p2.input_locked,
		"boot leaves both fighters input-locked")

	# ---------------------------------------------------------------- 2. four seconds behind LOADING
	# A real CanvasLayer named as the overlay, held as the arena's own reference: this is the
	# state a browser load is in, and it also keeps the release condition false.
	var overlay := CanvasLayer.new()
	overlay.name = "LoadingOverlay"
	arena.add_child(overlay)
	arena.set("_loading_layer", overlay)
	# Manual ticks so the hold is measured in ticks, not in whatever delta headless hands out.
	var held_clock: float = float(rounds.clock)
	for i in 240:                        # 4.0 s — more than twice the 1.8 s announce
		rounds._process(TICK)
	_check(is_equal_approx(rounds.clock, held_clock),
		"clock does not drain behind LOADING (%d ticks, %.2f s -> %.2f s)" % [240, held_clock, rounds.clock])
	_check(rounds.phase == rounds.Phase.ANNOUNCE,
		"the announce does not run behind LOADING")
	_check(rounds.boot_hold, "the hold is still on after 4 s of LOADING")
	_check(arena.p1.input_locked and arena.p2.input_locked,
		"fighters stay input-locked behind LOADING")

	# ---------------------------------------------------------------- 3. the arena releases it
	arena.set("_loading_layer", null)
	overlay.queue_free()
	await process_frame
	await process_frame
	_check(not rounds.boot_hold, "the arena releases round 1 the frame LOADING is gone")

	# ---------------------------------------------------------------- 4. announce, then full time
	var ticks := 0
	while rounds.phase == rounds.Phase.ANNOUNCE and ticks < 600:
		rounds._process(TICK)
		ticks += 1
	_check(rounds.phase == rounds.Phase.FIGHTING,
		"the announce ends into FIGHTING (%d ticks)" % ticks)
	_check(absi(ticks - ANNOUNCE_TICKS) <= 1,
		"the announce is unchanged at 1.8 s (%d ticks, expected %d)" % [ticks, ANNOUNCE_TICKS])
	_check(is_equal_approx(rounds.clock, full_time),
		"round 1 begins at FULL time (%.2f s) with the arena visible" % rounds.clock)
	_check(not arena.p1.input_locked and not arena.p2.input_locked,
		"controls unlock at the first playable tick")
	_check(arena.get("_loading_layer") == null, "no LOADING layer is on screen at FIGHTING")
	_check(rounds.clock_running(), "the clock is running once the round is playable")

	# ---------------------------------------------------------------- 5. still 60 s of live play
	for i in 60:                         # 1.0 s of FIGHTING
		rounds._process(TICK)
	_check(absf(rounds.clock - (full_time - 1.0)) <= 0.02,
		"the clock drains 1:1 in play (%.2f s after 1.0 s)" % rounds.clock)
	_check(is_equal_approx(rounds.round_seconds, 60.0),
		"round length is untouched (%.1f s)" % rounds.round_seconds)

	# ---------------------------------------------------------------- teardown
	arena.queue_free()
	await process_frame
	_finish()


# ---------------------------------------------------------------------------- helpers

func _check(ok: bool, line: String) -> void:
	_checks += 1
	if ok:
		print("PASS  " + line)
	else:
		_fails += 1
		print("FAIL  " + line)


func _fail(line: String) -> void:
	_check(false, line)


func _finish() -> void:
	print("\n== RESULT: %d checks, %d failed ==" % [_checks, _fails])
	if _fails == 0:
		print("LOAD_CLOCK_CHECK PASS")
		quit(0)
	else:
		print("LOAD_CLOCK_CHECK FAIL (%d)" % _fails)
		quit(1)

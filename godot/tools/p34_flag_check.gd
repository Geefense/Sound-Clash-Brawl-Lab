extends SceneTree
## PART XXXIV A1 (2026-12-08) — the two jump-over knobs must be impossible to arm by accident.
##
##   godot --headless --path godot --script res://tools/p34_flag_check.gd
##
## Pure parse, no arena and no browser: an absent, empty, misspelled or non-numeric parameter
## leaves the shipped 0.30 m pass height and 220 px/s forward speed in place, and a genuine `0`
## (which IS a value this knob accepts) can only arrive as a real number.

## TestArena has no `class_name`, and it references autoloads, so it can only be compiled once
## the tree exists — a runtime `load()` here, not a `preload` at parse time.
var ArenaScript: Script = null

const PASS_CASES := {
	"": -1.0,
	"?": -1.0,
	"?jump_pass=0.12": 0.12,
	"?jump_pass=0": 0.0,
	"?jump_pass=0.05&v=1": 0.05,
	"?v=1&jump_pass=0.1": 0.1,
	"?jump_pass=-0.5": 0.0,          # clamped, never negative
	"?jump_pass=9": 2.0,            # clamped to the sane ceiling
	"?jump_pass=": -1.0,            # empty value: not a request
	"?jump_pass": -1.0,             # bare key: not a request
	"?jump_pass=abc": -1.0,         # a typo never arms the knob
	"?jump_passx=0.1": -1.0,
	"?jump_passh=0.1": -1.0,
	"?JUMP_PASS=0.1": -1.0,
	"?jump_pass=0.1,": -1.0,        # malformed number: never a request
}

const FWD_CASES := {
	"": 0.0,
	"?jump_fwd=240": 240.0,
	"?jumpfwd=236": 236.0,
	"?jump_fwd=0": 0.0,
	"?jump_fwd=-10": 0.0,
	"?jump_fwd=abc": 0.0,
	"?jump_fwd": 0.0,
	"?jump_fwd=": 0.0,
	"?jump_fwdx=240": 0.0,
}

## PART XXXV: the apex knob that attempt 2 tests, and the jump read-out. Both must be
## impossible to arm by accident; 0.0 means "keep the shipped 0.75 m arc".
const APEX_CASES := {
	"": 0.0,
	"?jumpapex=0.85": 0.85,
	"?jumpapex=0.75": 0.75,
	"?jumpapex=0": 0.0,
	"?jumpapex=-1": 0.0,
	"?jumpapex=abc": 0.0,
	"?jumpapex=": 0.0,
	"?jumpapex": 0.0,
	"?jumpapexx=0.85": 0.0,
}

const TRACE_CASES := {
	"": false,
	"?jump_trace=1": true,
	"?v=1&jump_trace=1": true,
	"?jump_trace=0": false,
	"?jump_trace=true": false,
	"?jump_trace=11": false,
	"?jump_tracex=1": false,
	"?JUMP_TRACE=1": false,
}

var fails := 0


func _initialize() -> void:
	ArenaScript = load("res://scripts/TestArena.gd")
	if ArenaScript == null:
		print("FAIL: cannot load res://scripts/TestArena.gd")
		quit(1)
		return
	for query in PASS_CASES:
		_check_pass(String(query), float(PASS_CASES[query]))
	for query in FWD_CASES:
		_check_fwd(String(query), float(FWD_CASES[query]))
	for query in APEX_CASES:
		_check_apex(String(query), float(APEX_CASES[query]))
	for query in TRACE_CASES:
		_check_trace(String(query), bool(TRACE_CASES[query]))
	_check_shipped_defaults()
	print("\n%d pass + %d forward + %d apex + %d trace cases, %d FAIL — %s" % [
		PASS_CASES.size(), FWD_CASES.size(), APEX_CASES.size(), TRACE_CASES.size(), fails,
		"GATES OK: shipped jump untouched unless the URL asks" if fails == 0 else "GATES BROKEN"])
	quit(0 if fails == 0 else 1)


func _check_pass(query: String, want: float) -> void:
	var got: float = ArenaScript.parse_jump_pass(query)
	var ok := is_equal_approx(got, want)
	if not ok:
		fails += 1
	print("%s  pass  %-26s -> %6.2f (want %6.2f)" % ["PASS" if ok else "FAIL", query, got, want])


func _check_apex(query: String, want: float) -> void:
	var got: float = ArenaScript.parse_positive_float(query, "jumpapex")
	var ok := is_equal_approx(got, want)
	if not ok:
		fails += 1
	print("%s  apex  %-26s -> %6.2f (want %6.2f)" % ["PASS" if ok else "FAIL", query, got, want])


func _check_trace(query: String, want: bool) -> void:
	var got: bool = ArenaScript.should_jump_trace(query)
	var ok := got == want
	if not ok:
		fails += 1
	print("%s  trace %-26s -> %-5s (want %-5s)" % ["PASS" if ok else "FAIL", query,
		str(got), str(want)])


## The shipped arc, read from the fighter's own constants: a build that shipped a different
## apex would fail here even with every URL absent.
func _check_shipped_defaults() -> void:
	var pairs := [
		["pass height", float(BaseFighter.JUMP_PASS_HEIGHT_DEFAULT), 0.30],
		["forward speed", float(BaseFighter.JUMP_FORWARD_SPEED_DEFAULT), 220.0],
		["apex height", float(BaseFighter.JUMP_APEX_HEIGHT_DEFAULT), 0.75],
	]
	for pair in pairs:
		var ok: bool = is_equal_approx(float(pair[1]), float(pair[2]))
		if not ok:
			fails += 1
		print("%s  default %-18s -> %8.2f (want %8.2f)" % ["PASS" if ok else "FAIL",
			String(pair[0]), float(pair[1]), float(pair[2])])


func _check_fwd(query: String, want: float) -> void:
	# The arena reads BOTH spellings of the same variable; the `jump_fwd` alias wins when present.
	var shipped: float = ArenaScript.parse_positive_float(query, "jumpfwd")
	var alias: float = ArenaScript.parse_positive_float(query, "jump_fwd")
	var got := alias if alias > 0.0 else shipped
	var ok := is_equal_approx(got, want)
	if not ok:
		fails += 1
	print("%s  fwd   %-26s -> %6.1f (want %6.1f)" % ["PASS" if ok else "FAIL", query, got, want])

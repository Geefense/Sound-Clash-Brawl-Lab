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
	print("\n%d pass cases + %d forward cases, %d FAIL — %s" % [
		PASS_CASES.size(), FWD_CASES.size(), fails,
		"GATES OK: shipped jump untouched unless the URL asks" if fails == 0 else "GATES BROKEN"])
	quit(0 if fails == 0 else 1)


func _check_pass(query: String, want: float) -> void:
	var got: float = ArenaScript.parse_jump_pass(query)
	var ok := is_equal_approx(got, want)
	if not ok:
		fails += 1
	print("%s  pass  %-26s -> %6.2f (want %6.2f)" % ["PASS" if ok else "FAIL", query, got, want])


func _check_fwd(query: String, want: float) -> void:
	# The arena reads BOTH spellings of the same variable; the `jump_fwd` alias wins when present.
	var shipped: float = ArenaScript.parse_positive_float(query, "jumpfwd")
	var alias: float = ArenaScript.parse_positive_float(query, "jump_fwd")
	var got := alias if alias > 0.0 else shipped
	var ok := is_equal_approx(got, want)
	if not ok:
		fails += 1
	print("%s  fwd   %-26s -> %6.1f (want %6.1f)" % ["PASS" if ok else "FAIL", query, got, want])

extends SceneTree
## PART XXIX C (2026-12-06) — the `&p29_move` gate itself.
##
##   godot --headless --path godot --script res://tools/p29_flag_check.gd
##
## The experiment must be impossible to arm by accident: only the exact value `1` counts, and
## an absent, empty, differently-named or differently-valued parameter leaves the shipped
## move table untouched. This checks the pure parse, so it needs no arena and no browser.

const QUERIES := {
	"": false,
	"?": false,
	"?p29_move=1": true,
	"?v=60da951&p29_move=1": true,
	"?p29_move=1&v=60da951": true,
	"?p29_move=0": false,
	"?p29_move": false,
	"?p29_move=": false,
	"?p29_move=11": false,
	"?p29_move=yes": false,
	"?p29_movex=1": false,
	"?xp29_move=1": false,
	"?P29_MOVE=1": false,
}

var fails := 0


func _initialize() -> void:
	for query in QUERIES:
		var expected: bool = QUERIES[query]
		var got := FighterRoster._p29_flag(&"p29_move", query)
		var ok := got == expected
		if not ok:
			fails += 1
		print("%s  %-28s -> %s (want %s)" % ["PASS" if ok else "FAIL", query, str(got),
			str(expected)])
	print("\n%d queries, %d FAIL — %s" % [QUERIES.size(), fails,
		"GATE OK: default off" if fails == 0 else "GATE BROKEN"])
	quit(0 if fails == 0 else 1)

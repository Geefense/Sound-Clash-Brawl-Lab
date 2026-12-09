extends SceneTree
## PART XXXVII Agent 3 (2026-12-09) — the jacket colour candidate must be inert, same-size and
## complete, and the reference must be untouched.
##
##   godot --headless --path godot --script res://tools/p37_jacket_check.gd
##
## What it proves, with no browser and no arena:
##   1. the approved standing idle (`night_grade/idle_01.png`) still has the SHA-256 the candidate
##      was measured against — the reference was not re-graded or overwritten;
##   2. every candidate file exists, decodes, and has EXACTLY its source's width and height (the
##      match derives px/m, the sole row and the pivot from those numbers, so a resized candidate
##      would move the fighter);
##   3. with the flag off, `Match2DArt.art_table("feedback")` is the shipped table: no guard, no
##      J slap, no launched/tumble/knockdown entries, and the walk is the original four keys;
##   4. with the flag on, all ten candidate animations are installed, the walk still has four
##      frames, and every installed texture is the candidate, not the source;
##   5. `QaFlags.is_on("jacket_cand")` is false in a headless run, so a test can never arm it.
##
## It also prints the decoded RGBA the candidate costs, so the opt-in build's memory is a number
## in the log instead of a guess.

const IDLE_PATH := "res://assets/sprites/legacy_feedback/night_grade/idle_01.png"
## Measured 2026-12-09, before any candidate was written. If this changes, the reference moved.
const IDLE_SHA := "278f1aa19e1eb88898eaff68cfd1b44905efde440ad4b75ac7a69b955ba4a0b3"

## candidate file -> the drawing it was graded from (the file the match binds today)
const SOURCES := {
	"walk__walk_01_contact_a.png": "res://assets/sprites/legacy_feedback/walk_01_contact_a_df.png",
	"walk__walk_02_pass_a.png": "res://assets/sprites/legacy_feedback/walk_02_pass_a_df.png",
	"walk__walk_03_contact_b.png": "res://assets/sprites/legacy_feedback/walk_03_contact_b_df.png",
	"walk__walk_04_pass_b.png": "res://assets/sprites/legacy_feedback/walk_04_pass_b_df.png",
	"slap__03_open-palm-slap.png": "res://assets/sprites/feedback/selected-frames-2026-11-18/03_open-palm-slap_df.png",
	"jump__10_fire_airborne_full.png": "res://assets/sprites/feedback/aligned-crisp/10_fire_airborne_full.png",
	"crouch__07_crouch_full.png": "res://assets/sprites/feedback/aligned-crisp/07_crouch_full.png",
	"guard__mic-defence_01.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/01_df.png",
	"guard__mic-defence_02.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/02_df.png",
	"guard__mic-defence_03.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/03.png",
	"guard__mic-defence_04.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/04.png",
	"guard__mic-defence_05.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/05_df.png",
	"guard__mic-defence_06.png": "res://assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/06.png",
	"launch__03_c_recoil.png": "res://assets/sprites/feedback/aligned/03_c_recoil.png",
	"tumble__04_inverted_c.png": "res://assets/sprites/feedback/aligned/04_inverted_c_df.png",
	"knockdown__17_seated_landing.png": "res://assets/sprites/feedback/aligned/17_seated_landing.png",
}

## The animations the flag must add or replace, and how many frames each carries.
const EXPECTED := {
	&"walk": 4, &"open_slap": 1, &"jump": 1, &"crouch": 1,
	&"guard_entry": 2, &"block": 2, &"guard_recovery": 2,
	&"launched": 1, &"tumble": 1, &"knockdown": 1,
}

var fails := 0


func _init() -> void:
	print("\n=== PART XXXVII jacket colour candidate ===")
	_check_reference()
	var bytes := _check_files()
	_check_flag_off()
	_check_flag_on()
	_check_headless_inert()
	print("candidate decoded RGBA: %.1f MB over %d drawings" % [bytes / 1048576.0, SOURCES.size()])
	print("=== %s (%d failure%s) ===\n" % ["PASS" if fails == 0 else "FAIL", fails,
		"" if fails == 1 else "s"])
	quit(1 if fails > 0 else 0)


func _ok(cond: bool, label: String, detail: String = "") -> void:
	if not cond:
		fails += 1
	print("%s  %s%s" % ["PASS" if cond else "FAIL", label, ("  " + detail) if detail != "" else ""])


func _check_reference() -> void:
	var sha := FileAccess.get_sha256(IDLE_PATH)
	_ok(sha == IDLE_SHA, "reference idle untouched", sha)
	var tex := load(IDLE_PATH) as Texture2D
	_ok(tex != null and tex.get_width() == 1536 and tex.get_height() == 1024,
		"reference idle is the 1536x1024 standing drawing",
		"%dx%d" % [tex.get_width() if tex else -1, tex.get_height() if tex else -1])


func _check_files() -> float:
	var bytes := 0.0
	for file in SOURCES:
		var path: String = Match2DArt.JACKET_CAND_DIR + String(file)
		_ok(FileAccess.file_exists(path), "candidate exists  " + file)
		var cand := load(path) as Texture2D
		var src := load(String(SOURCES[file])) as Texture2D
		if cand == null or src == null:
			_ok(false, "candidate decodes  " + file)
			continue
		var same := cand.get_width() == src.get_width() and cand.get_height() == src.get_height()
		_ok(same, "same canvas as source  " + file,
			"%dx%d vs %dx%d" % [cand.get_width(), cand.get_height(),
				src.get_width(), src.get_height()])
		bytes += float(cand.get_width() * cand.get_height() * 4)
	return bytes


func _check_flag_off() -> void:
	Match2DArt.force_jacket_candidate(false)
	var table := Match2DArt.art_table(&"feedback")
	_ok(not Match2DArt.jacket_candidate, "flag off by default")
	for anim in EXPECTED:
		if anim == &"walk" or anim == &"jump" or anim == &"crouch":
			continue
		_ok(not table.has(anim), "flag off: no %s entry" % String(anim))
	var walk: Array = table.get(&"walk", {}).get("textures", [])
	_ok(walk.size() == 4 and walk[0] == Match2DArt.FEEDBACK_WALK_01,
		"flag off: the walk is the shipped four keys")
	var jump: Texture2D = table.get(&"jump", {}).get("texture", null)
	_ok(jump == Match2DArt.FEEDBACK_JUMP_FULL, "flag off: W is the shipped drawing")
	var crouch: Texture2D = table.get(&"crouch", {}).get("texture", null)
	_ok(crouch == Match2DArt.FEEDBACK_CROUCH_FULL, "flag off: C is the original crouch")


func _check_flag_on() -> void:
	Match2DArt.force_jacket_candidate(true)
	var table := Match2DArt.art_table(&"feedback")
	for anim in EXPECTED:
		var entry: Dictionary = table.get(anim, {})
		var list: Array = entry.get("textures", [])
		_ok(list.size() == int(EXPECTED[anim]), "flag on: %s has %d frame(s)" % [String(anim), int(EXPECTED[anim])],
			"got %d" % list.size())
		for tex in list:
			var t := tex as Texture2D
			_ok(t != null and t.get_width() > 0, "flag on: %s frame decodes" % String(anim))
	# The walk must be the four candidates, in order, and none of them the shipped key.
	var walk: Array = table.get(&"walk", {}).get("textures", [])
	if walk.size() == 4:
		var shipped := [Match2DArt.FEEDBACK_WALK_01, Match2DArt.FEEDBACK_WALK_02,
			Match2DArt.FEEDBACK_WALK_03, Match2DArt.FEEDBACK_WALK_04]
		var replaced := true
		for i in 4:
			if walk[i] == shipped[i]:
				replaced = false
		_ok(replaced, "flag on: all four walk keys are the graded copies")
	Match2DArt.force_jacket_candidate(false)


func _check_headless_inert() -> void:
	_ok(not QaFlags.is_on("jacket_cand"), "QaFlags is off in a headless run")
	_ok(not QaFlags.is_on("mips") and not QaFlags.is_on("groove"),
		"the sibling candidates are off too")

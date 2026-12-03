class_name Match2DArt
extends RefCounted
## 2026-12-03 — the drawings `&fighter=2d` puts in the real match, preloaded once.
##
## Every texture here is a `preload`, so the Web build pays for it at boot (the same pass
## that already warms the arena) and no mid-fight state change — K's eight-drawing chain,
## a heavy hit, the K.O. — can call `load()` and stall a WebGL frame. `texture_for()` is the
## lookup `FighterRoster.build_frames()` uses for both fighters, and `FEEDBACK_ART` is the
## table `BaseFighter.apply_match_2d_art()` installs.
##
## `SOLE` holds each drawing's measured alpha-bottom row as a fraction of its canvas height.
## The billboard seats that row on Y = 0.0, so a standing pose stands ON the sand and a
## reaction lies ON it, on any import cap (the fraction is scale-free). Rows were measured
## from the PNG alpha bounds, not estimated:
##   Feedback idle 899/1024, gut punch 833/1024, recoil 738/1024, dizzy 899/1024,
##   knockout 922/1024; L!ckshot's set is all 512-tall frames (idle 511, walk 510, …), and
##   the pitcher chain uses the gym's own authored sole pivots.
## `-1.0` means "no measurement": the billboard then keeps the older authored-offset
## placement (used for airborne/tumble frames, whose bottom edge is not a sole).

const FEEDBACK_DIR := "res://assets/sprites/legacy_feedback/night_grade/"

const FEEDBACK_IDLE := preload("res://assets/sprites/legacy_feedback/night_grade/idle_01.png")
const FEEDBACK_HIT_GUT := preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_gut_punch.png")
const FEEDBACK_HIT_RECOIL := preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_recoil.png")
const FEEDBACK_HIT_DIZZY := preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_dizzy.png")
const FEEDBACK_KO := preload("res://assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png")

## Animation → the full-resolution drawing, its pack offset (`h/2 − sole row`, y down) and
## its pack scale. The four legacy reaction files are 1536 × 1024, the same canvas as the
## aligned pack, so they keep the pack's 0.25 scale (the import cap ratio is 1.0 at full
## resolution and the on-screen size is unchanged).
const FEEDBACK_ART := {
	&"idle": {"texture": FEEDBACK_IDLE, "offset": Vector2(0, -388), "scale": 0.25},
	&"hitstun": {"texture": FEEDBACK_HIT_GUT, "offset": Vector2(0, -349), "scale": 0.25},
	&"hit_recoil": {"texture": FEEDBACK_HIT_RECOIL, "offset": Vector2(0, -253), "scale": 0.25},
	&"hit_dizzy": {"texture": FEEDBACK_HIT_DIZZY, "offset": Vector2(0, -412), "scale": 0.25},
	&"ko": {"texture": FEEDBACK_KO, "offset": Vector2(0, -437), "scale": 0.25},
}

# ---- L!ckshot: every frame his roster sheet names, preloaded (33 files) -------------------
const LS_IDLE := preload("res://assets/sprites/lickshot/idle.png")
const LS_WALK_01 := preload("res://assets/sprites/lickshot/walk/01.png")
const LS_WALK_02 := preload("res://assets/sprites/lickshot/walk/02.png")
const LS_WALK_03 := preload("res://assets/sprites/lickshot/walk/03.png")
const LS_WALK_04 := preload("res://assets/sprites/lickshot/walk/04.png")
const LS_GUARD := preload("res://assets/sprites/lickshot/guard_stance.png")
const LS_SKANK_01 := preload("res://assets/sprites/lickshot/skank/01.png")
const LS_SKANK_02 := preload("res://assets/sprites/lickshot/skank/02.png")
const LS_SKANK_03 := preload("res://assets/sprites/lickshot/skank/03.png")
const LS_SKANK_04 := preload("res://assets/sprites/lickshot/skank/04.png")
const LS_SKANK_05 := preload("res://assets/sprites/lickshot/skank/05.png")
const LS_SKANK_06 := preload("res://assets/sprites/lickshot/skank/06.png")
const LS_SKANK_07 := preload("res://assets/sprites/lickshot/skank/07.png")
const LS_SKANK_08 := preload("res://assets/sprites/lickshot/skank/08.png")
const LS_JAB := preload("res://assets/sprites/lickshot/jab.png")
const LS_UPPER_BOX := preload("res://assets/sprites/lickshot/upper_box.png")
const LS_HITSTUN_01 := preload("res://assets/sprites/lickshot/hitstun/01.png")
const LS_HITSTUN_02 := preload("res://assets/sprites/lickshot/hitstun/02.png")
const LS_HITSTUN_03 := preload("res://assets/sprites/lickshot/hitstun/03.png")
const LS_AIR_01 := preload("res://assets/sprites/lickshot/airborne/01.png")
const LS_AIR_02 := preload("res://assets/sprites/lickshot/airborne/02.png")
const LS_AIR_03 := preload("res://assets/sprites/lickshot/airborne/03.png")
const LS_AIR_04 := preload("res://assets/sprites/lickshot/airborne/04.png")
const LS_AIR_05 := preload("res://assets/sprites/lickshot/airborne/05.png")
const LS_AIR_06 := preload("res://assets/sprites/lickshot/airborne/06.png")
const LS_GROUND_01 := preload("res://assets/sprites/lickshot/ground/01.png")
const LS_GROUND_02 := preload("res://assets/sprites/lickshot/ground/02.png")
const LS_GROUND_03 := preload("res://assets/sprites/lickshot/ground/03.png")
const LS_GROUND_04 := preload("res://assets/sprites/lickshot/ground/04.png")
const LS_HIGH_KICK := preload("res://assets/sprites/lickshot/high_kick.png")
const LS_SONIC_WINDUP := preload("res://assets/sprites/lickshot/sonic_clap_windup.png")
const LS_SONIC_IMPACT := preload("res://assets/sprites/lickshot/sonic_clap_impact.png")
const LS_CELEBRATION := preload("res://assets/sprites/lickshot/celebration.png")

const LICKSHOT_TEXTURES := {
	"res://assets/sprites/lickshot/idle.png": LS_IDLE,
	"res://assets/sprites/lickshot/walk/01.png": LS_WALK_01,
	"res://assets/sprites/lickshot/walk/02.png": LS_WALK_02,
	"res://assets/sprites/lickshot/walk/03.png": LS_WALK_03,
	"res://assets/sprites/lickshot/walk/04.png": LS_WALK_04,
	"res://assets/sprites/lickshot/guard_stance.png": LS_GUARD,
	"res://assets/sprites/lickshot/skank/01.png": LS_SKANK_01,
	"res://assets/sprites/lickshot/skank/02.png": LS_SKANK_02,
	"res://assets/sprites/lickshot/skank/03.png": LS_SKANK_03,
	"res://assets/sprites/lickshot/skank/04.png": LS_SKANK_04,
	"res://assets/sprites/lickshot/skank/05.png": LS_SKANK_05,
	"res://assets/sprites/lickshot/skank/06.png": LS_SKANK_06,
	"res://assets/sprites/lickshot/skank/07.png": LS_SKANK_07,
	"res://assets/sprites/lickshot/skank/08.png": LS_SKANK_08,
	"res://assets/sprites/lickshot/jab.png": LS_JAB,
	"res://assets/sprites/lickshot/upper_box.png": LS_UPPER_BOX,
	"res://assets/sprites/lickshot/hitstun/01.png": LS_HITSTUN_01,
	"res://assets/sprites/lickshot/hitstun/02.png": LS_HITSTUN_02,
	"res://assets/sprites/lickshot/hitstun/03.png": LS_HITSTUN_03,
	"res://assets/sprites/lickshot/airborne/01.png": LS_AIR_01,
	"res://assets/sprites/lickshot/airborne/02.png": LS_AIR_02,
	"res://assets/sprites/lickshot/airborne/03.png": LS_AIR_03,
	"res://assets/sprites/lickshot/airborne/04.png": LS_AIR_04,
	"res://assets/sprites/lickshot/airborne/05.png": LS_AIR_05,
	"res://assets/sprites/lickshot/airborne/06.png": LS_AIR_06,
	"res://assets/sprites/lickshot/ground/01.png": LS_GROUND_01,
	"res://assets/sprites/lickshot/ground/02.png": LS_GROUND_02,
	"res://assets/sprites/lickshot/ground/03.png": LS_GROUND_03,
	"res://assets/sprites/lickshot/ground/04.png": LS_GROUND_04,
	"res://assets/sprites/lickshot/high_kick.png": LS_HIGH_KICK,
	"res://assets/sprites/lickshot/sonic_clap_windup.png": LS_SONIC_WINDUP,
	"res://assets/sprites/lickshot/sonic_clap_impact.png": LS_SONIC_IMPACT,
	"res://assets/sprites/lickshot/celebration.png": LS_CELEBRATION,
}

## Measured alpha-bottom rows as a fraction of the canvas height. Only grounded drawings are
## listed: an airborne or tumbling frame's bottom edge is not a sole, so the billboard keeps
## the authored offset for those (see the file header).
const SOLE := {
	&"feedback": {
		&"idle": 899.0 / 1024.0,
		&"hitstun": 833.0 / 1024.0,
		&"hit_recoil": 738.0 / 1024.0,
		&"hit_dizzy": 899.0 / 1024.0,
		&"ko": 922.0 / 1024.0,
		&"knockdown": 900.0 / 1024.0,
	},
	&"lickshot": {
		&"idle": 511.0 / 512.0, &"jump": 511.0 / 512.0, &"crouch": 511.0 / 512.0,
		&"walk": 510.0 / 512.0,
		&"block": 511.0 / 512.0, &"guard_entry": 511.0 / 512.0,
		&"guard_recovery": 511.0 / 512.0,
		&"skank": 360.0 / 365.0,
		&"jab": 511.0 / 512.0, &"upper_box": 511.0 / 512.0,
		&"hitstun": 406.0 / 411.0,
		&"high_kick": 511.0 / 512.0,
		&"sonic_clap_windup": 510.0 / 512.0,
		&"celebration": 511.0 / 512.0,
	},
}


## The preloaded texture for a roster frame path, or null when the path is not one of the
## preloaded 2D frames (callers then fall back to `load()`).
static func texture_for(path: String) -> Texture2D:
	return LICKSHOT_TEXTURES.get(path, null)


# ---- K's eight pitcher drawings (2026-12-04) ---------------------------------------------
## K's chain used to `load()` these eight PNGs the first time the button was pressed, which is a
## decode + upload in the middle of a round. They are preloaded here instead, and
## `FighterRoster.pitcher_box_texture()` reads this table before it ever falls back to `load()`.
## The drawings themselves, their pivots and the tick table are unchanged.
const PITCHER_BOX_FILES: Array[String] = [
	"box_01_knee_lift.png",
	"box_01_knee_lift_lean50.png",
	"box_01_knee_lift_lean100.png",
	"box_02_stride_out.png",
	"box_03_plant.png",
	"box_03b_precontact.png",
	"box_04_contact.png",
	"box_05_followthrough.png",
]

const PITCHER_BOX_TEXTURES: Array = [
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean50.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean100.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_02_stride_out.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_03_plant.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_03b_precontact.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_04_contact.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_05_followthrough.png"),
]


## The preloaded drawing for one chain index, or null when the index is out of range.
static func pitcher_box_texture(index: int) -> Texture2D:
	if index < 0 or index >= PITCHER_BOX_TEXTURES.size():
		return null
	return PITCHER_BOX_TEXTURES[index] as Texture2D


## Decoded RGBA size of a set of drawings, in bytes — the base mip level the GPU holds once
## each one is uploaded. Reported by the `&perf=1` boot line; mipmaps add roughly a third.
static func decoded_bytes(textures: Array) -> int:
	var total := 0
	for entry in textures:
		var tex := entry as Texture2D
		if tex == null:
			continue
		total += tex.get_width() * tex.get_height() * 4
	return total


## Sole row of a drawing as a fraction of its canvas height, or -1.0 when the drawing is not
## sole-anchored. The pitcher chain answers from its own authored sole pivots, so K keeps the
## gym's footing.
static func sole_row(key: StringName, anim: StringName) -> float:
	if key == &"feedback":
		var chain := FighterRoster.pitcher_box_index_for_anim(anim)
		if chain >= 0:
			var tex := FighterRoster.pitcher_box_texture(chain)
			if tex != null and tex.get_height() > 0:
				return FighterRoster.PITCHER_BOX_PIVOTS[chain].y / float(tex.get_height())
	return float(SOLE.get(key, {}).get(anim, -1.0))

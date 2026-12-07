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
## PART XVI B (2026-12-04) — the body height, in the standing drawing's own pixels, that the
## 2D match measures 1.542 m against. Every Feedback drawing is then drawn at ONE pixel scale
## (1.542 m per this many source pixels, corrected for the import cap), so a crouch stays a
## crouch instead of being re-fitted to the standing height, and every pose keeps its own
## drawn proportions. Measured from `idle_01.png`'s alpha box at the billboard's 0.22 scissor
## threshold: rows 410..903 of 1024 = 493 px, of which 488 px are solid enough to draw.
const STANDING_BODY_PX := {&"feedback": 488.0}

## Which animations take that one standing pixel scale. The neutral, movement and guard poses
## do; the attack and taunt poses keep the per-animation scale they were authored with, so J,
## K, L, I and the skank are byte-for-byte the size they are today. Before this table the
## guard frames were re-fitted to 1.542 m as if they were idle (1.556 m and 1.439 m for the
## entry and the brace) and the crouch borrowed the idle canvas' scale.
const STANDING_BASIS_ANIMS: Array[StringName] = [
	&"idle", &"walk", &"crouch", &"jump",
	&"guard_entry", &"block", &"guard_recovery",
]


## True when this animation must be drawn at the fighter's one standing pixel scale.
static func uses_standing_basis(anim: StringName) -> bool:
	return anim in STANDING_BASIS_ANIMS


## The standing body in that fighter's own pixels, or 0.0 when the fighter has no 2D table
## (the billboard then keeps the older per-animation scale).
static func standing_body_px(key: StringName) -> float:
	return float(STANDING_BODY_PX.get(key, 0.0))


const SOLE := {
	&"feedback": {
		&"idle": 899.0 / 1024.0,
		&"hitstun": 833.0 / 1024.0,
		&"hit_recoil": 738.0 / 1024.0,
		&"hit_dizzy": 899.0 / 1024.0,
		&"ko": 922.0 / 1024.0,
		&"knockdown": 900.0 / 1024.0,
		# PART XVI B2/B3/B4 — measured from each drawing's alpha box (threshold 0.22), so the
		# drawn sole sits on the sand for C, S, W and the walk instead of trusting an authored
		# centre that was written for the 2D camera. `jump` is the airborne pose: anchoring its
		# own sole row is what keeps the take-off on the ground and the arc above it, rather than
		# 139 px under the sand as the old centre-offset placement did.
		&"walk": 573.0 / 620.0,
		&"crouch": 901.0 / 1024.0,
		&"guard_entry": 491.0 / 512.0,
		&"block": 492.0 / 512.0,
		&"guard_recovery": 491.0 / 512.0,
		&"sparta_startup": 491.0 / 512.0,
		&"sparta_active": 490.0 / 512.0,
		&"sparta_recovery": 488.0 / 512.0,
		&"skank": 495.0 / 512.0,
		&"open_slap": 512.0 / 512.0,
		&"clarks_kick": 512.0 / 512.0,
		&"sky_fist": 512.0 / 512.0,
		&"lean_back": 512.0 / 512.0,
		&"palm_shove": 509.0 / 512.0,
		&"jump": 853.0 / 1024.0,
		&"launched": 741.0 / 1024.0,
		&"tumble": 913.0 / 1024.0,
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
## PART W (2026-12-07): the playable K's drawings, in `FighterRoster` order. Index N here MUST be
## drawing N there, or `pitcher_box_texture(N)` would hand the chain the wrong PNG while the pivots
## and figure still belong to the intended drawing. `box_03b_precontact.png` is deliberately not
## preloaded: it is out of the match's K (the plant holds its beat) and stays for the drill.
const PITCHER_BOX_FILES: Array[String] = [
	"box_01_knee_lift.png",
	"box_01_knee_lift_lean50.png",
	"box_01_knee_lift_lean100.png",
	"box_02_stride_out.png",
	"box_03_plant.png",
	"box_04_contact.png",
	"box_05_followthrough.png",
]

const PITCHER_BOX_TEXTURES: Array = [
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean50.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean100.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_02_stride_out.png"),
	preload("res://assets/sprites/legacy_feedback/night_grade/box_03_plant.png"),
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

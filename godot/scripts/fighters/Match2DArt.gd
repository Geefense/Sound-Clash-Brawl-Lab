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

## PART XVIII P1 — Feedback's APPROVED forward walk cycle, four keys from `legacy_feedback/`
## (460x620 each). Before this the real match walked on the `walk-four-keys/poses` study at
## 379x512, which was never the approved walking art and was also seated by a sole row
## measured on a different canvas. These four are the owner's walk: contact A, pass A,
## contact B, pass B. Every key draws a 460 px body, so at the locked 488 px/m each is
## 1.45 m tall — the same scale as his idle, with the measured sole row 572/620 seating it.
const FEEDBACK_WALK_01 := preload("res://assets/sprites/legacy_feedback/walk_01_contact_a.png")
const FEEDBACK_WALK_02 := preload("res://assets/sprites/legacy_feedback/walk_02_pass_a.png")
const FEEDBACK_WALK_03 := preload("res://assets/sprites/legacy_feedback/walk_03_contact_b.png")
const FEEDBACK_WALK_04 := preload("res://assets/sprites/legacy_feedback/walk_04_pass_b.png")

## Animation → the drawing, its pack offset (`h/2 − sole row`, y down) and its pack scale.
## `source_max` is the drawing's AUTHORED longest side (1536), never the imported texture's
## size: PART XVII P1 imports these five at `size_limit=768` to halve their decoded memory, and
## the offset/scale compensation has to keep describing the drawing, not the import, or a
## downscaled frame would be drawn at half its on-screen size.
const FEEDBACK_ART := {
	&"idle": {"texture": FEEDBACK_IDLE, "offset": Vector2(0, -388), "scale": 0.25,
		"source_max": 1536.0},
	# PART XVIII P1: the approved walk, all four keys, on the roster's uneven 1.3/0.75/1.3/0.75
	# timing (re-applied after the frames are installed, or every key would play at 1.0).
	&"walk": {"textures": [FEEDBACK_WALK_01, FEEDBACK_WALK_02, FEEDBACK_WALK_03, FEEDBACK_WALK_04],
		"source_max": 620.0},
	&"hitstun": {"texture": FEEDBACK_HIT_GUT, "offset": Vector2(0, -349), "scale": 0.25,
		"source_max": 1536.0},
	&"hit_recoil": {"texture": FEEDBACK_HIT_RECOIL, "offset": Vector2(0, -253), "scale": 0.25,
		"source_max": 1536.0},
	&"hit_dizzy": {"texture": FEEDBACK_HIT_DIZZY, "offset": Vector2(0, -412), "scale": 0.25,
		"source_max": 1536.0},
	&"ko": {"texture": FEEDBACK_KO, "offset": Vector2(0, -437), "scale": 0.25,
		"source_max": 1536.0},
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
## PART XVIII P3 — L!ckshot's staged hit reactions. `hitstun_recoil.png` was in the repository
## but wired into nothing, and `hit_dizzy.png` did not exist at all: it is the owner's
## `09_head-back-recoil` drawing, keyed off its white background and seated at 511 px so it is
## the same 1.542 m adult as every other frame of his sheet.
const LS_HIT_RECOIL := preload("res://assets/sprites/lickshot/hitstun_recoil.png")
const LS_HIT_DIZZY := preload("res://assets/sprites/lickshot/hit_dizzy.png")

## PART XVIII P3 — the reactions `BaseFighter._match_2d_reaction()` asks for. Before this the
## install only ever ran for Feedback, so L!ckshot's heavy hits and guard-crush falls fell back
## to his one generic `hitstun` loop; these two entries are his heavy recoil and his dizzy/
## guard-crush drawing, and `hitstun` stays the roster's own three-frame light-hit sequence.
const LICKSHOT_ART := {
	&"hit_recoil": {"texture": LS_HIT_RECOIL, "source_max": 512.0},
	&"hit_dizzy": {"texture": LS_HIT_DIZZY, "source_max": 511.0},
}


## The 2D-match art table for a fighter: what `BaseFighter.apply_match_2d_art()` installs, and
## the only two keys the 2D match draws. An empty table means "keep the roster's own sheet".
static func art_table(key: StringName) -> Dictionary:
	if key == &"feedback":
		return FEEDBACK_ART
	if key == &"lickshot":
		return LICKSHOT_ART
	return {}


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
	# PART XVIII P3: the staged reactions are preloads too, and this map is what the suite's
	# "every L!ckshot frame is statically preloaded" check reads.
	"res://assets/sprites/lickshot/hitstun_recoil.png": LS_HIT_RECOIL,
	"res://assets/sprites/lickshot/hit_dizzy.png": LS_HIT_DIZZY,
}

## Measured alpha-bottom rows as a fraction of the canvas height. Only grounded drawings are
## listed: an airborne or tumbling frame's bottom edge is not a sole, so the billboard keeps
## the authored offset for those (see the file header).
## PART XVII P2 (2026-12-04) — ONE locked pixel scale per fighter, and it is the only size
## rule the 2D match has. It used to re-fit every animation to 1.542 m from that animation's
## own body height (`FighterRoster.pitcher_box_figure_for_anim()` for K, the authored
## `_anim_base_scale` for everything else), so any pose shorter than the standing drawing was
## blown up until it was 1.542 m tall: the K pre-contact ballooned, C looked as tall as idle
## and the KO — a body lying flat — was stretched to a standing man's height.
##
## Now metres-per-pixel is measured ONCE, from the standing drawing, and every drawing is
## drawn at it. A shorter pose stays shorter; a body on the sand keeps its real length.
##   Feedback: `idle_01.png` draws a 488 px body (alpha box rows 410..903, threshold 0.22);
##             the 3D body on this arena measures 1.542 m, so 488 px = 1.542 m.
##   L!ckshot: his `idle.png` draws a 511 px body for the same 1.542 m adult figure.
const LOCKED_PX_PER_M := {
	&"feedback": 488.0 / 1.542,
	&"lickshot": 511.0 / 1.542,
}

## Sheet zoom, for the sheets that were EXPORTED at a different pixel density than the
## standing one. This is a property of the export — canvas pixels per metre, constant for
## every frame of that sheet — and never a per-pose fit. Each number is that sheet's own
## upright figure measured against the standing one:
##   Feedback's 1024x1536 pitcher family draws the knee lift 1204 px tall, 2.467x the density
##     of the 1536x1024 sheet the contact and follow-through live on;
##   L!ckshot's skank sheet fits the whole body in 357 px, his hit-stun/recoil sheet in 403 px,
##     and the ground sheet he lies on needs ~172 px per metre (a lying body 258 px long over
##     the 1.50 m it measures on the sand) — the sheet that made his KO read as a toy.
const SHEET_ZOOM := {
	&"feedback": {
		&"box_chain_0": 1204.0 / 488.0,
		&"box_chain_1": 1204.0 / 488.0,
		&"box_chain_2": 1204.0 / 488.0,
		&"box_chain_3": 1156.0 / 488.0,
		&"box_chain_4": 1182.0 / 488.0,
	},
	&"lickshot": {
		&"skank": 357.0 / 511.0,
		&"hitstun": 403.0 / 511.0,
		&"launched": 403.0 / 511.0,
		&"tumble": 403.0 / 511.0,
		&"knockdown": 172.0 / (511.0 / 1.542),
		&"ko": 172.0 / (511.0 / 1.542),
	},
}


## The locked pixel scale for a fighter's drawing, in that drawing's own native pixels.
## 0.0 when the fighter has no 2D table (the billboard then keeps the older per-animation
## scale, which is what the kid's placeholder art still uses).
static func px_per_metre(key: StringName, anim: StringName) -> float:
	var base := float(LOCKED_PX_PER_M.get(key, 0.0))
	if base <= 0.0:
		return 0.0
	var zoom: float = float(SHEET_ZOOM.get(key, {}).get(anim, 1.0))
	return base * zoom


## Metres per DECODED pixel of one drawing: the locked scale corrected for the import cap, so
## a texture the importer shrank has the same metres covering proportionally fewer pixels.
## K's eight drawings are exported at full resolution by contract and their canvases have
## different longest sides, so their own decoded size is taken as the native size.
static func metres_per_px(key: StringName, anim: StringName, tex: Texture2D,
		source_max: float) -> float:
	var px_per_m := px_per_metre(key, anim)
	if px_per_m <= 0.0 or tex == null:
		return 0.0
	var decoded := float(maxi(tex.get_width(), tex.get_height()))
	if decoded <= 0.0:
		return 1.0 / px_per_m
	var native := source_max
	if native <= 0.0 or FighterRoster.pitcher_box_index_for_anim(anim) >= 0:
		native = decoded
	return native / (px_per_m * decoded)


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


## PART XVII P2: the sole row for a drawing that is NOT in the `SOLE` table — a grab, a K.O.
## that reuses a ground frame, a tumble — measured from the texture's own alpha and cached per
## texture instance. The table above is still the first answer; this exists because the locked
## pixel scale replaced the per-animation scale that those drawings' authored offsets were
## calibrated against, and an unlisted drawing that kept its authored offset now floats (a
## grab reach and L!ckshot's K.O. both hung more than a metre in the air). The measurement is
## paid once per drawing by `FighterBillboard3D.warm_drawings()` behind LOADING, or lazily on
## the first frame that drawing is shown.
const SOLE_ALPHA := 0.22
static var _sole_cache: Dictionary = {}


static func sole_row_for(key: StringName, anim: StringName, tex: Texture2D) -> float:
	var known := sole_row(key, anim)
	if known > 0.0 or tex == null:
		return known
	var id := tex.get_instance_id()
	if _sole_cache.has(id):
		return float(_sole_cache[id])
	var h := tex.get_height()
	var img := tex.get_image()
	var row := -1.0
	if img != null and h > 0:
		var w := img.get_width()
		var y := img.get_height() - 1
		while y >= 0 and row < 0.0:
			var x := 0
			while x < w:
				if img.get_pixel(x, y).a >= SOLE_ALPHA:
					row = float(y) / float(h)
					break
				x += 2
			y -= 1
	_sole_cache[id] = row
	return row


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

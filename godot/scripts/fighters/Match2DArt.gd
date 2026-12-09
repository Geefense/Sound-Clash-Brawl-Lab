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

# ---- PART XXXVII candidate: `&mips=1`, mipmapped copies of the drawings the match binds -------
## The billboard's material has always asked for `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, but every
## fighter PNG imports with `mipmaps/generate=false`, so the sampler only ever had one level.
## At the real drawing scale that is 1.42x minification at a 1366-wide canvas and 1.0x at 1920,
## i.e. the Chromebook's idle is the one that has to be minified and has no second level to
## read. This candidate builds that missing level at runtime, per texture, the first time the
## billboard binds it, and hands the sampler a copy whose BASE DIMENSIONS ARE UNCHANGED — so
## `metres_per_px()`, the sole rows, the pivot and the on-screen body do not move at all.
##
## It is OFF in every normal run (`&mips=1` only, `QaFlags.is_on`), and the import files are
## untouched: adopting this for real is an import change (`mipmaps/generate=true` on the two
## sprite folders), which the owner has to approve after the Chromebook eye test.
##
## Alpha: the material cuts at scissor 0.22, and box-filtered RGBA mips pull colour toward
## transparent black at the silhouette. The import already runs `process/fix_alpha_border=true`,
## so the RGB under transparent texels was bled from the body before this ever sees it; the
## fringe measurement in `qa/p37-render/NOTES.md` checks the result instead of assuming it.
static var mips_candidate := false
static var _mips_resolved := false
static var _mip_cache: Dictionary = {}
static var _mip_base_bytes := 0
static var _mip_extra_bytes := 0
static var _mip_build_ms := 0.0


## The `&mips=1` state, read once from the page. Headless has no page, so this is false unless
## `set_mips_for_test()` forced it.
static func mips_on() -> bool:
	if not _mips_resolved:
		_mips_resolved = true
		mips_candidate = QaFlags.is_on("mips")
	return mips_candidate


## Tool-only switch: the headless check has no browser query, so it sets the state directly.
static func set_mips_for_test(on: bool) -> void:
	_mips_resolved = true
	mips_candidate = on


## The texture the billboard should draw for `tex`: `tex` itself in a normal run, or its
## mipmapped copy (cached per source texture) when the candidate is on. Base size is preserved,
## which is what keeps every layout number identical.
static func mip_texture(tex: Texture2D) -> Texture2D:
	if tex == null or not mips_on():
		return tex
	var id := tex.get_instance_id()
	if _mip_cache.has(id):
		return _mip_cache[id] as Texture2D
	var img := tex.get_image()
	if img == null:
		return tex
	var base := img.get_width() * img.get_height() * 4
	var started := Time.get_ticks_usec()
	img = img.duplicate() as Image
	img.generate_mipmaps()
	var out := ImageTexture.create_from_image(img)
	_mip_build_ms += float(Time.get_ticks_usec() - started) / 1000.0
	_mip_base_bytes += base
	# Every level after the base, at 4 bytes per texel (uncompressed RGBA8).
	var extra := 0
	var w := img.get_width()
	var h := img.get_height()
	while w > 1 or h > 1:
		w = maxi(1, w >> 1)
		h = maxi(1, h >> 1)
		extra += w * h * 4
	_mip_extra_bytes += extra
	_mip_cache[id] = out
	return out


## What the candidate has built so far, for the check tool and the notes.
static func mip_stats() -> Dictionary:
	return {
		"on": mips_on(),
		"textures": _mip_cache.size(),
		"base_bytes": _mip_base_bytes,
		"mip_bytes": _mip_extra_bytes,
		"build_ms": snappedf(_mip_build_ms, 0.01),
	}


## Drop every copy, so a tool can measure the flag-off and flag-on runs from a clean state.
static func forget_mips() -> void:
	_mip_cache.clear()
	_mip_base_bytes = 0
	_mip_extra_bytes = 0
	_mip_build_ms = 0.0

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
## PART XX P2 (2026-12-05) — W (jump) and C (crouch) at FULL resolution.
##
## Both poses were drawn on the 1536x1024 aligned canvas, but that folder imports at
## `process/size_limit=512`, so the match was drawing a 512 px decode: the crouch landed on
## 130 thresholded pixels (~1.23 m of body out of a 341-tall decode) and W on 158. Nothing was
## mis-sized — the metres were right — but a 3x-downscaled decode of a 1536 px drawing is the
## blurriest art in the match. These two files are the SAME drawings alpha-cropped to their
## bounds + 8 native px of margin, at their authored density (0 differing pixels against the
## source when pasted back), so they carry 3x the decoded detail at exactly the same metres.
##
## The crop is symmetric about the source canvas' centre column, which is why `offset.x` is
## untouched: the drawing's own pivot column maps to the same screen x it always did, and
## `SOLE` moves the anchor to the crop's own alpha-bottom row.
const FEEDBACK_CROUCH_FULL := preload("res://assets/sprites/feedback/aligned-crisp/07_crouch_full.png")
## PART XXXIV (2026-12-08) — `&crouch_cand=1`: the TIGHTER CROUCH CANDIDATE, and nothing else.
## Same canvas 572x411, same drawing density, same alpha-bottom row 400 / `SOLE` 402-of-411 and the
## same `NATIVE` 572 as the shipped drawing, because the candidate is that drawing's own pixels
## moved horizontally (see `qa/p34-crouch/NOTES.md`): the stance comes in, the torso, head, hat,
## arm, mic and cable top are byte-identical, and the shoes are rigid. Behind the flag the match
## reads exactly as it does at 062d3d0; it is NOT adopted and is kept out of every normal run
## until the owner reviews it.
const FEEDBACK_CROUCH_CANDIDATE := preload("res://assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png")
const FEEDBACK_JUMP_FULL := preload("res://assets/sprites/feedback/aligned-crisp/10_fire_airborne_full.png")

const FEEDBACK_WALK_01 := preload("res://assets/sprites/legacy_feedback/walk_01_contact_a_df.png")
const FEEDBACK_WALK_02 := preload("res://assets/sprites/legacy_feedback/walk_02_pass_a_df.png")
const FEEDBACK_WALK_03 := preload("res://assets/sprites/legacy_feedback/walk_03_contact_b_df.png")
const FEEDBACK_WALK_04 := preload("res://assets/sprites/legacy_feedback/walk_04_pass_b_df.png")

## Animation → the drawing, its pack offset (`h/2 − sole row`, y down) and its pack scale.
## The drawing's AUTHORED longest side is NOT here: it lives in `NATIVE`, one table for every
## drawing either fighter can show (PART XIX). PART XVII P1 imports the legacy reactions at
## `size_limit=768` to halve their decoded memory, and the offset/scale compensation has to
## keep describing the drawing, not the import, or a downscaled frame would be drawn at half
## its on-screen size.
const FEEDBACK_ART := {
	&"idle": {"texture": FEEDBACK_IDLE, "offset": Vector2(0, -388), "scale": 0.25},
	# PART XX P2: W and C on their full-resolution crops (see the preloads above). No offset or
	# scale: the crop is pivot-preserving and the billboard seats the measured sole row.
	&"crouch": {"texture": FEEDBACK_CROUCH_FULL},
	&"jump": {"texture": FEEDBACK_JUMP_FULL},
	# PART XVIII P1: the approved walk, all four keys, on the roster's uneven 1.3/0.75/1.3/0.75
	# timing (re-applied after the frames are installed, or every key would play at 1.0).
	&"walk": {"textures": [FEEDBACK_WALK_01, FEEDBACK_WALK_02, FEEDBACK_WALK_03, FEEDBACK_WALK_04]},
	&"hitstun": {"texture": FEEDBACK_HIT_GUT, "offset": Vector2(0, -349), "scale": 0.25},
	&"hit_recoil": {"texture": FEEDBACK_HIT_RECOIL, "offset": Vector2(0, -253), "scale": 0.25},
	&"hit_dizzy": {"texture": FEEDBACK_HIT_DIZZY, "offset": Vector2(0, -412), "scale": 0.25},
	&"ko": {"texture": FEEDBACK_KO, "offset": Vector2(0, -437), "scale": 0.25},
}

# ---- L!ckshot: every frame his roster sheet names, preloaded (33 files) -------------------
## PART XX P5 (2026-12-05) — the approved fighting idle is now the owner's
## `11_arms-open_celebration` stance (`idle_celebration_stance.png`), keyed off its white paper,
## alpha-cropped with an 8 px margin and scaled onto his 512 px / 1.557 m standing basis. The old
## `idle.png` drawing is untouched and still backs `jump` and `crouch`, which have no art of
## their own, so both paths stay preloaded.
const LS_IDLE := preload("res://assets/sprites/lickshot/idle_df.png")
const LS_IDLE_STANCE := preload("res://assets/sprites/lickshot/idle_celebration_stance_df.png")
const LS_WALK_01 := preload("res://assets/sprites/lickshot/walk/01.png")
const LS_WALK_02 := preload("res://assets/sprites/lickshot/walk/02.png")
const LS_WALK_03 := preload("res://assets/sprites/lickshot/walk/03_df.png")
const LS_WALK_04 := preload("res://assets/sprites/lickshot/walk/04_df.png")
const LS_GUARD := preload("res://assets/sprites/lickshot/guard_stance.png")
const LS_SKANK_01 := preload("res://assets/sprites/lickshot/skank/01_df.png")
const LS_SKANK_02 := preload("res://assets/sprites/lickshot/skank/02_df.png")
const LS_SKANK_03 := preload("res://assets/sprites/lickshot/skank/03_df.png")
const LS_SKANK_04 := preload("res://assets/sprites/lickshot/skank/04_df.png")
const LS_SKANK_05 := preload("res://assets/sprites/lickshot/skank/05_df.png")
const LS_SKANK_06 := preload("res://assets/sprites/lickshot/skank/06_df.png")
const LS_SKANK_07 := preload("res://assets/sprites/lickshot/skank/07_df.png")
const LS_SKANK_08 := preload("res://assets/sprites/lickshot/skank/08_df.png")
const LS_JAB := preload("res://assets/sprites/lickshot/jab_df.png")
const LS_UPPER_BOX := preload("res://assets/sprites/lickshot/upper_box_df.png")
const LS_HITSTUN_01 := preload("res://assets/sprites/lickshot/hitstun/01_df.png")
const LS_HITSTUN_02 := preload("res://assets/sprites/lickshot/hitstun/02_df.png")
const LS_HITSTUN_03 := preload("res://assets/sprites/lickshot/hitstun/03_df.png")
const LS_AIR_01 := preload("res://assets/sprites/lickshot/airborne/01_df.png")
const LS_AIR_02 := preload("res://assets/sprites/lickshot/airborne/02_df.png")
const LS_AIR_03 := preload("res://assets/sprites/lickshot/airborne/03_df.png")
const LS_AIR_04 := preload("res://assets/sprites/lickshot/airborne/04_df.png")
const LS_AIR_05 := preload("res://assets/sprites/lickshot/airborne/05_df.png")
const LS_AIR_06 := preload("res://assets/sprites/lickshot/airborne/06_df.png")
const LS_GROUND_01 := preload("res://assets/sprites/lickshot/ground/01_df.png")
const LS_GROUND_02 := preload("res://assets/sprites/lickshot/ground/02_df.png")
const LS_GROUND_03 := preload("res://assets/sprites/lickshot/ground/03_df.png")
const LS_GROUND_04 := preload("res://assets/sprites/lickshot/ground/04_df.png")
const LS_HIGH_KICK := preload("res://assets/sprites/lickshot/high_kick.png")
const LS_SONIC_WINDUP := preload("res://assets/sprites/lickshot/sonic_clap_windup.png")
const LS_SONIC_IMPACT := preload("res://assets/sprites/lickshot/sonic_clap_impact.png")
const LS_CELEBRATION := preload("res://assets/sprites/lickshot/celebration_df.png")
## PART XVIII P3 — L!ckshot's staged hit reactions. `hitstun_recoil.png` was in the repository
## but wired into nothing, and `hit_dizzy.png` did not exist at all: it is the owner's
## `09_head-back-recoil` drawing, keyed off its white background and seated at 511 px so it is
## the same 1.542 m adult as every other frame of his sheet.
const LS_HIT_RECOIL := preload("res://assets/sprites/lickshot/hitstun_recoil_df.png")
const LS_HIT_DIZZY := preload("res://assets/sprites/lickshot/hit_dizzy_df.png")

## PART XVIII P3 — the reactions `BaseFighter._match_2d_reaction()` asks for. Before this the
## install only ever ran for Feedback, so L!ckshot's heavy hits and guard-crush falls fell back
## to his one generic `hitstun` loop; these two entries are his heavy recoil and his dizzy/
## guard-crush drawing, and `hitstun` stays the roster's own three-frame light-hit sequence.
const LICKSHOT_ART := {
	&"hit_recoil": {"texture": LS_HIT_RECOIL},
	&"hit_dizzy": {"texture": LS_HIT_DIZZY},
}


## PART XXI P2 (2026-12-05) — WHICH WAY EACH DRAWING WAS PAINTED.
##
## The two packs were illustrated with the REACTION poses turned the other way from the neutral
## ones: Feedback's idle, walk, guard, K chain and attacks are drawn facing +X, while his
## `16_gut_punch` (hitstun), `03_c_recoil`/`hit_recoil`, `05_dizzy_bogle` and the C-tumble are
## drawn facing −X; L!ckshot is the same story one step further — his hit-stun, heavy recoil,
## dizzy, airborne and ground rows are all painted facing −X under a +X idle. Mirroring on
## `facing` alone (which is all the match did before this commit) therefore drew a struck
## fighter with his back to the opponent: the reaction pose pointed the OPPOSITE way from the
## idle it replaced, and the turn that `facing` asked for doubled that error rather than fixing
## it. That is the owner's "backward hit reactions".
##
## `+1` (the default, so only the exceptions are listed) means the drawing is authored facing +X;
## `-1` means it is authored facing −X. `mirrored_for()` composes this with the fighter's own
## facing: the drawing is mirrored exactly when the two disagree, so the painted figure always
## points the way the fighter faces — which is at his opponent — in every state.
##
## Orientation was read off the drawings themselves (hat brim / face profile / leading arm) and
## is what `tools/facing_audit.gd`'s 2D section asserts, state by state, for both fighters on
## both sides. Nothing here is a hitbox, hurtbox, timing or damage value.
## Every drawing a reaction state can show is listed, including the ones that face +X like the
## idle, so `tools/facing_audit.gd` can refuse a new reaction drawing that was never classified.
const AUTHORED_FACING := {
	&"feedback": {
		&"hitstun": -1.0,        # 16_gut_punch: folded over, hat brim and face to −X
		&"hit_recoil": -1.0,     # the graded gut/heavy recoil, head thrown back to −X
		&"hit_dizzy": -1.0,      # 05_dizzy_bogle, guard-crush: staggered toward −X
		&"dizzy": -1.0,          # the TAUNT-state dizzy uses the same drawing
		&"launched": -1.0,       # 03_c_recoil: C-shaped launch, head to −X
		&"tumble": -1.0,         # 04_inverted_c, the same flight, painted the same way
		&"block": 1.0,           # mic-defence guard: brins, fists and stance all toward +X
		&"guard_entry": 1.0,
		&"guard_recovery": 1.0,
		&"knockdown": 1.0,       # 17_seated_landing: seated, head trailing toward +X
		&"ko": 1.0,              # 02_knockout: on his back, head toward +X
	},
	&"lickshot": {
		&"hitstun": -1.0,        # hitstun/01-03: head snapped back toward −X
		&"hit_recoil": -1.0,     # hitstun_recoil: head thrown back to −X
		&"hit_dizzy": -1.0,      # 09_head-back-recoil, painted the same way
		&"launched": -1.0,       # airborne/01-03: C-recoil, head to −X
		&"tumble": -1.0,
		&"knockdown": -1.0,      # ground/01-02: seated and then down, head to −X
		&"ko": -1.0,             # ground/03-04: prone, head to −X
		&"block": 1.0,           # guard_stance: brim, guard hand and chest toward +X
		&"guard_entry": 1.0,
		&"guard_recovery": 1.0,
	},
}


## The direction a drawing is painted toward: `+1` (+X, the same way the standing drawings face)
## or `-1`. A `_left` variant is the same drawing, so its suffix is trimmed before the lookup.
static func authored_facing(key: StringName, anim: StringName) -> float:
	var base := StringName(String(anim).trim_suffix("_left"))
	return float(AUTHORED_FACING.get(key, {}).get(base, 1.0))


## True when this drawing has to be mirrored to make it face `facing` (+1 = +X). Both the 2D
## sprite (`flip_h`) and the 3D billboard's UV mirror go through this one function, so the two
## presentations can never disagree about a pose's orientation.
static func mirrored_for(key: StringName, anim: StringName, facing: int) -> bool:
	return (facing < 0) != (authored_facing(key, anim) < 0.0)


## PART XXXIV: set once per boot by `TestArena` from `&crouch_cand=1`, read here so the candidate
## is installed by the same table pass that installs every other drawing. Never true by default.
static var crouch_candidate := false


# =========================================================================
# PART XXXVII (2026-12-09) — `&jacket_cand=1`: the jacket colour candidate, and nothing else.
# =========================================================================
## Feedback's jacket is drawn at a different hue and tone in every pose: the approved standing
## idle's fabric measures Lab (27.5, 34.7, 6.2), h 10°, while the walk keys sit at h 25° and the
## jump at h 35° — the same jacket reads orange in one pose and plum in the next. These copies
## are the SAME drawings with only their jacket pixels moved onto the idle's measured anchors
## (`tools/p37_jacket_grade.py`, evidence in `qa/p37-jacket/`): identical canvas, identical alpha,
## identical sole row, so `NATIVE`, `SOLE` and the locked px/m all still describe them.
##
## Every pixel outside the jacket mask is byte-identical to its source, and the drawings that
## were already night-graded (idle, KO, the K chain) are NOT here — they are the reference, and
## re-grading them would double-apply the grade.
##
## Loaded lazily, and only when the flag is on: a normal boot decodes none of these files and
## holds none of their ~33 MB of decoded RGBA. `&jacket_cand=1` pays that once, behind LOADING.
const JACKET_CAND_DIR := "res://assets/sprites/feedback/jacket-candidate-2026-12-09/"
const JACKET_CANDIDATE_FILES := {
	&"walk": ["walk__walk_01_contact_a.png", "walk__walk_02_pass_a.png",
		"walk__walk_03_contact_b.png", "walk__walk_04_pass_b.png"],
	&"open_slap": ["slap__03_open-palm-slap.png"],
	&"jump": ["jump__10_fire_airborne_full.png"],
	&"crouch": ["crouch__07_crouch_full.png"],
	&"guard_entry": ["guard__mic-defence_01.png", "guard__mic-defence_02.png"],
	&"block": ["guard__mic-defence_03.png", "guard__mic-defence_04.png"],
	&"guard_recovery": ["guard__mic-defence_05.png", "guard__mic-defence_06.png"],
	&"launched": ["launch__03_c_recoil.png"],
	&"tumble": ["tumble__04_inverted_c.png"],
	&"knockdown": ["knockdown__17_seated_landing.png"],
}

static var jacket_candidate := false
static var _jacket_flag_read := false
static var _jacket_textures: Dictionary = {}


## Read `&jacket_cand=1` once, from the page, the first time the art table is asked for. The
## flag lives in `QaFlags` so this file, the idle-groove candidate and the mipmap candidate can
## each be switched on their own without three workers editing `TestArena._ready`.
static func _read_jacket_flag() -> void:
	if _jacket_flag_read:
		return
	_jacket_flag_read = true
	jacket_candidate = QaFlags.is_on("jacket_cand")


## Test hook: arm or disarm the candidate without a browser. Used by
## `tools/p37_jacket_check.gd`; nothing in the match calls it.
static func force_jacket_candidate(on: bool) -> void:
	_jacket_flag_read = true
	jacket_candidate = on


static func jacket_texture(file: String) -> Texture2D:
	if _jacket_textures.has(file):
		return _jacket_textures[file] as Texture2D
	var tex := load(JACKET_CAND_DIR + file) as Texture2D
	_jacket_textures[file] = tex
	return tex


## The candidate entries, in the same shape `FEEDBACK_ART` uses (`textures`), so
## `apply_match_2d_art()` installs them with no new code path.
static func jacket_candidate_table() -> Dictionary:
	var table := {}
	for anim in JACKET_CANDIDATE_FILES:
		var list: Array = []
		for file in JACKET_CANDIDATE_FILES[anim]:
			var tex := jacket_texture(String(file))
			if tex != null:
				list.append(tex)
		if not list.is_empty():
			table[anim] = {"textures": list}
	return table


## The 2D-match art table for a fighter: what `BaseFighter.apply_match_2d_art()` installs, and
## the only two keys the 2D match draws. An empty table means "keep the roster's own sheet".
static func art_table(key: StringName) -> Dictionary:
	if key == &"feedback":
		_read_jacket_flag()
		if not crouch_candidate and not jacket_candidate:
			return FEEDBACK_ART
		var table: Dictionary = FEEDBACK_ART.duplicate()
		# Only the C drawing is replaced. The candidate is the same canvas and the same sole row,
		# so `SOLE`, `NATIVE`, the offset and the px/m are all still correct for it.
		if crouch_candidate:
			table[&"crouch"] = {"texture": FEEDBACK_CROUCH_CANDIDATE}
		# PART XXXVII: the jacket copies replace the same animations, one for one. `jump` and
		# `crouch` already exist in `FEEDBACK_ART`; `open_slap`, the guard set, `launched`,
		# `tumble` and `knockdown` come from the scene's own sheet and are added here, which is
		# what lets the guard and the J slap carry the graded fabric too.
		if jacket_candidate:
			var cand := jacket_candidate_table()
			for anim in cand:
				table[anim] = cand[anim]
		return table
	if key == &"lickshot":
		return LICKSHOT_ART
	return {}


const LICKSHOT_TEXTURES := {
	"res://assets/sprites/lickshot/idle_df.png": LS_IDLE,
	# PART XX P5: the owner's `11_arms-open_celebration` stance, keyed, cropped and scaled onto his
	# standing basis, is the idle the roster now names. The original upload stays where it is.
	"res://assets/sprites/lickshot/idle_celebration_stance_df.png": LS_IDLE_STANCE,
	"res://assets/sprites/lickshot/walk/01.png": LS_WALK_01,
	"res://assets/sprites/lickshot/walk/02.png": LS_WALK_02,
	"res://assets/sprites/lickshot/walk/03_df.png": LS_WALK_03,
	"res://assets/sprites/lickshot/walk/04_df.png": LS_WALK_04,
	"res://assets/sprites/lickshot/guard_stance.png": LS_GUARD,
	"res://assets/sprites/lickshot/skank/01_df.png": LS_SKANK_01,
	"res://assets/sprites/lickshot/skank/02_df.png": LS_SKANK_02,
	"res://assets/sprites/lickshot/skank/03_df.png": LS_SKANK_03,
	"res://assets/sprites/lickshot/skank/04_df.png": LS_SKANK_04,
	"res://assets/sprites/lickshot/skank/05_df.png": LS_SKANK_05,
	"res://assets/sprites/lickshot/skank/06_df.png": LS_SKANK_06,
	"res://assets/sprites/lickshot/skank/07_df.png": LS_SKANK_07,
	"res://assets/sprites/lickshot/skank/08_df.png": LS_SKANK_08,
	"res://assets/sprites/lickshot/jab_df.png": LS_JAB,
	"res://assets/sprites/lickshot/upper_box_df.png": LS_UPPER_BOX,
	"res://assets/sprites/lickshot/hitstun/01_df.png": LS_HITSTUN_01,
	"res://assets/sprites/lickshot/hitstun/02_df.png": LS_HITSTUN_02,
	"res://assets/sprites/lickshot/hitstun/03_df.png": LS_HITSTUN_03,
	"res://assets/sprites/lickshot/airborne/01_df.png": LS_AIR_01,
	"res://assets/sprites/lickshot/airborne/02_df.png": LS_AIR_02,
	"res://assets/sprites/lickshot/airborne/03_df.png": LS_AIR_03,
	"res://assets/sprites/lickshot/airborne/04_df.png": LS_AIR_04,
	"res://assets/sprites/lickshot/airborne/05_df.png": LS_AIR_05,
	"res://assets/sprites/lickshot/airborne/06_df.png": LS_AIR_06,
	"res://assets/sprites/lickshot/ground/01_df.png": LS_GROUND_01,
	"res://assets/sprites/lickshot/ground/02_df.png": LS_GROUND_02,
	"res://assets/sprites/lickshot/ground/03_df.png": LS_GROUND_03,
	"res://assets/sprites/lickshot/ground/04_df.png": LS_GROUND_04,
	"res://assets/sprites/lickshot/high_kick.png": LS_HIGH_KICK,
	"res://assets/sprites/lickshot/sonic_clap_windup.png": LS_SONIC_WINDUP,
	"res://assets/sprites/lickshot/sonic_clap_impact.png": LS_SONIC_IMPACT,
	"res://assets/sprites/lickshot/celebration_df.png": LS_CELEBRATION,
	# PART XVIII P3: the staged reactions are preloads too, and this map is what the suite's
	# "every L!ckshot frame is statically preloaded" check reads.
	"res://assets/sprites/lickshot/hitstun_recoil_df.png": LS_HIT_RECOIL,
	"res://assets/sprites/lickshot/hit_dizzy_df.png": LS_HIT_DIZZY,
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
##   The standing basis is the FIRST number and it is the only one a drawing is ever measured
##   against. PART XIX (2026-12-05): L!ckshot's is pinned to the height he stood at on
##   `8a0434f` (1.557 m for his 512 px idle drawing), which is the size the owner approved, so
##   this branch does not re-open his standing height; Feedback keeps the measured 1.542 m.
const LOCKED_PX_PER_M := {
	&"feedback": 488.0 / 1.542,
	&"lickshot": 512.0 / 1.557,
}

## PART XIX (2026-12-05) — THE AUTHORED SIZE OF EVERY DRAWING, keyed by animation.
##
## This is the table the 3x regression was missing. Before it, the billboard took a drawing's
## "native" size from `ANIM_SOURCE_MAX_DEFAULT = 1536` whenever the animation had no entry of
## its own, and every 512 px drawing on that path was then drawn at 1536/512 = 3.0x its
## authored size (the giant L!ckshot, the 3.8 m K contact, the meter-tall KO). A cap-import
## factor is only meaningful against the size the drawing was AUTHORED at, so that number
## lives here, written from the PNG headers:
##
##   Feedback's legacy 17-pose pack is 1536x1024 (his walk keys are the owner's 460x620
##   uploads, so 620); the 2026-11-18 selected/pose sets are 512 px uploads (447x512, 491x512,
##   …), and their native side is that upload's own longest side, NOT the legacy pack's 1536.
##   L!ckshot's whole sheet is 512 px uploads (his skank, hit-stun and ground sequences are
##   365, 411 and 339).
##
## A drawing that is not listed here draws at NO scale — `metres_per_px()` returns 0.0 and
## `live_match_check`'s "every drawing either fighter can draw has a native size" contract
## fails — so there is no silent fallback to `tex.get_size()` and none to 1536 any more.
const NATIVE := {
	&"feedback": {
		&"idle": 1536.0, &"hitstun": 1536.0, &"hit_recoil": 1536.0, &"hit_dizzy": 1536.0,
		&"ko": 1536.0, &"walk": 620.0,
		# PART XX P2: the full-resolution W/C crops are their own authored size, not the 1536
		# aligned canvas they came from (572 x 411 and 502 x 496).
		&"crouch": 572.0,
		&"dizzy": 1536.0, &"fire_air": 1536.0, &"fire_ground": 1536.0,
		&"jab": 1536.0, &"jump": 502.0, &"knockdown": 1536.0, &"launched": 1536.0,
		&"salute": 1536.0, &"tumble": 1536.0,
		&"box_startup": 1536.0, &"box_active": 1536.0, &"box_recovery": 1536.0,
		# K's six played pitcher drawings are authored 1024x1536 and 1536x1024 and import
		# uncapped, so their authored side is their decoded side. Without these the billboard
		# had no size for the chain at all and fell back to the legacy re-fit.
		# PART W (2026-12-07): keyed by the drawing that sits at each index now — the plant is
		# index 4 and `box_03b_precontact` (1264x848) is out of playback, so its 1264 entry is
		# gone with it. Re-indexing the table without the art would have drawn the palm at the
		# pre-contact canvas size while the pivot still belonged to the palm.
		&"box_chain_0": 1536.0, &"box_chain_1": 1536.0, &"box_chain_2": 1536.0,
		&"box_chain_3": 1536.0, &"box_chain_4": 1536.0, &"box_chain_5": 1536.0,
		&"box_chain_6": 1536.0,
		&"block": 512.0, &"clarks_kick": 512.0, &"guard_entry": 512.0,
		&"guard_recovery": 512.0, &"hand_reach": 512.0, &"lean_back": 512.0,
		&"lightah": 512.0, &"open_slap": 512.0, &"palm_shove": 512.0, &"skank": 512.0,
		&"sky_fist": 512.0, &"sparta_startup": 512.0, &"sparta_active": 512.0,
		&"sparta_recovery": 512.0,
	},
	&"lickshot": {
		# PART XX P5: the new idle drawing is 279 x 523 (its own longest side, imported uncapped).
		&"idle": 523.0, &"walk": 512.0, &"jump": 512.0, &"crouch": 512.0,
		&"block": 512.0, &"guard_entry": 512.0, &"guard_recovery": 512.0,
		&"jab": 512.0, &"upper_box": 512.0, &"high_kick": 512.0,
		&"sonic_clap_windup": 512.0, &"sonic_clap_impact": 512.0, &"celebration": 512.0,
		&"hit_recoil": 512.0, &"hit_dizzy": 511.0,
		&"skank": 365.0, &"hitstun": 411.0, &"launched": 401.0, &"tumble": 401.0,
		&"knockdown": 339.0, &"ko": 339.0,
	},
}

## Drawings whose pack documents its OWN crown-to-sole figure, in that drawing's pixels, and
## the metres that figure measures. Two packs are like this and both are authored with their
## own pivots instead of the standing basis:
##   * K's eight pitcher drawings, whose `PITCHER_BOX_FIGURE_PX` and sole pivots the gym and
##     the drill already place (this is exactly the size `8a0434f` drew K at, so the chain is
##     identical to the commit the owner approved — the SHEET_ZOOM guess that replaced it on
##     `abb45e6` drew the stride 4 % large and the pre-contact 11 % short);
##   * the foot-off-ground BOX contact, a 1024x1536 upload whose planted sole is row 1406 and
##     whose figure is 1202 px. Without this entry it was drawn at 1536/512 x the standing
##     basis: 3.8 m tall, the single biggest blow-up in the match.
##
## PART XXV P1 (2026-12-06) — L!ckshot's Sonic Clap impact is the third kind, and the only
## drawing on the sheet that needs it: the artist exported the clap on a 512x307 canvas sized
## to the SHOCKWAVE, not to the fighter, so its 305 px alpha box is 60 % of the 510 px body the
## windup drew on the 457x512 canvas. Measured off the standing basis that is 0.928 m — a
## kneecap-high L!ckshot at the exact frame the owner calls his super. Its own measured body is
## the fix: 305 px of body IS his full figure here, so that figure takes the windup's drawn
## height (1.551 m) and the drawing is re-densified to 196.65 px/m instead of 328.84. No
## re-import, no bigger texture, no per-pose fit to a target height — the height still falls
## where the drawing's pixels put it, on a body that was authored at its own density.
##   `tools/native_size_audit.gd` re-measures both numbers off the PNGs and fails if either
##   stops matching, so this entry cannot rot into a scale nobody signed off on.
const DRAWING_FIGURE := {
	&"feedback": {
		# PART W (2026-12-07): the plant (1204 px figure) is index 4 and the palm / follow-through
		# (488) are 5 and 6; the pre-contact 433 px figure left with its drawing.
		&"box_chain_0": [1204.0, 1.542], &"box_chain_1": [1204.0, 1.542],
		&"box_chain_2": [1204.0, 1.542], &"box_chain_3": [1204.0, 1.542],
		&"box_chain_4": [1204.0, 1.542], &"box_chain_5": [488.0, 1.542],
		&"box_chain_6": [488.0, 1.542],
		&"box_active": [1202.0, 1.542],
	},
	&"lickshot": {
		&"sonic_clap_impact": [305.0, 1.551],
	},
}


## QA-only override (`&lidle=<file>`): a preview candidate is a different drawing, so it carries a
## different authored size than the wired `idle.png`. Empty in every normal run, and it is read
## before `NATIVE` so the preview is measured at its own pixels instead of the old drawing's.
static var _native_override: Dictionary = {}


static func set_native_override(key: StringName, anim: StringName, native: float) -> void:
	if not _native_override.has(key):
		_native_override[key] = {}
	_native_override[key][String(anim)] = native


## The authored longest side of a drawing, or 0.0 when the table does not carry it. Callers
## must treat 0.0 as "this drawing has no scale": that is what makes the headless contract bite.
static func native_max_for(key: StringName, anim: StringName) -> float:
	var override: Dictionary = _native_override.get(key, {})
	if override.has(String(anim)):
		return float(override[String(anim)])
	return float(NATIVE.get(key, {}).get(anim, 0.0))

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
		# PART XX P3 (2026-12-05) — U (collar grab, `hand_reach`) comes from the 2026-11-18
		# upload set, whose poses are authored with the figure filling the 512 px canvas: its
		# own upright drawings (`03_open-palm-slap`, `05_sky-fist`) draw a 512 px body, so that
		# sheet's standing density is 512 px per 1.542 m, not the 488 px of the legacy idle.
		# 512 / 488 is that sheet's zoom against the standing basis. U only: the rest of that
		# set (J's open slap, L's Clarks kick, the palm shove, the lean back, the sky fist) is
		# left at the legacy basis this commit, because rescaling those would change J and L.
		&"hand_reach": 512.0 / 488.0,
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


## The density a drawing is DRAWN at, in its own authored pixels per metre — the one number
## `metres_per_px()` divides by once the import cap is taken out. A `DRAWING_FIGURE` pack
## answers from its documented crown-to-sole figure (that drawing's body pixels over the metres
## it measures); everything else from the standing basis times its sheet's export zoom. The
## audit and the scale table read this, not `px_per_metre()`, so a report cannot disagree with
## what the billboard draws.
static func drawing_px_per_metre(key: StringName, anim: StringName) -> float:
	var figure: Array = DRAWING_FIGURE.get(key, {}).get(anim, [])
	if figure.size() == 2 and float(figure[0]) > 0.0 and float(figure[1]) > 0.0:
		return float(figure[0]) / float(figure[1])
	return px_per_metre(key, anim)


## Metres per DECODED pixel of one drawing, and the ONE size rule the 2D match has.
##
##   * the drawing's authored longest side comes from `NATIVE` — never from the imported
##     texture, so the PART XVII import caps (768 on the legacy reactions, 512 on the 2026
##     uploads) change the decoded pixels and nothing else;
##   * a decoded pixel covers `native / decoded` authored pixels, so a cap-import cannot move
##     the body on screen;
##   * the metres per authored pixel are the fighter's locked STANDING basis, or — for the two
##     packs that document their own figure (`DRAWING_FIGURE`) — that drawing's own
##     crown-to-sole figure.
## A drawing missing from `NATIVE` returns 0.0 ("no scale"), which the headless contract
## reports instead of quietly guessing 1536 or the texture's size.
static func metres_per_px(key: StringName, anim: StringName, tex: Texture2D) -> float:
	if tex == null:
		return 0.0
	var native := native_max_for(key, anim)
	var decoded := float(maxi(tex.get_width(), tex.get_height()))
	if native <= 0.0 or decoded <= 0.0:
		return 0.0
	var cap := native / decoded
	var figure: Array = DRAWING_FIGURE.get(key, {}).get(anim, [])
	if figure.size() == 2 and float(figure[0]) > 0.0:
		return cap * float(figure[1]) / float(figure[0])
	var px_per_m := px_per_metre(key, anim)
	if px_per_m <= 0.0:
		return 0.0
	return cap / px_per_m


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
		# PART XX P2: the crop's own alpha-bottom row over its own height (`07_crouch_full.png`
		# 402/411, `10_fire_airborne_full.png` 487/496) — the same physical sole, 3x the pixels.
		&"crouch": 402.0 / 411.0,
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
		&"jump": 487.0 / 496.0,
		&"launched": 741.0 / 1024.0,
		&"tumble": 913.0 / 1024.0,
	},
	&"lickshot": {
		# PART XX P5: 514 / 523 on the new idle canvas (8 px of margin below the sole).
		&"idle": 517.0 / 523.0, &"jump": 511.0 / 512.0, &"crouch": 511.0 / 512.0,
		&"walk": 510.0 / 512.0,
		&"block": 511.0 / 512.0, &"guard_entry": 511.0 / 512.0,
		&"guard_recovery": 511.0 / 512.0,
		&"skank": 360.0 / 365.0,
		&"jab": 511.0 / 512.0, &"upper_box": 511.0 / 512.0,
		&"hitstun": 406.0 / 411.0,
		&"high_kick": 511.0 / 512.0,
		&"sonic_clap_windup": 510.0 / 512.0,
		# PART XXV P1: measured off the drawing's own alpha bottom (row 306 of 307 at the
		# material's 0.22 scissor) — the same shadow-inclusive rule the windup's 510/512 uses,
		# so the impact seats on Y = 0.0 exactly like the frame before and after it.
		&"sonic_clap_impact": 306.0 / 307.0,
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


## Drop a cached alpha measurement for one drawing (`&lidle=` swaps a sheet frame and the new
## drawing must be measured, not inherit the old one's row).
static func forget_sole(tex: Texture2D) -> void:
	if tex != null:
		_sole_cache.erase(tex.get_instance_id())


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

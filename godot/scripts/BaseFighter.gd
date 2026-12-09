class_name BaseFighter
extends CharacterBody2D
## Fighter base: FSM + guard flag + beat-judgement hook.
## Authority: AGENTS.md §5 (FSM, beat service) and §9 (guardrails).
## Origin = feet. Sprite is presentation only; it never decides combat.
## Frame origins come from feedback.poses.json: grounded poses anchor at y 900,
## pelvis-anchored poses at y 610, the walk keys at their pinned sole y 566.
## Facing (owner playtest, 2026-11-17): both fighters must read as facing each other and must
## turn when they swap sides. `<anim>_left` art still wins when it exists; until it does the
## sprite is mirrored at run time. That mirror is presentation only and provisional — it also
## mirrors the rendered mic hand, so real left-facing frames remain the production fix.
## Supersedes §9 item 2's "no flip_h anywhere" for display turnaround.

enum State {
	IDLE, WALK, JUMP, CROUCH,
	ATTACK_STARTUP, ATTACK_ACTIVE, ATTACK_RECOVERY,
	TAUNT, HITSTUN, KNOCKDOWN, KO,
	GRAB, GRABBED, THROWN,
}

## State names for the `&perf=1` slow-frame lines (PART XVI A1). Indexed by `State`, so the
## attribution never builds a String to name a state.
const STATE_LABEL := ["IDLE", "WALK", "JUMP", "CROUCH",
	"STARTUP", "ACTIVE", "RECOVERY", "TAUNT", "HITSTUN", "KNOCKDOWN", "KO",
	"GRAB", "GRABBED", "THROWN"]

signal state_changed(old_state: State, new_state: State)
signal health_changed(current: int, maximum: int)
signal hype_changed(current: int, maximum: int)
signal strike_resolved(attacker: BaseFighter, target: BaseFighter, result: Dictionary)
signal taunt_started(beat: Dictionary)
signal taunt_finished(on_beat: bool)     # the subtitle callout only fires on the beat
signal static_parry_triggered(defender: BaseFighter, attacker: BaseFighter)
signal hype_milestone_reached(percent: int)
signal hype_surge_started(seconds: float)
signal camera_shake_requested(intensity: float, duration: float)
signal died
# Grab / throw chain (§9 item 18). No new art: the victim is thrown into the existing
# launched -> tumble -> knockdown poses.
signal grab_connected(attacker: BaseFighter, defender: BaseFighter)
signal throw_broken(attacker: BaseFighter, defender: BaseFighter)
signal throw_connected(attacker: BaseFighter, defender: BaseFighter, kind: StringName)
signal speaker_slam_triggered(victim: BaseFighter, side: int)   # -1 left stack, +1 right stack
## Move presentation hooks (2026-11-22). The combat values still resolve in this node; the
## arena only uses these to stage projectiles and per-move 3D/effect flourishes.
signal attack_became_active(attacker: BaseFighter, attack_id: StringName)
signal projectile_spawned(attacker: BaseFighter, attack_id: StringName, wave: Node2D)
signal taunt_callout(fighter: BaseFighter)

## One tick of input. Local keyboard fills it; AI/dummy/replay can set it instead.
class Command:
	var move_x: float = 0.0
	var jump: bool = false        # just pressed
	var guard: bool = false       # held (S / Down)
	var crouch: bool = false      # held (distinct input; see DEFAULT_P1_KEYS)
	var light: bool = false       # just pressed (J)
	var heavy: bool = false       # just pressed (K)
	var tump: bool = false        # just pressed (L)
	var upper_box: bool = false   # just pressed (I)
	var taunt: bool = false       # just pressed
	var grab: bool = false        # just pressed (U) — also the throw-break input

# ---- Config ----------------------------------------------------------------
@export var input_prefix: String = "p1_"
@export var use_local_input: bool = true
@export var beat_service: BeatService          # optional; judgement is "unavailable" without it
@export var max_health: int = 100              # [TODO] PLACEHOLDER: confirm from SimulationEngine.ts
## true = hype is awarded only when the on-beat strike actually connects (owner default)
@export var hype_requires_connect: bool = true

@export var walk_speed: float = 220.0          # keep as playtested; do not touch with jump tuning
# Playtest pass 1: crisper SF2-style arc. 2 x 1000 / 2800 = 0.71 s airtime, ~178 px apex.
@export var jump_velocity: float = -1000.0     # [TODO] still to be ported from TS
@export var gravity: float = 2800.0            # [TODO] still to be ported from TS
## PART XXIII C2 (2026-12-06): the jump is three independent roster numbers — how HIGH it
## rises, how LONG it stays up, how FAR it travels — instead of the old takeoff-speed/gravity
## pair that tied all three together. `jump_velocity` and `gravity` above are DERIVED from
## these in `_apply_jump_arc()`, so every existing reader keeps working and the air time the
## CPU's windows are built on does not move. Feedback: 0.75 m rise over the same 44 ticks.
const JUMP_APEX_HEIGHT_DEFAULT := 0.75       # metres of rise at the top of the arc
@export var jump_apex_height: float = JUMP_APEX_HEIGHT_DEFAULT
@export var jump_air_ticks: int = 44           # ticks from takeoff to landing (unchanged)
## PART XXXIV (2026-12-08): the two shipped numbers a preview flag is allowed to replace, named
## once so an override can be reset to the real default instead of to a copy of it.
const JUMP_FORWARD_SPEED_DEFAULT := 220.0     # px/s of forward travel in a moving jump
const JUMP_PASS_HEIGHT_DEFAULT := 0.30         # metres of sole height that clears the pushbox
@export var jump_forward_speed: float = JUMP_FORWARD_SPEED_DEFAULT  # px/s forward travel
## PART XXIII C3: above this sole height (metres) the pushbox neither pushes nor is pushed —
## the one gameplay collision change in this pass, one constant to revert.
@export var jump_pass_height: float = JUMP_PASS_HEIGHT_DEFAULT
@export var stand_size: Vector2 = Vector2(60, 160)
@export var crouch_size: Vector2 = Vector2(60, 96)
## Drill-only sprite-based hurt box (`?rects=1` in the BOX practice drill). EMPTY everywhere
## else, so the match and every normal drill still read the shipped stand/crouch rectangle;
## the drill sets it from the drawing's own alpha and clears it when the switch is off.
var hurt_override: Rect2 = Rect2()

## Roster identity (AGENTS.md §9 backlog item B1). The FSM, move table and beat hooks are
## shared; FighterRoster only supplies this fighter's numbers and sprite frames.
@export var fighter_key: StringName = &"feedback"
var display_name: String = "FEEDBACK"

## Per-fighter animation data. Defaults are the Feedback pack authored in the constants
## above; FighterRoster replaces these copies for Fighters #2/#3.
var anim_offset: Dictionary = {}
var anim_scale: Dictionary = {}
var anim_source_max: Dictionary = {}
var anim_source_max_default: float = ANIM_SOURCE_MAX_DEFAULT
var _reach_applied: bool = false
## Presentation-only switch set by the 3D arena. Hides the 2D sprite/shadow/dust; the FSM,
## the CharacterBody2D, the hitboxes and every combat value stay exactly as they are.
var _presentation_3d: bool = false
## Attacks that ship their own drawn pose, so the arena's generic strike smear must not be
## painted over them (Lickshot's Sonic Clap and high kick — FighterRoster §9 item 27).
var _no_strike_tell: Array = []
## Optional per-state animation overrides from the roster profile: "grab", "throw_break",
## "throw_release". Empty for a fighter with no dedicated art, so the old jab/hitstun frames
## remain the fallback (FighterRoster).
var _state_anims: Dictionary = {}
## Ordered taunt poses played across TAUNT_TICKS (Feedback: lean-back groove into the skank
## loop; Lickshot: the gun-finger lean). Empty means the single `skank` pose.
var _taunt_sequence: Array = []
## Round-win / 100 % Hype Surge pose. Presentation only; empty means no celebration art.
var _celebrate_anim: StringName = &""
var _celebrate_ticks: int = 0
var _hitstun_anim: StringName = &""
var _grab_anim: StringName = &""
## 2026-12-03 — `&fighter=2d` in the real match. With this on, the fighter's standing idle
## and reaction drawings are the full-resolution legacy art (`Match2DArt`) and a hit picks a
## reaction stage by weight: gut punch for a light hit, recoil for a heavy one, the dizzy
## drawing for a heavy that lands on the guard, and the knockout drawing for a K.O. It is
## presentation only — no hitstun, damage, knockback or hitbox value reads it.
var match_2d_art := false
## PART XXV P3 (2026-12-06) — `&qa_anim=hit|ko|…`: hold ONE reaction drawing on the sprite for
## a capture, without touching state, health or any timer. Set only by `MatchAnimHold`, and the
## override is applied where the state's own drawing is chosen, so the picture is drawn by the
## same offset/scale/sole/mirror path as a real reaction. Empty in every normal run.
var qa_pin_anim: StringName = &""

## PART XXVI (2026-12-06) — `&airswing=1`: the preview air mic swing. The live FSM has no air
## attack at all (`LEGAL[JUMP]` cannot reach ATTACK_STARTUP), so this is a single rectangular
## swing volume during the descent, armed from the URL by `TestArena` and inert otherwise. It
## adds no art (Feedback's shipped `10_fire_airborne` jump drawing is the pose), does not touch
## the standing move table, the hitbox Area2D or any shipped default, and a contact resolves
## through the same `_pending_strikes` path as every other strike, so guard, damage, hitstop,
## reactions and the one-hit-per-strike registry are unchanged. `&aw_start`, `&aw_active` and
## `&aw_rect=w,h,x,y` are the test knobs; the box is anchored to the TORSO (forward of the feet
## origin at `qa_aw_offset`), not to the drawn mic hand.
var qa_air_swing := false
var qa_aw_start := 8                       # air tick the swing opens on (tick 1 = takeoff)
var qa_aw_active := 4                      # ticks the box is live
var qa_aw_offset := Vector2(34.0, -118.0)  # forward/up from the feet origin, game px
var qa_aw_size := Vector2(96.0, 46.0)
## Facing latched when the swing opens. The initial test deliberately does NOT re-aim mid-air,
## so a cross-up can be shown to leave the box pointing away from the defender.
var _aw_facing := 1
var _aw_ticks_left := 0
var _aw_hit := false
var _aw_swings := 0
var _taunt_slot: int = -1

# 60 Hz tick counts. [TODO] PLACEHOLDERS unless noted: port from combatRules.ts.
const KNOCKDOWN_FALL_TICKS := 36       # KO fall constant from AGENTS.md §3; nonlethal get-up [TODO]
# One full 5-frame skank cycle at 4.4 fps = 2.5 beats at 132 BPM, so each pose lands
# on an eighth note. [TODO] confirm the taunt commitment feels right on beat.
const TAUNT_TICKS := 68
const BLOCKSTUN_TICKS := 8
# Guard presentation phases (mic-defence frames): entry -> held brace -> release.
const GUARD_ENTRY_TICKS := 8
const GUARD_RECOVERY_TICKS := 8
const BLOCK_PUSHBACK := 120.0
const INPUT_BUFFER_TICKS := 12
## Press latch (playtest fix 2026-11-24, issue 3). Attack presses are polled at the very top
## of the tick and held for INPUT_BUFFER_TICKS, so a punch thrown while hitstop has the game
## frozen is not silently dropped. Input timing only: no frame data, damage or hitbox changes.
const LATCHED_INPUTS := ["light", "heavy", "tump", "upper_box", "taunt", "grab"]
const STUN_FRICTION := 900.0

# Sand stage presentation (AGENTS.md §9). Cosmetic only: never touches combat.
const STEP_PUFF_TICKS := 8          # one footfall puff every 8 ticks of walking
## Per-fighter particle ceiling (AGENTS.md §9 items 17/41). The whole arena budget is 64, so
## one burst can never spend more than this however hard the step or slam.
const MAX_PUFF_PARTICLES := 16
const LANDING_PUFF_MIN_SPEED := 260.0
const SPLATTER_STUN_TICKS := 12     # comedic bird-splatter flinch, no damage

# Owner-approved on-beat reward policy (AGENTS.md §9 Owner Decisions Log):
# +15 Crowd Hype and damage x1.15, judged at input time.
const HYPE_MAX := 100
const ON_BEAT_HYPE := 15               # [TODO] amount is a placeholder value
const ON_BEAT_DAMAGE_MULT := 1.15

# 100% Crowd Hype Surge (owner decision, AGENTS.md §9 item 10): a full meter buys ~5 s
# of momentum — 1.20x damage and 25% faster attack recovery — then the meter resets to 0.
const HYPE_SURGE_TICKS := 300
const SURGE_DAMAGE_MULT := 1.20
const SURGE_RECOVERY_MULT := 0.75

# Record Static Parry (§9 item 13): guard tapped on the beat negates the strike.
const PARRY_WINDOW_TICKS := 10        # ~167 ms after the on-beat guard press
const PARRY_HYPE := 20
const PARRY_ATTACKER_STUN_TICKS := 18 # long enough to punish

# Grab / directional throw / throw break (AGENTS.md §9 item 18, Def Jam-inspired).
const GRAB_RANGE := 96.0              # centre-to-centre, owner-specified close range
const GRAB_STARTUP_TICKS := 5         # fast: beats a held guard before it can react
const GRAB_TECH_TICKS := 8            # defender's break window, in ticks
const GRAB_HOLD_TICKS := 16           # how long the attacker holds before committing
const GRAB_RECOVERY_TICKS := 12
# Per-fighter throw timing (FighterRoster "throw"): L!ckshot's mic-drop slam holds a beat
# longer; L!kkle Moore's ankle trip snaps out and recovers fast.
var _grab_hold_ticks: int = GRAB_HOLD_TICKS
var _grab_recovery_ticks: int = GRAB_RECOVERY_TICKS
var _throw_forward_damage: int = THROW_FORWARD_DAMAGE
var _throw_back_damage: int = THROW_BACK_DAMAGE
var _throw_forward_launch: Vector2 = THROW_LAUNCH
var _throw_back_launch: Vector2 = THROW_BACK_LAUNCH
## Taunt identity: the new fighters build a little Hype even off the beat and always get
## their callout; Feedback keeps the original on-beat-only reward.
var _taunt_hype: int = 0
var _taunt_callout_enabled: bool = false
## Record Static Parry presentation window, read by the 3D proxy for the gold/vinyl flash.
var _parry_flash_ticks: int = 0

const PROJECTILE_SCRIPT := preload("res://scripts/fighters/ProjectileWave.gd")
const GRAB_HOLD_GAP := 46.0           # victim stands this far in front of the attacker
const THROW_FORWARD_DAMAGE := 14
const THROW_FORWARD_HYPE := 15
const THROW_BACK_DAMAGE := 12
const THROW_BACK_HYPE := 18
const THROW_LAUNCH := Vector2(520.0, -420.0)
const THROW_BACK_LAUNCH := Vector2(160.0, -260.0)
const THROW_SPIN_TICKS := 18          # launched pose -> tumble pose
const THROW_BREAK_PUSH := 200.0       # mutual shove-apart
const THROW_BREAK_STUN := 10          # no damage, just the standoff
const WALL_SLAM_BONUS := 4            # extra damage off a speaker stack
const WALL_SLAM_BOUNCE := 0.62        # how much horizontal speed comes back
## Sand stage speaker stacks: 40-wide walls at x 20 / 1260, so a 60-wide fighter's
## centre can reach 70 / 1210. Those are the points a thrown body slams the stack.
## PART XXIII C2/C3: the simulation's own scale. 140 px = 1 m (the arena's PX_PER_M), and
## world y 600 is the sand the feet stand on, so `sole_height_m()` is measured from it.
const PX_PER_METRE := 140.0
const SIM_FLOOR_Y := 600.0
const STAGE_LEFT := 70.0
const STAGE_RIGHT := 1210.0

# Best-of-3 round flow (§9 item 14): the match controller freezes input while it resets.
var input_locked: bool = false

# Hitstop, in ticks. KO uses its own value.
# 2.5D impact juice (AGENTS.md §9 item 41): the jab keeps a short 4-tick freeze and the three
# heavy strikes land on 6, so the freeze sits inside the requested 4–6 frame budget and a big
# contact reads without stalling the exchange. Only presentation changes — startup, active,
# recovery, damage and the hit registry are untouched.
const HITSTOP_TICKS := {&"jab": 4, &"strong": 6, &"tump": 6, &"upper_box": 6}
const HITSTOP_COUNTER := 6
const KO_HITSTOP_TICKS := 9
## Strikes that get the heavy presentation: sand off the planted foot, a note trail, the
## comic impact frame on a counter. Light jabs stay clean so fast exchanges stay readable.
const HEAVY_ATTACK_IDS := [&"strong", &"tump", &"upper_box"]
const SHAKE_LIGHT := 0.35
const SHAKE_HEAVY := 0.7
const SHAKE_SECONDS := 0.12

# Sprite placement per animation, in texture pixels (before the node's 0.25 scale):
# offset.y = canvas_height / 2 - anchor_y. The pose frame is 1536x1024 and the walk
# keys are 460x620, so their origins cannot share one offset. [TODO] the walk scale
# was matched by eye against the pose frames; confirm it on screen.
const ANIM_OFFSET := {
	&"idle": Vector2(0, -388), &"crouch": Vector2(0, -388),
	&"jab": Vector2(0, -388), &"box_startup": Vector2(0, -388),
	&"box_recovery": Vector2(0, -388),
	&"fire_ground": Vector2(0, -388),
	# Hit-reaction and fall poses are aligned by their own lowest drawn pixel, not by the pack's
	# shared sole row (owner playtest, 2026-11-17: Feedback's sprite dropped through the sand on
	# hitstun/knockdown). `16_gut_punch` is a folded body whose art ends at row 835 — well above
	# the 900 sole line — so the old pelvis anchor (-98) pushed him ~70 px below the floor.
	# Each value below is (486 − that pose's measured alpha-bottom row), which puts the bottom
	# edge at world y 592: 8 px above the y = 600 floor line the fighter stands on, and never
	# below the sand. Rows were measured from the PNG alpha bounds, not estimated.
	&"launched": Vector2(0, -255),     # 03_c_recoil, alpha bottom 741
	&"tumble": Vector2(0, -427),       # 04_inverted_c, alpha bottom 913
	&"hitstun": Vector2(0, -349),      # 16_gut_punch, alpha bottom 835
	&"salute": Vector2(0, -98), &"fire_air": Vector2(0, -98),
	&"jump": Vector2(0, -98),          # pelvis-anchored airborne pose, 10_fire_airborne
	&"walk": Vector2(0, -256),
	&"knockdown": Vector2(0, -417),    # 17_seated_landing, alpha bottom 903
	&"ko": Vector2(0, -442),           # 02_knockout, alpha bottom 928
	# Selected 512x512 frames (offset = 256 - median sole row of that animation).
	# Soles measured per frame: 488-494, so each animation keeps its own baseline.
	&"guard_entry": Vector2(0, -235),  # mic-defence 01-02, soles 491-492
	&"block": Vector2(0, -235),        # mic-defence 03-04, soles 492
	&"guard_recovery": Vector2(0, -235),  # mic-defence 05-06, soles 491
	&"sparta_startup": Vector2(0, -234),  # sparta-kick 01-03, soles 488-490
	&"sparta_active": Vector2(0, -234),   # sparta-kick 04, sole 490
	&"sparta_recovery": Vector2(0, -234), # sparta-kick 05-06, soles 488-490
	&"skank": Vector2(0, -238),        # skank 01-05, soles 492-494 (grounded dance loop)
	&"lightah": Vector2(0, -168),      # lightah 03-04, airborne (sole rows 423-425)
	# Foot-off-ground BOX contact (baseball-pitch lean), 1024x1536: planted sole at row
	# 1406, planted-foot centre x 402, crown-to-sole 1202 px. y = 768 - 1406 = -638;
	# x puts the planted foot at the +37.5 px the pack's 12/13/14 feet share.
	&"box_active": Vector2(479, -638),
	# 2026-11-18 pose set (AGENTS.md §9 item 33). 512-cap frames measured by
	# `prep_feedback_poses_2026-11-18.py`: offset = frame centre - (stance centre,
	# alpha bottom), with the drawn bottom lifted to world y 592.
	&"palm_shove": Vector2(0.0, -280.4),     # 01, alpha bottom 509
	&"lean_back": Vector2(-48.0, -282.0),    # 02
	&"open_slap": Vector2(57.5, -282.0),     # 03
	&"clarks_kick": Vector2(62.5, -282.0),   # 04
	&"sky_fist": Vector2(-14.0, -281.9),     # 05
	&"hand_reach": Vector2(-43.0, -250.0),   # 06
}

# Selected frames are 512x512, not 1536x1024, so they need their own display scale.
# 0.257 makes a 477 px standing figure render at the pack's 122.5 px (490 px at 0.25).
# [TODO] confirm on screen; individual frames vary by a few px in alpha height.
const BASE_SPRITE_SCALE := 0.25
const ANIM_SCALE := {
	"guard_entry": 0.257, "block": 0.257, "guard_recovery": 0.257,
	"sparta_startup": 0.257, "sparta_active": 0.257, "sparta_recovery": 0.257,
	"skank": 0.257, "lightah": 0.257,
	# 121.75 px target (pack idle 487 px at 0.25) / 1202 px crown-to-sole.
	"box_active": 0.1013,
	# 2026-11-18 pose set: 121.75 px target / that frame's measured crown-to-sole.
	"palm_shove": 0.23967, "lean_back": 0.23919, "open_slap": 0.23873,
	"clarks_kick": 0.23873, "sky_fist": 0.23967, "hand_reach": 0.26936,
}
const ANIM_OFFSET_DEFAULT := Vector2(0, -388)

# Import-cache cap compensation (AGENTS.md §9 item 17). `process/size_limit=512` in the
# .import files decodes the big frames smaller, so the pixel-space ANIM_OFFSET/ANIM_SCALE
# above are divided/multiplied by the same factor. Values are the longest side of the
# original art, so an uncapped import (ratio 1.0) behaves exactly as before.
const ANIM_SOURCE_MAX := {
	"walk": 620.0,
	"guard_entry": 512.0, "block": 512.0, "guard_recovery": 512.0,
	"sparta_startup": 512.0, "sparta_active": 512.0, "sparta_recovery": 512.0,
	"skank": 512.0, "lightah": 512.0,
	"palm_shove": 512.0, "lean_back": 512.0, "open_slap": 512.0,
	"clarks_kick": 512.0, "sky_fist": 512.0, "hand_reach": 512.0,
}
const ANIM_SOURCE_MAX_DEFAULT := 1536.0

# Attack data. [TODO] move to data-driven move resources (§5). Damage values are from §3.
# Active window is polled from the tick after the hitbox is enabled (one-tick lag).
# tump and upper_box are runnable placeholders: no art and no ported frame data yet.
var attacks: Dictionary = {
	&"jab": {
		"anim_startup": &"jab", "anim_active": &"jab", "anim_recovery": &"jab",
		"startup": 4, "active": 3, "recovery": 9,
		"damage": 8, "blocked_damage": 2,
		"hitstun": 14, "knockback": Vector2(160, 0), "knockdown": false,
		# Fix pass commit 4: the owner says J only connects nose-to-nose. The box used to end at
		# 168 px from the origin, which reached 150 px of separation and no further; it now ends
		# at 201 px and lands past 180 px, so J connects at the neutral 160 px the live suite
		# measures. Reach only: frames, damage, stun and knockback are untouched (+39.3 % of
		# size.x, inside the owner's +40 % allowance).
		"hitbox_pos": Vector2(84, -110), "hitbox_size": Vector2(117, 38),
	},
	# K = BOX (head/backhand). Poses 12/13/14 = startup/contact/recovery.
	&"strong": {
		"anim_startup": &"box_startup", "anim_active": &"box_active", "anim_recovery": &"box_recovery",
		"startup": 9, "active": 4, "recovery": 18,
		"damage": 15, "blocked_damage": 4,
		"hitstun": 22, "knockback": Vector2(260, -60), "knockdown": false,
		"hitbox_pos": Vector2(96, -125), "hitbox_size": Vector2(108, 54),
	},
	# L = TUMP, played by the selected Sparta kick frames: 01-03 startup, 04 contact,
	# 05-06 recovery. Contact is the extended kick, so the box sits at stomach height.
	# [TODO] frame data still not ported; the timing below is hand-set to the art.
	&"tump": {
		"anim_startup": &"sparta_startup", "anim_active": &"sparta_active", "anim_recovery": &"sparta_recovery",
		"startup": 12, "active": 4, "recovery": 12,
		"damage": 15, "blocked_damage": 4,
		"hitstun": 20, "knockback": Vector2(220, -20), "knockdown": false,
		"hitbox_pos": Vector2(88, -78), "hitbox_size": Vector2(104, 52),
	},
	# I = UPPER BOX (rising backhand). [TODO] frame data, reach and art.
	&"upper_box": {
		"anim_startup": &"jab", "anim_active": &"jab", "anim_recovery": &"jab",
		"startup": 8, "active": 4, "recovery": 16,
		"damage": 15, "blocked_damage": 4,
		"hitstun": 22, "knockback": Vector2(180, -120), "knockdown": false,
		# Same fix for I: 92 -> 128 px of width (+39.1 %) puts the far edge at 198 px. The rising
		# backhand's box sits high, so it needs more width than J to reach the same separation;
		# 128 px is what makes it land at the neutral 160 px. Nothing else changes.
		"hitbox_pos": Vector2(70, -132), "hitbox_size": Vector2(128, 96),
	},
}

# PROVISIONAL dev defaults, registered only for the p1_ prefix and only if missing.
# Move to Project Settings > Input Map. crouch (C) and taunt (T) are not specified in AGENTS.md.
const DEFAULT_P1_KEYS := {
	"left": [KEY_A, KEY_LEFT],
	"right": [KEY_D, KEY_RIGHT],
	"jump": [KEY_W, KEY_UP],
	"guard": [KEY_S, KEY_DOWN],
	"light": [KEY_J],
	"heavy": [KEY_K],
	"tump": [KEY_L],
	"upper_box": [KEY_I],
	"crouch": [KEY_C],
	"taunt": [KEY_T],
	"grab": [KEY_U],
}

## States in which the fighter may still turn to face the opponent (playtest fix 2026-11-24,
## issue 1 step 5). Everything else — ATTACK_ACTIVE, ATTACK_RECOVERY, TAUNT, HITSTUN,
## KNOCKDOWN, KO and the grab chain — keeps the facing it latched, so a strike that was
## aimed does not swing round mid-contact.
## PART XXIII C4: JUMP is deliberately NOT turnable any more. A cross-up used to flip the
## sprite the instant the bodies swapped sides, which popped the drawing mid-air; the facing is
## now updated once, on landing. Turning still happens in every grounded neutral state.
const TURNABLE_STATES := [State.IDLE, State.WALK, State.CROUCH, State.ATTACK_STARTUP]

# Single transition authority (§5). Anything not listed is rejected.
const LEGAL := {
	State.IDLE: [State.WALK, State.JUMP, State.CROUCH, State.ATTACK_STARTUP, State.TAUNT, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRAB, State.GRABBED],
	State.WALK: [State.IDLE, State.JUMP, State.CROUCH, State.ATTACK_STARTUP, State.TAUNT, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRAB, State.GRABBED],
	State.JUMP: [State.IDLE, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],       # air attacks [TODO]
	State.CROUCH: [State.IDLE, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],     # low moves [TODO]
	State.ATTACK_STARTUP: [State.ATTACK_ACTIVE, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.ATTACK_ACTIVE: [State.ATTACK_RECOVERY, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.ATTACK_RECOVERY: [State.IDLE, State.ATTACK_STARTUP, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.TAUNT: [State.IDLE, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.HITSTUN: [State.IDLE, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.KNOCKDOWN: [State.IDLE, State.KO],
	State.KO: [],
	# The grab chain: attacker holds, victim waits out the tech window, then flies.
	State.GRAB: [State.IDLE, State.HITSTUN, State.KNOCKDOWN, State.KO, State.GRABBED],
	State.GRABBED: [State.IDLE, State.HITSTUN, State.THROWN, State.KNOCKDOWN, State.KO],
	State.THROWN: [State.IDLE, State.KNOCKDOWN, State.KO],
}

# ---- Runtime state -----------------------------------------------------------
var state: State = State.IDLE
var state_frame: int = 0
var facing: int = 1
## The fighter this one faces. TestArena wires both sides; standalone scenes leave it null
## and facing then follows the walk direction instead.
var duel_opponent: BaseFighter = null
var health: int = 0
var hype: int = 0
var guarding: bool = false                 # defensive flag (no BLOCK in the state enum, per §5)
var command: Command = Command.new()

var _tick_count: int = 0
var _attack_id: StringName = &""
var _attack: Dictionary = {}
var _input_beat: Dictionary = {}
var _taunt_beat: Dictionary = {}
var _hit_targets: Array[BaseFighter] = []
var _pending_strikes: Array[Dictionary] = []
var _resolve_queued: bool = false
var _snap_guarding: bool = false
var _buffered: Dictionary = {}
## suffix -> ticks left on a latched press (see LATCHED_INPUTS).
var _press_ttl: Dictionary = {}
var _stun_frames: int = 0
var _stun_is_block: bool = false
var _hitstop_frames: int = 0

## Impact flash (AGENTS.md §9 item 21, closes backlog item B4). Presentation only: on a
## resolved contact the struck sprite brightens for two physics ticks. The base colour is
## kept as an HDR-ish over-bright so it reads as a rim flash against the sand, not a
## washed-out white card. Nothing in the FSM, the hit registry or the hitboxes reads this.
const IMPACT_FLASH_TICKS := 2
const IMPACT_FLASH_PLAIN := Color(2.10, 1.94, 1.52)
const IMPACT_FLASH_ONBEAT := Color(1.55, 1.92, 1.30)
var _impact_flash_ticks: int = 0

## 2.5D rim light (AGENTS.md §9 item 41). The palette and light direction are pushed in by
## TestArena once per time-of-day phase; the ShaderMaterial lives on the Sprite in
## BaseFighter.tscn, so all three roster fighters inherit it from the shared scene.
## Presentation only: no hitbox, hurtbox, FSM or timing value reads any of these.
var rim_a: Color = Color(1.0, 0.86, 0.62)
var rim_b: Color = Color(1.0, 0.74, 0.42)
var rim_strength: float = 0.55
var rim_bounce: float = 0.30
var rim_light_uv: Vector2 = Vector2(0.86, -0.42)
var _rim_material: ShaderMaterial = null

## Visual polish (AGENTS.md §9 item 22): a 132 BPM idle groove plus attack lunge and
## squash/stretch. Presentation only: the sprite's draw scale and its own local position
## move, while the collision body, hurtbox and hitbox never read any of it. `_anim_base_scale`
## is the scale `_play_state_anim()` authored for the current animation, so the polish always
## composes on top of the per-animation scale instead of fighting it.
const GROOVE_LIFT := 2.0                  # px the body pops up on each eighth note
const GROOVE_SQUASH := 0.018              # ±1.8 % vertical squash on the same pop
const GROOVE_DECAY := 3.4                 # how fast the pop settles (higher = snappier)
## PART XXXVII (2026-12-09) — the groove the VISIBLE 2D billboard carries (`&groove=1`).
##
## The constants above describe the pop the 2D sprite gets (`_apply_visual_polish()`), and in a
## `&fighter=2d` match that sprite is hidden: `FighterBillboard3D` draws a quad and never reads
## the sprite's scale, so the shipped grooved body was never on screen. Worse, the pop is a
## sawtooth on the beat grid — `exp(-phase * 3.4)` starts at 1.0 on the beat and decays to
## 0.033 at the end of the eighth note, then jumps back to 1.0 — so even on the hidden sprite
## the body steps ~1.94 px in one frame at every beat. That is the judder this curve replaces.
##
## `groove_cycle_scale()` is one smooth cycle per BEAT (0.4545 s at 132 BPM), peak compression
## exactly on the beat, C1-continuous where it wraps: `p` is a raised cosine, so its value and
## its slope are both zero-curvature at the ends and there is no step at any frame boundary.
## Only the vertical scale moves, and it is applied about the measured sole row, so both feet
## stay on the sand and nothing slides sideways. 1.2 % of a 1.542 m body is 2.8 px of head
## travel at 1280x720 (208.3 px/m), which reads as breathing without a bounce.
const GROOVE_CYCLE_SQUASH := 0.012
const LUNGE_ATTACK_PX := 6.0              # forward micro-lunge at the active frame
const LUNGE_WINDUP_PX := 2.5              # the tiny pull-back during startup
const SQUASH_STARTUP := 0.93              # anticipation: shorter and wider
const SQUASH_ACTIVE := 1.055              # contact: stretched forward
const SQUASH_JUMP := 1.05
## Attack body lean, in radians, pivoting on the feet. It is what makes a strike readable on
## a fighter whose sheet has no attack frames (a portrait-only roster entry): the body leans
## back on startup and drives through on contact.
const LEAN_WINDUP := 0.055
const LEAN_STRIKE := 0.115
## Slide puffs: a body skidding on the sand (blockstun, hitstun, knockdown, thrown landing)
## kicks up a short trail instead of only stepping dust.
const SLIDE_PUFF_SPEED := 210.0
const SLIDE_PUFF_TICKS := 7
## Overall fighter art scale (owner playtest, 2026-11-17: "larger, more detailed fighters").
## 0.25 -> 0.31 renders the 487 px Feedback idle at ~151 px instead of 121.75 px. The sprite
## offset is authored in texture pixels, so a uniform scale keeps every sole anchor planted.
const FIGHTER_ART_SCALE := 1.24
## World y the hit-reaction / knockdown art is aligned to. The fighter origin sits on the floor
## line at y 600 and the sand reads a few pixels above it, so reaction poses bottom out here:
## on the sand, never through it. `ANIM_OFFSET` values below are derived from this number.
const REACTION_FLOOR_Y := 592.0
var _anim_base_scale := Vector2(0.25, 0.25)
var _surge_ticks: int = 0
var _half_hype_awarded: bool = false
var _guard_beat: Dictionary = {}
var _guard_pressed_tick: int = -999
var _guard_ticks: int = 0
var _guard_recovering: bool = false
# Grab / throw runtime.
var _grab_target: BaseFighter = null
var _grab_hold: int = 0
var _grab_recovery: int = 0
var _grabbed_by: BaseFighter = null
var _grab_tech_ticks: int = 0
var _wall_bounced: bool = false
var _was_on_floor: bool = true
var _fall_speed: float = 0.0
var _step_ticks: int = 0
var _slide_puff_ticks: int = 0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var shadow: GroundShadow = get_node_or_null("Shadow") as GroundShadow
@onready var body_shape: CollisionShape2D = $Body
@onready var hurt_shape: CollisionShape2D = $Hurtbox/Shape
@onready var hitbox: Area2D = $Hitbox
@onready var hit_shape: CollisionShape2D = $Hitbox/Shape
@onready var dust: CPUParticles2D = get_node_or_null("Dust") as CPUParticles2D


func _ready() -> void:
	add_to_group("fighters")          # geometric strike checks find opponents through this group
	apply_fighter_profile(fighter_key)
	hype_surge_started.connect(_on_hype_surge_pose)
	health = max_health
	if use_local_input:
		_ensure_default_actions()
	_set_hitbox_active(false)
	_apply_stance(false)
	_play_state_anim()
	_cache_rim_material()
	_push_rim()
	health_changed.emit(health, max_health)
	hype_changed.emit(hype, HYPE_MAX)


# =========================================================================
# Roster profile (Fighters #1–#3 all run this same FSM)
# =========================================================================
## Apply a FighterRoster entry: display name, walk speed, body size, boom-mic reach and
## the sprite frames + per-animation offset/scale. Safe to call again at runtime (the arena
## does, once the title screen has chosen the fighters); the reach bonus is applied once.
func apply_fighter_profile(key: StringName) -> void:
	if not FighterRoster.has_fighter(key):
		push_warning("BaseFighter: unknown fighter '%s', using Feedback" % key)
		key = &"feedback"
	fighter_key = key
	var data := FighterRoster.profile(key)
	# The on-screen name goes through the owner's styling rule (AGENTS.md §9 item 32: an I
	# renders as !), while the roster key and asset folders stay clean lowercase ids.
	display_name = FighterRoster.display_name(key)
	walk_speed = float(data["walk_speed"])
	# C2: per-fighter jump identity. Absent keys keep the shipped defaults above.
	jump_apex_height = float(data.get("jump_apex_height", jump_apex_height))
	jump_air_ticks = int(data.get("jump_air_ticks", jump_air_ticks))
	jump_forward_speed = float(data.get("jump_forward_speed", jump_forward_speed))
	_apply_jump_arc()
	stand_size = data["stand_size"]
	crouch_size = data["crouch_size"]
	_apply_reach_bonus(float(data["reach_bonus"]))

	_no_strike_tell = data.get("no_strike_tell", [])
	_state_anims = {}
	var states: Dictionary = data.get("state_anims", {})
	for state_key in states:
		_state_anims[String(state_key)] = StringName(states[state_key])
	_taunt_sequence = data.get("taunt_sequence", [])
	_celebrate_anim = StringName(data.get("celebrate_anim", &""))
	_hitstun_anim = &""
	_grab_anim = &""
	_celebrate_ticks = 0
	_taunt_slot = -1

	var overrides: Dictionary = data["attack_anims"]
	for id in overrides:
		if not attacks.has(id):
			continue
		var entry: Dictionary = attacks[id]
		for field in overrides[id]:
			entry[field] = overrides[id][field]

	# Per-fighter combat identity (2026-11-22). Feedback has no `moves` entry, so his
	# original table is untouched; the two new fighters replace frame data, hitboxes and
	# optional projectile/sweep fields here rather than forking the FSM.
	var moves: Dictionary = data.get("moves", {})
	for id in moves:
		if not attacks.has(id):
			continue
		for field in moves[id]:
			attacks[id][field] = moves[id][field]
	var throw_data: Dictionary = data.get("throw", {})
	_grab_hold_ticks = int(throw_data.get("hold", GRAB_HOLD_TICKS))
	_grab_recovery_ticks = int(throw_data.get("recovery", GRAB_RECOVERY_TICKS))
	_throw_forward_damage = int(throw_data.get("forward_damage", THROW_FORWARD_DAMAGE))
	_throw_back_damage = int(throw_data.get("back_damage", THROW_BACK_DAMAGE))
	_throw_forward_launch = throw_data.get("forward_launch", THROW_LAUNCH)
	_throw_back_launch = throw_data.get("back_launch", THROW_BACK_LAUNCH)
	_taunt_hype = int(data.get("taunt_hype", 0))
	_taunt_callout_enabled = bool(data.get("taunt_callout", false))

	if not bool(data["uses_scene_frames"]):
		var frames := FighterRoster.build_frames(key)
		if frames != null and sprite != null:
			sprite.sprite_frames = frames
	# Uneven walk timing is presentation data (AGENTS.md §9 item 40). The scene's
	# SpriteFrames is a shared sub-resource, so Feedback gets a per-instance copy before
	# the durations are written; L!ckshot's built frames are already private to this node.
	var durations: Dictionary = data.get("anim_frame_duration", {})
	if not durations.is_empty() and sprite != null and sprite.sprite_frames != null:
		if bool(data["uses_scene_frames"]):
			var copy := sprite.sprite_frames.duplicate() as SpriteFrames
			if copy != null:
				sprite.sprite_frames = copy
		FighterRoster.apply_frame_durations(sprite.sprite_frames, key)

	# Start from the Feedback pack's tables, then let the roster replace entries.
	anim_offset = (ANIM_OFFSET as Dictionary).duplicate()
	anim_scale = (ANIM_SCALE as Dictionary).duplicate()
	anim_source_max = (ANIM_SOURCE_MAX as Dictionary).duplicate()
	anim_source_max_default = ANIM_SOURCE_MAX_DEFAULT
	var offsets: Dictionary = data["anim_offset"]
	for k in offsets:
		anim_offset[StringName(k)] = offsets[k]
	var scales: Dictionary = data["anim_scale"]
	for k in scales:
		anim_scale[k] = scales[k]
	var source: Dictionary = data["anim_source_max"]
	for k in source:
		anim_source_max[k] = source[k]
	# PART XIX (2026-12-05): the drawing's AUTHORED longest side comes from ONE table
	# (`Match2DArt.NATIVE`), for every animation this fighter can draw. It is applied after the
	# roster's own copy so the roster can only ever AGREE with it, never replace it with the
	# imported texture's size — that is what the 3x regression was: a 512 px drawing measured
	# against the 1536 px default. A fighter with no entry here (L!kkle Moore) is unchanged.
	for anim in Match2DArt.NATIVE.get(key, {}):
		anim_source_max[String(anim)] = float(Match2DArt.NATIVE[key][anim])

	_apply_stance(state == State.CROUCH)
	_play_state_anim()


## 2026-12-03 — install the crisp `&fighter=2d` art (see `Match2DArt`). Called by the real
## arena on the 2D branch, before the billboard binds, so the first drawn frame is already
## the full-resolution one. The fighter's own sheet is copied first: the shipped
## `SpriteFrames` resource is shared by every instance and must never be mutated. Returns
## false (and changes nothing) for any fighter without a 2D-match art table.
func apply_match_2d_art() -> bool:
	if match_2d_art:
		return true
	# PART XVIII: the table decides, not the fighter key. Feedback gets his crisp idle/reaction
	# set AND his approved four-key walk; L!ckshot gets the two staged reactions his sheet was
	# missing (heavy recoil, guard-crush dizzy), which also turns `_match_2d_reaction()` on for
	# him — it used to answer only for Feedback.
	var table: Dictionary = Match2DArt.art_table(fighter_key)
	if table.is_empty() or sprite == null or sprite.sprite_frames == null:
		return false
	# `&perf=1`: the per-instance copy is one of the costs this task had to name. Timed here,
	# behind the boot, so the overlay can show what the sheet install actually took.
	var started := Time.get_ticks_usec()
	var frames := sprite.sprite_frames.duplicate(true) as SpriteFrames
	if frames == null:
		return false
	for anim in table:
		var art: Dictionary = table[anim]
		# An entry is either one drawing (`texture`) or a sequence (`textures`), so a walk cycle
		# installs exactly like a single pose and nothing outside this loop changes.
		var list: Array = art.get("textures", [])
		if list.is_empty():
			if art.get("texture", null) == null:
				continue
			list = [art["texture"]]
		if not frames.has_animation(anim):
			frames.add_animation(anim)
			frames.set_animation_loop(anim, false)
			frames.set_animation_speed(anim, 1.0)
		# Drop whatever the scene/roster had and add the crisp drawing(s).
		while frames.get_frame_count(anim) > 0:
			frames.remove_frame(anim, 0)
		for entry in list:
			var tex := entry as Texture2D
			if tex == null:
				continue
			frames.add_frame(anim, tex, 1.0)
		if art.has("offset"):
			anim_offset[anim] = art["offset"]
		if art.has("scale"):
			anim_scale[String(anim)] = float(art["scale"])
	sprite.sprite_frames = frames
	# PART XIX (2026-12-05): sizes come from `Match2DArt.NATIVE` — the drawing's authored
	# longest side — for EVERY animation this fighter can draw, not just the ones this table
	# installs. Since PART XVII P1 the legacy reactions import at `size_limit=768`, so reading
	# a size off the imported texture would draw each reaction at half size, and falling back
	# to the 1536 default drew every 512 px drawing at 3x.
	for native_anim in Match2DArt.NATIVE.get(fighter_key, {}):
		anim_source_max[String(native_anim)] = float(Match2DArt.NATIVE[fighter_key][native_anim])
	# The roster authors uneven walk timing PER FRAME (1.3 / 0.75 / 1.3 / 0.75). The frames above
	# were re-added at 1.0, so re-apply it or the approved walk plays flat.
	FighterRoster.apply_frame_durations(frames, fighter_key)
	match_2d_art = true
	# The K chain caches its own copy of the sheet; drop it so the crisp sheet is the one it
	# duplicates the first time K runs.
	_box_chain_frames = null
	_box_chain_index = -1
	_play_state_anim()
	PerfProbe.note("2D art install (%s sheet copy)" % String(fighter_key),
		float(Time.get_ticks_usec() - started) / 1000.0)
	return true


## 2026-12-04 (`&perf=1` preload/warm): pay the K chain's own first-use cost behind the
## LOADING overlay. `_ensure_box_chain()` deep-copies the fighter's SpriteFrames and adds the
## eight pitcher animations, and until now that copy happened on the first real K press. The
## drawings are `preload`ed and the pivots, ticks and figure heights are untouched, so this is
## the same work, moved earlier. Returns 1 when the chain was actually built.
func warm_match_2d_art() -> int:
	if not match_2d_art or fighter_key != &"feedback":
		return 0
	var started := Time.get_ticks_usec()
	var built := _ensure_box_chain()
	PerfProbe.note("K chain sheet copy (8 drawings)",
		float(Time.get_ticks_usec() - started) / 1000.0)
	return 1 if built else 0


## Reaction drawing for a hit: only with the 2D match art on, so the shipped 3D build keeps
## exactly the frame it had. Heavy = the three heavy strikes; anything else is light.
func _match_2d_reaction(attack_id: StringName, is_block: bool) -> StringName:
	if not match_2d_art:
		return &""
	if is_block:
		# A heavy that lands on the guard is the guard-crush beat: the dizzy drawing.
		return &"hit_dizzy" if attack_id in HEAVY_ATTACK_IDS else &""
	return &"hit_recoil" if attack_id in HEAVY_ATTACK_IDS else &"hitstun"


## Owner direction: Likkle Moore's boom-mic thrust reaches 25 px further. The hitbox
## grows forward (near edge stays put), so spacing changes without moving the animation.
func _apply_reach_bonus(bonus: float) -> void:
	if _reach_applied or is_zero_approx(bonus):
		return
	_reach_applied = true
	for id in attacks:
		var a: Dictionary = attacks[id]
		var size: Vector2 = a["hitbox_size"]
		var pos: Vector2 = a["hitbox_pos"]
		a["hitbox_size"] = Vector2(size.x + bonus, size.y)
		a["hitbox_pos"] = Vector2(pos.x + bonus * 0.5, pos.y)


# =========================================================================
# Tick
# =========================================================================
func _physics_process(_delta: float) -> void:
	# Poll attack presses first (playtest fix 2026-11-24, issue 3). Hitstop returns early
	# below, and a press that arrived during those 4–9 frozen ticks used to be lost
	# entirely, which reads as buttons that do not respond after a contact.
	if use_local_input:
		_latch_local_presses()
	# The impact flash counts down before the hitstop early-return, so a frozen contact
	# still releases it on the second tick instead of holding a bright frame.
	if _impact_flash_ticks > 0:
		_impact_flash_ticks -= 1
		if _impact_flash_ticks == 0:
			set_hit_flash(0.0)
			if sprite != null:
				sprite.modulate = Color.WHITE
	if _parry_flash_ticks > 0:
		_parry_flash_ticks -= 1

	# Celebration pose window (round win / Hype Surge). Presentation only.
	if _celebrate_ticks > 0:
		_celebrate_ticks -= 1
		if _celebrate_ticks == 0:
			_play_state_anim()

	# The surge runs on the wall clock: hitstop must not extend the boost.
	if _surge_ticks > 0:
		_surge_ticks -= 1
		if _surge_ticks == 0:
			hype = 0
			_half_hype_awarded = false
			hype_changed.emit(hype, HYPE_MAX)

	# Hitstop freezes state logic but keeps the body moving so nothing tunnels.
	if _hitstop_frames > 0:
		_hitstop_frames -= 1
		move_and_slide()
		return

	_tick_count += 1
	state_frame += 1
	if use_local_input:
		command = _poll_local_input()
	if input_locked:
		command = Command.new()     # round announce / KO: no actions, physics still runs

	# Every tick: turn towards the opponent, but only in the states that may still turn.
	# `_face_opponent()` is the one gate, so the rule cannot drift between call sites.
	_face_opponent()

	match state:
		State.IDLE, State.WALK: _tick_grounded()
		State.CROUCH: _tick_crouch()
		State.JUMP: _tick_jump()
		State.ATTACK_STARTUP: _tick_attack_startup()
		State.ATTACK_ACTIVE: _tick_attack_active()
		State.ATTACK_RECOVERY: _tick_attack_recovery()
		State.TAUNT: _tick_taunt()
		State.HITSTUN: _tick_hitstun()
		State.KNOCKDOWN: _tick_knockdown()
		State.KO: _tick_ko()
		State.GRAB: _tick_grab()
		State.GRABBED: _tick_grabbed()
		State.THROWN: _tick_thrown()

	# Guard presentation phases: refresh the animation when a phase expires.
	if guarding or _guard_recovering:
		_guard_ticks += 1
		if guarding and _guard_ticks == GUARD_ENTRY_TICKS:
			_play_state_anim()
		elif _guard_recovering and _guard_ticks == GUARD_RECOVERY_TICKS:
			_guard_recovering = false
			_play_state_anim()

	_apply_box_chain_frame()   # STEP 2: K draws the pitcher set, on the drill's own tick table

	_fall_speed = velocity.y
	move_and_slide()
	_emit_landing_dust()

	# Snapshot for simultaneous resolution, then resolve after every fighter has ticked.
	_snap_guarding = guarding
	if not _pending_strikes.is_empty() and not _resolve_queued:
		_resolve_queued = true
		call_deferred("_resolve_pending_strikes")


# =========================================================================
# FSM core
# =========================================================================
func change_state(new_state: State) -> bool:
	if new_state == state:
		return false
	if not (new_state in LEGAL[state]):
		push_warning("BaseFighter: illegal transition %s -> %s" % [State.keys()[state], State.keys()[new_state]])
		return false
	var old := state
	_exit_state(old)
	if new_state != State.IDLE:
		guarding = false
	state = new_state
	state_frame = 0
	_enter_state(new_state)
	_play_state_anim()
	state_changed.emit(old, new_state)
	return true


func _enter_state(s: State) -> void:
	match s:
		State.IDLE:
			# One-shot reaction / release poses belong to the state that set them.
			_hitstun_anim = &""
			_grab_anim = &""
		State.ATTACK_STARTUP:
			velocity.x = 0.0
		State.ATTACK_ACTIVE:
			_hit_targets.clear()
			_set_hitbox_active(true)
			_poll_hitbox()      # immediate check: the Area2D only reports overlaps on the next physics frame
			if _attack_id in HEAVY_ATTACK_IDS:
				_puff(0.85, -float(facing))    # the planted heavy step kicks sand away from the plant
			if bool(_attack.get("low_profile", false)):
				_puff(1.2, -float(facing))     # the sweep drags a low sand fan off the planted foot
			var advance := float(_attack.get("advance", 0.0))
			if advance > 0.0:
				velocity.x = advance * float(facing)   # gap-closer: the active window carries him in
			_attack_became_active()
			_spawn_projectile()
		State.TAUNT:
			velocity.x = 0.0
			_taunt_slot = 0
		State.CROUCH:
			velocity.x = 0.0
			_apply_stance(true)
		State.KNOCKDOWN:
			_buffered = {}
			_puff(1.6)                 # heavy knockdown (17_seated_landing) sand burst
		State.HITSTUN:
			_buffered = {}
		State.KO:
			_buffered = {}
			died.emit()


func _exit_state(s: State) -> void:
	match s:
		State.ATTACK_ACTIVE:
			_set_hitbox_active(false)
		State.CROUCH:
			_apply_stance(false)
		State.GRAB:
			_release_grab_target()    # interrupted mid-hold: never leave a victim frozen


## PART XXIII C2: apex + air ticks + forward speed → the gravity and takeoff speed the rest
## of the FSM already reads. g = 8·h / T², v0 = 4·h / T (constant-gravity arc, T in seconds).
func _apply_jump_arc() -> void:
	var seconds: float = maxf(float(maxi(jump_air_ticks, 1)) / 60.0, 0.016)
	var apex_px: float = maxf(jump_apex_height, 0.0) * PX_PER_METRE
	gravity = 8.0 * apex_px / (seconds * seconds)
	jump_velocity = -4.0 * apex_px / seconds


## PART XXIII C3: sole height above the sand, in metres (0 when grounded).
func sole_height_m() -> float:
	return maxf(0.0, (SIM_FLOOR_Y - global_position.y) / PX_PER_METRE)


func _apply_gravity() -> void:
	if not is_on_floor():
		velocity.y += gravity * get_physics_process_delta_time()


# =========================================================================
# Grounded / crouch / jump
# =========================================================================
func _tick_grounded() -> void:
	_apply_gravity()
	if not is_on_floor():
		change_state(State.JUMP)
		return
	if command.grab:
		_start_grab()             # beats a held guard: the grab never enters receive_strike
		return
	if command.light:
		_start_attack(&"jab", _judge_beat())
		return
	if command.heavy:
		_start_attack(&"strong", _judge_beat())
		return
	if command.tump:
		_start_attack(&"tump", _judge_beat())
		return
	if command.upper_box:
		_start_attack(&"upper_box", _judge_beat())
		return
	if command.taunt:
		var b := _judge_beat()
		if change_state(State.TAUNT):
			_taunt_beat = b
			taunt_started.emit(b)   # risk/reward still undecided (§5 TODO)
		return
	if command.jump:
		velocity.y = jump_velocity
		# C2: forward travel is its own constant, not the walk speed. A neutral jump goes
		# straight up (move_x 0), a moving one latches its direction at takeoff.
		velocity.x = signf(command.move_x) * jump_forward_speed if absf(command.move_x) > 0.1 else 0.0
		# PART XXXV: remember the side this jump started on, so "did it clear him?" is measured
		# from the takeoff, not guessed from the landing.
		jump_passed_over = false
		_jump_side0 = 0.0
		if duel_opponent != null and is_instance_valid(duel_opponent):
			_jump_side0 = signf(global_position.x - duel_opponent.global_position.x)
		_puff(1.0)                                 # takeoff kick-up
		change_state(State.JUMP)
		return
	if command.crouch:
		change_state(State.CROUCH)
		return
	if command.guard:
		_set_guarding(true)
		velocity.x = 0.0                           # [TODO] confirm whether TS allows moving while guarding
		change_state(State.IDLE)
		return

	_set_guarding(false)
	# Always face the opponent; walking away backs up without turning your back, which is how
	# a 2D fighter reads. A lone fighter (no duel_opponent) still turns into its walk.
	if not _face_opponent() and absf(command.move_x) > 0.1:
		_set_facing(int(signf(command.move_x)))
	if absf(command.move_x) > 0.1:
		velocity.x = command.move_x * walk_speed
		_step_ticks += 1
		if _step_ticks % STEP_PUFF_TICKS == 0:
			_puff(0.32)                            # walking footfall
		change_state(State.WALK)
	else:
		_step_ticks = 0
		velocity.x = 0.0
		change_state(State.IDLE)


## PART XXXV — `&jump_cross=1`, second half of the rule: **a jump that CLEARED the body stays
## cleared.** (The first half — a grounded body cannot back-walk out from under a jump — lives
## in `TestArena._hold_back_walk()`, because that is the one place that runs after BOTH bodies
## have moved, so the rule can be measured rather than inferred.)
## While airborne, if this body's centre ends up on the other side of its opponent's centre from
## where it started, `jump_passed_over` latches. The landing resolver then finishes the crossing
## instead of deciding the side from the one-tick positions, which is what used to shove a clear
## jump back to the near side whenever the two centres finished a pixel apart.
var jump_cross_latch := false
var jump_passed_over := false
var _jump_side0 := 0.0


## The side of the opponent this body took off from (+1 = to its right), or 0.0 when there is no
## opponent. Read by the arena's landing resolver; never used while the flag is off.
func jump_takeoff_side() -> float:
	return _jump_side0


func _tick_crouch() -> void:
	_apply_gravity()
	velocity.x = 0.0
	_face_opponent()
	if not command.crouch:
		change_state(State.IDLE)


func _tick_jump() -> void:
	_apply_gravity()
	# PART XXXV: the crossing latch. It tests CENTRES, the same measure the landing resolver and
	# the PART XXXIV report use, and it only ever latches ONE way for this arc.
	if jump_cross_latch and not jump_passed_over and _jump_side0 != 0.0 \
			and duel_opponent != null and is_instance_valid(duel_opponent):
		if signf(global_position.x - duel_opponent.global_position.x) != _jump_side0:
			jump_passed_over = true
	# PART XXVI: the preview air swing ticks with the arc. Inert unless `&airswing=1` armed it.
	_tick_air_swing()
	# PART XXIII C4: facing is LOCKED for the whole arc — no mid-air mirror pop — and updated
	# once, here, on the frame the body lands, so a cross-up lands facing the opponent.
	if state_frame > 1 and velocity.y >= 0.0 and is_on_floor():
		change_state(State.IDLE)
		_face_opponent()


# =========================================================================
# PART XXVI (2026-12-06) — preview air mic swing (`&airswing=1`)
# =========================================================================
## Arm one swing per airtime. Called once by `MatchAirSwing` when the URL asked for the hook, so
## the flag is false in every normal match.
func arm_air_swing() -> void:
	qa_air_swing = true
	_aw_ticks_left = 0
	_aw_hit = false
	_aw_swings = 0


func _tick_air_swing() -> void:
	if not qa_air_swing:
		return
	if state_frame == qa_aw_start:
		# One swing per airtime, one hit per swing, and the facing is latched HERE.
		_aw_facing = facing
		_aw_ticks_left = maxi(qa_aw_active, 0)
		_aw_hit = false
		_aw_swings += 1
	if _aw_ticks_left > 0:
		_aw_poll()
		_aw_ticks_left -= 1


## The live swing volume in world space, or an empty rect while it is not active. Public so the
## QA overlay can draw exactly the rectangle that resolves contact.
func air_swing_rect() -> Rect2:
	if not qa_air_swing or _aw_ticks_left <= 0:
		return Rect2()
	var centre := global_position + Vector2(qa_aw_offset.x * float(_aw_facing), qa_aw_offset.y)
	return Rect2(centre - qa_aw_size * 0.5, qa_aw_size)


## The swing's own strike data. Damage and hitstun are TEMP values copied from J; knockback is
## zero so the swing never moves the defender and the crossing geometry stays readable.
func _aw_attack_data() -> Dictionary:
	var jab: Dictionary = attacks[&"jab"]
	return {
		"damage": int(jab["damage"]),
		"blocked_damage": int(jab["blocked_damage"]),
		"hitstun": int(jab["hitstun"]),
		"knockback": Vector2.ZERO,
		"knockdown": false,
		"hitbox_pos": qa_aw_offset, "hitbox_size": qa_aw_size,
	}


## Collect only, exactly like `_poll_hitbox()`: the strike is resolved after every fighter has
## ticked, through `receive_strike`, and `_aw_hit` is the swing's one-hit latch.
func _aw_poll() -> void:
	if _aw_hit:
		return
	var volume := air_swing_rect()
	if volume.size.x <= 0.0:
		return
	for node in get_tree().get_nodes_in_group("fighters"):
		var target := node as BaseFighter
		if target == null or target == self or target in _hit_targets:
			continue
		if not volume.intersects(target.hurt_rect()):
			continue
		_aw_hit = true
		_hit_targets.append(target)
		_pending_strikes.append({
			"target": target,
			"attack_id": &"jab",
			"attack": _aw_attack_data(),
			"input_beat": {},
			"contact_beat": _judge_beat(),
		})
		return


# =========================================================================
# Attacks
# =========================================================================
func _start_attack(id: StringName, beat: Dictionary) -> void:
	if not attacks.has(id):
		push_warning("BaseFighter: unknown attack '%s'" % id)
		return
	_attack_id = id
	_attack = attacks[id]
	_input_beat = beat                  # beat quality of the INPUT; contact quality is recorded separately
	_configure_hitbox(_attack)          # facing is latched here and not changed until the attack ends
	if not hype_requires_connect and bool(beat.get("on_beat", false)):
		_add_hype(ON_BEAT_HYPE)         # opt-in: award on trigger instead of on connect
	change_state(State.ATTACK_STARTUP)


func _tick_attack_startup() -> void:
	_apply_gravity()
	_buffer_attack_input()
	if state_frame >= int(_attack["startup"]):
		change_state(State.ATTACK_ACTIVE)


func _tick_attack_active() -> void:
	_apply_gravity()
	# An advancing strike coasts through its active window and plants on recovery.
	velocity.x = move_toward(velocity.x, 0.0, 2400.0 * get_physics_process_delta_time())
	_buffer_attack_input()
	_poll_hitbox()
	if state_frame >= int(_attack["active"]):
		change_state(State.ATTACK_RECOVERY)


func _tick_attack_recovery() -> void:
	_apply_gravity()
	# Plant after an advancing strike instead of sliding through the recovery.
	velocity.x = move_toward(velocity.x, 0.0, 2400.0 * get_physics_process_delta_time())
	_buffer_attack_input()
	# A surging fighter shakes off recovery 25% faster (integer ticks, never below 1).
	var recovery: int = int(_attack["recovery"])
	if is_hype_surging():
		recovery = maxi(1, int(round(float(recovery) * SURGE_RECOVERY_MULT)))
	if state_frame >= recovery:
		var next := _take_buffered_attack()
		if next.is_empty():
			change_state(State.IDLE)
		else:
			_start_attack(next["id"], next["beat"])


func _buffer_attack_input() -> void:
	var id: StringName = &""
	if command.light:
		id = &"jab"
	elif command.heavy:
		id = &"strong"
	elif command.tump:
		id = &"tump"
	elif command.upper_box:
		id = &"upper_box"
	if id != &"":
		_buffered = {"id": id, "tick": _tick_count, "beat": _judge_beat()}


func _take_buffered_attack() -> Dictionary:
	if _buffered.is_empty():
		return {}
	var fresh := _tick_count - int(_buffered["tick"]) <= INPUT_BUFFER_TICKS
	var out := _buffered if fresh else {}
	_buffered = {}
	return out


## Presentation/projectile hook, emitted once per active window. The strike itself already
## exists in `_attack`; the arena only needs the cue for cones, note trails and 3D props.
func _attack_became_active() -> void:
	attack_became_active.emit(self, _attack_id)


## Spawn the move's travelling wave, if it declares one. The projectile owns its collision
## check and calls back through `receive_strike`, so the shared damage/guard/parry rules
## still decide the outcome.
func _spawn_projectile() -> void:
	var spec: Dictionary = _attack.get("projectile", {})
	if spec.is_empty():
		return
	var parent := get_parent()
	if parent == null:
		return
	var wave := PROJECTILE_SCRIPT.new()
	parent.add_child(wave)
	wave.launch(self, spec, facing)
	projectile_spawned.emit(self, _attack_id, wave)


func _configure_hitbox(a: Dictionary) -> void:
	var size: Vector2 = a["hitbox_size"]
	var pos: Vector2 = a["hitbox_pos"]
	(hit_shape.shape as RectangleShape2D).size = size
	hit_shape.position = Vector2(pos.x * facing, pos.y)


func _set_hitbox_active(on: bool) -> void:
	hitbox.set_deferred("monitoring", on)
	hit_shape.set_deferred("disabled", not on)


## Strike volume in world space. Public so the arena can draw the strike smear exactly over
## the volume that resolves contact (presentation only; never read by combat).
func attack_volume() -> Rect2:
	return _hitbox_rect()


## True when this attack should get the arena's generic strike smear. False for the moves
## that carry their own pose art, so a drawn clap or kick is not doubled by a smear.
func shows_strike_tell() -> bool:
	return not (_attack_id in _no_strike_tell)


## Strike volume, in world space, from the attack data and the latched facing.
func _hitbox_rect() -> Rect2:
	var size: Vector2 = _attack.get("hitbox_size", Vector2.ZERO)
	var pos: Vector2 = _attack.get("hitbox_pos", Vector2.ZERO)
	var centre := global_position + Vector2(pos.x * facing, pos.y)
	return Rect2(centre - size * 0.5, size)


## Body rectangle opponents can hit. Simulation shape, independent of the sprite.
func hurt_rect() -> Rect2:
	# The drill's proposed sprite box wins while it is set; it is empty by default.
	if hurt_override.size.x > 0.0 and hurt_override.size.y > 0.0:
		return Rect2(global_position + hurt_override.position, hurt_override.size)
	# A low-profile move (Likkle Moore's footwork sweep) ducks the whole hurtbox for the
	# committed window, so a high jab whiffs over him while the sweep trips the opponent.
	var low := state == State.CROUCH or (state in [State.ATTACK_STARTUP, State.ATTACK_ACTIVE,
		State.ATTACK_RECOVERY] and bool(_attack.get("low_profile", false)))
	var size := crouch_size if low else stand_size
	return Rect2(global_position + Vector2(-size.x * 0.5, -size.y), size)


## Collect only. Damage is applied after all fighters tick (no node-order advantage).
## Uses rectangle overlap rather than Area2D overlap so a one-tick active window still lands:
## Area2D monitoring changes only refresh on the next physics frame, which is why contacts
## were being missed on the first active tick.
func _poll_hitbox() -> void:
	var volume := _hitbox_rect()
	for node in get_tree().get_nodes_in_group("fighters"):
		var target := node as BaseFighter
		if target == null or target == self or target in _hit_targets:
			continue
		if not volume.intersects(target.hurt_rect()):
			continue
		_hit_targets.append(target)             # one hit per strike
		_pending_strikes.append({
			"target": target,
			"attack_id": _attack_id,
			"attack": _attack,
			"input_beat": _input_beat,
			"contact_beat": _judge_beat(),      # separate from collision result (§5)
		})


func _resolve_pending_strikes() -> void:
	_resolve_queued = false
	var strikes := _pending_strikes
	_pending_strikes = []
	for s in strikes:
		var target := s["target"] as BaseFighter
		if not is_instance_valid(target):
			continue
		var result := target.receive_strike(self, s)
		var ignored := bool(result.get("ignored", false))
		var stop := KO_HITSTOP_TICKS if result.get("ko", false) else int(HITSTOP_TICKS.get(s["attack_id"], 6))
		if bool(result.get("counter", false)):
			# A counter keeps the 6-tick freeze and pays its extra weight in shake and the
			# arena's comic impact frame instead of a longer hit-stop.
			stop = maxi(stop, HITSTOP_COUNTER)
		if not ignored:
			_apply_hitstop(stop)
			target._apply_hitstop(stop)
			if bool(result.get("counter", false)):
				camera_shake_requested.emit(SHAKE_HEAVY * 1.4, SHAKE_SECONDS)
			else:
				camera_shake_requested.emit(SHAKE_LIGHT if stop <= 4 else SHAKE_HEAVY, SHAKE_SECONDS)
		if hype_requires_connect and bool((s["input_beat"] as Dictionary).get("on_beat", false)):
			_add_hype(ON_BEAT_HYPE)
		strike_resolved.emit(self, target, result)


func _apply_hitstop(ticks: int) -> void:
	_hitstop_frames = maxi(_hitstop_frames, ticks)


## Two-tick white/gold (or green/gold, on-beat) brighten on the struck body.
## Called by the arena from `strike_resolved`; presentation only.
func flash_impact(on_beat: bool) -> void:
	_impact_flash_ticks = IMPACT_FLASH_TICKS
	set_hit_flash(1.0)
	if sprite != null:
		sprite.modulate = IMPACT_FLASH_ONBEAT if on_beat else IMPACT_FLASH_PLAIN


# =========================================================================
# Sand stage presentation (cosmetic — AGENTS.md §9)
# =========================================================================
## One sand puff at the feet. Uses the Dust CPUParticles2D child when it exists, so
## the base scene still works without stage art. Strength 0.3 = footfall, 1.0 = jump
## takeoff, 1.6 = heavy knockdown.
## `push_x` biases the burst away from a planted foot or a slide instead of firing it straight
## up, so a heavy step and a skid throw sand backwards the way the sand yard reads.
func _puff(strength: float, push_x: float = 0.0) -> void:
	if dust == null:
		return
	dust.amount = mini(int(clampf(6.0 + 16.0 * strength, 6.0, 40.0)), MAX_PUFF_PARTICLES)
	dust.initial_velocity_min = 24.0 + 26.0 * strength
	dust.initial_velocity_max = 74.0 + 96.0 * strength
	if is_zero_approx(push_x):
		dust.direction = Vector2(0.0, -1.0)
	else:
		dust.direction = Vector2(signf(push_x) * 0.86, -0.5).normalized()
	dust.restart()
	dust.emitting = true


func _emit_landing_dust() -> void:
	var grounded := is_on_floor()
	if grounded and not _was_on_floor and _fall_speed > LANDING_PUFF_MIN_SPEED:
		_puff(clampf(_fall_speed / 1200.0, 0.5, 1.8))
	_was_on_floor = grounded


## Sand dragged up by a body sliding on the ground (blockstun shove, hitstun skid, thrown
## landing, knockdown). Rate-limited in ticks so a 36-tick skid leaves a short trail.
func _slide_puff() -> void:
	if _slide_puff_ticks > 0:
		_slide_puff_ticks -= 1
		return
	if not is_on_floor() or absf(velocity.x) < SLIDE_PUFF_SPEED:
		return
	_slide_puff_ticks = SLIDE_PUFF_TICKS
	_puff(clampf(absf(velocity.x) / 900.0, 0.35, 1.2))


## Rare bird splatter (AGENTS.md §9). A brief comedic flinch only: no damage and no
## strike resolution. Returns false when the fighter is downed, mid-air or already
## recovering, in which case the drop keeps falling and may splat the sand instead.
func receive_splatter(source_x: float) -> bool:
	if state in [State.KO, State.KNOCKDOWN] or not is_on_floor():
		return false
	velocity.x = signf(global_position.x - source_x) * 70.0
	_begin_stun(SPLATTER_STUN_TICKS, false)
	camera_shake_requested.emit(SHAKE_LIGHT * 0.5, 0.08)
	return true


func _add_hype(amount: int) -> void:
	if _surge_ticks > 0:
		return                          # the meter is held full until the surge expires
	var before := hype
	hype = clampi(hype + amount, 0, HYPE_MAX)
	if hype != before:
		hype_changed.emit(hype, HYPE_MAX)
	# 50 % is a crowd reaction of its own; 100 % escalates into the surge.
	if not _half_hype_awarded and hype >= int(HYPE_MAX * 0.5):
		_half_hype_awarded = true
		hype_milestone_reached.emit(50)
	if hype >= HYPE_MAX:
		_start_hype_surge()


## A full Crowd Hype meter: boost now, hold the bar at 100, reset to 0 when it expires.
func _start_hype_surge() -> void:
	_surge_ticks = HYPE_SURGE_TICKS
	hype_surge_started.emit(HYPE_SURGE_TICKS / 60.0)
	camera_shake_requested.emit(SHAKE_LIGHT, SHAKE_SECONDS)


func is_hype_surging() -> bool:
	return _surge_ticks > 0


func hype_surge_seconds_left() -> float:
	return _surge_ticks / 60.0


# =========================================================================
# Taunt — plays the skank pose; an on-beat completion awards hype
# =========================================================================
func _tick_taunt() -> void:
	_apply_gravity()
	# A multi-pose taunt advances on its own beat, so the groove leans back and then settles
	# into the skank loop instead of holding one drawing for the whole commitment.
	var slot := _taunt_slot_for()
	if slot != _taunt_slot:
		_taunt_slot = slot
		_play_state_anim()
	if state_frame >= TAUNT_TICKS:
		var on_beat := bool(_taunt_beat.get("on_beat", false))
		if on_beat:
			_add_hype(ON_BEAT_HYPE)       # [TODO] amount and interruptibility
		if _taunt_hype > 0:
			_add_hype(_taunt_hype)        # L!ckshot / L!kkle Moore: the skank builds the meter
		if _taunt_callout_enabled:
			taunt_callout.emit(self)
		_taunt_beat = {}
		change_state(State.IDLE)
		taunt_finished.emit(on_beat)


# =========================================================================
# Grab / directional throw / throw break (AGENTS.md §9 item 18)
# =========================================================================
## Grab start: a 5-tick reach window, then the 96 px check. The attempt is fast enough
## that a held guard has no answer — nothing in this path enters receive_strike.
func _start_grab() -> void:
	_grab_target = null
	_grab_hold = 0
	_grab_recovery = 0
	velocity.x = 0.0
	change_state(State.GRAB)


func _tick_grab() -> void:
	_apply_gravity()
	if _grab_recovery > 0:
		# Recovery keeps the break shove: it decays instead of snapping to zero.
		velocity.x = move_toward(velocity.x, 0.0, STUN_FRICTION * get_physics_process_delta_time())
		_grab_recovery -= 1
		if _grab_recovery == 0:
			change_state(State.IDLE)
		return
	velocity.x = 0.0
	if _grab_target == null or not is_instance_valid(_grab_target) \
			or _grab_target.state != State.GRABBED:
		_grab_target = null              # the hold ended by other means (reset, break, KO)
		if state_frame >= GRAB_STARTUP_TICKS:
			var victim := _find_grab_target()
			if victim != null:
				_begin_grab_hold(victim)
			else:
				_grab_recovery = _grab_recovery_ticks   # a whiffed grab still commits
		return
	_grab_hold += 1
	_hold_target_in_place()
	if _grab_hold >= _grab_hold_ticks:
		_throw_target()


## Closest standing, in-front opponent inside the grab reach.
func _find_grab_target() -> BaseFighter:
	var best: BaseFighter = null
	for node in get_tree().get_nodes_in_group("fighters"):
		var other := node as BaseFighter
		if other == null or other == self:
			continue
		if other.state in [State.KO, State.KNOCKDOWN, State.THROWN, State.GRABBED]:
			continue
		if not other.is_on_floor():
			continue
		var offset := other.global_position.x - global_position.x
		if offset * float(facing) < -12.0 or absf(offset) > GRAB_RANGE:
			continue
		return other
	return best


func _begin_grab_hold(victim: BaseFighter) -> void:
	if not victim.begin_grabbed(self):
		_grab_recovery = _grab_recovery_ticks
		return
	_grab_target = victim
	_grab_hold = 0
	grab_connected.emit(self, victim)


func _hold_target_in_place() -> void:
	var victim := _grab_target
	victim.global_position.x = clampf(global_position.x + float(facing) * GRAB_HOLD_GAP,
		STAGE_LEFT, STAGE_RIGHT)
	victim.global_position.y = global_position.y
	victim.velocity = Vector2.ZERO
	victim._set_facing(-facing)


## Holding back spins them behind (corner escape); forward or neutral hurls them across
## the sand towards the speaker stacks.
func _throw_target() -> void:
	var victim := _grab_target
	_grab_target = null
	_grab_recovery = _grab_recovery_ticks
	if victim == null or not is_instance_valid(victim):
		return
	var holding_back := absf(command.move_x) > 0.1 and signf(command.move_x) != float(facing)
	if holding_back:
		_add_hype(THROW_BACK_HYPE)
		victim.receive_back_throw(self, _throw_back_damage)
		throw_connected.emit(self, victim, &"back")
	else:
		_add_hype(THROW_FORWARD_HYPE)
		victim.receive_forward_throw(self, _throw_forward_damage)
		throw_connected.emit(self, victim, &"forward")
		# The forward release reads as the drawn double-palm shove: the same pose as the
		# throw break, held through the grab recovery (AGENTS.md §9 item 33).
		_grab_anim = StringName(_state_anims.get("throw_release", &""))
		_play_state_anim()


func _release_grab_target() -> void:
	var victim := _grab_target
	_grab_target = null
	if victim != null and is_instance_valid(victim) and victim.state == State.GRABBED:
		victim.released_from_grab()


# ---- victim side -------------------------------------------------------------
## Called by the attacker. Refuses when the victim cannot be held.
func begin_grabbed(attacker: BaseFighter) -> bool:
	if state in [State.KO, State.KNOCKDOWN, State.THROWN, State.GRABBED]:
		return false
	_set_hitbox_active(false)
	_buffered = {}
	_grabbed_by = attacker
	_grab_tech_ticks = GRAB_TECH_TICKS
	velocity = Vector2.ZERO
	guarding = false
	if not change_state(State.GRABBED):
		_grabbed_by = null
		return false
	return true


func _tick_grabbed() -> void:
	velocity = Vector2.ZERO
	if _grab_tech_ticks > 0:
		_grab_tech_ticks -= 1
		if command.grab:
			_tech_throw()
			return
	if _grabbed_by == null or not is_instance_valid(_grabbed_by) \
			or _grabbed_by.state != State.GRAB:
		_grabbed_by = null
		change_state(State.IDLE)


## Throw break: both fighters shove apart with no damage. The arena flashes the spark.
func _tech_throw() -> void:
	var attacker := _grabbed_by
	_grabbed_by = null
	_grab_tech_ticks = 0
	if attacker != null and is_instance_valid(attacker):
		attacker._on_throw_broken()
		throw_broken.emit(attacker, self)
	velocity.x = -float(facing) * THROW_BREAK_PUSH
	# Both fighters shove apart: the breaker plays the drawn double-palm shove if the
	# roster has one, otherwise the old hitstun frame (AGENTS.md §9 item 33).
	_hitstun_anim = StringName(_state_anims.get("throw_break", &""))
	_begin_stun(THROW_BREAK_STUN, false)


func _on_throw_broken() -> void:
	_grab_target = null
	_grab_recovery = _grab_recovery_ticks
	velocity.x = -float(facing) * THROW_BREAK_PUSH
	# The attacker is still in State.GRAB during recovery, so its shove pose comes from the
	# grab-state override rather than from hitstun.
	_grab_anim = StringName(_state_anims.get("throw_break", &""))
	_play_state_anim()
	camera_shake_requested.emit(SHAKE_LIGHT, SHAKE_SECONDS)


func released_from_grab() -> void:
	_grabbed_by = null
	_grab_tech_ticks = 0
	if state == State.GRABBED:
		change_state(State.IDLE)


func receive_forward_throw(attacker: BaseFighter, damage: int) -> void:
	var dir := _throw_dir_from(attacker)
	_grabbed_by = null
	_grab_tech_ticks = 0
	_wall_bounced = false
	var ko := _take_throw_damage(damage)
	global_position.x = clampf(global_position.x, STAGE_LEFT, STAGE_RIGHT)
	var launch: Vector2 = attacker._throw_forward_launch if attacker != null else THROW_LAUNCH
	velocity = Vector2(launch.x * dir, launch.y)
	_puff(0.9, -dir)                         # launch kick-up along the throw
	if ko:
		change_state(State.KO)
		return
	change_state(State.THROWN)


func receive_back_throw(attacker: BaseFighter, damage: int) -> void:
	var dir := _throw_dir_from(attacker)
	_grabbed_by = null
	_grab_tech_ticks = 0
	_wall_bounced = true           # a spinback is a corner escape, not a wall slam
	var ko := _take_throw_damage(damage)
	# Spun around and dropped behind the attacker.
	global_position.x = clampf(attacker.global_position.x - dir * GRAB_HOLD_GAP,
		STAGE_LEFT, STAGE_RIGHT)
	var launch: Vector2 = attacker._throw_back_launch if attacker != null else THROW_BACK_LAUNCH
	velocity = Vector2(-dir * launch.x, launch.y)
	if ko:
		change_state(State.KO)
		return
	change_state(State.THROWN)


func _throw_dir_from(attacker: BaseFighter) -> float:
	var dir := float(attacker.facing)
	return dir if dir != 0.0 else 1.0


func _take_throw_damage(amount: int) -> bool:
	health = maxi(0, health - amount)
	health_changed.emit(health, max_health)
	return health == 0


func _tick_thrown() -> void:
	_apply_gravity()
	velocity.x = move_toward(velocity.x, 0.0, 120.0 * get_physics_process_delta_time())
	_slide_puff()
	_check_speaker_wall()
	if state_frame == THROW_SPIN_TICKS:
		_play_state_anim()        # launched -> tumble
	if state_frame > 4 and is_on_floor():
		change_state(State.KNOCKDOWN)


## Speaker-Stack Bounce: an airborne thrown fighter that reaches a stack slams it,
## takes the bonus damage, shakes the camera and comes back onto the sand.
func _check_speaker_wall() -> void:
	if _wall_bounced or is_on_floor():
		return
	# The body stops a fraction short of the collision face, so allow a small margin.
	var side := 0
	if global_position.x <= STAGE_LEFT + 2.0:
		side = -1
	elif global_position.x >= STAGE_RIGHT - 2.0:
		side = 1
	if side == 0:
		return
	_wall_bounced = true
	global_position.x = clampf(global_position.x, STAGE_LEFT, STAGE_RIGHT)
	# The wall collision may already have zeroed velocity.x, so bounce off the side that
	# was hit rather than off the incoming sign.
	var speed := absf(velocity.x)
	velocity.x = -float(side) * maxf(speed * WALL_SLAM_BOUNCE, 220.0)
	velocity.y = minf(velocity.y, -200.0)      # pop back up off the stack
	var ko := _take_throw_damage(WALL_SLAM_BONUS)
	_puff(1.4, -float(side))                 # sand blasted off the speaker stack
	speaker_slam_triggered.emit(self, side)
	camera_shake_requested.emit(SHAKE_HEAVY * 1.5, 0.26)
	if ko:
		change_state(State.KO)


# =========================================================================
# Taking hits / block
# =========================================================================
func receive_strike(attacker: BaseFighter, strike: Dictionary) -> Dictionary:
	if state == State.KO or state == State.KNOCKDOWN:
		return {"ignored": true}               # [TODO] confirm TS rule for hits on downed fighters
	# PART XXI P2: a struck fighter turns to the strike. `_face_opponent()` only runs in the
	# turnable states, and HITSTUN/KNOCKDOWN/KO are not among them, so a defender who had been
	# crossed up (a jump-over, a throw, a wall bounce) kept his old facing through the whole
	# reaction and the drawing showed him facing away. This latches the facing toward the
	# attacker before the state change, so every reaction drawing — hitstun, block, recoil,
	# knockdown, K.O. — points at the opponent. Presentation only: the directional-guard check
	# above already ran on the pre-resolution snapshot, so cross-ups still beat a guard and no
	# damage, hitstun, knockback, hitbox or timing value reads this.
	_face_attacker(attacker)

	# Counter-hit flag, read before this strike changes the state: striking a fighter that is
	# still committed to its own startup/active window is a counter. Feedback only — damage,
	# knockback and stun are unchanged (AGENTS.md §9 item 41).
	var counter := is_counterable()
	var a: Dictionary = strike["attack"]
	var away := signf(global_position.x - attacker.global_position.x)
	if away == 0.0:
		away = float(attacker.facing)
	# Directional guard, decided from the pre-resolution snapshot.
	var blocked := _snap_guarding \
		and signf(attacker.global_position.x - global_position.x) == float(facing)
	# Record Static Parry: the guard was tapped on the beat, so the strike is negated.
	if blocked and _parry_window_open():
		return _resolve_static_parry(attacker, strike)

	var base: int = int(a["blocked_damage"]) if blocked else int(a["damage"])
	var on_beat := bool((strike["input_beat"] as Dictionary).get("on_beat", false))
	# The 100% Hype Surge multiplies the attacker's damage before the on-beat bonus, so a
	# surging on-beat strike is 1.20 x 1.15. On-beat still applies to chip damage too.
	var surge_mult: float = SURGE_DAMAGE_MULT if attacker.is_hype_surging() else 1.0
	var dmg: int = roundi(base * surge_mult * (ON_BEAT_DAMAGE_MULT if on_beat else 1.0))
	health = maxi(0, health - dmg)
	health_changed.emit(health, max_health)

	var kb: Vector2 = a["knockback"]
	# Punish: the strike landed while the target was committed to an attack or a taunt. Read
	# from the pre-resolution state, because every branch below already switches it.
	var punish := state in [State.ATTACK_STARTUP, State.ATTACK_ACTIVE, State.ATTACK_RECOVERY,
		State.TAUNT]
	var result := {
		"blocked": blocked, "damage": dmg, "ko": false, "on_beat": on_beat,
		"punish": punish,
		"counter": counter,
		"attacker_surge": attacker.is_hype_surging(),
		"attack_id": strike["attack_id"],
		"input_beat": strike["input_beat"],
		"contact_beat": strike["contact_beat"],
	}

	if health == 0:
		result["ko"] = true
		velocity = Vector2(kb.x * away, kb.y)
		change_state(State.KO)
	elif blocked:
		velocity = Vector2(BLOCK_PUSHBACK * away, 0.0)
		_begin_stun(BLOCKSTUN_TICKS, true, strike["attack_id"])
	elif bool(a["knockdown"]):
		velocity = Vector2(kb.x * away, kb.y)
		change_state(State.KNOCKDOWN)
	else:
		velocity = Vector2(kb.x * away, kb.y)
		_begin_stun(int(a["hitstun"]), false, strike["attack_id"])
	return result


## Turn to face `attacker` in place, through the normal facing entry so `<anim>_left` art and
## the mirrored sprite stay in one authority (`_set_facing` re-plays the current state's anim).
func _face_attacker(attacker: BaseFighter) -> void:
	if attacker == null or not is_instance_valid(attacker):
		return
	var dx: float = attacker.global_position.x - global_position.x
	if is_zero_approx(dx):
		return
	_set_facing(1 if dx > 0.0 else -1)


## True while the current guard was pressed inside the beat judgement window.
func _parry_window_open() -> bool:
	if not bool(_guard_beat.get("on_beat", false)):
		return false
	return _tick_count - _guard_pressed_tick <= PARRY_WINDOW_TICKS


## Record Static Parry: no chip damage, no blockstun for the defender; the attacker is
## left stunned and the defender gains hype.
func _resolve_static_parry(attacker: BaseFighter, strike: Dictionary) -> Dictionary:
	_add_hype(PARRY_HYPE)
	_parry_flash_ticks = 8          # 3D proxy: gold rim + vinyl burst
	camera_shake_requested.emit(SHAKE_HEAVY, SHAKE_SECONDS)
	static_parry_triggered.emit(self, attacker)
	attacker._take_parry_stun(PARRY_ATTACKER_STUN_TICKS)
	return {
		"blocked": true, "parried": true, "damage": 0, "ko": false, "on_beat": false,
		"attacker_surge": attacker.is_hype_surging(),
		"attack_id": strike.get("attack_id", &""),
		"input_beat": strike.get("input_beat", {}),
		"contact_beat": strike.get("contact_beat", {}),
	}


func _take_parry_stun(ticks: int) -> void:
	velocity.x = 0.0
	_buffered = {}
	_begin_stun(ticks, false)


func _begin_stun(frames: int, is_block: bool, attack_id: StringName = &"") -> void:
	_stun_frames = frames
	_stun_is_block = is_block
	# Presentation only: with the 2D match art on, the hit's weight picks the reaction
	# drawing. Without it this is `&""` and HITSTUN plays exactly the frame it always did.
	_hitstun_anim = _match_2d_reaction(attack_id, is_block)
	if state == State.HITSTUN:
		state_frame = 0
		_play_state_anim()
	else:
		change_state(State.HITSTUN)


func _tick_hitstun() -> void:
	_apply_gravity()
	velocity.x = move_toward(velocity.x, 0.0, STUN_FRICTION * get_physics_process_delta_time())
	_slide_puff()
	if state_frame >= _stun_frames:
		change_state(State.IDLE)


func _tick_knockdown() -> void:
	_apply_gravity()
	velocity.x = move_toward(velocity.x, 0.0, STUN_FRICTION * get_physics_process_delta_time())
	_slide_puff()
	if state_frame >= KNOCKDOWN_FALL_TICKS and is_on_floor():
		change_state(State.IDLE)


## True while this fighter is committed to a strike it has not recovered from: a contact here
## is a counter-hit. Presentation/feedback only — no rule reads it.
func is_counterable() -> bool:
	return state == State.ATTACK_STARTUP or state == State.ATTACK_ACTIVE


func _tick_ko() -> void:
	_apply_gravity()
	velocity.x = move_toward(velocity.x, 0.0, STUN_FRICTION * get_physics_process_delta_time())


# =========================================================================
# Helpers
# =========================================================================
func _judge_beat() -> Dictionary:
	if beat_service == null:
		return {"available": false}
	var j := beat_service.judge()
	j["available"] = true
	return j


## Match-controller reset for a new round. This is deliberately not a gameplay transition,
## so it clears a KO/hitstun state without going through the LEGAL table; no combat tick can
## reach it because the round controller owns the call.
func reset_for_round(at: Vector2) -> void:
	_set_hitbox_active(false)
	_hit_targets.clear()
	_pending_strikes.clear()
	_resolve_queued = false
	_buffered = {}
	_press_ttl.clear()          # a new round never opens with last round's queued press
	_stun_frames = 0
	_stun_is_block = false
	_hitstop_frames = 0
	_impact_flash_ticks = 0
	set_hit_flash(0.0)
	if sprite != null:
		sprite.modulate = Color.WHITE
	_surge_ticks = 0
	_half_hype_awarded = false
	# PART XXVI: a new round starts with no swing in flight (the hook itself stays armed).
	_aw_ticks_left = 0
	_aw_hit = false
	_guard_beat = {}
	_guard_pressed_tick = -999
	guarding = false
	_guard_ticks = 0
	_guard_recovering = false
	_hitstun_anim = &""
	_grab_anim = &""
	_celebrate_ticks = 0
	_taunt_slot = -1
	_grab_target = null
	_grab_hold = 0
	_grab_recovery = 0
	_grabbed_by = null
	_grab_tech_ticks = 0
	_wall_bounced = false
	velocity = Vector2.ZERO
	global_position = at
	health = max_health
	hype = 0
	var old := state
	if old != State.IDLE:
		_exit_state(old)
		state = State.IDLE
		state_frame = 0
		_enter_state(State.IDLE)
		_play_state_anim()
		state_changed.emit(old, State.IDLE)
	health_changed.emit(health, max_health)
	hype_changed.emit(hype, HYPE_MAX)


## For a match controller or the arena's auto-face step. Ignored mid-attack: the attack's
## facing is latched at `_configure_hitbox()` and must never flip once the strike is armed.
func face_toward(x: float) -> void:
	if state in TURNABLE_STATES:
		_set_facing(1 if x >= global_position.x else -1)


## Face `duel_opponent` while in a neutral, turnable state. Returns false when there is
## nobody to face, so the caller can fall back to its walk direction.
func _face_opponent() -> bool:
	if duel_opponent == null or not is_instance_valid(duel_opponent):
		return false
	if not (state in TURNABLE_STATES):
		return true                     # committed: keep the latching state's own facing
	var dx: float = duel_opponent.global_position.x - global_position.x
	if is_zero_approx(dx):
		return true                     # exactly stacked: no side to pick, keep the latch
	_set_facing(int(signf(dx)))
	return true


## Public facing entry (playtest fix 2026-11-24, issue 1 step 4). `+1` faces +X, `-1` faces
## −X. The 3D proxy reads `facing` every frame and rotates its `VisualPivot`; the root stays
## unrotated and the AnimationPlayer targets are never touched. Also used to seed P1 (+1)
## and P2 (−1) at spawn.
func set_facing(dir: int) -> void:
	if dir == 0:
		return
	_set_facing(1 if dir > 0 else -1)


## Facing turn. `<anim>_left` art wins when it exists; otherwise `_play_state_anim()` mirrors
## the sprite so the turn is still visible (owner playtest, 2026-11-17). The 3D path never
## mirrors: it rotates `VisualPivot`, which keeps the mic in the same hand on both sides.
func _set_facing(dir: int) -> void:
	if dir == 0 or dir == facing:
		return
	facing = dir
	_play_state_anim()


## 3D presentation hand-off (AGENTS.md §9 item 43). The fighter keeps running its 2D FSM;
## only the drawing layer moves to the 3D proxy, so hitboxes, hurtboxes, input buffering and
## beat judgement are untouched. Turning it off restores the 2D sprite exactly as it was.
func set_3d_presentation(on: bool) -> void:
	_presentation_3d = on
	if sprite != null:
		sprite.visible = not on
	if shadow != null:
		shadow.visible = not on
	if dust != null:
		dust.visible = not on


func is_3d_presentation() -> bool:
	return _presentation_3d


## Time-of-day shadows: the arena points every contact shadow away from the light source and
## stretches it for a low sun. Presentation only.
func set_light(dir: float, stretch: float) -> void:
	if shadow == null:
		return
	shadow.light_dir = dir
	shadow.stretch = stretch


## Cache the Sprite's ShaderMaterial. A scene without the rim shader still runs: every push
## below becomes a no-op instead of an error.
func _cache_rim_material() -> void:
	_rim_material = null
	if sprite == null:
		return
	_rim_material = sprite.material as ShaderMaterial
	if _rim_material != null and _rim_material.shader == null:
		_rim_material = null


## Push the cached rim state to the sprite shader.
func _push_rim() -> void:
	if _rim_material == null:
		return
	_rim_material.set_shader_parameter("rim_colour", rim_a)
	_rim_material.set_shader_parameter("rim_colour_b", rim_b)
	_rim_material.set_shader_parameter("rim_strength", rim_strength)
	_rim_material.set_shader_parameter("bounce_strength", rim_bounce)
	_rim_material.set_shader_parameter("light_uv", rim_light_uv)
	_push_rim_facing()


## AnimatedSprite2D mirrors the frame for a facing turn, which mirrors the alpha gradient too.
## The shader undoes that with `sprite_facing`, so the rim stays on the stage's light side.
func _push_rim_facing() -> void:
	if _rim_material == null or sprite == null:
		return
	_rim_material.set_shader_parameter("sprite_facing", -1.0 if sprite.flip_h else 1.0)


## Stage lighting for the 2.5D pass (AGENTS.md §9 item 41). `a`/`b` are the two rim colours
## blended across the silhouette (golden-amber at Sunset, cyan/magenta at Night), `strength`
## is the rim energy, `light_uv` points *toward* the light in texture UV space, and `bounce`
## is the warm sand bounce on the lower legs and Clarks. Presentation only.
func set_rim_light(a: Color, b: Color, strength: float, light_uv: Vector2, bounce: float) -> void:
	rim_a = a
	rim_b = b
	rim_strength = clampf(strength, 0.0, 2.0)
	rim_light_uv = light_uv
	rim_bounce = clampf(bounce, 0.0, 1.0)
	_push_rim()


## White/gold impact-flash uniform, driven alongside the `sprite.modulate` flash.
func set_hit_flash(value: float) -> void:
	if _rim_material == null:
		return
	_rim_material.set_shader_parameter("hit_flash", clampf(value, 0.0, 1.0))


func _set_guarding(v: bool) -> void:
	if v == guarding:
		return
	guarding = v
	_guard_ticks = 0
	_guard_recovering = not v      # releasing the guard plays the mic-defence recovery
	if v:
		# Remember the beat quality of this guard press for the Record Static Parry.
		_guard_beat = _judge_beat()
		_guard_pressed_tick = _tick_count
	_play_state_anim()


## Guard uses the selected mic-defence frames: brace in, hold, release.
func _guard_anim() -> StringName:
	if guarding:
		return &"guard_entry" if _guard_ticks < GUARD_ENTRY_TICKS else &"block"
	if _guard_recovering and _guard_ticks < GUARD_RECOVERY_TICKS:
		return &"guard_recovery"
	return &"idle"


## Which pose of a multi-pose taunt is showing right now, or -1 for a one-pose taunt.
func _taunt_slot_for() -> int:
	if _taunt_sequence.size() <= 1:
		return -1
	var count := _taunt_sequence.size()
	return mini(int(float(state_frame) / float(TAUNT_TICKS) * float(count)), count - 1)


## Taunt pose for the current tick: the roster's sequence when it has one, else `skank`.
func _taunt_anim() -> StringName:
	if _taunt_sequence.is_empty():
		return &"skank"
	var slot := maxi(_taunt_slot_for(), 0)
	return StringName(_taunt_sequence[clampi(slot, 0, _taunt_sequence.size() - 1)])


## Round win / 100 % Hype Surge celebration. Presentation only: the collision body, the
## hurtbox and the FSM are untouched, and the pose only shows while the fighter is in a
## neutral state so an attack drawing is never hidden by it.
func play_celebration(ticks: int = 150) -> void:
	if _celebrate_anim == &"" or sprite == null or sprite.sprite_frames == null \
			or not sprite.sprite_frames.has_animation(_celebrate_anim):
		return
	_celebrate_ticks = maxi(_celebrate_ticks, ticks)
	_play_state_anim()


func _on_hype_surge_pose(_seconds: float) -> void:
	play_celebration(60)


func _apply_stance(crouching: bool) -> void:
	var size := crouch_size if crouching else stand_size
	(body_shape.shape as RectangleShape2D).size = size
	body_shape.position.y = -size.y * 0.5
	(hurt_shape.shape as RectangleShape2D).size = size + Vector2(10, 10)
	hurt_shape.position.y = -size.y * 0.5


## SpriteFrames animation names expected (missing ones are skipped silently):
## idle, walk, jump, crouch, guard_entry, block, guard_recovery, jab,
## sparta_startup, sparta_active, sparta_recovery, hitstun, knockdown, ko, skank.
## The scene also carries the pack's unused poses (launched, tumble, salute, dizzy,
## fire_air, fire_ground) and the lightah prototype for later wiring.
## Left-facing attempts <name>_left first; no such art exists yet, so it falls back.
## Fallback for a roster fighter whose sheet has no art for this state (Lickshot ships one
## portrait). Without it the sprite silently keeps the previous frame and a CPU attack reads
## as a ghost hit.
func _fallback_anim() -> StringName:
	for candidate in [&"idle", &"walk", &"jump", &"block"]:
		if sprite.sprite_frames.has_animation(candidate):
			return candidate
	return &""


## STEP 2 (2026-12-03): the real match's K plays the same eight pitcher drawings the drill and
## the gym play. One flag reverts it (`FighterRoster.USE_PITCHER_BOX_CHAIN`); with it off this
## function returns before touching anything and the shipped 12/14 triple plays exactly as it
## did at 4e824a7. The tick table, pivots and figure heights are the drill's own A · 3222 data;
## nothing is re-timed here — the attack's 9 / 4 / 18 still comes from the move table.
##
## Only the drawing changes. The 2D sprite — and the `FighterBillboard3D` that mirrors it —
## receive the frame; hitboxes, hurtboxes, input, beats and the 3D skinned body are untouched.
var _box_chain_frames: SpriteFrames = null
var _box_chain_index: int = -1


## 1-based combat tick of the running attack, the same arithmetic `BoxDrill.combat_tick` uses:
## startup is `state_frame`, active adds the startup count, recovery adds both. `state_frame` is 1
## on the first tick of a state and does not advance inside hitstop, so the tick a drawing is
## chosen from is also the tick that freezes on contact.
func attack_tick() -> int:
	if _attack.is_empty():
		return -1
	match state:
		State.ATTACK_STARTUP:
			return state_frame
		State.ATTACK_ACTIVE:
			return int(_attack.get("startup", 9)) + state_frame
		State.ATTACK_RECOVERY:
			return int(_attack.get("startup", 9)) + int(_attack.get("active", 4)) + state_frame
	return -1


func _apply_box_chain_frame() -> void:
	if not FighterRoster.USE_PITCHER_BOX_CHAIN:
		return
	if fighter_key != &"feedback" or sprite == null or _attack_id != &"strong":
		return
	if not (state in [State.ATTACK_STARTUP, State.ATTACK_ACTIVE, State.ATTACK_RECOVERY]):
		return
	if _ensure_box_chain() == false:
		return
	# Authored (0-based) tick: the drill's grid, so contact lands on 9, the first active tick.
	var tick: int = clampi(attack_tick() - 1, 0, 30)
	# PART W (2026-12-07): ACTIVE is entered with `state_frame` 0, so the tick the hitbox goes
	# live reports attack_tick 9 and used to draw authored 8 — the last startup drawing. A hit is
	# resolved on that same tick, and hitstop freezes the body before this function runs again,
	# so the freeze held the pre-contact drawing and the palm only appeared after it. Clamp the
	# ACTIVE window to its first authored contact tick: the drawing, the hitbox and the freeze
	# now agree on the same frame. Startup, recovery, timing, hitbox and damage are untouched.
	if state == State.ATTACK_ACTIVE:
		tick = maxi(tick, int(_attack.get("startup", 9)))
	elif state == State.ATTACK_RECOVERY:
		# Same one-frame lag at the other boundary: recovery enters at attack_tick 13 with
		# `state_frame` 0, which would draw authored 12 (the palm) for one more frame. The
		# follow-through starts on 13 as authored, so the palm holds exactly ticks 9-12.
		tick = maxi(tick, int(_attack.get("startup", 9)) + int(_attack.get("active", 4)))
	var index := FighterRoster.pitcher_box_index_for_tick(tick)
	var anim := StringName("box_chain_%d" % index)
	var tex: Texture2D = _box_chain_frames.get_frame_texture(anim, 0)
	if tex == null:
		return
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	# Re-apply unless the sprite still carries exactly this drawing: a state change calls
	# `_play_state_anim()` (which re-selects the move's default frame and the base scale) and
	# writes could otherwise leave the chain's scale behind while the animation name already
	# matches, which drew a later drawing larger than the one before it.
	var prev_offset: Vector2 = sprite.offset
	var prev_scale: Vector2 = sprite.scale
	# No import-cap compensation: the legacy pitcher PNGs are imported with size_limit = 0, so
	# their decoded pixels ARE the pivots' pixel space (the pack art is the capped one).
	var pivot: Vector2 = FighterRoster.PITCHER_BOX_PIVOTS[index]
	var s: float = (FighterRoster.ADULT_RENDER_HEIGHT
		/ FighterRoster.PITCHER_BOX_FIGURE_PX[index]) * FIGHTER_ART_SCALE
	# The gym's anchor, expressed as the sprite's own offset. `Sprite2D.offset` places the
	# texture centre at `offset` (y DOWN), so a texture row `v` sits at `offset.y - h/2 + v`:
	# the authored pivot lands on the fighter origin only when `offset.y = h/2 - pivot.y`,
	# exactly as the pack's own ANIM_OFFSET values are written (`H/2 - sole_row`).
	# 2026-12-04: this y term used to be `pivot.y - h*0.5` — the sign flipped relative to x —
	# which drew every pitcher drawing 2*(pivot.y - h/2) px BELOW the origin. On the 1024x1536
	# knee-lift drawing that is 1276 px at the chain's own scale, i.e. ~2 m under the sand: the
	# reason K and the box chain made Feedback vanish in the Web build (and in 2D).
	var want_offset := Vector2(w * 0.5 - pivot.x, h * 0.5 - pivot.y)
	var want_scale := Vector2(s, s)
	if _box_chain_index == index and sprite.animation == anim \
			and prev_offset.is_equal_approx(want_offset) \
			and prev_scale.is_equal_approx(want_scale) \
			and _anim_base_scale.is_equal_approx(want_scale):
		return
	sprite.offset = want_offset
	sprite.scale = want_scale
	_anim_base_scale = want_scale
	sprite.play(anim)
	_box_chain_index = index


## The eight one-frame animations, added once to a private copy of the fighter's own sheet, so
## the shipped sheet resource is never mutated. Constant cost at the first K, nothing per tick.
func _ensure_box_chain() -> bool:
	if _box_chain_frames != null:
		return true
	if sprite == null or sprite.sprite_frames == null:
		return false
	var frames := sprite.sprite_frames.duplicate(true) as SpriteFrames
	if frames == null:
		return false
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		var anim := StringName("box_chain_%d" % i)
		if frames.has_animation(anim):
			continue
		var tex := FighterRoster.pitcher_box_texture(i)
		if tex == null:
			return false
		frames.add_animation(anim)
		frames.set_animation_loop(anim, false)
		frames.set_animation_speed(anim, 0.0)
		frames.add_frame(anim, tex, 1.0)
	sprite.sprite_frames = frames
	_box_chain_frames = frames
	return true


func _play_state_anim() -> void:
	var anim: StringName = &"idle"
	match state:
		State.IDLE: anim = _guard_anim()
		State.WALK: anim = &"walk"
		State.JUMP: anim = &"jump"
		State.CROUCH: anim = &"crouch"
		State.ATTACK_STARTUP: anim = _attack.get("anim_startup", &"jab")
		State.ATTACK_ACTIVE: anim = _attack.get("anim_active", &"jab")
		State.ATTACK_RECOVERY: anim = _attack.get("anim_recovery", &"jab")
		State.TAUNT: anim = _taunt_anim()
		State.HITSTUN:
			anim = _hitstun_anim if _hitstun_anim != &"" \
				else (&"block" if _stun_is_block else &"hitstun")
		State.KNOCKDOWN: anim = &"knockdown"
		State.KO: anim = &"ko"
		# Reaching grab frames: the roster's own pose when it has one, else the old jab.
		State.GRAB: anim = _grab_anim if _grab_anim != &"" \
			else StringName(_state_anims.get("grab", &"jab"))
		State.GRABBED: anim = &"hitstun"    # held: the recoil pose reads as being wrenched
		State.THROWN: anim = &"tumble" if state_frame >= THROW_SPIN_TICKS else &"launched"
	# Round-win / Hype Surge pose wins in neutral states only.
	if _celebrate_ticks > 0 and _celebrate_anim != &"" \
			and state in [State.IDLE, State.WALK, State.CROUCH]:
		anim = _celebrate_anim
	# PART XXV P3: the QA capture pin, last so it wins. Presentation only — cleared on the next
	# real state change by the hook that set it.
	if qa_pin_anim != &"":
		anim = qa_pin_anim
	if sprite.sprite_frames == null:
		return
	# Left-facing art is the production target. Until it lands the frame is mirrored at run
	# time so both fighters visibly turn; a real `<anim>_left` sheet switches the mirror off.
	var left_anim := StringName("%s_left" % String(anim))
	var has_left := facing < 0 and sprite.sprite_frames.has_animation(left_anim)
	if has_left:
		anim = left_anim
	var key := String(anim).trim_suffix("_left")
	if not sprite.sprite_frames.has_animation(anim):
		var fallback := _fallback_anim()
		if fallback == &"":
			return
		anim = fallback
		key = String(anim)
	var k := _import_cap_ratio(key, anim)
	sprite.offset = anim_offset.get(StringName(key), ANIM_OFFSET_DEFAULT) / k
	var s: float = float(anim_scale.get(key, BASE_SPRITE_SCALE)) * k * FIGHTER_ART_SCALE
	sprite.scale = Vector2(s, s)
	_anim_base_scale = sprite.scale
	# PART XXI P2: mirror only when the drawing is painted the other way round from the way
	# this fighter faces. Both packs paint their reactions facing −X (``AUTHORED_FACING``), so
	# this is what makes a struck fighter's pose point at his opponent instead of away from
	# him. `<anim>_left` art, when it lands, is already the correct way round and is never
	# mirrored.
	sprite.flip_h = (not has_left) and Match2DArt.mirrored_for(
		fighter_key, StringName(key), facing)
	sprite.play(anim)
	_push_rim_facing()


# =========================================================================
# Visual polish — idle groove, attack lunge, squash & stretch (§9 item 22)
# =========================================================================
func _process(_delta: float) -> void:
	_apply_visual_polish()


func _apply_visual_polish() -> void:
	if sprite == null:
		return
	var squash := 1.0
	var lift := 0.0
	var lunge := 0.0
	var lean := 0.0
	match state:
		State.IDLE, State.CROUCH:
			# One pop per eighth note at 132 BPM: a fast attack, then an exponential settle,
			# so the body breathes on the grid instead of looking frozen between hits.
			var pop := exp(-_groove_phase() * GROOVE_DECAY)
			lift = -GROOVE_LIFT * pop
			squash = 1.0 - GROOVE_SQUASH * pop
		State.ATTACK_STARTUP:
			var t := clampf(float(state_frame) / maxf(float(_attack.get("startup", 6)), 1.0), 0.0, 1.0)
			squash = lerpf(1.0, SQUASH_STARTUP, t)
			lunge = lerpf(0.0, -LUNGE_WINDUP_PX, t * 2.4)
			lean = -LEAN_WINDUP * t * float(facing)
		State.ATTACK_ACTIVE:
			squash = SQUASH_ACTIVE
			lunge = LUNGE_ATTACK_PX
			lean = LEAN_STRIKE * float(facing)
		State.ATTACK_RECOVERY:
			var t_rec := clampf(float(state_frame) / maxf(float(_attack.get("recovery", 8)), 1.0), 0.0, 1.0)
			squash = lerpf(1.04, 1.0, t_rec)
			lunge = lerpf(LUNGE_ATTACK_PX * 0.83, 0.0, t_rec)
			lean = lerpf(LEAN_STRIKE * 0.6, 0.0, t_rec) * float(facing)
		State.JUMP:
			squash = SQUASH_JUMP if velocity.y < -120.0 else (1.045 if velocity.y > 160.0 else 1.0)
		_:
			pass
	# `2.0 - squash` widens the body by exactly as much as it shortens it: cheap, convincing
	# squash-and-stretch with volume preserved, and no per-frame scale race with the anim.
	sprite.scale = Vector2(_anim_base_scale.x * (2.0 - squash), _anim_base_scale.y * squash)
	sprite.position = Vector2(lunge * float(facing), lift)
	# Feet stay planted: the lean pivots on the node origin, which is the fighter's sole line.
	sprite.rotation = lean


## 0..1 inside the current eighth note. Uses the audio-clock beat service when the arena
## wired one, and a tick-based fallback (132 BPM ≈ 13.6 ticks per eighth at 60 Hz) when it
## did not, so a standalone fighter still grooves.
func _groove_phase() -> float:
	if beat_service != null:
		return fposmod(beat_service.beat_phase() * 2.0, 1.0)
	return fposmod(float(_tick_count) / 13.64, 1.0)


# -------------------------------------------------------------------------
# PART XXXVII — the visible idle cycle (`&groove=1`), read by the 2D billboard
# -------------------------------------------------------------------------
## Vertical scale for one point on the beat grid: 1.0 at the half-beat (fully up) and
## `1 - GROOVE_CYCLE_SQUASH` on the beat (settled into the knees). Pure function of `phase`,
## so the offline curve check and the browser run the same numbers.
static func groove_cycle_scale(phase: float) -> float:
	var p := 0.5 + 0.5 * cos(TAU * fposmod(phase, 1.0))
	return 1.0 - GROOVE_CYCLE_SQUASH * pow(p, 1.4)


## 0..1 inside the current BEAT (not the eighth note the hidden pop uses). The same
## `BeatService` clock the game judges input with, and the same tick fallback `_groove_phase()`
## uses (27.27 ticks per beat at 132 BPM / 60 Hz), so a standalone fighter still breathes.
func groove_cycle_phase() -> float:
	if beat_service != null:
		return beat_service.beat_phase()
	return fposmod(float(_tick_count) / 27.2727, 1.0)


## The vertical scale the visible 2D body should carry this frame. 1.0 in every state but
## IDLE/CROUCH and while the engine clock is frozen (`&qa_freeze=hit1`), so a capture that
## stops the world also stops the breathing.
func visible_groove_scale() -> float:
	if state != State.IDLE and state != State.CROUCH:
		return 1.0
	# Guard is a flag, not a state (AGENTS.md §5): a held or recovering guard shows the
	# mic-defence drawing, which is not an idle and must keep its authored height exactly.
	if guarding or _guard_recovering:
		return 1.0
	if Engine.time_scale == 0.0:
		return 1.0
	return groove_cycle_scale(groove_cycle_phase())


## How much the import cap shrank this animation's frames (1.0 when uncapped). The
## offset is authored in texture pixels, so it shrinks with the texture and the scale
## has to grow by the same factor to keep the fighter's on-screen size.
func _import_cap_ratio(key: String, anim: StringName) -> float:
	var frames := sprite.sprite_frames
	if frames == null or not frames.has_animation(anim) or frames.get_frame_count(anim) == 0:
		return 1.0
	var tex := frames.get_frame_texture(anim, 0)
	if tex == null:
		return 1.0
	var decoded := float(maxi(tex.get_width(), tex.get_height()))
	if decoded <= 0.0:
		return 1.0
	return float(anim_source_max.get(key, anim_source_max_default)) / decoded


## Read the press actions once per physics tick and keep each press alive for the input
## buffer window. Held actions (guard, crouch, movement) stay instant reads.
func _latch_local_presses() -> void:
	if input_locked:
		_press_ttl.clear()
		return
	for suffix in LATCHED_INPUTS:
		if Input.is_action_just_pressed(input_prefix + suffix):
			_press_ttl[suffix] = INPUT_BUFFER_TICKS
	for suffix in _press_ttl.keys():
		var left := int(_press_ttl[suffix]) - 1
		if left <= 0:
			_press_ttl.erase(suffix)
		else:
			_press_ttl[suffix] = left


## Consume a latched press. One press fires one action, never a queued burst.
func _take_press(suffix: String) -> bool:
	if not _press_ttl.has(suffix):
		return false
	_press_ttl.erase(suffix)
	return true


func _poll_local_input() -> Command:
	var c := Command.new()
	c.move_x = Input.get_axis(input_prefix + "left", input_prefix + "right")
	c.jump = Input.is_action_just_pressed(input_prefix + "jump")
	c.guard = Input.is_action_pressed(input_prefix + "guard")
	c.crouch = Input.is_action_pressed(input_prefix + "crouch")
	c.light = _take_press("light")
	c.heavy = _take_press("heavy")
	c.tump = _take_press("tump")
	c.upper_box = _take_press("upper_box")
	c.taunt = _take_press("taunt")
	c.grab = _take_press("grab")
	return c


func _ensure_default_actions() -> void:
	if input_prefix != "p1_":
		return
	for suffix in DEFAULT_P1_KEYS:
		var action: String = input_prefix + suffix
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key in DEFAULT_P1_KEYS[suffix]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key
			InputMap.action_add_event(action, ev)

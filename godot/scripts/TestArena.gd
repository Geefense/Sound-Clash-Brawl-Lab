extends Node2D
## Workshop arena for Fighter #1 (UNAPPROVED — no Godot checks have been run).
##
## Wires the two fighters to one BeatService, drives the dummy, follows the action
## with the camera, shakes it on impact, and repeats the dev click loop.
##
## 3D presentation (AGENTS.md §9 items 43–45): when `presentation_3d` is on, `Arena3D` adds
## a real Node3D yard, Camera3D, cel-shaded fighter models and 3D note bursts. The 2D stage
## art and sprite drawing are hidden; the combat simulation, hitboxes, input buffering, beat
## clock, round timers and Patois callouts all keep running unchanged underneath. Set
## `presentation_3d = false` to get the previous 2D build back byte-for-byte.
##
## Stage: `Sound Clash Sand Stage` (1280x720 art, z_index -10) with the fighting floor
## at y = 600 — the sand yard starts at y ≈ 505 in that art, so both fighters stand
## inside the sand lane. The camera never zooms out past 1.0 or leaves the stage
## rectangle, so the single-layer art always covers the view.
##
## Round lighting: `set_time_of_day(phase)` runs the afternoon → golden hour →
## late-night progression (AGENTS.md §9). Round 1 defaults to phase 0; **N** cycles it
## by hand until the round controller drives it.
##
## Match flow: a best-of-3 Sound Clash runs by default (RoundController) — announce, fight,
## K.O., next round with the day → sunset → night lighting, then a rematch banner and restart.
## R reloads the scene and starts a fresh match; N still overrides the lighting by hand.
##
## Workshop keys: Esc back to Character & Match Setup · R reset · G dummy guard (manual
## guard override in every AI mode) · Y cycle P2's sparring AI mode · M mute (click track
## + procedural SFX) · B bird hazard · N time of day · V subtitles · F3 facing readout ·
## F4 stepped arcade on/off · J/K/L/I attacks · T taunt · U grab/throw · C crouch ·
## WASD/arrows move.
##
## Push separation (AGENTS.md §9 backlog item B7): bodies keep a shared minimum gap so the
## fighters cannot occupy the same pixel, which also keeps the 96 px grab range meaningful.
## It is skipped while a body is held, airborne, thrown or knocked down, so jumps over an
## opponent, throws, spinbacks and knockdowns pass through cleanly instead of snagging.
##
## Sound (backlog item B8): every impact cue comes from `Sfx`, which synthesises its
## samples at run time — the build ships no audio files.
##
## Crowd staging (AGENTS.md §9 item 21): the crowd is 3D only — `Arena3D.crowd3d`, reached
## here through the `crowd` property — and its spectator rigs are switched OFF by default
## (`crowd_rigs_enabled`), so no non-fighting body is instantiated or drawn on the stage. The
## 2D `CrowdLine` sprite layer, the `ForegroundCrowd` silhouette stack and the `CrowdHaze` wash
## were deleted with the silhouettes (2026-11-24); the 2D `YardBarrier` plank fence was deleted
## with the rest of the programmer-art rails in PART M (2026-11-27). Presentation only.

const CLICK_LOOP_SECONDS := 10.0      # 22 beats at 132 BPM
const CAMERA_MIN_DISTANCE := 620.0
const CAMERA_MAX_DISTANCE := 1100.0
## Framing (§9 item 23, owner playtest: "reduce the excessive zoom — I want to appreciate the
## scenery"). At the neutral 440 px spacing this frames at ~1.04 and, with both fighters up
## close, tops out at 1.12 instead of the old 1.6 — the old close-range crop threw away most of
## the yard. Both full speaker stacks (left 82–204, right 1075–1201) stay inside the view at
## 1.12, and the 1.0 floor still guarantees the single-layer stage art covers the frame.
const CAMERA_FIT_DISTANCE := 820.0
const STAGE_SIZE := Vector2(1280, 720)
const CAMERA_MIN_ZOOM := 1.0          # keep the 1280x720 stage art covering the view
const CAMERA_MAX_ZOOM := 1.12
const CAMERA_FOCUS_LIFT := 140.0
const THUMP_ZOOM := 0.008             # 132 BPM speaker thump: 0.8% micro-pulse
const THUMP_DECAY := 7.0
## Fighting-game camera (AGENTS.md §9 item 41): the framing zoom approaches its target
## smoothly instead of snapping every frame, and a micro-zoom burst punches in on a counter
## or a 100 % Hype Surge. Both are additive above 1.0, so the stage art always covers the view.
const CAMERA_ZOOM_SMOOTH := 6.0       # per-second approach rate to the framing zoom
const CAMERA_PUNCH_DECAY := 0.30      # how fast a micro-zoom burst settles (per second)

## Round-based time of day (AGENTS.md §9 owner decision). `tint` is a CanvasModulate
## over the whole world canvas — the HUD lives in a CanvasLayer, so it stays readable —
## and `flood` is the aim of the warm additive floodlight over the centre lane, which
## only rises at night so both fighters stay crisp against the dark sky.
## [TODO] Phase-to-round mapping is exposed as an API, not driven: this workshop arena
## has no round lifecycle yet. The match controller calls set_time_of_day(round - 1).
## Each phase now changes the *scene*, not just a screen filter (owner playtest, 2026-11-17).
##   tint    — CanvasModulate over the world canvas (the HUD is a CanvasLayer, so it stays clean)
##   sunset  — warm sky wash alpha (`SunsetWash`, orange over the top of the frame)
##   night   — deep-blue sky/beach wash alpha (`NightWash`), so the clouds and surf go subdued
##   sun/sun_pos/sun_scale — the sun bloom: high and white at noon, low and big at sunset, gone
##             at night
##   shaft   — warm directional light from the sun side (`SunShaft`, additive)
##   flood   — warm arena floodlight over the centre lane; only the night really lights it
##   crowd   — 0–1 crowd silhouette for the night
##   shadow  — contact-shadow stretch / cast direction (long low sun, short night flood)
const TIME_PHASES := [
	{
		"name": "Afternoon Sun",
		"tint": Color(1.0, 0.99, 0.96),
		"sunset": 0.0,
		"night": 0.0,
		"sun": 1.0,
		"sun_pos": Vector2(1010, 205),
		"sun_scale": 2.4,
		"shaft": 0.1,
		"flood": 0.0,
		"shadow_stretch": 0.95,
		"shadow_dir": -1.0,
		# 2.5D lighting pass (AGENTS.md §9 item 41): a high, slightly warm daylight rim.
		"rim_a": Color(1.0, 0.88, 0.66),
		"rim_b": Color(1.0, 0.78, 0.48),
		"rim_strength": 0.55,
		"light_uv": Vector2(0.62, -0.78),
		"bounce": 0.30,
		"shadow_density": 1.0,
		"beam": 0.0,
		"haze": 0.35,
	},
	{
		"name": "Golden Hour / Sunset Clash",
		"tint": Color(1.0, 0.84, 0.68),
		"sunset": 0.62,
		"night": 0.0,
		"sun": 1.2,
		"sun_pos": Vector2(1046, 300),
		"sun_scale": 3.1,
		"shaft": 0.36,
		"flood": 0.12,
		"shadow_stretch": 1.95,     # low sun: long shadows cast to the right
		"shadow_dir": 1.0,
		# Golden-amber wrap from the low sun on the right, plus heavy sand bounce.
		"rim_a": Color(1.0, 0.70, 0.24),
		"rim_b": Color(1.0, 0.50, 0.16),
		"rim_strength": 1.15,
		"light_uv": Vector2(0.90, -0.36),
		"bounce": 0.55,
		"shadow_density": 0.85,
		"beam": 0.85,
		"haze": 1.0,
	},
	{
		"name": "Late-Night Sound Clash",
		"tint": Color(0.44, 0.52, 0.78),
		"sunset": 0.0,
		"night": 0.74,
		"sun": 0.0,
		"sun_pos": Vector2(1010, 150),
		"sun_scale": 1.7,
		"shaft": 0.0,
		"flood": 0.46,              # the stage lights, not the sun, carry this round
		"shadow_stretch": 1.1,
		"shadow_dir": -1.0,
		# Cyan/magenta neon wrap from the truss rig, low bounce, softer crowd shadows.
		"rim_a": Color(0.30, 0.95, 1.0),
		"rim_b": Color(1.0, 0.32, 0.95),
		"rim_strength": 1.30,
		"light_uv": Vector2(-0.28, -0.92),
		"bounce": 0.18,
		"shadow_density": 0.72,
		"beam": 0.72,
		"haze": 0.45,
	},
]
const TIME_TRANSITION_SEC := 3.0

## Long-demo safeguards for low-RAM Chromebooks (AGENTS.md §9). Rapid inputs and long
## sessions must never pile up effects, so every transient spawn goes through a cap.
const MAX_ACTIVE_BIRDS := 1           # one bird in the air at a time, however fast B is pressed
const MAX_PARRY_SPARKS := 4           # oldest spark is recycled once four are alive
const MAX_PARTICLE_AMOUNT := 16       # hard ceiling applied to every CPUParticles2D
const MAX_STRIKE_TELLS := 4           # attack smears, same cap policy as the sparks
## PART XVI D1 (2026-12-04): the swing-and-miss flourishes, behind one switch. Off removes the
## music-note burst thrown at the start of an attack that has no drawn tell, and the WHIFF /
## BOOPS / ZOOPS word when the active window closes on air. Set it to true to bring the current
## ones back; they are kept wired rather than deleted so better ones can replace them.
## Hits keep every effect: the contact spark, the ring and the hit words all fire from the
## resolved strike, not from this switch.
const MISS_EFFECTS_ENABLED := false
## 2.5D impact juice (AGENTS.md §9 item 41). Note trails and the comic impact frame are
## transient primitives under the same cap policy as the sparks, so a long brawl never piles
## nodes up on a Chromebook.
const MAX_NOTE_TRAILS := 3            # musical-note swing trails alive at once
const MAX_IMPACT_FRAMES := 1          # one comic frame at a time, never a stack

## Crowd proximity ebb (AGENTS.md §9 item 21). A body crossing the line at this speed, or
## any thrown / landing body, pulls the nearest spectators back for a beat. Walking is 220,
## so this only fires on a dash, a jump-in, a throw or a knockdown.
const CROWD_FLINCH_SPEED := 320.0
## Where the pre-warm instances live: far outside the camera's clamped stage rectangle,
## so they are never on screen even for one frame.
const PREWARM_OFFSCREEN := Vector2(-4000.0, -4000.0)

## Patois callout rotation (AGENTS.md §8). Each trigger owns a pool and the pool rotates, so
## every approved line keeps coming round instead of being replaced. Spellings are the
## owner's, verbatim; the English gloss lives only in CALLOUT_GLOSSES, which is the only
## place it belongs.
##
## 2026-11-22: the owner's Jamaican Patois proverbs & expressions collection is wired here.
## PATWA_COLLECTION is the canonical list (22 in-match lines + the 9 match-intro proverbs, and
## since PART XVII P5 the 16 gameplay-specific face-off / Dead lines, 47 in all); the headless
## checks assert every entry resolves to a gloss and to a live trigger. PROVERB_BANNER rotates the traditional proverbs on the match-intro banner, so a
## clash opens on a different piece of yard wisdom every match.
const CALLOUT_GLOSSES := {
	"TUMP OUT HIM TEET!": "(Translation: Knock out his teeth!)",
	"WHO CYAAN HEAR, MUS FEEL": "(Translation: Those who refuse warnings must learn through consequences.)",
	"COCK MOUTH KILL COCK": "(Translation: Careless talking exposes your own downfall.)",
	"TEK WEH HIM MIC!": "(Translation: Take away his microphone!)",
	"SAME KNIFE TICK DI SHEEP, TICK DI GOAT": "(Translation: What hits one rival can hit you next.)",
	"WEN YUH A DIG HOLE, DIG TWO": "(Translation: A trap set for someone else can backfire on you.)",
	"YUH NUH FI EAT HOT RICE": "(Translation: Don't react blindly in anger; stay cool.)",
	"MI NUH TEK CHAT": "(Translation: I don't tolerate disrespect or foolishness.)",
	"BOASY": "(Translation: Showy, flashy, proudly showing off.)",
	"FALLA FASHION": "(Translation: Stop copying the crowd; think for yourself.)",
	"YUH ZIMMI?": "(Translation: Do you understand me? Are you following?)",
	"GINNAL": "(Translation: Trickster or con artist.)",
	"TEK SET PON MI": "(Translation: Repeatedly targeting or pressuring me.)",
	"NUH WAIT TILL DRUM BEAT BEFORE YUH GRINE YUH AXE": "(Translation: Prepare early before the clash begins.)",
	"NUH PUT YUH SELF IN A BARREL WHEN MATCHBOX CAN HOL YUH": "(Translation: Stay grounded; don't overreach.)",
	"GWAAN SUH!": "(Translation: Keep going! Keep up the pressure!)",
	"EVERY MIKKLE MEK A MUKKLE": "(Translation: Every small hit and effort adds up to victory.)",
	"CHAIR DROP A GRUNG AN BENCH GIT UP": "(Translation: When one steps down, another steps up.)",
	"COCKROACH NUH BUSINESS INNA FOWL FIGHT / COWS HAVE NO BUSINESS IN HORSEPLAY": "(Translation: Stay out of a heavy clash that isn't yours.)",
	"WASH-BELLY": "(Translation: The youngest prodigy in the crew.)",
	"NICE UP YUHSELF": "(Translation: Carry yourself sharp and strong.)",
	"NOBODY NEVA KICK DEAD DAWG": "(Translation: Criticism only targets people who are active and making waves.)",
	"EMPTY YUH PURSE INNA YUH HEAD": "(Translation: Spend on your mind before your pocket; knowledge is the best investment.)",
	"SORRY FI MAWGA DOG, MAWGA DOG TURN ROUND BITE YUH": "(Translation: Misplaced pity can be repaid with betrayal.)",
	"IF WIND NUH BLOW, FOWL BATTY NUH SHOW": "(Translation: What is hidden is only exposed when circumstances stir.)",
	"PUSS NO AVE HAND, IM USE IM FOOT WIPE IM FACE": "(Translation: Work with what you have and make a way.)",
	"FOWL DRINK WATER BUT FOWL NUH PEE": "(Translation: What goes in does not always come back out.)",
	"BEFORE DAWG GO WIDOUT SUPPA, IM NYAM COCKROACH": "(Translation: People will do what they must to survive.)",
	"IF YUH WANT GOOD, YUH NOSE HAFFI RUN": "(Translation: Nothing worthwhile comes without hardship.)",
	"SEE AND BLIND, HEAR AND DEAF": "(Translation: Discretion: see and hear without repeating it.)",
	"WHEN PUSS BELLY FULL, HIM SEH RAT BATTY BITTER": "(Translation: A satisfied person dismisses what others still need.)",
	"WHOLE-AWN-DEH!": "(Translation: Hold on a second!)",
	"BIG TUNE!": "(Translation: Cleanest block in the dance!)",
	"PLAYAH NEX TUNE!": "(Translation: Play another song!)",
	"WHEEL AND COME AGAIN!": "(Translation: Rewind the track — rematch!)",
	"POPPYSHOW!": "(Translation: Show-off! / Clown!)",
	"YUH TOO BOD MINE!!": "(Translation: You're way too jealous!)",
	# PART XVII P5 (2026-12-04): the owner's sixteen gameplay-specific lines, verbatim.
	# Pre-round face-off and taunts.
	"Don’t ramp wid mi.": "(Translation: Don’t play with me.)",
	"Know yuhself.": "(Translation: Know your place.)",
	"Yuh see a casket weh yuh like?": "(Translation: Do you see a casket that you like?)",
	"If yuh think yuh bad…": "(Translation: If you think you’re bad…)",
	"Mek a spit catch mi.": "(Translation: I dare you to spit on me, even by accident.)",
	"Yuh know weh mi come from?": "(Translation: Do you know where I’m from?)",
	"Mi tek something lick yuh inna yuh face.": "(Translation: I’ll take something and hit you in your face with it.)",
	"Stop talk and do it.": "(Translation: Stop talking and do it.)",
	# Dead: K.O. and crowd reactions.
	"Dem bowl him out!": "(Translation: Cricket joke. They got him out. His innings is over.)",
	"Him sun set.": "(Translation: His life came to an end.)",
	"Him play a number three.": "(Translation: Cash Pot joke. Number three means “Dead.”)",
	"Him gone a shut-eye country.": "(Translation: He’s gone to the land of eternal sleep.)",
	"Him cross over.": "(Translation: He passed away.)",
	"Him time come.": "(Translation: His time came.)",
	"Dem pack him up.": "(Translation: They finished him off.)",
	"Him dead like dog.": "(Translation: He’s dead, said bluntly for comic effect.)",
}

## PART XVII P5: the two owner favourites, in the order they lead the Dead pool, with the
## delivery notes he wrote for them. Notes are data like the gloss — never spoken, never
## substituted for the line. The "HIM DUN!" pause they describe is for the crowd channel to
## perform once the voice set exists.
const CALLOUT_NOTES := {
	"Dem bowl him out!": "FAVOURITE · Cricket joke. Shout it like an excited cricket spectator; optional crowd reaction after \"HIM DUN!\" with a brief pause before the crowd line so the joke has room to land.",
	"Him sun set.": "FAVOURITE · Say it quietly, with a straight face; optional crowd reaction after \"HIM DUN!\" with a brief pause before the crowd line so the joke has room to land.",
}

## The older generic proverbs. They keep their place in the collection and in their pools,
## but a pool draw that lands on one is passed over unless `PROVERB_WEIGHT` draws have gone by,
## so the gameplay-specific lines (face-off, Dead, hype, parry) lead a real match.
const PROVERB_LINES: Array[String] = [
	"WHO CYAAN HEAR, MUS FEEL",
	"COCK MOUTH KILL COCK",
	"SAME KNIFE TICK DI SHEEP, TICK DI GOAT",
	"WEN YUH A DIG HOLE, DIG TWO",
	"YUH NUH FI EAT HOT RICE",
	"NUH WAIT TILL DRUM BEAT BEFORE YUH GRINE YUH AXE",
	"NUH PUT YUH SELF IN A BARREL WHEN MATCHBOX CAN HOL YUH",
	"NOBODY NEVA KICK DEAD DAWG",
]
const PROVERB_WEIGHT := 3
## The match-intro banner still opens a clash on yard wisdom, but only every third match now.
const PROVERB_BANNER_EVERY := 3
var _proverb_skip := 0
var _proverb_matches := 0

## The owner collection: 22 in-match lines, the 9 match-intro proverbs, and the 16 face-off /
## Dead lines added in PART XVII P5 — 47 entries.
const PATWA_COLLECTION := [
	"WHO CYAAN HEAR, MUS FEEL",
	"COCK MOUTH KILL COCK",
	"WEN YUH A DIG HOLE, DIG TWO",
	"NOBODY NEVA KICK DEAD DAWG",
	"SAME KNIFE TICK DI SHEEP, TICK DI GOAT",
	"YUH NUH FI EAT HOT RICE",
	"TEK WEH HIM MIC!",
	"TUMP OUT HIM TEET!",
	"MI NUH TEK CHAT",
	"BOASY",
	"FALLA FASHION",
	"YUH ZIMMI?",
	"GINNAL",
	"TEK SET PON MI",
	"NUH WAIT TILL DRUM BEAT BEFORE YUH GRINE YUH AXE",
	"NUH PUT YUH SELF IN A BARREL WHEN MATCHBOX CAN HOL YUH",
	"GWAAN SUH!",
	"EVERY MIKKLE MEK A MUKKLE",
	"CHAIR DROP A GRUNG AN BENCH GIT UP",
	"COCKROACH NUH BUSINESS INNA FOWL FIGHT / COWS HAVE NO BUSINESS IN HORSEPLAY",
	"WASH-BELLY",
	"NICE UP YUHSELF",
	"EMPTY YUH PURSE INNA YUH HEAD",
	"SORRY FI MAWGA DOG, MAWGA DOG TURN ROUND BITE YUH",
	"IF WIND NUH BLOW, FOWL BATTY NUH SHOW",
	"PUSS NO AVE HAND, IM USE IM FOOT WIPE IM FACE",
	"FOWL DRINK WATER BUT FOWL NUH PEE",
	"BEFORE DAWG GO WIDOUT SUPPA, IM NYAM COCKROACH",
	"IF YUH WANT GOOD, YUH NOSE HAFFI RUN",
	"SEE AND BLIND, HEAR AND DEAF",
	"WHEN PUSS BELLY FULL, HIM SEH RAT BATTY BITTER",
	# PART XVII P5: the owner's sixteen gameplay-specific lines (8 face-off, 8 Dead).
	"Don’t ramp wid mi.",
	"Know yuhself.",
	"Yuh see a casket weh yuh like?",
	"If yuh think yuh bad…",
	"Mek a spit catch mi.",
	"Yuh know weh mi come from?",
	"Mi tek something lick yuh inna yuh face.",
	"Stop talk and do it.",
	"Dem bowl him out!",
	"Him sun set.",
	"Him play a number three.",
	"Him gone a shut-eye country.",
	"Him cross over.",
	"Him time come.",
	"Dem pack him up.",
	"Him dead like dog.",
]

const CALLOUTS := {
	&"heavy": [
		"TUMP OUT HIM TEET!",
		"WHO CYAAN HEAR, MUS FEEL",
		"COCK MOUTH KILL COCK",
	],
	&"stun": [
		"TEK WEH HIM MIC!",
	],
	&"counter": [
		"SAME KNIFE TICK DI SHEEP, TICK DI GOAT",
		"WEN YUH A DIG HOLE, DIG TWO",
	],
	&"parry": [
		"WHOLE-AWN-DEH!",
		"BIG TUNE!",
		"YUH NUH FI EAT HOT RICE",
	],
	&"throw_break": [
		"WHOLE-AWN-DEH!",
		"COCKROACH NUH BUSINESS INNA FOWL FIGHT / COWS HAVE NO BUSINESS IN HORSEPLAY",
	],
	&"hype": [
		"PLAYAH NEX TUNE!",
		"GWAAN SUH!",
		"EVERY MIKKLE MEK A MUKKLE",
		"CHAIR DROP A GRUNG AN BENCH GIT UP",
		"NICE UP YUHSELF",
	],
	&"round_win": [
		"PLAYAH NEX TUNE!",
		"NOBODY NEVA KICK DEAD DAWG",
	],
	&"taunt": [
		"POPPYSHOW!",
		"YUH TOO BOD MINE!!",
		"MI NUH TEK CHAT",
		"BOASY",
		"FALLA FASHION",
		"YUH ZIMMI?",
		"GINNAL",
		"TEK SET PON MI",
		"NUH WAIT TILL DRUM BEAT BEFORE YUH GRINE YUH AXE",
		"NUH PUT YUH SELF IN A BARREL WHEN MATCHBOX CAN HOL YUH",
	],
	&"punish": [
		"POPPYSHOW!",
	],
	&"wash_belly": [
		"WASH-BELLY",
	],
	# PART XVII P5: the two new gameplay-specific pools. The face-off pool opens every round;
	# the Dead pool answers a K.O. The two owner favourites lead the Dead pool, in his order.
	&"faceoff": [
		"Don’t ramp wid mi.",
		"Know yuhself.",
		"Yuh see a casket weh yuh like?",
		"If yuh think yuh bad…",
		"Mek a spit catch mi.",
		"Yuh know weh mi come from?",
		"Mi tek something lick yuh inna yuh face.",
		"Stop talk and do it.",
	],
	&"ko": [
		"Dem bowl him out!",
		"Him sun set.",
		"Him play a number three.",
		"Him gone a shut-eye country.",
		"Him cross over.",
		"Him time come.",
		"Dem pack him up.",
		"Him dead like dog.",
	],
}

## Match-intro wisdom banner: one traditional proverb per match, rotating the full set.
const PROVERB_BANNER := [
	"EMPTY YUH PURSE INNA YUH HEAD",
	"SORRY FI MAWGA DOG, MAWGA DOG TURN ROUND BITE YUH",
	"IF WIND NUH BLOW, FOWL BATTY NUH SHOW",
	"PUSS NO AVE HAND, IM USE IM FOOT WIPE IM FACE",
	"FOWL DRINK WATER BUT FOWL NUH PEE",
	"BEFORE DAWG GO WIDOUT SUPPA, IM NYAM COCKROACH",
	"IF YUH WANT GOOD, YUH NOSE HAFFI RUN",
	"SEE AND BLIND, HEAR AND DEAF",
	"WHEN PUSS BELLY FULL, HIM SEH RAT BATTY BITTER",
]
const PROVERB_BANNER_SECONDS := 3.4
var _callout_cursor := {}
var _proverb_cursor: int = 0

## Push separation (AGENTS.md §9 backlog item B7). 64 px is wider than the 60 px body, so
## the fighters never visually overlap; grabs (96 px) still reach comfortably.
const BODY_GAP := 64.0
## These states must be able to pass through the other body: a held or thrown fighter is
## positioned by the throw, and a knockdown/KO body must be allowed to land where it lands.
## PART XXIII C3: how fast a landing overlap is untangled, px/s (4.3 px per tick — visible as
## a shove, never a warp).
const LANDING_RESOLVE_SPEED := 260.0
## The state each body ended last tick, for the landing test above.
var _prev_states: Dictionary = {}

const NO_SEPARATION_STATES := [
	BaseFighter.State.GRABBED, BaseFighter.State.THROWN,
	BaseFighter.State.KNOCKDOWN, BaseFighter.State.KO,
]

## 3D presentation toggle (AGENTS.md §9 item 43). Presentation only.
@export var presentation_3d: bool = true
## 2026-12-03 — the 2D Feedback switch's other half. `true` is the same as `&fighter=2d`:
## a real match draws Feedback — player or CPU — as the 2D illustrated fighter. Default
## off, and off is the shipped build, byte-for-byte as at b9fd472.
@export var fighter_2d: bool = false
## 2026-12-04 — `&shot=night_painted`. ON locks the painted Night stage (the owner's painting
## as the whole backdrop, painted stacks and DJ booth included) for EVERY round of the match,
## so the stage never cycles away between rounds. OFF is the shipped build, unchanged.
var _night_painted := false
## PART XXIII B1 (2026-12-06): which painted Night plate binds. Default is the owner's wide
## upload; `&stage=old` restores the 2026-12-04 booth95 painting. `&stage=wide` is explicit
## about the default. Neither touches `stage_night_alone.png` (its own profile) or the art.
var _night_plate_wide := true
const NIGHT_PAINTED_PHASE := 2
var _qa_k := false
var _qa_k_presses := 0
var _qa_k_delay := -1.0
var _qa_k_hold := -1
## QA-only K hook (`&qa_k=1`): K is pressed on P1 (Feedback) this long after a round
## starts and held for this many physics ticks, so a signed-out capture needs no keyboard.
const QA_K_ACTION := "p1_heavy"
const QA_K_DELAY := 1.0
const QA_K_RETRY_SECONDS := 0.35
const QA_K_MAX_PRESSES := 20
const QA_K_HOLD_TICKS := 2
## 2026-12-04 — three more inert URL gates. `&perf=1` draws the frame-time overlay and the
## first-use log; `&qa_seq=1` runs the deterministic capture sequence (K, L!ckshot's light and
## heavy, a blocked heavy, the K.O. and round 2); `&warm=0` runs the same match WITHOUT this
## pass's 2D preload/warm so the cold numbers can be measured on the same build. Off is the
## shipped build: no overlay node, no sequence node, no extra work.
var _perf := false
var _qa_seq := false
var _qa_anim_names: Array[StringName] = []
var _warm_2d := true
## PART XIX (2026-12-05) — three more URLs, all inert without their parameter:
##   `&qa_scale=1`  the on-screen size readout + `window.SC_SCALE` for both fighters,
##   `&qa_anim2=…`  the same animation hold, driving P2 (L!ckshot) instead of P1,
##   `&qa_rects=1`  the live hurt and attack rectangles over both fighters.
## and `&lidle=<file>` previews an idle candidate for L!ckshot without rewiring his sheet.
var _qa_scale := false
var _qa_anim2_names: Array[StringName] = []
## PART XXV P3 (2026-12-06) — `&qa_side=left|right`: which side of the driven fighter the
## parked opponent stands on, so a reaction can be captured on both sides. +1 (right) unless
## the URL asks for the other one.
var _qa_side := 1
var _qa_rects := false
## PART XXVII (2026-12-06) — `&qa_lim=1`: the real left and right movement limits drawn on the
## sand, plus `window.SC_LIM` with the same numbers. Off is the shipped build.
var _qa_lim := false
## PART XXXV B (2026-12-08) — `&edge_cue=1`: a soft light column just outside each movement
## limit, so the end of the stage is visible before the input stops. Presentation only; off is
## the shipped build and the node is never built.
var _edge_cue := false
## `&qa_park=left|mid|right|<px>`: where L!ckshot stands for a capture (AI drops to DUMMY).
var _qa_park := 0.0
## `&qa_slow=<factor>`: a capture aid only. Slows the WALL CLOCK (Engine.time_scale) so a
## browser that draws a frame every ~1.4 s can photograph a 0.77 s jump. Physics ticks, the
## jump arc, collision and every timer are unchanged; 1.0 (default) is real time.
var _qa_slow := 1.0
## PART XXXII (2026-12-07) — `&qa_freeze=hit1`: a capture aid only. Stops the wall clock on the
## FIRST frame either fighter is in hitstop, so a screenshot holds the drawing the hit actually
## froze — the palm on a K hit, for all six hitstop ticks — and the `&qa_scale=1` readout beside
## it names that drawing and its attack tick. Inert without the parameter: the flag is false and
## nothing else in the match reads it.
var _qa_freeze_hit := false
var _qa_freeze_done := false
## PART XXVIII (2026-12-06) — `&qa_trace=1` records the owner's hold-forward-and-jump playtest
## tick by tick into `window.SC_ROWS` / `SC_JUMPS` / `SC_INFO`; `&qa_auto=right|left` replays
## the same held-forward + jump input through the same InputMap actions. Both are inert without
## their parameter, so a shipped link runs no extra node and writes no JS global.
var _qa_trace := false
var _qa_auto := ""
## `&qa_wait=1`: `&qa_auto` holds until the page sets `window.SC_GO = 1` and resets the round
## then, so a browser capture starts on cue. Inert without `&qa_auto`.
var _qa_wait := false
## PART XXIX (2026-12-06) — `&landing_cap=1`: a tick may never push a body more than
## `LANDING_RESOLVE_SPEED` (the capped landing resolve's own speed) through the push separation.
## OFF is the shipped build: with no flag the half-split writes the same two numbers it always
## has, tick for tick. Experiment only — it changes where a landing shove ends up, never the
## jump arc, the pass height, `BODY_GAP`, the camera or a move.
var _landing_cap := false
## Landing probe recorder (`tools/landing_probe.gd`). Empty and untouched in play: only a QA tool
## turns it on, and nothing shipped sets it.
var landing_debug_on := false
var landing_debug: Array = []
## PART XXXIV (2026-12-08) — `&p34trace=1`: a DIAGNOSTIC read-out of the push-separation motion.
## Every 6th physics tick it prints one console line with both bodies' world and screen X, the
## camera, a fixed stage point and the separation correction the arena itself applied, so the
## same numbers `tools/p34_wall_pin.gd` measures headlessly can be read off a browser run. It
## changes nothing: no limit, speed, gap, camera or separation value is written, and it only
## switches the existing `landing_debug` recorder on. Off (no parameter) is the shipped build:
## no per-tick work beyond one boolean check.
var _p34_trace := false
var _p34_trace_prev: Dictionary = {}
var _p34_trace_acc: Dictionary = {}
## PART XXXV: `&jump_trace=1` — one console line after every P1 jump in a real match. Read-only.
var _jump_trace := false
var _jt: Dictionary = {}
## PART XXVI (2026-12-06) — `&airswing=1`: the preview air mic swing and its per-tick trace
## node. Off is the shipped build: no node, no armed volume, no extra per-tick work. `&aw_start`,
## `&aw_active` and `&aw_rect=w,h,x,y` are its test knobs.
var _air_swing := false
var _aw_start := 8
var _aw_active := 4
var _aw_rect_spec := ""
## Test-only jump overrides (`&jumpfwd=<px/s>`, `&jumpapex=<m>`). 0 = the roster value, so the
## shipped jump is untouched unless a Part 3 trial asks for exactly one variable.
var _jump_fwd := 0.0
var _jump_apex := 0.0
## PART XXXIV (2026-12-08) — `&jump_pass=<metres>`: the sole height above which the pushbox
## neither pushes nor is pushed, for the jump-over comparison only. `-1` means "not asked", so
## the shipped 0.30 m (`BaseFighter.jump_pass_height`) is what a plain link still runs.
var _jump_pass := -1.0
var air_swing: MatchAirSwing = null
## PART XXI P4 (2026-12-05) — `&qa_tune=1` and/or `&tune=<fighter>.<slot>:<mult>,…`: the owner's
## display-only scale tuner (`MatchTuneTuner`). Off is the shipped build: no node, no quad, no
## multiplier, and `FighterBillboard3D` reads 1.0 for every drawing.
var _qa_tune := false
var _tune_spec := ""
var tune_tuner: MatchTuneTuner = null
var _lidle := ""
var perf_overlay: PerfOverlay = null
var qa_sequence: MatchQaSequence = null
## `&qa_anim=...` — the animation hold used for captures (PART XVI B5). Null unless asked.
var anim_hold: MatchAnimHold = null
var anim_hold2: MatchAnimHold = null
var scale_readout: MatchScaleReadout = null
var rect_overlay: MatchRectOverlay = null
## `&qa_lim=1`: the two movement-limit walls and the `window.SC_LIM` readout.
var bounds_overlay: MatchBoundsOverlay = null
## PART XXXV B: `&edge_cue=1` — the soft stage-edge light columns and `window.SC_EDGE`.
var edge_cue: MatchEdgeCue = null
## PART XXVIII: the per-tick playtest recorder. Null unless `&qa_trace=1` / `&qa_auto=…`.
var staging_trace: MatchStagingTrace = null
## Boot timing, reported by the `&perf=1` boot line: how long LOADING was up, how much of that
## was the warm pass, and how many drawings / decoded bytes the 2D match holds.
var _loading_started_ms := 0.0
var _loading_ms := 0.0
var _warm_ms := 0.0
var _match_2d_draws := 0
## `&perf=1` (PART XVI A1): the last state/animation each fighter showed, so one physics-
## rate comparison per drawn frame can name what changed in a slow one. Fixed arrays, no
## allocation per frame, and nothing is read unless the overlay was asked for.
var _perf_state := PackedInt32Array([-1, -1])
var _perf_anim: Array[StringName] = [&"", &""]
var _match_2d_bytes := 0
var arena3d: Arena3D = null
## PART B commit 5 — render quality (F7) and the resolution guard. Fast is MSAA off, Crisp is 2×
## (the project default), Max is 4×. Compatibility supports MSAA 3D (Godot 4.5 renderer
## overview) and has no 2D MSAA at all, so this only ever touches the 3D buffer: the HUD stays
## exactly as sharp at every setting.
const QUALITY_MODES := [
	{"name": "Fast", "msaa": Viewport.MSAA_DISABLED},
	{"name": "Crisp", "msaa": Viewport.MSAA_2X},
	{"name": "Max", "msaa": Viewport.MSAA_4X},
]
var quality_index: int = 1
var adaptive_quality := AdaptiveQuality.new()

# Fix pass commit 3: the hitch log, the pre-warm gate and the one-time quality calibration.
var hitch_log := HitchLog.new()
var _hitch_tag: StringName = &"none"
var _hitch_spike_seen := -1
var warmup_done := false
var warmup_steps := 0
var quality_calibrated := false
var quality_calibration_ms := 0.0
var _quality_pending := 1.0
var _loading_layer: CanvasLayer = null
## Retro arcade FX layer (PART 2 commit 4). Its own CanvasLayer below the HUD, built once in
## `_setup_3d_presentation()`; with no sheets delivered it draws nothing and costs nothing.
var arcade_vfx: ArcadeVFX2D = null
## Pre-pooled comic callouts (PART D). Same layer, same camera, same read-only contract:
## twelve SFX strings over the impact point, never a gameplay value.
var comic_callouts: ComicCallout2D = null
## PART L: the per-strike presentation coordinator. It is the ONE place a resolved strike turns
## into a spark, a word, a ring and a note request, so the hit / counter / on-beat readings of
## the same moment can no longer double up.
var strike_fx: StrikePresentation = null
var vfx_layer: CanvasLayer = null
## The `SPEAKER BOX!` finisher: the attacker whose qualifying K.O. is waiting for the death
## signal, and how many times the blowout has actually fired (headless checks).
var _speaker_box_pending: BaseFighter = null
var _speaker_box_fires: int = 0
## Passes the PART L warm-up actually ran (the boot prints the total; the checks read this).
var _fx_warm_steps: int = 0
## The pooled music notes leave AFTER the contact spark has started to clear. Scalars, not a
## Timer node and not a tween: nothing is allocated per strike.
var _note_delay: float = 0.0
var _note_pos: Vector2 = Vector2.ZERO
var _note_face: int = 1
var _note_heavy: bool = false

@onready var p1: BaseFighter = $P1
@onready var p2: BaseFighter = $P2
@onready var beat: BeatService = $BeatService
@onready var music: AudioStreamPlayer = $Music
@onready var camera: Camera2D = $Camera2D
@onready var hud: Control = $HUD/Ui/Hud
@onready var sparring: SparringController = $SparringAI
## The only crowd in the game is the 3D one, built by `Arena3D`. The 2D `CrowdLine` sprite
## layer, its `StageSilhouette` bodies and the `SilhouetteArt` masks are deleted (2026-11-24).
var crowd: CrowdController3D:
	get:
		if arena3d != null:
			return arena3d.crowd3d
		return null
@onready var rounds: RoundController = $RoundController
@onready var bird: BirdHazard = $BirdHazard
@onready var speaker_rings: SpeakerPulse = $SpeakerRings
@onready var time_modulate: CanvasModulate = $TimeOfDay
@onready var floodlight: Sprite2D = $Floodlight
@onready var sun_glow: Sprite2D = $SunGlow
@onready var sunset_wash: Sprite2D = $SunsetWash
@onready var night_wash: Sprite2D = $NightWash
@onready var sun_shaft: Sprite2D = $SunShaft
# 2.5D stage depth (AGENTS.md §9 item 41). `get_node_or_null` keeps the arena runnable if a
# stripped scene omits them; every call site below already null-checks.
@onready var heat_haze: HeatHaze = get_node_or_null("HeatHaze") as HeatHaze

var _dummy_guard: bool = false
var _shake_time: float = 0.0
var _shake_intensity: float = 0.0
var _thump: float = 0.0
var _time_phase: int = 0
var _time_tween: Tween = null
var _muted: bool = false
## True from the final-round victory until the scene reloads: M auditions the victory beat
## instead of toggling the global mute (AGENTS.md §9 item 48).
var _match_over: bool = false
var _victory_music_started: bool = false
var _separation_queued: bool = false
var _shadow_stretch: float = 1.0
var _shadow_dir: float = -1.0
# Camera (AGENTS.md §9 item 41).
var _zoom_smooth: float = CAMERA_MAX_ZOOM
var _zoom_punch: float = 0.0
var _camera_ready: bool = false
# Phase-driven 2.5D palette: _vis_now is what is on screen, _vis_from/_vis_to bracket the
# cross-fade, so a round change blends the rim, bounce, beams, haze and near-crowd together.
var _vis_now: Dictionary = {}
var _vis_from: Dictionary = {}
var _vis_to: Dictionary = {}
var _vis_tween: Tween = null


func _ready() -> void:
	# Headless frames are slow by construction, so every frame would read as a hitch and the log
	# would flood the suite output. The ring still records; only the console echo is switched off.
	hitch_log.set_echo(DisplayServer.get_name() != "headless")
	# Active rounds carry no background music: the round sting, DJ tags, selector and crowd
	# own the fight. A hard stop (not a fade) covers loading the arena while a victory beat or
	# a menu audition is still running (owner playtest, 2026-11-23).
	MusicBed.stop()
	p1.beat_service = beat
	p2.beat_service = beat
	beat.audio_player = music

	# Roster + match setup from TitleScreen.tscn (AGENTS.md §9 backlog item B1). Same FSM,
	# same move table, same beat clock: only the fighter data and the AI style change.
	p1.apply_fighter_profile(MatchSetup.p1_fighter)
	p2.apply_fighter_profile(MatchSetup.p2_fighter)
	# Playtest fix 2026-11-24: the arena announces the two picks it actually loaded, so a
	# wrong Character Select hand-off is visible in the log instead of guessed at.
	print("[match] P1 = %s   P2 = %s" % [MatchSetup.p1_fighter_id, MatchSetup.p2_fighter_id])

	# 2D Feedback switch (2026-12-03): `&fighter=2d` (or the `fighter_2d` export) draws
	# Feedback — player or CPU — as the 2D illustrated fighter instead of the FBX body. Off
	# is the shipped build. `&qa_k=1` is the QA-only K hook below. Both are inert without
	# their parameter: the flags default off and nothing else reads the query.
	var query := _web_search_query()
	# PART XVI A6 (2026-12-04): the 2D illustrated fighters are the DEFAULT for a real match in
	# the Web build, so a player who opens the plain link gets them. `&fighter=3d` restores the
	# shipped skinned bodies; `&fighter=2d` still forces them on, and a desktop/headless run
	# keeps the 3D bodies unless it asks for 2D, so the audit suites measure what they always
	# measured. The assignment is explicit, never inherited from a previous scene.
	FighterRoster.USE_2D_FEEDBACK = fighter_2d or should_draw_2d_feedback(query) \
			or (OS.has_feature("web") and not should_draw_3d_feedback(query))
	_qa_k = should_fire_qa_k(query)
	_night_painted = should_lock_night_painted(query)
	_night_plate_wide = should_use_wide_plate(query)
	_perf = should_show_perf(query)
	_qa_seq = should_run_qa_sequence(query)
	_qa_anim_names = parse_qa_anim(query)
	_qa_anim2_names = parse_qa_anim2(query)
	_qa_side = parse_qa_side(query)
	_qa_scale = should_show_scale(query)
	_air_swing = should_air_swing(query)
	_aw_start = parse_aw_start(query)
	_aw_active = parse_aw_active(query)
	_aw_rect_spec = query_value(query, "aw_rect")
	_jump_fwd = parse_positive_float(query, "jumpfwd")
	_jump_apex = parse_positive_float(query, "jumpapex")
	# PART XXXIV: `&jump_pass=` is the new knob. `&jump_fwd=` is the owner-facing spelling of the
	# existing `&jumpfwd=` — ONE variable, so the two spellings can never disagree.
	_jump_pass = parse_jump_pass(query)
	var fwd_alias := parse_positive_float(query, "jump_fwd")
	if fwd_alias > 0.0:
		_jump_fwd = fwd_alias
	# `&airswing=1` also draws the QA rectangles, so the swing box is visible in a capture.
	_qa_rects = should_draw_rects(query) or _air_swing
	_qa_lim = should_show_limits(query)
	_edge_cue = should_show_edge_cue(query)
	_qa_park = parse_park_x(query)
	_qa_slow = parse_qa_slow(query)
	_qa_freeze_hit = should_freeze_on_hit(query)
	_qa_trace = should_trace_staging(query)
	_qa_auto = parse_auto_drive(query)
	_qa_wait = should_wait_for_go(query) and _qa_auto != ""
	_landing_cap = should_cap_landing(query)
	_p34_trace = should_p34_trace(query)
	# PART XXXV: the jump summary read-out. Inert without its exact parameter.
	_jump_trace = should_jump_trace(query)
	# PART XXXV: `&jump_cross=1` — the one movement rule that lets a jump-in cross a nearby body.
	# Written unconditionally (false when the flag is absent), so a plain link is 230e79a exactly.
	qa_set_jump_cross(should_jump_cross(query))
	if _p34_trace:
		# Diagnostic recorder only: it stores rows when the separation moves a body. No value is set.
		landing_debug_on = true
	_qa_tune = should_show_tune(query)
	_tune_spec = parse_tune_spec(query)
	_lidle = query_value(query, "lidle")
	_warm_2d = should_warm_match_2d(query)
	# PART XXXIV: `&crouch_cand=1` swaps Feedback's C drawing for the tighter candidate. It has to
	# be set before the 3D layer binds, because that is where `apply_match_2d_art()` builds the
	# table; with the flag off this line writes `false` and the match is 062d3d0 exactly.
	Match2DArt.crouch_candidate = should_use_crouch_candidate(query)
	if Match2DArt.crouch_candidate:
		print("[crouch] C is drawn from the TIGHTER CANDIDATE "
			+ "(assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png) — not adopted")
	# `&lidle=<file>` is applied before the 3D layer binds, so the very first frame is the
	# candidate. It only ever replaces L!ckshot's single-frame `idle` animation.
	if _lidle != "":
		apply_lidle_candidate(_lidle)
	# Before the 3D layer builds: `apply_match_2d_art()` runs there and its sheet copy is one of
	# the boot costs this records.
	PerfProbe.configure(_perf)

	# PART XXVI: the test-only jump overrides are applied AFTER the roster profile, so they can
	# only ever replace a live value with the one variable a trial asked for.
	_apply_jump_test_overrides()

	# 3D presentation is installed before the round controller applies round 1 lighting, so
	# the first announce already has an arena to light.
	_setup_3d_presentation()
	if _perf:
		_setup_perf_overlay()
	# PART XXXVI B: `&qa_capture=open` — the 10 s round trace. `make()` returns null for every
	# other value, so a shipped match has no recorder node, no readout and no per-frame work.
	var capture := MatchQaCapture.make(query, self, rounds)
	if capture != null:
		add_child(capture)
	_setup_render_quality()
	# `&shot=night_painted`: the painting goes on before round 1 lights the yard, and
	# `set_time_of_day` then pins every phase request to the Night it was painted for.
	if _night_painted and arena3d != null:
		# The plate must be chosen before the quad is built, or the default would be loaded
		# and then thrown away on the first round.
		arena3d.set_night_plate_wide(_night_plate_wide)
		arena3d.set_night_painted(true)

	p2.use_local_input = false          # P2 is driven by the sparring controller only
	p2.input_prefix = "p2_"
	sparring.setup(p1, p2, beat)
	# PART B commit 6: difficulty is data (`AIProfile`), carried from the setup payload.
	sparring.set_preset(MatchSetup.ai_preset)
	sparring.set_mode(MatchSetup.ai_mode)
	sparring.manual_guard = _dummy_guard
	# `&qa_park=…` drops the AI to DUMMY and stands L!ckshot on the requested X (a no-op
	# otherwise). The round reset re-applies it through `_on_round_started`.
	_apply_qa_park()
	# `&qa_slow=…` is a capture aid: it slows the wall clock only, never a physics tick.
	if _qa_slow < 1.0:
		Engine.time_scale = _qa_slow
		print("[qa] wall clock at %.2f× for the capture; ticks and timers unchanged" % _qa_slow)
	# PART XXVIII: one read-only JS global naming what THIS url actually loaded, so "what jump
	# speed and AI mode does the plain link run?" is answered by the build instead of by the URL.
	_publish_boot_facts()
	hud.set("subtitles_enabled", MatchSetup.subtitles)

	p1.camera_shake_requested.connect(_on_shake)
	p2.camera_shake_requested.connect(_on_shake)

	# Facing (owner playtest, 2026-11-17): both fighters track each other for the whole match
	# and turn when they swap sides. RoundController resets it between rounds.
	p1.duel_opponent = p2
	p2.duel_opponent = p1
	# Spawn facing (playtest fix 2026-11-24, issue 1 step 5): P1 opens facing +X and P2 −X,
	# so the very first frame reads as a face-off instead of both looking the same way.
	p1.set_facing(1)
	p2.set_facing(-1)
	p1.face_toward(p2.global_position.x)
	p2.face_toward(p1.global_position.x)

	# Visible attacks: every strike draws a smear over its own hit volume for the whole active
	# window, so a fighter whose sheet has no attack frames (a portrait-only roster entry)
	# no longer lands invisible damage.
	p1.state_changed.connect(_on_fighter_state_changed.bind(p1))
	p2.state_changed.connect(_on_fighter_state_changed.bind(p2))

	hud.set("p1", p1)
	hud.set("p2", p2)
	hud.set("beat", beat)
	hud.set("sparring", sparring)
	hud.set("rounds", rounds)

	if SoundClash != null and not SoundClash.tag_played.is_connected(_on_tag_played):
		SoundClash.tag_played.connect(_on_tag_played)
	beat.beat.connect(_on_beat)
	p1.hype_surge_started.connect(_on_hype_surge)
	p2.hype_surge_started.connect(_on_hype_surge)
	# PART D: the hype callout needs to know whose surge it is for its per-fighter rate cap.
	# The existing handler keeps its one-argument signature; this is a second listener.
	p1.hype_surge_started.connect(_on_comic_hype_surge.bind(p1))
	p2.hype_surge_started.connect(_on_comic_hype_surge.bind(p2))
	p1.hype_milestone_reached.connect(_on_hype_milestone)
	p2.hype_milestone_reached.connect(_on_hype_milestone)
	p1.static_parry_triggered.connect(_on_static_parry)
	p2.static_parry_triggered.connect(_on_static_parry)
	p1.taunt_finished.connect(_on_taunt_finished)
	p2.taunt_finished.connect(_on_taunt_finished)
	p1.throw_broken.connect(_on_throw_broken)
	p2.throw_broken.connect(_on_throw_broken)
	p1.throw_connected.connect(_on_throw_connected)
	p2.throw_connected.connect(_on_throw_connected)
	p1.speaker_slam_triggered.connect(_on_speaker_slam)
	p2.speaker_slam_triggered.connect(_on_speaker_slam)
	p1.strike_resolved.connect(_on_strike_resolved)
	p2.strike_resolved.connect(_on_strike_resolved)
	# Signature-move staging (2026-11-22): the arena only reacts to cues; damage and hitboxes
	# already resolved inside BaseFighter / ProjectileWave.
	p1.attack_became_active.connect(_on_attack_active)
	p2.attack_became_active.connect(_on_attack_active)
	p1.projectile_spawned.connect(_on_projectile_spawned)
	p2.projectile_spawned.connect(_on_projectile_spawned)
	p1.taunt_callout.connect(_on_taunt_callout)
	p2.taunt_callout.connect(_on_taunt_callout)
	p1.died.connect(_on_fighter_died)
	p2.died.connect(_on_fighter_died)

	# The phase palette must exist before the round controller applies round 1 lighting.
	_init_visuals()
	_refresh_debug_chip()
	rounds.setup(p1, p2, self)
	if not rounds.round_ended.is_connected(_on_round_ended):
		rounds.round_ended.connect(_on_round_ended)
	if not rounds.round_started.is_connected(_on_round_started):
		rounds.round_started.connect(_on_round_started)
	if not rounds.match_ended.is_connected(_on_match_ended):
		rounds.match_ended.connect(_on_match_ended)
	# PART XXXIII: round 1 is prepared here — Night lighting, both positions, the banner — but it
	# does not tick while LOADING covers the screen. `_process` releases the hold the frame the
	# overlay is gone, so the announce and the 60 s clock both start on a visible arena.
	rounds.boot_hold = true
	if rounds.enabled:
		rounds.start_match()          # Round 1 lighting is applied by the round controller
	else:
		set_time_of_day(_time_phase, 0.0)

	music.finished.connect(_restart_click_loop)
	# PART XXV P4 (2026-12-06): the beat used to start HERE, one frame before the LOADING overlay
	# existed, so its first mix (a multi-megabyte MP3 decode) landed on the frame the loader
	# appeared in — the ~120 ms first-play entry in the hitch ring. It is now started inside
	# `run_warmup()`, muted, and restored once it has mixed twice.

	_cap_particles()
	# Fix pass commit 3: every first-use cost is paid here, behind a LOADING overlay, instead of
	# on the first jab of the first round. Async: the boot continues into round 1 while it runs.
	run_warmup()


## Record a fighter's state and drawing for the frame being drawn, as events, so a frame over
## 50 ms can say what changed in it. Called only when `&perf=1` is on.
func _perf_sample(f: BaseFighter, slot: int) -> void:
	if f == null:
		return
	if f.state != _perf_state[slot]:
		_perf_state[slot] = f.state
		PerfProbe.event(PerfProbe.EV_STATE, f.fighter_key, BaseFighter.STATE_LABEL[f.state])
	if f.sprite == null:
		return
	var anim: StringName = f.sprite.animation
	if anim != _perf_anim[slot]:
		_perf_anim[slot] = anim
		PerfProbe.event(PerfProbe.EV_ANIM, f.fighter_key, anim)


func _process(delta: float) -> void:
	# PART XXXIII: release round 1 only once the LOADING overlay is gone. `warmup_done` is set by
	# `run_warmup()` (and immediately in its headless branch, which never shows the overlay), and
	# `_loading_layer` is cleared by `_hide_loading_overlay()`, so this is the first frame the
	# arena is actually on screen.
	if rounds != null and rounds.boot_hold and warmup_done and _loading_layer == null:
		rounds.boot_hold = false
	# `&perf=1`: one static bool read on the shipped build; the overlay's whole input otherwise.
	if _perf:
		_perf_sample(p1, 0)
		_perf_sample(p2, 1)
		PerfProbe.frame(delta * 1000.0)
	# PART XXXII: `&qa_freeze=hit1` stops the wall clock on the first hitstop frame. The pose was
	# already chosen inside the physics tick that landed the hit, so freezing here holds the
	# contact drawing (K's palm) and not the frame before it. `time_scale` 0 freezes physics and
	# animation; `_process` keeps running, so the readout keeps publishing what is on screen.
	if _qa_freeze_hit and not _qa_freeze_done:
		var frozen: bool = (p1 != null and int(p1.get("_hitstop_frames")) > 0) \
				or (p2 != null and int(p2.get("_hitstop_frames")) > 0)
		if frozen:
			_qa_freeze_done = true
			Engine.time_scale = 0.0
			print("[qa] frozen on the first hitstop frame (p1 tick %d, p2 tick %d)" % [
				p1.attack_tick() if p1 != null else -1, p2.attack_tick() if p2 != null else -1])
	# The two QA drivers are alternatives: `&qa_seq=1` presses every action itself, so the
	# older K-only hook must not also press.
	if _qa_seq:
		_qa_k_delay = -1.0
	else:
		_qa_k_hook(delta)
	hitch_log.record_frame(delta, _hitch_tag)
	if hitch_log.spike_count() != _hitch_spike_seen:
		_hitch_spike_seen = hitch_log.spike_count()
		_refresh_debug_chip()
	_govern_quality(delta)
	_thump = maxf(0.0, _thump - delta * THUMP_DECAY)
	if _note_delay > 0.0:
		_note_delay = maxf(0.0, _note_delay - delta)
		if _note_delay <= 0.0:
			_flush_strike_note()
	_follow_action(delta)
	_update_shake(delta)
	_push_beat_phase()
	hud.queue_redraw()


## The moving-hold idle grooves on the real 132 BPM grid, so the beat phase is pushed to both
## 3D bodies once a frame. It is the same `BeatService` clock that judges input — read only,
## never used to decide anything (§9 item 1 still judges the press).
func _push_beat_phase() -> void:
	if arena3d == null or arena3d.models == null:
		return
	var phase := beat.beat_phase() if beat != null else 0.0
	for side in arena3d.models:
		var model := arena3d.models[side] as FighterModel3D
		if model != null:
			model.beat_phase = phase


## F3 playtest readout (issue 1 step 8). Prints, for every fighter, the facing yaw of the
## `VisualPivot`, the body's world-space forward, the angle between that forward and the
## nearest ±X axis, and the animation that is actually playing. A forward further than 5°
## off ±X is flagged WRONG so a broken upload cannot pass by looking plausible in motion.
func print_facing_debug() -> void:
	print("\n=== FACING (F3) ===")
	for side in ["p1", "p2"]:
		var fighter: BaseFighter = _fighter_of(side)
		if fighter == null:
			continue
		var model := _model_of(side)
		var name := FighterRoster.display_name(fighter.fighter_key)
		var anim := _anim_of(fighter)
		if model == null:
			print("%-14s key=%s  facing=%+d  NO 3D MODEL (2D sprite)  anim=%s"
				% [side.to_upper() + " " + name, fighter.fighter_key, fighter.facing, anim])
			continue
		var fwd := model.world_forward()
		var err := rad_to_deg(acos(clampf(absf(fwd.x), 0.0, 1.0)))
		print("%-14s key=%-14s state=%-14s facing=%+d  pivot_yaw=%+7.1f deg  forward=(%+.3f, %+.3f)  off±X=%5.1f deg  %s  anim=%s"
			% [side.to_upper() + " " + name, fighter.fighter_key,
				BaseFighter.State.keys()[fighter.state], fighter.facing,
				model.facing_yaw_deg(), fwd.x, fwd.z, err,
				"OK" if err <= 5.0 else "WRONG", anim])
	print("=== END FACING ===\n")


## F6 (PART B commit 4): A/B the clean lighting look against the previous graded one. Clean is
## the default at boot. Presentation only: no light is created, moved, re-parented or retimed,
## and neither the camera nor a fighter's facing is touched, so the frame the owner compares is
## exactly the same shot under two looks.
func toggle_lighting_look() -> bool:
	if arena3d == null:
		return false
	var legacy := arena3d.toggle_look()
	_refresh_debug_chip()
	if hud != null:
		hud.show_toast("LOOK · %s · F6" % arena3d.look_label())
	print("[look] %s (%s)" % [arena3d.look_label(),
		"ACES + glow + fog" if legacy else "linear, no glow, no fog"])
	return legacy


## Which look is live, for the audits and the HUD chip.
func look_label() -> String:
	return arena3d.look_label() if arena3d != null else ""


## F7: Fast (MSAA off) → Crisp (2×, default) → Max (4×).
func cycle_render_quality() -> void:
	apply_render_quality((quality_index + 1) % QUALITY_MODES.size())


func apply_render_quality(index: int) -> void:
	quality_index = clampi(index, 0, QUALITY_MODES.size() - 1)
	if is_inside_tree():
		get_viewport().msaa_3d = int(QUALITY_MODES[quality_index]["msaa"])
	_refresh_debug_chip()
	if hud != null:
		hud.show_toast("QUALITY · %s · F7" % render_quality_label())
	_tag_hitch(&"quality_change")
	print("[quality] %s (MSAA index %d, 3D scale %.2f)" % [render_quality_label(),
		int(QUALITY_MODES[quality_index]["msaa"]), adaptive_quality.scale])


func render_quality_label() -> String:
	return String(QUALITY_MODES[quality_index]["name"])


## Boot: cache the pixel-capped 3D scale, write it once, and select the default quality. The
## governor in `_process` only ever adjusts from this value.
func _setup_render_quality() -> void:
	var dpr := 1.0
	if is_inside_tree():
		dpr = float(DisplayServer.screen_get_scale(DisplayServer.window_get_current_screen()))
		if dpr <= 0.0:
			dpr = 1.0
		adaptive_quality.configure(Vector2(get_window().size), dpr)
		get_viewport().scaling_3d_scale = adaptive_quality.scale
	apply_render_quality(1)
	print("[quality] startup 3D scale %.2f (cap %.2f, window %s, dpr %.2f)" % [
		adaptive_quality.scale, adaptive_quality.cap_scale, str(get_window().size), dpr])


## Frame-time governor. Scalar math only, and the viewport is written only when the requested
## scale actually changed AND the round is not live: a new 3D scale reallocates the render targets,
## which is itself a freeze, so it may only land between rounds (fix pass commit 3).
func _govern_quality(delta: float) -> void:
	var want: float = adaptive_quality.step(delta, Engine.get_frames_per_second())
	_quality_pending = want
	if not quality_writes_allowed():
		return
	var viewport := get_viewport()
	if viewport != null and not is_equal_approx(viewport.scaling_3d_scale, want):
		viewport.scaling_3d_scale = want
		_tag_hitch(&"quality_change")


## One persistent chip carries every presentation toggle, so F4's toast and F6/F7's chip can
## never fight over the same corner.
func _refresh_debug_chip() -> void:
	if hud == null:
		return
	var parts: Array[String] = []
	if arena3d != null:
		parts.append("LOOK %s · F6" % arena3d.look_label())
	parts.append("QUALITY %s · F7" % render_quality_label())
	for line in hitch_log.recent():
		parts.append("HITCH " + line)
	if comic_callouts != null:
		parts.append("CALLOUTS %s · F8" % ("ON" if comic_callouts.callout_enabled else "OFF"))
	hud.set_debug_chip("   ·   ".join(parts))


## F4 live toggle for the stepped arcade pose quantization (Stefan Iverson system 1). Both
## fighters share the one switch, so the yard can never end up with one body stepped and one
## smooth. Presentation only: no hitbox, timing, damage or beat value is involved.
func toggle_stepped_arcade() -> void:
	var on := not AnimationFeel.stepped_arcade
	AnimationFeel.stepped_arcade = on
	for side in ["p1", "p2"]:
		var model := _model_of(side)
		if model != null:
			model.set_stepped_arcade(on)
	if hud != null:
		hud.show_toast("STEPPED ARCADE · %s" % ("ON" if on else "OFF"))
	print("[feel] stepped arcade %s" % ("ON" if on else "OFF"))


func _fighter_of(side: String) -> BaseFighter:
	return p1 if side == "p1" else p2


func _model_of(side: String) -> FighterModel3D:
	if arena3d == null or arena3d.models == null:
		return null
	return arena3d.models.get(side) as FighterModel3D


func _anim_of(fighter: BaseFighter) -> String:
	var model := _model_of("p1" if fighter == p1 else "p2")
	if model != null:
		var clip := model.current_animation_name()
		if clip != "":
			return clip
	return BaseFighter.State.keys()[fighter.state]


func _unhandled_input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not event.pressed or event.echo:
		return
	match (event as InputEventKey).physical_keycode:
		KEY_ESCAPE:
			# Back to Character & Match Setup with the selection intact (B1).
			MatchSetup.escape_to_setup()
		KEY_R:
			get_tree().reload_current_scene()
		KEY_G:
			_dummy_guard = not _dummy_guard
			if sparring != null:
				sparring.manual_guard = _dummy_guard
		KEY_Y:
			if sparring != null:
				sparring.cycle_mode()
		KEY_M:
			# Post-KO the M key auditions the beats; during the fight it stays the mute toggle.
			if _match_over:
				MusicBed.cycle()
				hud.show_music_toast("MUSIC · %s · M TO CYCLE" % MusicBed.label())
			else:
				_set_muted(not _muted)
		KEY_B:
			_spawn_bird()
		KEY_V:
			hud.toggle_subtitles()
		KEY_F3:
			print_facing_debug()
		KEY_F4:
			# Stefan Iverson system 1: stepped arcade pose quantization, ON by default, live.
			toggle_stepped_arcade()
		KEY_F6:
			# PART B commit 4: clean look vs the previous graded look, live on the same shot.
			toggle_lighting_look()
		KEY_F7:
			# PART B commit 5: Fast / Crisp / Max MSAA on the 3D buffer.
			cycle_render_quality()
		KEY_F8:
			# PART D: comic callouts on/off, live, through the existing debug path.
			if comic_callouts != null:
				var on := comic_callouts.toggle_enabled()
				if hud != null:
					hud.show_toast("COMIC CALLOUTS · %s" % ("ON" if on else "OFF"))
				_refresh_debug_chip()
		KEY_F9:
			# PART L4: strike FX on/off as one switch, so the finisher can be A/B'd cleanly.
			var fx_on := toggle_strike_fx()
			if hud != null:
				hud.show_toast("STRIKE FX · %s" % ("ON" if fx_on else "OFF"))
			_refresh_debug_chip()


# =========================================================================
# Push separation (AGENTS.md §9 backlog item B7)
# =========================================================================
## Deferred so it runs after both fighters have finished their own `move_and_slide()`
## this physics tick — the arena is the parent node, so its `_physics_process` runs first.
func _physics_process(_delta: float) -> void:
	# PART XXXV: the arena ticks BEFORE the fighters, so this is the position each body starts
	# the tick from. `_hold_back_walk()` (deferred, after both have moved) uses it to undo a
	# back-walk that the flag forbids.
	_pre_x1 = p1.global_position.x if p1 != null else 0.0
	_pre_x2 = p2.global_position.x if p2 != null else 0.0
	# PART XXXIV: the diagnostic read-out, before the early return below so it sees every tick.
	# Read-only; prints and records nothing else.
	if _p34_trace:
		_p34_trace_tick()
	if _jump_trace:
		_jump_trace_tick()
	# PART XXIII C3: the state each body ended LAST tick, so the deferred separation can tell a
	# body that has just landed (JUMP → IDLE) from one that was always standing.
	_prev_states = {"p1": p1.state if p1 != null else -1, "p2": p2.state if p2 != null else -1}
	if _separation_queued:
		return
	_separation_queued = true
	call_deferred("_separate_fighters")


func _separate_fighters() -> void:
	_separation_queued = false
	# PART XXXV: `&jump_cross=1` runs even while the airborne body has the push disabled below,
	# which is exactly the window it is about.
	_hold_back_walk()
	if not _separation_allowed():
		return
	var pos1 := p1.global_position
	var pos2 := p2.global_position
	var distance := pos2.x - pos1.x
	if absf(distance) >= BODY_GAP:
		return
	# A body that has just come down on top of the other is untangled over several ticks
	# toward the far side; everything else keeps the ordinary one-tick spacing exactly.
	if _resolve_landing_overlap():
		return
	var dir := 1.0 if distance >= 0.0 else -1.0
	# Split the correction evenly, then let the speaker-stack walls absorb what they can.
	var half := (BODY_GAP - absf(distance)) * 0.5
	var x1 := pos1.x - dir * half
	var x2 := pos2.x + dir * half
	x1 = clampf(x1, BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT)
	x2 = clampf(x2, BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT)
	if absf(x2 - x1) < BODY_GAP:
		# One body is pinned against a stack: the free one takes the whole remainder.
		if x1 <= BaseFighter.STAGE_LEFT + 0.5:
			x2 = minf(x1 + BODY_GAP, BaseFighter.STAGE_RIGHT)
		elif x2 >= BaseFighter.STAGE_RIGHT - 0.5:
			x1 = maxf(x2 - BODY_GAP, BaseFighter.STAGE_LEFT)
	# PART XXIX (2026-12-06) — `&landing_cap=1`: the half-split above can hand a body a whole
	# frame's worth of correction at once (17.9 px in one tick on a landing). Capping each body's
	# travel at `LANDING_RESOLVE_SPEED` spreads the same correction over the next few ticks and
	# never changes where it ends up. Without the flag this block does not run.
	if _landing_cap:
		var cap := LANDING_RESOLVE_SPEED * get_physics_process_delta_time()
		x1 = move_toward(pos1.x, x1, cap)
		x2 = move_toward(pos2.x, x2, cap)
	_record_landing_debug("split", pos1.x, pos2.x, x1, x2, {
		"gap_in": snappedf(absf(distance), 0.001),
		"half": snappedf(half, 0.001),
		"dir": dir,
		"capped": _landing_cap,
	})
	if is_equal_approx(x1, pos1.x) and is_equal_approx(x2, pos2.x):
		return
	pos1.x = x1
	pos2.x = x2
	p1.global_position = pos1
	p2.global_position = pos2


## PART XXXV — `&jump_cross=1`, first half: **a grounded body cannot walk away from an opponent
## who is airborne above the pass height.** One rule, and the smallest possible one: only the
## component that moves AWAY is removed, and only while the opponent's sole is above the pass
## height and the two are within `JUMP_OVER_REACH_PX`. Walking in, guarding, crouching, attacking
## and the airborne body itself are untouched, and a retreat that STARTED before takeoff still
## escapes because the gap is already wider than the arc can close.
##
## It lives here, not in the fighter, because this deferred pass is the one place that runs after
## BOTH bodies have moved: the rule reverts a measured displacement instead of hoping a state
## path obeys a velocity clamp. Off unless the URL asks.
const JUMP_OVER_REACH_PX := 190.0
var _jump_cross_hold := false
var _pre_x1 := 0.0
var _pre_x2 := 0.0


func _hold_back_walk() -> void:
	if not _jump_cross_hold or p1 == null or p2 == null:
		return
	_hold_one(p1, p2, _pre_x1)
	_hold_one(p2, p1, _pre_x2)


func _hold_one(f: BaseFighter, other: BaseFighter, before_x: float) -> void:
	if f.sole_height_m() > f.jump_pass_height:
		return                      # the airborne body is never held
	if other.sole_height_m() <= other.jump_pass_height:
		return                      # nobody is over it
	var dx := f.global_position.x - other.global_position.x
	if absf(dx) > JUMP_OVER_REACH_PX:
		return
	var moved := f.global_position.x - before_x
	if absf(moved) < 0.01:
		return
	if signf(moved) != signf(dx):
		return                      # walking IN is allowed; only the away component is removed
	f.global_position.x = before_x
	f.velocity.x = 0.0


## Separation only exists for two grounded bodies that are in control of their position.
func _separation_allowed() -> bool:
	if p1 == null or p2 == null:
		return false
	if p1.state in NO_SEPARATION_STATES or p2.state in NO_SEPARATION_STATES:
		return false
	# PART XXIII C3: a body whose SOLE is more than `jump_pass_height` (0.30 m) above the sand
	# neither pushes nor is pushed. That is the whole crossing rule — hurtboxes and attack
	# rects are untouched, and the moment the sole drops back under 0.30 m the 64 px spacing
	# applies again (via the capped landing resolve below, never a teleport).
	if _above_pass_height(p1) or _above_pass_height(p2):
		return false
	return true


## C3: is this body high enough to pass over the other's pushbox?
func _above_pass_height(fighter: BaseFighter) -> bool:
	return fighter.sole_height_m() > fighter.jump_pass_height


## C3: untangle a landing that came down inside the 64 px gap. The lander is moved toward the
## FAR side of the other body at `LANDING_RESOLVE_SPEED`, and if a stage bound pins it there the
## other body yields the remainder at the same capped speed. No teleport, never out of bounds.
## Returns true when it handled this tick's overlap.
func _resolve_landing_overlap() -> bool:
	var lander: BaseFighter = null
	var other: BaseFighter = null
	for key in ["p1", "p2"]:
		var f: BaseFighter = p1 if key == "p1" else p2
		if f == null:
			continue
		var was_jump: bool = int(_prev_states.get(key, -1)) == BaseFighter.State.JUMP
		if was_jump and f.state == BaseFighter.State.IDLE:
			lander = f
			other = p2 if key == "p1" else p1
			break
	if lander == null or other == null:
		return false
	var cap: float = LANDING_RESOLVE_SPEED * get_physics_process_delta_time()
	var side := 1.0 if lander.global_position.x >= other.global_position.x else -1.0
	# PART XXXV (`&jump_cross=1`): a jump whose centre already crossed the opponent's centre
	# finishes on the far side, instead of losing the crossing to a one-tick ordering on the
	# landing tick. Off by default; with the flag off this branch never runs.
	if lander.jump_cross_latch and lander.jump_passed_over and lander.jump_takeoff_side() != 0.0:
		side = -lander.jump_takeoff_side()
	var target := clampf(other.global_position.x + side * BODY_GAP,
		BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT)
	var lander_x_before := lander.global_position.x
	var other_x_before := other.global_position.x
	lander.global_position.x = move_toward(lander.global_position.x, target, cap)
	var other_target := 0.0
	if absf(lander.global_position.x - other.global_position.x) < BODY_GAP - 0.5:
		other_target = clampf(lander.global_position.x - side * BODY_GAP,
			BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT)
		other.global_position.x = move_toward(other.global_position.x, other_target, cap)
	# PART XXIX: name the side choice, because it is the lander's position on the first IDLE tick
	# — not his approach direction and not his momentum.
	_record_landing_debug("resolve", lander_x_before, other_x_before,
		lander.global_position.x, other.global_position.x, {
			"lander": "p1" if lander == p1 else "p2",
			"side": side,
			"target": snappedf(target, 0.001),
			"other_target": snappedf(other_target, 0.001),
			"lander_before": snappedf(lander_x_before, 0.001),
			"other_before": snappedf(other_x_before, 0.001),
		})
	return true


# =========================================================================
# PART XXXIV — `&p34trace=1`, the diagnostic motion read-out
# =========================================================================
## Exact value only, so a stray parameter cannot slow a shipped match down.
static func should_p34_trace(search_query: String) -> bool:
	return query_value(search_query, "p34trace") == "1"


# =========================================================================
# PART XXXV — `&jump_trace=1`, the jump-over read-out for a real match
# =========================================================================
## Exact value only, so a stray parameter cannot print during a shipped match.
static func should_jump_trace(search_query: String) -> bool:
	return query_value(search_query, "jump_trace") == "1"


## QA tools set this directly, so a headless probe drives the same code path the URL flag does.
func qa_set_jump_trace(on: bool) -> void:
	_jump_trace = on


## `&jump_cross=1`: exact value only.
static func should_jump_cross(search_query: String) -> bool:
	return query_value(search_query, "jump_cross") == "1"


## Written on BOTH bodies: the rule is symmetric, and a fighter never reads another's copy.
func qa_set_jump_cross(on: bool) -> void:
	qa_set_jump_cross_parts(on, on)


## The two halves separately, so a probe can measure each one alone. Both are what
## `&jump_cross=1` turns on together.
func qa_set_jump_cross_parts(hold: bool, latch: bool) -> void:
	_jump_cross_hold = hold
	for f in [p1, p2]:
		if f != null:
			f.jump_cross_latch = latch


## One line per P1 jump, printed on the landing tick. Every number is MEASURED from the live
## bodies: the takeoff gap on the tick the jump started, the tallest sole height, the ticks the
## sole was above the pass height, the tick the bodies swapped sides, and which side P1 settled
## on. No position, timer or constant is written.
func _jump_trace_tick() -> void:
	if p1 == null or p2 == null:
		return
	var state := p1.state
	var prev := int(_jt.get("state", -1))
	var x1 := p1.global_position.x
	var x2 := p2.global_position.x
	var gap := absf(x1 - x2)
	if state == BaseFighter.State.JUMP and prev != BaseFighter.State.JUMP:
		_jt = {
			"state": state,
			"t": 0,
			"gap0": gap,
			"side0": signf(x1 - x2),
			"apex": 0.0,
			"pass_in": -1,
			"pass_out": -1,
			"switch": -1,
			"vx0": p1.velocity.x,
			"p2_move": 0.0,
			"p2_attacking": false,
		}
		return
	if int(_jt.get("state", -1)) != BaseFighter.State.JUMP:
		_jt["state"] = state
		return
	# Airborne: accumulate.
	_jt["t"] = int(_jt["t"]) + 1
	_jt["apex"] = maxf(float(_jt["apex"]), p1.sole_height_m())
	# Positive means the defender CLOSED on Feedback, whichever side he started on.
	_jt["p2_move"] = float(_jt["p2_move"]) - p2.velocity.x * signf(x2 - x1) / 60.0
	if p2.state in [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE]:
		_jt["p2_attacking"] = true
	if int(_jt["pass_in"]) < 0 and p1.sole_height_m() > p1.jump_pass_height:
		_jt["pass_in"] = int(_jt["t"])
	if int(_jt["pass_out"]) < 0 and int(_jt["pass_in"]) > 0 \
			and p1.sole_height_m() <= p1.jump_pass_height:
		_jt["pass_out"] = int(_jt["t"])
	if int(_jt["switch"]) < 0 and signf(x1 - x2) != float(_jt["side0"]):
		_jt["switch"] = int(_jt["t"])
	_jt["state"] = state
	if state == BaseFighter.State.JUMP:
		return
	# Landed: report.
	var side1 := signf(x1 - x2)
	var p2_move := float(_jt["p2_move"])
	var behaviour := "standing"
	if p2_move > 8.0:
		behaviour = "approaching"
	elif p2_move < -8.0:
		behaviour = "retreating"
	if bool(_jt["p2_attacking"]):
		behaviour += "+attacking"
	print("[jump] gap0 %.1f px  vx0 %+.0f  apex %.2f m  air %d t  pass %d..%d (%d t)  switch %s  land %s  gap %.1f  p2 %s (%+.0f px)" % [
		float(_jt["gap0"]), float(_jt["vx0"]), float(_jt["apex"]), int(_jt["t"]),
		int(_jt["pass_in"]), int(_jt["pass_out"]),
		maxi(0, int(_jt["pass_out"]) - int(_jt["pass_in"])),
		("—" if int(_jt["switch"]) < 0 else "t%d" % int(_jt["switch"])),
		("FAR" if side1 != float(_jt["side0"]) else "NEAR"), gap, behaviour, p2_move])
	_jt = {"state": state}


## PART XXXIV: QA tools set this directly (so a headless probe can prove the same code path the
## browser flag runs); `&p34trace=1` above is the browser's way in.
func qa_set_p34_trace(on: bool) -> void:
	_p34_trace = on
	if on:
		landing_debug_on = true


## One console line every `P34_TRACE_EVERY` physics ticks. Every value is READ from the live
## bodies, the live camera and the arena's own `landing_debug` rows; the function writes no
## position, timer or constant. `fx` is a fixed stage point (the stage-centre column) projected
## with the live camera, so "the stage slid" is arithmetic instead of an impression.
const P34_TRACE_EVERY := 6

func _p34_trace_tick() -> void:
	if p1 == null or p2 == null or arena3d == null or arena3d.camera == null:
		return
	var x1 := p1.global_position.x
	var x2 := p2.global_position.x
	var sx1 := _p34_screen_x(x1)
	var sx2 := _p34_screen_x(x2)
	var cam := arena3d.camera.position.x
	var fx := _p34_screen_x(Arena3D.CENTER_PX)
	if _p34_trace_prev.is_empty():
		_p34_trace_prev = {"x1": x1, "x2": x2, "sx1": sx1, "sx2": sx2,
			"cam": cam, "fx": fx, "cursor": landing_debug.size()}
		_p34_trace_acc = {"n": 0, "dx1": 0.0, "dx2": 0.0, "dsx1": 0.0, "dsx2": 0.0,
			"dcam": 0.0, "dfx": 0.0, "push1": 0.0, "push2": 0.0, "still": 0}
		print("[p34] trace on: walk %.0f px/s, gap %.0f px, limits %.0f/%.0f, camera clamp %.3f..%.3f m" % [
			p1.walk_speed, BODY_GAP, BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT,
			Arena3D.CAMERA_MIN_X, Arena3D.CAMERA_MAX_X])
		return
	var prev: Dictionary = _p34_trace_prev
	var acc: Dictionary = _p34_trace_acc
	var push1 := 0.0
	var push2 := 0.0
	var cursor := int(prev["cursor"])
	while cursor < landing_debug.size():
		var row: Dictionary = landing_debug[cursor]
		push1 += float(row.get("move1", 0.0))
		push2 += float(row.get("move2", 0.0))
		cursor += 1
	acc["n"] = int(acc["n"]) + 1
	acc["dx1"] = float(acc["dx1"]) + absf(x1 - float(prev["x1"]))
	acc["dx2"] = float(acc["dx2"]) + absf(x2 - float(prev["x2"]))
	acc["dsx1"] = float(acc["dsx1"]) + absf(sx1 - float(prev["sx1"]))
	acc["dsx2"] = float(acc["dsx2"]) + absf(sx2 - float(prev["sx2"]))
	acc["dcam"] = float(acc["dcam"]) + absf(cam - float(prev["cam"]))
	acc["dfx"] = float(acc["dfx"]) + absf(fx - float(prev["fx"]))
	acc["push1"] = float(acc["push1"]) + absf(push1)
	acc["push2"] = float(acc["push2"]) + absf(push2)
	if absf(x1 - float(prev["x1"])) < 0.005:
		acc["still"] = int(acc["still"]) + 1
	_p34_trace_prev = {"x1": x1, "x2": x2, "sx1": sx1, "sx2": sx2,
		"cam": cam, "fx": fx, "cursor": cursor}
	var n := int(acc["n"])
	if n < P34_TRACE_EVERY:
		return
	var gap_pre := 0.0
	for i in range(landing_debug.size() - 1, maxi(-1, cursor - n - 1), -1):
		var row2: Dictionary = landing_debug[i]
		gap_pre = float(row2.get("gap_p", 0.0))
		break
	print("[p34] t=%d %s x1 %.1f x2 %.1f | world %.2f/%.2f px/t | screen %.2f/%.2f px/t rel %.2f | cam %.3f m | stage %.1f px | push %.2f/%.2f | gap^ %.1f | still %d/%d" % [
		Engine.get_physics_frames(),
		("CONTACT" if gap_pre > 0.0 and gap_pre < BODY_GAP + 0.5 else "free   "),
		x1, x2,
		float(acc["dx1"]) / float(n), float(acc["dx2"]) / float(n),
		float(acc["dsx1"]) / float(n), float(acc["dsx2"]) / float(n),
		absf(float(acc["dsx1"]) - float(acc["dsx2"])) / float(n),
		cam, fx, float(acc["push1"]) / float(n), float(acc["push2"]) / float(n),
		gap_pre, int(acc["still"]), n])
	acc["n"] = 0
	acc["dx1"] = 0.0
	acc["dx2"] = 0.0
	acc["dsx1"] = 0.0
	acc["dsx2"] = 0.0
	acc["dcam"] = 0.0
	acc["dfx"] = 0.0
	acc["push1"] = 0.0
	acc["push2"] = 0.0
	acc["still"] = 0


func _p34_screen_x(px: float) -> float:
	if arena3d == null or arena3d.camera == null:
		return 0.0
	var at := Vector3(Arena3D.px_to_world_x(px), 0.0, 0.0)
	return snappedf(arena3d.camera.unproject_position(at).x, 0.1)


# =========================================================================
# Sound (AGENTS.md §9 backlog item B8)
# =========================================================================
## Mute toggle for everything: the dev click loop and the procedural SFX together, so one
## key never leaves half the game talking. The Master bus carries both, and muting the bus
## (rather than pausing the stream) keeps the 132 BPM clock running, so unmuting never
## desyncs the beat judgement from the music.
func _set_muted(value: bool) -> void:
	_muted = value
	AudioServer.set_bus_mute(AudioServer.get_bus_index(&"Master"), value)
	Sfx.set_muted(value)
	if SoundClash != null:
		SoundClash.set_muted(value)


func is_muted() -> bool:
	return _muted


## Impact cue. Blocked contacts knock, plain contacts thud, and a strike judged on the beat
## gets the sub-bass punch so timing reads with the music muted.
func _on_strike_resolved(attacker: BaseFighter, target: BaseFighter, result: Dictionary) -> void:
	_tag_hitch(&"hit")
	# PART D: any contact — clean, blocked or parried — confirms the attack's ACTIVE window,
	# so the comic callouts never report the same strike as a whiff.
	if comic_callouts != null and attacker != null:
		comic_callouts.note_contact(attacker)
	if bool(result.get("ignored", false)) or bool(result.get("parried", false)):
		return                    # a parry has its own cue, fired from the fighter signal
	# Event-driven sound clash engine (AGENTS.md §9 item 46): any significant single hit
	# fires the attacker's DJ tag through the tape-delay bus, with no combo/pull-up gate.
	if SoundClash != null:
		SoundClash.on_strike(result, attacker, target)
	var on_beat := bool(result.get("on_beat", false))
	if on_beat:
		Sfx.play(&"hit_onbeat")
	elif bool(result.get("blocked", false)):
		Sfx.play(&"block")
	else:
		Sfx.play(&"hit")

	# B4 / §9 item 21: the struck body flashes for two ticks and throws a contact burst —
	# white/gold when the input was off the beat, green/gold when it was on it.
	if target != null and not bool(result.get("blocked", false)):
		target.flash_impact(on_beat)
	if target != null:
		_add_spark(target.global_position + Vector2(0.0, -110.0),
			&"hit_onbeat" if on_beat else &"hit")
	var fx_point := target.global_position + Vector2(0.0, -110.0) if target != null \
		else attacker.global_position + Vector2(0.0, -100.0)
	# PART L: ONE coordinator per resolved strike. The contact, the counter flag and the
	# on-beat flag are three readings of the same instant, fed in as contributions to one record,
	# so a heavy counter landed on the beat draws one spark, one word and one ring instead of one
	# of each per reading (AGENTS.md PART L1).
	var speaker_box := _speaker_box_qualifies(attacker, result)
	if speaker_box:
		# The blowout owns this strike's word and fires on the death signal, one frame later.
		_speaker_box_pending = attacker
	var strike_out: Dictionary = {}
	if strike_fx != null and arena3d != null:
		strike_fx.begin(attacker, target, result, arena3d.world_point_of(fx_point), speaker_box)
		strike_fx.contribute(&"blocked" if bool(result.get("blocked", false)) else &"hit")
		if bool(result.get("counter", false)):
			strike_fx.contribute(&"counter")
		if on_beat:
			strike_fx.contribute(&"beat")
		if StringName(result.get("attack_id", &"")) in BaseFighter.HEAVY_ATTACK_IDS:
			strike_fx.contribute(&"heavy")
		if bool(result.get("ko", false)):
			strike_fx.contribute(&"ko")
		strike_out = strike_fx.commit()
	var fx_word_ok := strike_fx == null or bool(strike_out.get("word", false))
	var fx_notes_ok := strike_fx == null or bool(strike_out.get("notes", false))
	# Punish: the hit interrupted an attack or a taunt, so it gets the show-off callout.
	if bool(result.get("punish", false)) and not bool(result.get("blocked", false)) \
			and fx_word_ok and not speaker_box:
		_announce_callout(&"punish")

	# Patois callouts (AGENTS.md §8). TUMP OUT HIM TEET! answers a heavy upper-box / tump
	# contact, the proverbs answer counters, and TEK WEH HIM MIC! answers a stun/down.
	var hit_id := StringName(result.get("attack_id", &""))
	var unblocked := not bool(result.get("blocked", false))
	# L!kkle Moore's dictionary slam on a counter is his named moment: TEK WEH HIM MIC!
	# replaces the generic line instead of stacking two pills.
	var kid_mic_counter := attacker != null and attacker.fighter_key == &"young_selecta" \
		and bool(result.get("counter", false)) and (hit_id == &"strong" or hit_id == &"upper_box")
	# PART L2d: on the qualifying K.O. the finisher features `BRAGADAPS!` at the cabinet, so the
	# ordinary hit/K.O. word is suppressed for this strike instead of stacking under it.
	if unblocked and not speaker_box and fx_word_ok:
		if kid_mic_counter:
			_announce_callout(&"stun")
		else:
			var impact_kind := _impact_callout(hit_id, bool(result.get("counter", false)),
				attacker.fighter_key if attacker != null else &"")
			if impact_kind != &"":
				_announce_callout(impact_kind)
	if arena3d != null:
		arena3d.hit_kick(0.9 if bool(result.get("counter", false)) else 0.3)
		# Hit-stop camera punch: sized from the freeze this contact actually caused, so a jab
		# flicks the lens and a counter or K.O. kicks it. `_hitstop_frames` is read, never
		# written — the camera cannot extend or shorten a freeze.
		arena3d.hitstop_punch(target._hitstop_frames if target != null else 0,
			1.3 if bool(result.get("counter", false)) else 1.0)
		arena3d.pulse_speakers(0.8 if unblocked else 0.3)
		# DJs and crowd answer the contact itself (owner request, 2026-11-22). The cue only
		# starts their staggered timers; no combat value is read back out of the yard.
		if unblocked and attacker != null:
			var heavy_contact := hit_id in BaseFighter.HEAVY_ATTACK_IDS \
				or bool(result.get("counter", false))
			arena3d.notify_combat_event(&"heavy_hit" if heavy_contact else &"hit",
				_corner_of(attacker), on_beat)

	# 2.5D impact juice (AGENTS.md §9 item 41): musical-note trails on heavies and on-beat
	# contacts, and the black-and-gold comic frame plus a micro-zoom on a counter-hit. Light
	# jabs stay clean so a fast exchange is still readable.
	if target == null:
		return
	if not bool(result.get("blocked", false)):
		var attack_id := StringName(result.get("attack_id", &""))
		var heavy_hit := attack_id in BaseFighter.HEAVY_ATTACK_IDS
		var face := attacker.facing if attacker != null else 1
		if (heavy_hit or on_beat) and fx_notes_ok:
			# PART L1: the coordinator has already decided the note burst is affordable (it is
			# the first cue trimmed when the callout pool is spent). The notes leave once the
			# contact spark has started to clear, from one preallocated slot.
			_schedule_strike_note(target.global_position + Vector2(0.0, -96.0), face, heavy_hit)
		if bool(result.get("counter", false)):
			_add_impact_frame(&"counter")
			_zoom_punch_burst(0.06)
			_on_shake(1.0, 0.20)


## Headless probe (owner playtest, 2026-11-23): no background beat may be audible while a
## round is live. True when the bed is off and its player is stopped at silence.
func music_bed_silent() -> bool:
	return MusicBed.is_off() and not MusicBed.is_playing() \
		and MusicBed.current_db() <= MusicBed.SILENT_DB + 0.01


## PART L2: the `SPEAKER BOX!` gate. A qualifying K.O. is a round-winning HEAVY contact (or a
## counter) landed while the attacker's Crowd Hype meter sits at its maximum. The meter is READ
## at resolve time and never spent, granted or clamped here, which is why the Hype rules are
## untouched; the round-winning part is carried by `result["ko"]`, which is what ends a round.
func _speaker_box_qualifies(attacker: BaseFighter, result: Dictionary) -> bool:
	if attacker == null or arena3d == null or strike_fx == null:
		return false
	if not bool(result.get("ko", false)):
		return false
	var heavy := bool(result.get("counter", false)) \
		or StringName(result.get("attack_id", &"")) in BaseFighter.HEAVY_ATTACK_IDS
	return heavy and attacker.hype >= BaseFighter.HYPE_MAX


## PART L2: `SPEAKER BOX!` itself, fired once when the qualifying K.O. lands.
##   (a) the delivered bass ring runs its whole green -> gold -> red sequence at 1.6x the
##       ordinary ring's size, from the cabinet's own world anchor;
##   (b) one bounded cabinet rattle on `jamaican_speaker.glb` (its own 4.5 % clamp, separate
##       from the 1.5 % beat pulse) on top of the existing on-beat bass thump cue;
##   (c) a subtle punch-in that borrows the audited cinematic-accent clamp;
##   (d) `BRAGADAPS!` featured at the blowout, with the ordinary word already suppressed.
func _fire_speaker_box(attacker: BaseFighter) -> void:
	if arena3d == null or strike_fx == null or attacker == null:
		return
	_tag_hitch(&"speaker_box")
	var anchor := arena3d.speaker_cabinet_anchor()
	strike_fx.finisher_ring(anchor)
	arena3d.speaker_rattle(1.0)
	Sfx.play(&"hit_onbeat")
	arena3d.speaker_box_punch(1 if attacker == p1 else -1)
	strike_fx.feature_word("BRAGADAPS!", anchor)
	_speaker_box_fires += 1


## PART L1: hold the pooled music notes until the contact spark has started to clear. Four
## scalars on this node, no Timer, no tween, no allocation.
func _schedule_strike_note(at: Vector2, facing: int, heavy: bool) -> void:
	_note_pos = at
	_note_face = facing if facing != 0 else 1
	_note_heavy = heavy
	_note_delay = StrikePresentation.NOTE_DELAY


func _flush_strike_note() -> void:
	_add_note_trail(_note_pos, _note_face, _note_heavy)


## Headless hook: fire the pending note burst now, so a check does not have to wait 0.22 s.
## Returns true when there was one waiting. Nothing in the game calls it.
func flush_strike_notes() -> bool:
	if _note_delay <= 0.0:
		return false
	_note_delay = 0.0
	_flush_strike_note()
	return true


## PART L4: the F9 master switch. Off stops both FX layers and clears what is playing; on
## restores them, so the finisher can be A/B'd on the same blow-up from the same seat.
func toggle_strike_fx() -> bool:
	var on := strike_fx == null or not strike_fx.is_enabled()
	if strike_fx != null:
		strike_fx.set_enabled(on)
	if arcade_vfx != null:
		arcade_vfx.set_enabled(on)
	if comic_callouts != null:
		comic_callouts.set_enabled(on)
	return on


func strike_fx_enabled() -> bool:
	return strike_fx != null and strike_fx.is_enabled()


## How many times `SPEAKER BOX!` has fired this session (headless checks).
func speaker_box_count() -> int:
	return _speaker_box_fires


## A fighter entering KO: the dramatic arcade drop (fired once per K.O.).
func _on_fighter_died() -> void:
	Sfx.play(&"ko")
	# PART XVII P5: the Dead pool answers the K.O. One of the owner's two favourites leads it.
	_announce_callout(&"ko")
	if SoundClash != null:
		SoundClash.on_ko()
	if arena3d != null:
		arena3d.hit_kick(1.3)
		arena3d.pulse_speakers(1.6)
		# The corner that is still standing erupts; the other bank puts its hands on its head.
		var winner_side := 1 if p1 != null and p1.state == BaseFighter.State.KO else 0
		# Round-winning K.O. blow: a brief clamped push-in and angle toward the winner. It
		# composites with the lean and the punch inside the arena's one camera clamp, and it
		# changes neither the hit-stop length nor the input timing.
		arena3d.accent_camera(1 if winner_side == 0 else -1, 1.0)
		arena3d.notify_combat_event(&"ko", winner_side)
		# Arcade K.O. callout over the fighter that went down.
		var downed: BaseFighter = p1 if winner_side == 1 else p2
		if downed != null:
			_play_arcade_fx(&"ko_callout", downed.global_position + Vector2(0.0, -110.0), 1.0)
	# PART L2: the qualifying blowout fires on the death signal, after the ordinary K.O. cues,
	# so it is the last and largest thing on the frame. The pending attacker is always cleared,
	# so a plain K.O. can never inherit a blowout.
	var finisher_attacker := _speaker_box_pending
	_speaker_box_pending = null
	if finisher_attacker != null:
		_fire_speaker_box(finisher_attacker)


## Round win: the winner throws its celebration pose while the result banner runs
## (AGENTS.md §9 items 33–34). winner -1 is the time-out tie, which has nobody to celebrate.
func _on_round_ended(_round_index: int, winner: int) -> void:
	_clear_projectiles()
	var champion: BaseFighter = null
	if winner == 0:
		champion = p1
	elif winner == 1:
		champion = p2
	if champion != null:
		champion.play_celebration(140)
		# The crowd wants the next tune, not this one again. L!kkle Moore gets WASH-BELLY:
		# the youngest prodigy in the crew is his line, not a generic round-win callout.
		_announce_callout(&"wash_belly" if champion.fighter_key == &"young_selecta" else &"round_win")
	# Final-round K.O.: the winner poses out to the next beat as soon as the celebration starts,
	# instead of waiting through the round-over banner.
	if winner >= 0 and winner < rounds.wins.size() and rounds.wins[winner] >= rounds.rounds_to_win:
		_victory_music_started = true
		_match_over = true
		MusicBed.play_victory()
	if SoundClash != null:
		SoundClash.set_crowd_intensity(1.0)
	if arena3d != null:
		arena3d.pulse_speakers(1.4)
		arena3d.notify_combat_event(&"victory", winner)


## Match over: guarantee the victory bed is running (no-op if the final K.O. already started
## it) and switch M from mute to the beat audition cycle.
func _on_match_ended(_winner: int) -> void:
	_match_over = true
	if not _victory_music_started:
		_victory_music_started = true
		MusicBed.play_victory()


## 100% Crowd Hype Surge: the crowd jumps and the HUD banner flashes for the same
## window the fighter's momentum boost lasts.
func _on_hype_surge(seconds: float) -> void:
	if crowd != null:
		crowd.react(&"hype")
	# The Sound Clash engine owns the horn now, so the old procedural airhorn is not layered
	# under it (anti-mud rule, AGENTS.md §9 item 44).
	if SoundClash != null:
		SoundClash.on_hype_surge()
	if arena3d != null:
		arena3d.hit_kick(0.55)
		arena3d.pulse_speakers(1.5)
		arena3d.notify_combat_event(&"hype", -1)
	# 100 % Crowd Hype punches the camera in and throws the comic frame (AGENTS.md §9 item 41).
	_zoom_punch_burst(0.075)
	_add_impact_frame(&"surge")
	# `TestHud`'s own banner already reads FORWARD! / PULL UP! (§9 item 10); the subtitle keeps
	# rotating the approved Patois pool (item 38) instead of repeating the banner.
	_announce_callout(&"hype")


## PART D: the 132 BPM hype callout. Bound per fighter so the layer's own rate cap knows who
## surged; the existing `_on_hype_surge` handler above is untouched and still owns the yard.
func _on_comic_hype_surge(_seconds: float, fighter: BaseFighter) -> void:
	_tag_hitch(&"callout")
	if comic_callouts == null or arena3d == null or fighter == null:
		return
	comic_callouts.register_hype(fighter,
		arena3d.world_point_of(fighter.global_position + Vector2(0.0, -150.0)))


## Advance one trigger's callout pool and show the next line. Returns false when subtitles
## are off or the HUD pill is still cooling down, so a burst can never stack pills.
##
## PART XVII P5: a draw that lands on one of the older generic proverbs is passed over unless
## `PROVERB_WEIGHT` draws have already gone by, so a real match leads with the
## gameplay-specific lines. The pool order, the glosses and the entries themselves are
## untouched — only how often a proverb is allowed to land.
func _announce_callout(kind: StringName) -> bool:
	var pool: Array = CALLOUTS.get(kind, [])
	if pool.is_empty():
		return false
	var index := int(_callout_cursor.get(kind, 0)) % pool.size()
	var steps := 0
	while PROVERB_LINES.has(String(pool[index])) and _proverb_skip + 1 < PROVERB_WEIGHT \
			and steps < pool.size():
		_proverb_skip += 1
		index = (index + 1) % pool.size()
		steps += 1
	if PROVERB_LINES.has(String(pool[index])):
		_proverb_skip = 0
	_callout_cursor[kind] = index + 1
	var phrase := String(pool[index])
	return hud.announce_subtitle(phrase, String(CALLOUT_GLOSSES.get(phrase, "")))


## 50 % Crowd Hype: the line reshuffles itself even before the surge lands.
func _on_hype_milestone(_percent: int) -> void:
	if crowd != null:
		crowd.react(&"victory")


## Record Static Parry: an electric vinyl-static spark between the two fighters.
func _on_static_parry(defender: BaseFighter, attacker: BaseFighter) -> void:
	if defender == null or attacker == null:
		return
	var mid := (defender.global_position + attacker.global_position) * 0.5 + Vector2(0.0, -110.0)
	_add_spark(mid)
	# The clash callout: the parry is this build's authored clash moment (there is no trade
	# event in `BaseFighter`, and none was invented for an overlay).
	_play_arcade_fx(&"clash_callout", mid, 1.0)
	if arena3d != null:
		arena3d.spawn_vinyl_parry(mid)
		arena3d.pulse_speakers(0.5)
	_on_shake(0.5, 0.12)
	Sfx.play(&"parry")
	if SoundClash != null:
		SoundClash.set_crowd_intensity(0.7)
	# Record Static Parry interrupts the tune: "hold on a second".
	_announce_callout(&"parry")


## On-beat skank taunt: the one taunt line that gets a callout (off-beat stays quiet).
func _on_taunt_finished(on_beat: bool) -> void:
	if not on_beat:
		return
	# A taunt is a show-off: POPPYSHOW! leads, the older taunt line rotates back in.
	_announce_callout(&"taunt")


## Throw break: the mutual shove-apart gets the same spark flash, with no damage.
func _on_throw_broken(attacker: BaseFighter, defender: BaseFighter) -> void:
	if attacker == null or defender == null:
		return
	_add_spark((attacker.global_position + defender.global_position) * 0.5 + Vector2(0.0, -110.0))
	_on_shake(0.55, 0.14)
	Sfx.play(&"clank")
	# Throw break is the same interruption of the run: hold on a second.
	_announce_callout(&"throw_break")


## A landed throw: the spinback pops the crowd (the slam's shake comes from the fighter).
func _on_throw_connected(attacker: BaseFighter, defender: BaseFighter, kind: StringName) -> void:
	Sfx.play(&"whoosh")
	if kind == &"back":
		if crowd != null:
			crowd.react(&"victory")
	if SoundClash != null:
		SoundClash.set_crowd_intensity(0.85)
		SoundClash.on_throw(attacker)
	if arena3d != null and defender != null:
		arena3d.pulse_speakers(1.1)
		# L!ckshot's collar snatch ends in a mic-drop slam: a bigger sand burst and an
		# extra stack kick read the heavier throw without touching its damage values.
		var slam := attacker != null and attacker.fighter_key == &"lickshot"
		arena3d.spawn_sand_burst(defender.global_position, 1.6 if slam else 0.9)
		if slam:
			arena3d.hit_kick(0.7)
			Sfx.play(&"slam")


## Once per active window: per-move 3D flourish. These are presentation only; the hitbox
## and frame data were already fixed in FighterRoster / BaseFighter.
func _on_attack_active(attacker: BaseFighter, attack_id: StringName) -> void:
	# PART D: remember the ACTIVE window so its end can be classified as a whiff.
	if comic_callouts != null and attacker != null:
		comic_callouts.note_attack_active(attacker, attack_id)
	if attacker == null or arena3d == null:
		return
	var front := attacker.global_position + Vector2(float(attacker.facing) * 78.0, -110.0)
	match attacker.fighter_key:
		&"feedback":
			if attack_id == &"strong":
				# Sound-System Bass Jab / Feedback Surge: the stack answers the surge.
				arena3d.pulse_speakers(1.75)
				arena3d.hit_kick(0.3)
				_add_note_trail(front, attacker.facing, true)
			elif attack_id == &"upper_box":
				_add_note_trail(front, attacker.facing, true)
			elif attack_id == &"tump":
				arena3d.hit_kick(0.25)
		&"lickshot":
			if attack_id == &"strong":
				arena3d.pulse_speakers(1.9)     # the dubplate launches off the sub
			elif attack_id == &"tump":
				arena3d.hit_kick(0.45)
				arena3d.spawn_sand_burst(attacker.global_position, 0.8)
				_add_spark(front, &"hit")
			elif attack_id == &"upper_box":
				_add_note_trail(front, attacker.facing, true)
		&"young_selecta":
			if attack_id == &"tump":
				arena3d.spawn_sand_burst(attacker.global_position, 1.1)
				arena3d.hit_kick(0.3)
			elif attack_id == &"upper_box":
				_add_note_trail(front, attacker.facing, true)
			elif attack_id == &"strong":
				arena3d.hit_kick(0.3)


## Projectiles are real combat nodes; the arena mirrors each one with its own 3D prop.
func _on_projectile_spawned(attacker: BaseFighter, _attack_id: StringName, wave: Node2D) -> void:
	if attacker == null or wave == null:
		return
	Sfx.play(&"whoosh")
	if arena3d == null:
		return
	arena3d.spawn_projectile(wave.kind, wave.global_position.x, int(signf(wave.dir)),
		wave.lifetime, wave.travel_distance())
	arena3d.pulse_speakers(1.9)
	# Special activation: the camera takes its brief cinematic accent. Specials exist in this
	# build (L!ckshot's dubplate, L!kkle Moore's dictionary), so the accent is wired rather
	# than skipped. Presentation only.
	arena3d.accent_camera(attacker.facing, 0.65)
	# Special activation is one of the owned eruption cues (PART 2 commit 5): the whole yard
	# answers, at the hype reading, on the existing row delays.
	arena3d.notify_combat_event(&"special", _corner_of(attacker))
	_add_note_trail(Vector2(wave.global_position.x, attacker.global_position.y - 104.0),
		attacker.facing, true)


## L!ckshot and L!kkle Moore always get their taunt callout, on or off the beat.
func _on_taunt_callout(fighter: BaseFighter) -> void:
	if fighter == null:
		return
	_announce_callout(&"taunt")
	if arena3d != null:
		arena3d.spawn_sand_burst(fighter.global_position, 0.6)
		arena3d.pulse_speakers(0.7)


## A projectile or its 3D proxy must never survive into the next round.
func _clear_projectiles() -> void:
	for node in get_tree().get_nodes_in_group("projectiles"):
		node.queue_free()
	for node in get_tree().get_nodes_in_group("arena_projectiles"):
		node.queue_free()


## Speaker-Stack Bounce: electric impact right where the thrown fighter hit the stack.
func _on_speaker_slam(victim: BaseFighter, _side: int) -> void:
	if victim == null:
		return
	_add_spark(victim.global_position + Vector2(0.0, -110.0), &"hit")
	Sfx.play(&"slam")
	if arena3d != null:
		arena3d.hit_kick(0.8)
		arena3d.pulse_speakers(1.5)
	hud.announce_subtitle("HOLD DAT!", "(Translation: Take that to the speakers!)")


## Transient sparks all share the ParrySpark cap, so a long demo can never pile up nodes.
func _add_spark(at: Vector2, style: StringName = &"parry") -> void:
	if arena3d != null:
		arena3d.spawn_spark(at, style)
		return
	var live := _live_parry_sparks()
	if live.size() >= MAX_PARRY_SPARKS:
		# Recycle the oldest spark so the newest effect still reads.
		live[0].queue_free()
	var spark := ParrySpark.new()
	spark.style = style
	spark.global_position = at
	add_child(spark)


# =========================================================================
# Crowd staging: yard barrier, foreground silhouette and the proximity ebb (§9 item 21)
# =========================================================================


# =========================================================================
# Chromebook safeguards (AGENTS.md §9)
# =========================================================================
## Hard particle ceiling: applied once at start-up to every emitter in the arena, so
## adding nodes later cannot raise it by accident.
func _cap_particles() -> void:
	for node in find_children("*", "CPUParticles2D", true, false):
		var particles := node as CPUParticles2D
		particles.amount = mini(particles.amount, MAX_PARTICLE_AMOUNT)


## Spawn a bird only when none is already in the air (the hazard guards itself too;
## this is the arena-level cap so rapid B presses cannot queue work).
func _spawn_bird() -> void:
	if bird == null:
		return
	var active := 0
	for child in get_children():
		var hazard := child as BirdHazard
		if hazard != null and hazard.is_flying():
			active += 1
	if active >= MAX_ACTIVE_BIRDS:
		return
	bird.spawn_now()


func _live_parry_sparks() -> Array[ParrySpark]:
	var found: Array[ParrySpark] = []
	for child in get_children():
		var spark := child as ParrySpark
		if spark != null and not spark.is_queued_for_deletion():
			found.append(spark)
	return found


## Compile the primitive shaders and allocate the particle buffers now, off-screen and
## invisible, behind the round announce banner. Without this the first footstep, hit or
## parry pays the driver cost mid-fight, which is exactly where an Intel Chromebook's
## shared-memory GPU stutters or freezes.
func _prewarm_effects() -> int:
	var spark := ParrySpark.new()
	spark.global_position = PREWARM_OFFSCREEN
	spark.modulate.a = 0.0            # silent even if it were inside the frame
	add_child(spark)

	var puff := CPUParticles2D.new()
	puff.position = PREWARM_OFFSCREEN
	puff.amount = 4
	puff.lifetime = 0.1
	puff.one_shot = true
	puff.emitting = true
	puff.finished.connect(puff.queue_free)   # self-cleaning, no timer to leak
	add_child(puff)
	# The spark frees itself after ParrySpark.DURATION; both are invisible here.
	return 2


## PART L3: the combined strike-FX path, warmed behind the LOADING overlay. Both delivered
## sheets are stepped once (which uploads the texture and compiles the additive CanvasItem
## draw), the featured word is shaped, placed and hidden, and a whole `SPEAKER BOX!` pass runs
## inside the frustum — the green->gold->red ring, the cabinet rattle and the punch-in — then
## every piece is put back at rest and the trigger counters are zeroed. The warm effects are
## stopped before the overlay is lifted, so nothing drawn here can reach the first frame.
func _warm_strike_fx() -> int:
	if arcade_vfx == null or arena3d == null or strike_fx == null:
		return 0
	var front := arena3d.camera
	var at := arena3d.world_point_of(Vector2(640.0, 430.0)) if front != null else Vector3.ZERO
	var steps := 0
	if arcade_vfx.play_at_world(&"hit_spark", at, 1.0):
		steps += 1
	if arcade_vfx.play_accent(&"bass_shockwave", at, StrikePresentation.RING_EDGE,
			StrikePresentation.RING_TINT, 1.0, StrikePresentation.RING_SCALE):
		steps += 1
	if strike_fx.feature_word("BRAGADAPS!", at):
		steps += 1
	if strike_fx.finisher_ring(arena3d.speaker_cabinet_anchor()):
		steps += 1
	arena3d.speaker_rattle(1.0)
	steps += 1
	arena3d.speaker_box_punch(0)
	steps += 1
	# Present nothing: the ring is stopped, the labels hidden, the lens and the cabinet reset
	# (a decaying accent left on the boot frame is exactly what the F6 frustum comparison
	# reads, so it is cleared here rather than left to decay).
	arena3d.speaker_box_reset()
	arcade_vfx.clear_all()
	if comic_callouts != null:
		comic_callouts.stop_all()
	arcade_vfx.reset_counts()
	if comic_callouts != null:
		comic_callouts.reset_counts()
	strike_fx.reset_counts()
	_fx_warm_steps = steps
	return steps


## PART L3: how many combined-FX passes the LOADING warm-up ran (0 before it completes).
func fx_warm_steps() -> int:
	return _fx_warm_steps


## Stage thump: one micro-pulse per 132 BPM downbeat (BeatService.beat).
func _on_beat(_beat_index: int) -> void:
	_thump = 1.0
	if speaker_rings != null:
		speaker_rings.pulse()
	if arena3d != null:
		arena3d.pulse_speakers(1.0)
		arena3d.beat_pulse()


# =========================================================================
# Round-based time of day (AGENTS.md §9)
# =========================================================================
## phase 0 = Afternoon Sun (Round 1), 1 = Golden Hour (Round 2), 2 = Late Night
## (Round 3 / final). `duration` 0 applies instantly; otherwise the tint, floodlight
## and sun glow cross-fade together.
func set_time_of_day(phase: int, duration: float = TIME_TRANSITION_SEC) -> void:
	# The painted Night stage is locked across ALL rounds: the round controller asks for
	# round 1 / round 2 / round 3 lighting and every one of them resolves to the Night the
	# painting was made for, so the stage never cycles out from under the painting.
	if _night_painted:
		phase = NIGHT_PAINTED_PHASE
	_time_phase = clampi(phase, 0, TIME_PHASES.size() - 1)
	if arena3d != null:
		arena3d.apply_phase(_time_phase, duration)
	var target: Dictionary = TIME_PHASES[_time_phase]
	var tint: Color = target["tint"]
	var flood: float = target["flood"]
	var sun: float = target["sun"]
	var sunset: float = target["sunset"]
	var night: float = target["night"]
	var shaft: float = target["shaft"]
	var sun_pos: Vector2 = target["sun_pos"]
	var sun_scale: float = target["sun_scale"]
	var stretch: float = target["shadow_stretch"]

	if _time_tween != null and _time_tween.is_valid():
		_time_tween.kill()
	# The cast direction is a switch, not a blend: shadows flip to the sunset side at once and
	# the stretch carries the eye through the transition.
	_shadow_dir = float(target["shadow_dir"])
	# 2.5D palette: blend the rim colours, bounce, beams, haze and near-crowd with the same
	# duration as the sky, so a round change reads as one lighting change, not five.
	_vis_from = _vis_now.duplicate()
	_vis_to = _phase_visuals(target)
	if _vis_tween != null and _vis_tween.is_valid():
		_vis_tween.kill()
	if duration <= 0.0:
		_apply_vis_blend(1.0)
	if duration <= 0.0:
		time_modulate.color = tint
		floodlight.modulate.a = flood
		sun_glow.modulate.a = sun
		sun_glow.position = sun_pos
		sun_glow.scale = Vector2(sun_scale, sun_scale)
		sunset_wash.modulate.a = sunset
		night_wash.modulate.a = night
		sun_shaft.modulate.a = shaft
		_set_shadow_light(stretch)
		return

	_time_tween = create_tween()
	_time_tween.set_parallel(true)
	_time_tween.set_trans(Tween.TRANS_SINE)
	_time_tween.set_ease(Tween.EASE_IN_OUT)
	_time_tween.tween_property(time_modulate, "color", tint, duration)
	_time_tween.tween_property(floodlight, "modulate:a", flood, duration)
	_time_tween.tween_property(sun_glow, "modulate:a", sun, duration)
	_time_tween.tween_property(sun_glow, "position", sun_pos, duration)
	_time_tween.tween_property(sun_glow, "scale", Vector2(sun_scale, sun_scale), duration)
	_time_tween.tween_property(sunset_wash, "modulate:a", sunset, duration)
	_time_tween.tween_property(night_wash, "modulate:a", night, duration)
	_time_tween.tween_property(sun_shaft, "modulate:a", shaft, duration)
	_time_tween.tween_method(_set_shadow_light, _shadow_stretch, stretch, duration)
	_vis_tween = create_tween()
	_vis_tween.tween_method(_apply_vis_blend, 0.0, 1.0, duration)



## Contact-shadow shape for the current phase: fighters and the crowd move together.
func _set_shadow_light(stretch: float) -> void:
	_shadow_stretch = stretch
	for fighter in [p1, p2]:
		if fighter != null:
			fighter.set_light(_shadow_dir, _shadow_stretch)


# =========================================================================
# Visible strikes (AGENTS.md §9 item 23)
# =========================================================================
## Fired on every FSM transition for both fighters. ATTACK_ACTIVE is the tick the hitbox is
## armed, so the smear appears exactly with the contact window instead of on the input.
func _on_fighter_state_changed(old_state: int, new_state: int, fighter: BaseFighter) -> void:
	_tag_hitch(&"state_change")
	# PART D: an ACTIVE window that ends into RECOVERY without contact was a whiff. An
	# interruption (HITSTUN, KNOCKDOWN, KO) is not a whiff and falls through untouched.
	if MISS_EFFECTS_ENABLED and comic_callouts != null and fighter != null and arena3d != null \
			and old_state == BaseFighter.State.ATTACK_ACTIVE \
			and new_state == BaseFighter.State.ATTACK_RECOVERY:
		var whiff_at := fighter.global_position + Vector2(float(fighter.facing) * 62.0, -150.0)
		comic_callouts.note_attack_ended(fighter, arena3d.world_point_of(whiff_at))
	if fighter != null and new_state == BaseFighter.State.KNOCKDOWN \
			and old_state != BaseFighter.State.KNOCKDOWN:
		# TEK WEH HIM MIC! for a body on the sand (AGENTS.md §8, item 47).
		_announce_callout(&"stun")
		if SoundClash != null:
			SoundClash.on_knockdown(fighter)
		if arena3d != null:
			arena3d.hit_kick(0.75)
			# The other corner scored the knockdown and gets the roar.
			arena3d.notify_combat_event(&"knockdown", 1 - _corner_of(fighter))
	if new_state != BaseFighter.State.ATTACK_ACTIVE or fighter == null:
		return
	if not fighter.shows_strike_tell():
		return              # this attack has its own drawn pose (AGENTS.md §9 item 27)
	_add_strike_tell(fighter)


func _add_strike_tell(fighter: BaseFighter) -> void:
	if not MISS_EFFECTS_ENABLED:
		return
	var volume := fighter.attack_volume()
	if volume.size == Vector2.ZERO:
		return
	if arena3d != null:
		arena3d.spawn_strike_arc(volume.get_center(), fighter.facing, volume.size.x > 90.0)
		return
	var live := _live_strike_tells()
	if live.size() >= MAX_STRIKE_TELLS:
		live[0].queue_free()
	var tell := StrikeTell.new()
	tell.source = fighter
	tell.global_position = Vector2(volume.get_center().x, volume.get_center().y)
	tell.facing = fighter.facing
	tell.reach = volume.size.x * 0.5 + 26.0
	tell.radius = maxf(volume.size.y * 0.5, 14.0)
	tell.heavy = volume.size.x > 90.0
	add_child(tell)


func _live_strike_tells() -> Array[StrikeTell]:
	var found: Array[StrikeTell] = []
	for child in get_children():
		var tell := child as StrikeTell
		if tell != null and not tell.is_queued_for_deletion():
			found.append(tell)
	return found


## **N** in a real match. While `&shot=night_painted` is holding the painted stage this can
## never cycle away from it: the press re-asserts the lock instead.
func cycle_time_of_day(duration: float = TIME_TRANSITION_SEC) -> void:
	if _night_painted:
		set_time_of_day(NIGHT_PAINTED_PHASE, duration)
		if hud != null:
			hud.show_toast("NIGHT PAINTED · LOCKED")
		return
	set_time_of_day((_time_phase + 1) % TIME_PHASES.size(), duration)


func time_of_day_phase() -> int:
	return _time_phase


func time_of_day_name() -> String:
	return String(TIME_PHASES[_time_phase]["name"])


## PART XXV P4 (2026-12-06): start the round's music stream at -80 dB under the LOADING overlay,
## let it mix twice, then restore the player's own volume. Nothing is audible (the bus is 80 dB
## down) and nothing about the beat, its timing or the judgement changes; the browser autoplay
## rule is satisfied because this runs after the click that started the match.
func _prime_music() -> void:
	if not is_instance_valid(music):
		return
	var restore := music.volume_db
	music.volume_db = -80.0
	if not music.playing:
		music.play()
	await get_tree().process_frame
	await get_tree().process_frame
	if is_instance_valid(music):
		music.volume_db = restore


func _restart_click_loop() -> void:
	if is_instance_valid(music) and music.stream_paused == false:
		music.play()


# =========================================================================
# 3D presentation layer (AGENTS.md §9 items 43–45)
# =========================================================================
## Build the Node3D yard + camera + cel-shaded fighter proxies, then hide the 2D drawing
## layer. Combat nodes (Floor/Wall static bodies, P1/P2 CharacterBody2Ds, hitboxes, beat
## service, round controller, HUD) are deliberately left alone.
func _setup_3d_presentation() -> void:
	if not presentation_3d:
		return
	arena3d = Arena3D.new()
	arena3d.name = "Arena3D"
	add_child(arena3d)
	arena3d.setup(p1, p2)
	_setup_arcade_vfx()
	# The 3D proxies replace these drawings; the nodes stay alive so their measured values
	# (shadow stretch, crowd darkness, palette) keep driving the headless checks and any
	# later 2D fallback.
	var hidden := [
		"Stage", "Atmosphere", "SunsetWash", "NightWash", "SunGlow", "SunShaft",
		"SpeakerRings", "TimeOfDay", "Floodlight", "WindMotes",
		"RecordCrates", "HeatHaze", "BirdHazard",
	]
	for node_name in hidden:
		var node := get_node_or_null(node_name)
		if node is CanvasItem:
			(node as CanvasItem).visible = false
		elif node is Node3D:
			(node as Node3D).visible = false
	p1.set_3d_presentation(true)
	p2.set_3d_presentation(true)


## Arcade FX layer: one CanvasLayer (below the HUD) and one `ArcadeVFX2D` on it, created here
## so no node is ever added while the match runs. The layer reads the arena's camera to place
## each effect over a world point; it is created even when all four sheets are missing, which
## is the state the headless check measures.
func _setup_arcade_vfx() -> void:
	if arcade_vfx != null:
		return
	vfx_layer = CanvasLayer.new()
	vfx_layer.name = "VFX"
	vfx_layer.layer = 0            # above the 3D world, below the HUD's layer 1
	add_child(vfx_layer)
	arcade_vfx = ArcadeVFX2D.new()
	arcade_vfx.name = "ArcadeVFX2D"
	arcade_vfx.camera = arena3d.camera if arena3d != null else null
	vfx_layer.add_child(arcade_vfx)
	# PART D: the comic callouts live on the same CanvasLayer, with the same camera. Built
	# here, in `_ready`, so no label is ever added while the match runs.
	comic_callouts = ComicCallout2D.new()
	comic_callouts.name = "ComicCallouts"
	comic_callouts.camera = arcade_vfx.camera
	vfx_layer.add_child(comic_callouts)
	# PART L: one coordinator for the whole match, created with the layer it drives.
	strike_fx = StrikePresentation.new()
	strike_fx.arcade = arcade_vfx
	strike_fx.comic = comic_callouts
	_refresh_debug_chip()


## Play an arcade effect over a 2D arena point (the space `BaseFighter` uses). No-op when the
## sheet is missing or the 3D layer is off — the caller never has to check.
func _play_arcade_fx(kind: StringName, at: Vector2, strength: float = 1.0) -> void:
	if arcade_vfx == null or arena3d == null:
		return
	arcade_vfx.play_at_world(kind, arena3d.world_point_of(at), strength)


## Round start: the ~6 s intro slot begins on the announce, so the single guitar stab lands
## on FIGHT! at 1.8 s while player control still opens on the round controller's own clock.
## The 3D speaker cones punch on the tag itself, not just on the contact that caused it.
func _on_tag_played(_key: StringName, _priority: int) -> void:
	if arena3d != null:
		arena3d.pulse_speakers(1.35)
		# A DJ tag is the booth's own cue: horn up, crowd on its feet.
		arena3d.notify_combat_event(&"tag", -1)


func _on_round_started(round_index: int) -> void:
	_apply_qa_park()
	_tag_hitch(&"round_start")
	_clear_projectiles()
	# Every round start runs through here — Match 1, Match 2, Match 3 and each rematch, which
	# restarts inside this scene after MATCH_OVER. The music bed is cut *before* the 6 s round
	# sting, so no post-K.O. victory beat can bleed under the next match's rounds
	# (owner playtest, 2026-11-23).
	MusicBed.stop()
	_match_over = false
	_victory_music_started = false
	# A blowout waits for its own K.O. and never crosses a round boundary.
	_speaker_box_pending = null
	_note_delay = 0.0
	if arena3d != null:
		# No new round opens on last round's celebration.
		arena3d.reset_atmosphere()
		if _night_painted:
			# The painted Night stage is a whole-match lock: re-assert the plate, the lighting
			# phase and the washes on EVERY round start. Round 2 used to cross-fade to the
			# sunset preset on its own 3 s timer, and the painted stage then sat under warm
			# dusk light with `ROUND 2 — SUNSET HEAT` on screen. `set_time_of_day` coerces a
			# locked stage to the Night phase, so this is idempotent; it exists so no future
			# round hook can drift the stage out from under the painting.
			arena3d.set_night_plate_wide(_night_plate_wide)
			arena3d.set_night_painted(true)
			set_time_of_day(NIGHT_PAINTED_PHASE, 0.0)
			# The banner is part of the override: a locked stage must not announce a sunset.
			if rounds != null:
				rounds.banner = night_painted_banner(round_index)
	if SoundClash != null:
		SoundClash.play_round_start()
	if arena3d != null:
		arena3d.pulse_speakers(1.6)
	# PART XVII P5: every round opens on one of the owner's face-off lines. The older rotating
	# proverb banner keeps its round-1 slot but only opens every third match, so the yard's
	# wisdom is still there without crowding out the lines written for the fight itself.
	_announce_callout(&"faceoff")
	if round_index == 0:
		_proverb_matches += 1
		if _proverb_matches % PROVERB_BANNER_EVERY == 1:
			_show_match_proverb()
	# QA-only K hook: re-armed on every round start, and only when `&qa_k=1` was present.
	_qa_k_delay = QA_K_DELAY if _qa_k else -1.0
	_qa_k_hold = -1
	_qa_k_presses = 0


## Show the next match-intro proverb and advance the rotation. Returns false only when the
## pool is empty; the HUD decides whether the English gloss is visible (V).
func _show_match_proverb(seconds: float = PROVERB_BANNER_SECONDS) -> bool:
	if PROVERB_BANNER.is_empty():
		return false
	var phrase := String(PROVERB_BANNER[_proverb_cursor % PROVERB_BANNER.size()])
	_proverb_cursor += 1
	return hud.show_proverb(phrase, String(CALLOUT_GLOSSES.get(phrase, "")), seconds)


## Which in-match proverb pool a contact belongs to. WASH-BELLY is reserved for L!kkle
## Moore, the crew's youngest prodigy; every fighter uses the shared counter/heavy pools.
func _impact_callout(hit_id: StringName, counter: bool, fighter_key: StringName) -> StringName:
	if fighter_key == &"young_selecta" and (counter or hit_id in BaseFighter.HEAVY_ATTACK_IDS):
		return &"wash_belly"
	if counter:
		return &"counter"
	if hit_id == &"upper_box" or hit_id == &"tump":
		return &"heavy"
	return &""


func _follow_action(delta: float = 0.0) -> void:
	var mid := (p1.global_position + p2.global_position) * 0.5
	var span := clampf(absf(p1.global_position.x - p2.global_position.x) * 1.8,
		CAMERA_MIN_DISTANCE, CAMERA_MAX_DISTANCE)
	var target_zoom := clampf(CAMERA_FIT_DISTANCE / span, CAMERA_MIN_ZOOM, CAMERA_MAX_ZOOM)
	if not _camera_ready:
		_zoom_smooth = target_zoom
		_camera_ready = true
	if delta > 0.0:
		# Closing for a brawl eases in, and bodies thrown apart ease back out, instead of
		# the framing snapping on every position change.
		_zoom_smooth = lerpf(_zoom_smooth, target_zoom,
			1.0 - exp(-CAMERA_ZOOM_SMOOTH * delta))
		_zoom_punch = move_toward(_zoom_punch, 0.0, CAMERA_PUNCH_DECAY * delta)
	else:
		_zoom_smooth = target_zoom
	var half := STAGE_SIZE * 0.5 / _zoom_smooth
	var target := mid + Vector2(0.0, -CAMERA_FOCUS_LIFT)
	target.x = clampf(target.x, half.x, STAGE_SIZE.x - half.x)
	target.y = clampf(target.y, half.y, STAGE_SIZE.y - half.y)
	camera.global_position = target
	# Zooming in only ever shrinks the visible area, so the thump and the punch never expose
	# an edge of the single-layer stage art.
	camera.zoom = Vector2(_zoom_smooth, _zoom_smooth) * (1.0 + THUMP_ZOOM * _thump + _zoom_punch)


## Which loyalty bank a fighter belongs to: 0 = P1's left corner, 1 = P2's right corner.
## Presentation only — the crowd's side never feeds back into the fight.
func _corner_of(fighter: BaseFighter) -> int:
	return 0 if fighter == p1 else 1


func _on_shake(intensity: float, duration: float) -> void:
	_tag_hitch(&"camera_punch")
	_shake_intensity = maxf(_shake_intensity, intensity)
	_shake_time = maxf(_shake_time, duration)


func _update_shake(delta: float) -> void:
	if _shake_time > 0.0:
		_shake_time -= delta
		camera.offset = Vector2(randf_range(-1.0, 1.0), randf_range(-1.0, 1.0)) \
			* _shake_intensity * 14.0
		if _shake_time <= 0.0:
			_shake_time = 0.0
			_shake_intensity = 0.0
			camera.offset = Vector2.ZERO


# =========================================================================
# 2.5D impact juice (AGENTS.md §9 item 41)
# =========================================================================
## Punch the framing zoom in by `amount`, then let `_follow_action()` ease it back. Only ever
## positive, so the stage art keeps covering the whole view.
func _zoom_punch_burst(amount: float = 0.055) -> void:
	_zoom_punch = maxf(_zoom_punch, maxf(amount, 0.0))


## Vibrant musical notes arcing along a heavy strike (or an on-beat contact). Capped like
## every other transient in the arena.
func _add_note_trail(at: Vector2, facing: int, heavy: bool) -> void:
	if arena3d != null:
		arena3d.spawn_notes(at, facing, heavy)
		return
	var live := _live_note_trails()
	if live.size() >= MAX_NOTE_TRAILS:
		live[0].queue_free()
	var trail := NoteTrail.new()
	trail.global_position = at
	trail.facing = facing if facing != 0 else 1
	trail.heavy = heavy
	add_child(trail)


func _live_note_trails() -> Array[NoteTrail]:
	var found: Array[NoteTrail] = []
	for child in get_children():
		var trail := child as NoteTrail
		if trail != null and not trail.is_queued_for_deletion():
			found.append(trail)
	return found


## Black-and-gold comic impact frame: at most one alive at a time, so two contacts in the same
## second never stack a black screen.
func _add_impact_frame(kind: StringName) -> void:
	var live := _live_impact_frames()
	if live.size() >= MAX_IMPACT_FRAMES:
		live[0].queue_free()
	var frame := ImpactFrame.new()
	frame.kind = kind
	add_child(frame)


func _live_impact_frames() -> Array[ImpactFrame]:
	var found: Array[ImpactFrame] = []
	for child in get_children():
		var frame := child as ImpactFrame
		if frame != null and not frame.is_queued_for_deletion():
			found.append(frame)
	return found


# =========================================================================
# Phase-driven 2.5D palette (AGENTS.md §9 item 41)
# =========================================================================
## The colours and weights one time-of-day phase hands to every presentation layer.
func _phase_visuals(phase: Dictionary) -> Dictionary:
	return {
		"rim_a": phase["rim_a"],
		"rim_b": phase["rim_b"],
		"rim_strength": float(phase["rim_strength"]),
		"light_uv": phase["light_uv"],
		"bounce": float(phase["bounce"]),
		"density": float(phase["shadow_density"]),
		"beam": float(phase["beam"]),
		"haze": float(phase["haze"]),
		"sunset": float(phase["sunset"]),
		"night": float(phase["night"]),
	}


## Round 1's palette, applied before the round controller can change it.
func _init_visuals() -> void:
	_vis_now = _phase_visuals(TIME_PHASES[0])
	_vis_from = _vis_now.duplicate()
	_vis_to = _vis_now.duplicate()
	_push_visuals()


## `t` 0 → the palette on screen before the change, 1 → the new phase.
func _apply_vis_blend(t: float) -> void:
	for key in _vis_to:
		var to = _vis_to[key]
		var from = _vis_from.get(key, to)
		match typeof(to):
			TYPE_COLOR:
				_vis_now[key] = (from as Color).lerp(to as Color, t)
			TYPE_VECTOR2:
				_vis_now[key] = (from as Vector2).lerp(to as Vector2, t)
			_:
				_vis_now[key] = lerpf(float(from), float(to), t)
	_push_visuals()


## Fan the blended palette out to the fighters, crowd, beams, haze and near-crowd. Every
## target is null-checked, so a scene without one of the new nodes still runs.
func _push_visuals() -> void:
	if _vis_now.is_empty():
		return
	var rim_a: Color = _vis_now.get("rim_a", Color.WHITE)
	var rim_b: Color = _vis_now.get("rim_b", Color.WHITE)
	var rim_strength := float(_vis_now.get("rim_strength", 0.0))
	var light_uv: Vector2 = _vis_now.get("light_uv", Vector2(0.0, -1.0))
	var bounce := float(_vis_now.get("bounce", 0.0))
	var density := float(_vis_now.get("density", 1.0))
	var sunset := float(_vis_now.get("sunset", 0.0))
	var night := float(_vis_now.get("night", 0.0))
	for fighter in [p1, p2]:
		if fighter == null:
			continue
		fighter.set_rim_light(rim_a, rim_b, rim_strength, light_uv, bounce)
		if fighter.shadow != null:
			fighter.shadow.density = density
	# STEP 2 (2026-11-27): the 2D volumetric beam stack is deleted, so there is no beam layer
	# left to recolour. The 3D yard is lit by the sun, the fill and the rim only.
	if heat_haze != null:
		heat_haze.set_phase(sunset, night)
		heat_haze.set_intensity(float(_vis_now.get("haze", 0.0)))


# =========================================================================
# Fix pass commit 3: pre-warm, hitch naming, quality calibration
# =========================================================================
const CALIBRATION_FRAMES := 60
const CALIBRATION_BUDGET_MS := 20.0


func _tag_hitch(tag: StringName) -> void:
	_hitch_tag = tag


func hitch_lines() -> Array:
	return hitch_log.recent()


## A new 3D scale reallocates every render target, so it is only ever written at a safe moment:
## after the warm-up and never while the round controller says a fight is running.
func quality_writes_allowed() -> bool:
	if not warmup_done:
		return false
	if rounds == null:
		return true
	return rounds.phase != RoundController.Phase.FIGHTING


func _show_loading_overlay() -> void:
	if _loading_layer != null:
		return
	_loading_started_ms = Time.get_ticks_msec()
	_loading_layer = CanvasLayer.new()
	_loading_layer.name = "LoadingOverlay"
	_loading_layer.layer = 3
	var backdrop_node := ColorRect.new()
	backdrop_node.color = Color(0.04, 0.03, 0.05, 1.0)
	backdrop_node.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_layer.add_child(backdrop_node)
	var label := Label.new()
	label.text = "LOADING"
	label.add_theme_font_size_override("font_size", 28)
	label.modulate = Color(1.0, 0.86, 0.51)
	label.set_anchors_preset(Control.PRESET_CENTER)
	_loading_layer.add_child(label)
	add_child(_loading_layer)


func _hide_loading_overlay() -> void:
	if _loading_layer == null:
		return
	_loading_layer.queue_free()
	_loading_layer = null


## Every first-use cost the match can pay, paid once behind the overlay: both looks across every
## time of day (sky shader, environment, shadow setup, every light combination), one of each VFX,
## every animation clip of both bodies, every audio cue, the 22 callout phrases (warmed by
## ComicCallout2D at _ready) and one camera punch. The warm-up props sit inside the frustum,
## because a culled object never uploads its textures or compiles its shaders.
func run_warmup() -> void:
	if warmup_done:
		return
	# Headless has no renderer to warm and no frame to draw the throwaway meshes on, and the
	# overlay itself is three nodes that would appear and vanish inside the window the node-count
	# audits measure. The yard still cycles its looks and presets below, so the state machine is
	# exercised exactly the same way.
	var headless := DisplayServer.get_name() == "headless"
	if not headless:
		_show_loading_overlay()
	# PART XXV P4: every audio stream a match can play, primed silently behind the overlay. The
	# FX cues were already resolved by `SoundClash.prewarm_streams()` further down; this is the
	# round's own music stream, which was the one left paying its decode on the first frame.
	_prime_music()
	var warm_started := Time.get_ticks_msec()
	warmup_steps = 0
	if arena3d != null:
		# Both looks across every time of day: six combinations of sky shader, environment,
		# shadow set-up and light rig. Drawn synchronously and toggled back, so the boot ends in
		# the clean look at round-1 lighting whatever the frame pacing turns out to be - a warm-up
		# that stalled on a frame would otherwise leave the yard in the legacy look.
		for look_pass in 2:
			for phase in TIME_PHASES.size():
				set_time_of_day(phase, 0.0)
				warmup_steps += 1
			toggle_lighting_look()
		set_time_of_day(0, 0.0)
		# PART M: the three illustrated backdrops are bound once each here, in phase order,
		# so the mip chain and anisotropic filter build behind LOADING instead of on the
		# first round change. The look loop above already re-textures the quad per phase;
		# this is the explicit, counted pass that owns the contract.
		warmup_steps += arena3d.warm_backdrops()
	if not headless:
		warmup_steps += _prewarm_effects()
	warmup_steps += _warm_clips()
	# 2026-12-04: every 2D first-use cost (`&fighter=2d`) is paid here, behind the overlay: the
	# eight K chain drawings, the per-fighter K sheet copy, and one draw of every fighter
	# drawing through the billboard's own material. `&warm=0` skips it for the cold comparison.
	if _warm_2d and FighterRoster.USE_2D_FEEDBACK:
		warmup_steps += await _warm_match_2d()
	# PART L3: the whole combined strike-FX path, warmed here so the first heavy counter, the
	# first rapid combo and the first `SPEAKER BOX!` pay nothing mid-match.
	warmup_steps += _warm_strike_fx()
	if arena3d != null and not headless:
		# One of each 3D effect, at the fight plane, behind the overlay.
		arena3d.spawn_spark(Vector2(640.0, 360.0), &"hit")
		arena3d.spawn_notes(Vector2(640.0, 360.0), 1, true)
		arena3d.spawn_strike_arc(Vector2(640.0, 360.0), 1, false)
		arena3d.spawn_sand_burst(Vector2(0.0, 0.0))
		arena3d.spawn_vinyl_parry(Vector2(640.0, 360.0))
		# No camera punch here: the punch is a scalar fov/shake curve with no shader to compile, and
		# firing one at boot would leave the F6 frustum comparison reading a decaying 29.83 deg.
		warmup_steps += 5
	if SoundClash != null:
		warmup_steps += SoundClash.prewarm_streams()
	_warm_ms = float(Time.get_ticks_msec() - warm_started)
	warmup_done = true
	print("[boot] warm-up done: %d passes, %d audio cues" % [
		warmup_steps, SoundClash.stream_cache_size() if SoundClash != null else 0])
	if headless:
		quality_calibration_ms = 0.0
		quality_calibrated = true
		return
	await _calibrate_quality()
	_hide_loading_overlay()
	_loading_ms = float(Time.get_ticks_msec() - _loading_started_ms)
	# The boot frames are not what the overlay is asked to report: it measures the match. The
	# first-use list stays, and is echoed once here so the boot costs are in the log even when
	# the overlay is read later.
	if _perf:
		print("[perf] boot: LOADING %.0f ms, warm pass %.0f ms, 2D drawings %d, %.1f MB decoded" % [
			_loading_ms, _warm_ms, _match_2d_draws, float(_match_2d_bytes) / 1048576.0])
		for line in PerfProbe.events():
			print("[perf]   " + line)
		PerfProbe.reset_frames()
		_publish_boot()
	# `&qa_seq=1` runs only once LOADING is gone, so every scripted action is on a visible frame.
	if _qa_seq:
		start_qa_sequence()
	# `&qa_anim=...` holds one named animation at a time for a capture run (PART XVI B5).
	if not _qa_anim_names.is_empty():
		start_anim_hold(_qa_anim_names)
	if not _qa_anim2_names.is_empty():
		start_anim_hold2(_qa_anim2_names)
	if _qa_scale:
		start_scale_readout()
	# PART XXVI: `&airswing=1` arms the preview swing and its trace (before the overlay, which
	# reads the same rectangles).
	if _air_swing:
		start_air_swing()
	if _qa_rects:
		start_rect_overlay()
	if _qa_lim:
		start_bounds_overlay()
	if _edge_cue:
		start_edge_cue()
	# PART XXVIII: the playtest recorder starts on a visible frame, then rewinds the round so the
	# run always begins on the shipped face-off instead of wherever the boot left the fighters.
	if _qa_trace or _qa_auto != "":
		start_staging_trace()
	# `&qa_tune=1` / `&tune=…` — after the renderer is up, so the panel is drawn on a live frame.
	if _qa_tune or _tune_spec != "":
		start_tune()


## Every animation clip both bodies own, played once at time zero so its tracks are bound.
func _warm_clips() -> int:
	if arena3d == null:
		return 0
	var bound := 0
	for side in arena3d.models:
		var model: Node = arena3d.models[side]
		if model != null and model.has_method("warm_clips"):
			bound += int(model.warm_clips())
	return bound


## One-time startup calibration (fix pass commit 3): ~60 frames at Crisp, then pick Crisp or Fast
## for the rest of the session. Above 20 ms average, or an unknown renderer (headless), Fast wins.
func _calibrate_quality() -> void:
	apply_render_quality(1)
	var total := 0.0
	var counted := 0
	for i in CALIBRATION_FRAMES:
		await get_tree().process_frame
		total += float(get_process_delta_time())
		counted += 1
	quality_calibration_ms = (total / maxf(1.0, float(counted))) * 1000.0
	var unknown := DisplayServer.get_name() == "headless"
	var fast := quality_calibration_ms > CALIBRATION_BUDGET_MS or unknown
	apply_render_quality(0 if fast else 1)
	quality_calibrated = true
	print("[quality] calibration %.2f ms over %d frames -> %s" % [
		quality_calibration_ms, counted, render_quality_label()])


# =========================================================================
# 2D Feedback switch (2026-12-03)
# =========================================================================
## Preview/QA URL gate: the value of one query parameter, or "" when absent. A pure
## parse of the query string, so a headless check can prove the routing.
static func query_value(search_query: String, name: String) -> String:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return ""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() == 2 and parts[0].uri_decode() == name:
			return parts[1].uri_decode()
	return ""


## `&fighter=2d` — only that exact value counts; `fighter=3d`, a bare `fighter` or a
## near miss leave the shipped 3D body in place.
static func should_draw_2d_feedback(search_query: String) -> bool:
	return query_value(search_query, "fighter") == "2d"


## PART XVI A6: `&fighter=3d` restores the shipped 3D bodies in the Web build, where the 2D
## illustrated fighters are otherwise the default for a real match.
static func should_draw_3d_feedback(search_query: String) -> bool:
	return query_value(search_query, "fighter") == "3d"


## `&qa_k=1` — the QA-only K hook. Only the exact value `1` counts, so a near miss
## cannot make the match press a key the player never touched.
static func should_fire_qa_k(search_query: String) -> bool:
	return query_value(search_query, "qa_k") == "1"


## The round banner a locked painted stage shows. Round numbers match the round controller's
## (`round_index` is 0-based; the final round is index 2).
func night_painted_banner(round_index: int) -> String:
	if round_index >= 2:
		return "FINAL ROUND — LATE-NIGHT CLASH"
	return "ROUND %d — NIGHT CLASH" % (round_index + 1)


## PART XXVII (2026-12-06): the owner approved ONE stage — the uploaded Night Stage Wide — and it
## is now the only stage the preview ever draws. `&shot=night_painted` and `&stage=wide` remain
## valid URLs (the audits and old links use them), but nothing can turn the lock off, and there
## is no midday or sunset round left to rotate into.
static func should_lock_night_painted(_search_query: String) -> bool:
	return true


## PART XXVII: `stage_night_wide.png` is the only plate bound in the preview. `&stage=old` no
## longer swaps the 2026-12-04 booth95 painting in; the file stays on disk, unused.
static func should_use_wide_plate(_search_query: String) -> bool:
	return true


## PART XXVII: `&qa_lim=1` — the movement-limit walls and `window.SC_LIM`. Exact value only.
static func should_show_limits(search_query: String) -> bool:
	return query_value(search_query, "qa_lim") == "1"


## PART XXXV B: `&edge_cue=1` — the stage-edge light columns and `window.SC_EDGE`. Exact value
## only, so a stray parameter can never build the node.
static func should_show_edge_cue(search_query: String) -> bool:
	return query_value(search_query, "edge_cue") == "1"


## PART XXVIII: `&qa_trace=1` — the per-tick playtest recorder.
static func should_trace_staging(search_query: String) -> bool:
	return query_value(search_query, "qa_trace") == "1"


## PART XXVIII: `&qa_auto=right|left` — replay the held-forward + jump playtest toward the wall
## behind L!ckshot. Anything else is refused, so a stray value cannot drive a shipped link.
static func parse_auto_drive(search_query: String) -> String:
	var raw := query_value(search_query, "qa_auto")
	return raw if raw == "right" or raw == "left" else ""


## PART XXVIII: `&qa_wait=1` — `&qa_auto` waits for `window.SC_GO` before it resets the round
## and starts driving, so a browser capture is not racing a 30 s replay.
static func should_wait_for_go(search_query: String) -> bool:
	return query_value(search_query, "qa_wait") == "1"


## PART XXIX: `&landing_cap=1` — cap a single tick's push separation at `LANDING_RESOLVE_SPEED`.
## Exact value only, so a stray parameter cannot slow the shipped shove down.
static func should_cap_landing(search_query: String) -> bool:
	return query_value(search_query, "landing_cap") == "1"


## PART XXIX: QA tools set this directly; the URL flag above is the browser's way in.
func qa_set_landing_cap(on: bool) -> void:
	_landing_cap = on


## PART XXIX: on/off and the debug rows, for a probe that wants to know what it asked for.
func qa_landing_cap_state() -> bool:
	return _landing_cap


## PART XXXIV: the jump-over knobs, for probes that sweep without a URL. `pass_m < 0` keeps the
## shipped pass height, `fwd <= 0` keeps the shipped forward speed; both are set on BOTH bodies
## exactly as the URL flags do, and nothing else is touched.
## PART XXXV: `apex_m` is a third, optional knob (0.0 keeps the shipped arc). Every call sets
## all three back to a known value, so a trial can never inherit the previous trial's apex.
func qa_set_jump_overrides(pass_m: float, fwd: float, apex_m: float = 0.0) -> void:
	for f in [p1, p2]:
		if f == null:
			continue
		f.jump_pass_height = pass_m if pass_m >= 0.0 else BaseFighter.JUMP_PASS_HEIGHT_DEFAULT
		f.jump_forward_speed = fwd if fwd > 0.0 else BaseFighter.JUMP_FORWARD_SPEED_DEFAULT
		f.jump_apex_height = apex_m if apex_m > 0.0 else BaseFighter.JUMP_APEX_HEIGHT_DEFAULT
		f._apply_jump_arc()


## PART XXXIV: what one body is running right now, so a trial's row names its own inputs.
func qa_jump_state() -> Dictionary:
	if p1 == null:
		return {}
	return {
		"pass_height_m": p1.jump_pass_height,
		"forward_speed": p1.jump_forward_speed,
		"apex_m": p1.jump_apex_height,
		"air_ticks": p1.jump_air_ticks,
		"gravity": p1.gravity,
	}


## PART XXIX: one row per push the arena actually applied, so a probe can name the branch that
## moved a body instead of inferring it from positions. `x1p`/`x2p` are where the bodies stood
## after their own `move_and_slide()`, `x1n`/`x2n` where the separation left them.
func _record_landing_debug(branch: String, x1p: float, x2p: float, x1n: float, x2n: float,
		extra: Dictionary = {}) -> void:
	if not landing_debug_on:
		return
	var row := {
		"frame": Engine.get_physics_frames(),
		"branch": branch,
		"x1p": snappedf(x1p, 0.001),
		"x2p": snappedf(x2p, 0.001),
		"x1n": snappedf(x1n, 0.001),
		"x2n": snappedf(x2n, 0.001),
		"gap_p": snappedf(absf(x2p - x1p), 0.001),
		"gap_n": snappedf(absf(x2n - x1n), 0.001),
		"move1": snappedf(x1n - x1p, 0.001),
		"move2": snappedf(x2n - x2p, 0.001),
	}
	for key in extra:
		row[key] = extra[key]
	if landing_debug.size() < 20000:
		landing_debug.append(row)


## PART XXVII: `&qa_park=left|mid|right|<px>` — where L!ckshot stands for a capture. `0` is
## off, so a shipped link keeps the round positions and the setup screen's AI mode.
## PART XXVII: `&qa_slow=0.15` — wall-clock slow motion for a frame strip. 1.0 is real time and
## anything outside 0.05-1.0 is refused, so a stray value cannot freeze or speed up a match.
static func parse_qa_slow(search_query: String) -> float:
	var raw := parse_positive_float(search_query, "qa_slow")
	if raw <= 0.0:
		return 1.0
	return clampf(raw, 0.05, 1.0)


static func parse_park_x(search_query: String) -> float:
	var raw := query_value(search_query, "qa_park")
	if raw == "left":
		return BaseFighter.STAGE_LEFT
	if raw == "right":
		return BaseFighter.STAGE_RIGHT
	if raw == "mid":
		return 860.0
	return parse_positive_float(search_query, "qa_park")


## Stands L!ckshot on the requested X with the AI in DUMMY, so a capture keeps its starting gap.
## Called at boot and after every round reset; a no-op without `&qa_park`.
func _apply_qa_park() -> void:
	if _qa_park <= 0.0 or p2 == null or p1 == null:
		return
	MatchSetup.ai_mode = 0            # SparringController.Mode.DUMMY: stand, never attack
	if sparring != null:
		sparring.set_mode(0)
	p2.global_position.x = clampf(_qa_park, BaseFighter.STAGE_LEFT, BaseFighter.STAGE_RIGHT)
	p2.face_toward(p1.global_position.x)
	p1.face_toward(p2.global_position.x)


## PART XXVIII: `window.SC_BOOT` — the fighter ids, the live jump numbers (roster 220 px/s unless
## `&jumpfwd=` replaced it), the AI mode and preset the sparring controller was handed, the bound
## plate and which QA hook is on. Written once at boot, read-only, and it changes no value: it is
## how a capture proves what a URL loaded instead of trusting the URL.
func _publish_boot_facts() -> void:
	if not OS.has_feature("web"):
		return
	var facts := {
		"p1": String(MatchSetup.p1_fighter_id),
		"p2": String(MatchSetup.p2_fighter_id),
		"jump_forward_speed": p1.jump_forward_speed,
		"jump_apex_height": p1.jump_apex_height,
		"jump_air_ticks": p1.jump_air_ticks,
		"jump_velocity": snappedf(p1.jump_velocity, 0.1),
		"gravity": snappedf(p1.gravity, 0.1),
		"walk_speed": p1.walk_speed,
		"ai_mode": MatchSetup.ai_mode,
		"ai_mode_name": MatchSetup.ai_mode_name(),
		"ai_preset": String(MatchSetup.ai_preset),
		"plate": arena3d.night_plate_path() if arena3d != null else "",
		"air_swing": _air_swing,
		"qa_lim": _qa_lim,
		"edge_cue": _edge_cue,
		"qa_park": _qa_park,
		"qa_slow": _qa_slow,
		"qa_trace": _qa_trace,
		"qa_auto": _qa_auto,
		"jumpfwd_override": _jump_fwd,
		"jump_pass_override": _jump_pass,
	}
	JavaScriptBridge.eval("window.SC_BOOT=%s;" % JSON.stringify(facts), true)


## The browser's `window.location.search`, or "" outside a Web build.
func _web_search_query() -> String:
	if not OS.has_feature("web"):
		return ""
	var raw = JavaScriptBridge.eval("window.location.search", true)
	if raw == null:
		return ""
	return String(raw)


## QA-only K hook (`&qa_k=1`). Presses P1's (Feedback's) K `QA_K_DELAY` seconds after
## a round start and releases it after `QA_K_HOLD_TICKS` physics ticks, so a signed-out
## capture needs no keyboard. Inert when `_qa_k` is false, so a normal match never
## presses an input it did not receive.
func _qa_k_hook(delta: float) -> void:
	if not _qa_k:
		return
	if _qa_k_hold >= 0:
		_qa_k_hold -= 1
		if _qa_k_hold <= 0:
			_qa_k_hold = -1
			Input.action_release(QA_K_ACTION)
		return
	if _qa_k_delay < 0.0:
		return
	_qa_k_delay -= delta
	if _qa_k_delay > 0.0:
		return
	if p1 != null and p1.attack_tick() > 0:
		_qa_k_delay = -1.0          # the K is running: the hook is done
		return
	# Retry with the same press until a K actually starts: a round can still be locked or
	# announcing when the delay expires, and a press swallowed by that lock must not lose
	# the capture. Each retry is one more ordinary K press.
	if _qa_k_presses >= QA_K_MAX_PRESSES:
		_qa_k_delay = -1.0
		return
	Input.action_press(QA_K_ACTION)
	_qa_k_hold = QA_K_HOLD_TICKS
	_qa_k_presses += 1
	_qa_k_delay = QA_K_RETRY_SECONDS


# =========================================================================
# 2026-12-04: perf overlay, 2D preload/warm, scripted capture (`&perf=1`, `&warm=0`, `&qa_seq=1`)
# =========================================================================
## `&perf=1` — the on-screen frame-time overlay and first-use log. Only that flag creates it.
static func should_show_perf(search_query: String) -> bool:
	return query_value(search_query, "perf") == "1"


## PART XXXIV — `&crouch_cand=1`: Feedback's C pose drawn from the tighter candidate in
## `assets/sprites/feedback/crouch-candidate-2026-12-08/`. Exactly `1` only, so a near miss cannot
## put an unreviewed drawing in a normal match, and the candidate is never the default.
static func should_use_crouch_candidate(search_query: String) -> bool:
	return query_value(search_query, "crouch_cand") == "1"


## `&qa_seq=1` — the deterministic capture sequence. Only the exact value counts.
static func should_run_qa_sequence(search_query: String) -> bool:
	return query_value(search_query, "qa_seq") == "1"


## `&qa_anim=idle,crouch,jump` — the names to hold, in order. Empty when absent, so the hook
## is inert without its parameter.
static func parse_qa_anim(search_query: String) -> Array[StringName]:
	return _split_names(query_value(search_query, "qa_anim"))


## `&qa_anim2=idle,walk` — the same list, driving P2 (L!ckshot) instead of P1.
static func parse_qa_anim2(search_query: String) -> Array[StringName]:
	return _split_names(query_value(search_query, "qa_anim2"))


## `&qa_side=left|right` — the side the parked opponent stands on for a hold capture. `left`
## is −X; anything else (and no parameter) is the shipped +X arrangement.
static func parse_qa_side(search_query: String) -> int:
	return -1 if query_value(search_query, "qa_side").to_lower() == "left" else 1


## `&qa_scale=1` — the on-screen size readout. Only the exact value counts.
static func should_show_scale(search_query: String) -> bool:
	return query_value(search_query, "qa_scale") == "1"


## PART XXXII: `&qa_freeze=hit1` — the hitstop capture freeze. Only the exact value `hit1`
## counts, so a stray parameter can never stop a shipped build's clock.
static func should_freeze_on_hit(search_query: String) -> bool:
	return query_value(search_query, "qa_freeze") == "hit1"

## `&qa_rects=1` — the live hurt/attack rectangles over both fighters. Only the exact value.
static func should_draw_rects(search_query: String) -> bool:
	return query_value(search_query, "qa_rects") == "1"


## `&airswing=1` — the preview air mic swing (PART XXVI). Only the exact value counts, so a
## near miss cannot arm a strike in a normal match.
static func should_air_swing(search_query: String) -> bool:
	return query_value(search_query, "airswing") == "1"


## `&aw_start=<tick>` — the air tick the swing opens on (1 = the takeoff tick). Default 8.
static func parse_aw_start(search_query: String) -> int:
	var raw := query_value(search_query, "aw_start")
	return 8 if raw == "" else clampi(raw.to_int(), 1, 120)


## `&aw_active=<ticks>` — how many ticks the swing box stays live. Default 4.
static func parse_aw_active(search_query: String) -> int:
	var raw := query_value(search_query, "aw_active")
	return 4 if raw == "" else clampi(raw.to_int(), 1, 30)


## `&aw_rect=w,h,x,y` — the swing box in game pixels: size, then its offset from the feet
## origin (forward, up). Default 96,46,34,-118. Malformed input keeps the default.
static func parse_aw_rect(search_query: String) -> Rect2:
	var raw := query_value(search_query, "aw_rect")
	if raw == "":
		return Rect2(34.0, -118.0, 96.0, 46.0)
	var parts := raw.split(",", false)
	if parts.size() != 4:
		return Rect2(34.0, -118.0, 96.0, 46.0)
	var w := clampf(parts[0].to_float(), 8.0, 400.0)
	var h := clampf(parts[1].to_float(), 8.0, 400.0)
	return Rect2(parts[2].to_float(), parts[3].to_float(), w, h)


## PART XXXIV: `&jump_pass=<metres>` accepts 0, so this one cannot use `parse_positive_float`
## (which reads a missing key and a genuine 0 the same way). Returns -1 when the URL did not ask,
## which is the only value that leaves `jump_pass_height` at the shipped 0.30 m.
static func parse_jump_pass(search_query: String) -> float:
	var raw := query_value(search_query, "jump_pass")
	if raw == "" or not raw.is_valid_float():
		return -1.0
	return clampf(raw.to_float(), 0.0, 2.0)


## `&jumpfwd=<px/s>` / `&jump_fwd=<px/s>` / `&jumpapex=<m>` — a test-only replacement for one
## jump number. Absent, zero or unparsable is 0.0, which leaves the roster value in place.
static func parse_positive_float(search_query: String, name: String) -> float:
	var raw := query_value(search_query, name)
	var value := raw.to_float()
	return value if value > 0.0 else 0.0


## `&qa_tune=1` — the owner's live scale tuner panel. Exactly `1` only, so a near miss cannot
## put a control panel over a normal match. `&tune=…` on its own also opens it, because the saved
## multipliers are useless without the readout that shows what they did.
static func should_show_tune(search_query: String) -> bool:
	return query_value(search_query, "qa_tune") == "1" or query_value(search_query, "tune") != ""


## `&tune=feedback.K:0.95,lickshot.idle:0.90` — the saved multipliers, verbatim. Unknown fighters,
## unknown slots and non-numeric values are dropped by `MatchTuneTuner.apply_spec()`.
static func parse_tune_spec(search_query: String) -> String:
	return query_value(search_query, "tune")


static func _split_names(raw: String) -> Array[StringName]:
	var out: Array[StringName] = []
	if raw == "":
		return out
	for piece in raw.split(",", false):
		var name := piece.strip_edges()
		if name != "":
			out.append(StringName(name))
	return out


## `&warm=0` — the same match with the new 2D preload/warm pass skipped, so the cold numbers
## come from the same build. Absent (or any other value) is the warm run.
static func should_warm_match_2d(search_query: String) -> bool:
	return query_value(search_query, "warm") != "0"


func _setup_perf_overlay() -> void:
	if perf_overlay != null:
		return
	perf_overlay = PerfOverlay.new()
	perf_overlay.name = "PerfOverlay"
	add_child(perf_overlay)


## Start the scripted capture sequence (`&qa_seq=1`, and the headless check that proves it).
## Idempotent: a second call keeps the running sequence.
## `&qa_anim=...`: hold Feedback in each named animation for a capture run.
func start_anim_hold(list: Array[StringName]) -> void:
	if anim_hold != null or list.is_empty():
		return
	anim_hold = MatchAnimHold.new()
	add_child(anim_hold)
	anim_hold.setup(self, list, "p1", _qa_side)


## `&qa_anim2=...`: the same hold, driving L!ckshot.
func start_anim_hold2(list: Array[StringName]) -> void:
	if anim_hold2 != null or list.is_empty():
		return
	anim_hold2 = MatchAnimHold.new()
	add_child(anim_hold2)
	anim_hold2.setup(self, list, "p2", _qa_side)


## `&qa_scale=1`: the size readout and `window.SC_SCALE`.
func start_scale_readout() -> void:
	if scale_readout != null:
		return
	scale_readout = MatchScaleReadout.new()
	add_child(scale_readout)
	scale_readout.setup(self)


## `&qa_tune=1` / `&tune=…`: the display-only scale tuner.
func start_tune() -> void:
	if tune_tuner != null:
		return
	tune_tuner = MatchTuneTuner.new()
	add_child(tune_tuner)
	tune_tuner.setup(self, _tune_spec)


## PART XXVI: `&airswing=1` — arm Feedback's temporary air swing and start its trace node.
func start_air_swing() -> void:
	if air_swing != null or p1 == null:
		return
	var rect := parse_aw_rect(_aw_rect_spec)
	p1.qa_aw_start = _aw_start
	p1.qa_aw_active = _aw_active
	p1.qa_aw_offset = rect.position
	p1.qa_aw_size = rect.size
	air_swing = MatchAirSwing.new()
	add_child(air_swing)
	air_swing.setup(self)


## PART XXVI: the test-only jump numbers, applied to both fighters after their roster profile.
## A trial changes ONE of them, so the result can name which number moved the outcome.
func _apply_jump_test_overrides() -> void:
	if is_zero_approx(_jump_fwd) and is_zero_approx(_jump_apex) and _jump_pass < 0.0:
		return
	for f in [p1, p2]:
		if f == null:
			continue
		if _jump_fwd > 0.0:
			f.jump_forward_speed = _jump_fwd
		if _jump_apex > 0.0:
			f.jump_apex_height = _jump_apex
			f._apply_jump_arc()
		if _jump_pass >= 0.0:
			f.jump_pass_height = _jump_pass
	print("[jump] test override: forward %.1f px/s, apex %.3f m, pass height %.3f m (gravity %.0f, takeoff %.0f)" % [
		p1.jump_forward_speed, p1.jump_apex_height, p1.jump_pass_height, p1.gravity, p1.jump_velocity])


## `&qa_rects=1`: the live hurt/strike rectangles over the match.
func start_rect_overlay() -> void:
	if rect_overlay != null:
		return
	rect_overlay = MatchRectOverlay.new()
	add_child(rect_overlay)
	rect_overlay.setup(self)


## `&qa_lim=1`: the two movement-limit walls and the `window.SC_LIM` readout.
func start_bounds_overlay() -> void:
	if bounds_overlay != null:
		return
	bounds_overlay = MatchBoundsOverlay.new()
	add_child(bounds_overlay)
	bounds_overlay.setup(self)


## PART XXXV B: `&edge_cue=1` — the soft stage-edge light columns and `window.SC_EDGE`.
func start_edge_cue() -> void:
	if edge_cue != null:
		return
	edge_cue = MatchEdgeCue.new()
	add_child(edge_cue)
	edge_cue.setup(self)


## QA tools set this directly, so a headless probe runs the same code path the URL flag builds
## (a headless build cannot read `window.location.search`).
func qa_enable_edge_cue() -> void:
	_edge_cue = true
	start_edge_cue()


## PART XXVIII: `&qa_trace=1` / `&qa_auto=right|left` — the playtest recorder. It is added last
## so its `_physics_process` runs after both fighters, and it records after the arena's deferred
## push separation, which is the tick the fighters actually end on.
func start_staging_trace() -> void:
	if staging_trace != null:
		return
	staging_trace = MatchStagingTrace.new()
	add_child(staging_trace)
	staging_trace.setup(self, _qa_auto, _qa_wait)
	# Rewind to the shipped face-off (420 / 860) and re-run the announce, so the recorded run
	# never starts from wherever the boot happened to leave the two bodies. With `&qa_wait=1`
	# the recorder does this itself when `window.SC_GO` arrives.
	if rounds != null and not _qa_wait:
		rounds.start_match()
	staging_trace.started = true


## `&lidle=<file>` — draw L!ckshot's idle from an idle candidate instead of the wired
## `lickshot/idle.png`, so any stance can be previewed in the real match on a Chromebook. The
## candidate is looked up in `assets/sprites/lickshot/idle_candidates/` first (the copies the
## contact sheet names), then anywhere under `assets/sprites/lickshot/` with a `%2F`-encoded
## subdirectory. It replaces the single frame of the `idle` animation on his private sheet and
## nothing else: walk, attacks, reactions, timings and every hitbox stay as they are. Returns
## the resolved path, or "" when the file does not exist (and then nothing is changed).
func apply_lidle_candidate(file: String) -> String:
	if p2 == null or p2.sprite == null or p2.sprite.sprite_frames == null:
		return ""
	if p2.fighter_key != &"lickshot":
		return ""
	var candidates := [
		"res://assets/sprites/lickshot/idle_candidates/%s" % file,
		"res://assets/sprites/lickshot/%s" % file,
	]
	for path in candidates:
		if not ResourceLoader.exists(path):
			continue
		var tex := load(path) as Texture2D
		if tex == null:
			continue
		# A raw upload is drawn on its own paper at its own density; previewing it untouched
		# would show a white 4 m slab instead of a stance. Seat it on L!ckshot's standing basis
		# first, the way the shipped sheet was made.
		var seated := _seat_idle_candidate(tex, 1.557 * Match2DArt.px_per_metre(&"lickshot", &"idle"))
		if seated == null:
			seated = tex
		var frames := p2.sprite.sprite_frames
		while frames.get_frame_count(&"idle") > 0:
			frames.remove_frame(&"idle", 0)
		frames.add_frame(&"idle", seated, 1.0)
		# The candidate is a different drawing, so its own size and sole row decide the size and
		# the seat: the authored longest side replaces `idle`'s entry and the measured alpha row
		# is re-taken from the new texture.
		var native := float(maxi(seated.get_width(), seated.get_height()))
		p2.anim_source_max["idle"] = native
		Match2DArt.set_native_override(&"lickshot", &"idle", native)
		Match2DArt.forget_sole(seated)
		print("[lidle] L!ckshot's idle is now %s (%dx%d seated from %dx%d)" % [path, seated.get_width(), seated.get_height(), tex.get_width(), tex.get_height()])
		return path
	print("[lidle] no such candidate: %s" % file)
	return ""


## Keys the paper off an opaque upload, crops the drawing to what it actually covers and scales
## the figure to `target_h_px`, so a candidate stands exactly as tall as the wired drawing. Runs
## once per `&lidle` request, never per frame.
func _seat_idle_candidate(tex: Texture2D, target_h_px: float) -> Texture2D:
	var img := tex.get_image()
	if img == null:
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	var w := img.get_width()
	var h := img.get_height()
	if w <= 0 or h <= 0:
		return null
	if img.get_used_rect().size == Vector2i(w, h):
		# Opaque paper: key near-white to transparent so the stance reads on the sand.
		var data := img.get_data()
		for i in range(0, data.size(), 4):
			if data[i] > 232 and data[i + 1] > 232 and data[i + 2] > 232:
				data[i + 3] = 0
		img.set_data(w, h, false, Image.FORMAT_RGBA8, data)
	var used := img.get_used_rect()
	if used.size.x <= 0 or used.size.y <= 0:
		return null
	var body := img.get_region(used)
	var factor := target_h_px / float(used.size.y)
	body.resize(maxi(1, int(round(used.size.x * factor))), maxi(1, int(round(target_h_px))), Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(body)


## The `&qa_anim` name on screen right now, or "" when the hook is off.
func anim_hold_name() -> String:
	return anim_hold.current_name() if anim_hold != null else ""


func start_qa_sequence() -> void:
	if qa_sequence != null:
		return
	qa_sequence = MatchQaSequence.new()
	add_child(qa_sequence)
	qa_sequence.setup(self)
	_qa_seq = true


## One entry per scripted step: {tag, actor, move, damage, blocked, hitstun, started}.
func qa_log() -> Array:
	return qa_sequence.log_entries() if qa_sequence != null else []


func qa_sequence_done() -> bool:
	return qa_sequence == null or qa_sequence.is_done()


## The `&perf=1` boot numbers, mirrored into the page: the Web build's console does not carry
## Godot's `print()` output, so a capture harness reads them here instead of guessing.
func _publish_boot() -> void:
	if not OS.has_feature("web"):
		return
	var payload := boot_report()
	payload["events"] = PerfProbe.events()
	JavaScriptBridge.eval("window.SC_BOOT=%s" % JSON.stringify(payload), true)


## Boot numbers the `&perf=1` line prints, readable without parsing the log.
func boot_report() -> Dictionary:
	return {
		"loading_ms": _loading_ms,
		"warm_ms": _warm_ms,
		"drawings": _match_2d_draws,
		"decoded_bytes": _match_2d_bytes,
	}


## The 2D preload/warm pass. Three costs that used to be paid mid-round are paid here, behind
## the LOADING overlay, and counted so the boot line can report them:
##   1. K's eight chain drawings are decoded and uploaded (`FighterRoster.pitcher_box_texture`
##      reads the `Match2DArt` preloads) — the first K used to `load()` all eight;
##   2. each fighter's private K sheet copy (`BaseFighter.warm_match_2d_art`);
##   3. every drawing both fighters can show is drawn once through that fighter's own billboard
##      quad and material, so the texture is resident and the unshaded billboard material is
##      compiled before the first round.
## Returns the number of counted steps; sets `_match_2d_draws` / `_match_2d_bytes`.
func _warm_match_2d() -> int:
	var started := Time.get_ticks_msec()
	var steps := 0
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		if FighterRoster.pitcher_box_texture(i) != null:
			steps += 1
	for fighter in [p1, p2]:
		var one: BaseFighter = fighter
		if one != null and one.warm_match_2d_art() > 0:
			steps += 1
	var draws := 0
	var textures: Dictionary = {}
	if arena3d != null:
		draws += await arena3d.warm_fighter_billboards()
		for key in arena3d.models:
			var art := arena3d.models[key] as FighterBillboard3D
			if art == null or not is_instance_valid(art):
				continue
			for entry in art.drawings():
				var tex := entry as Texture2D
				if tex != null:
					textures[tex.get_instance_id()] = tex
	for i in FighterRoster.PITCHER_BOX_FILES.size():
		var chain := FighterRoster.pitcher_box_texture(i)
		if chain != null:
			textures[chain.get_instance_id()] = chain
	_match_2d_draws = draws
	_match_2d_bytes = Match2DArt.decoded_bytes(textures.values())
	PerfProbe.note("warm: %d billboard drawings, %d textures, %.1f MB" % [
		draws, textures.size(), float(_match_2d_bytes) / 1048576.0],
		float(Time.get_ticks_msec() - started))
	return steps + draws

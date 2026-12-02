extends Node3D
## Sprite Stage Test — illustrated Feedback on the current 3D beach stage (preview only).
##
## THE LOOP (the checkpoint this file exists for): the five-pose pitcher BOX alone, on the NIGHT
## stage, FX off, at the fight-camera distance, one fixed-Y billboard `Sprite3D` standing on
## the sand at the fighters' z 0 plane. BOX is the reference video's sequence
## (`Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4`): knee lift → stride out → plant → palm
## contact → follow-through, then one clean rest beat on the follow-through and straight back
## into the knee lift (the old trailing guard pose is gone).
##
## ISOLATED (2026-11-28): the idle frame and the four walk keys left the loop. Their mic cord
## does not match the pitcher set's, and a mismatched cord drifting past between reps is exactly
## the thing that makes the BOX hard to read, so the preview now shows nothing but the pitch.
## The loop also boots at 0.55× review speed — the whole point is reading the wind-up, plant,
## contact and follow-through in motion — and S flips it to 1.00× full match speed. The rate is
## one multiplier on the clock, so the authored 9 / 4 / 18 tick BOX keeps its exact proportions.
## MOUNTED STAGE ART (2026-11-29): two matched 2D Jamaican sound-system walls flank the sand
## behind the fighters (`jamaican_speaker_2d.png`, static `preload`, R gates them, ON at boot),
## and the delivered dual-row LED VU bar previews on the HUD. They are the owner's uploaded
## stage art, not a substitute for the arena's delivered 3D booth/towers, which stay OFF.
##
## NIGHT STAGE PASS (2026-11-29): the owner's Night-only visual pass. The illustrated Night
## backdrop is reframed so the fight camera sees the whole 1376x768 canvas (it used to show the
## middle 61 %, which cut every palm crown and hid the trunks behind the stacks), the two
## Jamaican walls move deeper and wider into a real sound-system wall with a reserved DJ-deck
## footprint between them, the playable sand gets a warm tan grain and a wet band that matches
## the painting at the waterline, and the contact ellipse darkens under the plant. EVERY one of
## those is a Night-only override applied on top of the shared arena at runtime (see
## `_apply_night_pass`), so Afternoon and Sunset keep the exact geometry, materials and pixels
## the shared `Arena3D` gives them, and nothing in the match is touched.
##
## NIGHT LIGHTING PASS ON FEEDBACK (2026-11-29): inside `night_painted` only, the five BOX frames
## are drawn from the graded copies in `assets/sprites/legacy_feedback/night_grade/` — the same
## drawings with the broad highlights brought down, the burgundy jacket held, cooler shadows and a
## warm string-light edge on the hat and shoulders. N (or `&fighter_light=0`) puts the delivery
## PNGs back on the same frame; every other preset never swaps. See the constants below and
## `tools/bake_night_fighter_grade.py`, which bakes the set and records it in `grade.json`.
##
## THE LEAN SETTLE (2026-11-29, PART T): the knee-lift beat now plays the owner's chosen take.
## `Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4` shows two takes of the same five poses; the
## owner reviewed both originals and prefers the red panel, **A TOUCH MORE LEAN** — the knee lift
## with the upper body settled further back over the planted rear Clarks. The delivery drawing in
## `box_01_knee_lift.png` is the grey "previous subtle lean" take, so the knee-lift beat holds three
## drawings inside its same three ticks: the delivery pose, then two steps into the deeper lean
## (`box_01_knee_lift_lean50/100.png`, baked by `tools/paint_lean_settle.py` from the video's own
## measured lean). The legs and the rear sole never move — only the body above the waist settles —
## and palm contact still starts on tick 9, so the authored 9 / 4 / 18 BOX is untouched.
##
## Diagnostics (stage/camera/shadow/lighting/footwork/presentation filters, frame stepping,
## ghost, contact-sheet capture, sand/backdrop gates, deck footprint, still frames) hang off the
## same object; nothing here is referenced by the match.
##
## Reuse, not a second stage: the whole set is the shipped `Arena3D` — illustrated backdrop,
## sand, lights, booth, speakers, the three time-of-day presets — built once by its own
## `_ready()`. This script then freezes the arena's own `_process` (so its camera cannot fight
## the test camera) and owns only the preview actor's root x, the camera and the shadow.
##
## Units: the arena's 140 px = 1 m, floor line at 2D y 600 = world y 0. Two illustrated canvas
## scales are in play and each frame declares which one it belongs to: the aligned pack / walk
## panel (`PIXEL_SIZE`, the live 3D Feedback's 1.542 m over the pack's 488 px figure) and the
## pitcher set (`PITCHER_PIXEL_SIZE`, the same 1.542 m over that set's 1204 px standing figure).
## A single number cannot place both — it would draw the 1024×1536 pitcher frames 3.8 m tall —
## but the number is per ART SET, never per frame of the same set, so disagreement inside a set
## still shows up instead of being normalised away.
##
## No per-frame allocations: textures are loaded once, the timeline is packed arrays, and the
## per-frame path is adds and transform writes. The HUD string is rebuilt only when the
## displayed frame or the sampled tick changes (≈10 Hz at most), never every frame.

const FRAME_DIR := "res://assets/sprites/legacy_feedback/"
## Every illustrated frame is a static `preload`, never a `load()` by path string. A path built
## at runtime is not a dependency the exporter walks, so the Web build could ship a pack without
## the PNG and boot a `PlaceholderTexture2D` — which draws NOTHING: an invisible Feedback with
## no error on screen. A `preload` is a hard dependency in `index.pck`, so the eight frames travel
## with the build by construction. The boot path still re-checks each texture's size (see
## `_build_timeline`) and `tools/sprite_stage_check.gd` loads all five through `ResourceLoader`,
## so a 0×0 or null texture fails loudly instead of drawing an empty quad.
## The idle frame and the four walk keys are deliberately no longer preloaded: the loop plays the
## pitcher BOX alone, so those five PNGs are not a dependency of this scene and no longer ship
## with its build (they stay on disk, untouched, for the wider stage work that uses them).
## BOX, in the reference video's own order. Each is a byte-identical copy of an original
## transparent PNG already in the repo (see AGENTS.md PART Q for the source path and SHA-256).
const TEX_BOX_KNEE_LIFT := preload("res://assets/sprites/legacy_feedback/box_01_knee_lift.png")
## The settle into the owner's chosen take: the same drawing with the upper body 50 % and 100 % of
## the measured lean further back over the rear Clarks (see `tools/paint_lean_settle.py`).
const TEX_BOX_KNEE_LIFT_LEAN50 := preload("res://assets/sprites/legacy_feedback/box_01_knee_lift_lean50.png")
const TEX_BOX_KNEE_LIFT_LEAN100 := preload("res://assets/sprites/legacy_feedback/box_01_knee_lift_lean100.png")
const TEX_BOX_STRIDE_OUT := preload("res://assets/sprites/legacy_feedback/box_02_stride_out.png")
const TEX_BOX_PLANT := preload("res://assets/sprites/legacy_feedback/box_03_plant.png")
## 2026-11-30: the shoulder-turn pre-contact drawing the owner uploaded between the plant and
## the palm contact. It arrived as a JPEG on solid white and was keyed to the same straight-alpha
## PNG the other frames are (`tools/key_white_background.py`); its alpha bbox and lead-sole pivot
## are measured in `tools/box_pose_measure.py`.
const TEX_BOX_PRECONTACT := preload("res://assets/sprites/legacy_feedback/box_03b_precontact.png")
const TEX_BOX_CONTACT := preload("res://assets/sprites/legacy_feedback/box_04_contact.png")
const TEX_BOX_FOLLOWTHROUGH := preload("res://assets/sprites/legacy_feedback/box_05_followthrough.png")

## Mounted stage art (2026-11-29). The owner's 2D Jamaican sound-system wall and the delivered
## dual-row LED VU bar are `preload`s for the same reason the BOX frames are: a path built at
## runtime is not a dependency the exporter walks, so the Web build could ship without the PNG
## and boot an empty quad with no error on screen. A static `preload` puts both files in
## `index.pck` by construction, and `tools/sprite_stage_check.gd` asserts either one real.
const TEX_SPEAKER_WALL := preload("res://assets/sprites/stage/jamaican_speaker_2d.png")
const TEX_LED_VU := preload("res://assets/sprites/ui/led_vu_bar.png")

## Measured off the delivered 1152×1366 wall PNG (alpha ≥ 0.22; the check re-measures the same
## rows from the image, so a replaced file cannot silently keep this placement): the drawn
## cabinet spans rows 27…1337 and columns 31…1118, so its figure is 1311 px tall and 1088 px
## wide. 2.85 m is a real sound-system stack, which makes the wall's one canvas scale
## 2.85 / 1311 m/px; its sole row (1337) is what seats it flush on the sand.
const SPEAKER_WALL_FIGURE_PX := 1311.0
const SPEAKER_WALL_SOLE_ROW := 1337.0
const SPEAKER_WALL_CROWN_ROW := 27.0
## NIGHT (2026-11-29): the stacks are now background furniture standing back on the beach, so
## they are a 3.0 m sound wall placed where the LENS still frames all of both: at z −6.6 the
## fight camera sees ±5.10 m, and a 2.49 m wide stack at ±3.6 projects to x 32…344 px (left)
## and 936…1248 px (right) — inside the 1280 px frame with 32 px to spare, and their inner
## edges leave 4.71 m of clear sand between them. Moving them back 2.1 m and up 0.15 m keeps
## their apparent height within 3 % of the old placement (3.00 / 10.7 vs 2.85 / 8.6), and the
## inner edge still projects outside the fighter's own silhouette at z 0 (0.90 m).
const SPEAKER_WALL_HEIGHT_M := 3.0
const SPEAKER_WALL_X := 3.6
const SPEAKER_WALL_Z := -6.6
## The same inward angle the arena's delivered 3D towers use (`speaker_inward_yaw_degrees`).
const SPEAKER_WALL_YAW_DEGREES := 12.0
## The placement this scene shipped with before the Night pass. Afternoon and Sunset restore it
## exactly, which is what keeps those presets pixel-identical to the previous build.
const SPEAKER_WALL_LEGACY_HEIGHT_M := 2.85
const SPEAKER_WALL_LEGACY_X := 3.3
const SPEAKER_WALL_LEGACY_Z := -4.5

## The reserved DJ-deck footprint between the stacks (owner request: leave the space empty and
## make the reservation a debug toggle that starts off). 3.20 m wide inside the 4.71 m gap
## leaves 0.755 m clear to each stack; its front face is 5.6 m behind Feedback, which keeps the
## fighting space in front of it open and leaves a 6.6 m sand strip to the stacks themselves.
const DECK_WIDTH_M := 3.2
const DECK_DEPTH_M := 2.0
const DECK_FRONT_Z := -5.6

## ---- Night reframe of the shared arena (data, applied at runtime) -------------------------
## Arena3D mounts one 30 x 16.875 m illustrated quad at z −15 and its art's shoreline on row
## 0.66. From the fight camera (30°, 4.10 m, y 1.0) that shows only the middle 60.7 % of the
## 1376 x 768 canvas in both axes, so the palm crowns were cropped by FRAMING and the trunks
## were hidden behind the stacks. This override swaps in a Night-only quad sized to the exact
## visible window at the backdrop's plane, so the camera sees the whole canvas width and 95.7 %
## of its height, anchored on the same shoreline. Restored for every other preset.
const NIGHT_BACKDROP_Z := -15.0
const NIGHT_ART_W := 1376.0
const NIGHT_ART_H := 768.0
const NIGHT_SHORE_ROW := 0.66
## The playable sand floor's far edge (`Arena3D._build_yard`: an 18 m deep plane centred at
## z −3.5, so it reaches z −12.5). The painted shoreline must land where this edge crosses the
## backdrop plane, or the beach has a grey band between the layers.
const FLOOR_FAR_Z := -12.5
## World y where the floor's far edge meets the backdrop plane: the ray through (y 0, z −12.5)
## continues to z −15 at y −0.1506. The painted shoreline is seated here.
const NIGHT_SHORE_Y := FIGHT_HEIGHT \
	- (FIGHT_DISTANCE - NIGHT_BACKDROP_Z) / (FIGHT_DISTANCE - FLOOR_FAR_Z) * FIGHT_HEIGHT
## The painted sky quad's size and centre, DERIVED from the fight camera: the visible width at the
## backdrop's plane, 2*tan(fov/2)*(distance − z)*16/9, plus the 4 mm the margin needs. Frozen at
## 18.20 m it covered the 4.10 m lens exactly and left a 2.4 % clear strip down both edges once the
## lens pulled back to 4.56 m — and this quad is the whole painted sky in every mode except the two
## painted comparison profiles. The height follows the 1376×768 art, so nothing is stretched, and the
## centre keeps the painted shoreline on the floor seam.
func night_backdrop_width() -> float:
	return night_painted_plate_width() + 0.004


func night_backdrop_height() -> float:
	return night_backdrop_width() * NIGHT_ART_H / NIGHT_ART_W


func night_backdrop_centre_y() -> float:
	return NIGHT_SHORE_Y + (NIGHT_SHORE_ROW - 0.5) * night_backdrop_height()

## Night sand: a darker warm tan base (the cool colour stays in the lighting), a seamless grain,
## and a wet band that matches the painting at the waterline. See `night_sand.gdshader`.
const NIGHT_SAND_SHADER := preload("res://assets/shaders/night_sand.gdshader")
const NIGHT_SAND_GLOW := Color(0.50, 0.40, 0.30, 1.0)
const NIGHT_SAND_DRY := Color(0.30, 0.24, 0.12, 1.0)
const NIGHT_SAND_WET := Color(0.556, 0.564, 0.585, 1.0)
const NIGHT_MOUND_COLOUR := Color(0.34, 0.26, 0.18, 1.0)
const NIGHT_WET_START_Z := -9.8
## Contact ellipse: a darker warm-neutral core with a soft falloff on the night sand. The size,
## offset and slider contract are untouched; only the shading changes, and only at Night.
const NIGHT_ELLIPSE_COLOUR := Color(0.15, 0.11, 0.08, 1.0)
const NIGHT_ELLIPSE_SOFTNESS := 0.95
const NIGHT_ELLIPSE_GAIN := 1.35
## The plant's sole sits at the actor origin, so the ellipse is centred under it at Night instead
## of 12 cm in front (which is what left the Clarks looking detached).
const NIGHT_ELLIPSE_Z := 0.02
const LEGACY_ELLIPSE_Z := 0.12

## ---- Night composition mockup: the OWNER'S APPROVED SHOT (2026-11-29) --------------------
## A second, opt-in StageLayout profile (`StageLayout.PROFILE_NIGHT_MOCKUP`, key M, OFF at
## boot). It replaces the pair of 2D stand-in walls with the two delivered 3D Jamaican towers
## and the delivered amp-and-turntable rack, stands them on the reference painting's own ground
## line by PROJECTION (see `StageLayout.night_mockup_solve`), hangs the Night plate on its own
## plane and lights the set for the shot. Nothing here runs while `night_mockup_on` is false,
## so the production layout, the production export and every existing Night/Sunset/Afternoon
## frame stay exactly as they were.
##
## The plate: `stage_night_alone.png` is the delivered clean Night painting — the approved
## composition with no props on it, 1672 x 941, dropped in at the repo root and copied to
## `assets/stages/`. `stage_night.png` (the same frame WITH the set painted on) is a PLACEMENT
## REFERENCE only: it is never drawn as game art and is excluded from both exports.
const NIGHT_MOCKUP_PLATE_TEX := preload("res://assets/stages/stage_night_alone.png")
## One static preload per delivered prop, so the exporter carries both files even though
## `PropLoader` opens them by path.
const NIGHT_MOCKUP_STACK_PACKED := preload("res://assets/models/props/jamaican_speaker.glb")
const NIGHT_MOCKUP_RACK_PACKED := preload("res://assets/models/props/dj_rack.glb")
const NIGHT_MOCKUP_SHADOW_SHADER := preload("res://assets/shaders/contact_shadow.gdshader")
## The dedicated render layer the mockup props and their lights use. Nothing in the shared
## arena sits on it, so the set sees exactly the four lights below (moon + up to three warm
## omnis) and never the arena's own sun / fill / coloured rim.
const NIGHT_MOCKUP_LAYER := 4
## The plate's margin over the visible window, in metres a side. The shot camera (`StageCamera`) is
## built here with `rotation = ZERO` and only ever slides in x with the actor, so the plate has to
## cover the visible width and nothing more — 0.11 m a side buys the antialiased edge without any
## vertical crop of the painting, which is what the palm crowns needed. The 5.7 deg lean that sized
## the old 22.10 m stand-in belongs to the arena's match camera, and this stage freezes that camera.
const NIGHT_MOCKUP_PLATE_MARGIN_M := 0.22
## Rows measured off the delivered plate (fractions of its own 1672 x 941 canvas): the sea
## line, the wet-sand shoreline and the topmost drawn palm foliage (the right-hand palm).
const PLATE_SRC_HORIZON := 0.474
const PLATE_SRC_SHORE := 0.625
const PLATE_SRC_CROWN := 0.057
## The comparison profile (`night_painted`, key B) hangs the OWNER'S approved composition as the
## whole illustrated backdrop — its painted stacks and rack included — and stands the 3D set down
## so nothing doubles. PART S re-scaled the painted rack by 5 % on a COPY of that painting
## (`tools/paint_booth_scale.py`); the owner's own file is never written to, and every pixel outside
## the rack's box — both stacks, the palms, the surf, the sand — is carried through bit for bit, so
## the stacks keep their size relative to the beach.
const NIGHT_TIMBER_PLATE_TEX := preload("res://assets/stages/stage_night_timber_truss_clean.png")
const NIGHT_PAINTED_PLATE_TEX := preload("res://assets/stages/stage_night_painted_booth95.png")
## The owner's painting the rack was lifted from, and the recomposite's own numbers. `BOX` is the
## only region the tool may touch (pixels of the 1672 x 941 canvas); `PIVOT_ROW` is the row it scaled
## about, so the rack's base stays on the same line of the beach.
const NIGHT_PAINTED_PLATE_SRC := "res://assets/reference/stage_night.png"
const NIGHT_PAINTED_BOOTH_SCALE := 0.95
const NIGHT_PAINTED_BOOTH_BOX := Rect2i(596, 466, 482, 210)
const NIGHT_PAINTED_BOOTH_PIVOT_ROW := 675
## Rows measured off that painting: its sea line and its painted ground line (the bases of the
## painted cabinets, where Feedback's soles land).
const NIGHT_PAINTED_SRC_HORIZON := 0.460
const NIGHT_PAINTED_SRC_GROUND := 0.713
## The painted plate is drawn 1:1 with the fight camera's visible window at the backdrop plane, which
## is why its sea line and its painted ground line land on the rows the camera projects — the
## painting was drawn against this framing, so the painted cabinets and the fighter share a floor.
## The width is DERIVED from the camera, never frozen: PART S pulled the fight lens from 4.10 m to
## 4.56 m, and a frozen 18.196 m would then have left 2.1 % of clear colour down both edges. At the
## PART S camera it is 18.634 m, and one plate pixel still covers 0.7655 screen pixels — so the
## whole painting, both stacks included, draws at exactly the size the owner approved.
## The plate's own colour where the playable floor's far edge meets it: sampled from
## `stage_night_alone.png` at row 0.622, sRGB 105,93,111 — the wet sand in the palms' shadow. The
## row follows the camera (PART S widened the lens, which drops the far edge from row 0.598 to
## 0.609), so this is re-sampled rather than restated. The sand shader converges its far edge onto
## this, so the join has no luminance step, and keeps fading out of it over the next 6.5 m so there
## is no hard shoreline band either.
const NIGHT_MOCKUP_SEAM_COLOUR := Color(0.412, 0.365, 0.435)
const NIGHT_MOCKUP_SEAM_START_Z := -6.0
## The delivered painting's own sunlit sand at rows 0.70-0.72 (sRGB 166,95,58 / 200,113,57):
## the playable floor picks the same warmth up at the seam and carries it to the lens, so the
## ground reads as one stretch of beach instead of a pale card in front of a warm backdrop.
const NIGHT_MOCKUP_NEAR_SAND := Color(0.48, 0.285, 0.17)
## Where the near gradient starts and ends in world Z. It starts behind the floor's far edge so
## every visible metre of playable sand is carrying some of the painting's warm sand.
const NIGHT_MOCKUP_NEAR_START_Z := -12.0
const NIGHT_MOCKUP_NEAR_END_Z := 2.0
## A low cool moon key with real shadows, aimed so the cabinets' shadows fall away from the
## fight strip (down and toward the backdrop, never across the sand in front of the fighters).
const NIGHT_MOCKUP_MOON_COLOUR := Color(0.60, 0.70, 1.0)
const NIGHT_MOCKUP_MOON_ENERGY := 0.55
const NIGHT_MOCKUP_MOON_ROTATION := Vector3(-58.0, 24.0, 0.0)
## Warm string-light omnis under the plate's painted bulbs: low energy, short range, no shadows.
## The range is what keeps the four-lights-per-mesh cap: each cabinet only reaches its OWN omni.
const NIGHT_MOCKUP_OMNI_COLOUR := Color(1.0, 0.72, 0.38)
const NIGHT_MOCKUP_OMNI_ENERGY := 0.62
const NIGHT_MOCKUP_OMNI_RANGE := 2.2
## Muted night grade applied to the delivered albedo, never repainting it.
const NIGHT_MOCKUP_ALBEDO_TINT := Color(0.88, 0.86, 0.82)
const NIGHT_MOCKUP_ENV_SATURATION := 0.92
const NIGHT_MOCKUP_ENV_CONTRAST := 1.03

## ---- Night lighting pass on Feedback (PART R, 2026-11-29) --------------------------------
## The painted backdrop is lit all the way across, so the delivered sprite's broad highlights —
## the open BOX palm, the face under the hat, the tan Clarks — sat on the same value as the
## painting's lit sand and stopped reading. This is a grade over the SAME five drawings, not new
## art: `tools/bake_night_fighter_grade.py` bakes one graded copy of each frame (alpha channel
## copied byte for byte, so the silhouette is identical) and the preview swaps to that set while
## `night_painted` draws, swapping straight back for every other preset. Reversible by
## construction, and no material override at all — the delivery sprite's own material keeps
## drawing it.
##
## The copies are a swap, not a repaint: same canvas, same alpha, same sole row, same per-frame
## pixel scale. `night_grade/grade.json` records the parameters and the pivot each frame was baked
## with, and `tools/sprite_stage_check.gd` re-measures the delivered pixels against it.
##
##   * broad highlights down — a luma knee that scales the brightest ~5 % of the figure by up to
##     30 %, multiplicatively, so the palm keeps its shape and the BOX still reads;
##   * the red jacket stays readable — that knee is attenuated by red dominance, so burgundy
##     costs ~6 % where tan costs ~27 %;
##   * cooler shadows — a R-down / B-up per-channel gain weighted to the darks, which cools the
##     burgundy instead of greying it;
##   * a warm string-light edge — a silhouette-only mix toward a warm colour, weighted by WORLD
##     HEIGHT (0.94 → 1.14 m) so it lands on the hat and shoulders in every pose, including the
##     landscape contact canvas whose figure sits in a completely different UV band.
const NIGHT_GRADE_DIR := "res://assets/sprites/legacy_feedback/night_grade/"
const TEX_BOX_KNEE_LIFT_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift.png")
const TEX_BOX_KNEE_LIFT_LEAN50_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean50.png")
const TEX_BOX_KNEE_LIFT_LEAN100_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean100.png")
const TEX_BOX_STRIDE_OUT_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_02_stride_out.png")
const TEX_BOX_PLANT_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_03_plant.png")
const TEX_BOX_PRECONTACT_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_03b_precontact.png")
const TEX_BOX_CONTACT_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_04_contact.png")
const TEX_BOX_FOLLOWTHROUGH_NIGHT := preload("res://assets/sprites/legacy_feedback/night_grade/box_05_followthrough.png")
## One table like `FRAME_TEXTURES`: a graded copy is never preloaded without its entry, and a
## missing entry falls back to the original frame (the check asserts all five are real).
const NIGHT_GRADE_TEXTURES := {
	"box_01_knee_lift.png": TEX_BOX_KNEE_LIFT_NIGHT,
	"box_01_knee_lift_lean50.png": TEX_BOX_KNEE_LIFT_LEAN50_NIGHT,
	"box_01_knee_lift_lean100.png": TEX_BOX_KNEE_LIFT_LEAN100_NIGHT,
	"box_02_stride_out.png": TEX_BOX_STRIDE_OUT_NIGHT,
	"box_03_plant.png": TEX_BOX_PLANT_NIGHT,
	"box_03b_precontact.png": TEX_BOX_PRECONTACT_NIGHT,
	"box_04_contact.png": TEX_BOX_CONTACT_NIGHT,
	"box_05_followthrough.png": TEX_BOX_FOLLOWTHROUGH_NIGHT,
}
const NIGHT_FIGHTER_HIGHLIGHT_AMOUNT := 0.30
const NIGHT_FIGHTER_HIGHLIGHT_START := 0.58
const NIGHT_FIGHTER_HIGHLIGHT_FULL := 0.92
const NIGHT_FIGHTER_RED_PROTECT := 0.82
## (R, G, B) gains in the shadows. R below 1 and B above 1 is the cooling; the red channel stays
## the dominant one, which is what keeps the jacket reading as burgundy rather than grey.
const NIGHT_FIGHTER_SHADOW_GAIN := Vector3(0.82, 0.94, 1.16)
const NIGHT_FIGHTER_SHADOW_START := 0.14
const NIGHT_FIGHTER_SHADOW_END := 0.46
const NIGHT_FIGHTER_RIM_COLOUR := Color(1.0, 0.72, 0.42)
const NIGHT_FIGHTER_RIM_AMOUNT := 0.34
## The rim's thickness in METRES, not texels: the loop mixes a 1024×1536 pitcher canvas with the
## 1536×1024 contact canvas at 2.47× the canvas scale, so a fixed texel band would draw a warm
## edge three times thicker on the wind-up than on the contact frame.
const NIGHT_FIGHTER_RIM_WORLD_M := 0.005
## Full weight above the shoulders, gone by the waist. Feedback is 1.542 m tall, so this is the
## hat and shoulder line on every pose rather than a UV guess.
const NIGHT_FIGHTER_RIM_BOTTOM_M := 0.94
const NIGHT_FIGHTER_RIM_TOP_M := 1.14
## PART T: thin and feathered instead of a painted outline, and refused on the palm. The rim is
## weighted into a ring by a wider tap, and it only draws inside 0.30 m of the drawing's own
## BODY AXIS (the midpoint of the two soles) where the silhouette is not bare skin. That is what
## keeps the oversized BOX palm — which reaches shoulder height and is the topmost thing in
## `box_04` — out of the rim while the hat and shoulders keep it.
const NIGHT_FIGHTER_RIM_FEATHER := 0.62
const NIGHT_FIGHTER_RIM_AXIS_FULL_M := 0.30
const NIGHT_FIGHTER_RIM_AXIS_GONE_M := 0.46
## Clarks: a soft luminance cap that preserves the shoe's hue, strongest on the cream sole, plus
## a slight warm reflection from the sand near the ground line.
const NIGHT_FIGHTER_SHOE_TOP_M := 0.30
const NIGHT_FIGHTER_SHOE_FADE_M := 0.135
const NIGHT_FIGHTER_SHOE_CAP_LUMA := 0.60
const NIGHT_FIGHTER_SHOE_CAP_KNEE := 0.38
const NIGHT_FIGHTER_SHOE_WARM_COLOUR := Color(0.55, 0.33, 0.18)
const NIGHT_FIGHTER_SHOE_WARM_AMOUNT := 0.085
const NIGHT_FIGHTER_SHOE_WARM_FADE_M := 0.22
const NIGHT_FIGHTER_ALPHA_CUT := 0.22

## QA stills (1…8): the authored tick each loop entry starts on, so a captured still can name
## its frame and tick instead of guessing. The knee-lift beat's three drawings take one tick each
## (0 / 1 / 2), then stride out at 3, plant at 6 — still 9 startup ticks — 4 active at tick 9,
## 18 recovery at tick 13, then the half-beat rest at the end of the 31-tick BOX.
const STILL_TICKS := [0, 1, 2, 3, 5, 7, 9, 13, 31]

## The eight textures the loop plays, keyed by the filename the timeline names. One table, so a
## frame can never be added to `FRAMES` without its preload (the loader fails loudly on boot).
const FRAME_TEXTURES := {
	"box_01_knee_lift.png": TEX_BOX_KNEE_LIFT,
	"box_01_knee_lift_lean50.png": TEX_BOX_KNEE_LIFT_LEAN50,
	"box_01_knee_lift_lean100.png": TEX_BOX_KNEE_LIFT_LEAN100,
	"box_02_stride_out.png": TEX_BOX_STRIDE_OUT,
	"box_03_plant.png": TEX_BOX_PLANT,
	"box_03b_precontact.png": TEX_BOX_PRECONTACT,
	"box_04_contact.png": TEX_BOX_CONTACT,
	"box_05_followthrough.png": TEX_BOX_FOLLOWTHROUGH,
}

## Preloaded, not a global `class_name`: the production export drops both files, and a
## `class_name` would leave the test helper registered in the shared global class cache.
const HUD_SCRIPT := preload("res://scripts/sprite_test/SpriteStageHud.gd")
## PART V: the practice drill is its own node (`BoxDrill.gd`) so this file stays the review
## loop. It is handed the stage's approved drawings and camera, and drives the stage's own
## sprite and contact shadow; the review loop's link and timing are untouched.
const DRILL_SCRIPT := preload("res://scripts/sprite_test/BoxDrill.gd")
## Preview-only gym debug overlay (U, touch button, or `&overlay=1`). It reads the live box data
## from `BaseFighter` and the drawings' own alpha; it is invisible and idle while off, and the
## drill and the match never draw it.
const GYM_OVERLAY_SCRIPT := preload("res://scripts/sprite_test/GymOverlay.gd")
## PART X: the Move Showcase. Its own actor, its own panel, its own twelve preloads; built at boot
## and left OFF, so the approved BOX preview boots byte-for-byte as it did.
const MOVE_SCRIPT := preload("res://scripts/sprite_test/MoveShowcase.gd")

## Live-measured reference, `tools/sprite_stage_metrics.gd` (2026-11-28):
##   `FighterModel3D.measured_height()` on the real TestArena p1 = 1.542 m
##   illustrated idle alpha bbox height (alpha >= 0.22) = 488 px
const REFERENCE_HEIGHT_M := 1.542
const IDLE_FIGURE_PX := 488.0
const PIXEL_SIZE := REFERENCE_HEIGHT_M / IDLE_FIGURE_PX     # 0.003160 m/px

## The pitcher set is drawn on a 1024×1536 canvas with a 1204 px crown-to-sole standing figure
## (`box_01_knee_lift.png`: alpha ≥ 0.22 rows 203…1406). One scale for the whole set, taken from
## its one standing pose, so the stride and plant poses keep their own drawn size instead of
## being stretched to life size frame by frame.
const PITCHER_FIGURE_PX := 1204.0
const PITCHER_PIXEL_SIZE := REFERENCE_HEIGHT_M / PITCHER_FIGURE_PX     # 0.001281 m/px

## The pre-contact drawing (2026-11-30) is its own one-drawing set: 1264×848 landscape, keyed
## from the owner's upload, with a 433 px crown-to-lowest-sole alpha figure (rows 315–747). Its
## scale is the same 1.542 m reference over that figure, so the pose renders at Feedback's own
## standing height instead of being stretched to match a neighbouring canvas. Its pivot is the
## LEAD Clarks sole — the sole the frame stands on — measured at (740.5, 743.0).
const PRECONTACT_FIGURE_PX := 433.0
const PRECONTACT_PIXEL_SIZE := REFERENCE_HEIGHT_M / PRECONTACT_FIGURE_PX     # 0.003561 m/px

## BOX on the authored 60 Hz tick grid: 9 startup + 4 active + 18 recovery = 31 ticks. The nine
## startup ticks are split across the three windup poses, and the palm-contact frame therefore
## starts exactly on tick 9, the first active tick, in EVERY timing variant.
## PART U: the knee lift itself is three drawings — the delivery pose, 50 % of the measured
## lean and the full lean — one tick each in A · 3222, so the settle reads without moving
## palm contact off tick 9.
const TICK := 1.0 / 60.0
const BOX_WINDUP_TICKS := 3
## The pre-contact drawing's own startup hold in the default A timing: the flash between the
## plant and the contact. `_rebuild_timing` reads it from the variant's fourth split instead.
const BOX_PRECONTACT_TICKS := 2
## The knee-lift beat's own drawings: delivery pose, 50 % lean, full lean. 1 tick each.
const SETTLE_TICKS := 1
const BOX_ACTIVE_TICKS := 4
const BOX_RECOVERY_TICKS := 18

## ---- BOX timing variants (PART T) ------------------------------------------------------------
## A question, not a decision: does the pitcher's load read better when the knee lift holds one
## tick longer and the stride is quicker, or with the original even 3/3/3? The variant only
## changes how the SAME eight drawings are held — no art, no hitbox, no total:
##
##   A · 3222  3 / 2 / 2 / 2 startup   DEFAULT and the HUD's A side
##   B · 4212  4 / 2 / 1 / 2 startup   HUD's B side; the extra tick is held on the peak knee
##                                     lift, so the plant passes in one tick
##   F · 4311  4 / 3 / 1 / 1 startup   FALLBACK, `&box=4311` only, never in the HUD cycle
##
## The four numbers are the knee lift, the stride-out, the plant and the pre-contact drawing.
## The pre-contact flash takes its ticks out of the earlier holds, so all three still total 9
## startup ticks: palm contact stays on tick 9 with 4 active and 18 recovery, and a comparison
## between them is only about WHERE the load sits before the palm arrives.
const BOX_VARIANT_A := "3222"
const BOX_VARIANT_B := "4212"
const BOX_VARIANT_FALLBACK := "4311"
const BOX_VARIANT_DEFAULT := BOX_VARIANT_A
const BOX_VARIANTS := {
	"3222": {"split": [3, 2, 2, 2], "label": "A · 3222"},
	"4212": {"split": [4, 2, 1, 2], "label": "B · 4212"},
	"4311": {"split": [4, 3, 1, 1], "label": "F · 4311"},
}

## The clean beat between reps. The follow-through is held alone for half a 132 BPM beat (the same
## 0.2273 s hold the 132 BPM walk keys used), so a rep ENDS on a still pose instead of cutting
## from recovery straight into the knee lift — the seam the eye needs in order to read the loop.
const BOX_REST_SECONDS := 0.2273

## Playback rate: how fast the authored timeline is played, never what it contains. Every rate
## multiplies the SAME clock, so 9 / 4 / 18 keeps its exact proportions at every speed. Boot is
## the 0.55x review rate (slow enough to read every pose in motion); S steps the cycle
## 0.55x review → 1.00x full match → 0.25x close review → 0.55x. The authored ticks are what the
## HUD and every measurement report, at any rate.
const PLAYBACK_REVIEW := 0.55
const PLAYBACK_FULL := 1.0
const PLAYBACK_CLOSE := 0.25
const PLAYBACK_RATES := [PLAYBACK_REVIEW, PLAYBACK_FULL, PLAYBACK_CLOSE]
const PLAYBACK_LABELS := ["review", "full match", "close review"]

## The preview actor's own speed only. Authored = boot separation at CONTACT (246.0 px mean)
## over one 132 BPM beat; measured = the least-squares slide-minimising speed over the four
## support intervals. Both land on 1.623 m/s in this art (per-interval 1.14 … 2.12 m/s), which
## is exactly why the manual option exists.
const AUTHORED_SPEED := 1.623
const MEASURED_SPEED := 1.623

const FIGHT_FOV := 30.0
## PART S: the owner's wider test framing — 4.56 m instead of the MATCH camera's 4.10 m. The lens is
## pulled back 11.2 %, so the fighter reads 10 % smaller across the frame (505 px -> 454 px) while
## the art scale, the hitboxes and the BOX timing all stay exactly as they are. `Arena3D` still
## builds the match at 4.10 m; this is the preview's experiment, and key C still shows long/ortho.
const FIGHT_DISTANCE := 4.56
const FIGHT_HEIGHT := 1.0
## Long lens: the same vertical framing at 16°, so the fighter keeps its screen height.
const LONG_FOV := 16.0
const LONG_DISTANCE := 8.6938
## Orthographic: `size` = the same visible height at the fight plane.
const ORTHO_SIZE := 2.4437

const WALK_WRAP_M := 3.0
## The ghost frame's depth behind the live one, in metres.
const GHOST_DEPTH := -0.004

## Pivots are MEASURED from each frame's own alpha channel (alpha ≥ 0.22, scissor 0.22): the
## centre column of the grounded shoe in the bottom 8 rows and that shoe's lowest row, which is
## the sole line. The contact and follow-through frames also put a mic-cord loop on the floor;
## the widest run in that band is the shoe, the thin one is the cord, so the cord can never
## become the anchor. Each entry carries its canvas scale (`px`), see PITCHER_PIXEL_SIZE.
##
## The last entry is the rest beat, and it names the follow-through's OWN texture on purpose:
## `_set_frame` compares the outgoing texture first, so the hold costs no texture swap, no anchor
## write and no ghost copy — it is the same drawing standing still for a beat. It is a timeline
## entry rather than a longer hold on box 4 so the authored 18 recovery ticks stay readable as
## their own number instead of being folded into a pause.
const FRAMES := [
	{"name": "box", "index": 0, "file": "box_01_knee_lift.png", "pivot": Vector2(424.0, 1406.0), "px": PITCHER_PIXEL_SIZE, "hold": SETTLE_TICKS * TICK, "walk": false},
	{"name": "box", "index": 0, "file": "box_01_knee_lift_lean50.png", "pivot": Vector2(424.0, 1406.0), "px": PITCHER_PIXEL_SIZE, "hold": SETTLE_TICKS * TICK, "walk": false},
	{"name": "box", "index": 0, "file": "box_01_knee_lift_lean100.png", "pivot": Vector2(424.0, 1406.0), "px": PITCHER_PIXEL_SIZE, "hold": SETTLE_TICKS * TICK, "walk": false},
	{"name": "box", "index": 1, "file": "box_02_stride_out.png", "pivot": Vector2(220.0, 1351.0), "px": PITCHER_PIXEL_SIZE, "hold": BOX_WINDUP_TICKS * TICK, "walk": false},
	{"name": "box", "index": 2, "file": "box_03_plant.png", "pivot": Vector2(218.5, 1356.0), "px": PITCHER_PIXEL_SIZE, "hold": BOX_WINDUP_TICKS * TICK, "walk": false},
	## The pre-contact beat, immediately after the plant and immediately before the palm contact.
	## Its label is `boxb` so the HUD can name the extra drawing without pretending it is one of
	## the five poses; its shadow pose is its own (see BOX_SHADOW).
	{"name": "boxb", "index": 2, "file": "box_03b_precontact.png", "pivot": Vector2(740.5, 743.0), "px": PRECONTACT_PIXEL_SIZE, "hold": BOX_PRECONTACT_TICKS * TICK, "walk": false},
	{"name": "box", "index": 3, "file": "box_04_contact.png", "pivot": Vector2(901.0, 898.0), "px": PIXEL_SIZE, "hold": BOX_ACTIVE_TICKS * TICK, "walk": false},
	{"name": "box", "index": 4, "file": "box_05_followthrough.png", "pivot": Vector2(912.0, 900.0), "px": PIXEL_SIZE, "hold": BOX_RECOVERY_TICKS * TICK, "walk": false},
	{"name": "rest", "index": 0, "file": "box_05_followthrough.png", "pivot": Vector2(912.0, 900.0), "px": PIXEL_SIZE, "hold": BOX_REST_SECONDS, "walk": false},
]

## ---- Contact shadow per pose (PART T) -------------------------------------------------------
## Measured by `tools/box_pose_measure.py` (which the headless check re-runs): the weight-bearing
## shoe's sole centre, in metres from the actor origin, and the width of that sole in metres.
##
## The honest headline: every drawing's PIVOT was already authored under the weight-bearing shoe,
## so these anchors sit within 1.5 cm of the origin. The transfer at tick 9 is therefore a small
## shift plus a change of stance width — not a large jump — and the two-tick fade is there to
## keep the darkest point under the shoe that is carrying the weight while the lead sole lands.
const BOX_SHADOW := [
	{"anchor_x": -0.001, "sole_w": 0.177},   # box_01 knee lift: the planted REAR foot
	{"anchor_x": 0.003, "sole_w": 0.163},    # box_02 stride out: rear foot still loaded
	{"anchor_x": 0.003, "sole_w": 0.179},    # box_03 plant: rear foot loaded, lead 9.0 cm up
	{"anchor_x": 0.001, "sole_w": 0.345},    # box_03b pre-contact: the lead sole lands (tick 7)
	{"anchor_x": 0.015, "sole_w": 0.348},    # box_04 contact: lead sole carries from tick 9
	{"anchor_x": 0.011, "sole_w": 0.354},    # box_05 follow-through: lead foot carries
]
## The tight dark core is a fraction of the sole and sits ON the sole; the faint wide layer is
## wider and softer underneath, so the shoe reads as planted instead of pasted onto the sand.
const SHADOW_CORE_SCALE := 1.45
const SHADOW_CORE_MIN_M := 0.26
const SHADOW_WIDE_SCALE := 2.60
const SHADOW_CORE_OPACITY := 0.72
const SHADOW_WIDE_OPACITY := 0.26
## The transfer at tick 9. Two authored ticks of crossfade (0 = the hard cut, which is what makes
## the shadow POP when the lead sole lands); the darkest point stays on the loaded shoe.
const SHADOW_TRANSFER_TICKS := 2

enum StageMode { BEACH, FLAT }
enum CameraMode { FIGHT, LONG, ORTHO }
enum ShadowMode { NONE, CAST, ELLIPSE }
enum Footwork { AUTHORED, MEASURED, MANUAL }
enum TintMode { UNSHADED, PRESET }

var arena: Arena3D = null
var camera: Camera3D = null
var actor: Node3D = null
var sprite: Sprite3D = null
var ghost: Sprite3D = null
var ellipse: MeshInstance3D = null
var hud = null
## The gym debug overlay. OFF at boot; `U` or the HUD's OVERLAY button toggles it. The same
## object is the only overlay in the scene, and the drill turns it off rather than building one.
var overlay = null
var overlay_on: bool = false
## The BOX practice drill (`?sprite=1&shot=night_painted&drill=1`). NULL in the review loop, so
## nothing about the existing preview boots differently.
var drill = null
var drill_on: bool = false
## PART X: the moveset preview. OFF at boot — the BOX sequence is the default, and every existing
## URL (`?sprite=1`, `&play=1`, `&drill=1`, `&overlay=1`) behaves exactly as it did.
var moves: Node = null
var move_on: bool = false
## Both mounted 2D walls live under this one node, so one visibility write gates the pair.
var speaker_walls: Node3D = null
## ON at boot: the owner asked to see the walls immediately on Night, Afternoon and Sunset.
var speaker_walls_on: bool = true
## The reserved DJ-deck footprint marker: OFF at boot, D gates it, and it draws a marker only
## (the footprint itself is deliberately empty).
var deck_footprint: Node3D = null
var deck_footprint_on: bool = false
## The playable sand floor and its mounds are gated separately from the painted backdrop (Q),
## so the two layers of the shoreline can be toggled and sampled independently.
var sand_on: bool = true

## Night-reframe handles, captured at build from the shared arena. `_apply_night_pass` swaps the
## backdrop quad, the sand material and the mound colour only while the preset is Night; every
## other preset gets these exact values back.
var _backdrop_node: MeshInstance3D = null
var _backdrop_mesh_base: Mesh = null
var _backdrop_pos_base: Vector3 = Vector3.ZERO
var _night_backdrop_mesh: QuadMesh = null
var _floor_node: MeshInstance3D = null
var _sand_base_material: Material = null
var _night_sand_material: ShaderMaterial = null
var _mound_material: StandardMaterial3D = null
var _mounds: Array[MeshInstance3D] = []
var _night_pass_on: bool = false

## Night composition mockup (key M, OFF at boot). `shot_frame` holds the PALM CONTACT frame:
## timeline index 6 = `box_04_contact.png`, authored tick 9. Index 5
## (`box_03b_precontact.png`, tick 7) is the new lead-sole-landing flash the owner asked for; the
## windup plant (`box_03_plant.png`, tick 5) still stands on the REAR foot with the lead sole
## ~0.09 m up, which is what the owner saw before this pass. Export override for the shot.
var night_mockup_on: bool = false
## The comparison profile. Exclusive with `night_mockup_on`: both draw a backdrop and only one can.
var night_painted_on: bool = false
## The lighting pass is on by default: it only ever draws inside `night_painted`, and N turns it
## off for an A/B on the same frame.
var night_fighter_light_on: bool = true
@export var shot_frame: int = 6
var night_mockup_root: Node3D = null
var night_mockup_plate: MeshInstance3D = null
var night_mockup_stack_left: PropLoader = null
var night_mockup_stack_right: PropLoader = null
var night_mockup_rack: PropLoader = null
var night_mockup_moon: DirectionalLight3D = null
var night_mockup_omnis: Array[OmniLight3D] = []
var night_mockup_contacts: Array[MeshInstance3D] = []
var _night_mockup_layout: Dictionary = {}
var _plate_placement: Dictionary = {}
var _env_base: Dictionary = {}

var stage_mode: StageMode = StageMode.BEACH
var booth_on: bool = false
var speakers_on: bool = false
var camera_mode: CameraMode = CameraMode.FIGHT
var shadow_mode: ShadowMode = ShadowMode.ELLIPSE
## NIGHT is the boot preset (PHASES[2]): the illustrated night backdrop is the one the owner
## asked to preview first, and the fight reads best on it. `cycle_light` then walks
## Night → Afternoon → Sunset → Night with the same `(mode + 1) % 3` arithmetic.
var light_mode: int = 2
var footwork: Footwork = Footwork.AUTHORED
var manual_speed: float = 1.62
var tint_mode: TintMode = TintMode.UNSHADED
var flip_p2: bool = false
var nearest_filter: bool = false
var paused: bool = false
## Boot is the 0.55x review rate: reading a 31-tick wind-up/contact/recovery at full match speed
## is a blur on a 60 Hz display, and this preview exists to judge the motion. S steps the cycle.
var ghost_on: bool = false
var ellipse_offset: float = 0.0
var ellipse_size: float = 0.45
var ellipse_opacity: float = 0.55

var tick: int = 0
var loop_seconds: float = 0.0
var root_x: float = 0.0

## Which timing variant is playing (PART T): "3222" (A) or "4212" (B) from the HUD, plus the
## `&box=4311` fallback. Only the holds change; the eight drawings never do.
var box_variant: String = BOX_VARIANT_DEFAULT
## Index into PLAYBACK_RATES: 0 = 0.55x review (boot), 1 = 1.00x match, 2 = 0.25x close.
var playback_index: int = 0
var shadow_transfer_ticks: int = SHADOW_TRANSFER_TICKS
## The authored tick each timeline entry starts on, rebuilt with the variant, so a stepped frame
## can name its own tick instead of resetting to 0.
var _start_ticks: PackedInt32Array = PackedInt32Array()
## The five drawings' authored tick range, `"0–2"`, for the HUD and the check.
var _tick_labels: PackedStringArray = PackedStringArray()
## Per-pose shadow positions, built once from BOX_SHADOW.
var shadow_core: MeshInstance3D = null
var shadow_wide: MeshInstance3D = null
var shadow_trail: MeshInstance3D = null

var _textures: Array[Texture2D] = []
## The Night-graded copies, index for index with `_textures`. Swapped in only while
## `night_fighter_light_active()`, so the delivery art is what every other state draws.
var _textures_night: Array[Texture2D] = []
var _durations: PackedFloat32Array = PackedFloat32Array()
var _walk_flags: PackedByteArray = PackedByteArray()
var _pivots: Array[Vector2] = []
## The canvas scale each frame's own pixels are drawn at (`PIXEL_SIZE` for the pack and walk
## panel, `PITCHER_PIXEL_SIZE` for the 1024×1536 pitcher set), one float per entry.
var _pixel_sizes: PackedFloat32Array = PackedFloat32Array()
var _labels: PackedStringArray = PackedStringArray()
## `file 1536×1024` per timeline entry, built once — the HUD reads the active frame's own file
## and the dimensions the texture actually loaded at, so a wrong or missing import is visible.
var _file_labels: PackedStringArray = PackedStringArray()
## `FRAMES 9/9 PNGs · …`, shown in the HUD panel and asserted by the headless check.
var _load_summary: String = ""
## Where the sprite NODE must sit for its authored foot pivot to land on the actor's origin,
## one Vector3 per entry, built once. The quad itself stays `centered` with a zero offset, so
## the anchoring uses the one documented placement instead of `offset`'s pixel corner maths —
## see `_anchor_for`.
var _anchors: Array[Vector3] = []
var _cursor: int = 0
var _frame_age: float = 0.0
var _shown_tick: int = -1
var _shown_label: String = ""
var _speed_now: float = 0.0
var _sheet_texture: ImageTexture = null
var _sheet_note: String = ""


func _ready() -> void:
	_build_timeline()
	_build_stage()
	_build_night_pass()
	_build_speaker_walls()
	_build_deck_footprint()
	_build_actor()
	_build_shadow()
	_build_camera()
	_build_night_mockup()
	_build_hud()
	_build_overlay()
	_build_moves()
	_set_frame(0, true)
	_apply_stage_mode()
	_apply_lighting()
	_apply_camera_mode()
	_apply_shadow_mode()
	_apply_presentation()
	if hud != null:
		hud.refresh()
	# `?sprite=1&shot=night_mockup` loads the approved shot directly: profile ON, BOX PLANT held,
	# HUD off. A desktop run or any other query boots the normal preview.
	match night_shot_kind(_web_search_query()):
		StageLayout.PROFILE_NIGHT_MOCKUP:
			shot_night_mockup()
		StageLayout.PROFILE_NIGHT_PAINTED:
			# `&play=1` plays the loop instead of holding the contact frame.
			if play_query(_web_search_query()):
				shot_night_painted_playing()
			else:
				shot_night_painted()
			# `&rate=0.25` on the same link boots the close-review rate (S reaches it live too, since
			# it is the third step of the cycle). It never re-times anything, so the settle can be read
			# frame by frame at 4× the clock.
			if close_rate_query(_web_search_query()):
				playback_index = 2
				_refresh_hud()
	# `&fighter_light=0` on the same URL holds the identical frame with the grade off, which is the
	# "before" half of the A/B. Nothing else changes with it.
	if fighter_light_query(_web_search_query()) == &"off":
		set_night_fighter_light(false)
	# `&box=4311` is the fallback timing's only door: A (3222) is the default and B (4212) is reached
	# from the HUD, so the fallback never joins the HUD cycle.
	var requested_box := box_variant_query(_web_search_query())
	if requested_box != "":
		set_box_variant(requested_box)
	# `&drill=1` swaps the loop for the practice drill on the same approved stage.
	if drill_query(_web_search_query()):
		start_drill()
	# `&overlay=1` is the reproducible capture door. It is parsed AFTER the drill switch, so a
	# drill link can never turn the overlay on.
	if GYM_OVERLAY_SCRIPT.overlay_query(_web_search_query()):
		set_overlay(true)
	# `&move=idle|walk|sway|hit|point|all` boots the showcase on the same approved stage. `&move=box`
	# (and anything else) leaves the default BOX preview exactly as it was.
	var requested_move := String(MOVE_SCRIPT.move_query(_web_search_query()))
	if MOVE_SCRIPT.wants_showcase(requested_move):
		set_move_mode(requested_move)


# ---------------------------------------------------------------- construction
## Reads the `preload`ed table — never a runtime path. A null or 0×0 texture is a hard
## `push_error` (a stripped pack shows up in the browser console instead of silently drawing an
## empty quad) and it is counted into `_load_summary`, which the HUD prints and the check reads.
func _build_timeline() -> void:
	var loaded_pngs := 0
	var missing: PackedStringArray = PackedStringArray()
	var seen: PackedStringArray = PackedStringArray()
	for spec in FRAMES:
		var file := String(spec["file"])
		var tex := FRAME_TEXTURES.get(file) as Texture2D
		var ok := tex != null and tex.get_width() > 0 and tex.get_height() > 0
		if not ok:
			push_error("SpriteStageTest: frame %s loaded no texture (null or 0×0)" % file)
			if not missing.has(file):
				missing.append(file)
			tex = PlaceholderTexture2D.new()
		if not seen.has(file):
			seen.append(file)
			if ok:
				loaded_pngs += 1
		_textures.append(tex)
		_textures_night.append(NIGHT_GRADE_TEXTURES.get(file, tex) as Texture2D)
		_durations.append(float(spec["hold"]))
		_walk_flags.append(1 if spec["walk"] else 0)
		_pivots.append(spec["pivot"])
		_pixel_sizes.append(float(spec["px"]))
		_labels.append("%s %d" % [spec["name"], int(spec["index"])])
		_file_labels.append("%s %d×%d" % [file, tex.get_width(), tex.get_height()])
		_anchors.append(_anchor_for(tex, spec["pivot"], float(spec["px"])))
	_rebuild_timing()
	_load_summary = "FRAMES %d/%d PNGs · %s" % [loaded_pngs, FRAME_TEXTURES.size(),
		"all imported" if missing.is_empty() else "MISSING %s" % ", ".join(missing)]


## How the picture is anchored, stated once. The quad is `centered`, so it spans ±size/2 around
## the node origin and texture pixel (u, v) sits at local
##   x = (u − w/2)·px_size,  y = (h/2 − v)·px_size
## (Godot's centred quad is unambiguous in both axes). Placing the node at the negative of that
## for the authored pivot puts the sole row exactly on the actor origin — y 0 on the sand.
##
## `px_size` is the frame's own canvas scale, because the pitcher set is drawn at 2.4× the
## pack's pixel height; the same formula then holds for every frame without touching the quad.
##
## This is deliberately NOT `offset = −pivot` with `centered = false`. That put the picture's
## TOP-LEFT corner on the pivot, which dropped the whole 1.54 m figure 2.45 m BELOW the sand
## plane; the opaque beach hid all of it and the only part left above ground was the empty
## 124 px margin under the sole. That is the invisible Feedback the Web preview showed, and no
## existing check could see it because every one of them measured points at y ≥ 0 instead of
## the quad. `tools/sprite_stage_check.gd` now derives the sole and crown from the node's own
## position, so the same mistake fails headlessly.
func _anchor_for(tex: Texture2D, pivot: Vector2, px_size: float) -> Vector3:
	var w := float(tex.get_width())
	var h := float(tex.get_height())
	return Vector3((w * 0.5 - pivot.x) * px_size, (pivot.y - h * 0.5) * px_size, 0.0)


## The shipped beach stage, built exactly as a match builds it (`Arena3D._ready`). Its own
## `_process` is then frozen: the match camera follows two fighters that do not exist here, and
## it would overwrite the test lens every frame.
func _build_stage() -> void:
	arena = Arena3D.new()
	arena.name = "Arena3D"
	arena.stage_props_enabled = false
	add_child(arena)
	arena.set_process(false)
	arena.set_booth_visible(booth_on)
	arena.set_speakers_visible(speakers_on)
	camera = arena.camera


## The 2D Jamaican sound-system walls (owner request, 2026-11-29). Two matched `Sprite3D`s of
## the delivered PNG stand behind the fighters, one per side of the fighting lane, seated flush
## on the sand and yawed slightly inward so the pair reads as a wall around the arena instead of
## a flat card facing the lens.
##
## Fixed in world space, NOT a billboard: the inward yaw is the only thing giving the pair depth,
## and a billboard would cancel it every frame. Alpha scissor at 0.22 matches the fighter, so the
## antialiased cabinet edges stay clean and the PNG's baked shadow does not print on the sand.
##
## Placement is derived from the art, never a hand-typed height: `wall_anchor_y` puts the MEASURED
## sole row (1337) exactly on y 0, and the drawn 1311 px figure gives the 2.85 m stack.
func _build_speaker_walls() -> void:
	speaker_walls = Node3D.new()
	speaker_walls.name = "SpeakerWalls"
	add_child(speaker_walls)
	for side in [-1.0, 1.0]:
		var wall := Sprite3D.new()
		wall.name = "SpeakerWallLeft" if side < 0.0 else "SpeakerWallRight"
		_style_wall(wall)
		wall.texture = TEX_SPEAKER_WALL
		speaker_walls.add_child(wall)
	_apply_wall_layout()
	_apply_speaker_walls()


## The Night pass moves the pair back and up (see `SPEAKER_WALL_*`); every other preset gets the
## placement this scene shipped with. Data first, then one write per wall, so the check can read
## the numbers the scene actually used.
func wall_layout() -> Dictionary:
	var night := light_mode == 2
	return {
		"height": SPEAKER_WALL_HEIGHT_M if night else SPEAKER_WALL_LEGACY_HEIGHT_M,
		"x": SPEAKER_WALL_X if night else SPEAKER_WALL_LEGACY_X,
		"z": SPEAKER_WALL_Z if night else SPEAKER_WALL_LEGACY_Z,
		"yaw_deg": SPEAKER_WALL_YAW_DEGREES,
	}


## One canvas scale for the wall art at the preset's own height: a replaced PNG cannot keep a
## stale metre-per-pixel, because this divides the measured figure into the scene's height.
func wall_pixel_size() -> float:
	return float(wall_layout()["height"]) / SPEAKER_WALL_FIGURE_PX


func _apply_wall_layout() -> void:
	if speaker_walls == null:
		return
	var layout := wall_layout()
	var px := wall_pixel_size()
	for wall in speaker_walls.get_children():
		var s := wall as Sprite3D
		if s == null:
			continue
		var side := -1.0 if s.name.ends_with("Left") else 1.0
		s.pixel_size = px
		s.position = Vector3(side * float(layout["x"]), wall_anchor_y(), float(layout["z"]))
		# +12° turns the left wall's face toward +X (inward); the right wall mirrors it.
		s.rotation.y = -side * deg_to_rad(float(layout["yaw_deg"]))


## Where a wall's node must sit for its drawn sole row to land on the sand. Same centred-quad
## maths as `_anchor_for`: texture row v sits at local y (h/2 − v)·px_size, so the node goes at
## the negative of that for the sole row.
func wall_anchor_y() -> float:
	return (SPEAKER_WALL_SOLE_ROW - float(TEX_SPEAKER_WALL.get_height()) * 0.5) \
		* wall_pixel_size()


func _style_wall(wall: Sprite3D) -> void:
	wall.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	wall.shaded = false
	wall.double_sided = true
	wall.transparent = true
	wall.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	wall.alpha_scissor_threshold = 0.22
	wall.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	wall.centered = true
	wall.offset = Vector2.ZERO
	wall.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build_actor() -> void:
	actor = Node3D.new()
	actor.name = "SpriteActor"
	add_child(actor)

	ghost = Sprite3D.new()
	ghost.name = "GhostFrame"
	_style_sprite(ghost)
	ghost.modulate = Color(1, 1, 1, 0.3)
	ghost.visible = false
	ghost.position = Vector3(0.0, 0.0, -0.004)
	actor.add_child(ghost)

	sprite = Sprite3D.new()
	sprite.name = "Feedback"
	_style_sprite(sprite)
	actor.add_child(sprite)


func _style_sprite(s: Sprite3D) -> void:
	s.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	s.shaded = false
	s.double_sided = true
	s.transparent = true
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = 0.22
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	# Centred quad + zero pixel offset: the only placement that then exists is the node position,
	# which `_anchor_for` derives from the frame's own pivot. Nothing here depends on how a
	# `centered = false` quad's corner is offset in pixels, which is where the invisible sprite
	# came from.
	s.centered = true
	s.offset = Vector2.ZERO
	s.pixel_size = PIXEL_SIZE
	s.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## The contact shadow is three quads on the sand (PART T), all the same `contact_shadow` shader
## the arena's fighter shadows use:
##   * `shadow_core` — the darkest, tightest ellipse, centred on the weight-bearing sole;
##   * `ellipse`     — the faint wide layer underneath it (the legacy slider still owns its size
##                     and opacity, so the old controls keep meaning something);
##   * `shadow_trail`— only during the two-tick transfer at tick 9, where it keeps a last bit of
##                     darkness under the REAR foot while the lead sole takes the load.
func _build_shadow() -> void:
	shadow_core = _make_shadow_quad("TestShadowCore", SHADOW_CORE_OPACITY, 0.86)
	shadow_trail = _make_shadow_quad("TestShadowTrail", 0.0, 0.95)
	ellipse = _make_shadow_quad("TestContactEllipse", ellipse_opacity, 0.65)
	_apply_ellipse()


func _make_shadow_quad(node_name: String, opacity: float, softness: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	mi.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/contact_shadow.gdshader")
	mat.set_shader_parameter("opacity", opacity)
	mat.set_shader_parameter("softness", softness)
	mi.material_override = mat
	mi.rotation.x = -PI * 0.5
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mi)
	return mi


func _build_camera() -> void:
	if camera == null:
		camera = Camera3D.new()
		camera.name = "StageCamera"
		camera.far = 90.0
		add_child(camera)
	camera.current = true
	camera.fov = FIGHT_FOV
	camera.near = 0.05
	camera.far = 90.0
	camera.h_offset = 0.0
	camera.v_offset = 0.0
	camera.position = Vector3(0.0, FIGHT_HEIGHT, FIGHT_DISTANCE)
	camera.rotation = Vector3.ZERO


func _build_hud() -> void:
	hud = HUD_SCRIPT.new()
	hud.name = "PreviewHud"
	hud.stage = self
	# The VU preview draws the scene's OWN preload, so the HUD and the check cannot disagree
	# about which texture the delivered file became.
	hud.vu_texture = TEX_LED_VU
	add_child(hud)


## The gym overlay is its own CanvasLayer at 7 (under the HUD at 8). Building it does not draw
## anything: `set_on(false)` is the boot state, so the previous build's frame is unchanged.
func _build_overlay() -> void:
	overlay = GYM_OVERLAY_SCRIPT.new()
	overlay.name = "GymOverlay"
	overlay.stage = self
	add_child(overlay)
	overlay.set_on(false)


## The Move Showcase actor. Built once and hidden, so switching it on is a visibility write, not
## a scene rebuild: no texture is loaded and nothing is allocated after boot.
func _build_moves() -> void:
	moves = MOVE_SCRIPT.new()
	moves.name = "MoveShowcase"
	moves.stage = self
	add_child(moves)
	moves.call("set_night", night_fighter_light_active())


## M (or the HUD's MOVES button) toggles between the approved BOX and the move preview.
func toggle_moves() -> void:
	set_move_mode("" if move_on else "all")


## PART XI: straight into (or out of) the baked 2.5D set, from the HUD's BAKED button or `&move=baked`.
func toggle_baked() -> void:
	if move_on and String(move_state().get("move", "")) == "baked":
		set_move_mode("")
	else:
		set_move_mode("baked")


## `name` is one of the showcase moves (`idle`, `walk`, `sway`, `hit`, `point`, `all`); an empty
## name turns the showcase off and gives the stage back to the BOX loop untouched.
func set_move_mode(name: String) -> void:
	var on := name != "" and MOVE_SCRIPT.is_move(name)
	move_on = on
	if moves != null:
		moves.call("set_active", on)
		if on:
			moves.call("set_move", name)
	# The BOX actor, its ghost and its three shadow quads are hidden while the move actor draws:
	# same plane, same camera, so leaving them on would stack two Feedbacks on one spot.
	if actor != null:
		actor.visible = not on
	if ghost != null:
		ghost.visible = (not on) and ghost_on
	if shadow_core != null:
		shadow_core.visible = not on
	if shadow_trail != null:
		shadow_trail.visible = false
	if ellipse != null:
		ellipse.visible = not on
	if not on:
		_apply_ellipse()
		_apply_contact_shadow()
	_refresh_hud()


## What the showcase is drawing, for the HUD and the headless check.
func move_state() -> Dictionary:
	if moves == null:
		return {}
	return moves.call("state")


## Sets the move and switches the showcase on in one call (URL boot, buttons, checks).
func show_move(name: String) -> void:
	set_move_mode(name)


# ---------------------------------------------------------------- gym overlay
## U / the HUD button. The drill is not a review view, so it refuses the overlay entirely.
func toggle_overlay() -> void:
	set_overlay(not overlay_on)


func set_overlay(value: bool) -> void:
	# The drill is a real-combat view, so it refuses the review overlay — unless its own
	# `?rects=1` proposal mode is on, where the overlay is the only way to see the measured
	# HURT/palm rects. With the proposals off this is the da93fcc refusal, unchanged.
	if drill_on and not (drill != null and bool(drill.get("rects_on"))):
		value = false
	overlay_on = value
	if overlay != null:
		overlay.drill_mode = drill_on
		overlay.set_on(value)
	if hud != null:
		hud.refresh()


## One layer at a time: bounds, feet, rear_heel, soles, pose_hud. Called by the HUD's touch
## buttons; re-enabling the rear-heel layer re-locks the line on the pose on screen.
func toggle_overlay_layer(id: String) -> void:
	if overlay == null:
		return
	var layers: Dictionary = overlay.layer_state()
	if not layers.has(id):
		return
	overlay.set_overlay_layer(id, not bool(layers[id]))
	if hud != null:
		hud.refresh()


func overlay_state() -> Dictionary:
	if overlay == null:
		return {}
	return overlay.probe()


# ---------------------------------------------------------------- playback
func _process(delta: float) -> void:
	if paused:
		return
	# The showcase owns its own clock. The BOX timeline is frozen (not advanced, not reset) while
	# a move plays, so switching back resumes the exact hold the owner left.
	if move_on:
		_refresh_hud_throttled()
		return
	var dt := delta * playback_rate()
	_frame_age += dt

	var guard := 0
	while _frame_age >= _durations[_cursor]:
		_frame_age -= _durations[_cursor]
		_cursor = (_cursor + 1) % _durations.size()
		guard += 1
		if _cursor == 0:
			root_x = 0.0
		_set_frame(_cursor, false)
		if guard > 8:
			break

	# The preview actor's own displacement — never BaseFighter's. Only walk frames travel.
	_speed_now = _current_speed()
	if _speed_now != 0.0 and _walk_flags[_cursor] == 1:
		root_x += _speed_now * dt
		if absf(root_x) > WALK_WRAP_M:
			root_x = -WALK_WRAP_M      # cut, not a slide: the loop restarts from the left
	actor.position.x = root_x
	if camera != null:
		camera.position.x = root_x
	# The readout is the AUTHORED tick, derived from the timeline position, not a wall-clock
	# accumulation: at 0.25x the loop takes four times as long but still reports ticks 0…30, and
	# the contact shadow's handover at tick 9 lands on the same drawing at every rate.
	tick = int(floor(authored_tick()))
	_apply_contact_shadow()
	_refresh_hud_throttled()


## The frame swap is the only work a new frame costs: one texture reference, one float, one
## anchor and the outgoing frame handed to the ghost. No allocation.
func _set_frame(index: int, force: bool) -> void:
	if sprite == null:
		return
	# The Night grade is a texture swap, not a material: the same quad, the same anchor and the
	# same pixel scale, only the graded copy of the drawing instead of the delivery PNG.
	var tex := _textures[index]
	if night_fighter_light_active() and _textures_night.size() == _textures.size():
		tex = _textures_night[index]
	if not force and sprite.texture == tex:
		_shown_label = _labels[index]
		return
	var anchor := _anchors[index]
	var px_size := _pixel_sizes[index]
	if ghost != null and sprite.texture != null:
		# The ghost keeps the OUTGOING frame's own scale and placement: frames no longer share
		# one pixel_size, so copying only the texture would draw the old picture at the new
		# frame's scale.
		ghost.texture = sprite.texture
		ghost.pixel_size = sprite.pixel_size
		ghost.position = Vector3(sprite.position.x, sprite.position.y, GHOST_DEPTH)
	sprite.texture = tex
	sprite.pixel_size = px_size
	sprite.position = anchor
	_shown_label = _labels[index]


## The authored tick table for the CURRENT variant. Only the holds change: the eight drawings,
## their order, the 9-tick startup total, contact on tick 9, 4 active and 18 recovery are all
## fixed, which is the whole point of comparing the variants.
func _rebuild_timing() -> void:
	var split: Array = BOX_VARIANTS[box_variant]["split"]
	# PART U: the knee-lift beat holds three drawings — the delivery pose, 50 % of the measured lean
	# and the full lean — inside the variant's OWN knee tick count. A · 3222 spends one tick on each;
	# B/F's extra load tick lands on the settled lean, the pose that longer hold exists to show.
	# The stride, the plant, the pre-contact flash, contact on tick 9 and 4 / 18 are the variant's
	# other three numbers, so the variants still differ only in where the load sits.
	var knee_ticks: int = int(split[0])
	var ticks := PackedInt32Array([SETTLE_TICKS, SETTLE_TICKS, knee_ticks - 2 * SETTLE_TICKS,
		int(split[1]), int(split[2]), int(split[3]), BOX_ACTIVE_TICKS, BOX_RECOVERY_TICKS, 0])
	_start_ticks = PackedInt32Array()
	_tick_labels = PackedStringArray()
	var at := 0
	for i in 8:
		_durations[i] = float(ticks[i]) * TICK
		_start_ticks.append(at)
		_tick_labels.append("%d–%d" % [at, at + ticks[i] - 1])
		at += ticks[i]
	# The rest beat is not an authored tick: it is the half-beat hold on the follow-through.
	_durations[8] = BOX_REST_SECONDS
	_start_ticks.append(at)
	_tick_labels.append("rest")
	loop_seconds = 0.0
	for d in _durations:
		loop_seconds += d


## One of "3222" / "4212" / "4311": rewrites the holds, keeps the cursor time inside the loop, and
## redraws the shadow for the drawing that is now on screen.
func set_box_variant(name: String) -> void:
	if not BOX_VARIANTS.has(name):
		return
	box_variant = name
	_rebuild_timing()
	_cursor = mini(_cursor, 7)
	_frame_age = 0.0
	tick = _start_ticks[_cursor]
	_set_frame(_cursor, true)
	_refresh_hud()


## The HUD's timing control: A ↔ B only. The 4311 fallback is reachable by URL and never here.
func cycle_box_variant() -> void:
	set_box_variant(BOX_VARIANT_B if box_variant == BOX_VARIANT_A else BOX_VARIANT_A)


## The per-pose shadow table, so the headless check measures the SAME data the scene draws.
func shadow_anchors() -> Array:
	return BOX_SHADOW


## The eight approved drawings, as the drill reads them: the texture that is actually drawn
## (the graded copy while the Night grade is on), its authored anchor and canvas scale, the
## five-pose shadow index it belongs to, and the authored tick its hold starts on. One table
## handed over at build, so the drill cannot place the art differently from the review loop.
func box_drill_drawings() -> Array:
	var out: Array = []
	var night := night_fighter_light_active() and _textures_night.size() == _textures.size()
	for i in mini(8, _textures.size()):
		out.append({
			"index": i,
			"texture": _textures_night[i] if night else _textures[i],
			"anchor": _anchors[i],
			"px": _pixel_sizes[i],
			"pose": _pose_index_for_entry(i),
			"start": _start_ticks[i] if i < _start_ticks.size() else 0,
		})
	return out


## The six-pose shadow index for a timeline entry: the knee beat's three settle drawings are
## all the knee-lift pose, and the rest beat stands on the follow-through.
func _pose_index_for_entry(index: int) -> int:
	match index:
		0, 1, 2:
			return 0
		3:
			return 1
		4:
			return 2
		5:
			return 3
		6:
			return 4
		7, 8:
			return 5
	return clampi(index, 0, 5)


func box_variant_label() -> String:
	return String(BOX_VARIANTS[box_variant]["label"])


## Which DRAWN chain the review loop is showing, named separately from the timing variant.
## The preview plays the five-pose pitcher set; its knee beat holds three drawings (the
## delivery pose and two settle steps), so eight drawings cover the six poses plus the rest.
func art_chain_label() -> String:
	return "pitcher 5-pose / 8-drawing set (this loop)"


## The animated chain a match's K actually plays. Same timing, different drawings: the
## backhand windup, the foot-off-ground upload and the follow-through.
func match_chain_label() -> String:
	return "12_backhand_windup / foot-off upload / 14_followthrough"


func box_startup_ticks() -> int:
	return _start_ticks[6] if _start_ticks.size() >= 7 else 9


func box_tick_label() -> String:
	if _tick_labels.is_empty():
		return ""
	return _tick_labels[clampi(_cursor, 0, _tick_labels.size() - 1)]


func _refresh_hud_throttled() -> void:
	if hud == null:
		return
	# One string rebuild per displayed tick sample, never per frame: the tick readout is
	# sampled at ~10 Hz and the frame label changes at most 10 times per loop.
	if tick == _shown_tick or tick % 6 != 0:
		return
	_shown_tick = tick
	hud.refresh_status(_status_line())


## The active frame's own filename and the size its texture actually loaded at sit next to the
## animation name, so the preview HUD answers "which file is on screen, and did it import?"
## without opening a console.
func _status_line() -> String:
	var speed := _current_speed()
	var profile_note := ""
	if night_mockup_on:
		profile_note = " · night_mockup"
	elif night_painted_on:
		profile_note = " · night_painted · fighter light %s" % ["on" if night_fighter_light_on else "off"]
	return "%s · %s · tick %d · %s · %s · %s · speed %.2f m/s · loop %.2f s%s%s" % [
		_shown_label, _file_labels[_cursor], tick, _camera_label(), _shadow_label(),
		_rate_label(), speed, loop_seconds, " · PAUSED" if paused else "", profile_note,
	]


## The variant line the HUD prints under the rate: which timing is playing and which authored
## tick range the drawing on screen occupies.
func variant_line() -> String:
	return "TIMING %s · drawing %s · startup %d ticks" % [box_variant_label(),
		box_tick_label(), box_startup_ticks()]


## The multiplier `_process` applies to its clock, and the name the HUD prints for it. The
## authored holds are never re-timed: 9 / 4 / 18 holds at any rate.
func playback_rate() -> float:
	return float(PLAYBACK_RATES[clampi(playback_index, 0, PLAYBACK_RATES.size() - 1)])


func _rate_label() -> String:
	return "%0.2f× %s" % [playback_rate(),
		String(PLAYBACK_LABELS[clampi(playback_index, 0, PLAYBACK_LABELS.size() - 1)])]


func _current_speed() -> float:
	match footwork:
		Footwork.MEASURED:
			return MEASURED_SPEED
		Footwork.MANUAL:
			return manual_speed
		_:
			return AUTHORED_SPEED


# ---------------------------------------------------------------- controls
func toggle_stage() -> void:
	stage_mode = StageMode.FLAT if stage_mode == StageMode.BEACH else StageMode.BEACH
	_apply_stage_mode()
	_refresh_hud()


func toggle_booth() -> void:
	booth_on = not booth_on
	if arena != null:
		arena.set_booth_visible(booth_on)
	_refresh_hud()


func toggle_speakers() -> void:
	speakers_on = not speakers_on
	if arena != null:
		arena.set_speakers_visible(speakers_on)
	_refresh_hud()


## R. The mounted 2D walls are one gate: both walls and their node go invisible together.
func toggle_speaker_walls() -> void:
	speaker_walls_on = not speaker_walls_on
	_apply_speaker_walls()
	_refresh_hud()


func _apply_speaker_walls() -> void:
	_apply_wall_layout()
	if speaker_walls != null:
		# The mockup profile draws the delivered 3D towers instead and the painted comparison draws
		# them in the painting itself; in both the 2D stand-ins step aside.
		speaker_walls.visible = speaker_walls_on and not night_mockup_on \
			and not night_painted_active()


## True when the gate draws the mounted 2D walls (the headless check reads this).
func speaker_walls_visible() -> bool:
	return speaker_walls != null and speaker_walls.visible


## The delivered textures this scene owns, so the headless check reads the SAME preloads the
## scene draws instead of re-loading by path — a check on a different object proves nothing.
func speaker_wall_texture() -> Texture2D:
	return TEX_SPEAKER_WALL


func led_vu_texture() -> Texture2D:
	return TEX_LED_VU


func cycle_camera() -> void:
	camera_mode = ((int(camera_mode) + 1) % 3) as CameraMode
	_apply_camera_mode()
	_refresh_hud()


func cycle_shadow() -> void:
	shadow_mode = ((int(shadow_mode) + 1) % 3) as ShadowMode
	_apply_shadow_mode()
	_refresh_hud()


## Boot is NIGHT (light_mode 2), so L walks Night → Afternoon → Sunset → Night.
func cycle_light() -> void:
	light_mode = (light_mode + 1) % 3
	_apply_lighting()
	_refresh_hud()


func cycle_footwork() -> void:
	footwork = ((int(footwork) + 1) % 3) as Footwork
	_refresh_hud()


func set_manual_speed(value: float) -> void:
	manual_speed = value
	footwork = Footwork.MANUAL
	_refresh_hud()


func cycle_tint() -> void:
	tint_mode = TintMode.PRESET if tint_mode == TintMode.UNSHADED else TintMode.UNSHADED
	_apply_presentation()
	_refresh_hud()


func toggle_flip() -> void:
	flip_p2 = not flip_p2
	if sprite != null:
		sprite.flip_h = flip_p2
	if ghost != null:
		ghost.flip_h = flip_p2
	_refresh_hud()


func toggle_filter() -> void:
	nearest_filter = not nearest_filter
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST if nearest_filter \
		else BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	if ghost != null:
		ghost.texture_filter = sprite.texture_filter
	_refresh_hud()


func toggle_pause() -> void:
	paused = not paused
	_refresh_hud()


## 0.55x review → 1.00x full match → 0.25x close review → 0.55x. One clock multiplier, nothing
## else: the authored 9 / 4 / 18 tick BOX keeps its exact proportions at every rate.
func cycle_playback() -> void:
	playback_index = (clampi(playback_index, 0, PLAYBACK_RATES.size() - 1) + 1) % PLAYBACK_RATES.size()
	_refresh_hud()


func toggle_speed() -> void:
	cycle_playback()


## Pick a rate by value (0.25 / 0.55 / 1.0); anything else is ignored.
func set_playback_rate(rate: float) -> void:
	for i in PLAYBACK_RATES.size():
		if is_equal_approx(float(PLAYBACK_RATES[i]), rate):
			playback_index = i
			_refresh_hud()
			return


## PREV / NEXT: pause, then step exactly ONE DRAWING, and name that drawing's authored tick
## range in the HUD. The rest beat re-uses the follow-through's texture, so stepping onto it
## would look like pressing the same button twice — the step ignores it and walks the five
## drawings only.
func step_frame(direction: int) -> void:
	paused = true
	var drawing := clampi(_cursor, 0, 6)
	_cursor = posmod(drawing + direction, 7)
	_frame_age = 0.0
	tick = _start_ticks[_cursor]
	_set_frame(_cursor, false)
	_shown_tick = -1
	_refresh_hud()
	if hud != null:
		hud.refresh_status(_status_line())


## O — collapse/restore the HUD so the stage can be captured without a panel over it. The
## preview's own state (playback, gates, camera) is untouched; only the HUD is drawn or not.
func toggle_hud() -> void:
	if hud != null:
		hud.toggle_hud()


func toggle_ghost() -> void:
	ghost_on = not ghost_on
	if ghost != null:
		ghost.visible = ghost_on
	_refresh_hud()


func set_ellipse_offset(value: float) -> void:
	ellipse_offset = value
	_apply_ellipse()
	_refresh_hud()


func set_ellipse_size(value: float) -> void:
	ellipse_size = value
	_apply_ellipse()


func set_ellipse_opacity(value: float) -> void:
	ellipse_opacity = value
	_apply_ellipse()


## On demand only (never in the playback path): compose a PNG strip of every frame in the
## loop, show it in the preview and write it to `user://`. On the Web build `user://` is the
## browser's IndexedDB-backed virtual filesystem — the strip always shows, but the file is not
## a downloads-folder file, so the preview path is the reliable one there.
func capture_sheet() -> void:
	var cell_h := 160
	var gap := 4
	var cells: Array[Image] = []
	var width := 0
	for i in _textures.size():
		# `get_image()` hands back the texture's OWN image; resizing it in place would shrink
		# every later alpha measurement of that drawing (the overlay measured 107x160 instead
		# of 1024x1536 after a contact sheet). The sheet works on a copy.
		var img := _textures[i].get_image()
		if img == null or img.is_empty():
			continue
		img = img.duplicate()
		var scale := float(cell_h) / float(img.get_height())
		var w := maxi(int(round(float(img.get_width()) * scale)), 1)
		img.resize(w, cell_h, Image.INTERPOLATE_NEAREST)
		cells.append(img)
		width += w + gap
	if cells.is_empty():
		_sheet_note = "CAPTURE FAILED · no frame images"
		_refresh_hud()
		return
	width += gap
	var strip := Image.create(width, cell_h + 2 * gap, false, Image.FORMAT_RGBA8)
	strip.fill(Color(0.07, 0.06, 0.09, 1.0))
	var x := gap
	for img in cells:
		strip.blit_rect(img, Rect2i(Vector2i.ZERO, img.get_size()), Vector2i(x, gap))
		x += img.get_width() + gap
	_sheet_texture = ImageTexture.create_from_image(strip)
	var err := strip.save_png("user://sprite_stage_contact.png")
	_sheet_note = "CONTACT SHEET · %d frames · %d×%d px · user://sprite_stage_contact.png (%s)" % [
		cells.size(), strip.get_width(), strip.get_height(), "ok" if err == OK else "error %d" % err,
	]
	if hud != null:
		hud.show_sheet(_sheet_texture, _sheet_note)
	_refresh_hud()


# ---------------------------------------------------------------- apply
func _apply_stage_mode() -> void:
	if arena == null:
		return
	if stage_mode == StageMode.BEACH:
		arena.apply_phase(light_mode)     # a phase re-textures the illustrated quad
	_apply_backdrop()
	_apply_sand()
	_apply_night_pass()
	# The painted profile is beach + Night only, so leaving the beach also removes the grade.
	_apply_presentation()


func _apply_lighting() -> void:
	if arena == null:
		return
	arena.apply_phase(light_mode)
	_apply_backdrop()
	_apply_sand()
	_apply_night_pass()
	_apply_presentation()


## One variable: the illustrated quad (and with it the painted sky) on or off. Flat keeps the
## sand, the lights and the booth/speaker gates, so only the backdrop changes.
func _apply_backdrop() -> void:
	if arena == null:
		return
	var beach := stage_mode == StageMode.BEACH
	var sky := arena.get_node_or_null("SkyBackdrop")
	if sky is Node3D:
		(sky as Node3D).visible = beach
	if beach:
		return
	if arena.world_env != null and arena.world_env.environment != null:
		var env := arena.world_env.environment
		env.background_mode = Environment.BG_COLOR
		env.background_color = Color(0.36, 0.36, 0.38)


## Unshaded = the art exactly as authored. Tint = the preset's key and ambient folded into a
## modulate (normalised so the brightest channel stays at 1.0), which keeps the reading stable
## where a shaded billboard's normal would not exist.
func _apply_presentation() -> void:
	if sprite == null:
		return
	var tint := _presentation_tint()
	sprite.modulate = tint
	ghost.modulate = Color(tint.r, tint.g, tint.b, 0.3)
	_apply_night_fighter_light()


## The one colour the sprite is asked to wear: white for "the art as authored", otherwise the
## preset's key and ambient folded together and normalised so the brightest channel stays at 1.0.
func _presentation_tint() -> Color:
	if tint_mode == TintMode.UNSHADED:
		return Color.WHITE
	var key := Color.WHITE
	var ambient := Color(0.5, 0.5, 0.5)
	if arena != null and arena.sun != null:
		key = arena.sun.light_color
	var tint := Color(
		key.r * 0.62 + ambient.r * 0.38,
		key.g * 0.62 + ambient.g * 0.38,
		key.b * 0.62 + ambient.b * 0.38, 1.0)
	var peak := maxf(tint.r, maxf(tint.g, tint.b))
	if peak > 0.001:
		tint = Color(tint.r / peak, tint.g / peak, tint.b / peak, 1.0)
	return tint


func _apply_camera_mode() -> void:
	if camera == null:
		return
	match camera_mode:
		CameraMode.LONG:
			camera.projection = Camera3D.PROJECTION_PERSPECTIVE
			camera.fov = LONG_FOV
			camera.position = Vector3(root_x, FIGHT_HEIGHT, LONG_DISTANCE)
		CameraMode.ORTHO:
			camera.projection = Camera3D.PROJECTION_ORTHOGONAL
			camera.size = ORTHO_SIZE
			camera.position = Vector3(root_x, FIGHT_HEIGHT, FIGHT_DISTANCE)
		_:
			camera.projection = Camera3D.PROJECTION_PERSPECTIVE
			camera.fov = FIGHT_FOV
			camera.position = Vector3(root_x, FIGHT_HEIGHT, FIGHT_DISTANCE)
	camera.rotation = Vector3.ZERO


func _apply_shadow_mode() -> void:
	if sprite != null:
		sprite.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON \
			if shadow_mode == ShadowMode.CAST else GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ellipse_on := shadow_mode == ShadowMode.ELLIPSE
	if ellipse != null:
		ellipse.visible = ellipse_on
	if shadow_core != null:
		shadow_core.visible = ellipse_on
	if shadow_trail != null:
		shadow_trail.visible = ellipse_on
	_apply_contact_shadow()


func _apply_ellipse() -> void:
	if ellipse == null:
		return
	if move_on:
		ellipse.visible = false
		return
	var night := light_mode == 2
	ellipse.scale = Vector3(ellipse_size * 2.0, ellipse_size * 2.0 * 0.42, 1.0)
	ellipse.position = Vector3(root_x + ellipse_offset, 0.006,
		NIGHT_ELLIPSE_Z if night else LEGACY_ELLIPSE_Z)
	var mat := ellipse.material_override as ShaderMaterial
	if mat != null:
		# The slider stays the contract: Night only gains the contact, it never replaces the
		# user's opacity with a fixed number.
		mat.set_shader_parameter("shadow_colour", NIGHT_ELLIPSE_COLOUR if night else Color(0.05, 0.04, 0.07, 1.0))
		mat.set_shader_parameter("softness", NIGHT_ELLIPSE_SOFTNESS if night else 0.65)
		mat.set_shader_parameter("opacity", clampf(ellipse_opacity * (NIGHT_ELLIPSE_GAIN if night else 1.0), 0.0, 1.0))
	_apply_contact_shadow()


## ---------------------------------------------------------------------------------------------
## Contact shadow, per pose (PART T)
## ---------------------------------------------------------------------------------------------
## The authored tick the clock is actually showing, independent of the playback rate: 0.25x takes
## four times as long to reach tick 9 but still reaches tick 9. This is what the shadow transfer
## is keyed on, so slowing the loop down never moves the handover.
func authored_tick() -> float:
	if _durations.is_empty() or _start_ticks.size() < 9:
		return 0.0
	if _cursor >= 8:
		return float(_start_ticks[8])
	var hold := maxf(float(_durations[_cursor]), 0.0001)
	var span := float(_start_ticks[_cursor + 1] - _start_ticks[_cursor])
	return float(_start_ticks[_cursor]) + clampf(_frame_age / hold, 0.0, 1.0) * span


## Where the shadow is drawn: the load-bearing sole of the drawing on screen, moved to the lead
## sole across the two ticks after contact when the fade is on (0 = the hard cut).
## The five-pose index (the shadow table, the measurements) for a timeline entry: the knee beat's
## three drawings are all the knee-lift pose, and the rest beat stands on the follow-through.
func _pose_index() -> int:
	match _cursor:
		0, 1, 2:
			return 0
		3:
			return 1
		4:
			return 2
		5:
			return 3
		6:
			return 4
		7, 8:
			return 5
	return clampi(_cursor, 0, 5)


func shadow_state() -> Dictionary:
	var pose := _pose_index()
	var here: Dictionary = BOX_SHADOW[pose]
	var x := float(here["anchor_x"])
	var w := float(here["sole_w"])
	var at := authored_tick()
	var transfer := float(shadow_transfer_ticks)
	var t := 0.0
	var trail_x := 0.0
	var trail_alpha := 0.0
	if transfer > 0.0 and at >= 9.0 and at < 9.0 + transfer:
		# From the PRE-CONTACT pose (index 3, the drawing on screen just before contact) to the
		# contact pose (index 4): the handover still happens on the authored tick 9.
		t = smoothstep(0.0, transfer, at - 9.0)
		x = lerpf(float(BOX_SHADOW[3]["anchor_x"]), float(BOX_SHADOW[4]["anchor_x"]), t)
		w = lerpf(float(BOX_SHADOW[3]["sole_w"]), float(BOX_SHADOW[4]["sole_w"]), t)
		trail_x = float(BOX_SHADOW[3]["anchor_x"])
		trail_alpha = (1.0 - t) * SHADOW_CORE_OPACITY
	return {
		"anchor_x": x, "sole_w": w, "tick": at, "pose": pose,
		"transfer": t, "trail_x": trail_x, "trail_alpha": trail_alpha,
	}


func _apply_contact_shadow() -> void:
	if shadow_core == null:
		return
	if move_on:
		return
	var night := light_mode == 2
	var z := NIGHT_ELLIPSE_Z if night else LEGACY_ELLIPSE_Z
	var state := shadow_state()
	var w := float(state["sole_w"])
	var core_len := maxf(w * SHADOW_CORE_SCALE, SHADOW_CORE_MIN_M)
	var wide_len := w * SHADOW_WIDE_SCALE
	shadow_core.scale = Vector3(core_len * 0.5, core_len * 0.5 * 0.46, 1.0)
	shadow_core.position = Vector3(root_x + float(state["anchor_x"]), 0.008, z)
	# The wide layer underneath keeps the slider's own size on every preset EXCEPT Night, where it
	# is derived from the same measured sole so the pair reads as one contact shadow.
	if night and shadow_mode == ShadowMode.ELLIPSE:
		ellipse.scale = Vector3(wide_len * 0.5, wide_len * 0.5 * 0.42, 1.0)
		ellipse.position = Vector3(root_x + float(state["anchor_x"]), 0.005, z)
	var trail := shadow_trail
	if trail != null:
		var alpha := float(state["trail_alpha"])
		trail.visible = shadow_mode == ShadowMode.ELLIPSE and alpha > 0.001
		trail.scale = Vector3(core_len * 0.5, core_len * 0.5 * 0.46, 1.0)
		trail.position = Vector3(root_x + float(state["trail_x"]), 0.007, z)
		var tm := trail.material_override as ShaderMaterial
		if tm != null:
			tm.set_shader_parameter("opacity", alpha)
			tm.set_shader_parameter("shadow_colour", NIGHT_ELLIPSE_COLOUR if night else Color(0.05, 0.04, 0.07, 1.0))



func _refresh_hud() -> void:
	if hud != null:
		hud.refresh()
		hud.refresh_status(_status_line())


## ---------------------------------------------------------------------------------------------
## Night stage pass (2026-11-29)
## ---------------------------------------------------------------------------------------------
## Captures the shared arena's own handles ONCE, then builds the Night-only replacements: a
## backdrop quad sized to the fight camera's visible window at z −15, and the warm grain sand
## material. Nothing is written to the arena's shared resources here, so this is reversible and
## Afternoon/Sunset cannot inherit any of it.
func _build_night_pass() -> void:
	_backdrop_node = arena.get_node_or_null("SkyBackdrop") as MeshInstance3D
	if _backdrop_node != null:
		_backdrop_mesh_base = _backdrop_node.mesh
		_backdrop_pos_base = _backdrop_node.position
		_night_backdrop_mesh = QuadMesh.new()
		_night_backdrop_mesh.size = Vector2(night_backdrop_width(), night_backdrop_height())
	_floor_node = arena.get_node_or_null("SandFloor") as MeshInstance3D
	if _floor_node != null:
		_sand_base_material = _floor_node.material_override
	# The painted damp-sand mounds are the arena's own cylinders; they re-grade with the floor so
	# the night foreground is one material story instead of warm sand with orange discs on it.
	for child in arena.get_children():
		var mi := child as MeshInstance3D
		if mi != null and mi.mesh is CylinderMesh:
			_mounds.append(mi)
			if _mound_material == null:
				_mound_material = mi.material_override as StandardMaterial3D
	_night_sand_material = ShaderMaterial.new()
	_night_sand_material.shader = NIGHT_SAND_SHADER
	_night_sand_material.set_shader_parameter("grain", _build_sand_grain())
	_night_sand_material.set_shader_parameter("dry_glow", NIGHT_SAND_GLOW)
	_night_sand_material.set_shader_parameter("dry_albedo", NIGHT_SAND_DRY)
	_night_sand_material.set_shader_parameter("wet_colour", NIGHT_SAND_WET)
	_night_sand_material.set_shader_parameter("grain_scale", Vector2(7.0, 5.0))
	# Written explicitly (not left to the shader's own defaults) so the headless check reads the
	# tonal range the scene actually renders, not a null uniform.
	_night_sand_material.set_shader_parameter("grain_min", 0.82)
	_night_sand_material.set_shader_parameter("grain_max", 1.0)
	_night_sand_material.set_shader_parameter("wet_start_z", NIGHT_WET_START_Z)
	_night_sand_material.set_shader_parameter("wet_end_z", FLOOR_FAR_Z)


## A seamless 256x256 grain/ripple multiplier, built once (never per frame, never shipped as an
## asset). Integer-frequency sinusoids plus a hash jitter: periodic in both axes, so tiling the
## 24 x 18 m floor shows no seam, and the contrast stays low enough (±6 %) that the repeat is
## invisible at the 4–10 m fight distance.
func _build_sand_grain() -> ImageTexture:
	var n := 256
	var img := Image.create(n, n, false, Image.FORMAT_RGB8)
	for y in n:
		for x in n:
			var u := float(x) / float(n)
			var v := float(y) / float(n)
			# Ripples run parallel to the waterline, gently bent along the beach.
			var ripple := sin(TAU * v * 9.0 + 1.2 * sin(TAU * u * 2.0))
			var swell := sin(TAU * (u * 3.0 + v * 1.0))
			# Deterministic hash jitter — no RNG state, so a rebuild is byte-stable.
			var h := sin(float(x) * 12.9898 + float(y) * 78.233) * 43758.5453
			var jitter := h - floorf(h)
			# Centred on 0.5 and spanning most of 0…1 on purpose: the shader maps this through
			# `mix(grain_min, grain_max, g)`, so a texture that already sat near 1.0 would compress
			# the whole range into a 2 % wobble and read as a flat colour card.
			var g := 0.5 + 0.16 * ripple + 0.12 * swell + 0.14 * (jitter - 0.5)
			g = clampf(g, 0.0, 1.0)
			img.set_pixel(x, y, Color(g, g, g, 1.0))
	img.generate_mipmaps()
	return ImageTexture.create_from_image(img)


## The one Night gate. ON only while the beach backdrop and the Night preset are both live; every
## other combination gets the arena's own quad, sand material and mound colour back, untouched.
func _apply_night_pass() -> void:
	var night := light_mode == 2 and stage_mode == StageMode.BEACH
	if _backdrop_node != null and _night_backdrop_mesh != null:
		_backdrop_node.mesh = _night_backdrop_mesh if night else _backdrop_mesh_base
		_backdrop_node.position = Vector3(0.0, night_backdrop_centre_y(), NIGHT_BACKDROP_Z) \
			if night else _backdrop_pos_base
	if _floor_node != null and _night_sand_material != null:
		_floor_node.material_override = _night_sand_material if night else _sand_base_material
		# The arena's cyan "stage rim" OmniLight3D (energy 1.6 at Night, range 6 m, at
		# y 1.9 over the fight line) is masked to the STAGE layer and exists for the 3D towers.
		# With the towers gated off it had exactly one lit surface left — the playable sand —
		# which is the cyan wash the owner reported. At Night the floor moves to the fighters'
		# layer, so it takes the moon key and the camera fill and the cool colour stays in the
		# highlights; every other preset puts it back on the stage layer, unchanged.
		_floor_node.layers = Arena3D.LAYER_FIGHTERS if night else Arena3D.LAYER_STAGE
	if _mound_material != null:
		_mound_material.albedo_color = NIGHT_MOUND_COLOUR if night else _phase_colour("mound")
	_night_pass_on = night
	# The pair's placement is preset data too, so a preset change has to move the NODES, not
	# only report a different dictionary: Sunset and Afternoon get the pre-pass placement back.
	_apply_wall_layout()
	_apply_sand()
	_apply_ellipse()
	_apply_night_mockup()


## The shared preset's own palette value, read back from Arena3D so leaving Night restores what
## the phase pass wrote instead of a remembered copy.
func _phase_colour(key: String) -> Color:
	if arena == null:
		return Color.WHITE
	return arena.PHASES[clampi(light_mode, 0, arena.PHASES.size() - 1)][key]


## The playable sand (floor + mounds), gated independently of the painted backdrop so the two
## layers of the shoreline can be toggled and sampled on their own.
func toggle_sand() -> void:
	sand_on = not sand_on
	_apply_sand()
	_refresh_hud()


## The arena's painted damp-sand mounds are flat cylinders: on the Night pass they are hidden
## because at this scale a flat disc on grain sand reads as a puddle, not as a dune. Other
## presets keep them exactly as the arena built them.
func _apply_sand() -> void:
	if _floor_node != null:
		# The painted comparison draws its own foreground sand: the playable floor would cut the
		# painted cabinets off at the floor's far edge, so it stands down there and only there.
		_floor_node.visible = sand_on and not night_painted_active()
	var show_mounds := sand_on and not _night_pass_on
	for m in _mounds:
		if m != null:
			m.visible = show_mounds


## D. The reserved footprint for a future DJ deck between the stacks. A marker only: the space
## itself stays empty, exactly as the brief asks.
func toggle_deck_footprint() -> void:
	deck_footprint_on = not deck_footprint_on
	if deck_footprint != null:
		deck_footprint.visible = deck_footprint_on
	_refresh_hud()


func deck_footprint_visible() -> bool:
	return deck_footprint != null and deck_footprint.visible


func _build_deck_footprint() -> void:
	deck_footprint = Node3D.new()
	deck_footprint.name = "DeckFootprint"
	deck_footprint.visible = deck_footprint_on
	add_child(deck_footprint)
	var quad := QuadMesh.new()
	quad.size = Vector2(DECK_WIDTH_M, DECK_DEPTH_M)
	var mi := MeshInstance3D.new()
	mi.name = "DeckMarker"
	mi.mesh = quad
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.86, 0.30, 0.24)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.disable_fog = true
	mat.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.rotation.x = -PI * 0.5
	mi.position = Vector3(0.0, 0.02, DECK_FRONT_Z - DECK_DEPTH_M * 0.5)
	deck_footprint.add_child(mi)


## The reserved rectangle in metres, as `[x0, x1, z0, z1]` on the fighters' plane, for the
## headless check and the report.
func deck_rect_m() -> Array:
	return [-DECK_WIDTH_M * 0.5, DECK_WIDTH_M * 0.5, DECK_FRONT_Z - DECK_DEPTH_M, DECK_FRONT_Z]


## QA still (1…6): hold the loop on one named entry and report the tick that entry starts on, so
## a before/after capture can be repeated exactly instead of hunting for a frame by eye.
func still_at(index: int) -> int:
	paused = true
	_cursor = clampi(index, 0, _durations.size() - 1)
	_frame_age = 0.0
	tick = _start_ticks[_cursor]
	_set_frame(_cursor, false)
	_shown_tick = -1
	_refresh_hud()
	if hud != null:
		hud.refresh_status(_status_line())
	return tick


func _camera_label() -> String:
	match camera_mode:
		CameraMode.LONG:
			return "camera long 16°"
		CameraMode.ORTHO:
			return "camera ortho"
		_:
			return "camera fight 30°"


func _shadow_label() -> String:
	match shadow_mode:
		ShadowMode.CAST:
			return "shadow cast"
		ShadowMode.NONE:
			return "shadow none"
		_:
			return "shadow ellipse"


# ---------------------------------------------------------------------------------------------
# Night composition mockup (owner's approved Night shot, 2026-11-29)
# ---------------------------------------------------------------------------------------------
## Builds the opt-in set ONCE, at boot, and leaves it invisible. The two stacks are the delivered
## `jamaican_speaker.glb` (the left one in its own slot, the right one the SAME file mounted in
## the arena's empty `rasta_speaker` slot through the mirrored yaw — a rotation, never a
## negative scale) and the centre is the delivered amp-and-turntable rack
## (`dj_rack.glb`, SHA-256 4877117e…), never the thatched booth. Five PropLoader slots in the
## shared arena keep their contract; these are preview-only slots of their own.
func _build_night_mockup() -> void:
	night_mockup_root = Node3D.new()
	night_mockup_root.name = "NightMockup"
	night_mockup_root.visible = false
	add_child(night_mockup_root)

	# Delivered scale first: the solver needs the real measured AABBs, so the props are seated
	# at 1.0 and re-seated to the solved height in `_place_night_mockup`.
	night_mockup_stack_left = _make_mockup_prop("MockupStackLeft",
		"res://assets/models/props/jamaican_speaker.glb", &"+z",
		StageLayout.NIGHT_STACK_YAW_DEG)
	night_mockup_stack_right = _make_mockup_prop("MockupStackRight",
		"res://assets/models/props/jamaican_speaker.glb", &"+z",
		StageLayout.mirror_into_empty_rasta_slot(StageLayout.NIGHT_STACK_YAW_DEG))
	# The rack build is authored on −Z (the slot it replaced needed the opposite 180°), so the
	# slot turns it to meet the stage instead of re-exporting it.
	night_mockup_rack = _make_mockup_prop("MockupRack",
		"res://assets/models/props/dj_rack.glb", &"-z", StageLayout.NIGHT_RACK_YAW_DEG)

	_plate_placement = night_plate_placement()
	night_mockup_plate = MeshInstance3D.new()
	night_mockup_plate.name = "MockupPlate"
	var quad := QuadMesh.new()
	quad.size = _plate_placement["size"]
	night_mockup_plate.mesh = quad
	var plate := StandardMaterial3D.new()
	plate.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	plate.albedo_texture = NIGHT_MOCKUP_PLATE_TEX
	plate.albedo_color = Color.WHITE
	plate.disable_fog = true
	plate.cull_mode = BaseMaterial3D.CULL_DISABLED
	plate.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	night_mockup_plate.material_override = plate
	night_mockup_plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	night_mockup_plate.position = _plate_placement["centre"]
	night_mockup_plate.visible = false
	add_child(night_mockup_plate)

	# The moon key: shadows ON, and its cull mask reaches the sand so the cabinets cast a real
	# shadow onto it. The omnis do NOT reach the sand, which is what keeps the fighters' own
	# contact-shadow region exactly as it was.
	night_mockup_moon = DirectionalLight3D.new()
	night_mockup_moon.name = "MockupMoon"
	night_mockup_moon.light_color = NIGHT_MOCKUP_MOON_COLOUR
	night_mockup_moon.light_energy = NIGHT_MOCKUP_MOON_ENERGY
	night_mockup_moon.rotation_degrees = NIGHT_MOCKUP_MOON_ROTATION
	night_mockup_moon.shadow_enabled = true
	night_mockup_moon.directional_shadow_max_distance = 30.0
	night_mockup_moon.light_cull_mask = NIGHT_MOCKUP_LAYER | Arena3D.LAYER_FIGHTERS
	night_mockup_moon.visible = false
	add_child(night_mockup_moon)

	# Warm string-light glow: one short-range shadowless omni per cabinet, under the plate's own
	# painted bulbs near the stack tops and over the rack.
	for spec in [["MockupGlowLeft", Vector3.ZERO], ["MockupGlowRight", Vector3.ZERO],
			["MockupGlowRack", Vector3.ZERO]]:
		var omni := OmniLight3D.new()
		omni.name = String(spec[0])
		omni.light_color = NIGHT_MOCKUP_OMNI_COLOUR
		omni.light_energy = NIGHT_MOCKUP_OMNI_ENERGY
		omni.omni_range = NIGHT_MOCKUP_OMNI_RANGE
		omni.shadow_enabled = false
		omni.light_cull_mask = NIGHT_MOCKUP_LAYER
		omni.visible = false
		add_child(omni)
		night_mockup_omnis.append(omni)

	_env_base = _capture_environment_base()
	_place_night_mockup(false)


## One delivered prop in its own preview-only slot, at the delivered scale (the solved seat is
## applied later, once both AABBs are known).
func _make_mockup_prop(node_name: String, path: String, front: StringName, yaw: float) -> PropLoader:
	var slot := PropLoader.new()
	slot.name = node_name
	slot.model_path = path
	slot.native_material = true
	slot.double_sided = true
	slot.auto_ground_y = true
	slot.front_axis = front
	slot.yaw_degrees = yaw
	night_mockup_root.add_child(slot)
	_style_mockup_prop(slot)
	return slot


## The set wears the delivered albedo, multiplied by a muted night grade — never repainted —
## and it casts into the shadow map (the production slots deliberately do not).
func _style_mockup_prop(slot: PropLoader) -> void:
	for child in slot.find_children("*", "MeshInstance3D", true, false):
		var mi := child as MeshInstance3D
		if mi == null:
			continue
		mi.layers = NIGHT_MOCKUP_LAYER
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_ON
	for material in slot.native_materials:
		material.albedo_color = NIGHT_MOCKUP_ALBEDO_TINT


## Where the plate hangs, derived from its own pixel size and the reference's horizon row.
## `zoom` is how many frame heights the whole plate covers: >1 means it overscans the view, which
## is what leaves a margin at the camera's yaw extremes.
func night_plate_placement() -> Dictionary:
	return _plate_placement_for(NIGHT_MOCKUP_PLATE_TEX, night_mockup_plate_width(), PLATE_SRC_HORIZON)


## The mockup plate's width: the visible window plus its 0.11 m a side. Derived for the same reason
## as the painted one — the plate must follow the camera, or a wider lens leaves a bare border.
func night_mockup_plate_width() -> float:
	return night_painted_plate_width() + NIGHT_MOCKUP_PLATE_MARGIN_M


## The painted plate's width in metres at the backdrop plane — the derivation in the comment above.
func night_painted_plate_width() -> float:
	return 2.0 * tan(deg_to_rad(FIGHT_FOV * 0.5)) * (FIGHT_DISTANCE - NIGHT_BACKDROP_Z) * 16.0 / 9.0


## The comparison profile's plate: the approved painting at 1:1 with the visible window.
func night_painted_placement() -> Dictionary:
	return _plate_placement_for(_night_painted_texture(), night_painted_plate_width(),
		NIGHT_PAINTED_SRC_HORIZON)


## True while the comparison profile is actually drawing (Night + beach only).
func night_painted_active() -> bool:
	return night_painted_on and stage_mode == StageMode.BEACH and light_mode == 2


func night_painted_visible() -> bool:
	return night_painted_active() and night_mockup_plate != null and night_mockup_plate.visible


## Shared fit for both plates: plane size from the painting's own aspect, sea line on the
## reference's horizon row, one quad at the backdrop plane.
func _plate_placement_for(tex: Texture2D, width_m: float, src_horizon: float) -> Dictionary:
	var art := Vector2(float(tex.get_width()), float(tex.get_height()))
	var size := Vector2(width_m, width_m * art.y / maxf(art.x, 1.0))
	var depth := FIGHT_DISTANCE - NIGHT_BACKDROP_Z
	var visible_h := 2.0 * tan(deg_to_rad(FIGHT_FOV * 0.5)) * depth
	var zoom := size.y / visible_h
	# Put the plate's own sea line on the reference painting's sea line (row 0.460). The plate's
	# centre is HALF A PLATE (0.5) away from that line, so the offset is (0.5 - horizon), not
	# (horizon - 0.5): the old stand-in had its sea exactly at 0.5 and could not show the bug.
	var centre_row := StageLayout.NIGHT_HORIZON_ROW + (0.5 - src_horizon) * zoom
	var centre_y := FIGHT_HEIGHT + (0.5 - centre_row) * visible_h
	return {
		"size": size,
		"centre": Vector3(0.0, centre_y, NIGHT_BACKDROP_Z),
		"zoom": zoom,
		"centre_row": centre_row,
		"visible_h": visible_h,
		"art": art,
		"src_horizon": src_horizon,
	}


## The plate source row that lands on a screen row, for the seam sample and the plate checks.
func night_plate_row_at(screen_row: float) -> float:
	if _plate_placement.is_empty():
		return 0.5
	return 0.5 + (screen_row - float(_plate_placement["centre_row"])) / maxf(float(_plate_placement["zoom"]), 0.0001)


## The screen row where the playable floor's far edge meets the backdrop plane.
func night_seam_row() -> float:
	return StageLayout.project_fraction(Vector3(0.0, 0.0, FLOOR_FAR_Z),
		StageLayout.NEUTRAL_VIEW, FIGHT_DISTANCE).y


## How much clear frame the plate leaves above the topmost painted palm foliage at this
## placement. Negative means the plate's own top edge crops the crown.
func night_plate_crown_headroom() -> float:
	if _plate_placement.is_empty():
		return 0.0
	var row := float(_plate_placement["centre_row"]) \
		+ (PLATE_SRC_CROWN - 0.5) * float(_plate_placement["zoom"])
	return row


func _capture_environment_base() -> Dictionary:
	var env := _mockup_environment()
	if env == null:
		return {}
	return {
		"tonemap": env.tonemap_mode,
		"adjust": env.adjustment_enabled,
		"brightness": env.adjustment_brightness,
		"contrast": env.adjustment_contrast,
		"saturation": env.adjustment_saturation,
		"glow": env.glow_enabled,
	}


func _mockup_environment() -> Environment:
	if arena == null or arena.world_env == null:
		return null
	return arena.world_env.environment


## Without the profile the environment is written back EXACTLY as captured, so Night, Sunset and
## Afternoon keep the grade they shipped with.
func _apply_mockup_environment(on: bool) -> void:
	var env := _mockup_environment()
	if env == null or _env_base.is_empty():
		return
	if not on:
		env.tonemap_mode = int(_env_base["tonemap"])
		env.adjustment_enabled = bool(_env_base["adjust"])
		env.adjustment_brightness = float(_env_base["brightness"])
		env.adjustment_contrast = float(_env_base["contrast"])
		env.adjustment_saturation = float(_env_base["saturation"])
		env.glow_enabled = bool(_env_base["glow"])
		return
	# Linear tonemap + no glow: the plate is delivered art and must not be washed out.
	env.tonemap_mode = Environment.TONE_MAPPER_LINEAR
	env.glow_enabled = false
	env.adjustment_enabled = true
	env.adjustment_brightness = 1.0
	env.adjustment_contrast = NIGHT_MOCKUP_ENV_CONTRAST
	env.adjustment_saturation = NIGHT_MOCKUP_ENV_SATURATION


func toggle_night_mockup() -> void:
	set_night_mockup(not night_mockup_on)


func set_night_mockup(on: bool) -> void:
	night_mockup_on = on
	if on:
		# One backdrop at a time: the painted comparison and the 3D set are exclusive.
		night_painted_on = false
	_apply_night_mockup()
	_apply_sand()
	_apply_speaker_walls()
	_apply_presentation()
	_refresh_hud()


func toggle_night_painted() -> void:
	set_night_painted(not night_painted_on)


## The comparison profile: the approved painting is the whole backdrop and the 3D set stands
## down. Everything else — fight camera, Feedback's size, the BOX timing, the light rig — is left
## exactly as it is, so the backdrop is the only variable on screen.
func set_night_painted(on: bool) -> void:
	night_painted_on = on
	if on:
		night_mockup_on = false
	_apply_night_mockup()
	_apply_sand()
	_apply_speaker_walls()
	# Binds or removes Feedback's own Night grade in the same write.
	_apply_presentation()
	_refresh_hud()


## True only while the grade is actually drawing: the painted profile, Night, on the beach, and
## not switched off with N. Every other state renders the delivered art untouched.
func night_fighter_light_active() -> bool:
	return night_painted_active() and night_fighter_light_on


## The graded set the preview swaps to, for the headless check.
func night_grade_textures() -> Dictionary:
	return NIGHT_GRADE_TEXTURES


## True when the sprite is currently drawing a graded copy rather than the delivery PNG.
func night_grade_drawn() -> bool:
	return sprite != null and sprite.texture != null \
		and sprite.texture.resource_path.begins_with(NIGHT_GRADE_DIR)


func set_night_fighter_light(on: bool) -> void:
	night_fighter_light_on = on
	_apply_presentation()
	_refresh_hud()


func toggle_night_fighter_light() -> void:
	set_night_fighter_light(not night_fighter_light_on)


## The grade the baked copies were made with, as data. `night_grade/grade.json` records the same
## table, so the headless check can prove the shipped PNGs were baked with these numbers instead
## of trusting a comment.
func night_fighter_light_params() -> Dictionary:
	return {
		"highlight_amount": NIGHT_FIGHTER_HIGHLIGHT_AMOUNT,
		"highlight_start": NIGHT_FIGHTER_HIGHLIGHT_START,
		"highlight_full": NIGHT_FIGHTER_HIGHLIGHT_FULL,
		"highlight_red_protect": NIGHT_FIGHTER_RED_PROTECT,
		"shadow_gain": NIGHT_FIGHTER_SHADOW_GAIN,
		"shadow_start": NIGHT_FIGHTER_SHADOW_START,
		"shadow_end": NIGHT_FIGHTER_SHADOW_END,
		"rim_colour": NIGHT_FIGHTER_RIM_COLOUR,
		"rim_amount": NIGHT_FIGHTER_RIM_AMOUNT,
		"rim_world_m": NIGHT_FIGHTER_RIM_WORLD_M,
		"rim_bottom_m": NIGHT_FIGHTER_RIM_BOTTOM_M,
		"rim_top_m": NIGHT_FIGHTER_RIM_TOP_M,
		"rim_feather": NIGHT_FIGHTER_RIM_FEATHER,
		"rim_axis_full_m": NIGHT_FIGHTER_RIM_AXIS_FULL_M,
		"rim_axis_gone_m": NIGHT_FIGHTER_RIM_AXIS_GONE_M,
		"shoe_top_m": NIGHT_FIGHTER_SHOE_TOP_M,
		"shoe_fade_m": NIGHT_FIGHTER_SHOE_FADE_M,
		"shoe_cap_luma": NIGHT_FIGHTER_SHOE_CAP_LUMA,
		"shoe_cap_knee": NIGHT_FIGHTER_SHOE_CAP_KNEE,
		"shoe_warm_colour": NIGHT_FIGHTER_SHOE_WARM_COLOUR,
		"shoe_warm_amount": NIGHT_FIGHTER_SHOE_WARM_AMOUNT,
		"shoe_warm_fade_m": NIGHT_FIGHTER_SHOE_WARM_FADE_M,
		"alpha_cut": NIGHT_FIGHTER_ALPHA_CUT,
	}


## Swap the sprite to the graded copy of the frame it is showing, or back to the delivery PNG.
## Nothing else is touched: no material override, no scale, no anchor, no modulate — the undo is
## the other texture from the same table, which is why N can flick between the two states.
func _apply_night_fighter_light() -> void:
	if moves != null:
		moves.call("set_night", night_fighter_light_active())
	if sprite == null or _textures.is_empty() or _textures_night.size() != _textures.size():
		return
	var index := clampi(_cursor, 0, _textures.size() - 1)
	sprite.texture = _textures_night[index] if night_fighter_light_active() else _textures[index]


## True when the profile is on AND its set is actually in the tree and drawing.
func night_mockup_visible() -> bool:
	return night_mockup_on and night_mockup_root != null and night_mockup_root.visible


## The solved placement the scene actually applied, for the HUD and the headless check.
func night_mockup_layout() -> Dictionary:
	return _night_mockup_layout


## OFF in every frame that is not the mockup profile: the set, the plate, the lights and the
## environment grade all go back to exactly what the shared arena built.
func _apply_night_mockup() -> void:
	var painted := night_painted_active()
	var on := (night_mockup_on or painted) and stage_mode == StageMode.BEACH
	# The 3D towers, the rack and their contact ellipses all stand down in the painted comparison:
	# the painting already has them, so anything 3D would double the set.
	if night_mockup_root != null:
		night_mockup_root.visible = on and not painted
	if night_mockup_plate != null:
		night_mockup_plate.visible = on
	if night_mockup_moon != null:
		night_mockup_moon.visible = on
	for omni in night_mockup_omnis:
		omni.visible = on
	for contact in night_mockup_contacts:
		contact.visible = on and not painted
	# The plate is the same node in both profiles; only its texture, size and height change.
	if night_mockup_plate != null and night_mockup_plate.mesh is QuadMesh:
		var quad := night_mockup_plate.mesh as QuadMesh
		var plate_mat := night_mockup_plate.material_override as StandardMaterial3D
		if painted:
			var painted_place := night_painted_placement()
			quad.size = painted_place["size"]
			night_mockup_plate.position = painted_place["centre"]
			if plate_mat != null:
				plate_mat.albedo_texture = _night_painted_texture()
		elif not _plate_placement.is_empty():
			quad.size = _plate_placement["size"]
			night_mockup_plate.position = _plate_placement["centre"]
			if plate_mat != null:
				plate_mat.albedo_texture = NIGHT_MOCKUP_PLATE_TEX
	var sky := arena.get_node_or_null("SkyBackdrop") as Node3D
	if sky != null and stage_mode == StageMode.BEACH:
		sky.visible = not on
	if speaker_walls != null and on:
		speaker_walls.visible = false
	_apply_mockup_environment(on)
	if _night_sand_material != null:
		_night_sand_material.set_shader_parameter("seam_colour", NIGHT_MOCKUP_SEAM_COLOUR)
		_night_sand_material.set_shader_parameter("seam_strength", 1.0 if on and not painted else 0.0)
		_night_sand_material.set_shader_parameter("seam_start_z", NIGHT_MOCKUP_SEAM_START_Z)
		_night_sand_material.set_shader_parameter("seam_end_z", FLOOR_FAR_Z)
		# The join is the plate's own column at the seam row, not one averaged colour: the beach
		# under the floor's far edge runs from palm shadow at the edges to the wet reflection in
		# the middle, and a flat colour left a pale band there.
		_night_sand_material.set_shader_parameter("plate_tex", NIGHT_MOCKUP_PLATE_TEX)
		_night_sand_material.set_shader_parameter("plate_u_center", 0.5)
		_night_sand_material.set_shader_parameter("plate_u_per_m", 1.0 / night_mockup_plate_width())
		_night_sand_material.set_shader_parameter("plate_cam_x", camera.position.x if camera != null else 0.0)
		_night_sand_material.set_shader_parameter("plate_seam_v", night_plate_row_at(night_seam_row()))
		_night_sand_material.set_shader_parameter("plate_gain", 1.0)
		# Warm, dark open sand toward the lens, exactly as the approved composition reads.
		_night_sand_material.set_shader_parameter("near_colour", NIGHT_MOCKUP_NEAR_SAND)
		_night_sand_material.set_shader_parameter("near_start_z", NIGHT_MOCKUP_NEAR_START_Z)
		_night_sand_material.set_shader_parameter("near_end_z", NIGHT_MOCKUP_NEAR_END_Z)
		_night_sand_material.set_shader_parameter("near_strength", 1.0 if on else 0.0)


## Seat and stand the set on the reference's ground line by projection. Pure data in, node
## writes out; runs once at build and again whenever the profile is switched on.
func _place_night_mockup(on: bool) -> void:
	if night_mockup_stack_left == null or night_mockup_rack == null:
		return
	var stack_size: Vector3 = night_mockup_stack_left.measured_aabb.size
	var rack_size: Vector3 = night_mockup_rack.measured_aabb.size
	if stack_size.y <= 0.001 or rack_size.y <= 0.001:
		return
	var layout := StageLayout.night_mockup_solve(stack_size, rack_size)
	_night_mockup_layout = layout
	# Seat at the solved world height (PropLoader measures the model again and applies one
	# uniform scale), then stand the slot on the shared ground line.
	night_mockup_stack_left.target_height_m = float(layout["stack_height_m"])
	night_mockup_stack_left.seat_now()
	night_mockup_stack_right.target_height_m = float(layout["stack_height_m"])
	night_mockup_stack_right.seat_now()
	night_mockup_rack.target_height_m = float(layout["rack_height_m"])
	night_mockup_rack.seat_now()
	var z := float(layout["ground_z"])
	var x := float(layout["stack_x"])
	night_mockup_stack_left.position = Vector3(x, 0.0, z)
	night_mockup_stack_right.position = Vector3(-x, 0.0, z)
	night_mockup_rack.position = Vector3(float(layout["rack_x"]), 0.0, z)
	# Contact ellipses where the cabinets meet the sand (profile-only, labelled): a real moon
	# shadow says where the light goes, this says where the cabinet touches.
	_build_mockup_contacts(layout)
	# Warm glow under the painted bulbs: stack tops and over the rack.
	if night_mockup_omnis.size() == 3:
		var stack_top := float(layout["stack_height_m"]) * 0.90
		night_mockup_omnis[0].position = Vector3(x, stack_top, z + 0.15)
		night_mockup_omnis[1].position = Vector3(-x, stack_top, z + 0.15)
		night_mockup_omnis[2].position = Vector3(0.0, float(layout["rack_height_m"]) * 1.35, z + 0.10)
	if on:
		_apply_night_mockup()


func _build_mockup_contacts(layout: Dictionary) -> void:
	for contact in night_mockup_contacts:
		if is_instance_valid(contact):
			contact.queue_free()
	night_mockup_contacts.clear()
	var stack_w := float(layout["stack_width_m"])
	var rack_w := float(layout["rack_width_m"])
	var z := float(layout["ground_z"])
	var x := float(layout["stack_x"])
	for spec in [[Vector3(x, 0.0, z), stack_w * 0.78], [Vector3(-x, 0.0, z), stack_w * 0.78],
			[Vector3(float(layout["rack_x"]), 0.0, z), rack_w * 0.92]]:
		var mi := MeshInstance3D.new()
		mi.name = "MockupContact"
		var quad := QuadMesh.new()
		quad.size = Vector2(1.0, 1.0)
		mi.mesh = quad
		var mat := ShaderMaterial.new()
		mat.shader = NIGHT_MOCKUP_SHADOW_SHADER
		mat.set_shader_parameter("shadow_colour", Color(0.09, 0.07, 0.05, 1.0))
		mat.set_shader_parameter("softness", 0.92)
		mat.set_shader_parameter("opacity", 0.46)
		mi.material_override = mat
		mi.rotation.x = -PI * 0.5
		mi.scale = Vector3(float(spec[1]), float(spec[1]) * 0.42, 1.0)
		mi.position = (spec[0] as Vector3) + Vector3(0.0, 0.007, 0.0)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mi.layers = NIGHT_MOCKUP_LAYER
		mi.visible = night_mockup_on
		add_child(mi)
		night_mockup_contacts.append(mi)


## The most lights any one mockup mesh can see: the moon plus every omni whose range reaches
## it. The set is on its own layer, so the arena's sun / fill / rim never touch it.
func night_mockup_lights_on_mesh(point: Vector3) -> int:
	var n := 1 if night_mockup_moon != null else 0
	for omni in night_mockup_omnis:
		if omni.position.distance_to(point) <= omni.omni_range:
			n += 1
	return n


## The approved shot: profile ON, the BOX PLANT frame held, HUD off. Used by the
## `?sprite=1&shot=night_mockup` URL parameter and by the QA capture.
func shot_night_mockup() -> void:
	set_night_mockup(true)
	still_at(shot_frame)
	if hud != null:
		# Clean capture: the panel AND the restore button the O toggle would leave behind.
		hud.set_hud_visible(false)
		hud.set_capture_clean(true)
	_refresh_hud()


## The comparison shot: the approved painting as the whole backdrop, no 3D set, HUD off, held on
## the same BOX plant frame.
func shot_night_painted() -> void:
	set_night_painted(true)
	still_at(shot_frame)
	if hud != null:
		hud.set_hud_visible(false)
		hud.set_capture_clean(true)
	_refresh_hud()


## The owner's preview link: the same painted shot, but the loop RUNS from the same BOX frame at true
## match speed (1.00×) instead of holding it. Nothing else changes — same profile, same framing, same
## HUD-free capture — so a `&play=1` run and a held still differ only in time.
func shot_night_painted_playing() -> void:
	shot_night_painted()
	paused = false
	playback_index = 1     # 1.00× full match on load
	_refresh_hud()


## The practice drill (`?sprite=1&shot=night_painted&drill=1`). It keeps the approved fight
## camera, painted plate, graded drawings and contact shadow, and adds the real BaseFighter
## combat underneath: Feedback on the real K action, a stationary defender, and the shipped
## BOX hitbox/hitstop/reaction. The review loop's own playback is frozen (the drill drives the
## pose from combat ticks instead of the loop clock), so the two links cannot disagree about
## what is on screen.
var _use_timber_plate := false


func _night_painted_texture() -> Texture2D:
	return NIGHT_TIMBER_PLATE_TEX if _use_timber_plate else NIGHT_PAINTED_PLATE_TEX


func start_drill() -> void:
	if drill_on or drill != null:
		return
	# The drill is a real-combat view: the review overlay is not part of it, even if the URL
	# asked for one or the button was left on.
	set_overlay(false)
	_use_timber_plate = true
	set_box_variant(BOX_VARIANT_DEFAULT)
	set_night_painted(true)
	set_night_fighter_light(true)
	paused = true
	root_x = 0.0
	if actor != null:
		actor.position.x = 0.0
	if ghost != null:
		ghost.visible = false
	if sprite != null:
		sprite.flip_h = false
	if camera != null:
		camera.projection = Camera3D.PROJECTION_PERSPECTIVE
		camera.fov = FIGHT_FOV
		camera.position = Vector3(0.0, FIGHT_HEIGHT, FIGHT_DISTANCE)
		camera.rotation = Vector3.ZERO
	if hud != null:
		# The drill link carries `shot=night_painted`, whose clean-capture mode hides the HUD.
		# The drill needs its two touch buttons, so it takes the HUD back explicitly.
		hud.set_capture_clean(false)
		hud.set_hud_visible(true)
		hud.set_drill_mode(true)
	drill = DRILL_SCRIPT.new()
	drill.name = "BoxDrill"
	drill.stage = self
	add_child(drill)
	drill_on = true
	_refresh_hud()


## HUD/touch entry points: both go through the drill, which sends a real K key event and the
## match controller's own reset. Nothing here reaches into the FSM directly.
func drill_press_box() -> void:
	if drill != null:
		drill.press_box()


func drill_reset() -> void:
	if drill != null:
		drill.reset_drill()


## The drill's PROPOSED RECTS switch (button or P). Drill only: the review loop never sets it.
func drill_toggle_rects() -> void:
	if drill == null:
		return
	drill.toggle_rects()
	if overlay != null:
		overlay.drill_mode = true
		if bool(drill.get("rects_on")) and overlay_on:
			overlay.set_on(true)
		elif not bool(drill.get("rects_on")) and overlay_on:
			set_overlay(false)
	if hud != null:
		hud.refresh()


## The attack tick the drill's real BOX is on, or the review loop's own tick. The overlay's
## palm proposal follows the drill's combat tick instead of the frozen playback clock.
func overlay_tick() -> int:
	if drill != null:
		return int(drill.call("combat_tick"))
	return tick


func overlay_drill_idle() -> bool:
	return drill != null and bool(drill.call("is_idle_drawing"))


## The defender's measured HURT box, in match px relative to its own root, with the world x
## the overlay needs to project it. Empty unless the drill's proposal switch is on.
func drill_proposed_defender() -> Dictionary:
	if drill == null:
		return {}
	var rect: Rect2 = drill.call("defender_proposed_rect")
	if rect.size.x <= 0.0:
		return {}
	return {"rect": rect, "root_x": float(drill.call("defender_proposed_world_x"))}


func _web_search_query() -> String:
	if not OS.has_feature("web"):
		return ""
	var raw = JavaScriptBridge.eval("window.location.search", true)
	if raw == null:
		return ""
	return String(raw)


## `?shot=night_mockup` — the second preview-only URL gate. Same strict parse as the sprite
## gate: only the exact value counts, so a stray parameter cannot switch the shot on.
static func should_boot_night_shot(search_query: String) -> bool:
	return night_shot_kind(search_query) != &""


## `?sprite=1&shot=night_painted&lit=0` — the before/after gate. `0` turns the grade off, `1`
## states it explicitly on, anything else (including a near miss) leaves the boot default.
## `fighter_light` is accepted as the older spelling of the same gate.
static func fighter_light_query(search_query: String) -> StringName:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return &""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2:
			continue
		var key := parts[0].uri_decode()
		if key != "lit" and key != "fighter_light":
			continue
		var value := parts[1].uri_decode()
		if value == "0":
			return &"off"
		if value == "1":
			return &"on"
	return &""


## `?sprite=1&shot=night_painted&box=4311` — the fallback timing. Only the three authored names
## are accepted; `box=111` boots the default like any other near miss.
## `?sprite=1&shot=night_painted&play=1&rate=0.25` — boots the third step of the rate cycle, the
## close review the knee-lift settle is inspected at. Same strict parse as the other gates: only the
## exact value counts, so `rate=0.5` or a near miss keeps the boot rate.
static func close_rate_query(search_query: String) -> bool:
	var rate_query := search_query.strip_edges()
	if rate_query.begins_with("?"):
		rate_query = rate_query.substr(1)
	if rate_query == "":
		return false
	for pair in rate_query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "rate":
			continue
		return parts[1].uri_decode() == "0.25"
	return false


static func box_variant_query(search_query: String) -> String:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return ""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "box":
			continue
		var value := parts[1].uri_decode()
		if BOX_VARIANTS.has(value):
			return value
		return ""
	return ""


## `?sprite=1&shot=night_painted&drill=1` — boots the practice drill instead of the loop. Same
## strict parse as the other gates: only the exact value counts, so `drill=0` or a near miss
## leaves the review loop alone.
static func drill_query(search_query: String) -> bool:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return false
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "drill":
			continue
		return parts[1].uri_decode() == "1"
	return false


## `?rects=1` — the drill's proposed HURT/palm rects. Drill only and OFF by default; only the
## exact value counts, so `rects=0` or a near miss leaves the shipped drill untouched.
static func rects_query(search_query: String) -> bool:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return false
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "rects":
			continue
		return parts[1].uri_decode() == "1"
	return false


## `?sprite=1&shot=night_painted&play=1` — plays instead of holding. Same strict parse as the other
## gates: only the exact value counts, so `play=0` or a near miss keeps the still.
static func play_query(search_query: String) -> bool:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return false
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "play":
			continue
		return parts[1].uri_decode() == "1"
	return false


## Which shot the query asks for: `?sprite=1&shot=night_mockup` or `?sprite=1&shot=night_painted`.
## Anything else (including a near miss) returns an empty name and boots the normal preview.
static func night_shot_kind(search_query: String) -> StringName:
	var query := search_query.strip_edges()
	if query.begins_with("?"):
		query = query.substr(1)
	if query == "":
		return &""
	for pair in query.split("&", false):
		var parts := pair.split("=", true, 1)
		if parts.size() != 2 or parts[0].uri_decode() != "shot":
			continue
		var value := parts[1].uri_decode()
		if value == String(StageLayout.PROFILE_NIGHT_MOCKUP):
			return StageLayout.PROFILE_NIGHT_MOCKUP
		if value == String(StageLayout.PROFILE_NIGHT_PAINTED):
			return StageLayout.PROFILE_NIGHT_PAINTED
	return &""


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	# The drill owns K (the real `p1_heavy` action) and R (re-mark / change spacing). Every
	# review shortcut is off while it runs, so a comparison gate cannot be changed by accident.
	if drill_on:
		match key.keycode:
			KEY_R:
				drill_reset()
			KEY_P:
				drill_toggle_rects()
			KEY_O:
				toggle_hud()
			_:
				return
		get_viewport().set_input_as_handled()
		return
	# Shortcuts deliberately avoid F4 / F6 / F7 / F8 / F10 (used by the match HUD) and F1 /
	# F3 / F5 / F9 / F11 / F12 (browser and OS). Letters and Space/arrows only.
	# PART X: M is the Move Showcase, so the Night composition mockup it used to open moved to J.
	# The mockup is still a URL (`&shot=night_mockup`) and J is free in the review loop.
	if key.keycode == KEY_M:
		toggle_moves()
		get_viewport().set_input_as_handled()
		return
	if key.keycode == KEY_J:
		toggle_night_mockup()
		get_viewport().set_input_as_handled()
		return
	# While a move plays, 1–6 pick the move and S/arrows drive the showcase; every other review
	# shortcut keeps working, so the stage can still be changed under the move preview.
	if move_on and moves != null:
		match key.keycode:
			KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7:
				var pick: String = ["idle", "walk", "sway", "hit", "point", "all", "baked"][int(key.keycode - KEY_1)]
				moves.call("set_move", pick)
				_refresh_hud()
				get_viewport().set_input_as_handled()
				return
			KEY_S, KEY_Z:
				moves.call("cycle_rate")
				get_viewport().set_input_as_handled()
				return
			KEY_LEFT:
				moves.call("step", -1)
				get_viewport().set_input_as_handled()
				return
			KEY_RIGHT:
				moves.call("step", 1)
				get_viewport().set_input_as_handled()
				return
	match key.keycode:
		KEY_Q: toggle_stage()
		KEY_A: toggle_sand()
		KEY_D: toggle_deck_footprint()
		KEY_E: toggle_booth()
		# R is the mounted 2D walls (owner request: they are the stage's new front-and-centre
		# sound system); the arena's delivered 3D towers moved to Y and stay OFF by default.
		KEY_R: toggle_speaker_walls()
		KEY_Y: toggle_speakers()
		KEY_C: cycle_camera()
		KEY_V: cycle_shadow()
		KEY_L: cycle_light()
		KEY_F: cycle_footwork()
		KEY_G: cycle_tint()
		KEY_X: toggle_flip()
		KEY_T: toggle_filter()
		KEY_SPACE: toggle_pause()
		KEY_S: toggle_speed()
		KEY_Z: toggle_speed()
		KEY_H: toggle_ghost()
		# U — the gym overlay. A letter, not an F-key, so it reaches the browser/Chromebook.
		KEY_U: toggle_overlay()
		KEY_O: toggle_hud()
		KEY_P: capture_sheet()
		# M is the Move Showcase now (PART X); the Night composition mockup moved to J above.
		KEY_B: toggle_night_painted()
		# N is the grade's own A/B: same frame, same frame number, only the light pass changes.
		KEY_N: toggle_night_fighter_light()
		# K is the HUD's timing control on the keyboard: A (3222) ↔ B (4212).
		KEY_K: cycle_box_variant()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8:
			still_at(int(key.keycode - KEY_1))
		KEY_LEFT: step_frame(-1)
		KEY_RIGHT: step_frame(1)
		_: return
	get_viewport().set_input_as_handled()

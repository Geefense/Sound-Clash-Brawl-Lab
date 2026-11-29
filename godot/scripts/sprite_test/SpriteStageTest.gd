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
## no error on screen. A `preload` is a hard dependency in `index.pck`, so the five frames travel
## with the build by construction. The boot path still re-checks each texture's size (see
## `_build_timeline`) and `tools/sprite_stage_check.gd` loads all five through `ResourceLoader`,
## so a 0×0 or null texture fails loudly instead of drawing an empty quad.
## The idle frame and the four walk keys are deliberately no longer preloaded: the loop plays the
## pitcher BOX alone, so those five PNGs are not a dependency of this scene and no longer ship
## with its build (they stay on disk, untouched, for the wider stage work that uses them).
## BOX, in the reference video's own order. Each is a byte-identical copy of an original
## transparent PNG already in the repo (see AGENTS.md PART Q for the source path and SHA-256).
const TEX_BOX_KNEE_LIFT := preload("res://assets/sprites/legacy_feedback/box_01_knee_lift.png")
const TEX_BOX_STRIDE_OUT := preload("res://assets/sprites/legacy_feedback/box_02_stride_out.png")
const TEX_BOX_PLANT := preload("res://assets/sprites/legacy_feedback/box_03_plant.png")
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
## The fight camera's visible width at the backdrop's plane, 16:9: 2*tan(15°)*19.1*16/9.
const NIGHT_BACKDROP_WIDTH := 18.20
const NIGHT_BACKDROP_HEIGHT := NIGHT_BACKDROP_WIDTH * NIGHT_ART_H / NIGHT_ART_W
## World y where the floor's far edge meets the backdrop plane: the ray through (y 0, z −12.5)
## continues to z −15 at y −0.1506. The painted shoreline is seated here.
const NIGHT_SHORE_Y := FIGHT_HEIGHT \
	- (FIGHT_DISTANCE - NIGHT_BACKDROP_Z) / (FIGHT_DISTANCE - FLOOR_FAR_Z) * FIGHT_HEIGHT
const NIGHT_BACKDROP_CENTRE_Y := NIGHT_SHORE_Y + (NIGHT_SHORE_ROW - 0.5) * NIGHT_BACKDROP_HEIGHT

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

## QA stills (1…6): the authored tick each loop entry starts on, so a captured still can name
## its frame and tick instead of guessing. 3 startup poses x 3 ticks, 4 active, 18 recovery,
## then the half-beat rest at the end of the 31-tick BOX.
const STILL_TICKS := [0, 3, 6, 9, 13, 31]

## The five textures the loop plays, keyed by the filename the timeline names. One table, so a
## frame can never be added to `FRAMES` without its preload (the loader fails loudly on boot).
const FRAME_TEXTURES := {
	"box_01_knee_lift.png": TEX_BOX_KNEE_LIFT,
	"box_02_stride_out.png": TEX_BOX_STRIDE_OUT,
	"box_03_plant.png": TEX_BOX_PLANT,
	"box_04_contact.png": TEX_BOX_CONTACT,
	"box_05_followthrough.png": TEX_BOX_FOLLOWTHROUGH,
}

## Preloaded, not a global `class_name`: the production export drops both files, and a
## `class_name` would leave the test helper registered in the shared global class cache.
const HUD_SCRIPT := preload("res://scripts/sprite_test/SpriteStageHud.gd")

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

## BOX on the authored 60 Hz tick grid: 9 startup + 4 active + 18 recovery = 31 ticks. The nine
## startup ticks are split evenly across the three windup poses (3 ticks = 50 ms each), and the
## palm-contact frame therefore starts exactly on tick 9, the first active tick.
const TICK := 1.0 / 60.0
const BOX_WINDUP_TICKS := 3
const BOX_ACTIVE_TICKS := 4
const BOX_RECOVERY_TICKS := 18

## The clean beat between reps. The follow-through is held alone for half a 132 BPM beat (the same
## 0.2273 s hold the 132 BPM walk keys used), so a rep ENDS on a still pose instead of cutting
## from recovery straight into the knee lift — the seam the eye needs in order to read the loop.
const BOX_REST_SECONDS := 0.2273

## Playback rate: how fast the authored timeline is played, never what it contains. Every rate
## multiplies the SAME clock, so 9 / 4 / 18 keeps its exact proportions at either speed. Boot is
## the review rate (slow enough to read every pose in motion); S flips to full match speed.
const PLAYBACK_REVIEW := 0.55
const PLAYBACK_FULL := 1.0

## The preview actor's own speed only. Authored = boot separation at CONTACT (246.0 px mean)
## over one 132 BPM beat; measured = the least-squares slide-minimising speed over the four
## support intervals. Both land on 1.623 m/s in this art (per-interval 1.14 … 2.12 m/s), which
## is exactly why the manual option exists.
const AUTHORED_SPEED := 1.623
const MEASURED_SPEED := 1.623

const FIGHT_FOV := 30.0
const FIGHT_DISTANCE := 4.10
const FIGHT_HEIGHT := 1.0
## Long lens: the same vertical framing at 16°, so the fighter keeps its screen height.
const LONG_FOV := 16.0
const LONG_DISTANCE := 7.8206
## Orthographic: `size` = the same visible height at the fight plane.
const ORTHO_SIZE := 2.1971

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
	{"name": "box", "index": 0, "file": "box_01_knee_lift.png", "pivot": Vector2(424.0, 1406.0), "px": PITCHER_PIXEL_SIZE, "hold": BOX_WINDUP_TICKS * TICK, "walk": false},
	{"name": "box", "index": 1, "file": "box_02_stride_out.png", "pivot": Vector2(220.0, 1351.0), "px": PITCHER_PIXEL_SIZE, "hold": BOX_WINDUP_TICKS * TICK, "walk": false},
	{"name": "box", "index": 2, "file": "box_03_plant.png", "pivot": Vector2(218.5, 1356.0), "px": PITCHER_PIXEL_SIZE, "hold": BOX_WINDUP_TICKS * TICK, "walk": false},
	{"name": "box", "index": 3, "file": "box_04_contact.png", "pivot": Vector2(901.0, 898.0), "px": PIXEL_SIZE, "hold": BOX_ACTIVE_TICKS * TICK, "walk": false},
	{"name": "box", "index": 4, "file": "box_05_followthrough.png", "pivot": Vector2(912.0, 900.0), "px": PIXEL_SIZE, "hold": BOX_RECOVERY_TICKS * TICK, "walk": false},
	{"name": "rest", "index": 0, "file": "box_05_followthrough.png", "pivot": Vector2(912.0, 900.0), "px": PIXEL_SIZE, "hold": BOX_REST_SECONDS, "walk": false},
]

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
## Boot is the review rate: reading a 31-tick wind-up/contact/recovery at full match speed is a
## blur on a 60 Hz display, and this preview exists to judge the motion. S toggles it.
var review_speed: bool = true
var ghost_on: bool = false
var ellipse_offset: float = 0.0
var ellipse_size: float = 0.45
var ellipse_opacity: float = 0.55

var tick: int = 0
var loop_seconds: float = 0.0
var root_x: float = 0.0

var _textures: Array[Texture2D] = []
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
	_build_hud()
	_set_frame(0, true)
	_apply_stage_mode()
	_apply_lighting()
	_apply_camera_mode()
	_apply_shadow_mode()
	_apply_presentation()
	if hud != null:
		hud.refresh()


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
		_durations.append(float(spec["hold"]))
		_walk_flags.append(1 if spec["walk"] else 0)
		_pivots.append(spec["pivot"])
		_pixel_sizes.append(float(spec["px"]))
		_labels.append("%s %d" % [spec["name"], int(spec["index"])])
		_file_labels.append("%s %d×%d" % [file, tex.get_width(), tex.get_height()])
		_anchors.append(_anchor_for(tex, spec["pivot"], float(spec["px"])))
		loop_seconds += float(spec["hold"])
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


## Test-only soft ground contact ellipse (the same `contact_shadow` shader the arena's own
## fighter shadows use). Sliders drive offset, size and opacity.
func _build_shadow() -> void:
	ellipse = MeshInstance3D.new()
	ellipse.name = "TestContactEllipse"
	var quad := QuadMesh.new()
	quad.size = Vector2(2.0, 2.0)
	ellipse.mesh = quad
	var mat := ShaderMaterial.new()
	mat.shader = load("res://assets/shaders/contact_shadow.gdshader")
	mat.set_shader_parameter("opacity", ellipse_opacity)
	ellipse.material_override = mat
	ellipse.rotation.x = -PI * 0.5
	ellipse.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(ellipse)
	_apply_ellipse()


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


# ---------------------------------------------------------------- playback
func _process(delta: float) -> void:
	if paused:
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
			tick = 0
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
	if ellipse != null:
		ellipse.position.x = root_x + ellipse_offset

	tick += int(round(dt * 60.0))
	_refresh_hud_throttled()


## The frame swap is the only work a new frame costs: one texture reference, one float, one
## anchor and the outgoing frame handed to the ghost. No allocation.
func _set_frame(index: int, force: bool) -> void:
	if sprite == null:
		return
	var tex := _textures[index]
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
	return "%s · %s · tick %d · %s · %s · %s · speed %.2f m/s · loop %.2f s%s" % [
		_shown_label, _file_labels[_cursor], tick, _camera_label(), _shadow_label(),
		_rate_label(), speed, loop_seconds, " · PAUSED" if paused else "",
	]


## The multiplier `_process` applies to its clock, and the name the HUD prints for it. The
## authored holds are never re-timed: 9 / 4 / 18 holds at any rate.
func playback_rate() -> float:
	return PLAYBACK_REVIEW if review_speed else PLAYBACK_FULL


func _rate_label() -> String:
	return "%0.2f× %s" % [playback_rate(), "review" if review_speed else "full match"]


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
		speaker_walls.visible = speaker_walls_on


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


## Review ↔ full match speed. One clock multiplier, nothing else: the authored 9 / 4 / 18 tick
## BOX keeps its exact proportions, and the rest beat scales with it.
func toggle_speed() -> void:
	review_speed = not review_speed
	_refresh_hud()


func step_frame(direction: int) -> void:
	paused = true
	_cursor = posmod(_cursor + direction, _durations.size())
	_frame_age = 0.0
	tick = 0
	_set_frame(_cursor, false)
	_shown_tick = -1
	_refresh_hud()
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
		var img := _textures[i].get_image()
		if img == null or img.is_empty():
			continue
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


func _apply_lighting() -> void:
	if arena == null:
		return
	arena.apply_phase(light_mode)
	_apply_backdrop()
	_apply_sand()
	_apply_night_pass()
	if tint_mode == TintMode.PRESET:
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
	if tint_mode == TintMode.UNSHADED:
		sprite.modulate = Color.WHITE
		ghost.modulate = Color(1, 1, 1, 0.3)
		return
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
	sprite.modulate = tint
	ghost.modulate = Color(tint.r, tint.g, tint.b, 0.3)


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
	if ellipse != null:
		ellipse.visible = shadow_mode == ShadowMode.ELLIPSE


func _apply_ellipse() -> void:
	if ellipse == null:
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
		_night_backdrop_mesh.size = Vector2(NIGHT_BACKDROP_WIDTH, NIGHT_BACKDROP_HEIGHT)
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
		_backdrop_node.position = Vector3(0.0, NIGHT_BACKDROP_CENTRE_Y, NIGHT_BACKDROP_Z) \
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
		_floor_node.visible = sand_on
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
	tick = int(STILL_TICKS[_cursor])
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


func _unhandled_input(event: InputEvent) -> void:
	var key := event as InputEventKey
	if key == null or not key.pressed or key.echo:
		return
	# Shortcuts deliberately avoid F4 / F6 / F7 / F8 / F10 (used by the match HUD) and F1 /
	# F3 / F5 / F9 / F11 / F12 (browser and OS). Letters and Space/arrows only.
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
		KEY_O: toggle_hud()
		KEY_P: capture_sheet()
		KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6:
			still_at(int(key.keycode - KEY_1))
		KEY_LEFT: step_frame(-1)
		KEY_RIGHT: step_frame(1)
		_: return
	get_viewport().set_input_as_handled()

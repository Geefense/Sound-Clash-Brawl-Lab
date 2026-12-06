class_name Arena3D
extends Node3D
## 3D Sound Clash yard presentation (AGENTS.md §9 item 43–45).
##
## Presentation only. The authoritative fight still runs in the 2D `BaseFighter` bodies —
## hitboxes, hurtboxes, push separation, input buffering, beat judgement, the round clock and
## the Patois callouts are untouched. This node mirrors both fighters onto a 3D fighting
## plane, builds the sand yard out of real geometry, and lights it with a DirectionalLight3D
## sun, one shadowless directional fill and one shadowless omni rim for Afternoon, Sunset and
## Night. STEP 2 (2026-11-27) deleted every stage SpotLight3D: the illustrated beach is lit by
## the sun and the ambient, never by a coloured beam hung over the sand.
##
## Layout: 140 px = 1 m, the 2D floor line (y 600) is world y 0, the stage centre (x 640) is
## world x 0. The fighters stay on the z 0 plane (classic 2.5D): only x/y move, the stage
## gains real depth behind them.
##
## WebGL2: gl_compatibility-safe meshes, shaders and lights only. No GPU particles, no
## screen-space effects, no SDFGI/SSAO/volumetric fog; contact shadows are soft quads and
## the speaker cones are scaled on the beat.

const PX_PER_M := 140.0
const FLOOR_PX := 600.0
const CENTER_PX := 640.0
const STAGE_LEFT_PX := 70.0
const STAGE_RIGHT_PX := 1210.0

const CAMERA_FOV := 30.0
## PART XXIII B2 (2026-12-06): the wide Night stage. 4.10 m framed the fighters at ~70 % of the
## frame height, which left no room for a jump: the airborne crown was 255 px ABOVE the top of
## the frame (and 350 px above the LEDs), so the mic vanished under the HUD at every apex. The
## lens now sits at 6.45 m and 1.33 m high, which draws a 1.542 m fighter at 321 px — 44.6 %
## of the frame height — with his soles at row 637, and a 0.75 m jump's crown at row 173: 25 px
## below the lowest pixel of the top HUD (the round pips at 148) and 77 px below the LED band.
## The full arithmetic, and the 52–55 % request this cannot meet, is in the Stage B report.
const CAMERA_DISTANCE := 6.45
## Horizontal padding the framing dolly keeps outside the two bodies, metres. 0.36 m (≈107 px at
## the steady distance) replaced 0.55 m in PART B commit 5: the old pad was what pinned the
## neutral camera at 4.45 m even after CAMERA_DISTANCE came down, so the fighters never actually
## got closer. 0.36 m still leaves a fist and a hat in frame at max spacing — the 12 px stacked
## clearance audit is unchanged and still runs at every pairing.
const CAMERA_FRAME_PADDING := 0.36
## Framing dolly ceiling: when the fighters spread to the stage bounds the lens eases back
## just enough to keep both bodies (head, hips, feet) inside the frame. Neutral spacing never
## leaves `CAMERA_DISTANCE`, so the tighter default is what the player sees in a normal
## exchange.
const CAMERA_MAX_DISTANCE := 9.6
const CAMERA_HEIGHT := 1.33
const CAMERA_FOLLOW := 7.0
## PART XXIII B3: the jump lock. From the takeoff of ANY fighter until every fighter is back on
## the sand, the lens holds its height, its dolly and its fov: no vertical lurch, no punch zoom,
## no re-framing mid-arc. The arc is solved to fit at the lock distance before it starts (the
## neutral dolly already contains a 0.75 m jump with 30 px of HUD margin), so the lock never has
## to move to avoid clipping. Release: every body grounded and out of `State.JUMP`, a K.O., a
## round reset, or this hard ceiling — a fighter that is somehow left airborne can never hold the
## camera hostage for the rest of the round.
const JUMP_LOCK_MAX_SECONDS := 3.0
## Above this lift (metres of sole above the sand) a jumper is "in the air" for the lock, which
## keeps a one-tick landing blip from re-arming it.
const JUMP_LOCK_LIFT_M := 0.02
## PART XXI P1 (2026-12-05) — the lens pans the WHOLE stage. These were ±1.78 m, the centred
## strip the single-layer 2D stage art could show; the playable stage is ±4.07 m
## (`STAGE_LEFT_PX`/`STAGE_RIGHT_PX` at `PX_PER_M`). With the old clamp, any brawl that drifted
## to a wall left the camera two metres behind the pair: they were drawn toward that wall, and
## the framing dolly below — which measured its half-span from the CLAMPED camera — queued out to
## 6.7 m to keep them in frame, shrinking both bodies to ~61 % (the owner's "drifting and shrinking
## into the left corner"). Reaching the stage bounds lets `_camera_x` always sit on the pair, so
## the dolly below now only answers their own spread.
const CAMERA_MIN_X := (STAGE_LEFT_PX - CENTER_PX) / PX_PER_M
const CAMERA_MAX_X := (STAGE_RIGHT_PX - CENTER_PX) / PX_PER_M

## Commit 5: how much extra energy the existing spots take at a full eruption peak.
## STEP 2 (2026-11-27): with no stage spots left there is no light to pump, so the eruption
## envelope is kept as a readout only (`light_pump()`), never as a light write.

const MAX_BURSTS := 4
const NOTE_SPARK := 0.35
const NOTE_HEAVY := 1.0

const MODEL_SCRIPT := preload("res://scripts/fighters/FighterModel3D.gd")
## The background set's placement rules (fix pass 2026-11-27, commit 2). `StageLayout` owns
## the depths, the mirrored X, the frame clamp and the perspective compensation; this node
## only feeds it the measured prop sizes and applies what it returns.
const LAYOUT_SCRIPT := preload("res://scripts/stages/StageLayout.gd")
## PART M (2026-11-27): the programmer-art rails are gone. The beach yard is the illustrated
## backdrop, the sand the fighters stand on, the thatched shack and the two towers — nothing
## else. The crowd barrier (two rails and nine posts), the horizon band and the four-piece
## lighting truss were deleted with their constants; the SpotLights that lit the yard are
## lights, not geometry, and stay.
const BILLBOARD_SCRIPT := preload("res://scripts/fighters/FighterBillboard3D.gd")
## `&fighter=2d` draws these two through the 2D billboard. L!kkle Moore is deliberately not
## listed: his sprite set is placeholder art and his 3D body stays the shipped look.
const FIGHTER_2D_KEYS: Array[StringName] = [&"feedback", &"lickshot"]
const CROWD_SCRIPT := preload("res://scripts/stages/CrowdController3D.gd")
const BOOTH_SCRIPT := preload("res://scripts/stages/DJBooth3D.gd")
const BURST_SCRIPT := preload("res://scripts/stages/MusicNoteBurst.gd")
const CONTACT_SHADOW := preload("res://assets/shaders/contact_shadow.gdshader")
const SKY_SHADER := preload("res://assets/shaders/sky_gradient.gdshader")
const SUN_SHADER := preload("res://assets/shaders/sun_disc.gdshader")
const PARALLAX_SHADER := preload("res://assets/shaders/night_plate_parallax.gdshader")

## PART M: the three illustrated beach backdrops, swapped with the time-of-day preset. They
## are mounted on the ONE big quad that used to carry the gradient (`SkyBackdrop`), so the
## camera-clearance and backdrop-coverage audits keep measuring the same object.
##
## Size and depth are derived, not guessed. The lens dollies out to `CAMERA_MAX_DISTANCE`
## (9.0 m) when the fighters spread, and leans up to ~5.7°, so at the quad's plane the widest
## required half-width is tan(15°) × (9.0 + 15.0) × 16/9 + tan(5.7°) × 24 ≈ 13.8 m. 30 × 16.875
## (16:9, undistorted) leaves a metre of margin on every side at the stacked extreme.
##
## Vertically the art is aligned to the FLOOR SEAM by measurement, not by eye. The quad runs
## −5.89…10.985 m, so the illustration's foam line (row 0.66) lands at world Y −0.1525 m, and
## the ray through the sand floor's far edge (z −12.5, y 0) crosses this plane at −0.150 m.
## The two agree to 2.5 mm: the 3D sand ends exactly where the painted surf begins, which is
## the beach's own waterline, so there is no grey band, no floating horizon and no colour
## cliff to hide — and the 0.46 m of slack under the quad still covers the frame at the
## widest dolly-out (camera distance 9.0 m).
const BACKDROP_SIZE := Vector2(30.0, 16.875)
const BACKDROP_CENTRE := Vector3(0.0, 2.55, -15.0)
## Texture row the art's shoreline sits on, 0 = top of the image, 1 = bottom. Measured from
## the three delivered files (the foam line is at 0.658–0.662 of the height in all three).
const BACKDROP_SHORE_ROW := 0.66

## The three round rigs. Every value is pushed into real scene objects: the DirectionalLight3D
## sun, the shadowless camera fill, the shadowless omni rim and the sand albedo. Nothing here
## is a full-screen tint and nothing here hangs a coloured beam over the beach.
const PHASES := [
	# AFTERNOON — vibrant Jamaican midday. A high, hard golden key (#FFD27A) over a tropical
	# blue zenith (#1E6FD9) that fades through a light blue mid band into a pale golden haze
	# horizon (#FFE7B0). The sand sits warm and bright under it, and the spots rest.
	{
		"name": "Afternoon Sun",
		"backdrop": "res://assets/stages/stage_afternoon.jpg",
		"sky_top": Color(0.118, 0.435, 0.851, 1.0),
		"sky_mid": Color(0.42, 0.68, 0.96, 1.0),
		"sky_bottom": Color(1.0, 0.906, 0.690, 1.0),
		"sky_haze": Color(1.0, 0.945, 0.760, 1.0),
		"sky_mid_point": 0.52,
		"haze_height": 0.22,
		"haze_strength": 0.45,
		"sun_colour": Color(1.0, 0.824, 0.478, 1.0),
		"sun_energy": 2.05,		"sun_rotation": Vector3(-52.0, -34.0, 0.0),
		"ambient": Color(0.44, 0.60, 0.90, 1.0),
		"ambient_energy": 0.55,
		"fill_colour": Color(0.62, 0.78, 1.0, 1.0),
		"fill_energy": 0.30,
		"fog": Color(0.93, 0.94, 0.96, 1.0),
		"fog_density": 0.0026,
		"sand": Color(0.80, 0.64, 0.40, 1.0),
		"mound": Color(0.72, 0.55, 0.33, 1.0),
		"horizon": Color(0.86, 0.86, 0.80, 1.0),
		"spot_colour": Color(1.0, 0.94, 0.80, 1.0),
		"rim": Color(1.0, 0.85, 0.52, 1.0),
		"rim_energy": 0.85,
		# Commit 3: the fighter cel rim per preset. Warm cream against a blue afternoon sky,
		# so the body's edge separates without fighting the key light.
		"cel_rim": Color(1.0, 0.88, 0.62, 1.0),
		"cel_rim_strength": 0.55,
		"disc": 0.35,
		"disc_colour": Color(1.0, 0.95, 0.78, 1.0),
		"disc_pos": Vector3(-3.4, 3.1, -13.6),
		"disc_size": 4.0,
	},
	# SUNSET — Kingston dusk. A violet zenith (#3B1D6E) through a crimson band (#D6336C) into
	# an orange horizon (#FF7A1A), a low warm sun (#FF9A4D) at 10° elevation and a hot
	# orange-red rim (#FF5A36). The sand burns warm and the fog goes amber.
	{
		"name": "Golden Hour / Sunset Clash",
		"backdrop": "res://assets/stages/stage_sunset.jpg",
		"sky_top": Color(0.231, 0.114, 0.431, 1.0),
		"sky_mid": Color(0.839, 0.200, 0.424, 1.0),
		"sky_bottom": Color(1.0, 0.478, 0.102, 1.0),
		"sky_haze": Color(1.0, 0.640, 0.340, 1.0),
		"sky_mid_point": 0.46,
		"haze_height": 0.30,
		"haze_strength": 0.55,
		"sun_colour": Color(1.0, 0.604, 0.302, 1.0),
		"sun_energy": 1.75,
		"sun_rotation": Vector3(-10.0, -66.0, 0.0),
		"ambient": Color(0.66, 0.34, 0.52, 1.0),
		"ambient_energy": 0.50,
		"fill_colour": Color(0.78, 0.44, 1.0, 1.0),
		"fill_energy": 0.42,
		"fog": Color(0.98, 0.50, 0.34, 1.0),
		"fog_density": 0.0115,
		"sand": Color(0.86, 0.56, 0.32, 1.0),
		"mound": Color(0.78, 0.47, 0.26, 1.0),
		"horizon": Color(0.95, 0.55, 0.30, 1.0),
		"spot_colour": Color(1.0, 0.62, 0.30, 1.0),
		"rim": Color(1.0, 0.353, 0.212, 1.0),
		"rim_energy": 1.45,
		# Hot amber edge against the crimson band: the fighter reads as a silhouette lit from
		# behind instead of dissolving into the sunset.
		"cel_rim": Color(1.0, 0.62, 0.30, 1.0),
		"cel_rim_strength": 1.05,
		"disc": 1.0,
		"disc_colour": Color(1.0, 0.62, 0.26, 1.0),
		"disc_pos": Vector3(3.2, 1.30, -13.6),
		"disc_size": 7.0,
	},
	# NIGHT — deep indigo dancehall night. A cool moon key (#6F8CFF) at low energy casts the
	# fighters' crisp shadow and is the brightest light in the yard; the warm moonlit sand and
	# the ambient carry the rest. STEP 2 removed the four coloured stage beams this preset used
	# to lean on (they painted magenta/cyan pools over a painted beach), so the moon key is
	# raised from 0.16 to 0.85 to keep the 2:1 key-to-ambient ratio the fighters need.
	{
		"name": "Late-Night Sound Clash",
		"backdrop": "res://assets/stages/stage_night.jpg",
		"sky_top": Color(0.027, 0.043, 0.180, 1.0),
		"sky_mid": Color(0.090, 0.075, 0.280, 1.0),
		"sky_bottom": Color(0.165, 0.106, 0.369, 1.0),
		"sky_haze": Color(0.24, 0.18, 0.50, 1.0),
		"sky_mid_point": 0.50,
		"haze_height": 0.24,
		"haze_strength": 0.38,
		"sun_colour": Color(0.435, 0.549, 1.0, 1.0),
		"sun_energy": 0.85,
		"sun_rotation": Vector3(-64.0, 150.0, 0.0),
		"ambient": Color(0.12, 0.14, 0.34, 1.0),
		"ambient_energy": 0.34,
		"fill_colour": Color(0.28, 0.48, 1.0, 1.0),
		"fill_energy": 0.50,
		"fog": Color(0.05, 0.07, 0.19, 1.0),
		"fog_density": 0.019,
		# PART M (intentional change): the night sand used to be a cold dark indigo, because
		# the gradient sky it sat under was dark. The delivered night illustration is a
		# MOONLIT beach — its foreground sand samples #D9C8A5 — so the floor is re-graded to
		# the art's warm moonlit tone (linear 0.69/0.58/0.38, pulled 12 % down so the moon key
		# and the four beams still do the lighting). Cold sand under a warm beach was the
		# single biggest horizon mismatch this pass fixes.
		"sand": Color(0.61, 0.51, 0.34, 1.0),
		"mound": Color(0.53, 0.44, 0.29, 1.0),
		"horizon": Color(0.14, 0.13, 0.30, 1.0),
		"spot_colour": Color(0.35, 0.85, 1.0, 1.0),
		"rim": Color(0.26, 0.92, 1.0, 1.0),
		"rim_energy": 1.60,
		# Cyan edge against the indigo night. It burns hardest here because the sky is darkest
		# and the fighters have to stay readable between the stage beams.
		"cel_rim": Color(0.42, 0.90, 1.0, 1.0),
		"cel_rim_strength": 1.30,
		"disc": 0.0,
		"disc_colour": Color(0.6, 0.8, 1.0, 1.0),
		"disc_pos": Vector3(-3.4, 3.1, -13.6),
		"disc_size": 4.0,
	},
]

var camera: Camera3D
var world_env: WorldEnvironment
var sun: DirectionalLight3D
var fill: DirectionalLight3D
var rim: OmniLight3D
## STEP 2 (2026-11-27): the four coloured stage SpotLight3Ds are GONE. The yard is lit by the
## sun, the shadowless camera fill and the shadowless omni rim — three lights, never a coloured
## beam over the beach, and every mesh is lit by at most two of them.
## STEP 1 (2026-11-27): the delivered 3D props are gated. The illustrated beach is the stage, so
## the booth and both tower slots are hidden by default; the slots still load, measure and keep
## every anchor and trigger working, they simply draw nothing.
@export var stage_props_enabled: bool = false
## The yard's own surfaces, kept so the phase palette can re-grade them instead of only
## recolouring the light that falls on them.
var sand_material: StandardMaterial3D
var mound_material: StandardMaterial3D
## 132 BPM, the same clock the fighters and the crowd skank on.
const BPM := 132.0
## A delivered tower's beat pulse, relative to its SEATED scale. 1.5 % is the ceiling the
## placement brief allows; the pulse multiplies the seat pass's scale instead of replacing it,
## so the tower never snaps back to its authored 1.9 m on the first beat.
const SPEAKER_PULSE := 0.015
## PART L: the `SPEAKER BOX!` cabinet rattle. A DEDICATED clamp, separate from the 1.5 % beat
## pulse above — 4.5 % of the seated scale, on its own decay, with the two summed and clamped to
## a 6 % total. The tower can therefore never leave the seat it was measured into at load, and
## no finisher can stack a second rattle on top of a live one.
const SPEAKER_RATTLE := 0.045
const SPEAKER_RATTLE_MAX := SPEAKER_PULSE + SPEAKER_RATTLE
const SPEAKER_RATTLE_DECAY := 1.9
var _beat_phase: float = 0.0
## Commit 5: the eruption envelope. With STEP 2 there is no stage spot left to pump, so this is
## now a pure readout (`light_pump()`) of how hard the yard just erupted: no light is created,
## moved, re-parented or re-energised, and `light_count()` never changes.
var _light_pump: float = 0.0
## PART M: the illustrated backdrop material (one `StandardMaterial3D`, unshaded, one texture
## swapped per preset) and the gradient shader kept ONLY as the fallback for a missing file.
## Exactly one of the two is ever bound to `SkyBackdrop`.
var backdrop_material: StandardMaterial3D = null
var sky_material: ShaderMaterial = null
var sun_material: ShaderMaterial
## Path of the backdrop texture actually bound to the quad, so the audit can prove the
## time-of-day preset swapped the ART and not just a tint.
var _backdrop_path: String = ""
var _backdrop_textures: Array[Texture2D] = []

var fighters: Dictionary = {}          # "p1"/"p2" -> BaseFighter
var models: Dictionary = {}            # "p1"/"p2" -> FighterModel3D or FighterBillboard3D
var shadows: Dictionary = {}           # "p1"/"p2" -> MeshInstance3D

## Sound-system slots: two delivered `.glb` towers, one a side (playtest fix 2026-11-24,
## issue 3). The procedural cabinets, baffles, 18" cones, corner brackets, Rasta trim,
## amp/EQ rack and VU LEDs are all deleted — no part of a tower is built in code any more.
var _sound_stacks: Array[PropLoader] = []
## Part 3 commit 8 exports. Inward yaw for the stage-side slots; the mirror flag is off, so the
## delivered tower fills only the jamaican slot and `rasta_speaker.glb` stays empty; and the
## 1.5 %-capped 132 BPM pulse, which is presentation only.
@export var speaker_inward_yaw_degrees: float = 12.0
@export var mirror_into_empty_rasta_slot: bool = false
@export var speaker_pulse: bool = true
## Cel materials worn by the delivered towers, collected once when the slots load.
## `_push_cel_rim` runs on every step of a phase blend, so it reads this cache instead of
## building a fresh array per call.
var _prop_cel_materials: Array[ShaderMaterial] = []
## 3D atmosphere (owner request, 2026-11-22): the DJ booth behind the decks and the
## staggered silhouette crowd. Both are presentation only and are ticked from `_process`.
## `_stage_layout` is what `_place_stage_set()` measured and applied (fix pass commit 2).
var _stage_layout: Dictionary = {}
## Which prop each `StageContactShadow*` quad belongs to, so the per-prop gates below can hide a
## booth shadow without touching the towers' shadows (additive, 2026-11-28: the sprite test asks
## for separate booth and speaker visibility). The all-or-nothing gate above stays authoritative.
var _booth_shadow: MeshInstance3D = null
var _speaker_shadows: Array[MeshInstance3D] = []
var crowd3d: CrowdController3D = null
var dj_booth: DJBooth3D = null
var _pulse: float = 0.0
var _rattle: float = 0.0
var _kick: float = 0.0
## Velocity of the hit-stop punch spring. The lens is impulse-then-spring, never stepped:
## `_update_camera` integrates it every presented frame at 60 fps, so a frozen contact can
## punch the view without the camera ever entering the combat tick.
var _kick_velocity: float = 0.0
## Last punch value written to the lens, read by the audit. Zero is a resting camera.
var camera_punch: float = 0.0
var _shake: float = 0.0
var _camera_x: float = 0.0
## The camera x the follow loop is easing toward, clamped to the stage. The framing dolly measures
## its half-span from THIS, not from the smoothed `_camera_x`: a pan must never inflate the
## half-span while it catches up, or the lens blows out, shrinks both fighters and then pulls back
## in — a per-frame framing pulse driven by the camera's own lag (PART XXI P1).
var _framed_x: float = 0.0
## Exchange lean (Bug 3): a critically damped scalar in radians, clamped to
## `AnimationFeel.CAMERA_YAW_MAX_DEG`, integrated every presented frame. Preallocated state;
## `_yaw_hold` lets the framing audit pin an extreme angle for a few frames.
var _camera_yaw: float = 0.0
var _camera_yaw_velocity: float = 0.0
var _yaw_hold: int = 0
var _camera_distance: float = CAMERA_DISTANCE
var _live_bursts: Array = []
## The fighter cel rim the current preset owns (commit 3), and the accent spring that gives
## a K.O. blow or a special its brief cinematic push. All presentation: the camera is never
## stepped by combat and the fighters' framing distance is computed from these values.
var _cel_rim := Color(1.0, 0.88, 0.62, 1.0)
var _cel_rim_strength := 0.55
var cinematic_accent: float = 0.0
var _accent: float = 0.0
var _accent_velocity: float = 0.0
var _accent_side: int = 0
var _accent_hold: int = 0
## Audit pin for the hit-stop punch, mirroring `_accent_hold`: `hold_camera_pressure()` holds the
## punch at its ceiling for a few presented frames so the yard clearance test can measure the
## true stacked maximum instead of an already-decaying spring.
var _kick_hold: int = 0
## PART XXIII B3: jump-lock state (see `JUMP_LOCK_MAX_SECONDS`). `_jump_lock_distance` is the
## dolly latched at takeoff; `_jump_lock_time` is the safety clock.
var _jump_lock_active: bool = false
var _jump_lock_distance: float = 0.0
var _jump_lock_time: float = 0.0
## Every box `_add_box()` builds (barrier rails and posts, horizon band, truss, fixtures, contact
## shadows). Kept by reference because Godot renames duplicate siblings to anonymous
## `@MeshInstance3D@N`, so the barrier's nine posts cannot be found by name afterwards.
var _yard_solids: Array[MeshInstance3D] = []
## The two pieces of yard the painted Night stage stands down: the playable sand floor and its
## fourteen damp mounds (their far edge would cut the painting's cabinets off at row 0.612).
var _sand_floor: MeshInstance3D = null
var _sand_mounds: Array[MeshInstance3D] = []
## `night_painted` (preview/sprite-test, 2026-12-04): the owner's approved Night painting is the
## WHOLE stage, painted speaker stacks and DJ booth included, so the 3D set and the sand stand
## down while it is on. The plate is a unit quad scaled every presented frame, never re-meshed.
const NIGHT_PAINTED_PATH := "res://assets/stages/stage_night_painted_booth95.png"
## PART XXIII B1 (2026-12-06): the owner's WIDE Night plate, uploaded as `Stage_Night_Wide.png`
## at the repo root and copied verbatim into `assets/stages/stage_night_wide.png` (root copy
## untouched). 1670x941, 1,903,030 B: the same painted set — both stacks, the DJ rack, the
## string lights, the palms — composed further back, with more sky above it and a wide empty
## foreground of sand below. Its cabinets' bases sit on row 0.6854 (measured: the dark-to-sand
## step under both towers at rows 644–645 of 941) and its waterline on row 0.576.
##
## `&stage=wide` (and `&shot=night_painted`, the plain default) shows this plate; `&stage=old`
## restores the 2026-12-04 `stage_night_painted_booth95.png`. `stage_night_alone.png` — the
## clean painting with no set — is a separate profile and is not touched by either.
const NIGHT_WIDE_PATH := "res://assets/stages/stage_night_wide.png"
const NIGHT_WIDE_GROUND_ROW := 0.6854
const NIGHT_WIDE_SHORE_ROW := 0.576
## The painting's own composition, measured off the 1672x941 file (StageLayout holds the same
## numbers for the stage test): the sea line and the ground line the painted stacks, booth and
## sand share.
const NIGHT_PAINTED_GROUND_ROW := 0.713
## In front of the illustrated backdrop plane (z -15.0) with room for the lens lean to swing the
## plate: the plate turns with the camera, so its far corner retreats by half the plate's width
## times sin(lean) — 1.14 m at the widest dolly (9.0 m) and the deepest lean (4° exchange + 2°
## accent). At -14.9 that corner passed behind the 30 m night quad and the backdrop clipped the
## painting's right end mid-exchange (live 2D playtest, 2026-12-03); -13.5 keeps 0.36 m of air.
const NIGHT_PAINTED_PLANE_Z := -13.5
var night_painted_on: bool = false
## Which painted plate the Night stage binds: true = the wide upload, false = the 2026-12-04
## booth95 painting. Default is the wide one; `&stage=old` flips this before the plate is built.
var night_plate_wide: bool = true
var _night_painted_plate: MeshInstance3D = null
var _night_painted_mat: StandardMaterial3D = null
var _night_painted_texture: Texture2D = null
var _night_painted_rows := Vector2.ZERO
## PART XXIX A2 (2026-12-06): the painted-plate parallax PROTOTYPE. Painted px of horizontal
## shift per metre of camera travel at tier weight 1; 0.0 is the shipped, flat paste. Set from
## `&parallax=<px>` (default OFF) or by `set_parallax_strength()` for the headless check.
const PARALLAX_DEFAULT_PX_PER_M := 2.0
const PARALLAX_MAX_PX_PER_M := 6.0
## The sea-and-cabinet strip moves this share of the near tier.
const PARALLAX_TIER_MID := 0.5
## The camera's real travel: `Camera3D` clamps at ±4.07 m around the stage centre.
const PARALLAX_CAMERA_TRAVEL_M := 4.07
## Overscan safety on the widest band shift, so a sampling edge can never reach the border.
const PARALLAX_SAFETY := 1.25
var parallax_px_per_m: float = 0.0
var _parallax_flag_read := false
var _night_painted_shader_mat: ShaderMaterial = null
var _phase_index: int = 0
var _phase_now: Dictionary = {}
var _phase_from: Dictionary = {}
var _phase_to: Dictionary = {}
var _phase_age: float = 0.0
var _phase_duration: float = 0.0
var _rng := RandomNumberGenerator.new()

## Render layers for the light cull. STEP 2 leaves three lights, so the masks are simple: the
## fighters see the sun and the camera fill, the stage sees the sun and the warm rim, and no mesh
## is lit by more than two. (This is also what the Compatibility per-object limit is measured
## against; the old rig needed layer juggling to stay under it.)
const LAYER_FIGHTERS := 1
const LAYER_STAGE := 2


func _ready() -> void:
	_rng.seed = 20261121
	_build_environment()
	_build_camera()
	_build_yard()
	_build_speakers()
	_cache_prop_cel()
	_build_lights()
	_build_dj_booth()
	# Both the towers and the deck exist now, so the set can be measured and placed as one.
	_place_stage_set()
	_build_crowd()
	_apply_phase(PHASES[0])
	# Everything the yard built is stage furniture; the fighters tag themselves when they attach.
	_assign_stage_layers()
	# STEP 1: the delivered props are measured and placed first, then gated. The illustration
	# is the beach, so the default is nothing drawn in front of it.
	_set_stage_props_visible(stage_props_enabled)


# =========================================================================
# Public API
# =========================================================================
func setup(p1: BaseFighter, p2: BaseFighter) -> void:
	fighters = {"p1": p1, "p2": p2}
	for key in fighters:
		var fighter: BaseFighter = fighters[key]
		if fighter == null:
			continue
		var model: Node3D = _make_fighter(fighter)
		models[key] = model
		shadows[key] = _make_contact_shadow()
		model.position = Vector3(px_to_world_x(fighter.global_position.x), 0.0, 0.0)
	_camera_x = px_to_world_x((p1.global_position.x + p2.global_position.x) * 0.5) if p1 != null and p2 != null else 0.0
	_framed_x = clampf(_camera_x, CAMERA_MIN_X, CAMERA_MAX_X)
	_camera_distance = CAMERA_DISTANCE
	camera.position = Vector3(_camera_x, CAMERA_HEIGHT, CAMERA_DISTANCE)
	_apply_mirror_variants()
	# A model built after the preset was selected still gets that preset's rim.
	_push_cel_rim()


## Default FEEDBACK vs FEEDBACK showcase: both sides use the same uploaded 3D mesh, so P2
## gets the alternate cool/gold accent. Only a genuine mirror match is tinted; a different
## opponent keeps its own material.
func _apply_mirror_variants() -> void:
	var p1: BaseFighter = fighters.get("p1")
	var p2: BaseFighter = fighters.get("p2")
	if p1 == null or p2 == null or p1.fighter_key != p2.fighter_key:
		return
	var model := models.get("p2") as FighterModel3D
	if model != null:
		model.set_mirror_variant(true)


## Called by the arena on every FSM transition that has geometry to show.
func spawn_notes(at_px: Vector2, facing: int, heavy: bool) -> void:
	var at := px_to_world(at_px)
	var power := NOTE_HEAVY if heavy else NOTE_SPARK
	var angle := 0.0 if facing >= 0 else PI
	_spawn_burst(at, power, angle)


func spawn_spark(at_px: Vector2, style: StringName = &"hit") -> void:
	var at := px_to_world(at_px)
	var power := NOTE_SPARK
	if style == &"hit_onbeat" or style == &"parry" or style == &"slam":
		power = 0.7
	_spawn_burst(at, power, 0.0)


func spawn_strike_arc(at_px: Vector2, facing: int, heavy: bool) -> void:
	var at := px_to_world(at_px)
	_spawn_burst(at, NOTE_SPARK if not heavy else 0.7, 0.0 if facing >= 0 else PI)


## Bass thump: the subwoofer cones visibly punch out of the cabinets and settle back.
func pulse_speakers(strength: float = 1.0) -> void:
	_pulse = maxf(_pulse, clampf(strength, 0.0, 2.0))


## The `SPEAKER BOX!` cabinet rattle: one bounded pulse, separate from the beat pulse, that
## decays on its own clock. It is a scalar on the slot's seated scale — nothing inside the
## imported mesh is animated and nothing is allocated.
func speaker_rattle(strength: float = 1.0) -> void:
	_rattle = maxf(_rattle, clampf(strength, 0.0, 1.0))


## The rattle's current contribution, 0…SPEAKER_RATTLE (headless checks read this).
func speaker_rattle_amount() -> float:
	return clampf(_rattle * _rattle, 0.0, 1.0) * SPEAKER_RATTLE


## World anchor of the delivered cabinet's cone: the centre of the tower's measured world AABB
## at 55 % of its height, which is where the painted woofer actually sits. Falls back to a point
## in front of the left tower when no model is delivered, so a caller never gets a zero vector.
func speaker_cabinet_anchor() -> Vector3:
	for slot in _sound_stacks:
		if slot == null or slot.model == null:
			continue
		var box := _meshes_world_aabb(slot.model)
		if box.size != Vector3.ZERO:
			var centre := box.get_center()
			return Vector3(centre.x, box.position.y + box.size.y * 0.55, centre.z)
	return Vector3(-stage_speaker_x(), 1.4, stage_speaker_z())


## The `SPEAKER BOX!` punch-in. It borrows the SAME clamped cinematic accent the 9-pairing
## framing audit already exercises (`CAMERA_ACCENT_MAX`: dolly, yaw and FOV) at 0.80 of its
## range, plus a hair of the hit-stop kick, which rides the one-total FOV ceiling. It therefore
## cannot invent a tighter lens than the one the audits proved, and it changes no hit-stop.
func speaker_box_punch(side: int = 0) -> void:
	accent_camera(side, 0.80)
	hit_kick(0.35)


## Put the lens and the cabinet back at rest after a warm-up pass or an audit: the finisher can
## never leave a decaying accent on the boot frame.
func speaker_box_reset() -> void:
	_accent = 0.0
	_accent_velocity = 0.0
	_accent_hold = 0
	_kick = 0.0
	_kick_velocity = 0.0
	_kick_hold = 0
	_rattle = 0.0
	_update_speakers(0.0)
	_update_camera(0.0)


## Heavy contact / KO / knockdown: a brief subtle zoom-in plus camera shake. Hit-stop itself
## stays in the combat FSM — this never freezes or changes simulation time.
func hit_kick(strength: float = 1.0) -> void:
	_kick = maxf(_kick, clampf(strength, 0.0, AnimationFeel.CAMERA_PUNCH_MAX))
	_shake = maxf(_shake, clampf(strength, 0.0, 1.4) * 0.045)


## Hit-stop camera punch: a tiny FOV/offset impulse sized by how long the contact froze the
## fight, carried back to rest by a damped scalar spring. Purely presentational — the ticks
## still belong to `BaseFighter`, and nothing here can move a fighter or a hitbox.
func hitstop_punch(stop_frames: int, strength: float = 1.0) -> void:
	var punch := AnimationFeel.camera_punch(stop_frames) * clampf(strength, 0.2, 1.4)
	if punch <= 0.0:
		return
	_kick = minf(AnimationFeel.CAMERA_PUNCH_MAX, maxf(_kick, punch))


## Round-winning K.O. blow / special activation: a brief clamped zoom-and-angle accent.
## It composites with the exchange lean and the hit-stop punch through one clamped total
## (`_update_camera`), decays on its own critically damped spring, and can never change the
## hit-stop's length or the input timing — it reads neither. `side` +1 leans toward P1's
## side of the frame, −1 toward P2's, 0 stays centred.
func accent_camera(side: int = 0, strength: float = 1.0) -> void:
	var want := clampf(strength, 0.0, 1.0) * AnimationFeel.CAMERA_ACCENT_MAX
	_accent = maxf(_accent, want)
	_accent_side = 0 if absi(side) > 1 else side
	_accent_hold = AnimationFeel.CAMERA_ACCENT_HOLD_FRAMES


## Hold the accent at its peak for `frames` presented frames, for the framing audit. `side`
## is passed through so the audit can exercise the accent's own ±yaw and not just its dolly:
## side +1 leans toward P1's side of the frame, −1 toward P2's, 0 stays centred.
func hold_cinematic_accent(strength: float = 1.0, frames: int = 3, side: int = 0) -> void:
	_accent = clampf(strength, 0.0, 1.0) * AnimationFeel.CAMERA_ACCENT_MAX
	_accent_velocity = 0.0
	_accent_side = clampi(side, -1, 1)
	_accent_hold = maxi(1, frames)


## The accent currently written to the lens; 0 is a resting camera.
func camera_accent() -> float:
	return cinematic_accent


func apply_phase(index: int, duration: float = 0.0) -> void:
	_phase_index = clampi(index, 0, PHASES.size() - 1)
	_phase_from = _phase_now.duplicate()
	var target: Dictionary = PHASES[_phase_index]
	_phase_to = target.duplicate()
	_phase_age = 0.0
	_phase_duration = maxf(duration, 0.0)
	if _phase_now.is_empty() or _phase_duration <= 0.0:
		_apply_phase(_phase_to)


func phase_name() -> String:
	var target: Dictionary = PHASES[_phase_index]
	return String(target["name"])


func active_bursts() -> int:
	_live_bursts = _live_bursts.filter(func(node): return is_instance_valid(node) and not node.is_queued_for_deletion())
	return _live_bursts.size()


# =========================================================================
# Active atmosphere — DJ booth and staggered crowd (owner request, 2026-11-22)
# =========================================================================
## One cue in, one coordinated reaction out. `TestArena` forwards the combat events it
## already receives (HIT_LANDED, HEAVY_HIT, KNOCKDOWN, K.O., VICTORY, plus DJ tags and Hype
## surges); nothing about the fight, the hitboxes or the audio is changed here.
## `side` 0 = P1's left corner, 1 = P2's right corner, −1 = a neutral roar.
func notify_combat_event(kind: StringName, side: int = -1, on_beat: bool = false) -> void:
	if dj_booth != null:
		dj_booth.react(kind, side)
	if crowd3d != null:
		crowd3d.react(kind, side)
	# Commit 5: the eruption is reserved for the moments the yard actually loses it — a big
	# impact, a heavy that landed on the beat, a special, a knockdown, the K.O. and a Hype
	# surge. Energy is READ from the hype meters (`_hype_energy()`), never written back, so
	# the Crowd Hype rules are untouched.
	var erupt := false
	match kind:
		&"heavy_hit", &"knockdown", &"ko", &"victory", &"hype", &"special":
			erupt = true
		&"hit":
			erupt = on_beat
	if erupt:
		if crowd3d != null:
			# A Hype surge and a special are whole-yard moments; the rest keep the per-bank
			# reaction `react(kind, side)` just cued and let the eruption add the jump on top.
			crowd3d.erupt(_hype_energy(), kind == &"hype" or kind == &"special")
		_light_pump = 1.0


## Highest hype meter in the match as 0–1. Read-only: the eruption scales with the crowd's
## own reading of the fight and can never award, spend or clamp hype.
func _hype_energy() -> float:
	var best := 0.0
	for key in fighters:
		var fighter: BaseFighter = fighters[key]
		if fighter != null:
			best = maxf(best, float(fighter.hype) / float(maxi(BaseFighter.HYPE_MAX, 1)))
	return clampf(best, 0.0, 1.0)


## Current eruption pump applied to the existing spots, 0–1.
func light_pump() -> float:
	return _light_pump


## 132 BPM downbeat: the DJs nod, the mixer keeps moving even in a quiet moment, and the
## night stage beams re-lock their pulse to the real beat clock (Bug 5).
func beat_pulse() -> void:
	_beat_phase = 0.0
	if dj_booth != null:
		dj_booth.nod()


## Scalar beat envelope, 1.0 on the downbeat and decaying across the beat. The night spots'
## energy rides this, so the yard breathes with the music without a single allocation.
func stage_pulse() -> float:
	return exp(-fposmod(_beat_phase, 1.0) * 3.0)


## Beat clock + eruption envelope only. With no stage spots left there is no light to drive,
## so this writes no light energy at all: the sun, the fill and the rim hold the preset values
## every frame, which is what keeps the beach's lighting steady and natural.
func _update_stage_lights(delta: float) -> void:
	_beat_phase = fposmod(_beat_phase + delta * BPM / 60.0, 1.0)
	_light_pump = maxf(0.0, _light_pump - delta * 1.6)


## Every light the yard currently draws, for the Web per-object light-limit audit.
func light_count() -> int:
	var n := 0
	for node in find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if light != null and light.visible and light.light_energy > 0.0:
			n += 1
	return n


func directional_light_count() -> int:
	var n := 0
	for node in find_children("*", "DirectionalLight3D", true, false):
		var light := node as DirectionalLight3D
		if light != null and light.visible and light.light_energy > 0.0:
			n += 1
	return n


## Compatibility's ceiling for lights affecting one object (`rendering/limits/opengl/
## max_lights_per_object`, 8 by default). The Web preset runs this renderer.
static func max_lights_per_object() -> int:
	return int(ProjectSettings.get_setting("rendering/limits/opengl/max_lights_per_object", 8))


## STEP 2: the coloured stage spots and their coloured pools are gone, so a reader that asks for
## one gets exactly zero. Kept as a named readout so "no beam is over the beach" is assertable.
func stage_spot_count() -> int:
	var n := 0
	for node in find_children("*", "SpotLight3D", true, false):
		if node is SpotLight3D:
			n += 1
	return n


func crowd_count() -> int:
	return crowd3d.count() if crowd3d != null else 0


func dj_count() -> int:
	return dj_booth.dj_count() if dj_booth != null else 0


## Real triangle cost of everything this pass added to the yard, measured from the meshes
## that were actually built. The headless check keeps it under 15 000.
func atmosphere_triangles() -> int:
	var total := 0
	if crowd3d != null:
		total += crowd3d.triangle_count()
	if dj_booth != null:
		total += dj_booth.triangle_count()
	return total


## 2026-12-04 (`&perf=1` preload/warm): every 2D fighter billboard draws each of its drawings
## once, behind the LOADING overlay, so no first-use texture upload or material compile can land
## in the middle of a round. Returns how many drawings were drawn. 3D bodies are skipped: their
## clips are warmed by `_warm_clips()` already.
func warm_fighter_billboards() -> int:
	var steps := 0
	for key in models:
		var art := models[key] as FighterBillboard3D
		if art == null or not is_instance_valid(art):
			continue
		steps += await art.warm_drawings()
	return steps


func model_for(fighter: BaseFighter) -> Node3D:
	for key in models:
		if fighters.get(key) == fighter:
			var model: Node3D = models[key]
			return model
	return null


## Height of the fighter on screen as a fraction of the 720 px frame, measured by projecting
## the feet and head through the live Camera3D (headless-safe).
func screen_fraction() -> float:
	var probe: Node3D = null
	for key in models:
		probe = models[key]
		break
	if probe == null or camera == null:
		return 0.0
	var height := 1.55
	if probe.get("model_height") != null:
		height = float(probe.get("model_height"))
	var at := Vector3(_camera_x, 0.0, 0.0)
	var feet := camera.unproject_position(at)
	var head := camera.unproject_position(at + Vector3(0.0, height, 0.0))
	var frame := float(get_viewport().get_visible_rect().size.y)
	return absf(feet.y - head.y) / maxf(frame, 1.0)


func camera_distance() -> float:
	return _camera_distance if camera != null else 0.0


## Presentation bridge: a 2D arena point (the space `BaseFighter` uses — 1280×720 with the
## floor line at y 600) as a point on the 3D fighting plane. Read-only; no camera state is
## touched, so the framing and yard-clearance audits are unaffected.
func world_point_of(p: Vector2) -> Vector3:
	return Vector3(px_to_world_x(p.x), maxf(0.0, (FLOOR_PX - p.y) / PX_PER_M), 0.0)


## Frames the exchange lean for the framing audit: hold `deg` for `frames` presented frames.
func hold_exchange_yaw(deg: float, frames: int = 2) -> void:
	_camera_yaw = deg_to_rad(deg)
	_camera_yaw_velocity = 0.0
	_yaw_hold = maxi(1, frames)


## The exchange lean currently written to the lens, degrees.
func exchange_yaw_deg() -> float:
	return rad_to_deg(_camera_yaw)


## Framing audit: hold every pressure the lens can carry AT ONCE at its ceiling — the exchange
## lean, the cinematic accent (dolly + its own yaw, with the side it leans toward) and the
## hit-stop punch — so the yard clearance test can measure the true stacked worst case instead
## of three springs already decaying at different rates. Presentational test hook only, same
## contract as `hold_exchange_yaw`; nothing in the game calls it.
func hold_camera_pressure(yaw_deg: float, accent: float = 1.0, side: int = 0,
		punch: float = 1.0, frames: int = 2) -> void:
	hold_exchange_yaw(yaw_deg, frames)
	_accent = clampf(accent, 0.0, 1.0) * AnimationFeel.CAMERA_ACCENT_MAX
	_accent_velocity = 0.0
	_accent_side = clampi(side, -1, 1)
	_accent_hold = maxi(1, frames)
	_kick = clampf(punch, 0.0, AnimationFeel.CAMERA_PUNCH_MAX)
	_kick_velocity = 0.0
	_kick_hold = maxi(1, frames)


## World-space AABBs of everything the lens must never enter, for the yard clearance audit:
## every crowd rig, the DJ booth and both filled prop slots. The crowd's depth "tiers" are a
## per-row Y offset, not riser geometry, so the rigs themselves are the only volume there is
## to hit — and with the rigs off (PART M) the furniture is the shack and the towers.
## Allocated on call — audit only, never per frame.
func camera_obstacles() -> Array[AABB]:
	var out: Array[AABB] = []
	if crowd3d != null:
		for model in crowd3d.model_slots():
			_append_bounds(out, model)
	# The boxes the yard still builds (contact shadows and the sand mounds are below the lens's
	# reach, so nothing but the props and the booth is a real volume any more). Kept by
	# reference in `_yard_solids` because Godot renames duplicate siblings.
	for solid in _yard_solids:
		_append_bounds(out, solid)
	_append_bounds(out, dj_booth)
	for slot in _sound_stacks:
		if slot != null:
			_append_bounds(out, slot.model)
	return out


## The sky backdrop's world centre — its quad faces +Z, unrotated, so its plane is `z`.
func backdrop_centre() -> Vector3:
	var sky := get_node_or_null("SkyBackdrop") as MeshInstance3D
	return sky.global_position if sky != null else Vector3.ZERO


## Half the sky backdrop's width and height, so a ray can be tested against the visible rect.
func backdrop_half_extent() -> Vector2:
	var sky := get_node_or_null("SkyBackdrop") as MeshInstance3D
	if sky == null or not (sky.mesh is QuadMesh):
		return Vector2.ZERO
	return (sky.mesh as QuadMesh).size * 0.5


func _append_bounds(out: Array[AABB], root_node: Node) -> void:
	var box := _meshes_world_aabb(root_node)
	if box.size != Vector3.ZERO:
		out.append(box)


## Union of `root_node`'s own mesh box (when it is one) and every mesh box beneath it, in world
## space. Rest-pose AABBs for skinned rigs: the crowd's animation never leaves its own body
## volume by more than a hand, and the audit only needs the volume the lens must stay out of.
func _meshes_world_aabb(root_node: Node) -> AABB:
	var out := AABB()
	var first := true
	if root_node == null:
		return out
	var meshes: Array[Node] = []
	if root_node is MeshInstance3D:
		meshes.append(root_node)
	meshes.append_array(root_node.find_children("*", "MeshInstance3D", true, false))
	for child in meshes:
		var mi := child as MeshInstance3D
		if mi == null or mi.mesh == null:
			continue
		var box: AABB = mi.global_transform * mi.mesh.get_aabb()
		out = box if first else out.merge(box)
		first = false
	return out


## True while this fighter is in any attack phase: that is the side the lens leans toward.
func _is_exchanging(fighter: BaseFighter) -> bool:
	if fighter == null:
		return false
	return fighter.state == BaseFighter.State.ATTACK_STARTUP \
		or fighter.state == BaseFighter.State.ATTACK_ACTIVE \
		or fighter.state == BaseFighter.State.ATTACK_RECOVERY


# =========================================================================
# Per-frame mirror of the 2D simulation
# =========================================================================
func _process(delta: float) -> void:
	_pulse = move_toward(_pulse, 0.0, delta * 4.2)
	_rattle = move_toward(_rattle, 0.0, delta * SPEAKER_RATTLE_DECAY)
	# Scalar spring decay for the hit-stop punch (never a stepped or linear falloff).
	if _kick_hold > 0:
		_kick_hold -= 1
		_kick_velocity = 0.0
	else:
		var kick_step: Array = AnimationFeel.spring_scalar_step(_kick, _kick_velocity, 0.0,
			clampf(delta, 0.0001, 1.0 / 30.0), AnimationFeel.CAMERA_PUNCH_STIFFNESS,
			AnimationFeel.CAMERA_PUNCH_DAMPING)
		_kick = kick_step[0]
		_kick_velocity = kick_step[1]
		if absf(_kick) < 0.0002:
			_kick = 0.0
			_kick_velocity = 0.0
	# Cinematic accent spring (K.O. / special). Same impulse-then-spring contract as the
	# punch: integrated every presented frame, clamped to CAMERA_ACCENT_MAX, never stepped by
	# the combat tick.
	if _accent_hold > 0:
		_accent_hold -= 1
	else:
		var accent_step: Array = AnimationFeel.spring_scalar_step(_accent, _accent_velocity,
			0.0, clampf(delta, 0.0001, 1.0 / 30.0), AnimationFeel.CAMERA_ACCENT_STIFFNESS,
			AnimationFeel.CAMERA_ACCENT_DAMPING)
		_accent = clampf(float(accent_step[0]), 0.0, AnimationFeel.CAMERA_ACCENT_MAX)
		_accent_velocity = float(accent_step[1])
		if absf(_accent) < 0.0002:
			_accent = 0.0
			_accent_velocity = 0.0
	_shake = move_toward(_shake, 0.0, delta * 3.0)
	_update_phase(delta)
	_update_camera(delta)
	_update_fighters()
	_update_speakers(delta)
	_update_crowd(delta)
	_update_stage_lights(delta)


func _update_camera(delta: float) -> void:
	var p1: BaseFighter = fighters.get("p1")
	var p2: BaseFighter = fighters.get("p2")
	if p1 != null and p2 != null:
		var mid := (p1.global_position.x + p2.global_position.x) * 0.5
		var target := clampf(px_to_world_x(mid), CAMERA_MIN_X, CAMERA_MAX_X)
		_framed_x = target
		_camera_x = lerpf(_camera_x, target, 1.0 - exp(-CAMERA_FOLLOW * delta))
		# PART XXI P1: the dolly below is solved about `_framed_x`, so the drawn size never
		# depends on how far the pan has caught up — which leaves the frame tight by exactly
		# `CAMERA_FRAME_PADDING` (the fist/hat margin). The pan may therefore lag only inside
		# that margin: a round reset, a teleport, or a punch that lands mid-pan takes up the
		# rest of the lateral offset instead of pulling the dolly back (which would change the
		# figure's on-screen size) or cropping a head.
		var lag_limit := CAMERA_FRAME_PADDING * 0.9
		_camera_x = clampf(_camera_x, _framed_x - lag_limit, _framed_x + lag_limit)
	# Framing dolly: keep both bodies inside the horizontal half-angle at their spread, with
	# a margin for fists and hats. At neutral spacing this resolves to the tighter default.
	var view := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1280, 720)
	var aspect := maxf(view.x / maxf(view.y, 1.0), 1.0)
	# Cinematic accent (commit 3), clamped. Its yaw and dolly are added to the required
	# framing distance, so the accent can never crop a fighter: `needed` is the floor the
	# final camera distance may never go below.
	var accent := clampf(_accent, 0.0, AnimationFeel.CAMERA_ACCENT_MAX)
	var accent_yaw := deg_to_rad(AnimationFeel.CAMERA_ACCENT_YAW_DEG) * accent \
		* float(_accent_side)
	# PART XXI P1: the fov this frame will actually be drawn with. The punch and the accent
	# narrow the lens, and a narrow lens at a fixed dolly crops: solving `needed` at the neutral
	# fov let a full punch clip the heads of a pair 520 px apart. At neutral (`_kick` 0) this is
	# exactly `CAMERA_FOV`, so the resting framing is unchanged.
	var total_kick_deg := clampf(_kick * AnimationFeel.CAMERA_PUNCH_FOV_DEG
		+ accent * AnimationFeel.CAMERA_ACCENT_FOV_DEG, 0.0,
		AnimationFeel.CAMERA_PUNCH_MAX * AnimationFeel.CAMERA_PUNCH_FOV_DEG)
	var framed_fov := maxf(CAMERA_FOV - total_kick_deg, 1.0)
	var half_span := 0.0
	half_span = maxf(half_span, absf(px_to_world_x(p1.global_position.x) - _framed_x))
	half_span = maxf(half_span, absf(px_to_world_x(p2.global_position.x) - _framed_x))
	var needed := (half_span + CAMERA_FRAME_PADDING
		+ absf(sin(_camera_yaw + accent_yaw)) * 2.0
		+ accent * AnimationFeel.CAMERA_ACCENT_DOLLY) / (tan(deg_to_rad(framed_fov * 0.5)) * aspect)
	# PART XXIII B3: the jump lock latches the lens for the whole arc. Its clip guard may only
	# WIDEN the dolly, and while it is active the fov is held at neutral so a hit-stop punch
	# cannot zoom in on a jumper and crop him.
	_update_jump_lock(delta, needed, half_span)
	var distance := 0.0
	if _jump_lock_active:
		_camera_distance = _jump_lock_distance
		distance = _jump_lock_distance
		framed_fov = CAMERA_FOV
	else:
		var dist_target := clampf(maxf(CAMERA_DISTANCE, needed), CAMERA_DISTANCE, CAMERA_MAX_DISTANCE)
		_camera_distance = lerpf(_camera_distance, dist_target,
			1.0 - exp(-CAMERA_FOLLOW * delta))
		distance = maxf(_camera_distance - accent * AnimationFeel.CAMERA_ACCENT_DOLLY, needed)
	# Lean a few degrees toward whoever is driving the exchange. The spring is critically
	# damped, so the lens drifts in and out without overshoot or a snap on state changes.
	var yaw_target := 0.0
	var p1_driving := _is_exchanging(p1)
	var p2_driving := _is_exchanging(p2)
	if p1_driving and not p2_driving:
		yaw_target = deg_to_rad(AnimationFeel.CAMERA_YAW_MAX_DEG)
	elif p2_driving and not p1_driving:
		yaw_target = -deg_to_rad(AnimationFeel.CAMERA_YAW_MAX_DEG)
	if _yaw_hold > 0:
		_yaw_hold -= 1
	else:
		# Critically damped scalar, integrated in place: no array, no allocation, and the
		# angle can never leave its 4° clamp.
		var yaw_dt := clampf(delta, 0.0001, 1.0 / 30.0)
		var yaw_accel := (yaw_target - _camera_yaw) * AnimationFeel.CAMERA_YAW_STIFFNESS \
			- _camera_yaw_velocity * AnimationFeel.CAMERA_YAW_DAMPING
		_camera_yaw_velocity += yaw_accel * yaw_dt
		_camera_yaw += _camera_yaw_velocity * yaw_dt
		var yaw_limit := deg_to_rad(AnimationFeel.CAMERA_YAW_MAX_DEG)
		_camera_yaw = clampf(_camera_yaw, -yaw_limit, yaw_limit)
	# No vertical jitter while a jump is locked: "no vertical lurch" covers the whole arc,
	# including a hit that lands on the jumper mid-air.
	var jitter := Vector3(
		_rng.randf_range(-1.0, 1.0) * _shake,
		0.0 if _jump_lock_active else _rng.randf_range(-1.0, 1.0) * _shake * 0.7,
		0.0)
	# ONE clamped total for the lens angle: the exchange lean plus the accent's own bias.
	var yaw_limit := deg_to_rad(AnimationFeel.CAMERA_YAW_MAX_DEG + AnimationFeel.CAMERA_ACCENT_YAW_DEG)
	var yaw_total := clampf(_camera_yaw + accent_yaw, -yaw_limit, yaw_limit)
	# Orbit the focus point by the yaw instead of rotating in place: both fighters stay on
	# the same side of the lens and the framing distance is unchanged.
	camera.position = Vector3(
		_camera_x + sin(yaw_total) * distance + jitter.x,
		CAMERA_HEIGHT + jitter.y,
		cos(yaw_total) * distance)
	camera.rotation = Vector3(0.0, yaw_total, 0.0)
	# The punch is a widening FOV kick plus a hair of vertical offset, both riding the same
	# spring value, so the impulse and its recovery are one smooth arc. The accent adds its
	# own clamped share to the same total, so the two can never stack past the punch ceiling.
	# `total_kick_deg` is the one computed above, so `needed` was solved for this exact lens.
	camera.fov = framed_fov
	camera.h_offset = 0.0
	camera.v_offset = 0.0 if _jump_lock_active else -_kick * AnimationFeel.CAMERA_PUNCH_OFFSET_M
	camera_punch = _kick
	cinematic_accent = accent
	if night_painted_on:
		_place_night_painted_plate()


## PART XXIII B3: is any body mid-jump? Only `State.JUMP` (or a sole clearly off the sand)
## counts — a knockdown launch, a throw or a K.O. arc keeps the ordinary cinematic camera.
func _any_jumping() -> bool:
	for key in fighters:
		var fighter: BaseFighter = fighters[key]
		if fighter == null:
			continue
		if fighter.state == BaseFighter.State.JUMP:
			return true
		if fighter.state in [BaseFighter.State.KNOCKDOWN, BaseFighter.State.KO]:
			continue
		if (FLOOR_PX - fighter.global_position.y) / PX_PER_M > JUMP_LOCK_LIFT_M:
			return true
	return false


## Every fighter back on the sand and out of the jump state: the lock's normal release.
func _all_grounded() -> bool:
	for key in fighters:
		var fighter: BaseFighter = fighters[key]
		if fighter == null:
			continue
		if fighter.state == BaseFighter.State.JUMP:
			return false
		if fighter.state == BaseFighter.State.KO:
			return false
		if fighter.state == BaseFighter.State.KNOCKDOWN:
			continue
		if (FLOOR_PX - fighter.global_position.y) / PX_PER_M > JUMP_LOCK_LIFT_M:
			return false
	return true


## Latch / hold / release the jump lock. `needed` and `half_span` are this frame's framing
## solve, passed in so the lock engages at a dolly that already contains the arc's drift and
## therefore never has to move during it.
func _update_jump_lock(delta: float, needed: float, half_span: float) -> void:
	if _jump_lock_active:
		_jump_lock_time += delta
		if _all_grounded() or _jump_lock_time >= JUMP_LOCK_MAX_SECONDS:
			_jump_lock_active = false
			_jump_lock_time = 0.0
			return
		var guard := _lock_span_distance(half_span)
		if guard > _jump_lock_distance:
			_jump_lock_distance = minf(guard, CAMERA_MAX_DISTANCE)
		return
	if not _any_jumping():
		return
	_jump_lock_active = true
	_jump_lock_time = 0.0
	_jump_lock_distance = clampf(maxf(maxf(_camera_distance, needed), _lock_span_distance(half_span)),
		CAMERA_DISTANCE, CAMERA_MAX_DISTANCE)


## The dolly this frame's horizontal solve already needs. The lock's guard may only ever widen
## to it: the PAN keeps following the pair through the arc, so a jump at neutral spacing grows
## the required half-span by ~0.16 m and never asks for a zoom at all.
func _lock_span_distance(half_span: float) -> float:
	var view := get_viewport().get_visible_rect().size if is_inside_tree() else Vector2(1280, 720)
	var aspect := maxf(view.x / maxf(view.y, 1.0), 1.0)
	return (half_span + CAMERA_FRAME_PADDING) / (tan(deg_to_rad(CAMERA_FOV * 0.5)) * aspect)


## Read by the headless jump-lock audit.
func jump_lock_active() -> bool:
	return _jump_lock_active


func jump_lock_distance() -> float:
	return _jump_lock_distance


func jump_lock_time() -> float:
	return _jump_lock_time


func _update_fighters() -> void:
	for key in fighters:
		var fighter: BaseFighter = fighters[key]
		var model: Node3D = models.get(key)
		if fighter == null or model == null:
			continue
		var lift := maxf(0.0, (FLOOR_PX - fighter.global_position.y) / PX_PER_M)
		model.position = Vector3(px_to_world_x(fighter.global_position.x), lift, 0.0)
		var shadow: MeshInstance3D = shadows.get(key)
		if shadow != null:
			var shrink := clampf(1.0 - lift * 0.28, 0.55, 1.0)
			shadow.position = Vector3(model.position.x + lift * 0.18, 0.018, 0.02)
			shadow.scale = Vector3(shrink, 1.0, shrink)
			var mat := shadow.material_override as ShaderMaterial
			if mat != null:
				mat.set_shader_parameter("opacity", 0.58 * clampf(1.0 - lift * 0.22, 0.25, 1.0))


func _update_speakers(_delta: float = 0.0) -> void:
	# A delivered tower breathes on the same beat the 2D speaker rings run. Nothing is
	# animated inside the model: the tower is one imported object now. The pulse is a scalar
	# multiplier about the slot's SEATED scale — `seat_scale_applied` comes from the one
	# measure-then-place pass at load — so it is bounded to SPEAKER_PULSE (1.5 %) and can
	# never undo the 2.6 m seat or allocate per frame. `speaker_pulse` off holds the seat.
	var beat_punch := clampf(_pulse * _pulse, 0.0, 1.0) * SPEAKER_PULSE if speaker_pulse else 0.0
	var rattle_punch := clampf(_rattle * _rattle, 0.0, 1.0) * SPEAKER_RATTLE
	var punch := clampf(beat_punch + rattle_punch, 0.0, SPEAKER_RATTLE_MAX)
	for slot in _sound_stacks:
		if slot == null or slot.model == null:
			continue
		var s: float = slot.seat_scale_applied * (1.0 + punch)
		slot.model.scale = Vector3(s, s, s)


func _update_crowd(delta: float) -> void:
	# Each spectator and DJ runs its own clock and its own staggered reaction timer; the
	# arena only advances them, so nothing here can ever touch the simulation.
	if crowd3d != null:
		crowd3d.tick(delta)
	if dj_booth != null:
		dj_booth.tick(delta)


func _update_phase(delta: float) -> void:
	if _phase_duration <= 0.0:
		return
	_phase_age += delta
	var t := clampf(_phase_age / _phase_duration, 0.0, 1.0)
	_phase_now = _blend_palette(_phase_from, _phase_to, t)
	_push_palette(_phase_now)
	if t >= 1.0:
		_phase_duration = 0.0


func _blend_palette(from: Dictionary, to: Dictionary, t: float) -> Dictionary:
	var out: Dictionary = {}
	for key in to:
		var a = from.get(key, to[key])
		var b = to[key]
		match typeof(b):
			TYPE_COLOR:
				var ac: Color = a
				var bc: Color = b
				out[key] = ac.lerp(bc, t)
			TYPE_VECTOR3:
				var av: Vector3 = a
				var bv: Vector3 = b
				out[key] = av.lerp(bv, t)
			TYPE_FLOAT:
				out[key] = lerpf(float(a), float(b), t)
			_:
				out[key] = b
	return out


func _apply_phase(phase: Dictionary) -> void:
	_phase_now = phase.duplicate()
	_push_palette(_phase_now)


func _push_palette(p: Dictionary) -> void:
	if world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	env.background_color = p["sky_bottom"]
	env.ambient_light_color = p["ambient"]
	env.ambient_light_energy = float(p["ambient_energy"])
	env.fog_light_color = p["fog"]
	# The clean look carries depth with its sky gradient, so the preset's haze depth is only
	# written while the legacy A/B is on. It stays authored in the preset either way.
	env.fog_density = float(p["fog_density"]) if look_legacy else 0.0
	if sun != null:
		sun.light_color = p["sun_colour"]
		sun.light_energy = float(p["sun_energy"])
		sun.rotation_degrees = p["sun_rotation"]
	if rim != null:
		rim.light_color = p["rim"]
		rim.light_energy = float(p["rim_energy"])
	# The cool camera fill is part of the phase, not a fixed value: a violet fill at dusk and a
	# deep blue fill at night are what stop the yard reading as one flat amber card.
	if fill != null:
		fill.light_color = p.get("fill_colour", fill.light_color)
		fill.light_energy = float(p.get("fill_energy", fill.light_energy))
	# The crowd and the DJ booth share one silhouette-rim material each, so the phase palette
	# repaints every silhouette in the yard with a single shader parameter write.
	if crowd3d != null:
		crowd3d.set_palette(p["rim"], p["spot_colour"], float(p["rim_energy"]))
	if dj_booth != null:
		dj_booth.set_palette(p["rim"], p["spot_colour"], float(p["rim_energy"]))
	# STEP 2: no stage beams to colour and no additive pool to tint. The preset's light rig is
	# the sun, the fill and the rim, and all three were written above.
	# Sand and mounds are re-graded with the phase, so the floor answers the
	# sky instead of staying one fixed brown card under three different skies.
	if sand_material != null:
		sand_material.albedo_color = p["sand"]
	if mound_material != null:
		mound_material.albedo_color = p["mound"]
	# PART M: the preset swaps the ILLUSTRATED ARTWORK, not a tint. The three textures are
	# loaded once at build; this is one reference assignment per phase change.
	if backdrop_material != null:
		var art := String(p.get("backdrop", _backdrop_path))
		# A blended palette is a merged dictionary, so the art is matched by PATH rather than
		# by dictionary identity; the phase dictionaries themselves hold the same path. The
		# path only differs on the first step of a phase change, so a steady frame — and every
		# frame after the first of a blend — exits here without walking the phase list.
		var idx := -1
		if art != _backdrop_path:
			for i in PHASES.size():
				if String(PHASES[i].get("backdrop", "")) == art:
					idx = i
					break
		if idx >= 0 and idx < _backdrop_textures.size() and _backdrop_textures[idx] != null:
			backdrop_material.albedo_texture = _backdrop_textures[idx]
			_backdrop_path = art
	if sky_material != null:
		sky_material.set_shader_parameter("top_colour", p["sky_top"])
		sky_material.set_shader_parameter("mid_colour", p["sky_mid"])
		sky_material.set_shader_parameter("bottom_colour", p["sky_bottom"])
		sky_material.set_shader_parameter("haze_colour", p["sky_haze"])
		sky_material.set_shader_parameter("mid_point", float(p["sky_mid_point"]))
		sky_material.set_shader_parameter("haze_height", float(p["haze_height"]))
		sky_material.set_shader_parameter("haze_strength", float(p["haze_strength"]))
	if sun_material != null:
		sun_material.set_shader_parameter("disc_colour", p["disc_colour"])
		sun_material.set_shader_parameter("intensity", float(p["disc"]))
		if _sun_disc != null:
			_sun_disc.position = p["disc_pos"]
			var s := float(p["disc_size"])
			_sun_disc.scale = Vector3(s, s, 1.0)
	# Commit 3: every fighter's cel material takes this preset's rim colour and strength, so a
	# body separates cleanly from the sky it is standing against. One parameter write per
	# body — the material itself is never rebuilt, and the albedo is never touched.
	_cel_rim = p.get("cel_rim", _cel_rim)
	_cel_rim_strength = float(p.get("cel_rim_strength", _cel_rim_strength))
	_push_cel_rim()


## Push the preset rim onto both fighter models and any delivered prop that wears the cel
## material. Presentation only; a null model (the billboard fallback) or an empty slot is
## simply skipped. Runs on a phase change, never per frame.
func _push_cel_rim() -> void:
	for key in models:
		var model := models[key] as FighterModel3D
		if model != null and is_instance_valid(model):
			model.set_cel_rim(_cel_rim, _cel_rim_strength)
	# PART M: the delivered towers and the shack keep their native PBR material, so the preset
	# rim is pushed through the material's own `rim` band instead of a shader parameter.
	for slot in _sound_stacks:
		if slot != null:
			slot.set_rim(_cel_rim, _cel_rim_strength * 0.55)
	if dj_booth != null and dj_booth.deck != null:
		dj_booth.deck.set_rim(_cel_rim, _cel_rim_strength * 0.55)
	for material in _prop_cel_materials:
		material.set_shader_parameter("rim_colour", _cel_rim)
		# Scenery carries half a fighter's rim: enough that Night cannot crush the tower to
		# black, not enough to read as a third character beside the two bodies.
		material.set_shader_parameter("rim_strength", _cel_rim_strength * 0.55)


## One collection pass over the delivered towers' cel materials. Build time only.
func _cache_prop_cel() -> void:
	_prop_cel_materials.clear()
	for slot in _sound_stacks:
		if slot != null and slot.model != null:
			CharacterModelSlots.collect_cel_materials(slot.model, _prop_cel_materials)


## The cel rim the current preset owns, for the per-preset audit.
func cel_rim_colour() -> Color:
	return _cel_rim


func cel_rim_strength() -> float:
	return _cel_rim_strength


# =========================================================================
# World construction
# =========================================================================
# =========================================================================
# Look: clean (default) vs the previous graded look (F6 A/B, PART B commit 4)
# =========================================================================
## The washout was three stacked effects, never the light rig. ACES rolled the saturated sky
## hexes toward white, glow bloomed every beam back over the bodies, and depth fog veiled a
## fighter in its own haze a metre from the lens. The clean look removes all three; the sun,
## the fill, the rim, the crisp directional shadow, the preset palettes and the materials are
## untouched. The sky gradient carries depth on its own, the delivered albedo reads at face
## value, and every preset keeps a key:ambient ratio of at least 2:1.
##
## These are the previous values, kept only so F6 can A/B the old look against the same frame
## on device. Nothing in the game reads them except `_apply_look()`.
const CLEAN_TONEMAP := Environment.TONE_MAPPER_LINEAR
const CLEAN_EXPOSURE := 1.12
const CLEAN_WHITE := 1.0
const LEGACY_TONEMAP := Environment.TONE_MAPPER_ACES
const LEGACY_EXPOSURE := 1.0
const LEGACY_WHITE := 6.0
const LEGACY_GLOW_INTENSITY := 0.55
const LEGACY_GLOW_HDR_THRESHOLD := 1.08
## False is the new look and the default at boot; F6 flips it.
var look_legacy: bool = false


func _build_environment() -> void:
	world_env = WorldEnvironment.new()
	world_env.name = "WorldEnvironment"
	var env := Environment.new()
	env.background_mode = Environment.BG_COLOR
	env.background_color = Color(0.55, 0.72, 0.90)
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.55, 0.62, 0.78)
	env.ambient_light_energy = 0.55
	# Filled in by `_apply_look()` below: tonemap, exposure, glow and fog are one switch so the
	# A/B can never leave the yard halfway between the two looks.
	env.glow_strength = 1.0
	env.glow_bloom = 0.04
	env.glow_blend_mode = Environment.GLOW_BLEND_MODE_ADDITIVE
	env.fog_light_color = Color(0.80, 0.86, 0.94)
	env.fog_sky_affect = 0.0
	env.fog_aerial_perspective = 0.0
	# Compatibility-safe: none of the screen-space effects the Web renderer cannot do.
	env.ssao_enabled = false
	env.ssil_enabled = false
	env.sdfgi_enabled = false
	env.volumetric_fog_enabled = false
	world_env.environment = env
	add_child(world_env)
	_apply_look()


## One switch for the whole look. Clean is the default the player sees; legacy is the exact
## graded look the playtest called washed out, restored for the owner's on-device comparison.
## The phase's own `fog_density` is still the value the A/B restores, so each preset keeps its
## original haze depth when F6 is held on the old look.
func _apply_look() -> void:
	if world_env == null or world_env.environment == null:
		return
	var env := world_env.environment
	# PART M: F6 is also the SHADING-MODEL A/B now. The clean default is the imported PBR
	# surface on both bodies; the legacy pass binds the toon/cel material (and the graded
	# tonemap below) exactly as it shipped before this pass.
	for key in models:
		var body := models[key] as FighterModel3D
		if body != null and is_instance_valid(body):
			body.set_toon_look(look_legacy)
	if look_legacy:
		env.tonemap_mode = LEGACY_TONEMAP
		env.tonemap_exposure = LEGACY_EXPOSURE
		env.tonemap_white = LEGACY_WHITE
		env.glow_enabled = true
		env.glow_intensity = LEGACY_GLOW_INTENSITY
		env.glow_hdr_threshold = LEGACY_GLOW_HDR_THRESHOLD
		env.fog_enabled = true
		env.fog_density = float(_phase_now.get("fog_density", 0.0))
	else:
		env.tonemap_mode = CLEAN_TONEMAP
		env.tonemap_exposure = CLEAN_EXPOSURE
		env.tonemap_white = CLEAN_WHITE
		env.glow_enabled = false
		env.glow_intensity = 0.0
		env.fog_enabled = false
		env.fog_density = 0.0


## The render path the yard is currently drawing, for the audit: "pbr" is the default.
func shading_model() -> String:
	return "toon" if look_legacy else "pbr"


## PART M: bind each of the three illustrated backdrops once, in phase order, and land back
## on Afternoon. Called from the startup LOADING pass: the textures themselves load at build,
## so this pays the graphics-side upload, mip chain and anisotropic filter build for every
## preset behind the overlay instead of on the first round change. The quad is in the frustum
## at boot, which is what makes a culled object's upload actually happen. Returns the number
## of presets it walked so the boot log counts them.
func warm_backdrops() -> int:
	if backdrop_material == null or _backdrop_textures.is_empty():
		return 0
	var steps := 0
	for i in _backdrop_textures.size():
		if _backdrop_textures[i] == null or i >= PHASES.size():
			continue
		backdrop_material.albedo_texture = _backdrop_textures[i]
		_backdrop_path = String(PHASES[i].get("backdrop", ""))
		steps += 1
	if not _backdrop_textures.is_empty() and _backdrop_textures[0] != null:
		backdrop_material.albedo_texture = _backdrop_textures[0]
		_backdrop_path = String(PHASES[0].get("backdrop", ""))
	return steps


## Which illustrated backdrop is bound right now ("" on the gradient fallback).
func backdrop_texture_path() -> String:
	return _backdrop_path if backdrop_material != null else ""


## The loaded backdrop textures, in phase order, for the startup warm pass and the audit.
func backdrop_textures() -> Array[Texture2D]:
	return _backdrop_textures


# =========================================================================
# night_painted — the owner's approved painting AS the stage
# =========================================================================
## 2026-12-04 (preview/sprite-test). `&shot=night_painted` in a real match binds the owner's
## Night painting to a plate fitted 1:1 to the lens, so the composition the owner approved —
## both painted sound-system stacks, the painted DJ rack, the painted sand and shore — is what
## the round shows. The painting already contains that set, so the 3D towers, the booth, its
## DJs and the playable sand floor stand down while it is on; drawing both would be two sets in
## one frame (and the floor's far edge would cut the painted cabinets off at row 0.612).
## Presentation only: no fighter, camera, light, rect, timing or damage value is touched.
func set_night_painted(on: bool) -> bool:
	if on:
		_ensure_night_painted_plate()
		if _night_painted_plate == null:
			return false
	night_painted_on = on
	if _night_painted_plate != null:
		_night_painted_plate.visible = on
	for node in _painted_stand_down():
		if node != null and is_instance_valid(node):
			node.visible = not on
	if on:
		_place_night_painted_plate()
	return true


func night_painted_visible() -> bool:
	return night_painted_on and _night_painted_plate != null and _night_painted_plate.visible


## The texture actually on the plate (the audit reads its path).
func night_painted_texture_path() -> String:
	return _night_painted_texture.resource_path if _night_painted_texture != null else ""


## PART XXVII (2026-12-06): the owner's WIDE Night upload is the ONLY plate the preview binds.
## The 2026-12-04 booth95 painting stays on disk, untouched and unused; `&stage=old` no longer
## reaches it, so the artwork that ships is the approved one and no round can show another.
func night_plate_path() -> String:
	return NIGHT_WIDE_PATH


func night_plate_ground_row() -> float:
	return NIGHT_WIDE_GROUND_ROW


## Switch plates. PART XXVII: only the WIDE plate exists in the preview now, so asking for the
## old one is refused rather than swapped in — the built quad and its texture are never freed.
func set_night_plate_wide(wide: bool) -> bool:
	if not wide:
		return false
	if wide == night_plate_wide:
		return true
	night_plate_wide = wide
	if _night_painted_plate != null:
		_night_painted_plate.queue_free()
		_night_painted_plate = null
		_night_painted_mat = null
		_night_painted_shader_mat = null
		_night_painted_texture = null
	if night_painted_on:
		_ensure_night_painted_plate()
		if _night_painted_plate == null:
			return false
		_night_painted_plate.visible = true
		_place_night_painted_plate()
	return true


## The 3D set the painting replaces, so a check can assert every one of them is stood down.
func night_painted_stood_down() -> Array[Node]:
	return _painted_stand_down()


## Screen rows, in frame fractions: x is where the fighting plane's own ground line (y 0 at
## z 0) projects, y is where the painting's painted ground line now sits. Equal means the
## painted stacks, booth and sand share the floor the fighters stand on.
func night_painted_ground_rows() -> Vector2:
	return _night_painted_rows


## World-space box the plate covers, for the framing check.
func night_painted_plate_aabb() -> AABB:
	if _night_painted_plate == null:
		return AABB()
	return _night_painted_plate.global_transform * _night_painted_plate.get_aabb()


# =========================================================================
# PART XXIX A2 (2026-12-06): `&parallax=<px>` — painted-plate parallax PROTOTYPE (default OFF)
# =========================================================================
## The owner's WIDE painting is one flat image, so a camera pan cannot parallax by itself. This
## prototype keeps the art byte-identical and shifts three horizontal tiers of it against each
## other by the followed camera's travel (`night_plate_parallax.gdshader`). The tier rows are the
## painting's own composition, measured: the waterline at 0.576 and the row the cabinets stand on
## at 0.6854. With no flag, `parallax_px_per_m` stays 0.0, no ShaderMaterial is built, the quad is
## not overscanned and the shipped look is untouched.

## URL flag, read once. `&parallax=1` uses the default strength; `&parallax=<px>` sets it, clamped
## to `PARALLAX_MAX_PX_PER_M`; anything else, or no flag at all, leaves the prototype off.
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


static func parallax_px_from_query(search_query: String) -> float:
	var raw := query_value(search_query, "parallax").strip_edges()
	if raw == "" or raw == "0":
		return 0.0
	if raw == "1":
		return PARALLAX_DEFAULT_PX_PER_M
	return clampf(raw.to_float(), 0.0, PARALLAX_MAX_PX_PER_M)


## The browser's `window.location.search`, or "" outside a Web build.
func web_search_query() -> String:
	if not OS.has_feature("web"):
		return ""
	var raw = JavaScriptBridge.eval("window.location.search", true)
	if raw == null:
		return ""
	return String(raw)


func _read_parallax_flag() -> void:
	if _parallax_flag_read:
		return
	_parallax_flag_read = true
	parallax_px_per_m = parallax_px_from_query(web_search_query())


## The prototype strength in painted px per metre of camera travel; 0.0 is the shipped look.
func parallax_strength() -> float:
	return parallax_px_per_m


## Turn the prototype on or off at runtime (the headless check drives it this way instead of a
## URL). Rebuilds the plate so the material actually changes; returns the strength now in force.
func set_parallax_strength(px_per_m: float) -> float:
	_parallax_flag_read = true
	parallax_px_per_m = clampf(px_per_m, 0.0, PARALLAX_MAX_PX_PER_M)
	if _night_painted_plate != null:
		_night_painted_plate.queue_free()
		_night_painted_plate = null
		_night_painted_mat = null
		_night_painted_shader_mat = null
		_night_painted_texture = null
		if night_painted_on:
			_ensure_night_painted_plate()
			if _night_painted_plate != null:
				_night_painted_plate.visible = true
				_place_night_painted_plate()
	return parallax_px_per_m


func _parallax_art_width() -> float:
	if _night_painted_texture != null:
		return maxf(float(_night_painted_texture.get_width()), 1.0)
	return 1670.0


## Painting px of spare border on each side of the frame with the prototype on.
func _parallax_margin_px() -> float:
	if parallax_px_per_m <= 0.0:
		return 0.0
	return parallax_px_per_m * PARALLAX_CAMERA_TRAVEL_M * PARALLAX_SAFETY


## Quad scale factor that gives each side `_parallax_margin_px()` of spare painting. Exactly 1.0
## with the prototype off, so the shipped plate is never resampled or cropped.
func _parallax_overscan() -> float:
	if parallax_px_per_m <= 0.0:
		return 1.0
	return 1.0 + 2.0 * _parallax_margin_px() / _parallax_art_width()


## The plate's material: the shipped unshaded StandardMaterial3D, or the prototype's shader when a
## strength is set. Nothing else ever swaps the painting's material.
func _build_parallax_material() -> Material:
	_night_painted_shader_mat = null
	if parallax_px_per_m <= 0.0 or _night_painted_texture == null:
		return _night_painted_mat
	_night_painted_shader_mat = ShaderMaterial.new()
	_night_painted_shader_mat.shader = PARALLAX_SHADER
	_night_painted_shader_mat.set_shader_parameter("plate", _night_painted_texture)
	_night_painted_shader_mat.set_shader_parameter("row_horizon", NIGHT_WIDE_SHORE_ROW)
	_night_painted_shader_mat.set_shader_parameter("row_ground", night_plate_ground_row())
	_night_painted_shader_mat.set_shader_parameter("tier_mid", PARALLAX_TIER_MID)
	_night_painted_shader_mat.set_shader_parameter("camera_x", _camera_x)
	_night_painted_shader_mat.set_shader_parameter("shift_uv",
		parallax_px_per_m / _parallax_art_width())
	return _night_painted_shader_mat


## The three tiers and what each one does to the painting at a given camera X. Pure arithmetic, so
## the headless check and the composited before/after can both be built without a GPU.
func parallax_layout(camera_x: float = 0.0) -> Dictionary:
	var art_w := _parallax_art_width()
	var travel := clampf(absf(camera_x), 0.0, PARALLAX_CAMERA_TRAVEL_M)
	var weights := [0.0, PARALLAX_TIER_MID, 1.0]
	var names := ["far: sky, palms, water", "mid: sea strip, cabinets, booth", "near: sand"]
	var row_pairs := [[0.0, NIGHT_WIDE_SHORE_ROW],
		[NIGHT_WIDE_SHORE_ROW, NIGHT_WIDE_GROUND_ROW],
		[NIGHT_WIDE_GROUND_ROW, 1.0]]
	var tiers: Array = []
	var widest := 0.0
	for index in weights.size():
		var weight: float = weights[index]
		var shift_px := parallax_px_per_m * travel * weight
		widest = maxf(widest, shift_px)
		tiers.append({
			"name": names[index],
			"rows": row_pairs[index],
			"weight": weight,
			"shift_px_at_camera_x": snappedf(shift_px, 0.01),
			"shift_uv": snappedf(shift_px / art_w, 0.000001),
		})
	var margin := _parallax_margin_px()
	return {
		"enabled": parallax_px_per_m > 0.0,
		"px_per_m": parallax_px_per_m,
		"camera_x": snappedf(camera_x, 0.001),
		"camera_travel_m": PARALLAX_CAMERA_TRAVEL_M,
		"art_width_px": art_w,
		"tiers": tiers,
		"widest_shift_px": snappedf(widest, 0.01),
		"overscan_margin_px": snappedf(margin, 0.01),
		"overscan_scale": snappedf(_parallax_overscan(), 0.00001),
		"edge_ok": widest <= margin + 0.001,
	}


func _painted_stand_down() -> Array[Node]:
	var out: Array[Node] = []
	if _sand_floor != null:
		out.append(_sand_floor)
	for mound in _sand_mounds:
		out.append(mound)
	if dj_booth != null:
		out.append(dj_booth)
	for slot in _sound_stacks:
		if slot != null:
			out.append(slot)
	if _booth_shadow != null:
		out.append(_booth_shadow)
	for shadow in _speaker_shadows:
		out.append(shadow)
	return out


## Build the plate once: a 1x1 quad whose node scale carries the fit, so the per-frame placement
## writes three numbers and allocates nothing.
func _ensure_night_painted_plate() -> void:
	if _night_painted_plate != null:
		return
	# PART XXIX A2: read the prototype flag before the material is chosen. With no flag this is
	# a no-op read and nothing below changes.
	_read_parallax_flag()
	_night_painted_texture = load(night_plate_path()) as Texture2D
	if _night_painted_texture == null:
		return
	_night_painted_mat = StandardMaterial3D.new()
	_night_painted_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_night_painted_mat.albedo_color = Color.WHITE
	_night_painted_mat.albedo_texture = _night_painted_texture
	_night_painted_mat.texture_filter = \
		BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	_night_painted_mat.disable_fog = true
	_night_painted_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	_night_painted_plate = MeshInstance3D.new()
	_night_painted_plate.name = "NightPaintedPlate"
	_night_painted_plate.mesh = quad
	_night_painted_plate.material_override = _build_parallax_material()
	_night_painted_plate.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_night_painted_plate.extra_cull_margin = 4.0
	_night_painted_plate.visible = false
	add_child(_night_painted_plate)


## Fit the plate to this frame, on the lens's own axis. Height is the visible height at the plate's
## plane, so the painting is 1:1 with the frame; the plate is then shifted so the painting's
## painted ground line lands on the row the fighters' feet project to. Both rows move together
## with the dolly and the FOV kick, so the seam holds through the whole match.
func _place_night_painted_plate() -> void:
	if _night_painted_plate == null or camera == null or _night_painted_texture == null:
		return
	var half_fov := tan(deg_to_rad(camera.fov * 0.5))
	var dist := maxf(_camera_distance, 0.05)
	var depth := dist - NIGHT_PAINTED_PLANE_Z
	var frame_h := 2.0 * half_fov * depth
	var art := Vector2(float(_night_painted_texture.get_width()),
		float(_night_painted_texture.get_height()))
	# PART XXIX A2: with the parallax prototype live the quad is overscanned by exactly the widest
	# band shift (plus safety) so no tier can sample past the painting's border; the painted ground
	# line is then pinned to the row the shipped plate puts it on, so the seam under the fighters'
	# feet never moves. With the prototype off `overscan` is 1.0 and every number is the shipped one.
	var overscan := _parallax_overscan()
	var plate_h := frame_h * overscan
	var plate_w := plate_h * art.x / maxf(art.y, 1.0)
	# The painting IS the frame: its top edge on the frame's top edge, its bottom edge on the
	# frame's bottom edge, so the whole approved composition (both stacks, the rack, the sand and
	# the shore) is visible with no crop and no seam. Its painted ground line therefore lands on
	# screen row 0.713 and the fighters — whose feet project lower — stand on the painted sand in
	# FRONT of the painted set, which is what a midground set looks like.
	var centre_y := CAMERA_HEIGHT + (overscan - 1.0) * (night_plate_ground_row() - 0.5) * frame_h
	# Where the fighting plane's own ground line (y 0 at z 0) projects for this level lens.
	var feet_row := 0.5 + CAMERA_HEIGHT / (2.0 * half_fov * dist)
	var yaw := camera.rotation.y
	var forward := Vector3(-sin(yaw), 0.0, -cos(yaw))
	var centre := camera.position + forward * depth
	centre.y = centre_y
	_night_painted_plate.position = centre
	_night_painted_plate.rotation = Vector3(0.0, yaw, 0.0)
	_night_painted_plate.scale = Vector3(plate_w, plate_h, 1.0)
	_night_painted_rows = Vector2(feet_row, night_plate_ground_row())
	if _night_painted_shader_mat != null:
		_night_painted_shader_mat.set_shader_parameter("camera_x", _camera_x)
		_night_painted_shader_mat.set_shader_parameter("shift_uv",
			parallax_px_per_m / maxf(art.x, 1.0))


## The preset's authored sky colour, which the environment and the gradient fallback use.
## (With the art bound the sky itself is painted, so this is no longer what the player sees.)
func sky_top_colour() -> Color:
	return _phase_now.get("sky_top", Color.BLACK)


func sky_bottom_colour() -> Color:
	return _phase_now.get("sky_bottom", Color.BLACK)


## F6. Returns the new state: true means the previous graded look is on screen.
func set_legacy_look(on: bool) -> bool:
	look_legacy = on
	_apply_look()
	return look_legacy


func toggle_look() -> bool:
	return set_legacy_look(not look_legacy)


## HUD/debug label for whichever look is live.
func look_label() -> String:
	return "TOON · LEGACY A/B" if look_legacy else "PBR · CLEAN"


func tonemap_mode() -> int:
	return world_env.environment.tonemap_mode if world_env != null and world_env.environment != null else -1


func fog_enabled() -> bool:
	return world_env.environment.fog_enabled if world_env != null and world_env.environment != null else false


func fog_density() -> float:
	return world_env.environment.fog_density if world_env != null and world_env.environment != null else 0.0


func glow_intensity() -> float:
	return world_env.environment.glow_intensity if world_env != null and world_env.environment != null else 0.0


func ambient_energy() -> float:
	return world_env.environment.ambient_light_energy if world_env != null and world_env.environment != null else 0.0


## The brightest light actually lighting the yard right now. In the afternoon and at dusk that
## is the sun; at night the moonlight is deliberately low, so the coloured stage beams are the
## key. Either way the key must beat the ambient by at least 2:1, or the fighters flatten.
func key_energy() -> float:
	return sun.light_energy if sun != null and sun.visible else 0.0


func key_to_ambient_ratio() -> float:
	return key_energy() / maxf(ambient_energy(), 0.0001)


func _build_camera() -> void:
	camera = Camera3D.new()
	camera.name = "StageCamera"
	camera.fov = CAMERA_FOV
	camera.near = 0.05
	camera.far = 90.0
	camera.current = true
	camera.position = Vector3(0.0, CAMERA_HEIGHT, CAMERA_DISTANCE)
	add_child(camera)


var _sun_disc: MeshInstance3D = null


func _build_yard() -> void:
	# Sand floor with real perspective depth. The material is kept so the phase palette can
	# re-grade the yard's own albedo, not just the light falling on it (Bug 5).
	sand_material = _mat(Color(0.88, 0.72, 0.46), 1.0)
	var floor_mesh := PlaneMesh.new()
	floor_mesh.size = Vector2(24.0, 18.0)
	floor_mesh.subdivide_width = 1
	floor_mesh.subdivide_depth = 1
	var floor_node := MeshInstance3D.new()
	floor_node.name = "SandFloor"
	floor_node.mesh = floor_mesh
	floor_node.material_override = sand_material
	floor_node.position = Vector3(0.0, 0.0, -3.5)
	add_child(floor_node)
	_sand_floor = floor_node

	# Damp sand mounds, so the floor is not a flat colour card.
	mound_material = _mat(Color(0.80, 0.62, 0.38), 1.0)
	for i in 14:
		var mound := MeshInstance3D.new()
		var disc := CylinderMesh.new()
		disc.top_radius = _rng.randf_range(0.16, 0.44)
		disc.bottom_radius = disc.top_radius * 1.6
		disc.height = 0.035
		disc.radial_segments = 12
		disc.rings = 1
		mound.mesh = disc
		mound.material_override = mound_material
		mound.position = Vector3(_rng.randf_range(-5.5, 5.5), 0.018, _rng.randf_range(-2.5, 1.4))
		mound.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(mound)
		_sand_mounds.append(mound)

	# PART M: the illustrated arcade backdrop. One 30 x 16.875 quad on the old
	# `SkyBackdrop` node, carrying a textured unshaded StandardMaterial3D that the
	# time-of-day preset re-textures. Linear filtering with mipmaps plus 16x anisotropy
	# is what keeps the delivered 1376 px art sharp at 12-20 m and stops the painted sand
	# from shimmering as the lens dollies; `disable_fog` makes sure the clean look's zero
	# fog can never veil it, and the gradient shader stays only as the missing-file
	# fallback so the yard is never a void.
	var sky_quad := QuadMesh.new()
	sky_quad.size = BACKDROP_SIZE
	backdrop_material = StandardMaterial3D.new()
	backdrop_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	backdrop_material.albedo_color = Color.WHITE
	backdrop_material.texture_filter = \
		BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	backdrop_material.disable_fog = true
	backdrop_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	for phase in PHASES:
		var path := String(phase.get("backdrop", ""))
		var tex: Texture2D = (load(path) as Texture2D) if path != "" else null
		_backdrop_textures.append(tex)
	if _backdrop_textures.size() == PHASES.size() and not _backdrop_textures.has(null):
		backdrop_material.albedo_texture = _backdrop_textures[0]
		_backdrop_path = String(PHASES[0]["backdrop"])
	else:
		# Fallback: the three-stop gradient, so a missing upload never leaves a black wall.
		backdrop_material = null
		sky_material = ShaderMaterial.new()
		sky_material.shader = SKY_SHADER
	var sky := MeshInstance3D.new()
	sky.name = "SkyBackdrop"
	sky.mesh = sky_quad
	sky.material_override = backdrop_material if backdrop_material != null else sky_material
	sky.position = BACKDROP_CENTRE
	sky.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(sky)

	# The painted sun and moon are IN the illustration now, so the old shader disc would be a
	# second sun floating over the art. It is kept for the gradient fallback only and hidden
	# whenever a backdrop texture is bound (the phase palette still drives it in that case).
	var sun_quad := QuadMesh.new()
	sun_quad.size = Vector2(1.0, 1.0)
	sun_material = ShaderMaterial.new()
	sun_material.shader = SUN_SHADER
	_sun_disc = MeshInstance3D.new()
	_sun_disc.name = "SunDisc"
	_sun_disc.mesh = sun_quad
	_sun_disc.material_override = sun_material
	_sun_disc.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_sun_disc.position = Vector3(-3.2, 2.9, -13.6)
	_sun_disc.visible = backdrop_material == null
	add_child(_sun_disc)

	# The horizon band and the crowd barrier are DELETED (PART M). Both were programmer art
	# standing in for a sky and a crowd line; the illustrated backdrop is the sky and the sand
	# runs into the painted shore, so a grey band and two rails with nine posts would be the
	# only straight lines left in the frame.

	# STEP 2: the additive `StageLightPool` quad is DELETED with the SpotLights it stood in
	# for. It was a coloured glow painted flat on the sand in front of the fighters — one more
	# fake light over an illustrated beach. The sand is lit by the sun and the ambient alone.


## The two towers the yard expects. Drop these files into `assets/models/props/` and they
## appear; until then the slots stay empty and each logs `PropLoader: missing …`.
const SPEAKER_MODELS := [
	"res://assets/models/props/jamaican_speaker.glb",
	"res://assets/models/props/rasta_speaker.glb",
]


## Two speaker slots, one per side of the fighting lane. The left slot is filled by the
## delivered `jamaican_speaker.glb`; the right slot stays empty unless the owner turns the
## mirror flag on (PART 3 commit 8).
func _build_speakers() -> void:
	for i in SPEAKER_MODELS.size():
		var side := -1.0 if i == 0 else 1.0
		var slot := PropLoader.new()
		slot.name = "SpeakerStackLeft" if i == 0 else "SpeakerStackRight"
		slot.model_path = SPEAKER_MODELS[i]
		if i == 1 and mirror_into_empty_rasta_slot:
			# The delivered tower in the right slot too, turned the other way. A rotation, never
			# a negative scale: a mirror would flip the flag wall's winding and normals.
			slot.model_path = SPEAKER_MODELS[0]
		slot.required = true
		slot.double_sided = true
		# PART A step 3: the delivered tower keeps its own photographic albedo.
		slot.native_material = true
		slot.yaw_degrees = -side * speaker_inward_yaw_degrees
		# Position, depth and scale are set by `_place_stage_set()` from the measured AABBs.
		add_child(slot)
		_sound_stacks.append(slot)


# =========================================================================
# Sound-system reporting (headless checks)
# =========================================================================
func speaker_stack_count() -> int:
	return _sound_stacks.size()


## Towers actually loaded. Zero while the `.glb` files are missing — that is the expected
## state of the repo, not a failure.
func speaker_model_count() -> int:
	var n := 0
	for slot in _sound_stacks:
		if slot != null and not slot.is_empty():
			n += 1
	return n


## The model paths the two slots ask for, in left/right order.
func speaker_slot_paths() -> Array[String]:
	var paths: Array[String] = []
	for path in SPEAKER_MODELS:
		paths.append(path)
	return paths


## The whole light rig: the sun (the only shadow caster), a shadowless camera fill and a
## shadowless omni rim. STEP 2 deleted the four SpotLight3Ds this used to build — two overhead
## white ones over the fighters and two angles ones that painted cyan / magenta / amber / gold
## pools across the yard — because on the illustrated beach they read as coloured beams hanging
## in the sky. PART M had already deleted the truss geometry they were hung from, so nothing
## supported them either.
##
## Three lights, no SpotLight3D, and the layer masks keep every mesh at two or fewer.
func _build_lights() -> void:
	sun = DirectionalLight3D.new()
	sun.name = "Sun"
	sun.rotation_degrees = Vector3(-56.0, -30.0, 0.0)
	sun.light_energy = 1.2
	# The fighters' crisp directional shadow is a hard requirement of the three phases, so the
	# key light always casts, with a sharp angular size and a tight bias/blur for clean edges.
	sun.shadow_enabled = true
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_2_SPLITS
	# Fix pass commit 6: the set stands 3-5 m deeper than it used to, so the old 26 m cascade was
	# spending most of its resolution on empty sand behind the props. 18 m still covers the whole
	# yard (the towers' backs are at -7.9 m) and buys roughly 1.4x the texel density where the
	# fighters' contact shadows actually land.
	sun.directional_shadow_max_distance = 18.0
	sun.directional_shadow_split_1 = 0.28
	sun.light_angular_distance = 0.0
	# Deeper contact shadows come from the shadow settings, not from new geometry: a slightly
	# softer blur, a lower bias with a normal bias to stop acne, and a touch less transparency.
	sun.shadow_blur = 0.85
	sun.shadow_bias = 0.02
	sun.shadow_normal_bias = 1.5
	sun.shadow_opacity = 0.9
	sun.light_cull_mask = LAYER_FIGHTERS | LAYER_STAGE
	add_child(sun)

	fill = DirectionalLight3D.new()
	fill.name = "CameraFill"
	fill.rotation_degrees = Vector3(-38.0, 172.0, 0.0)
	fill.light_color = Color(0.72, 0.80, 1.0)
	fill.light_energy = 0.28
	fill.shadow_enabled = false
	fill.light_cull_mask = LAYER_FIGHTERS
	add_child(fill)

	rim = OmniLight3D.new()
	rim.name = "WarmRim"
	rim.position = Vector3(0.0, 1.9, -1.6)
	rim.omni_range = 6.0
	rim.light_energy = 0.6
	rim.shadow_enabled = false
	rim.light_cull_mask = LAYER_STAGE
	add_child(rim)


## 3D DJ booth between the mid-ground stacks (owner request, 2026-11-22). It is measured and
## placed by `_place_stage_set()`, which is what makes a replacement deck of any size land in
## the same place with the DJs standing behind it.
## STEP 1 (2026-11-27): gate the delivered 3D props. The beach is illustrated, so the booth,
## both tower slots and their contact shadows draw nothing unless `stage_props_enabled` is on.
## The slots are still built and measured: the five-slot contract, the seated scales, the FX
## anchors (`speaker_cabinet_anchor`) and every `SPEAKER BOX!` trigger keep working, and every
## accessor below stays null-safe, because nothing is freed and no reference is cleared.
func _set_stage_props_visible(on: bool) -> void:
	if dj_booth != null:
		dj_booth.visible = on
	for slot in _sound_stacks:
		if slot != null:
			slot.visible = on
	for node in find_children("StageContactShadow*", "MeshInstance3D", true, false):
		var shadow := node as MeshInstance3D
		if shadow != null:
			shadow.visible = on


## True when the delivered props are drawn. False is the default beach stage.
func stage_props_visible() -> bool:
	if dj_booth != null and dj_booth.visible:
		return true
	for slot in _sound_stacks:
		if slot != null and slot.visible:
			return true
	return false


## Toggle the gate at runtime (a menu, an A/B in the inspector, the headless audit) and apply
## it immediately. Same call site the export flag uses, so a prop can never be left drawn or a
## contact shadow stranded.
func set_stage_props_enabled(on: bool) -> void:
	stage_props_enabled = on
	_set_stage_props_visible(on)


## Per-prop gates (sprite test, 2026-11-28). Additive: they move the same nodes the
## all-or-nothing gate above moves, and each one carries its own contact shadow with it.
func set_booth_visible(on: bool) -> void:
	if dj_booth != null:
		dj_booth.visible = on
	if _booth_shadow != null:
		_booth_shadow.visible = on


func set_speakers_visible(on: bool) -> void:
	for slot in _sound_stacks:
		if slot != null:
			slot.visible = on
	for shadow in _speaker_shadows:
		if shadow != null:
			shadow.visible = on


func booth_visible() -> bool:
	return dj_booth != null and dj_booth.visible


func speakers_visible() -> bool:
	for slot in _sound_stacks:
		if slot != null and slot.visible:
			return true
	return false


## Every prop contact-shadow quad still in the yard (`StageContactShadow*`), drawn or not.
func stage_contact_shadow_count() -> int:
	return find_children("StageContactShadow*", "MeshInstance3D", true, false).size()


## How many of those quads are actually drawn. Zero whenever the props are gated off.
func visible_stage_contact_shadows() -> int:
	var n := 0
	for node in find_children("StageContactShadow*", "MeshInstance3D", true, false):
		var shadow := node as MeshInstance3D
		if shadow != null and shadow.visible:
			n += 1
	return n


func _build_dj_booth() -> void:
	dj_booth = BOOTH_SCRIPT.new()
	dj_booth.name = "DJBooth3D"
	add_child(dj_booth)
	dj_booth.build()


## Measure the delivered set and apply `StageLayout`'s placement to it. Runs once at build.
## The booth depth, the towers' mirrored X and depth, the perspective compensation scales and
## the two DJ stands all come out of one pure computation over the *measured* AABB sizes, so a
## new `dj_booth.glb` of a different size needs no code change at all.
func _place_stage_set() -> void:
	var booth_size := Vector3(2.4, 1.15, 1.29)
	if dj_booth != null:
		var deck_size := _prop_model_size(dj_booth.deck)
		if deck_size != Vector3.ZERO:
			booth_size = deck_size
	var speaker_size := Vector3(2.3, 2.6, 0.79)
	for slot in _sound_stacks:
		var tower_size := _prop_model_size(slot)
		if tower_size != Vector3.ZERO:
			speaker_size = tower_size
			break
	var view: Vector2 = get_viewport().get_visible_rect().size if is_inside_tree() \
		else StageLayout.NEUTRAL_VIEW
	_stage_layout = StageLayout.compute(booth_size, speaker_size, view, CAMERA_DISTANCE)
	if dj_booth != null:
		dj_booth.position = Vector3(0.0, 0.0, float(_stage_layout["booth_z"]))
		dj_booth.apply_stage_scale(float(_stage_layout["booth_scale"]))
		dj_booth.place_djs()
	var x := float(_stage_layout["speaker_x"])
	var z := float(_stage_layout["speaker_z"])
	var s := float(_stage_layout["speaker_scale"])
	for i in _sound_stacks.size():
		var slot := _sound_stacks[i]
		var side := -1.0 if i == 0 else 1.0
		slot.position = Vector3(side * x, 0.0, z)
		slot.scale = Vector3.ONE * s
		slot.yaw_degrees = -side * float(_stage_layout["speaker_yaw_deg"])
	_build_stage_contact_shadows()


## PART M: a soft contact shadow under the shack and each tower, so a full-size prop reads as
## standing ON the sand instead of pasted onto it. These are the same `contact_shadow.gdshader`
## ovals the fighters already wear — no new art, no new shader, no per-frame cost — sized from
## the measured footprints and laid just above the floor (y 0.016 m) to avoid z-fighting.
func _build_stage_contact_shadows() -> void:
	var placed: Array = []
	if dj_booth != null and dj_booth.deck != null and dj_booth.deck.model != null:
		placed.append([dj_booth.deck.model, 0.70])
	for slot in _sound_stacks:
		if slot != null and slot.model != null:
			placed.append([slot.model, 0.60])
	for i in placed.size():
		var entry: Array = placed[i]
		var root: Node3D = entry[0]
		var box := _meshes_world_aabb(root)
		if box.size == Vector3.ZERO:
			continue
		var quad := QuadMesh.new()
		quad.size = Vector2(maxf(box.size.x * 1.05, 0.6), maxf(box.size.z * 1.35, 0.5))
		var mat := ShaderMaterial.new()
		mat.shader = CONTACT_SHADOW
		mat.set_shader_parameter("opacity", float(entry[1]) * 0.55)
		var shadow := MeshInstance3D.new()
		shadow.name = "StageContactShadow%d" % i
		shadow.mesh = quad
		shadow.material_override = mat
		shadow.rotation.x = -PI * 0.5
		shadow.position = Vector3(box.get_center().x, 0.016, box.get_center().z)
		shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# `placed` puts the booth deck first when it exists, so index 0 is its shadow.
		var booth_owner := i == 0 and dj_booth != null and dj_booth.deck != null \
			and dj_booth.deck.model != null
		add_child(shadow)
		if booth_owner:
			_booth_shadow = shadow
		else:
			_speaker_shadows.append(shadow)


## Authored size of a filled prop slot's model in metres: what `PropLoader` measured from the
## real meshes times the seat scale it applied, i.e. BEFORE the slot's own inward yaw and
## before the stage's perspective multiplier. Measuring the live rotated AABB instead would
## count the 12 deg yaw twice and shrink the towers' legal stand. Zero when the slot is empty
## (the delivered file is missing), which is the expected state of the rasta slot.
func _prop_model_size(slot: PropLoader) -> Vector3:
	if slot == null or slot.model == null or slot.measured_aabb.size == Vector3.ZERO:
		return Vector3.ZERO
	return slot.measured_aabb.size * slot.seat_scale_applied


## What `_place_stage_set()` applied: booth depth, tower X and depth, both perspective scales,
## the frame limit it clamped against and the gap it kept. Audit only.
func stage_layout() -> Dictionary:
	return _stage_layout


func stage_booth_z() -> float:
	return float(_stage_layout.get("booth_z", 0.0))


func stage_speaker_x() -> float:
	return float(_stage_layout.get("speaker_x", 0.0))


func stage_speaker_z() -> float:
	return float(_stage_layout.get("speaker_z", 0.0))


func stage_booth_scale() -> float:
	return float(_stage_layout.get("booth_scale", 1.0))


func stage_speaker_scale() -> float:
	return float(_stage_layout.get("speaker_scale", 1.0))


## Nearest front face of any filled prop, world Z. The clean strip is measured from here.
func stage_nearest_face_z() -> float:
	var nearest := -INF
	var boxes: Array[AABB] = []
	if dj_booth != null and dj_booth.deck != null and dj_booth.deck.model != null:
		boxes.append(_meshes_world_aabb(dj_booth.deck.model))
	for slot in _sound_stacks:
		if slot != null and slot.model != null:
			boxes.append(_meshes_world_aabb(slot.model))
	for box in boxes:
		if box.size != Vector3.ZERO:
			# The NEAREST prop is the one whose front face is closest to the fight plane, i.e.
			# the largest max-Z, not the deepest one.
			nearest = maxf(nearest, box.end.z)
	return 0.0 if nearest == -INF else nearest


## Every filled prop's world AABB: the two tower slots and the deck. Audit only.
func prop_bounds() -> Array[AABB]:
	var out: Array[AABB] = []
	if dj_booth != null and dj_booth.deck != null and dj_booth.deck.model != null:
		_append_bounds(out, dj_booth.deck.model)
	for slot in _sound_stacks:
		if slot != null and slot.model != null:
			_append_bounds(out, slot.model)
	return out


## 20 staggered, zone-loyal 3D silhouettes replace the old 26-capsule placeholder bank,
## which read as bowling pins. `CrowdController3D` owns their rigs, props and acting; this
## method only builds and places it.
func _build_crowd() -> void:
	crowd3d = CROWD_SCRIPT.new()
	crowd3d.name = "CrowdController3D"
	add_child(crowd3d)
	crowd3d.build()


## A fresh round must never open on last round's celebration: the crowd drops back to its
## neutral skank and the DJs return to the mix (owner playtest, 2026-11-23).
func reset_atmosphere() -> void:
	if crowd3d != null:
		crowd3d.settle()
	if dj_booth != null:
		dj_booth.settle()


func _make_fighter(fighter: BaseFighter) -> Node3D:
	var key := fighter.fighter_key
	# 2026-12-03 — the real match 2D switch (`&fighter=2d`). Feedback AND L!ckshot — player
	# or CPU — are drawn by the existing `FighterBillboard3D` in box-art mode, the two 2D
	# illustrated fighters on the same 3D plane (L!ckshot used to keep the dark 3D bake).
	# L!kkle Moore keeps his own path; every other fighter keeps its 3D body.
	if FighterRoster.USE_2D_FEEDBACK and key in FIGHTER_2D_KEYS:
		var art = BILLBOARD_SCRIPT.new()
		art.match_2d = true
		add_child(art)
		# The 2D-match art is installed before the first bind so the opening frame is already the
		# right drawing. PART XVIII: both 2D fighters install a table now — Feedback's crisp
		# idle/reactions and his approved walk, L!ckshot's staged hit reactions — instead of only
		# Feedback's, which left the whole reaction path dead for the other half of the roster.
		fighter.apply_match_2d_art()
		art.bind(fighter, key)
		_set_layers_recursive(art, LAYER_FIGHTERS)
		return art
	if MODEL_SCRIPT.MODEL_SOURCES.has(key):
		var model = MODEL_SCRIPT.new()
		add_child(model)
		if model.bind(fighter, key):
			_set_layers_recursive(model, LAYER_FIGHTERS)
			return model
		model.queue_free()
	var billboard = BILLBOARD_SCRIPT.new()
	add_child(billboard)
	_set_layers_recursive(billboard, LAYER_FIGHTERS)
	billboard.bind(fighter, key)
	return billboard


func _make_contact_shadow() -> MeshInstance3D:
	var quad := QuadMesh.new()
	quad.size = Vector2(1.0, 0.52)
	var mat := ShaderMaterial.new()
	mat.shader = CONTACT_SHADOW
	mat.set_shader_parameter("opacity", 0.58)
	var shadow := MeshInstance3D.new()
	shadow.name = "ContactShadow"
	shadow.mesh = quad
	shadow.material_override = mat
	shadow.rotation.x = -PI * 0.5
	shadow.position = Vector3(0.0, 0.018, 0.02)
	shadow.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(shadow)
	return shadow


# =========================================================================
# Signature-move props (2026-11-22)
# =========================================================================
## 3D proxy for a travelling special. L!ckshot throws a spinning dubplate with a gold rim;
## L!kkle Moore throws his school dictionary. The real hit test lives in `ProjectileWave`;
## this mesh follows the same distance and lifetime so the visual and the hitbox agree.
func spawn_projectile(kind: StringName, at_px: float, dir: int, seconds: float,
		distance_px: float) -> void:
	var node := Node3D.new()
	node.name = "MoveProjectile_%s" % kind
	add_child(node)
	node.add_to_group("arena_projectiles")
	var from := px_to_world(Vector2(at_px, FLOOR_PX - 108.0))
	node.position = from
	var spinner := Node3D.new()
	spinner.name = "Spin"
	node.add_child(spinner)

	var fade_mats: Array[StandardMaterial3D] = []
	if kind == &"dictionary":
		var cover := _mat(Color(0.10, 0.20, 0.42), 0.85)
		cover.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var pages := _mat(Color(0.94, 0.89, 0.72), 1.0)
		pages.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		_add_box(spinner, "DictionaryCover", Vector3(0.36, 0.27, 0.10),
			Vector3.ZERO, cover)
		_add_box(spinner, "DictionaryPages", Vector3(0.33, 0.24, 0.085),
			Vector3(0.0, 0.0, 0.035), pages)
		fade_mats = [cover, pages]
		spinner.rotation.z = 0.25
	else:
		var disc := CylinderMesh.new()
		disc.top_radius = 0.34
		disc.bottom_radius = 0.34
		disc.height = 0.045
		disc.radial_segments = 24
		disc.rings = 1
		var vinyl := _mat(Color(0.035, 0.035, 0.045), 0.32, 0.45)
		vinyl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var disc_node := MeshInstance3D.new()
		disc_node.name = "Dubplate"
		disc_node.mesh = disc
		disc_node.material_override = vinyl
		disc_node.rotation.x = PI * 0.5
		disc_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spinner.add_child(disc_node)
		var rim := TorusMesh.new()
		rim.inner_radius = 0.30
		rim.outer_radius = 0.355
		rim.rings = 24
		rim.ring_segments = 6
		var gold := _mat(Color(1.0, 0.80, 0.24), 0.45, 0.35)
		gold.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var rim_node := MeshInstance3D.new()
		rim_node.name = "GoldRim"
		rim_node.mesh = rim
		rim_node.material_override = gold
		rim_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spinner.add_child(rim_node)
		var label := CylinderMesh.new()
		label.top_radius = 0.115
		label.bottom_radius = 0.115
		label.height = 0.05
		label.radial_segments = 16
		var rasta := _mat(Color(0.95, 0.82, 0.20), 0.7)
		rasta.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		var label_node := MeshInstance3D.new()
		label_node.name = "Label"
		label_node.mesh = label
		label_node.material_override = rasta
		label_node.rotation.x = PI * 0.5
		label_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		spinner.add_child(label_node)
		fade_mats = [vinyl, gold, rasta]

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "position:x", from.x + float(dir) * distance_px / PX_PER_M,
		seconds).set_trans(Tween.TRANS_LINEAR)
	tween.tween_property(spinner, "rotation:y" if kind != &"dictionary" else "rotation:z",
		TAU * (3.0 if kind != &"dictionary" else 2.0), seconds).set_trans(Tween.TRANS_LINEAR)
	for mat in fade_mats:
		tween.tween_property(mat, "albedo_color:a", 0.0, seconds * 0.22).set_delay(seconds * 0.78)
	tween.chain().tween_callback(node.queue_free)


func active_projectiles() -> int:
	return get_tree().get_nodes_in_group("arena_projectiles").size()


## Sand kicked up by a grab slam, a throw landing or a low sweep. CPUParticles3D only:
## the WebGL2 path never uses GPU particles.
func spawn_sand_burst(at: Vector2, strength: float = 1.0) -> void:
	var puff := CPUParticles3D.new()
	puff.name = "SandBurst"
	puff.amount = clampi(int(8.0 + 16.0 * strength), 8, 24)
	puff.one_shot = true
	puff.explosiveness = 1.0
	puff.lifetime = 0.65
	puff.direction = Vector3(0.0, 1.0, 0.0)
	puff.spread = 55.0
	puff.initial_velocity_min = 0.5 + strength * 0.8
	puff.initial_velocity_max = 1.2 + strength * 1.6
	puff.gravity = Vector3(0.0, -4.6, 0.0)
	puff.scale_amount_min = 0.7
	puff.scale_amount_max = 1.8
	var quad := QuadMesh.new()
	quad.size = Vector2(0.055, 0.055)
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.86, 0.72, 0.48, 1.0)
	mat.vertex_color_use_as_albedo = true
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	puff.mesh = quad
	puff.material_override = mat
	puff.position = px_to_world(Vector2(at.x, FLOOR_PX - 6.0))
	add_child(puff)
	puff.emitting = true
	puff.finished.connect(puff.queue_free)


## Record Static Parry: a black vinyl disc with a gold rim snaps open and fades over the
## contact point. Presentation only — the parry itself resolved in `BaseFighter`.
func spawn_vinyl_parry(at: Vector2) -> void:
	var node := Node3D.new()
	node.name = "VinylParry"
	add_child(node)
	node.position = px_to_world(Vector2(at.x, FLOOR_PX - 110.0))
	var disc := CylinderMesh.new()
	disc.top_radius = 0.34
	disc.bottom_radius = 0.34
	disc.height = 0.035
	disc.radial_segments = 24
	var vinyl := _mat(Color(0.04, 0.04, 0.05), 0.25, 0.5)
	vinyl.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var disc_node := MeshInstance3D.new()
	disc_node.mesh = disc
	disc_node.material_override = vinyl
	disc_node.rotation.x = PI * 0.5
	disc_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(disc_node)
	var rim := TorusMesh.new()
	rim.inner_radius = 0.34
	rim.outer_radius = 0.40
	rim.rings = 24
	rim.ring_segments = 6
	var gold := _mat(Color(1.0, 0.84, 0.26), 0.4, 0.4)
	gold.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	var rim_node := MeshInstance3D.new()
	rim_node.mesh = rim
	rim_node.material_override = gold
	rim_node.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	node.add_child(rim_node)
	node.scale = Vector3.ONE * 0.45
	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(node, "scale", Vector3.ONE * 2.1, 0.45)
	tween.tween_property(vinyl, "albedo_color:a", 0.0, 0.45)
	tween.tween_property(gold, "albedo_color:a", 0.0, 0.45)
	tween.chain().tween_callback(node.queue_free)


func _spawn_burst(at: Vector3, power: float, angle: float) -> void:
	# Prune freed bursts first, then recycle the oldest if the cap is reached, so a long
	# brawl can never stack note geometry.
	_live_bursts = _live_bursts.filter(func(node): return is_instance_valid(node) and not node.is_queued_for_deletion())
	if _live_bursts.size() >= MAX_BURSTS:
		var oldest = _live_bursts.pop_front()
		if is_instance_valid(oldest):
			oldest.queue_free()
	var burst = BURST_SCRIPT.new()
	add_child(burst)
	burst.burst(at, power, angle)
	_live_bursts.append(burst)


# =========================================================================
# Small geometry helpers
# =========================================================================
func _mat(colour: Color, roughness: float = 1.0, metallic: float = 0.0) -> StandardMaterial3D:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.roughness = roughness
	mat.metallic = metallic
	return mat


func _add_box(parent: Node3D, node_name: String, size: Vector3, at: Vector3,
		material: Material) -> MeshInstance3D:
	var box := BoxMesh.new()
	box.size = size
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = box
	mi.position = at
	mi.material_override = material
	parent.add_child(mi)
	_yard_solids.append(mi)
	return mi


static func px_to_world_x(px: float) -> float:
	return (px - CENTER_PX) / PX_PER_M


static func px_to_world(at: Vector2) -> Vector3:
	return Vector3(px_to_world_x(at.x), maxf(0.0, (FLOOR_PX - at.y) / PX_PER_M), 0.0)


# =========================================================================
# Fix pass commit 3: light cull layers
# =========================================================================
func _set_layers_recursive(node: Node, mask: int) -> void:
	var drawable := node as GeometryInstance3D
	if drawable != null:
		drawable.layers = mask
	for child in node.get_children():
		_set_layers_recursive(child, mask)


## Static furniture goes on LAYER_STAGE. Fighters are tagged in `_make_fighter`, so a model that
## attaches later still lands on LAYER_FIGHTERS. Called once per build, never per frame.
func _assign_stage_layers() -> void:
	for child in get_children():
		if child is Light3D or child is Camera3D or child is WorldEnvironment \
				or child is AudioStreamPlayer or child is AudioStreamPlayer3D:
			continue
		if child is Node3D and (child as Node3D).is_in_group("fighter"):
			continue
		_set_layers_recursive(child, LAYER_STAGE)


## How many lights can actually reach each mesh. A light only shades a mesh when they share a
## layer, so this is the number the Compatibility renderer pays per mesh.
func lights_per_mesh() -> Dictionary:
	var lights: Array[Light3D] = []
	for node in find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if light != null and light.visible:
			lights.append(light)
	var worst := 0
	var worst_name := ""
	var meshes := 0
	for node in find_children("*", "MeshInstance3D", true, false):
		var mesh := node as MeshInstance3D
		if mesh == null or not mesh.visible:
			continue
		meshes += 1
		var count := 0
		for light in lights:
			if (light.light_cull_mask & mesh.layers) != 0:
				count += 1
		if count > worst:
			worst = count
			worst_name = String(mesh.name)
	return {"max": worst, "mesh": worst_name, "meshes": meshes, "lights": lights.size()}


## Lights that can reach a fighter.
func fighter_lights() -> int:
	var count := 0
	for node in find_children("*", "Light3D", true, false):
		var light := node as Light3D
		if light != null and (light.light_cull_mask & LAYER_FIGHTERS) != 0:
			count += 1
	return count


# ---- Fix pass commit 6: lighting readouts for the audit -------------------------------------
func rim_shadows_off() -> bool:
	return rim != null and rim.visible and not rim.shadow_enabled


func rim_energy() -> float:
	return rim.light_energy if rim != null else 0.0


func sun_shadows_on() -> bool:
	return sun != null and sun.shadow_enabled


func shadow_max_distance() -> float:
	return sun.directional_shadow_max_distance if sun != null else 0.0

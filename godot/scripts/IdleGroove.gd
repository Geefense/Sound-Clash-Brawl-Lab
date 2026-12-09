class_name IdleGroove
extends RefCounted
## PART XXXVII — the breathing cycle the VISIBLE 2D billboard carries behind `&groove=1`.
##
## This lived in `BaseFighter.gd` for one commit and `animation_feel_audit` refused it: that
## audit pins `BaseFighter.gd` byte-for-byte to prove the combat body was not touched, and it is
## right to. The cycle is presentation only, so it lives here instead and `BaseFighter.gd` stays
## exactly the file the audit signed.
##
## Why it exists at all: in a `&fighter=2d` match `BaseFighter` hides its `AnimatedSprite2D` and
## `FighterBillboard3D` draws a quad. The shipped groove is written into the hidden sprite's
## `position`/`scale`, so it never reached the screen. It is also a sawtooth on the eighth-note
## grid (`exp(-phase * 3.4)` restarts at 1.0 every beat), which would step ~1.9 px in one frame
## if it were shown.
##
## `cycle_scale()` is one smooth cycle per BEAT (0.4545 s at 132 BPM), peak compression exactly
## on the beat, continuous where it wraps: `p` is a raised cosine, so there is no step at any
## frame boundary. Only the vertical scale moves, and the billboard applies it about the measured
## sole row, so both feet stay on the sand and nothing slides sideways.

## 1.2 % of a 1.542 m body is 2.8 px of head travel at 1280x720 (208.3 px/m): breathing, not a
## bounce. One constant, so the owner can ask for more or less without touching the curve.
const CYCLE_SQUASH := 0.012
## 132 BPM at 60 Hz: 27.2727 physics ticks per beat, the same fallback `_groove_phase()` uses.
const TICKS_PER_BEAT := 27.2727


## Vertical scale for one point on the beat grid: 1.0 at the half-beat (fully up) and
## `1 - CYCLE_SQUASH` on the beat (settled into the knees). Pure function of `phase`, so the
## offline curve check and the browser run the same numbers.
static func cycle_scale(phase: float) -> float:
	var p := 0.5 + 0.5 * cos(TAU * fposmod(phase, 1.0))
	return 1.0 - CYCLE_SQUASH * pow(p, 1.4)


## 0..1 inside the current BEAT (not the eighth note the hidden pop uses). Reads the same
## `BeatService` clock the game judges input with, and falls back to the physics tick count so a
## standalone fighter still breathes.
static func cycle_phase(fighter) -> float:
	if fighter == null:
		return 0.0
	var beat = fighter.beat_service
	if beat != null:
		return beat.beat_phase()
	return fposmod(float(fighter.get("_tick_count")) / TICKS_PER_BEAT, 1.0)


## The vertical scale the visible 2D body should carry this frame. 1.0 in every state but
## IDLE/CROUCH and while the engine clock is frozen (`&qa_freeze=hit1`), so a capture that stops
## the world also stops the breathing.
static func scale_for(fighter) -> float:
	if fighter == null:
		return 1.0
	var state := int(fighter.state)
	if state != BaseFighter.State.IDLE and state != BaseFighter.State.CROUCH:
		return 1.0
	# Guard is a flag, not a state (AGENTS.md §5): a held or recovering guard shows the
	# mic-defence drawing, which is not an idle and must keep its authored height exactly.
	if bool(fighter.guarding) or bool(fighter.get("_guard_recovering")):
		return 1.0
	if Engine.time_scale == 0.0:
		return 1.0
	return cycle_scale(cycle_phase(fighter))

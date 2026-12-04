class_name PerfProbe
extends RefCounted
## `&perf=1` measurement sink (2026-12-04). Inert without its parameter: `enabled` is false and
## every call site is a single static bool read, so the shipped build allocates nothing and
## measures nothing. The overlay (`PerfOverlay`) draws what is recorded here.
##
## Three things are recorded, all of them presentation-only:
##   * every rendered frame's wall time, in a fixed ring (no allocation per frame);
##   * how many of those frames were over 33 ms (a 30 fps frame) and over 50 ms;
##   * first-use events, with the cost that paid for them.
##
## PART XVI A1 — attribution for the slow frames. On a Chromebook the only way to name a freeze
## is to say what was on screen when it happened, so every frame over 50 ms is stored with the
## events that happened *in that frame*: a state or animation change per fighter, a first draw,
## an effect or particle spawn, an audio start, a HUD rebuild, or a runtime image read-back.
## Events are written as interned `StringName`s into fixed-size arrays (no per-frame String, no
## Array growth); the strings are only formatted on the rare frame that actually went over
## 50 ms, and the last 20 of those lines are kept for the overlay and `window.SC_PERF`.
##
## Attributing a first use to a frame: the work (a texture upload, a shader compile) happens
## while the frame that first draws it is rendered, and that render time lands in the NEXT
## frame's delta. So `stamp()` queues a label and `frame()` publishes it with the following
## frame's millisecond figure — the frame whose time the hitch actually appears in. Work that
## can be timed directly (a `load()`, a `SpriteFrames` copy) uses `note()` instead and carries
## its own measured cost.

const EVENTS := 16
const RING := 512
## ~5 s at 60 fps. The ring holds more so a 30 fps window is still a real 5 s.
const WINDOW := 300
## Slow frames kept for the overlay, and the events one frame can carry.
const SLOW := 20
const EV_MAX := 10

## Event kinds, in the order the overlay reads them.
const EV_STATE := 0
const EV_ANIM := 1
const EV_DRAW := 2
const EV_FX := 3
const EV_AUDIO := 4
const EV_HUD := 5
const EV_READBACK := 6

const EV_LABEL := ["STATE", "ANIM", "DRAW", "FX", "AUDIO", "HUD", "READBACK"]

static var enabled := false

static var _ring := PackedFloat32Array()
static var _head := 0
static var _size := 0
static var _frames := 0
static var _over_33 := 0
static var _over_50 := 0
static var _events: Array[String] = []
static var _seen: Dictionary = {}
## Stamped during this frame, published on the next one.
static var _fresh: Array[String] = []
## Stamped during the previous frame, published now.
static var _due: Array[String] = []

## This frame's events, written in place; `_ev_n` resets at the end of every frame.
static var _ev_kind := PackedInt32Array()
static var _ev_who: Array[StringName] = []
static var _ev_what: Array[StringName] = []
static var _ev_n := 0
## The last SLOW frames over 50 ms, newest last, already formatted.
static var _slow: Array[String] = []


## Switch the recorder on or off. Called once, from `TestArena._ready`, before anything that
## might record an event (the boot's own SpriteFrames copy included).
static func configure(on: bool) -> void:
	enabled = on
	if _ring.size() != RING:
		_ring.resize(RING)
		_head = 0
		_size = 0
	if _ev_kind.size() != EV_MAX:
		_ev_kind.resize(EV_MAX)
		_ev_who.resize(EV_MAX)
		_ev_what.resize(EV_MAX)
	if not on:
		_events.clear()
		_seen.clear()
		_fresh.clear()
		_due.clear()
		_slow.clear()
		_ev_n = 0


## Note something that happened in the frame being rendered, for a frame that turns out slow.
## `kind` is one of the EV_* constants; `who` is the fighter/side or system, `what` the event.
## One static bool read and three array writes: no allocation, no String, no dictionary.
static func event(kind: int, who: StringName, what: StringName) -> void:
	if not enabled:
		return
	if _ev_n >= EV_MAX:
		return
	_ev_kind[_ev_n] = kind
	_ev_who[_ev_n] = who
	_ev_what[_ev_n] = what
	_ev_n += 1


## One call per rendered frame with that frame's wall time in milliseconds.
static func frame(ms: float) -> void:
	if not enabled:
		return
	_frames += 1
	if ms > 33.0:
		_over_33 += 1
	if ms > 50.0:
		_over_50 += 1
		_log_slow(ms)
	_ring[_head] = ms
	_head = (_head + 1) % RING
	_size = mini(_size + 1, RING)
	_ev_n = 0
	for line in _due:
		_push("%6.1f ms  %s" % [ms, line])
	_due.clear()
	var swap := _due
	_due = _fresh
	_fresh = swap
	_fresh.clear()


## Queue a first-use label; it is published with the next frame's measured cost.
static func stamp(label: String) -> void:
	if not enabled:
		return
	if _fresh.size() >= EVENTS:
		return
	_fresh.append(label)


## Record a first-use whose cost was measured directly (a load, a sheet copy).
static func note(label: String, ms: float) -> void:
	if not enabled:
		return
	_push("%6.2f ms  %s" % [ms, label])


## The first time a fighter drawing is asked for by the 2D-match billboard. One entry per
## distinct drawing per fighter, so the list reads as "which art first appeared when".
static func first_draw(key: String, anim: String) -> void:
	if not enabled:
		return
	var id := key + "/" + anim
	if _seen.has(id):
		return
	_seen[id] = true
	stamp("first draw " + id)


## Format this frame's events into one line and keep it. Only reached on a frame over 50 ms,
## so the String work below can never touch a normal frame.
static func _log_slow(ms: float) -> void:
	var line := "%6.1f ms" % ms
	if _ev_n == 0:
		line += "  (no recorded event)"
	else:
		for i in _ev_n:
			var kind := _ev_kind[i]
			var label: String = EV_LABEL[kind] if kind >= 0 and kind < EV_LABEL.size() else "?"
			line += "  ·  %s %s %s" % [String(_ev_who[i]), label, String(_ev_what[i])]
	if _slow.size() >= SLOW:
		_slow.pop_front()
	_slow.append(line)


static func _push(line: String) -> void:
	if _events.size() >= EVENTS:
		_events.pop_front()
	_events.append(line)


static func frames() -> int:
	return _frames


static func over_33() -> int:
	return _over_33


static func over_50() -> int:
	return _over_50


## Mean of the last ~5 s of rendered frames, in milliseconds.
static func avg_ms() -> float:
	var take := mini(_size, WINDOW)
	if take <= 0:
		return 0.0
	var total := 0.0
	for i in take:
		total += _ring[(_head - 1 - i + RING * 2) % RING]
	return total / float(take)


## Worst frame of the last ~5 s, in milliseconds.
static func max_ms() -> float:
	var take := mini(_size, WINDOW)
	var worst := 0.0
	for i in take:
		worst = maxf(worst, _ring[(_head - 1 - i + RING * 2) % RING])
	return worst


## The last frame's time, in milliseconds.
static func last_ms() -> float:
	if _size <= 0:
		return 0.0
	return _ring[(_head - 1 + RING) % RING]


## Newest last. Rebuilt only when the overlay redraws (4 times a second).
static func events() -> Array[String]:
	return _events.duplicate()


## The last SLOW frames over 50 ms with what happened in them, newest last.
static func slow() -> Array[String]:
	return _slow.duplicate()


## Clear the frame statistics and keep the first-use list. Called once, when LOADING lifts: the
## overlay reports the match, and the boot's own 20 s of first frames are not a match hitch.
static func reset_frames() -> void:
	_frames = 0
	_over_33 = 0
	_over_50 = 0
	_head = 0
	_size = 0
	_ev_n = 0

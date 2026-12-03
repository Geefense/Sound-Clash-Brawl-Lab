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


## Switch the recorder on or off. Called once, from `TestArena._ready`, before anything that
## might record an event (the boot's own SpriteFrames copy included).
static func configure(on: bool) -> void:
	enabled = on
	if _ring.size() != RING:
		_ring.resize(RING)
		_head = 0
		_size = 0
	if not on:
		_events.clear()
		_seen.clear()
		_fresh.clear()
		_due.clear()


## One call per rendered frame with that frame's wall time in milliseconds.
static func frame(ms: float) -> void:
	if not enabled:
		return
	_frames += 1
	if ms > 33.0:
		_over_33 += 1
	if ms > 50.0:
		_over_50 += 1
	_ring[_head] = ms
	_head = (_head + 1) % RING
	_size = mini(_size + 1, RING)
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


## Clear the frame statistics and keep the first-use list. Called once, when LOADING lifts: the
## overlay reports the match, and the boot's own 20 s of first frames are not a match hitch.
static func reset_frames() -> void:
	_frames = 0
	_over_33 = 0
	_over_50 = 0
	_head = 0
	_size = 0

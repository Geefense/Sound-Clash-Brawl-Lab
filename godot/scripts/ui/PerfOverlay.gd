class_name PerfOverlay
extends CanvasLayer
## `&perf=1` on-screen readout (2026-12-04): current frame time, the last 5 s average and
## maximum, how many frames went over 33 ms and over 50 ms, a rolling list of first-use
## events with the milliseconds that paid for them, and — PART XVI A1 — the last 20 frames
## over 50 ms with what happened in each of them (state/animation changes per fighter, first
## draws, effect spawns, audio starts, HUD rebuilds, read-backs).
##
## It draws the numbers `PerfProbe` records and nothing else. It is created only when the URL
## asks for it, so the shipped build has no overlay node, no per-frame work and no extra draw.
## The same figures are mirrored into `window.SC_PERF` in the Web build so a capture harness can
## read them without OCR.

## PART XVII P1 (2026-12-04): twice a second instead of four times. The overlay used to rebuild
## six formatted Strings and hand the whole payload — events and slow-frame list included — to
## `JavaScriptBridge.eval` four times a second, which on a Chromebook is a synchronous JS call
## plus a JSON parse in the middle of the render loop. The readout is just as readable at 2 Hz
## and costs half the work, and `_publish()` now sends only what a capture harness reads.
const REFRESH := 0.5
const SHOWN_EVENTS := 7

var label: Label = null
var slow_label: Label = null
var _age := 0.0
var _lines: Array[String] = []
var _slow_lines: Array[String] = []


func _ready() -> void:
	layer = 9
	label = _make_label(Vector2(14.0, 84.0), 12, Color(0.70, 1.0, 0.76))
	# The slow-frame list sits under the counters and runs to the bottom of the canvas.
	slow_label = _make_label(Vector2(14.0, 232.0), 9, Color(1.0, 0.86, 0.55))
	_rebuild()


func _make_label(at: Vector2, size: int, tint: Color) -> Label:
	var node := Label.new()
	node.position = at
	node.add_theme_font_size_override("font_size", size)
	node.add_theme_color_override("font_color", tint)
	node.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	node.add_theme_constant_override("outline_size", 4)
	add_child(node)
	return node


func _process(delta: float) -> void:
	_age += delta
	if _age < REFRESH:
		return
	_age = 0.0
	_rebuild()


## The overlay's own text, newest build. Headless checks read this instead of the screen.
func lines() -> Array[String]:
	return _lines.duplicate()


## The slow-frame block, one entry per frame over 50 ms.
func slow_lines() -> Array[String]:
	return _slow_lines.duplicate()


func _rebuild() -> void:
	_lines.clear()
	_lines.append("PERF  %.1f ms now   %.1f avg   %.1f max (5 s)" % [
		PerfProbe.last_ms(), PerfProbe.avg_ms(), PerfProbe.max_ms()])
	_lines.append("frames %d   over 33 ms %d   over 50 ms %d" % [
		PerfProbe.frames(), PerfProbe.over_33(), PerfProbe.over_50()])
	var events := PerfProbe.events()
	if events.is_empty():
		_lines.append("first use  (none since boot)")
	else:
		_lines.append("first use (ms)")
		var take := mini(events.size(), SHOWN_EVENTS)
		for i in range(events.size() - take, events.size()):
			_lines.append("  " + events[i])
	label.text = "\n".join(_lines)
	_slow_lines = PerfProbe.slow()
	if _slow_lines.is_empty():
		slow_label.text = "SLOW > 50 ms  (none yet)"
	else:
		slow_label.text = "SLOW > 50 ms (last %d)\n%s" % [
			_slow_lines.size(), "\n".join(_slow_lines)]
	_publish()


## Mirror the readout into the page for a capture harness: no OCR, no guessing at pixels.
## The first-use list rides on `window.SC_BOOT` (published once, by TestArena), so it is not
## re-stringified here. Unchanged text is not re-published at all.
var _published := ""


func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var payload := {
		"text": label.text,
		"slow_text": slow_label.text,
		"last_ms": PerfProbe.last_ms(),
		"avg_ms": PerfProbe.avg_ms(),
		"max_ms": PerfProbe.max_ms(),
		"frames": PerfProbe.frames(),
		"over_33": PerfProbe.over_33(),
		"over_50": PerfProbe.over_50(),
	}
	var body := JSON.stringify(payload)
	if body == _published:
		return
	_published = body
	JavaScriptBridge.eval("window.SC_PERF=%s" % body, true)

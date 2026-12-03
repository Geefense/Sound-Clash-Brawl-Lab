class_name PerfOverlay
extends CanvasLayer
## `&perf=1` on-screen readout (2026-12-04): current frame time, the last 5 s average and
## maximum, how many frames went over 33 ms and over 50 ms, and a rolling list of first-use
## events with the milliseconds that paid for them.
##
## It draws the numbers `PerfProbe` records and nothing else. It is created only when the URL
## asks for it, so the shipped build has no overlay node, no per-frame work and no extra draw.
## The same figures are mirrored into `window.SC_PERF` in the Web build so a capture harness can
## read them without OCR.

const REFRESH := 0.25
const SHOWN_EVENTS := 7

var label: Label = null
var _age := 0.0
var _lines: Array[String] = []


func _ready() -> void:
	layer = 9
	label = Label.new()
	label.name = "PerfText"
	label.position = Vector2(14.0, 92.0)
	label.add_theme_font_size_override("font_size", 12)
	label.add_theme_color_override("font_color", Color(0.70, 1.0, 0.76))
	label.add_theme_color_override("font_outline_color", Color(0.0, 0.0, 0.0, 0.85))
	label.add_theme_constant_override("outline_size", 4)
	add_child(label)
	_rebuild()


func _process(delta: float) -> void:
	_age += delta
	if _age < REFRESH:
		return
	_age = 0.0
	_rebuild()


## The overlay's own text, newest build. Headless checks read this instead of the screen.
func lines() -> Array[String]:
	return _lines.duplicate()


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
	_publish()


## Mirror the readout into the page for a capture harness: no OCR, no guessing at pixels.
func _publish() -> void:
	if not OS.has_feature("web"):
		return
	var payload := {
		"text": label.text,
		"last_ms": PerfProbe.last_ms(),
		"avg_ms": PerfProbe.avg_ms(),
		"max_ms": PerfProbe.max_ms(),
		"frames": PerfProbe.frames(),
		"over_33": PerfProbe.over_33(),
		"over_50": PerfProbe.over_50(),
		"events": PerfProbe.events(),
	}
	JavaScriptBridge.eval("window.SC_PERF=%s" % JSON.stringify(payload), true)

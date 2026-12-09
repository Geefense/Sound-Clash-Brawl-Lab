class_name QaFlags
extends RefCounted
## PART XXXVII — the one place the opt-in graphics candidates read their URL flag.
##
## Three candidates land in the same build this pass (mipmaps, the visible idle groove, the
## jacket colour copies) and each one has to be switchable on its own. Reading them here, with
## one inert helper, keeps three workers out of `TestArena._ready` — the file all three would
## otherwise have had to edit — and keeps a normal run free of every candidate: a flag is on
## only when its parameter is exactly `1`, and off everywhere else, including headless (no
## browser, so the query is empty and nothing can arm itself in a test).
##
## The query is read once, lazily, from the page the game is on. `JavaScriptBridge.eval` is
## only valid in a Web build, so the desktop/headless path returns "" without touching it.

const ENABLED := "1"

static var _query := ""
static var _read := false


## The page's `window.location.search` (with the leading `?`), or "" outside a Web build.
static func query() -> String:
	if not _read:
		_read = true
		if OS.has_feature("web"):
			var raw = JavaScriptBridge.eval("window.location.search", true)
			if raw != null:
				_query = String(raw)
	return _query


## One parameter's value, or "" when it is absent. `&a=1&b=2` → `param("b")` is `"2"`.
static func param(name: String) -> String:
	var q := query()
	if q.is_empty():
		return ""
	var body := q.trim_prefix("?")
	for pair in body.split("&", false):
		var cut := pair.find("=")
		if cut < 0:
			if pair == name:
				return ENABLED
			continue
		if pair.substr(0, cut) == name:
			return pair.substr(cut + 1)
	return ""


## True only for the exact value `1`, so a near miss (`&groove=0`, `&groove=yes`) is off.
static func is_on(name: String) -> bool:
	return param(name) == ENABLED


## Reset the cached query. Only the flag checks call this, between cases of one headless run.
static func forget() -> void:
	_query = ""
	_read = false

class_name MatchBoundsOverlay
extends Node3D
## `&qa_lim=1` — the invisible corners, drawn (PART XXVII, 2026-12-06).
##
## Two tall unshaded planes stand exactly on the rectangles the simulation clamps to:
## `BaseFighter.STAGE_LEFT` (70) and `BaseFighter.STAGE_RIGHT` (1210), converted with the
## arena's own 2D→3D mapping (`Arena3D.PX_PER_M` 140, floor row 600, centre column 640), so a
## capture shows where the sand stops being walkable instead of where the painting happens to
## end. Nothing here writes a position, a state or a limit: it only reads `STAGE_LEFT`,
## `STAGE_RIGHT`, the fighters' X, and the live camera's X.
##
## It also publishes `window.SC_LIM` once per frame so a signed-out capture can read the same
## numbers the picture shows: both limits in pixels and metres, the camera's own clamp, where
## the camera actually is, and which limit (if either) each body is pinned against.
##
## Inert without the parameter: `TestArena` only builds this node when the URL asked for it.

const PX_PER_M := 140.0
const FLOOR_PX := 600.0
const CENTER_PX := 640.0
## 3 m of height reads as a wall behind a 1.54 m fighter without crossing the timer band.
const WALL_HEIGHT_M := 3.0
const WALL_HALF_WIDTH_M := 0.035
const LEFT_COLOR := Color(1.0, 0.30, 0.85, 0.55)
const RIGHT_COLOR := Color(1.0, 0.72, 0.10, 0.55)
## A body within this many pixels of a limit counts as pinned (the clamp itself is exact).
const PINNED_PX := 0.6
const WALL_COLOR_INDEX_LEFT := 0
const WALL_COLOR_INDEX_RIGHT := 1

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var quads: Array[MeshInstance3D] = []


func setup(arena_node: Node) -> void:
	name = "MatchBoundsOverlay"
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	_build(WALL_COLOR_INDEX_LEFT, BaseFighter.STAGE_LEFT)
	_build(WALL_COLOR_INDEX_RIGHT, BaseFighter.STAGE_RIGHT)


func _build(index: int, px: float) -> void:
	var quad := MeshInstance3D.new()
	quad.name = "Limit%d" % index
	quad.mesh = _unit_quad()
	quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.no_depth_test = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.albedo_color = LEFT_COLOR if index == WALL_COLOR_INDEX_LEFT else RIGHT_COLOR
	quad.material_override = mat
	quad.position = Vector3((px - CENTER_PX) / PX_PER_M, WALL_HEIGHT_M * 0.5, 0.06)
	quad.scale = Vector3(WALL_HALF_WIDTH_M * 2.0, WALL_HEIGHT_M, 1.0)
	add_child(quad)
	quads.append(quad)


func _process(_delta: float) -> void:
	if not OS.has_feature("web"):
		return
	JavaScriptBridge.eval("window.SC_LIM=%s" % JSON.stringify(_payload()), true)


func _payload() -> Dictionary:
	var camera_x := 0.0
	var cam_min := 0.0
	var cam_max := 0.0
	var arena3d: Node = arena.get("arena3d")
	if arena3d != null:
		var cam: Camera3D = arena3d.get("camera")
		if cam != null:
			camera_x = cam.global_position.x
		cam_min = Arena3D.CAMERA_MIN_X
		cam_max = Arena3D.CAMERA_MAX_X
	var x1 := p1.global_position.x if p1 != null else 0.0
	var x2 := p2.global_position.x if p2 != null else 0.0
	return {
		"left_px": BaseFighter.STAGE_LEFT,
		"right_px": BaseFighter.STAGE_RIGHT,
		"left_m": (BaseFighter.STAGE_LEFT - CENTER_PX) / PX_PER_M,
		"right_m": (BaseFighter.STAGE_RIGHT - CENTER_PX) / PX_PER_M,
		"px_per_m": PX_PER_M,
		"camera_x_m": camera_x,
		"camera_min_m": cam_min,
		"camera_max_m": cam_max,
		"camera_at_min": cam_min > 0.0 and is_equal_approx(camera_x, cam_min),
		"camera_at_max": is_equal_approx(camera_x, cam_max),
		"p1_x": x1,
		"p2_x": x2,
		"p1_sole_m": p1.sole_height_m() if p1 != null else 0.0,
		"gap_px": absf(x2 - x1),
		"p1_at_left": x1 <= BaseFighter.STAGE_LEFT + PINNED_PX,
		"p1_at_right": x1 >= BaseFighter.STAGE_RIGHT - PINNED_PX,
		"p2_at_left": x2 <= BaseFighter.STAGE_LEFT + PINNED_PX,
		"p2_at_right": x2 >= BaseFighter.STAGE_RIGHT - PINNED_PX,
	}


func _unit_quad() -> ArrayMesh:
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = PackedVector3Array([
		Vector3(-0.5, -0.5, 0.0), Vector3(0.5, -0.5, 0.0),
		Vector3(0.5, 0.5, 0.0), Vector3(-0.5, 0.5, 0.0)])
	arrays[Mesh.ARRAY_TEX_UV] = PackedVector2Array([
		Vector2(0.0, 1.0), Vector2(1.0, 1.0), Vector2(1.0, 0.0), Vector2(0.0, 0.0)])
	arrays[Mesh.ARRAY_INDEX] = PackedInt32Array([0, 1, 2, 0, 2, 3])
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh

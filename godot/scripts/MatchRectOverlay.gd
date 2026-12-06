class_name MatchRectOverlay
extends Node3D
## `&qa_rects=1` — the live hurt and attack rectangles, drawn over both fighters in the REAL
## match at the match camera (PART XIX, 2026-12-05).
##
## The BOX practice drill already draws its rects in the 2D gym (`GymOverlay`); this is the same
## information on the 3D fighting plane, where a 2D billboard can hide whether a contact looks
## plausible. It reads `BaseFighter.hurt_rect()` and `BaseFighter.attack_volume()` — the exact
## rectangles the simulation collides with — and never writes one.
##
## Inert without the parameter. Five quads are built once and reused, so a frame costs a
## handful of transform writes and no allocation. Colours: cyan = hurtbox, red = the live strike
## volume, amber = the strike volume of a committed attack that is not active yet, green = the
## preview air mic swing's temporary box (`&airswing=1`, PART XXVI).
##
## 2D px → metres uses the arena's own mapping (`Arena3D.PX_PER_M` 140, floor row 600, centre
## column 640), so the overlay lands where the fight actually is.

const PX_PER_M := 140.0
const FLOOR_PX := 600.0
const CENTER_PX := 640.0
const HURT_COLOR := Color(0.25, 0.95, 1.0, 0.28)
const STRIKE_COLOR := Color(1.0, 0.15, 0.10, 0.34)
const WINDUP_COLOR := Color(1.0, 0.72, 0.10, 0.26)
const AIRSWING_COLOR := Color(0.45, 1.0, 0.35, 0.40)

var arena: Node = null
var p1: BaseFighter = null
var p2: BaseFighter = null
var quads: Array[MeshInstance3D] = []
var mats: Array[StandardMaterial3D] = []


func setup(arena_node: Node) -> void:
	name = "MatchRectOverlay"
	arena = arena_node
	p1 = arena_node.p1
	p2 = arena_node.p2
	for i in 5:
		var quad := MeshInstance3D.new()
		quad.name = "Rect%d" % i
		quad.mesh = _unit_quad()
		quad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		quad.visible = false
		var mat := StandardMaterial3D.new()
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.no_depth_test = true
		mat.cull_mode = BaseMaterial3D.CULL_DISABLED
		mat.albedo_color = HURT_COLOR if i < 2 else WINDUP_COLOR
		quad.material_override = mat
		add_child(quad)
		quads.append(quad)
		mats.append(mat)


func _process(_delta: float) -> void:
	if p1 == null or p2 == null:
		return
	_place(0, p1.hurt_rect(), true, false)
	_place(1, p2.hurt_rect(), true, false)
	_place(2, p1.attack_volume() if _committed(p1) else Rect2(), _committed(p1), _live(p1))
	_place(3, p2.attack_volume() if _committed(p2) else Rect2(), _committed(p2), _live(p2))
	# PART XXVI: the preview air swing's own volume, only while it is live and only on P1. An
	# empty rect (the hook is off) leaves the quad invisible.
	_place(4, p1.air_swing_rect(), true, false)


func _committed(f: BaseFighter) -> bool:
	return f.state in [BaseFighter.State.ATTACK_STARTUP, BaseFighter.State.ATTACK_ACTIVE,
		BaseFighter.State.ATTACK_RECOVERY]


func _live(f: BaseFighter) -> bool:
	return f.state == BaseFighter.State.ATTACK_ACTIVE


func _place(index: int, rect: Rect2, on: bool, live: bool) -> void:
	var quad := quads[index]
	quad.visible = on and rect.size.x > 0.0 and rect.size.y > 0.0
	if not quad.visible:
		return
	var mat := mats[index]
	if index == 4:
		mat.albedo_color = AIRSWING_COLOR
	else:
		mat.albedo_color = STRIKE_COLOR if live else (HURT_COLOR if index < 2 else WINDUP_COLOR)
	var left := (rect.position.x - CENTER_PX) / PX_PER_M
	var top := (FLOOR_PX - rect.position.y) / PX_PER_M
	var bottom := (FLOOR_PX - (rect.position.y + rect.size.y)) / PX_PER_M
	quad.position = Vector3(left + rect.size.x / PX_PER_M * 0.5, (top + bottom) * 0.5, 0.03)
	quad.scale = Vector3(rect.size.x / PX_PER_M, maxf(top - bottom, 0.001), 1.0)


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

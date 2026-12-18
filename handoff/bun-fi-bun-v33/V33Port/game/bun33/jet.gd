extends MeshInstance3D
## Presentation only. The caller owns the attack clock, collision and outcome.
const FIRE = preload("flame.gdshader")
const HIT = preload("fused.png")
const FREE = preload("ink.png")
const CONTACT := 41
const END_HIT := 71
const END_MISS := 76
var mat := ShaderMaterial.new()

func _ready() -> void:
	mesh = QuadMesh.new()
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mat.shader = FIRE
	mat.render_priority = 1
	material_override = mat
	hide()

# anchor is the lighter tip. The basis supplies camera right and up.
func present(tick: int, struck: bool, left: bool, anchor: Vector3, camera_basis: Basis, units: float) -> void:
	visible = tick >= 39 and tick < (END_HIT if struck else END_MISS)
	if not visible:
		return
	var phase := 1 if struck else 2
	var center := Vector2(364,140) if struck else Vector2(271,45.57)
	var size := Vector2(738,426) if struck else Vector2(546,379.75)
	if tick < CONTACT:
		phase = 0
		var length_px := 64.0 if tick == 39 else 232.0
		size = Vector2(length_px, length_px * 0.41)
		center = Vector2(length_px * 0.5 - 1.0,0)
	var axes := camera_basis.orthonormalized()
	var delta := Vector3(-center.x if left else center.x,-center.y,0) * units
	global_transform = Transform3D(axes,anchor + axes * delta)
	mesh.size = size * units
	mat.set_shader_parameter("flame", HIT if phase == 1 else FREE)
	mat.set_shader_parameter("phase",phase)
	mat.set_shader_parameter("mirror",left)
	mat.set_shader_parameter("frame_clock",float(tick+3))
	mat.set_shader_parameter("opacity",clampf((76.0-tick)/5.0,0.0,1.0) if phase==2 else 1.0)

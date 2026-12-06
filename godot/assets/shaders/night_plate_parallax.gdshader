// PART XXIX A2 (2026-12-06) — PROTOTYPE, default OFF (`&parallax=<px>`).
//
// The approved Night Stage Wide painting is one flat image, so there is no depth to read. Rather
// than repaint or slice it, this shader treats it as three horizontal depth tiers measured off its
// own composition: everything above the waterline (row 0.576) is the far tier and never moves; the
// sea-and-cabinet strip between the waterline and the row the cabinets stand on (0.6854) is the
// middle tier and moves a share of the travel; the empty sand below it is the near tier and moves
// the full amount. The painting stays byte-identical — no slice, no repaint, no new texture.
//
// `camera_x` is the followed camera's world X in metres; `shift_uv` converts that into painting-UV
// at tier weight 1. The quad is overscanned by Arena3D just enough that no tier can sample past
// the painting's border, and the painted ground line is pinned, so the seam under the fighters'
// feet does not move when the prototype is on.
shader_type spatial;
render_mode unshaded, cull_disabled, depth_draw_never, fog_disabled, shadows_disabled;

uniform sampler2D plate : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform float camera_x = 0.0;
uniform float shift_uv = 0.0;
uniform float row_horizon = 0.576;
uniform float row_ground = 0.6854;
uniform float tier_mid = 0.5;
// ~2 rows of the 941-row painting: wide enough to hide the step, narrow enough that no object
// in the painting visibly bends across it.
uniform float feather_rows = 0.0022;

float tier_weight(float y) {
	float mid = smoothstep(row_horizon - feather_rows, row_horizon + feather_rows, y);
	float near = smoothstep(row_ground - feather_rows, row_ground + feather_rows, y);
	return mix(tier_mid * mid, 1.0, near);
}

void fragment() {
	float w = tier_weight(UV.y);
	vec2 uv = vec2(UV.x + camera_x * shift_uv * w, UV.y);
	ALBEDO = texture(plate, uv).rgb;
	ALPHA = 1.0;
}

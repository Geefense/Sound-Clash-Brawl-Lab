shader_type spatial;
// Night-only playable sand (preview/sprite-test, PART T, 2026-11-29).
//
// The shared Arena3D sand is a flat StandardMaterial3D whose albedo the time-of-day preset
// re-grades. At Night that flat card was the problem the owner reported: the moon key and the
// camera fill are both cool, and the cyan stage omni (energy 1.6, range 6 m, 1.2 m over the
// fight line) sat directly on the only stage surface left — the sand. Measured before the pass:
// the floor rendered 91,110,168 against the painting's 150,152,158 wet sand, so the foreground
// read as water and the layer join was a hard horizontal line.
//
// This material is bound ONLY while the sprite preview is on the Night preset:
//   * a warm moonlit base carried mostly by EMISSION, so the sand stays a warm tan whatever the
//     blue key does, with a low lit albedo that still answers the lighting;
//   * a seamless procedural grain/ripple multiplier on BOTH terms, so the foreground has
//     low-contrast sand texture and no visible tiling;
//   * a WET BAND whose colour is the painting's own shoreline row, feathered by a smoothstep in
//     WORLD Z so the 3D floor meets the painted beach without a step.
//
// No transparency, no depth tricks, no screen-space work: gl_compatibility / WebGL2 safe.

render_mode diffuse_lambert;

// Display targets, not albedo. The night rig is strongly blue, so a neutral albedo reads cyan;
// the warm base is therefore carried by emission and calibrated against a rendered capture.
uniform vec3 dry_glow : source_color = vec3(0.50, 0.40, 0.30);
uniform vec3 dry_albedo : source_color = vec3(0.30, 0.24, 0.12);
// Display target sampled from the painting's wet-sand band (sRGB 150,152,158).
uniform vec3 wet_colour : source_color = vec3(0.556, 0.564, 0.585);
uniform sampler2D grain : filter_linear_mipmap, repeat_enable;
// Repeats across the 24 x 18 m plane: ~3.4 x 3.6 m per tile. Low contrast, so no visible tiling
// at the fight camera's 4-10 m.
uniform vec2 grain_scale = vec2(7.0, 5.0);
uniform float grain_min = 0.82;
uniform float grain_max = 1.0;
// World Z where the wet band starts (nearer) and ends (the floor's far edge at -12.5 m).
uniform float wet_start_z = -9.8;
uniform float wet_end_z = -12.5;
// Exposure compensation for the emitted wet band, so it lands on the painting's colour on screen.
uniform float wet_gain = 1.07;
// NIGHT MOCKUP SEAM (2026-11-29): the `night_mockup` profile hangs the Night plate on its own
// plane, so the playable floor's FAR EDGE meets the plate at a known screen row. `seam_colour`
// is the plate's own colour sampled at that row, and the last `seam_start_z`…`seam_end_z`
// metres of floor converge onto it, so the join has no luminance step. `seam_strength` is 0.0
// for every other preset and for the production Night pass — this changes nothing until the
// profile is on.
uniform vec3 seam_colour : source_color = vec3(0.498, 0.690, 0.757);
uniform float seam_strength = 0.0;
uniform float seam_start_z = -10.9;
uniform float seam_end_z = -12.5;
// NIGHT MOCKUP FOREGROUND (2026-11-29): the approved composition's sand darkens and warms as it
// comes toward the lens. This is the same idea in world Z, gated by `near_strength` so only the
// mockup profile draws it: 0.0 everywhere else, including the production Night pass.
uniform vec3 near_colour : source_color = vec3(0.52, 0.33, 0.24);
uniform float near_strength = 0.0;
uniform float near_start_z = -7.0;
uniform float near_end_z = 0.8;

varying float world_z;

void vertex() {
	world_z = (MODEL_MATRIX * vec4(VERTEX, 1.0)).z;
}

void fragment() {
	float g = mix(grain_min, grain_max, texture(grain, UV * grain_scale).r);
	float wet = 1.0 - smoothstep(wet_end_z, wet_start_z, world_z);
	float seam = smoothstep(seam_start_z, seam_end_z, world_z) * seam_strength;
	vec3 warm = dry_glow * g * (1.0 - wet);
	vec3 cool = wet_colour * wet * wet_gain;
	float near = smoothstep(near_start_z, near_end_z, world_z) * near_strength;
	vec3 lit = mix(warm + cool, near_colour * (0.80 + 0.20 * g), near);
	ALBEDO = dry_albedo * g * (1.0 - wet) * (1.0 - seam);
	EMISSION = mix(lit, seam_colour, seam);
	ROUGHNESS = 1.0;
	// No specular lobe: on a large flat floor it only reflects the blue key, which is what had
	// the sand reading as pale cyan water.
	SPECULAR = 0.0;
}

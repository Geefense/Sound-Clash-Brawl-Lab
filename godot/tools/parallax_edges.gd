extends SceneTree
## PART XXIX A2 (2026-12-06) — headless check for the painted-plate parallax PROTOTYPE.
##
## Run with:
##   godot --headless --path godot --script res://tools/parallax_edges.gd
##
## Boots the real `TestArena.tscn` with the Night stage's approved WIDE plate and proves four
## things without a GPU:
##
##   1. DEFAULT OFF — with no `&parallax=`, the strength is 0.0, the plate keeps the shipped
##      unshaded `StandardMaterial3D`, the quad is NOT overscanned, and the painted ground line
##      sits on exactly the same world row as the shipped build.
##   2. NO EXPOSED EDGES — for every strength and every camera X out to the real ±4.07 m clamp,
##      the widest tier shift is inside the overscan margin, and the sampled UV at either frame
##      edge stays inside [0, 1], so the painting's border can never be pulled into view.
##   3. NO LETTERBOX — the plate always covers at least the full frame height at its own plane.
##   4. GROUND SEAM PINNED — the painted row the cabinets stand on lands on the same world Y
##      with the prototype on as with it off, so the seam under the fighters' feet does not move.
##
## Writes `res://qa/p29-stage/parallax_bands.json` and exits non-zero if any check fails.

const QAMatch := preload("res://tools/qa_match.gd")
const JSON_PATH := "res://qa/p29-stage/parallax_bands.json"
const STRENGTHS := [2.0, 4.0, 6.0]
const CAMERA_XS := [-4.07, -2.0, 0.0, 2.0, 4.07]

var report := {
	"build": "PART XXIX A2 painted-plate parallax prototype",
	"flag": "&parallax=<px> (default off; 1 = 2.0 px per metre)",
	"plate": "res://assets/stages/stage_night_wide.png",
	"default_off": {},
	"prototype": {},
	"checks": [],
	"failures": [],
}
var _failed := false


func _initialize() -> void:
	_run()


func _check(label: String, ok: bool, detail: String) -> void:
	report["checks"].append({"check": label, "ok": ok, "detail": detail})
	print("%s  %s — %s" % ["PASS" if ok else "FAIL", label, detail])
	if not ok:
		_failed = true
		report["failures"].append(label)


func _run() -> void:
	var arena = await QAMatch.boot(self, &"feedback", &"lickshot", 1, false)
	if arena == null:
		print("FAIL: no arena")
		quit(1)
		return
	var a3d = arena.get("arena3d")
	if a3d == null:
		print("FAIL: no arena3d")
		quit(1)
		return
	var consts: Dictionary = a3d.get_script().get_script_constant_map()
	var plane_z: float = float(consts.get("NIGHT_PAINTED_PLANE_Z", -13.5))
	var ground_row: float = float(a3d.call("night_plate_ground_row"))
	var rows: Vector2 = a3d.call("night_painted_ground_rows")

	# ---- 1. shipped path: no flag, no shader, no overscan -------------------
	var strength_off: float = a3d.call("parallax_strength")
	var plate = a3d.get("_night_painted_plate")
	if plate == null:
		a3d.call("set_night_painted", true)
		plate = a3d.get("_night_painted_plate")
	if plate == null:
		print("FAIL: no Night plate on this stage")
		quit(1)
		return
	var mat_off = plate.material_override
	a3d.call("_place_night_painted_plate")
	var scale_off: Vector3 = plate.scale
	var y_off: float = plate.position.y
	var ground_y_off: float = y_off - (ground_row - 0.5) * scale_off.y
	var frame_h_off: float = _frame_height(a3d, plane_z)
	report["default_off"] = {
		"strength": strength_off,
		"material": mat_off.get_class() if mat_off != null else "none",
		"quad_scale": [snappedf(scale_off.x, 0.0001), snappedf(scale_off.y, 0.0001)],
		"quad_y": snappedf(y_off, 0.0001),
		"frame_fill_ratio": snappedf(scale_off.y / frame_h_off, 0.000001),
		"ground_row_world_y": snappedf(ground_y_off, 0.0001),
		"ground_row_of_plane": snappedf(rows.y, 0.0001),
	}
	_check("default off: strength is 0.0", is_zero_approx(strength_off), "strength %.3f" % strength_off)
	_check("default off: shipped StandardMaterial3D", mat_off != null and mat_off.get_class() == "StandardMaterial3D",
		mat_off.get_class() if mat_off != null else "none")
	_check("default off: quad is not overscanned", is_equal_approx(scale_off.y / frame_h_off, 1.0),
		"fill ratio %.6f" % (scale_off.y / frame_h_off))

	# ---- 1b. the shader source itself parses, and declares the uniforms we drive ----------
	var shader_res := load("res://assets/shaders/night_plate_parallax.gdshader") as Shader
	var uniforms: Array = shader_res.get_shader_uniform_list() if shader_res != null else []
	var uniform_names: Array = []
	for u in uniforms:
		uniform_names.append(String(u.get("name", "")))
	report["shader_uniforms"] = uniform_names
	for required in ["plate", "camera_x", "shift_uv", "row_horizon", "row_ground", "tier_mid",
			"feather_rows"]:
		_check("shader declares `%s`" % required, uniform_names.has(required), str(uniform_names))

	# ---- 2. each strength: margins, edges, seam ----------------------------
	var per_strength: Array = []
	for strength in STRENGTHS:
		a3d.call("set_parallax_strength", float(strength))
		await physics_frame
		await physics_frame
		a3d.call("_place_night_painted_plate")
		plate = a3d.get("_night_painted_plate")
		var mat_on = plate.material_override
		var scale_on: Vector3 = plate.scale
		var y_on: float = plate.position.y
		var ground_y_on: float = y_on - (ground_row - 0.5) * scale_on.y
		var frame_h_on: float = _frame_height(a3d, plane_z)
		var overscan: float = scale_on.y / frame_h_on
		var samples: Array = []
		var worst_edge := 1.0
		var worst_shift := 0.0
		var widest_margin := 1e9
		for cam_x in CAMERA_XS:
			var layout: Dictionary = a3d.call("parallax_layout", float(cam_x))
			var margin: float = float(layout["overscan_margin_px"])
			var art_w: float = float(layout["art_width_px"])
			var widest: float = float(layout["widest_shift_px"])
			widest_margin = minf(widest_margin, margin - widest)
			worst_shift = maxf(worst_shift, widest)
			# The frame shows UV [left_edge, right_edge]; a tier shifts the sample by
			# shift_px/art_w. At weight 1 the near tier is the worst case in both directions.
			var half := 0.5 / overscan
			var shift_uv := widest / art_w
			var left := (0.5 - half) + (shift_uv if float(cam_x) >= 0.0 else -shift_uv)
			var right := (0.5 + half) + (shift_uv if float(cam_x) >= 0.0 else -shift_uv)
			worst_edge = minf(worst_edge, minf(left, 1.0 - right))
			samples.append({
				"camera_x": float(cam_x),
				"widest_shift_px": widest,
				"margin_px": margin,
				"edge_headroom_uv": snappedf(minf(left, 1.0 - right), 0.000001),
				"tiers": layout["tiers"],
			})
		per_strength.append({
			"px_per_m": float(strength),
			"material": mat_on.get_class() if mat_on != null else "none",
			"overscan_scale": snappedf(overscan, 0.00001),
			"quad_scale": [snappedf(scale_on.x, 0.0001), snappedf(scale_on.y, 0.0001)],
			"frame_fill_ratio": snappedf(overscan, 0.000001),
			"widest_shift_px_at_wall": snappedf(worst_shift, 0.01),
			"smallest_margin_minus_shift_px": snappedf(widest_margin, 0.01),
			"edge_headroom_uv": snappedf(worst_edge, 0.000001),
			"ground_row_world_y": snappedf(ground_y_on, 0.0001),
			"ground_row_drift_vs_shipped": snappedf(ground_y_on - ground_y_off, 0.000001),
			"samples": samples,
		})
		_check("%.1f px/m: ShaderMaterial bound" % strength,
			mat_on != null and mat_on.get_class() == "ShaderMaterial",
			mat_on.get_class() if mat_on != null else "none")
		var bound_tex = mat_on.get_shader_parameter("plate") if mat_on != null else null
		var bound_shift = mat_on.get_shader_parameter("shift_uv") if mat_on != null else null
		_check("%.1f px/m: uniforms actually carry the plate and the strength" % strength,
			bound_tex is Texture2D and bound_shift != null
			and is_equal_approx(float(bound_shift), float(strength) / float(a3d.call("parallax_layout", 0.0)["art_width_px"])),
			"shift_uv %.6f, plate %s" % [float(bound_shift) if bound_shift != null else -1.0,
				"bound" if bound_tex is Texture2D else "missing"])
		_check("%.1f px/m: overscan covers the widest tier at every camera X" % strength,
			widest_margin > 0.0,
			"smallest margin-shift %.2f px" % widest_margin)
		_check("%.1f px/m: sampled UV stays inside the painting" % strength, worst_edge > 0.0,
			"headroom %.5f uv (%.2f px)" % [worst_edge, worst_edge * float(a3d.call("parallax_layout", 0.0)["art_width_px"])])
		_check("%.1f px/m: plate still fills the frame (no letterbox)" % strength,
			overscan >= 1.0, "fill ratio %.6f" % overscan)
		_check("%.1f px/m: painted ground line pinned" % strength,
			absf(ground_y_on - ground_y_off) < 0.0005,
			"drift %.6f m" % (ground_y_on - ground_y_off))

	# ---- 3. back to shipped, prove the round trip --------------------------
	a3d.call("set_parallax_strength", 0.0)
	await physics_frame
	await physics_frame
	a3d.call("_place_night_painted_plate")
	plate = a3d.get("_night_painted_plate")
	var scale_back: Vector3 = plate.scale
	var mat_back = plate.material_override
	_check("off again: quad scale restored", is_equal_approx(scale_back.y, scale_off.y),
		"%.4f vs %.4f" % [scale_back.y, scale_off.y])
	_check("off again: material restored to StandardMaterial3D",
		mat_back != null and mat_back.get_class() == "StandardMaterial3D",
		mat_back.get_class() if mat_back != null else "none")

	report["prototype"] = per_strength
	report["passed"] = not _failed
	report["failures"] = report["failures"]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://qa/p29-stage"))
	var f := FileAccess.open(JSON_PATH, FileAccess.WRITE)
	if f == null:
		print("FAIL: cannot write %s" % JSON_PATH)
		quit(1)
		return
	f.store_string(JSON.stringify(report, "  "))
	f.close()
	print("\n%d checks, %d failed | %s" % [report["checks"].size(), report["failures"].size(),
		"ALL PARALLAX EDGE CHECKS PASSED" if not _failed else "FAILURES: %s" % str(report["failures"])])
	print("[wrote] %s" % JSON_PATH)
	await QAMatch.close(self, arena)
	quit(1 if _failed else 0)


## Visible frame height, in metres, at the painting's own plane: the plate must always be at least
## this tall or the painting would stop covering the frame (a letterbox at either edge).
func _frame_height(a3d, plane_z: float) -> float:
	var cam: Camera3D = a3d.camera
	var dist: float = float(a3d.call("camera_distance"))
	var depth: float = maxf(dist - plane_z, 0.05)
	return 2.0 * tan(deg_to_rad(cam.fov * 0.5)) * depth

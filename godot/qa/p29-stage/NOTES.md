# PART XXIX A2 — painted-plate parallax prototype (default OFF)

Branch `freebuff/p29-stage`, baseline `6badc1f` (the signed-out-verified `60da951` behaviour).
Owner request: *"Prototype gentle horizontal parallax on the speakers and booth relative to the
shoreline. Use the same chase replay with the debug wall hidden. Show a side-by-side before/after.
Check for exposed edges and keep the HUD fixed."*

This is an experiment behind a URL flag. Nothing here changes the shipped look, and nothing here is
approved art direction.

## Why it is even being asked for

PART XXVIII measured the "everybody looks pinned" complaint: the fighters travel ~520 px in world
space while their screen X moves under 35 px (the `Camera3D` follows the pair), and the painting
never moves at all because `_place_night_painted_plate()` re-seats it on the lens every presented
frame. `artifacts/sound-clash/VISUAL-DIRECTION-2026-11-18.md` line 64 deliberately excluded real
parallax *because the camera was static* — that is no longer true, so the owner asked for a
prototype. Recorded here so nobody reads this as a silent reversal of that decision.

## What it does

The approved plate (`assets/stages/stage_night_wide.png`, 1670×941, **sha256 unchanged:
`36ecb1b45f2bb7927256a49897b0b51f1295b26a29283886abbbaa6ffb60b0e0`**) stays byte-identical. There is
no slice, no repaint, no second texture: the tier rows are the painting's own measured composition
and the shift is a UV offset in one shader.

| tier | painting rows | weight | shift at camera X +4.07 m (2 px/m) |
| --- | --- | --- | --- |
| far — sky, moon, palms, waterline | 0.000 – 0.576 | 0.0 | **0 px** (welded to the frame) |
| mid — sea strip, cabinet bodies, DJ booth | 0.576 – 0.6854 | 0.5 | **4.1 px** |
| near — empty sand foreground | 0.6854 – 1.000 | 1.0 | **8.1 px** |

Rows come from `NIGHT_WIDE_SHORE_ROW` (0.576, the waterline) and `NIGHT_WIDE_GROUND_ROW` (0.6854,
where the cabinets stand); the 0.0022-row feather is about two rows of the painting, wide enough to
hide the step and narrow enough that no object visibly bends across it. The shift follows the
followed camera's world X (`_camera_x`, not the shake/yaw jitter), so a stationary camera gives a
stationary painting.

Deliberately **not** done: no per-object matte (that would mean new/derived art), no vertical
parallax, no camera change, no HUD change (the HUD is a `CanvasLayer`; nothing in it is touched).

## Flag

- no flag — shipped path: strength 0.0, `StandardMaterial3D`, overscan 1.0, nothing resampled.
- `&parallax=1` — prototype at the default **2.0 painted px per metre** of camera travel.
- `&parallax=<px>` — 0.0 … 6.0, clamped.
- `Arena3D.set_parallax_strength(px_per_m)` drives the same thing headlessly.

## Edge safety (the part that could have gone wrong)

Moving a band reveals painting that the frame does not normally show, so the quad is overscanned by
exactly the widest band shift × 1.25 (`PARALLAX_SAFETY`), and the painted ground line is pinned back
to the row the shipped plate puts it on, so the seam under the fighters' feet does not move.

| strength | widest shift at ±4.07 m | overscan | margin per side | margin − shift | UV headroom | frame fill |
| --- | --- | --- | --- | --- | --- | --- |
| 2.0 px/m | 8.14 px | 1.012186 | 10.18 px | **+2.04 px** | 1.91 px | 1.0122 |
| 4.0 px/m | 16.28 px | 1.024371 | 20.35 px | **+4.07 px** | 3.59 px | 1.0244 |
| 6.0 px/m | 24.42 px | 1.036557 | 30.53 px | **+6.11 px** | 5.03 px | 1.0366 |

Ground-row drift with the prototype on: **0.000000 m** at every strength.

**The cost to be explicit about:** the overscan crops the painting slightly — 1.2 % of its width at
the default strength (0.6 % off each side, taken out of sky and sand, never off the ground seam).
That is inside the existing "fitted 1:1 (no crop, no gap)" assertion's 2 % tolerance at 2 px/m, but
**4 and 6 px/m exceed it**, so `live_match_check` still passes only because the prototype is off by
default. If the owner ever wants this on, that assertion and the "no crop" promise need revisiting
together.

## Checks actually run

`godot --headless --path godot --script res://tools/parallax_edges.gd` — **30 checks, 0 failed**
(`parallax_bands.json`):

1. default off — strength 0.0, `StandardMaterial3D`, quad fill ratio exactly 1.000000;
2. the shader source parses and declares all seven uniforms (`plate`, `camera_x`, `shift_uv`,
   `row_horizon`, `row_ground`, `tier_mid`, `feather_rows`);
3. per strength {2, 4, 6} — `ShaderMaterial` bound, uniforms carry the plate and the strength,
   margin covers the widest tier at every camera X in {−4.07, −2, 0, +2, +4.07}, sampled UV stays
   inside the painting, plate still taller than the frame (no letterbox), ground line pinned;
4. off again — quad scale and `StandardMaterial3D` restored.

`godot --headless --path godot --script res://tools/live_match_check.gd` — **933 checks, 0 FAIL**,
unchanged from the baseline, including the 1:1 frame fit, the stood-down 3D set and the round-2
Night coercion.

## Evidence in this folder

| file | what it is |
| --- | --- |
| `parallax_before_after.png` | off vs on at the right wall, same crop, from the real plate |
| `parallax_sweep.gif` | the recorded PART XXVIII chase run's own camera path (X −0.324 → +4.025 m, 389 rows sampled), OFF beside ON |
| `parallax_tiers.png` | the three tiers, their rows and their shift at the wall |
| `parallax_bands.json` | the full check output: tiers, margins, edges, seam, pass/fail |

The still is taken at the wall (camera X +4.07 m, where the shift is widest); the GIF walks the
*recorded* chase camera path, so the painting moves at the speed that run would actually move it,
slow start included. Both are cropped by the prototype's own overscan, off and on alike, so the only
difference between the panels is the parallax.

All three images are **composites of the real artwork, not game frames**: this VM has no 3D renderer
(no Xvfb, no EGL; headless Godot cannot draw pixels), so `tools/parallax_composite.py` applies the
shader's own per-row arithmetic to the plate with Pillow. A fixed centre tick stands in for the pair,
which the shipped camera holds on screen while it pans. No fighters, no HUD, no dolly/FOV.

## Not proven — needs the browser

- **The shader compiling on a GPU.** Headless parses the `.gdshader` and reflects its uniforms, but
  the GL Compatibility compiler never runs here; a real render is the proof.
- **How it reads in motion**: whether 8 px feels like movement or like nothing, whether the sand
  shimmer/alias as it slides under mipmaps and anisotropic filtering at ~1:1, and whether the
  cabinet shear across the 0.576 boundary is visible on the tower edges in a real frame.
- **The real frame scale**: the composite is 1:1 in painting px; on a 1920-wide frame the painting is
  magnified ~1.15×, so the in-game shift is ~15 % larger than the composite's pixels suggest.
- **The HUD** (untouched by construction, but not seen over the moving plate).

## Files changed

- `godot/assets/shaders/night_plate_parallax.gdshader` — new, the whole prototype.
- `godot/scripts/stages/Arena3D.gd` — flag read, shader material, overscan + ground pin, layout probe.
  Shipped path is unchanged: no flag → `StandardMaterial3D`, overscan 1.0.
- `godot/tools/parallax_edges.gd`, `godot/tools/parallax_composite.py` — new, checks and evidence.
- `godot/qa/p29-stage/` — this folder's four evidence files.

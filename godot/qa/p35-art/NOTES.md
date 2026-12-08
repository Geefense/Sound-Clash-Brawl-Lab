# PART XXXV — Worker C: illustration consistency (C, S, BOX)

Branch `freebuff/p35-art`, worktree `wt_p35_art`, based on the deployed baseline **`230e79a`**
(`preview/sprite-test`). Owner report this pass:

> "Pressing C makes him look too big compared with his other illustrations … `crouch_cand=1`
> made his feet look wavy. Keep the original C drawing active."

**Status: nothing was replaced and nothing was retuned.** The shipped match still draws
`07_crouch_full.png` at the same density and the same pivot as `230e79a`; `&crouch_cand=1` is
still the only way to see the tighter candidate and it is still off by default. This pass is
measurement, diagnosis and an art brief — no sprite, no art table, no pivot and no scale in the
shipped path was touched. `git status` on this branch shows changes only under `godot/qa/p35-art/`
and `qa/`.

## 1. Where the numbers come from

| | value | source |
| --- | --- | --- |
| drawing density (every Feedback drawing except the two `DRAWING_FIGURE` packs) | **316.4721 px/m** | `Match2DArt.LOCKED_PX_PER_M` = 488 px / 1.542 m |
| BOX contact frame's own density | **779.51 px/m** | `DRAWING_FIGURE[&"box_active"] = [1202 px, 1.542 m]` |
| camera, Night Stage Wide | fov 30°, height 1.33 m, neutral dolly **6.45 m**, ceiling 9.6 m | `Arena3D.CAMERA_*` |
| screen scale at the neutral dolly, 1280×720 | **208.30 px per world metre** | 720 / (2 · 6.45 · tan 15°); agrees with `Arena3D`'s own "a 1.542 m fighter is drawn at 321 px" (321/1.542 = 208.2) |
| screen scale at the 9.6 m ceiling | **140.0 px/m** | 720 / (2 · 9.6 · tan 15°) — i.e. the design scale `Arena3D.PX_PER_M` |
| alpha threshold | 0.22 (56/255) | the same threshold `Match2DArt`'s `SOLE`/bbox notes use |

Measured with `qa/p35_art_lib.py` + `qa/p35_segment.py` + `qa/p35_report.py`; every number is in
`measure.json`. The runtime half (quad node scale, drawn metres, sole offset) is
`godot/tools/crouch_probe.gd`, run headless on this branch.

The **hat brim** is the audit's rigid landmark: the hat is the only low-saturation material above
the jacket, so its widest contiguous run is measurable without hand-tracing, and it is stable
across a wide threshold band (saturation cap 30…70 changes the width by ≤ 2 px on every drawing
checked). The **shoe** is measured as the widest single-row run of the boot, not its bounding box:
on the idle the mic cable lies on the sand beside the left shoe and merges with it, which inflates
the bbox to 0.354 m for a Wallabee.

## 2. The measurements

Body = the alpha box of the drawing, at the density the match draws it.

| drawing | canvas | body px | body m | hat brim | crown→jacket | jacket (w × h) | boot (widest run) | ankle row | sole row |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| **idle** `idle_01.png` | 1536×1024 | 242×488 | **0.765 × 1.542** | 90 px = **0.284 m** | 89 px = 0.281 m | 168×237 px = 0.531×0.749 m | 86 px = **0.272 m** | 438 | 487 |
| **C** `07_crouch_full.png` | 572×411 | 505×390 | **1.596 × 1.232** | 118 px = **0.373 m** | 99 px = 0.313 m | 334×149 px = 1.055×0.471 m | 117 px = **0.370 m** | 340 | 389 |
| C candidate `07_crouch_tight_v1.png` | 572×411 | 453×390 | 1.431 × 1.232 | 118 px = 0.373 m | 99 px | 334×149 px | 117 px = 0.370 m | 340 | 389 |
| **S** `mic-defence/01_df.png` | 512×512 | 393×478 | **1.242 × 1.510** | 97 px = **0.306 m** | 108 px = 0.341 m | 280×177 px = 0.885×0.559 m | 108 px = **0.341 m** | 428 | 477 |
| **BOX contact** (own density) | 1024×1536 | 762×1204 | **0.978 × 1.545** | 217 px = **0.278 m** | — | — | — | — | 1406 |

The same figures at the live 1280×720 lens (208.30 px/m):

| drawing | on screen | hat brim on screen |
| --- | --- | --- |
| idle | **321 × 159 px** | **59 px** |
| C (shipped) | **257 × 332 px** | **78 px** |
| C at tuner 0.80 | 205 × 266 px | 62 px |
| C at 0.75 | 193 × 249 px | 58 px |
| S | 315 × 259 px | 64 px |
| BOX contact | 322 × 204 px | 58 px |

Runtime confirmation (`crouch_probe.gd`, headless, on this branch):

```
CROUCHSUM IDLE   | idle_01.png       quad=(4.853508, 3.235672) body_m=(0.76468, 1.542) crown=1.539 sole=-0.003
CROUCHSUM CROUCH | 07_crouch_full.png quad=(1.807426, 1.298693) body_m=(1.595717, 1.232336) crown=1.235 sole=0.003
CROUCHLAND locked px/m = 316.4721
```

The quad scale is the texture size in metres (`572 × 0.003160 = 1.807`, `411 × 0.003160 = 1.299`),
i.e. **the same metres-per-pixel the idle is drawn at** (`1536 × 0.003160 = 4.854`).

## 3. Verdict: DRAWING, not scale, not pivot

* **Scale — not the cause.** `metres_per_px()` returns `NATIVE/decoded ÷ px_per_metre`. For the
  idle and for C that is `1 ÷ 316.4721 = 0.003160 m/px` in both cases (`NATIVE` 1536/1536 and
  572/572). The probe's two quad scales reduce to exactly that. C is not being drawn larger than
  the idle *as a whole*: its 390 px body is 1.232 m, i.e. 20 % **shorter** than the idle's 1.542 m,
  which is what a crouch should be.
* **Pivot — not the cause.** Both drawings seat their own alpha-bottom row on Y = 0: the probe
  reports idle sole **−0.003 m** and C sole **+0.003 m**, a 6 mm difference that is the
  `SOLE` fraction's own rounding (899/1024 vs 402/411), not a placement error. The canvas is
  symmetric about the source's centre column, so `offset.x` is untouched.
* **Drawing — the cause.** Inside the same 316.4721 px/m, C's head and its near boot are drawn
  **1.30–1.36× the idle's**:

  | landmark | idle | C | C ÷ idle |
  | --- | --- | --- | --- |
  | hat brim | 0.284 m | 0.373 m | **1.31** |
  | boot, widest run | 0.272 m | 0.370 m | **1.36** |
  | body height | 1.542 m | 1.232 m | 0.80 |

  A bucket hat and a Clarks Wallabee do not change size between poses. The C drawing was authored
  at a larger pixel density than the idle (roughly 1.3×) and is then drawn at the idle's density,
  so its head and feet come out ~30 % too big while its silhouette is only 80 % as tall. That is
  exactly "he looks too big compared with his other illustrations": the eye reads the head and the
  near shoe, not the bounding box.

  The **body width** compounds it: 1.596 m against the idle's 0.765 m — a 2.09× silhouette. Most of
  that is the wide side-lunge pose (rear leg thrown back, front leg braced out, fist extended), and
  the pose is a legitimate part of the drawing. It is *not* the same complaint as the head, but it
  is why C reads as the largest thing on screen at 332 px wide.

  For reference, the neighbouring drawings are consistent with the idle: S's hat is **1.08×** the
  idle's and the BOX contact frame's is **0.98×**. C is the outlier, not the idle.

## 4. Why the feet looked wavy (`&crouch_cand=1`)

The candidate was built by **per-row rigid translation** of the legs: rows ≤ 310 untouched, a
`smoothstep` ramp 310→370, rows ≥ 370 moved as one block, rear leg +58 px and front leg −48 px
(`qa/p34-crouch/NOTES.md` §2). Measured against the shipped drawing row by row:

| | measured |
| --- | --- |
| first row that moves | **314** |
| last row that is not yet at its final dx | **366** |
| rows inside the ramp | **53** |
| front boot's final dx | **−48 px** |
| front boot's dx at its own top row (340) | **−24 px** |
| **lean across the boot's own rows** | **24 px over 28 rows** |
| biggest row-to-row step | **2 px** (at row 331) |
| rows from 367 down | rigid, dx −48 for every row |

Within any single row the boot is rigid — its left and right edges move by the same dx on every
row, and no row gained or lost a run — so nothing is stretched sideways. The distortion is
**vertical**: adjacent rows move by different amounts, so

1. every near-vertical edge in the ramp (the shin outline, the boot's heel and tongue) becomes a
   **1–2 px staircase**, and
2. the boot straddles the ramp, so its top is displaced 24 px less than its sole. The boot is
   **sheared 24 px across its own 50 rows** (~26° from vertical) while its sole stays flat. The
   ankle ends up behind the heel instead of over it.

That is the waviness: a boot that keeps its outline row by row but leans, on top of a 2 px
staircase. `05_candidate_shear.png` shows the two drawings aligned on the sole and the dx curve
against the flat line a rigid move would have produced. **Any future redraw must not use this
technique** — no per-row translation, no pixel stretching, no shin warping.

Note that the candidate's *head* was never touched (rows 0…310 are byte-identical), so it does
**not** address the owner's "too big" complaint at all: it only narrows the stance from 1.596 m to
1.431 m and leaves the oversized hat and boot exactly as they were.

## 5. The correction: 0.75 (documented, not applied)

Two independent rigid landmarks agree on one factor:

| landmark | idle | C | factor |
| --- | --- | --- | --- |
| hat brim | 0.284 m | 0.373 m | **0.763** |
| boot (widest run) | 0.272 m | 0.370 m | **0.735** |
| mean | | | **0.749** |

At **0.75** the C drawing reproduces the idle's own head and shoe, and reads as a crouch rather
than as a giant:

| at 0.75 | value |
| --- | --- |
| crown height | **0.924 m** (60 % of the 1.542 m standing figure — a deep fighting crouch) |
| body width | **1.197 m** (was 1.596 m) |
| hat brim | **0.280 m** (idle 0.284 m) |
| boot | **0.277 m** (idle 0.272 m) |
| on screen at 1280×720 / 6.45 m | **193 × 249 px**, hat 58 px (idle 59 px) |

**This is not applied.** The owner asked for the original C to stay active, and a scale is not a
redraw: shrinking the drawing also shrinks the wide lunge, which may not be what the owner wants
once the head is right. It is recorded here as the number a redraw should hit and as something to
look at before commissioning one.

How to see it today, without any code change: the PART XXI tuner already scales a drawing about
its own sole and pivot, per slot, from the URL.

```
?fighter=2d&shot=night_painted&stage=wide&qa_tune=1&tune=C:0.80
```

The tuner's panel range is 0.80–1.20 (`MatchTuneTuner.MIN_SCALE`/`MAX_SCALE`, an owner-approved
window), so **0.80 is as far as it goes by hand** — 0.75 would need the clamp widened, which is an
owner decision and was not made here. At 0.80 the hat is 62 screen px against the idle's 59, i.e.
already within 5 %. `07_correction.png` shows the idle, C at 1.00, 0.80 and 0.75 side by side at
the live 208.30 px/m.

## 6. Art brief — a tighter crouch

Give this to whoever redraws C. It is a **drawing** brief; the engine already draws every pose at
the right density and seats it on the right sole.

**Framing and delivery**

* Same 3/4 front view as the idle and `01_df.png`, same camera height and yaw. Do not change the
  camera to make the pose read.
* Deliver on the pack's own convention: the drawing's alpha-cropped canvas, symmetric about the
  source centre column, with the sole row declared. At **316.4721 px/m**, a 1.542 m standing figure
  is 488 px — use that ruler on the new drawing before exporting.
* Full resolution, no downscale before export (the match imports uncapped for C).

**Proportions to hit (measured on the approved idle)**

| landmark | target | tolerance |
| --- | --- | --- |
| hat brim width | **0.284 m = 90 px** | ±5 % |
| boot length, side-on | **0.272 m = 86 px** | ±8 % |
| head height (crown → jacket top) | 0.281 m = 89 px | ±8 % |
| crown height above the sole | **0.98–1.06 m** | — |
| whole-body width | **≤ 1.15 m** | the current 1.596 m is the "too big" read |
| sole row | flat, parallel to the ground, one continuous contact line | — |
| pivot column | the canvas centre column, as today | — |

**Feet and ankles (the part that went wrong last time)**

* Draw both Wallabees at the idle's size and in the idle's construction: moccasin apron seam, toe
  shape, lacing, crepe sole. They are the signature; they are not to be re-designed here.
* The ankle must sit **over the heel third of the sole**, with the shin entering the boot
  vertically. No lean of the boot upper relative to its sole.
* The sole must be a **single flat line** on the sand. No rocker, no toe-off, no rolled edge.
* Both feet visible and separated enough to read which is front; the rear foot may be foreshortened
  by the pose but must keep its own length along its own axis.

**Body**

* Compact crouch: knees bent, hips low, weight over the back foot, chest still facing the opponent.
  The stance comes in from 1.596 m to ≤ 1.15 m.
* Torso, jacket, sleeve stripes, dreadlocks, hat and face stay the idle's proportions.
* Mic in the **right** hand, cable entering the jacket, one continuous cable, no ground loop
  crossing the sole, no second mic, no hand switch. (The shipped C already has one mic in the right
  hand and a ground loop; keep the hand, and keep the loop clear of the feet.)

**Forbidden**

* No per-row translation, no pixel stretching, no shearing, no shin warping, no uniform resize of
  the existing drawing to fake a tighter stance.
* No mirroring. No change to the camera, the density, the pivot column or the sole row.

`08_annotated_crouch.png` marks the three things to change on the frame that ships today: the
stance bracket, the hat brim, and the front ankle.

## 7. Guard entry and BOX

**S — `mic-defence/01_df.png` (guard entry, also the held block).** Consistent with the idle on the
head: hat brim **0.306 m = 1.08×** the idle's, and at 208.30 px/m the figure is 315 × 259 px with a
64 px hat. Its near Wallabee measures **0.341 m = 1.26×** the idle's, which is the one thing to
watch: the guard stance spreads the legs and turns the near foot more side-on, so some of that is
perspective, but 26 % is more than the pose explains. If the owner sees the same "big shoe" in S as
in C, the same boot instruction applies — otherwise S needs nothing.

The jacket's width at the guard's shoulder row is 0.705 m, but that row crosses the raised guard
hand, so it is not a shoulder measurement and is not used as one.

**BOX.** The contact frame is the one drawing in the set with its own declared figure
(`DRAWING_FIGURE [1202 px, 1.542 m]`), so it is drawn at 779.51 px/m — **0.406×** its own pixels —
and it lands on the idle: hat brim **0.278 m = 0.98×** the idle's, body 0.978 × 1.545 m, 322 × 204 px
on screen with a 58 px hat. **No scale or pivot correction is needed for BOX**, and the 9/4/18 BOX
timing, plant, palm and follow-through are untouched by this pass.

## 8. Checks actually run (headless, this branch)

| check | result |
| --- | --- |
| `tools/crouch_probe.gd` (all four cases) | **0 failed** — unarmed table IS the shipped table; armed swaps only `crouch`; `&crouch_cand=1` is the only arming value; same canvas, same quad scale, same px/m, same sole, same drawn height, narrower body, still `State.CROUCH` |
| `tools/native_size_audit.gd` | **54 animations / 87 drawings checked, every one has its authored size** — OK |
| `tools/qa_anim_hold_check.gd` | **15 checks, 0 FAIL** |
| `tools/billboard_quad_check.gd` | **22 checks, 0 failed** — BILLBOARD_QUAD_CHECK PASS |
| `tools/load_clock_check.gd` | **17 checks, 0 failed** — round length still 60.0 s |

The shipped default is unchanged by construction: this branch changes no file under
`godot/scripts/` or `godot/assets/`, so `230e79a`'s C is what the match draws.

Not verified here: an in-browser capture. This pass has no browser; the lead takes the deployed
captures. Every on-screen number above is the camera arithmetic checked against `Arena3D`'s own
published 321 px figure, not a screenshot measurement.

## 9. Files

* `godot/qa/p35-art/measure.json` — every number, machine-readable.
* `godot/qa/p35-art/01_same_density.png` — idle / C / S at one 316.4721 px/m, soles on one line,
  0.25 m grid, hat-brim lines marked.
* `godot/qa/p35-art/02_match_720p.png` — the same at the live 1280×720 lens, including C at the
  tuner's 0.80, with the HUD/LED band marked.
* `godot/qa/p35-art/03_head_zoom.png`, `04_feet_zoom.png` — 3× gridded head and feet.
* `godot/qa/p35-art/05_candidate_shear.png` — the waviness proof: source, candidate aligned on the
  sole, and the per-row dx curve against the flat line a rigid move would have.
* `godot/qa/p35-art/06_guard_box_head_zoom.png` — S, K 12, K 14 and the BOX contact head, gridded.
* `godot/qa/p35-art/07_correction.png` — idle vs C at 1.00 / 0.80 / 0.75 at the live lens.
* `godot/qa/p35-art/08_annotated_crouch.png` — the shipping C frame with the proposed changes
  annotated.
* `qa/p35_art_lib.py`, `qa/p35_segment.py`, `qa/p35_report.py` — the measurement, reproducible:
  `/workspace/chats/<chat>/.venv/bin/python qa/p35_report.py` from the worktree root.

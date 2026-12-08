# PART XXXIV — Feedback's C: one tighter crouch candidate (Agent 3)

Branch `freebuff/p34-crouch`, based on **`062d3d0`** (`preview/sprite-test`, deployed).
**The candidate is NOT in the match.** It is a drawing plus one opt-in preview flag; with the flag
off the build is `062d3d0` exactly. It awaits the owner's review before anything adopts it.

## 1. What is actually wrong with C

Measured last pass at the match's own locked density (`Match2DArt.LOCKED_PX_PER_M` = 316.4721 px/m),
and re-measured here:

| | drawing | canvas | body px | body m | stance at the sole row | widest leg row |
| --- | --- | --- | --- | --- | --- | --- |
| idle (reference) | `idle_01.png` | 1536x1024 | 242 x 488 | 0.765 x **1.542** | — | — |
| current C | `07_crouch_full.png` | 572x411 | 505 x 390 | **1.596** x 1.232 | 320 px = **1.011 m** | 397 px = 1.254 m |
| candidate C | `07_crouch_tight_v1.png` | 572x411 | **453** x 390 | **1.431** x 1.232 | 214 px = **0.676 m** | 291 px = 0.920 m |

The drawing is a wide side-lunge — the rear leg is thrown back, the front leg braced out, and the
forward fist held out — not a compact crouch. px/m, the sole row and the pivot were already right
(identical 316.4721 px/m, sole within 3 mm, symmetric crop), so the fix is in the drawing, not in
the scale or the seat.

## 2. The candidate: exactly what was done

`qa/p34-crouch/make_candidate.py` rewrites `07_crouch_full.png` into
`assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png`. The transform is a
**per-row rigid translation of each leg silhouette**, ramped in y, plus the mic cable's ground loop
travelling with the rear foot:

```
y <= 310            shift 0                          torso, head, hat, arm, mic, upper cable:
                                                      byte-identical pixels
310 < y < 370       t = smoothstep((y - 310) / 60)    the shin absorbs the shear
y >= 370            t = 1                            foot + sole move as one rigid block
rear  side (runs at or left of the rear leg, cable included):  dx = +58 * t px
front side (the front leg run):                                dx = -48 * t px
```

Whole-pixel shifts of the drawing's own pixels: **no resampling, no rotation, no mirroring, no
repaint**. Runs thinner than 20 px that sit left of the rear leg are the cable, and they travel with
the rear foot so the cord stays beside the shoe; the displacement is continuous in y, so the cable
is still one continuous stroke.

Verified mechanically (the generator prints all of this):

* rows 0..310 **byte-identical** to the source (`numpy.array_equal` on RGBA);
* **opaque pixel count identical** (76,750 > 0 alpha; 72,344 at the 0.22 scissor) and the alpha
  sum identical — 14,661 pixels moved, none created or lost;
* **sole row delta 0 px** (alpha bottom row 400 in both, the crop's `SOLE` 402/411 still correct);
* canvas 572x411 in both, so `NATIVE` 572, the px/m, `offset.x` 0 and the pivot column are unchanged;
* **no row gained a gap** (no tear in the body).

## 3. What is preserved, and what is knowingly compromised

Preserved: head, hat, face, dreadlocks, jacket, sleeve stripes, both hands, the mic in its declared
(right) hand, the cable from the mic down to the row-310 line, the Clarks Wallabees' own shape
(they are translated, never squeezed), the sole contact row, the drawing's proportions and the
locked density. No mirroring (`flip_h`/UV flip untouched) and no redraw.

Compromised, deliberately and visible:

* **The shin absorbs the shear.** Between the hip line and the ankle the rear and front legs are
  translated progressively, so each shin is steeper than the drawn one. That is the whole point of
  bringing the feet in; the knee silhouette stays where it was drawn.
* **The cord's ground loop tucks in with the rear shoe** (up to 58 px), so the loop is nearer the
  body than the approved drawing had it. Its continuity and thickness are unchanged.
* **The forward fist is untouched.** Its reach is part of the attack read, so the *bounding box*
  only comes in from 1.596 m to 1.431 m; the visible change is in the legs (stance 1.011 → 0.676 m
  at the sole row), which is what "bring the stance inward" asked for.

Alternatives rejected: a uniform resize (shrinks the whole fighter and breaks his 1.542 m standing
proportion), compressing the whole lower half linearly about the pelvis (thins both Wallabees ~27 %,
and the milk-carton shoes are the approved signature), and redrawing the legs (changes approved art
rather than re-staging it).

## 4. The flag

`&crouch_cand=1` — exactly `1`, and only that value (`crouch_cand=0`, `true`, `yes` are inert).

* `godot/scripts/fighters/Match2DArt.gd`: new `FEEDBACK_CROUCH_CANDIDATE` preload and a
  `static var crouch_candidate := false`; `art_table(&"feedback")` returns `FEEDBACK_ART` unchanged
  when it is false and a copy that replaces **only** the `crouch` entry when it is true.
* `godot/scripts/TestArena.gd`: `should_use_crouch_candidate(query)` plus one assignment in
  `_ready()` **before** the 3D layer binds (where `apply_match_2d_art()` builds the table), and a
  `[crouch]` print when armed.
* No state, FSM, hurtbox, timing, damage, camera, BOX, hitstop or round-clock code touched. The
  export preset's `exclude_filter` does not name the new folder, so the art ships (`export_filter`
  is `all_resources` with an explicit exclude list).

Preview URL for the review capture:

```
https://geefense.github.io/Sound-Clash-Brawl-Preview/?fighter=2d&shot=night_painted&stage=wide&crouch_cand=1
```

Drop `&crouch_cand=1` for the baseline capture — that is the shipped `07_crouch_full.png`.

## 5. Checks actually run (from `wt_p34_crouch/godot`, headless)

| check | result |
| --- | --- |
| `tools/crouch_probe.gd -- --case=candidate` (new) | **14 checks, 0 failed** |
| `tools/billboard_quad_check.gd` | 22 checks, 0 failed (same as `062d3d0`) |
| `tools/load_clock_check.gd` | 17 checks, 0 failed |
| `tools/qa_anim_hold_check.gd` | 15 checks, 0 failed |
| `tools/pack_smoke.gd` | **not run** — it needs an exported `index.pck`; the lead's integration build runs it |

The new case proves, on the real Night match with `fighter_2d` on and the quad's own material
sampled: the unarmed table *is* `FEEDBACK_ART` and the quad draws `07_crouch_full.png`;
the armed table changes only `crouch`; the quad then draws `07_crouch_tight_v1.png`; canvas
572x411, node scale `(1.807426, 1.298693)`, px/m and the sole (**+0.0032 m**, i.e. the same 3 mm the
shipped drawing sits at) are all **identical**; drawn height 1.232 m unchanged; body width
1.596 → 1.431 m; state still `CROUCH`.

Not verified here: the in-browser render. This pass has no browser; the lead takes the baseline and
candidate captures on the deployed preview.

## 6. Files

* `godot/assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png` (+ `.import`)
  — the candidate. Nothing else in `aligned/`, `aligned-crisp/`, `legacy_feedback/` was touched.
* `qa/p34-crouch/make_candidate.py` — the transform and its measurements (reproducible).
* `qa/p34-crouch/make_strip.py` — the strip below.
* `qa/p34-crouch/strip.png` — **IDLE / CURRENT C / CANDIDATE C / OVERLAY** side by side over the
  Night Stage Wide painting, every figure at the same 200 strip px/m (= the 316.4721 px/m drawing
  density x 0.632), soles on one ground line, with the metres measured on the strip. It is a
  composite at one px/m, **not** a camera render.
* `godot/tools/crouch_probe.gd` — `--case=candidate` added; exit status now 1 if a candidate
  assertion fails.

Re-run:

```bash
python3 qa/p34-crouch/make_candidate.py     # needs PIL; use <workspace>/.venv/bin/python
python3 qa/p34-crouch/make_strip.py
godot --headless --path godot --script res://tools/crouch_probe.gd -- --case=candidate
```

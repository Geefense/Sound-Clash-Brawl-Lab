# PART XXXVII — Agent 3: Feedback jacket colour consistency

Branch `freebuff/p37-jacket`, based on `66f2d0f` (the deployed tip of `preview/sprite-test`).
Nothing here is adopted: the candidate is behind `&jacket_cand=1` and the default match is
byte-for-byte what it was at `66f2d0f`.

## The problem, measured

The same jacket is drawn at a different hue in every pose. The approved standing idle's fabric
sits at Lab h 9.9°; the walk keys at h 24-25°; the jump at h 31°; the guard set at h 23.7°. The
tone drifts too: the crouch, launch, tumble and knockdown jackets are painted at L* 12-16 while
the rest of those drawings (skin, shoes, trousers) is at the same L* 25-30 as the idle — so it is
the jacket that is under-lit, not the pose.

| pose | jacket L\*/C\*/h° before | ΔE00 vs idle (median Lab) |
| --- | --- | --- |
| Idle (reference) | 28.2 / 36.8 / 9.9 | 0.0 |
| Walk contact A | 25.7 / 28.9 / 24.6 | 6.78 |
| Walk pass A | 25.4 / 28.7 / 24.1 | 6.74 |
| Walk contact B | 25.3 / 28.8 / 24.8 | 7.04 |
| Walk pass B | 25.5 / 28.9 / 24.2 | 6.62 |
| J slap | 30.8 / 43.2 / 23.9 | 6.66 |
| Jump (W) | 15.2 / 35.4 / 30.9 | 12.69 |
| C crouch | 12.7 / 32.4 / 25.1 | 12.51 |
| Guard entry 1 / 2 | 31.0 / 33.6 / 23.8 · 28.1 / 31.4 / 23.6 | 6.07 · 5.84 |
| Guard held 1 / 2 | 24.1 / 29.6 / 23.7 · 28.6 / 32.4 / 23.7 | 6.87 · 5.72 |
| Guard recovery 1 / 2 | 30.7 / 33.4 / 23.8 · 30.8 / 33.7 / 23.7 | 6.05 · 6.01 |
| Launch (C-recoil) | 13.8 / 30.3 / 28.3 | 12.66 |
| Tumble (inverted C) | 15.7 / 35.9 / 28.2 | 11.79 |
| Knockdown | 11.9 / 33.7 / 27.8 | 13.44 |
| KO (already graded) | 21.5 / 33.7 / 13.0 | 5.29 |
| K chain plant / palm (already graded) | 30.8 / 31.9 / 13.3 · 25.3 / 39.8 / 18.4 | 2.98 · 4.22 |

## The reference and its anchors

`assets/sprites/legacy_feedback/night_grade/idle_01.png`, 1536×1024, SHA-256
`278f1aa19e1eb88898eaff68cfd1b44905efde440ad4b75ac7a69b955ba4a0b3` — the drawing
`Match2DArt.FEEDBACK_ART[&"idle"]` binds, verified in the file and re-checked by
`tools/p37_jacket_check.gd`. Sampled from its own jacket pixels (6,683 px):

| anchor | Lab | hex |
| --- | --- | --- |
| primary fabric (median) | 28.2, 36.2, 6.3 | `#75273a` |
| fold shadow (L p15) | 17.4, 26.6, 2.6 | `#4d1827` |
| highlight (L p90) | 32.6, 39.4, 7.9 | `#852d41` |
| piping / trim (cream, L* ≥ 68) | 68.9, 0.9, 10.8 | `#b2a795` |

The three fabric bands the grade targets (terciles of the reference's own L): shadow
L 16.7 / C 25.2 / h 7.1, mid L 28.4 / C 37.0 / h 10.2, highlight L 32.7 / C 39.4 / h 11.9.

## What was graded, and how

Sixteen drawings, one candidate each, written to
`assets/sprites/feedback/jacket-candidate-2026-12-09/` at the SOURCE canvas size (no resize, no
crop, no shift — the match derives px/m, the sole row and the pivot from those numbers).

The mask is a connected-region mask, not a rectangle: the jacket box, the fabric colour family,
then only the regions whose own median chroma is fabric (C* ≥ 22), grown back 5 px through the
family to recover that drawing's shadowed folds. That is what stops the dark-slate trousers
(L* 28, C* 13-17) being repainted — on the jump drawing the trousers are the largest region in
the box, and PART XXXVI's box+colour mask graded them.

The grade pulls each masked pixel toward the reference's band target in L, C and h (85 % of the
way, hue capped at ±15°, chroma step capped at ±10) instead of offsetting it by a constant. A
constant offset overshot on pixels far from the band median and left magenta patches; a pull
cannot pass the target, so the fabric converges and the crease structure survives.

| pose | after L\*/C\*/h° | ΔE00 median Lab | per-pixel ΔE00 p50 | pixels moved outside mask |
| --- | --- | --- | --- | --- |
| Walk contact A | 28.2 / 35.1 / 12.4 | 6.78 → **1.25** | 7.39 → 2.68 | 0 |
| Walk pass A | 27.9 / 34.8 / 12.3 | 6.74 → **1.31** | 7.30 → 2.78 | 0 |
| Walk contact B | 28.1 / 35.0 / 12.4 | 7.04 → **1.35** | 7.84 → 2.81 | 0 |
| Walk pass B | 28.0 / 34.9 / 12.3 | 6.62 → **1.25** | 7.28 → 2.79 | 0 |
| J slap | 28.1 / 37.7 / 12.1 | 6.66 → **0.99** | 8.87 → 3.35 | 0 |
| Jump (W) | 27.4 / 36.0 / 15.9 | 12.69 → **2.55** | 12.78 → 4.29 | 0 |
| C crouch | 26.1 / 34.5 / 11.8 | 12.51 → **1.99** | 12.67 → 3.96 | 0 |
| Guard entry 1 | 27.7 / 35.5 / 12.2 | 6.07 → **1.16** | 8.73 → 3.34 | 0 |
| Guard entry 2 | 27.1 / 34.9 / 12.1 | 5.84 → **1.44** | 8.54 → 3.51 | 0 |
| Guard held 1 | 26.9 / 34.1 / 12.2 | 6.87 → **1.79** | 9.00 → 3.58 | 0 |
| Guard held 2 | 27.3 / 35.2 / 12.1 | 5.72 → **1.32** | 8.80 → 3.44 | 0 |
| Guard recovery 1 | 27.6 / 35.4 / 12.2 | 6.05 → **1.22** | 8.65 → 3.35 | 0 |
| Guard recovery 2 | 27.6 / 35.6 / 12.1 | 6.01 → **1.13** | 8.72 → 3.34 | 0 |
| Launch (C-recoil) | 25.2 / 34.2 / 13.9 | 12.66 → **3.09** | 12.84 → 3.99 | 0 |
| Tumble (inverted C) | 26.7 / 35.3 / 13.6 | 11.79 → **2.13** | 12.13 → 3.76 | 0 |
| Knockdown | 26.5 / 35.1 / 12.8 | 13.44 → **1.81** | 13.43 → 4.16 | 0 |

Mask proof: **0** changed pixels outside the mask and **0** ink pixels moved, on all sixteen
(`measure.json` → `totals`). `03_mask_proof.png` tints every moved pixel magenta over a grey copy
of its source; `00_mask_check.png` shows source | mask | candidate per drawing.

### Already-graded drawings — measured, not touched

Idle, KO and the K chain are bound from `night_grade/` and are the reference family. They are
measured and skipped: re-grading them would double-apply the grade. The K chain's own numbers
(ΔE00 2.98 plant, 4.22 palm) are inside the reference family already.

The `night_grade/` walk copies (`walk_01_contact_a.png` … `walk_04_pass_b.png`) were checked as a
possible reuse and **rejected**: they are the same canvas as the bound `_df` keys but darker
(L* 23.5-24.2 against the bound drawings' 25.8-26.5) and further from the idle (ΔE00 8.99-10.79
against 8.12-10.22). Reusing them would have made the walk worse.

## Runtime candidate

`&jacket_cand=1` (read once through `QaFlags`, so this file, the idle-groove candidate and the
mipmap candidate can each be switched on their own). When on, `Match2DArt.art_table()` returns
the shipped table plus these entries; when off it returns `FEEDBACK_ART` unchanged.

- `walk` (4), `open_slap`, `jump`, `crouch`, `guard_entry` (2), `block` (2), `guard_recovery` (2),
  `launched`, `tumble`, `knockdown`.
- Loaded lazily on first use, so a normal boot decodes none of them: **20.5 MB** of decoded RGBA
  is paid only by the opt-in build (printed by the check).
- `launch__` and `knockdown__` import at `size_limit=512`, the same cap as their sources, so the
  candidate is not sharper than the drawing it replaces.

Links (deployed site, after the lead's push):
- baseline: `?fighter=2d&shot=night_painted&stage=wide`
- candidate: `?fighter=2d&shot=night_painted&stage=wide&jacket_cand=1`

## Sheets

- `01a_lineup_movement.png` — idle, walk ×4, J slap, jump, C, K plant, K palm: current | candidate
  on Night Stage Wide at the real match projection (1.542 m = 321 px, soles on row 637 of
  1280×720, 208.3 px/m), with the ground line drawn.
- `01b_lineup_defence.png` — guard entry/held/recovery ×2, launch, tumble, knockdown, KO.
- `02_jacket_native_crops.png` — the jacket at 1:1, same crop box on both sides.
- `03_mask_proof.png`, `00_mask_check.png` — the mask, proven.
- `measure.json` — every number above, per drawing, with band values before and after.

## Checks run

| check | result |
| --- | --- |
| `tools/p37_jacket_check.gd` | **PASS, 0 failures** — reference SHA, 16 same-size canvases, flag off = shipped table, flag on = all ten animations, `QaFlags` off headless |
| `tools/live_match_check.gd` | **935 checks, 0 FAIL** (flag off) |
| `tools/p37_jacket_grade.py grade` | 16 graded, 4 skipped, outside-mask max 0, ink moved max 0 |

## Limitations

- **Not seen in a browser.** The candidate has not been rendered by the deployed build; the
  lineup is an offline composite at the match's own projection, not a screenshot. The lead must
  open `&jacket_cand=1` signed out before this is called live.
- **Owner approval is required.** Nothing is adopted; the default match is unchanged.
- The guard boxes are new this pass and were checked on the mask sheet, not by the owner.
- The grade is a colour pass only: it cannot fix a drawing whose jacket is *shaped* differently,
  and it deliberately keeps each pose's own light (L is pulled 85 % toward the reference band,
  not forced), so a very dark pose stays a little darker than the idle.
- Per-pixel ΔE00 p50 after the grade is 2.7-4.3, not 0: the creases and the ink wash inside the
  jacket are preserved, so individual pixels still differ from the idle's own pixels.

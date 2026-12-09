# PART XXXVI Worker C — C, knockdown and jacket, offline only

Baseline: `067ecca` (the deployed `preview/sprite-test` tip). Branch `freebuff/p36-art`.
Every number below is an **offline measurement of the PNGs the build binds**. Nothing was
run in the browser or in Godot by this worker, and no file under `godot/assets/` was changed.

Tool: `godot/tools/p36_art_compare.py` (`measure`, `inspect`, `jacket`, `sheets`).
Data: `measure.json`, `jacket_candidates.json`. Sheets: `00`–`04` in this folder.

## 1. The textures the match actually binds (verified against the code)

2D branch: `TestArena` calls `BaseFighter.apply_match_2d_art()`, whose table is
`Match2DArt.FEEDBACK_ART`. Animations that table does not list keep the scene sheet in
`scenes/BaseFighter.tscn`. Sizes come from `Match2DArt.NATIVE`, seating from `Match2DArt.SOLE`,
drawing scale from `Match2DArt.metres_per_px()` — not from `texture.get_size()`.

| state | bound texture | file px | import | NATIVE | SOLE | scale / offset | graded |
| --- | --- | --- | --- | --- | --- | --- | --- |
| idle | `legacy_feedback/night_grade/idle_01.png` | 1536×1024 | full | 1536 | 899/1024 | 0.25 / (0,−388) | **yes** |
| walk 1 | `legacy_feedback/walk_01_contact_a_df.png` | 460×620 | full | 620 | 573/620 | — | no |
| walk 2 | `legacy_feedback/walk_02_pass_a_df.png` | 460×620 | full | 620 | 573/620 | — | no |
| walk 3 | `legacy_feedback/walk_03_contact_b_df.png` | 460×620 | full | 620 | 573/620 | — | no |
| walk 4 | `legacy_feedback/walk_04_pass_b_df.png` | 460×620 | full | 620 | 573/620 | — | no |
| J slap | `feedback/selected-frames-2026-11-18/03_open-palm-slap_df.png` | 491×512 | 512 | 512 | 512/512 | — | no |
| jump (W) | `feedback/aligned-crisp/10_fire_airborne_full.png` | 502×496 | full | 502 | 487/496 | — | no |
| crouch (C) | `feedback/aligned-crisp/07_crouch_full.png` | 572×411 | full | 572 | 402/411 | — | no |
| launched | `feedback/aligned/03_c_recoil.png` | 1536×1024 | 512 | 1536 | 741/1024 | — | no |
| tumble | `feedback/aligned/04_inverted_c_df.png` | 1536×1024 | 512 | 1536 | 913/1024 | — | no |
| knockdown | `feedback/aligned/17_seated_landing.png` | 1536×1024 | 512 | 1536 | 900/1024 | — | no |
| K.O. | `legacy_feedback/night_grade/move_hit_knockout.png` | 1536×1024 | full | 1536 | 922/1024 | 0.25 / (0,−437) | **yes** |

* The idle reference the owner approved is still the drawing the match draws:
  `assets/sprites/legacy_feedback/night_grade/idle_01.png` (unchanged from the last pack).
* **Documentation drift found:** the bound idle's SHA-256 is
  `278f1aa19e1eb888…`, but `night_grade/grade.json` records `93095767caea288f…` for
  `idle_01.png`. 20 of the 21 other frames in that folder still match their recorded hash, so
  the idle was re-baked after `grade.json` was written. The record, not the drawing, is stale.
* On-screen size on the 1280×720 canvas is `0.25 × authored px` (79.1 px per metre):
  idle 122.0 px = 1.542 m; C 97.5 px = 1.232 m; J slap 128.0 px; jump 118.8 px;
  knockdown 97.5 px tall, 171 px long; K.O. 71.5 px tall, 156 px long.

## 2. Size and placement — C, knockdown, K.O.

`01_lineup_match_scale.png` is the lineup at normal game size, soles on one ground line:
idle → C → idle, then the whole fall family (launch, tumble, knockdown, K.O.).
`04_c_landmarks.png` is idle / C / idle at 2× with the same marks on each. Marks are measured,
not guessed: hat-brim width (widest silhouette row in the top 12 %), the biggest tan Wallabee
component (bbox), stance width at the widest silhouette row.

`07_crouch_full.png` is an **exact crop at (482, 499)** of `feedback/aligned/07_crouch.png`
(byte-identical pixels, verified by exhaustive match), so C and the idle are drawn at the same
0.003160 m/px density and their pixel sizes are directly comparable.

| measure (authored px) | C | idle | ratio |
| --- | --- | --- | --- |
| drawn body height | 390 | 488 | 0.80 |
| hat-brim width | 92 | 105 | **0.88** |
| Wallabee long side | 122 | 87 | **1.40** |
| stance width at ground | 421 | 236 | **1.78** |

**Verdict: the C is not a scale problem, and a uniform rescale is not supported.**
The landmarks disagree: the head is *smaller* than the idle's while the boot and the stance are
much larger. C is a broader, more front-on crouch drawn with a big Clarks and a wide base; the
match already draws it at the idle's locked pixel scale (the billboard never re-fits a pose to a
target height since PART XVII P2). The earlier note that offered a uniform ×0.75 C correction is
**not supported by these landmarks** — a 0.75 uniform shrink would take the already-smaller head
to 0.66× the idle's and make the character read as a child in a crouch. What needs work is the
drawing: bring the hat/head up towards the idle's head unit and shorten the near Wallabee, or
redraw the stance narrower. That is a redraw decision for the owner, not a scale number.

Knockdown/K.O. sit correctly: both are seated/lying drawings about 0.8 m tall (97.5 px) and
1.4–1.6 m long, seated on their own alpha-bottom row, 1.6–2.1× the idle's length — the right
order for a body on the sand, not a stretched standing man. K.O. is the graded copy, knockdown
is not.

## 3. Jacket colour

Method: the jacket area is hand-marked per pose (fractions of the alpha box, see `JACKET_BOX` in
the tool) and the barn-red family inside it is measured in CIE Lab; ink (`L* < 6`), cream piping
(`L* > 68`), orange skin/tan shoes (`b* > 24`) and indigo trousers (`a* < 8`) are excluded.
Midtones, fold shadows and highlights are split by the L\* terciles of the masked fabric and
reported separately (`measure.json`, `03_jacket_native_current_vs_proposed.png`).

Reference = the approved idle's jacket: **L\* 27.5, C\* 35.3, h 10°** (median of 6 683 masked px).

| frame | masked px | L\* | C\* | h° | ΔE00 vs idle |
| --- | --- | --- | --- | --- | --- |
| walk contact A | 18 148 | 26.4 | 22.1 | 24.7 | 8.1 |
| walk pass A | 16 371 | 26.4 | 20.7 | 24.5 | 8.6 |
| walk contact B | 17 971 | 25.8 | 20.3 | 24.6 | 9.0 |
| walk pass B | 17 459 | 26.5 | 17.5 | 24.6 | 10.2 |
| J slap | 18 726 | 30.7 | 28.2 | 24.2 | 5.9 |
| jump (W) | 14 281 | 22.1 | 17.8 | 35.4 | 12.6 |
| C crouch | 4 266 | 12.8 | 31.0 | 25.5 | 12.0 |
| launch | 5 272 | 14.7 | 30.0 | 28.9 | 12.0 |
| tumble | 5 432 | 15.9 | 34.1 | 28.6 | 11.4 |
| knockdown | 7 323 | 14.6 | 30.5 | 30.7 | 11.4 |
| K.O. | 9 282 | 21.5 | 32.1 | 13.6 | 4.9 |

The fall family and the C have the fewest masked pixels (4.3k–7.3k) because their fabric is
drawn darker, so their ΔE00 is the least certain of the set. The walk keys are the most solid
(16k–18k px each).

**Cause, and it is structural:** the match binds the *night-graded* drawings for the idle and the
K.O., and the *ungraded* originals for the walk, J slap, jump, C and the whole fall family. The
graded and ungraded copies of the same walk key have different bytes. The drift is therefore a
grade split, not six different paints: the graded idle is cooler and more plum (h 10°), the
ungraded frames are warmer and redder (h 24–35°).

Candidate: `02_jacket_current_vs_proposed_match.png` (normal game size) and
`03_jacket_native_current_vs_proposed.png` (1:1 native crops), plus the full-size candidate
PNGs in `candidates/`. It is **jacket-only**: L\* is shifted, chroma scaled and hue rotated at
most 15° per pixel, per band, at **half strength**, and only inside the mask. It is a direction
test, not final art: at half strength ΔE00 falls to 3.1–7.4 on nine of eleven frames (the J slap
rises 5.9 → 6.2, i.e. that frame was already close). Full strength produced a visible violet
cast and magenta speckle, so it is not recommended.

Proof that only the jacket moved, per frame (`jacket_candidates.json`): pixels changed outside
the mask **0**, ink pixels changed **0**, and the alpha channel is byte-identical. Cream sleeve
piping, fold lines and outlines are outside the mask and are unchanged.

**Recommendation for the owner:** the cheaper, cleaner fix is to run the same night grade over
the ungraded drawings (or bind the graded copies that already exist in
`legacy_feedback/night_grade/`) and then re-measure. That fixes the jacket *and* the rest of the
sprite together and needs no mask. A jacket-only repaint is a fallback only if the owner wants
the rest of those drawings untouched.

## 4. What still needs the owner's eye

* Whether C should be redrawn (head up / boot shorter / stance narrower) — the numbers say
  redraw, not rescale.
* Whether the fix is "grade the ungraded frames" (recommended) or "jacket-only repaint".
* Nothing here was checked in the live match or on the Chromebook. These are drawn-PNG
  measurements at the match's own scale; the on-screen comparison is the lead's / Worker A's
  capture job.

## 5. Rebuild

```
cd godot && /workspace/chats/d924746c0cb94ad7ed05ab41/.venv/bin/python tools/p36_art_compare.py all
```

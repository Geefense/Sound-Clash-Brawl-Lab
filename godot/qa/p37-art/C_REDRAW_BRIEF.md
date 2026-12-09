# Feedback — original C crouch: redraw brief

Status: **reference only.** The original C stays in the default match. Nothing here is wired,
and no candidate is proposed. Evidence: OFFLINE MEASUREMENT of the active PNGs.

## Why a redraw and not a rescale

`assets/sprites/feedback/aligned-crisp/07_crouch_full.png` (572x411) and the approved idle
`assets/sprites/legacy_feedback/night_grade/idle_01.png` (1536x1024) come from the same
1536x1024 aligned pack, so both are drawn at the same 316.47 px per metre. Measured on marked
landmarks (`c_landmarks.json`, `c_comparison.png`):

| landmark | idle | C | C / idle |
| --- | --- | --- | --- |
| body height (crown to sole) | 488 px = 1.542 m | 390 px = 1.232 m | 0.80x |
| hat brim width | 74 px = 0.234 m | 135 px = 0.427 m | **1.82x** |
| head height (crown to chin) | 85 px = 0.269 m | 157 px = 0.496 m | **1.85x** |
| shoulder width | 78 px = 0.246 m | 145 px = 0.459 m | **1.86x** |
| shoe length (near shoe) | 60 px = 0.190 m | 103 px = 0.326 m | **1.72x** |
| stance width (both soles) | 144 px = 0.455 m | 385 px = 1.217 m | **2.67x** |
| mic grille above sole | 369 px = 1.166 m | 288 px = 0.910 m | 0.78x (expected lower) |

The crouch **height** is already inside the 1.22–1.25 m target. The head, hat, shoulders, shoes
and stance are all drawn 1.7x–2.7x the idle's. One uniform scale cannot fix that: matching the
head to 1.0x means scaling the whole drawing by 0.54, which leaves a 0.66 m crouch.

## What to draw

Same character, same camera, same canvas. A compact athletic crouch, not a squat-sit.

- Canvas **572 x 411**, transparent, same pixel density (316.47 px/m). Keep the drawing's pivot
  column at **x = 286** (the crop is symmetric about the source canvas centre column) and the
  alpha bottom row at **398–402**.
- Body height **386–396 px** (1.22–1.25 m).
- Hat brim **74–85 px** wide (0.23–0.27 m), charcoal/black bucket hat, eyes hidden under the brim.
- Head crown to chin **85–98 px** (0.27–0.31 m). A crouch may tilt the head forward; do not
  enlarge it to fill the space.
- Shoulders **78–90 px**.
- Shoe length **60–69 px** (0.19–0.22 m) per Wallabee, cream/tan, moccasin apron seam, crepe sole.
- Stance width **166–187 px** (0.52–0.59 m) between the outer edges of the two soles.
- Knees bent naturally, ankles natural, **both soles flat and planted on the same row**.
- Microphone in the **right hand**, low and ready at **0.85–1.00 m** above the sole, cable
  entering the jacket (the approved idle route, `cable-candidates/01_idle-jacket-entry-v1.png`).
- Jacket burgundy/plum with cream piping, dark slate denim, crisp black ink contours, one gold
  tooth, dreadlocks at the idle's thickness.

## What not to do

- No row shifting, no warped or tilted soles, no distorted ankles, no stretched anatomy.
- No oversized boots, no oversized hat, no extra fingers or thumbs, no second mic.
- No canvas resize, no re-grade of the jacket (the idle is the approved colour reference).
- Do not mirror the drawing: it is authored facing +X and the game mirrors it when needed.

## Acceptance checks (all measurable)

1. Body height 386–396 px at 316.47 px/m.
2. Brim <= 85 px, head <= 98 px, shoulder <= 90 px, shoe <= 69 px.
3. Stance 166–187 px, both soles on one row, alpha bottom 398–402.
4. One mic, right hand, cable into the jacket.
5. Jacket median colour within dE00 <= 3 of the idle's jacket median.
6. At game size (222.2 px/m) the figure reads as the same man as the idle, crouched.

Deliver as a PNG with the same name in a new folder; the original file is never overwritten.

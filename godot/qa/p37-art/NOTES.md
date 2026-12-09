# PART XXXVII — Agent 4: Feedback proportions and artwork export

Baseline: `66f2d0f` (the deployed tip of `preview/sprite-test`, PART XXXVI).
Branch: `freebuff/p37-art`. No runtime code, no asset PNG and no AGENTS.md file was touched.

## What is in this folder

| file | what it is |
| --- | --- |
| `feedback_match_art_bundle_2026-12-09.zip` | **the downloadable bundle** (17 MB): the 29 exact active PNGs with their `assets/...` paths, `manifest.json`, `contact_sheet.png`, the three briefs and `README.txt` |
| `manifest.json` (inside the zip) | per drawing: path, canvas, alpha box, authored px/m, drawn height, on-screen height, sole row or pivot, animation and tick assignment, SHA-256 |
| `contact_sheet.png` | all 29 drawings at game size (222.2 px/m), ground-aligned, labelled |
| `measurements.json` | the raw measurement pass behind the contact sheet |
| `c_comparison.png` | idle vs the original C at game size, marked landmarks, target band, ratio table |
| `c_landmarks.json` | the C marks and the computed ratios |
| `C_REDRAW_BRIEF.md` | the crouch redraw reference: targets, what to keep, what to avoid, acceptance checks |
| `knockdown_comparison.png` | idle / seated landing / KO at game size with the sand line, the contact shadow and marked contact points |
| `knockdown_landmarks.json` | the grounded marks, the ratios and the "no uniform scale" verdict |
| `KNOCKDOWN_BRIEF.md` | the grounded-reaction redraw reference |
| `REDRAW_BRIEF.md` | the pack's cover note for Gemini / Nano Banana / ChatGPT |

Tools (all offline, no engine): `tools/p37_art_measure.py`, `tools/p37_art_sheet.py`,
`tools/p37_art_landmarks.py`, `tools/p37_art_bundle.py`. Reproduce with
`../../.venv/bin/python tools/<name>.py` from `godot/`.

## Findings

### 1. The original C crouch is a redraw, not a rescale — confirmed, with different numbers

Measured on marked landmarks at the shared 316.47 px/m (`c_landmarks.json`):

| landmark | idle | C | C / idle |
| --- | --- | --- | --- |
| body height | 488 px = 1.542 m | 390 px = 1.232 m | 0.80x |
| hat brim | 74 px | 135 px | 1.82x |
| head crown to chin | 85 px | 157 px | 1.85x |
| shoulder width | 78 px | 145 px | 1.86x |
| shoe length | 60 px | 103 px | 1.72x |
| stance width | 144 px | 385 px | 2.67x |

Two corrections to PART XXXVI's table, both from measuring the drawings at their native
density instead of a capped decode:

- **The crouch height already meets the target.** 1.232 m sits inside the 1.22–1.25 m band, so
  the redraw is about part scale and stance, not about height.
- **The hat brim is not 0.88x.** At native density C's brim is 1.82x the idle's, in the same
  direction as the head and the shoes. PART XXXVI's 0.88x does not reproduce from either the
  full-resolution crop or the 512-capped import; the owner should treat 1.82x as the measured
  value and the earlier figure as superseded.

### 2. The grounded reactions need a targeted redraw, and no uniform scale is offered

The seated landing's parts are 1.62x–1.78x the idle's (brim 1.64x, head 1.62x, shoe 1.78x)
while its body is 0.69x. Scaling the whole drawing by 1/1.64 to match the brim would leave a
0.65 m body. The KO shows the same part inflation (brim 1.60x, shoe 1.69x). Part of each ratio
is projection — the brim and the sole face the camera more flat-on in these poses — so the
brief asks for the idle's part scale at the same camera, not a multiplier.

Contact points, measured from the alpha: the seated landing rests on its lower back/hip at
row 900 (x 427–810); the KO rests on the near shoe's crepe heel at row 922 (x 443–635) with the
back at about row 906. The billboard seats the alpha bottom row on the sand, so those rows are
the contact points and must not move.

### 3. The K chain does not play the foot-off-ground drawing

The brief for this pass called the seven played K drawings "including the foot-off-ground
contact". That is not what the build does. `FighterRoster.PITCHER_BOX_FILES` plays
`box_01_knee_lift`, `_lean50`, `_lean100`, `box_02_stride_out`, `box_03_plant`,
`box_04_contact`, `box_05_followthrough`; `box_04_contact` is the palm at ticks 9–12.
`Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png` is still wired as the scene's `box_active`
frame, but `_apply_box_chain_frame()` replaces it whenever `USE_PITCHER_BOX_CHAIN` is on, which
it is. It is in the bundle, labelled "wired, but not played", so nobody redraws the wrong frame.

### 4. No candidate art was produced

No supported image-editing capability here can use the exact active PNGs as direct references
and keep the ink, folds and transparency intact. Faking a redraw by scaling, warping or row
shifting is exactly what the brief forbids, so this pass delivers the bundle and the annotated
redraw references instead. That is the "otherwise" branch of the assignment.

## Evidence labels

- **OFFLINE MEASUREMENT** — every number in `measurements.json`, `c_landmarks.json`,
  `knockdown_landmarks.json`, and every sheet. Computed from the PNGs with numpy/Pillow.
- **HEADLESS** — none. This pass ran no Godot process.
- **NEEDS OWNER REVIEW** — every art decision: the C redraw targets, the grounded-reaction
  targets, and whether the part-scale drift is a defect or a deliberate cartoon choice.

## Limitations

- Landmarks are marked by hand on a labelled 2x grid, read to about ±3 native px (±0.01 m).
  The C marks were checked against the rendered sheet; the grounded marks were corrected once
  after a check render showed them off the parts.
- Ratios across different view angles are marked as such and are not used to justify a scale.
- The bundle zip is 17 MB because it carries the exact PNGs, and `godot/.gitignore` ignores
  `*.zip`, so the zip is a build artifact, not a tracked file. Rebuild it with
  `tools/p37_art_bundle.py`; the committed pieces are the manifest, the sheets and the briefs.
- The 3D Feedback body and L!ckshot are outside this pack: the illustrated `&fighter=2d` path
  is the only one these PNGs belong to.

## What needs Garfield's eye

1. Whether the C crouch should be redrawn at the idle's part scale (the brief's targets), or
   whether the big-head/big-shoe look is the intended cartoon read.
2. The same question for the seated landing and the KO.
3. Which of the two K contact drawings is canonical — the played `box_04_contact` or the
   foot-off-ground drawing that is wired but never drawn.

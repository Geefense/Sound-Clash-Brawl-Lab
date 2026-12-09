# PART XXXVII — what the deployed build showed, signed out, in a real browser (2026-12-09)

Deployed commit: `c903f24` on `preview/sprite-test` (CI run 48271965132, success). Site:
`https://geefense.github.io/Sound-Clash-Brawl-Preview/`. Served `index.pck` changed from
93,215,884 B (PART XXXVI) to **96,044,440 B**, so the new bytes are live. Everything below is
**LIVE**: I loaded these URLs signed out in the cloud browser and looked at the frames.

## Canvas

Before the title screen was dismissed the page reported **canvas backing 1366 × 768, CSS
1365 × 767, DPR 1.0** when the viewport was emulated to 1366 × 768, so the canvas is drawn 1:1
there. The panel's own surface is 540 × 623 CSS at DPR 1.25, so every screenshot in this folder
is that rescale — it is not 1366 device pixels and cannot stand in for the owner's Chromebook.

## Baseline — `?fighter=2d&shot=night_painted&stage=wide`

`baseline_1366.png` (title), `after_start.png` (Character Select), `baseline_match.png` (round):
title → click → `J` (lock P1) → `L` (lock P2) → `Enter` → LOADING → the Night Stage Wide match
with both illustrated fighters, HUD, clock and Patois subtitles. In this run `window.SC_CAPTURE`
was **undefined** and no capture block appeared, so the capture hook is still inert without its
flag on the new build. `baseline_crouch_3.png` is the same run with `C` held: the **original C**
drawing, clean soles, no shear (the wavy-foot candidate stays behind `&crouch_cand=1`).

## Combined — `&mips=1&groove=1&jacket_cand=1&qa_capture=open`

`combined.png`: the match loads and plays with all three candidates on at once, no error banner,
and the capture readout is on screen. `window.SC_CAPTURE.summary` for its 10 s window:

```
frames 153  seconds 10  fps 15.3  mean 65.37  p50 65.28  p95 69.05  p99 71.2  max 75.6 ms
over_20 / over_33 / over_50 = 153 / 153 / 153   p1_anim_steps 0   p1_frames_per_anim 1
p1_draw_steps 132   p1_pos_steps 26   p1_bob_range_px 1.87
```

Two things this proves, and one it does not:

- **The groove reaches the visible billboard.** `p1_drawn_y` (the drawn body's height on the
  quad) moves between **1.2082 m and 1.2229 m** — 0.0147 m ≈ 3.1 px at 720p — across the window,
  and the capture counts **132 drawing changes in 10 s**, where the PART XXXVI run of the same
  hook on the shipped build recorded **0**. The quad is being re-laid with the cycle each frame.
- **All three flags coexist.** One link, one match, no conflict.
- **Not a Chromebook number.** 15.3 fps here against 8.8 fps for the same hook in PART XXXVI is
  the cloud panel's own variance (llvmpipe), not an improvement from these changes. p95/p99/max
  remain cloud figures.

## The jacket flag, and why its browser proof is limited

`&jacket_cand=1` at **idle** changes nothing on screen — correct by design: the idle is the
reference the grade was measured against, so it is not in the candidate table.

To try to see the grade I held `C` on both builds (`baseline_crouch_*.png`,
`jacket_crouch_*.png`). The panel cannot settle it: consecutive frames of the same build differ
by ~14,600 pixels across the whole frame (crowd, lighting and ~15 drawn fps), so a pixel diff
between a baseline frame and a candidate frame is not attributable to the grade. The measured
evidence for the jacket therefore stays **headless** (`tools/p37_jacket_check.gd`: flag on
installs the graded copies, same canvas, all ten animations) and **offline**
(`qa/p37-jacket/01a_lineup_movement.png`, `01b_lineup_defence.png`, `03_mask_proof.png`).
The owner's eye on a stable screen is the check that settles it.

## Mipmaps

`&mips=1` has no in-page readout by design (it swaps the sampled texture, not the layout), so the
only honest browser statement is that the match loads and draws with the flag on. Its evidence is
`tools/p37_mips_check.gd` (19 checks) plus `qa/p37-render/` offline measurements.

## Still not verified

- Chromebook pacing and the real 1366 × 768 device pixels — pending the owner.
- Whether the owner likes any of the three candidates. All three stay off by default until he
  says so.

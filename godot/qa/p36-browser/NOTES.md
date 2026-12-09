# PART XXXVI — what the deployed build showed, signed out

Deployed commit: `666ccd7` (fast-forward from `067ecca`, one push). Deploy run: success.
Site: `https://geefense.github.io/Sound-Clash-Brawl-Preview/`, opened **signed out** in the Cloud
browser, normal speed, manual controls, Night Stage Wide, `&fighter=2d`.

## The window the checks ran in

| what | value |
| --- | --- |
| viewport | 1366 × 768 (the Chromebook size) |
| `devicePixelRatio` | 1.0 |
| browser zoom | 100 % |
| canvas backing | **1366 × 768** |
| canvas CSS | 1365 × 767 |
| screenshot device pixels | 1366 × 768 in the DPR-1 window |

The canvas is drawn **1:1**: the browser does not rescale it. Godot renders 1.067× the pixels of the
1280 × 720 canvas, so a fighter is drawn at 0.702 screen px per source texel.

The Cloud panel's own surface is a different case and is **not** used for numbers: it is 540 × 623
CSS at DPR 1.25, so its shots are a rescale (and a 1366-wide CSS window there backs 1707 × 960).

## Seen

1. `character_select_1366.png` — Character Select at 1366 × 768: FEEDBACK and L!CKSHOT, both panels
   waiting for a lock, the AI style and Patois lines in place.
2. `capture_block_1366.png` — `&qa_capture=open` in the live match. The clock is running, both 2D
   idles are on `stage_night_wide.png`, and the five-line block is top-left under the bars:
   `CAPTURE 10.0 s 88 frames 8.8 fps`, `p50 127.8 p95 143.9 p99 144.4 max 145.2 ms`,
   `over 20 ms 88 over 33 ms 88 over 50 ms 88`, `p1 idle: 0 frame changes · 0 drawing changes ·
   bob range 1.86 px`, `step source: mostly rendered frames (88 over 33 ms, 1 kind(s) of change)`.
   `SC_CAPTURE.summary` returned the same numbers, with `p1_frames_per_anim 1`.
3. `crouch_original_1366.png` — holding `C` with no candidate flag draws the **original C**: the wide
   low stance, mic in the right hand, cord to the sand, both soles clean on one line, no shear and no
   wavy feet. `&crouch_cand=1` was not in the URL.
4. `baseline_no_block_1366.png` — the same link **without** `qa_capture`: a normal round, no block,
   `typeof window.SC_CAPTURE === "undefined"`. The hook is inert in the deployed build.

## Labels

| claim | status |
| --- | --- |
| the hook, the block and `SC_CAPTURE` work in the deployed build | **seen live, signed out** |
| the hook does nothing without its exact flag | **seen live** (no block, `SC_CAPTURE` undefined) |
| the original C is the shipped drawing | **seen live** at 1366 × 768 |
| the round clock is running normally | **seen live** (counting down, 46 then 45 in the two shots; the 60-second start itself was not re-read this pass) |
| frame times / p95 / p99 above | **cloud browser only** — a container with llvmpipe at ~1 fps. Not Chromebook pacing |
| idle steps follow rendered frames, not animation or drawing | **seen live** (`p1_frames_per_anim 1`, 0 animation steps, 0 drawing changes, 1.86 px bob) |
| Chromebook pacing | **PENDING** — needs the owner's own 10 s capture |

The cloud run cannot be driven by hand at ~1 fps, so the round was started and left to stand; no
combat input was played beyond the crouch hold.

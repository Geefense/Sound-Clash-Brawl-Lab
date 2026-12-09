# Stage 4 — browser-scaled view: what the lead must capture

Worker A could not capture a true Chromebook canvas from this cloud browser. Its real window is
548 × 550 CSS, so the Godot canvas is letterboxed to 540 × 304 and every cloud screenshot is a
~2.9× upscale. Cloud numbers must be labelled **cloud**, never Chromebook.

## Files I expect in this folder

| file | viewport | extra |
| --- | --- | --- |
| `frame_1366_t0.png` | 1366 × 768, DPR 1, browser zoom 100 % | first visible round frame |
| `frame_1366_t2.png` | same | the same idle about 2 s later |
| `frame_1920_t0.png` | 1920 × 1080, DPR 1, zoom 100 % | first visible round frame |
| `browser_facts.json` | — | see below |

`browser_facts.json` must record what the page reports:

```json
{
  "url": "…",
  "viewport": [1366, 768],
  "devicePixelRatio": 1,
  "visualViewportScale": 1,
  "canvasBacking": [1366, 768],
  "canvasCss": [1365, 767],
  "screenshotPx": [1366, 768]
}
```

Capture the canvas element or the page at DPR 1 so the screenshot is the same size as the
canvas. If the shot is larger (device pixel ratio > 1), say the real ratio; the formulas below
divide it out.

## How to finish the numbers

The patch boxes live in drawing pixels and are printed in `measure.json` as
`patches_native_px`. For each fighter the mapping from drawing pixel to screen pixel is:

```
scale = 208.301 * (canvas_height / 720) * (figure_m / figure_px)
      = 208.301 * h/720 * 1.542/488     (Feedback)
      = 208.301 * h/720 * 1.557/511     (L!ckshot)
screen_x = canvas_cx + (tex_x - pivot_x) * scale
screen_y = floor_row * h/720 - (sole_frac - tex_y / tex_h) * tex_h * scale
```

on `stage_night_wide` the floor row is 637 at 720p and the two fighters stand near canvas
centres 370 and 910 at 720p (read them off the frame, do not trust this line). Crop the hat box
and the jacket box with these formulas, then run the same three metrics as `measure.json`:

- `blur_px` — 25–75 % width of the strongest luma step,
- `hf` — mean |luma − 1 px blur| over opaque pixels,
- `lap_var` — Laplacian variance ×1000.

Drop the results into `measure.json` under `fighters.<key>.measurements.<patch>.4_browser_live`
and add a row to `NOTES.md`. Until then the stage-4 rows in the sheets are the **offline
bilinear simulation** of the canvas stretch, and they are labelled as such.

## Chromebook screenshot instructions (for the owner)

1. Open the manual link on the Chromebook, press Start, pick both fighters, press Enter.
2. Wait for the round clock to reach 60, then take a screenshot of the whole window
   (Chromebook: `Ctrl` + `Show windows`).
3. Wait about 2 seconds and take a second screenshot.
4. Send both files plus the window size and the Chrome zoom level (menu → Zoom, usually 100 %).

That pair is the only way to finish stage 3/4 with real Chromebook pixels.

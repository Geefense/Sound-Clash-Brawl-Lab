# PART XXXVI Worker A — where the opening idles lose sharpness

Baseline: `067ecca` (verified deployed tip of `preview/sprite-test`).
Branch: `freebuff/p36-idle`. Capture/analysis only — no match default, no art and no
combat value changed. The original C drawing and both idles are exactly as shipped.

## What the match actually binds (read from the code, not assumed)

| | Feedback | L!ckshot |
| --- | --- | --- |
| idle drawing | `assets/sprites/legacy_feedback/night_grade/idle_01.png` | `assets/sprites/lickshot/idle_celebration_stance_df.png` |
| PNG pixels | 1536 × 1024 | 279 × 523 |
| bound by | `scripts/fighters/Match2DArt.gd:20` (`FEEDBACK_IDLE`), installed by `BaseFighter.apply_match_2d_art()` | `Match2DArt.gd:104` (`LS_IDLE_STANCE`), same install |
| authored size (`NATIVE`) | 1536 (`Match2DArt.gd:311`) | 523 (`Match2DArt.gd:341`) |
| import | no cap (`size_limit=0`), **`mipmaps/generate=false`**, uncompressed | same (`size_limit=0`, no mipmaps) |
| sole row | 899 / 1024 (`Match2DArt.SOLE`) | 517 / 523 |
| drawn figure | 488 px = 1.542 m → 316.5 px/m | 511 px = 1.557 m → 328.2 px/m |
| billboard | `Sprite3D`/`FighterBillboard3D`, `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS` (`scripts/fighters/FighterBillboard3D.gd:88`), alpha scissor 0.22 | same |
| camera | `Arena3D`: fov 30°, 6.45 m, 1.33 m high (`scripts/stages/Arena3D.gd:30,38`) → **208.3 px per metre at 720p**. There is no Camera2D zoom in this path. | same |

Quad scale (`FighterBillboard3D._place()`, `scripts/fighters/FighterBillboard3D.gd:296`): the quad carries
`size = (texture px) × metres-per-decoded-pixel`, and the fight camera supplies the screen scale.
Feedback idle: 0.003160 m/px → a **4.854 × 3.236 m quad** (1536 × 1024 texels) with the 488 px figure
inside it; L!ckshot idle: 0.003046 m/px → a **0.850 × 1.593 m quad** (279 × 523).

The idle is ONE drawing per fighter. `FEEDBACK_ART[&"idle"]` and the roster entry both name a
single texture, and `BaseFighter` swaps nothing at the round start, so **there is no separate
opening-frame texture**. The pose only appears to change because the idle bob moves the body.

## The size chain (measured, in screen px per source texel)

| canvas | canvas px / world px | Feedback idle | L!ckshot idle |
| --- | --- | --- | --- |
| 1280 × 720 (native canvas) | 1.0 | figure 321.2 px, **0.658 px/texel** | 324.3 px, **0.635** |
| 1366 × 768 (Chromebook, verified live: the canvas element is 1366 × 768) | 1.067 | 342.8 px, **0.702** | 346.1 px, **0.677** |
| 1920 × 1080 | 1.5 (Chromebook-class window is drawn 1:1 by Godot; a 1280 canvas stretched is 1.5) | 481.8 px, **0.987** | 486.5 px, **0.952** |

So the art is drawn **smaller than its own pixels** (1.42× minification at 1366), and the
import has **no mipmaps** while the material asks for them. That is the mechanical cause of the
hard, crawling edges on the Chromebook, and it is why the idle reads sharp on a 1920 window and
soft/jagged on the 1366 one.

## Measured numbers — blur and jaggies kept separate

Offline, `tools/p36_idle_sharpness.py` (see `measure.json`). Patch = the same physical area of
the hat brim and of the jacket/sleeve edge. `blur` = 25–75 % width of the strongest edge in px;
`hf` = mean |luma − 1 px blur|; `lap` = Laplacian variance ×1000.

**Feedback hat brim**

| stage | size px | blur | hf | lap | sil. steps ≥2 px |
| --- | --- | --- | --- | --- | --- |
| 1 native texels | 120 × 107 | 2.45 | 0.0365 | 50.6 | 21 / 106 rows |
| 2 canvas 720p (0.658) | 79 × 71 | 1.23 | 0.0305 | 24.7 | 15 / 70 |
| 2 same size LANCZOS | 79 × 71 | 0.89 | **0.0391** | **50.9** | 14 / 70 |
| 2 same size NEAREST | 79 × 71 | 2.15 | 0.0480 | 90.4 | 14 / 70 |
| 4 browser-sized 1366 (×1.067, offline sim) | 85 × 75 | 0.88 | 0.0220 | 9.5 | 15 / 74 |
| 4 browser-sized 1920 (×1.5, offline sim) | 118 × 105 | 0.91 | **0.0137** | **3.5** | 22 / 104 |

The two stage-4 rows are an **offline bilinear simulation of the larger canvas**, not pixels read
from a browser. The lead's live check below fixes what that canvas is; the pixel crops still need
the owner's Chromebook (see `BROWSER.md`).

**Feedback jacket edge**: native hf 0.0305 / lap 38.4 → 720p 0.0272 / 21.4 → 1920 0.0124 / 3.2.

**L!ckshot hat brim**: native hf 0.0607 / lap 166.3 → 720p 0.0483 / 70.2 → 1366 0.0337 / 23.7 →
1920 0.0219 / 8.5. His drawing is 279 px wide, so the same body covers fewer texels.

**Minification aliasing** (`tools/p36_idle_alias.py`, see `alias.json`): a single bilinear tap
from the base level (what ships) vs an area-filtered minification of the same drawing.

| | scale px/texel at 1366 | alias RMS | shimmer (scale drifts 0.55 %) |
| --- | --- | --- | --- |
| Feedback | 0.702 | 0.0572 | 0.0175 |
| L!ckshot | 0.677 | 0.0805 | 0.0313 |

A mipmapped sample would sit near the area-filtered reference, i.e. near 0 on both numbers.

## Biggest measured difference

Feedback's hat brim at a 1920 × 1080 window vs the same patch at native size: **detail energy
(Laplacian variance) falls 93 % (50.6 → 3.5) and hf energy falls 63 % (0.0365 → 0.0137)**, while
the painted edge spreads from 2.45 texels to 3.48 screen px. That is the soft end of the chain.
At the Chromebook canvas the figure keeps 51 % of its Laplacian energy but 1.42× minification
with no mips adds 0.057 alias RMS — the jagged/crawl end. Both are real; they are different
stages, not one bug.

## Filter recommendation I can defend

1. **Keep linear.** NEAREST raises hf (0.048) only by turning the painted ink lines into hard
   steps; it is the wrong choice for this art.
2. **Turn mipmaps on for the two fighter sprite folders** (`mipmaps/generate=true` on the
   imports the 2D match binds). The billboard material already asks for
   `LINEAR_WITH_MIPMAPS`; today there is only one level, so that request is half met. This is
   an import setting, costs memory, and must be reviewed on the owner's Chromebook before it
   is adopted — it is NOT applied here.
3. Nothing in this pass justifies redrawing the idle. The idle art is 1.5× denser than the
   720p canvas shows; the loss is in the sampling, not the drawing.

## Stage 4 — what the lead verified on the deployed build (`666ccd7`)

Loaded signed out in the Cloud browser with the window driven to the Chromebook size. What the page
reported at that moment: **viewport 1366 × 768, `devicePixelRatio` 1.0, zoom 100 %, canvas backing
1366 × 768, canvas CSS 1365 × 767**. So the browser draws the canvas **1:1** — it does not rescale
it, and Godot really does render 1.067× the pixels of the 1280 × 720 canvas; the fighter is drawn at
**0.702 px per source texel** on the Chromebook's 1366-wide canvas.

The cloud panel's own surface cannot supply those pixels, which is why no patch number is quoted from
it: the panel is **540 × 623 CSS at DPR 1.25**, and with a 1366-wide CSS window its 1.25 ratio gives a
**1707 × 960** backing — both are cloud artefacts, not Chromebook ones.

- **Seen live** (cloud, signed out, deployed `666ccd7`): both 2D idles on `stage_night_wide.png` at a
  1366 × 768 window, and `&qa_capture=open` reporting `p1_frames_per_anim 1`, **0 animation steps,
  0 drawing changes** and 1.86 px of bob over 10.02 s. Screenshots in `browser/` and
  `../p36-browser/`.
- **Measured offline**: every number in the tables above.
- **Pending manual** (Chromebook): the real 1366 × 768 patch pixels, i.e. the two crops. `BROWSER.md`
  lists the exact files and formulas; nothing in the tables above waits on anything else.

## Files

- `measure.json`, `alias.json` — all numbers.
- `sheet_feedback_stages.png`, `sheet_lickshot_stages.png` — hat + jacket per stage, labelled.
- `ab_feedback_normal.png`, `ab_lickshot_normal.png` — normal game size, live size vs native.
- `alias_pair_feedback_1366.png`, `alias_pair_lickshot_1366.png` — as sampled vs area-filtered.
- `browser/` — the live cloud evidence (see `BROWSER.md`).
- `tools/p36_idle_sharpness.py`, `tools/p36_idle_alias.py` — the two measurement scripts.

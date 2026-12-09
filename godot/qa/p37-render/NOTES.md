# PART XXXVII A — mipmaps on the two idle drawings: measured, not adopted

Baseline: `66f2d0f` (verified deployed tip of `preview/sprite-test`, PART XXXVI).
Branch: `freebuff/p37-render`. Nothing is adopted: the candidate is behind `&mips=1`, the
import files are untouched, and every normal run binds exactly the drawing it bound before.

## What changed

| file | change |
| --- | --- |
| `scripts/QaFlags.gd` | new, shared by all four workers: one inert URL-flag reader (`is_on` is true only for the exact value `1`, always false headless). |
| `scripts/fighters/Match2DArt.gd` | new `mips_on()` / `mip_texture()` / `mip_stats()` block. `mip_texture()` returns the drawing itself unless the flag is on; when on it builds a mipmapped `ImageTexture` copy **once per source texture** and caches it. Base dimensions are untouched. |
| `scripts/fighters/FighterBillboard3D.gd` | two lines: `_refresh()` and `warm_drawings()` pass the texture through `Match2DArt.mip_texture()`. Flag off = the same object, so the shipped path is byte-for-byte unchanged. |
| `tools/p37_mips_check.gd` | new headless check (19 assertions). |
| `tools/p37_mips_ladder.py` | new offline four-stage ladder + feature sheets + the normal-size A/B. |

No import file, no table, no offset, no scale, no sole row, no combat value was edited.

## What the match binds (re-verified)

| | Feedback | L!ckshot |
| --- | --- | --- |
| idle drawing | `assets/sprites/legacy_feedback/night_grade/idle_01.png` | `assets/sprites/lickshot/idle_celebration_stance_df.png` |
| PNG | 1536 × 1024 | 279 × 523 |
| import | `size_limit=0`, **`mipmaps/generate=false`**, `fix_alpha_border=true` | same |
| figure | 488 px = 1.542 m | 511 px = 1.557 m |
| material | `TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, alpha scissor 0.22 | same |

The material has always asked for mipmapped sampling; the import has only ever supplied one
level. That is the gap this candidate fills.

## The four-stage ladder

Camera: 30° lens at 6.45 m → 208.3 px/m at a 720-tall canvas, 222.2 at 768, 312.4 at 1080.
DPR and canvas sizes are the ones the lead measured live on the deployed build at 1366 × 768
(DPR 1.0, canvas backing 1366 × 768, CSS 1365 × 767 — the browser does **not** rescale it).

| stage | canvas | DPR | Feedback px/texel | drawn px | L!ckshot px/texel | drawn px |
| --- | --- | --- | --- | --- | --- | --- |
| 1 native | 1536 × 1024 / 279 × 523 | — | 1.000 | 1536 × 1024 | 1.000 | 279 × 523 |
| 2 match scale | 1280 × 720 | 1.0 | 0.658 | 1011 × 674 | 0.635 | 177 × 332 |
| 3 billboard at canvas backing | 1366 × 768 | 1.0 (live) | 0.702 | 1078 × 719 | 0.677 | 189 × 354 |
| 4 browser output | 1920 × 1080 | 1.0 (assumed) | 0.987 | 1516 × 1011 | 0.952 | 266 × 498 |

**Stage 4 honesty.** At 1366 × 768 the page reports DPR 1.0 and a 1366 × 768 canvas, so the
browser draws the canvas 1:1 and stage 4 *is* stage 3 there — no second resample exists to
measure. The 1920 × 1080 row is an **offline simulation** at DPR 1.0; the cloud panel cannot
produce device pixels for that window (its own surface is 540 × 623 CSS at DPR 1.25), so no
number in that row is called live. The real 1366 patch pixels still need the owner's Chromebook.

**Metric caveat.** `hf`, `lap` and `blur_px` are measured on the rendered pixels, so they are
comparable **between filters at one canvas**, not between canvases (a bigger canvas spreads the
same edge over more pixels and lowers the per-pixel numbers). Every verdict below is a
same-canvas comparison.

## Filters at the Chromebook canvas (1366 × 768, 0.702 / 0.677 px per texel)

`alias` = RMS difference from an area-filtered (box) reference — false detail folded back.
`shimmer` = RMS change when the same drawing is sampled 0.55 % larger, i.e. the crawl the eye
reads as "choppy edges". `hf` / `lap` = detail energy. `sil` = texels the 0.22 scissor keeps.
`below` = texels pushed under the scissor by filtering.

| fighter | filter | alias | shimmer | hf | lap | sil | below |
| --- | --- | --- | --- | --- | --- | --- | --- |
| Feedback | NEAREST | 0.0420 | 0.0575 | 0.0432 | 81.7 | 25 133 | 518 |
| Feedback | LINEAR (ships) | **0.0189** | 0.0272 | **0.0351** | **46.0** | 25 331 | 887 |
| Feedback | MIPMAPPED (`&mips=1`) | 0.0316 | **0.0166** | 0.0265 | 20.7 | 25 569 | 1 797 |
| L!ckshot | NEAREST | 0.0688 | 0.1019 | 0.0731 | 243.0 | 26 779 | 387 |
| L!ckshot | LINEAR (ships) | **0.0277** | 0.0565 | **0.0579** | **133.1** | 26 974 | 762 |
| L!ckshot | MIPMAPPED (`&mips=1`) | 0.0580 | **0.0288** | 0.0379 | 41.5 | 27 372 | 1 551 |

At 1920 × 1080 (0.987 / 0.952 px per texel) there is almost no minification, so the LOD is
~0.02: the mipmapped column is the linear column (Feedback alias 0.0356 → 0.0358, lap 23.2 →
22.5). Mipmaps cannot change anything at that window size.

## Blur and jagged edges, kept apart

- **Jagged / crawling edges.** Real and measurable at 1366: one bilinear tap on a 1.42×
  minification leaves 0.0272 (Feedback) / 0.0565 (L!ckshot) of shimmer. Mipmaps cut that by
  **39 % / 49 %**. That is the one clear gain.
- **Blur.** Mipmaps cost detail at the same canvas: hf −24 % / −35 %, Laplacian variance
  −55 % / −69 %. The 25–75 % edge width barely moves (hat brim 2.10 → 1.70 px, face 2.33 →
  2.48 px), so the loss is in the ink texture, not in the silhouette.
- **Alias vs the box reference gets *worse* with mips** (0.0189 → 0.0316). That is not a
  contradiction: at 1.42× the bilinear tap is already close to the box footprint, and the mip
  chain filters past it. The number that maps to the owner's complaint is the shimmer, not this.

Per feature at 1366 (Feedback, linear → mipmapped, `hf` / `lap`):

| feature | linear | mipmapped | native 1:1 |
| --- | --- | --- | --- |
| hat brim | 0.0347 / 38.0 | 0.0266 / 17.6 | 0.0326 / 38.8 |
| face | 0.0412 / 57.0 | 0.0312 / 25.6 | 0.0407 / 65.9 |
| dreadlocks | 0.0405 / 54.7 | 0.0321 / 25.1 | 0.0389 / 58.2 |
| microphone | 0.0451 / 62.8 | 0.0343 / 28.6 | 0.0420 / 60.0 |
| jacket piping | 0.0587 / 91.6 | 0.0456 / 44.9 | 0.0552 / 94.6 |
| transparent edge | 0.0647 / 93.9 | 0.0528 / 49.8 | 0.0599 / 117.2 |

L!ckshot is the same story, larger: hat brim 0.0516 / 86.9 → 0.0386 / 35.9, face 0.0597 / 134.0
→ 0.0423 / 50.9, vest trim 0.0876 / 318.4 → 0.0496 / 90.2. His drawing is 279 px wide, so the
same body covers fewer texels and every filter has less to work with.

## Alpha scissor and the fringe question

The brief asked whether box-filtered RGBA mips darken the cut edge. They do not: the import's
`process/fix_alpha_border=true` has already bled body colour into the transparent texels
(measured: 392 sampled texels carry RGB under alpha 0), so the edge luma stays flat —
Feedback 0.078 → 0.081, L!ckshot 0.323 → 0.280 (area reference 0.133 / 0.542).

The real cost is alpha, not colour: texels sitting under the 0.22 scissor roughly **double**
(887 → 1 797, 762 → 1 551). The kept silhouette still grows slightly (25 331 → 25 569), so there
are no holes, but the outline gets a softer, slightly eroded edge — the "waxy rim" risk to watch
on the Chromebook.

## Cost

| | Feedback idle | L!ckshot idle | whole match (both fighters, 90 drawings) |
| --- | --- | --- | --- |
| base | 6.00 MB | 0.56 MB | 127.81 MB |
| mip chain | 2.00 MB (+33.3 %) | 0.18 MB (+33.0 %) | 42.55 MB |
| build time | — | — | 149.7 ms total (1.66 ms per drawing), behind LOADING |

The candidate builds **copies**; the imported textures stay resident, so the flag roughly
doubles fighter-art memory (≈170 MB of copies on top of ≈128 MB of imports). The adoption route
is the import setting (`mipmaps/generate=true` on the two sprite folders), which costs only the
+33 % and no duplicate — that is the owner's decision, not this pass's. GPU upload cost was not
measured (headless has no renderer); the build time above is CPU only.

## Same drawing on the first frame and 2 s later

`tools/p37_mips_check.gd` boots the real match in its 2D presentation and reads P1's billboard
material. With the flag on, the bound texture is the mipmapped copy of
`idle_01.png` (1536 × 1024, 10 levels); after 120 physics ticks it is the **same instance**, the
cache has not grown (90 → 90), and the layout numbers are identical to the flag-off run:

```
pixel_size 0.0031598 (off) == 0.0031598 (on)     sole_m 0.0000000 == 0.0000000
quad 4.8535085 × 3.2356722 m (off) == (on)
```

19 checks, 0 failures. The idle is one drawing per fighter and the round start swaps nothing,
so there is no separate opening-frame texture to compare — the check proves the *same* texture
is bound at the first visible frame and two seconds later, which is the stronger statement.

## Verdict

Mipmaps are a **crawl fix, not a sharpness fix**, for this art at this size:

- at 1366 × 768 (1.42× minification) they remove 39 % / 49 % of the edge crawl and cost
  24 % / 35 % of the ink detail, with a doubled alpha-scissor halo;
- at 1920 × 1080 (0.99×) they do nothing at all;
- NEAREST is not an option: it raises detail only by turning painted ink into hard steps
  (alias 0.042 / 0.069).

So the candidate stays behind `&mips=1` and is **not** recommended for adoption until the owner
compares it on the Chromebook. If the crawl bothers him more than the softness, the import flag
is the cheap way to ship it; if not, the idle is already sampled about as well as a 1.42×
minification allows.

## Links

- baseline: `?fighter=2d&shot=night_painted&stage=wide`
- candidate: `?fighter=2d&shot=night_painted&stage=wide&mips=1`

## Evidence labels

- **LIVE** (inherited from PART XXXVI's lead check on the deployed build, not re-measured here):
  1366 × 768 viewport, DPR 1.0, canvas backing 1366 × 768, CSS 1365 × 767.
- **HEADLESS**: the 19-assertion check, the bound texture identity, the mip level count, the
  memory and build-time numbers.
- **OFFLINE**: every ladder number, the feature sheets and the normal-size A/B (CPU simulation of
  the GPU sample, the mip chain and the alpha scissor).
- **PENDING MANUAL**: the real 1366 × 768 patch pixels and the Chromebook eye test.

## Files

- `ab_idle_normal.png` — both idles at normal game size on a common ground line, ships vs candidate.
- `features_feedback_1366.png`, `features_lickshot_1366.png` — six features, 4× nearest, both filters.
- `figure_*_ship.png`, `figure_*_mip.png` — the two figures alone at the live projection.
- `ladder.json` — every number in this note.
- `tools/p37_mips_check.gd`, `tools/p37_mips_ladder.py`.

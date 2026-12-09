#!/usr/bin/env python3
"""PART XXXVI Worker A — minification aliasing: the case a Chromebook actually hits.

On a 1366x768 Chromebook the Godot canvas becomes 1366x768 (verified live: the canvas
element measured 1366x768 at that viewport), so the idle drawing is sampled once by the GPU
at 0.702 screen px per texel (Feedback) / 0.677 (L!ckshot). The import files carry
`mipmaps/generate=false` while the billboard material asks for
`TEXTURE_FILTER_LINEAR_WITH_MIPMAPS`, so there is only one mip level: the GPU takes a
bilinear tap of the base level on a 1.42x minification.

Two numbers per fighter:

  alias_rms   RMS difference between that single bilinear tap and a correctly filtered
              (box/area) minification of the same drawing — the energy that folds back as
              false detail (jagged ink lines, crawling hat brim).
  shimmer     RMS difference between the drawing sampled at two sub-pixel-close scales
              (0.702 and 0.706 px/texel), i.e. how much the picture changes if the camera
              dollies by half a percent. A mipmapped/box result barely moves; an aliased
              tap moves a lot, which is what the eye reads as choppy edges.

Also written: 5x nearest crops of the same hat/jacket patch, sampled both ways, so the
difference is visible at a glance.
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

GODOT = Path(__file__).resolve().parents[1]
OUT = GODOT / "qa" / "p36-idle"
sys.path.insert(0, str(Path(__file__).parent))
from p36_idle_sharpness import (FIGHTERS, load, bbox, premult, unpremult, resize,  # noqa: E402
                                pick, compose_canvas, canvas_crop, to_img, checker, font)


def box_down(rgba: np.ndarray, size: tuple[int, int]) -> np.ndarray:
    """Area-average minification: the reference a mip chain approximates."""
    h, w = rgba.shape[:2]
    out = np.zeros((size[1], size[0], 4), dtype=np.float32)
    acc = np.zeros_like(out)
    cnt = np.zeros((size[1], size[0], 1), dtype=np.float32)
    for y in range(h):
        sy = min(size[1] - 1, int(y * size[1] / h))
        for x in range(w):
            sx = min(size[0] - 1, int(x * size[0] / w))
            acc[sy, sx] += rgba[y, x]
            cnt[sy, sx] += 1.0
    with np.errstate(invalid="ignore"):
        out = acc / np.maximum(cnt, 1.0)
    return out


def main() -> int:
    dist, fov = 6.45, 30.0
    px_per_m = 720.0 / (2.0 * dist * math.tan(math.radians(fov * 0.5)))
    report = {"camera": {"fov_deg": fov, "distance_m": dist}, "fighters": {}}
    for spec in FIGHTERS:
        rgba = load(GODOT / spec["file"])
        h, w = rgba.shape[:2]
        patches = pick(rgba)
        x0, y0, x1, y1 = patches["figure"]
        pivot_x = (x0 + x1) / 2.0
        sole = spec["sole_frac"]
        base = (spec["figure_m"] * px_per_m) / spec["figure_px"]

        row = {}
        for label, factor in (("1366_chromebook", 1366 / 1280), ("1920_1080", 1920 / 1280)):
            s = base * factor
            tw = max(1, int(round(w * s)))
            th = max(1, int(round(h * s)))
            sampled = resize(rgba, (tw, th), "bilinear")          # one bilinear tap, no mips
            ref = box_down(premult(rgba), (tw, th))                # area-filtered reference
            ref = unpremult(ref)
            s2 = s * 1.0055                                        # half a percent dolly
            drift = resize(rgba, (max(1, int(round(w * s2))), max(1, int(round(h * s2)))), "bilinear")
            drift = np.asarray(Image.fromarray((np.clip(premult(drift), 0, 1) * 255).astype(np.uint8),
                                               "RGBA").resize((tw, th), Image.BILINEAR),
                               dtype=np.float32) / 255.0
            drift = unpremult(drift)
            m = (sampled[..., 3] >= 0.9) & (ref[..., 3] >= 0.9)
            lum_s = sampled[..., 0] * 0.2126 + sampled[..., 1] * 0.7152 + sampled[..., 2] * 0.0722
            lum_r = ref[..., 0] * 0.2126 + ref[..., 1] * 0.7152 + ref[..., 2] * 0.0722
            lum_d = drift[..., 0] * 0.2126 + drift[..., 1] * 0.7152 + drift[..., 2] * 0.0722
            md = m & (drift[..., 3] >= 0.9)
            row[label] = {
                "scale_px_per_texel": round(s, 4),
                "alias_rms": round(float(np.sqrt(np.mean((lum_s[m] - lum_r[m]) ** 2))), 5),
                "shimmer": round(float(np.sqrt(np.mean((lum_s[md] - lum_d[md]) ** 2))), 5),
            }
        report["fighters"][spec["key"]] = {
            "drawing": spec["file"],
            "screen_px_per_texel_720p": round(base, 4),
            "modes": row,
        }

        # sheet: hat / jacket, 6x nearest, sampled vs correctly filtered at 1366
        s = base * 1366 / 1280
        tw = max(1, int(round(w * s)))
        th = max(1, int(round(h * s)))
        suggested = resize(rgba, (tw, th), "bilinear")
        corrected = box_down(premult(rgba), (tw, th))
        corrected = unpremult(corrected)
        cv_a = np.zeros((768, 1366, 4), dtype=np.float32)
        cv_b = np.zeros_like(cv_a)
        for cv, img in ((cv_a, suggested), (cv_b, corrected)):
            x = int(round(683 - pivot_x * s))
            y = int(round(637 - sole * th))
            cv[max(0, y):max(0, y) + th, max(0, x):max(0, x) + tw] = img[:768 - max(0, y), :1366 - max(0, x)]
        # two-up: as sampled (what ships) | area-filtered (what mips would give)
        crops = {p: (canvas_crop(cv_a, patches[p], s, sole, float(h), pivot_x, 637.0, 683.0),
                     canvas_crop(cv_b, patches[p], s, sole, float(h), pivot_x, 637.0, 683.0))
                 for p in ("hat", "jacket")}
        z = 3
        tile_h = max(min(240, crops[p][0].shape[0] * z) for p in crops)
        pair = Image.new("RGB", (740, 2 * (tile_h + 40) + 40), (10, 10, 12))
        d = ImageDraw.Draw(pair)
        d.text((6, 6), "%s HAT + JACKET on the 1366x768 canvas (%.3f px/texel) — as it ships vs "
               "an area-filtered reference" % (spec["key"].upper(), s), font=font(13),
               fill=(255, 255, 255))
        for j, patch in enumerate(("hat", "jacket")):
            for row_i, (img, note) in enumerate(((crops[patch][0], "SHIPS: 1 bilinear tap, no mipmaps"),
                                                 (crops[patch][1], "AREA-FILTERED (what mipmaps approximate)"))):
                big = to_img(img).resize((img.shape[1] * z, img.shape[0] * z), Image.NEAREST)
                top = 28 + row_i * (tile_h + 40)
                pair.paste(checker(big), (6 + j * 366, top))
                d.text((6 + j * 366, top + big.height + 3), note, font=font(10),
                       fill=(150, 200, 255))
        pair.save(OUT / ("alias_pair_%s_1366.png" % spec["key"]))

    (OUT / "alias.json").write_text(json.dumps(report, indent=2))
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

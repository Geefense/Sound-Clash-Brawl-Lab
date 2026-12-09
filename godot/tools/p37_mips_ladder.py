#!/usr/bin/env python3
"""PART XXXVII A — the four-stage sharpness ladder for the two idle drawings, with mipmaps.

Stages, exactly as the assignment numbers them:

  1  the imported texture at native resolution (1:1 texels);
  2  the drawing at the measured MATCH scale with NEAREST, LINEAR (one bilinear tap, no mips —
     what ships) and MIPMAPPED/TRILINEAR (the `&mips=1` candidate);
  3  the real billboard at the canvas backing resolution. At 1366x768 the live page reports
     DPR 1.0 and a 1366x768 canvas, so stage 3 IS the stage-2 1366 column: the quad is drawn
     1:1 into the canvas. No extra resample is invented for it;
  4  browser-scaled output: 1366x768 (DPR 1, no rescale — same as stage 3) and 1920x1080.
     These are an OFFLINE simulation: the cloud panel cannot produce device pixels for those
     two windows (see qa/p36-idle/BROWSER.md), so no number here is called live.

Pipeline modelled from the code: 30 deg lens at 6.45 m -> 208.3 px/m at a 720-tall canvas,
222.2 at 768, 312.4 at 1080; the drawing's own figure is 488 px (Feedback) / 511 px (L!ckshot).
Feedback idle is therefore drawn at 0.658 px/texel on a 720 canvas, 0.702 at 1366x768 and 0.987
at 1920x1080 — all three are MINIFICATIONS, and the import has no mip chain.

Two things are kept apart, as in PART XXXVI:
  blur      edge spread of the painted line (25-75 % width), detail energy (hf, Laplacian var);
  aliasing  RMS difference from an area-filtered reference, plus the silhouette staircase.

Mipmaps are simulated honestly: the base level gets the import's `fix_alpha_border` bleed
(RGB pushed into transparent texels — measured: 392 sampled texels carry it), then a 2x2 box
chain, then a trilinear tap at lod = log2(1/scale). Alpha is NOT premultiplied, which is what
Godot's generate_mipmaps() does, so the alpha-scissor fringe this script reports is the real
risk of the candidate rather than a hidden one.
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

GODOT = Path(__file__).resolve().parents[1]
OUT = GODOT / "qa" / "p37-render"
sys.path.insert(0, str(Path(__file__).parent))
from p36_idle_sharpness import (FIGHTERS, load, bbox, font, to_img, checker,  # noqa: E402
                                patch_metrics, ALPHA)

F, FS, FT = font(15), font(12), font(10)

# Native-pixel patch boxes, picked off the drawings themselves (see NOTES.md for the grid):
# face, hat brim, microphone, jacket piping/vest trim, dreadlocks, transparent silhouette edge.
PATCHES = {
    "feedback": {
        "hat brim": (700, 430, 820, 500),
        "face": (740, 455, 830, 515),
        "dreadlocks": (650, 450, 730, 520),
        "microphone": (690, 525, 775, 610),
        "jacket piping": (645, 505, 730, 590),
        "transparent edge": (620, 570, 690, 660),
    },
    "lickshot": {
        "hat brim": (60, 40, 180, 90),
        "face": (70, 60, 170, 120),
        "dreadlocks": (50, 75, 100, 130),
        "microphone": (90, 270, 160, 320),
        "jacket piping": (110, 140, 220, 230),
        "transparent edge": (215, 180, 279, 260),
    },
}

# The three canvases the game is actually looked at on. DPR is the live-reported one for 1366
# (1.0, verified on the deployed build) and a stated assumption for 1920 (1.0).
CANVASES = [
    {"label": "720p canvas 1280x720", "w": 1280, "h": 720, "dpr": 1.0, "stage": 2},
    {"label": "1366x768 canvas (Chromebook)", "w": 1366, "h": 768, "dpr": 1.0, "stage": 3},
    {"label": "1920x1080 canvas", "w": 1920, "h": 1080, "dpr": 1.0, "stage": 3},
]


def px_per_m(canvas_h: float, dist=6.45, fov=30.0) -> float:
    return canvas_h / (2.0 * dist * math.tan(math.radians(fov * 0.5)))


def bleed_rgb(rgba: np.ndarray, passes: int = 6) -> np.ndarray:
    """The import's `process/fix_alpha_border`: push body colour into transparent texels so a
    filtered tap near the silhouette averages body colour, not transparent black."""
    out = rgba.copy()
    a = out[..., 3]
    known = a > 0.0
    if known.all():
        return out
    for _ in range(passes):
        acc = np.zeros_like(out[..., :3])
        cnt = np.zeros(a.shape, dtype=np.float32)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            src = np.roll(known, (dy, dx), axis=(0, 1))
            rgb = np.roll(out[..., :3], (dy, dx), axis=(0, 1))
            acc += rgb * src[..., None]
            cnt += src.astype(np.float32)
        fill = (~known) & (cnt > 0)
        if not fill.any():
            break
        out[..., :3][fill] = (acc[fill] / cnt[fill][..., None])
        known = known | fill
    return out


def mip_chain(rgba: np.ndarray, levels: int | None = None) -> list[np.ndarray]:
    """2x2 box chain, straight alpha (Godot's Image.generate_mipmaps)."""
    cur = rgba
    chain = [cur]
    while (cur.shape[0] > 1 or cur.shape[1] > 1) and (levels is None or len(chain) < levels):
        h, w = cur.shape[:2]
        h2, w2 = max(1, h // 2), max(1, w // 2)
        img = np.zeros((h2, w2, 4), dtype=np.float32)
        acc = np.zeros_like(img)
        cnt = np.zeros((h2, w2, 1), dtype=np.float32)
        for oy in range(min(2, h)):
            for ox in range(min(2, w)):
                src = cur[oy::2, ox::2][:h2, :w2]
                acc[:src.shape[0], :src.shape[1]] += src
                cnt[:src.shape[0], :src.shape[1]] += 1.0
        img = acc / np.maximum(cnt, 1.0)
        chain.append(img)
        cur = img
    return chain


def _coords(src_h, src_w, out_h, out_w):
    xs = (np.arange(out_w, dtype=np.float32) + 0.5) * src_w / out_w - 0.5
    ys = (np.arange(out_h, dtype=np.float32) + 0.5) * src_h / out_h - 0.5
    return xs, ys


def nearest(level: np.ndarray, out_h: int, out_w: int) -> np.ndarray:
    h, w = level.shape[:2]
    xs, ys = _coords(h, w, out_h, out_w)
    xi = np.clip(np.floor(xs + 0.5).astype(np.int32), 0, w - 1)
    yi = np.clip(np.floor(ys + 0.5).astype(np.int32), 0, h - 1)
    return level[yi][:, xi]


def bilinear(level: np.ndarray, out_h: int, out_w: int) -> np.ndarray:
    """One bilinear tap — the GPU's LINEAR sample, no mips."""
    h, w = level.shape[:2]
    xs, ys = _coords(h, w, out_h, out_w)
    x0 = np.floor(xs).astype(np.int32)
    y0 = np.floor(ys).astype(np.int32)
    fx = np.clip(xs - x0, 0.0, 1.0)[None, :, None]
    fy = np.clip(ys - y0, 0.0, 1.0)[:, None, None]
    x0 = np.clip(x0, 0, w - 1)
    y0 = np.clip(y0, 0, h - 1)
    x1 = np.clip(x0 + 1, 0, w - 1)
    y1 = np.clip(y0 + 1, 0, h - 1)
    top = level[y0][:, x0] * (1 - fx) + level[y0][:, x1] * fx
    bot = level[y1][:, x0] * (1 - fx) + level[y1][:, x1] * fx
    return top * (1 - fy) + bot * fy


def trilinear(chain: list[np.ndarray], out_h: int, out_w: int) -> np.ndarray:
    h, w = chain[0].shape[:2]
    scale = out_w / float(w)
    lod = max(0.0, math.log2(1.0 / scale)) if scale < 1.0 else 0.0
    lo = int(min(math.floor(lod), len(chain) - 1))
    hi = min(lo + 1, len(chain) - 1)
    t = lod - lo
    a = bilinear(chain[lo], out_h, out_w)
    if hi == lo or t <= 0.0:
        return a
    b = bilinear(chain[hi], out_h, out_w)
    return a * (1.0 - t) + b * t


def area_reference(rgba: np.ndarray, out_h: int, out_w: int) -> np.ndarray:
    """Area average over each output footprint, premultiplied so it is the target a correctly
    filtered minification should hit, without a silhouette fringe bias. PIL's BOX filter is the
    area box; premultiplying keeps transparent texels from dragging the edge toward black."""
    pm = rgba.copy()
    pm[..., :3] *= pm[..., 3:4]
    img = Image.fromarray((np.clip(pm, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    img = img.resize((out_w, out_h), Image.BOX)
    out = np.asarray(img, dtype=np.float32) / 255.0
    with np.errstate(invalid="ignore", divide="ignore"):
        a = out[..., 3:4]
        out[..., :3] = np.where(a > 1e-6, out[..., :3] / np.maximum(a, 1e-6), 0.0)
    return out


def resample_back(img: np.ndarray, out_h: int, out_w: int) -> np.ndarray:
    """Bring a sample taken at a slightly different scale back onto the reference grid, so a
    shimmer comparison measures the filtering and not the half-pixel shift of a bigger image."""
    pm = img.copy()
    pm[..., :3] *= pm[..., 3:4]
    pil = Image.fromarray((np.clip(pm, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    out = np.asarray(pil.resize((out_w, out_h), Image.BILINEAR), dtype=np.float32) / 255.0
    with np.errstate(invalid="ignore", divide="ignore"):
        a = out[..., 3:4]
        out[..., :3] = np.where(a > 1e-6, out[..., :3] / np.maximum(a, 1e-6), 0.0)
    return out


def luma(rgba: np.ndarray) -> np.ndarray:
    return rgba[..., 0] * 0.2126 + rgba[..., 1] * 0.7152 + rgba[..., 2] * 0.0722


def fringe(rgba: np.ndarray) -> dict:
    """The alpha-scissor edge: texels the 0.22 cut keeps but that a filtered tap made
    semi-transparent. Reports how dark those edge texels are and how many are near the cut."""
    a = rgba[..., 3]
    band = (a >= ALPHA) & (a < 0.6)
    lum = luma(rgba)
    if not band.any():
        return {"edge_texels": 0, "edge_luma": 0.0, "below_scissor": 0}
    return {
        "edge_texels": int(band.sum()),
        "edge_luma": round(float(lum[band].mean()), 4),
        "below_scissor": int(((a > 0.02) & (a < ALPHA)).sum()),
    }


def figure_metrics(rendered: np.ndarray, ref: np.ndarray, drift: np.ndarray | None = None) -> dict:
    m = (rendered[..., 3] >= 0.9) & (ref[..., 3] >= 0.9)
    if drift is not None:
        m = m & (drift[..., 3] >= 0.9)
    if m.sum() < 32:
        return {"alias_rms": 0.0, "shimmer": 0.0, "mask_px": int(m.sum())}
    ls, lr = luma(rendered), luma(ref)
    out = {
        "alias_rms": round(float(np.sqrt(np.mean((ls[m] - lr[m]) ** 2))), 5),
        "mask_px": int(m.sum()),
    }
    if drift is not None:
        out["shimmer"] = round(float(np.sqrt(np.mean((ls[m] - luma(drift)[m]) ** 2))), 5)
    # How much of the drawing still reads as a cut-out silhouette: texels the 0.22 scissor keeps.
    out["silhouette_px"] = int((rendered[..., 3] >= ALPHA).sum())
    return out


def detail(img: np.ndarray) -> dict:
    """Detail energy over the opaque body: what blur costs."""
    a = img[..., 3]
    m = a >= 0.9
    if m.sum() < 64:
        return {"hf": 0.0, "lap_var": 0.0}
    lum = luma(img)
    lap = (-4 * lum + np.roll(lum, 1, 0) + np.roll(lum, -1, 0)
           + np.roll(lum, 1, 1) + np.roll(lum, -1, 1))[1:-1, 1:-1]
    blur = np.asarray(Image.fromarray((np.clip(img, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
                      .filter(ImageFilter.GaussianBlur(1.0)), dtype=np.float32) / 255.0
    return {
        "hf": round(float(np.mean(np.abs(luma(blur) - lum)[m])), 5),
        "lap_var": round(float(np.var(lap[m[1:-1, 1:-1]])) * 1000.0, 3),
    }


def compose(rgba: np.ndarray, out_w: int, out_h: int, canvas_w: int, canvas_h: int,
            floor_row: float, cx: float, pivot_x: float, sole: float) -> np.ndarray:
    """The drawing on a canvas, at its own projected size, sole on `floor_row`."""
    th = out_h
    tw = out_w
    canvas = np.zeros((canvas_h, canvas_w, 4), dtype=np.float32)
    x = int(round(cx - pivot_x * tw / rgba.shape[1]))
    y = int(round(floor_row - sole * th))
    w = min(tw, canvas_w - max(0, x))
    h = min(th, canvas_h - max(0, y))
    if w <= 0 or h <= 0:
        return canvas
    canvas[max(0, y):max(0, y) + h, max(0, x):max(0, x) + w] = rgba[:h, :w]
    return canvas


def main() -> int:
    OUT.mkdir(parents=True, exist_ok=True)
    report = {"camera": {"fov_deg": 30.0, "distance_m": 6.45}, "fighters": {},
              "stage4_note": "1366x768 is DPR 1.0 with a 1366x768 canvas (verified live on the "
                             "deployed build), so stage 4 = stage 3 there; 1920x1080 is an "
                             "offline simulation at DPR 1.0."}
    for spec in FIGHTERS:
        key = spec["key"]
        raw = load(GODOT / spec["file"])
        h, w = raw.shape[:2]
        bled = bleed_rgb(raw)
        chain = mip_chain(bled)
        x0, y0, x1, y1 = bbox(raw[..., 3])
        pivot_x = (x0 + x1) / 2.0
        sole = spec["sole_frac"]
        boxes = {k: v for k, v in PATCHES[key].items()}

        entry = {
            "drawing": spec["file"],
            "texture_px": [w, h],
            "figure_px": spec["figure_px"],
            "figure_m": spec["figure_m"],
            "mip_levels": len(chain),
            "memory": {
                "base_bytes": w * h * 4,
                "mip_bytes": sum(l.shape[0] * l.shape[1] * 4 for l in chain[1:]),
            },
            "canvases": {},
            "offscreen": {},
        }
        entry["memory"]["total_bytes"] = entry["memory"]["base_bytes"] + entry["memory"]["mip_bytes"]
        entry["memory"]["mip_overhead_pct"] = round(
            100.0 * entry["memory"]["mip_bytes"] / entry["memory"]["base_bytes"], 2)

        for cv in CANVASES:
            ppm = px_per_m(cv["h"])
            s = spec["figure_m"] * ppm / spec["figure_px"]
            tw = max(1, int(round(w * s)))
            th = max(1, int(round(h * s)))
            modes = {
                "nearest": nearest(bled, th, tw),
                "linear": bilinear(bled, th, tw),
                "mipmapped": trilinear(chain, th, tw),
            }
            # Crawl: the same drawing sampled at a scale 0.55 % away, i.e. what the eye sees
            # when the camera dollies by a hair. A filter that resolves the minification
            # barely moves; an aliased tap changes a lot.
            s2 = s * 1.0055
            tw2, th2 = max(1, int(round(w * s2))), max(1, int(round(h * s2)))
            drifts = {
                "nearest": nearest(bled, th2, tw2),
                "linear": bilinear(bled, th2, tw2),
                "mipmapped": trilinear(chain, th2, tw2),
            }
            ref = area_reference(raw, th, tw)
            col = {
                "canvas": [cv["w"], cv["h"]],
                "dpr": cv["dpr"],
                "stage": cv["stage"],
                "screen_px_per_texel": round(s, 4),
                "drawn_size_px": [tw, th],
                "figure_px_on_canvas": round(spec["figure_m"] * ppm, 1),
                "modes": {},
                "reference_area_filtered": {"fringe": fringe(ref)},
            }
            for mode, img in modes.items():
                drift = drifts[mode]
                if drift.shape[:2] != img.shape[:2]:
                    drift = resample_back(drift, img.shape[0], img.shape[1])
                col["modes"][mode] = {
                    "alias": figure_metrics(img, ref, drift),
                    "detail": detail(img),
                    "fringe": fringe(img),
                }
            entry["canvases"][cv["label"]] = col

            # Feature patches, measured at this canvas scale.
            for name, box in boxes.items():
                bx0, by0, bx1, by1 = box
                cw = max(2, int(round((bx1 - bx0) * s)))
                ch = max(2, int(round((by1 - by0) * s)))
                for mode, img in modes.items():
                    px = int(round(bx0 * s))
                    py = int(round(by0 * s))
                    crop = img[py:py + ch, px:px + cw]
                    entry["canvases"][cv["label"]].setdefault("features", {}).setdefault(name, {})[mode] = \
                        patch_metrics(crop)

        # Stage 1: the drawing at native 1:1, for the same features.
        entry["stage1_features"] = {name: patch_metrics(raw[by0:by1, bx0:bx1])
                                    for name, (bx0, by0, bx1, by1) in boxes.items()}

        # Normal-game-size A/B at the Chromebook canvas: whole figure, before vs after, both
        # fighters side by side on the same canvas, drawn at the camera's own projection.
        report["fighters"][key] = entry
        canvas = CANVASES[1]
        ppm = px_per_m(canvas["h"])
        s = spec["figure_m"] * ppm / spec["figure_px"]
        tw, th = max(1, int(round(w * s))), max(1, int(round(h * s)))
        lin_img = bilinear(bled, th, tw)
        mip_img = trilinear(chain, th, tw)
        for suffix, img in (("ship", lin_img), ("mip", mip_img)):
            # Saved with its alpha: the A/B crops the drawing by it and puts it on the plate.
            to_img(img).save(OUT / ("figure_%s_%s.png" % (key, suffix)))

        # Feature close-up sheet: rows = linear / mipmapped, columns = the six features.
        cols = list(boxes.keys())
        cell_w, cell_h = 210, 190
        sheet = Image.new("RGB", (cell_w * len(cols) + 8, 46 + 2 * (cell_h + 24)), (10, 10, 12))
        d = ImageDraw.Draw(sheet)
        d.text((6, 5), "%s IDLE — %dx%d canvas (%.3f px/texel), 4x nearest"
               % (key.upper(), canvas["w"], canvas["h"], s), font=F, fill=(255, 255, 255))
        d.text((6, 24), "top: one linear tap, no mips (what ships).  bottom: trilinear from a "
               "generated mip chain (&mips=1).", font=FT, fill=(170, 170, 180))
        for j, name in enumerate(cols):
            bx0, by0, bx1, by1 = boxes[name]
            cw = max(2, int(round((bx1 - bx0) * s)))
            ch = max(2, int(round((by1 - by0) * s)))
            px, py = int(round(bx0 * s)), int(round(by0 * s))
            for i, mode in enumerate(("linear", "mipmapped")):
                img = lin_img if mode == "linear" else mip_img
                crop = img[py:py + ch, px:px + cw]
                big = to_img(crop).resize((crop.shape[1] * 4, crop.shape[0] * 4), Image.NEAREST)
                big = big.resize((cell_w - 8, cell_h), Image.LANCZOS)
                top = 46 + i * (cell_h + 24)
                sheet.paste(checker(big), (4 + j * cell_w, top))
                d.text((4 + j * cell_w, top + cell_h + 2), name, font=FT, fill=(235, 235, 235))
                d.text((4 + j * cell_w, top + cell_h + 12),
                       "MIP" if mode == "mipmapped" else "SHIP", font=FT,
                       fill=(120, 255, 160) if mode == "mipmapped" else (255, 180, 120))
        sheet.save(OUT / ("features_%s_1366.png" % key))

    # One normal-game-size A/B: both idles at the Chromebook canvas projection (0.702 / 0.677
    # px per texel), drawn on a common ground line, ships on the left, candidate on the right.
    rows = []
    for key in ("feedback", "lickshot"):
        row = []
        for suffix in ("ship", "mip"):
            p = OUT / ("figure_%s_%s.png" % (key, suffix))
            if not p.exists():
                continue
            img = Image.open(p).convert("RGBA")
            bb = img.getchannel("A").getbbox()
            row.append((suffix, img.crop(bb) if bb else img))
        if row:
            rows.append((key, row))
    if rows:
        pad, gap, label_h, head = 16, 30, 34, 52
        col_w = max(c.width for _, row in rows for _, c in row) + pad * 2
        height = head + sum(max(c.height for _, c in row) + label_h for _, row in rows) + 8
        ab = Image.new("RGB", (col_w * 2 + gap + 16, height), (18, 16, 16))
        d = ImageDraw.Draw(ab)
        d.text((8, 6), "IDLE AT NORMAL GAME SIZE - 1366x768 canvas, 1:1 pixels, common ground line",
               font=F, fill=(255, 255, 255))
        d.text((8, 26), "left: ships (one linear tap, no mip chain).  right: &mips=1 "
               "(trilinear, generated chain).  offline composite, live projection.",
               font=FT, fill=(170, 170, 180))
        y = head
        for key, row in rows:
            hmax = max(c.height for _, c in row)
            ground = y + hmax + 6
            d.line([(8, ground), (ab.width - 8, ground)], fill=(90, 78, 60))
            for i, (suffix, c) in enumerate(row):
                x = 16 + i * (col_w + gap) + (col_w - c.width) // 2
                ab.paste(c, (x, ground - c.height), c)
                note = "SHIPS  linear, no mips" if suffix == "ship" else "CANDIDATE  &mips=1"
                d.text((16 + i * (col_w + gap), ground + 3), "%s  %s" % (key.upper(), note),
                       font=FT, fill=(255, 180, 120) if suffix == "ship" else (120, 255, 160))
            y = ground + label_h
        ab.save(OUT / "ab_idle_normal.png")

    (OUT / "ladder.json").write_text(json.dumps(report, indent=2))

    for key, entry in report["fighters"].items():
        print("\n%s  %s  %dx%d  mips %d  base %.2f MB + mips %.2f MB (+%.1f%%)"
              % (key, entry["drawing"], *entry["texture_px"], entry["mip_levels"],
                 entry["memory"]["base_bytes"] / 1048576, entry["memory"]["mip_bytes"] / 1048576,
                 entry["memory"]["mip_overhead_pct"]))
        for label, col in entry["canvases"].items():
            print("  %-32s %.3f px/texel" % (label, col["screen_px_per_texel"]))
            for mode in ("nearest", "linear", "mipmapped"):
                m, f, d = (col["modes"][mode]["alias"], col["modes"][mode]["fringe"],
                           col["modes"][mode]["detail"])
                print("    %-9s alias %.4f  shimmer %.4f  hf %.4f  lap %6.1f  "
                      "sil %6d  edge_luma %.3f  below_scissor %d"
                      % (mode, m["alias_rms"], m.get("shimmer", 0.0), d["hf"], d["lap_var"],
                         m["silhouette_px"], f["edge_luma"], f["below_scissor"]))
            r = col["reference_area_filtered"]["fringe"]
            print("    %-9s area reference: edge_luma %.3f  below_scissor %d"
                  % ("ref", r["edge_luma"], r["below_scissor"]))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

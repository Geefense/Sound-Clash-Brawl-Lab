#!/usr/bin/env python3
"""PART XXXVI Worker A — where the idle loses sharpness (offline stages 1, 2 and 4).

Stage 3 (the live 1280x720 canvas) is measured from a real screenshot by
`p36_idle_live_measure.py`; this script only simulates the plain-2D resamples.

Pipeline modelled, from the code (file:line in ship notes):
  source PNG 1536x1024 (Feedback) / 279x523 (L!ckshot), no mipmaps on import,
  billboard quad drawn at 1.542 m / 1.557 m through a 30 deg lens at 6.45 m, 1280x720
  canvas, so the drawing covers 0.658 / 0.635 screen px per texel before any browser
  scaling. The web canvas (1280x720 backing) is then CSS-stretched to the window:
  1366x768 -> x1.067, 1920x1080 -> x1.5, one bilinear pass.

Blur and jagged edges are separate numbers:
  blur_px   mean 25-75 % width of the strongest luma step in the patch, in pixels.
  hf        mean |luma - 1px blur| over opaque pixels (detail energy).
  lap_var   variance of the Laplacian over opaque pixels (x1000 for legibility).
  steps_2px rows where the alpha silhouette jumps >= 2 px sideways (staircase count).
  edge_rms  RMS of the silhouette edge's second difference (crawl).
"""
from __future__ import annotations

import json
import math
import sys
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

GODOT = Path(__file__).resolve().parents[1]
OUT = GODOT / "qa" / "p36-idle"

FIGHTERS = [
    {
        "key": "feedback",
        "file": "assets/sprites/legacy_feedback/night_grade/idle_01.png",
        "figure_px": 488.0,
        "figure_m": 1.542,
        "sole_frac": 899.0 / 1024.0,
        "anim": "idle",
    },
    {
        "key": "lickshot",
        "file": "assets/sprites/lickshot/idle_celebration_stance_df.png",
        "figure_px": 511.0,
        "figure_m": 1.557,
        "sole_frac": 517.0 / 523.0,
        "anim": "idle",
    },
]

ALPHA = 0.22


def font(size: int):
    for p in ("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",):
        if Path(p).exists():
            return ImageFont.truetype(p, size)
    return ImageFont.load_default()


F, FS, FT = font(15), font(12), font(10)


def load(path: Path) -> np.ndarray:
    return np.asarray(Image.open(path).convert("RGBA"), dtype=np.float32) / 255.0


def bbox(a: np.ndarray) -> tuple[int, int, int, int]:
    m = a >= ALPHA
    r = np.where(m.any(axis=1))[0]
    c = np.where(m.any(axis=0))[0]
    return int(c[0]), int(r[0]), int(c[-1]) + 1, int(r[-1]) + 1


def premult(rgba: np.ndarray) -> np.ndarray:
    out = rgba.copy()
    out[..., :3] *= out[..., 3:4]
    return out


def unpremult(rgba: np.ndarray) -> np.ndarray:
    out = rgba.copy()
    with np.errstate(invalid="ignore", divide="ignore"):
        out[..., :3] = np.where(out[..., 3:4] > 1e-6, out[..., :3] / np.maximum(out[..., 3:4], 1e-6), 0.0)
    return out


def resize(rgba: np.ndarray, size: tuple[int, int], method: str) -> np.ndarray:
    pil = Image.fromarray((np.clip(premult(rgba), 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    res = {"bilinear": Image.BILINEAR, "bicubic": Image.BICUBIC,
           "lanczos": Image.LANCZOS, "nearest": Image.NEAREST}[method]
    return unpremult(np.asarray(pil.resize(size, res), dtype=np.float32) / 255.0)


def luma(rgba: np.ndarray) -> np.ndarray:
    return rgba[..., 0] * 0.2126 + rgba[..., 1] * 0.7152 + rgba[..., 2] * 0.0722


def edge_width(lum: np.ndarray, min_step: float = 0.06, half: int = 8) -> float:
    widths = []
    for y in range(lum.shape[0]):
        row = lum[y]
        if row.size < 3:
            continue
        g = np.abs(np.diff(row))
        x = int(np.argmax(g))
        if g[x] < min_step:
            continue
        lo, hi = max(0, x - half), min(row.size - 1, x + half)
        seg = row[lo:hi + 1]
        top, bot = float(np.max(seg)), float(np.min(seg))
        span = top - bot
        if span < min_step:
            continue
        t = (seg - bot) / span
        a = np.where(t >= 0.25)[0]
        b = np.where(t >= 0.75)[0]
        if len(a) and len(b):
            widths.append(float(b[0] - a[0]))
    return float(np.mean(widths)) if widths else 0.0


def silhouette(alpha: np.ndarray) -> dict:
    lefts = []
    for y in range(alpha.shape[0]):
        row = np.where(alpha[y] >= 0.5)[0]
        if len(row):
            lefts.append(float(row[0]))
    if len(lefts) < 4:
        return {"steps_2px": 0, "edge_rms": 0.0, "rows": len(lefts)}
    left = np.array(lefts)
    d = np.diff(left)
    return {
        "rows": int(len(lefts)),
        "steps_2px": int(np.sum(np.abs(d) >= 2.0)),
        "edge_rms": float(np.sqrt(np.mean(np.diff(left, 2) ** 2))),
    }


def patch_metrics(crop: np.ndarray) -> dict:
    a = crop[..., 3]
    m = a >= 0.9
    lum = luma(crop)
    if m.sum() < 64:
        return {"blur_px": 0.0, "hf": 0.0, "lap_var": 0.0, "sil": silhouette(a)}
    lap = (-4 * lum + np.roll(lum, 1, 0) + np.roll(lum, -1, 0)
           + np.roll(lum, 1, 1) + np.roll(lum, -1, 1))[1:-1, 1:-1]
    mm = m[1:-1, 1:-1]
    pil = Image.fromarray((np.clip(crop, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")
    blur = np.asarray(pil.filter(ImageFilter.GaussianBlur(1.0)), dtype=np.float32) / 255.0
    return {
        "blur_px": round(edge_width(lum), 3),
        "hf": round(float(np.mean(np.abs(luma(blur) - lum)[m])), 4),
        "lap_var": round(float(np.var(lap[mm])) * 1000.0, 3),
        "sil": silhouette(a),
    }


def pick(rgba: np.ndarray) -> dict:
    a = rgba[..., 3]
    x0, y0, x1, y1 = bbox(a)
    fh, fw = y1 - y0, x1 - x0
    hat_h = max(30, int(round(fh * 0.22)))
    band = a[y0:y0 + hat_h]
    cols = np.where((band >= ALPHA).any(axis=0))[0]
    cx = int((cols[0] + cols[-1]) / 2) if len(cols) else (x0 + x1) // 2
    hw = max(70, min(200, int(round(fw * 0.5))))
    hat = (max(0, cx - hw // 2), y0, min(rgba.shape[1], cx + hw // 2), y0 + hat_h)
    mid_top = y0 + int(fh * 0.38)
    mid_h = max(60, int(round(fh * 0.26)))
    mid = a[mid_top:mid_top + mid_h]
    cols = np.where((mid >= ALPHA).any(axis=0))[0]
    if len(cols):
        right, left = int(cols[-1]), int(cols[0])
        side = right if (right - cx) >= (cx - left) else left
        x_start = max(0, side - 100) if side == right else max(0, side - 20)
        jacket = (x_start, mid_top, min(rgba.shape[1], x_start + 120), mid_top + mid_h)
    else:
        jacket = hat
    return {"hat": hat, "jacket": jacket, "figure": (x0, y0, x1, y1)}


def compose_canvas(rgba: np.ndarray, scale: float, sole_frac: float,
                   pivot_x: float, size=(1280, 720), floor_row=637.0, cx=640.0) -> np.ndarray:
    """The drawing on a 1280x720 canvas at `scale` screen px per texel, sole on `floor_row`."""
    canvas = np.zeros((size[1], size[0], 4), dtype=np.float32)
    h, w = rgba.shape[:2]
    tw, th = max(1, int(round(w * scale))), max(1, int(round(h * scale)))
    draw = resize(rgba, (tw, th), "bilinear")
    x = int(round(cx - pivot_x * scale))
    y = int(round(floor_row - sole_frac * th))
    x0, y0 = max(0, x), max(0, y)
    x1, y1 = min(size[0], x + tw), min(size[1], y + th)
    if x1 > x0 and y1 > y0:
        canvas[y0:y1, x0:x1] = draw[y0 - y:y1 - y, x0 - x:x1 - x]
    return canvas


def canvas_crop(canvas: np.ndarray, box_tex, scale: float, sole_frac: float,
                tex_h: float, pivot_x: float, floor_row=637.0, cx=640.0):
    x0, y0, x1, y1 = box_tex
    c0 = int(round(cx + (x0 - pivot_x) * scale))
    c1 = max(c0 + 2, int(round(cx + (x1 - pivot_x) * scale)))
    r0 = int(round(floor_row - (sole_frac - y0 / tex_h) * tex_h * scale))
    r1 = max(r0 + 2, int(round(floor_row - (sole_frac - y1 / tex_h) * tex_h * scale)))
    r0, r1 = max(0, r0), min(canvas.shape[0], r1)
    c0, c1 = max(0, c0), min(canvas.shape[1], c1)
    return canvas[r0:r1, c0:c1]


def to_img(rgba: np.ndarray) -> Image.Image:
    return Image.fromarray((np.clip(rgba, 0, 1) * 255 + 0.5).astype(np.uint8), "RGBA")


def checker(img: Image.Image) -> Image.Image:
    bg = Image.new("RGB", img.size, (44, 44, 50))
    d = ImageDraw.Draw(bg)
    for yy in range(0, img.height, 8):
        for xx in range(0, img.width, 8):
            if (xx // 8 + yy // 8) % 2 == 0:
                d.rectangle([xx, yy, xx + 7, yy + 7], fill=(56, 56, 62))
    bg.paste(img, (0, 0), img)
    return bg


def tile(rgba: np.ndarray, title: str, sub: str, zoom: int, w=300, h=210) -> Image.Image:
    img = to_img(rgba)
    img = img.resize((img.width * zoom, img.height * zoom), Image.NEAREST)
    img = img.resize((w, h), Image.LANCZOS)
    out = Image.new("RGB", (w, h + 32), (14, 14, 16))
    out.paste(checker(img), (0, 0))
    d = ImageDraw.Draw(out)
    d.text((4, h + 2), title, font=FS, fill=(240, 240, 235))
    d.text((4, h + 17), sub, font=FT, fill=(150, 200, 255))
    return out


def main() -> int:
    dist, fov = 6.45, 30.0
    for arg in sys.argv[1:]:
        if arg.startswith("--dist="):
            dist = float(arg.split("=", 1)[1])
        elif arg.startswith("--fov="):
            fov = float(arg.split("=", 1)[1])
    px_per_m = 720.0 / (2.0 * dist * math.tan(math.radians(fov * 0.5)))
    OUT.mkdir(parents=True, exist_ok=True)
    report = {
        "camera": {"fov_deg": fov, "distance_m": dist, "px_per_m_720p": round(px_per_m, 3)},
        "note": "stage 3 (live canvas) comes from p36_idle_live_measure.py on a real screenshot",
        "fighters": {},
    }

    for spec in FIGHTERS:
        rgba = load(GODOT / spec["file"])
        h, w = rgba.shape[:2]
        fig_px = spec["figure_px"]
        scale = (spec["figure_m"] * px_per_m) / fig_px
        patches = pick(rgba)
        x0, y0, x1, y1 = patches["figure"]
        pivot_x = (x0 + x1) / 2.0
        sole_frac = spec["sole_frac"]

        def crop_tex(img, box):
            return img[box[1]:box[3], box[0]:box[2]]

        canvas = compose_canvas(rgba, scale, sole_frac, pivot_x)
        c1366 = resize(canvas, (1366, 768), "bilinear")
        c1920 = resize(canvas, (1920, 1080), "bilinear")
        # best-case 2D filter comparison, same drawn size
        canvas_l = compose_canvas(rgba, scale, sole_frac, pivot_x)  # built with bilinear
        stages = {
            "1_native": {p: crop_tex(rgba, patches[p]) for p in ("hat", "jacket")},
            "2_canvas1280": {p: canvas_crop(canvas, patches[p], scale, sole_frac, float(h), pivot_x)
                             for p in ("hat", "jacket")},
            "4_browser1366": {p: canvas_crop(c1366, patches[p], scale * 1366 / 1280, sole_frac,
                                            float(h), pivot_x, floor_row=637.0 * 1366 / 1280,
                                            cx=640.0 * 1366 / 1280) for p in ("hat", "jacket")},
            "4_browser1920": {p: canvas_crop(c1920, patches[p], scale * 1920 / 1280, sole_frac,
                                            float(h), pivot_x, floor_row=637.0 * 1920 / 1280,
                                            cx=640.0 * 1920 / 1280) for p in ("hat", "jacket")},
        }
        # off-line filter comparison at the drawn size (stage 2's own resample choice)
        for method in ("lanczos", "nearest"):
            cv = np.zeros_like(canvas)
            tw, th = max(1, int(round(w * scale))), max(1, int(round(h * scale)))
            small = resize(rgba, (tw, th), method)
            x = int(round(640 - pivot_x * scale))
            y = int(round(637 - sole_frac * th))
            cv[max(0, y):max(0, y) + th, max(0, x):max(0, x) + tw] = small[:cv.shape[0] - max(0, y), :cv.shape[1] - max(0, x)]
            stages["2_" + method] = {
                p: canvas_crop(cv, patches[p], scale, sole_frac, float(h), pivot_x)
                for p in ("hat", "jacket")}

        meas = {p: {k: patch_metrics(v[p]) for k, v in stages.items()} for p in ("hat", "jacket")}
        report["fighters"][spec["key"]] = {
            "texture": spec["file"],
            "texture_px": [w, h],
            "figure_px": fig_px,
            "figure_m": spec["figure_m"],
            "native_px_per_m": round(fig_px / spec["figure_m"], 2),
            "drawn_px_per_m_720p": round(px_per_m, 2),
            "screen_figure_px_720p": round(spec["figure_m"] * px_per_m, 1),
            "screen_px_per_texel_720p": round(scale, 4),
            "screen_px_per_texel_1366": round(scale * 1366 / 1280, 4),
            "screen_px_per_texel_1920": round(scale * 1920 / 1280, 4),
            "patches_native_px": {k: list(v) for k, v in patches.items()},
            "measurements": meas,
            "stage_sizes": {
                k: {p: [int(v[p].shape[1]), int(v[p].shape[0])] for p in ("hat", "jacket")}
                for k, v in stages.items()
            },
        }

        rows = [
            ("1  NATIVE 1:1 texels", "1_native"),
            ("2  CANVAS 1280x720  %.3f px/texel" % scale, "2_canvas1280"),
            ("2  same size, LANCZOS (best 2D)", "2_lanczos"),
            ("2  same size, NEAREST", "2_nearest"),
            ("4  BROWSER 1366x768  x1.067", "4_browser1366"),
            ("4  BROWSER 1920x1080  x1.5", "4_browser1920"),
        ]
        sheet = Image.new("RGB", (640, 46 + len(rows) * 242), (10, 10, 12))
        d = ImageDraw.Draw(sheet)
        d.text((6, 6), "%s  IDLE  %s  %dx%d  ->  %.0f px figure at 720p"
               % (spec["key"].upper(), spec["file"], w, h, spec["figure_m"] * px_per_m),
               font=F, fill=(255, 255, 255))
        d.text((6, 26), "rows: texels -> plain 2D at drawn size -> browser canvas stretch; "
               "hat and jacket patch, same physical area", font=FT, fill=(170, 170, 170))
        for i, (title, key) in enumerate(rows):
            hat = stages[key]["hat"]
            jac = stages[key]["jacket"]
            sheet.paste(tile(hat, "HAT BRIM", title, 1), (4, 46 + i * 242))
            sheet.paste(tile(jac, "JACKET EDGE", title, 1), (320, 46 + i * 242))
        sheet.save(OUT / ("sheet_%s_stages.png" % spec["key"]))

        # matched normal-size A/B: the canvas crop vs the native texels, same box and scale
        tiles = {}
        for patch in ("hat", "jacket"):
            live = stages["2_canvas1280"][patch]
            native = stages["1_native"][patch]
            target = (int(native.shape[1] * 2), int(native.shape[0] * 2))
            tiles[patch] = (to_img(live).resize(target, Image.LANCZOS),
                            to_img(native).resize(target, Image.NEAREST))
        cell_h = max(t[0].height for t in tiles.values()) + 46
        ab = Image.new("RGB", (700, 2 * cell_h + 34), (10, 10, 12))
        d = ImageDraw.Draw(ab)
        d.text((6, 6), "%s IDLE at normal game size — canvas crop vs the same box at native 1:1"
               % spec["key"].upper(), font=F, fill=(255, 255, 255))
        d.text((6, 21), "both rows enlarged 2x with nearest so the drawn pixels are visible; "
               "top = what the match draws, bottom = the texels", font=FT, fill=(170, 170, 170))
        for j, patch in enumerate(("hat", "jacket")):
            for row_i, (img, note) in enumerate(((tiles[patch][0], "MATCH 1280x720: %.3f px/texel" % scale),
                                                 (tiles[patch][1], "NATIVE TEXELS 1:1"))):
                top = 38 + row_i * cell_h
                ab.paste(checker(img), (6 + j * 340, top))
                d.text((6 + j * 340, top + img.height + 3), note, font=FT, fill=(150, 200, 255))
        ab.save(OUT / ("ab_%s_normal.png" % spec["key"]))

    (OUT / "measure.json").write_text(json.dumps(report, indent=2))
    print(json.dumps(report["fighters"], indent=1))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

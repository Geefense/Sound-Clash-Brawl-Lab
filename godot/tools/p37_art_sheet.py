#!/usr/bin/env python3
"""PART XXXVII Agent 4 — the contact sheet, at real game size, with reserved label space.

Rewritten after a first pass showed drawings overlapping their labels: cells are now sized for
the widest and tallest drawing on the sheet (K's 1536x1024 palm is 437 px wide at match scale,
the 1024x1536 knee lift is 437 px tall) and every label lives in a band of its own.

The text is ASCII only: the bundled default PIL font has no middle dot or en dash, and those
glyphs were silently dropped on the first pass.

OFFLINE COMPOSITION from the active PNGs at 222.2 px/m (1366x768 camera). No engine.
"""
from __future__ import annotations

import json
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
OUT = os.path.join(GODOT, "qa", "p37-art")

PX_PER_M = 768.0 / (2.0 * 6.45 * np.tan(np.deg2rad(15.0)))   # 222.22 px/m at 768 tall
BG = (26, 28, 36)
PANEL = (34, 37, 47)
INK = (234, 236, 242)
DIM = (154, 160, 176)
SAND = (214, 178, 110)

FONT = ImageFont.load_default(size=14)
FONT_S = ImageFont.load_default(size=12)
FONT_L = ImageFont.load_default(size=19)

COLS, CELL_W, LABEL_H, FIG_H, FOOT_H = 3, 760, 46, 456, 58


def load_scaled(path: str, px_per_m: float):
    im = Image.open(os.path.join(GODOT, path)).convert("RGBA")
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    box = (max(0, int(xs.min()) - 4), max(0, int(ys.min()) - 4),
           min(im.width, int(xs.max()) + 5), min(im.height, int(ys.max()) + 5))
    im = im.crop(box)
    factor = PX_PER_M / px_per_m
    size = (max(1, int(round(im.width * factor))), max(1, int(round(im.height * factor))))
    return im.resize(size, Image.LANCZOS), factor, box


def main() -> int:
    with open(os.path.join(OUT, "measurements.json")) as fh:
        meas = json.load(fh)
    rows = meas["drawings"]
    cell_h = LABEL_H + FIG_H + FOOT_H
    n_rows = (len(rows) + COLS - 1) // COLS
    sheet = Image.new("RGBA", (COLS * CELL_W, n_rows * cell_h + 72), BG)
    d = ImageDraw.Draw(sheet)
    d.text((16, 12), "FEEDBACK - every drawing the 2D match binds, at game size "
                     "(1366x768 camera, 222.2 px/m)", font=FONT_L, fill=INK)
    d.text((16, 38), "OFFLINE COMPOSITION of the active PNGs. Sand line = the drawn sole. "
                     "Each drawing is scaled by 222.2 / its own authored px/m, so no drawing is "
                     "resampled to a common canvas. Cells are 760 px wide because K's palm drawing "
                     "carries a 1000 px arm span at game size.", font=FONT_S, fill=DIM)
    for i, e in enumerate(rows):
        x0 = (i % COLS) * CELL_W
        y0 = 72 + (i // COLS) * cell_h
        d.rectangle([x0 + 5, y0 + 4, x0 + CELL_W - 5, y0 + cell_h - 4], fill=PANEL)
        d.text((x0 + 18, y0 + 10), e["role"], font=FONT, fill=INK)
        d.text((x0 + 18, y0 + 27), "%s  |  %dx%d  |  %s px/m" % (
            e["file"], e["canvas"][0], e["canvas"][1], ("%.1f" % e["authored_px_per_m"])),
            font=FONT_S, fill=DIM)
        im, _, _ = load_scaled(e["path"].replace("res://", ""), e["authored_px_per_m"])
        sole = y0 + LABEL_H + FIG_H
        x = x0 + max(10, (CELL_W - im.width) // 2)
        sheet.alpha_composite(im, (x, sole - im.height))
        d.line([(x0 + 16, sole), (x0 + CELL_W - 16, sole)], fill=SAND, width=2)
        d.text((x0 + 16, sole + 5), "sand (the drawing's own sole row)", font=FONT_S, fill=SAND)
        d.text((x0 + 16, sole + 22), "%.2f m body (%d px) -> %.0f px on a 768-tall canvas" % (
            e["drawn_height_m"], e["alpha_box"]["h"], e["on_screen_h_1366x768_px"]),
            font=FONT_S, fill=INK)
        d.text((x0 + 16, sole + 37), "%s" % e["timing"][:64], font=FONT_S, fill=(198, 202, 216))
    sheet.convert("RGB").save(os.path.join(OUT, "contact_sheet.png"))
    print("contact_sheet.png", sheet.size, "%.1f MB" % (os.path.getsize(
        os.path.join(OUT, "contact_sheet.png")) / 1e6))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

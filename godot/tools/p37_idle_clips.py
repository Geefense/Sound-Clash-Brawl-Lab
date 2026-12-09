#!/usr/bin/env python3
"""PART XXXVII — the idle A/B clips for `&groove=1`.

Reads the engine's own 60 Hz samples (`qa/p37-idle/curve_60hz.json`, written by
`tools/p37_groove_check.gd`) and composites the SHIPPED idle drawing twice per frame:

  left  = the flag off: the drawing at the live match scale, untouched;
  right = `&groove=1`: the same drawing with the engine's own squash applied about its
          measured sole row (so the shoes stay on the line).

Everything is at the real match scale — 208.3 px per metre at 720p, i.e. 0.658 screen px per
Feedback texel and 0.633 per L!ckshot texel — over the Night Stage Wide plate, cropped around
the same body in both panels. The plate is a flat stand-in for the 3D camera: this shows the
motion and the pixels, not the perspective.

Usage (from `godot/`):
    /workspace/chats/d924746c0cb94ad7ed05ab41/.venv/bin/python tools/p37_idle_clips.py
"""
from __future__ import annotations

import json
import os

from PIL import Image, ImageDraw

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
QA = os.path.join(ROOT, "qa", "p37-idle")
CLIPS = os.path.join(QA, "clips")

PX_PER_M = 208.3              # live 2D camera at 1280x720 (2 * 6.45 m * tan(15 deg) over 720 px)
GROUND_Y = 600                # the fighting floor in that framing

FIGHTERS = {
    "feedback": {
        "file": "assets/sprites/legacy_feedback/night_grade/idle_01.png",
        "px_per_m": 488.0 / 1.542,
        "sole": 899.0 / 1024.0,
        "label": "FEEDBACK",
    },
    "lickshot": {
        "file": "assets/sprites/lickshot/idle_celebration_stance_df.png",
        "px_per_m": 512.0 / 1.557,
        "sole": 517.0 / 523.0,
        "label": "L!CKSHOT",
    },
}

PANEL_W, PANEL_H = 300, 430
GROUND_IN_PANEL = 350
FPS = 30
SECONDS = 4.0


def load_curve() -> list[float]:
    with open(os.path.join(QA, "curve_60hz.json"), "r", encoding="utf-8") as fh:
        data = json.load(fh)
    return [float(row["squash"]) for row in data["samples"]]


def alpha_box(im: Image.Image) -> tuple[int, int, int, int]:
    return im.getchannel("A").point(lambda v: 255 if v > 56 else 0).getbbox()


def plate_window(cx: int) -> Image.Image:
    """Night Stage Wide at 720p, cropped to the panel window with the floor in place."""
    plate = Image.open(os.path.join(ROOT, "assets/stages/stage_night_wide.png")).convert("RGB")
    if plate.size != (1280, 720):
        plate = plate.resize((1280, 720), Image.LANCZOS)
    top = GROUND_Y - GROUND_IN_PANEL
    left = max(0, min(plate.width - PANEL_W, cx - PANEL_W // 2))
    return plate.crop((left, top, left + PANEL_W, top + PANEL_H)).copy()


def panel(bg: Image.Image, body: Image.Image, sole_frac: float, squash: float) -> Image.Image:
    out = bg.copy()
    h = max(1, round(body.height * squash))
    drawn = body if h == body.height else body.resize((body.width, h), Image.LANCZOS)
    sole_y = round(sole_frac * drawn.height)
    x = (PANEL_W - drawn.width) // 2
    out.paste(drawn, (x, GROUND_IN_PANEL - sole_y), drawn)
    return out


def decorate(strip: Image.Image, left_label: str, right_label: str, note: str) -> None:
    d = ImageDraw.Draw(strip)
    d.line([(PANEL_W, 0), (PANEL_W, PANEL_H)], fill=(90, 84, 96))
    d.line([(0, GROUND_IN_PANEL), (PANEL_W * 2, GROUND_IN_PANEL)], fill=(126, 108, 88))
    d.text((8, 6), left_label, fill=(240, 232, 214))
    d.text((PANEL_W + 8, 6), right_label, fill=(240, 232, 214))
    d.text((8, PANEL_H - 16), note, fill=(240, 232, 214))


def build(key: str, spec: dict, curve: list[float]) -> None:
    src = Image.open(os.path.join(ROOT, spec["file"])).convert("RGBA")
    px_per_texel = PX_PER_M / spec["px_per_m"]
    body = src.resize((max(1, round(src.width * px_per_texel)),
                       max(1, round(src.height * px_per_texel))), Image.LANCZOS)
    bbox = alpha_box(src)
    cx = round((bbox[0] + bbox[2]) / 2 * px_per_texel)
    bg = plate_window(cx)

    os.makedirs(CLIPS, exist_ok=True)
    samples = curve[::2][: int(FPS * SECONDS)]
    frames = []
    for i, squash in enumerate(samples):
        strip = Image.new("RGB", (PANEL_W * 2, PANEL_H), (12, 10, 14))
        strip.paste(panel(bg, body, spec["sole"], 1.0), (0, 0))
        strip.paste(panel(bg, body, spec["sole"], squash), (PANEL_W, 0))
        decorate(strip, "FLAG OFF (shipped)", "&groove=1 (candidate)",
                 "%.2f s   scale %.4f" % (i / FPS, squash))
        frames.append(strip)
    # One shared 48-colour palette for the whole clip: the plates and the drawing are flat
    # enough that no dithering is needed, and it keeps a 120-frame 1:1 clip inside a few MB.
    pal = frames[0].quantize(colors=48, method=Image.MEDIANCUT)
    pal_frames = [f.quantize(palette=pal, dither=Image.NONE) for f in frames]
    gif = os.path.join(CLIPS, "%s_idle_ab.gif" % key)
    pal_frames[0].save(gif, save_all=True, append_images=pal_frames[1:], duration=int(1000 / FPS),
                       loop=0, optimize=True, disposal=1)
    print("wrote %s (%d frames, %.1f MB)" % (gif, len(frames), os.path.getsize(gif) / 1e6))

    # One still at the compressed extreme, at 1:1, plus a 3x nearest-neighbour close-up of the
    # same panels so the squash can be seen on the pixels.
    i_min = min(range(len(samples)), key=lambda i: samples[i])
    strip = Image.new("RGB", (PANEL_W * 2, PANEL_H), (12, 10, 14))
    strip.paste(panel(bg, body, spec["sole"], 1.0), (0, 0))
    strip.paste(panel(bg, body, spec["sole"], samples[i_min]), (PANEL_W, 0))
    decorate(strip, "FLAG OFF", "&groove=1  scale %.4f" % samples[i_min],
             "compressed extreme, frame %d" % i_min)
    still = os.path.join(CLIPS, "%s_idle_still.png" % key)
    strip.save(still)
    print("wrote %s" % still)

    # Close-up: the drawing's own alpha box in panel coordinates, 3x nearest neighbour.
    x0 = (PANEL_W - body.width) // 2 + round(bbox[0] * px_per_texel) - 6
    x1 = (PANEL_W - body.width) // 2 + round(bbox[2] * px_per_texel) + 6
    top = GROUND_IN_PANEL - round(spec["sole"] * body.height) + round(bbox[1] * px_per_texel) - 4
    bottom = GROUND_IN_PANEL + 6
    zooms = []
    for dx in (0, PANEL_W):
        crop = strip.crop((x0 + dx, top, x1 + dx, bottom))
        zooms.append(crop.resize((crop.width * 3, crop.height * 3), Image.NEAREST))
    z = Image.new("RGB", (zooms[0].width * 2 + 10, zooms[0].height), (12, 10, 14))
    z.paste(zooms[0], (0, 0))
    z.paste(zooms[1], (zooms[0].width + 10, 0))
    zpath = os.path.join(CLIPS, "%s_idle_closeup_3x.png" % key)
    z.save(zpath)
    print("wrote %s" % zpath)


def main() -> None:
    curve = load_curve()
    print("curve: %d samples, scale %.6f .. %.6f" % (len(curve), min(curve), max(curve)))
    for key, spec in FIGHTERS.items():
        build(key, spec, curve)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Compose a tick-review strip from `box_hold_probe.gd`'s JSON (PART W, 2026-12-07).

One tile per logged frame: the ACTUAL displayed texture the probe resolved, with the combat
tick, authored tick, animation name, file name and the attacker's hitstop counter printed
under it. The drawings are the real PNGs at their own aspect; only the height is normalised
so a 1024x1536 knee lift and a 1536x1024 contact sit in the same strip. This is a review
composite of the drawing the match chose — not a rendered frame of the arena.

Run:
    /workspace/chats/<chat>/.venv/bin/python tools/box_hold_strip.py \
        --json qa/p31-box/hit.json --out qa/p31-box/box_hit_ticks5-13.png \
        --title "BOX HIT — plant 6-8, palm 9, frozen through hitstop 6"
"""
import argparse
import json
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
TILE_W = 150
TILE_H = 210
PAD = 6
LABEL_H = 54
BG = (24, 24, 28)
FG = (236, 236, 240)
DIM = (168, 168, 176)
ACCENT = (255, 196, 92)
FROZEN = (120, 220, 160)
MISSING = (255, 120, 120)


def _font(size: int):
    for path in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
    ):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def _fit(path: str) -> Image.Image:
    img = Image.open(path).convert("RGBA")
    ratio = min((TILE_W - 2 * PAD) / img.width, (TILE_H - 2 * PAD) / img.height)
    return img.resize((max(1, int(img.width * ratio)), max(1, int(img.height * ratio))),
                      Image.LANCZOS)


def main() -> int:
    ap = argparse.ArgumentParser()
    ap.add_argument("--json", required=True)
    ap.add_argument("--out", required=True)
    ap.add_argument("--title", default="")
    args = ap.parse_args()

    with open(args.json, "r", encoding="utf-8") as fh:
        data = json.load(fh)
    rows = data["rows"]
    summary = data["summary"]

    width = max(TILE_W * len(rows), 620)
    height = TILE_H + LABEL_H + 34
    sheet = Image.new("RGBA", (width, height), BG)
    draw = ImageDraw.Draw(sheet)
    small, tiny = _font(13), _font(11)

    draw.text((8, 6), args.title or "BOX ticks", font=_font(15), fill=ACCENT)
    draw.text((8, 24),
              "hit=%s  damage=%d  hp %d→%d  spacing %d px  night=%s  starts=%s"
              % (summary["hit"], summary["damage"], summary["p2_hp_before"],
                 summary["p2_hp_after"], summary["spacing_px"],
                 summary["night_painted"], summary["starts"]),
              font=tiny, fill=DIM)

    for i, row in enumerate(rows):
        x = i * TILE_W
        tex = row["texture"]
        path = os.path.join(GODOT, "assets/sprites/legacy_feedback/night_grade", tex)
        if tex and os.path.exists(path):
            art = _fit(path)
            sheet.paste(art, (x + (TILE_W - art.width) // 2,
                              LABEL_H + TILE_H - PAD - art.height), art)
            colour = FG
        else:
            draw.rectangle([x + PAD, LABEL_H + PAD, x + TILE_W - PAD, LABEL_H + TILE_H - PAD],
                           outline=MISSING)
            colour = MISSING
        frozen = int(row["hitstop"]) > 0
        border = FROZEN if frozen else (70, 70, 78)
        draw.rectangle([x + 1, LABEL_H + 1, x + TILE_W - 2, LABEL_H + TILE_H - 2], outline=border)
        y = LABEL_H + TILE_H + 3
        draw.text((x + 5, y),
                  "tick %d  (authored %d)" % (row["attack_tick"], row["authored"]),
                  font=small, fill=FG)
        draw.text((x + 5, y + 16), row["anim"], font=tiny, fill=DIM)
        draw.text((x + 5, y + 29), tex or "(none)", font=tiny, fill=colour)
        draw.text((x + 5, y + 42),
                  "hitstop %d" % row["hitstop"],
                  font=tiny, fill=FROZEN if frozen else DIM)

    os.makedirs(os.path.dirname(args.out) or ".", exist_ok=True)
    sheet.convert("RGB").save(args.out, optimize=True)
    print("wrote %s (%d rows, %dx%d)" % (args.out, len(rows), width, height))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

#!/usr/bin/env python3
"""Compose the review stills for the pitcher-BOX pass: the three labelled timing strips, the
1.00x tick sheets for A and B, and the tick-9 lighting before/after.

WHAT THESE ARE — and are not
----------------------------
There is no GPU in this workspace (no libGL/X), so Godot cannot render a frame here. These images
are therefore COMPOSITES: the shipped paintings and the shipped sprite PNGs, placed with the
scene's own camera maths (30 deg at 4.56 m, 1280x720, `PITCHER_PIXEL_SIZE` / `PIXEL_SIZE`, the
authored pivots and the per-frame anchors), with the contact shadow drawn as two soft ellipses
from the same per-pose anchors and opacities the scene uses. They are not screenshots of the Web
build. The live preview link is the real render; these stills are for measuring and for reading
the timing at a glance.

Layouts
-------
  * qa/box_timing_<variant>.png  — five cells, one per DRAWING, each labelled with the drawing's
    zero-based authored tick range, which shoe carries the weight, and where the lead sole is.
  * qa/box_1x_A.png / _B.png     — one cell per authored tick (0…30) at 1.00x, so the 9 startup
    ticks and B's two-tick stride can be counted instead of guessed.
  * qa/night_painted_lit_tick9_before_after.png — the same tick-9 contact frame, lit=0 beside
    lit=1, at the same camera size, plus a 1:1 detail of the palm and the Clarks.

Run:  ~/.venvs/img/bin/python tools/box_pose_strips.py
Requires numpy and Pillow.
"""

import json
import os

from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
FRAME_DIR = os.path.join(GODOT, "assets/sprites/legacy_feedback")
GRADE_DIR = os.path.join(FRAME_DIR, "night_grade")
PLATE = os.path.join(GODOT, "assets/stages/stage_night_painted_booth95.png")
OUT_DIR = os.path.join(GODOT, "qa")

VIEW_W, VIEW_H = 1280, 720
FOV = 30.0
CAM_DISTANCE = 4.56
CAM_HEIGHT = 1.0
REFERENCE_HEIGHT_M = 1.542
PITCHER_PX = REFERENCE_HEIGHT_M / 1204.0
PACK_PX = REFERENCE_HEIGHT_M / 488.0
## Screen pixels per metre at the fighters' plane: 360 / (tan(15 deg) * 4.56) = 294.7.
PX_PER_M = (VIEW_H * 0.5) / (0.2679491924311227 * CAM_DISTANCE)
## The pivot (the authored sole) lands on world y 0, which is this screen row.
GROUND_ROW = VIEW_H * 0.5 + CAM_HEIGHT * PX_PER_M

FRAMES = [
    ("box_01_knee_lift.png", 424.0, 1406.0, PITCHER_PX),
    ("box_02_stride_out.png", 220.0, 1351.0, PITCHER_PX),
    ("box_03_plant.png", 218.5, 1356.0, PITCHER_PX),
    # 2026-11-30: the pre-contact drawing, between the plant and the palm contact.
    ("box_03b_precontact.png", 740.5, 743.0, REFERENCE_HEIGHT_M / 433.0),
    ("box_04_contact.png", 901.0, 898.0, PACK_PX),
    ("box_05_followthrough.png", 912.0, 900.0, PACK_PX),
]
VARIANTS = {"3222": [3, 2, 2, 2], "4212": [4, 2, 1, 2], "4311": [4, 3, 1, 1]}
LABEL = {"3222": "A · 3222", "4212": "B · 4212", "4311": "F · 4311 (fallback)"}

INK = (245, 240, 228)
DIM = (176, 172, 158)
GOLD = (255, 219, 82)
PANEL = (12, 10, 18)


def font(size, bold=True):
    """The project's own display font, so a composite's captions match the HUD's."""
    for path in (os.path.join(GODOT, "assets/fonts/ChakraPetch-Bold.ttf"),
                 "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"):
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def plate():
    img = Image.open(PLATE).convert("RGB")
    return img.resize((VIEW_W, VIEW_H), Image.LANCZOS)


def place(base, name, pivot_x, pivot_y, px, graded=True, shadow=None):
    """Draw one sprite frame on `base` exactly where the scene's camera puts it."""
    path = os.path.join(GRADE_DIR if graded else FRAME_DIR, name)
    spr = Image.open(path).convert("RGBA")
    scale = px * PX_PER_M           # screen pixels per sprite texel
    w = max(1, int(round(spr.width * scale)))
    h = max(1, int(round(spr.height * scale)))
    spr = spr.resize((w, h), Image.LANCZOS)
    # Texture pixel (pivot_x, pivot_y) sits on world (0, 0) → screen (VIEW_W/2, GROUND_ROW).
    left = int(round(VIEW_W * 0.5 - pivot_x * scale))
    top = int(round(GROUND_ROW - pivot_y * scale))
    out = base.copy()
    if shadow is not None:
        layer = Image.new("RGBA", out.size, (0, 0, 0, 0))
        draw = ImageDraw.Draw(layer)
        for length_m, opacity in shadow:
            length = length_m * PX_PER_M
            box = [VIEW_W * 0.5 - length * 0.5, GROUND_ROW - length * 0.21,
                   VIEW_W * 0.5 + length * 0.5, GROUND_ROW + length * 0.21]
            # A hand-rolled soft ellipse: concentric passes, darkest in the middle.
            steps = 7
            for i in range(steps):
                t = i / (steps - 1)
                inset = (1.0 - t) * 0.0 + t * 0.16
                b = [box[0] + (box[2] - box[0]) * inset * 0.5,
                     box[1] + (box[3] - box[1]) * inset * 0.5,
                     box[2] - (box[2] - box[0]) * inset * 0.5,
                     box[3] - (box[3] - box[1]) * inset * 0.5]
                alpha = int(255 * float(opacity) * (1.0 - t) ** 1.4)
                draw.ellipse(b, fill=(18, 12, 8, alpha))
        out = Image.alpha_composite(out.convert("RGBA"), layer)
    out = out.convert("RGBA")
    out.alpha_composite(spr, (left, top))
    return out.convert("RGB")


def crop_around(frame, box_w, box_h, centre_y):
    left = int(VIEW_W * 0.5 - box_w * 0.5)
    top = int(max(0, min(VIEW_H - box_h, centre_y - box_h * 0.55)))
    return frame.crop((left, top, left + box_w, top + box_h))


def shadow_for(measure, index):
    sole = float(measure["frames"][index]["lead_sole_width_m"])
    core = max(sole * 1.45, 0.26)
    return [(core, 0.55), (core * 2.6, 0.16)]


def strip(variant, measure, ticks):
    cell_w, cell_h = 340, 460
    label_h = 108
    pad = 14
    total_w = pad + len(FRAMES) * (cell_w + pad)
    height = 92 + pad + cell_h + label_h + pad
    sheet = Image.new("RGB", (total_w, height), PANEL)
    draw = ImageDraw.Draw(sheet)
    title = font(26)
    body = font(15)
    small = font(13, False)
    draw.text((pad, 22), "PITCHER BOX · TIMING %s" % LABEL[variant], font=title, fill=GOLD)
    draw.text((pad, 58),
              "9 startup ticks, palm contact on tick 9, 4 active, 18 recovery - same drawings, "
              "only the holds change.", font=small, fill=DIM)

    start = 0
    for i, (name, px_x, px_y, px) in enumerate(FRAMES):
        held = ticks[i] if i < 4 else (4 if i == 4 else 18)
        frame = place(plate(), name, px_x, px_y, px, graded=True,
                      shadow=shadow_for(measure, i))
        cell = crop_around(frame, cell_w, cell_h, int(GROUND_ROW - 215))
        x = pad + i * (cell_w + pad)
        sheet.paste(cell, (x, 92 + pad))
        draw.rectangle([x, 92 + pad, x + cell_w, 92 + pad + cell_h], outline=(60, 54, 70))

        info = measure["frames"][i]
        lead = info["lead_shoe"]
        bear = info["weight_bearing"]
        lead_txt = ("lead sole DOWN" if lead["touching"]
                    else "lead sole %.1f cm up" % (lead["gap_m"] * 100.0))
        lines = [
            (name.replace(".png", ""), INK, small),
            ("ticks %d-%d · %d tick%s" % (start, start + held - 1, held, "" if held == 1 else "s"),
             GOLD, body),
            ("weight: %s shoe (x %+.2f m)" % ("LEAD" if lead and bear["centre_px"] == lead["centre_px"] else "REAR",
                                              bear["anchor_x_m"]), INK, small),
            (lead_txt, (255, 150, 120) if not lead["touching"] else (150, 235, 170), small),
        ]
        for k, (text, colour, f) in enumerate(lines):
            draw.text((x + 4, 92 + pad + cell_h + 8 + k * 22), text, font=f, fill=colour)
        start += held
    return sheet


def tick_sheet(variant, measure, ticks):
    """One cell per authored tick at 1.00x: the loop the owner will actually watch."""
    drawing_for_tick = []
    for i in range(6):
        held = ticks[i] if i < 4 else (4 if i == 4 else 18)
        drawing_for_tick += [i] * held
    cell = 156
    cell_crop_w, cell_crop_h = 340, 470
    cols = 16
    rows = (len(drawing_for_tick) + cols - 1) // cols
    pad = 10
    width = pad + cols * (cell + pad)
    height = 96 + rows * (cell + 58) + pad
    sheet = Image.new("RGB", (width, height), PANEL)
    draw = ImageDraw.Draw(sheet)
    draw.text((pad, 20), "PITCHER BOX · %s · 1.00× FULL MATCH, FX OFF" % LABEL[variant],
              font=font(24), fill=GOLD)
    draw.text((pad, 56),
              "one cell per authored 60 Hz tick, 0...30 · startup 0-8 · active 9-12 · recovery 13-30",
              font=font(13, False), fill=DIM)
    base = plate()
    for t, index in enumerate(drawing_for_tick):
        name, px_x, px_y, px = FRAMES[index]
        if t == 0 or drawing_for_tick[t - 1] != index:
            frame = place(base, name, px_x, px_y, px, graded=True, shadow=shadow_for(measure, index))
            cellimg = crop_around(frame, cell_crop_w, cell_crop_h, int(GROUND_ROW - 215)).resize((cell, cell + 6), Image.LANCZOS)
        col = t % cols
        row = t // cols
        x = pad + col * (cell + pad)
        y = 92 + row * (cell + 58)
        sheet.paste(cellimg, (x, y))
        band = (150, 235, 170) if t >= 13 else ((255, 190, 90) if t >= 9 else (200, 200, 255))
        draw.rectangle([x, y, x + cell, y + cell + 6], outline=band)
        draw.text((x + 2, y + cell + 10), "t%d · %s" % (t, name.replace("box_0", "").replace(".png", "")),
                  font=font(12, False), fill=INK)
    return sheet


def before_after(measure):
    name, px_x, px_y, px = FRAMES[4]          # box_04_contact, authored tick 9
    shadow = shadow_for(measure, 4)
    base = plate()
    before = place(base, name, px_x, px_y, px, graded=False, shadow=shadow)
    after = place(base, name, px_x, px_y, px, graded=True, shadow=shadow)
    pad = 16
    width = VIEW_W * 2 + pad * 3
    height = VIEW_H + 132 + pad
    sheet = Image.new("RGB", (width, height), PANEL)
    draw = ImageDraw.Draw(sheet)
    draw.text((pad, 20), "FEEDBACK ON THE PAINTED NIGHT · box_04_contact · authored tick 9 · HUD hidden",
              font=font(26), fill=GOLD)
    draw.text((pad, 56),
              "left: lit=0 (delivery PNG) · right: lit=1 (Night grade: thin feathered rim, "
              "Clarks cap + sand bounce, per-pose contact shadow)",
              font=font(14, False), fill=DIM)
    sheet.paste(before, (pad, 92))
    sheet.paste(after, (VIEW_W + pad * 2, 92))
    draw.text((pad + 8, 100), "LIT=0", font=font(20), fill=(255, 255, 255))
    draw.text((VIEW_W + pad * 2 + 8, 100), "LIT=1", font=font(20), fill=(255, 255, 255))
    for img, x in ((before, pad), (after, VIEW_W + pad * 2)):
        draw.rectangle([x, 92, x + VIEW_W, 92 + VIEW_H], outline=(70, 64, 82))

    # 1:1 detail of the palm and the Clarks: the two places the grade is for.
    detail = Image.new("RGB", (width, 300), PANEL)
    d2 = ImageDraw.Draw(detail)
    d2.text((pad, 8), "1:1 detail · palm (rim refused) and Clarks (highlights capped, warm bounce)",
            font=font(16), fill=GOLD)
    palm_box = (int(VIEW_W * 0.5 + 120), 200, int(VIEW_W * 0.5 + 420), 380)
    shoe_box = (int(VIEW_W * 0.5 - 120), 560, int(VIEW_W * 0.5 + 180), 700)
    for i, (img, x) in enumerate(((before, pad), (after, VIEW_W + pad * 2))):
        detail.paste(img.crop(palm_box).resize((300, 180), Image.LANCZOS), (x, 34))
        detail.paste(img.crop(shoe_box).resize((300, 140), Image.LANCZOS), (x + 320, 34))
        d2.text((x, 220), "lit=0" if i == 0 else "lit=1", font=font(14), fill=INK)
    out = Image.new("RGB", (width, height + 300), PANEL)
    out.paste(sheet, (0, 0))
    out.paste(detail, (0, height))
    return out


def main():
    measure = json.load(open(os.path.join(OUT_DIR, "box_pose_measure.json")))
    os.makedirs(OUT_DIR, exist_ok=True)
    for variant, ticks in VARIANTS.items():
        img = strip(variant, measure, ticks)
        path = os.path.join(OUT_DIR, "box_timing_%s.png" % variant)
        img.save(path, optimize=True)
        print("wrote", os.path.relpath(path, GODOT), img.size)
    for variant in ("3222", "4212"):
        img = tick_sheet(variant, measure, VARIANTS[variant])
        path = os.path.join(OUT_DIR, "box_1x_%s.png" % ("A" if variant == "3222" else "B"))
        img.save(path, optimize=True)
        print("wrote", os.path.relpath(path, GODOT), img.size)
    img = before_after(measure)
    path = os.path.join(OUT_DIR, "night_painted_lit_tick9_before_after.png")
    img.save(path, optimize=True)
    print("wrote", os.path.relpath(path, GODOT), img.size)


if __name__ == "__main__":
    main()

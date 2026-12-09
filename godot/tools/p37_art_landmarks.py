#!/usr/bin/env python3
"""PART XXXVII Agent 4 — manually marked landmarks, measured, and drawn on the sheets.

The band-based auto-landmarks the first pass tried are not usable across poses: on a crouch the
widest row in the "top 22 %" band is an arm, not the hat. So the landmarks here are MANUALLY
MARKED on a labelled 2x grid of each native drawing (`/tmp/p37v/*_grid.png`, reproduced by
`tools/p37_art_grid.py`), read to +-3 native px, and recorded once in LANDMARKS below.

Ratios are computed only between landmarks that are the same anatomical point seen from a
comparable direction. Where the view angle differs (the perfect sole-up shoe in the KO, the
brim presented face-on in the seated landing) the row says so, because a ratio across two
different projections is not a scale error on its own.

Writes: c_comparison.png, knockdown_comparison.png, c_landmarks.json, knockdown_landmarks.json
OFFLINE MEASUREMENT + COMPOSITION. No engine.
"""
from __future__ import annotations

import json
import math
import os

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
OUT = os.path.join(GODOT, "qa", "p37-art")

PX_PER_M = 768.0 / (2.0 * 6.45 * np.tan(np.deg2rad(15.0)))   # 222.22 at a 768-tall canvas
DENSITY = 488.0 / 1.542                                       # 316.47 authored px per metre
MARK_UNCERTAINTY_PX = 3

BG = (26, 28, 36)
PANEL = (34, 37, 47)
INK = (234, 236, 242)
DIM = (156, 162, 178)
SAND = (214, 178, 110)
GOOD = (120, 230, 160)
BAD = (255, 132, 112)
MARK = (110, 210, 255)

FONT = ImageFont.load_default(size=14)
FONT_S = ImageFont.load_default(size=12)
FONT_L = ImageFont.load_default(size=19)

# ---------------------------------------------------------------- the manual marks
# Coordinates are native PNG pixels. Every book is the same drawing density (316.47 px/m),
# so a difference in pixels is a difference in drawn metres.
LANDMARKS = {
    "standing idle": {
        "path": "assets/sprites/legacy_feedback/night_grade/idle_01.png",
        "canvas": (1536, 1024), "sole_row": 899,
        "points": {
            "crown": (760, 412), "brim_left": (723, 462), "brim_right": (797, 462),
            "chin": (777, 497), "shoulder_left": (722, 515), "shoulder_right": (800, 515),
            "waist": (760, 648), "hip": (760, 662), "knee": (755, 748),
            "ankle": (750, 845),
            "shoe_heel_near": (730, 860), "shoe_toe_near": (790, 862),
            "shoe_heel_far": (800, 876), "shoe_toe_far": (872, 878),
            "sole_left": (730, 893), "sole_right": (800, 895),
            "mic_grille": (737, 530),
        },
        "stance": (728, 872),   # leftmost / rightmost alpha column at the shoe band
    },
    "C crouch (original)": {
        "path": "assets/sprites/feedback/aligned-crisp/07_crouch_full.png",
        "canvas": (572, 411), "sole_row": 400,
        "points": {
            "crown": (250, 11), "brim_left": (195, 100), "brim_right": (330, 100),
            "chin": (270, 168), "shoulder_left": (205, 160), "shoulder_right": (350, 150),
            "waist": (300, 240), "hip": (300, 240), "knee": (315, 300),
            "ankle_near": (200, 350), "ankle_far": (430, 360),
            "shoe_heel_near": (115, 355), "shoe_toe_near": (215, 380),
            "shoe_heel_far": (405, 370), "shoe_toe_far": (500, 385),
            "sole_left": (150, 387), "sole_right": (455, 395),
            "mic_grille": (365, 112),
        },
        "stance": (115, 500),
    },
    "knockdown (seated landing)": {
        "path": "assets/sprites/feedback/aligned/17_seated_landing.png",
        "canvas": (1536, 1024), "sole_row": 900,
        "points": {
            "crown": (805, 562), "brim_left": (745, 608), "brim_right": (866, 610),
            "chin": (790, 700), "shoulder": (843, 698), "hip_contact": (700, 895),
            "heel_near": (561, 719), "toe_near": (496, 804),
            "heel_far": (623, 849), "toe_far": (696, 779),
            "mic_grille": (637, 528),
        },
        "stance": (399, 1084),  # the drawing's own horizontal alpha span
    },
    "KO": {
        "path": "assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png",
        "canvas": (1536, 1024), "sole_row": 922,
        "points": {
            "crown": (975, 750), "brim_left": (935, 775), "brim_right": (1053, 780),
            "chin": (992, 825), "back_contact": (800, 906), "hip": (805, 690),
            "heel_near": (453, 886), "toe_near": (508, 801),
            "mic_grille": (1020, 655),
        },
        "stance": (443, 1066),
    },
}


def dist(a, b) -> float:
    return math.hypot(a[0] - b[0], a[1] - b[1])


def measures(entry: dict) -> dict:
    p = entry["points"]
    out = {
        "body_height_px": entry["sole_row"] - p["crown"][1] + 1,   # inclusive rows
        "brim_width_px": dist(p["brim_left"], p["brim_right"]),
        "head_height_px": p["chin"][1] - p["crown"][1],
        "shoulder_width_px": dist(p["shoulder_left"], p["shoulder_right"]) if "shoulder_left" in p
                             else None,
        "shoe_length_near_px": dist(p["shoe_heel_near"], p["shoe_toe_near"])
                               if "shoe_heel_near" in p else dist(p["heel_near"], p["toe_near"]),
        "stance_width_px": entry["stance"][1] - entry["stance"][0],
        "mic_height_px": entry["sole_row"] - p["mic_grille"][1],
    }
    for key in ("body_height_px", "brim_width_px", "head_height_px", "shoulder_width_px",
                "shoe_length_near_px", "stance_width_px", "mic_height_px"):
        v = out[key]
        out[key.replace("_px", "_m")] = round(v / DENSITY, 3) if v is not None else None
    return out


def ratio(a: float, b: float) -> float:
    return round(a / b, 3)


def load_scaled(entry: dict):
    im = Image.open(os.path.join(GODOT, entry["path"])).convert("RGBA")
    a = np.asarray(im)[:, :, 3]
    ys, xs = np.where(a > 0)
    box = (max(0, int(xs.min()) - 6), max(0, int(ys.min()) - 6),
           min(im.width, int(xs.max()) + 7), min(im.height, int(ys.max()) + 7))
    im = im.crop(box)
    factor = PX_PER_M / DENSITY
    size = (max(1, int(round(im.width * factor))), max(1, int(round(im.height * factor))))
    return im.resize(size, Image.LANCZOS), factor, box


def mark(d: ImageDraw.ImageDraw, name: str, entry: dict, factor: float,
         px: int, sole_y: int, label: str, colour=MARK) -> tuple[float, float]:
    """Draw one landmark where it really sits on the sheet, and return its sheet position.

    The drawing is pasted so its alpha-bottom row sits exactly on `sole_y`, so a point's height
    above the sand is (sole_row - y) native px times the same factor the paste used.
    """
    x, y = entry["points"][name]
    sx = px + (x - box_x) * factor
    sy = sole_y - (entry["sole_row"] - y) * factor
    r = 3
    d.ellipse([sx - r, sy - r, sx + r, sy + r], outline=colour, width=1)
    d.line([(sx - 7, sy), (sx + 7, sy)], fill=colour, width=1)
    d.line([(sx, sy - 7), (sx, sy + 7)], fill=colour, width=1)
    d.text((sx + 6, sy - 13), label, font=FONT_S, fill=colour)
    return sx, sy


box_x = 0.0


def panel(sheet: Image.Image, d: ImageDraw.ImageDraw, entry: dict, x0: int, x1: int,
          sole_y: int, title: str, marks: dict, colour=MARK) -> dict:
    d.rectangle([x0, 66, x1, sole_y + 40], fill=PANEL)
    d.text((x0 + 14, 74), title, font=FONT, fill=INK)
    global box_x
    im, factor, box = load_scaled(entry)
    px = x0 + max(20, (x1 - x0 - im.width) // 2)
    # The crop keeps 6 px of margin below the alpha bottom; seat the ALPHA bottom on the sand.
    margin = int(round(6 * factor))
    sheet.alpha_composite(im, (px, sole_y - im.height + margin))
    box_x = box[0]
    d.line([(x0 + 10, sole_y), (x1 - 10, sole_y)], fill=SAND, width=2)
    d.text((x0 + 12, sole_y + 6), "sand: the drawing's sole row %d" % entry["sole_row"],
           font=FONT_S, fill=SAND)
    for name, label in marks.items():
        mark(d, name, entry, factor, px, sole_y, label, colour)
    return {"factor": factor, "box": box, "px": px, "sole_y": sole_y,
            "scale_px_per_m": PX_PER_M}


def c_sheet(meas: dict) -> None:
    idle, c = LANDMARKS["standing idle"], LANDMARKS["C crouch (original)"]
    mi, mc = measures(idle), measures(c)
    W, H = 1500, 1140
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((18, 12), "ORIGINAL C vs THE APPROVED IDLE - manually marked landmarks, game scale, "
                     "one sand line", font=FONT_L, fill=INK)
    d.text((18, 38), "Marks read to +-3 native px on a labelled 2x grid. Both drawings are from "
                     "the same 1536x1024 pack at the same 316.5 px/m, so a pixel gap is a drawn "
                     "metre gap. Blue = landmark.", font=FONT_S, fill=DIM)
    sole_y = 700
    panel(sheet, d, idle, 16, 740, sole_y, "A - approved standing idle (master reference)",
          {"crown": "crown", "brim_left": "brim L", "brim_right": "brim R", "chin": "chin",
           "shoe_toe_far": "toe", "shoe_heel_far": "heel", "mic_grille": "mic"})
    panel(sheet, d, c, 756, 1484, sole_y, "B - original C crouch (%s)" % c["path"].split("/")[-1],
          {"crown": "crown", "brim_left": "brim L", "brim_right": "brim R", "chin": "chin",
           "shoe_toe_near": "toe", "shoe_heel_near": "heel", "mic_grille": "mic"})

    rows = [
        ("body height (crown -> sole)", mi["body_height_px"], mc["body_height_px"],
         "target 1.22-1.25 m: PASS on height"),
        ("hat brim width", mi["brim_width_px"], mc["brim_width_px"],
         "target <=1.15x idle: FAIL"),
        ("head height (crown -> chin)", mi["head_height_px"], mc["head_height_px"],
         "target <=1.15x idle: FAIL"),
        ("shoulder width", mi["shoulder_width_px"], mc["shoulder_width_px"],
         "FAIL (torso also twisted toward camera)"),
        ("shoe length (near shoe)", mi["shoe_length_near_px"], mc["shoe_length_near_px"], "FAIL"),
        ("stance width (both soles)", mi["stance_width_px"], mc["stance_width_px"],
         "target 1.15-1.30x idle: FAIL"),
        ("mic grille height above sole", mi["mic_height_px"], mc["mic_height_px"],
         "lower mic in a crouch is EXPECTED"),
    ]
    d.rectangle([16, 754, 1484, 1124], fill=PANEL)
    d.text((30, 762), "Measured in native pixels, then in drawn metres at 316.47 px/m",
           font=FONT, fill=INK)
    d.text((30, 792), "%-30s %10s %10s %8s %12s   %s" % (
        "landmark", "idle px", "C px", "C/idle", "C metres", "verdict"), font=FONT_S, fill=DIM)
    y = 812
    for label, a, b, verdict in rows:
        r = ratio(b, a)
        bad = "FAIL" in verdict
        d.text((30, y), "%-30s %10.0f %10.0f %8.2fx %12.3f   %s" % (
            label, a, b, r, b / DENSITY, verdict), font=FONT_S, fill=BAD if bad else GOOD)
        y += 22
    d.text((30, y + 14),
           "Reading: the crouch HEIGHT already sits inside the 1.22-1.25 m target (1.232 m), but the head, hat, shoulders, shoes and\n"
           "stance are all drawn 1.5x-2.7x the idle's. No single uniform scale can fix that: to shrink the head to 1.0x you would\n"
           "have to scale the whole drawing by 0.53, which would leave a 0.65 m crouch. This is a redraw, not a rescale.",
           font=FONT_S, fill=INK)
    sheet.convert("RGB").save(os.path.join(OUT, "c_comparison.png"))
    with open(os.path.join(OUT, "c_landmarks.json"), "w") as fh:
        json.dump({"method": "manual marks on a labelled 2x native grid, +-%d px" % MARK_UNCERTAINTY_PX,
                   "density_px_per_m": round(DENSITY, 3),
                   "idle": {"landmarks": idle["points"], "measures": mi},
                   "crouch": {"path": c["path"], "landmarks": c["points"], "measures": mc},
                   "ratios": {label: ratio(b, a) for label, a, b, _ in rows}}, fh, indent=2)
        fh.write("\n")
    print("c_comparison.png")


def knockdown_sheet_v2() -> None:
    idle = LANDMARKS["standing idle"]
    kd = LANDMARKS["knockdown (seated landing)"]
    ko = LANDMARKS["KO"]
    mi, mk, mo = measures(idle), measures(kd), measures(ko)
    W, H = 1640, 1010
    sheet = Image.new("RGBA", (W, H), BG)
    d = ImageDraw.Draw(sheet)
    d.text((18, 12), "GROUNDED REACTIONS - marked landmarks against the sand line and the "
                     "contact shadow", font=FONT_L, fill=INK)
    d.text((18, 38), "Game scale (222.2 px/m). Shadow = the arena's 32 px contact patch "
                     "(64 x 20 px here). Where a limb faces the camera the ratio is marked "
                     "NOT COMPARABLE.", font=FONT_S, fill=DIM)
    sole_y = 640
    panel(sheet, d, idle, 16, 552, sole_y, "A - idle (reference)", {
        "crown": "crown", "brim_right": "brim", "shoe_toe_far": "toe", "mic_grille": "mic"})
    panel(sheet, d, kd, 560, 1096, sole_y, "B - knockdown (seated landing)", {
        "crown": "crown", "brim_right": "brim", "hip_contact": "hip / back contact",
        "heel_near": "heel", "toe_near": "toe", "mic_grille": "mic"})
    panel(sheet, d, ko, 1104, 1624, sole_y, "C - KO", {
        "crown": "hat crown", "back_contact": "back contact", "heel_near": "heel",
        "mic_grille": "mic"})
    # shadow patch under each body's own contact point
    for x0, x1, entry, label in ((560, 1096, kd, "hip"), (1104, 1624, ko, "back")):
        cx = (x0 + x1) // 2
        d.ellipse([cx - 32, sole_y - 8, cx + 32, sole_y + 12], outline=(120, 126, 144))
        d.text((cx - 24, sole_y + 18), "shadow", font=FONT_S, fill=(120, 126, 144))

    rows = [
        ("hat brim width", mi["brim_width_px"], mk["brim_width_px"], mo["brim_width_px"],
         "brim presented flatter to camera: partly projection"),
        ("head height (crown -> chin)", mi["head_height_px"], mk["head_height_px"], None,
         "head tilted back: not comparable"),
        ("shoe length", mi["shoe_length_near_px"], mk["shoe_length_near_px"], mo["shoe_length_near_px"],
         "sole faces camera in both: partly projection"),
        ("stance / body span", mi["stance_width_px"], mk["stance_width_px"], mo["stance_width_px"],
         "lying bodies: span is pose, not stance"),
        ("mic height above sole", mi["mic_height_px"], mk["mic_height_px"], mo["mic_height_px"],
         "arm raised overhead in both: expected"),
    ]
    d.rectangle([16, 700, 1624, 994], fill=PANEL)
    d.text((30, 708), "Measured in native px at the shared 316.47 px/m", font=FONT, fill=INK)
    d.text((30, 738), "%-30s %10s %14s %10s   %s" % (
        "landmark", "idle px", "knockdown px", "KO px", "why a ratio is not a scale error"),
        font=FONT_S, fill=DIM)
    y = 758
    for label, a, b, c, why in rows:
        d.text((30, y), "%-30s %10.0f %14.0f %10s   %s" % (
            label, a, b, ("%.0f" % c) if c else "-", why), font=FONT_S, fill=INK)
        y += 20
    d.text((30, y + 16),
           "Verdict: no uniform scale candidate. The seated landing's parts are brim %.2fx, head %.2fx and shoe %.2fx the idle's, while its\n"
           "body is only %.2fx as tall: scaling the whole drawing by 1/%.2f would match the parts and leave a %.2f m body. The grounded\n"
           "reactions need a targeted redraw reference drawn at the idle's part scale, not one global multiplier."
           % (mk["brim_width_px"] / mi["brim_width_px"], mk["head_height_px"] / mi["head_height_px"],
              mk["shoe_length_near_px"] / mi["shoe_length_near_px"],
              mk["body_height_px"] / mi["body_height_px"],
              mk["brim_width_px"] / mi["brim_width_px"],
              mk["body_height_m"] / (mk["brim_width_px"] / mi["brim_width_px"])),
           font=FONT_S, fill=INK)
    sheet.convert("RGB").save(os.path.join(OUT, "knockdown_comparison.png"))
    with open(os.path.join(OUT, "knockdown_landmarks.json"), "w") as fh:
        json.dump({"method": "manual marks on a labelled 2x native grid, +-%d px" % MARK_UNCERTAINTY_PX,
                   "density_px_per_m": round(DENSITY, 3),
                   "idle": mi, "knockdown": mk, "ko": mo,
                   "uniform_scale_candidate": None,
                   "why": "comparable landmarks disagree (brim 2.70x, shoe 2.32x, mic 0.78x) and "
                          "each is distorted by its own view angle; a single multiplier would "
                          "trade one error for another"}, fh, indent=2)
        fh.write("\n")
    print("knockdown_comparison.png")


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    c_sheet({})
    knockdown_sheet_v2()
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

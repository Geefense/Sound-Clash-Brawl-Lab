#!/usr/bin/env python3
"""PART XXXVII Agent 3 — the jacket candidate's review sheets (offline, nothing imported).

Writes to `qa/p37-jacket/`:
  01a_lineup_movement.png   idle, walk, J slap, jump, C, the K chain — current | candidate
  01b_lineup_defence.png    guard entry/held/recovery, launch, tumble, knockdown, KO
  02_jacket_native_crops.png  the jacket at 1:1, current | candidate
  03_mask_proof.png         changed pixels tinted, everything else grey: the mask, proven

The lineup is drawn at the REAL match projection, not a convenient one: Arena3D's own numbers
(PART XXIII B2) put a 1.542 m fighter at 321 px with his soles on row 637 of the 1280x720 frame,
i.e. 208.3 px per metre, on the Night Stage Wide plate. Each drawing is scaled by
321.2 / its own authored native size, so every pose is the same metres on screen as in the match.

Run from <worktree>/godot:
    <venv>/bin/python tools/p37_jacket_sheets.py
"""
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import p36_art_compare as p36  # noqa: E402
import p37_jacket_grade as g  # noqa: E402

OUT = g.OUT
PLATE = "assets/stages/stage_night_wide.png"
FRAME_W, FRAME_H = 1280, 720
BODY_PX = 321.2          # a 1.542 m fighter at the neutral dolly (Arena3D PART XXIII B2)
SOLE_ROW = 637           # where his soles project on that frame
GROUND = (255, 214, 120)

# Match2DArt.SOLE — the alpha-bottom row each grounded drawing is seated on.
SOLE = {
    "Idle": 899 / 1024, "Walk contact A": 573 / 620, "Walk pass A": 573 / 620,
    "Walk contact B": 573 / 620, "Walk pass B": 573 / 620, "J slap": 512 / 512,
    "Jump (W)": 487 / 496, "C crouch": 402 / 411,
    "Guard entry 1": 491 / 512, "Guard entry 2": 491 / 512, "Guard held 1": 492 / 512,
    "Guard held 2": 492 / 512, "Guard recovery 1": 491 / 512, "Guard recovery 2": 491 / 512,
    "Launch (C-recoil)": 741 / 1024, "Tumble (inverted C)": 913 / 1024,
    "Knockdown": 900 / 1024, "KO": 922 / 1024,
    # the K chain's authored sole pivots (FighterRoster.PITCHER_BOX_PIVOTS) over each canvas
    "K chain plant": 1356 / 1536, "K chain palm": 898 / 1024,
}

MOVEMENT = ["Idle", "Walk contact A", "Walk pass A", "Walk contact B", "Walk pass B",
            "J slap", "Jump (W)", "C crouch", "K chain plant", "K chain palm"]
DEFENCE = ["Guard entry 1", "Guard entry 2", "Guard held 1", "Guard held 2",
           "Guard recovery 1", "Guard recovery 2", "Launch (C-recoil)",
           "Tumble (inverted C)", "Knockdown", "KO"]


def by_role():
    return {b["role"]: b for b in g.BOUND}


def plate():
    im = Image.open(os.path.join(p36.ROOT, PLATE)).convert("RGB")
    return im.resize((FRAME_W, FRAME_H), Image.LANCZOS).convert("RGBA")


## The match's own density per drawing, in that drawing's authored pixels per metre:
## `Match2DArt.LOCKED_PX_PER_M` (488 px = 1.542 m) for every standing-basis drawing, and the
## K chain's documented crown-to-sole figure (1204 px = 1.542 m) for its two played drawings.
PX_PER_M = {"K chain plant": 1204 / 1.542, "K chain palm": 488 / 1.542}
STANDING_PX_PER_M = 488 / 1.542


def scaled(im, role):
    s = BODY_PX / PX_PER_M.get(role, STANDING_PX_PER_M)
    return im.resize((max(1, int(round(im.width * s))), max(1, int(round(im.height * s)))),
                     Image.LANCZOS)


BAND_TOP = 280          # the plate band each row shows: rows 280..700 of the 720 frame
BAND_H = 420
BAND_SOLE = SOLE_ROW - BAND_TOP   # 357 inside the band, with 20 px of headroom above a 337 px body


def paste_ground(dst, sprite, sole_frac, cx):
    y = int(round(BAND_SOLE - sole_frac * sprite.height))
    dst.alpha_composite(sprite, (int(cx - sprite.width / 2), y))


def lineup(roles, title, path):
    bg = plate()
    row_h = BAND_H
    W = FRAME_W
    H = 96 + row_h * len(roles)
    sheet = Image.new("RGBA", (W, H), (18, 20, 24, 255))
    d = ImageDraw.Draw(sheet)
    p36.text(d, (16, 12), title, 16, (240, 242, 246), True)
    p36.text(d, (16, 34), "Night Stage Wide, real match projection: 1.542 m = 321 px, soles on row 637 "
              "of 1280x720 (208.3 px/m). Left CURRENT, right CANDIDATE.", 11, (150, 156, 166))
    p36.text(d, (16, 50), "The candidate is the same drawing with only its jacket pixels moved; "
              "trousers, shoes, skin, hat, locks, mic, cable and ink are byte-identical.", 11,
              (150, 156, 166))
    p36.text(d, (FRAME_W * 0.30 - 30, 72), "CURRENT", 12, (255, 196, 96), True)
    p36.text(d, (FRAME_W * 0.70 - 40, 72), "CANDIDATE", 12, (120, 224, 168), True)
    table = by_role()
    band = bg.crop((0, BAND_TOP, FRAME_W, BAND_TOP + BAND_H))
    for i, role in enumerate(roles):
        y0 = 96 + i * row_h
        cell = Image.new("RGBA", (FRAME_W, row_h), (0, 0, 0, 0))
        cell.alpha_composite(band)
        # ground guide, so a sole that floats or sinks is visible
        ImageDraw.Draw(cell).line([(0, BAND_SOLE), (FRAME_W, BAND_SOLE)],
                                  fill=GROUND, width=1)
        b = table[role]
        im = Image.open(os.path.join(p36.ROOT, b["path"])).convert("RGBA")
        cur = scaled(im, role)
        paste_ground(cell, cur, SOLE[role], FRAME_W * 0.30)
        cand_path = os.path.join(g.CAND_DIR, g.CANDS[role]) if role in g.CANDS else None
        if cand_path and os.path.exists(cand_path):
            cim = Image.open(cand_path).convert("RGBA")
            paste_ground(cell, scaled(cim, role), SOLE[role], FRAME_W * 0.70)
        else:
            p36.text(ImageDraw.Draw(cell), (FRAME_W * 0.70, BAND_SOLE - 150),
                     "already night-graded\n(reference / no candidate)", 11, (150, 156, 166),
                     False, "ma")
        sheet.alpha_composite(cell, (0, y0))
        p36.text(d, (16, y0 + 6), role, 12, (255, 196, 96), True)
        p36.text(d, (16, y0 + 22), "source: " + b["path"].replace("assets/sprites/", ""), 9,
                 (150, 156, 166))
        d.line([(0, y0), (FRAME_W, y0)], fill=(44, 48, 56), width=1)
    sheet.convert("RGB").save(os.path.join(OUT, path))


def native_crops():
    table = by_role()
    roles = [r for r in MOVEMENT + DEFENCE if r in g.CANDS]
    cw, ch = 430, 300
    W = 30 + cw * 2
    H = 80 + ch * len(roles)
    sheet = Image.new("RGBA", (W, H), (24, 26, 30, 255))
    d = ImageDraw.Draw(sheet)
    p36.text(d, (16, 12), "Jacket at native pixels, 1:1 — current (left) vs candidate (right)", 15,
             (240, 242, 246), True)
    p36.text(d, (16, 34), "same crop box on both sides, so any change is the grade and not the framing",
             11, (150, 156, 166))
    y = 66
    for role in roles:
        b = table[role]
        im = Image.open(os.path.join(p36.ROOT, b["path"])).convert("RGBA")
        cand = Image.open(os.path.join(g.CAND_DIR, g.CANDS[role])).convert("RGBA")
        arr = np.asarray(im).astype(np.float32) / 255.0
        bb = p36.alpha_bbox(arr)
        bx0, by0, bx1, by1 = bb
        kx0, ky0, kx1, ky1 = g.BOX[role]
        box = (int(bx0 + (bx1 - bx0) * kx0), int(by0 + (by1 - by0) * ky0),
               int(bx0 + (bx1 - bx0) * kx1), int(by0 + (by1 - by0) * ky1))
        for k, src in enumerate((im, cand)):
            crop = src.crop(box)
            s = min((cw - 20) / crop.width, (ch - 40) / crop.height)
            crop = crop.resize((max(1, int(crop.width * s)), max(1, int(crop.height * s))),
                               Image.LANCZOS)
            flat = Image.new("RGBA", crop.size, (24, 26, 30, 255))
            flat.alpha_composite(crop)
            sheet.alpha_composite(flat, (30 + k * cw + (cw - flat.width) // 2, y + 20))
        p36.text(d, (16, y + 2), role, 12, (255, 196, 96), True)
        y += ch
    sheet.convert("RGB").save(os.path.join(OUT, "02_jacket_native_crops.png"))


def mask_proof():
    """Changed pixels tinted magenta over a grey copy of the source: the mask, proven."""
    table = by_role()
    roles = [r for r in MOVEMENT + DEFENCE if r in g.CANDS]
    cw, ch = 300, 300
    cols = 4
    rows = (len(roles) + cols - 1) // cols
    sheet = Image.new("RGBA", (20 + cw * cols, 70 + ch * rows), (24, 26, 30, 255))
    d = ImageDraw.Draw(sheet)
    p36.text(d, (16, 12), "Mask proof — magenta = a pixel the grade moved, grey = untouched", 15,
             (240, 242, 246), True)
    p36.text(d, (16, 34), "every magenta pixel is inside the jacket mask; the count of changed "
              "pixels outside it is 0 for all 16 drawings (measure.json)", 11, (150, 156, 166))
    for i, role in enumerate(roles):
        b = table[role]
        src = np.asarray(Image.open(os.path.join(p36.ROOT, b["path"])).convert("RGBA"),
                         dtype=np.float32) / 255.0
        cand = np.asarray(Image.open(os.path.join(g.CAND_DIR, g.CANDS[role])).convert("RGBA"),
                          dtype=np.float32) / 255.0
        moved = np.any(np.abs(cand - src) > 0, axis=2)
        grey = np.repeat((src[..., :3].mean(2, keepdims=True) * 0.55 + 0.10), 3, axis=2)
        grey[moved] = np.array([1.0, 0.15, 0.85])
        out = np.dstack([np.clip(grey, 0, 1), src[..., 3]])
        tile = Image.fromarray((out * 255).round().astype(np.uint8), "RGBA")
        s = min((cw - 20) / tile.width, (ch - 34) / tile.height)
        tile = tile.resize((max(1, int(tile.width * s)), max(1, int(tile.height * s))),
                           Image.LANCZOS)
        cx = 10 + (i % cols) * cw
        cy = 62 + (i // cols) * ch
        sheet.alpha_composite(tile, (cx + (cw - tile.width) // 2, cy + 18))
        p36.text(d, (cx, cy), role, 10, (255, 196, 96), True)
    sheet.convert("RGB").save(os.path.join(OUT, "03_mask_proof.png"))


def run(_doc=None):
    os.makedirs(OUT, exist_ok=True)
    lineup(MOVEMENT, "Feedback jacket candidate — movement and attacks", "01a_lineup_movement.png")
    lineup(DEFENCE, "Feedback jacket candidate — defence and reactions", "01b_lineup_defence.png")
    native_crops()
    mask_proof()
    print("sheets written to", os.path.relpath(OUT, p36.ROOT))


if __name__ == "__main__":
    run()

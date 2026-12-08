#!/usr/bin/env python3
"""PART XXXIV (Agent 3) — the crouch strip: current C and the tighter candidate at ONE scale.

Panels (all on the Night Stage Wide painting, soles on one ground line):
  1. IDLE         — the approved standing reference, for scale.
  2. CURRENT C    — `07_crouch_full.png`, what C shows today.
  3. CANDIDATE C  — `07_crouch_tight_v1.png`, the tighter stance.
  4. OVERLAY      — current C as a red ghost under the candidate, so what moved is visible.

Every figure is drawn at the same display px/m, from the drawing's own alpha box, with its sole
row on the panel's ground line. Widths and heights printed on the strip are measured here, in
metres, at the match's locked 316.4721 px/m.

The plate is `assets/stages/stage_night_wide.png` (1670x941), the painting the match binds for
`&stage=wide`, scaled and cropped to the panel. This is a POSE comparison, not a camera render: the
figures are composited at one px/m rather than projected through the match's 3D camera.

Run:  /workspace/chats/d924746c0cb94ad7ed05ab41/.venv/bin/python qa/p34-crouch/make_strip.py
"""
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1] / "godot"
PACK = ROOT / "assets/sprites/feedback/aligned-crisp/07_crouch_full.png"
CAND = ROOT / "assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png"
IDLE = ROOT / "assets/sprites/legacy_feedback/night_grade/idle_01.png"
PLATE = ROOT / "assets/stages/stage_night_wide.png"
OUT = HERE / "strip.png"

PX_PER_M = 316.4721
DISPLAY_PX_PER_M = 200.0          # every figure, one scale
S = DISPLAY_PX_PER_M / PX_PER_M   # strip px per drawing px
ALPHA_CUT = 56                    # the material's 0.22 scissor

PANEL_W, PANEL_H = 520, 620
PLATE_SCALE = 0.66                # painting px -> strip px (1102 x 621, the panel's height)
GROUND_Y = 500                    # inside the panel: the sand in front of the painted set
HEADER, LEGEND, GAP = 116, 124, 14

INK = (245, 242, 236)
DIM = (176, 170, 158)
ACCENT = (226, 96, 74)
GOLD = (222, 176, 92)
BG = (18, 17, 16)


def font(size, bold=False):
    names = ("DejaVuSansMono-Bold.ttf", "DejaVuSansMono.ttf") if bold else ("DejaVuSansMono.ttf",)
    for name in names:
        for base in ("/usr/share/fonts/truetype/dejavu/", "/usr/share/fonts/truetype/liberation/"):
            try:
                return ImageFont.truetype(base + name, size)
            except OSError:
                continue
    return ImageFont.load_default()


def load(path):
    im = Image.open(path).convert("RGBA")
    a = np.array(im)[:, :, 3]
    ys, xs = np.nonzero(a >= ALPHA_CUT)
    return im, (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)


def stance_px(im, box):
    """Outer left..right of the solid leg masses on the widest leg row (cable strokes ignored)."""
    m = np.array(im)[:, :, 3] >= ALPHA_CUT
    best = 0
    best_row = 0
    for y in range(box[1] + int((box[3] - box[1]) * 0.55), box[3]):
        idx = np.nonzero(m[y])[0]
        if idx.size == 0:
            continue
        runs = []
        start = prev = int(idx[0])
        for i in idx[1:]:
            i = int(i)
            if i > prev + 1:
                runs.append((start, prev))
                start = i
            prev = i
        runs.append((start, prev))
        thick = [r for r in runs if (r[1] - r[0] + 1) >= 20]
        if len(thick) < 2:
            continue
        span = thick[-1][1] - thick[0][0] + 1
        if span > best:
            best, best_row = span, y
    return best, best_row


def plate_panel() -> Image.Image:
    plate = Image.open(PLATE).convert("RGB")
    w = int(round(plate.width * PLATE_SCALE))
    h = int(round(plate.height * PLATE_SCALE))
    scaled = plate.resize((w, h), Image.LANCZOS)
    left = max(0, min(w - PANEL_W, (w - PANEL_W) // 2))
    panel = Image.new("RGB", (PANEL_W, PANEL_H), (10, 9, 8))
    panel.paste(scaled.crop((left, 0, left + PANEL_W, min(h, PANEL_H))), (0, 0))
    return panel


def draw_figure(panel: Image.Image, im: Image.Image, box, ghost=False):
    """The WHOLE canvas, scaled once, with the canvas centre column on the panel centre and the
    drawing's alpha-bottom row on the ground line — the same seat the match's billboard uses (its
    `offset.x` is 0, so the canvas centre IS the fighter's origin)."""
    size = (max(1, int(round(im.width * S))), max(1, int(round(im.height * S))))
    scaled = im.resize(size, Image.LANCZOS)
    if ghost:
        a = np.array(scaled)
        a[:, :, 0] = 255
        a[:, :, 1] = (a[:, :, 1] * 0.25).astype(np.uint8)
        a[:, :, 2] = (a[:, :, 2] * 0.25).astype(np.uint8)
        a[:, :, 3] = (a[:, :, 3] * 0.55).astype(np.uint8)
        scaled = Image.fromarray(a)
    x = PANEL_W // 2 - scaled.width // 2
    y = GROUND_Y - int(round(box[3] * S))
    panel.paste(scaled, (x, y), scaled)


def main() -> None:
    plate = plate_panel()
    idle, idle_box = load(IDLE)
    cur, cur_box = load(PACK)
    cand, cand_box = load(CAND)

    cur_stance, _ = stance_px(cur, cur_box)
    cand_stance, _ = stance_px(cand, cand_box)

    panels = []
    labels = []
    for title, im, box, sub in (
        ("IDLE", idle, idle_box, "reference"),
        ("CURRENT C", cur, cur_box, "07_crouch_full.png"),
        ("CANDIDATE C", cand, cand_box, "07_crouch_tight_v1.png"),
    ):
        p = plate.copy()
        draw_figure(p, im, box)
        w_m = (box[2] - box[0]) / PX_PER_M
        h_m = (box[3] - box[1]) / PX_PER_M
        panels.append(p)
        labels.append((title, sub, w_m, h_m))

    # Panel 4: the ghost of the current drawing under the candidate. Both canvases are the same
    # 572x411 with offset.x 0, so the same canvas-centre seat is also the in-match alignment.
    p = plate.copy()
    draw_figure(p, cur, cur_box, ghost=True)
    draw_figure(p, cand, cand_box)
    panels.append(p)
    labels.append(("OVERLAY", "current C (red) + candidate", 0.0, 0.0))

    total_w = PANEL_W * 4 + GAP * 5
    total_h = HEADER + PANEL_H + LEGEND
    strip = Image.new("RGB", (total_w, total_h), BG)
    d = ImageDraw.Draw(strip)
    f_title = font(28, True)
    f_sub = font(17)
    f_big = font(22, True)
    f_note = font(15)
    f_num = font(16)

    d.text((GAP, 22), "PART XXXIV | FEEDBACK C - A TIGHTER CROUCH CANDIDATE (NOT ADOPTED)",
           font=f_title, fill=INK)
    stance_txt = (f"stance {cur_stance / PX_PER_M:.3f} m -> {cand_stance / PX_PER_M:.3f} m   "
                  f"|   body width {labels[1][2]:.3f} m -> {labels[2][2]:.3f} m   "
                  f"|   height {labels[1][3]:.3f} m -> {labels[2][3]:.3f} m "
                  f"|   sole row unchanged")
    d.text((GAP, 66), stance_txt, font=f_sub, fill=GOLD)

    for i, (panel, (title, sub, w_m, h_m)) in enumerate(zip(panels, labels)):
        x = GAP + i * (PANEL_W + GAP)
        strip.paste(panel, (x, HEADER))
        d.rectangle([x, HEADER, x + PANEL_W - 1, HEADER + PANEL_H - 1], outline=(70, 66, 60))
        # Ground line reference.
        d.line([x, HEADER + GROUND_Y, x + PANEL_W - 1, HEADER + GROUND_Y], fill=(120, 210, 150), width=1)
        d.text((x + 10, HEADER + 10), title, font=f_big,
               fill=ACCENT if title == "CURRENT C" else (INK if title != "CANDIDATE C" else GOLD))
        d.text((x + 10, HEADER + 38), sub, font=f_note, fill=DIM)
        if w_m > 0.0:
            d.text((x + 10, HEADER + PANEL_H - 54),
                   f"body {w_m:.3f} x {h_m:.3f} m", font=f_num, fill=INK)
            stance = cur_stance if i == 1 else (cand_stance if i == 2 else 0)
            if stance:
                d.text((x + 10, HEADER + PANEL_H - 32),
                       f"stance {stance / PX_PER_M:.3f} m (widest leg row)", font=f_num,
                       fill=(255, 214, 128))

    y = HEADER + PANEL_H + 10
    d.text((GAP, y),
           "Night Stage Wide painting (stage_night_wide.png) behind all four panels | every figure at "
           f"{DISPLAY_PX_PER_M:.0f} strip px/m ({PX_PER_M:.4f} px/m x {S:.3f}) | soles on the green line",
           font=f_note, fill=DIM)
    d.text((GAP, y + 22),
           "Overlay: the red is the SHIPPED drawing, the solid is the candidate - the torso, head, hat, "
           "arm, mic and cable top are identical; only the legs and the cord's ground loop moved.",
           font=f_note, fill=DIM)
    d.text((GAP, y + 44),
           "Composite at one px/m, NOT a camera render | candidate is opt-in only: "
           "?fighter=2d&shot=night_painted&stage=wide&crouch_cand=1 | unadopted, awaiting review",
           font=f_note, fill=ACCENT)

    strip.save(OUT, optimize=True)
    print(f"wrote {OUT.relative_to(HERE.parents[1])}  {strip.width}x{strip.height}")
    for (title, _sub, w_m, h_m) in labels[:3]:
        print(f"{title:12s} body {w_m:.3f} x {h_m:.3f} m")
    print(f"stance       {cur_stance / PX_PER_M:.3f} m -> {cand_stance / PX_PER_M:.3f} m "
          f"({cur_stance} -> {cand_stance} px)")


if __name__ == "__main__":
    main()

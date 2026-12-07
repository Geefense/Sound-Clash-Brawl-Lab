#!/usr/bin/env python3
"""PART XXXIII (Agent 2) - the crouch strip, drawn at the match's own locked scale.

The 2D match draws every Feedback drawing at ONE metres-per-pixel
(`Match2DArt.LOCKED_PX_PER_M` = 316.4721 px/m) and seats the drawing's measured sole row on
the fighter's origin. So a strip that scales both drawings by the same 316.4721 px/m and puts
their soles on one ground line is the same geometry the quad produces on screen; no camera or
zoom enters it, because the quad's node scale IS the drawing size times that px.

Panels:
  1. IDLE (the standing reference the owner compares against).
  2. CROUCH (`07_crouch_full.png`, what C actually puts on the fighter).
  3. The two overlapped at the same scale, so the width difference is visible, not asserted.

Numbers printed on the strip come from `godot/tools/crouch_probe.gd` (`--case=landmarks`).
Run:  python3 qa/p33-crouch/make_strip.py
"""
from PIL import Image, ImageDraw, ImageFont

PX_PER_M = 316.4721
M_PER_PX = 1.0 / PX_PER_M

ROOT = "../../godot/assets/sprites"
IDLE = f"{ROOT}/legacy_feedback/night_grade/idle_01.png"
CROUCH = f"{ROOT}/feedback/aligned-crisp/07_crouch_full.png"

# Display scale: 1 metre of body = 300 strip pixels.
DISPLAY_PX_PER_M = 300.0
S = DISPLAY_PX_PER_M * M_PER_PX  # strip pixels per drawing pixel (identical for both)

BG = (244, 241, 233)
INK = (28, 26, 24)
DIM = (120, 114, 104)
GROUND = (32, 96, 66)
ACCENT = (176, 42, 38)
WIDE = (30, 84, 160)


def font(size, bold=False):
    for path in (
        "/usr/share/fonts/truetype/dejavu/DejaVuSansMono-Bold.ttf" if bold
        else "/usr/share/fonts/truetype/dejavu/DejaVuSansMono.ttf",
        "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf",
        "/usr/share/fonts/truetype/liberation/LiberationMono-Regular.ttf",
    ):
        try:
            return ImageFont.truetype(path, size)
        except OSError:
            continue
    return ImageFont.load_default()


def body(im):
    """Alpha bbox at the material's 0.22 scissor (56/255), same rule as the probe."""
    a = im.split()[3].point(lambda v: 255 if v >= 56 else 0)
    return a.getbbox()


def load(path):
    im = Image.open(path).convert("RGBA")
    return im, body(im)


def scaled(im, box):
    """The drawing cropped to its body and scaled to the strip's common m/px."""
    crop = im.crop(box)
    w = max(1, round(crop.width * S))
    h = max(1, round(crop.height * S))
    return crop.resize((w, h), Image.LANCZOS)


def main():
    idle_im, idle_box = load(IDLE)
    crouch_im, crouch_box = load(CROUCH)

    idle = scaled(idle_im, idle_box)
    crouch = scaled(crouch_im, crouch_box)

    idle_m = (idle_box[2] - idle_box[0], idle_box[3] - idle_box[1])
    crouch_m = (crouch_box[2] - crouch_box[0], crouch_box[3] - crouch_box[1])
    idle_h = idle_m[1] * M_PER_PX
    idle_w = idle_m[0] * M_PER_PX
    crouch_h = crouch_m[1] * M_PER_PX
    crouch_w = crouch_m[0] * M_PER_PX

    # Panel x positions and a shared ground line.
    ground = 610
    p1x, p2x, p3x = 40, 360, 920
    W, H = 1470, 830
    canvas = Image.new("RGB", (W, H), BG)
    d = ImageDraw.Draw(canvas)

    f_title = font(21, True)
    f_lab = font(15, True)
    f_body = font(14)
    f_small = font(13)

    d.text((p1x, 14), "PART XXXIII - C is a POSE, not an attack: what the 2D quad draws",
           font=f_title, fill=INK)
    d.text((p1x, 42), f"Both panels: the match's own 316.4721 px/m, sole row on y=0, "
                      f"1 m = {int(DISPLAY_PX_PER_M)} px here. No camera, no re-fit.",
           font=f_small, fill=DIM)

    # --- panel 1: idle -----------------------------------------------------
    x = p1x + (300 - idle.width) // 2
    canvas.paste(idle, (x, ground - idle.height), idle)
    d.text((p1x, 84), "1  IDLE  (reference)", font=f_lab, fill=INK)
    d.text((p1x, 104), "idle_01.png / state IDLE", font=f_body, fill=DIM)
    d.text((p1x, ground + 10), f"body {idle_m[0]}x{idle_m[1]} px", font=f_body, fill=INK)
    d.text((p1x, ground + 28), f"{idle_w:.3f} x {idle_h:.3f} m", font=f_body, fill=INK)
    d.text((p1x, ground + 46), f"crown {idle_h:.3f} m", font=f_body, fill=INK)
    d.text((p1x, ground + 64), "sole 0.000 m (row 899)", font=f_body, fill=GROUND)

    # --- panel 2: crouch ---------------------------------------------------
    x = p2x + (540 - crouch.width) // 2
    canvas.paste(crouch, (x, ground - crouch.height), crouch)
    d.text((p2x, 84), "2  CROUCH  (C held, tick 3+)", font=f_lab, fill=INK)
    d.text((p2x, 104), "07_crouch_full.png / state CROUCH", font=f_body, fill=DIM)
    d.text((p2x, ground + 10), f"body {crouch_m[0]}x{crouch_m[1]} px", font=f_body, fill=INK)
    d.text((p2x, ground + 28), f"{crouch_w:.3f} x {crouch_h:.3f} m", font=f_body, fill=INK)
    d.text((p2x, ground + 46),
           f"crown {crouch_h:.3f} m  ({100 * crouch_h / idle_h:.0f}% of idle)", font=f_body, fill=INK)
    d.text((p2x, ground + 64), "sole +0.003 m (row 402 of 411)", font=f_body, fill=GROUND)
    d.text((p2x, ground + 82),
           f"width {100 * crouch_w / idle_w:.0f}% of idle  ({crouch_w / idle_w:.2f}x)", font=f_lab,
           fill=WIDE)

    # --- panel 3: overlay --------------------------------------------------
    d.text((p3x, 84), "3  SAME SCALE, OVERLAPPED", font=f_lab, fill=INK)
    d.text((p3x, 104), "idle behind at 35%, crouch in front", font=f_body, fill=DIM)
    ghost = idle.copy()
    ghost.putalpha(ghost.split()[3].point(lambda v: int(v * 0.35)))
    gx = p3x + (540 - ghost.width) // 2
    canvas.paste(ghost, (gx, ground - ghost.height), ghost)
    cx = p3x + (540 - crouch.width) // 2
    canvas.paste(crouch, (cx, ground - crouch.height), crouch)
    # Vertical guides at each body's outer edges.
    for xx, col in ((gx, DIM), (gx + ghost.width, DIM),
                    (cx, WIDE), (cx + crouch.width, WIDE)):
        for yy in range(140, ground, 12):
            d.line([(xx, yy), (xx, yy + 6)], fill=col, width=1)
    d.line([(gx, ground - idle.height), (cx, ground - idle.height)], fill=DIM, width=1)
    d.text((p3x, ground + 10), f"idle body {idle_w:.2f} m wide  /  crouch body {crouch_w:.2f} m wide",
           font=f_body, fill=INK)
    d.text((p3x, ground + 30), f"crouch is {crouch_w / idle_w:.2f}x as wide and "
                               f"{crouch_h / idle_h:.2f}x as tall", font=f_lab, fill=WIDE)

    # --- shared ground + scale bar ----------------------------------------
    d.line([(30, ground), (W - 30, ground)], fill=GROUND, width=2)
    d.text((W - 210, ground + 44), "0 - 1 m at the match's px/m", font=f_small, fill=DIM)
    bar_x, bar_y = W - 210, ground + 20
    d.line([(bar_x, bar_y), (bar_x + DISPLAY_PX_PER_M, bar_y)], fill=INK, width=3)
    for e in (0, DISPLAY_PX_PER_M):
        d.line([(bar_x + e, bar_y - 6), (bar_x + e, bar_y + 6)], fill=INK, width=2)

    # --- verdict band ------------------------------------------------------
    d.line([(30, 712), (W - 30, 712)], fill=(210, 204, 192), width=1)
    d.text((p1x, 720), "VERDICT  The scale and the pivot are exact; the DRAWING is the outlier.",
           font=f_lab, fill=ACCENT)
    d.text((p1x, 744),
           "px/m is identical to idle (316.47) and the sole is seated within 3 mm (one drawing "
           "pixel at the 0.22 scissor):", font=f_body, fill=INK)
    d.text((p1x, 762),
           "nothing here is mis-scaled or floating. What reads as \"oversized\" is this lunge's "
           "1.60 m silhouette - 505 px of body against", font=f_body, fill=INK)
    d.text((p1x, 780),
           "idle's 242 px - and C is the only thing it can show, because no attack can start "
           "from CROUCH (State.CROUCH has no ATTACK_STARTUP edge).", font=f_body, fill=INK)

    out = "strip.png"
    canvas.save(out)
    print("wrote", out, canvas.size)
    print(f"idle  body {idle_m} px = {idle_w:.3f} x {idle_h:.3f} m   sole row 899")
    print(f"crouch body {crouch_m} px = {crouch_w:.3f} x {crouch_h:.3f} m   sole row 402/411")
    print(f"width ratio {crouch_w / idle_w:.3f}   height ratio {crouch_h / idle_h:.3f}")


if __name__ == "__main__":
    main()

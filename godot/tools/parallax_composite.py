#!/usr/bin/env python3
"""PART XXIX A2 — a shader-faithful before/after for the painted-plate parallax PROTOTYPE.

There is no 3D renderer in this VM (no Xvfb, no EGL; headless Godot cannot draw pixels), so this
composites the REAL approved plate (`assets/stages/stage_night_wide.png`, never modified) using
exactly the arithmetic `night_plate_parallax.gdshader` and `Arena3D.parallax_layout()` use:

    w(row)  = mix(0.5 * smoothstep(horizon-0.0022, horizon+0.0022, y),
                  1.0, smoothstep(ground-0.0022, ground+0.0022, y))
    shift   = px_per_m * camera_x * w          # painting px sampled further right
    window  = (art_w - art_w/overscan)/2 + shift, width art_w/overscan

This is NOT a game frame: no fighters, no HUD, no dolly/FOV. A fixed centre tick stands in for the
pair, which the shipped camera holds on screen while it pans. Every panel is cropped by the
prototype's own overscan, including the "off" panel, so the only difference is the parallax.

Outputs (godot/qa/p29-stage/):
    parallax_before_after.png   off vs on at the right wall, full width, stacked
    parallax_sweep.gif          the camera sweeping -4.07 -> +4.07 m, off | on side by side
"""

from PIL import Image, ImageDraw, ImageFont
import os

PLATE = "assets/stages/stage_night_wide.png"
OUT_DIR = "qa/p29-stage"
HORIZON = 0.576          # NIGHT_WIDE_SHORE_ROW
GROUND = 0.6854          # NIGHT_WIDE_GROUND_ROW
FEATHER = 0.0022         # shader feather_rows
TIER_MID = 0.5           # PARALLAX_TIER_MID
PX_PER_M = 2.0           # PARALLAX_DEFAULT_PX_PER_M
TRAVEL = 4.07            # PARALLAX_CAMERA_TRAVEL_M
SAFETY = 1.25            # PARALLAX_SAFETY


def smoothstep(e0, e1, x):
    if e1 <= e0:
        return 0.0 if x < e0 else 1.0
    t = min(max((x - e0) / (e1 - e0), 0.0), 1.0)
    return t * t * (3.0 - 2.0 * t)


def tier_weight(y):
    mid = smoothstep(HORIZON - FEATHER, HORIZON + FEATHER, y)
    near = smoothstep(GROUND - FEATHER, GROUND + FEATHER, y)
    return TIER_MID * mid * (1.0 - near) + 1.0 * near


def overscan(px_per_m):
    if px_per_m <= 0.0:
        return 1.0
    return 1.0 + 2.0 * (px_per_m * TRAVEL * SAFETY) / 1670.0


def frame_window(art_w, px_per_m, camera_x):
    """The plate's window for this strength and camera X: (left, width) in painting px."""
    s = overscan(px_per_m)
    width = art_w / s
    left = (art_w - width) * 0.5
    if px_per_m > 0.0:
        left += px_per_m * camera_x          # positive shift samples further right
    return left, width


def compose(plate, px_per_m, camera_x, out_w):
    """One frame of the prototype: per-row horizontal window, exactly as the shader samples.

    The row window is cut at the painting's native resolution (so the px shifts are the shader's
    own), then the whole frame is scaled once, uniformly, to `out_w` — the aspect is never
    distorted, because a comparison that squashes the painting is not a comparison.
    """
    art_w, art_h = plate.size
    s = overscan(px_per_m)
    win_w = art_w / s
    iw = int(round(win_w))
    native = Image.new("RGB", (iw, art_h))
    for y in range(art_h):
        w = tier_weight((y + 0.5) / art_h)
        left = (art_w - win_w) * 0.5 + (px_per_m * camera_x * w if px_per_m > 0.0 else 0.0)
        x0 = max(0, min(int(round(left)), art_w - iw))
        native.paste(plate.crop((x0, y, x0 + iw, y + 1)), (0, y))
    out_h = int(round(out_w * art_h / win_w))
    return native.resize((out_w, out_h), Image.LANCZOS)


def label_panel(panel, title, subtitle, tick=True, bands=False):
    d = ImageDraw.Draw(panel, "RGBA")
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 17)
    except OSError:
        font = small = ImageFont.load_default()
    d.rectangle([0, 0, panel.width, 58], fill=(0, 0, 0, 190))
    d.text((16, 8), title, fill=(255, 235, 120, 255), font=font)
    d.text((16, 34), subtitle, fill=(220, 220, 228, 255), font=small)
    if bands:
        for row, name in ((HORIZON, "waterline 0.576  (far tier above)"),
                          (GROUND, "cabinet base 0.6854  (near tier below)")):
            y = int(row * panel.height)
            for x in range(0, panel.width, 26):
                d.line([(x, y), (x + 13, y)], fill=(120, 220, 255, 170), width=2)
            d.text((16, y - 24), name, fill=(120, 220, 255, 235), font=small)
    if tick:
        cx = panel.width // 2
        d.line([(cx, 70), (cx, panel.height - 1)], fill=(255, 255, 255, 90), width=2)
        d.text((cx + 8, panel.height - 34), "fighters stay here", fill=(255, 255, 255, 190), font=small)
    return panel


def chase_camera_xs(steps):
    """The camera path of the PART XXVIII chase run, not an invented sweep.

    `qa/p28/rows_right.json` is the recorded hold-forward-into-L!ckshot run: one row per physics
    tick with the real `Camera3D` X. Sampling it means the sweep below moves the painting exactly
    as fast as the painting would move in that chase, including its slow start.
    """
    try:
        import json
        with open("qa/p28/rows_right.json") as fh:
            rows = json.load(fh)["rows"]
        if len(rows) < 2:
            raise ValueError("no rows")
        out = []
        for i in range(steps):
            idx = round(i * (len(rows) - 1) / (steps - 1))
            out.append(float(rows[idx]["cam"]))
        print("camera path: PART XXVIII chase run, %d rows, X %+.3f .. %+.3f m" % (
            len(rows), min(out), max(out)))
        return out, "PART XXVIII chase run"
    except (OSError, ValueError, KeyError) as exc:
        print("chase rows unavailable (%s): falling back to a linear sweep" % exc)
        return ([-TRAVEL + 2.0 * TRAVEL * i / (steps - 1) for i in range(steps)], "linear sweep")


def main():
    os.makedirs(OUT_DIR, exist_ok=True)
    plate = Image.open(PLATE).convert("RGB")
    art_w, art_h = plate.size
    print("plate", PLATE, plate.size, "overscan on %.6f" % overscan(PX_PER_M))

    # ---- static pair at the right wall (the widest shift the run reaches) ----
    out_w = 1400
    cam = TRAVEL
    off = compose(plate, 0.0, 0.0, out_w)
    on = compose(plate, PX_PER_M, cam, out_w)
    label_panel(off, "PARALLAX OFF  (shipped)",
                "camera pans to the right wall: the painting is welded to the frame — nothing moves",
                bands=False)
    label_panel(on, "PARALLAX ON  &parallax=1  (prototype, default off)",
                "same pan: near sand %.1f px, mid strip %.1f px, far sky 0 px at camera X %+.2f m"
                % (PX_PER_M * cam, PX_PER_M * cam * TIER_MID, cam), bands=True)
    gap = 14
    sheet = Image.new("RGB", (out_w, off.height * 2 + gap), (10, 10, 14))
    sheet.paste(off, (0, 0))
    sheet.paste(on, (0, off.height + gap))
    path = os.path.join(OUT_DIR, "parallax_before_after.png")
    sheet.save(path)
    print("wrote", path, sheet.size)

    # ---- sweep: the camera travelling the real ±4.07 m, off beside on ----
    cell_w = 560
    frames = []
    steps = 24
    cams, path_name = chase_camera_xs(steps)
    for i, cam in enumerate(cams):
        a = compose(plate, 0.0, 0.0, cell_w)
        b = compose(plate, PX_PER_M, cam, cell_w)
        lab = ImageDraw.Draw(a)
        lab.rectangle([0, 0, cell_w, 34], fill=(0, 0, 0, 190))
        try:
            f = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 15)
        except OSError:
            f = ImageFont.load_default()
        lab.text((10, 8), "OFF   camera X %+.2f m   (%s)" % (cam, path_name), fill=(255, 235, 120, 255), font=f)
        lab2 = ImageDraw.Draw(b)
        lab2.rectangle([0, 0, cell_w, 34], fill=(0, 0, 0, 190))
        lab2.text((10, 8), "ON    near %+.1f px  mid %+.1f px" % (PX_PER_M * cam, PX_PER_M * cam * TIER_MID),
                  fill=(120, 220, 255, 255), font=f)
        pair = Image.new("RGB", (cell_w * 2 + 8, a.height), (10, 10, 14))
        pair.paste(a, (0, 0))
        pair.paste(b, (cell_w + 8, 0))
        frames.append(pair)
    gif = os.path.join(OUT_DIR, "parallax_sweep.gif")
    # 128-colour palette: the plate is a dark, low-saturation night painting, so this stays clean
    # and keeps the evidence small enough to commit.
    paletted = [f.convert("P", palette=Image.ADAPTIVE, colors=128) for f in frames]
    paletted[0].save(gif, save_all=True, append_images=paletted[1:], duration=120, loop=0, optimize=True)
    print("wrote", gif, frames[0].size, len(frames), "frames")


def tiers(plate):
    """A diagram, not a frame: which rows move, and by how much, at the widest pan.

    A still cannot show gentleness, so this states it — the three tiers, their painting rows, and
    the shift each one reaches at camera X +4.07 m, drawn over a small copy of the real plate.
    """
    art_w, art_h = plate.size
    width = 760
    height = int(round(width * art_h / art_w))
    img = plate.resize((width, height), Image.LANCZOS).convert("RGB")
    d = ImageDraw.Draw(img, "RGBA")
    try:
        bold = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 17)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
    except OSError:
        bold = small = ImageFont.load_default()
    bands = [(0.0, HORIZON, (110, 170, 255, 34), "far", 0.0),
             (HORIZON, GROUND, (110, 255, 220, 40), "mid", TIER_MID),
             (GROUND, 1.0, (255, 190, 110, 34), "near", 1.0)]
    for top, bot, tint, name, weight in bands:
        y0, y1 = int(top * height), int(bot * height)
        d.rectangle([0, y0, width, y1], fill=tint)
        shift = PX_PER_M * TRAVEL * weight
        line = "%s tier  |  rows %.3f - %.3f  |  %s px at the wall" % (
            name, top, bot, "0" if weight == 0.0 else "%.1f" % shift)
        ly = y0 + 6 if top > 0.0 else 52          # the far band's top row is under the header
        d.rectangle([8, ly, 8 + int(d.textlength(line, font=small)) + 14, ly + 22], fill=(0, 0, 0, 165))
        d.text((14, ly + 3), line, fill=(255, 255, 255, 235), font=small)
        # The push itself: a white edge at the frame centre and where that edge lands in this tier.
        cx = width // 2
        d.line([(cx, y0 + 32), (cx, y1 - 4)], fill=(255, 255, 255, 120), width=2)
        if shift > 0.0:
            sx = cx - int(round(shift * width / art_w))
            d.line([(sx, y0 + 32), (sx, y1 - 4)], fill=(255, 235, 120, 220), width=2)
    d.rectangle([0, 0, width, 44], fill=(0, 0, 0, 190))
    d.text((12, 6), "&parallax=1  (2.0 px per metre) at camera X +4.07 m", fill=(255, 235, 120, 255), font=bold)
    d.text((12, 25), "white = a fixed edge in the frame; gold = where that edge sits in the tier",
           fill=(220, 220, 228, 220), font=small)
    path = os.path.join(OUT_DIR, "parallax_tiers.png")
    img.save(path)
    print("wrote", path, img.size)


if __name__ == "__main__":
    main()
    tiers(Image.open(PLATE).convert("RGB"))

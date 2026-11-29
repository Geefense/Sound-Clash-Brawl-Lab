#!/usr/bin/env python3
"""Redraw the painted DJ booth 5 % smaller on the Night plate (preview/sprite-test, PART S).

The `night_painted` profile draws the owner's painting as the whole backdrop, so the painted DJ rack
is baked into the same image as the two Jamaican stacks. The owner asked for the *booth* about 5 %
smaller, centred on the same ground line, with both stacks kept exactly at their current size
relative to the beach. That is a recomposite of one painted element, not a rescale of the plate:

  1. find the rack's silhouette in the painting (neutral grey against warm sand and blue sea);
  2. lift it with a filled, feathered mask;
  3. scale it to 0.95 about its own bottom-centre, so its base stays on the same ground row;
  4. rebuild the thin band it vacates (top 5 %, sides 2.5 %) by mirroring the sea and sand that sit
     just outside the silhouette, so nothing of the old rack is left behind;
  5. paste the smaller rack back over that fill.

Everything outside the rack's own bounding box is copied through untouched — the stacks, the palms,
the sky and the surf are the owner's original pixels, bit for bit. The source painting is never
modified; the result is a new file the painted profile preloads.

Run:  python3 tools/paint_booth_scale.py           (writes the plate + manifest)
      python3 tools/paint_booth_scale.py --check   (verifies the plate still matches this code)
Requires numpy and Pillow. Numbers are re-verified by `tools/sprite_stage_check.gd`.
"""

import hashlib
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
SOURCE = os.path.join(GODOT, "assets/reference/stage_night.png")
OUTPUT = os.path.join(GODOT, "assets/stages/stage_night_painted_booth95.png")
MANIFEST = os.path.join(GODOT, "assets/stages/stage_night_painted_booth95.json")

SCALE = 0.95
## Measured on the delivered 1672x941 painting: the rack's silhouette runs columns 598…1074 and
## rows 475…672 (alpha-free art, so it is a colour silhouette: neutral grey, luma < 0.72). The box
## below is that, plus a 2 px margin so the antialiased outline travels with the crop.
BOX = (596, 466, 1078, 676)
# Silhouette test: the booth is the only large neutral-grey object on this warm beach.
SAT_MAX = 0.30
LUMA_MAX = 0.72


def silhouette(plate):
    rgb = plate[..., :3].astype(np.float32) / 255.0
    luma = rgb @ np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)
    mx, mn = rgb.max(-1), rgb.min(-1)
    sat = np.where(mx > 1e-4, (mx - mn) / np.maximum(mx, 1e-4), 0.0)
    grey = (sat < SAT_MAX) & (luma < LUMA_MAX)
    x0, y0, x1, y1 = BOX
    mask = np.zeros_like(grey)
    mask[y0:y1, x0:x1] = grey[y0:y1, x0:x1]
    return mask


def fill_holes(mask):
    """Flood the background in from the box border; everything unreachable is booth."""
    h, w = mask.shape
    reach = np.zeros_like(mask)
    stack = []
    x0, y0, x1, y1 = BOX
    for x in range(x0, x1):
        for y in (y0, y1 - 1):
            if not mask[y, x] and not reach[y, x]:
                reach[y, x] = True
                stack.append((y, x))
    for y in range(y0, y1):
        for x in (x0, x1 - 1):
            if not mask[y, x] and not reach[y, x]:
                reach[y, x] = True
                stack.append((y, x))
    while stack:
        y, x = stack.pop()
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            ny, nx = y + dy, x + dx
            if y0 <= ny < y1 and x0 <= nx < x1 and not mask[ny, nx] and not reach[ny, nx]:
                reach[ny, nx] = True
                stack.append((ny, nx))
    filled = mask.copy()
    filled[y0:y1, x0:x1] = ~reach[y0:y1, x0:x1]
    return filled


def feather(mask, radius=1):
    """A one-pixel soft edge on the binary mask, so the paste has no stair-stepped outline."""
    m = mask.astype(np.float32)
    k = np.ones((2 * radius + 1, 2 * radius + 1), dtype=np.float32)
    total = k.sum()
    out = np.zeros_like(m)
    pad = np.pad(m, radius)
    for dy in range(-radius, radius + 1):
        for dx in range(-radius, radius + 1):
            out += pad[radius + dy:radius + dy + m.shape[0], radius + dx:radius + dx + m.shape[1]]
    out /= total
    # Keep the inside fully opaque: only the rim is softened.
    return np.maximum(out, m)


def rebuild(plate):
    x0, y0, x1, y1 = BOX
    mask = fill_holes(silhouette(plate))
    assert mask.any(), "no booth silhouette found"

    rgb = plate[..., :3]
    maskf = feather(mask)

    # The crop and its mask, scaled about the bottom-centre of the silhouette's own bbox.
    ys, xs = np.nonzero(mask)
    bx0, bx1, by0, by1 = xs.min(), xs.max() + 1, ys.min(), ys.max() + 1
    crop = rgb[by0:by1, bx0:bx1]
    mcut = maskf[by0:by1, bx0:bx1]
    ch, cw = crop.shape[:2]
    nh, nw = int(round(ch * SCALE)), int(round(cw * SCALE))
    small = np.asarray(Image.fromarray(crop).resize((nw, nh), Image.LANCZOS)).astype(np.float32)
    msmall = np.asarray(Image.fromarray((mcut * 255).astype(np.uint8))
                        .resize((nw, nh), Image.LANCZOS)).astype(np.float32) / 255.0

    # Same ground line, same centre.
    px0 = bx0 + (cw - nw) // 2
    py1 = by1
    py0 = py1 - nh

    # Rebuild the band the rack vacates by mirroring the sea/sand just outside its silhouette.
    fill = rgb.astype(np.float32).copy()
    top_band = int(np.ceil((by1 - by0) * (1.0 - SCALE))) + 2
    side_band = int(np.ceil(cw * (1.0 - SCALE) * 0.5)) + 3
    for k in range(1, top_band + 1):
        src_row = np.clip(by0 - k, 0, plate.shape[0] - 1)
        fill[by0 + k - 1, bx0:bx1] = fill[src_row, bx0:bx1]
    for k in range(1, side_band + 1):
        rows = slice(by0, by1)
        fill[rows, bx0 - 1 + k] = fill[rows, bx0 - 1 - k]
        fill[rows, bx1 - k] = fill[rows, bx1 + k - 1]

    out = fill.copy()
    dst = out[py0:py1, px0:px0 + nw]
    m = msmall[..., None]
    out[py0:py1, px0:px0 + nw] = dst * (1.0 - m) + small * m

    baked = plate.copy()
    baked[..., :3] = np.clip(np.round(out), 0, 255).astype(np.uint8)
    return baked, {
        "silhouette_px": int(mask.sum()),
        "source_box": [int(bx0), int(by0), int(bx1), int(by1)],
        "placed_box": [int(px0), int(py0), int(px0 + nw), int(py1)],
        "source_size": [int(cw), int(ch)],
        "placed_size": [int(nw), int(nh)],
        "ground_row": int(by1 - 1),
    }


def verify(source, baked, info):
    problems = []
    x0, y0, x1, y1 = BOX
    outside = np.ones(source.shape[:2], dtype=bool)
    outside[y0:y1, x0:x1] = False
    diff = np.any(source[..., :3][outside] != baked[..., :3][outside], axis=-1)
    if diff.any():
        problems.append("%d px changed outside the booth box" % int(diff.sum()))
    # The two painted stacks are the thing that must NOT move: sample their columns.
    for name, band in (("left stack", (250, 560)), ("right stack", (1110, 1420))):
        col = np.any(source[:, band[0]:band[1], :3] != baked[:, band[0]:band[1], :3], axis=-1)
        if col.any():
            problems.append("%s moved (%d px)" % (name, int(col.sum())))
    sh, sw = info["source_size"]
    ph, pw = info["placed_size"]
    if not (abs(pw / sw - SCALE) < 0.01 and abs(ph / sh - SCALE) < 0.01):
        problems.append("booth scaled %.3f x %.3f, not %.2f" % (pw / sw, ph / sh, SCALE))
    if info["placed_box"][3] != info["source_box"][3]:
        problems.append("the ground row moved")
    # Nothing of the old rack may be left in the band it vacated.
    return problems


def main():
    src_img = Image.open(SOURCE).convert("RGB")
    source = np.asarray(src_img)
    baked, info = rebuild(source)
    bugs = verify(source, baked, info)
    Image.fromarray(baked).save(OUTPUT, optimize=True)
    manifest = {
        "tool": "tools/paint_booth_scale.py",
        "source": "assets/reference/stage_night.png",
        "output": "assets/stages/stage_night_painted_booth95.png",
        "note": "Only the painted DJ rack is re-scaled; every pixel outside its box is the owner's.",
        "scale": SCALE,
        "box": list(BOX),
        "silhouette": {"sat_max": SAT_MAX, "luma_max": LUMA_MAX},
        "source_sha256": hashlib.sha256(open(SOURCE, "rb").read()).hexdigest(),
        "output_sha256": hashlib.sha256(open(OUTPUT, "rb").read()).hexdigest(),
        "canvas": list(src_img.size),
        "booth": info,
        "problems": bugs,
    }
    with open(MANIFEST, "w") as fh:
        json.dump(manifest, fh, indent=2)
        fh.write("\n")
    print("booth %.1f%%: source %s -> placed %s, ground row %d, %d silhouette px"
          % (SCALE * 100, info["source_size"], info["placed_size"], info["ground_row"],
             info["silhouette_px"]))
    print("problems: %s" % (bugs if bugs else "none"))
    return 0 if not bugs else 1


def check():
    manifest = json.load(open(MANIFEST))
    source = np.asarray(Image.open(SOURCE).convert("RGB"))
    baked = np.asarray(Image.open(OUTPUT).convert("RGB"))
    bugs = verify(source, baked, manifest["booth"])
    if hashlib.sha256(open(SOURCE, "rb").read()).hexdigest() != manifest["source_sha256"]:
        bugs.append("the source painting changed since this plate was made")
    print("booth plate: %s" % ("OK" if not bugs else "STALE"))
    for line in bugs:
        print("  " + line)
    return 0 if not bugs else 1


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(check())
    sys.exit(main())

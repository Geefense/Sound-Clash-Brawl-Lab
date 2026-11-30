#!/usr/bin/env python3
"""Key the uploaded BOX pre-contact drawing's solid white background into alpha.

The owner uploaded `assets/sprites/legacy_feedback/box_03b_precontact.jpg` (1264x848, RGB, no
alpha) for the BOX startup beat, right before palm contact. Every other BOX frame is a delivered
transparent PNG, so this drawing needs the same treatment before the scene can preload it:
`box_03b_precontact.png` is written beside the upload (the JPEG is kept byte-identical as the
source of record) with straight alpha, clean edges and no white fringe.

Why the threshold is tight instead of "white becomes transparent"
---------------------------------------------------------------
Feedback's sleeve stripes, the crepe sole of the Clarks and the grin are light, and a loose key
would punch holes in them. But they are CREAM, not paper: every drawn detail sits below 244 in
at least one channel, while the JPEG's background is 249–255 with a channel spread under 6. So a
TIGHT white (the same test the paper passes, the drawing fails) is background wherever it appears
— including the white the pose encloses between the legs and inside the mic-cable loops, which a
border-only flood fill cannot reach. The remaining white is the anti-aliased fringe between the
figure and the paper; that fringe is a blend of ink with white, so its alpha comes from how dark
it is and its RGB is unpremultiplied back against white.

Method
------
1. white = every channel >= WHITE_MIN and the channel spread <= WHITE_SPREAD (JPEG noise makes a
   pure 255 test miss most of the background; the drawing's own light details stay under it);
2. alpha 0 on that white, 255 inside the figure, and on the 3 px fringe a ramp from the pixel's
   own darkness, so a 50 % coverage texel is 50 % opaque;
3. unpremultiply the fringe against white and drop isolated specks (JPEG blocks in the padding)
   so the padding is truly empty for the alpha scissor.

Run:  python3 tools/key_white_background.py           (writes the PNG)
      python3 tools/key_white_background.py --check   (fails if the PNG is not a fresh key)
Requires numpy and Pillow.
"""

import hashlib
import os
import sys
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
SRC = os.path.join(GODOT, "assets/sprites/legacy_feedback/box_03b_precontact.jpg")
OUT = os.path.join(GODOT, "assets/sprites/legacy_feedback/box_03b_precontact.png")

WHITE_MIN = 244
WHITE_SPREAD = 6
# The fringe ramp: below FRINGE_DARK a texel is fully figure, above FRINGE_LIGHT fully gone.
FRINGE_DARK = 184
FRINGE_LIGHT = 244
SPECK_PX = 48


def key(src: np.ndarray) -> np.ndarray:
    rgb = src[..., :3].astype(np.float32)
    h, w = rgb.shape[:2]
    lo = rgb.min(axis=2)
    hi = rgb.max(axis=2)
    bg = (lo >= WHITE_MIN) & ((hi - lo) <= WHITE_SPREAD)

    # 2. The fringe band: figure texels with a background neighbour within 3 px. The band only
    # reaches inward from paper, so the drawing's own 3 px interior stays fully opaque.
    near = bg.copy()
    for _ in range(3):
        grown = near.copy()
        grown[1:, :] |= near[:-1, :]
        grown[:-1, :] |= near[1:, :]
        grown[:, 1:] |= near[:, :-1]
        grown[:, :-1] |= near[:, 1:]
        near = grown
    fringe = near & ~bg

    alpha = np.where(bg, 0.0, 1.0)
    dark = (FRINGE_LIGHT - lo) / (FRINGE_LIGHT - FRINGE_DARK)
    alpha = np.where(fringe, np.clip(dark, 0.0, 1.0), alpha)

    # 4. Unpremultiply the fringe against white: pixel = a*colour + (1-a)*255.
    a3 = alpha[..., None]
    colour = np.where(a3 > 0.004, (rgb - (1.0 - a3) * 255.0) / np.maximum(a3, 0.004), rgb)

    # Drop isolated specks (JPEG blocks left in the padding) before the padding is cleared.
    solid = alpha >= 0.5
    seen = np.zeros((h, w), bool)
    for y in range(h):
        for x in np.flatnonzero(solid[y]):
            if seen[y, x]:
                continue
            stack = [(y, x)]
            seen[y, x] = True
            pts = []
            while stack:
                cy, cx = stack.pop()
                pts.append((cy, cx))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and solid[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
            if len(pts) < SPECK_PX:
                for cy, cx in pts:
                    alpha[cy, cx] = 0.0

    alpha = np.where(alpha < 0.004, 0.0, alpha)
    out = np.empty((h, w, 4), np.uint8)
    out[..., :3] = np.clip(np.round(colour), 0, 255).astype(np.uint8)
    out[..., 3] = np.round(alpha * 255.0).astype(np.uint8)
    # The padding is not drawn (alpha scissor), so give it the drawing's own ink instead of the
    # white it was keyed from: a white fringe would show up as a halo under mip-mapping.
    clear = out[..., 3] == 0
    out[clear, 0] = 26
    out[clear, 1] = 18
    out[clear, 2] = 16
    return out


def main():
    src = np.asarray(Image.open(SRC).convert("RGB"))
    out = key(src)
    if "--check" in sys.argv:
        want = np.asarray(Image.open(OUT).convert("RGBA"))
        if want.shape != out.shape or not np.array_equal(want, out):
            bad = int((want != out).any(axis=-1).sum()) if want.shape == out.shape else -1
            print("FAIL key_white_background: the shipped PNG is not a fresh key (%d px)" % bad)
            return 1
        print("OK key_white_background: %dx%d, alpha matches a fresh key" % (out.shape[1], out.shape[0]))
        return 0
    Image.fromarray(out, "RGBA").save(OUT, optimize=True)
    alpha = out[..., 3]
    print("wrote %s  %dx%d  alpha 0 %.1f%%  alpha 255 %.1f%%  sha256 %s"
          % (os.path.relpath(OUT, GODOT), out.shape[1], out.shape[0],
             100.0 * float((alpha == 0).mean()), 100.0 * float((alpha == 255).mean()),
             hashlib.sha256(open(OUT, "rb").read()).hexdigest()))
    return 0


if __name__ == "__main__":
    sys.exit(main())

"""PART XXXV Worker C — shared measurement helpers.

Everything is measured on the DRAWING's own pixels at the match's locked density
(Match2DArt.LOCKED_PX_PER_M = 488/1.542 = 316.4721 px/m), threshold 0.22 on alpha
(the same threshold Match2DArt's SOLE/bbox comments use).
"""
from PIL import Image
import numpy as np

PX_PER_M = 488.0 / 1.542
THR = int(round(0.22 * 255))  # 56

ROOT = "godot/"

IMG = {
    "idle":        ROOT + "assets/sprites/legacy_feedback/night_grade/idle_01.png",
    "crouch":      ROOT + "assets/sprites/feedback/aligned-crisp/07_crouch_full.png",
    "crouch_cand": ROOT + "assets/sprites/feedback/crouch-candidate-2026-12-08/07_crouch_tight_v1.png",
    "crouch_src":  ROOT + "assets/sprites/feedback/aligned/07_crouch.png",
    "guard":       ROOT + "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/01_df.png",
    "box_active":  ROOT + "assets/sprites/feedback/box-footoff-ground-2026-11-15/Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png",
}

def load(name):
    im = Image.open(IMG[name]).convert("RGBA")
    return np.array(im)

def mask(arr):
    return arr[:, :, 3] > THR

def bbox(m):
    ys, xs = np.nonzero(m)
    if len(ys) == 0:
        return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)

def row_runs(m, y):
    """Contiguous opaque runs (x0, x1 exclusive) on row y."""
    row = m[y]
    runs, start = [], None
    for x, v in enumerate(row):
        if v and start is None:
            start = x
        elif not v and start is not None:
            runs.append((start, x)); start = None
    if start is not None:
        runs.append((start, len(row)))
    return runs

def row_width(m, y):
    r = row_runs(m, y)
    return sum(b - a for a, b in r)

def profile(m):
    b = bbox(m)
    return [(y, row_width(m, y)) for y in range(b[1], b[3])]

def m_(px):
    return px / PX_PER_M

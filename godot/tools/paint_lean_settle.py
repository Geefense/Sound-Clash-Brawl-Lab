#!/usr/bin/env python3
"""Recover the "A TOUCH MORE LEAN" BOX windup (preview/sprite-test, PART T, 2026-11-29).

THE TAKE
--------
`Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4` (1600x540, 60 fps, 10.78 s) is two side-by-side
panels of the SAME five BOX poses: the red panel **A TOUCH MORE LEAN** and the grey panel
**PREVIOUS SUBTLE LEAN**. The owner reviewed both originals and prefers the red take. Read frame by
frame with `imageio-ffmpeg` 9.0.2, the two panels hold the same drawings for poses 2 (stride out),
3 (plant), 4 (BOX) and 5 (follow-through): their sole-aligned silhouettes differ by 0.1 px. Pose 1
(KNEE LIFT) is the one that changed — the red panel's knee lift is labelled
`KNEE LIFT - MOVEMENT CANDIDATE` / `APPEARANCE CLEANUP STILL PENDING`, and its upper body sits
further back over the planted rear Clarks.

Measured on the knee-lift hold (frame 1, t = 0.00 s; also 2.50 s and 6.00 s), after aligning both
panels by the planted rear sole (sole centre x 179.5, sole row 359, figure 335 px crown-to-sole):

    band                      more-lean minus subtle
    hat .. waist centroid               -4.4 px   (-1.3 % of figure height)
    head + torso centroid               -5.0 px   (-1.5 %)
    torso principal-axis tilt           +2.6 deg further back
    waist .. sole centroid              +0.1 px   (0.0 %)   <- legs and shoe do not move

THE MISSING PIECE
-----------------
The runtime art (`box_01_knee_lift.png`, byte-identical to `Subtle lean knee-lift sprite.png`) is
the SUBTLE drawing, so the preview starts the windup on the right pose but never shows the settle
into the deeper lean. The more-lean ORIGINAL drawing is not in this repository: it exists only
inside the 1600x540 comparison video at 335 px tall, which is not usable as a 1024x1536 texture.

So this tool reconstructs it the only faithful way available: it applies the video's own measured
lean to the original illustration, as a per-row horizontal shift that is 0 at the waist row and
grows to LEAN_MAX_FRAC of the figure's crown-to-sole height at the crown, smoothstepped so the
jacket has no crease. Every pixel is COPIED, never resampled: an integer row shift cannot blur the
drawing, the alpha channel, the sole row or the pivot. Nothing is written over the delivery art.

Two outputs, one for each half of the settle (the motion into the deeper lean):

    box_01_knee_lift_lean50.png    50 % of the measured lean   (authored in-between)
    box_01_knee_lift_lean100.png   100 % — the selected take

Run:  python3 tools/paint_lean_settle.py           (rewrites the pair + manifest)
      python3 tools/paint_lean_settle.py --check   (verifies the pair matches this code)
Requires numpy and Pillow.
"""

import hashlib
import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
SRC_DIR = os.path.join(GODOT, "assets/sprites/legacy_feedback")
SRC = os.path.join(SRC_DIR, "box_01_knee_lift.png")

# The measured take (see the module docstring). Fractions of the figure's own crown-to-sole
# height, so the same numbers survive any future resample of the canvas.
LEAN_MAX_FRAC = 0.018       # 1.8 % of 1204 px = 21.7 px at the crown
WAIST_FRAC = 0.50           # lean pivots here: 0 px at and below, full lean at the crown
ALPHA_CUT = 0.22            # the scene's own scissor, used for every geometry measurement

# The video's measurements, recorded in the manifest so the numbers can be re-read rather than
# re-derived from this file.
VIDEO = {
    "file": "Feedback_Baseball_Pitch_BOX_Lean_Comparison.mp4",
    "panel_take": "A TOUCH MORE LEAN",
    "panel_current": "PREVIOUS SUBTLE LEAN",
    "pose": "1 - KNEE LIFT",
    "frames": [1, 151, 361],
    "seconds": [0.0, 2.5, 6.0],
    "figure_px": 335,
    "sole_row": 359,
    "sole_centre_x": 179.5,
    "measured": {
        "upper_centroid_dx_px": -4.4,
        "upper_centroid_dx_frac": -0.013,
        "head_torso_centroid_dx_px": -5.0,
        "head_torso_centroid_dx_frac": -0.015,
        "torso_axis_tilt_deg": 2.6,
        "legs_centroid_dx_px": 0.1,
        "legs_centroid_dx_frac": 0.0,
    },
    "other_poses_identical": ["2 - STRIDE OUT", "3 - PLANT", "4 - BOX", "5 - FOLLOW-THROUGH"],
}

STEPS = [(0.5, "box_01_knee_lift_lean50.png"), (1.0, "box_01_knee_lift_lean100.png")]
MANIFEST = "box_01_knee_lift_lean.json"


def smoothstep(x):
    t = np.clip(x, 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def figure_box(alpha):
    """The drawn figure's rows and columns, at the scissor the scene uses."""
    mask = alpha >= ALPHA_CUT
    ys, xs = np.nonzero(mask)
    return int(ys.min()), int(ys.max()), int(xs.min()), int(xs.max())


def shift_for_rows(height, top, waist):
    """One pixel shift (negative = left, over the rear Clarks) per canvas row."""
    rows = np.arange(height, dtype=np.float64)
    # 0 at the waist row and below, 1 at the crown row.
    t = (waist - rows) / max(waist - top, 1)
    return smoothstep(t)


def lean(src, amount):
    """Copy `src`, shifting each row left by `amount` × the measured lean profile."""
    rgba = np.array(src, dtype=np.uint8)
    h, w = rgba.shape[:2]
    alpha = rgba[..., 3].astype(np.float32) / 255.0
    top, bot, x0, x1 = figure_box(alpha)
    figure_h = bot - top + 1
    waist = top + int(round(WAIST_FRAC * figure_h))
    profile = shift_for_rows(h, top, waist)
    lean_px = amount * LEAN_MAX_FRAC * figure_h

    out = np.zeros_like(rgba)
    # Negative = left, i.e. towards the planted rear Clarks the body settles over.
    shifts = -np.rint(profile * lean_px).astype(int)
    for y in range(h):
        d = int(shifts[y])
        if d <= 0:
            out[y, : w + d] = rgba[y, -d:w]
        else:
            out[y, d:w] = rgba[y, : w - d]
    return out, dict(top=top, bottom=bot, left=x0, right=x1, waist=waist,
                     figure_h=figure_h, lean_px=float(round(lean_px, 2)),
                     shift_at_crown=int(shifts[top]), shift_at_waist=int(shifts[waist]))


def check_inside(before, after):
    """No opaque texel may be pushed off the canvas: the shift only ever travels left."""
    problems = []
    a0 = np.array(before, dtype=np.uint8)[..., 3]
    a1 = np.array(after, dtype=np.uint8)[..., 3]
    kept0 = int((a0 >= int(ALPHA_CUT * 255)).sum())
    kept1 = int((a1 >= int(ALPHA_CUT * 255)).sum())
    if kept0 != kept1:
        problems.append("opaque texel count changed %d -> %d" % (kept0, kept1))
    rows0 = a0.sum(axis=1).astype(np.int64)
    rows1 = a1.sum(axis=1).astype(np.int64)
    # A row may only lose the texels the shift pushed off the left edge; nothing is clipped here.
    clipped = int((rows1 < rows0).sum())
    if clipped:
        problems.append("%d rows lost alpha mass" % clipped)
    return problems, kept0


def build():
    src = Image.open(SRC).convert("RGBA")
    src_bytes = open(SRC, "rb").read()
    report = {"source": os.path.basename(SRC),
              "source_sha256": hashlib.sha256(src_bytes).hexdigest(),
              "source_bytes": len(src_bytes),
              "canvas": list(src.size),
              "lean_max_frac": LEAN_MAX_FRAC,
              "waist_frac": WAIST_FRAC,
              "alpha_cut": ALPHA_CUT,
              "video": VIDEO,
              "steps": []}
    images = {}
    for amount, name in STEPS:
        arr, geom = lean(src, amount)
        img = Image.fromarray(arr, "RGBA")
        problems, kept = check_inside(src, img)
        geom["amount"] = amount
        geom["file"] = name
        geom["opaque_texels"] = kept
        geom["problems"] = problems
        report["steps"].append(geom)
        images[name] = img
    return report, images


def write(report, images):
    for name, img in images.items():
        img.save(os.path.join(SRC_DIR, name))
    report["sha256"] = {name: hashlib.sha256(open(os.path.join(SRC_DIR, name), "rb").read()).hexdigest()
                        for name in images}
    with open(os.path.join(SRC_DIR, MANIFEST), "w") as fh:
        json.dump(report, fh, indent=2, sort_keys=True)
        fh.write("\n")


def check(report, images):
    problems = []
    for name, img in images.items():
        path = os.path.join(SRC_DIR, name)
        if not os.path.exists(path):
            problems.append("missing %s" % name)
            continue
        want = hashlib.sha256(img.tobytes()).hexdigest()
        have = hashlib.sha256(Image.open(path).convert("RGBA").tobytes()).hexdigest()
        if want != have:
            problems.append("%s does not match this code" % name)
        if img.size != tuple(report["canvas"]):
            problems.append("%s is %s, not the source canvas" % (name, img.size))
    for step in report["steps"]:
        problems.extend(step["problems"])
        if step["shift_at_waist"] != 0:
            problems.append("%s moves the waist row" % step["file"])
        if step["shift_at_crown"] >= 0:
            problems.append("%s does not lean left" % step["file"])
    manifest_path = os.path.join(SRC_DIR, MANIFEST)
    if not os.path.exists(manifest_path):
        problems.append("missing %s" % MANIFEST)
    return problems


def main():
    report, images = build()
    if "--check" in sys.argv:
        problems = check(report, images)
        for step in report["steps"]:
            print("%-32s %4.0f %%  crown shift %+3d px  waist %+d px  figure %d px  lean %.1f px"
                  % (step["file"], step["amount"] * 100, step["shift_at_crown"],
                     step["shift_at_waist"], step["figure_h"], step["lean_px"]))
        if problems:
            for p in problems:
                print("FAIL %s" % p)
            sys.exit(1)
        print("OK lean settle matches this code (%d files)" % len(images))
        return
    write(report, images)
    for step in report["steps"]:
        print("wrote %-32s %4.0f %%  crown shift %+3d px  waist %+d px"
              % (step["file"], step["amount"] * 100, step["shift_at_crown"], step["shift_at_waist"]))
    print("wrote %s" % MANIFEST)


if __name__ == "__main__":
    main()

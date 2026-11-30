#!/usr/bin/env python3
"""Measure the five pitcher BOX drawings: which shoe carries the weight, where its sole sits,
and how far the LEAD sole is off the sand in each pose.

Why this tool exists
--------------------
The filename `box_03_plant.png` is misleading. The earlier review found the REAR foot bearing
weight in that drawing and the lead sole landing for the first time in `box_03b_precontact.png`
(authored tick 7), two ticks before palm contact in `box_04_contact.png` (tick 9). This tool
measures that from the pixels instead of trusting the name, and it produces the per-pose
contact-shadow anchors and the weight-bearing-shoe labels the preview and the pose strips use.

Method
------
The figure is ONE connected alpha blob (both shoes are joined through the legs), so the two
Clarks are separated by CUTTING the alpha mask at the bottom 32 % of the drawn figure and taking
connected components there: the shoes are separate at that height even though the legs meet
above it. Each component's sole column is the mean x of its lowest 12 rows, which keeps a
trouser leg from dragging the anchor toward the ankle.

Colour is deliberately NOT used: the cream crepe sole is the brightest part of the shoe and a tan
filter drops it, which is what once made the lead foot read as 25 cm off the ground when it is
really 9.6 cm.

The "ground" for a drawing is the pivot row the scene already anchors on, so a gap is measured in
that drawing's own canvas and converted with that drawing's own pixel scale. A sole is TOUCHING
when its lowest row is within `TOUCH_M` of that ground line (antialiasing and the crepe sole's
soft lower edge).

Run:  python3 tools/box_pose_measure.py
      python3 tools/box_pose_measure.py --check     (fails if the shipped table drifted)
Requires numpy and Pillow.
"""

import json
import os
import sys
from collections import deque

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
SRC_DIR = os.path.join(GODOT, "assets/sprites/legacy_feedback")
OUT = os.path.join(GODOT, "qa", "box_pose_measure.json")

REFERENCE_HEIGHT_M = 1.542
PIVOT_SIZE_WINDUP = REFERENCE_HEIGHT_M / 1204.0
PIVOT_SIZE_PACK = REFERENCE_HEIGHT_M / 488.0
## The pre-contact drawing's own 433 px crown-to-lowest-sole figure (alpha >= 0.22, rows 315-747
## on its 1264x848 canvas).
PIVOT_SIZE_PRECONTACT = REFERENCE_HEIGHT_M / 433.0
ALPHA_CUT = 0.22
## A sole within 2 cm of its drawing's own ground line is on the sand. The two wind-up poses put
## the lead sole 8.3 cm and 9.0 cm up; contact and follow-through put it 0–1.3 cm up (the crepe
## sole's antialiased lower edge), so the threshold has a wide margin either side.
TOUCH_M = 0.02
## Below this the blob is the mic cord's floor loop, not a shoe.
SHOE_MIN_AREA = 2500

# The scene's own FRAMES table: file, pivot x, pivot y, pixel size.
FRAMES = [
    ("box_01_knee_lift.png", 424.0, 1406.0, PIVOT_SIZE_WINDUP),
    ("box_02_stride_out.png", 220.0, 1351.0, PIVOT_SIZE_WINDUP),
    ("box_03_plant.png", 218.5, 1356.0, PIVOT_SIZE_WINDUP),
    # The pre-contact drawing (2026-11-30) is its own one-drawing set keyed from the owner's
    # upload; its pixel scale is the 1.542 m reference over its own 433 px crown-to-lowest-sole
    # figure, and its pivot is the LEAD Clarks sole (lowest row 743, centred on 740.5) because
    # that is the sole the frame must stand on.
    ("box_03b_precontact.png", 740.5, 743.0, PIVOT_SIZE_PRECONTACT),
    ("box_04_contact.png", 901.0, 898.0, PIVOT_SIZE_PACK),
    ("box_05_followthrough.png", 912.0, 900.0, PIVOT_SIZE_PACK),
]

# The authored windup split each variant gives the four startup drawings, in ticks. The new
# pre-contact drawing sits between the plant and the palm contact, so it takes its flash out of
# the earlier holds; every split still sums to the 9 startup ticks, which is what keeps palm
# contact on tick 9.
VARIANTS = {"3222": [3, 2, 2, 2], "4212": [4, 2, 1, 2], "4311": [4, 3, 1, 1]}


def components(mask):
    """8-connected components of a boolean mask, as point lists."""
    h, w = mask.shape
    seen = np.zeros((h, w), bool)
    out = []
    for y in range(h):
        for x in np.flatnonzero(mask[y]):
            if seen[y, x]:
                continue
            stack = deque([(y, x)])
            seen[y, x] = True
            pts = []
            while stack:
                cy, cx = stack.popleft()
                pts.append((cy, cx))
                for dy in (-1, 0, 1):
                    for dx in (-1, 0, 1):
                        ny, nx = cy + dy, cx + dx
                        if 0 <= ny < h and 0 <= nx < w and mask[ny, nx] and not seen[ny, nx]:
                            seen[ny, nx] = True
                            stack.append((ny, nx))
            out.append(pts)
    return out


def measure(path, pivot_x, pivot_y, px):
    img = Image.open(path).convert("RGBA")
    alpha = np.asarray(img).astype(np.float32)[..., 3] / 255.0
    solid = alpha >= ALPHA_CUT
    ys = np.flatnonzero(solid.any(axis=1))
    top, bottom = int(ys.min()), int(ys.max())
    band = np.zeros_like(solid)
    band[int(bottom - 0.32 * (bottom - top)):bottom + 1] = True

    shoes = []
    for pts in components(solid & band):
        if len(pts) < SHOE_MIN_AREA:
            continue
        arr = np.array(pts)
        low = int(arr[:, 0].max())
        sole = arr[arr[:, 0] >= low - 11]
        cx = float(sole[:, 1].mean())
        gap_px = max(0, int(round(pivot_y)) - low)
        gap_m = gap_px * px
        shoes.append({
            "centre_px": round(cx, 1),
            "x_range": [int(sole[:, 1].min()), int(sole[:, 1].max())],
            "lowest_row": low,
            "sole_width_px": int(sole[:, 1].max() - sole[:, 1].min() + 1),
            "gap_px": gap_px,
            "gap_m": round(gap_m, 4),
            "touching": gap_m <= TOUCH_M,
            # The shadow anchor in metres on the actor's plane: the scene anchors the drawing on
            # its pivot column, so a texel column is (col − pivot_x) · px from the origin.
            "anchor_x_m": round((cx - pivot_x) * px, 4),
        })
    shoes.sort(key=lambda s: s["centre_px"])
    lead = shoes[-1] if shoes else None
    # Weight-bearing: the shoe on the sand; if both are down, the one drawn lowest and widest.
    touching = [s for s in shoes if s["touching"]]
    bearing = min(touching or shoes, key=lambda s: (s["gap_px"], -s["sole_width_px"])) if shoes else None
    return {
        "file": os.path.basename(path),
        "canvas": [img.width, img.height],
        "figure_rows": [top, bottom],
        "pivot": [pivot_x, pivot_y],
        "pixel_size": round(px, 9),
        "shoes": shoes,
        "lead_shoe": lead,
        "weight_bearing": bearing,
        "lead_sole_width_m": round(lead["sole_width_px"] * px, 4) if lead else 0.0,
    }


def main():
    rows = [measure(os.path.join(SRC_DIR, f), px, py, ps) for f, px, py, ps in FRAMES]

    print(f"{'drawing':24s} {'lead sole':>34s}  {'weight-bearing sole':>34s}")
    for r in rows:
        lead = r["lead_shoe"]
        bear = r["weight_bearing"]
        print(f"{r['file']:24s} x={lead['centre_px']:6.1f} gap={lead['gap_m']:6.4f} m "
              f"{'DOWN' if lead['touching'] else 'AIR ':>4s}     "
              f"x={bear['centre_px']:6.1f} gap={bear['gap_m']:6.4f} m "
              f"anchor={bear['anchor_x_m']:+.3f} m")

    # Airborne accounting, per variant, straight from the drawings: the authored startup ticks
    # are 0…8 split over the four wind-up drawings, and a tick is airborne for the lead foot
    # unless the lead sole of the drawing it shows is on the sand.
    variants = {}
    for name, split in VARIANTS.items():
        airborne = 0
        last_air = 0
        for i, ticks in enumerate(split):
            if not rows[i]["lead_shoe"]["touching"]:
                airborne += ticks
                last_air = ticks
        variants[name] = {
            "startup_split": split,
            "startup_ticks": sum(split),
            "lead_airborne_ticks": airborne,
            "last_airborne_hold": last_air,
            "lead_lands_tick": sum(split) - split[-1],
            "contact_drawing": rows[4]["file"],
        }

    payload = {"touch_m": TOUCH_M, "frames": rows, "variants": variants}
    text = json.dumps(payload, indent=2) + "\n"
    if "--check" in sys.argv:
        want = open(OUT).read() if os.path.exists(OUT) else ""
        if want != text:
            print("FAIL box_pose_measure: the shipped table no longer matches the drawings")
            return 1
        print("OK box_pose_measure: table matches the drawings")
        return 0
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    open(OUT, "w").write(text)
    for name, v in variants.items():
        print(f"  {name}: startup {v['startup_ticks']} ticks · lead airborne "
              f"{v['lead_airborne_ticks']} · last airborne hold {v['last_airborne_hold']} "
              f"· lead lands tick {v['lead_lands_tick']} in {v['contact_drawing']}")
    print(f"wrote {os.path.relpath(OUT, GODOT)}")
    return 0


if __name__ == "__main__":
    sys.exit(main())

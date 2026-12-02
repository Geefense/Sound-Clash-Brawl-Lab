#!/usr/bin/env python3
"""Measure the twelve drawings the Move Showcase plays, and pin each one's foot pivot and scale.

Why this tool exists
--------------------
The showcase mixes drawings that were drawn on two different canvases and at two different body
sizes: the aligned 17-pose pack (1536x1024) and the four-key walk panel (460x620). Dropped into one
scene at one pixel size, the walk renders 1.45 m next to a 1.56 m idle — the "shrinking across
moves" the owner sees. So every selected drawing is measured here, once, and the numbers it prints
are the ones `MoveShowcase.gd` declares:

  * `pivot`  — one horizontal anchor per drawing family (the pack's manifest column 768, the walk
    panel's sole column 229.7, both already used by the shipped art) and, vertically, the pose's
    OWN lowest drawn row (alpha >= 0.22). The shared column is what keeps the body from jittering
    left and right between poses of one move — a per-pose sole column would slide the idle, guard
    and point by 8 cm and the walk keys by 46 cm; the per-pose row is what keeps every pose's
    lowest point exactly on Y = 0 instead of sinking the knockdown or floating the gut punch.

  * `contact_x_px` / `anchor_x_m` — where the drawn sole (the widest run of pixels in the 12 rows
    above the lowest row) actually is, relative to that anchor: the contact shadow's x.
  * `px`     — the canvas scale, ONE per drawing family, not per frame: the pack's idle is
    1.542 m over its own measured figure, and the walk panel's CONTACT A is 1.542 m over its own.
    A per-frame normalisation was rejected deliberately: it would flatten the walk's bob (the pass
    pose is shorter because the knee is bent) and inflate the knockdown by ~66 %, which is not a
    consistent kit, it is a lie about the character's size. Each pose's own 1.542 m scale is
    recorded beside the applied one so the disagreement stays visible instead of disappearing.

The heights this produces, per pose, are printed as a table: `rendered` is the figure height the
scene will actually draw, so "no shrinking" is a measurement, not an assertion.

Run:  python3 tools/move_pose_measure.py
      python3 tools/move_pose_measure.py --check    (fails if the shipped table drifted)
Requires numpy and Pillow. `qa/move_pose_measure.json` is the machine-readable copy the check and
the AGENTS.md table quote.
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
OUT = os.path.join(GODOT, "qa", "move_pose_measure.json")

REFERENCE_HEIGHT_M = 1.542
ALPHA_CUT = 0.22
## Below this a bottom-band blob is the mic cord's floor loop or a shadow smudge, not a shoe.
SHOE_MIN_AREA = 2500
## The sole's own rows: the widest run is found in the 12 rows above the lowest drawn row, which is
## deep enough to cross a crepe sole and shallow enough to stay under an ankle.
SOLE_BAND_PX = 12

# The showcase's own frame table. `family` is the drawing set whose canvas scale it shares;
# `hold` is the authored hold in seconds (60 Hz ticks where the hold matters); `label` is what the
# HUD prints. The order is the order the categories play.
FRAMES = [
    # a) IDLE — the pack's approved idle, cord already entering the jacket (v1 treatment).
    {"category": "idle", "file": "idle_01.png", "family": "pack", "label": "IDLE",
     "hold": 0.75, "note": "aligned pack 01_idle, jacket-entry cord"},
    # b) WALK — the only complete cycle in the repository: four keys at half a 132 BPM beat each.
    {"category": "walk", "file": "walk_01_contact_a.png", "family": "walk", "label": "CONTACT A",
     "hold": 0.2273, "note": "four-key walk, step 1 contact"},
    {"category": "walk", "file": "walk_02_pass_a.png", "family": "walk", "label": "PASS A",
     "hold": 0.2273, "note": "four-key walk, step 1 pass"},
    {"category": "walk", "file": "walk_03_contact_b.png", "family": "walk", "label": "CONTACT B",
     "hold": 0.2273, "note": "four-key walk, step 2 contact"},
    {"category": "walk", "file": "walk_04_pass_b.png", "family": "walk", "label": "PASS B",
     "hold": 0.2273, "note": "four-key walk, step 2 pass"},
    # c) SWAY / GUARD — the held block with the APPROVED jacket-entry cable (v1), and the crouch.
    {"category": "sway", "file": "move_guard_block.png", "family": "pack", "label": "GUARD",
     "hold": 0.9, "note": "08_block with the approved v1 jacket-entry cord"},
    {"category": "sway", "file": "move_guard_crouch.png", "family": "pack", "label": "CROUCH",
     "hold": 0.6, "note": "07_crouch, low guard"},
    # d) HIT REACTION / KNOCKDOWN — the pack's four reaction drawings, in impact order.
    {"category": "hit", "file": "move_hit_gut_punch.png", "family": "pack", "label": "GUT PUNCH",
     "hold": 0.18, "note": "16_gut_punch, body hit fold"},
    {"category": "hit", "file": "move_hit_recoil.png", "family": "pack", "label": "C RECOIL",
     "hold": 0.22, "note": "03_c_recoil, launch recoil"},
    {"category": "hit", "file": "move_hit_dizzy.png", "family": "pack", "label": "DIZZY",
     "hold": 0.45, "note": "05_dizzy_bogle, stagger"},
    {"category": "hit", "file": "move_hit_knockout.png", "family": "pack", "label": "KNOCKDOWN",
     "hold": 1.2, "note": "02_knockout, downed"},
    # e) POINT / LIGHT STRIKE — the pack's mic point, the light-attack silhouette.
    {"category": "point", "file": "09_point.png", "family": "pack", "label": "POINT",
     "hold": 0.9, "note": "09_point, mic point / poke"},
]

CATEGORIES = ["idle", "walk", "sway", "hit", "point"]
CATEGORY_LABELS = {
    "idle": "IDLE",
    "walk": "WALK / SWAGGER",
    "sway": "SWAY / GUARD",
    "hit": "HIT / KNOCKDOWN",
    "point": "POINT / LIGHT STRIKE",
}

## The family scale is anchored on the drawing that IS the standing reference for that set, so the
## kit has one body size instead of one per canvas.
FAMILY_ANCHOR = {"pack": "idle_01.png", "walk": "walk_01_contact_a.png"}

## The horizontal anchor each family already draws to: the aligned pack's manifest column 768
## (the shipped game's common grounded anchor, also the drill's idle pivot) and the four-key walk
## panel's authored sole column 229.7 (see `tools/sprite_stage_metrics.gd`).
FAMILY_ANCHOR_X = {"pack": 768.0, "walk": 229.7}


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


def measure(path):
    """Alpha geometry of one drawing: bbox, figure height, ground-contact pivot and shoes."""
    img = Image.open(path).convert("RGBA")
    alpha = np.asarray(img).astype(np.float32)[..., 3] / 255.0
    solid = alpha >= ALPHA_CUT
    rows = np.flatnonzero(solid.any(axis=1))
    if rows.size == 0:
        raise SystemExit(f"FAIL {path}: no pixels above alpha {ALPHA_CUT}")
    top, bottom = int(rows.min()), int(rows.max())
    cols = np.flatnonzero(solid.any(axis=0))

    # Ground contact: the widest run of drawn pixels in the SOLE_BAND_PX rows above the lowest
    # drawn row. A shoe crosses the whole band; a cord loop or a shadow does not.
    band = solid[max(bottom - SOLE_BAND_PX, 0):bottom + 1]
    width = band.sum(axis=0)
    best_lo, best_hi, run_start = 0, 0, -1
    for x in range(solid.shape[1] + 1):
        occupied = x < solid.shape[1] and width[x] > 0
        if occupied and run_start < 0:
            run_start = x
        if (not occupied or x == solid.shape[1]) and run_start >= 0:
            end = x - 1
            if (end - run_start) > (best_hi - best_lo):
                best_lo, best_hi = run_start, end
            run_start = -1
    contact_x = (best_lo + best_hi) * 0.5

    # Shoes: the bottom 32 % of the figure, split into connected components, so the two Clarks can
    # be told apart even though the legs meet above them (same method as box_pose_measure.py).
    cut = int(bottom - 0.32 * (bottom - top))
    shoes = []
    for pts in components(solid[cut:bottom + 1]):
        if len(pts) < SHOE_MIN_AREA:
            continue
        arr = np.array(pts) + np.array([cut, 0])
        low = int(arr[:, 0].max())
        sole = arr[arr[:, 0] >= low - (SOLE_BAND_PX - 1)]
        shoes.append({
            "centre_px": round(float(sole[:, 1].mean()), 1),
            "lowest_row": low,
            "sole_width_px": int(sole[:, 1].max() - sole[:, 1].min() + 1),
        })
    shoes.sort(key=lambda s: s["centre_px"])

    return {
        "canvas": [int(img.width), int(img.height)],
        "bbox": [int(cols.min()), top, int(cols.max() - cols.min() + 1), bottom - top + 1],
        "rows": [top, bottom],
        "figure_px": bottom - top + 1,
        "contact_x_px": round(contact_x, 1),
        "bottom": bottom,
        "contact_width_px": int(best_hi - best_lo + 1),
        "shoes": shoes,
    }


def build():
    measured = {}
    for spec in FRAMES:
        path = os.path.join(SRC_DIR, spec["file"])
        if not os.path.isfile(path):
            raise SystemExit(f"FAIL missing drawing {path}")
        measured[spec["file"]] = measure(path)

    family_px = {}
    for family, anchor in FAMILY_ANCHOR.items():
        family_px[family] = REFERENCE_HEIGHT_M / measured[anchor]["figure_px"]

    frames = []
    for spec in FRAMES:
        m = measured[spec["file"]]
        scale = family_px[spec["family"]]
        anchor_x = FAMILY_ANCHOR_X[spec["family"]]
        frames.append({
            "category": spec["category"],
            "file": spec["file"],
            "family": spec["family"],
            "label": spec["label"],
            "hold": spec["hold"],
            "note": spec["note"],
            "canvas": m["canvas"],
            "bbox": m["bbox"],
            "figure_px": m["figure_px"],
            "pivot": [anchor_x, float(m["bottom"])],
            "contact_x_px": m["contact_x_px"],
            "anchor_x_m": round((m["contact_x_px"] - anchor_x) * scale, 4),
            "px": round(scale, 9),
            "own_px": round(REFERENCE_HEIGHT_M / m["figure_px"], 9),
            "rendered_m": round(m["figure_px"] * scale, 3),
            "own_height_m": REFERENCE_HEIGHT_M,
            "shoes": m["shoes"],
            "contact_width_px": m["contact_width_px"],
        })
    return {
        "reference_height_m": REFERENCE_HEIGHT_M,
        "alpha_cut": ALPHA_CUT,
        "family_px": {k: round(v, 9) for k, v in family_px.items()},
        "categories": CATEGORIES,
        "frames": frames,
    }


def report(data):
    print("\n=== MOVE SHOWCASE — measured foot pivots and canvas scales ===")
    for family, px in data["family_px"].items():
        anchor = FAMILY_ANCHOR[family]
        entry = next(f for f in data["frames"] if f["file"] == anchor)
        print(f"family {family:<5} {px:.9f} m/px  (= {REFERENCE_HEIGHT_M} m / "
              f"{entry['figure_px']} px on {anchor})")
    print("\n| category | drawing | canvas | pivot | fig px | applied m/px | rendered m | own m/px | sole x m |")
    print("| --- | --- | --- | --- | --- | --- | --- | --- | --- |")
    for f in data["frames"]:
        print("| %s | `%s` | %dx%d | (%.1f, %.0f) | %d | %.6f | %.3f | %.6f | %+.3f |"
              % (f["category"], f["file"], f["canvas"][0], f["canvas"][1], f["pivot"][0],
                 f["pivot"][1], f["figure_px"], f["px"], f["rendered_m"], f["own_px"],
                 f["anchor_x_m"]))
    heights = [f["rendered_m"] for f in data["frames"] if f["category"] in ("idle", "sway", "point")]
    walk = [f["rendered_m"] for f in data["frames"] if f["category"] == "walk"]
    print("\nstanding group (idle/guard/crouch/point): %.3f … %.3f m" % (min(heights), max(heights)))
    print("walk cycle: %.3f … %.3f m (the bob is the drawing's own, not a scale error)"
          % (min(walk), max(walk)))
    print("fell poses: %s" % ", ".join(
        "%s %.3f m" % (f["label"], f["rendered_m"]) for f in data["frames"]
        if f["category"] == "hit"))
    print("\nEvery pose's contact point is the pivot the scene seats on Y = 0, so no frame floats "
          "or sinks:\nits lowest drawn row IS the ground line.")


def main():
    data = build()
    check = "--check" in sys.argv
    if check:
        if not os.path.isfile(OUT):
            print("FAIL move_pose_measure: no shipped table to compare against")
            return 1
        with open(OUT, encoding="utf-8") as fh:
            shipped = json.load(fh)
        if shipped != json.loads(json.dumps(data)):
            print("FAIL move_pose_measure: the shipped qa/move_pose_measure.json does not match "
                  "the drawings — re-run tools/move_pose_measure.py")
            return 1
        print("OK move_pose_measure: %d drawings match qa/move_pose_measure.json"
              % len(data["frames"]))
        return 0
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, "w", encoding="utf-8") as fh:
        json.dump(data, fh, indent=1)
        fh.write("\n")
    report(data)
    print("\nwrote %s" % os.path.relpath(OUT, GODOT))
    return 0


if __name__ == "__main__":
    sys.exit(main())

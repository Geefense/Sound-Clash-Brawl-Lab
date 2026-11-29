#!/usr/bin/env python3
"""Bake the Night lighting pass on Feedback (preview/sprite-test, PART R, 2026-11-29).

The painted Night backdrop is lit all the way across, so the delivered sprite's broad highlights
— the open BOX palm, the face under the hat, the tan Clarks — sat on the same value as the
painting's lit sand and stopped reading. This tool grades the SAME five drawings into
`assets/sprites/legacy_feedback/night_grade/`; the preview swaps to those copies only while
`night_painted` is drawing, and swaps straight back everywhere else. Nothing is overwritten: the
delivery PNGs stay byte-identical, and the alpha channel is copied through untouched, so the
silhouette, the sole row and the per-frame pixel scale are all exactly the ones the scene already
places.

What the grade does, in order:
  1. cooler shadows — a per-channel gain (R down, B up) weighted to the darks, which cools the
     burgundy jacket instead of greying it;
  2. broad highlights down — a luma knee that scales the brightest ~5 % of the figure by up to
     30 %, multiplicatively, so the palm keeps its shape and the BOX still reads;
  3. the red jacket stays readable — that knee is attenuated by red dominance, so burgundy costs
     a few per cent where tan costs a quarter;
  4. a warm string-light edge on the silhouette, weighted by WORLD HEIGHT above the sole, so it
     lands on the hat and shoulders in every pose (the loop mixes a 1024x1536 pitcher canvas with
     the 1536x1024 contact canvas, where the figure sits in a different UV band entirely).

Run:  python3 tools/bake_night_fighter_grade.py           (rewrites the graded set)
      python3 tools/bake_night_fighter_grade.py --check   (verifies the set matches this code)
Requires numpy and Pillow. Numbers are mirrored in `SpriteStageTest.night_fighter_light_params()`
and written to `night_grade/grade.json`; `tools/sprite_stage_check.gd` re-measures the delivered
pixels against it, so a stale or hand-edited PNG fails the suite.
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
OUT_DIR = os.path.join(SRC_DIR, "night_grade")

REFERENCE_HEIGHT_M = 1.542
PIVOT_SIZE_WINDUP = REFERENCE_HEIGHT_M / 1204.0     # the pitcher set's 1204 px standing figure
PIVOT_SIZE_PACK = REFERENCE_HEIGHT_M / 488.0        # the aligned pack's 488 px figure

# The scene's own FRAMES table, pivot for pivot: (file, pivot x, pivot y, pixel size).
FRAMES = [
    ("box_01_knee_lift.png", 424.0, 1406.0, PIVOT_SIZE_WINDUP),
    ("box_02_stride_out.png", 220.0, 1351.0, PIVOT_SIZE_WINDUP),
    ("box_03_plant.png", 218.5, 1356.0, PIVOT_SIZE_WINDUP),
    ("box_04_contact.png", 901.0, 898.0, PIVOT_SIZE_PACK),
    ("box_05_followthrough.png", 912.0, 900.0, PIVOT_SIZE_PACK),
]

# ---- the grade -------------------------------------------------------------------------------
HIGHLIGHT_AMOUNT = 0.30
HIGHLIGHT_START = 0.58
HIGHLIGHT_FULL = 0.92
HIGHLIGHT_RED_PROTECT = 0.82
SHADOW_GAIN = (0.82, 0.94, 1.16)
SHADOW_START = 0.14
SHADOW_END = 0.46
RIM_COLOUR = (1.0, 0.72, 0.42)
RIM_AMOUNT = 0.52
RIM_WORLD_M = 0.008
RIM_BOTTOM_M = 0.94
RIM_TOP_M = 1.14
ALPHA_CUT = 0.22
LUMA = np.array([0.2126, 0.7152, 0.0722], dtype=np.float32)


def smoothstep(edge0, edge1, x):
    t = np.clip((x - edge0) / (edge1 - edge0), 0.0, 1.0)
    return t * t * (3.0 - 2.0 * t)


def shifted(field, dy, dx):
    """`field` moved by (dy, dx) texels, zero-filled, so a neighbour outside the canvas reads 0."""
    out = np.zeros_like(field)
    h, w = field.shape
    ys, yd = (slice(dy, h), slice(0, h - dy)) if dy >= 0 else (slice(0, h + dy), slice(-dy, h))
    xs, xd = (slice(dx, w), slice(0, w - dx)) if dx >= 0 else (slice(0, w + dx), slice(-dx, w))
    out[yd, xd] = field[ys, xs]
    return out


def grade(src, pivot_x, pivot_y, px):
    rgb = src[..., :3].astype(np.float32) / 255.0
    alpha = src[..., 3].astype(np.float32) / 255.0
    luma = rgb @ LUMA

    # 1. Cooler shadows: R down, B up, weighted to the darks.
    dark = 1.0 - smoothstep(SHADOW_START, SHADOW_END, luma)
    gain = np.stack([1.0 + (SHADOW_GAIN[i] - 1.0) * dark for i in range(3)], axis=-1)
    out = rgb * gain

    # 2 + 3. Broad highlights down, with the jacket's red protected.
    knee = smoothstep(HIGHLIGHT_START, HIGHLIGHT_FULL, luma)
    redness = np.clip((out[..., 0] - np.maximum(out[..., 1], out[..., 2]))
                      / np.maximum(out[..., 0], 1e-3), 0.0, 1.0)
    protect = 1.0 - HIGHLIGHT_RED_PROTECT * smoothstep(0.12, 0.50, redness)
    out = out * (1.0 - HIGHLIGHT_AMOUNT * knee * protect)[..., None]

    # 4. Warm string-light edge: silhouette only, by world height above the frame's own sole.
    step_x = max(1, int(round(RIM_WORLD_M / px * 0.9)))
    step_y = max(1, int(round(RIM_WORLD_M / px * 0.7)))
    big = max(2, int(round(RIM_WORLD_M / px * 1.9)))
    edge = np.zeros_like(alpha)
    for dy, dx in ((0, step_x), (0, -step_x), (step_y, 0), (-step_y, 0),
                   (step_y, step_x), (-step_y, -step_x), (big, big), (-big, -big)):
        edge = np.maximum(edge, 1.0 - shifted(alpha, dy, dx))
    rows = np.arange(out.shape[0], dtype=np.float32)
    height_m = (pivot_y - rows) * px
    top = smoothstep(RIM_BOTTOM_M, RIM_TOP_M, height_m)
    rim = np.clip(edge * top[:, None] * RIM_AMOUNT, 0.0, 1.0)[..., None]
    out = out * (1.0 - rim) + np.array(RIM_COLOUR, dtype=np.float32) * rim

    # The transparent padding is not drawn at all (alpha scissor), so it keeps its authored RGB:
    # baking anything there would only show up as a halo once the texture is mip-mapped.
    keep = (alpha < ALPHA_CUT)[..., None]
    out = np.where(keep, rgb, out)
    out = np.clip(out, 0.0, 1.0)

    baked = np.empty_like(src)
    baked[..., :3] = np.round(out * 255.0).astype(np.uint8)
    baked[..., 3] = src[..., 3]
    return baked


def metrics(src, baked):
    """Before/after numbers for the report, measured on the same masks in both images."""
    a = src[..., :3].astype(np.float32) / 255.0
    b = baked[..., :3].astype(np.float32) / 255.0
    alb = src[..., 3] / 255.0
    drawn = alb >= 0.5
    la, lb = a @ LUMA, b @ LUMA
    hi = drawn & (la > 0.72)
    red = drawn & ((a[..., 0] - np.maximum(a[..., 1], a[..., 2])) > 0.12)
    dark = drawn & (la < 0.30)
    out = {
        "highlight_px": int(hi.sum()),
        "highlight_luma": [round(float(la[hi].mean()), 4), round(float(lb[hi].mean()), 4)],
        "red_px": int(red.sum()),
        "red_luma": [round(float(la[red].mean()), 4), round(float(lb[red].mean()), 4)],
        "shadow_b_over_r": [round(float((a[dark][:, 2] / np.maximum(a[dark][:, 0], 1e-3)).mean()), 4),
                            round(float((b[dark][:, 2] / np.maximum(b[dark][:, 0], 1e-3)).mean()), 4)],
    }
    if hi.any():
        out["highlight_drop_pct"] = round(100.0 * (1.0 - float(lb[hi].mean()) / float(la[hi].mean())), 2)
    if red.any():
        out["red_drop_pct"] = round(100.0 * (1.0 - float(lb[red].mean()) / float(la[red].mean())), 2)
    return out


def bake_all():
    results = []
    for name, px_x, px_y, px in FRAMES:
        path = os.path.join(SRC_DIR, name)
        img = Image.open(path).convert("RGBA")
        src = np.asarray(img)
        baked = grade(src, px_x, px_y, px)
        out_path = os.path.join(OUT_DIR, name)
        os.makedirs(OUT_DIR, exist_ok=True)
        Image.fromarray(baked, "RGBA").save(out_path, optimize=True)
        results.append({
            "file": name,
            "source_sha256": hashlib.sha256(open(path, "rb").read()).hexdigest(),
            "baked_sha256": hashlib.sha256(open(out_path, "rb").read()).hexdigest(),
            "canvas": list(img.size),
            "pivot": [px_x, px_y],
            # Full precision on purpose: `check()` re-bakes from this value, and its texel step is
            # rounded to whole pixels, so a truncated scale can land on the other side of .5.
            "pixel_size": float(px),
            "metrics": metrics(src, baked),
        })
        m = results[-1]["metrics"]
        print("%s  %dx%d  highlights %+.1f%%  jacket %+.1f%%  shadow b/r %.3f→%.3f"
              % (name, img.size[0], img.size[1], -m.get("highlight_drop_pct", 0.0),
                 -m.get("red_drop_pct", 0.0), m["shadow_b_over_r"][0], m["shadow_b_over_r"][1]))
    manifest = {
        "tool": "tools/bake_night_fighter_grade.py",
        "note": "Night-only grade of the delivered BOX frames; the sources are untouched.",
        "params": {
            "highlight_amount": HIGHLIGHT_AMOUNT, "highlight_start": HIGHLIGHT_START,
            "highlight_full": HIGHLIGHT_FULL, "highlight_red_protect": HIGHLIGHT_RED_PROTECT,
            "shadow_gain": list(SHADOW_GAIN), "shadow_start": SHADOW_START,
            "shadow_end": SHADOW_END, "rim_colour": list(RIM_COLOUR),
            "rim_amount": RIM_AMOUNT, "rim_world_m": RIM_WORLD_M,
            "rim_bottom_m": RIM_BOTTOM_M, "rim_top_m": RIM_TOP_M, "alpha_cut": ALPHA_CUT,
        },
        "frames": results,
    }
    with open(os.path.join(OUT_DIR, "grade.json"), "w") as fh:
        json.dump(manifest, fh, indent=2)
        fh.write("\n")
    return manifest


def check():
    manifest = json.load(open(os.path.join(OUT_DIR, "grade.json")))
    bad = []
    for record in manifest["frames"]:
        name = record["file"]
        src = np.asarray(Image.open(os.path.join(SRC_DIR, name)).convert("RGBA"))
        want = grade(src, record["pivot"][0], record["pivot"][1], record["pixel_size"])
        got = np.asarray(Image.open(os.path.join(OUT_DIR, name)).convert("RGBA"))
        if got.shape != want.shape or not np.array_equal(got, want):
            diff = int((got != want).any(axis=-1).sum()) if got.shape == want.shape else -1
            bad.append("%s differs from a fresh bake (%d px)" % (name, diff))
        if record["source_sha256"] != hashlib.sha256(
                open(os.path.join(SRC_DIR, name), "rb").read()).hexdigest():
            bad.append("%s: the delivery PNG changed since the bake" % name)
    print("night_grade: %d frames, %s" % (len(manifest["frames"]),
                                         "OK" if not bad else "STALE"))
    for line in bad:
        print("  " + line)
    return 0 if not bad else 1


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(check())
    bake_all()

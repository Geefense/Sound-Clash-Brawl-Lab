#!/usr/bin/env python3
"""Bake the Night lighting pass on Feedback (preview/sprite-test, PART R, 2026-11-29).

The painted Night backdrop is lit all the way across, so the delivered sprite's broad highlights
— the open BOX palm, the face under the hat, the tan Clarks — sat on the same value as the
painting's lit sand and stopped reading. This tool grades the SAME drawings into
`assets/sprites/legacy_feedback/night_grade/`; the preview swaps to those copies only while
`night_painted` is drawing, and swaps straight back everywhere else. Nothing is overwritten: the
delivery PNGs stay byte-identical, and the alpha channel is copied through untouched, so the
silhouette, the sole row and the per-frame pixel scale are all exactly the ones the scene already
places. PART V adds the practice drill's two drawings — the ready idle and the defender's hitstun
pose — so every illustrated fighter in the drill shares the one grade.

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
# PART XI: the sprites baked from the rigged GLB (`tools/bake_3d_to_2d_sprites.gd`) are graded with
# the SAME parameters, so the 2.5D bake sits on the Night beach like the hand-drawn kit. Their
# placement is read from the bake manifest instead of being retyped here: one canvas, one measured
# m/px, one sole row for the whole set.
BAKED_DIR = os.path.join(GODOT, "assets/sprites/feedback_baked")
BAKED_NIGHT_DIR = os.path.join(BAKED_DIR, "night_grade")
BAKED_MANIFEST = os.path.join(GODOT, "qa/feedback_baked_measure.json")


def baked_frames():
    if not os.path.exists(BAKED_MANIFEST):
        return []
    manifest = json.load(open(BAKED_MANIFEST))
    width = float(manifest["canvas"][0])
    ground = float(manifest["ground_row"])
    px = float(manifest["m_per_px"])
    out = []
    for frame in manifest["frames"]:
        name = frame["file"]
        out.append((name, "assets/sprites/feedback_baked/" + name, width * 0.5, ground, px))
    return out

REFERENCE_HEIGHT_M = 1.542
PIVOT_SIZE_WINDUP = REFERENCE_HEIGHT_M / 1204.0     # the pitcher set's 1204 px standing figure
PIVOT_SIZE_PACK = REFERENCE_HEIGHT_M / 488.0        # the aligned pack's 488 px figure
PIVOT_SIZE_PRECONTACT = REFERENCE_HEIGHT_M / 433.0  # the pre-contact drawing's own figure
# PART X: the Move Showcase's four-key walk panel is drawn smaller on its own 460x620 canvas, so
# it takes its own canvas scale (1.542 m over CONTACT A's 460 px figure) — the same number
# `tools/move_pose_measure.py` measures and `MoveShowcase.gd` declares.
PIVOT_SIZE_WALK = REFERENCE_HEIGHT_M / 460.0

# The scene's own FRAMES table, pivot for pivot: (output file, source under godot/, pivot x,
# pivot y, pixel size).
FRAMES = [
    ("box_01_knee_lift.png", "assets/sprites/legacy_feedback/box_01_knee_lift.png",
     424.0, 1406.0, PIVOT_SIZE_WINDUP),
    # PART T: the knee-lift settle steps. Same canvas, same pivot, same scale as the pose they
    # settle from, so they grade and place exactly like it.
    ("box_01_knee_lift_lean50.png", "assets/sprites/legacy_feedback/box_01_knee_lift_lean50.png",
     424.0, 1406.0, PIVOT_SIZE_WINDUP),
    ("box_01_knee_lift_lean100.png", "assets/sprites/legacy_feedback/box_01_knee_lift_lean100.png",
     424.0, 1406.0, PIVOT_SIZE_WINDUP),
    ("box_02_stride_out.png", "assets/sprites/legacy_feedback/box_02_stride_out.png",
     220.0, 1351.0, PIVOT_SIZE_WINDUP),
    ("box_03_plant.png", "assets/sprites/legacy_feedback/box_03_plant.png",
     218.5, 1356.0, PIVOT_SIZE_WINDUP),
    # 2026-11-30: the shoulder-turn pre-contact drawing, keyed from the owner's upload
    # (`tools/key_white_background.py`) and graded with the same parameters. Its canvas is
    # landscape and its pivot is the LEAD Clarks sole, so the height-weighted rim and the shoe
    # ramp land on this drawing's own sole row exactly as they do on the other frames.
    ("box_03b_precontact.png", "assets/sprites/legacy_feedback/box_03b_precontact.png",
     740.5, 743.0, PIVOT_SIZE_PRECONTACT),
    ("box_04_contact.png", "assets/sprites/legacy_feedback/box_04_contact.png",
     901.0, 898.0, PIVOT_SIZE_PACK),
    ("box_05_followthrough.png", "assets/sprites/legacy_feedback/box_05_followthrough.png",
     912.0, 900.0, PIVOT_SIZE_PACK),
    # PART V: the practice drill's two drawings, graded with the SAME parameters so the drill's
    # ready stance and its defender sit on the same night value as the seven BOX frames. The idle
    # is the delivered idle (the aligned pack's `01_idle`, byte for byte); the hitstun pose is the
    # delivered `16_gut_punch` the shipped match already plays for a non-launching contact.
    ("idle_01.png", "assets/sprites/legacy_feedback/idle_01.png",
     768.0, 900.0, PIVOT_SIZE_PACK),
    ("16_gut_punch.png", "assets/sprites/feedback/aligned/16_gut_punch.png",
     768.0, 900.0, PIVOT_SIZE_PACK),
    # PART X (2026-12-02): the Move Showcase's eleven additional drawings. Every pivot here is the
    # pose's OWN lowest drawn row (handed to the grade so the height-weighted rim and the Clarks
    # ramp land on that pose's sole), on the family's authored anchor column. The idle is already
    # above, so the showcase's idle reuses this same graded file.
    ("walk_01_contact_a.png", "assets/sprites/legacy_feedback/walk_01_contact_a.png",
     229.7, 571.0, PIVOT_SIZE_WALK),
    ("walk_02_pass_a.png", "assets/sprites/legacy_feedback/walk_02_pass_a.png",
     229.7, 572.0, PIVOT_SIZE_WALK),
    ("walk_03_contact_b.png", "assets/sprites/legacy_feedback/walk_03_contact_b.png",
     229.7, 571.0, PIVOT_SIZE_WALK),
    ("walk_04_pass_b.png", "assets/sprites/legacy_feedback/walk_04_pass_b.png",
     229.7, 570.0, PIVOT_SIZE_WALK),
    ("move_guard_block.png", "assets/sprites/legacy_feedback/move_guard_block.png",
     768.0, 899.0, PIVOT_SIZE_PACK),
    ("move_guard_crouch.png", "assets/sprites/legacy_feedback/move_guard_crouch.png",
     768.0, 899.0, PIVOT_SIZE_PACK),
    ("move_hit_gut_punch.png", "assets/sprites/legacy_feedback/move_hit_gut_punch.png",
     768.0, 833.0, PIVOT_SIZE_PACK),
    ("move_hit_recoil.png", "assets/sprites/legacy_feedback/move_hit_recoil.png",
     768.0, 738.0, PIVOT_SIZE_PACK),
    ("move_hit_dizzy.png", "assets/sprites/legacy_feedback/move_hit_dizzy.png",
     768.0, 899.0, PIVOT_SIZE_PACK),
    ("move_hit_knockout.png", "assets/sprites/legacy_feedback/move_hit_knockout.png",
     768.0, 922.0, PIVOT_SIZE_PACK),
    ("09_point.png", "assets/sprites/legacy_feedback/09_point.png",
     768.0, 899.0, PIVOT_SIZE_PACK),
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
# PART T: thin and feathered. The 8 mm band at 0.52 read as a painted outline on the hat; this
# is a 5 mm band at 0.34, weighted into a RING by a second, wider tap so it fades inward instead
# of stopping.
RIM_AMOUNT = 0.34
RIM_WORLD_M = 0.005
RIM_FEATHER = 0.62
RIM_BOTTOM_M = 0.94
RIM_TOP_M = 1.14
# The rim is for the hat and shoulders. The oversized BOX palm is bare skin sitting at shoulder
# height in `box_04`/`box_05`, so height alone cannot exclude it: the palm is measured away from
# the frame's own HEAD COLUMN (topmost 8 % of the figure), which is where the hat and shoulders
# are. Full weight inside 0.30 m of that column, gone by 0.46 m.
RIM_AXIS_FULL_M = 0.30
RIM_AXIS_GONE_M = 0.46
# ---- Clarks ---------------------------------------------------------------------------------
# A soft luminance cap that preserves the shoe's hue (the scale is applied to R, G and B alike),
# strongest on the cream crepe sole, plus a slight warm bounce from the night sand.
SHOE_TOP_M = 0.30
SHOE_FADE_M = 0.135
SHOE_CAP_LUMA = 0.60
SHOE_CAP_KNEE = 0.38
SHOE_WARM_COLOUR = (0.55, 0.33, 0.18)
SHOE_WARM_AMOUNT = 0.085
SHOE_WARM_FADE_M = 0.22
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


def body_axis_x(alpha):
    """The drawing's own body column: the midpoint of the two widest sole clusters in the
    bottom 32 % of the figure. Column clusters, not connected components, so the two Clarks
    separate even though the legs join them above the band."""
    solid = alpha >= ALPHA_CUT
    ys = np.flatnonzero(solid.any(axis=1))
    if ys.size == 0:
        return float(alpha.shape[1]) * 0.5
    top, bottom = int(ys.min()), int(ys.max())
    band = solid[int(bottom - 0.32 * (bottom - top)):bottom + 1]
    cols = np.flatnonzero(band.any(axis=0))
    if cols.size == 0:
        return float(alpha.shape[1]) * 0.5
    clusters = []
    start = prev = cols[0]
    for c in cols[1:]:
        if c - prev > 12:
            clusters.append((start, prev))
            start = c
        prev = c
    clusters.append((start, prev))
    clusters.sort(key=lambda ab: -(ab[1] - ab[0]))
    widest = clusters[:2]
    return float(np.mean([(a + b) * 0.5 for a, b in widest]))


def grade(src, pivot_x, pivot_y, px):
    # The rim is weighted by WORLD HEIGHT above the frame's own sole row; the settle steps share
    # the knee lift's pivot, so their warm edge lands on the hat exactly where it does on it.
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

    rows = np.arange(out.shape[0], dtype=np.float32)
    height_m = (pivot_y - rows) * px

    # 4. Warm string-light edge: a thin, feathered rim on the hat and shoulders only.
    step_x = max(1, int(round(RIM_WORLD_M / px * 0.9)))
    step_y = max(1, int(round(RIM_WORLD_M / px * 0.7)))
    wide = max(2, int(round(RIM_WORLD_M / px * 2.6)))
    edge = np.zeros_like(alpha)
    for dy, dx in ((0, step_x), (0, -step_x), (step_y, 0), (-step_y, 0),
                   (step_y, step_x), (-step_y, -step_x)):
        edge = np.maximum(edge, 1.0 - shifted(alpha, dy, dx))
    inner = np.zeros_like(alpha)
    for dy, dx in ((0, wide), (0, -wide), (wide, 0), (-wide, 0),
                   (wide, wide), (-wide, -wide)):
        inner = np.maximum(inner, 1.0 - shifted(alpha, dy, dx))
    # Ring, not band: the outer texel keeps its weight, the second ring fades toward the body.
    ring = np.clip(edge - RIM_FEATHER * inner, 0.0, 1.0)
    top = smoothstep(RIM_BOTTOM_M, RIM_TOP_M, height_m)
    # The rim is for the hat and shoulders, so it is measured from the BODY AXIS — the midpoint
    # between the two soles — and it refuses bare skin. Both are needed: the oversized palm in
    # `box_04` is the topmost thing in the drawing and sits at shoulder height, so a crown-based
    # head column would call it the hat, and skin is what the raised hand and the palm share.
    xs = np.arange(out.shape[1], dtype=np.float32)
    axis = 1.0 - smoothstep(RIM_AXIS_FULL_M, RIM_AXIS_GONE_M,
                            np.abs(xs - body_axis_x(alpha)) * px)
    skin = ((rgb[..., 0] - rgb[..., 2]) > 0.18) & ((rgb[..., 1] - rgb[..., 2]) > 0.10) \
        & (luma > 0.32)
    rim = np.clip(ring * top[:, None] * axis[None, :] * (~skin) * RIM_AMOUNT, 0.0, 1.0)[..., None]
    out = out * (1.0 - rim) + np.array(RIM_COLOUR, dtype=np.float32) * rim

    # 5. Clarks: a soft luminance cap that keeps the shoe colour, plus a warm sand bounce.
    luma2 = out @ LUMA
    over = np.maximum(luma2 - SHOE_CAP_LUMA, 0.0)
    capped = SHOE_CAP_LUMA + over * SHOE_CAP_KNEE
    scale = capped / np.maximum(luma2, 1e-4)
    # The shoe region: below SHOE_TOP_M, fading in at SHOE_FADE_M, and only where the pixel is
    # actually tan/cream (a trouser hem must not be capped as if it were a sole).
    row_w = 1.0 - smoothstep(SHOE_FADE_M, SHOE_TOP_M, height_m)
    tan_w = np.clip((out[..., 0] - out[..., 2]) / 0.22, 0.0, 1.0)
    shoe = row_w[:, None] * tan_w
    out = out * (1.0 + (scale - 1.0) * shoe)[..., None]
    warm = SHOE_WARM_AMOUNT * shoe * (1.0 - smoothstep(0.0, SHOE_WARM_FADE_M, height_m))[:, None]
    out = out * (1.0 - warm[..., None]) + np.array(SHOE_WARM_COLOUR, dtype=np.float32) * warm[..., None]

    # The transparent padding is not drawn at all (alpha scissor), so it keeps its authored RGB:
    # baking anything there would only show up as a halo once the texture is mip-mapped.
    keep = (alpha < ALPHA_CUT)[..., None]
    out = np.where(keep, rgb, out)
    out = np.clip(out, 0.0, 1.0)

    baked = np.empty_like(src)
    baked[..., :3] = np.round(out * 255.0).astype(np.uint8)
    baked[..., 3] = src[..., 3]
    return baked


def _mean(values):
    """Mean of a possibly-empty selection: 0.0 instead of NaN.

    PART X: the knockdown frame is 0.90 m tall, so it has NO pixels inside the 1.14 m-and-up rim
    band. `np.mean([])` is NaN, and a NaN in grade.json makes the file invalid JSON — Godot's
    parser refuses it outright, so the headless check could not read the manifest even though
    every baked pixel was correct. A pose with no crown has no crown measurement: 0.0, not a hole
    in the file.
    """
    return float(values.mean()) if getattr(values, "size", 0) else 0.0


def _max(values):
    """Max of a possibly-empty selection: 0.0, for the same reason `_mean` exists."""
    return float(values.max()) if getattr(values, "size", 0) else 0.0


def metrics(src, baked, pivot_y, px):
    """Before/after numbers for the report, measured on the same masks in both images."""
    a = src[..., :3].astype(np.float32) / 255.0
    b = baked[..., :3].astype(np.float32) / 255.0
    alb = src[..., 3] / 255.0
    drawn = alb >= 0.5
    la, lb = a @ LUMA, b @ LUMA
    hi = drawn & (la > 0.72)
    red = drawn & ((a[..., 0] - np.maximum(a[..., 1], a[..., 2])) > 0.12)
    dark = drawn & (la < 0.30)
    rows = np.arange(a.shape[0], dtype=np.float32)[:, None] * np.ones((1, a.shape[1]), np.float32)
    height_m = (pivot_y - rows) * px
    shoe = drawn & (height_m < SHOE_TOP_M) & ((a[..., 0] - a[..., 2]) > 0.06)
    # The crown band the rim is FOR: above the shoulder fade, i.e. hat and upper silhouette. The
    # 0.94–1.14 m ramp is deliberately excluded here because `top` is only half weight inside it.
    crown = drawn & (height_m > RIM_TOP_M)
    alpha = alb
    step_x = max(1, int(round(RIM_WORLD_M / px * 0.9)))
    step_y = max(1, int(round(RIM_WORLD_M / px * 0.7)))
    edge = np.zeros_like(alpha)
    for dy, dx in ((0, step_x), (0, -step_x), (step_y, 0), (-step_y, 0),
                   (step_y, step_x), (-step_y, -step_x)):
        edge = np.maximum(edge, 1.0 - shifted(alpha, dy, dx))
    edge_px = crown & (edge > 0.25)
    skin = drawn & ((a[..., 0] - a[..., 2]) > 0.18) & ((a[..., 1] - a[..., 2]) > 0.10) \
        & (la > 0.32) & (height_m < RIM_TOP_M)
    out = {
        "highlight_px": int(hi.sum()),
        "highlight_luma": [round(_mean(la[hi]), 4), round(_mean(lb[hi]), 4)],
        "red_px": int(red.sum()),
        "red_luma": [round(_mean(la[red]), 4), round(_mean(lb[red]), 4)],
        "shadow_b_over_r": [round(_mean(a[dark][:, 2] / np.maximum(a[dark][:, 0], 1e-3)), 4),
                            round(_mean(b[dark][:, 2] / np.maximum(b[dark][:, 0], 1e-3)), 4)],
        "shoe_px": int(shoe.sum()),
        "shoe_luma_max": [round(_max(la[shoe]), 4), round(_max(lb[shoe]), 4)],
        "shoe_luma": [round(_mean(la[shoe]), 4), round(_mean(lb[shoe]), 4)],
        "shoe_r_minus_b": [round(_mean(a[shoe][:, 0] - a[shoe][:, 2]), 4),
                           round(_mean(b[shoe][:, 0] - b[shoe][:, 2]), 4)],
        "crown_r_minus_b": [round(_mean(a[crown][:, 0] - a[crown][:, 2]), 4),
                            round(_mean(b[crown][:, 0] - b[crown][:, 2]), 4)],
        # The rim itself: the outermost texels of the crown band, which is where the amber edge
        # lives. Measured on the SAME texels in both images so the warmth claim is about the rim.
        "crown_edge_px": int(edge_px.sum()),
        "skin_r_minus_b": [round(_mean(a[skin][:, 0] - a[skin][:, 2]), 4),
                           round(_mean(b[skin][:, 0] - b[skin][:, 2]), 4)],
        "crown_edge_r_minus_b": [round(_mean(a[edge_px][:, 0] - a[edge_px][:, 2]), 4),
                                 round(_mean(b[edge_px][:, 0] - b[edge_px][:, 2]), 4)],
    }
    if hi.any():
        out["highlight_drop_pct"] = round(100.0 * (1.0 - float(lb[hi].mean()) / float(la[hi].mean())), 2)
    if red.any():
        out["red_drop_pct"] = round(100.0 * (1.0 - float(lb[red].mean()) / float(la[red].mean())), 2)
    return out


def bake_all():
    results = []
    baked_results = []
    os.makedirs(BAKED_NIGHT_DIR, exist_ok=True)
    for name, source, px_x, px_y, px in baked_frames():
        path = os.path.join(GODOT, source)
        img = Image.open(path).convert("RGBA")
        src = np.asarray(img)
        baked = grade(src, px_x, px_y, px)
        out_path = os.path.join(BAKED_NIGHT_DIR, name)
        Image.fromarray(baked, "RGBA").save(out_path, optimize=True)
        baked_results.append({
            "file": name,
            "source": source,
            "source_sha256": hashlib.sha256(open(path, "rb").read()).hexdigest(),
            "baked_sha256": hashlib.sha256(open(out_path, "rb").read()).hexdigest(),
            "canvas": list(img.size),
            "pivot": [px_x, px_y],
            "pixel_size": float(px),
            "metrics": metrics(src, baked, px_y, px),
        })
    for name, source, px_x, px_y, px in FRAMES:
        path = os.path.join(GODOT, source)
        img = Image.open(path).convert("RGBA")
        src = np.asarray(img)
        baked = grade(src, px_x, px_y, px)
        out_path = os.path.join(OUT_DIR, name)
        os.makedirs(OUT_DIR, exist_ok=True)
        Image.fromarray(baked, "RGBA").save(out_path, optimize=True)
        results.append({
            "file": name,
            "source": source,
            "source_sha256": hashlib.sha256(open(path, "rb").read()).hexdigest(),
            "baked_sha256": hashlib.sha256(open(out_path, "rb").read()).hexdigest(),
            "canvas": list(img.size),
            "pivot": [px_x, px_y],
            # Full precision on purpose: `check()` re-bakes from this value, and its texel step is
            # rounded to whole pixels, so a truncated scale can land on the other side of .5.
            "pixel_size": float(px),
            "metrics": metrics(src, baked, px_y, px),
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
            "rim_feather": RIM_FEATHER, "rim_axis_full_m": RIM_AXIS_FULL_M,
            "rim_axis_gone_m": RIM_AXIS_GONE_M, "shoe_top_m": SHOE_TOP_M,
            "shoe_fade_m": SHOE_FADE_M, "shoe_cap_luma": SHOE_CAP_LUMA,
            "shoe_cap_knee": SHOE_CAP_KNEE, "shoe_warm_colour": list(SHOE_WARM_COLOUR),
            "shoe_warm_amount": SHOE_WARM_AMOUNT, "shoe_warm_fade_m": SHOE_WARM_FADE_M,
        },
        "frames": results,
        "baked_frames": baked_results,
    }
    with open(os.path.join(OUT_DIR, "grade.json"), "w") as fh:
        json.dump(manifest, fh, indent=2)
        fh.write("\n")
    return manifest


def check():
    manifest = json.load(open(os.path.join(OUT_DIR, "grade.json")))
    bad = []
    for record in manifest.get("baked_frames", []):
        name = record["file"]
        src_path = os.path.join(GODOT, record["source"])
        src = np.asarray(Image.open(src_path).convert("RGBA"))
        want = grade(src, record["pivot"][0], record["pivot"][1], record["pixel_size"])
        got = np.asarray(Image.open(os.path.join(BAKED_NIGHT_DIR, name)).convert("RGBA"))
        if got.shape != want.shape or not np.array_equal(got, want):
            bad.append("baked %s differs from a fresh bake" % name)
    for record in manifest["frames"]:
        name = record["file"]
        src_path = os.path.join(GODOT, record["source"])
        src = np.asarray(Image.open(src_path).convert("RGBA"))
        want = grade(src, record["pivot"][0], record["pivot"][1], record["pixel_size"])
        got = np.asarray(Image.open(os.path.join(OUT_DIR, name)).convert("RGBA"))
        if got.shape != want.shape or not np.array_equal(got, want):
            diff = int((got != want).any(axis=-1).sum()) if got.shape == want.shape else -1
            bad.append("%s differs from a fresh bake (%d px)" % (name, diff))
        if record["source_sha256"] != hashlib.sha256(
                open(src_path, "rb").read()).hexdigest():
            bad.append("%s: the delivery PNG changed since the bake" % name)
    print("night_grade: %d frames + %d baked, %s" % (len(manifest["frames"]),
                                                    len(manifest.get("baked_frames", [])),
                                                    "OK" if not bad else "STALE"))
    for line in bad:
        print("  " + line)
    return 0 if not bad else 1


if __name__ == "__main__":
    if "--check" in sys.argv:
        sys.exit(check())
    bake_all()

#!/usr/bin/env python3
"""PART XXXVII Agent 3 — Feedback jacket colour consistency (offline, nothing imported by game).

Grades the jacket pixels of every ACTIVE ungraded Feedback drawing the 2D match can show onto
the approved standing idle's own measured fabric anchors. Writes same-size copies to
`assets/sprites/feedback/jacket-candidate-2026-12-09/` and the evidence to `qa/p37-jacket/`.

Reference (master colour): assets/sprites/legacy_feedback/night_grade/idle_01.png

Rules enforced here, asserted again by tools/p37_jacket_check.gd:
  * the candidate canvas is the SOURCE canvas, pixel for pixel (no resize, no crop, no shift);
  * every pixel outside the jacket mask is byte-identical to the source;
  * ink (L* < 6), cream piping / sock (L* > 68), skin and Wallabees (b* > 24), trousers
    (a* < 8) are excluded by the mask and never repainted;
  * already-graded drawings (idle, KO, the K chain) are measured and skipped, never re-graded.

Run from <worktree>/godot:
    <venv>/bin/python tools/p37_jacket_grade.py grade
    <venv>/bin/python tools/p37_jacket_grade.py sheets
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import p36_art_compare as p36  # noqa: E402  (the mask / Lab / deltaE helpers, reused)

ROOT = p36.ROOT
OUT = os.path.join(ROOT, "qa", "p37-jacket")
CAND_DIR = os.path.join(ROOT, "assets", "sprites", "feedback", "jacket-candidate-2026-12-09")
REF_PATH = "assets/sprites/legacy_feedback/night_grade/idle_01.png"
REF_BOX = (0.16, 0.30, 0.84, 0.72)

# ---- the jacket's own area per pose, as a fraction of that drawing's alpha box -----------------
# The box does the region work (the shaded face and the shaded fabric share a hue), the colour
# family only rejects what the box may still catch. Copied from PART XXXVI's calibrated set for
# the poses it already measured; the mic-defence guard set is new and was checked on the mask
# overlay sheet before any candidate was written.
BOX = {
    "Idle": REF_BOX,
    "Walk contact A": (0.16, 0.22, 0.86, 0.68),
    "Walk pass A": (0.16, 0.22, 0.86, 0.68),
    "Walk contact B": (0.16, 0.22, 0.86, 0.68),
    "Walk pass B": (0.16, 0.22, 0.86, 0.68),
    "J slap": (0.14, 0.24, 0.86, 0.64),
    "Jump (W)": (0.14, 0.20, 0.90, 0.62),
    "C crouch": (0.14, 0.46, 0.94, 0.86),
    "Guard entry 1": (0.16, 0.18, 0.86, 0.66),
    "Guard entry 2": (0.16, 0.18, 0.86, 0.66),
    "Guard held 1": (0.16, 0.18, 0.86, 0.66),
    "Guard held 2": (0.16, 0.18, 0.86, 0.66),
    "Guard recovery 1": (0.16, 0.18, 0.86, 0.66),
    "Guard recovery 2": (0.16, 0.18, 0.86, 0.66),
    "Launch (C-recoil)": (0.10, 0.30, 0.80, 0.78),
    "Tumble (inverted C)": (0.10, 0.30, 0.80, 0.78),
    "Knockdown": (0.06, 0.44, 0.72, 0.86),
    "KO": (0.06, 0.34, 0.76, 0.82),
    "K chain plant": (0.08, 0.26, 0.92, 0.82),
    "K chain palm": (0.10, 0.28, 0.90, 0.80),
}

G = "assets/sprites/feedback/"
L = "assets/sprites/legacy_feedback/"
N = "assets/sprites/legacy_feedback/night_grade/"
M = G + "selected-frames-2026-11-15/mic-defence/"

# role, anim the match binds it under, path, match-native size, already night-graded?, where bound
BOUND = [
    dict(role="Idle", anim="idle", path=N + "idle_01.png", native=1536.0, graded=True,
         bound="Match2DArt.FEEDBACK_ART[&'idle'] (reference)"),
    dict(role="Walk contact A", anim="walk", path=L + "walk_01_contact_a_df.png", native=620.0,
         graded=False, bound="FEEDBACK_ART[&'walk'][0]"),
    dict(role="Walk pass A", anim="walk", path=L + "walk_02_pass_a_df.png", native=620.0,
         graded=False, bound="FEEDBACK_ART[&'walk'][1]"),
    dict(role="Walk contact B", anim="walk", path=L + "walk_03_contact_b_df.png", native=620.0,
         graded=False, bound="FEEDBACK_ART[&'walk'][2]"),
    dict(role="Walk pass B", anim="walk", path=L + "walk_04_pass_b_df.png", native=620.0,
         graded=False, bound="FEEDBACK_ART[&'walk'][3]"),
    dict(role="J slap", anim="open_slap", path=G + "selected-frames-2026-11-18/03_open-palm-slap_df.png",
         native=512.0, graded=False, bound="BaseFighter.tscn t44 -> SpriteFrames &'open_slap' (J)"),
    dict(role="Jump (W)", anim="jump", path=G + "aligned-crisp/10_fire_airborne_full.png",
         native=502.0, graded=False, bound="FEEDBACK_ART[&'jump']"),
    dict(role="C crouch", anim="crouch", path=G + "aligned-crisp/07_crouch_full.png",
         native=572.0, graded=False, bound="FEEDBACK_ART[&'crouch'] (original C)"),
    dict(role="Guard entry 1", anim="guard_entry", path=M + "01_df.png", native=512.0, graded=False,
         bound="t9 -> &'guard_entry'[0]"),
    dict(role="Guard entry 2", anim="guard_entry", path=M + "02_df.png", native=512.0, graded=False,
         bound="t10 -> &'guard_entry'[1]"),
    dict(role="Guard held 1", anim="block", path=M + "03.png", native=512.0, graded=False,
         bound="t11 -> &'block'[0]"),
    dict(role="Guard held 2", anim="block", path=M + "04.png", native=512.0, graded=False,
         bound="t12 -> &'block'[1]"),
    dict(role="Guard recovery 1", anim="guard_recovery", path=M + "05_df.png", native=512.0,
         graded=False, bound="t13 -> &'guard_recovery'[0]"),
    dict(role="Guard recovery 2", anim="guard_recovery", path=M + "06.png", native=512.0,
         graded=False, bound="t14 -> &'guard_recovery'[1]"),
    dict(role="Launch (C-recoil)", anim="launched", path=G + "aligned/03_c_recoil.png", native=1536.0,
         graded=False, bound="t28 -> &'launched'"),
    dict(role="Tumble (inverted C)", anim="tumble", path=G + "aligned/04_inverted_c_df.png",
         native=1536.0, graded=False, bound="t29 -> &'tumble'"),
    dict(role="Knockdown", anim="knockdown", path=G + "aligned/17_seated_landing.png", native=1536.0,
         graded=False, bound="t26 -> &'knockdown'"),
    dict(role="KO", anim="ko", path=N + "move_hit_knockout.png", native=1536.0, graded=True,
         bound="FEEDBACK_ART[&'ko']"),
    dict(role="K chain plant", anim="box_chain_4", path=N + "box_03_plant.png", native=1536.0,
         graded=True, bound="Match2DArt.PITCHER_BOX_TEXTURES[4]"),
    dict(role="K chain palm", anim="box_chain_5", path=N + "box_04_contact.png", native=1536.0,
         graded=True, bound="Match2DArt.PITCHER_BOX_TEXTURES[5]"),
]

# candidate file name, one per graded drawing. Prefixed so two `03_*.png` sources cannot collide.
CANDS = {
    "Walk contact A": "walk__walk_01_contact_a.png",
    "Walk pass A": "walk__walk_02_pass_a.png",
    "Walk contact B": "walk__walk_03_contact_b.png",
    "Walk pass B": "walk__walk_04_pass_b.png",
    "J slap": "slap__03_open-palm-slap.png",
    "Jump (W)": "jump__10_fire_airborne_full.png",
    "C crouch": "crouch__07_crouch_full.png",
    "Guard entry 1": "guard__mic-defence_01.png",
    "Guard entry 2": "guard__mic-defence_02.png",
    "Guard held 1": "guard__mic-defence_03.png",
    "Guard held 2": "guard__mic-defence_04.png",
    "Guard recovery 1": "guard__mic-defence_05.png",
    "Guard recovery 2": "guard__mic-defence_06.png",
    "Launch (C-recoil)": "launch__03_c_recoil.png",
    "Tumble (inverted C)": "tumble__04_inverted_c.png",
    "Knockdown": "knockdown__17_seated_landing.png",
}

# The reference's own band medians, filled by anchors() and used by regrade().
REF = {}


def anchors():
    """The idle's measured fabric anchors — the numbers every candidate is aimed at."""
    _, arr = p36.load(REF_PATH)
    # The reference is measured with the SAME component mask the candidates are graded through,
    # so the anchors and the before/after table cannot disagree about what "the jacket" is.
    stats = stats_of(arr, REF_BOX)
    lab = p36.srgb_to_lab(arr[..., :3].reshape(-1, 3))
    mask = jacket_mask(arr, REF_BOX).reshape(-1)
    sel = lab[mask]
    L, C, h = p36.lch(sel)
    out = dict(path=REF_PATH, size=list(Image.open(os.path.join(ROOT, REF_PATH)).size),
               px=int(mask.sum()), stats=stats,
               median_lab=[round(float(x), 2) for x in np.median(sel, 0)],
               median_hex=hex_of(np.median(sel, 0)),
               shadow_hex=hex_of(percentile_lab(sel, 15)),
               highlight_hex=hex_of(percentile_lab(sel, 90)))
    piping = piping_stats(arr)
    out["piping"] = piping
    REF.clear()
    REF.update(stats)
    return out


def percentile_lab(sel_lab, pct):
    L, C, h = p36.lch(sel_lab)
    pick = (L >= np.percentile(L, pct - 2)) & (L <= np.percentile(L, pct + 2))
    return np.median(sel_lab[pick], 0) if pick.any() else np.median(sel_lab, 0)


def hex_of(lab_vec):
    rgb = p36.lab_to_srgb(np.array(lab_vec, dtype=np.float32)[None, :])[0]
    return "#%02x%02x%02x" % tuple(int(round(float(c) * 255)) for c in np.clip(rgb, 0, 1))


def piping_stats(arr):
    """Cream/off-white trim inside the jacket box: the reference's own piping colour."""
    bb = p36.alpha_bbox(arr)
    if not bb:
        return None
    bx0, by0, bx1, by1 = bb
    x0, y0, x1, y1 = REF_BOX
    keep = np.zeros(arr.shape[:2], dtype=bool)
    keep[int(by0 + (by1 - by0) * y0):int(by0 + (by1 - by0) * y1),
         int(bx0 + (bx1 - bx0) * x0):int(bx0 + (bx1 - bx0) * x1)] = True
    lab = p36.srgb_to_lab(arr[..., :3].reshape(-1, 3))
    L, C, _ = p36.lch(lab)
    sel = keep.reshape(-1) & (L >= 68.0) & (C <= 22.0) & (arr[..., 3].reshape(-1) >= 0.9)
    if sel.sum() < 20:
        return None
    med = np.median(lab[sel], 0)
    return dict(px=int(sel.sum()), median_lab=[round(float(v), 2) for v in med], hex=hex_of(med))


def jacket_mask(arr, box, min_area=120, core_chroma=22.0, grow=5):
    """Jacket pixels only, as CONNECTED FABRIC REGIONS rather than every pixel in the box.

    PART XXXVI's box+colour mask caught the dark-slate trousers on several poses: the denim sits
    at L* 28, C* 13-17 — inside the same family as the jacket's shaded folds, and on the jump
    drawing the trousers are the LARGEST region in the box. What separates them is saturation:
    the fabric core is C* 28-38, the denim C* 13-17. So the mask keeps only regions whose own
    median chroma is fabric, then grows each one back through the family by `grow` pixels to
    recover that jacket's own shadowed folds. Growth cannot cross the hem: the cream band and
    the ink contour are not in the family, so the legs stay untouched.
    """
    fam = p36.jacket_mask(arr, box)
    lab = p36.srgb_to_lab(arr[..., :3].reshape(-1, 3))
    C = np.hypot(lab[:, 1], lab[:, 2]).reshape(arr.shape[:2])
    core = fam & (C >= core_chroma)
    # Drop specks: a 3-pixel saturated fleck on a shoe lace must not seed a graded patch.
    seen = np.zeros_like(core)
    h, w = core.shape
    for y in range(h):
        for x in range(w):
            if not core[y, x] or seen[y, x]:
                continue
            stack = [(x, y)]
            seen[y, x] = True
            pix = []
            while stack:
                cx, cy = stack.pop()
                pix.append((cx, cy))
                for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                    if 0 <= nx < w and 0 <= ny < h and core[ny, nx] and not seen[ny, nx]:
                        seen[ny, nx] = True
                        stack.append((nx, ny))
            if len(pix) < min_area:
                for q in pix:
                    core[q[1], q[0]] = False
    out = core.copy()
    for _ in range(grow):
        grown = out.copy()
        grown[1:, :] |= out[:-1, :]
        grown[:-1, :] |= out[1:, :]
        grown[:, 1:] |= out[:, :-1]
        grown[:, :-1] |= out[:, 1:]
        out = grown & fam
    return out


def regrade(arr, mask, ref, dL_scale=1.0, chroma_limit=(0.70, 1.35), hue_cap=15.0,
            chroma_step=10.0):
    """Move the masked fabric onto the reference anchors.

    L is kept almost entirely (a pose's own light is not colour drift, and forcing the crouch's
    L 13 to the idle's 27 would light it for a different scene); chroma and hue — the two things
    that actually make the same jacket read orange in one pose and plum in the next — are matched
    band by band, smoothly interpolated in L, so crease structure survives.
    """
    out = arr.copy()
    h, w = arr.shape[:2]
    idx = np.nonzero(mask.reshape(-1))[0]
    if len(idx) < 40:
        return out, dict(applied=False, reason="mask too small")
    flat = out[..., :3].reshape(-1, 3).copy()
    lab = p36.srgb_to_lab(flat[idx])
    L, C, hue = p36.lch(lab)
    bands = p36.band_bounds(L)
    nodes = []
    for name, (lo, hi) in bands.items():
        sel = (L >= lo) & (L < hi)
        if sel.sum() < 20 or name not in ref["bands"]:
            continue
        rb = ref["bands"][name]
        if rb.get("L") is None or rb.get("C") is None:
            continue
        Lm = float(np.median(L[sel]))
        hm = float(np.median(hue[sel]))
        ref_h = float(rb["h"]) if rb.get("h") is not None else hm
        nodes.append((Lm, float(rb["L"]), float(rb["C"]), ref_h))
    if not nodes:
        return out, dict(applied=False, reason="no bands")
    nodes.sort()
    xs = np.array([n[0] for n in nodes], dtype=np.float32)
    tL = np.array([n[1] for n in nodes], dtype=np.float32)
    tC = np.array([n[2] for n in nodes], dtype=np.float32)
    tH = np.array([n[3] for n in nodes], dtype=np.float32)
    # The target is interpolated in L, then each pixel is PULLED toward it by a fixed fraction
    # instead of being offset by a constant. A constant offset overshot on pixels far from the
    # band median (a warm highlight at h 45 rotated by -15 still read warm, a neutral one at
    # h 0 read magenta); a pull can never pass the target, so the fabric converges and the
    # pixel-to-pixel variation that draws the creases survives.
    L_t = np.interp(L, xs, tL)
    C_t = np.interp(L, xs, tC)
    H_t = np.interp(L, xs, tH)
    # Only real fabric moves, and it fades in over C* 8..16 instead of switching on at a hard
    # threshold: a hard cut left bright single-pixel specks where a fold crosses it.
    wgt = np.clip((C - 8.0) / 8.0, 0.0, 1.0)
    newL = np.clip(L + (L_t - L) * (dL_scale * wgt), 0.0, 100.0)
    dC = np.clip((C_t - C) * (0.85 * wgt), -chroma_step, chroma_step)
    newC = np.clip(C + dC, 0.0, 140.0)
    dh = ((H_t - hue + 180.0) % 360.0) - 180.0
    dH = np.clip(dh * (0.85 * wgt), -hue_cap, hue_cap)
    rad = np.radians(hue + dH)
    new_rgb = p36.lab_to_srgb(np.stack([newL, newC * np.cos(rad), newC * np.sin(rad)], 1))
    flat[idx] = new_rgb
    out[..., :3] = flat.reshape(h, w, 3)
    out[..., 3] = arr[..., 3]
    return out, dict(applied=True, px=int(len(idx)), bands=nodes)


def stats_of(arr, box):
    """PART XXXVI's jacket numbers, on this pass's component mask."""
    mask = jacket_mask(arr, box).reshape(-1)
    if mask.sum() < 40:
        return None
    lab = p36.srgb_to_lab(arr[..., :3].reshape(-1, 3))[mask]
    L, C, hue = p36.lch(lab)
    bands = p36.band_bounds(L)
    out = dict(px=int(mask.sum()), L_med=round(float(np.median(L)), 2),
               C_med=round(float(np.median(C)), 2), h_med=round(float(np.median(hue)), 1),
               median_lab=[round(float(x), 2) for x in np.median(lab, 0)], bands={})
    for name, (lo, hi) in bands.items():
        sel = (L >= lo) & (L < hi)
        out["bands"][name] = dict(px=int(sel.sum()),
                                  L=round(float(np.median(L[sel])), 2) if sel.any() else None,
                                  C=round(float(np.median(C[sel])), 2) if sel.any() else None,
                                  h=round(float(np.median(hue[sel])), 1) if sel.any() else None)
    return out


def de_pair(a_lab, b_lab):
    return float(p36.delta_e_00(np.array(a_lab, dtype=np.float32)[None, :],
                                np.array(b_lab, dtype=np.float32)[None, :])[0])


def px_delta_e(arr_a, arr_b, mask):
    la = p36.srgb_to_lab(arr_a[..., :3].reshape(-1, 3)[mask.reshape(-1)])
    lb = p36.srgb_to_lab(arr_b[..., :3].reshape(-1, 3)[mask.reshape(-1)])
    ref_lab = np.array(REF["median_lab"], dtype=np.float32)[None, :]
    return dict(median=round(float(np.median(p36.delta_e_00(la, ref_lab))), 2),
                p90=round(float(np.percentile(p36.delta_e_00(la, ref_lab), 90)), 2),
                median_after=round(float(np.median(p36.delta_e_00(lb, ref_lab))), 2),
                p90_after=round(float(np.percentile(p36.delta_e_00(lb, ref_lab), 90)), 2))


def mask_overlay(arr, mask):
    """The drawing with its mask tinted: green = repainted, nothing else changes."""
    rgb = np.clip(arr[..., :3], 0, 1).copy()
    tint = rgb.copy()
    tint[mask] = tint[mask] * 0.25 + np.array([0.10, 0.85, 0.35]) * 0.75
    out = np.dstack([tint, arr[..., 3]])
    return Image.fromarray((np.clip(out, 0, 1) * 255).round().astype(np.uint8), "RGBA")


def grade():
    os.makedirs(OUT, exist_ok=True)
    os.makedirs(CAND_DIR, exist_ok=True)
    ref = anchors()
    rows = []
    tiles = []
    for b in BOUND:
        role = b["role"]
        im, arr = p36.load(b["path"])
        mask = jacket_mask(arr, BOX[role])
        row = dict(b, size=list(im.size), mask_px=int(mask.sum()))
        if mask.sum() >= 40:
            st = stats_of(arr, BOX[role])
            row["before"] = dict(L=st["L_med"], C=st["C_med"], h=st["h_med"],
                                 lab=st["median_lab"], hex=hex_of(np.array(st["median_lab"])),
                                 dE00_median_lab=round(de_pair(st["median_lab"], REF["median_lab"]), 2),
                                 px_dE00=px_delta_e(arr, arr, mask)["median"],
                                 bands={k: dict(L=v["L"], C=v["C"], h=v["h"]) for k, v in st["bands"].items()})
        else:
            row["before"] = None
        if b["graded"]:
            row["action"] = "skipped (already night-graded)"
            rows.append(row)
            tiles.append((role, im, mask, None))
            continue
        cand, info = regrade(arr, mask, REF)
        if not info.get("applied"):
            row["action"] = "FAILED: " + str(info.get("reason"))
            rows.append(row)
            continue
        diff = np.any(np.abs(cand - arr) > 0, axis=2)
        outside = int((diff & ~mask).sum())
        ink = (p36.srgb_to_lab(arr[..., :3].reshape(-1, 3))[:, 0] < 6.0).reshape(arr.shape[:2])
        ink_moved = int((diff & ink).sum())
        alpha_same = bool(np.array_equal(cand[..., 3], arr[..., 3]))
        st2 = stats_of(cand, BOX[role])
        pe = px_delta_e(arr, cand, mask)
        name = CANDS[role]
        out_p = os.path.join(CAND_DIR, name)
        Image.fromarray((np.clip(cand, 0, 1) * 255).round().astype(np.uint8), "RGBA").save(out_p)
        row.update(action="graded", candidate=os.path.relpath(out_p, ROOT), cand_name=name,
                   moved_px=int(diff.sum()), moved_outside_mask=outside, ink_moved=ink_moved,
                   alpha_identical=alpha_same, size_identical=(st2 is not None and
                                                                list(Image.open(out_p).size) == list(im.size)),
                   after=dict(L=st2["L_med"], C=st2["C_med"], h=st2["h_med"],
                              lab=st2["median_lab"], hex=hex_of(np.array(st2["median_lab"])),
                              dE00_median_lab=round(de_pair(st2["median_lab"], REF["median_lab"]), 2),
                              px_dE00=pe["median_after"],
                              bands={k: dict(L=v["L"], C=v["C"], h=v["h"]) for k, v in st2["bands"].items()}),
                   px_dE00_before=pe["median"], px_dE00_p90_before=pe["p90"],
                   px_dE00_after=pe["median_after"], px_dE00_p90_after=pe["p90_after"])
        rows.append(row)
        tiles.append((role, im, mask, Image.open(out_p).convert("RGBA")))
    doc = dict(reference=ref, frames=rows,
               totals=dict(graded=sum(1 for r in rows if r.get("action") == "graded"),
                           skipped=sum(1 for r in rows if "skipped" in str(r.get("action"))),
                           outside_mask_max=max([r.get("moved_outside_mask", 0) for r in rows] or [0]),
                           ink_moved_max=max([r.get("ink_moved", 0) for r in rows] or [0])))
    with open(os.path.join(OUT, "measure.json"), "w") as f:
        json.dump(doc, f, indent=2)
    mask_sheet(tiles)
    return doc


def mask_sheet(tiles):
    """One row per drawing: source · mask overlay · candidate, all on the same cell size."""
    label_w, cell_w, row_h = 320, 240, 200
    W = label_w + cell_w * 3
    H = 64 + row_h * len(tiles)
    sheet = Image.new("RGBA", (W, H), (26, 28, 32, 255))
    d = ImageDraw.Draw(sheet)
    p36.text(d, (16, 12), "Jacket mask verification - green = repainted, every other pixel untouched",
             15, (238, 240, 244), True)
    p36.text(d, (16, 34), "columns: SOURCE  |  MASK (green)  |  CANDIDATE (blank = already night-graded)",
             11, (150, 156, 166))
    for i, (role, im, mask, cand) in enumerate(tiles):
        cy = 64 + i * row_h
        p36.text(d, (14, cy + 8), role, 12, (255, 196, 96), True)
        row = [im, mask_overlay(p36.load(path_of(role))[1], mask), cand]
        for k, src in enumerate(row):
            if src is None:
                p36.text(d, (label_w + k * cell_w + cell_w // 2, cy + row_h // 2),
                         "already graded", 10, (150, 156, 166), False, "ma")
                continue
            flat = Image.new("RGBA", src.size, (26, 28, 32, 255))
            flat.alpha_composite(src.convert("RGBA"))
            s = min((cell_w - 18) / flat.width, (row_h - 22) / flat.height)
            flat = flat.resize((max(1, int(flat.width * s)), max(1, int(flat.height * s))),
                               Image.LANCZOS)
            sheet.alpha_composite(flat, (label_w + k * cell_w + (cell_w - flat.width) // 2,
                                         cy + 14 + (row_h - 22 - flat.height) // 2))
    sheet.save(os.path.join(OUT, "00_mask_check.png"))


def path_of(role):
    for b in BOUND:
        if b["role"] == role:
            return b["path"]
    raise KeyError(role)


if __name__ == "__main__":
    stage = sys.argv[1] if len(sys.argv) > 1 else "grade"
    if stage in ("grade", "all"):
        doc = grade()
        print(json.dumps(dict(reference=doc["reference"]["median_lab"],
                              median_hex=doc["reference"]["median_hex"],
                              shadow=doc["reference"]["shadow_hex"],
                              highlight=doc["reference"]["highlight_hex"],
                              piping=doc["reference"]["piping"],
                              totals=doc["totals"]), indent=2))
        for r in doc["frames"]:
            b, a = r.get("before") or {}, r.get("after") or {}
            print(f"{r['role']:<20} {r['action']:<28} dE00 {b.get('dE00_median_lab')} -> "
                  f"{a.get('dE00_median_lab')}  px-p50 {b.get('px_dE00')} -> {a.get('px_dE00')}  "
                  f"outside {r.get('moved_outside_mask')} ink {r.get('ink_moved')} "
                  f"dims-same {r.get('size_identical')}")
    if stage in ("sheets", "all"):
        doc = grade()
        import p37_jacket_sheets  # noqa: E402
        p37_jacket_sheets.run(doc)

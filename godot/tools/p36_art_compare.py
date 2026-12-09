#!/usr/bin/env python3
"""PART XXXVI Worker C — offline only.

Measures the drawings the 2D match actually binds for Feedback, builds the
match-scale size lineup (idle -> C -> idle, then the fall family) and the
jacket colour comparison, and writes every number to `qa/p36-art/measure.json`.

Nothing here is imported by the game. The candidate jacket pixels are written to
`qa/p36-art/` only; no file under `assets/` is touched.

Run from `<worktree>/godot`:
    python tools/p36_art_compare.py measure|lineup|jacket|all
"""
import hashlib
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
OUT = os.path.join(ROOT, "qa", "p36-art")

# ---- the transform the match actually uses (read from Match2DArt.gd / BaseFighter.tscn) ----
PX_PER_M_SOURCE = 488.0 / 1.542          # LOCKED_PX_PER_M["feedback"], standing basis
SCREEN_PX_PER_M = PX_PER_M_SOURCE * 0.25  # the 1280x720 canvas: idle is drawn at scale 0.25
GROUND = 0.0                              # every drawing is seated on its SOLE row

# anim, path, native (Match2DArt.NATIVE), sole row / canvas height (Match2DArt.SOLE),
# packed by the night grade?, where the binding lives, what it is in the match.
BOUND = [
    dict(anim="idle", role="Idle", path="assets/sprites/legacy_feedback/night_grade/idle_01.png",
         native=1536.0, sole=899.0 / 1024.0, graded=True,
         bound="FEEDBACK_ART[&'idle'] (Match2DArt) offset (0,-388) scale 0.25"),
    dict(anim="walk", role="Walk contact A", path="assets/sprites/legacy_feedback/walk_01_contact_a_df.png",
         native=620.0, sole=573.0 / 620.0, graded=False,
         bound="FEEDBACK_ART[&'walk'][0] (Match2DArt), roster timing 1.3"),
    dict(anim="walk", role="Walk pass A", path="assets/sprites/legacy_feedback/walk_02_pass_a_df.png",
         native=620.0, sole=573.0 / 620.0, graded=False,
         bound="FEEDBACK_ART[&'walk'][1], roster timing 0.75"),
    dict(anim="walk", role="Walk contact B", path="assets/sprites/legacy_feedback/walk_03_contact_b_df.png",
         native=620.0, sole=573.0 / 620.0, graded=False,
         bound="FEEDBACK_ART[&'walk'][2], roster timing 1.3"),
    dict(anim="walk", role="Walk pass B", path="assets/sprites/legacy_feedback/walk_04_pass_b_df.png",
         native=620.0, sole=573.0 / 620.0, graded=False,
         bound="FEEDBACK_ART[&'walk'][3], roster timing 0.75"),
    dict(anim="open_slap", role="J slap", path="assets/sprites/feedback/selected-frames-2026-11-18/03_open-palm-slap_df.png",
         native=512.0, sole=512.0 / 512.0, graded=False,
         bound="BaseFighter.tscn t44 -> SpriteFrames &'open_slap' (J)"),
    dict(anim="jump", role="Jump (W)", path="assets/sprites/feedback/aligned-crisp/10_fire_airborne_full.png",
         native=502.0, sole=487.0 / 496.0, graded=False,
         bound="FEEDBACK_ART[&'jump'] (Match2DArt), no offset/scale"),
    dict(anim="crouch", role="C crouch", path="assets/sprites/feedback/aligned-crisp/07_crouch_full.png",
         native=572.0, sole=402.0 / 411.0, graded=False, head_cut=0.36,
         bound="FEEDBACK_ART[&'crouch'] (Match2DArt), no offset/scale"),
    dict(anim="launched", role="Launch (C-recoil)", path="assets/sprites/feedback/aligned/03_c_recoil.png",
         native=1536.0, sole=741.0 / 1024.0, graded=False,
         bound="BaseFighter.tscn t28 -> SpriteFrames &'launched'"),
    dict(anim="tumble", role="Tumble (inverted C)", path="assets/sprites/feedback/aligned/04_inverted_c_df.png",
         native=1536.0, sole=913.0 / 1024.0, graded=False,
         bound="BaseFighter.tscn t29 -> SpriteFrames &'tumble'"),
    dict(anim="knockdown", role="Knockdown", path="assets/sprites/feedback/aligned/17_seated_landing.png",
         native=1536.0, sole=900.0 / 1024.0, graded=False, head_cut=0.0,
         bound="BaseFighter.tscn t26 -> SpriteFrames &'knockdown' (no 2D override)"),
    dict(anim="ko", role="KO", path="assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png",
         native=1536.0, sole=922.0 / 1024.0, graded=True, head_cut=0.0,
         bound="FEEDBACK_ART[&'ko'] (Match2DArt) offset (0,-437) scale 0.25"),
]

# The jacket's own area, hand-marked per pose as a fraction of the alpha box: (x0, y0, x1, y1).
# A pose is compared and repainted only inside this box, so the hat, face, locks, trousers and
# shoes cannot be touched even where their colour is close to the fabric.
JACKET_BOX = {
    "Idle": (0.16, 0.30, 0.84, 0.72),
    "Walk contact A": (0.16, 0.22, 0.86, 0.68),
    "Walk pass A": (0.16, 0.22, 0.86, 0.68),
    "Walk contact B": (0.16, 0.22, 0.86, 0.68),
    "Walk pass B": (0.16, 0.22, 0.86, 0.68),
    "J slap": (0.14, 0.24, 0.86, 0.64),
    "Jump (W)": (0.14, 0.20, 0.90, 0.62),
    "C crouch": (0.14, 0.46, 0.94, 0.86),
    "Launch (C-recoil)": (0.10, 0.30, 0.80, 0.78),
    "Tumble (inverted C)": (0.10, 0.30, 0.80, 0.78),
    "Knockdown": (0.06, 0.44, 0.72, 0.86),
    "KO": (0.06, 0.34, 0.76, 0.82),
}

SHEET_BG = (24, 26, 30)
SHEET_FG = (238, 240, 244)
SHEET_DIM = (150, 156, 166)
SHEET_ACC = (255, 196, 96)
SHEET_GOOD = (120, 224, 168)
SHEET_BAD = (255, 128, 128)


def font(size=14, bold=False):
    for name in (("DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"),):
        for base in ("/usr/share/fonts/truetype/dejavu/", "/usr/share/fonts/dejavu/"):
            p = base + name
            if os.path.exists(p):
                try:
                    return ImageFont.truetype(p, size)
                except OSError:
                    pass
    try:
        return ImageFont.load_default(size=size)
    except TypeError:
        return ImageFont.load_default()


def load(rel):
    p = os.path.join(ROOT, rel)
    im = Image.open(p).convert("RGBA")
    return im, np.asarray(im).astype(np.float32) / 255.0


def alpha_bbox(arr, thr=0.22):
    m = arr[..., 3] >= thr
    ys, xs = np.where(m)
    if len(xs) == 0:
        return None
    return int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1


def sha(rel):
    p = os.path.join(ROOT, rel)
    h = hashlib.sha256()
    with open(p, "rb") as f:
        for chunk in iter(lambda: f.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


# ---- colour -------------------------------------------------------------------------------
def srgb_to_lab(rgb):
    """rgb float 0..1 (n,3) -> CIE Lab D65."""
    c = rgb.copy()
    c = np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)
    m = np.array([[0.4124564, 0.3575761, 0.1804375],
                  [0.2126729, 0.7151522, 0.0721750],
                  [0.0193339, 0.1191920, 0.9503041]], dtype=np.float32)
    xyz = c @ m.T
    white = np.array([0.95047, 1.0, 1.08883], dtype=np.float32)
    t = xyz / white
    f = np.where(t > 0.008856, np.cbrt(np.maximum(t, 1e-8)), 7.787 * t + 16.0 / 116.0)
    L = 116.0 * f[:, 1] - 16.0
    a = 500.0 * (f[:, 0] - f[:, 1])
    b = 200.0 * (f[:, 1] - f[:, 2])
    return np.stack([L, a, b], 1)


def lab_to_srgb(lab):
    L, a, b = lab[:, 0], lab[:, 1], lab[:, 2]
    fy = (L + 16.0) / 116.0
    fx = fy + a / 500.0
    fz = fy - b / 200.0
    def finv(t):
        return np.where(t ** 3 > 0.008856, t ** 3, (t - 16.0 / 116.0) / 7.787)
    xyz = np.stack([finv(fx), finv(fy), finv(fz)], 1) * np.array([0.95047, 1.0, 1.08883])
    m = np.array([[3.2404542, -1.5371385, -0.4985314],
                  [-0.9692660, 1.8760108, 0.0415560],
                  [0.0556434, -0.2040259, 1.0572252]], dtype=np.float32)
    c = xyz @ m.T
    c = np.clip(c, 0.0, 1.0)
    return np.where(c <= 0.0031308, c * 12.92, 1.055 * np.power(c, 1 / 2.4) - 0.055)


def lch(lab):
    L = lab[:, 0]
    C = np.sqrt(lab[:, 1] ** 2 + lab[:, 2] ** 2)
    h = np.degrees(np.arctan2(lab[:, 2], lab[:, 1])) % 360.0
    return L, C, h


def transfer_jacket(arr, mask, ref, strength=1.0):
    """Repaint the masked fabric so its fold shadow / midtone / highlight bands sit on the
    approved idle's. Hue is kept; L is shifted and C scaled per band, blended smoothly in L so
    there is no band step. Ink, cream piping, skin, shoes and every pixel outside the mask are
    returned byte-identical.
    """
    out = arr.copy()
    h, w = arr.shape[:2]
    idx = np.nonzero(mask.reshape(-1))[0]
    if len(idx) < 40:
        return out, dict(applied=False, reason="mask too small")
    flat = out[..., :3].reshape(-1, 3).copy()
    lab = srgb_to_lab(flat[idx])
    L, C, hu = lch(lab)
    bands = band_bounds(L)

    def band_med(vals, sel):
        return float(np.median(vals[sel])) if sel.any() else None

    nodes = []
    for name, (lo, hi) in bands.items():
        sel = (L >= lo) & (L < hi)
        if sel.sum() < 20 or name not in ref["bands"]:
            continue
        rl = ref["bands"][name]["L"]
        rc = ref["bands"][name]["C"]
        if rl is None or rc is None:
            continue
        rh = ref["bands"][name].get("h")
        dh = 0.0
        if rh is not None:
            dh = ((rh - float(np.median(hu[sel])) + 180.0) % 360.0) - 180.0
        nodes.append((float(np.median(L[sel])), rl - float(np.median(L[sel])),
                      (rc + 1e-6) / (float(np.median(C[sel])) + 1e-6), dh))
    if not nodes:
        return out, dict(applied=False, reason="no bands")
    nodes.sort()
    xs = np.array([n[0] for n in nodes], dtype=np.float32)
    dLs = np.array([n[1] for n in nodes], dtype=np.float32)
    sCs = np.array([n[2] for n in nodes], dtype=np.float32)
    dHs = np.array([n[3] for n in nodes], dtype=np.float32)
    dL = np.interp(L, xs, dLs) * strength
    sC = 1.0 + (np.interp(L, xs, sCs) - 1.0) * strength
    # Cap the hue move at 15 deg and leave near-neutral pixels alone: their hue is not a
    # reliable read of the fabric and rotating it is what produced speckle in the first pass.
    dH = np.clip(np.interp(L, xs, dHs) * strength, -15.0, 15.0)
    fabric = C >= 6.0
    dL = np.where(fabric, dL, 0.0)
    sC = np.where(fabric, sC, 1.0)
    dH = np.where(fabric, dH, 0.0)
    newL = np.clip(L + dL, 0.0, 100.0)
    newC = np.clip(C * sC, 0.0, 140.0)
    new_hu = np.radians(hu + dH)
    a2 = newC * np.cos(new_hu)
    b2 = newC * np.sin(new_hu)
    new_rgb = lab_to_srgb(np.stack([newL, a2, b2], 1))
    flat[idx] = new_rgb
    out[..., :3] = flat.reshape(h, w, 3)
    out[..., 3] = arr[..., 3]
    return out, dict(applied=True, strength=strength,
                     px=int(len(idx)), bands={k: (round(v[0], 1), round(v[1], 1))
                                              for k, v in bands.items()})


def delta_e_00(lab1, lab2):
    """CIEDE2000 for (n,3) arrays."""
    L1, a1, b1 = lab1[:, 0], lab1[:, 1], lab1[:, 2]
    L2, a2, b2 = lab2[:, 0], lab2[:, 1], lab2[:, 2]
    C1 = np.hypot(a1, b1)
    C2 = np.hypot(a2, b2)
    Cb = (C1 + C2) / 2.0
    G = 0.5 * (1 - np.sqrt(Cb ** 7 / (Cb ** 7 + 25.0 ** 7)))
    a1p, a2p = (1 + G) * a1, (1 + G) * a2
    C1p, C2p = np.hypot(a1p, b1), np.hypot(a2p, b2)
    h1p = np.degrees(np.arctan2(b1, a1p)) % 360
    h2p = np.degrees(np.arctan2(b2, a2p)) % 360
    dLp = L2 - L1
    dCp = C2p - C1p
    dhp = h2p - h1p
    dhp = np.where(dhp > 180, dhp - 360, np.where(dhp < -180, dhp + 360, dhp))
    dHp = 2 * np.sqrt(C1p * C2p) * np.sin(np.radians(dhp / 2))
    Lbp = (L1 + L2) / 2
    Cbp = (C1p + C2p) / 2
    hsum = h1p + h2p
    hbp = np.where(np.abs(h1p - h2p) <= 180, hsum / 2,
                   np.where(hsum < 360, (hsum + 360) / 2, (hsum - 360) / 2))
    T = (1 - 0.17 * np.cos(np.radians(hbp - 30)) + 0.24 * np.cos(np.radians(2 * hbp))
         + 0.32 * np.cos(np.radians(3 * hbp + 6)) - 0.20 * np.cos(np.radians(4 * hbp - 63)))
    dtheta = 30 * np.exp(-(((hbp - 275) / 25) ** 2))
    Rc = 2 * np.sqrt(Cbp ** 7 / (Cbp ** 7 + 25.0 ** 7))
    Sl = 1 + (0.015 * (Lbp - 50) ** 2) / np.sqrt(20 + (Lbp - 50) ** 2)
    Sc = 1 + 0.045 * Cbp
    Sh = 1 + 0.015 * Cbp * T
    Rt = -np.sin(np.radians(2 * dtheta)) * Rc
    return np.sqrt((dLp / Sl) ** 2 + (dCp / Sc) ** 2 + (dHp / Sh) ** 2
                   + Rt * (dCp / Sc) * (dHp / Sh))


# ---- jacket mask --------------------------------------------------------------------------
# The barn-red / plum track jacket. Measured on the approved idle: the lit fabric sits at
# HSV hue ~340-350, S 0.69, V 0.38 (rgb 0.383,0.124,0.189); its folds cool to hue ~280-310,
# S 0.17, V 0.18-0.27. Skin is hue 20-30, S 0.60 and is excluded by hue alone; ink lines are
# near-black (V<0.10, S<0.25) and are excluded so the candidate can never repaint them.
def hsv_of(rgb):
    mx = rgb.max(1)
    mn = rgb.min(1)
    d = mx - mn
    s = np.where(mx > 1e-6, d / np.maximum(mx, 1e-6), 0.0)
    r, g, b = rgb[:, 0], rgb[:, 1], rgb[:, 2]
    h = np.zeros(len(rgb), dtype=np.float32)
    dd = np.maximum(d, 1e-9)
    m = (mx == r)
    h[m] = ((g[m] - b[m]) / dd[m]) % 6
    m = (mx == g) & ~(mx == r)
    h[m] = ((b[m] - r[m]) / dd[m]) + 2
    m = (mx == b) & ~(mx == r) & ~(mx == g)
    h[m] = ((r[m] - g[m]) / dd[m]) + 4
    return (h * 60.0) % 360.0, s, mx


def jacket_colour(arr):
    """The barn-red / plum fabric family, wide enough to hold its folds and its highlights."""
    rgb = arr[..., :3].reshape(-1, 3)
    a = arr[..., 3].reshape(-1)
    lab = srgb_to_lab(rgb)
    L, A, B = lab[:, 0], lab[:, 1], lab[:, 2]
    fam = (A >= 14.0) & (B <= 22.0) & (L >= 6.0) & (L <= 72.0) & (a >= 0.9)
    return fam.reshape(arr.shape[0], arr.shape[1])


def _component_from(mask, seed):
    """4-connected component of `mask` that contains `seed` (BFS; no SciPy here)."""
    from collections import deque
    h, w = mask.shape
    sx, sy = int(seed[0]), int(seed[1])
    if not (0 <= sx < w and 0 <= sy < h) or not mask[sy, sx]:
        # fall back to the nearest masked pixel
        ys, xs = np.nonzero(mask)
        if len(xs) == 0:
            return np.zeros_like(mask)
        i = int(np.argmin((xs - sx) ** 2 + (ys - sy) ** 2))
        sx, sy = int(xs[i]), int(ys[i])
    seen = np.zeros_like(mask, dtype=bool)
    q = deque([(sx, sy)])
    seen[sy, sx] = True
    while q:
        x, y = q.popleft()
        if x > 0 and mask[y, x - 1] and not seen[y, x - 1]:
            seen[y, x - 1] = True; q.append((x - 1, y))
        if x + 1 < w and mask[y, x + 1] and not seen[y, x + 1]:
            seen[y, x + 1] = True; q.append((x + 1, y))
        if y > 0 and mask[y - 1, x] and not seen[y - 1, x]:
            seen[y - 1, x] = True; q.append((x, y - 1))
        if y + 1 < h and mask[y + 1, x] and not seen[y + 1, x]:
            seen[y + 1, x] = True; q.append((x, y + 1))
    return seen


def jacket_mask(arr, box_frac):
    """Jacket pixels only: the hand-marked jacket box, minus everything that is not fabric.

    Colour alone cannot separate the shaded face from the shaded fabric (both read a* ~ 25,
    b* ~ 3), so the box does the region work and the colour family only rejects what the box
    may still catch: orange skin and tan Wallabees (b* > 22), cream stripes and sock (L* > 68),
    indigo trousers (a* < -1), and ink lines (L* < 6, which stay byte-identical).
    """
    bb = alpha_bbox(arr)
    if not bb:
        return np.zeros(arr.shape[:2], dtype=bool)
    bx0, by0, bx1, by1 = bb
    x0, y0, x1, y1 = box_frac
    keep = np.zeros(arr.shape[:2], dtype=bool)
    keep[int(by0 + (by1 - by0) * y0):int(by0 + (by1 - by0) * y1),
         int(bx0 + (bx1 - bx0) * x0):int(bx0 + (bx1 - bx0) * x1)] = True
    rgb = arr[..., :3].reshape(-1, 3)
    lab = srgb_to_lab(rgb)
    L, A, B = lab[:, 0], lab[:, 1], lab[:, 2]
    fam = (B <= 24.0) & (L <= 68.0) & (L >= 6.0) & (A >= 8.0) & (arr[..., 3].reshape(-1) >= 0.9)
    return keep & fam.reshape(arr.shape[:2])


def band_bounds(L):
    """Fold-shadow / midtone / highlight split, by L terciles of the masked fabric."""
    p33, p80 = np.percentile(L, 33), np.percentile(L, 80)
    return {"shadow": (0.0, p33), "mid": (p33, p80), "highlight": (p80, 200.0)}


def jacket_stats(arr, box_frac):
    """Numbers for the jacket only, on the authored canvas."""
    h, w = arr.shape[:2]
    rgb = arr[..., :3].reshape(-1, 3)
    mask = jacket_mask(arr, box_frac).reshape(-1)
    if mask.sum() < 40:
        return None
    lab = srgb_to_lab(rgb[mask])
    L, C, hue = lch(lab)
    bands = band_bounds(L)
    out = dict(
        px=int(mask.sum()),
        L_med=round(float(np.median(L)), 2), C_med=round(float(np.median(C)), 2),
        h_med=round(float(np.median(hue)), 1),
        L_p10=round(float(np.percentile(L, 10)), 2),
        L_p90=round(float(np.percentile(L, 90)), 2),
        median_lab=[round(float(x), 2) for x in np.median(lab, 0)],
        bands={},
    )
    for name, (lo, hi) in bands.items():
        sel = (L >= lo) & (L < hi)
        out["bands"][name] = dict(
            px=int(sel.sum()),
            L=round(float(np.median(L[sel])), 2) if sel.any() else None,
            C=round(float(np.median(C[sel])), 2) if sel.any() else None,
            h=round(float(np.median(hue[sel])), 1) if sel.any() else None,
        )
    return out


def measure():
    rows = []
    for b in BOUND:
        im, arr = load(b["path"])
        w, h = im.size
        cap = b["native"] / float(max(w, h))
        bb = alpha_bbox(arr)
        authored = [0, 0, 0, 0]
        if bb:
            authored = [bb[0] * cap, bb[1] * cap, bb[2] * cap, bb[3] * cap]
        body_authored = (authored[3] - authored[1]) if bb else 0.0
        # on-screen px on the 1280x720 canvas = authored px x 0.25 (idle's drawn scale)
        screen_h = body_authored * 0.25
        row = dict(b, size=[w, h], import_cap=round(cap, 4), alpha_bbox=list(bb) if bb else None,
                   authored_bbox=[round(v, 1) for v in authored],
                   body_px_authored=round(body_authored, 1),
                   body_px_screen=round(screen_h, 1),
                   body_metres=round(body_authored / PX_PER_M_SOURCE, 3),
                   canvas_screen_px=[round(w * cap * 0.25, 1), round(h * cap * 0.25, 1)],
                   sha256=sha(b["path"]))
        # jacket numbers on the authored canvas
        stats = jacket_stats(arr, JACKET_BOX[b["role"]])
        if stats:
            row["jacket"] = stats
        row["landmarks"] = landmarks(arr)
        rows.append(row)
    # deltaE00 of each frame's jacket midtone against the bound idle's
    ref = next(r for r in rows if r["role"] == "Idle")
    ref_lab = np.array(ref["jacket"]["median_lab"], dtype=np.float32)
    for r in rows:
        if "jacket" not in r:
            continue
        lab = np.array(r["jacket"]["median_lab"], dtype=np.float32)
        r["jacket"]["dE00_vs_idle"] = round(float(delta_e_00(lab[None, :], ref_lab[None, :])[0]), 2)
        r["jacket"]["dL_vs_idle"] = round(float(lab[0] - ref_lab[0]), 2)
        r["jacket"]["dC_vs_idle"] = round(float(np.hypot(*lab[1:]) - np.hypot(*ref_lab[1:])), 2)
    doc = dict(
        note="Offline measurement of the drawings the 2D match binds for Feedback. "
             "Screen pixels are for the 1280x720 canvas (idle drawn at 0.25).",
        basis=dict(px_per_m_source=round(PX_PER_M_SOURCE, 3),
                   screen_px_per_m=round(SCREEN_PX_PER_M, 3),
                   idle_drawn_scale=0.25),
        frames=rows,
    )
    os.makedirs(OUT, exist_ok=True)
    with open(os.path.join(OUT, "measure.json"), "w") as f:
        json.dump(doc, f, indent=2)
    return doc


# ---- landmarks and composites --------------------------------------------------------------
def _components(mask, min_area=150):
    """4-connected components (area, x0, y0, x1, y1), largest first. No SciPy in this venv."""
    from collections import deque
    h, w = mask.shape
    seen = np.zeros_like(mask, dtype=bool)
    out = []
    ys, xs = np.nonzero(mask)
    for i, j in zip(ys, xs):
        if seen[i, j]:
            continue
        q = deque([(j, i)])
        seen[i, j] = True
        n = 0
        ax0 = ay0 = 10 ** 9
        ax1 = ay1 = -1
        while q:
            x, y = q.popleft()
            n += 1
            ax0 = min(ax0, x); ay0 = min(ay0, y); ax1 = max(ax1, x); ay1 = max(ay1, y)
            for nx, ny in ((x + 1, y), (x - 1, y), (x, y + 1), (x, y - 1)):
                if 0 <= nx < w and 0 <= ny < h and mask[ny, nx] and not seen[ny, nx]:
                    seen[ny, nx] = True
                    q.append((nx, ny))
        if n >= min_area:
            out.append((n, ax0, ay0, ax1, ay1))
    out.sort(reverse=True)
    return out


def landmarks(arr):
    """Angle-robust size landmarks, in authored pixels, on the drawing's own canvas.

    crown        : top opaque row
    hat_w        : widest silhouette row in the top 12 % of the figure (hat brim)
    shoe_len     : long side of the biggest tan Wallabee component
    shoe_h       : short side of that component
    stance       : full silhouette width at its widest row
    crown_to_sole: drawn body height
    """
    bb = alpha_bbox(arr)
    if not bb:
        return None
    x0, y0, x1, y1 = bb
    m = arr[..., 3] >= 0.22
    sub = m[y0:y1, x0:x1]
    hh = sub.shape[0]
    rows = np.where(sub.any(1))[0]
    crown = int(rows[0])
    sole = int(rows[-1])
    top = sub[:max(2, int(hh * 0.12))]
    hat_w = int(top.sum(1).max())
    band_idx = int(np.argmax(sub.sum(1)))
    sx = np.where(sub[band_idx])[0]
    stance = int(sx[-1] - sx[0] + 1)
    lab = srgb_to_lab(arr[..., :3].reshape(-1, 3))
    L, A, B = lab[:, 0], lab[:, 1], lab[:, 2]
    tan = ((B >= 18.0) & (B <= 48.0) & (L >= 38.0) & (L <= 92.0) & (A >= 5.0) & (A <= 32.0)
           & (arr[..., 3].reshape(-1) >= 0.9)).reshape(arr.shape[:2])
    cc = _components(tan)
    shoe_len = shoe_h = shoe_area = 0
    shoe_box = None
    if cc:
        n, ax0, ay0, ax1, ay1 = cc[0]
        shoe_area, shoe_len, shoe_h = n, ax1 - ax0 + 1, ay1 - ay0 + 1
        shoe_box = [int(ax0), int(ay0), int(ax1), int(ay1)]
    return dict(crown=int(crown + y0), sole=int(sole + y0), hat_w=int(hat_w), stance=int(stance),
                shoe_len=int(shoe_len), shoe_h=int(shoe_h), shoe_area=int(shoe_area),
                shoe_box=shoe_box, crown_to_sole=int(sole - crown + 1))


def match_image(im, native, pixel_scale=0.25):
    """One drawing at the match's drawn size (0.25 of the authored pixel, cap-corrected)."""
    w, h = im.size
    cap = native / float(max(w, h))
    s = pixel_scale * cap
    return im.resize((max(1, int(round(w * s))), max(1, int(round(h * s)))), Image.LANCZOS)


def paste_ground(dst, sprite, sole_frac, cx, ground_y, shade=None):
    """Paste a match-scale drawing with its sole row on ground_y and its pivot column on cx."""
    w, h = sprite.size
    sx = int(round(cx - w / 2.0))
    sy = int(round(ground_y - sole_frac * h))
    base = dst
    if shade:
        base = Image.new("RGBA", dst.size, shade)
        base.alpha_composite(dst)
    base.alpha_composite(sprite, (sx, sy))
    return base, (sx, sy)


def text(d, xy, s, size=13, fill=SHEET_FG, bold=False, anchor="la"):
    d.text(xy, s, font=font(size, bold), fill=fill, anchor=anchor)


def inspect(doc):
    """Mask check: each bounding drawing at match size, with the jacket mask in green."""
    roles = ["Idle", "Walk contact A", "J slap", "Jump (W)", "C crouch", "Knockdown", "KO"]
    rows = [r for r in doc["frames"] if r["role"] in roles]
    cell_w, cell_h, gap = 800, 540, 14
    cols = 1
    W = gap + cols * (cell_w + gap)
    H = 44 + len(rows) * (cell_h + 26)
    sheet = Image.new("RGBA", (W, H), SHEET_BG + (255,))
    d = ImageDraw.Draw(sheet)
    text(d, (gap, 12), "Jacket mask check (green = fabric pixels the candidate may touch)", 15, SHEET_FG, True)
    y = 44
    for r in rows:
        im, arr = load(r["path"])
        mask = jacket_mask(arr, JACKET_BOX[r["role"]])
        mv = match_image(im, r["native"], 0.5)   # 2x the match size, for checking the mask
        a8 = (mask.astype(np.uint8) * 255)
        premul = Image.fromarray(np.dstack([a8, a8, a8, a8]), "RGBA")
        mm = match_image(premul, r["native"], 0.5)
        # overlay mask on the drawing: green where the candidate may repaint
        ov = Image.new("RGBA", mv.size, (0, 0, 0, 0))
        ov.paste((70, 230, 140, 110), (0, 0), mm.getchannel("A"))
        mv.alpha_composite(ov)
        x = gap
        for k in range(cols):
            sheet.alpha_composite(mv, (x + (cell_w - mv.width) // 2, y + (cell_h - mv.height) // 2))
            break
        j = r.get("jacket", {})
        text(d, (gap, y + cell_h + 2), f"{r['role']}  ·  {j.get('px', 0)} px  ·  "
             f"L*{j.get('L_med')} C*{j.get('C_med')} h{j.get('h_med')}  ·  dE00 {j.get('dE00_vs_idle')}",
             11, SHEET_DIM)
        y += cell_h + 26
    sheet.save(os.path.join(OUT, "00_mask_check.png"))


def _marks(d, sp, sole_frac, cx, ground_y, lm, im_h, scale_px):
    """Short landmark ticks on one match-scale drawing (marks measured off the alpha/tan)."""
    w, h = sp.size
    left = cx - w // 2
    top = ground_y - sole_frac * h
    y_of = lambda row: top + (row / float(im_h)) * h
    # hat width: a bar across the widest hat row
    y_hat = y_of(lm["crown"] + max(2, int((lm["sole"] - lm["crown"]) * 0.05)))
    half = lm["hat_w"] * scale_px * 0.5
    d.line([(cx - half, y_hat), (cx + half, y_hat)], fill=SHEET_ACC + (230,), width=2)
    # crown
    d.line([(cx - 16, y_of(lm["crown"])), (cx + 16, y_of(lm["crown"]))], fill=SHEET_ACC + (230,), width=1)
    # shoe box
    if lm.get("shoe_box"):
        x0, y0, x1, y1 = lm["shoe_box"]
        d.rectangle([left + x0 * scale_px, y_of(y0), left + x1 * scale_px, y_of(y1)],
                    outline=SHEET_GOOD + (230,), width=1)
    # stance at the ground
    d.line([(cx - lm["stance"] * scale_px * 0.5, ground_y + 4),
            (cx + lm["stance"] * scale_px * 0.5, ground_y + 4)], fill=SHEET_BAD + (200,), width=2)


def lineup(doc):
    """One match-scale lineup, anchored on the drawn sole / body contact."""
    by_role = {r["role"]: r for r in doc["frames"]}
    top = [by_role["Idle"], by_role["C crouch"], by_role["Idle"]]
    fall = [by_role["Launch (C-recoil)"], by_role["Tumble (inverted C)"],
            by_role["Knockdown"], by_role["KO"]]
    W = 1200
    H = 740
    sheet = Image.new("RGBA", (W, H), SHEET_BG + (255,))
    d = ImageDraw.Draw(sheet)
    text(d, (24, 14), "Feedback at match scale (1280x720 canvas) - soles on one ground line", 16,
         SHEET_FG, True)
    text(d, (24, 36), "0.25 px per authored px = 79.1 px per metre; every drawing is seated on its SOLE row;",
         11, SHEET_DIM)
    text(d, (24, 50), "yellow = hat brim width + crown, green = biggest Wallabee, red = stance width at the ground",
         11, SHEET_DIM)
    ground_a = 330
    x = 24
    for r in top:
        im, arr = load(r["path"])
        sp = match_image(im, r["native"])
        cap = r["native"] / float(max(im.size))
        cx = x + 150
        paste_ground(sheet, sp, r["sole"], cx, ground_a)
        lm = r["landmarks"]
        _marks(d, sp, r["sole"], cx, ground_a, lm, im.size[1], 0.25 * cap)
        text(d, (x, ground_a + 16), r["role"], 14, SHEET_FG, True)
        text(d, (x, ground_a + 34), f"body {r['body_px_screen']} px = {r['body_metres']} m", 11, SHEET_DIM)
        text(d, (x, ground_a + 49), f"hat {lm['hat_w']}  shoe {lm['shoe_len']}x{lm['shoe_h']}  stance {lm['stance']}",
             10, SHEET_DIM)
        text(d, (x, ground_a + 63), os.path.basename(r["path"]), 9, SHEET_DIM)
        x += 300
    d.line([(24, ground_a), (W - 24, ground_a)], fill=SHEET_FG + (90,), width=1)

    # ratios, C against the idle it replaces
    di, dc = by_role["Idle"]["landmarks"], by_role["C crouch"]["landmarks"]
    ri = by_role["Idle"]
    rc = by_role["C crouch"]
    text(d, (24, 424), "C against the idle - same 0.003160 m/px drawing density, so these are drawing ratios",
         13, SHEET_FG, True)
    rows = [("drawn body height", rc["body_px_screen"], ri["body_px_screen"]),
            ("hat brim width", dc["hat_w"], di["hat_w"]),
            ("Wallabee long side", dc["shoe_len"], di["shoe_len"]),
            ("stance width at ground", dc["stance"], di["stance"])]
    yy = 446
    for label, a, b in rows:
        ratio = a / b if b else 0.0
        text(d, (40, yy), f"{label:<24} C {a:>4}   idle {b:>4}   ratio {ratio:.2f}", 12,
             SHEET_ACC if 0.94 <= ratio <= 1.06 else SHEET_BAD)
        yy += 17
    text(d, (640, 446), "A uniform rescale needs several landmarks to agree.", 12, SHEET_FG)
    text(d, (640, 464), "Here they do not: the hat is smaller than the idle's and the", 11, SHEET_DIM)
    text(d, (640, 478), "Wallabee and the stance are larger. That is a drawing difference,", 11, SHEET_DIM)
    text(d, (640, 492), "not one scale number. See 04_c_landmarks.png.", 11, SHEET_DIM)

    text(d, (24, 540), "The fall family - every knockdown / K.O. drawing the match can show", 15,
         SHEET_FG, True)
    ground_b = 662
    x = 24
    for r in fall:
        im, arr = load(r["path"])
        sp = match_image(im, r["native"])
        cap = r["native"] / float(max(im.size))
        cx = x + 135
        paste_ground(sheet, sp, r["sole"], cx, ground_b)
        flat_lm = dict(r["landmarks"])
        flat_lm["hat_w"] = 0
        _marks(d, sp, r["sole"], cx, ground_b, flat_lm, im.size[1], 0.25 * cap)
        text(d, (x, ground_b + 12), r["role"], 12, SHEET_FG, True)
        text(d, (x, ground_b + 28), f"{sp.width}x{sp.height} px drawn   jacket dE00 "
             f"{r.get('jacket', {}).get('dE00_vs_idle')}", 9, SHEET_DIM)
        text(d, (x, ground_b + 40), f"graded {'yes' if r['graded'] else 'no'}", 9,
             SHEET_GOOD if r["graded"] else SHEET_BAD)
        x += 295
    sheet.save(os.path.join(OUT, "01_lineup_match_scale.png"))


def c_landmarks(doc):
    """Idle and C side by side at 2x, with the same landmark marks."""
    by_role = {r["role"]: r for r in doc["frames"]}
    W, H = 1200, 520
    sheet = Image.new("RGBA", (W, H), SHEET_BG + (255,))
    d = ImageDraw.Draw(sheet)
    text(d, (24, 14), "C (crouch) against the idle at 2x match size, both on the same ground line", 15,
         SHEET_FG, True)
    text(d, (24, 34), "measured landmarks only; no warp, no row shift, no per-pose scale", 11, SHEET_DIM)
    ground = 430
    for i, role in enumerate(("Idle", "C crouch", "Idle")):
        r = by_role[role]
        im, arr = load(r["path"])
        sp = match_image(im, r["native"], 0.5)
        cap = r["native"] / float(max(im.size))
        cx = 190 + i * 400
        paste_ground(sheet, sp, r["sole"], cx, ground)
        _marks(d, sp, r["sole"], cx, ground, r["landmarks"], im.size[1], 0.5 * cap)
        text(d, (cx - 150, ground + 14), role, 13, SHEET_FG, True)
        text(d, (cx - 150, ground + 30), f"body {r['body_px_screen']} px at match size", 10, SHEET_DIM)
    sheet.save(os.path.join(OUT, "04_c_landmarks.png"))


DRIFT_ROLES = ["Walk contact A", "Walk pass A", "Walk contact B", "Walk pass B", "J slap",
               "Jump (W)", "C crouch", "Launch (C-recoil)", "Tumble (inverted C)",
               "Knockdown", "KO"]


def jacket(doc):
    """Jacket-only candidate on every frame that drifts, plus the proof that only the jacket
    moved. Writes the candidates next to the sheets; `assets/` is never written."""
    import shutil
    by_role = {r["role"]: r for r in doc["frames"]}
    ref = by_role["Idle"]["jacket"]
    cand_dir = os.path.join(OUT, "candidates")
    os.makedirs(cand_dir, exist_ok=True)
    proof = []
    for role in DRIFT_ROLES:
        r = by_role[role]
        im, arr = load(r["path"])
        arr = arr.copy()
        mask = jacket_mask(arr, JACKET_BOX[role])
        cand, info = transfer_jacket(arr, mask, ref, 0.5)
        if not info.get("applied"):
            proof.append(dict(role=role, applied=False, reason=info.get("reason")))
            continue
        diff = np.any(np.abs(cand - arr) > 0, axis=2)
        outside = int((diff & ~mask).sum())
        inside_unmoved = int((~diff & mask).sum())
        ink = (srgb_to_lab(arr[..., :3].reshape(-1, 3))[:, 0] < 6.0).reshape(arr.shape[:2])
        ink_moved = int((diff & ink).sum())
        cstat = jacket_stats(cand, JACKET_BOX[role])
        out_name = os.path.join(cand_dir, os.path.basename(r["path"]).replace(".png", "_jacket_v1.png"))
        Image.fromarray((np.clip(cand, 0, 1) * 255).round().astype(np.uint8)).save(out_name)
        proof.append(dict(role=role, applied=True, src=r["path"],
                          candidate=os.path.relpath(out_name, ROOT),
                          moved_px=int(diff.sum()), moved_outside_mask=outside,
                          masked_px=int(mask.sum()), masked_unmoved=inside_unmoved,
                          ink_moved=ink_moved,
                          dE00_before=r["jacket"]["dE00_vs_idle"],
                          dE00_after=(round(float(delta_e_00(
                              np.array(cstat["median_lab"], dtype=np.float32)[None, :],
                              np.array(ref["median_lab"], dtype=np.float32)[None, :])[0]), 2)
                                      if cstat else None),
                          bands_before={k: dict(L=v["L"], C=v["C"], h=v["h"])
                                        for k, v in r["jacket"]["bands"].items()},
                          bands_after={k: dict(L=v["L"], C=v["C"], h=v["h"])
                                       for k, v in (cstat or {}).get("bands", {}).items()}))
    doc["jacket_candidate"] = dict(reference_role="Idle", reference_lab=ref["median_lab"],
                                   frames=proof)
    with open(os.path.join(OUT, "jacket_candidates.json"), "w") as f:
        json.dump(dict(reference=ref, frames=proof, basis=doc["basis"]), f, indent=2)
    return doc


def jacket_sheets(doc):
    by_role = {r["role"]: r for r in doc["frames"]}
    ref = by_role["Idle"]["jacket"]
    rows = ["Idle"] + DRIFT_ROLES
    # --- sheet 1: match size, current vs proposed, neutral background ---------------------
    cw, ch = 200, 212
    x_cur = 40
    x_pro = 40 + cw + 40
    W = x_pro + cw + 40
    H = 108 + ch * len(rows)
    sheet = Image.new("RGBA", (W, H), (128, 128, 128, 255))
    d = ImageDraw.Draw(sheet)
    text(d, (16, 12), "Feedback jacket - current (left) vs jacket-only candidate (right)", 15,
         (245, 245, 245), True)
    text(d, (16, 30), "normal game size (1280x720 canvas), neutral background, no extra grading", 11,
         (55, 55, 55))
    text(d, (x_cur + cw // 2, 62), "CURRENT", 11, (35, 35, 35), True, "ma")
    text(d, (x_pro + cw // 2, 62), "PROPOSED", 11, (35, 35, 35), True, "ma")
    y = 80
    for role in rows:
        r = by_role[role]
        im, arr = load(r["path"])
        sp = match_image(im, r["native"])
        j = r["jacket"]
        paste_ground(sheet, sp, r["sole"], x_cur + cw // 2, y + ch - 8)
        if role != "Idle":
            cand_path = os.path.join(OUT, "candidates",
                                     os.path.basename(r["path"]).replace(".png", "_jacket_v1.png"))
            if os.path.exists(cand_path):
                cim = Image.open(cand_path).convert("RGBA")
                csp = match_image(cim, r["native"])
                paste_ground(sheet, csp, r["sole"], x_pro + cw // 2, y + ch - 8)
        else:
            text(d, (x_pro + cw // 2, y + ch - 8 - 8), "reference", 10, (55, 55, 55), False, "ma")
        text(d, (16, y + 8), f"{role}   L*{j['L_med']} C*{j['C_med']} h{j['h_med']}  dE00 {j['dE00_vs_idle']}",
             11, (250, 250, 250) if role != "Idle" else (255, 235, 170), True)
        y += ch
    sheet.save(os.path.join(OUT, "02_jacket_current_vs_proposed_match.png"))

    # --- sheet 2: native-size jacket crops, 1:1 -------------------------------------------------
    cw2, ch2 = 420, 260
    W2 = 30 + cw2 * 2
    H2 = 90 + ch2 * len(rows)
    sheet2 = Image.new("RGBA", (W2, H2), (128, 128, 128, 255))
    d2 = ImageDraw.Draw(sheet2)
    text(d2, (16, 14), "Jacket at native pixels, 1:1 · approved idle is the reference", 15,
         (245, 245, 245), True)
    text(d2, (16, 36), "midtones / fold shadows / highlights measured separately on the same mask", 11,
         (55, 55, 55))
    text(d2, (30 + cw2 // 2 - 30, 60), "CURRENT", 11, (35, 35, 35), True)
    text(d2, (30 + cw2 + cw2 // 2 - 35, 60), "PROPOSED", 11, (35, 35, 35), True)
    y = 78
    for role in rows:
        r = by_role[role]
        im, arr = load(r["path"])
        mask = jacket_mask(arr, JACKET_BOX[role])
        bb = alpha_bbox(arr)
        bx0, by0, bx1, by1 = bb
        kx0, ky0, kx1, ky1 = JACKET_BOX[role]
        x0 = int(bx0 + (bx1 - bx0) * kx0); x1 = int(bx0 + (bx1 - bx0) * kx1)
        y0 = int(by0 + (by1 - by0) * ky0); y1 = int(by0 + (by1 - by0) * ky1)
        crop = im.crop((x0, y0, x1, y1))
        cand_path = os.path.join(OUT, "candidates",
                                 os.path.basename(r["path"]).replace(".png", "_jacket_v1.png"))
        cand_crop = Image.open(cand_path).convert("RGBA").crop((x0, y0, x1, y1)) \
            if os.path.exists(cand_path) else crop
        for k, (img, ox) in enumerate(((crop, 30), (cand_crop, 30 + cw2))):
            flat = Image.new("RGBA", img.size, (128, 128, 128, 255))
            flat.alpha_composite(img)
            if img.width > cw2 - 20 or img.height > ch2 - 44:
                s = min((cw2 - 20) / img.width, (ch2 - 44) / img.height)
                flat = flat.resize((int(img.width * s), int(img.height * s)), Image.LANCZOS)
            sheet2.alpha_composite(flat, (ox + (cw2 - flat.width) // 2, y + 22))
        j = r["jacket"]
        b = j["bands"]
        text(d2, (16, y + 4), f"{role}   L*{j['L_med']} C*{j['C_med']} h{j['h_med']}°   ΔE00 {j['dE00_vs_idle']}",
             11, (250, 250, 250), True)
        text(d2, (16, y + ch2 - 22),
             "shadow L/C " + str((b.get('shadow') or {}).get('L')) + "/" + str((b.get('shadow') or {}).get('C'))
             + "   mid " + str((b.get('mid') or {}).get('L')) + "/" + str((b.get('mid') or {}).get('C'))
             + "   high " + str((b.get('highlight') or {}).get('L')) + "/" + str((b.get('highlight') or {}).get('C')),
             10, (35, 35, 35))
        y += ch2
    sheet2.save(os.path.join(OUT, "03_jacket_native_current_vs_proposed.png"))


if __name__ == "__main__":
    stage = sys.argv[1] if len(sys.argv) > 1 else "measure"
    if stage in ("measure", "all"):
        d = measure()
        for r in d["frames"]:
            j = r.get("jacket", {})
            print(f"{r['role']:<20} {r['size']} cap={r['import_cap']:<6} body={r['body_px_screen']:>6}px"
                  f" dE00={j.get('dE00_vs_idle')} graded={r['graded']}")
    if stage in ("inspect", "all"):
        d = measure()
        inspect(d)
    if stage in ("lineup", "all"):
        d = measure()
        lineup(d)
        c_landmarks(d)
    if stage in ("jacket", "all"):
        d = jacket(measure())
        for f in d["jacket_candidate"]["frames"]:
            print(f["role"], "moved", f.get("moved_px"), "outside", f.get("moved_outside_mask"),
                  "ink_moved", f.get("ink_moved"), "dE00", f.get("dE00_before"), "->", f.get("dE00_after"))
    if stage in ("sheets", "all"):
        jacket_sheets(jacket(measure()))
        m = measure()
        lineup(m)
        c_landmarks(m)

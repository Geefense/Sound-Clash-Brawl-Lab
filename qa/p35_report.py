"""PART XXXV Worker C — the illustration-consistency audit for Feedback's C, S and BOX.

Writes every number to godot/qa/p35-art/measure.json and every sheet to the same folder.
Drawing space is the PNG's own pixels at Match2DArt.LOCKED_PX_PER_M = 316.4721 px/m.
Screen space is the live 1280x720 Night Stage Wide lens: 30 deg vertical FOV at 6.45 m,
i.e. 208.30 screen px per world metre (Arena3D documents 1.542 m -> 321 px; 321/1.542 =
208.2, so the two agree).
"""
import json, math, os, sys
sys.path.insert(0, ".")
from qa.p35_art_lib import *
from qa.p35_segment import channels, blobs, bbox as sbb
from PIL import Image, ImageDraw, ImageFont
import numpy as np

OUT = "godot/qa/p35-art"
os.makedirs(OUT, exist_ok=True)
PX_PM = PX_PER_M                       # 316.4721 drawing px per metre
SCREEN_PX_PM = 720.0 / (2 * 6.45 * math.tan(math.radians(15.0)))
BOX_PX_PM = 1202.0 / 1.542             # DRAWING_FIGURE for box_active

def crop(name):
    a = load(name); m = mask(a); b = bbox(m)
    return a[b[1]:b[3], b[0]:b[2]], b

def runs(m, y):
    row = m[y]; out = []; st = None
    for x, v in enumerate(list(row) + [False]):
        if v and st is None: st = x
        elif not v and st is not None: out.append((st, x)); st = None
    return out

def widest_run(m, y):
    r = runs(m, y)
    return max(((b - a, a, b) for a, b in r), default=(0, 0, 0))

def grey(a):
    # The hat is the only LOW-SATURATION material above the jacket: hair is brown (high
    # saturation), skin is orange, jacket maroon, trousers only appear lower down. A 50-level
    # cap is the middle of a wide plateau (30..70 gives the same width to within 2 px on
    # every drawing checked), so the measurement is not threshold-sensitive.
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    mx = np.maximum(np.maximum(r, g), b); mn = np.minimum(np.minimum(r, g), b)
    return v & (mx - mn < 50)

def jacket(a):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    return v & (r > 70) & (r < 205) & (r > g + 30) & (b > g) & (b > 30)

def hat_brim(c):
    H = c.shape[0]
    band = grey(c).copy(); band[int(H * 0.30):, :] = False
    best = max((widest_run(band, y) + (y,) for y in range(int(H * 0.30))), key=lambda t: t[0])
    return best  # (width, x0, x1, y)

def shoulder(c):
    jm = jacket(c); counts = jm.sum(axis=1)
    y = next((i for i in range(c.shape[0]) if counts[i] >= 20), None)
    if y is None: return None
    xs = np.nonzero(jm[y + 10])[0]
    w = int(xs.max() - xs.min() + 1) if len(xs) else 0
    return y, w

def shoes(c, thr=20, min_h=20):
    H = c.shape[0]; cm = mask(c)
    m = np.zeros_like(cm)
    for y in range(H - 50, H):
        for a, b in runs(cm, y):
            if b - a >= thr: m[y, a:b] = True
    return [bl for bl in blobs(m, 100) if bl["bbox"][3] - bl["bbox"][1] >= min_h]

M = {}

def measure(name, key):
    c, _ = crop(name)
    H, W = c.shape[:2]
    hw, hx0, hx1, hy = hat_brim(c)
    sh = shoulder(c)
    jm = jacket(c)
    jb = sbb(jm)
    jl = (jb[0], jb[1], jb[2], jb[3]); jt = jb
    d = {
        "file": IMG[name].replace("godot/", ""),
        "canvas": [int(load(name).shape[1]), int(load(name).shape[0])],
        "body_px": [W, H],
        "body_m": [round(m_(W), 4), round(m_(H), 4)],
        "hat_brim_px": int(hw), "hat_brim_m": round(m_(hw), 4),
        "hat_brim_row": int(hy),
        "hat_brim_x": [int(hx0), int(hx1)],
        "crown_to_jacket_px": int(sh[0]) if sh else None,
        "crown_to_jacket_m": round(m_(sh[0]), 4) if sh else None,
        "shoulder_px": int(sh[1]) if sh else None,
        "shoulder_m": round(m_(sh[1]), 4) if sh else None,
        "jacket_px": [jl[2] - jl[0], jt[3] - jt[1]],
        "jacket_m": [round(m_(jl[2] - jl[0]), 4), round(m_(jt[3] - jt[1]), 4)],
        "shoes": [],
    }
    for bl in shoes(c):
        bx = bl["bbox"]
        best = max((b - a for a, b in runs(mask(c), (bx[1] + bx[3]) // 2)), default=0)
        d["shoes"].append({"len_px": int(bx[2] - bx[0]), "len_m": round(m_(bx[2] - bx[0]), 4),
                           "run_px": int(best), "run_m": round(m_(best), 4),
                           "height_px": int(bx[3] - bx[1]), "height_m": round(m_(bx[3] - bx[1]), 4),
                           "ankle_row": int(bx[1]), "sole_row": int(bx[3]) - 1})
    d["screen_px"] = {"height": round(m_(H) * SCREEN_PX_PM), "width": round(m_(W) * SCREEN_PX_PM),
                      "hat_brim": round(m_(hw) * SCREEN_PX_PM)}
    M[key] = d
    return c, d

idle, di = measure("idle", "idle")
crouch, dc = measure("crouch", "crouch")
cand, dk = measure("crouch_cand", "crouch_candidate")
guard, dg = measure("guard", "guard_entry")

# BOX contact is drawn at its OWN density (DRAWING_FIGURE 1202 px = 1.542 m)
boxa = load("box_active"); bm = mask(boxa); bb = bbox(bm)
bcrop = boxa[bb[1]:bb[3], bb[0]:bb[2]]
bhw, bhx0, bhx1, bhy = hat_brim(bcrop)
M["box_active"] = {
    "file": IMG["box_active"].replace("godot/", ""),
    "canvas": [int(boxa.shape[1]), int(boxa.shape[0])],
    "body_px": [int(bb[2] - bb[0]), int(bb[3] - bb[1])],
    "drawn_px_per_m": round(BOX_PX_PM, 2),
    "scale_on_screen": round(BOX_PX_PM and PX_PM / BOX_PX_PM, 4),
    "body_m": [round((bb[2] - bb[0]) / BOX_PX_PM, 4), round((bb[3] - bb[1]) / BOX_PX_PM, 4)],
    "hat_brim_px": int(bhw), "hat_brim_m": round(bhw / BOX_PX_PM, 4),
    "screen_px": {"height": round((bb[3] - bb[1]) / BOX_PX_PM * SCREEN_PX_PM),
                  "width": round((bb[2] - bb[0]) / BOX_PX_PM * SCREEN_PX_PM),
                  "hat_brim": round(bhw / BOX_PX_PM * SCREEN_PX_PM)},
}

d = {
    "px_per_metre_drawing": round(PX_PM, 4),
    "screen_px_per_metre_720p_neutral_dolly": round(SCREEN_PX_PM, 2),
    "camera": {"fov_deg": 30.0, "distance_m": 6.45, "height_m": 1.33, "dolly_max_m": 9.6},
    "box_drawn_px_per_metre": round(BOX_PX_PM, 2),
    "drawings": M,
}

# ------------------------------------------------------------------ the shear proof (Job 2)
src = load("crouch"); cand_full = load("crouch_cand")
ms = mask(src); mc = mask(cand_full)
rows = []
for y in range(300, 401):
    a = runs(ms, y)[-1] if runs(ms, y) else None
    b = runs(mc, y)[-1] if runs(mc, y) else None
    if a and b:
        rows.append({"y": y, "dl": b[0] - a[0], "dr": b[1] - a[1]})
dx = {r["y"]: r["dl"] for r in rows}
ys = sorted(dx)
start = next(y for y in ys if dx[y] != 0)
end = max(y for y in ys if dx[y] != dx[ys[-1]])
step = max(((ys[i], dx[ys[i]] - dx[ys[i - 1]]) for i in range(1, len(ys))), key=lambda t: abs(t[1]))
d["candidate_shear"] = {
    "front_boot_final_dx": dx[ys[-1]],
    "ramp_start_row": start, "ramp_end_row": end, "ramp_rows": end - start + 1,
    "max_row_to_row_step_px": abs(step[1]), "at_row": step[0],
    "dx_at_boot_top_row_340": dx.get(340),
    "dx_at_row_345": dx.get(345),
    "boot_lean_px_from_340": abs(dx[ys[-1]] - dx.get(340, dx[ys[-1]])),
    "boot_rows_inside_ramp": sum(1 for y in range(340, 368)),
    "sole_rows_rigid_from": end + 1,
}
# ------------------------------------------------------------------ the correction (Job 1/3)
def ratio(a, b):
    return round(a / b, 3) if b else None
def side_on(meta):
    """The widest SINGLE-ROW run of any shoe: the boot's own length on its side-on foot.

    A bbox is not usable on the idle — the mic cable lies on the sand beside the left shoe and
    merges with it, so the bbox reads 0.354 m for a Wallabee. The widest row run inside the
    same blob is the shoe itself.
    """
    return max(x["run_m"] for x in meta["shoes"])
idle_hat = M["idle"]["hat_brim_m"]; idle_shoe = side_on(M["idle"])
c_hat = M["crouch"]["hat_brim_m"]; c_shoe = side_on(M["crouch"])
s_hat = M["guard_entry"]["hat_brim_m"]; s_shoe = side_on(M["guard_entry"])
d["correction"] = {
    "method": "the scale factor that reproduces the idle's own head and shoe on the C drawing",
    "idle_hat_m": idle_hat, "crouch_hat_m": c_hat, "factor_from_hat": ratio(idle_hat, c_hat),
    "idle_shoe_m": idle_shoe, "crouch_shoe_m": c_shoe, "factor_from_shoe": ratio(idle_shoe, c_shoe),
    "recommended_factor": 0.75,
    "crouch_at_0_75": {"height_m": round(M["crouch"]["body_m"][1] * 0.75, 3),
                       "width_m": round(M["crouch"]["body_m"][0] * 0.75, 3),
                       "hat_m": round(c_hat * 0.75, 3),
                       "shoe_m": round(c_shoe * 0.75, 3),
                       "screen_height_px": round(M["crouch"]["body_m"][1] * 0.75 * SCREEN_PX_PM),
                       "screen_width_px": round(M["crouch"]["body_m"][0] * 0.75 * SCREEN_PX_PM)},
    "guard_entry_vs_idle": {"hat": ratio(s_hat, idle_hat), "shoe": ratio(s_shoe, idle_shoe)},
}

with open(f"{OUT}/measure.json", "w") as f:
    json.dump(d, f, indent=2)

# ------------------------------------------------------------------ sheets
BG = (22, 24, 30)
INK = (238, 238, 240)
DIM = (150, 158, 170)
ACC = (255, 196, 60)
RED = (255, 96, 96)
GRN = (120, 220, 140)

def ground_grid(dr, x0, x1, ground, step_m=0.25, top=20):
    y = ground; i = 0
    while y > top:
        dr.line([(x0, y), (x1, y)], fill=(58, 66, 58) if i % 2 else (86, 96, 84))
        dr.text((x0 + 2, y - 13), f"{i*0.25:.2f}", fill=DIM)
        y -= PX_PM * step_m; i += 1

def sheet_same_density():
    items = [(idle, "IDLE  idle_01.png", di), (crouch, "CURRENT C  07_crouch_full.png", dc),
             (guard, "GUARD ENTRY  01_df.png", dg)]
    W = sum(i[0].shape[1] for i in items) + 90 * len(items) + 60
    H = max(i[0].shape[0] for i in items) + 190
    im = Image.new("RGB", (W, H), BG); dr = ImageDraw.Draw(im)
    ground = H - 96
    x = 50
    for arr, label, meta in items:
        p = Image.fromarray(arr); im.paste(p, (x, ground - arr.shape[0]), p)
        dr.line([(x - 8, ground), (x + arr.shape[1] + 8, ground)], fill=RED, width=2)
        dr.text((x, ground + 8), label, fill=INK)
        dr.text((x, ground + 24), f"body {meta['body_m'][0]:.3f} x {meta['body_m'][1]:.3f} m", fill=DIM)
        dr.text((x, ground + 40), f"hat brim {meta['hat_brim_m']:.3f} m", fill=ACC)
        dr.text((x, ground + 56), f"shoulder {meta['shoulder_m']:.3f} m" if meta['shoulder_m'] else "", fill=DIM)
        # hat-brim marker
        hy = ground - arr.shape[0] + meta["hat_brim_row"]
        dr.line([(x + meta["hat_brim_x"][0], hy), (x + meta["hat_brim_x"][1], hy)], fill=ACC, width=2)
        x += arr.shape[1] + 90
    ground_grid(dr, 20, W - 20, ground)
    im.save(f"{OUT}/01_same_density.png")

def sheet_match_scale():
    """What the player sees in a 1280x720 frame at the neutral 6.45 m dolly."""
    W, H = 1280, 720
    im = Image.new("RGB", (W, H), BG); dr = ImageDraw.Draw(im)
    ground = 637
    dr.rectangle([0, 54, W, 148], outline=(70, 60, 40))
    dr.text((8, 40), "HUD / round pips + LED VU band (Arena3D: nothing may cross row 148)", fill=(150, 130, 90))
    dr.line([(0, ground), (W, ground)], fill=(120, 100, 70), width=1)
    f = SCREEN_PX_PM / PX_PM
    x = 40
    for arr, label, meta, s in [(idle, "IDLE", di, 1.0), (crouch, "CURRENT C", dc, 1.0),
                                (crouch, "C at tune C:0.80", dc, 0.80), (guard, "GUARD", dg, 1.0)]:
        w = max(1, int(round(arr.shape[1] * f * s))); h = max(1, int(round(arr.shape[0] * f * s)))
        p = Image.fromarray(arr).resize((w, h), Image.LANCZOS)
        im.paste(p, (x, ground - h), p)
        hh = meta["body_m"][1] * s * SCREEN_PX_PM
        dr.text((x, ground + 10), label, fill=INK)
        dr.text((x, ground + 26), f"{hh:.0f} px tall", fill=DIM)
        dr.text((x, ground + 42), f"{meta['body_m'][0]*s*SCREEN_PX_PM:.0f} px wide", fill=DIM)
        dr.text((x, ground + 58), f"hat {meta['hat_brim_m']*s*SCREEN_PX_PM:.0f} px", fill=ACC)
        x += w + 40
    dr.text((8, H - 12), "1280x720, fov 30 deg, dolly 6.45 m -> 208.30 screen px per metre. "
                         "Figures resampled for display only.", fill=DIM)
    im.save(f"{OUT}/02_match_720p.png")

def sheet_zoom(kind, regions, z=3):
    panels = []
    for name, arr, (x0, y0, x1, y1) in regions:
        c = arr[y0:y1, x0:x1]
        big = Image.fromarray(c).resize((c.shape[1] * z, c.shape[0] * z), Image.NEAREST)
        bg = Image.new("RGBA", big.size, (40, 44, 52, 255)); bg.alpha_composite(big)
        dr = ImageDraw.Draw(bg)
        for gx in range(0, c.shape[1], 10):
            X = gx * z
            dr.line([(X, 0), (X, bg.size[1])], fill=(255, 255, 255, 40) if gx % 50 else (255, 220, 80, 150))
            if gx % 50 == 0: dr.text((X + 2, 2), str(x0 + gx), fill=(255, 230, 120))
        for gy in range(0, c.shape[0], 10):
            Y = gy * z
            dr.line([(0, Y), (bg.size[0], Y)], fill=(255, 255, 255, 40) if gy % 50 else (255, 220, 80, 150))
            if gy % 50 == 0: dr.text((2, Y + 1), str(y0 + gy), fill=(255, 230, 120))
        dr.text((6, bg.size[1] - 16), name, fill=INK)
        panels.append(bg)
    W = sum(p.size[0] for p in panels) + 20 * (len(panels) - 1)
    H = max(p.size[1] for p in panels)
    out = Image.new("RGBA", (W, H), BG)
    x = 0
    for p in panels:
        out.alpha_composite(p, (x, 0)); x += p.size[0] + 20
    out.convert("RGB").save(f"{OUT}/{kind}")

def sheet_shear():
    """Job 2: why the tighter-C candidate's feet read as wavy.

    Two aligned views plus the measured per-row displacement of the front boot:
      * SOURCE rows 270..390, the shipped drawing;
      * CANDIDATE, the same rows, cropped 48 px right so the boots start in the same place;
      * the dx curve — a RIGID boot move would be one flat line at -48 for every boot row.
        The measured curve leaves the boot's own top (row 340) at -24 and reaches -48 only
        at row 367, so the boot is sheared by 24 px across its own 50 rows.
    """
    sx0, sy0, sx1, sy1 = 250, 270, 480, 390
    z = 3
    a = Image.fromarray(crouch[sy0:sy1, sx0:sx1]).resize(((sx1 - sx0) * z, (sy1 - sy0) * z), Image.NEAREST)
    b_raw = cand_full[sy0:sy1, sx0 - 48:sx1 - 48]
    b = Image.fromarray(b_raw).resize(((sx1 - sx0) * z, (sy1 - sy0) * z), Image.NEAREST)
    plot_w = 420
    out = Image.new("RGB", (a.size[0] * 2 + plot_w + 70, a.size[1] + 60), BG)
    dr = ImageDraw.Draw(out)
    out.paste(a, (10, 40)); out.paste(b, (a.size[0] + 30, 40))
    dr.text((10, 20), "SOURCE (shipped 07_crouch_full.png)", fill=INK)
    dr.text((a.size[0] + 30, 20), "CANDIDATE, cropped 48 px right so the boots line up", fill=INK)
    for ox in (10, a.size[0] + 30):
        for row, col in ((314, (60, 140, 255)), (340, ACC), (366, RED)):
            yy = 40 + (row - sy0) * z
            dr.line([(ox + 4, yy), (ox + a.size[0] - 4, yy)], fill=col, width=1)
    dr.text((14, 44), "ramp start 314", fill=(60, 140, 255))
    dr.text((14, 44 + 26 * z), "boot top 340", fill=ACC)
    dr.text((14, 44 + 52 * z), "ramp end 366", fill=RED)
    px0 = a.size[0] * 2 + 60
    dr.text((px0, 20), "front boot dx per row", fill=INK)
    top, bot = 40, 40 + a.size[1] - 40
    dr.line([(px0 + 70, top), (px0 + 70, bot)], fill=DIM)
    dr.line([(px0 + 70, bot), (px0 + plot_w - 10, bot)], fill=DIM)
    for v in (0, -12, -24, -36, -48):
        X = px0 + 70 + (-v) / 48 * (plot_w - 100)
        dr.line([(X, bot), (X, top)], fill=(60, 66, 60))
        dr.text((X - 8, bot + 6), str(v), fill=DIM)
    # the rigid reference: one flat line at -48
    Xr = px0 + 70 + 1.0 * (plot_w - 100)
    dr.line([(Xr, top), (Xr, bot)], fill=(0, 255, 120))
    dr.text((Xr + 4, top + 4), "rigid move would be flat here", fill=(0, 255, 120))
    for y in range(sy0, sy1 + 1):
        if y not in dx: continue
        Y = top + (y - sy0) / (sy1 - sy0) * (bot - top)
        X = px0 + 70 + (-dx[y]) / 48 * (plot_w - 100)
        dr.ellipse([X - 2, Y - 2, X + 2, Y + 2], fill=ACC)
    for row, lab, col in ((314, "ramp start 314", (60, 140, 255)), (340, "boot top 340", ACC),
                          (366, "ramp end 366", RED)):
        Y = top + (row - sy0) / (sy1 - sy0) * (bot - top)
        dr.line([(px0 + 50, Y), (px0 + plot_w - 10, Y)], fill=col)
        dr.text((px0 + 2, Y - 6), lab, fill=col)
    out.save(f"{OUT}/05_candidate_shear.png")


def sheet_annotated_crouch():
    """Job 3: annotate the EXISTING C frame with the proposed changes."""
    pad = 120
    im = Image.new("RGB", (crouch.shape[1] + pad * 2, crouch.shape[0] + pad), BG)
    p = Image.fromarray(crouch); im.paste(p, (pad // 2, pad // 2), p)
    dr = ImageDraw.Draw(im)
    ox, oy = pad // 2, pad // 2
    # stance bracket at the sole
    sole = oy + 399
    x_l = ox + 57; x_r = ox + 562
    dr.line([(x_l, sole + 14), (x_r, sole + 14)], fill=RED, width=2)
    dr.line([(x_l, sole + 8), (x_l, sole + 20)], fill=RED, width=2)
    dr.line([(x_r, sole + 8), (x_r, sole + 20)], fill=RED, width=2)
    dr.text((x_l, sole + 20), f"stance 1.596 m -> target <= 1.15 m", fill=RED)
    # hat brim
    hy = oy + dc["hat_brim_row"]
    hx0 = ox + dc["hat_brim_x"][0]; hx1 = ox + dc["hat_brim_x"][1]
    dr.line([(hx0, hy), (hx1, hy)], fill=ACC, width=2)
    dr.line([(hx1 + 4, hy), (hx1 + 60, hy)], fill=ACC, width=1)
    dr.text((hx1 + 64, hy - 14), "hat brim 0.382 m", fill=ACC)
    dr.text((hx1 + 64, hy), "idle/guard = 0.284/0.307 m", fill=ACC)
    dr.text((hx1 + 64, hy + 14), "target <= 0.30 m", fill=ACC)
    # sole line + ankle note
    dr.line([(ox, sole), (ox + crouch.shape[1], sole)], fill=(120, 220, 140), width=1)
    dr.text((ox, sole - 34), "sole row 400/411 (SOLE 402/411) - keep", fill=(120, 220, 140))
    # front boot ankle
    ax = ox + 338; ay = oy + 345
    dr.ellipse([ax - 6, ay - 6, ax + 6, ay + 6], outline=ACC, width=2)
    dr.text((ax + 10, ay - 30), "ankle must sit over the heel third;", fill=ACC)
    dr.text((ax + 10, ay - 16), "no shear across the boot", fill=ACC)
    dr.text((pad // 2, 8), "07_crouch_full.png as it ships - proposed changes annotated, nothing replaced", fill=INK)
    im.save(f"{OUT}/08_annotated_crouch.png")

def sheet_correction():
    """Idle as the reference, then C at its shipped size and at the two tuner values."""
    W, H = 1280, 620
    im = Image.new("RGB", (W, H), BG); dr = ImageDraw.Draw(im)
    ground = 540
    f = SCREEN_PX_PM / PX_PM
    x = 60
    for arr, meta, s, label in [(idle, di, 1.0, "IDLE (reference)"),
                                (crouch, dc, 1.00, "C shipped 1.00"),
                                (crouch, dc, 0.80, "C tune 0.80"),
                                (crouch, dc, 0.75, "C at 0.75")]:
        w = int(round(arr.shape[1] * f * s)); h = int(round(arr.shape[0] * f * s))
        p = Image.fromarray(arr).resize((w, h), Image.LANCZOS)
        im.paste(p, (x, ground - h), p)
        # idle head-height reference band: the hat's own top and brim row on the idle
        if label.startswith("IDLE"):
            hat_h_px = meta["body_m"][1] * SCREEN_PX_PM - meta["hat_brim_row"] * f
            dr.line([(x - 30, ground - int(hat_h_px)), (W - 20, ground - int(hat_h_px))],
                    fill=(255, 196, 60), width=1)
            dr.text((8, ground - int(hat_h_px) - 12), "idle hat brim row (reference)", fill=ACC)
        dr.text((x, ground + 10), label, fill=INK)
        dr.text((x, ground + 26), f"hat {meta['hat_brim_m']*s*SCREEN_PX_PM:.0f} px", fill=ACC)
        dr.text((x, ground + 42), f"body {meta['body_m'][0]*s*SCREEN_PX_PM:.0f} x "
                                  f"{meta['body_m'][1]*s*SCREEN_PX_PM:.0f} px", fill=DIM)
        x += w + 40
    dr.line([(0, ground), (W, ground)], fill=(120, 100, 70))
    dr.text((8, H - 20), "1280x720 @ 208.30 px/m. The hat brim is the rigid landmark: "
                         "idle 59 px. C at 0.75 brings it to 57 px.", fill=DIM)
    im.save(f"{OUT}/07_correction.png")


sheet_same_density()
sheet_match_scale()
sheet_zoom("03_head_zoom.png", [("idle", idle, (20, 0, 200, 140)),
                                ("crouch", crouch, (120, 0, 340, 160)),
                                ("guard", guard, (80, 0, 270, 160))])
sheet_zoom("04_feet_zoom.png", [("idle", idle, (30, 400, 242, 488)),
                                ("crouch", crouch, (40, 280, 505, 390)),
                                ("guard", guard, (0, 395, 393, 478))])
sheet_shear()
sheet_correction()
sheet_annotated_crouch()

print(json.dumps(d, indent=2)[:2600])
print("\nwrote", OUT)

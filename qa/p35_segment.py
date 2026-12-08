"""PART XXXV Worker C — material segmentation used for the illustration audit.

Masks are colour rules on the drawing's own pixels (alpha > 0.22). Every rule was checked
against a rendered overlay (qa/p35-art/seg_*.png) before any number was trusted.
"""
import numpy as np

def channels(a):
    r = a[:, :, 0].astype(int); g = a[:, :, 1].astype(int); b = a[:, :, 2].astype(int)
    return r, g, b

def hat(a):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    dark = (np.maximum(np.maximum(r, g), b) < 95)
    return v & dark

def jacket(a):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    # maroon: red dominant, and BLUE above GREEN (skin has green above blue)
    return v & (r > 70) & (r < 205) & (r > g + 30) & (b > g) & (b > 30)

def skin(a):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    # orange flesh: strong red, green above blue by a wide margin, and bright
    return v & (r > 150) & (g > b + 35) & (r > g + 55) & (b < 140)

def trousers(a):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    mx = np.maximum(np.maximum(r, g), b); mn = np.minimum(np.minimum(r, g), b)
    return v & (mx < 145) & (mx - mn < 45) & (b >= r - 10) & (g >= r - 14)

def shoes(a, y0, y1):
    r, g, b = channels(a)
    v = a[:, :, 3] > 56
    band = np.zeros_like(v); band[y0:y1, :] = True
    return v & band & (r > 150) & (g > 90) & (g < 190) & (b < 130) & (r > g + 45)

def bbox(m):
    ys, xs = np.nonzero(m)
    if len(ys) == 0: return None
    return (int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1)

def widest_row(m, y0, y1):
    best = (None, 0)
    for y in range(y0, y1):
        xs = np.nonzero(m[y])[0]
        if len(xs) == 0: continue
        w = int(xs.max() - xs.min() + 1)
        if w > best[1]: best = (y, w)
    return best

def label(m):
    """Two-pass connected components (4-connected) on a boolean mask. Returns (lab, n)."""
    h, w = m.shape
    lab = np.zeros((h, w), np.int32)
    parent = [0]
    def find(x):
        while parent[x] != x:
            parent[x] = parent[parent[x]]; x = parent[x]
        return x
    def union(a, b):
        ra, rb = find(a), find(b)
        if ra != rb: parent[max(ra, rb)] = min(ra, rb)
    nxt = 1
    for y in range(h):
        for x in range(w):
            if not m[y, x]: continue
            up = lab[y-1, x] if y > 0 else 0
            lf = lab[y, x-1] if x > 0 else 0
            if up and lf:
                lab[y, x] = min(up, lf); union(up, lf)
            elif up or lf:
                lab[y, x] = up or lf
            else:
                lab[y, x] = nxt; parent.append(nxt); nxt += 1
    for y in range(h):
        for x in range(w):
            if lab[y, x]: lab[y, x] = find(lab[y, x])
    return lab, nxt

def blobs(m, min_area=150):
    lab, n = label(m)
    out = []
    for i in range(1, n):
        ys, xs = np.nonzero(lab == i)
        if len(ys) < min_area: continue
        out.append({"area": int(len(ys)), "bbox": (int(xs.min()), int(ys.min()), int(xs.max())+1, int(ys.max())+1),
                    "cx": float(xs.mean()), "cy": float(ys.mean())})
    out.sort(key=lambda b: b["bbox"][1])
    return out

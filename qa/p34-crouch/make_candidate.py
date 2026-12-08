#!/usr/bin/env python3
"""PART XXXIV (Agent 3) — one tighter crouch candidate for Feedback, from 07_crouch_full.png.

WHY
    The shipped crouch drawing is a wide side-lunge: at the match's locked 316.4721 px/m it is
    1.596 m wide against the idle's 0.765 m (2.09x) and 1.232 m tall (0.80x). px/m and the sole
    row were already measured equal last pass, so nothing is mis-scaled — the DRAwING's stance is
    simply thrown wide. This script narrows the stance and touches nothing else.

WHAT THE TRANSFORM IS (exactly)
    A per-row RIGID TRANSLATION of each leg silhouette, ramped in y, plus the cable's ground loop
    travelling with the rear foot. No resampling, no rotation, no mirroring, no repaint: every
    moved pixel is the identical RGBA value, only at a new x in its own row.

        y <= HIP_Y (310)            shift = 0                        (torso, head, hat, arm,
                                                                      mic and cable top: identical
                                                                      pixel for pixel)
        HIP_Y < y < ANKLE_Y (370)   t = smoothstep((y - HIP_Y)/60)    (the shin absorbs the shear)
        y >= ANKLE_Y                t = 1                            (the foot and the sole move as
                                                                      a rigid block, so the shoe is
                                                                      never skewed and the sole row
                                                                      does not move)

        rear  side: runs at or left of the rear leg   dx = +REAR_IN  * t
        front side: the front leg run                 dx = -FRONT_IN * t

    Runs thinner than THIN_PX (the mic cable's strokes) to the left of the rear leg travel with the
    rear foot, so the cord's ground loop stays beside the shoe instead of being left behind. The
    cable is one continuous stroke before and after: the displacement is continuous in y.

    Everything is a whole pixel shift, so the output has no resampled edges and the sole contact
    row, the canvas size, the pivot column and the drawing density are unchanged. That is why the
    match seats it on the same row with the same `SOLE` 402/411 entry and the same `NATIVE` 572.

RUN
    /workspace/chats/d924746c0cb94ad7ed05ab41/.venv/bin/python qa/p34-crouch/make_candidate.py
"""
from pathlib import Path

import numpy as np
from PIL import Image

HERE = Path(__file__).resolve().parent
ROOT = HERE.parents[1] / "godot"            # <worktree>/godot
SRC = ROOT / "assets/sprites/feedback/aligned-crisp/07_crouch_full.png"
OUT_DIR = ROOT / "assets/sprites/feedback/crouch-candidate-2026-12-08"
OUT = OUT_DIR / "07_crouch_tight_v1.png"

ALPHA_CUT = 56          # the material's 0.22 scissor (56/255), the same rule the pose probes use
HIP_Y = 310             # below the jacket hem / pelvis; above this row nothing may change
ANKLE_Y = 370           # shift is at full strength from here down, so the shoe moves rigidly
REAR_IN = 58            # px the rear foot comes inboard at the sole
FRONT_IN = 48           # px the front foot comes inboard at the sole
THIN_PX = 20            # a run narrower than this is cable, not leg


def runs_of(row: np.ndarray) -> list[tuple[int, int]]:
    idx = np.nonzero(row)[0]
    if idx.size == 0:
        return []
    out: list[tuple[int, int]] = []
    start = prev = int(idx[0])
    for i in idx[1:]:
        i = int(i)
        if i > prev + 1:
            out.append((start, prev))
            start = i
        prev = i
    out.append((start, prev))
    return out


def smoothstep(u: float) -> float:
    u = min(max(u, 0.0), 1.0)
    return u * u * (3.0 - 2.0 * u)


def shift_for(y: int) -> float:
    """0..1 ramp: 0 at HIP_Y, 1 from ANKLE_Y down."""
    if y <= HIP_Y:
        return 0.0
    return smoothstep((y - HIP_Y) / float(ANKLE_Y - HIP_Y))


def transform(src: Image.Image) -> tuple[Image.Image, dict]:
    a = np.array(src.convert("RGBA"))
    # Move EVERY pixel the drawing owns, antialiased fringe included (`> 0`, not the 0.22
    # measurement scissor): a run classified on the scissor leaves its own soft edge behind as
    # a dashed ghost at the old x. The scissor stays for the measurements only.
    mask = a[:, :, 3] > 0
    out = a.copy()
    height, width = mask.shape
    moved_rows = 0
    moved_px = 0
    rear_shifts: list[float] = []
    front_shifts: list[float] = []
    for y in range(height):
        t = shift_for(y)
        if t <= 0.0:
            continue
        row_runs = runs_of(mask[y])
        if not row_runs:
            continue
        thick = [r for r in row_runs if (r[1] - r[0] + 1) >= THIN_PX]
        if not thick:
            continue
        front = thick[-1]
        rear = thick[0]
        if len(thick) == 1:
            # A single solid mass (the crotch/jacket row): only treat it as two legs once the
            # front leg has its own run. Below ANKLE_Y that never happens, so guard anyway.
            continue
        dx_rear = REAR_IN * t
        dx_front = -FRONT_IN * t
        # EVERY run in the row moves — a detached antialiased sliver is a run of its own, and
        # leaving it behind is exactly the dashed ghost this first attempt produced. Which side a
        # run belongs to is decided by the midpoint of the gap between the two legs, so the cable
        # and any sliver left of the rear shoe travel with the rear foot, and anything right of
        # the front shoe travels with the front foot.
        boundary = (rear[1] + front[0]) * 0.5
        # Two passes: clear every source range in the row FIRST, then stamp every block. Clearing
        # and stamping in one pass lets a later run's clear wipe the earlier run's already-stamped
        # pixels where the two source ranges overlapped — that is exactly how the mic cable's
        # ground loop came back chopped into two arcs.
        pending: list[tuple[int, int, int, np.ndarray]] = []
        for run in row_runs:
            x0, x1 = run
            dx = dx_rear if (run[0] + run[1]) * 0.5 < boundary else dx_front
            dx_int = int(round(dx))
            if dx_int == 0:
                continue
            pending.append((x0, x1, dx_int, a[y, x0:x1 + 1].copy()))
        if not pending:
            continue
        for x0, x1, _dx, _blk in pending:
            out[y, x0:x1 + 1] = 0
        for x0, x1, dx_int, block in pending:
            nx0 = x0 + dx_int
            nx1 = x1 + dx_int
            if nx1 < 0 or nx0 >= width:
                continue
            sx0 = max(0, -nx0)
            sx1 = min(x1 - x0 + 1, width - nx0)
            out[y, nx0 + sx0:nx0 + sx1] = block[sx0:sx1]
            moved_px += int(np.count_nonzero(block[sx0:sx1, 3] > 0))
        moved_rows += 1
        rear_shifts.append(dx_rear)
        front_shifts.append(dx_front)
    stats = {
        "moved_rows": moved_rows,
        "moved_px": moved_px,
        "rear_shift_max": max(rear_shifts) if rear_shifts else 0.0,
        "front_shift_max": min(front_shifts) if front_shifts else 0.0,
    }
    return Image.fromarray(out), stats


def body_box(im: Image.Image) -> tuple[int, int, int, int]:
    m = np.array(im.convert("RGBA"))[:, :, 3] >= ALPHA_CUT
    ys, xs = np.nonzero(m)
    return int(xs.min()), int(ys.min()), int(xs.max()), int(ys.max())


def sole_row(im: Image.Image) -> int:
    return body_box(im)[3]


def stance(im: Image.Image, y: int) -> tuple[int, int, int]:
    """Outer left .. outer right of the SOLID leg masses on one row (thin cable strokes excluded)."""
    m = np.array(im.convert("RGBA"))[:, :, 3] >= ALPHA_CUT
    thick = [r for r in runs_of(m[y]) if (r[1] - r[0] + 1) >= THIN_PX]
    if len(thick) < 2:
        return (0, 0, 0)
    return thick[0][0], thick[-1][1], thick[-1][1] - thick[0][0] + 1


def main() -> None:
    src = Image.open(SRC).convert("RGBA")
    cand, stats = transform(src)
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    cand.save(OUT, optimize=True)

    # ---- verification -------------------------------------------------------------------
    sa = np.array(src)[:, :, 3] >= ALPHA_CUT
    ca = np.array(cand)[:, :, 3] >= ALPHA_CUT
    above = sa[:HIP_Y + 1]
    above_c = ca[:HIP_Y + 1]
    untouched_ok = bool(np.array_equal(np.array(src)[:HIP_Y + 1], np.array(cand)[:HIP_Y + 1]))

    # Interior holes: a row that was one run and becomes three would be a tear in the body.
    tears = 0
    for y in range(HIP_Y, src.height):
        before = runs_of(sa[y])
        after = runs_of(ca[y])
        if len(before) <= 2 and len(after) > len(before) + 1:
            tears += 1

    print(f"source      {SRC.relative_to(ROOT)}  {src.size[0]}x{src.size[1]}")
    print(f"candidate   {OUT.relative_to(ROOT)}  {cand.size[0]}x{cand.size[1]}")
    print(f"px/m        {316.4721:.4f} (unchanged: same canvas, same NATIVE 572)")
    for name, im in (("current", src), ("candidate", cand)):
        x0, y0, x1, y1 = body_box(im)
        w, h = x1 - x0 + 1, y1 - y0 + 1
        sole = sole_row(im)
        s_x0, s_x1, s_w = stance(im, 390)
        print(f"{name:10s} bbox {w}x{h} px  x {x0}..{x1}  alpha-bottom row {sole}  "
              f"= {w / 316.4721:.3f} m wide x {h / 316.4721:.3f} m tall")
        print(f"{'':10s} stance at row 390: x {s_x0}..{s_x1}  {s_w} px = {s_w / 316.4721:.3f} m")
    print(f"moved: {stats['moved_rows']} rows, {stats['moved_px']} opaque px, "
          f"rear +{stats['rear_shift_max']:.1f} px, front {stats['front_shift_max']:.1f} px")
    print(f"rows 0..{HIP_Y} byte-identical: {untouched_ok}")
    print(f"sole row delta: {sole_row(cand) - sole_row(src)} px")
    print(f"rows that gained a new gap (tears): {tears}")


if __name__ == "__main__":
    main()

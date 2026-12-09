#!/usr/bin/env python3
"""PART XXXVII Agent 4 — measure Feedback's exact active match drawings.

Reads the PNGs the 2D match actually binds (Scene `SpriteFrames` for BaseFighter plus the
`Match2DArt.FEEDBACK_ART` overrides and the preloaded K chain), measures each one's alpha
bounds at the material's 0.22 scissor, and writes `godot/qa/p37-art/measurements.json`.

Every number here is an OFFLINE MEASUREMENT of a PNG: nothing is rendered, no engine value is
invented. The scale rules are the shipped ones, read out of `Match2DArt`:

    locked basis     488 px body / 1.542 m      = 316.47 authored px per metre
    K chain frames   1204 px body / 1.542 m     = 780.80 (DRAWING_FIGURE)
    palm/follow     488 px body  / 1.542 m      = 316.47 (DRAWING_FIGURE)
    camera           30 deg fov at 6.45 m       = 208.33 px/m at 720p, 222.22 px/m at 768

Usage:  ../../.venv/bin/python tools/p37_art_measure.py
"""
from __future__ import annotations

import json
import os
import sys

import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
OUT = os.path.join(GODOT, "qa", "p37-art")

ALPHA_CUT = 0.22          # StandardMaterial3D.alpha_scissor_threshold
LEGACY_PX_PER_M = 488.0 / 1.542
CHAIN_PX_PER_M = 1204.0 / 1.542
CHAIN_SMALL_PX_PER_M = 488.0 / 1.542
PX_PER_M_720 = 720.0 / (2.0 * 6.45 * np.tan(np.deg2rad(15.0)))
PX_PER_M_768 = 768.0 / (2.0 * 6.45 * np.tan(np.deg2rad(15.0)))

# role, animation, path, playback, authored px/m rule, note
ACTIVE = [
    ("standing idle", "idle", "assets/sprites/legacy_feedback/night_grade/idle_01.png",
     "loop, 1 drawing, 1 fps (Match2DArt override)", "legacy",
     "the master colour and proportion reference; SOLE 899/1024"),
    ("walk key 1 (contact A)", "walk frame 1", "assets/sprites/legacy_feedback/walk_01_contact_a_df.png",
     "4-key loop at 4.4 fps, frame duration 1.3", "legacy", "owner's approved walk"),
    ("walk key 2 (pass A)", "walk frame 2", "assets/sprites/legacy_feedback/walk_02_pass_a_df.png",
     "4-key loop at 4.4 fps, frame duration 0.75", "legacy", "owner's approved walk"),
    ("walk key 3 (contact B)", "walk frame 3", "assets/sprites/legacy_feedback/walk_03_contact_b_df.png",
     "4-key loop at 4.4 fps, frame duration 1.3", "legacy", "owner's approved walk"),
    ("walk key 4 (pass B)", "walk frame 4", "assets/sprites/legacy_feedback/walk_04_pass_b_df.png",
     "4-key loop at 4.4 fps, frame duration 0.75", "legacy", "owner's approved walk"),
    ("J open slap", "jab", "assets/sprites/feedback/selected-frames-2026-11-18/03_open-palm-slap_df.png",
     "jab 3/3/7 ticks, one drawing for all three phases", "legacy",
     "attack_anims.jab; scene SpriteFrames"),
    ("K knee lift", "box_chain_0", "assets/sprites/legacy_feedback/night_grade/box_01_knee_lift.png",
     "attack ticks 0-2", "chain", "PITCHER_BOX pivots (424, 1406), figure 1204"),
    ("K knee lift lean 50%", "box_chain_1", "assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean50.png",
     "attack tick 1", "chain", "PITCHER_BOX pivots (424, 1406)"),
    ("K knee lift lean 100%", "box_chain_2", "assets/sprites/legacy_feedback/night_grade/box_01_knee_lift_lean100.png",
     "attack tick 2", "chain", "PITCHER_BOX pivots (424, 1406)"),
    ("K stride out", "box_chain_3", "assets/sprites/legacy_feedback/night_grade/box_02_stride_out.png",
     "attack tick 3", "chain", "PITCHER_BOX pivots (220, 1351)"),
    ("K plant (load hold)", "box_chain_4", "assets/sprites/legacy_feedback/night_grade/box_03_plant.png",
     "attack ticks 5-8", "chain", "PITCHER_BOX pivots (218.5, 1356)"),
    ("K contact (palm)", "box_chain_5", "assets/sprites/legacy_feedback/night_grade/box_04_contact.png",
     "attack ticks 9-12", "chain", "PITCHER_BOX pivots (901, 898), figure 488"),
    ("K follow-through", "box_chain_6", "assets/sprites/legacy_feedback/night_grade/box_05_followthrough.png",
     "attack ticks 13-30", "chain", "PITCHER_BOX pivots (912, 900), figure 488"),
    ("K box_active (wired, but not played)", "box_active",
     "assets/sprites/feedback/box-footoff-ground-2026-11-15/Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png",
     "scene SpriteFrames only: the pitcher chain supersedes it for K", "boxactive",
     "kept in the scene; NOT drawn by the shipped chain (see NOTES)"),
    ("jump (airborne)", "jump", "assets/sprites/feedback/aligned-crisp/10_fire_airborne_full.png",
     "one drawing for the whole 44-tick arc", "legacy", "alpha-bottom seated, not a sole"),
    ("C crouch (original)", "crouch", "assets/sprites/feedback/aligned-crisp/07_crouch_full.png",
     "held while crouching", "legacy", "the drawing PART XXXVII reviews; 572x411 crop"),
    ("guard entry 1", "guard_entry frame 1",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/01_df.png",
     "guard_entry, 8 ticks, 6 fps, no loop", "legacy", "mic-defence sheet"),
    ("guard entry 2", "guard_entry frame 2",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/02_df.png",
     "guard_entry, 8 ticks", "legacy", "mic-defence sheet"),
    ("guard held 1", "block frame 1",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/03.png",
     "block, held, 2 fps", "legacy", "mic-defence sheet"),
    ("guard held 2", "block frame 2",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/04.png",
     "block, held, 2 fps", "legacy", "mic-defence sheet"),
    ("guard recovery 1", "guard_recovery frame 1",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/05_df.png",
     "guard_recovery, 8 ticks, 6 fps, no loop", "legacy", "mic-defence sheet"),
    ("guard recovery 2", "guard_recovery frame 2",
     "assets/sprites/feedback/selected-frames-2026-11-15/mic-defence/06.png",
     "guard_recovery, 8 ticks", "legacy", "mic-defence sheet"),
    ("launch (C recoil)", "launched", "assets/sprites/feedback/aligned/03_c_recoil.png",
     "launch arc, SOLE 741/1024", "legacy", "authored facing -X"),
    ("tumble (inverted C)", "tumble", "assets/sprites/feedback/aligned/04_inverted_c_df.png",
     "air tumble, SOLE 913/1024", "legacy", "authored facing -X"),
    ("knockdown (seated landing)", "knockdown", "assets/sprites/feedback/aligned/17_seated_landing.png",
     "non-lethal knockdown, holds its last frame", "legacy", "SOLE 900/1024"),
    ("KO", "ko", "assets/sprites/legacy_feedback/night_grade/move_hit_knockout.png",
     "K.O. presentation, SOLE 922/1024", "legacy", "graded copy"),
    ("hitstun (gut fold)", "hitstun", "assets/sprites/legacy_feedback/night_grade/move_hit_gut_punch.png",
     "light-hit stun", "legacy", "graded copy"),
    ("heavy recoil", "hit_recoil", "assets/sprites/legacy_feedback/night_grade/move_hit_recoil.png",
     "heavy-hit recoil", "legacy", "graded copy"),
    ("dizzy / guard crush", "hit_dizzy", "assets/sprites/legacy_feedback/night_grade/move_hit_dizzy.png",
     "guard-crush dizzy", "legacy", "graded copy"),
]


def measure(path: str) -> dict:
    full = os.path.join(GODOT, path)
    if not os.path.exists(full):
        raise SystemExit("MISSING active drawing: " + path)
    im = Image.open(full).convert("RGBA")
    a = np.asarray(im, dtype=np.float32)[:, :, 3] / 255.0
    mask = a >= ALPHA_CUT
    rows = np.where(mask.any(axis=1))[0]
    cols = np.where(mask.any(axis=0))[0]
    top, bottom = int(rows[0]), int(rows[-1])
    left, right = int(cols[0]), int(cols[-1])
    h = bottom - top + 1
    widths = mask.sum(axis=1)

    def widest(lo: float, hi: float) -> tuple[int, int]:
        r0 = top + int(round(h * lo))
        r1 = top + int(round(h * hi))
        r1 = min(r1, bottom)
        seg = widths[r0:r1 + 1]
        r = r0 + int(np.argmax(seg))
        xs = np.where(mask[r])[0]
        return int(r), int(xs[-1] - xs[0] + 1) if xs.size else 0

    brim_row, brim_w = widest(0.02, 0.22)
    shoulder_row, shoulder_w = widest(0.22, 0.45)
    waist_row, waist_w = widest(0.45, 0.62)
    shoe_row, shoe_w = widest(0.90, 1.0)
    sole_band = mask[top + int(h * 0.92): bottom + 1]
    sole_cols = np.where(sole_band.any(axis=0))[0]
    stance_w = int(sole_cols[-1] - sole_cols[0] + 1) if sole_cols.size else 0
    return {
        "file": os.path.basename(path),
        "canvas": [int(im.width), int(im.height)],
        "alpha_box": {"x": left, "y": top, "w": int(right - left + 1), "h": h},
        "alpha_bottom_row": bottom,
        "alpha_fill_pct": round(100.0 * float(mask.sum()) / (im.width * im.height), 2),
        "brim": {"row": brim_row, "width_px": brim_w},
        "shoulder": {"row": shoulder_row, "width_px": shoulder_w},
        "waist": {"row": waist_row, "width_px": waist_w},
        "shoe": {"row": shoe_row, "width_px": shoe_w},
        "stance_width_px": stance_w,
    }


def main() -> int:
    os.makedirs(OUT, exist_ok=True)
    out = {"rule": {
        "alpha_cut": ALPHA_CUT,
        "legacy_px_per_m": round(LEGACY_PX_PER_M, 3),
        "chain_px_per_m": round(CHAIN_PX_PER_M, 3),
        "px_per_m_720p": round(PX_PER_M_720, 3),
        "px_per_m_768": round(PX_PER_M_768, 3),
        "locked_basis": "488 px body over 1.542 m (Match2DArt.LOCKED_PX_PER_M)",
    }, "drawings": []}
    for role, anim, path, timing, kind, note in ACTIVE:
        m = measure(path)
        if kind == "chain":
            pxm = CHAIN_PX_PER_M if m["alpha_box"]["h"] > 700 else CHAIN_SMALL_PX_PER_M
        elif kind == "boxactive":
            pxm = 1202.0 / 1.542
        else:
            pxm = LEGACY_PX_PER_M
        m.update({
            "role": role,
            "animation": anim,
            "path": "res://" + path,
            "timing": timing,
            "authored_px_per_m": round(pxm, 3),
            "drawn_height_m": round(m["alpha_box"]["h"] / pxm, 4),
            "on_screen_h_1366x768_px": round(m["alpha_box"]["h"] / pxm * PX_PER_M_768, 1),
            "on_screen_h_720p_px": round(m["alpha_box"]["h"] / pxm * PX_PER_M_720, 1),
            "note": note,
        })
        out["drawings"].append(m)
        print("%-34s %-26s %5dx%-5d body %4dpx  %.3f m  %5.1f px @768" % (
            role, m["file"], m["canvas"][0], m["canvas"][1], m["alpha_box"]["h"],
            m["drawn_height_m"], m["on_screen_h_1366x768_px"]))

    with open(os.path.join(OUT, "measurements.json"), "w") as fh:
        json.dump(out, fh, indent=2)
        fh.write("\n")
    print("\nwrote", os.path.join(OUT, "measurements.json"), "with", len(out["drawings"]), "drawings")
    return 0


if __name__ == "__main__":
    sys.exit(main())

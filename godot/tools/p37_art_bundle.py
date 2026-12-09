#!/usr/bin/env python3
"""PART XXXVII Agent 4 — package Feedback's exact active match art for an outside artist.

Copies the PNGs the 2D match actually binds into `qa/p37-art/bundle/` with their `assets/...`
paths preserved, writes `manifest.json` (dimensions, authored px/m, sole row, pivot/offset,
animation and tick assignment, SHA-256) and zips the whole review pack.

Nothing is resampled, re-encoded or renamed: the bundle bytes are the repository bytes, and the
manifest records the SHA-256 of each so a returned drawing can be checked against the original.

Usage: ../../.venv/bin/python tools/p37_art_bundle.py
"""
from __future__ import annotations

import hashlib
import json
import os
import shutil
import zipfile

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
OUT = os.path.join(GODOT, "qa", "p37-art")
BUNDLE = os.path.join(OUT, "bundle")

# Sole row / pivot / offset facts that live in the GDScript tables, recorded here so the artist
# does not have to read the engine source. `sole` is the fraction the billboard seats on Y=0.
EXTRAS = {
    "idle_01.png": {"sole_table": "899/1024", "offset_px": [0, -388], "scale": 0.25,
                    "pivot_note": "Match2DArt.FEEDBACK_ART idle"},
    "07_crouch_full.png": {"sole_table": "402/411", "offset_px": None, "scale": None,
                           "pivot_note": "alpha-crop of aligned/07_crouch.png, pivot column kept"},
    "10_fire_airborne_full.png": {"sole_table": "487/496", "offset_px": None, "scale": None,
                                  "pivot_note": "airborne: alpha bottom is not a sole"},
    "17_seated_landing.png": {"sole_table": "900/1024", "offset_px": None, "scale": None,
                              "pivot_note": "knockdown, holds its last frame"},
    "move_hit_knockout.png": {"sole_table": "922/1024", "offset_px": [0, -437], "scale": 0.25,
                              "pivot_note": "graded KO copy"},
    "move_hit_gut_punch.png": {"sole_table": "833/1024", "offset_px": [0, -349], "scale": 0.25},
    "move_hit_recoil.png": {"sole_table": "738/1024", "offset_px": [0, -253], "scale": 0.25},
    "move_hit_dizzy.png": {"sole_table": "899/1024", "offset_px": [0, -412], "scale": 0.25},
    "03_c_recoil.png": {"sole_table": "741/1024"},
    "04_inverted_c_df.png": {"sole_table": "913/1024"},
    "walk_01_contact_a_df.png": {"sole_table": "573/620"},
    "walk_02_pass_a_df.png": {"sole_table": "573/620"},
    "walk_03_contact_b_df.png": {"sole_table": "573/620"},
    "walk_04_pass_b_df.png": {"sole_table": "573/620"},
    "01_df.png": {"sole_table": "491/512"},
    "02_df.png": {"sole_table": "491/512"},
    "03.png": {"sole_table": "492/512"},
    "04.png": {"sole_table": "492/512"},
    "05_df.png": {"sole_table": "491/512"},
    "06.png": {"sole_table": "491/512"},
    "03_open-palm-slap_df.png": {"sole_table": "512/512"},
    "box_01_knee_lift.png": {"sole_table": "pivot (424, 1406)", "pivot_px": [424, 1406],
                             "figure_px": 1204},
    "box_01_knee_lift_lean50.png": {"sole_table": "pivot (424, 1406)", "pivot_px": [424, 1406],
                                    "figure_px": 1204},
    "box_01_knee_lift_lean100.png": {"sole_table": "pivot (424, 1406)", "pivot_px": [424, 1406],
                                     "figure_px": 1204},
    "box_02_stride_out.png": {"sole_table": "pivot (220, 1351)", "pivot_px": [220, 1351],
                              "figure_px": 1204},
    "box_03_plant.png": {"sole_table": "pivot (218.5, 1356)", "pivot_px": [218.5, 1356],
                         "figure_px": 1204},
    "box_04_contact.png": {"sole_table": "pivot (901, 898)", "pivot_px": [901, 898],
                           "figure_px": 488},
    "box_05_followthrough.png": {"sole_table": "pivot (912, 900)", "pivot_px": [912, 900],
                                 "figure_px": 488},
    "Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png": {
        "sole_table": "pivot (479, 1406) via ANIM_OFFSET (479, -638), scale 0.1013",
        "pivot_px": [479, 1406], "figure_px": 1202},
}


def sha256(path: str) -> str:
    h = hashlib.sha256()
    with open(path, "rb") as fh:
        for chunk in iter(lambda: fh.read(1 << 20), b""):
            h.update(chunk)
    return h.hexdigest()


def main() -> int:
    with open(os.path.join(OUT, "measurements.json")) as fh:
        meas = json.load(fh)
    if os.path.isdir(BUNDLE):
        shutil.rmtree(BUNDLE)
    entries = []
    for d in meas["drawings"]:
        rel = d["path"].replace("res://", "")
        src = os.path.join(GODOT, rel)
        dst = os.path.join(BUNDLE, rel)
        os.makedirs(os.path.dirname(dst), exist_ok=True)
        shutil.copy2(src, dst)
        extra = EXTRAS.get(d["file"], {})
        entries.append({
            "role": d["role"],
            "animation": d["animation"],
            "timing": d["timing"],
            "path_in_bundle": rel,
            "res_path": d["path"],
            "canvas_px": d["canvas"],
            "alpha_box": d["alpha_box"],
            "alpha_bottom_row": d["alpha_bottom_row"],
            "authored_px_per_m": d["authored_px_per_m"],
            "drawn_height_m": d["drawn_height_m"],
            "on_screen_height_px_1366x768": d["on_screen_h_1366x768_px"],
            "sole_or_pivot": extra.get("sole_table", "measured alpha bottom"),
            "pivot_px": extra.get("pivot_px"),
            "figure_px": extra.get("figure_px"),
            "offset_px": extra.get("offset_px"),
            "scale": extra.get("scale"),
            "note": d["note"],
            "sha256": sha256(src),
        })
    manifest = {
        "fighter": "feedback",
        "build": "preview/sprite-test at 66f2d0f (PART XXXVI) + PART XXXVII review pass",
        "camera": {"fov_deg": 30, "distance_m": 6.45, "px_per_m_720p": 208.33,
                   "px_per_m_768": 222.22},
        "scale_rule": "one locked basis: 488 px body over 1.542 m = 316.47 authored px/m; "
                      "K chain frames use their own 1204 px figure over 1.542 m = 780.8 px/m",
        "not_a_2d_drawing": [
            "L!ckshot (P2) is a 3D skinned model in the shipped build; this bundle is Feedback only.",
            "The 3D Feedback body (FighterModel3D) is not part of the 2D match art and is not "
            "included: `&fighter=2d` is the illustrated path these PNGs belong to.",
        ],
        "drawings": entries,
    }
    with open(os.path.join(BUNDLE, "manifest.json"), "w") as fh:
        json.dump(manifest, fh, indent=2)
        fh.write("\n")
    shutil.copy2(os.path.join(OUT, "contact_sheet.png"), os.path.join(BUNDLE, "contact_sheet.png"))
    for name in ("C_REDRAW_BRIEF.md", "KNOCKDOWN_BRIEF.md", "REDRAW_BRIEF.md"):
        src = os.path.join(OUT, name)
        if os.path.exists(src):
            shutil.copy2(src, os.path.join(BUNDLE, name))
    with open(os.path.join(BUNDLE, "README.txt"), "w") as fh:
        fh.write(
            "SOUND CLASH BRAWL - Feedback active match art, PART XXXVII (2026-12-09)\n\n"
            "Every PNG here is the exact file the 2D match binds, copied byte for byte from\n"
            "the repository. `manifest.json` records each drawing's path, canvas, authored\n"
            "pixels per metre, sole row or pivot, animation and tick assignment, and SHA-256.\n\n"
            "How the game draws them: one locked scale of 316.47 authored px per metre for the\n"
            "standing basis (488 px body = 1.542 m), and 780.8 px/m for the K chain drawings,\n"
            "which carry their own 1204 px figure. The billboard seats each drawing's measured\n"
            "sole row on the sand, so a returned drawing must keep its sole row and its pivot\n"
            "column or it will float or slide.\n\n"
            "What a returned drawing must keep: the same canvas size and pixel density as the\n"
            "file it replaces, one microphone in the right hand, a continuous cable into the\n"
            "jacket, the charcoal bucket hat with the eyes under the brim, one gold tooth, the\n"
            "burgundy jacket with cream piping, dark slate denim, cream/tan Wallabees, and clean\n"
            "transparent edges (the material cuts alpha at 0.22).\n\n"
            "Do not: shift rows, warp soles, stretch anatomy, resize the canvas, or re-grade the\n"
            "jacket (the idle is the approved colour reference).\n")
    zip_path = os.path.join(OUT, "feedback_match_art_bundle_2026-12-09.zip")
    with zipfile.ZipFile(zip_path, "w", zipfile.ZIP_DEFLATED) as z:
        for root, _, files in os.walk(BUNDLE):
            for f in sorted(files):
                full = os.path.join(root, f)
                z.write(full, os.path.relpath(full, BUNDLE))
    print("bundle:", len(entries), "drawings,", "%.1f MB zip" % (os.path.getsize(zip_path) / 1e6))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())

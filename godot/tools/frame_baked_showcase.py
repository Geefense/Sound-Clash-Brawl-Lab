#!/usr/bin/env python3
"""Generate `scripts/sprite_test/BakedFrames.gd` from the bake manifest (PART XI).

`tools/bake_3d_to_2d_sprites.gd` writes the PNGs and `qa/feedback_baked_measure.json` (canvas,
ground row, measured m/px, and per-frame alpha bounds). This tool turns that manifest into the
GDScript preload table `MoveShowcase.gd` uses for `&move=baked`, so:

  * every baked PNG is `preload`ed and therefore cannot be left out of a Web export;
  * the pixel size and the ground anchor are the MEASURED ones, never retyped by hand;
  * the frame order and holds are one table, so the panel and the checks agree.

Run after a bake:  python3 tools/frame_baked_showcase.py
"""

import json
import os

HERE = os.path.dirname(os.path.abspath(__file__))
GODOT = os.path.dirname(HERE)
MANIFEST = os.path.join(GODOT, "qa/feedback_baked_measure.json")
OUT = os.path.join(GODOT, "scripts/sprite_test/BakedFrames.gd")

# Showcase order: locomotion, defence, strikes, reactions, comedy last.
ORDER = [
    "Idle_10",
    "Walking",
    "Walk_Backward",
    "Running",
    "Stylish_Walk",
    "penguin_walk",
    "Block4",
    "Left_Jab_from_Guard",
    "Charged_Upward_Slash",
    "Spartan_Kick",
    "Skill_03",
    "Hit_Reaction",
    "Shot_and_Blown_Back",
    "falling_down",
    "FunnyDancing_01",
]

# Seconds each stepped key is held at 1.00x. Stepped keys, not interpolation: a strike reads in
# three or four pictures, a reaction in four, a dance can breathe.
HOLD = {
    "Idle_10": 0.16,
    "Walking": 0.11,
    "Walk_Backward": 0.12,
    "Running": 0.08,
    "Stylish_Walk": 0.16,
    "penguin_walk": 0.14,
    "Block4": 0.16,
    "Left_Jab_from_Guard": 0.085,
    "Charged_Upward_Slash": 0.11,
    "Spartan_Kick": 0.10,
    "Skill_03": 0.11,
    "Hit_Reaction": 0.10,
    "Shot_and_Blown_Back": 0.12,
    "falling_down": 0.16,
    "FunnyDancing_01": 0.14,
}
DEFAULT_HOLD = 0.12


def main():
    manifest = json.load(open(MANIFEST))
    frames = manifest["frames"]
    by_clip = {}
    for f in frames:
        by_clip.setdefault(f["clip"], []).append(f)
    order = [c for c in ORDER if c in by_clip] + sorted(c for c in by_clip if c not in ORDER)

    rows = []
    keys_per = {}
    for clip in order:
        clip_frames = sorted(by_clip[clip], key=lambda f: f["key"])
        keys_per[clip] = len(clip_frames)
        for f in clip_frames:
            rows.append((clip, f))

    m_per_px = float(manifest["m_per_px"])
    ground = int(manifest["ground_row"])
    w, h = manifest["canvas"]
    canvas_m = (w * m_per_px, h * m_per_px)
    anchor_y = (ground - h * 0.5) * m_per_px

    lines = []
    add = lines.append
    add("extends RefCounted")
    add("## GENERATED FILE — do not edit by hand.")
    add("## `tools/frame_baked_showcase.py` writes this from `qa/feedback_baked_measure.json`, which")
    add("## `tools/bake_3d_to_2d_sprites.gd` writes from the rigged Feedback GLB. Regenerate after a")
    add("## bake so the preload list, the holds and the measured placement always match the PNGs.")
    add("")
    add("const SOURCE := \"feedback_rigged_v2.glb\"")
    add("const FRAME_W := %d" % w)
    add("const FRAME_H := %d" % h)
    add("const FRAME_COUNT := %d" % len(rows))
    add("## Measured: the idle pose's drawn height is 1.542 m, so one texel is this many metres. Every")
    add("## frame shares the canvas and the camera, so this single number places all of them.")
    add("const M_PER_PX := %.9f" % m_per_px)
    add("const GROUND_ROW := %d" % ground)
    add("const CANVAS_M := Vector2(%.9f, %.9f)" % canvas_m)
    add("## Centre column, measured sole row on Y = 0: no frame floats or sinks relative to another.")
    add("const ANCHOR := Vector3(0.0, %.9f, 0.0)" % anchor_y)
    add("")
    add("const FRAMES := [")
    for clip, f in rows:
        add("\t{\"clip\": \"%s\", \"file\": \"%s\", \"key\": %d, \"keys\": %d, \"hold\": %.3f,"
            " \"height_px\": %d, \"sole_row\": %d}," % (
                clip, f["file"], f["key"], keys_per[clip], HOLD.get(clip, DEFAULT_HOLD),
                f["height"], f["sole_row"]))
    add("]")
    add("")
    add("const TEX := {")
    for _clip, f in rows:
        add("\t\"%s\": preload(\"res://assets/sprites/feedback_baked/%s\")," % (f["file"], f["file"]))
    add("}")
    add("")
    add("## The Night-graded twins, produced by `tools/bake_night_fighter_grade.py` with the same")
    add("## parameters the hand-drawn kit uses, so the baked moves sit on the Night stage like it does.")
    add("const TEX_NIGHT := {")
    for _clip, f in rows:
        add("\t\"%s\": preload(\"res://assets/sprites/feedback_baked/night_grade/%s\")," % (f["file"], f["file"]))
    add("}")
    add("")

    with open(OUT, "w") as fh:
        fh.write("\n".join(lines))
    print("baked frames: %d over %d clips -> %s (m/px %.9f, ground row %d)"
          % (len(rows), len(order), os.path.relpath(OUT, GODOT), m_per_px, ground))


if __name__ == "__main__":
    main()

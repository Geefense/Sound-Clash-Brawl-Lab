#!/usr/bin/env python3
"""Inventory + contact sheets for every existing Feedback drawing in the repository.

READ-ONLY ART AUDIT (preview/sprite-test, 2026-12-01).  Nothing here edits, rekeys, resamples or
re-saves a source drawing: every file is opened, measured and only ever *read*.  The only outputs
are the three labelled review sheets, the walk-video study sheet, `inventory.json` and
`inventory.md`.

What it measures, and why each number is trustworthy
----------------------------------------------------
* **px** - the PNG's own canvas, straight from the file header.
* **alpha** - whether the file carries an alpha channel AND whether its four corners are actually
  transparent.  A file can be RGBA with a baked opaque background (that is exactly how
  `Stride pose with two loose mic loops.png` fails), so the corners are tested, not the mode
  string.
* **fig px** - the height of the alpha bounding box, i.e. the drawn figure including any
  illustrated mic cable.  Where the shipped `tools/sprite_stage_check.gd` already declares the
  crown-to-sole height of a drawing (`BOX_FIGURE_PX`, read from that file, not retyped from
  memory), the DECLARED number wins and the row says so: the alpha box of a pitcher frame includes
  the coiled cable looping above the crown, so it is an upper bound, not a standing height.
* **own-scale height** - `fig px x m/px`, where m/px mirrors `_expected_px()` in the shipped
  check: 1024x1536 canvases are the pitcher set (1.542 m / 1204 px), 1264x848 is the pre-contact
  drawing's own set (1.542 m / 433 px), everything else is the 17-pose pack (1.542 m / 488 px).
  The figure is Feedback's 1.542 m standing height, so this column is the drawing's own-scale
  standing height and the delta is how far it sits from 1.542 m.  A crouch, KO or seated landing
  is *supposed* to read short - the note column says which rows those are; a mismatch inside one
  set at one canvas is the real scale error this table is for.

Usage
-----
    python3 godot/qa/feedback_inventory/build_feedback_inventory.py

Requires Pillow (already required by `godot/tools/box_pose_measure.py`).  Exits non-zero if a
scanned image has no classification, so a newly added drawing cannot silently go unreviewed.
"""
from __future__ import annotations

import hashlib
import io
import json
import os
import sys
import zipfile
from datetime import date

from PIL import Image, ImageDraw, ImageFont

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "..", ".."))
OUT = os.path.dirname(os.path.abspath(__file__))

# --------------------------------------------------------------------------------------------
# Sources: the live pipeline copies first (they are what the game plots), art-source after them.
# --------------------------------------------------------------------------------------------
SOURCE_ROOTS = [
    "godot/assets/sprites/feedback",
    "godot/assets/sprites/legacy_feedback",
    "artifacts/sound-clash/art-source/feedback",
]
# Single Feedback drawings that live outside those trees (the 2026-11-13 handoff media).
SOURCE_FILES = [
    "artifacts/sound-clash/art-source/references/Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png",
]
SWAGGER_ZIP = "artifacts/sound-clash/art-source/references/Feedback_Forward_Prepared_Transparent.zip"
IMAGE_EXT = {".png", ".jpg", ".jpeg", ".webp", ".gif"}

# m/px per canvas, mirroring tools/sprite_stage_check.gd _expected_px().
PACK_M_PER_PX = 1.542 / 488.0
PITCHER_M_PER_PX = 1.542 / 1204.0
PRECONTACT_M_PER_PX = 1.542 / 433.0
STANDING_M = 1.542

# Crown-to-sole heights the shipped check already declares for the nine SpriteStageTest entries:
# delivery knee lift, 50 % lean, full lean, stride out, plant, pre-contact, contact, follow, rest.
DECLARED_FIGURE_PX = {
    "legacy_feedback/box_01_knee_lift.png": 1204.0,
    "legacy_feedback/box_01_knee_lift_lean50.png": 1204.0,
    "legacy_feedback/box_01_knee_lift_lean100.png": 1204.0,
    "legacy_feedback/box_02_stride_out.png": 1156.0,
    "legacy_feedback/box_03_plant.png": 1182.0,
    "legacy_feedback/box_03b_precontact.png": 433.0,
    "legacy_feedback/box_04_contact.png": 487.0,
    "legacy_feedback/box_05_followthrough.png": 486.0,
    "legacy_feedback/09_point.png": 500.0,
    "Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png": 1204.0,
}

# --------------------------------------------------------------------------------------------
# Classification.  Keys are "<set>/<filename>"; the set is the path below the scanned root, so a
# drawing is identified the same way whichever root it was found under.
# --------------------------------------------------------------------------------------------
A, B, C, D = "a", "b", "c", "d"

PACKED = "17-pose pack (assets/feedback-transparent-poses)"
PLACEHOLDER = "not readable at sheet size"

# set/filename -> (category, pose label, mic/cord observation, extra note)
DRAWINGS = {}


def _add(set_id, filename, cat, label, mic, note=""):
    DRAWINGS["%s/%s" % (set_id, filename)] = (cat, label, mic, note)


# -- a) walk / swagger / skank cycles ---------------------------------------------------------
for f, lab in (("01_contact_a.png", "walk CONTACT A"),
               ("02_pass_a.png", "walk PASS A"),
               ("03_contact_b.png", "walk CONTACT B"),
               ("04_pass_b.png", "walk PASS B")):
    for s in ("feedback/walk-four-keys/poses", "legacy_feedback"):
        _add(s, f, A, lab, "mic right hand, cord loops to jacket",
             "four-key walk, unapproved movement test")
    _add("legacy_feedback", "walk_" + f, A, lab, "mic right hand, cord loops to jacket",
         "four-key walk, unapproved movement test")
for f, lab in (("01_contact_a.webp", "walk CONTACT A"), ("02_pass_a.webp", "walk PASS A"),
               ("03_contact_b.webp", "walk CONTACT B")):
    _add("chat-movement-transfer-2026-11-13/movement-reference", f, A, lab,
         "mic right hand, cord loops to jacket", "webp copy of the four-key walk")
_add("chat-movement-transfer-2026-11-13/movement-reference", "04_pass_b_rear_arm.png", A,
     "walk PASS B (rear free arm)", "mic right hand, cord loops to jacket",
     "source drawing for the rear-arm PASS B")

for f, lab in (("01_point_swagger.png", "point swagger"),
               ("02_swagger_step.png", "swagger step"),
               ("04_swagger_challenge.png", "swagger challenge"),
               ("06_come_here_swagger.png", "come-here swagger")):
    _add("feedback/imported-poses", f, A, "swagger - " + lab, "mic right hand, cord loops")
    _add("imported-poses", f, A, "swagger - " + lab, "mic right hand, cord loops")
for f, lab in (("03_skank_bounce.png", "skank bounce"), ("05_skank_point.png", "skank point")):
    _add("feedback/imported-poses", f, A, "skank - " + lab, "mic right hand, cord loops")
    _add("imported-poses", f, A, "skank - " + lab, "mic right hand, cord loops")
_add("feedback/aligned", "15_skank.png", A, "skank (pack)", "cord trails to floor edge",
     "standing skank illustration from the 17-pose pack")
for i in range(1, 7):
    _add("feedback/selected-frames-2026-11-15/skank", "%02d.png" % i, A,
         "skank cycle %d/6" % i, "mic right hand, cord loops", "six-key skank cycle")
for f, lab in (("candidates/pass-b-redraw-v1.png", "PASS B redraw v1"),
               ("candidates/pass-b-redraw-v1-salvaged.png", "PASS B redraw v1 (salvaged)"),
               ("candidates/pass-b-redraw-v1-aligned.png", "PASS B redraw v1 (aligned)"),
               ("candidates/pass-b-redraw-v1-aligned-micscale.png",
                "PASS B redraw v1 (mic scale)")):
    _add("walk-four-keys", f, A, lab, "mic right hand, cord loops",
         "rejected/redrawn candidate - not an approved frame")
_add("walk-four-keys", "comparison/pass-b-prepared.png", A, "PASS B prepared splice",
     "mic right hand, cord loops", "comparison splice, keep distinct from the poses/ keys")

# -- b) dodge / sway / guard ------------------------------------------------------------------
_add("feedback/aligned", "08_block.png", B, "guard / block (pack)", "cord trails to floor edge",
     "standing guard illustration from the 17-pose pack")
_add("feedback/aligned", "07_crouch.png", B, "crouch / low guard", "cord trails to floor edge",
     "low posture - legitimately shorter than 1.542 m")
_add("cable-candidates", "08_block-cable-v1.png", B, "guard + jacket-entry cable v1",
     "approved treatment candidate: cord into the jacket", "cable-only candidate, pose unchanged")
for i in range(1, 7):
    _add("feedback/selected-frames-2026-11-15/mic-defence", "%02d.png" % i, B,
         "mic-squeak defence %d/6" % i, "mic in hand, short cord run into the jacket",
         "six-key defence cycle")
_add("feedback/selected-frames-2026-11-18", "02_lean-back-groove.png", B,
     "lean-back groove / sway", "mic right hand, cord loops",
     "processed 512-crop of the 2026-11-18 sheet")

# -- c) hit reactions / knockback / knockdown -------------------------------------------------
for f, lab, note in (
        ("02_knockout.png", "knockout", "KO illustration - legitimately not standing"),
        ("03_c_recoil.png", "C-shape recoil", "launch recoil - legitimately not standing"),
        ("04_inverted_c.png", "inverted C tumble",
         "airborne tumble - legitimately not standing"),
        ("05_dizzy_bogle.png", "dizzy bogle", "dizzy reaction"),
        ("16_gut_punch.png", "gut-punch fold", "body-hit reaction"),
        ("17_seated_landing.png", "seated landing", "landing - legitimately not standing")):
    _add("feedback/aligned", f, C, lab, "cord trails to floor edge", note)
_add("legacy_feedback/night_grade", "16_gut_punch.png", C, "gut-punch fold (night grade)",
     "cord trails to floor edge", "the same drawing with the NIGHT grade baked in")
_add("selected-frames-2026-11-18", "feedback_hit_reaction_leanback.png", C,
     "hit reaction leanback", "mic right hand, cord loops", "original sheet, not re-cropped")

# -- d) idle / taunt / mic-point / other strikes ----------------------------------------------
_add("feedback/aligned", "01_idle.png", D, "idle", "v1 jacket-entry cable approved for idle",
     "proposed working appearance reference")
_add("cable-candidates", "01_idle-jacket-entry-v1.png", D, "idle + jacket-entry cable v1",
     "APPROVED idle cable treatment (preferred over v2)", "cable-only candidate")
_add("cable-candidates", "01_idle-jacket-entry-v2.png", D, "idle + jacket-entry cable v2",
     "more explicit visible route - not preferred", "cable-only candidate")
_add("feedback/aligned", "06_rear_salute.png", D, "rear salute (taunt)",
     "cord trails to floor edge",
     "a front-facing salute was rejected; this is the rear three-quarter one")
_add("feedback/aligned", "09_point.png", D, "mic point / poke", "cord trails to floor edge",
     "the drill's delivered J point/poke")
_add("feedback/aligned", "10_fire_airborne.png", D, "Lightah fire (airborne)",
     "cord trails to floor edge", "airborne fire pose")
_add("feedback/aligned", "11_fire_grounded.png", D, "Lightah fire (grounded)",
     "cord trails to floor edge", "grounded fire pose")
_add("feedback/aligned", "12_backhand_windup.png", D, "BOX windup", "cord trails to floor edge",
     "windup of the shipped (non-knee-lift) BOX chain")
_add("feedback/aligned", "13_box_palm.png", D, "BOX contact", "cord trails to floor edge",
     "palm contact drawing of the shipped BOX chain")
_add("feedback/aligned", "14_followthrough.png", D, "BOX follow-through",
     "cord trails to floor edge", "recovery drawing of the shipped BOX chain")
for f, lab, mic, note in (
        ("12_backhand_windup-cable-v1.png", "BOX windup + cable v1",
         "open-air cut endpoint - superseded", "cable-only candidate"),
        ("12_backhand_windup-cable-v2.png", "BOX windup + cable v2",
         "APPROVED: lead enters the sleeve", "cable-only candidate"),
        ("13_box_palm-cable-v1.png", "BOX contact + cable v1",
         "cable routed on the contact hand", "cable-only candidate"),
        ("14_followthrough-cable-v1.png", "BOX follow-through + cable v1",
         "open-air cut endpoint - superseded", "cable-only candidate"),
        ("14_followthrough-cable-v2.png", "BOX follow-through + cable v2",
         "APPROVED: return around the arm", "cable-only candidate")):
    _add("cable-candidates", f, D, lab, mic, note)
for f, lab in (("box_01_knee_lift_lean50.png", "knee lift, 50 % lean"),
               ("box_01_knee_lift_lean100.png", "knee lift, full lean")):
    _add("legacy_feedback", f, D, "BOX delivery - " + lab,
         "mic right hand, coiled cable above crown", "foot-off-ground BOX family")
_add("references",
     "Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png", D,
     "BOX delivery - knee lift (foot-off contact)",
     "mic right hand, coiled cable above crown",
     "the owner-approved foot-off-ground BOX contact frame, byte-identical to "
     "legacy_feedback/box_01_knee_lift.png, kept in art-source as the source of record")
_add("legacy_feedback", "box_01_knee_lift.png", D,
     "BOX delivery - knee lift (foot-off contact)",
     "mic right hand, coiled cable above crown",
     "the frame SpriteStageTest plots; same blob as the owner-approved foot-off upload")
_add("legacy_feedback", "box_02_stride_out.png", D, "BOX stride out",
     "mic right hand, coiled cable above crown", "foot-off-ground BOX family")
_add("legacy_feedback", "box_03_plant.png", D, "BOX plant",
     "mic right hand, cable loop behind",
     "foot-off-ground BOX family; lead sole still off the sand")
_add("legacy_feedback", "box_03b_precontact.png", D, "BOX pre-contact",
     "mic right hand, cable loop", "authored tick 7; lead sole on the sand")
_add("legacy_feedback", "box_03b_precontact.jpg", D, "BOX pre-contact (uploaded JPEG)",
     "mic right hand, cable loop",
     "the delivered upload: no alpha at all, white background baked in - source of record only")
for f, lab in (
        ("Knee-Lift Pitcher with Coiled Mic Cable.png", "knee lift (coiled cable)"),
        ("Pitcher-inspired stride-out windup pose.png", "stride-out windup"),
        ("Rear-view stride with looping mic cable.png", "rear-view stride, looping cable"),
        ("Rear-view windup sprite with cable wraps.png", "rear-view windup, cable wraps"),
        ("Stride pose with two loose mic loops.png", "stride, two loose cable loops"),
        ("Subtle Lean Knee-Lift Windup.png", "subtle lean knee lift"),
        ("Subtle lean knee-lift sprite.png", "subtle lean knee-lift sprite")):
    _add("box-handoff-2026-11-13", f, D, "BOX handoff - " + lab,
         "mic right hand, cable illustrated per drawing",
         "2026-11-13 owner handoff reference media")
_add("box-handoff-2026-11-13", "Five-pose microphone and slap continuity sheet.png", D,
     "five-pose continuity sheet", "one mic, one cable across five poses",
     "a SHEET of five drawings, not a playable frame")
for f, lab in (("03.png", "Lightah fire 3"), ("04.png", "Lightah fire 4")):
    _add("feedback/selected-frames-2026-11-15/lightah", f, D, lab,
         "mic right hand, cord loops", "Lightah cycle, two surviving keys")
for i in range(1, 7):
    _add("feedback/selected-frames-2026-11-15/sparta-kick", "%02d.png" % i, D,
         "Sparta stomach kick %d/6" % i, "mic right hand, cord loops", "six-key kick cycle")
_add("feedback/selected-frames-2026-11-18", "01_double-palm-shove.png", D, "double-palm shove",
     "mic right hand, cord loops", "processed 512-crop of the 2026-11-18 sheet")
_add("feedback/selected-frames-2026-11-18", "03_open-palm-slap.png", D, "open-palm slap",
     "mic right hand, cord loops", "processed 512-crop of the 2026-11-18 sheet")
_add("feedback/selected-frames-2026-11-18", "04_clarks-kick.png", D, "Clarks kick",
     "mic right hand, cord loops", "processed 512-crop of the 2026-11-18 sheet")
_add("feedback/selected-frames-2026-11-18", "05_sky-fist.png", D, "sky fist",
     "mic right hand, cord loops", "processed 512-crop of the 2026-11-18 sheet")
_add("feedback/selected-frames-2026-11-18", "06_hand-reach.png", D, "hand reach",
     "mic right hand, cord loops", "processed 512-crop of the 2026-11-18 sheet")
for f, lab, note in (
        ("feedback_palm_push_approved.png", "palm push (owner-approved)",
         "the drawing the processed palm-push 512-crop derives from"),
        ("feedback_extended_shove.png", "extended shove", ""),
        ("feedback_open_hand_strike.png", "open-hand strike", ""),
        ("feedback_front_kick.png", "front kick", ""),
        ("feedback_high_uppercut_anti_air.png", "high uppercut / anti-air", "")):
    _add("selected-frames-2026-11-18", f, D, lab, "mic right hand, cord loops",
         note or "original sheet, not re-cropped")
_add("feedback", "feedback-idle-1600x1280.png", D, "idle (1600 x 1280 render)", PLACEHOLDER,
     "loose idle render in art-source/feedback/")
_add("feedback", "feedback-crossed-arms-approved.jpeg", D, "crossed arms (approved)",
     PLACEHOLDER, "owner-approved crossed-arms study, JPEG so no alpha")

# Byte-identical copies the SpriteStageTest scene and the preview overlay load by name.
_add("legacy_feedback", "09_point.png", D, "mic point / poke (legacy copy)",
     "cord trails to floor edge", "byte-identical copy of feedback/aligned/09_point.png")
_add("legacy_feedback", "guard_01.png", B, "guard / block (legacy copy)",
     "cord trails to floor edge", "byte-identical copy of feedback/aligned/08_block.png")
_add("legacy_feedback", "idle_01.png", D, "idle (legacy copy)",
     "v1 jacket-entry cable approved for idle",
     "byte-identical copy of feedback/aligned/01_idle.png")
_add("legacy_feedback", "box_04_contact.png", D, "BOX contact (legacy copy)",
     "cord trails to floor edge", "byte-identical copy of feedback/aligned/13_box_palm.png")
_add("legacy_feedback", "box_05_followthrough.png", D, "BOX follow-through (legacy copy)",
     "cord trails to floor edge", "byte-identical copy of feedback/aligned/14_followthrough.png")
_add("box-footoff-ground-2026-11-15",
     "Feedback_Baseball_Pitch_BOX_Foot_Off_Ground.png", D,
     "BOX delivery - knee lift (foot-off contact)",
     "mic right hand, coiled cable above crown",
     "the mounted copy of the owner-approved foot-off-ground BOX contact frame")

# -- the night grade: a texture swap of the legacy frames, same drawing, graded pixels -------
for _key in list(DRAWINGS):
    if not _key.startswith("legacy_feedback/"):
        continue
    _name = _key.split("/", 1)[1]
    if "/" in _name:
        continue
    _cat, _label, _mic, _note = DRAWINGS[_key]
    _add("legacy_feedback/night_grade", _name, _cat, _label + " (night grade)", _mic,
         "NIGHT-grade texture swap of legacy_feedback/%s; the same drawing, re-graded" % _name)

# -- the swagger ZIP: the six originals the imported-poses folder was prepared from ------------
for f in ("01_point_swagger.png", "02_swagger_step.png", "03_skank_bounce.png",
          "04_swagger_challenge.png", "05_skank_point.png", "06_come_here_swagger.png"):
    stem = f[:-4].split("_", 1)[1].replace("_", " ")
    lab = ("skank - " if "skank" in f else "swagger - ") + stem
    _add("ZIP", f, A, lab + " (ZIP original)", "mic right hand, cord loops",
         "unprepared original inside Feedback_Forward_Prepared_Transparent.zip")

# Review composites, diff images and baked-background video frames are not drawings.  They are
# still counted and listed in inventory.json so the audit is complete.
COMPOSITE_PATTERNS = (
    "diff-", "contact-sheet", "compare", "seam", "keys-aligned", "leg-trace", "cable-per-key",
    "crossing-", "grip-", "trace", "source-sheet", "all-17-uniform-scale", "hands-and-cable",
    "shoes-and-cable", "zoom-sheet", "sprite-test-2026-11-28/", "walk-video-review/",
    "walk-cycle-preview/refs/", "feedback-gameplay-comparison", "Five-pose microphone",
    "pass-b-compare", "candidate-v1-",
)
# The mic/cord column is a description of what the pixels show, never a claim about which
# anatomical hand: AGENTS.md records cross-set handedness as unresolved, so imposing "right hand"
# on every row here would be reporting a decision the project has not made.
MIC_REWRITE = {
    "cord trails to floor edge": "1 mic; cord trails past the sole to the canvas edge",
    "mic right hand, cord loops to jacket": "1 mic; cord loops back into the jacket",
    "mic right hand, cord loops": "1 mic; cord loops back into the jacket",
    "mic right hand, coiled cable above crown": "1 mic; cord coiled above the crown",
    "mic right hand, cable loop behind": "1 mic; cable loops behind the stride",
    "mic right hand, cable loop": "1 mic; cable loop at the hip",
    "mic right hand, cable illustrated per drawing": "1 mic; cable drawn per frame",
    "mic in hand, short cord run into the jacket": "1 mic; short cord run into the jacket",
    "approved treatment candidate: cord into the jacket":
        "1 mic; cord into the jacket (approved treatment)",
    "APPROVED idle cable treatment (preferred over v2)":
        "1 mic; cord into the jacket (approved, preferred)",
    "more explicit visible route - not preferred":
        "1 mic; cord into the jacket (explicit route, not preferred)",
    "v1 jacket-entry cable approved for idle": "1 mic; cord into the jacket (approved v1)",
    "open-air cut endpoint - superseded": "1 mic; cord cut in open air (superseded)",
    "APPROVED: lead enters the sleeve": "1 mic; lead enters the sleeve (approved)",
    "cable routed on the contact hand": "1 mic; cord routed on the contact hand",
    "APPROVED: return around the arm": "1 mic; return around the arm (approved)",
    "one mic, one cable across five poses": "1 mic, 1 cable across five poses",
}

WALK_FRAME_DIR = "walk-cycle-preview/frames/"

# --------------------------------------------------------------------------------------------
# Measurement
# --------------------------------------------------------------------------------------------


def _short_key(rel):
    """`aligned/01_idle.png`, `legacy_feedback/box_04_contact.png`, ... - set-qualified, rootless."""
    for marker in ("godot/assets/sprites/feedback/",
                   "artifacts/sound-clash/art-source/feedback/",
                   "artifacts/sound-clash/art-source/references/",
                   "godot/assets/sprites/"):
        if marker in rel:
            return rel.split(marker, 1)[1]
    return os.path.basename(rel)


def figure_spec(rel, bbox_px):
    """(figure_px, source, m_per_px) for a file, using only scales the project has committed.

    The metre column is only meaningful where the game has actually fixed a scale for that set:
    the 17-pose pack (`aligned/`, 488 px standing), the four-key walk panel (460x620, pack scale),
    and the BOX family whose crown-to-sole heights the shipped check declares.  An art-source
    study, a 512 crop or a candidate redraw is drawn at no declared scale - inferring one from its
    canvas size would invent a 3.4 m Feedback - so those get `fig px` only, and no metre claim.
    """
    key = _short_key(rel)
    declared_set = DECLARED_FIGURE_PX
    lookup = key
    while True:
        if lookup in declared_set:
            px = declared_set[lookup]
            mpp = 1.542 / px
            return px, "declared in tools/sprite_stage_check.gd", mpp
        if "night_grade/" in lookup:
            lookup = lookup.replace("night_grade/", "", 1)
            continue
        break
    if key.startswith("aligned/"):
        return bbox_px, "alpha bbox", PACK_M_PER_PX
    if key.startswith("walk-four-keys/poses/") or key.startswith("legacy_feedback/walk_"):
        return bbox_px, "alpha bbox", PACK_M_PER_PX
    if key.startswith("legacy_feedback/night_grade/walk_"):
        return bbox_px, "alpha bbox", PACK_M_PER_PX
    if key.startswith("cable-candidates/"):
        # The cable candidates are the pack frames with only the cord redrawn: their alpha boxes
        # are identical to the pack drawing they were made from (idle 280x493, guard 341x498,
        # windup 778x500, contact 839x494, follow-through 807x491), so they inherit pack scale.
        return bbox_px, "alpha bbox (pack frame, cable redrawn)", PACK_M_PER_PX
    return bbox_px, "alpha bbox", None


def measure(data, rel):
    im = Image.open(io.BytesIO(data))
    im.load()
    w, h = im.size
    rec = {
        "file": rel,
        "sha256": hashlib.sha256(data).hexdigest(),
        "px": [w, h],
        "mode": im.mode,
        "bytes": len(data),
        "bbox": None,
        "figure_px": None,
        "figure_source": "n/a",
    }
    has_alpha = im.mode in ("RGBA", "LA") or (im.mode == "P" and "transparency" in im.info)
    if not has_alpha:
        rec.update(alpha=False, alpha_kind="baked background (no alpha channel)")
        return rec, im
    a = im.convert("RGBA").getchannel("A")
    corners = [a.getpixel(p) for p in ((0, 0), (w - 1, 0), (0, h - 1), (w - 1, h - 1))]
    bbox = a.getbbox()
    opaque_corners = sum(1 for c in corners if c > 8)
    if opaque_corners:
        rec.update(alpha=False,
                   alpha_kind="%d/4 corners opaque (baked background)" % opaque_corners)
    else:
        rec.update(alpha=True, alpha_kind="clean alpha")
    rec["bbox"] = list(bbox) if bbox else None
    rec["figure_px"] = (bbox[3] - bbox[1]) if bbox else None
    rec["figure_source"] = "alpha bbox"
    return rec, im





# --------------------------------------------------------------------------------------------
# Scan
# --------------------------------------------------------------------------------------------


def scan():
    found = []
    for root in SOURCE_ROOTS:
        base = os.path.join(ROOT, root)
        if not os.path.isdir(base):
            continue
        for dp, _dn, fn in os.walk(base):
            for f in sorted(fn):
                if os.path.splitext(f)[1].lower() not in IMAGE_EXT:
                    continue
                p = os.path.join(dp, f)
                with open(p, "rb") as fh:
                    found.append((os.path.relpath(p, ROOT), fh.read()))
    for rel in SOURCE_FILES:
        p = os.path.join(ROOT, rel)
        if os.path.isfile(p):
            with open(p, "rb") as fh:
                found.append((rel, fh.read()))
    zpath = os.path.join(ROOT, SWAGGER_ZIP)
    if os.path.isfile(zpath):
        with zipfile.ZipFile(zpath) as zf:
            for n in sorted(zf.namelist()):
                if os.path.splitext(n)[1].lower() not in IMAGE_EXT:
                    continue
                found.append(("%s::%s" % (SWAGGER_ZIP, n), zf.read(n)))
    return found


def set_id_of(rel):
    """The path fragment a DRAWINGS key is matched on: everything below the scanned root."""
    if "::" in rel:
        return "ZIP", rel.split("::", 1)[1]
    for root in SOURCE_ROOTS:
        marker = root + "/"
        if rel.startswith(marker):
            inner = rel[len(marker):]
            parts = inner.split("/")
            if len(parts) == 1:
                # The file sits at the root of the tree, so its set is the tree itself.
                return os.path.basename(root.rstrip("/")), parts[0]
            return "/".join(parts[:-1]), parts[-1]
    return os.path.basename(os.path.dirname(rel)), os.path.basename(rel)


def is_composite(rel):
    inner = rel.replace("artifacts/sound-clash/art-source/feedback/", "")
    return any(pat in inner for pat in COMPOSITE_PATTERNS)


def _tail_index():
    """Index DRAWINGS on ('<last dir>', '<filename>'), so a drawing matches under any root."""
    idx = {}
    for key, val in DRAWINGS.items():
        parts = key.split("/")
        idx[(parts[-2] if len(parts) > 1 else "", parts[-1])] = val
    return idx


TAIL_INDEX = _tail_index()


def classify(rel):
    set_id, name = set_id_of(rel)
    hit = TAIL_INDEX.get((set_id.split("/")[-1], name))
    if hit is not None:
        return hit
    return DRAWINGS.get(name)


# --------------------------------------------------------------------------------------------
# Sheets
# --------------------------------------------------------------------------------------------
FONT_BOLD = os.path.join(ROOT, "godot/assets/fonts/ChakraPetch-Bold.ttf")
FONT_TITLE = os.path.join(ROOT, "godot/assets/fonts/Bungee-Regular.ttf")
CELL_W, THUMB, LABEL_LINES, PAD = 300, 236, 3, 12
BG = (22, 20, 28)
PANEL = (34, 31, 42)
INK = (240, 238, 246)
DIM = (168, 162, 186)
ACCENT = (255, 196, 92)


def _font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except Exception:
        return ImageFont.load_default()


def _checker(size, step=12):
    tile = Image.new("RGB", size, (238, 236, 244))
    d = ImageDraw.Draw(tile)
    for y in range(0, size[1], step):
        for x in range(0, size[0], step):
            if (x // step + y // step) % 2:
                d.rectangle([x, y, x + step - 1, y + step - 1], fill=(214, 211, 224))
    return tile


def _thumb(im, rec):
    """Crop to the drawn figure (whole canvas when a background is baked in) and fit."""
    work = im.convert("RGBA")
    box = rec.get("bbox")
    if rec.get("alpha") and box:
        pad = max(4, int(0.02 * max(work.size)))
        work = work.crop((max(0, box[0] - pad), max(0, box[1] - pad),
                          min(work.width, box[2] + pad), min(work.height, box[3] + pad)))
    scale = min(THUMB / float(work.width), THUMB / float(work.height))
    new = (max(1, int(work.width * scale)), max(1, int(work.height * scale)))
    work = work.resize(new, Image.LANCZOS)
    canvas = _checker((THUMB, THUMB)).convert("RGBA")
    canvas.alpha_composite(work, ((THUMB - new[0]) // 2, (THUMB - new[1]) // 2))
    return canvas


def build_sheet(entries, path, title, subtitle):
    cols = 6 if len(entries) > 6 else max(1, len(entries))
    rows = (len(entries) + cols - 1) // cols
    line_h = 15
    cell_h = THUMB + 34 + LABEL_LINES * line_h
    header_h = 74
    w = cols * CELL_W + PAD
    h = header_h + rows * cell_h + PAD
    sheet = Image.new("RGB", (w, h), BG)
    d = ImageDraw.Draw(sheet)
    d.text((PAD, 14), title, font=_font(FONT_TITLE, 22), fill=ACCENT)
    d.text((PAD, 46), subtitle, font=_font(FONT_BOLD, 13), fill=DIM)
    f_name = _font(FONT_BOLD, 12)
    f_meta = _font(FONT_BOLD, 11)
    f_lab = _font(FONT_BOLD, 11)
    for i, (rec, _cat, label, _mic, _note, im) in enumerate(entries):
        cx = PAD + (i % cols) * CELL_W
        cy = header_h + (i // cols) * cell_h
        d.rounded_rectangle([cx, cy, cx + CELL_W - 6, cy + cell_h - 6], 8, fill=PANEL)
        sheet.paste(_thumb(im, rec).convert("RGB"), (cx + 8, cy + 8))
        y = cy + THUMB + 14
        name = os.path.basename(rec["file"].split("::")[-1])
        if len(name) > 34:
            name = name[:31] + "..."
        d.text((cx + 10, y), name, font=f_name, fill=INK)
        meta = "%dx%d  %s" % (rec["px"][0], rec["px"][1],
                              "RGBA" if rec.get("alpha") else "baked bg")
        if rec.get("height_m") is not None:
            meta += "  %+.1f%% vs 1.542 m" % (100.0 * (rec["height_m"] / STANDING_M - 1.0))
        elif rec.get("figure_px"):
            meta += "  fig %d px" % rec["figure_px"]
        d.text((cx + 10, y + line_h), meta, font=f_meta, fill=ACCENT)
        d.text((cx + 10, y + 2 * line_h), label, font=f_lab, fill=DIM)
    sheet.save(path, optimize=True)
    return w, h, len(entries)


# --------------------------------------------------------------------------------------------
# Main
# --------------------------------------------------------------------------------------------


def main():
    found = scan()
    by_sha = {}
    records = []
    images = {}
    unclassified, composites, walk_frames = [], [], []

    for rel, data in found:
        rec, im = measure(data, rel)
        if rec["figure_px"] is not None:
            fig, source, mpp = figure_spec(rel, rec["figure_px"])
            rec["figure_px"], rec["figure_source"] = fig, source
        else:
            mpp = None
        if rec["figure_px"] is not None and mpp is not None:
            rec["m_per_px"] = round(mpp, 8)
            rec["height_m"] = round(rec["figure_px"] * mpp, 3)
            rec["height_delta_pct"] = round(100.0 * (rec["height_m"] / STANDING_M - 1.0), 1)
        else:
            rec["m_per_px"] = None
            rec["height_m"] = None
            rec["height_delta_pct"] = None
        rec["composite"] = is_composite(rel)
        rec["walk_video_frame"] = WALK_FRAME_DIR in rel
        cls = classify(rel)
        if cls:
            rec["category"], rec["pose"], rec["mic"], rec["note"] = cls
            rec["mic"] = MIC_REWRITE.get(rec["mic"], rec["mic"])
        elif rec["composite"]:
            rec.update(category="composite", pose="review composite / diff / sheet", mic="-",
                       note="")
            composites.append(rec)
        elif rec["walk_video_frame"]:
            rec.update(category="walk-video", pose="extracted walk-video frame",
                       mic="see the walk-contact-sheet review",
                       note="frame extracted from the unapproved walk MP4 (baked background)")
            walk_frames.append(rec)
        else:
            rec.update(category="unclassified", pose="", mic="", note="")
            unclassified.append(rec)
        records.append(rec)
        images[rec["sha256"]] = im
        by_sha.setdefault(rec["sha256"], []).append(rec)

    if unclassified:
        print("UNCLASSIFIED - add these to DRAWINGS before the sheets can be trusted:")
        for r in unclassified:
            print("   ", r["file"], r["px"])
        return 1

    def prefer(recs):
        """Canonical copy: a mounted pipeline file that carries a committed scale, else the
        first mounted copy, else the first copy found."""
        for want in ("godot/assets/sprites/feedback/", "godot/assets/sprites/legacy_feedback/"):
            for r in recs:
                if r["file"].startswith(want) and r.get("height_m") is not None:
                    return r
        for want in ("godot/assets/sprites/feedback/", "godot/assets/sprites/legacy_feedback/"):
            for r in recs:
                if r["file"].startswith(want):
                    return r
        for r in recs:
            if r.get("height_m") is not None:
                return r
        return recs[0]

    def canon_name(r):
        return os.path.basename(r["copies"][0].split("::")[-1])

    rows = []
    for sha, recs in by_sha.items():
        canon = dict(prefer(recs))
        canon["copies"] = sorted(r["file"] for r in recs)
        rows.append(canon)

    cat_order = {"a": 0, "b": 1, "c": 2, "d": 3, "walk-video": 4, "composite": 5}

    def order(r):
        return (cat_order.get(r["category"], 9), r["pose"], canon_name(r))

    sheets = {A: [], B: [], C: []}
    for r in sorted(rows, key=order):
        if r["category"] in (A, B):
            sheets[r["category"]].append(
                (r, r["category"], r["pose"], r["mic"], r["note"], images[r["sha256"]]))
    # Hit reactions and everything that is not a walk/defence drawing share the third sheet,
    # exactly as the audit groups them: reactions first, then idle/taunt/strike.
    hit_other = [r for r in sorted(rows, key=order) if r["category"] in (C, D)]
    for r in hit_other:
        sheets[C].append(
            (r, r["category"], r["pose"], r["mic"], r["note"], images[r["sha256"]]))

    os.makedirs(OUT, exist_ok=True)
    today = date.today().isoformat()
    made = []

    def note(n):
        return ("preview/sprite-test art audit %s - %d drawings - filename, canvas and own-scale "
                "height under each" % (today, n))

    made.append(("01_walk-swagger.png",) + build_sheet(
        sheets[A], os.path.join(OUT, "01_walk-swagger.png"),
        "FEEDBACK - WALK / SWAGGER / SKANK CYCLES", note(len(sheets[A]))))
    made.append(("02_sway-dodge-guard.png",) + build_sheet(
        sheets[B], os.path.join(OUT, "02_sway-dodge-guard.png"),
        "FEEDBACK - SWAY / DODGE / GUARD", note(len(sheets[B]))))
    made.append(("03_hit-reactions-other.png",) + build_sheet(
        sheets[C], os.path.join(OUT, "03_hit-reactions-other.png"),
        "FEEDBACK - HIT REACTIONS / KNOCKDOWN / IDLE / TAUNT / STRIKES", note(len(sheets[C]))))
    walk_frames.sort(key=lambda r: r["file"])
    made.append(("04_walk-video-study-frames.png",) + build_sheet(
        [(r, "walk-video", r["pose"], r["mic"], r["note"], images[r["sha256"]])
         for r in walk_frames],
        os.path.join(OUT, "04_walk-video-study-frames.png"),
        "FEEDBACK - WALK MOTION-TEST FRAMES (EXTRACTED, BAKED BACKGROUND)",
        "preview/sprite-test art audit %s - %d frames from walk-cycle-preview/frames - "
        "extractions, not drawings" % (today, len(walk_frames))))

    def jsonable(r):
        out = {k: r.get(k) for k in (
            "file", "sha256", "px", "mode", "bytes", "alpha", "alpha_kind", "bbox", "figure_px",
            "figure_source", "m_per_px", "height_m", "height_delta_pct", "category", "pose",
            "mic", "note")}
        out["copies"] = r.get("copies") or [r["file"]]
        return out

    drawings = [r for r in sorted(rows, key=order) if r["category"] in ("a", "b", "c", "d")]
    with open(os.path.join(OUT, "inventory.json"), "w") as fh:
        json.dump({"generated": today, "standing_height_m": STANDING_M,
                   "sheets": [m[0] for m in made],
                   "totals": {"images_scanned": len(records),
                              "unique_blobs": len(by_sha),
                              "drawings": len(drawings),
                              "composites": len(composites),
                              "walk_video_frames": len(walk_frames)},
                   "drawings": [jsonable(r) for r in drawings],
                   "composites": [jsonable(r) for r in sorted(composites,
                                                              key=lambda r: r["file"])]},
                  fh, indent=1)

    md = ["| # | Pose | Cat | Drawing (canonical path) | Copies | px | Alpha | Mic / cord | "
          "Own-scale height |",
          "| --- | --- | --- | --- | --- | --- | --- | --- | --- |"]
    for n, r in enumerate(drawings, 1):
        if r["height_m"] is not None:
            h = "%.2f m (%+.1f%%)" % (r["height_m"], r["height_delta_pct"])
        elif r["figure_px"]:
            h = "fig %d px, no committed m/px" % r["figure_px"]
        else:
            h = "n/a (no alpha)"
        path = r["copies"][0]
        path = path.replace("godot/assets/sprites/", "")
        path = path.replace("artifacts/sound-clash/art-source/feedback/", "art-src/feedback/")
        path = path.replace("artifacts/sound-clash/art-source/references/", "art-src/refs/")
        md.append("| %d | %s | %s | `%s` | %d | %d x %d | %s | %s | %s |" % (
            n, r["pose"], r["category"], path, len(r["copies"]), r["px"][0], r["px"][1],
            "clean" if r["alpha"] else r["alpha_kind"], r["mic"], h))
    with open(os.path.join(OUT, "inventory.md"), "w") as fh:
        fh.write("\n".join(md) + "\n")

    print("images scanned      :", len(records))
    print("unique blobs        :", len(by_sha))
    print("drawings            :", len(drawings))
    print("walk video frames   :", len(walk_frames))
    print("composite/diff files:", len(composites))
    for m in made:
        print("  %-32s %5d x %5d  %3d items" % (m[0], m[1], m[2], m[3]))
    return 0


if __name__ == "__main__":
    sys.exit(main())

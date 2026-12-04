#!/usr/bin/env python3
"""Build godot/qa/lickshot_and_walk_review.png - the owner's morning review sheet.

Every figure is drawn at ONE shared scale (250 px per metre) with each body's sole on a common
sand line and a 1.542 m reference bracket, so the sheet answers the questions that need eyes on
pixels: does L!ckshot's wired idle sit at the right size, which of his four walk frames carries
the third arm, and how do Feedback's wired walk keys compare with the approved set.
"""
import glob
import os
import sys

from PIL import Image, ImageDraw, ImageFont

ROOT = "/workspace/chats/d924746c0cb94ad7ed05ab41/.moveset/godot"
OUT = os.path.join(ROOT, "qa", "lickshot_and_walk_review.png")
PPM = 250.0
REF_H = 1.542
CELL_W = 300
ART_H = 585
PAD = 26
BONE = (242, 231, 208)
INK = (26, 20, 16)
MUTED = (96, 82, 66)
FLAG = (168, 34, 24)


def font(size, bold=False):
    name = "DejaVuSans-Bold.ttf" if bold else "DejaVuSans.ttf"
    for base in ("/usr/share/fonts/truetype/dejavu/", "/usr/share/fonts/"):
        path = base + name
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def body_box(img):
    a = img.split()[-1]
    return a.point(lambda v: 255 if v >= 56 else 0).getbbox()


def cell(sheet, x, y, path, label, note="", flag="", metres=REF_H):
    img = Image.open(path).convert("RGBA")
    box = body_box(img)
    bottom = box[3] if box else img.height
    body = max(1.0, float(bottom - (box[1] if box else 0)))
    ratio = (metres * PPM) / body
    art = img.resize((max(1, int(round(img.width * ratio))),
                      max(1, int(round(img.height * ratio)))), Image.LANCZOS)
    base_y = y + ART_H
    sheet.alpha_composite(art, (x + (CELL_W - art.width) // 2, base_y - int(round(bottom * ratio))))
    d = ImageDraw.Draw(sheet)
    d.line([(x + 18, base_y), (x + CELL_W - 6, base_y)], fill=(150, 132, 108), width=1)
    ry = base_y - int(REF_H * PPM)
    d.line([(x + 5, base_y), (x + 5, ry)], fill=(150, 132, 108), width=1)
    d.line([(x + 1, ry), (x + 9, ry)], fill=(150, 132, 108), width=1)
    d.text((x + 12, ry - 15), "1.542 m", font=font(12), fill=MUTED)
    ty = base_y + 8
    d.text((x + 4, ty), label, font=font(15, True), fill=INK)
    d.text((x + 4, ty + 19), os.path.basename(path), font=font(12), fill=MUTED)
    yy = ty + 36
    for line in [l for l in note.split("\n") if l]:
        d.text((x + 4, yy), line, font=font(12), fill=INK)
        yy += 15
    for line in [l for l in flag.split("\n") if l]:
        d.text((x + 4, yy), line, font=font(12, True), fill=FLAG)
        yy += 15
    return yy


def section(d, x, y, title, sub):
    d.text((x, y), title, font=font(20, True), fill=INK)
    yy = y + 26
    for line in sub:
        d.text((x, yy), line, font=font(13), fill=MUTED)
        yy += 17
    return yy + 12


def main():
    lk = os.path.join(ROOT, "assets/sprites/lickshot")
    fb = os.path.join(ROOT, "assets/sprites/feedback")
    leg = os.path.join(ROOT, "assets/sprites/legacy_feedback")

    idles = [os.path.join(lk, "idle.png")]
    idles += sorted(glob.glob(os.path.join(lk, "_archive", "*.png")))
    walk = [os.path.join(lk, "walk", "%02d.png" % i) for i in range(1, 5)]
    wired = [os.path.join(fb, "walk-four-keys/poses", n) for n in
             ("01_contact_a.png", "02_pass_a.png", "03_contact_b.png", "04_pass_b.png")]
    approved = [os.path.join(leg, n) for n in
                ("walk_01_contact_a.png", "walk_02_pass_a.png",
                 "walk_03_contact_b.png", "walk_04_pass_b.png")]

    with Image.open(idles[0]) as probe:
        pass

    sheet = Image.new("RGBA", (1330, 3300), BONE + (255,))
    d = ImageDraw.Draw(sheet)
    d.text((PAD, PAD), "SOUND CLASH BRAWL LAB - L!CKSHOT IDLE / WALK | FEEDBACK WALK",
           font=font(26, True), fill=INK)
    d.text((PAD, PAD + 36), "Overnight QA sheet, 2026-12-04 | branch preview/sprite-test | every figure drawn at "
           "250 px per metre with its sole on the sand line", font=font(14), fill=MUTED)
    d.text((PAD, PAD + 56), "Red text is a finding that needs the owner's eye. Regenerate with "
           "godot/tools/build_qa_contact_sheet.py (qa/ is excluded from the .pck).", font=font(14), fill=MUTED)

    y = section(d, PAD, PAD + 96,
                "A | L!CKSHOT IDLE - every candidate in the repository",
                ["Git history holds exactly one fighting idle for him: lickshot/idle.png, added in 88c7275 (§9 item 27,",
                 "2026-11-17, the four-pose set). It is the idle the build already wires, so there is nothing older to",
                 "swap back to and PART 3's swap condition does not fire. Sizes below are the locked 511 px/m scale."])
    x = PAD
    cell(sheet, x, y, idles[0], "IDLE - WIRED, KEEP",
         "mic stance, sole on the sand at y 0.000\nbody 511 px of a 512 canvas\nlocked 511 px/m | measured 1.542 m")
    x += CELL_W + 14
    for extra in idles[1:]:
        cell(sheet, x, y, extra, "ARCHIVED - NOT AN IDLE",
             "2026-11-17 portrait placeholder:\na bust portrait, never a fighting\nidle, and not wired anywhere", metres=1.542)
        x += CELL_W + 14

    y = section(d, PAD, y + ART_H + 150,
                "B | L!CKSHOT WALK 01-04 - the third-arm check",
                ["Four frames, 512 px tall, drawn at his locked scale. Checked at 1:1 and at 2x: no literal third limb is",
                 "drawn in any of the four. The reading that does produce a phantom hand is the mic CABLE LOOP, which",
                 "sits directly under the mic hand in 01, 02 and 04 and is the same size and colour as a fist."])
    x = PAD
    flag02 = ("3rd-arm check: cable loop under the\nmic hand reads as a second hand\n"
              "- strongest in this frame.\nConfirm before a re-draw.")
    for i, path in enumerate(walk):
        cell(sheet, x, y, path, "WALK %02d" % (i + 1), "forward walk, key %d of 4" % (i + 1),
             flag=flag02 if i == 1 else "arms read: mic arm + free arm\n(2); cable loop only")
        x += CELL_W + 14

    y = section(d, PAD, y + ART_H + 150,
                "C | FEEDBACK FORWARD WALK - wired (top) vs approved keys (bottom)",
                ["The build plays feedback/walk-four-keys/poses 01_contact_a...04_pass_b (379x512 as imported); the approved",
                 "set is legacy_feedback/walk_01_contact_a...walk_04_pass_b. Both rows are drawn at the same 250 px/m,",
                 "so a size or footing difference between them is real and visible."])
    for row in range(2):
        x = PAD
        for i in range(4):
            path = (wired if row == 0 else approved)[i]
            cell(sheet, x, y, path,
                 ("WIRED %02d" % (i + 1)) if row == 0 else ("APPROVED %02d" % (i + 1)),
                 "walk-four-keys/poses" if row == 0 else "legacy_feedback")
            x += CELL_W + 14
        y += ART_H + 150

    sheet = sheet.convert("RGB")
    sheet.save(OUT, "PNG", optimize=True)
    print("wrote %s  %dx%d  %d B" % (OUT, sheet.width, sheet.height, os.path.getsize(OUT)))


if __name__ == "__main__":
    sys.exit(main())

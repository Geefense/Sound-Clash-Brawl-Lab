"""PART XXXV B — project the `&edge_cue=1` bands onto the REAL deployed frames.

This sandbox cannot open a display (no Xvfb, no sudo) and the chat's own preview origin is
sign-in gated, so a Web build carrying `&edge_cue=1` cannot be rendered here. What this script
does instead:

  * the BASE frames are real 1280x720 screenshots of the deployed build (`230e79a`) at the two
    corner pins, taken signed out in the cloud browser at normal speed;
  * every number describing the cue — its inner/outer screen edge, its base and top rows, and
    the strength it is drawn at — is the ENGINE's own measured output, read from
    `qa/p35-edge/edge_probe.json` (`unproject_position` on the live Camera3D);
  * the compositing replicates the band mesh's per-vertex alpha profile exactly (a shallow bell
    across the band x a fade above 45 % height) over an additive blend.

So the picture shows WHERE and at WHAT strength the cue draws, not a rendered frame. Every
label says so.

Run with the workspace venv (PIL):
  .venv/bin/python godot/tools/p35_edge_compose.py
"""
from PIL import Image, ImageDraw, ImageFont
import json, os

WORKTREE = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ROOT = os.path.dirname(WORKTREE)
SHOTS = os.path.join(ROOT, "qa_shots", "p35_edge")
PROBE = os.path.join(WORKTREE, "godot", "qa", "p35-edge", "edge_probe.json")
OUT = os.path.join(WORKTREE, "godot", "qa", "p35-edge")
os.makedirs(OUT, exist_ok=True)

COLOR = (255, 199, 107)
PEAK = 0.62


def smoothstep(a, b, x):
    t = max(0.0, min(1.0, (x - a) / (b - a)))
    return t * t * (3 - 2 * t)


def band_alpha(x, y, inner, outer, top, base, strength):
    if base - top <= 0:
        return 0.0
    u = (x - inner) / (outer - inner)
    if u < -0.02 or u > 1.02:
        return 0.0
    v = (base - y) / (base - top)
    if v < 0.0 or v > 1.02:
        return 0.0
    u_alpha = 1.0 - smoothstep(0.55, 1.0, abs(u - 0.45) / 0.55)
    v_alpha = 1.0 - smoothstep(0.45, 1.0, v)
    return u_alpha * v_alpha * PEAK * strength


def composite(img, band, strength):
    px = img.load()
    inner, outer = band["inner"], band["outer"]
    top, base = band["top_y"], band["base_y"]
    x0 = int(max(0, min(inner, outer)) - 2)
    x1 = int(min(img.width, max(inner, outer)) + 2)
    y0 = int(max(0, top) - 2)
    y1 = int(min(img.height, base) + 2)
    for y in range(y0, y1):
        for x in range(x0, x1):
            a = band_alpha(x + 0.5, y + 0.5, inner, outer, top, base, strength)
            if a <= 0.002:
                continue
            r, g, b = px[x, y][:3]
            px[x, y] = (
                min(255, int(r + COLOR[0] * a)),
                min(255, int(g + COLOR[1] * a)),
                min(255, int(b + COLOR[2] * a)),
            )
    return img


def load_frame(path):
    """A real browser capture, normalised to the 1280x720 canvas.

    The cloud browser sometimes hands back the tab at 540 px wide with the 16:9 canvas
    letterboxed inside it; the content box is found and scaled back to 1280x720, so the band
    coordinates (which are canvas pixels) still line up. Returns (image, was_resized).
    """
    im = Image.open(path).convert("RGB")
    if im.size == (1280, 720):
        return im, False
    px = im.load()
    top, bottom = 0, im.height - 1
    while top < im.height and max(px[im.width // 2, top]) < 12:
        top += 1
    while bottom > top and max(px[im.width // 2, bottom]) < 12:
        bottom -= 1
    im = im.crop((0, top, im.width, bottom + 1)).resize((1280, 720), Image.LANCZOS)
    return im, True


def label(img, text, sub=""):
    d = ImageDraw.Draw(img)
    try:
        font = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf", 22)
        small = ImageFont.truetype("/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf", 15)
    except Exception:
        font = small = ImageFont.load_default()
    d.rectangle([0, 0, img.width, 54], fill=(0, 0, 0))
    d.text((12, 5), text, fill=(255, 255, 255), font=font)
    if sub:
        d.text((12, 32), sub, fill=(210, 210, 210), font=small)
    return img


def main():
    data = json.load(open(PROBE))
    cases = {c["case"]: c["summary"] for c in data["cases"]}
    right = cases["pin_right"]["band_screen_at_rest"]
    left = cases["pin_left"]["band_screen_at_rest"]

    # Only the RIGHT corner is composited. The left-end browser still that survived the capture
    # session turned out to be a round-announce frame rather than the pin (the caption banner is
    # in it and the pair is 545 px apart), so it is deliberately NOT published as a left-pin
    # still: the left end is reported from the probe's per-tick numbers instead, which are
    # mirrored to the right end to within 1.9 px.
    r_off, r_scaled = load_frame(os.path.join(SHOTS, "right_pin_off_1280.png"))

    r_on = composite(r_off.copy(), {"inner": right["right_inner"], "outer": right["right_outer"],
                                    "top_y": right["top_y"], "base_y": right["base_y"]}, 1.0)

    r_off_l = label(r_off.copy(), "RIGHT CORNER - cue OFF (real deployed 230e79a frame)",
                    "feedback 1144.9 px, lickshot 1208.9 px, camera 3.835 m inside its 4.071 m clamp")
    r_on_l = label(r_on, "RIGHT CORNER - cue ON (projection over the same frame)",
                   "band x %.0f-%.0f, rows %.0f-%.0f, strength 1.00" %
                   (right["right_inner"], right["right_outer"], right["top_y"], right["base_y"]))

    for im, name in [(r_off_l, "right_pin_off.png"), (r_on_l, "right_pin_on.png")]:
        im.save(os.path.join(OUT, name))

    # Matched-position pair: the same real frame twice, cue off and on, for a direct A/B.
    sheet = Image.new("RGB", (1280, 1440), (12, 10, 16))
    sheet.paste(r_off_l, (0, 0))
    sheet.paste(r_on_l, (0, 720))
    sheet.save(os.path.join(OUT, "right_corner_ab.png"))
    print("wrote", OUT)
    print("right band", right)
    print("left band", left)


if __name__ == "__main__":
    main()

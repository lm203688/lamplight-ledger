#!/usr/bin/env python3
"""Compose App Store screenshots for Hidden Ones: The Lamplight Ledger.

Takes the full-screen Godot captures produced at tall-iPhone (1320x2868) and
iPad-13" (2064x2752) resolutions and frames them on store canvases with captions.

Usage: python3 tools/make_store_shots.py <capture_tall_dir> <capture_ipad_dir> <out_dir>
"""
import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

CREAM = (240, 230, 210)
AMBER = (233, 178, 106)
TEAL = (138, 205, 196)
INK_TOP = (7, 14, 20)
INK_BOT = (19, 34, 42)

REPO_FONTS = os.path.join(os.path.dirname(os.path.dirname(os.path.abspath(__file__))), "assets", "fonts")
SERIF_BOLD = os.path.join(REPO_FONTS, "DejaVuSerif-Bold.ttf")
SANS = "/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf"
SANS_BOLD = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"

SHOTS = [
    ("04-ch1-board-early.png", "Merge what the harbor\nleft behind."),
    ("07-ch2-board-mid.png", "Three chains. Six tiers.\nOne deepening mystery."),
    ("13-ch4-sable-cave.png", "Four characters.\nEvery one hides something."),
    ("15-ch5-silas-storm.png", "Six chapters of clues,\nconfessions and storms."),
    ("20-ch6-finale-board.png", "Decode the final ledger\nbefore dawn."),
    ("22-ending-choice.png", "Two ways to close\nthe Lamplight Ledger."),
]

SMALL_CAPS = "H I D D E N   O N E S  :  T H E   L A M P L I G H T   L E D G E R"
FOOTER = "No ads  ·  No in-app purchases  ·  Plays offline"


def font(path, size):
    try:
        return ImageFont.truetype(path, size)
    except OSError:
        return ImageFont.truetype(SERIF_BOLD, size)


def gradient(size, top, bottom):
    w, h = size
    img = Image.new("RGB", size, top)
    d = ImageDraw.Draw(img)
    for y in range(h):
        t = y / max(1, h - 1)
        t = t * t * (3 - 2 * t)
        c = tuple(int(top[i] + (bottom[i] - top[i]) * t) for i in range(3))
        d.line([(0, y), (w, y)], fill=c)
    # Faint ocean-mist glow rising from the bottom of the harbor night.
    glow = Image.new("L", (w, h), 0)
    gd = ImageDraw.Draw(glow)
    gd.ellipse([-w // 2, int(h * 0.68), w + w // 2, h + int(h * 0.35)], fill=42)
    mist_layer = Image.new("RGB", (w, h), (34, 64, 72))
    img = Image.composite(mist_layer, img, glow)
    return img


def rounded_mask(size, radius):
    mask = Image.new("L", size, 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size[0] - 1, size[1] - 1], radius=radius, fill=255)
    return mask


def draw_centered(draw, text, y, fnt, fill, width, line_gap=18):
    lines = text.split("\n")
    bbox = draw.multiline_textbbox((0, 0), text, font=fnt, align="center", spacing=line_gap)
    total_h = bbox[3] - bbox[1]
    draw.multiline_text(
        ((width - (bbox[2] - bbox[0])) // 2 - bbox[0], y),
        text,
        font=fnt,
        fill=fill,
        align="center",
        spacing=line_gap,
    )
    return y + total_h


def compose(shot_path, caption, canvas_size, layout):
    w, h = canvas_size
    img = gradient((w, h), INK_TOP, INK_BOT)
    draw = ImageDraw.Draw(img)

    title_size = layout["title"]
    max_title_w = w - 90
    title_font = font(SANS_BOLD, title_size)
    tw = draw.textlength(SMALL_CAPS, font=title_font)
    while tw > max_title_w and title_size > 16:
        title_size -= 1
        title_font = font(SANS_BOLD, title_size)
        tw = draw.textlength(SMALL_CAPS, font=title_font)

    head_font = font(SERIF_BOLD, layout["head"])
    foot_font = font(SANS, layout["foot"])

    draw.text(((w - tw) / 2, layout["title_y"]), SMALL_CAPS, font=title_font, fill=TEAL)
    rule_y = layout["title_y"] + title_size * 0.62
    rule_len = layout["rule"]
    left_edge = w / 2 - tw / 2
    right_edge = w / 2 + tw / 2
    if left_edge - 36 - rule_len > 20:
        draw.line([(left_edge - rule_len, rule_y), (left_edge - 36, rule_y)], fill=AMBER, width=3)
        draw.line([(right_edge + 36, rule_y), (right_edge + rule_len, rule_y)], fill=AMBER, width=3)

    draw_centered(draw, caption, layout["head_y"], head_font, CREAM, w, line_gap=layout["head_gap"])

    shot = Image.open(shot_path).convert("RGB")
    sh = layout["shot_h"]
    sw = round(shot.width * sh / shot.height)
    if sw > layout["shot_max_w"]:
        sw = layout["shot_max_w"]
        sh = round(shot.height * sw / shot.width)
    shot = shot.resize((sw, sh), Image.LANCZOS)
    sx = (w - sw) // 2
    sy = layout["shot_y"]
    radius = layout["radius"]

    shadow = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    sd = ImageDraw.Draw(shadow)
    sd.rounded_rectangle(
        [sx - 10, sy + 14, sx + sw + 10, sy + sh + 24],
        radius=radius + 10,
        fill=(0, 0, 0, 160),
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    img = Image.alpha_composite(img.convert("RGBA"), shadow).convert("RGB")
    draw = ImageDraw.Draw(img)

    mask = rounded_mask((sw, sh), radius)
    img.paste(shot, (sx, sy), mask)
    draw.rounded_rectangle(
        [sx - 2, sy - 2, sx + sw + 1, sy + sh + 1],
        radius=radius,
        outline=(178, 140, 88),
        width=3,
    )

    fw = draw.textlength(FOOTER, font=foot_font)
    draw.text(((w - fw) / 2, layout["foot_y"]), FOOTER, font=foot_font, fill=(178, 190, 188))

    return img


def main():
    if len(sys.argv) < 4:
        print("usage: make_store_shots.py <capture_tall_dir> <capture_ipad_dir> <out_dir>")
        sys.exit(2)
    src, src_ipad, out = sys.argv[1], sys.argv[2], sys.argv[3]
    os.makedirs(out, exist_ok=True)

    iphone_layout = dict(
        title=26,
        title_y=50,
        rule=78,
        head=72,
        head_y=112,
        head_gap=18,
        shot_y=350,
        shot_h=2320,
        shot_max_w=1220,
        radius=40,
        foot=32,
        foot_y=2748,
    )
    ipad_layout = dict(
        title=34,
        title_y=58,
        rule=100,
        head=96,
        head_y=138,
        head_gap=24,
        shot_y=420,
        shot_h=2120,
        shot_max_w=1760,
        radius=50,
        foot=40,
        foot_y=2646,
    )

    for i, (name, caption) in enumerate(SHOTS, 1):
        ip = compose(os.path.join(src, name), caption, (1320, 2868), iphone_layout)
        ip.save(os.path.join(out, "iphone-%02d.png" % i), optimize=True)
        pd = compose(os.path.join(src_ipad, name), caption, (2064, 2752), ipad_layout)
        pd.save(os.path.join(out, "ipad-%02d.png" % i), optimize=True)
        print("wrote", i, name, ip.size, pd.size)


if __name__ == "__main__":
    main()

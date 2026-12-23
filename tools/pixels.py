"""Writes the pixel font and the project manager's pictures as boxes that Noira can draw.

    python tools/pixels.py ark-pixel-12px-proportional-latin.otf NoirEngine/assets/logo/noirengine_logo.png

Needs Pillow. Each line of source/letters.txt and manager/art.txt is `number width boxes`. A box is four characters: its
left, top, width and height, each plus 35. The font is Ark Pixel, and source/letters-license.txt is its license.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent.parent
CREAM, SLATE = (244, 240, 228), (140, 149, 163)


def boxes(dots):
    """Covers the dots with boxes: rows first, and equal rows below each other become one."""
    done, open_rows = [], {}
    rows = {}
    for x, y in dots:
        rows.setdefault(y, set()).add(x)
    for y in range(min(rows, default=0), max(rows, default=-1) + 2):
        now, row = set(), rows.get(y, set())
        for x in sorted(row):
            if x - 1 not in row:
                w = 1
                while x + w in row:
                    w += 1
                now.add((x, w))
        for key in [k for k in open_rows if k not in now]:
            top = open_rows.pop(key)
            done.append((key[0], top, key[1], y - top))
        for key in now:
            open_rows.setdefault(key, y)
    for box in done:
        assert all(33 <= n + 35 <= 126 for n in box), box
    return "".join(chr(n + 35) for box in sorted(done, key=lambda b: (b[1], b[0])) for n in box)


def dots_of(image, color=None):
    p = image.load()
    return [(x, y) for y in range(image.height) for x in range(image.width) if (p[x, y] == color if color else p[x, y])]


def letters(font_file):
    font = ImageFont.truetype(font_file, 12, layout_engine=ImageFont.Layout.BASIC)

    def glyph(c):
        im = Image.new("1", (40, 24))
        d = ImageDraw.Draw(im)
        d.fontmode = "1"
        d.text((2, 0), c, 1, font=font)
        return [(x - 2, y) for x, y in dots_of(im)], round(font.getlength(c))

    missing = glyph("\ue123")
    out = [f"0 {missing[1]} {boxes(missing[0])}"]
    for n in [*range(32, 127), *range(160, 0x250), *range(0x1EA0, 0x1F00), *range(0x2010, 0x2027), 0x20AB]:
        g = glyph(chr(n))
        if g != missing:
            out.append(f"{n} {g[1]} {boxes(g[0])}")
    return out


ICONS = [
    "....##.... ....##.... ....##.... ....##.... ########## ########## ....##.... ....##.... ....##.... ....##....",
    "....##.... ....##.... ....##.... .########. ..######.. ...####... ....##.... ##......## ##......## ##########",
    "##........ ####...... ######.... ########.. ########## ########## ########.. ######.... ####...... ##........",
    "####...... #####..... ########## ########## #........# ########## ########## ########## ########## ##########",
    "##......## ###....### .###..###. ..######.. ...####... ...####... ..######.. .###..###. ###....### ##......##",
]


def art(logo_file):
    # 1 and 2 are the cream and the slate part of NoirEngine's logo, 3 is Noice's cat, then the icons.
    logo = Image.open(logo_file).convert("RGB")
    logo = logo.resize((logo.width // 8, logo.height // 8), 0)
    logo = logo.crop(logo.convert("L").point(lambda v: 255 if v > 40 else 0).getbbox())
    cat = Image.open(HERE / "assets/logo/noice_logo.png").convert("RGB").resize((112, 112), 0).crop((38, 18, 80, 70))
    out = []
    for n, (image, color) in enumerate([(logo, CREAM), (logo, SLATE), (cat, CREAM)], 1):
        out.append(f"{n} {image.width} {boxes(dots_of(image, color))}")
    for n, icon in enumerate(ICONS, 4):
        out.append(f"{n} 10 " + boxes([(x, y) for y, r in enumerate(icon.split()) for x, c in enumerate(r) if c == "#"]))
    return out


for name, lines in [("source/letters.txt", letters(sys.argv[1])), ("manager/art.txt", art(sys.argv[2]))]:
    (HERE / name).write_text("\n".join(lines) + "\n", encoding="ascii", newline="\n")
    print(name, len(lines), "lines")

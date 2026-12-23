"""Writes libraries/noice/letters.txt: the pixel font as boxes that Noira can draw.

    python tools/pixels.py ark-pixel-12px-proportional-latin.otf
    python tools/pixels.py path/to/ark-pixel-font/assets/glyphs/12

The second line adds Greek, Cyrillic and signs from the pictures of github.com/TakWolf/ark-pixel-font, and those of
tools/signs.txt. Needs Pillow. Each line is `number width boxes`. A box is four characters: its left, top, width and height, each plus 35.
The font is Ark Pixel, and libraries/noice/letters-license.txt is its license. A program can have shapes of its own in the same
form, see `pixel_letters` in libraries/noice/pixel.na.
"""
import sys
from pathlib import Path

from PIL import Image, ImageDraw, ImageFont

HERE = Path(__file__).resolve().parent.parent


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


def dots_of(image):
    p = image.load()
    return [(x, y) for y in range(image.height) for x in range(image.width) if p[x, y]]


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


# Greek, Cyrillic, small digits, arrows, keys, players, boxes, shapes, weather, chess, cards, dice and music.
SIGNS = [*range(0x370, 0x500), 0x2030, 0x2032, 0x2033, 0x203B, *range(0x2070, 0x209D), 0x2103, 0x2109, 0x2116, 0x2122, 0x2126,
         *range(0x2153, 0x215F), *range(0x2160, 0x216C), *range(0x2190, 0x219A), 0x21A9, 0x21AA, 0x21B5, 0x21BA, 0x21BB,
         0x21C4, 0x21C5, 0x21D0, 0x21D1, 0x21D2, 0x21D3, 0x21D4, 0x21E7, 0x2318, 0x231A, 0x231B, *range(0x23CE, 0x23D0),
         *range(0x23E9, 0x2400), *range(0x2460, 0x2474), 0x2500, 0x2502, 0x250C, 0x2510, 0x2514, 0x2518, 0x251C, 0x2524, 0x252C,
         0x2534, 0x253C, *range(0x2550, 0x2552), 0x2554, 0x2557, 0x255A, 0x255D, 0x2560, 0x2563, 0x2566, 0x2569,
         *range(0x256C, 0x2574), *range(0x2580, 0x25A2), *range(0x25AA, 0x25AC), *range(0x25B2, 0x25C8), *range(0x25C9, 0x25D8),
         *range(0x25E2, 0x25E7), 0x25EF, *range(0x25FB, 0x25FF), *range(0x2600, 0x2604), 0x2605, 0x2606, 0x260E, 0x2610, 0x2611,
         0x2612, 0x2615, 0x2620, 0x262F, 0x2630, *range(0x2639, 0x263F), 0x2640, 0x2642, *range(0x2654, 0x2670),
         *range(0x2680, 0x2686), 0x2690, 0x2691, 0x2693, 0x2694, 0x2699, 0x26AA, 0x26AB, 0x26D4, 0x2708, 0x2709]


def from_pictures(folder):
    """Those of the letters are 18 high and begin a row higher than here, and signs are 12 high and begin at the third row."""
    files = {}
    for kind in ("common", "proportional"):
        for file in (Path(folder) / "cmap" / kind).glob("*/*.png"):
            if " " not in file.stem:
                files[int(file.stem, 16)] = file
    out = {}
    for n in SIGNS:
        if n in files:
            im = Image.open(files[n]).convert("RGBA").getchannel("A").point(lambda a: 255 * (a > 127))
            down = -1 if im.height == 18 else 2
            assert im.height in (12, 18), files[n]
            out[n] = (im.width, [(x, y + down) for x, y in dots_of(im)])
    return out


def drawn_here():
    out, n = {}, 0
    for line in (HERE / "tools/signs.txt").read_text(encoding="ascii").splitlines():
        if line[:1] == "#" and " " in line:
            continue
        if " " in line:
            number, width, row = line.split()
            n, y = int(number, 16), int(row)
            out[n] = (int(width), [])
        else:
            out[n][1].extend((x, y) for x, c in enumerate(line) if c == "#")
            y += 1
    return out


TARGET = HERE / "libraries/noice/letters.txt"
if Path(sys.argv[1]).is_dir():
    lines = {int(line.split()[0]): line for line in TARGET.read_text(encoding="ascii").splitlines()}
    for n, (width, dots) in {**from_pictures(sys.argv[1]), **drawn_here()}.items():
        lines.setdefault(n, f"{n} {width} {boxes(dots)}")
    lines = [lines[n] for n in sorted(lines)]
else:
    lines = letters(sys.argv[1])
TARGET.write_text("\n".join(lines) + "\n", encoding="ascii", newline="\n")
print(len(lines), "letters")

#!/usr/bin/env python3
"""Generate separate hand-held prop sprites for ModularCharacterV2.

Each prop is drawn "head up" in a 32x32 source with a grip pivot, then turned
into a 6x4 sheet of 64x64 cells (24 angles, 15 deg clockwise steps, grip at the
cell centre) -- the same layout as res://assets/rig/weapons/*_hand_rot.png, so
the runtime places it on the hand anchor exactly like a real weapon.
Rotation uses EPX (Scale2x) twice before nearest sampling to keep lines clean.

Run:  python3 godot/tools/gen_v2_props.py [preview.png]
"""
import sys
from pathlib import Path
from PIL import Image

OUT = Path(__file__).resolve().parent.parent / "assets/rig_3d_v2/props"

PAL = {
    "O": (42, 30, 30), "W": (176, 122, 72), "w": (122, 80, 48),
    "I": (214, 222, 230), "i": (150, 162, 176), "d": (86, 96, 108),
    "B": (232, 200, 112), "b": (170, 132, 60), "R": (184, 74, 58),
    "G": (150, 220, 236), "g": (70, 140, 184), "P": (226, 80, 80), "p": (160, 40, 56),
    "C": (196, 150, 96), "H": (255, 255, 255),
}


def canvas():
    return [[None] * 32 for _ in range(32)]


def rect(c, x0, y0, x1, y1, k):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            c[y][x] = k


def shaft(c, y0, y1):
    rect(c, 15, y0, 15, y1, "W")
    rect(c, 16, y0, 16, y1, "w")


def hammer():
    c = canvas()
    shaft(c, 14, 26)
    rect(c, 12, 9, 20, 9, "I")
    rect(c, 12, 10, 20, 11, "i")
    rect(c, 12, 12, 20, 12, "d")
    rect(c, 12, 9, 12, 12, "d")
    rect(c, 15, 13, 16, 13, "R")
    return c, (16, 24)


def hoe():
    c = canvas()
    shaft(c, 7, 29)
    rect(c, 10, 5, 14, 5, "I")
    rect(c, 10, 6, 14, 7, "i")
    rect(c, 10, 8, 14, 8, "d")
    rect(c, 15, 5, 16, 6, "d")
    return c, (16, 26)


def broom():
    c = canvas()
    shaft(c, 14, 29)
    rect(c, 13, 12, 19, 13, "R")
    rows = [(3, 11, 21), (4, 11, 21), (5, 11, 21), (6, 12, 20), (7, 12, 20),
            (8, 12, 20), (9, 13, 19), (10, 13, 19), (11, 13, 19)]
    for y, x0, x1 in rows:
        for x in range(x0, x1 + 1):
            c[y][x] = "B" if (x % 2 == 0) else "b"
    return c, (16, 27)


def potion():
    c = canvas()
    rect(c, 15, 13, 17, 14, "C")
    rect(c, 15, 15, 17, 16, "G")
    rect(c, 13, 17, 19, 23, "G")
    rect(c, 13, 19, 19, 23, "P")
    rect(c, 13, 23, 19, 23, "p")
    rect(c, 19, 18, 19, 22, "g")
    c[18][14] = "H"
    c[19][14] = "H"
    return c, (16, 20)


PROPS = {"hammer": hammer, "hoe": hoe, "broom": broom, "potion": potion}


def to_image(c):
    im = Image.new("RGBA", (32, 32), (0, 0, 0, 0))
    px = im.load()
    for y in range(32):
        for x in range(32):
            if c[y][x]:
                px[x, y] = PAL[c[y][x]] + (255,)
    # 1px outline around every filled pixel (4-neighbourhood).
    out = im.copy()
    op = out.load()
    for y in range(32):
        for x in range(32):
            if px[x, y][3]:
                continue
            for dx, dy in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                nx, ny = x + dx, y + dy
                if 0 <= nx < 32 and 0 <= ny < 32 and px[nx, ny][3]:
                    op[x, y] = PAL["O"] + (255,)
                    break
    return out


def epx(im):
    w, h = im.size
    src = im.load()
    out = Image.new("RGBA", (w * 2, h * 2))
    dst = out.load()

    def g(x, y):
        return src[min(max(x, 0), w - 1), min(max(y, 0), h - 1)]

    for y in range(h):
        for x in range(w):
            p = src[x, y]
            a, b, c, d = g(x, y - 1), g(x + 1, y), g(x - 1, y), g(x, y + 1)
            e1 = a if (c == a and c != d and a != b) else p
            e2 = b if (a == b and a != c and b != d) else p
            e3 = c if (d == c and d != b and c != a) else p
            e4 = d if (b == d and b != a and d != c) else p
            dst[2 * x, 2 * y] = e1
            dst[2 * x + 1, 2 * y] = e2
            dst[2 * x, 2 * y + 1] = e3
            dst[2 * x + 1, 2 * y + 1] = e4
    return out


def rot_sheet(src, grip):
    cell = Image.new("RGBA", (64, 64), (0, 0, 0, 0))
    cell.alpha_composite(src, (32 - grip[0], 32 - grip[1]))
    big = epx(epx(cell))  # 256x256, grip at (128,128)
    sheet = Image.new("RGBA", (6 * 64, 4 * 64), (0, 0, 0, 0))
    for i in range(24):
        r = big.rotate(-15 * i, resample=Image.NEAREST, center=(128, 128))
        small = Image.new("RGBA", (64, 64))
        rp, sp = r.load(), small.load()
        for y in range(64):
            for x in range(64):
                v = rp[x * 4 + 1, y * 4 + 1]
                sp[x, y] = v if v[3] >= 128 else (0, 0, 0, 0)
        sheet.alpha_composite(small, ((i % 6) * 64, (i // 6) * 64))
    return sheet


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    previews = []
    for name, fn in PROPS.items():
        c, grip = fn()
        src = to_image(c)
        src.save(OUT / f"prop_{name}_src.png")
        sheet = rot_sheet(src, grip)
        sheet.save(OUT / f"prop_{name}_hand_rot.png")
        previews.append(sheet)
        print("prop", name, "grip", grip)
    if len(sys.argv) > 1:
        pv = Image.new("RGBA", (384, 256 * len(previews)), (58, 74, 60, 255))
        for i, s in enumerate(previews):
            pv.alpha_composite(s, (0, 256 * i))
        pv.resize((pv.width * 2, pv.height * 2), Image.NEAREST).save(sys.argv[1])


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Gambar ladang MC di Desa Lumina: tanah guludan, tahap tumbuh, rumput liar, gembor, ikon sayur.

Hasil (assets/art/props/farm/):
  farm_soil_ridge.png  4 petak x 2 baris (kering, basah), tiap petak 48x36
  farm_crops.png       kolom: benih, tunas, sedang, matang; baris: wortel, kol; tiap kotak 16x16
  farm_weeds.png       3 kotak 16x16: rumput A, rumput B, batu
  farm_can.png         2 kotak 28x28: gembor tegak, gembor menuang (titik pegang di tengah)
  farm_seed.png        genggaman benih
  wood_log.png         potongan kayu hasil tebangan
dan ikon tas assets/art/ui/ic_item_{carrot,cabbage}.png.

Jalankan dari folder godot/: python3 tools/gen_farm_art.py
"""
import math
import random
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "assets/art/props/farm"
HI, MD, LO, FU = (176, 124, 80), (146, 98, 62), (116, 74, 48), (84, 52, 36)
PAL = {
    "k": (27, 58, 28), "g": (58, 128, 48), "l": (106, 178, 68), "h": (156, 214, 92),
    "o": (232, 124, 40), "b": (88, 52, 30), "s": (172, 120, 74),
    "O": (44, 40, 52), "m": (126, 142, 160), "H": (188, 204, 216), "D": (84, 98, 118), "B": (214, 164, 72),
    "1": (62, 40, 28), "2": (120, 80, 50), "3": (156, 108, 68), "4": (214, 176, 120), "5": (236, 208, 156),
    "r": (150, 142, 132), "R": (178, 170, 158), "e": (92, 84, 80),
}
SEED = ["..ss......ss..", ".sssb....sssb.", ".bbbb....bbbb."]
CARROT = [
    SEED,
    ["k..k....", "lk.lk...", ".lgl..k.", "..g..lkl", "..g...g."],
    ["...k..k..k..", ".kglkklkklk.", ".lkglglglkg.", "k.lgglglgk.k", "lkglgglglgkl", ".kkglgglgkk.",
     "...kgggk....", "....kok....."],
]
CABBAGE = [
    SEED,
    [".kk..kk.", "klgkkglk", ".kglhgk.", "..kggk.."],
    ["...kkkkk....", "..kglhlgk...", ".kglhhhlgk..", "kglgllglgkk.", "kgglhhlggk..", ".kkggggkk...",
     "...kkkk....."],
]
STONE = [".eeee.", "eRRrre", "eRrrre", ".eeee."]
CAN = ["..OOOOO.......", "..O...O.....OO", ".OOOOOOOO..OBO", ".OHHmmmDO.OBO.", ".OHmmmmDOOmO..", ".OHmmmmDmmO...",
       ".OHmmmmDOO....", ".OmmmmDDO.....", ".OOOOOOOO....."]

LOG = ["..1111111111..", ".1333333331441", "13223322334541", "12222222224541", ".1222222221441", "..1111111111.."]


def sprite(rows, size=None):
    w, h = max(map(len, rows)), len(rows)
    im = Image.new("RGBA", size or (w, h))
    ox, oy = ((size[0] - w) // 2, size[1] - 2 - h) if size else (0, 0)
    for y, row in enumerate(rows):
        for x, c in enumerate(row):
            if c in PAL:
                im.putpixel((ox + x, oy + y), PAL[c] + (255,))
    return im


def noise(seed, n, amp, step):
    r = random.Random(seed)
    k = [r.uniform(-amp, amp) for _ in range(n // step + 3)]
    return [k[i // step] * (1 - (i % step) / step) + k[i // step + 1] * (i % step) / step for i in range(n)]


def ridge_bed(w, h, seed):
    """Petak w x h ubin: tiap baris satu guludan memanjang dengan bekas mata cangkul."""
    width, height = w * 16, h * 16 + 4
    r = random.Random(seed)
    top, bot, left, right = [noise(seed + i, width + height, 0.9, 5) for i in range(4)]
    m = set()
    for y in range(height):
        for x in range(width):
            dx = min(x - 0.6 - left[y], width - 1.6 - x - right[y])
            dy = min(y - 0.8 - top[x], height - 1.8 - y - bot[x])
            if dx >= 0 and dy >= 0 and (dx >= 4 or dy >= 4 or (4 - dx) ** 2 + (4 - dy) ** 2 <= 17):
                m.add((x, y))
    im = Image.new("RGBA", (width, height))
    p = im.load()
    order = sorted(m, key=lambda q: (q[1], q[0]))
    for q in order:
        p[q] = LO + (255,)
    for _ in range(width * height // 14):
        x, y = r.randrange(width - 1), r.randrange(height)
        if (x, y) in m and (x + 1, y) in m:
            p[x, y] = p[x + 1, y] = r.choice([FU, FU, MD]) + (255,)
    for x, y in order:
        if (x, y - 1) not in m or (x - 1, y) not in m:
            p[x, y] = FU + (255,)
        elif (x, y + 1) not in m or (x + 1, y) not in m:
            p[x, y] = LO + (255,)
    for j in range(h):
        cx, cy, rx, ry, ph = w * 8 - 0.5, j * 16 + 10.5, w * 8 - 2.6, 5.6, r.uniform(0, 6)
        for x, y in order:
            u, v = (x - cx) / rx, (y - cy) / ry
            if abs(v) > 2:
                continue
            a = math.atan2(v, u)
            q = (abs(u) ** 5 + abs(v) ** 5) ** 0.2 + 0.05 * math.sin(a * 9 + ph) + 0.04 * math.sin(a * 19 + ph * 2)
            if q < 1:
                t = v + 0.16 * math.sin(x * 0.9 + ph) + 0.1 * math.sin(x * 2.1)
                p[x, y] = (HI if t < -0.35 else MD if t < 0.38 else LO) + (255,)
            elif q < 1.28 and v > 0:
                p[x, y] = FU + (255,)
        for i in range(w * 3):
            x = int(3 + i * 5.2 + r.uniform(-1, 1))
            for k in range(r.choice([3, 4, 5])):
                q = (x - k // 2, int(cy) - 3 + k)
                if q in m and x < width - 4:
                    p[q] = LO + (255,)
                q = (q[0] + 1, q[1])
                if q in m and k < 2 and x < width - 4:
                    p[q] = HI + (255,)
    return im


def wet(im):
    o = im.copy()
    p = o.load()
    for y in range(o.height):
        for x in range(o.width):
            r, g, b, a = p[x, y]
            p[x, y] = (int(r * 0.66), int(g * 0.64), int(b * 0.74), a)
    return o


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    soil = Image.new("RGBA", (192, 72))
    for n in range(4):
        bed = ridge_bed(3, 2, n * 31 + 4)
        soil.paste(bed, (n * 48, 0))
        soil.paste(wet(bed), (n * 48, 36))
    soil.save(OUT / "farm_soil_ridge.png")

    crops = Image.new("RGBA", (64, 32))
    for row, (name, stages) in enumerate((("carrot", CARROT), ("cabbage", CABBAGE))):
        ripe = Image.open(ROOT / f"assets/art/props/crop_{name}.png").convert("RGBA")
        for col, rows in enumerate(stages):
            crops.paste(sprite(rows, (16, 16)), (col * 16, row * 16))
        crops.paste(ripe, (48, row * 16))
        icon = Image.new("RGBA", (24, 24))  # sama dengan ikon barang lain, piksel tidak diregangkan
        icon.paste(ripe, (4, 4))
        icon.save(ROOT / f"assets/art/ui/ic_item_{name}.png")
    crops.save(OUT / "farm_crops.png")

    weeds = Image.new("RGBA", (48, 16))
    for i, rows in enumerate((CARROT[1], CABBAGE[1], STONE)):
        weeds.paste(sprite(rows, (16, 16)), (i * 16, 0))
    weeds.save(OUT / "farm_weeds.png")

    # Gagang gembor (x=4, y=0) diletakkan tepat di tengah kotak supaya menempel di kepalan.
    base = Image.new("RGBA", (36, 36))
    base.paste(sprite(CAN), (14, 18))
    pour = base.rotate(-28, resample=Image.NEAREST, center=(18, 18))
    can = Image.new("RGBA", (56, 28))
    can.paste(base.crop((4, 4, 32, 32)), (0, 0))
    can.paste(pour.crop((4, 4, 32, 32)), (28, 0))
    can.save(OUT / "farm_can.png")
    sprite(["sbs", ".s."]).save(OUT / "farm_seed.png")
    sprite(LOG).save(OUT / "wood_log.png")


if __name__ == "__main__":
    main()

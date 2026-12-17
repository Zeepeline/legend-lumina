"""Aset api liar untuk game (piksel keras, alpha 0/255, tanpa hitam murni). Pakai: python3 buat.py [lembar_periksa.png]
Keluaran: godot/assets/art/vfx/wildfire/
hangus.png      16x16, 16 mask tetangga (N=1 E=2 S=4 W=8) x 9 baris: membara/abu/tumbuh, masing-masing 3 varian
api_rumput.png  16x24, 8 frame x 3 varian      api_pohon.png  24x32, 8 frame x 2 varian
pohon_<nama>.png  satu berkas per pohon medan terbuka: 8 tahap (layu -> gosong), lalu kolom 9 = arang dingin
"""
import math, pathlib, random
from PIL import Image
root = pathlib.Path(__file__).parents[3] / "godot/assets/art"
nature = root / "nature"; here = root / "vfx/wildfire"
H = lambda s: tuple(int(s[i:i+2], 16) for i in (0, 2, 4)) + (255,)
CHAR = [H(c) for c in ("3a2a30", "4b383a", "5f4a46", "7c6a62", "a2948a")]      # arang -> abu
SINGE = [H(c) for c in ("6b5a2a", "9a7f2e", "c7b03e")]                            # rumput kering di tepi
HOT = [H(c) for c in ("8e2a1c", "dd4a1c", "ff8c22", "ffc940", "fff0a6")]
LEAF = [H(c) for c in ("2b843a", "46ad3a", "9bdc55")]

def noise(x, y, s=0):
    n = (x * 374761393 + y * 668265263 + s * 982451653) & 0xffffffff
    n = ((n ^ (n >> 13)) * 1274126177) & 0xffffffff
    return ((n ^ (n >> 16)) & 0xffff) / 65535

# ---------- rumput hangus ----------
def scorch_depth(x, y, mask, v):
    """Jarak ke tepi yang belum hangus, dengan tepi bergerigi seperti helai rumput."""
    d = 99.0
    if not mask & 1: d = min(d, y - 0.6 - 4.2 * noise(x // 3, 0, v) - (x % 3 == 0) * 1.0)
    if not mask & 4: d = min(d, 15 - y - 0.2 - 3.4 * noise(x // 3, 1, v))
    if not mask & 8: d = min(d, x - 0.2 - 5.2 * noise(y // 3, 2, v) - noise(y, 6, v))
    if not mask & 2: d = min(d, 15 - x - 0.2 - 5.2 * noise(y // 3, 3, v) - noise(y, 7, v))
    for a, b, cx, cy in ((1, 8, 5, 5), (1, 2, 10, 5), (4, 8, 5, 10), (4, 2, 10, 10)):  # sudut membulat
        if not mask & a and not mask & b and (x < 6 if cx == 5 else x > 9) and (y < 6 if cy == 5 else y > 9):
            d = min(d, 4.4 - math.hypot(x - cx, y - cy))
    return d

def scorch(mask, v, state):
    im = Image.new("RGBA", (16, 16)); px = im.load(); rnd = random.Random(mask * 31 + v * 7 + state)
    for y in range(16):
        for x in range(16):
            d = scorch_depth(x, y, mask, v)
            if d < 0: continue
            if d < 1: px[x, y] = SINGE[2 if noise(x, y, v) > .5 else 1]; continue
            if d < 2: px[x, y] = SINGE[0]; continue
            n = noise(x // 3, y // 2, v + 9)
            px[x, y] = CHAR[1] if n < .62 else (CHAR[2] if n < .9 else CHAR[0])
    solid = lambda x, y: 0 <= x < 16 and 0 <= y < 16 and scorch_depth(x, y, mask, v) >= 2
    for _ in range(5):  # sisa helai gosong
        x, y, h = rnd.randrange(1, 15), rnd.randrange(4, 15), rnd.choice((2, 3))
        if solid(x, y) and solid(x, y - h):
            for k in range(h): px[x, y - k] = CHAR[0]
            px[x + (1 if x < 15 else 0), y] = CHAR[2]
    for _ in range(4 if state != 0 else 2):  # serpih abu
        x, y = rnd.randrange(1, 14), rnd.randrange(2, 15)
        if solid(x, y) and solid(x + 1, y): px[x, y] = CHAR[4]; px[x + 1, y] = CHAR[3]
    if state == 0:  # masih membara
        for _ in range(6):
            x, y = rnd.randrange(1, 15), rnd.randrange(2, 15)
            if solid(x, y):
                px[x, y] = HOT[rnd.choice((2, 3))]
                for a, b in ((1, 0), (-1, 0), (0, 1)):
                    if solid(x + a, y + b) and rnd.random() < .6: px[x + a, y + b] = HOT[rnd.choice((0, 1))]
    if state == 2:  # tunas baru
        for _ in range(8):
            x, y = rnd.randrange(1, 14), rnd.randrange(3, 15)
            if solid(x, y): px[x, y] = LEAF[0]; px[x, y - 1] = LEAF[1]; px[x + 1, y - 1 - (rnd.random() < .5)] = LEAF[2]
    return im

sheet = Image.new("RGBA", (256, 160))  # baris ke-10: percikan hangus kecil untuk sel di sebelahnya
for state in range(3):
    for v in range(3):
        for mask in range(16): sheet.paste(scorch(mask, v, state), (mask * 16, (state * 3 + v) * 16))
rnd = random.Random(5)
for i in range(16):
    im = Image.new("RGBA", (16, 16)); px = im.load()
    for _ in range(rnd.choice((1, 2, 2, 3))):
        cx, cy, rx, ry = rnd.randrange(3, 13), rnd.randrange(3, 13), rnd.uniform(1.2, 3.4), rnd.uniform(1, 2)
        for y in range(16):
            for x in range(16):
                d = math.hypot((x - cx) / rx, (y - cy) / ry) + .35 * noise(x, y, i)
                if d < 1: px[x, y] = CHAR[1]
                elif d < 1.45 and not px[x, y][3]: px[x, y] = SINGE[rnd.choice((0, 1, 1))]
    sheet.paste(im, (i * 16, 144))
sheet.save(here / "hangus.png", optimize=True)

# semak gosong: siluet semak asli, separuh atas rontok
t = Image.open(nature / "grass_tuft_spring.png").convert("RGBA"); sp = t.load(); im = Image.new("RGBA", t.size); px = im.load()
low = max(y for y in range(t.height) for x in range(t.width) if sp[x, y][3])
for x in range(t.width):
    top = low - 3 - int(7 * noise(x // 2, 3, 1))
    for y in range(t.height):
        c = sp[x, y]
        if c[3] and y >= top:
            l = (c[0] + c[1] * 2 + c[2]) / 4
            px[x, y] = HOT[1] if y == top and noise(x, 8) > .78 else CHAR[0 if l < 70 else 1 if l < 120 else 2 if l < 165 else 3]
im.save(here / "semak_gosong.png", optimize=True)

# rumput yang ditebas: tunggul helai pendek, tepi sama bergeriginya
STUB = [H(c) for c in ("6f9c3a", "a9c552", "cfd67c")]
sheet = Image.new("RGBA", (256, 48))
for v in range(3):
    for mask in range(16):
        im = Image.new("RGBA", (16, 16)); px = im.load(); rnd = random.Random(mask + v * 99)
        for y in range(16):
            for x in range(16):
                if scorch_depth(x, y, mask, v) >= 0: px[x, y] = STUB[1]
        for _ in range(16):
            x, y = rnd.randrange(16), rnd.randrange(1, 16)
            if px[x, y][3] and px[x, y - 1][3]: px[x, y] = STUB[0]; px[x, y - 1] = STUB[2]
        sheet.paste(im, (mask * 16, v * 16))
sheet.save(here / "tebas.png", optimize=True)

# ---------- lidah api ----------
def flame(w, h, f, v, tongues):
    im = Image.new("RGBA", (w, h)); px = im.load(); ph = f / 8 * math.tau
    heat = [[0.0] * w for _ in range(h)]
    for i, (cx, width, height, sh) in enumerate(tongues):
        a = ph + sh + v * 1.7; top = height * (.82 + .18 * math.sin(a))
        for y in range(h):
            u = (h - 1 - y) / top
            if u > 1: continue
            r = width * (1 - u) ** .75 * (.72 + .5 * math.sin(min(1, u * 1.5 + .25) * math.pi))
            c = cx + math.sin(a * 1 + u * 4.2) * 1.7 * u * (width / 4)
            for x in range(w):
                k = 1 - abs(x - c) / max(r, .01)
                if k > 0: heat[y][x] = max(heat[y][x], min(1, k * .85 + .22) * (1 - u * .55))
    for y in range(h):
        for x in range(w):
            t = heat[y][x]
            if t > 0: px[x, y] = HOT[0 if t < .24 else 1 if t < .42 else 2 if t < .62 else 3 if t < .82 else 4]
    for k in range(2):  # percik yang lepas
        u = (f / 8 + k * .5 + v * .3) % 1; x = int(w * (.3 + .4 * noise(k, v, 5)) + math.sin(ph + k * 2) * 2); y = int(h * .45 * (1 - u))
        if 0 <= x < w and y < h and px[x, y][3] == 0: px[x, y] = HOT[3 if u < .5 else 1]
    return im

def flames(name, w, h, variants):
    s = Image.new("RGBA", (w * 8, h * len(variants)))
    for v, t in enumerate(variants):
        for f in range(8): s.paste(flame(w, h, f, v, t), (f * w, v * h))
    s.save(here / name, optimize=True)
flames("api_rumput.png", 16, 24, [
    [(4.5, 3.2, 13, 0), (10.5, 3.6, 18, 2.1)],
    [(5.5, 3.8, 19, 1.2), (12, 2.6, 11, 3.6)],
    [(3.5, 2.6, 10, .6), (8.5, 3.4, 15, 2.7), (13, 2.2, 9, 4.4)]])
flames("api_pohon.png", 24, 32, [
    [(8, 5.2, 21, 0), (15.5, 5.6, 28, 2.1)],
    [(11.5, 6.4, 29, 1.4), (5, 3.4, 15, 3.5), (19, 3.2, 17, 5)]])

# ---------- pohon ----------
def is_wood(c): return c[0] > c[1]
def bare(src, seed, canopy):
    """Batang asli diarangkan, tajuk diganti ranting gundul."""
    W, HT = src.size; im = Image.new("RGBA", src.size); px = im.load(); sp = src.load(); rnd = random.Random(seed)
    # di bawah baris `canopy` hijau hanya garis tepi batang dan lumut akar
    wood = set()
    for y in range(canopy - 1, HT):
        for x in range(W):
            if sp[x, y][3]: wood.add((x, y))
    row = [x for x, y in wood if y == canopy + 3]; x0 = sum(row) / len(row)
    def limb(x, y, ang, ln, r, depth):
        n = int(ln)
        for i in range(n):
            ang += rnd.uniform(-.11, .11) + (-math.pi / 2 - ang) * .035
            x += math.cos(ang); y += math.sin(ang); rr = max(.5, r * (1 - .45 * i / n))
            for a in range(-3, 4):
                for b in range(-2, 3):
                    if math.hypot(a, b) <= rr - .05: wood.add((round(x + a), round(y + b)))
            if depth < 2 and i > n * .25 and i % (9 if depth == 0 else 7) == 4:
                s = 1 if (i // 7 + depth + seed) % 2 else -1
                limb(x, y, ang + s * rnd.uniform(.65, .95), ln * rnd.uniform(.34, .46), rr * .62, depth + 1)
    limb(x0, canopy + 2, -math.pi / 2, canopy * .74, 2.3, 0)
    inside = lambda x, y: 1 <= x < W - 1 and 2 <= y < HT and all(sp[x + a, y][3] for a in (-1, 1)) and sp[x, y - 1][3]
    wood = {(x, y) for x, y in wood if y > canopy or inside(x, y)}  # ranting tidak menembus siluet tajuk
    seen, todo = set(), [(round(x0), canopy + 2)]
    while todo:  # buang potongan ranting yang terlepas
        x, y = todo.pop()
        if (x, y) in seen or (x, y) not in wood: continue
        seen.add((x, y)); todo += [(x + a, y + b) for a in (-1, 0, 1) for b in (-1, 0, 1)]
    wood = {q for q in wood if q in seen or q[1] > canopy}
    for x, y in wood:
        l, r = (x - 1, y) in wood, (x + 1, y) in wood
        c = CHAR[3] if not l and r else CHAR[0] if not r else (CHAR[2] if noise(x, y // 3, seed) > .7 else CHAR[1])
        px[x, y] = c
    for x, y in wood:  # garis tepi gelap hangat, bukan hitam
        for a, b in ((1, 0), (-1, 0), (0, -1), (0, 1)):
            q = (x + a, y + b)
            if 0 <= q[0] < W and 0 <= q[1] < HT and px[q][3] == 0: px[q] = H("2c1f26")
    return im, wood

def toned(c, k):
    """Daun hijau -> kuning kering -> jingga gosong."""
    l = (c[0] * .3 + c[1] * .59 + c[2] * .11) / 255
    dry = [H(s) for s in ("4a3320", "7a5526", "ab7d30", "d0a544")]; burn = [H(s) for s in ("43252a", "74321f", "ad4a1e", "e07a26")]
    i = 0 if l < .2 else 1 if l < .33 else 2 if l < .45 else 3
    return dry[i] if k < 2 else burn[i]

TREES = {}  # nama -> baris tajuk terbawah
for base, full, young in (("tree_tall", 80, 60), ("tree_tall_dark", 90, 66)):
    TREES |= {f"{base}{v}_sheet": full for v in ("", "_v2", "_v3", "_v4")} | {f"{base}_young_sheet": young}
for v, (name, canopy) in enumerate(TREES.items()):
    sheet = Image.open(nature / f"{name}.png").convert("RGBA"); W, HT = sheet.width // 8, sheet.height
    base, wood = bare(sheet.crop((0, 0, W, HT)), v + 3, canopy); out = Image.new("RGBA", (W * 9, HT))
    for s in range(9):
        src = sheet.crop((s % 8 * W, 0, s % 8 * W + W, HT)); sp = src.load()
        if s == 0: out.paste(src, (0, 0)); continue
        im = base.copy(); px = im.load(); gone = (s - 2) / 5  # tahap 3..7 daun habis dari bawah ke atas
        if s < 8:
            for y in range(HT):
                for x in range(W):
                    c = sp[x, y]
                    if not c[3]: continue
                    if y > canopy:
                        if s < 3: px[x, y] = c
                        continue
                    if "dark" in name: lit = tuple(min(255, round(q * 1.35)) for q in c[:3]) + (255,)  # daun hutan lebih gelap
                    else: lit = c
                    key = .62 * noise(x // 4, y // 4, v) + .18 * noise(x // 2, y // 2, v + 4) + .2 * (1 - y / (canopy + 10))
                    front = key + .1
                    if front < gone: continue
                    stage = 1 if s == 1 and noise(x // 5, y // 5, v + 2) > .45 else (0 if s == 1 else 1 if s == 2 and noise(x // 5, y // 5, v + 2) < .5 else 2)
                    px[x, y] = HOT[2 if noise(x, y) > .5 else 3] if s > 2 and front - gone < .045 else (c if stage == 0 else toned(lit, stage))
            rnd = random.Random(v * 9 + s)
            for x, y in sorted(wood):
                if s >= 4 and rnd.random() < .035: px[x, y] = HOT[rnd.choice((1, 2, 3))]
        out.paste(im, (s * W, 0))
    out.save(here / f"pohon_{name}.png", optimize=True)

import sys
if len(sys.argv) > 1:  # lembar periksa
    S = Image.new("RGBA", (660 * 2, 145 * 5), (131, 203, 65, 255))
    for i, name in enumerate(TREES): S.alpha_composite(Image.open(here / f"pohon_{name}.png").convert("RGBA"), (i // 5 * 660, i % 5 * 145))
    S.save(sys.argv[1])

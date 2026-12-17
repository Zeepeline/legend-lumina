#!/usr/bin/env python3
"""Batu paving kecil jarang di jalan tanah Desa Lumina.

Membuat atlas transparan 128x128 (8x8 ubin, berulang mulus), TileSet-nya, lalu memasang layer
`GroundPaving` di village.tscn tepat di atas GroundTerrain dan di bawah GroundEdge.
GroundTerrain tidak diubah. Aman dijalankan ulang: layer lama diganti.

Jalankan dari folder godot/: python3 tools/gen_village_paving.py
"""
import base64
import math
import random
import re
import struct
from pathlib import Path

from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
PNG = "assets/art/ground/village_paving.png"
TRES = "maps/tilesets/village_paving.tres"
SCENE = ROOT / "maps/village.tscn"

SIZE = 128
TILES = SIZE // 16
COLS, ROWS = 20, 24  # makin besar = batu makin kecil
KEEP = 0.30  # porsi batu (0..1)
CLUMP = 0.45  # kecenderungan bergerombol (0..1)
GAP = 1.3  # lebar celah antar batu
SEED = 5
TONES = [(186, 172, 150), (176, 162, 142), (196, 181, 157), (168, 155, 138)]
DIRT, SHADE = (196, 153, 113), (88, 62, 46)
ROAD_START = (31, 10)  # sel di poros jalan utama; kebun & kandang tidak tersambung
EXT_ID = "village_paving"


def lerp(a, b, t):
    return tuple(int(round(a[i] + (b[i] - a[i]) * t)) for i in range(3))


def build_atlas():
    rnd = random.Random(SEED)
    dx, dy = SIZE / COLS, SIZE / ROWS
    waves = [(rnd.random() * 6.28, rnd.choice([1, 2, 3]), rnd.choice([1, 2, 3])) for _ in range(4)]
    stones = []
    for r in range(ROWS):
        for c in range(COLS):
            x = (c + 0.5 + (r % 2) * 0.5) * dx + rnd.uniform(-0.17, 0.17) * dx
            y = (r + 0.5) * dy + rnd.uniform(-0.13, 0.13) * dy
            n = sum(math.sin(p + 6.283 * (a * x + b * y) / SIZE) for p, a, b in waves) / 4
            keep = rnd.random() * (1 - CLUMP) + (0.5 - n * 0.75) * CLUMP < KEEP
            stones.append((x % SIZE, y % SIZE, keep, rnd.choice(TONES)))
    own = {}
    for y in range(SIZE):
        for x in range(SIZE):
            near = []
            for i, (a, b, _, _) in enumerate(stones):
                ex, ey = abs(x + 0.5 - a), abs(y + 0.5 - b)
                ex, ey = min(ex, SIZE - ex), min(ey, SIZE - ey)
                if ex < 2 * dx and ey < 2 * dy:
                    near.append((math.hypot(ex / dx, ey / dy) * dy, i))
            near.sort()
            if stones[near[0][1]][2] and near[1][0] - near[0][0] > GAP:
                own[x, y] = near[0][1]

    def at(x, y):
        return own.get((x % SIZE, y % SIZE))

    im = Image.new("RGBA", (SIZE, SIZE), (0, 0, 0, 0))
    px = im.load()
    for y in range(SIZE):
        for x in range(SIZE):
            i = at(x, y)
            if i is not None:
                up, left = at(x, y - 1) != i, at(x - 1, y) != i
                col = stones[i][3]
                if at(x, y + 1) != i or (at(x + 1, y) != i and not up):
                    col = lerp(col, (96, 78, 66), 0.30)
                elif up or left:
                    col = lerp(col, (255, 246, 226), 0.30)
                px[x, y] = col + (255,)
            elif at(x, y - 1) is not None:
                px[x, y] = lerp(DIRT, SHADE, 0.42) + (255,)
            elif any(at(x + a, y + b) is not None for a, b in ((1, 0), (-1, 0), (0, 1))):
                px[x, y] = lerp(DIRT, SHADE, 0.20) + (255,)
    return im


def used_tiles(im):
    return [(x, y) for y in range(TILES) for x in range(TILES)
            if im.crop((x * 16, y * 16, x * 16 + 16, y * 16 + 16)).getbbox()]


def road_cells(txt):
    block = re.search(r'\[node name="GroundTerrain"[^\]]*\]\n(.*?)\n\[', txt, re.S).group(1)
    raw = base64.b64decode(re.search(r'PackedByteArray\("([^"]*)"\)', block).group(1))
    dirt = set()
    for o in range(2, len(raw) - 11, 12):
        x, y, _, ax, ay, _ = struct.unpack_from("<hhHHHH", raw, o)
        if ay == 0 and 4 <= ax < 8:
            dirt.add((x, y))
    road, todo = set(), [ROAD_START]
    while todo:
        p = todo.pop()
        if p in dirt and p not in road:
            road.add(p)
            todo += [(p[0] + a, p[1] + b) for a, b in ((1, 0), (-1, 0), (0, 1), (0, -1))]
    return road


def main():
    im = build_atlas()
    im.save(ROOT / PNG)
    tiles = used_tiles(im)
    (ROOT / TRES).write_text(
        '[gd_resource type="TileSet" format=3]\n\n'
        f'[ext_resource type="Texture2D" path="res://{PNG}" id="1_paving"]\n\n'
        '[sub_resource type="TileSetAtlasSource" id="TileSetAtlasSource_paving"]\n'
        'texture = ExtResource("1_paving")\n'
        + "".join(f"{x}:{y}/0 = 0\n" for x, y in tiles)
        + '\n[resource]\nsources/0 = SubResource("TileSetAtlasSource_paving")\n')

    txt = SCENE.read_text()
    txt = re.sub(r'\[node name="GroundPaving"[^\]]*\]\n.*?\n(?=\[)', "", txt, flags=re.S)
    road = road_cells(txt)
    data = struct.pack("<H", 0)
    count = 0
    for x, y in sorted(road, key=lambda p: (p[1], p[0])):
        t = (x % TILES, y % TILES)
        if t in tiles:
            data += struct.pack("<hhHHHH", x, y, 0, t[0], t[1], 0)
            count += 1
    if f'id="{EXT_ID}"' not in txt:
        last = list(re.finditer(r"^\[ext_resource [^\n]*\n", txt, re.M))[-1].end()
        txt = txt[:last] + f'[ext_resource type="TileSet" path="res://{TRES}" id="{EXT_ID}"]\n' + txt[last:]
    node = ('[node name="GroundPaving" type="TileMapLayer" parent="."]\nz_index = -8\n'
            f'tile_map_data = PackedByteArray("{base64.b64encode(data).decode()}")\n'
            f'tile_set = ExtResource("{EXT_ID}")\n\n')
    pos = txt.index('[node name="GroundEdge" type="TileMapLayer"')
    SCENE.write_text(txt[:pos] + node + txt[pos:])
    print(f"jalan {len(road)} sel, paving {count} sel, {len(tiles)} ubin atlas")


if __name__ == "__main__":
    main()

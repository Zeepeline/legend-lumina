"""Upgrade godot/assets/art/ground/lumina_tileset.png ke Opsi A v4 (disetujui pemilik):
- Ukuran: 256x224 px (16 kolom x 14 baris @ 16x16 px) — 100% kompatibel mundur Baris 0..10.
- Rumput utama (Baris 0 kol 0..3): #83cb41 bersih & tenang ala referensi pemilik (0 noise kasar).
- Jalan tanah (Baris 0 kol 4..7), pasir, air, paving kota, salju, rawa, tebing batu, jembatan, dll: UTUH!
- Baris 2 (rumput atas tebing & bunga), Baris 3 (rumput pagar/tepi air), Baris 7 (dekor bunga/helai/semanggi),
  Baris 8 (bercak rumput & daun gugur), & Baris 10 (tanggul ladang): diselaraskan ke palet #83cb41/#46ad3a/#2b843a.
- Autotile tepi rumput 8-ARAH PENUH (47 state unik + 4 varian-1 sisi lurus untuk siklus organik 32 px!):
    * Baris 4  kol 1..15 : 4-arah murni (card=1..15, outer=0, varian 0)
    * Baris 11 kol 1..15 : Sudut luar murni (card=0, outer=1..15: NW=1, NE=2, SE=4, SW=8)
    * Baris 12 kol 0..11 : 1 sisi + sudut luar seberang (N:0..2, E:3..5, S:6..8, W:9..11)
    * Baris 12 kol 12..15: 4 sisi lurus varian-1 (N=12, E=13, S=14, W=15) untuk anti-ulang 32 px
    * Baris 13 kol 0..3  : Sudut dalam (2 sisi bersebelahan) + sudut luar seberang (NE+SW, ES+NW, SW+NE, WN+SE)
"""
import numpy as np
from PIL import Image

OUT = "godot/assets/art/ground/lumina_tileset.png"
T = 16

REF_GRASS_BASE = np.array([131, 203, 65], dtype=np.uint8)   # #83cb41
REF_GRASS_MID  = np.array([70, 173, 58], dtype=np.uint8)    # #46ad3a
REF_GRASS_DARK = np.array([43, 132, 58], dtype=np.uint8)    # #2b843a

# Bayangan tanah hangat alpha-blended (menyatu mulus di jalan cokelat #be9575, pasir, & bioma lain)
CAST_DARK = np.array([124, 70, 48, 152], dtype=np.uint8)
CAST_SOFT = np.array([154, 102, 70, 96], dtype=np.uint8)

CHAR_MAP = {
    "G": np.array([REF_GRASS_BASE[0], REF_GRASS_BASE[1], REF_GRASS_BASE[2], 255], dtype=np.uint8),
    "m": np.array([REF_GRASS_MID[0],  REF_GRASS_MID[1],  REF_GRASS_MID[2],  255], dtype=np.uint8),
    "d": np.array([REF_GRASS_DARK[0], REF_GRASS_DARK[1], REF_GRASS_DARK[2], 255], dtype=np.uint8),
    "D": CAST_DARK,
    "s": CAST_SOFT,
}
PRIO = {".": 0, "s": 1, "D": 2, "d": 3, "m": 4, "G": 5}

# =========================================================================
# HAND-PIXELLED 32-PX ORGANIC LEAF-CLUMP STRIPS (OPSI A v4 FINAL)
# =========================================================================

TOP_32 = [
    "GGGGGGGGGGGGGmGGGGGGGGGGGGmGGGGG",
    "GGmGGGGGGGGmmmmmGGGGmmGGmmmmGGGG",
    "GmmGGmmGGmmGGmGGmGGmmmmGGmGGmmGG",
    "mGGmmmmmGGmmGGGmmGGmmGGmmGGmmmGG",
    "mGDssdmmdmGGGGGmdmmddmmddGGmGGmd",
    ".ssDDddddmGGmdDssDsdddmdmGGmmDss",
    "..s..sDDddmDs..ss..sDDddmmss..s.",
    "......ss..ss........ss..ss......",
]

BOT_32 = [
    ".......ss..........ss...........",
    "..ss..sDDs...ss...sDDss...ss....",
    ".sDDssmmGDs.sDDs.sDmmGDs.sDDss..",
    "smGGmmmGGmsmmGGmsmGGGmGmsmGGmDs.",
    "mGGmGGmGGmmGGmGGmmGGmGGmmGGmGGmm",
    "GGmGGmmmGGmGGmmmGGmmmGGmmGGmmmGG",
    "GGGGmmmGGGGGmmGGGGmmGGGGGGmmGGGG",
    "GGGGGGmGGGGGGGGGGGGmGGGGGGGGGGGG",
]

LEFT_32 = [
    "GGmmdDs.",
    "GGGmmDs.",
    "GGGmGD..",
    "GGmmGD..",
    "GmmGGms.",
    "GGmmGGms",
    "GGGmGGds",
    "GGmmmdDs",
    "GGmddDs.",
    "GGmDs...",
    "GGmmDs..",
    "GmGGmD..",
    "GGmmGGs.",
    "GGmGGGds",
    "GGGmmdDs",
    "GGmmdDs.",
    "GGmmdDs.",
    "GGGmmD..",
    "GmGGmDs.",
    "GGmGGmds",
    "GGmmGGdD",
    "GmmGGmds",
    "GGGmmDs.",
    "GGmdDs..",
    "GGmD....",
    "GGmmDs..",
    "GGGmGDs.",
    "GGmGGms.",
    "GGmmGGds",
    "GGGmmdDs",
    "GGmmddDs",
    "GGmmdDs.",
]

RIGHT_32 = [
    ".sDdmGGG",
    ".sDmmGGG",
    "..DGmGGG",
    "..DGmmGG",
    ".smGGmmG",
    "smGGmmGG",
    "sdGGmGGG",
    "sDdmmmGG",
    ".sDddmGG",
    "...sDmGG",
    "..sDmmGG",
    "..DmGGmG",
    ".sGGmmGG",
    "sdGGGmGG",
    "sDdmmGGG",
    ".sDdmGGG",
    ".sDdmGGG",
    "..DmmGGG",
    ".sDmGGmG",
    "sdmGGmGG",
    "DdGGmmGG",
    "sdmGGmmG",
    ".sDmmGGG",
    "..sDdmGG",
    "....DmGG",
    "..sDmmGG",
    ".sDGmGGG",
    ".smGGmGG",
    "sdGGmmGG",
    "sDdmmGGG",
    "sDddmmGG",
    ".sDdmGGG",
]

INNER_NW = [
    "GGGGGGGGGG",
    "GGGGGGGGmG",
    "GGGGGGmmGG",
    "GGGGGGmGGG",
    "GGGGmmGGmG",
    "GGGmGGGmmd",
    "GGmGGmmddD",
    "GmGGmmDDs.",
    "mmmdDDss..",
    "Dsss......",
]

INNER_NE = [
    "GGGGGGGGGG",
    "GmGGGGGGGG",
    "GGmmGGGGGG",
    "GGGmGGGGGG",
    "GmGGmmGGGG",
    "dmmGGGmGGG",
    "DddmmGGmGG",
    ".sDDmmGGmG",
    "..ssDDdmmm",
    "......sssD",
]

INNER_SW = [
    ".ss.......",
    "sDDss.....",
    "smmmDs....",
    "mGGGmDs...",
    "GGmGGmDs..",
    "GGGmGGmms.",
    "GGGGmmGGmG",
    "GGGGGGmGGG",
    "GGGGGGmmGG",
    "GGGGGGGGGG",
]

INNER_SE = [
    ".......ss.",
    ".....ssDDs",
    "....sDmmms",
    "...sDmGGGm",
    "..sDmGGmGG",
    ".smmGGmGGG",
    "GmGGmmGGGG",
    "GGGmGGGGGG",
    "GGmmGGGGGG",
    "GGGGGGGGGG",
]

OUTER_NW = [
    "GGmmdD",
    "GGmmdD",
    "GmGGds",
    "mmmDs.",
    "ddDs..",
    "ss....",
]

OUTER_NE = [
    "DdmmGG",
    "DdmmGG",
    "sdGGmG",
    ".sDmmm",
    "..sDdd",
    "....ss",
]

OUTER_SW = [
    "ss....",
    "sDDs..",
    "smmDs.",
    "mGGms.",
    "GGmmdD",
    "GGmmdD",
]

OUTER_SE = [
    "....ss",
    "..sDDs",
    ".sDmms",
    ".smGGm",
    "DdmmGG",
    "DdmmGG",
]


def stamp_char_grid(buf_char, grid_lines, x0, y0):
    for dy, row in enumerate(grid_lines):
        y = y0 + dy
        if y < 0 or y >= T:
            continue
        for dx, ch in enumerate(row):
            x = x0 + dx
            if x < 0 or x >= T or ch == ".":
                continue
            if PRIO[ch] > PRIO[buf_char[y][x]]:
                buf_char[y][x] = ch


def build_edge_tile(n, e, s, w, nw, ne, se, sw, variant=0):
    buf = [["."] * T for _ in range(T)]
    off = 16 if variant == 1 else 0

    if n:
        stamp_char_grid(buf, [row[off:off + T] for row in TOP_32], 0, 0)
    if s:
        stamp_char_grid(buf, [row[off:off + T] for row in BOT_32], 0, T - len(BOT_32))
    if w:
        stamp_char_grid(buf, LEFT_32[off:off + T], 0, 0)
    if e:
        stamp_char_grid(buf, RIGHT_32[off:off + T], T - len(RIGHT_32[0]), 0)

    if n and w:
        stamp_char_grid(buf, INNER_NW, 0, 0)
    if n and e:
        stamp_char_grid(buf, INNER_NE, T - 10, 0)
    if s and w:
        stamp_char_grid(buf, INNER_SW, 0, T - 10)
    if s and e:
        stamp_char_grid(buf, INNER_SE, T - 10, T - 10)

    if nw and not n and not w:
        stamp_char_grid(buf, OUTER_NW, 0, 0)
    if ne and not n and not e:
        stamp_char_grid(buf, OUTER_NE, T - 6, 0)
    if sw and not s and not w:
        stamp_char_grid(buf, OUTER_SW, 0, T - 6)
    if se and not s and not e:
        stamp_char_grid(buf, OUTER_SE, T - 6, T - 6)

    tile = np.zeros((T, T, 4), dtype=np.uint8)
    for y in range(T):
        for x in range(T):
            ch = buf[y][x]
            if ch != ".":
                tile[y, x] = CHAR_MAP[ch]
    return tile


def recolor_grass_pixels_in_region(arr, y0, y1, x0, x1):
    """Geser piksel hijau rumput lama (zaitun/kuning-hijau) dalam region ke palet #83cb41/#46ad3a/#2b843a,
    menjaga warna cokelat/kayu/air/batu/bunga tetap 100% utuh."""
    sub = arr[y0:y1, x0:x1]
    a = sub[..., 3] > 0
    r = sub[..., 0].astype(int)
    g = sub[..., 1].astype(int)
    b = sub[..., 2].astype(int)
    # Hijau rumput lama: g dominan di atas r dan jauh di atas b (bukan air cyan b > 140, bukan cokelat r > g)
    is_green = a & (g > r + 4) & (g > b + 28) & (b < 135)
    bright = is_green & (g >= 150)
    mid = is_green & (g >= 115) & (g < 150)
    dark = is_green & (g < 115)
    sub[bright, :3] = REF_GRASS_BASE
    sub[mid, :3] = REF_GRASS_MID
    sub[dark, :3] = REF_GRASS_DARK


def make_clean_grass_tiles():
    tiles = []
    for v in range(4):
        tile = np.full((T, T, 4), [REF_GRASS_BASE[0], REF_GRASS_BASE[1], REF_GRASS_BASE[2], 255], dtype=np.uint8)
        if v == 2:
            for y, x in [(10, 5), (10, 6), (9, 5), (11, 6), (11, 7), (10, 8), (9, 9)]:
                tile[y, x, :3] = REF_GRASS_MID
        elif v == 3:
            for y, x in [(6, 5), (7, 5), (7, 6), (6, 7), (7, 8), (8, 6), (8, 7)]:
                tile[y, x, :3] = REF_GRASS_MID
            for y, x in [(8, 6), (8, 7)]:
                tile[y, x, :3] = REF_GRASS_DARK
        tiles.append(tile)
    return tiles


def main():
    old_img = Image.open(OUT).convert("RGBA")
    old = np.array(old_img)
    rows_out = 14
    sheet = np.zeros((T * rows_out, T * 16, 4), dtype=np.uint8)
    copy_h = min(old.shape[0], T * 11)
    sheet[:copy_h, :T * 16] = old[:copy_h, :T * 16]

    # 1) Baris 0 kol 0..3: Rumput bersih #83cb41 (jalan tanah kol 4..7 & lainnya UTUH!)
    grass_tiles = make_clean_grass_tiles()
    for v in range(4):
        sheet[0:T, v * T:(v + 1) * T] = grass_tiles[v]

    # 2) Baris 2 kol 0..3 (tebing atas berumput) & Baris 2 kol 12..15 (rumput berbunga)
    recolor_grass_pixels_in_region(sheet, 2 * T, 3 * T, 0, 4 * T)
    flower_cols = [(232, 82, 82), (246, 212, 52), (110, 174, 240), (246, 250, 238)]
    for i, fc in enumerate(flower_cols):
        tile = grass_tiles[i % 2].copy()
        for cy, cx in ((4, 4), (10, 11), (12, 4)):
            tile[cy, cx] = [252, 240, 158, 255]
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                tile[cy + dy, cx + dx] = [fc[0], fc[1], fc[2], 255]
            if cy + 2 < T:
                tile[cy + 2, cx] = [REF_GRASS_DARK[0], REF_GRASS_DARK[1], REF_GRASS_DARK[2], 255]
        sheet[2 * T:3 * T, (12 + i) * T:(13 + i) * T] = tile

    # 3) Baris 3 kol 4..11 (pagar di rumput & tepi air berumput)
    recolor_grass_pixels_in_region(sheet, 3 * T, 4 * T, 4 * T, 12 * T)

    # 4) Baris 4 kol 0..15: Tepi rumput organik 4-arah murni (varian 0)
    sheet[4 * T:5 * T, :] = 0
    for m in range(1, 16):
        tile = build_edge_tile(
            bool(m & 1), bool(m & 2), bool(m & 4), bool(m & 8),
            False, False, False, False, 0
        )
        sheet[4 * T:5 * T, m * T:(m + 1) * T] = tile

    # 5) Baris 7: Dekorasi rumput (bunga kol 0..4 tangkai segar, helai rumput 5..8, semanggi 13..15)
    f_specs = [
        ((232, 82, 82), (248, 214, 72)),
        ((246, 212, 52), (255, 248, 198)),
        ((110, 174, 240), (252, 244, 176)),
        ((246, 250, 238), (246, 212, 52)),
        ((244, 138, 174), (255, 236, 128)),
    ]
    for i, (petal, core) in enumerate(f_specs):
        tile = np.zeros((T, T, 4), dtype=np.uint8)
        pts = [(5, 5), (10, 11)] if i % 2 == 0 else [(4, 10), (10, 5), (12, 11)]
        for cy, cx in pts:
            tile[cy, cx] = [core[0], core[1], core[2], 255]
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                if 0 <= cy + dy < T and 0 <= cx + dx < T:
                    tile[cy + dy, cx + dx] = [petal[0], petal[1], petal[2], 255]
            if cy + 2 < T:
                tile[cy + 2, cx] = [REF_GRASS_DARK[0], REF_GRASS_DARK[1], REF_GRASS_DARK[2], 255]
        sheet[7 * T:8 * T, i * T:(i + 1) * T] = tile

    tuft_layouts = [
        [(6, 5), (11, 10)],
        [(5, 10), (11, 4)],
        [(8, 7), (4, 12)],
        [(7, 4), (12, 9)],
    ]
    for i, centers in enumerate(tuft_layouts):
        tile = np.zeros((T, T, 4), dtype=np.uint8)
        for cy, cx in centers:
            for dy, dx in ((0, -1), (0, 0), (0, 1), (-1, -2), (-1, 0), (-1, 2), (-2, 0)):
                ny, nx = cy + dy, cx + dx
                if 0 <= ny < T and 0 <= nx < T:
                    col = REF_GRASS_DARK if dy == 0 and dx == 0 else REF_GRASS_MID
                    tile[ny, nx] = [col[0], col[1], col[2], 255]
        sheet[7 * T:8 * T, (5 + i) * T:(6 + i) * T] = tile

    clover_layouts = [
        [(4, 4), (10, 11), (11, 5)],
        [(5, 10), (11, 4), (7, 7)],
        [(4, 8), (10, 10), (9, 4)],
    ]
    for i, centers in enumerate(clover_layouts):
        tile = np.zeros((T, T, 4), dtype=np.uint8)
        for cy, cx in centers:
            tile[cy, cx] = [REF_GRASS_DARK[0], REF_GRASS_DARK[1], REF_GRASS_DARK[2], 255]
            for dy, dx in ((-1, 0), (0, 1), (0, -1)):
                if 0 <= cy + dy < T and 0 <= cx + dx < T:
                    tile[cy + dy, cx + dx] = [REF_GRASS_MID[0], REF_GRASS_MID[1], REF_GRASS_MID[2], 255]
        sheet[7 * T:8 * T, (13 + i) * T:(14 + i) * T] = tile

    # 6) Baris 8 kol 0..3: Grass Patches lembut harmonis dengan #83cb41 (tidak kusam kecokelatan)
    rng = np.random.default_rng(777)
    for i in range(4):
        tile = np.zeros((T, T, 4), dtype=np.uint8)
        cx, cy = 7.5 + float(rng.uniform(-1.0, 1.0)), 7.5 + float(rng.uniform(-1.0, 1.0))
        rx, ry = 5.4 + (i % 2) * 0.9, 4.8 + ((i + 1) % 2) * 0.8
        for y in range(T):
            for x in range(T):
                dist = ((x - cx) / rx) ** 2 + ((y - cy) / ry) ** 2 + float(rng.uniform(-0.14, 0.14))
                if dist < 0.72:
                    tile[y, x] = [78, 178, 56, 85]
                elif dist < 1.02:
                    tile[y, x] = [96, 188, 60, 55]
        for _ in range(3):
            bx = int(rng.integers(3, 13))
            by = int(rng.integers(4, 13))
            tile[by, bx] = [REF_GRASS_MID[0], REF_GRASS_MID[1], REF_GRASS_MID[2], 195]
            tile[by - 1, bx] = [REF_GRASS_MID[0], REF_GRASS_MID[1], REF_GRASS_MID[2], 140]
        sheet[8 * T:9 * T, i * T:(i + 1) * T] = tile

    # Baris 8 kol 11..13: Daun gugur (hijau segar + oranye hangat)
    recolor_grass_pixels_in_region(sheet, 8 * T, 9 * T, 11 * T, 14 * T)

    # 7) Baris 10 kol 1..15: Tanggul ladang — selaraskan bagian rumput atasnya ke #83cb41/#46ad3a
    recolor_grass_pixels_in_region(sheet, 10 * T, 11 * T, T, 16 * T)

    # 8) BARIS 11 kol 1..15: Sudut luar murni (card=0, om=1..15: NW=1, NE=2, SE=4, SW=8)
    for om in range(1, 16):
        tile = build_edge_tile(
            False, False, False, False,
            bool(om & 1), bool(om & 2), bool(om & 4), bool(om & 8), 0
        )
        sheet[11 * T:12 * T, om * T:(om + 1) * T] = tile

    # 9) BARIS 12 kol 0..11: 1 sisi + sudut luar seberang
    # N (card=1) + SE/SW -> cols 0..2
    for sub in range(1, 4):
        sheet[12 * T:13 * T, (sub - 1) * T:sub * T] = build_edge_tile(
            True, False, False, False, False, False, bool(sub & 1), bool(sub & 2), 0
        )
    # E (card=2) + NW/SW -> cols 3..5
    for sub in range(1, 4):
        c = 3 + sub - 1
        sheet[12 * T:13 * T, c * T:(c + 1) * T] = build_edge_tile(
            False, True, False, False, bool(sub & 1), False, False, bool(sub & 2), 0
        )
    # S (card=4) + NW/NE -> cols 6..8
    for sub in range(1, 4):
        c = 6 + sub - 1
        sheet[12 * T:13 * T, c * T:(c + 1) * T] = build_edge_tile(
            False, False, True, False, bool(sub & 1), bool(sub & 2), False, False, 0
        )
    # W (card=8) + NE/SE -> cols 9..11
    for sub in range(1, 4):
        c = 9 + sub - 1
        sheet[12 * T:13 * T, c * T:(c + 1) * T] = build_edge_tile(
            False, False, False, True, False, bool(sub & 1), bool(sub & 2), False, 0
        )

    # BARIS 12 kol 12..15: 4 sisi lurus varian-1 (32px anti-pola!)
    sheet[12 * T:13 * T, 12 * T:13 * T] = build_edge_tile(True,  False, False, False, False, False, False, False, 1)
    sheet[12 * T:13 * T, 13 * T:14 * T] = build_edge_tile(False, True,  False, False, False, False, False, False, 1)
    sheet[12 * T:13 * T, 14 * T:15 * T] = build_edge_tile(False, False, True,  False, False, False, False, False, 1)
    sheet[12 * T:13 * T, 15 * T:16 * T] = build_edge_tile(False, False, False, True,  False, False, False, False, 1)

    # 10) BARIS 13 kol 0..3: Sudut dalam (2 sisi bersebelahan) + sudut luar seberang
    sheet[13 * T:14 * T, 0 * T:1 * T] = build_edge_tile(True,  True,  False, False, False, False, False, True,  0)  # N+E + SW
    sheet[13 * T:14 * T, 1 * T:2 * T] = build_edge_tile(False, True,  True,  False, True,  False, False, False, 0)  # E+S + NW
    sheet[13 * T:14 * T, 2 * T:3 * T] = build_edge_tile(False, False, True,  True,  False, True,  False, False, 0)  # S+W + NE
    sheet[13 * T:14 * T, 3 * T:4 * T] = build_edge_tile(True,  False, False, True,  False, False, True,  False, 0)  # W+N + SE

    Image.fromarray(sheet).save(OUT)
    print(f"Saved upgraded tileset v4: {OUT} ({sheet.shape[1]}x{sheet.shape[0]}, 16x{rows_out} tiles)")


if __name__ == "__main__":
    main()

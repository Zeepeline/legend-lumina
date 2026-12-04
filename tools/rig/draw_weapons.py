"""Gambar seluruh 6 senjata rig (tegak, bilah/ujung ke ATAS, titik genggam 'X' di tengah sel 32 = (16,16)),
lalu putar dengan RotSprite tiap 15° → godot/assets/rig/weapons/<nama>_rot.png (24 sel 48×48).
Palet diambil dari ikon UI masing-masing senjata (godot/assets/art/ui/ic_wpn_*.png). Garis tepi digambar shader rig.

Jalankan dari akar repo:
    python3 tools/rig/draw_weapons.py
"""
import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from bake_rig_parts import rotsprite, place  # noqa: E402

OUT = 'godot/assets/rig/weapons'

# Palet warna per material senjata (tanpa putih murni 255,255,255 agar shader siluet tetap memberi tepi hitam)
PALETTES = {
    # Pedang Besi standar (dipakai 'sword' & 'iron_sword')
    'iron': {
        'h': (226, 224, 220), 'm': (176, 172, 168), 'd': (120, 118, 124),
        'G': (184, 132, 70), 'g': (240, 194, 113),
        'r': (112, 59, 46), 'X': (78, 40, 32),
    },
    # Pedang Latihan Kayu / Perunggu Awal
    'starter': {
        'h': (218, 154, 110), 'm': (183, 115, 79), 'd': (132, 76, 50),
        'G': (146, 102, 58), 'g': (204, 154, 92),
        'r': (96, 52, 38), 'X': (68, 36, 28),
    },
    # Pedang Baja Tempa (mengilap terang, sedikit lebih panjang + alur fuller kontras)
    'steel': {
        'h': (250, 244, 232), 'm': (208, 206, 214), 'd': (132, 136, 152),
        'f': (92, 98, 118),
        'G': (188, 136, 68), 'g': (246, 204, 122),
        'r': (104, 46, 44), 'X': (72, 30, 30),
    },
    # Pedang Kristal Lumina (biru-sian bercahaya + pelindung emas bersayap; B <= 246 agar tetap diberi outline siluet)
    'crystal': {
        'h': (214, 242, 246), 'm': (124, 194, 236), 'd': (64, 128, 190),
        'c': (174, 228, 244),
        'G': (184, 132, 70), 'g': (246, 206, 124),
        'r': (84, 62, 116), 'X': (56, 40, 84),
    },
    # Tombak Besi (gagang kayu panjang + mata tombak baja runcing)
    'spear': {
        'h': (244, 240, 228), 'm': (182, 178, 176), 'd': (118, 116, 126),
        'G': (184, 132, 70), 'g': (240, 194, 113),
        'r': (128, 70, 52), 'w': (96, 50, 38), 'X': (78, 40, 32),
    },
    # Kapak Tempur Bermata Dua (bilah sabit kembar lebar + gagang kokoh)
    'axe': {
        'h': (248, 242, 226), 'm': (180, 176, 174), 'd': (112, 110, 120),
        'G': (184, 132, 70), 'g': (236, 188, 106),
        'r': (120, 64, 48), 'w': (92, 48, 36), 'X': (74, 38, 30),
    },
}

STARTER_SWORD = [
    '..h..',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.Ggg.',
    '..r..',
    '..X..',
    '..r..',
    '..G..',
]

IRON_SWORD = [
    '..h..',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    '.hmd.',
    'GgggG',
    '..r..',
    '..X..',
    '..r..',
    '..g..',
]

STEEL_SWORD = [
    '...h...',
    '..hmd..',
    '..hmd..',
    '..hfd..',
    '..hfd..',
    '..hfd..',
    '..hfd..',
    '..hfd..',
    '..hfd..',
    '..hfd..',
    '..hmd..',
    '..hmd..',
    '.GggggG',
    '...r...',
    '...X...',
    '...r...',
    '...g...',
]

CRYSTAL_SWORD = [
    '...h...',
    '..hch..',
    '.hcmd..',
    '.hcmd..',
    '..hcd..',
    '.hcmd..',
    '..hcd..',
    '.hcmd..',
    '..hcd..',
    '..hmd..',
    '..hmd..',
    'gGggggG',
    '.G.r.G.',
    '...X...',
    '...r...',
    '...g...',
]

IRON_SPEAR = [
    '..hh..',
    '.hhmd.',
    '.hhmd.',
    'hhmmdd',
    '.hhmd.',
    '..gG..',
    '..rw..',
    '..rw..',
    '..rw..',
    '..rw..',
    '..rw..',
    '..rw..',
    '..rw..',
    '..Xw..',
    '..rw..',
    '..rw..',
    '..gG..',
]

BATTLE_AXE = [
    '....hh....',
    '...hhmd...',
    '.hh.gG.dd.',
    'hhmmgGmmdd',
    'hhmmgGmmdd',
    'hhmmrwmmdd',
    '.hh.rw.dd.',
    '..h.rw.d..',
    '....gG....',
    '....rw....',
    '....rw....',
    '....rw....',
    '....Xw....',
    '....rw....',
    '....rw....',
    '....gG....',
]

SPECS = [
    ('sword', 'iron', IRON_SWORD),
    ('iron_sword', 'iron', IRON_SWORD),
    ('starter_sword', 'starter', STARTER_SWORD),
    ('steel_sword', 'steel', STEEL_SWORD),
    ('crystal_sword', 'crystal', CRYSTAL_SWORD),
    ('iron_spear', 'spear', IRON_SPEAR),
    ('battle_axe', 'axe', BATTLE_AXE),
]


def draw(rows, pal):
    gy = next(i for i, r in enumerate(rows) if 'X' in r)
    gx = rows[gy].index('X')
    cell = np.zeros((32, 32, 4), np.uint8)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in pal:
                py, px = 16 - gy + y, 16 - gx + x
                if 0 <= py < 32 and 0 <= px < 32:
                    cell[py, px] = (*pal[ch], 255)
    return cell


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, pal_key, rows in SPECS:
        cell = draw(rows, PALETTES[pal_key])
        Image.fromarray(cell).save('%s/%s_src.png' % (OUT, name))
        canvas = place(cell, 16, 16)
        atlas = np.zeros((48, 24 * 48, 4), np.uint8)
        for k in range(24):
            atlas[:, k * 48:(k + 1) * 48] = canvas if k == 0 else rotsprite(canvas, k * 15)
        Image.fromarray(atlas).save('%s/%s_rot.png' % (OUT, name))
        print('ok', name)


if __name__ == '__main__':
    main()

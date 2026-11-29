"""Senjata rig (prototipe): digambar tegak (bilah ke ATAS), titik genggam di tengah sel 32 (16,16), lalu diputar
RotSprite tiap 15° → godot/assets/rig/weapons/<nama>_rot.png (24 sel 48×48, pivot = titik genggam = tengah sel).
Warna diambil dari ikon pedang besi (assets/art/ui/ic_wpn_iron_sword.png). Garis tepi digambar shader rig.
Jalankan dari akar repo: python3 tools/rig/draw_weapons.py
"""
import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from bake_rig_parts import rotsprite, place  # noqa: E402

OUT = 'godot/assets/rig/weapons'
B_HI, B_MD, B_DK = (226, 224, 220), (176, 172, 168), (120, 118, 124)   # bilah
G_HI, G_DK = (240, 194, 113), (184, 132, 70)                          # pelindung & pangkal (emas)
H_MD, H_DK = (112, 59, 46), (78, 40, 32)                              # gagang

# pedang besi: bilah 3 px × 11, ujung runcing, pelindung 5 px, gagang 3 px, pangkal; genggam = baris 'X'
SWORD = [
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
COL = {'h': B_HI, 'm': B_MD, 'd': B_DK, 'G': G_DK, 'g': G_HI, 'r': H_MD, 'X': H_DK}


def draw(rows):
    gy = next(i for i, r in enumerate(rows) if 'X' in r)
    gx = rows[gy].index('X')
    cell = np.zeros((32, 32, 4), np.uint8)
    for y, r in enumerate(rows):
        for x, ch in enumerate(r):
            if ch in COL:
                cell[16 - gy + y, 16 - gx + x] = (*COL[ch], 255)
    return cell


def main():
    os.makedirs(OUT, exist_ok=True)
    for name, rows in (('sword', SWORD),):
        cell = draw(rows)
        Image.fromarray(cell).save('%s/%s_src.png' % (OUT, name))
        canvas = place(cell, 16, 16)
        atlas = np.zeros((48, 24 * 48, 4), np.uint8)
        for k in range(24):
            atlas[:, k * 48:(k + 1) * 48] = canvas if k == 0 else rotsprite(canvas, k * 15)
        Image.fromarray(atlas).save('%s/%s_rot.png' % (OUT, name))
        print('ok', name)


if __name__ == '__main__':
    main()

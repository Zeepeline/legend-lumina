"""RotSprite ruas hewan berkaki empat (hasil tools/rig/cut_quad.py) tiap 15° → godot/assets/rig/<nama>/limbs_rot.png
(baris = ruas × 5 arah, kolom = 24 sudut, sel 64×64, pivot = tengah sel). Kaki pivot (32,16) di sel sumber 64,
kepala & ekor (32,32). Jalankan dari akar repo: python3 tools/rig/bake_quad.py horse
"""
import os
import sys
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from bake_rig_parts import rotsprite  # noqa: E402

CELL, RCELL, N_PARTS, N_DIR, STEP = 64, 64, 10, 5, 15


def main(name):
    base = 'godot/assets/rig/%s/' % name
    src = np.array(Image.open(base + 'limbs_src.png').convert('RGBA'))
    atlas = np.zeros((N_PARTS * N_DIR * RCELL, 24 * RCELL, 4), np.uint8)
    for pi in range(N_PARTS):
        for d in range(N_DIR):
            cell = src[pi * CELL:(pi + 1) * CELL, d * CELL:(d + 1) * CELL]
            if not cell[..., 3].any():
                continue
            canvas = np.zeros_like(cell)   # pivot → tengah sel: kaki (32,16) digeser turun 16, kepala/ekor sudah di tengah
            if pi >= 8:
                canvas = cell.copy()
            else:
                canvas[16:] = cell[:-16]
            for k in range(24):
                out = canvas if k == 0 else rotsprite(canvas, k * STEP)
                y0 = (pi * N_DIR + d) * RCELL
                atlas[y0:y0 + RCELL, k * RCELL:(k + 1) * RCELL] = out
    Image.fromarray(atlas).save(base + 'limbs_rot.png')
    print('ok', base + 'limbs_rot.png', atlas.shape)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'horse')

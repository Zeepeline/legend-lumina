"""Panggang potongan rig prototipe agar piksel tidak pecah saat bergerak.

1. char_parts_fill.png — semua potongan tanpa garis tepi luar (garis tepi siluet digambar shader rig_outline).
2. char_limbs_rot.png — lengan & kaki (tanpa garis tepi) yang sudah diputar dengan RotSprite tiap STEP derajat,
   pivot (bahu/pinggul) tepat di tengah sel 48×48. Baris = bagian × arah (armF, armB, legF, legB × 5 arah),
   kolom = indeks sudut (0°, 15°, …, 345°; searah jarum jam seperti rotasi Godot).

RotSprite: perbesar 8× dengan Scale2x tiga kali (tepi diagonal tetap tajam), putar tetangga terdekat,
lalu kecilkan dengan mengambil piksel tengah tiap blok 8×8 → tepi rapi tanpa piksel bolong.
Jalankan dari akar repo: python3 tools/rig/bake_rig_parts.py
"""
import numpy as np
from PIL import Image

SRC = 'godot/assets/char_parts.png'
OUT_FILL = 'godot/assets/char_parts_fill.png'
OUT_ROT = 'godot/assets/char_limbs_rot.png'
OUTLINE = np.array((20, 16, 19))
CELL, RCELL, STEP = 32, 48, 15
LIMB_ROWS = [(2, 12), (3, 12), (4, 11), (5, 11)]   # (baris di char_parts, y pivot dalam sel 32): lengan & kaki
N_DIR = 5


def strip_outline(cell):
    """Hapus garis tepi luar: piksel gelap garis tepi yang bersentuhan dengan area kosong (diulang 2× untuk sudut tebal)."""
    a = cell.copy()
    for _ in range(2):
        al = a[..., 3] > 0
        dark = al & (np.abs(a[..., :3].astype(int) - OUTLINE).sum(-1) < 40)
        p = np.pad(~al, 1, constant_values=True)
        edge = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        a[dark & edge] = 0
    return a


def scale2x(a):
    h, w = a.shape[:2]
    p = np.pad(a, ((1, 1), (1, 1), (0, 0)), mode='edge')
    E = p[1:-1, 1:-1]; B = p[:-2, 1:-1]; H = p[2:, 1:-1]; D = p[1:-1, :-2]; F = p[1:-1, 2:]
    eq = lambda x, y: (x == y).all(-1)
    c = ~eq(B, H) & ~eq(D, F)
    e0 = np.where((c & eq(D, B))[..., None], D, E)
    e1 = np.where((c & eq(B, F))[..., None], F, E)
    e2 = np.where((c & eq(D, H))[..., None], D, E)
    e3 = np.where((c & eq(H, F))[..., None], F, E)
    out = np.zeros((h * 2, w * 2, a.shape[2]), a.dtype)
    out[0::2, 0::2] = e0; out[0::2, 1::2] = e1; out[1::2, 0::2] = e2; out[1::2, 1::2] = e3
    return out


def rotsprite(img, deg):
    """img: RGBA RCELL×RCELL dengan pivot di tengah. Putar searah jarum jam `deg` derajat."""
    big = scale2x(scale2x(scale2x(img)))
    n = big.shape[0]
    c = (n - 1) / 2.0
    th = np.deg2rad(deg)
    yy, xx = np.mgrid[:n, :n]
    # pemetaan balik: piksel tujuan → sumber (rotasi -θ)
    sx = np.cos(th) * (xx - c) + np.sin(th) * (yy - c) + c
    sy = -np.sin(th) * (xx - c) + np.cos(th) * (yy - c) + c
    sxi, syi = np.rint(sx).astype(int), np.rint(sy).astype(int)
    ok = (sxi >= 0) & (sxi < n) & (syi >= 0) & (syi < n)
    rot = np.zeros_like(big)
    rot[ok] = big[syi[ok], sxi[ok]]
    small = rot[4::8, 4::8]                     # ambil piksel tengah tiap blok 8×8
    # buang piksel yatim (tanpa tetangga 4-arah) yang kadang tersisa
    al = small[..., 3] > 0
    p = np.pad(al, 1)
    nb = p[:-2, 1:-1].astype(int) + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]
    small[al & (nb == 0)] = 0
    return small


def main():
    src = np.array(Image.open(SRC).convert('RGBA'))
    fill = src.copy()
    for r in range(src.shape[0] // CELL):
        for c in range(src.shape[1] // CELL):
            ys, xs = r * CELL, c * CELL
            fill[ys:ys + CELL, xs:xs + CELL] = strip_outline(src[ys:ys + CELL, xs:xs + CELL])
    Image.fromarray(fill).save(OUT_FILL)

    n_ang = 360 // STEP
    atlas = np.zeros((len(LIMB_ROWS) * N_DIR * RCELL, n_ang * RCELL, 4), np.uint8)
    for pi, (row, py) in enumerate(LIMB_ROWS):
        for d in range(N_DIR):
            cell = fill[row * CELL:(row + 1) * CELL, d * CELL:(d + 1) * CELL]
            canvas = np.zeros((RCELL, RCELL, 4), np.uint8)
            ox, oy = RCELL // 2 - 16, RCELL // 2 - py      # pivot (16, py) → tengah sel
            canvas[oy:oy + CELL, ox:ox + CELL] = cell
            for k in range(n_ang):
                out = canvas if k == 0 else rotsprite(canvas, k * STEP)
                y0, x0 = (pi * N_DIR + d) * RCELL, k * RCELL
                atlas[y0:y0 + RCELL, x0:x0 + RCELL] = out
    Image.fromarray(atlas).save(OUT_ROT)
    print('ok', OUT_FILL, OUT_ROT, atlas.shape)


if __name__ == '__main__':
    main()

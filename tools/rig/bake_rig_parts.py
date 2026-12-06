"""Panggang potongan rig BASE MODEL agar piksel tidak pecah saat bergerak.

1. char_parts_fill.png — kepala & badan (baris 0–1 char_parts.png) tanpa garis tepi luar (garis tepi siluet
   digambar shader rig_outline); kulit paha di bawah celana badan ditutup warna celana.
2. char_limbs_rot.png — 8 ruas lengan & kaki dari char_limbs_src.png (dipotong dari gambar asli oleh
   tools/rig/cut_base_limbs.py; formatnya juga template karakter baru) yang sudah diputar RotSprite tiap STEP derajat, pivot di tengah sel 48×48.
   Baris = ruas × arah: 0 lengan atas depan, 1 lengan atas belakang, 2 paha depan, 3 paha belakang,
   4 lengan bawah depan, 5 lengan bawah belakang, 6 betis depan, 7 betis belakang; kolom = indeks sudut
   (0°, 15°, …, 345°; searah jarum jam seperti rotasi Godot).
3. godot/systems/player/rig_limb_data.gd — vektor pivot→sendi (siku/lutut) per ruas atas & arah.

RotSprite: perbesar 8× dengan Scale2x tiga kali (tepi diagonal tetap tajam), putar tetangga terdekat,
lalu kecilkan dengan mengambil piksel tengah tiap blok 8×8 → tepi rapi tanpa piksel bolong.
Jalankan dari akar repo: python3 tools/rig/cut_base_limbs.py && python3 tools/rig/bake_rig_parts.py
Karakter lain (NPC): python3 tools/rig/cut_character.py <nama> && python3 tools/rig/bake_rig_parts.py --char <nama>
"""
import json
import sys
import numpy as np
from PIL import Image

SRC = 'godot/assets/char_parts.png'
OUT_FILL = 'godot/assets/char_parts_fill.png'
OUT_ROT = 'godot/assets/char_limbs_rot.png'
OUTLINE = np.array((20, 16, 19))
CELL, RCELL, STEP = 32, 48, 15
OUT_DATA = 'godot/systems/player/rig_limb_data.gd'
LIMB_SRC = 'godot/assets/char_limbs_src.png'
N_PARTS = 8
LIMB_JOINTS = 'godot/assets/char_limbs_joints.json'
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


def cover_thigh_skin(cell):
    """Badan: piksel kulit (paha) di 2 baris terbawah di bawah celana diganti warna celana, supaya di tampak samping
    tidak ada garis kulit antara celana pendek dan sepatu (terlihat seperti celana melorot)."""
    a = cell.copy()
    al = a[..., 3] > 0
    ys = np.nonzero(al.any(1))[0]
    if len(ys) == 0:
        return a
    rgb = a[..., :3].astype(int)
    skin = al & (rgb[..., 0] > 140) & (rgb[..., 0] - rgb[..., 2] > 50)
    for y in range(ys.max() - 1, ys.max() + 1):
        row_above = a[y - 2][al[y - 2] & ~skin[y - 2] & (np.abs(rgb[y - 2] - OUTLINE).sum(-1) >= 40)]
        if len(row_above) == 0:
            continue
        cols, cnt = np.unique(row_above.reshape(-1, 4), axis=0, return_counts=True)
        pants = cols[cnt.argmax()]
        a[y][skin[y]] = pants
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


def upscale(img, f):
    """Perbesar gambar piksel f× (boleh pecahan, mis. 1,25) ala RotSprite: Scale2x tiga kali (8×) lalu ambil
    piksel terdekat → garis miring tetap mulus & tidak ada warna baru (lebih rapi daripada nearest biasa)."""
    big = scale2x(scale2x(scale2x(img)))
    H, W = img.shape[:2]
    h2, w2 = int(round(H * f)), int(round(W * f))
    ys = np.clip(((np.arange(h2) + 0.5) / f * 8).astype(int), 0, H * 8 - 1)
    xs = np.clip(((np.arange(w2) + 0.5) / f * 8).astype(int), 0, W * 8 - 1)
    return big[ys][:, xs]


def sc(v, f):
    """Koordinat piksel asli → koordinat gambar yang diperbesar f× (pusat piksel ke pusat piksel)."""
    return int(round((v + 0.5) * f - 0.5))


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


def place(cell, px, py):
    canvas = np.zeros((RCELL, RCELL, 4), np.uint8)
    ox, oy = RCELL // 2 - px, RCELL // 2 - py
    canvas[oy:oy + CELL, ox:ox + CELL] = cell
    return canvas


def main():
    global SRC, OUT_FILL, LIMB_SRC, OUT_ROT
    char = None
    if '--char' in sys.argv:   # karakter lain (NPC) dari tools/rig/cut_character.py
        char = sys.argv[sys.argv.index('--char') + 1]
        base = 'godot/assets/rig/%s/' % char
        SRC, OUT_FILL = base + 'parts.png', base + 'parts_fill.png'
        LIMB_SRC, OUT_ROT = base + 'limbs_src.png', base + 'limbs_rot.png'
    src = np.array(Image.open(SRC).convert('RGBA'))
    fill = src.copy()
    pcell = CELL
    if char is not None:   # karakter besar (cut_tpose.py) bisa memakai sel kepala/badan lebih besar
        pcell = int(json.load(open(base + 'rig.json')).get('part_cell', CELL))
    for r in range(src.shape[0] // pcell):
        for c in range(src.shape[1] // pcell):
            ys, xs = r * pcell, c * pcell
            cell = strip_outline(src[ys:ys + pcell, xs:xs + pcell])
            if r == 1 and pcell == CELL:
                cell = cover_thigh_skin(cell)
            fill[ys:ys + pcell, xs:xs + pcell] = cell
    Image.fromarray(fill).save(OUT_FILL)

    n_ang = 360 // STEP
    # Ruas lengan & kaki base model dipotong dari gambar asli oleh tools/rig/cut_base_limbs.py (char_limbs_src.png):
    # 8 ruas × 5 arah, pivot (16, 8) di tiap sel 32; sendi bawah ruas atas di (16, 8 + panjang ruas).
    lsrc = np.array(Image.open(LIMB_SRC).convert('RGBA'))
    N_DIR = lsrc.shape[1] // CELL   # 5 arah (timur = cermin) atau 8 arah (cut_tpose.py)
    atlas = np.zeros((N_PARTS * N_DIR * RCELL, n_ang * RCELL, 4), np.uint8)
    for pi in range(N_PARTS):
        for d in range(N_DIR):
            cell = lsrc[pi * CELL:(pi + 1) * CELL, d * CELL:(d + 1) * CELL]
            canvas = place(cell, 16, 8)
            for k in range(n_ang):
                out = canvas if k == 0 else rotsprite(canvas, k * STEP)
                y0, x0 = (pi * N_DIR + d) * RCELL, k * RCELL
                atlas[y0:y0 + RCELL, x0:x0 + RCELL] = out
    Image.fromarray(atlas).save(OUT_ROT)
    if char is not None:   # sendi & pivot karakter lain ada di rig.json-nya sendiri
        print('ok', OUT_FILL, OUT_ROT, atlas.shape)
        return
    with open(OUT_DATA, 'w') as f:
        f.write('class_name RigLimbData\nextends RefCounted\n## Dibuat otomatis oleh tools/rig/bake_rig_parts.py — jangan diedit.\n')
        f.write('## JOINT[ruas atas 0..3][arah 0..4] = vektor pivot→sendi bawah (siku/lutut), ruas menggantung lurus.\n')
        f.write('const JOINT: Array = [\n')
        joints = json.load(open(LIMB_JOINTS))
        for pi in range(4):
            f.write('\t[' + ', '.join('Vector2(%d, %d)' % tuple(joints[pi][d]) for d in range(N_DIR)) + '],\n')
        f.write(']\n')
        f.write('## GRIP[0 lengan bawah depan, 1 belakang][arah] = titik genggam senjata (tengah kepalan) dari pivot siku.\n')
        f.write('const GRIP: Array = [\n')
        for pi in (4, 5):
            vs = []
            for d in range(N_DIR):
                cell = lsrc[pi * CELL:(pi + 1) * CELL, d * CELL:(d + 1) * CELL]
                ys = np.nonzero(cell[..., 3].any(1))[0]
                bot = ys.max()
                xs = np.nonzero(cell[bot - 3:bot + 1, :, 3].any(0))[0]
                vs.append('Vector2(%d, %d)' % (int(round(xs.mean())) - 16, bot - 2 - 8))
            f.write('\t[' + ', '.join(vs) + '],\n')
        f.write(']\n')
        f.write('## Anak RigLimb untuk ruas atas: lengan atas → "Forearm", paha → "Shin".\n')
        f.write('const LOWER_OF: Array = [4, 5, 6, 7]\n')
    print('ok', OUT_FILL, OUT_ROT, atlas.shape)


if __name__ == '__main__':
    main()

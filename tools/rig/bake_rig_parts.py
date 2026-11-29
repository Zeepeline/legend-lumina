"""Panggang potongan rig prototipe agar piksel tidak pecah saat bergerak.

1. char_parts_fill.png — semua potongan tanpa garis tepi luar (garis tepi siluet digambar shader rig_outline).
2. char_limbs_rot.png — lengan & kaki (tanpa garis tepi) yang sudah diputar dengan RotSprite tiap STEP derajat,
   pivot tepat di tengah sel 48×48. Lengan dipotong di siku jadi lengan atas + lengan bawah (kepalan) agar bisa
   menekuk seperti petinju. Baris = bagian × arah, urutan bagian: 0 lengan atas depan, 1 lengan atas belakang,
   2 kaki depan, 3 kaki belakang, 4 lengan bawah depan, 5 lengan bawah belakang; kolom = indeks sudut
   (0°, 15°, …, 345°; searah jarum jam seperti rotasi Godot).
3. godot/systems/player/rig_limb_data.gd — vektor bahu→siku per arah (dibaca RigLimb untuk menempelkan lengan bawah).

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
ELBOW_Y = 17                                        # baris siku dalam sel 32: lengan atas = y ≤ 17, bawah = y ≥ 18
OUT_DATA = 'godot/systems/player/rig_limb_data.gd'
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


def clean_limb(cell):
    """Rapikan potongan anggota badan tanpa garis tepi: sisa garis dalam diganti warna tetangga tergelap,
    gumpalan kecil terlepas (≤3 px, sisa garis jari/ibu jari) dibuang."""
    a = cell.copy()
    for _ in range(3):
        al = a[..., 3] > 0
        dark = al & (np.abs(a[..., :3].astype(int) - OUTLINE).sum(-1) < 40)
        if not dark.any():
            break
        for y, x in zip(*np.nonzero(dark)):
            best = None
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0)):
                yy, xx = y + dy, x + dx
                if 0 <= yy < a.shape[0] and 0 <= xx < a.shape[1] and al[yy, xx] and not dark[yy, xx]:
                    c = a[yy, xx]
                    if best is None or int(c[:3].astype(int).sum()) < int(best[:3].astype(int).sum()):
                        best = c
            if best is not None:
                a[y, x] = best
    al = a[..., 3] > 0
    lab = np.zeros(al.shape, int); n = 0; sizes = {}
    for sy, sx in zip(*np.nonzero(al)):
        if lab[sy, sx]:
            continue
        n += 1; st = [(sy, sx)]; lab[sy, sx] = n; cnt = 0
        while st:
            y, x = st.pop(); cnt += 1
            for yy, xx in ((y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1), (y + 1, x + 1), (y - 1, x - 1), (y + 1, x - 1), (y - 1, x + 1)):
                if 0 <= yy < al.shape[0] and 0 <= xx < al.shape[1] and al[yy, xx] and not lab[yy, xx]:
                    lab[yy, xx] = n; st.append((yy, xx))
        sizes[n] = cnt
    for k, v in sizes.items():
        if v <= 3:
            a[lab == k] = 0
    return a


def bare_arm(cell):
    """Lengan (kaos tanpa lengan) harus kulit semua: sisa piksel kaos abu-abu/ungu/gelap yang ikut tergambar di
    potongan lengan diganti warna kulit terdekat di baris yang sama, supaya lengan tidak bercoreng saat di depan badan."""
    a = cell.copy()
    al = a[..., 3] > 0
    rgb = a[..., :3].astype(int)
    skin = al & (rgb[..., 0] > 120) & (rgb[..., 0] - rgb[..., 2] > 55)
    for y, x in zip(*np.nonzero(al & ~skin)):
        xs = np.nonzero(skin[y])[0]
        if len(xs) == 0:
            ys2, xs2 = np.nonzero(skin)
            if len(ys2) == 0:
                continue
            k = int(np.argmin(np.abs(ys2 - y) * 4 + np.abs(xs2 - x)))
            a[y, x] = cell[ys2[k], xs2[k]]
        else:
            a[y, x] = cell[y, xs[np.argmin(np.abs(xs - x))]]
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


def despur(cell, iters=2):
    """Buang tonjolan tipis 1 px (piksel yang hanya punya ≤1 tetangga 4-arah), mis. sisa garis lutut
    yang mencuat dari kaki tampak samping dan jadi duri saat diberi garis tepi."""
    a = cell.copy()
    for _ in range(iters):
        al = a[..., 3] > 0
        p = np.pad(al, 1)
        nb = p[:-2, 1:-1].astype(int) + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]
        a[al & (nb <= 1)] = 0
    return a


def deskew(lo, ex):
    """Luruskan lengan bawah: geser tiap baris agar titik tengahnya segaris dengan siku (x = ex).
    Gambar asli lengan jauh di arah serong miring keluar, sehingga saat berayun terlihat seperti mencuat."""
    a = np.zeros_like(lo)
    for y in range(lo.shape[0]):
        xs = np.nonzero(lo[y, :, 3] > 0)[0]
        if len(xs) == 0:
            continue
        sh = ex - int(round(xs.mean()))
        for x in xs:
            if 0 <= x + sh < lo.shape[1]:
                a[y, x + sh] = lo[y, x]
    return a


def make_fist(cell):
    """Ganti tangan terbuka (jari menjuntai) dengan kepalan bulat 4×3 di ujung lengan bawah,
    agar saat lengan lurus mendatar tangan tidak terlihat terkulai."""
    a = cell.copy()
    al = a[..., 3] > 0
    ys = np.nonzero(al.any(1))[0]
    if len(ys) == 0:
        return a
    bottom = ys.max()
    wrist = bottom - 3
    xs = np.nonzero(al[wrist])[0]
    if len(xs) == 0:
        return a
    hand = a[wrist:bottom + 1][al[wrist:bottom + 1]]
    lum = hand[:, :3].astype(int).sum(1)
    order = np.argsort(lum)
    light = hand[order[-1]]; mid = hand[order[len(order) // 2]]; dark = hand[order[max(0, len(order) // 6)]]
    cx = int(round(xs.mean()))
    a[wrist + 1:] = 0
    x0 = cx - 2
    rows = [[mid, light, light, mid], [dark, mid, light, mid], [None, dark, mid, None]]
    for i, row in enumerate(rows):
        for j, col in enumerate(row):
            if col is not None:
                a[wrist + 1 + i, x0 + j] = col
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


def place(cell, px, py):
    canvas = np.zeros((RCELL, RCELL, 4), np.uint8)
    ox, oy = RCELL // 2 - px, RCELL // 2 - py
    canvas[oy:oy + CELL, ox:ox + CELL] = cell
    return canvas


def main():
    src = np.array(Image.open(SRC).convert('RGBA'))
    fill = src.copy()
    for r in range(src.shape[0] // CELL):
        for c in range(src.shape[1] // CELL):
            ys, xs = r * CELL, c * CELL
            cell = strip_outline(src[ys:ys + CELL, xs:xs + CELL])
            if r >= 2:
                cell = clean_limb(cell)
                if r <= 3:
                    cell = bare_arm(cell)
            elif r == 1:
                cell = cover_thigh_skin(cell)
            fill[ys:ys + CELL, xs:xs + CELL] = cell
    Image.fromarray(fill).save(OUT_FILL)

    n_ang = 360 // STEP
    # potongan: (gambar 32×32, pivot x, pivot y) untuk tiap bagian × arah
    parts = [[None] * N_DIR for _ in range(6)]
    elbows = []
    for d in range(N_DIR):
        row_el = []
        for k, (row, py) in enumerate(LIMB_ROWS):
            cell = fill[row * CELL:(row + 1) * CELL, d * CELL:(d + 1) * CELL]
            if k >= 2:
                parts[k][d] = (despur(cell), 16, py)
                continue
            up = cell.copy(); up[ELBOW_Y + 1:] = 0
            lo = cell.copy(); lo[:ELBOW_Y + 1] = 0
            xs = np.nonzero(cell[ELBOW_Y, :, 3] > 0)[0]
            ex = int(round(xs.mean())) if len(xs) else 16
            parts[k][d] = (up, 16, py)
            parts[4 + k][d] = (make_fist(deskew(lo, ex)), ex, ELBOW_Y)
            row_el.append((ex - 16, ELBOW_Y - py))
        elbows.append(row_el)
    atlas = np.zeros((6 * N_DIR * RCELL, n_ang * RCELL, 4), np.uint8)
    for pi in range(6):
        for d in range(N_DIR):
            cell, px, py = parts[pi][d]
            canvas = place(cell, px, py)
            for k in range(n_ang):
                out = canvas if k == 0 else rotsprite(canvas, k * STEP)
                y0, x0 = (pi * N_DIR + d) * RCELL, k * RCELL
                atlas[y0:y0 + RCELL, x0:x0 + RCELL] = out
    Image.fromarray(atlas).save(OUT_ROT)
    with open(OUT_DATA, 'w') as f:
        f.write('class_name RigLimbData\nextends RefCounted\n## Dibuat otomatis oleh tools/rig/bake_rig_parts.py — jangan diedit.\n')
        f.write('## ELBOW[bagian lengan 0=depan,1=belakang][arah 0..4] = vektor bahu→siku (piksel, lengan tegak ke bawah).\n')
        f.write('const ELBOW: Array = [\n')
        for k in range(2):
            f.write('\t[' + ', '.join('Vector2(%d, %d)' % elbows[d][k] for d in range(N_DIR)) + '],\n')
        f.write(']\n')
    print('ok', OUT_FILL, OUT_ROT, atlas.shape)


if __name__ == '__main__':
    main()

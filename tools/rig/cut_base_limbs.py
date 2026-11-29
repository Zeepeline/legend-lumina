"""Potong ruas lengan & kaki BASE MODEL dari gambar asli pemilik (godot/assets/char_parts.png baris 2–5) dan
susun ke format template rig: godot/assets/char_limbs_src.png + godot/assets/char_limbs_joints.json.

Format template (juga dipakai untuk karakter baru): sel 32×32, baris = ruas, kolom = arah
(0 bawah, 1 serong bawah, 2 samping/barat, 3 serong atas, 4 atas). Baris: 0 lengan atas depan, 1 lengan atas
belakang, 2 paha depan, 3 paha belakang, 4 lengan bawah+kepalan depan, 5 lengan bawah+kepalan belakang,
6 betis+sepatu depan, 7 betis+sepatu belakang. Pivot tiap ruas = (16, 8). joints.json berisi vektor
pivot→sendi bawah (siku/lutut) tiap ruas atas & arah.

Pengolahan (gambar asli tetap): garis tepi luar dibuang (digambar shader), sisa garis dalam & serpihan
dibersihkan, lengan dibuat kulit polos, lengan bawah diluruskan & tangan jadi kepalan, duri 1 px kaki dibuang.
Lengan dipotong di siku (baris ELBOW_Y), kaki di lutut (baris KNEE_Y).
Jalankan dari akar repo: python3 tools/rig/cut_base_limbs.py && python3 tools/rig/bake_rig_parts.py
"""
import json
import numpy as np
from PIL import Image

SRC = 'godot/assets/char_parts.png'
OUT = 'godot/assets/char_limbs_src.png'
OUT_JOINTS = 'godot/assets/char_limbs_joints.json'
OUTLINE = np.array((20, 16, 19))
CELL, N_DIR, PX, PY = 32, 5, 16, 8
ARM_ROWS, ARM_PIVOT_Y, ELBOW_Y = (2, 3), 12, 17   # baris di char_parts, y bahu & siku di sel 32
LEG_ROWS, LEG_PIVOT_Y, KNEE_Y = (4, 5), 11, 16     # y pinggul & lutut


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



def to_template(cell, px, py):
    """Geser sel agar pivot (px, py) jatuh di (PX, PY)."""
    out = np.zeros_like(cell)
    dx, dy = PX - px, PY - py
    ys, xs = np.nonzero(cell[..., 3] > 0)
    for y, x in zip(ys, xs):
        if 0 <= y + dy < CELL and 0 <= x + dx < CELL:
            out[y + dy, x + dx] = cell[y, x]
    return out


def split(cell, pivot_y, joint_y):
    """Potong ruas di baris sendi: atas = baris ≤ joint_y, bawah = baris > joint_y (pivot di joint_y)."""
    up = cell.copy(); up[joint_y + 1:] = 0
    lo = cell.copy(); lo[:joint_y + 1] = 0
    xs = np.nonzero(cell[joint_y, :, 3] > 0)[0]
    jx = int(round(xs.mean())) if len(xs) else 16
    return up, lo, jx


def main():
    src = np.array(Image.open(SRC).convert('RGBA'))
    sheet = np.zeros((8 * CELL, N_DIR * CELL, 4), np.uint8)
    joints = [[None] * N_DIR for _ in range(4)]

    def put(row, d, cell):
        sheet[row * CELL:(row + 1) * CELL, d * CELL:(d + 1) * CELL] = cell

    for d in range(N_DIR):
        for k, r in enumerate(ARM_ROWS):
            cell = bare_arm(clean_limb(strip_outline(src[r * CELL:(r + 1) * CELL, d * CELL:(d + 1) * CELL])))
            up, lo, ex = split(cell, ARM_PIVOT_Y, ELBOW_Y)
            lo = make_fist(deskew(lo, ex))
            put(k, d, to_template(up, 16, ARM_PIVOT_Y))
            put(4 + k, d, to_template(lo, ex, ELBOW_Y))
            joints[k][d] = [ex - 16, ELBOW_Y - ARM_PIVOT_Y]
        for k, r in enumerate(LEG_ROWS):
            cell = despur(clean_limb(strip_outline(src[r * CELL:(r + 1) * CELL, d * CELL:(d + 1) * CELL])))
            up, lo, kx = split(cell, LEG_PIVOT_Y, KNEE_Y)
            put(2 + k, d, to_template(up, 16, LEG_PIVOT_Y))
            put(6 + k, d, to_template(lo, kx, KNEE_Y))
            joints[2 + k][d] = [kx - 16, KNEE_Y - LEG_PIVOT_Y]
    Image.fromarray(sheet).save(OUT)
    with open(OUT_JOINTS, 'w') as f:
        json.dump(joints, f)
    print('ok', OUT, OUT_JOINTS)


if __name__ == '__main__':
    main()

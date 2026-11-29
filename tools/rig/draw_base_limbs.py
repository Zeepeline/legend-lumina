"""Gambar potongan lengan & kaki BASE MODEL rig secara bersih (lurus, bersendi), tanpa garis tepi
(garis tepi digambar shader). Hasil: godot/assets/char_limbs_src.png — juga berfungsi sebagai TEMPLATE untuk
karakter baru: gambar ulang isi tiap sel dengan pivot & panjang ruas yang sama, animasi langsung bisa dipakai.

Tata letak: sel 32×32, baris = ruas, kolom = arah (0 bawah, 1 serong bawah, 2 samping/barat, 3 serong atas, 4 atas).
Baris: 0 lengan atas depan, 1 lengan atas belakang, 2 paha depan, 3 paha belakang,
       4 lengan bawah+kepalan depan, 5 lengan bawah+kepalan belakang, 6 betis+sepatu depan, 7 betis+sepatu belakang.
Pivot tiap ruas = (16, 8) di dalam sel (bahu / pinggul / siku / lutut). Ruas atas menggantung lurus ke bawah;
sendi bawahnya ada di (16, 8 + JOINT_LEN) — ruas bawah digambar mulai dari pivot sehingga menumpuk 1 px di sendi
(tidak pernah bercelah saat menekuk).
Jalankan dari akar repo: python3 tools/rig/draw_base_limbs.py
"""
import numpy as np
from PIL import Image

OUT = 'godot/assets/char_limbs_src.png'
CELL, PX, PY = 32, 16, 8
N_DIR = 5
UPPER_ARM_LEN = 5   # bahu → siku
THIGH_LEN = 4       # pinggul → lutut

SKIN = {'hi': (234, 190, 142), 'lt': (217, 165, 118), 'md': (192, 142, 102), 'dk': (156, 112, 80)}
SKIN_FAR = {'hi': (205, 156, 112), 'lt': (186, 136, 96), 'md': (160, 116, 82), 'dk': (130, 92, 66)}
PANTS = {'lt': (124, 110, 96), 'md': (102, 90, 80), 'dk': (76, 68, 63)}
PANTS_FAR = {'lt': (102, 90, 80), 'md': (84, 74, 66), 'dk': (64, 57, 53)}
BOOT = {'lt': (138, 98, 68), 'md': (106, 72, 52), 'dk': (74, 50, 38), 'so': (54, 38, 32)}
BOOT_FAR = {'lt': (116, 82, 58), 'md': (90, 61, 45), 'dk': (64, 43, 33), 'so': (46, 33, 28)}


def far(dir_i, is_back):
    """Anggota badan sisi jauh tampak lebih gelap (tampak samping & serong atas)."""
    return is_back and dir_i in (2, 3)


def put(cell, rows):
    """rows: daftar (dy, x0, [warna...]) relatif pivot (x0 relatif PX)."""
    for dy, x0, cols in rows:
        for i, c in enumerate(cols):
            if c is not None:
                cell[PY + dy, PX + x0 + i] = (*c, 255)


def upper_arm(d, back):
    p = SKIN_FAR if far(d, back) else SKIN
    w = [p['lt'], p['md'], p['dk']] if d != 4 else [p['md'], p['lt'], p['md']]
    rows = [(0, -1, [p['lt'], p['hi'], p['md']])]
    rows += [(y, -1, w) for y in range(1, UPPER_ARM_LEN + 1)]
    return rows


def forearm(d, back):
    p = SKIN_FAR if far(d, back) else SKIN
    w = [p['lt'], p['md'], p['dk']] if d != 4 else [p['md'], p['lt'], p['md']]
    rows = [(y, -1, w) for y in range(0, 3)]
    # kepalan 4×4, 1 px lebih lebar dari lengan bawah supaya tetap terbaca saat lengan lurus:
    # pergelangan gelap → buku jari terang → jari → bawah membulat
    k = -2 if d == 2 else -1    # samping: kepalan menonjol ke depan (kiri)
    rows += [(3, k, [p['md'], p['dk'], p['dk'], p['dk']]),
             (4, k, [p['hi'], p['hi'], p['lt'], p['md']]),
             (5, k, [p['lt'], p['lt'], p['md'], p['dk']]),
             (6, k, [None, p['md'], p['dk'], None])]
    return rows


def thigh(d, back):
    p = PANTS_FAR if far(d, back) else PANTS
    if d == 2:
        w = [p['lt'], p['md'], p['md'], p['dk']]
    else:
        w = [p['lt'], p['md'], p['md'], p['dk']]
    return [(y, -2, w) for y in range(0, THIGH_LEN + 1)]


def shin(d, back):
    p = PANTS_FAR if far(d, back) else PANTS
    b = BOOT_FAR if far(d, back) else BOOT
    rows = [(y, -2, [p['lt'], p['md'], p['md'], p['dk']]) for y in range(0, 3)]
    rows += [(3, -2, [p['md'], p['dk'], p['dk'], p['dk']])]          # lipatan celana di atas sepatu
    if d == 2:      # samping: ujung sepatu ke kiri
        rows += [(4, -2, [b['lt'], b['md'], b['md'], b['dk']]),
                 (5, -4, [b['lt'], b['lt'], b['md'], b['md'], b['md'], b['dk']]),
                 (6, -4, [b['so'], b['so'], b['so'], b['so'], b['so'], b['so']])]
    elif d == 1:    # serong bawah: ujung sepatu ke kiri-bawah
        rows += [(4, -2, [b['lt'], b['md'], b['md'], b['dk']]),
                 (5, -3, [b['lt'], b['lt'], b['md'], b['md'], b['dk']]),
                 (6, -3, [b['so'], b['so'], b['so'], b['so'], b['so']])]
    elif d == 0:    # depan: ujung sepatu terlihat sedikit lebih lebar
        rows += [(4, -2, [b['lt'], b['md'], b['md'], b['dk']]),
                 (5, -2, [b['lt'], b['lt'], b['md'], b['dk']]),
                 (6, -2, [b['so'], b['so'], b['so'], b['so']])]
    else:           # membelakangi: tumit
        rows += [(4, -2, [b['md'], b['md'], b['dk'], b['dk']]),
                 (5, -2, [b['md'], b['dk'], b['dk'], b['dk']]),
                 (6, -2, [b['so'], b['so'], b['so'], b['so']])]
    return rows


def main():
    sheet = np.zeros((8 * CELL, N_DIR * CELL, 4), np.uint8)
    makers = [lambda d: upper_arm(d, False), lambda d: upper_arm(d, True),
              lambda d: thigh(d, False), lambda d: thigh(d, True),
              lambda d: forearm(d, False), lambda d: forearm(d, True),
              lambda d: shin(d, False), lambda d: shin(d, True)]
    for r, mk in enumerate(makers):
        for d in range(N_DIR):
            cell = np.zeros((CELL, CELL, 4), np.uint8)
            put(cell, mk(d))
            sheet[r * CELL:(r + 1) * CELL, d * CELL:(d + 1) * CELL] = cell
    Image.fromarray(sheet).save(OUT)
    print('ok', OUT, sheet.shape)


if __name__ == '__main__':
    main()

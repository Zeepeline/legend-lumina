"""Potong BASE MODEL rig langsung dari gambar referensi pemilik (tools/rig/ref/base_ref.jpg, 8 arah, hijau = kosong).

Langkah:
1. Tiap sprite diperkecil ke piksel asli (grid ±4,25 px dicari otomatis per sprite), hijau → transparan.
2. Tiap arah (bawah, serong bawah, samping, serong atas, atas) dipotong jadi kepala, badan, 2 lengan, 2 kaki
   memakai batas kolom/baris di CUT. Bagian badan yang tertutup lengan diisi warna badan di sebelahnya.
   Tampak samping hanya menampilkan 1 lengan & 1 kaki: lengan/kaki belakang = salinan yang digelapkan.
3. Hasil (gambar asli tidak diubah, hanya dipotong):
   - godot/assets/char_parts.png  baris 0 kepala, baris 1 badan (sel 32, pusat sel = node Head/Torso)
   - godot/assets/char_limbs_src.png  8 ruas × 5 arah, pivot (16, 8) (format template karakter baru)
   - godot/assets/char_limbs_joints.json  vektor pivot→siku/lutut tiap ruas atas & arah
   - godot/assets/char_rig_pivots.json  posisi bahu/pinggul relatif badan per arah
Lalu: python3 tools/rig/bake_rig_parts.py
Baris acuan (piksel asli, tinggi sprite 42, baris 41 = telapak): node badan = baris 25, bahu = 20, siku = 25,
pinggul = 31, lutut = 36; pusat sel kepala = baris 8.
"""
import json
import numpy as np
from PIL import Image

REF = 'tools/rig/ref/base_ref.jpg'
OUT_PARTS = 'godot/assets/char_parts.png'
OUT_LIMBS = 'godot/assets/char_limbs_src.png'
OUT_JOINTS = 'godot/assets/char_limbs_joints.json'
OUT_PIVOTS = 'godot/assets/char_rig_pivots.json'
CELL = 32
DIRS = ['S', 'SW', 'W', 'NW', 'N']
BOXES = {'S': (0, 256, 0, 286), 'SW': (256, 512, 0, 286), 'W': (512, 768, 0, 286),
         'N': (0, 256, 286, 572), 'NW': (256, 512, 286, 572)}
ROW_TORSO, ROW_SHOULDER, ROW_ELBOW, ROW_HIP, ROW_KNEE, ROW_HEAD = 25, 20, 25, 31, 36, 8

# Batas potong per arah (kolom inklusif). Lengan: (kolom_min, kolom_max, baris_min, baris_max) — boleh beberapa kotak.
# 'arm_f' = lengan depan rig (ArmFront, sisi kanan layar kecuali samping), 'arm_b' = ArmBack.
# Kaki mulai baris 32 (kecuali disebut); 'leg_f' = LegFront (kanan layar), 'leg_b' = LegBack.
CUT = {
    'S':  {'head': 16, 'arm_b': [(0, 5, 18, 31)], 'arm_f': [(18, 23, 18, 31)],
           'leg_b': [(0, 11, 32, 41)], 'leg_f': [(12, 23, 32, 41)]},
    'SW': {'head': 16, 'arm_b': [(0, 4, 17, 29)], 'arm_f': [(15, 20, 18, 26), (16, 20, 27, 32)],
           'leg_b': [(0, 9, 32, 41)], 'leg_f': [(10, 15, 32, 32), (10, 20, 33, 41)]},
    'W':  {'head': 16, 'arm_f': [(6, 10, 18, 25), (4, 10, 26, 32)],
           'leg_f': [(0, 16, 33, 41)], 'mirror_back': True},
    'NW': {'head': 15, 'arm_b': [(0, 5, 18, 32)], 'arm_f': [(16, 20, 16, 28)],
           'leg_b': [(0, 11, 32, 41)], 'leg_f': [(12, 20, 32, 41)]},
    'N':  {'head': 15, 'arm_b': [(0, 5, 17, 30)], 'arm_f': [(18, 23, 17, 30)],
           'leg_b': [(0, 11, 32, 41)], 'leg_f': [(12, 23, 32, 41)]},
}


def extract(im, box):
    """Sprite → piksel asli (RGBA), dipangkas, tinggi 42."""
    G = (im[..., 1] > 150) & (im[..., 1] - im[..., 0] > 60) & (im[..., 1] - im[..., 2] > 60)
    x0, x1, y0, y1 = box
    ys, xs = np.nonzero(~G[y0:y1, x0:x1])
    bx0, bx1, by0, by1 = xs.min() + x0, xs.max() + x0, ys.min() + y0, ys.max() + y0
    crop = im[by0 - 6:by1 + 7, bx0 - 6:bx1 + 7]
    best = None
    for s in np.arange(4.1, 4.45, 0.01):
        for ox in np.arange(0, s, 0.25):
            for oy in np.arange(0, s, 0.25):
                H = int((crop.shape[0] - oy) / s) - 1
                W = int((crop.shape[1] - ox) / s) - 1
                yy = oy + (np.arange(H) + 0.5) * s
                xx = ox + (np.arange(W) + 0.5) * s
                c = crop[np.round(yy).astype(int)][:, np.round(xx).astype(int)]
                a = crop[np.round(yy - s * .32).astype(int)][:, np.round(xx - s * .32).astype(int)]
                b = crop[np.round(yy + s * .32).astype(int)][:, np.round(xx + s * .32).astype(int)]
                err = np.abs(c - a).mean() + np.abs(c - b).mean()
                if best is None or err < best[0]:
                    best = (err, s, ox, oy)
    _, s, ox, oy = best
    H = int((crop.shape[0] - oy) / s)
    W = int((crop.shape[1] - ox) / s)
    out = np.zeros((H, W, 4), np.uint8)
    for j in range(H):
        for i in range(W):
            cy, cx = oy + (j + .5) * s, ox + (i + .5) * s
            c = np.median(crop[int(cy) - 1:int(cy) + 2, int(cx) - 1:int(cx) + 2].reshape(-1, 3), 0)
            out[j, i, :3] = np.clip(c, 0, 255)
            out[j, i, 3] = 0 if c[1] - max(c[0], c[2]) > 25 else 255
    ys, xs = np.nonzero(out[..., 3])
    return out[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


OUTLINE = np.array((20, 16, 19))


def strip_outline(img):
    """Buang garis tepi luar ruas (piksel gelap yang bersentuhan dengan area kosong, 2×); shader menggambar ulang."""
    a = img.copy()
    for _ in range(2):
        al = a[..., 3] > 0
        dark = al & (a[..., :3].astype(int).sum(-1) < 140)
        p = np.pad(~al, 1, constant_values=True)
        edge = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        a[dark & edge] = 0
    return a


def segment(src, mask):
    seg = src.copy()
    seg[~mask] = 0
    return strip_outline(seg)


def box_mask(shape, boxes):
    m = np.zeros(shape[:2], bool)
    for c0, c1, r0, r1 in boxes:
        m[r0:r1 + 1, c0:c1 + 1] = True
    return m


def is_dark(px):
    return int(px[:3].astype(int).sum()) < 120


def inpaint_rows(img, hole):
    """Isi lubang badan (bekas lengan) dengan warna badan terdekat di baris yang sama (bukan garis gelap)."""
    out = img.copy()
    for y, x in zip(*np.nonzero(hole)):
        best = None
        for d in range(1, img.shape[1]):
            for xx in (x + d, x - d):
                if 0 <= xx < img.shape[1] and out[y, xx, 3] and not hole[y, xx] and not is_dark(out[y, xx]):
                    best = out[y, xx]
                    break
            if best is not None:
                break
        if best is not None:
            out[y, x] = best
    return out


def darker(img, k=0.78):
    out = img.copy()
    out[..., :3] = (out[..., :3].astype(float) * k).astype(np.uint8)
    return out


def place(dst, src_img, mask, src_cx, src_cy, dst_cx, dst_cy):
    """Salin piksel mask dari src (titik acuan src_cx,src_cy) ke dst (titik acuan dst_cx,dst_cy)."""
    for y, x in zip(*np.nonzero(mask & (src_img[..., 3] > 0))):
        ty, tx = y - src_cy + dst_cy, x - src_cx + dst_cx
        if 0 <= ty < dst.shape[0] and 0 <= tx < dst.shape[1]:
            dst[ty, tx] = src_img[y, x]


def seg_center(img, mask, row):
    """Kolom tengah ruas di satu baris (dipakai untuk pivot/sendi)."""
    for dr in (0, -1, 1, -2, 2):
        xs = np.nonzero(mask[row + dr] & (img[row + dr, :, 3] > 0))[0]
        if len(xs):
            return int(round(xs.mean()))
    return None


def main():
    im = np.array(Image.open(REF).convert('RGB')).astype(float)
    parts = np.zeros((6 * CELL, 5 * CELL, 4), np.uint8)
    limbs = np.zeros((8 * CELL, 5 * CELL, 4), np.uint8)
    joints = [[None] * 5 for _ in range(4)]
    pivots = {}
    names = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north'}
    for d, key in enumerate(DIRS):
        spr = extract(im, BOXES[key])
        spr = np.pad(spr, ((0, 0), (2, 2), (0, 0)))   # ruang untuk kotak potong di tepi
        assert spr.shape[0] == 42, (key, spr.shape)
        cut = CUT[key]
        sh = spr.shape
        head = np.zeros(sh[:2], bool); head[:cut['head'] + 1] = True
        arm_f = box_mask(sh, [(c0 + 2, c1 + 2, r0, r1) for c0, c1, r0, r1 in cut['arm_f']])
        arm_b = box_mask(sh, [(c0 + 2, c1 + 2, r0, r1) for c0, c1, r0, r1 in cut.get('arm_b', [])])
        leg_f = box_mask(sh, [(c0 + 2, c1 + 2, r0, r1) for c0, c1, r0, r1 in cut['leg_f']])
        leg_b = box_mask(sh, [(c0 + 2, c1 + 2, r0, r1) for c0, c1, r0, r1 in cut.get('leg_b', [])])
        arm_f &= ~head; arm_b &= ~head
        leg_f &= ~(arm_f | arm_b); leg_b &= ~(arm_f | arm_b)
        torso = ~(head | arm_f | arm_b | leg_f | leg_b) & (spr[..., 3] > 0)
        # lubang badan di balik lengan (lengan menempel di dalam siluet badan) → diisi warna badan
        hole = np.zeros(sh[:2], bool)
        for y in range(sh[0]):
            xs = np.nonzero(torso[y])[0]
            if len(xs):
                hole[y, xs.min():xs.max() + 1] |= (arm_f[y, xs.min():xs.max() + 1] | arm_b[y, xs.min():xs.max() + 1])
        body = spr.copy()
        body[~(torso | hole)] = 0
        body = inpaint_rows(body, hole)
        torso_full = torso | hole
        txs = np.nonzero(torso_full[17:30].any(0))[0]
        cx = int(round((txs.min() + txs.max()) / 2))
        # kepala & badan
        place(parts[0:CELL, d * CELL:(d + 1) * CELL], spr, head, cx, ROW_HEAD, 16, 16)
        place(parts[CELL:2 * CELL, d * CELL:(d + 1) * CELL], body, torso_full, cx, ROW_TORSO, 16, 16)
        # lengan & kaki: (mask, gambar, indeks ruas atas, baris pivot, baris sendi)
        specs = [(arm_f, spr, 0, ROW_SHOULDER, ROW_ELBOW), (arm_b, spr, 1, ROW_SHOULDER, ROW_ELBOW),
                 (leg_f, spr, 2, ROW_HIP, ROW_KNEE), (leg_b, spr, 3, ROW_HIP, ROW_KNEE)]
        if cut.get('mirror_back'):   # samping: lengan & kaki belakang = salinan depan, digelapkan
            specs[1] = (arm_f, darker(spr), 1, ROW_SHOULDER, ROW_ELBOW)
            specs[3] = (leg_f, darker(spr), 3, ROW_HIP, ROW_KNEE)
        piv = {}
        for mask, src, k, r_piv, r_joint in specs:
            px = seg_center(src, mask, r_piv + 1 if k >= 2 else r_piv)
            jx = seg_center(src, mask, r_joint)
            up = mask.copy(); up[r_joint + 1:] = False
            lo = mask.copy(); lo[:r_joint + 1] = False
            cell_u = limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL]
            cell_l = limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL]
            place(cell_u, segment(src, up), up, px, r_piv, 16, 8)
            place(cell_l, segment(src, lo), lo, jx, r_joint, 16, 8)
            joints[k][d] = [jx - px, r_joint - r_piv]
            piv[['ax_f', 'ax_b', 'lx_f', 'lx_b'][k]] = px - cx
        pivots[names[key]] = piv
    Image.fromarray(parts).save(OUT_PARTS)
    Image.fromarray(limbs).save(OUT_LIMBS)
    json.dump(joints, open(OUT_JOINTS, 'w'))
    json.dump(pivots, open(OUT_PIVOTS, 'w'), indent=1)
    print('ok', pivots)


if __name__ == '__main__':
    main()

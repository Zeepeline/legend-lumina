"""Potong karakter berpose T, 8 arah (gambar pemilik berlatar hijau) untuk rig base model → skin 8 arah.

Beda dengan cut_character.py (tangan menggantung, 5 arah + cermin):
- 8 arah: kolom 0–4 = S, SW, W, NW, N; kolom 5–7 = NE, E, SE. Gambar arah timur DICERMINKAN di sini, lalu rig
  membaliknya lagi (rig.scale.x = −1, sama seperti arah timur biasa) → tampil sesuai gambar asli, semua animasi
  tetap terpakai, dan tangan kanan tetap tangan kanan.
- Lengan pose T (mendatar) dipotong lalu diputar TEPAT 90° (tanpa kehilangan piksel) supaya menggantung = pose
  diam rig. Tampak samping: lengan yang mengarah ke kamera (kepalan dari depan) dibuang dari badan & disimpan di
  fist_toward.png (untuk pukulan ke arah kamera); lengan diam tampak samping = lengan kanan tampak depan.
- Karakter boleh lebih besar dari MC: sel kepala/badan `part_cell`, dan rig diangkat `lift` piksel (kaki lebih
  panjang) — tinggi badan & pinggul relatif badan tetap sama dengan MC, jadi semua animasi tetap cocok.

Config: tools/rig/chars/<nama>/tpose.json. Koordinat = piksel sprite asli (arah timur: SESUDAH dicerminkan).
Hasil di godot/assets/rig/<nama>/ (format sama dengan cut_character.py) → bake_rig_parts.py --char <nama>.
Jalankan dari akar repo: python3 tools/rig/cut_tpose.py bandit
"""
import json
import os
import sys
import importlib.util
import numpy as np
from PIL import Image

_spec = importlib.util.spec_from_file_location('cc', os.path.join(os.path.dirname(__file__), 'cut_character.py'))
cc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cc)

CELL = 32                      # sel ruas (pivot 16, 8) — sama dengan semua karakter
COLS = ['S', 'SW', 'W', 'NW', 'N', 'NE', 'E', 'SE']
NAMES = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north',
         'NE': 'north_east', 'E': 'east', 'SE': 'south_east'}
EAST = ('NE', 'E', 'SE')
MC_TORSO_ABOVE_GROUND = 17     # node badan MC = 17 baris di atas tanah; pinggul = badan + 6


OUTLINE = np.array((20, 16, 19))


def strip_outline(img):
    """Buang garis tepi luar (piksel HAMPIR HITAM yang bersentuhan dengan kosong, 2×; shader menggambar ulang).
    Beda dengan cut_character: celana/baju gelap (mis. 65,33,29) tidak ikut terbuang."""
    a = img.copy()
    for _ in range(2):
        al = a[..., 3] > 0
        dark = al & (np.abs(a[..., :3].astype(int) - OUTLINE).sum(-1) < 40)
        p = np.pad(~al, 1, constant_values=True)
        edge = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:]
        a[dark & edge] = 0
    return a


def segment(src, mask):
    seg = src.copy()
    seg[~mask] = 0
    return strip_outline(seg)


def arm_piece(spr, side, sx, ex, r0, r1, target_row):
    """Lengan pose T di sisi kiri ('L', x < sx) atau kanan ('R', x > sx) baris r0..r1 → (atas, bawah, panjang
    lengan atas, baris tengah lengan). Diputar 90° supaya menggantung; pivot bahu = (0, 0)."""
    H, W = spr.shape[:2]
    m = np.zeros((H, W), bool)
    if side == 'L':
        m[r0:r1 + 1, :sx] = True
    else:
        m[r0:r1 + 1, sx + 1:] = True
    m &= spr[..., 3] > 0
    col = sx - 1 if side == 'L' else sx + 1
    rows = np.nonzero(m[:, col])[0]
    pr = int(round(rows.mean())) if len(rows) else (r0 + r1) // 2
    e = abs(ex - sx)
    drop = pr - target_row   # bahu asli lebih rendah dari node bahu rig (badan −5) → gambar lengan digeser turun
    up = np.zeros((CELL, CELL, 4), np.uint8)
    lo = np.zeros((CELL, CELL, 4), np.uint8)
    for y, x in zip(*np.nonzero(m)):
        dx, dy = x - sx, y - pr
        if side == 'L':          # ke kiri → putar berlawanan jarum jam: (−1, 0) → (0, 1)
            nx, ny = dy, -dx
        else:                    # ke kanan → searah jarum jam: (1, 0) → (0, 1)
            nx, ny = -dy, dx
        if ny < e:
            ty, tx = 8 + ny + drop, 16 + nx
            if 0 <= ty < CELL and 0 <= tx < CELL:
                up[ty, tx] = spr[y, x]
        else:
            ty, tx = 8 + ny - e, 16 + nx
            if 0 <= ty < CELL and 0 <= tx < CELL:
                lo[ty, tx] = spr[y, x]
    return strip_outline(up), strip_outline(lo), e + drop, pr, m


def main(name):
    cfg = json.load(open('tools/rig/chars/%s/tpose.json' % name))
    out = cfg['out']
    os.makedirs(out, exist_ok=True)
    pc = cfg['part_cell']
    n = len(COLS)
    parts = np.zeros((2 * pc, n * pc, 4), np.uint8)
    limbs = np.zeros((8 * CELL, n * CELL, 4), np.uint8)
    toward = np.zeros((CELL, n * CELL, 4), np.uint8)
    joints = [[[0, 5]] * n for _ in range(4)]
    pivots = {}
    leg_len = cfg['leg_len']                 # tanah → pinggul ASLI
    # node badan rig = 5 baris di bawah bahu (sama dengan MC, karena animasi memasang bahu di badan −5 & pinggul
    # di badan +6). Badan bandit lebih panjang → node pinggul rig ada di atas pinggul asli: gambar paha digeser
    # turun di selnya (dh) & sendi lutut ikut. Seluruh rig diangkat `lift` supaya kaki tetap di tanah.
    T = cfg['torso_above_ground']
    lift = T - MC_TORSO_ABOVE_GROUND
    dh = (T - 6) - leg_len
    tcy = cfg['torso_cell_y']
    side_arm = None                          # lengan diam tampak samping = lengan kanan tampak depan
    order = sorted(COLS, key=lambda k: cfg['dirs'][k].get('side', False))   # tampak samping terakhir
    for key in order:
        d = COLS.index(key)
        c = cfg['dirs'][key]
        spr = np.array(Image.open('tools/rig/chars/%s/native/%d.png' % (name, c['native'])).convert('RGBA'))
        if key in EAST:
            spr = spr[:, ::-1].copy()
        H, W = spr.shape[:2]
        ground = H - 1
        r_hip = ground - leg_len
        r_torso = ground - T
        r_knee = c.get('knee', r_hip + 9)
        al = spr[..., 3] > 0
        head = np.zeros((H, W), bool); head[:c['head'] + 1] = True
        head &= al
        arms = np.zeros((H, W), bool)
        piv = {}
        if not c.get('side'):
            r0, r1 = c['arm_rows']
            res = {}
            for side, sx, ex in (('L', c['shoulder'][0], c['elbow'][0]), ('R', c['shoulder'][1], c['elbow'][1])):
                up, lo, e, pr, m = arm_piece(spr, side, sx, ex, r0, r1, r_torso - 5)
                res[side] = (up, lo, e, pr, sx)
                arms |= m
            # lengan depan (ArmFront) = sisi kanan layar, belakang = kiri (sama dengan karakter lain)
            for k, side in ((0, 'R'), (1, 'L')):
                up, lo, e, pr, sx = res[side]
                limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL] = up
                limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL] = lo
                joints[k][d] = [0, e]
            if key == 'S':
                side_arm = res['R']
        else:
            x0, x1, y0, y1 = c['toward']
            arms[y0:y1 + 1, x0:x1 + 1] = True
            arms &= al & ~head
            # kepalan yang mengarah ke kamera disimpan utuh (dengan garis tepi) untuk pukulan
            ys, xs = np.nonzero(arms)
            fy, fx = int(round(ys.mean())), int(round(xs.mean()))
            cc.place(toward[:, d * CELL:(d + 1) * CELL], spr, arms, fx, fy, 16, 16)
        # kain (rok/cawat) merah di depan kaki ikut BADAN (rig: kaki di balik badan, `legs_behind`) — kaki yang
        # tertutup kain diisi warna kaki di baris yang sama supaya tidak bolong saat melangkah
        rgb = spr[..., :3].astype(int)
        yy = np.arange(H)[:, None] * np.ones((1, W), int)
        kilt = al & ~head & (yy >= r_hip - 3) & (rgb[..., 0] > 100) & (rgb[..., 1] < 60) \
            & (rgb[..., 2] >= rgb[..., 1] - 2) & (rgb[..., 0] - rgb[..., 1] > 60)   # merah kain (bukan sepatu)
        legs, leg_imgs = [], []
        for k, box_key in ((2, 'leg_f'), (3, 'leg_b')):
            b = c.get(box_key)
            if b is None:
                legs.append(None); leg_imgs.append(None)
                continue
            box = cc.box_mask(spr.shape, [b]) & al & ~head & ~arms
            lh = box & kilt
            src_ok = box & ~kilt & (np.abs(rgb - OUTLINE).sum(-1) >= 40)
            li = spr.copy(); li[~box] = 0
            if lh.any() and src_ok.any():   # kain di kotak kaki → warna kaki terdekat
                from scipy import ndimage
                _, (iy, ix) = ndimage.distance_transform_edt(~src_ok, return_indices=True)
                li[lh] = spr[iy[lh], ix[lh]]
            legs.append(box); leg_imgs.append(li)
        # piksel di bawah pinggul di luar kotak kaki & bukan kain → kaki yang kotaknya paling dekat
        rest = al & ~head & ~arms & ~kilt & (yy > r_hip + 1)
        for m in legs:
            if m is not None:
                rest &= ~m
        boxes = [(k, c.get(bk)) for k, bk in ((0, 'leg_f'), (1, 'leg_b')) if c.get(bk) is not None]
        for y, x in zip(*np.nonzero(rest)):
            k = min(boxes, key=lambda kb: abs(x - (kb[1][0] + kb[1][1]) / 2))[0]
            legs[k][y, x] = True
            leg_imgs[k][y, x] = spr[y, x]
        torso = al & ~head & ~arms
        for m in legs:
            if m is not None:
                torso &= ~m
        torso |= kilt & ~head & ~arms
        # sisa garis tipis (≤ 2 px) di bawah pinggul yang bukan kain → buang
        for y in range(r_hip, H):
            row = torso[y] & ~kilt[y]
            xs = np.nonzero(row)[0]
            for run in np.split(xs, np.nonzero(np.diff(xs) > 1)[0] + 1) if len(xs) else []:
                if len(run) <= 2:
                    torso[y, run] = False
        hole = np.zeros((H, W), bool)
        if c.get('side'):   # bekas lengan di depan badan → isi warna badan selebar badan (diukur di sabuk)
            bx = np.nonzero(torso[r_hip - 6:r_hip].any(0))[0]
            for y in range(H):
                hole[y, bx.min():bx.max() + 1] |= arms[y, bx.min():bx.max() + 1]
            hole &= ~head
        body = spr.copy()
        body[~(torso | hole)] = 0
        if c.get('side'):
            # bekas kepalan di depan dada: lanjutkan baju dari BAWAH (kolom yang sama) — isi per baris membuat
            # belang (warna kerah bulu & kulit ikut terulang)
            for x in range(W):
                ys = np.nonzero(hole[:, x])[0]
                if not len(ys):
                    continue
                y = ys.max() + 1
                while y < H and not (torso[y, x] and np.abs(rgb[y, x] - OUTLINE).sum() >= 40):
                    y += 1
                if y < H:
                    body[ys, x] = spr[y, x]
        filled = hole.copy()
        if c.get('side'):
            hole = hole & (body[..., 3] == 0)
        body = cc.inpaint_rows(body, hole)
        torso_full = torso | filled
        txs = np.nonzero(torso_full[r_torso - 4:r_hip].any(0))[0]
        cx = int(round((txs.min() + txs.max()) / 2))
        r_headc = r_torso - cfg['head_center_above_torso']
        cc.place(parts[0:pc, d * pc:(d + 1) * pc], spr, head, cx, r_headc, pc // 2, pc // 2)
        cc.place(parts[pc:2 * pc, d * pc:(d + 1) * pc], body, torso_full, cx, r_torso, pc // 2, tcy)
        if c.get('side'):
            up, lo, e, pr, sx = side_arm
            for k, dark in ((0, False), (1, True)):
                limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL] = cc.darker(up) if dark else up
                limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL] = cc.darker(lo) if dark else lo
                joints[k][d] = [0, e]
            piv['ax_f'], piv['ax_b'] = c.get('arm_x', [0, -1])
        else:
            piv['ax_f'] = c['shoulder'][1] - cx
            piv['ax_b'] = c['shoulder'][0] - cx
        for k in (2, 3):
            m = legs[k - 2]
            back_copy = False
            if m is None:            # tampak samping: kaki belakang = salinan kaki depan digelapkan
                m = legs[0]
                back_copy = True
            src0 = leg_imgs[0 if back_copy else k - 2]
            px = cc.seg_center(src0, m, max(r_hip + 1, int(np.nonzero(m.any(1))[0].min())))
            jx = cc.seg_center(src0, m, r_knee)
            up = m.copy(); up[r_knee + 1:] = False
            lo = m.copy(); lo[:r_knee + 1] = False
            src = leg_imgs[0 if back_copy else k - 2]
            su, sl = segment(src, up), segment(src, lo)
            if back_copy:
                su, sl = cc.darker(su), cc.darker(sl)
            cc.place(limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL], su, up, px, r_hip, 16, 8 + dh)
            cc.place(limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL], sl, lo, jx, r_knee, 16, 8)
            joints[k][d] = [jx - px, r_knee - r_hip + dh]
            piv['lx_f' if k == 2 else 'lx_b'] = px - cx
        pivots[NAMES[key]] = piv
    Image.fromarray(parts).save(out + '/parts.png')
    Image.fromarray(limbs).save(out + '/limbs_src.png')
    Image.fromarray(toward).save(out + '/fist_toward.png')
    json.dump({'joints': joints, 'pivots': pivots, 'n_dirs': n, 'legs_behind': True, 'part_cell': pc, 'lift': lift, 'torso_offset_y': pc // 2 - tcy,
               'view': cfg['view'], 'head_offset_y': -(cfg['head_center_above_torso'] - 9)},
              open(out + '/rig.json', 'w'), indent=1)
    print('ok', name, 'lift', lift, 'dh', dh)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'bandit')

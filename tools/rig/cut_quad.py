"""Potong hewan BERKAKI EMPAT (mis. kuda) untuk rig hewan (godot/systems/animals/quad_rig.gd) dari gambar 8 arah
berlatar hijau milik pemilik. Seperti cut_character.py: piksel hanya dipotong (tidak digambar ulang).

Potongan: badan (diam), kepala+leher (diputar di pangkal leher), ekor (diputar di pangkal), 4 kaki × 2 ruas
(paha/lengan atas + betis/kaki bawah berkuku, sendi di baris JOINT). Kaki yang tidak terlihat (mis. kaki depan
jauh di tampak samping) = salinan kaki dekat yang digelapkan; kaki yang tertutup badan (kaki belakang di tampak
depan, kaki depan di tampak belakang) dikosongkan.
Ruas: 0 depan-dekat, 1 depan-jauh, 2 belakang-dekat, 3 belakang-jauh (atas), 4–7 bawahnya, 8 kepala, 9 ekor.
Hasil godot/assets/rig/<nama>/: body.png (5 sel 80×80, pusat sel = node Body), limbs_src.png (10 ruas × 5 arah,
sel 64, pivot (32,16) — kepala & ekor pivot (32,32)), rig.json (posisi pivot relatif Body, sendi, urutan gambar).
Lalu: python3 tools/rig/bake_quad.py <nama>
Batas potong per arah ada di DIRS di bawah (koordinat piksel asli sprite, baris 0 = atas, tanah = baris terakhir).
Jalankan dari akar repo: python3 tools/rig/cut_quad.py horse
"""
import json
import os
import sys
import importlib.util
import numpy as np
from PIL import Image

sys.path.insert(0, os.path.dirname(__file__))
from bake_rig_parts import upscale, sc  # noqa: E402

_spec = importlib.util.spec_from_file_location('cc', os.path.join(os.path.dirname(__file__), 'cut_character.py'))
cc = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(cc)

BODY_CELL, CELL = 80, 64
NAMES = ['S', 'SW', 'W', 'NW', 'N']
FACING = {'S': (0, 1), 'SW': (-0.7, 0.7), 'W': (-1, 0), 'NW': (-0.7, -0.7), 'N': (0, -1)}
LONG = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north'}

# Tiap arah: box (kotak di gambar, urutan panduan), head(x,y)/tail(x,y) → bool, kaki: (kotak kol0,kol1,brs0,brs1,
# baris sendi) atau 'copy:<ruas>' (salinan digelapkan, geser dx) atau None (tertutup badan); pivot kepala/ekor.
HORSE = {
    'pixel_size': [5.55, 5.95], 'tidy': 45,
    'scale': 1.25,   # diperbesar (keputusan pemilik 2026-11-29: kuda & gerobak terlalu kecil dibanding orang)
    'dirs': {
        'W':  {'box': 2, 'head': lambda x, y: y <= 24 and x < 22 - (y - 10) * 0.92, 'head_pivot': (19, 14),
               'tail': lambda x, y: x >= 46 and y >= 13, 'tail_pivot': (46, 16), 'tail_behind': True,
               'legs': [(13, 21, 30, 44, 36), ('copy', 0, 4), (39, 47, 30, 44, 35), (31, 38, 30, 44, 35)]},
        'SW': {'box': 1, 'head': lambda x, y: y <= 24 and x < 20 - (y - 8) * 0.75, 'head_pivot': (17, 13),
               'tail': lambda x, y: x >= 34, 'tail_pivot': (34, 11), 'tail_behind': True,
               'legs': [(14, 20, 28, 44, 35), (8, 13, 28, 44, 35), (27, 35, 28, 44, 32), (21, 26, 28, 44, 32)]},
        'NW': {'box': 3, 'head': lambda x, y: (y <= 16 and x <= 16) or (y <= 19 and x <= 10), 'head_pivot': (12, 15),
               'tail': lambda x, y: 25 <= x <= 31 and 23 <= y <= 40, 'tail_pivot': (27, 24), 'tail_behind': False,
               'legs': [(4, 12, 28, 49, 35), ('copy', 0, 3), (18, 25, 36, 49, 43), (28, 36, 31, 49, 40)]},
        'S':  {'box': 0, 'fill_under_head': True, 'head': lambda x, y: y <= 25 and 3 <= x <= 15, 'head_pivot': (9, 22),
               'tail': None, 'tail_pivot': (9, 20), 'tail_behind': True,
               'legs': [(10, 19, 34, 44, 39), (0, 9, 34, 44, 39), None, None]},
        'N':  {'box': 4, 'fill_under_head': True, 'head': lambda x, y: y <= 20, 'head_pivot': (9, 19), 'head_behind': True,
               'tail': lambda x, y: 5 <= x <= 12 and 27 <= y <= 47, 'tail_pivot': (9, 28), 'tail_behind': False,
               'legs': [None, None, (10, 18, 36, 52, 42), (0, 9, 36, 52, 42)]},
    },
}
CHARS = {'horse': HORSE}


def seg(src, mask):
    """Ruas dengan garis tepi ASLI (tidak dibuang): kaki kuda tipis & berbayang gelap, jadi pembuangan garis tepi
    ala rig manusia ikut memakan isinya. Rig hewan tidak memakai shader garis tepi."""
    out = src.copy()
    out[~mask] = 0
    return out


def scaled_dir(c, f):
    """Batas potong per arah (koordinat piksel asli) → koordinat gambar yang diperbesar f×."""
    if f == 1:
        return c
    o = dict(c)
    for k in ('head', 'tail'):
        fn = c.get(k)
        if fn is not None:
            o[k] = (lambda g: (lambda x, y: g((x + 0.5) / f - 0.5, (y + 0.5) / f - 0.5)))(fn)
    for k in ('head_pivot', 'tail_pivot'):
        o[k] = (sc(c[k][0], f), sc(c[k][1], f))
    legs = []
    for spec in c['legs']:
        if spec is None:
            legs.append(None)
        elif isinstance(spec[0], str):
            legs.append((spec[0], spec[1], int(round(spec[2] * f))))
        else:
            c0, c1, r0, r1, rj = spec
            legs.append((sc(c0 - 0.5, f) + 1, sc(c1 + 0.5, f), sc(r0 - 0.5, f) + 1, sc(r1 + 0.5, f), sc(rj + 0.5, f)))
    o['legs'] = legs
    return o


def keep_big(m, small=6):
    """Buang komponen (8-arah) yang kecil (< small piksel) kecuali komponen terbesar."""
    H, W = m.shape
    lab = np.zeros((H, W), int); comps = []
    for y0, x0 in zip(*np.nonzero(m)):
        if lab[y0, x0]:
            continue
        stack = [(y0, x0)]; pts = []
        while stack:
            y, x = stack.pop()
            if 0 <= y < H and 0 <= x < W and m[y, x] and not lab[y, x]:
                lab[y, x] = 1; pts.append((y, x))
                stack += [(y + dy, x + dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx]
        comps.append(pts)
    out = m.copy()
    if comps:
        big = max(comps, key=len)
        for pts in comps:
            if pts is not big and len(pts) < small:
                for y, x in pts:
                    out[y, x] = False
    return out


def boxes(im):
    H, W = im.shape[:2]
    return [(0, W // 4, 0, H // 2), (W // 4, W // 2, 0, H // 2), (W // 2, 3 * W // 4, 0, H // 2),
            (3 * W // 4, W, 0, H // 2), (0, W // 4, H // 2, H)]


def fn_mask(shape, f):
    m = np.zeros(shape[:2], bool)
    if f is None:
        return m
    for y in range(shape[0]):
        for x in range(shape[1]):
            m[y, x] = f(x, y)
    return m


def main(name):
    cfg = CHARS[name]
    out = 'godot/assets/rig/%s' % name
    os.makedirs(out, exist_ok=True)
    im = np.array(Image.open('tools/rig/chars/%s/ref.jpg' % name).convert('RGB')).astype(float)
    bx = boxes(im)
    body_sheet = np.zeros((BODY_CELL, 5 * BODY_CELL, 4), np.uint8)
    limbs = np.zeros((10 * CELL, 5 * CELL, 4), np.uint8)
    data = {}
    for d, key in enumerate(NAMES):
        c = cfg['dirs'][key]
        spr = cc.tidy(cc.extract(im, bx[c['box']], cfg['pixel_size']), cfg['tidy'])
        # sisa warna latar hijau (JPEG) di dalam gambar → warna tetangga non-hijau terdekat
        si = spr.astype(int)
        g = (spr[..., 3] > 0) & (si[..., 1] > 110) & (si[..., 1] > si[..., 0] + 10) & (si[..., 1] > si[..., 2] + 10)
        # hijau gelap kekuningan (mis. 35,57,10) juga sisa latar; garis tepi hitam-kehijauan (g ≤ 40) tetap
        g |= (spr[..., 3] > 0) & (si[..., 1] > 40) & (si[..., 1] > si[..., 0] + 15) & (si[..., 1] > si[..., 2] + 15)
        for y, x in zip(*np.nonzero(g)):
            for dy, dx in ((0, 1), (0, -1), (1, 0), (-1, 0), (1, 1), (-1, -1), (1, -1), (-1, 1)):
                yy, xx = y + dy, x + dx
                if 0 <= yy < spr.shape[0] and 0 <= xx < spr.shape[1] and spr[yy, xx, 3] and not g[yy, xx]:
                    spr[y, x] = spr[yy, xx]
                    break
        os.makedirs('tools/rig/chars/%s/native' % name, exist_ok=True)
        Image.fromarray(spr).save('tools/rig/chars/%s/native/%s.png' % (name, key))
        f = cfg.get('scale', 1)
        if f != 1:
            spr = upscale(spr, f)
            c = scaled_dir(c, f)
        H, W = spr.shape[:2]
        solid = spr[..., 3] > 0
        head = fn_mask(spr.shape, c['head']) & solid
        tail = fn_mask(spr.shape, c['tail']) & solid & ~head
        legs = []
        taken = head | tail
        for spec in c['legs']:
            if spec is None or isinstance(spec[0], str):
                legs.append(spec)
                continue
            c0, c1, r0, r1, rj = spec
            m = np.zeros(spr.shape[:2], bool)
            m[r0:r1 + 1, c0:c1 + 1] = True
            m &= solid & ~taken
            m = keep_big(m)   # serpihan garis tepi kaki tetangga di kotak ini → lepas melayang saat kaki digeser
            taken |= m
            legs.append((m, rj))
        body = solid & ~taken
        # 2 baris teratas tiap kaki ikut tetap di badan (tumpang-tindih) supaya saat kaki diayun tidak ada lubang
        for spec in legs:
            if spec is not None and not isinstance(spec[0], str):
                ys = np.nonzero(spec[0].any(1))[0]
                top = spec[0].copy(); top[ys.min() + 2:] = False
                body |= top
        # serpihan kecil badan yang tersisa di sela kaki dibuang (komponen ≤ 4 piksel)
        lab = np.zeros(body.shape, int); n = 0
        for y0, x0 in zip(*np.nonzero(body)):
            if lab[y0, x0]:
                continue
            n += 1; stack = [(y0, x0)]; comp = []
            while stack:
                y, x = stack.pop()
                if 0 <= y < H and 0 <= x < W and body[y, x] and not lab[y, x]:
                    lab[y, x] = n; comp.append((y, x))
                    stack += [(y + 1, x), (y - 1, x), (y, x + 1), (y, x - 1)]
            if len(comp) <= 4:
                for y, x in comp:
                    body[y, x] = False
        bcx, bcy = W // 2, H - int(round(24 * cfg.get('scale', 1)))   # node Body = piksel ini (tanah = baris H-1)
        body_img = spr.copy()
        if c.get('fill_under_head'):
            # tampak depan/belakang: bagian badan di balik kepala diisi warna badan di sebelahnya (leher),
            # supaya saat kepala turun (makan) tidak tampak lubang
            hole = np.zeros(body.shape, bool)
            for y in range(H):
                xs = np.nonzero(body[y])[0]
                if len(xs) >= 2:
                    hole[y, xs.min():xs.max() + 1] = head[y, xs.min():xs.max() + 1]
            body_img[~(body | hole)] = 0
            body_img = cc.inpaint_rows(body_img, hole)
            body = body | hole
        cc.place(body_sheet[:, d * BODY_CELL:(d + 1) * BODY_CELL], body_img, body, bcx, bcy, BODY_CELL // 2, BODY_CELL // 2)
        info = {'body_ground': H - 1 - bcy, 'legs': [], 'head_behind': bool(c.get('head_behind', False)),
                'tail_behind': bool(c.get('tail_behind', True))}
        for k, spec in enumerate(legs):
            if spec is None:
                info['legs'].append(None)
                continue
            if isinstance(spec[0], str):
                src_k, dx = spec[1], spec[2]
                info['legs'].append({'copy': src_k, 'dx': dx})
                continue
            m, rj = spec
            ys = np.nonzero(m.any(1))[0]
            r_piv = ys.min()
            px = cc.seg_center(spr, m, r_piv + 1)
            jx = cc.seg_center(spr, m, rj)
            up = m.copy(); up[rj + 1:] = False
            lo = m.copy(); lo[:rj + 1] = False
            up, lo = keep_big(up, 12), keep_big(lo, 12)
            cc.place(limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL], seg(spr, up), up, px, r_piv, CELL // 2, CELL // 4)
            cc.place(limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL], seg(spr, lo), lo, jx, rj, CELL // 2, CELL // 4)
            info['legs'].append({'pos': [px - bcx, r_piv - bcy], 'joint': [jx - px, rj - r_piv]})
        # salinan kaki (digelapkan) untuk kaki yang tak terlihat
        for k, li in enumerate(info['legs']):
            if li is not None and 'copy' in li:
                s = li['copy']
                for row in (k, k + 4):
                    srow = s if row == k else s + 4
                    limbs[row * CELL:(row + 1) * CELL, d * CELL:(d + 1) * CELL] = cc.darker(
                        limbs[srow * CELL:(srow + 1) * CELL, d * CELL:(d + 1) * CELL])
                src = info['legs'][s]
                info['legs'][k] = {'pos': [src['pos'][0] + li['dx'], src['pos'][1]], 'joint': src['joint']}
        for part, mask, pv in ((8, head, c['head_pivot']), (9, tail, c['tail_pivot'])):
            if mask.any():
                cc.place(limbs[part * CELL:(part + 1) * CELL, d * CELL:(d + 1) * CELL], seg(spr, mask), mask,
                         pv[0], pv[1], CELL // 2, CELL // 2)
            info['head' if part == 8 else 'tail'] = [pv[0] - bcx, pv[1] - bcy] if mask.any() else None
        # titik kekang (mulut) relatif pivot kepala, untuk tali kekang kusir (HorseCart): sedikit di belakang
        # ujung moncong; tampak depan = dua sisi moncong; tampak belakang = di balik kepala (tertutup)
        f = cfg.get('scale', 1)
        if head.any():
            hv = c['head_pivot']
            fx, fy = FACING[key]
            pts = np.argwhere(head)
            tip = pts[int(np.argmax(pts[:, 1] * fx + pts[:, 0] * fy))]
            tx, ty = float(tip[1]), float(tip[0])
            if key == 'S':
                tx = float(pts[pts[:, 0] >= ty - 1][:, 1].mean())   # tengah moncong (baris terbawah kepala)
                bits = [(tx - 4 * f, ty - 3 * f), (tx + 4 * f, ty - 3 * f)]
            elif key == 'N':
                bits = [(hv[0] - 3 * f, hv[1] - 6 * f), (hv[0] + 3 * f, hv[1] - 6 * f)]
            else:
                kx, ky = tx - fx * 3 * f, ty - fy * 3 * f - 1
                if key == 'NW':   # ujung terjauh = telinga; mulut lebih rendah
                    ky += 5 * f
                bits = [(kx, ky), (kx + 1, ky - 1)]
            info['bit'] = [[int(round(x - hv[0])), int(round(y - hv[1]))] for x, y in bits]
        data[LONG[key]] = info
    Image.fromarray(body_sheet).save(out + '/body.png')
    Image.fromarray(limbs).save(out + '/limbs_src.png')
    json.dump(data, open(out + '/rig.json', 'w'), indent=1, default=int)
    print('ok', name, {k: (v['head'], v['tail']) for k, v in data.items()})


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'horse')

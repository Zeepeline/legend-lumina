"""Gerobak (benda kaku) dari gambar 8 arah berlatar hijau milik pemilik → godot/assets/rig/<nama>/:
cart.png (5 sel CELL_W×CELL_H, titik jangkar = tengah-bawah gerobak di (CELL_W/2, ANCHOR_Y)), wheel.png (roda
tampak samping yang sudah diputar RotSprite tiap 15° sampai satu jarak jari-jari, untuk roda berputar) dan cart.json (ujung tiang penarik
per arah relatif jangkar, roda tampak samping). Pikselnya hanya dipotong (tidak digambar ulang).
Roda samping: piksel roda di bawah garis lantai bak (bed) dibuang dari gambar gerobak; roda utuh dibuat dari
separuh bawahnya yang dicerminkan (jari-jari simetris) lalu digambar DI BELAKANG gerobak, jadi bak tetap menutupi
bagian atas roda. Jalankan dari akar repo: python3 tools/rig/cut_cart.py cart_open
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
sys.path.insert(0, os.path.dirname(__file__))
from bake_rig_parts import rotsprite, upscale, sc  # noqa: E402

NAMES = ['S', 'SW', 'W', 'NW', 'N']
LONG = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north'}
FACING = {'S': (0, 1), 'SW': (-0.7, 0.7), 'W': (-1, 0), 'NW': (-0.7, -0.7), 'N': (0, -1)}
CELL_W, CELL_H, ANCHOR_Y = 224, 160, 150
PAD = 48
# roda tampak samping (barat): (cx, cy, r) di piksel asli, dan baris lantai bak
CARTS = {
    # scale: diperbesar (keputusan pemilik 2026-11-29: kuda & gerobak terlalu kecil dibanding orang); koordinat di
    # bawah tetap piksel gambar ASLI (tools/rig/chars/<nama>/native/), dikonversi otomatis.
    'cart_open': {'pixel_size': [5.55, 5.95], 'scale': 1.5, 'wheels': [(25, 26, 8), (47, 25, 9)], 'bed': 22, 'spokes': 8,
                  'shafts': {'W': [(0, 21, -1, 0, 21, True), (1, 15, -1, 0, 21, False)],
                             'SW': [(9, 43, -2, 1, 7, True), (0, 37, -2, 1, 7, False)],
                             'NW': [(0, 8, -1, -1, 12, True)]},
                  'far_copy': {'NW': (11, -6)}},
    'cart_covered': {'pixel_size': [3.85, 4.25], 'scale': 1.3, 'wheels': [(31, 53, 11), (67, 52, 12)], 'bed': 49, 'spokes': 8,
                     'shafts': {'W': [(0, 48, -1, 0, 25, True), (0, 37, -1, 0, 25, False)],
                                'SW': [(3, 82, -3, 2, 6, True), (0, 65, -1, 1, 15, False)],
                                'NW': [(0, 20, -1, -1, 13, True)]},
                     'far_copy': {'NW': (16, -8)}},
}


OUTLINE = (20, 16, 19, 255)   # = warna garis tepi tokoh (rig_outline.gdshader)


def outer_edge(solid):
    """Piksel padat yang bersebelahan (4 arah) dengan ruang kosong di LUAR gambar (lubang tertutup — mis. sela
    jari-jari roda — tidak dihitung) → diwarnai hitam garis tepi: bagian paling luar tiap benda = piksel hitam."""
    from scipy import ndimage
    empty = np.pad(~solid, 1, constant_values=True)
    lab, _ = ndimage.label(empty)
    outside = np.isin(lab, np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]])))
    outside &= empty
    o = outside
    nb = o[:-2, 1:-1] | o[2:, 1:-1] | o[1:-1, :-2] | o[1:-1, 2:]
    return solid & nb


def extend_shaft(spr, tx, ty, px, py, n, band=2.6):
    """Tiang gerobak diperpanjang dengan MENYALIN ujung tiang aslinya sendiri (pola garis tepi & kayunya sama)
    sebanyak n kali, digeser (px, py) tiap salinan ke arah luar. Tiang asli di gambar terlalu pendek: hanya
    sampai pantat kuda; tiang sungguhan sampai ke tali pelana di samping badan kuda.
    Hasil: gambar baru + topeng piksel tambahan."""
    H, W = spr.shape[:2]
    L = max(6.0, 2.0 * float(np.hypot(px, py)))
    dx, dy = px / np.hypot(px, py), py / np.hypot(px, py)
    yy, xx = np.mgrid[0:H, 0:W]
    along = (xx - tx) * dx + (yy - ty) * dy
    perp = (xx - tx) * -dy + (yy - ty) * dx
    chunk = (spr[..., 3] > 0) & (along >= -L) & (along <= 0.5) & (np.abs(perp) <= band)
    out = spr.copy()
    added = np.zeros((H, W), bool)
    ys, xs = np.nonzero(chunk)
    for k in range(1, n + 1):
        y2, x2 = ys + k * py, xs + k * px
        ok = (y2 >= 0) & (y2 < H) & (x2 >= 0) & (x2 < W)
        out[y2[ok], x2[ok]] = spr[ys[ok], xs[ok]]
        added[y2[ok], x2[ok]] = True
    added &= ~(spr[..., 3] > 0)
    return out, added


def boxes(im):
    H, W = im.shape[:2]
    return [(0, W // 4, 0, H // 2), (W // 4, W // 2, 0, H // 2), (W // 2, 3 * W // 4, 0, H // 2),
            (3 * W // 4, W, 0, H // 2), (0, W // 4, H // 2, H)]


def clean(spr):
    """Hijau terang (latar di sela jari-jari) → kosong; hijau gelap (campuran garis tepi & latar JPEG) → garis tepi;
    lalu hanya komponen gerobak utama (dan yang bersinggungan kotaknya) yang disimpan — potongan tiang gerobak
    tetangga yang ikut terpotong kotak dibuang."""
    s = spr.copy()
    r, g, b = (s[..., i].astype(int) for i in range(3))
    greenish = (s[..., 3] > 0) & (g > r + 15) & (g > b + 15)
    s[greenish & (g > 90)] = 0
    s[greenish & (g <= 90)] = (20, 16, 19, 255)
    al = s[..., 3] > 0
    H, W = al.shape
    lab = np.zeros((H, W), int); comps = []
    for y0, x0 in zip(*np.nonzero(al)):
        if lab[y0, x0]:
            continue
        idx = len(comps) + 1; stack = [(y0, x0)]; pts = []
        while stack:
            y, x = stack.pop()
            if 0 <= y < H and 0 <= x < W and al[y, x] and not lab[y, x]:
                lab[y, x] = idx; pts.append((y, x))
                stack += [(y + dy, x + dx) for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx]
        comps.append(pts)
    main = max(comps, key=len)
    ys = [p[0] for p in main]; xs = [p[1] for p in main]
    y0, y1, x0, x1 = min(ys) - 2, max(ys) + 2, min(xs) - 2, max(xs) + 2
    keep = np.zeros((H, W), bool)
    for pts in comps:
        if pts is main or any(y0 <= y <= y1 and x0 <= x <= x1 for y, x in pts):
            for y, x in pts:
                keep[y, x] = True
    s[~keep] = 0
    ys, xs = np.nonzero(s[..., 3])
    return s[ys.min():ys.max() + 1, xs.min():xs.max() + 1]


def scaled_cfg(cfg):
    f = cfg.get('scale', 1)
    o = dict(cfg)
    o['wheels'] = [(sc(cx, f), sc(cy, f), int(round(r * f))) for cx, cy, r in cfg['wheels']]
    o['bed'] = sc(cfg['bed'], f)
    o['shafts'] = {k: [(sc(tx, f), sc(ty, f), px, py, int(round(n * f)), fr) for tx, ty, px, py, n, fr in v]
                   for k, v in cfg['shafts'].items()}
    o['far_copy'] = {k: (int(round(v[0] * f)), int(round(v[1] * f))) for k, v in cfg.get('far_copy', {}).items()}
    return o


def main(name):
    cfg = scaled_cfg(CARTS[name])
    out = 'godot/assets/rig/%s' % name
    os.makedirs(out, exist_ok=True)
    im = np.array(Image.open('tools/rig/chars/%s/ref.jpg' % name).convert('RGB')).astype(float)
    bx = boxes(im)
    sheet = np.zeros((CELL_H, 5 * CELL_W, 4), np.uint8)
    front_sheet = np.zeros((CELL_H, 5 * CELL_W, 4), np.uint8)
    back_sheet = np.zeros((CELL_H, 5 * CELL_W, 4), np.uint8)
    data = {}
    wheel_sheet = None
    for d, key in enumerate(NAMES):
        spr = clean(cc.tidy(cc.extract(im, bx[d], cfg['pixel_size']), 45))
        os.makedirs('tools/rig/chars/%s/native' % name, exist_ok=True)
        Image.fromarray(spr).save('tools/rig/chars/%s/native/%s.png' % (name, key))
        if cfg.get('scale', 1) != 1:
            spr = upscale(spr, cfg['scale'])
        H, W = spr.shape[:2]
        ax, ay = W // 2, H - 1
        info = {}
        if key == 'W':
            yy, xx = np.mgrid[0:H, 0:W]
            wheels = []
            wsize = 2 * max(r for _, _, r in cfg['wheels']) + 3
            nfr = 360 // cfg['spokes'] // 15
            wheel_sheet = np.zeros((wsize * len(cfg['wheels']), wsize * nfr, 4), np.uint8)
            for wi, (cx, cy, r) in enumerate(cfg['wheels']):
                disk = (xx - cx) ** 2 + (yy - cy) ** 2 <= (r + 0.5) ** 2
                wimg = np.zeros((wsize, wsize, 4), np.uint8)
                c0 = wsize // 2
                for y, x in zip(*np.nonzero(disk & (yy >= cy))):
                    wimg[y - cy + c0, x - cx + c0] = spr[y, x]
                    wimg[cy - y + c0, x - cx + c0] = spr[y, x]   # separuh atas = cermin separuh bawah
                spr[(abs(xx - cx) <= r + 2) & (yy > cfg['bed'])] = 0
                big = np.zeros((48, 48, 4), np.uint8)
                o = 24 - c0
                big[o:o + wsize, o:o + wsize] = wimg
                # berputar berlawanan jarum jam (bergerak ke barat). rotsprite(+a) = searah jarum jam; roda simetris
                # sehingga −15° = cermin dari +15° dan −(jarak−15°) = +15° → frame miring cukup 1–2 hasil RotSprite
                # (sudut besar pada roda kecil membuat jari-jari kusut).
                r15 = rotsprite(big, 15)
                seq = [big, r15[:, ::-1]] + ([rotsprite(big, 30)] if nfr == 4 else []) + [r15]
                for k in range(nfr):
                    rot = seq[k]
                    wf = rot[o:o + wsize, o:o + wsize].copy()
                    wf[outer_edge(wf[..., 3] > 0)] = OUTLINE   # pelek terluar hitam; sela jari-jari tidak
                    wheel_sheet[wi * wsize:(wi + 1) * wsize, k * wsize:(k + 1) * wsize] = wf
                wheels.append({'pos': [cx - ax, cy - ay], 'size': wsize, 'frames': nfr})
            info['wheels'] = wheels
        fx, fy = FACING[key]
        al = np.argwhere(spr[..., 3] > 0)
        dots = al[:, 1] * fx + al[:, 0] * fy
        ty, tx = al[int(np.argmax(dots))]
        info['tip'] = [int(tx - ax), int(ty - ay)]
        info['size'] = [W, H]
        # tiang diperpanjang sampai tali pelana kuda; bagian tambahan tiang DEKAT juga ditulis ke cart_front.png
        # (digambar di DEPAN kuda), tiang jauh tetap di balik kuda
        spr = np.pad(spr, ((PAD, PAD), (PAD, PAD), (0, 0)))
        front = np.zeros(spr.shape[:2], bool)
        for tx, ty, px, py, n, is_front in cfg['shafts'].get(key, []):
            spr, added = extend_shaft(spr, tx + PAD, ty + PAD, px, py, n)
            if is_front:
                front |= added
                info['shaft_end'] = [int(tx + n * px - ax), int(ty + n * py - ay)]
                near = (tx + PAD, ty + PAD, px, py, n)
        back = None
        fc = cfg.get('far_copy', {}).get(key)
        if fc is not None:
            # tiang JAUH tidak tampak di gambar asli (tertutup bak): salinan tiang dekat yang digeser selebar
            # gerobak, digambar di BALIK kuda (cart_back.png) dan hanya di tempat kosong (di balik bak)
            tx, ty, px, py, n = near
            H2, W2 = spr.shape[:2]
            yy, xx = np.mgrid[0:H2, 0:W2]
            dl = float(np.hypot(px, py)); dx, dy = px / dl, py / dl
            along = (xx - tx) * dx + (yy - ty) * dy
            perp = (xx - tx) * -dy + (yy - ty) * dx
            band = (spr[..., 3] > 0) & (along >= -14) & (along <= n * dl + 0.5) & (np.abs(perp) <= 2.6)
            back = np.zeros_like(spr)
            ys, xs = np.nonzero(band)
            y2, x2 = ys + fc[1], xs + fc[0]
            ok = (y2 >= 0) & (y2 < H2) & (x2 >= 0) & (x2 < W2)
            back[y2[ok], x2[ok]] = spr[ys[ok], xs[ok]]
            back[spr[..., 3] > 0] = 0
        al = spr[..., 3] > 0
        union = al | (back[..., 3] > 0 if back is not None else False)
        edge = outer_edge(union)
        spr[edge & al] = OUTLINE
        if back is not None:
            back[edge & (back[..., 3] > 0)] = OUTLINE
        cc.place(sheet[:, d * CELL_W:(d + 1) * CELL_W], spr, al, ax + PAD, ay + PAD, CELL_W // 2, ANCHOR_Y)
        if back is not None:
            cc.place(back_sheet[:, d * CELL_W:(d + 1) * CELL_W], back, back[..., 3] > 0, ax + PAD, ay + PAD, CELL_W // 2, ANCHOR_Y)
        if front.any():
            fimg = spr.copy(); fimg[~front] = 0
            cc.place(front_sheet[:, d * CELL_W:(d + 1) * CELL_W], fimg, front, ax + PAD, ay + PAD, CELL_W // 2, ANCHOR_Y)
        data[LONG[key]] = info
    Image.fromarray(sheet).save(out + '/cart.png')
    Image.fromarray(front_sheet).save(out + '/cart_front.png')
    Image.fromarray(back_sheet).save(out + '/cart_back.png')
    if wheel_sheet is not None:
        Image.fromarray(wheel_sheet).save(out + '/wheel.png')
    json.dump({'cell': [CELL_W, CELL_H], 'anchor_y': ANCHOR_Y, 'dirs': data}, open(out + '/cart.json', 'w'), indent=1)
    print('ok', name, {k: v.get('shaft_end') for k, v in data.items()})


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'cart_open')

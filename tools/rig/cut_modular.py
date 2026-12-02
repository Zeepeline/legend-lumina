"""Adapter: paket "modular rig" (lembar potongan terpisah berlatar magenta + rig.json pivot/socket, mis. dari
modular_rig_godot.zip pemilik 2026-12-02) → skin rig base model (format cut_character.py: parts.png, limbs_src.png,
rig.json) supaya SEMUA animasi rig yang sudah ada langsung terpakai.

Kontrak paket (README-nya): gambar TIDAK diubah/digambar ulang/di-resize per bagian; skala seragam; pivot boleh
dikoreksi hanya di metadata. Di sini: hash gambar sumber dicek; seluruh lembar diubah ke piksel game dengan SATU
ukuran piksel (dicari sekali, `PIXEL`), tiap bagian hanya dicari fase grid-nya; posisi tiap piksel dihitung dari
socket/pivot metadata (satuan piksel sumber ÷ PIXEL). Tidak ada piksel yang digambar.

Geometri rig: node badan = 5 baris di bawah bahu (animasi memasang bahu di badan −5, pinggul +6). Selisih pinggul
asli dibawa di gambar paha (bergeser di selnya); rig diangkat `lift` bila kaki lebih panjang dari MC.
Pemetaan: near_* = ArmFront/LegFront (digambar di depan), far_* = ArmBack/LegBack. Timur = cermin barat.

Jalankan dari akar repo: python3 tools/rig/cut_modular.py modular_a && python3 tools/rig/bake_rig_parts.py --char modular_a
"""
import hashlib
import json
import os
import sys
import numpy as np
from PIL import Image

PIXEL = 7.82          # ukuran 1 piksel game di gambar sumber (dicari: galat grid terkecil 7,78–7,92)
CELL = 32
DIRS = ['S', 'SW', 'W', 'NW', 'N']
NAMES = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north'}
OUTLINE = np.array((20, 16, 19))
MC_TORSO_ABOVE_GROUND = 17
# tanda x ArmFront & LegFront MC per arah (player_rig.DIR_PIVOTS)
MC_FRONT_SIGN = {'S': (1, 1), 'SW': (1, 1), 'W': (-1, -1), 'NW': (1, 1), 'N': (1, 1)}


def sample(im, box, s=PIXEL):
    """Bagian di kotak sumber → grid piksel game (RGBA) + fungsi grid→koordinat sumber. Hanya fase yang dicari."""
    x0, y0, x1, y1 = box
    m = 10
    cx0, cy0 = x0 - m, y0 - m
    crop = im[cy0:y1 + m, cx0:x1 + m]
    best = None
    for ox in np.arange(0, s, 0.25):
        for oy in np.arange(0, s, 0.25):
            H = int((crop.shape[0] - oy) / s) - 1
            W = int((crop.shape[1] - ox) / s) - 1
            yy = oy + (np.arange(H) + .5) * s
            xx = ox + (np.arange(W) + .5) * s
            c = crop[np.round(yy).astype(int)][:, np.round(xx).astype(int)]
            a = crop[np.round(yy - s * .32).astype(int)][:, np.round(xx - s * .32).astype(int)]
            b = crop[np.round(yy + s * .32).astype(int)][:, np.round(xx + s * .32).astype(int)]
            err = np.abs(c - a).mean() + np.abs(c - b).mean()
            if best is None or err < best[0]:
                best = (err, ox, oy)
    _, ox, oy = best
    H = int((crop.shape[0] - oy) / s)
    W = int((crop.shape[1] - ox) / s)
    out = np.zeros((H, W, 4), np.uint8)
    for j in range(H):
        for i in range(W):
            py, px = oy + (j + .5) * s, ox + (i + .5) * s
            c = np.median(crop[int(py) - 1:int(py) + 2, int(px) - 1:int(px) + 2].reshape(-1, 3), 0)
            r, g, b = c
            if r > 150 and b > 150 and g < 120:          # latar magenta
                continue
            if min(r, b) - g > 35:                         # campuran garis tepi + magenta di tepi luar → kosong
                continue
            out[j, i, :3] = np.clip(c, 0, 255)
            out[j, i, 3] = 255
    out = drop_spurs(drop_specks(out))
    return out, (lambda i, j: (cx0 + ox + (i + .5) * s, cy0 + oy + (j + .5) * s))


def drop_specks(img, small=4):
    """Serpihan lepas (< small piksel, 8 arah) = sisa tepi magenta → buang (bagian utama tidak disentuh)."""
    from scipy import ndimage
    al = img[..., 3] > 0
    lab, n = ndimage.label(al, structure=np.ones((3, 3)))
    if n <= 1:
        return img
    sizes = ndimage.sum(al, lab, range(1, n + 1))
    out = img.copy()
    for k, sz in enumerate(sizes):
        if sz < small and sz < sizes.max():
            out[lab == k + 1] = 0
    return out


def drop_spurs(img):
    """Piksel gelap yang menonjol keluar (≤ 1 tetangga 4 arah) = sisa garis tepi bercampur magenta → buang (2×);
    shader rig menggambar garis tepi baru yang rapi."""
    a = img.copy()
    for _ in range(2):
        al = a[..., 3] > 0
        p = np.pad(al, 1)
        nb = p[:-2, 1:-1].astype(int) + p[2:, 1:-1] + p[1:-1, :-2] + p[1:-1, 2:]
        dark = a[..., :3].astype(int).sum(-1) < 200
        a[al & dark & (nb <= 1)] = 0
    return a


def strip_outline(img):
    """Garis tepi luar (hampir hitam & bersentuhan dengan kosong, 2×) dibuang; shader rig menggambar ulang."""
    a = img.copy()
    for _ in range(2):
        al = a[..., 3] > 0
        dark = al & (np.abs(a[..., :3].astype(int) - OUTLINE).sum(-1) < 60)
        p = np.pad(~al, 1, constant_values=True)
        edge = p[:-2, 1:-1] | p[2:, 1:-1] | p[1:-1, :-2] | p[1:-1, 2:] \
            | p[:-2, :-2] | p[:-2, 2:] | p[2:, :-2] | p[2:, 2:]      # 8 arah: sudut tangga garis tepi juga
        a[dark & edge] = 0
    return a


def put(dst, img, to_cell):
    """Tulis piksel img ke dst: to_cell(i, j) → (x, y) sel (dibulatkan)."""
    for j, i in zip(*np.nonzero(img[..., 3])):
        x, y = to_cell(i, j)
        x, y = int(round(x)), int(round(y))
        if 0 <= x < dst.shape[1] and 0 <= y < dst.shape[0]:
            dst[y, x] = img[j, i]


def main(name):
    base = 'tools/rig/chars/%s/' % name
    meta = json.load(open(base + 'rig.json'))
    fix = json.load(open(base + 'pivot_fix.json')) if os.path.exists(base + 'pivot_fix.json') else {}
    raw = open(base + 'parts_a_original.png', 'rb').read()
    assert hashlib.sha256(raw).hexdigest() == meta['source_sha256'], 'hash gambar sumber berubah'
    im = np.array(Image.open(base + 'parts_a_original.png').convert('RGB')).astype(float)
    out = 'godot/assets/rig/%s' % name
    os.makedirs(out, exist_ok=True)
    s = PIXEL
    parts = np.zeros((2 * CELL, 5 * CELL, 4), np.uint8)
    limbs = np.zeros((8 * CELL, 5 * CELL, 4), np.uint8)
    joints = [[[0, 5]] * 5 for _ in range(4)]
    pivots = {}
    lifts, hcats = [], []
    geo = {}
    for d, key in enumerate(DIRS):
        P = meta['parts'][key]
        T = P['torso']
        tb = T['source_box']
        tpiv = np.array([tb[0] + T['pivot'][0], tb[1] + T['pivot'][1]])

        def sock(nm):
            return (np.array([tb[0] + T['sockets'][nm][0], tb[1] + T['sockets'][nm][1]]) - tpiv) / s
        sh_y = (sock('near_upper_arm')[1] + sock('far_upper_arm')[1]) / 2
        node = np.array([0.0, sh_y + 5])                     # node badan (relatif pivot badan, piksel game)
        hip_y = (sock('near_thigh')[1] + sock('far_thigh')[1]) / 2 - node[1]   # pinggul asli relatif node (MC: 6)
        # panjang kaki: pinggul → telapak (paha pivot→end, lalu tulang kering pivot→bawah gambar)
        th, sh = P['near_thigh'], P['near_shin']
        leg = (th['end'][1] - th['pivot'][1] + sh['size'][1] - sh['pivot'][1]) / s
        geo[key] = (P, tpiv, node, hip_y, leg)
        lifts.append(hip_y + leg - MC_TORSO_ABOVE_GROUND)
    lift = int(round(float(np.median(lifts))))
    for d, key in enumerate(DIRS):
        P, tpiv, node, hip_y, leg = geo[key]

        def comp(part, i, j, grid):
            """piksel grid bagian → koordinat komposit (relatif node badan, piksel game)."""
            sx, sy = grid(i, j)
            return (np.array([sx, sy]) - tpiv) / s - node

        # kepala & badan
        T = P['torso']
        timg, tgrid = sample(im, T['source_box'])
        H = P['head']
        himg, hgrid = sample(im, H['source_box'])
        # kepala: pivot leher kepala tepat di socket kepala badan
        hpiv = np.array([H['source_box'][0] + H['pivot'][0], H['source_box'][1] + H['pivot'][1]])
        hsock = np.array([T['source_box'][0] + T['sockets']['head'][0], T['source_box'][1] + T['sockets']['head'][1]])
        hshift = (hsock - hpiv) / s

        def head_comp(i, j):
            sx, sy = hgrid(i, j)
            return (np.array([sx, sy]) - hpiv) / s + (hsock - tpiv) / s - node
        hys = [head_comp(i, j)[1] for j, i in zip(*np.nonzero(himg[..., 3]))]
        hcat = int(round(-(min(hys) + max(hys)) / 2))
        hcats.append(hcat)
        put(parts[0:CELL, d * CELL:(d + 1) * CELL], himg,
            lambda i, j: tuple(head_comp(i, j) + np.array([CELL / 2, CELL / 2 + hcat])))
        put(parts[CELL:2 * CELL, d * CELL:(d + 1) * CELL], timg,
            lambda i, j: tuple(comp(T, i, j, tgrid) + np.array([CELL / 2, CELL / 2])))
        piv = {}
        # animasi dibuat untuk MC: ArmFront/LegFront ada di sisi MC_FRONT_SIGN. Tampak depan/belakang/serong
        # (bukan samping): bila 'near' paket ada di sisi lain, near/far ditukar supaya ayunan tidak terbalik.
        def side(nm):
            return np.sign(T['sockets'][nm][0] - T['pivot'][0])
        swap_a = key != 'W' and side('near_upper_arm') != MC_FRONT_SIGN[key][0]
        swap_l = key != 'W' and side('near_thigh') != MC_FRONT_SIGN[key][1]
        a_f, a_b = ('far', 'near') if swap_a else ('near', 'far')
        l_f, l_b = ('far', 'near') if swap_l else ('near', 'far')
        for k, (up_k, lo_k, sock_k, ytarget, pkey) in enumerate([
                (a_f + '_upper_arm', a_f + '_forearm', a_f + '_upper_arm', -5, 'ax_f'),
                (a_b + '_upper_arm', a_b + '_forearm', a_b + '_upper_arm', -5, 'ax_b'),
                (l_f + '_thigh', l_f + '_shin', l_f + '_thigh', 6, 'lx_f'),
                (l_b + '_thigh', l_b + '_shin', l_b + '_thigh', 6, 'lx_b')]):
            U, L = P[up_k], P[lo_k]
            sc = np.array([T['source_box'][0] + T['sockets'][sock_k][0],
                           T['source_box'][1] + T['sockets'][sock_k][1]])
            sock_c = (sc - tpiv) / s - node                     # socket relatif node (piksel game)
            if ytarget < 0 and key in fix.get('arm_x', {}):     # koreksi metadata (pivot_fix.json)
                sock_c[0] = np.sign(sock_c[0]) * fix['arm_x'][key]
            ax = int(round(sock_c[0]))
            piv[pkey] = ax
            upiv = np.array([U['source_box'][0] + U['pivot'][0], U['source_box'][1] + U['pivot'][1]])
            uimg, ugrid = sample(im, U['source_box'])

            def up_cell(i, j, ugrid=ugrid, upiv=upiv, sock_c=sock_c, ax=ax, ytarget=ytarget):
                sx, sy = ugrid(i, j)
                p = sock_c + (np.array([sx, sy]) - upiv) / s
                return (CELL / 2 + p[0] - ax, 8 + p[1] - ytarget)
            cell = np.zeros((CELL, CELL, 4), np.uint8)
            put(cell, uimg, up_cell)
            limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL] = strip_outline(cell)
            end = sock_c + (np.array(U['end']) - np.array(U['pivot'])) / s
            joints[k][d] = [int(round(end[0] - ax)), int(round(end[1] - ytarget))]
            lpiv = np.array([L['source_box'][0] + L['pivot'][0], L['source_box'][1] + L['pivot'][1]])
            limg, lgrid = sample(im, L['source_box'])

            def lo_cell(i, j, lgrid=lgrid, lpiv=lpiv):
                sx, sy = lgrid(i, j)
                p = (np.array([sx, sy]) - lpiv) / s
                return (CELL / 2 + p[0], 8 + p[1])
            cell = np.zeros((CELL, CELL, 4), np.uint8)
            put(cell, limg, lo_cell)
            limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL] = strip_outline(cell)
        pivots[NAMES[key]] = piv
    hcat = int(round(float(np.median(hcats))))
    for r in range(2):
        for c in range(5):
            parts[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL] = strip_outline(
                parts[r * CELL:(r + 1) * CELL, c * CELL:(c + 1) * CELL])
    Image.fromarray(parts).save(out + '/parts.png')
    Image.fromarray(limbs).save(out + '/limbs_src.png')
    data = {'joints': joints, 'pivots': pivots, 'head_offset_y': -(hcat - 9), 'lift': lift,
            'view': [64, 64, 56], 'source': 'tools/rig/chars/%s (modular_rig_demo_v1, PIXEL %.2f)' % (name, s)}
    json.dump(data, open(out + '/rig.json', 'w'), indent=1)
    print('ok', name, 'lift', lift, 'hcat', hcats, 'pivots', pivots)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'modular_a')

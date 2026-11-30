"""Potong karakter BARU (mis. NPC) untuk rig base model dari gambar 8 arah berlatar hijau milik pemilik.

Base model tokoh utama TIDAK memakai alat ini (gambarnya final, lihat AGENTS.md). Tiap karakter punya
tools/rig/chars/<nama>/config.json (gambar sumber, kotak sprite per arah, batas potong kepala/lengan/kaki,
baris siku) → hasil di godot/assets/rig/<nama>/: parts.png (kepala & badan), limbs_src.png (8 ruas × 5 arah,
pivot (16,8), format sama dengan char_limbs_src.png), rig.json (sendi, pivot bahu/pinggul, offset kepala).
Lalu: python3 tools/rig/bake_rig_parts.py --char <nama>   (RotSprite → parts_fill.png & limbs_rot.png)
Rig memakai karakter ini lewat `skin = "<nama>"` pada player_rig (NPC: `controlled = false`).

Geometri rig sama untuk semua karakter: tanah = baris terakhir sprite, node badan = 17 baris di atasnya
(baris tanah − 16), bahu = badan − 5, pinggul = badan + 6, lutut = pinggul + 5; siku per arah di config.
Pikselnya hanya dipotong, tidak digambar ulang. Tampak samping: lengan/kaki belakang = salinan digelapkan.
Jalankan dari akar repo: python3 tools/rig/cut_character.py girl_red
"""
import json
import os
import sys
import numpy as np
from PIL import Image

CELL = 32
DIRS = ['S', 'SW', 'W', 'NW', 'N']
NAMES = {'S': 'south', 'SW': 'south_west', 'W': 'west', 'NW': 'north_west', 'N': 'north'}
OUTLINE = np.array((20, 16, 19))


def strip_outline(img):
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


def extract(im, box, srange=(4.1, 4.45)):
    """Sprite → piksel asli (RGBA), dipangkas, tinggi 42."""
    G = (im[..., 1] > 150) & (im[..., 1] - im[..., 0] > 60) & (im[..., 1] - im[..., 2] > 60)
    x0, x1, y0, y1 = box
    ys, xs = np.nonzero(~G[y0:y1, x0:x1])
    bx0, bx1, by0, by1 = xs.min() + x0, xs.max() + x0, ys.min() + y0, ys.max() + y0
    crop = im[by0 - 6:by1 + 7, bx0 - 6:bx1 + 7]
    best = None
    for s in np.arange(srange[0], srange[1], 0.01):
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


def tidy(spr, tol):
    """Rapikan hasil AI/JPEG: (1) warna yang mirip (selisih RGB total < tol) digabung ke warna
    dominan terdekat milik karakter itu sendiri → noda JPEG & gradasi halus hilang, warna kecil (mata) tetap; (2) mixel: piksel tunggal yang beda dari ke-4 tetangganya
    yang sewarna → ikut tetangga (piksel gelap kecil seperti mata/kancing dipertahankan); (3) piksel yatim dibuang.
    Garis tepi luar tidak perlu dirapikan: dibuang lalu digambar ulang seragam 1 px oleh shader rig."""
    al = spr[..., 3] > 0
    px = spr[al][:, :3].astype(int)
    cols, cnt = np.unique(px, axis=0, return_counts=True)
    pal = []   # warna dominan dulu; warna mirip (jarak < tol) digabung → noda JPEG hilang, warna kecil (mata) tetap
    for i in np.argsort(-cnt):
        c = cols[i]
        if not pal or min(np.abs(np.array(pal) - c).sum(1)) >= tol:
            pal.append(c)
    pal = np.array(pal)
    out = spr.copy()
    d = np.abs(spr[..., :3].astype(int)[:, :, None, :] - pal[None, None]).sum(-1)
    out[..., :3] = pal[d.argmin(-1)].astype(np.uint8)
    out[~al] = 0
    lum = lambda c: .3 * int(c[0]) + .59 * int(c[1]) + .11 * int(c[2])
    b = out.copy()
    H, W = out.shape[:2]
    for y in range(1, H - 1):
        for x in range(1, W - 1):
            if not out[y, x, 3]:
                continue
            n = [tuple(out[y - 1, x]), tuple(out[y + 1, x]), tuple(out[y, x - 1]), tuple(out[y, x + 1])]
            if n[0][3] and len(set(n)) == 1 and n[0] != tuple(out[y, x]) and lum(out[y, x]) >= lum(n[0]):
                b[y, x] = out[y - 1, x]
    m = b[..., 3] > 0
    p = np.pad(m, 1)
    n8 = sum(p[1 + dy:1 + dy + H, 1 + dx:1 + dx + W] for dy in (-1, 0, 1) for dx in (-1, 0, 1) if dy or dx)
    b[m & (n8 <= 1)] = 0
    return b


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


def main(name):
    cfg = json.load(open('tools/rig/chars/%s/config.json' % name))
    im = np.array(Image.open(cfg['ref']).convert('RGB')).astype(float)
    os.makedirs(cfg['out'], exist_ok=True)
    parts = np.zeros((2 * CELL, 5 * CELL, 4), np.uint8)
    limbs = np.zeros((8 * CELL, 5 * CELL, 4), np.uint8)
    joints = [[None] * 5 for _ in range(4)]
    pivots = {}
    for d, key in enumerate(DIRS):
        c = cfg['dirs'][key]
        if "sprite" in c:
            spr = np.array(Image.open(c["sprite"]).convert("RGBA"))
        else:
            spr = extract(im, c['box'], cfg.get('pixel_size', [4.1, 4.45]))
        if c.get('mirror'):
            spr = spr[:, ::-1].copy()
        if cfg.get('tidy', 0):
            spr = tidy(spr, int(cfg['tidy']))
        sh = spr.shape
        r_torso = sh[0] - 17
        r_sh, r_hip = r_torso - 5, r_torso + 6
        r_elbow, r_knee = c['elbow'], r_hip + 5
        r_headc = r_torso - cfg['head_center_above_torso']
        head = np.zeros(sh[:2], bool); head[:c['head'] + 1] = True
        arm_f = box_mask(sh, c['arm_f']) & ~head
        arm_b = box_mask(sh, c.get('arm_b', [])) & ~head
        leg_f = box_mask(sh, c['leg_f']) & ~(arm_f | arm_b)
        leg_b = box_mask(sh, c.get('leg_b', [])) & ~(arm_f | arm_b)
        drop = box_mask(sh, c.get('drop', [])) & ~(leg_f | leg_b | arm_f | arm_b)
        torso = ~(head | arm_f | arm_b | leg_f | leg_b | drop) & (spr[..., 3] > 0)
        hole = np.zeros(sh[:2], bool)
        for y in range(sh[0]):
            xs = np.nonzero(torso[y])[0]
            if len(xs):
                hole[y, xs.min():xs.max() + 1] |= (arm_f | arm_b)[y, xs.min():xs.max() + 1]
        body = spr.copy()
        body[~(torso | hole)] = 0
        body = inpaint_rows(body, hole)
        torso_full = torso | hole
        txs = np.nonzero(torso_full[r_sh:r_hip].any(0))[0]
        cx = int(round((txs.min() + txs.max()) / 2))
        place(parts[0:CELL, d * CELL:(d + 1) * CELL], spr, head, cx, r_headc, 16, 16)
        place(parts[CELL:2 * CELL, d * CELL:(d + 1) * CELL], body, torso_full, cx, r_torso, 16, 16)
        specs = [(arm_f, spr, 0, r_sh, r_elbow), (arm_b, spr, 1, r_sh, r_elbow),
                 (leg_f, spr, 2, r_hip, r_knee), (leg_b, spr, 3, r_hip, r_knee)]
        if c.get('mirror_back'):   # salinan digelapkan SETELAH garis tepi dibuang (lihat seg_img)
            specs[1] = (arm_f, spr, 1, r_sh, r_elbow)
            specs[3] = (leg_f, spr, 3, r_hip, r_knee)
        piv = {}
        for mask, src, k, r_piv, r_joint in specs:
            ys = np.nonzero(mask.any(1))[0]
            px = seg_center(src, mask, min(max(r_piv + (1 if k >= 2 else 0), ys.min()), ys.max()))
            jx = seg_center(src, mask, min(max(r_joint, ys.min()), ys.max()))
            up = mask.copy(); up[r_joint + 1:] = False
            lo = mask.copy(); lo[:r_joint + 1] = False
            back_copy = c.get('mirror_back') and k in (1, 3)
            seg_u, seg_l = segment(src, up), segment(src, lo)
            if back_copy:
                seg_u, seg_l = darker(seg_u), darker(seg_l)
            place(limbs[k * CELL:(k + 1) * CELL, d * CELL:(d + 1) * CELL], seg_u, up, px, r_piv, 16, 8)
            place(limbs[(k + 4) * CELL:(k + 5) * CELL, d * CELL:(d + 1) * CELL], seg_l, lo, jx, r_joint, 16, 8)
            joints[k][d] = [jx - px, r_joint - r_piv]
            piv[['ax_f', 'ax_b', 'lx_f', 'lx_b'][k]] = px - cx
        pivots[NAMES[key]] = piv
    Image.fromarray(parts).save(cfg['out'] + '/parts.png')
    Image.fromarray(limbs).save(cfg['out'] + '/limbs_src.png')
    head_offset = -(cfg['head_center_above_torso'] - 9)
    json.dump({'joints': joints, 'pivots': pivots, 'head_offset_y': head_offset},
              open(cfg['out'] + '/rig.json', 'w'), indent=1)
    print('ok', name, pivots)


if __name__ == '__main__':
    main(sys.argv[1] if len(sys.argv) > 1 else 'girl_red')

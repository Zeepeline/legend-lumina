#!/usr/bin/env python3
"""Ekstraktor deterministik atlas piksel bersih `esh_golem.png` dari lembar konsep pemilik.

Sumber resmi: `tools/golem/stone_golem_source.jpg` (`1024x768`, lihat `tools/golem/SOURCE.md`).
Output utama:
- `godot/assets/art/monsters/esh_golem.png` (`1224x1904` = `6 kolom x 14 baris` @ sel `204x136 px`, `0` `#000000`, `0` semi-alpha)
- `docs/previews/stone_golem_sheet_preview.png` (salinan atlas untuk dokumentasi/Obsidian)
- `docs/previews/stone_golem_breakdown.png` (lembar breakdown 14 baris teranotasi)
- `docs/previews/stone_golem_source_comparison.png` (perbandingan sumber vs atlas piksel bersih)

Susunan 14 baris (`CELL_W = 204`, `CELL_H = 136`):
- Baris  0: Idle (4 frame)
- Baris  1: Walk / Move (6 frame — dikunci poros visor/tulang punggung bebas jitter)
- Baris  2: Turn / Alert (2 frame)
- Baris  3: Hurt (2 frame)
- Baris  4: Charge / Power Up (4 frame)
- Baris  5: Punch / Smash Attack (6 frame)
- Baris  6: Ground Slam / Burst (6 frame)
- Baris  7: Rock Throw (5 frame)
- Baris  8: Death (6 frame)
- Baris  9: Rock Projectile / Boulder (4 frame rotasi 90°)
- Baris 10: Effects — Dust Puffs (3 frame)
- Baris 11: Effects — Debris / Rock Bits (4 frame)
- Baris 12: Effects — Shockwave Burst (4 frame)
- Baris 13: Awaken / Entrance — Menyusun Tubuh Bangun dari Tidur (6 frame)
"""

from __future__ import annotations

from collections import Counter, deque
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT: Path = Path(__file__).resolve().parents[1]
SOURCE_PATH: Path = ROOT / "tools" / "golem" / "stone_golem_source.jpg"
PREVIEW_DIR: Path = ROOT / "docs" / "previews"
GAME_ASSET: Path = ROOT / "godot" / "assets" / "art" / "monsters" / "esh_golem.png"

CELL_W: int = 204
CELL_H: int = 136
COLS: int = 6
ROWS: int = 14
SCALE: float = 1.62  # Skala raksasa ≈ 5x ukuran badan MC (Idle ~134x102 px vs MC outlander_m_v7 18x41 px, muat utuh di kamera 480x270)
TARGET_FOOT_Y: int = 126

TRANSPARENT: tuple[int, int, int, int] = (0, 0, 0, 0)
BG_RGB: tuple[int, int, int] = (16, 14, 25)
INK_OUTLINE: tuple[int, int, int, int] = (28, 22, 38, 255)  # #1c1626 (bukan #000000!)
DUST_OUTLINE: tuple[int, int, int, int] = (92, 74, 68, 255)

# Palet Terkunci Stone Golem (diambil dari kotak "Palette (Core)" referensi pemilik, 0 #000000)
PALETTE: tuple[tuple[int, int, int, int], ...] = (
    (28, 22, 38, 255),     # 0: Tinta gelap / rongga mata
    (56, 50, 68, 255),     # 1: Bayangan batu dalam
    (84, 78, 92, 255),     # 2: Batu abu gelap
    (123, 108, 121, 255),  # 3: Batu abu tengah hangat
    (167, 143, 141, 255),  # 4: Batu abu terang
    (204, 184, 178, 255),  # 5: Kilau tepi batu
    (64, 84, 40, 255),     # 6: Lumut bayangan
    (93, 113, 52, 255),    # 7: Lumut hijau tua
    (130, 157, 62, 255),   # 8: Lumut hijau terang
    (166, 191, 82, 255),   # 9: Pucuk lumut cerah
    (165, 68, 28, 255),    # 10: Bara rune redup
    (232, 113, 36, 255),   # 11: Bara oranye inti/mata
    (255, 178, 56, 255),   # 12: Pendar emas-oranye
    (255, 234, 138, 255),  # 13: Inti cahaya kuning terang
    (172, 143, 125, 255),  # 14: Debu / pasir bayangan
    (222, 191, 163, 255),  # 15: Debu / gelombang kejut terang
    (246, 236, 222, 255),  # 16: Busur gerak (motion smear) / puncak debu
)

# (nama_baris, mode_outline, foot_y_sumber_atau_None_jika_tengah, daftar_kotak_(x0, y0, x1, y1))
ROW_SPECS: tuple[tuple[str, str, int | None, tuple[tuple[int, int, int, int], ...]], ...] = (
    (
        "Idle",
        "body",
        67,
        (
            (335, 3, 420, 69),
            (436, 3, 521, 69),
            (539, 3, 624, 69),
            (641, 3, 726, 69),
        ),
    ),
    (
        "Walk / Move",
        "body",
        146,
        (
            (341, 75, 430, 148),
            (456, 75, 542, 148),
            (575, 75, 655, 148),
            (685, 75, 766, 148),
            (799, 75, 881, 148),
            (916, 75, 995, 148),
        ),
    ),
    (
        "Turn",
        "body",
        223,
        (
            (345, 154, 435, 225),
            (461, 154, 549, 225),
        ),
    ),
    (
        "Hurt",
        "body",
        222,
        (
            (722, 155, 811, 224),
            (840, 155, 932, 224),
        ),
    ),
    (
        "Charge / Power Up",
        "body",
        303,
        (
            (349, 230, 438, 305),
            (453, 230, 556, 305),
            (566, 230, 678, 305),
            (687, 230, 800, 306),
        ),
    ),
    (
        "Punch / Smash Attack",
        "body",
        384,
        (
            (344, 313, 426, 386),
            (455, 313, 535, 386),
            (560, 313, 647, 386),
            (673, 313, 763, 386),
            (781, 313, 884, 387),
            (901, 313, 1006, 387),
        ),
    ),
    (
        "Ground Slam / Burst",
        "body",
        468,
        (
            (349, 392, 440, 470),
            (460, 392, 543, 470),
            (569, 392, 651, 470),
            (669, 392, 767, 470),
            (776, 392, 892, 470),
            (900, 392, 1012, 470),
        ),
    ),
    (
        "Rock Throw",
        "body",
        550,
        (
            (347, 475, 432, 552),
            (456, 475, 534, 552),
            (560, 475, 637, 553),
            (673, 475, 778, 553),
            (790, 475, 882, 553),
        ),
    ),
    (
        "Death",
        "body",
        636,
        (
            (340, 559, 426, 638),
            (444, 559, 534, 638),
            (552, 559, 641, 638),
            (659, 559, 755, 638),
            (767, 585, 875, 639),
            (885, 588, 1006, 639),
        ),
    ),
    (
        "Projectile: Boulder",
        "body",
        None,
        (
            (911, 493, 938, 517),
        ),
    ),
    (
        "Effects: Dust Puffs",
        "fx_soft",
        728,
        (
            (352, 705, 374, 726),
            (386, 700, 417, 728),
            (427, 692, 474, 731),
        ),
    ),
    (
        "Effects: Debris",
        "body",
        726,
        (
            (518, 705, 540, 724),
            (551, 700, 581, 725),
            (594, 695, 628, 728),
            (638, 687, 682, 728),
        ),
    ),
    (
        "Effects: Shockwave",
        "fx_ring",
        None,
        (
            (725, 704, 760, 726),
            (774, 697, 825, 732),
            (832, 688, 900, 739),
            (906, 687, 1006, 744),
        ),
    ),
)


def nearest_palette(r: int, g: int, b: int) -> tuple[int, int, int, int]:
    # 1. Prioritas oranye bara sejati (wajib r jauh di atas g & b agar transisi lumut-batu tidak jadi merah!)
    if r >= 165 and (r - g) >= 36 and (r - b) >= 75:
        if r >= 240 and g >= 185:
            return PALETTE[13]
        if r >= 225 and g >= 125:
            return PALETTE[12]
        if r >= 190 and g >= 78:
            return PALETTE[11]
        return PALETTE[10]
    # 2. Prioritas lumut hijau sejati (wajib g dominan jelas di atas r & b)
    if g >= r + 16 and g >= b + 24 and g >= 82:
        if g >= 170:
            return PALETTE[9]
        if g >= 132:
            return PALETTE[8]
        if g >= 98:
            return PALETTE[7]
        return PALETTE[6]
    # 3. Selain aksen bara/lumut di atas, petakan ke batu/debu terdekat (kecualikan aksen bara & lumut terang agar bebas bintik JPEG!)
    neutral_indices = (0, 1, 2, 3, 4, 5, 6, 14, 15, 16)
    return min(
        (PALETTE[idx] for idx in neutral_indices),
        key=lambda c: (c[0] - r) ** 2 + (c[1] - g) ** 2 + (c[2] - b) ** 2,
    )


def _segment_foreground(crop_rgb: np.ndarray, mode: str) -> np.ndarray:
    """Pisahkan siluet objek dari latar gelap #100E19 termasuk rongga gelap di bagian dalam badan."""
    diff = np.abs(crop_rgb.astype(np.int32) - np.array(BG_RGB, dtype=np.int32)).sum(axis=2)
    thresh = 34 if mode != "fx_ring" else 42
    raw_fg = diff > thresh

    # Banjiri latar luar dari 4 tepi crop sehingga rongga gelap internal (mata/lipatan lengan) tetap dianggap isi!
    h, w = raw_fg.shape
    exterior = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    # Piksel dianggap bisa ditembus banjir latar bila cukup gelap & dekat warna BG
    bg_passable = diff <= (40 if mode == "body" else 44)
    for x in range(w):
        for y in (0, h - 1):
            if bg_passable[y, x] and not exterior[y, x]:
                exterior[y, x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if bg_passable[y, x] and not exterior[y, x]:
                exterior[y, x] = True
                q.append((x, y))
    while q:
        cx, cy = q.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not exterior[ny, nx] and bg_passable[ny, nx]:
                exterior[ny, nx] = True
                q.append((nx, ny))

    if mode == "fx_ring":
        # Cincin shockwave berlubang di tengah -> jangan isi lubang tengahnya!
        fg = raw_fg
    else:
        fg = ~exterior

    # Buang bintik debu JPEG terisolasi berukuran <= 3 piksel sumber
    visited = np.zeros((h, w), dtype=bool)
    cleaned = fg.copy()
    for sy in range(h):
        for sx in range(w):
            if not cleaned[sy, sx] or visited[sy, sx]:
                continue
            comp: list[tuple[int, int]] = []
            dq: deque[tuple[int, int]] = deque([(sx, sy)])
            visited[sy, sx] = True
            while dq:
                px, py = dq.popleft()
                comp.append((px, py))
                for nx, ny in ((px - 1, py), (px + 1, py), (px, py - 1), (px, py + 1)):
                    if 0 <= nx < w and 0 <= ny < h and cleaned[ny, nx] and not visited[ny, nx]:
                        visited[ny, nx] = True
                        dq.append((nx, ny))
            if len(comp) <= 3:
                max_lum = max(int(crop_rgb[py, px].sum()) for px, py in comp)
                if max_lum < 420:
                    for px, py in comp:
                        cleaned[py, px] = False
    return cleaned


def _epx_scale2x(img_arr: np.ndarray) -> np.ndarray:
    """Perbesar 2x dengan algoritma pixel-art EPX/Scale2x murni agar tepi miring halus 1-px tanpa blok mixel 2x2."""
    h, w, c = img_arr.shape
    out = np.zeros((h * 2, w * 2, c), dtype=np.uint8)
    pad = np.pad(img_arr, ((1, 1), (1, 1), (0, 0)), mode="edge")
    # Bandingkan kesamaan RGBA lewat uint32 terkemas supaya cepat di NumPy
    packed = (
        (pad[:, :, 0].astype(np.uint32) << 24)
        | (pad[:, :, 1].astype(np.uint32) << 16)
        | (pad[:, :, 2].astype(np.uint32) << 8)
        | pad[:, :, 3].astype(np.uint32)
    )
    p = packed[1:-1, 1:-1]
    up = packed[:-2, 1:-1]
    dn = packed[2:, 1:-1]
    lf = packed[1:-1, :-2]
    rt = packed[1:-1, 2:]

    p_rgb = pad[1:-1, 1:-1]
    up_rgb = pad[:-2, 1:-1]
    dn_rgb = pad[2:, 1:-1]
    lf_rgb = pad[1:-1, :-2]
    rt_rgb = pad[1:-1, 2:]

    cond_tl = (lf == up) & (lf != dn) & (up != rt)
    cond_tr = (up == rt) & (up != lf) & (rt != dn)
    cond_bl = (dn == lf) & (dn != rt) & (lf != up)
    cond_br = (rt == dn) & (rt != up) & (dn != lf)

    out[0::2, 0::2] = np.where(cond_tl[:, :, None], lf_rgb, p_rgb)
    out[0::2, 1::2] = np.where(cond_tr[:, :, None], rt_rgb, p_rgb)
    out[1::2, 0::2] = np.where(cond_bl[:, :, None], lf_rgb, p_rgb)
    out[1::2, 1::2] = np.where(cond_br[:, :, None], rt_rgb, p_rgb)
    return out


def _largest_component_mask(alpha_mask: np.ndarray) -> np.ndarray:
    """Ambil komponen terhubung terbesar (badan utama Golem) agar kerikil/debu lepas tidak menggeser jangkar kaki & badan."""
    h, w = alpha_mask.shape
    visited = np.zeros((h, w), dtype=bool)
    best_comp: list[tuple[int, int]] = []
    for sy in range(h):
        for sx in range(w):
            if not alpha_mask[sy, sx] or visited[sy, sx]:
                continue
            comp: list[tuple[int, int]] = []
            dq: deque[tuple[int, int]] = deque([(sx, sy)])
            visited[sy, sx] = True
            while dq:
                px, py = dq.popleft()
                comp.append((px, py))
                for nx, ny in ((px - 1, py), (px + 1, py), (px, py - 1), (px, py + 1)):
                    if 0 <= nx < w and 0 <= ny < h and alpha_mask[ny, nx] and not visited[ny, nx]:
                        visited[ny, nx] = True
                        dq.append((nx, ny))
            if len(comp) > len(best_comp):
                best_comp = comp
    if not best_comp:
        return alpha_mask
    out = np.zeros((h, w), dtype=bool)
    for px, py in best_comp:
        out[py, px] = True
    return out


def extract_and_quantize(
    src_arr: np.ndarray,
    box: tuple[int, int, int, int],
    mode: str,
    foot_y_src: int | None,
    walk_frame_idx: int = -1,
) -> Image.Image:
    x0, y0, x1, y1 = box
    crop_rgb = src_arr[y0:y1, x0:x1]
    fg_mask = _segment_foreground(crop_rgb, mode)
    sh, sw = fg_mask.shape

    # 1) Kuantisasi bersih 1:1 di resolusi sumber terlebih dulu (menghilangkan artefak JPEG)
    base_scale = SCALE * 0.5  # ~0.81x sebelum EPX 2x -> total 1.62x dengan tangga piksel 1-px tajam!
    mid_w = max(1, int(round(sw * base_scale)))
    mid_h = max(1, int(round(sh * base_scale)))
    mid = np.zeros((mid_h, mid_w, 4), dtype=np.uint8)

    for oy in range(mid_h):
        sy0 = int(np.floor(oy / base_scale))
        sy1 = min(sh, max(sy0 + 1, int(np.ceil((oy + 1) / base_scale))))
        for ox in range(mid_w):
            sx0 = int(np.floor(ox / base_scale))
            sx1 = min(sw, max(sx0 + 1, int(np.ceil((ox + 1) / base_scale))))
            votes: Counter[tuple[int, int, int, int]] = Counter()
            total_sub = 0
            fg_sub = 0
            for sy in range(sy0, sy1):
                for sx in range(sx0, sx1):
                    total_sub += 1
                    if not fg_mask[sy, sx]:
                        continue
                    fg_sub += 1
                    r, g, b = (int(crop_rgb[sy, sx, 0]), int(crop_rgb[sy, sx, 1]), int(crop_rgb[sy, sx, 2]))
                    col = nearest_palette(r, g, b)
                    weight = 4 if col in (PALETTE[10], PALETTE[11], PALETTE[12], PALETTE[13]) else 1
                    votes[col] += weight
            min_fill = 0.32 if mode == "fx_ring" else 0.42
            if total_sub > 0 and (fg_sub / total_sub) >= min_fill and votes:
                mid[oy, ox] = votes.most_common(1)[0][0]

    # Bersihkan piksel bara terisolasi yang menempel lumut akibat kompresi JPEG 4:2:0
    moss_rgbs = {PALETTE[6][:3], PALETTE[7][:3], PALETTE[8][:3], PALETTE[9][:3]}
    ember_rgbs = {PALETTE[10][:3], PALETTE[11][:3]}
    for oy in range(mid_h):
        for ox in range(mid_w):
            if mid[oy, ox, 3] == 0 or tuple(int(v) for v in mid[oy, ox, :3]) not in ember_rgbs:
                continue
            moss_nb = 0
            for nx, ny in ((ox - 1, oy), (ox + 1, oy), (ox, oy - 1), (ox, oy + 1)):
                if 0 <= nx < mid_w and 0 <= ny < mid_h and mid[ny, nx, 3] > 0:
                    if tuple(int(v) for v in mid[ny, nx, :3]) in moss_rgbs:
                        moss_nb += 1
            if moss_nb >= 2:
                mid[oy, ox] = PALETTE[7]

    # Buang garis tepi gelap kabur bawaan JPEG di pinggir luar `mid` sebelum EPX 2x,
    # lalu pasang outline 1-px murni SESUDAH EPX 2x agar outline tetap setipis 1 piksel (bukan 2 piksel tebal)!
    if mode == "body":
        stripped = mid.copy()
        for oy in range(mid_h):
            for ox in range(mid_w):
                if mid[oy, ox, 3] == 0:
                    continue
                if tuple(int(v) for v in mid[oy, ox, :3]) == INK_OUTLINE[:3]:
                    touches_empty = False
                    for nx, ny in ((ox - 1, oy), (ox + 1, oy), (ox, oy - 1), (ox, oy + 1)):
                        if not (0 <= nx < mid_w and 0 <= ny < mid_h) or mid[ny, nx, 3] == 0:
                            touches_empty = True
                            break
                    if touches_empty:
                        stripped[oy, ox] = TRANSPARENT
        mid = stripped

    # 2) Perbesar 2x dengan EPX/Scale2x murni (menghasilkan ukuran raksasa ~130x100 px bebas kotak mixel!)
    small = _epx_scale2x(mid)
    out_h, out_w, _ = small.shape

    # Tambahkan siluet outline 1-px tajam pada mode body (tanpa menambah ketebalan ganda bila tepi sudah gelap)
    if mode == "body":
        alpha = small[:, :, 3] > 0
        padded = np.pad(alpha, 1, mode="constant", constant_values=False)
        dilated = (
            padded[1:-1, 1:-1]
            | padded[:-2, 1:-1]
            | padded[2:, 1:-1]
            | padded[1:-1, :-2]
            | padded[1:-1, 2:]
        )
        # Hanya gambar outline pada piksel kosong yang menempel piksel batu/lumut/bara bukan-tinta,
        # supaya siluet luar tidak menebal ganda namun tidak ada bagian terbuka tanpa garis tepi.
        outlined = np.zeros((out_h + 2, out_w + 2, 4), dtype=np.uint8)
        outlined[1:-1, 1:-1] = small
        for oy in range(out_h + 2):
            for ox in range(out_w + 2):
                if outlined[oy, ox, 3] > 0:
                    continue
                touches_non_ink = False
                for nx, ny in ((ox - 1, oy), (ox + 1, oy), (ox, oy - 1), (ox, oy + 1)):
                    if 0 <= nx < out_w + 2 and 0 <= ny < out_h + 2 and outlined[ny, nx, 3] > 0:
                        rgb_n = tuple(int(v) for v in outlined[ny, nx, :3])
                        # Jangan beri outline hitam di sekeliling busur gerak putih/debu tipis luar
                        if rgb_n not in (INK_OUTLINE[:3], PALETTE[15][:3], PALETTE[16][:3]):
                            touches_non_ink = True
                            break
                if touches_non_ink:
                    outlined[oy, ox] = INK_OUTLINE
        small = outlined
        out_h, out_w, _ = small.shape
        extra_pad = 1
    else:
        extra_pad = 0

    # Tempatkan ke dalam sel 88x60 dengan perataan baseline kaki yang presisi
    cell = Image.new("RGBA", (CELL_W, CELL_H), TRANSPARENT)
    patch = Image.fromarray(small, mode="RGBA")
    ys_nonzero = np.where(small[:, :, 3] > 0)[0]
    xs_nonzero = np.where(small[:, :, 3] > 0)[1]
    if len(ys_nonzero) == 0:
        return cell

    # Potong tepi transparan kosong dari `small` terlebih dulu agar seluruh lebar 86 px muat di x=1..86 tanpa terpotong!
    x_min_s, x_max_s = int(xs_nonzero.min()), int(xs_nonzero.max())
    y_min_s, y_max_s = int(ys_nonzero.min()), int(ys_nonzero.max())
    trimmed = small[y_min_s : y_max_s + 1, x_min_s : x_max_s + 1]
    th, tw, _ = trimmed.shape
    patch = Image.fromarray(trimmed, mode="RGBA")

    # Gunakan komponen badan utama (abaikan kerikil/debu/busur smear putih) agar badan tidak bergeser!
    fx_rgbs = {PALETTE[14][:3], PALETTE[15][:3], PALETTE[16][:3]}
    ember_hi_rgbs = {PALETTE[10][:3], PALETTE[11][:3], PALETTE[12][:3], PALETTE[13][:3]}
    solid_mask = trimmed[:, :, 3] > 0
    if mode == "body":
        non_fx_mask = np.zeros((th, tw), dtype=bool)
        t_ys, t_xs = np.where(solid_mask)
        for py_i, px_i in zip(t_ys.tolist(), t_xs.tolist()):
            if tuple(int(v) for v in trimmed[py_i, px_i, :3]) not in fx_rgbs:
                non_fx_mask[py_i, px_i] = True
        main_body = _largest_component_mask(non_fx_mask)
    else:
        main_body = solid_mask

    mb_ys, mb_xs = np.where(main_body)
    if walk_frame_idx >= 0 and len(mb_xs) >= 16:
        # Kunci poros horizontal langsung dari titik tengah sepasang mata oranye di crop sumber asli (`sy < 24`),
        # sehingga keenam frame Walk memiliki 0.0 px goyangan kepala/dada kiri-kanan!
        sr = crop_rgb[:24, :, 0].astype(np.int32)
        sg = crop_rgb[:24, :, 1].astype(np.int32)
        sb = crop_rgb[:24, :, 2].astype(np.int32)
        src_eye_mask = fg_mask[:24, :] & (sr >= 170) & ((sr - sg) >= 38) & ((sr - sb) >= 78)
        _, src_eye_xs = np.where(src_eye_mask)
        if len(src_eye_xs) >= 2:
            src_eye_cx = float(src_eye_xs.mean())
            eye_local = int(round(src_eye_cx * SCALE)) + extra_pad - x_min_s
            dest_x = (CELL_W // 2 + 8) - eye_local
        else:
            cx_patch = int(round((int(mb_xs.min()) + int(mb_xs.max())) * 0.5))
            dest_x = (CELL_W // 2) - cx_patch
    elif len(mb_xs) >= 16:
        cx_patch = int(round((int(mb_xs.min()) + int(mb_xs.max())) * 0.5))
        dest_x = (CELL_W // 2) - cx_patch
    else:
        dest_x = (CELL_W // 2) - (tw // 2)
    dest_x = max(1, min(CELL_W - tw - 2, dest_x))

    if walk_frame_idx >= 0 and len(mb_ys) >= 16:
        # Kurva bob kepala sinusoidal 2-langkah yang mulus & berbobot (tanpa loncat vertikal akibat kerikil kaki):
        # F0(Contact)=13 -> F1(Down)=15 -> F2(Pass High)=12 -> F3(Stomp)=16 -> F4(Push)=14 -> F5(Pass High)=12 -> kembali F0=13
        walk_head_tops = (13, 15, 12, 16, 14, 12)
        target_top = walk_head_tops[walk_frame_idx % len(walk_head_tops)]
        dest_y = target_top - int(mb_ys.min())
    elif foot_y_src is not None:
        foot_local = int(round((foot_y_src - y0) * SCALE)) + extra_pad - y_min_s
        dest_y = TARGET_FOOT_Y - foot_local
    else:
        dest_y = (CELL_H - th) // 2
    dest_y = max(1, min(CELL_H - th - 2, dest_y))

    cell.alpha_composite(patch, (dest_x, dest_y))
    return cell


def make_rotated_boulders(base_cell: Image.Image) -> list[Image.Image]:
    """Hasilkan 4 frame rotasi 0/90/180/270 derajat yang tajam dari batu lemparan."""
    arr = np.array(base_cell)
    ys, xs = np.where(arr[:, :, 3] > 0)
    if len(ys) == 0:
        return [base_cell] * 4
    sub = base_cell.crop((int(xs.min()), int(ys.min()), int(xs.max()) + 1, int(ys.max()) + 1))
    frames: list[Image.Image] = []
    for rot in (None, Image.Transpose.ROTATE_270, Image.Transpose.ROTATE_180, Image.Transpose.ROTATE_90):
        r_im = sub if rot is None else sub.transpose(rot)
        c = Image.new("RGBA", (CELL_W, CELL_H), TRANSPARENT)
        ox = (CELL_W - r_im.width) // 2
        oy = (CELL_H - r_im.height) // 2
        c.alpha_composite(r_im, (ox, oy))
        frames.append(c)
    return frames


def _draw_levitating_stones(arr: np.ndarray, offsets: list[tuple[int, int, bool]]) -> None:
    """Gambar bongkahan batu berfaset 3-warna dengan outline #1c1626 yang melayang naik saat Golem menyusun tubuhnya."""
    h, w, _ = arr.shape
    for cx, cy, big in offsets:
        w_p = 8 if big else 6
        h_p = 6 if big else 5
        x0 = max(2, min(w - w_p - 3, cx))
        y0 = max(2, min(h - h_p - 3, cy))
        arr[y0 : y0 + h_p, x0 : x0 + w_p] = INK_OUTLINE
        if big:
            arr[y0 + 1 : y0 + 5, x0 + 1 : x0 + 7] = PALETTE[2]
            arr[y0 + 1 : y0 + 3, x0 + 1 : x0 + 5] = PALETTE[4]
            arr[y0 + 1, x0 + 2 : x0 + 5] = PALETTE[5]
        else:
            arr[y0 + 1 : y0 + 4, x0 + 1 : x0 + 5] = PALETTE[2]
            arr[y0 + 1 : y0 + 3, x0 + 1 : x0 + 4] = PALETTE[4]


def make_awaken_frames(
    death_frames: list[Image.Image],
    charge_frames: list[Image.Image],
) -> list[Image.Image]:
    """Bangun 6 frame Entrance / Awaken (Menyusun Tubuh Bangun dari Tidur) secara mulus dari gundukan batu berlumut."""
    ember_set = {PALETTE[10][:3], PALETTE[11][:3], PALETTE[12][:3], PALETTE[13][:3]}

    # Frame 0: Dormant Stone Pile (gundukan batu berlumut tidur — seluruh bara mata & rune padam 100%)
    f0 = np.array(death_frames[5]).copy()
    ys0, xs0 = np.where(f0[:, :, 3] > 0)
    for py, px in zip(ys0.tolist(), xs0.tolist()):
        if tuple(int(v) for v in f0[py, px, :3]) in ember_set:
            f0[py, px] = PALETTE[1]

    # Frame 1: Gundukan mulai merapat, bara mata mulai berkedip redup + kerikil mulai terangkat di udara luar
    f1 = np.array(death_frames[4]).copy()
    ys1, xs1 = np.where(f1[:, :, 3] > 0)
    for py, px in zip(ys1.tolist(), xs1.tolist()):
        rgb = tuple(int(v) for v in f1[py, px, :3])
        if rgb in (PALETTE[12][:3], PALETTE[13][:3]):
            f1[py, px] = PALETTE[10]
    _draw_levitating_stones(f1, [(26, 108, False), (172, 106, True), (34, 92, False), (164, 90, False)])

    # Frame 2: Kedua lengan batu besar menumpu tanah mengangkat punggung berlumut + batu melayang naik
    f2 = np.array(death_frames[3]).copy()
    _draw_levitating_stones(f2, [(28, 86, True), (170, 84, False), (36, 68, False), (162, 66, True)])

    # Frame 3: Kaki batu menapak & bahu raksasa terangkat menyusun keseimbangan
    f3 = np.array(death_frames[2]).copy()
    _draw_levitating_stones(f3, [(30, 62, False), (168, 60, False)])

    # Frame 4: Berdiri kokoh merendahkan kuda-kuda mengumpulkan energi kuno
    f4 = np.array(charge_frames[2]).copy()

    # Frame 5: Inti rune dada & mata menyala penuh keemasan (siap bertempur!)
    f5 = np.array(charge_frames[3]).copy()

    return [Image.fromarray(arr, mode="RGBA") for arr in (f0, f1, f2, f3, f4, f5)]


def build_all_rows(src_arr: np.ndarray) -> list[tuple[str, list[Image.Image]]]:
    rows: list[tuple[str, list[Image.Image]]] = []
    by_name: dict[str, list[Image.Image]] = {}
    for name, mode, foot_y, boxes in ROW_SPECS:
        if name == "Projectile: Boulder":
            base_boulder = extract_and_quantize(src_arr, boxes[0], mode, foot_y)
            frames = make_rotated_boulders(base_boulder)
        else:
            is_walk = name == "Walk / Move"
            frames = [
                extract_and_quantize(src_arr, bx, mode, foot_y, walk_frame_idx=(idx if is_walk else -1))
                for idx, bx in enumerate(boxes)
            ]
        rows.append((name, frames))
        by_name[name] = frames
    rows.append(("Awaken / Entrance", make_awaken_frames(by_name["Death"], by_name["Charge / Power Up"])))
    return rows


def build_sheet(rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    sheet = Image.new("RGBA", (COLS * CELL_W, ROWS * CELL_H), TRANSPARENT)
    for r_idx, (_, frames) in enumerate(rows):
        for c_idx, frame in enumerate(frames):
            sheet.alpha_composite(frame, (c_idx * CELL_W, r_idx * CELL_H))
    return sheet


def build_breakdown(rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    scale = 1
    label_w = 210
    row_h = CELL_H * scale + 10
    canvas = Image.new(
        "RGBA",
        (label_w + COLS * CELL_W * scale + 20, ROWS * row_h + 20),
        (24, 20, 32, 255),
    )
    draw = ImageDraw.Draw(canvas)
    for r_idx, (name, frames) in enumerate(rows):
        y = 10 + r_idx * row_h
        draw.line([(10, y + row_h - 3), (canvas.width - 10, y + row_h - 3)], fill=(62, 54, 78, 255), width=1)
        draw.text((12, y + (CELL_H * scale) // 2 - 6), f"R{r_idx}: {name} ({len(frames)})", fill=(242, 226, 191, 255))
        for c_idx, frame in enumerate(frames):
            up = frame.resize((CELL_W * scale, CELL_H * scale), Image.Resampling.NEAREST)
            canvas.alpha_composite(up, (label_w + c_idx * CELL_W * scale, y))
    return canvas


def build_comparison(src_im: Image.Image, rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    # Sertakan perbandingan skala nyata 1:1 antara MC `outlander_m_v7` vs Stone Golem baru!
    mc_idle = Image.new("RGBA", (24, 44), TRANSPARENT)
    mc_meta_p = ROOT / "godot" / "assets" / "rig" / "outlander_m_v7" / "anim_meta.json"
    mc_sheet_p = ROOT / "godot" / "assets" / "rig" / "outlander_m_v7" / "sheet.png"
    if mc_meta_p.exists() and mc_sheet_p.exists():
        import json
        meta = json.loads(mc_meta_p.read_text(encoding="utf-8"))
        idx = meta["packed"]["S_idle"][0]
        _, rx, ry, rw, rh, _, _ = meta["rects"][idx]
        mc_idle = Image.open(mc_sheet_p).convert("RGBA").crop((rx, ry, rx + rw, ry + rh))

    samples = [
        ("Idle", (335, 3, 420, 69), rows[0][1][0]),
        ("Charge", (687, 230, 800, 306), rows[4][1][3]),
        ("Punch", (673, 313, 763, 386), rows[5][1][3]),
        ("Ground Slam", (776, 392, 892, 470), rows[6][1][4]),
        ("Rock Throw", (560, 475, 637, 553), rows[7][1][2]),
    ]
    col_w = 220
    canvas = Image.new("RGBA", (col_w * (len(samples) + 1) + 24, 300), (24, 20, 32, 255))
    draw = ImageDraw.Draw(canvas)

    # Kolom 0: Perbandingan Skala 1:1 Nyata di Game (MC vs Stone Golem)
    draw.text((22, 8), "Skala Game 1:1 (MC vs Golem)", fill=(255, 218, 128, 255))
    g_idle = rows[0][1][0]
    g_up = g_idle.resize((CELL_W, CELL_H), Image.Resampling.NEAREST)
    canvas.alpha_composite(g_up, (26, 130))
    canvas.alpha_composite(mc_idle, (18, 130 + TARGET_FOOT_Y - mc_idle.height))
    draw.text((16, 268), f"MC ({mc_idle.height}px) vs Golem (~5x badan)", fill=(242, 226, 191, 255))

    for idx, (lbl, sbox, clean_cell) in enumerate(samples):
        x_base = 14 + (idx + 1) * col_w
        scrop = src_im.crop(sbox).convert("RGBA")
        canvas.alpha_composite(scrop, (x_base + (col_w - scrop.width) // 2, 28))
        canvas.alpha_composite(clean_cell, (x_base + (col_w - CELL_W) // 2, 130))
        draw.text((x_base + 52, 8), f"{lbl} (Sumber)", fill=(190, 178, 206, 255))
        draw.text((x_base + 42, 268), f"{lbl} (Game 1:1)", fill=(242, 226, 191, 255))
    return canvas


def verify_sheet(sheet: Image.Image) -> tuple[int, int]:
    arr = np.array(sheet)
    alpha = arr[:, :, 3]
    semi = int(np.sum((alpha > 0) & (alpha < 255)))
    opaque = arr[alpha == 255]
    pure_black = int(np.sum((opaque[:, 0] == 0) & (opaque[:, 1] == 0) & (opaque[:, 2] == 0)))
    assert semi == 0, f"Ditemukan {semi} piksel semi-transparan!"
    assert pure_black == 0, f"Ditemukan {pure_black} piksel hitam pekat #000000!"
    packed = (opaque[:, 0].astype(np.uint32) << 16) | (opaque[:, 1].astype(np.uint32) << 8) | opaque[:, 2].astype(np.uint32)
    return int(np.unique(packed).size), int(len(opaque))


def main() -> None:
    if not SOURCE_PATH.exists():
        raise FileNotFoundError(f"Sumber tidak ditemukan: {SOURCE_PATH}")
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    GAME_ASSET.parent.mkdir(parents=True, exist_ok=True)

    src_im = Image.open(SOURCE_PATH).convert("RGB")
    src_arr = np.array(src_im)

    rows = build_all_rows(src_arr)
    sheet = build_sheet(rows)
    n_colors, n_px = verify_sheet(sheet)

    sheet.save(GAME_ASSET)
    sheet.save(PREVIEW_DIR / "stone_golem_sheet_preview.png")
    build_breakdown(rows).save(PREVIEW_DIR / "stone_golem_breakdown.png")
    build_comparison(src_im, rows).save(PREVIEW_DIR / "stone_golem_source_comparison.png")

    print(
        f"OK: {GAME_ASSET.relative_to(ROOT)} ({sheet.width}x{sheet.height}, sel {CELL_W}x{CELL_H}, "
        f"{n_colors} warna terkunci, {n_px} piksel opak, 0 #000000, 0 semi-alpha)"
    )


if __name__ == "__main__":
    main()

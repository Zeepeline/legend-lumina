#!/usr/bin/env python3
"""Membangun master Aseprite 7-layer cel-shaded `village_ranch_clean.aseprite`
(432x248, palet terpadu Desa Lumina selaras `HouseCottage` & `HouseArka`) serta
4 sprite gerbang terharmonisasi untuk `VillageRanch`.
"""

from __future__ import annotations

from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BACKUP_DIR = ROOT / "tools" / "aseprite_village" / "backups" / "village_ranch_pre_impl_20261207"
OUT_ASE = ROOT / "tools" / "aseprite_village" / "village_ranch_clean.aseprite"
OUT_GODOT = ROOT / "godot" / "assets" / "art" / "buildings" / "layered"
ASEPRITE_BIN = Path("/opt/homebrew/bin/aseprite")

# ---------------------------------------------------------------------------
# Palet Master Cel-Shaded Desa Lumina (28 warna HouseCottage/HouseArka + 3 jerami = 31)
# ---------------------------------------------------------------------------
INK = (0x2E, 0x1E, 0x22, 255)
DARK_BRN = (0x36, 0x05, 0x01, 255)

# Genteng terakota (identik HouseCottage & HouseArka)
ROOF_HI = (0xE3, 0x91, 0x63, 255)
ROOF_LIP = (0xD5, 0x6F, 0x4D, 255)
ROOF_BASE = (0xC4, 0x55, 0x2C, 255)
ROOF_DARK = (0xA9, 0x43, 0x22, 255)
ROOF_SHAD = (0x8F, 0x30, 0x15, 255)
ROOF_GROUT = (0x57, 0x02, 0x00, 255)

# Kayu oak
WOOD_HI = (0xB2, 0x8A, 0x6B, 255)
WOOD_LT = (0xA0, 0x6A, 0x51, 255)
WOOD_MID = (0x9D, 0x55, 0x32, 255)
WOOD_SH = (0x70, 0x46, 0x2E, 255)
WOOD_DK = (0x67, 0x38, 0x27, 255)
WOOD_DEEP = (0x5D, 0x22, 0x14, 255)

# Dinding plester krem
PLASTER_HI = (0xFE, 0xEE, 0xD8, 255)
PLASTER_BASE = (0xE6, 0xCC, 0xA7, 255)
PLASTER_SH = (0xD6, 0xB8, 0x92, 255)

# Batu & besi
STONE_HI = PLASTER_BASE
STONE_LT = WOOD_HI
STONE_MID = (0x74, 0x57, 0x4A, 255)
IRON_LT = (0x6E, 0x68, 0x6A, 255)
IRON_DK = (0x4A, 0x46, 0x48, 255)

# Kaca biru 4 warna standar desa
GLASS_DK = (0x2C, 0x55, 0x6E, 255)
GLASS_MID = (0x42, 0x86, 0xA6, 255)
GLASS_LT = (0x68, 0xB4, 0xCC, 255)
GLASS_HI = (0x92, 0xCC, 0xD8, 255)

# Daun & bunga
LEAF_DK = (0x3D, 0x5B, 0x1E, 255)
LEAF_LT = (0x7D, 0x92, 0x55, 255)
PETAL_PK = (0xFF, 0xB2, 0xC4, 255)
PETAL_DK = (0xCE, 0x75, 0x91, 255)

# Jerami emas khusus VillageRanch (3 warna)
HAY_HI = (0xFA, 0xCA, 0x68, 255)
HAY_MID = (0xF2, 0xB4, 0x56, 255)
HAY_SH = (0xD6, 0x8B, 0x36, 255)

MASTER_PALETTE: list[tuple[int, int, int, int]] = [
    INK, DARK_BRN, ROOF_GROUT, ROOF_SHAD, ROOF_DARK, ROOF_BASE, ROOF_LIP, ROOF_HI,
    WOOD_DEEP, WOOD_DK, WOOD_SH, WOOD_MID, WOOD_LT, WOOD_HI,
    PLASTER_SH, PLASTER_BASE, PLASTER_HI,
    STONE_MID, IRON_DK, IRON_LT,
    GLASS_DK, GLASS_MID, GLASS_LT, GLASS_HI,
    LEAF_DK, LEAF_LT, PETAL_DK, PETAL_PK,
    HAY_SH, HAY_MID, HAY_HI,
]

# Pemetaan 1-ke-1 warna lama VillageRanch -> Palet Master Desa Lumina
COLOR_REMAP: dict[tuple[int, int, int], tuple[int, int, int, int]] = {
    (0x2E, 0x1E, 0x22): INK,
    (0x48, 0x2A, 0x20): WOOD_DEEP,
    (0x57, 0x3A, 0x44): IRON_DK,
    (0x4A, 0x46, 0x48): IRON_DK,
    (0x6E, 0x68, 0x6A): IRON_LT,
    (0x8A, 0x84, 0x82): IRON_LT,
    (0x5F, 0x2A, 0x21): WOOD_DEEP,
    (0x67, 0x38, 0x27): WOOD_DK,
    (0x73, 0x47, 0x30): WOOD_SH,
    (0x80, 0x4E, 0x32): WOOD_SH,
    (0x9A, 0x66, 0x42): WOOD_MID,
    (0x9B, 0x6C, 0x4E): WOOD_LT,
    (0xC4, 0x88, 0x5E): WOOD_LT,
    (0xA1, 0x53, 0x2F): WOOD_MID,
    (0x8A, 0x38, 0x22): ROOF_DARK,
    (0xBE, 0x57, 0x2E): ROOF_BASE,
    (0xD1, 0x67, 0x34): ROOF_BASE,
    (0xE1, 0x7E, 0x40): ROOF_HI,
    (0xD8, 0x76, 0x44): ROOF_LIP,
    (0x6C, 0x56, 0x4A): STONE_MID,
    (0x6C, 0x54, 0x4C): STONE_MID,
    (0x7C, 0x66, 0x54): STONE_MID,
    (0x96, 0x7A, 0x66): STONE_LT,
    (0x9A, 0x82, 0x6C): STONE_LT,
    (0xAF, 0x8E, 0x6A): STONE_LT,
    (0xB0, 0x98, 0x80): PLASTER_SH,
    (0xB4, 0x96, 0x87): PLASTER_SH,
    (0xD0, 0xB0, 0x8C): PLASTER_SH,
    (0xE7, 0xD1, 0xA6): PLASTER_BASE,
    (0xF3, 0xF5, 0xDC): PLASTER_HI,
    (0xFF, 0xEE, 0xB2): PLASTER_HI,
    (0xF8, 0xCE, 0x68): HAY_HI,
    (0xFA, 0xCA, 0x68): HAY_HI,
    (0xE8, 0xC6, 0x5C): HAY_HI,
    (0xF2, 0xB4, 0x56): HAY_MID,
    (0xE4, 0x99, 0x56): HAY_MID,
    (0xD6, 0x8B, 0x36): HAY_SH,
    (0xC4, 0x9C, 0x3E): HAY_SH,
    (0x2D, 0x57, 0x2D): LEAF_DK,
    (0x4E, 0x7D, 0x36): LEAF_LT,
    (0x52, 0x7C, 0x38): LEAF_LT,
    (0x5D, 0x87, 0x43): LEAF_LT,
    (0x44, 0x73, 0x98): GLASS_MID,
    (0x52, 0x7A, 0x9C): GLASS_MID,
    (0x78, 0xA4, 0xC4): GLASS_LT,
    (0x2E, 0x4D, 0x6B): GLASS_DK,
}


def nearest_master(rgb: tuple[int, int, int]) -> tuple[int, int, int, int]:
    """Cari warna terdekat di MASTER_PALETTE untuk fallback warna langka."""
    if rgb in COLOR_REMAP:
        return COLOR_REMAP[rgb]
    r, g, b = rgb
    best = INK
    best_d = 10**9
    for c in MASTER_PALETTE:
        d = (r - c[0]) ** 2 + (g - c[1]) ** 2 + (b - c[2]) ** 2
        if d < best_d:
            best_d = d
            best = c
    return best


def remap_image(img: Image.Image) -> Image.Image:
    out = img.convert("RGBA").copy()
    w, h = out.size
    px = out.load()
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 128:
                px[x, y] = (0, 0, 0, 0)
            else:
                px[x, y] = nearest_master((r, g, b))
    return out


def denoise_isolated(img: Image.Image, box: tuple[int, int, int, int], protect: set[tuple[int, int, int, int]] | None = None) -> None:
    """Bersihkan piksel yatim 1px (4-tetangga beda warna) dalam area tertentu."""
    if protect is None:
        protect = {INK, DARK_BRN}
    px = img.load()
    x0, y0, x1, y1 = box
    changes: list[tuple[int, int, tuple[int, int, int, int]]] = []
    for y in range(max(1, y0), min(img.height - 1, y1)):
        for x in range(max(1, x0), min(img.width - 1, x1)):
            c = px[x, y]
            if c[3] == 0 or c in protect:
                continue
            nbs = [px[x - 1, y], px[x + 1, y], px[x, y - 1], px[x, y + 1]]
            nbs = [n for n in nbs if n[3] == 255 and n not in protect]
            if not nbs:
                continue
            if c not in nbs:
                # Pilih tetangga terbanyak
                counts: dict[tuple[int, int, int, int], int] = {}
                for n in nbs:
                    counts[n] = counts.get(n, 0) + 1
                best = max(counts.items(), key=lambda kv: kv[1])[0]
                changes.append((x, y, best))
    for x, y, c in changes:
        px[x, y] = c


def fill_rect(px, x0: int, y0: int, x1: int, y1: int, col: tuple[int, int, int, int]) -> None:
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px[x, y] = col


def draw_rect_outline(px, x0: int, y0: int, x1: int, y1: int, col: tuple[int, int, int, int]) -> None:
    for x in range(x0, x1 + 1):
        px[x, y0] = col
        px[x, y1] = col
    for y in range(y0, y1 + 1):
        px[x0, y] = col
        px[x1, y] = col


def draw_stone_wall(
    px,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    row_h: int = 5,
    mortar: tuple[int, int, int, int] = INK,
    seed: int = 0,
) -> None:
    """Gambar susunan bata/batu cel-shaded rapi bergaya HouseCottage/HouseArka."""
    tones = [STONE_LT, STONE_MID, IRON_LT, STONE_LT, PLASTER_SH]
    y = y0
    row_idx = 0
    while y <= y1:
        ry1 = min(y1, y + row_h - 1)
        # Garis mortar bawah baris
        x = x0
        offset = (row_idx % 2) * 5
        bw_list = [9, 7, 10, 8]
        bi = 0
        cur_x = x0 - offset
        while cur_x <= x1:
            bw = bw_list[(bi + row_idx + seed) % len(bw_list)]
            bx0 = max(x0, cur_x)
            bx1 = min(x1, cur_x + bw - 1)
            if bx1 >= bx0:
                base = tones[(bi * 3 + row_idx * 2 + seed) % len(tones)]
                hi = PLASTER_BASE if base in (STONE_LT, PLASTER_SH) else STONE_LT
                sh = IRON_DK if base == IRON_LT else STONE_MID
                if base == STONE_MID:
                    sh = IRON_DK
                for yy in range(y, ry1 + 1):
                    for xx in range(bx0, bx1 + 1):
                        if yy == ry1 and ry1 < y1:
                            px[xx, yy] = mortar
                        elif xx == bx1 and cur_x + bw - 1 < x1:
                            px[xx, yy] = mortar
                        elif yy == y and (ry1 - y) >= 2:
                            px[xx, yy] = hi
                        elif yy == ry1 - 1 and (ry1 - y) >= 3:
                            px[xx, yy] = sh
                        else:
                            px[xx, yy] = base
            cur_x += bw
            bi += 1
        y += row_h
        row_idx += 1


def draw_blue_glass_pane(px, x0: int, y0: int, x1: int, y1: int) -> None:
    """Gambar 1 panel kaca biru 4 warna bergaya HouseCottage/HouseArka."""
    w = x1 - x0 + 1
    h = y1 - y0 + 1
    for dy in range(h):
        for dx in range(w):
            x, y = x0 + dx, y0 + dy
            if dy == 0:
                px[x, y] = GLASS_DK
            elif dy == h - 1:
                px[x, y] = GLASS_LT
            else:
                diag = dx + dy
                if diag in (w - 1, w) and dy <= h - 2:
                    px[x, y] = GLASS_HI if (dy <= 2 or diag == w - 1) else GLASS_LT
                elif diag == w - 3 and 1 <= dy <= h - 3:
                    px[x, y] = GLASS_LT
                else:
                    px[x, y] = GLASS_MID


def draw_chimney(px) -> None:
    """Gambar ulang cerobong batu kiri atas (x=29..52, y=4..54) bergaya HouseCottage/HouseArka."""
    # Bersihkan area cerobong atas dulu (y=4..28) tanpa menghapus atap di luar x=29..52
    for y in range(4, 24):
        for x in range(28, 54):
            px[x, y] = (0, 0, 0, 0)

    # Topi cerobong krem (x=29..52, y=4..17) — konsisten dengan chimney_positions (-168,-233) -> (48,15)
    # Bentuk atas melengkung 1px di sudut
    for y in range(4, 18):
        lx = 30 if y in (4, 17) else 29
        rx = 51 if y in (4, 17) else 52
        for x in range(lx, rx + 1):
            if y == 4 or y == 17 or x == lx or x == rx:
                px[x, y] = INK
            elif y == 5:
                px[x, y] = PLASTER_HI
            elif y <= 12:
                px[x, y] = PLASTER_BASE if x <= 46 else PLASTER_SH
            elif y <= 15:
                px[x, y] = PLASTER_SH if x <= 44 else STONE_LT
            else:
                px[x, y] = STONE_MID

    # Lubang cerobong gelap di dalam topi (x=34..47, y=7..12)
    draw_rect_outline(px, 33, 6, 48, 12, INK)
    fill_rect(px, 34, 7, 47, 11, DARK_BRN)
    fill_rect(px, 34, 7, 47, 8, WOOD_DEEP)
    # Sorotan bibir bawah lubang
    for x in range(34, 48):
        px[x, 12] = PLASTER_HI

    # Leher/batang batu cerobong (x=31..50, y=18..51) meruncing mengikuti kemiringan atap di dasar
    # Kemiringan atap kiri: di x=31 dasar ~y=52, di x=50 dasar ~y=38
    for y in range(18, 53):
        for x in range(31, 51):
            base_y = int(round(52 - (x - 31) * 0.72))
            if y > base_y:
                continue
            if x in (31, 50) or y == base_y:
                px[x, y] = INK
            elif y == 18:
                px[x, y] = STONE_MID
            else:
                px[x, y] = STONE_LT

    # Isi bata batu bertangga di batang cerobong (x=32..49, y=19..50)
    row_h = 5
    tones = [STONE_LT, IRON_LT, STONE_MID, PLASTER_SH, STONE_LT]
    y = 19
    r_idx = 0
    while y < 51:
        ry1 = y + row_h - 1
        off = (r_idx % 2) * 4
        cur_x = 32 - off
        bi = 0
        while cur_x <= 49:
            bw = 8 if (bi + r_idx) % 2 == 0 else 7
            bx0 = max(32, cur_x)
            bx1 = min(49, cur_x + bw - 1)
            base = tones[(bi * 2 + r_idx) % len(tones)]
            hi = PLASTER_BASE if base in (STONE_LT, PLASTER_SH) else STONE_LT
            for yy in range(y, min(51, ry1 + 1)):
                for xx in range(bx0, bx1 + 1):
                    base_y = int(round(52 - (xx - 31) * 0.72))
                    if yy >= base_y:
                        continue
                    if yy == ry1 or (xx == bx1 and cur_x + bw - 1 < 49):
                        px[xx, yy] = INK
                    elif yy == y:
                        px[xx, yy] = hi
                    else:
                        px[xx, yy] = base
            cur_x += bw
            bi += 1
        y += row_h
        r_idx += 1

    # Bayangan kontak 1-2px di kanan cerobong pada atap
    for y in range(19, 39):
        if px[51, y][3] > 0:
            px[51, y] = DARK_BRN
        if px[52, y][3] > 0:
            px[52, y] = ROOF_SHAD


def draw_gable_tiles_on_mask(
    px,
    mask_img: Image.Image,
    x0: int,
    x1: int,
    y0: int,
    y1: int,
    ridge_x0: int,
    ridge_x1: int,
    ridge_y0: int,
    ridge_y1: int,
    slope: float,
    tile_w: int = 8,
    tile_h: int = 10,
    seed: int = 0,
    exclude_fn=None,
) -> None:
    """Gambar ulang atap pelana (gable) dengan jalur genteng vertikal cel-shaded
    seragam terakota Desa Lumina, tepat di dalam siluet asli `mask_img`.
    """
    orig_alpha = mask_img.load()
    mw, mh = mask_img.size
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if orig_alpha[x, y][3] == 0:
                continue
            if exclude_fn is not None and exclude_fn(x, y):
                continue

            # Cek apakah piksel tepi siluet luar
            is_border = False
            for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                nx, ny = x + dx, y + dy
                if nx < 0 or ny < 0 or nx >= mw or ny >= mh:
                    is_border = True
                    break
                if orig_alpha[nx, ny][3] == 0:
                    is_border = True
                    break
            if is_border:
                px[x, y] = DARK_BRN
                continue

            # Balok ridge tengah vertikal
            if ridge_x0 <= x <= ridge_x1 and ridge_y0 <= y <= ridge_y1:
                if x in (ridge_x0, ridge_x1) or y in (ridge_y0, ridge_y1):
                    px[x, y] = DARK_BRN
                elif y == ridge_y0 + 1:
                    px[x, y] = WOOD_HI
                elif y == ridge_y1 - 1:
                    px[x, y] = WOOD_DEEP
                elif x == ridge_x0 + 1:
                    px[x, y] = WOOD_LT
                elif x == ridge_x1 - 1:
                    px[x, y] = WOOD_SH
                else:
                    px[x, y] = WOOD_MID
                continue

            # Sayap genteng kiri / kanan: kolom vertikal paralel ridge, sambungan silang miring sejajar atap
            side = -1 if x < ridge_x0 else 1
            dist_x = (ridge_x0 - 1 - x) if side == -1 else (x - (ridge_x1 + 1))
            col_idx = dist_x // tile_w
            lx = dist_x % tile_w

            # Proyeksi y sepanjang kemiringan atap
            # Di sisi kiri (x makin kecil), atap turun (y makin besar): y_along = y - dist_x * slope
            y_shifted = int(round(y - dist_x * slope)) + (col_idx % 2) * (tile_h // 2)
            row_idx = y_shifted // tile_h
            ly = y_shifted % tile_h

            # Variasi organik ~22% genteng sedikit lebih gelap (#a94322) seperti HouseCottage
            is_dark_tile = ((col_idx * 7 + row_idx * 13 + (0 if side == -1 else 5) + seed) % 9) in (2, 7)

            if lx == tile_w - 1:
                # Garis sela kolom vertikal antar jalur genteng
                px[x, y] = DARK_BRN
            elif ly == tile_h - 1:
                # Garis sela silang miring antar genteng
                px[x, y] = ROOF_GROUT if lx > 0 else DARK_BRN
            elif lx == 0:
                # Sisi tepi terkena cahaya (bevel kiri/atas tiap genteng)
                px[x, y] = ROOF_LIP if is_dark_tile else ROOF_HI
            elif ly == tile_h - 2:
                # Bibir bawah genteng
                px[x, y] = ROOF_LIP if is_dark_tile else ROOF_HI
            elif ly == 0:
                # Bayangan tumpukan tipis tepat di bawah genteng atasnya
                px[x, y] = ROOF_SHAD if is_dark_tile else ROOF_DARK
            else:
                px[x, y] = ROOF_DARK if is_dark_tile else ROOF_BASE

            # Bayangan kontak 1px di samping balok ridge
            if dist_x == 0 and px[x, y] not in (DARK_BRN, ROOF_GROUT):
                px[x, y] = ROOF_SHAD


def draw_mid_barn_roof(px, orig_roof: Image.Image) -> None:
    """Gambar ulang atap lumbung tengah horizontal (x=76..201, y=21..96) + kanopi hayloft."""
    # Bersihkan sisa 1px nyasar di atas ridge horizontal (y=19..20)
    for y in range(19, 21):
        for x in range(76, 204):
            px[x, y] = (0, 0, 0, 0)

    # Area atap horizontal di sebelah kanan lembah atap pelana kiri:
    # Lembah (valley) berjalan dari ~(69, 21) turun ke ~(114, 96)
    def valley_x(y: int) -> float:
        return 69.0 + (y - 21) * (46.0 / 75.0)

    # 1. Balok ridge horizontal (x=75..201, y=21..29)
    for y in range(21, 30):
        vx = int(valley_x(y))
        for x in range(max(75, vx), 202):
            if y in (21, 29) or x == 201:
                px[x, y] = DARK_BRN
            elif y == 22:
                px[x, y] = WOOD_LT
            elif y <= 25:
                px[x, y] = WOOD_MID
            elif y == 26:
                px[x, y] = ROOF_HI if (x % 31 != 0) else WOOD_SH
            elif y <= 28:
                px[x, y] = WOOD_DEEP
            else:
                px[x, y] = DARK_BRN

    # 2. Genteng horizontal staggered (y=30..95) — identik HouseCottage/HouseArka (10x11 px)
    row_h = 11
    tile_w = 10
    for y in range(30, 96):
        vx = int(valley_x(y))
        row_idx = (y - 30) // row_h
        ly = (y - 30) % row_h
        off = (row_idx % 2) * (tile_w // 2)
        for x in range(max(76, vx), 202):
            # Lubang jendela hayloft terbuka di x=133..165, y=58..95 (diisi gelap di Body)
            if 133 <= x <= 165 and y >= 58:
                px[x, y] = (0, 0, 0, 0)
                continue
            # Tepi kanan atap
            if x == 201 or y == 95:
                px[x, y] = DARK_BRN
                continue
            if x == 200:
                px[x, y] = ROOF_SHAD
                continue
            col_idx = (x - 76 + off) // tile_w
            lx = (x - 76 + off) % tile_w
            is_dark = ((col_idx * 5 + row_idx * 11) % 7) in (1, 5)
            if ly == row_h - 1 or y == 94:
                px[x, y] = DARK_BRN
            elif lx == tile_w - 1:
                px[x, y] = ROOF_GROUT if ly < row_h - 2 else DARK_BRN
            elif ly == 0:
                px[x, y] = ROOF_SHAD if is_dark else ROOF_DARK
            elif ly == row_h - 2:
                px[x, y] = ROOF_LIP if is_dark else ROOF_HI
            else:
                px[x, y] = ROOF_DARK if is_dark else ROOF_BASE

            # Bayangan lembah 2px di sisi kanan atap pelana kiri
            if x <= vx + 2 and px[x, y] != DARK_BRN:
                px[x, y] = ROOF_SHAD if x <= vx + 1 else ROOF_DARK

    # 3. Kanopi hayloft kecil (shed dormer canopy, x=127..170, y=36..57)
    for y in range(36, 58):
        for x in range(127, 171):
            if y in (36, 57) or x in (127, 170):
                px[x, y] = DARK_BRN
            elif y == 37:
                px[x, y] = WOOD_LT
            elif y == 38:
                px[x, y] = WOOD_SH
            elif y == 39:
                px[x, y] = DARK_BRN
            elif y <= 52:
                ry = y - 40
                r_i = 0 if ry < 6 else 1
                lly = ry if ry < 6 else ry - 6
                off = r_i * 4
                lx = (x - 128 + off) % 8
                if (r_i == 0 and lly == 5) or (r_i == 1 and lly == 6):
                    px[x, y] = DARK_BRN
                elif lx == 7:
                    px[x, y] = ROOF_GROUT
                elif lly == 0:
                    px[x, y] = ROOF_DARK
                elif (r_i == 0 and lly == 4) or (r_i == 1 and lly == 5):
                    px[x, y] = ROOF_HI
                else:
                    px[x, y] = ROOF_BASE
            elif y <= 55:
                px[x, y] = WOOD_MID if y == 53 else WOOD_SH
            else:
                px[x, y] = WOOD_DEEP

    # Bayangan kontak 1px di samping kanopi
    for y in range(38, 58):
        if px[171, y][3] > 0:
            px[171, y] = ROOF_SHAD

    # 4. Kusen & daun jendela hayloft terbuka di kiri (x=125..133, y=58..92) + kusen kanan (x=166..169, y=58..92)
    for y in range(58, 93):
        px[166, y] = DARK_BRN
        px[167, y] = WOOD_SH
        px[168, y] = WOOD_MID
        px[169, y] = DARK_BRN
    for y in range(58, 93):
        lx0 = 125 + max(0, 62 - y)
        for x in range(lx0, 134):
            if x in (lx0, 133) or y in (58, 92):
                px[x, y] = DARK_BRN
            elif x == 132:
                px[x, y] = WOOD_DEEP
            elif y in (68, 80):
                px[x, y] = WOOD_DK
            elif (x - lx0) % 3 == 0:
                px[x, y] = WOOD_SH
            else:
                px[x, y] = WOOD_MID


def build_clean_roof(orig_roof: Image.Image) -> Image.Image:
    """Bangun Layer Roof cel-shaded bersih 100% mengikuti siluet dan cutout asli."""
    roof = remap_image(orig_roof)
    px = roof.load()
    orig_px = orig_roof.load()

    # 1. Gambar ulang atap lumbung tengah (termasuk x=166..174 di kanan hayloft!)
    draw_mid_barn_roof(px, orig_roof)

    # 2. Gambar ulang atap pelana kiri di atas atap tengah (x=16..115, y=1..122)
    # Bersihkan sisa-sisa tepi kanan atas (x=70..95, y=1..20) & bekas palang papan tapal kuda (x=185..215, y=95..105)
    for y in range(1, 21):
        for x in range(69, 96):
            px[x, y] = (0, 0, 0, 0)
    for y in range(95, 108):
        for x in range(172, 216):
            px[x, y] = (0, 0, 0, 0)
    for y in range(88, 96):
        for x in range(202, 216):
            px[x, y] = (0, 0, 0, 0)

    # Pastikan bagian depan V-gable simetris rapi di atas poros ridge cx=65.5
    left_mask = Image.new("RGBA", orig_roof.size, (0, 0, 0, 0))
    lm_px = left_mask.load()
    for y in range(1, 123):
        for x in range(16, 116):
            y_v_bot = int(round(62.0 + abs(x - 65.5) * 1.16))
            if orig_px[x, y][3] == 0:
                if 65 <= x <= 112 and y <= y_v_bot:
                    y_top_r = int(round(2.0 + (x - 66) * 0.92))
                    if y >= y_top_r and y <= y_v_bot:
                        lm_px[x, y] = (255, 255, 255, 255)
                continue
            if x > 68:
                # Di atas y=21: sisi belakang atap pelana kiri turun miring rapi bertemu ridge tengah di y=21
                if y < 21:
                    if x > int(round(68.0 + (y - 2) * 1.15)):
                        continue
                else:
                    vx = 69.0 + (y - 21) * (46.0 / 75.0)
                    if x > vx + 2:
                        continue
            if y <= y_v_bot:
                lm_px[x, y] = (255, 255, 255, 255)

    draw_gable_tiles_on_mask(
        px,
        left_mask,
        x0=16,
        x1=115,
        y0=1,
        y1=122,
        ridge_x0=63,
        ridge_x1=68,
        ridge_y0=1,
        ridge_y1=61,
        slope=0.62,
        tile_w=8,
        tile_h=10,
        seed=1,
    )

    # Rapikan lis kayu bargeboard sepanjang V-depan atap pelana kiri (simetris tajam!)
    for x in range(19, 113):
        y_v_bot = int(round(62.0 + abs(x - 65.5) * 1.16))
        if y_v_bot > 118:
            continue
        for dy in range(0, 4):
            yy = y_v_bot - dy
            if yy >= 58 and lm_px[x, yy][3] > 0:
                if dy == 0:
                    px[x, yy] = DARK_BRN
                elif dy == 1:
                    px[x, yy] = WOOD_DEEP
                elif dy == 2:
                    px[x, yy] = WOOD_SH
                else:
                    px[x, yy] = WOOD_MID
        # Bersihkan piksel sisa di bawah lis V pada Layer Roof (x=22..110) agar Body gable tampil bersih
        for yy in range(y_v_bot + 1, 124):
            if 22 <= x <= 110:
                px[x, yy] = (0, 0, 0, 0)

    # 3. Cerobong batu cel-shaded di kiri atas
    draw_chimney(px)

    # 4. Atap saung kandang kanan (x=298..406, y=19..136)
    # Layer Roof HANYA memiliki bidang genteng terakota + balok ridge + lis V-bargeboard (TANPA kasau kolong di bawah V!).
    # Seluruh kuda-kuda & tiang saung berada bersih di Layer BayPosts agar RoofFade 32% tidak dobel!
    for y in range(95, 145):
        for x in range(295, 410):
            y_eave = int(round(96.0 + abs(x - 351.5) * 0.63))
            if y > y_eave:
                px[x, y] = (0, 0, 0, 0)

    shelter_tile_mask = Image.new("RGBA", orig_roof.size, (0, 0, 0, 0))
    sm_px = shelter_tile_mask.load()
    for y in range(19, 136):
        for x in range(298, 407):
            y_eave = int(round(96.0 + abs(x - 351.5) * 0.63))
            if y > y_eave:
                continue
            if orig_px[x, y][3] == 0:
                # Tutupi semua takik kecil sepanjang tepi bawah V-eave (x=304..398) agar lis V-bargeboard rapat 0 celah!
                if 304 <= x <= 398 and y >= 88 and y <= y_eave:
                    sm_px[x, y] = (255, 255, 255, 255)
                continue
            sm_px[x, y] = (255, 255, 255, 255)

    draw_gable_tiles_on_mask(
        px,
        shelter_tile_mask,
        x0=298,
        x1=406,
        y0=19,
        y1=136,
        ridge_x0=349,
        ridge_x1=354,
        ridge_y0=19,
        ridge_y1=94,
        slope=0.635,
        tile_w=8,
        tile_h=10,
        seed=3,
    )

    # Rapikan lis kayu bargeboard sepanjang V-depan saung kanan (simetris tajam!)
    for x in range(299, 406):
        y_eave = int(round(96.0 + abs(x - 351.5) * 0.63))
        if y_eave > 135:
            continue
        for dy in range(0, 3):
            yy = y_eave - dy
            if sm_px[x, yy][3] > 0:
                px[x, yy] = DARK_BRN if dy == 0 else (WOOD_DEEP if dy == 1 else WOOD_SH)

    return roof


def draw_oak_barrel(px, x0: int = 24, y0: int = 155) -> None:
    """Gambar tong kayu oak cel-shaded hand-crafted (18x21 px) dengan tutup elips & 2 cincin besi."""
    w, h = 18, 21
    for dy in range(h):
        y = y0 + dy
        if dy in (0, h - 1):
            inset = 3
        elif dy in (1, h - 2):
            inset = 2
        elif dy in (2, 3, h - 3):
            inset = 1
        else:
            inset = 0
        lx = x0 + inset
        rx = x0 + w - 1 - inset
        for x in range(lx, rx + 1):
            dx = x - x0
            if dy in (0, h - 1) or x in (lx, rx):
                px[x, y] = INK
            elif dy <= 4:
                # Tutup atas elips
                if dy == 4:
                    px[x, y] = DARK_BRN
                elif dy == 1:
                    px[x, y] = WOOD_HI if dx <= 12 else WOOD_LT
                elif dx in (6, 11):
                    px[x, y] = WOOD_SH
                else:
                    px[x, y] = WOOD_LT if dx <= 11 else WOOD_MID
            elif dy in (7, 8, 15, 16):
                # 2 cincin besi melengkung
                if dy in (7, 15):
                    px[x, y] = IRON_LT if (lx + 2 <= x <= rx - 3) else IRON_DK
                else:
                    px[x, y] = IRON_DK
                if dx in (4, 13) and dy in (8, 16):
                    px[x, y] = INK
            else:
                # Bilah papan vertikal melengkung dengan gradasi kiri-terang ke kanan-teduh
                if dy in (5, 9, 17):
                    # Bayangan jatuh 1px di bawah bibir & cincin besi
                    px[x, y] = WOOD_DEEP
                elif dx in (5, 9, 13):
                    px[x, y] = WOOD_DK
                elif dx <= 5:
                    px[x, y] = WOOD_LT
                elif dx <= 12:
                    px[x, y] = WOOD_MID
                else:
                    px[x, y] = WOOD_SH
                if dy == h - 2 and px[x, y] != INK:
                    px[x, y] = WOOD_DEEP


def draw_open_grain_sack(px, x0: int = 43, y0: int = 158) -> None:
    """Gambar karung goni terbuka berisi biji emas (17x20 px) — bulat empuk, bukan kotak kaku."""
    # Kontur (lx, rx) per baris dy=0..19
    profile = [
        (4, 12), (3, 13), (3, 13), (4, 12), (5, 11),  # mulut lipatan & leher terikat (dy=0..4)
        (3, 13), (2, 14), (1, 15), (1, 15), (0, 16),  # bahu & badan gembung (dy=5..9)
        (0, 16), (0, 16), (0, 16), (0, 16), (0, 16),  # perut karung (dy=10..14)
        (1, 15), (1, 15), (2, 14), (3, 13), (4, 12),  # alas bulat empuk (dy=15..19)
    ]
    for dy, (il, ir) in enumerate(profile):
        y = y0 + dy
        lx, rx = x0 + il, x0 + ir
        for x in range(lx, rx + 1):
            dx = x - x0
            if dy in (0, len(profile) - 1) or x in (lx, rx):
                px[x, y] = INK
            elif dy in (1, 2):
                # Mulut karung: bibir kain tipis kiri/kanan + gundukan biji emas di tengah
                if dx in (il + 1, ir - 1):
                    px[x, y] = PLASTER_HI if dx == il + 1 else PLASTER_SH
                elif dy == 1:
                    px[x, y] = HAY_HI if (dx % 2 == 0) else HAY_MID
                else:
                    px[x, y] = HAY_MID if dx <= 10 else HAY_SH
            elif dy == 3:
                # Lipatan kain bibir atas
                px[x, y] = PLASTER_BASE if dx <= 9 else PLASTER_SH
            elif dy == 4:
                # Tali pengikat leher karung
                px[x, y] = WOOD_SH if dx <= 9 else WOOD_DEEP
            elif dy == 5:
                # Bayangan di bawah tali pengikat
                px[x, y] = STONE_LT if dx <= 9 else STONE_MID
            else:
                # Badan karung goni bulat lembut
                if dy >= 17:
                    px[x, y] = STONE_MID
                elif dy >= 15:
                    px[x, y] = STONE_LT if dx <= 10 else STONE_MID
                elif dx <= 5:
                    px[x, y] = PLASTER_HI if (7 <= dy <= 12 and dx in (2, 3)) else PLASTER_BASE
                elif dx <= 11:
                    px[x, y] = PLASTER_BASE if dy <= 12 else PLASTER_SH
                else:
                    px[x, y] = PLASTER_SH if dy <= 11 else STONE_LT
    # 2 lipatan kain halus melengkung
    for (fx, fy) in [(48, 167), (49, 168), (50, 168), (53, 169), (54, 170)]:
        px[fx, fy] = STONE_LT
    px[54, 171] = STONE_MID


def draw_tied_sack(px, cx: int, bot_y: int, w: int = 16, h: int = 18) -> None:
    """Gambar 1 karung goni terikat rapat bergaya cel-shaded empuk (bahu melandai alami, tanpa bahu kotak)."""
    y0 = bot_y - h + 1
    # Profil lebar setengah halus (teardrop empuk: rumbai -> leher terikat -> bahu melandai -> perut bulat -> alas)
    max_half = w // 2
    for dy in range(h):
        y = y0 + dy
        if dy == 0:
            half = 2
        elif dy == 1:
            half = 3
        elif dy == 2:
            half = 3
        elif dy == 3:
            half = 2  # leher terikat tali
        elif dy == 4:
            half = min(max_half, 4)
        elif dy == 5:
            half = min(max_half, 5)
        elif dy == 6:
            half = min(max_half, max_half - 1)
        elif dy <= h - 4:
            half = max_half
        elif dy == h - 3:
            half = max_half
        elif dy == h - 2:
            half = max_half - 1
        else:
            half = max(2, max_half - 2)
        lx = cx - half
        rx = cx + half
        for x in range(lx, rx + 1):
            if dy in (0, h - 1) or x in (lx, rx):
                px[x, y] = INK
            elif dy in (1, 2):
                # Rumbai ikatan atas karung
                px[x, y] = PLASTER_HI if x < cx else PLASTER_SH
            elif dy == 3:
                # Tali pengikat leher
                px[x, y] = WOOD_DK if x <= cx else WOOD_DEEP
            elif dy == 4:
                px[x, y] = STONE_LT if x <= cx else STONE_MID
            else:
                rel_x = (x - lx) / max(1, rx - lx)
                if dy >= h - 3:
                    px[x, y] = STONE_MID if rel_x > 0.30 else STONE_LT
                elif rel_x < 0.34:
                    px[x, y] = PLASTER_HI if (6 <= dy <= h - 6 and rel_x > 0.14) else PLASTER_BASE
                elif rel_x < 0.72:
                    px[x, y] = PLASTER_BASE if dy <= h - 6 else PLASTER_SH
                else:
                    px[x, y] = PLASTER_SH if dy <= h - 7 else STONE_LT
    # Lipatan kain melengkung alami
    px[cx - 2, bot_y - 6] = STONE_LT
    px[cx - 1, bot_y - 5] = STONE_LT
    px[cx + 2, bot_y - 6] = STONE_MID
    px[cx + 3, bot_y - 5] = STONE_MID


def draw_hay_bale(px, x0: int, y0: int, w: int = 31, h: int = 23) -> None:
    """Gambar 1 bal jerami ikat cel-shaded hand-crafted (bebas pola papan catur/polka-dot)."""
    side_split = w - 8
    rope_xs = [x0 + 7, x0 + side_split - 6]
    top_h = 7

    for dy in range(h):
        y = y0 + dy
        inset_l = 2 if dy in (0, h - 1) else (1 if dy in (1, h - 2) else 0)
        inset_r = 2 if dy in (0, h - 1) else (1 if dy in (1, h - 2) else 0)
        lx = x0 + inset_l
        rx = x0 + w - 1 - inset_r
        for x in range(lx, rx + 1):
            dx = x - x0
            # Cekungan kecil 1px di atas tepat di garis tali pengikat
            if dy == 0 and x in rope_xs:
                continue
            if (dy == 1 and x in rope_xs) or dy in (0, h - 1) or x in (lx, rx):
                px[x, y] = INK
                continue

            # Garis tali pengikat melingkar (atas -> depan)
            if x in rope_xs and 2 <= dy <= h - 2:
                px[x, y] = WOOD_DK if dy <= top_h else WOOD_DEEP
                continue
            if (x - 1) in rope_xs and 2 <= dy <= h - 2:
                px[x, y] = HAY_SH if dy <= top_h else WOOD_MID
                continue

            # Sisi kanan bal (berbayang hangat, lapisan bundel jerami lembut tanpa checkerboard)
            if dx >= side_split:
                if dx == side_split and dy >= top_h:
                    px[x, y] = WOOD_MID
                elif dy < top_h:
                    px[x, y] = HAY_MID if dy <= 4 else HAY_SH
                elif dy >= h - 3:
                    px[x, y] = WOOD_SH
                elif dy >= h - 6:
                    px[x, y] = WOOD_MID
                else:
                    # Bundel melingkar bersih pada ujung bal
                    px[x, y] = HAY_SH
                continue

            # Bidang atas terkena cahaya matahari (bersih cel-shaded)
            if dy < top_h:
                if dy == top_h - 1:
                    px[x, y] = HAY_HI
                else:
                    px[x, y] = HAY_HI
            # Bidang depan utama (blok cel-shaded rapi)
            else:
                if dy <= top_h + 2:
                    px[x, y] = HAY_MID
                elif dy >= h - 3:
                    px[x, y] = WOOD_MID if dy == h - 2 else HAY_SH
                elif dy >= h - 6:
                    px[x, y] = HAY_SH
                else:
                    px[x, y] = HAY_MID

    # Guratan jerami halus asimetris buatan tangan (bukan modulo berulang)
    # Bidang atas
    for (sx, sy) in [(x0 + 3, y0 + 2), (x0 + 4, y0 + 2), (x0 + 11, y0 + 3), (x0 + 12, y0 + 3), (x0 + 13, y0 + 3), (x0 + 19, y0 + 2), (x0 + 20, y0 + 2)]:
        if sx < x0 + side_split - 1 and sx not in rope_xs and (sx - 1) not in rope_xs:
            px[sx, sy] = HAY_MID
    # Bidang depan (garis helai lembut)
    for (sx, sy, sc) in [
        (x0 + 2, y0 + 9, HAY_HI), (x0 + 3, y0 + 9, HAY_HI),
        (x0 + 9, y0 + 9, HAY_HI), (x0 + 10, y0 + 9, HAY_HI), (x0 + 11, y0 + 9, HAY_HI),
        (x0 + 18, y0 + 9, HAY_HI), (x0 + 19, y0 + 9, HAY_HI),
        (x0 + 3, y0 + 13, HAY_SH), (x0 + 4, y0 + 13, HAY_SH),
        (x0 + 10, y0 + 12, HAY_SH), (x0 + 11, y0 + 12, HAY_SH), (x0 + 12, y0 + 12, HAY_SH),
        (x0 + 12, y0 + 15, HAY_SH), (x0 + 13, y0 + 15, HAY_SH),
        (x0 + 19, y0 + 14, HAY_SH), (x0 + 20, y0 + 14, HAY_SH),
        # Guratan bundel di ujung kanan
        (x0 + side_split + 2, y0 + 10, WOOD_MID), (x0 + side_split + 3, y0 + 10, WOOD_MID),
        (x0 + side_split + 4, y0 + 11, WOOD_MID),
        (x0 + side_split + 2, y0 + 14, WOOD_MID), (x0 + side_split + 3, y0 + 14, WOOD_MID),
        (x0 + side_split + 4, y0 + 13, HAY_MID), (x0 + side_split + 5, y0 + 13, HAY_MID),
    ]:
        if x0 + 1 <= sx <= x0 + w - 2 and sx not in rope_xs and (sx - 1) not in rope_xs:
            px[sx, sy] = sc

    # 3 helai jerami kecil disengaja di tepi
    for (wx, wy, wc) in [
        (x0 - 1, y0 + 10, HAY_MID), (x0 - 1, y0 + 15, HAY_SH),
        (x0 + w, y0 + 9, HAY_SH), (x0 + w, y0 + 14, WOOD_MID),
    ]:
        px[wx, wy] = wc


def draw_hay_clump_mound(
    px,
    cx: int,
    bot_y: int,
    rx: int,
    ry: int,
    clip_box: tuple[int, int, int, int],
    seed: int = 0,
) -> None:
    """Gambar gundukan jerami cel-shaded empuk organik (tanpa pola sisir/chevron matematis)."""
    x_min, y_min, x_max, y_max = clip_box
    # 5 rumpun jerami bertumpuk (atas-kiri lebih terang, kanan-bawah lebih teduh)
    sub_lobes = [
        (cx - int(rx * 0.45), bot_y - int(ry * 0.34), int(rx * 0.56), int(ry * 0.48), 0),
        (cx + int(rx * 0.44), bot_y - int(ry * 0.36), int(rx * 0.56), int(ry * 0.50), 1),
        (cx, bot_y - int(ry * 0.50), int(rx * 0.72), int(ry * 0.58), 2),
        (cx - int(rx * 0.20), bot_y - int(ry * 0.66), int(rx * 0.48), int(ry * 0.40), 3),
        (cx + int(rx * 0.22), bot_y - int(ry * 0.60), int(rx * 0.44), int(ry * 0.38), 4),
    ]

    mask: set[tuple[int, int]] = set()
    for y in range(max(y_min, bot_y - ry - 2), min(y_max, bot_y) + 1):
        for x in range(max(x_min, cx - rx - 1), min(x_max, cx + rx + 1) + 1):
            inside = False
            for (lx, ly, lrx, lry, _) in sub_lobes:
                dx = (x - lx) / max(1.0, float(lrx))
                dy = (y - ly) / max(1.0, float(lry))
                if dx * dx + dy * dy <= 1.0:
                    inside = True
                    break
            if not inside and abs(x - cx) <= rx - 2 and y >= bot_y - ry // 2:
                inside = True
            if inside:
                mask.add((x, y))

    # Warnai dengan blok cel-shaded bersih 3 tingkat + 1 bayangan lipatan (seperti kanopi daun & bunga desa)
    for (x, y) in mask:
        is_bot = (x, y + 1) not in mask
        is_edge = any((x + dx, y + dy) not in mask for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
        if is_bot:
            px[x, y] = INK
            continue
        if is_edge:
            px[x, y] = WOOD_MID if (x > cx + rx // 4 or y >= bot_y - 5) else HAY_SH
            continue

        # Hitung kedalaman relatif dari puncak dan pencahayaan kiri-atas
        ny = (y - (bot_y - ry)) / max(1.0, float(ry))
        nx = (x - cx) / max(1.0, float(rx))
        light = ny * 0.85 + nx * 0.28

        # Cek apakah berada di bagian atas salah satu rumpun depan (untuk memberi kesan berlapis)
        in_front_crown = False
        in_front_shadow = False
        for (lx, ly, lrx, lry, lid) in sub_lobes[:2]:
            dx = (x - lx) / max(1.0, float(lrx))
            dy = (y - ly) / max(1.0, float(lry))
            d2 = dx * dx + dy * dy
            if 0.65 <= d2 <= 0.98 and dy < -0.15:
                in_front_crown = True
            elif 0.68 <= d2 <= 0.98 and dy > 0.35:
                in_front_shadow = True

        if y >= bot_y - 2:
            px[x, y] = WOOD_MID
        elif light < 0.36 or (in_front_crown and light < 0.62):
            px[x, y] = HAY_HI
        elif light < 0.72 and not in_front_shadow:
            px[x, y] = HAY_MID
        elif light < 0.92:
            px[x, y] = HAY_SH
        else:
            px[x, y] = WOOD_MID

    # Tambahkan beberapa guratan jerami pendek organik (3-4px miring lembut) tanpa pola kaku
    tuft_offsets = [
        (-0.55, 0.55, HAY_HI), (-0.30, 0.30, HAY_MID), (0.05, 0.42, HAY_HI),
        (0.32, 0.35, HAY_SH), (-0.42, 0.75, HAY_SH), (0.18, 0.68, HAY_SH),
        (0.48, 0.65, WOOD_MID), (-0.12, 0.80, WOOD_MID),
    ]
    for idx, (ox, oy, col) in enumerate(tuft_offsets):
        tx = cx + int(round(ox * rx))
        ty = bot_y - ry + int(round(oy * ry))
        sign = -1 if ox < 0 else 1
        for k in range(3):
            xx = tx + sign * k
            yy = ty + k
            if (xx, yy) in mask and yy < bot_y - 2:
                px[xx, yy] = col


def draw_feed_trough(px, x0: int = 342, y0: int = 160) -> None:
    """Gambar palung pakan kayu berisi biji/jerami cel-shaded hand-crafted (40x25 px)."""
    # Bersihkan area lama palung (x=340..384, y=158..186)
    for y in range(158, 187):
        for x in range(340, 385):
            px[x, y] = (0, 0, 0, 0)

    w = 39  # x0..x0+38 = 342..380
    # 1. Bak atas trapesium perspektif 3/4 (y=160..171)
    # Bibir belakang y=160..162 (x=345..377), bibir depan y=170..172 (x=342..380)
    for y in range(160, 173):
        t = (y - 160) / 12.0
        lx = int(round(345 - t * 3))
        rx = int(round(377 + t * 3))
        for x in range(lx, rx + 1):
            if y == 160 or x in (lx, rx):
                px[x, y] = INK
            elif y == 161:
                # Bibir kayu atas belakang
                px[x, y] = WOOD_LT if x <= 372 else WOOD_MID
            elif y == 162:
                px[x, y] = DARK_BRN if (lx + 2 <= x <= rx - 2) else WOOD_MID
            elif y <= 169:
                # Sisi bibir kiri/kanan (tebal 2px) + isian pakan emas di dalam
                if x in (lx + 1, lx + 2):
                    px[x, y] = WOOD_LT if x == lx + 1 else DARK_BRN
                elif x in (rx - 1, rx - 2):
                    px[x, y] = WOOD_SH if x == rx - 1 else DARK_BRN
                else:
                    # Isian pakan jerami/gandum rapi di dalam palung
                    if y == 163:
                        px[x, y] = HAY_SH
                    elif y in (164, 165):
                        px[x, y] = HAY_MID if (x + y) % 4 == 0 else HAY_HI
                    elif y <= 168:
                        px[x, y] = HAY_HI if ((x + y) % 5 in (1, 2) and x <= 368) else HAY_MID
                    else:
                        px[x, y] = HAY_SH
            elif y == 170:
                px[x, y] = DARK_BRN if (lx + 1 <= x <= rx - 1) else INK
            elif y == 171:
                # Bibir kayu depan atas
                px[x, y] = WOOD_HI if x <= 374 else WOOD_LT
            else:
                px[x, y] = WOOD_MID

    # 2. Dinding depan kayu palung (x=342..380, y=173..180) — 2 papan horizontal rapi
    for y in range(173, 181):
        inset = 1 if y >= 179 else 0
        lx, rx = 342 + inset, 380 - inset
        for x in range(lx, rx + 1):
            if y == 180 or x in (lx, rx):
                px[x, y] = INK
            elif y == 173:
                px[x, y] = WOOD_DEEP  # bayangan bawah bibir depan
            elif y == 176:
                px[x, y] = WOOD_DK  # garis sela antar 2 papan
            elif y == 177:
                px[x, y] = WOOD_LT if x <= 372 else WOOD_MID
            elif y == 179:
                px[x, y] = WOOD_SH
            else:
                px[x, y] = WOOD_MID if x <= 373 else WOOD_SH
    # Paku/pasak sudut papan depan
    for (px_x, px_y) in [(346, 174), (346, 178), (376, 174), (376, 178)]:
        px[px_x, px_y] = WOOD_DEEP

    # 3. Sepasang kaki kayu kokoh simetris (x=346..352 & x=370..376, y=181..184)
    for (fx0, fx1) in [(346, 352), (370, 376)]:
        for y in range(181, 185):
            for x in range(fx0, fx1 + 1):
                if y == 184 or x in (fx0, fx1):
                    px[x, y] = INK
                elif y == 181:
                    px[x, y] = WOOD_DEEP
                elif x <= fx0 + 2:
                    px[x, y] = WOOD_MID
                else:
                    px[x, y] = WOOD_SH


def draw_shelter_stone_base(px, x0: int = 303, y0: int = 161) -> None:
    """Gambar alas batu tiang saung (14x19 px) bergaya batu desa bersih — bisa dipakai kiri & kanan."""
    x1 = x0 + 13
    y1 = y0 + 18
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if y in (y0, y1) or x in (x0, x1):
                px[x, y] = INK
            elif y == y0 + 1:
                px[x, y] = PLASTER_BASE if x <= x1 - 3 else PLASTER_SH
            elif y <= y0 + 4:
                if y == y0 + 4:
                    px[x, y] = INK
                else:
                    px[x, y] = PLASTER_SH if x <= x1 - 4 else STONE_LT
            else:
                px[x, y] = STONE_LT
    draw_stone_wall(px, x0 + 1, y0 + 5, x1 - 1, y1 - 1, row_h=6, mortar=INK, seed=7 if x0 < 350 else 11)
    for x in range(x0, x1 + 1):
        px[x, y1] = INK
    for y in range(y0, y1 + 1):
        px[x0, y] = INK
        px[x1, y] = INK
    # Pangkal tiang kayu masuk rapi di tengah atas batu
    px_l = x0 + 3
    for y in range(y0, y0 + 4):
        px[px_l, y] = DARK_BRN
        px[px_l + 1, y] = WOOD_LT
        px[px_l + 2, y] = WOOD_MID
        px[px_l + 3, y] = WOOD_MID
        px[px_l + 4, y] = WOOD_SH
        px[px_l + 5, y] = WOOD_DEEP
        px[px_l + 6, y] = DARK_BRN
    for x in range(px_l, px_l + 7):
        px[x, y0 + 4] = INK


def draw_shelter_front_frame(px) -> None:
    """Gambar ulang rangka kuda-kuda depan saung kandang utuh & simetris pada Layer BayPosts (y=180):
    - Segitiga gelap kolong atap + kasau miring V kiri/kanan + tiang raja tengah + 2 sokong diagonal atas
    - Balok palang horizontal + 2 sokong sudut bawah
    - Kedua tiang vertikal kiri (x=306..312) & kanan (x=390..396) utuh hingga kedua alas batu (y=161..179).
    """
    # Bersihkan area struktur saung lama pada BayPosts (x=302..405, y=95..180)
    for y in range(95, 181):
        for x in range(302, 406):
            px[x, y] = (0, 0, 0, 0)

    # 1. Kolong segitiga gelap di dalam kuda-kuda (di bawah V-eave y=96 + |x-351.5|*0.63 sampai balok y=126)
    for y in range(96, 128):
        for x in range(306, 397):
            y_v = int(round(96.0 + abs(x - 351.5) * 0.63))
            if y < y_v:
                continue
            if y <= y_v + 2:
                # Kasau bawah V-eave
                px[x, y] = DARK_BRN if y == y_v else WOOD_DEEP
            else:
                px[x, y] = DARK_BRN if y <= y_v + 5 else WOOD_DEEP

    # 2. Tiang raja vertikal tengah di segitiga gable (x=348..354, y=99..122)
    for y in range(99, 123):
        px[348, y] = DARK_BRN
        px[349, y] = WOOD_LT
        px[350, y] = WOOD_MID
        px[351, y] = WOOD_MID
        px[352, y] = WOOD_SH
        px[353, y] = WOOD_DEEP
        px[354, y] = DARK_BRN

    # 3. Sepasang sokong diagonal di dalam segitiga gable (simetris kiri & kanan)
    for step in range(18):
        # Kiri: dari (348, 121) naik ke kiri atas menuju (330, 108)
        lx = 347 - step
        ly = 121 - int(round(step * 0.72))
        y_v_l = int(round(96.0 + abs(lx - 351.5) * 0.63))
        if ly > y_v_l + 1:
            for dy in range(-2, 3):
                yy = ly + dy
                if y_v_l + 1 <= yy <= 122:
                    px[lx, yy] = DARK_BRN if dy in (-2, 2) else (WOOD_LT if dy == -1 else (WOOD_MID if dy == 0 else WOOD_SH))
        # Kanan: dari (355, 121) naik ke kanan atas menuju (373, 108)
        rx = 355 + step
        ry = 121 - int(round(step * 0.72))
        y_v_r = int(round(96.0 + abs(rx - 351.5) * 0.63))
        if ry > y_v_r + 1:
            for dy in range(-2, 3):
                yy = ry + dy
                if y_v_r + 1 <= yy <= 122:
                    px[rx, yy] = DARK_BRN if dy in (-2, 2) else (WOOD_LT if dy == -1 else (WOOD_MID if dy == 0 else WOOD_SH))

    # 4. Balok palang horizontal utama saung (x=306..396, y=122..128)
    for y in range(122, 129):
        for x in range(306, 397):
            if y in (122, 128) or x in (306, 396):
                px[x, y] = DARK_BRN
            elif y == 123:
                px[x, y] = WOOD_LT
            elif y <= 125:
                px[x, y] = WOOD_MID
            elif y == 126:
                px[x, y] = WOOD_SH
            else:
                px[x, y] = WOOD_DEEP

    # 5. Sepasang sokong sudut diagonal di bawah balok horizontal (kiri & kanan, 14px)
    for step in range(15):
        # Kiri: dari (312, 142) naik ke kanan menuju (326, 128)
        lx = 312 + step
        ly = 142 - step
        for dy in range(-1, 3):
            yy = ly + dy
            if 128 <= yy <= 145:
                px[lx, yy] = DARK_BRN if dy in (-1, 2) else (WOOD_MID if dy == 0 else WOOD_SH)
        # Kanan: dari (390, 142) naik ke kiri menuju (376, 128)
        rx = 390 - step
        ry = 142 - step
        for dy in range(-1, 3):
            yy = ry + dy
            if 128 <= yy <= 145:
                px[rx, yy] = DARK_BRN if dy in (-1, 2) else (WOOD_MID if dy == 0 else WOOD_SH)

    # 6. Kedua tiang vertikal utama depan saung: KIRI (x=306..312) & KANAN (x=390..396), y=126..165
    for px_l in (306, 390):
        for y in range(126, 165):
            px[px_l, y] = DARK_BRN
            px[px_l + 1, y] = WOOD_LT
            px[px_l + 2, y] = WOOD_MID
            px[px_l + 3, y] = WOOD_MID
            px[px_l + 4, y] = WOOD_SH
            px[px_l + 5, y] = WOOD_DEEP
            px[px_l + 6, y] = DARK_BRN

    # 7. Kedua alas batu simetris (kiri x=303..316, kanan x=387..400, y=161..179)
    draw_shelter_stone_base(px, x0=303, y0=161)
    draw_shelter_stone_base(px, x0=387, y0=161)


def build_clean_body(orig_body: Image.Image) -> Image.Image:
    """Bangun Layer Body cel-shaded bersih selaras HouseCottage & HouseArka."""
    body = remap_image(orig_body)
    px = body.load()

    # ------------------------------------------------------------------
    # 1. Bersihkan potongan genteng ekstra di kanan hayloft (x=166..175, y=63..95)
    #    karena kini sudah rapi tergambar utuh di Layer Roof!
    # ------------------------------------------------------------------
    for y in range(62, 96):
        for x in range(166, 176):
            px[x, y] = (0, 0, 0, 0)

    # ------------------------------------------------------------------
    # 2. Sayap Kiri Cottage: Dinding plester krem + rangka kayu + kisi gable
    # ------------------------------------------------------------------
    # Dinding plester bawah kiri (x=31..102, y=114..153)
    fill_rect(px, 31, 114, 102, 153, PLASTER_BASE)
    # Bayangan lembut bawah balok atas (y=114..116) & dekat tiang tepi (x=31..32, x=101..102)
    fill_rect(px, 31, 114, 102, 116, PLASTER_SH)
    for y in range(114, 154):
        px[31, y] = PLASTER_SH
        px[102, y] = PLASTER_SH
    # Aksen batu plester halus seperti HouseCottage
    for (ax, ay) in [(36, 122), (37, 122), (38, 122), (91, 135), (92, 135), (93, 135), (94, 146), (95, 146)]:
        px[ax, ay] = PLASTER_HI
    for (ax, ay) in [(37, 123), (38, 123), (92, 136), (93, 136)]:
        px[ax, ay] = PLASTER_SH

    # Balok horizontal di atas dinding plester (x=25..107, y=108..113)
    fill_rect(px, 25, 108, 107, 113, WOOD_SH)
    for x in range(25, 108):
        px[x, 108] = DARK_BRN
        px[x, 109] = WOOD_MID
        px[x, 112] = WOOD_DEEP
        px[x, 113] = DARK_BRN

    # Tiang vertikal kiri (x=25..30, y=113..154) & kanan (x=103..107, y=113..165)
    for y in range(113, 155):
        px[25, y] = DARK_BRN
        px[26, y] = WOOD_LT
        px[27, y] = WOOD_MID
        px[28, y] = WOOD_SH
        px[29, y] = WOOD_DEEP
        px[30, y] = DARK_BRN
    for y in range(113, 166):
        px[103, y] = DARK_BRN
        px[104, y] = WOOD_LT
        px[105, y] = WOOD_MID
        px[106, y] = WOOD_SH
        px[107, y] = DARK_BRN

    # Rapikan segitiga gable atas kiri (y=60..107, x=26..106) — tumpang-tindih 2px di balik Roof agar 0 celah!
    for y in range(56, 108):
        for x in range(24, 114):
            y_v_overlap = int(round(60.0 + abs(x - 65.5) * 1.16))
            y_v_inner = int(round(63.0 + abs(x - 65.5) * 1.16))
            if y < y_v_overlap:
                px[x, y] = (0, 0, 0, 0)
            elif y <= 107 and 28 <= x <= 103:
                if y <= y_v_inner + 1:
                    px[x, y] = DARK_BRN
                elif y <= y_v_inner + 3:
                    px[x, y] = PLASTER_SH
                else:
                    px[x, y] = PLASTER_BASE

    # Kisi-kisi loteng & rangka kayu simetris di dalam segitiga gable (cx=65.5, y=73..107)
    # 1) Rangka vertikal tengah (x=64..67, y=67..107)
    for y in range(67, 108):
        px[64, y] = DARK_BRN
        px[65, y] = WOOD_MID
        px[66, y] = WOOD_SH
        px[67, y] = DARK_BRN
    # 2) Kotak kisi-kisi kiri (x=47..63, y=85..107) & kanan (x=68..84, y=85..107)
    for (lx0, lx1) in [(48, 63), (68, 83)]:
        fill_rect(px, lx0, 86, lx1, 107, WOOD_DEEP)
        draw_rect_outline(px, lx0, 86, lx1, 107, DARK_BRN)
        # Bingkai kayu dalam
        for y in range(87, 107):
            px[lx0 + 1, y] = WOOD_SH
            px[lx1 - 1, y] = WOOD_SH
        for x in range(lx0 + 1, lx1):
            px[x, 87] = WOOD_MID
        # Pola kisi diagonal rapi (diamond lattice)
        for y in range(88, 107):
            for x in range(lx0 + 2, lx1 - 1):
                u = (x - lx0) + (y - 88)
                v = (x - lx0) - (y - 88)
                if (u % 7 in (0, 1)) or (v % 7 in (0, 1)):
                    px[x, y] = WOOD_MID if (u % 7 == 0 or v % 7 == 0) else WOOD_SH
                else:
                    px[x, y] = DARK_BRN if (y <= 90) else WOOD_DEEP
    # Balok atas kisi horizontal (x=46..85, y=84..86)
    for x in range(46, 86):
        y_v_inner = int(round(63.0 + abs(x - 65.5) * 1.16))
        if 84 >= y_v_inner:
            px[x, 84] = DARK_BRN
            px[x, 85] = WOOD_MID
            px[x, 86] = DARK_BRN

    # Jendela kiri (x=52..78, y=124..152) + daun jendela kiri/kanan + kotak bunga
    # Kusen luar & lintel atas (x=51..79, y=124..128)
    fill_rect(px, 51, 124, 79, 128, WOOD_MID)
    draw_rect_outline(px, 51, 124, 79, 128, DARK_BRN)
    for x in range(52, 79):
        px[x, 125] = WOOD_LT
        px[x, 127] = WOOD_SH

    # Bingkai jendela utama (x=53..77, y=129..147)
    fill_rect(px, 53, 129, 77, 147, DARK_BRN)
    fill_rect(px, 54, 130, 76, 146, WOOD_SH)
    # 4 panel kaca biru standar desa (2x2)
    draw_blue_glass_pane(px, 56, 131, 63, 137)
    draw_blue_glass_pane(px, 67, 131, 74, 137)
    draw_blue_glass_pane(px, 56, 140, 63, 145)
    draw_blue_glass_pane(px, 67, 140, 74, 145)
    # Palang tengah jendela
    fill_rect(px, 64, 130, 66, 146, WOOD_MID)
    for y in range(130, 147):
        px[64, y] = DARK_BRN
        px[66, y] = DARK_BRN
    fill_rect(px, 55, 138, 75, 139, WOOD_MID)
    for x in range(55, 76):
        px[x, 138] = DARK_BRN
        px[x, 139] = WOOD_SH

    # Daun jendela simetris kiri (x=42..52, y=128..149) & kanan (x=78..88, y=128..149)
    for (sx0, sx1, is_left) in [(42, 52, True), (78, 88, False)]:
        # Bayangan jatuh 1px di dinding
        for y in range(129, 151):
            sh_x = sx0 - 1 if is_left else sx1 + 1
            px[sh_x, y] = PLASTER_SH
        fill_rect(px, sx0, 128, sx1, 149, WOOD_MID)
        draw_rect_outline(px, sx0, 128, sx1, 149, DARK_BRN)
        for y in range(129, 149):
            px[sx0 + 1, y] = WOOD_LT
            px[sx1 - 1, y] = WOOD_SH
            # Celah vertikal tengah daun jendela
            px[(sx0 + sx1) // 2, y] = WOOD_DK
        # Papan silang horizontal
        for hy in (133, 144):
            for x in range(sx0 + 1, sx1):
                px[x, hy] = WOOD_SH
        # Engsel besi kecil
        hinge_x0 = sx1 - 3 if is_left else sx0 + 1
        for hy in (132, 143):
            fill_rect(px, hinge_x0, hy, hinge_x0 + 2, hy + 1, IRON_DK)
            px[hinge_x0 + 1, hy] = IRON_LT

    # Kotak bunga & bunga mekar (x=51..79, y=145..154)
    # Daun hijau & kelopak di atas kotak (y=143..149)
    leaf_pts = [
        (53, 145), (54, 144), (55, 144), (56, 145), (57, 145), (58, 144), (59, 144), (60, 145),
        (61, 145), (62, 144), (63, 144), (64, 144), (65, 145), (66, 144), (67, 144), (68, 145),
        (69, 144), (70, 144), (71, 145), (72, 144), (73, 144), (74, 145), (75, 145), (76, 145),
    ]
    for y in range(145, 150):
        for x in range(52, 79):
            px[x, y] = LEAF_DK if (x + y) % 3 == 0 else LEAF_LT
    for (lx, ly) in leaf_pts:
        px[lx, ly] = LEAF_LT
        px[lx, ly - 1] = INK if (lx % 2 == 0) else LEAF_DK
    # Kelopak bunga cerah (putih, merah muda, kuning)
    for (fx, fy, fc) in [
        (55, 146, PETAL_PK), (56, 146, PLASTER_HI),
        (60, 145, HAY_HI), (61, 146, HAY_MID),
        (65, 146, PLASTER_HI), (66, 145, PETAL_PK),
        (70, 146, HAY_HI), (74, 146, PLASTER_HI), (75, 145, PETAL_PK),
    ]:
        px[fx, fy] = fc
    # Bak kayu kotak bunga (x=52..78, y=149..154)
    fill_rect(px, 52, 149, 78, 154, WOOD_MID)
    draw_rect_outline(px, 52, 149, 78, 154, DARK_BRN)
    for x in range(53, 78):
        px[x, 150] = WOOD_LT
        px[x, 153] = WOOD_DEEP

    # Fondasi batu sayap kiri lengkap (x=25..106, y=154..165) — kini utuh di belakang tong & karung (yang dipindah ke BayPosts y=180!)
    draw_stone_wall(px, 26, 155, 105, 164, row_h=5, mortar=INK, seed=1)
    for x in range(25, 107):
        px[x, 154] = INK
        px[x, 165] = INK
    for y in range(154, 166):
        px[25, y] = INK
        px[106, y] = INK

    # Hapus tong & karung lama dari Body (dipindah ke BayPosts y=180 agar Y-sort akurat di kakinya!)
    # Hapus juga potongan stub pagar barat (x=10..18, y=144..165) karena pagar barat kini utuh di FrontRailing!
    for y in range(166, 182):
        for x in range(20, 62):
            px[x, y] = (0, 0, 0, 0)
    for y in range(140, 168):
        for x in range(9, 19):
            px[x, y] = (0, 0, 0, 0)

    # Potong rapi pagar tengah (x=243..252) & pagar timur (x=413..422) pada Body tepat di y=46..157
    # agar 0 tumpang-tindih ganda dengan NorthFence (y<=45), BayPosts (y=158..179), dan FrontRailing (y>=158)!
    for y in range(0, 46):
        for x in range(240, 425):
            px[x, y] = (0, 0, 0, 0)
    for y in range(158, 182):
        for x in range(240, 255):
            px[x, y] = (0, 0, 0, 0)
        for x in range(412, 425):
            px[x, y] = (0, 0, 0, 0)

    # ------------------------------------------------------------------
    # 3. Sayap Lumbung Tengah: Plester atas, Pintu Ganda, Batu Samping, Hayloft, Papan Tapal Kuda
    # ------------------------------------------------------------------
    # Dinding plester atas di atas pintu & batu (x=114..186, y=97..114)
    fill_rect(px, 114, 97, 186, 114, PLASTER_BASE)
    fill_rect(px, 114, 97, 186, 99, PLASTER_SH)
    # Balok horizontal bawah atap hayloft (y=93..96)
    fill_rect(px, 114, 93, 188, 96, WOOD_SH)
    for x in range(114, 189):
        px[x, 93] = DARK_BRN
        px[x, 94] = WOOD_MID
        px[x, 96] = DARK_BRN

    # Tiang kanan lumbung (x=186..191, y=95..153)
    for y in range(95, 154):
        px[186, y] = DARK_BRN
        px[187, y] = WOOD_LT
        px[188, y] = WOOD_MID
        px[189, y] = WOOD_SH
        px[190, y] = WOOD_DEEP
        px[191, y] = DARK_BRN

    # Dinding batu bawah kiri pintu (x=108..122, y=115..152) & kanan pintu (x=171..185, y=115..152)
    draw_stone_wall(px, 108, 115, 122, 152, row_h=6, mortar=INK, seed=2)
    draw_stone_wall(px, 171, 115, 185, 152, row_h=6, mortar=INK, seed=4)
    # Lis kayu dado di atas tembok batu kanan (y=112..115)
    fill_rect(px, 171, 112, 185, 115, WOOD_SH)
    for x in range(171, 186):
        px[x, 112] = DARK_BRN
        px[x, 113] = WOOD_MID
        px[x, 115] = DARK_BRN
    # Garis batas bawah & samping tembok batu
    for x in range(108, 123):
        px[x, 152] = INK
    for x in range(171, 186):
        px[x, 152] = INK

    # Pintu Lumbung Ganda (x=122..171, y=101..153) — standar detail HouseCottage & HouseArka
    # Lintel tebal atas (x=121..172, y=101..106)
    fill_rect(px, 121, 101, 172, 106, WOOD_MID)
    draw_rect_outline(px, 121, 101, 172, 106, DARK_BRN)
    for x in range(122, 172):
        px[x, 102] = WOOD_LT
        px[x, 105] = WOOD_DEEP
    # Kusen vertikal kiri (x=123..126) & kanan (x=167..170)
    for y in range(106, 154):
        for (kx0, kx1) in [(123, 126), (167, 170)]:
            px[kx0, y] = DARK_BRN
            px[kx0 + 1, y] = WOOD_LT
            px[kx0 + 2, y] = WOOD_SH
            px[kx1, y] = DARK_BRN
    # Daun pintu kiri (x=127..146, y=107..152) & kanan (x=147..166, y=107..152)
    fill_rect(px, 127, 107, 166, 152, WOOD_MID)
    # Bayangan bawah lintel
    fill_rect(px, 127, 107, 166, 108, WOOD_DEEP)
    # Garis bawah pintu
    for x in range(127, 167):
        px[x, 152] = DARK_BRN
        px[x, 151] = WOOD_DK
    # Bilah papan vertikal (lebar 6-7px) + sela rapi + pasak kayu
    seam_xs = [133, 140, 146, 147, 153, 160]
    for y in range(107, 152):
        for sx in seam_xs:
            if sx in (146, 147):
                px[sx, y] = DARK_BRN if sx == 146 else WOOD_DEEP
            else:
                px[sx, y] = WOOD_DK
                if sx + 1 <= 165 and sx + 1 not in seam_xs:
                    px[sx + 1, y] = WOOD_LT
    # Pasak kayu kecil atas-bawah di setiap papan
    for peg_x in (130, 136, 143, 150, 156, 163):
        px[peg_x, 111] = WOOD_DEEP
        px[peg_x, 148] = WOOD_DEEP
    # 4 engsel besi tempa tajam (#4a4648/#6e686a + bayangan kontak #5d2214)
    for hy in (117, 141):
        # Engsel kiri (x=124..136)
        fill_rect(px, 124, hy, 136, hy + 2, IRON_DK)
        fill_rect(px, 125, hy, 135, hy, IRON_LT)
        for hx in range(124, 137):
            px[hx, hy + 3] = WOOD_DEEP
        px[128, hy + 1] = INK
        px[134, hy + 1] = INK
        # Engsel kanan (x=157..169)
        fill_rect(px, 157, hy, 169, hy + 2, IRON_DK)
        fill_rect(px, 158, hy, 168, hy, IRON_LT)
        for hx in range(157, 170):
            px[hx, hy + 3] = WOOD_DEEP
        px[159, hy + 1] = INK
        px[165, hy + 1] = INK
    # 2 cincin pegangan besi berlubang bersih di tengah (x=140..145 & x=148..153, y=128..134)
    for rx0 in (140, 148):
        draw_rect_outline(px, rx0, 128, rx0 + 4, 133, INK)
        draw_rect_outline(px, rx0 + 1, 129, rx0 + 3, 132, IRON_LT)
        px[rx0 + 2, 130] = WOOD_DEEP
        px[rx0 + 2, 131] = WOOD_MID
        for bx in range(rx0, rx0 + 5):
            px[bx, 134] = WOOD_DEEP

    # Ambang batu di bawah pintu ganda (x=123..170, y=153..156)
    draw_stone_wall(px, 124, 153, 169, 155, row_h=4, mortar=INK, seed=5)
    draw_rect_outline(px, 123, 153, 170, 156, INK)

    # Hayloft jerami & ruang gelap loteng (x=133..165, y=57..93) — gambar ulang bersih bebas noise AI!
    fill_rect(px, 133, 57, 165, 92, WOOD_DEEP)
    # Papan latar gelap di dalam loteng + bayangan atas bawah kanopi
    for y in range(57, 92):
        for x in range(133, 166):
            if y <= 63 or x in (133, 165):
                px[x, y] = DARK_BRN
            elif (x - 133) % 6 == 0:
                px[x, y] = DARK_BRN
            elif y >= 68 and (x - 133) % 6 == 1:
                px[x, y] = WOOD_DK
    # Ambang kayu bawah hayloft (y=91..92)
    fill_rect(px, 133, 91, 165, 92, WOOD_SH)
    for x in range(133, 166):
        px[x, 91] = DARK_BRN
    # Gundukan jerami emas bersih melimpah di ambang hayloft
    draw_hay_clump_mound(px, cx=149, bot_y=92, rx=14, ry=19, clip_box=(134, 68, 164, 93), seed=2)
    # 4 helai jerami menggantung rapi melewati ambang bawah (y=93..95)
    for (hx, hy, hc) in [
        (142, 93, HAY_MID), (143, 93, HAY_HI), (143, 94, HAY_SH),
        (148, 93, HAY_HI), (149, 93, HAY_MID), (149, 94, HAY_HI), (149, 95, HAY_SH),
        (155, 93, HAY_MID), (156, 93, HAY_SH), (155, 94, HAY_SH),
    ]:
        px[hx, hy] = hc

    # Rapikan papan tapal kuda (x=191..210, y=97..119) — gambar ulang tajam!
    for y in range(96, 120):
        for x in range(192, 212):
            px[x, y] = (0, 0, 0, 0)
    # Palang gantungan kayu (x=192..210, y=98..101)
    fill_rect(px, 192, 98, 210, 101, WOOD_MID)
    draw_rect_outline(px, 192, 98, 210, 101, DARK_BRN)
    for x in range(193, 209):
        px[x, 99] = WOOD_LT
    # Rantai gantung kecil
    px[196, 102] = IRON_DK
    px[206, 102] = IRON_DK
    # Papan kayu (x=194..208, y=103..117)
    fill_rect(px, 194, 103, 208, 117, WOOD_MID)
    draw_rect_outline(px, 194, 103, 208, 117, DARK_BRN)
    for x in range(195, 208):
        px[x, 104] = WOOD_LT
        px[x, 116] = WOOD_SH
    # Tapal kuda besi huruf U bersih di tengah papan (x=197..205, y=106..114)
    hs_pts = [
        (198, 106), (199, 106), (203, 106), (204, 106),
        (197, 107), (198, 107), (204, 107), (205, 107),
        (197, 108), (198, 108), (204, 108), (205, 108),
        (197, 109), (198, 109), (204, 109), (205, 109),
        (197, 110), (198, 110), (204, 110), (205, 110),
        (198, 111), (199, 111), (203, 111), (204, 111),
        (199, 112), (200, 112), (201, 112), (202, 112), (203, 112),
        (200, 113), (201, 113), (202, 113),
    ]
    for (hx, hy) in hs_pts:
        px[hx, hy] = IRON_LT if (hx <= 199 or hy == 112) else IRON_DK
    # Outline kontak gelap di bawah tapal kuda
    for (hx, hy) in [(199, 113), (203, 113), (200, 114), (201, 114), (202, 114)]:
        px[hx, hy] = DARK_BRN

    # ------------------------------------------------------------------
    # 4. Saung Kandang Kanan pada Body (y=158): HANYA dinding belakang penuh & 2 gundukan jerami!
    #    (Tiang depan kanan + alas batunya kini pindah bersih ke BayPosts y=180 bersama tiang kiri!)
    # ------------------------------------------------------------------
    # Bersihkan seluruh area saung kanan lama pada Body (x=305..402, y=120..182)
    for y in range(120, 182):
        for x in range(305, 403):
            px[x, y] = (0, 0, 0, 0)

    # Isi dinding papan belakang saung PENUH dari tiang kiri (x=312) hingga tiang kanan (x=390),
    # dan dari bawah balok palang (y=124) hingga alas jerami (y=158) — 0 lubang celah tanah di belakang kuda-kuda!
    for y in range(124, 159):
        for x in range(312, 391):
            if y == 124:
                px[x, y] = DARK_BRN
            elif (x - 312) % 9 == 0:
                px[x, y] = DARK_BRN
            else:
                px[x, y] = WOOD_DEEP
    # Gambar 2 gundukan jerami besar empuk cel-shaded (kiri agak rendah, kanan lebih tinggi), alas tepat di y=159
    draw_hay_clump_mound(px, cx=335, bot_y=159, rx=23, ry=23, clip_box=(312, 130, 360, 160), seed=3)
    draw_hay_clump_mound(px, cx=369, bot_y=159, rx=22, ry=29, clip_box=(346, 125, 390, 160), seed=7)

    return body


def build_clean_bay_posts(orig_posts: Image.Image) -> Image.Image:
    """Bangun Layer BayPosts (y=180) utuh & simetris:
    - Kuda-kuda depan saung + kedua tiang kiri & kanan + kedua alas batu (y=161..179)
    - Palung pakan & bal jerami kanan (y=160..184)
    - Tong kayu & karung biji kiri bawah (y=155..177) — Y-sort akurat di kakinya!
    - Segmen pagar barat kandang tepat y=158..179 (0 tumpang-tindih dengan Body/PenFront).
    """
    posts = remap_image(orig_posts)
    px = posts.load()

    # Potong rapi segmen pagar tengah (x=243..252) pada BayPosts tepat di y=158..179
    for y in range(0, 158):
        for x in range(240, 255):
            px[x, y] = (0, 0, 0, 0)
    for y in range(180, 190):
        for x in range(240, 255):
            px[x, y] = (0, 0, 0, 0)

    # Bersihkan area bal jerami kanan & palung lama
    for y in range(155, 187):
        for x in range(340, 415):
            px[x, y] = (0, 0, 0, 0)

    # 1. Rangka kuda-kuda depan saung + kedua tiang & alas batu simetris
    draw_shelter_front_frame(px)
    # 2. Palung pakan & bal jerami kanan (di depan alas batu kanan)
    draw_feed_trough(px, x0=342, y0=160)
    draw_hay_bale(px, x0=382, y0=161, w=30, h=22)
    # 3. Tong kayu & karung biji kiri depan (kaki tepat di y=175..177, selaras BayPosts y=180!)
    draw_oak_barrel(px, x0=24, y0=155)
    draw_open_grain_sack(px, x0=43, y0=158)
    return posts


def build_clean_pen_front(orig_pf: Image.Image) -> Image.Image:
    """Harmonisasi PenFront (y=206) & rapikan tepi sambungan pagar timur (x<=413) & atas (y>=180)."""
    pf = remap_image(orig_pf)
    px = pf.load()
    # Pastikan pagar pen kanan berhenti bersih di x=413 (tidak tumpang-tindih ke pagar timur FrontRailing x=414..421)
    for y in range(178, 210):
        for x in range(414, 425):
            px[x, y] = (0, 0, 0, 0)
    # Pastikan pagar vertikal tengah mulai tepat di y=180
    for y in range(0, 180):
        for x in range(240, 255):
            px[x, y] = (0, 0, 0, 0)
    return pf


def build_clean_front_railing(orig_fr: Image.Image, orig_body: Image.Image) -> Image.Image:
    """Harmonisasi FrontRailing (y=240) & satukan ujung atas pagar barat (y=145..157) agar tidak terbelah di Body."""
    fr = remap_image(orig_fr)
    b_rem = remap_image(orig_body)
    px = fr.load()
    bpx = b_rem.load()
    # Pindahkan ujung atas pagar barat (x=10..17, y=145..157) dari Body ke FrontRailing agar 1 potongan utuh
    for y in range(145, 158):
        for x in range(10, 18):
            if bpx[x, y][3] > 0:
                px[x, y] = bpx[x, y]
    # Pastikan pagar timur mulai tepat di y=158 (0 tumpang-tindih dengan Body y<=157)
    for y in range(0, 158):
        for x in range(412, 425):
            px[x, y] = (0, 0, 0, 0)
    return fr


def build_clean_north_fence(orig_nf: Image.Image) -> Image.Image:
    """Harmonisasi NorthFence + gambar ulang 3 karung & bal jerami utara secara hand-crafted bersih."""
    nf = remap_image(orig_nf)
    px = nf.load()

    # Bersihkan area karung & bal jerami lama di bawah batas pagar atas (y=46..60),
    # sambil menyalin segmen papan pagar bersih (tanpa tiang vertikal!) di x=248..310, y=25..45
    for y in range(25, 60):
        for x in range(248, 311):
            if y <= 45:
                # Ambil pola papan murni (x=330..335, 6px lebar papan berulang) agar tiang pagar tidak berlipat
                src_x = 330 + ((x - 248) % 6)
                if px[src_x, y][3] > 0:
                    px[x, y] = px[src_x, y]
            else:
                px[x, y] = (0, 0, 0, 0)

    # Gambar 3 karung goni terikat rapi (belakang tinggi + 2 depan rapat)
    draw_tied_sack(px, cx=263, bot_y=49, w=15, h=20)
    draw_tied_sack(px, cx=256, bot_y=56, w=15, h=15)
    draw_tied_sack(px, cx=269, bot_y=57, w=15, h=15)

    # Gambar bal jerami utara bersih (x=276..307, y=35..57)
    draw_hay_bale(px, x0=276, y0=35, w=31, h=23)
    return nf


def save_aseprite_master(layer_images: list[tuple[str, Image.Image]], out_ase: Path) -> None:
    """Rakit 7 layer PNG menjadi 1 file .aseprite RGB dengan palet 31 warna terpadu."""
    with tempfile.TemporaryDirectory(prefix="ranch_ase_") as tmp:
        tmp_dir = Path(tmp)
        lua_lines = [
            "local spr = Sprite(432, 248, ColorMode.RGB)",
            "local pal = Palette(" + str(len(MASTER_PALETTE)) + ")",
        ]
        for idx, (r, g, b, a) in enumerate(MASTER_PALETTE):
            lua_lines.append(f"pal:setColor({idx}, Color{{ r={r}, g={g}, b={b}, a={a} }})")
        lua_lines.append("spr:setPalette(pal)")

        for i, (name, img) in enumerate(layer_images):
            png_path = tmp_dir / f"{i}_{name}.png"
            img.save(png_path, format="PNG")
            if i == 0:
                lua_lines.append(f'local lyr0 = spr.layers[1]')
                lua_lines.append(f'lyr0.name = "{name}"')
                lua_lines.append(f'local im0 = Image{{ fromFile="{png_path.as_posix()}" }}')
                lua_lines.append('spr:newCel(lyr0, 1, im0, Point(0, 0))')
            else:
                lua_lines.append('local lyr = spr:newLayer()')
                lua_lines.append(f'lyr.name = "{name}"')
                lua_lines.append(f'local im = Image{{ fromFile="{png_path.as_posix()}" }}')
                lua_lines.append('spr:newCel(lyr, 1, im, Point(0, 0))')

        lua_lines.append("for _, l in ipairs(spr.layers) do l.isVisible = true end")
        lua_lines.append(f'spr:saveAs("{out_ase.as_posix()}")')
        lua_lines.append("spr:close()")

        lua_file = tmp_dir / "build_ranch.lua"
        lua_file.write_text("\n".join(lua_lines) + "\n", encoding="utf-8")
        subprocess.run(
            [str(ASEPRITE_BIN), "-b", "--script", str(lua_file)],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )


def main() -> None:
    if not BACKUP_DIR.exists():
        raise FileNotFoundError(f"Cadangan tidak ditemukan: {BACKUP_DIR}")

    orig_body_im = Image.open(BACKUP_DIR / "village_ranch_body.png")
    porch = remap_image(Image.open(BACKUP_DIR / "village_ranch_porch_floor.png"))
    north_fence = build_clean_north_fence(Image.open(BACKUP_DIR / "village_ranch_north_fence.png"))
    body = build_clean_body(orig_body_im)
    bay_posts = build_clean_bay_posts(Image.open(BACKUP_DIR / "village_ranch_bay_posts.png"))
    pen_front = build_clean_pen_front(Image.open(BACKUP_DIR / "village_ranch_pen_front.png"))
    front_railing = build_clean_front_railing(Image.open(BACKUP_DIR / "village_ranch_front_railing.png"), orig_body_im)
    roof = build_clean_roof(Image.open(BACKUP_DIR / "village_ranch_roof.png"))

    layers = [
        ("PorchFloor", porch),
        ("NorthFence", north_fence),
        ("Body", body),
        ("BayPosts", bay_posts),
        ("PenFront", pen_front),
        ("FrontRailing", front_railing),
        ("Roof", roof),
    ]
    save_aseprite_master(layers, OUT_ASE)
    print(f"Master Aseprite tersimpan: {OUT_ASE.relative_to(ROOT)}")

    # Harmonisasi 4 sprite gerbang langsung ke OUT_GODOT
    gate_files = [
        "village_ranch_south_gate_open.png",
        "village_ranch_south_gate_closed.png",
        "village_ranch_pen_gate_open.png",
        "village_ranch_pen_gate_closed.png",
    ]
    for gf in gate_files:
        im = remap_image(Image.open(BACKUP_DIR / gf))
        im.save(OUT_GODOT / gf, format="PNG")
        print(f"Gate terharmonisasi: {gf} ({im.size[0]}x{im.size[1]})")


if __name__ == "__main__":
    main()

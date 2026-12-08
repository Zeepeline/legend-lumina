#!/usr/bin/env python3
"""Membangun master Aseprite 5-layer cel-shaded `windmill_clean.aseprite` (200x258,
palet terpadu Desa Lumina selaras `HouseCottage`, `HouseArka`, & `VillageRanch`) serta
mengharmonisasi spritesheet baling-baling 24-frame `sp_b_blades_rot.png` (5184x216).
"""

from __future__ import annotations

import math
from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
BACKUP_DIR = ROOT / "tools" / "aseprite_village" / "backups" / "windmill_pre_impl_20261207"
OUT_ASE = ROOT / "tools" / "aseprite_village" / "windmill_clean.aseprite"
OUT_BLD_DIR = ROOT / "godot" / "assets" / "art" / "buildings"
ASEPRITE_BIN = Path("/opt/homebrew/bin/aseprite")

# ---------------------------------------------------------------------------
# Palet Master Cel-Shaded Desa Lumina (27 warna aktif: 0 #000000, 0 semi-alpha)
# ---------------------------------------------------------------------------
INK = (0x2E, 0x1E, 0x22, 255)
DARK_BRN = (0x36, 0x05, 0x01, 255)

# Genteng terakota (identik HouseCottage, HouseArka, VillageRanch)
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

# Plester krem & kanvas layar / karung tepung
PLASTER_HI = (0xFE, 0xEE, 0xD8, 255)
PLASTER_BASE = (0xE6, 0xCC, 0xA7, 255)
PLASTER_SH = (0xD6, 0xB8, 0x92, 255)

# Batu & besi
STONE_LT = WOOD_HI
STONE_MID = (0x74, 0x57, 0x4A, 255)
IRON_LT = (0x6E, 0x68, 0x6A, 255)
IRON_DK = (0x4A, 0x46, 0x48, 255)

# Kaca biru 4 warna standar desa (100% kompatibel NightLightFx!)
GLASS_DK = (0x2C, 0x55, 0x6E, 255)
GLASS_MID = (0x42, 0x86, 0xA6, 255)
GLASS_LT = (0x68, 0xB4, 0xCC, 255)
GLASS_HI = (0x92, 0xCC, 0xD8, 255)

# Kuningan / emas penunjuk angin & paku hub
GOLD_HI = (0xFA, 0xCA, 0x68, 255)
GOLD_MID = (0xF2, 0xB4, 0x56, 255)
GOLD_SH = (0xD6, 0x8B, 0x36, 255)

MASTER_PALETTE: list[tuple[int, int, int, int]] = [
    INK, DARK_BRN, ROOF_GROUT, ROOF_SHAD, ROOF_DARK, ROOF_BASE, ROOF_LIP, ROOF_HI,
    WOOD_DEEP, WOOD_DK, WOOD_SH, WOOD_MID, WOOD_LT, WOOD_HI,
    PLASTER_SH, PLASTER_BASE, PLASTER_HI,
    STONE_MID, IRON_DK, IRON_LT,
    GLASS_DK, GLASS_MID, GLASS_LT, GLASS_HI,
    GOLD_SH, GOLD_MID, GOLD_HI,
]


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


def draw_blue_glass_pane(px, x0: int, y0: int, x1: int, y1: int) -> None:
    """Gambar 1 panel kaca biru 4 warna standar desa."""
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


def is_blue_roof_color(rgb: tuple[int, int, int]) -> bool:
    r, g, b = rgb
    return (b > r + 14 and b >= 60) or (b > r + 8 and g > r + 10 and r < 85)


def remap_non_roof_pixel(rgb: tuple[int, int, int], x: int, y: int) -> tuple[int, int, int, int]:
    """Petakan warna non-atap kincir lama (kayu, plester, batu, besi) ke palet Desa Lumina."""
    r, g, b = rgb
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    sat = max(r, g, b) - min(r, g, b)

    # Outline gelap
    if lum < 48:
        return INK if y > 165 or x < 55 else DARK_BRN

    # Kaca biru lama -> kaca biru desa
    if b > r + 12 and y >= 78 and not (y < 95 and (x < 70 or x > 165)):
        if lum < 85:
            return GLASS_DK
        if lum < 125:
            return GLASS_MID
        return GLASS_LT

    # Area batu fondasi & dasar oktagonal (y >= 170) — buang rona hijau lumut #374332!
    in_stone_zone = (y >= 176 and x >= 44 and not (94 <= x <= 141 and 196 <= y <= 242) and not (43 <= x <= 86 and y >= 213)) or (
        y >= 194 and x <= 56
    )
    if in_stone_zone and (sat <= 48 or (g >= r and lum < 120)):
        if lum < 64:
            return IRON_DK
        if lum < 96:
            return STONE_MID if x < 146 else IRON_DK
        if lum < 130:
            return IRON_LT if x >= 148 else STONE_MID
        if lum < 168:
            return STONE_LT
        if lum < 204:
            return PLASTER_SH
        return PLASTER_BASE

    # Plester dinding krem (termasuk sisi kanan menara yang teduh -> PLASTER_SH, bukan cokelat kayu!)
    in_right_plaster = (144 <= x <= 182 and 82 <= y <= 172 and lum >= 132 and (r - b) <= 68 and g >= 115)
    if in_right_plaster:
        return PLASTER_BASE if lum >= 188 else PLASTER_SH
    if lum >= 188 and (r - b) <= 85 and g >= 165:
        if lum >= 232:
            return PLASTER_HI
        if lum >= 205:
            return PLASTER_BASE
        return PLASTER_SH

    # Besi netral gelap
    if sat <= 14 and lum < 145:
        return IRON_DK if lum < 92 else IRON_LT

    # Emas / kuningan penunjuk angin (y <= 25)
    if y <= 25 and r > b + 35 and lum >= 115:
        if lum >= 195:
            return GOLD_HI
        if lum >= 150:
            return GOLD_MID
        return GOLD_SH

    # Kayu oak hangat (semua balok, balkon, pagar, kusen, poros)
    if r >= g and r > b + 12:
        if lum < 66:
            return WOOD_DEEP
        if lum < 84:
            return WOOD_DK
        if lum < 104:
            return WOOD_SH
        if lum < 134:
            return WOOD_MID
        if lum < 168:
            return WOOD_LT
        return WOOD_HI

    # Fallback batu/netral
    if lum < 80:
        return IRON_DK
    if lum < 118:
        return STONE_MID
    if lum < 156:
        return STONE_LT
    return PLASTER_SH


def denoise_isolated(img: Image.Image, box: tuple[int, int, int, int], protect: set[tuple[int, int, int, int]] | None = None) -> None:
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
                counts: dict[tuple[int, int, int, int], int] = {}
                for n in nbs:
                    counts[n] = counts.get(n, 0) + 1
                best = max(counts.items(), key=lambda kv: kv[1])[0]
                changes.append((x, y, best))
    for x, y, c in changes:
        px[x, y] = c


def draw_shed_stone_base(px) -> None:
    """Gambar fondasi batu gudang kiri 100% hand-crafted utuh (x=6..55, y=194..213):
    3 baris batu rata & tenang (palet hangat minimalis STONE_LT + PLASTER_SH, tanpa kontras ekstrem,
    outline 1px INK penuh di keempat sisi tanpa satu pun piksel bolong!).
    """
    rows = [(194, 200), (201, 206), (207, 213)]
    tones = (STONE_LT, PLASTER_SH, STONE_LT)
    for r_idx, (y0, y1) in enumerate(rows):
        joints = (22, 39) if (r_idx % 2 == 0) else (14, 31, 47)
        for y in range(y0, y1 + 1):
            for x in range(6, 56):
                if x in (6, 55) or y in (194, 213) or y == y0:
                    px[x, y] = INK
                    continue
                if x in joints:
                    px[x, y] = INK
                    continue
                col_i = sum(1 for j in joints if x > j)
                base = tones[(col_i + r_idx) % len(tones)]
                if y == y0 + 1:
                    px[x, y] = PLASTER_BASE if base == PLASTER_SH else PLASTER_SH
                elif y == y1 and r_idx < 2:
                    px[x, y] = STONE_MID
                elif y == y1 - 1 and r_idx == 2:
                    px[x, y] = STONE_MID
                else:
                    px[x, y] = base


def draw_clean_stone_base(px) -> None:
    """Gambar layer `StoneBase` 100% hand-crafted oktagonal miring UTUH (x=52..193, tinggi tepat 56px = 7 baris x 8px):
    - Kemiringan periodik eksak `2:3` (`(2*dx)//3`, persis sejajar `Balcony` di atasnya & simetris penuh kiri<->kanan)
      sehingga seluruh 8 garis miring (tepi atas, 6 mortar tengah, & tepi bawah) ritmis mulus tanpa patah/gerigi liar!
    - Garis sudut vertikal `1 px` `INK` tajam di `x=86` & `x=150` sehingga sisi kiri, depan, & kanan tersambung presisi.
    - Seluruh sambungan vertikal batu miring diletakkan tepat pada pijakan datar `2 px` kurva `2:3` (T-joint rapi tanpa gumpalan)
      dan sisi miring memakai `1 px` mortar `INK` + `1 px` sorotan atas + `6 px` isi batu solid (bebas garis gelap ganda!).
    - Palet batu tenang tepat 6 warna (`INK`, `IRON_DK`, `STONE_MID`, `IRON_LT`, `STONE_LT`, `PLASTER_SH`).
    """
    # Fungsi kemiringan periodik eksak 2:3 (0,0,1, 2,2,3, 4,4,5, ...) -> paralel penuh dengan Balcony & bebas kinks!
    def y_base_top(x: int) -> int:
        if x < 86:
            return 186 - ((2 * (86 - x)) // 3)
        if x <= 150:
            return 186
        return 186 - ((2 * (x - 150)) // 3)

    def y_balcony_bot(x: int) -> int:
        if x < 86:
            return int(round(159.0 + (x - 40.0) * (31.0 / 46.0)))
        if x <= 150:
            return 190
        return int(round(190.0 - (x - 150.0) * (31.0 / 46.0)))

    # Sambungan vertikal presisi pada pijakan datar kurva 2:3 (dx % 3 in (0, 1)) -> setiap T-joint tajam & bersih!
    # Kiri (dx = 86 - x): genap dx=16 (x=70); ganjil dx=10 (x=76), dx=25 (x=61)
    # Depan: genap x=102, 118, 134; ganjil x=94, 110, 126, 142
    # Kanan (dx = x - 150): genap dx=15 (x=165), dx=30 (x=180); ganjil dx=7 (x=157), dx=22 (x=172), dx=36 (x=186)
    joints_even = {70, 102, 118, 134, 165, 180}
    joints_odd = {61, 76, 94, 110, 126, 142, 157, 172, 186}

    # Nada batu tenang & harmonis (tanpa blok hitam #4a4648 berlebih di sisi kanan!)
    tones_left = [STONE_LT, PLASTER_SH, STONE_LT, IRON_LT, STONE_LT]
    tones_front = [STONE_LT, IRON_LT, STONE_LT, STONE_MID, STONE_LT]
    tones_right = [STONE_MID, IRON_LT, STONE_MID, IRON_LT, STONE_MID]

    row_h = 8
    total_h = 56  # tepat 7 baris x 8px -> tepi atas & bawah 100% paralel mulus!

    for x in range(52, 194):
        yt = y_base_top(x)
        yb_bal = y_balcony_bot(x)
        side = "left" if x < 86 else ("front" if x <= 150 else "right")

        for dy in range(0, total_h + 1):
            y = yt + dy

            # 1. Outline luar oktagonal 1px INK mulus & tajam
            if x in (52, 193) or dy in (0, total_h):
                px[x, y] = INK
                continue

            # 2. Garis sudut oktagonal vertikal 1px tajam di x=86 & x=150 (membingkai sisi depan & sudut rapi!)
            if x in (86, 150):
                px[x, y] = INK
                continue

            row_idx = min(6, dy // row_h)
            ly = dy % row_h

            # 3. Garis mortar 1px tipis & kontinu (menyambung 100% presisi di x=86 & x=150!)
            if ly == 0:
                px[x, y] = INK
                continue

            # 4. Sambungan vertikal staggered per baris pada pijakan datar T-joint
            jset = joints_even if (row_idx % 2 == 0) else joints_odd
            if x in jset:
                px[x, y] = INK
                continue

            col_i = sum(1 for j in jset if x > j)
            if side == "left":
                base = tones_left[(col_i * 2 + row_idx * 3) % len(tones_left)]
                hi_c = PLASTER_SH if base != IRON_LT else STONE_LT
                sh_c = STONE_MID if base != IRON_LT else IRON_DK
            elif side == "front":
                base = tones_front[(col_i * 2 + row_idx * 3 + 1) % len(tones_front)]
                hi_c = PLASTER_SH if base == STONE_LT else (STONE_LT if base == IRON_LT else IRON_LT)
                sh_c = STONE_MID if base == STONE_LT else IRON_DK
            else:
                base = tones_right[(col_i * 2 + row_idx * 3 + 2) % len(tones_right)]
                hi_c = STONE_LT if base == STONE_MID else PLASTER_SH
                sh_c = IRON_DK

            # 5. Bayangan kontak seragam di baris teratas (row 0, tepat di bawah overhang balkon)
            if row_idx == 0 or y <= yb_bal + 2:
                px[x, y] = IRON_DK if (side == "right" or base in (STONE_MID, IRON_DK)) else STONE_MID
            elif side == "front":
                # Sisi depan datar: sorotan atas 1px + badan 5px + teduh bawah 1px
                if ly == 1:
                    px[x, y] = hi_c
                elif ly == row_h - 1:
                    px[x, y] = sh_c
                else:
                    px[x, y] = base
            else:
                # Sisi miring kiri & kanan: sorotan atas 1px + badan solid 6px (TANPA garis teduh bawah ganda
                # yang menempel di mortar miring, sehingga garis miring tetap tipis 1px & sejernih sisi depan!)
                if ly == 1:
                    px[x, y] = hi_c
                else:
                    px[x, y] = base


def draw_gothic_window(
    px,
    cx: float,
    top_y: int,
    bot_y: int,
    half_w: int,
) -> None:
    """Gambar jendela melengkung Gotik lurus tajam & simetris dengan kusen kayu bersih minimalis
    (tanpa shading/bayangan dinding tambahan) dan kaca biru 4 warna standar desa (100% NightLightFx).
    """
    is_half = abs(cx - round(cx)) > 0.25
    arch_h = max(6, half_w + 2)
    arch_base_y = top_y + arch_h

    for y in range(top_y, bot_y + 2):
        if y < arch_base_y:
            t = (y - top_y) / max(1.0, float(arch_h))
            hw = int(round(half_w * math.sqrt(max(0.0, t))))
        else:
            hw = half_w

        if is_half:
            lx = int(math.floor(cx)) - hw
            rx = int(math.ceil(cx)) + hw
        else:
            c_i = int(round(cx))
            lx = c_i - hw
            rx = c_i + hw

        if y == bot_y + 1:
            # Ambang jendela kayu bersih (seragam WOOD_MID + bevel WOOD_LT)
            for x in range(lx - 2, rx + 3):
                px[x, y] = DARK_BRN
                px[x, y - 1] = WOOD_LT if (lx - 1 <= x <= rx + 1) else DARK_BRN
                px[x, y - 2] = WOOD_MID if (lx <= x <= rx) else DARK_BRN
            continue

        for x in range(lx - 2, rx + 3):
            if x in (lx - 2, rx + 2) or (y == top_y and lx - 1 <= x <= rx + 1):
                px[x, y] = DARK_BRN
            elif x in (lx - 1, rx + 1) or y == top_y + 1:
                px[x, y] = WOOD_MID
            elif x in (lx, rx) or y == top_y + 2:
                px[x, y] = DARK_BRN
            else:
                # Kaca biru 4 warna dengan kilau pantulan diagonal bersih
                rel_x = x - lx
                rel_y = y - top_y
                if y <= top_y + 3:
                    px[x, y] = GLASS_DK
                elif y == bot_y - 2:
                    px[x, y] = GLASS_LT
                else:
                    diag = rel_x + rel_y
                    if diag % 9 in (3, 4) and y < bot_y - 3:
                        px[x, y] = GLASS_HI if (rel_y < (bot_y - top_y) * 0.65) else GLASS_LT
                    elif diag % 9 == 5 and y < bot_y - 4:
                        px[x, y] = GLASS_LT
                    else:
                        px[x, y] = GLASS_MID

    # Palang kayu tipis tengah (vertikal & horizontal)
    mid_y = (arch_base_y + bot_y - 2) // 2
    for y in range(top_y + 3, bot_y - 1):
        if is_half:
            px[int(math.floor(cx)), y] = WOOD_MID
            px[int(math.ceil(cx)), y] = DARK_BRN
        else:
            px[int(round(cx)), y] = DARK_BRN
    lx_m = (int(math.floor(cx)) - half_w + 1) if is_half else (int(round(cx)) - half_w + 1)
    rx_m = (int(math.ceil(cx)) + half_w - 1) if is_half else (int(round(cx)) + half_w - 1)
    for x in range(lx_m, rx_m + 1):
        px[x, mid_y] = DARK_BRN
        px[x, mid_y + 1] = WOOD_MID


def draw_arched_double_doors(px) -> None:
    """Gambar ulang layer `DoorAndSteps` 100% simetris pada poros `117.5` (`x <-> 235 - x`):
    - Lengkung batu potong (*voussoir*) berketebalan konstan `6 px` di seluruh keliling (elips sejati)
      dengan sambungan radial simetris & palet batu tenang seragam (`STONE_LT` + `PLASTER_SH`).
    - Daun pintu ganda kayu oak (`x=98..137`) dengan bilah papan **lurus vertikal** penuh dari puncak
      lengkung hingga bawah pintu (`3` bilah per daun pintu), 4 engsel besi, 2 cincin pegangan, & pasak simetris.
    - 2 anak tangga batu simetris rapi (`x=87..148` & `x=84..151`, `y=242..257`).
    """
    MIRROR_SUM = 235
    cx = 117.5
    arch_cy = 211.0
    rx_out, ry_out = 27.5, 20.0
    rx_in, ry_in = 20.5, 13.5

    # 1. Masker elips luar & dalam lengkung (100% simetris x <-> 235 - x)
    outer_mask: set[tuple[int, int]] = set()
    inner_mask: set[tuple[int, int]] = set()
    for y in range(191, 243):
        for x in range(90, 146):
            dx = abs(x - cx)
            if y >= int(arch_cy):
                in_out = dx <= rx_out
                in_in = dx <= rx_in and y <= 241
            else:
                dy = arch_cy - y
                in_out = (dx / rx_out) ** 2 + (dy / ry_out) ** 2 <= 1.0
                in_in = (dx / rx_in) ** 2 + (dy / ry_in) ** 2 <= 1.0
            if in_out:
                outer_mask.add((x, y))
            if in_in:
                inner_mask.add((x, y))

    stone_mask = outer_mask - inner_mask

    # 2. Isi lengkung batu potong (ketebalan merata, sambungan simetris, palet tenang STONE_LT & PLASTER_SH)
    #    Sudut sambungan radial lengkung (simetris terhadap puncak pi/2: keystone +/- 0.28 rad, lalu 0.72, 1.15)
    radial_angles = (0.28, 0.72, 1.15)
    for (x, y) in stone_mask:
        is_edge = any((x + dx, y + dy) not in stone_mask for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
        if is_edge:
            px[x, y] = INK
            continue

        if y >= int(arch_cy):
            # Tiang batu vertikal kiri & kanan (baris tiap 7px)
            ry = y - int(arch_cy)
            if ry % 7 == 0:
                px[x, y] = INK
            else:
                bi = ry // 7
                base = PLASTER_SH if (bi % 2 == 0) else STONE_LT
                if ry % 7 == 1:
                    px[x, y] = PLASTER_BASE if base == PLASTER_SH else PLASTER_SH
                elif ry % 7 == 6:
                    px[x, y] = STONE_MID
                else:
                    px[x, y] = base
        else:
            # Blok lengkung batu (voussoir) simetris terhadap sumbu vertikal
            ang = math.atan2(abs(x - cx), arch_cy - y)  # 0 di puncak, pi/2 di samping
            is_joint = any(abs(ang - a) < 0.042 for a in radial_angles)
            if is_joint:
                px[x, y] = INK
            else:
                # Indeks blok simetris: 0 = keystone tengah, 1, 2, 3 ke samping
                bi = sum(1 for a in radial_angles if ang > a)
                px[x, y] = PLASTER_SH if (bi % 2 == 0) else STONE_LT

    # 3. Daun pintu ganda kayu oak (papan 100% LURUS VERTIKAL dari atas lengkung hingga bawah!)
    #    Kiri: x=98..116 (sela di 104, 110), tengah: 117..118, kanan: 119..137 (cermin sela di 125, 131)
    plank_seams = {104, 110, 125, 131}
    plank_hi = {99, 105, 111, 120, 126, 132}
    for (x, y) in inner_mask:
        is_inner_border = any((x + dx, y + dy) not in inner_mask for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)))
        if is_inner_border or y == 241:
            px[x, y] = DARK_BRN
        elif x in (117, 118):
            px[x, y] = DARK_BRN
        elif x in plank_seams:
            px[x, y] = WOOD_DK
        elif x in plank_hi:
            px[x, y] = WOOD_LT
        else:
            px[x, y] = WOOD_MID

    # Pasak kayu kecil simetris di atas & bawah tiap bilah papan
    for lx in (101, 107, 113):
        for tx in (lx, MIRROR_SUM - lx):
            if (tx, 205) in inner_mask:
                px[tx, 205] = WOOD_DEEP
            px[tx, 237] = WOOD_DEEP

    # 4 engsel besi tempa tajam & 100% simetris cermin (y=211..213 & y=230..232)
    for hy in (211, 230):
        for lx in range(99, 113):
            for tx in (lx, MIRROR_SUM - lx):
                px[tx, hy] = IRON_LT if 100 <= lx <= 111 else IRON_DK
                px[tx, hy + 1] = IRON_DK
                px[tx, hy + 2] = IRON_DK
                px[tx, hy + 3] = WOOD_DK
        for rivet_lx in (102, 109):
            for tx in (rivet_lx, MIRROR_SUM - rivet_lx):
                px[tx, hy + 1] = INK

    # 2 cincin pegangan besi berlubang rapi & 100% simetris (x=110..114 <-> 121..125, y=220..225)
    for rx0 in (110, 121):
        draw_rect_outline(px, rx0, 220, rx0 + 4, 225, INK)
        draw_rect_outline(px, rx0 + 1, 221, rx0 + 3, 224, IRON_LT)
        px[rx0 + 2, 222] = WOOD_DK
        px[rx0 + 2, 223] = WOOD_MID
        for bx in range(rx0, rx0 + 5):
            px[bx, 226] = WOOD_DK

    # 4. 2 anak tangga batu bersih & 100% simetris pada poros 117.5 (x=87..148 & x=84..151, y=242..257)
    fill_rect(px, 87, 242, 148, 249, PLASTER_SH)
    draw_rect_outline(px, 87, 242, 148, 249, INK)
    for x in range(88, 148):
        px[x, 243] = PLASTER_BASE
        px[x, 244] = PLASTER_BASE
        px[x, 248] = STONE_MID
    for jx in (107, 128):
        for y in range(243, 249):
            px[jx, y] = STONE_MID

    fill_rect(px, 84, 249, 151, 257, PLASTER_SH)
    draw_rect_outline(px, 84, 249, 151, 257, INK)
    for x in range(85, 151):
        px[x, 250] = PLASTER_BASE
        px[x, 251] = PLASTER_BASE
        px[x, 256] = STONE_MID
    for jx in (101, 134):
        for y in range(250, 257):
            px[jx, y] = STONE_MID


def _barycentric(
    px: float,
    py: float,
    ax: float,
    ay: float,
    bx: float,
    by: float,
    cx: float,
    cy: float,
) -> tuple[float, float, float]:
    """Koordinat barycentric (wa, wb, wc) untuk titik (px, py) pada segitiga ABC."""
    v0x, v0y = bx - ax, by - ay
    v1x, v1y = cx - ax, cy - ay
    v2x, v2y = px - ax, py - ay
    denom = v0x * v1y - v1x * v0y
    if abs(denom) < 1e-6:
        return (-1.0, -1.0, -1.0)
    wb = (v2x * v1y - v1x * v2y) / denom
    wc = (v0x * v2y - v2x * v0y) / denom
    wa = 1.0 - wb - wc
    return (wa, wb, wc)


def _bresenham(x0: int, y0: int, x1: int, y1: int) -> list[tuple[int, int]]:
    """Garis piksel 1px Bresenham bersih dari (x0, y0) ke (x1, y1) inklusif."""
    pts: list[tuple[int, int]] = []
    dx = abs(x1 - x0)
    dy = abs(y1 - y0)
    sx = 1 if x0 < x1 else -1
    sy = 1 if y0 < y1 else -1
    err = dx - dy
    x, y = x0, y0
    while True:
        pts.append((x, y))
        if x == x1 and y == y1:
            break
        e2 = 2 * err
        if e2 > -dy:
            err -= dy
            x += sx
        if e2 < dx:
            err += dx
            y += sy
    return pts


def draw_dome_only(px) -> None:
    """Gambar kubah atap oktagonal 3D terakota UTUH (x=58..177, y=15..91) dengan gaya
    minimalis & 100% simetris kiri-kanan (poros cx=117.5, cermin x <-> 235-x):
    seluruh cincin baris, rusuk oktagonal, & sela vertikal genteng digambar sebagai segmen
    Bresenham simetris yang berbagi titik sudut integer persis agar semua garis menyambung utuh!
    """
    MIRROR_SUM = 235  # x_right = 235 - x_left (sumbu simetri eksak cx = 117.5)
    ax, ay = 117.5, 25.0

    # 4 sudut sisi kiri oktagon luar (sisi kanan = cermin eksak 235 - x):
    # Urutan keliling searah jarum jam:
    # 0: nl, 1: nr, 2: ne, 3: se, 4: sr, 5: sl, 6: sw, 7: nw
    outer_left = {
        "nl": (91, 15),
        "nw": (58, 39),
        "sw": (58, 65),
        "sl": (87, 89),
    }

    # 4 cincin baris genteng proporsional (k=1..4 -> t=0.25, 0.50, 0.75, 1.00)
    ring_ts = (0.0, 0.25, 0.50, 0.75, 1.00)
    rings: list[dict[str, tuple[int, int]]] = []
    for t in ring_ts:
        pts: dict[str, tuple[int, int]] = {}
        for k_l, k_r in (("nl", "nr"), ("nw", "ne"), ("sw", "se"), ("sl", "sr")):
            ox, oy = outer_left[k_l]
            lx = int(round(ax + (ox - ax) * t))
            ly = int(round(ay + (oy - ay) * t))
            pts[k_l] = (lx, ly)
            pts[k_r] = (MIRROR_SUM - lx, ly)
        rings.append(pts)

    # 1. Masker poligon oktagon luar (scanline eksak & 100% simetris kiri-kanan)
    poly_outer = [
        rings[4]["nl"], rings[4]["nr"], rings[4]["ne"], rings[4]["se"],
        rings[4]["sr"], rings[4]["sl"], rings[4]["sw"], rings[4]["nw"],
    ]
    dome_mask: set[tuple[int, int]] = set()
    for y in range(15, 90):
        # Cari batas kiri dari sisi kiri poligon (nl->nw->sw->sl) secara eksak
        xs_hit: list[float] = []
        n_v = len(poly_outer)
        for i in range(n_v):
            x0, y0 = poly_outer[i]
            x1, y1 = poly_outer[(i + 1) % n_v]
            if y0 == y1:
                if y == y0:
                    xs_hit.extend([float(x0), float(x1)])
            elif min(y0, y1) <= y <= max(y0, y1):
                t_y = (y - y0) / float(y1 - y0)
                xs_hit.append(x0 + (x1 - x0) * t_y)
        if xs_hit:
            x_min = int(round(min(xs_hit)))
            x_max = MIRROR_SUM - x_min
            for x in range(x_min, x_max + 1):
                dome_mask.add((x, y))

    # 2. Isi warna dasar terakota minimalis (dominan ROOF_BASE; sisi kanan teduh 1 tingkat ROOF_DARK)
    # Tentukan sisi teduh kanan (di kanan garis rusuk sr->apex & nr->apex) secara bersih
    for (x, y) in dome_mask:
        # Di kanan rusuk se/ne (side_right & back_right): ROOF_DARK, selainnya ROOF_BASE polos!
        in_right_shade = False
        # Cek apakah di dalam segitiga (apex, sr, se), (apex, se, ne), atau (apex, ne, nr)
        for a_k, b_k in (("se", "ne"), ("ne", "nr")):
            wa, wb, wc = _barycentric(
                float(x), float(y),
                ax, ay,
                float(rings[4][a_k][0]), float(rings[4][a_k][1]),
                float(rings[4][b_k][0]), float(rings[4][b_k][1]),
            )
            if wa >= -0.01 and wb >= -0.01 and wc >= -0.01:
                in_right_shade = True
                break
        px[x, y] = ROOF_DARK if in_right_shade else ROOF_BASE

    def draw_sym_seg(
        p0: tuple[int, int],
        p1: tuple[int, int],
        col_left: tuple[int, int, int, int],
        col_right: tuple[int, int, int, int] | None = None,
    ) -> None:
        """Gambar segmen di sisi kiri dan cermin eksaknya (235-x, y) di sisi kanan."""
        if col_right is None:
            col_right = col_left
        for lx, ly in _bresenham(p0[0], p0[1], p1[0], p1[1]):
            if (lx, ly) in dome_mask:
                px[lx, ly] = col_left
            rx = MIRROR_SUM - lx
            if (rx, ly) in dome_mask:
                px[rx, ly] = col_right

    def lerp_pt(a: tuple[int, int], b: tuple[int, int], f: float) -> tuple[int, int]:
        return (int(round(a[0] + (b[0] - a[0]) * f)), int(round(a[1] + (b[1] - a[1]) * f)))

    # 3. Gambar 8 rusuk oktagonal (hip) simetris dari cincin-1 ke cincin-4 (ROOF_SHAD halus)
    for k_l in ("nl", "nw", "sw", "sl"):
        draw_sym_seg(rings[1][k_l], rings[4][k_l], ROOF_SHAD, ROOF_SHAD)

    # 4. Gambar sela vertikal antar-genteng (ROOF_SHAD) yang 100% simetris, rata ukuran, &
    #    menempel tepat dari garis cincin atas sampai garis cincin bawah (0 garis putus!)
    # - Bidang front (baris 2: 3 genteng @ ~13px, baris 3: 5 genteng @ ~11px -> staggered & simetris!)
    front_dividers: dict[int, tuple[float, ...]] = {
        2: (1.0 / 3.0,),          # cermin otomatis menghasilkan 2/3 -> 3 genteng simetris
        3: (0.20, 0.40),          # cermin otomatis menghasilkan 0.60, 0.80 -> 5 genteng simetris
    }
    for r_i, fracs in front_dividers.items():
        for f in fracs:
            p_top = lerp_pt(rings[r_i]["sl"], rings[r_i]["sr"], f)
            p_bot = lerp_pt(rings[r_i + 1]["sl"], rings[r_i + 1]["sr"], f)
            draw_sym_seg(p_top, p_bot, ROOF_SHAD, ROOF_SHAD)

    # - Bidang front_left & front_right (baris 2: 2 genteng @ ~12px, baris 3: 3 genteng @ ~11px)
    fl_dividers: dict[int, tuple[float, ...]] = {
        2: (0.50,),
        3: (1.0 / 3.0, 2.0 / 3.0),
    }
    for r_i, fracs in fl_dividers.items():
        for f in fracs:
            p_top = lerp_pt(rings[r_i]["sw"], rings[r_i]["sl"], f)
            p_bot = lerp_pt(rings[r_i + 1]["sw"], rings[r_i + 1]["sl"], f)
            draw_sym_seg(p_top, p_bot, ROOF_SHAD, ROOF_SHAD)

    # - Bidang side_left & side_right (baris 2: 2 genteng @ ~8px, baris 3: 3 genteng @ ~9px)
    side_dividers: dict[int, tuple[float, ...]] = {
        2: (0.50,),
        3: (1.0 / 3.0, 2.0 / 3.0),
    }
    for r_i, fracs in side_dividers.items():
        for f in fracs:
            p_top = lerp_pt(rings[r_i]["nw"], rings[r_i]["sw"], f)
            p_bot = lerp_pt(rings[r_i + 1]["nw"], rings[r_i + 1]["sw"], f)
            draw_sym_seg(p_top, p_bot, ROOF_SHAD, ROOF_SHAD)

    # - Bidang back_left & back_right (baris 3 saja: 2 genteng lega @ ~15px)
    p_bl_top = lerp_pt(rings[3]["nl"], rings[3]["nw"], 0.50)
    p_bl_bot = lerp_pt(rings[4]["nl"], rings[4]["nw"], 0.50)
    draw_sym_seg(p_bl_top, p_bl_bot, ROOF_SHAD, ROOF_SHAD)

    # 5. Gambar bibir highlight tipis tepat 1px di sisi dalam tiap cincin (k=1..4)
    #    - front (sl->sr): geser (0, -1)
    #    - front_left (sw->sl): geser (0, -1) & cerminkan ke front_right
    #    - side_left (nw->sw): geser (+1, 0) & cerminkan ke side_right (ROOF_LIP)
    for k in (1, 2, 3, 4):
        r = rings[k]
        # front (horizontal)
        y_hi = r["sl"][1] - 1
        for x in range(r["sl"][0] + 1, r["sr"][0]):
            if (x, y_hi) in dome_mask and px[x, y_hi] != ROOF_SHAD:
                px[x, y_hi] = ROOF_HI
        # front_left & cermin front_right
        for lx, ly in _bresenham(r["sw"][0], r["sw"][1], r["sl"][0], r["sl"][1]):
            if (lx, ly - 1) in dome_mask and px[lx, ly - 1] != ROOF_SHAD:
                px[lx, ly - 1] = ROOF_HI
            rx = MIRROR_SUM - lx
            if (rx, ly - 1) in dome_mask and px[rx, ly - 1] != ROOF_SHAD:
                px[rx, ly - 1] = ROOF_HI
        # side_left (ROOF_HI) & cermin side_right (ROOF_LIP karena sisi teduh)
        for lx, ly in _bresenham(r["nw"][0], r["nw"][1], r["sw"][0], r["sw"][1]):
            if (lx + 1, ly) in dome_mask and px[lx + 1, ly] != ROOF_SHAD:
                px[lx + 1, ly] = ROOF_HI
            rx = MIRROR_SUM - (lx + 1)
            if (rx, ly) in dome_mask and px[rx, ly] != ROOF_SHAD:
                px[rx, ly] = ROOF_LIP

    # 6. Gambar seluruh 4 cincin oktagonal (k=1..4) UTUH 360° dengan DARK_BRN (100% menyambung & simetris!)
    for k in (1, 2, 3, 4):
        r = rings[k]
        # Sisi horizontal depan (sl -> sr) & belakang (nl -> nr)
        for x in range(r["sl"][0], r["sr"][0] + 1):
            if (x, r["sl"][1]) in dome_mask:
                px[x, r["sl"][1]] = DARK_BRN
        for x in range(r["nl"][0], r["nr"][0] + 1):
            if (x, r["nl"][1]) in dome_mask:
                px[x, r["nl"][1]] = DARK_BRN
        # 3 pasang sisi miring/vertikal kiri & cermin kanannya
        draw_sym_seg(r["nl"], r["nw"], DARK_BRN, DARK_BRN)
        draw_sym_seg(r["nw"], r["sw"], DARK_BRN, DARK_BRN)
        draw_sym_seg(r["sw"], r["sl"], DARK_BRN, DARK_BRN)

    # Lis papan kayu cucuran oktagonal tipis (2px) tepat di bawah tepi cucuran depan/kiri/kanan
    for x in range(58, 178):
        if x < 87:
            yb = int(round(65.0 + (x - 58.0) * (24.0 / 29.0)))
            f_col = WOOD_MID
        elif x <= 148:
            yb = 89
            f_col = WOOD_SH
        else:
            yb = int(round(89.0 - (x - 148.0) * (24.0 / 29.0)))
            f_col = WOOD_DK
        if yb + 2 < 258:
            px[x, yb] = DARK_BRN
            px[x, yb + 1] = f_col if (59 <= x <= 176) else DARK_BRN
            px[x, yb + 2] = DARK_BRN


def draw_left_shed_roof(px) -> None:
    """Gambar atap miring gudang kiri terakota 100% hand-crafted (x=1..50, tinggi 55px = 5 baris x 11px)
    bebas masker AI `orig_px`: jajaran genjang rapi dengan outline DARK_BRN utuh di ke-4 sisi,
    genteng 11x11 minimalis polos ROOF_BASE + bibir 1px ROOF_HI + sela vertikal ROOF_SHAD.
    """
    x_left, x_right = 1, 50
    rh = 11
    tw = 11
    n_rows = 5
    total_h = rh * n_rows  # 55px tepat

    def y_top_at(x: int) -> int:
        # Naik mulus 7px sepanjang 49px (1px tiap 7px ke kanan -> paralel perspektif gudang kiri!)
        return 115 - ((x - x_left) // 7)

    for x in range(x_left, x_right + 1):
        yt = y_top_at(x)
        yb = yt + total_h
        for y in range(yt, yb + 1):
            # Outline luar 1px DARK_BRN tajam & kontinu di keempat sisi
            if x in (x_left, x_right) or y in (yt, yb):
                px[x, y] = DARK_BRN
                continue

            dy = y - yt - 1  # 0 .. 53
            row_idx = min(n_rows - 1, dy // rh)
            ly = dy % rh
            off = (row_idx % 2) * 5
            lx = (x - x_left + off) % tw

            if ly == rh - 1 and row_idx < n_rows - 1:
                px[x, y] = DARK_BRN
            elif ly == rh - 2 or (row_idx == n_rows - 1 and y == yb - 1):
                px[x, y] = ROOF_SHAD if lx == tw - 1 else ROOF_HI
            elif lx == tw - 1:
                px[x, y] = ROOF_SHAD
            else:
                px[x, y] = ROOF_BASE


def draw_rotor_dormer(px) -> None:
    """Gambar layer `Dormer` mandiri (x=96..138, y=47..105): atap pelana terakota minimalis bergaya HouseCottage
    + dinding gable plester krem berangka oak + poros kayu/besi tepat di (115, 94).
    """
    cx_d = 117
    for y in range(47, 89):
        for x in range(96, 139):
            dist = abs(x - cx_d)
            y_top = 47 + dist
            y_bot = 68 + dist
            if y < y_top or y > y_bot:
                continue
            if y in (y_top, y_bot) or x in (96, 138):
                px[x, y] = DARK_BRN
            elif 115 <= x <= 119 and y <= 68:
                # Balok ridge oak ramping 3px isi + 1px outline
                if x in (115, 119) or y in (47, 68):
                    px[x, y] = DARK_BRN
                elif x == 116:
                    px[x, y] = WOOD_HI if y <= 55 else WOOD_LT
                elif x == 117:
                    px[x, y] = WOOD_LT if y <= 55 else WOOD_MID
                else:
                    px[x, y] = WOOD_SH
            else:
                # Genteng minimalis paralel 45° (lega, dominan ROOF_BASE, sela lembut ROOF_SHAD)
                d_wing = (114 - x) if x < 115 else (x - 120)
                col_i = d_wing // 9
                lx = d_wing % 9
                y_al = y - (48 + d_wing)
                row_i = y_al // 10
                ly = y_al % 10
                if lx == 8:
                    px[x, y] = ROOF_SHAD if y < y_bot - 1 else DARK_BRN
                elif ly == 9:
                    px[x, y] = DARK_BRN
                elif ly == 8:
                    px[x, y] = ROOF_HI if x < 115 else ROOF_LIP
                else:
                    is_dk = ((col_i + row_i) % 4 == 2)
                    px[x, y] = ROOF_DARK if is_dk else ROOF_BASE

    # Dinding gable plester krem + rangka kayu oak rapi
    for y in range(69, 102):
        for x in range(102, 133):
            dist = abs(x - cx_d)
            if y < 69 + dist:
                continue
            if y == 69 + dist or y == 101 or x in (102, 132):
                px[x, y] = DARK_BRN
            elif y <= 71 + dist:
                px[x, y] = PLASTER_SH  # bayangan cucuran 45°
            elif x in (103, 104, 130, 131):
                px[x, y] = WOOD_LT if x in (103, 130) else WOOD_SH
            elif y in (81, 82, 83):
                # Balok ambang horizontal atas di atas poros
                px[x, y] = DARK_BRN if y in (81, 83) else WOOD_MID
            elif y in (99, 100):
                px[x, y] = WOOD_MID if y == 99 else WOOD_SH
            elif 115 <= x <= 119 and y <= 81:
                px[x, y] = DARK_BRN if x in (115, 119) else (WOOD_LT if x == 116 else (WOOD_MID if x == 117 else WOOD_SH))
            else:
                px[x, y] = PLASTER_BASE

    # Poros kayu & ring besi tepat di (115, 94) (HARUS presisi untuk WindmillRotor!)
    hub_cx, hub_cy = 115, 94
    for y in range(84, 106):
        for x in range(106, 126):
            d2 = (x - hub_cx) ** 2 + (y - hub_cy) ** 2
            if d2 <= 82:
                if d2 >= 62:
                    px[x, y] = INK
                elif d2 >= 36:
                    px[x, y] = IRON_LT if y < hub_cy else IRON_DK
                else:
                    px[x, y] = WOOD_SH
    for y in range(89, 104):
        for x in range(110, 121):
            d2_top = (x - hub_cx) ** 2 + (y - hub_cy) ** 2
            d2_bot = (x - hub_cx) ** 2 + (y - 99) ** 2
            if d2_top <= 25 or d2_bot <= 25 or (94 <= y <= 99 and 111 <= x <= 119):
                if x in (111, 119) or (y < 94 and d2_top >= 17) or (y > 99 and d2_bot >= 17):
                    px[x, y] = INK
                elif y >= 98:
                    px[x, y] = WOOD_SH if x >= 115 else WOOD_MID
                else:
                    px[x, y] = WOOD_HI if x <= 114 else WOOD_LT


def draw_weathervane(px) -> None:
    """Gambar ulang penunjuk angin kuningan/emas bersih di puncak kubah (x=106..131, y=0..23)
    tanpa melubangi puncak kubah terakota di sekitarnya!
    """
    for y in range(0, 15):
        for x in range(104, 134):
            px[x, y] = (0, 0, 0, 0)

    # Kubah alas finial emas (x=111..123, y=15..23)
    for y in range(15, 24):
        hw = min(6, (y - 14))
        for x in range(117 - hw, 117 + hw + 1):
            if y in (15, 23) or x in (117 - hw, 117 + hw):
                px[x, y] = INK
            elif x <= 116:
                px[x, y] = GOLD_HI if y <= 19 else GOLD_MID
            else:
                px[x, y] = GOLD_MID if y <= 19 else GOLD_SH

    # Tiang vertikal (x=116..118, y=1..15)
    for y in range(1, 16):
        px[116, y] = INK
        px[117, y] = GOLD_HI if y <= 8 else GOLD_MID
        px[118, y] = INK
    px[117, 0] = INK

    # Panah kiri (x=107..116, y=6..11)
    for x in range(108, 116):
        px[x, 7] = INK
        px[x, 8] = GOLD_HI
        px[x, 9] = GOLD_SH
        px[x, 10] = INK
    for (ax, ay, ac) in [
        (107, 8, INK), (108, 6, INK), (109, 6, INK), (109, 7, GOLD_HI),
        (108, 10, INK), (109, 10, INK), (109, 9, GOLD_MID), (110, 5, INK), (110, 11, INK),
    ]:
        px[ax, ay] = ac

    # Bendera kanan merah-terakota & emas (x=119..129, y=3..11)
    for y in range(3, 12):
        rx = 128 if y in (6, 7, 8) else 129
        for x in range(119, rx + 1):
            if y in (3, 11) or x == rx:
                px[x, y] = INK
            elif y == 4:
                px[x, y] = GOLD_HI
            elif y <= 8:
                px[x, y] = ROOF_HI if x <= 123 else ROOF_BASE
            else:
                px[x, y] = ROOF_DARK


def draw_pulley_crane(px) -> None:
    """Gambar ulang derek katrol kayu & kait besi di kanan atas menara (x=176..197, y=67..109)."""
    for y in range(66, 112):
        for x in range(177, 200):
            px[x, y] = (0, 0, 0, 0)

    # Balok derek horizontal (x=177..196, y=68..74)
    fill_rect(px, 177, 68, 196, 74, WOOD_MID)
    draw_rect_outline(px, 177, 68, 196, 74, DARK_BRN)
    for x in range(178, 196):
        px[x, 69] = WOOD_LT
        px[x, 72] = WOOD_SH
        px[x, 73] = WOOD_DEEP

    # Sokong diagonal kecil (x=177..185, y=75..83)
    for s in range(8):
        px[177 + s, 82 - s] = DARK_BRN
        px[177 + s, 81 - s] = WOOD_SH
        px[177 + s, 80 - s] = WOOD_MID
        px[177 + s, 79 - s] = DARK_BRN

    # Roda katrol besi (cx=189, cy=79, r=4)
    for y in range(75, 84):
        for x in range(185, 194):
            d2 = (x - 189) ** 2 + (y - 79) ** 2
            if d2 <= 18:
                if d2 >= 11:
                    px[x, y] = INK
                elif d2 <= 2:
                    px[x, y] = GOLD_MID
                else:
                    px[x, y] = IRON_LT if x <= 189 else IRON_DK

    # Tali katrol krem (x=191..192, y=80..100) + kait besi bawah (y=101..108)
    for y in range(80, 102):
        px[191, y] = INK
        px[192, y] = PLASTER_BASE if y % 2 == 0 else PLASTER_SH
        px[193, y] = INK
    # Kait besi melengkung
    for (hx, hy, hc) in [
        (191, 102, IRON_LT), (192, 102, IRON_DK), (193, 102, INK),
        (190, 103, INK), (191, 103, IRON_LT), (192, 103, IRON_DK), (193, 103, INK),
        (190, 104, INK), (191, 104, IRON_DK), (193, 104, IRON_LT), (194, 104, INK),
        (190, 105, INK), (191, 105, IRON_LT), (192, 105, IRON_LT), (193, 105, IRON_DK), (194, 105, INK),
        (191, 106, INK), (192, 106, INK), (193, 106, INK),
    ]:
        px[hx, hy] = hc


def draw_flour_sacks_and_crate(px) -> None:
    """Gambar ulang tumpukan karung tepung & peti kayu oak cel-shaded hand-crafted (x=44..85, y=214..255)."""
    # Bersihkan area karung & peti lama di luar batu (x=43..74, y=220..256)
    for y in range(224, 257):
        for x in range(43, 85):
            if y < 232 and x >= 76:
                continue
            px[x, y] = (0, 0, 0, 0)

    # 1. Tumpukan 3 karung tepung miring empuk di kiri (x=45..70, y=218..244)
    def draw_flat_sack(x0: int, y0: int, w: int = 20, h: int = 10) -> None:
        for dy in range(h):
            y = y0 + dy
            inset = 2 if dy in (0, h - 1) else (1 if dy in (1, h - 2) else 0)
            # Sedikit miring ke kanan bawah mengikuti perspektif oktagonal
            shift = dy // 3
            lx = x0 + inset + shift
            rx = x0 + w - 1 - inset + shift
            for x in range(lx, rx + 1):
                if dy in (0, h - 1) or x in (lx, rx):
                    px[x, y] = INK
                elif dy <= 2:
                    px[x, y] = PLASTER_HI if x <= lx + w // 2 else PLASTER_BASE
                elif dy <= 5:
                    px[x, y] = PLASTER_BASE if x <= lx + (w * 2) // 3 else PLASTER_SH
                elif dy <= 7:
                    px[x, y] = PLASTER_SH if x <= lx + w // 2 else STONE_LT
                else:
                    px[x, y] = STONE_MID
        # Jahitan ikatan tengah karung
        mx = x0 + w // 2
        px[mx, y0 + 2] = STONE_LT
        px[mx + 1, y0 + 3] = STONE_LT
        px[mx + 2, y0 + 4] = STONE_MID

    draw_flat_sack(45, 233, w=20, h=10)
    draw_flat_sack(46, 225, w=20, h=10)
    draw_flat_sack(48, 217, w=20, h=10)

    # 2. Peti papan kayu oak kokoh (x=64..84, y=232..255)
    fill_rect(px, 64, 232, 84, 255, WOOD_MID)
    draw_rect_outline(px, 64, 232, 84, 255, DARK_BRN)
    # 4 papan horizontal peti + rangka vertikal kiri/kanan
    for y in range(233, 255):
        px[65, y] = WOOD_LT
        px[66, y] = WOOD_MID
        px[67, y] = WOOD_DK
        px[81, y] = WOOD_DK
        px[82, y] = WOOD_SH
        px[83, y] = WOOD_DEEP
    for py in (238, 244, 250):
        for x in range(68, 81):
            px[x, py] = WOOD_DK
            if py + 1 <= 254:
                px[x, py + 1] = WOOD_LT
    for x in range(65, 84):
        px[x, 233] = WOOD_HI
        px[x, 254] = WOOD_DEEP
    # Paku sudut peti
    for (nx, ny) in [(66, 235), (82, 235), (66, 252), (82, 252)]:
        px[nx, ny] = INK

    # 3. Karung tepung terikat empuk bertengger di atas peti (x=65..84, y=222..234)
    draw_flat_sack(65, 223, w=19, h=11)
    # Tali silang rapi di atas karung peti
    for k in range(5):
        px[72 + k, 225 + k // 2] = WOOD_DK
        px[76 - k // 2, 225 + k] = WOOD_DK


def draw_angled_gothic_window_pair(
    px,
    cx_left: int = 73,
    top_y: int = 86,
    bot_y: int = 107,
    half_w: int = 4,
    slope: float = 14.0 / 29.0,
    mirror_sum: int = 235,
) -> None:
    """Gambar sepasang jendela Gotik menghadap miring perspektif 3/4 pada dinding oktagonal kiri & kanan:
    - Garis vertikal kusen & palang tetap lurus vertikal (perspektif arsitektur sejati).
    - Ambang bawah, palang tengah, & lengkung atas miring paralel sejajar kemiringan dinding (`slope`).
    - Sisi kanan adalah cermin eksak `mirror_sum - x` dari sisi kiri (100% simetris!).
    """
    arch_h = max(5, half_w + 2)
    arch_base_y = top_y + arch_h
    mid_ly = (arch_base_y + bot_y - 2) // 2

    def put_sym(lx: int, y: int, col: tuple[int, int, int, int]) -> None:
        px[lx, y] = col
        px[mirror_sum - lx, y] = col

    # 1. Badan jendela + lengkung Gotik dengan vertical shear per kolom x
    for ly in range(top_y, bot_y + 1):
        if ly < arch_base_y:
            t = (ly - top_y) / max(1.0, float(arch_h))
            hw = int(round(half_w * math.sqrt(max(0.0, t))))
        else:
            hw = half_w

        for dx in range(-hw - 2, hw + 3):
            lx = cx_left + dx
            y = ly + int(round(dx * slope))
            if dx in (-hw - 2, hw + 2) or (ly == top_y and -hw - 1 <= dx <= hw + 1):
                put_sym(lx, y, DARK_BRN)
            elif dx in (-hw - 1, hw + 1) or ly == top_y + 1:
                put_sym(lx, y, WOOD_MID)
            elif dx in (-hw, hw) or ly == top_y + 2:
                put_sym(lx, y, DARK_BRN)
            else:
                # Kaca biru 4 warna dengan kilau diagonal bersih
                rel_x = dx + hw
                rel_y = ly - top_y
                if ly <= top_y + 3:
                    col = GLASS_DK
                elif ly == bot_y - 2:
                    col = GLASS_LT
                else:
                    diag = rel_x + rel_y
                    if diag % 8 in (3, 4) and ly < bot_y - 3:
                        col = GLASS_HI if (rel_y < (bot_y - top_y) * 0.65) else GLASS_LT
                    elif diag % 8 == 5 and ly < bot_y - 4:
                        col = GLASS_LT
                    else:
                        col = GLASS_MID
                put_sym(lx, y, col)

    # 2. Palang kayu vertikal tengah (lurus vertikal) & horizontal tengah (miring sejajar dinding!)
    for ly in range(top_y + 3, bot_y - 1):
        put_sym(cx_left, ly, DARK_BRN)
    for dx in range(-half_w + 1, half_w):
        lx = cx_left + dx
        y = mid_ly + int(round(dx * slope))
        put_sym(lx, y, DARK_BRN)
        put_sym(lx, y + 1, WOOD_MID)

    # 3. Ambang jendela kayu miring sejajar dinding (sedikit lebih lebar 1px di tiap ujung)
    for dx in range(-half_w - 2, half_w + 3):
        lx = cx_left + dx
        yb = bot_y + int(round(dx * slope))
        is_end = dx in (-half_w - 2, half_w + 2)
        put_sym(lx, yb - 1, DARK_BRN if is_end else WOOD_MID)
        put_sym(lx, yb, DARK_BRN if is_end else WOOD_LT)
        put_sym(lx, yb + 1, DARK_BRN)


def draw_clean_body(px) -> None:
    """Gambar layer `Body` flat bersih & 100% simetris (poros cx=117.5, x=56..179, y=67..174):
    - Warna tembok krem polos rata (`PLASTER_BASE`) apa adanya di seluruh 3 bidang tanpa shading gelap
      maupun bayangan kontak berlebihan.
    - Seluruh rangka kayu (4 tiang vertikal, balok sabuk miring/horizontal, sepasang *brace* diagonal 45°,
      dan kusen 3 jendela) memakai warna kayu seragam & rapi kiri-kanan (`DARK_BRN` outline + `WOOD_MID`
      utama + `WOOD_LT` tepi rapi).
    """
    MIRROR_SUM = 235

    # Garis bawah dinding menara (simetris x <-> 235-x, masuk 4px ke balik pegangan atas balkon agar 0 celah!)
    def y_wall_bot(x: int) -> int:
        lx = min(x, MIRROR_SUM - x)
        if lx < 87:
            return int(round(139.0 + (lx - 40.0) * (31.0 / 47.0))) + 4
        return 174

    # Garis atas dinding menara (simetris x <-> 235-x, masuk 2px di balik lis cucuran kubah atap!)
    def y_wall_top(x: int) -> int:
        lx = min(x, MIRROR_SUM - x)
        if lx < 87:
            return int(round(65.0 + (lx - 58.0) * (24.0 / 29.0)))
        return 89

    # 1. Isi tembok plester krem polos rata apa adanya di semua 3 bidang (tanpa shading gelap!)
    for x in range(60, 176):
        yt = y_wall_top(x)
        yb = y_wall_bot(x)
        for y in range(yt, yb + 1):
            px[x, y] = PLASTER_BASE

    # 2. Balok sabuk kayu horizontal & miring (Bresenham simetris rapi, tebal seragam 3px isi + 1px outline)
    #    - Bagian depan horizontal (x=87..148, y=124..128)
    for x in range(87, 149):
        px[x, 124] = DARK_BRN
        px[x, 125] = WOOD_LT
        px[x, 126] = WOOD_MID
        px[x, 127] = WOOD_MID
        px[x, 128] = DARK_BRN
    #    - Bagian miring kiri (58, 112) -> (87, 126) & cermin eksak di kanan (235-x)
    belt_pts = _bresenham(58, 112, 87, 126)
    belt_y_by_x: dict[int, int] = {}
    for bx, by in belt_pts:
        belt_y_by_x[bx] = by
    for lx, ym in belt_y_by_x.items():
        for tx in (lx, MIRROR_SUM - lx):
            px[tx, ym - 2] = DARK_BRN
            px[tx, ym - 1] = WOOD_LT
            px[tx, ym] = WOOD_MID
            px[tx, ym + 1] = WOOD_MID
            px[tx, ym + 2] = DARK_BRN

    # 3. Sepasang siku penyangga kayu diagonal 45° (brace) rapi & seragam di sudut atas bidang depan bawah
    for step in range(8):
        bx_l = 91 + step
        by = 136 - step
        for tx in (bx_l, MIRROR_SUM - bx_l):
            px[tx, by + 1] = DARK_BRN
            px[tx, by] = WOOD_MID
            px[tx, by - 1] = WOOD_MID
            px[tx, by - 2] = WOOD_LT if step > 0 else DARK_BRN
            if by - 3 >= 129:
                px[tx, by - 3] = DARK_BRN

    # 4. 4 Tiang kayu oak vertikal sudut oktagonal rapi & seragam (5px isi polos + 1px outline kiri/kanan)
    posts = [
        (59, 67, 155),
        (87, 89, 174),
        (148, 89, 174),
        (176, 67, 155),
    ]
    for cx_p, y0, y1 in posts:
        for y in range(y0, y1 + 1):
            for dx in range(-3, 4):
                x = cx_p + dx
                if not (56 <= x <= 179):
                    continue
                if dx in (-3, 3):
                    px[x, y] = DARK_BRN
                elif dx == -2:
                    px[x, y] = WOOD_LT
                else:
                    px[x, y] = WOOD_MID

    # 5. 3 Jendela Gotik berkaca biru 4 warna:
    #    - Tengah bawah: menghadap lurus ke depan, poros simetris 117.5
    #    - Samping kiri & kanan: menghadap miring perspektif 3/4 sejajar dinding oktagonal (cx=73 & 162)
    draw_gothic_window(px, cx=117.5, top_y=135, bot_y=164, half_w=8)
    draw_angled_gothic_window_pair(px, cx_left=73, top_y=86, bot_y=107, half_w=4, slope=14.0 / 29.0)


def draw_clean_balcony(px) -> None:
    """Gambar layer `Balcony` 100% hand-crafted cel-shaded (x=37..197, y=88..190) memakai tepat 6 warna
    kayu hangat seragam dengan `HouseCottage`/`HouseArka FrontRailing` (<= 7 warna):
      1. DARK_BRN (#360501)  — outline 1px tajam
      2. WOOD_DEEP (#5d2214) — bayangan dalam celah baluster & kontak dinding kanan
      3. WOOD_DK (#673827)   — bayangan kayu, sela papan lantai, sisi kanan teduh
      4. WOOD_MID (#9d5532)  — warna dasar kayu oak utama
      5. BAL_LT (#d56f4d)    — permukaan kayu terkena cahaya hangat
      6. BAL_HI (#e39163)    — sorotan teratas pegangan, topi tiang, & tepi kiri baluster
    """
    BAL_HI = ROOF_HI    # #e39163 (identik sorotan pagar HouseCottage & HouseArka)
    BAL_LT = ROOF_LIP   # #d56f4d (identik sisi terang pagar HouseCottage & HouseArka)
    BAL_MID = WOOD_MID  # #9d5532
    BAL_DK = WOOD_DK    # #673827
    BAL_DEEP = WOOD_DEEP  # #5d2214

    def y_rail_top(x: int) -> int:
        if x < 86:
            return int(round(139.0 + (x - 40.0) * (31.0 / 46.0)))
        if x <= 150:
            return 170
        return int(round(170.0 - (x - 150.0) * (31.0 / 46.0)))

    # ------------------------------------------------------------------
    # 1. Lantai Dek Galeri Datar (kiri x=41..56, kanan x=179..193) — papan kayu polos utuh (tanpa pola bata!)
    # ------------------------------------------------------------------
    for x in range(41, 57):
        yf_top = int(round(111.0 - (x - 41.0) * 0.58))
        yf_bot = y_rail_top(x) + 6
        for y in range(yf_top, yf_bot + 1):
            plank_ly = y % 5
            if y == yf_top:
                px[x, y] = BAL_DK
            elif x >= 55:
                px[x, y] = BAL_DEEP  # bayangan kontak dinding menara
            elif x == 54:
                px[x, y] = BAL_DK
            elif plank_ly == 0:
                px[x, y] = BAL_DK    # garis sambungan papan lantai datar utuh
            elif plank_ly == 1 and x <= 48:
                px[x, y] = BAL_LT    # kilau lembut sisi luar dek terkena cahaya
            else:
                px[x, y] = BAL_MID   # nada kayu oak tenang ala PorchFloor HouseCottage

    # Pagar belakang miring kiri (TERBUKA: (40, 99) -> (57, 89))
    for bx in (47, 53):
        yt = int(round(99.0 - (bx - 40.0) * (10.0 / 17.0)))
        yb = int(round(111.0 - (bx - 41.0) * 0.58)) + 1
        for y in range(yt + 3, yb + 1):
            px[bx - 1, y] = DARK_BRN
            px[bx, y] = BAL_LT if y > yt + 3 else BAL_DK
            px[bx + 1, y] = BAL_MID if y > yt + 3 else BAL_DK
            px[bx + 2, y] = DARK_BRN
    for x in range(40, 58):
        yt = int(round(99.0 - (x - 40.0) * (10.0 / 17.0)))
        px[x, yt - 1] = DARK_BRN
        px[x, yt] = BAL_HI
        px[x, yt + 1] = BAL_LT
        px[x, yt + 2] = BAL_MID
        px[x, yt + 3] = DARK_BRN

    # Lantai dek kanan datar teduh (x=179..193) — papan kayu polos utuh teduh
    for x in range(179, 194):
        yf_top = int(round(111.0 + (x - 179.0) * 0.58))
        yf_bot = y_rail_top(x) + 6
        for y in range(yf_top, yf_bot + 1):
            plank_ly = y % 5
            if y == yf_top:
                px[x, y] = BAL_DEEP
            elif x <= 180:
                px[x, y] = BAL_DEEP  # bayangan kontak dinding kanan
            elif x == 181:
                px[x, y] = BAL_DEEP if plank_ly == 0 else BAL_DK
            elif plank_ly == 0:
                px[x, y] = BAL_DEEP  # garis sambungan papan teduh
            elif plank_ly == 1 and x >= 186:
                px[x, y] = BAL_MID   # sorotan halus dekat tepi luar
            else:
                px[x, y] = BAL_DK    # lantai teduh bersih

    # Pagar belakang miring kanan (TERBUKA: (178, 100) -> (194, 111), lega di bawah kait derek)
    for bx in (183, 189):
        yt = int(round(100.0 + (bx - 178.0) * (11.0 / 16.0)))
        yb = int(round(111.0 + (bx - 179.0) * 0.58)) + 1
        for y in range(yt + 3, yb + 1):
            px[bx - 1, y] = DARK_BRN
            px[bx, y] = BAL_MID if y > yt + 3 else BAL_DEEP
            px[bx + 1, y] = BAL_DK if y > yt + 3 else BAL_DEEP
            px[bx + 2, y] = DARK_BRN
    for x in range(178, 195):
        yt = int(round(100.0 + (x - 178.0) * (11.0 / 16.0)))
        px[x, yt - 1] = DARK_BRN
        px[x, yt] = BAL_LT
        px[x, yt + 1] = BAL_MID
        px[x, yt + 2] = BAL_DK
        px[x, yt + 3] = DARK_BRN

    # Lis pinggir lantai tipis (2px) yang tampak di balik pegangan atas sepanjang depan & diagonal
    for x in range(56, 180):
        yt = y_rail_top(x)
        side = "left" if x < 86 else ("front" if x <= 150 else "right")
        px[x, yt - 2] = BAL_DK if side != "right" else BAL_DEEP
        px[x, yt - 1] = BAL_LT if side != "right" else BAL_MID

    # Rel samping luar vertikal kiri (x=38..42, y=100..145) & kanan (x=192..196, y=112..145)
    for y in range(100, 146):
        px[38, y] = DARK_BRN
        px[39, y] = BAL_HI
        px[40, y] = BAL_LT
        px[41, y] = BAL_MID
        px[42, y] = DARK_BRN
    for y in range(112, 146):
        px[192, y] = DARK_BRN
        px[193, y] = BAL_LT
        px[194, y] = BAL_MID
        px[195, y] = BAL_DK
        px[196, y] = DARK_BRN

    # Topi bulat tiang sudut ala HouseCottage/HouseArka
    def draw_post_cap(cx: int, y_cap: int, lit: bool) -> None:
        for dx in range(-2, 3):
            px[cx + dx, y_cap] = DARK_BRN
        for dx in range(-3, 4):
            px[cx + dx, y_cap + 1] = DARK_BRN if dx in (-3, 3) else (BAL_HI if (lit and dx <= 1) else BAL_LT)
            px[cx + dx, y_cap + 2] = DARK_BRN if dx in (-3, 3) else (BAL_LT if (lit and dx <= 1) else BAL_MID)
            px[cx + dx, y_cap + 3] = DARK_BRN if dx in (-3, 3) else (BAL_MID if lit else BAL_DK)
            px[cx + dx, y_cap + 4] = DARK_BRN

    draw_post_cap(40, 95, lit=True)
    draw_post_cap(194, 108, lit=False)

    # ------------------------------------------------------------------
    # 2. Jalur Pagar Depan-Kiri, Depan-Datar, & Depan-Kanan (x=40..194)
    #    Ritme baluster lega ala HouseCottage/HouseArka (4 kiri, 5 depan, 4 kanan)!
    # ------------------------------------------------------------------
    bal_left = {49, 59, 69, 78}
    bal_front = {95, 106, 118, 130, 141}
    bal_right = {158, 167, 177, 186}

    def is_baluster_col(x: int) -> tuple[bool, int]:
        for bset in (bal_left, bal_front, bal_right):
            for bx in bset:
                if abs(x - bx) <= 2:
                    return (True, x - bx)
        return (False, 0)

    for x in range(40, 195):
        yt = y_rail_top(x)
        side = "left" if x < 86 else ("front" if x <= 150 else "right")
        if side in ("left", "front"):
            c_hi, c_lt, c_mid, c_dk = BAL_HI, BAL_LT, BAL_MID, BAL_DK
        else:
            c_hi, c_lt, c_mid, c_dk = BAL_LT, BAL_MID, BAL_DK, BAL_DEEP

        # A. Pegangan atas hangat cerah (5px: yt .. yt+4)
        px[x, yt] = DARK_BRN
        px[x, yt + 1] = c_hi
        px[x, yt + 2] = c_lt
        px[x, yt + 3] = c_mid if side != "right" else c_dk
        px[x, yt + 4] = DARK_BRN

        # B. Zona Baluster (10px: yt+5 .. yt+14)
        in_bal, b_dx = is_baluster_col(x)
        for dy in range(5, 15):
            y = yt + dy
            if in_bal:
                if b_dx in (-2, 2):
                    px[x, y] = DARK_BRN
                elif dy == 5:
                    px[x, y] = c_dk  # bayangan di bawah pegangan atas
                elif dy == 14:
                    px[x, y] = c_dk
                elif b_dx == -1:
                    px[x, y] = c_hi  # tepi kiri terang ala HouseArka
                elif b_dx == 0:
                    px[x, y] = c_lt
                else:
                    px[x, y] = c_mid
            else:
                # Ruang celah dalam antar-baluster bersih (2 nada gelap saja, tidak ramai!)
                if dy <= 6:
                    px[x, y] = BAL_DEEP
                elif dy <= 12:
                    px[x, y] = BAL_DK if side != "right" else BAL_DEEP
                else:
                    px[x, y] = BAL_MID if side == "left" else BAL_DK

        # C. Balok Lis Dek Bawah (6px: yt+15 .. yt+20)
        px[x, yt + 15] = DARK_BRN
        px[x, yt + 16] = c_hi if side == "left" else c_lt
        px[x, yt + 17] = c_lt if side == "left" else c_mid
        px[x, yt + 18] = c_mid if side != "right" else c_dk
        px[x, yt + 19] = c_dk
        px[x, yt + 20] = DARK_BRN

    # ------------------------------------------------------------------
    # 3. 4 Tiang Sudut Utama Oktagonal Kokoh (seragam HouseCottage/HouseArka + goresan serat tipis)
    # ------------------------------------------------------------------
    corner_posts = [
        (40, 136, 159, True),   # Depan-kiri luar
        (86, 167, 190, True),   # Depan-kiri dalam
        (150, 167, 190, False), # Depan-kanan dalam
        (194, 136, 160, False), # Depan-kanan luar
    ]
    for cx, y0, y1, lit in corner_posts:
        for y in range(y0 + 3, y1 + 1):
            for dx in range(-3, 4):
                x = cx + dx
                if y == y1 or dx in (-3, 3):
                    px[x, y] = DARK_BRN
                elif dx == -2:
                    px[x, y] = BAL_HI if lit else BAL_LT
                elif dx in (-1, 0):
                    px[x, y] = BAL_LT if lit else BAL_MID
                elif dx == 1:
                    px[x, y] = BAL_MID if lit else BAL_DK
                else:
                    # Goresan serat kayu tipis tiap 4px (persis gaya tiang HouseCottage/HouseArka!)
                    px[x, y] = (BAL_DEEP if (y % 4 == 0) else BAL_DK) if not lit else (BAL_DK if (y % 4 == 0) else BAL_MID)
        draw_post_cap(cx, y0, lit=lit)


def build_windmill_layers(orig_wm: Image.Image) -> list[tuple[str, Image.Image]]:
    """Bangun 8 layer Aseprite INDEPENDEN & NON-DESTRUKTIF untuk Windmill (200x258):
    1. LeftShed     — Dinding plester, tiang kayu, jendela 2x2 kaca biru, & fondasi batu gudang kiri
    2. StoneBase    — Alas batu oktagonal menara UTUH (tanpa lubang di balik pintu & karung!)
    3. DoorAndSteps — Lengkung batu potong, pintu ganda kayu lengkung berengsel besi, & 2 anak tangga batu
    4. Body         — Badan menara atas plester krem, tiang/balok kayu oak, & 3 jendela Gotik kaca biru
    5. Balcony      — Dek & pagar balkon kayu oktagonal melingkar
    6. Roof         — Kubah atap oktagonal terakota UTUH (tanpa lubang!) + atap gudang kiri terakota
    7. Dormer       — Dormer poros depan terakota mandiri + poros kayu/besi tepat di (115, 94)
    8. Props        — Penunjuk angin emas, derek katrol kanan, & tumpukan karung tepung + peti kayu kiri
    """
    w, h = orig_wm.size
    assert (w, h) == (200, 258), f"Ukuran tak terduga: {(w, h)}"
    orig_px = orig_wm.load()

    # Kanvas remap dasar untuk mengambil struktur tiang & balkon asli dengan presisi 1:1
    remapped = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    rpx = remapped.load()
    for y in range(h):
        for x in range(w):
            if orig_px[x, y][3] < 128:
                continue
            rpx[x, y] = remap_non_roof_pixel(orig_px[x, y][:3], x, y)
    denoise_isolated(remapped, (36, 90, 199, 192))

    # ------------------------------------------------------------------
    # Layer 1: LeftShed (x=1..55, y=108..213) — 100% hand-crafted bersih:
    # atap terakota minimalis, dinding plester flat, tiang kayu oak rapi, jendela 2x2, & fondasi batu utuh
    # ------------------------------------------------------------------
    lyr_shed = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ps = lyr_shed.load()
    # Dinding plester gudang kiri flat bersih (selaras Body, masuk ke balik atap/balkon agar 0 celah!)
    fill_rect(ps, 12, 160, 55, 193, PLASTER_BASE)
    # Tiang kayu kiri 100% hand-crafted (seragam tiang Body: 5px isi + 1px outline DARK_BRN)
    for y in range(166, 194):
        ps[6, y] = DARK_BRN
        ps[7, y] = WOOD_LT
        ps[8, y] = WOOD_MID
        ps[9, y] = WOOD_MID
        ps[10, y] = WOOD_MID
        ps[11, y] = WOOD_MID
        ps[12, y] = DARK_BRN
    # Fondasi batu gudang kiri utuh (tanpa bolong di bawah!)
    draw_shed_stone_base(ps)
    # Jendela 2x2 kaca biru standar desa dengan kusen kayu seragam Body
    fill_rect(ps, 26, 174, 45, 192, DARK_BRN)
    fill_rect(ps, 27, 175, 44, 191, WOOD_MID)
    draw_blue_glass_pane(ps, 29, 177, 34, 182)
    draw_blue_glass_pane(ps, 37, 177, 42, 182)
    draw_blue_glass_pane(ps, 29, 185, 34, 189)
    draw_blue_glass_pane(ps, 37, 185, 42, 189)
    for y in range(176, 191):
        ps[35, y] = DARK_BRN
        ps[36, y] = WOOD_MID
    for x in range(28, 44):
        ps[x, 183] = DARK_BRN
        ps[x, 184] = WOOD_MID
    for x in range(25, 47):
        ps[x, 191] = WOOD_LT
        ps[x, 192] = WOOD_MID
        ps[x, 193] = DARK_BRN
    # Atap terakota gudang kiri 100% hand-crafted di atas dinding & tiang kiri (duduk di bawah Balcony!)
    draw_left_shed_roof(ps)

    # ------------------------------------------------------------------
    # Layer 2: StoneBase (x=52..193, y=154..242) — alas batu oktagonal UTUH menyambung mulus di kedua sudut!
    # ------------------------------------------------------------------
    lyr_stone = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_clean_stone_base(lyr_stone.load())

    # ------------------------------------------------------------------
    # Layer 3: DoorAndSteps (x=85..152, y=191..257) — lengkung batu, pintu ganda lengkung, & 2 anak tangga batu
    # ------------------------------------------------------------------
    lyr_door = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_arched_double_doors(lyr_door.load())

    # ------------------------------------------------------------------
    # Layer 4: Body (x=55..180, y=65..172) — menara plester krem, rangka kayu, & 3 jendela Gotik kaca biru
    # ------------------------------------------------------------------
    lyr_body = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_clean_body(lyr_body.load())

    # ------------------------------------------------------------------
    # Layer 5: Balcony (x=37..198, y=88..190) — dek kayu & pagar oktagonal melingkar 100% hand-crafted
    # ------------------------------------------------------------------
    lyr_bal = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_clean_balcony(lyr_bal.load())

    # ------------------------------------------------------------------
    # Layer 6: Roof — kubah atap oktagonal 3D terakota UTUH (tanpa takik/lubang!)
    # ------------------------------------------------------------------
    lyr_roof = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_dome_only(lyr_roof.load())

    # ------------------------------------------------------------------
    # Layer 7: Dormer — dormer poros depan mandiri (x=96..138, y=47..105)
    # ------------------------------------------------------------------
    lyr_dormer = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    draw_rotor_dormer(lyr_dormer.load())

    # ------------------------------------------------------------------
    # Layer 8: Props — penunjuk angin emas, derek katrol kanan, & karung tepung + peti kayu kiri
    # ------------------------------------------------------------------
    lyr_props = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    ppr = lyr_props.load()
    draw_weathervane(ppr)
    draw_pulley_crane(ppr)
    draw_flour_sacks_and_crate(ppr)

    return [
        ("LeftShed", lyr_shed),
        ("StoneBase", lyr_stone),
        ("DoorAndSteps", lyr_door),
        ("Body", lyr_body),
        ("Balcony", lyr_bal),
        ("Roof", lyr_roof),
        ("Dormer", lyr_dormer),
        ("Props", lyr_props),
    ]


def harmonize_blades(orig_blades: Image.Image) -> Image.Image:
    """Selaraskan palet 14 warna baling-baling 24-frame (5184x216) ke palet Desa Lumina."""
    remap = {
        (0x2E, 0x1E, 0x22): INK,
        (0xFC, 0xF4, 0xE0): PLASTER_HI,
        (0xEC, 0xDE, 0xC2): PLASTER_BASE,
        (0xD0, 0xBE, 0x9E): PLASTER_SH,
        (0xB2, 0x9E, 0x80): WOOD_HI,
        (0xC4, 0x8A, 0x56): WOOD_LT,
        (0xB0, 0x7A, 0x4C): WOOD_LT,
        (0x94, 0x60, 0x38): WOOD_MID,
        (0x72, 0x4A, 0x2E): WOOD_SH,
        (0x66, 0x40, 0x28): WOOD_DK,
        (0x7A, 0x7C, 0x8A): IRON_LT,
        (0x54, 0x54, 0x60): IRON_DK,
        (0x38, 0x36, 0x42): IRON_DK,
        (0xEE, 0xC2, 0x5C): GOLD_HI,
    }
    im = orig_blades.convert("RGBA").copy()
    px = im.load()
    w, h = im.size
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if a < 128:
                px[x, y] = (0, 0, 0, 0)
            else:
                px[x, y] = remap.get((r, g, b), (r, g, b, 255))
    return im


def save_aseprite_master(layer_images: list[tuple[str, Image.Image]], out_ase: Path) -> None:
    with tempfile.TemporaryDirectory(prefix="wm_ase_") as tmp:
        tmp_dir = Path(tmp)
        lua_lines = [
            "local spr = Sprite(200, 258, ColorMode.RGB)",
            "local pal = Palette(" + str(len(MASTER_PALETTE)) + ")",
        ]
        for idx, (r, g, b, a) in enumerate(MASTER_PALETTE):
            lua_lines.append(f"pal:setColor({idx}, Color{{ r={r}, g={g}, b={b}, a={a} }})")
        lua_lines.append("spr:setPalette(pal)")

        for i, (name, img) in enumerate(layer_images):
            png_path = tmp_dir / f"{i}_{name}.png"
            img.save(png_path, format="PNG")
            if i == 0:
                lua_lines.append("local lyr0 = spr.layers[1]")
                lua_lines.append(f'lyr0.name = "{name}"')
                lua_lines.append(f'local im0 = Image{{ fromFile="{png_path.as_posix()}" }}')
                lua_lines.append("spr:newCel(lyr0, 1, im0, Point(0, 0))")
            else:
                lua_lines.append("local lyr = spr:newLayer()")
                lua_lines.append(f'lyr.name = "{name}"')
                lua_lines.append(f'local im = Image{{ fromFile="{png_path.as_posix()}" }}')
                lua_lines.append("spr:newCel(lyr, 1, im, Point(0, 0))")

        lua_lines.append("for _, l in ipairs(spr.layers) do l.isVisible = true end")
        lua_lines.append(f'spr:saveAs("{out_ase.as_posix()}")')
        lua_lines.append("spr:close()")

        lua_file = tmp_dir / "build_wm.lua"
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

    orig_wm = Image.open(BACKUP_DIR / "sp_b_windmill.png").convert("RGBA")
    layers = build_windmill_layers(orig_wm)
    save_aseprite_master(layers, OUT_ASE)
    print(f"Master Aseprite tersimpan: {OUT_ASE.relative_to(ROOT)}")

    orig_blades = Image.open(BACKUP_DIR / "sp_b_blades_rot.png").convert("RGBA")
    blades = harmonize_blades(orig_blades)
    blades.save(OUT_BLD_DIR / "sp_b_blades_rot.png", format="PNG")
    print(f"Baling-baling terharmonisasi: sp_b_blades_rot.png ({blades.size[0]}x{blades.size[1]})")


if __name__ == "__main__":
    main()

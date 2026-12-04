#!/usr/bin/env python3
"""Membangun aset pixel-art untuk Ekspansi Loteng & Rak Koleksi Rumah Arka (R-04):
1. godot/assets/art/interior/int_home_gallery.png  (240x176) — Latar ruangan Loteng Koleksi hangat
2. godot/assets/art/interior/prop_loft_ladder.png  (12x32)   — Tangga kayu ek menuju loteng di home.tscn
3. godot/assets/art/interior/collection_trophies.png (128x48) — 8x3 spritesheet 16x16 piala/curio/prasasti
"""
from pathlib import Path
from PIL import Image, ImageDraw

OUT_DIR = Path("godot/assets/art/interior")
OUT_DIR.mkdir(parents=True, exist_ok=True)

# Palet kayu & ruang hangat yang 100% serasi dengan int_room1.png (ART_BIBLE colored outlines, 0 #000000)
WOOD_OUT = (52, 31, 22, 255)
WOOD_DARK = (92, 54, 34, 255)
WOOD_MID = (134, 84, 50, 255)
WOOD_HI = (176, 120, 74, 255)
WOOD_PALE = (206, 152, 98, 255)

FLOOR_A = (176, 122, 74, 255)
FLOOR_B = (166, 112, 66, 255)
FLOOR_C = (154, 102, 58, 255)
FLOOR_SEAM = (118, 74, 44, 255)
FLOOR_SHD = (110, 68, 40, 255)
FLOOR_HI = (192, 138, 86, 255)

PLASTER_HI = (238, 220, 190, 255)
PLASTER_MID = (224, 202, 168, 255)
PLASTER_SHD = (196, 170, 136, 255)

RUG_OUT = (96, 30, 32, 255)
RUG_DARK = (132, 40, 44, 255)
RUG_MID = (162, 50, 50, 255)
RUG_HI = (180, 64, 58, 255)
RUG_GOLD = (218, 172, 86, 255)
RUG_GOLD_D = (176, 126, 56, 255)
RUG_TASSEL = (226, 204, 158, 255)

VELVET_RED = (142, 34, 42, 255)
VELVET_RED_HI = (182, 56, 62, 255)
VELVET_BLUE = (46, 82, 126, 255)
VELVET_BLUE_HI = (72, 118, 168, 255)
VELVET_STONE = (80, 88, 104, 255)
VELVET_STONE_HI = (110, 120, 138, 255)

WIN_OUT = (62, 42, 34, 255)
WIN_GLASS_HI = (164, 220, 244, 255)
WIN_GLASS_MID = (112, 182, 222, 255)
WIN_GLASS_DARK = (74, 132, 178, 255)

GOLD_OUT = (86, 52, 18, 255)
GOLD_DARK = (164, 112, 36, 255)
GOLD_MID = (222, 174, 62, 255)
GOLD_HI = (252, 232, 136, 255)

LEAF_OUT = (30, 62, 36, 255)
LEAF_DARK = (52, 108, 52, 255)
LEAF_MID = (86, 152, 70, 255)
LEAF_HI = (134, 192, 92, 255)


def rect(d: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, col: tuple) -> None:
    if x1 >= x0 and y1 >= y0:
        d.rectangle([x0, y0, x1, y1], fill=col)


def px(im: Image.Image, x: int, y: int, col: tuple) -> None:
    if 0 <= x < im.width and 0 <= y < im.height:
        im.putpixel((x, y), col)


def draw_window(im: Image.Image, d: ImageDraw.ImageDraw, x0: int, y0: int, w: int = 24, h: int = 18) -> None:
    rect(d, x0, y0, x0 + w - 1, y0 + h - 1, WIN_OUT)
    rect(d, x0 + 1, y0 + 1, x0 + w - 2, y0 + h - 2, WOOD_MID)
    rect(d, x0 + 1, y0 + 1, x0 + w - 2, y0 + 2, WOOD_HI)
    gx0, gy0, gx1, gy1 = x0 + 3, y0 + 3, x0 + w - 4, y0 + h - 4
    rect(d, gx0, gy0, gx1, gy1, WIN_GLASS_MID)
    rect(d, gx0, gy0, gx1, gy0 + 4, WIN_GLASS_HI)
    rect(d, gx0, gy1 - 3, gx1, gy1, WIN_GLASS_DARK)
    for i in range(6):
        px(im, gx0 + 2 + i, gy0 + 7 - i, WIN_GLASS_HI)
        px(im, gx0 + 11 + i, gy0 + 10 - i, WIN_GLASS_HI)
    mx = (gx0 + gx1) // 2
    my = (gy0 + gy1) // 2
    rect(d, mx, gy0, mx + 1, gy1, WOOD_DARK)
    rect(d, gx0, my, gx1, my + 1, WOOD_DARK)
    rect(d, x0 - 1, y0 + h - 2, x0 + w, y0 + h, WOOD_HI)
    rect(d, x0 - 1, y0 + h + 1, x0 + w, y0 + h + 1, WOOD_OUT)
    # Tirai samping merah bertali emas
    for cx in [x0 - 3, x0 + w + 1]:
        rect(d, cx, y0, cx + 2, y0 + h - 2, RUG_OUT)
        rect(d, cx + 1, y0 + 1, cx + 1, y0 + h - 3, RUG_MID)
        px(im, cx + 1, y0 + h - 7, GOLD_HI)


def draw_potted_plant(d: ImageDraw.ImageDraw, cx: int, cy: int) -> None:
    rect(d, cx - 5, cy + 7, cx + 5, cy + 8, FLOOR_SHD)
    rect(d, cx - 5, cy, cx + 5, cy + 7, WOOD_OUT)
    rect(d, cx - 4, cy + 1, cx + 4, cy + 6, (176, 98, 60, 255))
    rect(d, cx - 4, cy + 1, cx + 4, cy + 2, (206, 126, 82, 255))
    rect(d, cx - 3, cy + 5, cx + 3, cy + 6, (132, 68, 42, 255))
    for dx, dy, r in [(-4, -3, 3), (4, -3, 3), (0, -6, 4), (-2, -1, 3), (2, -1, 3)]:
        d.ellipse([cx + dx - r, cy + dy - r, cx + dx + r, cy + dy + r], fill=LEAF_OUT)
    for dx, dy, r in [(-4, -3, 2), (4, -3, 2), (0, -6, 3), (-2, -1, 2), (2, -1, 2)]:
        d.ellipse([cx + dx - r, cy + dy - r, cx + dx + r, cy + dy + r], fill=LEAF_MID)
    rect(d, cx - 2, cy - 8, cx + 1, cy - 6, LEAF_HI)
    rect(d, cx - 4, cy - 4, cx - 3, cy - 3, LEAF_HI)
    rect(d, cx + 2, cy - 4, cx + 4, cy - 3, LEAF_DARK)


def draw_stool(d: ImageDraw.ImageDraw, cx: int, cy: int) -> None:
    # Bangku baca kayu bulat mungil 12x11 px serasi int_room1.png
    rect(d, cx - 5, cy + 4, cx + 5, cy + 6, RUG_OUT)
    rect(d, cx - 4, cy + 1, cx - 2, cy + 5, WOOD_OUT)
    rect(d, cx + 2, cy + 1, cx + 4, cy + 5, WOOD_OUT)
    rect(d, cx - 3, cy + 2, cx - 3, cy + 4, WOOD_DARK)
    rect(d, cx + 3, cy + 2, cx + 3, cy + 4, WOOD_DARK)
    rect(d, cx - 5, cy - 3, cx + 5, cy + 2, WOOD_OUT)
    rect(d, cx - 4, cy - 2, cx + 4, cy + 1, WOOD_MID)
    rect(d, cx - 3, cy - 2, cx + 3, cy - 1, WOOD_HI)
    rect(d, cx - 2, cy - 2, cx + 1, cy - 2, WOOD_PALE)


def draw_pedestal(d: ImageDraw.ImageDraw, cx: int, top_y: int, velvet_dark: tuple, velvet_hi: tuple) -> None:
    x0, x1 = cx - 9, cx + 8
    y0, y1 = top_y, top_y + 13
    rect(d, x0 - 1, y1, x1 + 1, y1 + 2, FLOOR_SHD)
    rect(d, x0, y0, x1, y1, WOOD_OUT)
    rect(d, x0 + 1, y0 + 1, x1 - 1, y0 + 5, velvet_dark)
    rect(d, x0 + 2, y0 + 1, x1 - 2, y0 + 3, velvet_hi)
    rect(d, x0 + 1, y0 + 6, x1 - 1, y0 + 6, GOLD_MID)
    rect(d, x0 + 2, y0 + 6, x1 - 2, y0 + 6, GOLD_HI)
    rect(d, x0 + 1, y0 + 7, x1 - 1, y1 - 1, WOOD_MID)
    rect(d, x0 + 2, y0 + 8, x1 - 2, y1 - 3, WOOD_DARK)
    rect(d, x0 + 3, y0 + 8, x1 - 3, y0 + 9, WOOD_HI)
    rect(d, cx - 3, y0 + 9, cx + 2, y0 + 10, GOLD_MID)


def build_home_gallery() -> None:
    W, H = 240, 176
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # 1. Lantai papan kayu ek hangat dengan serat halus (y=46..162)
    rect(d, 10, 46, W - 11, H - 14, FLOOR_A)
    for row_i, py0 in enumerate(range(46, H - 14, 7)):
        col = [FLOOR_A, FLOOR_B, FLOOR_A, FLOOR_C][row_i % 4]
        rect(d, 10, py0, W - 11, min(H - 14, py0 + 6), col)
        rect(d, 10, py0 + 6, W - 11, py0 + 6, FLOOR_SEAM)
        # Kilau tipis sisi atas papan
        if py0 + 1 < H - 14 and row_i % 2 == 0:
            rect(d, 12, py0, W - 13, py0, FLOOR_HI)
        off = (row_i * 19) % 34
        for sx in range(12 + off, W - 12, 34):
            rect(d, sx, py0, sx, min(H - 15, py0 + 5), FLOOR_SEAM)
            if py0 + 2 < H - 14:
                px(im, sx + 2, py0 + 2, FLOOR_SHD)
                px(im, sx - 2, py0 + 4, FLOOR_SHD)
    # Bayangan ambien tipis di sisi dinding kiri & kanan
    rect(d, 10, 46, 12, H - 15, FLOOR_SHD)
    rect(d, W - 13, 46, W - 11, H - 15, FLOOR_SHD)

    # 2. Bingkai balok kayu keliling & dinding utara plaster + wainscotting
    rect(d, 0, 0, W - 1, 11, WOOD_OUT)
    rect(d, 0, 0, 11, H - 1, WOOD_OUT)
    rect(d, W - 12, 0, W - 1, H - 1, WOOD_OUT)
    rect(d, 0, H - 15, W - 1, H - 1, WOOD_OUT)

    rect(d, 2, 2, W - 3, 9, WOOD_MID)
    rect(d, 2, 2, W - 3, 4, WOOD_HI)
    rect(d, 2, 8, W - 3, 9, WOOD_DARK)

    rect(d, 2, 2, 9, H - 3, WOOD_MID)
    rect(d, 3, 4, 5, H - 5, WOOD_HI)
    rect(d, 8, 10, 9, H - 14, WOOD_DARK)

    rect(d, W - 10, 2, W - 3, H - 3, WOOD_MID)
    rect(d, W - 9, 10, W - 8, H - 14, WOOD_DARK)
    rect(d, W - 6, 4, W - 4, H - 5, WOOD_HI)

    rect(d, 2, H - 13, W - 3, H - 3, WOOD_MID)
    rect(d, 2, H - 13, W - 3, H - 11, WOOD_HI)
    rect(d, 2, H - 4, W - 3, H - 3, WOOD_DARK)

    # Dinding utara (y=10..46): plaster krem + wainscotting kayu ek
    rect(d, 10, 10, W - 11, 31, PLASTER_MID)
    rect(d, 10, 10, W - 11, 13, PLASTER_SHD)
    rect(d, 10, 29, W - 11, 31, PLASTER_HI)
    rect(d, 10, 32, W - 11, 33, WOOD_HI)
    rect(d, 10, 34, W - 11, 45, WOOD_MID)
    for wx in range(14, W - 11, 8):
        rect(d, wx, 34, wx, 44, WOOD_DARK)
    rect(d, 10, 45, W - 11, 46, WOOD_OUT)
    rect(d, 10, 47, W - 11, 49, FLOOR_SHD)

    # Tiang kayu kasau loteng
    for post_x in [10, 44, 104, 132, 192, W - 15]:
        rect(d, post_x, 10, post_x + 4, 45, WOOD_DARK)
        rect(d, post_x + 1, 10, post_x + 3, 44, WOOD_MID)
        rect(d, post_x + 1, 10, post_x + 1, 44, WOOD_HI)

    # 2 Jendela loteng + panji Lumina tengah
    draw_window(im, d, 62, 13, 24, 18)
    draw_window(im, d, 154, 13, 24, 18)

    rect(d, 109, 13, 130, 15, GOLD_OUT)
    rect(d, 110, 14, 129, 14, GOLD_HI)
    rect(d, 111, 16, 128, 34, RUG_OUT)
    rect(d, 112, 16, 127, 33, RUG_MID)
    rect(d, 114, 18, 125, 31, RUG_DARK)
    for k in range(4):
        rect(d, 113 + k * 2, 34 + k, 126 - k * 2, 34 + k, RUG_OUT)
        if k < 3:
            rect(d, 114 + k * 2, 34 + k, 125 - k * 2, 34 + k, RUG_MID)
    rect(d, 119, 20, 120, 29, GOLD_HI)
    rect(d, 115, 24, 124, 25, GOLD_HI)
    rect(d, 117, 22, 122, 27, GOLD_MID)
    rect(d, 119, 24, 120, 25, (255, 252, 232, 255))

    # 3. Karpet tengah bergaya tenun int_room1.png (rumbai krem + motif wajik emas halus)
    rx0, ry0, rx1, ry1 = 68, 76, 172, 134
    # Rumbai kiri & kanan
    for ty in range(ry0 + 2, ry1 - 1, 3):
        rect(d, rx0 - 2, ty, rx0 - 1, ty + 1, RUG_TASSEL)
        rect(d, rx1 + 1, ty, rx1 + 2, ty + 1, RUG_TASSEL)
    rect(d, rx0, ry0, rx1, ry1, RUG_OUT)
    rect(d, rx0 + 1, ry0 + 1, rx1 - 1, ry1 - 1, RUG_MID)
    rect(d, rx0 + 3, ry0 + 3, rx1 - 3, ry1 - 3, RUG_GOLD)
    rect(d, rx0 + 4, ry0 + 4, rx1 - 4, ry1 - 4, RUG_DARK)
    rect(d, rx0 + 6, ry0 + 6, rx1 - 6, ry1 - 6, RUG_MID)
    # Tekstur anyaman halus & ornamen sudut karpet
    for wy in range(ry0 + 8, ry1 - 6, 4):
        for wx in range(rx0 + 8 + ((wy // 4) % 2) * 4, rx1 - 6, 8):
            px(im, wx, wy, RUG_HI)
            px(im, wx + 1, wy + 1, RUG_DARK)
    # Bingkai sudut emas dalam
    for cx, cy in [(rx0 + 9, ry0 + 9), (rx1 - 12, ry0 + 9), (rx0 + 9, ry1 - 12), (rx1 - 12, ry1 - 12)]:
        rect(d, cx, cy, cx + 3, cy + 3, RUG_GOLD_D)
        rect(d, cx + 1, cy + 1, cx + 2, cy + 2, RUG_GOLD)
    for sx in range(rx0 + 8, rx1 - 6, 6):
        px(im, sx, ry0 + 5, RUG_GOLD)
        px(im, sx, ry1 - 5, RUG_GOLD)
    for sy in range(ry0 + 8, ry1 - 6, 6):
        px(im, rx0 + 5, sy, RUG_GOLD)
        px(im, rx1 - 5, sy, RUG_GOLD)
    # Bingkai medali tengah melingkari Meja Kurator (simetris!)
    rect(d, 96, 86, 144, 120, RUG_DARK)
    rect(d, 98, 88, 142, 118, RUG_GOLD_D)
    rect(d, 99, 89, 141, 117, RUG_MID)

    # 4. ZONA UTARA: 7 Pedestal Piala Bos (cx = 36 + i*28, top_y = 48)
    for i in range(7):
        draw_pedestal(d, 36 + i * 28, 48, VELVET_RED, VELVET_RED_HI)

    # 5. ZONA BARAT: Lemari Pajangan Pemancing & Curio (x=15..51, y=76..144)
    lx0, ly0, lx1, ly1 = 15, 76, 51, 144
    rect(d, lx0 - 1, ly1, lx1 + 1, ly1 + 2, FLOOR_SHD)
    rect(d, lx0, ly0, lx1, ly1, WOOD_OUT)
    rect(d, lx0 + 1, ly0 + 1, lx1 - 1, ly1 - 5, WOOD_MID)
    rect(d, lx0 + 2, ly0 + 2, lx1 - 2, ly1 - 7, VELVET_BLUE)
    rect(d, lx0 + 3, ly0 + 3, lx1 - 3, ly1 - 9, VELVET_BLUE_HI)
    rect(d, (lx0 + lx1) // 2, ly0 + 2, (lx0 + lx1) // 2, ly1 - 7, WOOD_DARK)
    for gy in [ly0 + 21, ly0 + 41]:
        rect(d, lx0 + 2, gy, lx1 - 2, gy, WOOD_DARK)
    # Kilau kaca etalase tipis
    for ky in [ly0 + 4, ly0 + 24, ly0 + 44]:
        px(im, lx0 + 4, ky, (164, 214, 242, 255))
        px(im, lx0 + 5, ky + 1, (164, 214, 242, 255))
        px(im, lx0 + 21, ky, (164, 214, 242, 255))
    rect(d, lx0 + 1, ly1 - 5, lx1 - 1, ly1 - 1, WOOD_DARK)
    rect(d, lx0 + 1, ly1 - 6, lx1 - 1, ly1 - 6, GOLD_MID)
    rect(d, lx0 + 8, ly1 - 3, lx0 + 13, ly1 - 3, GOLD_HI)
    rect(d, lx1 - 13, ly1 - 3, lx1 - 8, ly1 - 3, GOLD_HI)

    # 6. ZONA TIMUR: Rak Relik & Prasasti Kuno (x=189..225, y=76..144)
    ex0, ey0, ex1, ey1 = 189, 76, 225, 144
    rect(d, ex0 - 1, ey1, ex1 + 1, ey1 + 2, FLOOR_SHD)
    rect(d, ex0, ey0, ex1, ey1, WOOD_OUT)
    rect(d, ex0 + 1, ey0 + 1, ex1 - 1, ey1 - 5, WOOD_MID)
    rect(d, ex0 + 2, ey0 + 2, ex1 - 2, ey1 - 7, VELVET_STONE)
    rect(d, ex0 + 3, ey0 + 3, ex1 - 3, ey1 - 9, VELVET_STONE_HI)
    rect(d, (ex0 + ex1) // 2, ey0 + 2, (ex0 + ex1) // 2, ey0 + 41, WOOD_DARK)
    for gy in [ey0 + 21, ey0 + 41]:
        rect(d, ex0 + 2, gy, ex1 - 2, gy, WOOD_DARK)
    rect(d, ex0 + 1, ey1 - 5, ex1 - 1, ey1 - 1, WOOD_DARK)
    rect(d, ex0 + 1, ey1 - 6, ex1 - 1, ey1 - 6, GOLD_MID)
    rect(d, ex0 + 14, ey1 - 3, ex1 - 14, ey1 - 3, GOLD_HI)

    # 7. Meja Kurator Koleksi di tengah karpet (x=104..136, y=94..110) + 2 bangku kayu cozy
    draw_stool(d, 92, 104)
    draw_stool(d, 148, 104)
    mx0, my0, mx1, my1 = 104, 94, 136, 110
    rect(d, mx0 - 1, my1, mx1 + 1, my1 + 2, RUG_OUT)
    rect(d, mx0, my0, mx1, my1, WOOD_OUT)
    rect(d, mx0 + 1, my0 + 1, mx1 - 1, my1 - 5, WOOD_HI)
    rect(d, mx0 + 2, my0 + 2, mx1 - 2, my1 - 6, WOOD_MID)
    rect(d, mx0 + 1, my1 - 4, mx1 - 1, my1 - 1, WOOD_DARK)
    # Buku katalog terbuka + lentera meja kecil di kiri + tinta di kanan
    rect(d, 113, 96, 127, 103, WOOD_OUT)
    rect(d, 114, 97, 119, 102, PLASTER_HI)
    rect(d, 121, 97, 126, 102, PLASTER_MID)
    rect(d, 120, 97, 120, 102, WOOD_DARK)
    rect(d, 115, 98, 118, 98, (140, 90, 62, 255))
    rect(d, 115, 100, 118, 100, (140, 90, 62, 255))
    rect(d, 122, 98, 125, 98, (140, 90, 62, 255))
    rect(d, 122, 100, 124, 100, (140, 90, 62, 255))
    # Tinta & pena bulu kanan
    rect(d, 130, 98, 132, 101, (40, 48, 72, 255))
    px(im, 133, 97, PLASTER_HI)
    px(im, 134, 96, PLASTER_HI)
    # Lilin kuningan mungil di kiri meja
    rect(d, 107, 99, 110, 101, GOLD_MID)
    rect(d, 108, 96, 109, 99, PLASTER_HI)
    px(im, 108, 95, (255, 224, 112, 255))

    # 8. Tanaman hias pot di sudut selatan
    draw_potted_plant(d, 22, 152)
    draw_potted_plant(d, 218, 152)

    # 9. Tangga turun kayu di dinding selatan tengah (x=104..136, y=154..175)
    sx0, sy0, sx1, sy1 = 104, 154, 136, H - 1
    rect(d, sx0 - 3, sy0 - 2, sx1 + 3, sy1, WOOD_OUT)
    rect(d, sx0 - 2, sy0 - 1, sx0, sy1 - 2, WOOD_HI)
    rect(d, sx1, sy0 - 1, sx1 + 2, sy1 - 2, WOOD_HI)
    step_cols = [WOOD_PALE, WOOD_HI, WOOD_MID, WOOD_DARK, (66, 40, 26, 255)]
    for si, sc in enumerate(step_cols):
        y_a = sy0 + si * 4
        y_b = min(sy1 - 1, y_a + 3)
        rect(d, sx0 + 1, y_a, sx1 - 1, y_b, sc)
        rect(d, sx0 + 1, y_b, sx1 - 1, y_b, WOOD_OUT)
    rect(d, 110, sy0 - 6, 130, sy0 - 3, RUG_OUT)
    rect(d, 111, sy0 - 5, 129, sy0 - 4, RUG_MID)

    im.save(OUT_DIR / "int_home_gallery.png")
    print("Saved int_home_gallery.png:", im.size)


def build_loft_ladder() -> None:
    # Tangga kayu ek ramping 12x32 px, pas persis di celah dinding utara home.tscn (x=81..92, y=10..41)
    W, H = 12, 32
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # Lubang loteng hangat menyatu balok plafon atas (y=0..6)
    rect(d, 1, 0, 10, 6, WOOD_OUT)
    rect(d, 2, 1, 9, 5, (72, 46, 32, 255))
    rect(d, 3, 2, 8, 4, (242, 202, 124, 210))
    rect(d, 0, 0, 11, 1, WOOD_HI)
    rect(d, 0, 6, 11, 6, WOOD_DARK)

    # 2 Tiang samping kayu ek
    for tx in [1, 9]:
        rect(d, tx - 1, 4, tx + 2, H - 1, WOOD_OUT)
        rect(d, tx, 4, tx + 1, H - 2, WOOD_MID)
        rect(d, tx, 4, tx, H - 2, WOOD_HI)

    # 5 Anak tangga berbevel
    for ry in [8, 13, 18, 23, 28]:
        rect(d, 2, ry, 9, ry + 2, WOOD_OUT)
        rect(d, 2, ry, 9, ry, WOOD_PALE)
        rect(d, 2, ry + 1, 9, ry + 1, WOOD_MID)

    im.save(OUT_DIR / "prop_loft_ladder.png")
    print("Saved prop_loft_ladder.png:", im.size)


def _draw_mini_base(d: ImageDraw.ImageDraw, ox: int, oy: int) -> None:
    rect(d, ox + 3, oy + 12, ox + 12, oy + 14, GOLD_OUT)
    rect(d, ox + 4, oy + 13, ox + 11, oy + 13, GOLD_MID)
    rect(d, ox + 5, oy + 12, ox + 10, oy + 12, GOLD_HI)


def build_collection_trophies() -> None:
    W, H = 128, 48
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # === BARIS 0: 7 PIALA BOS BERKARAKTER + 1 MAHKOTA KOLEKTOR ===
    # (0,0) Taring Ratu Laba-laba (squeen) — kepala bulat ungu + 2 taring melengkung + mata giok
    ox, oy = 0, 0
    _draw_mini_base(d, ox, oy)
    d.ellipse([ox + 4, oy + 2, ox + 11, oy + 9], fill=(52, 22, 68, 255))
    d.ellipse([ox + 5, oy + 3, ox + 10, oy + 8], fill=(148, 72, 192, 255))
    rect(d, ox + 6, oy + 3, ox + 8, oy + 4, (214, 146, 246, 255))
    # Taring melengkung kiri & kanan
    rect(d, ox + 4, oy + 8, ox + 5, oy + 11, (226, 212, 238, 255))
    rect(d, ox + 10, oy + 8, ox + 11, oy + 11, (226, 212, 238, 255))
    px(im, ox + 5, oy + 11, (148, 72, 192, 255))
    px(im, ox + 10, oy + 11, (148, 72, 192, 255))
    # 3 mata merah-emas
    px(im, ox + 6, oy + 6, (255, 224, 98, 255))
    px(im, ox + 9, oy + 6, (255, 224, 98, 255))
    px(im, ox + 7, oy + 5, (255, 112, 118, 255))

    # (1,0) Mahkota Sisik Ular Raksasa (gsnake) — puncak sisik zamrud melengkung + permata kuning
    ox, oy = 16, 0
    _draw_mini_base(d, ox, oy)
    d.polygon([(ox + 3, oy + 11), (ox + 5, oy + 4), (ox + 8, oy + 2), (ox + 11, oy + 4), (ox + 12, oy + 11)], fill=(24, 62, 40, 255))
    d.polygon([(ox + 4, oy + 11), (ox + 6, oy + 5), (ox + 8, oy + 3), (ox + 10, oy + 5), (ox + 11, oy + 11)], fill=(66, 168, 92, 255))
    rect(d, ox + 6, oy + 5, ox + 9, oy + 9, (124, 218, 128, 255))
    rect(d, ox + 7, oy + 6, ox + 8, oy + 8, (255, 226, 98, 255))
    px(im, ox + 7, oy + 7, (44, 28, 16, 255))

    # (2,0) Helm Kapten Penjarah (slaver_captain) — kubah baja melengkung + jambul merah menyapu
    ox, oy = 32, 0
    _draw_mini_base(d, ox, oy)
    # Jambul merah menyapu ke kanan
    rect(d, ox + 6, oy + 2, ox + 11, oy + 4, (132, 28, 34, 255))
    rect(d, ox + 7, oy + 2, ox + 10, oy + 3, (224, 68, 62, 255))
    px(im, ox + 12, oy + 4, (186, 44, 46, 255))
    # Helm baja bulat
    d.ellipse([ox + 4, oy + 4, ox + 11, oy + 11], fill=(48, 38, 44, 255))
    rect(d, ox + 4, oy + 7, ox + 11, oy + 11, (48, 38, 44, 255))
    rect(d, ox + 5, oy + 5, ox + 10, oy + 10, (148, 154, 168, 255))
    rect(d, ox + 5, oy + 5, ox + 9, oy + 6, (214, 220, 232, 255))
    rect(d, ox + 6, oy + 8, ox + 10, oy + 9, (44, 34, 40, 255))
    px(im, ox + 7, oy + 8, (242, 184, 72, 255))

    # (3,0) Inti Batu Raja Golem (golemk) — bongkah batu bergerigi + retakan bara diagonal
    ox, oy = 48, 0
    _draw_mini_base(d, ox, oy)
    d.polygon([(ox + 4, oy + 11), (ox + 3, oy + 6), (ox + 6, oy + 2), (ox + 10, oy + 3), (ox + 12, oy + 7), (ox + 11, oy + 11)], fill=(54, 46, 42, 255))
    d.polygon([(ox + 5, oy + 10), (ox + 4, oy + 6), (ox + 6, oy + 3), (ox + 9, oy + 4), (ox + 11, oy + 7), (ox + 10, oy + 10)], fill=(124, 110, 98, 255))
    rect(d, ox + 6, oy + 3, ox + 8, oy + 5, (166, 152, 138, 255))
    # Retakan bara diagonal
    for dx, dy in [(5, 8), (6, 7), (7, 7), (8, 6), (9, 6)]:
        px(im, ox + dx, oy + dy, (242, 136, 40, 255))
    px(im, ox + 7, oy + 7, (255, 234, 136, 255))
    px(im, ox + 8, oy + 6, (255, 234, 136, 255))

    # (4,0) Kabuto Bulan Sabit Samurai (samurai) — kubah merah tua + tanduk sabit emas lebar
    ox, oy = 64, 0
    _draw_mini_base(d, ox, oy)
    d.ellipse([ox + 4, oy + 5, ox + 11, oy + 11], fill=(46, 30, 38, 255))
    rect(d, ox + 3, oy + 9, ox + 12, oy + 11, (46, 30, 38, 255))
    rect(d, ox + 5, oy + 6, ox + 10, oy + 10, (148, 46, 52, 255))
    rect(d, ox + 6, oy + 6, ox + 9, oy + 7, (196, 74, 76, 255))
    # Tanduk bulan sabit melengkung
    for dx, dy in [(3, 2), (3, 3), (4, 4), (5, 5), (10, 5), (11, 4), (12, 3), (12, 2)]:
        px(im, ox + dx, oy + dy, GOLD_HI)
    rect(d, ox + 6, oy + 5, ox + 9, oy + 6, GOLD_MID)

    # (5,0) Topi Penyihir Rawa (witch) — kerucut miring + tepi lebar + permata giok
    ox, oy = 80, 0
    _draw_mini_base(d, ox, oy)
    rect(d, ox + 2, oy + 9, ox + 13, oy + 11, (46, 28, 66, 255))
    rect(d, ox + 3, oy + 10, ox + 12, oy + 10, (112, 68, 154, 255))
    d.polygon([(ox + 4, oy + 9), (ox + 7, oy + 3), (ox + 11, oy + 2), (ox + 9, oy + 5), (ox + 11, oy + 9)], fill=(46, 28, 66, 255))
    d.polygon([(ox + 5, oy + 9), (ox + 7, oy + 4), (ox + 9, oy + 4), (ox + 10, oy + 9)], fill=(92, 52, 134, 255))
    rect(d, ox + 5, oy + 8, ox + 10, oy + 9, (74, 212, 142, 255))
    px(im, ox + 7, oy + 8, (216, 255, 228, 255))

    # (6,0) Tanduk Kristal Kryos (kryos) — 3 puncak es safir berkilau
    ox, oy = 96, 0
    _draw_mini_base(d, ox, oy)
    d.polygon([(ox + 5, oy + 11), (ox + 7, oy + 2), (ox + 9, oy + 2), (ox + 10, oy + 11)], fill=(32, 68, 118, 255))
    d.polygon([(ox + 3, oy + 11), (ox + 3, oy + 5), (ox + 6, oy + 8), (ox + 6, oy + 11)], fill=(32, 68, 118, 255))
    d.polygon([(ox + 12, oy + 11), (ox + 12, oy + 5), (ox + 9, oy + 8), (ox + 9, oy + 11)], fill=(32, 68, 118, 255))
    rect(d, ox + 6, oy + 4, ox + 9, oy + 10, (98, 198, 248, 255))
    rect(d, ox + 7, oy + 3, ox + 8, oy + 9, (214, 246, 255, 255))
    px(im, ox + 4, oy + 7, (148, 224, 255, 255))
    px(im, ox + 11, oy + 7, (148, 224, 255, 255))
    px(im, ox + 7, oy + 2, (255, 255, 255, 255))

    # (7,0) Mahkota Kolektor Emas
    ox, oy = 112, 0
    _draw_mini_base(d, ox, oy)
    rect(d, ox + 3, oy + 5, ox + 12, oy + 11, GOLD_OUT)
    rect(d, ox + 4, oy + 6, ox + 11, oy + 10, GOLD_MID)
    rect(d, ox + 4, oy + 4, ox + 5, oy + 6, GOLD_HI)
    rect(d, ox + 7, oy + 3, ox + 8, oy + 6, GOLD_HI)
    rect(d, ox + 10, oy + 4, ox + 11, oy + 6, GOLD_HI)
    px(im, ox + 7, oy + 8, (112, 224, 255, 255))
    px(im, ox + 8, oy + 8, (112, 224, 255, 255))

    # === BARIS 1: 4 BOTOL PESAN LORE + 2 PLAKAT IKAN ORGANIK ===
    seal_cols = [
        (214, 68, 62, 255),
        (74, 152, 232, 255),
        (232, 186, 62, 255),
        (172, 92, 214, 255),
    ]
    for bi, scol in enumerate(seal_cols):
        ox, oy = bi * 16, 16
        rect(d, ox + 6, oy + 2, ox + 9, oy + 4, WOOD_OUT)
        rect(d, ox + 7, oy + 2, ox + 8, oy + 3, WOOD_HI)
        # Bahu botol melengkung
        rect(d, ox + 5, oy + 5, ox + 10, oy + 6, (36, 86, 102, 255))
        rect(d, ox + 4, oy + 6, ox + 11, oy + 14, (36, 86, 102, 255))
        rect(d, ox + 5, oy + 6, ox + 10, oy + 13, (112, 206, 224, 255))
        rect(d, ox + 6, oy + 6, ox + 7, oy + 12, (192, 242, 250, 255))
        rect(d, ox + 6, oy + 8, ox + 9, oy + 12, PLASTER_HI)
        rect(d, ox + 7, oy + 9, ox + 8, oy + 11, PLASTER_SHD)
        rect(d, ox + 7, oy + 9, ox + 8, oy + 10, scol)

    # (4,1) Plakat Ikan Regional — ikan perak berekor bercabang di papan kayu ek
    ox, oy = 64, 16
    rect(d, ox + 1, oy + 4, ox + 14, oy + 12, WOOD_OUT)
    rect(d, ox + 2, oy + 5, ox + 13, oy + 11, WOOD_MID)
    rect(d, ox + 3, oy + 6, ox + 12, oy + 10, WOOD_DARK)
    # Tubuh ikan meruncing + ekor bercabang
    rect(d, ox + 5, oy + 7, ox + 9, oy + 9, (112, 194, 236, 255))
    px(im, ox + 4, oy + 8, (156, 220, 248, 255))
    rect(d, ox + 6, oy + 6, ox + 8, oy + 7, (206, 242, 255, 255))
    px(im, ox + 10, oy + 8, (86, 158, 206, 255))
    px(im, ox + 11, oy + 7, (112, 194, 236, 255))
    px(im, ox + 11, oy + 9, (112, 194, 236, 255))
    px(im, ox + 5, oy + 8, (32, 48, 72, 255))

    # (5,1) Plakat Arwana Lumina Legendaris — ikan emas panjang bersirip berkilau
    ox, oy = 80, 16
    rect(d, ox + 1, oy + 4, ox + 14, oy + 12, GOLD_OUT)
    rect(d, ox + 2, oy + 5, ox + 13, oy + 11, GOLD_MID)
    rect(d, ox + 3, oy + 6, ox + 12, oy + 10, RUG_DARK)
    rect(d, ox + 4, oy + 7, ox + 10, oy + 9, GOLD_HI)
    rect(d, ox + 5, oy + 6, ox + 9, oy + 7, (255, 252, 214, 255))
    px(im, ox + 11, oy + 7, GOLD_HI)
    px(im, ox + 11, oy + 9, GOLD_HI)
    px(im, ox + 12, oy + 6, GOLD_MID)
    px(im, ox + 12, oy + 10, GOLD_MID)
    px(im, ox + 5, oy + 8, (92, 46, 16, 255))

    # === BARIS 2: 5 TABLET PRASASTI KUNO BERLENGKUNG + GLIF RUNE UNIK ===
    rune_cols = [
        ((74, 186, 244, 255), (196, 244, 255, 255)),  # 0: Danau (gelombang)
        ((96, 208, 118, 255), (212, 252, 196, 255)),  # 1: Padang (angin)
        ((236, 184, 68, 255), (255, 242, 178, 255)),  # 2: Jalan Raya (surya)
        ((134, 226, 252, 255), (242, 254, 255, 255)), # 3: Salju (kristal)
        ((164, 124, 244, 255), (232, 214, 255, 255)), # 4: Aurel (bintang cahaya)
    ]
    glyphs = [
        [(6, 7), (7, 6), (8, 7), (9, 6), (6, 9), (7, 8), (8, 9), (9, 8)],        # gelombang air
        [(6, 6), (7, 6), (8, 7), (7, 8), (6, 8), (7, 9), (8, 9), (9, 8)],        # pusaran angin
        [(7, 5), (8, 5), (7, 10), (8, 10), (6, 7), (7, 7), (8, 7), (9, 7), (7, 8), (8, 8)], # salib surya
        [(7, 5), (8, 5), (6, 7), (9, 7), (7, 7), (8, 7), (7, 8), (8, 8), (7, 10), (8, 10)], # kristal es
        [(7, 5), (8, 5), (7, 6), (8, 6), (5, 7), (6, 7), (7, 7), (8, 7), (9, 7), (10, 7), (7, 8), (8, 8), (7, 9), (8, 9)], # bintang aurel
    ]
    for ri, (rc_mid, rc_hi) in enumerate(rune_cols):
        ox, oy = ri * 16, 32
        # Batu prasasti beratap lengkung (bukan kotak kaku)
        rect(d, ox + 5, oy + 2, ox + 10, oy + 3, (48, 52, 64, 255))
        rect(d, ox + 4, oy + 3, ox + 11, oy + 14, (48, 52, 64, 255))
        rect(d, ox + 5, oy + 3, ox + 10, oy + 13, (116, 124, 140, 255))
        rect(d, ox + 6, oy + 3, ox + 9, oy + 4, (156, 166, 184, 255))
        rect(d, ox + 3, oy + 12, ox + 12, oy + 14, (68, 72, 84, 255))
        for gx, gy in glyphs[ri]:
            px(im, ox + gx, oy + gy, rc_mid)
        px(im, ox + 7, oy + 7, rc_hi)
        px(im, ox + 8, oy + 7, rc_hi)

    im.save(OUT_DIR / "collection_trophies.png")
    print("Saved collection_trophies.png:", im.size)


if __name__ == "__main__":
    build_home_gallery()
    build_loft_ladder()
    build_collection_trophies()

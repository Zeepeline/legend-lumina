#!/usr/bin/env python3
"""Membangun 4 latar arsitektur ruangan interior pixel-art (320x256) bergaya Sprout/Lumina
untuk temple, arsip, cathedral_hall, dan kinn — sejajar persis dengan posisi WindowShaft & pintu."""
from PIL import Image, ImageDraw
import random

W, H = 320, 256
OUT = "godot/assets/art/interior"
OUTLINE = (30, 22, 24, 255)


def rect(d: ImageDraw.ImageDraw, x0: int, y0: int, x1: int, y1: int, col: tuple) -> None:
    if x1 >= x0 and y1 >= y0:
        d.rectangle([x0, y0, x1, y1], fill=col)


def draw_stone_frame(im: Image.Image, wall_top: tuple, wall_mid: tuple, wall_dark: tuple, trim: tuple, floor_top_y: int = 54) -> None:
    d = ImageDraw.Draw(im)
    # 1. Outer border strips ONLY (never overwrite floor!)
    d.rectangle([0, 0, W - 1, H - 1], outline=OUTLINE, width=2)
    rect(d, 0, 0, W - 1, 13, OUTLINE)
    rect(d, 0, 0, 15, H - 1, OUTLINE)
    rect(d, W - 16, 0, W - 1, H - 1, OUTLINE)
    rect(d, 0, H - 19, W - 1, H - 1, OUTLINE)
    # Stone coping rim along top, left, right, bottom
    rect(d, 2, 2, W - 3, 11, wall_top)
    rect(d, 2, 9, W - 3, 11, wall_dark)
    rect(d, 2, 2, 13, H - 3, wall_top)
    rect(d, 11, 12, 13, H - 15, wall_dark)
    rect(d, W - 14, 2, W - 3, H - 3, wall_top)
    rect(d, W - 14, 12, W - 12, H - 15, wall_dark)
    rect(d, 2, H - 18, W - 3, H - 3, wall_top)
    rect(d, 2, H - 18, W - 3, H - 16, trim)
    rect(d, 2, H - 5, W - 3, H - 3, wall_dark)
    # Coping masonry joints
    for x in range(16, W - 14, 20):
        rect(d, x, 2, x, 11, wall_dark)
        rect(d, x + 1, 2, x + 1, 9, trim)
        if x < 132 or x > 188:
            rect(d, x, H - 17, x, H - 4, wall_dark)
    for y in range(14, H - 18, 20):
        rect(d, 2, y, 13, y, wall_dark)
        rect(d, W - 14, y, W - 3, y, wall_dark)

    # 2. North back wall face (y=12..floor_top_y)
    rect(d, 14, 12, W - 15, floor_top_y, wall_mid)
    # Subtle ashlar stone blocks on back wall
    for row_i, by in enumerate(range(12, floor_top_y - 6, 10)):
        rect(d, 14, by, W - 15, by, wall_dark)
        off = 12 if (row_i % 2) == 1 else 0
        for bx in range(14 + off, W - 15, 24):
            rect(d, bx, by, bx, min(floor_top_y - 7, by + 9), wall_dark)
    # Baseboard stone molding & floor cast shadow
    rect(d, 14, floor_top_y - 6, W - 15, floor_top_y - 5, trim)
    rect(d, 14, floor_top_y - 4, W - 15, floor_top_y - 1, wall_dark)
    rect(d, 14, floor_top_y, W - 15, floor_top_y, OUTLINE)


def draw_wood_frame(im: Image.Image, wood_hi: tuple, wood_mid: tuple, wood_dark: tuple, plaster: tuple, plaster_shd: tuple, floor_top_y: int = 54) -> None:
    d = ImageDraw.Draw(im)
    # Outer border strips ONLY (never overwrite floor!)
    d.rectangle([0, 0, W - 1, H - 1], outline=OUTLINE, width=2)
    rect(d, 0, 0, W - 1, 13, OUTLINE)
    rect(d, 0, 0, 15, H - 1, OUTLINE)
    rect(d, W - 16, 0, W - 1, H - 1, OUTLINE)
    rect(d, 0, H - 19, W - 1, H - 1, OUTLINE)
    # Timber perimeter beams
    rect(d, 2, 2, W - 3, 11, wood_mid)
    rect(d, 2, 2, W - 3, 4, wood_hi)
    rect(d, 2, 10, W - 3, 11, wood_dark)
    rect(d, 2, 2, 13, H - 3, wood_mid)
    rect(d, 3, 4, 5, H - 5, wood_hi)
    rect(d, 11, 12, 13, H - 15, wood_dark)
    rect(d, W - 14, 2, W - 3, H - 3, wood_mid)
    rect(d, W - 13, 12, W - 11, H - 15, wood_dark)
    rect(d, W - 6, 4, W - 4, H - 5, wood_hi)
    rect(d, 2, H - 18, W - 3, H - 3, wood_mid)
    rect(d, 2, H - 18, W - 3, H - 16, wood_hi)
    rect(d, 2, H - 5, W - 3, H - 3, wood_dark)

    # Back wall: upper cream plaster + lower oak wainscoting
    wainscot_y = 36
    rect(d, 14, 12, W - 15, wainscot_y, plaster)
    rect(d, 14, 12, W - 15, 14, plaster_shd)
    rect(d, 14, wainscot_y, W - 15, wainscot_y + 1, wood_hi)
    rect(d, 14, wainscot_y + 2, W - 15, floor_top_y - 1, wood_mid)
    for px in range(18, W - 15, 10):
        rect(d, px, wainscot_y + 2, px, floor_top_y - 2, wood_dark)
    # Vertical structural timber posts along back wall
    for post_x in [14, 62, 156, 250, W - 20]:
        rect(d, post_x, 12, post_x + 5, floor_top_y - 1, wood_dark)
        rect(d, post_x + 1, 12, post_x + 4, floor_top_y - 2, wood_mid)
        rect(d, post_x + 1, 12, post_x + 2, floor_top_y - 2, wood_hi)
    rect(d, 14, floor_top_y, W - 15, floor_top_y, OUTLINE)


def draw_door_threshold(im: Image.Image, stone_hi: tuple, stone_mid: tuple, stone_dark: tuple, mat_col: tuple, mat_trim: tuple) -> None:
    d = ImageDraw.Draw(im)
    x0, x1 = 136, 184
    # Carve opening through south wall
    rect(d, x0 - 2, H - 20, x1 + 2, H - 1, OUTLINE)
    rect(d, x0, H - 19, x1, H - 3, stone_mid)
    rect(d, x0, H - 19, x1, H - 17, stone_hi)
    rect(d, x0, H - 6, x1, H - 3, stone_dark)
    # Stone threshold steps
    rect(d, x0 + 2, H - 11, x1 - 2, H - 11, stone_dark)
    # Doorway pillars flanking opening
    for px in (x0 - 4, x1 + 1):
        rect(d, px, H - 21, px + 3, H - 2, OUTLINE)
        rect(d, px + 1, H - 20, px + 2, H - 4, stone_hi)
    # Welcome mat just inside doorway
    rect(d, 144, H - 29, 176, H - 18, OUTLINE)
    rect(d, 145, H - 28, 175, H - 19, mat_trim)
    rect(d, 147, H - 26, 173, H - 21, mat_col)


def draw_stained_window(im: Image.Image, cx: int, y0: int, w: int, h: int, glass_a: tuple, glass_b: tuple, glass_hi: tuple, frame_col: tuple) -> None:
    d = ImageDraw.Draw(im)
    x0 = cx - w // 2
    x1 = x0 + w - 1
    y1 = y0 + h - 1
    # Arched dark outline & stone frame
    rect(d, x0 - 2, y0 + 2, x1 + 2, y1 + 2, OUTLINE)
    rect(d, x0, y0, x1, y0 + 2, OUTLINE)
    rect(d, x0 - 1, y0 + 3, x1 + 1, y1 + 1, frame_col)
    rect(d, x0 + 1, y0 + 1, x1 - 1, y0 + 3, frame_col)
    # Glass panes (stained mosaic pattern)
    for y in range(y0 + 3, y1):
        for x in range(x0 + 1, x1):
            if y < y0 + 5 and (x == x0 + 1 or x == x1 - 1):
                continue
            col = glass_a if ((x // 3 + y // 3) % 2 == 0) else glass_b
            if abs(x - cx) <= 2 and y0 + 6 <= y <= y0 + 14:
                col = glass_hi
            im.putpixel((x, y), col)
    # Mullion lead bars
    rect(d, cx, y0 + 2, cx, y1, OUTLINE)
    rect(d, x0 + 1, y0 + h // 2, x1 - 1, y0 + h // 2, OUTLINE)
    # Bright window sill highlight
    rect(d, x0 - 2, y1 + 1, x1 + 2, y1 + 2, frame_col)


def draw_pillar(im: Image.Image, cx: int, y_top: int, y_bot: int, hi: tuple, mid: tuple, dark: tuple) -> None:
    d = ImageDraw.Draw(im)
    rect(d, cx - 7, y_top, cx + 7, y_top + 4, OUTLINE)
    rect(d, cx - 6, y_top + 1, cx + 6, y_top + 3, hi)
    rect(d, cx - 5, y_top + 4, cx + 5, y_bot - 4, OUTLINE)
    rect(d, cx - 4, y_top + 4, cx + 4, y_bot - 4, mid)
    rect(d, cx - 3, y_top + 4, cx - 1, y_bot - 4, hi)
    rect(d, cx + 2, y_top + 4, cx + 4, y_bot - 4, dark)
    rect(d, cx - 7, y_bot - 4, cx + 7, y_bot, OUTLINE)
    rect(d, cx - 6, y_bot - 3, cx + 6, y_bot - 1, hi)


def draw_checker_floor(im: Image.Image, c1: tuple, c2: tuple, grout: tuple, seed: int = 1, tile: int = 16) -> None:
    rng = random.Random(seed)
    d = ImageDraw.Draw(im)
    for ty in range(55, H - 18, tile):
        for tx in range(14, W - 14, tile):
            col = c1 if ((tx // tile + ty // tile) % 2 == 0) else c2
            # Slight organic stone variation
            dv = rng.randint(-4, 4)
            vcol = (max(0, min(255, col[0] + dv)), max(0, min(255, col[1] + dv)), max(0, min(255, col[2] + dv)), 255)
            x1 = min(W - 15, tx + tile - 1)
            y1 = min(H - 19, ty + tile - 1)
            rect(d, tx, ty, x1, y1, vcol)
            rect(d, tx, ty, x1, ty, grout)
            rect(d, tx, ty, tx, y1, grout)
    # Soft top wall cast shadow onto floor
    for dy, alpha_mul in enumerate([0.74, 0.82, 0.90, 0.95]):
        y = 55 + dy
        for x in range(14, W - 14):
            r, g, b, a = im.getpixel((x, y))
            im.putpixel((x, y), (int(r * alpha_mul), int(g * alpha_mul), int(b * alpha_mul), a))


def draw_plank_floor(im: Image.Image, base_cols: list, seam: tuple, seed: int = 7) -> None:
    rng = random.Random(seed)
    d = ImageDraw.Draw(im)
    plank_h = 8
    for row_i, py in enumerate(range(55, H - 18, plank_h)):
        y1 = min(H - 19, py + plank_h - 1)
        x = 14 - (row_i % 3) * 14
        while x < W - 14:
            plen = rng.choice([28, 36, 44])
            x0 = max(14, x)
            x1 = min(W - 15, x + plen - 1)
            if x1 >= x0:
                col = rng.choice(base_cols)
                rect(d, x0, py, x1, y1, col)
                # Subtle highlight top edge of plank
                hi = (min(255, col[0] + 10), min(255, col[1] + 8), min(255, col[2] + 5), 255)
                rect(d, x0, py + 1, x1, py + 1, hi)
                rect(d, x0, py, x1, py, seam)
                rect(d, x0, py, x0, y1, seam)
            x += plen
    for dy, alpha_mul in enumerate([0.72, 0.82, 0.91]):
        y = 55 + dy
        for x in range(14, W - 14):
            r, g, b, a = im.getpixel((x, y))
            im.putpixel((x, y), (int(r * alpha_mul), int(g * alpha_mul), int(b * alpha_mul), a))


def draw_carpet(im: Image.Image, x0: int, y0: int, x1: int, y1: int, main_c: tuple, dark_c: tuple, gold_c: tuple) -> None:
    d = ImageDraw.Draw(im)
    rect(d, x0, y0, x1, y1, OUTLINE)
    rect(d, x0 + 1, y0 + 1, x1 - 1, y1 - 1, dark_c)
    rect(d, x0 + 3, y0 + 3, x1 - 3, y1 - 3, gold_c)
    rect(d, x0 + 5, y0 + 5, x1 - 5, y1 - 5, main_c)
    # Subtle woven diamond pattern down center
    cx = (x0 + x1) // 2
    for cy in range(y0 + 14, y1 - 10, 18):
        for dy in range(-4, 5):
            span = 4 - abs(dy)
            rect(d, cx - span, cy + dy, cx + span, cy + dy, dark_c)
        rect(d, cx - 1, cy - 1, cx + 1, cy + 1, gold_c)


def build_temple() -> None:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    draw_checker_floor(im, (132, 140, 160, 255), (118, 126, 146, 255), (86, 92, 112, 255), seed=11)
    # Raised carved stone dais around Lumina Crystal Altar (centered at 160, 88)
    d = ImageDraw.Draw(im)
    rect(d, 96, 64, 224, 112, OUTLINE)
    rect(d, 97, 65, 223, 110, (186, 192, 206, 255))
    rect(d, 99, 67, 221, 106, (162, 170, 188, 255))
    for sx in range(112, 212, 16):
        rect(d, sx, 67, sx, 106, (134, 142, 160, 255))
    rect(d, 99, 86, 221, 86, (134, 142, 160, 255))
    rect(d, 102, 70, 218, 70, (212, 178, 92, 255))
    rect(d, 102, 103, 218, 103, (212, 178, 92, 255))
    rect(d, 97, 107, 223, 111, (108, 114, 134, 255))
    # Front stone stair steps meeting aisle runner
    rect(d, 136, 108, 184, 116, OUTLINE)
    rect(d, 137, 109, 183, 111, (186, 192, 206, 255))
    rect(d, 137, 112, 183, 113, (138, 144, 164, 255))
    rect(d, 137, 114, 183, 115, (164, 172, 190, 255))
    # Royal azure-and-gold aisle carpet from doorway to dais
    draw_carpet(im, 136, 115, 184, 232, (48, 86, 148, 255), (34, 62, 112, 255), (212, 178, 92, 255))
    # Stone frame & north wall
    draw_stone_frame(im, (146, 152, 170, 255), (112, 118, 136, 255), (76, 82, 98, 255), (188, 194, 208, 255))
    # Central stained-glass triptych aligned with WindowShaft (116..208)
    draw_stained_window(im, 160, 14, 26, 30, (96, 212, 238, 255), (62, 156, 206, 255), (230, 252, 255, 255), (188, 194, 208, 255))
    draw_stained_window(im, 124, 18, 16, 24, (84, 188, 222, 255), (56, 132, 184, 255), (222, 244, 252, 255), (188, 194, 208, 255))
    draw_stained_window(im, 196, 18, 16, 24, (84, 188, 222, 255), (56, 132, 184, 255), (222, 244, 252, 255), (188, 194, 208, 255))
    # Fluted stone pillars along north wall
    for px in (54, 92, 228, 266):
        draw_pillar(im, px, 13, 55, (194, 200, 214, 255), (144, 150, 168, 255), (98, 104, 122, 255))
    draw_door_threshold(im, (190, 196, 210, 255), (144, 150, 168, 255), (92, 98, 116, 255), (48, 86, 148, 255), (212, 178, 92, 255))
    im.save(f"{OUT}/int_hall_temple.png")


def build_arsip() -> None:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    draw_plank_floor(im, [(134, 98, 66, 255), (124, 90, 60, 255), (144, 106, 72, 255)], (84, 58, 38, 255), seed=23)
    # Scholarly blue-gold decorative floor inlay frame around reading room
    d = ImageDraw.Draw(im)
    d.rectangle([28, 68, W - 29, H - 30], outline=(62, 92, 142, 255), width=2)
    d.rectangle([31, 71, W - 32, H - 33], outline=(196, 162, 84, 255), width=1)
    draw_wood_frame(im, (152, 104, 64, 255), (114, 74, 44, 255), (72, 46, 28, 255), (216, 204, 182, 255), (182, 168, 146, 255))
    # Two arched library windows framed cleanly between BannerAcadL (x=120) and BannerAcadR (x=200)
    draw_stained_window(im, 146, 15, 18, 26, (152, 206, 236, 255), (118, 178, 218, 255), (234, 248, 255, 255), (156, 108, 66, 255))
    draw_stained_window(im, 174, 15, 18, 26, (152, 206, 236, 255), (118, 178, 218, 255), (234, 248, 255, 255), (156, 108, 66, 255))
    draw_door_threshold(im, (176, 164, 144, 255), (138, 128, 112, 255), (96, 88, 76, 255), (52, 88, 144, 255), (206, 174, 92, 255))
    im.save(f"{OUT}/int_hall_arsip.png")


def build_cathedral() -> None:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    draw_checker_floor(im, (182, 176, 186, 255), (154, 148, 164, 255), (112, 106, 122, 255), seed=37)
    # Raised carved ivory sanctum dais around AltarTable (160, 118) & Candles
    d = ImageDraw.Draw(im)
    rect(d, 86, 64, 234, 122, OUTLINE)
    rect(d, 87, 65, 233, 120, (214, 208, 198, 255))
    rect(d, 90, 68, 230, 116, (194, 186, 184, 255))
    for sx in range(104, 224, 16):
        rect(d, sx, 68, sx, 116, (164, 156, 158, 255))
    rect(d, 90, 92, 230, 92, (164, 156, 158, 255))
    rect(d, 93, 71, 227, 71, (222, 184, 88, 255))
    rect(d, 93, 113, 227, 113, (222, 184, 88, 255))
    rect(d, 87, 117, 233, 121, (132, 124, 134, 255))
    # Front stone stair steps meeting crimson runner
    rect(d, 138, 118, 182, 125, OUTLINE)
    rect(d, 139, 119, 181, 121, (214, 208, 198, 255))
    rect(d, 139, 122, 181, 124, (168, 160, 164, 255))
    # Grand crimson-gold aisle runner
    draw_carpet(im, 138, 124, 182, 232, (152, 46, 52, 255), (112, 30, 36, 255), (222, 184, 88, 255))
    draw_stone_frame(im, (188, 180, 174, 255), (146, 138, 142, 255), (98, 92, 100, 255), (220, 212, 200, 255))
    # Twin golden-amber cathedral stained-glass windows symmetric around x=160
    draw_stained_window(im, 104, 13, 24, 30, (242, 198, 98, 255), (206, 118, 84, 255), (255, 248, 210, 255), (218, 208, 192, 255))
    draw_stained_window(im, 216, 13, 24, 30, (242, 198, 98, 255), (206, 118, 84, 255), (255, 248, 210, 255), (218, 208, 192, 255))
    # Central golden Lumina rose medallion above the high altar
    d.ellipse([148, 18, 172, 42], fill=(224, 186, 86, 255), outline=OUTLINE)
    d.ellipse([152, 22, 168, 38], fill=(102, 204, 232, 255), outline=(146, 114, 44, 255))
    d.ellipse([157, 27, 163, 33], fill=(250, 252, 236, 255))
    for px in (46, 132, 188, 274):
        draw_pillar(im, px, 13, 55, (224, 216, 204, 255), (176, 168, 164, 255), (122, 116, 118, 255))
    draw_door_threshold(im, (220, 212, 200, 255), (176, 168, 164, 255), (118, 112, 114, 255), (152, 46, 52, 255), (222, 184, 88, 255))
    im.save(f"{OUT}/int_hall_cathedral.png")


def build_kinn() -> None:
    im = Image.new("RGBA", (W, H), (0, 0, 0, 255))
    draw_plank_floor(im, [(164, 118, 74, 255), (152, 108, 66, 255), (174, 128, 82, 255)], (104, 70, 42, 255), seed=51)
    draw_wood_frame(im, (166, 114, 68, 255), (126, 82, 46, 255), (82, 52, 30, 255), (232, 216, 186, 255), (198, 180, 150, 255))
    # Two sunny tavern/inn mullioned windows aligned with WindowShaft (76 & 198)
    draw_stained_window(im, 98, 15, 22, 24, (156, 212, 240, 255), (124, 184, 224, 255), (240, 250, 255, 255), (156, 106, 62, 255))
    draw_stained_window(im, 218, 15, 22, 24, (156, 212, 240, 255), (124, 184, 224, 255), (240, 250, 255, 255), (156, 106, 62, 255))
    draw_door_threshold(im, (184, 174, 158, 255), (146, 138, 124, 255), (98, 92, 82, 255), (168, 56, 48, 255), (218, 180, 96, 255))
    im.save(f"{OUT}/int_hall_kinn.png")


def build_arena() -> None:
    aw, ah = 448, 352
    im = Image.new("RGBA", (aw, ah), (0, 0, 0, 255))
    d = ImageDraw.Draw(im)
    rng = random.Random(89)

    # 1. Border flagstone walkway around fighting pit
    for ty in range(56, ah - 18, 16):
        for tx in range(16, aw - 16, 16):
            c = (138, 126, 114, 255) if ((tx // 16 + ty // 16) % 2 == 0) else (126, 114, 104, 255)
            dv = rng.randint(-4, 4)
            vc = (max(0, min(255, c[0] + dv)), max(0, min(255, c[1] + dv)), max(0, min(255, c[2] + dv)), 255)
            x1 = min(aw - 17, tx + 15)
            y1 = min(ah - 19, ty + 15)
            rect(d, tx, ty, x1, y1, vc)
            rect(d, tx, ty, x1, ty, (86, 76, 68, 255))
            rect(d, tx, ty, tx, y1, (86, 76, 68, 255))

    # 2. Recessed golden-ochre combat sand pit with stone curb rim
    px0, py0, px1, py1 = 46, 80, aw - 47, ah - 40
    rect(d, px0 - 3, py0 - 3, px1 + 3, py1 + 3, OUTLINE)
    rect(d, px0 - 2, py0 - 2, px1 + 2, py1 + 2, (166, 152, 134, 255))
    rect(d, px0, py0, px1, py1, (194, 158, 108, 255))
    rect(d, px0, py0, px1, py0 + 2, (152, 118, 76, 255))
    # Subtle sand grain & battle scuffs
    for _ in range(900):
        sx = rng.randint(px0 + 2, px1 - 2)
        sy = rng.randint(py0 + 3, py1 - 2)
        sc = rng.choice([(182, 144, 96, 255), (206, 172, 120, 255), (168, 132, 86, 255)])
        im.putpixel((sx, sy), sc)
        if rng.random() < 0.45 and sx + 1 < px1:
            im.putpixel((sx + 1, sy), sc)

    # 3. Chiseled stone circular dueling ring & center medallion
    cx, cy = aw // 2, 196
    d.ellipse([cx - 122, cy - 84, cx + 122, cy + 84], outline=(136, 104, 66, 255), width=4)
    d.ellipse([cx - 118, cy - 80, cx + 118, cy + 80], outline=(218, 188, 136, 255), width=1)
    d.ellipse([cx - 32, cy - 22, cx + 32, cy + 22], outline=(146, 112, 72, 255), width=3)
    d.ellipse([cx - 28, cy - 18, cx + 28, cy + 18], outline=(216, 184, 132, 255), width=1)
    d.line([cx - 24, cy, cx + 24, cy], fill=(156, 122, 80, 255), width=2)
    d.line([cx, cy - 16, cx, cy + 16], fill=(156, 122, 80, 255), width=2)

    # Top floor shadow cast by north wall
    for dy, alpha_mul in enumerate([0.70, 0.80, 0.88, 0.94]):
        y = 56 + dy
        for x in range(16, aw - 16):
            r, g, b, a = im.getpixel((x, y))
            im.putpixel((x, y), (int(r * alpha_mul), int(g * alpha_mul), int(b * alpha_mul), a))

    # 4. Heavy stone perimeter walls (outer strips only!)
    w_top = (140, 130, 120, 255)
    w_mid = (106, 98, 92, 255)
    w_dk = (70, 62, 58, 255)
    w_hi = (176, 166, 152, 255)
    rect(d, 0, 0, aw - 1, 14, OUTLINE)
    rect(d, 0, 0, 15, ah - 1, OUTLINE)
    rect(d, aw - 16, 0, aw - 1, ah - 1, OUTLINE)
    rect(d, 0, ah - 19, aw - 1, ah - 1, OUTLINE)
    # Stone coping rims
    rect(d, 2, 2, aw - 3, 11, w_top)
    rect(d, 2, 2, aw - 3, 4, w_hi)
    rect(d, 2, 9, aw - 3, 11, w_dk)
    rect(d, 2, 2, 13, ah - 3, w_top)
    rect(d, 11, 12, 13, ah - 15, w_dk)
    rect(d, aw - 14, 2, aw - 3, ah - 3, w_top)
    rect(d, aw - 14, 12, aw - 12, ah - 15, w_dk)
    rect(d, 2, ah - 18, aw - 3, ah - 3, w_top)
    rect(d, 2, ah - 18, aw - 3, ah - 16, w_hi)
    rect(d, 2, ah - 5, aw - 3, ah - 3, w_dk)
    for x in range(16, aw - 14, 22):
        rect(d, x, 2, x, 11, w_dk)
        if x < 194 or x > 254:
            rect(d, x, ah - 17, x, ah - 4, w_dk)
    for y in range(14, ah - 18, 22):
        rect(d, 2, y, 13, y, w_dk)
        rect(d, aw - 14, y, aw - 3, y, w_dk)

    # North wall face (y=12..55)
    rect(d, 14, 12, aw - 15, 55, w_mid)
    for row_i, by in enumerate(range(12, 50, 10)):
        rect(d, 14, by, aw - 15, by, w_dk)
        off = 12 if (row_i % 2) == 1 else 0
        for bx in range(14 + off, aw - 15, 24):
            rect(d, bx, by, bx, min(49, by + 9), w_dk)
    rect(d, 14, 50, aw - 15, 51, w_hi)
    rect(d, 14, 52, aw - 15, 54, w_dk)
    rect(d, 14, 55, aw - 15, 55, OUTLINE)

    # 5. Central Iron Portcullis Fighter Gate (x=198..250, y=14..55)
    gx0, gx1 = cx - 26, cx + 26
    rect(d, gx0 - 4, 13, gx1 + 4, 55, OUTLINE)
    rect(d, gx0 - 3, 14, gx1 + 3, 54, w_hi)
    rect(d, gx0, 18, gx1, 54, (24, 20, 22, 255))
    # Iron vertical & horizontal bars
    for bx in range(gx0 + 5, gx1, 7):
        rect(d, bx, 18, bx + 2, 54, (66, 68, 76, 255))
        rect(d, bx, 18, bx, 54, (110, 114, 124, 255))
    for by in (28, 40, 50):
        rect(d, gx0 + 1, by, gx1 - 1, by + 2, (58, 60, 68, 255))
        rect(d, gx0 + 1, by, gx1 - 1, by, (104, 108, 118, 255))

    # 6. Fluted heavy stone pilasters & twin crimson arena banners
    for px in (48, 122, 326, 400):
        draw_pillar(im, px, 13, 55, w_hi, w_top, w_dk)
    for bx in (154, 294):
        rect(d, bx - 9, 17, bx + 9, 44, OUTLINE)
        rect(d, bx - 8, 18, bx + 8, 20, (212, 174, 78, 255))
        rect(d, bx - 7, 21, bx + 7, 42, (158, 42, 46, 255))
        rect(d, bx - 5, 23, bx + 5, 39, (186, 56, 54, 255))
        rect(d, bx - 2, 26, bx + 2, 35, (232, 196, 94, 255))
        # Swallowtail cut at bottom of banner
        rect(d, bx - 2, 41, bx + 2, 44, w_mid)

    # 7. Four wrought-iron wall torch sconces (aligned with InteriorAtmosphere flames!)
    for tx in (86, 178, 270, 362):
        rect(d, tx - 3, 28, tx + 3, 41, OUTLINE)
        rect(d, tx - 2, 29, tx + 2, 32, (88, 92, 102, 255))
        rect(d, tx - 1, 33, tx + 1, 40, (66, 68, 76, 255))
        rect(d, tx - 1, 29, tx + 1, 30, (242, 178, 68, 255))

    # 8. South arena entry threshold at x=196..252
    ex0, ex1 = cx - 28, cx + 28
    rect(d, ex0 - 2, ah - 20, ex1 + 2, ah - 1, OUTLINE)
    rect(d, ex0, ah - 19, ex1, ah - 3, w_top)
    rect(d, ex0, ah - 19, ex1, ah - 17, w_hi)
    rect(d, ex0 + 2, ah - 11, ex1 - 2, ah - 11, w_dk)
    for px in (ex0 - 4, ex1 + 1):
        rect(d, px, ah - 21, px + 3, ah - 2, OUTLINE)
        rect(d, px + 1, ah - 20, px + 2, ah - 4, w_hi)
    # Stone step ramp into sand pit
    rect(d, ex0 + 4, ah - 42, ex1 - 4, ah - 20, OUTLINE)
    rect(d, ex0 + 5, ah - 41, ex1 - 5, ah - 21, (154, 142, 126, 255))
    rect(d, ex0 + 5, ah - 34, ex1 - 5, ah - 34, w_dk)
    rect(d, ex0 + 5, ah - 27, ex1 - 5, ah - 27, w_dk)

    im.save(f"{OUT}/int_hall_arena.png")
    im.save("/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch/cycle4_arena_hall_check.png")


if __name__ == "__main__":
    build_temple()
    build_arsip()
    build_cathedral()
    build_kinn()
    build_arena()
    # Save 2x2 preview sheet for visual self-review
    prev = Image.new("RGB", (W * 2 + 24, H * 2 + 24), (16, 14, 14))
    for i, fn in enumerate(["int_hall_temple.png", "int_hall_arsip.png", "int_hall_cathedral.png", "int_hall_kinn.png"]):
        im = Image.open(f"{OUT}/{fn}").convert("RGB")
        prev.paste(im, (8 + (i % 2) * (W + 8), 8 + (i // 2) * (H + 8)))
    prev.save("/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch/cycle3_halls_check.png")
    print("Built all 5 architectural interior halls (incl. arena) + preview.")

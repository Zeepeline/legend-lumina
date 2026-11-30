#!/usr/bin/env python3
"""Generate godot/assets/art/buildings/building_kit.png (256x256, 16x16 grid)
for the reusable @tool ModularHouse system in Legenda Lumina.

Atlas Layout (16x16 tiles, 16 cols x 16 rows):
- Row 0: Timber Wall Ground Floor (col 0: L, 1: Mid, 2: Mid2, 3: R) + Upper Floor (col 4: L, 5: Mid, 6: Mid2, 7: R)
- Row 1: Noble Stone Ground Floor (col 0..3) + Upper Floor (col 4..7)
- Row 2: Rustic Wood Ground Floor (col 0..3) + Upper Floor (col 4..7)
- Row 3: Grayscale Roof Shingles (for palette-swap shader!):
         col 0: Top-L, 1: Top-Mid, 2: Top-R, 3: Mid-L, 4: Mid, 5: Mid-R, 6: Bot-L, 7: Bot-Mid, 8: Bot-R, 9: Ridge-Cap
- Row 4: Gable Triangle Wall Fill (Timber col 0..2, Noble col 3..5, Rustic col 6..8) + Chimney (col 9: base, 10: top)
- Row 5: Doors (16x32 spanning rows 5-6):
         col 0: WoodArch, col 1: StoneArch, col 2-3: DoubleGrand (32x32), col 4-5: ShopWide (32x32)
- Row 7: Windows (16x16):
         col 0: WoodDark, 1: WoodLit, 2: ArchDark, 3: ArchLit, 4: FlowerBox, 5: WallLamp
- Row 8: Awnings (16x16 repeatable strip):
         col 0: RedWhite, 1: BlueWhite, 2: GreenWhite, 3: OrangeWhite, 4: PurpleWhite
- Row 9: Shop Signs (16x16):
         col 0: Tavern, 1: Weapon, 2: Potion, 3: Magic, 4: Clinic (Red Cross)
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT = ROOT / "godot/assets/art/buildings/building_kit.png"
OL = (28, 20, 28, 255)


def rect(d: ImageDraw.ImageDraw, x0, y0, x1, y1, col):
    d.rectangle([x0, y0, x1, y1], fill=col)


def draw_stone_base(d: ImageDraw.ImageDraw, ox: int, oy: int, tone="city"):
    if tone == "city":
        bg, b1, b2, hi, moss = (104, 100, 92, 255), (146, 141, 128, 255), (130, 125, 114, 255), (170, 165, 150, 255), (96, 122, 74, 255)
    elif tone == "noble":
        bg, b1, b2, hi, moss = (146, 142, 134, 255), (206, 200, 188, 255), (190, 184, 172, 255), (226, 222, 210, 255), (170, 166, 156, 255)
    else:
        bg, b1, b2, hi, moss = (76, 68, 64, 255), (114, 102, 94, 255), (98, 88, 82, 255), (134, 122, 112, 255), (84, 98, 66, 255)
    rect(d, ox, oy, ox + 15, oy + 15, bg)
    blocks = [(1, 1, 6, 6, b1), (8, 1, 14, 6, b2), (1, 9, 4, 14, b2), (6, 9, 12, 14, b1), (13, 9, 14, 14, b2)]
    for x0, y0, x1, y1, col in blocks:
        rect(d, ox + x0, oy + y0, ox + x1, oy + y1, col)
        d.line([(ox + x0, oy + y0), (ox + x1, oy + y0)], fill=hi)
    # Moss / wear accent
    rect(d, ox + 2, oy + 13, ox + 4, oy + 14, moss)
    rect(d, ox + 10, oy + 13, ox + 11, oy + 14, moss)


def draw_timber_wall(d: ImageDraw.ImageDraw, ox: int, oy: int, left: bool, right: bool, ground: bool):
    plaster = (232, 218, 184, 255)
    plaster_sh = (212, 196, 162, 255)
    wood_d = (108, 62, 32, 255)
    wood_m = (154, 94, 48, 255)
    wood_h = (186, 122, 66, 255)

    if ground:
        draw_stone_base(d, ox, oy, "city")
        # Upper plaster half on ground floor
        rect(d, ox, oy, ox + 15, oy + 8, plaster)
        rect(d, ox, oy + 7, ox + 15, oy + 8, plaster_sh)
        rect(d, ox, oy + 8, ox + 15, oy + 10, wood_d)
        rect(d, ox, oy + 9, ox + 15, oy + 9, wood_m)
    else:
        rect(d, ox, oy, ox + 15, oy + 15, plaster)
        rect(d, ox, oy + 13, ox + 15, oy + 15, wood_d)
        rect(d, ox, oy + 14, ox + 15, oy + 14, wood_m)
        rect(d, ox, oy, ox + 15, oy + 1, wood_m)
        # Subtle vertical timber post
        rect(d, ox + 7, oy + 1, ox + 8, oy + 13, wood_m)
        rect(d, ox + 7, oy + 1, ox + 7, oy + 13, wood_h)

    if left:
        rect(d, ox, oy, ox + 2, oy + 15, wood_d)
        rect(d, ox + 1, oy, ox + 1, oy + 15, wood_m)
        d.line([(ox, oy), (ox, oy + 15)], fill=OL)
    if right:
        rect(d, ox + 13, oy, ox + 15, oy + 15, wood_d)
        rect(d, ox + 14, oy, ox + 14, oy + 15, wood_m)
        d.line([(ox + 15, oy), (ox + 15, oy + 15)], fill=OL)
    if ground:
        d.line([(ox, oy + 15), (ox + 15, oy + 15)], fill=OL)


def draw_noble_wall(d: ImageDraw.ImageDraw, ox: int, oy: int, left: bool, right: bool, ground: bool):
    cream = (238, 230, 210, 255)
    cream_sh = (218, 208, 186, 255)
    trim = (192, 180, 156, 255)
    gold = (214, 178, 92, 255)

    if ground:
        draw_stone_base(d, ox, oy, "noble")
        rect(d, ox, oy, ox + 15, oy + 9, cream)
        rect(d, ox, oy + 8, ox + 15, oy + 9, trim)
    else:
        rect(d, ox, oy, ox + 15, oy + 15, cream)
        rect(d, ox, oy + 13, ox + 15, oy + 15, trim)
        rect(d, ox, oy, ox + 15, oy + 1, gold)
        d.line([(ox, oy + 7), (ox + 15, oy + 7)], fill=cream_sh)

    if left:
        rect(d, ox, oy, ox + 2, oy + 15, trim)
        d.line([(ox, oy), (ox, oy + 15)], fill=OL)
    if right:
        rect(d, ox + 13, oy, ox + 15, oy + 15, trim)
        d.line([(ox + 15, oy), (ox + 15, oy + 15)], fill=OL)
    if ground:
        d.line([(ox, oy + 15), (ox + 15, oy + 15)], fill=OL)


def draw_rustic_wall(d: ImageDraw.ImageDraw, ox: int, oy: int, left: bool, right: bool, ground: bool):
    plank1 = (158, 114, 74, 255)
    plank2 = (138, 96, 62, 255)
    seam = (92, 60, 36, 255)
    beam = (82, 52, 32, 255)

    if ground:
        draw_stone_base(d, ox, oy, "rustic")
        for py in range(0, 9, 3):
            rect(d, ox, oy + py, ox + 15, oy + py + 1, plank1 if (py // 3) % 2 == 0 else plank2)
            d.line([(ox, oy + py + 2), (ox + 15, oy + py + 2)], fill=seam)
    else:
        for py in range(0, 15, 3):
            rect(d, ox, oy + py, ox + 15, oy + py + 1, plank1 if (py // 3) % 2 == 0 else plank2)
            d.line([(ox, oy + py + 2), (ox + 15, oy + py + 2)], fill=seam)
        rect(d, ox, oy + 14, ox + 15, oy + 15, beam)

    if left:
        rect(d, ox, oy, ox + 2, oy + 15, beam)
        d.line([(ox, oy), (ox, oy + 15)], fill=OL)
    if right:
        rect(d, ox + 13, oy, ox + 15, oy + 15, beam)
        d.line([(ox + 15, oy), (ox + 15, oy + 15)], fill=OL)
    if ground:
        d.line([(ox, oy + 15), (ox + 15, oy + 15)], fill=OL)


def draw_roof_tiles(d: ImageDraw.ImageDraw):
    # Row 3 (y=48..63): Neutral grayscale shingles (values 60..235) for clean shader recolor!
    # 0:Top-L, 1:Top-M, 2:Top-R, 3:Mid-L, 4:Mid, 5:Mid-R, 6:Bot-L, 7:Bot-M, 8:Bot-R, 9:RidgeCap
    oy = 48
    dark = (72, 72, 72, 255)
    mid = (146, 146, 146, 255)
    hi = (206, 206, 206, 255)
    ridge = (232, 232, 232, 255)

    for col in range(9):
        ox = col * 16
        is_top = col < 3
        is_bot = col >= 6
        is_l = col % 3 == 0
        is_r = col % 3 == 2

        rect(d, ox, oy, ox + 15, oy + 15, dark)
        # Shingle rows (4 rows of 4px each, brick-staggered)
        for row_i in range(4):
            ry = oy + row_i * 4
            shift = 0 if row_i % 2 == 0 else 4
            for sx in range(-4, 16, 8):
                x0 = max(ox, ox + sx + shift)
                x1 = min(ox + 15, ox + sx + shift + 6)
                if x1 > x0:
                    rect(d, x0, ry, x1, ry + 2, mid)
                    d.line([(x0, ry), (x1, ry)], fill=hi)
        if is_top:
            rect(d, ox, oy, ox + 15, oy + 2, ridge)
            d.line([(ox, oy), (ox + 15, oy)], fill=OL)
            d.line([(ox, oy + 3), (ox + 15, oy + 3)], fill=dark)
        if is_bot:
            rect(d, ox, oy + 13, ox + 15, oy + 14, dark)
            d.line([(ox, oy + 15), (ox + 15, oy + 15)], fill=OL)
        if is_l:
            d.line([(ox, oy), (ox, oy + 15)], fill=OL)
            d.line([(ox + 1, oy + 1), (ox + 1, oy + 14)], fill=hi)
        if is_r:
            d.line([(ox + 15, oy), (ox + 15, oy + 15)], fill=OL)
            d.line([(ox + 14, oy + 1), (ox + 14, oy + 14)], fill=dark)

    # Col 9: Vertical Ridge Beam / Gable Trim
    ox = 9 * 16
    rect(d, ox + 5, oy, ox + 10, oy + 15, mid)
    rect(d, ox + 6, oy, ox + 8, oy + 15, ridge)
    d.line([(ox + 5, oy), (ox + 5, oy + 15)], fill=OL)
    d.line([(ox + 10, oy), (ox + 10, oy + 15)], fill=OL)


def draw_chimney(d: ImageDraw.ImageDraw):
    # Row 4 col 9 (base), col 10 (top)
    oy = 64
    for col, top in [(9, False), (10, True)]:
        ox = col * 16
        rect(d, ox + 3, oy, ox + 12, oy + 15, (124, 118, 112, 255))
        for ry in range(1, 15, 4):
            d.line([(ox + 3, oy + ry), (ox + 12, oy + ry)], fill=(86, 82, 78, 255))
        d.line([(ox + 3, oy), (ox + 3, oy + 15)], fill=OL)
        d.line([(ox + 12, oy), (ox + 12, oy + 15)], fill=OL)
        if top:
            rect(d, ox + 2, oy + 1, ox + 13, oy + 4, (96, 92, 88, 255))
            d.rectangle([ox + 2, oy + 1, ox + 13, oy + 4], outline=OL)


def draw_doors(d: ImageDraw.ImageDraw):
    # Rows 5-6 (y=80..111)
    oy = 80
    # Col 0 (16x32): WoodArch
    ox = 0
    d.rounded_rectangle([ox + 2, oy + 10, ox + 13, oy + 31], radius=5, fill=(116, 72, 40, 255), outline=OL)
    d.rounded_rectangle([ox + 4, oy + 12, ox + 11, oy + 30], radius=4, fill=(144, 92, 52, 255))
    d.line([(ox + 7, oy + 12), (ox + 7, oy + 30)], fill=(92, 54, 28, 255))
    rect(d, ox + 10, oy + 21, ox + 11, oy + 22, (220, 186, 92, 255))

    # Col 1 (16x32): StoneArch
    ox = 16
    d.rounded_rectangle([ox + 1, oy + 8, ox + 14, oy + 31], radius=6, fill=(154, 150, 140, 255), outline=OL)
    d.rounded_rectangle([ox + 3, oy + 11, ox + 12, oy + 30], radius=5, fill=(120, 74, 42, 255), outline=OL)
    d.line([(ox + 7, oy + 12), (ox + 7, oy + 30)], fill=(84, 48, 26, 255))
    rect(d, ox + 9, oy + 21, ox + 10, oy + 22, (226, 196, 102, 255))

    # Col 2-3 (32x32): DoubleGrand
    ox = 32
    d.rounded_rectangle([ox + 3, oy + 6, ox + 28, oy + 31], radius=10, fill=(168, 162, 150, 255), outline=OL)
    d.rounded_rectangle([ox + 6, oy + 10, ox + 25, oy + 30], radius=8, fill=(134, 82, 44, 255), outline=OL)
    d.line([(ox + 15, oy + 10), (ox + 15, oy + 30)], fill=OL)
    d.line([(ox + 16, oy + 10), (ox + 16, oy + 30)], fill=(172, 114, 64, 255))
    rect(d, ox + 12, oy + 20, ox + 13, oy + 22, (234, 200, 98, 255))
    rect(d, ox + 18, oy + 20, ox + 19, oy + 22, (234, 200, 98, 255))

    # Col 4-5 (32x32): ShopWide (arched display + door)
    ox = 64
    rect(d, ox + 2, oy + 10, ox + 29, oy + 31, (108, 66, 36, 255))
    d.rectangle([ox + 2, oy + 10, ox + 29, oy + 31], outline=OL)
    rect(d, ox + 4, oy + 12, ox + 15, oy + 25, (252, 214, 112, 255))
    d.line([(ox + 10, oy + 12), (ox + 10, oy + 25)], fill=(96, 58, 32, 255))
    d.line([(ox + 4, oy + 18), (ox + 15, oy + 18)], fill=(96, 58, 32, 255))
    rect(d, ox + 18, oy + 12, ox + 27, oy + 30, (142, 90, 50, 255))
    d.rectangle([ox + 18, oy + 12, ox + 27, oy + 30], outline=OL)


def draw_windows_and_deco(d: ImageDraw.ImageDraw):
    # Row 7 (y=112..127)
    oy = 112
    # 0: WoodDark, 1: WoodLit
    for idx, glass in [(0, (54, 72, 98, 255)), (1, (252, 214, 112, 255))]:
        ox = idx * 16
        rect(d, ox + 2, oy + 2, ox + 13, oy + 13, (112, 68, 38, 255))
        d.rectangle([ox + 2, oy + 2, ox + 13, oy + 13], outline=OL)
        rect(d, ox + 4, oy + 4, ox + 11, oy + 11, glass)
        d.line([(ox + 7, oy + 4), (ox + 7, oy + 11)], fill=(92, 54, 30, 255))
        d.line([(ox + 4, oy + 7), (ox + 11, oy + 7)], fill=(92, 54, 30, 255))

    # 2: ArchDark, 3: ArchLit
    for idx, glass in [(2, (58, 78, 108, 255)), (3, (255, 224, 128, 255))]:
        ox = idx * 16
        d.rounded_rectangle([ox + 2, oy + 1, ox + 13, oy + 14], radius=5, fill=(138, 130, 116, 255), outline=OL)
        d.rounded_rectangle([ox + 4, oy + 3, ox + 11, oy + 12], radius=4, fill=glass)
        d.line([(ox + 7, oy + 3), (ox + 7, oy + 12)], fill=(92, 86, 76, 255))

    # 4: FlowerBox
    ox = 4 * 16
    rect(d, ox + 2, oy + 8, ox + 13, oy + 13, (124, 76, 44, 255))
    d.rectangle([ox + 2, oy + 8, ox + 13, oy + 13], outline=OL)
    rect(d, ox + 3, oy + 5, ox + 12, oy + 8, (64, 138, 68, 255))
    for fx, col in [(4, (248, 114, 148, 255)), (7, (252, 224, 96, 255)), (10, (248, 114, 148, 255))]:
        rect(d, ox + fx, oy + 5, ox + fx + 1, oy + 6, col)

    # 5: WallLamp
    ox = 5 * 16
    rect(d, ox + 6, oy + 4, ox + 9, oy + 10, (62, 60, 68, 255))
    d.rectangle([ox + 5, oy + 4, ox + 10, oy + 10], outline=OL)
    rect(d, ox + 6, oy + 5, ox + 9, oy + 9, (255, 220, 110, 255))


def draw_awnings(d: ImageDraw.ImageDraw):
    # Row 8 (y=128..143)
    oy = 128
    colors = [
        (204, 54, 48, 255),   # 0: RedWhite
        (56, 102, 178, 255),  # 1: BlueWhite
        (58, 142, 76, 255),   # 2: GreenWhite
        (216, 128, 44, 255),  # 3: OrangeWhite
        (134, 74, 168, 255),  # 4: PurpleWhite
    ]
    white = (244, 238, 226, 255)
    for idx, c in enumerate(colors):
        ox = idx * 16
        for s in range(4):
            col = c if s % 2 == 0 else white
            rect(d, ox + s * 4, oy + 2, ox + s * 4 + 3, oy + 12, col)
            # Scalloped darker bottom edge
            dc = (max(0, col[0] - 42), max(0, col[1] - 42), max(0, col[2] - 42), 255)
            rect(d, ox + s * 4, oy + 11, ox + s * 4 + 3, oy + 13, dc)
        d.line([(ox, oy + 2), (ox + 15, oy + 2)], fill=OL)
        d.line([(ox, oy + 14), (ox + 15, oy + 14)], fill=OL)


def draw_signs(d: ImageDraw.ImageDraw):
    # Row 9 (y=144..159)
    oy = 144
    for idx in range(5):
        ox = idx * 16
        rect(d, ox + 2, oy + 2, ox + 13, oy + 13, (142, 92, 52, 255))
        d.rectangle([ox + 2, oy + 2, ox + 13, oy + 13], outline=OL)
        if idx == 0:  # Tavern mug
            rect(d, ox + 5, oy + 6, ox + 10, oy + 11, (242, 194, 72, 255))
            rect(d, ox + 5, oy + 4, ox + 10, oy + 6, (250, 246, 236, 255))
        elif idx == 1:  # Weapon sword
            d.line([(ox + 5, oy + 11), (ox + 11, oy + 5)], fill=(214, 222, 234, 255), width=2)
        elif idx == 2:  # Potion flask
            d.ellipse([ox + 5, oy + 6, ox + 10, oy + 11], fill=(224, 68, 92, 255))
            rect(d, ox + 7, oy + 4, ox + 8, oy + 6, (214, 222, 234, 255))
        elif idx == 3:  # Magic crystal
            d.polygon([(ox + 8, oy + 4), (ox + 11, oy + 8), (ox + 8, oy + 12), (ox + 5, oy + 8)], fill=(86, 186, 246, 255))
        elif idx == 4:  # Clinic red cross on white shield
            rect(d, ox + 3, oy + 3, ox + 12, oy + 12, (244, 240, 234, 255))
            rect(d, ox + 7, oy + 4, ox + 8, oy + 11, (206, 48, 48, 255))
            rect(d, ox + 4, oy + 7, ox + 11, oy + 8, (206, 48, 48, 255))


def main():
    im = Image.new("RGBA", (256, 256), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)

    # Row 0: Timber walls (ground 0..3, upper 4..7)
    for c, (l, r) in enumerate([(True, False), (False, False), (False, False), (False, True)]):
        draw_timber_wall(d, c * 16, 0, l, r, True)
        draw_timber_wall(d, (c + 4) * 16, 0, l, r, False)
        draw_noble_wall(d, c * 16, 16, l, r, True)
        draw_noble_wall(d, (c + 4) * 16, 16, l, r, False)
        draw_rustic_wall(d, c * 16, 32, l, r, True)
        draw_rustic_wall(d, (c + 4) * 16, 32, l, r, False)

    draw_roof_tiles(d)
    draw_chimney(d)
    draw_doors(d)
    draw_windows_and_deco(d)
    draw_awnings(d)
    draw_signs(d)

    im.save(OUT)
    print(f"Saved modular building kit -> {OUT} {im.size}")


if __name__ == "__main__":
    main()

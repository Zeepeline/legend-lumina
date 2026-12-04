#!/usr/bin/env python3
"""Generate pixel-art assets for T-28 (Homestead Exterior Upgrades & Loft Armory Stands).

Outputs:
  - godot/assets/art/interior/armory_display_stands.png (96x28: 2 stands of 48x28)
  - godot/assets/art/props/home_exterior_upgrades.png   (192x96: modular exterior ornaments)

Palette strictly follows docs/ART_BIBLE.md: warm colored outlines (zero pure #000000),
top-left sunlit shading, crisp integer pixel art.
"""

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_STANDS = ROOT / "godot/assets/art/interior/armory_display_stands.png"
OUT_EXT = ROOT / "godot/assets/art/props/home_exterior_upgrades.png"

# Warm pixel-art palette (0 pure black!)
OUT_WOOD = (58, 36, 26, 255)
WOOD_DARK = (92, 58, 38, 255)
WOOD_MID = (132, 86, 54, 255)
WOOD_HI = (172, 118, 74, 255)
WOOD_PALE = (204, 152, 102, 255)

BRASS_OUT = (86, 56, 24, 255)
BRASS_MID = (196, 146, 56, 255)
BRASS_HI = (242, 208, 108, 255)

VELVET_DARK = (96, 24, 34, 255)
VELVET_MID = (142, 36, 48, 255)
VELVET_HI = (178, 52, 64, 255)

IRON_OUT = (42, 46, 58, 255)
IRON_DARK = (74, 82, 98, 255)
IRON_MID = (118, 130, 148, 255)
IRON_HI = (168, 182, 198, 255)

LEAF_OUT = (38, 66, 36, 255)
LEAF_DARK = (58, 104, 48, 255)
LEAF_MID = (92, 148, 62, 255)
LEAF_HI = (138, 192, 84, 255)

FLWR_RED = (224, 82, 74, 255)
FLWR_YEL = (246, 210, 86, 255)
FLWR_WHT = (248, 244, 228, 255)
FLWR_BLU = (106, 174, 232, 255)

CRYSTAL_OUT = (32, 64, 104, 255)
CRYSTAL_MID = (74, 168, 232, 255)
CRYSTAL_HI = (172, 234, 255, 255)
CRYSTAL_CORE = (242, 252, 255, 255)

GLASS_DAY_DARK = (64, 98, 138, 255)
GLASS_DAY_MID = (96, 142, 188, 255)
GLASS_DAY_HI = (162, 206, 236, 255)

GLASS_NIGHT_OUT = (168, 102, 36, 255)
GLASS_NIGHT_MID = (238, 178, 74, 255)
GLASS_NIGHT_HI = (255, 236, 168, 255)

WATER_MID = (78, 146, 184, 255)
WATER_HI = (146, 208, 234, 255)
SHADOW = (44, 30, 24, 90)
CREAM = (240, 224, 192, 255)
POT_TERRACOTTA = (182, 94, 58, 255)
POT_DARK = (124, 58, 36, 255)


def rect(img: Image.Image, x: int, y: int, w: int, h: int, col: tuple[int, int, int, int]) -> None:
    d = ImageDraw.Draw(img)
    d.rectangle([x, y, x + w - 1, y + h - 1], fill=col)


def px(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def build_armory_stands() -> None:
    # 104x36: [0..51] Weapon Display Cabinet (2 rows x 3 bays for 14x14 icons at 1:1),
    #         [52..103] Armor Mannequin Bench (4 posts for 14x14 armor icons at 1:1)
    im = Image.new("RGBA", (104, 36), (0, 0, 0, 0))

    # --- STAND 1: WEAPON DISPLAY CABINET (0..51, 0..35) ---
    rect(im, 2, 32, 48, 3, SHADOW)
    rect(im, 2, 2, 48, 31, OUT_WOOD)
    rect(im, 3, 3, 46, 29, WOOD_MID)
    rect(im, 3, 3, 46, 2, WOOD_HI)
    rect(im, 4, 3, 44, 1, WOOD_PALE)
    rect(im, 3, 29, 46, 3, WOOD_DARK)
    # Feet
    rect(im, 4, 32, 5, 2, OUT_WOOD)
    rect(im, 5, 32, 3, 1, WOOD_DARK)
    rect(im, 43, 32, 5, 2, OUT_WOOD)
    rect(im, 44, 32, 3, 1, WOOD_DARK)
    # Recessed crimson velvet showcase (42x22) divided into upper & lower shelf
    rect(im, 4, 6, 44, 23, OUT_WOOD)
    rect(im, 5, 7, 42, 21, VELVET_MID)
    rect(im, 5, 7, 42, 2, VELVET_DARK)
    # Center oak divider shelf between top 3 and bottom 3 weapons
    rect(im, 5, 17, 42, 2, OUT_WOOD)
    rect(im, 5, 17, 42, 1, WOOD_HI)
    # Vertical subtle dividers
    for sx in (18, 33):
        rect(im, sx, 7, 1, 21, WOOD_DARK)
    # Top brass crest & bottom nameplate
    rect(im, 20, 1, 12, 3, BRASS_OUT)
    rect(im, 21, 2, 10, 1, BRASS_HI)
    rect(im, 19, 30, 14, 2, BRASS_OUT)
    rect(im, 20, 30, 12, 1, BRASS_MID)
    px(im, 21, 30, BRASS_HI)
    for rx, ry in ((4, 4), (47, 4), (4, 30), (47, 30)):
        px(im, rx, ry, BRASS_HI)

    # --- STAND 2: ARMOR MANNEQUIN BENCH (52..103, 0..35) ---
    ox = 52
    rect(im, ox + 2, 32, 48, 3, SHADOW)
    # Lower oak bench pedestal (y=19..33)
    rect(im, ox + 2, 19, 48, 14, OUT_WOOD)
    rect(im, ox + 3, 20, 46, 12, WOOD_MID)
    rect(im, ox + 3, 20, 46, 2, WOOD_HI)
    rect(im, ox + 4, 20, 44, 1, WOOD_PALE)
    rect(im, ox + 3, 29, 46, 3, WOOD_DARK)
    # Feet
    rect(im, ox + 4, 32, 5, 2, OUT_WOOD)
    rect(im, ox + 5, 32, 3, 1, WOOD_DARK)
    rect(im, ox + 43, 32, 5, 2, OUT_WOOD)
    rect(im, ox + 44, 32, 3, 1, WOOD_DARK)
    # Velvet runner on bench front
    rect(im, ox + 5, 22, 42, 6, OUT_WOOD)
    rect(im, ox + 6, 23, 40, 4, VELVET_MID)
    rect(im, ox + 6, 23, 40, 1, VELVET_DARK)
    # 4 upright mannequin bust posts (centers at x=8, 20, 32, 44 -> 12px spacing)
    for cx in (8, 20, 32, 44):
        rect(im, ox + cx - 2, 6, 5, 14, OUT_WOOD)
        rect(im, ox + cx - 1, 7, 3, 12, WOOD_DARK)
        rect(im, ox + cx - 1, 7, 1, 11, WOOD_MID)
        # Shoulder crossbar
        rect(im, ox + cx - 4, 10, 9, 3, OUT_WOOD)
        rect(im, ox + cx - 3, 11, 7, 1, WOOD_HI)
        # Brass finial top
        rect(im, ox + cx - 1, 4, 3, 2, BRASS_OUT)
        px(im, ox + cx, 4, BRASS_HI)
    # Bottom brass nameplate
    rect(im, ox + 19, 30, 14, 2, BRASS_OUT)
    rect(im, ox + 20, 30, 12, 1, BRASS_MID)
    px(im, ox + 21, 30, BRASS_HI)
    for rx, ry in ((ox + 4, 21), (ox + 47, 21), (ox + 4, 30), (ox + 47, 30)):
        px(im, rx, ry, BRASS_HI)

    OUT_STANDS.parent.mkdir(parents=True, exist_ok=True)
    im.save(OUT_STANDS)
    print(f"Wrote {OUT_STANDS} ({im.size})")


def build_exterior_upgrades() -> None:
    """Atlas 192x96 with crisp modular regions:
    Row 0 (y=0..47):
      - workshop_anvil:     Rect(0,   0, 40, 28)  # Anvil on oak stump + tool rack + water quench bucket
      - kitchen_flowerbox:  Rect(40,  0, 24, 14)  # Lush herb/flower windowbox for left-wing windows
      - kitchen_basket:     Rect(64,  0, 18, 16)  # Woven spice basket + honey jar
      - arcane_lantern:     Rect(84,  0, 18, 36)  # Carved oak post + floating sapphire Lumina crystal lantern
      - gallery_dormer_day: Rect(104, 0, 26, 22)  # Arched loft attic window (day sky glass)
      - gallery_dormer_nit: Rect(132, 0, 26, 22)  # Arched loft attic window (warm lit night glass)
      - gallery_banner:     Rect(160, 0, 16, 22)  # Crimson-gold Lumina crest hanging banner
    Row 1 (y=48..95):
      - collection_bunting: Rect(0,  48, 72, 16)  # Warm hero festival bunting garland under left-wing eaves
    """
    im = Image.new("RGBA", (192, 96), (0, 0, 0, 0))

    # 1. WORKSHOP: Anvil on oak stump + hammer/tongs rack + quench bucket (0,0, 40x28)
    rect(im, 2, 23, 36, 4, SHADOW)
    # Tool rack on left (x=3..14, y=6..23)
    rect(im, 3, 6, 12, 18, OUT_WOOD)
    rect(im, 4, 7, 10, 16, WOOD_MID)
    rect(im, 4, 7, 10, 2, WOOD_HI)
    rect(im, 5, 10, 8, 11, WOOD_DARK)
    # Hanging hammer & tongs inside rack
    rect(im, 6, 11, 3, 2, IRON_HI)
    rect(im, 7, 13, 1, 7, WOOD_PALE)
    rect(im, 10, 11, 2, 4, IRON_MID)
    rect(im, 10, 15, 2, 5, IRON_DARK)
    # Oak tree stump in center (x=16..27, y=14..24)
    rect(im, 16, 14, 12, 11, OUT_WOOD)
    rect(im, 17, 15, 10, 9, WOOD_MID)
    rect(im, 17, 15, 4, 8, WOOD_HI)
    rect(im, 23, 15, 4, 9, WOOD_DARK)
    rect(im, 18, 16, 1, 6, WOOD_DARK)
    # Iron anvil sitting firmly on stump (x=14..29, y=8..16)
    rect(im, 15, 9, 14, 4, IRON_OUT)
    rect(im, 13, 10, 4, 2, IRON_OUT)  # horn left
    rect(im, 14, 10, 3, 1, IRON_HI)
    rect(im, 16, 10, 12, 2, IRON_MID)
    rect(im, 16, 10, 10, 1, IRON_HI)
    rect(im, 18, 13, 8, 3, IRON_OUT)
    rect(im, 19, 13, 6, 2, IRON_DARK)
    rect(im, 17, 15, 10, 2, IRON_OUT)
    rect(im, 18, 15, 8, 1, IRON_MID)
    # Quench water bucket on right (x=29..37, y=15..24)
    rect(im, 29, 15, 9, 10, OUT_WOOD)
    rect(im, 30, 16, 7, 8, WOOD_MID)
    rect(im, 30, 16, 7, 2, WATER_MID)
    rect(im, 31, 16, 4, 1, WATER_HI)
    rect(im, 30, 19, 7, 1, IRON_DARK)
    rect(im, 30, 22, 7, 1, IRON_DARK)

    # 2. KITCHEN FLOWERBOX (40,0, 24x14) — fits exactly under left-wing windows
    ox = 40
    # Wooden planter trough (y=6..13)
    rect(im, ox + 2, 6, 20, 7, OUT_WOOD)
    rect(im, ox + 3, 7, 18, 5, WOOD_MID)
    rect(im, ox + 3, 7, 18, 1, WOOD_HI)
    rect(im, ox + 3, 10, 18, 2, WOOD_DARK)
    # Iron brackets underneath
    rect(im, ox + 5, 12, 2, 2, IRON_OUT)
    rect(im, ox + 17, 12, 2, 2, IRON_OUT)
    # Lush herb leaves spilling over top (y=1..7)
    for bx, bw, bh in ((2, 6, 6), (6, 7, 7), (11, 7, 7), (16, 6, 6)):
        rect(im, ox + bx, 7 - bh, bw, bh, LEAF_OUT)
        rect(im, ox + bx + 1, 8 - bh, bw - 2, bh - 2, LEAF_MID)
        rect(im, ox + bx + 1, 8 - bh, max(1, bw - 3), 2, LEAF_HI)
    # Colorful herb blooms (red, yellow, cream, sky)
    for fx, fy, fc in (
        (4, 3, FLWR_RED), (5, 4, FLWR_WHT),
        (9, 2, FLWR_YEL), (10, 3, FLWR_WHT),
        (14, 2, FLWR_RED), (15, 4, FLWR_YEL),
        (19, 3, FLWR_WHT), (18, 5, FLWR_BLU),
    ):
        px(im, ox + fx, fy, fc)
        px(im, ox + fx + 1, fy, fc)

    # 3. KITCHEN SPICE BASKET & HONEY JAR (64,0, 18x16)
    ox = 64
    rect(im, ox + 1, 13, 16, 3, SHADOW)
    # Woven herb basket (left)
    rect(im, ox + 2, 6, 10, 8, OUT_WOOD)
    rect(im, ox + 3, 7, 8, 6, WOOD_HI)
    for gy in (8, 10, 12):
        rect(im, ox + 3, gy, 8, 1, WOOD_DARK)
    # Fresh green herbs + tomato/carrot sticking out top
    rect(im, ox + 3, 3, 8, 4, LEAF_OUT)
    rect(im, ox + 4, 4, 6, 2, LEAF_HI)
    px(im, ox + 5, 4, FLWR_RED)
    px(im, ox + 8, 3, FLWR_YEL)
    # Honey jar (right)
    rect(im, ox + 11, 7, 6, 7, POT_DARK)
    rect(im, ox + 12, 8, 4, 5, POT_TERRACOTTA)
    rect(im, ox + 12, 8, 2, 2, BRASS_HI)
    rect(im, ox + 12, 6, 4, 2, CREAM)

    # 4. ARCANE STUDY SAPPHIRE CRYSTAL LANTERN POST (84,0, 18x36)
    ox = 84
    rect(im, ox + 4, 32, 10, 3, SHADOW)
    # Stone plinth & oak post
    rect(im, ox + 5, 29, 8, 5, IRON_OUT)
    rect(im, ox + 6, 30, 6, 3, IRON_MID)
    rect(im, ox + 6, 30, 5, 1, IRON_HI)
    rect(im, ox + 7, 7, 4, 23, OUT_WOOD)
    rect(im, ox + 8, 8, 2, 21, WOOD_MID)
    rect(im, ox + 8, 8, 1, 20, WOOD_HI)
    # Curved arm bracket at top pointing right
    rect(im, ox + 7, 5, 9, 3, OUT_WOOD)
    rect(im, ox + 8, 6, 7, 1, BRASS_MID)
    rect(im, ox + 13, 8, 2, 2, BRASS_OUT)
    # Hanging brass lantern housing + sapphire Lumina crystal
    rect(im, ox + 10, 10, 7, 2, BRASS_OUT)
    rect(im, ox + 11, 10, 5, 1, BRASS_HI)
    rect(im, ox + 10, 12, 7, 8, CRYSTAL_OUT)
    rect(im, ox + 11, 13, 5, 6, CRYSTAL_MID)
    rect(im, ox + 12, 14, 3, 4, CRYSTAL_HI)
    px(im, ox + 13, 15, CRYSTAL_CORE)
    px(im, ox + 13, 16, CRYSTAL_CORE)
    rect(im, ox + 11, 20, 5, 2, BRASS_OUT)
    rect(im, ox + 12, 20, 3, 1, BRASS_MID)
    # Small brass ring ornament on post
    rect(im, ox + 6, 17, 6, 2, BRASS_OUT)
    rect(im, ox + 7, 17, 4, 1, BRASS_HI)

    # 5 & 6. GALLERY WING ARCHED DORMER WINDOW (DAY at 104,0; NIGHT at 132,0 — 26x22 each)
    for ox, is_night in ((104, False), (132, True)):
        # Outer arched oak timber frame
        rect(im, ox + 6, 1, 14, 2, OUT_WOOD)
        rect(im, ox + 4, 3, 18, 2, OUT_WOOD)
        rect(im, ox + 3, 5, 20, 14, OUT_WOOD)
        # Inner oak rim
        rect(im, ox + 7, 2, 12, 2, WOOD_HI)
        rect(im, ox + 5, 4, 16, 2, WOOD_MID)
        rect(im, ox + 4, 6, 18, 12, WOOD_MID)
        # Window sill at bottom
        rect(im, ox + 1, 18, 24, 4, OUT_WOOD)
        rect(im, ox + 2, 19, 22, 2, WOOD_HI)
        rect(im, ox + 2, 20, 22, 1, WOOD_DARK)
        # Glass pane interior
        g_dark = GLASS_NIGHT_OUT if is_night else GLASS_DAY_DARK
        g_mid = GLASS_NIGHT_MID if is_night else GLASS_DAY_MID
        g_hi = GLASS_NIGHT_HI if is_night else GLASS_DAY_HI
        rect(im, ox + 7, 4, 12, 14, g_dark)
        rect(im, ox + 6, 6, 14, 11, g_mid)
        rect(im, ox + 8, 5, 10, 11, g_mid)
        if is_night:
            # Warm candle glow core
            rect(im, ox + 9, 7, 8, 8, g_hi)
            rect(im, ox + 11, 9, 4, 4, (255, 250, 220, 255))
        else:
            # Crisp diagonal sky reflection
            for i in range(4):
                px(im, ox + 8 + i, 10 - i, g_hi)
                px(im, ox + 9 + i, 10 - i, g_hi)
                px(im, ox + 14 + i, 15 - i, g_hi)
        # Wooden cross mullion + keystone brass accent
        rect(im, ox + 12, 4, 2, 14, OUT_WOOD)
        rect(im, ox + 6, 11, 14, 2, OUT_WOOD)
        rect(im, ox + 12, 2, 2, 2, BRASS_HI)

    # 7. GALLERY LUMINA CREST BANNER (160,0, 16x22)
    ox = 160
    # Hanging brass rod
    rect(im, ox + 1, 2, 14, 3, BRASS_OUT)
    rect(im, ox + 2, 3, 12, 1, BRASS_HI)
    # Crimson pennant cloth tapering to a point
    rect(im, ox + 3, 5, 10, 12, OUT_WOOD)
    rect(im, ox + 4, 5, 8, 11, VELVET_MID)
    rect(im, ox + 4, 5, 2, 10, VELVET_HI)
    rect(im, ox + 10, 5, 2, 10, VELVET_DARK)
    # Tapered bottom V-tip
    rect(im, ox + 4, 17, 8, 2, OUT_WOOD)
    rect(im, ox + 5, 17, 6, 1, VELVET_MID)
    rect(im, ox + 6, 19, 4, 2, OUT_WOOD)
    rect(im, ox + 7, 19, 2, 1, BRASS_HI)
    # Golden Lumina 4-point star emblem in center
    rect(im, ox + 7, 8, 2, 6, BRASS_HI)
    rect(im, ox + 5, 10, 6, 2, BRASS_HI)
    px(im, ox + 7, 10, CREAM)
    px(im, ox + 8, 11, CREAM)

    # 8. COLLECTION ACHIEVEMENT BUNTING GARLAND (0,48, 72x16)
    oy = 48
    flags = [VELVET_MID, BRASS_MID, FLWR_BLU, CREAM, VELVET_HI, BRASS_HI, FLWR_BLU, VELVET_MID]
    # Gentle catenary string from x=2 to x=69
    for x in range(2, 70):
        t = (x - 35.5) / 34.0
        sag = int(round((1.0 - t * t) * 4.5))
        y = oy + 2 + sag
        px(im, x, y, OUT_WOOD)
        px(im, x, y + 1, WOOD_HI)
    # 8 triangular pennants along the string
    for idx, col in enumerate(flags):
        cx = 7 + idx * 8
        t = (cx - 35.5) / 34.0
        top_y = oy + 3 + int(round((1.0 - t * t) * 4.5))
        # Triangle 6px wide, 6px tall with warm outline
        for row in range(6):
            hw = max(0, 3 - (row // 2))
            for dx in range(-hw - 1, hw + 2):
                is_edge = (abs(dx) == hw + 1) or (row == 5)
                px(im, cx + dx, top_y + row, OUT_WOOD if is_edge else col)
        px(im, cx, top_y + 1, CREAM)

    OUT_EXT.parent.mkdir(parents=True, exist_ok=True)
    im.save(OUT_EXT)
    print(f"Wrote {OUT_EXT} ({im.size})")


if __name__ == "__main__":
    build_armory_stands()
    build_exterior_upgrades()

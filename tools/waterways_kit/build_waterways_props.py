#!/usr/bin/env python3
"""
Generator 5 aset pixel-art asli untuk Gelombang Kedelapan:
1. lake_mirror_lantern.png (22x36) - Lentera Batu Cermin Ordo Penjaga Cahaya
2. river_fish_trap.png     (28x22) - Bubu bambu anyaman nelayan Desa Muara
3. river_drying_rack.png   (34x30) - Rak kayu penjemur ikan & jaring garam Sungai Senja
4. swamp_ward_totem.png    (24x38) - Totem Batu Segel Pemurnian Rawa berukir rune zamrud
5. road_aurel_pillar.png   (26x40) - Pilar Tonggak Kerajaan Aurel berpita emas Jalan Raya Lama

Mematuhi docs/ART_BIBLE.md:
- 0 piksel hitam murni (#000000); outline berwarna gelap hangat/slate.
- Pencahayaan kiri-atas konsisten & bayangan kontak lembut di dasar objek.
"""

from pathlib import Path
from PIL import Image

OUT_DIR = Path("/Users/herlambang/Documents/legend-lumina/godot/assets/art/props")
PREVIEW_PATH = Path("/Users/herlambang/.gemini/antigravity/brain/e90f49ae-e5a1-4796-8865-498b22512094/scratch/waterways_props_preview.png")

OUT_WARM = (44, 27, 18, 255)
OUT_SLATE = (26, 32, 46, 255)
SHADOW_GND = (24, 38, 34, 92)

STONE_WHITE_HI = (232, 238, 248, 255)
STONE_WHITE_MID = (192, 204, 224, 255)
STONE_WHITE_SHD = (142, 156, 184, 255)
STONE_SLATE_MID = (108, 118, 140, 255)
STONE_SLATE_SHD = (72, 80, 100, 255)

SAPPHIRE_HI = (182, 246, 255, 255)
SAPPHIRE_MID = (86, 198, 246, 255)
SAPPHIRE_SHD = (42, 128, 188, 255)

EMERALD_HI = (164, 252, 198, 255)
EMERALD_MID = (68, 204, 134, 255)
EMERALD_SHD = (34, 132, 86, 255)

GOLD_HI = (252, 232, 142, 255)
GOLD_MID = (218, 174, 72, 255)
GOLD_SHD = (158, 114, 42, 255)

BAMBOO_HI = (228, 204, 124, 255)
BAMBOO_MID = (190, 158, 84, 255)
BAMBOO_SHD = (144, 112, 54, 255)

WOOD_HI = (176, 122, 74, 255)
WOOD_MID = (138, 88, 48, 255)
WOOD_SHD = (98, 58, 32, 255)

ROPE_LIT = (204, 176, 128, 255)
ROPE_SHD = (146, 116, 76, 255)

MOSS_LIT = (112, 168, 86, 255)
MOSS_MID = (76, 128, 62, 255)

FISH_SIL_HI = (212, 226, 238, 255)
FISH_SIL_MID = (152, 174, 196, 255)
FISH_ORANGE = (226, 132, 78, 255)

CLOTH_CRIMSON_LIT = (218, 76, 72, 255)
CLOTH_CRIMSON_MID = (174, 48, 50, 255)


def px(img: Image.Image, x: int, y: int, c: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), c)


def rect(img: Image.Image, x0: int, y0: int, w: int, h: int, c: tuple[int, int, int, int]) -> None:
    for yy in range(y0, y0 + h):
        for xx in range(x0, x0 + w):
            px(img, xx, yy, c)


def ellipse_shadow(img: Image.Image, cx: float, cy: float, rx: float, ry: float) -> None:
    for y in range(img.height):
        for x in range(img.width):
            dx = (x - cx) / rx
            dy = (y - cy) / ry
            if dx * dx + dy * dy <= 1.0:
                px(img, x, y, SHADOW_GND)


def apply_outline(img: Image.Image, outline_col: tuple[int, int, int, int]) -> None:
    src = img.load()
    to_set = []
    for y in range(img.height):
        for x in range(img.width):
            if src[x, y][3] > 128:
                continue
            has_solid = False
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < img.width and 0 <= ny < img.height and src[nx, ny][3] == 255:
                    has_solid = True
                    break
            if has_solid:
                to_set.append((x, y))
    for x, y in to_set:
        px(img, x, y, outline_col)


def make_lake_mirror_lantern() -> Image.Image:
    img = Image.new("RGBA", (22, 36), (0, 0, 0, 0))
    ellipse_shadow(img, 10.5, 32.5, 7.5, 2.4)

    # Fondasi pualam bertingkat
    rect(img, 5, 28, 12, 4, STONE_WHITE_MID)
    rect(img, 5, 28, 12, 1, STONE_WHITE_HI)
    rect(img, 6, 31, 10, 1, STONE_WHITE_SHD)
    rect(img, 7, 25, 8, 3, STONE_WHITE_MID)

    # Batang pilar pualam ramping
    rect(img, 9, 15, 4, 10, STONE_WHITE_MID)
    rect(img, 9, 15, 1, 10, STONE_WHITE_HI)
    rect(img, 12, 15, 1, 10, STONE_WHITE_SHD)
    rect(img, 9, 20, 4, 1, GOLD_MID)

    # Rumah lentera cermin safir-emas
    rect(img, 6, 14, 10, 2, STONE_WHITE_MID)
    rect(img, 7, 9, 8, 5, SAPPHIRE_MID)
    rect(img, 8, 10, 4, 3, SAPPHIRE_HI)
    px(img, 9, 11, GOLD_HI)
    px(img, 10, 11, GOLD_HI)
    # Kisi pualam di kiri-kanan kaca lentera
    rect(img, 7, 9, 1, 5, STONE_WHITE_HI)
    rect(img, 14, 9, 1, 5, STONE_WHITE_SHD)

    # Atap pagoda cermin + puncak permata emas
    rect(img, 5, 7, 12, 2, STONE_WHITE_MID)
    rect(img, 6, 7, 10, 1, STONE_WHITE_HI)
    rect(img, 7, 5, 8, 2, STONE_WHITE_MID)
    rect(img, 9, 3, 4, 2, GOLD_MID)
    rect(img, 10, 2, 2, 2, GOLD_HI)

    apply_outline(img, OUT_SLATE)
    return img


def make_river_fish_trap() -> Image.Image:
    img = Image.new("RGBA", (28, 22), (0, 0, 0, 0))
    ellipse_shadow(img, 13.5, 18.5, 11.5, 2.5)

    # Silinder kerucut anyaman bambu rebah (x=4..23, y=6..17)
    for y in range(6, 18):
        for x in range(4, 24):
            # Meruncing sedikit ke kanan (ekor bubu)
            half_h = 5.8 - (x - 4) * 0.14
            dy = (y - 11.5) / max(1.5, half_h)
            if abs(dy) > 1.0:
                continue
            weave = (x + y) % 2 == 0
            if dy < -0.35:
                col = BAMBOO_HI if weave else BAMBOO_MID
            elif dy < 0.35:
                col = BAMBOO_MID if weave else BAMBOO_SHD
            else:
                col = BAMBOO_SHD
            px(img, x, y, col)

    # Mulut corong bubu gelap di sisi kiri (x=4..7)
    for y in range(8, 16):
        for x in range(5, 8):
            if abs(y - 11.5) <= 3.2:
                px(img, x, y, WOOD_SHD)

    # Tiga gelang rotan pengikat + tali patok kayu kecil
    for rx in (8, 14, 20):
        for y in range(6, 18):
            if img.getpixel((rx, y))[3] == 255:
                px(img, rx, y, ROPE_LIT if y < 12 else ROPE_SHD)
    # Patok tambat kayu di kanan
    rect(img, 23, 8, 2, 10, WOOD_MID)
    rect(img, 23, 8, 1, 10, WOOD_HI)
    px(img, 21, 12, ROPE_LIT)
    px(img, 22, 12, ROPE_LIT)

    apply_outline(img, OUT_WARM)
    return img


def make_river_drying_rack() -> Image.Image:
    img = Image.new("RGBA", (34, 30), (0, 0, 0, 0))
    ellipse_shadow(img, 16.5, 26.5, 13.5, 2.6)

    # Dua kaki penyangga kayu kiri & kanan + palang jemuran atas & tengah
    rect(img, 5, 6, 2, 21, WOOD_MID)
    rect(img, 5, 6, 1, 21, WOOD_HI)
    rect(img, 27, 6, 2, 21, WOOD_MID)
    rect(img, 27, 6, 1, 21, WOOD_HI)
    rect(img, 4, 7, 26, 2, WOOD_MID)
    rect(img, 4, 7, 26, 1, WOOD_HI)
    rect(img, 6, 16, 22, 1, ROPE_SHD)

    # 3 ekor ikan sungai digantung di palang atas (x=10, 16, 22)
    for fx, body_c in ((10, FISH_SIL_HI), (16, FISH_ORANGE), (22, FISH_SIL_MID)):
        px(img, fx, 9, ROPE_LIT)
        px(img, fx, 10, body_c)
        rect(img, fx - 1, 11, 3, 3, body_c)
        px(img, fx, 14, body_c)
        px(img, fx - 1, 15, FISH_SIL_MID)
        px(img, fx + 1, 15, FISH_SIL_MID)

    # Jaring nelayan & karung garam kecil di bawah rak
    for y in range(17, 23):
        for x in range(8, 17):
            if (x + y) % 2 == 0:
                px(img, x, y, ROPE_LIT if y < 20 else ROPE_SHD)
    # Karung garam putih Desa Muara di sisi kanan bawah
    for y in range(19, 26):
        for x in range(19, 26):
            if y == 19 and x in (19, 25):
                continue
            px(img, x, y, STONE_WHITE_HI if (x < 23 and y < 23) else STONE_WHITE_MID)
    px(img, 22, 18, ROPE_SHD)

    apply_outline(img, OUT_WARM)
    return img


def make_swamp_ward_totem() -> Image.Image:
    img = Image.new("RGBA", (24, 38), (0, 0, 0, 0))
    ellipse_shadow(img, 11.5, 34.5, 8.0, 2.4)

    # Alas batu rawa berlumut
    rect(img, 5, 29, 14, 5, STONE_SLATE_SHD)
    rect(img, 6, 28, 12, 2, STONE_SLATE_MID)
    for mx, my in ((6, 29), (7, 29), (8, 30), (15, 29), (16, 30)):
        px(img, mx, my, MOSS_LIT if my == 29 else MOSS_MID)

    # Pilar batu obelisk berundak zaman Aurel
    rect(img, 8, 10, 8, 18, STONE_SLATE_MID)
    rect(img, 8, 10, 2, 18, STONE_WHITE_SHD)
    rect(img, 14, 10, 2, 18, STONE_SLATE_SHD)
    # Sayap tanduk batu segel kiri & kanan
    rect(img, 5, 13, 3, 4, STONE_SLATE_MID)
    rect(img, 16, 13, 3, 4, STONE_SLATE_SHD)
    rect(img, 9, 6, 6, 4, STONE_SLATE_MID)
    rect(img, 10, 4, 4, 2, STONE_WHITE_SHD)

    # Ukiran rune pemurnian zamrud di dada totem
    rect(img, 10, 12, 4, 10, EMERALD_SHD)
    rect(img, 11, 13, 2, 8, EMERALD_MID)
    rect(img, 11, 15, 2, 4, EMERALD_HI)
    px(img, 10, 16, EMERALD_HI)
    px(img, 13, 16, EMERALD_HI)

    # Lumut hijau di bahu kiri
    px(img, 8, 10, MOSS_LIT)
    px(img, 9, 10, MOSS_MID)

    apply_outline(img, OUT_SLATE)
    return img


def make_road_aurel_pillar() -> Image.Image:
    img = Image.new("RGBA", (26, 40), (0, 0, 0, 0))
    ellipse_shadow(img, 12.5, 36.5, 8.5, 2.5)

    # Umpak batu bertingkat Jalan Raya Kerajaan Aurel
    rect(img, 5, 32, 16, 4, STONE_WHITE_SHD)
    rect(img, 5, 32, 16, 1, STONE_WHITE_MID)
    rect(img, 7, 29, 12, 3, STONE_WHITE_MID)

    # Tiang tonggak pualam berukir emas
    rect(img, 9, 9, 8, 20, STONE_WHITE_MID)
    rect(img, 9, 9, 2, 20, STONE_WHITE_HI)
    rect(img, 15, 9, 2, 20, STONE_WHITE_SHD)

    # Pita merah-emas penanda kekaisaran Aurel
    rect(img, 8, 13, 10, 3, CLOTH_CRIMSON_MID)
    rect(img, 8, 13, 10, 1, CLOTH_CRIMSON_LIT)
    rect(img, 11, 16, 4, 6, CLOTH_CRIMSON_MID)
    rect(img, 12, 17, 2, 4, GOLD_HI)

    # Mahkota batu obor Aurel di puncak tonggak
    rect(img, 7, 7, 12, 2, STONE_WHITE_HI)
    rect(img, 9, 5, 8, 2, GOLD_MID)
    rect(img, 11, 3, 4, 2, GOLD_HI)

    apply_outline(img, OUT_SLATE)
    return img


def verify_no_pure_black(name: str, img: Image.Image) -> None:
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = img.getpixel((x, y))
            if a > 0 and r == 0 and g == 0 and b == 0:
                raise RuntimeError(f"Pure black pixel found in {name} at ({x}, {y})!")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)

    assets = [
        ("lake_mirror_lantern.png", make_lake_mirror_lantern()),
        ("river_fish_trap.png", make_river_fish_trap()),
        ("river_drying_rack.png", make_river_drying_rack()),
        ("swamp_ward_totem.png", make_swamp_ward_totem()),
        ("road_aurel_pillar.png", make_road_aurel_pillar()),
    ]

    for fname, im in assets:
        verify_no_pure_black(fname, im)
        im.save(OUT_DIR / fname)
        print(f"Saved {fname} ({im.width}x{im.height}) - 0 pure black verified")

    scale = 4
    pad = 16
    total_w = sum(im.width * scale for _, im in assets) + pad * (len(assets) + 1)
    max_h = max(im.height * scale for _, im in assets) + pad * 2
    sheet = Image.new("RGBA", (total_w, max_h), (86, 136, 78, 255))
    cur_x = pad
    for _, im in assets:
        up = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
        cy = (max_h - up.height) // 2
        sheet.alpha_composite(up, (cur_x, cy))
        cur_x += up.width + pad
    sheet.save(PREVIEW_PATH)
    print(f"Preview saved -> {PREVIEW_PATH}")


if __name__ == "__main__":
    main()

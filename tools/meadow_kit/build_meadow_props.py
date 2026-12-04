#!/usr/bin/env python3
"""
Generator 5 aset pixel-art asli untuk Gelombang Keenam:
1. meadow_hay_bale.png     (28x22) - Gulungan jerami gandum emas Desa Kincir
2. meadow_scarecrow.png    (26x34) - Orang-orangan sawah bertopi jerami & syal merah
3. meadow_grain_cart.png   (36x26) - Gerobak karung gandum lumbung Desa Kincir
4. meadow_wind_chime.png   (22x36) - Tiang Lonceng Angin perunggu-kayu sabana
5. cave_sealed_gate.png    (48x40) - Gerbang terowongan rel tambang tua menuju Lembah Besi

Mematuhi docs/ART_BIBLE.md:
- 0 piksel hitam murni (#000000); outline berwarna gelap hangat/slate.
- Pencahayaan kiri-atas konsisten & bayangan kontak lembut di dasar objek.
"""

from pathlib import Path
from PIL import Image

OUT_DIR = Path("/Users/herlambang/Documents/legend-lumina/godot/assets/art/props")
PREVIEW_PATH = Path("/Users/herlambang/.gemini/antigravity/brain/e90f49ae-e5a1-4796-8865-498b22512094/scratch/meadow_props_preview.png")

# Palet selaras ART_BIBLE.md (tanpa #000000)
OUT_WARM = (44, 27, 18, 255)       # #2c1b12 outline cokelat tua hangat
OUT_SLATE = (28, 32, 46, 255)      # #1c202e outline batu/besi dingin
SHADOW_GND = (24, 38, 34, 92)      # bayangan kontak teal-hangat semi-transparan

STRAW_HI = (248, 224, 126, 255)
STRAW_LIT = (234, 194, 92, 255)
STRAW_MID = (206, 158, 64, 255)
STRAW_SHD = (164, 116, 44, 255)
STRAW_DRK = (122, 82, 32, 255)

ROPE_LIT = (188, 152, 104, 255)
ROPE_SHD = (134, 98, 62, 255)

WOOD_HI = (176, 122, 74, 255)
WOOD_MID = (138, 88, 48, 255)
WOOD_SHD = (98, 58, 32, 255)

CLOTH_BLUE_LIT = (106, 148, 186, 255)
CLOTH_BLUE_MID = (76, 112, 152, 255)
CLOTH_BLUE_SHD = (52, 78, 114, 255)

SCARF_LIT = (224, 78, 68, 255)
SCARF_MID = (184, 52, 48, 255)
SCARF_SHD = (132, 34, 36, 255)

SACK_HI = (238, 220, 184, 255)
SACK_MID = (208, 184, 142, 255)
SACK_SHD = (168, 140, 98, 255)

BRONZE_HI = (252, 232, 146, 255)
BRONZE_MID = (218, 174, 76, 255)
BRONZE_SHD = (158, 114, 44, 255)

TEAL_HI = (126, 226, 220, 255)
TEAL_MID = (74, 178, 182, 255)
TEAL_SHD = (44, 124, 136, 255)

STONE_HI = (146, 154, 174, 255)
STONE_MID = (108, 116, 138, 255)
STONE_SHD = (74, 80, 100, 255)
STONE_DRK = (48, 52, 68, 255)
TUNNEL_DARK = (18, 20, 32, 255)
TUNNEL_MID = (28, 32, 48, 255)

IRON_HI = (168, 176, 192, 255)
IRON_MID = (116, 124, 142, 255)
IRON_SHD = (72, 78, 94, 255)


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
            # Jangan menimpa bayangan kontak dengan outline keras di tepi luar bayangan;
            # hanya beri outline di sekeliling piksel solid (alpha == 255)
            has_solid = False
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < img.width and 0 <= ny < img.height and src[nx, ny][3] == 255:
                    has_solid = True
                    break
            if has_solid:
                to_set.append((x, y))
    for x, y in to_set:
        px(img, x, y, outline_col)


def make_hay_bale() -> Image.Image:
    img = Image.new("RGBA", (28, 22), (0, 0, 0, 0))
    ellipse_shadow(img, 13.5, 18.5, 11.5, 2.6)

    # Silinder gulungan jerami rebah (x=4..23, y=5..17)
    for y in range(5, 18):
        dy = (y - 11.0) / 6.2
        if abs(dy) > 1.0:
            continue
        for x in range(9, 23):
            if (x == 22 and abs(dy) > 0.65) or (x == 21 and abs(dy) > 0.85):
                continue
            if dy < -0.45:
                col = STRAW_HI if (x + y) % 3 != 0 else STRAW_LIT
            elif dy < 0.15:
                col = STRAW_LIT if (x * 3 + y) % 4 != 0 else STRAW_MID
            elif dy < 0.60:
                col = STRAW_MID
            else:
                col = STRAW_SHD
            px(img, x, y, col)

    # Dua ikatan tali rami melingkar
    for rx in (13, 19):
        for y in range(5, 18):
            if img.getpixel((rx, y))[3] == 255:
                px(img, rx, y, ROPE_LIT if y < 11 else ROPE_SHD)

    # Sisi bundar kiri dengan ulir spiral jerami (cx=8.5, cy=11.2, rx=4.6, ry=6.0)
    for y in range(5, 18):
        for x in range(4, 14):
            dx = (x - 8.5) / 4.5
            dy = (y - 11.2) / 6.0
            r2 = dx * dx + dy * dy
            if r2 <= 1.0:
                col = STRAW_LIT if (dx + dy) < -0.15 else (STRAW_MID if dy < 0.4 else STRAW_SHD)
                # Spiral cincin dalam
                if 0.18 <= r2 <= 0.34 or r2 <= 0.06:
                    col = STRAW_DRK if r2 <= 0.06 else STRAW_SHD
                px(img, x, y, col)

    apply_outline(img, OUT_WARM)
    # Helai jerami lepas kecil di dasar
    px(img, 6, 18, STRAW_MID)
    px(img, 22, 17, STRAW_LIT)
    return img


def make_scarecrow() -> Image.Image:
    img = Image.new("RGBA", (26, 34), (0, 0, 0, 0))
    ellipse_shadow(img, 12.5, 30.5, 7.5, 2.2)

    # Tiang kayu utama & palang bahu
    rect(img, 12, 12, 2, 19, WOOD_MID)
    rect(img, 12, 12, 1, 19, WOOD_HI)
    rect(img, 4, 14, 18, 2, WOOD_MID)
    # Helai jerami mencuat di ujung lengan kiri & kanan
    for sx, sy in ((3, 13), (3, 15), (2, 14), (22, 13), (22, 15), (23, 14)):
        px(img, sx, sy, STRAW_LIT if sy == 13 else STRAW_MID)

    # Kemeja petani biru Desa Kincir + tambalan krem
    rect(img, 6, 14, 14, 4, CLOTH_BLUE_MID)
    rect(img, 6, 14, 14, 1, CLOTH_BLUE_LIT)
    rect(img, 9, 15, 8, 9, CLOTH_BLUE_MID)
    rect(img, 9, 15, 3, 8, CLOTH_BLUE_LIT)
    rect(img, 14, 17, 3, 7, CLOTH_BLUE_SHD)
    # Tambalan kain gandum & sabuk tali
    rect(img, 13, 18, 3, 3, SACK_MID)
    rect(img, 9, 21, 8, 1, ROPE_SHD)
    # Rumbai jerami bawah baju
    for x in range(9, 17):
        if x % 2 == 0:
            px(img, x, 24, STRAW_LIT)
        else:
            px(img, x, 24, STRAW_SHD)

    # Syal merah berkibar ke kanan tertiup angin sabana
    rect(img, 9, 13, 7, 2, SCARF_MID)
    rect(img, 10, 13, 4, 1, SCARF_LIT)
    for rx, ry, rc in ((16, 13, SCARF_LIT), (17, 13, SCARF_MID), (18, 12, SCARF_LIT), (19, 12, SCARF_SHD), (17, 14, SCARF_SHD)):
        px(img, rx, ry, rc)

    # Kepala karung goni bundar
    for y in range(7, 13):
        for x in range(9, 16):
            if (y in (7, 12)) and (x in (9, 15)):
                continue
            px(img, x, y, SACK_HI if (x < 13 and y < 10) else (SACK_MID if y < 11 else SACK_SHD))
    # Mata kancing ramah
    px(img, 11, 10, OUT_WARM)
    px(img, 14, 10, OUT_WARM)

    # Topi jerami lebar petani Desa Kincir
    rect(img, 6, 6, 13, 2, STRAW_MID)
    rect(img, 7, 6, 11, 1, STRAW_HI)
    rect(img, 9, 3, 7, 3, STRAW_LIT)
    rect(img, 10, 2, 5, 1, STRAW_HI)
    rect(img, 9, 5, 7, 1, SCARF_MID)  # pita merah topi

    apply_outline(img, OUT_WARM)
    return img


def make_grain_cart() -> Image.Image:
    img = Image.new("RGBA", (36, 26), (0, 0, 0, 0))
    ellipse_shadow(img, 17.5, 22.0, 14.5, 2.8)

    # Tangkai tarik depan di kanan
    rect(img, 27, 16, 6, 2, WOOD_MID)
    px(img, 32, 17, WOOD_SHD)
    rect(img, 29, 18, 1, 4, WOOD_SHD)  # kaki penyangga depan

    # 3 Karung gandum gembung di atas bak gerobak
    sack_specs = [(7, 5, 8, 9), (14, 4, 8, 10), (20, 6, 7, 8)]
    for sx, sy, sw, sh in sack_specs:
        for y in range(sy, sy + sh):
            for x in range(sx, sx + sw):
                if y == sy and x in (sx, sx + sw - 1):
                    continue
                col = SACK_HI if (x < sx + sw // 2 and y < sy + sh // 2) else (SACK_MID if y < sy + sh - 2 else SACK_SHD)
                px(img, x, y, col)
        # Leher ikatan karung & stempel merah lumbung
        rect(img, sx + sw // 2 - 1, sy - 1, 2, 1, STRAW_LIT)
        px(img, sx + sw // 2, sy, ROPE_SHD)
        px(img, sx + sw // 2, sy + 4, SCARF_MID)

    # Bak kayu gerobak berpalang
    rect(img, 5, 12, 23, 6, WOOD_MID)
    rect(img, 5, 12, 23, 1, WOOD_HI)
    rect(img, 5, 15, 23, 1, WOOD_SHD)
    for post_x in (6, 12, 19, 26):
        rect(img, post_x, 11, 2, 7, WOOD_HI if post_x < 20 else WOOD_SHD)

    # Roda kayu berpelek besi (cx=15, cy=18, r=4.5)
    for y in range(13, 24):
        for x in range(10, 21):
            dx = x - 15.0
            dy = y - 18.0
            d2 = dx * dx + dy * dy
            if 13.0 <= d2 <= 22.0:
                px(img, x, y, IRON_MID if dy > 0 else IRON_HI)
            elif 8.5 <= d2 < 13.0:
                px(img, x, y, WOOD_HI if dy < 0 else WOOD_SHD)
            elif d2 <= 2.2:
                px(img, x, y, IRON_HI)
            elif abs(dx) <= 0.7 or abs(dy) <= 0.7:
                if d2 < 13.0:
                    px(img, x, y, WOOD_MID)

    apply_outline(img, OUT_WARM)
    return img


def make_wind_chime() -> Image.Image:
    img = Image.new("RGBA", (22, 36), (0, 0, 0, 0))
    ellipse_shadow(img, 9.5, 32.5, 6.5, 2.2)

    # Alas batu & tiang kayu tinggi berukir
    rect(img, 5, 29, 8, 4, STONE_MID)
    rect(img, 5, 29, 8, 1, STONE_HI)
    rect(img, 6, 32, 6, 1, STONE_SHD)

    rect(img, 8, 5, 2, 25, WOOD_MID)
    rect(img, 8, 5, 1, 25, WOOD_HI)
    # Palang gantung atas melengkung ke kanan
    rect(img, 6, 5, 11, 2, WOOD_MID)
    rect(img, 6, 5, 11, 1, WOOD_HI)
    px(img, 10, 7, WOOD_SHD)
    px(img, 11, 8, WOOD_SHD)
    # Puncak ornamen perunggu
    rect(img, 8, 3, 2, 2, BRONZE_HI)

    # 3 Tabung lonceng perunggu emas bergelantung
    for bx, blen in ((12, 6), (14, 8), (16, 5)):
        px(img, bx, 7, ROPE_LIT)
        for by in range(8, 8 + blen):
            px(img, bx, by, BRONZE_HI if by < 10 else (BRONZE_MID if by < 8 + blen - 1 else BRONZE_SHD))

    # Pita angin pirus-emas di bawah lonceng tengah
    for ry, rx in ((16, 14), (17, 14), (18, 15), (19, 15), (20, 16), (21, 16), (22, 17)):
        px(img, rx, ry, TEAL_HI if ry < 19 else (TEAL_MID if ry < 21 else TEAL_SHD))
    px(img, 14, 16, BRONZE_HI)

    apply_outline(img, OUT_WARM)
    return img


def make_cave_sealed_gate() -> Image.Image:
    img = Image.new("RGBA", (48, 40), (0, 0, 0, 0))
    ellipse_shadow(img, 24.0, 36.5, 20.0, 2.8)

    # Sepasang rel besi kereta tambang keluar sedikit ke depan di dasar (y=32..37)
    rect(img, 14, 33, 20, 4, WOOD_SHD)
    for sy in (34, 36):
        rect(img, 13, sy, 22, 1, WOOD_MID)
    rect(img, 16, 31, 2, 7, IRON_MID)
    rect(img, 30, 31, 2, 7, IRON_MID)
    px(img, 16, 32, IRON_HI)
    px(img, 30, 32, IRON_HI)

    # Mulut terowongan gelap menuju Lembah Besi (bukan hitam #000000!)
    for y in range(9, 34):
        for x in range(11, 37):
            dx = (x - 23.5) / 13.0
            dy = (y - 21.0) / 13.0
            if y < 20 and (dx * dx + dy * dy > 1.0):
                continue
            px(img, x, y, TUNNEL_DARK if y > 13 else TUNNEL_MID)

    # Jeruji besi vertikal di dalam mulut terowongan
    for gx in (15, 19, 23, 27, 31):
        for gy in range(11, 33):
            if img.getpixel((gx, gy))[3] == 255:
                px(img, gx, gy, IRON_MID if gx < 25 else IRON_SHD)
                if gy < 18:
                    px(img, gx, gy, IRON_HI)

    # Lengkungan batu tambang tua (archway tebal di sekeliling mulut terowongan)
    for y in range(4, 35):
        for x in range(6, 42):
            dx = (x - 23.5) / 17.5
            dy = (y - 20.0) / 16.0
            idx = (x - 23.5) / 12.2
            idy = (y - 21.0) / 12.2
            in_outer = (y >= 18 and 7 <= x <= 40) or (dx * dx + dy * dy <= 1.0)
            in_inner = (y >= 21 and 12 <= x <= 35) or (idx * idx + idy * idy <= 1.0 and y >= 10)
            if in_outer and not in_inner:
                # Pola blok batu pahat
                brick_edge = (y % 5 == 0) or ((x + (y // 5) * 4) % 7 == 0)
                if brick_edge:
                    col = STONE_DRK
                elif x < 22 and y < 18:
                    col = STONE_HI
                elif y < 26:
                    col = STONE_MID
                else:
                    col = STONE_SHD
                px(img, x, y, col)

    # Balok kayu penyangga tambang di sisi kiri & kanan + palang segel silang
    rect(img, 10, 14, 3, 20, WOOD_MID)
    rect(img, 10, 14, 1, 20, WOOD_HI)
    rect(img, 35, 14, 3, 20, WOOD_SHD)
    rect(img, 35, 14, 1, 20, WOOD_MID)
    # Palang kayu segel melintang
    rect(img, 11, 21, 26, 3, WOOD_MID)
    rect(img, 11, 21, 26, 1, WOOD_HI)

    # Lempeng segel Ordo Penjaga Cahaya & rantai besi di tengah gerbang
    for rx in range(18, 30):
        px(img, rx, 22, IRON_HI if rx % 2 == 0 else IRON_SHD)
    rect(img, 21, 18, 6, 8, STONE_MID)
    rect(img, 22, 19, 4, 6, TEAL_SHD)
    rect(img, 23, 20, 2, 4, TEAL_HI)
    px(img, 23, 18, BRONZE_HI)
    px(img, 24, 18, BRONZE_HI)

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
        ("meadow_hay_bale.png", make_hay_bale()),
        ("meadow_scarecrow.png", make_scarecrow()),
        ("meadow_grain_cart.png", make_grain_cart()),
        ("meadow_wind_chime.png", make_wind_chime()),
        ("cave_sealed_gate.png", make_cave_sealed_gate()),
    ]

    for fname, im in assets:
        verify_no_pure_black(fname, im)
        im.save(OUT_DIR / fname)
        print(f"Saved {fname} ({im.width}x{im.height}) - 0 pure black verified")

    # Buat preview 4x nearest di atas latar rumput & lantai gua untuk self-review
    scale = 4
    pad = 16
    total_w = sum(im.width * scale for _, im in assets) + pad * (len(assets) + 1)
    max_h = max(im.height * scale for _, im in assets) + pad * 2
    sheet = Image.new("RGBA", (total_w, max_h), (96, 148, 76, 255))
    cur_x = pad
    for idx, (fname, im) in enumerate(assets):
        if idx == len(assets) - 1:
            rect(sheet, cur_x - 8, 0, im.width * scale + 24, max_h, (46, 44, 58, 255))
        up = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
        cy = (max_h - up.height) // 2
        sheet.alpha_composite(up, (cur_x, cy))
        cur_x += up.width + pad
    sheet.save(PREVIEW_PATH)
    print(f"Preview saved -> {PREVIEW_PATH}")


if __name__ == "__main__":
    main()

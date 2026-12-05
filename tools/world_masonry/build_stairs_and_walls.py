#!/usr/bin/env python3
"""
Pembangun Aset Presisi v2 — Tangga & Sambungan Batuan Desa Lumina dan Kota Lumina (1:1 Pixel-Aligned):
- Semua batuan Desa (stairs cheek, short wall, corner, vertical wall) dirajut langsung dari tekstur
  batu kali organik berlumut asli village_stone_wall_h.png agar 100% se-gaya & menyambung tanpa cela!
- Tangga Kota sp_b_grand_stairs.png (112x68) menempatkan Pilar Benteng Pengapit tepat di x=0..15 & x=96..111
  setinggi tembok kota (y=0..67), sehingga ujung tembok kota masuk rapi ke balik pilar dengan 0 garis sambungan!
- 0 piksel hitam murni (#000000).
"""

from __future__ import annotations
import os
from PIL import Image, ImageDraw

ROOT_DIR = "/Users/herlambang/Documents/legend-lumina"
PROPS_DIR = os.path.join(ROOT_DIR, "godot/assets/art/props")
BLDG_DIR = os.path.join(ROOT_DIR, "godot/assets/art/buildings")
PREVIEW_OUT = os.path.join(ROOT_DIR, "docs/previews/masonry_stairs_contact.png")

V_OUT = (36, 24, 22, 255)
V_SHADE = (118, 90, 80, 255)
V_MID = (156, 131, 102, 255)
V_LIGHT = (195, 171, 138, 255)
V_HI = (210, 188, 154, 255)

ST_TREAD_HI = (236, 216, 168, 255)
ST_TREAD = (219, 193, 148, 255)
ST_TREAD_SH = (192, 164, 122, 255)
ST_RISER = (108, 72, 48, 255)
ST_RISER_DK = (76, 47, 32, 255)
ST_WOOD_RAIL = (138, 92, 58, 255)
ST_WOOD_HI = (168, 118, 76, 255)


def clean_no_black(rgba: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    r, g, b, a = rgba
    if a > 0 and r == 0 and g == 0 and b == 0:
        return (28, 20, 18, a)
    return rgba


def build_village_stairs(wall_h: Image.Image) -> Image.Image:
    """
    48x28 px:
    - x=0..8 & x=39..47: batu kali organik asli dari village_stone_wall_h.png (y=0..26).
    - x=9..10 & x=37..38: lis balok kayu pengapit tangga.
    - x=11..36 (26 px pijakan + 4 px lis = 30 px bukaan): 4 anak tangga rata dari y=1 s/d y=26!
    """
    W, H = 48, 28
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    # 1. Rajut batu kali organik langsung dari wall_h ke pipi kiri (x=0..8) & pipi kanan (x=39..47)
    for y in range(H):
        for x in range(9):
            px[x, y] = clean_no_black(wall_h.getpixel((53 + x, y)))
            px[39 + x, y] = clean_no_black(wall_h.getpixel((2 + x, y)))

    # Pastikan batas dalam pipi batu (x=8 dan x=39) tertutup outline batu organik rapi dari y=1..26
    for y in range(1, 27):
        px[8, y] = V_OUT
        px[39, y] = V_OUT
        # Isi piksel bolong kecil di dekat puncak/dasar pipi agar tidak bocor rumput
        for sx in list(range(0, 8)) + list(range(40, 48)):
            if px[sx, y][3] < 180 and 1 <= y <= 25:
                px[sx, y] = V_LIGHT if y <= 3 else (V_SHADE if y >= 23 else V_MID)
    for sx in list(range(0, 9)) + list(range(39, 48)):
        if px[sx, 1][3] >= 180 and px[sx, 0][3] < 180:
            px[sx, 0] = V_OUT
        if px[sx, 25][3] >= 180 and px[sx, 26][3] < 180:
            px[sx, 26] = V_OUT

    # 2. Balok bingkai kayu tangga di x=9..10 dan x=37..38 (y=1..26)
    for y in range(1, 27):
        if y in (1, 26):
            for kx in (9, 10, 37, 38):
                px[kx, y] = V_OUT
        else:
            px[9, y] = ST_WOOD_HI if (y % 6 < 3) else ST_WOOD_RAIL
            px[10, y] = ST_RISER_DK if (y % 6 == 0) else ST_RISER
            px[37, y] = ST_RISER_DK if (y % 6 == 0) else ST_RISER
            px[38, y] = ST_WOOD_HI if (y % 6 < 3) else ST_WOOD_RAIL

    # 3. 4 Anak Tangga di x=11..36, membentang dari y=1 sampai y=26
    step_spans = [(1, 6), (7, 12), (13, 19), (20, 26)]
    for s_idx, (sy0, sy1) in enumerate(step_spans):
        tread_end = sy1 - 2
        for y in range(sy0, sy1 + 1):
            for x in range(11, 37):
                edge_ao = x in (11, 36)
                if y == sy0:
                    px[x, y] = V_OUT if s_idx == 0 else ST_RISER_DK
                elif y == sy0 + 1:
                    px[x, y] = ST_TREAD_SH if edge_ao else ST_TREAD_HI
                elif y <= tread_end:
                    seam = (x in (19, 28) and s_idx % 2 == 0) or (x == 24 and s_idx % 2 == 1)
                    px[x, y] = ST_TREAD_SH if (seam or edge_ao) else ST_TREAD
                elif y == sy1 - 1:
                    px[x, y] = ST_RISER
                else:
                    px[x, y] = V_OUT if s_idx == 3 else ST_RISER_DK

    for x in range(8, 40):
        px[x, 27] = (36, 28, 22, 95)

    return im


def build_village_wall_short(wall_h: Image.Image) -> Image.Image:
    """
    40x28 px: Dirajut langsung dari sisi kiri (20 px) + sisi kanan (20 px) village_stone_wall_h.png
    dengan sambungan tengah organik pada lekuk nat batu kali! 100% se-gaya dengan wall_h!
    """
    W, H = 40, 28
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    for y in range(H):
        # Garis jahit berlekuk organik di sekitar x=20 supaya batu tidak terbelah lurus
        zig = (y // 4) % 3 - 1
        split = 20 + zig
        for x in range(W):
            src_x = x if x < split else (64 - W + x)
            px[x, y] = clean_no_black(wall_h.getpixel((src_x, y)))
        if 1 <= y <= 25:
            px[split, y] = V_OUT if (y % 5 == 0) else px[split, y]
    return im


def build_village_wall_corner(wall_h: Image.Image) -> Image.Image:
    """
    24x28 px: Sudut siku 90 derajat batu kali organik!
    Default (flip_h=False) = sudut KANAN-BAWAH (menyambung wall_h di kiri x=0..15, dan naik ke wall_v 16 px di kanan x=8..23!).
    Jika flip_h=True = sudut KIRI-BAWAH (naik ke wall_v 16 px di kiri x=0..15, menyambung wall_h di kanan x=8..23!).
    """
    W, H = 24, 28
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()
    # Ambil 24 px kanan dari wall_h (x_src = 40..63) sehingga sisi kiri menyambung mulus ke wall_h & sisi kanan punya tepi batu bulat alami!
    for y in range(H):
        for x in range(W):
            px[x, y] = clean_no_black(wall_h.getpixel((40 + x, y)))
    # Pastikan bagian atas x=8..22 di y=0..2 penuh batu solid agar menyambung tanpa celah ke dinding vertikal 16 px di atasnya!
    for x in range(8, 23):
        if px[x, 2][3] < 200:
            px[x, 2] = V_LIGHT
        if px[x, 1][3] < 200:
            px[x, 1] = V_HI if 10 <= x <= 20 else V_OUT
        px[x, 0] = V_MID if 10 <= x <= 20 else V_OUT
    return im


def build_village_wall_v(wall_h: Image.Image) -> Image.Image:
    """
    16x60 px: Dinding batu kali vertikal organik dari 3 blok utuh 14x20 px milik village_stone_wall_h.png
    sehingga bongkah batu & lumut tetap bulat utuh (tidak berbintik), penuh dari y=0..59!
    """
    W, H = 16, 60
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    patches = [
        wall_h.crop((10, 3, 24, 23)),
        wall_h.crop((34, 3, 48, 23)),
        wall_h.crop((22, 3, 36, 23)),
    ]
    for bi, pch in enumerate(patches):
        im.paste(pch, (1, bi * 20))
    px = im.load()
    for y in range(H):
        for x in range(W):
            px[x, y] = clean_no_black(px[x, y])
            if px[x, y][3] < 200:
                px[x, y] = V_MID
        px[0, y] = V_OUT
        px[W - 1, y] = V_OUT
        if y % 20 == 0 and y > 0:
            for x in range(2, W - 2):
                if (x + y) % 4 != 0:
                    px[x, y] = V_OUT
    return im


def build_city_grand_stairs() -> Image.Image:
    """
    112x68 px:
    - x=0..15 & x=96..111: Pilar Benteng Batu Kota tepat di paling tepi luar (menutup sambungan ujung tembok kota!).
    - x=16..95 (80 px lebar bersih jalan): 9 Anak Tangga Batu Pualam/Granit Kota lurus ortogonal!
    """
    W, H = 112, 68
    im = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    px = im.load()

    OUT_C = (34, 26, 28, 255)
    ST_HI = (210, 200, 176, 255)
    ST_TOP = (188, 176, 150, 255)
    ST_MID = (168, 156, 132, 255)
    ST_SEAM = (140, 128, 106, 255)
    ST_RISE = (116, 104, 84, 255)
    ST_DEEP = (74, 64, 52, 255)

    PIL_CAP_HI = (206, 196, 172, 255)
    PIL_HI = (188, 178, 154, 255)
    PIL_MID = (154, 142, 120, 255)
    PIL_SH = (116, 104, 86, 255)
    WOOD_ACC = (166, 110, 66, 255)
    WOOD_SH = (112, 70, 44, 255)

    # 1. Pilar Benteng Pengapit di paling tepi kiri (x=0..15) & paling tepi kanan (x=96..111), y=0..67
    for px0 in (0, 96):
        pw = 16
        for y in range(0, 68):
            for dx in range(pw):
                x = px0 + dx
                if y in (0, 67) or dx in (0, pw - 1):
                    px[x, y] = OUT_C
                # Sabuk lis kayu di y=12..15 & y=30..33 supaya menyatu 100% dengan sabuk kayu sp_b_citywall_h!
                elif y in (12, 15, 30, 33):
                    px[x, y] = OUT_C
                elif y in (13, 14):
                    px[x, y] = WOOD_ACC if dx < pw - 3 else WOOD_SH
                elif y in (31, 32):
                    px[x, y] = WOOD_ACC if dx < pw - 3 else WOOD_SH
                # Kepala pilar atas (y=1..11) & dasar plinth bawah (y=50..66)
                elif y <= 11 or y >= 50:
                    if y in (1, 2, 51, 52):
                        px[x, y] = PIL_CAP_HI
                    elif y in (5, 50, 62):
                        px[x, y] = OUT_C
                    elif dx <= 2:
                        px[x, y] = PIL_HI
                    elif dx >= pw - 3:
                        px[x, y] = PIL_SH
                    else:
                        px[x, y] = PIL_SH if (y % 5 == 0) else PIL_MID
                else:
                    # Badan tengah pilar berlekuk rel batu vertikal (y=16..49)
                    if dx in (1, 2):
                        px[x, y] = PIL_HI
                    elif dx in (pw - 3, pw - 2):
                        px[x, y] = PIL_SH
                    elif dx in (4, pw - 5):
                        px[x, y] = OUT_C
                    else:
                        px[x, y] = PIL_HI if (5 <= dx <= 7) else (PIL_SH if y % 6 == 0 else PIL_MID)

    # 2. 9 Anak Tangga Batu Kota di x=16..95 (y=2..66)
    y_cur = 2
    for s_i in range(9):
        sh = 7 if s_i < 7 else 8
        sy0 = y_cur
        sy1 = y_cur + sh - 1
        y_cur += sh
        for y in range(sy0, sy1 + 1):
            for x in range(16, 96):
                side_ao = x in (16, 17, 94, 95)
                if y == sy0:
                    px[x, y] = OUT_C if s_i == 0 else ST_DEEP
                elif y == sy0 + 1:
                    px[x, y] = ST_MID if side_ao else ST_HI
                elif y <= sy1 - 2:
                    offset_seam = 10 if (s_i % 2 == 1) else 0
                    is_seam = ((x - 16 + offset_seam) % 20 == 0) and (19 < x < 92)
                    px[x, y] = ST_SEAM if (is_seam or side_ao) else (ST_TOP if y == sy0 + 2 else ST_MID)
                elif y == sy1 - 1:
                    px[x, y] = ST_RISE
                else:
                    px[x, y] = OUT_C if s_i == 8 else ST_DEEP

    return im


def main() -> None:
    wall_h = Image.open(os.path.join(PROPS_DIR, "village_stone_wall_h.png")).convert("RGBA")
    city_h = Image.open(os.path.join(BLDG_DIR, "sp_b_citywall_h.png")).convert("RGBA")

    v_stairs = build_village_stairs(wall_h)
    v_short = build_village_wall_short(wall_h)
    v_vert = build_village_wall_v(wall_h)
    v_corner = build_village_wall_corner(wall_h)
    c_stairs = build_city_grand_stairs()

    outputs = [
        (os.path.join(PROPS_DIR, "village_stairs.png"), v_stairs),
        (os.path.join(PROPS_DIR, "village_stone_wall_short.png"), v_short),
        (os.path.join(PROPS_DIR, "village_stone_wall_v.png"), v_vert),
        (os.path.join(PROPS_DIR, "village_stone_wall_corner.png"), v_corner),
        (os.path.join(BLDG_DIR, "sp_b_grand_stairs.png"), c_stairs),
    ]
    for path, im in outputs:
        for r, g, b, a in im.get_flattened_data():
            assert not (a > 0 and r == 0 and g == 0 and b == 0), f"Pure black in {path}"
        im.save(path)
        print("Saved:", path, im.size)

    sheet = Image.new("RGBA", (320, 190), (155, 199, 92, 255))
    # Simulasi Desa: Wall V -> Corner L -> Wall H -> Stairs -> Wall H -> Short -> Corner R -> Wall V
    sheet.alpha_composite(v_vert, (16, 4))
    c_left = v_corner.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    sheet.alpha_composite(c_left, (16, 48))
    sheet.alpha_composite(wall_h, (36, 48))
    sheet.alpha_composite(v_stairs, (96, 48))
    sheet.alpha_composite(wall_h, (140, 48))
    sheet.alpha_composite(v_short, (200, 48))
    sheet.alpha_composite(v_corner, (236, 48))
    sheet.alpha_composite(v_vert, (244, 4))

    # Simulasi Kota: CityWall H di kiri & kanan, lalu Grand Stairs di tengah menutup 4 px tepi tembok!
    ImageDraw.Draw(sheet).rectangle([0, 92, 319, 189], fill=(214, 198, 172, 255))
    sheet.alpha_composite(city_h, (4, 108))
    sheet.alpha_composite(city_h, (204, 108))
    sheet.alpha_composite(c_stairs, (104, 108))

    os.makedirs(os.path.dirname(PREVIEW_OUT), exist_ok=True)
    sheet.resize((sheet.size[0] * 3, sheet.size[1] * 3), Image.Resampling.NEAREST).save(PREVIEW_OUT)
    print("Saved v2 seam preview:", PREVIEW_OUT)


if __name__ == "__main__":
    main()

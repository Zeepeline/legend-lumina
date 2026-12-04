#!/usr/bin/env python3
"""
Generator 5 aset pixel-art unik bioma salju Puncak Beku (Tugas T5) sesuai docs/ART_BIBLE.md:
- Cahaya dari kiri-atas, bayangan biru-teal dingin, sorotan kuning-es hangat.
- Garis tepi 1 px berwarna gelap dari material sebelahnya (0 piksel hitam #000000).
- Tanpa anti-aliasing / blur tepi luar, proporsi selaras karakter 20x26 px.
"""

from __future__ import annotations
import math
import os
from PIL import Image

OUT_DIR = "/Users/herlambang/Documents/legend-lumina/godot/assets/art/props"
PREVIEW_PATH = "/Users/herlambang/.gemini/antigravity/brain/e90f49ae-e5a1-4796-8865-498b22512094/scratch/snow_props_preview.png"

# Palet token selaras ART_BIBLE.md (0 hitam murni #000000)
SNOW_HI = (252, 252, 240, 255)      # Sorotan kuning-putih hangat kiri-atas
SNOW_BASE = (232, 242, 250, 255)    # Salju terang dasar
SNOW_MID = (196, 216, 234, 255)     # Salju tengah
SNOW_SHD = (146, 176, 204, 255)     # Bayangan biru-teal lembut

STONE_HI = (198, 206, 214, 255)
STONE_LT = (162, 174, 190, 255)
STONE_BASE = (126, 140, 162, 255)
STONE_SHD = (88, 104, 130, 255)

BONE_HI = (248, 244, 224, 255)
BONE_LT = (226, 222, 204, 255)
BONE_BASE = (192, 194, 186, 255)
BONE_SHD = (138, 152, 166, 255)

WOOD_HI = (196, 148, 102, 255)
WOOD_BASE = (152, 106, 70, 255)
WOOD_SHD = (106, 68, 52, 255)

BRONZE_HI = (236, 196, 114, 255)
BRONZE_BASE = (184, 134, 68, 255)
BRONZE_SHD = (128, 84, 48, 255)

CLOTH_HI = (236, 106, 96, 255)
CLOTH_BASE = (196, 64, 68, 255)
CLOTH_SHD = (138, 42, 58, 255)

ICE_HI = (238, 252, 252, 255)
ICE_LT = (158, 232, 244, 255)
ICE_BASE = (96, 192, 220, 255)
ICE_SHD = (58, 136, 176, 255)

FIRE_CORE = (255, 246, 184, 255)
FIRE_MID = (250, 184, 76, 255)
FIRE_EDGE = (224, 106, 48, 255)

GROUND_SHADOW = (22, 48, 68, 92)


def darken_outline(rgba: tuple[int, int, int, int]) -> tuple[int, int, int, int]:
    """Menurunkan kecerahan warna tetangga menjadi garis tepi berwarna gelap (bukan #000000)."""
    r, g, b, _ = rgba
    dr = max(22, int(r * 0.28))
    dg = max(26, int(g * 0.30))
    db = max(38, int(b * 0.36))
    return (dr, dg, db, 255)


def apply_colored_outline(body: Image.Image) -> Image.Image:
    """Menambahkan garis tepi 1 px berwarna di luar siluet opak body."""
    w, h = body.size
    out = body.copy()
    src = body.load()
    dst = out.load()
    dirs = [(-1, 0), (1, 0), (0, -1), (0, 1)]
    for y in range(h):
        for x in range(w):
            if src[x, y][3] > 0:
                continue
            neighbors = []
            for dx, dy in dirs:
                nx, ny = x + dx, y + dy
                if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] == 255:
                    neighbors.append(src[nx, ny])
            if neighbors:
                avg_r = sum(c[0] for c in neighbors) // len(neighbors)
                avg_g = sum(c[1] for c in neighbors) // len(neighbors)
                avg_b = sum(c[2] for c in neighbors) // len(neighbors)
                dst[x, y] = darken_outline((avg_r, avg_g, avg_b, 255))
    return out


def make_ground_shadow(w: int, h: int, cx: float, cy: float, rx: float, ry: float) -> Image.Image:
    sh = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = sh.load()
    for y in range(h):
        for x in range(w):
            dx = (x - cx) / max(1.0, rx)
            dy = (y - cy) / max(1.0, ry)
            d2 = dx * dx + dy * dy
            if d2 <= 1.0:
                alpha = int(96 * (1.0 - d2 * 0.55))
                px[x, y] = (22, 48, 68, max(28, alpha))
    return sh


def compose_with_shadow(body: Image.Image, sh_cx: float, sh_cy: float, sh_rx: float, sh_ry: float) -> Image.Image:
    outlined = apply_colored_outline(body)
    shadow = make_ground_shadow(body.width, body.height, sh_cx, sh_cy, sh_rx, sh_ry)
    return Image.alpha_composite(shadow, outlined)


def put_disc(px, w: int, h: int, cx: float, cy: float, rx: float, ry: float, col):
    for y in range(max(0, int(cy - ry - 1)), min(h, int(cy + ry + 2))):
        for x in range(max(0, int(cx - rx - 1)), min(w, int(cx + rx + 2))):
            dx = (x - cx) / max(0.5, rx)
            dy = (y - cy) / max(0.5, ry)
            if dx * dx + dy * dy <= 1.0:
                px[x, y] = col


def build_ancient_brazier() -> Image.Image:
    """Tungku Obor Kuno Penjaga Cahaya (30x42) dengan relief tanda cahaya & tudung salju."""
    w, h = 30, 42
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()

    # Gundukan salju dasar
    put_disc(px, w, h, 15, 36, 9.5, 3.2, SNOW_MID)
    put_disc(px, w, h, 14, 35.5, 8.2, 2.6, SNOW_BASE)
    put_disc(px, w, h, 12.5, 35, 5.0, 1.8, SNOW_HI)

    # Kaki tumpuan batu melebar (y=30..36)
    for y in range(30, 36):
        for x in range(9, 22):
            if x < 12:
                px[x, y] = STONE_HI if y < 32 else STONE_LT
            elif x < 18:
                px[x, y] = STONE_BASE
            else:
                px[x, y] = STONE_SHD

    # Batang pilar batu berukir relief tanda cahaya (y=17..30, x=11..19)
    for y in range(17, 30):
        for x in range(11, 20):
            if x <= 12:
                px[x, y] = STONE_LT
            elif x <= 16:
                px[x, y] = STONE_BASE
            else:
                px[x, y] = STONE_SHD
    # Relief bercahaya sian-emas di tengah pilar (tanda telapak cahaya Selene)
    for rx, ry, col in [
        (15, 21, ICE_HI), (14, 22, ICE_LT), (15, 22, FIRE_CORE), (16, 22, ICE_LT),
        (15, 23, ICE_HI), (14, 24, ICE_BASE), (15, 24, ICE_LT), (16, 24, ICE_BASE),
        (15, 25, STONE_SHD),
    ]:
        px[rx, ry] = col

    # Mangkuk perunggu obor (y=11..17)
    for y in range(11, 17):
        half = 7 if y <= 13 else (6 if y == 14 else 5)
        for x in range(15 - half, 15 + half + 1):
            if x < 13:
                px[x, y] = BRONZE_HI if y <= 12 else BRONZE_BASE
            elif x <= 17:
                px[x, y] = BRONZE_BASE
            else:
                px[x, y] = BRONZE_SHD

    # Tudung salju di bibir kiri mangkuk
    for sx, sy, scol in [
        (8, 10, SNOW_HI), (9, 10, SNOW_HI), (10, 10, SNOW_HI), (11, 10, SNOW_BASE),
        (8, 11, SNOW_BASE), (9, 11, SNOW_HI), (10, 11, SNOW_BASE), (11, 11, SNOW_MID),
        (9, 12, SNOW_MID),
    ]:
        px[sx, sy] = scol

    # Bara & lidah api hangat di tengah mangkuk (y=5..11)
    put_disc(px, w, h, 15.5, 9.5, 3.6, 2.4, FIRE_EDGE)
    put_disc(px, w, h, 15.2, 8.8, 2.5, 2.2, FIRE_MID)
    put_disc(px, w, h, 15.0, 8.2, 1.4, 1.6, FIRE_CORE)
    px[15, 5] = FIRE_EDGE
    px[15, 6] = FIRE_MID
    px[14, 7] = FIRE_CORE

    return compose_with_shadow(im, 16.5, 37.0, 10.5, 3.5)


def build_dragon_rib_arch() -> Image.Image:
    """Sepasang Fosil Rusuk Tulang Naga meruncing berselimut salju (54x46) — ikon Pegunungan Tulang Naga."""
    w, h = 54, 46
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()

    def draw_curved_rib(x0: float, y0: float, ctrl_x: float, ctrl_y: float, x1: float, y1: float, r_base: float, is_back: bool):
        steps = 64
        for i in range(steps + 1):
            t = i / steps
            mt = 1.0 - t
            bx = mt * mt * x0 + 2 * mt * t * ctrl_x + t * t * x1
            by = mt * mt * y0 + 2 * mt * t * ctrl_y + t * t * y1
            rad = max(0.85, r_base * (1.0 - 0.72 * (t ** 1.25)))
            joint = (i in (18, 36)) and not is_back
            r_int = int(math.ceil(rad + 1))
            for oy in range(-r_int, r_int + 1):
                for ox in range(-r_int, r_int + 1):
                    if ox * ox + oy * oy > rad * rad:
                        continue
                    ix, iy = int(round(bx + ox)), int(round(by + oy))
                    if not (1 <= ix < w - 1 and 1 <= iy < h - 1):
                        continue
                    if is_back:
                        px[ix, iy] = BONE_SHD if (ox + oy > 0) else BONE_BASE
                    elif joint:
                        px[ix, iy] = BONE_SHD
                    elif ox * 0.7 + oy * 0.7 <= -rad * 0.32:
                        px[ix, iy] = BONE_HI
                    elif ox * 0.7 + oy * 0.7 <= rad * 0.22:
                        px[ix, iy] = BONE_LT
                    elif ox * 0.7 + oy * 0.7 <= rad * 0.62:
                        px[ix, iy] = BONE_BASE
                    else:
                        px[ix, iy] = BONE_SHD

    # Rusuk belakang lebih pendek (kedalaman 3D)
    draw_curved_rib(15.0, 38.0, 9.0, 18.0, 22.0, 11.0, 2.3, True)
    draw_curved_rib(39.0, 38.0, 45.0, 18.0, 32.0, 11.0, 2.3, True)

    # Sepasang rusuk utama raksasa melengkung meruncing di puncak dengan celah langit 5 px
    draw_curved_rib(11.0, 39.0, 4.0, 14.0, 24.0, 5.0, 3.5, False)
    draw_curved_rib(43.0, 39.0, 50.0, 14.0, 30.0, 5.0, 3.5, False)

    # Tudung salju di punggung kiri-atas rusuk utama
    for sx, sy, rx_s, ry_s, col in [
        (11.0, 21.0, 2.0, 2.8, SNOW_HI),
        (14.5, 13.0, 2.4, 1.8, SNOW_HI),
        (19.0, 8.2, 2.2, 1.3, SNOW_BASE),
        (36.0, 8.8, 2.2, 1.3, SNOW_BASE),
    ]:
        put_disc(px, w, h, sx, sy, rx_s, ry_s, col)

    # Gundukan salju pangkal rusuk menutup bagian bawah tulang secara alami
    put_disc(px, w, h, 12.5, 39.5, 9.0, 3.6, SNOW_MID)
    put_disc(px, w, h, 11.5, 38.8, 7.2, 2.8, SNOW_BASE)
    put_disc(px, w, h, 9.8, 38.2, 4.2, 1.8, SNOW_HI)

    put_disc(px, w, h, 41.5, 39.5, 9.0, 3.6, SNOW_SHD)
    put_disc(px, w, h, 40.5, 38.8, 7.0, 2.8, SNOW_MID)
    put_disc(px, w, h, 38.8, 38.2, 4.2, 1.8, SNOW_BASE)

    sh1 = make_ground_shadow(w, h, 14.0, 41.0, 10.0, 3.0)
    sh2 = make_ground_shadow(w, h, 42.5, 41.0, 10.0, 3.0)
    base_sh = Image.alpha_composite(sh1, sh2)
    return Image.alpha_composite(base_sh, apply_colored_outline(im))


def build_tapal_sled() -> Image.Image:
    """Kereta Luncur Kafilah Tapal Salju (38x26) bermuatan kain wol & peti kayu."""
    w, h = 38, 26
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()

    # Bilah luncur kayu bawah (runners) dengan ujung depan melengkung naik di kiri
    for x in range(6, 33):
        px[x, 20] = WOOD_BASE if x < 24 else WOOD_SHD
        px[x, 21] = WOOD_SHD
    # Lengkungan depan kiri
    for lx, ly in [(5, 19), (4, 18), (4, 17), (5, 16), (6, 16)]:
        px[lx, ly] = WOOD_HI
    # Tiang penyangga bilah ke dek kereta
    for sx in [10, 18, 27]:
        for sy in range(16, 20):
            px[sx, sy] = WOOD_SHD

    # Dek papan kayu kereta (y=14..16, x=7..32)
    for y in range(14, 17):
        for x in range(7, 32):
            if y == 14:
                px[x, y] = WOOD_HI if (x % 5 != 0) else WOOD_BASE
            else:
                px[x, y] = WOOD_BASE if x < 24 else WOOD_SHD

    # Muatan kiri: peti perbekalan kayu berikat perunggu (x=9..18, y=8..14)
    for y in range(8, 14):
        for x in range(9, 19):
            if x == 13 or y == 10:
                px[x, y] = BRONZE_HI if x < 15 else BRONZE_BASE
            elif x <= 11 or y == 8:
                px[x, y] = WOOD_HI
            elif x <= 16:
                px[x, y] = WOOD_BASE
            else:
                px[x, y] = WOOD_SHD

    # Muatan kanan: gulungan kain wol merah-hangat Tapal Salju (x=19..30, y=8..14)
    put_disc(px, w, h, 24.5, 11.0, 5.5, 3.4, CLOTH_BASE)
    put_disc(px, w, h, 23.0, 10.0, 3.8, 2.2, CLOTH_HI)
    for y in range(9, 14):
        for x in range(26, 30):
            if px[x, y][3] > 0:
                px[x, y] = CLOTH_SHD

    # Selimut salju tipis di atas muatan & gundukan salju di roda belakang
    put_disc(px, w, h, 13.0, 7.5, 4.2, 1.4, SNOW_HI)
    put_disc(px, w, h, 23.5, 7.8, 3.8, 1.4, SNOW_BASE)
    put_disc(px, w, h, 30.0, 20.5, 4.5, 2.0, SNOW_MID)
    put_disc(px, w, h, 29.0, 20.0, 3.2, 1.4, SNOW_BASE)

    return compose_with_shadow(im, 20.0, 21.8, 14.5, 3.0)


def build_wayfinder_cairn() -> Image.Image:
    """Tumpukan Batu Penunjuk Pendaki / Cairn (22x30) berpita kain merah hangat."""
    w, h = 22, 30
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()

    # Salju dasar
    put_disc(px, w, h, 11, 25.5, 7.2, 2.6, SNOW_MID)
    put_disc(px, w, h, 10, 25.0, 5.8, 2.0, SNOW_BASE)

    # 4 batu bulat bertumpuk dari besar ke kecil (cahaya kiri-atas)
    stones = [
        (11.0, 22.0, 6.2, 3.6),
        (11.0, 17.0, 4.8, 3.0),
        (10.8, 12.5, 3.6, 2.5),
        (10.8, 8.5, 2.4, 2.0),
    ]
    for cx, cy, rx, ry in stones:
        for y in range(int(cy - ry - 1), int(cy + ry + 2)):
            for x in range(int(cx - rx - 1), int(cx + rx + 2)):
                dx = (x - cx) / rx
                dy = (y - cy) / ry
                if dx * dx + dy * dy <= 1.0 and 1 <= x < w - 1 and 1 <= y < h - 1:
                    shade = dx * 0.65 + dy * 0.65
                    if shade < -0.35:
                        px[x, y] = STONE_HI
                    elif shade < 0.10:
                        px[x, y] = STONE_LT
                    elif shade < 0.48:
                        px[x, y] = STONE_BASE
                    else:
                        px[x, y] = STONE_SHD

    # Pita kain merah pemandu pendaki di leher batu ke-2, berkibar ke kanan
    for x in range(7, 15):
        px[x, 14] = CLOTH_HI if x < 11 else CLOTH_BASE
        px[x, 15] = CLOTH_BASE if x < 12 else CLOTH_SHD
    for rx_p, ry_p, col in [
        (15, 14, CLOTH_HI), (16, 14, CLOTH_BASE), (17, 15, CLOTH_BASE),
        (18, 15, CLOTH_SHD), (16, 16, CLOTH_SHD), (17, 16, CLOTH_SHD),
    ]:
        px[rx_p, ry_p] = col

    # Tudung salju di batu puncak & bahu kiri
    put_disc(px, w, h, 10.2, 6.8, 2.2, 1.2, SNOW_HI)
    put_disc(px, w, h, 7.2, 19.2, 2.0, 1.1, SNOW_HI)

    return compose_with_shadow(im, 12.0, 26.2, 7.5, 2.6)


def build_ice_cluster() -> Image.Image:
    """Rumpun Kristal Es Puncak berfaset 3-sisi (26x32)."""
    w, h = 26, 32
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()

    # Salju dasar
    put_disc(px, w, h, 13, 27.0, 8.0, 2.8, SNOW_MID)
    put_disc(px, w, h, 12, 26.5, 6.2, 2.1, SNOW_BASE)

    def draw_prism(base_x: float, base_y: float, tip_x: float, tip_y: float, half_w: float):
        steps = int(abs(base_y - tip_y)) + 2
        for s in range(steps + 1):
            t = s / max(1, steps)
            cx = base_x + (tip_x - base_x) * t
            cy = base_y + (tip_y - base_y) * t
            hw = half_w * (1.0 - t * 0.82)
            iy = int(round(cy))
            if not (1 <= iy < h - 1):
                continue
            x0 = int(round(cx - hw))
            x1 = int(round(cx + hw))
            span = max(1, x1 - x0 + 1)
            for ix in range(x0, x1 + 1):
                if not (1 <= ix < w - 1):
                    continue
                rel = (ix - x0) / span
                if t > 0.78 and rel < 0.65:
                    px[ix, iy] = ICE_HI
                elif rel < 0.34:
                    px[ix, iy] = ICE_HI if t > 0.35 else ICE_LT
                elif rel < 0.68:
                    px[ix, iy] = ICE_LT if t > 0.5 else ICE_BASE
                else:
                    px[ix, iy] = ICE_SHD

    # 3 prisma belakang/samping + 1 prisma utama tengah
    draw_prism(8.5, 25.5, 5.5, 13.0, 3.2)
    draw_prism(17.5, 25.5, 20.5, 14.0, 3.2)
    draw_prism(13.0, 26.0, 13.0, 5.0, 4.2)
    draw_prism(10.5, 26.5, 9.5, 18.0, 2.4)

    # Selimut salju lembut di pangkal depan kristal agar tertanam alami
    put_disc(px, w, h, 9.0, 26.5, 4.2, 1.8, SNOW_HI)
    put_disc(px, w, h, 16.5, 26.8, 4.5, 1.8, SNOW_BASE)

    # Kilau kristal putih 1 px di sisi kiri-atas prisma utama
    px[12, 8] = SNOW_HI
    px[12, 9] = SNOW_HI
    px[11, 10] = SNOW_HI

    return compose_with_shadow(im, 14.0, 27.8, 8.5, 2.8)


def verify_no_pure_black(img: Image.Image, name: str) -> None:
    px = img.load()
    for y in range(img.height):
        for x in range(img.width):
            r, g, b, a = px[x, y]
            if a > 0 and r == 0 and g == 0 and b == 0:
                raise AssertionError(f"{name} memiliki piksel hitam murni #000000 di ({x},{y})!")


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    os.makedirs(os.path.dirname(PREVIEW_PATH), exist_ok=True)

    assets = [
        ("snow_ancient_brazier.png", build_ancient_brazier()),
        ("snow_dragon_rib_arch.png", build_dragon_rib_arch()),
        ("snow_tapal_sled.png", build_tapal_sled()),
        ("snow_wayfinder_cairn.png", build_wayfinder_cairn()),
        ("snow_ice_cluster.png", build_ice_cluster()),
    ]

    for fname, img in assets:
        verify_no_pure_black(img, fname)
        img.save(os.path.join(OUT_DIR, fname))
        print(f"Saved {fname}: {img.size}")

    # Render lembar preview 4x di atas latar salju Puncak Beku (#DCE6F0) untuk Self-Review Gate
    scale = 4
    pad = 16
    total_w = sum(im.width * scale for _, im in assets) + pad * (len(assets) + 1)
    max_h = max(im.height * scale for _, im in assets) + pad * 2
    sheet = Image.new("RGBA", (total_w, max_h), (216, 228, 240, 255))
    cur_x = pad
    for _, im in assets:
        up = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
        uy = max_h - pad - up.height
        sheet.alpha_composite(up, (cur_x, uy))
        cur_x += up.width + pad
    sheet.save(PREVIEW_PATH)
    print(f"Saved preview -> {PREVIEW_PATH}")


if __name__ == "__main__":
    main()

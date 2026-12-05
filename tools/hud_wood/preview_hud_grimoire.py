"""Render 2 varian HUD HD (1440x810) dengan font Serif & border hand-inked Botanical Grimoire.

Menjadikan media_1796410363950_129667d4.jpg sebagai patokan penuh di resolusi tampilan Godot
(stretch/mode = canvas_items: dunia game + ikon piksel tetap 3x nearest tajam, sedangkan font PT Serif
dan border kertas vellum bertinta hand-inked merender halus & tajam di 1440x810):

- Font PT Serif (Regular & Bold) untuk nuansa buku cerita klasik (LV 8, DESA LUMINA, BD · Misi Aktif, dll.)
- Kertas vellum bertekstur matte dengan gradasi tea-stained di tepi dalam (tanpa bevel 3D mengilap)
- Garis tinta charcoal (#231c1a, nol #000000) membulat dengan gelombang pena organik + bayangan lembut feathered
- Ubin jurus double-inked (garis tinta luar -> cincin krem -> garis tinta dalam -> gouache Moss aktif / Plum)
- Panah kursor krem bergaris tinta pada jurus aktif, sulur daun lengkung + kuncup bunga, & bintang 4-ujung

Jalankan dari akar repo:
  python3 tools/hud_wood/preview_hud_grimoire.py
"""
from __future__ import annotations

import math
import random
import sys
from pathlib import Path
from typing import Callable
from PIL import Image, ImageDraw, ImageFilter, ImageFont

sys.path.insert(0, str(Path(__file__).resolve().parent))
from preview_hud_options import (  # noqa: E402
    BASE_H,
    BASE_W,
    OUT_DIR,
    SCALE,
    SAFE_EXCLUSIONS,
    build_populated_minimap,
    draw_wayfinder_arrow,
    load_assets,
    rects_overlap,
    verify_hud_layer,
)

W = BASE_W * SCALE  # 1440
H = BASE_H * SCALE  # 810
SS = 2  # 2x supersampling untuk garis pena tinta, sulur, dan kurva mulus tanpa tangga kasar

FONT_PATH = "/System/Library/Fonts/Supplemental/PTSerif.ttc"

# Palet patokan dari gambar referensi pemilik (0 piksel #000000)
INK = (35, 28, 26, 255)             # #231c1a charcoal espresso
INK_RGB = (35, 28, 26)
SHADOW_COL = (22, 16, 26, 178)      # #16101a plum gelap lembut untuk drop shadow

VELLUM_MID = (232, 213, 181)        # #e8d5b5
VELLUM_EDGE = (204, 177, 136)       # #ccb188 tea-stained tepi kertas
VELLUM_CREAM = (245, 234, 210, 255) # #f5ead2 cincin krem dalam ubin skill

PLUM_MID = (81, 66, 85)             # #514255
PLUM_DARK = (61, 48, 66)            # #3d3042
PLUM_EDGE = (44, 34, 48)            # #2c2230
PLUM_SOFT = (71, 57, 75)

LAV_MID = (145, 124, 146)           # #917c92
LAV_EDGE = (118, 99, 120)

MOSS_MID = (60, 72, 39)             # #3c4827
MOSS_EDGE = (42, 52, 26)

SAGE_MID = (146, 154, 88)           # #929a58
SAGE_EDGE = (117, 125, 65)

LEAF_DARK = (108, 132, 62, 255)
LEAF_LIGHT = (164, 188, 102, 255)
BUD_LAV = (182, 152, 192, 255)
BUD_CORAL = (224, 120, 102, 255)
STAR_GOLD = (236, 198, 96, 255)
STAR_HI = (252, 238, 180, 255)

BAR_HP = ((214, 96, 80, 255), (240, 148, 128, 255), (232, 190, 92, 255))
BAR_STA = ((92, 176, 88, 255), (154, 224, 138, 255))
BAR_MP = ((96, 126, 196, 255), (158, 186, 240, 255))
BAR_EXP = ((226, 184, 86, 255), (248, 224, 148, 255))


def load_serif_fonts() -> dict[str, ImageFont.FreeTypeFont]:
    """Muat keluarga font PT Serif (OFL) Regular & Bold pada ukuran tajam 1440x810."""
    return {
        "title_b": ImageFont.truetype(FONT_PATH, 19, index=3),
        "head_b": ImageFont.truetype(FONT_PATH, 21, index=3),
        "body_r": ImageFont.truetype(FONT_PATH, 21, index=0),
        "body_b": ImageFont.truetype(FONT_PATH, 20, index=3),
        "small_b": ImageFont.truetype(FONT_PATH, 18, index=3),
        "small_r": ImageFont.truetype(FONT_PATH, 19, index=0),
        "mp_b": ImageFont.truetype(FONT_PATH, 17, index=3),
    }


def _wobbly_rounded_pts(
    x: float,
    y: float,
    w: float,
    h: float,
    r: float,
    seed: int,
    wobble: float = 0.65,
) -> list[tuple[float, float]]:
    """Hasilkan simpul poligon membulat dengan sedikit variasi pena hand-drawn."""
    r = min(r, w * 0.45, h * 0.45)
    pts: list[tuple[float, float]] = []
    corners = [
        (x + w - r, y + r, -math.pi * 0.5, 0.0),
        (x + w - r, y + h - r, 0.0, math.pi * 0.5),
        (x + r, y + h - r, math.pi * 0.5, math.pi),
        (x + r, y + r, math.pi, math.pi * 1.5),
    ]
    perim_samples = 6
    for ci, (cx, cy, a0, a1) in enumerate(corners):
        for i in range(perim_samples + 1):
            t = i / perim_samples
            ang = a0 + (a1 - a0) * t
            pts.append((cx + math.cos(ang) * r, cy + math.sin(ang) * r))
        # Tambahkan beberapa titik sepanjang sisi lurus setelah sudut ini
        nx, ny, na0, _ = corners[(ci + 1) % 4]
        end_x = nx + math.cos(na0) * r
        end_y = ny + math.sin(na0) * r
        sx, sy = pts[-1]
        for s in range(1, 5):
            st = s / 5.0
            pts.append((sx + (end_x - sx) * st, sy + (end_y - sy) * st))

    rng = random.Random(seed)
    out: list[tuple[float, float]] = []
    cx_m = x + w * 0.5
    cy_m = y + h * 0.5
    for px, py in pts:
        dx = px - cx_m
        dy = py - cy_m
        ln = max(1.0, math.hypot(dx, dy))
        jit = rng.uniform(-wobble, wobble)
        out.append((px + dx / ln * jit, py + dy / ln * jit))
    return out


def make_textured_paper(
    w: int,
    h: int,
    base_rgb: tuple[int, int, int],
    edge_rgb: tuple[int, int, int],
    seed: int,
    edge_px: float = 11.0,
) -> Image.Image:
    """Buat permukaan kertas matte berbutir halus & gradasi tea-stained di tepi."""
    img = Image.new("RGBA", (w, h), (*base_rgb, 255))
    rng = random.Random(seed * 97 + 13)
    px = img.load()
    assert px is not None
    for yy in range(h):
        dy = min(yy, h - 1 - yy)
        for xx in range(w):
            dx = min(xx, w - 1 - xx)
            d_edge = min(dx, dy)
            t_edge = max(0.0, 1.0 - d_edge / max(1.0, edge_px)) ** 1.6
            grain = rng.randint(-5, 5)
            r = int(base_rgb[0] * (1.0 - t_edge) + edge_rgb[0] * t_edge) + grain
            g = int(base_rgb[1] * (1.0 - t_edge) + edge_rgb[1] * t_edge) + grain
            b = int(base_rgb[2] * (1.0 - t_edge) + edge_rgb[2] * t_edge) + grain
            px[xx, yy] = (max(12, min(252, r)), max(12, min(252, g)), max(12, min(252, b)), 255)
    return img


def draw_ink_panel(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    base_rgb: tuple[int, int, int],
    edge_rgb: tuple[int, int, int],
    radius: float = 10.0,
    ink_w: float = 3.0,
    inner_ring_col: tuple[int, int, int, int] | None = None,
    seed: int = 1,
) -> None:
    """Gambar panel Grimoire dengan kertas matte tea-stained dan border pena hand-inked 2x SS."""
    pad = 4
    sw = (w + pad * 2) * SS
    sh = (h + pad * 2) * SS

    paper = make_textured_paper(w + pad * 2, h + pad * 2, base_rgb, edge_rgb, seed=seed, edge_px=max(6.0, min(w, h) * 0.24))
    paper_hi = paper.resize((sw, sh), Image.Resampling.BILINEAR)

    mask = Image.new("L", (sw, sh), 0)
    mdraw = ImageDraw.Draw(mask)
    pts_outer = _wobbly_rounded_pts(pad * SS, pad * SS, w * SS, h * SS, radius * SS, seed=seed, wobble=0.8 * SS)
    mdraw.polygon(pts_outer, fill=255)

    panel_ss = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    panel_ss.paste(paper_hi, (0, 0), mask)
    pdraw = ImageDraw.Draw(panel_ss)

    if inner_ring_col is not None:
        inset_in = (ink_w + 1.8) * SS
        pts_in = _wobbly_rounded_pts(
            pad * SS + inset_in,
            pad * SS + inset_in,
            w * SS - inset_in * 2,
            h * SS - inset_in * 2,
            max(2.0, (radius - 3.5) * SS),
            seed=seed + 31,
            wobble=0.45 * SS,
        )
        pdraw.line(pts_in + [pts_in[0]], fill=inner_ring_col, width=max(2, round(1.8 * SS)), joint="curve")

    pdraw.line(pts_outer + [pts_outer[0]], fill=INK, width=max(2, round(ink_w * SS)), joint="curve")
    panel = panel_ss.resize((w + pad * 2, h + pad * 2), Image.Resampling.LANCZOS)
    dst.alpha_composite(panel, (x - pad, y - pad))


def draw_double_ink_skill_tile(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    fill_rgb: tuple[int, int, int],
    edge_rgb: tuple[int, int, int],
    ring_col: tuple[int, int, int, int],
    seed: int,
) -> None:
    """Ubin skill khas referensi: garis tinta luar -> cincin krem -> garis tinta dalam -> cat gouache."""
    pad = 4
    sw = (w + pad * 2) * SS
    sh = (h + pad * 2) * SS
    tile_ss = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))

    # Lapisan luar krem ring
    mask_outer = Image.new("L", (sw, sh), 0)
    pts_outer = _wobbly_rounded_pts(pad * SS, pad * SS, w * SS, h * SS, 11.0 * SS, seed=seed, wobble=0.7 * SS)
    ImageDraw.Draw(mask_outer).polygon(pts_outer, fill=255)
    cream_fill = Image.new("RGBA", (sw, sh), ring_col)
    tile_ss.paste(cream_fill, (0, 0), mask_outer)

    # Bidang gouache dalam (berjarak ~4.5 px dari luar)
    gap = 6.5 * SS
    pts_inner = _wobbly_rounded_pts(
        pad * SS + gap,
        pad * SS + gap,
        w * SS - gap * 2,
        h * SS - gap * 2,
        7.0 * SS,
        seed=seed + 19,
        wobble=0.55 * SS,
    )
    gouache = make_textured_paper(w + pad * 2, h + pad * 2, fill_rgb, edge_rgb, seed=seed + 7, edge_px=min(w, h) * 0.25)
    gouache_ss = gouache.resize((sw, sh), Image.Resampling.BILINEAR)
    mask_inner = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask_inner).polygon(pts_inner, fill=255)
    tile_ss.paste(gouache_ss, (0, 0), mask_inner)

    tdraw = ImageDraw.Draw(tile_ss)
    tdraw.line(pts_inner + [pts_inner[0]], fill=INK, width=round(2.4 * SS), joint="curve")
    tdraw.line(pts_outer + [pts_outer[0]], fill=INK, width=round(3.0 * SS), joint="curve")

    tile = tile_ss.resize((w + pad * 2, h + pad * 2), Image.Resampling.LANCZOS)
    dst.alpha_composite(tile, (x - pad, y - pad))


def draw_ink_bar(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    ratio: float,
    track_rgb: tuple[int, int, int],
    fill_col: tuple[int, int, int, int],
    hi_col: tuple[int, int, int, int],
    ghost_ratio: float = -1.0,
    ghost_col: tuple[int, int, int, int] | None = None,
    seed: int = 10,
) -> None:
    """Bar status melengkung halus dengan bingkai tinta hand-inked."""
    pad = 2
    sw, sh = (w + pad * 2) * SS, (h + pad * 2) * SS
    bar_ss = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    pts = _wobbly_rounded_pts(pad * SS, pad * SS, w * SS, h * SS, (h * 0.45) * SS, seed=seed, wobble=0.35 * SS)
    mask = Image.new("L", (sw, sh), 0)
    ImageDraw.Draw(mask).polygon(pts, fill=255)

    fill_layer = Image.new("RGBA", (sw, sh), (*track_rgb, 255))
    fdraw = ImageDraw.Draw(fill_layer)
    ix = pad * SS + 2 * SS
    iy = pad * SS + 2 * SS
    iw = (w - 4) * SS
    ih = (h - 4) * SS
    if ghost_col is not None and ghost_ratio > ratio:
        gw = round(iw * ghost_ratio)
        fdraw.rectangle((ix, iy, ix + gw, iy + ih), fill=ghost_col)
    fw = max(2, round(iw * ratio))
    fdraw.rectangle((ix, iy, ix + fw, iy + ih), fill=fill_col)
    fdraw.rectangle((ix, iy, ix + fw, iy + max(2, round(ih * 0.34))), fill=hi_col)

    bar_ss.paste(fill_layer, (0, 0), mask)
    ImageDraw.Draw(bar_ss).line(pts + [pts[0]], fill=INK, width=round(2.4 * SS), joint="curve")
    out = bar_ss.resize((w + pad * 2, h + pad * 2), Image.Resampling.LANCZOS)
    dst.alpha_composite(out, (x - pad, y - pad))


def draw_leaf(draw: ImageDraw.ImageDraw, cx: float, cy: float, ang: float, length: float, width: float, fill: tuple[int, int, int, int]) -> None:
    ca, sa = math.cos(ang), math.sin(ang)
    pa, psa = -sa, ca
    pts = [
        (cx, cy),
        (cx + ca * length * 0.45 + pa * width, cy + sa * length * 0.45 + psa * width),
        (cx + ca * length, cy + sa * length),
        (cx + ca * length * 0.45 - pa * width, cy + sa * length * 0.45 - psa * width),
    ]
    draw.polygon(pts, fill=fill)
    draw.line(pts + [pts[0]], fill=INK, width=round(1.7 * SS), joint="curve")


def draw_blossom(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, petal_col: tuple[int, int, int, int]) -> None:
    for i in range(5):
        a = i * math.tau / 5.0 - 0.3
        px = cx + math.cos(a) * r * 0.62
        py = cy + math.sin(a) * r * 0.62
        pr = r * 0.46
        draw.ellipse((px - pr, py - pr, px + pr, py + pr), fill=petal_col, outline=INK, width=round(1.5 * SS))
    cr = r * 0.34
    draw.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=STAR_GOLD, outline=INK, width=round(1.3 * SS))


def draw_botanical_corner(dst: Image.Image, x: int, y: int, corner: str, with_flower: bool = False) -> None:
    """Sulur daun melengkung & bunga botani hand-inked halus untuk sudut bingkai."""
    size = 44
    cs = size * SS
    canvas = Image.new("RGBA", (cs, cs), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    # Buat di koordinat pojok kiri-atas (tl), lalu cermin sesuai sudut target
    stem = [(6 * SS, 34 * SS), (5 * SS, 18 * SS), (11 * SS, 9 * SS), (22 * SS, 5 * SS), (35 * SS, 6 * SS)]
    d.line(stem, fill=INK, width=round(2.1 * SS), joint="curve")
    draw_leaf(d, 7 * SS, 22 * SS, -2.55, 11 * SS, 4.0 * SS, LEAF_DARK)
    draw_leaf(d, 10 * SS, 13 * SS, -1.75, 11 * SS, 4.2 * SS, LEAF_LIGHT)
    draw_leaf(d, 20 * SS, 6 * SS, -0.55, 12 * SS, 4.2 * SS, LEAF_DARK)
    draw_leaf(d, 26 * SS, 7 * SS, 0.38, 10 * SS, 3.6 * SS, LEAF_LIGHT)
    if with_flower:
        draw_blossom(d, 11 * SS, 12 * SS, 6.2 * SS, BUD_CORAL if corner == "tl" else BUD_LAV)

    img = canvas.resize((size, size), Image.Resampling.LANCZOS)
    if corner == "tr":
        img = img.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    elif corner == "bl":
        img = img.transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    elif corner == "br":
        img = img.transpose(Image.Transpose.FLIP_LEFT_RIGHT).transpose(Image.Transpose.FLIP_TOP_BOTTOM)
    dst.alpha_composite(img, (x, y))


def draw_title_flourish(dst: Image.Image, x: int, y: int, flip_x: bool = False, light_stem: bool = False) -> None:
    """Ornamen sulur kecil pengapit judul seperti '──❧ AREA MAP ❧──' pada referensi."""
    w, h = 28, 16
    cs_w, cs_h = w * SS, h * SS
    canvas = Image.new("RGBA", (cs_w, cs_h), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    stem_col = (224, 204, 174, 255) if light_stem else INK
    d.line([(2 * SS, 8 * SS), (11 * SS, 7 * SS), (20 * SS, 9 * SS), (26 * SS, 8 * SS)], fill=stem_col, width=round(1.6 * SS), joint="curve")
    draw_leaf(d, 10 * SS, 7 * SS, -2.45, 8.5 * SS, 3.0 * SS, LEAF_LIGHT)
    draw_leaf(d, 17 * SS, 9 * SS, 2.55, 8.0 * SS, 2.8 * SS, LEAF_DARK)
    img = canvas.resize((w, h), Image.Resampling.LANCZOS)
    if flip_x:
        img = img.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    dst.alpha_composite(img, (x, y))


def draw_star4_hd(dst: Image.Image, cx: int, cy: int, r: float = 8.0) -> None:
    size = 24
    cs = size * SS
    canvas = Image.new("RGBA", (cs, cs), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    mid = size * 0.5 * SS
    ro = r * SS
    ri = r * 0.34 * SS
    pts: list[tuple[float, float]] = []
    for i in range(8):
        ang = -math.pi * 0.5 + i * math.pi * 0.25
        rad = ro if i % 2 == 0 else ri
        pts.append((mid + math.cos(ang) * rad, mid + math.sin(ang) * rad))
    d.polygon(pts, fill=STAR_GOLD)
    d.line(pts + [pts[0]], fill=INK, width=round(1.9 * SS), joint="curve")
    d.ellipse((mid - 1.8 * SS, mid - 1.8 * SS, mid + 1.8 * SS, mid + 1.8 * SS), fill=STAR_HI)
    img = canvas.resize((size, size), Image.Resampling.LANCZOS)
    dst.alpha_composite(img, (cx - size // 2, cy - size // 2))


def draw_cursor_pointer(dst: Image.Image, x: int, y: int) -> None:
    """Panah kursor krem bertinta charcoal seperti pada tile 'Nature's Touch' referensi."""
    size = 28
    cs = size * SS
    canvas = Image.new("RGBA", (cs, cs), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    pts = [
        (4 * SS, 4 * SS),
        (22 * SS, 13 * SS),
        (13 * SS, 16 * SS),
        (9 * SS, 24 * SS),
    ]
    d.polygon(pts, fill=VELLUM_CREAM)
    d.line(pts + [pts[0]], fill=INK, width=round(2.3 * SS), joint="curve")
    img = canvas.resize((size, size), Image.Resampling.LANCZOS)
    dst.alpha_composite(img, (x, y))


def draw_mini_icon_hd(dst: Image.Image, kind: str, cx: int, cy: int) -> None:
    size = 20
    cs = size * SS
    canvas = Image.new("RGBA", (cs, cs), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    m = size * 0.5 * SS
    if kind == "heart":
        pts = [
            (m, m + 5.8 * SS),
            (m - 6.0 * SS, m + 0.3 * SS),
            (m - 5.2 * SS, m - 4.2 * SS),
            (m - 2.0 * SS, m - 5.0 * SS),
            (m, m - 2.4 * SS),
            (m + 2.0 * SS, m - 5.0 * SS),
            (m + 5.2 * SS, m - 4.2 * SS),
            (m + 6.0 * SS, m + 0.3 * SS),
        ]
        d.polygon(pts, fill=BAR_HP[0])
        d.line(pts + [pts[0]], fill=INK, width=round(1.8 * SS), joint="curve")
    elif kind == "leaf":
        draw_leaf(d, m - 5.5 * SS, m + 4.0 * SS, -0.68, 12.5 * SS, 4.4 * SS, (112, 194, 96, 255))
    elif kind == "star":
        ro, ri = 6.4 * SS, 2.4 * SS
        pts2 = [
            (m + math.cos(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri),
             m + math.sin(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri))
            for i in range(8)
        ]
        d.polygon(pts2, fill=BAR_MP[1])
        d.line(pts2 + [pts2[0]], fill=INK, width=round(1.7 * SS), joint="curve")
    img = canvas.resize((size, size), Image.Resampling.LANCZOS)
    dst.alpha_composite(img, (cx - size // 2, cy - size // 2))


def draw_text_centered(
    draw: ImageDraw.ImageDraw,
    box: tuple[int, int, int, int],
    text: str,
    font: ImageFont.FreeTypeFont,
    fill: tuple[int, int, int, int],
    shadow: tuple[int, int, int, int] | None = None,
    dy: int = 0,
) -> None:
    bb = draw.textbbox((0, 0), text, font=font)
    tw = bb[2] - bb[0]
    th = bb[3] - bb[1]
    tx = box[0] + (box[2] - box[0] - tw) / 2.0 - bb[0]
    ty = box[1] + (box[3] - box[1] - th) / 2.0 - bb[1] + dy
    if shadow is not None:
        draw.text((round(tx + 1.5), round(ty + 1.5)), text, font=font, fill=shadow)
    draw.text((round(tx), round(ty)), text, font=font, fill=fill)


def paste_nearest_3x(dst: Image.Image, spr: Image.Image, x: int, y: int) -> None:
    up = spr.resize((spr.width * SCALE, spr.height * SCALE), Image.Resampling.NEAREST)
    dst.alpha_composite(up, (x, y))


def add_feathered_shadow(layer: Image.Image) -> Image.Image:
    """Bayangan lembut feathered di bawah elemen HUD agar terpisah tegas dari latar game."""
    alpha = layer.getchannel("A")
    shadow_alpha = alpha.point(lambda a: int(a * 0.68)).filter(ImageFilter.GaussianBlur(radius=4.5))
    shadow_img = Image.new("RGBA", layer.size, (SHADOW_COL[0], SHADOW_COL[1], SHADOW_COL[2], 0))
    shadow_img.putalpha(shadow_alpha)
    shifted = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    shifted.alpha_composite(shadow_img, (3, 4))
    return Image.alpha_composite(shifted, layer)


def render_grimoire_hd(
    assets: dict[str, object],
    fonts: dict[str, ImageFont.FreeTypeFont],
    dark_surfaces: bool,
) -> tuple[Image.Image, list[tuple[int, int, int, int]]]:
    layer = Image.new("RGBA", (W, H), (0, 0, 0, 0))
    portrait: Image.Image = assets["portrait"]  # type: ignore[assignment]
    icons: dict[str, Image.Image] = assets["icons"]  # type: ignore[assignment]
    bboxes_1x: list[tuple[int, int, int, int]] = []

    if dark_surfaces:
        card_rgb, card_edge = PLUM_DARK, PLUM_EDGE
        card_ring = VELLUM_CREAM
        card_txt = (246, 236, 214, 255)
        card_sh = (28, 21, 31, 255)
        plus_col = (176, 214, 120, 255)
        bar_track = (34, 26, 38)
        mp_rgb, mp_edge = VELLUM_MID, VELLUM_EDGE
        mp_txt, mp_sh = INK, None
        prompt_rgb, prompt_edge = PLUM_DARK, PLUM_EDGE
        prompt_txt, prompt_sh = (246, 236, 214, 255), (28, 21, 31, 255)
        key_rgb, key_edge = LAV_MID, LAV_EDGE
    else:
        card_rgb, card_edge = VELLUM_MID, VELLUM_EDGE
        card_ring = None
        card_txt = INK
        card_sh = None
        plus_col = (46, 82, 28, 255)
        bar_track = (58, 46, 64)
        mp_rgb, mp_edge = PLUM_DARK, PLUM_EDGE
        mp_txt, mp_sh = (246, 236, 214, 255), (28, 21, 31, 255)
        prompt_rgb, prompt_edge = VELLUM_MID, VELLUM_EDGE
        prompt_txt, prompt_sh = INK, None
        key_rgb, key_edge = (66, 56, 64), (46, 38, 45)

    # 1. Kartu Potret Arka (15..105, 15..105) + tab Dusty Lavender "LV 8"
    draw_ink_panel(layer, 15, 15, 90, 90, PLUM_MID, PLUM_EDGE, radius=12.0, ink_w=3.2, inner_ring_col=VELLUM_CREAM, seed=1)
    paste_nearest_3x(layer, portrait, 27, 29)
    draw_botanical_corner(layer, 5, 5, "tl", with_flower=True)
    bboxes_1x.append((3, 3, 35, 35))

    # Tab LV 8 bergaya tab "SKILLS"
    draw_ink_panel(layer, 15, 101, 90, 36, LAV_MID, LAV_EDGE, radius=9.0, ink_w=3.0, seed=2)
    bboxes_1x.append((5, 34, 35, 46))

    # 2. Kartu Status HP/Stamina/MP/EXP (108..384, 15..120 -> x_1x <= 128)
    draw_ink_panel(layer, 108, 15, 276, 105, card_rgb, card_edge, radius=12.0, ink_w=3.2, inner_ring_col=card_ring, seed=3)
    draw_mini_icon_hd(layer, "heart", 129, 36)
    draw_ink_bar(layer, 144, 26, 224, 20, 0.72, bar_track, BAR_HP[0], BAR_HP[1], ghost_ratio=0.85, ghost_col=BAR_HP[2], seed=11)

    draw_mini_icon_hd(layer, "leaf", 129, 60)
    draw_ink_bar(layer, 144, 52, 224, 15, 0.82, bar_track, BAR_STA[0], BAR_STA[1], seed=12)

    draw_mini_icon_hd(layer, "star", 129, 82)
    draw_ink_bar(layer, 144, 73, 224, 17, 0.68, bar_track, BAR_MP[0], BAR_MP[1], seed=13)

    draw_ink_bar(layer, 123, 98, 245, 11, 0.64, bar_track, BAR_EXP[0], BAR_EXP[1], seed=14)
    bboxes_1x.append((36, 5, 128, 40))

    # 3. Jam Twilight Plum + tombol Menu Dusty Lavender + pil buff Pressed Sage
    draw_ink_panel(layer, 108, 124, 186, 42, PLUM_MID, PLUM_EDGE, radius=10.0, ink_w=3.0, seed=4)
    paste_nearest_3x(layer, icons["sun"], 120, 134)
    bboxes_1x.append((36, 41, 98, 55))

    draw_ink_panel(layer, 300, 124, 48, 42, LAV_MID, LAV_EDGE, radius=10.0, ink_w=3.0, seed=5)
    # Ikon garis-tiga hand-inked yang serasi ketebalan garis UI Grimoire
    md_s = Image.new("RGBA", (48 * SS, 42 * SS), (0, 0, 0, 0))
    mdd = ImageDraw.Draw(md_s)
    for bar_y in (12, 20, 28):
        bx0, bx1, by0, by1 = 12 * SS, 36 * SS, bar_y * SS, (bar_y + 4) * SS
        mdd.rounded_rectangle((bx0 - SS, by0 - SS, bx1 + SS, by1 + SS), radius=2 * SS, fill=INK)
        mdd.rounded_rectangle((bx0, by0, bx1, by1), radius=1 * SS, fill=VELLUM_CREAM)
    layer.alpha_composite(md_s.resize((48, 42), Image.Resampling.LANCZOS), (300, 124))
    bboxes_1x.append((100, 41, 116, 55))

    draw_ink_panel(layer, 15, 170, 144, 38, SAGE_MID, SAGE_EDGE, radius=10.0, ink_w=3.0, seed=6)
    bboxes_1x.append((5, 57, 53, 70))

    # 4. Klaster kanan atas: Koin/Ramuan (y<=21 di 1x) + Pita Misi + AREA MAP Minimap
    draw_ink_panel(layer, 906, 15, 208, 46, card_rgb, card_edge, radius=10.0, ink_w=3.0, inner_ring_col=card_ring, seed=7)
    paste_nearest_3x(layer, icons["coin"], 921, 29)
    paste_nearest_3x(layer, icons["potion"], 1011, 29)
    bboxes_1x.append((302, 5, 371, 21))

    # Pita Misi Aktif (Twilight Plum + bintang 4-ujung)
    draw_ink_panel(layer, 1120, 15, 305, 46, PLUM_MID, PLUM_EDGE, radius=10.0, ink_w=3.0, inner_ring_col=VELLUM_CREAM if dark_surfaces else None, seed=8)
    paste_nearest_3x(layer, icons["scroll"], 1134, 26)
    # Panah wayfinder 7x7 pada 3x = 21x21 -> pakai draw_wayfinder_arrow ke temp buffer agar tetap 3x nearest!
    wf_1x = Image.new("RGBA", (7, 7), (0, 0, 0, 0))
    draw_wayfinder_arrow(wf_1x, 0, 0, INK, STAR_GOLD, STAR_HI)
    paste_nearest_3x(layer, wf_1x, 1164, 27)
    draw_star4_hd(layer, 1403, 38, r=8.0)
    bboxes_1x.append((373, 5, 475, 21))

    # Kartu Minimap AREA MAP (1192..1426, 70..274 -> jarak bersih dari pita misi y<=61)
    draw_ink_panel(layer, 1192, 70, 234, 204, card_rgb, card_edge, radius=13.0, ink_w=3.2, inner_ring_col=card_ring, seed=9)
    draw_title_flourish(layer, 1205, 83, flip_x=False, light_stem=dark_surfaces)
    draw_title_flourish(layer, 1385, 83, flip_x=True, light_stem=dark_surfaces)
    mm_1x = build_populated_minimap(assets["minimap"], INK)  # type: ignore[arg-type]
    mm_box = Image.new("RGBA", (212, 152), INK)
    paste_nearest_3x(mm_box, mm_1x, 4, 4)
    layer.alpha_composite(mm_box, (1203, 113))
    draw_botanical_corner(layer, 1392, 62, "tr", with_flower=True)
    draw_botanical_corner(layer, 1182, 240, "bl", with_flower=False)
    bboxes_1x.append((394, 21, 478, 94))

    # 5. Prompt [E] Bicara (keycap ala tombol R1 pada referensi)
    draw_ink_panel(layer, 616, 622, 208, 48, prompt_rgb, prompt_edge, radius=11.0, ink_w=3.0, inner_ring_col=card_ring, seed=10)
    draw_ink_panel(layer, 628, 631, 48, 30, key_rgb, key_edge, radius=7.0, ink_w=2.4, seed=15)
    bboxes_1x.append((205, 207, 275, 224))

    # 6. SpellBar Dock ala deretan SKILLS referensi (x=496..944, y=678..796)
    draw_ink_panel(layer, 496, 678, 448, 118, card_rgb, card_edge, radius=14.0, ink_w=3.2, inner_ring_col=card_ring, seed=16)
    skills = [("fire", "3"), ("venom", "4"), ("nova", "6"), ("heal", "8"), ("holy", "10")]
    tile_w, tile_h = 74, 68
    mp_positions: list[tuple[tuple[int, int, int, int], str]] = []
    for idx, (sk, cost) in enumerate(skills):
        sx = 516 + idx * 84
        is_act = idx == 0
        sy = 688 if is_act else 691
        if is_act:
            draw_double_ink_skill_tile(layer, sx, sy, tile_w, tile_h, MOSS_MID, MOSS_EDGE, VELLUM_CREAM, seed=30 + idx)
        else:
            draw_double_ink_skill_tile(layer, sx, sy, tile_w, tile_h, PLUM_MID, PLUM_EDGE, VELLUM_CREAM, seed=30 + idx)
        paste_nearest_3x(layer, icons[sk], sx + (tile_w - 36) // 2, sy + (tile_h - 36) // 2)

        # Pil MP sejajar rata di y=757 agar baris bawah rapi meski ubin aktif terangkat 3 px
        mp_box = (sx + 11, 757, tile_w - 22, 28)
        draw_ink_panel(layer, mp_box[0], mp_box[1], mp_box[2], mp_box[3], mp_rgb, mp_edge, radius=8.0, ink_w=2.4, seed=40 + idx)
        mp_positions.append(((mp_box[0], mp_box[1], mp_box[0] + mp_box[2], mp_box[1] + mp_box[3]), cost))

        if is_act:
            draw_cursor_pointer(layer, sx - 10, sy + 24)
            draw_star4_hd(layer, sx + tile_w - 5, sy + 5, r=7.5)
    draw_botanical_corner(layer, 486, 762, "bl", with_flower=False)
    draw_botanical_corner(layer, 910, 668, "tr", with_flower=True)
    bboxes_1x.append((162, 223, 318, 267))

    # 7. Render seluruh tipografi PT Serif di lapisan teks tajam 1440x810
    tdraw = ImageDraw.Draw(layer)
    draw_text_centered(tdraw, (15, 101, 105, 137), "LV 8", fonts["head_b"], INK)
    draw_text_centered(tdraw, (152, 124, 294, 166), "H1 09:15", fonts["body_b"], (246, 236, 214, 255), shadow=(28, 21, 31, 255))
    draw_text_centered(tdraw, (15, 170, 159, 208), "* Sup 2:45", fonts["small_b"], INK)

    # Koin + Ramuan + Divider tipis
    draw_text_centered(tdraw, (944, 15, 996, 61), "43", fonts["body_b"], card_txt, shadow=card_sh)
    tdraw.line([(1000, 26), (1000, 50)], fill=INK if not dark_surfaces else LAV_MID, width=2)
    draw_text_centered(tdraw, (1034, 15, 1062, 61), "3", fonts["body_b"], card_txt, shadow=card_sh)
    draw_text_centered(tdraw, (1062, 15, 1106, 61), "+2", fonts["body_b"], plus_col, shadow=card_sh)

    # Misi Aktif (utuh tanpa terpotong!)
    draw_text_centered(tdraw, (1192, 15, 1388, 61), "BD · Misi Aktif", fonts["body_b"], (246, 236, 214, 255), shadow=(28, 21, 31, 255))

    # Header AREA MAP "DESA LUMINA"
    draw_text_centered(tdraw, (1232, 74, 1386, 109), "DESA LUMINA", fonts["small_b"], card_txt, shadow=card_sh)

    # Prompt [E] Bicara
    draw_text_centered(tdraw, (628, 631, 676, 661), "E", fonts["small_b"], VELLUM_CREAM)
    draw_text_centered(tdraw, (682, 622, 814, 670), "Bicara", fonts["head_b"], prompt_txt, shadow=prompt_sh)

    # Biaya MP
    for mbox, cost in mp_positions:
        draw_text_centered(tdraw, mbox, cost, fonts["mp_b"], mp_txt, shadow=mp_sh)

    return layer, bboxes_1x


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    assets = load_assets()
    fonts = load_serif_fonts()
    backdrop_1x: Image.Image = assets["backdrop"]  # type: ignore[assignment]
    backdrop_hd = backdrop_1x.resize((W, H), Image.Resampling.NEAREST)

    specs: list[tuple[str, str, Callable[[dict[str, object]], tuple[Image.Image, list[tuple[int, int, int, int]]]]]] = [
        ("Varian 1 (Grimoire Vellum & Plum HD)", "hud_grimoire_v1_vellum.png", lambda a: render_grimoire_hd(a, fonts, dark_surfaces=False)),
        ("Varian 2 (Grimoire Twilight Plum HD)", "hud_grimoire_v2_twilight.png", lambda a: render_grimoire_hd(a, fonts, dark_surfaces=True)),
    ]
    for label, fname, fn in specs:
        hud_layer, bboxes_1x = fn(assets)
        hud_with_shadow = add_feathered_shadow(hud_layer)
        verify_hud_layer(label, hud_with_shadow, bboxes_1x)
        # Cek ekstra safe zone dalam resolusi HD juga
        for b1 in bboxes_1x:
            for zname, zrect in SAFE_EXCLUSIONS:
                assert not rects_overlap(b1, zrect), f"Overlap {b1} vs {zname}{zrect}"
        composed = Image.alpha_composite(backdrop_hd, hud_with_shadow)
        out_path = OUT_DIR / fname
        composed.save(out_path)
        print(f"  saved -> {out_path} ({composed.size[0]}x{composed.size[1]})")


if __name__ == "__main__":
    main()

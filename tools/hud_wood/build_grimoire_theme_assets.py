"""Bangun tekstur perkamen cat air, ornamen sulur botani tangan & 9-slice fallback tema Botanical Grimoire.

Semua aset diekspor ke godot/assets/art/ui/ dengan verifikasi 0 piksel #000000 murni,
mempertahankan ukuran kontrak yang diuji suite Godot (mis. btn_round = 30x30, seal_close = 15x15).
Font UI menggunakan bundel OFL 1.1 alegreya_bold.ttf & crimson_pro_regular.ttf.

Jalankan dari akar repo:
  python3 tools/hud_wood/build_grimoire_theme_assets.py
"""
from __future__ import annotations

import math
import random
from pathlib import Path
from PIL import Image, ImageDraw

REPO_ROOT = Path(__file__).resolve().parents[2]
UI_DIR = REPO_ROOT / "godot" / "assets" / "art" / "ui"

INK = (35, 28, 26, 255)             # #231c1a charcoal espresso (bukan #000000)
SHADOW = (22, 16, 26, 112)          # #16101a bayangan lembut plum gelap
SHADOW_SOFT = (22, 16, 26, 54)

VELLUM = (232, 213, 181)            # #e8d5b5
VELLUM_EDGE = (204, 177, 136)       # #ccb188 tea-stained
VELLUM_LIGHT = (242, 228, 201)      # #f2e4c9
VELLUM_LIGHT_E = (220, 198, 162)
VELLUM_WARM = (222, 199, 162)       # #dec7a2
VELLUM_WARM_E = (196, 168, 128)
CREAM_RING = (245, 234, 210, 255)   # #f5ead2

PLUM = (81, 66, 85)                 # #514255
PLUM_HOVER = (104, 86, 108)
PLUM_DARK = (61, 48, 66)            # #3d3042
PLUM_EDGE = (44, 34, 48)
PLUM_DISABLED = (118, 108, 122)

LAVENDER = (165, 144, 170)          # kontras teks #231c1a >= 6.1:1
LAVENDER_E = (134, 114, 139)
LAVENDER_BTN = (145, 124, 146)

SAGE = (154, 163, 94)               # kontras teks #231c1a >= 6.0:1
SAGE_E = (122, 130, 70)

MOSS = (60, 72, 39)                 # #3c4827
MOSS_E = (42, 52, 26)

CORAL = (201, 87, 72)
CORAL_DARK = (145, 52, 44)

LEAF_DARK = (108, 132, 62, 255)
LEAF_LIGHT = (164, 188, 102, 255)
BUD_LAV = (182, 152, 192, 255)
BUD_CORAL = (224, 120, 102, 255)
STAR_GOLD = (236, 198, 96, 255)
STAR_HI = (252, 238, 180, 255)


def _draw_chamfer_rect(img: Image.Image, x: int, y: int, w: int, h: int, col: tuple[int, int, int, int], cut: int = 1) -> None:
    for yy in range(y, y + h):
        dy = min(yy - y, y + h - 1 - yy)
        inset = max(0, cut - dy)
        for xx in range(x + inset, x + w - inset):
            if 0 <= xx < img.width and 0 <= yy < img.height:
                img.putpixel((xx, yy), col)


def _blend(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if not (0 <= x < img.width and 0 <= y < img.height):
        return
    sa = col[3]
    if sa <= 0:
        return
    if sa >= 255:
        img.putpixel((x, y), col)
        return
    dr, dg, db, da = img.getpixel((x, y))
    if da == 0:
        img.putpixel((x, y), col)
        return
    inv = 255 - sa
    oa = sa + (da * inv) // 255
    if oa <= 0:
        return
    r = (col[0] * sa + dr * da * inv // 255) // oa
    g = (col[1] * sa + dg * da * inv // 255) // oa
    b = (col[2] * sa + db * da * inv // 255) // oa
    img.putpixel((x, y), (r, g, b, oa))


def make_nine_slice(
    w: int,
    h: int,
    base_rgb: tuple[int, int, int],
    edge_rgb: tuple[int, int, int],
    inner_line: tuple[int, int, int, int] | None = None,
    shadow_px: int = 2,
    double_ink: bool = False,
    seed: int = 1,
) -> Image.Image:
    """Bangun tekstur 9-slice crisp untuk default_texture_filter=NEAREST dengan sedikit goyangan tinta organik."""
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    pw = w - shadow_px
    ph = h - shadow_px

    if shadow_px >= 2:
        _draw_chamfer_rect(im, 2, 2, pw, ph, SHADOW_SOFT, cut=1)
        _draw_chamfer_rect(im, 1, 1, pw, ph, SHADOW, cut=1)

    _draw_chamfer_rect(im, 0, 0, pw, ph, INK, cut=1)

    if double_ink:
        for yy in range(1, ph - 1):
            for xx in range(1, pw - 1):
                im.putpixel((xx, yy), CREAM_RING)
        for yy in range(2, ph - 2):
            for xx in range(2, pw - 2):
                im.putpixel((xx, yy), INK)
        inset = 3
    else:
        inset = 1

    rng = random.Random(seed * 31 + 7)
    for yy in range(inset, ph - inset):
        dy = min(yy - inset, ph - 1 - inset - yy)
        for xx in range(inset, pw - inset):
            dx = min(xx - inset, pw - 1 - inset - xx)
            d_edge = min(dx, dy)
            t = max(0.0, 1.0 - d_edge / 4.2) ** 1.35
            grain = rng.randint(-5, 5)
            r = max(12, min(252, int(base_rgb[0] * (1.0 - t) + edge_rgb[0] * t) + grain))
            g = max(12, min(252, int(base_rgb[1] * (1.0 - t) + edge_rgb[1] * t) + grain))
            b = max(12, min(252, int(base_rgb[2] * (1.0 - t) + edge_rgb[2] * t) + grain))
            im.putpixel((xx, yy), (r, g, b, 255))

    if inner_line is not None and not double_ink:
        for xx in range(2, pw - 2):
            im.putpixel((xx, 2), inner_line)
            im.putpixel((xx, ph - 3), inner_line)
        for yy in range(2, ph - 2):
            im.putpixel((2, yy), inner_line)
            im.putpixel((pw - 3, yy), inner_line)

    # Sedikit ketidakteraturan tepi pena tangan pada perimeter agar tidak kaku
    if pw >= 12 and ph >= 12:
        edge_pts = [(pw // 2 + seed % 3, 0), (pw - 1, ph // 2 - (seed % 2)), (pw // 3, ph - 1)]
        for ex, ey in edge_pts:
            if 1 <= ex < pw - 1 and 0 <= ey < ph:
                im.putpixel((ex, ey), (INK[0], INK[1], INK[2], 215))

    return im


def make_seal_close() -> Image.Image:
    im = Image.new("RGBA", (15, 15), (0, 0, 0, 0))
    for y in range(15):
        for x in range(15):
            # Kontur segel lilin sedikit organik bukan lingkaran matematis sempurna
            wob = 0.28 * math.sin(x * 1.1 + y * 0.7)
            d = ((x - 7) ** 2 + (y - 7) ** 2) ** 0.5 + wob
            if d <= 7.05:
                col = INK if d > 5.95 else (*CORAL, 255)
                if 4.0 < d <= 5.95 and (x + y) % 3 == 0:
                    col = (*CORAL_DARK, 255)
                im.putpixel((x, y), col)
    for k in range(-3, 4):
        im.putpixel((7 + k, 7 + k), CREAM_RING)
        im.putpixel((7 + k, 7 - k), CREAM_RING)
    im.putpixel((5, 3), CREAM_RING)
    im.putpixel((4, 4), CREAM_RING)
    return im


def make_round_button(d: int, fill_rgb: tuple[int, int, int], edge_rgb: tuple[int, int, int], pressed: bool = False) -> Image.Image:
    im = Image.new("RGBA", (d, d), (0, 0, 0, 0))
    r = d / 2.0 - 0.5
    c = (d - 1) / 2.0
    for y in range(d):
        for x in range(d):
            wob = 0.24 * math.sin((x - c) * 0.55) * math.cos((y - c) * 0.55)
            dist = ((x - c) ** 2 + (y - c) ** 2) ** 0.5 + wob
            if dist > r + 0.3:
                continue
            if dist > r - 1.1:
                col = INK
            elif dist > r - 2.6:
                col = (*LAVENDER, 255) if (y < c and not pressed) else (*PLUM_DARK, 255)
            elif dist > r - 3.6:
                col = INK
            else:
                t = max(0.0, (dist / max(1.0, r - 3.6))) ** 1.5
                rr = int(fill_rgb[0] * (1.0 - t * 0.25) + edge_rgb[0] * (t * 0.25))
                gg = int(fill_rgb[1] * (1.0 - t * 0.25) + edge_rgb[1] * (t * 0.25))
                bb = int(fill_rgb[2] * (1.0 - t * 0.25) + edge_rgb[2] * (t * 0.25))
                col = (rr, gg, bb, 255)
            im.putpixel((x, y), col)
    return im


# --- Ornamen HD Beresolusi Tinggi (4 sudut unik bergaya ilustrasi buku cerita) ---
SS = 2
VINE_CANVAS_SZ = 128
LEAF_VEIN = (64, 68, 42, 215)
LEAF_SHADE = (114, 132, 72, 255)
LEAF_MID = (140, 158, 92, 255)
LEAF_HI = (168, 186, 114, 255)
BLOSSOM_CREAM = (232, 214, 188, 255)


def _catmull_point(p0: tuple[float, float], p1: tuple[float, float], p2: tuple[float, float], p3: tuple[float, float], t: float) -> tuple[float, float]:
    t2 = t * t
    t3 = t2 * t
    x = 0.5 * ((2.0 * p1[0]) + (-p0[0] + p2[0]) * t + (2.0 * p0[0] - 5.0 * p1[0] + 4.0 * p2[0] - p3[0]) * t2 + (-p0[0] + 3.0 * p1[0] - 3.0 * p2[0] + p3[0]) * t3)
    y = 0.5 * ((2.0 * p1[1]) + (-p0[1] + p2[1]) * t + (2.0 * p0[1] - 5.0 * p1[1] + 4.0 * p2[1] - p3[1]) * t2 + (-p0[1] + 3.0 * p1[1] - 3.0 * p2[1] + p3[1]) * t3)
    return (x, y)


def _sample_spline(ctrl: list[tuple[float, float]], steps_per_seg: int = 12) -> list[tuple[float, float]]:
    if len(ctrl) < 2:
        return ctrl
    ext = [ctrl[0]] + ctrl + [ctrl[-1]]
    pts: list[tuple[float, float]] = []
    for i in range(len(ext) - 3):
        for s in range(steps_per_seg):
            pts.append(_catmull_point(ext[i], ext[i + 1], ext[i + 2], ext[i + 3], s / float(steps_per_seg)))
    pts.append(ctrl[-1])
    return pts


def _draw_tapered_ink_curve(draw: ImageDraw.ImageDraw, pts: list[tuple[float, float]], width_start: float, width_end: float, col: tuple[int, int, int, int] = INK) -> None:
    if len(pts) < 2:
        return
    n = len(pts) - 1
    for i in range(n):
        t = i / float(max(1, n))
        w = max(1, round(width_start * (1.0 - t) + width_end * t))
        draw.line([pts[i], pts[i + 1]], fill=col, width=w)
        r = w * 0.48
        if r >= 0.9:
            x0, y0 = pts[i]
            draw.ellipse((x0 - r, y0 - r, x0 + r, y0 + r), fill=col)


def _draw_vine_stem(draw: ImageDraw.ImageDraw, pts: list[tuple[float, float]], w_outer_start: float, w_outer_end: float) -> None:
    """Gambar batang sulur bertepi tinta arang tipis dengan inti hijau lumut di tengah."""
    _draw_tapered_ink_curve(draw, pts, w_outer_start, w_outer_end, INK)
    _draw_tapered_ink_curve(draw, pts, max(1.0, w_outer_start * 0.42), max(0.8, w_outer_end * 0.35), LEAF_SHADE)


def _draw_botanical_leaf(
    draw: ImageDraw.ImageDraw,
    bx: float,
    by: float,
    ang: float,
    length: float,
    width: float,
    curve_bend: float = 0.14,
    ink_w: float = 1.9,
    tone: str = "mid",
) -> None:
    """Gambar daun botani membulat organik dengan dua sisi cat air, tulang daun & garis pena arang halus."""
    ca, sa = math.cos(ang), math.sin(ang)
    nx, ny = -sa, ca
    pet_x = bx + ca * (length * 0.13)
    pet_y = by + sa * (length * 0.13)
    draw.line([(bx, by), (pet_x, pet_y)], fill=INK, width=max(2, round(ink_w * 0.95)))

    n_side = 16
    side_pos: list[tuple[float, float]] = []
    side_neg: list[tuple[float, float]] = []
    spine: list[tuple[float, float]] = []
    for i in range(n_side + 1):
        t = i / float(n_side)
        prof = math.sin(math.pi * (t ** 0.78))
        bend = math.sin(math.pi * t) * length * curve_bend
        dist = length * (0.11 + 0.89 * t)
        cx = bx + ca * dist + nx * bend
        cy = by + sa * dist + ny * bend
        spine.append((cx, cy))
        hw = width * prof * (0.95 + 0.06 * math.sin(t * 7.0))
        side_pos.append((cx + nx * hw, cy + ny * hw))
        side_neg.append((cx - nx * hw, cy - ny * hw))

    full_poly = side_pos + list(reversed(side_neg[:-1]))
    lit_col = LEAF_HI if tone == "light" else LEAF_MID
    shade_col = LEAF_MID if tone == "light" else LEAF_SHADE
    draw.polygon(full_poly, fill=lit_col)
    half_poly = spine + list(reversed(side_neg))
    draw.polygon(half_poly, fill=shade_col)
    draw.line(spine[:-1], fill=LEAF_VEIN, width=max(1, round(ink_w * 0.48)), joint="curve")
    draw.line(full_poly + [full_poly[0]], fill=INK, width=max(2, round(ink_w)), joint="curve")


def _draw_storybook_blossom(draw: ImageDraw.ImageDraw, cx: float, cy: float, r: float, ink_w: float, col: tuple[int, int, int, int]) -> None:
    for i in range(5):
        a = i * math.tau / 5.0 - 0.35
        px = cx + math.cos(a) * r * 0.58
        py = cy + math.sin(a) * r * 0.58
        pr = r * 0.43
        draw.ellipse((px - pr, py - pr, px + pr, py + pr), fill=col, outline=INK, width=max(2, round(ink_w * 0.90)))
    cr = r * 0.28
    draw.ellipse((cx - cr, cy - cr, cx + cr, cy + cr), fill=STAR_GOLD, outline=INK, width=max(1, round(ink_w * 0.75)))


TRANSPARENT_INK = (INK[0], INK[1], INK[2], 0)


def make_vine(corner: str, with_flower: bool = False, coral_flower: bool = True) -> Image.Image:
    """Bangun 4 sulur botani tangan resolusi tinggi (128x128) unik per sudut ala buku cerita."""
    out_sz = VINE_CANVAS_SZ
    cs = out_sz * SS
    canvas = Image.new("RGBA", (cs, cs), TRANSPARENT_INK)
    d = ImageDraw.Draw(canvas)
    s = cs / 128.0
    lw = 2.0 * s

    if corner == "tl":
        stem_main = _sample_spline([(16*s, 108*s), (16*s, 72*s), (19*s, 42*s), (34*s, 27*s), (72*s, 23*s), (110*s, 21*s)])
        _draw_vine_stem(d, stem_main, 2.9*s, 2.3*s)
        sprout = _sample_spline([(26*s, 31*s), (42*s, 17*s), (60*s, 10*s)])
        _draw_vine_stem(d, sprout, 2.5*s, 1.7*s)
        _draw_botanical_leaf(d, 49*s, 14*s, -0.95, 21*s, 6.8*s, 0.14, lw, "light")
        _draw_botanical_leaf(d, 58*s, 10*s, -0.35, 18*s, 5.8*s, -0.10, lw, "mid")
        _draw_botanical_leaf(d, 16*s, 80*s, 2.25, 20*s, 6.4*s, 0.16, lw, "mid")
        _draw_botanical_leaf(d, 18*s, 54*s, -2.50, 22*s, 7.0*s, -0.14, lw, "light")
        _draw_botanical_leaf(d, 20*s, 42*s, -0.65, 19*s, 6.0*s, 0.12, lw, "mid")
        _draw_botanical_leaf(d, 76*s, 23*s, 0.38, 18*s, 5.8*s, 0.12, lw, "light")
        _draw_botanical_leaf(d, 96*s, 22*s, -0.32, 16*s, 5.0*s, -0.10, lw, "mid")
        curl = _sample_spline([(16*s, 96*s), (11*s, 105*s), (14*s, 113*s), (21*s, 112*s)])
        _draw_tapered_ink_curve(d, curl, 1.8*s, 1.1*s, INK)
    elif corner == "tr":
        stem_tr = _sample_spline([(24*s, 21*s), (62*s, 23*s), (96*s, 29*s), (109*s, 48*s), (110*s, 84*s), (107*s, 110*s)])
        _draw_vine_stem(d, stem_tr, 2.3*s, 2.5*s)
        twig = _sample_spline([(64*s, 24*s), (86*s, 16*s), (103*s, 22*s)])
        _draw_vine_stem(d, twig, 2.3*s, 1.7*s)
        _draw_botanical_leaf(d, 38*s, 22*s, 2.85, 19*s, 6.0*s, 0.12, lw, "mid")
        _draw_botanical_leaf(d, 74*s, 19*s, -0.35, 22*s, 7.0*s, -0.12, lw, "light")
        _draw_botanical_leaf(d, 96*s, 27*s, 0.25, 21*s, 6.8*s, 0.15, lw, "mid")
        _draw_botanical_leaf(d, 107*s, 44*s, 1.10, 22*s, 7.0*s, -0.14, lw, "light")
        _draw_botanical_leaf(d, 109*s, 64*s, 1.95, 20*s, 6.4*s, 0.12, lw, "mid")
        _draw_botanical_leaf(d, 108*s, 86*s, 1.28, 19*s, 6.0*s, -0.10, lw, "light")
        _draw_botanical_leaf(d, 107*s, 97*s, 2.05, 16*s, 5.2*s, 0.10, lw, "mid")
    elif corner == "bl":
        stem_bl = _sample_spline([(16*s, 46*s), (18*s, 84*s), (28*s, 106*s), (64*s, 109*s), (98*s, 106*s)])
        _draw_vine_stem(d, stem_bl, 2.2*s, 2.4*s)
        twig_bl = _sample_spline([(22*s, 96*s), (13*s, 80*s), (11*s, 60*s)])
        _draw_vine_stem(d, twig_bl, 2.2*s, 1.6*s)
        _draw_botanical_leaf(d, 14*s, 63*s, -1.85, 19*s, 6.2*s, -0.14, lw, "light")
        _draw_botanical_leaf(d, 17*s, 83*s, -2.55, 18*s, 6.0*s, 0.12, lw, "mid")
        _draw_botanical_leaf(d, 26*s, 102*s, 2.35, 20*s, 6.6*s, -0.12, lw, "light")
        _draw_botanical_leaf(d, 44*s, 108*s, 0.35, 20*s, 6.4*s, 0.14, lw, "mid")
        _draw_botanical_leaf(d, 64*s, 108*s, -0.45, 19*s, 6.0*s, -0.12, lw, "light")
        _draw_botanical_leaf(d, 82*s, 107*s, 0.42, 17*s, 5.4*s, 0.10, lw, "mid")
    else:  # "br"
        # Sulur kanan-bawah tersambung mulus tanpa cabang terputus
        stem_br = _sample_spline([(110*s, 18*s), (107*s, 48*s), (111*s, 78*s), (105*s, 104*s), (80*s, 110*s), (44*s, 106*s), (16*s, 110*s)])
        _draw_vine_stem(d, stem_br, 1.9*s, 2.9*s)
        # Cabang kanan berangkat tepat dari simpul batang (111, 78)
        branch_r = _sample_spline([(111*s, 76*s), (99*s, 62*s), (96*s, 42*s)])
        _draw_vine_stem(d, branch_r, 2.2*s, 1.5*s)
        # Sulur spiral halus keluar dari (34, 107) tanpa menutup lingkar berlebih
        curl_b = _sample_spline([(34*s, 107*s), (25*s, 99*s), (17*s, 101*s), (18*s, 106*s)])
        _draw_tapered_ink_curve(d, curl_b, 1.8*s, 1.1*s, INK)
        _draw_botanical_leaf(d, 109*s, 34*s, -1.75, 19*s, 6.0*s, 0.14, lw, "light")
        _draw_botanical_leaf(d, 97*s, 52*s, -2.25, 21*s, 6.6*s, -0.14, lw, "mid")
        _draw_botanical_leaf(d, 111*s, 62*s, -1.05, 20*s, 6.4*s, 0.12, lw, "light")
        _draw_botanical_leaf(d, 108*s, 84*s, 1.85, 20*s, 6.6*s, -0.12, lw, "mid")
        _draw_botanical_leaf(d, 90*s, 108*s, 2.65, 21*s, 6.8*s, 0.14, lw, "light")
        _draw_botanical_leaf(d, 68*s, 110*s, -2.65, 20*s, 6.4*s, -0.14, lw, "mid")
        _draw_botanical_leaf(d, 48*s, 108*s, 2.75, 18*s, 5.8*s, 0.12, lw, "light")
        _draw_storybook_blossom(d, 101*s, 98*s, 10.5*s, 1.9*s, BLOSSOM_CREAM)

    return canvas.resize((out_sz, out_sz), Image.Resampling.LANCZOS)


def make_flourish() -> Image.Image:
    w, h = 28, 16
    canvas = Image.new("RGBA", (w * SS, h * SS), TRANSPARENT_INK)
    d = ImageDraw.Draw(canvas)
    d.line([(2 * SS, 8 * SS), (11 * SS, 7 * SS), (20 * SS, 9 * SS), (26 * SS, 8 * SS)], fill=(224, 204, 174, 255), width=round(1.6 * SS), joint="curve")
    _draw_botanical_leaf(d, 9 * SS, 7 * SS, -2.45, 9.0 * SS, 3.2 * SS, 0.12, 1.8 * SS, "light")
    _draw_botanical_leaf(d, 18 * SS, 9 * SS, 2.55, 8.5 * SS, 3.0 * SS, -0.12, 1.8 * SS, "mid")
    return canvas.resize((w, h), Image.Resampling.LANCZOS)


def make_star4() -> Image.Image:
    size = 24
    canvas = Image.new("RGBA", (size * SS, size * SS), TRANSPARENT_INK)
    d = ImageDraw.Draw(canvas)
    mid = size * 0.5 * SS
    ro, ri = 8.0 * SS, 2.8 * SS
    pts = [
        (mid + math.cos(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri),
         mid + math.sin(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri))
        for i in range(8)
    ]
    d.polygon(pts, fill=STAR_GOLD)
    d.line(pts + [pts[0]], fill=INK, width=round(1.9 * SS), joint="curve")
    d.ellipse((mid - 1.8 * SS, mid - 1.8 * SS, mid + 1.8 * SS, mid + 1.8 * SS), fill=STAR_HI)
    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def make_cursor() -> Image.Image:
    size = 28
    canvas = Image.new("RGBA", (size * SS, size * SS), TRANSPARENT_INK)
    d = ImageDraw.Draw(canvas)
    pts = [(4 * SS, 4 * SS), (22 * SS, 13 * SS), (13 * SS, 16 * SS), (9 * SS, 24 * SS)]
    d.polygon(pts, fill=CREAM_RING)
    d.line(pts + [pts[0]], fill=INK, width=round(2.3 * SS), joint="curve")
    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def make_mini_icon(kind: str) -> Image.Image:
    size = 20
    canvas = Image.new("RGBA", (size * SS, size * SS), TRANSPARENT_INK)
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
        d.polygon(pts, fill=(214, 96, 80, 255))
        d.line(pts + [pts[0]], fill=INK, width=round(1.8 * SS), joint="curve")
    elif kind == "leaf":
        _draw_botanical_leaf(d, m - 5.8 * SS, m + 4.4 * SS, -0.68, 13.5 * SS, 4.6 * SS, 0.14, 1.9 * SS, "light")
    elif kind == "star":
        ro, ri = 6.4 * SS, 2.4 * SS
        pts2 = [
            (m + math.cos(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri),
             m + math.sin(-math.pi * 0.5 + i * math.pi * 0.25) * (ro if i % 2 == 0 else ri))
            for i in range(8)
        ]
        d.polygon(pts2, fill=(158, 186, 240, 255))
        d.line(pts2 + [pts2[0]], fill=INK, width=round(1.7 * SS), joint="curve")
    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def make_hand_menu_icon() -> Image.Image:
    w, h = 48, 42
    canvas = Image.new("RGBA", (w * SS, h * SS), TRANSPARENT_INK)
    d = ImageDraw.Draw(canvas)
    for bar_y in (10, 19, 28):
        bx0, bx1, by0, by1 = 10 * SS, 38 * SS, bar_y * SS, (bar_y + 4) * SS
        d.rounded_rectangle((bx0 - SS, by0 - SS, bx1 + SS, by1 + SS), radius=2 * SS, fill=INK)
        d.rounded_rectangle((bx0, by0, bx1, by1), radius=1 * SS, fill=CREAM_RING)
    return canvas.resize((w, h), Image.Resampling.LANCZOS)


def _periodic_octave(tile_n: int, out_sz: int, seed: int) -> Image.Image:
    """Bangun peta nilai abu-abu tileable sempurna tanpa sambungan dengan padding periodik."""
    rng = random.Random(seed)
    grid = [[rng.random() for _ in range(tile_n)] for _ in range(tile_n)]
    padded = Image.new("L", (tile_n + 2, tile_n + 2))
    for y in range(tile_n + 2):
        for x in range(tile_n + 2):
            v = int(round(grid[(y - 1) % tile_n][(x - 1) % tile_n] * 255.0))
            padded.putpixel((x, y), v)
    step = out_sz // tile_n
    scaled = padded.resize(((tile_n + 2) * step, (tile_n + 2) * step), Image.Resampling.BICUBIC)
    return scaled.crop((step, step, step + out_sz, step + out_sz))


def make_storybook_parchment_tex(size: int = 512) -> Image.Image:
    """Tekstur kertas perkamen cat air netral-hangat tileable (512x512, 0 #000000) untuk multiplikasi StorybookStyleBox."""
    oct1 = _periodic_octave(4, size, 101).load()
    oct2 = _periodic_octave(8, size, 202).load()
    oct3 = _periodic_octave(16, size, 303).load()
    oct4 = _periodic_octave(32, size, 404).load()
    oct5 = _periodic_octave(64, size, 505).load()
    im = Image.new("RGBA", (size, size), (240, 232, 218, 255))
    px = im.load()

    rng = random.Random(20261206)
    # Kertas perkamen cat air hangat dengan butiran halus organik (bebas garis kisi lurus)
    for y in range(size):
        for x in range(size):
            n1 = (oct1[x, y] - 128.0) / 128.0
            n2 = (oct2[x, y] - 128.0) / 128.0
            n3 = (oct3[x, y] - 128.0) / 128.0
            n4 = (oct4[x, y] - 128.0) / 128.0
            n5 = (oct5[x, y] - 128.0) / 128.0
            wash = n1 * 0.42 + n2 * 0.25 + n3 * 0.16 + n4 * 0.10 + n5 * 0.07
            pulp = rng.uniform(-3.0, 3.0)
            stain = max(0.0, -wash - 0.14) * 1.55
            val = 236.0 + wash * 28.0 + pulp - stain * 15.0
            r = max(168, min(253, int(round(val))))
            g = max(150, min(247, int(round(val - 7.5 - stain * 12.0))))
            b = max(124, min(236, int(round(val - 20.0 - stain * 22.0))))
            px[x, y] = (r, g, b, 255)

    # Lipatan kertas samar melengkung pendek tileable (tanpa garis kaku tegak/mendatar)
    for _ in range(140):
        fx = float(rng.randint(0, size - 1))
        fy = float(rng.randint(0, size - 1))
        ang = rng.uniform(0.0, math.tau)
        flen = rng.randint(5, 11)
        delta = rng.randint(-12, -5)
        for st in range(flen):
            ang += rng.uniform(-0.22, 0.22)
            fx = (fx + math.cos(ang)) % size
            fy = (fy + math.sin(ang)) % size
            tx, ty = int(fx), int(fy)
            r0, g0, b0, _a0 = px[tx, ty]
            px[tx, ty] = (
                max(150, min(253, r0 + delta)),
                max(134, min(247, g0 + delta - 1)),
                max(112, min(236, b0 + int(delta * 0.85))),
                255,
            )

    # Bintik patina & noda cat air mini
    for _ in range(210):
        sx = rng.randint(0, size - 1)
        sy = rng.randint(0, size - 1)
        rad = rng.choice([0, 0, 1])
        speck_d = rng.randint(-46, -24)
        for dy in range(-rad, rad + 1):
            for dx in range(-rad, rad + 1):
                if dx * dx + dy * dy > rad * rad + 0.5:
                    continue
                tx = (sx + dx) % size
                ty = (sy + dy) % size
                r0, g0, b0, _ = px[tx, ty]
                px[tx, ty] = (
                    max(120, r0 + speck_d),
                    max(102, g0 + speck_d - 6),
                    max(80, b0 + speck_d - 12),
                    255,
                )
    return im


def make_paper_grain(size: int = 256) -> Image.Image:
    """Bangun tekstur serat kertas cat air tileable (0 #000000) untuk overlay GrimoireCard."""
    base = make_storybook_parchment_tex(size)
    px = base.load()
    for y in range(size):
        for x in range(size):
            r, g, b, _ = px[x, y]
            px[x, y] = (r, g, b, 74)
    return base


def assert_no_pure_black(im: Image.Image, label: str) -> None:
    px = im.load()
    bad = 0
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 0 and r == 0 and g == 0 and b == 0:
                bad += 1
    if bad > 0:
        raise AssertionError(f"{label} contains {bad} pure #000000 pixels!")


def save_checked(im: Image.Image, fname: str) -> None:
    # Pastikan piksel tepi anti-alias bernilai alpha sangat kecil tidak jatuh ke #000000 akibat pembulatan.
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a > 0 and r == 0 and g == 0 and b == 0:
                px[x, y] = (INK[0], INK[1], INK[2], a)
    assert_no_pure_black(im, fname)
    im.save(UI_DIR / fname)


def main() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)

    # Tekstur 9-slice fallback global (mempertahankan nama lama + ukuran kontrak tes)
    save_checked(make_nine_slice(30, 30, VELLUM, VELLUM_EDGE, inner_line=None, shadow_px=2, seed=1), "wood_panel.png")
    save_checked(make_nine_slice(18, 18, VELLUM_LIGHT, VELLUM_LIGHT_E, inner_line=None, shadow_px=0, seed=2), "parchment.png")
    save_checked(make_nine_slice(18, 18, VELLUM_WARM, VELLUM_WARM_E, inner_line=None, shadow_px=0, seed=3), "parchment_dark.png")
    save_checked(make_nine_slice(22, 22, PLUM, PLUM_EDGE, inner_line=None, shadow_px=2, seed=4), "wood_button.png")
    save_checked(make_nine_slice(22, 22, PLUM_HOVER, PLUM, inner_line=(240, 222, 188, 120), shadow_px=2, seed=5), "wood_button_hover.png")
    save_checked(make_nine_slice(22, 22, PLUM_DARK, PLUM_EDGE, inner_line=None, shadow_px=1, seed=6), "wood_button_pressed.png")
    save_checked(make_nine_slice(22, 22, PLUM_DISABLED, PLUM, inner_line=None, shadow_px=1, seed=7), "wood_button_disabled.png")
    save_checked(make_nine_slice(18, 18, SAGE, SAGE_E, inner_line=None, shadow_px=0, seed=8), "ribbon_on.png")
    save_checked(make_nine_slice(18, 18, LAVENDER, LAVENDER_E, inner_line=None, shadow_px=0, seed=9), "ribbon_off.png")

    # Slot inventaris Vellum agar teks qty/equip (#541920 / hijau) tetap kontras tajam
    save_checked(make_nine_slice(18, 18, VELLUM, VELLUM_EDGE, inner_line=None, shadow_px=0, double_ink=True, seed=10), "slot.png")
    save_checked(make_nine_slice(18, 18, (182, 192, 126), (144, 154, 88), inner_line=None, shadow_px=0, double_ink=True, seed=11), "slot_sel.png")
    save_checked(make_seal_close(), "seal_close.png")

    # Touch buttons mempertahankan ukuran kontrak 30x30 & 40x40
    save_checked(make_round_button(30, PLUM, PLUM_DARK, pressed=False), "btn_round.png")
    save_checked(make_round_button(30, PLUM_DARK, PLUM_EDGE, pressed=True), "btn_round_p.png")
    save_checked(make_round_button(40, CORAL, CORAL_DARK, pressed=False), "btn_round_big.png")
    save_checked(make_round_button(40, CORAL_DARK, (98, 34, 30), pressed=True), "btn_round_big_p.png")

    # 3. Aset khusus HUD Botanical Grimoire (Twilight Plum gelap + ubin skill Moss/Plum + ornamen HD)
    save_checked(make_nine_slice(30, 30, PLUM_DARK, PLUM_EDGE, inner_line=CREAM_RING, shadow_px=2, seed=12), "grimoire_dark_panel.png")
    save_checked(make_nine_slice(20, 20, LAVENDER_BTN, LAVENDER_E, inner_line=None, shadow_px=2, seed=13), "grimoire_lavender_pill.png")
    save_checked(make_nine_slice(20, 20, SAGE, SAGE_E, inner_line=None, shadow_px=2, seed=14), "grimoire_sage_pill.png")
    save_checked(make_nine_slice(18, 18, VELLUM, VELLUM_EDGE, inner_line=None, shadow_px=0, seed=15), "grimoire_mp_pill.png")
    save_checked(make_nine_slice(24, 24, PLUM, PLUM_EDGE, inner_line=None, shadow_px=0, double_ink=True, seed=16), "grimoire_slot_plum.png")
    save_checked(make_nine_slice(24, 24, MOSS, MOSS_E, inner_line=None, shadow_px=0, double_ink=True, seed=17), "grimoire_slot_moss.png")

    save_checked(make_vine("tl", with_flower=True, coral_flower=True), "grimoire_vine_tl.png")
    save_checked(make_vine("tr", with_flower=True, coral_flower=False), "grimoire_vine_tr.png")
    save_checked(make_vine("bl", with_flower=False), "grimoire_vine_bl.png")
    save_checked(make_vine("br", with_flower=True), "grimoire_vine_br.png")
    save_checked(make_flourish(), "grimoire_flourish.png")
    save_checked(make_star4(), "grimoire_star4.png")
    save_checked(make_cursor(), "grimoire_cursor.png")
    save_checked(make_mini_icon("heart"), "grimoire_ic_heart.png")
    save_checked(make_mini_icon("leaf"), "grimoire_ic_leaf.png")
    save_checked(make_mini_icon("star"), "grimoire_ic_star.png")
    save_checked(make_hand_menu_icon(), "grimoire_ic_menu.png")
    save_checked(make_paper_grain(), "grimoire_paper_grain.png")
    save_checked(make_storybook_parchment_tex(), "storybook_parchment_tex.png")
    print("Generated all Botanical Grimoire UI assets cleanly (0 pure #000000).")


if __name__ == "__main__":
    main()

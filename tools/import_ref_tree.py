#!/usr/bin/env python3
"""Generator terpadu untuk seluruh varian pohon beranimasi Legenda Lumina:
- Gaya seragam: pixel-art detail skala 2x crisp, 6 tingkat warna daun + 5 tingkat warna batang,
  outline luar 1 piksel gelap berwarna tegas, dan sprite sheet animasi 8 frame (akar diam, daun bergoyang).
- Varian tinggi (giant, tall_dark, tall, snow_tall) berbasis siluet pohon referensi pemilik.
- Varian rimbun bulat (big, big_dark, snow, swamp, apple, orange) berbasis siluet tree_big.png
  yang ditingkatkan ke gaya detail 2x + outline + animasi 8 frame yang sama persis.
- Varian tepian air dan jalan kering memiliki palet daun serta batang habitat sendiri.
"""

from collections import deque
import math
from pathlib import Path
from PIL import Image

REF_TALL_PATH = Path(
    "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/.user_uploaded/media_1795784696272_c6a1b292.jpg"
)
REF_BROADLEAF_PATH = Path(
    "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/broadleaf_trees_spritesheet_1795842275335.jpg"
)
CLUSTER_BIG_PATH = Path("tools/tree_cluster_ref/tree_big_concept.png")
CLUSTER_BIG_V2_PATH = Path("tools/tree_cluster_ref/tree_big_v2_concept.png")
CLUSTER_BIG_V3_PATH = Path("tools/tree_cluster_ref/tree_big_v3_concept.png")
CLUSTER_TALL_PATH = Path("tools/tree_cluster_ref/tree_tall_concept.png")
OUT_DIR = Path("godot/assets/art/nature")

# Palet daun 6 tingkat per bioma
PAL_DARK_FOREST = [
    (26, 46, 34), (40, 68, 44), (58, 94, 54),
    (80, 122, 66), (108, 150, 80), (142, 178, 96),
]
PAL_SUNNY_GREEN = [
    (34, 58, 38), (52, 88, 50), (76, 122, 64),
    (104, 156, 76), (138, 184, 92), (174, 208, 116),
]
PAL_RIPARIAN_GREEN = [
    (30, 54, 42), (46, 82, 58), (66, 114, 76),
    (90, 146, 94), (120, 176, 112), (156, 204, 136),
]
PAL_DRY_GREEN = [
    (38, 52, 34), (58, 80, 44), (82, 108, 54),
    (108, 138, 66), (138, 168, 82), (170, 198, 106),
]
PAL_SNOW = [
    (44, 72, 92), (72, 108, 130), (110, 148, 172),
    (156, 192, 212), (204, 228, 240), (238, 248, 254),
]
PAL_SWAMP = [
    (28, 42, 32), (44, 62, 42), (62, 84, 50),
    (84, 108, 58), (108, 132, 68), (134, 154, 84),
]

BARK_WARM = [
    (48, 28, 20), (74, 44, 30), (102, 62, 40), (130, 82, 52), (156, 102, 66),
]
BARK_FOREST = [
    (38, 28, 22), (58, 44, 34), (80, 62, 46), (104, 82, 60), (128, 104, 78),
]
BARK_RIPARIAN = [
    (42, 38, 34), (66, 60, 52), (90, 82, 70), (116, 106, 88), (142, 130, 106),
]
BARK_DRY = [
    (52, 34, 22), (82, 54, 32), (112, 76, 44), (142, 100, 58), (170, 126, 76),
]
BARK_COLD = [
    (44, 36, 40), (68, 56, 58), (94, 78, 76), (118, 98, 92), (144, 122, 114),
]
BARK_SWAMP = [
    (36, 32, 24), (56, 48, 34), (78, 66, 46), (100, 84, 58), (122, 104, 72),
]

OUTLINE_DARK = (18, 34, 26)
OUTLINE_SUNNY = (24, 46, 28)
OUTLINE_SNOW = (32, 52, 68)
OUTLINE_SWAMP = (22, 32, 24)
OUTLINE_BARK = (34, 20, 14)


def extract_clean_tree(im: Image.Image) -> Image.Image:
    im = im.convert("RGBA")
    w, h = im.size
    px = im.load()
    bg_r, bg_g, bg_b, _ = px[4, 4]

    def is_bg(r: int, g: int, b: int) -> bool:
        if abs(r - bg_r) + abs(g - bg_g) + abs(b - bg_b) < 54:
            return True
        if r > 224 and g > 224 and b > 224 and (max(r, g, b) - min(r, g, b)) < 24:
            return True
        return False

    visited = [[False] * w for _ in range(h)]
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_bg(*px[x, y][:3]):
                visited[y][x] = True
                q.append((x, y))
    for y in range(h):
        for x in (0, w - 1):
            if not visited[y][x] and is_bg(*px[x, y][:3]):
                visited[y][x] = True
                q.append((x, y))

    while q:
        cx, cy = q.popleft()
        px[cx, cy] = (0, 0, 0, 0)
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < w and 0 <= ny < h and not visited[ny][nx]:
                if is_bg(*px[nx, ny][:3]):
                    visited[ny][nx] = True
                    q.append((nx, ny))

    bbox = im.getbbox()
    if not bbox:
        return im
    im = im.crop(bbox)
    cw, ch = im.size
    cpx = im.load()
    for y in range(int(ch * 0.90), ch):
        for x in range(cw):
            r, g, b, a = cpx[x, y]
            if a > 0 and g >= r - 2:
                cpx[x, y] = (0, 0, 0, 0)
    bbox2 = im.getbbox()
    return im.crop(bbox2) if bbox2 else im


def stylize_tree_grid(
    im: Image.Image,
    gw: int,
    gh: int,
    foliage_pal: list[tuple[int, int, int]],
    bark_pal: list[tuple[int, int, int]],
    outline_leaf: tuple[int, int, int],
    snow_cap: bool = False,
    fruit_color: tuple[int, int, int] | None = None,
) -> Image.Image:
    im = im.convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    iw, ih = im.size
    ratio = min((gw - 6) / iw, (gh - 3) / ih)
    nw = max(1, int(round(iw * ratio)))
    nh = max(1, int(round(ih * ratio)))
    small = im.resize((nw, nh), Image.Resampling.LANCZOS)

    kind = [[0] * gw for _ in range(gh)]
    ox = (gw - nw) // 2
    oy = gh - 1 - nh
    spx = small.load()

    grid = Image.new("RGBA", (gw, gh), (0, 0, 0, 0))
    gpx = grid.load()

    for y in range(nh):
        gy = oy + y
        yy = y / max(1.0, nh - 1.0)
        shade_boost = 1.0 - 0.34 * math.pow(min(1.0, yy / 0.72), 0.9)
        # Kurva salju kontinu smoothstep (pixel-tree-assets skill)
        snow_k = (0.75 - 0.45 * math.pow(min(1.0, yy / 0.65), 0.85)) if snow_cap else 0.0
        for x in range(nw):
            gx = ox + x
            r, g, b, a = spx[x, y]
            if a < 140:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            is_leaf = (yy < 0.64) or (g >= r - 5 and g >= b - 4)
            if is_leaf:
                kind[gy][gx] = 1
                v = max(0.0, min(0.999, lum * 0.86 + shade_boost * 0.24 - 0.08 + snow_k * 0.35))
                idx = int(v * len(foliage_pal))
                gpx[gx, gy] = (*foliage_pal[idx], 255)
            else:
                kind[gy][gx] = 2
                v = max(0.0, min(0.999, lum * 1.48 - yy * 0.10))
                idx = int(v * len(bark_pal))
                gpx[gx, gy] = (*bark_pal[idx], 255)

    # Tambahkan buah (apel merah / jeruk keemasan) di klaster kanopi jika diminta
    if fruit_color is not None:
        hi = (min(255, fruit_color[0] + 65), min(255, fruit_color[1] + 65), min(255, fruit_color[2] + 55))
        spots = [
            (0.32, 0.26), (0.64, 0.24), (0.48, 0.36),
            (0.28, 0.46), (0.70, 0.44), (0.54, 0.52),
        ]
        for sx, sy in spots:
            fx = ox + int(nw * sx)
            fy = oy + int(nh * sy)
            if 1 <= fx < gw - 1 and 1 <= fy < gh - 1 and kind[fy][fx] == 1:
                gpx[fx, fy] = (*fruit_color, 255)
                gpx[fx + 1, fy] = (*fruit_color, 255)
                gpx[fx, fy + 1] = (*fruit_color, 255)
                gpx[fx + 1, fy + 1] = (*fruit_color, 255)
                gpx[fx, fy] = (*hi, 255)

    # Outline luar 1 piksel gelap berwarna tegas
    out_pixels: list[tuple[int, int, tuple[int, int, int]]] = []
    for y in range(gh):
        for x in range(gw):
            if kind[y][x] != 0:
                continue
            adj_leaf = False
            adj_bark = False
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < gw and 0 <= ny < gh:
                    if kind[ny][nx] == 1:
                        adj_leaf = True
                    elif kind[ny][nx] == 2:
                        adj_bark = True
            if adj_leaf:
                out_pixels.append((x, y, outline_leaf))
            elif adj_bark:
                out_pixels.append((x, y, OUTLINE_BARK))
    for x, y, col in out_pixels:
        gpx[x, y] = (*col, 255)

    return grid


def build_pixel_sheet(grid: Image.Image, frames: int = 8, max_sway: float = 1.5, scale: int = 2) -> Image.Image:
    gw, gh = grid.size
    fw, fh = gw * scale, gh * scale
    sheet = Image.new("RGBA", (fw * frames, fh), (0, 0, 0, 0))
    gpx = grid.load()
    canopy_limit = 0.68

    for f in range(frames):
        phase = 2.0 * math.pi * f / frames
        frame_1x = Image.new("RGBA", (gw, gh), (0, 0, 0, 0))
        fpx = frame_1x.load()
        for y in range(gh):
            yy = y / max(1.0, gh - 1.0)
            if yy >= canopy_limit:
                dx = 0
            else:
                strength = math.pow((canopy_limit - yy) / canopy_limit, 1.2)
                dx = int(round(math.sin(phase + yy * 2.4) * max_sway * strength))
            for x in range(gw):
                c = gpx[x, y]
                if c[3] == 0:
                    continue
                nx = x + dx
                if 0 <= nx < gw:
                    fpx[nx, y] = c
        sheet.paste(frame_1x.resize((fw, fh), Image.Resampling.NEAREST), (f * fw, 0))
    return sheet


def prepare_direct_model(
    src: Image.Image,
    frame_w: int,
    frame_h: int,
    margin: int = 4,
    foliage_pal: list[tuple[int, int, int]] | None = None,
    bark_pal: list[tuple[int, int, int]] | None = None,
    fruit_color: tuple[int, int, int] | None = None,
) -> Image.Image:
    """Turunkan model AI secara langsung tanpa menggambar ulang bentuk kanopinya."""
    rgba = src.convert("RGBA")
    bbox = rgba.getbbox()
    if bbox:
        rgba = rgba.crop(bbox)
    iw, ih = rgba.size
    ratio = min((frame_w - margin * 2) / iw, (frame_h - margin) / ih)
    nw = max(1, int(round(iw * ratio)))
    nh = max(1, int(round(ih * ratio)))
    reduced = rgba.resize((nw, nh), Image.Resampling.LANCZOS)

    # Batasi warna tanpa dithering agar blok piksel tetap bersih, lalu pulihkan alpha tegas.
    alpha = reduced.getchannel("A").point(lambda value: 255 if value >= 96 else 0)
    # Tutup lubang transparan kecil (<= 4 px) yang terkurung di dalam kanopi/batang agar tidak ada piksel bolong.
    a_px = alpha.load()
    r_px = reduced.load()
    ext_bg = [[False] * nw for _ in range(nh)]
    bq: deque[tuple[int, int]] = deque()
    for x in range(nw):
        for y in (0, nh - 1):
            if a_px[x, y] == 0 and not ext_bg[y][x]:
                ext_bg[y][x] = True
                bq.append((x, y))
    for y in range(nh):
        for x in (0, nw - 1):
            if a_px[x, y] == 0 and not ext_bg[y][x]:
                ext_bg[y][x] = True
                bq.append((x, y))
    while bq:
        cx, cy = bq.popleft()
        for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
            if 0 <= nx < nw and 0 <= ny < nh and not ext_bg[ny][nx] and a_px[nx, ny] == 0:
                ext_bg[ny][nx] = True
                bq.append((nx, ny))
    seen_hole = [[False] * nw for _ in range(nh)]
    for y in range(1, nh - 1):
        for x in range(1, nw - 1):
            if a_px[x, y] == 0 and not ext_bg[y][x] and not seen_hole[y][x]:
                comp: list[tuple[int, int]] = []
                hq: deque[tuple[int, int]] = deque([(x, y)])
                seen_hole[y][x] = True
                while hq:
                    hx, hy = hq.popleft()
                    comp.append((hx, hy))
                    for nx, ny in ((hx - 1, hy), (hx + 1, hy), (hx, hy - 1), (hx, hy + 1)):
                        if 0 <= nx < nw and 0 <= ny < nh and a_px[nx, ny] == 0 and not ext_bg[ny][nx] and not seen_hole[ny][nx]:
                            seen_hole[ny][nx] = True
                            hq.append((nx, ny))
                if len(comp) <= 4:
                    nb_cols: list[tuple[int, int, int]] = []
                    for hx, hy in comp:
                        for nx, ny in ((hx - 1, hy), (hx + 1, hy), (hx, hy - 1), (hx, hy + 1)):
                            if 0 <= nx < nw and 0 <= ny < nh and a_px[nx, ny] > 0:
                                nb_cols.append(r_px[nx, ny][:3])
                    if nb_cols:
                        mr = sum(c[0] for c in nb_cols) // len(nb_cols)
                        mg = sum(c[1] for c in nb_cols) // len(nb_cols)
                        mb = sum(c[2] for c in nb_cols) // len(nb_cols)
                        for hx, hy in comp:
                            r_px[hx, hy] = (mr, mg, mb, 255)
                            a_px[hx, hy] = 255

    if foliage_pal is None or bark_pal is None:
        # Kuantisasi HANYA piksel opak agar warna transparan (0,0,0,0) tidak masuk palet
        # dan tidak menimbulkan titik-titik hitam palsu di dalam daun/batang.
        opaque_rgb: list[tuple[int, int, int]] = []
        for y in range(nh):
            for x in range(nw):
                if a_px[x, y] > 0:
                    opaque_rgb.append(r_px[x, y][:3])
        if opaque_rgb:
            strip = Image.new("RGB", (len(opaque_rgb), 1))
            strip.putdata(opaque_rgb)
            pal_img = strip.quantize(colors=18, method=Image.Quantize.MEDIANCUT, dither=Image.Dither.NONE)
            pal_raw = pal_img.getpalette()[: 18 * 3]
            palette_rgb = [
                (pal_raw[i], pal_raw[i + 1], pal_raw[i + 2])
                for i in range(0, len(pal_raw), 3)
            ]
            quant = Image.new("RGBA", (nw, nh), (0, 0, 0, 0))
            qpx = quant.load()
            for y in range(nh):
                for x in range(nw):
                    if a_px[x, y] == 0:
                        continue
                    cr, cg, cb = r_px[x, y][:3]
                    best = min(
                        palette_rgb,
                        key=lambda p: (cr - p[0]) ** 2 + (cg - p[1]) ** 2 + (cb - p[2]) ** 2,
                    )
                    qpx[x, y] = (*best, 255)
            reduced = quant
        else:
            reduced.putalpha(alpha)
    else:
        direct = Image.new("RGBA", (nw, nh), (0, 0, 0, 0))
        source_px = reduced.load()
        alpha_px = alpha.load()
        direct_px = direct.load()
        leaf_mask = [[False] * nw for _ in range(nh)]
        for y in range(nh):
            for x in range(nw):
                if alpha_px[x, y] == 0:
                    continue
                r, g, b, _ = source_px[x, y]
                lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
                is_leaf = g > b * 1.16 and g >= r * 0.72
                palette = foliage_pal if is_leaf else bark_pal
                idx = min(len(palette) - 1, max(0, int(round(lum * (len(palette) - 1)))))
                direct_px[x, y] = (*palette[idx], 255)
                leaf_mask[y][x] = is_leaf
        if fruit_color is not None:
            fruit_hi = tuple(min(255, value + 54) for value in fruit_color)
            for sx, sy in ((0.30, 0.28), (0.58, 0.24), (0.73, 0.39), (0.43, 0.47), (0.24, 0.53), (0.62, 0.59)):
                cx = int(round(nw * sx))
                cy = int(round(nh * sy))
                found: tuple[int, int] | None = None
                for radius in range(6):
                    for yy in range(max(0, cy - radius), min(nh, cy + radius + 1)):
                        for xx in range(max(0, cx - radius), min(nw, cx + radius + 1)):
                            if leaf_mask[yy][xx]:
                                found = (xx, yy)
                                break
                        if found is not None:
                            break
                    if found is not None:
                        break
                if found is not None:
                    fx, fy = found
                    direct_px[fx, fy] = (*fruit_hi, 255)
                    if fx + 1 < nw and leaf_mask[fy][fx + 1]:
                        direct_px[fx + 1, fy] = (*fruit_color, 255)
                    if fy + 1 < nh and leaf_mask[fy + 1][fx]:
                        direct_px[fx, fy + 1] = (*fruit_color, 255)
        reduced = direct

    frame = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    frame.alpha_composite(reduced, ((frame_w - nw) // 2, frame_h - nh))
    return frame


def save_direct_variant(
    name: str,
    src: Image.Image,
    frame_w: int,
    frame_h: int,
    max_sway: float,
    foliage_pal: list[tuple[int, int, int]] | None = None,
    bark_pal: list[tuple[int, int, int]] | None = None,
    fruit_color: tuple[int, int, int] | None = None,
) -> None:
    base_out = prepare_direct_model(src, frame_w, frame_h, 4, foliage_pal, bark_pal, fruit_color)
    sheet_out = build_pixel_sheet(base_out, frames=8, max_sway=max_sway, scale=1)
    base_out.save(OUT_DIR / f"{name}.png")
    sheet_out.save(OUT_DIR / f"{name}_sheet.png")
    print(f"Saved direct {name}.png {base_out.size} & {name}_sheet.png {sheet_out.size}")


def save_variant(
    name: str,
    src: Image.Image,
    gw: int,
    gh: int,
    foliage_pal: list[tuple[int, int, int]],
    bark_pal: list[tuple[int, int, int]],
    outline_leaf: tuple[int, int, int],
    max_sway: float = 1.4,
    snow_cap: bool = False,
    fruit_color: tuple[int, int, int] | None = None,
) -> None:
    grid = stylize_tree_grid(src, gw, gh, foliage_pal, bark_pal, outline_leaf, snow_cap, fruit_color)
    base_out = grid.resize((gw * 2, gh * 2), Image.Resampling.NEAREST)
    sheet_out = build_pixel_sheet(grid, frames=8, max_sway=max_sway, scale=2)
    base_out.save(OUT_DIR / f"{name}.png")
    sheet_out.save(OUT_DIR / f"{name}_sheet.png")
    print(f"Saved {name}.png {base_out.size} & {name}_sheet.png {sheet_out.size}")


def main() -> None:
    tall_src = extract_clean_tree(Image.open(REF_TALL_PATH))
    cluster_tall_src = extract_clean_tree(Image.open(CLUSTER_TALL_PATH))
    cluster_big_src = extract_clean_tree(Image.open(CLUSTER_BIG_PATH))
    cluster_big_v2_src = extract_clean_tree(Image.open(CLUSTER_BIG_V2_PATH))
    cluster_big_v3_src = extract_clean_tree(Image.open(CLUSTER_BIG_V3_PATH))
    bl = Image.open(REF_BROADLEAF_PATH).convert("RGBA")
    bw, bh = bl.size
    oak_src = extract_clean_tree(bl.crop((0, 0, int(bw * 0.26), bh)))
    apple_src = extract_clean_tree(bl.crop((int(bw * 0.26), 0, int(bw * 0.50), bh)))
    orange_src = extract_clean_tree(bl.crop((int(bw * 0.50), 0, int(bw * 0.74), bh)))
    swamp_src = extract_clean_tree(bl.crop((int(bw * 0.74), 0, bw, bh)))

    # Prototipe kanopi bergumpal dipakai dahulu hanya untuk pohon tinggi/besar biasa.
    # Varian habitat tetap memakai siluet lamanya sampai prototipe disetujui di dalam peta.
    save_direct_variant("tree_giant", cluster_tall_src, 120, 234, max_sway=2.4, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_direct_variant("tree_tall", cluster_tall_src, 64, 124, max_sway=1.6)
    save_direct_variant("tree_tall_dark", cluster_tall_src, 72, 138, max_sway=1.6, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_direct_variant("tree_tall_river", cluster_tall_src, 64, 124, max_sway=1.6, foliage_pal=PAL_RIPARIAN_GREEN, bark_pal=BARK_RIPARIAN)
    save_direct_variant("tree_tall_dry", cluster_tall_src, 64, 124, max_sway=1.4, foliage_pal=PAL_DRY_GREEN, bark_pal=BARK_DRY)
    save_direct_variant("tree_tall_snow", cluster_tall_src, 68, 130, max_sway=1.4, foliage_pal=PAL_SNOW, bark_pal=BARK_COLD)

    # 6 varian pohon daun lebar (Oak, Apel, Jeruk, Rawa) bergaya pixel-art seragam tree_tall + 8 frame animasi
    # Prototipe hijau 112x132: detail daun/batang lebih terbaca pada canvas 480x270
    # tanpa memakai scale pecahan yang dapat merusak grid piksel.
    save_direct_variant("tree_big", cluster_big_src, 112, 132, max_sway=1.8)
    save_direct_variant("tree_big_dark", cluster_big_src, 88, 104, max_sway=1.6, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_direct_variant("tree_big_river", cluster_big_src, 88, 104, max_sway=1.6, foliage_pal=PAL_RIPARIAN_GREEN, bark_pal=BARK_RIPARIAN)
    save_direct_variant("tree_big_dry", cluster_big_src, 88, 104, max_sway=1.4, foliage_pal=PAL_DRY_GREEN, bark_pal=BARK_DRY)
    save_direct_variant("tree_big_snow", cluster_big_src, 88, 104, max_sway=1.4, foliage_pal=PAL_SNOW, bark_pal=BARK_COLD)
    save_variant("tree_big_swamp", swamp_src, 44, 52, PAL_SWAMP, BARK_SWAMP, OUTLINE_SWAMP, max_sway=1.1)
    save_direct_variant("tree_apple", cluster_big_src, 88, 104, max_sway=1.6, foliage_pal=PAL_SUNNY_GREEN, bark_pal=BARK_WARM, fruit_color=(214, 48, 48))
    save_direct_variant("tree_orange", cluster_big_src, 88, 104, max_sway=1.6, foliage_pal=PAL_SUNNY_GREEN, bark_pal=BARK_WARM, fruit_color=(238, 138, 32))

    # Pohon muda memakai raster khusus (bukan scale pecahan di runtime) agar grid piksel
    # tetap tajam. Bentuk lebih ramping dan kanopi lebih terbuka daripada pohon dewasa.
    save_direct_variant("tree_big_young", cluster_big_v3_src, 82, 98, max_sway=1.4)
    save_direct_variant("tree_big_dark_young", cluster_big_v3_src, 68, 80, max_sway=1.3, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_direct_variant("tree_big_river_young", cluster_big_v3_src, 68, 80, max_sway=1.3, foliage_pal=PAL_RIPARIAN_GREEN, bark_pal=BARK_RIPARIAN)
    save_direct_variant("tree_big_dry_young", cluster_big_v3_src, 68, 80, max_sway=1.2, foliage_pal=PAL_DRY_GREEN, bark_pal=BARK_DRY)
    save_direct_variant("tree_big_snow_young", cluster_big_v3_src, 68, 80, max_sway=1.2, foliage_pal=PAL_SNOW, bark_pal=BARK_COLD)
    save_direct_variant("tree_tall_young", cluster_tall_src, 48, 92, max_sway=1.3)
    save_direct_variant("tree_tall_dark_young", cluster_tall_src, 52, 100, max_sway=1.3, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_direct_variant("tree_tall_river_young", cluster_tall_src, 48, 92, max_sway=1.3, foliage_pal=PAL_RIPARIAN_GREEN, bark_pal=BARK_RIPARIAN)
    save_direct_variant("tree_tall_dry_young", cluster_tall_src, 48, 92, max_sway=1.2, foliage_pal=PAL_DRY_GREEN, bark_pal=BARK_DRY)
    save_direct_variant("tree_tall_snow_young", cluster_tall_src, 50, 96, max_sway=1.2, foliage_pal=PAL_SNOW, bark_pal=BARK_COLD)
    save_direct_variant("tree_giant_young", cluster_tall_src, 76, 148, max_sway=1.6, foliage_pal=PAL_DARK_FOREST, bark_pal=BARK_FOREST)
    save_variant("tree_big_swamp_young", swamp_src, 34, 40, PAL_SWAMP, BARK_SWAMP, OUTLINE_SWAMP, max_sway=1.0)

    # Dua anatomi kanopi tambahan memakai palet dan ukuran identik; pemilihan bentuk
    # dilakukan deterministik per posisi oleh SproutTree agar rumpun tidak berulang.
    broad_variants = [
        ("tree_big", None, None, 1.6, None),
        ("tree_big_dark", PAL_DARK_FOREST, BARK_FOREST, 1.6, None),
        ("tree_big_river", PAL_RIPARIAN_GREEN, BARK_RIPARIAN, 1.6, None),
        ("tree_big_dry", PAL_DRY_GREEN, BARK_DRY, 1.4, None),
        ("tree_big_snow", PAL_SNOW, BARK_COLD, 1.4, None),
        ("tree_apple", PAL_SUNNY_GREEN, BARK_WARM, 1.6, (214, 48, 48)),
        ("tree_orange", PAL_SUNNY_GREEN, BARK_WARM, 1.6, (238, 138, 32)),
    ]
    for base_name, foliage, bark, sway, fruit in broad_variants:
        frame_w, frame_h = (112, 132) if base_name == "tree_big" else (88, 104)
        variant_sway = 1.8 if base_name == "tree_big" else sway
        save_direct_variant(f"{base_name}_v2", cluster_big_v2_src, frame_w, frame_h, variant_sway, foliage, bark, fruit)
        save_direct_variant(f"{base_name}_v3", cluster_big_v3_src, frame_w, frame_h, variant_sway, foliage, bark, fruit)


if __name__ == "__main__":
    main()

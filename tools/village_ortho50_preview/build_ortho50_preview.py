#!/usr/bin/env python3
"""Pascaproses 3 bangunan Desa Ortografis 50° & menyusun 2 lembar preview perbandingan.

Membaca:
- tools/village_ortho50_preview/source/overpaint_3houses_raw.png (1376x768)
- tools/village_ortho50_preview/out/blockout_3houses_ortho50.png (1760x680)
- tools/village_ortho50_preview/out/blockout_3houses_guides.png (1760x680)

Menghasilkan (tanpa menyentuh folder godot/):
- tools/village_ortho50_preview/out/ortho50_{house,inn,blacksmith}.png
- docs/previews/village_ortho50_lineup.png
- docs/previews/village_ortho50_scene.png
"""

from __future__ import annotations

from collections import deque
import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
DIR = Path(__file__).resolve().parent
RAW_PNG = DIR / "source" / "overpaint_3houses_raw.png"
BLK_PNG = DIR / "out" / "blockout_3houses_ortho50.png"
BLK_GUIDES_PNG = DIR / "out" / "blockout_3houses_guides.png"
OUT_DIR = DIR / "out"
PREVIEWS_DIR = ROOT / "docs" / "previews"
BLDG_DIR = ROOT / "godot" / "assets" / "art" / "buildings"

OUTLINE_RGB = (46, 30, 34)  # #2E1E22 — Art Bible warm dark brown outline (0 #000000)


def load_font(size: int, bold: bool = True) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    cand = (
        ROOT / "godot/assets/art/ui/alegreya_bold.ttf"
        if bold
        else ROOT / "godot/assets/art/ui/fonts/fusion_pixel_10px_proportional_latin.ttf"
    )
    if cand.exists():
        return ImageFont.truetype(str(cand), size=size)
    return ImageFont.load_default()


def remove_magenta_border_flood(im: Image.Image) -> Image.Image:
    """Hapus latar magenta dengan flood-fill dari 4 tepi luar + despill pinggiran."""
    arr = np.array(im.convert("RGBA"))
    h, w = arr.shape[:2]
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)

    is_mag = (
        (r > 145) & (b > 145) & (g < 120)
        & ((r - g) > 42) & ((b - g) > 42)
        & (np.abs(r - b) < 88)
    )
    bg = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        for y in (0, h - 1):
            if is_mag[y, x] and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_mag[y, x] and not bg[y, x]:
                bg[y, x] = True
                q.append((y, x))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_mag[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))

    halo = (
        ((r - g) > 20) & ((b - g) > 20)
        & (r > 95) & (b > 95) & (g < 155)
        & (np.abs(r - b) < 88)
    )
    for _ in range(3):
        pad = np.pad(bg, 1, constant_values=True)
        nbr = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        bg = bg | (halo & nbr)

    out = arr.copy()
    out[bg] = (0, 0, 0, 0)

    # Despill magenta-tinted rim pixels touching transparent bg
    a = out[:, :, 3] > 0
    pad_a = np.pad(a, 1, constant_values=False)
    rim = a & (~(pad_a[:-2, 1:-1] & pad_a[2:, 1:-1] & pad_a[1:-1, :-2] & pad_a[1:-1, 2:]))
    ro = out[:, :, 0].astype(np.int32)
    go = out[:, :, 1].astype(np.int32)
    bo = out[:, :, 2].astype(np.int32)
    tint = rim & ((ro - go) > 16) & ((bo - go) > 16) & (np.abs(ro - bo) < 85)
    out[tint, 0] = np.clip(ro[tint] - 46, 26, 255).astype(np.uint8)
    out[tint, 2] = np.clip(bo[tint] - 54, 24, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def keep_large_components(im: Image.Image, min_ratio: float = 0.01, min_abs: int = 12) -> Image.Image:
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3] > 128
    h, w = a.shape
    vis = np.zeros_like(a)
    comps: list[list[tuple[int, int]]] = []
    for y in range(h):
        for x in range(w):
            if a[y, x] and not vis[y, x]:
                q: deque[tuple[int, int]] = deque([(y, x)])
                vis[y, x] = True
                pts: list[tuple[int, int]] = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                        if 0 <= ny < h and 0 <= nx < w and a[ny, nx] and not vis[ny, nx]:
                            vis[ny, nx] = True
                            q.append((ny, nx))
                comps.append(pts)
    if not comps:
        return im
    max_sz = max(len(c) for c in comps)
    thresh = max(min_abs, int(max_sz * min_ratio))
    keep = np.zeros_like(a)
    for c in comps:
        if len(c) >= thresh:
            for py, px in c:
                keep[py, px] = True
    out = arr.copy()
    out[~keep] = (0, 0, 0, 0)
    return Image.fromarray(out, "RGBA")


def split_three_columns(clean_rgba: Image.Image) -> dict[str, tuple[Image.Image, tuple[int, int, int, int]]]:
    """Pisahkan 3 kolom bangunan dan kembalikan (sprite_cropped, bbox_di_kanvas_sumber)."""
    arr = np.array(clean_rgba)
    col_fg = (arr[:, :, 3] > 128).any(axis=0)
    segs: list[tuple[int, int]] = []
    in_seg = False
    start = 0
    for x in range(len(col_fg)):
        if col_fg[x] and not in_seg:
            start = x
            in_seg = True
        elif not col_fg[x] and in_seg:
            if x - start > 30:
                segs.append((start, x))
            in_seg = False
    if in_seg and len(col_fg) - start > 30:
        segs.append((start, len(col_fg)))
    if len(segs) != 3:
        raise RuntimeError(f"Expected 3 building columns, found {len(segs)}: {segs}")

    names = ("house", "inn", "blacksmith")
    result: dict[str, tuple[Image.Image, tuple[int, int, int, int]]] = {}
    for name, (sx0, sx1) in zip(names, segs):
        sub = clean_rgba.crop((max(0, sx0 - 4), 0, min(clean_rgba.width, sx1 + 4), clean_rgba.height))
        sub = keep_large_components(sub, min_ratio=0.01, min_abs=30)
        bb = sub.getbbox()
        if bb is None:
            raise RuntimeError(f"Empty column for {name}")
        cropped = sub.crop(bb)
        full_bb = (max(0, sx0 - 4) + bb[0], bb[1], max(0, sx0 - 4) + bb[2], bb[3])
        result[name] = (cropped, full_bb)
    return result


def measure_blockout_1x() -> dict[str, tuple[int, int]]:
    blk = Image.open(BLK_PNG).convert("RGB")
    ba = np.array(blk)
    br, bg, bb = ba[:, :, 0].astype(int), ba[:, :, 1].astype(int), ba[:, :, 2].astype(int)
    bfg = ~((br > 200) & (bb > 200) & (bg < 60))
    col = bfg.any(axis=0)
    segs: list[tuple[int, int]] = []
    in_s = False
    s = 0
    for x in range(len(col)):
        if col[x] and not in_s:
            s = x
            in_s = True
        elif not col[x] and in_s:
            if x - s > 20:
                segs.append((s, x))
            in_s = False
    if in_s:
        segs.append((s, len(col)))
    out: dict[str, tuple[int, int]] = {}
    for name, (x0, x1) in zip(("house", "inn", "blacksmith"), segs):
        ys = np.where(bfg[:, x0:x1].any(axis=1))[0]
        out[name] = (x1 - x0, int(ys[-1] - ys[0] + 1))
    return out


def resize_clean_1x(raw_crop: Image.Image, scale: float) -> Image.Image:
    nw = max(4, int(round(raw_crop.width * scale)))
    nh = max(4, int(round(raw_crop.height * scale)))
    resized = raw_crop.resize((nw, nh), Image.Resampling.LANCZOS)

    rgb = resized.convert("RGB").filter(ImageFilter.UnsharpMask(radius=0.8, percent=105, threshold=2))
    arr_rgb = np.array(rgb)
    arr_a = np.array(resized.getchannel("A"))

    arr = np.dstack([arr_rgb, arr_a])
    mask = arr[:, :, 3] >= 140
    arr[~mask] = (0, 0, 0, 0)
    arr[mask, 3] = 255

    # Strip any remaining pinkish edge pixels after Lanczos
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)
    pad_m = np.pad(mask, 1, constant_values=False)
    rim = mask & (~(pad_m[:-2, 1:-1] & pad_m[2:, 1:-1] & pad_m[1:-1, :-2] & pad_m[1:-1, 2:]))
    bad_mag = rim & ((r - g) > 28) & ((b - g) > 28) & (np.abs(r - b) < 75)
    arr[bad_mag] = (0, 0, 0, 0)

    cleaned = keep_large_components(Image.fromarray(arr, "RGBA"), min_ratio=0.002, min_abs=6)
    return cleaned


def build_shared_palette(sprites: dict[str, Image.Image], max_colors: int = 47) -> np.ndarray:
    """Bangun 1 palet bersama <=47 warna (39 utama FASTOCTREE + aksen penting api/air/bunga/#2E1E22)."""
    all_px: list[np.ndarray] = []
    for im in sprites.values():
        arr = np.array(im)
        m = arr[:, :, 3] > 0
        all_px.append(arr[m, :3])
    stacked = np.vstack(all_px)

    # Quantize main body colors via FASTOCTREE
    side = int(math.ceil(math.sqrt(len(stacked))))
    pad_n = side * side - len(stacked)
    if pad_n > 0:
        padded = np.vstack([stacked, stacked[:pad_n]])
    else:
        padded = stacked
    pack_im = Image.fromarray(padded.reshape(side, side, 3).astype(np.uint8), "RGB")
    q_im = pack_im.quantize(colors=38, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE)
    pal_raw = np.array(q_im.getpalette()[: 38 * 3], dtype=np.int32).reshape(-1, 3)

    # Extract vibrant accent anchors so forge fire, blue water & flowers never wash out
    r = stacked[:, 0].astype(np.int32)
    g = stacked[:, 1].astype(np.int32)
    b = stacked[:, 2].astype(np.int32)
    accent_masks = [
        (r > 225) & (g > 185) & (b < 130),                  # Forge bright gold core / yellow flower
        (r > 215) & (g > 105) & (g <= 185) & (b < 95),      # Forge orange flame
        (b > r + 28) & (b > 125) & (g > 90),                # Cooling trough bright water
        (b > r + 18) & (b > 85) & (b <= 135),               # Deeper trough water
        (r > 185) & (b > 100) & (g < 145) & (r > b + 20),   # Pink flowers
        (g > r + 16) & (g > b + 16) & (g > 125),            # Bright sunlit flower bush leaf
    ]
    accents: list[tuple[int, int, int]] = [OUTLINE_RGB]
    for am in accent_masks:
        if np.any(am):
            med = np.median(stacked[am], axis=0).astype(np.int32)
            accents.append((int(med[0]), int(med[1]), int(med[2])))

    final_pal: list[tuple[int, int, int]] = []
    for c in accents:
        rgb = (max(0, min(255, c[0])), max(0, min(255, c[1])), max(0, min(255, c[2])))
        if rgb[0] < 42 and rgb[1] < 32 and rgb[2] < 32:
            rgb = OUTLINE_RGB
        if all(sum((rgb[i] - p[i]) ** 2 for i in range(3)) > 160 for p in final_pal):
            final_pal.append(rgb)

    for c in pal_raw:
        rgb = (int(c[0]), int(c[1]), int(c[2]))
        if rgb[0] < 42 and rgb[1] < 32 and rgb[2] < 32:
            rgb = OUTLINE_RGB
        if len(final_pal) >= max_colors:
            break
        if all(sum((rgb[i] - p[i]) ** 2 for i in range(3)) > 140 for p in final_pal):
            final_pal.append(rgb)

    return np.array(final_pal[:max_colors], dtype=np.uint8)


def apply_palette_and_outline(im: Image.Image, palette: np.ndarray) -> Image.Image:
    """Petakan ke palet bersama, pastikan 0 #000000, lalu tambah outline 1 px #2E1E22."""
    arr = np.array(im)
    m = arr[:, :, 3] > 0
    px = arr[m, :3].astype(np.int32)
    pal = palette.astype(np.int32)

    # Nearest palette entry (chunked to stay lightweight)
    out_px = np.empty_like(px)
    chunk = 8192
    for i in range(0, len(px), chunk):
        sub = px[i : i + chunk]
        d2 = np.sum((sub[:, None, :] - pal[None, :, :]) ** 2, axis=2)
        idx = np.argmin(d2, axis=1)
        out_px[i : i + chunk] = pal[idx]

    arr[m, :3] = out_px.astype(np.uint8)
    arr[m, 3] = 255
    arr[~m] = (0, 0, 0, 0)

    # Add 1 px external silhouette outline #2E1E22
    h, w = arr.shape[:2]
    padded = np.zeros((h + 2, w + 2, 4), dtype=np.uint8)
    padded[1:-1, 1:-1] = arr
    fg = padded[:, :, 3] > 0
    pad_fg = np.pad(fg, 1, constant_values=False)
    edge = (~fg) & (pad_fg[:-2, 1:-1] | pad_fg[2:, 1:-1] | pad_fg[1:-1, :-2] | pad_fg[1:-1, 2:])
    padded[edge] = (OUTLINE_RGB[0], OUTLINE_RGB[1], OUTLINE_RGB[2], 255)

    res = Image.fromarray(padded, "RGBA")
    bb = res.getbbox()
    return res.crop(bb) if bb else res


def inspect_metrics(im: Image.Image, name: str) -> tuple[int, int, int, int]:
    arr = np.array(im)
    a = arr[:, :, 3]
    opaque = a == 255
    semi = int(np.sum((a > 0) & (a < 255)))
    rgb_opaque = arr[opaque, :3]
    uniq = int(len(np.unique(rgb_opaque.reshape(-1, 3), axis=0)))
    black = int(np.sum((rgb_opaque[:, 0] == 0) & (rgb_opaque[:, 1] == 0) & (rgb_opaque[:, 2] == 0)))
    print(f"  {name:18s}: size={im.size}, colors={uniq:2d}, black_px={black}, semi_alpha={semi}")
    return im.width, im.height, uniq, black


def add_ground_shadow(canvas: Image.Image, cx: int, base_y: int, w: int, h: int = 12, skew_x: int = 7, alpha: int = 86) -> None:
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    x0 = cx - w // 2 + 2
    x1 = cx + w // 2 + skew_x
    d.polygon(
        [(x0 + 3, base_y - 4), (x1 - skew_x, base_y - 4), (x1, base_y + h - 4), (x0 + skew_x, base_y + h - 4)],
        fill=(10, 36, 22, int(alpha * 0.72)),
    )
    d.rectangle([x0 + 2, base_y - 2, cx + w // 2 - 2, base_y + 2], fill=(10, 36, 22, alpha))
    canvas.alpha_composite(ov)


def add_ellipse_shadow(canvas: Image.Image, cx: int, base_y: int, rx: int, ry: int, alpha: int = 82) -> None:
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(ov).ellipse([cx - rx, base_y - ry, cx + rx, base_y + ry], fill=(10, 36, 22, alpha))
    canvas.alpha_composite(ov)


def paste_feet(canvas: Image.Image, spr: Image.Image, cx: int, base_y: int) -> None:
    canvas.alpha_composite(spr, (cx - spr.width // 2, base_y - spr.height))


def load_game_refs() -> dict[str, Image.Image]:
    sh = Image.open(ROOT / "godot/assets/rig/outlander_m_v7/sheet.png").convert("RGBA")
    # S_idle frame 0 from anim_meta.json: [0, 1, 1, 22, 43, 33, 28]
    mc_raw = sh.crop((1, 1, 23, 44))
    mc = mc_raw.crop(mc_raw.getbbox())
    well = Image.open(BLDG_DIR / "sp_b_well.png").convert("RGBA")
    well = well.crop(well.getbbox())
    tree = Image.open(ROOT / "godot/assets/art/nature/tree_tall_sheet.png").convert("RGBA").crop((0, 0, 64, 124))
    tree = tree.crop(tree.getbbox())
    bush = Image.open(ROOT / "godot/assets/art/nature/bush_green.png").convert("RGBA")
    grass = Image.open(ROOT / "godot/assets/art/nature/grass_mid_spring.png").convert("RGBA")

    old_house = Image.open(BLDG_DIR / "sp_house_thatch.png").convert("RGBA")
    old_inn = Image.open(BLDG_DIR / "sp_house_thatch_l.png").convert("RGBA")
    old_bs = Image.open(BLDG_DIR / "sp_blacksmith_thatch.png").convert("RGBA")
    gnd_v = Image.open(ROOT / "godot/assets/art/ground/gnd_village_custom.png").convert("RGBA")
    return {
        "mc": mc, "well": well, "tree": tree, "bush": bush, "grass": grass,
        "old_house": old_house, "old_inn": old_inn, "old_bs": old_bs, "gnd_v": gnd_v,
    }


def make_lineup_sheet(
    new_map: dict[str, Image.Image],
    raw_bboxes: dict[str, tuple[int, int, int, int]],
    global_scale: float,
    refs: dict[str, Image.Image],
) -> Image.Image:
    row_w_1x = 760
    row_h_1x = 200
    zoom = 2
    rw, rh = row_w_1x * zoom, row_h_1x * zoom
    pad = 16
    hdr_h = 34
    banner_h = 54
    blk_guides = Image.open(BLK_GUIDES_PNG).convert("RGBA")
    blk_h = int(round(blk_guides.height * (rw / blk_guides.width)))
    closeup_h = 268

    total_w = rw + 2 * pad
    total_h = banner_h + (hdr_h + blk_h + pad) + 2 * (hdr_h + rh + pad) + (hdr_h + closeup_h + pad) + 4

    out = Image.new("RGBA", (total_w, total_h), (242, 232, 211, 255))
    d = ImageDraw.Draw(out)
    f_big = load_font(22, bold=True)
    f_hdr = load_font(16, bold=True)
    f_sub = load_font(12, bold=False)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 13), "UJI COBA BANGUNAN DESA ORTOGRAFIS 50° — CETAKAN 1 KAMERA + ATAP TERAKOTA REFERENSI", font=f_big, fill=(248, 238, 214, 255))

    y_cur = banner_h

    # Row 1: 3D Blockout proof
    d.rectangle([pad - 2, y_cur - 2, pad + rw + 2, y_cur + hdr_h + blk_h + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
    d.text((pad + 8, y_cur + 7), "1. CETAKAN BLOCKOUT 3D ORTOGRAFIS 50° — Mengunci Tinggi Dinding, Pintu, Kemiringan Atap 42°, & Bidang Atas Teras", font=f_hdr, fill=(35, 28, 26, 255))
    blk_scaled = blk_guides.resize((rw, blk_h), Image.Resampling.LANCZOS)
    out.alpha_composite(blk_scaled, (pad, y_cur + hdr_h))
    y_cur += hdr_h + blk_h + pad

    patch_v = refs["gnd_v"].crop((768, 80, 768 + 240, 80 + 176))

    def make_ground_strip() -> Image.Image:
        strip = Image.new("RGBA", (row_w_1x, row_h_1x), (0, 0, 0, 0))
        for tx in range(0, row_w_1x, 240):
            strip.alpha_composite(patch_v.resize((240, row_h_1x), Image.Resampling.NEAREST), (tx, 0))
        return strip

    # Row 2: SEKARANG (old thatch houses)
    d.rectangle([pad - 2, y_cur - 2, pad + rw + 2, y_cur + hdr_h + rh + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
    d.text((pad + 8, y_cur + 7), "2. SEKARANG — Bangunan Desa Lama (Sudut Campur Aduk: Pandai Besi Terlihat Datar Dari Depan • Skala Terlalu Besar • Zoom 2×)", font=f_hdr, fill=(35, 28, 26, 255))
    r2 = make_ground_strip()
    base_y = 182
    paste_feet(r2, refs["old_house"], 96, base_y)
    paste_feet(r2, refs["old_inn"], 276, base_y)
    paste_feet(r2, refs["old_bs"], 462, base_y)
    add_ellipse_shadow(r2, 578, base_y, 8, 3, 82)
    paste_feet(r2, refs["mc"], 578, base_y)
    add_ellipse_shadow(r2, 634, base_y, 20, 5, 78)
    paste_feet(r2, refs["well"], 634, base_y)
    add_ellipse_shadow(r2, 708, base_y, 17, 5, 76)
    paste_feet(r2, refs["tree"], 708, base_y)
    out.alpha_composite(r2.resize((rw, rh), Image.Resampling.NEAREST), (pad, y_cur + hdr_h))
    y_cur += hdr_h + rh + pad

    # Row 3: BARU — Ortho 50° aligned strictly by raw_y0 * global_scale so eaves & walls share exact horizontal line!
    d.rectangle([pad - 2, y_cur - 2, pad + rw + 2, y_cur + hdr_h + rh + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
    d.text((pad + 8, y_cur + 7), "3. BARU — Ortho 50° + Atap Terakota Referensi (Sudut 100% Seragam • 1 Skala Global • <=48 Warna • 0 #000000 • Zoom 2×)", font=f_hdr, fill=(35, 28, 26, 255))
    r3 = make_ground_strip()
    # In raw source, y0 of house=238, inn=205, blacksmith=221. Align top-of-sprite relative to common wall line!
    # Anchor house bottom at y=176; inn & blacksmith follow exact source y0 delta * global_scale
    y0_house_1x = 176 - new_map["house"].height
    top_house_src = raw_bboxes["house"][1]

    slots_new = [
        ("house", 84),
        ("inn", 244),
        ("blacksmith", 424),
    ]
    for key, cx in slots_new:
        spr = new_map[key]
        dy_1x = int(round((raw_bboxes[key][1] - top_house_src) * global_scale))
        top_y = y0_house_1x + dy_1x
        foot_y = top_y + spr.height
        shadow_w = spr.width - 14 if key != "blacksmith" else spr.width - 18
        add_ground_shadow(r3, cx, foot_y - 2, shadow_w, h=11, skew_x=6, alpha=84)
        paste_feet(r3, spr, cx, foot_y)

    add_ellipse_shadow(r3, 608, 176, 8, 3, 82)
    paste_feet(r3, refs["mc"], 608, 176)
    add_ellipse_shadow(r3, 658, 176, 20, 5, 78)
    paste_feet(r3, refs["well"], 658, 176)
    add_ellipse_shadow(r3, 722, 176, 17, 5, 76)
    paste_feet(r3, refs["tree"], 722, 176)

    r3_zoom = r3.resize((rw, rh), Image.Resampling.NEAREST)
    # Subtle dashed alignment guides across eaves & front wall base on 2x strip
    dr3 = ImageDraw.Draw(r3_zoom)
    eave_2x = (y0_house_1x + 66) * zoom
    wall_bot_2x = (y0_house_1x + 93) * zoom
    for gx in range(28, 496 * zoom, 12):
        dr3.line([(gx, eave_2x), (gx + 5, eave_2x)], fill=(255, 250, 170, 220), width=1)
        dr3.line([(gx, wall_bot_2x), (gx + 5, wall_bot_2x)], fill=(170, 255, 235, 220), width=1)
    # Place labels cleanly in the open grass gap between Blacksmith (x_end~494) and MC (x=608)
    dr3.rectangle([500 * zoom, eave_2x - 10, 596 * zoom, eave_2x + 7], fill=(35, 28, 26, 185))
    dr3.text((503 * zoom, eave_2x - 8), "<- Tritisan sejajar", fill=(255, 250, 185, 255), font=f_sub)
    dr3.rectangle([500 * zoom, wall_bot_2x - 9, 596 * zoom, wall_bot_2x + 8], fill=(35, 28, 26, 185))
    dr3.text((503 * zoom, wall_bot_2x - 7), "<- Dinding sejajar", fill=(180, 255, 238, 255), font=f_sub)

    out.alpha_composite(r3_zoom, (pad, y_cur + hdr_h))
    y_cur += hdr_h + rh + pad

    # Row 4: 3x Nearest Closeup Strip
    d.rectangle([pad - 2, y_cur - 2, pad + rw + 2, y_cur + hdr_h + closeup_h + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
    d.text((pad + 8, y_cur + 7), "4. CLOSEUP 3× NEAREST — Ketajaman Piksel Genteng Terakota, Lembah Atap Silang, Bidang Atas Teras, & Bengkel Batu", font=f_hdr, fill=(35, 28, 26, 255))

    crop_specs = [
        ("house", "Rumah Biasa: Dormer + Genteng + Teras", (10, 22, 98, 92)),
        ("inn", "Penginapan: Cross-Gable + Beranda", (22, 24, 130, 94)),
        ("blacksmith", "Pandai Besi: Atap Miring + Tungku + Landasan", (36, 48, 138, 118)),
    ]
    box_w = (rw - 32) // 3
    box_h = closeup_h - 32
    for idx, (key, caption, box) in enumerate(crop_specs):
        spr = new_map[key]
        x0 = max(0, box[0])
        y0 = max(0, box[1])
        x1 = min(spr.width, box[2])
        y1 = min(spr.height, box[3])
        sub = spr.crop((x0, y0, x1, y1))
        z3 = sub.resize((sub.width * 3, sub.height * 3), Image.Resampling.NEAREST)
        bx = pad + 8 + idx * (box_w + 8)
        by = y_cur + hdr_h + 4
        bg_box = patch_v.resize((box_w, box_h), Image.Resampling.NEAREST)
        out.alpha_composite(bg_box, (bx, by))
        px = bx + (box_w - z3.width) // 2
        py = by + (box_h - z3.height) // 2
        out.alpha_composite(z3, (px, py))
        d.rectangle([bx, by, bx + box_w - 1, by + box_h - 1], outline=(84, 58, 42, 255), width=2)
        d.text((bx + 6, by + box_h + 5), f"{caption}  ({spr.width}×{spr.height} px)", font=f_sub, fill=(40, 32, 26, 255))

    return out


def make_scene_sheet(
    new_map: dict[str, Image.Image],
    raw_bboxes: dict[str, tuple[int, int, int, int]],
    global_scale: float,
    refs: dict[str, Image.Image],
) -> Image.Image:
    """Simulasi Plaza Desa Lumina lengkap + perbandingan Kamera 1.0x (480x270) vs 0.75x (640x360)."""
    world = refs["gnd_v"].copy()  # 1024x720

    # Exact wall baseline offset from raw source bottom coordinates
    bs_extra_y = int(round((raw_bboxes["blacksmith"][3] - raw_bboxes["inn"][3]) * global_scale))

    inn_spr = new_map["inn"]
    house_spr = new_map["house"]
    house_flip = house_spr.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
    bs_spr = new_map["blacksmith"]

    # Y-sorted list of props/buildings/characters inside the 640x360 plaza area (kept strictly off dirt roads!)
    items: list[tuple[int, str, Image.Image, int, int]] = [
        # Upper row houses (matching village.tscn upper plaza)
        (296, "bld", house_flip, 366, 296),
        (296, "bld", house_spr, 646, 296),
        # Upper-mid trees framing the well & upper lawns
        (320, "tree", refs["tree"], 248, 320),
        (324, "tree", refs["tree"], 764, 324),
        (338, "tree", refs["tree"], 582, 338),
        # Bushes & grass tufts on grass lawns (off dirt paths)
        (348, "bush", refs["bush"], 448, 348),
        (356, "grass", refs["grass"], 298, 356),
        (360, "grass", refs["grass"], 716, 360),
        # Center Village Well
        (368, "well", refs["well"], 512, 368),
        # Arka standing on main plaza road
        (434, "mc", refs["mc"], 512, 434),
        # Lower plaza main hero buildings: Penginapan (left) & Pandai Besi (right), eaves & walls aligned!
        (466, "bld", inn_spr, 362, 466),
        (466 + bs_extra_y, "bld", bs_spr, 650, 466 + bs_extra_y),
        # Side trees & bushes strictly on green grass lawns (road runs y=496..536)
        (476, "tree", refs["tree"], 232, 476),
        (482, "tree", refs["tree"], 784, 482),
        (484, "bush", refs["bush"], 566, 484),
        (484, "grass", refs["grass"], 446, 484),
        (554, "tree", refs["tree"], 452, 554),
        (552, "bush", refs["bush"], 750, 552),
    ]

    for _, kind, spr, cx, fy in sorted(items, key=lambda t: t[0]):
        if kind == "bld":
            sw = spr.width - (20 if spr is inn_spr else 16)
            add_ground_shadow(world, cx, fy - 2, sw, h=12, skew_x=7, alpha=82)
        elif kind == "well":
            add_ellipse_shadow(world, cx, fy, 20, 5, 78)
        elif kind == "tree":
            add_ellipse_shadow(world, cx, fy, 17, 5, 76)
        elif kind == "mc":
            add_ellipse_shadow(world, cx, fy, 8, 3, 84)
        paste_feet(world, spr, cx, fy)

    # Center camera around (512, 382) so both Panel A (480x270) and Panel B (640x360) frame Arka + plaza cleanly
    cam_cx, cam_cy = 512, 382
    crop_a = world.crop((cam_cx - 240, cam_cy - 135, cam_cx + 240, cam_cy + 135))  # 480x270
    crop_b = world.crop((cam_cx - 320, cam_cy - 180, cam_cx + 320, cam_cy + 180))  # 640x360

    panel_a = crop_a.resize((1920, 1080), Image.Resampling.NEAREST)  # exact 4x
    panel_b = crop_b.resize((1920, 1080), Image.Resampling.NEAREST)  # exact 3x

    # Draw subtle viewport frame indicator on Panel B showing where Panel A (1.0x) sits inside 0.75x
    db = ImageDraw.Draw(panel_b)
    # 480x270 inside 640x360 starts at (80, 45) -> at 3x: (240, 135) to (1680, 945)
    for x in range(240, 1680, 24):
        db.line([(x, 135), (min(1680, x + 12), 135)], fill=(255, 246, 175, 220), width=3)
        db.line([(x, 945), (min(1680, x + 12), 945)], fill=(255, 246, 175, 220), width=3)
    for y in range(135, 945, 24):
        db.line([(240, y), (240, min(945, y + 12))], fill=(255, 246, 175, 220), width=3)
        db.line([(1680, y), (1680, min(945, y + 12))], fill=(255, 246, 175, 220), width=3)
    f_tag = load_font(22, bold=True)
    db.rectangle([718, 141, 1046, 175], fill=(35, 28, 26, 200))
    db.text((728, 145), "Batas Bingkai Kamera 1.0× (480×270)", font=f_tag, fill=(255, 246, 175, 255))

    pad = 16
    hdr_h = 44
    banner_h = 56
    total_w = 1920 + 2 * pad
    total_h = banner_h + 2 * (hdr_h + 1080 + pad) + 4

    out = Image.new("RGBA", (total_w, total_h), (242, 232, 211, 255))
    d = ImageDraw.Draw(out)
    f_big = load_font(26, bold=True)
    f_hdr = load_font(22, bold=True)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 11), "SIMULASI PLAZA DESA LUMINA — ORTHO 50° + PERBANDINGAN KAMERA 1.0× vs 0.75× (0 MIXEL)", font=f_big, fill=(248, 238, 214, 255))

    panels = [
        ("A. KAMERA 1.0× (480×270 standar game • 4× Nearest di 1080p) — Fokus Aksi & Tokoh Lebih Dekat", panel_a),
        ("B. KAMERA 0.75× (640×360 rasa diorama luas • 3× Nearest di 1080p / 2× di 720p) — Seluruh Alun-Alun & Bangunan Terbaca Utuh", panel_b),
    ]
    for i, (label, pim) in enumerate(panels):
        y0 = banner_h + i * (hdr_h + 1080 + pad)
        d.rectangle([pad - 2, y0 - 2, pad + 1920 + 2, y0 + hdr_h + 1080 + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
        d.text((pad + 10, y0 + 8), label, font=f_hdr, fill=(35, 28, 26, 255))
        out.alpha_composite(pim, (pad, y0 + hdr_h))

    return out


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)

    raw_im = Image.open(RAW_PNG).convert("RGBA")
    clean_rgba = remove_magenta_border_flood(raw_im)
    cols = split_three_columns(clean_rgba)
    blk_sizes = measure_blockout_1x()

    # Compute ONE shared global scale factor from 1x blockout dimensions
    ratios = [
        (blk_sizes["house"][0] / 4.0) / cols["house"][0].width,
        (blk_sizes["house"][1] / 4.0) / cols["house"][0].height,
        (blk_sizes["inn"][0] / 4.0) / cols["inn"][0].width,
        (blk_sizes["inn"][1] / 4.0) / cols["inn"][0].height,
        (blk_sizes["blacksmith"][0] / 4.0) / cols["blacksmith"][0].width,
    ]
    global_scale = float(np.mean(ratios))
    print(f"Shared global_scale = {global_scale:.5f} (from blockout/4.0 ratios: {[round(x, 4) for x in ratios]})")

    resized_map = {k: resize_clean_1x(crop_im, global_scale) for k, (crop_im, _) in cols.items()}
    raw_bboxes = {k: bb for k, (_, bb) in cols.items()}

    shared_pal = build_shared_palette(resized_map, max_colors=47)
    print(f"Shared palette size: {len(shared_pal)} colors")

    final_map: dict[str, Image.Image] = {}
    print("Verification metrics:")
    for k, rim in resized_map.items():
        fin = apply_palette_and_outline(rim, shared_pal)
        final_map[k] = fin
        fin.save(OUT_DIR / f"ortho50_{k}.png")
        w, h, uniq, blk = inspect_metrics(fin, f"ortho50_{k}")
        assert uniq <= 48, f"{k} exceeds 48 colors: {uniq}"
        assert blk == 0, f"{k} has #000000 pixels: {blk}"

    refs = load_game_refs()
    lineup = make_lineup_sheet(final_map, raw_bboxes, global_scale, refs)
    scene = make_scene_sheet(final_map, raw_bboxes, global_scale, refs)

    p_lineup = PREVIEWS_DIR / "village_ortho50_lineup.png"
    p_scene = PREVIEWS_DIR / "village_ortho50_scene.png"
    lineup.save(p_lineup, optimize=True)
    scene.save(p_scene, optimize=True)
    print(f"Saved: {p_lineup} ({lineup.size})")
    print(f"Saved: {p_scene} ({scene.size})")


if __name__ == "__main__":
    main()

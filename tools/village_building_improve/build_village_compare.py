#!/usr/bin/env python3
"""Memproses dan membandingkan perbaikan skala & ketajaman 3 bangunan utama Desa Lumina.

Versi 1: Rumah Desa lama (sp_house_thatch, sp_house_thatch_l, sp_blacksmith_thatch)
         di-unzoom (~0.74x) + dibersihkan memakai pipeline 48 warna & outline 1px Kota.
Versi 2: Aset baru dari village_thatch_2x2_ai.png (bergaya bangunan Kota) diproses
         dengan pipeline kota (process_new_city_buildings.py) pada skala desa yang sama.

Menghasilkan:
- docs/previews/village_buildings_compare_lineup.png (lineup 1 baseline vs MC, sumur & 2 rumah Kota)
- docs/previews/village_buildings_compare_scene.png (simulasi plaza nyata Desa Lumina)
Tidak menyentuh folder godot/.
"""

from __future__ import annotations

from collections import deque
import os
from pathlib import Path
import shutil

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = Path(__file__).resolve().parents[2]
DIR = Path(__file__).resolve().parent
RAW_AI = DIR / "source" / "village_thatch_2x2_ai.png"
OUT_DIR = DIR / "out"
PREVIEWS_DIR = ROOT / "docs" / "previews"
ARTIFACT_DIR = Path("/Users/herlambang/.gemini/antigravity/brain/b36536c8-fe55-4913-998c-6b9aaf26932a")

BLDG_DIR = ROOT / "godot" / "assets" / "art" / "buildings"

# Skala target un-zoom (~0.74x dari lama) agar pintu/jendela desa setara lantai 1 bangunan Kota
TARGETS_V1: dict[str, tuple[int, int]] = {
    "house": (108, 116),       # dari 146x156
    "house_l": (128, 124),     # dari 172x168
    "blacksmith": (110, 118),  # dari 148x160
}

TARGETS_V2: dict[str, tuple[int, int]] = {
    "house": (118, 112),       # sesuaikan proporsi lebar side-gable agar pintu setara lantai 1 Kota
    "house_l": (128, 124),
    "blacksmith": (122, 112),
}

OLD_FILES: dict[str, str] = {
    "house": "sp_house_thatch.png",
    "house_l": "sp_house_thatch_l.png",
    "blacksmith": "sp_blacksmith_thatch.png",
}

AI_QUADRANTS: dict[str, tuple[int, int]] = {
    "house": (0, 0),
    "house_l": (1, 0),
    "blacksmith": (0, 1),
}

COLORS_MAP: dict[str, int] = {
    "house": 47,
    "house_l": 47,
    "blacksmith": 47,
}


def remove_magenta_bg(im: Image.Image) -> Image.Image:
    arr = np.array(im.convert("RGBA"))
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)

    is_mag = (
        (r > 150) & (b > 150) & (g < 125)
        & ((r - g) > 55) & ((b - g) > 55)
        & (np.abs(r - b) < 75)
    )
    bg = is_mag.copy()
    halo = (
        ((r - g) > 22) & ((b - g) > 22)
        & (r > 95) & (b > 95) & (g < 155)
        & (np.abs(r - b) < 85)
    )
    for _ in range(3):
        pad = np.pad(bg, 1, constant_values=True)
        nbr = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        bg = bg | (halo & nbr)

    out = arr.copy()
    out[bg, 3] = 0

    a = out[:, :, 3] > 128
    pad_a = np.pad(a, 1, constant_values=False)
    rim = a & (~(pad_m := (pad_a[:-2, 1:-1] & pad_a[2:, 1:-1] & pad_a[1:-1, :-2] & pad_a[1:-1, 2:])))
    _ = pad_m
    tint = rim & ((out[:, :, 0].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 20) & ((out[:, :, 2].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 18)
    out[tint, 0] = np.clip(out[tint, 0].astype(np.int32) - 42, 24, 255).astype(np.uint8)
    out[tint, 2] = np.clip(out[tint, 2].astype(np.int32) - 48, 22, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def keep_significant_components(im: Image.Image, min_ratio: float = 0.015) -> Image.Image:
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
    min_keep = max(25, int(max_sz * min_ratio))
    keep = np.zeros_like(a)
    for c in comps:
        if len(c) >= min_keep:
            for py, px in c:
                keep[py, px] = True
    out = arr.copy()
    out[~keep] = (0, 0, 0, 0)
    return Image.fromarray(out, "RGBA")


def finalize_city_pipeline(clean_rgba: Image.Image, target: tuple[int, int], colors: int, sharpen: bool = False) -> Image.Image:
    """Resize down + optional crisp unsharp + FASTOCTREE quantize + 1px #2E1E22 outline."""
    bbox = clean_rgba.getchannel("A").getbbox()
    if bbox is None:
        raise RuntimeError("Empty image")
    clean = clean_rgba.crop(bbox)

    scale = min((target[0] - 2) / clean.width, (target[1] - 2) / clean.height)
    nw = max(2, int(round(clean.width * scale)))
    nh = max(2, int(round(clean.height * scale)))
    resized = clean.resize((nw, nh), Image.Resampling.LANCZOS)

    arr = np.array(resized)
    mask = arr[:, :, 3] >= 145
    arr[~mask] = (0, 0, 0, 0)
    arr[mask, 3] = 255

    # Strip residual magenta rim if any
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)
    pad_m = np.pad(mask, 1, constant_values=False)
    rim = mask & (~(pad_m[:-2, 1:-1] & pad_m[2:, 1:-1] & pad_m[1:-1, :-2] & pad_m[1:-1, 2:]))
    bad_mag = rim & ((r - g) > 35) & ((b - g) > 35) & (np.abs(r - b) < 70)
    arr[bad_mag] = (0, 0, 0, 0)
    mask = arr[:, :, 3] > 0

    rgb_base = Image.fromarray(arr[:, :, :3], "RGB")
    if sharpen:
        rgb_base = rgb_base.filter(ImageFilter.UnsharpMask(radius=0.8, percent=80, threshold=3))

    rgb_im = rgb_base.quantize(
        colors=colors,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    q_arr = np.array(rgb_im)
    # Clamp any near-pure-black interior pixel cleanly off #000000
    too_dark = mask & (q_arr[:, :, 0] < 16) & (q_arr[:, :, 1] < 14) & (q_arr[:, :, 2] < 18)
    q_arr[too_dark] = (34, 24, 24)

    final_arr = np.zeros((nh, nw, 4), dtype=np.uint8)
    final_arr[:, :, :3] = q_arr
    final_arr[:, :, 3] = np.where(mask, 255, 0)

    canvas_w = nw + 2 + ((nw + 2) % 2)
    canvas_h = nh + 2 + ((nh + 2) % 2)
    canvas = np.zeros((canvas_h, canvas_w, 4), dtype=np.uint8)
    ox = (canvas_w - nw) // 2
    oy = canvas_h - nh - 1
    canvas[oy : oy + nh, ox : ox + nw] = final_arr

    opaque = canvas[:, :, 3] > 0
    pad = np.pad(opaque, 1, constant_values=False)
    adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    outline = (~opaque) & adj
    canvas[outline] = (46, 30, 34, 255)  # #2E1E22 konsisten dengan bangunan Kota

    return keep_significant_components(Image.fromarray(canvas, "RGBA"), min_ratio=0.01)


def strip_thick_outer_rim(im: Image.Image, max_passes: int = 2) -> Image.Image:
    """Trim existing thick dark outer border before un-zooming so 1px #2E1E22 re-outline stays crisp."""
    arr = np.array(im.convert("RGBA"))
    for _ in range(max_passes):
        a = arr[:, :, 3] > 128
        pad = np.pad(a, 1, constant_values=False)
        rim = a & (~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:]))
        r = arr[:, :, 0].astype(np.int32)
        g = arr[:, :, 1].astype(np.int32)
        b = arr[:, :, 2].astype(np.int32)
        lum = 0.299 * r + 0.587 * g + 0.114 * b
        dark_rim = rim & (lum < 58)
        if not np.any(dark_rim):
            break
        arr[dark_rim] = (0, 0, 0, 0)
    return Image.fromarray(arr, "RGBA")


def build_v1(key: str) -> Image.Image:
    src = Image.open(BLDG_DIR / OLD_FILES[key]).convert("RGBA")
    trimmed = strip_thick_outer_rim(src, max_passes=2)
    return finalize_city_pipeline(trimmed, TARGETS_V1[key], COLORS_MAP[key], sharpen=True)


def build_v2(sheet: Image.Image, key: str) -> Image.Image:
    col, row = AI_QUADRANTS[key]
    cw, ch = sheet.width // 2, sheet.height // 2
    x0 = col * cw + (4 if col == 1 else 0)
    y0 = row * ch + (4 if row == 1 else 0)
    x1 = (col + 1) * cw - (4 if col == 0 else 0)
    y1 = (row + 1) * ch - (4 if row == 0 else 0)
    quad = sheet.crop((x0, y0, x1, y1))
    clean = keep_significant_components(remove_magenta_bg(quad), min_ratio=0.01)
    if key == "house_l":
        clean = strip_thick_outer_rim(clean, max_passes=2)
    return finalize_city_pipeline(clean, TARGETS_V2[key], COLORS_MAP[key], sharpen=False)


def inspect_metrics(im: Image.Image, label: str) -> dict:
    rgba = im.convert("RGBA")
    arr = np.array(rgba)
    mask = arr[:, :, 3] >= 250
    semi = int(np.sum((arr[:, :, 3] > 0) & (arr[:, :, 3] < 250)))
    opaque_rgb = arr[mask, :3]
    uniq = int(len(np.unique(opaque_rgb.reshape(-1, 3), axis=0)))
    black = int(np.sum(np.all(opaque_rgb == 0, axis=1)))
    bb = rgba.getbbox() or (0, 0, rgba.width, rgba.height)
    bw, bh = bb[2] - bb[0], bb[3] - bb[1]
    print(f"METRIC {label:22s}: canvas={rgba.width:3d}x{rgba.height:<3d} content={bw:3d}x{bh:<3d} uniq={uniq:5d} black={black} semiA={semi}")
    return {"w": rgba.width, "h": rgba.height, "bw": bw, "bh": bh, "uniq": uniq, "black": black, "semi": semi}


def load_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont | ImageFont.ImageFont:
    cand = (
        ROOT / "godot/assets/art/ui/alegreya_bold.ttf"
        if bold
        else ROOT / "godot/assets/art/ui/fonts/fusion_pixel_10px_proportional_latin.ttf"
    )
    if cand.exists():
        return ImageFont.truetype(str(cand), size=size)
    return ImageFont.load_default()


def add_ground_shadow(canvas: Image.Image, cx: int, base_y: int, w: int, h: int = 12, skew_x: int = 7, alpha: int = 86) -> None:
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    d = ImageDraw.Draw(ov)
    x0 = cx - w // 2 + 2
    x1 = cx + w // 2 + skew_x
    d.polygon([(x0 + 3, base_y - 4), (x1 - skew_x, base_y - 4), (x1, base_y + h - 4), (x0 + skew_x, base_y + h - 4)], fill=(10, 36, 22, int(alpha * 0.7)))
    d.rectangle([x0 + 2, base_y - 2, cx + w // 2 - 2, base_y + 2], fill=(10, 36, 22, alpha))
    canvas.alpha_composite(ov)


def add_ellipse_shadow(canvas: Image.Image, cx: int, base_y: int, rx: int, ry: int, alpha: int = 82) -> None:
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ImageDraw.Draw(ov).ellipse([cx - rx, base_y - ry, cx + rx, base_y + ry], fill=(10, 36, 22, alpha))
    canvas.alpha_composite(ov)


def paste_feet(canvas: Image.Image, spr: Image.Image, cx: int, base_y: int) -> None:
    canvas.alpha_composite(spr, (cx - spr.width // 2, base_y - spr.height))


def load_refs() -> dict[str, Image.Image]:
    sh = Image.open(ROOT / "godot/assets/rig/outlander_m_v7/sheet.png").convert("RGBA")
    mc = sh.crop((301, 46, 319, 87))
    well = Image.open(BLDG_DIR / "sp_b_well.png").convert("RGBA")
    well = well.crop(well.getbbox())
    tree = Image.open(ROOT / "godot/assets/art/nature/tree_tall_sheet.png").convert("RGBA").crop((0, 0, 64, 124))
    bush = Image.open(ROOT / "godot/assets/art/nature/bush_green.png").convert("RGBA")
    grass = Image.open(ROOT / "godot/assets/art/nature/grass_mid_spring.png").convert("RGBA")

    city_sheet = Image.open(BLDG_DIR / "sp_city_buildings_basic.png").convert("RGBA")
    city_t = city_sheet.crop((0, 0, 192, 192))
    city_t = city_t.crop(city_t.getbbox())
    city_w = Image.open(BLDG_DIR / "sp_b_wide_townhouse.png").convert("RGBA")
    city_w = city_w.crop(city_w.getbbox())

    gnd_v = Image.open(ROOT / "godot/assets/art/ground/gnd_village_custom.png").convert("RGBA")
    gnd_c = Image.open(ROOT / "godot/assets/art/ground/gnd_kpasar_custom.png").convert("RGBA")
    return {
        "mc": mc, "well": well, "tree": tree, "bush": bush, "grass": grass,
        "city_t": city_t, "city_w": city_w, "gnd_v": gnd_v, "gnd_c": gnd_c,
    }


def make_lineup_sheet(
    old_map: dict[str, Image.Image],
    v1_map: dict[str, Image.Image],
    v2_map: dict[str, Image.Image],
    refs: dict[str, Image.Image],
) -> Image.Image:
    row_w_1x = 880
    row_h_1x = 220
    scale = 2
    rw, rh = row_w_1x * scale, row_h_1x * scale
    pad = 16
    hdr_h = 38
    banner_h = 54
    total_w = rw + 2 * pad
    total_h = banner_h + 3 * (hdr_h + rh + pad) + 4

    out = Image.new("RGBA", (total_w, total_h), (242, 232, 211, 255))
    d = ImageDraw.Draw(out)
    f_big = load_font(22, bold=True)
    f_hdr = load_font(17, bold=True)
    f_sub = load_font(12, bold=False)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 13), "PERBANDINGAN SKALA & KETAJAMAN DESA vs KOTA (Zoom 2x Nearest • Baseline Sejajar)", font=f_big, fill=(248, 238, 214, 255))

    rows = [
        ("SEKARANG — Rumah Desa Lama (146–172 px, 11k–13k warna blur, lebih lebar daripada ruko Kota)", old_map, False),
        ("VERSI 1 — Rumah Desa Lama Di-Unzoom (~0.74x -> 108–128 px) + Pipeline Kota (48 warna, outline 1px #2E1E22)", v1_map, True),
        ("VERSI 2 — Generate Baru Mengikuti Gaya & Skala Kota (108–128 px, 48 warna, outline 1px #2E1E22)", v2_map, True),
    ]

    # Create repeatable grass-and-dirt ground strip for 1x row
    patch_v = refs["gnd_v"].crop((768, 80, 768 + 240, 80 + 176))
    patch_c = refs["gnd_c"].crop((976, 176, 976 + 240, 176 + 196))

    for r_idx, (title, sprites, with_shadow) in enumerate(rows):
        y0 = banner_h + r_idx * (hdr_h + rh + pad)
        d.rectangle([pad - 2, y0 - 2, pad + rw + 2, y0 + hdr_h + rh + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
        d.text((pad + 8, y0 + 8), title, font=f_hdr, fill=(35, 28, 26, 255))

        row_1x = Image.new("RGBA", (row_w_1x, row_h_1x), (0, 0, 0, 0))
        # Left 560 px = village grass + dirt path ground; right 320 px = city cobble ground
        for tx in range(0, 560, 240):
            row_1x.alpha_composite(patch_v.resize((240, row_h_1x), Image.Resampling.NEAREST), (tx, 0))
        for tx in range(560, row_w_1x, 240):
            row_1x.alpha_composite(patch_c.resize((240, row_h_1x), Image.Resampling.NEAREST), (tx, 0))

        # Divider line between Village and City reference zone
        rd = ImageDraw.Draw(row_1x)
        rd.rectangle([558, 0, 561, row_h_1x], fill=(54, 42, 36, 255))
        base_y = 198

        # Village slots
        slots = [
            ("house", 92, sprites["house"].width - 14),
            ("house_l", 248, sprites["house_l"].width - 18),
            ("blacksmith", 404, sprites["blacksmith"].width - 14),
        ]
        for k, cx, sw in slots:
            if with_shadow:
                add_ground_shadow(row_1x, cx, base_y - 2, sw, h=11, skew_x=6, alpha=84)
            paste_feet(row_1x, sprites[k], cx, base_y)

        # MC + Village Well
        add_ellipse_shadow(row_1x, 488, base_y, 7, 3, alpha=82)
        paste_feet(row_1x, refs["mc"], 488, base_y)
        add_ellipse_shadow(row_1x, 530, base_y, 18, 5, alpha=78)
        paste_feet(row_1x, refs["well"], 530, base_y)

        # Reference City buildings (2-story) right of divider
        add_ground_shadow(row_1x, 640, base_y - 2, 114, h=12, skew_x=7, alpha=84)
        paste_feet(row_1x, refs["city_t"], 640, base_y)
        add_ground_shadow(row_1x, 792, base_y - 2, 132, h=12, skew_x=7, alpha=84)
        paste_feet(row_1x, refs["city_w"], 792, base_y)

        out.alpha_composite(row_1x.resize((rw, rh), Image.Resampling.NEAREST), (pad, y0 + hdr_h))
        # Crisp annotations on row
        d.text((pad + 18, y0 + hdr_h + 6), "ZONA DESA (1 Lantai + MC + Sumur)", font=f_sub, fill=(40, 32, 24, 255))
        d.text((pad + 568 * scale, y0 + hdr_h + 6), "ACUAN BANGUNAN KOTA (2 Lantai — Tetap)", font=f_sub, fill=(40, 32, 24, 255))

    return out


def make_scene_sheet(
    old_map: dict[str, Image.Image],
    v1_map: dict[str, Image.Image],
    v2_map: dict[str, Image.Image],
    refs: dict[str, Image.Image],
) -> Image.Image:
    """Simulasi langsung Alun-Alun Desa Lumina: HouseArka + VillageWell + Blacksmith + MC."""
    # Crop actual Village Lumina plaza x=275..735 (460px), y=185..495 (310px) -> 2x zoom = 920x620 (HouseLastri fully visible!)
    crop_x, crop_y = 275, 185
    pw_1x, ph_1x = 460, 310
    scale = 2
    pw, ph = pw_1x * scale, ph_1x * scale
    pad = 16
    hdr_h = 36
    banner_h = 54
    total_w = pw + 2 * pad
    total_h = banner_h + 3 * (hdr_h + ph + pad) + 4

    plaza_bg = refs["gnd_v"].crop((crop_x, crop_y, crop_x + pw_1x, crop_y + ph_1x))
    out = Image.new("RGBA", (total_w, total_h), (242, 232, 211, 255))
    d = ImageDraw.Draw(out)
    f_big = load_font(21, bold=True)
    f_hdr = load_font(17, bold=True)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 13), "SIMULASI PLAZA DESA LUMINA — Rumah Arka + Rumah Warga + Sumur + Pandai Besi (Zoom 2x)", font=f_big, fill=(248, 238, 214, 255))

    panels = [
        ("SEKARANG — Bangunan Desa Terlihat 'Ngezoom' Memenuhi Layar", old_map, False),
        ("VERSI 1 — Rumah Lama Di-Unzoom (~0.74x) + Dibersihkan 48 Warna & Outline 1px", v1_map, True),
        ("VERSI 2 — Bangunan Desa Baru Mengikuti Gaya & Proporsi Bangunan Kota", v2_map, True),
    ]

    for idx, (label, sprites, with_shadow) in enumerate(panels):
        y0 = banner_h + idx * (hdr_h + ph + pad)
        d.rectangle([pad - 2, y0 - 2, pad + pw + 2, y0 + hdr_h + ph + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
        d.text((pad + 8, y0 + 7), label, font=f_hdr, fill=(35, 28, 26, 255))

        sc = plaza_bg.copy()
        # HouseLastri (flip_h) at (380, 308) -> local (105, 63) (only upper house preview above well)
        hl_spr = sprites["house"].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        lx, ly = 380 - crop_x, 308 - crop_y
        if with_shadow:
            add_ground_shadow(sc, lx, ly - 2, hl_spr.width - 14, 11, 6, 82)
        paste_feet(sc, hl_spr, lx, ly)

        # Tree beside well
        tx, ty = 588 - crop_x, 336 - crop_y
        add_ellipse_shadow(sc, tx, ty, 17, 5, 76)
        paste_feet(sc, refs["tree"], tx, ty)

        # VillageWell at (512, 368) -> local (237, 123)
        wx, wy = 512 - crop_x, 368 - crop_y
        add_ellipse_shadow(sc, wx, wy, 20, 5, 78)
        paste_feet(sc, refs["well"], wx, wy)

        # HouseArka (house_l flipped) at (372, 456) -> local (97, 211)
        ha_spr = sprites["house_l"].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        ax, ay = 372 - crop_x, 456 - crop_y
        if with_shadow:
            add_ground_shadow(sc, ax, ay - 2, ha_spr.width - 20, 12, 7, 86)
        paste_feet(sc, ha_spr, ax, ay)

        # Blacksmith at (640, 456) -> local (365, 211)
        bs_spr = sprites["blacksmith"]
        bx, by = 640 - crop_x, 456 - crop_y
        if with_shadow:
            add_ground_shadow(sc, bx, by - 2, bs_spr.width - 14, 12, 7, 86)
        paste_feet(sc, bs_spr, bx, by)

        # Bushes & MC in the central square
        sc.alpha_composite(refs["bush"], (164, 148))
        sc.alpha_composite(refs["grass"], (142, 198))
        mx, my = 512 - crop_x, 434 - crop_y
        add_ellipse_shadow(sc, mx, my, 8, 3, 84)
        paste_feet(sc, refs["mc"], mx, my)

        out.alpha_composite(sc.resize((pw, ph), Image.Resampling.NEAREST), (pad, y0 + hdr_h))
    return out


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)
    if not RAW_AI.exists():
        raise FileNotFoundError(f"Missing generated raw sheet: {RAW_AI}")

    refs = load_refs()
    ai_sheet = Image.open(RAW_AI).convert("RGBA")

    old_map = {k: Image.open(BLDG_DIR / OLD_FILES[k]).convert("RGBA") for k in ("house", "house_l", "blacksmith")}
    v1_map = {k: build_v1(k) for k in ("house", "house_l", "blacksmith")}
    v2_map = {k: build_v2(ai_sheet, k) for k in ("house", "house_l", "blacksmith")}

    for label, dmap in (("SEKARANG", old_map), ("VERSI_1", v1_map), ("VERSI_2", v2_map)):
        for k, im in dmap.items():
            if label != "SEKARANG":
                im.save(OUT_DIR / f"{label.lower()}_{k}.png")
            inspect_metrics(im, f"{label}_{k}")

    inspect_metrics(refs["city_t"], "REF_city_townhouse")
    inspect_metrics(refs["city_w"], "REF_city_wide")

    lineup = make_lineup_sheet(old_map, v1_map, v2_map, refs)
    scene = make_scene_sheet(old_map, v1_map, v2_map, refs)

    for fname, im in {
        "village_buildings_compare_lineup.png": lineup,
        "village_buildings_compare_scene.png": scene,
    }.items():
        p_prev = PREVIEWS_DIR / fname
        im.save(p_prev)
        shutil.copy2(p_prev, ARTIFACT_DIR / fname)
        print("SAVED:", p_prev, "->", im.size)


if __name__ == "__main__":
    main()

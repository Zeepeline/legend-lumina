#!/usr/bin/env python3
"""Mempersiapkan acuan, memproses tajam sejernih Kota, menyeragamkan warna atap,
dan merender preview Hybrid bangunan Desa Lumina dengan shadow kontur alas.

Perbaikan utama:
1. Crisp anti-blur pixel downscale + despeckle (pengganti LANCZOS agar sejernih sp_city_buildings_basic.png).
2. Penyeragaman 100% warna atap jerami emas (UNIFIED_THATCH_RAMP 6 warna) di seluruh bangunan Desa
   + konsistensi kaca jendela biru tua di house (0,0).
3. Shadow kontur alas nyata (add_footprint_shadow) menempel langsung ke pondasi/tong/tunggul paron
   + penyelarasan baseline pintu Blacksmith agar sejajar rumah lain.
4. Preview lineup, simulasi plaza nyata, dan closeup 3x vs Kota.
Tidak menyentuh folder godot/.
"""

from __future__ import annotations

import argparse
from pathlib import Path
import shutil

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

import build_village_compare as bvc

ROOT = Path(__file__).resolve().parents[2]
DIR = Path(__file__).resolve().parent
SRC_DIR = DIR / "source"
OUT_DIR = DIR / "out"
PREVIEWS_DIR = ROOT / "docs" / "previews"
ARTIFACT_DIR = Path("/Users/herlambang/.gemini/antigravity/brain/b36536c8-fe55-4913-998c-6b9aaf26932a")
BLDG_DIR = ROOT / "godot" / "assets" / "art" / "buildings"

REF_SHEET_PATH = SRC_DIR / "v1_bodies_ref_2x2.png"
RAW_HYBRID_SHEET = SRC_DIR / "village_hybrid_2x2_ai.png"
SOLO_HOUSE_L_PATH = SRC_DIR / "village_hybrid_house_l_solo.png"
SOLO_BLACKSMITH_PATH = SRC_DIR / "village_hybrid_blacksmith_solo.png"
SOLO_HOUSE_PATH = SRC_DIR / "village_hybrid_house_solo.png"

TARGETS_HYBRID: dict[str, tuple[int, int]] = {
    "house": (110, 106),
    "house_l": (130, 118),
    "blacksmith": (122, 114),
    "house_gable": (110, 112),
}

HYBRID_QUADRANTS: dict[str, tuple[int, int]] = {
    "house": (0, 0),
    "house_l": (1, 0),
    "blacksmith": (0, 1),
    "house_gable": (1, 1),
}

# Tangga 6 warna jerami emas hangat seragam untuk 100% bangunan Desa
UNIFIED_THATCH_RAMP: list[tuple[int, int, int]] = [
    (142, 87, 34),   # #8E5722 bayangan tritisan dalam
    (180, 115, 42),  # #B4732A bayangan lapisan jerami
    (214, 148, 56),  # #D69438 emas jerami inti
    (235, 179, 74),  # #EBB34A emas hangat terang
    (245, 202, 98),  # #F5CA62 sorotan matahari hangat
    (250, 220, 126), # #FADC7E puncak bubungan cerah (emas bukan pucat)
]

# Proporsi kumulatif target tiap tingkat warna atap agar kecerahan antar rumah Desa 100% seragam
THATCH_CDF_TARGETS: list[float] = [0.09, 0.21, 0.44, 0.72, 0.90]

# Kaca jendela biru tua selaras Kota & blacksmith/house_l
WINDOW_BLUE_DARK: tuple[int, int, int] = (42, 62, 88)
WINDOW_BLUE_LIGHT: tuple[int, int, int] = (58, 84, 114)

NON_ROOF_COLORS = 38


def prep_v1_reference_sheet() -> Path:
    """Susun lembar acuan 2x2 1024x1024 dari sprite Versi 1 di atas #FF00FF polos."""
    SRC_DIR.mkdir(parents=True, exist_ok=True)
    slots: list[tuple[int, int, str]] = [
        (0, 0, "versi_1_house.png"),
        (1, 0, "versi_1_house_l.png"),
        (0, 1, "versi_1_blacksmith.png"),
        (1, 1, "versi_1_house.png"),
    ]
    canvas = Image.new("RGBA", (1024, 1024), (255, 0, 255, 255))
    for col, row, fname in slots:
        spr_path = OUT_DIR / fname
        if not spr_path.exists():
            raise FileNotFoundError(f"Sprite Versi 1 tidak ditemukan: {spr_path}")
        spr = Image.open(spr_path).convert("RGBA")
        up = spr.resize((spr.width * 3, spr.height * 3), Image.Resampling.NEAREST)
        qx0, qy0 = col * 512, row * 512
        ox = qx0 + (512 - up.width) // 2
        oy = qy0 + (512 - up.height) // 2
        canvas.alpha_composite(up, (ox, oy))
    canvas.convert("RGB").save(REF_SHEET_PATH)
    print(f"SAVED V1 REF SHEET: {REF_SHEET_PATH} ({canvas.size[0]}x{canvas.size[1]})")
    return REF_SHEET_PATH


def extract_quadrant_components(sheet: Image.Image) -> dict[str, Image.Image]:
    """Ekstrak tiap bangunan dari grid 2x2 tanpa garis pembagi agar sisi kanan/atas tidak terpotong."""
    clean_full = bvc.remove_magenta_bg(sheet)
    cw, ch = sheet.width // 2, sheet.height // 2
    out: dict[str, Image.Image] = {}
    for key, (col, row) in HYBRID_QUADRANTS.items():
        x0 = max(0, col * cw - (8 if col == 1 else 0))
        y0 = max(0, row * ch - (8 if row == 1 else 0))
        x1 = min(sheet.width, (col + 1) * cw + (8 if col == 0 else 0))
        y1 = min(sheet.height, (row + 1) * ch + (8 if row == 0 else 0))
        sub = clean_full.crop((x0, y0, x1, y1))
        s_arr = np.array(sub)
        sa = s_arr[:, :, 3] > 128
        lbl, n_comp = ndimage.label(sa)
        if n_comp > 0:
            best_i = 0
            best_score = -1.0
            target_cx = cw // 2 if col == 0 else cw // 2 + 8
            target_cy = ch // 2 if row == 0 else ch // 2 + 8
            for i in range(1, n_comp + 1):
                ys, xs = np.where(lbl == i)
                if len(xs) < 2000:
                    continue
                cx_m = float(np.mean(xs))
                cy_m = float(np.mean(ys))
                dist = abs(cx_m - target_cx) + abs(cy_m - target_cy)
                score = float(len(xs)) - dist * 25.0
                if score > best_score:
                    best_score = score
                    best_i = i
            if best_i > 0:
                s_arr[lbl != best_i] = (0, 0, 0, 0)
        kept = Image.fromarray(s_arr, "RGBA")
        bb = kept.getchannel("A").getbbox()
        out[key] = kept.crop(bb) if bb is not None else sub
    return out


def _preclean_jpeg_flat(arr: np.ndarray) -> np.ndarray:
    """Kurangi bintik kompresi JPEG pada bidang datar bervariansi rendah tanpa memburamkan garis."""
    rgb = arr[:, :, :3].astype(np.int32)
    alpha = arr[:, :, 3] > 128
    h, w = alpha.shape
    lum = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]

    # Cek beda maksimum dengan 4 tetangga langsung
    pad_rgb = np.pad(rgb, ((1, 1), (1, 1), (0, 0)), mode="edge")
    d_max = np.maximum.reduce([
        np.abs(rgb - pad_rgb[:-2, 1:-1]).max(axis=2),
        np.abs(rgb - pad_rgb[2:, 1:-1]).max(axis=2),
        np.abs(rgb - pad_rgb[1:-1, :-2]).max(axis=2),
        np.abs(rgb - pad_rgb[1:-1, 2:]).max(axis=2),
    ])

    flat_zone = alpha & (lum >= 92) & (d_max <= 26)
    med = np.stack([ndimage.median_filter(rgb[:, :, c], size=3) for c in range(3)], axis=2)

    out = arr.copy()
    # Pastikan area tetangga ikut opaque sebelum pakai median
    pad_a = np.pad(alpha, 1, constant_values=False)
    all_nbr_a = pad_a[:-2, 1:-1] & pad_a[2:, 1:-1] & pad_a[1:-1, :-2] & pad_a[1:-1, 2:]
    use_med = flat_zone & all_nbr_a
    out[use_med, :3] = np.clip(med[use_med], 0, 255).astype(np.uint8)
    return out


def _pick_medoid(pts: np.ndarray) -> np.ndarray:
    """Pilih piksel perwakilan paling representatif (tanpa merata-rata warna beda klaster)."""
    if len(pts) == 1:
        return pts[0]
    med = np.median(pts, axis=0)
    dists = np.sum(np.abs(pts.astype(np.int32) - med), axis=1)
    return pts[int(np.argmin(dists))]


def crisp_pixel_downscale(clean_rgba: Image.Image, target: tuple[int, int]) -> Image.Image:
    """Perkecil sprite resolusi sumber ke piksel 1:1 secara tajam (ink-aware + dominant medoid, nol LANCZOS AA)."""
    bb = clean_rgba.getchannel("A").getbbox()
    if bb is None:
        raise RuntimeError("Empty sprite in crisp_pixel_downscale")
    cropped = clean_rgba.crop(bb)
    arr = _preclean_jpeg_flat(np.array(cropped.convert("RGBA")))
    sh, sw = arr.shape[:2]

    scale = min((target[0] - 2) / sw, (target[1] - 2) / sh)
    nw = max(2, int(round(sw * scale)))
    nh = max(2, int(round(sh * scale)))

    out = np.zeros((nh, nw, 4), dtype=np.uint8)
    alpha = arr[:, :, 3] > 140
    rgb = arr[:, :, :3]
    lum_full = 0.299 * rgb[:, :, 0].astype(np.float32) + 0.587 * rgb[:, :, 1].astype(np.float32) + 0.114 * rgb[:, :, 2].astype(np.float32)

    for oy in range(nh):
        y0 = int(np.floor(oy / scale))
        y1 = min(sh, max(y0 + 1, int(np.ceil((oy + 1) / scale))))
        for ox in range(nw):
            x0 = int(np.floor(ox / scale))
            x1 = min(sw, max(x0 + 1, int(np.ceil((ox + 1) / scale))))

            w_a = alpha[y0:y1, x0:x1]
            total_cell = w_a.size
            op_count = int(np.sum(w_a))
            if op_count * 2 < total_cell:
                continue

            pts = rgb[y0:y1, x0:x1][w_a]
            # Buang pinggiran magenta tersisa bila ada di dalam sel
            pts_i = pts.astype(np.int32)
            not_mag = ~((pts_i[:, 0] - pts_i[:, 1] > 40) & (pts_i[:, 2] - pts_i[:, 1] > 40) & (np.abs(pts_i[:, 0] - pts_i[:, 2]) < 70))
            if np.any(not_mag):
                pts = pts[not_mag]
                pts_i = pts.astype(np.int32)
            lums = lum_full[y0:y1, x0:x1][w_a]
            if np.any(not_mag):
                lums = lums[not_mag]

            n_op = len(pts)
            # Jaga garis gelap internal & tepi keras tetap tajam tanpa bercampur dinding krem!
            dark_mask = lums < 90.0
            dark_count = int(np.sum(dark_mask))
            contrast = float(np.max(lums) - np.min(lums)) if n_op > 1 else 0.0
            if dark_count > 0 and (dark_count / n_op >= 0.27 or (contrast > 78.0 and dark_count / n_op >= 0.22)):
                chosen = _pick_medoid(pts[dark_mask])
            else:
                # Cari klaster warna dominan (radius L1 <= 40) agar tidak mengaburkan batas bahan berbeda
                if n_op <= 2:
                    chosen = _pick_medoid(pts)
                else:
                    dists_mat = np.sum(np.abs(pts_i[:, None, :] - pts_i[None, :, :]), axis=2)
                    in_cluster = dists_mat <= 42
                    counts = np.sum(in_cluster, axis=1)
                    best_anchor = int(np.argmax(counts))
                    cluster_pts = pts[in_cluster[best_anchor]]
                    chosen = _pick_medoid(cluster_pts)

            out[oy, ox, :3] = chosen
            out[oy, ox, 3] = 255

    # Bersihkan sisa pinggiran magenta 1 px pada tepi luar
    mask = out[:, :, 3] > 0
    r = out[:, :, 0].astype(np.int32)
    g = out[:, :, 1].astype(np.int32)
    b = out[:, :, 2].astype(np.int32)
    pad_m = np.pad(mask, 1, constant_values=False)
    rim = mask & (~(pad_m[:-2, 1:-1] & pad_m[2:, 1:-1] & pad_m[1:-1, :-2] & pad_m[1:-1, 2:]))
    bad_mag = rim & ((r - g) > 35) & ((b - g) > 35) & (np.abs(r - b) < 70)
    out[bad_mag] = (0, 0, 0, 0)
    return bvc.keep_significant_components(Image.fromarray(out, "RGBA"), min_ratio=0.01)


def unify_thatch_roof_palette(arr: np.ndarray, key: str) -> tuple[np.ndarray, np.ndarray]:
    """Deteksi atap jerami secara presisi dan petakan 100% ke UNIFIED_THATCH_RAMP."""
    h, w = arr.shape[:2]
    a = arr[:, :, 3] > 200
    rgb = arr[:, :, :3].astype(np.int32)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    lum = 0.299 * r + 0.587 * g + 0.114 * b

    yy, xx = np.mgrid[0:h, 0:w]
    yn = yy / float(h)
    xn = xx / float(w)

    # Zona geometris kandidat atap (kecualikan ruang dinding segitiga gable, tungku api blacksmith, kayu bakar)
    if key == "house":
        zone = yn <= 0.525
    elif key == "house_l":
        # Kecualikan segitiga papan dinding sayap kiri (puncak ~0.275), dinding sayap kanan (kanan tepi gable), & kayu bakar
        not_left_gable = ~((xn >= 0.16) & (xn <= 0.52) & (yn >= 0.275 + np.abs(xn - 0.345) * 1.15))
        not_right_wall = ~((xn >= 0.595) & (yn >= 0.44))
        zone = (yn <= 0.595) & not_left_gable & not_right_wall
    elif key == "blacksmith":
        # Kecualikan segitiga gable krem-kayu kiri & area bengkel/api/tungku kanan bawah
        not_left_gable = ~((xn >= 0.14) & (xn <= 0.55) & (yn >= 0.175 + np.abs(xn - 0.34) * 0.88))
        not_lower_wall = ~((xn <= 0.625) & (yn >= 0.51))
        not_forge_bay = ~((xn > 0.54) & (yn >= 0.61))
        # Kecualikan api oranye terang
        not_fire = ~((r > 200) & (g < 145) & ((r - g) > 65))
        zone = (yn <= 0.615) & not_left_gable & not_lower_wall & not_forge_bay & not_fire
    else:  # house_gable
        not_gable = ~((xn >= 0.14) & (xn <= 0.86) & (yn >= 0.20 + np.abs(xn - 0.50) * 0.86))
        zone = (yn <= 0.59) & not_gable

    # Kandidat inti warna jerami keemasan
    core_straw = (
        a
        & zone
        & (lum >= 92.0)
        & (r >= 126)
        & (g >= 86)
        & ((r - b) >= 48)
        & ((g - b) >= 20)
        & (r >= g - 8)
    )
    # Sorotan jerami sangat terang di bubungan atas
    bright_straw = (
        a
        & zone
        & (lum >= 176.0)
        & (r >= 204)
        & (g >= 174)
        & ((r - b) >= 30)
        & ((g - b) >= 18)
    )

    core_dil = ndimage.binary_dilation(core_straw, iterations=3)
    roof_mask = core_straw | (bright_straw & core_dil)

    # Tutup lubang kecil 1 px di dalam atap jerami
    filled = ndimage.binary_closing(roof_mask, structure=np.ones((3, 3), dtype=bool))
    allow_fill = a & zone & (lum >= 96.0) & ((r - b) >= 34) & ((g - b) >= 14)
    roof_mask = roof_mask | (filled & allow_fill)

    # Buang pulau liar kecil < 25 px di luar massa utama atap
    lbl, n_c = ndimage.label(roof_mask)
    if n_c > 0:
        keep = np.zeros_like(roof_mask)
        for i in range(1, n_c + 1):
            cnt = int(np.sum(lbl == i))
            if cnt >= 25:
                keep |= (lbl == i)
        roof_mask = keep

    out = arr.copy()
    if np.any(roof_mask):
        # Samakan distribusi kecerahan atap lintas bangunan memakai peringkat kuantil (CDF matching)
        # agar ketiga rumah Desa benar-benar satu warna & keterbacaan tekstur yang sama
        r_lums = lum[roof_mask]
        order = np.argsort(r_lums, kind="mergesort")
        ranks = np.empty_like(order, dtype=np.float32)
        ranks[order] = np.linspace(0.0, 1.0, len(r_lums), dtype=np.float32)

        idx_vec = np.zeros(len(r_lums), dtype=np.int32)
        for thr in THATCH_CDF_TARGETS:
            idx_vec += (ranks >= thr).astype(np.int32)

        ramp = np.array(UNIFIED_THATCH_RAMP, dtype=np.uint8)
        out[roof_mask, :3] = ramp[idx_vec]

    return out, roof_mask


def harmonize_window_blue_all(arr: np.ndarray, key: str, roof_mask: np.ndarray) -> np.ndarray:
    """Samakan seluruh kaca jendela bangunan Desa ke biru slate konsisten Kota."""
    h, w = arr.shape[:2]
    out = arr.copy()
    rgb = out[:, :, :3].astype(np.int32)
    r, g, b = rgb[:, :, 0], rgb[:, :, 1], rgb[:, :, 2]
    lum = 0.299 * r + 0.587 * g + 0.114 * b
    chroma = np.maximum.reduce([r, g, b]) - np.minimum.reduce([r, g, b])
    yy, xx = np.mgrid[0:h, 0:w]
    yn = yy / float(h)
    xn = xx / float(w)

    if key == "house" or key == "house_gable":
        y_lo = 0.58 if key == "house" else 0.59
        win_box = (xn >= 0.61) & (xn <= 0.85) & (yn >= y_lo) & (yn <= 0.80)
        glass = win_box & (~roof_mask) & (out[:, :, 3] > 200) & (lum >= 42.0) & (lum <= 122.0) & (chroma <= 28) & ~((g > r + 4) & (g > b + 4))
    elif key == "house_l":
        w1 = (xn >= 0.40) & (xn <= 0.54) & (yn >= 0.69) & (yn <= 0.84)
        w2 = (xn >= 0.60) & (xn <= 0.95) & (yn >= 0.49) & (yn <= 0.69)
        win_box = w1 | w2
        glass = win_box & (~roof_mask) & (out[:, :, 3] > 200) & (lum >= 32.0) & (lum <= 110.0) & (b >= r - 2) & ~((g > r + 4) & (g > b + 4))
    else:  # blacksmith
        win_box = (xn >= 0.37) & (xn <= 0.56) & (yn >= 0.59) & (yn <= 0.80)
        glass = win_box & (~roof_mask) & (out[:, :, 3] > 200) & (lum >= 35.0) & (lum <= 112.0) & (b >= r - 2)

    dark_glass = glass & (lum < 72.0)
    light_glass = glass & (lum >= 72.0)
    out[dark_glass, :3] = WINDOW_BLUE_DARK
    out[light_glass, :3] = WINDOW_BLUE_LIGHT
    return out


def despeckle_isolated_interior(arr: np.ndarray) -> np.ndarray:
    """Haluskan hanya bintik piksel interior terisolasi non-ink yang dikelilingi >= 3 tetangga sewarna."""
    out = arr.copy()
    rgb = out[:, :, :3].astype(np.int32)
    a = out[:, :, 3] > 200
    h, w = a.shape
    lum = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]

    for y in range(1, h - 1):
        for x in range(1, w - 1):
            if not (a[y, x] and a[y - 1, x] and a[y + 1, x] and a[y, x - 1] and a[y, x + 1]):
                continue
            nbrs = [rgb[y - 1, x], rgb[y + 1, x], rgb[y, x - 1], rgb[y, x + 1]]
            nbr_lums = [lum[y - 1, x], lum[y + 1, x], lum[y, x - 1], lum[y, x + 1]]
            c = rgb[y, x]
            # Pastikan berbeda jelas dari semua 4 tetangga (isolated speckle)
            if all(np.any(c != nb) for nb in nbrs):
                # Jangan hapus garis gelap ink atau sorotan tajam kecil seperti mata lampu/bunga
                if lum[y, x] < min(nbr_lums) - 22.0:
                    continue
                # Cek apakah >= 3 tetangga punya warna sangat berdekatan (L1 <= 26)
                counts = [sum(int(np.sum(np.abs(nb1 - nb2))) <= 26 for nb2 in nbrs) for nb1 in nbrs]
                mx = max(counts)
                if mx >= 3:
                    best_nb = nbrs[counts.index(mx)]
                    out[y, x, :3] = best_nb.astype(np.uint8)
    return out


def finalize_crisp_hybrid(clean_rgba: Image.Image, target: tuple[int, int], key: str) -> Image.Image:
    """Pipeline lengkap: crisp anti-AA downscale -> seragamkan atap -> kuantisasi non-atap bersih -> outline 1px #2E1E22 -> despeckle."""
    down = crisp_pixel_downscale(clean_rgba, target)
    arr = np.array(down)
    nh, nw = arr.shape[:2]
    mask = arr[:, :, 3] > 0

    arr, roof_mask = unify_thatch_roof_palette(arr, key)
    arr = harmonize_window_blue_all(arr, key, roof_mask)

    # Kuantisasi HANYA piksel non-atap agar slot palet penuh menjaga ketajaman kayu/dinding/batu & warna atap tetap terkunci!
    non_roof = mask & (~roof_mask)
    if np.any(non_roof):
        # Ambil semua piksel non-atap lalu buat citra 1D/2D ringkas untuk dikuantisasi bersih tanpa gangguan jerami
        nr_pts = arr[non_roof, :3]
        side = int(np.ceil(np.sqrt(len(nr_pts))))
        pad_len = side * side - len(nr_pts)
        padded = np.vstack([nr_pts, np.repeat(nr_pts[:1], pad_len, axis=0)]) if pad_len > 0 else nr_pts
        strip_im = Image.fromarray(padded.reshape(side, side, 3), "RGB")
        q_strip = strip_im.quantize(
            colors=NON_ROOF_COLORS,
            method=Image.Quantize.FASTOCTREE,
            dither=Image.Dither.NONE,
        ).convert("RGB")
        q_pts = np.array(q_strip).reshape(-1, 3)[: len(nr_pts)]
        arr[non_roof, :3] = q_pts

    # Hindari piksel #000000 di dalam sprite
    rgb = arr[:, :, :3]
    too_dark = mask & (rgb[:, :, 0] < 16) & (rgb[:, :, 1] < 14) & (rgb[:, :, 2] < 18)
    arr[too_dark, :3] = (34, 24, 24)
    arr[~mask] = (0, 0, 0, 0)

    # Tambah kanvas genap + outline 1px #2E1E22 konsisten bangunan Kota
    canvas_w = nw + 2 + ((nw + 2) % 2)
    canvas_h = nh + 2 + ((nh + 2) % 2)
    canvas = np.zeros((canvas_h, canvas_w, 4), dtype=np.uint8)
    ox = (canvas_w - nw) // 2
    oy = canvas_h - nh - 1
    canvas[oy : oy + nh, ox : ox + nw] = arr

    canvas = despeckle_isolated_interior(canvas)

    opaque = canvas[:, :, 3] > 0
    pad = np.pad(opaque, 1, constant_values=False)
    adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    outline = (~opaque) & adj
    canvas[outline] = (46, 30, 34, 255)  # #2E1E22

    return bvc.keep_significant_components(Image.fromarray(canvas, "RGBA"), min_ratio=0.01)


def add_footprint_shadow(canvas: Image.Image, spr: Image.Image, cx: int, base_y: int) -> None:
    """Gambar bayangan kontak & jatuh yang menempel persis mengikuti kontur alas sprite nyata."""
    arr = np.array(spr.convert("RGBA"))
    sh, sw = arr.shape[:2]
    alpha = arr[:, :, 3] > 128

    px = cx - sw // 2
    py = base_y - sh

    # Abaikan overhang atap di separuh atas agar hanya memindai dasar dinding, tong, kayu bakar, paron & sayap belakang
    y_start = int(sh * 0.55)
    y_bot = np.full(sw, -1, dtype=np.int32)
    for x in range(sw):
        ys = np.where(alpha[y_start:, x])[0]
        if len(ys) > 0:
            y_bot[x] = y_start + int(ys[-1])

    # Haluskan sedikit loncatan 1 px di kaki agar bayangan alas rapi
    valid = y_bot >= 0
    # Buang kolom terisolasi 1 px (ujung tepi outline paling luar agar tepi shadow membulat halus)
    ov = Image.new("RGBA", canvas.size, (0, 0, 0, 0))
    ov_arr = np.zeros((canvas.height, canvas.width, 4), dtype=np.uint8)

    shadow_rgb = (22, 18, 24)
    # 1. Soft drop shadow (+1..+2px ke kanan mengikuti arah cahaya kiri-atas, turun 2..4 px di bawah alas)
    layers: list[tuple[int, int, int, int]] = [
        # (dy, dx_shift, inset_edge, alpha)
        (4, 2, 2, 26),
        (3, 2, 1, 44),
        (2, 1, 1, 60),
        (1, 0, 0, 88),  # 2. Tight contact AO line tepat di bawah kaki alas
    ]
    for dy, dx_shift, inset, al in layers:
        for x in range(sw):
            if not valid[x]:
                continue
            # Periksa apakah kolom ini termasuk di dalam inset kontinen horizontal
            if inset > 0:
                ok_l = all(0 <= x - k and valid[x - k] and abs(int(y_bot[x - k]) - int(y_bot[x])) <= 5 for k in range(1, inset + 1))
                ok_r = all(x + k < sw and valid[x + k] and abs(int(y_bot[x + k]) - int(y_bot[x])) <= 5 for k in range(1, inset + 1))
                if not (ok_l or ok_r):
                    continue
                # Jika tepi luar pulau alas, mundurkan 1 px agar sudut shadow rapi membulat
                edge_l = x == 0 or not valid[x - 1]
                edge_r = x == sw - 1 or not valid[x + 1]
                if edge_l or edge_r:
                    continue
            tx = px + x + dx_shift
            ty = py + int(y_bot[x]) + dy
            if 0 <= tx < canvas.width and 0 <= ty < canvas.height:
                if al > ov_arr[ty, tx, 3]:
                    ov_arr[ty, tx] = (*shadow_rgb, al)

    ov = Image.fromarray(ov_arr, "RGBA")
    canvas.alpha_composite(ov)


def _smith_y_offset(key: str, foot_align: bool = True) -> int:
    """Sejajarkan garis batu pintu pandai besi dengan rumah lain (tunggul paron turun sedikit di depan teras)."""
    if foot_align and key == "blacksmith":
        return 6
    return 0


def load_hybrid_refs() -> dict[str, Image.Image]:
    """Muat referensi lingkungan plus crop S_idle[0] utuh untuk MC outlander_m_v7."""
    refs = bvc.load_refs()
    sh = Image.open(ROOT / "godot/assets/rig/outlander_m_v7/sheet.png").convert("RGBA")
    mc = sh.crop((1, 1, 23, 44))
    bb = mc.getbbox()
    refs["mc"] = mc.crop(bb) if bb is not None else mc
    return refs


def make_hybrid_lineup_sheet(
    old_map: dict[str, Image.Image],
    v1_map: dict[str, Image.Image],
    hyb_map: dict[str, Image.Image],
    refs: dict[str, Image.Image],
) -> Image.Image:
    """Buat sheet lineup 3 baris: SEKARANG vs VERSI 1 vs HYBRID Tajam + Shadow Kontur."""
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
    f_big = bvc.load_font(20, bold=True)
    f_hdr = bvc.load_font(16, bold=True)
    f_sub = bvc.load_font(12, bold=False)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text(
        (pad, 14),
        "PREVIEW HYBRID TAJAM — Sejernih Kota + Atap Emas Seragam + Shadow Kontur Alas (Zoom 2x)",
        font=f_big,
        fill=(248, 238, 214, 255),
    )

    rows = [
        ("SEKARANG — Rumah Desa Lama (146–172 px, 11k–13k warna blur, terlalu ngezoom vs Kota)", old_map, False),
        ("VERSI 1 — Unzoom LANCZOS + Shadow Lama (terlihat lebih buram & shadow melayang di sayap kanan)", v1_map, False),
        ("HYBRID TAJAM — Crisp Downscale + Atap Emas 100% Seragam + Shadow Kontur Alas + Kaca Biru", hyb_map, True),
    ]

    patch_v = refs["gnd_v"].crop((768, 80, 768 + 240, 80 + 176))
    patch_c = refs["gnd_c"].crop((976, 176, 976 + 240, 176 + 196))

    for r_idx, (title, sprites, is_hybrid) in enumerate(rows):
        y0 = banner_h + r_idx * (hdr_h + rh + pad)
        d.rectangle([pad - 2, y0 - 2, pad + rw + 2, y0 + hdr_h + rh + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
        d.text((pad + 8, y0 + 8), title, font=f_hdr, fill=(35, 28, 26, 255))

        row_1x = Image.new("RGBA", (row_w_1x, row_h_1x), (0, 0, 0, 0))
        for tx in range(0, 560, 240):
            row_1x.alpha_composite(patch_v.resize((240, row_h_1x), Image.Resampling.NEAREST), (tx, 0))
        for tx in range(560, row_w_1x, 240):
            row_1x.alpha_composite(patch_c.resize((240, row_h_1x), Image.Resampling.NEAREST), (tx, 0))

        rd = ImageDraw.Draw(row_1x)
        rd.rectangle([558, 0, 561, row_h_1x], fill=(54, 42, 36, 255))
        base_y = 196

        slots = [
            ("house", 92),
            ("house_l", 248),
            ("blacksmith", 404),
        ]
        for k, cx in slots:
            spr = sprites[k]
            by = base_y + (_smith_y_offset(k, True) if is_hybrid else 0)
            if r_idx == 1:
                bvc.add_ground_shadow(row_1x, cx, base_y - 2, spr.width - (18 if k == "house_l" else 14), h=11, skew_x=6, alpha=84)
            elif is_hybrid:
                add_footprint_shadow(row_1x, spr, cx, by)
            bvc.paste_feet(row_1x, spr, cx, by)

        bvc.add_ellipse_shadow(row_1x, 488, base_y, 7, 3, alpha=82)
        bvc.paste_feet(row_1x, refs["mc"], 488, base_y)
        bvc.add_ellipse_shadow(row_1x, 530, base_y, 18, 5, alpha=78)
        bvc.paste_feet(row_1x, refs["well"], 530, base_y)

        # Terapkan add_footprint_shadow yang konsisten ke bangunan Kota acuan
        add_footprint_shadow(row_1x, refs["city_t"], 640, base_y)
        bvc.paste_feet(row_1x, refs["city_t"], 640, base_y)
        add_footprint_shadow(row_1x, refs["city_w"], 792, base_y)
        bvc.paste_feet(row_1x, refs["city_w"], 792, base_y)

        out.alpha_composite(row_1x.resize((rw, rh), Image.Resampling.NEAREST), (pad, y0 + hdr_h))
        d.text((pad + 18, y0 + hdr_h + 6), "ZONA DESA (1 Lantai + MC + Sumur)", font=f_sub, fill=(40, 32, 24, 255))
        d.text((pad + 568 * scale, y0 + hdr_h + 6), "ACUAN BANGUNAN KOTA (2 Lantai — Tetap)", font=f_sub, fill=(40, 32, 24, 255))

    return out


def make_hybrid_scene_sheet(
    old_map: dict[str, Image.Image],
    v1_map: dict[str, Image.Image],
    hyb_map: dict[str, Image.Image],
    refs: dict[str, Image.Image],
) -> Image.Image:
    """Simulasi langsung Alun-Alun Desa Lumina: SEKARANG vs VERSI 1 vs HYBRID TAJAM."""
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
    f_big = bvc.load_font(20, bold=True)
    f_hdr = bvc.load_font(16, bold=True)

    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 14), "SIMULASI PLAZA DESA LUMINA — SEKARANG vs VERSI 1 vs HYBRID TAJAM (Zoom 2x)", font=f_big, fill=(248, 238, 214, 255))

    panels = [
        ("SEKARANG — Bangunan Desa Lama Terlihat Ngezoom", old_map, False),
        ("VERSI 1 — LANCZOS + Shadow Lama (shadow hijau melayang di sayap terangkat)", v1_map, False),
        ("HYBRID TAJAM — Crisp Kota + Atap Emas Seragam + Shadow Menempel Kontur Alas", hyb_map, True),
    ]

    for idx, (label, sprites, is_hybrid) in enumerate(panels):
        y0 = banner_h + idx * (hdr_h + ph + pad)
        d.rectangle([pad - 2, y0 - 2, pad + pw + 2, y0 + hdr_h + ph + 2], fill=(250, 244, 232, 255), outline=(84, 58, 42, 255), width=2)
        d.text((pad + 8, y0 + 8), label, font=f_hdr, fill=(35, 28, 26, 255))

        sc = plaza_bg.copy()
        hl_spr = sprites["house"].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        lx, ly = 380 - crop_x, 308 - crop_y
        if idx == 1:
            bvc.add_ground_shadow(sc, lx, ly - 2, hl_spr.width - 14, 11, 6, 82)
        elif is_hybrid:
            add_footprint_shadow(sc, hl_spr, lx, ly)
        bvc.paste_feet(sc, hl_spr, lx, ly)

        tx, ty = 588 - crop_x, 336 - crop_y
        bvc.add_ellipse_shadow(sc, tx, ty, 17, 5, 76)
        bvc.paste_feet(sc, refs["tree"], tx, ty)

        wx, wy = 512 - crop_x, 368 - crop_y
        bvc.add_ellipse_shadow(sc, wx, wy, 20, 5, 78)
        bvc.paste_feet(sc, refs["well"], wx, wy)

        ha_spr = sprites["house_l"].transpose(Image.Transpose.FLIP_LEFT_RIGHT)
        ax, ay = 372 - crop_x, 456 - crop_y
        if idx == 1:
            bvc.add_ground_shadow(sc, ax, ay - 2, ha_spr.width - 20, 12, 7, 86)
        elif is_hybrid:
            add_footprint_shadow(sc, ha_spr, ax, ay)
        bvc.paste_feet(sc, ha_spr, ax, ay)

        bs_spr = sprites["blacksmith"]
        bx, by = 640 - crop_x, 456 - crop_y + (_smith_y_offset("blacksmith", True) if is_hybrid else 0)
        if idx == 1:
            bvc.add_ground_shadow(sc, bx, by - 2, bs_spr.width - 14, 12, 7, 86)
        elif is_hybrid:
            add_footprint_shadow(sc, bs_spr, bx, by)
        bvc.paste_feet(sc, bs_spr, bx, by)

        sc.alpha_composite(refs["bush"], (164, 148))
        sc.alpha_composite(refs["grass"], (142, 198))
        mx, my = 512 - crop_x, 434 - crop_y
        bvc.add_ellipse_shadow(sc, mx, my, 8, 3, 84)
        bvc.paste_feet(sc, refs["mc"], mx, my)

        out.alpha_composite(sc.resize((pw, ph), Image.Resampling.NEAREST), (pad, y0 + hdr_h))
    return out


def make_hybrid_closeup_sheet(
    hyb_map: dict[str, Image.Image],
    refs: dict[str, Image.Image],
) -> Image.Image:
    """Buat preview closeup 3x berdampingan antara 3 bangunan Hybrid Desa & Kota acuan."""
    w1x, h1x = 528, 212
    scale = 3
    cw, ch = w1x * scale, h1x * scale
    pad = 16
    banner_h = 52
    total_w = cw + 2 * pad
    total_h = banner_h + ch + pad

    out = Image.new("RGBA", (total_w, total_h), (242, 232, 211, 255))
    d = ImageDraw.Draw(out)
    f_big = bvc.load_font(20, bold=True)
    f_sub = bvc.load_font(14, bold=True)
    d.rectangle([0, 0, total_w, banner_h - 4], fill=(46, 72, 82, 255))
    d.text((pad, 13), "CLOSEUP 3x — Kejernihan Piksel, Warna Atap Emas Seragam, & Shadow Kontur vs Kota", font=f_big, fill=(248, 238, 214, 255))

    scene_1x = Image.new("RGBA", (w1x, h1x), (0, 0, 0, 0))
    patch_v = refs["gnd_v"].crop((768, 80, 768 + 240, 80 + 176)).resize((240, h1x), Image.Resampling.NEAREST)
    patch_c = refs["gnd_c"].crop((976, 176, 976 + 240, 176 + 196)).resize((240, h1x), Image.Resampling.NEAREST)
    scene_1x.alpha_composite(patch_v, (0, 0))
    scene_1x.alpha_composite(patch_v, (150, 0))
    scene_1x.alpha_composite(patch_c, (386, 0))
    ImageDraw.Draw(scene_1x).rectangle([384, 0, 386, h1x], fill=(54, 42, 36, 255))

    base_y = 192
    items: list[tuple[str, Image.Image, int, int]] = [
        ("house", hyb_map["house"], 62, 0),
        ("house_l", hyb_map["house_l"], 188, 0),
        ("blacksmith", hyb_map["blacksmith"], 320, 6),
        ("city_t", refs["city_t"], 458, 0),
    ]
    for _lbl, spr, cx, yoff in items:
        add_footprint_shadow(scene_1x, spr, cx, base_y + yoff)
        bvc.paste_feet(scene_1x, spr, cx, base_y + yoff)

    d.rectangle([pad - 2, banner_h - 2, pad + cw + 2, banner_h + ch + 2], outline=(84, 58, 42, 255), width=2)
    out.alpha_composite(scene_1x.resize((cw, ch), Image.Resampling.NEAREST), (pad, banner_h))
    d.text((pad + 14, banner_h + 8), "DESA: Rumah Warga + Rumah Arka (L) + Pandai Besi", font=f_sub, fill=(38, 28, 24, 255))
    d.text((pad + 394 * scale, banner_h + 8), "KOTA ACUAN", font=f_sub, fill=(38, 28, 24, 255))
    return out


def inspect_sharpness_and_roof(im: Image.Image, name: str) -> None:
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3] > 200
    rgb = arr[:, :, :3].astype(np.int32)
    dh = np.abs(rgb[:, :-1] - rgb[:, 1:]).max(axis=2)
    mh = a[:, :-1] & a[:, 1:]
    flat_h = float(np.sum((dh == 0) & mh)) / max(1, int(np.sum(mh)))
    soft_h = float(np.sum((dh > 0) & (dh <= 35) & mh)) / max(1, int(np.sum(mh)))

    diff_u = np.any(rgb[1:-1, 1:-1] != rgb[:-2, 1:-1], axis=2)
    diff_d = np.any(rgb[1:-1, 1:-1] != rgb[2:, 1:-1], axis=2)
    diff_l = np.any(rgb[1:-1, 1:-1] != rgb[1:-1, :-2], axis=2)
    diff_r = np.any(rgb[1:-1, 1:-1] != rgb[1:-1, 2:], axis=2)
    interior = a[1:-1, 1:-1] & a[:-2, 1:-1] & a[2:, 1:-1] & a[1:-1, :-2] & a[1:-1, 2:]
    isolated = float((diff_u & diff_d & diff_l & diff_r & interior).sum()) / max(1, int(interior.sum()))

    # Roof sample check
    ramp_set = set(UNIFIED_THATCH_RAMP)
    h = arr.shape[0]
    upper_pts = arr[: int(h * 0.62), :]
    in_ramp = sum(1 for px in upper_pts[upper_pts[:, :, 3] > 200, :3] if tuple(int(c) for c in px) in ramp_set)
    print(f"SHARP {name:20s}: flat={flat_h*100:4.1f}% softAA={soft_h*100:4.1f}% isolated_speckle={isolated*100:4.1f}% roof_ramp_px={in_ramp}")


def build_hybrid_previews() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEWS_DIR.mkdir(parents=True, exist_ok=True)
    if not RAW_HYBRID_SHEET.exists():
        raise FileNotFoundError(f"Missing generated raw hybrid sheet: {RAW_HYBRID_SHEET}")

    refs = load_hybrid_refs()
    hyb_sheet = Image.open(RAW_HYBRID_SHEET).convert("RGBA")
    extracted = extract_quadrant_components(hyb_sheet)

    old_map = {k: Image.open(BLDG_DIR / bvc.OLD_FILES[k]).convert("RGBA") for k in ("house", "house_l", "blacksmith")}
    v1_map = {
        k: Image.open(OUT_DIR / f"versi_1_{k}.png").convert("RGBA")
        if (OUT_DIR / f"versi_1_{k}.png").exists()
        else bvc.build_v1(k)
        for k in ("house", "house_l", "blacksmith")
    }

    hyb_all: dict[str, Image.Image] = {}
    for k, target in TARGETS_HYBRID.items():
        solo_map = {
            "house": SOLO_HOUSE_PATH,
            "house_l": SOLO_HOUSE_L_PATH,
            "blacksmith": SOLO_BLACKSMITH_PATH,
        }
        solo_p = solo_map.get(k)
        if solo_p is not None and solo_p.exists():
            print(f"INFO: memakai solo source untuk {k} -> {solo_p.name}")
            src_clean = bvc.keep_significant_components(bvc.remove_magenta_bg(Image.open(solo_p).convert("RGBA")), min_ratio=0.01)
        else:
            src_clean = extracted[k]
        hyb_all[k] = finalize_crisp_hybrid(src_clean, target, k)

    for label, dmap in (("SEKARANG", old_map), ("VERSI_1", v1_map), ("HYBRID", hyb_all)):
        for k, im in dmap.items():
            if label == "HYBRID":
                im.save(OUT_DIR / f"hybrid_{k}.png")
            bvc.inspect_metrics(im, f"{label}_{k}")

    for k, im in hyb_all.items():
        inspect_sharpness_and_roof(im, f"HYBRID_{k}")
    inspect_sharpness_and_roof(refs["city_t"], "REF_CITY_townhouse")

    hyb_three = {k: hyb_all[k] for k in ("house", "house_l", "blacksmith")}
    lineup = make_hybrid_lineup_sheet(old_map, v1_map, hyb_three, refs)
    scene = make_hybrid_scene_sheet(old_map, v1_map, hyb_three, refs)
    closeup = make_hybrid_closeup_sheet(hyb_three, refs)

    for fname, im in {
        "village_buildings_hybrid_lineup.png": lineup,
        "village_buildings_hybrid_scene.png": scene,
        "village_buildings_hybrid_closeup.png": closeup,
    }.items():
        p_prev = PREVIEWS_DIR / fname
        im.save(p_prev)
        shutil.copy2(p_prev, ARTIFACT_DIR / fname)
        print("SAVED:", p_prev, "->", im.size)


def main() -> None:
    parser = argparse.ArgumentParser(description="Build crisp Village Lumina Hybrid building sprites & previews")
    parser.add_argument("--prep-ref", action="store_true", help="Siapkan sheet acuan 2x2 Versi 1 saja")
    args = parser.parse_args()
    if args.prep_ref:
        prep_v1_reference_sheet()
    else:
        build_hybrid_previews()


if __name__ == "__main__":
    main()

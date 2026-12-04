#!/usr/bin/env python3
"""Ganti 17 aset properti & bangunan lama/polos di godot/assets/art/ dengan aset pixel art hangat bergaya ART_BIBLE.md.

Sumber:
- 3 lembar hasil generasi pixel art di scratch/prop_upgrade_raw/ (sheet1, sheet2, sheet3)
- 3 aset studio lossless yang sudah ada di godot/assets/art/props/sp_city_props_basic.png
  (planter bunga putih, klaster pot terakota menggantikan pot.png yang kosong 0 px, dan gudang kayu bakar)

Setiap file ditulis tepat pada ukuran kanvas (W x H) & posisi ground-anchor asli agar seluruh
24 peta, collision shape, dan offset Sprite2D langsung ter-upgrade otomatis tanpa geser 1 px pun!
"""
from __future__ import annotations

from collections import Counter, deque
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[1]
ART = ROOT / "godot" / "assets" / "art"
RAW_DIR = Path("/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch/prop_upgrade_raw")
BACKUP_DIR = RAW_DIR / "originals_backup"
COMPARE_OUT = RAW_DIR / "before_after_17_props.png"


def remove_magenta_bg(im: Image.Image) -> Image.Image:
    """Buang latar magenta (#FF00FF) secara bersih memakai flood-fill + bersih tepi anti-fringe JPEG."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)

    # Piksel magenta murni / terkompresi JPEG: R & B tinggi jauh di atas G
    is_mag = (r > 155) & (b > 155) & (g < 130) & ((r - g) > 55) & ((b - g) > 55)

    # Flood-fill dari semua tepi gambar + juga buang rongga tertutup bermagenta (mis. di bawah bangku/tali jemuran!)
    bg = is_mag.copy()

    # Perluas 1-2 px ke tepi halo magenta JPEG (semi-magenta: R & B jauh lebih tinggi dari G)
    halo = ((r - g) > 28) & ((b - g) > 28) & (r > 95) & (b > 95) & (g < 155)
    for _ in range(2):
        pad = np.pad(bg, 1, constant_values=True)
        nbr_bg = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        bg = bg | (halo & nbr_bg)

    out = arr.copy()
    out[bg, 3] = 0
    # Despill halus: bila masih ada piksel tepi dengan tint ungu-magenta tipis, tarik ke warna gelap hangat
    a = out[:, :, 3] > 128
    pad_a = np.pad(a, 1, constant_values=False)
    rim = a & (~(pad_a[:-2, 1:-1] & pad_a[2:, 1:-1] & pad_a[1:-1, :-2] & pad_a[1:-1, 2:]))
    tint = rim & ((out[:, :, 0].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 24) & ((out[:, :, 2].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 20)
    out[tint, 0] = np.clip(out[tint, 0].astype(np.int32) - 38, 20, 255).astype(np.uint8)
    out[tint, 2] = np.clip(out[tint, 2].astype(np.int32) - 44, 18, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def split_components(im: Image.Image, min_area: int = 800) -> list[tuple[tuple[int, int, int, int], Image.Image]]:
    """Pisahkan objek-objek yang terisolasi pada lembar sprite DENGAN MASK PIKSEL KOMPONEN (anti-bocor bbox tetangga!)."""
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3] > 128
    h, w = a.shape
    ds = 2
    mh, mw = (h + ds - 1) // ds, (w + ds - 1) // ds
    small = np.zeros((mh, mw), dtype=bool)
    for y in range(mh):
        for x in range(mw):
            small[y, x] = np.any(a[y * ds : min(h, (y + 1) * ds), x * ds : min(w, (x + 1) * ds)])

    # Dilasi 1 sel (2 px) agar bagian tipis menyatu tanpa menempel ke objek tetangga
    pad = np.pad(small, 1, constant_values=False)
    small_d = (
        small
        | pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        | pad[:-2, :-2] | pad[:-2, 2:] | pad[2:, :-2] | pad[2:, 2:]
    )

    visited = np.zeros_like(small_d)
    results: list[tuple[tuple[int, int, int, int], Image.Image]] = []
    for sy in range(mh):
        for sx in range(mw):
            if small_d[sy, sx] and not visited[sy, sx]:
                q: deque[tuple[int, int]] = deque([(sy, sx)])
                visited[sy, sx] = True
                cells: list[tuple[int, int]] = []
                x0 = x1 = sx
                y0 = y1 = sy
                while q:
                    cy, cx = q.popleft()
                    cells.append((cy, cx))
                    x0 = min(x0, cx)
                    x1 = max(x1, cx)
                    y0 = min(y0, cy)
                    y1 = max(y1, cy)
                    for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                        if 0 <= ny < mh and 0 <= nx < mw and small_d[ny, nx] and not visited[ny, nx]:
                            visited[ny, nx] = True
                            q.append((ny, nx))
                if len(cells) * ds * ds >= min_area:
                    bx0 = max(0, x0 * ds)
                    by0 = max(0, y0 * ds)
                    bx1 = min(w, (x1 + 1) * ds)
                    by1 = min(h, (y1 + 1) * ds)
                    sub_arr = np.zeros((by1 - by0, bx1 - bx0, 4), dtype=np.uint8)
                    for cy, cx in cells:
                        py0 = max(by0, cy * ds) - by0
                        py1 = min(by1, (cy + 1) * ds) - by0
                        px0 = max(bx0, cx * ds) - bx0
                        px1 = min(bx1, (cx + 1) * ds) - bx0
                        sub_arr[py0:py1, px0:px1] = arr[by0 + py0 : by0 + py1, bx0 + px0 : bx0 + px1]
                    sub_im = Image.fromarray(sub_arr, "RGBA")
                    bb = sub_im.getbbox()
                    if bb:
                        results.append(((bx0 + bb[0], by0 + bb[1], bx0 + bb[2], by0 + bb[3]), sub_im.crop(bb)))

    results.sort(key=lambda item: (item[0][1] // 220, item[0][0]))
    return results


def remove_tiny_specks(im: Image.Image, min_pixels: int = 8) -> Image.Image:
    """Bersihkan titik-titik piksel terlepas (mis. sisa tali super-tipis terputus) agar siluet 100% bersih."""
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3] > 128
    h, w = a.shape
    vis = np.zeros_like(a)
    for y in range(h):
        for x in range(w):
            if a[y, x] and not vis[y, x]:
                q: deque[tuple[int, int]] = deque([(y, x)])
                vis[y, x] = True
                pts: list[tuple[int, int]] = []
                while q:
                    cy, cx = q.popleft()
                    pts.append((cy, cx))
                    for ny in range(max(0, cy - 1), min(h, cy + 2)):
                        for nx in range(max(0, cx - 1), min(w, cx + 2)):
                            if a[ny, nx] and not vis[ny, nx]:
                                vis[ny, nx] = True
                                q.append((ny, nx))
                if len(pts) < min_pixels:
                    for py, px in pts:
                        arr[py, px] = 0
    return Image.fromarray(arr, "RGBA")


def build_matching_fence_v(fence_h: Image.Image) -> Image.Image:
    """Bangun prop_wood_fence_v.png (12x32) langsung dari palet & tekstur gpt_city_fence.png agar 100% menyatu di sudut."""
    fh = np.array(fence_h.convert("RGBA"))
    # Di gpt_city_fence.png (46x18): tiang kayu berbayang rapi ada di kolom x=5..12 (lebar 8 px, tinggi 16 px)
    post = fh[1:17, 5:13].copy()  # 16x8
    out = np.zeros((32, 12, 4), dtype=np.uint8)
    # Palang vertikal bertekstur kayu menghubungkan tiang atas & bawah (x=4..8, y=8..24)
    rail_strip = fh[4:10, 14:18].copy()  # 6x4 potongan kayu hangat
    for y in range(8, 25):
        out[y, 3] = (46, 30, 24, 255)
        out[y, 8] = (46, 30, 24, 255)
        src_row = rail_strip[(y - 8) % 6]
        out[y, 4:8] = src_row
    # Tiang atas (y=0..11) dan tiang bawah (y=20..32) diambil langsung dari kepala/badan tiang gpt_city_fence
    top_post = np.array(Image.fromarray(post, "RGBA").resize((8, 12), Image.Resampling.NEAREST))
    bot_post = np.array(Image.fromarray(post, "RGBA").resize((8, 12), Image.Resampling.NEAREST))
    for py in range(12):
        for px in range(8):
            if top_post[py, px, 3] > 128:
                out[py, 2 + px] = top_post[py, px]
            if bot_post[py, px, 3] > 128:
                out[20 + py, 2 + px] = bot_post[py, px]
    return Image.fromarray(out, "RGBA")


def crisp_pixel_downsample(
    im: Image.Image,
    max_w: int,
    max_h: int,
    outline_rgba: tuple[int, int, int, int] = (46, 30, 24, 255),
    add_outline: bool = True,
    preserve_glow: bool = False,
    min_cov: float = 0.28,
    stretch_to_box: bool = False,
) -> Image.Image:
    """Kecilkan sprite resolusi tinggi ke ukuran pixel art target secara tajam (tanpa blur alpha, warna tetap hidup)."""
    rgba = im.convert("RGBA")
    bb = rgba.getbbox()
    if bb is None:
        return Image.new("RGBA", (max_w, max_h), (0, 0, 0, 0))
    crop = rgba.crop(bb)
    cw, ch = crop.size

    # Sisakan ruang 2 px bila akan diberi 1-px outline seragam
    inner_w = max(4, max_w - (2 if add_outline else 0))
    inner_h = max(4, max_h - (2 if add_outline else 0))

    if stretch_to_box:
        tw, th = inner_w, inner_h
    else:
        sc = min(inner_w / float(cw), inner_h / float(ch))
        tw = max(4, int(round(cw * sc)))
        th = max(4, int(round(ch * sc)))

    arr = np.array(crop)
    sx = cw / float(tw)
    sy = ch / float(th)

    # Kuantisasi halus ke 36 warna representatif agar majority-vote bersih dari noise JPEG
    alpha_full = arr[:, :, 3] > 128
    rgb_solid = arr[alpha_full][:, :3]
    if len(rgb_solid) == 0:
        return Image.new("RGBA", (max_w, max_h), (0, 0, 0, 0))
    # Pakai PIL quantize (median cut) hanya pada piksel solid untuk menyatukan noise JPEG
    pal_img = Image.fromarray(rgb_solid.reshape(1, -1, 3), "RGB").quantize(colors=32, method=Image.Quantize.MEDIANCUT)
    pal_rgb = np.array(pal_img.convert("RGB")).reshape(-1, 3)
    q_arr = arr.copy()
    q_arr[alpha_full, :3] = pal_rgb

    out = np.zeros((th, tw, 4), dtype=np.uint8)
    for ty in range(th):
        y0 = int(np.floor(ty * sy))
        y1 = min(ch, max(y0 + 1, int(np.ceil((ty + 1) * sy))))
        for tx in range(tw):
            x0 = int(np.floor(tx * sx))
            x1 = min(cw, max(x0 + 1, int(np.ceil((tx + 1) * sx))))
            patch = q_arr[y0:y1, x0:x1]
            solid = patch[patch[:, :, 3] > 128]
            total = patch.shape[0] * patch.shape[1]
            if len(solid) == 0 or (len(solid) / float(total)) < min_cov:
                continue

            weights: Counter[tuple[int, int, int]] = Counter()
            for px in solid:
                r, g, b = int(px[0]), int(px[1]), int(px[2])
                w = 1
                # Jaga cahaya lentera/jendela hangat agar tidak tertutup bingkai besi
                if preserve_glow and r > 200 and g > 135 and b < 115:
                    w = 5
                # Jaga apel merah/wortel/bunga/lumut hijau cerah
                if (r > 170 and g < 75 and b < 75) or (g > 130 and r > 85 and b < 70):
                    w = 2
                weights[(r, g, b)] += w
            best = weights.most_common(1)[0][0]
            out[ty, tx] = (best[0], best[1], best[2], 255)

    res = Image.fromarray(out, "RGBA")
    if add_outline:
        # Hanya beri outline 1-px di luar siluet bila tepi luar belum gelap pekat;
        # terlebih dulu bersihkan 1-px piksel tepi hitam legam yang berlebih agar tidak dobel outline
        arr2 = np.array(res)
        a2 = arr2[:, :, 3] > 128
        pad = np.pad(a2, 1, constant_values=False)
        outer_px = a2 & (~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:]))
        luma = 0.299 * arr2[:, :, 0] + 0.587 * arr2[:, :, 1] + 0.114 * arr2[:, :, 2]
        # Ubah piksel tepi luar yang sudah sangat gelap menjadi warna outline hangat seragam,
        # dan tambah 1-px outline hanya di sisi yang masih terang!
        dark_outer = outer_px & (luma < 72)
        arr2[dark_outer] = np.array(outline_rgba, dtype=np.uint8)

        padded = np.zeros((th + 2, tw + 2, 4), dtype=np.uint8)
        padded[1:-1, 1:-1] = arr2
        am = padded[:, :, 3] > 128
        # Cek piksel solid yang terang (luma >= 72) lalu dilasi ke transparan -> beri outline hangat
        bright_m = am & ((0.299 * padded[:, :, 0] + 0.587 * padded[:, :, 1] + 0.114 * padded[:, :, 2]) >= 72)
        dil = np.zeros_like(am)
        dil[1:, :] |= bright_m[:-1, :]
        dil[:-1, :] |= bright_m[1:, :]
        dil[:, 1:] |= bright_m[:, :-1]
        dil[:, :-1] |= bright_m[:, 1:]
        rim = dil & (~am)
        padded[rim] = np.array(outline_rgba, dtype=np.uint8)
        # Trim ulang agar tidak ada border transparan tak perlu
        out_im = Image.fromarray(padded, "RGBA")
        bb2 = out_im.getbbox()
        return out_im.crop(bb2) if bb2 else out_im
    return res


def place_in_canvas(im: Image.Image, cw: int, ch: int, bottom_y: int) -> Image.Image:
    """Tempel sprite tepat di tengah horizontal dengan kaki/alas menapak pada bottom_y."""
    canvas = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    w, h = im.size
    if w > cw or h > ch:
        sc = min(cw / float(w), ch / float(h))
        im = im.resize((max(1, int(round(w * sc))), max(1, int(round(h * sc)))), Image.Resampling.NEAREST)
        w, h = im.size
    x = (cw - w) // 2
    y = max(0, min(ch - h, bottom_y - h))
    canvas.paste(im, (x, y), im)
    return canvas


def extract_basic_cell(sheet: Image.Image, col: int, row: int) -> Image.Image:
    cell = sheet.crop((col * 64, row * 64, (col + 1) * 64, (row + 1) * 64))
    bb = cell.getbbox()
    return cell.crop(bb) if bb else cell


def backup_once(rel_path: str) -> Image.Image:
    BACKUP_DIR.mkdir(parents=True, exist_ok=True)
    src = ART / rel_path
    dst = BACKUP_DIR / rel_path.replace("/", "__")
    if not dst.exists():
        Image.open(src).convert("RGBA").save(dst)
    return Image.open(dst).convert("RGBA")


def main() -> None:
    s1 = remove_magenta_bg(Image.open(RAW_DIR / "sheet1_outdoor_props.jpg"))
    s2 = remove_magenta_bg(Image.open(RAW_DIR / "sheet2_city_walls_laundry.jpg"))
    s3 = remove_magenta_bg(Image.open(RAW_DIR / "sheet3_tent_barracks.jpg"))
    basic = Image.open(ART / "props/sp_city_props_basic.png").convert("RGBA")

    c1 = split_components(s1, min_area=1200)
    c2 = split_components(s2, min_area=1200)
    c3 = split_components(s3, min_area=3000)
    print(f"Detected components: sheet1={len(c1)}, sheet2={len(c2)}, sheet3={len(c3)}")
    for name, comps in [("s1", c1), ("s2", c2), ("s3", c3)]:
        for i, (b, _) in enumerate(comps):
            print(f"  {name}[{i}] bbox={b} size={b[2]-b[0]}x{b[3]-b[1]}")

    # Urutkan eksplisit berdasarkan pusat (cx, cy) untuk jaminan 100% cocok dengan setiap item:
    def pick_by_region(comps: list[tuple[tuple[int, int, int, int], Image.Image]], img_w: int, img_h: int, rx0: float, ry0: float, rx1: float, ry1: float) -> Image.Image:
        best = None
        best_area = -1
        for (x0, y0, x1, y1), sub in comps:
            cx = (x0 + x1) * 0.5 / img_w
            cy = (y0 + y1) * 0.5 / img_h
            if rx0 <= cx <= rx1 and ry0 <= cy <= ry1:
                area = (x1 - x0) * (y1 - y0)
                if area > best_area:
                    best_area = area
                    best = sub
        assert best is not None, f"No component in region {(rx0, ry0, rx1, ry1)}"
        return best

    w1, h1 = s1.size
    w2, h2 = s2.size
    w3, h3 = s3.size

    # Sheet 1: 6 item (3x2)
    raw_bench = pick_by_region(c1, w1, h1, 0.0, 0.0, 0.38, 0.48)
    raw_bench_wood = pick_by_region(c1, w1, h1, 0.38, 0.0, 0.75, 0.45)
    raw_lamp_post = pick_by_region(c1, w1, h1, 0.72, 0.0, 1.0, 0.58)
    raw_outdoor_table = pick_by_region(c1, w1, h1, 0.0, 0.50, 0.38, 1.0)
    raw_crate_cart = pick_by_region(c1, w1, h1, 0.38, 0.38, 0.75, 1.0)
    raw_fence_v = pick_by_region(c1, w1, h1, 0.80, 0.38, 1.0, 1.0)

    # Sheet 2: 6 item (3x2)
    raw_laundry = pick_by_region(c2, w2, h2, 0.0, 0.0, 0.55, 0.50)
    raw_tomb = pick_by_region(c2, w2, h2, 0.52, 0.0, 0.82, 0.50)
    raw_lamp_ban = pick_by_region(c2, w2, h2, 0.80, 0.0, 1.0, 0.65)
    raw_wall_h = pick_by_region(c2, w2, h2, 0.0, 0.50, 0.50, 1.0)
    raw_wall_v = pick_by_region(c2, w2, h2, 0.48, 0.50, 0.68, 1.0)
    raw_wall_corner = pick_by_region(c2, w2, h2, 0.66, 0.50, 1.0, 1.0).transpose(Image.Transpose.FLIP_LEFT_RIGHT)

    # Sheet 3: 2 item (2x1)
    raw_tent = pick_by_region(c3, w3, h3, 0.0, 0.0, 0.50, 1.0)
    raw_barak = pick_by_region(c3, w3, h3, 0.50, 0.0, 1.0, 1.0)

    # 3 aset studio lossless langsung dari sp_city_props_basic.png + pagar vertikal serasi gpt_city_fence.png
    raw_planter = extract_basic_cell(basic, 1, 3)    # kotak bunga putih
    raw_pot = extract_basic_cell(basic, 1, 6)        # klaster 3 pot tanah liat
    raw_woodpile = extract_basic_cell(basic, 0, 5)   # gudang tumpukan kayu bakar
    matched_fence_v = build_matching_fence_v(Image.open(ART / "props/gpt_city_fence.png"))

    jobs: list[tuple[str, Image.Image, int, int, int, dict]] = [
        # (rel_path, raw_im, canvas_w, canvas_h, bottom_y, downsample_kwargs)
        ("props/bench.png", raw_bench, 49, 34, 30, {"max_w": 44, "max_h": 27, "outline_rgba": (44, 30, 24, 255)}),
        ("props/benchWood.png", raw_bench_wood, 32, 23, 23, {"max_w": 32, "max_h": 23, "outline_rgba": (48, 30, 22, 255)}),
        ("props/lampPost.png", raw_lamp_post, 21, 42, 42, {"max_w": 21, "max_h": 42, "outline_rgba": (46, 30, 22, 255), "preserve_glow": True}),
        ("props/prop_outdoor_table.png", raw_outdoor_table, 44, 32, 31, {"max_w": 42, "max_h": 28, "outline_rgba": (48, 30, 22, 255)}),
        ("props/crateCart.png", raw_crate_cart, 43, 40, 40, {"max_w": 42, "max_h": 40, "outline_rgba": (44, 28, 22, 255)}),
        ("props/prop_laundry_line.png", raw_laundry, 76, 44, 42, {"max_w": 72, "max_h": 39, "outline_rgba": (46, 30, 24, 255), "min_cov": 0.22}),
        ("props/prop_tombstone.png", raw_tomb, 24, 30, 30, {"max_w": 22, "max_h": 28, "outline_rgba": (44, 38, 34, 255)}),
        ("props/village_stone_wall_h.png", raw_wall_h, 64, 28, 28, {"max_w": 64, "max_h": 28, "outline_rgba": (46, 40, 34, 255), "stretch_to_box": True}),
        ("props/village_stone_wall_v.png", raw_wall_v, 14, 64, 64, {"max_w": 14, "max_h": 64, "outline_rgba": (46, 40, 34, 255), "stretch_to_box": True}),
        ("props/village_stone_wall_corner.png", raw_wall_corner, 32, 40, 40, {"max_w": 32, "max_h": 38, "outline_rgba": (46, 40, 34, 255)}),
        ("academy/lamp_banner.png", raw_lamp_ban, 18, 82, 82, {"max_w": 18, "max_h": 80, "outline_rgba": (34, 32, 40, 255), "preserve_glow": True, "min_cov": 0.20, "stretch_to_box": True}),
        ("buildings/sp_b_camp_tent.png", raw_tent, 84, 68, 68, {"max_w": 78, "max_h": 66, "outline_rgba": (48, 34, 26, 255), "min_cov": 0.25}),
        ("buildings/sp_b_barakBayaran.png", raw_barak, 114, 116, 110, {"max_w": 108, "max_h": 108, "outline_rgba": (44, 28, 22, 255), "preserve_glow": True}),
        # 3 aset studio dari sp_city_props_basic (lossless pixel art — langsung crisp resize minimal!)
        ("props/planter.png", raw_planter, 37, 31, 28, {"max_w": 33, "max_h": 24, "outline_rgba": (48, 30, 22, 255), "add_outline": False}),
        ("props/pot.png", raw_pot, 25, 29, 28, {"max_w": 23, "max_h": 24, "outline_rgba": (48, 30, 22, 255), "add_outline": False}),
        ("props/prop_woodpile.png", raw_woodpile, 48, 30, 30, {"max_w": 44, "max_h": 30, "outline_rgba": (48, 30, 22, 255), "add_outline": False}),
    ]

    pairs: list[tuple[str, Image.Image, Image.Image]] = []
    # Simpan dulu prop_wood_fence_v hasil rakitan palet langsung dari gpt_city_fence.png
    old_fv = backup_once("props/prop_wood_fence_v.png")
    matched_fence_v.save(ART / "props/prop_wood_fence_v.png", optimize=True)
    pairs.append(("props/prop_wood_fence_v.png", old_fv, matched_fence_v))
    print(f"Upgraded {'props/prop_wood_fence_v.png':38s} -> {matched_fence_v.size} bbox={matched_fence_v.getbbox()}")

    for rel, raw_im, cw, ch, by, kw in jobs:
        old_im = backup_once(rel)
        new_inner = crisp_pixel_downsample(raw_im, **kw)
        if rel == "buildings/sp_b_camp_tent.png":
            new_inner = remove_tiny_specks(new_inner, min_pixels=18)
        else:
            new_inner = remove_tiny_specks(new_inner, min_pixels=6)
        new_im = place_in_canvas(new_inner, cw, ch, by)
        new_im.save(ART / rel, optimize=True)
        pairs.append((rel, old_im, new_im))
        print(f"Upgraded {rel:38s} -> {new_im.size} bbox={new_im.getbbox()}")

    # Buat lembar perbandingan SEBELUM vs SESUDAH 2x skala di atas rumput desa untuk self-review ketat!
    cols = 3
    card_w, card_h = 340, 152
    rows = (len(pairs) + cols - 1) // cols
    board = Image.new("RGBA", (cols * card_w + 16, rows * card_h + 16), (132, 168, 92, 255))
    draw = ImageDraw.Draw(board)
    try:
        font = ImageFont.truetype("/System/Library/Fonts/Helvetica.ttc", 12)
    except Exception:
        font = ImageFont.load_default()

    for idx, (rel, old_im, new_im) in enumerate(pairs):
        r, c = divmod(idx, cols)
        x0 = 8 + c * card_w
        y0 = 8 + r * card_h
        draw.rectangle([x0 + 2, y0 + 2, x0 + card_w - 3, y0 + card_h - 3], outline=(68, 92, 48, 255), width=1)
        draw.rectangle([x0 + 3, y0 + 3, x0 + card_w - 4, y0 + 22], fill=(34, 28, 24, 220))
        draw.text((x0 + 8, y0 + 5), f"{Path(rel).name} ({new_im.width}x{new_im.height})", fill=(250, 240, 210, 255), font=font)

        max_pw, max_ph = 148, 114
        sc = min(2, max_pw / max(1, new_im.width), max_ph / max(1, new_im.height))
        if sc >= 1.5:
            sc = 2
        nw, nh = max(1, int(round(new_im.width * sc))), max(1, int(round(new_im.height * sc)))
        o_r = old_im.resize((nw, nh), Image.Resampling.NEAREST)
        n_r = new_im.resize((nw, nh), Image.Resampling.NEAREST)

        # Kiri: LAMA, Kanan: BARU
        board.paste(o_r, (x0 + 8 + (max_pw - nw) // 2, y0 + 28 + (max_ph - nh) // 2), o_r)
        board.paste(n_r, (x0 + 180 + (max_pw - nw) // 2, y0 + 28 + (max_ph - nh) // 2), n_r)
        draw.text((x0 + 162, y0 + 76), "->", fill=(36, 28, 22, 255), font=font)

    board.save(COMPARE_OUT, optimize=True)
    print("Saved Before/After self-review board:", COMPARE_OUT)


if __name__ == "__main__":
    main()

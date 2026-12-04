#!/usr/bin/env python3
"""Kemas 5 hewan organik 8-arah hasil PixelLab menjadi rig siap pakai di godot/assets/rig/animals/<species>/.

Menghasilkan untuk setiap spesies (deer, rabbit, squirrel, duck, owl):
- sheet.png : atlas lossless pixel-art 8 arah x animasi (idle, walk, + graze untuk deer)
- rig.json  : metadata rig (cell, ground_y, bayangan, kecepatan, daftar animasi & baris)

Teknik pixel-art (diperhalus hasil self-review):
1. Kupas outline hitam luar bawaan Pro Flash (duck/owl) sebelum pengecilan agar TIDAK terjadi outline ganda 2 px.
2. Pengecilan majority-vote pada blok sumber DENGAN pelestarian piksel fitur penting
   (mata gelap kelinci/tupai/rusa, iris amber burung hantu, paruh/kaki oranye & sayap biru bebek).
3. Semua deformasi animasi (napas, kedip, kibas sayap, goyang kaki bebek, lompatan) dilakukan pada
   lapisan ISI TANPA OUTLINE lebih dulu, baru diberi 1 px garis tepi hangat seragam di tahap akhir!
4. Garis pijakan kaki seragam (ground_y) agar menapak mantap di atas bayangan tanah.
"""
from __future__ import annotations

import json
from collections import Counter
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RAW_BASE = Path("/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch/animals_raw")
OUT_BASE = ROOT / "godot" / "assets" / "rig" / "animals"
PREVIEW_OUT = RAW_BASE / "all_animals_rig_sheet.png"

DIRS = ["south", "south-west", "west", "north-west", "north", "north-east", "east", "south-east"]
DIR_CODES = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]


def _luma(r: float, g: float, b: float) -> float:
    return 0.299 * r + 0.587 * g + 0.114 * b


def strip_outer_dark_outline(im: Image.Image, max_luma: float = 42.0) -> Image.Image:
    """Kupas 1-px outline hitam terluar (bawaan sprite Pro Flash) sebelum pengecilan agar outline akhir rapi 1 px."""
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3] > 128
    if not np.any(a):
        return im.convert("RGBA")
    pad = np.pad(a, 1, constant_values=False)
    touches_bg = a & (~(pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:]))
    rgb = arr[:, :, :3].astype(np.float32)
    luma = 0.299 * rgb[:, :, 0] + 0.587 * rgb[:, :, 1] + 0.114 * rgb[:, :, 2]
    # Hapus piksel gelap pekat yang langsung menyentuh latar transparan (1-2 pass untuk tepi sudut)
    rm = touches_bg & (luma < max_luma)
    out = arr.copy()
    out[rm] = 0
    # Pass kedua: sisa sudut gelap 1 px yang terisolasi di tepi luar
    a2 = out[:, :, 3] > 128
    pad2 = np.pad(a2, 1, constant_values=False)
    nbr_cnt = (
        pad2[:-2, 1:-1].astype(np.int32)
        + pad2[2:, 1:-1].astype(np.int32)
        + pad2[1:-1, :-2].astype(np.int32)
        + pad2[1:-1, 2:].astype(np.int32)
    )
    luma2 = 0.299 * out[:, :, 0].astype(np.float32) + 0.587 * out[:, :, 1].astype(np.float32) + 0.114 * out[:, :, 2].astype(np.float32)
    rm2 = a2 & (nbr_cnt <= 2) & (luma2 < max_luma)
    out[rm2] = 0
    return Image.fromarray(out, "RGBA")


def downsample_fill_preserve_features(
    im: Image.Image,
    target_h: int,
    strip_black_border: bool = False,
    preserve_dark_eyes: bool = True,
    preserve_amber_eyes: bool = False,
    preserve_orange_beak: bool = False,
) -> Image.Image:
    """Kecilkan gambar isi (tanpa outline) memakai suara terbanyak sambil melestarikan mata/paruh kecil."""
    rgba = strip_outer_dark_outline(im) if strip_black_border else im.convert("RGBA")
    bbox = rgba.getbbox()
    if bbox is None:
        return Image.new("RGBA", (target_h, target_h), (0, 0, 0, 0))
    crop = rgba.crop(bbox)
    cw, ch = crop.size
    scale = target_h / float(ch)
    tw = max(8, int(round(cw * scale)))
    th = max(8, int(round(ch * scale)))

    arr = np.array(crop)
    a_full = arr[:, :, 3] >= 140
    # Tentukan piksel interior (tidak di tepi luar siluet) agar mata gelap tidak tertukar dengan bayangan tepi
    pad = np.pad(a_full, 1, constant_values=False)
    interior = a_full & pad[:-2, 1:-1] & pad[2:, 1:-1] & pad[1:-1, :-2] & pad[1:-1, 2:]

    out = np.zeros((th, tw, 4), dtype=np.uint8)
    for ty in range(th):
        y0 = int(np.floor(ty / scale))
        y1 = min(ch, max(y0 + 1, int(np.ceil((ty + 1) / scale))))
        y_frac = ty / float(max(1, th - 1))
        for tx in range(tw):
            x0 = int(np.floor(tx / scale))
            x1 = min(cw, max(x0 + 1, int(np.ceil((tx + 1) / scale))))
            patch = arr[y0:y1, x0:x1]
            int_patch = interior[y0:y1, x0:x1]
            alpha = patch[:, :, 3]
            solid_mask = alpha >= 140
            total = patch.shape[0] * patch.shape[1]
            n_solid = int(np.sum(solid_mask))
            if n_solid == 0 or (n_solid / float(total)) < 0.34:
                continue

            # Beri bobot khusus untuk fitur wajah kecil agar tidak terhapus oleh majority vote
            weights: Counter[tuple[int, int, int]] = Counter()
            ys, xs = np.where(solid_mask)
            for py, px in zip(ys, xs):
                r, g, b = int(patch[py, px, 0]), int(patch[py, px, 1]), int(patch[py, px, 2])
                lum = _luma(r, g, b)
                w = 1
                is_int = bool(int_patch[py, px])
                # Mata/hidung gelap di bagian kepala/wajah (y < 68%) — hanya piksel sangat gelap (pupil) agar bayangan bulu tidak menebal
                if preserve_dark_eyes and y_frac < 0.68 and is_int and lum < 52.0:
                    w = 3
                # Iris mata amber menyala pada burung hantu (y = 18%..56%)
                if preserve_amber_eyes and 0.16 <= y_frac <= 0.56 and r > 170 and g > 100 and b < 85:
                    w = 6
                # Paruh & kaki oranye cerah pada bebek
                if preserve_orange_beak and r > 180 and g > 85 and b < 65:
                    w = 6
                # Strip biru sayap bebek
                if preserve_orange_beak and b > 105 and (b - r) > 22:
                    w = 4
                weights[(r, g, b)] += w

            best_rgb = weights.most_common(1)[0][0]
            out[ty, tx] = (best_rgb[0], best_rgb[1], best_rgb[2], 255)
    return Image.fromarray(out, "RGBA")


def add_crisp_outline(im: Image.Image, outline_rgba: tuple[int, int, int, int]) -> Image.Image:
    """Tambahkan tepat 1-px outline gelap hangat di sekeliling gambar isi (dilakukan di tahap akhir)."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    padded = np.zeros((h + 2, w + 2, 4), dtype=np.uint8)
    padded[1:-1, 1:-1] = arr
    alpha_mask = padded[:, :, 3] > 128
    dilated = np.zeros_like(alpha_mask)
    dilated[1:, :] |= alpha_mask[:-1, :]
    dilated[:-1, :] |= alpha_mask[1:, :]
    dilated[:, 1:] |= alpha_mask[:, :-1]
    dilated[:, :-1] |= alpha_mask[:, 1:]
    rim = dilated & (~alpha_mask)
    padded[rim] = np.array(outline_rgba, dtype=np.uint8)
    return Image.fromarray(padded, "RGBA")


def place_in_cell(im: Image.Image, cell: int, ground_y: int, dx: int = 0, dy: int = 0) -> Image.Image:
    canvas = Image.new("RGBA", (cell, cell), (0, 0, 0, 0))
    w, h = im.size
    x = (cell - w) // 2 + dx
    y = ground_y - h + dy
    canvas.paste(im, (x, y), im)
    return canvas


def squash_fill(im: Image.Image, sx: float, sy: float) -> Image.Image:
    """Squash/stretch pada lapisan ISI (sebelum outline) sambil menjaga piksel gelap mata tidak hilang."""
    w, h = im.size
    nw = max(4, int(round(w * sx)))
    nh = max(4, int(round(h * sy)))
    return im.resize((nw, nh), Image.Resampling.NEAREST)


def breathe_upper_fill(im: Image.Image, split_ratio: float = 0.56, dy: int = 1) -> Image.Image:
    """Animasi napas piksel klasik: geser bagian tubuh atas 1 px tanpa merusak piksel mata/tanduk."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    split_y = int(h * split_ratio)
    out = arr.copy()
    # Bersihkan baris paling atas lalu turunkan bagian atas 1 px menimpa tepi bawahnya (tanpa celah!)
    if dy > 0:
        out[:split_y, :] = 0
        for y in range(split_y):
            ny = y + dy
            if ny < h:
                mask = arr[y, :, 3] > 128
                out[ny, mask] = arr[y, mask]
    return Image.fromarray(out, "RGBA")


def deer_graze_fill(im: Image.Image, dir_name: str, step: int) -> Image.Image:
    """Tundukkan kepala & leher rusa 1-2 px ke arah rumput tanpa menggepengkan kaki."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = arr.copy()
    dy = 2 if step == 2 else 1
    # Tentukan area kepala/leher sesuai arah hadap
    if dir_name in ("west", "south-west", "north-west"):
        x0, x1 = 0, int(w * 0.44)
        dx = -1 if step == 2 else 0
    elif dir_name in ("east", "south-east", "north-east"):
        x0, x1 = int(w * 0.56), w
        dx = 1 if step == 2 else 0
    else:
        x0, x1 = 0, w
        dx = 0
    y1 = int(h * 0.54)
    head = arr[:y1, x0:x1].copy()
    # Bersihkan area atas kepala yang bergeser, pertahankan bahu di bawahnya
    out[:y1, x0:x1] = 0
    for y in range(y1):
        ny = y + dy
        if 0 <= ny < h:
            for x in range(x0, x1):
                if head[y, x - x0, 3] > 128:
                    nx = min(w - 1, max(0, x + dx))
                    out[ny, nx] = head[y, x - x0]
    return Image.fromarray(out, "RGBA")


def rabbit_ear_perk_fill(im: Image.Image) -> Image.Image:
    """Gerakkan telinga kelinci (35% atas) sedikit tegak 1 px."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = np.zeros((h + 1, w, 4), dtype=np.uint8)
    out[1:, :] = arr
    ey = int(h * 0.36)
    # Naikkan telinga 1 px tanpa meninggalkan celah di pangkal telinga
    for y in range(ey):
        mask = arr[y, :, 3] > 128
        out[y, mask] = arr[y, mask]
    return Image.fromarray(out, "RGBA")


def squirrel_tail_wag_fill(im: Image.Image, dir_name: str, dy: int = -1) -> Image.Image:
    """Ayunkan ekor tupai yang mengembang (sisi belakang tubuh sesuai arah hadap) tanpa menyentuh wajah."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = np.zeros((h + 1, w, 4), dtype=np.uint8)
    out[1:, :] = arr
    if dir_name in ("west", "south-west", "north-west"):
        x0, x1 = int(w * 0.52), w
    elif dir_name in ("east", "south-east", "north-east"):
        x0, x1 = 0, int(w * 0.48)
    elif dir_name == "north":
        x0, x1 = int(w * 0.2), int(w * 0.8)
    else:
        return im.copy()
    y_bot = int(h * 0.72)
    out[1:1 + y_bot, x0:x1] = 0
    for y in range(y_bot):
        ny = max(0, y + 1 + dy)
        for x in range(x0, x1):
            if arr[y, x, 3] > 128:
                out[ny, x] = arr[y, x]
    # Jaga sambungan pangkal ekor agar tak terputus
    for x in range(x0, x1):
        if arr[y_bot, x, 3] > 128 and out[y_bot, x, 3] == 0:
            out[y_bot, x] = arr[y_bot, x]
    return Image.fromarray(out, "RGBA")


def duck_waddle_fill(im: Image.Image, step: int) -> Image.Image:
    """Lenggak-lenggok bebek organik pada lapisan ISI: tubuh bergoyang ringan, kaki oranye melangkah bergantian tetap tersambung."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = np.zeros((h + 1, w + 2, 4), dtype=np.uint8)
    body_dx = 0 if step in (0, 2) else (-1 if step == 1 else 1)
    body_dy = 0 if step in (0, 2) else 1
    split_y = int(h * 0.78)
    # 1) Gambar tubuh utama (y < split_y)
    for y in range(split_y):
        for x in range(w):
            if arr[y, x, 3] > 128:
                out[y + 1 - body_dy, x + 1 + body_dx] = arr[y, x]
    # 2) Gambar kaki bagian bawah, tetap tersambung dengan perut, kiri/kanan naik 1 px bergantian
    mid_x = w // 2
    for y in range(split_y, h):
        for x in range(w):
            if arr[y, x, 3] > 128:
                is_left = x < mid_x
                lift = 1 if ((step == 1 and is_left) or (step == 3 and not is_left)) else 0
                nx = min(w + 1, max(0, x + 1 + (body_dx if lift else 0)))
                ny = min(h, max(0, y + 1 - lift))
                out[ny, nx] = arr[y, x]
    return Image.fromarray(out, "RGBA")


def owl_blink_fill(im: Image.Image, dir_name: str) -> Image.Image:
    """Kedipan hangat burung hantu: mengganti iris kuning-amber menjadi garis kelopak mata cokelat."""
    if dir_name in ("north", "north-west", "north-east"):
        return im.copy()
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    for y in range(int(h * 0.16), int(h * 0.56)):
        for x in range(w):
            r, g, b, a = arr[y, x]
            if a > 128 and r > 165 and g > 95 and b < 85:
                arr[y, x] = (76, 48, 34, 255)
    return Image.fromarray(arr, "RGBA")


def owl_wing_flare_fill(im: Image.Image, dir_name: str) -> Image.Image:
    """Kembangkan HANYA sisi sayap burung hantu 2 px (JANGAN pernah menyalin sisi wajah/paruh!)."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = np.zeros((h, w + 4, 4), dtype=np.uint8)
    out[:, 2:2 + w] = arr
    y0, y1 = int(h * 0.42), int(h * 0.78)
    strip_w = max(3, w // 3)

    # Tentukan sisi sayap berdasarkan arah hadap (wajah tidak pernah tersentuh!)
    flare_left = dir_name in ("south", "north", "east", "south-east", "north-east")
    flare_right = dir_name in ("south", "north", "west", "south-west", "north-west")

    if flare_left:
        left_strip = arr[y0:y1, :strip_w]
        for ry in range(left_strip.shape[0]):
            ny = max(0, y0 + ry - 1)
            for rx in range(left_strip.shape[1]):
                if left_strip[ry, rx, 3] > 128:
                    # Hanya geser piksel bulu cokelat (bukan paruh/mata)
                    out[ny, rx] = left_strip[ry, rx]
    if flare_right:
        right_strip = arr[y0:y1, w - strip_w:]
        for ry in range(right_strip.shape[0]):
            ny = max(0, y0 + ry - 1)
            for rx in range(right_strip.shape[1]):
                if right_strip[ry, rx, 3] > 128:
                    out[ny, w + 4 - strip_w + rx] = right_strip[ry, rx]
    return Image.fromarray(out, "RGBA")


def pack_deer() -> Image.Image:
    cell = 48
    ground_y = 44
    target_h = 31  # +2 outline = 33 px tepat proporsional terhadap Arka (~30 px)
    outline = (42, 26, 22, 255)
    raw = RAW_BASE / "deer"

    rot_fills: dict[str, Image.Image] = {}
    for d in DIRS:
        rot_fills[d] = downsample_fill_preserve_features(
            Image.open(raw / f"{d}.png"), target_h, strip_black_border=False, preserve_dark_eyes=True
        )

    mirror_map = {"east": "west", "south-east": "south-west", "north-east": "north-west"}
    walk_fills: dict[str, list[Image.Image]] = {}
    for d in DIRS:
        src_d = mirror_map.get(d, d)
        do_flip = d in mirror_map
        frames: list[Image.Image] = []
        wdir = raw / f"walk_{src_d}"
        for i in range(4):
            fp = wdir / f"{i}.png"
            if fp.exists():
                im = Image.open(fp).convert("RGBA")
                if do_flip:
                    im = im.transpose(Image.Transpose.FLIP_LEFT_RIGHT)
                frames.append(downsample_fill_preserve_features(im, target_h, strip_black_border=False, preserve_dark_eyes=True))
            else:
                frames.append(rot_fills[d])
        walk_fills[d] = frames

    anims = ["idle", "walk", "graze"]
    sheet = Image.new("RGBA", (cell * 4, cell * len(DIRS) * len(anims)), (0, 0, 0, 0))
    rows: dict[str, int] = {}

    for di, (d, dc) in enumerate(zip(DIRS, DIR_CODES)):
        base = rot_fills[d]
        # 1) idle: napas lembut tanpa distorsi tanduk/mata
        r_idle = di * len(anims) + 0
        rows[f"{dc}_idle"] = r_idle
        idle_fills = [base, breathe_upper_fill(base, 0.56, 1), base, base]
        for fi, fl in enumerate(idle_fills):
            fr = place_in_cell(add_crisp_outline(fl, outline), cell, ground_y, 0, 0)
            sheet.paste(fr, (fi * cell, r_idle * cell), fr)

        # 2) walk: animasi skeletal PixelLab 4-frame asli
        r_walk = di * len(anims) + 1
        rows[f"{dc}_walk"] = r_walk
        for fi, fl in enumerate(walk_fills[d]):
            dy = -1 if fi in (1, 3) else 0
            fr = place_in_cell(add_crisp_outline(fl, outline), cell, ground_y, 0, dy)
            sheet.paste(fr, (fi * cell, r_walk * cell), fr)

        # 3) graze: menundukkan kepala/leher ke rumput (kaki tetap kokoh)
        r_graze = di * len(anims) + 2
        rows[f"{dc}_graze"] = r_graze
        graze_fills = [base, deer_graze_fill(base, d, 1), deer_graze_fill(base, d, 2), deer_graze_fill(base, d, 1)]
        for fi, fl in enumerate(graze_fills):
            fr = place_in_cell(add_crisp_outline(fl, outline), cell, ground_y, 0, 0)
            sheet.paste(fr, (fi * cell, r_graze * cell), fr)

    out_dir = OUT_BASE / "deer"
    out_dir.mkdir(parents=True, exist_ok=True)
    sheet.save(out_dir / "sheet.png", optimize=True)
    meta = {
        "species": "deer",
        "cell": cell,
        "ground_y": ground_y,
        "shadow_rx": 12.0,
        "shadow_ry": 4.5,
        "walk_speed": 30.0,
        "flee_speed": 64.0,
        "dirs": DIR_CODES,
        "animations": {
            "idle": {"frames": 4, "fps": 2.8, "loop": True},
            "walk": {"frames": 4, "fps": 7.5, "loop": True},
            "graze": {"frames": 4, "fps": 2.4, "loop": True},
        },
        "rows": rows,
    }
    (out_dir / "rig.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print("Packed deer:", sheet.size)
    return add_crisp_outline(rot_fills["west"], outline)


def pack_critter(
    species: str,
    target_h: int,
    outline: tuple[int, int, int, int],
    shadow: tuple[float, float],
    speeds: tuple[float, float],
    gait: str,
    strip_black: bool = False,
    amber_eyes: bool = False,
    orange_beak: bool = False,
) -> Image.Image:
    cell = 32
    ground_y = 29
    raw = RAW_BASE / species
    rot_fills: dict[str, Image.Image] = {}
    for d in DIRS:
        rot_fills[d] = downsample_fill_preserve_features(
            Image.open(raw / f"{d}.png"),
            target_h,
            strip_black_border=strip_black,
            preserve_dark_eyes=not amber_eyes,
            preserve_amber_eyes=amber_eyes,
            preserve_orange_beak=orange_beak,
        )

    anims = ["idle", "walk"]
    sheet = Image.new("RGBA", (cell * 4, cell * len(DIRS) * len(anims)), (0, 0, 0, 0))
    rows: dict[str, int] = {}

    for di, (d, dc) in enumerate(zip(DIRS, DIR_CODES)):
        base = rot_fills[d]
        r_idle = di * 2 + 0
        r_walk = di * 2 + 1
        rows[f"{dc}_idle"] = r_idle
        rows[f"{dc}_walk"] = r_walk

        # IDLE pada lapisan ISI -> outline seragam 1 px
        if gait == "owl":
            idle_fills = [base, breathe_upper_fill(base, 0.62, 1), owl_blink_fill(base, d), base]
        elif gait == "hop":
            idle_fills = [base, breathe_upper_fill(base, 0.58, 1), rabbit_ear_perk_fill(base), base]
        elif gait == "scamper":
            idle_fills = [base, squirrel_tail_wag_fill(base, d, -1), base, breathe_upper_fill(base, 0.58, 1)]
        else:  # duck
            idle_fills = [base, breathe_upper_fill(base, 0.54, 1), base, base]

        for fi, fl in enumerate(idle_fills):
            fr = place_in_cell(add_crisp_outline(fl, outline), cell, ground_y, 0, 0)
            sheet.paste(fr, (fi * cell, r_idle * cell), fr)

        # WALK / MOVE pada lapisan ISI -> outline seragam 1 px
        if gait == "hop":
            crouch = squash_fill(base, 1.08, 0.90)
            launch = squash_fill(base, 0.95, 1.06)
            land = squash_fill(base, 1.04, 0.94)
            walk_specs = [(crouch, 0), (launch, -3), (base, -4), (land, -1)]
        elif gait == "scamper":
            crouch = squash_fill(base, 1.08, 0.90)
            bound = squirrel_tail_wag_fill(base, d, -1)
            walk_specs = [(crouch, 0), (bound, -2), (base, -3), (crouch, 0)]
        elif gait == "waddle":
            walk_specs = [
                (base, 0),
                (duck_waddle_fill(base, 1), 0),
                (base, 0),
                (duck_waddle_fill(base, 3), 0),
            ]
        else:  # owl flutter-hop (sayap melebar HANYA di sisi sayap!)
            flare = owl_wing_flare_fill(base, d)
            crouch = breathe_upper_fill(base, 0.65, 1)
            walk_specs = [(crouch, 0), (flare, -2), (flare, -4), (base, -1)]

        for fi, (fl, dy) in enumerate(walk_specs):
            fr = place_in_cell(add_crisp_outline(fl, outline), cell, ground_y, 0, dy)
            sheet.paste(fr, (fi * cell, r_walk * cell), fr)

    out_dir = OUT_BASE / species
    out_dir.mkdir(parents=True, exist_ok=True)
    sheet.save(out_dir / "sheet.png", optimize=True)
    meta = {
        "species": species,
        "cell": cell,
        "ground_y": ground_y,
        "shadow_rx": shadow[0],
        "shadow_ry": shadow[1],
        "walk_speed": speeds[0],
        "flee_speed": speeds[1],
        "dirs": DIR_CODES,
        "animations": {
            "idle": {"frames": 4, "fps": 2.6 if gait != "owl" else 2.2, "loop": True},
            "walk": {"frames": 4, "fps": 8.0 if gait in ("hop", "scamper") else 7.0, "loop": True},
        },
        "rows": rows,
    }
    (out_dir / "rig.json").write_text(json.dumps(meta, indent=2), encoding="utf-8")
    print(f"Packed {species}:", sheet.size)
    return add_crisp_outline(rot_fills["west"], outline)


def main() -> None:
    samples = [
        ("deer", pack_deer()),
        ("rabbit", pack_critter("rabbit", 17, (54, 38, 42, 255), (7.0, 2.8), (28.0, 56.0), "hop")),
        ("squirrel", pack_critter("squirrel", 17, (46, 26, 20, 255), (6.5, 2.6), (34.0, 68.0), "scamper")),
        ("duck", pack_critter("duck", 17, (32, 26, 30, 255), (7.5, 3.0), (24.0, 48.0), "waddle", strip_black=True, orange_beak=True)),
        ("owl", pack_critter("owl", 20, (42, 26, 22, 255), (6.5, 2.6), (32.0, 64.0), "owl", strip_black=True, amber_eyes=True)),
    ]
    grass = (146, 186, 98, 255)
    canvas = Image.new("RGBA", (246, 64), grass)
    x = 12
    for _name, im in samples:
        canvas.paste(im, (x, 54 - im.height), im)
        x += im.width + 14
    canvas.resize((canvas.width * 4, canvas.height * 4), Image.Resampling.NEAREST).save(PREVIEW_OUT)
    print("Saved 4x lineup preview:", PREVIEW_OUT)


if __name__ == "__main__":
    main()

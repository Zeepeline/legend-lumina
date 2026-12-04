#!/usr/bin/env python3
"""Bangun 3 varian bentuk baru pohon tall (v2, v3, v4) dari komponen pixel-art asli
tree_tall_concept.png agar 100% seragam gaya, palet, pencahayaan, dan batang rampingnya.
"""

import math
from pathlib import Path
import sys
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
import import_ref_tree as irt  # noqa: E402

REF_DIR = Path("tools/tree_cluster_ref")
SCRATCH_PREVIEW = Path(
    "/Users/herlambang/.gemini/antigravity/brain/4cabaa61-3682-41b4-991b-6cd729d304da/scratch/tall_variants_review.png"
)


def crop_cluster(im: Image.Image, box_norm: tuple[float, float, float, float]) -> Image.Image:
    """Potong klaster daun utuh (tanpa memotong rata sisi bawah) dengan masker elips lembut."""
    w, h = im.size
    x0, y0, x1, y1 = (
        int(round(box_norm[0] * w)),
        int(round(box_norm[1] * h)),
        int(round(box_norm[2] * w)),
        int(round(box_norm[3] * h)),
    )
    sub = im.crop((x0, y0, x1, y1)).convert("RGBA")
    sw, sh = sub.size
    px = sub.load()
    cx, cy = sw * 0.5, sh * 0.5
    rx, ry = sw * 0.53, sh * 0.53
    for y in range(sh):
        for x in range(sw):
            r, g, b, a = px[x, y]
            if a == 0:
                continue
            d = ((x - cx) / max(1.0, rx)) ** 2 + ((y - cy) / max(1.0, ry)) ** 2
            if d > 1.06:
                px[x, y] = (0, 0, 0, 0)
                continue
            # Bersihkan batang cokelat murni yang ikut terpotong di tepi luar klaster
            is_brown = r > g + 16 and g > b + 6 and (r + g + b) > 85
            if is_brown and d > 0.42:
                px[x, y] = (0, 0, 0, 0)
    bbox = sub.getbbox()
    return sub.crop(bbox) if bbox else sub


def extract_clean_trunk(im: Image.Image) -> Image.Image:
    """Ambil batang ramping + akar murni tanpa takik cabang liar di leher batang."""
    w, h = im.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    spx = im.load()
    opx = out.load()
    # Ambil batang bawah murni (y >= 0.65)
    for y in range(int(h * 0.65), h):
        for x in range(w):
            r, g, b, a = spx[x, y]
            if a == 0:
                continue
            is_green = g > r + 4 and g > b + 4
            if is_green and y < int(h * 0.72):
                continue
            opx[x, y] = (r, g, b, a)
    # Perpanjang poros batang lurus mulus ke atas dari y=0.65 sampai y=0.22 dengan menyalin irisan batang 0.66..0.76
    band_y0 = int(h * 0.67)
    band_y1 = int(h * 0.77)
    band_h = max(1, band_y1 - band_y0)
    for y in range(int(h * 0.22), int(h * 0.65)):
        src_y = band_y0 + ((int(h * 0.65) - y) % band_h)
        # Makin ke atas makin sedikit lebih ramping (taper halus)
        t = (int(h * 0.65) - y) / max(1.0, h * 0.43)
        for x in range(int(w * 0.36), int(w * 0.62)):
            c = opx[x, src_y]
            if c[3] == 0:
                continue
            # Sedikit menyusut ke pusat poros x=0.49 saat naik
            cx = w * 0.49
            nx = int(round(cx + (x - cx) * (1.0 - 0.18 * t)))
            if 0 <= nx < w:
                opx[nx, y] = c
    return out


def bend_image_x(im: Image.Image, shift_fn) -> Image.Image:
    w, h = im.size
    out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    spx = im.load()
    opx = out.load()
    for y in range(h):
        dx = int(round(shift_fn(y / max(1.0, h - 1.0))))
        for x in range(w):
            c = spx[x, y]
            if c[3] == 0:
                continue
            nx = x + dx
            if 0 <= nx < w:
                opx[nx, y] = c
    return out


def remove_stray_components(im: Image.Image, min_ratio: float = 0.02) -> Image.Image:
    """Buang serpihan piksel melayang yang tidak menyambung ke pohon utama."""
    from collections import deque
    w, h = im.size
    px = im.load()
    seen = [[False] * w for _ in range(h)]
    comps: list[list[tuple[int, int]]] = []
    for y in range(h):
        for x in range(w):
            if px[x, y][3] > 128 and not seen[y][x]:
                q: deque[tuple[int, int]] = deque([(x, y)])
                seen[y][x] = True
                comp: list[tuple[int, int]] = []
                while q:
                    cx, cy = q.popleft()
                    comp.append((cx, cy))
                    for nx, ny in ((cx - 1, cy), (cx + 1, cy), (cx, cy - 1), (cx, cy + 1)):
                        if 0 <= nx < w and 0 <= ny < h and not seen[ny][nx] and px[nx, ny][3] > 128:
                            seen[ny][nx] = True
                            q.append((nx, ny))
                comps.append(comp)
    if not comps:
        return im
    largest = max(len(c) for c in comps)
    out = im.copy()
    opx = out.load()
    for comp in comps:
        if len(comp) < largest * min_ratio:
            for cx, cy in comp:
                opx[cx, cy] = (0, 0, 0, 0)
    return out


def add_clean_outline(im: Image.Image, radius: int = 3) -> Image.Image:
    w, h = im.size
    px = im.load()
    alpha = [[px[x, y][3] > 128 for x in range(w)] for y in range(h)]
    is_leaf = [[False] * w for _ in range(h)]
    for y in range(h):
        for x in range(w):
            if alpha[y][x]:
                r, g, b, _ = px[x, y]
                is_leaf[y][x] = g >= r - 4 and g >= b
    out = im.copy()
    opx = out.load()
    leaf_ol = (30, 44, 24, 255)
    bark_ol = (48, 30, 20, 255)
    r2 = radius * radius
    for y in range(h):
        for x in range(w):
            if alpha[y][x]:
                continue
            hit_leaf = False
            hit_bark = False
            for dy in range(-radius, radius + 1):
                ny = y + dy
                if ny < 0 or ny >= h:
                    continue
                for dx in range(-radius, radius + 1):
                    nx = x + dx
                    if nx < 0 or nx >= w or dx * dx + dy * dy > r2:
                        continue
                    if alpha[ny][nx]:
                        if is_leaf[ny][nx]:
                            hit_leaf = True
                        else:
                            hit_bark = True
                        break
                if hit_leaf:
                    break
            if hit_leaf:
                opx[x, y] = leaf_ol
            elif hit_bark:
                opx[x, y] = bark_ol
    return out


def paste_cluster(canvas: Image.Image, cl: Image.Image, cx: float, cy: float, scale_x: float = 1.0, scale_y: float = 1.0) -> None:
    cw, ch = canvas.size
    nw = max(1, int(round(cl.width * scale_x)))
    nh = max(1, int(round(cl.height * scale_y)))
    resized = cl.resize((nw, nh), Image.Resampling.NEAREST)
    px = int(round(cx * cw - nw * 0.5))
    py = int(round(cy * ch - nh * 0.5))
    canvas.alpha_composite(resized, (px, py))


def save_on_white(im: Image.Image, path: Path) -> None:
    bbox = im.getbbox()
    cropped = im.crop(bbox) if bbox else im
    pad = 20
    bg = Image.new("RGBA", (cropped.width + pad * 2, cropped.height + pad * 2), (255, 255, 255, 255))
    bg.alpha_composite(cropped, (pad, pad))
    bg.save(path)


def build_concepts() -> dict[str, Image.Image]:
    tall_full = irt.extract_clean_tree(Image.open(REF_DIR / "tree_tall_concept.png"))
    # Skala 1/2 (312x811): masih ~5x resolusi game, 4x lebih cepat & tetap tajam penuh
    tall_raw = tall_full.resize((tall_full.width // 2, tall_full.height // 2), Image.Resampling.NEAREST)
    w, h = tall_raw.size

    # Potong klaster daun utuh dari tree_tall_concept.png (box lebih longgar agar tepi bawah tidak terpotong rata)
    top_peak = crop_cluster(tall_raw, (0.22, 0.00, 0.86, 0.21))
    upper_left = crop_cluster(tall_raw, (0.04, 0.10, 0.55, 0.31))
    upper_right = crop_cluster(tall_raw, (0.45, 0.18, 0.97, 0.37))
    mid_left = crop_cluster(tall_raw, (0.00, 0.24, 0.56, 0.48))
    mid_right = crop_cluster(tall_raw, (0.36, 0.33, 1.00, 0.57))
    lower_left = crop_cluster(tall_raw, (0.02, 0.44, 0.48, 0.63))
    lower_right = crop_cluster(tall_raw, (0.43, 0.49, 0.87, 0.68))
    trunk = extract_clean_trunk(tall_raw)

    cw, ch = int(w * 1.24), int(h * 1.04)
    ox = (cw - w) // 2
    oy = ch - h

    def base_trunk_layer(bend_amp: float = 0.0) -> Image.Image:
        c = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        t_layer = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
        t_layer.alpha_composite(trunk, (ox, oy))
        if abs(bend_amp) > 0.1:
            t_layer = bend_image_x(t_layer, lambda yy: bend_amp * math.pow(max(0.0, 0.86 - yy) / 0.86, 1.8))
        c.alpha_composite(t_layer)
        return c

    # --- V2: Pohon tinggi asimetris elegan condong halus ke kanan ---
    v2 = base_trunk_layer(bend_amp=12.0)
    paste_cluster(v2, lower_right, 0.62, 0.57, 1.02, 1.02)
    paste_cluster(v2, lower_left, 0.40, 0.56, 0.94, 0.94)
    paste_cluster(v2, mid_right, 0.66, 0.43, 0.96, 0.96)
    paste_cluster(v2, mid_left, 0.36, 0.44, 0.94, 0.92)
    paste_cluster(v2, upper_left, 0.42, 0.28, 0.96, 0.96)
    paste_cluster(v2, upper_right, 0.66, 0.26, 0.94, 0.96)
    paste_cluster(v2, top_peak, 0.55, 0.13, 0.94, 0.96)
    v2 = remove_stray_components(v2)
    v2 = add_clean_outline(v2, radius=3)

    # --- V3: Pohon tinggi kanopi penuh membulat (dome rimbun di atas batang ramping) ---
    v3 = base_trunk_layer(bend_amp=-4.0)
    paste_cluster(v3, lower_right, 0.63, 0.56, 1.04, 1.00)
    paste_cluster(v3, lower_left, 0.37, 0.55, 1.02, 0.98)
    paste_cluster(v3, mid_left, 0.32, 0.41, 1.02, 1.02)
    paste_cluster(v3, mid_right, 0.68, 0.40, 1.02, 1.02)
    paste_cluster(v3, upper_right, 0.63, 0.24, 1.04, 1.00)
    paste_cluster(v3, upper_left, 0.37, 0.22, 1.04, 1.02)
    paste_cluster(v3, top_peak, 0.50, 0.14, 1.06, 0.92)
    paste_cluster(v3, upper_left, 0.49, 0.33, 0.88, 0.84)
    v3 = remove_stray_components(v3)
    v3 = add_clean_outline(v3, radius=3)

    # --- V4: Pohon tinggi ramping bertingkat (siluet runcing organik, bertingkat halus tanpa terputus) ---
    v4 = base_trunk_layer(bend_amp=4.0)
    paste_cluster(v4, lower_left, 0.36, 0.56, 0.96, 0.94)
    paste_cluster(v4, lower_right, 0.63, 0.58, 1.00, 0.96)
    paste_cluster(v4, mid_right, 0.60, 0.45, 0.92, 0.92)
    paste_cluster(v4, mid_left, 0.38, 0.44, 0.88, 0.88)
    paste_cluster(v4, upper_right, 0.57, 0.31, 0.88, 0.90)
    paste_cluster(v4, upper_left, 0.42, 0.26, 0.88, 0.90)
    paste_cluster(v4, top_peak, 0.51, 0.13, 0.88, 0.96)
    v4 = remove_stray_components(v4)
    v4 = add_clean_outline(v4, radius=3)

    results = {"v2": v2, "v3": v3, "v4": v4}
    for tag, img in results.items():
        save_on_white(img, REF_DIR / f"tree_tall_{tag}_concept.png")
    return {"v1": tall_full, **results}


def make_review_sheet(concepts: dict[str, Image.Image]) -> None:
    sprites: list[tuple[str, Image.Image]] = []
    for tag in ("v1", "v2", "v3", "v4"):
        clean = irt.extract_clean_tree(concepts[tag])
        sp = irt.prepare_direct_model(clean, 64, 124, 4)
        sprites.append((tag, sp))

    scale = 3
    cell_w, cell_h = 64 * scale + 24, 124 * scale + 44
    sheet = Image.new("RGBA", (cell_w * 4, cell_h * 2), (242, 242, 242, 255))
    dr = ImageDraw.Draw(sheet)
    dr.rectangle([(0, cell_h), (cell_w * 4, cell_h * 2)], fill=(96, 152, 74, 255))

    for i, (tag, sp) in enumerate(sprites):
        big = sp.resize((64 * scale, 124 * scale), Image.Resampling.NEAREST)
        x = i * cell_w + 12
        sheet.alpha_composite(big, (x, 30))
        dr.text((x + 6, 8), f"tree_tall_{tag} (3x)", fill=(20, 20, 20, 255))
        sheet.alpha_composite(big, (x, cell_h + 30))
        dr.text((x + 6, cell_h + 8), f"tree_tall_{tag} on grass", fill=(255, 255, 255, 255))

    SCRATCH_PREVIEW.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(SCRATCH_PREVIEW)
    print(f"Saved review sheet: {SCRATCH_PREVIEW}")


def export_all_biomes() -> None:
    """Ekspor v2, v3, v4 ke godot/assets/art/nature/ untuk semua 5 palet bioma tall + 8-frame sheet."""
    sources = {
        tag: irt.extract_clean_tree(Image.open(REF_DIR / f"tree_tall_{tag}_concept.png"))
        for tag in ("v2", "v3", "v4")
    }
    biomes = [
        ("tree_tall", 64, 124, 1.6, None, None),
        ("tree_tall_dark", 72, 138, 1.6, irt.PAL_DARK_FOREST, irt.BARK_FOREST),
        ("tree_tall_river", 64, 124, 1.6, irt.PAL_RIPARIAN_GREEN, irt.BARK_RIPARIAN),
        ("tree_tall_dry", 64, 124, 1.4, irt.PAL_DRY_GREEN, irt.BARK_DRY),
        ("tree_tall_snow", 68, 130, 1.4, irt.PAL_SNOW, irt.BARK_COLD),
    ]
    for base_name, fw, fh, sway, f_pal, b_pal in biomes:
        for tag, src in sources.items():
            irt.save_direct_variant(f"{base_name}_{tag}", src, fw, fh, sway, f_pal, b_pal)


if __name__ == "__main__":
    if "--export" in sys.argv:
        export_all_biomes()
    else:
        concepts = build_concepts()
        make_review_sheet(concepts)
        export_all_biomes()

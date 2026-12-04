#!/usr/bin/env python3
"""Process generated 2x2 pixel-art city building & yard structure sheets into clean Godot PNGs.

Applies:
1. Solid magenta (#FF00FF) flood-fill + inner-cavity removal + JPEG/anti-alias halo despill.
2. Largest-component + tiny-speck cleanup (zero floating stray pixels).
3. Exact scale-matched resizing (matching sp_city_buildings_basic.png / sp_city_buildings_services.png).
4. Crisp 48-color FASTOCTREE pixel-art quantization + crisp dark-umber silhouette cleanup.
5. Side-by-side self-review sheet next to existing sp_city_buildings_basic.png & hero_mc2 scale reference.
"""
from __future__ import annotations

from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SCRATCH = Path("/Users/herlambang/.gemini/antigravity/brain/28bde49f-0b05-4374-877e-787b1cb22455/scratch")
RAW_DIR = SCRATCH / "gen_raw"
OUT_BLDG = ROOT / "godot/assets/art/buildings"

# (sheet_filename, col, row, output_filename, (max_w, max_h), colors)
SPECS: list[tuple[str, int, int, str, tuple[int, int], int]] = [
    ("sheet1_city_buildings.png", 0, 0, "sp_b_wide_townhouse.png", (186, 174), 48),
    ("sheet1_city_buildings.png", 1, 0, "sp_b_corner_l_house.png", (186, 174), 48),
    ("sheet1_city_buildings.png", 0, 1, "sp_b_industrial_row.png", (186, 168), 48),
    ("sheet1_city_buildings.png", 1, 1, "sp_b_arena_hall.png", (184, 172), 48),
    ("sheet2_yard_structures.png", 0, 0, "sp_b_garden_shed.png", (96, 94), 36),
    ("sheet2_yard_structures.png", 1, 0, "sp_b_market_pavilion.png", (134, 102), 40),
    ("sheet2_yard_structures.png", 0, 1, "sp_b_yard_pergola.png", (126, 106), 40),
    ("sheet2_yard_structures.png", 1, 1, "sp_b_covered_well.png", (94, 102), 36),
]


def remove_magenta_bg(im: Image.Image) -> Image.Image:
    """Remove flat magenta (#FF00FF) background & cavities cleanly without eating reds/pinks."""
    arr = np.array(im.convert("RGBA"))
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)

    # Strong magenta: R & B high, G much lower, R and B relatively balanced
    is_mag = (
        (r > 150) & (b > 150) & (g < 125)
        & ((r - g) > 55) & ((b - g) > 55)
        & (np.abs(r - b) < 75)
    )

    bg = is_mag.copy()
    # Expand 2px into magenta anti-alias fringes directly touching bg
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

    # Despill subtle purplish rim tint on remaining border pixels
    a = out[:, :, 3] > 128
    pad_a = np.pad(a, 1, constant_values=False)
    rim = a & (~(pad_a[:-2, 1:-1] & pad_a[2:, 1:-1] & pad_a[1:-1, :-2] & pad_a[1:-1, 2:]))
    tint = rim & ((out[:, :, 0].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 20) & ((out[:, :, 2].astype(np.int32) - out[:, :, 1].astype(np.int32)) > 18)
    out[tint, 0] = np.clip(out[tint, 0].astype(np.int32) - 42, 24, 255).astype(np.uint8)
    out[tint, 2] = np.clip(out[tint, 2].astype(np.int32) - 48, 22, 255).astype(np.uint8)
    return Image.fromarray(out, "RGBA")


def keep_significant_components(im: Image.Image, min_ratio: float = 0.015) -> Image.Image:
    """Keep main object + any sizeable parts (e.g. urns beside pergola), removing tiny floating specks."""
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


def process_quadrant(
    sheet: Image.Image,
    col: int,
    row: int,
    target: tuple[int, int],
    colors: int,
) -> Image.Image:
    cw = sheet.width // 2
    ch = sheet.height // 2
    # Trim 4px off center seam just in case
    x0 = col * cw + (4 if col == 1 else 0)
    y0 = row * ch + (4 if row == 1 else 0)
    x1 = (col + 1) * cw - (4 if col == 0 else 0)
    y1 = (row + 1) * ch - (4 if row == 0 else 0)
    quad = sheet.crop((x0, y0, x1, y1))

    clean = remove_magenta_bg(quad)
    clean = keep_significant_components(clean, min_ratio=0.01)
    bbox = clean.getchannel("A").getbbox()
    if bbox is None:
        raise RuntimeError(f"Empty quadrant ({col}, {row})")
    clean = clean.crop(bbox)

    # Scale with LANCZOS for smooth downsampling from 1024-sheet, then hard alpha cutoff + crisp quantization
    scale = min((target[0] - 2) / clean.width, (target[1] - 2) / clean.height)
    nw = max(2, int(round(clean.width * scale)))
    nh = max(2, int(round(clean.height * scale)))
    resized = clean.resize((nw, nh), Image.Resampling.LANCZOS)

    arr = np.array(resized)
    mask = arr[:, :, 3] >= 145
    arr[~mask] = (0, 0, 0, 0)
    arr[mask, 3] = 255

    # Remove residual 1-2px magenta/pink rim pixels after downsampling
    r = arr[:, :, 0].astype(np.int32)
    g = arr[:, :, 1].astype(np.int32)
    b = arr[:, :, 2].astype(np.int32)
    pad_m = np.pad(mask, 1, constant_values=False)
    rim = mask & (~(pad_m[:-2, 1:-1] & pad_m[2:, 1:-1] & pad_m[1:-1, :-2] & pad_m[1:-1, 2:]))
    bad_mag = rim & ((r - g) > 35) & ((b - g) > 35) & (np.abs(r - b) < 70)
    arr[bad_mag] = (0, 0, 0, 0)
    mask = arr[:, :, 3] > 0

    # Quantize opaque RGB cleanly without dither for authentic pixel-art ramps
    rgb_im = Image.fromarray(arr[:, :, :3], "RGB").quantize(
        colors=colors,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    q_arr = np.array(rgb_im)
    final_arr = np.zeros((nh, nw, 4), dtype=np.uint8)
    final_arr[:, :, :3] = q_arr
    final_arr[:, :, 3] = np.where(mask, 255, 0)

    # Add 1px warm dark-umber silhouette outline (#2E1E22) where adjacent to transparent
    canvas_w = nw + 2
    canvas_h = nh + 2
    if canvas_w % 2 == 1:
        canvas_w += 1
    if canvas_h % 2 == 1:
        canvas_h += 1
    canvas = np.zeros((canvas_h, canvas_w, 4), dtype=np.uint8)
    ox = (canvas_w - nw) // 2
    oy = canvas_h - nh - 1
    canvas[oy : oy + nh, ox : ox + nw] = final_arr

    opaque = canvas[:, :, 3] > 0
    pad = np.pad(opaque, 1, constant_values=False)
    adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    outline = (~opaque) & adj
    canvas[outline] = (46, 30, 34, 255)  # #2E1E22 warm umber

    res = Image.fromarray(canvas, "RGBA")
    return keep_significant_components(res, min_ratio=0.01)


def recolor_roof_moss_green(im: Image.Image) -> Image.Image:
    """Shift terracotta-red roof shingles ONLY (strictly excluding timber beams & shutters) to rich moss-green."""
    arr = np.array(im.convert("RGBA"))
    h, w, _ = arr.shape
    out = arr.copy()
    for y in range(min(74, h)):
        for x in range(w):
            r, g, b, a = int(arr[y, x, 0]), int(arr[y, x, 1]), int(arr[y, x, 2]), int(arr[y, x, 3])
            if a < 128:
                continue
            # Exclude chimney at top-right
            if y < 34 and 88 <= x <= 118:
                continue
            # Exclude inner gable wall & upper window/beams below the left V-ridge
            # Peak of inner gable cream/beam triangle is around (x=40, y=38) sloping outward ~1.15
            if x < 68 and y > 36 + abs(x - 40) * 1.15:
                continue
            # On right wing, roof eave ends at y=72 (keep lower timber/plaster untouched)
            if x >= 68 and y > 71:
                continue
            # Only recolor terracotta roof red-oranges (exclude dark oak beams where r < 110 and warm wood highlights)
            if r >= 92 and not (r > 205 and g > 170) and (r - b) >= 34 and (r - g) >= 18:
                lum = 0.299 * r + 0.587 * g + 0.114 * b
                nr = int(np.clip(lum * 0.56, 36, 148))
                ng = int(np.clip(lum * 0.82 + 8, 52, 186))
                nb = int(np.clip(lum * 0.52 + 4, 34, 132))
                out[y, x, 0] = nr
                out[y, x, 1] = ng
                out[y, x, 2] = nb
    return Image.fromarray(out, "RGBA")


def main() -> None:
    loaded: dict[str, Image.Image] = {}
    outputs: list[tuple[str, Image.Image]] = []
    for sheet_name, col, row, out_name, target, colors in SPECS:
        sp = RAW_DIR / sheet_name
        if not sp.exists():
            raise FileNotFoundError(f"Missing raw sheet: {sp}")
        if sheet_name not in loaded:
            loaded[sheet_name] = Image.open(sp).convert("RGBA")
        im = process_quadrant(loaded[sheet_name], col, row, target, colors)
        if out_name == "sp_b_corner_l_house.png":
            im = recolor_roof_moss_green(im)
        im.save(OUT_BLDG / out_name, optimize=True)
        outputs.append((out_name, im))
        print(f"Saved {out_name}: {im.size}")

    # Build a side-by-side self-review preview next to existing sp_city_buildings_basic.png!
    ref = Image.open(ROOT / "godot/assets/art/buildings/sp_city_buildings_basic.png").convert("RGBA")
    ref_house = ref.crop((0, 0, 192, 192))
    ref_shop = ref.crop((192, 0, 384, 192))

    # 2 rows x 5 cols: [Ref Townhouse, 4 new buildings] on row 0; [Ref Shop, 4 new yard structures] on row 1
    cell_w, cell_h = 208, 206
    review = Image.new("RGBA", (cell_w * 5, cell_h * 2), (132, 128, 126, 255))
    draw = ImageDraw.Draw(review)
    grid_items = [
        ("REF: basic_townhouse", ref_house),
        outputs[0], outputs[1], outputs[2], outputs[3],
        ("REF: basic_shop", ref_shop),
        outputs[4], outputs[5], outputs[6], outputs[7],
    ]
    for idx, (label, im) in enumerate(grid_items):
        r, c = divmod(idx, 5)
        x0, y0 = c * cell_w, r * cell_h
        # Draw subtle checkerboard paving background
        draw.rectangle([x0 + 2, y0 + 2, x0 + cell_w - 3, y0 + cell_h - 3], outline=(85, 82, 80, 255))
        # Ground baseline line
        base_y = y0 + cell_h - 22
        draw.line([(x0 + 8, base_y), (x0 + cell_w - 8, base_y)], fill=(195, 190, 178, 255), width=2)
        px = x0 + (cell_w - im.width) // 2
        py = base_y - im.height
        review.alpha_composite(im, (px, py))
        # Draw a 24x48 cyan hero scale silhouette bar at right side of cell for instant scale check!
        draw.rectangle([x0 + cell_w - 28, base_y - 48, x0 + cell_w - 4, base_y], outline=(0, 230, 255, 200), width=1)
        draw.text((x0 + 8, base_y + 4), f"{label} ({im.width}x{im.height})", fill=(255, 255, 225, 255))

    review_path = SCRATCH / "new_buildings_self_review.png"
    review.save(review_path)
    print(f"Self-review sheet saved -> {review_path}")


if __name__ == "__main__":
    main()

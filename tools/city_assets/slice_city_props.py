#!/usr/bin/env python3
"""Slice & scale-harmonize crisp city & residential props from sp_city_props_basic.png into godot/assets/art/props/city/.

Scales each prop accurately relative to hero_mc2 (24x48 px), planter.png (37x31 px),
bench.png (49x34 px), and prop_woodpile.png (48x30 px) with crisp pixel quantization and
warm-umber (#2E1E22) outline integrity.
"""
from __future__ import annotations

from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
SHEET_PATH = ROOT / "godot/assets/art/props/sp_city_props_basic.png"
OUT_DIR = ROOT / "godot/assets/art/props/city"
CELL = 64

# (col, row, filename, scale_factor)
SLICES: list[tuple[int, int, str, float]] = [
    # Row 1: baskets & wooden barrel
    (0, 1, "city_basket_empty.png", 0.72),
    (1, 1, "city_basket_veg.png", 0.74),
    (2, 1, "city_basket_bread.png", 0.74),
    (3, 1, "city_barrel.png", 0.76),
    # Row 2: grain sacks & water barrel with bucket
    (0, 2, "city_sack_closed.png", 0.80),
    (1, 2, "city_sack_stack.png", 0.88),
    (2, 2, "city_sack_grain.png", 0.80),
    (3, 2, "city_water_barrel.png", 0.80),
    # Row 3: 4 residential flower/herb planter boxes (matches planter.png 37x31)
    (0, 3, "city_flowerbox_pink.png", 0.88),
    (1, 3, "city_flowerbox_white.png", 0.88),
    (2, 3, "city_flowerbox_yellow.png", 0.88),
    (3, 3, "city_herb_box.png", 0.88),
    # Row 4: stable / garrison yard props
    (0, 4, "city_hay_bale.png", 0.90),
    (1, 4, "city_hay_stack.png", 0.95),
    (2, 4, "city_hitch_post.png", 0.95),
    (3, 4, "city_feed_trough.png", 0.95),
    # Row 5: backyard & chore props
    (0, 5, "city_wood_shed.png", 1.00),
    (1, 5, "city_chop_stump.png", 0.80),
    (2, 5, "city_bucket.png", 0.68),
    (3, 5, "city_broom_bucket.png", 0.78),
    # Row 6: garden, pottery, wall lantern, stone bollard
    (0, 6, "city_watering_can.png", 0.68),
    (1, 6, "city_clay_pots.png", 0.78),
    (2, 6, "city_wall_lantern.png", 0.78),
    (3, 6, "city_stone_bollard.png", 0.78),
    # Row 7: market produce crates & trays
    (0, 7, "city_crate_apples.png", 0.78),
    (1, 7, "city_crate_veggies.png", 0.78),
    (2, 7, "city_tray_fish.png", 0.76),
    (3, 7, "city_tray_bread.png", 0.76),
    # Row 8: merchant stall / shopfront props
    (0, 8, "city_spice_shelf.png", 0.86),
    (1, 8, "city_fabric_bolts.png", 0.78),
    (2, 8, "city_pottery_set.png", 0.76),
    (3, 8, "city_meat_rack.png", 0.92),
    # Row 9: workbench / linen / rope
    (0, 9, "city_brass_scales.png", 0.70),
    (1, 9, "city_butcher_board.png", 0.72),
    (2, 9, "city_linen_stack.png", 0.76),
    (3, 9, "city_rope_coil.png", 0.72),
    # Row 10: crates & handcart
    (0, 10, "city_crate_empty.png", 0.78),
    (1, 10, "city_crate_fruit_open.png", 0.78),
    (2, 10, "city_crate_closed.png", 0.80),
    (3, 10, "city_handcart.png", 1.00),
]


def scale_crisp(im: Image.Image, scale: float) -> Image.Image:
    if abs(scale - 1.0) < 0.01:
        return im
    nw = max(4, int(round(im.width * scale)))
    nh = max(4, int(round(im.height * scale)))
    # Use nearest for super-crisp pixel preservation or box/lanczos + hard alpha + 24-color quantize
    resized = im.resize((nw, nh), Image.Resampling.LANCZOS)
    arr = np.array(resized)
    mask = arr[:, :, 3] >= 135
    arr[~mask] = (0, 0, 0, 0)
    arr[mask, 3] = 255
    rgb = Image.fromarray(arr[:, :, :3], "RGB").quantize(
        colors=24, method=Image.Quantize.FASTOCTREE, dither=Image.Dither.NONE
    ).convert("RGB")
    q = np.array(rgb)
    out = np.zeros((nh + 2, nw + 2, 4), dtype=np.uint8)
    out[1 : 1 + nh, 1 : 1 + nw, :3] = q
    out[1 : 1 + nh, 1 : 1 + nw, 3] = np.where(mask, 255, 0)
    # Restore crisp 1px warm-umber outline where downscaling thinned it
    opaque = out[:, :, 3] > 0
    pad = np.pad(opaque, 1, constant_values=False)
    adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    # Only reinforce outer outline on transparent pixels adjacent to light/mid pixels
    rim = (~opaque) & adj
    out[rim] = (46, 30, 34, 255)
    res = Image.fromarray(out, "RGBA")
    bb = res.getchannel("A").getbbox()
    return res.crop(bb) if bb else res


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    sheet = Image.open(SHEET_PATH).convert("RGBA")
    saved: list[tuple[str, Image.Image]] = []

    for col, row, name, scale in SLICES:
        cell = sheet.crop((col * CELL, row * CELL, (col + 1) * CELL, (row + 1) * CELL))
        alpha = cell.getchannel("A")
        bbox = alpha.getbbox()
        if bbox is None:
            raise RuntimeError(f"Empty cell ({col}, {row}) for {name}")
        cropped = scale_crisp(cell.crop(bbox), scale)
        w = cropped.width + 2
        h = cropped.height + 1
        if w % 2 == 1:
            w += 1
        if h % 2 == 1:
            h += 1
        out = Image.new("RGBA", (w, h), (0, 0, 0, 0))
        ox = (w - cropped.width) // 2
        oy = h - cropped.height
        out.alpha_composite(cropped, (ox, oy))
        out.save(OUT_DIR / name, optimize=True)
        saved.append((name, out))

    print(f"Sliced & scale-harmonized {len(saved)} crisp city props -> {OUT_DIR}")

    preview_path = Path(
        "/Users/herlambang/.gemini/antigravity/brain/28bde49f-0b05-4374-877e-787b1cb22455/scratch/city_props_contact.png"
    )
    cols = 8
    rows = (len(saved) + cols - 1) // cols
    tile_w, tile_h = 92, 76
    contact = Image.new("RGBA", (cols * tile_w, rows * tile_h), (126, 122, 120, 255))
    draw = ImageDraw.Draw(contact)
    for idx, (name, im) in enumerate(saved):
        r, c = divmod(idx, cols)
        x0, y0 = c * tile_w, r * tile_h
        base_y = y0 + tile_h - 18
        draw.rectangle([x0 + 2, y0 + 2, x0 + tile_w - 3, y0 + tile_h - 3], outline=(90, 86, 84, 255))
        draw.line([(x0 + 6, base_y), (x0 + tile_w - 6, base_y)], fill=(195, 190, 178, 255), width=1)
        # Hero scale reference box (24x48) on far right of cell
        draw.rectangle([x0 + tile_w - 22, base_y - 48, x0 + tile_w - 6, base_y], outline=(0, 220, 255, 120), width=1)
        px = x0 + (tile_w - 22 - im.width) // 2 + 4
        py = base_y - im.height
        contact.alpha_composite(im, (px, py))
        short = name.replace("city_", "").replace(".png", "")[:11]
        draw.text((x0 + 4, base_y + 3), f"{short} {im.width}x{im.height}", fill=(255, 255, 220, 255))
    contact.save(preview_path)
    print(f"Contact sheet saved -> {preview_path}")


if __name__ == "__main__":
    main()

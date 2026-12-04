#!/usr/bin/env python3
"""Generator aset batu pixel-art (top-down 3/4) untuk wilayah open-world Legenda Lumina.

Menghasilkan 8 sprite batu berfaset dengan pencahayaan kiri-atas, outline gelap 1px,
dan bayangan dasar agar menyatu dengan pohon & tanah GroundTerrain:
  - rock_small.png     (18x14) : kerikil / batu kecil walkable
  - rock_river.png     (22x16) : batu sungai halus basah walkable
  - rock_big.png       (30x24) : batu sedang berfaset (solid)
  - rock_moss.png      (30x24) : batu sedang berlumut (solid)
  - rock_snow.png      (30x24) : batu sedang bersalju (solid)
  - rock_dry.png       (28x22) : batu kering hangat (solid)
  - rock_boulder.png   (40x32) : bongkahan batu besar open-world (solid)
  - rock_moss_big.png  (40x32) : bongkahan batu besar berlumut (solid)
"""

from __future__ import annotations

import math
import os
from pathlib import Path
from typing import Callable
from PIL import Image

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / "godot" / "assets" / "art" / "nature"
PREVIEW_PATH = Path(
    "/Users/herlambang/.gemini/antigravity/brain/4cabaa61-3682-41b4-991b-6cd729d304da/scratch/rocks_preview.png"
)

# Palet batu (dark outline -> shadow -> mid-dark -> mid -> light -> highlight)
PAL_STONE = {
    "outline": (34, 38, 46, 255),
    "deep": (64, 72, 84, 255),
    "dark": (92, 102, 116, 255),
    "mid": (128, 138, 150, 255),
    "light": (166, 174, 182, 255),
    "hi": (204, 210, 214, 255),
}

PAL_DRY = {
    "outline": (48, 38, 34, 255),
    "deep": (86, 70, 60, 255),
    "dark": (118, 98, 82, 255),
    "mid": (152, 130, 108, 255),
    "light": (184, 162, 136, 255),
    "hi": (214, 194, 166, 255),
}

PAL_RIVER = {
    "outline": (30, 42, 52, 255),
    "deep": (58, 78, 92, 255),
    "dark": (84, 108, 122, 255),
    "mid": (116, 140, 152, 255),
    "light": (154, 176, 186, 255),
    "hi": (198, 216, 222, 255),
}

PAL_MOSS = {
    "dark": (54, 92, 46, 255),
    "mid": (82, 134, 58, 255),
    "light": (122, 174, 78, 255),
    "hi": (162, 204, 104, 255),
}

PAL_SNOW = {
    "shadow": (156, 182, 208, 255),
    "mid": (206, 224, 240, 255),
    "light": (236, 244, 250, 255),
    "hi": (252, 254, 255, 255),
}

SHADOW_RGBA = (24, 30, 34, 88)


def _hash2(x: int, y: int, seed: int) -> float:
    n = (x * 374761393 + y * 668265263 + seed * 1442695041) & 0xFFFFFFFF
    n = ((n ^ (n >> 13)) * 1274126177) & 0xFFFFFFFF
    return ((n ^ (n >> 16)) & 0xFFFF) / 65535.0


def _render_rock_cluster(
    w: int,
    h: int,
    lobes: list[tuple[float, float, float, float, float]],
    pal: dict[str, tuple[int, int, int, int]],
    seed: int = 1,
    overlay: str = "",
    cracks: list[tuple[tuple[int, int], tuple[int, int]]] | None = None,
) -> Image.Image:
    """Render cluster batu berfaset ke Image RGBA.

    lobes: list of (cx, cy, rx, ry, ridge_angle)
    """
    img = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = img.load()

    # 1) Hitung tinggi permukaan (heightfield) dan mask dari gabungan lobe batu
    mask = [[False] * w for _ in range(h)]
    height = [[0.0] * w for _ in range(h)]
    normal_l = [[0.0] * w for _ in range(h)]

    for y in range(h):
        for x in range(w):
            best_val = 0.0
            best_light = 0.0
            for idx, (cx, cy, rx, ry, angle) in enumerate(lobes):
                dx = (x - cx) / rx
                dy = (y - cy) / ry
                # Bentuk batu sedikit bersudut (superellipse + modulasi sudut)
                theta = math.atan2(dy, dx)
                facet = (
                    1.0
                    + 0.08 * math.cos(3.0 * theta + angle)
                    + 0.05 * math.sin(5.0 * theta - angle * 1.3)
                )
                # Bagian bawah agak rata supaya menapak ke tanah
                if dy > 0.25:
                    dy_adj = dy * 1.18
                else:
                    dy_adj = dy
                d = math.sqrt((dx * dx + dy_adj * dy_adj)) / facet
                if d < 1.0:
                    z = math.sqrt(max(0.0, 1.0 - d * d))
                    # Faset datar (quantize normal sedikit agar terasa seperti bidang batu)
                    nx = dx * 0.85 + 0.12 * math.cos(4.0 * theta + angle)
                    ny = dy_adj * 0.95 - 0.15
                    nz = max(0.15, z)
                    # Cahaya dari kiri atas (-0.55, -0.65, 0.52)
                    lit = (-0.58 * nx - 0.68 * ny + 0.56 * nz)
                    # Sedikit tekstur mikro
                    lit += (_hash2(x, y, seed + idx * 17) - 0.5) * 0.10
                    if z > best_val:
                        best_val = z
                        best_light = lit
            if best_val > 0.0:
                mask[y][x] = True
                height[y][x] = best_val
                normal_l[y][x] = best_light

    # 2) Bayangan dasar (contact shadow) tepat di bawah mask
    for y in range(h):
        for x in range(w):
            if not mask[y][x]:
                if (y > 0 and mask[y - 1][x]) or (y > 1 and mask[y - 2][x] and x > 0 and mask[y - 1][x - 1]):
                    px[x, y] = SHADOW_RGBA

    # 3) Isi warna batu berdasarkan tingkat cahaya (quantized ke 5 tone)
    for y in range(h):
        for x in range(w):
            if not mask[y][x]:
                continue
            lit = normal_l[y][x]
            # Tambah ambient occlusion di bagian paling bawah batu
            if y + 1 < h and not mask[y + 1][x]:
                lit -= 0.24
            elif y + 2 < h and not mask[y + 2][x]:
                lit -= 0.12

            if lit >= 0.56:
                col = pal["hi"]
            elif lit >= 0.30:
                col = pal["light"]
            elif lit >= 0.04:
                col = pal["mid"]
            elif lit >= -0.22:
                col = pal["dark"]
            else:
                col = pal["deep"]
            px[x, y] = col

    # 4) Retakan / garis faset internal halus
    if cracks:
        for (x0, y0), (x1, y1) in cracks:
            steps = max(abs(x1 - x0), abs(y1 - y0), 1)
            for i in range(steps + 1):
                cx = round(x0 + (x1 - x0) * i / steps)
                cy = round(y0 + (y1 - y0) * i / steps)
                if 0 <= cx < w and 0 <= cy < h and mask[cy][cx]:
                    px[cx, cy] = pal["deep"]
                    # Highlight tipis di sebelah kiri-atas retakan
                    if cx - 1 >= 0 and cy - 1 >= 0 and mask[cy - 1][cx - 1]:
                        if normal_l[cy - 1][cx - 1] > 0.15:
                            px[cx - 1, cy - 1] = pal["light"]

    # 5) Overlay lumut atau salju di permukaan atas batu
    if overlay == "moss":
        for y in range(h):
            for x in range(w):
                if not mask[y][x]:
                    continue
                # Lumut tumbuh di bagian atas dan sisi kiri-atas yang cukup datar
                # Cek jarak dari tepi atas mask pada kolom x
                top_dist = 0
                while y - top_dist - 1 >= 0 and mask[y - top_dist - 1][x]:
                    top_dist += 1
                wave = int(2.2 * math.sin(x * 0.45 + seed) + 1.5 * _hash2(x, 0, seed + 99))
                max_depth = 4 + wave
                if top_dist <= max_depth and normal_l[y][x] > -0.05:
                    lit = normal_l[y][x]
                    if top_dist == max_depth:
                        px[x, y] = PAL_MOSS["dark"]
                    elif lit > 0.48:
                        px[x, y] = PAL_MOSS["hi"]
                    elif lit > 0.22:
                        px[x, y] = PAL_MOSS["light"]
                    else:
                        px[x, y] = PAL_MOSS["mid"]
    elif overlay == "snow":
        for y in range(h):
            for x in range(w):
                if not mask[y][x]:
                    continue
                top_dist = 0
                while y - top_dist - 1 >= 0 and mask[y - top_dist - 1][x]:
                    top_dist += 1
                wave = int(2.4 * math.sin(x * 0.38 + seed + 1.2) + 1.2 * _hash2(x, 1, seed + 55))
                max_depth = 5 + wave
                if top_dist <= max_depth and normal_l[y][x] > -0.10:
                    lit = normal_l[y][x]
                    if top_dist == max_depth:
                        px[x, y] = PAL_SNOW["shadow"]
                    elif lit > 0.50:
                        px[x, y] = PAL_SNOW["hi"]
                    elif lit > 0.20:
                        px[x, y] = PAL_SNOW["light"]
                    else:
                        px[x, y] = PAL_SNOW["mid"]

    # 6) Outline 1px di sekeliling siluet batu (4-arah)
    outline_pts: list[tuple[int, int]] = []
    for y in range(h):
        for x in range(w):
            if mask[y][x]:
                continue
            for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                if 0 <= nx < w and 0 <= ny < h and mask[ny][nx]:
                    outline_pts.append((x, y))
                    break
    for x, y in outline_pts:
        px[x, y] = pal["outline"]

    return img


def build_all() -> dict[str, Image.Image]:
    sprites: dict[str, Image.Image] = {}

    # 1. rock_small (18x14) - sepasang batu kecil / kerikil
    sprites["rock_small"] = _render_rock_cluster(
        18,
        14,
        lobes=[
            (7.5, 7.5, 5.2, 4.0, 0.4),
            (12.8, 9.2, 3.2, 2.5, 1.7),
        ],
        pal=PAL_STONE,
        seed=11,
    )

    # 2. rock_river (22x16) - batu sungai licin & bulat
    sprites["rock_river"] = _render_rock_cluster(
        22,
        16,
        lobes=[
            (9.0, 8.8, 6.8, 4.4, 0.1),
            (15.6, 10.2, 4.2, 3.0, 2.2),
        ],
        pal=PAL_RIVER,
        seed=23,
    )

    # 3. rock_big (30x24) - batu sedang berfaset + batu pendamping
    sprites["rock_big"] = _render_rock_cluster(
        30,
        24,
        lobes=[
            (13.5, 12.8, 10.2, 8.2, 0.6),
            (21.5, 16.0, 5.8, 4.6, 2.1),
            (6.8, 16.5, 4.4, 3.6, 1.1),
        ],
        pal=PAL_STONE,
        seed=37,
        cracks=[((12, 10), (16, 16)), ((16, 16), (14, 19))],
    )

    # 4. rock_moss (30x24) - batu sedang berlumut
    sprites["rock_moss"] = _render_rock_cluster(
        30,
        24,
        lobes=[
            (14.5, 13.0, 10.6, 8.0, 1.2),
            (7.2, 16.2, 5.0, 4.0, 0.3),
            (22.2, 16.8, 4.8, 3.6, 2.4),
        ],
        pal=PAL_STONE,
        seed=49,
        overlay="moss",
        cracks=[((15, 12), (18, 18))],
    )

    # 5. rock_snow (30x24) - batu sedang bersalju
    sprites["rock_snow"] = _render_rock_cluster(
        30,
        24,
        lobes=[
            (15.0, 12.6, 10.5, 8.4, 0.8),
            (7.5, 16.4, 5.2, 3.8, 1.9),
            (22.6, 16.2, 4.8, 3.8, 0.2),
        ],
        pal=PAL_STONE,
        seed=61,
        overlay="snow",
        cracks=[((13, 13), (11, 19))],
    )

    # 6. rock_dry (28x22) - batu kering hangat (padang angin / jalan raya lama)
    sprites["rock_dry"] = _render_rock_cluster(
        28,
        22,
        lobes=[
            (13.0, 11.8, 9.6, 7.6, 0.9),
            (20.6, 14.8, 5.2, 4.0, 2.5),
        ],
        pal=PAL_DRY,
        seed=73,
        cracks=[((11, 9), (15, 15))],
    )

    # 7. rock_boulder (40x32) - bongkahan batu besar open-world
    sprites["rock_boulder"] = _render_rock_cluster(
        40,
        32,
        lobes=[
            (19.0, 16.5, 14.2, 11.4, 0.5),
            (9.2, 21.5, 6.8, 5.4, 1.8),
            (30.2, 21.8, 6.8, 5.2, 2.7),
            (16.0, 11.0, 8.5, 6.2, 0.2),
        ],
        pal=PAL_STONE,
        seed=89,
        cracks=[((17, 11), (22, 19)), ((22, 19), (20, 25)), ((12, 17), (15, 23))],
    )

    # 8. rock_moss_big (40x32) - bongkahan batu besar berlumut
    sprites["rock_moss_big"] = _render_rock_cluster(
        40,
        32,
        lobes=[
            (20.0, 16.8, 14.5, 11.2, 1.1),
            (9.8, 21.6, 6.8, 5.2, 0.4),
            (30.4, 21.4, 6.6, 5.2, 2.2),
            (22.5, 11.6, 8.0, 6.0, 1.5),
        ],
        pal=PAL_STONE,
        seed=101,
        overlay="moss",
        cracks=[((18, 14), (21, 24)), ((26, 16), (29, 22))],
    )

    OUT_DIR.mkdir(parents=True, exist_ok=True)
    for name, img in sprites.items():
        img.save(OUT_DIR / f"{name}.png")

    # Buat preview 3x di atas rumput & putih untuk self-review
    scale = 3
    cols = 4
    rows = 2
    cell_w = 46 * scale
    cell_h = 38 * scale
    pad = 12
    prev_w = cols * cell_w + pad * 2
    prev_h = rows * cell_h * 2 + pad * 3
    prev = Image.new("RGBA", (prev_w, prev_h), (240, 240, 240, 255))

    names = list(sprites.keys())
    # Panel atas: latar rumput hijau (mirip GroundTerrain)
    grass_bg = Image.new("RGBA", (prev_w - pad * 2, rows * cell_h), (124, 168, 78, 255))
    prev.paste(grass_bg, (pad, pad))
    # Panel bawah: latar putih
    white_bg = Image.new("RGBA", (prev_w - pad * 2, rows * cell_h), (255, 255, 255, 255))
    prev.paste(white_bg, (pad, pad * 2 + rows * cell_h))

    for i, name in enumerate(names):
        r = i // cols
        c = i % cols
        im = sprites[name]
        up = im.resize((im.width * scale, im.height * scale), Image.Resampling.NEAREST)
        cx = pad + c * cell_w + (cell_w - up.width) // 2
        cy_top = pad + r * cell_h + (cell_h - up.height) // 2
        cy_bot = pad * 2 + rows * cell_h + r * cell_h + (cell_h - up.height) // 2
        prev.alpha_composite(up, (cx, cy_top))
        prev.alpha_composite(up, (cx, cy_bot))

    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)
    prev.save(PREVIEW_PATH)
    print(f"Generated {len(sprites)} rock assets -> {OUT_DIR}")
    print(f"Preview saved -> {PREVIEW_PATH}")
    return sprites


if __name__ == "__main__":
    build_all()

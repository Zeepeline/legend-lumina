#!/usr/bin/env python3
"""Bangun tekstur tanah Desa Lumina (1024x720) mengikuti gambar referensi layout desa pemilik (2026-12-01 v2).

Menghasilkan:
  tools/ground_src/gnd_village_custom.png
  godot/assets/art/ground/gnd_village_custom.png
"""
from pathlib import Path
import sys
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

ROOT = Path(__file__).resolve().parent.parent
sys.path.insert(0, str(ROOT / "tools"))
import build_city_ground as G  # noqa: E402

W, H = 1024, 720


def _draw_stairs(arr: np.ndarray, cx: int, cy: int, w: int = 38, h: int = 24, steps: int = 5) -> None:
    x0, y0 = cx - w // 2, cy - h // 2
    x1, y1 = x0 + w, y0 + h
    arr[max(0, y0):min(H, y1), max(0, x0 - 3):min(W, x0)] = (106, 78, 52)
    arr[max(0, y0):min(H, y1), max(0, x1):min(W, x1 + 3)] = (106, 78, 52)
    step_h = max(2, h // steps)
    for i in range(steps):
        sy0 = y0 + i * step_h
        sy1 = min(y1, sy0 + step_h)
        arr[sy0:sy1, x0:x1] = (212, 186, 146)
        arr[sy0:min(sy0 + 1, sy1), x0:x1] = (238, 218, 182)
        arr[max(sy0, sy1 - 1):sy1, x0:x1] = (142, 114, 82)


def _draw_farm_bed(arr: np.ndarray, x0: int, y0: int, x1: int, y1: int) -> None:
    """Petak ladang tanah garap beralur cokelat."""
    arr[y0:y1, x0:x1] = (146, 98, 56)
    for y in range(y0 + 3, y1 - 2, 6):
        arr[y:min(y + 2, y1), x0 + 3:x1 - 3] = (176, 124, 74)
        arr[min(y + 2, y1 - 1):min(y + 4, y1), x0 + 3:x1 - 3] = (114, 74, 42)
    arr[y0:y0 + 2, x0:x1] = (92, 58, 34)
    arr[y1 - 2:y1, x0:x1] = (92, 58, 34)
    arr[y0:y1, x0:x0 + 2] = (92, 58, 34)
    arr[y0:y1, x1 - 2:x1] = (92, 58, 34)


def _draw_stone_wall_band(arr: np.ndarray, mask: np.ndarray) -> None:
    rng = np.random.default_rng(7)
    h, w = mask.shape
    out_edge = ndimage.binary_dilation(mask, np.ones((3, 3))) & ~mask
    top = mask & ~np.roll(mask, 3, axis=0)
    bot = mask & ~np.roll(mask, -3, axis=0)
    yy, xx = np.indices((h, w))
    brick = ((xx + (yy // 6) * 4) % 10 == 0) | (yy % 6 == 0)
    noise = rng.integers(-12, 13, (h, w, 1))
    base = np.clip(np.full((h, w, 3), (124, 118, 108), dtype=np.int16) + noise, 0, 255).astype(np.uint8)
    arr[out_edge] = (62, 58, 52)
    arr[mask] = base[mask]
    arr[mask & brick] = (84, 78, 70)
    arr[top] = (168, 162, 146)
    arr[bot] = (86, 80, 72)


def build_village_ground() -> None:
    warm = lambda t, k, o: np.clip(t.astype(float) * np.array(k) + np.array(o), 0, 255).astype(np.uint8)
    grass_t = warm(G.make_grass_tile(), [0.88, 1.08, 0.48], [14, 16, 0])
    lawn_t = warm(G.make_grass_tile(), [0.96, 1.12, 0.52], [18, 20, 4])
    ground = G.tiled(grass_t, W, H)

    # 1. Mask jalan tanah bersih & lebar (minimal 36-44 px agar 100% utuh di TileMapLayer)
    road_im = Image.new("L", (W, H), 0)
    rd = ImageDraw.Draw(road_im)

    def path(pts: list[tuple[int, int]], w: int) -> None:
        for i in range(len(pts) - 1):
            rd.line([pts[i], pts[i + 1]], fill=255, width=w)
            x, y = pts[i]
            rd.ellipse([x - w // 2, y - w // 2, x + w // 2, y + w // 2], fill=255)
        x, y = pts[-1]
        rd.ellipse([x - w // 2, y - w // 2, x + w // 2, y + w // 2], fill=255)

    # Poros utara-selatan utama (x=512) — lebar 48 px (3 ubin penuh) agar 100% utuh di TileMapLayer
    path([(512, 0), (512, 720)], 48)
    # Jalan horizontal atas (x=216 -> Timur ke Meadow x=1024)
    path([(216, 188), (216, 224), (1024, 224)], 48)
    # Cabang tangga kecil NE
    path([(712, 224), (712, 164)], 42)
    # Jalan horizontal tengah + belok barat daya ke Danau (x=0, y=434)
    path([(744, 368), (264, 368), (190, 434), (0, 434)], 48)
    # Penghubung vertikal kiri (x=264) & kanan (x=744)
    path([(264, 224), (264, 368)], 46)
    path([(744, 224), (744, 524)], 46)
    # Jalan horizontal bawah + lekuk kiri-bawah & cabang tangga SE
    path([(278, 610), (278, 524), (744, 524), (824, 580)], 46)

    road_mask = ndimage.gaussian_filter(np.array(road_im, dtype=float), 1.5) > 110

    # 2. 10 kavling rumput organik bersih sesuai referensi
    lawn_im = Image.new("L", (W, H), 0)
    ld = ImageDraw.Draw(lawn_im)
    lots = [
        (236, 104, 356, 192),   # NW1 (HouseJoko)
        (378, 144, 474, 198),   # NW2 (HouseDarto)
        (550, 124, 678, 196),   # NE1 (Inn)
        (316, 250, 444, 336),   # Mid_W1 (HouseLastri)
        (578, 250, 704, 336),   # Mid_E1 (MarketStall)
        (300, 396, 444, 482),   # Mid_W2 (HouseArka)
        (578, 396, 704, 482),   # Mid_E2 (Blacksmith)
        (96, 540, 250, 626),    # Bot_FarW (HouseEast)
        (310, 550, 442, 628),   # Bot_W (HouseSouth)
        (584, 550, 714, 628),   # Bot_E
    ]
    for x0, y0, x1, y1 in lots:
        ld.rounded_rectangle([x0, y0, x1, y1], radius=18, fill=255)
    lawn_mask = (np.array(lawn_im) > 0) & ~road_mask

    ground[lawn_mask] = G.tiled(lawn_t, W, H)[lawn_mask]
    lawn_edge = ndimage.binary_dilation(lawn_mask, np.ones((5, 5))) & ~lawn_mask & ~road_mask
    ground[lawn_edge] = (128, 174, 56)

    # 3. Tekstur jalan tanah murni seragam agar 100% terbaca sebagai ubin dirt oleh generate_tilemaps.gd
    ground[road_mask] = (210, 168, 114)

    # 4. 3 petak ladang tanah garap (1 kiri tengah, 2 kanan tengah)
    _draw_farm_bed(ground, 78, 264, 224, 358)
    _draw_farm_bed(ground, 788, 264, 954, 342)
    _draw_farm_bed(ground, 792, 396, 954, 484)

    out1 = ROOT / "tools/ground_src/gnd_village_custom.png"
    out2 = ROOT / "godot/assets/art/ground/gnd_village_custom.png"
    Image.fromarray(ground).save(out1)
    Image.fromarray(ground).save(out2)
    print(f"Saved {out2} ({W}x{H})")


if __name__ == "__main__":
    build_village_ground()

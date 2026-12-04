#!/usr/bin/env python3
"""Bangun varian tekstur zirah badan untuk tokoh utama dari `godot/assets/char_parts_fill.png`:
- `char_parts_armor_leather.png` (leather_vest)
- `char_parts_armor_chain.png`   (iron_chainmail)
- `char_parts_armor_stone.png`   (stone_armor)

Hanya piksel tunik/baju di baris badan (y=32..63) yang dipetakan ulang berdasarkan luminance halus,
sedangkan kepala (y=0..31), leher kulit, dan celana pendek bawah tetap utuh 100%.
"""
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC = ROOT / "godot" / "assets" / "char_parts_fill.png"

# Ramp 4 titik [shadow_deep, mid_dark, mid_light, highlight] yang selaras dengan ikon ic_arm_*.png
ARMOR_RAMPS = {
    "tunic_red": np.array([
        [88, 22, 28],
        [146, 40, 44],
        [200, 68, 64],
        [236, 118, 98],
    ], dtype=np.float32),
    "leather": np.array([
        [82, 42, 30],
        [134, 72, 46],
        [183, 110, 70],
        [226, 156, 106],
    ], dtype=np.float32),
    "chain": np.array([
        [62, 74, 98],
        [104, 122, 152],
        [160, 178, 206],
        [222, 234, 246],
    ], dtype=np.float32),
    "stone": np.array([
        [34, 40, 74],
        [58, 68, 114],
        [96, 108, 156],
        [188, 166, 116],
    ], dtype=np.float32),
}


def sample_ramp(ramp: np.ndarray, t: np.ndarray) -> np.ndarray:
    u = np.clip(t, 0.0, 1.0) * (len(ramp) - 1)
    idx = np.minimum(u.astype(int), len(ramp) - 2)
    f = (u - idx)[..., None]
    return np.clip(np.round(ramp[idx] * (1.0 - f) + ramp[idx + 1] * f), 0, 254).astype(np.uint8)


def recolor_torso(base_img: np.ndarray, ramp: np.ndarray) -> np.ndarray:
    out = base_img.copy()
    for col in range(5):
        x0, x1 = col * 32, (col + 1) * 32
        cell = out[32:64, x0:x1].copy()
        al = cell[..., 3] > 0
        ys = np.nonzero(al.any(1))[0]
        if len(ys) == 0:
            continue
        rgb = cell[..., :3].astype(np.float32)
        lum = 0.299 * rgb[..., 0] + 0.587 * rgb[..., 1] + 0.114 * rgb[..., 2]
        # Tunik asli MC berwarna krem-linen terang (lum >= 115, saturasi rendah);
        # celana di bawah berwarna cokelat tua gelap (lum < 105), dan kulit leher di atas kemerahan (R - B > 42).
        is_skin_neck = (rgb[..., 0] - rgb[..., 2] > 42.0) & (np.arange(32)[:, None] <= ys.min() + 2)
        is_pants = lum < 108.0
        tunic_mask = al & (~is_skin_neck) & (~is_pants)
        if not tunic_mask.any():
            continue
        vals = lum[tunic_mask]
        lo, hi = np.percentile(vals, 5), np.percentile(vals, 96)
        denom = max(hi - lo, 12.0)
        norm_t = (vals - lo) / denom
        cell[tunic_mask, :3] = sample_ramp(ramp, norm_t)
        out[32:64, x0:x1] = cell
    return out


def main() -> None:
    src = np.array(Image.open(SRC).convert("RGBA"))
    for key, ramp in ARMOR_RAMPS.items():
        dst = ROOT / "godot" / "assets" / f"char_parts_armor_{key}.png"
        arr = recolor_torso(src, ramp)
        Image.fromarray(arr).save(dst, format="PNG", optimize=True)
        print(f"ok {dst.relative_to(ROOT)} ({arr.shape[1]}x{arr.shape[0]})")


if __name__ == "__main__":
    main()

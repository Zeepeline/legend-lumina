#!/usr/bin/env python3
"""Bersihkan tekstur zirah/logam yang berbintik pada spritesheet pixel art:
- Menjaga 100% asli warna kulit, jubah biru, emas/sabuk, mata, dan garis tepi gelap.
- Hanya piksel abu-abu zirah (saturasi rendah, bukan outline) yang dirapikan ke 4 tingkat baja tegas + despeckle.

Pemakaian:
    python3 tools/rig/clean_sheet_palette.py <sheet.png> [--preview /tmp/cmp.png] [--apply]
"""
from __future__ import annotations

import sys
from pathlib import Path
import numpy as np
from PIL import Image

# 4 tingkat baja tegas (gelap, dasar, terang, kilap)
STEEL_RAMP = np.array([
    [76, 80, 92],
    [118, 123, 138],
    [164, 170, 184],
    [214, 220, 232],
], dtype=np.uint8)
STEEL_LUMA = np.array([80.0, 123.0, 170.0, 220.0])


def clean_armor(im: Image.Image) -> Image.Image:
    rgba = np.array(im.convert("RGBA"))
    r = rgba[..., 0].astype(np.float32)
    g = rgba[..., 1].astype(np.float32)
    b = rgba[..., 2].astype(np.float32)
    alpha = rgba[..., 3]
    mask = alpha > 128

    luma = 0.299 * r + 0.587 * g + 0.114 * b
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)

    # Piksel zirah abu-abu: bukan transparan, bukan outline gelap (luma >= 55), saturasi rendah (sat <= 26)
    armor_mask = mask & (luma >= 55.0) & (sat <= 26.0)

    out = rgba.copy()
    # Petakan piksel zirah ke 4 tingkat baja terdekat
    idx = np.argmin(np.abs(luma[..., None] - STEEL_LUMA[None, None, :]), axis=-1)
    mapped = STEEL_RAMP[idx]
    out[armor_mask, :3] = mapped[armor_mask]

    # Despeckle khusus piksel zirah interior (hapus bintik 1x1)
    res = out.copy()
    up = out[:-2, 1:-1, :3]
    dn = out[2:, 1:-1, :3]
    lf = out[1:-1, :-2, :3]
    rt = out[1:-1, 2:, :3]
    ct = out[1:-1, 1:-1, :3]
    m_in = armor_mask[1:-1, 1:-1] & mask[:-2, 1:-1] & mask[2:, 1:-1] & mask[1:-1, :-2] & mask[1:-1, 2:]
    isolated = m_in & np.any(ct != up, axis=-1) & np.any(ct != dn, axis=-1) & np.any(ct != lf, axis=-1) & np.any(ct != rt, axis=-1)

    ys, xs = np.nonzero(isolated)
    for y, x in zip(ys, xs):
        neigh = [tuple(up[y, x]), tuple(dn[y, x]), tuple(lf[y, x]), tuple(rt[y, x])]
        best = max(set(neigh), key=neigh.count)
        res[y + 1, x + 1, :3] = best

    return Image.fromarray(res, mode="RGBA")


def main() -> None:
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)
    path = Path(sys.argv[1])
    preview_path = Path(sys.argv[sys.argv.index("--preview") + 1]) if "--preview" in sys.argv else None

    orig = Image.open(path).convert("RGBA")
    cleaned = clean_armor(orig)

    if preview_path is not None:
        cell = 88
        b0 = orig.crop((0, 0, cell, cell))
        a0 = cleaned.crop((0, 0, cell, cell))
        cmp = Image.new("RGBA", (cell * 2, cell), (56, 56, 60, 255))
        cmp.paste(b0, (0, 0), b0)
        cmp.paste(a0, (cell, 0), a0)
        cmp = cmp.resize((cell * 2 * 5, cell * 5), Image.Resampling.NEAREST)
        cmp.save(preview_path)
        print(f"preview saved: {preview_path}")

    if "--apply" in sys.argv:
        cleaned.save(path, format="PNG", optimize=True, compress_level=9)
        print(f"ok cleaned {path} ({path.stat().st_size / 1024:.1f} KB)")


if __name__ == "__main__":
    main()

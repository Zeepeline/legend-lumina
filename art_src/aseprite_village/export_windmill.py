#!/usr/bin/env python3
"""Ekspor 5 layer Aseprite `windmill_clean.aseprite` menjadi `sp_b_windmill.png` (200x258)
dan audit kemurnian piksel + `sp_b_blades_rot.png` (5184x216).
"""

from __future__ import annotations

from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC_ASE = ROOT / "tools" / "aseprite_village" / "windmill_clean.aseprite"
OUT_WM = ROOT / "godot" / "assets" / "art" / "buildings" / "sp_b_windmill.png"
OUT_BLADES = ROOT / "godot" / "assets" / "art" / "buildings" / "sp_b_blades_rot.png"
ASEPRITE_BIN = Path("/opt/homebrew/bin/aseprite")


def audit_image(name: str, img: Image.Image, expected_size: tuple[int, int]) -> tuple[tuple[int, int, int, int], int]:
    assert img.size == expected_size, f"{name}: ukuran {img.size} != {expected_size}"
    w, h = img.size
    px = img.load()
    xs: list[int] = []
    ys: list[int] = []
    colors: set[tuple[int, int, int]] = set()
    black = 0
    semi = 0
    for y in range(h):
        for x in range(w):
            r, g, b, a = px[x, y]
            if 0 < a < 255:
                semi += 1
            elif a == 255:
                xs.append(x)
                ys.append(y)
                colors.add((r, g, b))
                if (r, g, b) == (0, 0, 0):
                    black += 1
    assert xs and ys, f"{name}: gambar kosong!"
    assert black == 0, f"{name}: ditemukan {black} piksel #000000"
    assert semi == 0, f"{name}: ditemukan {semi} piksel semi-alpha"
    return (min(xs), min(ys), max(xs), max(ys)), len(colors)


def main() -> None:
    if not SRC_ASE.exists():
        raise FileNotFoundError(f"Master Aseprite tidak ditemukan: {SRC_ASE}")
    with tempfile.TemporaryDirectory(prefix="wm_exp_") as tmp:
        tmp_png = Path(tmp) / "sp_b_windmill.png"
        subprocess.run(
            [str(ASEPRITE_BIN), "-b", str(SRC_ASE), "--save-as", str(tmp_png)],
            check=True,
            stdout=subprocess.PIPE,
            stderr=subprocess.PIPE,
        )
        wm = Image.open(tmp_png).convert("RGBA")

    bbox_wm, cols_wm = audit_image("sp_b_windmill.png", wm, (200, 258))
    wm.save(OUT_WM, format="PNG")
    print(f"sp_b_windmill.png   200x258   bbox={bbox_wm}  colors={cols_wm}  blk=0  semi=0")

    bl = Image.open(OUT_BLADES).convert("RGBA")
    bbox_bl, cols_bl = audit_image("sp_b_blades_rot.png", bl, (5184, 216))
    print(f"sp_b_blades_rot.png 5184x216  bbox={bbox_bl}  colors={cols_bl}  blk=0  semi=0")


if __name__ == "__main__":
    main()

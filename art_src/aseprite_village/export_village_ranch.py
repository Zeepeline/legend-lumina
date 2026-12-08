#!/usr/bin/env python3
"""Ekspor 7 layer Aseprite VillageRanch menjadi 7 PNG utama siap pakai Godot + audit 4 sprite gerbang."""

from __future__ import annotations

from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC_ASE = ROOT / "tools" / "aseprite_village" / "village_ranch_clean.aseprite"
OUT_DIR = ROOT / "godot" / "assets" / "art" / "buildings" / "layered"
ASEPRITE_BIN = Path("/opt/homebrew/bin/aseprite")

MAIN_LAYERS: list[tuple[str, str]] = [
    ("PorchFloor", "village_ranch_porch_floor.png"),
    ("NorthFence", "village_ranch_north_fence.png"),
    ("Body", "village_ranch_body.png"),
    ("BayPosts", "village_ranch_bay_posts.png"),
    ("PenFront", "village_ranch_pen_front.png"),
    ("FrontRailing", "village_ranch_front_railing.png"),
    ("Roof", "village_ranch_roof.png"),
]

GATE_FILES: list[tuple[str, tuple[int, int]]] = [
    ("village_ranch_south_gate_open.png", (84, 32)),
    ("village_ranch_south_gate_closed.png", (84, 32)),
    ("village_ranch_pen_gate_open.png", (52, 28)),
    ("village_ranch_pen_gate_closed.png", (52, 28)),
]


def export_layer(layer_name: str, out_png: Path) -> Image.Image:
    cmd = [
        str(ASEPRITE_BIN),
        "-b",
        "--layer",
        layer_name,
        str(SRC_ASE),
        "--save-as",
        str(out_png),
    ]
    subprocess.run(cmd, check=True, stdout=subprocess.PIPE, stderr=subprocess.PIPE)
    return Image.open(out_png).convert("RGBA")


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
    if not ASEPRITE_BIN.exists():
        raise FileNotFoundError(f"CLI Aseprite tidak ditemukan: {ASEPRITE_BIN}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    all_colors: set[tuple[int, int, int]] = set()
    print(f"{'Layer':<18} {'Size':<10} {'BBox (x0..x1, y0..y1)':<24} {'Colors':>6} {'Blk':>4} {'Semi':>5}  File")
    print("-" * 98)

    with tempfile.TemporaryDirectory(prefix="ranch_exp_") as tmp:
        tmp_dir = Path(tmp)
        for layer_name, fname in MAIN_LAYERS:
            img = export_layer(layer_name, tmp_dir / fname)
            dst = OUT_DIR / fname
            bbox, n_cols = audit_image(fname, img, (432, 248))
            img.save(dst, format="PNG")
            all_colors |= {c[:3] for c in img.get_flattened_data() if c[3] == 255}
            bbox_str = f"({bbox[0]}..{bbox[2]}, {bbox[1]}..{bbox[3]})"
            print(f"{layer_name:<18} {img.size[0]}x{img.size[1]:<5} {bbox_str:<24} {n_cols:>6} {0:>4} {0:>5}  {dst.relative_to(ROOT)}")

    for gfname, exp_sz in GATE_FILES:
        dst = OUT_DIR / gfname
        img = Image.open(dst).convert("RGBA")
        bbox, n_cols = audit_image(gfname, img, exp_sz)
        all_colors |= {c[:3] for c in img.get_flattened_data() if c[3] == 255}
        bbox_str = f"({bbox[0]}..{bbox[2]}, {bbox[1]}..{bbox[3]})"
        print(f"{gfname:<18} {img.size[0]}x{img.size[1]:<5} {bbox_str:<24} {n_cols:>6} {0:>4} {0:>5}  {dst.relative_to(ROOT)}")

    print("-" * 98)
    print(f"Total warna unik seluruh 11 PNG VillageRanch: {len(all_colors)}")


if __name__ == "__main__":
    main()

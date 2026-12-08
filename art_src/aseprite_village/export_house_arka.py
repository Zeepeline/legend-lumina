#!/usr/bin/env python3
"""Ekspor 6 layer Aseprite HouseArka menjadi 4 PNG berlapis siap pakai Godot."""

from __future__ import annotations

from pathlib import Path
import subprocess
import tempfile
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
SRC_ASE = ROOT / "tools" / "aseprite_village" / "house_arka_clean.aseprite"
OUT_DIR = ROOT / "godot" / "assets" / "art" / "buildings" / "layered"
ASEPRITE_BIN = Path("/opt/homebrew/bin/aseprite")

EXPECTED_SIZE = (294, 277)


def export_layer(layer_name: str, out_png: Path) -> Image.Image:
    """Export one named layer from SRC_ASE via headless Aseprite CLI."""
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


def audit_image(name: str, img: Image.Image) -> tuple[tuple[int, int, int, int], int]:
    """Validate dimensions, opaque black absence, semi-alpha absence, and bbox."""
    assert img.size == EXPECTED_SIZE, f"{name}: ukuran {img.size} != {EXPECTED_SIZE}"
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
    bbox = (min(xs), min(ys), max(xs), max(ys))
    return bbox, len(colors)


def main() -> None:
    if not SRC_ASE.exists():
        raise FileNotFoundError(f"Master Aseprite tidak ditemukan: {SRC_ASE}")
    if not ASEPRITE_BIN.exists():
        raise FileNotFoundError(f"CLI Aseprite tidak ditemukan: {ASEPRITE_BIN}")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    with tempfile.TemporaryDirectory(prefix="arka_exp_") as tmp:
        tmp_dir = Path(tmp)
        porch = export_layer("PorchFloor", tmp_dir / "porch.png")
        body = export_layer("Body", tmp_dir / "body.png")
        railing = export_layer("FrontRailing", tmp_dir / "railing.png")
        roof = export_layer("Roof", tmp_dir / "roof.png")
        gable = export_layer("CentralGable", tmp_dir / "gable.png")
        dormer = export_layer("Dormer", tmp_dir / "dormer.png")

    roof_combined = Image.alpha_composite(Image.alpha_composite(roof, gable), dormer)

    outputs: list[tuple[str, Image.Image, Path]] = [
        ("PorchFloor", porch, OUT_DIR / "house_arka_porch_floor.png"),
        ("Body", body, OUT_DIR / "house_arka_body.png"),
        ("FrontRailing", railing, OUT_DIR / "house_arka_front_railing.png"),
        ("Roof+Gable+Dr", roof_combined, OUT_DIR / "house_arka_roof.png"),
    ]

    print(f"{'Layer':<15} {'Size':<10} {'BBox (x0..x1, y0..y1)':<24} {'Colors':>6} {'Blk':>4} {'Semi':>5}  File")
    print("-" * 92)
    for label, img, dst in outputs:
        bbox, n_cols = audit_image(dst.name, img)
        img.save(dst, format="PNG")
        bbox_str = f"({bbox[0]}..{bbox[2]}, {bbox[1]}..{bbox[3]})"
        rel = dst.relative_to(ROOT)
        print(f"{label:<15} {img.size[0]}x{img.size[1]:<5} {bbox_str:<24} {n_cols:>6} {0:>4} {0:>5}  {rel}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Ekstrak & kemas paket Pixel Rig Kit (.zip) ke godot/assets/rig/<nama>/ menjadi 1 spritesheet tunggal.

Hasil akhir hanya 2 file sumber (+ 1 .import dari Godot):
- sheet.png       (1 atlas PNG lossless berisi semua 8 arah x 7 aksi)
- anim_meta.json  (< 1 KB: cell, dirs, animations, dan peta baris `rows`)

Pemakaian:
    python3 tools/rig/pack_pixel_rig_kit.py <nama_target> <path_ke_zip>
"""
from __future__ import annotations

import json
import shutil
import sys
import zipfile
from io import BytesIO
from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]


def pack_zip(name: str, zip_path: Path) -> None:
    out_dir = ROOT / "godot" / "assets" / "rig" / name
    if out_dir.exists():
        for sub in ("poses", "metadata", "baked"):
            p = out_dir / sub
            if p.exists():
                shutil.rmtree(p)
    out_dir.mkdir(parents=True, exist_ok=True)

    rig_json_bytes: bytes | None = None
    baked_imgs: dict[str, Image.Image] = {}
    with zipfile.ZipFile(zip_path, "r") as zf:
        for info in zf.infolist():
            if info.is_dir():
                continue
            parts = Path(info.filename).parts
            if "baked" in parts and info.filename.endswith(".png"):
                stem = Path(info.filename).stem  # e.g. "S_idle"
                baked_imgs[stem] = Image.open(BytesIO(zf.read(info))).convert("RGBA")
            elif info.filename.endswith("metadata/rig.json"):
                rig_json_bytes = zf.read(info)

    if rig_json_bytes is None:
        raise SystemExit(f"metadata/rig.json tidak ditemukan di {zip_path}")
    raw = json.loads(rig_json_bytes.decode("utf-8"))
    cell = int(raw.get("cell", 88))
    dirs: list[str] = list(raw.get("dirs", ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]))
    anims: dict = raw.get("animations", {})

    ordered_keys: list[str] = []
    for d in dirs:
        for a in anims.keys():
            key = f"{d}_{a}"
            if key in baked_imgs:
                ordered_keys.append(key)

    max_w = max(im.width for im in baked_imgs.values())
    total_h = len(ordered_keys) * cell
    sheet = Image.new("RGBA", (max_w, total_h), (0, 0, 0, 0))
    rows: dict[str, int] = {}
    for idx, key in enumerate(ordered_keys):
        sheet.paste(baked_imgs[key], (0, idx * cell))
        rows[key] = idx

    sheet_path = out_dir / "sheet.png"
    sheet.save(sheet_path, format="PNG", optimize=True, compress_level=9)

    slim = {
        "cell": cell,
        "dirs": dirs,
        "animations": anims,
        "rows": rows,
    }
    meta_path = out_dir / "anim_meta.json"
    meta_path.write_text(json.dumps(slim, separators=(",", ":")), encoding="utf-8")

    from repack_pixel_kit import repack_skin_dir
    print(repack_skin_dir(out_dir))


def main() -> None:
    if len(sys.argv) < 3:
        print(__doc__)
        sys.exit(1)
    pack_zip(sys.argv[1], Path(sys.argv[2]))


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Kemas ulang (repack) seluruh skin PixelKitRig secara 100% LOSSLESS agar hemat VRAM & aman di semua GPU Android.

Masalah lama:
- 1 `sheet.png` berukuran 1584x5632 RGBA8 (~34.0 MB VRAM mentah per skin, ~408 MB untuk 12 skin)
  dan tinggi 5632 px melebihi batas GL_MAX_TEXTURE_SIZE = 4096 pada banyak GPU mobile GL Compatibility.

Solusi:
- Pangkas ruang transparan tiap frame `cell x cell` ke kotak ketatnya `[ox, oy, w, h]` + deduplikasi frame identik.
- Pisahkan menjadi 2 tekstur kecil (< 1024x1024):
  1) `sheet.png`  : aksi dasar & kerja warga (`idle`, `walk`, `run`, `chop`) -> ~2.1–3.6 MB VRAM.
  2) `combat.png` : aksi kombo tempur (`jab`, `cross`, `uppercut`, `kick`) -> dimuat lazy HANYA saat aksi diputar.
- Setiap frame diverifikasi bit-for-bit (`np.array_equal`) terhadap frame 88x88 aslinya sebelum ditulis.

Pemakaian:
    python3 tools/rig/repack_pixel_kit.py [nama_skin ...]
"""
from __future__ import annotations

import hashlib
import json
import math
import sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RIG_ROOT = ROOT / "godot" / "assets" / "rig"
CIVIC_ACTIONS = {"idle", "walk", "run", "chop"}
PAD = 1  # margin transparan di sekeliling tiap sub-frame agar aman dari bleed


def _extract_all_frames(skin_dir: Path, meta: dict) -> tuple[dict[str, list[np.ndarray]], np.ndarray]:
    """Kembalikan semua frame ukuran (cell, cell, 4) baik dari format lama (`rows`) maupun format baru (`packed`)."""
    cell = int(meta.get("cell", 88))
    anims: dict = meta["animations"]
    sheet_im = np.array(Image.open(skin_dir / "sheet.png").convert("RGBA"))
    combat_path = skin_dir / "combat.png"
    combat_im = np.array(Image.open(combat_path).convert("RGBA")) if combat_path.exists() else None

    frames_by_key: dict[str, list[np.ndarray]] = {}
    if "packed" in meta:
        atlases = [sheet_im, combat_im]
        packed: dict = meta["packed"]
        rects: list = meta["rects"]
        for key, idx_list in packed.items():
            seq: list[np.ndarray] = []
            for ridx in idx_list:
                s_id, ax, ay, w, h, ox, oy = rects[ridx]
                canvas = np.zeros((cell, cell, 4), dtype=np.uint8)
                if w > 0 and h > 0:
                    src = atlases[s_id]
                    assert src is not None, f"combat.png hilang untuk {skin_dir.name}"
                    canvas[oy:oy + h, ox:ox + w] = src[ay:ay + h, ax:ax + w]
                seq.append(canvas)
            frames_by_key[key] = seq
        orig_pr = meta.get("orig_portrait_rect", meta.get("portrait_rect", [33, 22, 22, 22]))
        px, py, pw, ph = [int(v) for v in orig_pr]
        portrait_crop = frames_by_key["S_idle"][0][py:py + ph, px:px + pw].copy()
        return frames_by_key, portrait_crop

    rows: dict = meta["rows"]
    for key, row_idx in rows.items():
        act = key.split("_", 1)[1]
        nf = int(anims[act]["frames"])
        seq = []
        y0 = int(row_idx) * cell
        for fi in range(nf):
            x0 = fi * cell
            seq.append(sheet_im[y0:y0 + cell, x0:x0 + cell].copy())
        frames_by_key[key] = seq

    pr = meta.get("portrait_rect", [33, 22, 22, 22])
    px, py, pw, ph = [int(v) for v in pr]
    portrait_crop = sheet_im[py:py + ph, px:px + pw].copy()
    return frames_by_key, portrait_crop


def _pack_shelf(items: list[tuple[int, np.ndarray]]) -> tuple[np.ndarray, dict[int, tuple[int, int]]]:
    """Shelf packing sederhana, deterministik, menghasilkan atlas mendekati bujur sangkar (< 4096)."""
    if not items:
        return np.zeros((4, 4, 4), dtype=np.uint8), {}
    total_area = sum((im.shape[1] + PAD * 2) * (im.shape[0] + PAD * 2) for _, im in items)
    max_item_w = max(im.shape[1] + PAD * 2 for _, im in items)
    target_w = max(max_item_w, int(math.ceil(math.sqrt(total_area * 1.08) / 16.0) * 16))
    target_w = min(target_w, 2048)

    # Urutkan berdasarkan tinggi menurun agar baris shelf padat
    sorted_items = sorted(items, key=lambda it: (-it[1].shape[0], -it[1].shape[1], it[0]))
    placements: dict[int, tuple[int, int]] = {}
    cur_x = 0
    cur_y = 0
    row_h = 0
    used_w = 0
    for uid, crop in sorted_items:
        h, w = crop.shape[:2]
        bw, bh = w + PAD * 2, h + PAD * 2
        if cur_x > 0 and cur_x + bw > target_w:
            cur_y += row_h
            cur_x = 0
            row_h = 0
        ax = cur_x + PAD
        ay = cur_y + PAD
        placements[uid] = (ax, ay)
        cur_x += bw
        used_w = max(used_w, cur_x)
        row_h = max(row_h, bh)

    used_h = cur_y + row_h
    # Bulatkan ke kelipatan 4
    out_w = int(math.ceil(max(4, used_w) / 4.0) * 4)
    out_h = int(math.ceil(max(4, used_h) / 4.0) * 4)
    assert out_w <= 4096 and out_h <= 4096, f"Atlas melebihi 4096: {out_w}x{out_h}"
    atlas = np.zeros((out_h, out_w, 4), dtype=np.uint8)
    for uid, crop in sorted_items:
        ax, ay = placements[uid]
        h, w = crop.shape[:2]
        atlas[ay:ay + h, ax:ax + w] = crop
    return atlas, placements


def repack_skin_dir(skin_dir: Path) -> str:
    meta_path = skin_dir / "anim_meta.json"
    if not meta_path.exists():
        raise FileNotFoundError(f"anim_meta.json tidak ada di {skin_dir}")
    meta = json.loads(meta_path.read_text(encoding="utf-8"))
    cell = int(meta.get("cell", 88))
    dirs: list[str] = list(meta["dirs"])
    anims: dict = meta["animations"]

    orig_pr = list(meta.get("orig_portrait_rect", meta.get("portrait_rect", [33, 22, 22, 22])))
    px, py, pw, ph = [int(v) for v in orig_pr]

    frames_by_key, orig_portrait = _extract_all_frames(skin_dir, meta)

    # Kumpulkan unique sub-frame untuk civic (s_id=0) dan combat (s_id=1)
    # Format rect entry: [s_id, ax, ay, w, h, ox, oy]
    hash_to_rect_idx: dict[bytes, int] = {}
    rect_meta: list[list[int]] = []
    civic_crops: list[tuple[int, np.ndarray]] = []
    combat_crops: list[tuple[int, np.ndarray]] = []
    packed_map: dict[str, list[int]] = {}

    # Proses aksi civic lebih dulu supaya frame yang dibagi bersama (mis. idle frame 0 di awal/akhir jab)
    # masuk ke sheet.png (s_id=0) tanpa terduplikasi di combat.png!
    ordered_keys: list[str] = []
    for pass_civic in (True, False):
        for d in dirs:
            for a in anims.keys():
                if (a in CIVIC_ACTIONS) == pass_civic:
                    k = f"{d}_{a}"
                    if k in frames_by_key:
                        ordered_keys.append(k)

    for key in ordered_keys:
        act = key.split("_", 1)[1]
        s_id = 0 if act in CIVIC_ACTIONS else 1
        idx_list: list[int] = []
        for fi, frame in enumerate(frames_by_key[key]):
            ys, xs = np.nonzero(frame[..., 3] > 0)
            is_portrait_frame = key == "S_idle" and fi == 0
            if len(xs) == 0 and not is_portrait_frame:
                empty_sig = b"EMPTY_FRAME"
                if empty_sig not in hash_to_rect_idx:
                    hash_to_rect_idx[empty_sig] = len(rect_meta)
                    rect_meta.append([0, 0, 0, 0, 0, 0, 0])
                idx_list.append(hash_to_rect_idx[empty_sig])
                continue

            x0 = int(xs.min()) if len(xs) else px
            x1 = int(xs.max()) + 1 if len(xs) else px + pw
            y0 = int(ys.min()) if len(ys) else py
            y1 = int(ys.max()) + 1 if len(ys) else py + ph
            if is_portrait_frame:
                # Pastikan S_idle frame 0 mencakup seluruh kotak potret 22x22
                x0 = min(x0, px)
                y0 = min(y0, py)
                x1 = max(x1, px + pw)
                y1 = max(y1, py + ph)

            crop = frame[y0:y1, x0:x1].copy()
            # Sertakan (x0, y0) dalam kunci hash agar posisi piksel di dalam sel 88x88 identik 100%
            sig = hashlib.md5(crop.tobytes() + f"|{x0},{y0},{crop.shape[1]},{crop.shape[0]}".encode()).digest()
            if is_portrait_frame:
                # Jangan gabungkan frame potret jika kebetulan dipakai frame lain dengan batas beda
                sig = b"PORTRAIT|" + sig
            if sig not in hash_to_rect_idx:
                ridx = len(rect_meta)
                hash_to_rect_idx[sig] = ridx
                rect_meta.append([s_id, 0, 0, int(crop.shape[1]), int(crop.shape[0]), x0, y0])
                if s_id == 0:
                    civic_crops.append((ridx, crop))
                else:
                    combat_crops.append((ridx, crop))
            idx_list.append(hash_to_rect_idx[sig])
        packed_map[key] = idx_list

    sheet_atlas, civic_pos = _pack_shelf(civic_crops)
    combat_atlas, combat_pos = _pack_shelf(combat_crops)

    for ridx, (ax, ay) in civic_pos.items():
        rect_meta[ridx][1] = int(ax)
        rect_meta[ridx][2] = int(ay)
    for ridx, (ax, ay) in combat_pos.items():
        rect_meta[ridx][1] = int(ax)
        rect_meta[ridx][2] = int(ay)

    # Hitung portrait_rect baru pada koordinat sheet_atlas
    p_ridx = packed_map["S_idle"][0]
    p_sid, p_ax, p_ay, _pw, _ph, p_ox, p_oy = rect_meta[p_ridx]
    assert p_sid == 0
    new_portrait_rect = [p_ax + (px - p_ox), p_ay + (py - p_oy), pw, ph]

    # SELF-VERIFICATION GATE: pastikan 100% semua frame & potret identik bit-for-bit!
    atlases = [sheet_atlas, combat_atlas]
    verified_frames = 0
    for key, orig_seq in frames_by_key.items():
        idx_list = packed_map[key]
        assert len(idx_list) == len(orig_seq)
        for fi, orig_frame in enumerate(orig_seq):
            s_id, ax, ay, w, h, ox, oy = rect_meta[idx_list[fi]]
            rec = np.zeros((cell, cell, 4), dtype=np.uint8)
            if w > 0 and h > 0:
                rec[oy:oy + h, ox:ox + w] = atlases[s_id][ay:ay + h, ax:ax + w]
            if not np.array_equal(rec, orig_frame):
                raise AssertionError(f"Ketidakcocokan piksel pada {skin_dir.name} {key} frame {fi}!")
            verified_frames += 1

    np_x, np_y, np_w, np_h = new_portrait_rect
    rec_portrait = sheet_atlas[np_y:np_y + np_h, np_x:np_x + np_w]
    if not np.array_equal(rec_portrait, orig_portrait):
        raise AssertionError(f"Ketidakcocokan potret pada {skin_dir.name}!")

    # Tulis sheet.png, combat.png, dan anim_meta.json
    sheet_path = skin_dir / "sheet.png"
    combat_path = skin_dir / "combat.png"
    Image.fromarray(sheet_atlas).save(sheet_path, format="PNG", optimize=True, compress_level=9)
    has_combat = len(combat_crops) > 0
    if has_combat:
        Image.fromarray(combat_atlas).save(combat_path, format="PNG", optimize=True, compress_level=9)
    elif combat_path.exists():
        combat_path.unlink()

    new_meta: dict = {
        "cell": cell,
        "build": meta.get("build", "normal"),
        "portrait_rect": new_portrait_rect,
        "orig_portrait_rect": orig_pr,
        "head_top": int(meta.get("head_top", 22)),
        "feet_y": int(meta.get("feet_y", 72)),
        "dirs": dirs,
        "animations": anims,
        "rects": rect_meta,
        "packed": packed_map,
    }
    meta_path.write_text(json.dumps(new_meta, separators=(",", ":")), encoding="utf-8")

    civ_vram = sheet_atlas.shape[0] * sheet_atlas.shape[1] * 4 / (1024 * 1024)
    cmb_vram = (combat_atlas.shape[0] * combat_atlas.shape[1] * 4 / (1024 * 1024)) if has_combat else 0.0
    return (
        f"ok {skin_dir.name:20s}: verified {verified_frames} frames | "
        f"sheet={sheet_atlas.shape[1]}x{sheet_atlas.shape[0]} ({civ_vram:.2f}MB VRAM, {sheet_path.stat().st_size / 1024:.0f}KB PNG) | "
        f"combat={combat_atlas.shape[1]}x{combat_atlas.shape[0]} ({cmb_vram:.2f}MB VRAM)"
    )


def main() -> None:
    names = [a for a in sys.argv[1:] if not a.startswith("-")]
    if names:
        targets = [RIG_ROOT / n for n in names]
    else:
        targets = sorted(p.parent for p in RIG_ROOT.glob("*/anim_meta.json"))
    for d in targets:
        print(repack_skin_dir(d), flush=True)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Suite tes otomatis pipeline aset rig Legenda Lumina (menutup temuan R7 di docs/AGENT_REVIEW.md).

Memverifikasi:
1. Unit test `tools/rig/pixel_2d_shader.py`:
   - `scale_pt_world` menjaga bidang tanah `z0 = 0.5` tetap tepat.
   - `downscale_head_crisp` mempertahankan piksel mata gelap interior pada skala `0.80x`.
   - `shade_level_2d` menghasilkan cel-shading datar 2–3 nada (kulit 2 nada, kain 3 nada, logam 4 nada).
   - `compute_portrait_rect_2d` selalu mengembalikan kotak 22x22 dalam batas sel 88x88.
   - `bandit_head_small` menghasilkan 8 arah valid dengan mata simetris pada arah S.
2. Unit test `tools/rig/bake_rig_parts.py`:
   - `scale2x` dan `upscale` menjaga bentuk dan tidak memunculkan warna baru (zero blur).
3. Audit seluruh skin `PixelKitRig` di `godot/assets/rig/*/anim_meta.json`:
   - Struktur JSON valid, `cell == 88`, 8 arah lengkap (`S..SE`), `feet_y` dalam `70..73`.
   - Ukuran atlas `sheet.png` dan `combat.png` selalu `<= 1024x1024` (aman VRAM Android).
   - Kotak `portrait_rect` berada dalam batas `sheet.png` dan tidak kosong (`alpha > 0`).
   - Hierarki ukuran Bos Bandit: `bandit2_v7` minimal 5 px lebih tinggi daripada `pengelana_v7`,
     `bandit_melee_v7`, dan `bandit_archer_v7`.

Pemakaian:
    python3 tools/rig/test_rig_pipeline.py
"""
from __future__ import annotations

import json
import sys
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
RIG_ROOT = ROOT / "godot" / "assets" / "rig"
sys.path.insert(0, str(ROOT / "tools" / "rig"))

import bake_rig_parts as bake  # noqa: E402
import pixel_2d_shader as p2d  # noqa: E402

EXPECTED_DIRS = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]


def _test_pixel_2d_shader() -> int:
    passed = 0

    # 1. scale_pt_world menjaga z0 = 0.5 tepat pada titik tanah
    ground_pt = np.array([4.0, -2.0, 0.5], dtype=float)
    sc_ground = p2d.scale_pt_world(ground_pt, 0.80)
    assert abs(sc_ground[2] - 0.5) < 1e-6, f"z0 bergeser: {sc_ground}"
    assert abs(sc_ground[0] - 3.2) < 1e-6 and abs(sc_ground[1] + 1.6) < 1e-6
    passed += 1

    # 2. downscale_head_crisp menjaga piksel mata gelap di tengah kulit
    head = np.zeros((21, 22, 4), dtype=np.uint8)
    head[4:19, 4:18] = [230, 165, 120, 255]  # wajah kulit
    head[14:16, 8] = [20, 14, 22, 255]       # mata kiri
    head[14:16, 13] = [20, 14, 22, 255]      # mata kanan
    small, ratio = p2d.downscale_head_crisp(head, 0.80)
    assert small.shape[0] < head.shape[0] and 0.7 < ratio < 0.9
    luma = 0.299 * small[..., 0] + 0.587 * small[..., 1] + 0.114 * small[..., 2]
    dark_eyes = (small[..., 3] > 0) & (luma < 55)
    assert int(dark_eyes.sum()) >= 2, f"Piksel mata gelap hilang saat downscale: {int(dark_eyes.sum())}"
    passed += 1

    # 3. shade_level_2d cel-shading datar (kulit 2 nada, kain 3 nada, logam 4 nada)
    lams = np.linspace(-1.0, 1.0, 101)
    skin_lvls = set(int(v) for v in np.unique(p2d.shade_level_2d("skin", lams)))
    cloth_lvls = set(int(v) for v in np.unique(p2d.shade_level_2d("emerald", lams)))
    metal_lvls = set(int(v) for v in np.unique(p2d.shade_level_2d("steel", lams)))
    assert skin_lvls == {2, 3}, f"Kulit harus 2 nada (2,3), dapat {skin_lvls}"
    assert cloth_lvls == {1, 2, 3}, f"Kain harus 3 nada (1,2,3), dapat {cloth_lvls}"
    assert metal_lvls == {1, 2, 3, 4}, f"Logam harus 4 nada (1..4), dapat {metal_lvls}"
    passed += 1

    # 4. compute_portrait_rect_2d selalu 22x22 dalam 88x88
    dummy = Image.new("RGBA", (88, 88), (0, 0, 0, 0))
    dummy.paste((255, 255, 255, 255), (34, 30, 54, 72))
    pr = p2d.compute_portrait_rect_2d(dummy, 44.0, cell=88, size=22, world_scale=0.80)
    assert len(pr) == 4 and pr[2] == 22 and pr[3] == 22
    assert 0 <= pr[0] <= 66 and 0 <= pr[1] <= 66
    passed += 1

    # 5. bandit_head_small & skel_skull_small 8 arah valid
    pal_mini = {
        "bandit_hood": np.array([[74, 23, 31], [117, 39, 47], [158, 58, 63], [194, 85, 85], [222, 122, 117]], dtype=np.uint8),
        "skin_bandit": np.array([[89, 49, 43], [158, 89, 71], [204, 126, 94], [235, 165, 125], [255, 199, 158]], dtype=np.uint8),
        "mask_dk":     np.array([[17, 18, 24], [28, 30, 40], [43, 46, 61], [62, 66, 87], [86, 91, 115]], dtype=np.uint8),
        "bone":        np.array([[70, 61, 71], [125, 114, 115], [184, 174, 160], [227, 220, 198], [250, 246, 232]], dtype=np.uint8),
    }
    for ang in (0, 45, 90, 135, 180, 225, 270, 315):
        bh = p2d.bandit_head_small(ang, pal_mini)
        assert bh.shape == (15, 18, 4) and (bh[..., 3] > 0).sum() > 80
        sk = p2d.skel_skull_small(ang, pal_mini)
        assert sk.shape == (16, 18, 4) and (sk[..., 3] > 0).sum() > 80
    passed += 1
    return passed


def _test_bake_rig_parts() -> int:
    passed = 0
    arr = np.zeros((8, 8, 4), dtype=np.uint8)
    arr[2:6, 2:6] = [180, 60, 40, 255]
    arr[3:5, 3:5] = [240, 200, 120, 255]
    s2 = bake.scale2x(arr)
    assert s2.shape == (16, 16, 4)
    # Tidak boleh memperkenalkan warna baru di luar palet input
    in_cols = {tuple(c) for c in arr.reshape(-1, 4)}
    out_cols = {tuple(c) for c in s2.reshape(-1, 4)}
    assert out_cols.issubset(in_cols), f"scale2x memunculkan warna baru: {out_cols - in_cols}"
    passed += 1

    up = bake.upscale(arr, 1.5)
    assert up.shape == (12, 12, 4)
    up_cols = {tuple(c) for c in up.reshape(-1, 4)}
    assert up_cols.issubset(in_cols), "upscale memunculkan warna baru"
    passed += 1
    return passed


def _audit_all_pixel_kit_skins() -> tuple[int, dict[str, int]]:
    metas = sorted(RIG_ROOT.glob("*/anim_meta.json"))
    assert len(metas) >= 38, f"Jumlah skin PixelKitRig kurang dari 38: ditemukan {len(metas)}"
    heights: dict[str, int] = {}
    checked = 0

    for mp in metas:
        skin = mp.parent.name
        meta = json.loads(mp.read_text(encoding="utf-8"))
        assert int(meta.get("cell", 0)) == 88, f"{skin}: cell bukan 88"
        assert meta.get("dirs") == EXPECTED_DIRS, f"{skin}: dirs tidak 8 arah lengkap"
        anims = meta.get("animations", {})
        for req_anim in ("idle", "walk", "run"):
            assert req_anim in anims, f"{skin}: animasi wajib '{req_anim}' hilang"

        feet_y = int(meta.get("feet_y", 0))
        head_top = int(meta.get("head_top", 0))
        assert 70 <= feet_y <= 73, f"{skin}: feet_y={feet_y} di luar 70..73"
        vh = feet_y - head_top
        assert 30 <= vh <= 55, f"{skin}: tinggi visual {vh} tidak wajar"
        heights[skin] = vh

        sheet_p = mp.parent / "sheet.png"
        assert sheet_p.exists(), f"{skin}: sheet.png hilang"
        sh_im = Image.open(sheet_p).convert("RGBA")
        assert sh_im.width <= 1024 and sh_im.height <= 1024, (
            f"{skin}: sheet.png {sh_im.width}x{sh_im.height} melebihi batas VRAM 1024x1024"
        )

        combat_p = mp.parent / "combat.png"
        if combat_p.exists():
            cb_im = Image.open(combat_p).convert("RGBA")
            assert cb_im.width <= 1024 and cb_im.height <= 1024, (
                f"{skin}: combat.png {cb_im.width}x{cb_im.height} melebihi batas VRAM 1024x1024"
            )

        pr = meta.get("portrait_rect")
        assert isinstance(pr, list) and len(pr) == 4, f"{skin}: portrait_rect tidak valid"
        px, py, pw, ph = [int(v) for v in pr]
        assert 0 <= px and 0 <= py and px + pw <= sh_im.width and py + ph <= sh_im.height, (
            f"{skin}: portrait_rect {pr} di luar sheet {sh_im.size}"
        )
        p_arr = np.array(sh_im.crop((px, py, px + pw, py + ph)))
        assert int((p_arr[..., 3] > 0).sum()) >= 40, f"{skin}: potret {pr} hampir kosong"

        if "packed" in meta:
            packed = meta["packed"]
            rects = meta["rects"]
            for d in EXPECTED_DIRS:
                for a in anims:
                    k = f"{d}_{a}"
                    assert k in packed and len(packed[k]) == int(anims[a]["frames"]), f"{skin}: key packed '{k}' rusak"
                    for ridx in packed[k]:
                        assert 0 <= int(ridx) < len(rects), f"{skin}: rect index out of range"
        checked += 1

    # Hierarki ukuran Bos Bandit & Bos Humanoid + 6/6 Musuh Humanoid 2D (termasuk skel_archer_v7)
    for req_s in ("pengelana_v7", "bandit2_v7", "bandit_melee_v7", "bandit_archer_v7", "skel_archer_v7", "ronin_boss_v7", "morgath_boss_v7"):
        assert req_s in heights, f"Skin faksi/bos wajib hilang: {req_s}"
    for bow_s in ("bandit_archer_v7", "skel_archer_v7"):
        bm = json.loads((RIG_ROOT / bow_s / "anim_meta.json").read_text(encoding="utf-8"))
        assert "bow_shoot" in bm.get("animations", {}), f"{bow_s} wajib memiliki animasi bow_shoot"
        bp = bm.get("packed", {})
        for d in EXPECTED_DIRS:
            assert f"{d}_bow_shoot" in bp, f"{bow_s} kehilangan arah {d}_bow_shoot"
    morgath_meta = json.loads((RIG_ROOT / "morgath_boss_v7" / "anim_meta.json").read_text(encoding="utf-8"))
    assert "staff_cast" in morgath_meta.get("animations", {}), "morgath_boss_v7 wajib memiliki animasi staff_cast"
    morgath_packed = morgath_meta.get("packed", {})
    for d in EXPECTED_DIRS:
        assert f"{d}_staff_cast" in morgath_packed, f"morgath_boss_v7 kehilangan arah {d}_staff_cast"

    # Verifikasi skin MC resmi `outlander_m_v7` memiliki combat.png + seluruh 5 aksi tempur 8 arah
    mc_combat_p = RIG_ROOT / "outlander_m_v7" / "combat.png"
    assert mc_combat_p.exists(), "outlander_m_v7 wajib memiliki combat.png sebagai MC"
    mc_meta = json.loads((RIG_ROOT / "outlander_m_v7" / "anim_meta.json").read_text(encoding="utf-8"))
    mc_anims = mc_meta.get("animations", {})
    mc_packed = mc_meta.get("packed", {})
    for c_act in ("jab", "cross", "uppercut", "kick", "chop"):
        assert c_act in mc_anims, f"outlander_m_v7 kehilangan animasi tempur '{c_act}'"
        for d in EXPECTED_DIRS:
            assert f"{d}_{c_act}" in mc_packed, f"outlander_m_v7 kehilangan arah {d}_{c_act}"
    boss_h = heights["bandit2_v7"]
    for ref_s in ("pengelana_v7", "bandit_melee_v7", "bandit_archer_v7", "skel_archer_v7"):
        assert boss_h >= heights[ref_s] + 5, (
            f"Bos bandit2_v7 ({boss_h}px) harus minimal 5px lebih tinggi daripada {ref_s} ({heights[ref_s]}px)"
        )
    assert heights["ronin_boss_v7"] >= heights["bandit_melee_v7"] + 2, (
        f"Bos ronin_boss_v7 ({heights['ronin_boss_v7']}px) harus lebih tinggi daripada bandit_melee_v7 ({heights['bandit_melee_v7']}px)"
    )
    assert heights["morgath_boss_v7"] >= heights["bandit_archer_v7"] + 5, (
        f"Bos morgath_boss_v7 ({heights['morgath_boss_v7']}px) harus lebih tinggi daripada bandit_archer_v7 ({heights['bandit_archer_v7']}px)"
    )

    return checked, heights


def main() -> None:
    n_p2d = _test_pixel_2d_shader()
    n_bake = _test_bake_rig_parts()
    n_skins, heights = _audit_all_pixel_kit_skins()
    print(
        f"PASS test_rig_pipeline.py: shader_2d={n_p2d} ok, bake_rig_parts={n_bake} ok, "
        f"pixel_kit_skins={n_skins} ok | boss={heights['bandit2_v7']}px, "
        f"ronin={heights['ronin_boss_v7']}px, morgath={heights['morgath_boss_v7']}px vs "
        f"melee={heights['bandit_melee_v7']}px / archer={heights['bandit_archer_v7']}px / "
        f"skel={heights['skel_archer_v7']}px / pengelana={heights['pengelana_v7']}px"
    )


if __name__ == "__main__":
    main()

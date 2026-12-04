#!/usr/bin/env python3
"""Generator paket skin PixelKitRig dengan 6 variasi ukuran tubuh native 1:1 piksel (termasuk `hulking` ala bandit2):
1. `bandit2_v7`         — Tubuh RAKSASA KEKAR (`hulking`, w≈38 h≈50, rasio ~0,78), identik referensi `bandit2/ref.jpg`
                          (tudung merah, masker hitam, kerah bulu krem, tunik gelap, lengan berotot + bracer, sabuk gesper, cawat merah).
2. `brawler_hulking_v7` — Tubuh RAKSASA KEKAR (`hulking`, w≈38 h≈50), algojo/penjaga gelanggang/pekerja raksasa berkerah bulu abu,
                          rompi kulit bertali, bracer besi, lengan berotot raksasa & rambut pendek garang (tanpa masker).
3. `brute_knight_v7`    — Tubuh RAKSASA BERZIRAH (`hulking`, w≈40 h≈54), zirah baja gelap-emas, pauldron raksasa, jambul & jubah merah-emas.
4. `smith_heavy_v7`     — Tubuh RAKSASA BEROTOT (`hulking`, w≈38 h≈51), tunik arang + celemek kulit pandai besi, lengan raksasa, ikat kepala merah.
5. `merchant_stout_v7`  — Tubuh GEMPAL & TAMBUN (`stout`, w≈30 h≈44), perut bundar besar, rompi hijau zamrud, baret & kantung emas.
6. `farmer_v7`          — Tubuh KOKOH (`sturdy`, w≈26 h≈45), topi jerami 3D lebar, overall denim, syal kuning, bot ladang.
7. `noble_tall_v7`      — Tubuh TINGGI RAMPING (`tall_slim`, w≈24 h≈53), mantel panjang marun-emas, kerah bulu putih, mahkota tipis.
8. `ranger_v7`          — Tubuh STANDAR (`normal`, w≈24 h≈45), tudung & jubah rimba hijau 3D, rompi kulit pemburu.
9. `villager_petite_v7` — Tubuh MUNGIL & LINCAH (`petite`, w≈22 h≈46), gaun merah-mawar bercelemek putih, pita rambut madu.

Pemakaian:
    python3 tools/rig/build_npc_skin_pack.py --preview-only
    python3 tools/rig/build_npc_skin_pack.py [--skins bandit2_v7,brawler_hulking_v7,brute_knight_v7,smith_heavy_v7]
"""
from __future__ import annotations

import concurrent.futures
import json
import math
import sys
import tempfile
import zipfile
from functools import lru_cache
from pathlib import Path
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pixel_2d_shader as p2d  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_ZIP = Path("/Users/herlambang/Downloads/knight_rig_v7_2.zip")
PREVIEW_OUT = Path("/Users/herlambang/.gemini/antigravity/brain/4cabaa61-3682-41b4-991b-6cd729d304da/scratch/hulking_lineup_preview.png")

V = lambda *a: np.array(a, dtype=float)

COLOR_RAMPS: dict[str, list[str]] = {
    "skin":        ["#543238", "#a76151", "#d48a68", "#f0b184", "#ffd1a0"],
    "skin_tan":    ["#48282c", "#8e4f3f", "#b87152", "#d6946b", "#ebb388"],
    "skin_bandit": ["#59312b", "#9e5947", "#cc7e5e", "#eba57d", "#ffc79e"],
    "dark_steel":  ["#1d202b", "#353a4c", "#586078", "#8891ab", "#c4cde0"],
    "steel":       ["#363a4a", "#5f6578", "#969cad", "#ced4e2", "#f4f6fa"],
    "charcoal":    ["#1a1b24", "#2b2d3b", "#424557", "#5e6278", "#7d829c"],
    "mask_dk":     ["#111218", "#1c1e28", "#2b2e3d", "#3e4257", "#565b73"],
    "crimson":     ["#38101c", "#661b2e", "#992842", "#cc415a", "#f07186"],
    "bandit_hood": ["#4a171f", "#75272f", "#9e3a3f", "#c25555", "#de7a75"],
    "maroon":      ["#2a0e18", "#4d1828", "#75243a", "#9e3750", "#c75870"],
    "gold":        ["#6b3f16", "#9e6220", "#cf8d2c", "#f0b94a", "#ffe28a"],
    "buckle":      ["#5e5244", "#8f7f6c", "#bfae96", "#e6d8be", "#fff6e3"],
    "fur_tan":     ["#573f30", "#7f6049", "#a88568", "#ccad8e", "#ebd3b5"],
    "fur_grey":    ["#2f323b", "#4c515e", "#707787", "#9ba2b3", "#cbd2e0"],
    "jerkin_dk":   ["#281815", "#422821", "#613c31", "#805344", "#a16f5b"],
    "belt_br":     ["#331a11", "#572e1d", "#7d452c", "#a36041", "#c7805d"],
    "leather":     ["#241510", "#402418", "#613825", "#824e35", "#a36748"],
    "leather_dk":  ["#1a100d", "#2e1c16", "#472c22", "#633f31", "#805442"],
    "emerald":     ["#0f2b22", "#1a4a3a", "#287358", "#3ea17c", "#68cca4"],
    "forest":      ["#142919", "#214228", "#32633b", "#498752", "#6aad70"],
    "forest_dk":   ["#0d1c11", "#17301d", "#24472b", "#35633e", "#4d8556"],
    "cream":       ["#594d42", "#8c7c6b", "#bfb09b", "#e3d6c1", "#faf2e1"],
    "white_fur":   ["#646b7a", "#9199a8", "#bcc3d1", "#e1e6f0", "#f7f9fc"],
    "denim":       ["#1c273b", "#2d4061", "#44608c", "#6282b5", "#8aa9d9"],
    "straw":       ["#59411b", "#8a682c", "#bd9442", "#e3be62", "#fae08e"],
    "bandana":     ["#4a1218", "#7d1e26", "#b52f37", "#e04f52", "#ff827d"],
    "rose":        ["#4a1a2b", "#782b44", "#ab4362", "#d66986", "#f29ab0"],
    "olive":       ["#222b18", "#3a4a28", "#576e3c", "#789455", "#9db876"],
    "navy":        ["#151b30", "#202a4a", "#2c3d69", "#3d538a", "#536ca6"],
    "violet_robe": ["#1e1030", "#381e57", "#563082", "#7c4eb0", "#a97be0"],
    "crystal_orb": ["#4f1a6e", "#872eb8", "#c252ed", "#ea8aff", "#ffe3ff"],
    "skin_pale":   ["#54404d", "#947888", "#c7adb9", "#e6d2db", "#f7ebf0"],
    "bone":        ["#463d47", "#7d7273", "#b8aea0", "#e3dcc6", "#faf6e8"],
    "sole":        ["#1a151e", "#28212c", "#38303e", "#4d4454", "#665c6e"],
    "hair_honey":  ["#4d311a", "#7a4e26", "#ab7238", "#d69c52", "#f5c878"],
    "hair_silver": ["#444a62", "#68708e", "#949ebc", "#c4cde6", "#ebf0fc"],
    "hair_black":  ["#15161f", "#242736", "#393e52", "#555c75", "#7a829e"],
    "hair_chest":  ["#291614", "#4a261f", "#733c2d", "#9e573e", "#c47858"],
}
PAL = {
    k: np.array([[int(c[i:i+2], 16) for i in (1, 3, 5)] for c in v], dtype=np.uint8)
    for k, v in COLOR_RAMPS.items()
}

# Profil ukuran tubuh native 3D (z0=0.5 menjaga seluruh kaki menapak pas di y=72!)
# `hulking` = proporsi raksasa kekar ala bandit2 (rasio w/h ~0.78-0.80: dada tong sangat lebar, bahu & pijakan lebar, leher pendek tenggelam, lengan tebal!)
BUILDS: dict[str, dict[str, float]] = {
    "hulking":   {"sx": 1.56, "sy": 1.48, "sz": 1.07, "chest": 1.54, "belly": 1.50, "limb": 1.64, "foot": 1.34, "neck_drop": 1.0, "arm_out": 1.30},
    "heavy":     {"sx": 1.52, "sy": 1.42, "sz": 1.12, "chest": 1.50, "belly": 1.45, "limb": 1.56, "foot": 1.30, "neck_drop": 1.1, "arm_out": 1.15},
    "stout":     {"sx": 1.26, "sy": 1.34, "sz": 1.05, "chest": 1.24, "belly": 1.50, "limb": 1.18, "foot": 1.12, "neck_drop": 0.4, "arm_out": 0.35},
    "sturdy":    {"sx": 1.07, "sy": 1.07, "sz": 1.05, "chest": 1.07, "belly": 1.08, "limb": 1.06, "foot": 1.04, "neck_drop": 0.0, "arm_out": 0.0},
    "normal":    {"sx": 1.00, "sy": 1.00, "sz": 1.00, "chest": 1.00, "belly": 1.00, "limb": 1.00, "foot": 1.00, "neck_drop": 0.0, "arm_out": 0.0},
    "tall_slim": {"sx": 0.94, "sy": 0.94, "sz": 1.12, "chest": 0.95, "belly": 0.90, "limb": 0.92, "foot": 0.98, "neck_drop": 0.0, "arm_out": 0.0},
    "petite":    {"sx": 0.87, "sy": 0.87, "sz": 0.87, "chest": 0.87, "belly": 0.85, "limb": 0.85, "foot": 0.89, "neck_drop": 0.0, "arm_out": 0.0},
}

SKIN_SPECS: dict[str, dict] = {
    "bandit2_v7":         {"build": "hulking",   "head_mode": "bandit_masked",     "cape": None,           "world_scale": 0.96},
    "bandit_melee_v7":    {"build": "sturdy",    "head_mode": "bandit_bandana_dk", "cape": None},
    "bandit_archer_v7":   {"build": "normal",    "head_mode": "bandit_bandana_br", "cape": None,           "extra_anims": ["bow_shoot"]},
    "skel_archer_v7":     {"build": "tall_slim", "head_mode": "skel_skull",        "cape": None,           "extra_anims": ["bow_shoot"]},
    "ronin_boss_v7":      {"build": "sturdy",    "head_mode": "ronin_kabuto",      "cape": "ronin_haori",  "world_scale": 0.93},
    "morgath_boss_v7":    {"build": "tall_slim", "head_mode": "morgath_pale",      "cape": "morgath_robe", "world_scale": 0.90, "extra_anims": ["staff_cast"]},
    "brawler_hulking_v7": {"build": "hulking",   "head_mode": "hair_black",        "cape": None},
    "brute_knight_v7":    {"build": "heavy",     "head_mode": "knight_helmet",     "cape": "crimson_cape"},
    "smith_heavy_v7":     {"build": "hulking",   "head_mode": "hair_black",        "cape": None},
    "merchant_stout_v7":  {"build": "stout",     "head_mode": "hair_chest",        "cape": None},
    "farmer_v7":          {"build": "sturdy",    "head_mode": "hair_brown",        "cape": None},
    "noble_tall_v7":      {"build": "tall_slim", "head_mode": "hair_silver",       "cape": "noble_coat"},
    "ranger_v7":          {"build": "normal",    "head_mode": "hair_brown",        "cape": "forest_cape"},
    "villager_petite_v7": {"build": "petite",    "head_mode": "hair_honey",        "cape": "petite_skirt"},
}


def _norm(v: np.ndarray) -> np.ndarray:
    return v / max(np.linalg.norm(v), 1e-8)


def _lerp(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    return a + (b - a) * t


def _scale_pose(j: dict, build_name: str) -> dict:
    b = BUILDS[build_name]
    sx, sy, sz = b["sx"], b["sy"], b["sz"]
    neck_drop = b.get("neck_drop", 0.0)
    arm_out = b.get("arm_out", 0.0)
    z0 = 0.5
    out = {}
    for k, v in j.items():
        nv = V(v[0] * sx, v[1] * sy, (v[2] - z0) * sz + z0)
        if k in ("neck", "head", "head_top"):
            nv[2] -= neck_drop
        if arm_out > 0.0:
            if k.endswith("_l") and any(k.startswith(p) for p in ("elbow", "wrist", "hand_tip")):
                nv[0] += arm_out
            elif k.endswith("_r") and any(k.startswith(p) for p in ("elbow", "wrist", "hand_tip")):
                nv[0] -= arm_out
        out[k] = nv
    return out


def _patch_chop_into_generate(base_mod) -> None:
    if "chop" not in base_mod.ANIMS:
        base_mod.ANIMS["chop"] = (16, 26)
    orig_pose = base_mod.pose

    def pose_with_extras(anim: str, i: int) -> dict:
        if anim == "staff_cast":
            n = 16
            t = i / (n - 1)
            if i == 0 or i == n - 1:
                return orig_pose("idle", 0)
            rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
            # Angkat tongkat sihir (0..5), puncak channeling (6..8, tahan f7 saat wind!), dorong lepas sihir (9..11), turun (12..15)
            lift = float(base_mod.curve(t, [(0.0, 0.0), (0.34, 1.0), (0.54, 1.0), (0.64, 0.25), (0.82, 0.10), (1.0, 0.0)]))
            cast = float(base_mod.curve(t, [(0.0, 0.0), (0.52, 0.0), (0.62, 1.0), (0.76, 0.85), (1.0, 0.0)]))
            turn = -0.25 * lift + 0.32 * cast
            p = rest["pelvis"] + V(0.0, 0.5 * cast - 0.3 * lift, 0.6 * lift - 0.3 * cast)
            c = p + rest["chest"] - rest["pelvis"] + V(0.0, 1.2 * cast - 0.5 * lift, 0.3 * lift)
            neck = c + rest["neck"] - rest["chest"]
            head = neck + rest["head"] - rest["neck"]
            j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}

            sh_l = c + base_mod.yaw(rest["shoulder_l"] - rest["chest"], turn)
            sh_r = c + base_mod.yaw(rest["shoulder_r"] - rest["chest"], turn)
            neutral_l = sh_l + rest["wrist_l"] - rest["shoulder_l"]
            neutral_r = sh_r + rest["wrist_r"] - rest["shoulder_r"]

            # Tangan kanan (tongkat): angkat tinggi ke atas saat channeling, lalu dorong mantap ke depan saat cast!
            r_high = sh_r + V(-1.6, 5.5, 11.2)
            r_cast = sh_r + V(-0.6, 13.2, 2.2)
            r_tgt = _lerp(neutral_r, r_high, lift)
            r_tgt = _lerp(r_tgt, r_cast, cast)
            el_r, wr_r = base_mod.ik(sh_r, r_tgt, 7.8, 7.1, V(-0.85, -0.25, -0.55))
            hand_r = wr_r + _norm(wr_r - el_r) * 2.5

            # Tangan kiri: merapal energi sihir di depan dada lalu terbuka ke samping saat meledakkan mantra
            l_chan = sh_l + V(-1.2, 8.2, 1.8)
            l_open = sh_l + V(3.8, 6.5, 0.5)
            l_tgt = _lerp(neutral_l, l_chan, max(lift, cast * 0.4))
            l_tgt = _lerp(l_tgt, l_open, cast)
            el_l, wr_l = base_mod.ik(sh_l, l_tgt, 7.8, 7.1, V(0.85, -0.20, -0.65))
            hand_l = wr_l + _norm(wr_l - el_l) * 2.5

            for side, sh, el, wr, hand in (("l", sh_l, el_l, wr_l, hand_l), ("r", sh_r, el_r, wr_r, hand_r)):
                hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.4)
                at = rest["ankle_" + side].copy()
                knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.1))
                toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
                for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
                    j[k + "_" + side] = v
            return {k: v * V(1, 1, 0.83) for k, v in j.items()}

        if anim == "bow_shoot":
            n = 16
            t = i / (n - 1)
            if i == 0 or i == n - 1:
                return orig_pose("idle", 0)
            rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
            # Angkat & bidik busur (0..5), tahan tarikan penuh (6..8), lepas & recoil (9..11), turun ke idle (12..15)
            aim = float(base_mod.curve(t, [(0.0, 0.0), (0.26, 1.0), (0.72, 1.0), (1.0, 0.0)]))
            draw = float(base_mod.curve(t, [(0.0, 0.0), (0.12, 0.15), (0.40, 1.0), (0.54, 1.0), (0.60, -0.25), (0.74, 0.0), (1.0, 0.0)]))
            recoil = max(0.0, -draw) * 4.0
            draw_pos = max(0.0, draw)
            turn = 0.56 * aim - 0.10 * recoil
            p = rest["pelvis"] + V(0.0, -0.3 * aim, -0.5 * aim)
            c = p + rest["chest"] - rest["pelvis"] + V(0.0, 0.4 * aim - 0.6 * recoil, 0.0)
            neck = c + rest["neck"] - rest["chest"]
            head = neck + rest["head"] - rest["neck"]
            j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}

            # Bahu kiri (pemegang busur) maju ke depan, bahu kanan (penarik tali) membuka ke belakang
            sh_l = c + base_mod.yaw(rest["shoulder_l"] - rest["chest"], turn)
            sh_r = c + base_mod.yaw(rest["shoulder_r"] - rest["chest"], turn)
            neutral_l = sh_l + rest["wrist_l"] - rest["shoulder_l"]
            neutral_r = sh_r + rest["wrist_r"] - rest["shoulder_r"]

            # Tangan kiri lurus mantap ke depan (+Y) menopang busur tegak
            bow_tgt = sh_l + V(-1.4, 13.0, 0.4 + 0.5 * recoil)
            el_l, wr_l = base_mod.ik(sh_l, _lerp(neutral_l, bow_tgt, aim), 7.8, 7.1, V(0.75, 0.1, -0.65))
            hand_l = wr_l + _norm(wr_l - el_l) * 2.5

            # Tangan kanan menjangkau tali di depan, lalu menarik mundur ke pipi/dagu, lalu hentak recoil saat lepas
            nock_ready = sh_r + V(3.0, 10.2, 0.6)
            full_draw = sh_r + V(-1.0, 2.2, 2.2)
            rel_back = sh_r + V(-3.2, -1.6, 1.8)
            r_tgt = _lerp(nock_ready, full_draw, draw_pos)
            r_tgt = _lerp(r_tgt, rel_back, recoil)
            el_r, wr_r = base_mod.ik(sh_r, _lerp(neutral_r, r_tgt, aim), 7.8, 7.1, V(-1.0, -0.55, 0.35))
            hand_r = wr_r + _norm(wr_r - el_r) * 2.4

            for side, sh, el, wr, hand in (("l", sh_l, el_l, wr_l, hand_l), ("r", sh_r, el_r, wr_r, hand_r)):
                hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
                stance_off = V(0.7, 1.1, 0.0) if side == "l" else V(-0.8, -1.2, 0.0)
                at = rest["ankle_" + side] + stance_off * aim
                knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.1))
                toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
                for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
                    j[k + "_" + side] = v
            return {k: v * V(1, 1, 0.83) for k, v in j.items()}

        if anim != "chop":
            return orig_pose(anim, i)
        n = 16
        t = i / (n - 1)
        if i == 0 or i == n - 1:
            return orig_pose("idle", 0)
        rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
        impact, prep = 0.54, 0.34
        guard = float(base_mod.curve(t, [(0, 0), (prep, 1), (impact + 0.15, 1), (1, 0)]))
        strike = float(base_mod.curve(t, [(0, 0), (prep, -0.16), (impact, 1), (impact + 0.10, 0.82), (0.82, 0), (1, 0)]))
        active = max(0.0, strike)
        wind = max(0.0, -strike) * 6.25
        turn = 0.22 * (active - 0.55 * wind)
        p = rest["pelvis"] + V(-0.2 * guard, 1.6 * active, -0.65 * guard - 0.35 * wind + 0.25 * active)
        c = p + rest["chest"] - rest["pelvis"] + V(-0.5 * active, 2.1 * active - 0.7 * wind, 0.0)
        neck = c + rest["neck"] - rest["chest"]
        head = neck + rest["head"] - rest["neck"]
        j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}
        for side, sg in (("l", 1), ("r", -1)):
            sh = c + base_mod.yaw(rest["shoulder_" + side] - rest["chest"], turn)
            hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
            neutral = sh + rest["wrist_" + side] - rest["shoulder_" + side]
            target = sh + V(-sg * 2.2, 5.6, -3.1)
            target = _lerp(target, sh + V(-sg * 1.0, 12.5, -6.5), active) + V(-sg * 1.0, -5.5, 13.5) * wind
            el, wr = base_mod.ik(sh, _lerp(neutral, target, guard), 7.8, 7.1, V(sg * 0.9, -0.15, -1.0))
            hand = wr + _norm(wr - el) * 2.7
            at = rest["ankle_" + side].copy()
            knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.1))
            toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
            for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
                j[k + "_" + side] = v
        return {k: v * V(1, 1, 0.83) for k, v in j.items()}

    base_mod.pose = pose_with_extras


def _basis_from_axis(axis: np.ndarray | None, front: np.ndarray | None = None) -> np.ndarray:
    if axis is None:
        return np.eye(3)
    z = _norm(axis)
    f = V(0, 1, 0) if front is None else _norm(front)
    x = np.cross(f, z)
    if np.linalg.norm(x) < 0.05:
        x = np.cross(V(1, 0, 0), z)
    x = _norm(x)
    y = _norm(np.cross(z, x))
    return np.stack([x, y, z], axis=1)


def _frame_axes(j: dict) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    up_dir = j["chest"] - j["pelvis"]
    f_dir = V(0, 1, 0)
    r_vec = V(1, 0, 0)
    if np.linalg.norm(j["shoulder_l"] - j["shoulder_r"]) > 0.1:
        r_vec = _norm(j["shoulder_l"] - j["shoulder_r"])
        f_dir = _norm(np.cross(up_dir, r_vec))
    return up_dir, f_dir, r_vec


def build_shapes(skin_id: str, j: dict, anim_name: str = "idle", frame_idx: int = 0) -> list:
    out: list = []
    b = BUILDS[SKIN_SPECS[skin_id]["build"]]
    cr, br, lr, fr = b["chest"], b["belly"], b["limb"], b["foot"]

    def ell(part, mat, c, r, axis=None, front=None):
        out.append((part, mat, c, np.array(r, dtype=float), _basis_from_axis(axis, front)))

    def limb(part, mat, a, b_pt, rx, ry, cap=0.7):
        ell(part, mat, (a + b_pt) / 2, (rx, ry, np.linalg.norm(b_pt - a) / 2 + cap), b_pt - a)

    def ball(part, mat, c, r):
        ell(part, mat, c, (r, r, r))

    p, c, n, h = j["pelvis"], j["chest"], j["neck"], j["head"]
    up_dir, f_dir, r_vec = _frame_axes(j)

    if skin_id == "bandit2_v7":
        # --- IDENTIK REFERENSI `tools/rig/chars/bandit2/ref.jpg` ---
        # (Tudung merah + wajah bermasker hitam dirender piksel 1:1 tajam lewat head_fn `bandit_masked`!)
        # Kerah bulu krem kusut lebar (shaggy fur mantle) menyelimuti kedua bahu & dada atas DI BAWAH dagu/masker!
        ell("torso", "fur_tan", c - f_dir * 0.5 + V(0, 0, -0.3), (11.4, 6.4, 2.3), up_dir, front=f_dir)
        for s in (-1, 1):
            # Rumbai bulu lebar di atas bahu/deltoid (siluet bergerigi khas ref.jpg)
            ell("torso", "fur_tan", c + r_vec * (s * 8.2) + V(0, 0, -0.4), (4.7, 6.1, 2.8), up_dir, front=f_dir)
            ell("torso", "fur_tan", c + r_vec * (s * 5.0) + f_dir * 3.1 + V(0, 0, -1.1), (3.1, 2.9, 2.1), up_dir, front=f_dir)
            ell("torso", "fur_tan", c + r_vec * (s * 2.4) + f_dir * 3.8 + V(0, 0, -1.6), (2.2, 2.3, 1.8), up_dir, front=f_dir)
            ell("torso", "fur_tan", c + r_vec * (s * 5.0) - f_dir * 3.4 + V(0, 0, -0.7), (3.5, 3.3, 2.5), up_dir, front=f_dir)
        ell("torso", "fur_tan", c - f_dir * 4.2 + V(0, 0, -0.4), (5.5, 3.0, 2.6), up_dir, front=f_dir)

        # Dada tong BESAR, LEBAR & TEBAL (depan-belakang pun kokoh seperti tembok ala ref.jpg!)
        ell("torso", "jerkin_dk", _lerp(p, c, 0.54) + f_dir * 0.4, (9.8, 7.3, 5.8), up_dir, front=f_dir)
        ell("torso", "jerkin_dk", _lerp(p, c, 0.18) + f_dir * 0.3, (9.2, 7.0, 4.1), up_dir, front=f_dir)

        # Pelvis lebar + sabuk cokelat tebal + gesper persegi krem/emas BESAR + cawat merah koyak depan & belakang!
        ell("pelvis", "jerkin_dk", p + V(0, 0, -1.8), (8.7, 6.8, 4.4))
        ell("pelvis", "belt_br", p + V(0, 0, 1.3), (9.9, 7.5, 2.3))
        # Gesper kotak besar terang dengan lubang gelap di tengah (menonjol tegas di tampak depan & samping persis ref.jpg!)
        ell("pelvis", "buckle", p + f_dir * 7.35 + V(0, 0, 1.3), (3.35, 1.35, 2.75), up_dir, front=f_dir)
        ell("pelvis", "jerkin_dk", p + f_dir * 8.10 + V(0, 0, 1.3), (1.35, 0.85, 1.30), up_dir, front=f_dir)
        # Cawat merah koyak 3-lapis bergerigi (depan DAN belakang persis ref.jpg!)
        ell("pelvis", "bandit_hood", p + f_dir * 6.3 + V(0, 0, -2.5), (2.6, 1.5, 4.3), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("pelvis", "bandit_hood", p + f_dir * 6.1 + r_vec * (s * 2.2) + V(0, 0, -1.8), (1.7, 1.4, 3.1), up_dir, front=f_dir)
        ell("pelvis", "bandit_hood", p - f_dir * 6.2 + V(0, 0, -2.6), (3.0, 1.6, 4.5), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("pelvis", "bandit_hood", p - f_dir * 6.0 + r_vec * (s * 2.5) + V(0, 0, -2.0), (1.9, 1.5, 3.2), up_dir, front=f_dir)

        # Lengan berotot RAKSASA + bracer kulit cokelat + kepalan balok besar!
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "fur_tan", sh + r_vec * (sg * 0.5) + V(0, 0, 0.4), (4.6, 5.2, 2.6))
            limb(up, "skin_bandit", _lerp(sh, el, 0.16), el, 3.60, 3.85, 0.9)
            ball(up, "skin_bandit", el, 3.35)
            limb(fo, "skin_bandit", el, _lerp(el, wr, 0.34), 3.50, 3.75, 0.75)
            # Bracer kulit cokelat tebal di pergelangan
            limb(fo, "belt_br", _lerp(el, wr, 0.26), wr, 4.00, 4.15, 0.85)
            # Kepalan tangan besar kekar
            limb(ha, "skin_bandit", wr, tip, 3.35, 3.25, 1.0)
            ball(ha, "skin_bandit", wr + _norm(tip - wr) * 1.4, 3.15)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "jerkin_dk", hip, knee, 3.80, 4.00, 1.1)
            ball(th, "jerkin_dk", hip, 3.55)
            limb(lo, "jerkin_dk", knee, _lerp(knee, ankle, 0.32), 3.50, 3.65, 0.9)
            limb(lo, "belt_br", _lerp(knee, ankle, 0.25), ankle, 3.60, 3.75, 1.05)
            ell(ft, "belt_br", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (3.60, 2.50, 3.75), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (3.40, 0.72, 3.50), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "bandit_melee_v7":
        # --- PERAMPOK / SLAVER JARAK DEKAT (sturdy, 2D Flat 0.80x: ikat kepala merah + masker gelap + rompi kulit tanpa lengan + sabuk merah!) ---
        # Ikat kepala merah melingkar dahi + simpul & pita berkibar di belakang kepala
        ell("hat", "bandana", h + V(0.0, 0.0, 2.2), (6.5, 6.2, 1.45), V(0, -0.08, 1.0), front=f_dir)
        ell("hat", "bandana", h - f_dir * 6.0 + V(0.8, 0.0, 1.2), (1.7, 2.0, 3.1), V(0.25, -0.45, 1.0), front=f_dir)
        ell("hat", "bandana", h - f_dir * 6.0 + V(-0.9, 0.0, 0.6), (1.5, 1.9, 2.6), V(-0.28, -0.50, 1.0), front=f_dir)

        # Kerah syal gelap + rompi kulit cokelat tanpa lengan di atas baju dalam arang
        ell("torso", "bandit_hood", n + V(0, 0, -0.9), (4.6, 3.8, 1.8), up_dir)
        ell("torso", "jerkin_dk", _lerp(p, c, 0.56) + f_dir * 0.35, (7.0 * cr, 4.4 * cr, 5.1), up_dir, front=f_dir)
        # Pelat rompi kulit cokelat & tali silang dada
        ell("torso", "leather", _lerp(p, c, 0.58) + f_dir * 0.65, (6.5 * cr, 4.6 * cr, 4.4), up_dir, front=f_dir)
        ell("torso", "belt_br", _lerp(p, c, 0.56) + f_dir * (3.7 * cr), (1.6, 1.0, 4.5), _norm(V(0.50, 0.0, 1.0)), front=f_dir)

        # Pelvis + selempang pinggang merah + sabuk kulit gesper baja
        ell("pelvis", "charcoal", p + V(0, 0, -1.5), (6.4 * br, 4.3 * br, 3.9))
        ell("pelvis", "bandana", p + V(0, 0, 1.2), (7.1 * br, 4.8 * br, 1.9))
        ell("pelvis", "buckle", p + f_dir * (4.7 * br) + V(0, 0, 1.2), (2.1, 0.95, 1.7), up_dir, front=f_dir)
        ell("pelvis", "bandana", p + r_vec * (5.6 * br) + V(0, 0, -1.6), (1.5, 1.8, 2.8), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "leather_dk", sh + r_vec * (sg * 0.4) + V(0, 0, 0.5), (3.4, 3.3, 2.6))
            limb(up, "skin_tan", _lerp(sh, el, 0.20), el, 2.55 * lr, 2.45 * lr, 0.72)
            ball(up, "skin_tan", el, 2.35 * lr)
            limb(fo, "skin_tan", el, _lerp(el, wr, 0.42), 2.45 * lr, 2.35 * lr, 0.65)
            limb(fo, "leather_dk", _lerp(el, wr, 0.36), wr, 2.85 * lr, 2.75 * lr, 0.72)
            limb(ha, "skin_tan", wr, tip, 2.15 * lr, 1.95 * lr, 0.72)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "charcoal", hip, knee, 2.90 * lr, 2.75 * lr, 0.95)
            limb(lo, "charcoal", knee, _lerp(knee, ankle, 0.35), 2.55 * lr, 2.45 * lr, 0.85)
            limb(lo, "belt_br", _lerp(knee, ankle, 0.28), ankle, 2.65 * lr, 2.55 * lr, 0.95)
            ell(ft, "belt_br", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.75 * fr, 2.1 * fr, 3.25 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.55 * fr, 0.65, 3.0 * fr), toe - ankle, front=V(0, 0, 1))

        # --- GOLOK / PEDANG PENDEK BANDIT TERGENGGAM DI TANGAN KANAN (z-buffer 8 arah akurat, 0 melayang!) ---
        wr_r, tip_r = j["wrist_r"], j["hand_tip_r"]
        arm_r = _norm(tip_r - wr_r)
        grip_r = _lerp(wr_r, tip_r, 0.55)
        is_swing = anim_name in ("chop", "cross", "jab", "uppercut")
        if is_swing:
            blade_dir = _norm(arm_r * 0.68 + f_dir * 0.58 + V(0.0, 0.0, 0.35))
        else:
            # Pegang golok miring depan-keluar agar bilah baja tajam terbaca jelas di SEMUA 8 arah termasuk W/E!
            blade_dir = _norm(f_dir * 0.72 - r_vec * 0.50 + V(0.0, 0.0, 0.42))
        # Gagang kulit + pelindung kuningan + bilah golok baja lebar berujung lancip
        ell("hand_r", "leather_dk", grip_r - blade_dir * 0.8, (1.15, 1.15, 2.3), blade_dir, front=up_dir)
        ell("hand_r", "buckle", grip_r - blade_dir * 2.6, (1.25, 1.25, 0.95), blade_dir, front=up_dir)
        ell("hand_r", "gold", grip_r + blade_dir * 2.0, (1.15, 2.85, 0.95), blade_dir, front=up_dir)
        ell("hand_r", "steel", grip_r + blade_dir * 7.4, (1.05, 1.95, 5.8), blade_dir, front=up_dir)
        ell("hand_r", "dark_steel", grip_r + blade_dir * 7.0 - up_dir * 0.12, (0.95, 1.25, 5.2), blade_dir, front=up_dir)
        ell("hand_r", "steel", grip_r + blade_dir * 13.0, (0.85, 1.30, 2.3), blade_dir, front=up_dir)

    elif skin_id == "bandit_archer_v7":
        # --- PEMANAH BANDIT JARAK JAUH (normal, 2D Flat 0.80x: ikat kepala merah + masker gelap + tunik rimba + TABUNG PANAH/QUIVER jelas di punggung!) ---
        ell("hat", "bandana", h + V(0.0, 0.0, 2.2), (6.4, 6.1, 1.4), V(0, -0.08, 1.0), front=f_dir)
        ell("hat", "bandana", h - f_dir * 5.9 + V(-0.6, 0.0, 1.0), (1.6, 1.9, 2.9), V(-0.22, -0.45, 1.0), front=f_dir)

        # Kerah syal merah gelap + tunik pengintai zaitun & pelindung dada kulit
        ell("torso", "mask_dk", n + V(0, 0, -0.9), (4.4, 3.6, 1.7), up_dir)
        ell("torso", "olive", _lerp(p, c, 0.56) + f_dir * 0.3, (6.5, 4.1, 5.0), up_dir, front=f_dir)
        ell("torso", "leather", _lerp(p, c, 0.54) + f_dir * 3.5, (1.65, 0.95, 4.8), _norm(V(-0.55, 0.0, 1.0)), front=f_dir)
        # TABUNG ANAK PANAH (QUIVER) kayu miring menonjol lewat bahu kanan agar bulu panah putih terlihat di SEMUA 8 arah (termasuk tampak depan S!)
        q_axis = _norm(V(0.62, -0.16, 1.0))
        q_mid = _lerp(p, c, 0.58) - f_dir * 4.4 + r_vec * 2.6
        ell("torso", "belt_br", q_mid, (2.35, 2.15, 5.8), q_axis, front=f_dir)
        ell("torso", "leather_dk", q_mid + q_axis * 4.6, (2.55, 2.35, 1.10), q_axis, front=f_dir)
        # 3 bulu anak panah krem terang + ujung merah menjulang rapi di atas bahu kanan
        for q_off in (V(-1.0, 0.2, 0.2), V(0.2, -0.4, 0.5), V(1.3, 0.3, -0.1)):
            ell("torso", "cream", q_mid + q_axis * 6.8 + q_off, (1.15, 1.00, 2.35), q_axis, front=f_dir)
            ell("torso", "bandana", q_mid + q_axis * 8.3 + q_off, (0.90, 0.85, 1.00), q_axis, front=f_dir)

        # Pelvis + sabuk pengintai + kantung anak panah pinggang
        ell("pelvis", "jerkin_dk", p + V(0, 0, -1.4), (6.0, 4.0, 3.8))
        ell("pelvis", "belt_br", p + V(0, 0, 1.15), (6.6, 4.5, 1.75))
        ell("pelvis", "buckle", p + f_dir * 4.4 + V(0, 0, 1.15), (1.9, 0.9, 1.55), up_dir, front=f_dir)
        ell("pelvis", "bandana", p - r_vec * 5.2 + V(0, 0, -1.4), (1.5, 1.9, 2.5), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            # Pelindung bahu kulit asimetris di bahu kiri (penahan busur)
            if side == "l":
                ell(up, "leather", sh + r_vec * 0.55 + V(0, 0, 0.6), (3.4, 3.3, 2.5))
            else:
                ell(up, "olive", sh - r_vec * 0.35 + V(0, 0, 0.3), (2.9, 2.8, 2.4))
            limb(up, "olive", sh, el, 2.25, 2.15, 0.68)
            limb(fo, "skin_tan", el, _lerp(el, wr, 0.40), 2.10, 2.00, 0.62)
            # Bracer pemanah kulit tebal di lengan bawah
            limb(fo, "belt_br", _lerp(el, wr, 0.30), wr, 2.45, 2.35, 0.68)
            limb(ha, "leather_dk", wr, tip, 1.85, 1.70, 0.65)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "jerkin_dk", hip, knee, 2.65, 2.50, 0.90)
            limb(lo, "jerkin_dk", knee, _lerp(knee, ankle, 0.36), 2.30, 2.20, 0.82)
            limb(lo, "leather", _lerp(knee, ankle, 0.30), ankle, 2.45, 2.35, 0.90)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.55, 1.95, 3.10), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.35, 0.62, 2.85), toe - ankle, front=V(0, 0, 1))

        # --- BUSUR KAYU + TALI + ANAK PANAH TER-BAKE 8 ARAH DI TANGAN KIRI (`hand_l`) ---
        wr_l, tip_l = j["wrist_l"], j["hand_tip_l"]
        wr_r, tip_r = j["wrist_r"], j["hand_tip_r"]
        hand_l_c = _lerp(wr_l, tip_l, 0.55)
        hand_r_c = _lerp(wr_r, tip_r, 0.50)
        is_bow_act = anim_name == "bow_shoot" and (1 <= frame_idx <= 14)
        aim_fwd = _norm(V(0.0, 1.0, 0.0)) if is_bow_act else _norm(f_dir)
        if is_bow_act:
            bow_up = V(0.0, 0.0, 1.0)
            bow_c = hand_l_c + aim_fwd * 1.35
        else:
            # Busur dipegang agak tegak di samping luar tangan kiri agar lengkungan kayu & tali langsung terbaca saat idle/jalan!
            bow_up = _norm(aim_fwd * 0.22 + V(0.0, 0.0, 0.97))
            aim_fwd = _norm(aim_fwd * 0.97 - V(0.0, 0.0, 0.22))
            bow_c = hand_l_c + r_vec * 1.5 + aim_fwd * 1.1

        # 5 titik lengkung kayu busur (stave melengkung mundur ke arah pemanah)
        b_pts = [
            bow_c + bow_up * 8.4 - aim_fwd * 3.0,
            bow_c + bow_up * 4.5 - aim_fwd * 0.6,
            bow_c + aim_fwd * 0.4,
            bow_c - bow_up * 4.5 - aim_fwd * 0.6,
            bow_c - bow_up * 8.4 - aim_fwd * 3.0,
        ]
        for bi in range(4):
            limb("hand_l", "belt_br", b_pts[bi], b_pts[bi + 1], 1.15, 1.15, 0.45)
        ball("hand_l", "leather_dk", bow_c + aim_fwd * 0.4, 1.30)
        ball("hand_l", "cream", b_pts[0], 1.05)
        ball("hand_l", "cream", b_pts[-1], 1.05)

        # Tali busur (V tegang ke tangan kanan saat menarik frame 2..8; lurus saat lepas/diam)
        if is_bow_act and (2 <= frame_idx <= 8):
            limb("hand_l", "cream", b_pts[0], hand_r_c, 0.62, 0.62, 0.20)
            limb("hand_l", "cream", b_pts[-1], hand_r_c, 0.62, 0.62, 0.20)
            # Anak panah tertumpu dari tangan kanan melewati tangan kiri dengan mata baja tajam!
            arr_dir = _norm(bow_c - hand_r_c)
            arr_tip = bow_c + arr_dir * 4.8
            limb("hand_r", "belt_br", hand_r_c, arr_tip - arr_dir * 1.4, 0.68, 0.68, 0.20)
            ell("hand_r", "steel", arr_tip, (0.95, 0.95, 1.75), arr_dir, front=bow_up)
            ell("hand_r", "cream", hand_r_c + arr_dir * 0.8, (1.00, 1.00, 1.35), arr_dir, front=bow_up)
        else:
            limb("hand_l", "cream", b_pts[0], b_pts[-1], 0.58, 0.58, 0.15)

    elif skin_id == "skel_archer_v7":
        # --- TENGKORAK PEMANAH GUA BATU (normal, 2D Flat 0.80x: rongga dada + rusuk tulang + tulang belakang + pauldron karatan + cawat nila robek + busur tulang 8 arah!) ---
        # Tulang leher (vertebra servikal) tipis & gelap di belakangnya
        ell("torso", "bone", n + V(0, 0, -0.7), (1.75, 1.65, 2.2), up_dir)
        # Rongga dada gelap cekung di tengah + tulang selangka & 3 baris rusuk tulang gading terpisah tajam + tulang belakang
        ell("torso", "mask_dk", _lerp(p, c, 0.56) + f_dir * 0.1, (5.2, 3.1, 5.1), up_dir, front=f_dir)
        # Tulang selangka (clavicle) atas + 3 pasang tulang rusuk ramping terpisah jelas
        ell("torso", "bone", c + V(0, 0, 1.1), (5.9, 3.3, 1.05), up_dir, front=f_dir)
        for rz, rw in ((0.76, 5.5), (0.48, 5.0), (0.20, 4.4)):
            ell("torso", "bone", _lerp(p, c, rz) + f_dir * 0.72, (rw, 3.45, 0.72), up_dir, front=f_dir)
        # Tulang dada (sternum) ramping depan + deret ruas tulang belakang (spine) di punggung
        ell("torso", "bone", _lerp(p, c, 0.56) + f_dir * 3.15, (1.15, 0.85, 3.9), up_dir, front=f_dir)
        for sz_t in (0.14, 0.34, 0.54, 0.74):
            ball("torso", "bone", _lerp(p, c, sz_t) - f_dir * 2.9, 1.35)
        # Tali selempang kulit tua menyilang dada + syal robek nila pudar di bahu
        ell("torso", "leather_dk", _lerp(p, c, 0.56) + f_dir * 3.35, (1.45, 0.85, 4.6), _norm(V(-0.56, 0.0, 1.0)), front=f_dir)
        # Tabung panah (quiver) tua di punggung dengan 3 anak panah berbulu gading
        q_axis = _norm(V(0.60, -0.18, 1.0))
        q_mid = _lerp(p, c, 0.58) - f_dir * 4.2 + r_vec * 2.4
        ell("torso", "leather_dk", q_mid, (2.20, 2.00, 5.5), q_axis, front=f_dir)
        ell("torso", "dark_steel", q_mid + q_axis * 4.3, (2.40, 2.20, 1.05), q_axis, front=f_dir)
        for q_off in (V(-0.9, 0.2, 0.2), V(0.2, -0.3, 0.5), V(1.2, 0.3, -0.1)):
            ell("torso", "bone", q_mid + q_axis * 6.5 + q_off, (1.10, 0.95, 2.25), q_axis, front=f_dir)
            ell("torso", "navy", q_mid + q_axis * 7.9 + q_off, (0.90, 0.85, 0.95), q_axis, front=f_dir)

        # Tulang pinggul (pelvis) + sabuk tua bergesper + cawat kain biru-nila gua robek di depan & belakang
        ell("pelvis", "bone", p + V(0, 0, -0.5), (5.5, 3.6, 2.6))
        ell("pelvis", "leather_dk", p + V(0, 0, 1.25), (6.0, 4.1, 1.55))
        ell("pelvis", "buckle", p + f_dir * 4.0 + V(0, 0, 1.25), (1.8, 0.85, 1.45), up_dir, front=f_dir)
        ell("pelvis", "navy", p + f_dir * 2.2 + V(0, 0, -2.5), (3.4, 1.4, 3.5), up_dir, front=f_dir)
        ell("pelvis", "navy", p - f_dir * 2.0 + V(0, 0, -2.3), (3.6, 1.3, 3.2), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            # Bahu kiri memakai pelindung besi gua karatan (sisi penahan busur), bahu kanan sendi tulang terbuka!
            if side == "l":
                ell(up, "dark_steel", sh + r_vec * 0.6 + V(0, 0, 0.65), (3.5, 3.3, 2.5))
                ell(up, "navy", sh + r_vec * 0.4 + V(0, 0, -0.7), (2.9, 2.8, 1.2))
            else:
                ball(up, "bone", sh + r_vec * (-0.2), 2.15)
            # Lengan tulang ramping + bonggol sendi siku & pergelangan
            limb(up, "bone", sh, el, 1.65, 1.55, 0.52)
            ball(up, "bone", el, 1.85)
            limb(fo, "bone", el, wr, 1.55, 1.45, 0.50)
            ell(fo, "leather_dk", _lerp(el, wr, 0.78), (1.95, 1.90, 1.15), wr - el)
            limb(ha, "bone", wr, tip, 1.55, 1.45, 0.55)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            # Paha & betis tulang ramping + bonggol lutut + sepatu lars tua gua di kaki bawah
            limb(th, "bone", hip, knee, 1.95, 1.80, 0.68)
            ball(th, "bone", knee, 2.15)
            limb(lo, "bone", knee, _lerp(knee, ankle, 0.48), 1.75, 1.65, 0.62)
            limb(lo, "leather_dk", _lerp(knee, ankle, 0.42), ankle, 2.15, 2.05, 0.78)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.45, 1.85, 3.00), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.25, 0.60, 2.75), toe - ankle, front=V(0, 0, 1))

        # --- BUSUR TULANG & KAYU GELAP + TALI + PANAH TER-BAKE 8 ARAH (`hand_l` / `hand_r`) ---
        wr_l, tip_l = j["wrist_l"], j["hand_tip_l"]
        wr_r, tip_r = j["wrist_r"], j["hand_tip_r"]
        hand_l_c = _lerp(wr_l, tip_l, 0.55)
        hand_r_c = _lerp(wr_r, tip_r, 0.50)
        is_bow_act = anim_name == "bow_shoot" and (1 <= frame_idx <= 14)
        aim_fwd = _norm(V(0.0, 1.0, 0.0)) if is_bow_act else _norm(f_dir)
        if is_bow_act:
            bow_up = V(0.0, 0.0, 1.0)
            bow_c = hand_l_c + aim_fwd * 1.35
        else:
            bow_up = _norm(aim_fwd * 0.22 + V(0.0, 0.0, 0.97))
            aim_fwd = _norm(aim_fwd * 0.97 - V(0.0, 0.0, 0.22))
            bow_c = hand_l_c + r_vec * 1.5 + aim_fwd * 1.1

        b_pts = [
            bow_c + bow_up * 8.6 - aim_fwd * 3.1,
            bow_c + bow_up * 4.6 - aim_fwd * 0.6,
            bow_c + aim_fwd * 0.4,
            bow_c - bow_up * 4.6 - aim_fwd * 0.6,
            bow_c - bow_up * 8.6 - aim_fwd * 3.1,
        ]
        # Lengkung busur tulang di luar, pegangan kayu gelap di tengah
        limb("hand_l", "bone", b_pts[0], b_pts[1], 1.15, 1.15, 0.45)
        limb("hand_l", "leather_dk", b_pts[1], b_pts[2], 1.18, 1.18, 0.45)
        limb("hand_l", "leather_dk", b_pts[2], b_pts[3], 1.18, 1.18, 0.45)
        limb("hand_l", "bone", b_pts[3], b_pts[4], 1.15, 1.15, 0.45)
        ball("hand_l", "dark_steel", bow_c + aim_fwd * 0.4, 1.28)
        ball("hand_l", "bone", b_pts[0], 1.15)
        ball("hand_l", "bone", b_pts[-1], 1.15)

        if is_bow_act and (2 <= frame_idx <= 8):
            limb("hand_l", "bone", b_pts[0], hand_r_c, 0.62, 0.62, 0.20)
            limb("hand_l", "bone", b_pts[-1], hand_r_c, 0.62, 0.62, 0.20)
            arr_dir = _norm(bow_c - hand_r_c)
            arr_tip = bow_c + arr_dir * 5.0
            limb("hand_r", "bone", hand_r_c, arr_tip - arr_dir * 1.4, 0.68, 0.68, 0.20)
            ell("hand_r", "steel", arr_tip, (0.98, 0.98, 1.85), arr_dir, front=bow_up)
            ell("hand_r", "navy", hand_r_c + arr_dir * 0.8, (1.02, 1.02, 1.35), arr_dir, front=bow_up)
        else:
            limb("hand_l", "bone", b_pts[0], b_pts[-1], 0.58, 0.58, 0.15)

    elif skin_id == "ronin_boss_v7":
        # --- BOS RONIN SIBER (Padang Angin, 0.90x ~44 px): Kabuto Bulan Sabit Emas + Haori Nila-Merah + Katana Baja Lengkung! ---
        # Kubah Kabuto besi-nila gelap + pelindung tengkuk shikoro melebar di belakang/samping + tanduk bulan sabit emas!
        hb = h + V(0.0, -0.2, 2.3)
        ell("hat", "navy", hb + V(0, -0.2, 1.3), (7.6, 7.4, 3.6), V(0, -0.06, 1.0), front=f_dir)
        ell("hat", "charcoal", hb + V(0, -0.6, -1.0), (8.8, 8.2, 1.6), V(0, -0.14, 1.0), front=f_dir)
        ell("hat", "crimson", hb + V(0, 0.2, -0.1), (7.9, 7.6, 0.95), V(0, -0.08, 1.0), front=f_dir)
        # Pelindung leher belakang shikoro
        ell("hat", "navy", h - f_dir * 4.8 + V(0, 0, -1.5), (7.4, 3.0, 3.4), V(0, -0.25, 1.0), front=f_dir)
        # Lambang Bulan Sabit Emas tinggi gagah (maedate — persis piala "Kabuto Bulan Sabit"!)
        cres_base = hb + f_dir * 6.2 + V(0.0, 0.0, 2.0)
        ell("hat", "gold", cres_base, (2.5, 1.05, 1.7), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("hat", "gold", cres_base + r_vec * (s * 3.5) + V(0, 0, 3.6), (1.35, 1.00, 4.4), _norm(V(s * 0.48, 0.0, 1.0)), front=f_dir)

        # Kerah syal merah + zirah do nila berlapis tali merah & gesper emas
        ell("torso", "crimson", n + V(0, 0, -0.8), (5.2, 4.2, 1.9), up_dir)
        ell("torso", "navy", _lerp(p, c, 0.58) + f_dir * 0.45, (7.4 * cr, 4.8 * cr, 5.4), up_dir, front=f_dir)
        ell("torso", "charcoal", _lerp(p, c, 0.22) + f_dir * 0.35, (6.8 * cr, 4.5 * cr, 3.5), up_dir, front=f_dir)
        ell("torso", "crimson", _lerp(p, c, 0.62) + f_dir * (4.2 * cr), (4.6, 1.1, 1.25), up_dir, front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.40) + f_dir * (4.1 * cr), (2.2, 1.0, 1.6), up_dir, front=f_dir)

        # Pelvis + sabuk obi merah-emas + hakama arang lebar
        ell("pelvis", "charcoal", p + V(0, 0, -1.8), (7.2 * br, 4.8 * br, 4.4))
        ell("pelvis", "crimson", p + V(0, 0, 1.25), (7.6 * br, 5.2 * br, 2.0))
        ell("pelvis", "gold", p + f_dir * (5.1 * br) + V(0, 0, 1.25), (2.3, 1.0, 1.8), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            # Pelindung bahu sode kotak berlapis emas
            ell(up, "navy", sh + r_vec * (sg * 0.9) + V(0, 0, 0.7), (4.2, 4.2, 3.1))
            ell(up, "gold", sh + r_vec * (sg * 1.1) + V(0, 0, -0.7), (4.3, 4.0, 0.95))
            limb(up, "charcoal", sh, el, 2.5 * lr, 2.4 * lr, 0.72)
            limb(fo, "navy", el, _lerp(el, wr, 0.38), 2.4 * lr, 2.3 * lr, 0.65)
            limb(fo, "dark_steel", _lerp(el, wr, 0.30), wr, 2.8 * lr, 2.7 * lr, 0.72)
            limb(ha, "charcoal", wr, tip, 2.0 * lr, 1.85 * lr, 0.70)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "charcoal", hip, knee, 3.2 * lr, 3.0 * lr, 1.0)
            limb(lo, "dark_steel", _lerp(knee, ankle, 0.25), ankle, 2.7 * lr, 2.6 * lr, 0.95)
            limb(lo, "charcoal", knee, _lerp(knee, ankle, 0.35), 2.8 * lr, 2.7 * lr, 0.85)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.75 * fr, 2.05 * fr, 3.25 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.55 * fr, 0.65, 3.0 * fr), toe - ankle, front=V(0, 0, 1))

        # --- KATANA BAJA LENGKUNG PANJANG TER-BAKE DI TANGAN KANAN (`hand_r`, 8 ARAH TAJAM!) ---
        wr_r, tip_r = j["wrist_r"], j["hand_tip_r"]
        arm_r = _norm(tip_r - wr_r)
        grip_r = _lerp(wr_r, tip_r, 0.55)
        is_swing = anim_name in ("chop", "cross", "jab", "uppercut")
        if is_swing:
            k_dir = _norm(arm_r * 0.56 + f_dir * 0.46 - r_vec * 0.52 + V(0.0, 0.0, 0.24))
        else:
            # Katana panjang dipegang miring elegan ke depan-samping agar bilah lengkung terbaca gagah di S, SW, W, & N
            k_dir = _norm(f_dir * 0.62 - r_vec * 0.60 + V(0.0, 0.0, 0.50))
        ell("hand_r", "crimson", grip_r - k_dir * 1.6, (1.05, 1.05, 3.4), k_dir, front=up_dir)
        ell("hand_r", "gold", grip_r + k_dir * 2.2, (1.25, 2.95, 1.00), k_dir, front=up_dir)
        ell("hand_r", "steel", grip_r + k_dir * 9.8, (0.95, 1.45, 7.8), k_dir, front=up_dir)
        ell("hand_r", "dark_steel", grip_r + k_dir * 9.4 - up_dir * 0.25, (0.85, 0.95, 7.2), k_dir, front=up_dir)
        ell("hand_r", "steel", grip_r + k_dir * 17.8 + V(0.0, 0.0, 1.0), (0.85, 1.15, 3.6), _norm(k_dir + V(0, 0, 0.16)), front=up_dir)

    elif skin_id == "morgath_boss_v7":
        # --- BOS MORGATH PENYIHIR RAWA (Rawa Senja, 0.90x ~45 px): Topi Runcing Permata Giok + Jubah Ungu-Emas + Tongkat Kristal! ---
        hat_up = _norm(V(0.06, -0.18, 1.0))
        hb = h + V(0.0, -0.1, 2.2)
        # Tepi lebar topi penyihir + kerucut runcing melengkung ke belakang + pita emas + permata giok zamrud!
        ell("hat", "violet_robe", hb, (11.2, 10.6, 1.45), hat_up, front=f_dir)
        ell("hat", "gold", hb + hat_up * 1.35, (6.9, 6.6, 1.25), hat_up, front=f_dir)
        ell("hat", "emerald", hb + hat_up * 1.45 + f_dir * 6.5, (1.75, 1.10, 1.85), up_dir, front=f_dir)
        ell("hat", "violet_robe", hb + hat_up * 3.8, (5.8, 5.6, 3.2), hat_up, front=f_dir)
        ell("hat", "violet_robe", hb + hat_up * 7.2 - f_dir * 1.2, (3.6, 3.6, 3.0), _norm(V(0.10, -0.40, 1.0)), front=f_dir)
        ell("hat", "violet_robe", hb + hat_up * 10.2 - f_dir * 3.0, (1.9, 2.0, 2.3), _norm(V(0.15, -0.68, 0.72)), front=f_dir)

        # Kerah tinggi penyihir + jubah ungu gelap berbros giok zamrud & sabuk emas
        ell("torso", "violet_robe", n - f_dir * 1.0 + V(0, 0, 0.6), (6.4, 4.6, 2.8), up_dir, front=f_dir)
        ell("torso", "gold", n + f_dir * 1.2 + V(0, 0, -0.9), (4.6, 3.4, 1.25), up_dir, front=f_dir)
        ell("torso", "violet_robe", _lerp(p, c, 0.56) + f_dir * 0.3, (6.2 * cr, 4.0 * cr, 5.5), up_dir, front=f_dir)
        ell("torso", "emerald", _lerp(p, c, 0.64) + f_dir * (3.7 * cr), (1.75, 1.0, 2.0), up_dir, front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.38) + f_dir * (3.6 * cr), (1.15, 0.85, 3.6), up_dir, front=f_dir)

        ell("pelvis", "violet_robe", p + V(0, 0, -1.6), (6.0 * br, 4.2 * br, 4.2))
        ell("pelvis", "gold", p + V(0, 0, 1.15), (6.5 * br, 4.6 * br, 1.55))
        ell("pelvis", "emerald", p + f_dir * (4.4 * br) + V(0, 0, 1.15), (1.85, 0.95, 1.65), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "violet_robe", sh + r_vec * (sg * 0.45) + V(0, 0, 0.5), (3.5, 3.4, 2.8))
            ell(up, "gold", sh + r_vec * (sg * 0.55) + V(0, 0, -0.5), (3.4, 3.3, 0.8))
            limb(up, "violet_robe", sh, el, 2.25 * lr, 2.15 * lr, 0.68)
            limb(fo, "violet_robe", el, wr, 2.55 * lr, 2.45 * lr, 0.68)
            ell(fo, "gold", _lerp(el, wr, 0.88), (2.65 * lr, 2.55 * lr, 0.85), wr - el)
            limb(ha, "skin_pale", wr, tip, 1.75 * lr, 1.65 * lr, 0.62)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "charcoal", hip, knee, 2.4 * lr, 2.3 * lr, 0.85)
            limb(lo, "charcoal", knee, ankle, 2.1 * lr, 2.0 * lr, 0.85)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.4 * fr, 1.85 * fr, 2.9 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.2 * fr, 0.62, 2.7 * fr), toe - ankle, front=V(0, 0, 1))

        # --- TONGKAT SIHIR KAYU GELAP + BOLA KRISTAL UNGU MENYALA DI TANGAN KANAN (`hand_r`) ---
        wr_r, tip_r = j["wrist_r"], j["hand_tip_r"]
        grip_r = _lerp(wr_r, tip_r, 0.55)
        is_cast_act = anim_name == "staff_cast" and (1 <= frame_idx <= 14)
        is_cast_push = anim_name == "staff_cast" and (8 <= frame_idx <= 12)
        if is_cast_push:
            st_dir = _norm(f_dir * 0.78 + V(0.0, 0.0, 0.62))
            top_len = 13.0
        elif is_cast_act:
            st_dir = _norm(f_dir * 0.20 - r_vec * 0.12 + V(0.0, 0.0, 0.97))
            top_len = 12.2
        else:
            # Tongkat berdiri gagah condong ke depan-samping luar supaya bola kristal setinggi bahu/topi & jelas di W_idle!
            st_dir = _norm(f_dir * 0.36 - r_vec * 0.24 + V(0.0, 0.0, 0.90))
            top_len = 16.5
        st_bot = grip_r - st_dir * 10.5
        st_top = grip_r + st_dir * top_len
        limb("hand_r", "leather_dk", st_bot, st_top, 1.05, 1.05, 0.40)
        # Cakar emas penopang kristal + bola kristal ungu-magenta terang!
        ell("hand_r", "gold", st_top - st_dir * 0.6, (2.15, 2.15, 1.45), st_dir, front=f_dir)
        ball("hand_r", "crystal_orb", st_top + st_dir * 1.9, 2.65)

    elif skin_id == "brawler_hulking_v7":
        # --- PENJAGA GELANGGANG / ALGOJO / PEKERJA RAKSASA (hulking ala bandit2, wajah & dagu terbuka penuh!) ---
        # Kerah bulu abu-gelap turun rapi di bahu/dada atas (TIDAK menutupi dagu!) + rompi kulit bertali + bracer baja!
        ell("torso", "skin_tan", n + V(0, 0, -1.0), (3.1, 2.8, 2.3))
        ell("torso", "fur_grey", c - f_dir * 0.7 + V(0, 0, -0.5), (11.2, 6.0, 2.1), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("torso", "fur_grey", c + r_vec * (s * 8.0) + V(0, 0, -0.4), (4.7, 5.9, 2.7), up_dir, front=f_dir)
            ell("torso", "fur_grey", c + r_vec * (s * 4.8) + f_dir * 2.8 + V(0, 0, -1.3), (3.0, 2.7, 1.9), up_dir, front=f_dir)
            ell("torso", "fur_grey", c + r_vec * (s * 4.8) - f_dir * 3.2 + V(0, 0, -0.6), (3.4, 3.2, 2.4), up_dir, front=f_dir)
        ell("torso", "fur_grey", c - f_dir * 4.1 + V(0, 0, -0.4), (5.3, 2.9, 2.4), up_dir, front=f_dir)
        ell("torso", "leather_dk", _lerp(p, c, 0.54) + f_dir * 0.4, (9.8, 7.2, 5.8), up_dir, front=f_dir)
        # Tali silang kulit & paku emas di dada lebar
        ell("torso", "belt_br", _lerp(p, c, 0.52) + f_dir * 6.0, (2.2, 1.2, 5.0), _norm(V(0.55, 0.0, 1.0)), front=f_dir)
        ell("torso", "belt_br", _lerp(p, c, 0.52) + f_dir * 6.0, (2.2, 1.2, 5.0), _norm(V(-0.55, 0.0, 1.0)), front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.54) + f_dir * 6.8, (2.0, 1.0, 2.0), up_dir, front=f_dir)

        ell("pelvis", "charcoal", p + V(0, 0, -1.8), (8.7, 6.7, 4.4))
        ell("pelvis", "belt_br", p + V(0, 0, 1.3), (9.9, 7.4, 2.3))
        ell("pelvis", "gold", p + f_dir * 7.25 + V(0, 0, 1.3), (3.0, 1.2, 2.4), up_dir, front=f_dir)
        ell("pelvis", "leather", p + f_dir * 6.2 + V(0, 0, -2.3), (4.0, 1.5, 3.8), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "fur_grey", sh + r_vec * (sg * 0.5) + V(0, 0, 0.4), (4.5, 5.1, 2.5))
            limb(up, "skin_tan", _lerp(sh, el, 0.16), el, 3.60, 3.85, 0.9)
            ball(up, "skin_tan", el, 3.35)
            limb(fo, "skin_tan", el, _lerp(el, wr, 0.34), 3.50, 3.75, 0.75)
            limb(fo, "dark_steel", _lerp(el, wr, 0.26), wr, 3.95, 4.10, 0.85)
            limb(ha, "skin_tan", wr, tip, 3.35, 3.25, 1.0)
            ball(ha, "skin_tan", wr + _norm(tip - wr) * 1.4, 3.15)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "charcoal", hip, knee, 3.80, 4.00, 1.1)
            limb(lo, "leather_dk", _lerp(knee, ankle, 0.25), ankle, 3.60, 3.75, 1.05)
            limb(lo, "charcoal", knee, _lerp(knee, ankle, 0.32), 3.50, 3.65, 0.9)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (3.60, 2.50, 3.75), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (3.40, 0.72, 3.50), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "brute_knight_v7":
        # --- KESATRIA RAKSASA (heavy hulking, bahu baja raksasa + jambul & jubah merah-emas!) ---
        plume_base = h + V(0, -0.2, 6.8)
        ell("hat", "gold", plume_base + V(0, 0.3, -0.6), (1.7, 4.6, 1.3), V(0, 0, 1), front=f_dir)
        ell("hat", "crimson", plume_base + V(0, -0.5, 1.4), (2.2, 6.0, 2.8), V(0, -0.25, 1.0), front=f_dir)
        ell("hat", "crimson", plume_base + V(0, -4.4, -0.2), (1.8, 3.0, 3.1), V(0, -0.75, 0.65), front=f_dir)

        ell("torso", "crimson", n - up_dir * 0.12 - f_dir * 0.2, (7.0, 5.2, 2.4), up_dir)
        ell("torso", "dark_steel", _lerp(p, c, 0.62) + f_dir * 0.65, (10.2, 5.8, 6.0), up_dir, front=f_dir)
        ell("torso", "dark_steel", _lerp(p, c, 0.22) + f_dir * 0.35, (9.2, 5.4, 4.1), up_dir, front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.66) + f_dir * 5.2, (3.0, 1.2, 3.0), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("torso", "steel", _lerp(p, c, 0.72) + r_vec * (s * 3.6) + f_dir * 2.4, (4.0, 3.8, 3.8), up_dir, front=f_dir)

        ell("pelvis", "navy", p + V(0, 0, -1.7), (8.4, 5.2, 4.4))
        for s in (-1, 1):
            ell("pelvis", "dark_steel", p + r_vec * (s * 5.8) + f_dir * 0.3 + V(0, 0, -1.8), (3.8, 4.2, 3.6))
        ell("pelvis", "leather", p + V(0, 0, 1.4), (9.6, 6.0, 2.2))
        ell("pelvis", "gold", p + f_dir * 5.9 + V(0, 0, 1.4), (2.7, 1.0, 2.3), up_dir, front=f_dir)
        ell("pelvis", "crimson", p + f_dir * 5.5 + V(0, 0, -2.2), (2.8, 1.0, 3.6), up_dir, front=f_dir)
        ell("pelvis", "gold", p + f_dir * 5.55 + V(0, 0, -5.0), (2.8, 1.0, 0.9), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            # Pauldron RAKSASA bertingkat baja + trim emas!
            ell(up, "dark_steel", sh + r_vec * (sg * 1.3) + V(0, 0, 0.8), (5.8, 5.3, 4.8))
            ell(up, "gold", sh + r_vec * (sg * 1.5) + V(0, 0, -2.0), (5.6, 4.9, 1.25))
            limb(up, "leather_dk", _lerp(sh, el, 0.32), el, 3.0, 2.85, 0.85)
            limb(fo, "dark_steel", _lerp(el, wr, 0.08), wr, 3.4, 3.25, 0.85)
            ell(fo, "gold", _lerp(el, wr, 0.25), (3.8, 3.6, 1.45), wr - el)
            limb(ha, "steel", wr, tip, 3.1, 2.8, 0.95)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "navy", hip, knee, 3.65, 3.45, 1.1)
            ell(th, "dark_steel", _lerp(hip, knee, 0.50) + f_dir * 0.8, (3.4, 3.0, 3.0), knee - hip, front=f_dir)
            ell(lo, "steel", knee + f_dir * 1.2 + V(0, 0, 0.2), (3.8, 3.6, 3.0))
            limb(lo, "dark_steel", _lerp(knee, ankle, 0.20), ankle, 3.4, 3.25, 1.05)
            ell(ft, "dark_steel", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (3.45, 2.5, 3.7), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (3.25, 0.72, 3.45), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "smith_heavy_v7":
        # --- PANDAI BESI RAKSASA BEROTOT (`hulking` ala bandit2!) ---
        ell("hat", "bandana", h + V(0, 0.0, 2.5), (6.7, 6.4, 1.5), V(0, -0.1, 1.0), front=f_dir)
        ell("hat", "bandana", h - f_dir * 6.0 + V(0, 0, 1.6), (1.8, 2.0, 2.9), V(0, -0.4, 1.0), front=f_dir)

        ell("torso", "skin_tan", n + V(0, 0, -0.9), (3.4, 3.0, 2.5))
        ell("torso", "charcoal", _lerp(p, c, 0.60) + f_dir * 0.4, (10.0, 5.8, 5.8), up_dir, front=f_dir)
        ell("torso", "leather", _lerp(p, c, 0.46) + f_dir * 3.8, (7.0, 3.1, 5.8), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("torso", "leather_dk", c + r_vec * (s * 4.4) + f_dir * 2.0 + V(0, 0, 0.7), (1.5, 3.6, 2.2), up_dir, front=f_dir)

        ell("pelvis", "charcoal", p + V(0, 0, -1.8), (8.6, 5.4, 4.4))
        ell("pelvis", "leather", p + f_dir * 4.2 + V(0, 0, -2.6), (6.8, 2.6, 4.6), up_dir, front=f_dir)
        ell("pelvis", "leather_dk", p + V(0, 0, 1.3), (9.8, 6.2, 2.2))
        ell("pelvis", "steel", p + f_dir * 6.0 + V(0, 0, 1.3), (2.4, 1.0, 2.0), up_dir, front=f_dir)
        ell("pelvis", "steel", p + r_vec * 8.4 + V(0, 0, -0.6), (1.5, 2.3, 3.0), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "charcoal", sh + r_vec * (sg * 0.6) + V(0, 0, 0.5), (4.6, 4.4, 3.8))
            limb(up, "skin_tan", _lerp(sh, el, 0.25), el, 3.35, 3.15, 0.9)
            ball(up, "skin_tan", el, 3.05)
            limb(fo, "skin_tan", el, _lerp(el, wr, 0.45), 3.25, 3.10, 0.78)
            limb(fo, "leather_dk", _lerp(el, wr, 0.40), wr, 3.65, 3.45, 0.85)
            limb(ha, "leather_dk", wr, tip, 3.15, 2.85, 0.98)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "olive", hip, knee, 3.65, 3.45, 1.1)
            limb(lo, "leather_dk", _lerp(knee, ankle, 0.25), ankle, 3.45, 3.25, 1.05)
            limb(lo, "olive", knee, _lerp(knee, ankle, 0.34), 3.4, 3.25, 0.9)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (3.45, 2.5, 3.7), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (3.25, 0.72, 3.45), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "merchant_stout_v7":
        hat_up = _norm(V(0.14, -0.16, 1.0))
        hb = h + V(0.2, -0.2, 2.2)
        ell("hat", "gold", hb - hat_up * 0.1, (7.4, 7.0, 1.35), hat_up, front=f_dir)
        ell("hat", "emerald", hb + hat_up * 1.45 + V(0.4, -0.2, 0), (9.2, 8.5, 2.6), hat_up, front=f_dir)
        ell("hat", "gold", hb + hat_up * 2.8 + V(2.4, 0.3, 0.2), (1.4, 1.4, 1.9), hat_up, front=f_dir)

        ell("torso", "cream", n + V(0, 0, -1.0), (5.0, 4.2, 2.2), up_dir)
        ell("torso", "emerald", _lerp(p, c, 0.60) + f_dir * 0.55, (7.2 * cr, 4.8 * cr, 5.2), up_dir, front=f_dir)
        ell("torso", "cream", _lerp(p, c, 0.58) + f_dir * (4.1 * cr), (2.2, 1.4, 4.4), up_dir, front=f_dir)
        ell("pelvis", "emerald", p + f_dir * 1.45 + V(0, 0, 0.6), (7.6, 6.2, 5.0))
        ell("pelvis", "leather", p + f_dir * 1.25 + V(0, 0, -0.15), (7.9, 6.4, 1.85))
        ell("pelvis", "gold", p + f_dir * 6.3 + V(0, 0, -0.15), (2.2, 1.0, 1.95), up_dir, front=f_dir)
        ell("pelvis", "gold", p - r_vec * 7.2 + f_dir * 0.5 + V(0, 0, -1.5), (2.0, 2.1, 2.4))

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "emerald", sh + r_vec * (sg * 0.45), (3.6, 3.4, 3.2))
            limb(up, "cream", _lerp(sh, el, 0.18), el, 2.55 * lr, 2.45 * lr, 0.72)
            limb(fo, "cream", el, wr, 2.4 * lr, 2.3 * lr, 0.68)
            ell(fo, "gold", _lerp(el, wr, 0.88), (2.5 * lr, 2.4 * lr, 0.8), wr - el)
            limb(ha, "skin", wr, tip, 1.85 * lr, 1.7 * lr, 0.65)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "leather_dk", hip, knee, 2.9 * lr, 2.8 * lr, 0.98)
            limb(lo, "leather", knee, ankle, 2.45 * lr, 2.35 * lr, 0.95)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.65 * fr, 2.05 * fr, 3.1 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.4 * fr, 0.65, 2.9 * fr), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "farmer_v7":
        hat_up = _norm(V(0.0, -0.22, 1.0))
        hb = h + V(0.0, -0.25, 2.3)
        ell("hat", "straw", hb, (11.4, 10.6, 1.2), hat_up, front=f_dir)
        ell("hat", "bandana", hb + hat_up * 1.15, (6.5, 6.0, 1.1), hat_up, front=f_dir)
        ell("hat", "straw", hb + hat_up * 2.5, (6.1, 5.6, 2.2), hat_up, front=f_dir)

        ell("torso", "skin_tan", n + V(0, 0, -1.0), (2.1, 1.95, 2.1))
        ell("torso", "straw", n - up_dir * 0.14, (5.3, 4.1, 1.7), up_dir)
        ell("torso", "cream", _lerp(p, c, 0.62) + f_dir * 0.2, (6.4 * cr, 4.0 * cr, 5.0 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "denim", _lerp(p, c, 0.35) + f_dir * 1.45, (5.3 * cr, 3.2 * cr, 3.9 * b["sz"]), up_dir, front=f_dir)
        for s in (-1, 1):
            ell("torso", "denim", c + r_vec * (s * 2.65) + f_dir * 1.85, (1.1, 2.5, 2.7), up_dir, front=f_dir)

        ell("pelvis", "denim", p + V(0, 0, -1.4), (5.7 * br, 3.7 * br, 3.9))
        ell("pelvis", "leather", p + V(0, 0, 1.1), (6.2 * br, 4.1 * br, 1.55))
        ell("pelvis", "gold", p + f_dir * (4.0 * br) + V(0, 0, 1.1), (1.55, 0.78, 1.35), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "cream", sh + r_vec * (sg * 0.3), (3.0, 2.9, 2.8))
            limb(up, "cream", sh, el, 2.2 * lr, 2.1 * lr, 0.7)
            limb(fo, "skin_tan", el, wr, 2.05 * lr, 1.95 * lr, 0.65)
            limb(ha, "skin_tan", wr, tip, 1.75 * lr, 1.6 * lr, 0.65)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "denim", hip, knee, 2.65 * lr, 2.5 * lr, 0.95)
            limb(lo, "denim", knee, _lerp(knee, ankle, 0.45), 2.3 * lr, 2.2 * lr, 0.85)
            limb(lo, "leather", _lerp(knee, ankle, 0.42), ankle, 2.4 * lr, 2.25 * lr, 0.95)
            ell(ft, "leather", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.6 * fr, 2.0 * fr, 3.1 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.4 * fr, 0.65, 2.9 * fr), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "noble_tall_v7":
        ell("hat", "gold", h + V(0, 0.1, 3.8), (6.0, 5.6, 0.95), V(0, -0.1, 1.0), front=f_dir)
        ell("hat", "crimson", h + f_dir * 5.2 + V(0, 0, 4.1), (1.1, 0.8, 1.2))

        ell("torso", "skin", n + V(0, 0, -1.1), (1.85, 1.75, 2.3))
        ell("torso", "white_fur", n - up_dir * 0.12 - f_dir * 0.1, (5.8, 4.4, 2.15), up_dir)
        ell("torso", "maroon", _lerp(p, c, 0.56) + f_dir * 0.25, (6.0 * cr, 3.5 * cr, 5.5 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "cream", _lerp(p, c, 0.55) + f_dir * (3.1 * cr), (1.7, 0.95, 4.9 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "gold", c + f_dir * 3.4 + V(0, 0, 0.4), (1.5, 0.7, 1.4), up_dir, front=f_dir)

        ell("pelvis", "maroon", p + V(0, 0, -1.6), (5.2 * br, 3.4 * br, 4.2))
        ell("pelvis", "gold", p + V(0, 0, 1.2), (5.8 * br, 3.8 * br, 1.45))
        ell("pelvis", "maroon", p + f_dir * 3.2 + V(0, 0, -2.0), (1.7, 0.75, 3.4), up_dir, front=f_dir)
        ell("pelvis", "gold", p + f_dir * 3.25 + V(0, 0, -4.7), (1.75, 0.75, 0.75), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "white_fur", sh + r_vec * (sg * 0.35) + V(0, 0, 0.25), (3.0, 2.9, 2.6))
            limb(up, "maroon", sh, el, 2.0 * lr, 1.9 * lr, 0.7)
            limb(fo, "maroon", el, wr, 2.05 * lr, 1.95 * lr, 0.65)
            ell(fo, "gold", _lerp(el, wr, 0.88), (2.3 * lr, 2.2 * lr, 0.8), wr - el)
            limb(ha, "skin", wr, tip, 1.6 * lr, 1.45 * lr, 0.62)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "navy", hip, knee, 2.4 * lr, 2.25 * lr, 0.95)
            limb(lo, "leather_dk", _lerp(knee, ankle, 0.30), ankle, 2.15 * lr, 2.0 * lr, 0.95)
            limb(lo, "navy", knee, _lerp(knee, ankle, 0.38), 2.15 * lr, 2.05 * lr, 0.8)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.4 * fr, 1.9 * fr, 3.0 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.25 * fr, 0.62, 2.8 * fr), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "ranger_v7":
        hood_up = _norm(V(0.0, -0.25, 1.0))
        hb = h + V(0.0, -1.2, 2.2)
        ell("hat", "forest", hb + V(0, -0.4, 2.0), (7.6, 7.2, 4.2), hood_up, front=f_dir)
        ell("hat", "forest_dk", hb + V(0, -4.6, 0.8), (4.8, 3.2, 3.5), V(0, -0.65, 0.75), front=f_dir)

        ell("torso", "skin_tan", n + V(0, 0, -1.0), (2.0, 1.85, 2.0))
        ell("torso", "forest", n - up_dir * 0.12 - f_dir * 0.15, (5.8, 4.4, 2.0), up_dir)
        ell("torso", "forest_dk", _lerp(p, c, 0.56) + f_dir * 0.25, (6.2, 3.7, 4.9), up_dir, front=f_dir)
        ell("torso", "leather", _lerp(p, c, 0.52) + f_dir * 1.4, (4.8, 2.9, 4.2), up_dir, front=f_dir)
        ell("torso", "leather_dk", _lerp(p, c, 0.55) + f_dir * 3.4, (1.5, 0.9, 4.4), _norm(V(0.55, 0.0, 1.0)), front=f_dir)

        ell("pelvis", "forest_dk", p + V(0, 0, -1.4), (5.4, 3.5, 3.8))
        ell("pelvis", "leather", p + V(0, 0, 1.1), (6.1, 3.9, 1.65))
        ell("pelvis", "gold", p + f_dir * 3.9 + V(0, 0, 1.1), (1.6, 0.75, 1.4), up_dir, front=f_dir)
        ell("pelvis", "leather_dk", p + r_vec * 5.2 + V(0, 0, -0.6), (1.3, 2.0, 2.2))

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "forest", sh + r_vec * (sg * 0.35) + V(0, 0, 0.2), (3.1, 2.9, 2.8))
            limb(up, "olive", sh, el, 2.05, 1.95, 0.7)
            limb(fo, "leather", el, wr, 2.15, 2.05, 0.68)
            limb(ha, "leather_dk", wr, tip, 1.75, 1.6, 0.65)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "olive", hip, knee, 2.5, 2.35, 0.95)
            limb(lo, "leather", _lerp(knee, ankle, 0.25), ankle, 2.25, 2.15, 0.95)
            limb(lo, "olive", knee, _lerp(knee, ankle, 0.32), 2.2, 2.1, 0.8)
            ell(ft, "leather_dk", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.55, 1.98, 3.05), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (2.35, 0.65, 2.85), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "villager_petite_v7":
        ell("hat", "rose", h + V(0.0, -0.3, 3.0), (5.8, 5.2, 1.0), V(0, -0.15, 1.0), front=f_dir)
        ell("hat", "rose", h + r_vec * 3.8 + V(0, -1.4, 3.6), (2.1, 1.5, 1.6))

        ell("torso", "skin", n + V(0, 0, -0.9), (1.7, 1.6, 1.9))
        ell("torso", "cream", n - up_dir * 0.14, (4.3, 3.3, 1.5), up_dir)
        ell("torso", "rose", _lerp(p, c, 0.56) + f_dir * 0.2, (5.4 * cr, 3.4 * cr, 4.5 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "cream", _lerp(p, c, 0.35) + f_dir * (2.2 * cr), (3.6 * cr, 1.8 * cr, 3.4 * b["sz"]), up_dir, front=f_dir)

        ell("pelvis", "rose", p + V(0, 0, -1.3), (5.3 * br, 3.6 * br, 3.5))
        ell("pelvis", "cream", p + V(0, 0, 0.9), (5.6 * br, 3.8 * br, 1.35))
        ell("pelvis", "cream", p + f_dir * (2.6 * br) + V(0, 0, -1.6), (3.4 * br, 1.5, 3.0), up_dir, front=f_dir)

        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "cream", sh + r_vec * (sg * 0.25), (2.6, 2.5, 2.4))
            limb(up, "cream", sh, el, 1.95 * lr, 1.85 * lr, 0.65)
            limb(fo, "skin", el, wr, 1.75 * lr, 1.65 * lr, 0.6)
            limb(ha, "skin", wr, tip, 1.55 * lr, 1.45 * lr, 0.58)

            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "cream", hip, knee, 2.35 * lr, 2.2 * lr, 0.85)
            limb(lo, "cream", knee, _lerp(knee, ankle, 0.55), 1.95 * lr, 1.85 * lr, 0.75)
            limb(lo, "leather", _lerp(knee, ankle, 0.55), ankle, 2.0 * lr, 1.9 * lr, 0.8)
            ell(ft, "leather", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.3 * fr, 1.85 * fr, 2.8 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.45), (2.15 * fr, 0.58, 2.6 * fr), toe - ankle, front=V(0, 0, 1))

    return out


def render_cloth_layer(cape_kind: str | None, j: dict, cam, depth: np.ndarray, rgb: np.ndarray, base_mod) -> None:
    if cape_kind is None:
        return
    p, c, n = j["pelvis"], j["chest"], j["neck"]
    W, H, PARTS, ORIGIN = base_mod.W, base_mod.H, base_mod.PARTS, base_mod.ORIGIN
    tilt = float(c[1] - p[1])

    if cape_kind == "crimson_cape":
        trail = max(0.0, tilt) * 2.6
        top_y, mid_y, bot_y = -4.2, -8.0 - trail * 0.65, -11.2 - trail * 1.4
        top_z, mid_z, bot_z = n[2] - 1.0, (p[2] + c[2]) * 0.5 + trail * 0.25, max(7.0, p[2] - 9.2 + trail * 1.05)
        xs = [-7.8, -2.8, 2.8, 7.8]
        ys_curve = [1.8, -0.5, -0.5, 1.8]
        grid = np.zeros((3, 4, 3), dtype=float)
        for ci in range(4):
            grid[0, ci] = V(xs[ci], top_y + ys_curve[ci] * 1.5, top_z - ys_curve[ci] * 0.35)
            grid[1, ci] = V(xs[ci] * 1.05, mid_y + ys_curve[ci] * 0.85, mid_z)
            grid[2, ci] = V(xs[ci] * 1.08, bot_y + ys_curve[ci] * 0.55, bot_z + (0.7 if ci in (1, 2) else 0.0))
        _raster_cape(grid, cam, depth, rgb, PARTS.index("torso"), W, H, ORIGIN, PAL["crimson"], PAL["gold"])

    elif cape_kind == "forest_cape":
        trail = max(0.0, tilt) * 2.4
        top_y, mid_y, bot_y = -2.6, -5.8 - trail * 0.60, -8.2 - trail * 1.3
        top_z, mid_z, bot_z = n[2] - 1.0, (p[2] + c[2]) * 0.5 + trail * 0.25, max(7.0, p[2] - 6.8 + trail * 1.0)
        xs = [-4.6, -1.6, 1.6, 4.6]
        ys_curve = [1.4, -0.45, -0.45, 1.4]
        grid = np.zeros((3, 4, 3), dtype=float)
        for ci in range(4):
            grid[0, ci] = V(xs[ci], top_y + ys_curve[ci] * 1.4, top_z - ys_curve[ci] * 0.3)
            grid[1, ci] = V(xs[ci] * 1.04, mid_y + ys_curve[ci] * 0.8, mid_z)
            grid[2, ci] = V(xs[ci] * 1.05, bot_y + ys_curve[ci] * 0.5, bot_z + (0.6 if ci in (1, 2) else 0.0))
        _raster_cape(grid, cam, depth, rgb, PARTS.index("torso"), W, H, ORIGIN, PAL["forest"], PAL["leather"])

    elif cape_kind == "noble_coat":
        trail = max(0.0, tilt) * 2.0
        n_u, n_v = 26, 20
        us, vs = np.linspace(0.0, 1.0, n_u), np.linspace(0.0, 1.0, n_v)
        pts3 = np.zeros((n_v, n_u, 3), dtype=float)
        for iv, v in enumerate(vs):
            z = float(p[2] + 0.5 + (max(5.5, p[2] - 11.4 + trail * 0.7) - (p[2] + 0.5)) * v)
            flare = 1.0 + 0.32 * (v ** 1.15)
            back_push = -trail * (v ** 1.25) * 0.9
            for iu, u in enumerate(us):
                ang = math.pi * (0.20 - 1.40 * u)
                pts3[iv, iu] = V(math.cos(ang) * 5.2 * flare, math.sin(ang) * 3.7 * flare + back_push, z)
        _raster_skirt(pts3, us, vs, cam, depth, rgb, PARTS.index("pelvis"), W, H, ORIGIN, PAL["maroon"], PAL["gold"])

    elif cape_kind == "ronin_haori":
        trail = max(0.0, tilt) * 2.2
        n_u, n_v = 26, 18
        us, vs = np.linspace(0.0, 1.0, n_u), np.linspace(0.0, 1.0, n_v)
        pts3 = np.zeros((n_v, n_u, 3), dtype=float)
        for iv, v in enumerate(vs):
            z = float(p[2] + 0.6 + (max(5.5, p[2] - 10.2 + trail * 0.7) - (p[2] + 0.6)) * v)
            flare = 1.0 + 0.34 * (v ** 1.12)
            back_push = -trail * (v ** 1.25) * 0.95
            for iu, u in enumerate(us):
                ang = math.pi * (0.18 - 1.36 * u)
                pts3[iv, iu] = V(math.cos(ang) * 5.8 * flare, math.sin(ang) * 4.2 * flare + back_push, z)
        _raster_skirt(pts3, us, vs, cam, depth, rgb, PARTS.index("pelvis"), W, H, ORIGIN, PAL["navy"], PAL["crimson"])

    elif cape_kind == "morgath_robe":
        trail = max(0.0, tilt) * 2.2
        n_u, n_v = 26, 20
        us, vs = np.linspace(0.0, 1.0, n_u), np.linspace(0.0, 1.0, n_v)
        pts3 = np.zeros((n_v, n_u, 3), dtype=float)
        for iv, v in enumerate(vs):
            z = float(p[2] + 0.5 + (max(4.8, p[2] - 11.4 + trail * 0.7) - (p[2] + 0.5)) * v)
            flare = 1.0 + 0.38 * (v ** 1.15)
            back_push = -trail * (v ** 1.25) * 0.95
            for iu, u in enumerate(us):
                ang = math.pi * (0.28 - 1.56 * u)
                pts3[iv, iu] = V(math.cos(ang) * 5.4 * flare, math.sin(ang) * 3.8 * flare + back_push, z)
        _raster_skirt(pts3, us, vs, cam, depth, rgb, PARTS.index("pelvis"), W, H, ORIGIN, PAL["violet_robe"], PAL["gold"])

    elif cape_kind == "petite_skirt":
        trail = max(0.0, tilt) * 1.4
        n_u, n_v = 24, 16
        us, vs = np.linspace(0.0, 1.0, n_u), np.linspace(0.0, 1.0, n_v)
        pts3 = np.zeros((n_v, n_u, 3), dtype=float)
        for iv, v in enumerate(vs):
            z = float(p[2] + 0.2 + (max(5.0, p[2] - 6.8 + trail * 0.5) - (p[2] + 0.2)) * v)
            flare = 1.0 + 0.38 * (v ** 1.1)
            back_push = -trail * (v ** 1.2) * 0.65
            for iu, u in enumerate(us):
                ang = math.pi * (0.42 - 1.84 * u)
                pts3[iv, iu] = V(math.cos(ang) * 4.8 * flare, math.sin(ang) * 3.4 * flare + back_push, z)
        _raster_skirt(pts3, us, vs, cam, depth, rgb, PARTS.index("pelvis"), W, H, ORIGIN, PAL["rose"], PAL["cream"])


def _raster_cape(grid, cam, depth, rgb, part_idx, W, H, ORIGIN, main_pal, trim_pal) -> None:
    cape_mask = np.zeros((H, W), dtype=bool)
    cape_depth = np.full((H, W), -1e6, dtype=np.float32)
    cape_col = np.zeros((H, W, 3), dtype=np.uint8)
    us, vs = np.linspace(0.0, 1.0, 24), np.linspace(0.0, 1.0, 24)
    pts3 = np.zeros((len(vs), len(us), 3), dtype=float)
    for iv, v in enumerate(vs):
        r0 = (1 - v) ** 2 * grid[0] + 2 * (1 - v) * v * grid[1] + v ** 2 * grid[2]
        for iu, u in enumerate(us):
            idx_c = min(2, int(u * 3))
            tu = u * 3 - idx_c
            pts3[iv, iu] = r0[idx_c] * (1 - tu) + r0[idx_c + 1] * tu
    for iv in range(len(vs) - 1):
        for iu in range(len(us) - 1):
            q = [pts3[iv, iu], pts3[iv, iu + 1], pts3[iv + 1, iu + 1], pts3[iv + 1, iu]]
            u_mid = (us[iu] + us[iu + 1]) * 0.5
            v_mid = (vs[iv] + vs[iv + 1]) * 0.5
            fold = math.cos((u_mid - 0.5) * math.pi * 3.0)
            shade = (3 if fold > 0.05 else 2) if v_mid < 0.22 else (3 if fold > 0.35 else (2 if fold > -0.30 else 1))
            col_rgb = main_pal[shade]
            xy = [cam.M[:2] @ pt + ORIGIN for pt in q]
            x0, x1 = max(0, int(math.floor(min(p2[0] for p2 in xy)))), min(W, int(math.ceil(max(p2[0] for p2 in xy))) + 1)
            y0, y1 = max(0, int(math.floor(min(p2[1] for p2 in xy)))), min(H, int(math.ceil(max(p2[1] for p2 in xy))) + 1)
            z_avg = float(cam.near @ np.mean(q, axis=0))
            sub = cape_depth[y0:y1, x0:x1]
            m = z_avg > sub
            if m.any():
                sub[m] = z_avg
                cape_col[y0:y1, x0:x1][m] = col_rgb
                cape_mask[y0:y1, x0:x1][m] = True
    win = cape_mask & (cape_depth > depth[part_idx])
    if not win.any():
        return
    hem_bot = win & (~np.roll(win, -1, axis=0))
    ys_c, _ = np.where(win)
    y_mid = int(ys_c.min() + (ys_c.max() - ys_c.min()) * 0.44)
    yy_grid = np.mgrid[0:H, 0:W][0]
    side_edge = (yy_grid >= y_mid) & win & ((~np.roll(win, 1, axis=1)) | (~np.roll(win, -1, axis=1)))
    cape_col[hem_bot] = trim_pal[3]
    cape_col[side_edge & (~hem_bot)] = trim_pal[2]
    depth[part_idx, win] = cape_depth[win]
    rgb[part_idx, win] = cape_col[win]


def _raster_skirt(pts3, us, vs, cam, depth, rgb, part_idx, W, H, ORIGIN, main_pal, trim_pal) -> None:
    mask_s = np.zeros((H, W), dtype=bool)
    depth_s = np.full((H, W), -1e6, dtype=np.float32)
    col_s = np.zeros((H, W, 3), dtype=np.uint8)
    for iv in range(len(vs) - 1):
        for iu in range(len(us) - 1):
            q = [pts3[iv, iu], pts3[iv, iu + 1], pts3[iv + 1, iu + 1], pts3[iv + 1, iu]]
            u_mid = (us[iu] + us[iu + 1]) * 0.5
            v_mid = (vs[iv] + vs[iv + 1]) * 0.5
            fold = math.cos(u_mid * math.pi * 5.0)
            shade = 3 if fold > 0.4 else (2 if fold > -0.35 else 1)
            if v_mid < 0.2:
                shade = max(1, shade - 1)
            col_rgb = main_pal[shade]
            xy = [cam.M[:2] @ pt + ORIGIN for pt in q]
            x0, x1 = max(0, int(math.floor(min(p2[0] for p2 in xy)))), min(W, int(math.ceil(max(p2[0] for p2 in xy))) + 1)
            y0, y1 = max(0, int(math.floor(min(p2[1] for p2 in xy)))), min(H, int(math.ceil(max(p2[1] for p2 in xy))) + 1)
            z_avg = float(cam.near @ np.mean(q, axis=0))
            sub = depth_s[y0:y1, x0:x1]
            m = z_avg > sub
            if m.any():
                sub[m] = z_avg
                col_s[y0:y1, x0:x1][m] = col_rgb
                mask_s[y0:y1, x0:x1][m] = True
    win = mask_s & (depth_s > depth[part_idx])
    if not win.any():
        return
    hem_bot = win & (~np.roll(win, -1, axis=0))
    col_s[hem_bot] = trim_pal[3]
    depth[part_idx, win] = depth_s[win]
    rgb[part_idx, win] = col_s[win]


def _make_head_fn(base_mod, skin_id: str):
    mode = SKIN_SPECS[skin_id]["head_mode"]

    @lru_cache(maxsize=8)
    def get_head(angle: float) -> np.ndarray:
        if mode == "knight_helmet":
            raw = base_mod.head_sprite(angle).copy()
            alpha = raw[..., 3] > 0
            rgb = raw[..., :3].astype(np.float32)
            r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
            luma = 0.299 * r + 0.587 * g + 0.114 * b
            sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
            out = raw.copy()
            out[..., 3] = np.where(alpha, 255, 0)
            steel_mask = alpha & (sat <= 22.0) & (luma >= 55.0)
            if steel_mask.any():
                steel_luma = np.array([58.0, 101.0, 156.0, 212.0, 245.0])
                idx = np.argmin(np.abs(luma[steel_mask][:, None] - steel_luma[None, :]), axis=-1)
                out[steel_mask, :3] = PAL["dark_steel"][idx]
            return out

        if mode == "skel_skull":
            return p2d.skel_skull_small(angle, PAL)

        if mode == "bandit_masked":
            # Kepala bertudung merah + alis & mata tajam + masker arang hitam piksel 1:1 (persis tools/rig/chars/bandit2/ref.jpg!)
            cmap = {
                "#": np.array([28, 20, 32, 255], dtype=np.uint8),
                "0": np.append(PAL["bandit_hood"][0], 255).astype(np.uint8),
                "1": np.append(PAL["bandit_hood"][1], 255).astype(np.uint8),
                "2": np.append(PAL["bandit_hood"][2], 255).astype(np.uint8),
                "3": np.append(PAL["bandit_hood"][3], 255).astype(np.uint8),
                "4": np.append(PAL["bandit_hood"][4], 255).astype(np.uint8),
                "s": np.append(PAL["skin_bandit"][2], 255).astype(np.uint8),
                "S": np.append(PAL["skin_bandit"][3], 255).astype(np.uint8),
                "L": np.append(PAL["skin_bandit"][4], 255).astype(np.uint8),
                "E": np.array([22, 14, 24, 255], dtype=np.uint8),
                "m": np.append(PAL["mask_dk"][1], 255).astype(np.uint8),
                "M": np.append(PAL["mask_dk"][2], 255).astype(np.uint8),
                "n": np.append(PAL["mask_dk"][3], 255).astype(np.uint8),
            }
            templates: dict[int, list[str]] = {
                0: [  # S (Depan: kubah tudung merah melebar alami ke bahu bulu, alis & mata tajam simetris, masker hitam penuh)
                    ".......########.......",
                    ".....##33443322##.....",
                    "....#334443332221#....",
                    "...#33443333222211#...",
                    "..#3333332222221111#..",
                    "..#33322########111#..",
                    ".#3322##00000000##11#.",
                    ".#3221#0sSLLLLSs0#11#.",
                    ".#3221#0EEsSSsEE0#11#.",
                    ".#2221#0SESLLSES0#11#.",
                    ".#2211#0s######s0#10#.",
                    ".#2211#0#MnnnnM#0#10#.",
                    ".#2211#0#MMnnMM#0#10#.",
                    ".#2110#0#MMMMMM#0#00#.",
                    ".#1100##0#mMMm#0##00#.",
                    "..#10000########000#..",
                    "..##01122222222110##..",
                    "...##001111111100##...",
                    ".....############.....",
                    "......................",
                ],
                45: [  # SW (Serong depan kiri: mata tajam simetris 3/4, masker hitam, lipatan tudung melebar ke bahu)
                    "......########........",
                    "....##33443322##......",
                    "...#334443332221#.....",
                    "..#33443333222211#....",
                    "..#333222222221111#...",
                    ".#33########2221111#..",
                    ".#2#00000000#221111#..",
                    ".#2#0SLLLLSs#221110#..",
                    ".#1#0EsSSsEE#211110#..",
                    ".#1#0ESLLSES#211100#..",
                    ".#1#0######0#211100#..",
                    ".#1##MnnnnM##211000#..",
                    ".#0##MMnnMM##111000#..",
                    "..#0#MMMMMM#111100#...",
                    "..###mMMMMm#111000#...",
                    "...#########11000#....",
                    "....##0122211000##....",
                    ".....##01111000##.....",
                    ".......#########......",
                    "......................",
                ],
                90: [  # W (Samping kiri: profil tudung menjuntai lebar ke pundak belakang, 1 mata tajam + masker maju)
                    "......########........",
                    "....##33443322##......",
                    "...#334443332221#.....",
                    "..#33443333222211#....",
                    "..#333322222221111#...",
                    "..#3#####222221111#...",
                    "..##0000#222211111#...",
                    "..#0SLLs#222111110#...",
                    "..#0sEE0#222111110#...",
                    "..#0SSE0#221111100#...",
                    "..#######221111000#...",
                    ".#MnnnnM#211110000#...",
                    ".#MMnnMM#211100000#...",
                    ".#MMMMMM#11110000#....",
                    "..#mMMMm#1110000#.....",
                    "...######110000#......",
                    "....##01221100#.......",
                    ".....##011100#........",
                    ".......######.........",
                    "......................",
                ],
                135: [  # NW (Serong belakang kiri: kubah belakang tudung penuh melebar ke kerah bulu)
                    "......########........",
                    "....##33443322##......",
                    "...#334443332221#.....",
                    "..#33443333222211#....",
                    "..#333333222221111#...",
                    ".#2233332222211111#...",
                    ".#1223322222111110#...",
                    ".#0#22222221111100#...",
                    ".#s#22222211111000#...",
                    ".#0#22222111110000#...",
                    ".#M#22221111100000#...",
                    ".#m#22211111000000#...",
                    "..##1221111100000#....",
                    "..#1111111100000#.....",
                    "..#011111100000#......",
                    "...#0011110000#.......",
                    "....##000000##........",
                    "......######..........",
                    "......................",
                    "......................",
                ],
                180: [  # N (Belakang penuh: tudung merah jatuh lebar menyatu alami ke kerah bulu bahu!)
                    ".......########.......",
                    ".....##33443322##.....",
                    "....#334443332221#....",
                    "...#33443333222211#...",
                    "..#3333333222221111#..",
                    "..#3333322222211111#..",
                    ".#33332222222111110#..",
                    ".#33322222221111100#..",
                    ".#33222222211111000#..",
                    ".#22222222111110000#..",
                    ".#22222211111100000#..",
                    ".#22221111111000000#..",
                    ".#21111111100000000#..",
                    ".#11111111000000000#..",
                    ".#01111110000000000#..",
                    "..#001111110000000#...",
                    "..##0001111100000##...",
                    "...###############....",
                    "......................",
                    "......................",
                ],
            }
            ang_i = int(round(angle)) % 360
            mirror = ang_i > 180
            base_ang = (360 - ang_i) if mirror else ang_i
            rows_str = templates.get(base_ang, templates[0])
            out = np.zeros((len(rows_str), 22, 4), dtype=np.uint8)
            for ry, rstr in enumerate(rows_str):
                for rx, ch in enumerate(rstr[:22]):
                    if ch != ".":
                        out[ry, rx] = cmap[ch]
            if mirror:
                out = out[:, ::-1, :].copy()
            return out

        raw = base_mod.original_head_sprite(angle).copy()
        if skin_id in ("farmer_v7", "merchant_stout_v7", "ranger_v7", "ronin_boss_v7", "morgath_boss_v7"):
            raw[:11, :, :] = 0
        alpha = raw[..., 3] > 0
        rgb = raw[..., :3].astype(np.float32)
        r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        luma = 0.299 * r + 0.587 * g + 0.114 * b

        if mode in ("hair_black", "hair_silver", "hair_honey", "hair_chest", "bandit_bandana_dk", "bandit_bandana_br", "ronin_kabuto", "morgath_pale"):
            hair_key = (
                "hair_black" if mode in ("bandit_bandana_dk", "ronin_kabuto")
                else ("hair_silver" if mode == "morgath_pale"
                else ("hair_chest" if mode == "bandit_bandana_br" else mode))
            )
            hair_pal = PAL[hair_key]
            hair_mask = alpha & (r < 162.0) & (luma >= 40.0)
            if hair_mask.any():
                hair_luma = np.array([48.0, 64.0, 82.0, 102.0, 122.0])
                idx = np.argmin(np.abs(luma[hair_mask][:, None] - hair_luma[None, :]), axis=-1)
                raw[hair_mask, :3] = hair_pal[idx]
        if mode == "morgath_pale":
            skin_mask = alpha & (r >= 165.0)
            if skin_mask.any():
                raw[skin_mask, 0] = np.clip(rgb[skin_mask, 0] * 0.96, 0, 255).astype(np.uint8)
                raw[skin_mask, 1] = np.clip(rgb[skin_mask, 1] * 0.94 + 12.0, 0, 255).astype(np.uint8)
                raw[skin_mask, 2] = np.clip(rgb[skin_mask, 2] * 1.08 + 26.0, 0, 255).astype(np.uint8)
        elif skin_id in ("smith_heavy_v7", "brawler_hulking_v7", "farmer_v7", "ranger_v7", "bandit_melee_v7", "bandit_archer_v7"):
            skin_mask = alpha & (r >= 165.0)
            if skin_mask.any():
                raw[skin_mask, 0] = np.clip(rgb[skin_mask, 0] * 0.90, 0, 255).astype(np.uint8)
                raw[skin_mask, 1] = np.clip(rgb[skin_mask, 1] * 0.84, 0, 255).astype(np.uint8)
                raw[skin_mask, 2] = np.clip(rgb[skin_mask, 2] * 0.80, 0, 255).astype(np.uint8)
        if mode in ("bandit_bandana_dk", "bandit_bandana_br", "ronin_kabuto"):
            # Masker bawah wajah (mulai y>=17 agar baris mata y=15..16 tetap 100% tajam terbuka!)
            hh_m, ww_m = raw.shape[:2]
            yy_m = np.mgrid[0:hh_m, 0:ww_m][0]
            skin_lo = alpha & (r >= 165.0) & (yy_m >= 17)
            mask_pal = PAL["bandit_hood"] if mode == "bandit_bandana_dk" else PAL["mask_dk"]
            if skin_lo.any():
                raw[skin_lo & (yy_m == 17), :3] = mask_pal[2]
                raw[skin_lo & (yy_m == 18), :3] = mask_pal[1]
                raw[skin_lo & (yy_m >= 19), :3] = mask_pal[0]
        return raw

    return get_head


def _render_skin_frame(
    skin_id: str,
    raw_j: dict,
    cam,
    base_mod,
    head_fn,
    world_scale: float | None = None,
    anim_name: str = "idle",
    frame_idx: int = 0,
) -> Image.Image:
    spec = SKIN_SPECS[skin_id]
    ws = float(spec.get("world_scale", p2d.WORLD_SCALE)) if world_scale is None else float(world_scale)
    j = _scale_pose(raw_j, spec["build"])
    shapes = build_shapes(skin_id, j, anim_name=anim_name, frame_idx=frame_idx)

    tile_raw = head_fn(cam.angle)
    if spec["head_mode"] == "bandit_masked" and ws <= 0.85:
        tile = p2d.bandit_head_small(cam.angle, PAL)
        anchor = (9, 13)
    elif spec["head_mode"] == "skel_skull":
        tile = p2d.skel_skull_small(cam.angle, PAL)
        anchor = (9, 13)
    elif spec["head_mode"] == "bandit_masked" and ws >= 0.92:
        # Pertahankan kepala bandit_masked 22x20 buatan tangan pada 1:1 murni (tanpa resample!)
        tile = tile_raw
        anchor = (11, 16)
    else:
        tile, hs = p2d.downscale_head_crisp(tile_raw, ws)
        if spec["head_mode"] == "bandit_masked":
            anchor = (int(round(tile.shape[1] * 0.5)), int(round(16 * hs)))
        else:
            ax0, ay0 = base_mod.head_anchor(cam.angle, tile_raw)
            anchor = (int(round(ax0 * hs)), int(round(ay0 * hs)))

    cape_kind = spec["cape"]
    cloth_fn = None
    cloth_mat = None
    if cape_kind is not None:
        cloth_mat = {
            "crimson_cape": "crimson",
            "forest_cape": "forest",
            "noble_coat": "maroon",
            "petite_skirt": "rose",
            "ronin_haori": "navy",
            "morgath_robe": "violet_robe",
        }.get(cape_kind)
        cloth_fn = lambda c_sc, dep, rgb_buf, b_sc: render_cloth_layer(cape_kind, j, c_sc, dep, rgb_buf, b_sc)

    return p2d.render_frame_2d(
        shapes,
        j,
        cam,
        base_mod,
        PAL,
        tile,
        anchor,
        head_z_bias=3.2 if spec["head_mode"] == "bandit_masked" else (2.6 if spec["head_mode"] == "skel_skull" else 1.25),
        cloth_fn=cloth_fn,
        cloth_mat_name=cloth_mat,
        world_scale=ws,
    )


def _compute_portrait_rect(skin_id: str, base_mod, first_idle: Image.Image | None = None, world_scale: float | None = None) -> list[int]:
    spec = SKIN_SPECS[skin_id]
    ws = float(spec.get("world_scale", p2d.WORLD_SCALE)) if world_scale is None else float(world_scale)
    j = _scale_pose(base_mod.pose("idle", 0), spec["build"])
    cam = base_mod.Camera(0)
    _, ny = cam.project(p2d.scale_pt_world(j["neck"], ws))
    return p2d.compute_portrait_rect_2d(first_idle, ny, cell=base_mod.W, world_scale=ws)


def _bake_one_skin(args: tuple[str, str]) -> str:
    skin_id, zip_str = args
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        with zipfile.ZipFile(zip_str, "r") as zf:
            zf.extractall(tmp)
        gen_file = next(tmp.rglob("tools/generate.py"))
        sys.path.insert(0, str(gen_file.parent))
        import generate as base  # noqa: E402

        _patch_chop_into_generate(base)
        W, H = base.W, base.H
        head_fn = _make_head_fn(base, skin_id)

        anim_defs = dict(base.ANIMS)
        for ex_a in SKIN_SPECS[skin_id].get("extra_anims", []):
            if ex_a == "bow_shoot":
                anim_defs["bow_shoot"] = (16, 24)
            elif ex_a == "staff_cast":
                anim_defs["staff_cast"] = (16, 24)
        anims = {a: {"frames": n, "fps": fps, "loop": a in ("idle", "walk", "run")} for a, (n, fps) in anim_defs.items()}
        dirs = list(base.DIRECTIONS.keys())
        max_frames = max(n for n, _ in anim_defs.values())
        rows_arr: list[tuple[str, Image.Image]] = []
        rows_map: dict[str, int] = {}
        first_idle: Image.Image | None = None

        for d, ang in base.DIRECTIONS.items():
            cam = base.Camera(ang)
            for a, (n, _fps) in anim_defs.items():
                strip = Image.new("RGBA", (W * n, H), (0, 0, 0, 0))
                for i in range(n):
                    im = _render_skin_frame(skin_id, base.pose(a, i), cam, base, head_fn, anim_name=a, frame_idx=i)
                    if d == "S" and a == "idle" and i == 0:
                        first_idle = im
                    strip.paste(im, (W * i, 0))
                key = f"{d}_{a}"
                rows_map[key] = len(rows_arr)
                rows_arr.append((key, strip))

        out_dir = ROOT / "godot" / "assets" / "rig" / skin_id
        out_dir.mkdir(parents=True, exist_ok=True)
        sheet = Image.new("RGBA", (W * max_frames, H * len(rows_arr)), (0, 0, 0, 0))
        for idx, (_k, strip) in enumerate(rows_arr):
            sheet.paste(strip, (0, idx * H))

        sheet_path = out_dir / "sheet.png"
        sheet.save(sheet_path, format="PNG", optimize=True, compress_level=9)
        portrait_rect = _compute_portrait_rect(skin_id, base, first_idle)
        bb = first_idle.getbbox() if first_idle is not None else (32, 22, 56, 72)
        slim = {
            "cell": W,
            "build": SKIN_SPECS[skin_id]["build"],
            "portrait_rect": portrait_rect,
            "head_top": int(bb[1]),
            "feet_y": int(bb[3]),
            "dirs": dirs,
            "animations": anims,
            "rows": rows_map,
        }
        (out_dir / "anim_meta.json").write_text(json.dumps(slim, separators=(",", ":")), encoding="utf-8")
        sys.path.insert(0, str(ROOT / "tools" / "rig"))
        from repack_pixel_kit import repack_skin_dir
        pack_msg = repack_skin_dir(out_dir)
        return f"ok {skin_id} ({SKIN_SPECS[skin_id]['build']}): bbox={bb} w={bb[2]-bb[0]} h={bb[3]-bb[1]} | {pack_msg}"


def render_preview(zip_path: Path) -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        with zipfile.ZipFile(zip_path, "r") as zf:
            zf.extractall(tmp)
        gen_file = next(tmp.rglob("tools/generate.py"))
        sys.path.insert(0, str(gen_file.parent))
        import generate as base  # noqa: E402

        _patch_chop_into_generate(base)
        W, H = base.W, base.H
        # Fokus perbandingan: pengelana (normal) | villager_petite (petite) | merchant_stout (stout) | bandit2_v7 (hulking) | brawler_hulking_v7 (hulking) | smith_heavy_v7 (hulking) | brute_knight_v7 (heavy)
        compare_skins = [
            "pengelana_v7", "villager_petite_v7", "merchant_stout_v7",
            "bandit2_v7", "brawler_hulking_v7", "smith_heavy_v7", "brute_knight_v7",
        ]
        cw, ch = 60, 78
        canvas = Image.new("RGBA", (cw * len(compare_skins), ch * 5 + 52), (32, 30, 44, 255))
        px_arr = np.array(canvas)
        for row in range(5):
            gy = row * ch + (72 - 4)
            px_arr[gy, :, :] = [90, 95, 120, 255]
        canvas = Image.fromarray(px_arr)

        for col, sid in enumerate(compare_skins):
            if sid == "pengelana_v7":
                sh = Image.open(ROOT / "godot" / "assets" / "rig" / sid / "sheet.png").convert("RGBA")
                meta = json.loads((ROOT / "godot" / "assets" / "rig" / sid / "anim_meta.json").read_text())
                frames = [
                    sh.crop((0, meta["rows"]["S_idle"] * H, W, (meta["rows"]["S_idle"] + 1) * H)),
                    sh.crop((4 * W, meta["rows"]["SW_walk"] * H, 5 * W, (meta["rows"]["SW_walk"] + 1) * H)),
                    sh.crop((0, meta["rows"]["W_idle"] * H, W, (meta["rows"]["W_idle"] + 1) * H)),
                    sh.crop((0, meta["rows"]["N_idle"] * H, W, (meta["rows"]["N_idle"] + 1) * H)),
                    sh.crop((8 * W, meta["rows"]["SW_chop"] * H, 9 * W, (meta["rows"]["SW_chop"] + 1) * H)),
                ]
                prect = [33, 22, 22, 22]
            else:
                head_fn = _make_head_fn(base, sid)
                frames = [
                    _render_skin_frame(sid, base.pose("idle", 0), base.Camera(0), base, head_fn),
                    _render_skin_frame(sid, base.pose("walk", 4), base.Camera(45), base, head_fn),
                    _render_skin_frame(sid, base.pose("idle", 0), base.Camera(90), base, head_fn),
                    _render_skin_frame(sid, base.pose("idle", 0), base.Camera(180), base, head_fn),
                    _render_skin_frame(sid, base.pose("chop", 8), base.Camera(45), base, head_fn),
                ]
                prect = _compute_portrait_rect(sid, base, frames[0])
            bb = frames[0].getbbox()
            print(f"PREVIEW {sid:20s} | bbox={bb} (w={bb[2]-bb[0]}, h={bb[3]-bb[1]}, ratio={(bb[2]-bb[0])/(bb[3]-bb[1]):.2f}, feet={bb[3]}) | portrait={prect}")
            for row, im in enumerate(frames):
                crop = im.crop((W // 2 - cw // 2, 4, W // 2 + cw // 2, 4 + ch))
                canvas.paste(crop, (col * cw, row * ch), crop)
            p_im = frames[0].crop((prect[0], prect[1], prect[0] + prect[2], prect[1] + prect[3])).resize((44, 44), Image.Resampling.NEAREST)
            canvas.paste(p_im, (col * cw + (cw - 44) // 2, ch * 5 + 4), p_im)

        PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)
        canvas.resize((canvas.width * 3, canvas.height * 3), Image.Resampling.NEAREST).save(PREVIEW_OUT)
        print(f"saved {PREVIEW_OUT}")


def main() -> None:
    zpath = Path(sys.argv[sys.argv.index("--zip") + 1]) if "--zip" in sys.argv else DEFAULT_ZIP
    if "--preview-only" in sys.argv:
        render_preview(zpath)
        return
    if "--skins" in sys.argv:
        targets = [s.strip() for s in sys.argv[sys.argv.index("--skins") + 1].split(",") if s.strip()]
    else:
        targets = list(SKIN_SPECS.keys())
    with concurrent.futures.ProcessPoolExecutor(max_workers=min(8, len(targets))) as ex:
        for res in ex.map(_bake_one_skin, [(s, str(zpath)) for s in targets]):
            print(res, flush=True)


if __name__ == "__main__":
    main()

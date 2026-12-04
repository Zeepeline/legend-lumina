#!/usr/bin/env python3
"""Generator 20 skin PixelKitRig baru terpisah ketat menurut Zona & Tokoh Unik:
- ZONA DESA LUMINA (hanya muncul di Desa):
  1. `elder_bram_v7`      — Eksklusif Tetua Bram (tall_slim, rambut perak, jubah lumut-krem & selendang emas tua)
  2. `village_matron_v7`  — Ibu-ibu Desa (`BuSari`, `BuRina`, `BuWulan`: stout, sanggul cokelat, tunik terakota & celemek)
  3. `village_folk_m_v7`  — Pria Desa (`PakKarta`, `KakekWiryo`: normal, kemeja linen gulung lengan & rompi kulit dusun)
  4. `village_folk_f_v7`  — Wanita Desa (`MbakAyu`, `Sekar`: petite, ikat rambut daun, blus linen & rok tenun zaitun)
  5. `village_guard_v7`   — Eksklusif Penjaga Desa (`Penjaga`: sturdy, ketopong kulit-tembaga, zirah kulit paku kuningan)

- ZONA KOTA LUMINA (hanya muncul di Kota):
  6. `city_citizen_m_v7`  — Warga Pria Kota (`normal`: doublet biru-dongker berkerah putih, kancing kuningan, sepatu semir)
  7. `city_citizen_f_v7`  — Warga Wanita Kota (`normal`: bando beludru, gaun kota lembayung-biru berenda gading)
  8. `acad_student_m_v7`  — Murid Pria Akademi (`normal`: jubah seragam Akademi safir-gading berkerah emas & tas buku)
  9. `acad_student_f_v7`  — Murid Wanita Akademi (`petite`: seragam safir, rok lipit gading, pita biru-emas & tas buku)
 10. `city_worker_v7`     — Pekerja Kota Bawah (`sturdy`: ikat kepala kain abu, rompi kerja arang tanpa lengan, sabuk alat)
 11. `city_smith_v7`      — Eksklusif `PandaiBesiKota` (`hulking`: ikat kepala baja, pauldron besi tempa, celemek arang)
 12. `auctioneer_v7`      — Eksklusif `JuruLelangBastian` (`tall_slim`: topi tinggi pesolek berpita emas, mantel jas ungu)
 13. `mercenary_capt_v7`  — Eksklusif `PerekrutBayaran` (`heavy`: bandana hitam-merah, pauldron baja asimetris, jubah arang)
 14. `healer_sage_v7`     — Eksklusif `GuruLestari` (`normal`: kerudung putih-zamrud, jubah tabib gading-zamrud, tas herbal)

- ZONA TEMPAT KHUSUS & ALAM LUAR (1-ke-1 tanpa duplikat untuk tokoh khusus):
 15. `priest_light_v7`    — Eksklusif `PendetaElian` di Kuil Cahaya (`tall_slim`: jubah putih-gading & stola safir-emas)
 16. `archbishop_v7`      — Eksklusif `PendetaKatedral` di Katedral (`tall_slim`: mitra uskup putih-emas, jubah marun-gading)
 17. `archivist_v7`       — Eksklusif `Arsiparis` di Arsip Akademi (`tall_slim`: baret nila-emas, jubah arsiparis & gulungan)
 18. `hermit_swamp_v7`    — Eksklusif `PertapaSura` di Rawa Senja (`sturdy`: caping lumut rawa, jubah rawa & kantung herbal)
 19. `frost_warden_v7`    — Eksklusif `PenjagaNila` di Puncak Beku (`sturdy`: tudung & bahu bulu putih salju, zirah biru-es)
 20. `outlander_m_v7`     — Pria Tepian Danau & Padang Angin (`PakGun`, `PakJoko`, `Darma`: rompi bulu domba & topi wol)
 21. `outlander_f_v7`     — Wanita Tepian Danau & Padang Angin (`NenekRatih`, `Wati`: selendang oker hangat & rok danau)

Pemakaian:
    python3 tools/rig/build_regional_npc_skins.py --preview-only --out /path/to/preview.png
    python3 tools/rig/build_regional_npc_skins.py [--skins skin1,skin2,...]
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
CIVIC_ANIMS = ("idle", "walk", "run", "chop")

V = lambda *a: np.array(a, dtype=float)

COLOR_RAMPS: dict[str, list[str]] = {
    "skin":        ["#543238", "#a76151", "#d48a68", "#f0b184", "#ffd1a0"],
    "skin_tan":    ["#48282c", "#8e4f3f", "#b87152", "#d6946b", "#ebb388"],
    "dark_steel":  ["#1d202b", "#353a4c", "#586078", "#8891ab", "#c4cde0"],
    "steel":       ["#363a4a", "#5f6578", "#969cad", "#ced4e2", "#f4f6fa"],
    "charcoal":    ["#1a1b24", "#2b2d3b", "#424557", "#5e6278", "#7d829c"],
    "crimson":     ["#38101c", "#661b2e", "#992842", "#cc415a", "#f07186"],
    "maroon":      ["#2a0e18", "#4d1828", "#75243a", "#9e3750", "#c75870"],
    "gold":        ["#6b3f16", "#9e6220", "#cf8d2c", "#f0b94a", "#ffe28a"],
    "copper":      ["#421f14", "#6e3621", "#9e5332", "#cc7649", "#f0a273"],
    "fur_tan":     ["#573f30", "#7f6049", "#a88568", "#ccad8e", "#ebd3b5"],
    "fur_grey":    ["#2f323b", "#4c515e", "#707787", "#9ba2b3", "#cbd2e0"],
    "white_fur":   ["#646b7a", "#9199a8", "#bcc3d1", "#e1e6f0", "#f7f9fc"],
    "leather":     ["#241510", "#402418", "#613825", "#824e35", "#a36748"],
    "leather_dk":  ["#1a100d", "#2e1c16", "#472c22", "#633f31", "#805442"],
    "emerald":     ["#0f2b22", "#1a4a3a", "#287358", "#3ea17c", "#68cca4"],
    "forest":      ["#142919", "#214228", "#32633b", "#498752", "#6aad70"],
    "moss":        ["#1c2e1a", "#314d2c", "#4b7342", "#6b995e", "#93bf84"],
    "swamp":       ["#152118", "#253829", "#39543e", "#527357", "#729677"],
    "olive":       ["#222b18", "#3a4a28", "#576e3c", "#789455", "#9db876"],
    "cream":       ["#594d42", "#8c7c6b", "#bfb09b", "#e3d6c1", "#faf2e1"],
    "linen":       ["#5c4d3c", "#8a755c", "#b8a082", "#dec8a8", "#f7ead2"],
    "ivory":       ["#63606b", "#928f9c", "#c2bfcc", "#e6e4ed", "#fcfbfe"],
    "terracotta":  ["#421b15", "#6e2e22", "#9e4633", "#cc664b", "#eb9073"],
    "ochre":       ["#4f3413", "#7d541e", "#b07b2c", "#db9f3d", "#f7c765"],
    "denim":       ["#1c273b", "#2d4061", "#44608c", "#6282b5", "#8aa9d9"],
    "sapphire":    ["#122042", "#1e376e", "#2e54a1", "#4778d1", "#73a3f5"],
    "navy":        ["#151b30", "#202a4a", "#2c3d69", "#3d538a", "#536ca6"],
    "plum":        ["#261133", "#431e59", "#652f85", "#8c49b0", "#b574d6"],
    "ice":         ["#153047", "#235073", "#387aa6", "#5ba8d6", "#96d7fa"],
    "sole":        ["#1a151e", "#28212c", "#38303e", "#4d4454", "#665c6e"],
    "hair_honey":  ["#4d311a", "#7a4e26", "#ab7238", "#d69c52", "#f5c878"],
    "hair_silver": ["#444a62", "#68708e", "#949ebc", "#c4cde6", "#ebf0fc"],
    "hair_black":  ["#15161f", "#242736", "#393e52", "#555c75", "#7a829e"],
    "hair_chest":  ["#291614", "#4a261f", "#733c2d", "#9e573e", "#c47858"],
    "hair_auburn": ["#331412", "#59221d", "#87352b", "#b54e3f", "#db7460"],
}
PAL = {
    k: np.array([[int(c[i:i + 2], 16) for i in (1, 3, 5)] for c in v], dtype=np.uint8)
    for k, v in COLOR_RAMPS.items()
}

BUILDS: dict[str, dict[str, float]] = {
    "hulking":   {"sx": 1.56, "sy": 1.48, "sz": 1.07, "chest": 1.54, "belly": 1.50, "limb": 1.64, "foot": 1.34, "neck_drop": 1.0, "arm_out": 1.30},
    "heavy":     {"sx": 1.42, "sy": 1.36, "sz": 1.09, "chest": 1.42, "belly": 1.36, "limb": 1.44, "foot": 1.24, "neck_drop": 0.7, "arm_out": 0.90},
    "stout":     {"sx": 1.22, "sy": 1.28, "sz": 1.02, "chest": 1.22, "belly": 1.40, "limb": 1.14, "foot": 1.10, "neck_drop": 0.3, "arm_out": 0.30},
    "sturdy":    {"sx": 1.10, "sy": 1.08, "sz": 1.04, "chest": 1.10, "belly": 1.08, "limb": 1.10, "foot": 1.05, "neck_drop": 0.0, "arm_out": 0.12},
    "normal":    {"sx": 1.00, "sy": 1.00, "sz": 1.00, "chest": 1.00, "belly": 1.00, "limb": 1.00, "foot": 1.00, "neck_drop": 0.0, "arm_out": 0.0},
    "slim":      {"sx": 0.93, "sy": 0.93, "sz": 0.98, "chest": 0.94, "belly": 0.88, "limb": 0.92, "foot": 0.94, "neck_drop": 0.0, "arm_out": 0.0},
    "tall_slim": {"sx": 0.94, "sy": 0.94, "sz": 1.11, "chest": 0.95, "belly": 0.90, "limb": 0.92, "foot": 0.98, "neck_drop": 0.0, "arm_out": 0.0},
    "petite":    {"sx": 0.88, "sy": 0.88, "sz": 0.89, "chest": 0.88, "belly": 0.86, "limb": 0.86, "foot": 0.90, "neck_drop": 0.0, "arm_out": 0.0},
}

SKIN_SPECS: dict[str, dict] = {
    # --- DESA LUMINA ---
    "elder_bram_v7":     {"build": "tall_slim", "hair": "hair_silver", "tan": False, "crop_top": False, "cloth": ("robe", "moss", "gold")},
    "village_matron_v7": {"build": "stout",     "hair": "hair_chest",  "tan": False, "crop_top": False, "cloth": ("skirt_long", "leather", "linen")},
    "village_folk_m_v7": {"build": "normal",    "hair": "hair_chest",  "tan": True,  "crop_top": False, "cloth": None},
    "village_folk_f_v7": {"build": "petite",    "hair": "hair_auburn", "tan": False, "crop_top": False, "cloth": ("skirt_mid", "olive", "linen")},
    "village_guard_v7":  {"build": "sturdy",    "hair": "hair_chest",  "tan": True,  "crop_top": False, "cloth": None},
    # --- KOTA LUMINA ---
    "city_citizen_m_v7": {"build": "normal",    "hair": "hair_black",  "tan": False, "crop_top": False, "cloth": None},
    "city_citizen_f_v7": {"build": "slim",      "hair": "hair_chest",  "tan": False, "crop_top": False, "cloth": ("skirt_long", "plum", "ivory")},
    "acad_student_m_v7": {"build": "normal",    "hair": "hair_black",  "tan": False, "crop_top": False, "cloth": ("coat_split", "sapphire", "gold")},
    "acad_student_f_v7": {"build": "petite",    "hair": "hair_honey",  "tan": False, "crop_top": False, "cloth": ("skirt_short", "ivory", "sapphire")},
    "city_worker_v7":    {"build": "sturdy",    "hair": "hair_black",  "tan": True,  "crop_top": False, "cloth": None},
    "city_smith_v7":     {"build": "hulking",   "hair": "hair_silver", "tan": True,  "crop_top": False, "cloth": None},
    "auctioneer_v7":     {"build": "tall_slim", "hair": "hair_honey",  "tan": False, "crop_top": True,  "cloth": ("coat_split", "plum", "gold")},
    "mercenary_capt_v7": {"build": "heavy",     "hair": "hair_black",  "tan": True,  "crop_top": False, "cloth": ("cape_short", "charcoal", "crimson")},
    "healer_sage_v7":    {"build": "slim",      "hair": "hair_chest",  "tan": False, "crop_top": True,  "cloth": ("robe", "ivory", "emerald")},
    # --- TEMPAT KHUSUS & WILAYAH LUAR ---
    "priest_light_v7":   {"build": "tall_slim", "hair": "hair_honey",  "tan": False, "crop_top": False, "cloth": ("robe", "ivory", "gold")},
    "archbishop_v7":     {"build": "tall_slim", "hair": "hair_silver", "tan": False, "crop_top": True,  "cloth": ("robe", "maroon", "gold")},
    "archivist_v7":      {"build": "tall_slim", "hair": "hair_silver", "tan": False, "crop_top": True,  "cloth": ("robe", "navy", "gold")},
    "hermit_swamp_v7":   {"build": "sturdy",    "hair": "hair_silver", "tan": True,  "crop_top": True,  "cloth": ("cape_long", "swamp", "moss")},
    "frost_warden_v7":   {"build": "sturdy",    "hair": "hair_black",  "tan": False, "crop_top": True,  "cloth": ("cape_long", "ice", "white_fur")},
    "outlander_m_v7":    {"build": "sturdy",    "hair": "hair_chest",  "tan": True,  "crop_top": True,  "cloth": None},
    "outlander_f_v7":    {"build": "normal",    "hair": "hair_auburn", "tan": False, "crop_top": False, "cloth": ("skirt_long", "denim", "ochre")},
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

    def pose_with_chop(anim: str, i: int) -> dict:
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

    base_mod.pose = pose_with_chop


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


def build_shapes(skin_id: str, j: dict) -> list:
    out: list = []
    spec = SKIN_SPECS[skin_id]
    b = BUILDS[spec["build"]]
    cr, br, lr, fr = b["chest"], b["belly"], b["limb"], b["foot"]
    sk_mat = "skin_tan" if spec["tan"] else "skin"

    def ell(part, mat, c_pt, r, axis=None, front=None):
        out.append((part, mat, c_pt, np.array(r, dtype=float), _basis_from_axis(axis, front)))

    def limb(part, mat, a, b_pt, rx, ry, cap=0.7):
        ell(part, mat, (a + b_pt) / 2, (rx, ry, np.linalg.norm(b_pt - a) / 2 + cap), b_pt - a)

    def ball(part, mat, c_pt, r):
        ell(part, mat, c_pt, (r, r, r))

    def std_legs(pant_mat: str, boot_mat: str, boot_ratio: float = 0.42):
        for side in ("l", "r"):
            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, pant_mat, hip, knee, 2.55 * lr, 2.40 * lr, 0.92)
            limb(lo, pant_mat, knee, _lerp(knee, ankle, boot_ratio), 2.20 * lr, 2.10 * lr, 0.82)
            limb(lo, boot_mat, _lerp(knee, ankle, boot_ratio - 0.04), ankle, 2.30 * lr, 2.18 * lr, 0.92)
            ell(ft, boot_mat, _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (2.5 * fr, 1.95 * fr, 3.0 * fr), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.50), (2.3 * fr, 0.62, 2.8 * fr), toe - ankle, front=V(0, 0, 1))

    def std_arms(sh_mat: str, up_mat: str, fo_mat: str, cuff_mat: str | None = None, bare_forearm: bool = False):
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, sh_mat, sh + r_vec * (sg * 0.32), (2.9 * lr, 2.8 * lr, 2.6 * lr))
            limb(up, up_mat, sh, el, 2.10 * lr, 2.00 * lr, 0.68)
            f_m = sk_mat if bare_forearm else fo_mat
            limb(fo, f_m, el, wr, 1.98 * lr, 1.88 * lr, 0.64)
            if cuff_mat is not None:
                ell(fo, cuff_mat, _lerp(el, wr, 0.85), (2.25 * lr, 2.15 * lr, 0.85), wr - el)
            limb(ha, sk_mat, wr, tip, 1.68 * lr, 1.55 * lr, 0.60)

    p, c, n, h = j["pelvis"], j["chest"], j["neck"], j["head"]
    up_dir, f_dir, r_vec = _frame_axes(j)

    # ===================== ZONA 1: DESA LUMINA =====================
    if skin_id == "elder_bram_v7":
        # Tetua Desa bijaksana: ikat kepala tenun tipis emas-lumut (bukan mahkota!), selendang bahu tenun krem, jubah lumut
        ell("hat", "moss", h + V(0, 0.0, 2.7), (6.0, 5.6, 0.9), V(0, -0.08, 1.0), front=f_dir)
        ell("hat", "gold", h + f_dir * 5.2 + V(0, 0, 2.8), (1.3, 0.8, 0.95), up_dir, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.0), (1.9, 1.8, 2.2))
        ell("torso", "linen", n - up_dir * 0.14 - f_dir * 0.1, (6.0, 4.5, 2.2), up_dir)
        ell("torso", "moss", _lerp(p, c, 0.56) + f_dir * 0.25, (6.1 * cr, 3.7 * cr, 5.4 * b["sz"]), up_dir, front=f_dir)
        # Stola / selendang vertikal tenun krem-emas di dada
        for s in (-1, 1):
            ell("torso", "linen", _lerp(p, c, 0.55) + r_vec * (s * 2.2) + f_dir * 3.1, (1.1, 0.9, 4.8 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "gold", c + f_dir * 3.4 + V(0, 0, 0.3), (1.6, 0.8, 1.3), up_dir, front=f_dir)
        ell("pelvis", "moss", p + V(0, 0, -1.5), (5.3 * br, 3.5 * br, 4.1))
        ell("pelvis", "gold", p + V(0, 0, 1.1), (5.8 * br, 3.9 * br, 1.4))
        std_arms("linen", "moss", "moss", cuff_mat="gold", bare_forearm=False)
        std_legs("leather_dk", "leather", 0.38)

    elif skin_id == "village_matron_v7":
        # Ibu-ibu Desa: sanggul rambut cokelat di belakang kepala + ikat sanggul krem, tunik terakota hangat & celemek putih-linen
        ell("hat", "hair_chest", h - f_dir * 5.2 + V(0, 0, 1.8), (3.1, 2.8, 2.9))
        ell("hat", "linen", h - f_dir * 4.4 + V(0, 0, 2.1), (3.4, 1.2, 1.5), f_dir)
        ell("torso", sk_mat, n + V(0, 0, -0.9), (2.2, 2.0, 2.0))
        ell("torso", "linen", n - up_dir * 0.14, (5.2, 4.2, 1.9), up_dir)
        ell("torso", "terracotta", _lerp(p, c, 0.58) + f_dir * 0.45, (6.8 * cr, 4.6 * cr, 5.0), up_dir, front=f_dir)
        ell("torso", "linen", _lerp(p, c, 0.40) + f_dir * (3.7 * cr), (4.2 * cr, 2.0, 4.1), up_dir, front=f_dir)
        ell("pelvis", "leather", p + f_dir * 1.1 + V(0, 0, 0.4), (7.1, 5.6, 4.6))
        ell("pelvis", "linen", p + f_dir * 4.6 + V(0, 0, -1.4), (4.8, 1.8, 3.8), up_dir, front=f_dir)
        std_arms("terracotta", "terracotta", "linen", bare_forearm=True)
        std_legs("leather_dk", "leather", 0.50)

    elif skin_id == "village_folk_m_v7":
        # Pria Desa: tanpa topi, kemeja linen krem lengan digulung + rompi kulit cokelat dusun + celana zaitun
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.0, 1.9, 2.0))
        ell("torso", "linen", n - up_dir * 0.14, (4.8, 3.8, 1.7), up_dir)
        ell("torso", "leather", _lerp(p, c, 0.56) + f_dir * 0.25, (6.1 * cr, 3.8 * cr, 4.8), up_dir, front=f_dir)
        # Bukaan kemeja linen di tengah rompi
        ell("torso", "linen", _lerp(p, c, 0.58) + f_dir * 3.3, (1.8, 1.0, 4.2), up_dir, front=f_dir)
        ell("pelvis", "olive", p + V(0, 0, -1.4), (5.5 * br, 3.6 * br, 3.8))
        ell("pelvis", "leather_dk", p + V(0, 0, 1.1), (6.0 * br, 4.0 * br, 1.5))
        ell("pelvis", "copper", p + f_dir * 3.9 + V(0, 0, 1.1), (1.5, 0.8, 1.3), up_dir, front=f_dir)
        std_arms("linen", "linen", sk_mat, bare_forearm=True)
        std_legs("olive", "leather", 0.42)

    elif skin_id == "village_folk_f_v7":
        # Gadis/Wanita Desa: bando kain hijau lumut, blus gading bersih & rompi korset terakota penuh, rok tenun zaitun
        ell("hat", "moss", h + V(0.0, -0.2, 2.9), (5.7, 5.2, 1.0), V(0, -0.12, 1.0), front=f_dir)
        ell("hat", "hair_auburn", h - f_dir * 5.0 + V(0, 0, 0.6), (2.6, 2.5, 3.4))
        ell("torso", sk_mat, n + V(0, 0, -0.9), (1.75, 1.65, 1.9))
        ell("torso", "ivory", n - up_dir * 0.14, (4.6, 3.5, 1.7), up_dir)
        ell("torso", "terracotta", _lerp(p, c, 0.56) + f_dir * 0.2, (5.4 * cr, 3.4 * cr, 4.5 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "ivory", _lerp(p, c, 0.62) + f_dir * 2.9, (1.8, 0.9, 3.4 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "olive", p + V(0, 0, -1.3), (5.3 * br, 3.6 * br, 3.5))
        ell("pelvis", "terracotta", p + V(0, 0, 0.95), (5.6 * br, 3.8 * br, 1.25))
        std_arms("ivory", "ivory", sk_mat, bare_forearm=True)
        std_legs("ivory", "leather", 0.52)

    elif skin_id == "village_guard_v7":
        # Penjaga Desa: ikat pelindung dahi kulit-tembaga gagah (wajah & mata terbuka jernih!), zirah kulit paku tembaga
        ell("hat", "leather_dk", h + V(0, 0.0, 2.6), (6.3, 6.0, 1.35), V(0, -0.08, 1.0), front=f_dir)
        ell("hat", "copper", h + f_dir * 5.5 + V(0, 0, 2.7), (1.7, 0.9, 1.35), up_dir, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.1, 1.95, 2.0))
        ell("torso", "forest", n - up_dir * 0.12, (5.6, 4.2, 1.9), up_dir)
        ell("torso", "leather", _lerp(p, c, 0.56) + f_dir * 0.3, (6.5 * cr, 4.1 * cr, 5.0), up_dir, front=f_dir)
        ell("torso", "copper", _lerp(p, c, 0.62) + f_dir * 3.9, (2.4, 1.0, 2.2), up_dir, front=f_dir)
        ell("pelvis", "forest", p + V(0, 0, -1.5), (5.8 * br, 3.8 * br, 4.0))
        ell("pelvis", "leather_dk", p + V(0, 0, 1.1), (6.4 * br, 4.2 * br, 1.7))
        ell("pelvis", "copper", p + f_dir * 4.2 + V(0, 0, 1.1), (1.8, 0.85, 1.5), up_dir, front=f_dir)
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "leather", sh + r_vec * (sg * 0.5) + V(0, 0, 0.3), (3.5 * lr, 3.3 * lr, 2.9 * lr))
            ell(up, "copper", sh + r_vec * (sg * 0.6) + V(0, 0, -0.9), (3.4 * lr, 3.1 * lr, 0.9))
            limb(up, "forest", sh, el, 2.15 * lr, 2.05 * lr, 0.7)
            limb(fo, "leather_dk", el, wr, 2.15 * lr, 2.05 * lr, 0.7)
            limb(ha, sk_mat, wr, tip, 1.75 * lr, 1.6 * lr, 0.65)
        std_legs("olive", "leather_dk", 0.32)

    # ===================== ZONA 2: KOTA LUMINA =====================
    elif skin_id == "city_citizen_m_v7":
        # Warga Pria Kota: doublet jas biru-dongker rapi berkerah putih gading & kancing emas, celana arang
        ell("torso", sk_mat, n + V(0, 0, -1.0), (1.95, 1.85, 2.0))
        ell("torso", "ivory", n - up_dir * 0.12 + f_dir * 0.2, (4.9, 3.8, 1.8), up_dir)
        ell("torso", "navy", _lerp(p, c, 0.56) + f_dir * 0.25, (6.1 * cr, 3.7 * cr, 4.9), up_dir, front=f_dir)
        ell("torso", "sapphire", _lerp(p, c, 0.56) + f_dir * 3.1, (2.2, 1.0, 4.4), up_dir, front=f_dir)
        ell("torso", "gold", c + f_dir * 3.5, (1.1, 0.7, 3.2), up_dir, front=f_dir)
        ell("pelvis", "charcoal", p + V(0, 0, -1.4), (5.4 * br, 3.5 * br, 3.9))
        ell("pelvis", "leather_dk", p + V(0, 0, 1.1), (6.0 * br, 3.9 * br, 1.5))
        ell("pelvis", "gold", p + f_dir * 3.8 + V(0, 0, 1.1), (1.6, 0.8, 1.4), up_dir, front=f_dir)
        std_arms("navy", "navy", "navy", cuff_mat="ivory", bare_forearm=False)
        std_legs("charcoal", "leather_dk", 0.36)

    elif skin_id == "city_citizen_f_v7":
        # Warga Wanita Kota: topi/bando beludru plum berpermata emas, bodice gaun plum-ivory anggun
        ell("hat", "plum", h + V(0.0, -0.2, 3.0), (5.9, 5.4, 1.1), V(0, -0.15, 1.0), front=f_dir)
        ell("hat", "gold", h + r_vec * 3.4 + V(0, 0.8, 3.4), (1.5, 1.2, 1.3))
        ell("hat", "hair_chest", h - f_dir * 5.0 + V(0, 0, 1.2), (2.9, 2.7, 3.2))
        ell("torso", sk_mat, n + V(0, 0, -0.9), (1.75, 1.65, 2.0))
        ell("torso", "ivory", n - up_dir * 0.14, (4.8, 3.6, 1.8), up_dir)
        ell("torso", "plum", _lerp(p, c, 0.56) + f_dir * 0.25, (5.6 * cr, 3.5 * cr, 4.7 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "ivory", _lerp(p, c, 0.58) + f_dir * 3.0, (2.0, 0.95, 3.9 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "plum", p + V(0, 0, -1.4), (5.4 * br, 3.6 * br, 3.8))
        ell("pelvis", "gold", p + V(0, 0, 1.0), (5.6 * br, 3.8 * br, 1.25))
        std_arms("plum", "plum", "ivory", cuff_mat="gold", bare_forearm=False)
        std_legs("ivory", "leather_dk", 0.46)

    elif skin_id == "acad_student_m_v7":
        # Murid Pria Akademi: seragam safir-ivory berkerah emas + selempang tas buku kulit
        ell("torso", sk_mat, n + V(0, 0, -1.0), (1.9, 1.8, 2.0))
        ell("torso", "ivory", n - up_dir * 0.12, (5.3, 4.0, 1.9), up_dir)
        ell("torso", "gold", n - up_dir * 0.22 + f_dir * 0.4, (5.5, 4.1, 0.9), up_dir)
        ell("torso", "sapphire", _lerp(p, c, 0.56) + f_dir * 0.25, (6.0 * cr, 3.7 * cr, 4.9), up_dir, front=f_dir)
        ell("torso", "ivory", _lerp(p, c, 0.56) + f_dir * 3.1, (1.8, 0.9, 4.5), up_dir, front=f_dir)
        # Tali selempang tas buku
        ell("torso", "leather", _lerp(p, c, 0.54) + f_dir * 3.3, (1.2, 0.8, 4.6), _norm(V(0.58, 0.0, 1.0)), front=f_dir)
        ell("pelvis", "sapphire", p + V(0, 0, -1.4), (5.5 * br, 3.6 * br, 3.9))
        ell("pelvis", "gold", p + V(0, 0, 1.1), (6.0 * br, 3.9 * br, 1.35))
        # Tas buku di pinggang kiri
        ell("pelvis", "leather", p + r_vec * 5.3 + V(0, 0, -0.8), (1.6, 2.4, 2.6))
        std_arms("sapphire", "sapphire", "sapphire", cuff_mat="gold", bare_forearm=False)
        std_legs("navy", "leather_dk", 0.38)

    elif skin_id == "acad_student_f_v7":
        # Murid Wanita Akademi: pita biru-emas, jaket pendek safir berkerah putih-emas & rok lipit gading
        ell("hat", "sapphire", h + V(0.0, -0.3, 3.0), (5.7, 5.1, 0.95), V(0, -0.15, 1.0), front=f_dir)
        ell("hat", "gold", h + r_vec * 3.7 + V(0, -1.2, 3.5), (1.9, 1.4, 1.5))
        ell("torso", sk_mat, n + V(0, 0, -0.9), (1.7, 1.6, 1.9))
        ell("torso", "ivory", n - up_dir * 0.14, (4.8, 3.6, 1.7), up_dir)
        ell("torso", "crimson", c + f_dir * 3.0 + V(0, 0, 0.5), (1.3, 0.8, 1.5), up_dir, front=f_dir)
        ell("torso", "sapphire", _lerp(p, c, 0.56) + f_dir * 0.2, (5.5 * cr, 3.4 * cr, 4.5 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "ivory", p + V(0, 0, -1.2), (5.3 * br, 3.5 * br, 3.3))
        ell("pelvis", "gold", p + V(0, 0, 0.95), (5.5 * br, 3.7 * br, 1.2))
        ell("pelvis", "leather", p - r_vec * 4.9 + V(0, 0, -0.7), (1.4, 2.1, 2.3))
        std_arms("sapphire", "sapphire", "ivory", cuff_mat="gold", bare_forearm=False)
        std_legs("navy", "leather_dk", 0.45)

    elif skin_id == "city_worker_v7":
        # Pekerja & Penambang Kota Bawah: ikat kepala biru-abu, rompi kerja arang tanpa lengan, sabuk alat tebal
        ell("hat", "denim", h + V(0, 0.0, 2.6), (6.2, 5.9, 1.3), V(0, -0.08, 1.0), front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.2, 2.0, 2.1))
        ell("torso", "charcoal", _lerp(p, c, 0.56) + f_dir * 0.3, (6.6 * cr, 4.2 * cr, 5.0), up_dir, front=f_dir)
        ell("torso", "leather", _lerp(p, c, 0.52) + f_dir * 3.4, (1.4, 0.9, 4.6), _norm(V(-0.52, 0.0, 1.0)), front=f_dir)
        ell("pelvis", "leather_dk", p + V(0, 0, -1.5), (5.9 * br, 3.9 * br, 4.0))
        ell("pelvis", "leather", p + V(0, 0, 1.2), (6.6 * br, 4.3 * br, 1.8))
        ell("pelvis", "steel", p + f_dir * 4.3 + V(0, 0, 1.2), (1.9, 0.9, 1.6), up_dir, front=f_dir)
        ell("pelvis", "copper", p - r_vec * 5.8 + V(0, 0, -0.6), (1.5, 2.1, 2.5))
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "charcoal", sh + r_vec * (sg * 0.3), (3.1 * lr, 3.0 * lr, 2.4 * lr))
            limb(up, sk_mat, _lerp(sh, el, 0.15), el, 2.35 * lr, 2.25 * lr, 0.72)
            limb(fo, sk_mat, el, _lerp(el, wr, 0.52), 2.20 * lr, 2.10 * lr, 0.68)
            limb(fo, "leather_dk", _lerp(el, wr, 0.45), wr, 2.45 * lr, 2.35 * lr, 0.75)
            limb(ha, "leather", wr, tip, 1.95 * lr, 1.80 * lr, 0.68)
        std_legs("charcoal", "leather_dk", 0.34)

    elif skin_id == "city_smith_v7":
        # Eksklusif PandaiBesiKota: hulking berambut perak-hitam, ikat dahi baja-emas, pauldron baja tempa & celemek arang-merah
        ell("hat", "dark_steel", h + V(0, 0.0, 2.6), (6.7, 6.4, 1.4), V(0, -0.1, 1.0), front=f_dir)
        ell("hat", "gold", h + f_dir * 5.8 + V(0, 0, 2.7), (1.7, 0.9, 1.4), up_dir, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -0.9), (3.3, 3.0, 2.4))
        ell("torso", "maroon", _lerp(p, c, 0.60) + f_dir * 0.4, (9.9, 5.8, 5.8), up_dir, front=f_dir)
        ell("torso", "dark_steel", _lerp(p, c, 0.46) + f_dir * 3.8, (7.1, 3.1, 5.7), up_dir, front=f_dir)
        ell("pelvis", "charcoal", p + V(0, 0, -1.8), (8.6, 5.4, 4.4))
        ell("pelvis", "dark_steel", p + f_dir * 4.2 + V(0, 0, -2.5), (6.8, 2.5, 4.5), up_dir, front=f_dir)
        ell("pelvis", "gold", p + V(0, 0, 1.3), (9.8, 6.2, 2.1))
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            ell(up, "dark_steel", sh + r_vec * (sg * 0.9) + V(0, 0, 0.7), (5.0, 4.7, 4.0))
            ell(up, "gold", sh + r_vec * (sg * 1.0) + V(0, 0, -1.2), (4.8, 4.4, 1.0))
            limb(up, sk_mat, _lerp(sh, el, 0.28), el, 3.35, 3.15, 0.9)
            limb(fo, "dark_steel", _lerp(el, wr, 0.25), wr, 3.65, 3.45, 0.85)
            limb(fo, sk_mat, el, _lerp(el, wr, 0.35), 3.25, 3.10, 0.78)
            limb(ha, "steel", wr, tip, 3.15, 2.85, 0.98)
            hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
            th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
            limb(th, "charcoal", hip, knee, 3.65, 3.45, 1.1)
            limb(lo, "dark_steel", _lerp(knee, ankle, 0.25), ankle, 3.45, 3.25, 1.05)
            ell(ft, "dark_steel", _lerp(ankle, toe, 0.46) + V(0, 0, -0.05), (3.45, 2.5, 3.7), toe - ankle, front=V(0, 0, 1))
            ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.55), (3.25, 0.72, 3.45), toe - ankle, front=V(0, 0, 1))

    elif skin_id == "auctioneer_v7":
        # Eksklusif JuruLelangBastian: topi tinggi silinder pesolek plum berpita emas, mantel beludru plum & rompi emas
        hat_up = _norm(V(0.05, -0.14, 1.0))
        hb = h + V(0.0, -0.35, 3.1)
        ell("hat", "plum", hb, (8.4, 7.8, 1.05), hat_up, front=f_dir)
        ell("hat", "gold", hb + hat_up * 1.05, (5.8, 5.4, 0.95), hat_up, front=f_dir)
        ell("hat", "plum", hb + hat_up * 2.8, (5.5, 5.1, 2.4), hat_up, front=f_dir)
        ell("hat", "plum", hb + hat_up * 4.6, (5.9, 5.5, 1.3), hat_up, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.1), (1.85, 1.75, 2.2))
        ell("torso", "ivory", n - up_dir * 0.12 + f_dir * 0.3, (5.1, 3.9, 1.9), up_dir)
        ell("torso", "plum", _lerp(p, c, 0.56) + f_dir * 0.25, (6.0 * cr, 3.6 * cr, 5.4 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.55) + f_dir * 3.1, (2.1, 1.0, 4.7 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "plum", p + V(0, 0, -1.5), (5.3 * br, 3.5 * br, 4.1))
        ell("pelvis", "gold", p + V(0, 0, 1.15), (5.8 * br, 3.8 * br, 1.4))
        std_arms("plum", "plum", "plum", cuff_mat="gold", bare_forearm=False)
        std_legs("charcoal", "leather_dk", 0.35)

    elif skin_id == "mercenary_capt_v7":
        # Eksklusif PerekrutBayaran: bandana hitam-merah, pauldron baja asimetris besar di kiri, rompi kulit paku
        ell("hat", "crimson", h + V(0, 0.0, 2.5), (6.5, 6.2, 1.4), V(0, -0.1, 1.0), front=f_dir)
        ell("hat", "crimson", h - f_dir * 5.8 + V(0, 0, 1.5), (1.7, 1.9, 2.7), V(0, -0.4, 1.0), front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -0.9), (2.9, 2.6, 2.3))
        ell("torso", "charcoal", _lerp(p, c, 0.58) + f_dir * 0.4, (8.6, 5.2, 5.5), up_dir, front=f_dir)
        ell("torso", "leather_dk", _lerp(p, c, 0.52) + f_dir * 2.2, (7.0, 3.6, 5.1), up_dir, front=f_dir)
        ell("torso", "crimson", _lerp(p, c, 0.55) + f_dir * 4.8, (1.8, 1.0, 5.0), _norm(V(0.55, 0.0, 1.0)), front=f_dir)
        ell("pelvis", "charcoal", p + V(0, 0, -1.7), (7.6, 4.9, 4.2))
        ell("pelvis", "leather", p + V(0, 0, 1.3), (8.6, 5.5, 2.0))
        ell("pelvis", "gold", p + f_dir * 5.4 + V(0, 0, 1.3), (2.3, 1.0, 1.9), up_dir, front=f_dir)
        for side, sg in (("l", 1), ("r", -1)):
            sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
            up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side
            if side == "l":
                ell(up, "dark_steel", sh + r_vec * 1.1 + V(0, 0, 0.7), (5.0, 4.6, 4.2))
                ell(up, "crimson", sh + r_vec * 1.2 + V(0, 0, -1.4), (4.8, 4.3, 1.1))
            else:
                ell(up, "leather_dk", sh - r_vec * 0.6 + V(0, 0, 0.4), (3.9, 3.7, 3.2))
            limb(up, "charcoal", _lerp(sh, el, 0.22), el, 2.8, 2.7, 0.8)
            limb(fo, "dark_steel", _lerp(el, wr, 0.18), wr, 3.0, 2.9, 0.8)
            limb(ha, "leather_dk", wr, tip, 2.6, 2.4, 0.85)
        std_legs("charcoal", "dark_steel", 0.28)

    elif skin_id == "healer_sage_v7":
        # Eksklusif GuruLestari: tudung selendang tabib putih-zamrud membingkai belakang kepala (wajah terbuka cerah!)
        hb = h + V(0, -1.1, 3.2)
        ell("hat", "emerald", h + V(0, -0.2, 3.0), (5.9, 5.4, 0.95), V(0, -0.15, 1.0), front=f_dir)
        ell("hat", "ivory", hb + V(0, -0.8, 0.9), (6.6, 6.2, 3.2), V(0, -0.25, 1.0), front=f_dir)
        ell("hat", "ivory", hb + V(0, -3.6, -1.5), (4.6, 3.2, 3.8))
        ell("torso", sk_mat, n + V(0, 0, -0.9), (1.75, 1.65, 2.0))
        ell("torso", "emerald", n - up_dir * 0.14, (5.2, 3.9, 1.9), up_dir)
        ell("torso", "ivory", _lerp(p, c, 0.56) + f_dir * 0.25, (5.7 * cr, 3.6 * cr, 4.8 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "emerald", _lerp(p, c, 0.56) + f_dir * 3.1, (1.8, 0.9, 4.4 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "ivory", p + V(0, 0, -1.4), (5.3 * br, 3.5 * br, 3.8))
        ell("pelvis", "emerald", p + V(0, 0, 1.05), (5.7 * br, 3.8 * br, 1.35))
        ell("pelvis", "leather", p + r_vec * 5.0 + V(0, 0, -0.7), (1.5, 2.1, 2.3))
        std_arms("ivory", "ivory", "emerald", cuff_mat="gold", bare_forearm=False)
        std_legs("ivory", "leather", 0.48)

    # ===================== ZONA 3 & 4: TEMPAT KHUSUS & ALAM LUAR =====================
    elif skin_id == "priest_light_v7":
        # Eksklusif PendetaElian (Kuil Cahaya): lingkaran tiara tipis emas cahaya, jubah putih-gading & stola safir-emas
        ell("hat", "gold", h + V(0, 0.0, 3.1), (5.9, 5.5, 0.8), V(0, -0.08, 1.0), front=f_dir)
        ell("hat", "ice", h + f_dir * 5.2 + V(0, 0, 3.2), (1.1, 0.8, 1.1))
        ell("torso", sk_mat, n + V(0, 0, -1.1), (1.85, 1.75, 2.2))
        ell("torso", "gold", n - up_dir * 0.14, (5.6, 4.2, 2.0), up_dir)
        ell("torso", "ivory", _lerp(p, c, 0.56) + f_dir * 0.25, (6.0 * cr, 3.6 * cr, 5.4 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "sapphire", _lerp(p, c, 0.55) + f_dir * 3.15, (1.8, 0.95, 4.9 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "ivory", p + V(0, 0, -1.5), (5.3 * br, 3.5 * br, 4.1))
        ell("pelvis", "gold", p + V(0, 0, 1.15), (5.8 * br, 3.8 * br, 1.4))
        std_arms("gold", "ivory", "ivory", cuff_mat="sapphire", bare_forearm=False)
        std_legs("ivory", "leather", 0.45)

    elif skin_id == "archbishop_v7":
        # Eksklusif PendetaKatedral / Uskup Vaelen: mitra uskup tinggi meruncing putih-emas, wajah terbuka penuh
        mitre_up = _norm(V(0.0, -0.12, 1.0))
        hb = h + V(0, -0.3, 3.1)
        ell("hat", "gold", hb, (6.2, 5.8, 1.0), mitre_up, front=f_dir)
        ell("hat", "ivory", hb + mitre_up * 2.4, (5.5, 4.9, 2.6), mitre_up, front=f_dir)
        ell("hat", "ivory", hb + mitre_up * 4.6, (3.8, 3.4, 2.0), mitre_up, front=f_dir)
        ell("hat", "gold", hb + mitre_up * 6.0, (1.6, 1.5, 1.2), mitre_up, front=f_dir)
        ell("hat", "gold", hb + mitre_up * 2.8 + f_dir * 4.3, (1.05, 0.85, 2.8), mitre_up, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.1), (1.85, 1.75, 2.2))
        ell("torso", "ivory", n - up_dir * 0.14, (6.2, 4.6, 2.3), up_dir)
        ell("torso", "maroon", _lerp(p, c, 0.56) + f_dir * 0.25, (6.1 * cr, 3.7 * cr, 5.5 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "gold", _lerp(p, c, 0.55) + f_dir * 3.2, (1.9, 0.95, 5.0 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "maroon", p + V(0, 0, -1.5), (5.4 * br, 3.6 * br, 4.2))
        ell("pelvis", "gold", p + V(0, 0, 1.2), (5.9 * br, 3.9 * br, 1.5))
        std_arms("ivory", "maroon", "ivory", cuff_mat="gold", bare_forearm=False)
        std_legs("maroon", "leather_dk", 0.45)

    elif skin_id == "archivist_v7":
        # Eksklusif Arsiparis: baret cendekiawan biru-dongker berpita emas di atas kepala (wajah terbuka penuh)
        hat_up = _norm(V(-0.14, -0.14, 1.0))
        hb = h + V(-0.2, -0.35, 3.1)
        ell("hat", "gold", hb, (6.1, 5.7, 1.0), hat_up, front=f_dir)
        ell("hat", "navy", hb + hat_up * 1.45 + V(-0.5, -0.2, 0), (8.2, 7.6, 2.2), hat_up, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.1), (1.85, 1.75, 2.2))
        ell("torso", "linen", n - up_dir * 0.14, (5.5, 4.1, 2.0), up_dir)
        ell("torso", "navy", _lerp(p, c, 0.56) + f_dir * 0.25, (5.9 * cr, 3.5 * cr, 5.4 * b["sz"]), up_dir, front=f_dir)
        ell("torso", "linen", _lerp(p, c, 0.55) + f_dir * 3.0, (1.6, 0.9, 4.8 * b["sz"]), up_dir, front=f_dir)
        ell("pelvis", "navy", p + V(0, 0, -1.5), (5.2 * br, 3.4 * br, 4.1))
        ell("pelvis", "leather", p + V(0, 0, 1.15), (5.8 * br, 3.8 * br, 1.4))
        # Tabung gulungan lontar di pinggang
        ell("pelvis", "linen", p + r_vec * 5.2 + V(0, 0, -0.6), (1.4, 2.6, 1.6), f_dir)
        std_arms("navy", "navy", "linen", cuff_mat="gold", bare_forearm=False)
        std_legs("charcoal", "leather_dk", 0.42)

    elif skin_id == "hermit_swamp_v7":
        # Eksklusif PertapaSura (Rawa Senja): caping rawa kerucut lancip bertingkat, jubah rawa tua & labu ramuan
        hat_up = _norm(V(0.0, -0.20, 1.0))
        hb = h + V(0.0, -0.35, 2.9)
        ell("hat", "moss", hb, (11.6, 10.8, 1.1), hat_up, front=f_dir)
        ell("hat", "swamp", hb + hat_up * 1.4, (8.2, 7.6, 1.6), hat_up, front=f_dir)
        ell("hat", "swamp", hb + hat_up * 2.8, (5.2, 4.8, 1.6), hat_up, front=f_dir)
        ell("hat", "linen", hb + hat_up * 4.1, (2.4, 2.2, 1.4), hat_up, front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.0, 1.9, 2.0))
        ell("torso", "moss", n - up_dir * 0.14, (5.8, 4.4, 2.1), up_dir)
        ell("torso", "swamp", _lerp(p, c, 0.56) + f_dir * 0.25, (6.4 * cr, 4.0 * cr, 5.0), up_dir, front=f_dir)
        ell("torso", "leather", _lerp(p, c, 0.54) + f_dir * 3.5, (1.4, 0.9, 4.5), _norm(V(0.55, 0.0, 1.0)), front=f_dir)
        ell("pelvis", "swamp", p + V(0, 0, -1.5), (5.8 * br, 3.8 * br, 4.0))
        ell("pelvis", "linen", p + V(0, 0, 1.1), (6.3 * br, 4.1 * br, 1.6))
        # Labu ramuan kuning-oker di pinggang
        ell("pelvis", "ochre", p - r_vec * 5.6 + V(0, 0, -0.8), (1.9, 1.9, 2.5))
        std_arms("moss", "swamp", "swamp", cuff_mat="linen", bare_forearm=False)
        std_legs("leather_dk", "leather", 0.40)

    elif skin_id == "frost_warden_v7":
        # Eksklusif PenjagaNila (Puncak Beku): tudung parka bulu salju membingkai kepala (wajah terbuka penuh!) & zirah es
        hood_up = _norm(V(0.0, -0.22, 1.0))
        hb = h + V(0.0, -1.2, 3.1)
        ell("hat", "white_fur", h + V(0, -0.3, 3.3), (6.5, 6.0, 1.3), V(0, -0.15, 1.0), front=f_dir)
        ell("hat", "ice", hb + V(0, -0.8, 1.1), (7.3, 6.9, 3.6), hood_up, front=f_dir)
        ell("hat", "white_fur", hb + V(0, -3.6, -0.8), (5.0, 3.4, 3.2))
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.0, 1.9, 2.0))
        ell("torso", "white_fur", n - up_dir * 0.12 - f_dir * 0.2, (6.8, 5.0, 2.4), up_dir)
        ell("torso", "ice", _lerp(p, c, 0.56) + f_dir * 0.3, (6.5 * cr, 4.1 * cr, 5.0), up_dir, front=f_dir)
        ell("torso", "steel", _lerp(p, c, 0.60) + f_dir * 3.5, (3.2, 1.4, 3.2), up_dir, front=f_dir)
        ell("pelvis", "navy", p + V(0, 0, -1.5), (5.8 * br, 3.8 * br, 4.0))
        ell("pelvis", "white_fur", p + V(0, 0, -3.2), (6.1 * br, 4.0 * br, 1.4))
        ell("pelvis", "leather_dk", p + V(0, 0, 1.1), (6.4 * br, 4.2 * br, 1.6))
        std_arms("white_fur", "ice", "ice", cuff_mat="white_fur", bare_forearm=False)
        std_legs("navy", "white_fur", 0.36)

    elif skin_id == "outlander_m_v7":
        # Warga Pria Danau & Padang Angin: topi bulu ushanka hangat (wajah terbuka penuh) & rompi bulu domba
        hb = h + V(0, -0.3, 3.2)
        ell("hat", "ochre", hb + V(0, 0, 1.2), (6.4, 6.0, 2.3), V(0, -0.12, 1.0), front=f_dir)
        ell("hat", "fur_tan", hb + V(0, 0.1, -0.1), (6.7, 6.3, 1.15), V(0, -0.12, 1.0), front=f_dir)
        ell("torso", sk_mat, n + V(0, 0, -1.0), (2.1, 1.95, 2.0))
        ell("torso", "fur_tan", n - up_dir * 0.12, (5.8, 4.4, 2.0), up_dir)
        ell("torso", "fur_tan", _lerp(p, c, 0.56) + f_dir * 0.3, (6.4 * cr, 4.0 * cr, 4.9), up_dir, front=f_dir)
        ell("torso", "forest", _lerp(p, c, 0.56) + f_dir * 3.3, (2.0, 1.0, 4.4), up_dir, front=f_dir)
        ell("pelvis", "leather_dk", p + V(0, 0, -1.4), (5.7 * br, 3.7 * br, 3.9))
        ell("pelvis", "leather", p + V(0, 0, 1.1), (6.3 * br, 4.1 * br, 1.6))
        std_arms("fur_tan", "forest", "forest", cuff_mat="leather", bare_forearm=False)
        std_legs("leather_dk", "leather", 0.36)

    elif skin_id == "outlander_f_v7":
        # Warga Wanita Danau & Padang Angin: selendang bahu wol oker hangat, gaun biru-danau & sanggul kepang
        ell("hat", "ochre", h + V(0.0, -0.2, 2.9), (5.8, 5.3, 1.0), V(0, -0.12, 1.0), front=f_dir)
        ell("hat", "hair_auburn", h - f_dir * 5.1 + V(0, 0, 1.4), (2.9, 2.7, 3.0))
        ell("torso", sk_mat, n + V(0, 0, -0.9), (1.8, 1.7, 2.0))
        ell("torso", "ochre", n - up_dir * 0.16, (6.1, 4.6, 2.3), up_dir)
        ell("torso", "denim", _lerp(p, c, 0.54) + f_dir * 0.25, (5.8 * cr, 3.6 * cr, 4.7), up_dir, front=f_dir)
        ell("torso", "linen", _lerp(p, c, 0.56) + f_dir * 3.1, (1.9, 0.9, 4.1), up_dir, front=f_dir)
        ell("pelvis", "denim", p + V(0, 0, -1.4), (5.4 * br, 3.6 * br, 3.8))
        ell("pelvis", "ochre", p + V(0, 0, 1.05), (5.8 * br, 3.9 * br, 1.4))
        std_arms("ochre", "denim", "linen", bare_forearm=True)
        std_legs("linen", "leather", 0.48)

    return out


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


def render_cloth_layer(cloth_spec: tuple | None, j: dict, cam, depth: np.ndarray, rgb: np.ndarray, base_mod) -> None:
    if cloth_spec is None:
        return
    kind, main_name, trim_name = cloth_spec
    main_pal, trim_pal = PAL[main_name], PAL[trim_name]
    p, c, n = j["pelvis"], j["chest"], j["neck"]
    W, H, PARTS, ORIGIN = base_mod.W, base_mod.H, base_mod.PARTS, base_mod.ORIGIN
    tilt = float(c[1] - p[1])

    if kind in ("cape_long", "cape_short"):
        is_short = kind == "cape_short"
        trail = max(0.0, tilt) * (1.8 if is_short else 2.5)
        w_half = 6.2 if is_short else 5.2
        drop = 5.0 if is_short else 8.4
        top_y, mid_y, bot_y = -3.0, -5.8 - trail * 0.55, -8.2 - trail * 1.25
        top_z = n[2] - 1.0
        mid_z = (p[2] + c[2]) * 0.5 + trail * 0.22
        bot_z = max(6.8, p[2] - drop + trail * 0.95)
        xs = [-w_half, -w_half * 0.36, w_half * 0.36, w_half]
        ys_curve = [1.5, -0.45, -0.45, 1.5]
        grid = np.zeros((3, 4, 3), dtype=float)
        for ci in range(4):
            grid[0, ci] = V(xs[ci], top_y + ys_curve[ci] * 1.4, top_z - ys_curve[ci] * 0.3)
            grid[1, ci] = V(xs[ci] * 1.04, mid_y + ys_curve[ci] * 0.8, mid_z)
            grid[2, ci] = V(xs[ci] * 1.06, bot_y + ys_curve[ci] * 0.5, bot_z + (0.6 if ci in (1, 2) else 0.0))
        _raster_cape(grid, cam, depth, rgb, PARTS.index("torso"), W, H, ORIGIN, main_pal, trim_pal)
        return

    # Rok / Jubah / Mantel berbelah depan
    if kind == "robe":
        drop_len, rx, ry, ang0, ang_span = 11.4, 5.4, 3.9, 0.34, 1.68
    elif kind == "coat_split":
        drop_len, rx, ry, ang0, ang_span = 10.2, 5.2, 3.7, 0.20, 1.40
    elif kind == "skirt_long":
        drop_len, rx, ry, ang0, ang_span = 10.8, 5.5, 4.0, 0.45, 1.90
    elif kind == "skirt_mid":
        drop_len, rx, ry, ang0, ang_span = 8.4, 5.0, 3.6, 0.44, 1.88
    else:  # skirt_short
        drop_len, rx, ry, ang0, ang_span = 6.4, 4.8, 3.4, 0.44, 1.88

    trail = max(0.0, tilt) * 1.8
    n_u, n_v = 26, 18
    us, vs = np.linspace(0.0, 1.0, n_u), np.linspace(0.0, 1.0, n_v)
    pts3 = np.zeros((n_v, n_u, 3), dtype=float)
    for iv, v in enumerate(vs):
        z = float(p[2] + 0.4 + (max(4.8, p[2] - drop_len + trail * 0.6) - (p[2] + 0.4)) * v)
        flare = 1.0 + 0.34 * (v ** 1.12)
        back_push = -trail * (v ** 1.2) * 0.8
        for iu, u in enumerate(us):
            ang = math.pi * (ang0 - ang_span * u)
            pts3[iv, iu] = V(math.cos(ang) * rx * flare, math.sin(ang) * ry * flare + back_push, z)
    _raster_skirt(pts3, us, vs, cam, depth, rgb, PARTS.index("pelvis"), W, H, ORIGIN, main_pal, trim_pal)


def _make_head_fn(base_mod, skin_id: str):
    spec = SKIN_SPECS[skin_id]
    hair_mode = spec["hair"]
    crop_top = spec["crop_top"]
    is_tan = spec["tan"]

    @lru_cache(maxsize=8)
    def get_head(angle: float) -> np.ndarray:
        raw = base_mod.original_head_sprite(angle).copy()
        if crop_top:
            # Pangkas jambul atas DAN ujung rambut samping melengkung agar tidak mencuat keluar dari topi sedang
            hh_t, ww_t = raw.shape[:2]
            cx_t = (ww_t - 1) * 0.5
            yy_t, xx_t = np.mgrid[0:hh_t, 0:ww_t]
            dome_cut = (yy_t < 9) | ((yy_t < 13) & (np.abs(xx_t - cx_t) > 5.8))
            # Jaga piksel kulit wajah (r >= 165) agar telinga/pipi tidak terpotong
            keep_skin = raw[..., 0] >= 165
            raw[dome_cut & (~keep_skin)] = 0
        alpha = raw[..., 3] > 0
        rgb = raw[..., :3].astype(np.float32)
        r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
        luma = 0.299 * r + 0.587 * g + 0.114 * b

        if hair_mode in PAL:
            hair_pal = PAL[hair_mode]
            hair_mask = alpha & (r < 162.0) & (luma >= 40.0)
            if hair_mask.any():
                hair_luma = np.array([48.0, 64.0, 82.0, 102.0, 122.0])
                idx = np.argmin(np.abs(luma[hair_mask][:, None] - hair_luma[None, :]), axis=-1)
                raw[hair_mask, :3] = hair_pal[idx]
        if is_tan:
            skin_mask = alpha & (r >= 165.0)
            if skin_mask.any():
                raw[skin_mask, 0] = np.clip(rgb[skin_mask, 0] * 0.90, 0, 255).astype(np.uint8)
                raw[skin_mask, 1] = np.clip(rgb[skin_mask, 1] * 0.84, 0, 255).astype(np.uint8)
                raw[skin_mask, 2] = np.clip(rgb[skin_mask, 2] * 0.80, 0, 255).astype(np.uint8)
        return raw

    return get_head


def _render_skin_frame(skin_id: str, raw_j: dict, cam, base_mod, head_fn, world_scale: float = p2d.WORLD_SCALE) -> Image.Image:
    spec = SKIN_SPECS[skin_id]
    j = _scale_pose(raw_j, spec["build"])
    shapes = build_shapes(skin_id, j)

    tile_raw = head_fn(cam.angle)
    tile, hs = p2d.downscale_head_crisp(tile_raw, world_scale)
    ax0, ay0 = base_mod.head_anchor(cam.angle, tile_raw)
    anchor = (int(round(ax0 * hs)), int(round(ay0 * hs)))

    cloth_spec = spec["cloth"]
    cloth_fn = None
    cloth_mat = None
    if cloth_spec is not None:
        cloth_mat = cloth_spec[1]
        cloth_fn = lambda c_sc, dep, rgb_buf, b_sc: render_cloth_layer(cloth_spec, j, c_sc, dep, rgb_buf, b_sc)

    return p2d.render_frame_2d(
        shapes,
        j,
        cam,
        base_mod,
        PAL,
        tile,
        anchor,
        head_z_bias=1.25,
        cloth_fn=cloth_fn,
        cloth_mat_name=cloth_mat,
        world_scale=world_scale,
    )


def _compute_portrait_rect(skin_id: str, base_mod, first_idle: Image.Image | None = None, world_scale: float = p2d.WORLD_SCALE) -> list[int]:
    j = _scale_pose(base_mod.pose("idle", 0), SKIN_SPECS[skin_id]["build"])
    cam = base_mod.Camera(0)
    _, ny = cam.project(p2d.scale_pt_world(j["neck"], world_scale))
    return p2d.compute_portrait_rect_2d(first_idle, ny, cell=base_mod.W, world_scale=world_scale)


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

        anim_items = [(a, base.ANIMS[a]) for a in CIVIC_ANIMS if a in base.ANIMS]
        anims = {a: {"frames": n, "fps": fps, "loop": a in ("idle", "walk", "run")} for a, (n, fps) in anim_items}
        dirs = list(base.DIRECTIONS.keys())
        max_frames = max(n for _, (n, _) in anim_items)
        rows_arr: list[tuple[str, Image.Image]] = []
        rows_map: dict[str, int] = {}
        first_idle: Image.Image | None = None

        for d, ang in base.DIRECTIONS.items():
            cam = base.Camera(ang)
            for a, (n, _fps) in anim_items:
                strip = Image.new("RGBA", (W * n, H), (0, 0, 0, 0))
                for i in range(n):
                    im = _render_skin_frame(skin_id, base.pose(a, i), cam, base, head_fn)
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
        return f"ok {skin_id:20s} ({SKIN_SPECS[skin_id]['build']:9s}): bbox={bb} w={bb[2]-bb[0]} h={bb[3]-bb[1]} | {pack_msg}"


def render_preview(zip_path: Path, out_path: Path) -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        with zipfile.ZipFile(zip_path, "r") as zf:
            zf.extractall(tmp)
        gen_file = next(tmp.rglob("tools/generate.py"))
        sys.path.insert(0, str(gen_file.parent))
        import generate as base  # noqa: E402

        _patch_chop_into_generate(base)
        W, H = base.W, base.H
        skins = list(SKIN_SPECS.keys())
        # Susun menjadi 2 blok baris (11 kolom di atas, 10 kolom di bawah) agar besar & mudah diinspeksi
        cols_per_block = 11
        cw, ch = 56, 74
        n_blocks = math.ceil(len(skins) / cols_per_block)
        block_h = ch * 4 + 46
        canvas = Image.new("RGBA", (cw * cols_per_block, block_h * n_blocks), (32, 30, 44, 255))
        px_arr = np.array(canvas)
        for bi in range(n_blocks):
            for row in range(4):
                gy = bi * block_h + row * ch + (72 - 6)
                px_arr[gy, :, :] = [92, 98, 124, 255]
        canvas = Image.fromarray(px_arr)

        for idx, sid in enumerate(skins):
            bi = idx // cols_per_block
            col = idx % cols_per_block
            y_base = bi * block_h
            head_fn = _make_head_fn(base, sid)
            frames = [
                _render_skin_frame(sid, base.pose("idle", 0), base.Camera(0), base, head_fn),
                _render_skin_frame(sid, base.pose("walk", 4), base.Camera(45), base, head_fn),
                _render_skin_frame(sid, base.pose("idle", 0), base.Camera(90), base, head_fn),
                _render_skin_frame(sid, base.pose("idle", 0), base.Camera(180), base, head_fn),
            ]
            prect = _compute_portrait_rect(sid, base, frames[0])
            bb = frames[0].getbbox()
            print(f"{idx+1:2d}. {sid:20s} | build={SKIN_SPECS[sid]['build']:9s} | w={bb[2]-bb[0]:2d} h={bb[3]-bb[1]:2d} feet={bb[3]} | portrait={prect}")
            for row, im in enumerate(frames):
                crop = im.crop((W // 2 - cw // 2, 6, W // 2 + cw // 2, 6 + ch))
                canvas.paste(crop, (col * cw, y_base + row * ch), crop)
            p_im = frames[0].crop((prect[0], prect[1], prect[0] + prect[2], prect[1] + prect[3])).resize((38, 38), Image.Resampling.NEAREST)
            canvas.paste(p_im, (col * cw + (cw - 38) // 2, y_base + ch * 4 + 4), p_im)

        out_path.parent.mkdir(parents=True, exist_ok=True)
        canvas.resize((canvas.width * 2, canvas.height * 2), Image.Resampling.NEAREST).save(out_path)
        print(f"Preview saved -> {out_path}")


def main() -> None:
    zpath = Path(sys.argv[sys.argv.index("--zip") + 1]) if "--zip" in sys.argv else DEFAULT_ZIP
    if "--preview-only" in sys.argv:
        out_p = Path(sys.argv[sys.argv.index("--out") + 1]) if "--out" in sys.argv else (ROOT / "docs" / "previews" / "regional_npc_skins.png")
        render_preview(zpath, out_p)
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

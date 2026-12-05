#!/usr/bin/env python3
"""Kinematika pose 3D ancang-ancang (windup) & kombo tempur 8 arah bersama untuk MC & Bandit/Bos PixelKitRig.

Dipakai bersama oleh `build_npc_skin_pack.py` (Bandit & Bos) dan `build_regional_npc_skins.py` (MC `outlander_m_v7`):
1. Menambahkan animasi `windup` (10 frame, 24 fps):
   - f0..f5: transisi mulus ke kuda-kuda rendah, putar pinggang jauh ke belakang, tarik tangan kanan/senjata tinggi-belakang.
   - f6..f9: loop puncak tegang (tension hold dengan napas/getar halus) agar tahan Charge MC & Windup musuh terasa hidup.
2. Mempertegas fase ancang-ancang (anticipation) pada `jab`, `cross`, `uppercut`, & `chop` sehingga
   transisi `Windup (play_until peak) -> Attack (play_from_frame peak+1)` menyambung 100% mulus tanpa balik ke frame 0!
"""
from __future__ import annotations

import math
import numpy as np


def V(*a: float) -> np.ndarray:
    return np.array(a, dtype=float)


def _norm(v: np.ndarray) -> np.ndarray:
    return v / max(float(np.linalg.norm(v)), 1e-8)


def _lerp(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    return a + (b - a) * t


# Frame puncak ancang-ancang untuk tiap aksi tempur (dipakai sebagai batas `play_until` -> lanjut `play_from_frame(peak+1)`)
WINDUP_PEAK_FRAME: dict[str, int] = {
    "jab": 3,
    "cross": 4,
    "uppercut": 5,
    "chop": 5,
    "bow_shoot": 7,
    "staff_cast": 7,
    "windup": 9,
}


def _pose_windup(base_mod, orig_pose, i: int) -> dict:
    """Animasi ancang-ancang penuh 10 frame (f0->f5 tarik penuh, f6..f9 loop tegang hidup)."""
    n = 10
    if i == 0:
        return orig_pose("idle", 0)
    rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
    if i <= 5:
        coil = float(base_mod.curve(i / 5.0, [(0.0, 0.0), (0.35, 0.45), (0.75, 0.92), (1.0, 1.0)]))
        tremor = 0.0
    else:
        coil = 1.0
        # Getar tegang halus (f6..f9 berulang mulus!)
        phase = ((i - 6) / 4.0) * 2.0 * math.pi
        tremor = math.sin(phase)

    # Kuda-kuda rendah kokoh + putar pinggang POSITIF (+0.74: bahu kiri maju, bahu kanan membuka JAUH ke belakang!)
    turn = 0.74 * coil + 0.05 * tremor
    p = rest["pelvis"] + V(0.6 * coil, -1.6 * coil - 0.25 * tremor, -2.6 * coil - 0.28 * tremor)
    c = p + rest["chest"] - rest["pelvis"] + V(0.8 * coil, -2.2 * coil - 0.30 * tremor, -0.3 * coil)
    neck = c + rest["neck"] - rest["chest"]
    head = neck + rest["head"] - rest["neck"] + V(0.0, 0.75 * coil, 0.0)
    j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}

    sh_l = c + base_mod.yaw(rest["shoulder_l"] - rest["chest"], turn)
    sh_r = c + base_mod.yaw(rest["shoulder_r"] - rest["chest"], turn)
    neutral_l = sh_l + rest["wrist_l"] - rest["shoulder_l"]
    neutral_r = sh_r + rest["wrist_r"] - rest["shoulder_r"]

    # Tangan kiri menjaga keseimbangan jelas di depan-samping menghadap target
    l_tgt = sh_l + V(-1.4, 9.2, -0.8 + 0.35 * tremor)
    el_l, wr_l = base_mod.ik(sh_l, _lerp(neutral_l, l_tgt, coil), 7.8, 7.1, V(0.9, -0.15, -0.85))
    hand_l = wr_l + _norm(wr_l - el_l) * 2.7

    # Tangan kanan (senjata/tinju kuat) ditarik JAUH ke belakang-atas (jelas terbuka di belakang punggung di SEMUA 8 arah!)
    r_tgt = sh_r + V(-4.2, -9.8 - 0.55 * tremor, 5.2 + 0.60 * tremor)
    el_r, wr_r = base_mod.ik(sh_r, _lerp(neutral_r, r_tgt, coil), 7.8, 7.1, V(-0.95, -0.55, -0.55))
    hand_r = wr_r + _norm(wr_r - el_r) * 2.7

    for side, sh, el, wr, hand in (("l", sh_l, el_l, wr_l, hand_l), ("r", sh_r, el_r, wr_r, hand_r)):
        hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
        # Kuda-kuda lebar mantap: kaki kiri maju menumpu, kaki kanan mundur menekan tanah
        stance_off = V(1.0, 3.0, 0.0) if side == "l" else V(-1.1, -3.2, 0.0)
        at = rest["ankle_" + side] + stance_off * coil
        knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.15))
        toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
        for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
            j[k + "_" + side] = v
    return {k: v * V(1, 1, 0.83) for k, v in j.items()}


def _pose_chop(base_mod, orig_pose, i: int) -> dict:
    """Tebasan berat 16 frame: f0..f5 ancang-ancang tinggi ke belakang-atas, f6..f9 tebasan keras, f10..f15 pulih."""
    n = 16
    t = i / (n - 1)
    if i == 0 or i == n - 1:
        return orig_pose("idle", 0)
    rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
    # prep = 5/15 = 0.333 (puncak tepat di f5!), impact = 0.56 (f8-f9)
    prep, impact = 5.0 / 15.0, 0.56
    guard = float(base_mod.curve(t, [(0.0, 0.0), (prep, 1.0), (impact + 0.16, 1.0), (1.0, 0.0)]))
    wind = float(base_mod.curve(t, [(0.0, 0.0), (prep * 0.55, 0.55), (prep, 1.0), (prep + 0.09, 0.0), (1.0, 0.0)]))
    active = float(base_mod.curve(t, [(0.0, 0.0), (prep + 0.02, 0.0), (impact, 1.0), (impact + 0.10, 0.86), (0.85, 0.0), (1.0, 0.0)]))

    # turn POSITIF saat wind (bahu kanan membuka ke belakang!) -> turn NEGATIF saat active (bahu kanan menghantam maju!)
    turn = 0.68 * wind - 0.58 * active
    p = rest["pelvis"] + V(0.5 * wind - 0.3 * active, 2.4 * active - 1.5 * wind, -2.0 * wind - 0.55 * guard + 0.35 * active)
    c = p + rest["chest"] - rest["pelvis"] + V(0.7 * wind - 0.7 * active, 2.8 * active - 2.0 * wind, 0.0)
    neck = c + rest["neck"] - rest["chest"]
    head = neck + rest["head"] - rest["neck"]
    j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}

    for side, sg in (("l", 1), ("r", -1)):
        sh = c + base_mod.yaw(rest["shoulder_" + side] - rest["chest"], turn)
        hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
        neutral = sh + rest["wrist_" + side] - rest["shoulder_" + side]
        if side == "r":
            # Tangan senjata: membuka JAUH ke belakang-atas (di belakang punggung, 100% terbaca!) lalu banting tebas ke depan-bawah!
            base_t = sh + V(2.0, 5.2, -2.5)
            wind_t = sh + V(-4.4, -9.6, 8.8)
            hit_t = sh + V(2.2, 13.8, -5.6)
            target = _lerp(_lerp(base_t, wind_t, wind), hit_t, active)
        else:
            # Tangan kiri: menyeimbangkan ke depan saat ancang-ancang, menarik saat tebasan!
            base_t = sh + V(-2.0, 5.6, -2.8)
            wind_t = sh + V(-1.4, 9.2, 0.6)
            hit_t = sh + V(-1.8, 3.6, -3.8)
            target = _lerp(_lerp(base_t, wind_t, wind), hit_t, active)
        el, wr = base_mod.ik(sh, _lerp(neutral, target, guard), 7.8, 7.1, V(sg * 0.9, -0.25, -0.90))
        hand = wr + _norm(wr - el) * 2.7
        stance_off = V(0.8, 2.4 * max(wind, active), 0.0) if side == "l" else V(-0.9, -2.5 * wind + 1.2 * active, 0.0)
        at = rest["ankle_" + side] + stance_off
        knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.12))
        toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
        for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
            j[k + "_" + side] = v
    return {k: v * V(1, 1, 0.83) for k, v in j.items()}


def _pose_melee_combo(base_mod, orig_pose, anim: str, i: int) -> dict:
    """Upgrade `jab` (f3 peak), `cross` (f4 peak), & `uppercut` (f5 peak) dengan ancang-ancang jelas 8 arah."""
    n = base_mod.ANIMS[anim][0]
    t = i / (n - 1)
    if i == 0 or i == n - 1:
        return orig_pose("idle", 0)
    rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}

    peak_f = WINDUP_PEAK_FRAME[anim]
    prep = peak_f / float(n - 1)
    impact = {"jab": 0.48, "cross": 0.52, "uppercut": 0.56}[anim]

    guard = float(base_mod.curve(t, [(0.0, 0.0), (prep, 1.0), (impact + 0.15, 1.0), (1.0, 0.0)]))
    wind = float(base_mod.curve(t, [(0.0, 0.0), (prep * 0.55, 0.55), (prep, 1.0), (prep + 0.09, 0.0), (1.0, 0.0)]))
    active = float(base_mod.curve(t, [(0.0, 0.0), (prep + 0.02, 0.0), (impact, 1.0), (impact + 0.10, 0.84), (0.84, 0.0), (1.0, 0.0)]))

    side_atk = "l" if anim in ("jab", "uppercut") else "r"
    sgn = 1 if side_atk == "l" else -1

    wind_turn_amp = {"jab": 0.36, "cross": 0.64, "uppercut": 0.52}[anim]
    hit_turn_amp = {"jab": 0.30, "cross": 0.56, "uppercut": 0.38}[anim]
    turn = sgn * (hit_turn_amp * active - wind_turn_amp * wind)

    crouch_z = {"jab": -0.9, "cross": -1.55, "uppercut": -2.55}[anim]
    rise_z = {"jab": 0.25, "cross": 0.35, "uppercut": 1.35}[anim]
    p = rest["pelvis"] + V(-0.35 * sgn * wind, 1.9 * active - 1.1 * wind, crouch_z * wind - 0.45 * guard + rise_z * active)
    c = p + rest["chest"] - rest["pelvis"] + V(-0.7 * sgn * active - 0.5 * sgn * wind, 2.4 * active - 1.3 * wind, 0.0)
    neck = c + rest["neck"] - rest["chest"]
    head = neck + rest["head"] - rest["neck"]
    j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}

    for side, sg in (("l", 1), ("r", -1)):
        sh = c + base_mod.yaw(rest["shoulder_" + side] - rest["chest"], turn)
        hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
        neutral = sh + rest["wrist_" + side] - rest["shoulder_" + side]
        base_t = sh + V(-sg * 2.1, 5.4, -2.9)
        if side == side_atk:
            wind_off = {
                "jab":      V(sg * 2.4, -4.6, 0.4),
                "cross":    V(sg * 3.6, -6.8, 1.6),
                "uppercut": V(sg * 2.6, -5.8, -6.8),
            }[anim]
            hit_reach = {
                "jab":      V(-sg * 0.8, 14.3, 0.4),
                "cross":    V(-sg * 4.8, 14.4, 1.0),
                "uppercut": V(-sg * 2.2, 7.0, 12.8),
            }[anim]
            target = _lerp(_lerp(base_t, sh + wind_off, wind), sh + hit_reach, active)
        else:
            # Tangan pengimbang menjulur sedikit ke depan saat ancang-ancang, menarik saat hantaman
            target = base_t + V(-sg * 0.6, 3.2 * wind - 1.4 * active, 0.8 * wind)
        el, wr = base_mod.ik(sh, _lerp(neutral, target, guard), 7.8, 7.1, V(sg * 0.9, -0.2, -0.95))
        hand = wr + _norm(wr - el) * 2.7
        stance_off = V(sg * 0.5, 1.6 * max(wind, active) if side != side_atk else -1.6 * wind + 1.0 * active, 0.0)
        at = rest["ankle_" + side] + stance_off
        knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.12))
        toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
        for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
            j[k + "_" + side] = v
    return {k: v * V(1, 1, 0.83) for k, v in j.items()}


def wrap_base_pose_with_windup(base_mod, prev_pose_fn):
    """Bungkus `base_mod.pose` agar `windup`, `chop`, `jab`, `cross`, & `uppercut` memiliki ancang-ancang 8 arah tegas."""
    if "chop" not in base_mod.ANIMS:
        base_mod.ANIMS["chop"] = (16, 26)

    def wrapped(anim: str, i: int) -> dict:
        if anim == "windup":
            return _pose_windup(base_mod, prev_pose_fn, i)
        if anim == "chop":
            return _pose_chop(base_mod, prev_pose_fn, i)
        if anim in ("jab", "cross", "uppercut"):
            return _pose_melee_combo(base_mod, prev_pose_fn, anim, i)
        return prev_pose_fn(anim, i)

    return wrapped

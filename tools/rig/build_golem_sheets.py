#!/usr/bin/env python3
"""Generator deterministik 2D Flat Pixel-Art 1:1 untuk Keluarga Golem Legenda Lumina.

Menghasilkan 3 sprite sheet terpisah dengan siluet, proporsi, & detail anatomi BERBEDA NYATA
(0 mixels, 0 piksel hitam pekat `#000000`, 0 artefak panah hilang, 24/24 sel bersih):
1. `godot/assets/art/monsters/esh_golem.png`  — Golem Batu (`56x54` x 4x6 = `224x324`, baseline y=51)
2. `godot/assets/art/monsters/esh_golemi.png` — Golem Es Puncak Beku (`56x54` x 4x6 = `224x324`, baseline y=51)
3. `godot/assets/art/monsters/esh_golemk.png` — Bos Raja Golem Kristal (`76x72` x 4x6 = `304x432`, baseline y=69)

Baris animasi (`EnemyBase._build_sprite_frames`):
- R0: idle  (napas berat & denyut inti dada/mata)
- R1: move  (langkah batu berat bergantian & ayunan tinju)
- R2: wind  (angkat kedua tinju tinggi + pendar inti & kristal menguat f0->f3)
- R3: atk   (bantingan kedua tinju ke kanan-bawah + percikan serpihan/kilau)
- R4: hurt  (terhentak mundur + kilau retak singkat)
- R5: alert (kebangkitan / auman dada membusung + pendar kristal memuncak)

Pemakaian:
    taskpolicy -b python3 tools/rig/build_golem_sheets.py [--preview <out.png>]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
MON_DIR = ROOT / "godot" / "assets" / "art" / "monsters"
COLS = 4
ROWS = 6


def _hex(s: str) -> tuple[int, int, int, int]:
    return (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), 255)


THEMES: dict[str, dict] = {
    "golem": {
        "out": MON_DIR / "esh_golem.png",
        "cw": 56, "ch": 54, "foot_y": 51, "scale": 1.00,
        "ink": _hex("#231d28"),
        # Granit kelabu hangat 5 tangga (cahaya kiri-atas hangat, bayangan dingin ungu-abu)
        "rock": [_hex("#3f3a45"), _hex("#5f5863"), _hex("#857d84"), _hex("#afa7a8"), _hex("#d6cfc8")],
        # Lumut zaitun lembut di bahu & kepala
        "accent": [_hex("#2d4226"), _hex("#4b6b33"), _hex("#749944"), _hex("#a3c45a"), _hex("#cde07b")],
        # Bara amber inti dada & mata
        "glow": [_hex("#8c3416"), _hex("#d9691e"), _hex("#ffa938"), _hex("#fff09c")],
        "shard": [_hex("#5f5863"), _hex("#857d84"), _hex("#d6cfc8"), _hex("#ffa938")],
    },
    "golemi": {
        "out": MON_DIR / "esh_golemi.png",
        "cw": 56, "ch": 54, "foot_y": 51, "scale": 1.00,
        "ink": _hex("#1b273d"),
        # Bongkahan gletser biru-perak tajam
        "rock": [_hex("#334d73"), _hex("#5078a8"), _hex("#7aa9d6"), _hex("#b2d9f5"), _hex("#e6f7ff")],
        # Tudung salju putih lembut
        "snow": [_hex("#7e9ec2"), _hex("#b9d4ed"), _hex("#e3f2fc"), _hex("#ffffff")],
        # Kristal es sian tajam
        "crys": [_hex("#275882"), _hex("#3a8fc2"), _hex("#68d0f2"), _hex("#bcf4ff"), _hex("#f2ffff")],
        # Inti & mata sian berpendar
        "glow": [_hex("#1e5c8a"), _hex("#2eaee6"), _hex("#7ef2ff"), _hex("#e8ffff")],
        "shard": [_hex("#3a8fc2"), _hex("#68d0f2"), _hex("#bcf4ff"), _hex("#ffffff")],
    },
    "golemk": {
        "out": MON_DIR / "esh_golemk.png",
        "cw": 76, "ch": 72, "foot_y": 69, "scale": 1.28,
        "ink": _hex("#241a29"),
        # Basal gelap keunguan purba
        "rock": [_hex("#33283d"), _hex("#4f405c"), _hex("#715e80"), _hex("#9984a8"), _hex("#c2b0cf")],
        # Urat rune & gelang tinju emas tempa
        "gold": [_hex("#6e4319"), _hex("#ad7024"), _hex("#e3a634"), _hex("#ffd559"), _hex("#fff4b0")],
        # Pilar & mahkota kristal emas-amber purba (selaras Fase 2 #ffc73d / #ff7024!)
        "crys": [_hex("#8f3811"), _hex("#d66818"), _hex("#ffab2e"), _hex("#ffe36e"), _hex("#fffbe0")],
        # Inti kristal emas raksasa & mata bos
        "glow": [_hex("#a84014"), _hex("#f28522"), _hex("#ffd34d"), _hex("#fffbe0")],
        "shard": [_hex("#d66818"), _hex("#ffab2e"), _hex("#ffe36e"), _hex("#fffbe0")],
    },
}


def _px(buf: np.ndarray, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < buf.shape[1] and 0 <= y < buf.shape[0]:
        buf[y, x] = col


def _outline_layer(layer: np.ndarray, ink: tuple[int, int, int, int]) -> np.ndarray:
    """Tambahkan garis tinta berwarna 1-px 4-arah mengelilingi satu bagian tubuh."""
    out = layer.copy()
    a = layer[..., 3] > 0
    nbr = np.zeros_like(a)
    nbr[1:, :] |= a[:-1, :]
    nbr[:-1, :] |= a[1:, :]
    nbr[:, 1:] |= a[:, :-1]
    nbr[:, :-1] |= a[:, 1:]
    out[nbr & (~a)] = ink
    return out


def _blit(dst: np.ndarray, src: np.ndarray) -> None:
    m = src[..., 3] > 0
    dst[m] = src[m]


def _poly_mask(w: int, h: int, pts: list[tuple[float, float]]) -> np.ndarray:
    im = Image.new("L", (w, h), 0)
    ImageDraw.Draw(im).polygon([(int(round(x)), int(round(y))) for x, y in pts], fill=255)
    return np.array(im) > 0


def _draw_rock_poly(
    layer: np.ndarray,
    pts: list[tuple[float, float]],
    rock_pal: list[tuple[int, int, int, int]],
    *,
    bevel_top: bool = True,
    cracks: bool = False,
) -> np.ndarray:
    """Gambar bongkahan batu/es/basal datar bergaya 2D Flat (cahaya kiri-atas, bayangan kanan-bawah)."""
    h, w = layer.shape[:2]
    mask = _poly_mask(w, h, pts)
    if not mask.any():
        return mask
    ys, xs = np.nonzero(mask)
    x0, x1 = float(xs.min()), float(xs.max())
    y0, y1 = float(ys.min()), float(ys.max())
    dx = max(1.0, x1 - x0)
    dy = max(1.0, y1 - y0)

    yy, xx = np.mgrid[0:h, 0:w]
    nx = (xx - x0) / dx  # 0 kiri -> 1 kanan
    ny = (yy - y0) / dy  # 0 atas -> 1 bawah
    # Gradien planar miring kiri-atas -> kanan-bawah (cel-shading datar 3 nada bersih!)
    shade = nx * 0.44 + ny * 0.56

    col = np.zeros((h, w, 4), dtype=np.uint8)
    col[:] = rock_pal[2]
    col[shade < 0.34] = rock_pal[3]
    col[shade > 0.66] = rock_pal[1]
    col[shade > 0.84] = rock_pal[0]

    # Bevel sorotan 1-px tegas di bibir kiri-atas + celah bayangan 1-px di bibir bawah
    if bevel_top:
        top_edge = mask & ((~np.roll(mask, 1, axis=0)) | (~np.roll(mask, 1, axis=1)))
        bot_edge = mask & ((~np.roll(mask, -1, axis=0)) & (~np.roll(mask, -1, axis=1)))
        col[top_edge & (shade < 0.50)] = rock_pal[4]
        col[bot_edge & (shade > 0.55)] = rock_pal[0]

    layer[mask] = col[mask]

    if cracks and dx >= 6.0 and dy >= 6.0:
        # Celah retakan batu 1-px halus di sisi tengah-kanan
        cx_i = int(round((x0 + x1) * 0.54))
        cy_i = int(round((y0 + y1) * 0.46))
        for ox, oy in ((0, 0), (1, 1), (2, 1), (1, 2)):
            px_x, px_y = cx_i + ox, cy_i + oy
            if 0 <= px_x < w and 0 <= px_y < h and mask[px_y, px_x]:
                layer[px_y, px_x] = rock_pal[0]
    return mask


def _draw_crystal_spire(
    layer: np.ndarray,
    bx: float,
    by: float,
    angle_deg: float,  # 0 = tegak ke atas, negatif = miring kiri, positif = miring kanan
    length: float,
    half_w: float,
    c_pal: list[tuple[int, int, int, int]],
    glow_boost: int = 0,
) -> None:
    """Gambar pilar/duri kristal bersegi tajam dengan belahan sisi terang (kiri) & teduh (kanan)."""
    h, w = layer.shape[:2]
    rad = math.radians(angle_deg)
    ux, uy = math.sin(rad), -math.cos(rad)  # arah menuju puncak
    px, py = math.cos(rad), math.sin(rad)   # arah kanan tegak lurus

    tip = (bx + ux * length, by + uy * length)
    mid_l = (bx + ux * (length * 0.36) - px * half_w, by + uy * (length * 0.36) - py * half_w)
    mid_r = (bx + ux * (length * 0.36) + px * half_w, by + uy * (length * 0.36) + py * half_w)
    base_l = (bx - px * (half_w * 0.78), by - py * (half_w * 0.78))
    base_r = (bx + px * (half_w * 0.78), by + py * (half_w * 0.78))
    mid_c = (bx + ux * (length * 0.42), by + uy * (length * 0.42))

    # Sisi kanan (teduh) lalu sisi kiri (terang kena cahaya kiri-atas)
    right_m = _poly_mask(w, h, [base_r, mid_r, tip, mid_c, (bx, by)])
    left_m = _poly_mask(w, h, [base_l, mid_l, tip, mid_c, (bx, by)])
    hi_i = min(4, 3 + (1 if glow_boost >= 2 else 0))
    mid_i = min(4, 2 + (1 if glow_boost >= 2 else 0))
    sh_i = min(4, 1 + (1 if glow_boost >= 3 else 0))

    layer[right_m] = c_pal[sh_i]
    layer[left_m] = c_pal[mid_i]

    # Garis kilau punggungan kristal & ujung puncak terang
    steps = max(4, int(round(length)))
    for s in range(steps + 1):
        t = s / steps
        rx = int(round(bx + ux * length * t))
        ry = int(round(by + uy * length * t))
        if 0 <= rx < w and 0 <= ry < h:
            layer[ry, rx] = c_pal[4] if t > 0.65 or glow_boost >= 2 else c_pal[hi_i]


def _draw_moss_cap(layer: np.ndarray, mask: np.ndarray, moss_pal: list[tuple[int, int, int, int]]) -> None:
    """Tambahkan lapisan lumut organik 2–3 px pada tepi atas-kiri bongkahan Golem Batu."""
    if not mask.any():
        return
    ys, xs = np.nonzero(mask)
    y_min = int(ys.min())
    x_min, x_max = int(xs.min()), int(xs.max())
    h, w = mask.shape
    for x in range(x_min, x_min + int((x_max - x_min) * 0.78) + 1):
        col_ys = np.nonzero(mask[:, x])[0]
        if len(col_ys) == 0:
            continue
        yt = int(col_ys.min())
        if yt > y_min + 4:
            continue
        drop = 2 + ((x * 7) % 3)
        for dy_m in range(drop):
            yy = yt + dy_m
            if yy < h and mask[yy, x]:
                if dy_m == 0:
                    layer[yy, x] = moss_pal[3] if x < (x_min + x_max) // 2 else moss_pal[2]
                elif dy_m == 1:
                    layer[yy, x] = moss_pal[2] if x < (x_min + x_max) // 2 else moss_pal[1]
                else:
                    layer[yy, x] = moss_pal[1] if (x % 2 == 0) else moss_pal[0]


def _draw_snow_cap(layer: np.ndarray, mask: np.ndarray, snow_pal: list[tuple[int, int, int, int]]) -> None:
    """Tambahkan tudung salju putih renyah 2–3 px di puncak bahu/kepala Golem Es."""
    if not mask.any():
        return
    ys, xs = np.nonzero(mask)
    y_min = int(ys.min())
    x_min, x_max = int(xs.min()), int(xs.max())
    h, _ = mask.shape
    for x in range(x_min + 1, x_max):
        col_ys = np.nonzero(mask[:, x])[0]
        if len(col_ys) == 0:
            continue
        yt = int(col_ys.min())
        if yt > y_min + 4:
            continue
        drop = 2 + ((x * 5 + 1) % 2)
        for dy_s in range(drop):
            yy = yt + dy_s
            if yy < h and mask[yy, x]:
                if dy_s == 0:
                    layer[yy, x] = snow_pal[3]
                elif dy_s == 1:
                    layer[yy, x] = snow_pal[2] if x < (x_min + x_max) // 2 + 2 else snow_pal[1]
                else:
                    layer[yy, x] = snow_pal[0]


def _boulder_pts(cx: float, cy: float, rx: float, ry: float, angular: bool = False) -> list[tuple[float, float]]:
    if angular:
        # Bentuk prisma gletser tajam bersegi 8 untuk Golem Es
        return [
            (cx - rx * 0.65, cy - ry),
            (cx + rx * 0.55, cy - ry * 0.95),
            (cx + rx, cy - ry * 0.25),
            (cx + rx * 0.82, cy + ry * 0.72),
            (cx + rx * 0.25, cy + ry),
            (cx - rx * 0.55, cy + ry * 0.92),
            (cx - rx, cy + ry * 0.20),
            (cx - rx * 0.92, cy - ry * 0.55),
        ]
    # Bentuk bongkahan batu kokoh asimetris untuk Golem Batu & Bos Basal
    return [
        (cx - rx * 0.72, cy - ry * 0.92),
        (cx - rx * 0.10, cy - ry),
        (cx + rx * 0.68, cy - ry * 0.85),
        (cx + rx, cy - ry * 0.15),
        (cx + rx * 0.88, cy + ry * 0.72),
        (cx + rx * 0.30, cy + ry),
        (cx - rx * 0.45, cy + ry * 0.96),
        (cx - rx * 0.96, cy + ry * 0.45),
        (cx - rx, cy - ry * 0.30),
    ]


def _draw_arm(
    w: int,
    h: int,
    sh_x: float,
    sh_y: float,
    hand_x: float,
    hand_y: float,
    sc: float,
    variant: str,
    th: dict,
    *,
    is_front: bool,
    glow_boost: int,
) -> np.ndarray:
    """Gambar 1 lengan batu/es/basal (lengan atas + tinju raksasa) pada layer terpisah untuk outline internal 1-px."""
    layer = np.zeros((h, w, 4), dtype=np.uint8)
    rock = th["rock"]
    ang = variant == "golemi"

    # Siku sedikit membengkok ke luar-belakang agar siluet lengan bertenaga
    mid_x = (sh_x + hand_x) * 0.5 + (-2.0 if is_front else 1.5) * sc
    mid_y = (sh_y + hand_y) * 0.5 + 1.5 * sc

    # Lengan atas penghubung bahu -> siku
    dx1, dy1 = mid_x - sh_x, mid_y - sh_y
    ln1 = max(1.0, math.hypot(dx1, dy1))
    px1, py1 = -dy1 / ln1, dx1 / ln1
    r_up = (3.4 if variant != "golemk" else 3.8) * sc
    up_pts = [
        (sh_x - px1 * r_up, sh_y - py1 * r_up),
        (sh_x + px1 * r_up, sh_y + py1 * r_up),
        (mid_x + px1 * (r_up * 0.9), mid_y + py1 * (r_up * 0.9)),
        (mid_x - px1 * (r_up * 0.9), mid_y - py1 * (r_up * 0.9)),
    ]
    _draw_rock_poly(layer, up_pts, rock, bevel_top=is_front)

    # Tinju raksasa (forearm + gauntlet!)
    fx = hand_x
    fy = hand_y
    f_rx = (5.4 if variant != "golemk" else 6.0) * sc
    f_ry = (5.2 if variant != "golemk" else 5.8) * sc
    fist_pts = _boulder_pts(fx, fy, f_rx, f_ry, angular=ang)
    f_mask = _draw_rock_poly(layer, fist_pts, rock, bevel_top=True, cracks=(variant != "golemi"))

    # Detail khas tinju per varian!
    if variant == "golem" and is_front:
        # Celah jari-jari tinju batu
        for ky in (-1, 1):
            _px(layer, int(round(fx + f_rx * 0.35)), int(round(fy + ky * 2.0 * sc)), rock[0])
            _px(layer, int(round(fx + f_rx * 0.55)), int(round(fy + ky * 2.0 * sc)), rock[0])
    elif variant == "golemi":
        # Duri es kecil di punggung buku jari tinju Golem Es
        _draw_crystal_spire(layer, fx + f_rx * 0.2, fy - f_ry * 0.55, 22 if is_front else 32, 4.5 * sc, 1.8 * sc, th["crys"], glow_boost)
    elif variant == "golemk":
        # Gelang rune emas tempa melingkari pergelangan tinju raksasa Bos!
        gold = th["gold"]
        wy = int(round((mid_y + fy) * 0.52))
        wx = int(round((mid_x + fx) * 0.52))
        for oy in range(-1, 2):
            for ox in range(-int(round(3.6 * sc)), int(round(3.6 * sc)) + 1):
                xx, yy = wx + ox, wy + oy
                if 0 <= xx < w and 0 <= yy < h and layer[yy, xx, 3] > 0:
                    layer[yy, xx] = gold[3 if oy == -1 else (2 if oy == 0 else 1)]
        # Titik kilau rune emas pada punggung tinju
        if f_mask.any():
            gx_i, gy_i = int(round(fx)), int(round(fy - 0.8 * sc))
            for ox, oy in ((0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)):
                _px(layer, gx_i + ox, gy_i + oy, gold[4 if glow_boost >= 2 else 3])

    return _outline_layer(layer, th["ink"])


def _draw_golem_frame(
    variant: str,
    *,
    body_dx: float = 0.0,
    body_dy: float = 0.0,
    leg_l_dy: float = 0.0,
    leg_r_dy: float = 0.0,
    leg_stride: float = 0.0,
    arm_pose: str = "idle",      # "idle" | "walk_a" | "walk_b" | "wind1" | "wind2" | "wind3" | "wind4" | "slam1" | "slam2" | "slam3" | "hurt" | "roar"
    glow_boost: int = 0,         # 0 normal, 1 hangat, 2 kuat, 3 puncak
    impact_fx: int = 0,          # 0 tidak ada, 1 tumbuk keras, 2 sebaran serpihan
    hurt_crack: bool = False,
) -> Image.Image:
    th = THEMES[variant]
    w, h = th["cw"], th["ch"]
    sc = float(th["scale"])
    ink = th["ink"]
    rock = th["rock"]
    glow = th["glow"]
    ang = variant == "golemi"

    foot_y = float(th["foot_y"])
    cx = w * 0.48 + body_dx * sc
    pelvis_y = foot_y - 12.0 * sc + body_dy * sc
    torso_y = foot_y - 23.0 * sc + body_dy * sc
    head_y = foot_y - 34.0 * sc + body_dy * sc

    # Koordinat bahu & target tinju kiri (dekat/belakang-kiri) & kanan (depan-kanan menghadap target)
    sh_back_x, sh_back_y = cx + 10.5 * sc, torso_y - 5.0 * sc
    sh_front_x, sh_front_y = cx - 10.5 * sc, torso_y - 4.5 * sc

    if arm_pose == "idle":
        hb_x, hb_y = cx + 14.0 * sc, foot_y - 10.5 * sc + body_dy * sc * 0.6
        hf_x, hf_y = cx - 12.0 * sc, foot_y - 9.5 * sc + body_dy * sc * 0.6
    elif arm_pose == "walk_a":
        hb_x, hb_y = cx + 16.5 * sc, foot_y - 13.5 * sc
        hf_x, hf_y = cx - 14.5 * sc, foot_y - 9.0 * sc
    elif arm_pose == "walk_b":
        hb_x, hb_y = cx + 11.5 * sc, foot_y - 9.0 * sc
        hf_x, hf_y = cx - 8.5 * sc, foot_y - 13.5 * sc
    elif arm_pose == "wind1":
        hb_x, hb_y = cx + 14.5 * sc, torso_y - 3.5 * sc
        hf_x, hf_y = cx - 13.5 * sc, torso_y - 4.0 * sc
    elif arm_pose == "wind2":
        hb_x, hb_y = cx + 13.8 * sc, head_y - 0.5 * sc
        hf_x, hf_y = cx - 13.2 * sc, head_y - 1.5 * sc
    elif arm_pose == "wind3":
        hb_x, hb_y = cx + 12.8 * sc, head_y - 4.5 * sc
        hf_x, hf_y = cx - 12.5 * sc, head_y - 5.5 * sc
    elif arm_pose == "wind4":
        hb_x, hb_y = cx + 12.0 * sc, head_y - 6.2 * sc
        hf_x, hf_y = cx - 11.8 * sc, head_y - 7.0 * sc
    elif arm_pose == "slam1":
        hb_x, hb_y = cx + 15.8 * sc, foot_y - 4.6 * sc
        hf_x, hf_y = cx + 3.2 * sc, foot_y - 4.2 * sc
    elif arm_pose == "slam2":
        hb_x, hb_y = cx + 16.5 * sc, foot_y - 4.4 * sc
        hf_x, hf_y = cx + 4.0 * sc, foot_y - 4.0 * sc
    elif arm_pose == "slam3":
        hb_x, hb_y = cx + 14.8 * sc, foot_y - 9.2 * sc
        hf_x, hf_y = cx - 4.5 * sc, foot_y - 9.0 * sc
    elif arm_pose == "hurt":
        hb_x, hb_y = cx + 15.0 * sc, torso_y - 2.5 * sc
        hf_x, hf_y = cx - 14.2 * sc, torso_y - 3.0 * sc
    elif arm_pose == "roar":
        hb_x, hb_y = cx + 15.2 * sc, head_y - 1.5 * sc
        hf_x, hf_y = cx - 14.0 * sc, head_y - 2.5 * sc
    else:
        hb_x, hb_y = cx + 13.5 * sc, foot_y - 10.5 * sc
        hf_x, hf_y = cx - 11.5 * sc, foot_y - 9.5 * sc

    # Jaga koordinat tangan agar tidak pernah melewati batas tepi sel
    pad_lim = 7.6 * sc
    hb_x = max(pad_lim, min(w - pad_lim - 1.0, hb_x))
    hf_x = max(pad_lim, min(w - pad_lim - 1.0, hf_x))
    hb_y = max(pad_lim + 1.0, min(foot_y - 4.2 * sc, hb_y))
    hf_y = max(pad_lim + 1.0, min(foot_y - 4.2 * sc, hf_y))

    canvas = np.zeros((h, w, 4), dtype=np.uint8)

    # 1. LENGAN BELAKANG (kanan jauh)
    back_arm = _draw_arm(w, h, sh_back_x, sh_back_y, hb_x, hb_y, sc, variant, th, is_front=False, glow_boost=glow_boost)
    _blit(canvas, back_arm)

    # 2. KAKI BELAKANG & KAKI DEPAN (tiang batu kokoh berjarak bersih agar siluet kuda-kuda mantap!)
    for leg_side, l_dx, l_dy in (("back", 6.4 + leg_stride, leg_r_dy), ("front", -6.0 - leg_stride, leg_l_dy)):
        leg_l = np.zeros((h, w, 4), dtype=np.uint8)
        lx = cx + l_dx * sc
        ly_bot = foot_y + l_dy * sc
        ly_top = pelvis_y + 2.2 * sc
        l_pts = [
            (lx - 3.7 * sc, ly_top),
            (lx + 3.7 * sc, ly_top),
            (lx + 4.5 * sc, ly_bot - 1.5 * sc),
            (lx + 3.8 * sc, ly_bot),
            (lx - 4.1 * sc, ly_bot),
            (lx - 4.4 * sc, ly_bot - 2.0 * sc),
        ]
        _draw_rock_poly(leg_l, l_pts, rock, bevel_top=(leg_side == "front"))
        if variant == "golemk":
            # Pelindung lutut/gelang emas di kaki Bos
            gold = th["gold"]
            ky = int(round((ly_top + ly_bot) * 0.52))
            for ox in range(-int(round(3.4 * sc)), int(round(3.4 * sc)) + 1):
                xx = int(round(lx)) + ox
                if 0 <= xx < w and 0 <= ky < h and leg_l[ky, xx, 3] > 0:
                    leg_l[ky, xx] = gold[3]
                    if ky + 1 < h and leg_l[ky + 1, xx, 3] > 0:
                        leg_l[ky + 1, xx] = gold[1]
        _blit(canvas, _outline_layer(leg_l, ink))

    # 3. PINGGUL & BADAN UTAMA (TORSO BONGKAHAN BESAR)
    torso_l = np.zeros((h, w, 4), dtype=np.uint8)
    # Pinggul menyempit sedikit (V-taper gagah)
    pelv_pts = _boulder_pts(cx, pelvis_y, 8.8 * sc, 5.2 * sc, angular=ang)
    _draw_rock_poly(torso_l, pelv_pts, rock, bevel_top=False)
    # Dada lebar bongkahan besar
    chest_rx = (13.2 if variant != "golemk" else 14.0) * sc
    chest_ry = (10.2 if variant != "golemk" else 10.6) * sc
    chest_pts = _boulder_pts(cx, torso_y, chest_rx, chest_ry, angular=ang)
    chest_m = _draw_rock_poly(torso_l, chest_pts, rock, bevel_top=True, cracks=(variant != "golemi"))

    # Inti dada & ukiran khas per varian!
    core_x = int(round(cx + 1.5 * sc))
    core_y = int(round(torso_y + 1.2 * sc))
    if variant == "golem":
        # Celah retakan bara amber menyala vertikal/Y di dada Golem Batu
        c_hi = glow[3 if glow_boost >= 2 else 2]
        c_md = glow[2 if glow_boost >= 1 else 1]
        c_lo = glow[0]
        for oy in range(-3, 5):
            _px(torso_l, core_x, core_y + oy, c_hi if abs(oy) <= 1 else c_md)
            _px(torso_l, core_x - 1, core_y + oy, c_md if abs(oy) <= 2 else c_lo)
        # Cabang retak bara kiri & kanan atas
        for sgn in (-1, 1):
            _px(torso_l, core_x + sgn * 2, core_y - 2, c_md)
            _px(torso_l, core_x + sgn * 3, core_y - 3, c_lo)
            _px(torso_l, core_x + sgn * 2, core_y + 2, c_lo)
        _draw_moss_cap(torso_l, chest_m, th["accent"])

    elif variant == "golemi":
        # Inti berlian kristal sian berpendar terang di dada Golem Es!
        rad_c = 3 if glow_boost < 2 else 4
        for oy in range(-rad_c, rad_c + 1):
            for ox in range(-rad_c, rad_c + 1):
                d = abs(ox) + abs(oy)
                if d <= rad_c:
                    col_g = glow[3] if d <= 1 else (glow[2] if d <= 2 else (glow[1] if d <= 3 else glow[0]))
                    _px(torso_l, core_x + ox, core_y + oy, col_g)
        _draw_snow_cap(torso_l, chest_m, th["snow"])

    elif variant == "golemk":
        # Urat rune emas terukir di seluruh dada basal + Inti Kristal Emas Raksasa berdenyut!
        gold = th["gold"]
        # Bingkai & kanal rune emas menyambung dari inti ke kedua bahu & pinggul
        for sgn in (-1, 1):
            for t_i in range(2, int(round(10 * sc))):
                rx = core_x + sgn * t_i
                ry = core_y - int(round(t_i * 0.42))
                if 0 <= rx < w and 0 <= ry < h and chest_m[ry, rx]:
                    torso_l[ry, rx] = gold[4 if glow_boost >= 2 else 2]
                    if ry + 1 < h and chest_m[ry + 1, rx]:
                        torso_l[ry + 1, rx] = gold[1]
        # Sabuk gesper rune emas di pinggang Bos
        belt_y = int(round(pelvis_y - 1.2 * sc))
        for ox in range(-int(round(6.5 * sc)), int(round(6.6 * sc))):
            xx = int(round(cx)) + ox
            if 0 <= xx < w and 0 <= belt_y < h and torso_l[belt_y, xx, 3] > 0:
                torso_l[belt_y, xx] = gold[3 if abs(ox) <= 2 else 2]
                if belt_y + 1 < h and torso_l[belt_y + 1, xx, 3] > 0:
                    torso_l[belt_y + 1, xx] = gold[1]
        # Inti kristal emas oktagonal besar
        rad_k = int(round((4.2 if glow_boost < 2 else 5.0) * sc))
        for oy in range(-rad_k, rad_k + 1):
            for ox in range(-rad_k, rad_k + 1):
                d = abs(ox) + abs(oy)
                if d <= rad_k + 1:
                    if d >= rad_k:
                        col_k = gold[1]
                    elif d >= rad_k - 1:
                        col_k = glow[1]
                    elif d >= rad_k - 3:
                        col_k = glow[2]
                    else:
                        col_k = glow[3]
                    _px(torso_l, core_x + ox, core_y + oy, col_k)

    # Kilau retak saat hurt!
    if hurt_crack:
        for ox, oy in ((-4, -2), (-2, -1), (0, 0), (2, 1), (3, -2), (-1, 2)):
            _px(torso_l, core_x + ox, core_y + oy, glow[3])

    _blit(canvas, _outline_layer(torso_l, ink))

    # 4. PELINDUNG BAHU & KLASTER KRISTAL / LUMUT PUNDAK (terpasang permanen di bahu pada SEMUA 24 frame!)
    sh_layer = np.zeros((h, w, 4), dtype=np.uint8)
    if variant == "golem":
        # Bongkahan bahu kiri ekstra besar berlumut (asimetris alami!) + bongkahan bahu kanan
        m_sh_l = _draw_rock_poly(sh_layer, _boulder_pts(sh_front_x - 0.5 * sc, sh_front_y - 1.5 * sc, 6.2 * sc, 5.4 * sc), rock, bevel_top=True, cracks=True)
        _draw_moss_cap(sh_layer, m_sh_l, th["accent"])
        m_sh_r = _draw_rock_poly(sh_layer, _boulder_pts(sh_back_x + 0.5 * sc, sh_back_y - 0.5 * sc, 5.0 * sc, 4.4 * sc), rock, bevel_top=True)
        _draw_moss_cap(sh_layer, m_sh_r, th["accent"])
    elif variant == "golemi":
        # Bahu es bertudung salju + 3 KLASTER KRISTAL ES RUNCING ASIMETRIS menjulang (0 lumut, 0 panah!)
        _draw_crystal_spire(sh_layer, sh_front_x - 2.5 * sc, sh_front_y - 2.0 * sc, -28, 10.5 * sc, 2.7 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(sh_layer, sh_front_x + 1.5 * sc, sh_front_y - 3.5 * sc, -10, 8.0 * sc, 2.2 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(sh_layer, sh_back_x + 2.0 * sc, sh_back_y - 2.5 * sc, 26, 9.5 * sc, 2.5 * sc, th["crys"], glow_boost)
        m_sh_l = _draw_rock_poly(sh_layer, _boulder_pts(sh_front_x, sh_front_y, 5.6 * sc, 4.4 * sc, angular=True), rock, bevel_top=True)
        _draw_snow_cap(sh_layer, m_sh_l, th["snow"])
        m_sh_r = _draw_rock_poly(sh_layer, _boulder_pts(sh_back_x, sh_back_y, 4.8 * sc, 4.0 * sc, angular=True), rock, bevel_top=True)
        _draw_snow_cap(sh_layer, m_sh_r, th["snow"])
    elif variant == "golemk":
        # Pilar kristal emas-amber megah menjulang di KEDUA bahu Bos + lempeng bahu basal berbingkai emas!
        _draw_crystal_spire(sh_layer, sh_front_x - 2.2 * sc, sh_front_y - 3.0 * sc, -24, 12.0 * sc, 3.2 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(sh_layer, sh_front_x + 2.0 * sc, sh_front_y - 4.0 * sc, -8, 8.5 * sc, 2.4 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(sh_layer, sh_back_x + 2.2 * sc, sh_back_y - 3.0 * sc, 24, 11.5 * sc, 3.1 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(sh_layer, sh_back_x - 1.5 * sc, sh_back_y - 4.0 * sc, 8, 8.0 * sc, 2.2 * sc, th["crys"], glow_boost)
        for sx_p, sy_p in ((sh_front_x, sh_front_y), (sh_back_x, sh_back_y)):
            pm = _draw_rock_poly(sh_layer, _boulder_pts(sx_p, sy_p, 6.2 * sc, 4.8 * sc), rock, bevel_top=True)
            # Lis emas di tepi bawah pelindung bahu
            if pm.any():
                ys_p, xs_p = np.nonzero(pm)
                yb_p = int(ys_p.max())
                for x_p in range(int(xs_p.min()) + 1, int(xs_p.max())):
                    if pm[yb_p - 1, x_p]:
                        sh_layer[yb_p - 1, x_p] = th["gold"][3]
    _blit(canvas, _outline_layer(sh_layer, ink))

    # 5. KEPALA & MATA MENYALA (plus Mahkota Kristal Emas khusus Bos Golem Purba!)
    head_l = np.zeros((h, w, 4), dtype=np.uint8)
    hx = cx + 1.2 * sc
    hy = head_y
    if variant == "golemk":
        # Mahkota 3 pilar kristal emas purba di puncak kepala Bos!
        _draw_crystal_spire(head_l, hx - 3.2 * sc, hy - 3.5 * sc, -18, 7.5 * sc, 2.0 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(head_l, hx + 0.2 * sc, hy - 4.2 * sc, 0, 9.8 * sc, 2.5 * sc, th["crys"], glow_boost)
        _draw_crystal_spire(head_l, hx + 3.4 * sc, hy - 3.5 * sc, 18, 7.2 * sc, 2.0 * sc, th["crys"], glow_boost)

    h_rx = (5.8 if variant != "golemk" else 6.4) * sc
    h_ry = (5.0 if variant != "golemk" else 5.4) * sc
    h_mask = _draw_rock_poly(head_l, _boulder_pts(hx, hy, h_rx, h_ry, angular=ang), rock, bevel_top=True)
    if variant == "golem":
        _draw_moss_cap(head_l, h_mask, th["accent"])
    elif variant == "golemi":
        _draw_snow_cap(head_l, h_mask, th["snow"])
    elif variant == "golemk":
        # Lis dahi emas di atas visor mata Bos
        brow_y = int(round(hy - 1.4 * sc))
        for ox in range(-int(round(4.2 * sc)), int(round(4.6 * sc)) + 1):
            xx = int(round(hx)) + ox
            if 0 <= xx < w and 0 <= brow_y < h and h_mask[brow_y, xx]:
                head_l[brow_y, xx] = th["gold"][3]

    # Visor celah mata gelap 2-px + 2 mata elemental menyala tegas (terbaca jelas pada ketiga varian!)
    vy = int(round(hy + 0.2 * sc))
    vx0 = int(round(hx - 2.8 * sc))
    vx1 = int(round(hx + 4.4 * sc))
    for xx in range(vx0, vx1 + 1):
        _px(head_l, xx, vy, ink)
        _px(head_l, xx, vy + 1, ink)
    eye_hi = glow[3]
    eye_md = glow[2 if glow_boost >= 1 else 1]
    ex_l = int(round(hx - 1.4 * sc))
    ex_r = int(round(hx + 2.4 * sc))
    for ex in (ex_l, ex_r):
        _px(head_l, ex, vy, eye_hi)
        _px(head_l, ex + 1, vy, eye_md)
        _px(head_l, ex, vy + 1, eye_md)
        _px(head_l, ex + 1, vy + 1, eye_hi if glow_boost >= 1 else eye_md)
    _blit(canvas, _outline_layer(head_l, ink))

    # 6. LENGAN DEPAN (kiri-depan raksasa di latar depan!)
    front_arm = _draw_arm(w, h, sh_front_x, sh_front_y, hf_x, hf_y, sc, variant, th, is_front=True, glow_boost=glow_boost)
    _blit(canvas, front_arm)

    # 7. EFEK PERCIKAN SERPIHAN TUMBUKAN BERBOBOT 2x2 (khusus R3:atk f0-f1 saat tinju menghantam tanah!)
    if impact_fx >= 1:
        fx_l = np.zeros((h, w, 4), dtype=np.uint8)
        sh_pal = th["shard"]
        ix = min(w - 9, int(round(hb_x + 2.0 * sc)))
        iy = int(round(foot_y - 2.0))
        chunks = (
            [(-4, -3, 2, 2), (-1, -7, 3, 2), (2, -5, 3, 2), (4, -2, 2, 2), (-6, -1, 1, 1)]
            if impact_fx == 1
            else [(-5, -6, 2, 2), (-1, -10, 3, 2), (3, -8, 3, 2), (5, -4, 2, 1), (-3, -2, 1, 1)]
        )
        for ox, oy, ci, sz in chunks:
            bx_i = max(2, min(w - 4, ix + int(round(ox * sc * 0.72))))
            by_i = max(2, min(h - 4, iy + int(round(oy * sc * 0.72))))
            for dy_c in range(sz):
                for dx_c in range(sz):
                    _px(fx_l, bx_i + dx_c, by_i + dy_c, sh_pal[ci if (dx_c + dy_c == 0) else max(0, ci - 1)])
        _blit(canvas, _outline_layer(fx_l, ink))

    return Image.fromarray(canvas, mode="RGBA")


def build_variant_sheet(variant: str) -> Image.Image:
    th = THEMES[variant]
    cw, ch = th["cw"], th["ch"]
    sheet = Image.new("RGBA", (cw * COLS, ch * ROWS), (0, 0, 0, 0))

    specs: list[list[dict]] = [
        # R0: idle — napas berat & denyut pendar inti
        [
            {"body_dy": 0.0,  "arm_pose": "idle", "glow_boost": 0},
            {"body_dy": -1.0, "arm_pose": "idle", "glow_boost": 1},
            {"body_dy": -1.5, "arm_pose": "idle", "glow_boost": 2},
            {"body_dy": -0.5, "arm_pose": "idle", "glow_boost": 1},
        ],
        # R1: move — langkah berat bergantian
        [
            {"body_dy": -1.0, "leg_l_dy": -2.6, "leg_r_dy": 0.0,  "leg_stride": 1.8,  "arm_pose": "walk_a", "glow_boost": 0},
            {"body_dy": 0.8,  "leg_l_dy": 0.0,  "leg_r_dy": 0.0,  "leg_stride": 0.5,  "arm_pose": "idle",   "glow_boost": 1},
            {"body_dy": -1.0, "leg_l_dy": 0.0,  "leg_r_dy": -2.6, "leg_stride": -1.8, "arm_pose": "walk_b", "glow_boost": 0},
            {"body_dy": 0.8,  "leg_l_dy": 0.0,  "leg_r_dy": 0.0,  "leg_stride": -0.5, "arm_pose": "idle",   "glow_boost": 1},
        ],
        # R2: wind — telegraf angkat kedua tinju tinggi + inti berpendar makin terang!
        [
            {"body_dx": -1.0, "body_dy": 0.5,  "arm_pose": "wind1", "glow_boost": 1},
            {"body_dx": -1.8, "body_dy": 0.0,  "arm_pose": "wind2", "glow_boost": 2},
            {"body_dx": -2.4, "body_dy": -0.5, "arm_pose": "wind3", "glow_boost": 2},
            {"body_dx": -2.8, "body_dy": -0.8, "arm_pose": "wind4", "glow_boost": 3},
        ],
        # R3: atk — bantingan keras kedua tinju ke kanan-bawah (badan menukik + serpihan tebal!)
        [
            {"body_dx": 3.4, "body_dy": 4.2, "leg_stride": 1.6, "arm_pose": "slam1", "glow_boost": 3, "impact_fx": 1},
            {"body_dx": 4.0, "body_dy": 4.6, "leg_stride": 1.8, "arm_pose": "slam2", "glow_boost": 2, "impact_fx": 2},
            {"body_dx": 1.8, "body_dy": 1.6, "leg_stride": 0.8, "arm_pose": "slam3", "glow_boost": 1},
            {"body_dx": 0.4, "body_dy": 0.0, "leg_stride": 0.0, "arm_pose": "idle",  "glow_boost": 0},
        ],
        # R4: hurt — terhentak mundur + kilau retak singkat
        [
            {"body_dx": -2.8, "body_dy": -1.0, "arm_pose": "hurt", "glow_boost": 2, "hurt_crack": True},
            {"body_dx": -1.8, "body_dy": -0.5, "arm_pose": "hurt", "glow_boost": 1, "hurt_crack": True},
            {"body_dx": -0.8, "body_dy": 0.0,  "arm_pose": "idle", "glow_boost": 0},
            {"body_dx": 0.0,  "body_dy": 0.0,  "arm_pose": "idle", "glow_boost": 0},
        ],
        # R5: alert — kebangkitan & auman kristal memuncak
        [
            {"body_dy": 1.8,  "arm_pose": "idle",  "glow_boost": 1},
            {"body_dy": -1.0, "arm_pose": "wind2", "glow_boost": 2},
            {"body_dy": -2.2, "arm_pose": "roar",  "glow_boost": 3},
            {"body_dy": 0.0,  "arm_pose": "wind1", "glow_boost": 2},
        ],
    ]

    for r, row_specs in enumerate(specs):
        for c, kw in enumerate(row_specs):
            frame = _draw_golem_frame(variant, **kw)
            arr = np.array(frame)
            solid = arr[..., 3] > 0
            assert solid.any(), f"{variant} cell ({r},{c}) kosong!"
            pure_black = solid & (arr[..., 0] == 0) & (arr[..., 1] == 0) & (arr[..., 2] == 0)
            assert not pure_black.any(), f"{variant} cell ({r},{c}) mengandung #000000!"
            ys, xs = np.nonzero(solid)
            assert ys.min() >= 1 and xs.min() >= 1 and xs.max() <= cw - 2, (
                f"{variant} cell ({r},{c}) menyentuh tepi sel: y=[{ys.min()}..{ys.max()}], x=[{xs.min()}..{xs.max()}] (sel {cw}x{ch})"
            )
            sheet.paste(frame, (c * cw, r * ch))

    f0_arr = np.array(sheet.crop((0, 0, cw, ch)))
    ys0, xs0 = np.nonzero(f0_arr[..., 3] > 0)
    print(
        f"SAVED {th['out']} ({sheet.width}x{sheet.height}, sel {cw}x{ch}, "
        f"f0 visual={int(xs0.max()-xs0.min()+1)}x{int(ys0.max()-ys0.min()+1)} feet_y={int(ys0.max())}, 0 #000000, 24 cells ok)"
    )
    th["out"].parent.mkdir(parents=True, exist_ok=True)
    sheet.save(th["out"], format="PNG", optimize=True, compress_level=9)
    return sheet


def render_compare_preview(sheets: dict[str, Image.Image], out_path: Path) -> None:
    """Buat Panel 1 (2x nearest): perbandingan penuh 3 lembar 6x4 Golem berdampingan untuk cek siluet & hierarki 1:1."""
    gap = 12
    pad_top = 20
    lbl_w = 46
    total_w = lbl_w + sheets["golem"].width + gap + sheets["golemi"].width + gap + sheets["golemk"].width + 8
    total_h = pad_top + sheets["golemk"].height + 8
    canvas = Image.new("RGBA", (total_w, total_h), (34, 38, 50, 255))
    draw = ImageDraw.Draw(canvas)

    row_names = ["idle", "move", "wind", "atk", "hurt", "alert"]
    x_cur = lbl_w
    for name, title in (
        ("golem",  "esh_golem (56x54)"),
        ("golemi", "esh_golemi (56x54)"),
        ("golemk", "BOSS: esh_golemk (76x72 1:1)"),
    ):
        sh = sheets[name]
        cw, ch = THEMES[name]["cw"], THEMES[name]["ch"]
        fy = THEMES[name]["foot_y"]
        draw.text((x_cur + 4, 4), title, fill=(246, 238, 212, 255))
        for r in range(ROWS):
            y0 = pad_top + r * ch
            draw.line([(x_cur, y0), (x_cur + sh.width, y0)], fill=(22, 24, 34, 255))
            draw.line([(x_cur, y0 + fy), (x_cur + sh.width, y0 + fy)], fill=(76, 92, 82, 255))
            if name == "golem":
                draw.text((4, y0 + ch // 2 - 5), f"R{r}:{row_names[r]}", fill=(190, 198, 214, 255))
        for c in range(COLS + 1):
            draw.line([(x_cur + c * cw, pad_top), (x_cur + c * cw, pad_top + sh.height)], fill=(22, 24, 34, 255))
        canvas.paste(sh, (x_cur, pad_top), sh)
        x_cur += sh.width + gap

    out_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.resize((canvas.width * 2, canvas.height * 2), Image.Resampling.NEAREST).save(out_path)
    print(f"SAVED COMPARE PREVIEW {out_path} ({canvas.width * 2}x{canvas.height * 2})")


def main() -> None:
    sheets = {v: build_variant_sheet(v) for v in ("golem", "golemi", "golemk")}
    if "--preview" in sys.argv:
        p = Path(sys.argv[sys.argv.index("--preview") + 1])
        render_compare_preview(sheets, p)


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Renderer piksel 2D Flat Cel-Shading + Garis Tinta Internal 1 px + Skala Dunia Native (`0.80x`)
bersama untuk seluruh generator skin PixelKitRig (33 skin: inti, regional, kesatria, penyihir, pengelana).

Keunggulan arsitektur skala seragam (`world_scale = 0.80` terhadap bidang tanah `z0 = 0.5`):
- Seluruh bentuk `build_shapes` (termasuk topi, jambul, gesper, kerah bulu, sabuk) dan lapisan kain
  (jubah, rok, mantel) tetap dihitung di ruang model `1.0x` asli, lalu diskalakan seragam terhadap `z0=0.5`
  tepat saat proyeksi sehingga proporsi topi/jubah/gesper 100% presisi dan kaki selalu menapak di `feet_y = 72`.
- Shading bola 5-tingkat Lambertian diganti cel-shading 2D datar (2–3 warna) + garis tinta internal 1 px
  sehingga selaras penuh dengan seni piksel 2D peta, sumur, rumah, dan `bandit2/ref.jpg`.
"""
from __future__ import annotations

import json
import sys
import tempfile
import zipfile
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
WORLD_SCALE: float = 0.80
GROUND_Z0: float = 0.5

SKIN_MATS: set[str] = {"skin", "skin_tan", "skin_bandit"}
METAL_MATS: set[str] = {"steel", "dark_steel", "gold", "buckle", "copper", "silver", "trim"}
INK_COL: np.ndarray = np.array([28, 20, 32], dtype=np.uint8)

PART_GROUP: dict[str, int] = {
    "head": 1, "hat": 2, "torso": 3, "pelvis": 4,
    "upper_arm_l": 5, "forearm_l": 5, "hand_l": 5,
    "upper_arm_r": 6, "forearm_r": 6, "hand_r": 6,
    "thigh_l": 7, "lower_leg_l": 7, "foot_l": 7,
    "thigh_r": 8, "lower_leg_r": 8, "foot_r": 8,
}


def scale_pt_world(pt: np.ndarray, world_scale: float = WORLD_SCALE, z0: float = GROUND_Z0) -> np.ndarray:
    """Skalakan satu titik 3D terhadap bidang tanah `z0 = 0.5`."""
    if abs(world_scale - 1.0) < 1e-4:
        return pt
    return np.array([pt[0] * world_scale, pt[1] * world_scale, (pt[2] - z0) * world_scale + z0], dtype=float)


class ScaledCam:
    """Pembungkus ringan `base.Camera` agar rasterizer kain (cape/robe/skirt) otomatis terproyeksi di `world_scale`."""

    def __init__(self, cam, world_scale: float = WORLD_SCALE, z0: float = GROUND_Z0) -> None:
        self._cam = cam
        self.world_scale = world_scale
        self.z0 = z0
        self.angle = cam.angle
        self.right = cam.right
        self.near = cam.near * world_scale
        self.M = cam.M * world_scale
        self._z_off = np.array([0.0, 0.0, z0 * (1.0 - world_scale)], dtype=float)
        self.origin_shift = cam.M[:2] @ self._z_off
        self.depth_shift = float(cam.near @ self._z_off)

    def project(self, pt: np.ndarray) -> tuple[float, float]:
        return self._cam.project(scale_pt_world(pt, self.world_scale, self.z0))


def make_scaled_base_proxy(base_mod, cam_scaled: ScaledCam):
    """Proxy `base_mod` dengan `ORIGIN` bergeser `origin_shift` untuk fungsi kain lama tanpa ubah rumusnya."""

    class _BaseProxy:
        W = base_mod.W
        H = base_mod.H
        PARTS = base_mod.PARTS
        ORIGIN = base_mod.ORIGIN + cam_scaled.origin_shift

    return _BaseProxy


def downscale_head_crisp(tile: np.ndarray, scale: float = WORLD_SCALE) -> tuple[np.ndarray, float]:
    """Perkecil sprite kepala 2D secara nearest-neighbor sambil menjaga piksel mata gelap tetap tajam."""
    if scale >= 0.98:
        return tile, 1.0
    hh, ww = tile.shape[:2]
    nh = max(12, int(round(hh * scale)))
    nw = max(12, int(round(ww * scale)))
    ys = np.clip(np.round((np.arange(nh) + 0.5) * (hh / nh) - 0.5).astype(int), 0, hh - 1)
    xs = np.clip(np.round((np.arange(nw) + 0.5) * (ww / nw) - 0.5).astype(int), 0, ww - 1)
    out = tile[np.ix_(ys, xs)].copy()
    alpha = tile[..., 3] > 0
    luma = 0.299 * tile[..., 0] + 0.587 * tile[..., 1] + 0.114 * tile[..., 2]
    skin = alpha & (tile[..., 0] >= 155)
    for y in range(6, hh - 2):
        for x in range(2, ww - 2):
            if alpha[y, x] and luma[y, x] < 55 and (skin[y, x - 1] or skin[y, x + 1]):
                ty = min(nh - 1, int(round((y + 0.5) * (nh / hh) - 0.5)))
                tx = min(nw - 1, int(round((x + 0.5) * (nw / ww) - 0.5)))
                if out[ty, tx, 3] > 0 and out[ty, tx, 0] >= 140:
                    out[ty, tx] = tile[y, x]
    return out, (nh / hh)


def bandit_head_small(angle: float, pal: dict[str, np.ndarray]) -> np.ndarray:
    """Kepala bertudung merah + mata tajam + masker arang hitam buatan tangan untuk skala 0.80x (18x15 px, 8 arah)."""
    cmap = {
        "#": np.array([28, 20, 32, 255], dtype=np.uint8),
        "0": np.append(pal["bandit_hood"][0], 255).astype(np.uint8),
        "1": np.append(pal["bandit_hood"][1], 255).astype(np.uint8),
        "2": np.append(pal["bandit_hood"][2], 255).astype(np.uint8),
        "3": np.append(pal["bandit_hood"][3], 255).astype(np.uint8),
        "s": np.append(pal["skin_bandit"][2], 255).astype(np.uint8),
        "S": np.append(pal["skin_bandit"][3], 255).astype(np.uint8),
        "E": np.array([22, 14, 24, 255], dtype=np.uint8),
        "m": np.append(pal["mask_dk"][1], 255).astype(np.uint8),
        "M": np.append(pal["mask_dk"][2], 255).astype(np.uint8),
        "n": np.append(pal["mask_dk"][3], 255).astype(np.uint8),
    }
    tpls: dict[int, list[str]] = {
        0: [
            ".....########.....",
            "...##33332222##...",
            "..#333322222211#..",
            ".#33322222221111#.",
            ".#332########111#.",
            ".#32#00000000#11#.",
            ".#22#0sSSSSs0#11#.",
            ".#21#0EEssEE0#10#.",
            ".#21#0SESSSES#10#.",
            ".#21#0######0#10#.",
            ".#11#0#MnnM#0#00#.",
            ".#10#0#MMMM#0#00#.",
            "..#00##mMMm##00#..",
            "..##0112222110##..",
            "....##########....",
        ],
        45: [
            "....########......",
            "..##33332222##....",
            ".#333322222211#...",
            ".#3322222221111#..",
            ".#2########21111#.",
            ".#2#000000#21111#.",
            ".#1#0SSSSs#21110#.",
            ".#1#0EsSE0#21110#.",
            ".#1#0ESSE0#21100#.",
            ".#1#0####0#11100#.",
            ".#0##MnnM##11000#.",
            ".#0##MMMM##11000#.",
            "..###mMMm#11000#..",
            "...#######0100#...",
            ".....########.....",
        ],
        90: [
            "....########......",
            "..##33332222##....",
            ".#333322222211#...",
            ".#3322222221111#..",
            ".#3#####2221111#..",
            ".##0000#2211111#..",
            ".#0SSSs#2211110#..",
            ".#0sEE0#2111100#..",
            ".#0SSE0#2111100#..",
            ".#######2111000#..",
            "#MnnM##2111000#...",
            "#MMMM##111000#....",
            ".#mMM##11000#.....",
            "..####01210#......",
            ".....######.......",
        ],
        135: [
            "....########......",
            "..##33332222##....",
            ".#333322222211#...",
            ".#3332222221111#..",
            ".#2332222211111#..",
            ".#1#22222211110#..",
            ".#s#22222111100#..",
            ".#0#22221111000#..",
            ".#M#22221110000#..",
            ".#m#22211110000#..",
            "..##1211110000#...",
            "..#1111110000#....",
            "...#01110000#.....",
            "....##0000##......",
            "......####........",
        ],
        180: [
            ".....########.....",
            "...##33332222##...",
            "..#333322222211#..",
            ".#33332222221111#.",
            ".#33322222211111#.",
            ".#33222222111110#.",
            ".#22222221111100#.",
            ".#22222211111000#.",
            ".#22221111110000#.",
            ".#21111111000000#.",
            ".#11111110000000#.",
            ".#01111100000000#.",
            "..#001111000000#..",
            "..##0001110000##..",
            "....##########....",
        ],
    }
    ang_i = int(round(angle)) % 360
    mirror = ang_i > 180
    base_ang = (360 - ang_i) if mirror else ang_i
    rows_str = tpls.get(base_ang, tpls[0])
    out = np.zeros((len(rows_str), 18, 4), dtype=np.uint8)
    for ry, rstr in enumerate(rows_str):
        for rx, ch in enumerate(rstr[:18]):
            if ch != ".":
                out[ry, rx] = cmap[ch]
    if mirror:
        out = out[:, ::-1, :].copy()
    return out


def skel_skull_small(angle: float, pal: dict[str, np.ndarray]) -> np.ndarray:
    """Kepala tengkorak 2D piksel 1:1 ukuran 18x16 (skala 0.80x) dengan rongga mata pendar amber & rahang bergigi tajam."""
    bone = pal["bone"]
    cmap = {
        "#": np.array([28, 20, 32, 255], dtype=np.uint8),
        "0": np.append(bone[0], 255).astype(np.uint8),
        "1": np.append(bone[1], 255).astype(np.uint8),
        "2": np.append(bone[2], 255).astype(np.uint8),
        "3": np.append(bone[3], 255).astype(np.uint8),
        "4": np.append(bone[4], 255).astype(np.uint8),
        "E": np.array([22, 16, 30, 255], dtype=np.uint8),
        "G": np.array([255, 207, 110, 255], dtype=np.uint8),
        "H": np.array([255, 240, 176, 255], dtype=np.uint8),
    }
    tpls: dict[int, list[str]] = {
        0: [  # S (Depan: kubah tengkorak, rongga mata gelap + pendar amber, lubang hidung, rahang gigi tajam)
            ".....########.....",
            "...##34444332##...",
            "..#344444433221#..",
            ".#34444433322211#.",
            ".#34443333322211#.",
            ".#33333333222210#.",
            ".#23#EEE22EEE#10#.",
            ".#22#EGH22HGE#10#.",
            ".#22#EEE33EEE#10#.",
            ".#122332EE232110#.",
            "..#122232232110#..",
            "...##13#3#3#0##...",
            "....#04040400#....",
            "....#0#3030#0#....",
            ".....########.....",
            "..................",
        ],
        45: [  # SW (Serong depan kiri: tulang pipi & 2 rongga mata pendar amber, rahang gigi 3/4)
            "....########......",
            "..##34444332##....",
            ".#344444333221#...",
            ".#3444333322211#..",
            ".#34333333222110#.",
            ".#3#EE23#EE22110#.",
            ".#2#GH23#HG22110#.",
            ".#2#EE33#EE21100#.",
            ".#232EE332221100#.",
            "..#223332221100#..",
            "..#13#3#3#1100#...",
            "...#040404#00#....",
            "...##03030##0#....",
            "....########......",
            "..................",
            "..................",
        ],
        90: [  # W (Profil samping kiri: kubah belakang bulat, alis menonjol, mata amber cekung, rahang & gigi)
            "....########......",
            "..##34444322##....",
            ".#344443332211#...",
            ".#3443333222111#..",
            ".#33333322221110#.",
            ".#EE#33222211100#.",
            ".#HG#33222111000#.",
            ".#EE#3222211000#..",
            "#3323222111000#...",
            ".#32322111000#....",
            ".#4040111000#.....",
            ".#03030000##......",
            "..#######.........",
            "..................",
            "..................",
            "..................",
        ],
        135: [  # NW (Serong belakang kiri: tempurung tengkorak belakang + sedikit tulang pipi kiri)
            "....########......",
            "..##34443322##....",
            ".#344433322211#...",
            ".#3433332222111#..",
            ".#33333222211110#.",
            ".#23332222111100#.",
            ".#22322221111000#.",
            ".#12222211110000#.",
            ".#11222111100000#.",
            "..#112111100000#..",
            "..#01111100000#...",
            "...#001100000#....",
            "....##00000##.....",
            "......#####.......",
            "..................",
            "..................",
        ],
        180: [  # N (Belakang penuh: kubah tulang belakang dengan garis sutura tipis & dasar tengkuk teduh)
            ".....########.....",
            "...##34443322##...",
            "..#344433322211#..",
            ".#34433322222111#.",
            ".#33333221221111#.",
            ".#33332221221110#.",
            ".#23322211211100#.",
            ".#22222211111000#.",
            ".#22221111110000#.",
            ".#12211111000000#.",
            "..#111111000000#..",
            "...#0111000000#...",
            "....##000000##....",
            "......######......",
            "..................",
            "..................",
        ],
    }
    ang_i = int(round(angle)) % 360
    mirror = ang_i > 180
    base_ang = (360 - ang_i) if mirror else ang_i
    rows_str = tpls.get(base_ang, tpls[0])
    out = np.zeros((len(rows_str), 18, 4), dtype=np.uint8)
    for ry, rstr in enumerate(rows_str):
        for rx, ch in enumerate(rstr[:18]):
            if ch != ".":
                out[ry, rx] = cmap[ch]
    if mirror:
        out = out[:, ::-1, :].copy()
    return out


def shade_level_2d(mat: str, lam: np.ndarray) -> np.ndarray:
    """Petakan dot-product cahaya 2D ke 2–3 tingkat nada datar (bebas kesan bola 3D)."""
    if mat in SKIN_MATS:
        return np.where(lam < 0.04, 2, 3)
    if mat in METAL_MATS:
        return np.where(lam < -0.02, 1, np.where(lam < 0.56, 2, np.where(lam < 0.85, 3, 4)))
    if mat == "sole":
        return np.where(lam < 0.10, 0, 1)
    return np.where(lam < 0.02, 1, np.where(lam < 0.72, 2, 3))


def render_frame_2d(
    shapes: list,
    j_unscaled: dict,
    cam,
    base_mod,
    pal: dict[str, np.ndarray],
    head_tile: np.ndarray,
    head_anchor_xy: tuple[int, int],
    head_z_bias: float = 1.25,
    cloth_fn=None,
    cloth_mat_name: str | None = None,
    world_scale: float = WORLD_SCALE,
    outline_col: tuple[int, int, int] = (28, 20, 32),
) -> Image.Image:
    """Render 1 frame 88x88 bergaya 2D Flat Pixel-Art + garis tinta internal 1 px + skala dunia seragam."""
    W, H, PARTS, ORIGIN = base_mod.W, base_mod.H, base_mod.PARTS, base_mod.ORIGIN

    depth = np.full((len(PARTS), H, W), -1e6, dtype=np.float32)
    rgb = np.zeros((len(PARTS), H, W, 3), dtype=np.uint8)
    mat_idx_arr = np.full((len(PARTS), H, W), -1, dtype=np.int16)
    hat_depth = np.full((H, W), -1e6, dtype=np.float32)
    hat_rgb = np.zeros((H, W, 3), dtype=np.uint8)
    hat_mat = np.full((H, W), -1, dtype=np.int16)

    mat_names = list(pal.keys())
    mat_to_id = {m: i for i, m in enumerate(mat_names)}

    light_raw = -0.34 * cam.right + 0.14 * cam.near + np.array([0.0, 0.0, 0.93], dtype=float)
    light_2d = light_raw / max(float(np.linalg.norm(light_raw)), 1e-8)

    for part, mat, c_pt, r, basis in shapes:
        if part == "head":
            continue
        c_s = scale_pt_world(c_pt, world_scale)
        r_s = r * world_scale if abs(world_scale - 1.0) >= 1e-4 else r
        is_hat = part == "hat"
        xy = cam.M[:2] @ c_s + ORIGIN
        ext = np.sqrt(np.sum((cam.M[:2] @ basis * r_s) ** 2, axis=1))
        x0, y0 = np.maximum(0, np.floor(xy - ext - 1)).astype(int)
        x1, y1 = np.minimum([W, H], np.ceil(xy + ext + 1)).astype(int)
        if x1 <= x0 or y1 <= y0:
            continue
        q = ((cam.rays[y0:y1, x0:x1] - c_s) @ basis) / r_s
        v = (cam.near @ basis) / r_s
        A = v @ v
        B = np.sum(q * v, axis=-1)
        C = np.sum(q * q, axis=-1) - 1.0
        disc = B * B - A * C
        z = (-B + np.sqrt(np.maximum(0.0, disc))) / A
        old = hat_depth[y0:y1, x0:x1] if is_hat else depth[PARTS.index(part), y0:y1, x0:x1]
        mask = (disc >= 0) & (z > old)
        if not mask.any():
            continue
        hit = q + z[..., None] * v
        normal = (hit / r_s) @ basis.T
        normal /= np.maximum(1e-8, np.linalg.norm(normal, axis=-1, keepdims=True))
        lam = normal @ light_2d
        lvl = shade_level_2d(mat, lam)
        col = pal[mat][lvl]
        mid = mat_to_id[mat]
        old[mask] = z[mask]
        if is_hat:
            hat_rgb[y0:y1, x0:x1][mask] = col[mask]
            hat_mat[y0:y1, x0:x1][mask] = mid
        else:
            pidx = PARTS.index(part)
            rgb[pidx, y0:y1, x0:x1][mask] = col[mask]
            mat_idx_arr[pidx, y0:y1, x0:x1][mask] = mid

    if cloth_fn is not None:
        cam_sc = ScaledCam(cam, world_scale)
        base_sc = make_scaled_base_proxy(base_mod, cam_sc)
        # Kompensasi depth_shift agar kedalaman kain 100% cocok dengan kedalaman ellipsoid terskala
        depth_cloth_in = depth - cam_sc.depth_shift
        before_mask = depth_cloth_in > -9e5
        cloth_fn(cam_sc, depth_cloth_in, rgb, base_sc)
        updated = (depth_cloth_in > depth - cam_sc.depth_shift) & (depth_cloth_in > -9e5)
        depth[updated] = depth_cloth_in[updated] + cam_sc.depth_shift
        after_new = updated & (~before_mask)
        cid = mat_to_id.get(cloth_mat_name, -1) if cloth_mat_name else -1
        if cid >= 0:
            mat_idx_arr[updated] = cid
            mat_idx_arr[after_new] = cid

    idx_h = PARTS.index("head")
    hh, ww = head_tile.shape[:2]
    neck_s = scale_pt_world(j_unscaled["neck"], world_scale)
    head_s = scale_pt_world(j_unscaled["head"], world_scale)
    nx, ny = cam.project(neck_s)
    ax, ay = head_anchor_xy
    x0, y0 = int(nx - ax), int(ny - ay)
    sx0, sy0 = max(0, -x0), max(0, -y0)
    dx0, dy0 = max(0, x0), max(0, y0)
    cw, ch = min(ww - sx0, W - dx0), min(hh - sy0, H - dy0)
    if cw > 0 and ch > 0:
        sub_tile = head_tile[sy0:sy0 + ch, sx0:sx0 + cw]
        m = sub_tile[..., 3] > 0
        zz_face = float(cam.near @ head_s) + head_z_bias * world_scale
        dd = depth[idx_h, dy0:dy0 + ch, dx0:dx0 + cw]
        dd[m] = zz_face
        rgb[idx_h, dy0:dy0 + ch, dx0:dx0 + cw][m] = sub_tile[m, :3]
        mat_idx_arr[idx_h, dy0:dy0 + ch, dx0:dx0 + cw][m] = -2

    idx_t = PARTS.index("torso")
    m_hat = hat_depth > depth[idx_t]
    depth[idx_t, m_hat] = hat_depth[m_hat]
    rgb[idx_t, m_hat] = hat_rgb[m_hat]
    mat_idx_arr[idx_t, m_hat] = hat_mat[m_hat]

    win = depth.argmax(axis=0)
    best_depth = depth.max(axis=0)
    covered = best_depth > -9e5
    yy, xx = np.mgrid[0:H, 0:W]
    final = np.zeros((H, W, 4), np.uint8)
    final[covered, :3] = rgb[win[covered], yy[covered], xx[covered]]
    final[covered, 3] = 255

    win_mat = np.full((H, W), -1, dtype=np.int16)
    win_mat[covered] = mat_idx_arr[win[covered], yy[covered], xx[covered]]

    part_to_grp = np.array([PART_GROUP.get(p, 3) for p in PARTS], dtype=np.int16)
    win_grp = np.zeros((H, W), dtype=np.int16)
    win_grp[covered] = part_to_grp[win[covered]]
    win_grp[covered & m_hat & (win == idx_t)] = 2

    # --- Garis tinta internal 1 px (overlap ink + sel-out batas material) ---
    is_body = covered & (win != idx_h)
    depth_gap = 1.45 * world_scale
    ink_overlap = np.zeros((H, W), dtype=bool)
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        nb_cov = np.roll(covered, (dy, dx), (0, 1))
        nb_grp = np.roll(win_grp, (dy, dx), (0, 1))
        nb_dep = np.roll(best_depth, (dy, dx), (0, 1))
        ink_overlap |= is_body & nb_cov & (nb_grp != win_grp) & (nb_dep > best_depth + depth_gap)

    sole_id = mat_to_id.get("sole", -99)
    above_cov = np.roll(covered, 1, axis=0)
    above_mat = np.roll(win_mat, 1, axis=0)
    above_grp = np.roll(win_grp, 1, axis=0)
    same_or_trunk = (
        (above_grp == win_grp)
        | ((above_grp == 3) & (win_grp == 4))
        | ((above_grp == 4) & (win_grp == 3))
    )
    seam_h = (
        is_body & above_cov & (win_mat >= 0) & (above_mat >= 0)
        & (win_mat != above_mat) & (win_mat != sole_id) & (above_mat != sole_id)
        & same_or_trunk
    )

    buckle_id = mat_to_id.get("buckle", -99)
    buckle_ring = np.zeros((H, W), dtype=bool)
    if buckle_id >= 0:
        is_bkl = win_mat == buckle_id
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            buckle_ring |= is_body & (~is_bkl) & np.roll(is_bkl, (dy, dx), (0, 1))

    seam_mask = (seam_h | ink_overlap) & (~buckle_ring)
    if seam_mask.any():
        ys_s, xs_s = np.where(seam_mask)
        for py, px in zip(ys_s, xs_s):
            mid = int(win_mat[py, px])
            if mid >= 0:
                dark_c = pal[mat_names[mid]][0].astype(np.float32)
                blended = np.clip(dark_c * 0.55 + INK_COL.astype(np.float32) * 0.45, 0, 255).astype(np.uint8)
                final[py, px, :3] = blended
    if buckle_ring.any():
        final[buckle_ring, :3] = INK_COL

    # Garis luar siluet 1 px
    edge = np.zeros((H, W), bool)
    owner = win.copy()
    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
        near = np.roll(covered, (dy, dx), (0, 1))
        mask = near & ~covered & ~edge
        edge |= mask
        owner[mask] = np.roll(win, (dy, dx), (0, 1))[mask]
    edge &= owner != idx_h
    final[edge] = [outline_col[0], outline_col[1], outline_col[2], 255]
    return Image.fromarray(final)


def compute_portrait_rect_2d(
    first_idle: Image.Image | None,
    neck_y: float,
    cell: int = 88,
    size: int = 22,
    world_scale: float = WORLD_SCALE,
) -> list[int]:
    """Hitung kotak potret 22x22 yang terpusat rapi pada wajah/kepala baik pada skala 1.0x maupun 0.80x."""
    if first_idle is not None and first_idle.getbbox() is not None:
        top_y = int(first_idle.getbbox()[1])
        chin_pad = int(round(4 * world_scale))
        py = max(top_y - 2, int(round(neck_y)) + chin_pad - size)
    else:
        py = int(round(neck_y - size * 0.82))
    py = int(np.clip(py, 0, cell - size))
    px = (cell - size) // 2
    return [px, py, size, size]


def bake_pengelana_2d(zip_path: Path, world_scale: float = WORLD_SCALE) -> str:
    """Render ulang skin dasar `pengelana_v7` memakai shader 2D Flat + skala dunia `0.80x` + repack lossless."""
    sys.path.insert(0, str(ROOT / "tools" / "rig"))
    from build_npc_skin_pack import _patch_chop_into_generate
    from repack_pixel_kit import repack_skin_dir

    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        with zipfile.ZipFile(zip_path, "r") as zf:
            zf.extractall(tmp)
        gen_file = next(tmp.rglob("tools/generate.py"))
        sys.path.insert(0, str(gen_file.parent))
        import generate as base  # noqa: E402

        _patch_chop_into_generate(base)
        W, H = base.W, base.H
        base_pal = {k: np.array(v, dtype=np.uint8) for k, v in base.PALETTES.items()}

        anims = {a: {"frames": n, "fps": fps, "loop": a in ("idle", "walk", "run")} for a, (n, fps) in base.ANIMS.items()}
        dirs = list(base.DIRECTIONS.keys())
        max_frames = max(n for n, _ in base.ANIMS.values())
        rows_arr: list[tuple[str, Image.Image]] = []
        rows_map: dict[str, int] = {}
        first_idle: Image.Image | None = None

        for d, ang in base.DIRECTIONS.items():
            cam = base.Camera(ang)
            tile_raw = base.original_head_sprite(ang)
            tile, hs = downscale_head_crisp(tile_raw, world_scale)
            ax0, ay0 = base.head_anchor(ang, tile_raw)
            anchor = (int(round(ax0 * hs)), int(round(ay0 * hs)))
            for a, (n, _fps) in base.ANIMS.items():
                strip = Image.new("RGBA", (W * n, H), (0, 0, 0, 0))
                for i in range(n):
                    j = base.pose(a, i)
                    im = render_frame_2d(
                        [(s[0], s[1], s[2], s[3], s[4]) for s in base.shapes(j)],
                        j,
                        cam,
                        base,
                        base_pal,
                        tile,
                        anchor,
                        head_z_bias=1.25,
                        world_scale=world_scale,
                    )
                    if d == "S" and a == "idle" and i == 0:
                        first_idle = im
                    strip.paste(im, (W * i, 0))
                key = f"{d}_{a}"
                rows_map[key] = len(rows_arr)
                rows_arr.append((key, strip))

        out_dir = ROOT / "godot" / "assets" / "rig" / "pengelana_v7"
        out_dir.mkdir(parents=True, exist_ok=True)
        sheet = Image.new("RGBA", (W * max_frames, H * len(rows_arr)), (0, 0, 0, 0))
        for idx, (_k, strip) in enumerate(rows_arr):
            sheet.paste(strip, (0, idx * H))
        sheet.save(out_dir / "sheet.png", format="PNG", optimize=True, compress_level=9)

        cam0 = base.Camera(0)
        j0 = base.pose("idle", 0)
        _, ny = cam0.project(scale_pt_world(j0["neck"], world_scale))
        portrait_rect = compute_portrait_rect_2d(first_idle, ny, cell=W, world_scale=world_scale)
        bb = first_idle.getbbox() if first_idle is not None else (34, 33, 54, 72)
        slim = {
            "cell": W,
            "build": "normal",
            "portrait_rect": portrait_rect,
            "head_top": int(bb[1]),
            "feet_y": int(bb[3]),
            "dirs": dirs,
            "animations": anims,
            "rows": rows_map,
        }
        (out_dir / "anim_meta.json").write_text(json.dumps(slim, separators=(",", ":")), encoding="utf-8")
        pack_msg = repack_skin_dir(out_dir)
        return f"ok pengelana_v7 (normal): bbox={bb} w={bb[2]-bb[0]} h={bb[3]-bb[1]} | {pack_msg}"

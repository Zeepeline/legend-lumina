#!/usr/bin/env python3
"""Renderer blockout 3D ortografis terkunci (pitch 50°) untuk 3 bangunan Desa Lumina.

Merender ketiga bangunan (Rumah Biasa, Penginapan/Rumah L, Pandai Besi) secara
bersamaan dalam SATU kanvas 1760x680 dengan Z-buffer ortografis 3D matematis:
- Sudut kamera pitch = 50.0 deg (seragam di seluruh bangunan)
- Tinggi dinding lantai 1, ukuran pintu, kemiringan atap 42 deg, tritisan, & tinggi
  teras terkunci identik untuk menjaga keseragaman perspektif & skala.

Output:
- tools/village_ortho50_preview/out/blockout_3houses_ortho50.png  (latar #FF00FF bersih)
- tools/village_ortho50_preview/out/blockout_3houses_guides.png (dengan garis panduan)
"""

from __future__ import annotations

import math
from pathlib import Path

import numpy as np
from PIL import Image, ImageDraw, ImageFont

ROOT = Path(__file__).resolve().parents[2]
DIR = Path(__file__).resolve().parent
OUT_DIR = DIR / "out"

CANVAS_W = 1760
CANVAS_H = 680
SCALE = 4.0  # 4 px blockout = 1 px target game 1x
PITCH_DEG = 50.0
PITCH_RAD = math.radians(PITCH_DEG)
SIN_P = math.sin(PITCH_RAD)
COS_P = math.cos(PITCH_RAD)

# Shared architectural constants (in 1x game-pixel world units)
WALL_H = 42.0
FOUND_H = 6.0
DOOR_W = 18.0
DOOR_H = 31.0
ROOF_DEG = 42.0
ROOF_TAN = math.tan(math.radians(ROOF_DEG))
EAVE = 6.0
ROOF_THICK = 3.5
PORCH_H = 6.5

# Camera & light vectors (world: +x right, +y south/front, +z up)
CAM_DIR = np.array([0.0, COS_P, SIN_P], dtype=np.float64)
_L = np.array([-0.55, 0.35, 0.76], dtype=np.float64)
LIGHT_DIR = _L / np.linalg.norm(_L)

# Baseline on canvas: screen v of (y=0, z=0) — identical for all 3 buildings!
BASE_V = 532.0

# Semantic material base RGB colors
MAT_ROOF = np.array([208.0, 96.0, 58.0])
MAT_ROOF_ALT = np.array([190.0, 82.0, 48.0])
MAT_ROOF_CAP = np.array([176.0, 72.0, 44.0])
MAT_WALL = np.array([242.0, 226.0, 194.0])
MAT_WOOD_DARK = np.array([110.0, 70.0, 44.0])
MAT_WOOD_MED = np.array([154.0, 102, 62.0])
MAT_PORCH = np.array([182.0, 128.0, 78.0])
MAT_DOOR = np.array([138.0, 84.0, 48.0])
MAT_STONE = np.array([164.0, 154.0, 140.0])
MAT_STONE_DARK = np.array([138.0, 128.0, 116.0])
MAT_GLASS = np.array([76.0, 104.0, 132.0])
MAT_LEAF = np.array([92.0, 162.0, 74.0])
MAT_FLOWER_PINK = np.array([232.0, 126.0, 142.0])
MAT_FLOWER_GOLD = np.array([242.0, 200.0, 82.0])
MAT_IRON = np.array([86.0, 92.0, 104.0])
MAT_FIRE = np.array([255.0, 154.0, 46.0])
MAT_FIRE_CORE = np.array([255.0, 224.0, 118.0])
MAT_SOOT = np.array([56.0, 42.0, 38.0])
MAT_WATER = np.array([78.0, 154.0, 206.0])


class SceneRenderer:
    def __init__(self, w: int, h: int) -> None:
        self.w = w
        self.h = h
        self.rgb = np.full((h, w, 3), [255, 0, 255], dtype=np.uint8)
        self.zbuf = np.full((h, w), -1e12, dtype=np.float64)
        self.mat_id = np.zeros((h, w), dtype=np.int32)

    @staticmethod
    def project(p: np.ndarray, ox: float) -> tuple[float, float, float]:
        x, y, z = float(p[0]), float(p[1]), float(p[2])
        u = ox + x * SCALE
        v = BASE_V + (y * SIN_P - z * COS_P) * SCALE
        d = y * COS_P + z * SIN_P
        return u, v, d

    def draw_tri(
        self,
        p0: np.ndarray,
        p1: np.ndarray,
        p2: np.ndarray,
        ox: float,
        base_color: np.ndarray,
        mat_tag: int = 1,
        pattern: str = "",
        eave_shadow_z: float | None = None,
        cull_backface: bool = True,
        unlit: bool = False,
    ) -> None:
        e1 = p1 - p0
        e2 = p2 - p0
        n = np.cross(e1, e2)
        n_len = float(np.linalg.norm(n))
        if n_len < 1e-8:
            return
        n = n / n_len
        if cull_backface and float(np.dot(n, CAM_DIR)) <= -0.02:
            return

        u0, v0, d0 = self.project(p0, ox)
        u1, v1, d1 = self.project(p1, ox)
        u2, v2, d2 = self.project(p2, ox)

        area = (u1 - u0) * (v2 - v0) - (v1 - v0) * (u2 - u0)
        if abs(area) < 0.05:
            return

        min_x = max(0, int(math.floor(min(u0, u1, u2))))
        max_x = min(self.w - 1, int(math.ceil(max(u0, u1, u2))))
        min_y = max(0, int(math.floor(min(v0, v1, v2))))
        max_y = min(self.h - 1, int(math.ceil(max(v0, v1, v2))))
        if min_x > max_x or min_y > max_y:
            return

        xs = np.arange(min_x, max_x + 1, dtype=np.float64) + 0.5
        ys = np.arange(min_y, max_y + 1, dtype=np.float64) + 0.5
        gx, gy = np.meshgrid(xs, ys)

        w0 = ((u1 - gx) * (v2 - gy) - (v1 - gy) * (u2 - gx)) / area
        w1 = ((u2 - gx) * (v0 - gy) - (v2 - gy) * (u0 - gx)) / area
        w2 = 1.0 - w0 - w1

        inside = (w0 >= -1e-4) & (w1 >= -1e-4) & (w2 >= -1e-4)
        if not np.any(inside):
            return

        depth = w0 * d0 + w1 * d1 + w2 * d2
        zb_sub = self.zbuf[min_y : max_y + 1, min_x : max_x + 1]
        hit = inside & (depth > zb_sub + 1e-4)
        if not np.any(hit):
            return

        if unlit:
            shade = 1.0
        else:
            ndotl = max(0.0, float(np.dot(n, LIGHT_DIR)))
            shade = 0.50 + 0.55 * ndotl
            # Warm highlight tint on sunlit faces, cool teal-brown tint in shadow
            shade = min(1.12, shade)

        col_base = np.empty((hit.shape[0], hit.shape[1], 3), dtype=np.float64)
        col_base[:, :, :] = base_color * shade

        if pattern or eave_shadow_z is not None:
            wx = w0 * p0[0] + w1 * p1[0] + w2 * p2[0]
            wy = w0 * p0[1] + w1 * p1[1] + w2 * p2[1]
            wz = w0 * p0[2] + w1 * p1[2] + w2 * p2[2]

            if pattern == "roof_tiles":
                # Subtle terracotta tile courses along slope & stagger vertical seams
                row_idx = np.floor((wz - 32.0) / 5.2).astype(np.int32)
                tile_x = np.floor((wx + (row_idx % 2) * 3.2) / 6.4).astype(np.int32)
                alt = ((row_idx * 7 + tile_x * 13) % 5)
                col_base[alt == 0] *= 0.90
                col_base[alt == 2] *= 1.06
                # Subtle dark seam at bottom of each tile course
                row_frac = ((wz - 32.0) / 5.2) % 1.0
                col_base[row_frac < 0.16] *= 0.78
                x_frac = ((wx + (row_idx % 2) * 3.2) / 6.4) % 1.0
                col_base[x_frac < 0.10] *= 0.84
            elif pattern == "roof_tiles_side":
                row_idx = np.floor((wz - 32.0) / 5.2).astype(np.int32)
                tile_y = np.floor((wy + (row_idx % 2) * 3.2) / 6.4).astype(np.int32)
                alt = ((row_idx * 7 + tile_y * 13) % 5)
                col_base[alt == 0] *= 0.90
                col_base[alt == 2] *= 1.06
                row_frac = ((wz - 32.0) / 5.2) % 1.0
                col_base[row_frac < 0.16] *= 0.78
            elif pattern == "roof_tiles_lean":
                # Dense stepped terracotta tile courses along slanted Y-slope
                t_slope = np.floor((-wy) / 5.4).astype(np.int32)
                tile_x = np.floor((wx + (t_slope % 2) * 3.0) / 6.0).astype(np.int32)
                alt = ((t_slope * 7 + tile_x * 13) % 5)
                col_base[alt == 0] *= 0.90
                col_base[alt == 2] *= 1.06
                s_frac = ((-wy) / 5.4) % 1.0
                col_base[s_frac < 0.16] *= 0.78
                x_frac = ((wx + (t_slope % 2) * 3.0) / 6.0) % 1.0
                col_base[x_frac < 0.10] *= 0.84
            elif pattern == "planks":
                seam = np.abs((wx % 4.5)) < 0.55
                col_base[seam] *= 0.80
                alt = (np.floor(wx / 4.5).astype(np.int32) % 2) == 0
                col_base[alt] *= 0.95
            elif pattern == "stone":
                r_idx = np.floor(wz / 3.4).astype(np.int32)
                c_idx = np.floor((wx + (r_idx % 2) * 3.5) / 7.0).astype(np.int32)
                col_base[((r_idx + c_idx) % 2) == 0] *= 0.93
                seam_z = (wz / 3.4) % 1.0 < 0.16
                col_base[seam_z] *= 0.78
                seam_x = ((wx + (r_idx % 2) * 3.5) / 7.0) % 1.0 < 0.10
                col_base[seam_x] *= 0.84
            elif pattern == "plaster":
                # Slight warm vertical gradient & subtle dark border near bottom
                col_base[wz < FOUND_H + 1.5] *= 0.90

            if eave_shadow_z is not None:
                in_shad = wz >= eave_shadow_z
                col_base[in_shad] *= 0.68

        col_u8 = np.clip(col_base, 0, 255).astype(np.uint8)
        rgb_sub = self.rgb[min_y : max_y + 1, min_x : max_x + 1]
        mat_sub = self.mat_id[min_y : max_y + 1, min_x : max_x + 1]

        zb_sub[hit] = depth[hit]
        rgb_sub[hit] = col_u8[hit]
        mat_sub[hit] = mat_tag

    def add_quad(
        self,
        p0: np.ndarray,
        p1: np.ndarray,
        p2: np.ndarray,
        p3: np.ndarray,
        ox: float,
        color: np.ndarray,
        mat_tag: int = 1,
        pattern: str = "",
        eave_shadow_z: float | None = None,
        cull_backface: bool = True,
        unlit: bool = False,
    ) -> None:
        self.draw_tri(p0, p1, p2, ox, color, mat_tag, pattern, eave_shadow_z, cull_backface, unlit)
        self.draw_tri(p0, p2, p3, ox, color, mat_tag, pattern, eave_shadow_z, cull_backface, unlit)

    def add_box(
        self,
        x0: float,
        x1: float,
        y0: float,
        y1: float,
        z0: float,
        z1: float,
        ox: float,
        color: np.ndarray,
        mat_tag: int = 1,
        top_pattern: str = "",
        wall_pattern: str = "",
        eave_shadow_z: float | None = None,
        top_color: np.ndarray | None = None,
        unlit: bool = False,
    ) -> None:
        c_top = color if top_color is None else top_color
        # Vertices
        p000 = np.array([x0, y0, z0])
        p100 = np.array([x1, y0, z0])
        p110 = np.array([x1, y1, z0])
        p010 = np.array([x0, y1, z0])
        p001 = np.array([x0, y0, z1])
        p101 = np.array([x1, y0, z1])
        p111 = np.array([x1, y1, z1])
        p011 = np.array([x0, y1, z1])

        # Front (+y), Back (-y), Right (+x), Left (-x), Top (+z) — strictly outward CCW
        self.add_quad(p010, p011, p111, p110, ox, color, mat_tag, wall_pattern, eave_shadow_z, unlit=unlit)
        self.add_quad(p100, p101, p001, p000, ox, color, mat_tag, wall_pattern, eave_shadow_z, unlit=unlit)
        self.add_quad(p100, p110, p111, p101, ox, color, mat_tag, wall_pattern, eave_shadow_z, unlit=unlit)
        self.add_quad(p010, p000, p001, p011, ox, color, mat_tag, wall_pattern, eave_shadow_z, unlit=unlit)
        self.add_quad(p001, p101, p111, p011, ox, c_top, mat_tag, top_pattern, None, unlit=unlit)

    def add_side_gable_roof(
        self,
        x0: float,
        x1: float,
        y0: float,
        y1: float,
        wall_z: float,
        ox: float,
        eave: float = EAVE,
        thick: float = ROOF_THICK,
        mat_tag: int = 2,
    ) -> float:
        """Side-gable (ridge runs along X). Returns ridge z."""
        rx0, rx1 = x0 - eave, x1 + eave
        ry_mid = 0.5 * (y0 + y1)
        half_d = 0.5 * (y1 - y0)
        z_ridge = wall_z + half_d * ROOF_TAN
        ry_front = y1 + eave
        ry_back = y0 - eave
        z_eave = wall_z - eave * ROOF_TAN

        # Outer ridge & eaves
        f_l = np.array([rx0, ry_front, z_eave + thick])
        f_r = np.array([rx1, ry_front, z_eave + thick])
        r_l = np.array([rx0, ry_mid, z_ridge + thick])
        r_r = np.array([rx1, ry_mid, z_ridge + thick])
        b_l = np.array([rx0, ry_back, z_eave + thick])
        b_r = np.array([rx1, ry_back, z_eave + thick])

        # Lower soffit points
        f_l0 = np.array([rx0, ry_front, z_eave])
        f_r0 = np.array([rx1, ry_front, z_eave])
        r_l0 = np.array([rx0, ry_mid, z_ridge])
        r_r0 = np.array([rx1, ry_mid, z_ridge])
        b_l0 = np.array([rx0, ry_back, z_eave])
        b_r0 = np.array([rx1, ry_back, z_eave])

        # Front slope (+y,+z) & back slope (-y,+z)
        self.add_quad(f_l, r_l, r_r, f_r, ox, MAT_ROOF, mat_tag, "roof_tiles")
        self.add_quad(r_l, b_l, b_r, r_r, ox, MAT_ROOF_ALT, mat_tag, "roof_tiles")

        # Front fascia lip (+y)
        self.add_quad(f_l0, f_l, f_r, f_r0, ox, MAT_WOOD_DARK, mat_tag + 10)
        # Left (-x) & right (+x) bargeboards (sloped rim thickness)
        self.add_quad(b_l0, b_l, r_l, r_l0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(r_l0, r_l, f_l, f_l0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(f_r0, f_r, r_r, r_r0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(r_r0, r_r, b_r, b_r0, ox, MAT_WOOD_DARK, mat_tag + 10)

        # Gable end fill triangles on the wall plane (x0 -> -x, x1 -> +x)
        g_fl = np.array([x0, y1, wall_z])
        g_bl = np.array([x0, y0, wall_z])
        g_tl = np.array([x0, ry_mid, z_ridge])
        self.draw_tri(g_fl, g_bl, g_tl, ox, MAT_WALL, 1, "plaster")

        g_fr = np.array([x1, y1, wall_z])
        g_br = np.array([x1, y0, wall_z])
        g_tr = np.array([x1, ry_mid, z_ridge])
        self.draw_tri(g_br, g_fr, g_tr, ox, MAT_WALL, 1, "plaster")

        # Ridge cap strip along top
        self.add_box(rx0 - 0.5, rx1 + 0.5, ry_mid - 2.0, ry_mid + 2.0, z_ridge + thick - 0.5, z_ridge + thick + 2.0, ox, MAT_ROOF_CAP, mat_tag + 1)
        return z_ridge + thick + 2.0

    def add_front_gable(
        self,
        gx0: float,
        gx1: float,
        y_back_join: float,
        y_front_wall: float,
        wall_z: float,
        z_ridge: float,
        ox: float,
        eave: float = EAVE,
        thick: float = ROOF_THICK,
        mat_tag: int = 3,
    ) -> None:
        """Forward-facing cross gable projecting from y_back_join to y_front_wall."""
        x_mid = 0.5 * (gx0 + gx1)
        half_w = 0.5 * (gx1 - gx0)
        # Force identical roof pitch as main roof for 100% geometric consistency
        z_top = wall_z + half_w * ROOF_TAN
        if z_top > z_ridge:
            z_top = z_ridge

        y_f = y_front_wall + eave
        lx = gx0 - eave
        rx = gx1 + eave
        z_eave = wall_z - eave * ROOF_TAN

        # Gable triangular wall face at y_front_wall (+y)
        w_l = np.array([gx0, y_front_wall, wall_z])
        w_r = np.array([gx1, y_front_wall, wall_z])
        w_t = np.array([x_mid, y_front_wall, z_top])
        self.draw_tri(w_l, w_t, w_r, ox, MAT_WALL, 1, "plaster", eave_shadow_z=wall_z - 3.0)
        # Timber trim edges on gable triangle
        self._add_beam_3d(w_l, w_t, 2.2, ox, MAT_WOOD_DARK)
        self._add_beam_3d(w_r, w_t, 2.2, ox, MAT_WOOD_DARK)
        self.add_box(gx0, gx1, y_front_wall - 1.0, y_front_wall + 1.2, wall_z - 1.5, wall_z + 1.5, ox, MAT_WOOD_DARK, 1)

        # Left (-x,+z) & right (+x,+z) sloped roof surfaces extending back into main roof
        fl = np.array([lx, y_f, z_eave + thick])
        bl = np.array([lx, y_back_join, z_eave + thick])
        fr = np.array([rx, y_f, z_eave + thick])
        br = np.array([rx, y_back_join, z_eave + thick])
        ft = np.array([x_mid, y_f, z_top + thick])
        bt = np.array([x_mid, y_back_join, z_top + thick])

        fl0 = np.array([lx, y_f, z_eave])
        fr0 = np.array([rx, y_f, z_eave])
        ft0 = np.array([x_mid, y_f, z_top])

        self.add_quad(fl, bl, bt, ft, ox, MAT_ROOF, mat_tag, "roof_tiles_side")
        self.add_quad(ft, bt, br, fr, ox, MAT_ROOF_ALT, mat_tag, "roof_tiles_side")
        # Front bargeboards (+y)
        self.add_quad(fl0, fl, ft, ft0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(ft0, ft, fr, fr0, ox, MAT_WOOD_DARK, mat_tag + 10)
        # Ridge cap
        self.add_box(x_mid - 2.0, x_mid + 2.0, y_back_join, y_f + 0.5, z_top + thick - 0.5, z_top + thick + 2.0, ox, MAT_ROOF_CAP, mat_tag + 1)

    def _add_beam_3d(self, a: np.ndarray, b: np.ndarray, rad: float, ox: float, color: np.ndarray) -> None:
        v = b - a
        ln = float(np.linalg.norm(v))
        if ln < 1e-4:
            return
        dy = np.array([0.0, 1.3, 0.0])
        dz = np.array([0.0, 0.0, rad])
        self.add_quad(a + dy - dz, b + dy - dz, b + dy + dz, a + dy + dz, ox, color, 4, cull_backface=False)

    def add_lean_to_roof(
        self,
        x0: float,
        x1: float,
        y0: float,
        y1: float,
        z_back: float,
        z_front: float,
        ox: float,
        eave_x: float = 4.0,
        eave_y: float = 5.0,
        thick: float = ROOF_THICK,
        mat_tag: int = 5,
    ) -> None:
        """Sloped awning roof descending from (y0, z_back) toward (y1, z_front)."""
        lx, rx = x0, x1 + eave_x
        fy = y1 + eave_y
        slope = (z_back - z_front) / max(1.0, (y1 - y0))
        zf = z_front - eave_y * slope

        bl = np.array([lx, y0, z_back + thick])
        br = np.array([rx, y0, z_back + thick])
        fr = np.array([rx, fy, zf + thick])
        fl = np.array([lx, fy, zf + thick])

        fl0 = np.array([lx, fy, zf])
        fr0 = np.array([rx, fy, zf])
        br0 = np.array([rx, y0, z_back])
        bl0 = np.array([lx, y0, z_back])

        self.add_quad(fl, bl, br, fr, ox, MAT_ROOF, mat_tag, "roof_tiles_lean")
        self.add_quad(fl0, fl, fr, fr0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(fr0, fr, br, br0, ox, MAT_WOOD_DARK, mat_tag + 10)
        self.add_quad(bl0, bl, fl, fl0, ox, MAT_WOOD_DARK, mat_tag + 10)

    def add_dormer(self, cx: float, y_center: float, z_base: float, ox: float, w: float = 18.0, d: float = 16.0, h: float = 13.0) -> None:
        hw = 0.5 * w
        self.add_box(cx - hw, cx + hw, y_center - d, y_center, z_base, z_base + h, ox, MAT_WALL, 6, wall_pattern="plaster")
        # Front tiny window
        self.add_box(cx - 5.0, cx + 5.0, y_center - 0.5, y_center + 1.0, z_base + 3.0, z_base + 11.0, ox, MAT_WOOD_DARK, 6)
        self.add_box(cx - 3.5, cx + 3.5, y_center - 0.2, y_center + 1.3, z_base + 4.5, z_base + 9.5, ox, MAT_GLASS, 6)
        # Dormer mini gable roof
        self.add_front_gable(cx - hw, cx + hw, y_center - d - 2.0, y_center, z_base + h, z_base + h + 14.0, ox, eave=3.0, thick=2.2, mat_tag=6)

    def add_chimney(self, x0: float, x1: float, y0: float, y1: float, z0: float, z1: float, ox: float) -> None:
        self.add_box(x0, x1, y0, y1, z0, z1, ox, MAT_STONE, 7, wall_pattern="stone", top_pattern="stone")
        # Stone cap rim
        self.add_box(x0 - 1.5, x1 + 1.5, y0 - 1.5, y1 + 1.5, z1, z1 + 2.4, ox, MAT_STONE_DARK, 7, top_color=MAT_SOOT)

    def add_window(self, cx: float, y_wall: float, z_bot: float, ox: float, w: float = 16.0, h: float = 15.0, flower_box: bool = True) -> None:
        hw = 0.5 * w
        # Frame + shutters
        self.add_box(cx - hw - 3.0, cx - hw, y_wall - 0.5, y_wall + 1.5, z_bot, z_bot + h, ox, MAT_WOOD_MED, 8)
        self.add_box(cx + hw, cx + hw + 3.0, y_wall - 0.5, y_wall + 1.5, z_bot, z_bot + h, ox, MAT_WOOD_MED, 8)
        self.add_box(cx - hw, cx + hw, y_wall - 0.5, y_wall + 1.4, z_bot, z_bot + h, ox, MAT_WOOD_DARK, 8)
        self.add_box(cx - hw + 2.0, cx + hw - 2.0, y_wall - 0.3, y_wall + 1.8, z_bot + 2.0, z_bot + h - 2.0, ox, MAT_GLASS, 8)
        # Cross mullion
        self.add_box(cx - 0.8, cx + 0.8, y_wall - 0.2, y_wall + 2.1, z_bot + 1.5, z_bot + h - 1.5, ox, MAT_WOOD_DARK, 8)
        self.add_box(cx - hw + 1.5, cx + hw - 1.5, y_wall - 0.2, y_wall + 2.1, z_bot + 0.5 * h - 0.8, z_bot + 0.5 * h + 0.8, ox, MAT_WOOD_DARK, 8)
        if flower_box:
            self.add_box(cx - hw - 1.0, cx + hw + 1.0, y_wall, y_wall + 5.0, z_bot - 4.0, z_bot + 0.8, ox, MAT_WOOD_MED, 8)
            self.add_box(cx - hw, cx + hw, y_wall + 0.5, y_wall + 4.2, z_bot + 0.5, z_bot + 3.5, ox, MAT_LEAF, 8)
            self.add_box(cx - hw + 2.0, cx - hw + 5.0, y_wall + 1.2, y_wall + 3.5, z_bot + 2.5, z_bot + 4.8, ox, MAT_FLOWER_PINK, 8)
            self.add_box(cx + hw - 5.5, cx + hw - 2.5, y_wall + 1.2, y_wall + 3.5, z_bot + 2.5, z_bot + 4.8, ox, MAT_FLOWER_GOLD, 8)

    def add_door(self, cx: float, y_wall: float, z_bot: float, ox: float, w: float = DOOR_W, h: float = DOOR_H, double: bool = False) -> None:
        hw = 0.5 * w
        self.add_box(cx - hw - 2.2, cx + hw + 2.2, y_wall - 0.5, y_wall + 2.0, z_bot, z_bot + h + 2.0, ox, MAT_WOOD_DARK, 9)
        self.add_box(cx - hw, cx + hw, y_wall - 0.3, y_wall + 2.4, z_bot, z_bot + h, ox, MAT_DOOR, 9, wall_pattern="planks")
        if double:
            self.add_box(cx - 0.8, cx + 0.8, y_wall - 0.2, y_wall + 2.8, z_bot, z_bot + h, ox, MAT_WOOD_DARK, 9)
            self.add_box(cx - 4.0, cx - 2.0, y_wall - 0.2, y_wall + 3.0, z_bot + 12.0, z_bot + 15.0, ox, MAT_IRON, 9)
            self.add_box(cx + 2.0, cx + 4.0, y_wall - 0.2, y_wall + 3.0, z_bot + 12.0, z_bot + 15.0, ox, MAT_IRON, 9)
        else:
            self.add_box(cx + hw - 4.5, cx + hw - 2.2, y_wall - 0.2, y_wall + 3.0, z_bot + 12.0, z_bot + 15.0, ox, MAT_IRON, 9)

    def add_porch_with_steps(
        self,
        x0: float,
        x1: float,
        y_wall: float,
        depth: float,
        porch_h: float,
        step_cx: float,
        step_w: float,
        n_steps: int,
        ox: float,
        railings: bool = True,
        stone_deck: bool = False,
    ) -> None:
        deck_mat = MAT_STONE if stone_deck else MAT_PORCH
        deck_pat = "stone" if stone_deck else "planks"
        self.add_box(x0, x1, y_wall, y_wall + depth, 0.0, porch_h, ox, MAT_WOOD_DARK if not stone_deck else MAT_STONE_DARK, 10, top_color=deck_mat, top_pattern=deck_pat)

        # Steps protruding in front (+y)
        step_d = 4.2
        shw = 0.5 * step_w
        for i in range(n_steps):
            sy0 = y_wall + depth + i * step_d
            sy1 = sy0 + step_d + 0.5
            sz = porch_h * float(n_steps - i) / float(n_steps + 1)
            self.add_box(step_cx - shw, step_cx + shw, sy0, sy1, 0.0, sz, ox, MAT_WOOD_DARK if not stone_deck else MAT_STONE_DARK, 10, top_color=deck_mat, top_pattern=deck_pat)

        if railings:
            rz0, rz1 = porch_h, porch_h + 9.0
            gap_l = step_cx - shw - 1.5
            gap_r = step_cx + shw + 1.5
            if gap_l > x0 + 6.0:
                self.add_box(x0 + 1.0, gap_l, y_wall + depth - 2.2, y_wall + depth - 0.2, rz1 - 2.0, rz1, ox, MAT_WOOD_MED, 11)
                self.add_box(x0 + 1.0, x0 + 3.5, y_wall + depth - 2.5, y_wall + depth, rz0, rz1 + 1.5, ox, MAT_WOOD_DARK, 11)
                self.add_box(gap_l - 2.5, gap_l, y_wall + depth - 2.5, y_wall + depth, rz0, rz1 + 1.5, ox, MAT_WOOD_DARK, 11)
            if x1 - 6.0 > gap_r:
                self.add_box(gap_r, x1 - 1.0, y_wall + depth - 2.2, y_wall + depth - 0.2, rz1 - 2.0, rz1, ox, MAT_WOOD_MED, 11)
                self.add_box(gap_r, gap_r + 2.5, y_wall + depth - 2.5, y_wall + depth, rz0, rz1 + 1.5, ox, MAT_WOOD_DARK, 11)
                self.add_box(x1 - 3.5, x1 - 1.0, y_wall + depth - 2.5, y_wall + depth, rz0, rz1 + 1.5, ox, MAT_WOOD_DARK, 11)

    def add_barrel(self, cx: float, cy: float, z0: float, ox: float, w: float = 9.0, h: float = 11.5) -> None:
        hw = 0.5 * w
        self.add_box(cx - hw, cx + hw, cy - hw, cy + hw, z0, z0 + h, ox, MAT_WOOD_MED, 12, top_color=MAT_PORCH, top_pattern="planks")
        self.add_box(cx - hw - 0.4, cx + hw + 0.4, cy - hw - 0.4, cy + hw + 0.4, z0 + 2.2, z0 + 3.8, ox, MAT_IRON, 12)
        self.add_box(cx - hw - 0.4, cx + hw + 0.4, cy - hw - 0.4, cy + hw + 0.4, z0 + h - 3.6, z0 + h - 2.0, ox, MAT_IRON, 12)

    def add_planter_pot(self, cx: float, cy: float, z0: float, ox: float, pink: bool = True) -> None:
        self.add_box(cx - 4.0, cx + 4.0, cy - 4.0, cy + 4.0, z0, z0 + 6.5, ox, MAT_ROOF_ALT, 12)
        self.add_box(cx - 5.2, cx + 5.2, cy - 5.2, cy + 5.2, z0 + 6.5, z0 + 13.0, ox, MAT_LEAF, 12)
        fc = MAT_FLOWER_PINK if pink else MAT_FLOWER_GOLD
        self.add_box(cx - 2.5, cx + 2.5, cy - 2.5, cy + 2.5, z0 + 11.5, z0 + 14.5, ox, fc, 12)

    def add_timber_posts(self, x0: float, x1: float, y_front: float, xs: list[float], z0: float, z1: float, ox: float) -> None:
        for px in xs:
            self.add_box(px - 1.8, px + 1.8, y_front - 1.0, y_front + 1.5, z0, z1, ox, MAT_WOOD_DARK, 1)
        # Horizontal tie beam near top
        self.add_box(x0, x1, y_front - 0.8, y_front + 1.4, z1 - 3.0, z1, ox, MAT_WOOD_DARK, 1)

    def finalize_outline(self) -> Image.Image:
        """Tambahkan siluet outline tipis 1 px agar batas blockout super tegas untuk AI."""
        arr = self.rgb.copy()
        fg = self.mat_id > 0
        pad = np.pad(fg, 1, constant_values=False)
        edge = (~fg) & (pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:])
        arr[edge] = (46, 30, 34)
        return Image.fromarray(arr, "RGB")


def build_house_regular(sc: SceneRenderer, ox: float) -> None:
    """Kolom 1 — Rumah Biasa (Rumah Warga / Arka)."""
    w, d = 92.0, 66.0
    x0, x1 = -0.5 * w, 0.5 * w
    y0, y1 = -d, 0.0
    # Stone foundation & plaster walls
    sc.add_box(x0, x1, y0, y1, 0.0, FOUND_H, ox, MAT_STONE, 1, wall_pattern="stone")
    sc.add_box(x0, x1, y0, y1, FOUND_H, WALL_H, ox, MAT_WALL, 1, wall_pattern="plaster", eave_shadow_z=WALL_H - 6.0)
    sc.add_timber_posts(x0, x1, y1, [x0 + 1.5, -2.0, x1 - 1.5], FOUND_H, WALL_H, ox)

    # Roof & dormer & chimney
    z_top = sc.add_side_gable_roof(x0, x1, y0, y1, WALL_H, ox)
    sc.add_dormer(cx=-18.0, y_center=-12.0, z_base=WALL_H + 10.0, ox=ox)
    sc.add_chimney(x0 + 62.0, x0 + 76.0, y0 + 10.0, y0 + 24.0, WALL_H + 14.0, z_top + 11.0, ox)

    # Porch, steps, door, window, barrel
    sc.add_porch_with_steps(x0 + 4.0, x1 - 4.0, y1, depth=14.0, porch_h=PORCH_H, step_cx=16.0, step_w=24.0, n_steps=2, ox=ox, railings=True)
    sc.add_door(cx=16.0, y_wall=y1, z_bot=PORCH_H, ox=ox)
    sc.add_window(cx=-22.0, y_wall=y1, z_bot=PORCH_H + 8.0, ox=ox, w=17.0, h=15.0)
    sc.add_barrel(cx=x1 + 1.0, cy=y1 + 11.0, z0=0.0, ox=ox)
    sc.add_planter_pot(cx=-2.0, cy=y1 + 9.0, z0=PORCH_H, ox=ox, pink=True)


def build_inn_l(sc: SceneRenderer, ox: float) -> None:
    """Kolom 2 — Penginapan / Rumah L (Hero Building ala owner_ref_inn.jpg)."""
    # Main body centered slightly left so right lean-to wing balances total column
    w, d = 120.0, 74.0
    x0, x1 = -0.5 * w - 10.0, 0.5 * w - 10.0
    y0, y1 = -d, 0.0

    # Main foundation & walls
    sc.add_box(x0, x1, y0, y1, 0.0, FOUND_H, ox, MAT_STONE, 1, wall_pattern="stone")
    sc.add_box(x0, x1, y0, y1, FOUND_H, WALL_H, ox, MAT_WALL, 1, wall_pattern="plaster", eave_shadow_z=WALL_H - 6.0)
    sc.add_timber_posts(x0, x1, y1, [x0 + 1.5, x0 + 36.0, x1 - 36.0, x1 - 1.5], FOUND_H, WALL_H, ox)

    # Right lean-to side wing (shed room)
    wx0, wx1 = x1, x1 + 20.0
    wy0, wy1 = y0 + 12.0, y1 - 6.0
    sc.add_box(wx0, wx1, wy0, wy1, 0.0, FOUND_H, ox, MAT_STONE, 1, wall_pattern="stone")
    sc.add_box(wx0, wx1, wy0, wy1, FOUND_H, 29.0, ox, MAT_WALL, 1, wall_pattern="plaster", eave_shadow_z=24.0)
    sc.add_lean_to_roof(wx0 - 1.0, wx1, wy0, wy1, z_back=41.0, z_front=27.5, ox=ox, eave_x=4.5, eave_y=4.5)

    # Main side-gable roof + prominent forward cross-gable over front bay
    z_top = sc.add_side_gable_roof(x0, x1, y0, y1, WALL_H, ox)
    gx_mid = 0.5 * (x0 + x1) + 4.0
    bay_y = y1 + 10.0
    sc.add_front_gable(gx_mid - 25.0, gx_mid + 25.0, y_back_join=-0.5 * d, y_front_wall=bay_y, wall_z=WALL_H, z_ridge=z_top - 2.0, ox=ox)
    # Cross-gable front projection ground walls under gable
    sc.add_box(gx_mid - 25.0, gx_mid + 25.0, y1, bay_y, 0.0, FOUND_H, ox, MAT_STONE, 1, wall_pattern="stone")
    sc.add_box(gx_mid - 25.0, gx_mid + 25.0, y1, bay_y, FOUND_H, WALL_H, ox, MAT_WALL, 1, wall_pattern="plaster", eave_shadow_z=WALL_H - 6.0)
    sc.add_timber_posts(gx_mid - 25.0, gx_mid + 25.0, bay_y, [gx_mid - 23.5, gx_mid + 23.5], FOUND_H, WALL_H, ox)

    # Dormer on left slope + 2 stone chimneys
    sc.add_dormer(cx=x0 + 21.0, y_center=-13.0, z_base=WALL_H + 10.5, ox=ox, w=16.0, d=14.0, h=12.0)
    sc.add_chimney(x0 + 6.0, x0 + 19.0, y0 + 8.0, y0 + 21.0, WALL_H + 12.0, z_top + 12.0, ox)
    sc.add_chimney(x1 - 18.0, x1 - 4.0, y0 + 8.0, y0 + 21.0, WALL_H + 12.0, z_top + 10.0, ox)

    # Wide veranda spanning full front (y1..y1+24) + 3 wide steps + double door at bay_y
    sc.add_porch_with_steps(x0 + 3.0, x1 - 3.0, y1, depth=24.0, porch_h=PORCH_H + 0.5, step_cx=gx_mid, step_w=32.0, n_steps=3, ox=ox, railings=True)
    sc.add_door(cx=gx_mid, y_wall=bay_y, z_bot=PORCH_H + 0.5, ox=ox, w=24.0, h=DOOR_H, double=True)
    sc.add_window(cx=x0 + 18.0, y_wall=y1, z_bot=PORCH_H + 8.5, ox=ox, w=16.0, h=14.5)
    sc.add_window(cx=x1 - 15.0, y_wall=y1, z_bot=PORCH_H + 8.5, ox=ox, w=15.0, h=14.5)
    sc.add_planter_pot(cx=gx_mid - 17.0, cy=bay_y + 7.5, z0=PORCH_H + 0.5, ox=ox, pink=False)
    sc.add_planter_pot(cx=gx_mid + 17.0, cy=bay_y + 7.5, z0=PORCH_H + 0.5, ox=ox, pink=True)
    sc.add_barrel(cx=x0 + 12.0, cy=y1 + 30.0, z0=0.0, ox=ox)
    sc.add_barrel(cx=x0 + 23.0, cy=y1 + 30.0, z0=0.0, ox=ox)


def build_blacksmith(sc: SceneRenderer, ox: float) -> None:
    """Kolom 3 — Pandai Besi Desa (50 deg top-down identik, bengkel kanan terbuka & terlihat jelas)."""
    w_main = 74.0
    w_wing = 44.0
    d = 66.0
    total_w = w_main + w_wing
    x0 = -0.5 * total_w
    x_mid = x0 + w_main
    x1 = x0 + total_w
    y0, y1 = -d, 0.0

    # Left living/shop house (identical wall height & roof angle)
    sc.add_box(x0, x_mid, y0, y1, 0.0, FOUND_H, ox, MAT_STONE, 1, wall_pattern="stone")
    sc.add_box(x0, x_mid, y0, y1, FOUND_H, WALL_H, ox, MAT_WALL, 1, wall_pattern="plaster", eave_shadow_z=WALL_H - 6.0)
    sc.add_timber_posts(x0, x_mid, y1, [x0 + 1.5, x_mid - 1.5], FOUND_H, WALL_H, ox)
    sc.add_side_gable_roof(x0, x_mid, y0, y1, WALL_H, ox)

    # Porch, door, window for main building
    sc.add_porch_with_steps(x0 + 4.0, x_mid - 4.0, y1, depth=13.0, porch_h=5.5, step_cx=x0 + 24.0, step_w=22.0, n_steps=2, ox=ox, railings=True, stone_deck=True)
    sc.add_door(cx=x0 + 24.0, y_wall=y1, z_bot=5.5, ox=ox)
    sc.add_window(cx=x0 + 54.0, y_wall=y1, z_bot=13.5, ox=ox, w=15.0, h=14.0, flower_box=False)

    # Right forge wing: shelter lean-to covers back half (-60..-22), open front apron (-22..+12) displays forge fire, anvil & trough!
    wy0 = y0 + 6.0
    y_roof_front = -22.0
    y_apron_front = y1 + 12.0
    # Stone floor apron with low stone curb on right side
    sc.add_box(x_mid, x1 + 2.0, wy0, y_apron_front, 0.0, 3.0, ox, MAT_STONE_DARK, 13, top_color=MAT_STONE, top_pattern="stone")
    sc.add_box(x1 - 1.0, x1 + 2.0, y_roof_front, y_apron_front, 3.0, 7.5, ox, MAT_STONE_DARK, 13, wall_pattern="stone")
    # Back stone wall & shelter lean-to roof
    sc.add_box(x_mid, x1, wy0, wy0 + 8.0, 3.0, 36.0, ox, MAT_STONE, 13, wall_pattern="stone")
    sc.add_box(x1 - 3.5, x1, y_roof_front - 2.0, y_roof_front + 1.5, 3.0, 31.0, ox, MAT_WOOD_DARK, 15)
    sc.add_lean_to_roof(x_mid, x1, wy0, y_roof_front, z_back=43.0, z_front=30.0, ox=ox, eave_x=5.0, eave_y=4.5)

    # Stone forge hearth protruding forward so glowing firebox sits in full view below the lean-to eave
    sc.add_box(x_mid + 8.0, x_mid + 34.0, wy0 + 16.0, -6.0, 3.0, 27.0, ox, MAT_STONE, 14, wall_pattern="stone", top_pattern="stone")
    sc.add_box(x_mid + 12.0, x_mid + 30.0, -7.0, -4.5, 5.0, 17.5, ox, MAT_SOOT, 14)
    sc.add_box(x_mid + 14.5, x_mid + 27.5, -6.5, -4.0, 6.5, 14.5, ox, MAT_FIRE, 14, unlit=True)
    sc.add_box(x_mid + 17.5, x_mid + 24.5, -6.0, -3.5, 7.5, 12.0, ox, MAT_FIRE_CORE, 14, unlit=True)

    # Tall stone chimney rising cleanly through the lean-to roof
    sc.add_chimney(x_mid + 13.0, x_mid + 29.0, wy0 + 18.0, wy0 + 34.0, 26.0, WALL_H + 34.0, ox)

    # Anvil on oak block & cooling water trough on open stone apron (completely visible from 50 deg!)
    sc.add_box(x_mid + 7.0, x_mid + 17.0, -0.5, 8.5, 3.0, 8.5, ox, MAT_WOOD_MED, 15, top_color=MAT_PORCH)
    sc.add_box(x_mid + 5.5, x_mid + 18.5, 0.5, 7.5, 8.5, 14.0, ox, MAT_IRON, 15)
    sc.add_box(x_mid + 24.0, x_mid + 39.0, -1.0, 9.5, 3.0, 11.0, ox, MAT_WOOD_DARK, 15, top_color=MAT_WATER)


def make_guides_image(clean: Image.Image, centers: list[float]) -> Image.Image:
    im = clean.copy()
    d = ImageDraw.Draw(im)
    v_wall_base = BASE_V
    v_wall_top = BASE_V - WALL_H * COS_P * SCALE
    v_porch = BASE_V - PORCH_H * COS_P * SCALE

    for v_line, col, lbl in (
        (v_wall_base, (0, 255, 255), "BASELINE DINDING DEPAN (z=0, y=0)"),
        (v_porch, (255, 255, 0), f"LANTAI TERAS (z={PORCH_H:.1f})"),
        (v_wall_top, (80, 255, 140), f"ATAS DINDING LANTAI 1 (z={WALL_H:.0f})"),
    ):
        for x in range(18, CANVAS_W - 18, 12):
            d.line([(x, v_line), (x + 6, v_line)], fill=col, width=2)
        d.text((22, v_line - 14), lbl, fill=col)

    labels = ["1. RUMAH BIASA (W=92)", "2. PENGINAPAN / RUMAH L (W=140)", "3. PANDAI BESI (W=114)"]
    for cx, t in zip(centers, labels):
        d.text((cx - 90, 20), t, fill=(255, 255, 255))
    d.text((22, CANVAS_H - 26), f"KAMERA 3D ORTOGRAFIS TERKUNCI: PITCH {PITCH_DEG:.0f}° | KEMIRINGAN ATAP {ROOF_DEG:.0f}° | SKALA {SCALE:.0f}x", fill=(255, 255, 255))
    return im


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    sc = SceneRenderer(CANVAS_W, CANVAS_H)
    centers = [280.0, 855.0, 1465.0]
    build_house_regular(sc, centers[0])
    build_inn_l(sc, centers[1])
    build_blacksmith(sc, centers[2])

    clean = sc.finalize_outline()
    guides = make_guides_image(clean, centers)

    p_clean = OUT_DIR / "blockout_3houses_ortho50.png"
    p_guides = OUT_DIR / "blockout_3houses_guides.png"
    clean.save(p_clean)
    guides.save(p_guides)
    print(f"Saved clean blockout: {p_clean} ({clean.size})")
    print(f"Saved guide blockout: {p_guides} ({guides.size})")


if __name__ == "__main__":
    main()

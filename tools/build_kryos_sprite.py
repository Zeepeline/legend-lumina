#!/usr/bin/env python3
"""Generator sprite sheet asli Bos Kryos (Naga Es Kuno) - esh_kryos.png.

Ukuran sel: 84x72 px, 4 kolom x 6 baris = 336x432 px.
Baris:
  0: idle  (4 frame) - bernapas, kepak sayap halus, uap es di moncong
  1: move  (4 frame) - langkah kaki bergantian, ekor & sayap berayun
  2: wind  (4 frame) - tarik leher & sayap, inti es berpendar di kerongkongan/mulut
  3: atk   (4 frame) - sambaran kepala ke kanan + semburan tombak kristal es
  4: hurt  (4 frame, 2 pertama dipakai hurt) - tersentak mundur
  5: alert (4 frame) - mengaum gagah membentangkan sayap kristal
"""

from __future__ import annotations
import math
from pathlib import Path
from PIL import Image

CW: int = 92
CH: int = 74
COLS: int = 4
ROWS: int = 6

TRANSPARENT = (0, 0, 0, 0)
OUTLINE = (15, 25, 46, 255)
DEEP = (27, 49, 88, 255)
DARK = (42, 82, 138, 255)
MID = (68, 132, 198, 255)
LIGHT = (112, 186, 240, 255)
ICE = (172, 230, 252, 255)
CORE = (234, 252, 255, 255)
EYE_GLOW = (130, 248, 255, 255)


def lerp_pt(a: tuple[float, float], b: tuple[float, float], t: float) -> tuple[float, float]:
    return (a[0] + (b[0] - a[0]) * t, a[1] + (b[1] - a[1]) * t)


def quad_bezier(
    p0: tuple[float, float], p1: tuple[float, float], p2: tuple[float, float], t: float
) -> tuple[float, float]:
    u = 1.0 - t
    return (
        u * u * p0[0] + 2 * u * t * p1[0] + t * t * p2[0],
        u * u * p0[1] + 2 * u * t * p1[1] + t * t * p2[1],
    )


class PixelCanvas:
    def __init__(self, w: int, h: int) -> None:
        self.w = w
        self.h = h
        self.px: list[list[tuple[int, int, int, int]]] = [
            [TRANSPARENT for _ in range(w)] for _ in range(h)
        ]

    def put(self, x: int, y: int, col: tuple[int, int, int, int]) -> None:
        if 0 <= x < self.w and 0 <= y < self.h:
            if col[3] == 255 or self.px[y][x][3] == 0:
                self.px[y][x] = col
            elif col[3] > 0:
                bg = self.px[y][x]
                a = col[3] / 255.0
                ba = bg[3] / 255.0
                oa = a + ba * (1.0 - a)
                if oa > 0.0:
                    r = int((col[0] * a + bg[0] * ba * (1.0 - a)) / oa)
                    g = int((col[1] * a + bg[1] * ba * (1.0 - a)) / oa)
                    b = int((col[2] * a + bg[2] * ba * (1.0 - a)) / oa)
                    self.px[y][x] = (r, g, b, int(oa * 255))

    def disc(
        self, cx: float, cy: float, r: float, col: tuple[int, int, int, int], ry: float | None = None
    ) -> None:
        ry_val = r if ry is None else ry
        if r <= 0.2 or ry_val <= 0.2:
            return
        x0 = max(0, int(math.floor(cx - r - 1)))
        x1 = min(self.w - 1, int(math.ceil(cx + r + 1)))
        y0 = max(0, int(math.floor(cy - ry_val - 1)))
        y1 = min(self.h - 1, int(math.ceil(cy + ry_val + 1)))
        for y in range(y0, y1 + 1):
            dy = (y - cy) / ry_val
            for x in range(x0, x1 + 1):
                dx = (x - cx) / r
                if dx * dx + dy * dy <= 1.0:
                    self.put(x, y, col)

    def shaded_tube(
        self,
        pts: list[tuple[float, float, float]],
        palette: list[tuple[int, int, int, int]],
        belly_col: tuple[int, int, int, int] | None = None,
    ) -> None:
        """Gambar tabung organik sepanjang daftar (x, y, radius) dengan pencahayaan atas-kiri."""
        # Pertama isi siluet dasar lalu shading per piksel terdekat ke segmen
        min_x = max(0, int(min(p[0] - p[2] - 2 for p in pts)))
        max_x = min(self.w - 1, int(max(p[0] + p[2] + 2 for p in pts)))
        min_y = max(0, int(min(p[1] - p[2] - 2 for p in pts)))
        max_y = min(self.h - 1, int(max(p[1] + p[2] + 2 for p in pts)))

        dense: list[tuple[float, float, float]] = []
        for i in range(len(pts) - 1):
            a, b = pts[i], pts[i + 1]
            steps = max(2, int(math.hypot(b[0] - a[0], b[1] - a[1]) * 2.2))
            for s in range(steps + 1):
                t = s / steps
                dense.append(
                    (
                        a[0] + (b[0] - a[0]) * t,
                        a[1] + (b[1] - a[1]) * t,
                        a[2] + (b[2] - a[2]) * t,
                    )
                )

        for y in range(min_y, max_y + 1):
            for x in range(min_x, max_x + 1):
                best_ratio = 999.0
                best_ny = 0.0
                best_nx = 0.0
                for cx, cy, cr in dense:
                    if cr <= 0.35:
                        continue
                    dx = x - cx
                    dy = y - cy
                    dist = math.hypot(dx, dy)
                    ratio = dist / cr
                    if ratio < best_ratio:
                        best_ratio = ratio
                        best_ny = dy / cr
                        best_nx = dx / cr
                if best_ratio <= 1.0:
                    if belly_col is not None and best_ny > 0.42 and best_nx > -0.25:
                        self.put(x, y, belly_col)
                        continue
                    # Pencahayaan dari atas-kanan sedikit (matahari es di atas kepala)
                    light_val = -best_ny * 0.72 + best_nx * 0.18 - best_ratio * 0.22
                    # Tekstur sisik halus
                    scale_tex = 0.08 if ((x + y * 2) % 4 == 0) else 0.0
                    lv = light_val + scale_tex
                    if lv > 0.30:
                        col = palette[3]
                    elif lv > -0.04:
                        col = palette[2]
                    elif lv > -0.36:
                        col = palette[1]
                    else:
                        col = palette[0]
                    self.put(x, y, col)

    def fill_poly(
        self, poly: list[tuple[float, float]], col: tuple[int, int, int, int]
    ) -> None:
        if len(poly) < 3:
            return
        min_y = max(0, int(math.floor(min(p[1] for p in poly))))
        max_y = min(self.h - 1, int(math.ceil(max(p[1] for p in poly))))
        n = len(poly)
        for y in range(min_y, max_y + 1):
            py = y + 0.5
            xs: list[float] = []
            for i in range(n):
                x1, y1 = poly[i]
                x2, y2 = poly[(i + 1) % n]
                if (y1 <= py < y2) or (y2 <= py < y1):
                    xs.append(x1 + (py - y1) * (x2 - x1) / (y2 - y1))
            xs.sort()
            for k in range(0, len(xs) - 1, 2):
                xa = max(0, int(math.ceil(xs[k] - 0.5)))
                xb = min(self.w - 1, int(math.floor(xs[k + 1] + 0.5)))
                for x in range(xa, xb + 1):
                    self.put(x, y, col)

    def line(
        self,
        p0: tuple[float, float],
        p1: tuple[float, float],
        col: tuple[int, int, int, int],
        width: float = 1.0,
    ) -> None:
        steps = max(1, int(math.hypot(p1[0] - p0[0], p1[1] - p0[1]) * 2.5))
        for i in range(steps + 1):
            t = i / steps
            x = p0[0] + (p1[0] - p0[0]) * t
            y = p0[1] + (p1[1] - p0[1]) * t
            if width <= 1.05:
                self.put(int(round(x)), int(round(y)), col)
            else:
                self.disc(x, y, width * 0.5, col)

    def crystal_spike(
        self,
        base_l: tuple[float, float],
        base_r: tuple[float, float],
        tip: tuple[float, float],
        bright: bool = True,
    ) -> None:
        mid_b = ((base_l[0] + base_r[0]) * 0.5, (base_l[1] + base_r[1]) * 0.5)
        # Sisi bayangan & sisi terang kristal
        self.fill_poly([base_l, mid_b, tip], LIGHT if bright else MID)
        self.fill_poly([mid_b, base_r, tip], CORE if bright else ICE)

    def apply_outline(self) -> None:
        """Tambahkan garis tepi 1px di sekeliling piksel solid (alpha >= 200)."""
        to_outline: list[tuple[int, int]] = []
        for y in range(self.h):
            for x in range(self.w):
                if self.px[y][x][3] >= 200:
                    continue
                touch_solid = False
                for ox, oy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + ox, y + oy
                    if 0 <= nx < self.w and 0 <= ny < self.h:
                        if self.px[ny][nx][3] >= 200 and self.px[ny][nx] != OUTLINE:
                            touch_solid = True
                            break
                if touch_solid:
                    to_outline.append((x, y))
        for x, y in to_outline:
            self.px[y][x] = OUTLINE


def draw_leg(
    c: PixelCanvas,
    hip: tuple[float, float],
    knee: tuple[float, float],
    foot: tuple[float, float],
    pal: list[tuple[int, int, int, int]],
    r_hip: float = 4.6,
    r_knee: float = 3.3,
    r_ank: float = 2.4,
    claws_ice: bool = True,
) -> None:
    c.shaded_tube(
        [(hip[0], hip[1], r_hip), (knee[0], knee[1], r_knee), (foot[0], foot[1], r_ank)],
        pal,
    )
    # Telapak & 3 cakar kristal menghadap kanan
    claw_col = ICE if claws_ice else MID
    tip_col = CORE if claws_ice else LIGHT
    c.disc(foot[0] + 1.5, foot[1] + 0.5, 2.3, pal[1], 1.6)
    for ox, oy in ((4.5, 1.2), (3.6, 2.0), (1.8, 2.2)):
        c.line((foot[0] + 1.0, foot[1] + 0.5), (foot[0] + ox, foot[1] + oy), claw_col, 1.3)
        c.put(int(round(foot[0] + ox)), int(round(foot[1] + oy)), tip_col)


def draw_wing(
    c: PixelCanvas,
    shoulder: tuple[float, float],
    apex: tuple[float, float],
    outer_tip: tuple[float, float],
    mid_tip: tuple[float, float],
    inner_tip: tuple[float, float],
    is_back: bool = False,
) -> None:
    mem_dark = DEEP if is_back else DARK
    mem_mid = DARK if is_back else MID
    mem_hi = MID if is_back else LIGHT
    bone_col = MID if is_back else ICE
    spike_col = LIGHT if is_back else CORE

    # Membran 3 panel dengan tepi bawah bergelombang/melengkung sayap naga (scalloped)
    root_low = (shoulder[0] - 2.5, shoulder[1] + 5.5)
    dip1 = (
        (outer_tip[0] + mid_tip[0]) * 0.5 + 3.2,
        (outer_tip[1] + mid_tip[1]) * 0.5 - 2.4,
    )
    dip2 = (
        (mid_tip[0] + inner_tip[0]) * 0.5 + 2.8,
        (mid_tip[1] + inner_tip[1]) * 0.5 - 2.2,
    )
    dip3 = (
        (inner_tip[0] + root_low[0]) * 0.5 + 1.8,
        (inner_tip[1] + root_low[1]) * 0.5 - 1.8,
    )
    c.fill_poly([shoulder, apex, outer_tip, dip1, mid_tip], mem_mid)
    c.fill_poly([shoulder, mid_tip, dip2, inner_tip, dip3, root_low], mem_dark)
    # Sorot kristal dekat tulang atas
    mid_upper = lerp_pt(apex, outer_tip, 0.55)
    c.fill_poly([shoulder, apex, mid_upper], mem_hi)

    # Garis tepi lipatan dalam antar-panel agar sayap tegas saat digabung badan
    if not is_back:
        c.line(outer_tip, dip1, OUTLINE, 1.0)
        c.line(dip1, mid_tip, OUTLINE, 1.0)
        c.line(mid_tip, dip2, OUTLINE, 1.0)
        c.line(dip2, inner_tip, OUTLINE, 1.0)
        c.line(inner_tip, dip3, OUTLINE, 1.0)
        c.line(dip3, root_low, OUTLINE, 1.0)
        # Tulang jari kristal
        c.line(shoulder, apex, OUTLINE, 2.6)
        c.line(apex, outer_tip, OUTLINE, 2.2)
        c.line(shoulder, apex, bone_col, 1.6)
        c.line(apex, outer_tip, bone_col, 1.4)
        c.line(apex, mid_tip, bone_col, 1.2)
        c.line(lerp_pt(shoulder, apex, 0.65), inner_tip, LIGHT, 1.1)
        # Taji kristal di puncak sayap & ujung tulang jari
        c.crystal_spike(
            (apex[0] - 1.6, apex[1] + 1.2),
            (apex[0] + 1.6, apex[1] + 0.8),
            (apex[0] - 1.2, apex[1] - 4.5),
            bright=True,
        )
        c.put(int(round(outer_tip[0])), int(round(outer_tip[1])), spike_col)
        c.put(int(round(mid_tip[0])), int(round(mid_tip[1])), ICE)
    else:
        c.line(shoulder, apex, bone_col, 1.4)
        c.line(apex, outer_tip, bone_col, 1.2)


def draw_kryos_frame(row: int, col: int) -> Image.Image:
    c = PixelCanvas(CW, CH)
    body_pal = [DEEP, DARK, MID, LIGHT]
    back_pal = [OUTLINE, DEEP, DARK, MID]

    # Parameter pose default (idle frame 0)
    body_dx = 0.0
    body_dy = 0.0
    head_dx = 0.0
    head_dy = 0.0
    jaw_open = 1.2
    wing_lift = 0.0  # negatif = naik tinggi, positif = turun/ke depan
    wing_spread = 0.0
    tail_wave = 0.0
    step_phase = 0.0
    front_paw_raise = 0.0
    throat_glow = 0.0
    breath_stage = 0  # 0 none, 1 puff kecil, 2 charge orb, 3 ice lance blast
    recoil = 0.0

    if row == 0:  # IDLE (4f)
        bob = [0.0, -1.2, -1.6, -0.6][col]
        body_dy = bob
        head_dy = bob * 1.15
        wing_lift = [0.0, -2.5, -3.5, -1.2][col]
        tail_wave = [0.0, 1.8, 0.4, -1.6][col]
        jaw_open = [1.0, 1.5, 2.0, 1.2][col]
        if col in (2, 3):
            breath_stage = 1
    elif row == 1:  # MOVE (4f)
        step_phase = col * (math.pi * 0.5)
        body_dy = -abs(math.sin(step_phase)) * 1.4
        head_dx = 1.5
        head_dy = body_dy + 0.6
        wing_lift = [-2.0, 1.5, -2.5, 1.2][col]
        wing_spread = [1.5, -1.0, 1.5, -1.0][col]
        tail_wave = math.sin(step_phase) * 2.6
        jaw_open = 1.4
    elif row == 2:  # WIND (4f) - tarik mundur & kumpulkan es di mulut/tenggorokan
        prog = (col + 1) / 4.0
        body_dx = -3.2 * prog
        body_dy = -1.8 * prog
        head_dx = -5.0 * prog
        head_dy = -4.2 * prog
        jaw_open = 1.5 + 3.8 * prog
        wing_lift = -6.5 * prog
        wing_spread = 3.5 * prog
        tail_wave = -2.5 * prog
        throat_glow = prog
        breath_stage = 2
        front_paw_raise = 2.5 * prog
    elif row == 3:  # ATK (4f) - sambar ke kanan + semburan kristal es
        if col == 0:
            body_dx, body_dy = 3.5, 0.5
            head_dx, head_dy = 7.5, 1.8
            jaw_open = 5.5
            wing_lift, wing_spread = 3.0, -3.0
            throat_glow = 1.0
            breath_stage = 3
        elif col == 1:
            body_dx, body_dy = 4.5, 1.0
            head_dx, head_dy = 9.0, 2.5
            jaw_open = 6.0
            wing_lift, wing_spread = 4.2, -4.0
            throat_glow = 0.9
            breath_stage = 4
        elif col == 2:
            body_dx, body_dy = 3.0, 0.5
            head_dx, head_dy = 6.5, 1.8
            jaw_open = 4.2
            wing_lift, wing_spread = 2.0, -2.0
            throat_glow = 0.4
            breath_stage = 5
        else:
            body_dx, body_dy = 1.0, 0.0
            head_dx, head_dy = 2.2, 0.6
            jaw_open = 1.8
            wing_lift, wing_spread = -0.5, 0.0
    elif row == 4:  # HURT (col 0,1 tersentak, col 2,3 merunduk)
        if col == 0:
            recoil = 1.0
            body_dx, body_dy = -4.0, -1.0
            head_dx, head_dy = -5.5, -5.0
            jaw_open = 4.5
            wing_lift = -4.0
            front_paw_raise = 4.0
        elif col == 1:
            recoil = 0.7
            body_dx, body_dy = -3.0, 0.5
            head_dx, head_dy = -4.0, -3.0
            jaw_open = 3.2
            wing_lift = -2.0
            front_paw_raise = 2.0
        else:
            body_dx, body_dy = -2.0, 4.5
            head_dx, head_dy = -1.0, 6.5
            jaw_open = 1.5
            wing_lift = 5.5
    elif row == 5:  # ALERT (4f) - mengaum membentang sayap
        roar = [0.3, 0.85, 1.0, 0.65][col]
        body_dy = -2.5 * roar
        head_dx = -1.0 * roar
        head_dy = -6.0 * roar
        jaw_open = 1.5 + 5.0 * roar
        wing_lift = -7.5 * roar
        wing_spread = 4.0 * roar
        throat_glow = 0.55 * roar
        front_paw_raise = 3.0 * roar

    ground_y = 67.0
    ox_base = 4.0
    hip = (29.0 + ox_base + body_dx, 48.0 + body_dy)
    chest = (46.0 + ox_base + body_dx, 43.0 + body_dy)
    shoulder = (43.0 + ox_base + body_dx, 38.0 + body_dy)
    neck_mid = (52.0 + ox_base + (body_dx + head_dx) * 0.55, 32.0 + (body_dy + head_dy) * 0.6)
    head_pos = (56.5 + ox_base + head_dx, 26.0 + head_dy)

    # 1) SAYAP BELAKANG
    bw_sh = (shoulder[0] + 2.0, shoulder[1] - 2.0)
    bw_ap = (28.0 + ox_base + body_dx - wing_spread * 0.7, 14.0 + body_dy + wing_lift * 0.9)
    bw_out = (12.0 + ox_base + body_dx - wing_spread, 17.5 + body_dy + wing_lift * 1.1)
    bw_mid = (17.0 + ox_base + body_dx - wing_spread * 0.6, 28.5 + body_dy + wing_lift * 0.7)
    bw_in = (25.0 + ox_base + body_dx, 36.0 + body_dy + wing_lift * 0.4)
    draw_wing(c, bw_sh, bw_ap, bw_out, bw_mid, bw_in, is_back=True)

    # 2) KAKI BELAKANG (SISI JAUH)
    s_back = math.sin(step_phase + math.pi) if row == 1 else 0.0
    s_front = math.sin(step_phase) if row == 1 else 0.0
    draw_leg(
        c,
        (hip[0] + 2.0, hip[1] + 1.0),
        (hip[0] - 1.5 + s_front * 2.5, 57.5 + body_dy * 0.4),
        (hip[0] + 2.5 + s_front * 4.5, ground_y - max(0.0, s_front) * 2.5),
        back_pal,
        4.0,
        2.9,
        2.1,
        claws_ice=False,
    )
    draw_leg(
        c,
        (chest[0] + 2.0, chest[1] + 4.0),
        (chest[0] + 0.5 + s_back * 2.5, 56.5 + body_dy * 0.4),
        (chest[0] + 7.0 + s_back * 4.5, ground_y - max(0.0, s_back) * 2.5),
        back_pal,
        3.8,
        2.8,
        2.0,
        claws_ice=False,
    )

    # 3) EKOR PANJANG BERDURI KRISTAL
    t_p0 = (hip[0] - 3.0, hip[1] + 1.0)
    t_p1 = (13.0 + ox_base + body_dx * 0.6, 55.5 + tail_wave * 0.7)
    t_p2 = (6.5 + ox_base + body_dx * 0.3, 36.5 - tail_wave)
    tail_pts: list[tuple[float, float, float]] = []
    for i in range(9):
        t = i / 8.0
        px, py = quad_bezier(t_p0, t_p1, t_p2, t)
        rad = 5.2 * (1.0 - t * 0.72)
        tail_pts.append((px, py, rad))
    c.shaded_tube(tail_pts, body_pal, belly_col=ICE)
    # Duri es di sepanjang ekor + mata tombak es di ujung ekor
    for idx in (2, 4, 6):
        tx, ty, tr = tail_pts[idx]
        c.crystal_spike((tx - 1.5, ty - tr * 0.5), (tx + 1.5, ty - tr * 0.5), (tx - 1.8, ty - tr - 4.2))
    tip_x, tip_y, _ = tail_pts[-1]
    c.crystal_spike((tip_x - 2.2, tip_y + 1.8), (tip_x + 2.2, tip_y + 0.8), (tip_x - 1.5, tip_y - 5.5), bright=True)

    # 4) BADAN & LEHER BERPELAT KRISTAL
    spine_pts = [
        (hip[0] - 2.0, hip[1], 6.4),
        ((hip[0] + chest[0]) * 0.5, (hip[1] + chest[1]) * 0.5 + 1.2, 7.6),
        (chest[0], chest[1], 7.8),
        (neck_mid[0], neck_mid[1], 5.4),
        (head_pos[0] - 2.5, head_pos[1] + 2.0, 4.4),
    ]
    throat_col = CORE if throat_glow > 0.55 else ICE
    c.shaded_tube(spine_pts, body_pal, belly_col=throat_col)

    # Garis segmen pelat dada es
    for seg_t in (0.25, 0.5, 0.75):
        sx = chest[0] + (neck_mid[0] - chest[0]) * seg_t + 3.2
        sy = chest[1] + (neck_mid[1] - chest[1]) * seg_t + 2.8
        c.line((sx - 2.5, sy - 0.8), (sx + 1.5, sy + 1.0), DARK, 1.0)
    if throat_glow > 0.25:
        # Pendaran kristal es di leher & dada saat windup/atk
        c.disc(neck_mid[0] + 3.0, neck_mid[1] + 2.0, 2.2 + throat_glow * 1.4, CORE)
        c.disc(chest[0] + 4.5, chest[1] + 1.5, 1.8 + throat_glow * 1.0, ICE)

    # Sirip/duri kristal punggung sepanjang punggung & leher
    spike_anchors = [
        (hip[0] + 1.0, hip[1] - 5.5, -2.5, -5.8),
        ((hip[0] + chest[0]) * 0.5 + 1.0, (hip[1] + chest[1]) * 0.5 - 6.2, -2.2, -6.8),
        (chest[0] - 1.0, chest[1] - 6.8, -2.0, -6.2),
        (neck_mid[0] - 2.5, neck_mid[1] - 4.2, -2.2, -5.0),
    ]
    for ax, ay, ox, oy in spike_anchors:
        c.crystal_spike((ax - 2.0, ay + 1.0), (ax + 2.0, ay + 1.0), (ax + ox, ay + oy), bright=True)

    # 5) KAKI SISI DEPAN (PAHA & SIKU REPTIL KEKAR)
    # Kaki belakang dekat
    draw_leg(
        c,
        (hip[0] - 1.0, hip[1] + 2.0),
        (hip[0] - 5.5 + s_back * 3.0, 58.0 + body_dy * 0.4),
        (hip[0] - 1.5 + s_back * 5.0, ground_y - max(0.0, s_back) * 3.0),
        body_pal,
        5.0,
        3.5,
        2.5,
        claws_ice=True,
    )
    # Kaki depan dekat (siku sedikit menekuk ke belakang, telapak maju kokoh)
    fp_foot_y = ground_y - max(0.0, s_front) * 3.0 - front_paw_raise
    fp_foot_x = chest[0] + 3.5 + s_front * 5.0 + front_paw_raise * 1.2
    draw_leg(
        c,
        (chest[0] - 1.0, chest[1] + 3.5),
        (chest[0] - 2.2 + s_front * 2.5, 56.5 - front_paw_raise * 0.7),
        (fp_foot_x, fp_foot_y),
        body_pal,
        4.6,
        3.3,
        2.4,
        claws_ice=True,
    )

    # 6) KEPALA NAGA KUNO, MAHKOTA TANDUK ES, & RAHANG
    hx, hy = head_pos
    # Tanduk belakang jauh
    c.crystal_spike((hx - 2.0, hy - 3.5), (hx + 1.5, hy - 2.5), (hx - 9.5, hy - 10.5), bright=False)
    # Rahang bawah (terbuka sesuai jaw_open)
    jaw_tip = (hx + 11.5, hy + 4.2 + jaw_open * 0.85)
    jaw_base = (hx - 1.0, hy + 3.2)
    c.shaded_tube([(jaw_base[0], jaw_base[1], 2.8), (jaw_tip[0] - 1.5, jaw_tip[1], 1.9)], body_pal)
    # Lidah / rongga mulut es menyala saat membuka mulut
    if jaw_open >= 2.2:
        mouth_col = CORE if throat_glow > 0.35 else DARK
        c.fill_poly(
            [(hx + 2.0, hy + 1.5), (hx + 10.5, hy + 1.5), (jaw_tip[0] - 1.0, jaw_tip[1] - 1.0)],
            mouth_col,
        )
    # Tengkorak atas & moncong naga
    snout_tip = (hx + 13.0, hy + 0.5 - jaw_open * 0.15)
    c.shaded_tube(
        [(hx - 2.0, hy - 0.5, 5.0), (hx + 5.5, hy - 0.6, 4.1), (snout_tip[0], snout_tip[1], 2.5)],
        body_pal,
    )
    # Pelindung hidung & jambul kristal di moncong
    c.crystal_spike(
        (snout_tip[0] - 2.5, snout_tip[1] - 1.2),
        (snout_tip[0] + 0.5, snout_tip[1] - 0.8),
        (snout_tip[0] + 1.2, snout_tip[1] - 4.2),
        bright=True,
    )
    # Tanduk mahkota es utama menyapu gagah ke kiri-atas
    c.crystal_spike((hx - 3.5, hy - 2.0), (hx + 1.0, hy - 3.2), (hx - 12.5, hy - 9.0), bright=True)
    # Duri pipi kristal
    c.crystal_spike((hx - 3.5, hy + 1.0), (hx - 1.0, hy + 2.8), (hx - 8.0, hy + 3.8), bright=True)
    # Taring es atas & bawah
    c.put(int(round(hx + 10.5)), int(round(hy + 2.2)), CORE)
    c.put(int(round(hx + 7.5)), int(round(hy + 2.0)), ICE)
    if jaw_open >= 2.5:
        c.put(int(round(jaw_tip[0] - 1.5)), int(round(jaw_tip[1] - 1.5)), CORE)
    # Alis tegas & mata naga cyan-putih menyala
    c.line((hx + 2.0, hy - 2.5), (hx + 6.5, hy - 1.8), OUTLINE, 1.2)
    c.put(int(round(hx + 4.0)), int(round(hy - 1.0)), EYE_GLOW)
    c.put(int(round(hx + 5.0)), int(round(hy - 1.0)), CORE)

    # 7) SAYAP DEPAN KRISTAL (membentang megah ke kiri-atas agar kepala kanan tetap terbaca 100% bersih)
    fw_sh = (shoulder[0] - 1.5, shoulder[1] - 1.0)
    fw_ap = (23.5 + ox_base + body_dx - wing_spread * 0.75, 10.5 + body_dy + wing_lift)
    fw_out = (6.5 + ox_base + body_dx - wing_spread * 0.95, 15.0 + body_dy + wing_lift * 1.1)
    fw_mid = (12.5 + ox_base + body_dx - wing_spread * 0.65, 27.5 + body_dy + wing_lift * 0.75)
    fw_in = (22.0 + ox_base + body_dx - wing_spread * 0.3, 36.0 + body_dy + wing_lift * 0.45)
    draw_wing(c, fw_sh, fw_ap, fw_out, fw_mid, fw_in, is_back=False)

    # Garis kontur pemisah dagu/leher & bahu depan agar anatomi sangat tajam
    c.line((hx - 1.0, hy + 4.2 + jaw_open * 0.3), (hx + 6.0, hy + 4.0 + jaw_open * 0.5), OUTLINE, 1.0)
    c.line((chest[0] - 4.0, chest[1] + 1.5), (chest[0] - 2.5, chest[1] + 7.0), OUTLINE, 1.0)

    # Terapkan siluet outline 1px pada seluruh tubuh Kryos
    c.apply_outline()

    # 8) EFEK NAPAS ES / CHARGE / SEMBURAN KRISTAL (digambar setelah outline badan supaya bercahaya murni)
    mx = snout_tip[0] + 1.5
    my = snout_tip[1] + 2.0 + jaw_open * 0.35
    if breath_stage == 1:
        # Kepulan uap dingin kecil saat idle
        puff_off = (col - 2) * 2.5
        c.disc(mx + 2.5 + puff_off, my - 0.5, 1.8, (172, 230, 252, 165))
        c.put(int(round(mx + 5.0 + puff_off)), int(round(my - 1.5)), (234, 252, 255, 190))
    elif breath_stage == 2:
        # Bola kondensasi es saat windup + butir kristal tersedot
        orb_r = 1.6 + col * 0.95
        c.disc(mx + 1.0, my, orb_r + 1.4, (112, 186, 240, 150))
        c.disc(mx + 1.0, my, orb_r, ICE)
        c.disc(mx + 1.0, my, max(1.0, orb_r - 1.1), CORE)
        for k in range(3):
            ang = col * 0.9 + k * 2.1
            dist = 7.5 - col * 1.1
            px = int(round(mx + 1.5 + math.cos(ang) * dist))
            py = int(round(my + math.sin(ang) * dist * 0.7))
            c.put(px, py, CORE if k == 0 else ICE)
    elif breath_stage in (3, 4, 5):
        # Semburan kristal es tajam di frame serang!
        reach = {3: 11.5, 4: 15.5, 5: 10.0}[breath_stage]
        bx1 = min(CW - 3.0, mx + reach)
        c.fill_poly(
            [(mx - 1.0, my - 1.5), (bx1 - 3.5, my - 4.2), (bx1 + 1.5, my), (bx1 - 3.5, my + 4.2), (mx - 1.0, my + 1.5)],
            ICE,
        )
        c.fill_poly(
            [(mx, my - 0.8), (bx1 - 4.0, my - 2.2), (bx1 + 0.5, my), (bx1 - 4.0, my + 2.2), (mx, my + 0.8)],
            CORE,
        )
        # Garis tepi semburan kristal tipis & pecahan serpihan es
        c.line((mx - 0.5, my - 1.8), (bx1 + 1.5, my), LIGHT, 1.0)
        c.line((mx - 0.5, my + 1.8), (bx1 + 1.5, my), LIGHT, 1.0)
        for oy in (-5, 5):
            c.put(int(round(min(CW - 2.0, mx + reach * 0.55))), int(round(my + oy)), CORE)
            c.put(int(round(min(CW - 2.0, mx + reach * 0.35))), int(round(my + oy * 0.7)), ICE)

    # Bayangan lembut di tanah di bawah tubuh (di belakang piksel kosong saja)
    for y in range(66, 72):
        dy = (y - 68.5) / 2.8
        for x in range(20, 72):
            dx = (x - (45.0 + body_dx * 0.5)) / 22.0
            if dx * dx + dy * dy <= 1.0 and c.px[y][x][3] == 0:
                c.px[y][x] = (14, 22, 40, 95)

    if recoil > 0.0:
        # Sedikit kilat es pecah saat terkena serangan
        c.put(int(round(hx + 2.0)), int(round(hy - 8.0)), CORE)
        c.put(int(round(hx - 4.0)), int(round(hy - 6.0)), ICE)

    img = Image.new("RGBA", (CW, CH), TRANSPARENT)
    flat: list[tuple[int, int, int, int]] = []
    for y in range(CH):
        flat.extend(c.px[y])
    img.putdata(flat)
    return img


def main() -> None:
    root = Path(__file__).resolve().parents[1]
    out_path = root / "godot" / "assets" / "art" / "monsters" / "esh_kryos.png"
    sheet = Image.new("RGBA", (CW * COLS, CH * ROWS), TRANSPARENT)
    for r in range(ROWS):
        for c_idx in range(COLS):
            frame_img = draw_kryos_frame(r, c_idx)
            sheet.paste(frame_img, (c_idx * CW, r * CH))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path)
    print(f"Saved {out_path} ({sheet.size[0]}x{sheet.size[1]})")


if __name__ == "__main__":
    main()

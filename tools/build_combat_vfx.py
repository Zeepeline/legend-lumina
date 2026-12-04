#!/usr/bin/env python3
"""Generator spritesheet VFX tempur pixel-art tajam (Nearest, tanpa anti-aliasing)
untuk Legenda Lumina — mengikuti standar skill `pixel-combat-vfx` & `vfx_mastery_bible.md`.

Menghasilkan 4 lembar PNG di `godot/assets/art/vfx/`:
  1. vfx_swing_combo.png (192x180, 5 baris x 4 kolom, sel 48x36)
  2. vfx_hit_impact.png  (240x72,  2 baris x 5 kolom, sel 48x36)
  3. vfx_charge_spin.png (588x96,  2 baris x 7 kolom, sel 84x48 — depan & belakang Saint11)
  4. vfx_fire_burst.png  (216x36,  1 baris x 6 kolom, sel 36x36 — ledakan 4 lapis Saint11)
"""

from __future__ import annotations

import math
import os
from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
OUT_DIR = ROOT / "godot" / "assets" / "art" / "vfx"
PREVIEW_PATH = Path(
    os.environ.get(
        "VFX_PREVIEW_OUT",
        "/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch/vfx_sheets_preview.png",
    )
)

# Palet ketat tanpa anti-aliasing
TRANSPARENT = (0, 0, 0, 0)
WHITE = (255, 255, 255, 255)
ICE = (204, 232, 255, 255)       # #CCE8FF — pinggiran angin/bilah tajam
STEEL_LIGHT = (148, 178, 214, 255)
STEEL_BACK = (90, 105, 136, 255)  # #5A6988 — lapisan belakang Saint11 (depth)
STEEL_BACK_HI = (126, 146, 182, 255)
INK = (28, 24, 36, 255)           # #1C1824 — kontras 1 frame impact

GOLD_PALE = (255, 242, 178, 255)  # #FFF2B2 — aksen Finisher / Crit
GOLD_BRIGHT = (255, 224, 96, 255) # #FFE060
GOLD_DEEP = (232, 168, 44, 255)

FIRE_INK = (44, 20, 26, 255)
FIRE_YELLOW = (255, 240, 102, 255)
FIRE_ORANGE = (255, 122, 26, 255)
FIRE_RED = (196, 43, 28, 255)
SMOKE_HI = (118, 104, 114, 255)
SMOKE_MID = (82, 70, 82, 255)
SMOKE_DARK = (54, 44, 56, 255)


def put(img: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), col)


def put_line(
    img: Image.Image,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    col: tuple[int, int, int, int],
    thick: int = 1,
) -> None:
    dx = abs(x1 - x0)
    dy = abs(y1 - y0)
    sx = 1 if x0 < x1 else -1
    sy = 1 if y0 < y1 else -1
    err = dx - dy
    x, y = x0, y0
    while True:
        if thick <= 1:
            put(img, x, y, col)
        else:
            r = thick // 2
            for oy in range(-r, r + 1):
                for ox in range(-r, r + 1):
                    if abs(ox) + abs(oy) <= r + (thick % 2):
                        put(img, x + ox, y + oy, col)
        if x == x1 and y == y1:
            break
        e2 = 2 * err
        if e2 > -dy:
            err -= dy
            x += sx
        if e2 < dx:
            err += dx
            y += sy


def draw_glint(
    img: Image.Image,
    cx: int,
    cy: int,
    arm: int,
    col: tuple[int, int, int, int] = WHITE,
    core: tuple[int, int, int, int] = WHITE,
) -> None:
    put(img, cx, cy, core)
    for d in range(1, arm + 1):
        put(img, cx - d, cy, col)
        put(img, cx + d, cy, col)
        put(img, cx, cy - d, col)
        put(img, cx, cy + d, col)
    if arm >= 3:
        for ox, oy in ((-1, -1), (1, -1), (-1, 1), (1, 1)):
            put(img, cx + ox, cy + oy, core)


def draw_filled_circle(
    img: Image.Image,
    cx: float,
    cy: float,
    rad: float,
    col: tuple[int, int, int, int],
) -> None:
    x0 = int(math.floor(cx - rad - 1))
    x1 = int(math.ceil(cx + rad + 1))
    y0 = int(math.floor(cy - rad - 1))
    y1 = int(math.ceil(cy + rad + 1))
    r2 = rad * rad
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            if (x - cx) ** 2 + (y - cy) ** 2 <= r2:
                put(img, x, y, col)


def draw_tapered_crescent(
    img: Image.Image,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    a_start_deg: float,
    a_end_deg: float,
    max_thick: float,
    core_col: tuple[int, int, int, int] = WHITE,
    edge_col: tuple[int, int, int, int] = ICE,
    lead_bias: float = 0.72,
    hollow_ratio: float = 0.0,
    broken_gaps: list[tuple[float, float]] | None = None,
    inner_spikes: list[tuple[float, float]] | None = None,
) -> None:
    """Gambar busur sabit aerodinamis berbasis koordinat polar (tajam & meruncing alami)."""
    a0 = math.radians(a_start_deg)
    a1 = math.radians(a_end_deg)
    span = a1 - a0
    steps = max(48, int(abs(a_end_deg - a_start_deg) * 2.2))

    # Kumpulkan titik piksel inti & tepi
    edge_pts: set[tuple[int, int]] = set()
    core_pts: set[tuple[int, int]] = set()

    for i in range(steps + 1):
        t = i / steps  # 0 = ekor lama, 1 = ujung leading aktif
        if broken_gaps:
            skip = False
            for g0, g1 in broken_gaps:
                if g0 <= t <= g1:
                    skip = True
                    break
            if skip:
                continue

        ang = a0 + span * t
        # Profil ketebalan asimetris: tipis tajam di ekor (t=0), tebal penuh dekat lead_bias, meruncing ke ujung (t=1)
        if t <= lead_bias:
            u = t / max(0.01, lead_bias)
            profile = math.pow(u, 1.35)
        else:
            u = (1.0 - t) / max(0.01, 1.0 - lead_bias)
            profile = math.pow(u, 0.75)

        thick = max_thick * profile
        if thick < 0.45:
            continue

        # Tambahan gigi/duri dalam Saint11 bila diminta
        extra_in = 0.0
        if inner_spikes:
            for sp_t, sp_len in inner_spikes:
                dist_t = abs(t - sp_t)
                if dist_t < 0.07:
                    extra_in = max(extra_in, sp_len * (1.0 - dist_t / 0.07))

        # Sampel radial dari tepi luar (0) ke tepi dalam (thick + extra_in)
        total_w = thick + extra_in
        r_steps = max(2, int(total_w * 2.4) + 1)
        ca = math.cos(ang)
        sa = math.sin(ang)

        for j in range(r_steps + 1):
            rf = j / r_steps  # 0 = tepi luar, 1 = tepi dalam
            if hollow_ratio > 0.0 and 0.30 < rf < (0.30 + hollow_ratio * 0.45):
                continue
            r_in = rf * total_w
            y_scale = max(0.58, ry / max(1.0, rx))
            px = int(round(cx + ca * max(1.0, rx - r_in)))
            py = int(round(cy + sa * max(1.0, ry - r_in * y_scale)))
            # Bagian luar & leading = core_col, bagian dalam/ekor = edge_col
            if rf <= 0.62 and t >= 0.18:
                core_pts.add((px, py))
            else:
                edge_pts.add((px, py))

    for px, py in edge_pts:
        put(img, px, py, edge_col)
    for px, py in core_pts:
        put(img, px, py, core_col)


def draw_ellipse_ring(
    img: Image.Image,
    cx: float,
    cy: float,
    rx: float,
    ry: float,
    col: tuple[int, int, int, int],
    a_start_deg: float = 0.0,
    a_end_deg: float = 360.0,
    thick: int = 1,
    gaps_deg: list[tuple[float, float]] | None = None,
) -> None:
    steps = max(48, int(abs(a_end_deg - a_start_deg) * 1.5))
    for i in range(steps + 1):
        deg = a_start_deg + (a_end_deg - a_start_deg) * (i / steps)
        norm_deg = deg % 360.0
        if gaps_deg:
            skipped = False
            for g0, g1 in gaps_deg:
                if g0 <= norm_deg <= g1:
                    skipped = True
                    break
            if skipped:
                continue
        rad = math.radians(deg)
        for ti in range(thick):
            px = int(round(cx + math.cos(rad) * max(1.0, rx - ti * 0.85)))
            py = int(round(cy + math.sin(rad) * max(1.0, ry - ti * 0.85)))
            put(img, px, py, col)


def draw_tapered_spike(
    img: Image.Image,
    x0: float,
    y0: float,
    ang_deg: float,
    length: float,
    base_half_w: float,
    core_col: tuple[int, int, int, int],
    edge_col: tuple[int, int, int, int] | None = None,
) -> None:
    rad = math.radians(ang_deg)
    dx, dy = math.cos(rad), math.sin(rad)
    nx, ny = -dy, dx
    steps = max(8, int(length * 2.5))
    for i in range(steps + 1):
        t = i / steps
        w = base_half_w * (1.0 - t)
        cx = x0 + dx * (length * t)
        cy = y0 + dy * (length * t)
        w_steps = max(1, int(w * 2.5))
        for j in range(-w_steps, w_steps + 1):
            frac = j / max(1, w_steps)
            px = int(round(cx + nx * (w * frac)))
            py = int(round(cy + ny * (w * frac)))
            if edge_col is not None and abs(frac) > 0.65 and t > 0.15:
                put(img, px, py, edge_col)
            else:
                put(img, px, py, core_col)


# ==============================================================================
# 1. vfx_swing_combo.png (5 baris x 4 kolom, sel 48x36)
# ==============================================================================
def build_swing_combo_sheet() -> Image.Image:
    cw, ch = 48, 36
    sheet = Image.new("RGBA", (cw * 4, ch * 5), TRANSPARENT)

    def place(col: int, row: int, cell: Image.Image) -> None:
        sheet.paste(cell, (col * cw, row * ch))

    # --- ROW 0: Hit 1 Downward Diagonal Crescent ---
    for col in range(4):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            draw_tapered_crescent(c, 16, 18, 19, 14, -92, -22, 3.8, WHITE, ICE, 0.78)
            draw_glint(c, 29, 7, 2, ICE, WHITE)
        elif col == 1:
            draw_tapered_crescent(c, 15, 18, 22, 15, -96, 62, 7.2, WHITE, ICE, 0.74)
            draw_glint(c, 30, 29, 2, WHITE, WHITE)
            for mx, my in ((39, 13), (40, 22), (34, 6)):
                put(c, mx, my, WHITE)
            put(c, 40, 14, ICE)
        elif col == 2:
            draw_tapered_crescent(
                c, 15, 18, 23, 15, -45, 76, 3.8, WHITE, ICE, 0.80,
                hollow_ratio=0.55, broken_gaps=[(0.12, 0.24), (0.48, 0.56)],
            )
            for dx, dy in ((24, 5), (32, 8), (41, 17), (38, 27)):
                put(c, dx, dy, ICE)
            put(c, 35, 31, WHITE)
        else:
            for mx, my, col_p in (
                (35, 10, ICE), (41, 19, WHITE), (37, 28, ICE),
                (30, 32, WHITE), (22, 32, ICE), (39, 15, ICE),
            ):
                put(c, mx, my, col_p)
            put(c, 36, 29, WHITE)
        place(col, 0, c)

    # --- ROW 1: Hit 2 Reverse Upward Sweep ---
    for col in range(4):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            draw_tapered_crescent(c, 16, 18, 19, 14, 92, 22, 3.8, WHITE, ICE, 0.78)
            draw_glint(c, 29, 29, 2, ICE, WHITE)
        elif col == 1:
            draw_tapered_crescent(c, 15, 18, 22, 15, 96, -60, 7.2, WHITE, ICE, 0.74)
            draw_glint(c, 30, 6, 3, ICE, WHITE)
            for mx, my in ((39, 22), (40, 13), (35, 29)):
                put(c, mx, my, WHITE)
            put(c, 40, 21, ICE)
        elif col == 2:
            draw_tapered_crescent(
                c, 15, 18, 23, 15, 42, -74, 3.8, WHITE, ICE, 0.80,
                hollow_ratio=0.55, broken_gaps=[(0.15, 0.27), (0.52, 0.62)],
            )
            for dx, dy in ((25, 31), (33, 27), (41, 18), (37, 8)):
                put(c, dx, dy, ICE)
            put(c, 34, 5, WHITE)
        else:
            for mx, my, col_p in (
                (34, 27, ICE), (41, 17, WHITE), (37, 8, ICE),
                (30, 4, WHITE), (23, 5, ICE), (39, 21, ICE),
            ):
                put(c, mx, my, col_p)
        place(col, 1, c)

    # --- ROW 2: Hit 3 Wide Horizontal Sweep ---
    for col in range(4):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            draw_tapered_crescent(c, 14, 18, 24, 12, -72, -8, 4.2, WHITE, ICE, 0.75)
            draw_glint(c, 36, 14, 2, WHITE, WHITE)
        elif col == 1:
            draw_tapered_crescent(c, 13, 18, 28, 13, -84, 72, 7.2, WHITE, ICE, 0.76)
            # Crisp speed lines trailing inside
            put_line(c, 20, 15, 31, 15, ICE)
            put_line(c, 22, 21, 33, 21, ICE)
            draw_glint(c, 40, 18, 3, ICE, WHITE)
            for mx, my in ((43, 12), (44, 21), (36, 6)):
                put(c, mx, my, WHITE)
        elif col == 2:
            draw_tapered_crescent(
                c, 13, 18, 29, 13, -38, 84, 4.0, WHITE, ICE, 0.82,
                hollow_ratio=0.60, broken_gaps=[(0.14, 0.26), (0.55, 0.66)],
            )
            for mx, my in ((27, 6), (37, 10), (43, 18), (40, 27), (32, 30)):
                put(c, mx, my, ICE)
            put(c, 42, 22, WHITE)
        else:
            for mx, my, col_p in (
                (38, 11, ICE), (44, 18, WHITE), (41, 26, ICE),
                (34, 30, WHITE), (26, 31, ICE),
            ):
                put(c, mx, my, col_p)
        place(col, 2, c)

    # --- ROW 3: Spear Aerodynamic Laminar Mach-Cone Thrust ---
    for col in range(4):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        cy = 18
        if col == 0:
            # Tight ignition needle + small sonic spark
            draw_tapered_spike(c, 8, cy, 0, 18, 1.8, WHITE, ICE)
            draw_glint(c, 12, cy, 2, ICE, WHITE)
            draw_ellipse_ring(c, 13, cy, 1.5, 4.0, ICE, -70, 70, 1)
        elif col == 1:
            # Peak sleek laminar Mach cone + subtle swept compression ring
            # Sleek aerodynamic outer cone lines (swept far back, tight angle)
            put_line(c, 45, cy, 18, cy - 6, ICE)
            put_line(c, 45, cy, 18, cy + 6, ICE)
            put_line(c, 44, cy, 22, cy - 4, WHITE)
            put_line(c, 44, cy, 22, cy + 4, WHITE)
            # Razor-sharp central spear streak
            draw_tapered_spike(c, 7, cy, 0, 38, 2.4, WHITE, ICE)
            # Sleek thin 1-px vertical compression ring wrapping behind spearhead
            draw_ellipse_ring(c, 22, cy, 2.2, 7.2, WHITE, -68, 68, 1)
            draw_ellipse_ring(c, 22, cy, 2.2, 7.2, ICE, 118, 242, 1)
            # Crisp speed lines trailing
            put_line(c, 5, cy - 3, 14, cy - 3, ICE)
            put_line(c, 8, cy + 3, 16, cy + 3, ICE)
            draw_glint(c, 44, cy, 2, WHITE, WHITE)
            for mx, my in ((35, cy - 6), (35, cy + 6), (14, cy - 5)):
                put(c, mx, my, WHITE)
        elif col == 2:
            # Stretched sleek cone hollowing + ring snapping into two fine wind arcs
            put_line(c, 45, cy, 27, cy - 5, ICE)
            put_line(c, 45, cy, 27, cy + 5, ICE)
            draw_tapered_spike(c, 19, cy, 0, 27, 1.5, WHITE, ICE)
            draw_ellipse_ring(c, 26, cy, 2.8, 9.2, WHITE, -62, -26, 1)
            draw_ellipse_ring(c, 26, cy, 2.8, 9.2, WHITE, 26, 62, 1)
            put_line(c, 11, cy - 2, 19, cy - 2, ICE)
            put_line(c, 13, cy + 2, 21, cy + 2, ICE)
            put(c, 44, cy, WHITE)
        else:
            # Clean laminar dotted wake & motes
            for mx, my, col_p in (
                (14, cy - 2, ICE), (22, cy, ICE), (31, cy - 5, WHITE),
                (31, cy + 5, WHITE), (39, cy - 1, ICE), (40, cy + 1, ICE),
                (45, cy, WHITE), (27, cy - 8, ICE), (27, cy + 8, ICE),
            ):
                put(c, mx, my, col_p)
        place(col, 3, c)

    # --- ROW 4: Heavy Finisher / Combo-3 Climax Crescent (Gold-White Hero Accent) ---
    for col in range(4):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            # Bright star glint ignition + crisp golden-white upper arc
            draw_tapered_crescent(c, 15, 18, 22, 14, -95, -20, 4.5, WHITE, GOLD_PALE, 0.78)
            draw_glint(c, 33, 9, 4, GOLD_BRIGHT, WHITE)
        elif col == 1:
            # Heroic wide crescent + outer broken shockwave arc + star glint
            draw_tapered_crescent(
                c, 14, 18, 25, 15, -104, 84, 7.6, WHITE, GOLD_PALE, 0.74,
                inner_spikes=[(0.48, 2.2), (0.72, 2.6)],
            )
            # Outer thin golden broken shockwave arc
            draw_ellipse_ring(
                c, 15, 18, 30, 16.5, GOLD_BRIGHT, -62, 68, 1,
                gaps_deg=[(350, 360), (0, 8), (38, 48)],
            )
            draw_glint(c, 39, 18, 4, GOLD_BRIGHT, WHITE)
            for mx, my in ((43, 10), (45, 22), (37, 4), (35, 32)):
                put(c, mx, my, WHITE)
        elif col == 2:
            # Hollowing heroic crescent + breaking outer ring + shards
            draw_tapered_crescent(
                c, 14, 18, 26, 15, -52, 92, 4.4, WHITE, GOLD_BRIGHT, 0.80,
                hollow_ratio=0.58, broken_gaps=[(0.12, 0.26), (0.50, 0.62)],
            )
            draw_ellipse_ring(
                c, 15, 18, 31.5, 17.0, GOLD_PALE, -45, 65, 1,
                gaps_deg=[(338, 355), (10, 26), (44, 54)],
            )
            draw_glint(c, 34, 30, 2, GOLD_BRIGHT, WHITE)
            for mx, my in ((44, 13), (45, 24), (38, 6)):
                put(c, mx, my, GOLD_PALE)
        else:
            # Crisp curved shards & motes
            put_line(c, 39, 9, 41, 11, GOLD_PALE)
            put_line(c, 42, 21, 41, 24, WHITE)
            put_line(c, 34, 30, 31, 32, GOLD_BRIGHT)
            for mx, my, col_p in (
                (45, 16, WHITE), (36, 5, GOLD_PALE), (26, 33, GOLD_DEEP),
                (43, 27, WHITE), (29, 8, GOLD_PALE),
            ):
                put(c, mx, my, col_p)
        place(col, 4, c)

    return sheet


# ==============================================================================
# 2. vfx_hit_impact.png (2 baris x 5 kolom, sel 48x36 — Directional along +X!)
# Pivot contact point at (14, 18), burst shoots forward along +X!
# ==============================================================================
def build_hit_impact_sheet() -> Image.Image:
    cw, ch = 48, 36
    sheet = Image.new("RGBA", (cw * 5, ch * 2), TRANSPARENT)
    px0, py0 = 14, 18

    def place(col: int, row: int, cell: Image.Image) -> None:
        sheet.paste(cell, (col * cw, row * ch))

    # --- ROW 0: Normal Physical Hit (STRICTLY NO FIRE SPARKS: White + Ice + Ink contrast) ---
    for col in range(5):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            # Frame 0: Crisp dark-edged contrast flash + tight directional wedge
            draw_tapered_spike(c, px0 - 2, py0, 0, 14, 4.2, INK)
            draw_tapered_spike(c, px0, py0, -52, 10, 2.6, INK)
            draw_tapered_spike(c, px0, py0, 52, 10, 2.6, INK)
            draw_tapered_spike(c, px0 - 1, py0, 0, 12, 3.0, WHITE, ICE)
            draw_tapered_spike(c, px0, py0, -52, 8, 1.5, WHITE)
            draw_tapered_spike(c, px0, py0, 52, 8, 1.5, WHITE)
            draw_glint(c, px0, py0, 4, WHITE, WHITE)
        elif col == 1:
            # Frame 1: Peak directional impact burst (forward cone + diagonal cut streak)
            # Diagonal slash cut across contact point
            draw_tapered_spike(c, px0 - 5, py0 - 7, 52, 22, 1.6, WHITE, ICE)
            draw_tapered_spike(c, px0 + 5, py0 + 7, -128, 13, 1.2, WHITE)
            # 3 asymmetrical forward needles shooting along +X
            draw_tapered_spike(c, px0 + 1, py0, -28, 22, 2.5, WHITE, ICE)
            draw_tapered_spike(c, px0 + 2, py0, 4, 27, 3.0, WHITE, ICE)
            draw_tapered_spike(c, px0 + 1, py0, 32, 19, 2.2, WHITE, ICE)
            # Tight forward crescent shockwave
            draw_tapered_crescent(c, px0 - 1, py0, 11, 11, -68, 68, 2.6, WHITE, ICE, 0.5)
            draw_glint(c, px0 + 1, py0, 5, WHITE, WHITE)
            # Crisp 1-px flying air motes
            for mx, my in ((38, 9), (42, 17), (37, 27), (26, 6), (25, 30)):
                put(c, mx, my, WHITE)
        elif col == 2:
            # Frame 2: Hollowing center + broken forward shock arc + separating needle shards
            draw_ellipse_ring(
                c, px0, py0, 14, 13, WHITE, -74, 74, 2,
                gaps_deg=[(346, 360), (0, 10), (36, 52)],
            )
            draw_ellipse_ring(
                c, px0, py0, 14, 13, ICE, -84, -68, 1,
            )
            draw_ellipse_ring(
                c, px0, py0, 14, 13, ICE, 68, 84, 1,
            )
            # Detaching forward shards
            put_line(c, 31, 10, 37, 7, WHITE)
            put_line(c, 32, 11, 35, 9, ICE)
            put_line(c, 34, 18, 42, 19, WHITE)
            put_line(c, 30, 26, 36, 29, WHITE)
            put_line(c, 22, 6, 25, 4, ICE)
            put_line(c, 22, 30, 25, 32, ICE)
            # Subtle central hollow sparkle
            draw_glint(c, px0 + 2, py0, 2, ICE, WHITE)
        elif col == 3:
            # Frame 3: Crisp shard scatter flying outward along +X
            put_line(c, 36, 8, 39, 6, ICE)
            put_line(c, 40, 18, 44, 19, WHITE)
            put_line(c, 35, 28, 38, 30, ICE)
            put_line(c, 27, 6, 29, 5, WHITE)
            put_line(c, 27, 30, 29, 31, WHITE)
            for mx, my in ((23, 12), (24, 24), (32, 14), (33, 23)):
                put(c, mx, my, ICE)
        else:
            # Frame 4: 4 clean 1-px motes vanishing
            for mx, my, col_p in (
                (42, 7, ICE), (45, 19, WHITE), (40, 30, ICE), (31, 5, ICE),
            ):
                put(c, mx, my, col_p)
        place(col, 0, c)

    # --- ROW 1: Critical / Finisher High-Impact Burst (White + Gold + Broken Shockwave Ring) ---
    cpx = 17  # Digeser sedikit ke kanan agar cincin kejut tidak pernah terpotong tepi kiri sel!
    for col in range(5):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)
        if col == 0:
            # Contrast dark rim + blinding star diamond core
            draw_filled_circle(c, cpx, py0, 6.0, INK)
            draw_tapered_spike(c, cpx, py0, 0, 16, 4.2, INK)
            draw_tapered_spike(c, cpx, py0, -45, 12, 2.8, INK)
            draw_tapered_spike(c, cpx, py0, 45, 12, 2.8, INK)
            draw_filled_circle(c, cpx, py0, 4.2, WHITE)
            draw_tapered_spike(c, cpx, py0, 0, 14, 3.0, WHITE, GOLD_PALE)
            draw_tapered_spike(c, cpx, py0, -45, 10, 1.8, WHITE, GOLD_BRIGHT)
            draw_tapered_spike(c, cpx, py0, 45, 10, 1.8, WHITE, GOLD_BRIGHT)
            draw_glint(c, cpx, py0, 5, GOLD_BRIGHT, WHITE)
        elif col == 1:
            # Peak heroic multi-spike directional blast + broken shockwave ring + cross slash
            draw_tapered_spike(c, cpx - 6, py0 - 8, 54, 24, 2.0, WHITE, GOLD_BRIGHT)
            draw_tapered_spike(c, cpx - 5, py0 + 7, -46, 21, 1.6, WHITE, GOLD_PALE)
            # 5 directional blast needles along +X (terjaga aman di dalam lebar 48 px!)
            draw_tapered_spike(c, cpx, py0, -44, 19, 2.0, WHITE, GOLD_BRIGHT)
            draw_tapered_spike(c, cpx + 1, py0, -18, 24, 2.8, WHITE, GOLD_PALE)
            draw_tapered_spike(c, cpx + 2, py0, 3, 26, 3.2, WHITE, GOLD_BRIGHT)
            draw_tapered_spike(c, cpx + 1, py0, 24, 22, 2.6, WHITE, GOLD_PALE)
            draw_tapered_spike(c, cpx, py0, 48, 17, 1.8, WHITE, GOLD_BRIGHT)
            # Expanding broken ring around contact
            draw_ellipse_ring(
                c, cpx, py0, 11.5, 11.0, GOLD_BRIGHT, 0, 360, 2,
                gaps_deg=[(18, 38), (118, 148), (220, 250), (316, 338)],
            )
            draw_filled_circle(c, cpx + 1, py0, 3.6, WHITE)
            draw_glint(c, cpx + 1, py0, 6, WHITE, WHITE)
        elif col == 2:
            # Hollowed broken shockwave ring + separating golden needles + star glint
            draw_ellipse_ring(
                c, cpx + 1, py0, 13.5, 13.0, WHITE, 0, 360, 2,
                gaps_deg=[(14, 46), (108, 154), (206, 256), (310, 344)],
            )
            draw_ellipse_ring(
                c, cpx + 1, py0, 14.5, 14.0, GOLD_BRIGHT, 0, 360, 1,
                gaps_deg=[(10, 50), (102, 160), (200, 260), (306, 348)],
            )
            # Forward flying shards
            put_line(c, 34, 8, 41, 4, WHITE, 1)
            put_line(c, 36, 15, 44, 14, GOLD_PALE, 1)
            put_line(c, 36, 20, 45, 21, WHITE, 1)
            put_line(c, 33, 28, 40, 32, GOLD_BRIGHT, 1)
            put_line(c, 24, 4, 28, 2, GOLD_PALE, 1)
            put_line(c, 24, 32, 28, 34, GOLD_PALE, 1)
            draw_glint(c, cpx + 1, py0, 4, GOLD_PALE, WHITE)
        elif col == 3:
            # 4 curved ring shards + outward golden sparks (margin aman ≥2 px!)
            draw_ellipse_ring(c, cpx + 1, py0, 14.5, 14.0, GOLD_PALE, 56, 90, 1)
            draw_ellipse_ring(c, cpx + 1, py0, 14.5, 14.0, GOLD_BRIGHT, 164, 196, 1)
            draw_ellipse_ring(c, cpx + 1, py0, 14.5, 14.0, GOLD_PALE, 270, 304, 1)
            put_line(c, 38, 6, 42, 4, GOLD_BRIGHT)
            put_line(c, 41, 19, 45, 20, WHITE)
            put_line(c, 37, 30, 41, 32, GOLD_BRIGHT)
            for mx, my in ((43, 12), (42, 25), (29, 3), (29, 33)):
                put(c, mx, my, WHITE)
        else:
            # Crisp vanishing motes
            for mx, my, col_p in (
                (43, 6, GOLD_BRIGHT), (45, 20, WHITE), (41, 31, GOLD_DEEP),
                (31, 4, GOLD_PALE), (31, 33, GOLD_PALE), (6, 18, GOLD_DEEP),
            ):
                put(c, mx, my, col_p)
        place(col, 1, c)

    return sheet


# ==============================================================================
# 3. vfx_charge_spin.png (2 baris x 7 kolom, sel 84x48 — Saint11 3D Rising Spiral)
# Row 0 = Front layer (z > Torso, WHITE + ICE)
# Row 1 = Back layer  (z < Torso, STEEL_BACK #5A6988 + STEEL_BACK_HI)
# ==============================================================================
def build_charge_spin_sheet() -> Image.Image:
    cw, ch = 84, 48
    sheet = Image.new("RGBA", (cw * 7, ch * 2), TRANSPARENT)
    cx = 42

    def place(col: int, row: int, cell: Image.Image) -> None:
        sheet.paste(cell, (col * cw, row * ch))

    def draw_helical_band(
        target: Image.Image,
        cy_base: float,
        rx: float,
        ry: float,
        a0_deg: float,
        a1_deg: float,
        tilt_px: float,
        max_thick: float,
        core_col: tuple[int, int, int, int],
        edge_col: tuple[int, int, int, int],
        lead_bias: float = 0.68,
        hollow: float = 0.0,
        spikes: list[tuple[float, float]] | None = None,
        gaps: list[tuple[float, float]] | None = None,
    ) -> None:
        """Gambar pita spiral 3D bergaya Saint11: menanjak miring (tilt_px) dengan gigi dalam tajam."""
        a0 = math.radians(a0_deg)
        a1 = math.radians(a1_deg)
        steps = max(72, int(abs(a1_deg - a0_deg) * 2.0))
        edge_pts: set[tuple[int, int]] = set()
        core_pts: set[tuple[int, int]] = set()
        for i in range(steps + 1):
            t = i / steps
            if gaps and any(g0 <= t <= g1 for g0, g1 in gaps):
                continue
            ang = a0 + (a1 - a0) * t
            if t <= lead_bias:
                prof = math.pow(t / max(0.01, lead_bias), 1.25)
            else:
                prof = math.pow((1.0 - t) / max(0.01, 1.0 - lead_bias), 0.72)
            thick = max_thick * prof
            if thick < 0.55:
                continue
            sp_h = 0.0
            if spikes:
                for st, slen in spikes:
                    dt = abs(t - st)
                    if dt < 0.055:
                        sp_h = max(sp_h, slen * (1.0 - dt / 0.055))
            ox = cx + math.cos(ang) * rx
            oy = cy_base + math.sin(ang) * ry + (t - 0.5) * tilt_px
            # Lebar pita vertikal ke atas/dalam agar siluet siklon 3D terbaca tebal dan tajam!
            tot_h = thick + sp_h
            h_steps = max(2, int(tot_h * 2.2) + 1)
            dir_y = -1.0 if math.sin(ang) >= 0.0 else 1.0
            for j in range(h_steps + 1):
                rf = j / h_steps
                if hollow > 0.0 and 0.28 < rf < (0.28 + hollow * 0.44):
                    continue
                px = int(round(ox))
                py = int(round(oy + dir_y * (rf * tot_h)))
                if rf <= 0.58 and t >= 0.14:
                    core_pts.add((px, py))
                else:
                    edge_pts.add((px, py))
        for px, py in edge_pts:
            put(target, px, py, edge_col)
        for px, py in core_pts:
            put(target, px, py, core_col)

    for col in range(7):
        front = Image.new("RGBA", (cw, ch), TRANSPARENT)
        back = Image.new("RGBA", (cw, ch), TRANSPARENT)

        if col == 0:
            # Ground-wind compression burst at feet (y=36)
            draw_helical_band(front, 35, 23, 7, 6, 174, -2.0, 3.2, WHITE, ICE, 0.55)
            draw_helical_band(back, 35, 23, 7, 186, 354, 2.0, 2.8, STEEL_BACK, STEEL_BACK_HI, 0.45)
            for sx in (-26, 26):
                put_line(front, cx + sx, 35, cx + sx + (3 if sx > 0 else -3), 33, WHITE)
                put(front, cx + sx + (4 if sx > 0 else -4), 32, ICE)

        elif col == 1:
            # Low helical cyclone wrapping legs/waist with Saint11 jagged inner wind teeth
            draw_helical_band(
                front, 32, 34, 9, -6, 186, -5.0, 5.2, WHITE, ICE, 0.70,
                spikes=[(0.26, 3.8), (0.52, 4.6), (0.78, 3.2)],
            )
            draw_helical_band(
                back, 29, 33, 9, 178, 362, -4.0, 4.4, STEEL_BACK, STEEL_BACK_HI, 0.34,
                spikes=[(0.38, 3.2), (0.68, 3.4)],
            )
            draw_ellipse_ring(front, cx, 38, 36, 7, ICE, 22, 158, 1, gaps_deg=[(76, 104)])
            draw_glint(front, cx + 33, 30, 3, ICE, WHITE)

        elif col == 2:
            # PEAK HERO CYCLONE: thick 3D rising helical double-spiral sweeping torso
            draw_helical_band(
                front, 26, 38, 10, -8, 188, -7.0, 6.2, WHITE, ICE, 0.72,
                spikes=[(0.22, 4.0), (0.48, 5.0), (0.74, 4.2)],
            )
            # Lower secondary spiral wake
            draw_helical_band(front, 35, 31, 7, 16, 164, -4.0, 2.8, ICE, STEEL_LIGHT, 0.62)
            draw_helical_band(
                back, 22, 37, 9, 176, 364, -6.0, 5.0, STEEL_BACK, STEEL_BACK_HI, 0.32,
                spikes=[(0.32, 3.6), (0.64, 3.8)],
            )
            put_line(front, cx - 39, 25, cx - 35, 29, WHITE)
            put_line(front, cx + 35, 19, cx + 40, 23, WHITE)
            draw_glint(front, cx - 36, 26, 3, WHITE, WHITE)
            for mx, my in ((cx + 38, 29), (cx - 35, 17), (cx + 26, 39), (cx - 24, 39)):
                put(front, mx, my, WHITE)

        elif col == 3:
            # RISING SPIRAL PHASE 1: vortex climbs across chest/shoulders, hollowing dynamically
            draw_helical_band(
                front, 20, 35, 9, 2, 182, -7.0, 5.2, WHITE, ICE, 0.74,
                hollow=0.40, spikes=[(0.34, 3.8), (0.68, 4.2)],
            )
            draw_helical_band(
                back, 16, 34, 8, 182, 358, -5.0, 4.2, STEEL_BACK, STEEL_BACK_HI, 0.36,
                hollow=0.35,
            )
            draw_ellipse_ring(front, cx, 36, 38, 8, ICE, 18, 62, 1)
            draw_ellipse_ring(front, cx, 36, 38, 8, ICE, 118, 162, 1)
            for mx, my in ((cx - 37, 21), (cx + 37, 15), (cx + 12, 30), (cx - 14, 31)):
                put(front, mx, my, WHITE)

        elif col == 4:
            # RISING SPIRAL PHASE 2: lifts toward crown/head, breaking into sleek ribbons
            draw_helical_band(
                front, 14, 31, 8, 10, 172, -6.0, 3.8, WHITE, ICE, 0.70,
                hollow=0.55, gaps=[(0.28, 0.40), (0.66, 0.76)],
            )
            draw_helical_band(
                back, 11, 30, 7, 190, 350, -4.0, 3.2, STEEL_BACK, STEEL_BACK_HI, 0.40,
                gaps=[(0.34, 0.46), (0.70, 0.82)],
            )
            for mx, my in ((cx - 33, 15), (cx + 33, 11), (cx - 18, 24), (cx + 20, 22)):
                put(front, mx, my, ICE)
                put(front, mx + 1, my, WHITE)

        elif col == 5:
            # SHARD SEPARATION: 5 curved wind shards spiraling upward
            draw_helical_band(front, 10, 27, 7, 16, 48, -3.0, 2.6, WHITE, ICE, 0.65)
            draw_helical_band(front, 11, 28, 7, 74, 108, -3.0, 2.6, WHITE, ICE, 0.55)
            draw_helical_band(front, 10, 27, 7, 132, 164, -3.0, 2.4, ICE, WHITE, 0.45)
            draw_helical_band(back, 9, 26, 6, 204, 240, -2.0, 2.2, STEEL_BACK, STEEL_BACK_HI, 0.5)
            draw_helical_band(back, 9, 26, 6, 298, 334, -2.0, 2.2, STEEL_BACK, STEEL_BACK_HI, 0.5)
            for mx, my in ((cx - 30, 12), (cx + 31, 8), (cx - 10, 20), (cx + 14, 18)):
                put(front, mx, my, WHITE)

        else:
            # MOTE VANISH
            for mx, my, col_p in (
                (cx - 26, 8, ICE), (cx - 12, 15, WHITE), (cx + 4, 16, ICE),
                (cx + 22, 11, WHITE), (cx + 29, 6, ICE), (cx - 20, 13, WHITE),
            ):
                put(front, mx, my, col_p)
            for mx, my in ((cx - 22, 5), (cx + 2, 3), (cx + 23, 5)):
                put(back, mx, my, STEEL_BACK)

        place(col, 0, front)
        place(col, 1, back)

    return sheet


# ==============================================================================
# 4. vfx_fire_burst.png (1 baris x 6 kolom, sel 36x36 — Saint11 4-Layer Explosion)
# ==============================================================================
def build_fire_burst_sheet() -> Image.Image:
    cw, ch = 36, 36
    sheet = Image.new("RGBA", (cw * 6, ch), TRANSPARENT)
    cx, cy = 18, 18

    for col in range(6):
        c = Image.new("RGBA", (cw, ch), TRANSPARENT)

        if col == 0:
            # Layer 1: Dark Contrast Pre-Flash (1 frame silhouette pop)
            draw_filled_circle(c, cx, cy, 7.2, FIRE_INK)
            draw_filled_circle(c, cx, cy, 4.5, FIRE_RED)
            draw_filled_circle(c, cx, cy, 2.4, WHITE)
            draw_glint(c, cx, cy, 3, FIRE_YELLOW, WHITE)

        elif col == 1:
            # Layer 2: Pure White Flash + Yellow sharp rays
            draw_filled_circle(c, cx, cy, 9.2, FIRE_YELLOW)
            for ang, ln in ((0, 13), (58, 11), (125, 12), (188, 13), (242, 10), (304, 12)):
                draw_tapered_spike(c, cx, cy, ang, ln, 3.0, WHITE, FIRE_YELLOW)
            draw_filled_circle(c, cx, cy, 7.0, WHITE)

        elif col == 2:
            # Layer 3: Sharp Asymmetrical Jagged Fire Blast
            # Outer red tips
            for ang, ln in ((12, 15), (68, 13), (122, 15), (176, 14), (234, 13), (294, 16)):
                draw_tapered_spike(c, cx, cy, ang, ln, 3.8, FIRE_RED)
            # Mid orange body + overlapping bubbles
            draw_filled_circle(c, cx, cy, 9.2, FIRE_ORANGE)
            for bx, by, br in ((-6, -4, 4.2), (6, -5, 4.6), (7, 4, 4.0), (-5, 5, 4.4)):
                draw_filled_circle(c, cx + bx, cy + by, br, FIRE_ORANGE)
            # Bright yellow inner core
            draw_filled_circle(c, cx, cy, 6.2, FIRE_YELLOW)
            for ang, ln in ((12, 10), (122, 10), (294, 11)):
                draw_tapered_spike(c, cx, cy, ang, ln, 2.2, FIRE_YELLOW)
            # Pure white hot heart
            draw_filled_circle(c, cx, cy, 3.2, WHITE)
            # Flying crisp ember sparks
            for mx, my in ((4, 6), (31, 7), (32, 27), (5, 29)):
                put(c, mx, my, FIRE_YELLOW)

        elif col == 3:
            # Layer 4a: Hollowing fire ring + overlapping flame bubbles + budding smoke puffs
            # Upper smoke clouds (Saint11 pixel circles with crisp highlight)
            for sx, sy, sr in ((-7, -8, 4.6), (8, -7, 4.8), (1, -10, 4.2)):
                draw_filled_circle(c, cx + sx, cy + sy, sr, SMOKE_DARK)
                draw_filled_circle(c, cx + sx - 0.8, cy + sy - 0.8, sr - 1.2, SMOKE_MID)
                put(c, int(cx + sx - 2), int(cy + sy - 2), SMOKE_HI)
            # Flame bubbles forming a ring around hollow center
            bubbles = [
                (-8, 1, 4.6), (8, 2, 4.8), (-4, 7, 4.4), (5, 7, 4.2),
                (-6, -5, 3.8), (6, -4, 4.0),
            ]
            for bx, by, br in bubbles:
                draw_filled_circle(c, cx + bx, cy + by, br, FIRE_RED)
            for bx, by, br in bubbles:
                draw_filled_circle(c, cx + bx * 0.88, cy + by * 0.88, br - 1.2, FIRE_ORANGE)
            for bx, by, br in ((-7, 1, 2.2), (7, 2, 2.3), (4, 6, 2.0)):
                draw_filled_circle(c, cx + bx, cy + by, br, FIRE_YELLOW)
            # Hollow center cut-out (punch transparent core for crisp explosion donut)
            draw_filled_circle(c, cx, cy + 1, 4.2, TRANSPARENT)
            # Crisp 1-px embers
            for mx, my, col_p in (
                (2, 10, FIRE_YELLOW), (33, 12, FIRE_ORANGE), (30, 31, FIRE_YELLOW),
                (6, 32, FIRE_ORANGE), (18, 2, FIRE_YELLOW),
            ):
                put(c, mx, my, col_p)

        elif col == 4:
            # Layer 4b: Color burn-down to deep red embers + rising chunky pixel smoke clouds
            smokes = [(-9, -9, 5.0), (9, -8, 5.2), (0, -12, 4.6), (-10, 3, 3.6), (10, 4, 3.8)]
            for sx, sy, sr in smokes:
                draw_filled_circle(c, cx + sx, cy + sy, sr, SMOKE_DARK)
                draw_filled_circle(c, cx + sx - 0.7, cy + sy - 0.8, sr - 1.1, SMOKE_MID)
                draw_filled_circle(c, cx + sx - 1.5, cy + sy - 1.6, max(1.0, sr - 2.6), SMOKE_HI)
            # Hollow small cutouts in smoke for pixel-art airy texture
            draw_filled_circle(c, cx - 8, cy - 8, 1.5, TRANSPARENT)
            draw_filled_circle(c, cx + 9, cy - 7, 1.6, TRANSPARENT)
            # Burned-down ember shards
            for ex, ey, col_p in (
                (7, 25, FIRE_RED), (8, 25, FIRE_ORANGE),
                (27, 26, FIRE_RED), (26, 26, FIRE_ORANGE),
                (16, 28, FIRE_RED), (20, 29, FIRE_ORANGE),
                (4, 17, FIRE_ORANGE), (32, 16, FIRE_RED),
            ):
                put(c, ex, ey, col_p)

        else:
            # Layer 4c: Clean smoke breakup wisps + 3 dying ember pixels
            wisps = [
                (-11, -11), (-10, -12), (-9, -11),
                (10, -10), (11, -11), (12, -10),
                (-1, -14), (0, -15), (1, -14),
                (-12, 2), (-11, 3),
                (11, 3), (12, 2),
            ]
            for wx, wy in wisps:
                put(c, cx + wx, cy + wy, SMOKE_MID)
            put(c, cx - 10, cy - 11, SMOKE_HI)
            put(c, cx + 11, cy - 10, SMOKE_HI)
            put(c, cx, cy - 14, SMOKE_HI)
            for ex, ey in ((6, 28), (29, 28), (18, 31)):
                put(c, ex, ey, FIRE_RED)

        sheet.paste(c, (col * cw, 0))

    return sheet


# ==============================================================================
# Preview Breakdown Sheet (Zoom 4x Nearest on dark checkerboard for Self-Review!)
# ==============================================================================
def render_preview(
    swing: Image.Image,
    impact: Image.Image,
    spin: Image.Image,
    fire: Image.Image,
) -> None:
    scale = 3
    pad = 16
    sections = [
        ("1. vfx_swing_combo.png (Hit1 / Hit2 / Hit3 / Spear Mach / Finisher)", swing, 48, 36),
        ("2. vfx_hit_impact.png (Normal Directional +X / Crit Broken Ring)", impact, 48, 36),
        ("3. vfx_charge_spin.png (Row 0 Front White+Ice / Row 1 Back #5A6988)", spin, 84, 48),
        ("4. vfx_fire_burst.png (Saint11 4-Layer Fireball Explosion)", fire, 36, 36),
    ]
    max_w = max(img.width * scale for _, img, _, _ in sections) + pad * 2
    total_h = pad + sum(img.height * scale + 28 + pad for _, img, _, _ in sections)
    canvas = Image.new("RGBA", (max_w, total_h), (24, 28, 36, 255))
    draw = ImageDraw.Draw(canvas)

    y_cur = pad
    for title, img, cw, ch in sections:
        draw.text((pad, y_cur), title, fill=(235, 240, 250, 255))
        y_cur += 20
        sw, sh = img.width * scale, img.height * scale
        # Subtle dark-slate cell grid backdrop so white/ice/smoke/ink ALL read clearly
        draw.rectangle([pad, y_cur, pad + sw, y_cur + sh], fill=(42, 48, 58, 255))
        cols = img.width // cw
        rows = img.height // ch
        for r in range(rows):
            for c in range(cols):
                bx = pad + c * cw * scale
                by = y_cur + r * ch * scale
                bg = (48, 55, 66, 255) if (r + c) % 2 == 0 else (38, 44, 54, 255)
                draw.rectangle([bx, by, bx + cw * scale - 1, by + ch * scale - 1], fill=bg)
                draw.rectangle([bx, by, bx + cw * scale - 1, by + ch * scale - 1], outline=(68, 76, 92, 255))

        up = img.resize((sw, sh), Image.Resampling.NEAREST)
        canvas.alpha_composite(up, (pad, y_cur))
        y_cur += sh + pad + 8

    PREVIEW_PATH.parent.mkdir(parents=True, exist_ok=True)
    canvas.save(PREVIEW_PATH)


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    swing = build_swing_combo_sheet()
    impact = build_hit_impact_sheet()
    spin = build_charge_spin_sheet()
    fire = build_fire_burst_sheet()

    swing.save(OUT_DIR / "vfx_swing_combo.png")
    impact.save(OUT_DIR / "vfx_hit_impact.png")
    spin.save(OUT_DIR / "vfx_charge_spin.png")
    fire.save(OUT_DIR / "vfx_fire_burst.png")

    render_preview(swing, impact, spin, fire)
    print(f"Generated 4 crisp combat VFX sheets in {OUT_DIR}")
    print(f"Preview saved to {PREVIEW_PATH}")


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""
Generator Aset Produksi Rumput, Ilalang, & Gelagah 6 Bioma Legenda Lumina
Menulis PNG ke godot/assets/art/nature/ + membuat contact sheet 3x nearest untuk self-review.

Aturan Teknis:
- 0 piksel hitam murni (#000000)
- Pangkal akar menempel di H-2 (UV.y ~ 1.0) agar terkunci diam di tanah pada foliage_sway.gdshader
- Open-bottom root transition + selective colored outline (selout)
- Palet 100% diturunkan dari 6 sprite sheet pohon bioma asli (spring, forest, river, dry, swamp, snow)
"""

from __future__ import annotations
import math
import os
import random
from PIL import Image, ImageDraw

ROOT_DIR = "/Users/herlambang/Documents/legend-lumina"
NATURE_DIR = os.path.join(ROOT_DIR, "godot/assets/art/nature")
PREVIEW_SHEET = os.path.join(ROOT_DIR, "docs/previews/nature_grass_contact_sheet.png")

# ---------------------------------------------------------------------------
# 6 Ramp Daun Bioma + 4 Ramp Malai/Kepala Gelagah (0 #000000)
# ---------------------------------------------------------------------------
RAMPS = {
    "spring": {
        "out_dark": (36, 48, 30),      # #24301e tree_tall
        "out_warm": (53, 68, 36),
        "shadow": (36, 48, 30),
        "tones": [
            (45, 58, 33),
            (66, 82, 40),
            (92, 108, 47),
            (114, 130, 52),
            (142, 156, 58),
            (174, 178, 64),
            (205, 196, 76),
        ],
    },
    "forest": {
        "out_dark": (28, 50, 34),      # #1c3222 tree_tall_dark
        "out_warm": (40, 68, 44),
        "shadow": (24, 42, 30),
        "tones": [
            (36, 60, 40),
            (46, 76, 48),
            (58, 94, 54),              # #3a5e36
            (72, 110, 62),
            (84, 126, 68),             # #507a42
            (108, 150, 80),            # #6c9650
            (136, 176, 98),
        ],
    },
    "river": {
        "out_dark": (30, 54, 42),      # #1e362a tree_tall_river
        "out_warm": (46, 82, 58),
        "shadow": (28, 50, 38),
        "tones": [
            (42, 74, 52),
            (54, 94, 64),
            (66, 114, 76),             # #42724c
            (82, 132, 86),
            (98, 150, 96),             # #5a925e
            (120, 176, 112),           # #78b070
            (152, 198, 130),
        ],
    },
    "dry": {
        "out_dark": (38, 52, 34),      # #263422 tree_tall_dry
        "out_warm": (58, 80, 44),
        "shadow": (38, 52, 34),
        "tones": [
            (54, 74, 40),
            (72, 96, 48),
            (88, 114, 56),             # #526c36
            (108, 138, 66),            # #6c8a42
            (138, 162, 76),            # #8aa852
            (168, 182, 84),
            (198, 196, 94),
        ],
    },
    "swamp": {
        "out_dark": (28, 42, 32),      # #1c2a20 tree_big_swamp
        "out_warm": (44, 62, 42),
        "shadow": (24, 34, 26),
        "tones": [
            (40, 56, 38),
            (50, 70, 44),
            (62, 84, 50),              # #3e5432
            (76, 98, 54),
            (90, 114, 60),             # #546c3a
            (108, 132, 68),            # #6c8444
            (132, 154, 82),
        ],
    },
    "snow": {
        "out_dark": (44, 72, 92),      # #2c485c tree_tall_snow
        "out_warm": (72, 108, 130),
        "shadow": (44, 72, 92),
        "tones": [
            (72, 108, 130),            # #486c82
            (92, 130, 154),
            (110, 148, 172),           # #6e94ac
            (134, 172, 194),
            (156, 192, 212),           # #9cc0d4
            (204, 228, 240),           # #cce4f0
            (234, 246, 252),
        ],
    },
    "plume_gold": {
        "out_dark": (84, 69, 42),
        "out_warm": (118, 96, 52),
        "shadow": (84, 69, 42),
        "tones": [
            (134, 108, 54),
            (162, 134, 66),
            (188, 162, 82),
            (210, 186, 100),
            (228, 208, 126),
            (240, 224, 152),
            (248, 238, 180),
        ],
    },
    "plume_silver": {
        "out_dark": (72, 82, 44),
        "out_warm": (104, 114, 58),
        "shadow": (72, 82, 44),
        "tones": [
            (132, 140, 72),
            (160, 166, 92),
            (188, 190, 116),
            (212, 212, 144),
            (230, 226, 170),
            (242, 238, 194),
            (250, 246, 214),
        ],
    },
    "plume_forest": {
        "out_dark": (46, 74, 52),
        "out_warm": (70, 106, 72),
        "shadow": (46, 74, 52),
        "tones": [
            (88, 128, 86),
            (112, 152, 102),
            (136, 176, 118),
            (162, 198, 138),
            (186, 216, 160),
            (208, 232, 184),
            (226, 244, 206),
        ],
    },
    "plume_frost": {
        "out_dark": (66, 98, 122),
        "out_warm": (98, 136, 162),
        "shadow": (66, 98, 122),
        "tones": [
            (126, 164, 188),
            (152, 188, 210),
            (178, 210, 228),
            (202, 228, 242),
            (222, 240, 250),
            (238, 248, 254),
            (250, 253, 255),
        ],
    },
    "cattail": {
        "out_dark": (52, 34, 22),
        "out_warm": (74, 50, 34),
        "shadow": (52, 34, 22),
        "tones": [
            (70, 49, 35),
            (92, 62, 42),
            (114, 76, 50),
            (131, 87, 56),
            (154, 106, 70),
            (174, 126, 86),
            (194, 148, 104),
        ],
    },
}


class FoliageCanvas:
    def __init__(
        self,
        w: int,
        h: int,
        root_y: int,
        shadow_rgb: tuple[int, int, int],
        ripple_rgba: tuple[int, int, int, int] | None = None,
    ) -> None:
        self.w = w
        self.h = h
        self.root_y = root_y
        self.shadow_rgb = shadow_rgb
        self.ripple_rgba = ripple_rgba
        self.grid: list[list[tuple[dict, float, int] | None]] = [
            [None for _ in range(w)] for _ in range(h)
        ]
        self.accents: dict[tuple[int, int], tuple[int, int, int, int]] = {}

    def root_arc_y(self, x: float) -> int:
        dx = abs(x - self.w * 0.5) / max(1.0, self.w * 0.36)
        lift = int(round(min(3.2, (dx ** 1.45) * 3.0)))
        micro = (int(round(x)) * 5) % 2
        return min(self.h - 1, self.root_y - lift + (0 if dx > 0.7 else micro - 1))

    def put_shaded(self, x: int, y: int, ramp: dict, light: float, layer: int, max_y: int | None = None) -> None:
        limit_y = self.root_arc_y(x) if max_y is None else min(self.h - 1, max_y)
        if 0 <= x < self.w and 0 <= y <= limit_y and y < self.h:
            cur = self.grid[y][x]
            if cur is None or layer >= cur[2]:
                bayer = ((x * 3 + y * 5) % 4 - 1.5) * 0.035
                lv = max(0.0, min(1.0, light + bayer))
                self.grid[y][x] = (ramp, lv, layer)

    def draw_blade(
        self,
        p0: tuple[float, float],
        p1: tuple[float, float],
        p2: tuple[float, float],
        r_base: float,
        r_mid: float,
        r_tip: float,
        ramp: dict,
        layer: int,
        bulge_lobes: int = 0,
        light_bias: float = 0.0,
    ) -> None:
        steps = int(max(26, math.hypot(p2[0] - p0[0], p2[1] - p0[1]) * 3.6))
        prev_ix, prev_iy = None, None
        base_limit = int(round(p0[1]))
        for i in range(steps + 1):
            t = i / steps
            mt = 1.0 - t
            bx = mt * mt * p0[0] + 2 * mt * t * p1[0] + t * t * p2[0]
            by = mt * mt * p0[1] + 2 * mt * t * p1[1] + t * t * p2[1]

            if t < 0.35:
                u = t / 0.35
                rad = r_base * (0.78 + 0.22 * u) * (1.0 - u) + r_mid * u
            else:
                u = (t - 0.35) / 0.65
                rad = r_mid * ((1.0 - u) ** 0.92) + r_tip * u

            if bulge_lobes > 0:
                rad *= 1.0 + 0.22 * math.sin(t * math.pi * bulge_lobes)

            ix, iy = int(round(bx)), int(round(by))
            if rad <= 0.64:
                lv = 0.26 + 0.60 * (t ** 0.82) + light_bias
                self.put_shaded(ix, iy, ramp, lv, layer, max_y=base_limit)
                if prev_ix is not None and abs(ix - prev_ix) == 1 and abs(iy - prev_iy) == 1:
                    self.put_shaded(prev_ix, iy, ramp, lv - 0.05, layer, max_y=base_limit)
                prev_ix, prev_iy = ix, iy
                continue

            prev_ix, prev_iy = ix, iy
            ir = int(math.ceil(rad + 0.5))
            for dy in range(-ir, ir + 1):
                for dx in range(-ir, ir + 1):
                    if math.hypot(dx, dy) <= rad:
                        nx = dx / max(0.75, rad)
                        ny = dy / max(0.75, rad)
                        sun_facing = (-0.75 * nx - 0.50 * ny) * 0.24
                        height_glow = 0.14 + 0.60 * (t ** 0.85)
                        lv = height_glow + sun_facing + light_bias
                        self.put_shaded(ix + dx, iy + dy, ramp, lv, layer, max_y=base_limit)

    def draw_seed_plume(
        self,
        p0: tuple[float, float],
        p1: tuple[float, float],
        p2: tuple[float, float],
        max_rad: float,
        ramp: dict,
        layer: int,
        style_mode: str = "foxtail",
    ) -> None:
        steps = 26
        for i in range(steps + 1):
            t = i / steps
            mt = 1.0 - t
            bx = mt * mt * p0[0] + 2 * mt * t * p1[0] + t * t * p2[0]
            by = mt * mt * p0[1] + 2 * mt * t * p1[1] + t * t * p2[1]
            ix, iy = int(round(bx)), int(round(by))

            if style_mode == "spikelet":
                self.put_shaded(ix, iy, ramp, 0.55 + 0.35 * t, layer, max_y=self.root_y)
                if i % 4 == 1 and 0.10 < t < 0.92:
                    side = -1 if (i // 4) % 2 == 0 else 1
                    lv_grain = 0.82 if side < 0 else 0.48
                    self.put_shaded(ix + side, iy, ramp, lv_grain, layer, max_y=self.root_y)
                    self.put_shaded(ix + side, iy - 1, ramp, min(1.0, lv_grain + 0.12), layer, max_y=self.root_y)
                continue

            envelope = (math.sin(t * math.pi) ** 0.85) * (1.0 - 0.32 * t)
            rad = max(0.52, max_rad * envelope)
            if style_mode == "pampas" and i % 3 == 0 and 0.12 < t < 0.88:
                side = 1 if (i // 3) % 2 == 0 else -1
                fx = int(round(bx + side * (rad + 1.1)))
                fy = int(round(by - 0.8))
                self.put_shaded(fx, fy, ramp, 0.84 if side < 0 else 0.52, layer, max_y=self.root_y)

            ir = int(math.ceil(rad + 0.3))
            for dy in range(-ir, ir + 1):
                for dx in range(-ir, ir + 1):
                    if math.hypot(dx, dy) <= rad:
                        nx = dx / max(0.7, rad)
                        grain = 0.08 if ((ix + dx + iy + dy) % 2 == 0) else -0.06
                        lv = 0.44 + 0.38 * t - 0.28 * nx + grain
                        self.put_shaded(ix + dx, iy + dy, ramp, lv, layer, max_y=self.root_y)

    def draw_cattail_head(self, cx: float, top_y: float, bot_y: float, rad: float, layer: int) -> None:
        ix_top = int(round(cx))
        for sy in range(int(round(top_y)) - 3, int(round(top_y))):
            self.put_shaded(ix_top, sy, RAMPS["plume_gold"], 0.75, layer, max_y=self.root_y)
        steps = int(max(10, abs(bot_y - top_y) * 2))
        for i in range(steps + 1):
            t = i / steps
            by = bot_y * (1.0 - t) + top_y * t
            r_here = rad * (0.82 if (t < 0.14 or t > 0.86) else 1.0)
            iy = int(round(by))
            ir = int(math.ceil(r_here))
            for dx in range(-ir, ir + 1):
                if abs(dx) <= r_here:
                    nx = dx / max(0.75, r_here)
                    lv = 0.34 + 0.26 * t - 0.34 * nx
                    self.put_shaded(ix_top + dx, iy, RAMPS["cattail"], lv, layer, max_y=self.root_y)

    def add_wildflower(
        self, cx: int, cy: int, petal_rgb: tuple[int, int, int], core_rgb: tuple[int, int, int], outline_rgb: tuple[int, int, int]
    ) -> None:
        sh_rgb = (
            max(28, int(petal_rgb[0] * 0.78)),
            max(34, int(petal_rgb[1] * 0.80)),
            max(28, int(petal_rgb[2] * 0.82)),
            255,
        )
        hi_rgb = (petal_rgb[0], petal_rgb[1], petal_rgb[2], 255)
        self.accents[(cx, cy)] = (core_rgb[0], core_rgb[1], core_rgb[2], 255)
        self.accents[(cx - 1, cy)] = hi_rgb
        self.accents[(cx, cy - 1)] = hi_rgb
        self.accents[(cx + 1, cy)] = sh_rgb
        self.accents[(cx, cy + 1)] = sh_rgb
        self._accent_outline = outline_rgb

    def render(self) -> Image.Image:
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        px = img.load()

        xs_root = [
            x for x in range(self.w)
            if any(self.grid[y][x] is not None for y in range(max(0, self.root_y - 6), self.h))
        ]
        if xs_root:
            min_rx, max_rx = min(xs_root), max(xs_root)
            scx = 0.5 * (min_rx + max_rx)
            srx = max(3.5, 0.54 * (max_rx - min_rx) + 1.5)
            if self.ripple_rgba is not None:
                for ang_i in range(36):
                    ang = (ang_i / 36.0) * math.tau
                    rx_p = int(round(scx + math.cos(ang) * (srx + 1.4)))
                    ry_p = int(round(self.root_y - 1 + math.sin(ang) * 2.0))
                    if 0 <= rx_p < self.w and 0 <= ry_p < self.h:
                        px[rx_p, ry_p] = self.ripple_rgba
            else:
                sr, sg, sb = self.shadow_rgb
                for dy in (-2, -1, 0, 1):
                    sy = self.root_y + dy
                    if 0 <= sy < self.h:
                        for x in range(int(scx - srx - 1), int(scx + srx + 2)):
                            if 0 <= x < self.w:
                                nd = math.hypot((x - scx) / srx, dy / 2.2)
                                if nd <= 1.0:
                                    alpha = int(54 * (1.0 - nd * 0.65))
                                    px[x, sy] = (sr, sg, sb, alpha)

        for y in range(self.h):
            for x in range(self.w):
                cell = self.grid[y][x]
                if cell is not None:
                    ramp, lv, _ = cell
                    tones = ramp["tones"]
                    idx = int(round(lv * (len(tones) - 1)))
                    idx = max(0, min(len(tones) - 1, idx))
                    r, g, b = tones[idx]
                    px[x, y] = (r, g, b, 255)

        for x in range(self.w):
            lowest_filled = -1
            for nx in (max(0, x - 1), x, min(self.w - 1, x + 1)):
                for y in range(self.h - 1, -1, -1):
                    if self.grid[y][nx] is not None:
                        lowest_filled = max(lowest_filled, y)
                        break
            if lowest_filled < 0:
                continue
            for y in range(self.h):
                if self.grid[y][x] is not None or y >= lowest_filled - 1:
                    continue
                neighbors = []
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if 0 <= nx < self.w and 0 <= ny < self.h and self.grid[ny][nx] is not None:
                        neighbors.append((nx - x, ny - y, self.grid[ny][nx]))
                if neighbors:
                    _, _, (ramp, lv, _) = max(neighbors, key=lambda item: item[2][1])
                    is_sun_edge = lv >= 0.58 and any(dy >= 0 or dx >= 0 for dx, dy, _ in neighbors)
                    oc = ramp["out_warm"] if is_sun_edge else ramp["out_dark"]
                    px[x, y] = (oc[0], oc[1], oc[2], 255)

        out_acc = getattr(self, "_accent_outline", (47, 62, 33))
        for (ax, ay), rgba in self.accents.items():
            if 0 <= ax < self.w and 0 <= ay < self.h:
                px[ax, ay] = rgba
        for (ax, ay) in list(self.accents.keys()):
            for nx, ny in ((ax - 1, ay), (ax + 1, ay), (ax, ay - 1), (ax, ay + 1)):
                if 0 <= nx < self.w and 0 <= ny < self.root_y - 1:
                    if px[nx, ny][3] < 100:
                        px[nx, ny] = (out_acc[0], out_acc[1], out_acc[2], 235)

        # Jaminan 0 piksel #000000
        for y in range(self.h):
            for x in range(self.w):
                r, g, b, a = px[x, y]
                if a > 0 and r == 0 and g == 0 and b == 0:
                    px[x, y] = (24, 32, 22, a)
        return img


def make_tuft(biome: str, windy: bool = False, flowers: list[tuple[tuple[int, int, int], tuple[int, int, int]]] | None = None, seed: int = 1) -> Image.Image:
    rng = random.Random(seed)
    W, H, root_y = 28, 16, 14
    ramp = RAMPS[biome]
    fc = FoliageCanvas(W, H, root_y, ramp["shadow"])
    cx = W // 2
    if windy:
        specs = [
            (-7, -2, -7, -10, -7, 1.2, 1.1, 0.45, 0, -0.18),
            (-3, -2, 0, 5, -9, 1.3, 1.2, 0.45, 0, -0.14),
            (5, -2, 8, 11, -8, 1.2, 1.1, 0.45, 1, -0.04),
            (-4, 0, -1, 3, -10, 1.4, 1.3, 0.45, 2, 0.16),
            (1, 0, 5, 9, -9, 1.4, 1.2, 0.45, 2, 0.08),
            (-1, 0, -4, -6, -6, 1.2, 1.1, 0.45, 2, 0.12),
        ]
        lobes = 0
    else:
        specs = [
            (-6, -2, -8, -10, -6, 1.4, 1.6, 0.5, 0, -0.18),
            (6, -2, 8, 10, -6, 1.4, 1.6, 0.5, 0, -0.20),
            (-2, -1, -4, -6, -9, 1.5, 1.7, 0.55, 1, 0.12),
            (3, -1, 5, 7, -8, 1.5, 1.6, 0.55, 1, 0.02),
            (0, 0, -1, -1, -10, 1.6, 1.8, 0.55, 2, 0.16),
            (-4, 0, -6, -8, -5, 1.3, 1.5, 0.5, 2, 0.10),
            (4, 0, 6, 8, -5, 1.3, 1.5, 0.5, 2, -0.02),
        ]
        lobes = 1
    for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
        ry_here = root_y + rdy
        fc.draw_blade(
            (cx + rdx, ry_here),
            (cx + cdx, ry_here + tdy * 0.58),
            (cx + tdx + rng.uniform(-0.3, 0.3), ry_here + tdy),
            rb, rm, rt, ramp, lyr, bulge_lobes=lobes, light_bias=lb,
        )
    if flowers:
        positions = [(cx - 4, root_y - 7), (cx + 5, root_y - 5), (cx + 1, root_y - 8)]
        for (petal, core), (fx, fy) in zip(flowers, positions):
            fc.add_wildflower(fx, fy, petal, core, ramp["out_warm"])
    return fc.render()


def make_mid_grass(biome: str, windy: bool = False, seed: int = 2) -> Image.Image:
    W, H, root_y = 36, 24, 22
    ramp = RAMPS[biome]
    fc = FoliageCanvas(W, H, root_y, ramp["shadow"])
    cx = W // 2
    if windy:
        specs = [
            (-9, -3, -9, -13, -10, 1.3, 1.1, 0.45, 0, -0.20),
            (-5, -2, -1, 6, -16, 1.4, 1.2, 0.45, 0, -0.16),
            (4, -3, 8, 14, -13, 1.3, 1.2, 0.45, 0, -0.18),
            (-6, -1, -4, -3, -15, 1.5, 1.3, 0.45, 1, 0.08),
            (1, -1, 6, 12, -17, 1.5, 1.3, 0.45, 1, -0.02),
            (-3, 0, 1, 7, -18, 1.6, 1.4, 0.50, 2, 0.16),
            (5, 0, 8, 13, -12, 1.4, 1.2, 0.45, 2, 0.06),
            (-5, 0, -7, -9, -9, 1.4, 1.2, 0.45, 2, 0.12),
        ]
        lobes = 0
    else:
        specs = [
            (-9, -3, -11, -14, -11, 1.4, 1.7, 0.5, 0, -0.20),
            (9, -3, 11, 14, -10, 1.4, 1.6, 0.5, 0, -0.22),
            (-4, -2, -6, -8, -16, 1.5, 1.8, 0.55, 0, -0.12),
            (4, -2, 6, 8, -15, 1.5, 1.7, 0.55, 1, -0.04),
            (-6, -1, -8, -11, -14, 1.5, 1.7, 0.55, 1, 0.10),
            (-1, -1, -2, -3, -18, 1.6, 1.9, 0.55, 2, 0.16),
            (2, 0, 4, 6, -16, 1.5, 1.8, 0.55, 2, 0.06),
            (-5, 0, -7, -9, -9, 1.4, 1.6, 0.5, 2, 0.12),
            (5, 0, 7, 9, -9, 1.4, 1.5, 0.5, 2, -0.02),
        ]
        lobes = 1
    for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
        ry_here = root_y + rdy
        fc.draw_blade(
            (cx + rdx, ry_here),
            (cx + cdx, ry_here + tdy * 0.58),
            (cx + tdx, ry_here + tdy),
            rb, rm, rt, ramp, lyr, bulge_lobes=lobes, light_bias=lb,
        )
    return fc.render()


def make_tall_plume(biome: str, plume_ramp_key: str, mode: str = "foxtail") -> Image.Image:
    W, H, root_y = 42, 38, 35
    ramp = RAMPS[biome]
    pramp = RAMPS[plume_ramp_key]
    fc = FoliageCanvas(W, H, root_y, ramp["shadow"])
    cx = W // 2
    if mode == "pampas":
        blades = [
            (-10, -3, -10, -14, -13, 1.4, 1.2, 0.45, 0, -0.20),
            (-5, -2, 0, 7, -21, 1.5, 1.3, 0.45, 0, -0.16),
            (5, -3, 9, 15, -16, 1.4, 1.2, 0.45, 0, -0.18),
            (-7, -1, -5, -4, -20, 1.5, 1.3, 0.45, 1, 0.08),
            (1, -1, 6, 13, -22, 1.5, 1.3, 0.45, 1, -0.02),
            (-3, 0, 2, 8, -23, 1.6, 1.4, 0.50, 2, 0.16),
            (4, 0, 8, 14, -15, 1.5, 1.3, 0.45, 2, 0.06),
            (-7, 0, -8, -10, -11, 1.4, 1.2, 0.45, 2, 0.12),
        ]
        lobes = 0
        stems = [
            (-5, 0, 9, -31, 1.35),
            (0, 5, 15, -27, 1.25),
            (-8, -3, 3, -29, 1.20),
        ]
    else:
        blades = [
            (-10, -3, -12, -15, -12, 1.4, 1.7, 0.5, 0, -0.20),
            (10, -3, 12, 15, -11, 1.4, 1.7, 0.5, 0, -0.22),
            (-5, -2, -8, -10, -20, 1.5, 1.8, 0.5, 1, 0.08),
            (5, -2, 8, 10, -18, 1.5, 1.8, 0.5, 1, -0.04),
            (-7, -1, -9, -12, -14, 1.5, 1.8, 0.55, 2, 0.14),
            (-1, 0, -2, -3, -17, 1.6, 1.9, 0.55, 2, 0.14),
            (4, 0, 6, 8, -14, 1.5, 1.8, 0.55, 2, 0.04),
        ]
        lobes = 1
        stems = [
            (-3, -5, -7, -29, 1.35),
            (3, 5, 8, -26, 1.25),
            (0, -1, -1, -31, 1.45),
        ]

    for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in blades:
        ry_here = root_y + rdy
        fc.draw_blade(
            (cx + rdx, ry_here),
            (cx + cdx, ry_here + tdy * 0.58),
            (cx + tdx, ry_here + tdy),
            rb, rm, rt, ramp, lyr, bulge_lobes=lobes, light_bias=lb,
        )
    for sx, mx, ex, ey, pr in stems:
        fc.draw_blade((cx + sx, root_y - 3), (cx + mx, root_y - 17), (cx + ex, root_y + ey), 0.85, 0.65, 0.45, ramp, 1, 0, 0.0)
        fc.draw_seed_plume(
            (cx + mx * 0.75, root_y + ey + 10),
            (cx + (mx + ex) * 0.5, root_y + ey + 5),
            (cx + ex, root_y + ey),
            pr, pramp, 2, style_mode=mode,
        )
    return fc.render()


def make_cattail(swamp: bool = False) -> Image.Image:
    W, H, root_y = 38, 38, 35
    biome = "swamp" if swamp else "river"
    ripple = (162, 186, 134, 165) if swamp else (218, 245, 238, 185)
    ramp = RAMPS[biome]
    fc = FoliageCanvas(W, H, root_y, ramp["shadow"], ripple_rgba=ripple)
    cx = W // 2
    blades = [
        (-9, -3, -11, -14, -12, 1.3, 1.5, 0.45, 0, -0.20),
        (9, -3, 11, 14, -11, 1.3, 1.5, 0.45, 0, -0.22),
        (-5, -2, -7, -9, -21, 1.3, 1.3, 0.45, 1, 0.08),
        (5, -2, 7, 9, -19, 1.3, 1.3, 0.45, 1, -0.02),
        (-2, 0, -3, -4, -15, 1.4, 1.6, 0.5, 2, 0.14),
        (3, 0, 5, 7, -14, 1.4, 1.6, 0.5, 2, 0.06),
    ]
    for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in blades:
        ry_here = root_y + rdy
        fc.draw_blade(
            (cx + rdx, ry_here),
            (cx + cdx, ry_here + tdy * 0.56),
            (cx + tdx, ry_here + tdy),
            rb, rm, rt, ramp, lyr, bulge_lobes=1, light_bias=lb,
        )
    fc.draw_blade((cx - 4, root_y - 2), (cx - 5, root_y - 17), (cx - 5, root_y - 30), 0.9, 0.7, 0.45, ramp, 1, 0, 0.08)
    fc.draw_blade((cx + 2, root_y - 2), (cx + 3, root_y - 15), (cx + 3, root_y - 26), 0.9, 0.7, 0.45, ramp, 1, 0, -0.02)
    fc.draw_cattail_head(cx - 5, root_y - 30, root_y - 20, 1.85, 2)
    fc.draw_cattail_head(cx + 3, root_y - 26, root_y - 17, 1.70, 2)
    return fc.render()


def main() -> None:
    os.makedirs(NATURE_DIR, exist_ok=True)
    assets: list[tuple[str, Image.Image, tuple[int, int, int]]] = [
        # Upgrade 4 file clutter lama
        ("clutter_thick_grass.png", make_tuft("spring", windy=False, seed=11), (155, 199, 92)),
        ("clutter_thick_grass_dark.png", make_tuft("forest", windy=False, seed=12), (112, 151, 82)),
        ("clutter_thick_grass_dry.png", make_tuft("dry", windy=True, seed=13), (155, 199, 92)),
        ("clutter_clovers.png", make_tuft("spring", windy=False, flowers=[((250, 245, 218), (228, 166, 52)), ((244, 220, 110), (196, 122, 44))], seed=14), (155, 199, 92)),
        # 9 Rumput Pendek & Bunga Bioma
        ("grass_tuft_spring.png", make_tuft("spring", windy=False, seed=21), (155, 199, 92)),
        ("grass_flower_spring.png", make_tuft("spring", windy=False, flowers=[((250, 245, 218), (228, 166, 52)), ((246, 192, 198), (218, 148, 56))], seed=22), (155, 199, 92)),
        ("grass_tuft_forest.png", make_tuft("forest", windy=False, seed=23), (112, 151, 82)),
        ("grass_flower_forest.png", make_tuft("forest", windy=False, flowers=[((222, 244, 214), (156, 206, 118))], seed=24), (112, 151, 82)),
        ("grass_tuft_river.png", make_tuft("river", windy=False, seed=25), (155, 199, 92)),
        ("grass_tuft_dry.png", make_tuft("dry", windy=True, seed=26), (155, 199, 92)),
        ("grass_flower_dry.png", make_tuft("dry", windy=True, flowers=[((248, 224, 108), (198, 124, 42)), ((250, 244, 210), (226, 164, 52))], seed=27), (155, 199, 92)),
        ("grass_tuft_swamp.png", make_tuft("swamp", windy=False, seed=28), (108, 130, 82)),
        ("grass_tuft_snow.png", make_tuft("snow", windy=False, seed=29), (214, 232, 244)),
        # 6 Rumput Liar Sedang (Y-sorted)
        ("grass_mid_spring.png", make_mid_grass("spring", windy=False, seed=31), (155, 199, 92)),
        ("grass_mid_forest.png", make_mid_grass("forest", windy=False, seed=32), (112, 151, 82)),
        ("grass_mid_river.png", make_mid_grass("river", windy=False, seed=33), (155, 199, 92)),
        ("grass_mid_dry.png", make_mid_grass("dry", windy=True, seed=34), (155, 199, 92)),
        ("grass_mid_swamp.png", make_mid_grass("swamp", windy=False, seed=35), (108, 130, 82)),
        ("grass_mid_snow.png", make_mid_grass("snow", windy=False, seed=36), (214, 232, 244)),
        # 7 Ilalang Tinggi & Gelagah Air (Y-sorted)
        ("reed_plume_spring.png", make_tall_plume("spring", "plume_silver", mode="spikelet"), (155, 199, 92)),
        ("reed_plume_forest.png", make_tall_plume("forest", "plume_forest", mode="spikelet"), (112, 151, 82)),
        ("reed_plume_gold.png", make_tall_plume("dry", "plume_gold", mode="pampas"), (155, 199, 92)),
        ("reed_plume_gold_b.png", make_tall_plume("dry", "plume_gold", mode="foxtail"), (155, 199, 92)),
        ("reed_plume_snow.png", make_tall_plume("snow", "plume_frost", mode="foxtail"), (214, 232, 244)),
        ("reed_cattail.png", make_cattail(swamp=False), (139, 199, 192)),
        ("reed_cattail_swamp.png", make_cattail(swamp=True), (98, 128, 104)),
    ]

    # Simpan tiap PNG & validasi 0 pure black
    cols = 6
    rows = math.ceil(len(assets) / cols)
    cell_w, cell_h = 64, 56
    sheet = Image.new("RGBA", (cols * cell_w + 8, rows * cell_h + 8), (40, 28, 22, 255))

    for idx, (fname, im, bg_rgb) in enumerate(assets):
        out_path = os.path.join(NATURE_DIR, fname)
        im.save(out_path)
        # Cek 0 pure black
        for r, g, b, a in im.get_flattened_data():
            assert not (a > 0 and r == 0 and g == 0 and b == 0), f"Pure black in {fname}!"

        c = idx % cols
        r_i = idx // cols
        bx = 4 + c * cell_w
        by = 4 + r_i * cell_h
        ImageDraw.Draw(sheet).rectangle([bx, by, bx + cell_w - 3, by + cell_h - 3], fill=(*bg_rgb, 255), outline=(96, 72, 50, 255))
        sheet.alpha_composite(im, (bx + (cell_w - 2 - im.size[0]) // 2, by + cell_h - 8 - im.size[1]))

    os.makedirs(os.path.dirname(PREVIEW_SHEET), exist_ok=True)
    sheet_3x = sheet.resize((sheet.size[0] * 3, sheet.size[1] * 3), Image.Resampling.NEAREST)
    sheet_3x.save(PREVIEW_SHEET)
    print(f"Generated {len(assets)} PNGs in {NATURE_DIR} (0 pure-black) & contact sheet {PREVIEW_SHEET}")


if __name__ == "__main__":
    main()

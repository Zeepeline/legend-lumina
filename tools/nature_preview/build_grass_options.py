#!/usr/bin/env python3
"""
Generator Preview Prosedural v2 — 3 Opsi Gaya Rumput & Ilalang (Selaras DNA Pohon Legenda Lumina)
Skala asli kanvas: 480x270 (di-upscale integer 3x nearest -> 1440x810 untuk inspeksi tajam).

Perbaikan v2 hasil Self-Review Kritis:
1. Pangkal bawah TIDAK rata horizontal & TIDAK menggumpal seperti batang pohon:
   helai tumbuh berjajar melebar mengikuti busur elips alami (pinggir lebih tinggi, tengah lebih rendah)
   dengan gerigi akar organik & ruang sela antar-helai.
2. Malai ilalang ramping bertekstur bulir biji/bulu (bukan bongkahan bulat seperti tulip).
3. Penempatan di adegan Desa & Padang 100% memvalidasi seluruh tapak rumput (0 rumput nyasar ke jalan cokelat),
   Gelagah tumbuh langsung di air dangkal lengkap dengan cincin riak air 1 px, dan semak LAMA tidak terpotong label.
4. 0 piksel hitam murni (#000000).
"""

from __future__ import annotations
import math
import os
import random
from PIL import Image, ImageDraw

ROOT_DIR = "/Users/herlambang/Documents/legend-lumina"
OUT_DIR = os.path.join(ROOT_DIR, "docs/previews")

# ---------------------------------------------------------------------------
# Palet Eksak Pohon Legenda Lumina (0 #000000)
# ---------------------------------------------------------------------------
RAMP_SPRING = {
    "out_dark": (36, 48, 30),      # #24301e dari tree_tall
    "out_warm": (53, 68, 36),      # #354424 selout sisi matahari
    "tones": [
        (45, 58, 33),              # deep root crevice
        (66, 82, 40),              # lower shadow
        (92, 108, 47),             # mid-dark
        (114, 130, 52),            # mid green (#6f7d33 family)
        (142, 156, 58),            # sunlit mid (#869037/#949b3a)
        (174, 178, 64),            # warm highlight (#aeae40)
        (205, 196, 76),            # crown sun tip (#cdc44c)
    ],
}

RAMP_DRY_LEAF = {
    "out_dark": (40, 54, 32),
    "out_warm": (62, 80, 40),
    "tones": [
        (54, 74, 40),              # #3a502c family dari tree_tall_dry
        (74, 98, 48),
        (96, 122, 56),
        (120, 144, 64),
        (148, 166, 72),
        (178, 186, 82),
        (204, 198, 92),
    ],
}

RAMP_PLUME_GOLD = {
    "out_dark": (84, 69, 42),      # #54452a dari tree_tall
    "out_warm": (118, 96, 52),
    "tones": [
        (134, 108, 54),
        (162, 134, 66),
        (188, 162, 82),
        (210, 186, 100),
        (228, 208, 126),
        (240, 224, 152),
        (248, 238, 180),
    ],
}

RAMP_PLUME_SILVER = {
    "out_dark": (72, 82, 44),
    "out_warm": (104, 114, 58),
    "tones": [
        (132, 140, 72),
        (160, 166, 92),
        (188, 190, 116),
        (212, 212, 144),
        (230, 226, 170),
        (242, 238, 194),
        (250, 246, 214),
    ],
}

RAMP_REED_LEAF = {
    "out_dark": (30, 48, 36),
    "out_warm": (46, 72, 48),
    "tones": [
        (40, 66, 44),
        (56, 88, 52),
        (76, 114, 60),
        (98, 138, 68),
        (124, 162, 76),
        (154, 184, 86),
        (184, 204, 98),
    ],
}

RAMP_CATTAIL = {
    "out_dark": (52, 34, 22),      # #342216 dari tree_tall_dry trunk
    "out_warm": (74, 50, 34),
    "tones": [
        (70, 49, 35),              # #463123 dari tree_tall trunk
        (92, 62, 42),
        (114, 76, 50),
        (131, 87, 56),             # #835738 dari tree_tall trunk
        (154, 106, 70),
        (174, 126, 86),
        (194, 148, 104),
    ],
}

# ---------------------------------------------------------------------------
# Bitmap Font Piksel Crisp 5x7
# ---------------------------------------------------------------------------
FONT_5X7 = {
    "A": ["01110", "10001", "10001", "11111", "10001", "10001", "10001"],
    "B": ["11110", "10001", "10001", "11110", "10001", "10001", "11110"],
    "C": ["01111", "10000", "10000", "10000", "10000", "10000", "01111"],
    "D": ["11110", "10001", "10001", "10001", "10001", "10001", "11110"],
    "E": ["11111", "10000", "10000", "11110", "10000", "10000", "11111"],
    "F": ["11111", "10000", "10000", "11110", "10000", "10000", "10000"],
    "G": ["01111", "10000", "10000", "10111", "10001", "10001", "01111"],
    "H": ["10001", "10001", "10001", "11111", "10001", "10001", "10001"],
    "I": ["111", "010", "010", "010", "010", "010", "111"],
    "J": ["00111", "00010", "00010", "00010", "10010", "10010", "01100"],
    "K": ["10001", "10010", "10100", "11000", "10100", "10010", "10001"],
    "L": ["10000", "10000", "10000", "10000", "10000", "10000", "11111"],
    "M": ["10001", "11011", "10101", "10101", "10001", "10001", "10001"],
    "N": ["10001", "11001", "10101", "10011", "10001", "10001", "10001"],
    "O": ["01110", "10001", "10001", "10001", "10001", "10001", "01110"],
    "P": ["11110", "10001", "10001", "11110", "10000", "10000", "10000"],
    "Q": ["01110", "10001", "10001", "10001", "10101", "10010", "01101"],
    "R": ["11110", "10001", "10001", "11110", "10100", "10010", "10001"],
    "S": ["01111", "10000", "10000", "01110", "00001", "00001", "11110"],
    "T": ["11111", "00100", "00100", "00100", "00100", "00100", "00100"],
    "U": ["10001", "10001", "10001", "10001", "10001", "10001", "01110"],
    "V": ["10001", "10001", "10001", "10001", "10001", "01010", "00100"],
    "W": ["10001", "10001", "10001", "10101", "10101", "11011", "10001"],
    "X": ["10001", "10001", "01010", "00100", "01010", "10001", "10001"],
    "Y": ["10001", "10001", "01010", "00100", "00100", "00100", "00100"],
    "Z": ["11111", "00001", "00010", "00100", "01000", "10000", "11111"],
    "0": ["01110", "10001", "10011", "10101", "11001", "10001", "01110"],
    "1": ["010", "110", "010", "010", "010", "010", "111"],
    "2": ["01110", "10001", "00001", "00110", "01000", "10000", "11111"],
    "3": ["11110", "00001", "00001", "01110", "00001", "00001", "11110"],
    "4": ["10010", "10010", "10010", "11111", "00010", "00010", "00010"],
    "5": ["11111", "10000", "10000", "11110", "00001", "00001", "11110"],
    "6": ["01110", "10000", "10000", "11110", "10001", "10001", "01110"],
    "7": ["11111", "00001", "00010", "00100", "01000", "01000", "01000"],
    "8": ["01110", "10001", "10001", "01110", "10001", "10001", "01110"],
    "9": ["01110", "10001", "10001", "01111", "00001", "00001", "01110"],
    "-": ["0000", "0000", "0000", "1111", "0000", "0000", "0000"],
    ":": ["0", "1", "0", "0", "0", "1", "0"],
    ".": ["0", "0", "0", "0", "0", "0", "1"],
    "(": ["01", "10", "10", "10", "10", "10", "01"],
    ")": ["10", "01", "01", "01", "01", "01", "10"],
    "&": ["01100", "10010", "10100", "01000", "10101", "10010", "01101"],
    "/": ["0001", "0001", "0010", "0100", "1000", "1000", "0000"],
    "x": ["0000", "0000", "1001", "0110", "0110", "1001", "0000"],
    "+": ["000", "010", "010", "111", "010", "010", "000"],
    " ": ["000", "000", "000", "000", "000", "000", "000"],
}


def measure_text(text: str) -> int:
    w = 0
    for ch in text:
        g = FONT_5X7.get(ch, FONT_5X7.get(ch.upper(), FONT_5X7[" "]))
        w += len(g[0]) + 1
    return max(0, w - 1)


def draw_pixel_text(
    img: Image.Image,
    x: int,
    y: int,
    text: str,
    color: tuple[int, int, int, int] = (247, 236, 206, 255),
    shadow: tuple[int, int, int, int] | None = (36, 24, 18, 220),
    align: str = "left",
) -> None:
    tw = measure_text(text)
    if align == "center":
        x -= tw // 2
    elif align == "right":
        x -= tw
    px = img.load()
    W, H = img.size
    cx = x
    for ch in text:
        g = FONT_5X7.get(ch, FONT_5X7.get(ch.upper(), FONT_5X7[" "]))
        gw = len(g[0])
        for ry, row in enumerate(g):
            for rx, bit in enumerate(row):
                if bit == "1":
                    if shadow is not None and 0 <= cx + rx + 1 < W and 0 <= y + ry + 1 < H:
                        px[cx + rx + 1, y + ry + 1] = shadow
                    if 0 <= cx + rx < W and 0 <= y + ry < H:
                        px[cx + rx, y + ry] = color
        cx += gw + 1


# ---------------------------------------------------------------------------
# Engine Kanvas Rumput & Ilalang Painterly Pixel-Art v2
# ---------------------------------------------------------------------------
class FoliageCanvas:
    """Buffer piksel dengan busur akar melengkung (non-flat), pencahayaan kiri-atas, & selout."""

    def __init__(self, w: int, h: int, root_y: int, water_ripple: bool = False) -> None:
        self.w = w
        self.h = h
        self.root_y = root_y
        self.water_ripple = water_ripple
        self.grid: list[list[tuple[dict, float, int] | None]] = [
            [None for _ in range(w)] for _ in range(h)
        ]
        # Simpan batas y pangkal tiap kolom x agar outline bawah terbuka mengikuti busur akar!
        self.col_root_y: list[int] = [root_y for _ in range(w)]
        self.accents: dict[tuple[int, int], tuple[int, int, int, int]] = {}

    def root_arc_y(self, x: float) -> int:
        """Busur akar alami: bagian tengah lebih rendah, sisi kiri/kanan naik 2-3 px + gerigi mikro."""
        dx = abs(x - self.w * 0.5) / max(1.0, self.w * 0.36)
        lift = int(round(min(3.5, (dx ** 1.45) * 3.2)))
        micro = (int(round(x)) * 5) % 2
        return self.root_y - lift + (0 if dx > 0.7 else micro - 1)

    def put_shaded(self, x: int, y: int, ramp: dict, light: float, layer: int, max_y: int | None = None) -> None:
        limit_y = self.root_arc_y(x) if max_y is None else max_y
        if 0 <= x < self.w and 0 <= y <= limit_y and y < self.h:
            self.col_root_y[x] = max(self.col_root_y[x], limit_y)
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
        """Meraster helai rumput / kelopak daun melengkung Bezier yang menyempit rapi di pangkal & pucuk."""
        steps = int(max(26, math.hypot(p2[0] - p0[0], p2[1] - p0[1]) * 3.6))
        prev_ix, prev_iy = None, None
        base_limit = int(round(p0[1]))
        for i in range(steps + 1):
            t = i / steps
            mt = 1.0 - t
            bx = mt * mt * p0[0] + 2 * mt * t * p1[0] + t * t * p2[0]
            by = mt * mt * p0[1] + 2 * mt * t * p1[1] + t * t * p2[1]

            # Sedikit meramping di pangkal t=0 agar beberapa helai tidak melebur jadi batang pohon!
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
                    dist = math.hypot(dx, dy)
                    if dist <= rad:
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
        """
        Menggambar malai bulir ilalang yang RAMPING & BERTEKSTUR BIJI/BULU (bukan bulatan telur!):
        - 'foxtail': bulir ekor rubah berbutir organik (Opsi A)
        - 'pampas': malai alang-alang berbulu miring tertiup angin (Opsi B)
        - 'spikelet': bulir padi/rumput liar berbutir berselang-seling kiri-kanan (Opsi C)
        """
        steps = 26
        for i in range(steps + 1):
            t = i / steps
            mt = 1.0 - t
            bx = mt * mt * p0[0] + 2 * mt * t * p1[0] + t * t * p2[0]
            by = mt * mt * p0[1] + 2 * mt * t * p1[1] + t * t * p2[1]
            ix, iy = int(round(bx)), int(round(by))

            if style_mode == "spikelet":
                # Poros tipis + butir biji berselang-seling kiri-kanan
                self.put_shaded(ix, iy, ramp, 0.55 + 0.35 * t, layer, max_y=self.root_y)
                if i % 4 == 1 and 0.10 < t < 0.92:
                    side = -1 if (i // 4) % 2 == 0 else 1
                    lv_grain = 0.82 if side < 0 else 0.48
                    self.put_shaded(ix + side, iy, ramp, lv_grain, layer, max_y=self.root_y)
                    self.put_shaded(ix + side, iy - 1, ramp, min(1.0, lv_grain + 0.12), layer, max_y=self.root_y)
                continue

            # Envelope ramping meruncing tajam di ujung atas (t -> 1.0)
            envelope = (math.sin(t * math.pi) ** 0.85) * (1.0 - 0.32 * t)
            rad = max(0.52, max_rad * envelope)

            if style_mode == "pampas" and i % 3 == 0 and 0.12 < t < 0.88:
                # Helai bulu malai miring searah angin
                side = 1 if (i // 3) % 2 == 0 else -1
                fx = int(round(bx + side * (rad + 1.1)))
                fy = int(round(by - 0.8))
                self.put_shaded(fx, fy, ramp, 0.84 if side < 0 else 0.52, layer, max_y=self.root_y)

            ir = int(math.ceil(rad + 0.3))
            for dy in range(-ir, ir + 1):
                for dx in range(-ir, ir + 1):
                    if math.hypot(dx, dy) <= rad:
                        nx = dx / max(0.7, rad)
                        # Tekstur butir biji mikro agar tidak rata polos
                        grain = 0.08 if ((ix + dx + iy + dy) % 2 == 0) else -0.06
                        lv = 0.44 + 0.38 * t - 0.28 * nx + grain
                        self.put_shaded(ix + dx, iy + dy, ramp, lv, layer, max_y=self.root_y)

    def draw_cattail_head(
        self, cx: float, top_y: float, bot_y: float, rad: float, layer: int
    ) -> None:
        """Kepala sosis cokelat beludru ekor kucing + tangkai pucuk krem tipis."""
        ix_top = int(round(cx))
        for sy in range(int(round(top_y)) - 3, int(round(top_y))):
            self.put_shaded(ix_top, sy, RAMP_PLUME_GOLD, 0.75, layer, max_y=self.root_y)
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
                    self.put_shaded(ix_top + dx, iy, RAMP_CATTAIL, lv, layer, max_y=self.root_y)

    def add_wildflower(
        self, cx: int, cy: int, petal_rgb: tuple[int, int, int], core_rgb: tuple[int, int, int]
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

    def render(self) -> Image.Image:
        img = Image.new("RGBA", (self.w, self.h), (0, 0, 0, 0))
        px = img.load()

        # Cari rentang x pangkal untuk bayangan kontak tanah atau cincin riak air
        xs_root = [
            x for x in range(self.w)
            if any(self.grid[y][x] is not None for y in range(max(0, self.root_y - 6), self.h))
        ]
        if xs_root:
            min_rx, max_rx = min(xs_root), max(xs_root)
            scx = 0.5 * (min_rx + max_rx)
            srx = max(3.5, 0.54 * (max_rx - min_rx) + 1.5)
            if self.water_ripple:
                # Cincin riak air piksel 1 px di sekeliling pangkal gelagah!
                for ang_i in range(36):
                    ang = (ang_i / 36.0) * math.tau
                    rx_p = int(round(scx + math.cos(ang) * (srx + 1.5)))
                    ry_p = int(round(self.root_y - 1 + math.sin(ang) * 2.3))
                    if 0 <= rx_p < self.w and 0 <= ry_p < self.h:
                        px[rx_p, ry_p] = (218, 245, 238, 185)
            else:
                for dy in (-2, -1, 0, 1):
                    sy = self.root_y + dy
                    if 0 <= sy < self.h:
                        for x in range(int(scx - srx - 1), int(scx + srx + 2)):
                            if 0 <= x < self.w:
                                nd = math.hypot((x - scx) / srx, dy / 2.2)
                                if nd <= 1.0:
                                    alpha = int(58 * (1.0 - nd * 0.65))
                                    px[x, sy] = (36, 48, 30, alpha)

        # Isi piksel daun & malai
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

        # Selective Colored Outline 1 px (OPEN-BOTTOM mengikuti busur akar tiap kolom!)
        for x in range(self.w):
            # Cari piksel terendah yang terisi pada kolom x atau tetangganya
            lowest_filled = -1
            for nx in (max(0, x - 1), x, min(self.w - 1, x + 1)):
                for y in range(self.h - 1, -1, -1):
                    if self.grid[y][nx] is not None:
                        lowest_filled = max(lowest_filled, y)
                        break
            if lowest_filled < 0:
                continue

            for y in range(self.h):
                if self.grid[y][x] is not None:
                    continue
                # Lewati 2 baris terbawah di pangkal kolom ini supaya akarnya menyatu ke rumput tanah!
                if y >= lowest_filled - 1:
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

        # Aksen bunga liar mungil
        for (ax, ay), rgba in self.accents.items():
            if 0 <= ax < self.w and 0 <= ay < self.h:
                px[ax, ay] = rgba
        for (ax, ay) in list(self.accents.keys()):
            for nx, ny in ((ax - 1, ay), (ax + 1, ay), (ax, ay - 1), (ax, ay + 1)):
                if 0 <= nx < self.w and 0 <= ny < self.root_y - 1:
                    if px[nx, ny][3] < 100:
                        px[nx, ny] = (47, 62, 33, 230)

        return img


# ---------------------------------------------------------------------------
# Pembangun 6 Spesimen untuk Masing-Masing Opsi Gaya (A, B, C)
# ---------------------------------------------------------------------------
def build_specimen(style: str, kind: str, seed: int = 1) -> tuple[Image.Image, int]:
    """
    style: 'A' (Clustered Ghibli), 'B' (Wind-Swept Ribbon), 'C' (Wildflora & Meadow Spikelets)
    kind: 'short', 'flower', 'mid', 'tall_green', 'tall_gold', 'reed'
    """
    rng = random.Random(seed * 97 + ord(style) * 13 + len(kind) * 7)

    if kind in ("short", "flower"):
        W, H, root_y = 28, 18, 15
    elif kind == "mid":
        W, H, root_y = 36, 26, 23
    else:
        W, H, root_y = 42, 40, 36

    fc = FoliageCanvas(W, H, root_y, water_ripple=(kind == "reed"))
    cx = W // 2
    leaf_ramp = (
        RAMP_DRY_LEAF
        if kind == "tall_gold"
        else (RAMP_REED_LEAF if kind == "reed" else RAMP_SPRING)
    )

    if style == "A":
        # ===================================================================
        # OPSI A: RUMPUN EMPUK GHIBLI (Helai Klaster Berkipas + Foxtail Ramping)
        # ===================================================================
        if kind in ("short", "flower"):
            # (root_dx, root_dy, ctrl_dx, tip_dx, tip_dy, r_base, r_mid, r_tip, layer, light_bias)
            specs = [
                (-6, -2, -9, -11, -7, 1.4, 1.7, 0.5, 0, -0.18),
                (6, -2, 9, 11, -7, 1.4, 1.6, 0.5, 0, -0.20),
                (-2, -1, -4, -6, -10, 1.5, 1.8, 0.55, 1, 0.12),
                (3, -1, 5, 7, -9, 1.5, 1.7, 0.55, 1, 0.02),
                (0, 0, -1, -1, -11, 1.6, 1.9, 0.55, 2, 0.16),
                (-4, 0, -6, -8, -6, 1.4, 1.6, 0.5, 2, 0.10),
                (4, 0, 6, 8, -6, 1.4, 1.6, 0.5, 2, -0.02),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.55),
                    (cx + tdx + rng.uniform(-0.4, 0.4), ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )
            if kind == "flower":
                fc.add_wildflower(cx - 4, root_y - 8, (248, 244, 214), (226, 168, 56))
                fc.add_wildflower(cx + 5, root_y - 6, (244, 220, 110), (196, 122, 44))

        elif kind == "mid":
            specs = [
                (-9, -3, -12, -15, -12, 1.4, 1.7, 0.5, 0, -0.20),
                (9, -3, 12, 15, -11, 1.4, 1.7, 0.5, 0, -0.22),
                (-4, -2, -6, -8, -17, 1.5, 1.9, 0.55, 0, -0.12),
                (4, -2, 6, 9, -16, 1.5, 1.8, 0.55, 1, -0.04),
                (-6, -1, -9, -12, -15, 1.5, 1.8, 0.55, 1, 0.10),
                (-1, -1, -2, -3, -19, 1.6, 2.0, 0.55, 2, 0.16),
                (2, 0, 4, 6, -17, 1.5, 1.9, 0.55, 2, 0.06),
                (-5, 0, -7, -9, -10, 1.4, 1.7, 0.5, 2, 0.12),
                (5, 0, 7, 10, -10, 1.4, 1.6, 0.5, 2, -0.02),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.55),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )

        else:
            base_specs = [
                (-10, -3, -13, -16, -13, 1.4, 1.7, 0.5, 0, -0.20),
                (10, -3, 13, 16, -12, 1.4, 1.7, 0.5, 0, -0.22),
                (-5, -2, -8, -11, -21, 1.5, 1.8, 0.5, 1, 0.08),
                (5, -2, 8, 11, -19, 1.5, 1.8, 0.5, 1, -0.04),
                (-7, -1, -10, -13, -15, 1.5, 1.8, 0.55, 2, 0.14),
                (-1, 0, -2, -3, -18, 1.6, 1.9, 0.55, 2, 0.14),
                (4, 0, 6, 9, -15, 1.5, 1.8, 0.55, 2, 0.04),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in base_specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.55),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )
            if kind == "reed":
                fc.draw_blade((cx - 3, root_y - 2), (cx - 4, root_y - 17), (cx - 4, root_y - 31), 0.9, 0.75, 0.5, leaf_ramp, 1, 0, 0.06)
                fc.draw_blade((cx + 3, root_y - 2), (cx + 4, root_y - 15), (cx + 5, root_y - 27), 0.9, 0.75, 0.5, leaf_ramp, 1, 0, -0.04)
                fc.draw_cattail_head(cx - 4, root_y - 31, root_y - 21, 1.9, 2)
                fc.draw_cattail_head(cx + 5, root_y - 27, root_y - 18, 1.7, 2)
            else:
                plume_r = RAMP_PLUME_GOLD if kind == "tall_gold" else RAMP_PLUME_SILVER
                # 3 tangkai foxtail ramping melengkung lembut (bukan bulatan telur!)
                stems = [
                    (-3, -5, -8, -31, 1.35),
                    (3, 5, 9, -28, 1.25),
                    (0, -1, -2, -33, 1.45),
                ]
                for sx, mx, ex, ey, pr in stems:
                    fc.draw_blade((cx + sx, root_y - 3), (cx + mx, root_y - 18), (cx + ex, root_y + ey), 0.85, 0.65, 0.45, leaf_ramp, 1, 0, 0.0)
                    fc.draw_seed_plume(
                        (cx + mx * 0.75, root_y + ey + 11),
                        (cx + (mx + ex) * 0.5, root_y + ey + 5),
                        (cx + ex, root_y + ey),
                        pr, plume_r, 2, style_mode="foxtail",
                    )

    elif style == "B":
        # ===================================================================
        # OPSI B: PITA ANGIN MELENGKUNG (Helai Berjajar Renggang + Malai Pampas)
        # ===================================================================
        if kind in ("short", "flower"):
            blades = [
                (-8, -2, -8, -11, -7, 1.2, 1.1, 0.45, 0, -0.18),
                (-3, -2, 0, 5, -9, 1.3, 1.2, 0.45, 0, -0.14),
                (5, -2, 8, 12, -8, 1.2, 1.1, 0.45, 1, -0.04),
                (-5, 0, -2, 3, -11, 1.4, 1.3, 0.45, 2, 0.16),
                (1, 0, 5, 10, -10, 1.4, 1.2, 0.45, 2, 0.08),
                (-1, 0, -4, -6, -6, 1.2, 1.1, 0.45, 2, 0.12),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in blades:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.62),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=0, light_bias=lb,
                )
            if kind == "flower":
                fc.add_wildflower(cx + 3, root_y - 9, (250, 244, 210), (228, 162, 52))
                fc.add_wildflower(cx - 5, root_y - 6, (242, 214, 106), (192, 118, 42))

        elif kind == "mid":
            blades = [
                (-10, -3, -10, -14, -11, 1.3, 1.1, 0.45, 0, -0.20),
                (-5, -2, -1, 6, -17, 1.4, 1.2, 0.45, 0, -0.16),
                (4, -3, 9, 15, -14, 1.3, 1.2, 0.45, 0, -0.18),
                (-7, -1, -5, -4, -16, 1.5, 1.3, 0.45, 1, 0.08),
                (1, -1, 6, 13, -18, 1.5, 1.3, 0.45, 1, -0.02),
                (-3, 0, 1, 8, -20, 1.6, 1.4, 0.50, 2, 0.16),
                (5, 0, 9, 15, -13, 1.4, 1.2, 0.45, 2, 0.06),
                (-6, 0, -7, -10, -10, 1.4, 1.2, 0.45, 2, 0.12),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in blades:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.62),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=0, light_bias=lb,
                )

        else:
            blades = [
                (-11, -3, -11, -15, -14, 1.4, 1.2, 0.45, 0, -0.20),
                (-5, -2, 0, 8, -22, 1.5, 1.3, 0.45, 0, -0.16),
                (5, -3, 10, 17, -17, 1.4, 1.2, 0.45, 0, -0.18),
                (-8, -1, -5, -4, -21, 1.5, 1.3, 0.45, 1, 0.08),
                (1, -1, 6, 14, -23, 1.5, 1.3, 0.45, 1, -0.02),
                (-3, 0, 2, 9, -24, 1.6, 1.4, 0.50, 2, 0.16),
                (4, 0, 8, 15, -16, 1.5, 1.3, 0.45, 2, 0.06),
                (-7, 0, -8, -11, -12, 1.4, 1.2, 0.45, 2, 0.12),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in blades:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.62),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=0, light_bias=lb,
                )
            if kind == "reed":
                fc.draw_blade((cx - 4, root_y - 2), (cx - 1, root_y - 18), (cx + 2, root_y - 32), 0.9, 0.7, 0.45, leaf_ramp, 1, 0, 0.06)
                fc.draw_blade((cx + 2, root_y - 2), (cx + 5, root_y - 16), (cx + 8, root_y - 27), 0.9, 0.7, 0.45, leaf_ramp, 1, 0, -0.04)
                fc.draw_cattail_head(cx + 1, root_y - 32, root_y - 22, 1.8, 2)
                fc.draw_cattail_head(cx + 7, root_y - 27, root_y - 18, 1.7, 2)
            else:
                plume_r = RAMP_PLUME_GOLD if kind == "tall_gold" else RAMP_PLUME_SILVER
                stems = [
                    (-5, 0, 10, -33, 1.35),
                    (0, 6, 16, -29, 1.25),
                    (-8, -3, 4, -31, 1.20),
                ]
                for sx, mx, ex, ey, pr in stems:
                    fc.draw_blade((cx + sx, root_y - 3), (cx + mx, root_y - 18), (cx + ex, root_y + ey), 0.85, 0.65, 0.45, leaf_ramp, 1, 0, 0.0)
                    fc.draw_seed_plume(
                        (cx + mx + 1, root_y + ey + 11),
                        (cx + (mx + ex) * 0.5 + 1, root_y + ey + 5),
                        (cx + ex, root_y + ey),
                        pr, plume_r, 2, style_mode="pampas",
                    )

    else:
        # ===================================================================
        # OPSI C: HAMPARAN ALAM BERLAPIS & BULIR PADI LIAR (Wildflora & Spikelet)
        # ===================================================================
        if kind in ("short", "flower"):
            specs = [
                (-7, -2, -9, -11, -6, 1.4, 1.5, 0.5, 0, -0.16),
                (7, -2, 9, 11, -6, 1.4, 1.5, 0.5, 0, -0.18),
                (-3, -1, -4, -6, -12, 1.2, 1.0, 0.45, 1, 0.14),
                (2, -1, 3, 5, -10, 1.2, 1.0, 0.45, 1, 0.06),
                (0, 0, -1, -1, -8, 1.5, 1.6, 0.5, 2, 0.12),
                (-4, 0, -5, -7, -5, 1.3, 1.4, 0.5, 2, 0.10),
                (4, 0, 5, 7, -5, 1.3, 1.4, 0.5, 2, 0.0),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.56),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )
            fc.add_wildflower(cx + 3, root_y - 8, (250, 245, 218), (228, 166, 52))
            if kind == "flower":
                fc.add_wildflower(cx - 5, root_y - 7, (245, 216, 104), (196, 118, 42))
                fc.add_wildflower(cx + 7, root_y - 5, (246, 192, 198), (218, 148, 56))

        elif kind == "mid":
            specs = [
                (-9, -3, -12, -14, -10, 1.4, 1.6, 0.5, 0, -0.18),
                (9, -3, 12, 14, -10, 1.4, 1.6, 0.5, 0, -0.20),
                (-4, -2, -6, -8, -20, 1.3, 1.1, 0.45, 1, 0.12),
                (3, -2, 5, 7, -19, 1.3, 1.1, 0.45, 1, 0.02),
                (0, -1, 0, 1, -16, 1.3, 1.1, 0.45, 1, 0.08),
                (-2, 0, -3, -4, -12, 1.5, 1.7, 0.5, 2, 0.14),
                (4, 0, 6, 9, -12, 1.4, 1.6, 0.5, 2, 0.04),
                (-6, 0, -8, -10, -11, 1.4, 1.5, 0.5, 2, 0.12),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.56),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )
            fc.add_wildflower(cx - 5, root_y - 14, (250, 245, 218), (228, 166, 52))
            fc.add_wildflower(cx + 6, root_y - 11, (246, 222, 112), (196, 122, 42))

        else:
            specs = [
                (-10, -3, -13, -16, -12, 1.4, 1.6, 0.5, 0, -0.20),
                (10, -3, 13, 16, -11, 1.4, 1.6, 0.5, 0, -0.22),
                (-5, -2, -8, -11, -23, 1.3, 1.1, 0.45, 1, 0.10),
                (5, -2, 8, 11, -21, 1.3, 1.1, 0.45, 1, -0.02),
                (-2, 0, -4, -5, -15, 1.5, 1.7, 0.5, 2, 0.14),
                (3, 0, 6, 8, -14, 1.5, 1.7, 0.5, 2, 0.06),
                (-7, 0, -9, -12, -13, 1.4, 1.5, 0.5, 2, 0.12),
            ]
            for rdx, rdy, cdx, tdx, tdy, rb, rm, rt, lyr, lb in specs:
                ry_here = root_y + rdy
                fc.draw_blade(
                    (cx + rdx, ry_here),
                    (cx + cdx, ry_here + tdy * 0.56),
                    (cx + tdx, ry_here + tdy),
                    rb, rm, rt, leaf_ramp, lyr, bulge_lobes=1, light_bias=lb,
                )
            if kind == "reed":
                fc.draw_blade((cx - 5, root_y - 2), (cx - 6, root_y - 18), (cx - 6, root_y - 33), 0.9, 0.7, 0.45, leaf_ramp, 1, 0, 0.08)
                fc.draw_blade((cx + 1, root_y - 2), (cx + 2, root_y - 17), (cx + 2, root_y - 28), 0.9, 0.7, 0.45, leaf_ramp, 1, 0, 0.0)
                fc.draw_blade((cx + 6, root_y - 2), (cx + 7, root_y - 14), (cx + 8, root_y - 22), 0.85, 0.65, 0.45, leaf_ramp, 1, 0, -0.06)
                fc.draw_cattail_head(cx - 6, root_y - 33, root_y - 23, 1.9, 2)
                fc.draw_cattail_head(cx + 2, root_y - 28, root_y - 19, 1.8, 2)
                fc.draw_cattail_head(cx + 8, root_y - 22, root_y - 16, 1.5, 2)
            else:
                plume_r = RAMP_PLUME_GOLD if kind == "tall_gold" else RAMP_PLUME_SILVER
                stems = [
                    (-4, -5, -7, -33, 1.3),
                    (3, 5, 7, -30, 1.3),
                    (0, 0, 0, -27, 1.2),
                ]
                for sx, mx, ex, ey, pr in stems:
                    fc.draw_blade((cx + sx, root_y - 3), (cx + mx, root_y - 18), (cx + ex, root_y + ey), 0.8, 0.6, 0.45, leaf_ramp, 1, 0, 0.0)
                    fc.draw_seed_plume(
                        (cx + mx * 0.7, root_y + ey + 12),
                        (cx + (mx + ex) * 0.5, root_y + ey + 6),
                        (cx + ex, root_y + ey),
                        pr, plume_r, 2, style_mode="spikelet",
                    )
                fc.add_wildflower(cx - 8, root_y - 12, (250, 245, 218), (228, 166, 52))
                fc.add_wildflower(cx + 7, root_y - 10, (245, 218, 108), (196, 120, 42))

    return fc.render(), root_y


# ---------------------------------------------------------------------------
# Komposisi Panel Preview 480x270 Skala Asli + Upscale 3x Nearest
# ---------------------------------------------------------------------------
def draw_panel_box(
    img: Image.Image,
    x0: int,
    y0: int,
    x1: int,
    y1: int,
    fill: tuple[int, int, int, int],
    border_outer: tuple[int, int, int, int] = (46, 30, 22, 255),
    border_inner: tuple[int, int, int, int] = (196, 162, 102, 255),
) -> None:
    d = ImageDraw.Draw(img)
    d.rectangle([x0, y0, x1, y1], fill=fill, outline=border_outer)
    d.rectangle([x0 + 1, y0 + 1, x1 - 1, y1 - 1], outline=border_inner)


def make_shadow_oval(rx: int, ry: int, alpha: int = 72) -> Image.Image:
    im = Image.new("RGBA", (rx * 2 + 2, ry * 2 + 2), (0, 0, 0, 0))
    px = im.load()
    cx, cy = rx + 1, ry + 1
    for y in range(im.size[1]):
        for x in range(im.size[0]):
            if math.hypot((x - cx) / max(1, rx), (y - cy) / max(1, ry)) <= 1.0:
                px[x, y] = (36, 48, 30, alpha)
    return im


def is_pure_grass_patch(crop_im: Image.Image, gx: int, gy: int, pad_x: int = 9, pad_y: int = 4) -> bool:
    W, H = crop_im.size
    if not (pad_x <= gx < W - pad_x and pad_y <= gy < H - pad_y):
        return False
    for dy in (-pad_y, 0, pad_y):
        for dx in (-pad_x, 0, pad_x):
            r, g, b, _ = crop_im.getpixel((gx + dx, gy + dy))
            if not (g > r + 18 and g > 175 and b < 125):
                return False
    return True


def build_option_preview(style: str, title: str, subtitle: str) -> Image.Image:
    W, H = 480, 270
    canvas = Image.new("RGBA", (W, H), (44, 32, 24, 255))

    tree_green = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/nature/tree_tall.png")).convert("RGBA")
    tree_dry_sheet = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/nature/tree_tall_dry_v2_sheet.png")).convert("RGBA")
    tree_dry = tree_dry_sheet.crop((0, 0, 64, 124))
    rock_moss = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/nature/rock_moss.png")).convert("RGBA")
    old_grass = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/nature/clutter_thick_grass.png")).convert("RGBA")
    hero_sheet = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/hero/hero_mc2.png")).convert("RGBA")
    arka = hero_sheet.crop((0, 0, 64, 56))

    gnd_village = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/ground/gnd_village_custom.png")).convert("RGBA")
    gnd_meadow = Image.open(os.path.join(ROOT_DIR, "godot/assets/art/ground/gnd_meadow_custom.png")).convert("RGBA")

    # 1. Header Atas
    draw_panel_box(canvas, 4, 3, 475, 22, (58, 39, 28, 255))
    draw_pixel_text(canvas, 12, 9, title, (248, 232, 176, 255))
    draw_pixel_text(canvas, 468, 9, subtitle, (214, 200, 168, 255), align="right")

    # 2. Panel Kiri: Desa & Hutan Hijau (x=6..235, y=26..193)
    vx0, vy0, vw, vh = 6, 26, 230, 168
    crop_v = gnd_village.crop((100, 420, 100 + vw, 420 + vh))
    canvas.paste(crop_v, (vx0, vy0))

    left_props: list[tuple[int, Image.Image, int, int]] = []

    def add_prop(lst: list, spr: Image.Image, anchor_x: int, anchor_y: int, root_off_y: int) -> None:
        lst.append((anchor_y, spr, anchor_x - spr.size[0] // 2, anchor_y - root_off_y))

    # Sebar rumput pendek penambal HANYA di rumput hijau murni (0 di jalan tanah cokelat!)
    for idx, (gx, gy, kd) in enumerate([
        (44, 118, "short"), (76, 126, "flower"), (58, 134, "short"),
        (114, 78, "short"), (152, 60, "short"), (182, 74, "flower"), (208, 66, "short"),
        (104, 148, "flower"), (84, 156, "short"),
    ]):
        if is_pure_grass_patch(crop_v, gx, gy, 8, 3):
            sp, ry = build_specimen(style, kd, seed=10 + idx)
            canvas.alpha_composite(sp, (vx0 + gx - sp.size[0] // 2, vy0 + gy - ry))

    # Pohon Utama tree_tall.png + Batu Lumut
    t_sh = make_shadow_oval(18, 6, 68)
    canvas.alpha_composite(t_sh, (vx0 + 58 - t_sh.size[0] // 2, vy0 + 118 - t_sh.size[1] // 2))
    add_prop(left_props, tree_green, vx0 + 58, vy0 + 119, 121)
    add_prop(left_props, rock_moss, vx0 + 95, vy0 + 112, rock_moss.size[1] - 3)

    # Pembanding jujur aset lama di kiri bawah (utuh tidak terpotong label!)
    canvas.alpha_composite(old_grass, (vx0 + 6, vy0 + 123))
    draw_panel_box(canvas, vx0 + 8, vy0 + 153, vx0 + 54, vy0 + 165, (46, 32, 24, 232))
    draw_pixel_text(canvas, vx0 + 31, vy0 + 156, "LAMA", (222, 196, 158, 255), align="center")

    # Arka berdiri di padang rumput hijau (x=148, y=118 -> 100% di atas rumput hijau!)
    arka_sh = make_shadow_oval(8, 3, 80)
    arka_x, arka_y = vx0 + 148, vy0 + 116
    canvas.alpha_composite(arka_sh, (arka_x - arka_sh.size[0] // 2, arka_y - 3))
    add_prop(left_props, arka, arka_x, arka_y, 55)

    # Rumpun sedang & ilalang hijau mengelilingi Arka di atas rumput murni
    foliage_cluster_left = [
        (132, 104, "tall_green", 21),
        (166, 105, "mid", 22),
        (188, 96, "tall_green", 23),
        (120, 118, "mid", 24),
        (140, 122, "mid", 25),       # Menutup sepatu kiri Arka
        (160, 123, "mid", 26),       # Menutup sepatu kanan Arka
        (148, 138, "tall_green", 28),
    ]
    for gx, gy, kd, sd in foliage_cluster_left:
        if is_pure_grass_patch(crop_v, gx, gy, 8, 3):
            sp, ry = build_specimen(style, kd, seed=sd)
            add_prop(left_props, sp, vx0 + gx, vy0 + gy, ry)

    for _, spr, px_x, px_y in sorted(left_props, key=lambda it: it[0]):
        canvas.alpha_composite(spr, (px_x, px_y))

    draw_panel_box(canvas, vx0 + 3, vy0 + 3, vx0 + 132, vy0 + 15, (46, 32, 24, 232))
    draw_pixel_text(canvas, vx0 + 8, vy0 + 6, "DESA & HUTAN (1:1)", (244, 232, 192, 255))
    ImageDraw.Draw(canvas).rectangle([vx0 - 1, vy0 - 1, vx0 + vw, vy0 + vh], outline=(46, 30, 22, 255))

    # 3. Panel Kanan: Padang Angin & Tepi Air (x=244..473, y=26..193)
    mx0, my0, mw, mh = 244, 26, 230, 168
    crop_m = gnd_meadow.crop((940, 740, 940 + mw, 740 + mh))
    canvas.paste(crop_m, (mx0, my0))

    def is_shallow_water_near_bank(lx: int, ly: int) -> bool:
        # Hindari area di bawah papan judul kiri-atas (lx < 175 butuh ly >= 56 agar pucuk 36 px tidak tertimpa header!)
        min_ly = 56 if lx < 175 else 38
        if not (14 <= lx < mw - 14 and min_ly <= ly < mh - 10):
            return False
        r, g, b, _ = crop_m.getpixel((lx, ly))
        # Titik akar berada DI DALAM air biru-toska
        if not (b > 175 and g > 185):
            return False
        # Dan dekat dengan pasir/rumput pantai dalam radius 12 px (supaya di tepi air dangkal, bukan tengah danau!)
        return any(
            crop_m.getpixel((lx + dx, ly + dy))[2] < 145
            for dx, dy in ((-11, 0), (11, 0), (0, -11), (0, 11), (8, -8), (-8, 8))
        )

    right_props: list[tuple[int, Image.Image, int, int]] = []

    # Pohon sabana kering di daratan kanan-atas agar hamparan rumput bawahnya luas untuk ilalang emas
    tree_mx, tree_my = 192, 118
    for cand_x, cand_y in [(192, 118), (186, 122), (168, 118)]:
        if is_pure_grass_patch(crop_m, cand_x, cand_y, 10, 4):
            tree_mx, tree_my = cand_x, cand_y
            break
    td_sh = make_shadow_oval(18, 6, 68)
    canvas.alpha_composite(td_sh, (mx0 + tree_mx - td_sh.size[0] // 2, my0 + tree_my - 3))
    add_prop(right_props, tree_dry, mx0 + tree_mx, my0 + tree_my, 121)

    # Sebar ilalang emas berbulir & rumput pendek di hamparan rumput darat (bebas kanopi pohon & bebas papan judul!)
    rng_m = random.Random(518)
    placed_pts: list[tuple[int, int]] = [(tree_mx, tree_my)]
    for attempt in range(180):
        gx = rng_m.randint(18, mw - 18)
        min_gy = 56 if gx < 175 else 44
        gy = rng_m.randint(min_gy, mh - 12)
        if not is_pure_grass_patch(crop_m, gx, gy, 9, 4):
            continue
        # Jangan tumbuh di belakang kanopi pohon supaya pucuk ilalang tidak menabrak daun pohon
        if abs(gx - tree_mx) < 28 and (tree_my - 96) < gy < (tree_my - 4):
            continue
        if any(math.hypot(gx - px_i, gy - py_i) < 18 for px_i, py_i in placed_pts):
            continue
        placed_pts.append((gx, gy))
        if len(placed_pts) <= 5:
            sp, ry = build_specimen(style, "short" if attempt % 2 == 0 else "flower", seed=50 + attempt)
            canvas.alpha_composite(sp, (mx0 + gx - sp.size[0] // 2, my0 + gy - ry))
        else:
            kd = "tall_gold" if len(placed_pts) % 4 != 0 else "mid"
            sp, ry = build_specimen(style, kd, seed=50 + attempt)
            add_prop(right_props, sp, mx0 + gx, my0 + gy, ry)
        if len(placed_pts) >= 16:
            break

    # Sebar Gelagah Air / Cattail langsung di AIR DANGKAL tepi pantai (bebas papan judul!)
    reed_pts: list[tuple[int, int]] = []
    for gy in range(56, mh - 12, 8):
        for gx in range(18, mw - 18, 8):
            if is_shallow_water_near_bank(gx, gy):
                if all(math.hypot(gx - rx_i, gy - ry_i) >= 24 for rx_i, ry_i in reed_pts):
                    reed_pts.append((gx, gy))
                    sp, ry = build_specimen(style, "reed", seed=90 + len(reed_pts))
                    add_prop(right_props, sp, mx0 + gx, my0 + gy, ry)
            if len(reed_pts) >= 5:
                break
        if len(reed_pts) >= 5:
            break

    for _, spr, px_x, px_y in sorted(right_props, key=lambda it: it[0]):
        canvas.alpha_composite(spr, (px_x, px_y))

    draw_panel_box(canvas, mx0 + 3, my0 + 3, mx0 + 166, my0 + 15, (46, 32, 24, 232))
    draw_pixel_text(canvas, mx0 + 8, my0 + 6, "PADANG EMAS & TEPI AIR", (244, 232, 192, 255))
    ImageDraw.Draw(canvas).rectangle([mx0 - 1, my0 - 1, mx0 + mw, my0 + mh], outline=(46, 30, 22, 255))

    # 4. Strip Katalog 6 Spesimen di Bawah (y=198..266)
    specimens = [
        ("short", "PENDEK"),
        ("flower", "BUNGA"),
        ("mid", "SEDANG"),
        ("tall_green", "ILALANG"),
        ("tall_gold", "PADANG"),
        ("reed", "GELAGAH"),
    ]
    box_w = 76
    start_x = 6
    for i, (kd, lbl) in enumerate(specimens):
        bx0 = start_x + i * (box_w + 2)
        by0 = 198
        bx1 = bx0 + box_w
        by1 = 266
        draw_panel_box(canvas, bx0, by0, bx1, by1, (54, 38, 28, 255))
        turf = Image.new("RGBA", (box_w - 4, 48), (155, 199, 92, 255))
        tpx = turf.load()
        for ty in range(turf.size[1]):
            for tx in range(turf.size[0]):
                if kd == "reed" and ty > 30:
                    tpx[tx, ty] = (139, 199, 192, 255)
                elif (tx * 7 + ty * 13) % 11 == 0:
                    tpx[tx, ty] = (146, 190, 86, 255)
        canvas.paste(turf, (bx0 + 2, by0 + 2))

        sp, ry = build_specimen(style, kd, seed=7)
        canvas.alpha_composite(sp, (bx0 + box_w // 2 - sp.size[0] // 2, by0 + 44 - ry))
        draw_pixel_text(canvas, bx0 + box_w // 2, by0 + 55, lbl, (246, 232, 188, 255), align="center")

    # Pastikan 100% 0 piksel hitam murni (#000000)
    cpx = canvas.load()
    for y in range(H):
        for x in range(W):
            r, g, b, a = cpx[x, y]
            if a > 0 and r == 0 and g == 0 and b == 0:
                cpx[x, y] = (24, 20, 18, a)

    return canvas


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    configs = [
        ("A", "OPSI A - RUMPUN EMPUK GHIBLI", "KLASTER DAUN POHON", "grass_opsi_a.png"),
        ("B", "OPSI B - PITA ANGIN MELENGKUNG", "DINAMIS & BERARUS", "grass_opsi_b.png"),
        ("C", "OPSI C - HAMPARAN & BULIR LIAR", "ORGANIK BERTINGKAT", "grass_opsi_c.png"),
    ]
    panels_1x: list[Image.Image] = []
    for style, title, sub, fname in configs:
        im_1x = build_option_preview(style, title, sub)
        panels_1x.append(im_1x)
        im_3x = im_1x.resize((im_1x.size[0] * 3, im_1x.size[1] * 3), Image.Resampling.NEAREST)
        out_path = os.path.join(OUT_DIR, fname)
        im_3x.save(out_path)
        print("Saved:", out_path, im_3x.size)

    comp_w = 480
    comp_h = 270 * 3 + 8
    comp = Image.new("RGBA", (comp_w, comp_h), (34, 24, 18, 255))
    for idx, im_1x in enumerate(panels_1x):
        comp.paste(im_1x, (0, idx * 274))
    comp_2x = comp.resize((comp_w * 2, comp_h * 2), Image.Resampling.NEAREST)
    comp_path = os.path.join(OUT_DIR, "grass_comparison_sheet.png")
    comp_2x.save(comp_path)
    print("Saved:", comp_path, comp_2x.size)


if __name__ == "__main__":
    main()

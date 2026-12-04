#!/usr/bin/env python3
"""Generator deterministik 2D Flat Pixel-Art untuk Peti Mimic Gua Batu (`godot/assets/art/monsters/esh_mimic.png`).

Menyelaraskan palet & bentuk peti dengan `godot/assets/art/interior/int_chest.png` (kayu madu hangat,
pita besi baja dingin, pelat kunci emas, garis tepi tinta berwarna `#241722` — 0 piksel hitam pekat `#000000`).

Dimensi keluaran:
- `192 x 264` px (4 kolom x 6 baris, sel `48 x 44` px, piksel 1:1 native).
- Baris 0: `idle` (napas & mata mengintip dari celah)
- Baris 1: `move` (lompatan squash & stretch ganas tanpa roda)
- Baris 2: `wind` (angkat tutup tinggi + gulungan lidah & taring telegraf)
- Baris 3: `atk`  (cambukan lidah bergerigi/bercabang ke kanan + banting gigit)
- Baris 4: `hurt` (hempasan mundur kaget)
- Baris 5: `alert` (kejutan bangun dari samaran peti asli)

Pemakaian:
    python3 tools/rig/build_mimic_sheet.py [--preview <out.png>]
"""
from __future__ import annotations

import math
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parents[2]
OUT_PATH = ROOT / "godot" / "assets" / "art" / "monsters" / "esh_mimic.png"
CHEST_CLOSED = ROOT / "godot" / "assets" / "art" / "interior" / "int_chest.png"
CHEST_OPEN = ROOT / "godot" / "assets" / "art" / "interior" / "int_chest_open.png"

CELL_W = 48
CELL_H = 44
COLS = 4
ROWS = 6


def _hex(s: str) -> tuple[int, int, int, int]:
    return (int(s[1:3], 16), int(s[3:5], 16), int(s[5:7], 16), 255)


# Palet 2D Flat selaras int_chest.png & ART_BIBLE.md (0 piksel #000000!)
C_INK = _hex("#241722")
C_W0  = _hex("#4f2c1f")  # celah papan / bayangan terdalam kayu
C_W1  = _hex("#754128")  # bayangan kayu hangat
C_W2  = _hex("#9c5c36")  # kayu tengah
C_W3  = _hex("#c27e46")  # kayu madu terang
C_W4  = _hex("#df9e5e")  # sorotan pinggir atas-kiri kayu

C_S0  = _hex("#3b3446")  # besi baja gelap
C_S1  = _hex("#5e596e")  # besi baja bayangan
C_S2  = _hex("#8b879c")  # besi baja tengah
C_S3  = _hex("#bebccf")  # besi baja terang
C_S4  = _hex("#e3e2ec")  # kilau besi kiri-atas

C_G0  = _hex("#69401e")  # perunggu/emas gelap
C_G1  = _hex("#b57f30")  # emas tengah
C_G2  = _hex("#e3b54e")  # emas terang
C_G3  = _hex("#fce38a")  # kilau kunci emas

C_M0  = _hex("#2e0e1d")  # rongga tenggorokan gelap
C_M1  = _hex("#5e172c")  # gusi marun gelap
C_M2  = _hex("#91243b")  # bibir/gusi merah tua

C_T0  = _hex("#9c8e82")  # pangkal taring
C_T1  = _hex("#e0d5be")  # gading taring
C_T2  = _hex("#faf5e6")  # ujung tajam taring

C_E0  = _hex("#b84a1e")  # pendar oranye mata
C_E1  = _hex("#f59b2a")  # mata amber
C_E2  = _hex("#ffe87a")  # inti kilau mata

C_L0  = _hex("#6e1934")  # sisi bawah lidah
C_L1  = _hex("#b02e4d")  # lidah merah tua
C_L2  = _hex("#db516d")  # lidah atas basah
C_L3  = _hex("#f7a6b6")  # kilau basah lidah


def _px(buf: np.ndarray, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < buf.shape[1] and 0 <= y < buf.shape[0]:
        buf[y, x] = col


def _fill_poly(buf: np.ndarray, pts: list[tuple[float, float]], col: tuple[int, int, int, int]) -> None:
    im = Image.new("L", (buf.shape[1], buf.shape[0]), 0)
    ImageDraw.Draw(im).polygon([(int(round(px)), int(round(py))) for px, py in pts], fill=255)
    mask = np.array(im) > 0
    buf[mask] = col


def _rot(px: float, py: float, ox: float, oy: float, deg: float) -> tuple[float, float]:
    rad = math.radians(deg)
    ca, sa = math.cos(rad), math.sin(rad)
    dx, dy = px - ox, py - oy
    return (ox + dx * ca - dy * sa, oy + dx * sa + dy * ca)


def _add_outline(buf: np.ndarray, col: tuple[int, int, int, int] = C_INK) -> np.ndarray:
    """Tambahkan garis tepi 1-px 4-arah berwarna tinta gelap di sekeliling piksel solid."""
    out = buf.copy()
    a = buf[..., 3] > 0
    h, w = a.shape
    nbr = np.zeros_like(a)
    nbr[1:, :] |= a[:-1, :]
    nbr[:-1, :] |= a[1:, :]
    nbr[:, 1:] |= a[:, :-1]
    nbr[:, :-1] |= a[:, 1:]
    ring = nbr & (~a)
    out[ring] = col
    return out


def _draw_mimic_frame(
    *,
    dx: int = 0,
    dy: int = 0,
    squash_x: int = 0,
    squash_y: int = 0,
    lid_angle: float = 0.0,     # derajat rotasi berlawanan arah jarum jam (ke atas-belakang kiri)
    lid_gap: int = 0,           # celah vertikal ekstra untuk pose napas/menganga
    eyes_mode: str = "peek",    # "hidden" | "peek" | "wide" | "squint" | "blink"
    fangs_level: int = 1,       # 0 = tersembunyi, 1 = ujung mengintip, 2 = penuh tajam, 3 = kilau gigit
    tongue_mode: str = "none",  # "none" | "curl" | "lash1" | "lash2" | "retract"
    claws_out: bool = False,
    body_tilt: float = 0.0,
) -> Image.Image:
    """Gambar 1 sel 48x44 Peti Mimic 2D flat."""
    buf = np.zeros((CELL_H, CELL_W, 4), dtype=np.uint8)

    # Geometri dasar peti (setara int_chest.png 20..24 px, menapak di y = 41)
    foot_y = 41 + dy
    base_w = 22 + squash_x * 2
    base_h = 11 - squash_y
    cx = 19 + dx
    bx0 = cx - base_w // 2
    bx1 = bx0 + base_w - 1
    by1 = foot_y - 1
    by0 = by1 - base_h + 1

    # Sudut engsel tutup (belakang-kiri atas kotak dasar)
    hinge_x = float(bx0 + 1)
    hinge_y = float(by0 - lid_gap)

    # 1. RONGGA MULUT & TENGGOROKAN (cekung dalam — bukan dinding segitiga rata!)
    open_amt = lid_gap + int(round(lid_angle * 0.24))
    if open_amt >= 1:
        # Titik pojok mulut sedikit menjorok ke dalam agar terlihat kedalaman rahang & taring menonjol di depan
        lid_mid_x, lid_mid_y = _rot(float(bx1 - 3), float(by0 - lid_gap), hinge_x, hinge_y, -lid_angle)
        lid_deep_x, lid_deep_y = _rot(float(bx0 + 4), float(by0 - lid_gap), hinge_x, hinge_y, -lid_angle)
        mouth_pts = [
            (bx0 + 1, by0 + 1),
            (hinge_x + 1, hinge_y),
            (lid_deep_x, lid_deep_y + 1),
            (lid_mid_x, lid_mid_y + 2),
            (bx1 - 2, by0 + 1),
        ]
        _fill_poly(buf, mouth_pts, C_M0)
        # Lapisan gusi marun lebih rendah & cekung di bagian bawah rongga (atas tetap bayangan gelap tenggorokan!)
        if open_amt >= 3:
            gum_top_x, gum_top_y = _rot(float(bx1 - 5), float(by0 - lid_gap), hinge_x, hinge_y, -lid_angle * 0.62)
            inner_pts = [
                (bx0 + 2, by0 + 1),
                (hinge_x + 2, hinge_y + 2),
                (gum_top_x, gum_top_y + 2),
                (bx1 - 2, by0 + 1),
            ]
            _fill_poly(buf, inner_pts, C_M1)
        # Bibir gusi bawah sepanjang tepi atas kotak dasar
        for x in range(bx0 + 2, bx1 - 1):
            _px(buf, x, by0, C_M2)
            if open_amt >= 5:
                _px(buf, x, by0 - 1, C_M1)

    # 2. (Mata digambar setelah taring bawah & lidah gulung agar selalu menyala bersih di rongga gelap!)

    # 3. KOTAK DASAR PETI (kayu madu hangat + 2 pita besi baja dingin + kunci emas!)
    band_l = bx0 + 3
    band_r = bx1 - 3
    for y in range(by0 + 1, by1 + 1):
        rel_y = y - (by0 + 1)
        for x in range(bx0, bx1 + 1):
            # Pita besi vertikal kiri & kanan (lebar 3 px) + tepi bawah besi
            is_band = (band_l - 1 <= x <= band_l + 1) or (band_r - 1 <= x <= band_r + 1)
            is_bot_trim = (y == by1)
            if is_band:
                if x in (band_l - 1, band_r - 1):
                    col = C_S3 if rel_y < base_h // 2 else C_S2
                elif x in (band_l, band_r):
                    col = C_S2 if rel_y < base_h - 3 else C_S1
                else:
                    col = C_S1 if rel_y < base_h - 2 else C_S0
                if rel_y in (2, base_h - 3) and x in (band_l, band_r):
                    col = C_S4  # paku keling besi mengilap
            elif is_bot_trim:
                col = C_S1 if x < cx else C_S0
            else:
                # Papan kayu horizontal dengan garis sambungan papan di tengah
                if rel_y == 0:
                    col = C_W0  # bayangan bibir bawah tutup
                elif rel_y == base_h // 2:
                    col = C_W0  # celah papan kayu
                elif rel_y < base_h // 2:
                    col = C_W3 if x < cx + 2 else C_W2
                else:
                    col = C_W2 if x < cx else C_W1
                if x == bx0 or x == bx1:
                    col = C_W0
            _px(buf, x, y, col)

    # Kaki sudut peti kayu/besi (kokoh seperti peti, cakar mencuat kecil saat melompat — TANPA roda bundar!)
    if claws_out:
        for sx in (bx0 + 1, bx0 + 2, bx1 - 2, bx1 - 1):
            _px(buf, sx, by1 + 1, C_S1)
            _px(buf, sx, by1 + 2, C_S0)
        _px(buf, bx0 + 1, by1 + 2, C_T1)
        _px(buf, bx1 - 1, by1 + 2, C_T1)
    else:
        for sx in (bx0 + 1, bx0 + 2, bx0 + 3, bx1 - 3, bx1 - 2, bx1 - 1):
            _px(buf, sx, by1 + 1, C_W0 if sx in (bx0 + 1, bx1 - 1) else C_S0)

    # Pelat kunci emas & baja di tengah depan kotak dasar (persis int_chest.png!)
    lx = cx
    ly = by0 + 2
    for yy in range(ly, min(by1, ly + 4)):
        for xx in range(lx - 2, lx + 3):
            if yy == ly:
                _px(buf, xx, yy, C_G2 if xx <= lx else C_G1)
            elif yy == ly + 3:
                _px(buf, xx, yy, C_G0)
            else:
                _px(buf, xx, yy, C_G2 if xx == lx - 1 else (C_G1 if xx < lx + 2 else C_G0))
    _px(buf, lx, ly + 1, C_G3)
    _px(buf, lx, ly + 2, C_INK)  # lubang kunci gelap

    # 4. TARING BAWAH sepanjang bibir atas kotak dasar
    if fangs_level >= 1 and open_amt >= 2:
        fang_xs = [bx0 + 3, bx0 + 6, cx - 1, cx + 2, bx1 - 5, bx1 - 2]
        for idx_f, fx in enumerate(fang_xs):
            tall = 2 if (fangs_level >= 2 and idx_f % 2 == 0) else 1
            _px(buf, fx, by0, C_T1)
            if tall >= 2:
                _px(buf, fx, by0 - 1, C_T2)
                if fx + 1 < bx1:
                    _px(buf, fx + 1, by0, C_T0)
            else:
                _px(buf, fx, by0 - 1, C_T1 if fangs_level >= 2 else C_T0)

    # 5. LIDAH BERGERIGI / BERCABANG (organik melengkung + pangkal kokoh, BUKAN silinder datar!)
    if tongue_mode == "curl":
        # Lidah tebal menggulung tegang di dalam mulut dengan kontras bayangan gelap & kilau basah terang!
        curl_pts = [
            (cx - 3, by0 - 1), (cx - 1, by0 - 3), (cx + 1, by0 - 4),
            (cx + 4, by0 - 4), (cx + 6, by0 - 2), (cx + 5, by0 - 1),
            (cx + 2, by0 - 1), (cx, by0 - 1),
        ]
        for px_t, py_t in curl_pts:
            _px(buf, px_t, py_t + 1, C_M0)
            _px(buf, px_t, py_t, C_L1)
            _px(buf, px_t, py_t - 1, C_L2)
        for hx, hy in ((cx, by0 - 4), (cx + 2, by0 - 5), (cx + 4, by0 - 4)):
            _px(buf, hx, hy, C_L3)
        _px(buf, cx + 6, by0 - 1, C_L0)
    elif tongue_mode in ("lash1", "lash2", "retract"):
        # Kurva lidah cambuk lentur (pangkal tebal 3 px -> tengah 2 px -> ujung bercabang tajam 1 px!)
        reach = 18 if tongue_mode == "lash1" else (20 if tongue_mode == "lash2" else 10)
        x_start = cx - 2
        y_base = float(by0 - 1)
        for step in range(reach + 1):
            t = step / max(1, reach)
            tx = int(round(x_start + step))
            if tongue_mode == "lash1":
                ty = int(round(y_base - math.sin(t * math.pi * 1.12) * 4.2 + t * 1.0))
            elif tongue_mode == "lash2":
                ty = int(round(y_base - math.sin(t * math.pi * 1.30) * 2.5 + t * 3.0))
            else:
                ty = int(round(y_base - math.sin(t * math.pi) * 2.0))
            if t < 0.35:
                _px(buf, tx, ty + 2, C_INK)
                _px(buf, tx, ty + 1, C_L0)
                _px(buf, tx, ty, C_L1)
                _px(buf, tx, ty - 1, C_L2)
                if step % 3 == 1:
                    _px(buf, tx, ty - 1, C_L3)
            elif t < 0.72:
                _px(buf, tx, ty + 1, C_L0)
                _px(buf, tx, ty, C_L1)
                _px(buf, tx, ty - 1, C_L2)
                if step % 4 == 1:
                    _px(buf, tx, ty - 1, C_L3)
                if step in (7, 12) and tongue_mode != "retract":
                    _px(buf, tx, ty - 2, C_L2)
            else:
                _px(buf, tx, ty, C_L2 if step % 2 == 0 else C_L1)
                _px(buf, tx, ty + 1, C_L0)
        # Ujung lidah bercabang tajam (forked whip tip!)
        if tongue_mode in ("lash1", "lash2"):
            end_x = min(CELL_W - 5, x_start + reach)
            end_y = int(round(y_base + (0.6 if tongue_mode == "lash1" else 2.5)))
            _px(buf, end_x + 1, end_y - 1, C_L2)
            _px(buf, end_x + 2, end_y - 2, C_L3)
            _px(buf, end_x + 1, end_y + 1, C_L1)
            _px(buf, end_x + 2, end_y + 2, C_L0)

    # 5B. MATA AMBER MENYALA DI RONGGA GELAP ATAS (setelah taring bawah & lidah agar selalu terbaca jelas!)
    if eyes_mode != "hidden" and open_amt >= 2:
        eye_y = by0 - max(2, min(6, open_amt // 2 + 1))
        ex_l = cx - 4
        ex_r = cx + 2
        if lid_angle > 24.0:
            eye_y = by0 - min(7, int(round(open_amt * 0.56)) + 1)
            ex_l = cx - 5
            ex_r = cx + 1
        if eyes_mode == "peek":
            for ex in (ex_l, ex_r):
                _px(buf, ex - 1, eye_y, C_E0)
                _px(buf, ex, eye_y, C_E2)
                _px(buf, ex + 1, eye_y, C_E1)
        elif eyes_mode == "blink":
            _px(buf, ex_l - 1, eye_y, C_E0)
            _px(buf, ex_l, eye_y, C_E2)
            _px(buf, ex_l + 1, eye_y, C_E1)
            _px(buf, ex_r, eye_y, C_E0)
        elif eyes_mode == "wide":
            for ex in (ex_l, ex_r):
                _px(buf, ex - 1, eye_y, C_E0)
                _px(buf, ex, eye_y, C_E2)
                _px(buf, ex + 1, eye_y, C_E1)
                _px(buf, ex, eye_y - 1, C_E1)
                _px(buf, ex, eye_y + 1, C_E0)
        elif eyes_mode == "squint":
            for ex in (ex_l, ex_r):
                _px(buf, ex - 1, eye_y, C_E1)
                _px(buf, ex, eye_y, C_E2)
                _px(buf, ex + 1, eye_y, C_E0)

    # 6. TUTUP PETI MELENGKUNG (berengsel di hinge_x, hinge_y, diputar -lid_angle derajat!)
    lid_w = base_w + 2
    lid_h = 8
    lx0_loc = float(bx0 - 1)
    lx1_loc = lx0_loc + lid_w - 1
    ly1_loc = hinge_y
    ly0_loc = ly1_loc - lid_h + 1

    # Gambar tutup piksel-per-piksel dengan pemetaan rotasi invers agar 100% padat tanpa lubang!
    rad = math.radians(-lid_angle)
    ca, sa = math.cos(rad), math.sin(rad)
    # Bounding box layar untuk tutup
    corners = [
        _rot(lx0_loc - 1, ly0_loc - 1, hinge_x, hinge_y, -lid_angle),
        _rot(lx1_loc + 1, ly0_loc - 1, hinge_x, hinge_y, -lid_angle),
        _rot(lx1_loc + 1, ly1_loc + 3, hinge_x, hinge_y, -lid_angle),
        _rot(lx0_loc - 1, ly1_loc + 3, hinge_x, hinge_y, -lid_angle),
    ]
    min_sx = max(1, int(math.floor(min(p[0] for p in corners))))
    max_sx = min(CELL_W - 2, int(math.ceil(max(p[0] for p in corners))))
    min_sy = max(1, int(math.floor(min(p[1] for p in corners))))
    max_sy = min(CELL_H - 2, int(math.ceil(max(p[1] for p in corners))))

    for sy in range(min_sy, max_sy + 1):
        for sx in range(min_sx, max_sx + 1):
            # Invers rotasi ke koordinat lokal tutup
            rx = sx - hinge_x
            ry = sy - hinge_y
            ux = hinge_x + rx * ca + ry * sa
            uy = hinge_y - rx * sa + ry * ca

            # Bentuk lengkung atas tutup (sudut atas kiri & kanan membulat 1-2 px seperti int_chest.png!)
            if ux < lx0_loc or ux > lx1_loc or uy < ly0_loc or uy > ly1_loc:
                continue
            rel_x = ux - lx0_loc
            rel_y = uy - ly0_loc
            if rel_y < 1.2 and (rel_x < 1.5 or rel_x > lid_w - 2.5):
                continue

            is_band = (abs(ux - band_l) <= 1.35) or (abs(ux - band_r) <= 1.35)
            is_clasp = (abs(ux - cx) <= 1.8) and (rel_y >= lid_h - 3.2)
            if is_clasp:
                col = C_S3 if rel_y < lid_h - 1.6 else C_S1
                if abs(ux - cx) <= 0.7 and rel_y >= lid_h - 2.2:
                    col = C_G2  # kancing emas tengah tutup
            elif is_band:
                if rel_y < 2.2:
                    col = C_S4 if ux < cx else C_S3
                elif rel_y < 5.2:
                    col = C_S3 if ux < cx else C_S2
                else:
                    col = C_S2 if ux < cx else C_S1
            else:
                # Kayu kubah tutup: terang di lengkung atas, sedikit teduh di bibir bawah
                if rel_y < 1.8:
                    col = C_W4 if ux < cx + 2 else C_W3
                elif rel_y < 4.4:
                    col = C_W3 if ux < cx + 1 else C_W2
                elif rel_y < 6.4:
                    col = C_W2 if ux < cx + 1 else C_W1
                else:
                    col = C_W1 if ux < cx else C_W0
                # Garis sambungan papan tutup halus
                if 3.2 <= rel_y <= 3.9 and int(round(ux)) % 2 == 0:
                    col = C_W1
            _px(buf, sx, sy, col)

    # 7. TARING ATAS tertanam rapat di bibir bawah tutup (0 piksel taring melayang di semua sudut!)
    if fangs_level >= 1 and open_amt >= 2:
        top_fang_xs = [bx0 + 4, bx0 + 7, cx, cx + 3, bx1 - 4, bx1 - 2]
        for idx_f, fx_loc in enumerate(top_fang_xs):
            flen = 2.4 if (fangs_level >= 2 and idx_f % 2 == 1) else 1.6
            for s_t in (0.0, 0.55, 1.1, 1.65, flen):
                if s_t > flen + 0.05:
                    continue
                pt = _rot(float(fx_loc), ly1_loc - 0.3 + s_t, hinge_x, hinge_y, -lid_angle)
                col_t = C_T0 if s_t < 0.5 else (C_T1 if s_t < flen - 0.4 else C_T2)
                _px(buf, int(round(pt[0])), int(round(pt[1])), col_t)
        if fangs_level >= 3:
            # Kilau gigitan tajam di tengah pertemuan taring!
            gx, gy = cx + 5, by0 - 1
            for ox, oy in ((0, 0), (-1, 0), (1, 0), (0, -1), (0, 1)):
                _px(buf, gx + ox, gy + oy, C_T2)

    # 8. GARIS TEPI TINTA BERWARNA 1-PX (`#241722` — 0 piksel hitam pekat `#000000`!)
    outlined = _add_outline(buf, C_INK)
    return Image.fromarray(outlined, mode="RGBA")


def build_sheet() -> Image.Image:
    sheet = Image.new("RGBA", (CELL_W * COLS, CELL_H * ROWS), (0, 0, 0, 0))
    specs: list[list[dict]] = [
        # Baris 0: idle (napas halus + 2 mata amber menyala jelas di celah & ujung taring!)
        [
            {"lid_gap": 3, "lid_angle": 5.0,  "eyes_mode": "peek",  "fangs_level": 1},
            {"lid_gap": 4, "lid_angle": 8.0,  "eyes_mode": "wide",  "fangs_level": 1},
            {"lid_gap": 3, "lid_angle": 5.0,  "eyes_mode": "blink", "fangs_level": 1},
            {"lid_gap": 3, "lid_angle": 3.0,  "eyes_mode": "peek",  "fangs_level": 1, "squash_x": 1, "squash_y": 1},
        ],
        # Baris 1: move (lompatan squash & stretch ganas — tanpa roda!)
        [
            {"dy": 0,  "squash_x": 1, "squash_y": 2, "lid_gap": 2, "lid_angle": 5.0,  "eyes_mode": "peek", "fangs_level": 1},
            {"dx": 1,  "dy": -5, "squash_x": -1, "squash_y": -1, "lid_gap": 2, "lid_angle": 26.0, "eyes_mode": "wide", "fangs_level": 2, "claws_out": True},
            {"dx": 2,  "dy": -7, "squash_x": -1, "squash_y": -1, "lid_gap": 2, "lid_angle": 36.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "curl", "claws_out": True},
            {"dx": 0,  "dy": 1,  "squash_x": 2,  "squash_y": 2,  "lid_gap": 2, "lid_angle": 4.0,  "eyes_mode": "squint", "fangs_level": 1},
        ],
        # Baris 2: wind (ancang-ancang angkat tutup tinggi + gulungan lidah & mata menyala!)
        [
            {"dx": -1, "squash_x": 1, "squash_y": 1, "lid_gap": 2, "lid_angle": 24.0, "eyes_mode": "wide", "fangs_level": 2},
            {"dx": -2, "squash_x": 1, "squash_y": 1, "lid_gap": 2, "lid_angle": 38.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "curl"},
            {"dx": -2, "squash_x": 1, "squash_y": 2, "lid_gap": 2, "lid_angle": 48.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "curl"},
            {"dx": -2, "squash_x": 1, "squash_y": 2, "lid_gap": 3, "lid_angle": 54.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "curl", "claws_out": True},
        ],
        # Baris 3: atk (cambukan lidah bercabang ke kanan + banting gigit keras!)
        [
            {"dx": 3, "dy": -2, "lid_gap": 2, "lid_angle": 48.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "lash1", "claws_out": True},
            {"dx": 4, "dy": -1, "lid_gap": 2, "lid_angle": 36.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "lash2"},
            {"dx": 2, "dy": 0,  "squash_x": 1, "squash_y": 1, "lid_gap": 2, "lid_angle": 10.0, "eyes_mode": "squint", "fangs_level": 3, "tongue_mode": "retract"},
            {"dx": 0, "dy": 0,  "lid_gap": 3, "lid_angle": 16.0, "eyes_mode": "peek", "fangs_level": 2},
        ],
        # Baris 4: hurt (hempasan mundur kaget)
        [
            {"dx": -2, "dy": -2, "lid_gap": 2, "lid_angle": 44.0, "eyes_mode": "squint", "fangs_level": 2},
            {"dx": -1, "dy": -1, "lid_gap": 2, "lid_angle": 28.0, "eyes_mode": "squint", "fangs_level": 2},
            {"dx": -1, "dy": 0,  "lid_gap": 2, "lid_angle": 16.0, "eyes_mode": "peek",   "fangs_level": 1},
            {"dx": 0,  "dy": 0,  "lid_gap": 3, "lid_angle": 8.0,  "eyes_mode": "peek",   "fangs_level": 1},
        ],
        # Baris 5: alert (bangun melompat dari samaran peti asli!)
        [
            {"dy": 0,  "lid_gap": 0, "lid_angle": 0.0,  "eyes_mode": "hidden", "fangs_level": 0},
            {"dy": 1,  "squash_x": 2, "squash_y": 2, "lid_gap": 3, "lid_angle": 14.0, "eyes_mode": "wide", "fangs_level": 1},
            {"dy": -6, "squash_x": -1, "squash_y": -1, "lid_gap": 2, "lid_angle": 52.0, "eyes_mode": "wide", "fangs_level": 2, "tongue_mode": "curl", "claws_out": True},
            {"dy": 0,  "squash_x": 1, "squash_y": 1, "lid_gap": 2, "lid_angle": 34.0, "eyes_mode": "wide", "fangs_level": 2},
        ],
    ]
    for r, row_specs in enumerate(specs):
        for c, kw in enumerate(row_specs):
            frame = _draw_mimic_frame(**kw)
            arr = np.array(frame)
            solid = arr[..., 3] > 0
            assert solid.any(), f"Cell ({r},{c}) kosong!"
            pure_black = solid & (arr[..., 0] == 0) & (arr[..., 1] == 0) & (arr[..., 2] == 0)
            assert not pure_black.any(), f"Cell ({r},{c}) mengandung piksel hitam pekat #000000!"
            # Pastikan tidak menempel/terpotong di tepi atas atau kanan sel
            ys, xs = np.nonzero(solid)
            assert ys.min() >= 1 and xs.max() <= CELL_W - 2, (
                f"Cell ({r},{c}) menyentuh tepi sel: y=[{ys.min()}..{ys.max()}], x=[{xs.min()}..{xs.max()}]"
            )
            sheet.paste(frame, (c * CELL_W, r * CELL_H))
    return sheet


def render_preview(sheet: Image.Image, out_path: Path) -> None:
    """Buat Panel 2 (3x nearest): Grid 6x4 esh_mimic.png berdampingan dengan int_chest.png & int_chest_open.png."""
    ref_w = 88
    pad_top = 18
    canvas = Image.new("RGBA", (sheet.width + ref_w, sheet.height + pad_top), (38, 42, 54, 255))
    draw = ImageDraw.Draw(canvas)
    row_names = ["idle", "move", "wind", "atk", "hurt", "alert"]
    draw.text((4, 4), "esh_mimic.png (48x44 x 4x6)", fill=(244, 238, 214, 255))
    draw.text((sheet.width + 6, 4), "Ref int_chest", fill=(244, 238, 214, 255))

    # Garis kisi lembut + garis lantai tiap baris
    for r in range(ROWS):
        y0 = pad_top + r * CELL_H
        draw.line([(0, y0), (sheet.width, y0)], fill=(26, 28, 36, 255))
        draw.line([(0, y0 + 41), (sheet.width, y0 + 41)], fill=(78, 92, 82, 255))
        draw.text((sheet.width + 4, y0 + 16), f"R{r}:{row_names[r]}", fill=(186, 194, 210, 255))
    for c in range(COLS + 1):
        draw.line([(c * CELL_W, pad_top), (c * CELL_W, pad_top + sheet.height)], fill=(26, 28, 36, 255))

    canvas.paste(sheet, (0, pad_top), sheet)

    # Tempel peti referensi int_chest.png & int_chest_open.png tepat di sebelah kanan baris 0 & 2
    if CHEST_CLOSED.exists():
        ch0 = Image.open(CHEST_CLOSED).convert("RGBA")
        canvas.paste(ch0, (sheet.width + 58, pad_top + 41 - ch0.height), ch0)
    if CHEST_OPEN.exists():
        ch1 = Image.open(CHEST_OPEN).convert("RGBA")
        canvas.paste(ch1, (sheet.width + 58, pad_top + CELL_H * 2 + 41 - ch1.height), ch1)

    out_path.parent.mkdir(parents=True, exist_ok=True)
    canvas.resize((canvas.width * 3, canvas.height * 3), Image.Resampling.NEAREST).save(out_path)
    print(f"SAVED PREVIEW {out_path} ({canvas.width * 3}x{canvas.height * 3})")


def main() -> None:
    sheet = build_sheet()
    OUT_PATH.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(OUT_PATH, format="PNG", optimize=True, compress_level=9)
    print(f"SAVED {OUT_PATH} ({sheet.width}x{sheet.height}, 0 #000000, 24 cells verified)")
    if "--preview" in sys.argv:
        p = Path(sys.argv[sys.argv.index("--preview") + 1])
        render_preview(sheet, p)


if __name__ == "__main__":
    main()

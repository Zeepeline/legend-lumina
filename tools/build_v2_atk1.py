"""Penerapan animasi tebasan pedang arah bawah (atk1_down) 6-frame ala Slynyrd (Pixelblog 56).
Fase:
- F0: Anticipation (Kokang): tubuh berputar ke kanan-belakang, bahu naik, lengan angkat pedang ke atas-kanan.
- F1: Deep Anticipation (Puncak Tarikan): tubuh menarik beban maksimal, pedang di titik tertinggi siap terhempas.
- F2: Strike / Smear (Hentakan Cepat): tubuh turun (squash +3px), lunge ke depan, angular smear menyapu diagonal.
- F3: Follow-through (Lanjutan Ayunan): tubuh menahan momentum di titik rendah (+2px), tangan di kiri-bawah.
- F4: Rebound / Decelerate: pedang melambat, badan mulai menyerap gaya kejut (kuda-kuda stabil).
- F5: Recovery: tubuh kembali terangkat naik menuju posisi siap (idle).
"""
import os
import numpy as np
from PIL import Image

SCRATCH = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/scratch/v2_layers"
FROM_ASE = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/scratch/from_ase"
LOCO_PNG = "godot/assets/art/hero/hero_mc2_v2.png"
CW, CH = 64, 56
ROWS = 7  # 0..2 idle, 3..5 walk, 6 atk1_down (6 frames)
COLS = 6


def shift_part(src: np.ndarray, x0: int, y0: int, x1: int, y1: int, dx: int, dy: int) -> np.ndarray:
    out = np.zeros_like(src)
    for y in range(max(0, y0), min(CH, y1)):
        ny = y + dy
        if not (0 <= ny < CH):
            continue
        for x in range(max(0, x0), min(CW, x1)):
            nx = x + dx
            if 0 <= nx < CW and src[y, x, 3] > 0:
                out[ny, nx] = src[y, x]
    return out


def merge(dst: np.ndarray, src: np.ndarray) -> np.ndarray:
    out = dst.copy()
    m = src[..., 3] > 0
    out[m] = src[m]
    return out


def build_athletic_body(
    base: np.ndarray,
    head_dx: int, head_dy: int,
    torso_dx: int, torso_dy: int,
    l_leg_dx: int, l_leg_dy: int,
    r_leg_dx: int, r_leg_dy: int,
    hide_l_arm: bool = False,
    hide_r_arm: bool = False,
) -> np.ndarray:
    """Rakit pose tubuh dinamis dari kepala, badan, dan 2 kaki secara terpisah agar kuda-kuda & lunge terasa nyata."""
    out = np.zeros_like(base)
    # 1) Kaki kiri & kanan membuka kuda-kuda (y = 45..55)
    out = merge(out, shift_part(base, 0, 45, 32, CH, l_leg_dx, l_leg_dy))
    out = merge(out, shift_part(base, 32, 45, CW, CH, r_leg_dx, r_leg_dy))
    # 2) Badan & rok (y = 26..46) — opsional sembunyikan lengan luar agar diganti lengan mengayun
    tx0 = 24 if hide_l_arm else 0
    tx1 = 40 if hide_r_arm else CW
    out = merge(out, shift_part(base, tx0, 26, tx1, 46, torso_dx, torso_dy))
    # Tutup tepi torso jika lengan disembunyikan
    if hide_l_arm:
        for y in range(28 + torso_dy, 42 + torso_dy):
            x = 24 + torso_dx
            if 0 <= y < CH and 0 <= x < CW and out[y, x, 3] > 0:
                out[y, max(0, x - 1)] = (28, 18, 22, 255)
    if hide_r_arm:
        for y in range(28 + torso_dy, 42 + torso_dy):
            x = 39 + torso_dx
            if 0 <= y < CH and 0 <= x < CW and out[y, x, 3] > 0:
                out[y, min(CW - 1, x + 1)] = (28, 18, 22, 255)
    # 3) Kepala & syal (y = 0..29)
    out = merge(out, shift_part(base, 0, 0, CW, 29, head_dx, head_dy))
    return out


def draw_swing_arm(canvas: np.ndarray, x0: int, y0: int, x1: int, y1: int) -> None:
    """Gambar lengan tegas (lengan merah + manset krem + sarung tangan) dari bahu (x0,y0) ke tangan (x1,y1)."""
    sleeve = (178, 48, 38, 255)
    cuff = (228, 206, 170, 255)
    glove = (114, 42, 36, 255)
    outline = (28, 18, 22, 255)
    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    pts = [(int(round(x0 + (x1 - x0) * (i / steps))), int(round(y0 + (y1 - y0) * (i / steps)))) for i in range(steps + 1)]
    for px, py in pts:
        for oy in range(-1, 4):
            for ox in range(-1, 4):
                nx, ny = px + ox, py + oy
                if 0 <= nx < CW and 0 <= ny < CH and canvas[ny, nx, 3] == 0:
                    canvas[ny, nx] = outline
    for idx, (px, py) in enumerate(pts):
        if idx >= steps - 1:
            col = glove
        elif idx == steps - 2:
            col = cuff
        else:
            col = sleeve
        for oy in range(3):
            for ox in range(3):
                nx, ny = px + ox, py + oy
                if 0 <= nx < CW and 0 <= ny < CH:
                    canvas[ny, nx] = col


def extract_master_sword(wp_sheet: np.ndarray) -> Image.Image:
    f0 = wp_sheet[:, 18 * CW:19 * CW]
    sz, piv = 49, 24
    pad = np.zeros((sz, sz, 4), dtype=np.uint8)
    for y in range(CH):
        for x in range(CW):
            if f0[y, x, 3] > 0:
                nx = piv + (x - 25)
                ny = piv + (y - 40)
                if 0 <= nx < sz and 0 <= ny < sz:
                    pad[ny, nx] = f0[y, x]
    return Image.fromarray(pad)


def place_rotated_sword(canvas: np.ndarray, master: Image.Image, target_deg: float, hx: int, hy: int) -> None:
    """Tempatkan pedang master hasil rotasi presisi pada posisi genggaman tangan (hx, hy)."""
    pil_ccw = -45.0 - target_deg
    norm = pil_ccw % 360.0
    if abs(norm) < 1.0:
        rot = master
    elif abs(norm - 90.0) < 1.0:
        rot = master.transpose(Image.Transpose.ROTATE_90)
    elif abs(norm - 180.0) < 1.0:
        rot = master.transpose(Image.Transpose.ROTATE_180)
    elif abs(norm - 270.0) < 1.0:
        rot = master.transpose(Image.Transpose.ROTATE_270)
    else:
        rot = master.rotate(pil_ccw, resample=Image.Resampling.NEAREST, expand=False)

    ra = np.array(rot)
    sz = ra.shape[0]
    piv = sz // 2
    for y in range(sz):
        dy = hy + (y - piv)
        if not (0 <= dy < CH):
            continue
        for x in range(sz):
            dx = hx + (x - piv)
            if 0 <= dx < CW and ra[y, x, 3] > 0:
                canvas[dy, dx] = ra[y, x]


def draw_angular_smear(canvas: np.ndarray, p0: tuple, p1: tuple, p2: tuple, p3: tuple) -> None:
    """Gambar busur tebasan smear bersudut tajam (angular geometry ala Slynyrd) putih inti + cyan terang."""
    w_col = (255, 255, 255, 255)
    hi_col = (210, 240, 255, 255)
    from PIL import ImageDraw
    im = Image.fromarray(canvas)
    draw = ImageDraw.Draw(im)
    draw.polygon([p0, p1, p2, p3], fill=hi_col)
    # Inti putih lebih ramping
    cx0 = (p0[0] + p3[0]) // 2
    cy0 = (p0[1] + p3[1]) // 2
    cx1 = (p1[0] + p2[0]) // 2
    cy1 = (p1[1] + p2[1]) // 2
    draw.line([(cx0, cy0), (cx1, cy1)], fill=w_col, width=2)
    canvas[:] = np.array(im)


def main() -> None:
    os.makedirs(SCRATCH, exist_ok=True)
    loco = np.array(Image.open(LOCO_PNG).convert("RGBA"))
    ase_wpn = np.array(Image.open(os.path.join(FROM_ASE, "Weapon.png")).convert("RGBA"))
    master_sword = extract_master_sword(ase_wpn)

    char_sheet = np.zeros((CH * ROWS, CW * COLS, 4), dtype=np.uint8)
    wpn_sheet = np.zeros((CH * ROWS, CW * COLS, 4), dtype=np.uint8)
    smear_sheet = np.zeros((CH * ROWS, CW * COLS, 4), dtype=np.uint8)

    # Salin 6 baris pertama locomotion (0..5)
    for r in range(6):
        for c in range(min(4, COLS)):
            char_sheet[r * CH:(r + 1) * CH, c * CW:(c + 1) * CW] = loco[r * CH:(r + 1) * CH, c * CW:(c + 1) * CW]

    d0 = loco[0:CH, 0:CW].copy()

    # --- BARIS 6: atk1_down (6 FRAME SLYNYRD STANDARD) ---
    # F0: Anticipation (Kokang) - Badan memutar ke kanan-belakang (+2x, -1y), bahu kanan naik, pedang diangkat ke kanan-atas (45°)
    # F1: Deep Anticipation (Puncak Tarik) - Badan menahan beban (+3x, -1y), lengan kanan tegak ke atas (70°)
    # F2: Strike / Smear (Hentakan Cepat) - Tubuh turun (squash +3y, lunge -1x), pedang terhempas ke bawah (-90° / 270°) disertai Angular Smear
    # F3: Follow-through - Tubuh menahan momentum tebasan (+2y, -2x), tangan di kiri-bawah (-135°)
    # F4: Rebound / Decelerate - Pedang melambat, badan menyerap gaya (-1x, +1y), tangan mulai kembali
    # F5: Recovery - Tubuh tegak kembali seimbang (0x, 0y), transisi mulus ke idle

    c_down = [
        # F0: Kokang (badan putar kanan-atas, kaki kuda-kuda)
        build_athletic_body(d0, head_dx=2, head_dy=-1, torso_dx=2, torso_dy=-1, l_leg_dx=-2, l_leg_dy=0, r_leg_dx=3, r_leg_dy=0, hide_l_arm=False, hide_r_arm=True),
        # F1: Puncak Tarik
        build_athletic_body(d0, head_dx=3, head_dy=-1, torso_dx=3, torso_dy=-1, l_leg_dx=-3, l_leg_dy=0, r_leg_dx=3, r_leg_dy=0, hide_l_arm=False, hide_r_arm=True),
        # F2: Strike / Lunge ke bawah (+3y, -1x)
        build_athletic_body(d0, head_dx=-1, head_dy=3, torso_dx=-1, torso_dy=3, l_leg_dx=-4, l_leg_dy=0, r_leg_dx=4, r_leg_dy=0, hide_l_arm=True, hide_r_arm=True),
        # F3: Follow-through (+2y, -2x)
        build_athletic_body(d0, head_dx=-2, head_dy=2, torso_dx=-2, torso_dy=2, l_leg_dx=-3, l_leg_dy=0, r_leg_dx=3, r_leg_dy=0, hide_l_arm=True, hide_r_arm=False),
        # F4: Rebound (+1y, -1x)
        build_athletic_body(d0, head_dx=-1, head_dy=1, torso_dx=-1, torso_dy=1, l_leg_dx=-2, l_leg_dy=0, r_leg_dx=2, r_leg_dy=0, hide_l_arm=False, hide_r_arm=False),
        # F5: Recovery (0x, 0y)
        build_athletic_body(d0, head_dx=0, head_dy=0, torso_dx=0, torso_dy=0, l_leg_dx=-1, l_leg_dy=0, r_leg_dx=1, r_leg_dy=0, hide_l_arm=False, hide_r_arm=False),
    ]

    # Gambar lengan mengayun dinamis
    draw_swing_arm(c_down[0], 38, 29, 44, 23)  # F0: lengan kanan angkat ke bahu kanan-atas
    draw_swing_arm(c_down[1], 39, 28, 45, 18)  # F1: lengan kanan angkat tinggi ke atas
    draw_swing_arm(c_down[2], 26, 32, 21, 41)  # F2: lengan kiri/kanan menyapu kuat ke depan-bawah
    draw_swing_arm(c_down[3], 24, 31, 18, 43)  # F3: lengan follow-through ke kiri-bawah

    # Pasang ke char_sheet Baris 6
    for f in range(6):
        char_sheet[6 * CH:7 * CH, f * CW:(f + 1) * CW] = c_down[f]

    # Pedang master rotasi presisi pada posisi tangan genggam
    sword_configs = [
        # F0: 45° (kanan-atas, terangkat) di (44, 23)
        (45.0, 44, 23),
        # F1: 75° (hampir tegak ke atas) di (45, 18)
        (75.0, 45, 18),
        # F2: -85° (terhempas tajam ke bawah) di (21, 41)
        (-85.0, 21, 41),
        # F3: -125° (ayunan follow-through ke kiri-bawah) di (18, 43)
        (-125.0, 18, 43),
        # F4: -70° (rebound mereda) di (22, 38)
        (-70.0, 22, 38),
        # F5: -25° (turun stabil siap kembali ke idle) di (24, 37)
        (-25.0, 24, 37),
    ]

    for f, (deg, hx, hy) in enumerate(sword_configs):
        w_cell = np.zeros((CH, CW, 4), dtype=np.uint8)
        place_rotated_sword(w_cell, master_sword, deg, hx, hy)
        wpn_sheet[6 * CH:7 * CH, f * CW:(f + 1) * CW] = w_cell

    # Angular Smear VFX pada F2 & F3 (geometri bersudut tegas ala Slynyrd)
    s2 = np.zeros((CH, CW, 4), dtype=np.uint8)
    draw_angular_smear(s2, p0=(42, 20), p1=(48, 24), p2=(14, 52), p3=(10, 44))
    smear_sheet[6 * CH:7 * CH, 2 * CW:3 * CW] = s2

    s3 = np.zeros((CH, CW, 4), dtype=np.uint8)
    draw_angular_smear(s3, p0=(30, 36), p1=(34, 40), p2=(12, 53), p3=(9, 47))
    smear_sheet[6 * CH:7 * CH, 3 * CW:4 * CW] = s3

    # Simpan layers PNG
    Image.fromarray(char_sheet).save(os.path.join(SCRATCH, "char.png"))
    Image.fromarray(wpn_sheet).save(os.path.join(SCRATCH, "weapon.png"))
    Image.fromarray(smear_sheet).save(os.path.join(SCRATCH, "smear.png"))
    print("Layer PNG 6-frame Slynyrd berhasil dibangun!")


if __name__ == "__main__":
    main()

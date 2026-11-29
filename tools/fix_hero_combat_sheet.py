"""Perbaiki sprite sheet combat tokoh utama (hero_mc2.png & hero_mc2_slave.png):
1. Membedakan kombo 3 hit (atk1 != atk2 != atk3) untuk arah down, up, side tanpa double-sword:
   - atk1: Tebasan depan (forehand slash)
   - atk2: Tebasan balik / mengayun ke atas (backhand / rising uppercut slash)
   - atk3: Serangan penutup berat (heavy cleave / Mach Lunge thrust)
2. Memperbaiki roll_up (baris 20) f1-f2 agar menampilkan belakang kepala (bukan wajah depan) saat guling ke atas.
3. Diterapkan identik ke hero_mc2.png dan hero_mc2_slave.png secara deterministik.
"""
import os
import numpy as np
from PIL import Image

SCRATCH = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/scratch"
TARGETS = [
    ("godot/assets/art/hero/hero_mc2_v2.png", os.path.join(SCRATCH, "hero_mc2.png")),
    ("godot/assets/art/hero/hero_mc2_slave_v2.png", os.path.join(SCRATCH, "hero_mc2_slave.png")),
]
CW, CH = 64, 56


def get_cell(arr: np.ndarray, row: int, col: int) -> np.ndarray:
    return arr[row * CH:(row + 1) * CH, col * CW:(col + 1) * CW].copy()


def set_cell(arr: np.ndarray, row: int, col: int, cell: np.ndarray) -> None:
    arr[row * CH:(row + 1) * CH, col * CW:(col + 1) * CW] = cell


def flip_cell_x(cell: np.ndarray, axis_x: float = 31.5) -> np.ndarray:
    h, w, _ = cell.shape
    out = np.zeros_like(cell)
    for x in range(w):
        sx = int(round(2.0 * axis_x - x))
        if 0 <= sx < w:
            out[:, x] = cell[:, sx]
    return out


def paste_over(dst: np.ndarray, src: np.ndarray, dx: int = 0, dy: int = 0) -> np.ndarray:
    out = dst.copy()
    h, w, _ = out.shape
    for y in range(h):
        sy = y - dy
        if not (0 <= sy < h):
            continue
        for x in range(w):
            sx = x - dx
            if not (0 <= sx < w):
                continue
            if src[sy, sx, 3] > 0:
                out[y, x] = src[sy, sx]
    return out


def erase_rect(cell: np.ndarray, x0: int, y0: int, x1: int, y1: int) -> np.ndarray:
    out = cell.copy()
    out[max(0, y0):min(CH, y1), max(0, x0):min(CW, x1), :] = 0
    return out


def clear_bright_smear(cell: np.ndarray) -> np.ndarray:
    out = cell.copy()
    rgb = out[..., :3].astype(int)
    a = out[..., 3] > 0
    bright = a & (rgb[..., 0] >= 185) & (rgb[..., 1] >= 185) & (rgb[..., 2] >= 185)
    yy, xx = np.mgrid[0:CH, 0:CW]
    tunic_mask = (xx >= 24) & (xx <= 39) & (yy >= 24) & (yy <= 46)
    out[bright & ~tunic_mask, 3] = 0
    return out


def draw_outline_px(out: np.ndarray, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if 0 <= x < CW and 0 <= y < CH:
        out[y, x] = col


def draw_sword_line(out: np.ndarray, x0: int, y0: int, x1: int, y1: int, thick: int = 2) -> None:
    blade_hi = (242, 248, 255, 255)
    blade_mid = (182, 198, 214, 255)
    hilt = (196, 140, 58, 255)
    outline = (28, 22, 26, 255)

    steps = max(abs(x1 - x0), abs(y1 - y0), 1)
    pts = []
    for i in range(steps + 1):
        t = i / steps
        px = int(round(x0 + (x1 - x0) * t))
        py = int(round(y0 + (y1 - y0) * t))
        pts.append((px, py))

    for px, py in pts:
        for oy in range(-1, thick + 1):
            for ox in range(-1, thick + 1):
                draw_outline_px(out, px + ox, py + oy, outline)
    for idx, (px, py) in enumerate(pts):
        col = hilt if idx < 3 else (blade_hi if idx % 2 == 0 or idx > steps - 3 else blade_mid)
        for oy in range(thick):
            for ox in range(thick):
                draw_outline_px(out, px + ox, py + oy, col)


def add_aerodynamic_thrust_smear(out: np.ndarray, hx: int, hy: int, dx: int, dy: int, length: int = 24) -> None:
    """Smear tusukan aerodinamis Mach Lance putih bersih #FFFFFF + air motes 1px."""
    w_col = (255, 255, 255, 255)
    hi_col = (224, 244, 255, 255)
    nx, ny = -dy, dx

    for i in range(length):
        t = i / max(1, length - 1)
        cx = hx + dx * i
        cy = hy + dy * i
        half = int(round(3.8 * (1.0 - t) ** 0.72))
        for off in range(-half, half + 1):
            px = int(round(cx + nx * off))
            py = int(round(cy + ny * off))
            if 0 <= px < CW and 0 <= py < CH:
                if i < 4 and abs(off) <= 1:
                    continue
                col = w_col if (abs(off) <= max(1, half - 1) or t > 0.55) else hi_col
                out[py, px] = col

    # 2 air motes
    for s_off in (-5, 5):
        mx = int(round(hx + dx * (length * 0.52) + nx * s_off))
        my = int(round(hy + dy * (length * 0.52) + ny * s_off))
        if 1 <= mx < CW - 1 and 1 <= my < CH - 1:
            out[my, mx] = w_col
            out[my, max(0, mx - dx)] = hi_col


def add_heavy_down_smear(out: np.ndarray) -> None:
    """Busur tebasan berat ke bawah-depan untuk atk3_down (bersih tanpa menutupi wajah)."""
    w_col = (255, 255, 255, 255)
    hi_col = (255, 240, 175, 255)
    cx, cy = 32, 34
    for deg in range(18, 162, 2):
        rad = np.deg2rad(deg)
        r_out = 23.0 - 3.5 * abs(deg - 90) / 72.0
        r_in = 17.0 + 2.0 * abs(deg - 90) / 72.0
        for r in np.linspace(r_in, r_out, 8):
            px = int(round(cx + np.cos(rad) * r))
            py = int(round(cy + np.sin(rad) * r * 0.86))
            if 0 <= px < CW and 0 <= py < CH:
                out[py, px] = w_col if r > (r_in + r_out) * 0.45 else hi_col


def add_heavy_up_smear(out: np.ndarray) -> None:
    """Busur tebasan berat ke atas untuk atk3_up."""
    w_col = (255, 255, 255, 255)
    hi_col = (255, 240, 175, 255)
    cx, cy = 32, 24
    for deg in range(198, 342, 2):
        rad = np.deg2rad(deg)
        r_out = 22.0 - 3.5 * abs(deg - 270) / 72.0
        r_in = 16.0 + 2.0 * abs(deg - 270) / 72.0
        for r in np.linspace(r_in, r_out, 8):
            px = int(round(cx + np.cos(rad) * r))
            py = int(round(cy + np.sin(rad) * r * 0.84))
            if 0 <= px < CW and 0 <= py < CH:
                out[py, px] = w_col if r > (r_in + r_out) * 0.45 else hi_col


def build_atk2_side_uppercut(arr: np.ndarray) -> None:
    """atk2_side (baris 12): Tebasan balik dari bawah ke atas-depan (rising uppercut slash)."""
    # f0 (Windup rendah): dari atk1_side f2 digeser sedikit ke belakang
    f0 = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), get_cell(arr, 11, 2), dx=-3, dy=1)

    # f1 (Strike naik): bersihkan smear lama & pedang lama (x<=26, y<=30) di belakang bahu, lalu balik busur vertikal!
    f1_base = get_cell(arr, 11, 1)
    f1_body = erase_rect(clear_bright_smear(f1_base), 0, 0, 27, 30)

    smear_only = np.zeros_like(f1_base)
    rgb = f1_base[..., :3].astype(int)
    bright = (f1_base[..., 3] > 0) & (rgb[..., 0] >= 185) & (rgb[..., 1] >= 185) & (rgb[..., 2] >= 185)
    yy, xx = np.mgrid[0:CH, 0:CW]
    tunic_mask = (xx >= 24) & (xx <= 39) & (yy >= 24) & (yy <= 46)
    smear_mask = bright & ~tunic_mask
    smear_only[smear_mask] = f1_base[smear_mask]
    flipped_smear = np.zeros_like(smear_only)
    for y in range(CH):
        sy = int(round(2.0 * 30.0 - y))
        if 0 <= sy < CH:
            flipped_smear[y] = smear_only[sy]

    f1 = paste_over(f1_body, flipped_smear, dx=2, dy=-1)
    # Bersihkan sisa kilau pommel di kiri bawah (x<22, y>35) hasil flip vertikal
    f1 = erase_rect(f1, 0, 35, 22, CH)
    draw_sword_line(f1, 35, 30, 54, 14, thick=2)

    # f2 (Follow-through tinggi): badan condong bersih dari cast_side f2 (tanpa pedang lama!) + 1 pedang menunjuk atas-depan
    f2_body = get_cell(arr, 27, 2)
    f2 = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), f2_body, dx=2, dy=0)
    draw_sword_line(f2, 36, 30, 54, 16, thick=2)

    # f3 (Recovery): transisi kembali ke siaga
    f3 = get_cell(arr, 11, 3)

    set_cell(arr, 12, 0, f0)
    set_cell(arr, 12, 1, f1)
    set_cell(arr, 12, 2, f2)
    set_cell(arr, 12, 3, f3)


def build_atk3_finisher(arr: np.ndarray) -> None:
    """atk3 (baris 13=down, 14=up, 15=side): Serangan penutup lunge / cleave berat."""
    # --- 1) atk3_side (baris 15): Lunge Piercing Thrust ---
    # f0: tarik ke belakang bersiap menusuk (pakai badan tegak cast_side f1 geser -3px + pedang lurus ke belakang)
    coil_body = get_cell(arr, 27, 1)
    f0_s = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), coil_body, dx=-3, dy=0)
    draw_sword_line(f0_s, 27, 36, 10, 36, thick=2)

    # f1 & f2: badan lunge rendah dari roll_side f3 + 1 pedang tusukan + Mach Lance smear tajam menjorok jauh ke depan
    lunge_body = get_cell(arr, 21, 3)
    f1_s = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), lunge_body, dx=1, dy=0)
    draw_sword_line(f1_s, 36, 35, 58, 35, thick=2)
    add_aerodynamic_thrust_smear(f1_s, 42, 35, 1, 0, length=22)

    f2_s = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), lunge_body, dx=3, dy=0)
    draw_sword_line(f2_s, 38, 36, 59, 36, thick=2)

    f3_s = get_cell(arr, 11, 3)
    set_cell(arr, 15, 0, f0_s)
    set_cell(arr, 15, 1, f1_s)
    set_cell(arr, 15, 2, f2_s)
    set_cell(arr, 15, 3, f3_s)

    # --- 2) atk3_down (baris 13): Heavy Power Cleave ke bawah ---
    f0_d = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), get_cell(arr, 7, 0), dx=0, dy=-2)
    d_body_clean = erase_rect(clear_bright_smear(get_cell(arr, 7, 2)), 0, 35, 26, CH)

    f1_d = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), d_body_clean, dx=0, dy=2)
    draw_sword_line(f1_d, 31, 38, 31, 54, thick=2)
    add_heavy_down_smear(f1_d)

    f2_d = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), d_body_clean, dx=0, dy=2)
    draw_sword_line(f2_d, 31, 38, 34, 54, thick=2)

    f3_d = get_cell(arr, 7, 3)
    set_cell(arr, 13, 0, f0_d)
    set_cell(arr, 13, 1, f1_d)
    set_cell(arr, 13, 2, f2_d)
    set_cell(arr, 13, 3, f3_d)

    # --- 3) atk3_up (baris 14): Heavy Upward Thrust (pakai badan cast_up bersih tanpa lengan menyamping) ---
    f0_u = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), get_cell(arr, 9, 0), dx=0, dy=2)
    u_body_clean = get_cell(arr, 26, 1)

    f1_u = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), u_body_clean, dx=0, dy=-2)
    draw_sword_line(f1_u, 33, 22, 33, 4, thick=2)
    add_heavy_up_smear(f1_u)

    f2_u = paste_over(np.zeros((CH, CW, 4), dtype=np.uint8), u_body_clean, dx=0, dy=-2)
    draw_sword_line(f2_u, 33, 22, 36, 5, thick=2)

    f3_u = get_cell(arr, 9, 3)
    set_cell(arr, 14, 0, f0_u)
    set_cell(arr, 14, 1, f1_u)
    set_cell(arr, 14, 2, f2_u)
    set_cell(arr, 14, 3, f3_u)


def fix_roll_up_back_head(arr: np.ndarray) -> None:
    """Pada baris 20 (roll_up) f1 & f2, ganti piksel wajah/mata depan dengan rambut belakang."""
    hair_col = np.array([138, 158, 68, 255], dtype=np.uint8)
    hair_sh = np.array([104, 124, 52, 255], dtype=np.uint8)
    for c in (1, 2):
        cell = get_cell(arr, 20, c)
        rgb = cell[..., :3].astype(int)
        # Tutup warna kulit hangat & mata gelap di area kepala
        skin = (cell[..., 3] > 0) & (rgb[..., 0] > 185) & (rgb[..., 1] > 125) & (rgb[..., 1] < 215) & (rgb[..., 2] < 155)
        cell[skin] = hair_col
        # Mata hitam kecil yang dikelilingi rambut diganti warna rambut bayangan
        h, w, _ = cell.shape
        for y in range(2, h - 2):
            for x in range(2, w - 2):
                if cell[y, x, 3] > 0 and rgb[y, x].max() < 55:
                    # Jika dikelilingi rambut hijau (g > r), itu pupil mata -> tutup
                    neigh_g = sum(1 for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)) if cell[y + dy, x + dx, 1] > cell[y + dy, x + dx, 0] + 5)
                    if neigh_g >= 2:
                        cell[y, x] = hair_sh
        set_cell(arr, 20, c, cell)


def clean_idle_side(arr: np.ndarray) -> None:
    """Rapikan idle_side (baris 4): hapus piksel nyasar di tumit dan turunkan lengan yang mencuat ke belakang."""
    for c in range(4):
        cell = get_cell(arr, 4, c)
        # 1) Hapus piksel nyasar biru-abu di belakang tumit (x=16..20, y=50..55)
        rgb = cell[..., :3].astype(int)
        stray_heel = (cell[..., 3] > 0) & (rgb[..., 2] > rgb[..., 0] + 10)
        yy, xx = np.mgrid[0:CH, 0:CW]
        cell[stray_heel & (xx <= 21) & (yy >= 48)] = 0
        # 2) Hapus lengan yang mencuat ke belakang (x < 22, y = 26..40)
        cell[26:41, 13:22, :] = 0
        # Tambah outline belakang bahu/pinggul yang bersih
        for y in range(28, 40):
            if cell[y, 22, 3] > 0 and cell[y, 21, 3] == 0:
                cell[y, 21] = [28, 20, 22, 255]
        set_cell(arr, 4, c, cell)


def process_sheet(out_path: str, src_path: str) -> None:
    im = Image.open(src_path).convert("RGBA")
    arr = np.array(im)

    clean_idle_side(arr)

    for col in range(4):
        set_cell(arr, 8, col, flip_cell_x(get_cell(arr, 7, col), 31.5))
        set_cell(arr, 10, col, flip_cell_x(get_cell(arr, 9, col), 31.5))

    build_atk2_side_uppercut(arr)
    build_atk3_finisher(arr)
    fix_roll_up_back_head(arr)

    Image.fromarray(arr).save(out_path)
    print("Updated combat sheet:", out_path)


def main() -> None:
    for out_p, src_p in TARGETS:
        process_sheet(out_p, src_p)


if __name__ == "__main__":
    main()

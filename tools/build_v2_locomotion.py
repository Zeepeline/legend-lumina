"""Bangun sheet v2 (256x336 px, 6 baris x 4 kolom, sel 64x56) dari 3 frame dasar bersih:
- Baris 0: idle_down (2 frame bernapas)
- Baris 1: idle_up   (2 frame bernapas)
- Baris 2: idle_side (2 frame bernapas)
- Baris 3: walk_down (4 frame siklus jalan)
- Baris 4: walk_up   (4 frame siklus jalan)
- Baris 5: walk_side (4 frame siklus jalan)
"""
import numpy as np
from PIL import Image

BASE_PATH = "godot/assets/art/hero/hero_mc2_v2.png"
SRC_ORIG = "godot/assets/art/hero/hero_mc2.png"
CW, CH = 64, 56


def load_3_base_frames() -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Ambil 3 frame dasar bersih (jika masih 192x56 pakai langsung; jika sudah 256x336 ambil col 0 baris 0..2)."""
    im = Image.open(BASE_PATH).convert("RGBA")
    a = np.array(im)
    if a.shape[0] == CH and a.shape[1] == CW * 3:
        return a[:, 0:CW].copy(), a[:, CW:CW * 2].copy(), a[:, CW * 2:CW * 3].copy()
    if a.shape[0] >= CH * 3 and a.shape[1] >= CW:
        return a[0:CH, 0:CW].copy(), a[CH:CH * 2, 0:CW].copy(), a[CH * 2:CH * 3, 0:CW].copy()
    # Fallback dari original
    orig = np.array(Image.open(SRC_ORIG).convert("RGBA"))
    return orig[0:CH, 0:CW].copy(), orig[2 * CH:3 * CH, 0:CW].copy(), orig[4 * CH:5 * CH, 0:CW].copy()


def make_breathing_frame(base: np.ndarray) -> np.ndarray:
    """Turunkan tubuh bagian atas (y <= 45) 1 px tanpa memotong baris pinggang/rok."""
    out = np.zeros_like(base)
    # Sepatu & pergelangan kaki (y >= 46) tetap menapak tanah
    out[46:CH, :] = base[46:CH, :]
    # Tubuh atas (y <= 45) turun 1 px ke bawah secara utuh (y=46 ditimpa tepi rok/jaket secara mulus)
    for y in range(46, 0, -1):
        src_y = y - 1
        mask = base[src_y, :, 3] > 0
        out[y, mask] = base[src_y, mask]
    return out


def shift_rect(src: np.ndarray, x0: int, y0: int, x1: int, y1: int, dx: int, dy: int) -> np.ndarray:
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


def merge_over(dst: np.ndarray, src: np.ndarray) -> np.ndarray:
    out = dst.copy()
    m = src[..., 3] > 0
    out[m] = src[m]
    return out


def make_walk_front_back(base: np.ndarray) -> list[np.ndarray]:
    """4-frame walk cycle untuk arah down/up tanpa memotong rok/jaket di pinggang."""
    # f1 & f3: passing bounce (seluruh badan naik 1px)
    pass_f = shift_rect(base, 0, 0, CW, CH, 0, -1)

    # f0: tubuh atas utuh (y <= 46), hanya kaki kiri (x < 32, y >= 47) terangkat 2px & kaki kanan menapak
    f0 = np.zeros_like(base)
    f0 = merge_over(f0, shift_rect(base, 0, 47, 32, CH, 0, -2))   # kaki kiri terangkat
    f0 = merge_over(f0, shift_rect(base, 32, 47, CW, CH, 0, 0))   # kaki kanan menapak
    f0 = merge_over(f0, shift_rect(base, 0, 0, CW, 47, 0, 0))     # seluruh tubuh atas & rok utuh tanpa terpotong

    # f2: kebalikan (kaki kanan terangkat 2px, kaki kiri menapak)
    f2 = np.zeros_like(base)
    f2 = merge_over(f2, shift_rect(base, 0, 47, 32, CH, 0, 0))    # kaki kiri menapak
    f2 = merge_over(f2, shift_rect(base, 32, 47, CW, CH, 0, -2))  # kaki kanan terangkat
    f2 = merge_over(f2, shift_rect(base, 0, 0, CW, 47, 0, 0))     # seluruh tubuh atas & rok utuh tanpa terpotong

    return [f0, pass_f, f2, pass_f.copy()]


def make_walk_side(base: np.ndarray) -> list[np.ndarray]:
    """4-frame walk cycle untuk arah side (menghadap kanan): Stride A -> Pass -> Stride B -> Pass."""
    def connect_hip_seam(fr: np.ndarray) -> np.ndarray:
        # Tutup celah 1px di sambungan celana-kaki (y=44..46) memakai warna celana gelap dari baris di atasnya
        for y in range(44, 48):
            for x in range(20, 44):
                if fr[y, x, 3] == 0 and fr[y - 1, x, 3] > 0 and fr[y + 1, x, 3] > 0:
                    fr[y, x] = fr[y - 1, x]
        return fr

    # f1 & f3: passing pose (badan naik 1px, kaki lebih rapat ke tengah x=32)
    pass_f = np.zeros_like(base)
    pass_f = merge_over(pass_f, shift_rect(base, 20, 44, 32, CH, 2, 0))
    pass_f = merge_over(pass_f, shift_rect(base, 32, 44, 45, CH, -2, 0))
    pass_f = merge_over(pass_f, shift_rect(base, 0, 0, CW, 46, 0, -1))
    pass_f = connect_hip_seam(pass_f)

    # f0: langkah lebar (kaki depan maju +2px, kaki belakang mundur -2px)
    f0 = np.zeros_like(base)
    f0 = merge_over(f0, shift_rect(base, 20, 44, 32, CH, -1, 0))
    f0 = merge_over(f0, shift_rect(base, 32, 44, 45, CH, 2, -1))
    f0 = merge_over(f0, shift_rect(base, 0, 0, CW, 46, 1, 0))
    f0 = connect_hip_seam(f0)

    # f2: langkah kebalikan (kaki belakang maju ke depan, kaki depan ke belakang)
    f2 = np.zeros_like(base)
    f2 = merge_over(f2, shift_rect(base, 20, 44, 32, CH, 4, -1))
    f2 = merge_over(f2, shift_rect(base, 32, 44, 45, CH, -3, 0))
    f2 = merge_over(f2, shift_rect(base, 0, 0, CW, 46, 0, 0))
    f2 = connect_hip_seam(f2)

    return [f0, pass_f, f2, pass_f.copy()]


def main() -> None:
    d0, u0, s0 = load_3_base_frames()
    sheet = np.zeros((CH * 6, CW * 4, 4), dtype=np.uint8)

    # Baris 0..2: Idle bernapas (2 frame)
    for row_idx, base in enumerate((d0, u0, s0)):
        sheet[row_idx * CH:(row_idx + 1) * CH, 0:CW] = base
        sheet[row_idx * CH:(row_idx + 1) * CH, CW:CW * 2] = make_breathing_frame(base)

    # Baris 3..5: Walk (4 frame)
    for row_idx, frames in [
        (3, make_walk_front_back(d0)),
        (4, make_walk_front_back(u0)),
        (5, make_walk_side(s0)),
    ]:
        for c, fr in enumerate(frames):
            sheet[row_idx * CH:(row_idx + 1) * CH, c * CW:(c + 1) * CW] = fr

    Image.fromarray(sheet).save(BASE_PATH)
    print("Generated v2 Idle+Walk sheet:", BASE_PATH, sheet.shape)


if __name__ == "__main__":
    main()

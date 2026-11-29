"""Generate 6 aset pixel art Markas Goblin bergaya bersih & kohesif dengan Legenda Lumina:
Palet kayu lapuk cokelat-abu, kain tenda merah-bata pudar & hijau-lumut kusam, outline gelap lembut,
dan bayangan kontak tipis. Output: godot/assets/art/buildings/goblin_camp/*.png
"""
import os
import numpy as np
from PIL import Image

OUT_DIR = "godot/assets/art/buildings/goblin_camp"

WOOD_HI = (146, 114, 82)
WOOD_MID = (114, 86, 60)
WOOD_SH = (84, 62, 44)
WOOD_OUT = (42, 30, 22)

TENT_RED_HI = (168, 84, 68)
TENT_RED_MID = (136, 64, 52)
TENT_RED_SH = (98, 46, 38)

TENT_MOSS_HI = (118, 134, 86)
TENT_MOSS_MID = (92, 108, 66)
TENT_MOSS_SH = (66, 78, 48)

BONE = (224, 214, 192)
DARK_IN = (32, 24, 22)


def add_outline_and_shadow(c: np.ndarray, outline_rgb=WOOD_OUT) -> np.ndarray:
    h, w, _ = c.shape
    out = c.copy()
    alpha = c[..., 3] > 0
    for y in range(h):
        for x in range(w):
            if alpha[y, x]:
                continue
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and alpha[ny, nx]:
                    out[y, x] = [outline_rgb[0], outline_rgb[1], outline_rgb[2], 255]
                    break
    solid = out[..., 3] > 0
    for x in range(w):
        ys = np.where(solid[:, x])[0]
        if len(ys) > 0:
            by = int(ys[-1])
            for sy in (by + 1, by + 2):
                if sy < h and out[sy, x, 3] == 0:
                    out[sy, x] = [18, 24, 16, 95 if sy == by + 1 else 50]
    return out


def fill_rect(c: np.ndarray, x0: int, y0: int, x1: int, y1: int, col: tuple[int, int, int]) -> None:
    h, w, _ = c.shape
    c[max(0, y0):min(h, y1), max(0, x0):min(w, x1)] = [col[0], col[1], col[2], 255]


def make_chief_tent() -> Image.Image:
    w, h = 96, 80
    c = np.zeros((h, w, 4), dtype=np.uint8)
    # Dinding bawah kayu & kain gelap
    fill_rect(c, 12, 42, 84, 72, TENT_RED_SH)
    fill_rect(c, 14, 44, 82, 70, TENT_RED_MID)
    # Tiang kayu kiri, kanan, tengah-kiri, tengah-kanan
    for px in (12, 34, 58, 80):
        fill_rect(c, px, 38, px + 4, 73, WOOD_MID)
        fill_rect(c, px, 38, px + 2, 73, WOOD_HI)
    # Pintu masuk gelap di tengah
    fill_rect(c, 38, 46, 58, 72, DARK_IN)
    # Atap piramida/trapesium besar kain merah-bata pudar
    for y in range(12, 44):
        t = (y - 12) / 31.0
        half_w = int(6 + t * 40)
        cx = w // 2
        for x in range(cx - half_w, cx + half_w):
            if (x + y) % 11 == 0:
                col = TENT_RED_SH
            elif x < cx - 4 and y < 30:
                col = TENT_RED_HI
            elif x > cx + 10:
                col = TENT_RED_SH
            else:
                col = TENT_RED_MID
            c[y, x] = [col[0], col[1], col[2], 255]
    # Hiasan tulang / tanduk di puncak tenda
    fill_rect(c, 45, 7, 51, 13, BONE)
    fill_rect(c, 41, 8, 45, 10, BONE)
    fill_rect(c, 51, 8, 55, 10, BONE)
    return Image.fromarray(add_outline_and_shadow(c))


def make_hut() -> Image.Image:
    w, h = 52, 48
    c = np.zeros((h, w, 4), dtype=np.uint8)
    # Badan tenda/gubuk hijau-lumut kusam
    fill_rect(c, 8, 24, 44, 42, TENT_MOSS_MID)
    fill_rect(c, 8, 36, 44, 42, TENT_MOSS_SH)
    # Pintu gelap
    fill_rect(c, 20, 28, 32, 42, DARK_IN)
    # Atap miring
    for y in range(8, 26):
        t = (y - 8) / 17.0
        half_w = int(4 + t * 20)
        cx = w // 2
        for x in range(cx - half_w, cx + half_w):
            col = TENT_MOSS_HI if x < cx - 2 else (TENT_MOSS_SH if x > cx + 6 else TENT_MOSS_MID)
            c[y, x] = [col[0], col[1], col[2], 255]
    # Tiang puncak kayu
    fill_rect(c, 25, 4, 27, 9, WOOD_HI)
    return Image.fromarray(add_outline_and_shadow(c))


def make_tower() -> Image.Image:
    w, h = 40, 68
    c = np.zeros((h, w, 4), dtype=np.uint8)
    # 4 tiang kaki kayu
    for px in (9, 27):
        fill_rect(c, px, 22, px + 4, 62, WOOD_MID)
        fill_rect(c, px, 22, px + 2, 62, WOOD_HI)
    # Palang silang
    fill_rect(c, 11, 44, 29, 47, WOOD_SH)
    fill_rect(c, 11, 54, 29, 57, WOOD_SH)
    # Platform atas & pagar jaga
    fill_rect(c, 5, 22, 35, 30, WOOD_MID)
    fill_rect(c, 5, 22, 35, 25, WOOD_HI)
    fill_rect(c, 6, 16, 34, 22, WOOD_SH)
    # Atap kecil miring
    for y in range(6, 16):
        t = (y - 6) / 9.0
        hw = int(5 + t * 13)
        cx = w // 2
        for x in range(cx - hw, cx + hw):
            col = TENT_RED_HI if x < cx else TENT_RED_MID
            c[y, x] = [col[0], col[1], col[2], 255]
    return Image.fromarray(add_outline_and_shadow(c))


def make_palisade_h() -> Image.Image:
    w, h = 64, 28
    c = np.zeros((h, w, 4), dtype=np.uint8)
    for px in range(2, w - 4, 6):
        top = 4 + ((px // 6) % 2) * 2
        fill_rect(c, px, top + 2, px + 5, 23, WOOD_MID)
        fill_rect(c, px, top + 2, px + 2, 23, WOOD_HI)
        fill_rect(c, px + 4, top + 2, px + 5, 23, WOOD_SH)
        # Ujung runcing
        fill_rect(c, px + 1, top, px + 4, top + 2, WOOD_HI)
    # Palang pengikat horizontal
    fill_rect(c, 2, 12, w - 2, 15, WOOD_SH)
    fill_rect(c, 2, 18, w - 2, 20, WOOD_SH)
    return Image.fromarray(add_outline_and_shadow(c))


def make_palisade_v() -> Image.Image:
    w, h = 18, 56
    c = np.zeros((h, w, 4), dtype=np.uint8)
    for py in range(4, h - 8, 8):
        fill_rect(c, 5, py, 13, py + 7, WOOD_MID)
        fill_rect(c, 5, py, 8, py + 7, WOOD_HI)
        fill_rect(c, 11, py, 13, py + 7, WOOD_SH)
    fill_rect(c, 7, 2, 11, 5, WOOD_HI)
    return Image.fromarray(add_outline_and_shadow(c))


def make_campfire() -> Image.Image:
    w, h = 28, 24
    c = np.zeros((h, w, 4), dtype=np.uint8)
    # Lingkaran batu
    stone = (132, 136, 140)
    stone_sh = (88, 92, 98)
    for sx, sy in [(6, 14), (10, 17), (15, 17), (19, 14), (8, 11), (17, 11)]:
        fill_rect(c, sx, sy, sx + 4, sy + 3, stone)
        fill_rect(c, sx, sy + 2, sx + 4, sy + 3, stone_sh)
    # Kayu silang
    fill_rect(c, 9, 13, 19, 16, WOOD_SH)
    # Api hangat berlapis (oranye -> kuning)
    fill_rect(c, 10, 8, 18, 15, (232, 112, 42))
    fill_rect(c, 12, 5, 16, 14, (248, 178, 56))
    fill_rect(c, 13, 9, 15, 13, (255, 238, 148))
    return Image.fromarray(add_outline_and_shadow(c, (48, 36, 28)))


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    items = {
        "goblin_chief_tent.png": make_chief_tent(),
        "goblin_hut.png": make_hut(),
        "goblin_tower.png": make_tower(),
        "goblin_palisade_h.png": make_palisade_h(),
        "goblin_palisade_v.png": make_palisade_v(),
        "goblin_campfire.png": make_campfire(),
    }
    for name, img in items.items():
        img.save(os.path.join(OUT_DIR, name))
    print(f"Generated {len(items)} redesigned Goblin Camp sprites in {OUT_DIR}")


if __name__ == "__main__":
    main()

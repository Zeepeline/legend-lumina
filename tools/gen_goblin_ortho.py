"""Gambar 5 aset Markas Goblin bergaya 100% ORTHOGONAL FRONT-FACING TOP-DOWN 16-BIT
mengikuti style persis rumah referensi pemilik (dinding lurus sejajar grid, atap simetris
kiri-terang & kanan-gelap, garis papan kayu tegas, outline cokelat-tua 1px crisp).
"""
import os
import numpy as np
from PIL import Image

OUT_DIR = "godot/assets/art/buildings/goblin_camp"
PREVIEW_PATH = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/goblin_ortho_preview.png"

# Palet langsung selaras dengan rumah referensi pemilik (hangat, bersih, orthogonal)
OUT = (42, 26, 20)
WOOD_HI = (182, 122, 68)
WOOD_MID = (146, 92, 50)
WOOD_SH = (106, 64, 36)
WOOD_DK = (74, 44, 26)

# Atap kulit / kain goblin (kiri terang, kanan gelap persis teknik shading rumah referensi!)
RED_HI = (176, 86, 68)
RED_MID = (144, 66, 54)
RED_SH = (104, 46, 38)

MOSS_HI = (142, 134, 82)
MOSS_MID = (112, 106, 64)
MOSS_SH = (82, 76, 46)

STONE_HI = (156, 138, 120)
STONE_MID = (122, 106, 92)
STONE_SH = (88, 76, 66)

BONE_HI = (236, 224, 198)
BONE_SH = (186, 170, 144)
DARK_DOOR = (34, 22, 20)


def px_rect(c: np.ndarray, x0: int, y0: int, x1: int, y1: int, col: tuple[int, int, int]) -> None:
    h, w, _ = c.shape
    c[max(0, y0):min(h, y1), max(0, x0):min(w, x1)] = [col[0], col[1], col[2], 255]


def add_ortho_outline(c: np.ndarray) -> np.ndarray:
    h, w, _ = c.shape
    out = c.copy()
    a = c[..., 3] > 0
    for y in range(h):
        for x in range(w):
            if a[y, x]:
                continue
            for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                ny, nx = y + dy, x + dx
                if 0 <= ny < h and 0 <= nx < w and a[ny, nx]:
                    out[y, x] = [OUT[0], OUT[1], OUT[2], 255]
                    break
    return out


def draw_chief_hall() -> Image.Image:
    """Balai / Rumah Kepala Goblin (84x76 px) — orthogonal front-facing persis style rumah referensi."""
    w, h = 84, 76
    c = np.zeros((h, w, 4), dtype=np.uint8)
    cx = w // 2

    # Pondasi batu kasar bawah (y=68..73)
    px_rect(c, 10, 68, 74, 73, STONE_MID)
    for bx in range(10, 74, 8):
        px_rect(c, bx, 68, bx + 6, 70, STONE_HI)
        px_rect(c, bx + 6, 68, bx + 8, 73, STONE_SH)

    # Dinding papan kayu depan (y=42..68) — kiri sedikit lebih terang, kanan sedikit lebih teduh
    px_rect(c, 10, 42, 74, 68, WOOD_MID)
    for x in range(10, 74, 4):
        px_rect(c, x, 42, x + 1, 68, WOOD_SH)
    # Bayangan di bawah atap (y=42..45)
    px_rect(c, 10, 42, 74, 45, WOOD_DK)
    # Tiang sudut tebal kiri, tengah-kiri, tengah-kanan, kanan
    for tx in (10, 27, 53, 70):
        px_rect(c, tx, 42, tx + 4, 68, WOOD_HI if tx < cx else WOOD_MID)
        px_rect(c, tx + 3, 42, tx + 4, 68, WOOD_SH)

    # Pintu kayu melengkung besar di tengah (x=32..52, y=48..70)
    px_rect(c, 31, 49, 53, 71, WOOD_DK)
    px_rect(c, 33, 47, 51, 71, WOOD_DK)
    px_rect(c, 34, 49, 50, 71, DARK_DOOR)
    # Ambang pintu batu
    px_rect(c, 32, 70, 52, 73, STONE_HI)

    # Spanduk goblin merah kecil di kiri & kanan pintu
    for sx in (17, 61):
        px_rect(c, sx, 48, sx + 6, 60, RED_MID)
        px_rect(c, sx, 48, sx + 2, 58, RED_HI)
        px_rect(c, sx + 2, 58, sx + 4, 60, WOOD_MID)  # ujung sobek V

    # Atap pelana simetris front-facing (y=12..43): KIRI TERANG, KANAN GELAP (ciri khas style referensi!)
    for y in range(12, 43):
        t = (y - 12) / 30.0
        half_w = int(4 + t * 36)
        # Sisi kiri atap (terang, bergaris genteng/jahitan kulit vertikal)
        for x in range(cx - half_w, cx - 2):
            if (x - (cx - half_w)) % 5 == 0:
                col = RED_MID
            elif y % 6 == 0:
                col = RED_MID
            else:
                col = RED_HI
            c[y, x] = [col[0], col[1], col[2], 255]
        # Sisi kanan atap (bayangan lebih gelap)
        for x in range(cx + 2, cx + half_w):
            col = RED_SH if (x % 6 != 0) else RED_MID
            c[y, x] = [col[0], col[1], col[2], 255]

    # Segitiga gable kayu di bawah atap tengah
    for y in range(26, 43):
        hw = int((y - 26) * 1.4)
        px_rect(c, cx - hw, y, cx + hw, y + 1, WOOD_MID if y % 3 != 0 else WOOD_SH)
        if y == 26 or y == 27:
            px_rect(c, cx - hw, y, cx + hw, y + 1, WOOD_DK)

    # Balok bubungan atap tengah vertikal (persis rumah referensi!)
    px_rect(c, cx - 2, 8, cx + 2, 28, WOOD_HI)
    px_rect(c, cx + 1, 8, cx + 2, 28, WOOD_SH)

    # Hiasan tengkorak & tanduk goblin di puncak gable (y=26..34)
    px_rect(c, cx - 4, 27, cx + 4, 33, BONE_HI)
    px_rect(c, cx - 3, 33, cx + 3, 35, BONE_SH)
    px_rect(c, cx - 3, 29, cx - 1, 31, OUT)  # mata kiri
    px_rect(c, cx + 1, 29, cx + 3, 31, OUT)  # mata kanan
    # Tanduk kiri & kanan
    px_rect(c, cx - 7, 25, cx - 4, 28, BONE_HI)
    px_rect(c, cx + 4, 25, cx + 7, 28, BONE_SH)

    return Image.fromarray(add_ortho_outline(c))


def draw_goblin_hut() -> Image.Image:
    """Gubuk Goblin Kecil (52x50 px) — orthogonal front-facing, atap jerami/lumut kiri-terang kanan-gelap."""
    w, h = 52, 50
    c = np.zeros((h, w, 4), dtype=np.uint8)
    cx = w // 2

    # Pondasi batu
    px_rect(c, 9, 43, 43, 47, STONE_MID)
    # Dinding kayu
    px_rect(c, 9, 28, 43, 43, WOOD_MID)
    for x in range(9, 43, 4):
        px_rect(c, x, 28, x + 1, 43, WOOD_SH)
    px_rect(c, 9, 28, 43, 30, WOOD_DK)
    # Tiang sudut
    px_rect(c, 9, 28, 12, 43, WOOD_HI)
    px_rect(c, 40, 28, 43, 43, WOOD_SH)

    # Pintu gelap di tengah
    px_rect(c, 20, 32, 32, 45, DARK_DOOR)
    px_rect(c, 19, 32, 20, 45, WOOD_HI)
    px_rect(c, 32, 32, 33, 45, WOOD_SH)

    # Atap pelana jerami/lumut (kiri terang, kanan gelap)
    for y in range(8, 29):
        t = (y - 8) / 20.0
        hw = int(3 + t * 21)
        for x in range(cx - hw, cx - 1):
            col = MOSS_MID if (x % 4 == 0) else MOSS_HI
            c[y, x] = [col[0], col[1], col[2], 255]
        for x in range(cx + 1, cx + hw):
            col = MOSS_SH if (x % 5 != 0) else MOSS_MID
            c[y, x] = [col[0], col[1], col[2], 255]

    # Balok bubungan tengah
    px_rect(c, cx - 1, 6, cx + 2, 28, WOOD_HI)
    px_rect(c, cx + 1, 6, cx + 2, 28, WOOD_SH)

    return Image.fromarray(add_ortho_outline(c))


def draw_watchtower() -> Image.Image:
    """Menara Jaga Kayu (40x68 px) — orthogonal front-facing lurus."""
    w, h = 40, 68
    c = np.zeros((h, w, 4), dtype=np.uint8)
    cx = w // 2

    # 2 tiang depan tebal & palang silang
    px_rect(c, 8, 26, 13, 64, WOOD_HI)
    px_rect(c, 11, 26, 13, 64, WOOD_SH)
    px_rect(c, 27, 26, 32, 64, WOOD_MID)
    px_rect(c, 30, 26, 32, 64, WOOD_DK)
    # Palang horizontal tangga/penyangga
    for py in (38, 48, 58):
        px_rect(c, 12, py, 28, py + 3, WOOD_MID)
        px_rect(c, 12, py, 28, py + 1, WOOD_HI)

    # Platform & pagar jaga atas
    px_rect(c, 5, 22, 35, 28, WOOD_MID)
    px_rect(c, 5, 22, 35, 24, WOOD_HI)
    px_rect(c, 6, 17, 34, 22, WOOD_SH)
    for x in range(8, 33, 5):
        px_rect(c, x, 17, x + 2, 22, WOOD_HI)

    # Atap pelana kecil (kiri terang, kanan gelap)
    for y in range(6, 17):
        t = (y - 6) / 10.0
        hw = int(4 + t * 14)
        px_rect(c, cx - hw, y, cx, y + 1, RED_HI)
        px_rect(c, cx, y, cx + hw, y + 1, RED_SH)
    px_rect(c, cx - 1, 4, cx + 1, 17, WOOD_HI)

    return Image.fromarray(add_ortho_outline(c))


def draw_palisade_h() -> Image.Image:
    """Pagar Palisade Horizontal (64x28 px) — orthogonal front-facing."""
    w, h = 64, 28
    c = np.zeros((h, w, 4), dtype=np.uint8)
    for x in range(2, w - 4, 6):
        top = 4 + ((x // 6) % 2) * 2
        px_rect(c, x, top + 2, x + 5, 25, WOOD_MID)
        px_rect(c, x, top + 2, x + 2, 25, WOOD_HI)
        px_rect(c, x + 4, top + 2, x + 5, 25, WOOD_SH)
        px_rect(c, x + 1, top, x + 4, top + 2, WOOD_HI)
    # 2 palang pengikat horizontal
    px_rect(c, 2, 11, w - 2, 14, WOOD_SH)
    px_rect(c, 2, 11, w - 2, 12, WOOD_HI)
    px_rect(c, 2, 18, w - 2, 21, WOOD_SH)
    return Image.fromarray(add_ortho_outline(c))


def draw_palisade_v() -> Image.Image:
    """Pagar Palisade Vertikal (16x56 px) — orthogonal lurus 90 derajat."""
    w, h = 16, 56
    c = np.zeros((h, w, 4), dtype=np.uint8)
    for y in range(4, h - 6, 8):
        px_rect(c, 4, y, 12, y + 7, WOOD_MID)
        px_rect(c, 4, y, 7, y + 7, WOOD_HI)
        px_rect(c, 10, y, 12, y + 7, WOOD_SH)
        px_rect(c, 4, y + 6, 12, y + 7, WOOD_DK)
    px_rect(c, 6, 2, 10, 4, WOOD_HI)
    return Image.fromarray(add_ortho_outline(c))


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    chief = draw_chief_hall()
    hut = draw_goblin_hut()
    tower = draw_watchtower()
    pal_h = draw_palisade_h()
    pal_v = draw_palisade_v()

    chief.save(os.path.join(OUT_DIR, "goblin_chief_tent.png"))
    hut.save(os.path.join(OUT_DIR, "goblin_hut.png"))
    tower.save(os.path.join(OUT_DIR, "goblin_tower.png"))
    pal_h.save(os.path.join(OUT_DIR, "goblin_palisade_h.png"))
    pal_v.save(os.path.join(OUT_DIR, "goblin_palisade_v.png"))

    # Buat preview sheet 4x Nearest di latar hijau rumput desa agar langsung kelihatan menyatu
    prev = Image.new("RGBA", (220, 130), (146, 186, 94, 255))
    prev.paste(chief, (8, 8), chief)
    prev.paste(hut, (102, 24), hut)
    prev.paste(tower, (164, 12), tower)
    prev.paste(pal_h, (12, 92), pal_h)
    prev.paste(pal_v, (100, 72), pal_v)
    prev.resize((220 * 4, 130 * 4), Image.Resampling.NEAREST).save(PREVIEW_PATH)
    print("Generated orthogonal Goblin Camp sprites + preview:", PREVIEW_PATH)


if __name__ == "__main__":
    main()

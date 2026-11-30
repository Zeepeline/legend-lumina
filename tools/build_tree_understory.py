"""Bangun hamparan rumput tebal 8x8 untuk area di sekitar pohon.

Bagian dalam memakai warna padat yang merata. Perbatasannya berupa siluet
pixel-art bergerigi dengan sudut terpotong dan helai 1-3 px, bukan gradasi
atau bayangan oval. Beberapa patch yang berimpit akan terbaca sebagai satu
hamparan rumput tebal.
"""

from pathlib import Path

from PIL import Image


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "godot/assets/art/ground/gnd_grass_dark.png"
OUTPUT = ROOT / "godot/assets/art/ground/gnd_tree_understory.png"
TILE_SIZE = 16
INFLUENCE_TILES = 8
WIDTH = TILE_SIZE * INFLUENCE_TILES
HEIGHT = TILE_SIZE * INFLUENCE_TILES


def _hash(x: int, y: int) -> int:
    value = x * 374761393 + y * 668265263 + 0x9E3779B9
    value = (value ^ (value >> 13)) * 1274126177
    return value ^ (value >> 16)


def _edge_jitter(axis: int, salt: int) -> int:
    """Perubahan kontur rendah-frekuensi supaya tepian tidak menjadi noise 1 px."""
    cluster = axis // 3
    return abs(_hash(cluster, salt)) % 5


def _corner_cut(x: int, y: int) -> bool:
    """Potong keempat sudut secara asimetris dengan tangga pixel-art."""
    left = x
    right = WIDTH - 1 - x
    top = y
    bottom = HEIGHT - 1 - y
    if left < 12 and top < 11:
        return left + top < 13
    if right < 10 and top < 13:
        return right + top < 12
    if left < 9 and bottom < 12:
        return left + bottom < 11
    if right < 13 and bottom < 10:
        return right + bottom < 13
    return False


def _inside_patch(x: int, y: int) -> bool:
    left = 3 + _edge_jitter(y, 11)
    right = WIDTH - 4 - _edge_jitter(y, 17)
    top = 3 + _edge_jitter(x, 23)
    bottom = HEIGHT - 4 - _edge_jitter(x, 29)
    if x < left or x > right or y < top or y > bottom:
        return False
    return not _corner_cut(x, y)


def _is_edge_blade(x: int, y: int) -> bool:
    """Tambahkan sedikit helai yang tetap tersambung ke kontur utama."""
    if _inside_patch(x, y):
        return False
    for oy in range(-2, 3):
        for ox in range(-2, 3):
            if abs(ox) + abs(oy) > 2:
                continue
            nx = x + ox
            ny = y + oy
            if 0 <= nx < WIDTH and 0 <= ny < HEIGHT and _inside_patch(nx, ny):
                blade_hash = abs(_hash(x // 2, y // 2)) % 100
                return blade_hash < 16
    return False


def build() -> None:
    source = Image.open(SOURCE).convert("RGB")
    output = Image.new("RGBA", (WIDTH, HEIGHT), (0, 0, 0, 0))
    pixels = output.load()

    for y in range(HEIGHT):
        for x in range(WIDTH):
            if not _inside_patch(x, y) and not _is_edge_blade(x, y):
                continue

            red, green, blue = source.getpixel((x % source.width, y % source.height))
            pixels[x, y] = (red, green, blue, 255)

    OUTPUT.parent.mkdir(parents=True, exist_ok=True)
    output.save(OUTPUT, optimize=True)
    print(f"Tersimpan: {OUTPUT} ({WIDTH}x{HEIGHT})")


if __name__ == "__main__":
    build()

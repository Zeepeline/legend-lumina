#!/usr/bin/env python3
"""Bangun semak clustered dan clutter tanah yang konsisten dengan pohon baru."""

from pathlib import Path
from PIL import Image, ImageDraw


ROOT = Path(__file__).resolve().parents[1]
SOURCE = ROOT / "tools/nature_cluster_ref/bush_cluster_concept.png"
OUT = ROOT / "godot/assets/art/nature"

PAL_GREEN = [(28, 54, 32), (45, 78, 40), (68, 108, 51), (96, 140, 65), (132, 171, 80), (174, 204, 105)]
PAL_DARK = [(22, 40, 30), (34, 59, 39), (50, 80, 47), (69, 102, 55), (91, 125, 64), (118, 148, 76)]
PAL_SWAMP = [(25, 38, 29), (39, 56, 37), (55, 75, 43), (74, 95, 49), (96, 116, 58), (122, 137, 71)]
PAL_SNOW = [(51, 77, 91), (78, 108, 124), (112, 146, 163), (157, 188, 202), (202, 224, 234), (238, 247, 250)]
PAL_BARK = [(47, 29, 20), (72, 45, 29), (99, 64, 40), (126, 84, 53), (151, 105, 69)]


def _crop(source: Image.Image) -> Image.Image:
    rgba = source.convert("RGBA")
    bbox = rgba.getbbox()
    return rgba.crop(bbox) if bbox else rgba


def _cluster_bush(
    foliage: list[tuple[int, int, int]],
    berry: tuple[int, int, int] | None = None,
    frame_size: tuple[int, int] = (52, 30),
    max_size: tuple[int, int] = (48, 27),
) -> Image.Image:
    source = _crop(Image.open(SOURCE))
    frame_w, frame_h = frame_size
    ratio = min(max_size[0] / source.width, max_size[1] / source.height)
    size = (max(1, round(source.width * ratio)), max(1, round(source.height * ratio)))
    small = source.resize(size, Image.Resampling.LANCZOS)
    result = Image.new("RGBA", size, (0, 0, 0, 0))
    src_px = small.load()
    dst_px = result.load()
    leaf_mask = [[False] * size[0] for _ in range(size[1])]
    for y in range(size[1]):
        for x in range(size[0]):
            r, g, b, a = src_px[x, y]
            if a < 96:
                continue
            lum = (0.299 * r + 0.587 * g + 0.114 * b) / 255.0
            is_leaf = g > b * 1.14 and g >= r * 0.70
            palette = foliage if is_leaf else PAL_BARK
            idx = min(len(palette) - 1, max(0, round(lum * (len(palette) - 1))))
            dst_px[x, y] = (*palette[idx], 255)
            leaf_mask[y][x] = is_leaf
    if berry is not None:
        bright = tuple(min(255, value + 58) for value in berry)
        for sx, sy in ((0.20, 0.42), (0.38, 0.29), (0.57, 0.48), (0.76, 0.34), (0.68, 0.67)):
            cx, cy = round(size[0] * sx), round(size[1] * sy)
            for radius in range(5):
                found = False
                for yy in range(max(0, cy - radius), min(size[1], cy + radius + 1)):
                    for xx in range(max(0, cx - radius), min(size[0], cx + radius + 1)):
                        if leaf_mask[yy][xx]:
                            dst_px[xx, yy] = (*bright, 255)
                            if xx + 1 < size[0] and leaf_mask[yy][xx + 1]:
                                dst_px[xx + 1, yy] = (*berry, 255)
                            found = True
                            break
                    if found:
                        break
                if found:
                    break
    frame = Image.new("RGBA", (frame_w, frame_h), (0, 0, 0, 0))
    frame.alpha_composite(result, ((frame_w - size[0]) // 2, frame_h - size[1]))
    return frame


def _pixel_asset(width: int, height: int, draw_fn) -> Image.Image:
    base = Image.new("RGBA", (width, height), (0, 0, 0, 0))
    draw_fn(ImageDraw.Draw(base))
    return base.resize((width * 2, height * 2), Image.Resampling.NEAREST)


def _fallen_leaves() -> Image.Image:
    def draw(d: ImageDraw.ImageDraw) -> None:
        colors = [(151, 84, 38, 255), (184, 108, 43, 255), (208, 139, 54, 255), (116, 68, 34, 255)]
        leaves = [(3, 8), (7, 5), (11, 9), (15, 4), (20, 8), (25, 6), (28, 10), (17, 11)]
        for idx, (x, y) in enumerate(leaves):
            c = colors[idx % len(colors)]
            d.polygon([(x, y), (x + 2, y - 1), (x + 3, y), (x + 1, y + 2)], fill=c)
            d.point((x + 1, y), fill=(230, 159, 72, 255))
    return _pixel_asset(32, 14, draw)


def _branch() -> Image.Image:
    def draw(d: ImageDraw.ImageDraw) -> None:
        dark = (58, 38, 27, 255)
        mid = (91, 58, 35, 255)
        light = (126, 83, 49, 255)
        d.line([(3, 10), (9, 9), (15, 7), (22, 8), (29, 5)], fill=dark, width=3)
        d.line([(4, 9), (10, 8), (16, 6), (22, 7), (29, 4)], fill=mid, width=1)
        d.line([(14, 7), (11, 3)], fill=dark, width=2)
        d.line([(15, 6), (12, 3)], fill=light, width=1)
        d.line([(23, 7), (25, 3)], fill=dark, width=2)
    return _pixel_asset(32, 14, draw)


def _mushrooms() -> Image.Image:
    def draw(d: ImageDraw.ImageDraw) -> None:
        dark = (65, 35, 31, 255)
        red = (158, 61, 47, 255)
        hi = (213, 104, 69, 255)
        stem = (202, 179, 132, 255)
        for x, y, w in ((4, 8, 6), (12, 5, 7), (21, 9, 5)):
            d.rectangle((x + w // 2 - 1, y + 3, x + w // 2, y + 8), fill=stem)
            d.ellipse((x, y, x + w, y + 5), fill=dark)
            d.rectangle((x + 1, y + 1, x + w - 1, y + 3), fill=red)
            d.point((x + 2, y + 1), fill=hi)
    return _pixel_asset(28, 18, draw)


def _thick_grass(palette: tuple[tuple[int, int, int, int], ...]) -> Image.Image:
    # Rumpun rumput lama memakai alas persegi panjang sehingga tampak seperti
    # balok gelap. Pakai siluet semak berlapis yang sama dengan pepohonan agar
    # batas bawahnya organik dan pencahayaan tetap datang dari kiri atas.
    foliage: list[tuple[int, int, int]] = [color[:3] for color in palette]
    return _cluster_bush(foliage, frame_size=(68, 36), max_size=(62, 31))


def _clovers() -> Image.Image:
    def draw(d: ImageDraw.ImageDraw) -> None:
        for x, y in ((4, 10), (11, 7), (18, 11), (25, 6)):
            d.line((x, y + 2, x, y + 6), fill=(44, 91, 43, 255), width=1)
            for ox, oy in ((-1, 0), (1, 0), (0, -1)):
                d.ellipse((x + ox - 1, y + oy - 1, x + ox + 1, y + oy + 1), fill=(83, 141, 65, 255))
    return _pixel_asset(30, 16, draw)


def _pebbles() -> Image.Image:
    def draw(d: ImageDraw.ImageDraw) -> None:
        for idx, (x, y, w) in enumerate(((3, 9, 5), (11, 5, 4), (18, 10, 6), (26, 7, 4))):
            dark = (68, 70, 66, 255)
            mid = (106, 108, 99, 255)
            hi = (146, 146, 130, 255)
            d.ellipse((x, y, x + w, y + max(2, w // 2)), fill=dark)
            d.line((x + 1, y, x + w - 1, y), fill=mid)
            if idx % 2 == 0:
                d.point((x + 1, y), fill=hi)
    return _pixel_asset(32, 14, draw)


def main() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    variants = {
        "bush_green.png": _cluster_bush(PAL_GREEN),
        "bush_berry.png": _cluster_bush(PAL_GREEN, (184, 46, 58)),
        "bush_swamp.png": _cluster_bush(PAL_SWAMP),
        "bush_snow.png": _cluster_bush(PAL_SNOW),
        "clutter_fallen_leaves.png": _fallen_leaves(),
        "clutter_branch.png": _branch(),
        "clutter_mushrooms.png": _mushrooms(),
        # Paletnya mengikuti keluarga tree_big_* agar semak tidak terlihat
        # berasal dari tileset lain saat diletakkan di bawah pepohonan.
        "clutter_thick_grass.png": _thick_grass(((27, 48, 34, 255), (40, 68, 44, 255), (58, 94, 54, 255), (80, 122, 66, 255), (108, 150, 80, 255))),
        "clutter_thick_grass_dark.png": _thick_grass(((19, 33, 25, 255), (28, 45, 31, 255), (40, 62, 39, 255), (55, 80, 47, 255), (74, 101, 57, 255))),
        "clutter_thick_grass_dry.png": _thick_grass(((42, 57, 35, 255), (58, 80, 44, 255), (82, 108, 54, 255), (108, 138, 66, 255), (138, 168, 82, 255))),
        "clutter_clovers.png": _clovers(),
        "clutter_pebbles.png": _pebbles(),
    }
    for name, image in variants.items():
        path = OUT / name
        image.save(path)
        print(f"Saved {path.relative_to(ROOT)} {image.size}")


if __name__ == "__main__":
    main()

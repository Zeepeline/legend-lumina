#!/usr/bin/env python3
"""Ubah sumber Ember Slime pilihan pemilik menjadi atlas piksel bersih."""

from __future__ import annotations

from collections import Counter, deque
from pathlib import Path

from PIL import Image, ImageDraw


ROOT: Path = Path(__file__).resolve().parents[1]
SOURCE: Path = ROOT / "tools" / "ember_slime" / "ember_slime_source.png"
PREVIEW_DIR: Path = ROOT / "docs" / "previews"
GAME_ASSET: Path = ROOT / "godot" / "assets" / "art" / "monsters" / "esh_ember_slime.png"
CELL: int = 24
SOURCE_CELL: int = 120
BLOCK: int = SOURCE_CELL // CELL
COLS: int = 6
ROWS: int = 11

TRANSPARENT: tuple[int, int, int, int] = (0, 0, 0, 0)
PALETTE: tuple[tuple[int, int, int, int], ...] = (
    (48, 18, 19, 255),
    (91, 24, 24, 255),
    (137, 35, 28, 255),
    (190, 48, 29, 255),
    (232, 75, 27, 255),
    (255, 117, 31, 255),
    (255, 174, 49, 255),
    (255, 219, 91, 255),
    (255, 241, 157, 255),
    (92, 84, 86, 255),
    (151, 139, 137, 255),
    (210, 197, 190, 255),
)

ROW_SPECS: tuple[tuple[str, int, tuple[int, ...]], ...] = (
    ("Idle", 0, (166, 338, 510, 682)),
    ("Hop / Move", 120, (166, 338, 510, 682)),
    ("Turn", 240, (166, 338)),
    ("Hurt", 360, (166, 338)),
    ("Enraged / Charge", 480, (166, 338, 510, 682)),
    ("Tackle / Jump Attack", 600, (166, 338, 510, 682, 854, 1032)),
    ("Shoot", 720, (166, 338, 510, 682, 854)),
    ("Burst / AoE", 830, (166, 338, 510, 682, 854, 1032)),
    ("Death", 950, (166, 338, 510, 682, 854)),
    ("Projectile: Fire Orb", 1070, (166, 338, 510, 682)),
    ("Effects", 1193, (166, 338, 510, 682, 854)),
)


def nearest_palette(red: int, green: int, blue: int) -> tuple[int, int, int, int]:
    return min(
        PALETTE,
        key=lambda color: (color[0] - red) ** 2 + (color[1] - green) ** 2 + (color[2] - blue) ** 2,
    )


def majority_downscale(crop: Image.Image) -> Image.Image:
    source: Image.Image = crop.convert("RGBA")
    output: Image.Image = Image.new("RGBA", (CELL, CELL), TRANSPARENT)
    for out_y in range(CELL):
        for out_x in range(CELL):
            colors: Counter[tuple[int, int, int, int]] = Counter()
            for in_y in range(out_y * BLOCK, (out_y + 1) * BLOCK):
                for in_x in range(out_x * BLOCK, (out_x + 1) * BLOCK):
                    red, green, blue, alpha = source.getpixel((in_x, in_y))
                    if alpha < 210:
                        continue
                    colors[nearest_palette(red, green, blue)] += 1
            if sum(colors.values()) >= 7:
                output.putpixel((out_x, out_y), colors.most_common(1)[0][0])
    remove_dark_speckles(output)
    return output


def remove_dark_speckles(image: Image.Image) -> None:
    visited: set[tuple[int, int]] = set()
    for start_y in range(CELL):
        for start_x in range(CELL):
            if (start_x, start_y) in visited or image.getpixel((start_x, start_y))[3] == 0:
                continue
            queue: deque[tuple[int, int]] = deque([(start_x, start_y)])
            component: list[tuple[int, int]] = []
            visited.add((start_x, start_y))
            while queue:
                x, y = queue.popleft()
                component.append((x, y))
                for nx, ny in ((x - 1, y), (x + 1, y), (x, y - 1), (x, y + 1)):
                    if not (0 <= nx < CELL and 0 <= ny < CELL):
                        continue
                    if (nx, ny) in visited or image.getpixel((nx, ny))[3] == 0:
                        continue
                    visited.add((nx, ny))
                    queue.append((nx, ny))
            if len(component) > 2:
                continue
            brightest: int = max(sum(image.getpixel(point)[:3]) for point in component)
            if brightest < 540:
                for point in component:
                    image.putpixel(point, TRANSPARENT)


def crop_frame(source: Image.Image, center_x: int, top_y: int) -> Image.Image:
    left: int = center_x - SOURCE_CELL // 2
    crop: Image.Image = source.crop((left, top_y, left + SOURCE_CELL, top_y + SOURCE_CELL))
    return majority_downscale(crop)


def build_rows(source: Image.Image) -> list[tuple[str, list[Image.Image]]]:
    rows: list[tuple[str, list[Image.Image]]] = []
    for name, top_y, centers in ROW_SPECS:
        rows.append((name, [crop_frame(source, center_x, top_y) for center_x in centers]))
    return rows


def build_sheet(rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    sheet: Image.Image = Image.new("RGBA", (COLS * CELL, ROWS * CELL), TRANSPARENT)
    for row_index, (_, frames) in enumerate(rows):
        for col_index, frame in enumerate(frames):
            sheet.alpha_composite(frame, (col_index * CELL, row_index * CELL))
    return sheet


def build_breakdown(rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    scale: int = 4
    label_width: int = 160
    row_height: int = CELL * scale + 12
    canvas: Image.Image = Image.new(
        "RGBA",
        (label_width + COLS * CELL * scale + 20, ROWS * row_height + 20),
        (31, 27, 32, 255),
    )
    draw: ImageDraw.ImageDraw = ImageDraw.Draw(canvas)
    for row_index, (name, frames) in enumerate(rows):
        y: int = 10 + row_index * row_height
        draw.text((10, y + 38), name, fill=(242, 226, 191, 255))
        for col_index, frame in enumerate(frames):
            enlarged: Image.Image = frame.resize((CELL * scale, CELL * scale), Image.Resampling.NEAREST)
            canvas.alpha_composite(enlarged, (label_width + col_index * CELL * scale, y))
    return canvas


def build_comparison(source: Image.Image, rows: list[tuple[str, list[Image.Image]]]) -> Image.Image:
    source_idle: Image.Image = source.crop((106, 0, 226, 120))
    clean_idle: Image.Image = rows[0][1][0].resize((120, 120), Image.Resampling.NEAREST)
    canvas: Image.Image = Image.new("RGBA", (300, 160), (31, 27, 32, 255))
    canvas.alpha_composite(source_idle, (15, 10))
    canvas.alpha_composite(clean_idle, (165, 10))
    draw: ImageDraw.ImageDraw = ImageDraw.Draw(canvas)
    draw.text((44, 138), "Sumber terpilih", fill=(242, 226, 191, 255))
    draw.text((194, 138), "Atlas bersih", fill=(242, 226, 191, 255))
    return canvas


def build_gif(rows: list[tuple[str, list[Image.Image]]]) -> list[Image.Image]:
    scale: int = 4
    chosen_indexes: tuple[int, ...] = (0, 1, 4, 5, 6, 7, 8, 9)
    chosen: list[tuple[str, list[Image.Image]]] = [rows[index] for index in chosen_indexes]
    max_len: int = max(len(frames) for _, frames in chosen)
    gif_frames: list[Image.Image] = []
    for tick in range(max_len * 2):
        canvas: Image.Image = Image.new("RGBA", (4 * 120, 2 * 120), (31, 27, 32, 255))
        draw: ImageDraw.ImageDraw = ImageDraw.Draw(canvas)
        for index, (name, frames) in enumerate(chosen):
            frame: Image.Image = frames[tick % len(frames)]
            x: int = index % 4 * 120
            y: int = index // 4 * 120
            enlarged: Image.Image = frame.resize((CELL * scale, CELL * scale), Image.Resampling.NEAREST)
            canvas.alpha_composite(enlarged, (x + 12, y + 2))
            draw.text((x + 4, y + 102), name, fill=(242, 226, 191, 255))
        gif_frames.append(canvas.convert("P", palette=Image.Palette.ADAPTIVE))
    return gif_frames


def validate(sheet: Image.Image, rows: list[tuple[str, list[Image.Image]]]) -> None:
    assert sheet.size == (COLS * CELL, ROWS * CELL)
    assert sum(len(frames) for _, frames in rows) == 47
    pixels: list[tuple[int, int, int, int]] = list(sheet.get_flattened_data())
    alphas: set[int] = {pixel[3] for pixel in pixels}
    assert alphas <= {0, 255}, alphas
    used_colors: set[tuple[int, int, int, int]] = {pixel for pixel in pixels if pixel[3] > 0}
    assert used_colors <= set(PALETTE)


def main() -> None:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    GAME_ASSET.parent.mkdir(parents=True, exist_ok=True)
    source: Image.Image = Image.open(SOURCE).convert("RGBA")
    rows: list[tuple[str, list[Image.Image]]] = build_rows(source)
    sheet: Image.Image = build_sheet(rows)
    validate(sheet, rows)
    sheet.save(PREVIEW_DIR / "ember_slime_sheet_preview.png")
    sheet.save(GAME_ASSET)
    build_breakdown(rows).save(PREVIEW_DIR / "ember_slime_breakdown.png")
    build_comparison(source, rows).save(PREVIEW_DIR / "ember_slime_source_comparison.png")
    gif_frames: list[Image.Image] = build_gif(rows)
    gif_frames[0].save(
        PREVIEW_DIR / "ember_slime_preview.gif",
        save_all=True,
        append_images=gif_frames[1:],
        duration=110,
        loop=0,
        disposal=2,
    )
    print(f"Atlas bersih: {sheet.width}x{sheet.height}, 47 frame, alpha biner")


if __name__ == "__main__":
    main()

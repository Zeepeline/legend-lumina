from pathlib import Path

from PIL import Image


ROOT: Path = Path("godot/assets/art/props")
OUTPUT: Path = ROOT / "sp_city_props_basic.png"
WATER_SOURCE: Path = Path("tools/city_assets/source/water_props_ai.png")
SMALL_PROPS_SOURCE: Path = Path("tools/city_assets/source/small_props_4x4_ai.png")
MARKET_PROPS_SOURCE: Path = Path("tools/city_assets/source/market_props_4x4_ai.png")
CELL_SIZE: int = 64
COLUMNS: int = 4
ROWS: int = 11

ASSETS: list[tuple[int, int, Path]] = [
    (0, 0, ROOT / "shop_signs/sp_sign_inn.png"),
    (1, 0, ROOT / "shop_signs/sp_sign_blacksmith.png"),
    (2, 0, ROOT / "shop_signs/sp_sign_food.png"),
    (3, 0, ROOT / "shop_signs/sp_sign_general.png"),
    (0, 1, ROOT / "baskets/sp_basket_empty.png"),
    (1, 1, ROOT / "baskets/sp_basket_vegetables.png"),
    (2, 1, ROOT / "baskets/sp_basket_bread.png"),
    (0, 2, ROOT / "sacks/sp_sack_closed.png"),
    (1, 2, ROOT / "sacks/sp_sack_stack.png"),
    (2, 2, ROOT / "sacks/sp_sack_open_grain.png"),
]


def place_asset(sheet: Image.Image, column: int, row: int, path: Path) -> None:
    source: Image.Image = Image.open(path).convert("RGBA")
    bbox: tuple[int, int, int, int] | None = source.getchannel("A").getbbox()
    if bbox is None:
        raise RuntimeError(f"Aset kosong: {path}")
    source = source.crop(bbox)
    x: int = column * CELL_SIZE + (CELL_SIZE - source.width) // 2
    y: int = row * CELL_SIZE + CELL_SIZE - source.height - 3
    sheet.alpha_composite(source, (x, y))


def place_generated_half(
    sheet: Image.Image,
    column: int,
    row: int,
    source: Image.Image,
    half_index: int,
    target: tuple[int, int],
) -> None:
    half_width: int = source.width // 2
    left: int = half_index * half_width
    right: int = source.width if half_index == 1 else left + half_width
    prop: Image.Image = source.crop((left, 0, right, source.height))
    alpha: Image.Image = prop.getchannel("A").point(
        lambda value: 255 if value >= 192 else 0
    )
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError("Sel tong air kosong")
    prop.putalpha(alpha)
    prop = prop.crop(bbox)
    scale: float = min(
        float(target[0]) / float(prop.width),
        float(target[1]) / float(prop.height),
    )
    size: tuple[int, int] = (
        max(1, round(float(prop.width) * scale)),
        max(1, round(float(prop.height) * scale)),
    )
    prop = prop.resize(size, Image.Resampling.NEAREST)
    clean_alpha: Image.Image = prop.getchannel("A").point(
        lambda value: 255 if value >= 128 else 0
    )
    rgb: Image.Image = prop.convert("RGB").quantize(
        colors=20,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    prop = Image.merge("RGBA", (*rgb.split(), clean_alpha))
    x: int = column * CELL_SIZE + (CELL_SIZE - prop.width) // 2
    y: int = row * CELL_SIZE + CELL_SIZE - prop.height - 3
    sheet.alpha_composite(prop, (x, y))


def place_generated_grid_cell(
    sheet: Image.Image,
    column: int,
    row: int,
    source: Image.Image,
    source_column: int,
    source_row: int,
    target: tuple[int, int],
) -> None:
    source_cell_width: int = source.width // 4
    source_cell_height: int = source.height // 4
    left: int = source_column * source_cell_width
    top: int = source_row * source_cell_height
    right: int = source.width if source_column == 3 else left + source_cell_width
    bottom: int = source.height if source_row == 3 else top + source_cell_height
    prop: Image.Image = source.crop((left, top, right, bottom))
    alpha: Image.Image = prop.getchannel("A").point(
        lambda value: 255 if value >= 192 else 0
    )
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError(f"Sel properti kecil kosong: {source_column}, {source_row}")
    prop.putalpha(alpha)
    prop = prop.crop(bbox)
    scale: float = min(
        float(target[0]) / float(prop.width),
        float(target[1]) / float(prop.height),
    )
    size: tuple[int, int] = (
        max(1, round(float(prop.width) * scale)),
        max(1, round(float(prop.height) * scale)),
    )
    prop = prop.resize(size, Image.Resampling.NEAREST)
    clean_alpha: Image.Image = prop.getchannel("A").point(
        lambda value: 255 if value >= 128 else 0
    )
    rgb: Image.Image = prop.convert("RGB").quantize(
        colors=24,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    prop = Image.merge("RGBA", (*rgb.split(), clean_alpha))
    x: int = column * CELL_SIZE + (CELL_SIZE - prop.width) // 2
    y: int = row * CELL_SIZE + CELL_SIZE - prop.height - 3
    sheet.alpha_composite(prop, (x, y))


def main() -> None:
    sheet: Image.Image = Image.new(
        "RGBA",
        (COLUMNS * CELL_SIZE, ROWS * CELL_SIZE),
        (0, 0, 0, 0),
    )
    for column, row, path in ASSETS:
        place_asset(sheet, column, row, path)
    water_source: Image.Image = Image.open(WATER_SOURCE).convert("RGBA")
    place_generated_half(sheet, 3, 1, water_source, 0, (36, 42))
    place_generated_half(sheet, 3, 2, water_source, 1, (48, 42))
    small_props_source: Image.Image = Image.open(SMALL_PROPS_SOURCE).convert("RGBA")
    targets: list[tuple[int, int]] = [
        (44, 28), (44, 28), (44, 28), (44, 28),
        (40, 28), (40, 36), (42, 34), (44, 28),
        (42, 38), (34, 38), (30, 34), (38, 42),
        (36, 34), (38, 36), (36, 42), (30, 42),
    ]
    for source_row in range(4):
        for source_column in range(4):
            target_index: int = source_row * 4 + source_column
            place_generated_grid_cell(
                sheet,
                source_column,
                source_row + 3,
                small_props_source,
                source_column,
                source_row,
                targets[target_index],
            )
    market_props_source: Image.Image = Image.open(MARKET_PROPS_SOURCE).convert("RGBA")
    market_targets: list[tuple[int, int]] = [
        (44, 32), (44, 32), (44, 32), (44, 32),
        (38, 40), (38, 38), (38, 38), (44, 40),
        (40, 40), (42, 32), (38, 36), (38, 34),
        (42, 36), (42, 36), (38, 40), (44, 44),
    ]
    for source_row in range(4):
        for source_column in range(4):
            target_index: int = source_row * 4 + source_column
            place_generated_grid_cell(
                sheet,
                source_column,
                source_row + 7,
                market_props_source,
                source_column,
                source_row,
                market_targets[target_index],
            )
    sheet.save(OUTPUT, optimize=True)


if __name__ == "__main__":
    main()

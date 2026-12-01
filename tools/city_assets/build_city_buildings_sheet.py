from pathlib import Path

from PIL import Image


BASIC_SOURCE: Path = Path("tools/city_assets/source/city_buildings_basic_2x2_ai_v2.png")
BASIC_OUTPUT: Path = Path("godot/assets/art/buildings/sp_city_buildings_basic.png")
SERVICES_SOURCE: Path = Path("tools/city_assets/source/city_buildings_services_2x2_ai.png")
SERVICES_OUTPUT: Path = Path("godot/assets/art/buildings/sp_city_buildings_services.png")
ACADEMY_SOURCE: Path = Path("tools/city_assets/source/city_academy_kit_2x2_ai.png")
ACADEMY_OUTPUT: Path = Path("godot/assets/art/buildings/sp_city_academy_kit.png")
CELL_SIZE: int = 192
ACADEMY_CELL_SIZE: int = 288
BASIC_TARGETS: list[tuple[int, int]] = [
    (160, 184),
    (164, 174),
    (180, 164),
    (180, 164),
]
SERVICES_TARGETS: list[tuple[int, int]] = [
    (166, 184),
    (164, 174),
    (164, 174),
    (180, 164),
]
ACADEMY_TARGETS: list[tuple[int, int]] = [
    (278, 244),
    (276, 224),
    (250, 220),
    (260, 220),
]


def keep_largest_alpha_component(alpha: Image.Image) -> Image.Image:
    width: int = alpha.width
    height: int = alpha.height
    pixels = alpha.load()
    visited: set[tuple[int, int]] = set()
    largest: list[tuple[int, int]] = []
    for y in range(height):
        for x in range(width):
            if pixels[x, y] == 0 or (x, y) in visited:
                continue
            stack: list[tuple[int, int]] = [(x, y)]
            visited.add((x, y))
            component: list[tuple[int, int]] = []
            while stack:
                current_x, current_y = stack.pop()
                component.append((current_x, current_y))
                for next_x, next_y in (
                    (current_x - 1, current_y),
                    (current_x + 1, current_y),
                    (current_x, current_y - 1),
                    (current_x, current_y + 1),
                ):
                    point: tuple[int, int] = (next_x, next_y)
                    if (
                        0 <= next_x < width
                        and 0 <= next_y < height
                        and point not in visited
                        and pixels[next_x, next_y] != 0
                    ):
                        visited.add(point)
                        stack.append(point)
            if len(component) > len(largest):
                largest = component
    clean: Image.Image = Image.new("L", alpha.size, 0)
    clean_pixels = clean.load()
    for x, y in largest:
        clean_pixels[x, y] = 255
    return clean


def clean_building(
    source: Image.Image,
    source_column: int,
    source_row: int,
    target: tuple[int, int],
) -> Image.Image:
    source_cell_width: int = source.width // 2
    source_cell_height: int = source.height // 2
    left: int = source_column * source_cell_width
    top: int = source_row * source_cell_height
    right: int = source.width if source_column == 1 else left + source_cell_width
    bottom: int = source.height if source_row == 1 else top + source_cell_height
    building: Image.Image = source.crop((left, top, right, bottom))

    alpha: Image.Image = building.getchannel("A").point(
        lambda value: 255 if value >= 192 else 0
    )
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError(f"Sel bangunan kosong: {source_column}, {source_row}")
    building.putalpha(alpha)
    building = building.crop(bbox)

    scale: float = min(
        float(target[0]) / float(building.width),
        float(target[1]) / float(building.height),
    )
    size: tuple[int, int] = (
        max(1, round(float(building.width) * scale)),
        max(1, round(float(building.height) * scale)),
    )
    building = building.resize(size, Image.Resampling.NEAREST)
    clean_alpha: Image.Image = building.getchannel("A").point(
        lambda value: 255 if value >= 128 else 0
    )
    clean_alpha = keep_largest_alpha_component(clean_alpha)
    rgb: Image.Image = building.convert("RGB").quantize(
        colors=48,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    return Image.merge("RGBA", (*rgb.split(), clean_alpha))


def build_sheet(
    source_path: Path,
    output_path: Path,
    targets: list[tuple[int, int]],
    cell_size: int,
) -> None:
    source: Image.Image = Image.open(source_path).convert("RGBA")
    sheet: Image.Image = Image.new(
        "RGBA", (cell_size * 2, cell_size * 2), (0, 0, 0, 0)
    )
    for source_row in range(2):
        for source_column in range(2):
            index: int = source_row * 2 + source_column
            building: Image.Image = clean_building(
                source,
                source_column,
                source_row,
                targets[index],
            )
            x: int = source_column * cell_size + (cell_size - building.width) // 2
            y: int = source_row * cell_size + cell_size - building.height - 4
            sheet.alpha_composite(building, (x, y))
    sheet.save(output_path, optimize=True)


def main() -> None:
    build_sheet(BASIC_SOURCE, BASIC_OUTPUT, BASIC_TARGETS, CELL_SIZE)
    build_sheet(SERVICES_SOURCE, SERVICES_OUTPUT, SERVICES_TARGETS, CELL_SIZE)
    build_sheet(ACADEMY_SOURCE, ACADEMY_OUTPUT, ACADEMY_TARGETS, ACADEMY_CELL_SIZE)


if __name__ == "__main__":
    main()

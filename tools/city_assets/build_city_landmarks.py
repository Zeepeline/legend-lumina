from pathlib import Path

from PIL import Image


FOUNTAIN_SOURCE: Path = Path("tools/city_assets/source/city_landmark_fountain_ai.png")
FOUNTAIN_OUTPUT: Path = Path("godot/assets/art/buildings/sp_city_landmark_fountain.png")
FLOWER_FOUNTAIN_SOURCE: Path = Path(
    "tools/city_assets/source/city_landmark_fountain_flowers_ai.png"
)
FLOWER_FOUNTAIN_OUTPUT: Path = Path(
    "godot/assets/art/buildings/sp_city_landmark_fountain_flowers.png"
)
FLOWER_FOUNTAIN_ANIM_OUTPUT: Path = Path(
    "godot/assets/art/buildings/sp_city_landmark_fountain_flowers_anim.png"
)
CELL_SIZE: int = 192
TARGET_SIZE: tuple[int, int] = (174, 174)
FLOWER_TARGET_SIZE: tuple[int, int] = (184, 184)


def clean_landmark(source_path: Path, target: tuple[int, int]) -> Image.Image:
    source: Image.Image = Image.open(source_path).convert("RGBA")
    alpha: Image.Image = source.getchannel("A").point(
        lambda value: 255 if value >= 192 else 0
    )
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError(f"Landmark kosong: {source_path}")
    source.putalpha(alpha)
    source = source.crop(bbox)

    scale: float = min(
        float(target[0]) / float(source.width),
        float(target[1]) / float(source.height),
    )
    size: tuple[int, int] = (
        max(1, round(float(source.width) * scale)),
        max(1, round(float(source.height) * scale)),
    )
    source = source.resize(size, Image.Resampling.NEAREST)
    clean_alpha: Image.Image = source.getchannel("A").point(
        lambda value: 255 if value >= 128 else 0
    )
    rgb: Image.Image = source.convert("RGB").quantize(
        colors=40,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    return Image.merge("RGBA", (*rgb.split(), clean_alpha))


def place_on_canvas(landmark: Image.Image) -> Image.Image:
    canvas: Image.Image = Image.new("RGBA", (CELL_SIZE, CELL_SIZE), (0, 0, 0, 0))
    x: int = (CELL_SIZE - landmark.width) // 2
    y: int = CELL_SIZE - landmark.height - 4
    canvas.alpha_composite(landmark, (x, y))
    return canvas


def is_water_pixel(red: int, green: int, blue: int, alpha: int) -> bool:
    if alpha == 0:
        return False
    maximum: int = max(red, green, blue)
    minimum: int = min(red, green, blue)
    saturation: float = 0.0 if maximum == 0 else float(maximum - minimum) / float(maximum)
    return (
        blue >= 105
        and green >= 75
        and blue > red * 1.18
        and saturation >= 0.28
        and maximum >= 125
    )


def animate_water(source: Image.Image) -> Image.Image:
    sheet: Image.Image = Image.new(
        "RGBA", (CELL_SIZE * 4, CELL_SIZE), (0, 0, 0, 0)
    )
    for frame_index in range(4):
        frame: Image.Image = source.copy()
        pixels = frame.load()
        for y in range(CELL_SIZE):
            for x in range(CELL_SIZE):
                red, green, blue, alpha = pixels[x, y]
                if not is_water_pixel(red, green, blue, alpha):
                    continue
                phase: int = (x + y * 2 + frame_index * 2) % 8
                if phase in (0, 1):
                    red = min(255, red + 18)
                    green = min(255, green + 24)
                    blue = min(255, blue + 28)
                elif phase in (4, 5):
                    red = max(0, red - 8)
                    green = max(0, green - 10)
                    blue = max(0, blue - 6)
                pixels[x, y] = (red, green, blue, alpha)
        sheet.alpha_composite(frame, (frame_index * CELL_SIZE, 0))
    return sheet


def main() -> None:
    fountain: Image.Image = clean_landmark(FOUNTAIN_SOURCE, TARGET_SIZE)
    place_on_canvas(fountain).save(FOUNTAIN_OUTPUT, optimize=True)

    flower_fountain: Image.Image = clean_landmark(
        FLOWER_FOUNTAIN_SOURCE, FLOWER_TARGET_SIZE
    )
    flower_canvas: Image.Image = place_on_canvas(flower_fountain)
    flower_canvas.save(FLOWER_FOUNTAIN_OUTPUT, optimize=True)
    animate_water(flower_canvas).save(FLOWER_FOUNTAIN_ANIM_OUTPUT, optimize=True)


if __name__ == "__main__":
    main()

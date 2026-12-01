from pathlib import Path

from PIL import Image


SOURCE: Path = Path("tools/city_assets/source/shop_signs_ai.png")
OUTPUT: Path = Path("godot/assets/art/props/shop_signs")
CELL_SIZE: int = 64


def clean_sign(source: Image.Image, quadrant: tuple[int, int, int, int]) -> Image.Image:
    crop: Image.Image = source.crop(quadrant)
    alpha: Image.Image = crop.getchannel("A")
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError("Kuadran papan tidak berisi gambar")

    crop = crop.crop(bbox)
    scale: float = min(58.0 / float(crop.width), 58.0 / float(crop.height))
    size: tuple[int, int] = (
        max(1, round(float(crop.width) * scale)),
        max(1, round(float(crop.height) * scale)),
    )
    crop = crop.resize(size, Image.Resampling.NEAREST)

    clean_alpha: Image.Image = crop.getchannel("A").point(
        lambda value: 255 if value >= 128 else 0
    )
    rgb: Image.Image = crop.convert("RGB").quantize(
        colors=28,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    result: Image.Image = Image.merge("RGBA", (*rgb.split(), clean_alpha))

    canvas: Image.Image = Image.new("RGBA", (CELL_SIZE, CELL_SIZE), (0, 0, 0, 0))
    x: int = (CELL_SIZE - result.width) // 2
    y: int = CELL_SIZE - result.height - 3
    canvas.alpha_composite(result, (x, y))
    return canvas


def main() -> None:
    source: Image.Image = Image.open(SOURCE).convert("RGBA")
    width: int = source.width
    height: int = source.height
    half_width: int = width // 2
    half_height: int = height // 2
    quadrants: list[tuple[int, int, int, int]] = [
        (0, 0, half_width, half_height),
        (half_width, 0, width, half_height),
        (0, half_height, half_width, height),
        (half_width, half_height, width, height),
    ]
    names: list[str] = ["inn", "blacksmith", "food", "general"]

    OUTPUT.mkdir(parents=True, exist_ok=True)
    sheet: Image.Image = Image.new(
        "RGBA", (CELL_SIZE * 2, CELL_SIZE * 2), (0, 0, 0, 0)
    )
    for index, (name, quadrant) in enumerate(zip(names, quadrants, strict=True)):
        sign: Image.Image = clean_sign(source, quadrant)
        sign.save(OUTPUT / f"sp_sign_{name}.png", optimize=True)
        sheet.alpha_composite(
            sign,
            ((index % 2) * CELL_SIZE, (index // 2) * CELL_SIZE),
        )
    sheet.save(OUTPUT / "sp_shop_signs.png", optimize=True)


if __name__ == "__main__":
    main()

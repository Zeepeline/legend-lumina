from pathlib import Path

from PIL import Image


SOURCE: Path = Path("tools/city_assets/source/baskets")
OUTPUT: Path = Path("godot/assets/art/props/baskets")
CELL_SIZE: int = 32
MAX_OBJECT_SIZE: int = 28


def clean_basket(path: Path) -> Image.Image:
    source: Image.Image = Image.open(path).convert("RGBA")
    alpha: Image.Image = source.getchannel("A").point(
        lambda value: 255 if value >= 192 else 0
    )
    bbox: tuple[int, int, int, int] | None = alpha.getbbox()
    if bbox is None:
        raise RuntimeError(f"Aset kosong: {path}")

    source.putalpha(alpha)
    source = source.crop(bbox)
    scale: float = min(
        float(MAX_OBJECT_SIZE) / float(source.width),
        float(MAX_OBJECT_SIZE) / float(source.height),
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
        colors=20,
        method=Image.Quantize.FASTOCTREE,
        dither=Image.Dither.NONE,
    ).convert("RGB")
    result: Image.Image = Image.merge("RGBA", (*rgb.split(), clean_alpha))

    canvas: Image.Image = Image.new("RGBA", (CELL_SIZE, CELL_SIZE), (0, 0, 0, 0))
    x: int = (CELL_SIZE - result.width) // 2
    y: int = CELL_SIZE - result.height - 2
    canvas.alpha_composite(result, (x, y))
    return canvas


def main() -> None:
    names: list[str] = ["empty", "vegetables", "bread"]
    OUTPUT.mkdir(parents=True, exist_ok=True)
    sheet: Image.Image = Image.new(
        "RGBA", (CELL_SIZE * len(names), CELL_SIZE), (0, 0, 0, 0)
    )
    for index, name in enumerate(names):
        basket: Image.Image = clean_basket(SOURCE / f"basket_{name}_ai.png")
        basket.save(OUTPUT / f"sp_basket_{name}.png", optimize=True)
        sheet.alpha_composite(basket, (index * CELL_SIZE, 0))
    sheet.save(OUTPUT / "sp_baskets.png", optimize=True)


if __name__ == "__main__":
    main()

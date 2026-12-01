from pathlib import Path

from PIL import Image


SOURCE: Path = Path("tools/city_assets/source/sacks")
OUTPUT: Path = Path("godot/assets/art/props/sacks")
CELL_SIZE: int = 48
TARGET_BOXES: dict[str, tuple[int, int]] = {
    "closed": (26, 30),
    "stack": (42, 38),
    "open_grain": (28, 32),
}


def clean_sack(path: Path, target: tuple[int, int]) -> Image.Image:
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
        colors=20,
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
    names: list[str] = ["closed", "stack", "open_grain"]
    OUTPUT.mkdir(parents=True, exist_ok=True)
    sheet: Image.Image = Image.new(
        "RGBA", (CELL_SIZE * len(names), CELL_SIZE), (0, 0, 0, 0)
    )
    for index, name in enumerate(names):
        sack: Image.Image = clean_sack(
            SOURCE / f"sack_{name}_ai.png", TARGET_BOXES[name]
        )
        sack.save(OUTPUT / f"sp_sack_{name}.png", optimize=True)
        sheet.alpha_composite(sack, (index * CELL_SIZE, 0))
    sheet.save(OUTPUT / "sp_sacks.png", optimize=True)


if __name__ == "__main__":
    main()

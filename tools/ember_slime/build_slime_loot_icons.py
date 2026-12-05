#!/usr/bin/env python3
"""Membuat 3 ikon item 14x14 px untuk ekosistem drop Slime Bara (Ember Slime):
  1) ic_item_ember_gel.png      — Gel Bara (gumpalan lendir jingga-merah berpendar hangat)
  2) ic_item_ember_core.png     — Inti Bara (kristal inti magma oktagonal bersinar)
  3) ic_item_fire_blade_oil.png — Minyak Bilah Api (botol kaca bundar bersumbat kayu berisi bara)

Seluruh piksel mematuhi docs/ART_BIBLE.md & palet hangat Ember Slime (0 piksel #000000,
cahaya dari kiri-atas, outline berwarna gelap 1 px).
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image

ROOT = Path(__file__).resolve().parents[2]
UI_DIR = ROOT / "godot/assets/art/ui"
PREVIEW_OUT = ROOT / "docs/previews/ember_loot_icons_preview.png"

# Palet selaras Ember Slime & Art Bible (0 #000000)
T = (0, 0, 0, 0)
O_RED = (48, 18, 19, 255)      # outline marun gelap hangat
D_RED = (137, 35, 28, 255)     # bayangan merah bara
M_RED = (198, 52, 29, 255)     # merah magma
ORANGE = (242, 96, 29, 255)    # jingga menyala
AMBER = (255, 168, 48, 255)    # kuning-emas hangat
GLOW = (255, 224, 102, 255)    # inti terang
SPARK = (255, 246, 184, 255)   # kilau putih-krem kiri-atas

O_GLASS = (38, 44, 62, 255)    # outline kaca biru-batu gelap
G_LIGHT = (214, 236, 248, 255) # pantulan kaca kiri
G_SHAD = (128, 154, 178, 255)  # tepi kaca kanan
O_WOOD = (62, 34, 24, 255)     # outline gabus kayu
WOOD = (168, 108, 62, 255)     # gabus kayu terang


def make_grid(rows: list[str], cmap: dict[str, tuple[int, int, int, int]]) -> Image.Image:
    im = Image.new("RGBA", (14, 14), T)
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            im.putpixel((x, y), cmap[ch])
    return im


def build_ember_gel() -> Image.Image:
    rows = [
        "......oo......",
        ".....oag..o...",
        "....oagao.s...",
        "....ogsaao....",
        "...oagsaaao...",
        "..oaggsrrrao..",
        "..oggaarrrdo..",
        ".oaggaarrrrdo.",
        ".ogaaarrrrrdo.",
        ".oarrrrrrddddo",
        ".ordddddddddo.",
        "..oooooooooo..",
        "..............",
        "..............",
    ]
    return make_grid(
        rows,
        {
            ".": T,
            "o": O_RED,
            "d": D_RED,
            "r": M_RED,
            "a": ORANGE,
            "g": AMBER,
            "s": SPARK,
        },
    )


def build_ember_core() -> Image.Image:
    rows = [
        ".....oooo.....",
        "....oaggao....",
        "...oagsggao...",
        "..oagssggrao..",
        ".oagsssgggrdo.",
        ".ogsswwssgrdo.",
        ".ogswwwwsgrdo.",
        ".ogsswwssrrdo.",
        ".oaggsggrrrdo.",
        "..oargrrrrdo..",
        "...ordddddo...",
        "....oooooo....",
        "..............",
        "..............",
    ]
    return make_grid(
        rows,
        {
            ".": T,
            "o": O_RED,
            "d": D_RED,
            "r": M_RED,
            "a": ORANGE,
            "g": AMBER,
            "s": GLOW,
            "w": SPARK,
        },
    )


def build_fire_blade_oil() -> Image.Image:
    rows = [
        ".....wwww.....",
        "....wccccw....",
        "....buuuub....",
        ".....bllb.....",
        "....bl..kb....",
        "...bl.ag.kb...",
        "..bl.agsa.kb..",
        "..blagsgga.kb.",
        "..blaagrrrakb.",
        "..blarrrrrdkb.",
        "...brddddddb..",
        "....bbbbbbb...",
        "..............",
        "..............",
    ]
    return make_grid(
        rows,
        {
            ".": T,
            "w": O_WOOD,
            "c": WOOD,
            "b": O_GLASS,
            "u": G_SHAD,
            "l": G_LIGHT,
            "k": G_SHAD,
            "o": O_RED,
            "d": D_RED,
            "r": M_RED,
            "a": ORANGE,
            "g": AMBER,
            "s": SPARK,
        },
    )


def verify_no_black(im: Image.Image, name: str) -> None:
    assert im.size == (14, 14), f"{name} bukan 14x14"
    for y in range(14):
        for x in range(14):
            r, g, b, a = im.getpixel((x, y))
            if a > 0:
                assert not (r == 0 and g == 0 and b == 0), f"{name} mengandung #000000 di ({x},{y})"


def main() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)
    PREVIEW_OUT.parent.mkdir(parents=True, exist_ok=True)

    icons = [
        ("ic_item_ember_gel.png", build_ember_gel()),
        ("ic_item_ember_core.png", build_ember_core()),
        ("ic_item_fire_blade_oil.png", build_fire_blade_oil()),
    ]
    sheet = Image.new("RGBA", (3 * 84 + 16, 100), (34, 29, 28, 255))
    for idx, (fname, im) in enumerate(icons):
        verify_no_black(im, fname)
        im.save(UI_DIR / fname)
        up = im.resize((56, 56), Image.Resampling.NEAREST)
        sheet.alpha_composite(up, (20 + idx * 84, 22))
    sheet.save(PREVIEW_OUT)
    print("3 ikon 14x14 tersimpan bersih (0 #000000):", [n for n, _ in icons])


if __name__ == "__main__":
    main()

#!/usr/bin/env python3
"""Gambar kecil untuk "Seminggu di Desa Lumina", diturunkan dari gambar yang sudah ada.

Hasil (assets/art/props/village_week/):
  fence_broken.png  pagar desa yang patah di tengah (ukuran sama dengan gpt_city_fence.png)
  porch_hole.png    teras gubuk yang jebol
  porch_patch.png   teras yang sudah ditambal papan
  trough_empty.png  bak pakan kosong (pasangan city_feed_trough.png)
  soup_pot.png      kuali sup panen

Jalankan dari folder godot/: python3 tools/gen_village_week_art.py
"""
from pathlib import Path

from PIL import Image

ART = Path(__file__).resolve().parent.parent / "assets/art"
OUT = ART / "props/village_week"
INK, DARK, MID, LIGHT, PALE = (44, 24, 20), (84, 50, 34), (150, 98, 58), (192, 136, 82), (224, 178, 120)


def load(path):
    return Image.open(ART / path).convert("RGBA")


def recolor(im, rule):
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if a:
                new = rule(r, g, b)
                if new:
                    px[x, y] = new + (a,)
    return im


def broken_fence():
    src = load("props/gpt_city_fence.png")
    w, h = src.size
    out = Image.new("RGBA", src.size)
    cut = w // 4
    for x in range(w):
        inset = min(x, w - 1 - x)
        for y in range(h):
            # Ujung palang dibuat bergerigi supaya terlihat patah, bukan terpotong.
            if inset < cut + (y * 7 % 5) - 2:
                out.putpixel((x, y), src.getpixel((x, y)))
    plank = src.crop((cut, h // 3, w - cut, h // 3 + 5)).rotate(14, expand=True, resample=Image.NEAREST)
    out.alpha_composite(plank, (w // 2 - plank.width // 2, h - plank.height))
    return out


def porch(patched):
    im = Image.new("RGBA", (20, 16))
    for x in range(20):
        for y in range(16):
            if patched:
                board = (y - 1) // 5
                edge = (y - 1) % 5 == 4 or x in (0, 19) or y in (0, 15)
                top = (y - 1) % 5 == 0
                col = INK if edge else PALE if top else LIGHT if (x + board * 5) % 9 else MID
                im.putpixel((x, y), col + (255,))
            else:
                jag = (x * 5 % 4) + 1
                if jag <= y < 16 - (x * 3 % 4) and 1 <= x <= 18:
                    rim = y in (jag, 15 - (x * 3 % 4)) or x in (1, 18)
                    im.putpixel((x, y), (DARK if rim else (26, 16, 18)) + (255,))
    if patched:
        for board in range(3):
            for x in (3, 16):
                im.putpixel((x, 3 + board * 5), INK + (255,))
    else:
        for i in range(9):
            im.putpixel((5 + i, 4 + i), MID + (255,))
            im.putpixel((5 + i, 5 + i), DARK + (255,))
    return im


def main():
    OUT.mkdir(parents=True, exist_ok=True)
    broken_fence().save(OUT / "fence_broken.png")
    porch(False).save(OUT / "porch_hole.png")
    porch(True).save(OUT / "porch_patch.png")

    trough = load("props/city/city_feed_trough.png")
    inner = trough.crop((8, 4, 38, 12))
    recolor(inner, lambda r, g, b: (70, 42, 30) if r > 130 and g > 80 and b < 80 else None)
    trough.paste(inner, (8, 4))
    trough.save(OUT / "trough_empty.png")

    def soup(r, g, b):
        # Cairan hijau rawa menjadi kuah panen jingga keemasan.
        if g > r + 25 and g > 90 and b > 70:
            t = g / 255
            return (min(255, int(255 * t + 20)), int(165 * t), int(60 * t))
        return None

    recolor(load("swamp/swamp_cauldron_camp.png"), soup).save(OUT / "soup_pot.png")


if __name__ == "__main__":
    main()

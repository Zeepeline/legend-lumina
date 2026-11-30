#!/usr/bin/env python3
"""Generate cohesive pixel-art placeholder assets for the new Lumina City layout."""
from pathlib import Path
from PIL import Image, ImageDraw
import random

ROOT = Path(__file__).resolve().parent.parent
ART_BLDG = ROOT / "godot/assets/art/buildings"
ART_PROP = ROOT / "godot/assets/art/props"
ART_NAT = ROOT / "godot/assets/art/nature"

OUTLINE = (24, 20, 28, 255)


def add_outline(im: Image.Image, color=OUTLINE) -> Image.Image:
    w, h = im.size
    src = im.load()
    out = im.copy()
    dst = out.load()
    for y in range(h):
        for x in range(w):
            if src[x, y][3] == 0:
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and src[nx, ny][3] > 0:
                        dst[x, y] = color
                        break
    return out


def new_img(w: int, h: int):
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    return im, ImageDraw.Draw(im)


def draw_shadow(d: ImageDraw.ImageDraw, box):
    d.ellipse(box, fill=(20, 18, 28, 85))


def make_tree_sakura():
    im, d = new_img(80, 88)
    draw_shadow(d, [16, 74, 64, 86])
    # Trunk
    d.polygon([(35, 80), (45, 80), (43, 48), (37, 48)], fill=(96, 62, 46, 255))
    d.rectangle([38, 50, 41, 79], fill=(122, 82, 60, 255))
    # Canopy clusters (dark -> mid -> light -> highlight)
    clusters = [
        (40, 34, 28, 22, (186, 86, 126, 255)),
        (24, 42, 18, 15, (186, 86, 126, 255)),
        (56, 42, 18, 15, (186, 86, 126, 255)),
        (40, 28, 24, 18, (226, 124, 162, 255)),
        (24, 38, 15, 12, (226, 124, 162, 255)),
        (56, 38, 15, 12, (226, 124, 162, 255)),
        (38, 22, 18, 13, (248, 174, 202, 255)),
        (26, 33, 11, 9, (248, 174, 202, 255)),
        (53, 33, 11, 9, (248, 174, 202, 255)),
        (36, 18, 10, 6, (255, 218, 232, 255)),
    ]
    for cx, cy, rx, ry, col in clusters:
        d.ellipse([cx - rx, cy - ry, cx + rx, cy + ry], fill=col)
    rng = random.Random(42)
    for _ in range(28):
        px = rng.randint(14, 66)
        py = rng.randint(14, 52)
        if im.getpixel((px, py))[3] > 0:
            d.rectangle([px, py, px + 1, py + 1], fill=(255, 230, 240, 255))
    add_outline(im).save(ART_NAT / "tree_sakura.png")


def make_tree_wisteria():
    im, d = new_img(64, 76)
    draw_shadow(d, [14, 64, 50, 74])
    d.polygon([(28, 70), (36, 70), (35, 40), (29, 40)], fill=(88, 60, 48, 255))
    # Hanging purple blossoms
    for x in range(14, 50, 5):
        h = 24 + ((x * 7) % 14)
        d.rounded_rectangle([x, 22, x + 5, 22 + h], radius=2, fill=(138, 92, 188, 255))
        d.rounded_rectangle([x + 1, 20, x + 4, 18 + h], radius=2, fill=(178, 132, 224, 255))
    d.ellipse([12, 10, 52, 34], fill=(154, 104, 204, 255))
    d.ellipse([18, 10, 46, 26], fill=(204, 168, 240, 255))
    add_outline(im).save(ART_NAT / "tree_wisteria.png")


def make_tree_pine():
    im, d = new_img(56, 84)
    draw_shadow(d, [12, 72, 44, 82])
    d.rectangle([24, 64, 32, 78], fill=(92, 60, 40, 255))
    tiers = [
        ([(28, 34), (6, 68), (50, 68)], (34, 82, 54, 255)),
        ([(28, 20), (10, 52), (46, 52)], (44, 104, 66, 255)),
        ([(28, 6), (14, 34), (42, 34)], (62, 128, 82, 255)),
    ]
    for pts, col in tiers:
        d.polygon(pts, fill=col)
    # Highlights
    d.polygon([(28, 10), (20, 28), (32, 28)], fill=(88, 158, 102, 255))
    add_outline(im).save(ART_NAT / "tree_pine.png")


def make_tavern():
    im, d = new_img(196, 148)
    draw_shadow(d, [8, 128, 188, 146])
    # Stone base & cream plaster walls
    d.rectangle([16, 62, 180, 136], fill=(228, 206, 174, 255))
    d.rectangle([16, 118, 180, 136], fill=(138, 130, 124, 255))
    # Timber framing
    for x in (16, 56, 98, 140, 176):
        d.rectangle([x, 62, x + 4, 136], fill=(96, 62, 40, 255))
    d.rectangle([16, 92, 180, 96], fill=(96, 62, 40, 255))
    # Chimney
    d.rectangle([30, 14, 48, 56], fill=(146, 134, 126, 255))
    d.rectangle([28, 12, 50, 18], fill=(110, 98, 92, 255))
    # Red tiled roof
    d.polygon([(6, 66), (26, 24), (170, 24), (190, 66)], fill=(164, 58, 48, 255))
    for y in range(30, 64, 7):
        d.line([(16, y), (180, y)], fill=(134, 42, 36, 255), width=1)
    # Center gable
    d.polygon([(70, 64), (98, 28), (126, 64)], fill=(228, 206, 174, 255))
    d.polygon([(64, 64), (98, 22), (132, 64), (124, 64), (98, 30), (72, 64)], fill=(182, 68, 54, 255))
    # Glowing tavern windows
    for wx, wy in [(28, 72), (68, 72), (112, 72), (150, 72), (88, 44)]:
        d.rectangle([wx, wy, wx + 20, wy + 16], fill=(82, 52, 34, 255))
        d.rectangle([wx + 2, wy + 2, wx + 18, wy + 14], fill=(252, 208, 108, 255))
        d.line([(wx + 10, wy + 2), (wx + 10, wy + 14)], fill=(82, 52, 34, 255))
        d.line([(wx + 2, wy + 8), (wx + 18, wy + 8)], fill=(82, 52, 34, 255))
    # Door
    d.rounded_rectangle([84, 102, 112, 136], radius=4, fill=(104, 64, 38, 255))
    d.rectangle([88, 106, 108, 134], fill=(132, 82, 48, 255))
    # Red-white striped awning on right side
    for i in range(8):
        col = (204, 48, 48, 255) if i % 2 == 0 else (246, 240, 230, 255)
        ax = 122 + i * 7
        d.rectangle([ax, 96, ax + 6, 112], fill=col)
    add_outline(im).save(ART_BLDG / "sp_b_tavern.png")


def make_noble_manor():
    im, d = new_img(192, 152)
    draw_shadow(d, [8, 132, 184, 150])
    # Cream stone facade
    d.rectangle([18, 58, 174, 140], fill=(236, 226, 204, 255))
    d.rectangle([18, 126, 174, 140], fill=(176, 168, 154, 255))
    # Blue slate mansard roof
    d.polygon([(10, 62), (28, 24), (164, 24), (182, 62)], fill=(56, 84, 138, 255))
    d.polygon([(66, 62), (96, 18), (126, 62)], fill=(70, 102, 162, 255))
    d.rectangle([28, 22, 164, 27], fill=(216, 184, 96, 255))
    # Center portico
    d.rectangle([68, 54, 124, 140], fill=(244, 236, 218, 255))
    d.polygon([(64, 56), (96, 32), (128, 56)], fill=(224, 212, 188, 255))
    # Columns
    for cx in (72, 116):
        d.rectangle([cx, 60, cx + 6, 138], fill=(210, 200, 182, 255))
    # Grand arched doorway
    d.rounded_rectangle([84, 102, 108, 140], radius=10, fill=(96, 64, 42, 255))
    # Symmetrical tall windows
    for wx in (30, 50, 130, 150):
        for wy in (70, 100):
            d.rectangle([wx, wy, wx + 12, wy + 20], fill=(72, 92, 124, 255))
            d.rectangle([wx + 2, wy + 2, wx + 10, wy + 18], fill=(248, 224, 152, 255))
    add_outline(im).save(ART_BLDG / "sp_b_noble_manor.png")


def make_cathedral():
    im, d = new_img(132, 184)
    draw_shadow(d, [10, 162, 122, 180])
    # Nave & facade
    d.rectangle([20, 74, 112, 170], fill=(218, 212, 202, 255))
    d.rectangle([14, 106, 118, 170], fill=(202, 196, 186, 255))
    # Spire & blue roof
    d.polygon([(38, 76), (66, 12), (94, 76)], fill=(58, 90, 148, 255))
    d.polygon([(12, 108), (66, 58), (120, 108)], fill=(68, 102, 164, 255))
    # Golden cross on top
    d.rectangle([64, 4, 68, 20], fill=(236, 196, 78, 255))
    d.rectangle([60, 8, 72, 12], fill=(236, 196, 78, 255))
    # Stained glass rose window
    d.ellipse([50, 82, 82, 114], fill=(64, 74, 96, 255))
    d.ellipse([54, 86, 78, 110], fill=(92, 172, 232, 255))
    d.ellipse([60, 92, 72, 104], fill=(242, 194, 82, 255))
    # Tall side stained glass windows
    for wx in (26, 94):
        d.rounded_rectangle([wx, 118, wx + 12, 152], radius=5, fill=(104, 166, 224, 255))
    # Arched church door
    d.rounded_rectangle([52, 128, 80, 170], radius=12, fill=(92, 58, 40, 255))
    add_outline(im).save(ART_BLDG / "sp_b_cathedral.png")


def make_mausoleum():
    im, d = new_img(84, 96)
    draw_shadow(d, [8, 78, 76, 92])
    d.rectangle([14, 40, 70, 84], fill=(166, 164, 168, 255))
    d.polygon([(10, 42), (42, 14), (74, 42)], fill=(122, 124, 134, 255))
    d.rectangle([40, 6, 44, 18], fill=(154, 154, 160, 255))
    d.rectangle([36, 10, 48, 13], fill=(154, 154, 160, 255))
    d.rounded_rectangle([30, 52, 54, 84], radius=10, fill=(54, 52, 62, 255))
    add_outline(im).save(ART_BLDG / "sp_b_mausoleum.png")


def make_mine_entrance():
    im, d = new_img(148, 108)
    draw_shadow(d, [8, 88, 140, 106])
    # Rocky mound
    d.polygon([(12, 96), (22, 42), (48, 18), (104, 16), (132, 44), (138, 96)], fill=(108, 102, 98, 255))
    d.polygon([(24, 44), (50, 22), (100, 20), (122, 44), (96, 56), (48, 54)], fill=(134, 126, 118, 255))
    # Dark cave opening
    d.rounded_rectangle([46, 46, 102, 96], radius=16, fill=(28, 24, 32, 255))
    # Timber support frame
    d.rectangle([42, 46, 50, 96], fill=(116, 76, 46, 255))
    d.rectangle([98, 46, 106, 96], fill=(116, 76, 46, 255))
    d.rectangle([38, 40, 110, 50], fill=(134, 88, 52, 255))
    # Glowing lantern
    d.rectangle([71, 50, 77, 58], fill=(255, 204, 86, 255))
    # Mine cart rail tracks coming out
    d.line([(62, 76), (56, 102)], fill=(168, 174, 184, 255), width=2)
    d.line([(86, 76), (92, 102)], fill=(168, 174, 184, 255), width=2)
    for ry in (84, 92, 99):
        d.line([(56, ry), (92, ry)], fill=(104, 70, 44, 255), width=2)
    add_outline(im).save(ART_BLDG / "sp_b_mine_entrance.png")


def make_prison_block():
    im, d = new_img(168, 136)
    draw_shadow(d, [6, 118, 162, 134])
    # Heavy dark stone walls
    d.rectangle([14, 34, 154, 126], fill=(116, 114, 122, 255))
    d.rectangle([14, 20, 154, 38], fill=(92, 90, 98, 255))
    # Battlements
    for bx in range(14, 154, 18):
        d.rectangle([bx, 12, bx + 11, 24], fill=(132, 130, 138, 255))
    # Stone brickwork accents
    for by in range(44, 122, 14):
        d.line([(16, by), (152, by)], fill=(86, 84, 92, 255), width=1)
    # Barred cell windows
    for wx in (28, 116):
        d.rectangle([wx, 54, wx + 24, 78], fill=(34, 32, 40, 255))
        for gx in range(wx + 4, wx + 22, 5):
            d.line([(gx, 54), (gx, 78)], fill=(148, 154, 166, 255), width=1)
    # Central iron portcullis gate
    d.rounded_rectangle([64, 72, 104, 126], radius=12, fill=(38, 34, 44, 255))
    for gx in range(70, 100, 6):
        d.line([(gx, 74), (gx, 126)], fill=(142, 148, 160, 255), width=2)
    for gy in (88, 104, 118):
        d.line([(66, gy), (102, gy)], fill=(142, 148, 160, 255), width=2)
    # Torches
    for tx in (54, 110):
        d.rectangle([tx, 84, tx + 4, 94], fill=(96, 66, 40, 255))
        d.ellipse([tx - 1, 77, tx + 5, 85], fill=(255, 174, 58, 255))
    add_outline(im).save(ART_BLDG / "sp_b_prison_block.png")


def make_camp_tent():
    im, d = new_img(84, 68)
    draw_shadow(d, [6, 52, 78, 66])
    d.polygon([(8, 56), (42, 14), (76, 56)], fill=(224, 204, 168, 255))
    d.polygon([(42, 14), (76, 56), (54, 58)], fill=(192, 170, 134, 255))
    d.polygon([(30, 56), (42, 32), (54, 56)], fill=(68, 52, 42, 255))
    # Red pennant flag on peak
    d.line([(42, 4), (42, 14)], fill=(104, 68, 42, 255), width=2)
    d.polygon([(42, 4), (54, 8), (42, 12)], fill=(196, 56, 48, 255))
    add_outline(im).save(ART_BLDG / "sp_b_camp_tent.png")


def make_grand_stairs():
    im, d = new_img(144, 96)
    # Stone balustrades left & right
    d.rectangle([8, 6, 26, 92], fill=(168, 164, 158, 255))
    d.rectangle([118, 6, 136, 92], fill=(168, 164, 158, 255))
    d.rectangle([6, 4, 28, 14], fill=(196, 192, 184, 255))
    d.rectangle([116, 4, 138, 14], fill=(196, 192, 184, 255))
    # Wide stone steps
    for idx, sy in enumerate(range(10, 90, 8)):
        c = (206, 200, 188, 255) if idx % 2 == 0 else (188, 182, 170, 255)
        d.rectangle([26, sy, 118, sy + 7], fill=c)
        d.line([(26, sy + 7), (118, sy + 7)], fill=(134, 128, 118, 255), width=1)
    add_outline(im).save(ART_BLDG / "sp_b_grand_stairs.png")


def make_star_pond():
    im, d = new_img(128, 84)
    # Stone rim
    d.ellipse([6, 8, 122, 78], fill=(176, 172, 164, 255))
    d.ellipse([12, 14, 116, 72], fill=(64, 148, 206, 255))
    d.ellipse([18, 20, 110, 66], fill=(86, 176, 228, 255))
    # Lily pads & lotus
    for lx, ly in [(34, 34), (86, 48), (62, 28)]:
        d.ellipse([lx, ly, lx + 12, ly + 8], fill=(68, 146, 72, 255))
    d.ellipse([65, 29, 71, 34], fill=(248, 174, 204, 255))
    # Water sparkles
    for sx, sy in [(48, 44), (74, 38), (58, 54), (92, 34)]:
        d.rectangle([sx, sy, sx + 2, sy + 1], fill=(224, 248, 255, 255))
    add_outline(im).save(ART_BLDG / "sp_b_star_pond.png")


def make_outdoor_table():
    im, d = new_img(44, 32)
    draw_shadow(d, [4, 20, 40, 30])
    # Benches
    d.rectangle([6, 8, 38, 12], fill=(132, 86, 52, 255))
    d.rectangle([6, 22, 38, 26], fill=(132, 86, 52, 255))
    # Tabletop
    d.rectangle([4, 12, 40, 22], fill=(166, 112, 68, 255))
    # Mugs
    d.rectangle([12, 14, 16, 18], fill=(236, 212, 134, 255))
    d.rectangle([28, 15, 32, 19], fill=(236, 212, 134, 255))
    add_outline(im).save(ART_PROP / "prop_outdoor_table.png")


def make_garden_hedge():
    im, d = new_img(64, 28)
    draw_shadow(d, [4, 18, 60, 27])
    d.rounded_rectangle([4, 6, 60, 24], radius=6, fill=(46, 112, 56, 255))
    d.rounded_rectangle([6, 4, 58, 18], radius=5, fill=(72, 148, 76, 255))
    for fx, fy, col in [(14, 9, (248, 156, 190, 255)), (32, 11, (252, 226, 120, 255)), (48, 9, (248, 156, 190, 255))]:
        d.rectangle([fx, fy, fx + 3, fy + 3], fill=col)
    add_outline(im).save(ART_PROP / "prop_garden_hedge.png")


def make_iron_fence():
    im, d = new_img(64, 34)
    d.rectangle([2, 12, 62, 15], fill=(48, 50, 58, 255))
    d.rectangle([2, 26, 62, 29], fill=(48, 50, 58, 255))
    for x in range(6, 60, 8):
        d.rectangle([x, 6, x + 3, 32], fill=(64, 68, 78, 255))
        d.polygon([(x - 1, 8), (x + 1, 2), (x + 4, 8)], fill=(86, 92, 104, 255))
    add_outline(im).save(ART_PROP / "prop_iron_fence.png")


def make_tombstone():
    im, d = new_img(24, 30)
    draw_shadow(d, [4, 22, 20, 29])
    d.rounded_rectangle([5, 6, 19, 25], radius=6, fill=(144, 146, 152, 255))
    d.rectangle([4, 22, 20, 26], fill=(116, 118, 124, 255))
    d.line([(12, 10), (12, 18)], fill=(92, 94, 100, 255), width=1)
    d.line([(9, 13), (15, 13)], fill=(92, 94, 100, 255), width=1)
    add_outline(im).save(ART_PROP / "prop_tombstone.png")


def make_laundry_line():
    im, d = new_img(76, 44)
    d.rectangle([6, 8, 10, 40], fill=(104, 72, 46, 255))
    d.rectangle([66, 8, 70, 40], fill=(104, 72, 46, 255))
    d.line([(10, 12), (66, 12)], fill=(210, 198, 178, 255), width=1)
    clothes = [
        (16, 12, 28, 26, (226, 220, 208, 255)),
        (32, 12, 44, 24, (112, 154, 196, 255)),
        (48, 12, 60, 27, (206, 104, 92, 255)),
    ]
    for x1, y1, x2, y2, col in clothes:
        d.rectangle([x1, y1, x2, y2], fill=col)
    add_outline(im).save(ART_PROP / "prop_laundry_line.png")


def make_woodpile():
    im, d = new_img(48, 30)
    draw_shadow(d, [4, 20, 44, 29])
    for row, y in enumerate([18, 13, 8]):
        count = 5 - row
        start_x = 8 + row * 4
        for i in range(count):
            lx = start_x + i * 7
            d.ellipse([lx, y, lx + 7, y + 7], fill=(148, 98, 58, 255))
            d.ellipse([lx + 2, y + 2, lx + 5, y + 5], fill=(198, 148, 98, 255))
    add_outline(im).save(ART_PROP / "prop_woodpile.png")


def main():
    make_tree_sakura()
    make_tree_wisteria()
    make_tree_pine()
    make_tavern()
    make_noble_manor()
    make_cathedral()
    make_mausoleum()
    make_mine_entrance()
    make_prison_block()
    make_camp_tent()
    make_grand_stairs()
    make_star_pond()
    make_outdoor_table()
    make_garden_hedge()
    make_iron_fence()
    make_tombstone()
    make_laundry_line()
    make_woodpile()
    print("Generated 18 city placeholder assets successfully.")


if __name__ == "__main__":
    main()

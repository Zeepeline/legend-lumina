#!/usr/bin/env python3
"""Rebuild crisp, layout-aligned stone cobblestone & grass ground PNGs for all 5 Lumina City districts.

Writes to tools/ground_src/gnd_<id>_custom.png, then run `python3 tools/seam_ground.py`
to sync borders seamlessly into godot/assets/art/ground/gnd_<id>_custom.png.
"""
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "tools/ground_src"
TILESET_PATH = ROOT / "godot/assets/art/ground/lumina_tileset.png"


def _load_tileset_variants(row: int, col_start: int, count: int = 4) -> list[np.ndarray]:
    """Slice 16x16 tile variants directly from godot/assets/art/ground/lumina_tileset.png."""
    arr = np.array(Image.open(TILESET_PATH).convert("RGB"))
    tiles = []
    for i in range(count):
        x0 = (col_start + i) * 16
        y0 = row * 16
        tiles.append(arr[y0:y0 + 16, x0:x0 + 16].copy())
    return tiles


def _compose_tiled_patch(variants: list[np.ndarray], seed: int, grid_n: int = 8) -> np.ndarray:
    """Build a (grid_n*16)x(grid_n*16) varied patch from 16x16 tileset variants so tiling looks organic."""
    rng = np.random.default_rng(seed)
    patch = np.zeros((grid_n * 16, grid_n * 16, 3), dtype=np.uint8)
    for gy in range(grid_n):
        for gx in range(grid_n):
            idx = int(rng.integers(0, len(variants)))
            patch[gy * 16:(gy + 1) * 16, gx * 16:(gx + 1) * 16] = variants[idx]
    return patch


def make_grass_tile() -> np.ndarray:
    """Use Rumput (row 0, col 0..3) directly from lumina_tileset.png."""
    return _compose_tiled_patch(_load_tileset_variants(0, 0, 4), seed=11)


def make_cobble_tile() -> np.ndarray:
    """Use Paving Kota (row 1, col 0..3) directly from lumina_tileset.png."""
    return _compose_tiled_patch(_load_tileset_variants(1, 0, 4), seed=22)


def make_plaza_tile() -> np.ndarray:
    """Use Paving Alun-Alun (row 9, col 0..3) directly from lumina_tileset.png."""
    return _compose_tiled_patch(_load_tileset_variants(9, 0, 4), seed=33)


def make_industrial_tile() -> np.ndarray:
    """Use Paving Industri (row 9, col 4..7) directly from lumina_tileset.png."""
    return _compose_tiled_patch(_load_tileset_variants(9, 4, 4), seed=44)


def tiled(tile: np.ndarray, w: int, h: int) -> np.ndarray:
    th, tw, _ = tile.shape
    rx = (w + tw - 1) // tw
    ry = (h + th - 1) // th
    return np.tile(tile, (ry, rx, 1))[:h, :w].copy()


def paint_district(w: int, h: int, grass_tile: np.ndarray, cobble_tile: np.ndarray, plaza_tile: np.ndarray,
                   draw_cobble_fn, draw_plaza_fn=None) -> np.ndarray:
    base = tiled(grass_tile, w, h)
    cobble_full = tiled(cobble_tile, w, h)
    plaza_full = tiled(plaza_tile, w, h)

    mask_im = Image.new("L", (w, h), 0)
    draw_cobble_fn(ImageDraw.Draw(mask_im))
    mask = np.array(mask_im) > 127

    # Crisp 2px stone curb border where cobble meets grass
    pad = np.pad(mask, 2, mode="edge")
    eroded = (
        pad[2:-2, 2:-2]
        & pad[0:-4, 2:-2] & pad[4:, 2:-2]
        & pad[2:-2, 0:-4] & pad[2:-2, 4:]
    )
    border = mask & (~eroded)

    base[mask] = cobble_full[mask]
    # Darken curbstone border slightly for crisp architectural separation
    base[border] = np.clip(base[border].astype(int) - np.array([26, 24, 20]), 90, 210).astype(np.uint8)

    if draw_plaza_fn is not None:
        pmask_im = Image.new("L", (w, h), 0)
        draw_plaza_fn(ImageDraw.Draw(pmask_im))
        pmask = (np.array(pmask_im) > 127) & mask
        ppad = np.pad(pmask, 2, mode="edge")
        peroded = (
            ppad[2:-2, 2:-2]
            & ppad[0:-4, 2:-2] & ppad[4:, 2:-2]
            & ppad[2:-2, 0:-4] & ppad[2:-2, 4:]
        )
        pborder = pmask & (~peroded)
        base[pmask] = plaza_full[pmask]
        base[pborder] = (142, 136, 122)

    return base


def build_kgate(grass, cobble, plaza):
    w, h = 1888, 896
    orig = np.array(Image.open(SRC_DIR / "gnd_kgate_custom.png").convert("RGB"))[:h, :w]

    def cob(d: ImageDraw.ImageDraw):
        # Entire interior of South City District (inside walls x=730..1858, y=0..696) is paved cobblestone!
        d.rectangle([730, 0, 1858, 696], fill=255)
        # Main entrance road exiting south through Gatehouse to road.tscn
        d.rectangle([1232, 690, 1368, h], fill=255)
        # Small deliberate grass garden/park pockets inside south city (like reference image)
        # 1) SW sakura garden strip near south-west wall
        d.rounded_rectangle([752, 608, 870, 676], radius=14, fill=0)
        # 2) Small fenced green park yard on right-middle (below SouthHouseE1)
        d.rounded_rectangle([1445, 345, 1615, 435], radius=14, fill=0)
        # 3) Small green yard patch by SE camp/stable border
        d.rounded_rectangle([1760, 100, 1842, 235], radius=12, fill=0)
        # Passage through west wall into West Garrison yard
        d.rectangle([600, 345, 760, 445], fill=255)
        # West Garrison training circle & paths
        d.ellipse([235, 395, 525, 645], fill=255)
        d.rectangle([340, 235, 420, 420], fill=255)
        d.rectangle([140, 355, 620, 415], fill=255)

    def plz(d: ImageDraw.ImageDraw):
        # Lighter ceremonial paving along Grand Avenue & Gatehouse threshold
        d.rectangle([1238, 0, 1362, 745], fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)

    # Preserve the 2 decorative water ponds outside the south gate (y > 730) from original ground
    r, g, b = orig[..., 0].astype(int), orig[..., 1].astype(int), orig[..., 2].astype(int)
    water = (b > r + 15) & (b > 130)
    water[:725, :] = False
    wmask = Image.fromarray((water * 255).astype(np.uint8))
    from PIL import ImageFilter
    wmask = wmask.filter(ImageFilter.MaxFilter(9))
    keep = np.array(wmask) > 127
    keep[:, 1190:1410] = False
    out[keep] = orig[keep]

    Image.fromarray(out).save(SRC_DIR / "gnd_kgate_custom.png")


def build_kpasar(grass, cobble, plaza):
    w, h = 1600, 1200

    def cob(d: ImageDraw.ImageDraw):
        # Almost the entire Central Market District is paved urban cobblestone!
        d.rectangle([0, 60, w, h], fill=255)
        # Grand Avenue ascending through north terrace wall to kakademi
        d.rectangle([680, 0, 920, 80], fill=255)
        # Small manicured grass tree-planter pockets along outer corners only
        d.rounded_rectangle([24, 96, 120, 190], radius=14, fill=0)
        d.rounded_rectangle([1480, 96, 1576, 190], radius=14, fill=0)
        d.rounded_rectangle([24, 1085, 130, 1175], radius=14, fill=0)
        d.rounded_rectangle([1470, 1085, 1576, 1175], radius=14, fill=0)

    def plz(d: ImageDraw.ImageDraw):
        # Ceremonial lighter flagstone for Grand Avenue + Central Fountain Plaza + Citadel Stairs
        d.rectangle([736, 0, 864, h], fill=255)
        d.rectangle([0, 572, w, 668], fill=255)
        d.ellipse([646, 466, 954, 774], fill=255)
        d.rectangle([692, 0, 908, 140], fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kpasar_custom.png")


def build_kbawah(grass, cobble, plaza):
    w, h = 1200, 992

    def cob(d: ImageDraw.ImageDraw):
        # Entire interior of West Industrial District (inside walls) is paved stone/cobblestone!
        d.rectangle([40, 74, w, 956], fill=255)
        # Only tiny natural grass strips hugging the outer wall corners & rocky mine edge
        d.rounded_rectangle([54, 88, 145, 190], radius=14, fill=0)
        d.rounded_rectangle([54, 875, 180, 944], radius=12, fill=0)
        d.rounded_rectangle([590, 875, 740, 944], radius=12, fill=0)

    def plz(d: ImageDraw.ImageDraw):
        # Main E-W industrial avenue + Arena & Blacksmith central pads
        d.rectangle([160, 476, w, 552], fill=255)
        d.rounded_rectangle([355, 555, 620, 710], radius=14, fill=255)
        d.rounded_rectangle([700, 665, 945, 825], radius=14, fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kbawah_custom.png")


def build_kpermukiman(grass, cobble, plaza):
    w, h = 1408, 992

    def cob(d: ImageDraw.ImageDraw):
        # Paved urban cobblestone across the district interior (inside walls)
        d.rectangle([0, 74, 1368, 956], fill=255)
        # Deliberate lush green Formal Garden lawn around Manor & Fountain (like reference image!)
        d.rounded_rectangle([475, 290, 925, 625], radius=18, fill=0)
        # Crisp stone cross-walkways & circular fountain plaza cutting through the Formal Garden
        d.rectangle([662, 260, 738, 645], fill=255)
        d.rectangle([455, 468, 945, 542], fill=255)
        d.ellipse([616, 396, 784, 558], fill=255)
        # Deliberate green NE Cemetery lawn (with narrow stone path to mausoleum)
        d.rounded_rectangle([1015, 92, 1352, 292], radius=14, fill=0)
        d.rectangle([1155, 200, 1215, 310], fill=255)
        # Small garden lawn beside Noble Manor north corners
        d.rounded_rectangle([475, 92, 585, 240], radius=14, fill=0)
        d.rounded_rectangle([815, 92, 955, 240], radius=14, fill=0)

    def plz(d: ImageDraw.ImageDraw):
        d.rectangle([0, 474, 1265, 538], fill=255)
        d.ellipse([634, 414, 766, 540], fill=255)
        d.rounded_rectangle([590, 255, 810, 318], radius=10, fill=255)
        d.rounded_rectangle([1095, 485, 1280, 595], radius=12, fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kpermukiman_custom.png")


def build_kakademi(grass, cobble, plaza):
    w, h = 1408, 992

    def cob(d: ImageDraw.ImageDraw):
        # Paved stone citadel interior (inside walls)
        d.rectangle([40, 74, 1368, 956], fill=255)
        # Grand stairs south opening connecting to kpasar
        d.rectangle([610, 940, 798, h], fill=255)
        # Deliberate lush green Palace Sakura Garden lawns (organic lobed shapes!)
        # 1) Upper-left & upper-right sakura gardens flanking AcademyMain
        d.ellipse([390, 108, 588, 336], fill=0)
        d.ellipse([435, 195, 595, 345], fill=0)
        d.ellipse([820, 108, 1018, 336], fill=0)
        d.ellipse([815, 195, 975, 345], fill=0)
        # 2) Lower-left & lower-right terrace lawns flanking the south gate plaza
        d.rounded_rectangle([68, 705, 520, 932], radius=48, fill=0)
        d.rounded_rectangle([888, 705, 1340, 932], radius=48, fill=0)
        # 3) Ornamental green garden bed framing Star Pond
        d.ellipse([868, 495, 1092, 662], fill=0)
        # Stone rim walkway around Star Pond
        d.ellipse([898, 522, 1055, 646], fill=255)

    def plz(d: ImageDraw.ImageDraw):
        # Ceremonial light flagstone avenue & royal palace forecourt
        d.rectangle([638, 340, 770, h], fill=255)
        d.rounded_rectangle([535, 355, 873, 508], radius=14, fill=255)
        d.rounded_rectangle([565, 720, 843, 855], radius=14, fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kakademi_custom.png")


def main():
    grass = make_grass_tile()
    cobble = make_cobble_tile()
    plaza = make_plaza_tile()
    industrial = make_industrial_tile()
    build_kgate(grass, cobble, plaza)
    build_kpasar(grass, cobble, plaza)
    build_kbawah(grass, cobble, plaza)
    build_kpermukiman(grass, cobble, plaza)
    build_kakademi(grass, cobble, plaza)
    print("Built all 5 city ground source PNGs using lumina_tileset.png textures.")


if __name__ == "__main__":
    main()

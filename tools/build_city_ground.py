#!/usr/bin/env python3
"""Rebuild crisp, layout-aligned stone cobblestone & grass ground PNGs for all 5 Lumina City districts.

Writes to tools/ground_src/gnd_<id>_custom.png, then run `python3 tools/seam_ground.py`
to sync borders seamlessly into godot/assets/art/ground/gnd_<id>_custom.png.
"""
from pathlib import Path
import re
import numpy as np
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
SRC_DIR = ROOT / "tools/ground_src"
MAPS_DIR = ROOT / "godot/maps"
TILESET_PATH = ROOT / "godot/assets/art/ground/lumina_tileset.png"


def _carve_tree_grass_beds(d: ImageDraw.ImageDraw, map_id: str) -> None:
    """Carve crisp 16x16-aligned grass tile beds underneath every SproutTree in the district."""
    tscn_path = MAPS_DIR / f"{map_id}.tscn"
    if not tscn_path.exists():
        return
    txt = tscn_path.read_text(encoding="utf-8")
    m_res = re.search(r'\[ext_resource[^\]]*path="res://systems/world/sprout_tree\.gd"[^\]]*id="([^"]+)"\]', txt)
    if not m_res:
        return
    script_id = m_res.group(1)
    blocks = txt.split("\n[node ")
    for blk in blocks[1:]:
        if f'script = ExtResource("{script_id}")' not in blk:
            continue
        m_pos = re.search(r"position = Vector2\(([-\d.]+),\s*([-\d.]+)\)", blk)
        if not m_pos:
            continue
        tx, ty = float(m_pos.group(1)), float(m_pos.group(2))
        m_var = re.search(r'variant = "([^"]+)"', blk)
        variant = m_var.group(1) if m_var else "big"
        is_young = "young = true" in blk
        # Snap grass bed strictly to 16x16 tileset grid so real ubin rumput align cleanly
        cx = int(round(tx / 16.0)) * 16
        cy = int(round(ty / 16.0)) * 16
        if variant == "big" and not is_young:
            # 3x2 grass tiles (48x32 px) for mature big tree roots
            x0, y0, x1, y1 = cx - 24, cy - 16, cx + 24, cy + 16
            x0 = (x0 // 16) * 16
            x1 = x0 + 48
        else:
            # 2x2 grass tiles (32x32 px) for tall / young trees
            x0, y0, x1, y1 = cx - 16, cy - 16, cx + 16, cy + 16
        d.rectangle([x0, y0, x1 - 1, y1 - 1], fill=0)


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


def _lighten_city_road_pixels(tile: np.ndarray) -> np.ndarray:
    """Lift ceremonial paving to warm white once without destroying its stone texture."""
    rgb = tile.astype(np.int16)
    luminance = float(np.mean(rgb[..., 0] * 0.2126 + rgb[..., 1] * 0.7152 + rgb[..., 2] * 0.0722))
    if luminance >= 198.0:
        return tile.copy()
    return np.clip(rgb + np.array([36, 35, 33]), 0, 245).astype(np.uint8)


def sync_light_city_road_tileset() -> None:
    """Keep TileMap row 9 visually identical to the light-road PNG generator."""
    # Preserve atlas transparency. Converting the whole image to RGB turns every
    # transparent terrain overlay into an opaque black rectangle in gameplay.
    sheet = np.array(Image.open(TILESET_PATH).convert("RGBA"))
    road_slice = sheet[9 * 16:10 * 16, 0:4 * 16, :3]
    light_slice = _lighten_city_road_pixels(road_slice)
    if np.array_equal(road_slice, light_slice):
        return
    sheet[9 * 16:10 * 16, 0:4 * 16, :3] = light_slice
    Image.fromarray(sheet, mode="RGBA").save(TILESET_PATH)


def make_plaza_tile() -> np.ndarray:
    """Build the light stone road used to separate streets from city-block paving."""
    tile = _compose_tiled_patch(_load_tileset_variants(9, 0, 4), seed=33)
    return _lighten_city_road_pixels(tile)


def make_industrial_tile() -> np.ndarray:
    """Use Paving Industri (row 9, col 4..7) directly from lumina_tileset.png."""
    return _compose_tiled_patch(_load_tileset_variants(9, 4, 4), seed=44)


def tiled(tile: np.ndarray, w: int, h: int) -> np.ndarray:
    th, tw, _ = tile.shape
    rx = (w + tw - 1) // tw
    ry = (h + th - 1) // th
    return np.tile(tile, (ry, rx, 1))[:h, :w].copy()


def draw_road(d: ImageDraw.ImageDraw, points: list[tuple[int, int]], width: int) -> None:
    """Paint a softly turning city road with round joins and no rigid rectangular corners."""
    d.line(points, fill=255, width=width, joint="curve")
    radius = width // 2
    for x, y in points:
        d.ellipse([x - radius, y - radius, x + radius, y + radius], fill=255)


def draw_road_loop(
    d: ImageDraw.ImageDraw,
    bounds: tuple[int, int, int, int],
    width: int,
    radius: int = 34,
) -> None:
    """Draw a continuous rounded street around one city parcel/block."""
    d.rounded_rectangle(bounds, radius=radius, outline=255, width=width)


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
        # Seluruh interior distrik gerbang selatan (x=730..1858, y=0..696) berpaving batu
        d.rectangle([730, 0, 1858, 696], fill=255)
        # Jalan masuk utama ke luar gerbang selatan menuju road.tscn
        d.rectangle([1236, 690, 1364, h], fill=255)
        # 4 jalur taman bunga hijau mengapit jalan raya utama & bundaran tengah (seperti blueprint!)
        d.rounded_rectangle([1208, 370, 1244, 442], radius=10, fill=0)
        d.rounded_rectangle([1356, 370, 1392, 442], radius=10, fill=0)
        d.rounded_rectangle([1208, 524, 1244, 608], radius=10, fill=0)
        d.rounded_rectangle([1356, 524, 1392, 608], radius=10, fill=0)
        # Pulau taman hijau kecil di depan air mancur & sumur sisi barat bundaran
        d.rounded_rectangle([1116, 486, 1178, 562], radius=14, fill=0)
        # Kantong rumput hijau di celah antar bangunan & sudut tembok timur/barat
        d.rounded_rectangle([744, 210, 810, 295], radius=12, fill=0)
        d.rounded_rectangle([1790, 210, 1848, 315], radius=12, fill=0)
        d.rounded_rectangle([1790, 445, 1848, 560], radius=12, fill=0)
        # Celah tembok barat menuju Garnisun Barat (luar kota)
        d.rectangle([600, 345, 760, 445], fill=255)
        d.ellipse([235, 395, 525, 645], fill=255)
        d.rectangle([340, 235, 420, 420], fill=255)
        d.rectangle([140, 355, 620, 415], fill=255)
        _carve_tree_grass_beds(d, "kgate")

    def plz(d: ImageDraw.ImageDraw):
        # Poros jalan raya lurus megah dari gerbang selatan menuju kpasar + bundaran bintang tengah
        d.rectangle([1248, 0, 1352, h], fill=255)
        d.ellipse([1226, 408, 1374, 556], fill=255)
        # Jalan melintang bersih memisahkan 3 baris zona barat & timur (seperti blueprint!)
        d.rectangle([742, 206, 1248, 240], fill=255)
        d.rectangle([1352, 206, 1848, 240], fill=255)
        d.rectangle([742, 368, 1248, 404], fill=255)
        d.rectangle([1352, 368, 1848, 404], fill=255)
        # Pelataran air mancur kiri & halaman kereta kuda kanan bawah
        d.rounded_rectangle([1045, 415, 1218, 568], radius=22, fill=255)
        d.rounded_rectangle([1410, 565, 1810, 658], radius=16, fill=255)
        d.rectangle([1340, 588, 1435, 634], fill=255)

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

    # 1) Peta blok kavling paving gelap (sub-parcel) per kuadran seperti blueprint:
    #    masing-masing dikelilingi jalan kecil terang & jalur rumput hijau di sisi jalan utama.
    parcels = [
        # NW quadrant
        (104, 120, 294, 274),   # NW-1 (top-left)
        (344, 120, 520, 274),   # NW-2 (top-mid)
        (566, 120, 694, 274),   # NW-3 (top-right)
        (104, 322, 294, 514),   # NW-4 (bot-left)
        (344, 322, 694, 514),   # NW-5 (bot-right, inner plaza)
        # NE quadrant (asimetri alami seperti blueprint)
        (906, 120, 1034, 274),  # NE-1 (top-left)
        (1080, 120, 1256, 274), # NE-2 (top-mid)
        (1306, 120, 1496, 274), # NE-3 (top-right)
        (906, 322, 1256, 514),  # NE-4 (bot-left, inner plaza)
        (1306, 322, 1496, 514), # NE-5 (bot-right)
        # SW quadrant
        (104, 706, 282, 886),   # SW-1 (top-left)
        (332, 706, 694, 886),   # SW-2 (top-right, inner plaza)
        (104, 934, 282, 1110),  # SW-3 (bot-left)
        (332, 934, 508, 1110),  # SW-4 (bot-mid)
        (554, 934, 694, 1110),  # SW-5 (bot-right)
        # SE quadrant
        (906, 706, 1268, 886),  # SE-1 (top-left, inner plaza)
        (1318, 706, 1496, 886), # SE-2 (top-right)
        (906, 934, 1046, 1110), # SE-3 (bot-left)
        (1092, 934, 1268, 1110),# SE-4 (bot-mid)
        (1318, 934, 1496, 1110),# SE-5 (bot-right)
    ]

    def cob(d: ImageDraw.ImageDraw):
        # Mulai dari rumput hijau penuh -> pasang blok-blok kavling paving batu gelap
        # & jalan-jalan terang di atasnya, sehingga jalur rumput hijau boulevard tetap utuh!
        # Jalan utama (termasuk dalam mask cob agar bisa dilapis ubin terang di plz)
        d.rectangle([736, 0, 864, h], fill=255)
        d.rectangle([0, 560, w, 660], fill=255)
        d.ellipse([645, 455, 955, 765], fill=255)
        d.rectangle([692, 0, 908, 130], fill=255)

        # Jaringan jalan sekunder antar sub-parcel (lebar rapi ~36-44 px, sudut lembut)
        # NW & NE horizontal + vertical lanes
        d.rounded_rectangle([58, 76, 702, 520], radius=22, fill=255)
        d.rounded_rectangle([898, 76, 1542, 520], radius=22, fill=255)
        d.rounded_rectangle([58, 700, 702, 1144], radius=22, fill=255)
        d.rounded_rectangle([898, 700, 1542, 1144], radius=22, fill=255)
        # Sambungan jalan sekunder ke poros utama N-S & E-W
        d.rectangle([690, 276, 745, 320], fill=255)
        d.rectangle([855, 276, 910, 320], fill=255)
        d.rectangle([690, 888, 745, 932], fill=255)
        d.rectangle([855, 888, 910, 932], fill=255)
        d.rectangle([296, 510, 342, 568], fill=255)
        d.rectangle([1258, 510, 1304, 568], fill=255)
        d.rectangle([284, 652, 330, 710], fill=255)
        d.rectangle([1270, 652, 1316, 710], fill=255)

        # Cincin taman rumput hijau di sekeliling bundaran air mancur pusat (seperti blueprint!)
        d.ellipse([598, 408, 1002, 812], fill=0)
        d.ellipse([645, 455, 955, 765], fill=255)
        # Kembalikan jalur poros utama menembus cincin taman bundaran
        d.rectangle([736, 390, 864, 830], fill=255)
        d.rectangle([580, 560, 1020, 660], fill=255)

        _carve_tree_grass_beds(d, "kpasar")

    def plz(d: ImageDraw.ImageDraw):
        # Seluruh jalan utama, bundaran pusat, & jaringan jalan sekunder memakai ubin jalan terang,
        # lalu blok-blok kavling (parcels) dilubangi (fill=0) agar tampil sebagai paving batu gelap rapi!
        d.rectangle([0, 0, w, h], fill=255)
        for (x0, y0, x1, y1) in parcels:
            d.rounded_rectangle([x0, y0, x1, y1], radius=14, fill=0)
        # Pastikan cincin luar bundaran & jalan utama tetap ubin terang bersih
        d.ellipse([645, 455, 955, 765], fill=255)
        d.rectangle([736, 0, 864, h], fill=255)
        d.rectangle([0, 560, w, 660], fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kpasar_custom.png")


def build_kbawah(grass, cobble, plaza):
    w, h = 1200, 992

    def _draw_kbawah_parcels(d: ImageDraw.ImageDraw, fill_val: int) -> None:
        # === SISI BARAT (x=72..514): Kavling industri besar & bentuk L/berundak ===
        # NW quadrant
        d.rounded_rectangle([72, 114, 246, 266], radius=12, fill=fill_val)   # NW-1 (besar)
        d.rounded_rectangle([274, 114, 384, 214], radius=10, fill=fill_val)  # NW-2
        d.rounded_rectangle([406, 114, 514, 214], radius=10, fill=fill_val)  # NW-3
        d.rounded_rectangle([72, 294, 128, 434], radius=8, fill=fill_val)    # NW-4a (ramping)
        d.rounded_rectangle([148, 294, 264, 434], radius=10, fill=fill_val)  # NW-4b
        # NW-5: vertikal berlekuk di sudut kanan bawah
        d.polygon([
            (290, 242), (354, 242), (354, 376), (368, 390),
            (368, 434), (290, 434),
        ], fill=fill_val)
        d.rounded_rectangle([388, 242, 514, 364], radius=10, fill=fill_val)  # NW-6a (pandai besi)
        d.rounded_rectangle([388, 384, 446, 434], radius=8, fill=fill_val)   # NW-6b
        d.rounded_rectangle([460, 384, 514, 434], radius=8, fill=fill_val)   # NW-6c

        # SW quadrant
        d.rounded_rectangle([72, 578, 152, 622], radius=8, fill=fill_val)    # SW-1a (kecil)
        # SW-1b: bentuk L khas membungkus SW-1a!
        d.polygon([
            (172, 578), (254, 578), (254, 738), (72, 738),
            (72, 642), (172, 642),
        ], fill=fill_val)
        # SW-2: blok Arena lebar berlekuk sudut kiri-bawah
        d.polygon([
            (282, 578), (514, 578), (514, 704), (366, 704),
            (352, 688), (282, 688),
        ], fill=fill_val)
        # SW-3: bentuk L di pojok barat daya (mulut tambang)
        d.rounded_rectangle([72, 766, 152, 810], radius=8, fill=fill_val)
        d.polygon([
            (172, 766), (254, 766), (254, 902), (72, 902),
            (72, 828), (172, 828),
        ], fill=fill_val)
        # SW-4: blok pekerja & gudang bawah
        d.rounded_rectangle([282, 730, 356, 852], radius=8, fill=fill_val)
        d.rounded_rectangle([376, 766, 434, 852], radius=8, fill=fill_val)
        d.rounded_rectangle([450, 766, 514, 852], radius=8, fill=fill_val)
        d.rounded_rectangle([282, 870, 388, 902], radius=6, fill=fill_val)
        d.rounded_rectangle([406, 870, 514, 902], radius=6, fill=fill_val)

        # === SISI TIMUR (x=678..1148): Grid padat permukiman pekerja 4 baris (NE & SE) ===
        # NE quadrant (4 baris blok kecil-sedang)
        ne_rows = [
            (114, 190, [(678, 728), (744, 808), (824, 888), (904, 968), (984, 1044), (1068, 1148)]),
            (210, 280, [(678, 728), (744, 796), (812, 868), (884, 940), (956, 1012), (1028, 1044), (1068, 1148)]),
            (300, 366, [(678, 728), (744, 796), (812, 868), (884, 940), (956, 1012), (1068, 1148)]),
            (386, 438, [(678, 770), (788, 868), (884, 968), (984, 1044), (1068, 1148)]),
        ]
        for y0, y1, spans in ne_rows:
            for x0, x1 in spans:
                if x1 - x0 >= 30:
                    d.rounded_rectangle([x0, y0, x1, y1], radius=7, fill=fill_val)

        # SE quadrant (4 baris blok padat pekerja)
        se_rows = [
            (578, 642, [(678, 744), (762, 824), (840, 904), (920, 984), (1000, 1044), (1068, 1148)]),
            (662, 728, [(678, 762), (780, 844), (860, 924), (940, 1044), (1068, 1148)]),
            (748, 814, [(678, 756), (774, 836), (852, 916), (932, 992), (1008, 1044), (1068, 1148)]),
            (834, 902, [(678, 762), (780, 868), (884, 968), (984, 1044), (1068, 1148)]),
        ]
        for y0, y1, spans in se_rows:
            for x0, x1 in spans:
                if x1 - x0 >= 30:
                    d.rounded_rectangle([x0, y0, x1, y1], radius=7, fill=fill_val)

    def cob(d: ImageDraw.ImageDraw):
        # Mulai dari rumput hijau -> bangun poros silang & 4 kuadran paving di atasnya
        d.rectangle([556, 0, 644, h], fill=255)
        d.rectangle([40, 468, w, 544], fill=255)
        d.rounded_rectangle([54, 96, 530, 456], radius=16, fill=255)
        d.rounded_rectangle([54, 560, 530, 920], radius=16, fill=255)
        d.rounded_rectangle([670, 96, 1166, 456], radius=16, fill=255)
        d.rounded_rectangle([670, 560, 1166, 920], radius=16, fill=255)
        # Sambungan poros utama & median rumput di kiri-kanan poros N-S (x=532..554 & 646..668)
        d.rectangle([524, 468, 676, 544], fill=255)
        _draw_kbawah_parcels(d, 255)
        _carve_tree_grass_beds(d, "kbawah")

    def plz(d: ImageDraw.ImageDraw):
        # Seluruh poros silang & gang-gang sempit memakai ubin terang; kavling dilubangi ke paving gelap!
        d.rectangle([0, 0, w, h], fill=255)
        _draw_kbawah_parcels(d, 0)
        d.rectangle([556, 0, 644, h], fill=255)
        d.rectangle([40, 468, w, 544], fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kbawah_custom.png")


def build_kpermukiman(grass, cobble, plaza):
    w, h = 1408, 992

    def _draw_nonrect_parcels(d: ImageDraw.ImageDraw, fill_val: int) -> None:
        # 1) Teras Manor Tengah-Atas berbentuk kubah/berundak (stepped cruciform terrace!)
        d.rounded_rectangle([575, 195, 833, 355], radius=16, fill=fill_val)
        d.rounded_rectangle([622, 148, 786, 372], radius=24, fill=fill_val)
        d.rounded_rectangle([656, 128, 752, 210], radius=28, fill=fill_val)

        # 2) Kuadran NW: 5 sub-kavling (termasuk NW-2 berlekuk sudut kanan-atas)
        d.rounded_rectangle([76, 118, 224, 240], radius=12, fill=fill_val)   # NW-1
        # NW-2: L-notched (sudut kanan atas dipotong untuk taman pohon)
        d.polygon([
            (266, 118), (378, 118), (378, 146), (434, 146),
            (434, 232), (266, 232),
        ], fill=fill_val)
        d.rounded_rectangle([76, 268, 224, 360], radius=12, fill=fill_val)   # NW-3
        d.rounded_rectangle([266, 286, 434, 412], radius=12, fill=fill_val)  # NW-4
        d.rounded_rectangle([76, 384, 224, 456], radius=10, fill=fill_val)   # NW-5

        # 3) Kuadran NE: 5 sub-kavling (termasuk NE-2 bersudut oktagonal/chamfered)
        d.rounded_rectangle([962, 118, 1106, 222], radius=12, fill=fill_val) # NE-1
        # NE-2: oktagonal/chamfered corners
        d.polygon([
            (1182, 118), (1288, 118), (1314, 144), (1314, 222),
            (1180, 222), (1156, 198), (1156, 144),
        ], fill=fill_val)
        d.rounded_rectangle([962, 268, 1134, 424], radius=14, fill=fill_val) # NE-3
        d.rounded_rectangle([1178, 268, 1314, 362], radius=12, fill=fill_val)# NE-4
        d.rounded_rectangle([1178, 384, 1314, 456], radius=10, fill=fill_val)# NE-5

        # 4) Kuadran SW: sub-kavling bentuk L horizontal (SW-3) & L vertikal berundak (SW-4)
        d.rounded_rectangle([76, 574, 232, 682], radius=12, fill=fill_val)   # SW-1
        d.rounded_rectangle([264, 574, 338, 650], radius=10, fill=fill_val)  # SW-2 (kotak kecil)
        # SW-3: L-shape horizontal (sudut kanan atas naik mengisi ruang bawah SW-2)
        d.polygon([
            (76, 712), (244, 712), (244, 680), (338, 680),
            (338, 868), (76, 868),
        ], fill=fill_val)
        # SW-4: L-shape vertikal berundak (sudut kanan-atas & kiri-bawah berlekuk!)
        d.polygon([
            (396, 586), (554, 586), (554, 654), (636, 654),
            (636, 868), (460, 868), (460, 816), (396, 816),
        ], fill=fill_val)

        # 5) Kuadran SE: sub-kavling L vertikal berundak (SE-1) cerminan SW-4
        d.polygon([
            (854, 586), (1012, 586), (1012, 816), (948, 816),
            (948, 868), (772, 868), (772, 654), (854, 654),
        ], fill=fill_val)

    def cob(d: ImageDraw.ImageDraw):
        # Mulai dari rumput hijau penuh -> bangun jaringan jalan & kavling di atasnya
        # 1) Poros jalan utama Timur-Barat (menghubungkan kpasar di barat) & poros Selatan
        d.rectangle([0, 472, 1368, 538], fill=255)
        d.rectangle([674, 505, 734, 956], fill=255)
        d.ellipse([604, 405, 804, 605], fill=255)
        # 2) Jalan sekunder melingkari kuadran NW, NE, SW, SE & teras Manor tengah
        d.rounded_rectangle([54, 98, 456, 476], radius=20, fill=255)
        d.rounded_rectangle([940, 98, 1336, 476], radius=20, fill=255)
        d.rounded_rectangle([54, 554, 656, 892], radius=20, fill=255)
        d.rounded_rectangle([752, 554, 1336, 892], radius=20, fill=255)
        # Jalan melingkari teras kubah Manor di tengah atas
        d.rounded_rectangle([544, 168, 864, 384], radius=26, fill=255)
        d.rounded_rectangle([594, 118, 814, 396], radius=32, fill=255)
        d.rectangle([674, 360, 734, 425], fill=255)
        d.rectangle([450, 396, 560, 434], fill=255)
        d.rectangle([848, 396, 950, 434], fill=255)

        # 3) Cincin taman rumput hijau di sekeliling bundaran pusat (4 lengkung bunga)
        d.ellipse([562, 363, 846, 647], fill=0)
        d.ellipse([604, 405, 804, 605], fill=255)
        d.rectangle([674, 350, 734, 660], fill=255)
        d.rectangle([550, 472, 860, 538], fill=255)

        # 4) Taman Air Mancur Formal di pojok Tenggara (SE-PARK: 1054..1318, 578..872)
        d.rounded_rectangle([1054, 578, 1318, 872], radius=16, fill=0)
        # Jalan setapak silang rapi menembus taman air mancur SE
        d.rectangle([1166, 574, 1206, 876], fill=255)
        d.rectangle([1050, 706, 1322, 746], fill=255)

        # Pastikan semua sub-kavling masuk area paving
        _draw_nonrect_parcels(d, 255)
        _carve_tree_grass_beds(d, "kpermukiman")

    def plz(d: ImageDraw.ImageDraw):
        # Semua jalan memakai ubin terang; lalu semua sub-kavling non-persegi dilubangi ke paving gelap!
        d.rectangle([0, 0, w, h], fill=255)
        _draw_nonrect_parcels(d, 0)
        # Pastikan bundaran & poros utama tetap ubin terang bersih
        d.ellipse([604, 405, 804, 605], fill=255)
        d.rectangle([0, 472, 1368, 538], fill=255)
        d.rectangle([674, 505, 734, 956], fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)

    # Lukis kolam air mancur 4-lobus (bentuk salib/bunga air) biru jernih di taman pojok SE!
    pond_mask = Image.new("L", (w, h), 0)
    pd = ImageDraw.Draw(pond_mask)
    cx, cy = 1186, 726
    pd.ellipse([cx - 46, cy - 46, cx + 46, cy + 46], fill=255)
    pd.rounded_rectangle([cx - 72, cy - 22, cx + 72, cy + 22], radius=16, fill=255)
    pd.rounded_rectangle([cx - 22, cy - 72, cx + 22, cy + 72], radius=16, fill=255)
    pm = np.array(pond_mask) > 127
    ppad = np.pad(pm, 3, mode="constant", constant_values=False)
    peroded = ppad[3:-3, 3:-3] & ppad[0:-6, 3:-3] & ppad[6:, 3:-3] & ppad[3:-3, 0:-6] & ppad[3:-3, 6:]
    p_rim = pm & (~peroded)
    out[pm] = (54, 152, 214)
    out[p_rim] = (146, 158, 168)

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
        _carve_tree_grass_beds(d, "kakademi")

    def plz(d: ImageDraw.ImageDraw):
        # Ceremonial avenue remains formal but gains gentle offsets between terraces.
        draw_road(d, [
            (704, 992), (692, 850), (712, 715), (690, 590),
            (706, 490), (696, 405), (704, 340),
        ], 132)
        draw_road(d, [(700, 610), (585, 595), (485, 620)], 58)
        draw_road(d, [(700, 650), (815, 635), (925, 660)], 58)
        d.rounded_rectangle([535, 355, 873, 508], radius=14, fill=255)
        d.rounded_rectangle([565, 720, 843, 855], radius=14, fill=255)

    out = paint_district(w, h, grass, cobble, plaza, cob, plz)
    Image.fromarray(out).save(SRC_DIR / "gnd_kakademi_custom.png")


def main():
    sync_light_city_road_tileset()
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

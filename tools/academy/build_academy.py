#!/usr/bin/env python3
"""Distrik Akademi (kakademi): gambar, tanah, dan layout mengikuti referensi kampus pemilik (2026-12-01, versi 3).

Kampus bertembok: gedung utama krem-emas beratap biru di atas teras bertangga, perpustakaan (kiri),
lab ramuan + rumah kaca ungu (kanan), bengkel + lapangan latihan (kiri bawah), klinik, kantin (kanan bawah),
observatorium + rumah kaca + kebun sayur (kiri atas), patung naga, gazebo, taman air mancur (kanan atas),
plaza air mancur bundar di poros tangga gerbang selatan.

Menghasilkan:
  godot/assets/art/academy/*.png          bangunan (krem, atap biru, lencana), properti taman, teras, tangga
  tools/ground_src/gnd_kakademi_custom.png + godot/assets/art/ground/gnd_kakademi_custom.png
  godot/data/maps/kakademi_layout.json    daftar objek yang dibaca CityMapsBuilder._build_kakademi

Jalankan:  python3 tools/academy/build_academy.py
lalu:      Godot --headless --path godot --import --quit
           Godot --headless --path godot --script res://tools/build_academy_map.gd
"""
from pathlib import Path
import json
import sys

import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

HERE = Path(__file__).resolve().parent
ROOT = HERE.parent.parent
sys.path.insert(0, str(HERE))
sys.path.insert(0, str(ROOT / "tools"))
import academy_art as A  # noqa: E402
import recolor as R  # noqa: E402
import build_city_ground as G  # noqa: E402

GODOT = ROOT / "godot"
ART = GODOT / "assets/art"
OUT = ART / "academy"
LAYOUT = GODOT / "data/maps/kakademi_layout.json"
W, H = 1408, 992
# Teras gedung utama
X0, X1, YF, Y_SIDE, FACE, RAIL = 540, 868, 600, 560, 40, 12
STAIR_HALF = 55
PLAZA_C, PLAZA_R = (704, 820), (116, 100)
CAMPUS = HERE / "campus_layout.png"   # label: 0 jalan, 1 kavling, 2 rumput, 3 pagar tanaman (dari referensi layout 2026-12-01)

RES = "res://assets/art/"
ACA = RES + "academy/"


# ------------------------------------------------------------------ gambar
def _img(path: str) -> Image.Image:
    return Image.open(ART / path).convert("RGBA")


def _cell(path: str, box: tuple[int, int, int, int]) -> Image.Image:
    return _img(path).crop(box)


def _badge(im: Image.Image, kind: str, cx: int, cy: int) -> Image.Image:
    e = A.emblem(kind)
    im = im.copy()
    im.alpha_composite(e, (cx - e.width // 2, cy - e.height // 2))
    return im


def _house(sheet: str, box, eave: int) -> Image.Image:
    return R.red_to_blue(R.creamify(R.geo_roof(_cell("buildings/" + sheet, box), 30, eave), 12))


def build_images() -> None:
    OUT.mkdir(parents=True, exist_ok=True)
    kit = "buildings/sp_city_academy_kit.png"
    basic = "sp_city_buildings_basic.png"
    serv = "sp_city_buildings_services.png"
    glass = R.recolor(_img("buildings/sp_b_acad_greenhouse.png"))
    purple = R.purpleize(glass)
    crystal = A.crystal()
    pad = crystal.height - 7
    lab_glass = Image.new("RGBA", (purple.width, purple.height + pad), (0, 0, 0, 0))
    lab_glass.alpha_composite(purple, (0, pad))
    lab_glass.alpha_composite(crystal, (purple.width // 2 - crystal.width // 2, 0))
    imgs = {
        "bld_main": R.creamify(R.scale2x(R.recolor(_cell(kit, (0, 0, 288, 288))))),
        "bld_library": _badge(R.creamify(R.recolor(_cell(kit, (0, 288, 288, 576)))), "book", 144, 160),
        "bld_canteen": _badge(R.creamify(R.recolor(_cell(kit, (288, 0, 576, 288)))), "food", 143, 156),
        "bld_lab": _badge(R.slate_to_blue(R.creamify(_img("buildings/sp_b_noble_manor.png"))), "flask", 100, 62),
        "bld_forge": _badge(_house(serv, (0, 192, 192, 384), 110), "swords", 96, 86),
        "bld_clinic": _badge(_house(basic, (0, 0, 192, 192), 93), "cross", 98, 64),
        "bld_house": _house(serv, (0, 0, 192, 192), 100),
        "bld_greenhouse": glass,
        "bld_lab_glass": lab_glass,
        "observatory": A.observatory(), "gazebo": A.gazebo(), "pavilion": A.pavilion(), "pavilion_big": A.pavilion(72, 84),
        "dragon_statue": A.dragon_statue(), "veg_garden": A.veg_garden(), "cafe_set": A.cafe_set(),
        "pole_banner": A.pole_banner(), "big_banner": A.pole_banner(96, 26, True), "lamp_banner": A.lamp_banner(),
        "wood_fence": A.wood_fence(), "stairs": A.stairs_rail(),
        "terrace_front": A.terrace_front(X1 - X0 + 18, FACE, RAIL, 3, gaps=[(704 - STAIR_HALF - X0 + 9, 704 + STAIR_HALF - X0 + 9)]),
        "terrace_side": A.side_rail(YF - Y_SIDE),
    }
    # Potong jigsaw presisi 1:1 pada terrace_front mengikuti siluet pilar & rel atas stairs.png (0 celah, 0 tumpang-tindih)
    st_arr = np.array(imgs["stairs"])
    tf_arr = np.array(imgs["terrace_front"])
    dx0 = (tf_arr.shape[1] - st_arr.shape[1]) // 2
    st_mask = st_arr[:tf_arr.shape[0], :, 3] > 0
    tf_arr[:, dx0:dx0 + st_arr.shape[1]][st_mask, 3] = 0
    imgs["terrace_front"] = Image.fromarray(tf_arr)
    for i in range(4):
        imgs["planter%d" % i] = A.planter(i)
    for k, im in imgs.items():
        if k == "lamp_banner" and (OUT / "lamp_banner.png").exists():
            continue
        im.save(OUT / f"{k}.png")


# ------------------------------------------------------------------ tanah
def _medallion(arr: np.ndarray, cx: int, cy: int, r: int = 17) -> None:
    im = Image.fromarray(arr)
    d = ImageDraw.Draw(im)
    ry = r * 0.8
    d.ellipse([cx - r, cy - ry, cx + r, cy + ry], fill=(150, 140, 128))
    d.ellipse([cx - r + 2, cy - ry + 2, cx + r - 2, cy + ry - 2], fill=(206, 196, 180))
    d.ellipse([cx - r + 5, cy - ry + 4, cx + r - 5, cy + ry - 4], outline=(160, 150, 136))
    for k in range(8):
        t = k * np.pi / 4
        d.line([cx, cy, cx + np.cos(t) * (r - 3), cy + np.sin(t) * (r - 3) * 0.8], fill=(166, 154, 138))
    d.ellipse([cx - 3, cy - 2, cx + 3, cy + 2], fill=(214, 170, 70))
    arr[:] = np.array(im)


def campus_labels() -> np.ndarray:
    """Layout kampus Akademi prosedural yang rapi & 100% simetris terhadap poros x=704.
    Label: 0 jalan, 1 kavling, 2 rumput, 3 pagar tanaman.
    Digambar pada separuh kiri (x <= 704) + elemen tengah, lalu dicerminkan penuh ke kanan.
    """
    im = Image.new("L", (W, H), 0)
    d = ImageDraw.Draw(im)

    def rbox(x0: int, y0: int, x1: int, y1: int, val: int, r: int = 12) -> None:
        d.rounded_rectangle([x0, y0, x1, y1], radius=r, fill=val)

    # 1. Sabuk rumput & pagar tanaman rapi di sepanjang tembok luar (kiri, atas, bawah)
    # Tembok atas
    rbox(34, 44, 704, 92, 2, r=8)
    rbox(44, 52, 560, 74, 3, r=8)
    # Tembok kiri
    rbox(34, 44, 72, 912, 2, r=8)
    rbox(42, 52, 62, 896, 3, r=8)
    # Tembok bawah (berhenti sebelum plaza bundar)
    rbox(34, 886, 594, 912, 2, r=8)
    rbox(80, 856, 360, 892, 2, r=10)
    rbox(88, 862, 352, 886, 3, r=8)

    # 2. Taman & pagar tanaman pembatas antar-blok (simetris & bersih)
    # Bahu taman di samping teras gedung utama
    rbox(488, 82, 592, 160, 2, r=14)
    rbox(494, 152, 514, 212, 3, r=8)
    # Pembatas antara NW1 & W2
    rbox(86, 266, 272, 294, 2, r=8)
    rbox(94, 272, 264, 288, 3, r=6)
    # Bingkai taman rapi di atas & bawah W2_in
    rbox(322, 224, 486, 256, 2, r=10)
    rbox(330, 230, 478, 250, 3, r=8)
    rbox(322, 224, 336, 456, 2, r=6)
    rbox(322, 430, 486, 460, 2, r=10)
    rbox(330, 436, 478, 454, 3, r=8)
    # Pembatas antara W2 & W3
    rbox(80, 464, 292, 494, 2, r=8)
    rbox(88, 470, 284, 488, 3, r=6)
    # Taman di atas W3_in & samping promenade tengah
    rbox(352, 488, 526, 516, 2, r=8)
    rbox(360, 494, 518, 510, 3, r=6)
    rbox(538, 468, 622, 560, 2, r=14)
    rbox(550, 478, 610, 550, 3, r=12)
    # Taman kecil di atas SW2
    rbox(268, 672, 358, 712, 2, r=10)
    rbox(276, 680, 350, 704, 3, r=8)
    # Taman di atas SW_plaza & bingkai melengkung mengapit plaza bundar
    rbox(382, 634, 616, 662, 2, r=8)
    rbox(390, 640, 608, 656, 3, r=6)
    rbox(382, 634, 400, 816, 2, r=8)
    rbox(382, 796, 574, 822, 2, r=10)
    # Potong area plaza bundar dari taman agar lengkungnya mulus & konsentris
    cx, cy = PLAZA_C
    d.ellipse([cx - 126, cy - 108, cx + 126, cy + 108], fill=0)

    # 3. Kavling bangunan (label 1) — bentuk geometris rapi & simetris
    # Kavling tengah (Gedung Utama): salib bertingkat simetris di x=704
    rbox(532, 146, 876, 358, 1, r=16)
    rbox(596, 106, 812, 394, 1, r=14)
    rbox(580, 146, 828, 394, 1, r=14)

    # Baris atas kiri
    rbox(90, 112, 272, 248, 1, r=14)    # NW1
    rbox(324, 112, 470, 200, 1, r=14)   # NW2
    # Baris tengah atas kiri
    rbox(88, 310, 254, 444, 1, r=14)    # W2
    rbox(344, 268, 474, 420, 1, r=14)   # W2_in
    # Baris tengah bawah kiri
    rbox(80, 520, 166, 602, 1, r=12)    # W3_a
    rbox(184, 520, 292, 642, 1, r=14)   # W3_b
    rbox(368, 530, 524, 600, 1, r=12)   # W3_in
    # Baris bawah kiri
    rbox(80, 672, 246, 830, 1, r=14)    # SW1
    rbox(268, 728, 360, 830, 1, r=12)   # SW2
    rbox(402, 676, 594, 788, 1, r=14)   # SW_plaza (sudut kanan-bawah melengkung ikut plaza)
    d.ellipse([cx - 144, cy - 124, cx + 144, cy + 124], fill=0)
    rbox(416, 842, 556, 892, 1, r=10)   # SW_bot

    # 4. Bersihkan jalan utama vertikal (poros x=704) & teras depan
    d.rectangle([634, 404, 774, 968], fill=0)
    # Jalan horizontal utama di atas tangga teras
    d.rectangle([296, 604, 704, 632], fill=0)

    # 5. Cerminkan separuh kiri (0..703) ke kanan (704..1407) -> 100% simetris sempurna!
    lab = np.array(im, dtype=np.uint8)
    lab[:, 704:] = lab[:, 703::-1]
    return lab


def _hedge(h: int, w: int, mask: np.ndarray, seed: int) -> np.ndarray:
    """Semak pagar tanaman: daun bergerombol, sorot atas, bayang bawah, bunga merah muda/putih."""
    rng = np.random.default_rng(seed)
    base = np.array([(54, 104, 46), (70, 124, 52), (88, 144, 60), (112, 166, 70)], np.uint8)
    noise = ndimage.gaussian_filter(rng.random((h, w)), 1.2)
    q = np.clip(((noise - noise.min()) / (np.ptp(noise) + 1e-6) * 4).astype(int), 0, 3)
    out = base[q]
    top = mask & ~np.roll(mask, 2, axis=0)
    bot = mask & ~np.roll(mask, -2, axis=0)
    out[top] = (130, 182, 78)
    out[bot] = (38, 78, 38)
    ys, xs = np.nonzero(mask & ~top & ~bot)
    pick = rng.random(len(ys)) < 0.035
    for y, x in zip(ys[pick], xs[pick]):
        col = [(246, 170, 200), (250, 236, 240), (236, 120, 160)][int(rng.integers(0, 3))]
        out[y, x] = col
        if x + 1 < w and mask[y, x + 1]:
            out[y, x + 1] = col
    return out


def build_ground() -> None:
    lab = campus_labels()
    warm = lambda t, k, o: np.clip(t.astype(float) * np.array(k) + np.array(o), 0, 255).astype(np.uint8)
    path_t = warm(G.make_plaza_tile(), [1.06, 0.97, 0.88], [16, 10, 6])
    cob = G.make_cobble_tile().astype(float)
    grey = cob.mean(2, keepdims=True)
    lot_t = np.clip(grey * 0.62 + cob * 0.12 + np.array([14, 10, 8]), 0, 255).astype(np.uint8)
    ground = G.tiled(path_t, W, H)
    lot = lab == 1
    grass = lab >= 2
    hedge = lab == 3
    ground[lot] = G.tiled(lot_t, W, H)[lot]
    grass_t = warm(G.make_grass_tile(), [0.80, 1.06, 0.52], [10, 14, 0])   # hijau segar seperti referensi
    ground[grass] = G.tiled(grass_t, W, H)[grass]
    # semak & bunga kini menggunakan sprite bervolume (acad_hedge_h.png & acad_bush_flower.png) di build_layout()
    # --- raised 3D stone curbs (batu tepi berdimensi + nat batu) di sekeliling kavling & taman rumput ---
    # 1. Curb kavling (bibir batu krem tebal + sisi depan 3D + nat batu tiap 14 px)
    curb_in = ndimage.binary_dilation(lot, np.ones((3, 3))) & ~lot
    curb_top = ndimage.binary_dilation(lot, np.ones((11, 11))) & ~lot & ~grass
    curb_out = ndimage.binary_dilation(lot, np.ones((13, 13))) & ~lot & ~grass & ~curb_top
    # Sisi depan (selatan) curb: bagian bawah curb_top yang menghadap ke jalan di bawahnya
    curb_face = curb_top & ~np.roll(curb_top | lot, -3, axis=0)
    curb_shd = ndimage.binary_dilation(curb_out, np.ones((3, 3))) & ~curb_out & ~curb_top & ~lot & ~grass & np.roll(curb_out, 2, axis=0)
    yy, xx = np.indices((H, W))
    joint = ((xx % 14 == 0) | (yy % 14 == 0))
    ground[curb_shd] = (ground[curb_shd].astype(float) * 0.84).astype(np.uint8)
    ground[curb_out] = (118, 102, 84)
    ground[curb_top] = (242, 232, 210)
    ground[curb_top & joint] = (206, 192, 166)
    ground[curb_face] = (196, 180, 154)
    ground[curb_face & joint] = (158, 142, 120)
    ground[curb_in] = (78, 70, 66)
    ground[lot & ~ndimage.binary_erosion(lot, np.ones((5, 5)))] = (96, 90, 86)
    # 2. Curb taman rumput (batu tepi terang + sisi selatan 3D + garis luar cokelat batu)
    g_in = ndimage.binary_dilation(grass, np.ones((3, 3))) & ~grass & ~lot
    g_top = ndimage.binary_dilation(grass, np.ones((9, 9))) & ~grass & ~lot
    g_out = ndimage.binary_dilation(grass, np.ones((11, 11))) & ~grass & ~lot & ~g_top
    g_face = g_top & ~np.roll(g_top | grass, -3, axis=0)
    ground[g_out] = (132, 116, 94)
    ground[g_top] = (240, 230, 206)
    ground[g_top & joint] = (204, 190, 164)
    ground[g_face] = (194, 178, 152)
    ground[g_in] = (152, 138, 114)
    # plaza: lingkar luar, lingkar dalam, medali
    cx, cy = PLAZA_C
    ring = Image.new("L", (W, H), 0)
    rd = ImageDraw.Draw(ring)
    rd.ellipse([cx - PLAZA_R[0], cy - PLAZA_R[1], cx + PLAZA_R[0], cy + PLAZA_R[1]], outline=255, width=3)
    rd.ellipse([cx - 52, cy - 44, cx + 52, cy + 44], outline=255, width=3)
    rm = (np.array(ring) > 0) & (lab == 0)
    ground[rm] = (196, 182, 160)
    ground[rm & np.roll(rm, 1, axis=0) & ~np.roll(rm, -1, axis=0)] = (244, 236, 216)
    _medallion(ground, 704, 740)
    for i, k in enumerate([0.55, 0.62, 0.7, 0.78, 0.86, 0.93]):
        A.shade_band(ground, X0, X1, YF + FACE + i * 2, YF + FACE + i * 2 + 2, k)
    # pertahankan pita di luar tembok dari gambar lama agar sambungan dengan wilayah tetangga tidak berubah,
    # kecuali bersihkan bekas jalan putih lama di bawah dasar tembok selatan (y=968..992 di luar mulut tangga x=648..760)
    game_png = ART / "ground/gnd_kakademi_custom.png"
    old = np.array(Image.open(game_png).convert("RGB"))
    keep = np.ones((H, W), bool)
    keep[40:968, 30:1378] = False
    out = ground.copy()
    out[keep] = old[keep]
    grass_full = G.tiled(grass_t, W, H)
    out[968:H, 30:648] = grass_full[968:H, 30:648]
    out[968:H, 760:1378] = grass_full[968:H, 760:1378]
    out[968:H, 648:760] = ground[968:H, 648:760]
    Image.fromarray(out).save(ROOT / "tools/ground_src/gnd_kakademi_custom.png")
    Image.fromarray(out).save(game_png)


# ------------------------------------------------------------------ layout
L: list[dict] = []


def spr(tex, pos, col=None, *, name=None, flip=False, z=0, col_y=0, fade=False, scale=1.0):
    e = {"kind": "sprite", "tex": tex, "pos": [int(pos[0]), int(pos[1])], "flip": flip, "z": z}
    if scale != 1.0:
        e["scale"] = round(float(scale), 3)
    if col:
        e["col"] = [col[0], col[1]]
        e["col_y"] = col_y
    if name:
        e["name"] = name
    if fade:
        e["fade"] = True
    L.append(e)


def rect(name, x0, y0, x1, y1):
    L.append({"kind": "wall", "name": name, "rect": [x0, y0, x1 - x0, y1 - y0]})


def tree(variant, pos, young=False):
    L.append({"kind": "tree", "variant": variant, "young": young, "understory": False, "pos": [int(pos[0]), int(pos[1])]})


def npc(name, sheet, pos, facing="down", wander=0.0, name_key="npc_acad_student", dlg="res://data/dialogues/acad_student_greet.tres"):
    L.append({"kind": "npc", "name": name, "sheet": sheet, "pos": [int(pos[0]), int(pos[1])], "facing": facing,
              "wander": wander, "name_key": name_key, "dialogue": dlg})


def build_layout() -> None:
    B = RES + "buildings/"
    # --- teras pendek mengapit tangga (dinding depan, langkan samping, tangga) ---
    spr(ACA + "terrace_front.png", (704, YF + FACE), name="AcadTerraceFront")
    rect("AcadTerraceWallW", X0 - 9, YF - 4, 704 - STAIR_HALF, YF + FACE)
    rect("AcadTerraceWallE", 704 + STAIR_HALF, YF - 4, X1 + 9, YF + FACE)
    spr(ACA + "terrace_side.png", (X0 - 5, YF), name="AcadTerraceSideW", col=(9, YF - Y_SIDE))
    spr(ACA + "terrace_side.png", (X1 + 5, YF), name="AcadTerraceSideE", col=(9, YF - Y_SIDE))
    spr(ACA + "stairs.png", (704, 710), name="AcadTerraceStairs", z=-1)
    rect("AcadStairCheekW", 704 - STAIR_HALF - 1, YF, 704 - STAIR_HALF + 16, 709)
    rect("AcadStairCheekE", 704 + STAIR_HALF - 16, YF, 704 + STAIR_HALF + 1, 709)
    # --- bangunan kampus Akademi (memakai aset bld_*.png yang sudah tersedia) ---
    spr(ACA + "bld_main.png", (704, 392), (260, 120), name="AcadMainHall", fade=True, scale=0.66)
    spr(ACA + "bld_library.png", (181, 248), (148, 70), name="AcadLibraryNW", fade=True, scale=0.72)
    spr(ACA + "bld_canteen.png", (1225, 248), (156, 70), name="AcadCanteenNE", fade=True, scale=0.64)
    spr(ACA + "bld_clinic.png", (397, 200), (100, 56), name="AcadClinicNW", fade=True, scale=0.78)
    spr(ACA + "bld_forge.png", (1009, 200), (106, 56), name="AcadForgeNE", fade=True, scale=0.78)
    spr(ACA + "bld_house.png", (171, 442), (130, 66), name="AcadDormW", fade=True, scale=0.88)
    spr(ACA + "bld_house.png", (1236, 442), (130, 66), name="AcadDormE", flip=True, fade=True, scale=0.88)
    spr(ACA + "bld_greenhouse.png", (410, 418), (104, 62), name="AcadGreenhouseW", fade=True, scale=0.92)
    spr(ACA + "bld_lab_glass.png", (996, 418), (100, 62), name="AcadLabGlassE", fade=True, scale=0.88)
    spr(ACA + "bld_clinic.png", (237, 638), (88, 52), name="AcadStudyW", fade=True, scale=0.72)
    spr(ACA + "bld_forge.png", (1169, 638), (94, 52), name="AcadStudyE", fade=True, scale=0.72)
    spr(ACA + "bld_lab.png", (163, 826), (146, 68), name="AcadLabSW", fade=True, scale=0.80)
    spr(ACA + "bld_lab.png", (1244, 826), (146, 68), name="AcadLabSE", flip=True, fade=True, scale=0.80)
    spr(ACA + "bld_library.png", (498, 784), (148, 64), name="AcadHallSW", fade=True, scale=0.72)
    spr(ACA + "bld_canteen.png", (909, 784), (156, 64), name="AcadHallSE", fade=True, scale=0.64)
    # --- 8 subkavling taman & fasilitas Akademi (aset pixel art baru senada) ---
    P = RES + "props/"
    spr(P + "acad_observatory.png", (123, 600), (62, 42), name="AcadObservatoryW", fade=True)
    spr(P + "acad_gazebo.png", (1285, 600), (64, 42), name="AcadGazeboE", fade=True)
    spr(P + "acad_dragon_statue.png", (446, 596), (52, 34), name="AcadDragonStatueW")
    spr(P + "bench.png", (392, 592), (34, 10))
    spr(P + "bench.png", (500, 592), (34, 10))
    spr(P + "acad_cafe_set.png", (928, 594), (44, 24), name="AcadCafeE1")
    spr(P + "acad_cafe_set.png", (998, 594), (44, 24), name="AcadCafeE2")
    spr(P + "acad_veg_garden.png", (314, 818), (74, 44), name="AcadHerbGardenW")
    spr(B + "sp_b_star_pond.png", (1094, 822), (68, 48), name="AcadStarPondE", scale=0.60)
    mirror = lambda pts: pts + [(1408 - x, y) for x, y in pts]
    for p in mirror([(454, 882), (518, 882)]):
        spr(P + "bench.png", p, (34, 10))
    # --- pagar semak & semak bulat berbunga (senada dengan gaya pohon kota) ---
    def hedge_row(x0: int, x1: int, y: int) -> None:
        xs = list(range(x0 + 28, x1 - 24, 56)) or [(x0 + x1) // 2]
        for x in xs:
            for mx, my in mirror([(x, y)]):
                spr(P + "acad_hedge_h.png", (mx, my), (58, 14))
    # Pembatas horizontal antar-blok & sabuk bawah
    hedge_row(92, 268, 288)    # antara NW1 & W2
    hedge_row(330, 478, 250)   # atas W2_in
    hedge_row(330, 478, 454)   # bawah W2_in
    hedge_row(88, 284, 488)    # antara W2 & W3
    hedge_row(360, 518, 510)   # atas W3_in
    hedge_row(390, 608, 656)   # atas SW_plaza
    hedge_row(88, 352, 886)    # sabuk bawah SW1-SW2
    hedge_row(80, 540, 74)     # sabuk atas sepanjang tembok
    # Semak bulat berbunga pada taman sudut, bahu gedung utama, & samping promenade
    for p in mirror([
        (504, 178), (504, 206),          # bahu gedung utama
        (564, 512), (596, 512),          # taman promenade tengah
        (294, 702), (332, 702),          # taman kecil di atas SW2
        (392, 710), (392, 766),          # sisi luar SW_plaza
        (560, 814), (496, 814),          # tepi bawah SW_plaza
    ]):
        spr(P + "acad_bush_flower.png", p)
    # --- pohon tepi tembok (rimbun bersebelahan tanpa celah kosong besar) ---
    rt = np.random.default_rng(11)
    top_trees = [(x, 96 if i % 2 == 0 else 92) for i, x in enumerate(range(62, 520, 64))]
    side_trees = [(56, y) for y in range(152, 896, 62)]
    for x, y in mirror(top_trees) + mirror(side_trees):
        tree("tall_dark" if rt.random() < 0.35 else "big_dark", (x, y))
    for p in mirror([(556, 542), (578, 550), (600, 542)]):
        tree("tall_dark", p, young=True)
    # --- lampu & panji ---
    for p in mirror([(300, 190), (276, 300), (306, 488), (348, 618), (386, 834), (510, 392), (634, 476), (594, 804), (626, 800)]):
        spr(B + "sp_b_acad_lamp.png", p, (8, 6))
    for p in mirror([(632, 708), (628, 886)]):
        spr(ACA + "lamp_banner.png", p, (8, 6))
    # --- murid (sedikit saja: tiap NPC punya viewport rig sendiri); semua di jalan ---
    for i, (sheet, p, f, wnd) in enumerate([
        ("npc_mc_ac1", (680, 520), "down", 0.0), ("npc_mc_lestari", (730, 520), "left", 0.0), ("npc_mc_ac2", (660, 780), "down", 16.0),
        ("npc_mc_ac1", (290, 260), "right", 0.0), ("npc_mc_pm1", (1118, 260), "left", 0.0), ("npc_mc_girl", (440, 832), "down", 0.0),
        ("npc_mc_ac2", (320, 560), "down", 0.0), ("npc_mc_lestari", (1090, 470), "down", 14.0), ("npc_mc_bayu", (1000, 830), "down", 0.0),
        ("npc_mc_ac1", (240, 460), "right", 12.0), ("npc_mc_pm1", (704, 470), "down", 0.0), ("npc_mc_ac2", (1228, 640), "down", 0.0),
    ]):
        npc("MuridAkademi%d" % (i + 2), "res://assets/art/npc/%s.png" % sheet, p, f, wnd)
    lab = campus_labels()
    for o in L:
        if o["kind"] == "npc" and lab[o["pos"][1], o["pos"][0]] != 0:
            print("PERINGATAN: %s tidak di jalan %s" % (o["name"], o["pos"]))
    LAYOUT.parent.mkdir(parents=True, exist_ok=True)
    LAYOUT.write_text(json.dumps({"version": 1, "objects": L}, indent=1))


if __name__ == "__main__":
    build_images()
    build_ground()
    build_layout()
    print("academy: %d objek layout, gambar di %s" % (len(L), OUT))

#!/usr/bin/env python3
"""T-09 — Audit & Upgrade Sisa Aset Lama ke Standar ART_BIBLE.md:
  1. 8 Jembatan Kayu (godot/assets/art/bridges/*.png & tools/bridges/*.png):
     - Sinkronkan & poles 8 jembatan 3/4-view (tiang pancang air, sandaran, paku, riak air)
       dari tools/bridges/ ke godot/assets/art/bridges/ dengan sorotan kiri-atas, outline kayu
       berwarna (tanpa hitam pekat), serta aksen lumut hutan/rawa & salju tebal pada snow_0.
  2. Tembok & Gerbang Kota/Akademi (sp_b_acad_wall.png, sp_b_acad_gate.png,
     sp_b_citywall_v.png, sp_b_citywall_tower.png):
     - Seragamkan sp_b_acad_wall & sp_b_acad_gate ke palet batu kapur krem-hangat Kota Lumina
       (outline cokelat-batu #4c4034, bebas hitam pekat, sulur daun musim semi segar, lentera hangat,
       panji biru-kobalt akademi).
     - Poles bibir parapet citywall_v & bevel jendela citywall_tower agar 100% padu.
  3. 22 Ikon Inventaris & Perlengkapan (14x14 px) + 5 Ikon Jurus Sihir (12x12 px):
     - Siluet unik per barang (bukan duplikat recolor), cahaya kiri-atas, bayangan biru-teal,
       dan garis tepi berwarna per material (0 piksel hitam #000000).
"""

from __future__ import annotations

from pathlib import Path
from PIL import Image, ImageDraw

ROOT = Path(__file__).resolve().parent.parent
TOOLS_BRIDGES = ROOT / "tools" / "bridges"
GODOT_BRIDGES = ROOT / "godot" / "assets" / "art" / "bridges"
BUILDINGS_DIR = ROOT / "godot" / "assets" / "art" / "buildings"
UI_DIR = ROOT / "godot" / "assets" / "art" / "ui"
PREVIEW_DIR = Path("/Users/herlambang/.gemini/antigravity/brain/d6b91b0f-9b11-4e01-8f21-602bf430c0ee/scratch")


def clamp(v: float, lo: int = 0, hi: int = 255) -> int:
    return max(lo, min(hi, int(round(v))))


def blend(c1: tuple[int, int, int], c2: tuple[int, int, int], t: float) -> tuple[int, int, int]:
    return (
        clamp(c1[0] + (c2[0] - c1[0]) * t),
        clamp(c1[1] + (c2[1] - c1[1]) * t),
        clamp(c1[2] + (c2[2] - c1[2]) * t),
    )


# ==============================================================================
# 1. UPGRADE & SYNC 8 BRIDGES (ART_BIBLE.md: top-left warm light, colored wood outline)
# ==============================================================================
def upgrade_bridges() -> None:
    GODOT_BRIDGES.mkdir(parents=True, exist_ok=True)
    bridge_names = [
        "forest_0.png", "lake_0.png", "river_0.png", "river_1.png",
        "river_2.png", "river_3.png", "snow_0.png", "swamp_0.png",
    ]
    for name in bridge_names:
        src_path = TOOLS_BRIDGES / name
        im = Image.open(src_path).convert("RGBA")
        w, h = im.size
        px = im.load()

        # Soften harsh near-black pixels into warm colored dark-wood / slate outline (ART_BIBLE §3)
        outline_col = (58, 34, 22)
        if name.startswith("swamp"):
            outline_col = (38, 48, 28)
        elif name.startswith("snow"):
            outline_col = (60, 68, 82)
        elif name.startswith("forest"):
            outline_col = (52, 34, 20)

        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a < 128:
                    px[x, y] = (0, 0, 0, 0)
                    continue
                if r < 46 and g < 40 and b < 44:
                    px[x, y] = (*outline_col, 255)
                else:
                    # Subtle top-left sunlit warmth on oak bridges (river/lake/forest)
                    if not name.startswith("snow") and not name.startswith("swamp"):
                        # Slightly boost warm honey-oak contrast so planks pop over vibrant Sprout water
                        nr = clamp(r * 1.05 + 4)
                        ng = clamp(g * 1.04 + 2)
                        nb = clamp(b * 0.99)
                        px[x, y] = (nr, ng, nb, 255)

        # Biome-specific pixel accents
        if name.startswith("forest"):
            # Lush spring moss tufts along wooden rail posts
            moss_hi = (132, 186, 82, 255)
            moss_mid = (84, 138, 56, 255)
            moss_sh = (50, 92, 42, 255)
            for my in range(14, h - 14, 26):
                for mx in (2, w - 5):
                    for ox, oy, mc in ((0, 0, moss_hi), (1, 0, moss_mid), (0, 1, moss_mid), (1, 1, moss_sh), (2, 1, moss_mid)):
                        if 0 <= mx + ox < w and 0 <= my + oy < h and px[mx + ox, my + oy][3] > 0:
                            px[mx + ox, my + oy] = mc
        elif name.startswith("swamp"):
            # Richer marsh moss clumps & weathered vine flecks along edges
            moss_hi = (118, 168, 72, 255)
            moss_mid = (72, 118, 52, 255)
            moss_dk = (44, 78, 38, 255)
            for my in range(10, h - 10, 19):
                for side_x in (2, 5, w - 6, w - 3):
                    if 0 <= side_x < w and px[side_x, my][3] > 0:
                        px[side_x, my] = moss_hi if (my % 2 == 0) else moss_mid
                        if my + 1 < h and px[side_x, my + 1][3] > 0:
                            px[side_x, my + 1] = moss_dk
        elif name.startswith("snow"):
            # Smooth organic snowdrift caps along top rail (y=4..5) & gentle frosting on lower rail (y=32)
            snow_hi = (248, 252, 255, 255)
            snow_mid = (212, 232, 248, 255)
            for sx in range(4, w - 4):
                # Continuous smooth snow blanket on top rail with gentle 1-px mound waves
                if px[sx, 5][3] > 0:
                    px[sx, 4] = snow_hi
                    if ((sx // 6) % 2 == 0) and (sx % 6 in (1, 2, 3, 4)):
                        px[sx, 3] = snow_hi
                    px[sx, 5] = snow_mid
                # Clean continuous frost line along lower handrail top edge (no barcode stripes!)
                if px[sx, 32][3] > 0:
                    px[sx, 31] = snow_hi
                    px[sx, 32] = snow_mid

        # Vertical bridges: subtle crisp warm highlight on top plank edge & soft base lip
        if h > w:
            for x in range(5, w - 5):
                if px[x, 1][3] > 0:
                    r, g, b, _ = px[x, 1]
                    px[x, 1] = (clamp(r + 18), clamp(g + 16), clamp(b + 10), 255)

        im.save(GODOT_BRIDGES / name)
        im.save(TOOLS_BRIDGES / name)


# ==============================================================================
# 2. UNIFY CITY WALLS & ACADEMY WALL/GATE (ART_BIBLE.md warm cream limestone)
# ==============================================================================
def upgrade_walls() -> None:
    # A) sp_b_acad_wall.png & sp_b_acad_gate.png:
    #    Map cold dark dungeon grey-green + black outlines -> warm Kota Lumina cream limestone
    #    (#d8ceb6 / #bab096 / #988b72 / #766a56) + warm stone outline (#4c4034) + spring ivy!
    for fname in ("sp_b_acad_wall.png", "sp_b_acad_gate.png"):
        path = BUILDINGS_DIR / fname
        if not path.exists():
            continue
        im = Image.open(path).convert("RGBA")
        w, h = im.size
        px = im.load()

        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a < 128:
                    px[x, y] = (0, 0, 0, 0)
                    continue

                lum = 0.299 * r + 0.587 * g + 0.114 * b
                # 1) Harsh near-black outlines -> warm stone-brown outline (#4e4135, ART_BIBLE §3)
                if lum < 44:
                    # Preserve dark iron fence top spikes in acad_gate as warm forged slate-brown
                    if fname == "sp_b_acad_gate.png" and y < 22:
                        px[x, y] = (62, 68, 86, 255)
                    else:
                        px[x, y] = (78, 65, 53, 255)
                    continue

                # 2) Preserve cobalt-blue banners & gold trim & warm wood doors & glowing amber lanterns on acad_gate
                is_blue = b > r + 24 and b > g + 8
                is_gold_warm = r > b + 38 and g > b + 15
                is_wood_door = fname == "sp_b_acad_gate.png" and r > g + 14 and g > b + 6 and lum < 155 and y > 24 and 18 <= x <= 70
                if is_blue:
                    # Brighten slightly to vibrant Academy cobalt blue
                    px[x, y] = (clamp(r * 0.92 + 8), clamp(g * 1.05 + 14), clamp(b * 1.12 + 22), 255)
                    continue
                if is_gold_warm:
                    px[x, y] = (clamp(r * 1.06 + 8), clamp(g * 1.04 + 6), clamp(b * 0.95), 255)
                    continue
                if is_wood_door:
                    # Warm chestnut oak matching Kota Lumina gatehouse doors
                    px[x, y] = (clamp(r * 1.15 + 10), clamp(g * 1.08 + 4), clamp(b * 0.96), 255)
                    continue

                # 3) Lush green ivy leaves (g significantly higher than r & b) -> fresh spring leaf ramp
                if g > r + 8 and g > b + 12:
                    t = clamp((lum - 45) / 110.0 * 255) / 255.0
                    if t > 0.62:
                        col = (146, 198, 92)    # sunlit spring highlight
                    elif t > 0.32:
                        col = (94, 148, 66)     # leaf base
                    else:
                        col = (56, 98, 52)      # cool teal-leaf shadow
                    px[x, y] = (*col, 255)
                    continue

                # 4) Cold greenish-grey stone -> warm cream-tan Kota Lumina limestone!
                # Citywall ramp: shadow (124,111,89) -> mid (158,145,120) -> base (184,172,146) -> hi (212,202,178)
                t = max(0.0, min(1.0, (lum - 46.0) / 140.0))
                if t < 0.30:
                    col = blend((114, 100, 82), (146, 134, 110), t / 0.30)
                elif t < 0.65:
                    col = blend((146, 134, 110), (186, 174, 148), (t - 0.30) / 0.35)
                else:
                    col = blend((186, 174, 148), (218, 208, 184), (t - 0.65) / 0.35)
                # Subtle top-left directional warmth (ART_BIBLE §2)
                if y < h * 0.35:
                    col = blend(col, (226, 218, 194), 0.14)
                px[x, y] = (*col, 255)

        im.save(path)

    # B) Polish sp_b_citywall_tower.png: recessed stone bevel sill on the two dark tower windows
    tower_path = BUILDINGS_DIR / "sp_b_citywall_tower.png"
    if tower_path.exists():
        tim = Image.open(tower_path).convert("RGBA")
        tw, th = tim.size
        tpx = tim.load()
        # Find the two dark window rectangles between y=34..56 and add crisp 1-px sunlit bottom stone sill
        for y in range(36, 56):
            for x in range(16, tw - 16):
                r, g, b, a = tpx[x, y]
                if a > 128 and r < 95 and g < 78 and b < 68:
                    # Inner right shadow vs bottom sunlit stone sill
                    _, _, _, a_down = tpx[x, min(th - 1, y + 1)]
                    r_d, g_d, b_d, _ = tpx[x, min(th - 1, y + 1)]
                    if a_down > 128 and r_d > 110:
                        tpx[x, y] = (182, 168, 142, 255)  # crisp bottom window sill highlight
        tim.save(tower_path)

    # C) Polish sp_b_citywall_v.png: add crisp 2-px parapet cap shadow lip between walkway & south brick face
    wallv_path = BUILDINGS_DIR / "sp_b_citywall_v.png"
    if wallv_path.exists():
        vim = Image.open(wallv_path).convert("RGBA")
        vw, vh = vim.size
        vpx = vim.load()
        # y=100..102 transitions from smooth top stone walkway to lower vertical brick face
        if vh == 140 and vw == 44:
            for x in range(5, vw - 5):
                if vpx[x, 100][3] > 128:
                    vpx[x, 100] = (212, 202, 178, 255)  # sunlit top lip
                if vpx[x, 101][3] > 128:
                    vpx[x, 101] = (106, 92, 74, 255)    # crisp cast overhang shadow
        vim.save(wallv_path)


# ==============================================================================
# 3. UPGRADE 22 INVENTORY/EQUIPMENT ICONS (14x14) + 5 SKILL ICONS (12x12)
#    Strictly ART_BIBLE.md: colored dark outlines (ZERO #000000), top-left light, unique silhouettes!
# ==============================================================================
ICON_PAL: dict[str, tuple[int, int, int, int]] = {
    ".": (0, 0, 0, 0),
    # Colored dark outlines per material (ZERO pure black!)
    "o": (74, 42, 28, 255),     # warm wood/leather outline
    "s": (48, 56, 74, 255),     # cool steel/slate outline
    "r": (96, 26, 30, 255),     # crimson/maroon outline
    "g": (36, 78, 42, 255),     # forest/emerald leaf outline
    "b": (36, 58, 98, 255),     # sapphire/mana/crystal outline
    "y": (112, 68, 22, 255),    # gold/honey/bread outline
    "v": (68, 34, 88, 255),     # violet/venom outline
    # Highlights & lights
    "W": (254, 250, 236, 255),  # warm cream-white specular shine
    "H": (255, 238, 150, 255),  # pale warm gold highlight
    "Y": (244, 198, 78, 255),   # bright gold
    "A": (212, 144, 48, 255),   # amber / brass / crust
    "O": (236, 118, 42, 255),   # orange flame / hi-potion
    "R": (204, 56, 48, 255),    # vibrant red tunic / potion
    "M": (148, 34, 42, 255),    # deep crimson shadow
    # Wood & leather
    "K": (196, 134, 84, 255),   # light oak / tan leather
    "k": (156, 98, 58, 255),    # mid chestnut wood/leather
    "d": (112, 66, 42, 255),    # deep shaded wood/leather
    "C": (228, 206, 166, 255),  # warm cream cloth / ivory / fleece
    "c": (188, 160, 122, 255),  # shaded cloth / bone
    # Metals & stone
    "S": (220, 232, 242, 255),  # gleaming silver highlight
    "I": (166, 182, 198, 255),  # mid steel/iron
    "T": (114, 128, 146, 255),  # cool slate-blue shadow
    "N": (76, 86, 108, 255),    # dark stone/iron shade
    # Crystal & water/mana
    "E": (152, 236, 255, 255),  # bright crystal cyan
    "L": (72, 164, 232, 255),   # sapphire blue
    "B": (48, 104, 184, 255),   # deep azure shadow
    # Emerald / slime / heal
    "P": (132, 224, 112, 255),  # bright spring green
    "Q": (72, 168, 76, 255),    # mid emerald green
    "q": (48, 118, 66, 255),    # cool teal-green shadow
    # Toxic / purple accent
    "U": (166, 98, 214, 255),
    "u": (112, 56, 152, 255),
}

# 22 Inventory & Equipment Icons (14x14 px exact ART_BIBLE.md §4!)
ICONS_14: dict[str, list[str]] = {
    # --- 4 ARMORS (distinct silhouettes!) ---
    "arm_cloth_tunic": [
        "..............",
        "...rrr..rrr...",
        "..rRRrrrrRRr..",
        ".rRRRRCCRRRRr.",
        ".rRWRRccRRMRr.",
        "..rrRRRRRRrr..",
        "...rRWRRRMr...",
        "...rRRRRRMr...",
        "...oKkYYkKo...",
        "...rRRRRRMr...",
        "...rRRMMMRr...",
        "..rRRRRMMMRr..",
        "..rrrrrrrrrr..",
        "..............",
    ],
    "arm_leather_vest": [
        "..............",
        "..ooo....ooo..",
        ".oKKko..okKKo.",
        ".oKWKooooKKdo.",
        "..oKKkYYkKdo..",
        "..oKKkAAkKdo..",
        "..oKWKKKKddo..",
        "..oKKkYYkKdo..",
        "..oKKkddkKdo..",
        "..oKkkkkdddo..",
        "..oKkddddkdo..",
        "...oooooooo...",
        "..............",
        "..............",
    ],
    "arm_iron_chainmail": [
        "..............",
        "..sss....sss..",
        ".sSSIs..sISSs.",
        ".sSWSssssITTs.",
        ".sISITSIITITs.",
        "..sSITSIITTs..",
        "..sITSIITITs..",
        "..sSITSIITTs..",
        "..oKkYYYYkKo..",
        "..sITSIITITs..",
        "..sTITSITTTs..",
        "..sTTNNNNTTs..",
        "...ssssssss...",
        "..............",
    ],
    "arm_stone_armor": [
        "..............",
        ".ssss....ssss.",
        "sSSIIssssIISSs",
        "sSWIINssNIITTs",
        ".sSIINYYNIITs.",
        "..sIINHYNITs..",
        "..sSIINNNITs..",
        "..sIINTTNITs..",
        "..sTTNNNNTTs..",
        "..sTTNYYNTTs..",
        "..sTNNNNNNTs..",
        "...sNNNNNNs...",
        "....ssssss....",
        "..............",
    ],
    # --- 6 WEAPONS (distinct silhouettes!) ---
    "wpn_starter_sword": [
        "..............",
        "..........oo..",
        ".........oKWo.",
        "........oKWWo.",
        ".......oKKko..",
        "......oKKko...",
        ".....oKKko....",
        "..oo.oKko.....",
        "..oKoKko......",
        "...oKko.......",
        "..oCkoKo......",
        ".oCdo.oo......",
        ".ooo..........",
        "..............",
    ],
    "wpn_iron_sword": [
        "..............",
        "..........ss..",
        ".........sSWs.",
        "........sSWIs.",
        ".......sSWIs..",
        "......sSWIs...",
        ".....sSWIs....",
        "..yy.sSIs.....",
        "..yYySIs......",
        "...yAYs.......",
        "..okoyYy......",
        ".oYdo.yy......",
        ".ooo..........",
        "..............",
    ],
    "wpn_steel_sword": [
        "..............",
        "..........ss..",
        ".........sEWs.",
        "........sEWSs.",
        ".......sEWISs.",
        "......sSWITs..",
        "..yy.sSWITs...",
        ".yHYsSWITs....",
        "..yyYSITs.....",
        "...yHYy.......",
        "..oBkyHYy.....",
        ".yHYo..yy.....",
        ".yyy..........",
        "..............",
    ],
    "wpn_crystal_sword": [
        "..............",
        "..........bb..",
        ".........bWEb.",
        "........bWEWb.",
        ".......bEWLEb.",
        "......bEWLBb..",
        "..bb.bEWLBb...",
        ".bWEbEWLb.....",
        "..bbEWLBb.....",
        "...bHYb.......",
        "..bLkbWEb.....",
        ".bWEb..bb.....",
        ".bbb..........",
        "..............",
    ],
    "wpn_iron_spear": [
        "..............",
        "..........ss..",
        ".........sSWs.",
        "........sSWIs.",
        "........sSITs.",
        ".......rRss...",
        "......okRr....",
        ".....okko.....",
        "....okko......",
        "...okko.......",
        "..okko........",
        ".okdo.........",
        ".ooo..........",
        "..............",
    ],
    "wpn_battle_axe": [
        "..............",
        "....ssss......",
        "..ssSWSSss....",
        ".sSWWWIIISs...",
        ".sSWIIToKoS...",
        ".sSIITokKo....",
        "..sITs.okko...",
        "...ss...okko..",
        ".........okko.",
        "..........okko",
        "...........oYo",
        "...........ooo",
        "..............",
        "..............",
    ],
    # --- 12 ITEMS (distinct silhouettes!) ---
    "item_potion": [
        "..............",
        ".....oooo.....",
        ".....oKKo.....",
        ".....ssss.....",
        ".....sSWs.....",
        "....rRWWrr....",
        "...rRWRRRRr...",
        "..rRWRRRRRMr..",
        "..rRRRRRRRMr..",
        "..rRRRRRRMMr..",
        "..rRRMMMMMMr..",
        "...rMMMMMMr...",
        "....rrrrrr....",
        "..............",
    ],
    "item_hi_potion": [
        "..............",
        ".....yyyy.....",
        ".....yHYy.....",
        "....rrYYrr....",
        "....rRRRRr....",
        "...yOOWWOYy...",
        "..yOWYYYYOOy..",
        "..yOWYYYYOOy..",
        "..yOYYYYOOOy..",
        "..yOOOOOOOAy..",
        "..yOOAAAAOAy..",
        "...yAAAAAAy...",
        "....yyyyyy....",
        "..............",
    ],
    "item_ether": [
        "..............",
        ".....oooo.....",
        ".....oKWo.....",
        ".....bbbb.....",
        "....bEWWLb....",
        "...bEWEELLb...",
        "..bEWELLLLBb..",
        "..bEELLLLBBb..",
        "...bLLLLBBb...",
        "....bLLBBb....",
        ".....bBBb.....",
        ".....bbbb.....",
        "..............",
        "..............",
    ],
    "item_bread_mila": [
        "..............",
        "..............",
        "....yyyyyy....",
        "..yyYHYHYYyy..",
        ".yYHAYHAYHAAy.",
        ".yYAAYAAYAAAy.",
        "yYAAKAAKAAKAAy",
        "yKKKAKKKAKKKky",
        "ykkkkkkkkkkkky",
        ".ykkddddddkky.",
        "..yyyyyyyyyy..",
        "..............",
        "..............",
        "..............",
    ],
    "item_fish": [
        "..............",
        "..............",
        ".....ssss.....",
        "...ssSWWSss.ss",
        "..sSWWWIIISsSs",
        ".sSWsWIIIIISs.",
        "sSWIIIIITTTIs.",
        ".sSITTTTITIsSs",
        "..ssITTTISs.ss",
        ".....sssss....",
        "..............",
        "..............",
        "..............",
        "..............",
    ],
    "item_grilled_fish": [
        "..............",
        "..........oo..",
        ".....oooo.oKo.",
        "...ooKYYKooKo.",
        "..oKYoYYoKKo..",
        ".oKYKoYYoKKdo.",
        ".oKKKoKKoKddo.",
        "..oKKdddddoo..",
        "...ooKddoo....",
        "..oKo.oo......",
        ".oKo..........",
        ".oo...........",
        "..............",
        "..............",
    ],
    "item_jelly": [
        "..............",
        "..............",
        "..............",
        "....gggggg....",
        "..ggPPWWPPgg..",
        ".gPPWWPPPPPPg.",
        ".gPPWPPPPPPQg.",
        "gPPPPPPPPPQQQg",
        "gPPPPPPQQQQQQg",
        "gPPQQQQQQqqqqg",
        ".gQQqqqqqqqqg.",
        "..gggggggggg..",
        "..............",
        "..............",
    ],
    "item_pelt": [
        "..............",
        ".oo........oo.",
        "oKko..oo..okKo",
        "oKWkooKKooKKdo",
        ".oKWKCCCCKKdo.",
        "..oKCCWWCCdo..",
        "..oKCCCCCCdo..",
        "..oKKCccCKdo..",
        ".oKKKkkkkkddo.",
        "oKKdooKKoodddo",
        "oKdo..oo..oddo",
        ".oo........oo.",
        "..............",
        "..............",
    ],
    "item_shard": [
        "..............",
        "......bb......",
        ".....bWEb.....",
        "....bWWEWb....",
        "...bWWEELBb...",
        "...bEWLLBBb...",
        "..bEEWLLBBBb..",
        "..bEELLLBBBb..",
        "...bELLBBBb...",
        "...bLLBBBBb...",
        "....bLBBBb....",
        ".....bBBb.....",
        "......bb......",
        "..............",
    ],
    "item_honey": [
        "..............",
        "....rrrrrr....",
        "...rRWRRRRr...",
        "...yyyyyyyy...",
        "..yYHYHHYYHy..",
        "..yYAYYAAYYy..",
        ".oKKkYAAYkkKo.",
        ".oKWKKYYKKkdo.",
        ".oKWKKKKKKddo.",
        ".oKKKKKKKKddo.",
        "..oKKkkkkddo..",
        "...oKdddddo...",
        "....oooooo....",
        "..............",
    ],
    "item_ore": [
        "..............",
        "..............",
        "....ssssss....",
        "..ssSIIITIss..",
        ".sSWIIYHYITTs.",
        ".sSIIITYYTTNs.",
        "sSITYHYTTTNNNs",
        "sIITTYTTTSWNNs",
        "sITTTTTTTINNNs",
        ".sTTNNNNNNNNs.",
        "..ssssssssss..",
        "..............",
        "..............",
        "..............",
    ],
    "item_tusk": [
        "..............",
        "..........oo..",
        ".........oWWo.",
        "........oWWCo.",
        ".......oWWCCo.",
        "......oWWCCco.",
        ".....oWWCCco..",
        "....oWWCCco...",
        "...oWCCcoo....",
        "..oCCcoko.....",
        ".oCcdokdo.....",
        ".ooodooo......",
        "..ooo.........",
        "..............",
    ],
}

# 5 Skill Icons (12x12 px crisp colored outlines — fits HUD/Journal/Touch buttons cleanly)
ICONS_12: dict[str, list[str]] = {
    "fire": [
        ".....rr.....",
        "....rOOr....",
        "....rOYr....",
        "...rOYYOr...",
        "..rOYWWYOr..",
        ".rOOYWWYYOr.",
        ".rOYYWWYYOr.",
        ".rOYYWWYYOr.",
        "..rOYYYYOr..",
        "..rROOOORr..",
        "...rrrrrr...",
        "............",
    ],
    "venom": [
        ".....gg.....",
        "....gPPg....",
        "...gPWPPg...",
        "..gPWWPPQg..",
        "..gPPPPQQg..",
        ".gPPUPPPQQg.",
        ".gPUUUPQQqg.",
        ".gPPUUPQqqg.",
        "..gQQQQqqg..",
        "...gqqqqg...",
        "....gggg....",
        "............",
    ],
    "nova": [
        ".....bb.....",
        "....bEEb....",
        ".bb.bWEb.bb.",
        ".bEbEWWEbEb.",
        "..bEEWWEWb..",
        "bbEEWWWWEEbb",
        ".bEEWWWWEEb.",
        "..bEWLLWEb..",
        ".bEbELLLbEb.",
        ".bb.bLLb.bb.",
        "....bBBb....",
        ".....bb.....",
    ],
    "heal": [
        "....gggg....",
        "....gPPg....",
        "....gPWg....",
        ".ggggPWgggg.",
        ".gPPPWWPPQg.",
        ".gPPWWWWPQg.",
        ".gPPPWWQQqg.",
        ".ggggQQgggg.",
        "....gQQg....",
        "....gqqg....",
        "....gggg....",
        "............",
    ],
    "holy": [
        ".....yy.....",
        "....yHYy....",
        "....yWYy....",
        ".yy.yWYy.yy.",
        ".yHyHWWYyHy.",
        "yYHHWWWWYHYy",
        ".yHYWWWWYHy.",
        ".yy.yWYy.yy.",
        "....yHYy....",
        "....yAYy....",
        "....yyyy....",
        "............",
    ],
}


def draw_icon(rows: list[str]) -> Image.Image:
    h = len(rows)
    w = len(rows[0])
    im = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = im.load()
    for y, row in enumerate(rows):
        for x, ch in enumerate(row):
            px[x, y] = ICON_PAL[ch]
    return im


def upgrade_icons() -> None:
    UI_DIR.mkdir(parents=True, exist_ok=True)
    for name, rows in ICONS_14.items():
        assert len(rows) == 14 and all(len(r) == 14 for r in rows), f"{name} not 14x14!"
        draw_icon(rows).save(UI_DIR / f"ic_{name}.png")
    for name, rows in ICONS_12.items():
        assert len(rows) == 12 and all(len(r) == 12 for r in rows), f"{name} not 12x12!"
        draw_icon(rows).save(UI_DIR / f"ic_{name}.png")


# ==============================================================================
# Preview Sheet for Self-Review Gate!
# ==============================================================================
def render_preview() -> None:
    PREVIEW_DIR.mkdir(parents=True, exist_ok=True)
    canvas = Image.new("RGBA", (1320, 920), (34, 38, 48, 255))
    d = ImageDraw.Draw(canvas)
    d.text((14, 10), "T-09 SELF-REVIEW: UPGRADED BRIDGES, ACADEMY WALLS/GATE, & 27 ART_BIBLE ICONS", fill=(255, 236, 150, 255))

    # Row 1: Bridges (forest_0, lake_0, river_2, snow_0, swamp_0) at 2x
    d.text((14, 34), "1. Upgraded Bridges (2x): forest_0 (moss), lake_0 (oak), swamp_0 (mossy), river_2 (3/4 pilings), snow_0 (frosted)", fill=(215, 230, 250, 255))
    bx = 14
    for bn in ("forest_0.png", "lake_0.png", "swamp_0.png", "river_2.png", "snow_0.png"):
        im = Image.open(GODOT_BRIDGES / bn).convert("RGBA")
        sc = 2 if im.height <= 144 else 1
        if im.width > 160:
            sc = 2
        up = im.resize((im.width * sc, im.height * sc), Image.Resampling.NEAREST)
        canvas.alpha_composite(up, (bx, 58))
        d.text((bx, 58 + up.height + 4), bn[:-4], fill=(200, 212, 230, 255))
        bx += up.width + 16

    # Row 2: Unified City & Academy Walls (2x)
    wy = 376
    d.text((14, wy), "2. Unified City & Academy Walls (2x): citywall_h, citywall_v, citywall_tower, acad_wall (unified!), acad_gate (unified!)", fill=(215, 230, 250, 255))
    wx = 14
    for wn in ("sp_b_citywall_h.png", "sp_b_citywall_v.png", "sp_b_citywall_tower.png", "sp_b_acad_wall.png", "sp_b_acad_gate.png"):
        im = Image.open(BUILDINGS_DIR / wn).convert("RGBA")
        sc = 2 if im.height <= 110 else 1
        up = im.resize((im.width * sc, im.height * sc), Image.Resampling.NEAREST)
        d.rectangle([wx - 2, wy + 22, wx + up.width + 1, wy + 24 + up.height], fill=(66, 86, 62, 255))
        canvas.alpha_composite(up, (wx, wy + 23))
        d.text((wx, wy + 24 + up.height + 3), wn.replace("sp_b_", "")[:-4], fill=(200, 212, 230, 255))
        wx += up.width + 18

    # Row 3: 27 Upgraded Icons (3x Nearest on parchment slots)
    iy = 636
    d.text((14, iy), "3. Upgraded 22 Inventory Icons (14x14) + 5 Skill Icons (12x12) [3x Nearest on parchment, 0 black outlines]", fill=(215, 230, 250, 255))
    all_ic = list(ICONS_14.keys()) + list(ICONS_12.keys())
    cols = 9
    cw, ch = 142, 82
    for idx, name in enumerate(all_ic):
        r, c = divmod(idx, cols)
        x = 14 + c * cw
        y = iy + 24 + r * ch
        d.rectangle([x, y, x + cw - 8, y + ch - 8], fill=(224, 206, 172, 255), outline=(108, 76, 46, 255))
        im = Image.open(UI_DIR / f"ic_{name}.png").convert("RGBA")
        up = im.resize((im.width * 3, im.height * 3), Image.Resampling.NEAREST)
        canvas.alpha_composite(up, (x + 10, y + 6))
        d.text((x + 6, y + 52), name.replace("item_", "").replace("wpn_", "").replace("arm_", ""), fill=(48, 32, 20, 255))

    out = PREVIEW_DIR / "t09_assets_self_review.png"
    canvas.save(out)
    print("Saved self-review preview:", out)


def main() -> None:
    upgrade_bridges()
    upgrade_walls()
    upgrade_icons()
    render_preview()
    print("T-09 asset upgrade completed cleanly!")


if __name__ == "__main__":
    main()

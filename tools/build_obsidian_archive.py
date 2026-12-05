#!/usr/bin/env python3
"""Generator otomatis Vault Obsidian + Quartz 4 untuk Legenda Lumina (`lumina-archive/`).

Menghasilkan ensiklopedia interaktif bergaya Genshin Impact Archive langsung dari sumber
data nyata game (`godot/data/*.tres`, `godot/core/*_database.gd`, `godot/localization/lumina.csv`,
`godot/assets/rig/**`, dan `godot/assets/art/**`) lengkap dengan:
  - Pratinjau pixel-art tajam nearest-neighbor di `lumina-archive/_media/`
  - Kartu grid `> [!archive-grid]` & kartu profil `> [!entity-card]` (100% Markdown asli Obsidian & Quartz 4)
  - Jaringan `[[Wikilink]]` timbal-balik antar Wilayah <-> Monster <-> Item <-> Resep <-> Tokoh
  - Pelindung blok `<!-- CATATAN_MULAI --> ... <!-- CATATAN_AKHIR -->` agar catatan manual pemilik aman

Jalankan kapan saja:
    python3 tools/build_obsidian_archive.py
"""

from __future__ import annotations

import csv
import json
import re
import shutil
from pathlib import Path
import numpy as np
from PIL import Image

ROOT = Path(__file__).resolve().parent.parent
GODOT = ROOT / "godot"
VAULT = ROOT / "lumina-archive"
MEDIA = VAULT / "_media"

NOTE_START = "<!-- CATATAN_MULAI -->"
NOTE_END = "<!-- CATATAN_AKHIR -->"
DEFAULT_NOTE_BODY = "_Tulis catatan ide, revisi aset, atau lore tambahan di sini (tidak akan tertimpa saat generator dijalankan ulang)._"


def load_localization() -> dict[str, str]:
    loc: dict[str, str] = {}
    csv_path = GODOT / "localization/lumina.csv"
    if not csv_path.exists():
        return loc
    with csv_path.open("r", encoding="utf-8") as f:
        reader = csv.reader(f)
        header = next(reader, None)
        if not header:
            return loc
        for row in reader:
            if len(row) >= 2 and row[0].strip():
                loc[row[0].strip()] = row[1].strip()
    return loc


def tr(loc: dict[str, str], key: str, fallback: str = "") -> str:
    if not key:
        return fallback
    return loc.get(key, fallback or key)


def safe_title(name: str) -> str:
    cleaned = re.sub(r'[\\/:*?"<>|#\[\]]', "-", name).strip()
    return re.sub(r"\s+", " ", cleaned)


def preserve_user_notes(md_path: Path) -> str:
    if not md_path.exists():
        return DEFAULT_NOTE_BODY
    txt = md_path.read_text(encoding="utf-8")
    i0 = txt.find(NOTE_START)
    i1 = txt.find(NOTE_END)
    if i0 != -1 and i1 != -1 and i1 > i0:
        inner = txt[i0 + len(NOTE_START) : i1].strip()
        if inner:
            return inner
    return DEFAULT_NOTE_BODY


def write_note(rel_path: str, frontmatter: dict[str, object], body: str, with_notes: bool = True) -> None:
    md_path = VAULT / rel_path
    md_path.parent.mkdir(parents=True, exist_ok=True)
    user_notes = preserve_user_notes(md_path) if with_notes else ""

    fm_lines = ["---"]
    for k, v in frontmatter.items():
        if isinstance(v, list):
            fm_lines.append(f"{k}:")
            for item in v:
                fm_lines.append(f'  - "{item}"')
        elif isinstance(v, bool):
            fm_lines.append(f"{k}: {'true' if v else 'false'}")
        elif isinstance(v, (int, float)):
            fm_lines.append(f"{k}: {v}")
        else:
            escaped = str(v).replace('"', '\\"')
            fm_lines.append(f'{k}: "{escaped}"')
    fm_lines.append("---")

    full = "\n".join(fm_lines) + "\n\n" + body.strip() + "\n"
    if with_notes:
        full += f"\n---\n\n## Catatan Desain\n\n{NOTE_START}\n{user_notes}\n{NOTE_END}\n"
    md_path.write_text(full, encoding="utf-8")


def trim_and_upscale(im: Image.Image, target_min: int = 56, max_scale: int = 4, pad: int = 2) -> Image.Image:
    im = im.convert("RGBA")
    bbox = im.getbbox()
    if bbox:
        im = im.crop(bbox)
    w, h = im.size
    if pad > 0:
        canvas = Image.new("RGBA", (w + pad * 2, h + pad * 2), (0, 0, 0, 0))
        canvas.paste(im, (pad, pad))
        im = canvas
        w, h = im.size
    longest = max(w, h, 1)
    scale = 1
    while longest * scale < target_min and scale < max_scale:
        scale += 1
    if scale > 1:
        im = im.resize((w * scale, h * scale), Image.Resampling.NEAREST)
    return im


def save_icon_preview(src: Path, out_name: str, target_min: int = 56, max_scale: int = 4) -> str:
    MEDIA.mkdir(parents=True, exist_ok=True)
    if not src.exists():
        return ""
    im = Image.open(src)
    out = trim_and_upscale(im, target_min=target_min, max_scale=max_scale, pad=2)
    out.save(MEDIA / out_name)
    return out_name


def extract_rig_preview(skin_name: str, out_name: str) -> tuple[str, tuple[int, int]]:
    MEDIA.mkdir(parents=True, exist_ok=True)
    rig_dir = GODOT / "assets/rig" / skin_name
    meta_p = rig_dir / "anim_meta.json"
    sheet_p = rig_dir / "sheet.png"
    if not meta_p.exists() or not sheet_p.exists():
        return "", (0, 0)
    meta = json.loads(meta_p.read_text(encoding="utf-8"))
    sheet = Image.open(sheet_p).convert("RGBA")
    cell = int(meta.get("cell", 88))
    crop_box = (0, 0, min(cell, sheet.width), min(cell, sheet.height))
    packed = meta.get("packed", {})
    rects = meta.get("rects", [])
    if isinstance(packed, dict) and "S_idle" in packed and packed["S_idle"]:
        ridx = int(packed["S_idle"][0])
        if 0 <= ridx < len(rects):
            r = rects[ridx]
            # format rect: [sheet_idx, x, y, w, h, ox, oy]
            rx, ry, rw, rh = int(r[1]), int(r[2]), max(1, int(r[3])), max(1, int(r[4]))
            crop_box = (rx, ry, rx + rw, ry + rh)
    frame = sheet.crop(crop_box)
    bbox = frame.getbbox()
    orig_size = (bbox[2] - bbox[0], bbox[3] - bbox[1]) if bbox else frame.size
    out = trim_and_upscale(frame, target_min=76, max_scale=3, pad=3)
    out.save(MEDIA / out_name)
    return out_name, orig_size


def extract_sheet_cell_preview(src: Path, frame_size: tuple[int, int], out_name: str) -> tuple[str, tuple[int, int]]:
    MEDIA.mkdir(parents=True, exist_ok=True)
    if not src.exists():
        return "", (0, 0)
    sheet = Image.open(src).convert("RGBA")
    fw, fh = frame_size
    if fw <= 0 or fh <= 0 or fw > sheet.width or fh > sheet.height:
        fw, fh = min(sheet.width, 64), min(sheet.height, 64)
    cell = sheet.crop((0, 0, fw, fh))
    if not cell.getbbox():
        # cari sel pertama yang punya isi
        for gy in range(0, sheet.height, fh):
            for gx in range(0, sheet.width, fw):
                cand = sheet.crop((gx, gy, min(sheet.width, gx + fw), min(sheet.height, gy + fh)))
                if cand.getbbox():
                    cell = cand
                    break
            if cell.getbbox():
                break
    bbox = cell.getbbox()
    orig_size = (bbox[2] - bbox[0], bbox[3] - bbox[1]) if bbox else (fw, fh)
    out = trim_and_upscale(cell, target_min=76, max_scale=3, pad=3)
    out.save(MEDIA / out_name)
    return out_name, orig_size


def parse_tres(path: Path) -> dict[str, object]:
    txt = path.read_text(encoding="utf-8")
    data: dict[str, object] = {"_ext": {}}
    ext_map: dict[str, str] = {}
    for m in re.finditer(r'\[ext_resource\s+type="[^"]+"\s+path="([^"]+)"\s+id="([^"]+)"\]', txt):
        ext_map[m.group(2)] = m.group(1)
    data["_ext"] = ext_map

    in_res = False
    for raw_line in txt.splitlines():
        line = raw_line.strip()
        if line == "[resource]":
            in_res = True
            continue
        if not in_res or not line or "=" not in line:
            continue
        k, v = [p.strip() for p in line.split("=", 1)]
        if v.startswith('&"') and v.endswith('"'):
            data[k] = v[2:-1]
        elif v.startswith('"') and v.endswith('"'):
            data[k] = v[1:-1]
        elif v in ("true", "false"):
            data[k] = v == "true"
        elif v.startswith("Vector2i(") and v.endswith(")"):
            nums = [int(x.strip()) for x in v[9:-1].split(",")]
            data[k] = (nums[0], nums[1])
        elif v.startswith("ExtResource("):
            eid = v.split('"')[1]
            data[k] = ext_map.get(eid, "")
        else:
            try:
                data[k] = int(v) if "." not in v else float(v)
            except ValueError:
                data[k] = v
    return data


def stars(n: int) -> str:
    n = max(1, min(5, n))
    return "★" * n


def scan_res_usage() -> dict[str, int]:
    counts: dict[str, int] = {}
    res_re = re.compile(r"res://[A-Za-z0-9_./-]+")
    for ext in ("*.tscn", "*.tres", "*.gd"):
        for p in GODOT.rglob(ext):
            if "addons/" in p.as_posix():
                continue
            try:
                txt = p.read_text(encoding="utf-8", errors="ignore")
            except OSError:
                continue
            for m in res_re.findall(txt):
                counts[m] = counts.get(m, 0) + 1
    return counts


def parse_recipes_from_craft_logic() -> dict[str, dict[str, int]]:
    """result_id -> {ingredient_id: qty}"""
    p = GODOT / "core/craft_logic.gd"
    out: dict[str, dict[str, int]] = {}
    if not p.exists():
        return out
    txt = p.read_text(encoding="utf-8")
    for block in re.findall(r"\{[^{}]*\"result_id\"[^{}]*\"ingredients\"\s*:\s*\{[^{}]*\}[^{}]*\}", txt, flags=re.S):
        rm = re.search(r'"result_id"\s*:\s*&?"([^"]+)"', block)
        im = re.search(r'"ingredients"\s*:\s*\{([^}]*)\}', block)
        if rm and im:
            ing: dict[str, int] = {}
            for km in re.finditer(r'"([^"]+)"\s*:\s*(\d+)', im.group(1)):
                ing[km.group(1)] = int(km.group(2))
            out[rm.group(1)] = ing
    return out


def parse_meals() -> list[dict[str, object]]:
    p = GODOT / "core/cooking_database.gd"
    meals: list[dict[str, object]] = []
    if not p.exists():
        return meals
    txt = p.read_text(encoding="utf-8")
    # Cari semua blok dictionary resep yang memiliki name_key & heal_hp
    pos = 0
    while True:
        idx = txt.find('"name_key": "meal_', pos)
        if idx == -1:
            break
        start = txt.rfind("{", 0, idx)
        # cari penutup dictionary resep level luar
        depth = 0
        end = start
        for i in range(start, len(txt)):
            if txt[i] == "{":
                depth += 1
            elif txt[i] == "}":
                depth -= 1
                if depth == 0:
                    end = i + 1
                    break
        block = txt[start:end]
        pos = end
        entry: dict[str, object] = {}
        for key in ("id", "name_key", "desc_key", "buff_name_key"):
            m = re.search(rf'"{key}"\s*:\s*&?"([^"]+)"', block)
            if m:
                entry[key] = m.group(1)
        for key in ("heal_hp", "restore_mp", "attack_bonus", "defense_bonus"):
            m = re.search(rf'"{key}"\s*:\s*(\d+)', block)
            entry[key] = int(m.group(1)) if m else 0
        for key in ("restore_stamina", "duration_sec", "speed_mult", "stamina_regen_mult"):
            m = re.search(rf'"{key}"\s*:\s*([0-9.]+)', block)
            entry[key] = float(m.group(1)) if m else 0.0
        im = re.search(r'"ingredients"\s*:\s*\{([^}]*)\}', block)
        ing: dict[str, int] = {}
        if im:
            for km in re.finditer(r'"([^"]+)"\s*:\s*(\d+)', im.group(1)):
                ing[km.group(1)] = int(km.group(2))
        entry["ingredients"] = ing
        meals.append(entry)
    return meals


def parse_npc_skins_and_schedules() -> tuple[dict[str, str], set[str], dict[str, list[str]]]:
    npc_gd = (GODOT / "systems/npc/npc.gd").read_text(encoding="utf-8")
    skin_map: dict[str, str] = {}
    exclusive: set[str] = set()

    m_ex = re.search(r"const EXCLUSIVE_STORY_SKINS:\s*Dictionary\s*=\s*\{([^}]+)\}", npc_gd, re.S)
    if m_ex:
        for km in re.finditer(r'"([^"]+)"\s*:\s*"([^"]+)"', m_ex.group(1)):
            exclusive.add(km.group(1))
            skin_map[km.group(1)] = km.group(2)

    m_ov = re.search(r"const PIXEL_KIT_SKIN_OVERRIDES:\s*Dictionary\s*=\s*\{([^}]+)\}", npc_gd, re.S)
    if m_ov:
        for km in re.finditer(r'"([^"]+)"\s*:\s*"([^"]+)"', m_ov.group(1)):
            skin_map[km.group(1)] = km.group(2)

    sched_gd = (GODOT / "core/npc_schedule_database.gd").read_text(encoding="utf-8")
    activities: dict[str, list[str]] = {}
    for m_np in re.finditer(r'"([A-Za-z0-9_]+)"\s*:\s*\[(.*?)\]\s*,', sched_gd, re.S):
        npc_id = m_np.group(1)
        acts = re.findall(r'"activity"\s*:\s*"([^"]+)"', m_np.group(2))
        if acts:
            activities[npc_id] = list(dict.fromkeys(acts))
    return skin_map, exclusive, activities


def scan_npcs_by_map(loc: dict[str, str]) -> dict[str, list[dict[str, str]]]:
    """Memindai peta .tscn untuk mengetahui NPC siapa saja yang tinggal di tiap wilayah."""
    by_map: dict[str, list[dict[str, str]]] = {}
    maps_dir = GODOT / "maps"
    for tscn in sorted(list(maps_dir.glob("*.tscn")) + list((maps_dir / "interiors").glob("*.tscn"))):
        rid = tscn.stem
        txt = tscn.read_text(encoding="utf-8", errors="ignore")
        # Cari instance NpcActor (memiliki npc_name_key atau parent="YSorted" + npc.tscn)
        blocks = txt.split("\n[node ")
        found: list[dict[str, str]] = []
        for b in blocks[1:]:
            if "npc_name_key" in b or "MuridAkademi" in b or 'instance=ExtResource(' in b and ("Tetua" in b or "Pak" in b or "Bu" in b or "Guru" in b or "Penjaga" in b or "Lina" in b or "Pendeta" in b or "Kapten" in b):
                nm = re.search(r'^name="([^"]+)"', b)
                km = re.search(r'npc_name_key\s*=\s*"([^"]+)"', b)
                if nm:
                    node_id = nm.group(1)
                    if node_id.startswith(("Tree", "Nat", "Village", "Acad", "Door", "To", "From", "House", "Chest", "City")):
                        continue
                    disp = tr(loc, km.group(1), node_id) if km else node_id
                    found.append({"id": node_id, "display": disp})
        if found:
            by_map[rid] = found
    return by_map


def inspect_png_stats(png_path: Path) -> tuple[int, int, int, int]:
    arr = np.array(Image.open(png_path).convert("RGBA"))
    h, w, _ = arr.shape
    mask = arr[:, :, 3] > 0
    if not np.any(mask):
        return w, h, 0, 0
    rgb = arr[:, :, :3][mask]
    pure_black = int(np.sum((rgb[:, 0] == 0) & (rgb[:, 1] == 0) & (rgb[:, 2] == 0)))
    packed_rgb = (rgb[:, 0].astype(np.uint32) << 16) | (rgb[:, 1].astype(np.uint32) << 8) | rgb[:, 2].astype(np.uint32)
    uniq_colors = int(np.unique(packed_rgb).size)
    return w, h, uniq_colors, pure_black


def main() -> None:
    # Bersihkan _media lama agar tidak ada gambar yatim, tapi JANGAN hapus folder .md supaya catatan pemilik aman!
    if MEDIA.exists():
        shutil.rmtree(MEDIA)
    MEDIA.mkdir(parents=True, exist_ok=True)

    loc = load_localization()
    usage = scan_res_usage()
    craft_recipes = parse_recipes_from_craft_logic()
    meals = parse_meals()
    npc_skin_map, exclusive_npcs, npc_activities = parse_npc_skins_and_schedules()
    npcs_by_map = scan_npcs_by_map(loc)

    # ------------------------------------------------------------------
    # PETA NAMA HALAMAN KANONIK (UNTUK [[WIKILINK]] LINTAS KATEGORI)
    # ------------------------------------------------------------------
    item_titles: dict[str, str] = {}
    weapon_titles: dict[str, str] = {}
    armor_titles: dict[str, str] = {}
    region_titles: dict[str, str] = {}
    fish_titles: dict[str, str] = {}
    enemy_titles: dict[str, str] = {}

    # 0. Muat Item, Senjata, Zirah dulu agar namanya siap dirujuk
    items_data: list[dict[str, object]] = []
    for p in sorted((GODOT / "data/items").glob("*.tres")):
        d = parse_tres(p)
        iid = str(d.get("id", p.stem))
        title = safe_title(tr(loc, str(d.get("name_key", "")), iid))
        d["_id"] = iid
        d["_title"] = title
        d["_desc"] = tr(loc, str(d.get("description_key", "")), "Barang petualangan Benua Lumina.")
        icon_src = GODOT / f"assets/art/ui/ic_item_{iid}.png"
        if not icon_src.exists():
            icon_src = GODOT / "assets/art/ui/ic_potion.png"
        d["_img"] = save_icon_preview(icon_src, f"item_{iid}.png")
        item_titles[iid] = title
        items_data.append(d)

    weapons_data: list[dict[str, object]] = []
    for p in sorted((GODOT / "data/weapons").glob("*.tres")):
        d = parse_tres(p)
        wid = str(d.get("id", p.stem))
        title = safe_title(tr(loc, str(d.get("name_key", "")), wid))
        d["_id"] = wid
        d["_title"] = title
        d["_desc"] = tr(loc, str(d.get("description_key", "")), "Senjata tempur jarak dekat.")
        icon_src = GODOT / f"assets/art/ui/ic_wpn_{wid}.png"
        if not icon_src.exists():
            icon_src = GODOT / "assets/art/ui/ic_sword_big.png"
        d["_img"] = save_icon_preview(icon_src, f"wpn_{wid}.png")
        atk = int(d.get("damage_bonus", 0))
        d["_stars"] = 5 if atk >= 16 else (4 if atk >= 11 else (3 if atk >= 7 else 2))
        weapon_titles[wid] = title
        weapons_data.append(d)
    weapons_data.sort(key=lambda x: int(x.get("damage_bonus", 0)))

    armors_data: list[dict[str, object]] = []
    for p in sorted((GODOT / "data/armors").glob("*.tres")):
        d = parse_tres(p)
        aid = str(d.get("id", p.stem))
        title = safe_title(tr(loc, str(d.get("name_key", "")), aid))
        d["_id"] = aid
        d["_title"] = title
        d["_desc"] = tr(loc, str(d.get("description_key", "")), "Pelindung tubuh petualang.")
        icon_src = GODOT / f"assets/art/ui/ic_arm_{aid}.png"
        d["_img"] = save_icon_preview(icon_src, f"arm_{aid}.png")
        df = int(d.get("defense_bonus", 0))
        d["_stars"] = 5 if df >= 9 else (4 if df >= 6 else (3 if df >= 3 else 2))
        armor_titles[aid] = title
        armors_data.append(d)
    armors_data.sort(key=lambda x: int(x.get("defense_bonus", 0)))

    # Wilayah (16 lokasi RegionCodexDatabase)
    regions_spec = [
        ("village", "map_village", "atlas_village_lore", "Desa & Pemukiman", "carp_village"),
        ("training_glade", "map_training_glade", "atlas_glade_lore", "Hutan & Lembah", ""),
        ("forest", "map_forest", "atlas_forest_lore", "Hutan & Lembah", ""),
        ("deepwood", "map_deepwood", "atlas_deepwood_lore", "Hutan & Lembah", ""),
        ("river", "map_river", "atlas_river_lore", "Perairan & Rawa", "barbel_river"),
        ("lake", "map_lake", "atlas_lake_lore", "Perairan & Rawa", "gourami_lake"),
        ("meadow", "map_meadow", "atlas_meadow_lore", "Padang & Pegunungan", ""),
        ("cave", "map_cave", "atlas_cave_lore", "Gua & Reruntuhan", ""),
        ("swamp", "map_swamp", "atlas_swamp_lore", "Perairan & Rawa", "catfish_swamp"),
        ("snow", "map_snow", "atlas_snow_lore", "Padang & Pegunungan", "trout_snow"),
        ("road", "map_road", "atlas_road_lore", "Jalur Kafilah", ""),
        ("kgate", "map_kgate", "atlas_kgate_lore", "Ibu Kota Lumina", ""),
        ("kpasar", "map_kpasar", "atlas_kpasar_lore", "Ibu Kota Lumina", ""),
        ("kpermukiman", "map_kpermukiman", "atlas_kpermukiman_lore", "Ibu Kota Lumina", ""),
        ("kakademi", "map_kakademi", "atlas_kakademi_lore", "Ibu Kota Lumina", "arowana_lumina"),
        ("kbawah", "map_kbawah", "atlas_kbawah_lore", "Ibu Kota Lumina", ""),
    ]
    for rid, nkey, _, _, _ in regions_spec:
        region_titles[rid] = safe_title(tr(loc, nkey, rid))
    region_titles["arena"] = safe_title(tr(loc, "map_arena", "Gelanggang Kota"))

    seamless_pairs = [
        ("village", "lake"), ("village", "meadow"), ("village", "forest"),
        ("forest", "deepwood"), ("forest", "river"), ("river", "swamp"),
        ("meadow", "snow"), ("lake", "road"), ("road", "kgate"),
        ("kgate", "kpasar"), ("kpasar", "kakademi"), ("kpasar", "kbawah"), ("kpasar", "kpermukiman"),
    ]

    # Spesies Ikan
    fish_specs = [
        ("carp_village", "fish_sp_carp_name", "fish_sp_carp_desc", ["village", "meadow", "forest", "road"], "18–36 cm", 2, 3),
        ("gourami_lake", "fish_sp_gourami_name", "fish_sp_gourami_desc", ["lake", "kgate", "kpasar", "kpermukiman", "kakademi", "kbawah"], "24–48 cm", 4, 3),
        ("barbel_river", "fish_sp_barbel_name", "fish_sp_barbel_desc", ["river", "deepwood"], "22–45 cm", 4, 3),
        ("catfish_swamp", "fish_sp_catfish_name", "fish_sp_catfish_desc", ["swamp"], "30–64 cm", 6, 4),
        ("trout_snow", "fish_sp_trout_name", "fish_sp_trout_desc", ["snow"], "28–58 cm", 7, 4),
        ("arowana_lumina", "fish_sp_arowana_name", "fish_sp_arowana_desc", ["kakademi", "lake"], "52–88 cm", 12, 5),
    ]
    fish_icon = save_icon_preview(GODOT / "assets/art/ui/ic_item_fish.png", "fish_badge.png")
    for fid, nkey, _, _, _, _, _ in fish_specs:
        fish_titles[fid] = safe_title(tr(loc, nkey, fid))

    # Monster & Bos (otomatis baca semua .tres yang ada di godot/data/enemies/)
    enemy_habitat_map = {
        "shroom": "forest", "plant": "meadow", "wisp": "lake", "skel": "cave",
        "ghost": "deepwood", "slaver": "road", "bandit_archer": "deepwood",
        "mimic": "cave", "golem": "deepwood", "golemi": "snow",
        "squeen": "deepwood", "slaver_captain": "arena", "golemk": "cave",
        "samurai": "meadow", "witch": "swamp", "kryos": "snow",
    }
    rig_skin_upgrades = {
        "bandit_grunt": "bandit_grunt_v7",
        "bandit2": "bandit2_v7",
        "skel_archer": "skel_archer_v7",
    }
    ember_tres: dict[str, object] = {}
    golem_tres: dict[str, object] = {}
    enemies_data: list[dict[str, object]] = []
    for p in sorted((GODOT / "data/enemies").glob("*.tres")):
        d = parse_tres(p)
        eid = str(d.get("id", p.stem))
        if eid == "ember_slime" and (ROOT / "docs/previews/ember_slime_sheet_preview.png").exists():
            ember_tres = d
            enemy_titles["ember_slime"] = "Slime Bara (Ember Slime)"
            continue
        if eid == "golem" and (ROOT / "docs/previews/stone_golem_sheet_preview.png").exists():
            golem_tres = d
            enemy_titles["golem"] = safe_title(tr(loc, str(d.get("name_key", "")), "Golem"))
            continue
        title = safe_title(tr(loc, str(d.get("name_key", "")), eid.capitalize()))
        d["_id"] = eid
        d["_title"] = title
        is_boss = bool(d.get("is_boss", False))
        hp = int(d.get("max_hp", 20))
        d["_stars"] = 5 if is_boss else (4 if hp >= 80 else (3 if hp >= 40 else 2))
        hab_rid = enemy_habitat_map.get(eid, "forest")
        d["_habitat_rid"] = hab_rid

        rig_skin = str(d.get("rig_skin", ""))
        if not rig_skin and eid == "skel":
            rig_skin = "skel_archer_v7"
        elif not rig_skin and eid == "slaver":
            rig_skin = "bandit_grunt_v7"
        elif not rig_skin and eid == "bandit_archer":
            rig_skin = "bandit_archer_v7"
        elif not rig_skin and eid == "slaver_captain":
            rig_skin = "bandit2_v7"
        rig_skin = rig_skin_upgrades.get(rig_skin, rig_skin)

        img_name = ""
        orig_sz = (0, 0)
        if rig_skin and (GODOT / "assets/rig" / rig_skin / "sheet.png").exists():
            img_name, orig_sz = extract_rig_preview(rig_skin, f"enemy_{eid}.png")
            d["_render_mode"] = f"PixelKitRig (`{rig_skin}`)"
        else:
            sp_rel = str(d.get("sprite_sheet", "")).replace("res://", "")
            sp_path = GODOT / sp_rel if sp_rel else (GODOT / f"assets/art/monsters/esh_{eid}.png")
            fsize = d.get("frame_size", (48, 48))
            if not isinstance(fsize, tuple):
                fsize = (48, 48)
            img_name, orig_sz = extract_sheet_cell_preview(sp_path, fsize, f"enemy_{eid}.png")
            d["_render_mode"] = f"Sprite Sheet (`{sp_path.name}`)"
        d["_img"] = img_name
        d["_orig_sz"] = orig_sz
        enemy_titles[eid] = title
        enemies_data.append(d)
    enemies_data.sort(key=lambda x: (not bool(x.get("is_boss", False)), int(x.get("max_hp", 0))))

    def link_item_or_equip(any_id: str) -> str:
        if any_id in item_titles:
            return f"[[{item_titles[any_id]}]]"
        if any_id in weapon_titles:
            return f"[[{weapon_titles[any_id]}]]"
        if any_id in armor_titles:
            return f"[[{armor_titles[any_id]}]]"
        return f"`{any_id}`"

    # ==================================================================
    # 01 - PERLENGKAPAN & JURUS
    # ==================================================================
    wpn_cards: list[str] = []
    for w in weapons_data:
        wid = str(w["_id"])
        wtitle = str(w["_title"])
        st = stars(int(w["_stars"]))
        img = str(w["_img"])
        atk = int(w.get("damage_bonus", 0))
        price = int(w.get("price", 0))
        wpn_cards.append(f"> - ![[{img}]]\n>   **[[{wtitle}]]**\n>   `{st}` · ATK +{atk} · {price} G")

        rec = craft_recipes.get(wid, {})
        rec_md = "_Senjata awal / beli di pandai besi._"
        if rec:
            parts = [f"- {qty}× {link_item_or_equip(ing_id)}" for ing_id, qty in rec.items()]
            rec_md = "\n".join(parts)

        body = f"""# {wtitle}

> [!entity-card] {st} · Senjata ({str(w.get("weapon_type", "sword")).capitalize()})
> ![[{img}]]
> _{w["_desc"]}_
>
> **Kategori:** [[00 - Katalog Perlengkapan & Jurus|Perlengkapan & Jurus]] · **ID Resource:** `res://data/weapons/{wid}.tres`

## Statistik Tempur

| Atribut | Nilai |
| :--- | :--- |
| **Bonus Serangan (ATK)** | `+{atk}` |
| **Bonus Sihir (MAG)** | `+{int(w.get("magic_bonus", 0))}` |
| **Pengali Kerusakan** | `{w.get("damage_mult", 1.0)}×` |
| **Peluang Kritikal** | `{int(round(float(w.get("crit_chance", 0.05)) * 100))}%` |
| **Biaya Stamina / Ayun** | `{w.get("stamina_cost", 6.0)}` |
| **Jangkauan & Cooldown** | `{w.get("hitbox_reach", 18.0)} px` · `{w.get("cooldown", 0.30)} dtk` |
| **Harga Beli / Jual** | `{price} Emas` / `{int(w.get("sell_price", 0))} Emas` |

## Resep Tempa (`CraftLogic`)

{rec_md}
"""
        write_note(
            f"01 - Perlengkapan & Jurus/Senjata/{wtitle}.md",
            {"kategori": "Senjata", "id": wid, "kelangkaan": int(w["_stars"]), "atk": atk, "harga": price},
            body,
        )

    arm_cards: list[str] = []
    for a in armors_data:
        aid = str(a["_id"])
        atitle = str(a["_title"])
        st = stars(int(a["_stars"]))
        img = str(a["_img"])
        df = int(a.get("defense_bonus", 0))
        hp_b = int(a.get("max_hp_bonus", 0))
        price = int(a.get("price", 0))
        arm_cards.append(f"> - ![[{img}]]\n>   **[[{atitle}]]**\n>   `{st}` · DEF +{df} · HP +{hp_b}")

        rec = craft_recipes.get(aid, {})
        rec_md = "_Zirah dasar / beli di toko perlengkapan._"
        if rec:
            rec_md = "\n".join(f"- {qty}× {link_item_or_equip(ing_id)}" for ing_id, qty in rec.items())

        body = f"""# {atitle}

> [!entity-card] {st} · Zirah Pelindung
> ![[{img}]]
> _{a["_desc"]}_
>
> **Kategori:** [[00 - Katalog Perlengkapan & Jurus|Perlengkapan & Jurus]] · **ID Resource:** `res://data/armors/{aid}.tres`

## Statistik Pertahanan

| Atribut | Nilai |
| :--- | :--- |
| **Bonus Pertahanan (DEF)** | `+{df}` |
| **Bonus HP Maksimum** | `+{hp_b}` |
| **Harga Beli / Jual** | `{price} Emas` / `{int(a.get("sell_price", 0))} Emas` |

## Resep Tempa (`CraftLogic`)

{rec_md}
"""
        write_note(
            f"01 - Perlengkapan & Jurus/Zirah/{atitle}.md",
            {"kategori": "Zirah", "id": aid, "kelangkaan": int(a["_stars"]), "def": df, "hp_bonus": hp_b, "harga": price},
            body,
        )

    # Jurus Sihir (5 jurus SkillDatabase)
    skills_spec = [
        ("fire", "skill_fire", "skill_fire_desc", "skill_fire_where", 3, 1.90, "Proyektil Lurus", "ic_fire.png", 4),
        ("venom", "skill_venom", "skill_venom_desc", "skill_venom_where", 6, 1.45, "Ledakan AoE (62 px)", "ic_venom.png", 4),
        ("nova", "skill_nova", "skill_nova_desc", "skill_nova_where", 8, 1.75, "Cincin Es AoE (72 px)", "ic_nova.png", 4),
        ("heal", "skill_heal", "skill_heal_desc", "skill_heal_where", 8, 2.40, "Pemulihan Suci (44 px)", "ic_heal.png", 4),
        ("holy", "skill_holy", "skill_holy_desc", "skill_holy_where", 10, 2.10, "Cahaya AoE Besar (84 px)", "ic_holy.png", 5),
    ]
    skill_cards: list[str] = []
    for sid, nk, dk, wk, mp_c, pwr, area_txt, ic_file, st_n in skills_spec:
        stitle = safe_title(tr(loc, nk, sid.capitalize()))
        sdesc = tr(loc, dk, "")
        swhere = tr(loc, wk, "")
        simg = save_icon_preview(GODOT / "assets/art/ui" / ic_file, f"skill_{sid}.png")
        st = stars(st_n)
        skill_cards.append(f"> - ![[{simg}]]\n>   **[[{stitle}]]**\n>   `{st}` · {mp_c} MP · Power {pwr}×")
        body = f"""# {stitle}

> [!entity-card] {st} · Jurus Sihir Lumina
> ![[{simg}]]
> _{sdesc}_
>
> **Cara Mempelajari:** {swhere}

## Parameter Jurus (`SkillDatabase`)

| Parameter | Nilai |
| :--- | :--- |
| **Biaya Mana (MP)** | `{mp_c} MP` |
| **Daya Dasar (`base_power`)** | `{pwr}×` |
| **Bentuk Area** | {area_txt} |
| **Peningkatan Mahir** | Tier 2 (`1.18×` pada 10 rapalan) · Tier 3 (`1.35×` pada 25 rapalan) |
"""
        write_note(
            f"01 - Perlengkapan & Jurus/Jurus/{stitle}.md",
            {"kategori": "Jurus Sihir", "id": sid, "mp_cost": mp_c, "kelangkaan": st_n},
            body,
        )

    # Ukiran Rune (6 Rune ForgeRuneDatabase)
    rune_img = save_icon_preview(GODOT / "assets/art/ui/ic_item_shard.png", "rune_crest.png")
    runes_spec = [
        ("rune_keen", "rune_keen_name", "rune_keen_desc", "Senjata", "ATK +2, Crit +3%", 60, {"ore": 2, "tusk": 1}),
        ("rune_arcane", "rune_arcane_name", "rune_arcane_desc", "Senjata", "ATK +1, MAG +3", 75, {"shard": 2, "jelly": 1}),
        ("rune_gale", "rune_gale_name", "rune_gale_desc", "Senjata", "ATK +1, Crit +5%", 65, {"shard": 1, "pelt": 2}),
        ("rune_ember", "rune_ember_name", "rune_ember_desc", "Senjata", "ATK +2, MAG +1, Crit +2%, Kombo-3 Bakar", 70, {"ember_core": 1, "ore": 2}),
        ("rune_bastion", "rune_bastion_name", "rune_bastion_desc", "Zirah", "DEF +3, HP +8", 70, {"ore": 3, "pelt": 1}),
        ("rune_vitality", "rune_vitality_name", "rune_vitality_desc", "Zirah", "DEF +1, HP +20", 75, {"shard": 1, "honey": 2}),
        ("rune_ward", "rune_ward_name", "rune_ward_desc", "Zirah", "DEF +2, HP +12", 65, {"ore": 2, "jelly": 2}),
        ("rune_hearth", "rune_hearth_name", "rune_hearth_desc", "Zirah", "DEF +2, HP +14, Kebal Beku", 65, {"ember_gel": 2, "pelt": 1}),
    ]
    rune_rows = []
    for rid, rnk, rdk, slot_kind, bonus_txt, gold_c, r_ing in runes_spec:
        rname = tr(loc, rnk, rid)
        rdesc = tr(loc, rdk, bonus_txt)
        ing_links = ", ".join(f"{q}× {link_item_or_equip(k)}" for k, q in r_ing.items())
        rune_rows.append(f"| **{rname}** | {slot_kind} | `{bonus_txt}` | {gold_c} Emas + {ing_links} | {rdesc} |")

    equip_moc = f"""# Perlengkapan, Ukiran Rune, & Jurus Sihir

Kembali ke [[index|Beranda Arsip Lumina]]

> [!archive-grid] Koleksi Senjata ({len(weapons_data)})
{chr(10).join(wpn_cards)}

> [!archive-grid] Koleksi Zirah ({len(armors_data)})
{chr(10).join(arm_cards)}

> [!archive-grid] Jurus Sihir Lumina ({len(skills_spec)})
{chr(10).join(skill_cards)}

## Meja Ukiran Rune Kristal (`ForgeRuneDatabase`)

| Nama Rune | Slot | Efek Stat | Biaya & Bahan | Keterangan |
| :--- | :--- | :--- | :--- | :--- |
{chr(10).join(rune_rows)}
"""
    write_note(
        "01 - Perlengkapan & Jurus/00 - Katalog Perlengkapan & Jurus.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Perlengkapan & Jurus"},
        equip_moc,
        with_notes=False,
    )

    # ==================================================================
    # 02 - MAKHLUK HIDUP (BESTIARIUM & IKAN)
    # ==================================================================
    mob_cards: list[str] = []
    boss_cards: list[str] = []
    enemies_by_region: dict[str, list[str]] = {}

    for e in enemies_data:
        eid = str(e["_id"])
        etitle = str(e["_title"])
        is_boss = bool(e.get("is_boss", False))
        st = stars(int(e["_stars"]))
        img = str(e["_img"])
        hp = int(e.get("max_hp", 0))
        atk = int(e.get("attack", 0))
        df = int(e.get("defense", 0))
        exp_r = int(e.get("exp_reward", 0))
        hab_rid = str(e["_habitat_rid"])
        hab_title = region_titles.get(hab_rid, hab_rid)
        enemies_by_region.setdefault(hab_rid, []).append(etitle)

        card_line = f"> - ![[{img}]]\n>   **[[{etitle}]]**\n>   `{st}` · HP {hp} · [[{hab_title}]]"
        if is_boss:
            boss_cards.append(card_line)
        else:
            mob_cards.append(card_line)

        orig_w, orig_h = e["_orig_sz"]  # type: ignore[misc]
        role_label = "Penguasa / Bos Wilayah" if is_boss else "Monster Liar"
        drop_id = str(e.get("drop_item_id", ""))
        drop_ch = float(e.get("drop_chance", 0.0))
        drop_section = ""
        if drop_id and drop_ch > 0.0:
            drop_link = link_item_or_equip(drop_id)
            drop_img = f"item_{drop_id}.png" if (MEDIA / f"item_{drop_id}.png").exists() else ""
            if drop_img:
                drop_section = f"""
## Tetesan Material (*Loot Drop*)

> [!archive-grid] Hasil Buruan Monster
> - ![[{drop_img}]]
>   **{drop_link}**
>   `Peluang {int(round(drop_ch * 100))}%` · Jatuh saat dikalahkan
"""
            else:
                drop_section = f"\n## Tetesan Material (*Loot Drop*)\n\n- **{drop_link}** (`{int(round(drop_ch * 100))}%`)\n"
        body = f"""# {etitle}

> [!entity-card] {st} · {role_label}
> ![[{img}]]
> **Habitat Utama:** [[{hab_title}]]
> **Mode Visual:** {e["_render_mode"]} · **Ukuran Siluet:** `{orig_w}×{orig_h} px`
> **Kategori:** [[00 - Bestiarium & Fauna|Makhluk Hidup]]
{drop_section}
## Statistik Pertarungan (`res://data/enemies/{eid}.tres`)

| Atribut | Nilai |
| :--- | :--- |
| **HP Maksimum** | `{hp}` |
| **Serangan (ATK)** | `{atk}` |
| **Pertahanan (DEF)** | `{df}` |
| **Kecepatan Gerak** | `{e.get("move_speed", 0)}` |
| **Pola AI (`ai_type`)** | `{e.get("ai_type", "melee")}` |
| **Jarak Aggro / Serang** | `{e.get("aggro_radius", 120)} px` / `{e.get("attack_range", 24)} px` |
| **Hadiah EXP & Emas** | `{exp_r} EXP` · `{e.get("gold_min", 0)}–{e.get("gold_max", 0)} Emas` |
"""
        write_note(
            f"02 - Makhluk Hidup/Monster/{etitle}.md",
            {"kategori": role_label, "id": eid, "hp": hp, "atk": atk, "wilayah": hab_title, "kelangkaan": int(e["_stars"])},
            body,
        )

    fish_cards: list[str] = []
    fish_by_region: dict[str, list[str]] = {}
    for fid, nk, dk, f_regs, cm_range, bgold, fst in fish_specs:
        ftitle = fish_titles[fid]
        fdesc = tr(loc, dk, "Spesies ikan perairan Benua Lumina.")
        st = stars(fst)
        hab_links = ", ".join(f"[[{region_titles[r]}]]" for r in f_regs if r in region_titles)
        for r in f_regs:
            fish_by_region.setdefault(r, []).append(ftitle)
        fish_cards.append(f"> - ![[{fish_icon}]]\n>   **[[{ftitle}]]**\n>   `{st}` · {cm_range} · +{bgold} G")
        body = f"""# {ftitle}

> [!entity-card] {st} · Spesies Ikan Khas (`AnglerDatabase`)
> ![[{fish_icon}]]
> _{fdesc}_
>
> **Perairan Habitat:** {hab_links}
> **Hasil Tangkap Dasar:** [[{item_titles.get("fish", "Ikan Segar")}]]

## Detail Pemancingan

| Atribut | Nilai |
| :--- | :--- |
| **Rentang Ukuran Rekor** | `{cm_range}` |
| **Bonus Emas Tangkapan** | `+{bgold} Emas` |
| **Status Legendaris** | `{"Ya (Tangkapan Sempurna)" if fid == "arowana_lumina" else "Reguler Wilayah"}` |
"""
        write_note(
            f"02 - Makhluk Hidup/Fauna Air/{ftitle}.md",
            {"kategori": "Spesies Ikan", "id": fid, "kelangkaan": fst},
            body,
        )

    # Pre-komputasi nama halaman Tokoh Kunci agar dapat di-link dari Bestiarium maupun Wilayah
    npc_home_region: dict[str, str] = {}
    npc_disp_map: dict[str, str] = {}
    for rid_m, nlist in npcs_by_map.items():
        for ninfo in nlist:
            npc_home_region.setdefault(ninfo["id"], rid_m)
            npc_disp_map[ninfo["id"]] = ninfo["display"]
    npc_page_by_id: dict[str, str] = {}
    for npc_id_pre in sorted(exclusive_npcs):
        disp_pre = safe_title(npc_disp_map.get(npc_id_pre, re.sub(r"([a-z])([A-Z])", r"\1 \2", npc_id_pre)))
        pt_pre = f"{disp_pre} ({npc_id_pre})" if disp_pre != npc_id_pre else disp_pre
        npc_page_by_id[npc_id_pre] = safe_title(pt_pre)

    # ==================================================================
    # 02b - ASET BARU SIAP PAKAI: SLIME BARA (EMBER SLIME) + ANIMASI GIF
    # ==================================================================
    ember_sheet_p = ROOT / "docs/previews/ember_slime_sheet_preview.png"
    ember_break_p = ROOT / "docs/previews/ember_slime_breakdown.png"
    if ember_sheet_p.exists():
        esheet = Image.open(ember_sheet_p).convert("RGBA")
        ecell = 24
        # Ekstrak frame Idle 0 tajam untuk ikon statis
        e_idle0 = esheet.crop((0, 0, ecell, ecell))
        e_static_img = "enemy_ember_slime.png"
        trim_and_upscale(e_idle0, target_min=76, max_scale=4, pad=2).save(MEDIA / e_static_img)

        # Buat GIF animasi individual per baris aksi (skala 4x nearest di atas panggung gelap hangat agar bebas artefak tepi GIF)
        ember_rows_meta = [
            ("idle", "Idle (Diam Menyala)", 0, 4, 130),
            ("hop", "Hop - Move (Lompat)", 1, 4, 110),
            ("turn", "Turn (Berbalik)", 2, 2, 140),
            ("hurt", "Hurt (Terpukul)", 3, 2, 120),
            ("charge", "Enraged - Charge (Bara Membara)", 4, 4, 100),
            ("tackle", "Tackle - Jump Attack (Terjang)", 5, 6, 95),
            ("shoot", "Shoot (Tembak Bola Api)", 6, 5, 105),
            ("burst", "Burst - AoE (Ledakan Bara)", 7, 6, 100),
            ("death", "Death (Padam & Meleleh)", 8, 5, 130),
            ("orb", "Projectile - Fire Orb", 9, 4, 95),
            ("fx", "Effects (Debu & Cincin Api)", 10, 5, 100),
        ]
        ember_anim_cards: list[str] = []
        ember_row_table: list[str] = []
        for slug, label, r_idx, n_frames, dur_ms in ember_rows_meta:
            frames_gif: list[Image.Image] = []
            for c_idx in range(n_frames):
                sub = esheet.crop((c_idx * ecell, r_idx * ecell, (c_idx + 1) * ecell, (r_idx + 1) * ecell))
                up = sub.resize((ecell * 4, ecell * 4), Image.Resampling.NEAREST)
                stage = Image.new("RGBA", (ecell * 4 + 8, ecell * 4 + 8), (34, 29, 28, 255))
                stage.alpha_composite(up, (4, 4))
                frames_gif.append(stage.convert("RGB"))
            gif_name = f"ember_slime_{slug}.gif"
            frames_gif[0].save(
                MEDIA / gif_name,
                save_all=True,
                append_images=frames_gif[1:],
                duration=dur_ms,
                loop=0,
            )
            ember_anim_cards.append(f"> - ![[{gif_name}]]\n>   **{label}**\n>   `Baris {r_idx}` · `{n_frames} frame` (`{dur_ms} ms`)")
            ember_row_table.append(f"| `{r_idx}` | **{label}** | `{n_frames} frame` | `{ecell}×{ecell} px` | `{dur_ms} ms/frame` |")

        shutil.copy2(ember_sheet_p, MEDIA / "ember_slime_sheet.png")
        if ember_break_p.exists():
            shutil.copy2(ember_break_p, MEDIA / "ember_slime_breakdown.png")

        ember_title = "Slime Bara (Ember Slime)"
        cave_title = region_titles.get("cave", "Gua Batu")
        kbawah_title = region_titles.get("kbawah", "Distrik Bawah Kota")
        snow_title = region_titles.get("snow", "Puncak Beku")
        swamp_title = region_titles.get("swamp", "Rawa Senja")
        jelly_title = item_titles.get("jelly", "Jeli Slime")
        ember_gel_title = item_titles.get("ember_gel", "Gel Bara")
        ember_core_title = item_titles.get("ember_core", "Inti Bara")
        fire_oil_title = item_titles.get("fire_blade_oil", "Minyak Bilah Api")
        ember_broth_title = safe_title(tr(loc, "meal_ember_broth_name", "Kaldu Bara Puncak"))
        ore_title = item_titles.get("ore", "Bijih Besi")
        shard_title = item_titles.get("shard", "Pecahan Kristal")
        potion_title = item_titles.get("potion", "Botol Cahaya")
        antidote_title = item_titles.get("antidote", "Obat Penawar")
        fire_skill_title = safe_title(tr(loc, "skill_fire", "Bola Api"))
        nova_skill_title = safe_title(tr(loc, "skill_nova", "Nova Es"))
        smith_link = f"[[{npc_page_by_id['PakBesi']}|Pak Besi]]" if "PakBesi" in npc_page_by_id else "Pak Besi"
        city_smith_link = f"[[{npc_page_by_id['PandaiBesiKota']}|Pandai Besi Kota]]" if "PandaiBesiKota" in npc_page_by_id else "Pandai Besi Kota"
        golem_link = f"[[{enemy_titles['golem']}]]" if "golem" in enemy_titles else "`Golem Batu`"

        # Masukkan ke daftar kartu Monster Liar (memakai GIF idle supaya hidup di kartu Bestiarium!)
        e_hp = int(ember_tres.get("max_hp", 68)) if ember_tres else 68
        e_atk = int(ember_tres.get("attack", 17)) if ember_tres else 17
        e_def = int(ember_tres.get("defense", 4)) if ember_tres else 4
        e_exp = int(ember_tres.get("exp_reward", 22)) if ember_tres else 22
        mob_cards.insert(
            0,
            f"> - ![[ember_slime_idle.gif]]\n>   **[[{ember_title}]]**\n>   `★★★` · HP {e_hp} · [[{cave_title}]]",
        )
        enemies_by_region.setdefault("cave", []).insert(0, ember_title)

        breakdown_embed = "![[ember_slime_breakdown.png]]" if ember_break_p.exists() else "![[ember_slime_sheet.png]]"
        ember_body = f"""# {ember_title}

> [!entity-card] ★★★ · Monster Elemen Api (`res://data/enemies/ember_slime.tres`)
> ![[ember_slime_idle.gif]]
> _Gumpalan lendir magma hidup yang memercikkan bara panas saat terusik. Inti apinya menyala makin terang ketika bersiap menerjang atau menyemburkan bola bara._
>
> **Habitat Utama:** [[{cave_title}]] · **Tetesan Material:** [[{jelly_title}]], [[{ember_gel_title}]], & [[{ember_core_title}]] · **Kelemahan:** [[{nova_skill_title}]]
> **Statistik Tempur:** `HP {e_hp}` · `ATK {e_atk}` · `DEF {e_def}` · `{e_exp} EXP` · **Atlas:** `144×264 px` (`6×11` sel @ `24×24 px`, `0` `#000000`)

> [!archive-grid] Pratinjau Animasi Hidup 11 Baris (`24×24 px` @ 4× Nearest)
{chr(10).join(ember_anim_cards)}

## Ikon Tetesan *Drop* & Hasil Olahan Slime Bara

> [!archive-grid] 3 Tingkat Drop + Produk Alkimia & Kuliner (`14×14 px` @ 4× Nearest)
> - ![[item_jelly.png]]
>   **[[{jelly_title}]]**
>   `Common Drop (42%)` · Bahan Dasar Ramuan
> - ![[item_ember_gel.png]]
>   **[[{ember_gel_title}]]**
>   `Uncommon Drop (28%)` · Bahan Minyak Api, Kaldu, & Rune Hangat
> - ![[item_ember_core.png]]
>   **[[{ember_core_title}]]**
>   `Rare Drop (8%)` · Bahan Rune Bara & Lampu Toples
> - ![[item_fire_blade_oil.png]]
>   **[[{fire_oil_title}]]**
>   `Hasil Alkimia` · +3 ATK, Tebasan *Burn* 60 dtk, & Cairkan Beku
> - ![[meal_ember_spice_broth.png]]
>   **[[{ember_broth_title}]]**
>   `Hasil Kuliner` · +70 HP, Kebal Beku, & Pancing 135%

## Kontribusi ke Sistem Game (Anti "Samsak EXP")

Mengacu pada [[01 - Master Mob Design Checklist|Master Mob Design Checklist]], **Slime Bara** dirancang menyambung langsung ke **6 sistem gameplay**:
1. **Penerangan & Ekologi Gua Gelap (`PointLight2D`):** Memancarkan cahaya hangat alami di lorong gelap [[{cave_title}]], membantu navigasi pemain tanpa obor sekaligus menandai keberadaan urat [[{ore_title}]].
2. **Tempa & Ukiran Rune (`CraftLogic` / `ForgeRuneDatabase`):** Menjatuhkan [[{jelly_title}]] hangat & serpihan terak untuk racikan ramuan serta bahan tempa pesanan {smith_link} dan {city_smith_link}.
3. **Teka-Teki Elemen & Cuaca (`SkillDatabase` / `WeatherOverlay`):** Kebal/menyerap [[{fire_skill_title}]], tetapi api intinya **langsung padam & terkena bonus kerusakan +stun singkat** bila dihantam [[{nova_skill_title}]] atau digiring ke genangan air gua!
4. **Misi Warga & Komisi Serikat:** Penambang di [[{kbawah_title}]] dan {smith_link} membutuhkan inti panasnya untuk menyalakan tungku tempa bersuhu tinggi, namun kewalahan saat kawanan Slime Bara menempel dan melelehkan rel tambang.
5. **Kuliner Penghangat (`CookingDatabase`):** Lendir hangatnya menjadi katalis perapian untuk memasak bekal tahan beku sebelum mendaki [[{snow_title}]].
6. **Arketipe Animasi Reusable (`7. Progression & Reusability`):** Kerangka 11 baris `24×24 px` ini dapat langsung dipakai ulang untuk varian bioma **Frost Slime** di [[{snow_title}]] dan **Venom Slime** di [[{swamp_title}]].

## Penerapan Mob Design Checklist pada Slime Bara

### 1. Identitas & Lore
- [x] **Nama & spesies:** Slime Bara (*Ember Slime* — keluarga *Elemental Ooze*).
- [x] **Asal-usul:** Endapan getah mineral yang menyerap residu panas perut bumi & serpihan [[{shard_title}]] di bawah akar benua.
- [x] **Alasan tinggal di region:** Menyukai celah batu bersuhu hangat & kaya urat [[{ore_title}]] di dalam [[{cave_title}]].
- [x] **Hubungan dengan penduduk:** Dicari {smith_link} & {city_smith_link} sebagai bahan bakar tungku, tapi ditakuti penambang karena merusak perkakas kayu.
- [x] **Hubungan dengan monster lain:** Hidup berdampingan secara simbiotik dengan {golem_link} (memakan kerak bijih di tubuh Golem).
- [ ] **Peran side quest:** Komisi pengumpulan bara tungku untuk pandai besi & pembersihan jalur tambang.

### 2. Habitat & Ekosistem
- [x] **Region & habitat alami:** Lorong dalam [[{cave_title}]] (dekat urat bijih dan retakan hangat, menjauhi tetesan air).
- [x] **Waktu aktif:** Sepanjang hari di dalam gua; di mulut gua hanya keluar saat malam dingin.
- [x] **Kondisi cuaca:** Tidak muncul di area luar saat hujan deras (bara melemah terkena air).
- [x] **Kelompok:** Berkelompok kecil (2–3 ekor) mengelilingi bongkahan batu hangat.
- [x] **Perilaku lingkungan:** Menerangi radius kecil lantai gua dan sesekali mendekati urat tambang `MiningNode`.

### 3. Behavior & AI
- [x] **Sifat dasar:** *Territorial* — melompat santai selama pemain menjaga jarak, baru menyala marah (`Enraged`) jika didekati atau urat bijih di dekatnya dipukul.
- [x] **Perilaku non-tempur:** `Idle` bernapas menyala & `Hop` pendek mengelilingi batu tambang.
- [x] **Respons melihat pemain:** Memainkan `Turn` menghadap pemain + telegraf percikan api (`Enraged / Charge`).
- [x] **Respons diserang:** Memantul mundur (`Hurt`) lalu membalas dengan `Tackle` atau mundur menembakkan `Fire Orb` (`Shoot`).
- [x] **Respons HP rendah (≤ 30%):** Masuk mode `Burst / AoE` (mengembangkan tubuh lalu melepaskan cincin api di sekelilingnya, diikuti jeda lelah).

### 4. Combat Design
- [x] **Tingkat kesulitan:** *Early–Mid Game* (tingkat ancaman menengah di [[{cave_title}]]).
- [x] **Elemen & resistance:** Elemen **Api** (tahan `50%` terhadap [[{fire_skill_title}]], kebal status *Burn*).
- [x] **Kelemahan:** Sangat lemah terhadap [[{nova_skill_title}]] (`1.5×` kerusakan + memadamkan mode *Enraged*) dan genangan air gua.
- [x] **Pola serangan utama:** `Tackle / Jump Attack` jarak dekat (6 frame) & `Shoot` proyektil `Fire Orb` jarak menengah (5 frame).
- [x] **Special ability:** `Burst / AoE` cincin gelombang bara (`Baris 7` + `Baris 10` *Effects*).
- [x] **Counterplay pemain:** Guling hindar (`Roll`) saat telegraf `Charge` 4 frame, lalu serang balik di jendela pemulihan `BALAS!` seusai `Burst`/`Tackle`.
- [ ] **Elite / boss variant:** *Magma Core Slime* (ukuran lebih besar, membelah diri saat mati).

### 5. Loot & Ekonomi (3 Tingkat Multi-Sink — Aktif di Game!)
- [x] **Common drop (42%):** [[{jelly_title}]] — pengikat racikan [[{potion_title}]], [[{fire_oil_title}]], `Eter`, [[{antidote_title}]], masakan kenyal, & pelapis peredam `Rune Pelindung`.
- [x] **Uncommon drop (28%):** [[{ember_gel_title}]] — bahan racikan [[{fire_oil_title}]] (+3 ATK & status *Burn* 60 dtk + pencair *Beku*), sup penghangat [[{ember_broth_title}]] (Kebal Beku + Pancing 135% di [[{snow_title}]]), ukiran zirah **Rune Hangat** (Kebal Beku), & komoditas barter kafilah.
- [x] **Rare drop (8%):** [[{ember_core_title}]] — bahan ukiran senjata **Rune Bara** di meja tempa (kombo ke-3 menyulut status *Burn*) serta perakitan **Lampu Toples Bara** di Rumah Arka (+25 Stamina & *upgrade* permanen radius lentera gua/malam `TorchLight` `1.30×`).
- [x] **Permintaan NPC & Kafilah:** Barter Sulingan Tungku di pos kafilah Jalan Raya (`2 Jeli + 1 Bijih -> Gel Bara`) & Bekal Ekspedisi Salju di Gerbang/Pasar Kota (`2 Gel Bara -> Ramuan Besar`).

### 8. Visual & Technical (Siap Pakai!)
- [x] **Siluet & identitas:** Tetesan membulat bermata terang dengan jambul lidah api hidup di puncak kepala.
- [x] **Resolusi & skala:** Sel `24×24 px` (`scale = 1.0`, tinggi siluet `~18–21 px` proporsional di kaki Arka `40 px`).
- [x] **Arah hadap:** 2 arah horizontal (cermin `flip_h`) + animasi `Turn` 2 frame yang mulus.
- [x] **Daftar animasi:** Lengkap **11 baris / 47 frame** (termasuk proyektil & VFX cincin api/asap sendiri!).
- [x] **Kepatuhan Art Bible:** Palet terkunci `12` warna hangat, alpha biner tajam, **`0` piksel `#000000`**.

## Spesifikasi Teknis Sprite Sheet (`tools/build_ember_slime.py`)

| Baris | Nama Aksi | Jumlah Frame | Ukuran Sel | Tempo Pratinjau |
| :--- | :--- | :--- | :--- | :--- |
{chr(10).join(ember_row_table)}

## Lembar Breakdown Penuh

{breakdown_embed}
"""
        write_note(
            f"02 - Makhluk Hidup/Monster/{ember_title}.md",
            {
                "cssclasses": ["lumina-wide"],
                "kategori": "Monster Liar",
                "id": "ember_slime",
                "elemen": "Api",
                "wilayah": cave_title,
                "kelangkaan": 3,
                "ukuran_sel": "24x24",
                "total_frame": 47,
            },
            ember_body,
        )

    # ==================================================================
    # 02c - GOLEM BATU (STONE GOLEM OVERHAUL) + 13 ANIMASI GIF HIDUP
    # ==================================================================
    golem_sheet_p = ROOT / "docs/previews/stone_golem_sheet_preview.png"
    golem_break_p = ROOT / "docs/previews/stone_golem_breakdown.png"
    golem_comp_p = ROOT / "docs/previews/stone_golem_source_comparison.png"
    if golem_sheet_p.exists():
        gsheet = Image.open(golem_sheet_p).convert("RGBA")
        gcw, gch = 204, 136
        g_idle0 = gsheet.crop((0, 0, gcw, gch))
        trim_and_upscale(g_idle0, target_min=112, max_scale=1, pad=4).save(MEDIA / "enemy_golem.png")

        golem_rows_meta = [
            ("awaken", "Awaken - Entrance (Bangun Menyusun Tubuh)", 13, 6, 155),
            ("idle", "Idle (Siaga Berdenyut)", 0, 4, 150),
            ("walk", "Walk - Move (Langkah Berat Mulus)", 1, 6, 114),
            ("turn", "Turn (Berbalik Badan)", 2, 2, 160),
            ("hurt", "Hurt (Terpukul)", 3, 2, 140),
            ("charge", "Charge - Power Up (Rune Menyala)", 4, 4, 120),
            ("punch", "Punch - Smash Attack (Hantaman Tinju)", 5, 6, 95),
            ("slam", "Ground Slam - Burst (Hentakan Gempa)", 6, 6, 105),
            ("throw", "Rock Throw (Lempar Bongkahan Batu)", 7, 5, 115),
            ("death", "Death (Runtuh Jadi Bebatuan)", 8, 6, 130),
            ("boulder", "Projectile - Boulder (Batu Berputar)", 9, 4, 100),
            ("dust", "Effects - Dust Puffs (Kepulan Debu)", 10, 3, 110),
            ("debris", "Effects - Debris (Serpihan Batu)", 11, 4, 105),
            ("shockwave", "Effects - Shockwave Burst (Gelombang Kejut)", 12, 4, 105),
        ]
        golem_anim_cards: list[str] = []
        golem_row_table: list[str] = []
        for slug, label, r_idx, n_frames, dur_ms in golem_rows_meta:
            frames_gif_g: list[Image.Image] = []
            for c_idx in range(n_frames):
                sub_g = gsheet.crop((c_idx * gcw, r_idx * gch, (c_idx + 1) * gcw, (r_idx + 1) * gch))
                stage_g = Image.new("RGBA", (gcw + 8, gch + 8), (30, 25, 36, 255))
                stage_g.alpha_composite(sub_g, (4, 4))
                frames_gif_g.append(stage_g.convert("RGB"))
            gif_name_g = f"golem_{slug}.gif"
            frames_gif_g[0].save(
                MEDIA / gif_name_g,
                save_all=True,
                append_images=frames_gif_g[1:],
                duration=dur_ms,
                loop=0,
            )
            golem_anim_cards.append(
                f"> - ![[{gif_name_g}]]\n>   **{label}**\n>   `Baris {r_idx}` · `{n_frames} frame` (`{dur_ms} ms`)"
            )
            golem_row_table.append(f"| `{r_idx}` | **{label}** | `{n_frames} frame` | `{gcw}×{gch} px` | `{dur_ms} ms/frame` |")

        shutil.copy2(golem_sheet_p, MEDIA / "stone_golem_sheet.png")
        if golem_break_p.exists():
            shutil.copy2(golem_break_p, MEDIA / "stone_golem_breakdown.png")
        if golem_comp_p.exists():
            shutil.copy2(golem_comp_p, MEDIA / "stone_golem_comparison.png")

        golem_title = enemy_titles.get("golem", "Golem")
        dw_t = region_titles.get("deepwood", "Hutan Dalam")
        cave_t = region_titles.get("cave", "Gua Batu")
        ore_t = item_titles.get("ore", "Bijih Besi")
        golemk_t = enemy_titles.get("golemk", "Golem Purba")
        ember_s_t = enemy_titles.get("ember_slime", "Slime Bara (Ember Slime)")
        g_hp = int(golem_tres.get("max_hp", 95)) if golem_tres else 95
        g_atk = int(golem_tres.get("attack", 22)) if golem_tres else 22
        g_def = int(golem_tres.get("defense", 10)) if golem_tres else 10
        g_exp = int(golem_tres.get("exp_reward", 46)) if golem_tres else 46

        mob_cards.insert(
            1 if len(mob_cards) >= 1 else 0,
            f"> - ![[golem_idle.gif]]\n>   **[[{golem_title}]]**\n>   `★★★★` · HP {g_hp} · [[{dw_t}]]",
        )
        enemies_by_region.setdefault("deepwood", []).insert(0, golem_title)

        g_comp_embed = "![[stone_golem_comparison.png]]\n\n" if golem_comp_p.exists() else ""
        g_break_embed = "![[stone_golem_breakdown.png]]" if golem_break_p.exists() else "![[stone_golem_sheet.png]]"
        golem_body = f"""# {golem_title}

> [!entity-card] ★★★★ · Penjaga Konstruk Batu Rimba (`res://data/enemies/golem.tres`)
> ![[golem_idle.gif]]
> _Konstruk batu purba berselimut lumut rimba dengan inti rune bara menyala di dadanya dan skala tubuh raksasa `≈ 5×` badan pengelana. Menjaga reruntuhan tua dan celah akar [[{dw_t}]] dengan hantaman tinju berat, hentakan gempa AoE, serta lemparan bongkahan batu._
>
> **Habitat Utama:** [[{dw_t}]] (`GolemDw1` & `GolemDw2`) · **Tetesan Material:** [[{ore_t}]] (`70%`) · **Kerabat Konstruk:** [[{golemk_t}]] ([[{cave_t}]])
> **Statistik Tempur:** `HP {g_hp}` · `ATK {g_atk}` · `DEF {g_def}` · `{g_exp} EXP` · **Atlas:** `1224×1904 px` (`6×14` sel @ `204×136 px`, badan `134×102 px` ≈ `5×` MC, `17` warna, `0` `#000000`)

> [!archive-grid] Pratinjau Animasi Hidup 14 Baris (`204×136 px` Native 1:1)
{chr(10).join(golem_anim_cards)}

## Tetesan Material (*Loot Drop*)

> [!archive-grid] Hasil Buruan Konstruk Rimba
> - ![[item_ore.png]]
>   **[[{ore_t}]]**
>   `Peluang 70%` · Bahan Utama Tempa Senjata, Zirah, & Ukiran Rune

## Pola Serangan & Counterplay di Game

0. **Dormant & Awaken Entrance (`dormant` -> `awaken` — 6 frame):** Sebelum didekati, Golem tidur menyamar sebagai gundukan batu berlumut dengan mata dan rune padam. Begitu pemain memasuki radius deteksi, bongkahan batunya melayang menyusun tubuh raksasanya hingga inti rune dadanya menyala penuh disertai getaran tanah.
1. **Charge / Power Up (`wind` — 4 frame):** Rune oranye di dada menyala makin terang disertai pijakan batu bergetar sebelum memilih jurus berdasarkan jarak pemain.
2. **Punch / Smash Attack (`punch` — 6 frame):** Terjangan tinju kanan raksasa berbusur putih (*motion smear*) + kepulan `Dust Puffs` & `Debris` saat mendarat; pada jarak dekat bisa berlanjut kombo 2-pukulan dengan jendela hukuman **`BALAS!`**.
3. **Ground Slam / Burst (`slam` — 6 frame):** Mengangkat kedua lengan batu tinggi lalu menghantam tanah [[{dw_t}]], memicu cincin `Shockwave Burst` + lontaran `Debris` AoE radius `82 px` di sekelilingnya.
4. **Rock Throw (`throw` — 5 frame + `golem_rock`):** Mencabut bongkahan batu berlumut dari tanah hutan dan melemparkannya berputar lurus ke arah pemain ketika pemain menjaga jarak menengah.
5. **Death (`dead` — 6 frame):** Inti rune padam dan tubuh raksasanya runtuh menjadi gundukan batu berlumut sebelum menghilang.

## Perbandingan Sumber Konsep vs Atlas Piksel Bersih

{g_comp_embed}## Spesifikasi Teknis Sprite Sheet (`tools/build_stone_golem.py`)

| Baris | Nama Aksi | Jumlah Frame | Ukuran Sel | Tempo Pratinjau |
| :--- | :--- | :--- | :--- | :--- |
{chr(10).join(golem_row_table)}

## Lembar Breakdown Penuh

{g_break_embed}
"""
        write_note(
            f"02 - Makhluk Hidup/Monster/{golem_title}.md",
            {
                "cssclasses": ["lumina-wide"],
                "kategori": "Monster Liar",
                "id": "golem",
                "elemen": "Bumi",
                "wilayah": dw_t,
                "hp": g_hp,
                "atk": g_atk,
                "kelangkaan": 4,
                "ukuran_sel": "204x136",
                "total_frame": 62,
            },
            golem_body,
        )

    # Panduan Master Mob Design Checklist (53 Poin + Hubungan 8 Sistem Game)
    checklist_doc_p = ROOT / "docs/MOB_DESIGN_CHECKLIST.md"
    if checklist_doc_p.exists():
        checklist_raw = checklist_doc_p.read_text(encoding="utf-8").strip()
        checklist_note_body = (
            "Kembali ke [[00 - Bestiarium & Fauna|Bestiarium & Fauna]] · [[index|Beranda Arsip Lumina]]\n\n"
            "> [!tip] Cara Pakai Cepat di Obsidian\n"
            "> Saat membuat catatan monster baru di Obsidian, tekan **Insert Template** di bilah kiri lalu pilih **`Template Desain Monster (53 Poin)`** (tersimpan di folder `_templates/`). Contoh penerapannya bisa dilihat langsung di halaman [[Slime Bara (Ember Slime)]].\n\n"
            + checklist_raw
        )
        write_note(
            "02 - Makhluk Hidup/01 - Master Mob Design Checklist.md",
            {"cssclasses": ["lumina-wide"], "kategori": "Panduan Desain", "judul": "Master Mob Design Checklist"},
            checklist_note_body,
            with_notes=True,
        )

    bestiary_moc = f"""# Bestiarium & Fauna Benua Lumina

Kembali ke [[index|Beranda Arsip Lumina]] · Panduan Standar: **[[01 - Master Mob Design Checklist|Master Mob Design Checklist (53 Poin)]]**

> [!archive-grid] Penguasa & Bos ({len(boss_cards)})
{chr(10).join(boss_cards)}

> [!archive-grid] Monster Liar ({len(mob_cards)})
{chr(10).join(mob_cards)}

> [!archive-grid] Spesies Ikan Perairan ({len(fish_cards)})
{chr(10).join(fish_cards)}
"""
    write_note(
        "02 - Makhluk Hidup/00 - Bestiarium & Fauna.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Bestiarium & Fauna"},
        bestiary_moc,
        with_notes=False,
    )

    # ==================================================================
    # 03 - TOKOH, WARGA, & KATALOG RIG KARAKTER
    # ==================================================================
    rig_dirs = sorted([d for d in (GODOT / "assets/rig").iterdir() if d.is_dir() and (d / "sheet.png").exists()])
    skin_previews: dict[str, tuple[str, tuple[int, int]]] = {}
    for rd in rig_dirs:
        skin_previews[rd.name] = extract_rig_preview(rd.name, f"rig_{rd.name}.png")

    # Profil Arka + 18 Tokoh Eksklusif
    interior_to_parent = {
        "home": "village", "inn": "village", "elderhome": "village", "linahome": "village",
        "temple": "lake", "kinn": "kpasar", "arsip": "kakademi", "arena": "kpasar",
        "cathedral_hall": "kpermukiman", "balai_dewan": "kpasar", "garnisun_hall": "kgate", "clinic_kitchen": "kpasar",
    }

    hero_img, hero_sz = skin_previews.get("outlander_m_v7", ("", (0, 0)))
    arka_body = f"""# Arka (Sang Pengelana)

> [!entity-card] ★★★★★ · Tokoh Utama
> ![[{hero_img}]]
> _Pemuda yang tumbuh besar di [[{region_titles["village"]}]] di bawah asuhan Tetua Bram. Berangkat menjelajahi Benua Lumina untuk menyelidiki memudarnya cahaya kristal._
>
> **Skin Rig Resmi:** `outlander_m_v7` (`{hero_sz[0]}×{hero_sz[1]} px`) · **Rumah Asal:** [[{region_titles["village"]}]]
"""
    write_note(
        "03 - Tokoh & Warga/Tokoh Utama/Arka (Sang Pengelana).md",
        {"kategori": "Tokoh Utama", "skin": "outlander_m_v7", "wilayah": region_titles["village"]},
        arka_body,
    )

    story_npc_cards = [f"> - ![[{hero_img}]]\n>   **[[Arka (Sang Pengelana)]]**\n>   `★★★★★` · Tokoh Utama"]

    for npc_id in sorted(exclusive_npcs):
        skin = npc_skin_map.get(npc_id, "pengelana_v7")
        pimg, psz = skin_previews.get(skin, ("", (0, 0)))
        raw_rid = npc_home_region.get(npc_id, "village")
        parent_rid = interior_to_parent.get(raw_rid, raw_rid)
        reg_title = region_titles.get(parent_rid, raw_rid)
        disp = safe_title(npc_disp_map.get(npc_id, re.sub(r"([a-z])([A-Z])", r"\1 \2", npc_id)))
        page_title = f"{disp} ({npc_id})" if disp != npc_id else disp
        page_title = safe_title(page_title)
        npc_page_by_id[npc_id] = page_title

        acts = npc_activities.get(npc_id, ["Berjaga dan menyapa petualang di wilayahnya"])
        acts_md = "\n".join(f"- {a}" for a in acts)
        img_embed = f"![[{pimg}]]" if pimg else ""
        story_npc_cards.append(f"> - {img_embed}\n>   **[[{page_title}|{disp}]]**\n>   `★★★★` · [[{reg_title}]]")

        body = f"""# {disp}

> [!entity-card] ★★★★ · Tokoh Kunci Benua Lumina
> {img_embed}
> **ID Node:** `{npc_id}` · **Skin Eksklusif:** `{skin}` (`{psz[0]}×{psz[1]} px`)
> **Wilayah Domisili:** [[{reg_title}]]

## Rutinitas & Aktivitas Harian (`NpcScheduleDatabase`)

{acts_md}
"""
        write_note(
            f"03 - Tokoh & Warga/Tokoh Kunci/{page_title}.md",
            {"kategori": "Tokoh Kunci", "id": npc_id, "skin": skin, "wilayah": reg_title},
            body,
        )

    rig_gallery_cards: list[str] = []
    for rd in rig_dirs:
        sname = rd.name
        pimg, psz = skin_previews[sname]
        users = [nid for nid, sk in npc_skin_map.items() if sk == sname]
        used_txt = f"{len(users)} NPC" if users else "Pemain / Musuh Rig"
        rig_gallery_cards.append(f"> - ![[{pimg}]]\n>   **`{sname}`**\n>   `{psz[0]}×{psz[1]} px` · {used_txt}")

    npc_moc = f"""# Direktori Tokoh, Warga, & Katalog Rig 8-Arah

Kembali ke [[index|Beranda Arsip Lumina]]

> [!archive-grid] Tokoh Utama & 18 Tokoh Kunci Eksklusif ({len(story_npc_cards)})
{chr(10).join(story_npc_cards)}

> [!archive-grid] Galeri Seluruh {len(rig_dirs)} Skin `PixelKitRig` (`godot/assets/rig/`)
{chr(10).join(rig_gallery_cards)}
"""
    write_note(
        "03 - Tokoh & Warga/00 - Direktori Tokoh & Warga.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Tokoh & Warga"},
        npc_moc,
        with_notes=False,
    )

    # ==================================================================
    # 04 - BARANG, MASAKAN, & KERAJINAN
    # ==================================================================
    meal_titles: dict[str, str] = {}
    meal_cards: list[str] = []
    meals_using_item: dict[str, list[str]] = {}

    for m in meals:
        mid = str(m.get("id", "meal"))
        mtitle = safe_title(tr(loc, str(m.get("name_key", "")), mid))
        mdesc = tr(loc, str(m.get("desc_key", "")), "Hidangan hangat perapian.")
        mbuff = tr(loc, str(m.get("buff_name_key", "")), "-")
        meal_titles[mid] = mtitle

        ing_dict: dict[str, int] = m.get("ingredients", {})  # type: ignore[assignment]
        for ik in ing_dict:
            meals_using_item.setdefault(ik, []).append(mtitle)

        # Pilih ikon masakan yang paling pas
        if mid == "ember_spice_broth":
            m_icon_src = GODOT / "assets/art/ui/ic_item_ember_gel.png"
        elif "fish" in ing_dict or "soup" in mid or "roast" in mid or "broth" in mid:
            m_icon_src = GODOT / "assets/art/ui/ic_item_grilled_fish.png"
        elif "bread_mila" in ing_dict or "toast" in mid:
            m_icon_src = GODOT / "assets/art/ui/ic_item_bread_mila.png"
        else:
            m_icon_src = GODOT / "assets/art/ui/ic_item_honey.png"
        mimg = save_icon_preview(m_icon_src, f"meal_{mid}.png")
        hp_h = int(m.get("heal_hp", 0))
        mp_h = int(m.get("restore_mp", 0))
        mst = 4 if hp_h >= 65 else 3
        meal_cards.append(f"> - ![[{mimg}]]\n>   **[[{mtitle}]]**\n>   `{stars(mst)}` · +{hp_h} HP / +{mp_h} MP")

        ing_md = "_Gratis (tanpa bahan — selalu bisa diseduh di api unggun/perapian)._"
        if ing_dict:
            ing_md = "\n".join(f"- {qty}× {link_item_or_equip(ik)}" for ik, qty in ing_dict.items())

        body = f"""# {mtitle}

> [!entity-card] {stars(mst)} · Hidangan Kuliner (`CookingDatabase`)
> ![[{mimg}]]
> _{mdesc}_
>
> **Efek Buff Aktif:** `{mbuff}` ({int(float(m.get("duration_sec", 180)))} detik)

## Khasiat & Buff Perjalanan

| Efek | Nilai |
| :--- | :--- |
| **Pulih HP / MP** | `+{hp_h} HP` · `+{mp_h} MP` |
| **Pulih Stamina** | `+{int(float(m.get("restore_stamina", 0)))}` |
| **Pengali Kecepatan Jalan** | `{m.get("speed_mult", 1.0)}×` |
| **Regenerasi Stamina** | `{m.get("stamina_regen_mult", 1.0)}×` |
| **Bonus ATK / DEF Sementara** | `+{m.get("attack_bonus", 0)} ATK` · `+{m.get("defense_bonus", 0)} DEF` |

## Bahan Masakan

{ing_md}
"""
        write_note(
            f"04 - Barang & Kuliner/Masakan/{mtitle}.md",
            {"kategori": "Masakan", "id": mid, "heal_hp": hp_h, "kelangkaan": mst},
            body,
        )

    # Petakan item -> dipakai di resep tempa, ukiran rune, & dijatuhkan monster mana saja
    crafts_using_item: dict[str, list[str]] = {}
    for res_id, ing_d in craft_recipes.items():
        target_link = link_item_or_equip(res_id)
        for ik in ing_d:
            crafts_using_item.setdefault(ik, []).append(target_link)

    runes_using_item: dict[str, list[str]] = {}
    for rid, rnk, _rdk, _slot_k, _b_txt, _gc, r_ing in runes_spec:
        r_disp = tr(loc, rnk, rid)
        for ik in r_ing:
            runes_using_item.setdefault(ik, []).append(
                f"**{r_disp}** ([[00 - Katalog Perlengkapan & Jurus|Ukiran Rune]])"
            )

    monsters_dropping_item: dict[str, list[str]] = {}
    for e in enemies_data:
        did = str(e.get("drop_item_id", ""))
        dch = float(e.get("drop_chance", 0.0))
        if did and dch > 0.0:
            monsters_dropping_item.setdefault(did, []).append(
                f"[[{e['_title']}]] (`{int(round(dch * 100))}%`)"
            )
    if (ROOT / "docs/previews/ember_slime_sheet_preview.png").exists():
        monsters_dropping_item.setdefault("jelly", []).insert(0, "[[Slime Bara (Ember Slime)]] (`42%`)")
        monsters_dropping_item.setdefault("ember_gel", []).append("[[Slime Bara (Ember Slime)]] (`28%`)")
        monsters_dropping_item.setdefault("ember_core", []).append("[[Slime Bara (Ember Slime)]] (`8%`)")
    if (ROOT / "docs/previews/stone_golem_sheet_preview.png").exists():
        g_t_drop = enemy_titles.get("golem", "Golem")
        monsters_dropping_item.setdefault("ore", []).insert(0, f"[[{g_t_drop}]] (`70%`)")

    item_cards: list[str] = []
    for it in items_data:
        iid = str(it["_id"])
        ititle = str(it["_title"])
        img = str(it["_img"])
        cat = str(it.get("category", "material"))
        price = int(it.get("price", 0))
        ist = 4 if iid in ("shard", "hi_potion", "ether", "ember_core") else 3
        item_cards.append(f"> - ![[{img}]]\n>   **[[{ititle}]]**\n>   `{stars(ist)}` · {cat.capitalize()} · {price} G")

        used_meals = meals_using_item.get(iid, [])
        used_crafts = crafts_using_item.get(iid, [])
        used_runes = runes_using_item.get(iid, [])
        dropped_by = monsters_dropping_item.get(iid, [])
        links_sec = []
        if dropped_by:
            links_sec.append("**Sumber Tetesan Monster:** " + ", ".join(dropped_by))
        if used_meals:
            links_sec.append("**Dipakai dalam Resep Masakan:** " + ", ".join(f"[[{mt}]]" for mt in used_meals))
        if used_crafts:
            links_sec.append("**Dipakai dalam Resep Tempa / Racikan:** " + ", ".join(used_crafts))
        if used_runes:
            links_sec.append("**Dipakai dalam Ukiran Rune:** " + ", ".join(used_runes))
        if iid == "ember_core":
            links_sec.append("**Fasilitas Rumah & Eksplorasi:** Merakit **Lampu Toples Bara** di Rumah Arka (`+25 Stamina` & *upgrade* lentera gua `1.30×`)")
        if iid in craft_recipes:
            links_sec.append(
                "**Dapat Diracik dari:** "
                + ", ".join(f"{q}× {link_item_or_equip(k)}" for k, q in craft_recipes[iid].items())
            )
        if not links_sec:
            links_sec.append("_Digunakan langsung dari tas atau dijual ke pedagang._")

        body = f"""# {ititle}

> [!entity-card] {stars(ist)} · Barang ({cat.capitalize()})
> ![[{img}]]
> _{it["_desc"]}_
>
> **ID Resource:** `res://data/items/{iid}.tres`

## Atribut Barang

| Atribut | Nilai |
| :--- | :--- |
| **Kategori** | `{cat}` |
| **Pemulihan HP / MP** | `+{int(it.get("heal_amount", 0))} HP` / `+{int(it.get("mp_amount", 0))} MP` |
| **Harga Beli / Jual** | `{price} Emas` / `{int(it.get("sell_price", 0))} Emas` |

## Keterkaitan Resep & Kerajinan

{chr(10).join("- " + s for s in links_sec)}
"""
        write_note(
            f"04 - Barang & Kuliner/Barang/{ititle}.md",
            {"kategori": "Barang", "subkategori": cat, "id": iid, "harga": price},
            body,
        )

    items_moc = f"""# Katalog Barang, Kuliner, & Kerajinan

Kembali ke [[index|Beranda Arsip Lumina]]

> [!archive-grid] Barang & Material Petualangan ({len(item_cards)})
{chr(10).join(item_cards)}

> [!archive-grid] Buku Resep Perapian & Hidangan Khas ({len(meal_cards)})
{chr(10).join(meal_cards)}
"""
    write_note(
        "04 - Barang & Kuliner/00 - Katalog Barang, Masakan, & Tempa.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Barang & Kuliner"},
        items_moc,
        with_notes=False,
    )

    # ==================================================================
    # 05 - GEOGRAFI BENUA LUMINA (16 WILAYAH SALING TERHUBUNG)
    # ==================================================================
    reg_cards: list[str] = []
    neighbors_map: dict[str, list[str]] = {}
    for a, b in seamless_pairs:
        neighbors_map.setdefault(a, []).append(b)
        neighbors_map.setdefault(b, []).append(a)

    map_fallback_icon = save_icon_preview(GODOT / "assets/art/ui/ic_map.png", "region_map_icon.png")

    for rid, nkey, lkey, zone_group, sig_fish in regions_spec:
        rtitle = region_titles[rid]
        rlore = tr(loc, lkey, "Wilayah penjelajahan di Benua Lumina.")
        gnd_png = GODOT / f"assets/art/ground/gnd_{rid}_custom.png"
        rimg = map_fallback_icon
        if gnd_png.exists():
            gim = Image.open(gnd_png).convert("RGB")
            tw = 220
            th = max(1, int(round(gim.height * (tw / gim.width))))
            thumb = gim.resize((tw, th), Image.Resampling.NEAREST)
            rimg = f"map_{rid}.png"
            thumb.save(MEDIA / rimg)

        reg_cards.append(f"> - ![[{rimg}]]\n>   **[[{rtitle}]]**\n>   `{zone_group}` · `{rid}`")

        nb_links = [f"[[{region_titles[nb]}]]" for nb in neighbors_map.get(rid, []) if nb in region_titles]
        mobs_here = [f"[[{m}]]" for m in enemies_by_region.get(rid, [])]
        fish_here = [f"[[{f}]]" for f in fish_by_region.get(rid, [])]
        if sig_fish and sig_fish in fish_titles and f"[[{fish_titles[sig_fish]}]]" not in fish_here:
            fish_here.append(f"[[{fish_titles[sig_fish]}]]")

        # Warga di wilayah ini (termasuk interior miliknya)
        resident_entries: list[str] = []
        related_maps = [rid] + [in_id for in_id, par in interior_to_parent.items() if par == rid]
        for m_id in related_maps:
            for ninfo in npcs_by_map.get(m_id, []):
                nid = ninfo["id"]
                if nid in npc_page_by_id:
                    resident_entries.append(f"[[{npc_page_by_id[nid]}|{ninfo['display']}]]")
                else:
                    resident_entries.append(f"{ninfo['display']} (`{nid}`)")
        if rid == "village":
            resident_entries.insert(0, "[[Arka (Sang Pengelana)]]")

        body = f"""# {rtitle}

> [!entity-card] Wilayah Benua Lumina · {zone_group}
> ![[{rimg}]]
> _{rlore}_
>
> **Scene Peta:** `res://maps/{rid}.tscn` · **Kelompok Kawasan:** `{zone_group}`

## Jaringan Wilayah & Ekosistem

- **Perbatasan Terbuka (*Seamless*):** {", ".join(nb_links) if nb_links else "_Lokasi khusus / terhubung via gerbang portal_"}
- **Monster & Ancaman:** {", ".join(mobs_here) if mobs_here else "_Zona aman pemukiman_"}
- **Spesies Ikan Perairan:** {", ".join(fish_here) if fish_here else "_Tidak ada titik pancing utama_"}

## Tokoh & Warga Setempat

{chr(10).join("- " + r for r in dict.fromkeys(resident_entries)) if resident_entries else "_Wilayah alam liar tanpa pemukiman tetap._"}
"""
        write_note(
            f"05 - Geografi Benua Lumina/Wilayah/{rtitle}.md",
            {"kategori": "Wilayah", "id": rid, "kawasan": zone_group},
            body,
        )

    # Halaman ringkas Gelanggang Kota agar link habitat Kapten Bandit tidak putus
    write_note(
        f"05 - Geografi Benua Lumina/Wilayah/{region_titles['arena']}.md",
        {"kategori": "Wilayah", "id": "arena", "kawasan": "Ibu Kota Lumina"},
        f"""# {region_titles['arena']}

> [!entity-card] Arena Pertarungan Ibu Kota
> ![[{map_fallback_icon}]]
> _Gelanggang ujian ketangkasan petarung di jantung [[{region_titles['kpasar']}]]._

- **Terhubung dengan:** [[{region_titles['kpasar']}]]
- **Penguasa Ujian:** {", ".join(f"[[{m}]]" for m in enemies_by_region.get("arena", []))}
""",
    )

    atlas_moc = f"""# Atlas Geografi Benua Lumina

Kembali ke [[index|Beranda Arsip Lumina]]

> [!archive-grid] 16 Wilayah & Distrik Utama Benua Lumina
{chr(10).join(reg_cards)}
"""
    write_note(
        "05 - Geografi Benua Lumina/00 - Atlas Benua Lumina.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Atlas Benua Lumina"},
        atlas_moc,
        with_notes=False,
    )

    # ==================================================================
    # 06 - GALERI ASET VISUAL (ART ATLAS LENGKAP BIAR GAMPANG DILIHAT!)
    # ==================================================================
    art_sections = [
        (
            "Bangunan & Benteng Kota",
            "Semua rumah desa, gedung Akademi, gerbang benteng, tembok kota, dan menara.",
            [GODOT / "assets/art/buildings", GODOT / "assets/art/academy"],
            lambda p: p.parent.name == "buildings" or p.name.startswith(("bld_", "terrace", "stairs", "pavilion", "gazebo", "observatory")),
        ),
        (
            "Pepohonan, Rumput, & Alam",
            "Seluruh varian pohon per bioma, semak, bebatuan, serta 26 aset rumput, ilalang berbulir, dan gelagah air.",
            [GODOT / "assets/art/nature"],
            lambda _p: True,
        ),
        (
            "Tangga, Tebing, & Properti Dunia",
            "Tangga desa, batu tebing siku, lentera, bangku, gerobak, properti salju, padang angin, dan taman kota.",
            [GODOT / "assets/art/props", GODOT / "assets/art/props/city", GODOT / "assets/art/academy"],
            lambda p: p.parent.name in ("props", "city") or not p.name.startswith(("bld_", "terrace", "stairs", "pavilion", "gazebo", "observatory")),
        ),
        (
            "Perabotan & Interior",
            "Meja, rak buku arsip, tempat tidur, perapian, karpet, peti, dan dekorasi dalam ruangan.",
            [GODOT / "assets/art/interior"],
            lambda _p: True,
        ),
        (
            "Antarmuka, Ikon, & Grimoire UI",
            "Seluruh ikon item/senjata/jurus, panel kayu-perkamen, tombol kontrol sentuh, dan elemen HUD.",
            [GODOT / "assets/art/ui"],
            lambda _p: True,
        ),
        (
            "Monster & Atlas Sprite Sheet",
            "Seluruh lembar sprite monster aktif di godot/assets/art/monsters/ beserta atlas bersih Slime Bara (Ember Slime).",
            [GODOT / "assets/art/monsters", ROOT / "docs/previews"],
            lambda p: p.parent.name == "monsters" or p.name == "ember_slime_sheet_preview.png",
        ),
    ]

    gallery_summary_rows: list[str] = []
    total_visual_pngs = 0

    for sec_title, sec_desc, folders, pred in art_sections:
        png_files: list[Path] = []
        seen_paths: set[Path] = set()
        for fld in folders:
            if not fld.exists():
                continue
            for p in sorted(fld.glob("*.png")):
                if p not in seen_paths and pred(p):
                    seen_paths.add(p)
                    png_files.append(p)

        cards: list[str] = []
        table_rows: list[str] = []
        for p in png_files:
            total_visual_pngs += 1
            rel_res = ("res://" + p.relative_to(GODOT).as_posix()) if p.is_relative_to(GODOT) else p.relative_to(ROOT).as_posix()
            w, h, n_cols, n_black = inspect_png_stats(p)
            media_name = f"art_{p.parent.name}_{p.name}"
            # Untuk bangunan besar jangan diperbesar berlebihan; untuk prop kecil perbesar 2x-3x nearest agar jelas
            im = Image.open(p).convert("RGBA")
            if max(w, h) <= 36:
                im_out = trim_and_upscale(im, target_min=60, max_scale=3, pad=2)
            elif max(w, h) <= 72:
                im_out = trim_and_upscale(im, target_min=72, max_scale=2, pad=2)
            else:
                im_out = im
            im_out.save(MEDIA / media_name)

            use_cnt = usage.get(rel_res, 0)
            art_bible_badge = "0 `#000000`" if n_black == 0 else f"{n_black} px `#000000`"
            cards.append(
                f"> - ![[{media_name}]]\n"
                f">   **`{p.name}`**\n"
                f">   `{w}×{h} px` · {n_cols} warna · Dipakai `{use_cnt}×`"
            )
            table_rows.append(
                f"| `{p.name}` | `{w}×{h} px` | {n_cols} | {art_bible_badge} | `{use_cnt}×` | `{rel_res}` |"
            )

        gallery_summary_rows.append(f"| **[[{sec_title}]]** | `{len(png_files)} aset PNG` | {sec_desc} |")

        sec_md = f"""# {sec_title}

Kembali ke [[00 - Indeks Galeri Aset|Indeks Galeri Aset]] · [[index|Beranda Arsip Lumina]]

_{sec_desc}_

> [!archive-grid] Pratinjau Visual {sec_title} ({len(png_files)} PNG)
{chr(10).join(cards)}

## Tabel Spesifikasi Teknis & Audit Art Bible

| Nama File | Ukuran Asli | Jumlah Warna | Cek Hitam Pekat (`#000000`) | Pemakaian di Proyek | Path Godot |
| :--- | :--- | :--- | :--- | :--- | :--- |
{chr(10).join(table_rows)}
"""
        write_note(
            f"06 - Galeri Aset Visual/{sec_title}.md",
            {"cssclasses": ["lumina-wide"], "kategori": "Galeri Aset", "jumlah_aset": len(png_files)},
            sec_md,
            with_notes=False,
        )

    # Katalog Audio BGM & SFX
    audio_rows: list[str] = []
    audio_files = sorted(
        list((GODOT / "assets/audio").rglob("*.mp3"))
        + list((GODOT / "assets/audio").rglob("*.ogg"))
        + list((GODOT / "assets/audio").rglob("*.wav"))
    )
    for ap in audio_files:
        rel_res = "res://" + ap.relative_to(GODOT).as_posix()
        kb = round(ap.stat().st_size / 1024.0, 1)
        kind = "BGM Musik" if ap.suffix.lower() == ".mp3" or "bgm" in ap.as_posix().lower() else "Efek Suara (SFX)"
        audio_rows.append(f"| `{ap.name}` | {kind} | `{kb} KB` | `{usage.get(rel_res, 0)}×` | `{rel_res}` |")

    gallery_summary_rows.append(f"| **[[Katalog Audio BGM & SFX]]** | `{len(audio_files)} klip audio` | Musik latar wilayah (BGM) dan efek suara (SFX). |")

    write_note(
        "06 - Galeri Aset Visual/Katalog Audio BGM & SFX.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Galeri Audio", "jumlah_aset": len(audio_files)},
        f"""# Katalog Audio BGM & SFX

Kembali ke [[00 - Indeks Galeri Aset|Indeks Galeri Aset]] · [[index|Beranda Arsip Lumina]]

| Nama File | Jenis | Ukuran | Referensi Kode | Path Godot |
| :--- | :--- | :--- | :--- | :--- |
{chr(10).join(audio_rows)}
""",
        with_notes=False,
    )

    gallery_index = f"""# Galeri Aset Visual & Audio (Art Atlas)

Kembali ke [[index|Beranda Arsip Lumina]]

Halaman ini mendokumentasikan seluruh **{total_visual_pngs} aset PNG visual** dan **{len(audio_files)} klip audio** di dalam proyek lengkap dengan pratinjau *nearest-neighbor*, ukuran piksel asli, cek palet warna `ART_BIBLE.md`, dan jumlah pemakaian di `.tscn`/`.tres`/`.gd`.

| Koleksi Galeri | Jumlah | Cakupan |
| :--- | :--- | :--- |
{chr(10).join(gallery_summary_rows)}
"""
    write_note(
        "06 - Galeri Aset Visual/00 - Indeks Galeri Aset.md",
        {"cssclasses": ["lumina-wide"], "kategori": "Indeks", "judul": "Galeri Aset Visual"},
        gallery_index,
        with_notes=False,
    )

    # ==================================================================
    # 00 - BERANDA UTAMA ARCHIVE (`index.md` — Kompatibel Obsidian & Quartz 4)
    # ==================================================================
    ic_sword = save_icon_preview(GODOT / "assets/art/ui/ic_sword_big.png", "nav_equip.png")
    ic_mob = enemies_data[-1]["_img"] if enemies_data else map_fallback_icon
    ic_npc = hero_img or map_fallback_icon
    ic_bag = save_icon_preview(GODOT / "assets/art/ui/ic_bag.png", "nav_items.png")
    ic_world = save_icon_preview(GODOT / "assets/art/ui/ic_compass.png", "nav_world.png")
    ic_art = save_icon_preview(GODOT / "assets/art/ui/ic_book.png", "nav_art.png")

    home_md = f"""# Arsip Ensiklopedia Legenda Lumina

Selamat datang di **Arsip Resmi Legenda Lumina** — pusat dokumentasi *lore*, statistik, penghuni dunia, dan galeri aset *pixel-art* bergaya **Genshin Impact Archive** yang terhubung penuh lewat `[[Wikilink]]`.

> [!archive-grid] Pintu Utama Arsip ({total_visual_pngs} PNG · {len(enemies_data)} Makhluk · {len(rig_dirs)} Rig Karakter · 16 Wilayah)
> - ![[{ic_sword}]]
>   **[[00 - Katalog Perlengkapan & Jurus|Perlengkapan & Jurus]]**
>   `{len(weapons_data)} Senjata · {len(armors_data)} Zirah · 5 Jurus · 6 Rune`
> - ![[{ic_mob}]]
>   **[[00 - Bestiarium & Fauna|Makhluk Hidup]]**
>   `{len(enemies_data)} Monster & Bos · 6 Ikan · [[01 - Master Mob Design Checklist|Checklist 53 Poin]]`
> - ![[{ic_npc}]]
>   **[[00 - Direktori Tokoh & Warga|Tokoh & Warga]]**
>   `Arka · 18 Tokoh Kunci · {len(rig_dirs)} Skin Rig`
> - ![[{ic_bag}]]
>   **[[00 - Katalog Barang, Masakan, & Tempa|Barang & Kuliner]]**
>   `{len(items_data)} Item · {len(meals)} Resep Masakan`
> - ![[{ic_world}]]
>   **[[00 - Atlas Benua Lumina|Geografi Benua Lumina]]**
>   `16 Wilayah & Distrik Kota`
> - ![[{ic_art}]]
>   **[[00 - Indeks Galeri Aset|Galeri Aset Visual]]**
>   `{total_visual_pngs} Aset PNG + {len(audio_files)} Audio`

## Cara Pakai Cepat di Obsidian & Quartz 4

1. **Buka di Obsidian:** Klik **Open folder as vault** → pilih folder `lumina-archive` di dalam repositori ini. Tema *pixel-art* tajam & kartu bergaya Genshin otomatis aktif!
2. **Lihat Peta Jaringan Dunia (*Graph View*):** Tekan `Cmd + G` di Obsidian — setiap Wilayah, Monster, Tokoh, Item, dan Resep sudah diberi kode warna otomatis dan saling terhubung!
3. **Sinkronisasi Otomatis (< 2 detik):** Setiap kali selesai menambah aset/item/monster baru di Godot, jalankan:
   ```bash
   python3 tools/build_obsidian_archive.py
   ```
   *(Catatan manual yang kamu tulis di bagian **Catatan Desain** pada tiap halaman aman dan tidak akan pernah ditimpa).*
4. **Publish Gratis ke Web dengan Quartz 4 (Opsional Kapan Saja):**
   ```bash
   npx quartz create   # arahkan content folder ke ./lumina-archive
   npx quartz build --serve
   ```
"""
    write_note(
        "index.md",
        {"title": "Arsip Ensiklopedia Legenda Lumina", "cssclasses": ["lumina-wide"]},
        home_md,
        with_notes=False,
    )

    print(
        f"Selesai membangun lumina-archive/: "
        f"{len(weapons_data)} senjata, {len(armors_data)} zirah, {len(enemies_data)} monster/bos, "
        f"{len(rig_dirs)} skin rig, {len(items_data)} item, {len(meals)} masakan, "
        f"16 wilayah, {total_visual_pngs} PNG galeri aset, & {len(audio_files)} audio."
    )


if __name__ == "__main__":
    main()

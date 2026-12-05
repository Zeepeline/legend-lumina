"""Render 3 pilihan desain HUD pixel-art 1:1 (480x270 -> 1440x810 nearest) di atas adegan nyata Desa Lumina.

Ketiga opsi menampilkan data yang 100% identik dengan HUD aktif saat ini:
- Potret Arka, Lv 8, bar HP (dengan jejak ghost), Stamina, MP, dan EXP
- Jam/Hari (H1 09:15 + ikon matahari), tombol menu, dan pil buff aktif (* Sup 2:45)
- Koin (43), Botol & Ramuan (3 +2), Misi Aktif + penunjuk arah (BD · Misi Aktif, utuh tanpa terpotong),
  dan Minimap real-terrain Desa Lumina lengkap dengan penanda pemain/NPC/portal/wayfinder
- SpellBar 5 jurus (fire aktif, venom, nova, heal, holy) dengan biaya MP (3, 4, 6, 8, 10)
  terpisah rapi dari ikon, serta prompt interaksi [E] Bicara.

Jalankan dari akar repo:
  python3 tools/hud_wood/preview_hud_options.py
"""
from __future__ import annotations

import os
import re
from pathlib import Path
from typing import Callable
from PIL import Image

REPO_ROOT = Path(__file__).resolve().parents[2]
UI_ART_DIR = REPO_ROOT / "godot" / "assets" / "art" / "ui"
HERO_TEX_PATH = REPO_ROOT / "godot" / "assets" / "art" / "hero" / "hero_mc2.png"
BACKDROP_PATH = Path(
    "/Users/herlambang/.gemini/antigravity/brain/b36536c8-fe55-4913-998c-6b9aaf26932a/scratch/hud_backdrop_480.png"
)
MINIMAP_PATH = Path(
    "/Users/herlambang/.gemini/antigravity/brain/b36536c8-fe55-4913-998c-6b9aaf26932a/scratch/village_minimap_68x48.png"
)
OUT_DIR = REPO_ROOT / "docs" / "previews"

BASE_W = 480
BASE_H = 270
SCALE = 3

# Zona UI lain yang wajib bebas tabrakan
SAFE_EXCLUSIONS: list[tuple[str, tuple[int, int, int, int]]] = [
    ("FeatureTooltip", (132, 26, 348, 86)),
    ("TouchJoystick", (14, 184, 86, 256)),
    ("TouchActionPad", (340, 170, 474, 264)),
]


class PixelFont:
    """Renderer BMFont 1:1 untuk lumina_pixel.fnt + lumina_pixel.png."""

    def __init__(self, fnt_path: Path, atlas_path: Path) -> None:
        self.atlas = Image.open(atlas_path).convert("RGBA")
        self.glyphs: dict[int, dict[str, int]] = {}
        with fnt_path.open("r", encoding="utf-8") as fh:
            for line in fh:
                if line.startswith("char "):
                    kv = {k: int(v) for k, v in re.findall(r"(\w+)=([-\d]+)", line)}
                    self.glyphs[kv["id"]] = kv

    def measure(self, text: str) -> int:
        width = 0
        for ch in text:
            g = self.glyphs.get(ord(ch)) or self.glyphs.get(ord(" "))
            if g is not None:
                width += g["xadvance"]
        return width

    def draw(
        self,
        dst: Image.Image,
        x: int,
        y: int,
        text: str,
        color: tuple[int, int, int, int],
        shadow: tuple[int, int, int, int] | None = None,
    ) -> int:
        if shadow is not None:
            self._draw_pass(dst, x + 1, y + 1, text, shadow)
        return self._draw_pass(dst, x, y, text, color)

    def _draw_pass(
        self,
        dst: Image.Image,
        x: int,
        y: int,
        text: str,
        color: tuple[int, int, int, int],
    ) -> int:
        cx = x
        for ch in text:
            g = self.glyphs.get(ord(ch)) or self.glyphs.get(ord(" "))
            if g is None:
                continue
            gx, gy, gw, gh = g["x"], g["y"], g["width"], g["height"]
            ox, oy = g["xoffset"], g["yoffset"]
            for py in range(gh):
                for px in range(gw):
                    r, gr, b, a = self.atlas.getpixel((gx + px, gy + py))
                    if a > 0:
                        blend_px(dst, cx + ox + px, y + oy + py, color)
            cx += g["xadvance"]
        return cx - x


def rgba(hex_col: str, alpha: int = 255) -> tuple[int, int, int, int]:
    h = hex_col.lstrip("#")
    return (int(h[0:2], 16), int(h[2:4], 16), int(h[4:6], 16), alpha)


def blend_px(dst: Image.Image, x: int, y: int, col: tuple[int, int, int, int]) -> None:
    if not (0 <= x < dst.width and 0 <= y < dst.height):
        return
    sa = col[3]
    if sa <= 0:
        return
    if sa >= 255:
        dst.putpixel((x, y), col)
        return
    dr, dg, db, da = dst.getpixel((x, y))
    if da == 0:
        dst.putpixel((x, y), col)
        return
    inv = 255 - sa
    out_a = sa + (da * inv) // 255
    if out_a <= 0:
        return
    out_r = (col[0] * sa + dr * da * inv // 255) // out_a
    out_g = (col[1] * sa + dg * da * inv // 255) // out_a
    out_b = (col[2] * sa + db * da * inv // 255) // out_a
    dst.putpixel((x, y), (out_r, out_g, out_b, out_a))


def fill_rect(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    col: tuple[int, int, int, int],
) -> None:
    for yy in range(y, y + h):
        for xx in range(x, x + w):
            blend_px(dst, xx, yy, col)


def fill_chamfer_rect(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    col: tuple[int, int, int, int],
    cut: int = 1,
) -> None:
    for yy in range(y, y + h):
        dy = min(yy - y, y + h - 1 - yy)
        inset = max(0, cut - dy)
        for xx in range(x + inset, x + w - inset):
            blend_px(dst, xx, yy, col)


def draw_panel_box(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    outer_border: tuple[int, int, int, int],
    rim_col: tuple[int, int, int, int],
    rim_hi: tuple[int, int, int, int],
    rim_lo: tuple[int, int, int, int],
    fill_col: tuple[int, int, int, int],
    cut: int = 1,
    inner_border: tuple[int, int, int, int] | None = None,
) -> None:
    fill_chamfer_rect(dst, x, y, w, h, outer_border, cut=cut)
    fill_chamfer_rect(dst, x + 1, y + 1, w - 2, h - 2, rim_col, cut=max(0, cut - 1))
    fill_rect(dst, x + 1 + max(0, cut - 1), y + 1, w - 2 - 2 * max(0, cut - 1), 1, rim_hi)
    fill_rect(dst, x + 1 + max(0, cut - 1), y + h - 2, w - 2 - 2 * max(0, cut - 1), 1, rim_lo)
    inset = 2
    if inner_border is not None:
        fill_rect(dst, x + 2, y + 2, w - 4, h - 4, inner_border)
        inset = 3
    fill_rect(dst, x + inset, y + inset, w - 2 * inset, h - 2 * inset, fill_col)


def draw_circle_panel(
    dst: Image.Image,
    cx: float,
    cy: float,
    r_outer: float,
    outer_col: tuple[int, int, int, int],
    rim_col: tuple[int, int, int, int],
    rim_hi: tuple[int, int, int, int],
    rim_lo: tuple[int, int, int, int],
    inner_edge: tuple[int, int, int, int],
    fill_col: tuple[int, int, int, int],
) -> None:
    min_x = int(cx - r_outer - 1)
    max_x = int(cx + r_outer + 2)
    min_y = int(cy - r_outer - 1)
    max_y = int(cy + r_outer + 2)
    for yy in range(min_y, max_y):
        for xx in range(min_x, max_x):
            d = ((xx - cx) ** 2 + (yy - cy) ** 2) ** 0.5
            if d > r_outer:
                continue
            if d > r_outer - 1.05:
                col = outer_col
            elif d > r_outer - 3.05:
                diag = (xx - cx) + (yy - cy)
                if diag < -r_outer * 0.45:
                    col = rim_hi
                elif diag > r_outer * 0.45:
                    col = rim_lo
                else:
                    col = rim_col
            elif d > r_outer - 4.0:
                col = inner_edge
            else:
                col = fill_col
            blend_px(dst, xx, yy, col)


def paste_sprite(dst: Image.Image, spr: Image.Image, x: int, y: int) -> None:
    for py in range(spr.height):
        for px in range(spr.width):
            col = spr.getpixel((px, py))
            if col[3] > 0:
                blend_px(dst, x + px, y + py, col)


def draw_pixel_icon_grid(
    dst: Image.Image,
    x: int,
    y: int,
    rows: list[str],
    palette: dict[str, tuple[int, int, int, int]],
) -> None:
    for ry, row in enumerate(rows):
        for rx, ch in enumerate(row):
            if ch in palette:
                blend_px(dst, x + rx, y + ry, palette[ch])


def draw_wayfinder_arrow(
    dst: Image.Image,
    x: int,
    y: int,
    outline_col: tuple[int, int, int, int],
    gold_col: tuple[int, int, int, int],
    hi_col: tuple[int, int, int, int],
) -> None:
    """Panah penunjuk Barat Daya (BD) 7x7 piksel tajam."""
    grid = [
        ".....OO",
        "....OGG",
        "..OOGGO",
        ".OGHGGO",
        "OGHGG..",
        "OGGGO..",
        "OOOO...",
    ]
    draw_pixel_icon_grid(dst, x, y, grid, {"O": outline_col, "G": gold_col, "H": hi_col})


def draw_resource_bar(
    dst: Image.Image,
    x: int,
    y: int,
    w: int,
    h: int,
    ratio: float,
    border: tuple[int, int, int, int],
    bg: tuple[int, int, int, int],
    fill: tuple[int, int, int, int],
    hi: tuple[int, int, int, int],
    lo: tuple[int, int, int, int],
    ghost_ratio: float = -1.0,
    ghost_col: tuple[int, int, int, int] | None = None,
    cut: int = 1,
    segments: int = 0,
    bevel_top: tuple[int, int, int, int] | None = None,
) -> None:
    fill_chamfer_rect(dst, x, y, w, h, border, cut=cut)
    if bevel_top is not None:
        fill_rect(dst, x + 1, y, w - 2, 1, bevel_top)
    iw = w - 2
    ih = h - 2
    fill_rect(dst, x + 1, y + 1, iw, ih, bg)
    if ghost_col is not None and ghost_ratio > ratio:
        gw = int(iw * ghost_ratio)
        if gw >= 1:
            fill_rect(dst, x + 1, y + 1, gw, ih, ghost_col)
    fw = int(iw * ratio)
    if fw >= 1:
        fill_rect(dst, x + 1, y + 1, fw, ih, fill)
        if ih >= 3:
            fill_rect(dst, x + 1, y + 1, fw, 1, hi)
            fill_rect(dst, x + 1, y + h - 2, fw, 1, lo)
    if segments > 1 and iw >= 12:
        for s in range(1, segments):
            sx = x + 1 + (iw * s) // segments
            fill_rect(dst, sx, y + 1, 1, 1 if ih >= 4 else 0, border)
            blend_px(dst, sx, y + 1, border)


def build_populated_minimap(base_map: Image.Image, border_tint: tuple[int, int, int, int]) -> Image.Image:
    """Tambahkan penanda MinimapHud autentik (pemain, NPC, portal, peti, wayfinder BD)."""
    mm = base_map.copy().convert("RGBA")
    ol = border_tint

    def dot2(cx: int, cy: int, col: tuple[int, int, int, int]) -> None:
        fill_rect(mm, cx - 1, cy - 1, 4, 4, ol)
        fill_rect(mm, cx, cy, 2, 2, col)

    def diamond5(cx: int, cy: int, fill_c: tuple[int, int, int, int], core_c: tuple[int, int, int, int]) -> None:
        fill_rect(mm, cx - 1, cy - 3, 3, 7, ol)
        fill_rect(mm, cx - 3, cy - 1, 7, 3, ol)
        fill_rect(mm, cx - 2, cy - 2, 5, 5, ol)
        fill_rect(mm, cx, cy - 2, 1, 5, fill_c)
        fill_rect(mm, cx - 2, cy, 5, 1, fill_c)
        fill_rect(mm, cx - 1, cy - 1, 3, 3, fill_c)
        blend_px(mm, cx, cy, core_c)

    # Portal / pintu biru
    for px, py in [(24, 15), (42, 20), (22, 31)]:
        dot2(px, py, (87, 184, 255, 255))
    # Peti sian
    dot2(14, 34, (115, 240, 255, 255))
    # NPC warga (hijau) & pemberi misi/toko (emas)
    for nx, ny in [(27, 25), (48, 22), (38, 30)]:
        dot2(nx, ny, (173, 245, 143, 255))
    for kx, ky in [(31, 19), (44, 15)]:
        dot2(kx, ky, (255, 214, 71, 255))

    # Wayfinder BD di tepi kiri-bawah minimap
    diamond5(6, mm.height - 6, (255, 219, 61, 255), (255, 250, 209, 255))

    # Pemain menghadap bawah (Selatan) di pusat desa
    pcx, pcy = 34, 26
    fill_rect(mm, pcx - 2, pcy - 2, 5, 5, ol)
    fill_rect(mm, pcx - 1, pcy + 1, 3, 3, ol)
    fill_rect(mm, pcx - 1, pcy - 1, 3, 3, (255, 250, 230, 255))
    blend_px(mm, pcx, pcy + 2, (255, 219, 87, 255))
    return mm


def load_assets() -> dict[str, object]:
    font = PixelFont(UI_ART_DIR / "lumina_pixel.fnt", UI_ART_DIR / "lumina_pixel.png")
    portrait = Image.open(HERO_TEX_PATH).convert("RGBA").crop((22, 8, 44, 29))
    icons = {
        name: Image.open(UI_ART_DIR / f"ic_{name}.png").convert("RGBA")
        for name in ["sun", "menu", "coin", "potion", "scroll", "fire", "venom", "nova", "heal", "holy"]
    }
    # ic_menu.png punya 2 baris kosong di atas (y=0..1); crop ke bbox aktif 10x11 agar terpusat presisi.
    icons["menu"] = icons["menu"].crop((1, 2, 11, 13))
    minimap = Image.open(MINIMAP_PATH).convert("RGBA")
    backdrop = Image.open(BACKDROP_PATH).convert("RGBA")
    return {"font": font, "portrait": portrait, "icons": icons, "minimap": minimap, "backdrop": backdrop}


def paste_sprite_in_circle(dst: Image.Image, spr: Image.Image, x: int, y: int, cx: float, cy: float, max_r: float) -> None:
    for py in range(spr.height):
        for px in range(spr.width):
            dx = (x + px) - cx
            dy = (y + py) - cy
            if (dx * dx + dy * dy) <= max_r * max_r:
                col = spr.getpixel((px, py))
                if col[3] > 0:
                    blend_px(dst, x + px, y + py, col)


# ---------------------------------------------------------------------------
# Palet warna terpisah kontras dari latar Desa Lumina (rumput hangat, tanah, jerami)
# ---------------------------------------------------------------------------
BAR_HP = (rgba("#e03642"), rgba("#ff858b"), rgba("#8f1a28"), rgba("#f5ce69"))
BAR_STA = (rgba("#34c772"), rgba("#8cf5b5"), rgba("#1d7d47"))
BAR_MP = (rgba("#2c94f0"), rgba("#96dcff"), rgba("#185499"))
BAR_EXP = (rgba("#f5c547"), rgba("#fff2a8"), rgba("#b07b1c"))


def add_drop_shadow(
    layer: Image.Image,
    dx: int = 2,
    dy: int = 2,
    col: tuple[int, int, int, int] = (10, 14, 28, 132),
) -> Image.Image:
    """Tambahkan bayangan jatuh dingin (tanpa #000000) agar panel HUD mengambang tegas di atas dunia."""
    shadow = Image.new("RGBA", layer.size, (0, 0, 0, 0))
    w, h = layer.size
    for y in range(h):
        for x in range(w):
            _, _, _, a = layer.getpixel((x, y))
            if a >= 180:
                for ox, oy in ((1, 1), (dx, dy)):
                    sx, sy = x + ox, y + oy
                    if 0 <= sx < w and 0 <= sy < h:
                        shadow.putpixel((sx, sy), col)
    return Image.alpha_composite(shadow, layer)


# ---------------------------------------------------------------------------
# OPSI A — Dimraeth Midnight Slate & Silver
# ---------------------------------------------------------------------------
def render_opsi_a(assets: dict[str, object]) -> tuple[Image.Image, list[tuple[int, int, int, int]]]:
    layer = Image.new("RGBA", (BASE_W, BASE_H), (0, 0, 0, 0))
    font: PixelFont = assets["font"]  # type: ignore[assignment]
    portrait: Image.Image = assets["portrait"]  # type: ignore[assignment]
    icons: dict[str, Image.Image] = assets["icons"]  # type: ignore[assignment]
    bboxes: list[tuple[int, int, int, int]] = []

    OUT = rgba("#0b101d")
    STEEL = rgba("#5d7191")
    SILVER = rgba("#c4d7ed")
    STEEL_LO = rgba("#33415c")
    SLATE = rgba("#121828", 240)
    SLATE_IN = rgba("#1b2438", 242)
    CYAN = rgba("#6ce0ff")
    GOLD = rgba("#f5d276")
    GOLD_HI = rgba("#fff2ba")
    CREAM = rgba("#eef5ff")
    TEXT_SH = rgba("#0c1120")

    # 1. Medali potret oktagonal baja-perak 32x32
    draw_panel_box(layer, 5, 5, 32, 32, OUT, STEEL, SILVER, STEEL_LO, SLATE_IN, cut=3, inner_border=GOLD)
    for rx, ry in [(7, 7), (34, 7), (7, 34), (34, 34)]:
        blend_px(layer, rx, ry, CYAN)
    paste_sprite(layer, portrait, 10, 10)
    bboxes.append((5, 5, 37, 37))

    # Lencana perisai Lv 8 perak-emas
    draw_panel_box(layer, 6, 33, 30, 13, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    lvl_txt = "Lv 8"
    font.draw(layer, 6 + (30 - font.measure(lvl_txt)) // 2, 35, lvl_txt, GOLD_HI, TEXT_SH)
    bboxes.append((6, 33, 36, 46))

    # 2. Floating chamfered bars kontras tinggi tanpa kotak krem besar
    # HP (86x9) + takik 25%
    hp_c, hp_hi, hp_lo, hp_gh = BAR_HP
    draw_panel_box(layer, 39, 7, 86, 9, OUT, STEEL, SILVER, STEEL_LO, rgba("#21121e", 242), cut=1)
    fill_rect(layer, 41, 9, int(82 * 0.85), 5, hp_gh)
    hp_w = int(82 * 0.72)
    fill_rect(layer, 41, 9, hp_w, 5, hp_c)
    fill_rect(layer, 41, 9, hp_w, 1, hp_hi)
    fill_rect(layer, 41, 13, hp_w, 1, hp_lo)
    for s in (1, 2, 3):
        blend_px(layer, 41 + (82 * s) // 4, 9, OUT)
    bboxes.append((39, 7, 125, 16))

    # Stamina zamrud-mint (76x6)
    st_c, st_hi, st_lo = BAR_STA
    draw_panel_box(layer, 39, 18, 76, 6, OUT, STEEL, SILVER, STEEL_LO, rgba("#10221d", 242), cut=1)
    st_w = int(72 * 0.82)
    fill_rect(layer, 41, 20, st_w, 2, st_c)
    fill_rect(layer, 41, 20, st_w, 1, st_hi)
    bboxes.append((39, 18, 115, 24))

    # MP safir-sian (68x7)
    mp_c, mp_hi, mp_lo = BAR_MP
    draw_panel_box(layer, 39, 26, 68, 7, OUT, STEEL, SILVER, STEEL_LO, rgba("#111a33", 242), cut=1)
    mp_w = int(64 * 0.68)
    fill_rect(layer, 41, 28, mp_w, 3, mp_c)
    fill_rect(layer, 41, 28, mp_w, 1, mp_hi)
    bboxes.append((39, 26, 107, 33))

    # EXP emas (64x5)
    ex_c, ex_hi, _ = BAR_EXP
    fill_rect(layer, 39, 35, 64, 5, OUT)
    fill_rect(layer, 40, 36, 62, 3, rgba("#26222c"))
    ex_w = int(62 * 0.64)
    fill_rect(layer, 40, 36, ex_w, 3, ex_c)
    fill_rect(layer, 40, 36, ex_w, 1, ex_hi)
    bboxes.append((39, 35, 103, 40))

    # 3. Jam/Hari + Menu terpisah bersih di bawah perisai Lv 8
    draw_panel_box(layer, 5, 48, 60, 14, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    paste_sprite(layer, icons["sun"], 9, 51)
    font.draw(layer, 19, 50, "H1 09:15", CREAM, TEXT_SH)
    bboxes.append((5, 48, 65, 62))

    draw_panel_box(layer, 67, 48, 17, 15, OUT, STEEL, SILVER, STEEL_LO, SLATE_IN, cut=1)
    paste_sprite(layer, icons["menu"], 70, 50)
    bboxes.append((67, 48, 84, 63))

    # Pil Buff aktif (* Sup 2:45) — warna teal-cyan dingin
    draw_panel_box(layer, 5, 64, 60, 13, OUT, rgba("#338087"), rgba("#72edd8"), STEEL_LO, rgba("#122630", 238), cut=1)
    font.draw(layer, 10, 66, "* Sup 2:45", rgba("#aefce8"), TEXT_SH)
    bboxes.append((5, 64, 65, 77))

    # 4. Klaster kanan atas: Koin+Ramuan (y<=21) + Minimap baja-perak + Strip Misi Aktif
    draw_panel_box(layer, 318, 5, 79, 16, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    paste_sprite(layer, icons["coin"], 323, 10)
    font.draw(layer, 331, 8, "43", CREAM, TEXT_SH)
    fill_rect(layer, 347, 8, 1, 10, STEEL)
    paste_sprite(layer, icons["potion"], 352, 10)
    font.draw(layer, 360, 8, "3", CREAM, TEXT_SH)
    font.draw(layer, 368, 8, "+2", rgba("#7af5b2"), TEXT_SH)
    bboxes.append((318, 5, 397, 21))

    # Minimap taktis x=401..474, y=5..70
    draw_panel_box(layer, 401, 5, 74, 66, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    fill_rect(layer, 403, 7, 70, 12, SLATE_IN)
    fill_rect(layer, 403, 18, 70, 1, STEEL)
    font.draw(layer, 403 + (70 - font.measure("Desa Lumina")) // 2, 8, "Desa Lumina", CREAM, TEXT_SH)
    mm = build_populated_minimap(assets["minimap"], OUT)  # type: ignore[arg-type]
    fill_rect(layer, 403, 20, 70, 50, OUT)
    paste_sprite(layer, mm, 404, 21)
    for cx, cy, dx, dy in [(401, 5, 1, 1), (474, 5, -1, 1), (401, 70, 1, -1), (474, 70, -1, -1)]:
        for k in range(3):
            blend_px(layer, cx + dx * k, cy, CYAN)
            blend_px(layer, cx, cy + dy * k, CYAN)
    bboxes.append((401, 5, 475, 71))

    # Strip Misi Aktif (x=362..474)
    draw_panel_box(layer, 362, 73, 113, 15, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    paste_sprite(layer, icons["scroll"], 367, 77)
    draw_wayfinder_arrow(layer, 378, 77, OUT, GOLD, GOLD_HI)
    font.draw(layer, 388, 76, "BD · Misi Aktif", GOLD_HI, TEXT_SH)
    bboxes.append((362, 73, 475, 88))

    # 5. Prompt [E] Bicara di atas SpellBar
    draw_panel_box(layer, 206, 211, 68, 17, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=1)
    fill_rect(layer, 210, 214, 17, 11, CYAN)
    fill_rect(layer, 211, 215, 15, 9, SLATE_IN)
    font.draw(layer, 212, 215, "[E]", GOLD_HI)
    font.draw(layer, 231, 215, "Bicara", CREAM, TEXT_SH)
    bboxes.append((206, 211, 274, 228))

    # 6. SpellBar Dock Besi-Perak 5 slot + aksen sian-emas pada slot aktif
    draw_panel_box(layer, 170, 230, 140, 36, OUT, STEEL, SILVER, STEEL_LO, SLATE, cut=2)
    skills = [("fire", "3"), ("venom", "4"), ("nova", "6"), ("heal", "8"), ("holy", "10")]
    for idx, (sk, cost) in enumerate(skills):
        sx = 175 + idx * 26
        sy = 236
        is_act = idx == 0
        bdr = CYAN if is_act else STEEL
        fill_chamfer_rect(layer, sx, sy, 24, 28, OUT, cut=1)
        fill_rect(layer, sx + 1, sy + 1, 22, 26, bdr)
        fill_rect(layer, sx + 2, sy + 2, 20, 15, rgba("#253659") if is_act else rgba("#182036"))
        paste_sprite(layer, icons[sk], sx + 6, sy + 4)
        fill_rect(layer, sx + 2, sy + 17, 20, 9, rgba("#0f1526"))
        fill_rect(layer, sx + 2, sy + 17, 20, 1, GOLD if is_act else STEEL_LO)
        cw = font.measure(cost)
        font.draw(layer, sx + 2 + (20 - cw) // 2, sy + 17, cost, rgba("#9ce0ff"), TEXT_SH)
        if is_act:
            for dx, dy in [(0, -2), (-1, -3), (0, -3), (1, -3), (-2, -4), (-1, -4), (0, -4), (1, -4), (2, -4)]:
                blend_px(layer, sx + 12 + dx, sy + dy, GOLD_HI)
    bboxes.append((170, 230, 310, 266))

    return layer, bboxes


# ---------------------------------------------------------------------------
# OPSI B — Lumina Astral Navy & Gold
# ---------------------------------------------------------------------------
def render_opsi_b(assets: dict[str, object]) -> tuple[Image.Image, list[tuple[int, int, int, int]]]:
    layer = Image.new("RGBA", (BASE_W, BASE_H), (0, 0, 0, 0))
    font: PixelFont = assets["font"]  # type: ignore[assignment]
    portrait: Image.Image = assets["portrait"]  # type: ignore[assignment]
    icons: dict[str, Image.Image] = assets["icons"]  # type: ignore[assignment]
    bboxes: list[tuple[int, int, int, int]] = []

    OUT = rgba("#0c1329")
    NAVY = rgba("#132042")
    NAVY_MID = rgba("#1e3366")
    ROYAL = rgba("#2b4787")
    ICE = rgba("#7eb8f5")
    GOLD = rgba("#f0c462")
    GOLD_HI = rgba("#fff0b3")
    GOLD_LO = rgba("#9e7226")
    CREAM = rgba("#eef6ff")
    SHADOW = rgba("#0d1530")

    # 1. Potret berbingkai emas-safir + pita biru-kerajaan Lv 8 menggantung
    draw_panel_box(layer, 5, 5, 29, 29, OUT, GOLD, GOLD_HI, GOLD_LO, rgba("#1c2d5c"), cut=1, inner_border=ICE)
    paste_sprite(layer, portrait, 8, 8)
    bboxes.append((5, 5, 34, 34))

    draw_panel_box(layer, 5, 33, 29, 13, OUT, ROYAL, ICE, NAVY, NAVY_MID, cut=0)
    fill_rect(layer, 6, 33, 27, 1, GOLD)
    fill_rect(layer, 6, 44, 27, 1, GOLD_LO)
    lvl_txt = "Lv 8"
    font.draw(layer, 5 + (29 - font.measure(lvl_txt)) // 2, 35, lvl_txt, GOLD_HI, SHADOW)
    bboxes.append((5, 33, 34, 46))

    # 2. Stepped Astral Navy Bars (x=36..127)
    hp_c, hp_hi, hp_lo, hp_gh = BAR_HP
    draw_panel_box(layer, 36, 6, 91, 9, OUT, ROYAL, GOLD, NAVY, rgba("#291326"), cut=1)
    fill_rect(layer, 38, 8, int(87 * 0.85), 5, hp_gh)
    hp_w = int(87 * 0.72)
    fill_rect(layer, 38, 8, hp_w, 5, hp_c)
    fill_rect(layer, 38, 8, hp_w, 1, hp_hi)
    fill_rect(layer, 38, 12, hp_w, 1, hp_lo)
    blend_px(layer, 125, 10, GOLD_HI)
    bboxes.append((36, 6, 127, 15))

    st_c, st_hi, _ = BAR_STA
    draw_panel_box(layer, 36, 17, 81, 6, OUT, ROYAL, ICE, NAVY, rgba("#122624"), cut=1)
    st_w = int(77 * 0.82)
    fill_rect(layer, 38, 19, st_w, 2, st_c)
    fill_rect(layer, 38, 19, st_w, 1, st_hi)
    bboxes.append((36, 17, 117, 23))

    mp_c, mp_hi, _ = BAR_MP
    draw_panel_box(layer, 36, 25, 73, 7, OUT, ROYAL, ICE, NAVY, rgba("#111b3b"), cut=1)
    mp_w = int(69 * 0.68)
    fill_rect(layer, 38, 27, mp_w, 3, mp_c)
    fill_rect(layer, 38, 27, mp_w, 1, mp_hi)
    bboxes.append((36, 25, 109, 32))

    ex_c, ex_hi, _ = BAR_EXP
    fill_rect(layer, 36, 34, 66, 4, OUT)
    fill_rect(layer, 37, 35, 64, 2, NAVY_MID)
    ex_w = int(64 * 0.64)
    fill_rect(layer, 37, 35, ex_w, 2, ex_c)
    fill_rect(layer, 37, 35, ex_w, 1, ex_hi)
    bboxes.append((36, 34, 102, 38))

    # 3. Jam/Hari + Menu terselip rapi di bawah bar berundak
    draw_panel_box(layer, 36, 40, 62, 14, OUT, ROYAL, GOLD, NAVY, NAVY, cut=1)
    paste_sprite(layer, icons["sun"], 40, 43)
    font.draw(layer, 50, 42, "H1 09:15", CREAM, SHADOW)
    bboxes.append((36, 40, 98, 54))

    draw_panel_box(layer, 100, 40, 17, 15, OUT, GOLD, GOLD_HI, GOLD_LO, NAVY_MID, cut=1)
    paste_sprite(layer, icons["menu"], 103, 42)
    bboxes.append((100, 40, 117, 55))

    # Pil buff aktif (* Sup 2:45)
    draw_panel_box(layer, 5, 56, 62, 13, OUT, ROYAL, ICE, NAVY, NAVY_MID, cut=1)
    font.draw(layer, 11, 58, "* Sup 2:45", GOLD_HI, SHADOW)
    bboxes.append((5, 56, 67, 69))

    # 4. Pita Kanan Atas 2-Lapis (Biru Malam trim perak + Biru Kerajaan trim emas bintang)
    draw_panel_box(layer, 304, 5, 69, 16, OUT, ROYAL, ICE, NAVY, NAVY, cut=1)
    paste_sprite(layer, icons["coin"], 309, 10)
    font.draw(layer, 317, 8, "43", CREAM, SHADOW)
    fill_rect(layer, 333, 8, 1, 10, ICE)
    paste_sprite(layer, icons["potion"], 337, 10)
    font.draw(layer, 345, 8, "3", CREAM, SHADOW)
    font.draw(layer, 353, 8, "+2", rgba("#7af5b2"), SHADOW)
    bboxes.append((304, 5, 373, 21))

    draw_panel_box(layer, 374, 5, 102, 16, OUT, GOLD, GOLD_HI, GOLD_LO, NAVY_MID, cut=1)
    fill_rect(layer, 376, 6, 98, 1, GOLD)
    fill_rect(layer, 376, 19, 98, 1, GOLD_LO)
    paste_sprite(layer, icons["scroll"], 379, 9)
    draw_wayfinder_arrow(layer, 390, 9, OUT, GOLD, GOLD_HI)
    font.draw(layer, 400, 8, "BD · Misi Aktif", GOLD_HI, SHADOW)
    bboxes.append((374, 5, 476, 21))

    # Minimap Astral Navy & Gold (x=400..476, y=24..89)
    draw_panel_box(layer, 400, 24, 76, 66, OUT, ROYAL, GOLD_HI, GOLD_LO, NAVY, cut=1)
    fill_rect(layer, 402, 26, 72, 11, NAVY_MID)
    fill_rect(layer, 402, 37, 72, 1, GOLD)
    font.draw(layer, 402 + (72 - font.measure("Desa Lumina")) // 2, 27, "Desa Lumina", GOLD_HI, SHADOW)
    mm = build_populated_minimap(assets["minimap"], OUT)  # type: ignore[arg-type]
    fill_rect(layer, 403, 39, 70, 50, OUT)
    paste_sprite(layer, mm, 404, 40)
    for rx, ry in [(401, 25), (474, 25), (401, 88), (474, 88)]:
        blend_px(layer, rx, ry, GOLD_HI)
    bboxes.append((400, 24, 476, 90))

    # 5. Prompt Astral Navy [E] Bicara
    draw_panel_box(layer, 206, 209, 68, 15, OUT, GOLD, GOLD_HI, GOLD_LO, NAVY_MID, cut=1)
    font.draw(layer, 206 + (68 - font.measure("[E] Bicara")) // 2, 212, "[E] Bicara", GOLD_HI, SHADOW)
    bboxes.append((206, 209, 274, 224))

    # 6. SpellBar Relik Astral Navy Bertingkat (slot aktif terangkat 3 px!)
    draw_panel_box(layer, 166, 241, 148, 22, OUT, ROYAL, GOLD, NAVY, NAVY, cut=1)
    skills = [("fire", "3"), ("venom", "4"), ("nova", "6"), ("heal", "8"), ("holy", "10")]
    for idx, (sk, cost) in enumerate(skills):
        sx = 173 + idx * 27
        is_act = idx == 0
        sy = 229 if is_act else 233
        rim = GOLD if is_act else ROYAL
        rim_top = GOLD_HI if is_act else ICE
        chamber = rgba("#264180") if is_act else rgba("#182954")
        draw_panel_box(layer, sx, sy, 24, 21, OUT, rim, rim_top, GOLD_LO if is_act else NAVY, chamber, cut=1)
        if is_act:
            fill_rect(layer, sx + 2, sy + 1, 20, 2, ICE)
        paste_sprite(layer, icons[sk], sx + 6, sy + 5)
        fill_rect(layer, sx + 2, sy + 20, 20, 11, OUT)
        fill_rect(layer, sx + 3, sy + 21, 18, 9, rgba("#0e1b3d"))
        cw = font.measure(cost)
        font.draw(layer, sx + 3 + (18 - cw) // 2, sy + 21, cost, GOLD_HI if is_act else CREAM, SHADOW)
    bboxes.append((166, 229, 314, 266))

    return layer, bboxes


# ---------------------------------------------------------------------------
# OPSI C — Frost Porcelain & Cobalt
# ---------------------------------------------------------------------------
def render_opsi_c(assets: dict[str, object]) -> tuple[Image.Image, list[tuple[int, int, int, int]]]:
    layer = Image.new("RGBA", (BASE_W, BASE_H), (0, 0, 0, 0))
    font: PixelFont = assets["font"]  # type: ignore[assignment]
    portrait: Image.Image = assets["portrait"]  # type: ignore[assignment]
    icons: dict[str, Image.Image] = assets["icons"]  # type: ignore[assignment]
    bboxes: list[tuple[int, int, int, int]] = []

    OUT = rgba("#101933")
    COBALT = rgba("#1b2c52")
    COBALT_MID = rgba("#385791")
    ICE_SILVER = rgba("#88ace0")
    ICE_HI = rgba("#d2e5ff")
    PORC = rgba("#eef4fc")
    PORC_SH = rgba("#c4d6ed")
    NAVY_INK = rgba("#172547")
    WHITE = rgba("#f7fbff")
    CYAN = rgba("#68d8ff")
    GOLD = rgba("#f5c547")
    GOLD_HI = rgba("#fff2a8")
    SH_DARK = rgba("#101a36")

    # 1. Medali potret bundar Frost Porcelain & Cobalt (32x32) + permata es-emas di sudut
    draw_circle_panel(layer, 20.5, 20.5, 16.2, OUT, COBALT_MID, ICE_SILVER, COBALT, OUT, rgba("#cfe0f5"))
    paste_sprite_in_circle(layer, portrait, 10, 10, 20.5, 20.5, 11.8)
    gem = [
        ".OO...",
        "OCCOO.",
        "OCGCO.",
        ".OOCO.",
    ]
    draw_pixel_icon_grid(layer, 4, 4, gem, {"O": OUT, "C": CYAN, "G": WHITE})
    bboxes.append((4, 4, 37, 37))

    # Kapsul Lv 8 Porselen-Cobalt
    draw_panel_box(layer, 6, 33, 29, 13, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC, cut=2)
    lvl_txt = "Lv 8"
    font.draw(layer, 6 + (29 - font.measure(lvl_txt)) // 2, 35, lvl_txt, NAVY_INK)
    bboxes.append((6, 33, 35, 46))

    # 2. Tablet Frost Porcelain membulat (x=38..128, y=5..40) + ikon mini 5x5 + bar pekat kontras
    draw_panel_box(layer, 38, 5, 90, 35, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC, cut=2, inner_border=PORC_SH)
    fill_rect(layer, 41, 8, 84, 1, WHITE)

    hp_c, hp_hi, hp_lo, hp_gh = BAR_HP
    draw_pixel_icon_grid(layer, 42, 10, [".O.O.", "ORRRO", "ORRRO", ".ORO.", "..O.."], {"O": OUT, "R": hp_c})
    draw_resource_bar(layer, 49, 9, 74, 7, 0.72, OUT, rgba("#2e1824"), hp_c, hp_hi, hp_lo, ghost_ratio=0.85, ghost_col=hp_gh, cut=1)

    st_c, st_hi, st_lo = BAR_STA
    draw_pixel_icon_grid(layer, 42, 18, ["..OO.", ".OGG.", "OGGGO", ".OG..", "..O.."], {"O": OUT, "G": st_c})
    draw_resource_bar(layer, 49, 18, 74, 5, 0.82, OUT, rgba("#152c24"), st_c, st_hi, st_lo, cut=1)

    mp_c, mp_hi, mp_lo = BAR_MP
    draw_pixel_icon_grid(layer, 42, 24, ["..O..", ".OBO.", "OBBBO", "OBBBO", ".OOO."], {"O": OUT, "B": mp_c})
    draw_resource_bar(layer, 49, 24, 74, 6, 0.68, OUT, rgba("#172342"), mp_c, mp_hi, mp_lo, cut=1)

    ex_c, ex_hi, ex_lo = BAR_EXP
    draw_resource_bar(layer, 42, 33, 81, 4, 0.64, OUT, COBALT, ex_c, ex_hi, ex_lo, cut=0)
    bboxes.append((38, 5, 128, 40))

    # 3. Papan jam cobalt + tombol menu bundar Porselen-Cobalt
    draw_panel_box(layer, 5, 48, 63, 14, OUT, COBALT_MID, ICE_SILVER, COBALT, COBALT, cut=2)
    paste_sprite(layer, icons["sun"], 9, 51)
    font.draw(layer, 19, 50, "H1 09:15", WHITE, SH_DARK)
    bboxes.append((5, 48, 68, 62))

    draw_circle_panel(layer, 79.0, 55.0, 9.2, OUT, COBALT_MID, ICE_SILVER, COBALT, COBALT, COBALT)
    paste_sprite(layer, icons["menu"], 74, 50)
    bboxes.append((69, 45, 89, 65))

    # Pil buff (* Sup 2:45) bernuansa frost-teal dingin
    draw_panel_box(layer, 5, 65, 62, 13, OUT, rgba("#2e7c99"), CYAN, COBALT, rgba("#183b4a"), cut=2)
    font.draw(layer, 10, 67, "* Sup 2:45", rgba("#e3faff"), SH_DARK)
    bboxes.append((5, 65, 67, 78))

    # 4. Plakat kanan atas Porselen (kiri) + Cobalt (kanan)
    draw_panel_box(layer, 294, 4, 182, 17, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC, cut=2)
    paste_sprite(layer, icons["coin"], 299, 10)
    font.draw(layer, 307, 8, "43", NAVY_INK)
    fill_rect(layer, 322, 8, 1, 9, ICE_SILVER)
    paste_sprite(layer, icons["potion"], 327, 10)
    font.draw(layer, 335, 8, "3", NAVY_INK)
    font.draw(layer, 343, 8, "+2", rgba("#147a43"))

    fill_chamfer_rect(layer, 363, 6, 110, 13, COBALT, cut=1)
    paste_sprite(layer, icons["scroll"], 367, 8)
    draw_wayfinder_arrow(layer, 378, 9, OUT, GOLD, GOLD_HI)
    font.draw(layer, 388, 8, "BD · Misi Aktif", GOLD_HI, SH_DARK)
    bboxes.append((294, 4, 476, 21))

    # Minimap Bingkai Cobalt-Porselen (x=400..476, y=23..89)
    draw_panel_box(layer, 400, 23, 76, 66, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC, cut=2)
    fill_rect(layer, 403, 25, 70, 11, PORC)
    fill_rect(layer, 403, 36, 70, 1, COBALT_MID)
    font.draw(layer, 403 + (70 - font.measure("Desa Lumina")) // 2, 26, "Desa Lumina", NAVY_INK)
    mm = build_populated_minimap(assets["minimap"], OUT)  # type: ignore[arg-type]
    fill_rect(layer, 403, 38, 70, 50, OUT)
    paste_sprite(layer, mm, 404, 39)
    draw_pixel_icon_grid(layer, 398, 22, gem, {"O": OUT, "C": CYAN, "G": WHITE})
    bboxes.append((398, 22, 476, 89))

    # 5. Prompt Frost Porcelain [E] Bicara
    draw_panel_box(layer, 207, 211, 66, 15, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC, cut=2)
    font.draw(layer, 207 + (66 - font.measure("[E] Bicara")) // 2, 214, "[E] Bicara", NAVY_INK)
    bboxes.append((207, 211, 273, 226))

    # 6. Satchel Dock Porselen-Cobalt 5 slot (kantung ikon cobalt agar ikon terang menonjol + pil MP porselen)
    draw_panel_box(layer, 168, 230, 144, 36, OUT, COBALT_MID, ICE_SILVER, COBALT, PORC_SH, cut=2)
    skills = [("fire", "3"), ("venom", "4"), ("nova", "6"), ("heal", "8"), ("holy", "10")]
    for idx, (sk, cost) in enumerate(skills):
        sx = 174 + idx * 27
        is_act = idx == 0
        sy = 233 if is_act else 234
        rim = GOLD if is_act else COBALT_MID
        rim_top = GOLD_HI if is_act else ICE_SILVER
        well = rgba("#2c4987") if is_act else rgba("#1f3361")
        draw_panel_box(layer, sx, sy, 24, 21, OUT, rim, rim_top, COBALT, well, cut=1)
        paste_sprite(layer, icons[sk], sx + 6, sy + 4)
        fill_chamfer_rect(layer, sx + 2, sy + 19, 20, 11, OUT, cut=1)
        fill_rect(layer, sx + 3, sy + 20, 18, 9, ICE_HI if is_act else PORC)
        cw = font.measure(cost)
        font.draw(layer, sx + 3 + (18 - cw) // 2, sy + 20, cost, NAVY_INK)
        if is_act:
            draw_pixel_icon_grid(
                layer,
                sx + 9,
                sy - 2,
                ["..O..", ".OYO.", "OYHYO", ".OYO.", "..O.."],
                {"O": OUT, "Y": CYAN, "H": WHITE},
            )
    bboxes.append((168, 230, 312, 266))

    return layer, bboxes


def rects_overlap(a: tuple[int, int, int, int], b: tuple[int, int, int, int]) -> bool:
    return a[0] < b[2] and a[2] > b[0] and a[1] < b[3] and a[3] > b[1]


def verify_hud_layer(name: str, layer: Image.Image, bboxes: list[tuple[int, int, int, int]]) -> None:
    pure_black = 0
    for y in range(layer.height):
        for x in range(layer.width):
            r, g, b, a = layer.getpixel((x, y))
            if a > 0 and r == 0 and g == 0 and b == 0:
                pure_black += 1
    overlaps: list[str] = []
    for box in bboxes:
        for zone_name, zone_rect in SAFE_EXCLUSIONS:
            if rects_overlap(box, zone_rect):
                overlaps.append(f"{box} vs {zone_name}{zone_rect}")
    print(f"[{name}] size={layer.size} pure_black_px={pure_black} safe_zone_overlaps={len(overlaps)}")
    if overlaps:
        for ov in overlaps:
            print("  OVERLAP:", ov)
        raise AssertionError(f"{name} collides with protected zones: {overlaps}")
    if pure_black > 0:
        raise AssertionError(f"{name} contains {pure_black} pure #000000 pixels!")


def main() -> None:
    OUT_DIR.mkdir(parents=True, exist_ok=True)
    assets = load_assets()
    backdrop: Image.Image = assets["backdrop"]  # type: ignore[assignment]
    assert backdrop.size == (BASE_W, BASE_H), f"Unexpected backdrop size: {backdrop.size}"

    specs: list[tuple[str, str, Callable[[dict[str, object]], tuple[Image.Image, list[tuple[int, int, int, int]]]]]] = [
        ("Opsi A (Dimraeth Midnight Slate & Silver)", "hud_opsi_a_dimraeth.png", render_opsi_a),
        ("Opsi B (Lumina Astral Navy & Gold)", "hud_opsi_b_chronicle.png", render_opsi_b),
        ("Opsi C (Frost Porcelain & Cobalt)", "hud_opsi_c_cozy.png", render_opsi_c),
    ]
    for label, fname, fn in specs:
        hud_layer, bboxes = fn(assets)
        hud_with_shadow = add_drop_shadow(hud_layer)
        verify_hud_layer(label, hud_with_shadow, bboxes)
        composed = Image.alpha_composite(backdrop, hud_with_shadow)
        upscaled = composed.resize((BASE_W * SCALE, BASE_H * SCALE), Image.Resampling.NEAREST)
        out_path = OUT_DIR / fname
        upscaled.save(out_path)
        print(f"  saved -> {out_path} ({upscaled.size[0]}x{upscaled.size[1]})")


if __name__ == "__main__":
    main()

"""Extract pixel-exact 5-direction modular character parts from green-screen 8-dir reference.

Detects the native pixel grid (~4.27x upscale in 1024x571 reference), samples the exact
center of each native pixel cell, removes green spill and reference joint markers cleanly,
and slices each 42px-tall sprite into 6 modular 32x32 cells with exact joint pivots.
"""
import json
import numpy as np
from PIL import Image

REF_PATH = "/Users/herlambang/.gemini/antigravity/brain/56c469d2-bc4d-434e-9a8d-faa3dfd645f0/.user_uploaded/media_1795911551596_3d6b0f8e.jpg"
OUT_SHEET = "godot/assets/char_parts.png"
OUT_PREVIEW = "/Users/herlambang/.gemini/antigravity/brain/56c469d2-bc4d-434e-9a8d-faa3dfd645f0/scratch/exact_assembled_preview.png"

BOXES = [
    ("south",      70,  50, 205, 260),
    ("south_west", 320, 50, 450, 260),
    ("west",       580, 50, 685, 260),
    ("north_west", 320, 315, 450, 535),
    ("north",      820, 50, 955, 260),
]

OUTLINE = np.array([20, 16, 19, 255], dtype=np.uint8)
SKIN_BASE = np.array([217, 165, 118, 255], dtype=np.uint8)
PANTS_BASE = np.array([74, 66, 62, 255], dtype=np.uint8)


def _find_step_offset(grad: np.ndarray, length: int) -> tuple[float, float]:
    best_score = -1.0
    best_s, best_o = 4.27, 0.0
    for s in np.linspace(4.20, 4.35, 151):
        for o in np.linspace(0.0, s, 43, endpoint=False):
            idxs = np.round(o + np.arange(int((length - o) / s)) * s).astype(int)
            idxs = idxs[(idxs >= 0) & (idxs < len(grad))]
            score = float(grad[idxs].mean())
            if score > best_score:
                best_score, best_s, best_o = score, float(s), float(o)
    return best_s, best_o


def extract_native_sprite(arr: np.ndarray, box: tuple[int, int, int, int]) -> np.ndarray:
    x0, y0, x1, y1 = box
    crop = arr[y0:y1, x0:x1].astype(np.float32)
    ch, cw, _ = crop.shape
    gx = np.abs(np.diff(crop, axis=1)).mean(axis=(0, 2))
    gy = np.abs(np.diff(crop, axis=0)).mean(axis=(1, 2))
    sx, ox = _find_step_offset(gx, cw)
    sy, oy = _find_step_offset(gy, ch)

    nx, ny = int((cw - ox) / sx), int((ch - oy) / sy)
    out = np.zeros((ny, nx, 4), dtype=np.uint8)
    for iy in range(ny):
        yc = int(round(oy + (iy + 0.5) * sy))
        if yc >= ch:
            continue
        for ix in range(nx):
            xc = int(round(ox + (ix + 0.5) * sx))
            if xc >= cw:
                continue
            r, g, b = crop[yc, xc]
            if g > 95 and g > max(r, b) + 30:
                out[iy, ix] = [0, 0, 0, 0]
            else:
                ri, gi, bi = int(round(r)), int(round(g)), int(round(b))
                if gi > max(ri, bi):
                    gi = max(ri, bi)
                if max(ri, gi, bi) < 42:
                    out[iy, ix] = OUTLINE
                # Clean bright red wrist/elbow marker dots & blue knee marker dots from reference
                elif iy >= 18 and ri > gi + 42 and ri > bi + 42:
                    out[iy, ix] = SKIN_BASE
                elif iy >= 31 and bi > ri + 12 and bi > gi + 8:
                    out[iy, ix] = PANTS_BASE
                else:
                    out[iy, ix] = [ri, gi, bi, 255]

    img = Image.fromarray(out, "RGBA")
    img = img.crop(img.getbbox())
    return np.array(img)


def _place(cell: np.ndarray, cx: int, cy: int, rgba: np.ndarray) -> None:
    if 0 <= cx < 32 and 0 <= cy < 32 and rgba[3] > 0:
        cell[cy, cx] = rgba


def _cap_limb_top(cell: np.ndarray, top_rows: int = 3) -> None:
    """Only add 1px dark cap around top shoulder/hip pixels, avoiding long trailing outline whiskers."""
    h, w, _ = cell.shape
    ys, xs = np.where(cell[:, :, 3] > 0)
    if len(ys) == 0:
        return
    ymin = int(ys.min())
    orig = cell.copy()
    for y in range(max(1, ymin), min(h - 1, ymin + top_rows)):
        for x in range(1, w - 1):
            if orig[y, x, 3] > 0 and max(orig[y, x, :3]) >= 45:
                for dy, dx in ((-1, 0), (0, -1), (0, 1)):
                    ny, nx = y + dy, x + dx
                    if orig[ny, nx, 3] == 0:
                        cell[ny, nx] = OUTLINE


def split_direction(spr: np.ndarray, dir_name: str) -> tuple[dict[int, np.ndarray], dict[str, int]]:
    """Split native (W x 42) sprite into 6 32x32 cells with exact joint pivots."""
    sh, sw, _ = spr.shape
    cx_spr = sw // 2

    if dir_name == "south":
        arm_b_x_max, arm_f_x_min = 6, 17
        leg_b_x_max, leg_f_x_min = 11, 12
        ax_b, ax_f = 5 - cx_spr, 18 - cx_spr
        lx_b, lx_f = 8 - cx_spr, 15 - cx_spr
    elif dir_name == "south_west":
        arm_b_x_max, arm_f_x_min = 5, 15
        leg_b_x_max, leg_f_x_min = 10, 11
        ax_b, ax_f = 4 - cx_spr, 16 - cx_spr
        lx_b, lx_f = 7 - cx_spr, 14 - cx_spr
    elif dir_name == "west":
        arm_b_x_max, arm_f_x_min = -1, 99
        leg_b_x_max, leg_f_x_min = -1, 99
        ax_b, ax_f = 0, 0
        lx_b, lx_f = 0, 0
    elif dir_name == "north_west":
        arm_b_x_max, arm_f_x_min = 6, 16
        leg_b_x_max, leg_f_x_min = 10, 11
        ax_b, ax_f = 4 - cx_spr, 17 - cx_spr
        lx_b, lx_f = 7 - cx_spr, 14 - cx_spr
    else:  # north
        arm_b_x_max, arm_f_x_min = 6, 16
        leg_b_x_max, leg_f_x_min = 11, 12
        ax_b, ax_f = 5 - cx_spr, 17 - cx_spr
        lx_b, lx_f = 7 - cx_spr, 15 - cx_spr

    cells = {r: np.zeros((32, 32, 4), dtype=np.uint8) for r in range(6)}

    # 1. Head: native y=0..16 -> cell_y = 16 + (y - 7)
    for y in range(0, 17):
        for x in range(sw):
            # Remove 1px stray neck dot sticking out bottom-right of NW head
            if dir_name == "north_west" and y == 16 and x >= 15:
                continue
            _place(cells[0], 16 + (x - cx_spr), 16 + (y - 7), spr[y, x])

    # 2. Torso & Arms: native y=17..30
    if dir_name == "west":
        # Clean continuous side torso underneath the arm
        for y in range(17, 32):
            for x in range(sw):
                if spr[y, x, 3] == 0:
                    continue
                if 6 <= x <= 11 and 19 <= y <= 30:
                    _place(cells[2], 16 + (x - cx_spr), 16 + (y - 23), spr[y, x])
                    fill = np.array([186, 178, 162, 255], dtype=np.uint8)
                    if y >= 27:
                        fill = np.array([76, 56, 46, 255], dtype=np.uint8)
                    elif y <= 19:
                        fill = np.array([218, 212, 198, 255], dtype=np.uint8)
                    _place(cells[1], 16 + (x - cx_spr), 16 + (y - 24), fill)
                else:
                    _place(cells[1], 16 + (x - cx_spr), 16 + (y - 24), spr[y, x])
        # Copy ArmFront -> darker ArmBack
        for cy in range(32):
            for cx in range(32):
                p = cells[2][cy, cx]
                if p[3] > 0:
                    if max(p[:3]) < 45:
                        cells[3][cy, cx] = OUTLINE
                    else:
                        cells[3][cy, cx] = [int(p[0]*0.72), int(p[1]*0.68), int(p[2]*0.68), 255]
        _cap_limb_top(cells[2], 3)
        _cap_limb_top(cells[3], 3)
    else:
        for y in range(17, 31):
            for x in range(sw):
                if spr[y, x, 3] == 0:
                    continue
                if y >= 18 and x <= arm_b_x_max:
                    _place(cells[3], 16 + (x - (cx_spr + ax_b)), 16 + (y - 23), spr[y, x])
                    if x == arm_b_x_max and y < 29:
                        _place(cells[1], 16 + (x - cx_spr), 16 + (y - 24), spr[y, x])
                elif y >= 18 and x >= arm_f_x_min:
                    _place(cells[2], 16 + (x - (cx_spr + ax_f)), 16 + (y - 23), spr[y, x])
                    if x == arm_f_x_min and y < 29:
                        _place(cells[1], 16 + (x - cx_spr), 16 + (y - 24), spr[y, x])
                else:
                    if y == 17 and (x <= arm_b_x_max or x >= arm_f_x_min):
                        continue
                    # Remove 1px stray shoulder corner on NW torso
                    if dir_name == "north_west" and y <= 18 and x >= 15:
                        continue
                    _place(cells[1], 16 + (x - cx_spr), 16 + (y - 24), spr[y, x])
        _cap_limb_top(cells[2], 3)
        _cap_limb_top(cells[3], 3)

    # 3. Legs: native y=31..41 -> cell_y = 16 + (y - 35)
    if dir_name == "west":
        for y in range(32, sh):
            for x in range(sw):
                if spr[y, x, 3] == 0:
                    continue
                _place(cells[4], 16 + (x - cx_spr), 16 + (y - 35), spr[y, x])
                p = spr[y, x]
                if max(p[:3]) < 45:
                    _place(cells[5], 16 + (x - cx_spr), 16 + (y - 35), OUTLINE)
                else:
                    _place(cells[5], 16 + (x - cx_spr), 16 + (y - 35),
                           np.array([int(p[0]*0.78), int(p[1]*0.78), int(p[2]*0.78), 255], dtype=np.uint8))
    else:
        for y in range(31, sh):
            for x in range(sw):
                if spr[y, x, 3] == 0:
                    continue
                if y == 31 and (x <= arm_b_x_max or x >= arm_f_x_min):
                    continue
                if x <= leg_b_x_max:
                    _place(cells[5], 16 + (x - (cx_spr + lx_b)), 16 + (y - 35), spr[y, x])
                elif x >= leg_f_x_min:
                    _place(cells[4], 16 + (x - (cx_spr + lx_f)), 16 + (y - 35), spr[y, x])

    pivots = {"ax_b": ax_b, "ax_f": ax_f, "lx_b": lx_b, "lx_f": lx_f}
    return cells, pivots


def main() -> None:
    im = Image.open(REF_PATH).convert("RGB")
    arr = np.array(im)

    sheet = Image.new("RGBA", (160, 192), (0, 0, 0, 0))
    preview = Image.new("RGBA", (5 * 40, 56), (45, 45, 52, 255))
    all_pivots: dict[str, dict[str, int]] = {}

    for col, (name, x0, y0, x1, y1) in enumerate(BOXES):
        spr = extract_native_sprite(arr, (x0, y0, x1, y1))
        cells, pivots = split_direction(spr, name)
        all_pivots[name] = pivots
        for row, cell_arr in cells.items():
            sheet.paste(Image.fromarray(cell_arr, "RGBA"), (col * 32, row * 32))

        rig_x, rig_y = col * 40 + 20, 50
        tx, ty = rig_x, rig_y - 17
        def paste_part(r: int, lx: int, ly: int, ox: int, oy: int) -> None:
            part = Image.fromarray(cells[r], "RGBA")
            preview.alpha_composite(part, (tx + lx - 16 + ox, ty + ly - 16 + oy))

        paste_part(3, pivots["ax_b"], -5, 0, 4)
        paste_part(5, pivots["lx_b"], 6, 0, 5)
        paste_part(4, pivots["lx_f"], 6, 0, 5)
        paste_part(1, 0, 0, 0, 0)
        paste_part(0, 0, -9, 0, -8)
        paste_part(2, pivots["ax_f"], -5, 0, 4)

    sheet.save(OUT_SHEET)
    preview.resize((preview.width * 5, preview.height * 5), Image.NEAREST).save(OUT_PREVIEW)
    print("Pivots:", json.dumps(all_pivots))
    print(f"Saved {OUT_SHEET} and {OUT_PREVIEW}")


if __name__ == "__main__":
    main()

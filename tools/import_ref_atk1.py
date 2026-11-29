#!/usr/bin/env python3
"""
Exact native-grid pixel-art extractor for user's 6-frame combat reference
(media_1795877153824_4f671ff8.jpg).
Detects the exact 4.25px native pixel grid phase and center-samples every pixel
so 1px outlines, skin tone, hair, and smear stay 100% razor-sharp with ZERO blur.
"""
import os
from collections import deque
from PIL import Image, ImageDraw
import numpy as np

ROOT = "/Users/herlambang/Documents/legend-lumina"
BRAIN = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0"
REF_IMG = f"{BRAIN}/.user_uploaded/media_1795877153824_4f671ff8.jpg"
OUT_LAYERS = f"{BRAIN}/scratch/v2_layers"
os.makedirs(OUT_LAYERS, exist_ok=True)

CW, CH = 64, 56
GRID_STEP = 4.25

# Exact Lumina Hero Palette + pure white for smear/blade
PALETTE = np.array([
    [6, 1, 5],        # 0: outline
    [236, 206, 172],  # 1: skin light / cream
    [233, 185, 110],  # 2: skin mid (bright peach!)
    [166, 171, 64],   # 3: hair light
    [120, 139, 79],   # 4: hair dark
    [163, 41, 28],    # 5: tunic red
    [84, 25, 32],     # 6: tunic/scarf dark red
    [183, 115, 79],   # 7: leather light
    [112, 59, 46],    # 8: leather/boot dark
    [67, 85, 109],    # 9: pants/hair shadow blue-gray
    [48, 52, 88],     # 10: pants dark
    [228, 206, 170],  # 11: apron/cream
    [255, 255, 255],  # 12: pure white (smear & sword blade)
], dtype=np.float32)


def find_best_phase(sub_rgb: np.ndarray, step: float = GRID_STEP):
    """Find optimal (phase_x, phase_y) where pixel-grid edges peak, then sample cell centers (+step/2)."""
    f = sub_rgb.astype(np.float32)
    gx = np.abs(np.diff(f, axis=1)).mean(axis=(0, 2))
    gy = np.abs(np.diff(f, axis=0)).mean(axis=(1, 2))

    def best_ph(g):
        best_e, best_p = -1.0, 0.0
        for ph in np.linspace(0.0, step, 34, endpoint=False):
            idx = np.round(np.arange(ph, len(g), step)).astype(int)
            idx = idx[idx < len(g)]
            e = float(g[idx].mean())
            if e > best_e:
                best_e, best_p = e, ph
        return best_p

    edge_x = best_ph(gx)
    edge_y = best_ph(gy)
    # Center of each pixel block is half a step after the edge
    return (edge_x + step * 0.5) % step, (edge_y + step * 0.5) % step


def center_sample_grid(rgb: np.ndarray, ph_x: float, ph_y: float, step: float = GRID_STEP) -> np.ndarray:
    """Sample exact center pixel of each native pixel cell (zero blurring!)."""
    h, w, _ = rgb.shape
    xs = np.round(np.arange(ph_x, w, step)).astype(int)
    ys = np.round(np.arange(ph_y, h, step)).astype(int)
    xs = xs[xs < w]
    ys = ys[ys < h]
    return rgb[np.ix_(ys, xs)]


def remove_ground_shadow_rgb(rgb: np.ndarray) -> np.ndarray:
    """Replace flat gray-brown oval ground shadow at bottom with pure white before flood-fill."""
    out = rgb.copy()
    h, w, _ = out.shape
    r = out[:, :, 0].astype(np.int16)
    g = out[:, :, 1].astype(np.int16)
    b = out[:, :, 2].astype(np.int16)
    sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
    is_shadow = (r >= 68) & (r <= 155) & (g >= 62) & (g <= 145) & (b >= 58) & (b <= 140) & (sat <= 28)
    is_shadow[:int(h * 0.72), :] = False
    out[is_shadow] = [255, 255, 255]
    return out


def flood_remove_white_bg(rgb: np.ndarray, thresh: int = 230) -> np.ndarray:
    """Flood-fill exterior white background to transparent; keeps interior white smear/blade."""
    h, w, _ = rgb.shape
    is_white = (rgb[:, :, 0] >= thresh) & (rgb[:, :, 1] >= thresh) & (rgb[:, :, 2] >= thresh)
    bg = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_white[0, x]:
            bg[0, x] = True; q.append((0, x))
        if is_white[h - 1, x]:
            bg[h - 1, x] = True; q.append((h - 1, x))
    for y in range(h):
        if is_white[y, 0]:
            bg[y, 0] = True; q.append((y, 0))
        if is_white[y, w - 1]:
            bg[y, w - 1] = True; q.append((y, w - 1))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg[ny, nx] and is_white[ny, nx]:
                bg[ny, nx] = True
                q.append((ny, nx))
    alpha = np.where(bg, 0, 255).astype(np.uint8)
    return np.dstack([rgb, alpha])


def quantize_to_lumina(rgba: np.ndarray) -> np.ndarray:
    """Snap opaque pixels to nearest Lumina palette color (removes JPEG artifacts)."""
    out = rgba.copy()
    mask = out[:, :, 3] > 0
    if not mask.any():
        return out
    pts = out[mask, :3].astype(np.float32)
    dists = np.sum((pts[:, None, :] - PALETTE[None, :, :]) ** 2, axis=2)
    idx = np.argmin(dists, axis=1)
    out[mask, :3] = PALETTE[idx].astype(np.uint8)
    out[mask, 3] = 255
    return out


def remove_small_islands(rgba: np.ndarray, min_size: int = 4) -> np.ndarray:
    out = rgba.copy()
    h, w, _ = out.shape
    vis = np.zeros((h, w), dtype=bool)
    alpha = out[:, :, 3] > 0
    for y in range(h):
        for x in range(w):
            if alpha[y, x] and not vis[y, x]:
                comp = []
                q = deque([(y, x)])
                vis[y, x] = True
                while q:
                    cy, cx = q.popleft()
                    comp.append((cy, cx))
                    for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                        if 0 <= ny < h and 0 <= nx < w and alpha[ny, nx] and not vis[ny, nx]:
                            vis[ny, nx] = True
                            q.append((ny, nx))
                if len(comp) < min_size:
                    for cy, cx in comp:
                        out[cy, cx] = [0, 0, 0, 0]
    return out


def main():
    ref = Image.open(REF_IMG).convert("RGB")
    arr = np.array(ref)
    h, w, _ = arr.shape

    non_white = (arr[:, :, 0] < 240) | (arr[:, :, 1] < 240) | (arr[:, :, 2] < 240)
    col_has = non_white.any(axis=0)
    segs = []
    in_seg = False
    for x in range(w):
        if col_has[x] and not in_seg:
            x0 = x; in_seg = True
        elif not col_has[x] and in_seg:
            if x - x0 > 20:
                segs.append((x0, x))
            in_seg = False
    if in_seg:
        segs.append((x0, w))

    assert len(segs) == 6, f"Expected 6 figures, found {len(segs)}"

    atk_frames = []
    for i, (x0, x1) in enumerate(segs):
        pad = 8
        cx0, cx1 = max(0, x0 - pad), min(w, x1 + pad)
        sub = arr[:, cx0:cx1]
        ys = np.where((sub[:, :, 0] < 240) | (sub[:, :, 1] < 240) | (sub[:, :, 2] < 240))[0]
        cy0, cy1 = max(0, int(ys.min()) - pad), min(h, int(ys.max()) + pad)
        crop_rgb = arr[cy0:cy1, cx0:cx1]

        # 1. Detect exact native pixel grid phase & center-sample (ZERO blur!)
        ph_x, ph_y = find_best_phase(crop_rgb, GRID_STEP)
        native_rgb = center_sample_grid(crop_rgb, ph_x, ph_y, GRID_STEP)

        # 2. Remove ground shadow & flood-fill exterior white at native resolution
        native_rgb = remove_ground_shadow_rgb(native_rgb)
        native_rgba = flood_remove_white_bg(native_rgb, thresh=228)

        # 3. Snap cleanly to Lumina palette & remove stray 1-3px specks
        q_arr = quantize_to_lumina(native_rgba)
        q_arr = remove_small_islands(q_arr, min_size=4)
        q_im = Image.fromarray(q_arr, "RGBA")

        # 4. Align by hair center X -> 32 and ground line (global y=338) -> 49
        r, g, b, a = q_arr[:, :, 0], q_arr[:, :, 1], q_arr[:, :, 2], q_arr[:, :, 3]
        hair = (a > 0) & (((r == 166) & (g == 171)) | ((r == 120) & (g == 139)))
        hy, hx = np.where(hair)
        hair_cx = float(hx.mean()) if len(hx) else (q_im.width / 2.0)
        foot_y_native = (338 - cy0 - ph_y) / GRID_STEP

        dx = int(round(32 - hair_cx))
        dy = int(round(49 - foot_y_native))

        cell = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
        cell.paste(q_im, (dx, dy), q_im)

        # Clean enclosed background white between legs on non-smear frames (F0, F4, F5)
        if i in (0, 4, 5):
            carr = np.array(cell)
            is_w = (carr[:, :, 0] == 255) & (carr[:, :, 1] == 255) & (carr[:, :, 2] == 255) & (carr[:, :, 3] > 0)
            is_w[:36, :] = False
            is_w[:, :24] = False
            is_w[:, 38:] = False
            carr[is_w] = [0, 0, 0, 0]
            cell = Image.fromarray(carr, "RGBA")

        atk_frames.append(cell)

    # Assemble 7x6 layer sheets for Aseprite
    mc2 = Image.open(f"{ROOT}/godot/assets/art/hero/hero_mc2.png").convert("RGBA")
    sheet_w, sheet_h = 6 * CW, 7 * CH
    out_char = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))
    out_wpn = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))
    out_smear = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))

    for r in range(6):
        cols = 2 if r < 3 else 4
        for c in range(cols):
            cell = mc2.crop((c * CW, r * CH, (c + 1) * CW, (r + 1) * CH))
            out_char.paste(cell, (c * CW, r * CH))

    for c in range(6):
        out_char.paste(atk_frames[c], (c * CW, 6 * CH))

    out_char.save(f"{OUT_LAYERS}/char.png")
    out_wpn.save(f"{OUT_LAYERS}/weapon.png")
    out_smear.save(f"{OUT_LAYERS}/smear.png")
    out_char.save(f"{ROOT}/godot/assets/art/hero/hero_mc2_v2.png")

    # Build Self-Review 4x Inspection Board + GIF
    scale = 4
    pad = 8
    labels = ["F0:Windup", "F1:BigSlash", "F2:MidSlash", "F3:Trail", "F4:Follow", "F5:Recov"]
    board = Image.new("RGBA", (6 * (CW * scale + pad) + pad, CH * scale + 36), (34, 36, 44, 255))
    bdraw = ImageDraw.Draw(board)
    gif_frames = []

    for i in range(6):
        up = atk_frames[i].resize((CW * scale, CH * scale), Image.NEAREST)
        bx = pad + i * (CW * scale + pad)
        by = 28
        bdraw.rectangle([bx, by, bx + CW * scale - 1, by + CH * scale - 1], fill=(52, 56, 68, 255), outline=(90, 95, 110, 255))
        board.paste(up, (bx, by), up)
        bdraw.text((bx + 6, 8), labels[i], fill=(240, 240, 240, 255))

        gf = Image.new("RGBA", (CW * scale, CH * scale), (42, 46, 58, 255))
        gf.paste(up, (0, 0), up)
        gif_frames.append(gf.convert("P", palette=Image.ADAPTIVE))

    board.save(f"{BRAIN}/self_review_ref_atk1.png")
    gif_frames.append(gif_frames[-1])
    gif_frames[0].save(
        f"{BRAIN}/self_review_ref_atk1.gif",
        save_all=True,
        append_images=gif_frames[1:],
        duration=[90, 65, 65, 70, 80, 110, 300],
        loop=0,
    )
    print("Done! Built razor-sharp 4.25px grid-sampled 6-frame atk1_down.")


if __name__ == "__main__":
    main()

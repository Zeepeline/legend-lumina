#!/usr/bin/env python3
"""
Build 6-frame atk1_down choreography using 100% authentic pixel art assets
from user's Aseprite layers (Character.png, Weapon.png) and hero_mc2.png.
NO body parts are redrawn or replaced — only repositioned/rotated cleanly.
"""
import math
import os
from PIL import Image, ImageDraw
import numpy as np

ROOT = "/Users/herlambang/Documents/legend-lumina"
BRAIN = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0"
FROM_ASE = f"{BRAIN}/scratch/from_ase"
OUT_LAYERS = f"{BRAIN}/scratch/v2_layers"
os.makedirs(OUT_LAYERS, exist_ok=True)

CW, CH = 64, 56


def get_cell(sheet: Image.Image, col: int, row: int = 0) -> Image.Image:
    return sheet.crop((col * CW, row * CH, (col + 1) * CW, (row + 1) * CH)).copy()


def shift_img(img: Image.Image, dx: int, dy: int) -> Image.Image:
    out = Image.new("RGBA", img.size, (0, 0, 0, 0))
    out.paste(img, (dx, dy))
    return out


def widen_authentic_legs(char_img: Image.Image, spread: int = 1) -> Image.Image:
    """
    Shift authentic left/right legs outward by `spread` px (y >= 46)
    without altering ANY boot or thigh pixel inside each leg.
    """
    if spread == 0:
        return char_img.copy()
    arr = np.array(char_img)
    out = np.zeros_like(arr)
    # Upper body + tunic (y < 46) stays 100% intact
    out[:46, :] = arr[:46, :]
    # Left leg (x < 32, y >= 46) shifted left by spread
    left_leg = arr[46:, :32]
    if spread > 0:
        out[46:, :32 - spread] = left_leg[:, spread:]
    # Right leg (x >= 32, y >= 46) shifted right by spread
    right_leg = arr[46:, 32:]
    if spread > 0:
        out[46:, 32 + spread:] = right_leg[:, :-spread]
    return Image.fromarray(out, "RGBA")


def extract_master_sword(wpn_sheet: Image.Image):
    """
    Extract user's authentic master sword from Weapon.png frame 18.
    Returns (sword_crop, pivot_x, pivot_y) in crop coordinates.
    """
    f18 = get_cell(wpn_sheet, 18, 0)
    arr = np.array(f18)
    ys, xs = np.where(arr[:, :, 3] > 0)
    x0, x1 = int(xs.min()), int(xs.max()) + 1
    y0, y1 = int(ys.min()), int(ys.max()) + 1
    crop = f18.crop((x0, y0, x1, y1))

    # Handle center in full cell is (25.3, 39.7) -> in crop coords:
    px = 25.3 - x0
    py = 39.7 - y0
    return crop, px, py


def place_rotated_sword(
    sword_crop: Image.Image,
    pivot_x: float,
    pivot_y: float,
    angle_deg: float,
    target_x: int,
    target_y: int,
) -> Image.Image:
    """
    Rotate the authentic master sword around its handle pivot using NEAREST
    and place the handle pivot at (target_x, target_y) on a 64x56 canvas.
    """
    # Place sword into a padded square centered on the pivot so rotation is exact
    pad = 40
    sq = Image.new("RGBA", (pad * 2, pad * 2), (0, 0, 0, 0))
    paste_x = int(round(pad - pivot_x))
    paste_y = int(round(pad - pivot_y))
    sq.paste(sword_crop, (paste_x, paste_y), sword_crop)

    rot = sq.rotate(angle_deg, resample=Image.NEAREST, expand=False)

    canvas = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    canvas.paste(rot, (target_x - pad, target_y - pad), rot)
    return canvas


def draw_angular_smear(frame_idx: int) -> Image.Image:
    """
    Draw crisp pixel-art Slynyrd-style angular slash smear ONLY on F2 (strike) and F3 (follow-through).
    """
    img = Image.new("RGBA", (CW, CH), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    if frame_idx == 2:
        # Bold crescent sweep starting cleanly outside right shoulder -> bottom -> sword tip
        outer = [
            (41, 23), (47, 29), (48, 37), (44, 45),
            (35, 51), (24, 54), (11, 54),
            (18, 51), (29, 47), (38, 41), (42, 34),
            (41, 27)
        ]
        mid = [
            (42, 25), (46, 31), (46, 37), (42, 44),
            (33, 49), (22, 52), (14, 53),
            (22, 49), (32, 44), (39, 38), (43, 32)
        ]
        core = [
            (43, 27), (45, 33), (44, 38), (39, 44),
            (31, 48), (22, 51), (26, 48), (35, 43),
            (41, 36), (42, 31)
        ]
        draw.polygon(outer, fill=(65, 165, 225, 210))
        draw.polygon(mid, fill=(145, 230, 255, 235))
        draw.polygon(core, fill=(248, 252, 255, 255))
    elif frame_idx == 3:
        # Fading trailing arc cleanly outside bottom-left, following sword sweep
        outer = [
            (28, 53), (18, 54), (9, 52), (5, 47),
            (11, 49), (19, 51), (26, 51)
        ]
        mid = [
            (23, 52), (15, 52), (9, 50), (14, 50), (21, 51)
        ]
        draw.polygon(outer, fill=(65, 165, 225, 145))
        draw.polygon(mid, fill=(170, 238, 255, 185))

    return img


def main():
    char_ase = Image.open(f"{FROM_ASE}/Character.png").convert("RGBA")
    wpn_ase = Image.open(f"{FROM_ASE}/Weapon.png").convert("RGBA")
    mc2 = Image.open(f"{ROOT}/godot/assets/art/hero/hero_mc2.png").convert("RGBA")

    # Authentic character frames from user's Aseprite
    f18_char = get_cell(char_ase, 18, 0)
    f19_char = get_cell(char_ase, 19, 0)
    f21_char = get_cell(char_ase, 21, 0)

    # Authentic master sword from Weapon.png f18
    sword_crop, px, py = extract_master_sword(wpn_ase)
    # Also exact f19 weapon for F2 strike (100% user's exact pixel-clean strike blade!)
    f18_wpn = get_cell(wpn_ase, 18, 0)
    f19_wpn = get_cell(wpn_ase, 19, 0)

    # Build 6 frames of atk1_down
    # Choreography (Slynyrd 6-frame rhythm):
    # F0: Anticipation       - coiled upright (f18), sword up-right (exact f18)
    # F1: Deep Anticipation  - coiled 1px higher (f18 dy=-1), sword cocked +25 deg
    # F2: Strike + Smear     - lunged down (f19 + 1px wider authentic legs), sword down-left (exact f19) + bold smear
    # F3: Follow-Through     - deep lunge (f19 + 1px wider authentic legs), sword swept -15 deg further + fading smear
    # F4: Rebound            - rising back (f21), sword rebounding +15 deg up
    # F5: Recovery           - neutral ready (f21), sword low-ready
    atk_chars = [
        f18_char.copy(),                                         # F0
        shift_img(f18_char, 0, -1),                              # F1
        widen_authentic_legs(f19_char, spread=1),                # F2
        widen_authentic_legs(f19_char, spread=1),                # F3
        f21_char.copy(),                                         # F4
        f21_char.copy(),                                         # F5
    ]

    atk_wpns = [
        place_rotated_sword(sword_crop, px, py, -12, 25, 39),    # F0: windup start (clear of face)
        shift_img(f18_wpn, 0, -1),                               # F1: deep anticipation (exact user f18 sword, 1px up)
        f19_wpn.copy(),                                          # F2: exact user f19 strike sword
        place_rotated_sword(sword_crop, px, py, 165, 21, 42),    # F3: follow-through swept left
        place_rotated_sword(sword_crop, px, py, 185, 22, 40),    # F4: rebound
        place_rotated_sword(sword_crop, px, py, 200, 23, 38),    # F5: recovery (no bottom clipping)
    ]

    atk_smears = [draw_angular_smear(i) for i in range(6)]

    # Build full 7-row x 6-col sheets (384x392) for Aseprite lua script
    sheet_w, sheet_h = 6 * CW, 7 * CH
    out_char = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))
    out_wpn = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))
    out_smear = Image.new("RGBA", (sheet_w, sheet_h), (0, 0, 0, 0))

    # Copy rows 0..5 from hero_mc2.png (4 cols each)
    for r in range(6):
        cols = 2 if r < 3 else 4
        for c in range(cols):
            cell = get_cell(mc2, c, r)
            out_char.paste(cell, (c * CW, r * CH))

    # Paste row 6 (atk1_down, 6 frames)
    for c in range(6):
        out_char.paste(atk_chars[c], (c * CW, 6 * CH))
        out_wpn.paste(atk_wpns[c], (c * CW, 6 * CH))
        out_smear.paste(atk_smears[c], (c * CW, 6 * CH))

    out_char.save(f"{OUT_LAYERS}/char.png")
    out_wpn.save(f"{OUT_LAYERS}/weapon.png")
    out_smear.save(f"{OUT_LAYERS}/smear.png")

    # Also build composite hero_mc2_v2.png (4-col or 6-col? Wait: keep 6-col for v2 or match lua)
    comp = Image.alpha_composite(out_char, out_wpn)
    comp = Image.alpha_composite(comp, out_smear)
    comp.save(f"{ROOT}/godot/assets/art/hero/hero_mc2_v2.png")

    # Build Self-Review 4x Inspection Board + Animated GIF
    scale = 4
    pad = 8
    labels = ["F0:Antic", "F1:Deep", "F2:Strike", "F3:Follow", "F4:Reb", "F5:Recov"]
    board = Image.new("RGBA", (6 * (CW * scale + pad) + pad, CH * scale + 36), (34, 36, 44, 255))
    bdraw = ImageDraw.Draw(board)

    gif_frames = []
    for i in range(6):
        frame = Image.alpha_composite(atk_chars[i], atk_wpns[i])
        frame = Image.alpha_composite(frame, atk_smears[i])
        up = frame.resize((CW * scale, CH * scale), Image.NEAREST)

        # Draw on board with subtle dark-checker/solid box
        bx = pad + i * (CW * scale + pad)
        by = 28
        bdraw.rectangle([bx, by, bx + CW * scale - 1, by + CH * scale - 1], fill=(52, 56, 68, 255), outline=(90, 95, 110, 255))
        board.paste(up, (bx, by), up)
        bdraw.text((bx + 6, 8), labels[i], fill=(240, 240, 240, 255))

        # GIF frame
        gf = Image.new("RGBA", (CW * scale, CH * scale), (42, 46, 58, 255))
        gf.paste(up, (0, 0), up)
        gif_frames.append(gf.convert("P", palette=Image.ADAPTIVE))

    board.save(f"{BRAIN}/self_review_atk1_v2.png")
    # Durations matching Slynyrd lua: 70, 60, 50, 70, 60, 80 (plus pause at end)
    gif_frames.append(gif_frames[-1])
    gif_frames[0].save(
        f"{BRAIN}/self_review_atk1_v2.gif",
        save_all=True,
        append_images=gif_frames[1:],
        duration=[90, 80, 70, 90, 80, 120, 300],
        loop=0,
    )
    print("Done! Saved v2_layers, hero_mc2_v2.png, self_review_atk1_v2.png & .gif")


if __name__ == "__main__":
    main()

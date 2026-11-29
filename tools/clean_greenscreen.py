"""Clean green-screen background without altering interior sprite pixels.

Usage:
    python3 tools/clean_greenscreen.py <input_image> <output_png>
"""
from collections import deque
import sys
import numpy as np
from PIL import Image


def _dilate(mask: np.ndarray, steps: int = 1) -> np.ndarray:
    m = mask
    for _ in range(steps):
        p = np.pad(m, 1, mode="constant", constant_values=False)
        m = (
            m
            | p[:-2, 1:-1]
            | p[2:, 1:-1]
            | p[1:-1, :-2]
            | p[1:-1, 2:]
            | p[:-2, :-2]
            | p[:-2, 2:]
            | p[2:, :-2]
            | p[2:, 2:]
        )
    return m


def clean_greenscreen(input_path: str, output_path: str) -> None:
    im = Image.open(input_path).convert("RGBA")
    arr = np.array(im, dtype=np.int32)
    h, w, _ = arr.shape
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    g_excess = g - np.maximum(r, b)

    # 1. Flood-fill from image borders across all green-dominant pixels (even dark green fringe)
    is_green_bg = (g_excess > 12) & (g > 28)
    bg_mask = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()

    for x in range(w):
        if is_green_bg[0, x]:
            bg_mask[0, x] = True
            q.append((0, x))
        if is_green_bg[h - 1, x] and not bg_mask[h - 1, x]:
            bg_mask[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_green_bg[y, 0] and not bg_mask[y, 0]:
            bg_mask[y, 0] = True
            q.append((y, 0))
        if is_green_bg[y, w - 1] and not bg_mask[y, w - 1]:
            bg_mask[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not bg_mask[ny, nx] and is_green_bg[ny, nx]:
                bg_mask[ny, nx] = True
                q.append((ny, nx))

    # 2. Catch enclosed bright-green pockets (e.g. between legs/arms)
    bg_mask |= (g_excess > 60) & (g > 120) & (~bg_mask)

    # 3. Peel 2px outer dark-green JPEG fringe touching bg_mask (never touches interior)
    near_bg_2 = _dilate(bg_mask, 2) & (~bg_mask)
    dark_fringe = near_bg_2 & (g_excess > 6) & (np.maximum(r, b) < 70)
    bg_mask |= dark_fringe

    # Apply transparency ONLY to background mask
    out = arr.copy()
    out[bg_mask] = [0, 0, 0, 0]

    # 4. Boundary-only despill within 3px of transparency so zero green halo remains
    near_bg_3 = _dilate(bg_mask, 3) & (~bg_mask)
    or_, og, ob = out[:, :, 0], out[:, :, 1], out[:, :, 2]
    max_rb = np.maximum(or_, ob)
    spill = near_bg_3 & (og > max_rb)

    # Neutral/outline edge -> clamp g to max(r, b); warm skin edge (r > b + 8) -> keep warm ratio
    warm = spill & (or_ > ob + 8)
    neutral = spill & (~warm)
    out[neutral, 1] = max_rb[neutral]
    out[warm, 1] = np.minimum(og[warm], (0.76 * or_[warm] + 0.24 * ob[warm]).astype(np.int32))

    Image.fromarray(out.astype(np.uint8), "RGBA").save(output_path)
    print(f"Saved clean transparent PNG -> {output_path} ({w}x{h})")


if __name__ == "__main__":
    if len(sys.argv) < 3:
        print("Usage: python3 tools/clean_greenscreen.py <input> <output>")
        sys.exit(1)
    clean_greenscreen(sys.argv[1], sys.argv[2])

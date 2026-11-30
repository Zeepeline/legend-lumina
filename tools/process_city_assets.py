#!/usr/bin/env python3
"""Cleanly remove white background, crop, resize to game pixel-art scale, and apply crisp dark outline."""
from collections import deque
from pathlib import Path
import sys
import numpy as np
from PIL import Image


def remove_white_bg(im: Image.Image, thresh: int = 236) -> Image.Image:
    rgba = im.convert("RGBA")
    arr = np.array(rgba)
    h, w, _ = arr.shape
    r, g, b = arr[..., 0].astype(int), arr[..., 1].astype(int), arr[..., 2].astype(int)
    is_bg_cand = (r >= thresh) & (g >= thresh) & (b >= thresh) & (np.abs(r - g) < 18) & (np.abs(r - b) < 18)

    visited = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        if is_bg_cand[0, x]:
            visited[0, x] = True
            q.append((0, x))
        if is_bg_cand[h - 1, x]:
            visited[h - 1, x] = True
            q.append((h - 1, x))
    for y in range(h):
        if is_bg_cand[y, 0] and not visited[y, 0]:
            visited[y, 0] = True
            q.append((y, 0))
        if is_bg_cand[y, w - 1] and not visited[y, w - 1]:
            visited[y, w - 1] = True
            q.append((y, w - 1))

    while q:
        cy, cx = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = cy + dy, cx + dx
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_bg_cand[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))

    arr[visited, 3] = 0

    # 2-pass anti-halo cleanup: strip pale greyish-white fringe pixels directly touching transparent bg
    for _ in range(2):
        alpha = arr[..., 3] == 0
        pad = np.pad(alpha, 1, mode="constant", constant_values=True)
        adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
        fringe = (~alpha) & adj & (r >= 195) & (g >= 195) & (b >= 195) & (np.maximum(np.abs(r - g), np.abs(r - b)) < 26)
        arr[fringe, 3] = 0

    return Image.fromarray(arr)


def process_one(src_path: Path, dst_path: Path, max_w: int, max_h: int) -> None:
    im = Image.open(src_path)
    cut = remove_white_bg(im)
    bbox = cut.getbbox()
    if bbox:
        cut = cut.crop(bbox)
    cw, ch = cut.size
    scale = min((max_w - 2) / cw, (max_h - 2) / ch)
    nw = max(1, int(round(cw * scale)))
    nh = max(1, int(round(ch * scale)))
    resized = cut.resize((nw, nh), Image.LANCZOS)

    arr = np.array(resized)
    # Crisp pixel-art alpha cutoff
    mask = arr[..., 3] >= 128
    arr[~mask] = (0, 0, 0, 0)
    arr[mask, 3] = 255

    # Place centered horizontally, bottom-aligned with 1px padding for outline
    canvas = np.zeros((nh + 2, nw + 2, 4), dtype=np.uint8)
    canvas[1:1 + nh, 1:1 + nw] = arr

    # Add crisp 1px dark outline (#1c141c) around silhouette
    opaque = canvas[..., 3] > 0
    pad = np.pad(opaque, 1, mode="constant", constant_values=False)
    adj = pad[:-2, 1:-1] | pad[2:, 1:-1] | pad[1:-1, :-2] | pad[1:-1, 2:]
    outline_px = (~opaque) & adj
    canvas[outline_px] = (28, 20, 28, 255)

    out_im = Image.fromarray(canvas)
    out_im.save(dst_path)
    print(f"Processed {src_path.name} -> {dst_path.name} {out_im.size}")


if __name__ == "__main__":
    # Usage: python3 tools/process_city_assets.py src dst max_w max_h
    if len(sys.argv) == 5:
        process_one(Path(sys.argv[1]), Path(sys.argv[2]), int(sys.argv[3]), int(sys.argv[4]))

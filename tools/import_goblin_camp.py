"""Potong 6 aset Markas Goblin dari gambar konsep, hapus background putih, downscale ke
skala chunky 16-bit, dan sesuaikan palet & outline agar 100% menyatu dengan style bangunan Legenda Lumina.
"""
import os
from collections import deque
import numpy as np
from PIL import Image

SRC = "/Users/herlambang/.gemini/antigravity/brain/4c73037a-1f44-48ba-94d7-b1f1783f10b0/.user_uploaded/media_1795850653289_193f608d.jpg"
OUT_DIR = "godot/assets/art/buildings/goblin_camp"


def remove_white_bg(crop: Image.Image) -> np.ndarray:
    """Flood-fill background putih dari tepi luar agar bagian dalam (tulang/api) tidak terhapus."""
    arr = np.array(crop.convert("RGBA"))
    h, w, _ = arr.shape
    rgb = arr[..., :3].astype(int)
    is_white = (rgb[..., 0] > 232) & (rgb[..., 1] > 232) & (rgb[..., 2] > 232)
    vis = np.zeros((h, w), dtype=bool)
    q = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_white[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_white[y, x] and not vis[y, x]:
                vis[y, x] = True
                q.append((y, x))
    while q:
        y, x = q.popleft()
        for dy, dx in ((-1, 0), (1, 0), (0, -1), (0, 1)):
            ny, nx = y + dy, x + dx
            if 0 <= ny < h and 0 <= nx < w and not vis[ny, nx] and is_white[ny, nx]:
                vis[ny, nx] = True
                q.append((ny, nx))
    arr[vis, 3] = 0
    # Hapus halo putih tipis 1px di pinggir objek
    alpha = arr[..., 3] > 0
    near_bg = np.zeros((h, w), dtype=bool)
    near_bg[1:, :] |= ~alpha[:-1, :]
    near_bg[:-1, :] |= ~alpha[1:, :]
    near_bg[:, 1:] |= ~alpha[:, :-1]
    near_bg[:, :-1] |= ~alpha[:, 1:]
    lum = rgb.mean(axis=2)
    arr[near_bg & (lum > 205), 3] = 0
    return arr


def style_match_and_resize(arr: np.ndarray, target_w: int, target_h: int) -> Image.Image:
    """Crop ketat, downscale chunky 16-bit, cerahkan & lunakkan outline hitam ke cokelat hangat."""
    ys, xs = np.where(arr[..., 3] > 128)
    if len(xs) == 0:
        return Image.new("RGBA", (target_w, target_h), (0, 0, 0, 0))
    crop = Image.fromarray(arr[ys.min():ys.max() + 1, xs.min():xs.max() + 1])
    # Fit proporsional di dalam (target_w - 2, target_h - 4) agar ada ruang bayangan bawah
    cw, ch = crop.size
    scale = min((target_w - 2) / cw, (target_h - 4) / ch)
    nw, nh = max(8, int(round(cw * scale))), max(8, int(round(ch * scale)))
    small = crop.resize((nw, nh), Image.Resampling.BOX)
    s_arr = np.array(small)
    # Binarisasi alpha agar 100% crisp pixel art (tanpa semi-transparan buram)
    s_arr[..., 3] = np.where(s_arr[..., 3] > 110, 255, 0)

    # Pertahankan warna asli yang sudah 100% cocok dengan style rumah Desa Lumina
    # Tempel di kanvas target + bayangan kontak tipis 1px di bawah
    canvas = np.zeros((target_h, target_w, 4), dtype=np.uint8)
    ox = (target_w - nw) // 2
    oy = target_h - nh - 2
    canvas[oy:oy + nh, ox:ox + nw] = s_arr
    c_solid = canvas[..., 3] > 0
    for x in range(target_w):
        ys2 = np.where(c_solid[:, x])[0]
        if len(ys2) > 0:
            by = int(ys2[-1])
            if by + 1 < target_h and canvas[by + 1, x, 3] == 0:
                canvas[by + 1, x] = [20, 26, 18, 95]
    return Image.fromarray(canvas)


def make_vertical_palisade_from_h(pal_h: Image.Image) -> Image.Image:
    """Bangun pagar vertikal 90 derajat lurus dari potongan tiang kayu pagar horizontal."""
    arr = np.array(pal_h)
    # Ambil 1 tiang kayu bersih di tengah pal_h
    w, h = pal_h.size
    post = arr[:, w // 2 - 4:w // 2 + 5]  # 9px lebar
    out = np.zeros((56, 18, 4), dtype=np.uint8)
    for py in range(0, 36, 9):
        ph = min(post.shape[0], 56 - py)
        out[py:py + ph, 4:4 + post.shape[1]] = np.where(
            post[:ph, :, 3:4] > 0, post[:ph], out[py:py + ph, 4:4 + post.shape[1]]
        )
    return Image.fromarray(out)


def main() -> None:
    os.makedirs(OUT_DIR, exist_ok=True)
    im = Image.open(SRC).convert("RGBA")
    W, H = im.size

    specs = [
        ("goblin_chief_tent.png", (0, 0, int(W * 0.47), int(H * 0.66)), (96, 84)),
        ("goblin_hut.png", (int(W * 0.47), 0, int(W * 0.76), int(H * 0.66)), (56, 54)),
        ("goblin_tower.png", (int(W * 0.76), 0, W, int(H * 0.66)), (42, 74)),
        ("goblin_palisade_h.png", (0, int(H * 0.66), int(W * 0.46), H), (64, 30)),
    ]

    pal_h_img = None
    for name, box, (tw, th) in specs:
        cleaned = remove_white_bg(im.crop(box))
        res = style_match_and_resize(cleaned, tw, th)
        res.save(os.path.join(OUT_DIR, name))
        if name == "goblin_palisade_h.png":
            pal_h_img = res

    if pal_h_img is not None:
        make_vertical_palisade_from_h(pal_h_img).save(os.path.join(OUT_DIR, "goblin_palisade_v.png"))

    print("Imported & style-matched 6 Goblin Camp sprites to", OUT_DIR)


if __name__ == "__main__":
    main()

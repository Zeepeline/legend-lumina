#!/usr/bin/env python3
"""Generator skin Penyihir (`mage_v7`) di atas skeleton & 8 animasi yang sama dengan knight_v7_2.
Fitur visual:
- Rambut perak-putih + wajah hangat tajam dari original_head_sprite
- Topi sihir runcing 3D (lebar tepi miring ke belakang agar wajah terbuka jelas + pita emas + permata cyan)
- Jubah penyihir ungu-indigo cel-shaded dengan lengan lonceng lebar bertepi emas & tangan terbuka
- Sabuk selendang merah tua (crimson) + tabard depan + tas buku mantra (grimoire) di pinggang
- Ekor jubah 3D berbelah depan dengan tepi emas 1 px + sepatu kulit penyihir

Pemakaian:
    python3 tools/rig/build_mage_skin.py [--preview-only] [--zip /Users/herlambang/Downloads/knight_rig_v7_2.zip]
"""
from __future__ import annotations

import json
import math
import sys
import tempfile
import zipfile
from functools import lru_cache
from pathlib import Path
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
import pixel_2d_shader as p2d  # noqa: E402

ROOT = Path(__file__).resolve().parents[2]
DEFAULT_ZIP = Path("/Users/herlambang/Downloads/knight_rig_v7_2.zip")

MAGE_COLORS = {
    "robe":      ["#181430", "#2a2252", "#41357d", "#5d4ea8", "#8372cf"],
    "robe_dark": ["#110e22", "#1c1838", "#2b2554", "#3f3775", "#584e99"],
    "crimson":   ["#361220", "#5c1d32", "#8a2d47", "#b84460", "#de6b84"],
    "gold":      ["#6b3f16", "#9e6220", "#cf8d2c", "#f0b94a", "#ffe28a"],
    "cyan":      ["#124254", "#1d728a", "#2eb3c7", "#6cebf7", "#d4ffff"],
    "leather":   ["#241512", "#3d241e", "#5c372d", "#7d4d3e", "#9e6652"],
    "sole":      ["#1a151e", "#28212c", "#38303e", "#4d4454", "#665c6e"],
    "skin":      ["#543238", "#a76151", "#d48a68", "#f0b184", "#ffd1a0"],
}
PAL = {k: np.array([[int(c[i:i+2], 16) for i in (1, 3, 5)] for c in v], dtype=np.uint8) for k, v in MAGE_COLORS.items()}
SILVER_HAIR = np.array([
    [68, 74, 98],
    [104, 112, 142],
    [148, 158, 188],
    [196, 205, 230],
    [235, 240, 252],
], dtype=np.uint8)
V = lambda *a: np.array(a, dtype=float)


def _norm(v: np.ndarray) -> np.ndarray:
    return v / max(np.linalg.norm(v), 1e-8)


def _lerp(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    return a + (b - a) * t


def _patch_chop_into_generate(base_mod) -> None:
    if "chop" not in base_mod.ANIMS:
        base_mod.ANIMS["chop"] = (16, 26)
    orig_pose = base_mod.pose

    def pose_with_chop(anim: str, i: int) -> dict:
        if anim != "chop":
            return orig_pose(anim, i)
        n = 16
        t = i / (n - 1)
        if i == 0 or i == n - 1:
            return orig_pose("idle", 0)
        rest = {k: v / V(1, 1, 0.83) for k, v in orig_pose("idle", 0).items()}
        impact, prep = 0.54, 0.34
        guard = float(base_mod.curve(t, [(0, 0), (prep, 1), (impact + 0.15, 1), (1, 0)]))
        strike = float(base_mod.curve(t, [(0, 0), (prep, -0.16), (impact, 1), (impact + 0.10, 0.82), (0.82, 0), (1, 0)]))
        active = max(0.0, strike)
        wind = max(0.0, -strike) * 6.25
        turn = 0.22 * (active - 0.55 * wind)
        p = rest["pelvis"] + V(-0.2 * guard, 1.6 * active, -0.65 * guard - 0.35 * wind + 0.25 * active)
        c = p + rest["chest"] - rest["pelvis"] + V(-0.5 * active, 2.1 * active - 0.7 * wind, 0.0)
        neck = c + rest["neck"] - rest["chest"]
        head = neck + rest["head"] - rest["neck"]
        j = {"root": p, "pelvis": p, "chest": c, "neck": neck, "head": head, "head_top": head + V(0, 0, 6.2)}
        for side, sg in (("l", 1), ("r", -1)):
            sh = c + base_mod.yaw(rest["shoulder_" + side] - rest["chest"], turn)
            hip = p + base_mod.yaw(rest["hip_" + side] - rest["pelvis"], turn * 0.45)
            neutral = sh + rest["wrist_" + side] - rest["shoulder_" + side]
            target = sh + V(-sg * 2.2, 5.6, -3.1)
            target = _lerp(target, sh + V(-sg * 1.0, 12.5, -6.5), active) + V(-sg * 1.0, -5.5, 13.5) * wind
            el, wr = base_mod.ik(sh, _lerp(neutral, target, guard), 7.8, 7.1, V(sg * 0.9, -0.15, -1.0))
            hand = wr + _norm(wr - el) * 2.7
            at = rest["ankle_" + side].copy()
            knee, ankle = base_mod.ik(hip, at, 8.0, 8.0, V(0, 1, 0.1))
            toe = ankle + _norm(V(0, 1, -0.16)) * 4.3
            for k, v in (("shoulder", sh), ("elbow", el), ("wrist", wr), ("hand_tip", hand), ("hip", hip), ("knee", knee), ("ankle", ankle), ("toe", toe)):
                j[k + "_" + side] = v
        return {k: v * V(1, 1, 0.83) for k, v in j.items()}

    base_mod.pose = pose_with_chop


def mage_shapes(j: dict) -> list:
    out = []

    def ell(part, mat, c, r, axis=None, front=None):
        if axis is None:
            basis = np.eye(3)
        else:
            z = _norm(axis)
            f = V(0, 1, 0) if front is None else _norm(front)
            x = np.cross(f, z)
            if np.linalg.norm(x) < 0.05:
                x = np.cross(V(1, 0, 0), z)
            x = _norm(x)
            y = _norm(np.cross(z, x))
            basis = np.stack([x, y, z], axis=1)
        out.append((part, mat, c, np.array(r, dtype=float), basis))

    def limb(part, mat, a, b, rx, ry, cap=0.7):
        ell(part, mat, (a + b) / 2, (rx, ry, np.linalg.norm(b - a) / 2 + cap), b - a)

    def ball(part, mat, c, r):
        ell(part, mat, c, (r, r, r))

    p, c, n, h = j["pelvis"], j["chest"], j["neck"], j["head"]
    up_dir = c - p
    f_dir = V(0, 1, 0)
    r_vec = V(1, 0, 0)
    if np.linalg.norm(j["shoulder_l"] - j["shoulder_r"]) > 0.1:
        r_vec = _norm(j["shoulder_l"] - j["shoulder_r"])
        f_dir = _norm(np.cross(up_dir, r_vec))

    # --- TOPI SIHIR RUNCING 3D (lebar & tinggi ikonik, miring ke belakang agar wajah terbuka jelas) ---
    hat_up = _norm(V(0.0, -0.30, 1.0))
    hb = h + V(0.0, -0.35, 2.35)
    # Tepi topi lebar (brim): bawah gelap, atas ungu
    ell("hat", "robe_dark", hb - hat_up * 0.30, (10.8, 9.8, 1.05), hat_up, front=f_dir)
    ell("hat", "robe", hb + hat_up * 0.20, (10.5, 9.5, 1.15), hat_up, front=f_dir)
    # Pita emas topi mulus mengelilingi pangkal kerucut
    ell("hat", "gold", hb + hat_up * 1.45, (6.3, 5.8, 1.25), hat_up, front=f_dir)
    # Kerucut topi runcing lebih tinggi & melengkung anggun ke belakang-samping
    ell("hat", "robe", hb + hat_up * 3.4, (5.6, 5.1, 2.8), hat_up, front=f_dir)
    cone_mid = _norm(V(0.18, -0.48, 1.0))
    ell("hat", "robe", hb + hat_up * 6.2 + V(0.5, -0.8, 0.0), (3.9, 3.6, 2.8), cone_mid, front=f_dir)
    cone_tip = _norm(V(0.38, -0.76, 0.78))
    ell("hat", "robe", hb + hat_up * 8.8 + V(1.4, -2.3, -0.2), (2.3, 2.1, 2.7), cone_tip, front=f_dir)
    ell("hat", "robe", hb + hat_up * 10.2 + V(2.4, -3.8, -0.7), (1.3, 1.3, 1.3))

    # --- TORSO: Leher + Kerah Crimson + Mantel Bahu Penyihir + Bros Permata Cyan ---
    ell("torso", "skin", n + V(0, 0, -1.1), (2.0, 1.85, 2.2))
    ell("torso", "crimson", n - up_dir * 0.14 - f_dir * 0.15, (5.1, 3.8, 1.75), up_dir)
    # Mantel jubah bahu (capelet) lembut menutupi dada atas & bahu tanpa garis bocor di punggung
    ell("torso", "robe", c + V(0, 0, 0.65), (6.75, 4.15, 2.35), up_dir, front=f_dir)
    # Bros emas + kristal cyan di dada atas
    ell("torso", "gold", c + f_dir * 3.75 + V(0, 0, 0.85), (1.65, 0.80, 1.55), up_dir, front=f_dir)
    ell("torso", "cyan", c + f_dir * 4.15 + V(0, 0, 0.85), (0.95, 0.55, 0.95), up_dir, front=f_dir)
    # Tunik badan penyihir ramping
    ell("torso", "robe", _lerp(p, c, 0.52) + f_dir * 0.25, (6.05, 3.65, 4.85), up_dir, front=f_dir)
    ell("torso", "crimson", _lerp(p, c, 0.50) + f_dir * 3.15, (1.65, 1.05, 4.2), up_dir, front=f_dir)

    # --- PELVIS: Sabuk Selendang Crimson + Tabard Depan Bertepi Emas + Buku Mantra di Pinggang ---
    ell("pelvis", "robe_dark", p + V(0, 0, -1.55), (5.35, 3.45, 3.85))
    ell("pelvis", "crimson", p + V(0, 0, 1.15), (6.15, 3.95, 1.80))
    ell("pelvis", "gold", p + f_dir * 3.85 + V(0, 0, 1.15), (1.75, 0.80, 1.55), up_dir, front=f_dir)
    # Kain stola/tabard depan menggantung di antara paha
    ell("pelvis", "crimson", p + f_dir * 3.55 + V(0, 0, -1.55), (1.75, 0.75, 2.85), up_dir, front=f_dir)
    ell("pelvis", "gold", p + f_dir * 3.60 + V(0, 0, -3.75), (1.75, 0.75, 0.75), up_dir, front=f_dir)
    # Tas buku mantra (grimoire) kulit di pinggang kiri (+r_vec)
    ell("pelvis", "leather", p + r_vec * 5.25 - f_dir * 0.2 + V(0, 0, -0.55), (1.35, 2.35, 2.55), up_dir, front=f_dir)
    ell("pelvis", "gold", p + r_vec * 6.10 - f_dir * 0.2 + V(0, 0, -0.50), (0.60, 0.90, 0.90), up_dir, front=f_dir)

    # --- LENGAN LONCENG PENYIHIR & SEPATU KULIT ---
    for side, sg in (("l", 1), ("r", -1)):
        sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
        up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side

        # Bahu kain halus + lengan atas jubah
        ell(up, "robe", sh + r_vec * (sg * 0.25) + V(0, 0, 0.15), (2.85, 2.75, 2.65))
        limb(up, "robe", sh, el, 2.15, 2.05, 0.75)
        ball(up, "robe_dark", el, 1.95)

        # Lengan bawah melebar seperti lonceng (bell sleeve) dengan pita emas di ujung
        limb(fo, "robe", el, _lerp(el, wr, 0.72), 2.30, 2.20, 0.70)
        ell(fo, "robe", _lerp(el, wr, 0.78), (3.05, 2.90, 1.95), wr - el)
        ell(fo, "gold", _lerp(el, wr, 0.92), (3.10, 2.95, 0.75), wr - el)
        ball(fo, "robe_dark", wr, 2.05)

        # Tangan telanjang (kulit hangat) keluar dari lengan lonceng
        limb(ha, "skin", wr, tip, 1.68, 1.52, 0.65)
        ball(ha, "skin", wr, 1.40)

        hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
        th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
        limb(th, "robe_dark", hip, knee, 2.55, 2.40, 0.95)
        ball(th, "robe_dark", hip, 2.40)

        limb(lo, "robe_dark", knee, _lerp(knee, ankle, 0.45), 2.15, 2.05, 0.85)
        # Sepatu bot kulit penyihir berlipat di betis tengah
        ell(lo, "leather", _lerp(knee, ankle, 0.48), (2.45, 2.35, 1.15), ankle - knee)
        limb(lo, "leather", _lerp(knee, ankle, 0.48), ankle, 2.20, 2.05, 0.90)

        ell(ft, "leather", _lerp(ankle, toe, 0.46) + V(0, 0, -0.10), (2.55, 2.00, 3.10), toe - ankle, front=V(0, 0, 1))
        ball(ft, "leather", ankle + V(0, 0, 0.20), 1.85)
        ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.70), (2.40, 0.65, 2.90), toe - ankle, front=V(0, 0, 1))

    return out


def mage_robe_skirt(j: dict, cam, depth: np.ndarray, rgb: np.ndarray, base_mod) -> None:
    """Ekor jubah panjang penyihir membungkus pinggul samping & belakang (terbelah terbuka di depan) + tepi emas 1px."""
    p, c = j["pelvis"], j["chest"]
    W, H, PARTS, ORIGIN = base_mod.W, base_mod.H, base_mod.PARTS, base_mod.ORIGIN
    tilt = float(c[1] - p[1])
    trail = max(0.0, tilt) * 2.2

    # Membungkus setengah lingkaran dari pinggul kanan depan -> punggung belakang -> pinggul kiri depan
    n_u, n_v = 28, 22
    us = np.linspace(0.0, 1.0, n_u)
    vs = np.linspace(0.0, 1.0, n_v)

    pts3 = np.zeros((n_v, n_u, 3), dtype=float)
    for iv, v in enumerate(vs):
        z = _lerp(V(p[2] + 0.4), V(max(5.2, p[2] - 9.6 + trail * 0.75)), v)[0]
        flare = 1.0 + 0.36 * (v ** 1.15)
        back_push = -trail * (v ** 1.3) * 0.95
        for iu, u in enumerate(us):
            # Sudut dari +0.32*pi (depan-kiri) lewat -pi/2 (belakang) ke -1.32*pi (depan-kanan) -> terbuka di depan (+y)!
            ang = math.pi * (0.22 - 1.44 * u)
            rx = 5.6 * flare
            ry = 3.9 * flare
            x = math.cos(ang) * rx
            y = math.sin(ang) * ry + back_push
            pts3[iv, iu] = V(x, y, z)

    idx_pelvis = PARTS.index("pelvis")
    robe_mask = np.zeros((H, W), dtype=bool)
    robe_depth = np.full((H, W), -1e6, dtype=np.float32)
    robe_col = np.zeros((H, W, 3), dtype=np.uint8)

    for iv in range(n_v - 1):
        for iu in range(n_u - 1):
            q = [pts3[iv, iu], pts3[iv, iu + 1], pts3[iv + 1, iu + 1], pts3[iv + 1, iu]]
            u_mid = (us[iu] + us[iu + 1]) * 0.5
            v_mid = (vs[iv] + vs[iv + 1]) * 0.5
            fold = math.cos(u_mid * math.pi * 5.0)
            shade = 3 if fold > 0.4 else (2 if fold > -0.35 else 1)
            if v_mid < 0.2:
                shade = max(1, shade - 1)
            col_rgb = PAL["robe"][shade]

            xy = [cam.M[:2] @ pt + ORIGIN for pt in q]
            xs_q = [p2[0] for p2 in xy]
            ys_q = [p2[1] for p2 in xy]
            x0 = max(0, int(math.floor(min(xs_q))))
            x1 = min(W, int(math.ceil(max(xs_q))) + 1)
            y0 = max(0, int(math.floor(min(ys_q))))
            y1 = min(H, int(math.ceil(max(ys_q))) + 1)
            z_avg = float(cam.near @ np.mean(q, axis=0))
            for py in range(y0, y1):
                for px in range(x0, x1):
                    if z_avg > robe_depth[py, px]:
                        robe_depth[py, px] = z_avg
                        robe_col[py, px] = col_rgb
                        robe_mask[py, px] = True

    win_robe = robe_mask & (robe_depth > depth[idx_pelvis])
    if not win_robe.any():
        return

    hem_bot = win_robe & (~np.roll(win_robe, -1, axis=0))
    ys_c, _ = np.where(win_robe)
    y_mid_r = int(ys_c.min() + (ys_c.max() - ys_c.min()) * 0.45)
    yy_grid = np.mgrid[0:H, 0:W][0]
    side_edge = (yy_grid >= y_mid_r) & win_robe & ((~np.roll(win_robe, 1, axis=1)) | (~np.roll(win_robe, -1, axis=1)))
    robe_col[hem_bot | side_edge] = PAL["gold"][3]
    robe_col[side_edge & (~hem_bot)] = PAL["gold"][2]

    depth[idx_pelvis, win_robe] = robe_depth[win_robe]
    rgb[idx_pelvis, win_robe] = robe_col[win_robe]


def build_mage(zip_path: Path, preview_only: bool = False) -> None:
    with tempfile.TemporaryDirectory() as td:
        tmp = Path(td)
        with zipfile.ZipFile(zip_path, "r") as zf:
            zf.extractall(tmp)
        gen_file = next(tmp.rglob("tools/generate.py"))
        sys.path.insert(0, str(gen_file.parent))
        import generate as base  # noqa: E402

        _patch_chop_into_generate(base)
        W, H, PARTS, ORIGIN = base.W, base.H, base.PARTS, base.ORIGIN

        @lru_cache(maxsize=8)
        def mage_face_hair(angle: float) -> np.ndarray:
            """Ambil original_head_sprite (wajah + rambut), warnai ulang rambut cokelat -> perak mistis,
            dan pangkas rambut bagian atas (baris 0..10) agar sepenuhnya berada di bawah tepi topi sihir."""
            raw = base.original_head_sprite(angle).copy()
            # Pangkas kubah rambut atas (baris 0..10) sehingga tidak menyembul di atas tepi topi!
            raw[:11, :, :] = 0
            alpha = raw[..., 3] > 0
            rgb = raw[..., :3].astype(np.float32)
            r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
            luma = 0.299 * r + 0.587 * g + 0.114 * b

            # Di original_head_sprite: kulit memiliki r >= 165; outline/mata memiliki luma < 44; sisanya rambut cokelat!
            hair_mask = alpha & (r < 162.0) & (luma >= 40.0)
            if hair_mask.any():
                hair_luma = np.array([48.0, 64.0, 82.0, 102.0, 122.0])
                idx = np.argmin(np.abs(luma[hair_mask][:, None] - hair_luma[None, :]), axis=-1)
                raw[hair_mask, :3] = SILVER_HAIR[idx]
            return raw

        def render_frame(j: dict, cam) -> Image.Image:
            ws = p2d.WORLD_SCALE
            tile_raw = mage_face_hair(cam.angle)
            tile, hs = p2d.downscale_head_crisp(tile_raw, ws)
            ax0, ay0 = base.head_anchor(cam.angle, tile_raw)
            anchor = (int(round(ax0 * hs)), int(round(ay0 * hs)))
            cloth_fn = lambda c_sc, dep, rgb_buf, b_sc: mage_robe_skirt(j, c_sc, dep, rgb_buf, b_sc)
            return p2d.render_frame_2d(
                mage_shapes(j),
                j,
                cam,
                base,
                PAL,
                tile,
                anchor,
                head_z_bias=1.25,
                cloth_fn=cloth_fn,
                cloth_mat_name="robe",
                world_scale=ws,
            )

        if preview_only:
            out = Image.new("RGBA", (W * 8, H * 3), (30, 28, 44, 255))
            for i, (_d, ang) in enumerate(base.DIRECTIONS.items()):
                cam = base.Camera(ang)
                im0 = render_frame(base.pose("idle", 0), cam)
                im1 = render_frame(base.pose("run", 4), cam)
                im2 = render_frame(base.pose("chop", 8), cam)
                out.paste(im0, (i * W, 0), im0)
                out.paste(im1, (i * W, H), im1)
                out.paste(im2, (i * W, H * 2), im2)
            crops = [[], [], []]
            for i in range(5):
                cx = i * W + W // 2
                for r in range(3):
                    crops[r].append(out.crop((cx - 26, r * H + 8, cx + 26, r * H + 80)))
            zoom = Image.new("RGBA", (52 * 5, 72 * 3), (30, 28, 44, 255))
            for i in range(5):
                for r in range(3):
                    zoom.paste(crops[r][i], (i * 52, r * 72))
            zoom.resize((52 * 5 * 4, 72 * 3 * 4), Image.Resampling.NEAREST).save("/tmp/mage_zoom_check.png")
            out.resize((W * 8 * 2, H * 3 * 2), Image.Resampling.NEAREST).save("/tmp/mage_8dir_check.png")
            print("saved /tmp/mage_zoom_check.png & /tmp/mage_8dir_check.png")
            return

        anims = {a: {"frames": n, "fps": fps, "loop": a in ("idle", "walk", "run")} for a, (n, fps) in base.ANIMS.items()}
        dirs = list(base.DIRECTIONS.keys())
        max_frames = max(n for n, _ in base.ANIMS.values())
        rows_arr: list[tuple[str, Image.Image]] = []
        rows_map: dict[str, int] = {}
        first_idle: Image.Image | None = None

        for d, ang in base.DIRECTIONS.items():
            cam = base.Camera(ang)
            for a, (n, _fps) in base.ANIMS.items():
                strip = Image.new("RGBA", (W * n, H), (0, 0, 0, 0))
                for i in range(n):
                    im = render_frame(base.pose(a, i), cam)
                    if d == "S" and a == "idle" and i == 0:
                        first_idle = im
                    strip.paste(im, (W * i, 0))
                key = f"{d}_{a}"
                rows_map[key] = len(rows_arr)
                rows_arr.append((key, strip))
            print(f"rendered {d}", flush=True)

        out_dir = ROOT / "godot" / "assets" / "rig" / "mage_v7"
        out_dir.mkdir(parents=True, exist_ok=True)
        sheet = Image.new("RGBA", (W * max_frames, H * len(rows_arr)), (0, 0, 0, 0))
        for idx, (_k, strip) in enumerate(rows_arr):
            sheet.paste(strip, (0, idx * H))

        sheet_path = out_dir / "sheet.png"
        sheet.save(sheet_path, format="PNG", optimize=True, compress_level=9)
        cam0 = base.Camera(0)
        j0 = base.pose("idle", 0)
        _, ny = cam0.project(p2d.scale_pt_world(j0["neck"], p2d.WORLD_SCALE))
        portrait_rect = p2d.compute_portrait_rect_2d(first_idle, ny, cell=W, world_scale=p2d.WORLD_SCALE)
        bb = first_idle.getbbox() if first_idle is not None else (34, 28, 54, 72)
        slim = {
            "cell": W,
            "build": "normal",
            "portrait_rect": portrait_rect,
            "head_top": int(bb[1]),
            "feet_y": int(bb[3]),
            "dirs": dirs,
            "animations": anims,
            "rows": rows_map,
        }
        meta_path = out_dir / "anim_meta.json"
        meta_path.write_text(json.dumps(slim, separators=(",", ":")), encoding="utf-8")
        from repack_pixel_kit import repack_skin_dir
        pack_msg = repack_skin_dir(out_dir)
        print(f"ok mage_v7: bbox={bb} w={bb[2]-bb[0]} h={bb[3]-bb[1]} | {pack_msg}")


def main() -> None:
    zpath = Path(sys.argv[sys.argv.index("--zip") + 1]) if "--zip" in sys.argv else DEFAULT_ZIP
    build_mage(zpath, preview_only="--preview-only" in sys.argv)


if __name__ == "__main__":
    main()

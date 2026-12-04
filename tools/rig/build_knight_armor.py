#!/usr/bin/env python3
"""Render ulang knight_v7_2/sheet.png + anim_meta.json dengan zirah baja cel-shaded mulus,
tanpa noise tekstur, sabuk cokelat + gesper emas, sela sendi kulit, dan jubah biru 3D bertepi emas 1px.

Mengambil skeleton, animasi, dan kepala sumber dari knight_rig_v7_2.zip.
Pemakaian:
    python3 tools/rig/build_knight_armor.py [--zip /Users/herlambang/Downloads/knight_rig_v7_2.zip]
"""
from __future__ import annotations

import json
import math
import shutil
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

KNIGHT_COLORS = {
    "armor":      ["#363a4a", "#5f6578", "#969cad", "#ced4e2", "#f4f6fa"],
    "armor_dark": ["#282c38", "#464b5c", "#6e7488", "#9da4b5", "#c8cedc"],
    "navy":       ["#151b30", "#202a4a", "#2c3d69", "#3d538a", "#536ca6"],
    "scarf":      ["#17234f", "#21377a", "#2e51a6", "#446ecc", "#6992e6"],
    "leather":    ["#291610", "#45261a", "#663a27", "#875137", "#a8694a"],
    "trim":       ["#6b3f16", "#9e6220", "#cf8d2c", "#f0b94a", "#ffe28a"],
    "sole":       ["#1c1720", "#29222d", "#3a3340", "#504958", "#6a6273"],
    "skin":       ["#543238", "#a76151", "#d48a68", "#f0b184", "#ffd1a0"],
    "black":      ["#171e2b"] * 5,
}
PAL = {k: np.array([[int(c[i:i+2], 16) for i in (1, 3, 5)] for c in v], dtype=np.uint8) for k, v in KNIGHT_COLORS.items()}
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


def knight_shapes(j: dict) -> list:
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

    p, c, n = j["pelvis"], j["chest"], j["neck"]
    up_dir = c - p
    f_dir = V(0, 1, 0)
    r_vec = V(1, 0, 0)
    if np.linalg.norm(j["shoulder_l"] - j["shoulder_r"]) > 0.1:
        r_vec = _norm(j["shoulder_l"] - j["shoulder_r"])
        f_dir = _norm(np.cross(up_dir, r_vec))

    # Torso: leher + kerah mantel biru melingkar + pelat dada baja cel-shaded
    ell("torso", "skin", n + V(0, 0, -1.1), (2.0, 1.85, 2.2))
    ell("torso", "scarf", n - up_dir * 0.14 - f_dir * 0.25, (5.2, 3.85, 1.75), up_dir)
    ell("torso", "scarf", c + f_dir * 1.85 + V(0, 0, 0.35), (3.4, 2.1, 1.5), up_dir)
    ell("torso", "scarf", c - f_dir * 1.55 + V(0, 0, 1.1), (5.0, 2.15, 1.55), up_dir, front=f_dir)

    ell("torso", "armor", _lerp(p, c, 0.64) + f_dir * 0.45, (6.85, 3.85, 5.15), up_dir, front=f_dir)
    ell("torso", "armor_dark", _lerp(p, c, 0.23) + f_dir * 0.25, (5.95, 3.45, 3.45), up_dir, front=f_dir)
    for s in (-1, 1):
        ell("torso", "armor", _lerp(p, c, 0.72) + r_vec * (s * 1.85) + f_dir * 1.45, (2.85, 2.95, 3.05), up_dir, front=f_dir)

    # Pelvis: dalaman navy + tasset pinggul perak + sabuk kulit cokelat + gesper emas persegi
    ell("pelvis", "navy", p + V(0, 0, -1.45), (5.35, 3.45, 3.75))
    for s in (-1, 1):
        ell("pelvis", "armor", p + r_vec * (s * 3.45) + f_dir * 0.25 + V(0, 0, -1.55), (2.70, 3.25, 2.80))
    ell("pelvis", "leather", p + V(0, 0, 1.15), (6.30, 4.05, 1.75))
    ell("pelvis", "trim", p + f_dir * 3.95 + V(0, 0, 1.15), (2.05, 0.85, 1.80), up_dir, front=f_dir)
    ell("pelvis", "leather", p + f_dir * 4.45 + V(0, 0, 1.15), (0.85, 0.55, 0.78), up_dir, front=f_dir)

    # Lengan & Kaki
    for side, sg in (("l", 1), ("r", -1)):
        sh, el, wr, tip = [j[k + "_" + side] for k in ("shoulder", "elbow", "wrist", "hand_tip")]
        up, fo, ha = "upper_arm_" + side, "forearm_" + side, "hand_" + side

        ell(up, "armor", sh + r_vec * (sg * 0.80) + V(0, 0, 0.30), (3.55, 3.35, 3.10))
        ell(up, "armor_dark", sh + r_vec * (sg * 0.95) + V(0, 0, -1.55), (3.60, 3.15, 0.95))
        limb(up, "leather", _lerp(sh, el, 0.36), el, 1.95, 1.85, 0.60)
        ball(up, "leather", el, 1.78)

        limb(fo, "armor", _lerp(el, wr, 0.14), wr, 2.30, 2.20, 0.60)
        ell(fo, "armor", _lerp(el, wr, 0.24), (2.65, 2.50, 1.45), wr - el)
        ball(fo, "armor_dark", wr, 1.85)
        limb(ha, "armor", wr, tip, 2.15, 1.90, 0.82)
        ball(ha, "armor", wr, 1.65)

        hip, knee, ankle, toe = [j[k + "_" + side] for k in ("hip", "knee", "ankle", "toe")]
        th, lo, ft = "thigh_" + side, "lower_leg_" + side, "foot_" + side
        limb(th, "navy", hip, knee, 2.65, 2.50, 0.95)
        ball(th, "navy", hip, 2.45)
        ell(th, "armor_dark", _lerp(hip, knee, 0.50) + f_dir * 0.55, (2.25, 2.00, 2.20), knee - hip, front=f_dir)

        ball(lo, "navy", knee - f_dir * 0.4 + V(0, 0, -0.3), 2.05)
        ell(lo, "armor", knee + f_dir * 0.95 + V(0, 0, 0.15), (2.70, 2.60, 2.20))
        limb(lo, "armor", _lerp(knee, ankle, 0.22), ankle, 2.30, 2.15, 1.00)
        ball(lo, "armor_dark", ankle + V(0, 0, 0.35), 2.10)

        ell(ft, "armor", _lerp(ankle, toe, 0.46) + V(0, 0, -0.10), (2.65, 2.10, 3.20), toe - ankle, front=V(0, 0, 1))
        ball(ft, "armor", ankle + V(0, 0, 0.25), 1.92)
        ell(ft, "sole", _lerp(ankle, toe, 0.48) + V(0, 0, -1.70), (2.45, 0.65, 2.95), toe - ankle, front=V(0, 0, 1))

    return out


def knight_cape(j: dict, cam, depth: np.ndarray, rgb: np.ndarray, base_mod) -> None:
    p, c, n = j["pelvis"], j["chest"], j["neck"]
    W, H, PARTS, ORIGIN = base_mod.W, base_mod.H, base_mod.PARTS, base_mod.ORIGIN
    tilt = float(c[1] - p[1])
    trail = max(0.0, tilt) * 2.5

    top_y = -2.6
    mid_y = -5.8 - trail * 0.60
    bot_y = -8.4 - trail * 1.35
    top_z = n[2] - 1.1
    mid_z = (p[2] + c[2]) * 0.5 + trail * 0.25
    bot_z = max(6.8, p[2] - 7.4 + trail * 1.05)

    xs_top = [-4.4, -1.5, 1.5, 4.4]
    xs_mid = [-4.6, -1.6, 1.6, 4.6]
    xs_bot = [-4.5, -1.6, 1.6, 4.5]
    ys_curve = [1.4, -0.45, -0.45, 1.4]

    grid = np.zeros((3, 4, 3), dtype=float)
    for ci in range(4):
        grid[0, ci] = V(xs_top[ci], top_y + ys_curve[ci] * 1.5, top_z - ys_curve[ci] * 0.35)
        grid[1, ci] = V(xs_mid[ci], mid_y + ys_curve[ci] * 0.85, mid_z - (0.2 if ci in (1, 2) else 0.0))
        grid[2, ci] = V(xs_bot[ci], bot_y + ys_curve[ci] * 0.55, bot_z + (0.65 if ci in (1, 2) else 0.0))

    idx_torso = PARTS.index("torso")
    cape_mask = np.zeros((H, W), dtype=bool)
    cape_depth = np.full((H, W), -1e6, dtype=np.float32)
    cape_col = np.zeros((H, W, 3), dtype=np.uint8)

    us = np.linspace(0.0, 1.0, 26)
    vs = np.linspace(0.0, 1.0, 28)

    def bilerp_pt(u: float, v: float) -> np.ndarray:
        r0 = (1 - v) ** 2 * grid[0] + 2 * (1 - v) * v * grid[1] + v ** 2 * grid[2]
        idx_c = min(2, int(u * 3))
        tu = u * 3 - idx_c
        return r0[idx_c] * (1 - tu) + r0[idx_c + 1] * tu

    pts3 = np.zeros((len(vs), len(us), 3), dtype=float)
    for iv, v in enumerate(vs):
        for iu, u in enumerate(us):
            pts3[iv, iu] = bilerp_pt(u, v)

    for iv in range(len(vs) - 1):
        for iu in range(len(us) - 1):
            q = [pts3[iv, iu], pts3[iv, iu + 1], pts3[iv + 1, iu + 1], pts3[iv + 1, iu]]
            u_mid = (us[iu] + us[iu + 1]) * 0.5
            v_mid = (vs[iv] + vs[iv + 1]) * 0.5
            fold = math.cos((u_mid - 0.5) * math.pi * 3.0)
            if v_mid < 0.22:
                shade = 3 if fold > 0.05 else 2
            else:
                shade = 3 if fold > 0.35 else (2 if fold > -0.30 else 1)
            col_rgb = PAL["scarf"][shade]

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
                    if z_avg > cape_depth[py, px]:
                        cape_depth[py, px] = z_avg
                        cape_col[py, px] = col_rgb
                        cape_mask[py, px] = True

    win_cape = cape_mask & (cape_depth > depth[idx_torso])
    if not win_cape.any():
        return

    hem_bot = win_cape & (~np.roll(win_cape, -1, axis=0))
    ys_c, _ = np.where(win_cape)
    y_mid_cape = int(ys_c.min() + (ys_c.max() - ys_c.min()) * 0.44)
    yy_grid = np.mgrid[0:H, 0:W][0]
    side_edge = (yy_grid >= y_mid_cape) & win_cape & ((~np.roll(win_cape, 1, axis=1)) | (~np.roll(win_cape, -1, axis=1)))
    gold_px = hem_bot | side_edge

    cape_col[gold_px] = PAL["trim"][3]
    cape_col[side_edge & (~hem_bot)] = PAL["trim"][2]

    depth[idx_torso, win_cape] = cape_depth[win_cape]
    rgb[idx_torso, win_cape] = cape_col[win_cape]


def build_knight(zip_path: Path) -> None:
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
        def crisp_head(angle: float) -> np.ndarray:
            raw = base.head_sprite(angle).copy()
            alpha = raw[..., 3] > 0
            rgb = raw[..., :3].astype(np.float32)
            r, g, b = rgb[..., 0], rgb[..., 1], rgb[..., 2]
            luma = 0.299 * r + 0.587 * g + 0.114 * b
            sat = np.maximum(np.maximum(r, g), b) - np.minimum(np.minimum(r, g), b)
            out = raw.copy()
            out[..., 3] = np.where(alpha, 255, 0)
            steel_mask = alpha & (sat <= 22.0) & (luma >= 55.0)
            if steel_mask.any():
                steel_luma = np.array([58.0, 101.0, 156.0, 212.0, 245.0])
                idx = np.argmin(np.abs(luma[steel_mask][:, None] - steel_luma[None, :]), axis=-1)
                out[steel_mask, :3] = PAL["armor"][idx]
            up = out[:-2, 1:-1, :3]
            dn = out[2:, 1:-1, :3]
            lf = out[1:-1, :-2, :3]
            rt = out[1:-1, 2:, :3]
            ct = out[1:-1, 1:-1, :3]
            m_in = steel_mask[1:-1, 1:-1] & alpha[:-2, 1:-1] & alpha[2:, 1:-1] & alpha[1:-1, :-2] & alpha[1:-1, 2:]
            iso = m_in & np.any(ct != up, axis=-1) & np.any(ct != dn, axis=-1) & np.any(ct != lf, axis=-1) & np.any(ct != rt, axis=-1)
            ys, xs = np.nonzero(iso)
            for y, x in zip(ys, xs):
                neigh = [tuple(up[y, x]), tuple(dn[y, x]), tuple(lf[y, x]), tuple(rt[y, x])]
                out[y + 1, x + 1, :3] = max(set(neigh), key=neigh.count)
            return out

        def render_frame(j: dict, cam) -> Image.Image:
            ws = p2d.WORLD_SCALE
            tile_raw = crisp_head(cam.angle)
            tile, hs = p2d.downscale_head_crisp(tile_raw, ws)
            ax0, ay0 = base.head_anchor(cam.angle, tile_raw)
            anchor = (int(round(ax0 * hs)), int(round(ay0 * hs)))
            cloth_fn = lambda c_sc, dep, rgb_buf, b_sc: knight_cape(j, c_sc, dep, rgb_buf, b_sc)
            return p2d.render_frame_2d(
                knight_shapes(j),
                j,
                cam,
                base,
                PAL,
                tile,
                anchor,
                head_z_bias=2.7,
                cloth_fn=cloth_fn,
                cloth_mat_name="scarf",
                world_scale=ws,
                outline_col=(34, 24, 30),
            )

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

        out_dir = ROOT / "godot" / "assets" / "rig" / "knight_v7_2"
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
        bb = first_idle.getbbox() if first_idle is not None else (34, 32, 54, 72)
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
        print(f"ok knight_v7_2: bbox={bb} w={bb[2]-bb[0]} h={bb[3]-bb[1]} | {pack_msg}")


def main() -> None:
    zpath = Path(sys.argv[sys.argv.index("--zip") + 1]) if "--zip" in sys.argv else DEFAULT_ZIP
    build_knight(zpath)


if __name__ == "__main__":
    main()

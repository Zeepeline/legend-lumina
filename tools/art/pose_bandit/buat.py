"""Pose tambahan bandit dari rig game (tanpa mengubah aslinya). Pakai: python3 buat.py [lembar_periksa.png]
Keluaran godot/assets/rig/bandit_poses/<skin>.png: sel 88x88 sejajar dengan rig, 8 baris arah (S SW W NW N NE E SE),
kolom 0-7 lari sambil menoleh ke belakang, 8-9 berlutut menyerah.
"""
import json, pathlib, sys
from PIL import Image
rig = pathlib.Path(__file__).parents[3] / "godot/assets/rig"; out_dir = rig / "bandit_poses"
DIRS = ["S", "SW", "W", "NW", "N", "NE", "E", "SE"]
SKIN, SKIN_D, LINE = (222, 160, 112, 255), (178, 112, 80, 255), (44, 28, 34, 255)

def load(name):
    m = json.load(open(rig / name / "anim_meta.json")); s = [Image.open(rig / name / f).convert("RGBA") for f in ("sheet.png", "combat.png")]
    def get(d, act, f):
        idx = m["packed"][f"{d}_{act}"]; r = m["rects"][idx[min(f, len(idx) - 1)]]; c = Image.new("RGBA", (88, 88))
        c.paste(s[r[0]].crop((r[1], r[2], r[1] + r[3], r[2] + r[4])), (r[5], r[6])); return c
    return get

def look_back(body, head):
    """Kepala dari arah berlawanan di atas badan yang sedang lari."""
    b, h = body.getbbox(), head.getbbox(); out = body.copy(); n = 17
    out.paste((0, 0, 0, 0), (0, 0, 88, b[1] + n - 1))
    hc = head.crop((0, h[1], 88, h[1] + n)); bb = body.crop((0, b[1], 88, b[1] + 10)).getbbox(); hb = hc.crop((0, 0, 88, 10)).getbbox()
    out.alpha_composite(hc, (max(0, round((bb[0] + bb[2] - hb[0] - hb[2]) / 2)), b[1])) if bb[0] + bb[2] >= hb[0] + hb[2] else out.alpha_composite(hc.crop((-round((bb[0] + bb[2] - hb[0] - hb[2]) / 2), 0, 88, n)), (0, b[1]))
    return out

def surrender(idle, f, wide=0):
    """Berlutut menghadap depan, kedua tangan di samping kepala, senjata sudah dijatuhkan (dipakai untuk semua arah)."""
    b = idle.getbbox(); drop = 7; out = Image.new("RGBA", (88, 88)); p = out.load(); sp = idle.load(); feet = b[3]; neck = b[1] + 17
    for y in range(b[1], feet):
        if feet - 12 <= y < feet - 5: continue  # paha terlipat
        for x in range(88):
            if sp[x, y][3] and (y < neck or abs(x - 43.5) < 8 + wide): p[x, y + (drop if y < feet - 5 else 0)] = sp[x, y]
    sh = neck + drop + 2; hand = b[1] + drop + 9 + f  # bahu dan ujung tangan
    for s in (-1, 1):
        X = lambda k: 44 + k + wide if s > 0 else 43 - k - wide
        sleeve = SKIN if wide else sp[44, neck + 4]
        arm = {}
        for k in range(7, 13):
            for y in range(sh, sh + 4): arm[k, y] = sleeve if k < 9 else SKIN_D if y == sh + 3 else SKIN
        for y in range(hand, sh + 1):
            for k in range(10, 13): arm[k, y] = SKIN_D if k == 12 else SKIN
        for k in (10, 11, 12): arm[k, hand - 1] = SKIN
        arm[9, hand + 1] = SKIN  # jempol
        for (k, y) in list(arm):
            for a, c in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                q = (k + a, y + c)
                if q not in arm and k + a > 7 and p[X(q[0]), q[1]][3] == 0: p[X(q[0]), q[1]] = LINE
        for (k, y), c in arm.items(): p[X(k), y] = c
    return out

SKINS = {"bandit_melee_v7": 0, "bandit_archer_v7": 0, "bandit2_v7": 5}
for skin, wide in SKINS.items():
    get = load(skin); out = Image.new("RGBA", (880, 704))
    for r, d in enumerate(DIRS):
        opp = DIRS[(r + 4) % 8]
        fr = [look_back(get(d, "run", i * 2), get(opp, "idle", 0)) for i in range(8)] + [surrender(get("S", "idle", 0), i, wide) for i in range(2)]
        for c, im in enumerate(fr): out.paste(im, (c * 88, r * 88))
    out.save(out_dir / f"{skin}.png", optimize=True)
if len(sys.argv) > 1:
    S = Image.new("RGBA", (880, 88 * 6), (122, 160, 90, 255))
    for i, skin in enumerate(SKINS):
        im = Image.open(out_dir / f"{skin}.png").convert("RGBA")
        for k, r in enumerate((2, 7)): S.alpha_composite(im.crop((0, r * 88, 880, r * 88 + 88)), (0, (i * 2 + k) * 88))
    S.resize((S.width * 2, S.height * 2), 0).save(sys.argv[1])

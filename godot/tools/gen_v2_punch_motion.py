#!/usr/bin/env python3
"""Generate the V2 boxing clips (jab / cross / uppercut) into v2_action_motion.gd.

Rig conventions (mirror of v2_action_motion.gd transforms()):
  +Z = forward, shoulder pitch < 0 swings the arm FORWARD, elbow < 0 bends the
  forearm forward/up, thigh < 0 lifts the leg forward, lean > 0 tips the torso
  forward, twist > 0 brings the LEFT shoulder forward.
Stance is orthodox: L = lead hand/foot, R = rear.

Arms are authored in joint space (so elbows stay down in guard). Legs are solved
with a tiny 2-bone IK so both feet stay planted on the same floor height; the
bake snaps the lowest vertex to the floor, so a planted knee bend reads as a dip.
Root pitch stays 0: tilting the root also tilts the legs and lifts a foot.

Each clip keeps 8 frames with impact on frame index 3 (gameplay relies on it).

Run:  python3 godot/tools/gen_v2_punch_motion.py
"""
import json
import re
from pathlib import Path

import numpy as np

TARGET = Path(__file__).resolve().parent.parent / "assets/rig_3d_v2/v2_action_motion.gd"
MESH_JSON = Path.home() / ".gemini/antigravity/brain/6485c4c4-cd22-4bad-a2a3-940a0bf7738c/scratch/human_doll_3d_v2_data.json"
PIV = np.array(json.loads(MESH_JSON.read_text())["pivots"], dtype=float)

COLS = ["root", "lean", "twist", "head", "thL", "thR", "knL", "knR",
        "shL", "shR", "opL", "opR", "elL", "elR"]
NEUTRAL = dict(zip(COLS, [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, .06, -.06, -.08, -.08]))
ANKLE = {"L": np.array([-2.28, 1.0, 0.08]), "R": np.array([2.28, 1.0, 0.08])}
HEEL = {"L": np.array([-2.67, 0.0, -1.18]), "R": np.array([2.67, 0.0, -1.18])}  # sole extremes
TOE = {"L": np.array([-2.92, 0.0, 3.36]), "R": np.array([2.92, 0.0, 3.36])}
LEG = {"L": (6, 7, "thL", "knL"), "R": (8, 9, "thR", "knR")}
HIP_Y, LEG_LEN = 13.4, 12.4


def rx(a):
    c, s = np.cos(a), np.sin(a)
    return np.array([[1, 0, 0], [0, c, -s], [0, s, c]])


def ankle_pos(pose, side):
    """Ankle position before floor snap (root pitch is 0 for these clips)."""
    hip, knee, kt, kk = LEG[side]
    r_b = rx(pose["root"])
    r_o = np.array([0.0, PIV[0][1], -np.sin(pose["root"]) * 3.0])
    t_b = r_b @ rx(pose[kt])
    t_o = r_o + r_b @ (PIV[hip] - PIV[0])
    k_b = t_b @ rx(pose[kk])
    k_o = t_o + t_b @ (PIV[knee] - PIV[hip])
    return k_o + k_b @ (ANKLE[side] - PIV[knee])


def solve_leg(pose, side, z, drop):
    """Put the ankle at z with the sole's lowest point `drop` above the rest floor.

    The foot is rigid to the shin (no ankle joint): a tilted shin digs the heel or
    toe in and lifts the other foot after the floor snap. So the contact height is
    taken from both heel and toe, and a flat sole (shin near vertical) is preferred.
    Legs hinge on X only; a dense vectorised grid over (thigh, knee) is exact
    enough (0.005 rad) and deterministic.
    """
    hip, knee, kt, kk = LEG[side]
    th, kn = np.meshgrid(np.arange(-1.6, 1.0, .005), np.arange(0.0, 2.4, .005), indexing="ij")

    def rot(v, a):  # rx(a) applied to the (y, z) part of v
        return v[1] * np.cos(a) - v[2] * np.sin(a), v[1] * np.sin(a) + v[2] * np.cos(a)

    ky, kz = rot(PIV[knee] - PIV[hip], th)
    base_y, base_z = PIV[hip][1] + ky, PIV[hip][2] + kz  # knee, root pitch is 0
    pts = {}
    for key, local in (("ankle", ANKLE[side]), ("heel", HEEL[side]), ("toe", TOE[side])):
        dy, dz = rot(local - PIV[knee], th + kn)
        pts[key] = (base_y + dy, base_z + dz)
    contact = np.minimum(pts["heel"][0], pts["toe"][0])
    err = (contact - drop) ** 2 + (pts["ankle"][1] - z) ** 2
    cost = err + 20 * (contact - drop) ** 2 + .6 * (th + kn) ** 2
    i = np.unravel_index(np.argmin(cost), cost.shape)
    pose[kt], pose[kk] = float(th[i]), float(kn[i])
    # Stride (z) may give a little to keep the sole flat; floor contact may not.
    return float(abs(contact[i] - drop))


def mix(a, b, t):
    return tuple(x + (y - x) * t for x, y in zip(a, b))


# Arm = (shoulder pitch, opening, elbow).
NL, NR = (0, .06, -.08), (0, -.06, -.08)          # neutral hanging arms
GL, GR = (-.50, .18, -2.15), (-.38, -.22, -2.25)  # guard: elbows down, fists by chin
ST = {"L": (1.8, .23), "R": (-1.8, .23)}          # stance feet: (z, knee drop)
NF = {"L": (0, 0), "R": (0, 0)}


def stance(t):
    return {s: mix(NF[s], ST[s], t) for s in "LR"}


UP, DOWN = .9, .45  # how far frame 0 rises into guard / frame 6 falls back out

# Frame = (body, L arm, R arm, feet {side: (z, drop)}, head pitch).
JAB_OUT = (-1.50, -.10, -.10)
CROSS_OUT = (-1.50, .12, -.10)
UPPER_LOW, UPPER_HIGH = (-.05, -.18, -1.75), (-1.25, .10, -1.85)
CLIPS = {
    # Lead hand snaps straight out with a small step-in; rear hand stays home.
    "jab": [
        (dict(twist=.10, lean=.02), mix(NL, GL, UP), mix(NR, GR, UP), stance(.6), .02),
        (dict(twist=.20, lean=.03), (-.42, .22, -2.30), GR, stance(1), .05),
        (dict(twist=.36, lean=.07), (-1.15, .02, -1.10), GR, {"L": (2.5, .25), "R": (-1.7, .23)}, .07),
        (dict(twist=.50, lean=.11), JAB_OUT, GR, {"L": (3.1, .30), "R": (-1.5, .25)}, .09),
        (dict(twist=.45, lean=.10), (-1.42, -.06, -.35), GR, {"L": (2.9, .28), "R": (-1.6, .25)}, .09),
        (dict(twist=.24, lean=.05), GL, GR, {"L": (2.2, .24), "R": (-1.8, .23)}, .05),
        (dict(twist=.08, lean=.02), mix(GL, NL, DOWN), mix(GR, NR, DOWN), stance(.35), .02),
        (dict(), NL, NR, NF, 0),
    ],
    # Rear hand: coil, then hips/shoulders rotate through onto the lead leg.
    "cross": [
        (dict(twist=.12, lean=.02), mix(NL, GL, UP), mix(NR, GR, UP), stance(.6), .02),
        (dict(twist=.30, lean=-.01), GL, (-.30, -.26, -2.35), {"L": (1.8, .23), "R": (-1.9, .28)}, .04),
        (dict(twist=-.08, lean=.07), GL, (-1.10, -.02, -1.15), {"L": (2.1, .28), "R": (-1.9, .23)}, .07),
        (dict(twist=-.55, lean=.15), (-.62, .16, -2.20), CROSS_OUT, {"L": (2.4, .35), "R": (-1.8, .15)}, .1),
        (dict(twist=-.50, lean=.13), (-.62, .16, -2.20), (-1.42, .08, -.35), {"L": (2.3, .33), "R": (-1.8, .16)}, .1),
        (dict(twist=-.10, lean=.05), GL, GR, {"L": (1.9, .25), "R": (-1.8, .21)}, .05),
        (dict(twist=.02, lean=.02), mix(GL, NL, DOWN), mix(GR, NR, DOWN), stance(.35), .02),
        (dict(), NL, NR, NF, 0),
    ],
    # Rear uppercut: knees dip and load, legs drive the fist up a tight vertical arc.
    "uppercut": [
        (dict(twist=.12, lean=.02), mix(NL, GL, UP), mix(NR, GR, UP), stance(.6), .02),
        (dict(twist=.28, lean=.09), GL, mix(GR, UPPER_LOW, .6), {"L": (1.8, .55), "R": (-1.9, .55)}, .07),
        (dict(twist=.34, lean=.13), GL, UPPER_LOW, {"L": (1.8, .80), "R": (-1.9, .80)}, .09),
        (dict(twist=-.02, lean=.06), GL, mix(UPPER_LOW, UPPER_HIGH, .55), {"L": (1.9, .40), "R": (-1.8, .35)}, .05),
        (dict(twist=-.42, lean=-.04), (-.60, .16, -2.20), UPPER_HIGH, {"L": (2.0, .10), "R": (-1.7, .07)}, -.04),
        (dict(twist=-.22, lean=0), GL, mix(UPPER_HIGH, GR, .6), {"L": (1.9, .20), "R": (-1.8, .17)}, .03),
        (dict(twist=.03, lean=.02), mix(GL, NL, DOWN), mix(GR, NR, DOWN), stance(.35), .02),
        (dict(), NL, NR, NF, 0),
    ],
}
# Fast extension into impact, a short hold, unhurried recovery.
DURATIONS = {
    "jab": [.05, .06, .04, .08, .06, .07, .08, .09],
    "cross": [.05, .07, .045, .08, .07, .08, .08, .09],
    "uppercut": [.05, .07, .08, .04, .09, .08, .08, .09],
}
COMMENTS = {
    "jab": "# Jab (tangan depan): guard -> tarik siku -> lurus ke depan + step-in -> kembali ke guard.",
    "cross": "# Cross (tangan belakang): coil -> pinggul-bahu memutar ke depan, berat ke kaki depan.",
    "uppercut": "# Uppercut (tangan belakang): lutut menekuk -> kaki mendorong, kepalan naik vertikal.",
}


def build(name):
    rows = []
    for body, arm_l, arm_r, feet, head in CLIPS[name]:
        p = dict(NEUTRAL)
        p.update(body)
        p["head"] = head
        p["shL"], p["opL"], p["elL"] = arm_l
        p["shR"], p["opR"], p["elR"] = arm_r
        for side, (z, drop) in feet.items():
            if (z, drop) != (0, 0):
                err = solve_leg(p, side, z, drop)
                assert err < .05, f"{name}: {side} foot floor miss {err:.2f}"
        rows.append([p[c] for c in COLS])
    rows[-1] = [NEUTRAL[c] for c in COLS]  # clips end on the rest pose
    return rows


def fmt(v):
    s = f"{v:.3f}".rstrip("0").rstrip(".")
    s = s.replace("0.", ".", 1) if s.startswith("0.") else s.replace("-0.", "-.", 1)
    return "0" if s in ("-0", "", "-") else s


def main():
    text = TARGET.read_text()
    for name in CLIPS:
        rows = build(name)
        assert len(rows) == len(DURATIONS[name]) == 8, name
        body = "\n".join("\t\t[" + ", ".join(fmt(v) for v in r) + "]," for r in rows)
        pat = re.compile(r'(?:\t# (?:Jab|Cross|Uppercut) [^\n]*\n)?\t"%s": \[\n.*?\n\t\],' % name, re.S)
        block = f'\t{COMMENTS[name]}\n\t"{name}": [\n{body}\n\t],'
        text, n = pat.subn(lambda _m: block, text, count=1)
        assert n == 1, f"pose block for {name} not found"
        dur = '\t"%s": [%s],' % (name, ", ".join(fmt(d) for d in DURATIONS[name]))
        text, n = re.subn(r'\t"%s": \[[0-9., ]+\],' % name, lambda _m: dur, text, count=1)
        assert n == 1, f"duration line for {name} not found"
    TARGET.write_text(text)
    print(f"punch clips {list(CLIPS)} -> {TARGET}")


if __name__ == "__main__":
    main()

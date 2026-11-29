"""Tulis ulang animasi jalan & pukul rig prototipe (godot/systems/player/player_rig.tscn) dengan pose yang
lebih jelas: langkah kaki terlihat, lengan tetap menempel di bahu, kepalan mengarah ke arah hadap.
Jalankan dari akar repo: python3 tools/rig/fix_rig_anims.py"""
import re

P = 'godot/systems/player/player_rig.tscn'
R = 'PixelViewport/Rig/'
T5 = [0.0, 0.12, 0.24, 0.36, 0.48]          # jalan: kontak – lewat – kontak – lewat – kontak
TP = [0.0, 0.05, 0.10, 0.18, 0.26]          # pukul: siap – ancang – kena – tahan – kembali

ANIMS = {
    'walk': (0.48, True, [            # samping (barat; timur = dicerminkan). Kaki digeser, tidak diputar:
        # memutar piksel kaki membuat garis tepi pecah jadi serpihan, jadi langkah dibuat dengan geser + angkat.
        ('Torso:position:y', T5, [-17, -18, -17, -18, -17]),
        ('Torso/LegFront:position:x', T5, [1, -1, -3, -1, 1]),
        ('Torso/LegBack:position:x', T5, [-1, 1, 3, 1, -1]),
        ('Torso/LegFront:position:y', T5, [6, 5, 6, 6, 6]),
        ('Torso/LegBack:position:y', T5, [6, 6, 6, 5, 6]),
        ('Torso/LegFront:rotation', [0.0], [0.0]),
        ('Torso/LegBack:rotation', [0.0], [0.0]),
        ('Torso/ArmFront:rotation', T5, [0.35, 0.0, -0.35, 0.0, 0.35]),
        ('Torso/ArmBack:rotation', T5, [-0.35, 0.0, 0.35, 0.0, -0.35]),
    ]),
    'walk_diag': (0.48, True, [       # serong (barat daya / barat laut): pivot dasar kaki x = -3 (belakang) & +4 (depan)
        ('Torso:position:y', T5, [-17, -18, -17, -18, -17]),
        ('Torso/LegFront:position:x', T5, [5, 4, 2, 4, 5]),
        ('Torso/LegBack:position:x', T5, [-4, -3, -1, -3, -4]),
        ('Torso/LegFront:position:y', T5, [6, 4.5, 6, 6.5, 6]),
        ('Torso/LegBack:position:y', T5, [6, 6.5, 6, 4.5, 6]),
        ('Torso/LegFront:rotation', [0.0], [0.0]),
        ('Torso/LegBack:rotation', [0.0], [0.0]),
        ('Torso/ArmFront:rotation', T5, [0.3, 0.0, -0.3, 0.0, 0.3]),
        ('Torso/ArmBack:rotation', T5, [-0.3, 0.0, 0.3, 0.0, -0.3]),
    ]),
    'walk_front': (0.48, True, [      # depan/belakang: kaki bergantian terangkat (memendek), lengan berayun
        ('Torso:position:y', T5, [-17, -18, -17, -18, -17]),
        ('Torso/LegFront:position:y', T5, [6, 4, 6, 6, 6]),
        ('Torso/LegFront:scale:y', T5, [1.0, 0.8, 1.0, 1.0, 1.0]),
        ('Torso/LegBack:position:y', T5, [6, 6, 6, 4, 6]),
        ('Torso/LegBack:scale:y', T5, [1.0, 1.0, 1.0, 0.8, 1.0]),
        ('Torso/LegFront:rotation', [0.0], [0.0]),
        ('Torso/LegBack:rotation', [0.0], [0.0]),
        ('Torso/ArmFront:rotation', T5, [0.22, 0.0, -0.22, 0.0, 0.22]),
        ('Torso/ArmBack:rotation', T5, [-0.22, 0.0, 0.22, 0.0, -0.22]),
        ('Torso/ArmFront:scale:y', T5, [1.0, 1.0, 0.9, 1.0, 1.0]),
        ('Torso/ArmBack:scale:y', T5, [0.9, 1.0, 1.0, 1.0, 0.9]),
    ]),
    'punch_side': (0.26, False, [     # kepalan lurus ke depan (kiri layar)
        ('Torso:rotation', TP, [0.0, 0.06, -0.08, -0.06, 0.0]),
        ('Torso:position:y', TP, [-17, -17.5, -16.5, -16.5, -17]),
        ('Torso/ArmFront:rotation', TP, [0.0, -0.5, 1.5, 1.45, 0.0]),
        ('Torso/ArmBack:rotation', TP, [0.0, 0.15, -0.3, -0.25, 0.0]),
    ]),
    'punch_diag_down': (0.26, False, [  # serong bawah: lengan sisi kiri layar (arah hadap) meninju ke kiri-bawah, di depan badan
        ('Torso:rotation', TP, [0.0, 0.05, -0.07, -0.05, 0.0]),
        ('Torso:position:y', TP, [-17, -17.5, -16.5, -16.5, -17]),
        ('Torso/ArmBack:rotation', TP, [0.0, -0.3, 0.85, 0.8, 0.0]),
        ('Torso/ArmBack:show_behind_parent', [0.0, 0.05, 0.22], [True, False, True], 'discrete'),
        ('Torso/ArmFront:rotation', TP, [0.0, 0.15, -0.25, -0.2, 0.0]),
    ]),
    'punch_diag_up': (0.26, False, [    # serong atas (membelakangi): lengan kiri terangkat ke kiri-atas, digambar di depan badan
        ('Torso:rotation', TP, [0.0, 0.05, -0.07, -0.05, 0.0]),
        ('Torso:position:y', TP, [-17, -17, -18, -18, -17]),
        ('Torso/ArmBack:rotation', TP, [0.0, -0.3, 2.2, 2.1, 0.0]),
        ('Torso/ArmBack:show_behind_parent', [0.0, 0.05, 0.22], [True, False, True], 'discrete'),
        ('Torso/ArmFront:rotation', TP, [0.0, 0.15, -0.25, -0.2, 0.0]),
    ]),
    'punch_front': (0.26, False, [      # ke arah kamera: kepalan maju ke depan perut, lengan memanjang
        ('Torso:position:y', TP, [-17, -17.5, -16, -16, -17]),
        ('Torso/ArmFront:position:y', TP, [-5, -5.5, -4, -4, -5]),
        ('Torso/ArmFront:scale:y', TP, [1.0, 0.9, 1.2, 1.15, 1.0]),
        ('Torso/ArmFront:rotation', TP, [0.0, -0.2, 0.5, 0.45, 0.0]),
        ('Torso/ArmBack:rotation', TP, [0.0, -0.15, 0.2, 0.15, 0.0]),
    ]),
    'punch_back': (0.26, False, [       # membelakangi: lengan kanan terangkat lurus ke depan-atas, sedikit memendek
        ('Torso:position:y', TP, [-17, -16.5, -18, -18, -17]),
        ('Torso/ArmFront:rotation', TP, [0.0, 0.25, -2.5, -2.4, 0.0]),
        ('Torso/ArmFront:scale:y', TP, [1.0, 1.0, 0.9, 0.9, 1.0]),
        ('Torso/ArmBack:rotation', TP, [0.0, 0.1, -0.2, -0.15, 0.0]),
    ]),
}


def fmt(v):
    if isinstance(v, bool):
        return 'true' if v else 'false'
    return repr(float(v))


def block(aid, name, length, loop, tracks):
    out = [f'[sub_resource type="Animation" id="{aid}"]', f'resource_name = "{name}"', f'length = {length}']
    if loop:
        out.append('loop_mode = 1')
    for i, tr in enumerate(tracks):
        path, times, vals = tr[0], tr[1], tr[2]
        upd = 1 if len(tr) > 3 else 0
        out += [f'tracks/{i}/type = "value"', f'tracks/{i}/imported = false', f'tracks/{i}/enabled = true',
                f'tracks/{i}/path = NodePath("{R}{path}")', f'tracks/{i}/interp = {0 if upd else 1}',
                f'tracks/{i}/loop_wrap = true', f'tracks/{i}/keys = {{',
                f'"times": PackedFloat32Array({", ".join(repr(float(t)) for t in times)}),',
                f'"transitions": PackedFloat32Array({", ".join("1" for _ in times)}),',
                f'"update": {upd},', f'"values": [{", ".join(fmt(v) for v in vals)}]', '}']
    return '\n'.join(out) + '\n'


def main():
    s = open(P).read()
    for name, (length, loop, tracks) in ANIMS.items():
        aid = 'Animation_' + name
        m = re.search(r'\[sub_resource type="Animation" id="' + aid + r'"\]\n.*?(?=\n\[)', s, re.S)
        assert m, name
        s = s[:m.start()] + block(aid, name, length, loop, tracks).rstrip('\n') + s[m.end():]
    open(P, 'w').write(s)
    print('ok')


if __name__ == '__main__':
    main()

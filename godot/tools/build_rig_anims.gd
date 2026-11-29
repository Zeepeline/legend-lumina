extends SceneTree
## Bangun ulang animasi jalan & pukul rig prototipe (systems/player/player_rig.tscn) lewat API Animation Godot,
## lalu simpan kembali adegannya. Ubah pose di ANIMS di bawah, bukan di .tscn.
## Jalankan: Godot --headless --path godot --script res://tools/build_rig_anims.gd
##
## Aturan pose: lengan/kaki dianimasikan lewat `pose_angle` (RigLimb memilih gambar RotSprite yang sudah diputar
## tiap 15°); jangan pakai `rotation`/`scale` pada potongan karena memecah piksel. Kaki jalan samping digeser;
## pukulan memakai lengan di sisi arah hadap dan menyalakan show_behind_parent=false selama pukulan agar lengan
## tetap menempel di bahu.

const SCENE_PATH: String = "res://systems/player/player_rig.tscn"
const R: String = "PixelViewport/Rig/"
const T5: Array = [0.0, 0.12, 0.24, 0.36, 0.48]   # jalan: kontak – lewat – kontak – lewat – kontak
const TB: Array = [0.0, 0.06, 0.12, 0.20, 0.28, 0.36]   # pukul: santai – siaga – kena – tahan – tarik – santai
const TU: Array = [0.0, 0.09, 0.17, 0.27, 0.36, 0.44]   # uppercut: santai – merunduk (kepalan rendah) – kena – tahan – tarik – santai
const TR: Array = [0.0, 0.09, 0.18, 0.27, 0.36]   # lari: kontak – melayang – kontak – melayang – kontak
const TI: Array = [0.0, 0.5, 0.6, 1.1, 1.2]   # diam: tarik napas – tahan – buang – tahan
const TH: Array = [0.0, 0.05, 0.20, 0.30]   # kena pukul: diam – terhentak – tahan – pulih
const TD: Array = [0.0, 0.15, 0.35, 0.6, 0.8]   # mati: goyah – berlutut – merosot – diam
const TL: Array = [0.0, 0.06, 0.14, 0.30, 0.40]   # guling: merunduk – menggulung – meluncur – bangkit
const TP: Array = [0.0, 0.12, 0.30, 0.45]
const TS: Array = [0.0, 0.08, 0.12, 0.16, 0.26, 0.34]   # tebas: santai – ancang – tebas – kena – tahan – kembali
const TS3: Array = [0.0, 0.12, 0.17, 0.21, 0.32, 0.42]   # tebasan berat
# Pola serangan senjata (SLYNYRD Pixelblog 56): ancang-ancang DITAHAN → tebas cepat (jejak) → tahan di ujung
# (follow-through) → kembali cepat. Pedang 400 ms (100/50/50/50/100/50), berat 550 ms. Kunci 7:
# santai – ancang – ancang (tahan) – tebas tengah – kena – tahan – santai.
const TS7: Array = [0.0, 0.04, 0.10, 0.175, 0.25, 0.35, 0.40]
const TS37: Array = [0.0, 0.08, 0.20, 0.26, 0.32, 0.47, 0.55]   # ambil barang: jongkok – raih – berdiri

## nama: [panjang, berulang, [[jalur, waktu, nilai, (opsional) "diskrit"], ...]]
var ANIMS: Dictionary = {
	"walk": [0.48, true, [   # samping (barat; timur = dicerminkan)
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:x", T5, [1, -1, -3, -1, 1]],
		["Torso/LegBack:position:x", T5, [-1, 1, 3, 1, -1]],
		["Torso/LegFront:position:y", T5, [6, 5, 6, 6, 6]],
		["Torso/LegBack:position:y", T5, [6, 6, 6, 5, 6]],
		["Torso/LegFront:pose_angle", [0.0], [0.0]],
		["Torso/LegBack:pose_angle", [0.0], [0.0]],
		["Torso/ArmFront:pose_angle", T5, [0.35, 0.0, -0.35, 0.0, 0.35]],
		["Torso/ArmBack:pose_angle", T5, [-0.35, 0.0, 0.35, 0.0, -0.35]],
	]],
	"walk_diag": [0.48, true, [   # serong: pivot dasar kaki x = -3 (belakang) & +4 (depan)
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:x", T5, [5, 4, 2, 4, 5]],
		["Torso/LegBack:position:x", T5, [-4, -3, -1, -3, -4]],
		["Torso/LegFront:position:y", T5, [6, 4.5, 6, 6.5, 6]],
		["Torso/LegBack:position:y", T5, [6, 6.5, 6, 4.5, 6]],
		["Torso/LegFront:pose_angle", [0.0], [0.0]],
		["Torso/LegBack:pose_angle", [0.0], [0.0]],
		# ayun ke depan (kepalan ke kiri) lebih lebar daripada ke belakang supaya lengan tidak mengangkang keluar
		["Torso/ArmFront:pose_angle", T5, [0.3, 0.0, -0.1, 0.0, 0.3]],
		["Torso/ArmBack:pose_angle", T5, [-0.1, 0.0, 0.1, 0.0, -0.1]],   # lengan jauh (di balik badan): nyaris diam
	]],
	"walk_front": [0.48, true, [   # depan/belakang: kaki bergantian terangkat (memendek), lengan berayun
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:y", T5, [6, 4, 6, 6, 6]],
		["Torso/LegBack:position:y", T5, [6, 6, 6, 4, 6]],
		["Torso/LegFront:pose_angle", [0.0], [0.0]],
		["Torso/LegBack:pose_angle", [0.0], [0.0]],
		# tampak depan/belakang: ayunan lengan menuju/menjauhi kamera → cukup naik-turun 1 px bergantian
		# (memutar lengan ke samping membuat kedua lengan mengangkang keluar).
		["Torso/ArmFront:pose_angle", [0.0], [0.0]],
		["Torso/ArmBack:pose_angle", [0.0], [0.0]],
		["Torso/ArmFront:position:y", T5, [-5, -5, -6, -5, -5]],
		["Torso/ArmBack:position:y", T5, [-6, -5, -5, -5, -6]],
	]],
	# ---- pukulan gaya petinju: siaga (kepalan naik di depan dagu) → lengan lurus + badan maju + kaki melangkah →
	# tahan sesaat (titik kena) → tarik kembali ke siaga → santai. Lengan lain tetap menjaga dagu.
	# Lengan bawah ("Forearm") bersudut RELATIF terhadap lengan atas; tekuk ke arah wajah = siaga.
	# Siaga: lengan atas sedikit ke dalam, lengan bawah terlipat hampir tegak (±2,9 rad) → kepalan di depan dagu.
	# Lengan sisi kanan layar menekuk searah jarum jam (+), sisi kiri berlawanan (−).
	"punch_side": [0.36, false, [   # samping (barat): lengan dekat kamera meninju lurus ke kiri
		["Torso:position:x", TB, [0, 1, -2, -2, 0, 0]],
		["Torso:position:y", TB, [-17, -17, -16, -16, -17, -17]],
		["Torso/LegFront:position:x", TB, [-1, -1, -3, -3, -1, -1]],
		["Torso/LegBack:position:x", TB, [1, 1, 2, 2, 1, 1]],
		["Torso/ArmFront:pose_angle", TB, [0.0, -0.3, 1.57, 1.57, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, 0.1, -0.3, -0.3, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],   # kepala memimpin condong ke depan
	]],
	"punch_diag_down": [0.36, false, [   # serong bawah: lengan kiri layar meninju ke kiri-bawah, kanan menjaga dagu
		["Torso:position:x", TB, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TB, [-17, -17.5, -16, -16, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 0.95, 0.95, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.25, 0.25, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],
	]],
	"punch_diag_up": [0.36, false, [   # serong atas (membelakangi): lengan kiri meninju ke kiri-atas
		["Torso:position:x", TB, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TB, [-17, -16.5, -18, -18, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 2.3, 2.3, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.10, 0.22], [true, false, true], "diskrit"],   # saat ditarik kembali ke siaga, kepalan tertutup badan
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],   # kepalan siaga kanan di depan dada → tertutup badan
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],
	]],
	"punch_front": [0.36, false, [   # ke arah kamera: kepalan kanan turun lurus ke depan tengah badan, kiri menjaga dagu
		["Torso:position:y", TB, [-17, -17.5, -15.5, -15.5, -17, -17]],
		["Torso/ArmFront:position:x", TB, [6, 6, 4, 4, 6, 6]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.8, 0.8, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.9, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],   # kepalan kiri di depan badan
		["Torso/Head:position:y", TB, [-9, -9, -8, -8, -9, -9]],   # kepala ikut menunduk ke arah pukulan
	]],
	"punch_back": [0.36, false, [   # membelakangi: lengan kanan meninju lurus ke atas (menjauhi kamera, di balik kepala)
		["Torso:position:y", TB, [-17, -16.5, -18.5, -18.5, -17, -17]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 3.83, 3.83, 0.25, 0.0]],   # 3,83 = −2,45 + 2π: lengan naik lewat sisi dalam (tertutup badan), tidak menyapu ke samping
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],   # membelakangi: kepalan siaga ada di depan dada → tertutup badan
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.9, 0.0]],
	]],
	# ---- lari: badan condong & naik-turun lebih besar, langkah lebar, siku menekuk ±90° dan berayun seperti pelari.
	# Lengan bawah menekuk ke depan: arah hadap kiri = searah jarum jam (+).
	"run": [0.36, true, [   # samping
		["Torso:position:x", [0.0], [-1.0]],
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso/LegFront:position:x", TR, [2, -1, -3, -1, 2]],
		["Torso/LegBack:position:x", TR, [-2, 1, 3, 1, -2]],
		["Torso/LegFront:position:y", TR, [6, 4, 6, 6, 6]],
		["Torso/LegBack:position:y", TR, [6, 6, 6, 4, 6]],
		["Torso/LegFront:pose_angle", TR, [-0.25, 0.0, 0.25, 0.0, -0.25]],
		["Torso/LegBack:pose_angle", TR, [0.25, 0.0, -0.25, 0.0, 0.25]],
		["Torso/ArmFront:pose_angle", TR, [0.6, 0.0, -0.6, 0.0, 0.6]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [1.4]],
		["Torso/ArmBack:pose_angle", TR, [-0.6, 0.0, 0.6, 0.0, -0.6]],
		["Torso/ArmBack/Forearm:pose_angle", [0.0], [1.4]],
	]],
	"run_diag": [0.36, true, [   # serong
		["Torso:position:x", [0.0], [-1.0]],
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso/LegFront:position:x", TR, [6, 4, 1, 4, 6]],
		["Torso/LegBack:position:x", TR, [-5, -3, 0, -3, -5]],
		["Torso/LegFront:position:y", TR, [6, 3.5, 6, 6.5, 6]],
		["Torso/LegBack:position:y", TR, [6, 6.5, 6, 3.5, 6]],
		# lengan bawah hanya sedikit menekuk: kalau terlipat, kepalan menempel di dada (serong bawah) / punggung (serong atas)
		["Torso/ArmFront:pose_angle", TR, [0.35, 0.0, -0.15, 0.0, 0.35]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [0.5]],
		["Torso/ArmBack:pose_angle", TR, [-0.1, 0.0, 0.2, 0.0, -0.1]],
		["Torso/ArmBack/Forearm:pose_angle", [0.0], [0.4]],
	]],
	"run_front": [0.36, true, [   # depan/belakang: kaki terangkat tinggi bergantian, kepalan naik-turun di depan pinggang
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso/LegFront:position:y", TR, [6, 3, 6, 6, 6]],
		["Torso/LegBack:position:y", TR, [6, 6, 6, 3, 6]],
		["Torso/ArmFront:pose_angle", [0.0], [0.0]],
		["Torso/ArmBack:pose_angle", [0.0], [0.0]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [1.0]],
		["Torso/ArmBack/Forearm:pose_angle", [0.0], [-1.0]],
		["Torso/ArmFront:position:y", TR, [-4, -5, -6, -5, -4]],
		["Torso/ArmBack:position:y", TR, [-6, -5, -4, -5, -6]],
	]],
	"run_back": [0.36, true, [   # membelakangi (salinan run_front, lengan kanan di balik badan): kaki terangkat tinggi bergantian, kepalan naik-turun di depan pinggang
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso/LegFront:position:y", TR, [6, 3, 6, 6, 6]],
		["Torso/LegBack:position:y", TR, [6, 6, 6, 3, 6]],
		["Torso/ArmFront:pose_angle", [0.0], [0.0]],
		["Torso/ArmBack:pose_angle", [0.0], [0.0]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [1.0]],
		["Torso/ArmBack/Forearm:pose_angle", [0.0], [-1.0]],
		["Torso/ArmFront:position:y", TR, [-4, -5, -6, -5, -4]],
		["Torso/ArmBack:position:y", TR, [-6, -5, -4, -5, -6]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],   # membelakangi: kepalan di depan badan → tertutup
	]],
	# ---- combo pukulan ke-2 (straight/cross): tangan yang tadi menjaga ganti meninju, badan maju lebih jauh,
	# tangan jab kembali menjaga dagu.
	"punch2_side": [0.36, false, [   # lengan jauh meninju lurus ke kiri, keluar dari depan badan
		["Torso:position:x", TB, [0, 1, -3, -3, 0, 0]],
		["Torso:position:y", TB, [-17, -17, -16, -16, -17, -17]],
		["Torso/LegFront:position:x", TB, [-1, -1, -4, -4, -1, -1]],
		["Torso/LegBack:position:x", TB, [1, 1, 3, 3, 1, 1]],
		["Torso/ArmBack:position:x", TB, [1, 1, -1, -1, 1, 1]],
		["Torso/ArmBack:pose_angle", TB, [0.0, 0.1, 1.57, 1.57, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, -0.3, -0.3, -0.3, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],
	]],
	"punch2_diag_down": [0.36, false, [   # lengan kanan layar menyilang ke kiri-bawah di depan badan
		["Torso:position:x", TB, [0, 1, -2, -2, 0, 0]],
		["Torso:position:y", TB, [-17, -17.5, -16, -16, -17, -17]],
		["Torso/ArmFront:position:x", TB, [6, 6, 2, 2, 6, 6]],   # bahu ikut berputar ke depan
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 1.25, 1.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],
	]],
	"punch2_diag_up": [0.36, false, [   # serong atas: tangan kanan hanya akan menyilang di punggung (tak terlihat),
		# jadi pukulan ke-2 = jab kedua tangan kiri yang lebih jauh & bertenaga (badan maju lebih jauh, bahu berputar)
		["Torso:position:x", TB, [0, 1, -2, -2, 0, 0]],
		["Torso:position:y", TB, [-17, -16.5, -18, -18, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 2.5, 2.5, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.10, 0.22], [true, false, true], "diskrit"],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, 0, -1, -1, 0, 0]],
	]],
	"punch2_front": [0.36, false, [   # kepalan kiri layar turun ke depan tengah badan
		["Torso:position:y", TB, [-17, -17.5, -15.5, -15.5, -17, -17]],
		["Torso/ArmBack:position:x", TB, [-7, -7, -5, -5, -7, -7]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.8, -0.8, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:y", TB, [-9, -9, -8, -8, -9, -9]],   # kepala ikut menunduk ke arah pukulan
	]],
	"punch2_back": [0.36, false, [   # lengan kiri layar naik lurus ke atas lewat sisi dalam
		["Torso:position:y", TB, [-17, -16.5, -18.5, -18.5, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -3.83, -3.83, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
	]],
	# ---- combo pukulan ke-3 (uppercut, penutup): merunduk dengan kepalan rendah → badan naik sambil kepalan
	# melesat ke atas di depan wajah (siku di bawah, bentuk L) → tahan → kembali.
	"punch3_side": [0.44, false, [
		["Torso:position:x", TU, [0, 1, -2, -2, 0, 0]],
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/LegFront:position:x", TU, [-1, -1, -3, -3, -1, -1]],
		["Torso/LegFront:position:y", TU, [6, 6, 6, 6, 6, 6]],
		["Torso/ArmFront:pose_angle", TU, [0.0, -0.3, 1.2, 1.2, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 1.8, 1.6, 1.6, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TU, [0.0, 0.1, -0.3, -0.3, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1, -1, -1, 0, 0]],
	]],
	"punch3_diag_down": [0.44, false, [
		["Torso:position:x", TU, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 0.7, 0.7, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 2.0, 2.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1, -1, -1, 0, 0]],
	]],
	"punch3_diag_up": [0.44, false, [
		["Torso:position:x", TU, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.14, 0.33], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 1.6, 1.6, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 1.4, 1.4, -2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1, -1, -1, 0, 0]],
	]],
	"punch3_front": [0.44, false, [   # kepalan kanan dari bawah naik ke samping dagu
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmFront:position:x", TU, [6, 6, 5, 5, 6, 6]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.4, 0.2, 0.2, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 0.6, 2.75, 2.75, 2.8, 0.0]],   # kepalan berhenti di samping dagu, wajah tetap terlihat
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
		["Torso/Head:position:y", TU, [-9, -9, -8, -8, -9, -9]],   # kepala ikut menunduk ke arah pukulan
	]],
	"punch3_back": [0.44, false, [   # siku keluar ke kanan, kepalan naik di samping kepala
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.3, -1.2, -1.2, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 1.5, -1.9, -1.9, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
	]],
	# ---- animasi dasar lain --------------------------------------------------------------------------------
	"idle": [1.2, true, [   # bernapas: hanya bahu turun 1 px saat buang napas (kepala ikut turun terlihat seperti mengangguk)
		["Torso:position:y", [0.0], [-17.0]],
		["Torso/ArmFront:position:y", TI, [-5, -5, -4, -4, -5]],
		["Torso/ArmBack:position:y", TI, [-5, -5, -4, -4, -5]],
		["Torso/ArmFront/Forearm:pose_angle", TI, [0.1, 0.1, 0.15, 0.15, 0.1]],
		["Torso/ArmBack/Forearm:pose_angle", TI, [0.1, 0.1, 0.15, 0.15, 0.1]],
	]],
	"hurt": [0.30, false, [   # samping/serong: terhentak ke belakang, kepala tertinggal, lengan terlempar
		["Torso:position:x", TH, [0, 2, 2, 0]],
		["Torso:position:y", TH, [-17, -16, -16, -17]],
		["Torso/Head:position:x", TH, [0, 1, 1, 0]],
		["Torso/LegFront:pose_angle", TH, [0.0, -0.25, -0.25, 0.0]],
		["Torso/LegBack:pose_angle", TH, [0.0, -0.45, -0.45, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TH, [0.0, 0.2, 0.2, 0.0]],
		["Torso/ArmFront:pose_angle", TH, [0.0, -0.7, -0.7, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TH, [0.0, 0.8, 0.8, 0.0]],
		["Torso/ArmBack:pose_angle", TH, [0.0, -0.9, -0.9, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TH, [0.0, 0.6, 0.6, 0.0]],
	]],
	"hurt_front": [0.30, false, [   # depan/belakang: tersentak mundur, kedua lengan sedikit terbuka (setengah, bukan huruf T)
		["Torso:position:y", TH, [-17, -18, -18, -17]],
		["Torso/Head:position:y", TH, [-9, -9, -9, -9]],   # kepala tidak boleh naik relatif ke badan (leher bercelah)
		["Torso/ArmFront:pose_angle", TH, [0.0, -0.25, -0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TH, [0.0, -0.3, -0.3, 0.0]],
		["Torso/ArmBack:pose_angle", TH, [0.0, 0.25, 0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TH, [0.0, 0.3, 0.3, 0.0]],
		["Torso/LegFront:position:y", TH, [6, 5, 5, 6]],
	]],
	"die": [0.8, false, [   # samping/serong: goyah → berlutut → merosot ke depan
		["Torso:position:x", TD, [0, 1, 0, -1, -1]],
		["Torso:position:y", TD, [-17, -16, -12, -11, -11]],
		["Torso/Head:position:x", TD, [0, 1, -1, -2, -2]],
		["Torso/Head:position:y", TD, [-9, -9, -8, -7, -7]],
		# berlutut: betis dilipat ke balik paha (sepatu asli pendek → kalau diputar terlihat kusut)
		["Torso/LegFront:pose_angle", TD, [0.0, 0.2, 0.35, 0.35, 0.35]],
		["Torso/LegBack:pose_angle", TD, [0.0, -0.1, 0.2, 0.2, 0.2]],
		["Torso/LegFront/Shin:pose_angle", TD, [0.0, 0.0, 3.14, 3.14, 3.14]],
		["Torso/LegBack/Shin:pose_angle", TD, [0.0, 0.0, 3.14, 3.14, 3.14]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0, 0.2], [false, true], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0, 0.2], [false, true], "diskrit"],
		["Torso/ArmFront:pose_angle", TD, [0.0, -0.4, 0.2, 0.15, 0.15]],   # lengan lunglai menggantung
		["Torso/ArmFront/Forearm:pose_angle", TD, [0.0, 0.5, 0.1, 0.0, 0.0]],
		["Torso/ArmBack:pose_angle", TD, [0.0, -0.5, 0.1, 0.1, 0.1]],
	]],
	"die_front": [0.8, false, [   # depan/belakang: berlutut (betis terlipat di balik paha) → kepala & bahu merosot
		["Torso:position:y", TD, [-17, -16, -12, -10, -10]],
		["Torso/Head:position:y", TD, [-9, -9, -8, -7, -7]],
		["Torso/LegFront/Shin:pose_angle", TD, [0.0, 0.0, 3.14, 3.14, 3.14]],
		["Torso/LegBack/Shin:pose_angle", TD, [0.0, 0.0, 3.14, 3.14, 3.14]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0, 0.2], [false, true], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0, 0.2], [false, true], "diskrit"],
		["Torso/ArmFront:position:y", TD, [-5, -5, -4, -3, -3]],
		["Torso/ArmBack:position:y", TD, [-5, -5, -4, -3, -3]],
		["Torso/ArmFront:pose_angle", TD, [0.0, -0.3, 0.1, 0.15, 0.15]],
		["Torso/ArmBack:pose_angle", TD, [0.0, 0.3, -0.1, -0.15, -0.15]],
	]],
	"roll": [0.40, false, [   # samping/serong: merunduk lalu menggulung jadi bola rendah, meluncur, bangkit
		["Torso:position:x", TL, [0, -1, -2, -2, 0]],
		["Torso:position:y", TL, [-17, -14, -11, -11, -17]],
		["Torso/Head:position:x", TL, [0, -1, -2, -2, 0]],
		["Torso/Head:position:y", TL, [-9, -8, -6, -6, -9]],
		["Torso/LegFront:pose_angle", TL, [0.0, 0.7, 1.5, 1.5, 0.0]],
		["Torso/LegFront/Shin:pose_angle", TL, [0.0, -1.2, -2.6, -2.6, 0.0]],
		["Torso/LegBack:pose_angle", TL, [0.0, 0.4, 1.2, 1.2, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TL, [0.0, -1.0, -2.6, -2.6, 0.0]],
		["Torso/ArmFront:pose_angle", TL, [0.0, 0.6, 1.0, 1.0, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TL, [0.0, 1.0, 1.6, 1.6, 0.0]],
		["Torso/ArmBack:pose_angle", TL, [0.0, 0.2, 0.3, 0.3, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TL, [0.0, 0.8, 1.2, 1.2, 0.0]],
	]],
	"roll_up": [0.40, false, [   # serong atas (salinan roll, tangan kanan di balik badan): merunduk lalu menggulung jadi bola rendah, meluncur, bangkit
		["Torso:position:x", TL, [0, -1, -2, -2, 0]],
		["Torso:position:y", TL, [-17, -14, -11, -11, -17]],
		["Torso/Head:position:x", TL, [0, -1, -2, -2, 0]],
		["Torso/Head:position:y", TL, [-9, -8, -6, -6, -9]],
		["Torso/LegFront:pose_angle", TL, [0.0, 0.7, 1.5, 1.5, 0.0]],
		["Torso/LegFront/Shin:pose_angle", TL, [0.0, -1.2, -2.6, -2.6, 0.0]],
		["Torso/LegBack:pose_angle", TL, [0.0, 0.4, 1.2, 1.2, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TL, [0.0, -1.0, -2.6, -2.6, 0.0]],
		["Torso/ArmFront:pose_angle", TL, [0.0, 0.6, 1.0, 1.0, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TL, [0.0, 1.0, 1.6, 1.6, 0.0]],
		["Torso/ArmBack:pose_angle", TL, [0.0, 0.2, 0.3, 0.3, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TL, [0.0, 0.8, 1.2, 1.2, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],   # serong atas: tangan kanan di depan badan → tertutup
	]],
	"roll_front": [0.40, false, [   # depan/belakang: jongkok rendah (betis terlipat), lengan memeluk lutut
		["Torso:position:y", TL, [-17, -14, -11, -11, -17]],
		["Torso/Head:position:y", TL, [-9, -8, -7, -7, -9]],
		["Torso/LegFront/Shin:pose_angle", TL, [0.0, 1.6, 3.14, 3.14, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TL, [0.0, -1.6, -3.14, -3.14, 0.0]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0, 0.08, 0.34], [false, true, false], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0, 0.08, 0.34], [false, true, false], "diskrit"],
		["Torso/ArmFront:position:y", TL, [-5, -4, -3, -3, -5]],
		["Torso/ArmBack:position:y", TL, [-5, -4, -3, -3, -5]],
		["Torso/ArmFront/Forearm:pose_angle", TL, [0.0, 1.2, 1.6, 1.6, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TL, [0.0, -1.2, -1.6, -1.6, 0.0]],
	]],
	"roll_back": [0.40, false, [   # membelakangi (salinan roll_front, lengan kanan di balik badan): jongkok rendah (betis terlipat), lengan memeluk lutut
		["Torso:position:y", TL, [-17, -14, -11, -11, -17]],
		["Torso/Head:position:y", TL, [-9, -8, -7, -7, -9]],
		["Torso/LegFront/Shin:pose_angle", TL, [0.0, 1.6, 3.14, 3.14, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TL, [0.0, -1.6, -3.14, -3.14, 0.0]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0, 0.08, 0.34], [false, true, false], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0, 0.08, 0.34], [false, true, false], "diskrit"],
		["Torso/ArmFront:position:y", TL, [-5, -4, -3, -3, -5]],
		["Torso/ArmBack:position:y", TL, [-5, -4, -3, -3, -5]],
		["Torso/ArmFront/Forearm:pose_angle", TL, [0.0, 1.2, 1.6, 1.6, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TL, [0.0, -1.2, -1.6, -1.6, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],   # membelakangi: kepalan di depan badan → tertutup
	]],
	"pickup": [0.45, false, [   # samping/serong: jongkok satu lutut, tangan depan meraih tanah, berdiri lagi
		["Torso:position:x", TP, [0, -1, -1, 0]],
		["Torso:position:y", TP, [-17, -13, -13, -17]],
		["Torso/Head:position:x", TP, [0, -1, -1, 0]],
		["Torso/Head:position:y", TP, [-9, -8, -8, -9]],
		["Torso/LegFront:pose_angle", TP, [0.0, 1.2, 1.2, 0.0]],
		["Torso/LegFront/Shin:pose_angle", TP, [0.0, -1.5, -1.5, 0.0]],
		["Torso/LegBack:pose_angle", TP, [0.0, -0.2, -0.2, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TP, [0.0, -1.6, -1.6, 0.0]],
		["Torso/ArmFront:pose_angle", TP, [0.0, 0.7, 0.7, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TP, [0.0, 0.2, 0.2, 0.0]],
	]],
	"pickup_up": [0.45, false, [   # serong atas (salinan pickup, tangan kanan di balik badan): jongkok satu lutut, tangan depan meraih tanah, berdiri lagi
		["Torso:position:x", TP, [0, -1, -1, 0]],
		["Torso:position:y", TP, [-17, -13, -13, -17]],
		["Torso/Head:position:x", TP, [0, -1, -1, 0]],
		["Torso/Head:position:y", TP, [-9, -8, -8, -9]],
		["Torso/LegFront:pose_angle", TP, [0.0, 1.2, 1.2, 0.0]],
		["Torso/LegFront/Shin:pose_angle", TP, [0.0, -1.5, -1.5, 0.0]],
		["Torso/LegBack:pose_angle", TP, [0.0, -0.2, -0.2, 0.0]],
		["Torso/LegBack/Shin:pose_angle", TP, [0.0, -1.6, -1.6, 0.0]],
		["Torso/ArmFront:pose_angle", TP, [0.0, 0.7, 0.7, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TP, [0.0, 0.2, 0.2, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],   # serong atas: tangan kanan di depan badan → tertutup
	]],
	"pickup_front": [0.45, false, [   # depan/belakang: berlutut satu kaki, tangan kanan turun ke tanah
		["Torso:position:y", TP, [-17, -12, -12, -17]],
		["Torso/Head:position:y", TP, [-9, -8, -8, -9]],
		["Torso/LegFront/Shin:pose_angle", TP, [0.0, 3.14, 3.14, 0.0]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0, 0.05, 0.40], [false, true, false], "diskrit"],
		["Torso/LegBack:position:y", TP, [6, 1, 1, 6]],
		["Torso/LegBack/Shin:pose_angle", TP, [0.0, 0.0, 0.0, 0.0]],
		["Torso/ArmFront:pose_angle", TP, [0.0, 0.15, 0.15, 0.0]],
		["Torso/ArmFront:position:y", TP, [-5, -2, -2, -5]],
	]],
	# ---- pedang (prototipe): 3 tebasan per arah. Senjata = Torso/ArmFront/Forearm/Weapon (RigWeapon); pose_angle PI =
	# bilah melanjutkan lengan. slash = tebas ke bawah melewati atas kepala, slash2 = tebasan naik/menyapu,
	# slash3 = tebasan/tusukan berat (lebih lama). Kunci: santai – ancang-ancang – tebas – kena – tahan – kembali.
	# ---- duduk (kusir gerobak / bangku): pinggul turun 5 px (titik tanah rig tetap = 6 px di bawah pinggul,
	# HorseCart menaruh pinggul di bangku), paha mendatar ke depan, betis menggantung, kedua tangan memegang tali
	# kekang di depan perut. Tampak depan/belakang: betis dilipat di balik paha (paha menghadap kamera tak bisa
	# diputar); serong atas: tangan di depan badan → tertutup badan (lengan kanan di balik badan).
	"sit": [1.2, true, [
		["Torso:position:y", [0.0], [-12]],
		["Torso/LegFront:pose_angle", [0.0], [1.45]],
		["Torso/LegFront/Shin:pose_angle", [0.0], [-1.45]],
		["Torso/LegBack:pose_angle", [0.0], [1.45]],
		["Torso/LegBack/Shin:pose_angle", [0.0], [-1.45]],
		["Torso/ArmFront:pose_angle", [0.0], [0.2]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [1.3]],
		["Torso/ArmBack:pose_angle", [0.0], [0.15]],
		["Torso/ArmBack/Forearm:pose_angle", [0.0], [1.3]],
	]],
	"sit_up": [1.2, true, [
		["Torso:position:y", [0.0], [-12]],
		["Torso/LegFront:pose_angle", [0.0], [1.45]],
		["Torso/LegFront/Shin:pose_angle", [0.0], [-1.45]],
		["Torso/LegBack:pose_angle", [0.0], [1.45]],
		["Torso/LegBack/Shin:pose_angle", [0.0], [-1.45]],
		["Torso/ArmFront:pose_angle", [0.0], [0.45]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0], [0.6]],
		["Torso/ArmBack:pose_angle", [0.0], [0.3]],
		["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"],
	]],
	"sit_front": [1.2, true, [
		["Torso:position:y", [0.0], [-12]],
		["Torso/LegFront/Shin:pose_angle", [0.0], [3.14]],
		["Torso/LegBack/Shin:pose_angle", [0.0], [3.14]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/ArmFront:position:y", [0.0], [-6]],
		["Torso/ArmBack:position:y", [0.0], [-6]],
	]],
	"slash_side": [0.4, false, [
		["Torso:position:x", TS7, [0, 1, 1, -1, -2, -2, 0]],
		["Torso:position:y", TS7, [-17, -17.5, -17.5, -16.5, -15, -15, -17]],   # ancang-ancang tegak → menebas sambil merunduk
		["Torso/LegFront:position:x", TS7, [-1, 0, 0, -3, -4, -4, -1]],
		["Torso/LegBack:position:x", TS7, [1, 1, 1, 2, 3, 3, 1]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.6, -2.6, -3.9, -5.3, -5.3, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.4, 0.4, 0.2, 0, 0, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.3, -0.3, 0.3, 0.3, 0.3, 0]],
		["Torso/Head:position:x", TS7, [0, 0, 0, -1, -1, -1, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 3.14, 3.14, 3.14, 3.14, 3.14, 3.64]],
	]],
	"slash2_side": [0.4, false, [
		["Torso:position:x", TS7, [0, 0, 0, -1, -2, -2, 0]],
		["Torso:position:y", TS7, [-17, -16, -16, -17, -18, -18, -17]],
		["Torso/LegFront:position:x", TS7, [-1, -1, -1, -3, -3, -1, -1]],
		["Torso/LegBack:position:x", TS7, [1, 1, 1, 2, 2, 1, 1]],
		["Torso/ArmFront:pose_angle", TS7, [0, 0.5, 0.5, 1.6, 2.5, 2.5, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0, 0, 0, 0.3, 0.3, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, 0.3, 0.3, -0.2, -0.3, -0.3, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 3.14, 3.14, 3.14, 3.14, 3.14, 3.64]],
	]],
	"slash3_side": [0.55, false, [   # samping: tebasan berat dari atas kepala (tusukan menyapu bawah → jejak bergelombang)
		["Torso:position:x", TS37, [0, 2, 2, -1, -3, -3, 0]],
		["Torso:position:y", TS37, [-17, -18, -18, -16, -14.5, -14.5, -17]],
		["Torso/LegFront:position:x", TS37, [-1, 0, 0, -3, -4, -4, -1]],
		["Torso/LegBack:position:x", TS37, [1, 2, 2, 3, 3, 3, 1]],
		["Torso/ArmFront:pose_angle", TS37, [0, -2.9, -2.9, -4.2, -5.4, -5.4, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS37, [0, 0.5, 0.5, 0.2, 0, 0, 0]],
		["Torso/ArmBack:pose_angle", TS37, [0, 0.3, 0.3, -0.4, -0.5, -0.5, 0]],
		["Torso/Head:position:x", TS37, [0, 1, 1, -1, -1, -1, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS37, [3.64, 3.14, 3.14, 3.14, 3.14, 3.14, 3.64]],
	]],
	"slash_front": [0.4, false, [
		["Torso:position:y", TS7, [-17, -18, -18, -16.5, -15.5, -15.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -3, -3, -4.5, -5.9, -5.9, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.3, 0.3, 0, 0, 0, 0]],
		["Torso/Head:position:y", TS7, [-9, -9, -9, -9, -8, -8, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"slash2_front": [0.4, false, [
		["Torso:position:y", TS7, [-17, -17, -17, -16.5, -16.5, -16.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -1.3, -1.3, 0, 1.3, 1.3, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, -0.3, -0.3, 0, 0.2, 0.2, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"slash3_front": [0.55, false, [
		["Torso:position:y", TS37, [-17, -18, -18, -18, -15, -15, -17]],
		["Torso/ArmFront:pose_angle", TS37, [0, -3, -3, -3, -6.08, -6.08, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS37, [0, 0.3, 0.3, 0.3, 0, 0, 0]],
		["Torso/Head:position:y", TS37, [-9, -9, -9, -9, -8, -8, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS37, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"slash_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -18, -18, -17, -16, -16, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.4, -2.4, -3.14, -4.4, -4.4, -6.28]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.194, 0.375], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 3.14, 3.14, 3.14, 3.14, 3.14, 2.84]],
	]],
	"slash2_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -17, -17, -16.5, -16.5, -16.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -1.3, -1.3, 0, 1.3, 1.3, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.138, 0.375], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 3.14, 3.14, 3.14, 3.14, 3.14, 2.84]],
	]],
	"slash3_back": [0.55, false, [
		["Torso:position:y", TS37, [-17, -18.5, -18.5, -18.5, -15.5, -15.5, -17]],
		["Torso/ArmFront:pose_angle", TS37, [0, -2.6, -2.6, -3, -4.6, -4.6, -6.28]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.275, 0.518], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS37, [2.84, 3.14, 3.14, 3.14, 3.14, 3.14, 2.84]],
	]],
	"slash_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 1, 1, -1, -1, -1, 0]],
		["Torso:position:y", TS7, [-17, -17.5, -17.5, -16.5, -15, -15, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.8, -2.8, -3.6, -5.4, -5.4, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.3, 0.3, 0.1, 0, 0, 0]],
		["Torso/Head:position:x", TS7, [0, 0, 0, -1, -1, -1, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"slash2_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 0, 0, -1, -1, -1, 0]],
		["Torso:position:y", TS7, [-17, -17, -17, -16.5, -16.5, -16.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -1, -1, 0.3, 1.5, 1.5, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, -0.2, -0.2, 0, 0.2, 0.2, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"slash3_diag_down": [0.55, false, [
		["Torso:position:x", TS37, [0, 1, 1, -1, -2, -2, 0]],
		["Torso:position:y", TS37, [-17, -16.5, -16.5, -16, -15.5, -15.5, -17]],
		["Torso/ArmFront:pose_angle", TS37, [0, -1.4, -1.4, -1.4, 1.2, 1.2, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS37, [0, 0.5, 0.5, 0.5, 0, 0, 0]],
		["Torso/Head:position:x", TS37, [0, 1, 1, -1, -1, -1, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS37, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"slash_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 1, 1, -1, -1, -1, 0]],
		["Torso:position:y", TS7, [-17, -18, -18, -17, -16.5, -16.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.6, -2.6, -3.4, -4.4, -4.4, -6.28]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.194, 0.375], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"slash2_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 0, 0, -1, -1, -1, 0]],
		["Torso:position:y", TS7, [-17, -17, -17, -16.5, -16.5, -16.5, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, -1, -1, 0.6, 1.8, 1.8, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.138, 0.375], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"slash3_diag_up": [0.55, false, [
		["Torso:position:x", TS37, [0, 1, 1, -1, -2, -2, 0]],
		["Torso:position:y", TS37, [-17, -18.5, -18.5, -18.5, -16, -16, -17]],
		["Torso/ArmFront:pose_angle", TS37, [0, -2.6, -2.6, -3, -4.6, -4.6, -6.28]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.275, 0.518], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS37, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
}


func _init() -> void:
	var packed: PackedScene = ResourceLoader.load(SCENE_PATH) as PackedScene
	var root_node: Node = packed.instantiate()
	var ap: AnimationPlayer = root_node.get_node("AnimationPlayer") as AnimationPlayer
	var lib: AnimationLibrary = ap.get_animation_library(&"")
	for anim_name: String in ANIMS.keys():
		var spec: Array = ANIMS[anim_name]
		lib.add_animation(StringName(anim_name), _build(anim_name, float(spec[0]), bool(spec[1]), spec[2] as Array))
	var out: PackedScene = PackedScene.new()
	var err: Error = out.pack(root_node)
	if err == OK:
		err = ResourceSaver.save(out, SCENE_PATH)
	print_rich("build_rig_anims: %s (%d animasi)" % ["ok" if err == OK else error_string(err), ANIMS.size()])
	root_node.free()
	quit(0 if err == OK else 1)


func _build(anim_name: String, length: float, looped: bool, tracks: Array) -> Animation:
	var a: Animation = Animation.new()
	a.resource_name = anim_name
	a.length = length
	a.loop_mode = Animation.LOOP_LINEAR if looped else Animation.LOOP_NONE
	for tr: Array in tracks:
		var ti: int = a.add_track(Animation.TYPE_VALUE)
		var path: String = String(tr[0])
		# jalur diawali "." = properti node pemain itu sendiri (mis. ".:body_turn"), selain itu relatif ke Rig
		a.track_set_path(ti, NodePath(path if path.begins_with(".") else R + path))
		var discrete: bool = tr.size() > 3
		a.value_track_set_update_mode(ti, Animation.UPDATE_DISCRETE if discrete else Animation.UPDATE_CONTINUOUS)
		a.track_set_interpolation_type(ti, Animation.INTERPOLATION_NEAREST if discrete else Animation.INTERPOLATION_LINEAR)
		var times: Array = tr[1]
		var vals: Array = tr[2]
		for k: int in times.size():
			var v: Variant = vals[k]
			if v is int:
				v = float(v)
			a.track_insert_key(ti, float(times[k]), v)
	return a

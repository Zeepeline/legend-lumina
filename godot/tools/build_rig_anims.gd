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
	]],
	"punch_diag_down": [0.36, false, [   # serong bawah: lengan kiri layar meninju ke kiri-bawah, kanan menjaga dagu
		["Torso:position:x", TB, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TB, [-17, -17.5, -16, -16, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 0.95, 0.95, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.25, 0.25, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
	]],
	"punch_diag_up": [0.36, false, [   # serong atas (membelakangi): lengan kiri meninju ke kiri-atas
		["Torso:position:x", TB, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TB, [-17, -16.5, -18, -18, -17, -17]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 2.3, 2.3, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],   # kepalan siaga kanan di depan dada → tertutup badan
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
	]],
	"punch_front": [0.36, false, [   # ke arah kamera: kepalan kanan turun lurus ke depan tengah badan, kiri menjaga dagu
		["Torso:position:y", TB, [-17, -17.5, -15.5, -15.5, -17, -17]],
		["Torso/ArmFront:position:x", TB, [6, 6, 4, 4, 6, 6]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.8, 0.8, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.9, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],   # kepalan kiri di depan badan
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
	]],
	"punch2_diag_up": [0.36, false, [   # lengan kanan layar meninju ke kiri-atas lewat balik badan
		["Torso:position:x", TB, [0, 1, -2, -2, 0, 0]],
		["Torso:position:y", TB, [-17, -16.5, -18, -18, -17, -17]],
		# kepalan siaga tertutup badan; saat meninju lengan menyilang ke kiri-atas di depan badan, di bawah kepala
		["Torso/ArmFront:show_behind_parent", [0.0, 0.10, 0.22, 0.34], [true, false, true, false], "diskrit"],
		["Torso/Head:z_index", [0.0, 0.34], [1, 0], "diskrit"],   # kepala di atas lengan yang menyilang
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 2.5, 2.5, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
	]],
	"punch2_front": [0.36, false, [   # kepalan kiri layar turun ke depan tengah badan
		["Torso:position:y", TB, [-17, -17.5, -15.5, -15.5, -17, -17]],
		["Torso/ArmBack:position:x", TB, [-7, -7, -5, -5, -7, -7]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.8, -0.8, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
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
	]],
	"punch3_diag_down": [0.44, false, [
		["Torso:position:x", TU, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 0.7, 0.7, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 2.0, 2.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
	]],
	"punch3_diag_up": [0.44, false, [
		["Torso:position:x", TU, [0, 1, -1, -1, 0, 0]],
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 1.6, 1.6, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 1.4, 1.4, -2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
	]],
	"punch3_front": [0.44, false, [   # kepalan kanan dari bawah naik ke depan dagu
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmFront:position:x", TU, [6, 6, 5, 5, 6, 6]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.4, 0.6, 0.6, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 0.6, 2.4, 2.4, 2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
	]],
	"punch3_back": [0.44, false, [   # siku keluar ke kanan, kepalan naik di samping kepala
		["Torso:position:y", TU, [-17, -15.5, -19, -19, -17, -17]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.3, -1.2, -1.2, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 1.5, -1.9, -1.9, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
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
		a.track_set_path(ti, NodePath(R + String(tr[0])))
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

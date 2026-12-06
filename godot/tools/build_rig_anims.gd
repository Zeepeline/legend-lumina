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
const TR: Array = [0.0, 0.12, 0.24, 0.36, 0.48]   # lari: kontak – melayang – kontak – melayang – kontak (0.48s terbaca jelas)
const TI: Array = [0.0, 0.5, 0.6, 1.1, 1.2]   # diam: tarik napas – tahan – buang – tahan
const TT: Array = [0.0, 0.25, 0.50, 0.75, 1.0]   # mengobrol: gestur tangan + angguk ringan
const TH: Array = [0.0, 0.05, 0.20, 0.30]   # kena pukul: diam – terhentak – tahan – pulih
const TD: Array = [0.0, 0.15, 0.35, 0.6, 0.8]   # mati: goyah – berlutut – merosot – diam
const TL: Array = [0.0, 0.06, 0.14, 0.30, 0.40]   # guling: merunduk – menggulung – meluncur – bangkit
const TP: Array = [0.0, 0.12, 0.30, 0.45]
const TCAST: Array = [0.0, 0.07, 0.24, 0.36]   # merapal sihir: siaga – ulur tangan salurkan mana – lepas – kembali
const TS: Array = [0.0, 0.08, 0.12, 0.16, 0.26, 0.34]   # tebas: santai – ancang – tebas – kena – tahan – kembali
const TS3: Array = [0.0, 0.12, 0.17, 0.21, 0.32, 0.42]   # tebasan berat
# Pola serangan senjata (SLYNYRD Pixelblog 56): ancang-ancang DITAHAN → tebas cepat (jejak) → tahan di ujung
# (follow-through) → kembali cepat. Pedang 400 ms (100/50/50/50/100/50), berat 550 ms. Kunci 7:
# santai – ancang – ancang (tahan) – tebas tengah – kena – tahan – santai.
const TS7: Array = [0.0, 0.04, 0.10, 0.16, 0.22, 0.34, 0.40]
const TS38: Array = [0.0, 0.08, 0.20, 0.25, 0.31, 0.36, 0.46, 0.55]   # tebasan berat + 1 frame pantul (rebound)
const TC: Array = [0.0, 0.04, 0.10, 0.18, 0.26, 0.34]   # charge spin 360°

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
	"punch_side": [0.36, false, [   # samping (barat): lengan dekat kamera meninju lurus ke kiri + badan condong/memutar
		["Torso:position:x", TB, [0, 1.5, -3.5, -3.5, -0.5, 0]],
		["Torso:position:y", TB, [-17, -15.8, -15.2, -15.4, -16.8, -17]],
		["Torso:rotation", TB, [0.0, 0.08, -0.11, -0.10, 0.02, 0.0]],
		["Torso/LegFront:position:x", TB, [-1, -1, -3.5, -3.5, -1, -1]],
		["Torso/LegBack:position:x", TB, [1, 1, 2.5, 2.5, 1, 1]],
		["Torso/ArmFront:position:x", TB, [-1, 0.5, -3.0, -3.0, -1, -1]],
		["Torso/ArmFront:pose_angle", TB, [0.0, -0.35, 1.57, 1.57, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:position:x", TB, [1, 1, 2.5, 2.5, 1, 1]],
		["Torso/ArmBack:pose_angle", TB, [0.0, 0.15, -0.4, -0.4, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 1.0, -2.0, -2.0, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.2, -8.0, -8.0, -8.8, -9]],
	]],
	"punch_diag_down": [0.36, false, [   # serong bawah: lengan kiri layar meninju + bobbing badan
		["Torso:position:x", TB, [0, 1.2, -2.5, -2.5, -0.5, 0]],
		["Torso:position:y", TB, [-17, -16.0, -15.2, -15.4, -16.8, -17]],
		["Torso:rotation", TB, [0.0, 0.07, -0.10, -0.09, 0.02, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 0.95, 0.95, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.25, 0.25, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0.8, -1.8, -1.8, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.2, -8.0, -8.0, -8.8, -9]],
	]],
	"punch_diag_up": [0.36, false, [   # serong atas (membelakangi): lengan kiri meninju + badan condong maju
		["Torso:position:x", TB, [0, 1.2, -2.5, -2.5, -0.5, 0]],
		["Torso:position:y", TB, [-17, -15.8, -18.2, -18.0, -17, -17]],
		["Torso:rotation", TB, [0.0, 0.07, -0.09, -0.08, 0.02, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 2.3, 2.3, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.10, 0.22], [true, false, true], "diskrit"],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0.8, -1.8, -1.8, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.4, -8.2, -8.2, -8.8, -9]],
	]],
	"punch_front": [0.36, false, [   # ke arah kamera: bahu memutar + kepala menunduk mengikuti pukulan
		["Torso:position:x", TB, [0, 1.0, -1.5, -1.5, 0, 0]],
		["Torso:position:y", TB, [-17, -16.0, -14.8, -15.0, -16.8, -17]],
		["Torso:rotation", TB, [0.0, 0.06, -0.09, -0.08, 0.0, 0.0]],
		["Torso/ArmFront:position:x", TB, [6, 6.5, 3.5, 3.5, 6, 6]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.8, 0.8, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.35, -0.35, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.9, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/Head:position:x", TB, [0, 0.6, -1.0, -1.0, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.4, -7.8, -7.8, -8.8, -9]],
	]],
	"punch_back": [0.36, false, [   # membelakangi: bahu memutar & badan melonjak ke atas
		["Torso:position:x", TB, [0, 1.0, -1.2, -1.2, 0, 0]],
		["Torso:position:y", TB, [-17, -15.8, -18.8, -18.6, -17, -17]],
		["Torso:rotation", TB, [0.0, 0.06, -0.08, -0.07, 0.0, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 3.83, 3.83, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.9, 0.0]],
		["Torso/Head:position:x", TB, [0, 0.5, -1.0, -1.0, 0, 0]],
	]],
	# ---- lari sprint atletik (referensi 1XUi3PILufA): badan condong tajam, kaki belakang mendorong lurus panjang,
	# kaki depan lutut naik & betis tegak siap menapak, siku belakang menyikut tinggi ke belakang.
	"run": [0.48, true, [   # samping: wide scissor-stride sprint (kaki depan menjangkau maju, kaki belakang mendorong lurus jauh)
		["Torso:position:x", TR, [-2.0, -2.5, -2.0, -2.5, -2.0]],
		["Torso:position:y", TR, [-15.8, -18.8, -15.8, -18.8, -15.8]],
		["Torso:rotation", TR, [-0.22, -0.26, -0.22, -0.26, -0.22]],
		["Torso/Head:rotation", TR, [0.16, 0.18, 0.16, 0.18, 0.16]],
		["Torso/LegFront:position:x", TR, [0.0, 0.0, -0.5, 0.0, 0.0]],
		["Torso/LegBack:position:x", TR, [-0.5, 0.0, 0.0, 0.0, -0.5]],
		["Torso/LegFront:position:y", TR, [5.5, 4.5, 5.5, 5.5, 5.5]],
		["Torso/LegBack:position:y", TR, [5.5, 5.5, 5.5, 4.5, 5.5]],
		["Torso/LegFront:pose_angle", TR, [-1.00, -0.35, 0.95, 0.45, -1.00]],
		["Torso/LegFront/Shin:pose_angle", TR, [-0.10, -0.95, -0.20, -0.45, -0.10]],
		["Torso/LegBack:pose_angle", TR, [0.95, 0.45, -1.00, -0.35, 0.95]],
		["Torso/LegBack/Shin:pose_angle", TR, [-0.20, -0.45, -0.10, -0.95, -0.20]],
		["Torso/ArmFront:pose_angle", TR, [0.95, 0.15, -0.95, -0.10, 0.95]],
		["Torso/ArmFront/Forearm:pose_angle", TR, [1.55, 1.15, 0.45, 0.95, 1.55]],
		["Torso/ArmBack:pose_angle", TR, [-0.95, -0.10, 0.95, 0.15, -0.95]],
		["Torso/ArmBack/Forearm:pose_angle", TR, [0.45, 0.95, 1.55, 1.15, 0.45]],
	]],
	# Serong mewarisi fase kaki lari samping. Ayunan menuju kamera diproyeksikan 55%,
	# sedangkan ayunan menjauh dipendekkan oleh perspektif agar contact tidak membentuk huruf V.
	# Urutan contact-passing-contact-recovery dan tekukan betis sama dengan animasi samping.
	"run_diag": [0.48, true, [
		["Torso:position:x", TR, [-1.5, -2.0, -1.5, -2.0, -1.5]],
		["Torso:position:y", TR, [-16, -19, -16, -19, -16]],
		["Torso:rotation", TR, [-0.13, -0.17, -0.13, -0.17, -0.13]],
		["Torso/Head:rotation", TR, [0.09, 0.12, 0.09, 0.12, 0.09]],
		["Torso/LegFront:position:x", TR, [2, 2, 2, 2, 2]],
		["Torso/LegBack:position:x", TR, [0, 0, 0, 0, 0]],
		["Torso/LegFront:position:y", TR, [5.5, 4.5, 5.5, 5.5, 5.5]],
		["Torso/LegBack:position:y", TR, [5.5, 5.5, 5.5, 4.5, 5.5]],
		["Torso/LegFront:pose_angle", TR, [-0.55, -0.19, 0.12, 0.08, -0.55]],
		["Torso/LegFront/Shin:pose_angle", TR, [-0.10, -0.95, -0.20, -0.45, -0.10]],
		["Torso/LegBack:pose_angle", TR, [0.12, 0.08, -0.55, -0.19, 0.12]],
		["Torso/LegBack/Shin:pose_angle", TR, [-0.20, -0.45, -0.10, -0.95, -0.20]],
		["Torso/ArmFront:pose_angle", TR, [0.85, 0.15, -0.75, -0.05, 0.85]],
		["Torso/ArmFront/Forearm:pose_angle", TR, [1.45, 1.10, 0.50, 0.90, 1.45]],
		["Torso/ArmBack:pose_angle", TR, [-0.75, -0.05, 0.85, 0.15, -0.75]],
		["Torso/ArmBack/Forearm:pose_angle", TR, [0.50, 0.90, 1.45, 1.10, 0.50]],
	]],
	"run_front": [0.48, true, [
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso:rotation", TR, [0, 0, 0, 0, 0]],
		["Torso/Head:rotation", TR, [0, 0, 0, 0, 0]],
		["Torso/LegFront:position:y", TR, [6, 4, 6, 6, 6]],
		["Torso/LegBack:position:y", TR, [6, 6, 6, 4, 6]],
		["Torso/LegFront:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegFront/Shin:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegBack:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegBack/Shin:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/ArmFront:pose_angle", TR, [0.15, 0.15, 0.15, 0.15, 0.15]],
		["Torso/ArmBack:pose_angle", TR, [-0.15, -0.15, -0.15, -0.15, -0.15]],
		["Torso/ArmFront/Forearm:pose_angle", TR, [1.0, 1.4, 1.8, 1.4, 1.0]],
		["Torso/ArmBack/Forearm:pose_angle", TR, [-1.8, -1.4, -1.0, -1.4, -1.8]],
		["Torso/ArmFront:position:y", TR, [-4, -5, -6, -5, -4]],
		["Torso/ArmBack:position:y", TR, [-6, -5, -4, -5, -6]],
	]],
	"run_back": [0.48, true, [
		["Torso:position:y", TR, [-17, -19, -17, -19, -17]],
		["Torso:rotation", TR, [0, 0, 0, 0, 0]],
		["Torso/Head:rotation", TR, [0, 0, 0, 0, 0]],
		["Torso/LegFront:position:y", TR, [6, 4, 6, 6, 6]],
		["Torso/LegBack:position:y", TR, [6, 6, 6, 4, 6]],
		["Torso/LegFront:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegFront/Shin:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegBack:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/LegBack/Shin:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/ArmFront:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/ArmBack:pose_angle", TR, [0, 0, 0, 0, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TR, [0.4, 0.8, 1.2, 0.8, 0.4]],
		["Torso/ArmBack/Forearm:pose_angle", TR, [-1.2, -0.8, -0.4, -0.8, -1.2]],
		["Torso/ArmFront:position:y", TR, [-4, -5, -6, -5, -4]],
		["Torso/ArmBack:position:y", TR, [-6, -5, -4, -5, -6]],
	]],
	# ---- combo pukulan ke-2 (straight/cross): tangan yang tadi menjaga ganti meninju, badan maju lebih jauh,
	# tangan jab kembali menjaga dagu.
	"punch2_side": [0.36, false, [   # lengan jauh meninju lurus ke kiri + badan condong/memutar penuh
		["Torso:position:x", TB, [0, 1.5, -4.2, -4.2, -0.5, 0]],
		["Torso:position:y", TB, [-17, -15.8, -15.0, -15.2, -16.8, -17]],
		["Torso:rotation", TB, [0.0, 0.09, -0.13, -0.12, 0.02, 0.0]],
		["Torso/LegFront:position:x", TB, [-1, -1, -4.5, -4.5, -1, -1]],
		["Torso/LegBack:position:x", TB, [1, 1, 3.5, 3.5, 1, 1]],
		["Torso/ArmBack:position:x", TB, [1, 1.5, -2.0, -2.0, 1, 1]],
		["Torso/ArmBack:pose_angle", TB, [0.0, 0.1, 1.57, 1.57, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, -0.35, -0.45, -0.45, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, 1.0, -2.4, -2.4, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.2, -7.8, -7.8, -8.8, -9]],
	]],
	"punch2_diag_down": [0.36, false, [   # lengan kanan layar menyilang ke kiri-bawah + rotasi bahu & badan
		["Torso:position:x", TB, [0, 1.5, -3.2, -3.2, -0.5, 0]],
		["Torso:position:y", TB, [-17, -16.0, -15.0, -15.2, -16.8, -17]],
		["Torso:rotation", TB, [0.0, 0.08, -0.12, -0.11, 0.02, 0.0]],
		["Torso/ArmFront:position:x", TB, [6, 6.5, 1.5, 1.5, 6, 6]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 1.25, 1.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 0.0, 0.0, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.35, -0.35, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/Head:position:x", TB, [0, 1.0, -2.2, -2.2, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.2, -7.8, -7.8, -8.8, -9]],
	]],
	"punch2_diag_up": [0.36, false, [
		["Torso:position:x", TB, [0, 1.5, -3.2, -3.2, -0.5, 0]],
		["Torso:position:y", TB, [-17, -15.8, -18.5, -18.3, -17, -17]],
		["Torso:rotation", TB, [0.0, 0.08, -0.11, -0.10, 0.02, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, 2.5, 2.5, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.10, 0.22], [true, false, true], "diskrit"],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, 1.0, -2.2, -2.2, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.4, -8.0, -8.0, -8.8, -9]],
	]],
	"punch2_front": [0.36, false, [   # kepalan kiri layar turun ke depan tengah badan + putaran bahu
		["Torso:position:x", TB, [0, -1.0, 1.5, 1.5, 0, 0]],
		["Torso:position:y", TB, [-17, -16.0, -14.8, -15.0, -16.8, -17]],
		["Torso:rotation", TB, [0.0, -0.06, 0.09, 0.08, 0.0, 0.0]],
		["Torso/ArmBack:position:x", TB, [-7, -7.5, -4.5, -4.5, -7, -7]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.32], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -0.8, -0.8, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.35, 0.35, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, -0.6, 1.0, 1.0, 0, 0]],
		["Torso/Head:position:y", TB, [-9, -8.4, -7.8, -7.8, -8.8, -9]],
	]],
	"punch2_back": [0.36, false, [   # lengan kiri layar naik lurus ke atas + putaran bahu
		["Torso:position:x", TB, [0, -1.0, 1.2, 1.2, 0, 0]],
		["Torso:position:y", TB, [-17, -15.8, -18.8, -18.6, -17, -17]],
		["Torso:rotation", TB, [0.0, -0.06, 0.08, 0.07, 0.0, 0.0]],
		["Torso/ArmBack:pose_angle", TB, [0.0, -0.25, -3.83, -3.83, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TB, [0.0, -2.9, 0.0, 0.0, -2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.34], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TB, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TB, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TB, [0, -0.5, 1.0, 1.0, 0, 0]],
	]],
	# ---- combo pukulan ke-3 (uppercut, penutup): merunduk dalam → meledak naik dengan badan condong + kepala ikut naik.
	"punch3_side": [0.44, false, [
		["Torso:position:x", TU, [0, 1.8, -3.5, -3.5, -0.5, 0]],
		["Torso:position:y", TU, [-17, -14.5, -19.5, -19.2, -17, -17]],
		["Torso:rotation", TU, [0.0, 0.11, -0.13, -0.11, 0.02, 0.0]],
		["Torso/LegFront:position:x", TU, [-1, -1, -3.5, -3.5, -1, -1]],
		["Torso/LegFront:position:y", TU, [6, 6, 6, 6, 6, 6]],
		["Torso/ArmFront:pose_angle", TU, [0.0, -0.35, 1.2, 1.2, -0.2, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 1.8, 1.6, 1.6, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TU, [0.0, 0.15, -0.4, -0.4, 0.1, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1.5, -2.0, -2.0, 0, 0]],
		["Torso/Head:position:y", TU, [-9, -8.0, -8.6, -8.6, -8.9, -9]],
	]],
	"punch3_diag_down": [0.44, false, [
		["Torso:position:x", TU, [0, 1.5, -2.8, -2.8, -0.5, 0]],
		["Torso:position:y", TU, [-17, -14.5, -19.5, -19.2, -17, -17]],
		["Torso:rotation", TU, [0.0, 0.10, -0.12, -0.10, 0.02, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 0.7, 0.7, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 2.0, 2.0, -2.8, 0.0]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1.2, -1.8, -1.8, 0, 0]],
		["Torso/Head:position:y", TU, [-9, -8.0, -8.6, -8.6, -8.9, -9]],
	]],
	"punch3_diag_up": [0.44, false, [
		["Torso:position:x", TU, [0, 1.5, -2.8, -2.8, -0.5, 0]],
		["Torso:position:y", TU, [-17, -14.5, -19.5, -19.2, -17, -17]],
		["Torso:rotation", TU, [0.0, 0.10, -0.12, -0.10, 0.02, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.14, 0.33], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.1, 1.6, 1.6, -0.2, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -1.3, 1.4, 1.4, -2.8, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.25, 0.25, 0.25, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 2.9, 2.9, 2.9, 2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 1.2, -1.8, -1.8, 0, 0]],
		["Torso/Head:position:y", TU, [-9, -8.0, -8.6, -8.6, -8.9, -9]],
	]],
	"punch3_front": [0.44, false, [   # kepalan kanan dari bawah naik ke samping dagu + badan merunduk lalu melonjak
		["Torso:position:x", TU, [0, 1.2, -1.5, -1.5, 0, 0]],
		["Torso:position:y", TU, [-17, -14.5, -19.5, -19.2, -17, -17]],
		["Torso:rotation", TU, [0.0, 0.08, -0.10, -0.09, 0.0, 0.0]],
		["Torso/ArmFront:position:x", TU, [6, 6.5, 4.5, 4.5, 6, 6]],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.4, 0.2, 0.2, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 0.6, 2.75, 2.75, 2.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.40], [true, false, true], "diskrit"],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 0.8, -1.0, -1.0, 0, 0]],
		["Torso/Head:position:y", TU, [-9, -8.0, -8.2, -8.2, -8.9, -9]],
	]],
	"punch3_back": [0.44, false, [   # siku keluar ke kanan, badan merunduk lalu melonjak naik
		["Torso:position:x", TU, [0, 1.2, -1.2, -1.2, 0, 0]],
		["Torso:position:y", TU, [-17, -14.5, -19.5, -19.2, -17, -17]],
		["Torso:rotation", TU, [0.0, 0.08, -0.10, -0.09, 0.0, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.42], [true, false], "diskrit"],
		["Torso/ArmFront:pose_angle", TU, [0.0, 0.3, -1.2, -1.2, 0.25, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TU, [0.0, 1.5, -1.9, -1.9, 2.8, 0.0]],
		["Torso/ArmBack:pose_angle", TU, [0.0, -0.25, -0.25, -0.25, -0.25, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TU, [0.0, -2.9, -2.9, -2.9, -2.8, 0.0]],
		["Torso/Head:position:x", TU, [0, 0.8, -1.0, -1.0, 0, 0]],
	]],
	# ---- animasi dasar lain --------------------------------------------------------------------------------
	"idle": [1.2, true, [   # bernapas: hanya bahu turun 1 px saat buang napas (kepala ikut turun terlihat seperti mengangguk)
		["Torso:position:y", [0.0], [-17.0]],
		["Torso/ArmFront:position:y", TI, [-5, -5, -4, -4, -5]],
		["Torso/ArmBack:position:y", TI, [-5, -5, -4, -4, -5]],
		["Torso/ArmFront/Forearm:pose_angle", TI, [0.1, 0.1, 0.15, 0.15, 0.1]],
		["Torso/ArmBack/Forearm:pose_angle", TI, [0.1, 0.1, 0.15, 0.15, 0.1]],
	]],
	"talk": [1.0, true, [   # mengobrol: gestur tangan bergantian + anggukan kepala ringan
		["Torso:position:y", [0.0], [-17.0]],
		["Torso/Head:position:y", TT, [-9, -9, -8, -9, -9]],
		["Torso/ArmFront:pose_angle", TT, [0.0, -0.35, -0.15, -0.40, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TT, [0.2, 0.75, 0.45, 0.85, 0.2]],
		["Torso/ArmBack:pose_angle", TT, [0.0, 0.15, 0.05, 0.18, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TT, [0.15, 0.40, 0.20, 0.45, 0.15]],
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
	# ---- merapal mantra / jurus sihir (5 arah, tanpa membungkuk ke tanah!) ----
	"cast": [0.36, false, [   # samping & serong bawah: kuda-kuda kokoh, tangan depan menjulur lurus menyalurkan mana
		["Torso:position:x", TCAST, [0, -1, -1, 0]],
		["Torso:position:y", TCAST, [-17, -16, -16, -17]],
		["Torso/Head:position:x", TCAST, [0, -1, -1, 0]],
		["Torso/LegFront:position:x", TCAST, [2, 0, 0, 2]],
		["Torso/LegBack:position:x", TCAST, [-1, 1, 1, -1]],
		["Torso/ArmFront:pose_angle", TCAST, [0.0, 1.48, 1.42, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TCAST, [0.0, 0.12, 0.18, 0.0]],
		["Torso/ArmBack:pose_angle", TCAST, [0.0, -0.35, -0.30, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TCAST, [0.0, 0.85, 0.80, 0.0]],
	]],
	"cast_up": [0.36, false, [   # serong atas: tangan kanan di depan badan WAJIB tertutup badan!
		["Torso:position:x", TCAST, [0, -1, -1, 0]],
		["Torso:position:y", TCAST, [-17, -16, -16, -17]],
		["Torso/Head:position:x", TCAST, [0, -1, -1, 0]],
		["Torso/LegFront:position:x", TCAST, [4, 2, 2, 4]],
		["Torso/LegBack:position:x", TCAST, [-3, -2, -2, -3]],
		["Torso/ArmFront:pose_angle", TCAST, [0.0, 1.38, 1.32, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TCAST, [0.0, 0.15, 0.18, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/ArmBack:pose_angle", TCAST, [0.0, 0.35, 0.30, 0.0]],
	]],
	"cast_front": [0.36, false, [   # menghadap kamera (selatan): kedua telapak terangkat di depan dada merapal cahaya
		["Torso:position:y", TCAST, [-17, -16, -16, -17]],
		["Torso/ArmFront:pose_angle", TCAST, [0.0, -0.52, -0.48, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TCAST, [0.0, -0.65, -0.60, 0.0]],
		["Torso/ArmBack:pose_angle", TCAST, [0.0, 0.52, 0.48, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TCAST, [0.0, 0.65, 0.60, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.04, 0.32], [true, false, true], "diskrit"],
	]],
	"cast_back": [0.36, false, [   # membelakangi kamera (utara): kedua tangan merapal di depan badan (tertutup punggung!)
		["Torso:position:y", TCAST, [-17, -16, -16, -17]],
		["Torso/ArmFront:pose_angle", TCAST, [0.0, -0.42, -0.38, 0.0]],
		["Torso/ArmBack:pose_angle", TCAST, [0.0, 0.42, 0.38, 0.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"],
	]],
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
	# ---- pedang (2 tangan): koreografi organik (interpolasi kubik, coil hidup, rotasi badan, pijakan kaki)
	"slash_side": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.2, 1.8, -0.8, -2.5, -2.8, 0]],
		["Torso:position:y", TS7, [-17, -17.8, -18.3, -16.2, -15.0, -15.2, -17]],
		["Torso:rotation", TS7, [0.0, 0.07, 0.10, -0.05, -0.11, -0.09, 0.0]],
		["Torso/LegFront:position:x", TS7, [-1, 0.3, 0.8, -2.8, -4.2, -4.0, -1]],
		["Torso/LegFront:position:y", TS7, [6, 5.5, 5.5, 4.8, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS7, [1, 1.4, 1.6, 2.5, 3.2, 3.0, 1]],
		["Torso/LegBack/Shin:pose_angle", TS7, [0.0, 0.15, 0.2, 0.28, 0.22, 0.15, 0.0]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.45, -2.75, -4.20, -5.25, -5.35, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.18, -0.12, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -2.30, -2.60, -4.05, -5.10, -5.20, -6.28]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.35, 0.48, 0.15, -0.10, -0.05, 0]],
		["Torso/Head:position:x", TS7, [0, 0.5, 0.8, -0.8, -1.2, -1.0, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 2.55, 2.40, 3.20, 3.35, 3.45, 3.64]],
	]],
	"slash2_side": [0.4, false, [   # tebasan naik 2 tangan dari luar pinggul (bilah menjauhi kaki)
		["Torso:position:x", TS7, [0, 1.0, 1.4, -1.0, -2.2, -2.4, 0]],
		["Torso:position:y", TS7, [-17, -15.8, -15.2, -16.8, -18.0, -17.8, -17]],
		["Torso:rotation", TS7, [0.0, 0.06, 0.09, -0.04, -0.09, -0.07, 0.0]],
		["Torso/LegFront:position:x", TS7, [-1, -0.4, -0.2, -2.8, -3.6, -2.8, -1]],
		["Torso/LegFront:position:y", TS7, [6, 5.5, 5.5, 5.0, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS7, [1, 1.0, 1.2, 2.2, 2.6, 2.0, 1]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.45, -0.65, 1.05, 1.88, 1.98, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.45, 0.58, 0.12, -0.12, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.30, -0.50, 1.20, 2.02, 2.12, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.10, -0.10, -0.05, 0]],
		["Torso/Head:position:x", TS7, [0, 0.2, 0.4, -0.8, -1.2, -1.0, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 3.55, 3.65, 3.05, 3.30, 3.25, 3.64]],
	]],
	"slash3_side": [0.55, false, [   # samping: tebasan berat 2 tangan dari atas kepala + lunge + 1-frame pantul
		["Torso:position:x", TS38, [0, 1.6, 2.2, -1.0, -3.0, -2.4, -2.9, 0]],
		["Torso:position:y", TS38, [-17, -18.0, -18.8, -16.0, -14.5, -15.3, -14.7, -17]],
		["Torso:rotation", TS38, [0.0, 0.08, 0.12, -0.06, -0.13, -0.10, -0.12, 0.0]],
		["Torso/LegFront:position:x", TS38, [-1, 0.4, 0.8, -3.2, -4.6, -4.0, -4.4, -1]],
		["Torso/LegFront:position:y", TS38, [6, 5.5, 5.5, 4.6, 6.0, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS38, [1, 1.8, 2.2, 3.0, 3.6, 3.4, 3.5, 1]],
		["Torso/LegBack/Shin:pose_angle", TS38, [0.0, 0.18, 0.25, 0.32, 0.25, 0.20, 0.22, 0.0]],
		["Torso/ArmFront:pose_angle", TS38, [0, -2.55, -2.88, -4.25, -5.32, -5.12, -5.30, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS38, [0, 0.42, 0.56, 0.22, -0.15, -0.08, -0.12, 0]],
		["Torso/ArmBack:pose_angle", TS38, [0, -2.40, -2.72, -4.10, -5.18, -4.98, -5.15, -6.28]],
		["Torso/ArmBack/Forearm:pose_angle", TS38, [0, 0.38, 0.52, 0.18, -0.15, -0.08, -0.12, 0]],
		["Torso/Head:position:x", TS38, [0, 0.8, 1.2, -1.0, -1.6, -1.1, -1.4, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS38, [3.64, 2.55, 2.40, 3.25, 3.35, 3.45, 3.35, 3.64]],
	]],
	"slash_front": [0.4, false, [   # depan 2 tangan: bilah mengarah keluar menjauhi kaki saat follow-through
		["Torso:position:x", TS7, [0, 0.5, 0.9, -0.5, -1.2, -1.3, 0]],
		["Torso:position:y", TS7, [-17, -17.8, -18.3, -16.4, -15.4, -15.6, -17]],
		["Torso:rotation", TS7, [0.0, 0.05, 0.08, -0.04, -0.08, -0.06, 0.0]],
		["Torso/LegFront:position:x", TS7, [3, 3.2, 3.4, 4.2, 4.5, 4.3, 3]],
		["Torso/LegFront:position:y", TS7, [6, 5.5, 5.5, 5.0, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS7, [-4, -4.0, -4.2, -5.0, -5.2, -5.0, -4]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.35, -2.60, -4.15, -5.45, -5.58, -6.28]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -5.0, -5.0, -4.0, -3.5, -3.8, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.18, -0.10, -0.04, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -1.95, -2.20, -1.25, -0.55, -0.50, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.35, 0.15, 0.10, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.04, 0.36], [true, false, true], "diskrit"],
		["Torso/Head:position:y", TS7, [-9, -9.2, -9.4, -8.8, -8.0, -8.2, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 2.75, 2.55, 3.35, 3.55, 3.50, 2.74]],
	]],
	"slash2_front": [0.4, false, [   # depan 2 tangan: ancang di luar pinggul kanan → sapu horizontal ke kiri di depan dada
		["Torso:position:x", TS7, [0, 0.8, 1.2, -0.4, -1.2, -1.3, 0]],
		["Torso:position:y", TS7, [-17, -16.2, -15.8, -16.5, -17.5, -17.4, -17]],
		["Torso:rotation", TS7, [0.0, 0.05, 0.08, -0.04, -0.08, -0.06, 0.0]],
		["Torso/LegFront:position:x", TS7, [3, 3.0, 3.2, 4.0, 4.2, 4.0, 3]],
		["Torso/LegBack:position:x", TS7, [-4, -4.2, -4.4, -5.0, -5.2, -5.0, -4]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.40, -0.60, 0.35, 1.15, 1.25, 0]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -4.5, -4.2, -3.6, -4.0, -4.2, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.45, 0.58, 0.15, -0.10, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.65, -0.85, -0.25, 0.65, 0.75, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.45, 0.60, 0.25, 0.10, 0.05, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.04, 0.36], [true, false, true], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.55, 3.70, 3.14, 2.70, 2.78, 2.74]],
	]],
	"slash3_front": [0.55, false, [   # depan 2 tangan berat: tebasan silang kuat + 1-frame pantul
		["Torso:position:x", TS38, [0, 0.8, 1.3, 0.0, -1.6, -1.1, -1.5, 0]],
		["Torso:position:y", TS38, [-17, -18.0, -18.8, -17.0, -14.8, -15.6, -15.0, -17]],
		["Torso:rotation", TS38, [0.0, 0.06, 0.10, -0.04, -0.10, -0.07, -0.09, 0.0]],
		["Torso/LegFront:position:x", TS38, [3, 3.2, 3.5, 4.2, 4.8, 4.6, 4.7, 3]],
		["Torso/LegFront:position:y", TS38, [6, 5.5, 5.5, 4.8, 6.0, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS38, [-4, -4.0, -4.2, -5.2, -5.8, -5.5, -5.7, -4]],
		["Torso/ArmFront:pose_angle", TS38, [0, -2.50, -2.78, -4.35, -5.55, -5.40, -5.52, -6.28]],
		["Torso/ArmFront:position:y", TS38, [-5.0, -5.0, -5.0, -4.0, -3.5, -3.8, -3.5, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS38, [0, 0.45, 0.58, 0.20, -0.12, -0.06, -0.10, 0]],
		["Torso/ArmBack:pose_angle", TS38, [0, -2.10, -2.35, -1.35, -0.62, -0.72, -0.64, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS38, [0, 0.60, 0.75, 0.40, 0.15, 0.15, 0.15, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.06, 0.50], [true, false, true], "diskrit"],
		["Torso/Head:position:y", TS38, [-9, -9.4, -9.7, -9.0, -8.0, -8.5, -8.1, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS38, [2.74, 2.75, 2.55, 3.35, 3.55, 3.45, 3.55, 2.74]],
	]],
	"slash_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -17.8, -18.3, -17.0, -16.0, -16.2, -17]],
		["Torso:rotation", TS7, [0.0, 0.04, 0.07, -0.04, -0.07, -0.05, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.2, 4.4, 5.0, 5.2, 5.0, 4]],
		["Torso/LegBack:position:x", TS7, [-4, -4.0, -4.2, -5.0, -5.2, -5.0, -4]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.25, -2.50, -3.14, -4.45, -4.58, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.15, -0.10, -0.04, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -1.85, -2.05, -2.50, -1.20, -1.10, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.35, 0.15, 0.10, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.06, 0.37], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 2.75, 2.55, 3.20, 3.35, 3.30, 2.84]],
	]],
	"slash2_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -16.2, -15.8, -16.5, -17.6, -17.4, -17]],
		["Torso:rotation", TS7, [0.0, -0.04, -0.07, 0.04, 0.07, 0.05, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.0, 4.2, 5.0, 5.2, 5.0, 4]],
		["Torso/LegBack:position:x", TS7, [-4, -4.2, -4.4, -5.0, -5.2, -5.0, -4]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.55, -0.75, 0.40, 1.48, 1.58, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.45, 0.60, 0.15, -0.10, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.35, -0.50, 0.65, 1.52, 1.62, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.30, 0.10, 0.05, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.08, 0.37], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 3.45, 3.60, 3.00, 3.35, 3.25, 2.84]],
	]],
	"slash3_back": [0.55, false, [
		["Torso:position:y", TS38, [-17, -18.0, -18.8, -17.5, -15.0, -15.8, -15.2, -17]],
		["Torso:rotation", TS38, [0.0, 0.05, 0.09, -0.05, -0.09, -0.06, -0.08, 0.0]],
		["Torso/LegFront:position:x", TS38, [4, 4.2, 4.4, 5.2, 5.6, 5.4, 5.5, 4]],
		["Torso/LegBack:position:x", TS38, [-4, -4.0, -4.2, -5.2, -5.6, -5.4, -5.5, -4]],
		["Torso/ArmFront:pose_angle", TS38, [0, -2.45, -2.72, -3.25, -4.65, -4.45, -4.62, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS38, [0, 0.45, 0.58, 0.20, -0.12, -0.06, -0.10, 0]],
		["Torso/ArmBack:pose_angle", TS38, [0, -2.05, -2.30, -2.60, -1.25, -1.35, -1.25, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS38, [0, 0.60, 0.75, 0.40, 0.15, 0.15, 0.15, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.10, 0.51], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS38, [2.84, 2.75, 2.55, 3.25, 3.35, 3.25, 3.35, 2.84]],
	]],
	"slash_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 0.8, 1.3, -0.8, -1.6, -1.8, 0]],
		["Torso:position:y", TS7, [-17, -17.6, -18.0, -16.4, -15.0, -15.2, -17]],
		["Torso:rotation", TS7, [0.0, 0.06, 0.09, -0.05, -0.09, -0.07, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.4, 4.8, 3.0, 2.4, 2.5, 4]],
		["Torso/LegFront:position:y", TS7, [6, 5.5, 5.5, 4.8, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS7, [-3, -2.6, -2.4, -4.0, -4.6, -4.4, -3]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.45, -2.70, -3.85, -5.45, -5.58, -6.28]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -5.0, -5.0, -4.0, -3.5, -3.8, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.18, -0.12, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -2.05, -2.30, -1.35, -0.55, -0.50, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.35, 0.15, 0.10, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.04, 0.36], [true, false, true], "diskrit"],
		["Torso/Head:position:x", TS7, [0, 0.3, 0.5, -0.8, -1.2, -1.0, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 2.75, 2.55, 3.25, 3.48, 3.45, 3.54]],
	]],
	"slash2_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 0.5, 0.9, -0.8, -1.5, -1.6, 0]],
		["Torso:position:y", TS7, [-17, -16.2, -15.7, -16.5, -17.6, -17.4, -17]],
		["Torso:rotation", TS7, [0.0, 0.05, 0.08, -0.04, -0.08, -0.06, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.0, 4.2, 3.0, 2.5, 2.7, 4]],
		["Torso/LegBack:position:x", TS7, [-3, -3.0, -3.2, -4.0, -4.5, -4.3, -3]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.45, -0.65, 0.60, 1.58, 1.68, 0]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -4.5, -4.2, -3.6, -4.0, -4.2, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.45, 0.60, 0.15, -0.10, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.30, -0.45, 0.85, 1.68, 1.78, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.30, 0.10, 0.05, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.04, 0.36], [true, false, true], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.55, 3.68, 3.05, 3.35, 3.25, 3.54]],
	]],
	"slash3_diag_down": [0.55, false, [   # serong bawah 2 tangan berat + 1-frame pantul
		["Torso:position:x", TS38, [0, 1.2, 1.8, -1.0, -2.6, -2.0, -2.4, 0]],
		["Torso:position:y", TS38, [-17, -18.0, -18.8, -16.0, -14.5, -15.3, -14.7, -17]],
		["Torso:rotation", TS38, [0.0, 0.07, 0.11, -0.06, -0.11, -0.08, -0.10, 0.0]],
		["Torso/LegFront:position:x", TS38, [4, 4.6, 5.2, 2.5, 1.8, 2.4, 2.0, 4]],
		["Torso/LegFront:position:y", TS38, [6, 5.5, 5.5, 4.6, 6.0, 6.0, 6.0, 6]],
		["Torso/LegBack:position:x", TS38, [-3, -2.4, -2.0, -4.5, -5.2, -4.6, -5.0, -3]],
		["Torso/ArmFront:pose_angle", TS38, [0, -2.65, -2.92, -4.15, -5.52, -5.34, -5.48, -6.28]],
		["Torso/ArmFront:position:y", TS38, [-5.0, -5.0, -5.0, -4.0, -3.5, -3.8, -3.5, -5.0]],
		["Torso/ArmFront/Forearm:pose_angle", TS38, [0, 0.45, 0.58, 0.25, -0.15, -0.08, -0.12, 0]],
		["Torso/ArmBack:pose_angle", TS38, [0, -2.25, -2.48, -1.45, -0.62, -0.72, -0.64, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS38, [0, 0.60, 0.75, 0.40, 0.15, 0.15, 0.15, 0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.06, 0.50], [true, false, true], "diskrit"],
		["Torso/Head:position:x", TS38, [0, 0.7, 1.1, -1.0, -1.5, -1.0, -1.3, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS38, [3.54, 2.75, 2.55, 3.30, 3.48, 3.35, 3.48, 3.54]],
	]],
	"slash_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 0.8, 1.3, -0.8, -1.6, -1.8, 0]],
		["Torso:position:y", TS7, [-17, -17.8, -18.3, -17.0, -16.4, -16.6, -17]],
		["Torso:rotation", TS7, [0.0, 0.05, 0.08, -0.04, -0.08, -0.06, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.4, 4.8, 3.0, 2.5, 2.7, 4]],
		["Torso/LegBack:position:x", TS7, [-3, -2.6, -2.4, -4.0, -4.5, -4.3, -3]],
		["Torso/ArmFront:pose_angle", TS7, [0, -2.35, -2.60, -3.45, -4.45, -4.58, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.40, 0.52, 0.15, -0.10, -0.04, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -1.95, -2.18, -2.60, -1.35, -1.25, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.50, 0.65, 0.35, 0.10, 0.06, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.06, 0.37], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 2.75, 2.55, 3.25, 3.30, 3.25, 2.74]],
	]],
	"slash2_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 0.5, 0.9, -0.8, -1.5, -1.6, 0]],
		["Torso:position:y", TS7, [-17, -16.2, -15.7, -16.5, -17.6, -17.4, -17]],
		["Torso:rotation", TS7, [0.0, 0.05, 0.08, -0.04, -0.08, -0.06, 0.0]],
		["Torso/LegFront:position:x", TS7, [4, 4.0, 4.2, 3.0, 2.5, 2.7, 4]],
		["Torso/LegBack:position:x", TS7, [-3, -3.0, -3.2, -4.0, -4.5, -4.3, -3]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.55, -0.75, 0.70, 1.78, 1.88, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.45, 0.60, 0.15, -0.10, -0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.35, -0.50, 0.90, 1.88, 1.98, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 0.55, 0.70, 0.30, 0.10, 0.05, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.08, 0.37], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 2.65, 2.55, 3.00, 3.35, 3.25, 2.74]],
	]],
	"slash3_diag_up": [0.55, false, [
		["Torso:position:x", TS38, [0, 1.2, 1.8, -1.0, -2.6, -2.0, -2.4, 0]],
		["Torso:position:y", TS38, [-17, -18.0, -18.8, -17.5, -15.0, -15.8, -15.2, -17]],
		["Torso:rotation", TS38, [0.0, 0.06, 0.10, -0.05, -0.10, -0.07, -0.09, 0.0]],
		["Torso/LegFront:position:x", TS38, [4, 4.6, 5.2, 2.5, 1.8, 2.4, 2.0, 4]],
		["Torso/LegBack:position:x", TS38, [-3, -2.4, -2.0, -4.5, -5.2, -4.6, -5.0, -3]],
		["Torso/ArmFront:pose_angle", TS38, [0, -2.45, -2.72, -3.45, -4.65, -4.45, -4.62, -6.28]],
		["Torso/ArmFront/Forearm:pose_angle", TS38, [0, 0.45, 0.58, 0.20, -0.12, -0.06, -0.10, 0]],
		["Torso/ArmBack:pose_angle", TS38, [0, -2.05, -2.30, -2.70, -1.40, -1.50, -1.42, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS38, [0, 0.60, 0.75, 0.35, 0.10, 0.10, 0.10, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.10, 0.51], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS38, [2.74, 2.75, 2.55, 3.25, 3.35, 3.25, 3.35, 2.74]],
	]],
	"charge_spin": [0.34, false, [   # tebasan putar 360° (badan merendah + pedang terentang horizontal saat rig berputar)
		["Torso:position:y", TC, [-17, -15.5, -16.0, -16.0, -15.5, -17]],
		["Torso:rotation", TC, [0.0, -0.08, 0.06, -0.06, 0.05, 0.0]],
		["Torso/ArmFront:pose_angle", TC, [0.0, -1.35, -1.57, -1.57, -1.57, 0.0]],
		["Torso/ArmFront/Forearm:pose_angle", TC, [0.0, 0.1, 0.0, 0.0, 0.0, 0.0]],
		["Torso/ArmBack:pose_angle", TC, [0.0, -0.4, -0.6, -0.6, -0.5, 0.0]],
		["Torso/ArmBack/Forearm:pose_angle", TC, [0.0, 1.8, 2.0, 2.0, 1.8, 0.0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TC, [2.74, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	# ---- tusukan tombak (thrust & thrust2): ancang-ancang tarik ke pinggang → tusuk lurus memanjang → tahan → kembali ----
	"thrust_side": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.4, 1.8, -2.6, -3.4, -3.2, 0]],
		["Torso:position:y", TS7, [-17, -16.4, -16.2, -15.6, -15.4, -15.6, -17]],
		["Torso/LegFront:position:x", TS7, [-1, -0.5, 0.0, -3.5, -4.2, -4.0, -1]],
		["Torso/LegBack:position:x", TS7, [1, 1.5, 1.8, 2.8, 3.2, 3.0, 1]],
		["Torso/ArmFront:position:x", TS7, [-1, 1.5, 2.2, -2.0, -2.8, -2.5, -1]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.45, -0.55, 1.42, 1.54, 1.50, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 2.02, 2.12, 0.15, 0.03, 0.07, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, 0.35, 0.45, -0.45, -0.55, -0.50, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 1.65, 1.80, 1.20, 1.05, 1.10, 0]],
		["Torso/Head:position:x", TS7, [0, 0.8, 1.0, -1.5, -2.0, -1.8, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 3.14, 3.14, 3.14, 3.14, 3.14, 3.64]],
	]],
	"thrust2_side": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.8, 2.2, -3.2, -4.0, -3.6, 0]],
		["Torso:position:y", TS7, [-17, -16.2, -16.0, -15.2, -15.0, -15.2, -17]],
		["Torso/LegFront:position:x", TS7, [-1, -0.4, 0.2, -4.0, -4.8, -4.4, -1]],
		["Torso/LegBack:position:x", TS7, [1, 1.6, 2.0, 3.2, 3.6, 3.4, 1]],
		["Torso/ArmFront:position:x", TS7, [-1, 1.8, 2.5, -2.5, -3.4, -3.0, -1]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.50, -0.60, 1.48, 1.56, 1.52, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 2.07, 2.17, 0.09, 0.01, 0.05, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, 0.40, 0.50, -0.55, -0.65, -0.60, 0]],
		["Torso/ArmBack/Forearm:pose_angle", TS7, [0, 1.70, 1.85, 1.15, 1.00, 1.05, 0]],
		["Torso/Head:position:x", TS7, [0, 1.0, 1.2, -1.8, -2.3, -2.0, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.64, 3.14, 3.14, 3.14, 3.14, 3.14, 3.64]],
	]],
	"thrust_front": [0.4, false, [
		["Torso:position:y", TS7, [-17, -17.8, -18.2, -15.6, -15.0, -15.2, -17]],
		["Torso/LegFront:position:y", TS7, [6, 5.5, 5.4, 6.4, 6.6, 6.4, 6]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -6.2, -6.6, -3.6, -3.0, -3.2, -5.0]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.22, -0.28, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.22, 0.28, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.35, -0.45, 0.25, 0.35, 0.30, 0]],
		["Torso/Head:position:y", TS7, [-9, -9.0, -9.0, -8.3, -8.0, -8.2, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"thrust2_front": [0.4, false, [
		["Torso:position:y", TS7, [-17, -18.0, -18.5, -15.2, -14.6, -14.8, -17]],
		["Torso/LegFront:position:y", TS7, [6, 5.4, 5.2, 6.6, 6.8, 6.6, 6]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -6.4, -6.8, -3.2, -2.6, -2.8, -5.0]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.25, -0.32, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.25, 0.32, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmBack:pose_angle", TS7, [0, -0.40, -0.50, 0.30, 0.40, 0.35, 0]],
		["Torso/Head:position:y", TS7, [-9, -9.0, -9.0, -8.1, -7.8, -8.0, -9]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"thrust_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -16.0, -15.6, -18.0, -18.6, -18.4, -17]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -4.0, -3.8, -6.2, -6.8, -6.5, -5.0]],
		["Torso/ArmFront:pose_angle", TS7, [0, 2.65, 2.55, 3.14, 3.14, 3.14, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.49, 0.59, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.03, 0.36], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 3.14, 3.14, 3.14, 3.14, 3.14, 2.84]],
	]],
	"thrust2_back": [0.4, false, [
		["Torso:position:y", TS7, [-17, -15.8, -15.4, -18.4, -19.0, -18.6, -17]],
		["Torso/ArmFront:position:y", TS7, [-5.0, -3.8, -3.6, -6.5, -7.2, -6.8, -5.0]],
		["Torso/ArmFront:pose_angle", TS7, [0, 2.60, 2.50, 3.14, 3.14, 3.14, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 0.54, 0.64, 0.0, 0.0, 0.0, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.03, 0.36], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.84, 3.14, 3.14, 3.14, 3.14, 3.14, 2.84]],
	]],
	"thrust_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.0, 1.4, -1.8, -2.4, -2.2, 0]],
		["Torso:position:y", TS7, [-17, -17.4, -17.6, -15.6, -15.2, -15.4, -17]],
		["Torso/ArmFront:position:x", TS7, [6, 7.2, 7.6, 4.2, 3.6, 3.8, 6]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.35, -0.45, 0.90, 0.96, 0.94, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 1.30, 1.40, 0.05, 0.0, 0.02, 0]],
		["Torso/Head:position:x", TS7, [0, 0.5, 0.8, -1.0, -1.4, -1.2, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"thrust2_diag_down": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.2, 1.6, -2.2, -2.8, -2.5, 0]],
		["Torso:position:y", TS7, [-17, -17.6, -17.8, -15.2, -14.8, -15.0, -17]],
		["Torso/ArmFront:position:x", TS7, [6, 7.4, 7.8, 3.8, 3.2, 3.5, 6]],
		["Torso/ArmFront:pose_angle", TS7, [0, -0.40, -0.50, 0.92, 0.98, 0.95, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 1.35, 1.45, 0.04, 0.0, 0.02, 0]],
		["Torso/Head:position:x", TS7, [0, 0.6, 0.9, -1.2, -1.6, -1.4, 0]],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [3.54, 3.14, 3.14, 3.14, 3.14, 3.14, 3.54]],
	]],
	"thrust_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.0, 1.4, -1.8, -2.4, -2.2, 0]],
		["Torso:position:y", TS7, [-17, -16.4, -16.2, -17.6, -18.0, -17.8, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, 1.15, 1.05, 2.15, 2.22, 2.18, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 1.05, 1.15, 0.05, 0.0, 0.02, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.03, 0.36], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	"thrust2_diag_up": [0.4, false, [
		["Torso:position:x", TS7, [0, 1.2, 1.6, -2.2, -2.8, -2.5, 0]],
		["Torso:position:y", TS7, [-17, -16.2, -16.0, -17.8, -18.4, -18.0, -17]],
		["Torso/ArmFront:pose_angle", TS7, [0, 1.10, 1.00, 2.18, 2.25, 2.20, 0]],
		["Torso/ArmFront/Forearm:pose_angle", TS7, [0, 1.10, 1.20, 0.04, 0.0, 0.02, 0]],
		["Torso/ArmFront:show_behind_parent", [0.0, 0.03, 0.36], [false, true, false], "diskrit"],
		["Torso/ArmFront/Forearm/Weapon:pose_angle", TS7, [2.74, 3.14, 3.14, 3.14, 3.14, 3.14, 2.74]],
	]],
	# ---- animasi aktivitas profesi NPC ----
	"work_farm": [0.9, true, [
		["Torso:position:y", [0.0, 0.45, 0.90], [-15.0, -13.0, -15.0]],
		["Torso:rotation", [0.0, 0.45, 0.90], [0.06, 0.14, 0.06]],
		["Torso/ArmFront:pose_angle", [0.0, 0.45, 0.90], [0.35, 1.15, 0.35]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0, 0.45, 0.90], [0.40, -0.20, 0.40]],
		["Torso/ArmBack:pose_angle", [0.0, 0.45, 0.90], [0.25, 0.95, 0.25]],
	]],
	"work_forge": [0.8, true, [
		["Torso:position:y", [0.0, 0.25, 0.40, 0.50, 0.65, 0.80], [-17.0, -17.5, -17.5, -15.0, -15.5, -17.0]],
		["Torso:rotation", [0.0, 0.25, 0.40, 0.50, 0.65, 0.80], [0.0, -0.06, -0.08, 0.12, 0.08, 0.0]],
		["Torso/ArmFront:pose_angle", [0.0, 0.25, 0.40, 0.50, 0.65, 0.80], [-1.2, -1.75, -1.85, 0.75, 0.75, -1.2]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0, 0.25, 0.40, 0.50, 0.65, 0.80], [-0.8, -0.95, -0.95, 0.25, 0.25, -0.8]],
	]],
	"work_sell": [1.4, true, [
		["Torso:position:y", [0.0, 0.35, 0.70, 1.05, 1.40], [-17.0, -16.5, -17.0, -16.5, -17.0]],
		["Torso/Head:position:y", [0.0, 0.35, 0.70, 1.05, 1.40], [0.0, 0.6, 0.0, 0.6, 0.0]],
		["Torso/ArmFront:pose_angle", [0.0, 0.35, 0.70, 1.05, 1.40], [-0.4, -0.95, -0.55, -0.95, -0.4]],
		["Torso/ArmFront/Forearm:pose_angle", [0.0, 0.35, 0.70, 1.05, 1.40], [-0.7, -1.25, -0.8, -1.25, -0.7]],
	]],
}


func _init() -> void:
	NpcRigGestures.populate(ANIMS)
	# Punggung menutupi kedua tangan saat berlari menjauhi kamera.
	ANIMS["run_diag_up"] = (ANIMS["run_diag"] as Array).duplicate(true)
	for run_name: String in ["run_back", "run_diag_up"]:
		var tracks: Array = ANIMS[run_name][2]
		for arm: String in ["ArmFront", "ArmBack"]:
			tracks.append(["Torso/" + arm + ":show_behind_parent", [0.0], [true], "diskrit"])
	(ANIMS["run_front"][2] as Array).append(["Torso/ArmBack:show_behind_parent", [0.0], [false], "diskrit"])
	var packed: PackedScene = ResourceLoader.load(SCENE_PATH) as PackedScene
	var root_node: Node = packed.instantiate()
	var ap: AnimationPlayer = root_node.get_node("AnimationPlayer") as AnimationPlayer
	var lib: AnimationLibrary = ap.get_animation_library(&"")
	for existing_name: StringName in lib.get_animation_list():
		lib.remove_animation(existing_name)
	_add_skin_variants()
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


## Varian pukulan untuk skin yang punya gambar kepalan mengarah ke kamera (cut_tpose.py → fist_toward.png, node
## Torso/FistToward dibuat player_rig): tampak depan = lengan yang meninju disembunyikan saat kena & diganti kepalan
## memendek di depan dada (bergerak ke tengah = mendekati kamera); tampak belakang = lengan yang meninju lenyap di
## balik badan saat kena (menjauhi kamera) — kepalan tidak pernah tampak di atas kepala/punggung.
func _add_skin_variants() -> void:
	var hide: Array = [0.0, 0.09, 0.24]
	for v: Array in [["punch_front", "ArmFront", 1.0], ["punch2_front", "ArmBack", -1.0]]:
		var spec: Array = (ANIMS[v[0]] as Array).duplicate(true)
		var sx: float = float(v[2])
		(spec[2] as Array).append_array([
			["Torso/%s:visible" % v[1], hide, [true, false, true], "diskrit"],
			["Torso/FistToward:visible", hide, [false, true, false], "diskrit"],
			["Torso/FistToward:flip_h", [0.0], [sx < 0.0], "diskrit"],
			["Torso/FistToward:position", [0.09, 0.12, 0.20, 0.24],
				[Vector2(5 * sx, -5), Vector2(2 * sx, -2), Vector2(2 * sx, -2), Vector2(5 * sx, -5)]],
		])
		ANIMS[String(v[0]) + "_fist"] = spec
	for v: Array in [["punch_back", "ArmFront", "ArmBack"], ["punch2_back", "ArmBack", "ArmFront"]]:
		var spec: Array = (ANIMS[v[0]] as Array).duplicate(true)
		# tangan penjaga TIDAK diangkat ke dagu: dari belakang kepalannya mengintip di samping kepala/tudung
		var kept: Array = []
		for tr: Array in spec[2] as Array:
			if not String(tr[0]).begins_with("Torso/%s" % v[2]):
				kept.append(tr)
		spec[2] = kept
		# kepalan (lengan bawah) lenyap di depan badan sepanjang pukulan; lengan atas tetap terlihat bergerak di bahu
		(spec[2] as Array).append(["Torso/%s/Forearm:visible" % v[1], [0.0, 0.03, 0.33], [true, false, true], "diskrit"])
		ANIMS[String(v[0]) + "_hide"] = spec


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
		var interp: Animation.InterpolationType = Animation.INTERPOLATION_LINEAR
		if discrete or anim_name.begins_with("slash") or anim_name.begins_with("thrust"):
			interp = Animation.INTERPOLATION_NEAREST
		a.track_set_interpolation_type(ti, interp)
		var times: Array = tr[1]
		var vals: Array = tr[2]
		for k: int in times.size():
			var v: Variant = vals[k]
			if v is int:
				v = float(v)
			a.track_insert_key(ti, float(times[k]), v)
	return a

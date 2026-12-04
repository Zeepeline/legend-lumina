class_name NpcRigGestures
extends RefCounted
## Pustaka koreografi prosedural untuk 40+ gestur kehidupan & kerja NPC pada PlayerRig.
## Seluruh animasi dibuat siklik mulus (key awal == key akhir, LOOP_LINEAR), menjaga leher
## tidak bercelah (Head:position:y >= -9.0), serta menyembunyikan tangan depan di balik
## punggung pada varian serong-atas (_up) dan membelakangi (_back).


static func populate(anims: Dictionary) -> void:
	# Lengkapi varian arah untuk pose kerja & duduk yang sudah ada di build_rig_anims.gd
	_add_work_and_sit_variants(anims)

	# Definisi 40 gestur kehidupan NPC:
	# [dur, ty_mid, tx_mid, hy_mid, af0, af1, ff0, ff1, ab0, ab1, fb0, fb1, mode]
	# mode: 0 = normal berdiri, 1 = goyang kanan-kiri (sweep/dance/laugh/argue),
	#       2 = berlutut/tidur rendah (Shin terlipat 3.14 di balik paha).
	var specs: Dictionary = {
		"wave": [1.0, -17.0, 0.0, -9.0, -2.15, -2.55, 0.55, 1.05, 0.05, 0.10, 0.15, 0.20, 0],
		"nod": [0.9, -16.6, 0.0, -7.8, 0.05, 0.12, 0.20, 0.30, 0.05, 0.10, 0.15, 0.25, 0],
		"point": [1.1, -16.8, -0.8, -8.8, 1.35, 1.52, 0.05, 0.0, 0.10, 0.15, 0.35, 0.45, 0],
		"carry": [1.2, -16.4, 0.0, -8.8, 0.55, 0.65, 1.35, 1.45, 0.50, 0.60, 1.30, 1.40, 0],
		"sweep": [1.1, -16.2, -0.6, -8.5, 0.35, 0.85, 0.55, 0.25, 0.25, 0.70, 0.65, 0.35, 1],
		"water": [1.2, -15.8, -0.8, -8.3, 0.50, 0.95, 0.85, 0.40, 0.20, 0.45, 0.55, 0.40, 0],
		"talk_gesture": [1.0, -17.0, 0.0, -8.5, -0.20, -0.55, 0.45, 0.95, 0.10, 0.25, 0.25, 0.55, 0],
		"read": [1.4, -17.0, 0.0, -8.2, 0.35, 0.42, 1.45, 1.55, 0.30, 0.38, 1.40, 1.50, 0],
		"write": [1.0, -16.4, -0.5, -8.1, 0.45, 0.62, 1.25, 1.50, 0.30, 0.35, 1.20, 1.25, 0],
		"eat": [1.1, -17.0, 0.0, -8.5, 0.25, 0.45, 1.55, 2.35, 0.15, 0.20, 0.60, 0.70, 0],
		"drink": [1.2, -17.0, 0.0, -9.0, 0.30, 0.65, 1.50, 2.45, 0.10, 0.15, 0.30, 0.35, 0],
		"give": [1.0, -16.6, -0.8, -8.7, 0.30, 1.05, 0.95, 0.35, 0.10, 0.25, 0.30, 0.45, 0],
		"receive": [1.0, -16.8, 0.4, -8.6, 0.85, 0.40, 0.45, 1.15, 0.75, 0.35, 0.45, 1.10, 0],
		"handshake": [0.9, -16.7, -0.6, -8.6, 0.75, 1.05, 0.45, 0.25, 0.05, 0.12, 0.20, 0.30, 0],
		"fear": [0.7, -15.6, 1.0, -8.2, -0.65, -0.95, 1.85, 2.25, -0.55, -0.85, 1.75, 2.15, 1],
		"shelter": [1.1, -15.8, 0.5, -8.0, -1.25, -1.45, 1.65, 1.85, -1.15, -1.35, 1.55, 1.75, 0],
		"lean": [1.6, -16.6, 0.8, -8.8, -0.15, -0.20, 0.55, 0.65, -0.20, -0.25, 0.65, 0.75, 0],
		"stretch": [1.4, -17.0, 0.0, -9.0, -0.85, -2.45, 0.65, 0.15, -0.80, -2.35, 0.65, 0.15, 0],
		"yawn": [1.4, -16.8, 0.0, -8.6, 0.25, 0.55, 1.45, 2.40, 0.05, -0.25, 0.25, 0.15, 0],
		"clap": [0.65, -16.8, 0.0, -8.8, 0.55, 0.95, 1.10, 1.55, 0.50, 0.90, 1.05, 1.50, 0],
		"cheer": [0.8, -17.6, 0.0, -9.0, -1.95, -2.65, 0.45, 0.15, -1.85, -2.55, 0.45, 0.15, 0],
		"kneel": [1.4, -12.5, 0.0, -8.3, 0.20, 0.30, 0.85, 0.95, 0.15, 0.25, 0.80, 0.90, 2],
		"pray": [1.5, -12.5, 0.0, -8.0, 0.45, 0.55, 1.85, 2.05, 0.40, 0.50, 1.80, 2.00, 2],
		"fish": [1.5, -16.6, -0.4, -8.7, 0.65, 0.85, 0.75, 0.55, 0.55, 0.70, 0.85, 0.65, 0],
		"cook": [0.95, -16.4, -0.4, -8.4, 0.45, 0.80, 1.05, 0.65, 0.25, 0.35, 0.95, 1.05, 0],
		"pound_herbs": [0.75, -16.0, -0.4, -8.3, 0.25, 0.85, 1.35, 0.45, 0.35, 0.45, 1.15, 1.25, 0],
		"chop_wood": [0.85, -15.4, -0.8, -8.2, -1.85, 0.95, 0.55, 0.15, -1.65, 0.85, 0.55, 0.15, 0],
		"lift_crate": [1.2, -14.8, -0.6, -8.2, 0.85, 0.55, 0.45, 1.45, 0.80, 0.50, 0.45, 1.40, 0],
		"repair": [0.8, -15.8, -0.5, -8.3, -0.65, 0.75, 1.15, 0.35, 0.35, 0.45, 1.05, 1.15, 0],
		"brush_horse": [1.0, -16.5, -0.5, -8.6, 0.65, 1.25, 0.85, 0.35, 0.15, 0.25, 0.45, 0.55, 0],
		"bow": [1.2, -15.2, -1.2, -7.6, 0.15, 0.35, 0.35, 0.85, 0.10, 0.25, 0.25, 0.55, 0],
		"salute": [1.1, -17.0, 0.0, -9.0, -0.95, -1.35, 1.85, 2.35, 0.0, 0.05, 0.10, 0.15, 0],
		"laugh": [0.7, -16.3, 0.3, -8.4, 0.15, 0.35, 1.15, 1.55, 0.10, 0.30, 1.10, 1.50, 1],
		"cry": [1.1, -16.2, 0.0, -7.9, 0.45, 0.60, 2.05, 2.35, 0.40, 0.55, 2.00, 2.30, 0],
		"cough": [0.8, -16.0, -0.6, -7.9, 0.35, 0.60, 1.65, 2.25, 0.10, 0.20, 0.45, 0.65, 0],
		"sneeze": [0.9, -15.8, -0.9, -7.7, -0.25, 0.65, 1.25, 2.20, -0.15, 0.35, 0.55, 1.15, 0],
		"sleep": [1.8, -12.0, 0.0, -7.8, 0.25, 0.32, 1.25, 1.35, 0.20, 0.28, 1.20, 1.30, 2],
		"wake": [1.2, -16.4, 0.0, -8.6, 0.20, -1.65, 1.25, 0.35, 0.15, -1.55, 1.20, 0.35, 0],
		"argue": [0.8, -16.5, -0.8, -8.5, 0.45, 1.35, 0.95, 0.25, -0.25, 0.55, 0.85, 0.45, 1],
		"hug": [1.2, -16.6, -0.8, -8.5, 0.85, 1.25, 0.55, 1.15, 0.80, 1.20, 0.55, 1.10, 0],
		"dance": [0.88, -16.2, 0.0, -8.6, -1.15, -2.05, 0.85, 0.35, 0.45, -1.65, 0.65, 0.45, 1],
	}

	for gname: String in specs.keys():
		var p: Array = specs[gname] as Array
		_register_gesture(anims, gname, p)


static func _add_work_and_sit_variants(anims: Dictionary) -> void:
	# Perbaiki Head:position:y pada work_sell agar tetap di leher (-9.0..-8.4)
	if anims.has("work_sell"):
		anims["work_sell"] = [1.4, true, [
			["Torso:position:y", [0.0, 0.35, 0.70, 1.05, 1.40], [-17.0, -16.5, -17.0, -16.5, -17.0]],
			["Torso/Head:position:y", [0.0, 0.35, 0.70, 1.05, 1.40], [-9.0, -8.4, -9.0, -8.4, -9.0]],
			["Torso/ArmFront:pose_angle", [0.0, 0.35, 0.70, 1.05, 1.40], [-0.4, -0.95, -0.55, -0.95, -0.4]],
			["Torso/ArmFront/Forearm:pose_angle", [0.0, 0.35, 0.70, 1.05, 1.40], [-0.7, -1.25, -0.8, -1.25, -0.7]],
		]]

	# sit_back: membelakangi kamera saat duduk di bangku
	anims["sit_back"] = [1.2, true, [
		["Torso:position:y", [0.0], [-12.0]],
		["Torso/LegFront/Shin:pose_angle", [0.0], [3.14]],
		["Torso/LegBack/Shin:pose_angle", [0.0], [3.14]],
		["Torso/LegFront/Shin:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/LegBack/Shin:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/ArmFront:position:y", [0.0], [-6.0]],
		["Torso/ArmBack:position:y", [0.0], [-6.0]],
		["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"],
		["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"],
	]]

	# Varian _front, _up, _back untuk work_farm, work_forge, work_sell
	for wname: String in ["work_farm", "work_forge", "work_sell"]:
		if not anims.has(wname):
			continue
		var base_spec: Array = anims[wname] as Array
		var dur: float = float(base_spec[0])
		var up_tracks: Array = (base_spec[2] as Array).duplicate(true)
		up_tracks.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
		anims[wname + "_up"] = [dur, true, up_tracks]

	var tf_farm: Array = [0.0, 0.45, 0.90]
	anims["work_farm_front"] = [0.9, true, [
		["Torso:position:y", tf_farm, [-15.5, -13.5, -15.5]],
		["Torso/Head:position:y", tf_farm, [-8.6, -7.8, -8.6]],
		["Torso/ArmFront:pose_angle", tf_farm, [0.15, 0.35, 0.15]],
		["Torso/ArmFront/Forearm:pose_angle", tf_farm, [0.85, 0.25, 0.85]],
		["Torso/ArmBack:pose_angle", tf_farm, [-0.15, -0.35, -0.15]],
		["Torso/ArmBack/Forearm:pose_angle", tf_farm, [-0.85, -0.25, -0.85]],
	]]
	var farm_back: Array = (anims["work_farm_front"][2] as Array).duplicate(true)
	farm_back.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
	farm_back.append(["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"])
	anims["work_farm_back"] = [0.9, true, farm_back]

	var tf_forge: Array = [0.0, 0.25, 0.40, 0.50, 0.65, 0.80]
	anims["work_forge_front"] = [0.8, true, [
		["Torso:position:y", tf_forge, [-17.0, -17.6, -17.6, -15.2, -15.6, -17.0]],
		["Torso/Head:position:y", tf_forge, [-9.0, -9.0, -9.0, -8.2, -8.4, -9.0]],
		["Torso/ArmFront:pose_angle", tf_forge, [-0.35, -1.65, -1.80, 0.25, 0.25, -0.35]],
		["Torso/ArmFront/Forearm:pose_angle", tf_forge, [0.85, 0.45, 0.45, 0.35, 0.35, 0.85]],
	]]
	var forge_back: Array = (anims["work_forge_front"][2] as Array).duplicate(true)
	forge_back.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
	forge_back.append(["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"])
	anims["work_forge_back"] = [0.8, true, forge_back]

	var tf_sell: Array = [0.0, 0.35, 0.70, 1.05, 1.40]
	anims["work_sell_front"] = [1.4, true, [
		["Torso:position:y", tf_sell, [-17.0, -16.5, -17.0, -16.5, -17.0]],
		["Torso/Head:position:y", tf_sell, [-9.0, -8.4, -9.0, -8.4, -9.0]],
		["Torso/ArmFront:pose_angle", tf_sell, [-0.20, -0.55, -0.25, -0.55, -0.20]],
		["Torso/ArmFront/Forearm:pose_angle", tf_sell, [0.65, 1.25, 0.75, 1.25, 0.65]],
		["Torso/ArmBack:pose_angle", tf_sell, [0.10, 0.25, 0.15, 0.25, 0.10]],
	]]
	var sell_back: Array = (anims["work_sell_front"][2] as Array).duplicate(true)
	sell_back.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
	sell_back.append(["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"])
	anims["work_sell_back"] = [1.4, true, sell_back]


static func _register_gesture(anims: Dictionary, gname: String, p: Array) -> void:
	var dur: float = float(p[0])
	var ty_mid: float = float(p[1])
	var tx_mid: float = float(p[2])
	var hy_mid: float = maxf(-9.0, float(p[3]))
	var af0: float = float(p[4])
	var af1: float = float(p[5])
	var ff0: float = float(p[6])
	var ff1: float = float(p[7])
	var ab0: float = float(p[8])
	var ab1: float = float(p[9])
	var fb0: float = float(p[10])
	var fb1: float = float(p[11])
	var mode: int = int(p[12])

	var t: Array = [0.0, dur * 0.25, dur * 0.50, dur * 0.75, dur]
	var ty0: float = -12.5 if mode == 2 else -17.0
	var hy0: float = maxf(-9.0, -8.4 if mode == 2 else -9.0)
	var ty_half: float = lerpf(ty0, ty_mid, 0.65)
	var hy_half: float = maxf(-9.0, lerpf(hy0, hy_mid, 0.65))
	var af_m: float = lerpf(af0, af1, 0.55)
	var ff_m: float = lerpf(ff0, ff1, 0.55)
	var ab_m: float = lerpf(ab0, ab1, 0.55)
	var fb_m: float = lerpf(fb0, fb1, 0.55)

	var side_tx: Array = [0.0, tx_mid * 0.6, tx_mid, tx_mid * 0.6, 0.0]
	var front_tx: Array = [0.0, 0.0, 0.0, 0.0, 0.0]
	if mode == 1:
		side_tx = [0.0, tx_mid - 0.5, 0.0, -tx_mid + 0.5, 0.0]
		front_tx = [0.0, -0.8, 0.0, 0.8, 0.0]

	var side_tracks: Array = [
		["Torso:position:x", t, side_tx],
		["Torso:position:y", t, [ty0, ty_mid, ty_half, ty_mid, ty0]],
		["Torso/Head:position:y", t, [hy0, hy_mid, hy_half, hy_mid, hy0]],
		["Torso/ArmFront:pose_angle", t, [af0, af1, af_m, af1, af0]],
		["Torso/ArmFront/Forearm:pose_angle", t, [ff0, ff1, ff_m, ff1, ff0]],
		["Torso/ArmBack:pose_angle", t, [ab0, ab1, ab_m, ab1, ab0]],
		["Torso/ArmBack/Forearm:pose_angle", t, [fb0, fb1, fb_m, fb1, fb0]],
	]
	if mode == 2:
		side_tracks.append(["Torso/LegFront:pose_angle", [0.0], [0.25]])
		side_tracks.append(["Torso/LegBack:pose_angle", [0.0], [0.15]])
		side_tracks.append(["Torso/LegFront/Shin:pose_angle", [0.0], [3.14]])
		side_tracks.append(["Torso/LegBack/Shin:pose_angle", [0.0], [3.14]])
		side_tracks.append(["Torso/LegFront/Shin:show_behind_parent", [0.0], [true], "diskrit"])
		side_tracks.append(["Torso/LegBack/Shin:show_behind_parent", [0.0], [true], "diskrit"])
	elif mode == 1:
		side_tracks.append(["Torso/LegFront:position:y", t, [6.0, 5.0, 6.0, 6.0, 6.0]])
		side_tracks.append(["Torso/LegBack:position:y", t, [6.0, 6.0, 6.0, 5.0, 6.0]])

	anims[gname] = [dur, true, side_tracks]

	var up_tracks: Array = side_tracks.duplicate(true)
	up_tracks.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
	anims[gname + "_up"] = [dur, true, up_tracks]

	# Tampak depan: batasi sudut bahu agar tidak mengangkang kaku keluar siluet,
	# dan cerminkan tanda pada lengan kiri layar (ArmBack).
	var f_af0: float = clampf(af0 * 0.55, -2.2, 0.55)
	var f_af1: float = clampf(af1 * 0.55, -2.5, 0.65)
	var f_afm: float = lerpf(f_af0, f_af1, 0.55)
	var f_ab0: float = -clampf(ab0 * 0.55, -2.2, 0.55)
	var f_ab1: float = -clampf(ab1 * 0.55, -2.5, 0.65)
	var f_abm: float = lerpf(f_ab0, f_ab1, 0.55)
	var f_fb0: float = -fb0
	var f_fb1: float = -fb1
	var f_fbm: float = -fb_m

	var front_tracks: Array = [
		["Torso:position:x", t, front_tx],
		["Torso:position:y", t, [ty0, ty_mid, ty_half, ty_mid, ty0]],
		["Torso/Head:position:y", t, [hy0, hy_mid, hy_half, hy_mid, hy0]],
		["Torso/ArmFront:pose_angle", t, [f_af0, f_af1, f_afm, f_af1, f_af0]],
		["Torso/ArmFront/Forearm:pose_angle", t, [ff0, ff1, ff_m, ff1, ff0]],
		["Torso/ArmBack:pose_angle", t, [f_ab0, f_ab1, f_abm, f_ab1, f_ab0]],
		["Torso/ArmBack/Forearm:pose_angle", t, [f_fb0, f_fb1, f_fbm, f_fb1, f_fb0]],
	]
	if mode == 2:
		front_tracks.append(["Torso/LegFront/Shin:pose_angle", [0.0], [3.14]])
		front_tracks.append(["Torso/LegBack/Shin:pose_angle", [0.0], [3.14]])
		front_tracks.append(["Torso/LegFront/Shin:show_behind_parent", [0.0], [true], "diskrit"])
		front_tracks.append(["Torso/LegBack/Shin:show_behind_parent", [0.0], [true], "diskrit"])
	elif mode == 1:
		front_tracks.append(["Torso/LegFront:position:y", t, [6.0, 5.0, 6.0, 6.0, 6.0]])
		front_tracks.append(["Torso/LegBack:position:y", t, [6.0, 6.0, 6.0, 5.0, 6.0]])

	anims[gname + "_front"] = [dur, true, front_tracks]

	var back_tracks: Array = front_tracks.duplicate(true)
	back_tracks.append(["Torso/ArmFront:show_behind_parent", [0.0], [true], "diskrit"])
	back_tracks.append(["Torso/ArmBack:show_behind_parent", [0.0], [true], "diskrit"])
	anims[gname + "_back"] = [dur, true, back_tracks]

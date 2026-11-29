extends SceneTree
## Bangun ulang animasi jalan & pukul rig prototipe (systems/player/player_rig.tscn) lewat API Animation Godot,
## lalu simpan kembali adegannya. Ubah pose di ANIMS di bawah, bukan di .tscn.
## Jalankan: Godot --headless --path godot --script res://tools/build_rig_anims.gd
##
## Aturan pose: kaki jalan digeser/diangkat, TIDAK diputar (memutar piksel memecah garis tepi jadi serpihan);
## pukulan memakai lengan di sisi arah hadap dan menyalakan show_behind_parent=false selama pukulan agar lengan
## tetap menempel di bahu.

const SCENE_PATH: String = "res://systems/player/player_rig.tscn"
const R: String = "PixelViewport/Rig/"
const T5: Array = [0.0, 0.12, 0.24, 0.36, 0.48]   # jalan: kontak – lewat – kontak – lewat – kontak
const TP: Array = [0.0, 0.05, 0.10, 0.18, 0.26]   # pukul: siap – ancang – kena – tahan – kembali

## nama: [panjang, berulang, [[jalur, waktu, nilai, (opsional) "diskrit"], ...]]
var ANIMS: Dictionary = {
	"walk": [0.48, true, [   # samping (barat; timur = dicerminkan)
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:x", T5, [1, -1, -3, -1, 1]],
		["Torso/LegBack:position:x", T5, [-1, 1, 3, 1, -1]],
		["Torso/LegFront:position:y", T5, [6, 5, 6, 6, 6]],
		["Torso/LegBack:position:y", T5, [6, 6, 6, 5, 6]],
		["Torso/LegFront:rotation", [0.0], [0.0]],
		["Torso/LegBack:rotation", [0.0], [0.0]],
		["Torso/ArmFront:rotation", T5, [0.35, 0.0, -0.35, 0.0, 0.35]],
		["Torso/ArmBack:rotation", T5, [-0.35, 0.0, 0.35, 0.0, -0.35]],
	]],
	"walk_diag": [0.48, true, [   # serong: pivot dasar kaki x = -3 (belakang) & +4 (depan)
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:x", T5, [5, 4, 2, 4, 5]],
		["Torso/LegBack:position:x", T5, [-4, -3, -1, -3, -4]],
		["Torso/LegFront:position:y", T5, [6, 4.5, 6, 6.5, 6]],
		["Torso/LegBack:position:y", T5, [6, 6.5, 6, 4.5, 6]],
		["Torso/LegFront:rotation", [0.0], [0.0]],
		["Torso/LegBack:rotation", [0.0], [0.0]],
		["Torso/ArmFront:rotation", T5, [0.3, 0.0, -0.3, 0.0, 0.3]],
		["Torso/ArmBack:rotation", T5, [-0.3, 0.0, 0.3, 0.0, -0.3]],
	]],
	"walk_front": [0.48, true, [   # depan/belakang: kaki bergantian terangkat (memendek), lengan berayun
		["Torso:position:y", T5, [-17, -18, -17, -18, -17]],
		["Torso/LegFront:position:y", T5, [6, 4, 6, 6, 6]],
		["Torso/LegFront:scale:y", T5, [1.0, 0.8, 1.0, 1.0, 1.0]],
		["Torso/LegBack:position:y", T5, [6, 6, 6, 4, 6]],
		["Torso/LegBack:scale:y", T5, [1.0, 1.0, 1.0, 0.8, 1.0]],
		["Torso/LegFront:rotation", [0.0], [0.0]],
		["Torso/LegBack:rotation", [0.0], [0.0]],
		["Torso/ArmFront:rotation", T5, [0.22, 0.0, -0.22, 0.0, 0.22]],
		["Torso/ArmBack:rotation", T5, [-0.22, 0.0, 0.22, 0.0, -0.22]],
		["Torso/ArmFront:scale:y", T5, [1.0, 1.0, 0.9, 1.0, 1.0]],
		["Torso/ArmBack:scale:y", T5, [0.9, 1.0, 1.0, 1.0, 0.9]],
	]],
	"punch_side": [0.26, false, [   # kepalan lurus ke depan
		["Torso:rotation", TP, [0.0, 0.06, -0.08, -0.06, 0.0]],
		["Torso:position:y", TP, [-17, -17.5, -16.5, -16.5, -17]],
		["Torso/ArmFront:rotation", TP, [0.0, -0.5, 1.5, 1.45, 0.0]],
		["Torso/ArmBack:rotation", TP, [0.0, 0.15, -0.3, -0.25, 0.0]],
	]],
	"punch_diag_down": [0.26, false, [   # serong bawah: lengan sisi arah hadap ke kiri-bawah, di depan badan
		["Torso:rotation", TP, [0.0, 0.05, -0.07, -0.05, 0.0]],
		["Torso:position:y", TP, [-17, -17.5, -16.5, -16.5, -17]],
		["Torso/ArmBack:rotation", TP, [0.0, -0.3, 0.85, 0.8, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.22], [true, false, true], "diskrit"],
		["Torso/ArmFront:rotation", TP, [0.0, 0.15, -0.25, -0.2, 0.0]],
	]],
	"punch_diag_up": [0.26, false, [   # serong atas (membelakangi): lengan kiri terangkat ke kiri-atas
		["Torso:rotation", TP, [0.0, 0.05, -0.07, -0.05, 0.0]],
		["Torso:position:y", TP, [-17, -17, -18, -18, -17]],
		["Torso/ArmBack:rotation", TP, [0.0, -0.3, 2.2, 2.1, 0.0]],
		["Torso/ArmBack:show_behind_parent", [0.0, 0.05, 0.22], [true, false, true], "diskrit"],
		["Torso/ArmFront:rotation", TP, [0.0, 0.15, -0.25, -0.2, 0.0]],
	]],
	"punch_front": [0.26, false, [   # ke arah kamera: kepalan maju ke depan perut, lengan memanjang
		["Torso:position:y", TP, [-17, -17.5, -16, -16, -17]],
		["Torso/ArmFront:position:y", TP, [-5, -5.5, -4, -4, -5]],
		["Torso/ArmFront:scale:y", TP, [1.0, 0.9, 1.2, 1.15, 1.0]],
		["Torso/ArmFront:rotation", TP, [0.0, -0.2, 0.5, 0.45, 0.0]],
		["Torso/ArmBack:rotation", TP, [0.0, -0.15, 0.2, 0.15, 0.0]],
	]],
	"punch_back": [0.26, false, [   # membelakangi: lengan kanan terangkat lurus ke depan-atas, sedikit memendek
		["Torso:position:y", TP, [-17, -16.5, -18, -18, -17]],
		["Torso/ArmFront:rotation", TP, [0.0, 0.25, -2.5, -2.4, 0.0]],
		["Torso/ArmFront:scale:y", TP, [1.0, 1.0, 0.9, 0.9, 1.0]],
		["Torso/ArmBack:rotation", TP, [0.0, 0.1, -0.2, -0.15, 0.0]],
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

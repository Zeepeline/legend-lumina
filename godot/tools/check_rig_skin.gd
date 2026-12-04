extends SceneTree
## Alat verifikasi keutuhan skin rig (menutup temuan R7 di docs/AGENT_REVIEW.md).
## Mendukung skin PixelKitRig (35 skin), mode SKIN=all, dan skin PlayerRig lama (`rig.json`).
## Pemakaian:
##   SKIN=bandit2_v7 Godot --headless --path godot --script res://tools/check_rig_skin.gd
##   SKIN=all        Godot --headless --path godot --script res://tools/check_rig_skin.gd

const PIXEL_KIT_SCENE_PATH: String = "res://systems/player/pixel_kit_rig.tscn"
const PLAYER_RIG_SCENE_PATH: String = "res://systems/player/player_rig.tscn"

var _done: bool = false


func _process(_delta: float) -> bool:
	if _done:
		return true
	_done = true
	var skin_arg: String = OS.get_environment("SKIN").strip_edges()
	if skin_arg.is_empty():
		skin_arg = "all"

	var errors: Array[String] = []
	var checked_count: int = 0

	if skin_arg == "all":
		var all_skins: Array[String] = _discover_pixel_kit_skins()
		if all_skins.is_empty():
			errors.append("Tidak ada skin PixelKitRig ditemukan di res://assets/rig/")
		for sid: String in all_skins:
			checked_count += 1
			_check_pixel_kit_skin(sid, errors)
		_check_base_player_rig(errors)
	else:
		checked_count = 1
		var pkr_meta: String = "res://assets/rig/%s/anim_meta.json" % skin_arg
		if FileAccess.file_exists(pkr_meta):
			_check_pixel_kit_skin(skin_arg, errors)
		else:
			_check_legacy_player_rig_skin(skin_arg, errors)

	if errors.is_empty():
		print_rich("[color=green]OK check_rig_skin (%s, %d skin): semua potongan menyambung[/color]" % [skin_arg, checked_count])
		quit(0)
	else:
		for msg: String in errors:
			print_rich("[color=red]FAIL check_rig_skin: %s[/color]" % msg)
		quit(1)
	return true


func _discover_pixel_kit_skins() -> Array[String]:
	var found: Array[String] = []
	var dir: DirAccess = DirAccess.open("res://assets/rig")
	if dir == null:
		return found
	dir.list_dir_begin()
	var entry: String = dir.get_next()
	while not entry.is_empty():
		if dir.current_is_dir() and not entry.begins_with("."):
			if FileAccess.file_exists("res://assets/rig/%s/anim_meta.json" % entry):
				found.append(entry)
		entry = dir.get_next()
	dir.list_dir_end()
	found.sort()
	return found


func _check_pixel_kit_skin(skin_id: String, errors: Array[String]) -> void:
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % skin_id
	if not FileAccess.file_exists(meta_path):
		errors.append("%s: anim_meta.json tidak ditemukan" % skin_id)
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not (parsed is Dictionary):
		errors.append("%s: anim_meta.json tidak valid" % skin_id)
		return
	var meta: Dictionary = parsed as Dictionary
	var feet_y: int = int(meta.get("feet_y", 0))
	if feet_y < 70 or feet_y > 73:
		errors.append("%s: feet_y=%d di luar rentang 70..73" % [skin_id, feet_y])

	var sheet_path: String = "res://assets/rig/%s/sheet.png" % skin_id
	var sheet_tex: Texture2D = ResourceLoader.load(sheet_path) as Texture2D
	if sheet_tex == null:
		errors.append("%s: sheet.png gagal dimuat" % skin_id)
		return
	var sh_sz: Vector2 = sheet_tex.get_size()
	if sh_sz.x > 1024.0 or sh_sz.y > 1024.0:
		errors.append("%s: sheet.png %.0fx%.0f > 1024x1024" % [skin_id, sh_sz.x, sh_sz.y])

	var combat_path: String = "res://assets/rig/%s/combat.png" % skin_id
	if FileAccess.file_exists(combat_path):
		var cb_tex: Texture2D = ResourceLoader.load(combat_path) as Texture2D
		if cb_tex == null:
			errors.append("%s: combat.png gagal dimuat" % skin_id)
		else:
			var cb_sz: Vector2 = cb_tex.get_size()
			if cb_sz.x > 1024.0 or cb_sz.y > 1024.0:
				errors.append("%s: combat.png %.0fx%.0f > 1024x1024" % [skin_id, cb_sz.x, cb_sz.y])

	var pkr_scene: PackedScene = ResourceLoader.load(PIXEL_KIT_SCENE_PATH) as PackedScene
	if pkr_scene == null:
		errors.append("pixel_kit_rig.tscn gagal dimuat")
		return
	var pkr: PixelKitRig = pkr_scene.instantiate() as PixelKitRig
	pkr.skin = skin_id
	root.add_child(pkr)
	if not pkr._ready_ok or pkr._sprite.texture == null:
		errors.append("%s: PixelKitRig gagal inisialisasi" % skin_id)
	else:
		var pr: Rect2 = pkr.get_portrait_rect()
		if pr.size.x <= 0.0 or pr.size.y <= 0.0 or pr.position.x + pr.size.x > sh_sz.x or pr.position.y + pr.size.y > sh_sz.y:
			errors.append("%s: portrait_rect %s di luar sheet %.0fx%.0f" % [skin_id, str(pr), sh_sz.x, sh_sz.y])
		var anims: Dictionary = meta.get("animations", {}) as Dictionary
		for dname: String in PixelKitRig.DIRS:
			pkr.face_dir(dname)
			for act_k: Variant in anims.keys():
				var act_name: String = String(act_k)
				pkr.play(act_name)
				if pkr._sprite.texture == null or pkr._sprite.region_rect.size.x <= 0.0:
					errors.append("%s: frame kosong pada %s_%s" % [skin_id, dname, act_name])
					break
	root.remove_child(pkr)
	pkr.free()


func _check_base_player_rig(errors: Array[String]) -> void:
	var rig_scene: PackedScene = ResourceLoader.load(PLAYER_RIG_SCENE_PATH) as PackedScene
	if rig_scene == null:
		errors.append("player_rig.tscn gagal dimuat")
		return
	var inst: Node2D = rig_scene.instantiate() as Node2D
	inst.set(&"controlled", false)
	root.add_child(inst)
	var required_nodes: Array[NodePath] = [
		^"PixelViewport/Rig/Torso",
		^"PixelViewport/Rig/Torso/Head",
		^"PixelViewport/Rig/Torso/ArmFront",
		^"PixelViewport/Rig/Torso/ArmFront/Forearm",
		^"PixelViewport/Rig/Torso/ArmBack",
		^"PixelViewport/Rig/Torso/ArmBack/Forearm",
		^"PixelViewport/Rig/Torso/LegFront",
		^"PixelViewport/Rig/Torso/LegFront/Shin",
		^"PixelViewport/Rig/Torso/LegBack",
		^"PixelViewport/Rig/Torso/LegBack/Shin",
	]
	for np: NodePath in required_nodes:
		if inst.get_node_or_null(np) == null:
			errors.append("player_rig.tscn kehilangan sendi %s" % String(np))
	root.remove_child(inst)
	inst.free()


func _check_legacy_player_rig_skin(skin_id: String, errors: Array[String]) -> void:
	var base_dir: String = "res://assets/rig/%s" % skin_id
	for req_f: String in ["rig.json", "parts_fill.png", "limbs_rot.png"]:
		var fpath: String = "%s/%s" % [base_dir, req_f]
		if not FileAccess.file_exists(fpath):
			errors.append("%s: berkas rig lama '%s' tidak ditemukan" % [skin_id, req_f])
	if not errors.is_empty():
		return
	var rig_scene: PackedScene = ResourceLoader.load(PLAYER_RIG_SCENE_PATH) as PackedScene
	if rig_scene == null:
		errors.append("player_rig.tscn gagal dimuat")
		return
	var inst: Node2D = rig_scene.instantiate() as Node2D
	inst.set(&"controlled", false)
	inst.set(&"skin", skin_id)
	root.add_child(inst)
	for limb_pair: Array in [
		[^"PixelViewport/Rig/Torso/ArmFront", ^"PixelViewport/Rig/Torso/ArmFront/Forearm"],
		[^"PixelViewport/Rig/Torso/ArmBack", ^"PixelViewport/Rig/Torso/ArmBack/Forearm"],
		[^"PixelViewport/Rig/Torso/LegFront", ^"PixelViewport/Rig/Torso/LegFront/Shin"],
		[^"PixelViewport/Rig/Torso/LegBack", ^"PixelViewport/Rig/Torso/LegBack/Shin"],
	]:
		var upper: Node2D = inst.get_node_or_null(limb_pair[0] as NodePath) as Node2D
		var lower: Node2D = inst.get_node_or_null(limb_pair[1] as NodePath) as Node2D
		if upper == null or lower == null:
			errors.append("%s: sendi ruas hilang (%s)" % [skin_id, str(limb_pair[1])])
		elif lower.position.length() > 14.0:
			errors.append("%s: ruas %s lepas terlalu jauh (%.1f px)" % [skin_id, str(limb_pair[1]), lower.position.length()])
	root.remove_child(inst)
	inst.free()

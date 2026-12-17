extends SceneTree
## Warga cerita hari pertama punya wujud sendiri (jenggot, celemek, kulit, mata) di peta dan di potret dialog.

const RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const LAYERS_DIR: String = "res://assets/rig_3d_v2/layers/"
const NPCS: PackedStringArray = ["BuRina", "PendudukPenebang", "TetuaBram"]
const NEW_ITEMS: PackedStringArray = ["hair_elder", "hair_woodsman", "hair_kerchief", "top_apron"]

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, label: String) -> void:
	if ok:
		_passed += 1
	else:
		_failed += 1
		print("FAIL: ", label)


func _run() -> void:
	_check_sheets()
	var seen: Array[CharacterAppearance] = [GameStateStore.default_appearance_for(GameStateStore.DEFAULT_HERO_PRESET)]
	var portraits: Array[PackedByteArray] = []
	for key: String in NPCS:
		var rig: PixelKitRig = RIG_SCENE.instantiate() as PixelKitRig
		rig.use_v2_visual = true
		rig.v2_outfit_key = key
		root.add_child(rig)
		await process_frame
		var v2: ModularCharacterV2 = rig.get_v2_visual()
		var look: CharacterAppearance = v2.current_appearance()
		for other: CharacterAppearance in seen:
			_check(look.item_in("hair") != other.item_in("hair"), "%s punya rambut sendiri" % key)
		seen.append(look)
		var body: Sprite2D = v2.get_node(^"BaseBody") as Sprite2D
		var mat: ShaderMaterial = body.material as ShaderMaterial
		_check(mat != null and mat.get_shader_parameter(&"eye_color") == V2ItemCatalog.eye_color(look.eyes), "%s warna mata" % key)
		_check(mat.get_shader_parameter(&"skin_tint") == V2ItemCatalog.skin_tint(look.skin), "%s warna kulit" % key)
		_check(v2.weapon_style == ("staff" if key == "TetuaBram" else "none"), "%s benda di tangan (%s)" % [key, v2.weapon_style])
		for anim: String in ["idle", "walk", "talk", "farm_hoe"]:
			v2.play_anim(anim, 0, true)
			_check((v2.get_node(^"HairFront") as Sprite2D).visible and (v2.get_node(^"Top") as Sprite2D).visible, "%s layer %s" % [key, anim])
		# Masuk lalu keluar air tidak boleh menghapus warna kulit.
		v2.set_water_clip(true, -15.0)
		v2.set_water_clip(false)
		_check(body.material == mat and not bool(mat.get_shader_parameter(&"water_on")), "%s tetap berwarna setelah dari air" % key)
		var tex: Texture2D = V2Portrait.for_npc(key)
		_check(tex != null and tex.get_size() == Vector2(22, 22), "%s potret dialog" % key)
		var bytes: PackedByteArray = tex.get_image().get_data()
		_check(not portraits.has(bytes), "%s potretnya berbeda" % key)
		portraits.append(bytes)
		tex.get_image().save_png(OS.get_environment("PORTRAIT_OUT") + key + ".png") if OS.has_environment("PORTRAIT_OUT") else OK
		rig.queue_free()
	_check(V2Portrait.for_npc("TidakAda") == null, "NPC tanpa outfit memakai potret lama")
	print("TEST_NPC_V2_IDENTITY: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _check_sheets() -> void:
	const ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")
	var anims: Array = ["idle", "walk", "run"]
	anims.append_array(ActionMotion.POSES.keys())
	for id: String in NEW_ITEMS:
		var d: V2ItemDef = V2ItemCatalog.get_def(id)
		_check(d != null, "%s terdaftar" % id)
		for anim: String in anims:
			for part: String in (["front", "back"] if d.split_back else [""]):
				_check(ResourceLoader.exists(d.layer_path(LAYERS_DIR, anim, part)), "%s %s %s" % [id, anim, part])

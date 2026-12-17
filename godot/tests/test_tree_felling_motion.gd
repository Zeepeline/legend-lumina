extends SceneTree
## Menebang pohon: ayunan kapak dua tangan, kayu jatuh & dipungut, dan tersimpan bila belum dipungut.

const PLAYER: PackedScene = preload("res://systems/player/player.tscn")
const TREE_SCENE: PackedScene = preload("res://systems/world/sprout_tree.tscn")

var _passed: int = 0
var _failed: int = 0
var _started: bool = false


func _process(_delta: float) -> bool:
	if not _started:
		_started = true
		_run()
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]TREE_FELLING FAIL: %s[/color]" % msg)


func _run() -> void:
	if SaveService.ref != null:
		SaveService.ref.auto_save_suppressed = true
	var gs: GameStateStore = GameStateStore.ref
	gs.owned_weapons = [&"wood_axe", &"starter_sword"]
	gs.equipped_weapon_id = &"wood_axe"
	var stage: Node2D = Node2D.new()
	root.add_child(stage)
	var tree_node: SproutTree = _add_tree(stage)
	var pl: Player = PLAYER.instantiate() as Player
	stage.add_child(pl)
	pl.global_position = Vector2(176.0, 202.0)
	pl.update_facing(Vector2.RIGHT)
	await _physics(4)

	_assert(pl.find_chop_target() == tree_node, "pohon di depan terdeteksi")
	pl.update_facing(Vector2.LEFT)
	_assert(pl.find_chop_target() == null, "membelakangi pohon: serangan biasa")
	pl.update_facing(Vector2.RIGHT)
	gs.equipped_weapon_id = &"starter_sword"
	_assert(pl.find_chop_target() == null, "pedang tidak menebang")
	gs.equipped_weapon_id = &"wood_axe"

	var visual: ModularCharacterV2 = pl.get_pixel_rig().get_v2_visual()
	for swing: int in 4:
		gs.stamina = gs.max_stamina
		var left: int = tree_node.chop_hits_remaining()
		_assert(pl.try_start_attack() and pl.state_machine.is_in(&"Chop"), "ayunan %d masuk gerakan menebang" % swing)
		await _physics(4)
		_assert(visual.current_anim == "farm_hoe" and visual._spr_prop.texture.resource_path.ends_with("wood_axe_hand_rot.png"), "kapak dipegang dua tangan")
		_assert(tree_node.chop_hits_remaining() == left, "belum kena sebelum kapak turun")
		for _i: int in 90:
			await physics_frame
			if not pl.state_machine.is_in(&"Chop"):
				break
		_assert(pl.state_machine.is_in(&"Idle"), "kembali berdiri")
		_assert(tree_node.is_felled() or tree_node.chop_hits_remaining() < left, "tebasan %d mengenai batang" % swing)
		if tree_node.is_felled():
			break
	await process_frame
	_assert(tree_node.is_felled(), "tumbang paling lama 4 tebasan")
	_assert(is_equal_approx(pl.get_pixel_rig().playback_speed, 1.0), "kecepatan animasi normal")
	pl.get_pixel_rig().restart("farm_hoe")
	await process_frame
	_assert(visual._spr_prop.texture.resource_path.ends_with("prop_hoe_hand_rot.png"), "mencangkul tetap memakai cangkul")

	# Belum dipungut -> simpan, muat ulang peta: kayunya masih ada.
	_assert(gs.get_item_count(&"wood") == 0, "kayu belum masuk tas")
	gs.flags = JSON.parse_string(JSON.stringify(gs.flags)) as Dictionary
	tree_node.free()
	tree_node = _add_tree(stage)
	await _physics(3)
	var pile: WoodLogPile = tree_node._log_pile
	_assert(tree_node.is_felled() and pile != null, "kayu masih tergeletak setelah muat ulang")
	_assert(pile.get_prompt_text() == "Pungut Kayu", "teks tombol: %s" % pile.get_prompt_text())
	pl.global_position = pile.global_position + Vector2(-14.0, 0.0)
	pile.interact(pl)
	await process_frame
	_assert(visual.current_anim == "pickup", "MC membungkuk memungut")
	for _i: int in 240:
		await physics_frame
		if not is_instance_valid(pile):
			break
	_assert(gs.get_item_count(&"wood") == 3 and not is_instance_valid(pile), "3 kayu masuk tas")
	_assert(WoodLogPile.stored(gs, tree_node.get_chop_cooldown_id()) == 0, "catatan kayu terhapus")

	# Ada musuh dekat: kapak kembali jadi serangan biasa.
	tree_node.regrow_tree(false)
	pl.global_position = Vector2(176.0, 202.0)
	pl.update_facing(Vector2.RIGHT)
	await _physics(3)
	_assert(pl.find_chop_target() == tree_node, "pohon yang tumbuh lagi bisa ditebang")
	var foe: Node2D = Node2D.new()
	foe.add_to_group(&"enemies")
	stage.add_child(foe)
	foe.global_position = pl.global_position + Vector2(-60.0, 0.0)
	_assert(pl.find_chop_target() == null, "ada musuh dekat: serangan kapak biasa")
	stage.free()
	print("TEST_TREE_FELLING_MOTION: %d lolos, %d gagal" % [_passed, _failed])
	quit(1 if _failed > 0 else 0)


func _add_tree(stage: Node2D) -> SproutTree:
	var t: SproutTree = TREE_SCENE.instantiate() as SproutTree
	t.name = "NatTree_Test"
	t.variant = "tall_dark"
	t.position = Vector2(200.0, 200.0)
	stage.add_child(t)
	return t


func _physics(n: int) -> void:
	for _i: int in n:
		await physics_frame

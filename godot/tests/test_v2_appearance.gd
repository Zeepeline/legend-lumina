extends SceneTree
## Regresi busana V2: pasang/lepas item, tabel outfit skin/NPC, zirah mengubah tampilan pemain,
## dan penyimpanan busana (save v5 + migrasi v4).

const PLAYER_SCENE_PATH: String = "res://systems/player/player.tscn"
const RIG_SCENE_PATH: String = "res://systems/player/pixel_kit_rig.tscn"
const TEST_DIR: String = "user://test_v2_appearance_saves"
const SLOT: int = 96

var _failures: Array[String] = []


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	_check_equip_api()
	_check_outfit_table()
	await _check_rig_npc_override()
	await _check_player_armor()
	_check_save_roundtrip()
	_check_migration()
	for f: String in _failures:
		print_rich("[color=red]FAIL: %s[/color]" % f)
	if _failures.is_empty():
		print_rich("[color=green]PASS test_v2_appearance[/color]")
	quit(0 if _failures.is_empty() else 1)


func _expect(ok: bool, msg: String) -> void:
	if not ok:
		_failures.append(msg)


func _top_path(mc: ModularCharacterV2) -> String:
	var spr: Sprite2D = mc.get_node("Top") as Sprite2D
	return spr.texture.resource_path.get_file() if spr.visible and spr.texture != null else ""


func _check_equip_api() -> void:
	var mc: ModularCharacterV2 = ModularCharacterV2.new()
	root.add_child(mc)
	_expect(mc.equip("top_iron_armor", "steel"), "equip item valid harus berhasil")
	_expect(_top_path(mc).begins_with("top_iron_armor_"), "layer zirah harus tampil setelah equip")
	_expect(mc.current_appearance().color_in("top") == "steel", "warna equip harus tersimpan")
	_expect(not mc.equip("top_tidak_ada"), "equip item tak dikenal harus ditolak")
	_expect(not mc.equip("weapon_sword"), "senjata bukan busana")
	_expect(_top_path(mc).begins_with("top_iron_armor_"), "equip gagal tidak boleh mengubah tampilan")
	_expect(mc.unequip("top"), "unequip slot terisi harus berhasil")
	_expect(_top_path(mc) == "", "layer harus hilang setelah unequip")
	_expect(not mc.unequip("top"), "unequip slot kosong mengembalikan false")
	mc.free()


func _check_outfit_table() -> void:
	for skin: String in DirAccess.get_directories_at("res://assets/rig"):
		if not FileAccess.file_exists("res://assets/rig/%s/anim_meta.json" % skin):
			continue
		var look: CharacterAppearance = CharacterAppearance.from_config(V2ItemCatalog.outfit_config(skin))
		_expect(look.items.size() == CharacterAppearance.SLOTS.size(), "skin %s belum punya outfit lengkap di outfits.json" % skin)
	_expect(V2ItemCatalog.outfit_config("skin_tidak_ada").is_empty(), "skin tak terdaftar harus jatuh ke cadangan")


func _check_rig_npc_override() -> void:
	var npcs: Dictionary = V2ItemCatalog._outfits["npcs"] as Dictionary
	npcs["NpcUji"] = {"preset": "mage_robe", "top_color": "navy"}
	var rig: PixelKitRig = (load(RIG_SCENE_PATH) as PackedScene).instantiate() as PixelKitRig
	rig.use_v2_visual = true
	rig.skin = "farmer_v7"
	rig.v2_outfit_key = "NpcUji"
	root.add_child(rig)
	await process_frame
	var look: CharacterAppearance = rig.get_v2_visual().current_appearance()
	_expect(look.item_in("top") == "top_mage_robe" and look.color_in("top") == "navy", "outfit per NPC harus menang atas outfit skin")
	npcs.erase("NpcUji")
	rig.set_skin("village_guard_v7")
	rig.play("walk")
	look = rig.get_v2_visual().current_appearance()
	_expect(look.item_in("top") == "top_iron_armor", "ganti skin harus mengganti outfit")
	rig.queue_free()


func _check_player_armor() -> void:
	var gs: GameStateStore = GameStateStore.ref
	gs.reset()
	var player: Node = (load(PLAYER_SCENE_PATH) as PackedScene).instantiate()
	root.add_child(player)
	await process_frame
	var rig: PixelKitRig = player.get("_pixel_rig") as PixelKitRig
	var mc: ModularCharacterV2 = rig.get_v2_visual()
	_expect(_top_path(mc).begins_with("top_tunic_"), "awal permainan: pakaian dasar Arka")
	var want: Dictionary = {"leather_vest": "top_leather_vest_", "iron_chainmail": "top_iron_armor_", "stone_armor": "top_iron_armor_"}
	for aid: String in want:
		gs.owned_armors.append(StringName(aid))
		_expect(gs.equip_armor(StringName(aid)), "equip_armor %s" % aid)
		_expect(_top_path(mc).begins_with(str(want[aid])), "%s harus langsung tampil, dapat '%s'" % [aid, _top_path(mc)])
		_expect(mc.top_color == ItemDatabase.get_armor(StringName(aid)).visual_color, "%s: warna salah" % aid)
	_expect(gs.appearance.item_in("top") == "top_tunic", "zirah tidak boleh menimpa pakaian dasar tersimpan")
	gs.equip_armor(&"cloth_tunic")
	_expect(_top_path(mc).begins_with("top_tunic_"), "kembali ke pakaian dasar setelah zirah dilepas")
	gs.set_hero_preset(&"ksatria_perak")
	_expect(_top_path(mc).begins_with("top_iron_armor_"), "ganti hero harus mengganti pakaian dasar")
	player.queue_free()
	await process_frame


func _check_save_roundtrip() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var sv: SaveService = SaveService.ref
	gs.reset()
	gs.appearance.wear("hair_long", "blonde")
	gs.appearance.remove("boots")
	var saved: CharacterAppearance = gs.appearance.copy()
	_expect(sv.save_slot(SLOT, TEST_DIR), "save_slot v5")
	gs.reset()
	_expect(not gs.appearance.same_as(saved), "reset mengembalikan busana bawaan")
	_expect(sv.load_slot(SLOT, TEST_DIR) and gs.appearance.same_as(saved), "busana harus utuh setelah save/load")
	sv.delete_slot(SLOT, TEST_DIR)
	DirAccess.remove_absolute(TEST_DIR)
	gs.reset()


func _check_migration() -> void:
	var sv: SaveService = SaveService.ref
	var out: Dictionary = sv.migrate({"version": 4, "state": {"gold": 12, "hero_preset_id": "ksatria_perak"}})
	var st: Dictionary = out["state"] as Dictionary
	_expect(int(out["version"]) == 5 and int(st["gold"]) == 12, "v4 naik ke v5 tanpa mengubah data lain")
	var look: CharacterAppearance = CharacterAppearance.from_dict(st.get("appearance", {}) as Dictionary, CharacterAppearance.new())
	_expect(look.item_in("top") == "top_iron_armor", "migrasi memakai outfit preset hero")
	var fallback: CharacterAppearance = GameStateStore.default_appearance_for(&"arka_asli")
	var broken: CharacterAppearance = CharacterAppearance.from_dict({"top": {"item": "top_hilang"}, "hair": 5}, fallback)
	_expect(broken.same_as(fallback), "data busana rusak harus jatuh ke bawaan")

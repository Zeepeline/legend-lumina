extends SceneTree
## QA Live Playtest Runner — Legenda Lumina (Godot 4.7.2)
## Menjalankan res://main.tscn secara langsung (mode render penuh), memainkan input nyata,
## mengambil screenshot sebanyak mungkin (Title, Prolog, UI, Tempur semua senjata/kombo/charge/skill,
## eksplorasi benua/kota/bioma/interior/cuaca), dan mencatat anomali runtime & UI.

const MAIN_SCENE: PackedScene = preload("res://main.tscn")

var _main: Node = null
var _run_id: int = 1
var _out_dir: String = "/tmp/lumina_qa"
var _shot_idx: int = 0
var _findings: Array[String] = []
var _held_actions: Array[StringName] = []


func _init() -> void:
	var env_run: String = OS.get_environment("QA_RUN")
	if env_run.is_valid_int():
		_run_id = int(env_run)
	var env_out: String = OS.get_environment("QA_OUT")
	if not env_out.is_empty():
		_out_dir = env_out
	DirAccess.make_dir_recursive_absolute(_out_dir)
	call_deferred(&"_start_qa")


func _start_qa() -> void:
	DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
	DisplayServer.window_set_size(Vector2i(960, 540))
	print_rich("[color=cyan][QA LIVE RUN %d][/color] Memulai boot res://main.tscn -> output: %s" % [_run_id, _out_dir])
	_main = MAIN_SCENE.instantiate()
	root.add_child(_main)
	match _run_id:
		1:
			await _run_1_boot_prolog_village_ui()
		2:
			await _run_2_combat_weapons_skills()
		3:
			await _run_3_world_biomes_cities_systems()
		4:
			await _run_4_post_fix_verification()
		_:
			await _run_1_boot_prolog_village_ui()
	_release_all_inputs()
	print_rich("[color=green][QA LIVE RUN %d SELESAI][/color] Total screenshot: %d | Total catatan otomatis: %d" % [_run_id, _shot_idx, _findings.size()])
	for item: String in _findings:
		print_rich("[color=orange][QA_FINDING][/color] %s" % item)
	_cleanup_and_quit()


func _cleanup_and_quit() -> void:
	var bw: BenuaWorld = SceneService.ref.get_benua_world() if SceneService.ref != null else null
	if bw != null and is_instance_valid(bw):
		bw.cleanup()
	if _main != null and is_instance_valid(_main):
		_main.queue_free()
	await _wait_frames(3)
	quit(0)


func _wait_frames(count: int) -> void:
	for _i: int in range(count):
		await process_frame


func _wait_seconds(sec: float) -> void:
	var elapsed: float = 0.0
	var start_ms: int = Time.get_ticks_msec()
	while elapsed < sec:
		await process_frame
		elapsed = float(Time.get_ticks_msec() - start_ms) / 1000.0


func _tap_action(action: StringName, hold_sec: float = 0.08) -> void:
	_press_action(action)
	await _wait_seconds(hold_sec)
	_release_action(action)


func _press_action(action: StringName) -> void:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action
	ev.pressed = true
	ev.strength = 1.0
	Input.parse_input_event(ev)
	if not _held_actions.has(action):
		_held_actions.append(action)


func _release_action(action: StringName) -> void:
	var ev: InputEventAction = InputEventAction.new()
	ev.action = action
	ev.pressed = false
	ev.strength = 0.0
	Input.parse_input_event(ev)
	_held_actions.erase(action)


func _release_all_inputs() -> void:
	var copy: Array[StringName] = _held_actions.duplicate()
	for act: StringName in copy:
		_release_action(act)


func _shot(tag: String, audit_ui: bool = true) -> void:
	_shot_idx += 1
	await _wait_frames(2)
	var img: Image = root.get_texture().get_image()
	var fname: String = "%02d_%s.png" % [_shot_idx, tag]
	var full_path: String = _out_dir.path_join(fname)
	if img != null:
		var err: Error = img.save_png(full_path)
		print_rich("[color=magenta][QA_SHOT][/color] %s (err=%d, %dx%d)" % [full_path, err, img.get_width(), img.get_height()])
	else:
		_log_finding("SHOT_NULL: gagal mengambil frame untuk '%s'" % tag)
	if audit_ui:
		_audit_visible_ui(tag)


func _log_finding(msg: String) -> void:
	if not _findings.has(msg):
		_findings.append(msg)
		print_rich("[color=yellow][QA_AUTO_NOTE][/color] %s" % msg)


func _audit_visible_ui(context_tag: String) -> void:
	var ui_layer: Node = _main.get_node_or_null("UILayer") if _main != null else null
	if ui_layer == null:
		return
	var vp_size: Vector2 = root.get_visible_rect().size
	var vp_rect: Rect2 = Rect2(Vector2.ZERO, vp_size)
	var stack: Array[Node] = [ui_layer]
	var raw_key_prefixes: PackedStringArray = PackedStringArray([
		"ui_", "npc_", "item_", "wpn_", "arm_", "skill_", "quest_", "shop_", "map_", "dlg_", "bounty_", "meal_", "bio_"
	])
	while not stack.is_empty():
		var n: Node = stack.pop_back() as Node
		if n is Control:
			var ctrl: Control = n as Control
			if not ctrl.is_visible_in_tree() or ctrl.modulate.a < 0.05:
				continue
			if ctrl is Label:
				var lbl: Label = ctrl as Label
				var txt: String = lbl.text.strip_edges()
				if not txt.is_empty():
					for pfx: String in raw_key_prefixes:
						if txt.begins_with(pfx) and not txt.contains(" "):
							_log_finding("RAW_I18N_KEY [%s] node=%s text='%s'" % [context_tag, lbl.name, txt])
			elif ctrl is Button:
				var btn: Button = ctrl as Button
				var btxt: String = btn.text.strip_edges()
				if not btxt.is_empty():
					for pfx: String in raw_key_prefixes:
						if btxt.begins_with(pfx) and not btxt.contains(" "):
							_log_finding("RAW_I18N_BTN [%s] node=%s text='%s'" % [context_tag, btn.name, btxt])
				var r: Rect2 = btn.get_global_rect()
				if r.size.x > 2.0 and r.size.y > 2.0:
					if r.position.x < -2.0 or r.position.y < -2.0 or r.end.x > vp_rect.end.x + 2.0 or r.end.y > vp_rect.end.y + 2.0:
						# Abaikan tombol di dalam ScrollContainer yang memang di luar area scroll
						var in_scroll: bool = false
						var p: Node = btn.get_parent()
						while p != null:
							if p is ScrollContainer:
								in_scroll = true
								break
							p = p.get_parent()
						if not in_scroll:
							_log_finding("BTN_OOB [%s] node=%s rect=%s" % [context_tag, btn.name, str(r)])
		for child: Node in n.get_children():
			stack.append(child)


func _player() -> Player:
	if SceneService.ref == null:
		return null
	return SceneService.ref.get_current_player() as Player


func _wait_map_ready(max_sec: float = 8.0) -> void:
	var elapsed: float = 0.0
	var start_ms: int = Time.get_ticks_msec()
	while elapsed < max_sec:
		if SceneService.ref != null and not SceneService.ref.is_busy() and _player() != null:
			break
		await process_frame
		elapsed = float(Time.get_ticks_msec() - start_ms) / 1000.0
	await _wait_seconds(0.45)


func _dismiss_any_dialogue(max_steps: int = 12) -> int:
	var dlg: Node = _main.get_node_or_null("UILayer/DialogueBox")
	var story: Node = _main.get_node_or_null("UILayer/StoryManager")
	var steps: int = 0
	for _i: int in range(max_steps):
		var dlg_vis: bool = dlg != null and (dlg as CanvasItem).visible
		var story_vis: bool = story != null and (story as CanvasItem).visible
		if not dlg_vis and not story_vis:
			break
		await _tap_action(&"interact", 0.07)
		await _wait_seconds(0.30)
		steps += 1
	return steps


func _walk_dir(action: StringName, dur: float) -> Vector2:
	var pl: Player = _player()
	var start_pos: Vector2 = pl.global_position if pl != null else Vector2.ZERO
	_press_action(action)
	await _wait_seconds(dur)
	_release_action(action)
	await _wait_frames(3)
	var end_pos: Vector2 = pl.global_position if pl != null and is_instance_valid(pl) else start_pos
	return end_pos - start_pos


func _teleport_benua_region(region_id: StringName, offset: Vector2 = Vector2.ZERO) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	var map_path: String = "res://maps/%s.tscn" % String(region_id)
	if not ResourceLoader.exists(map_path):
		_log_finding("MAP_MISSING: %s" % map_path)
		return false
	await SceneService.ref.change_map(map_path, &"default", false)
	await _wait_map_ready(6.0)
	var pl: Player = _player()
	if pl != null and offset != Vector2.ZERO:
		pl.global_position += offset
		var bw: BenuaWorld = SceneService.ref.get_benua_world()
		if bw != null:
			bw.update_streaming_at(pl.global_position)
	if gs != null:
		print_rich("[color=cyan][QA_MAP][/color] Berpindah ke %s (current_map=%s, indoor=%s)" % [String(region_id), gs.current_map, str(gs.is_indoor)])
	await _wait_seconds(0.55)
	return pl != null


func _open_interior(map_path: String) -> bool:
	if not ResourceLoader.exists(map_path):
		_log_finding("INTERIOR_MISSING: %s" % map_path)
		return false
	await SceneService.ref.change_map(map_path, &"default", false)
	await _wait_map_ready(6.0)
	await _wait_seconds(0.45)
	return _player() != null


# ============================================================================
# RUN 1: Boot, Title Screen, Hero Select, Prolog, Desa, NPC Dialog, Interiors,
#        dan SEMUA Menu UI (Inventory, Journal, World Map, Pause, Shop,
#        Cooking, Caravan, Touch Controls HUD)
# ============================================================================
func _run_1_boot_prolog_village_ui() -> void:
	await _wait_seconds(1.5)
	var title: TitleScreen = _main.get_node_or_null("UILayer/TitleScreen") as TitleScreen
	if title != null and title.visible:
		await _shot("r1_title_screen")
		# Buka layar pemilihan karakter (Mulai Baru -> Hero Select)
		if title.new_game_btn != null:
			title.new_game_btn.emit_signal(&"pressed")
			await _wait_seconds(0.45)
		await _shot("r1_hero_select_arka")
		# Ganti preset karakter ke Ksatria Perak & Akademi Pangeran untuk cek semua kartu
		if title.char_cards_box != null and title.char_cards_box.get_child_count() >= 3:
			var card2: BaseButton = title.char_cards_box.get_child(1) as BaseButton
			if card2 != null:
				card2.emit_signal(&"pressed")
				await _wait_seconds(0.35)
				await _shot("r1_hero_select_ksatria")
			var card1: BaseButton = title.char_cards_box.get_child(0) as BaseButton
			if card1 != null:
				card1.emit_signal(&"pressed")
				await _wait_seconds(0.25)
		# Mulai permainan baru di slot QA sementara agar tidak menyentuh save pemilik
		title.save_dir_override = _out_dir.path_join("qa_saves")
		DirAccess.make_dir_recursive_absolute(title.save_dir_override)
		title.start_new_game_in_slot(1, GameStateStore.DEFAULT_HERO_PRESET)
		await _wait_seconds(1.8)
		await _shot("r1_prolog_opening")
		# Majukan dialog prolog beberapa langkah
		await _tap_action(&"interact", 0.08)
		await _wait_seconds(0.55)
		await _shot("r1_prolog_dialogue")
		await _dismiss_any_dialogue(14)
	else:
		_log_finding("R1_TITLE_NOT_SHOWN: TitleScreen tidak muncul saat SHOW_TITLE=1")

	await _wait_map_ready(6.0)
	# Siapkan state petualang lengkap agar seluruh menu & tab terisi konten nyata
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.story_stage = maxi(gs.story_stage, 3)
		gs.world_hour = 10.5
		gs.gold = 650
		gs.add_item(&"potion", 3)
		gs.add_item(&"ether", 2)
		gs.add_item(&"ore", 5)
		gs.add_item(&"herb", 4)
		gs.add_item(&"wild_berry", 4)
		gs.add_item(&"forest_mushroom", 3)
		gs.add_item(&"wheat_sack", 2)
		for w_id: StringName in [&"iron_sword", &"knight_greatsword", &"iron_spear", &"hunter_bow", &"academy_staff"]:
			if not gs.owned_weapons.has(w_id):
				gs.owned_weapons.append(w_id)
		gs.equip_weapon(&"iron_sword")
		for s_id: StringName in SkillDatabase.all_ids():
			gs.learn_skill(s_id, 0)
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()

	# Masuk Desa Lumina, jalan-jalan dengan input nyata
	await _teleport_benua_region(&"village")
	await _dismiss_any_dialogue(6)
	await _shot("r1_village_spawn")

	var d1: Vector2 = await _walk_dir(&"move_up", 1.1)
	var d2: Vector2 = await _walk_dir(&"move_left", 0.9)
	print_rich("[color=cyan][QA_MOVE][/color] Village walk delta up=%s left=%s" % [str(d1), str(d2)])
	if d1.length() < 12.0 and d2.length() < 12.0:
		_log_finding("R1_PLAYER_STUCK_VILLAGE: pemain hampir tidak bergerak di Desa Lumina")
	await _shot("r1_village_square")

	# Cari NPC terdekat di Desa Lumina, datangi dan ajak bicara dengan [E]
	var pl: Player = _player()
	var npc_talked: bool = false
	if pl != null:
		var npcs: Array[Node] = get_nodes_in_group(&"npcs")
		var best_npc: Node2D = null
		var best_d: float = 99999.0
		for n: Node in npcs:
			if n is Node2D and (n as CanvasItem).is_visible_in_tree():
				var d: float = (n as Node2D).global_position.distance_to(pl.global_position)
				if d < best_d and d < 700.0:
					best_d = d
					best_npc = n as Node2D
		if best_npc != null:
			pl.global_position = best_npc.global_position + Vector2(0.0, 20.0)
			pl.facing = Vector2.UP
			await _wait_seconds(0.35)
			await _tap_action(&"interact", 0.08)
			await _wait_seconds(0.65)
			var dlg_box: Node = _main.get_node_or_null("UILayer/DialogueBox")
			if dlg_box != null and (dlg_box as CanvasItem).visible:
				npc_talked = true
				await _shot("r1_npc_dialogue")
				await _dismiss_any_dialogue(8)
	if not npc_talked:
		_log_finding("R1_NPC_DIALOGUE_FAIL: gagal memicu DialogueBox dari NPC terdekat di Desa Lumina")

	# Uji 2 interior utama Desa: Rumah Arka & Penginapan Daun Emas
	if await _open_interior("res://maps/interiors/home.tscn"):
		await _dismiss_any_dialogue(6)
		await _walk_dir(&"move_up", 0.5)
		await _shot("r1_interior_home")
	if await _open_interior("res://maps/interiors/inn.tscn"):
		await _dismiss_any_dialogue(6)
		await _walk_dir(&"move_up", 0.45)
		await _shot("r1_interior_inn")

	# Kembali ke Desa untuk uji seluruh Menu UI
	await _teleport_benua_region(&"village")
	await _dismiss_any_dialogue(4)

	# 1. InventoryMenu (I)
	await _tap_action(&"inventory", 0.08)
	await _wait_seconds(0.45)
	var inv_menu: CanvasItem = _main.get_node_or_null("UILayer/InventoryMenu") as CanvasItem
	if inv_menu != null and inv_menu.visible:
		await _shot("r1_ui_inventory")
		await _tap_action(&"inventory", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R1_INVENTORY_NOT_OPEN: tombol 'inventory' gagal membuka InventoryMenu")

	# 2. JournalMenu (L) + Tab Jurus & Tempa
	await _tap_action(&"journal", 0.08)
	await _wait_seconds(0.45)
	var jrn_menu: Node = _main.get_node_or_null("UILayer/JournalMenu")
	if jrn_menu != null and (jrn_menu as CanvasItem).visible:
		await _shot("r1_ui_journal_quests")
		if jrn_menu.has_method(&"open_skills_menu"):
			jrn_menu.call(&"open_skills_menu")
			await _wait_seconds(0.35)
			await _shot("r1_ui_journal_skills")
		if jrn_menu.has_method(&"open_forge_menu"):
			jrn_menu.call(&"open_forge_menu")
			await _wait_seconds(0.35)
			await _shot("r1_ui_journal_forge")
		await _tap_action(&"pause", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R1_JOURNAL_NOT_OPEN: tombol 'journal' gagal membuka JournalMenu")

	# 3. WorldMapMenu (M)
	await _tap_action(&"world_map", 0.08)
	await _wait_seconds(0.55)
	var wm_menu: CanvasItem = _main.get_node_or_null("UILayer/WorldMapMenu") as CanvasItem
	if wm_menu != null and wm_menu.visible:
		await _shot("r1_ui_world_map")
		await _tap_action(&"world_map", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R1_WORLDMAP_NOT_OPEN: tombol 'world_map' gagal membuka WorldMapMenu")

	# 4. PauseMenu (Esc)
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.45)
	var pause_menu: CanvasItem = _main.get_node_or_null("UILayer/PauseMenu") as CanvasItem
	if pause_menu != null and pause_menu.visible:
		await _shot("r1_ui_pause")
		await _tap_action(&"pause", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R1_PAUSE_NOT_OPEN: tombol 'pause' gagal membuka PauseMenu")

	# 5. ShopMenu (Buy & Sell)
	var shop_menu: ShopMenu = _main.get_node_or_null("UILayer/ShopMenu") as ShopMenu
	if shop_menu != null:
		EventsBus.ref.shop_requested.emit(&"village_market", "shop_village_title", [] as Array[StringName])
		await _wait_seconds(0.45)
		if shop_menu.visible:
			await _shot("r1_ui_shop_buy")
			if shop_menu.tab_sell != null:
				shop_menu.tab_sell.emit_signal(&"pressed")
				await _wait_seconds(0.30)
				await _shot("r1_ui_shop_sell")
			await _tap_action(&"pause", 0.08)
			await _wait_seconds(0.30)
		else:
			_log_finding("R1_SHOP_NOT_OPEN: ShopMenu tidak terbuka untuk village_market")

	# 6. CookingMenu
	var cook_menu: Node = _main.get_node_or_null("UILayer/CookingMenu")
	if cook_menu != null:
		EventsBus.ref.cooking_requested.emit("cooking_title")
		await _wait_seconds(0.45)
		if (cook_menu as CanvasItem).visible:
			await _shot("r1_ui_cooking")
			if cook_menu.has_method(&"close_modal"):
				cook_menu.call(&"close_modal")
			await _wait_seconds(0.30)
		else:
			_log_finding("R1_COOKING_NOT_OPEN: CookingMenu tidak terbuka")

	# 7. CaravanModal
	var caravan: Node = _main.get_node_or_null("UILayer/CaravanModal")
	if caravan != null:
		EventsBus.ref.caravan_requested.emit(&"village", "Supir Kafilah")
		await _wait_seconds(0.45)
		if (caravan as CanvasItem).visible:
			await _shot("r1_ui_caravan_travel")
			if caravan.has_method(&"_on_tab_trade_pressed"):
				caravan.call(&"_on_tab_trade_pressed")
				await _wait_seconds(0.30)
				await _shot("r1_ui_caravan_trade")
			await _tap_action(&"pause", 0.08)
			await _wait_seconds(0.30)
		else:
			_log_finding("R1_CARAVAN_NOT_OPEN: CaravanModal tidak terbuka")

	# 8. TouchControls HUD (Android/Mobile layout check at 480x270)
	EventsBus.ref.touch_controls_toggled.emit(true)
	await _wait_seconds(0.40)
	await _shot("r1_ui_touch_hud")
	EventsBus.ref.touch_controls_toggled.emit(false)
	await _wait_seconds(0.20)


# ============================================================================
# RUN 2: Full Live Combat — Unarmed, Sword, Greatsword, Spear, Axe/Hammer,
#        Bow + Pierce Charge, Staff + Nova Charge, Roll/Dodge, 5 Elemental Skills,
#        4-Dir Attack, Stagger Break, Player Hurt & Heal, & Arena/Boss Combat!
# ============================================================================
func _find_or_spawn_combat_target(pl: Player, min_hp: int = 120) -> EnemyBase:
	var best: EnemyBase = null
	var best_d: float = 99999.0
	for n: Node in get_nodes_in_group(&"enemies"):
		if n is EnemyBase and is_instance_valid(n):
			var eb: EnemyBase = n as EnemyBase
			if eb.hp > 0 and eb.is_visible_in_tree():
				var d: float = eb.global_position.distance_to(pl.global_position)
				if d < best_d:
					best_d = d
					best = eb
	if best != null:
		if best.hp < min_hp:
			best.max_hp = maxi(best.max_hp, min_hp)
			best.hp = min_hp
	return best


func _prepare_combat_encounter(pl: Player, enemy: EnemyBase, dist: Vector2 = Vector2(-28.0, 4.0)) -> void:
	if pl == null or enemy == null or not is_instance_valid(enemy):
		return
	pl.global_position = enemy.global_position + dist
	pl.facing = (enemy.global_position - pl.global_position).normalized()
	if GameStateStore.ref != null:
		GameStateStore.ref.hp = GameStateStore.ref.max_hp
		GameStateStore.ref.mp = GameStateStore.ref.max_mp
		GameStateStore.ref.stamina = GameStateStore.ref.max_stamina
	pl.roll_cooldown = 0.0
	pl.fireball_cooldown = 0.0
	await _wait_frames(4)


func _run_2_combat_weapons_skills() -> void:
	await _wait_map_ready(8.0)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.story_stage = 4
		gs.world_hour = 11.0
		gs.level = 6
		gs.max_hp = 160
		gs.hp = 160
		gs.max_mp = 60
		gs.mp = 60
		gs.max_stamina = 180.0
		gs.stamina = 180.0
		gs.flask_charges = 3
		gs.add_item(&"potion", 3)
		for w_id: StringName in [
			&"iron_sword", &"crystal_sword", &"knight_greatsword",
			&"iron_spear", &"battle_axe", &"iron_hammer",
			&"hunter_bow", &"wind_longbow", &"academy_staff", &"archmage_staff"
		]:
			if not gs.owned_weapons.has(w_id):
				gs.owned_weapons.append(w_id)
		for s_id: StringName in SkillDatabase.all_ids():
			gs.learn_skill(s_id, 0)
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()

	# Pindah ke Hutan Lumina untuk musuh hidup
	await _teleport_benua_region(&"forest")
	await _dismiss_any_dialogue(6)
	var pl: Player = _player()
	if pl == null:
		_log_finding("R2_NO_PLAYER: player null di forest")
		return

	# Cari area yang ada musuh (forest atau deepwood)
	var target: EnemyBase = _find_or_spawn_combat_target(pl, 300)
	if target == null:
		await _teleport_benua_region(&"deepwood")
		pl = _player()
		target = _find_or_spawn_combat_target(pl, 300)
	if target == null:
		_log_finding("R2_NO_ENEMIES_FOUND: tidak menemukan musuh aktif di forest maupun deepwood")
		return

	print_rich("[color=cyan][QA_COMBAT][/color] Target awal: %s HP=%d pos=%s" % [target.name, target.hp, str(target.global_position)])

	# 1. Unarmed / Ragam Petinju Combo 1-2-3
	gs.equipped_weapon_id = &""
	EventsBus.ref.inventory_changed.emit()
	await _prepare_combat_encounter(pl, target, Vector2(-24.0, 2.0))
	var hp_before: int = target.hp
	await _tap_action(&"attack", 0.06)
	await _wait_seconds(0.08)
	await _shot("r2_unarmed_combo1", false)
	await _wait_seconds(0.16)
	await _tap_action(&"attack", 0.06)
	await _wait_seconds(0.08)
	await _shot("r2_unarmed_combo2", false)
	await _wait_seconds(0.16)
	await _tap_action(&"attack", 0.06)
	await _wait_seconds(0.08)
	await _shot("r2_unarmed_combo3", false)
	await _wait_seconds(0.35)
	if is_instance_valid(target) and target.hp >= hp_before:
		_log_finding("R2_UNARMED_NO_DAMAGE: kombo tangan kosong tidak mengurangi HP musuh (%d -> %d)" % [hp_before, target.hp])

	# 2. Pedang (iron_sword): Combo 1-2-3 + Charge Attack (Hantaman Gempa)
	target = _find_or_spawn_combat_target(pl, 400)
	if target != null:
		gs.equip_weapon(&"iron_sword")
		await _prepare_combat_encounter(pl, target, Vector2(-28.0, 2.0))
		hp_before = target.hp
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.07)
		await _shot("r2_sword_combo1", false)
		await _wait_seconds(0.17)
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.07)
		await _shot("r2_sword_combo2", false)
		await _wait_seconds(0.17)
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.07)
		await _shot("r2_sword_combo3", false)
		await _wait_seconds(0.40)
		if is_instance_valid(target) and target.hp >= hp_before:
			_log_finding("R2_SWORD_NO_DAMAGE: kombo pedang tidak mengurangi HP musuh")

		# Charge Attack Pedang
		await _prepare_combat_encounter(pl, target, Vector2(-30.0, 2.0))
		_press_action(&"attack")
		await _wait_seconds(0.60)
		await _shot("r2_sword_charge_hold", false)
		_release_action(&"attack")
		await _wait_seconds(0.10)
		await _shot("r2_sword_charge_release", false)
		await _wait_seconds(0.45)

	# 3. Greatsword, Spear, Axe/Hammer
	for w_entry: Array in [
		[&"knight_greatsword", "r2_greatsword_slash"],
		[&"iron_spear", "r2_spear_thrust"],
		[&"battle_axe", "r2_axe_cleave"],
		[&"iron_hammer", "r2_hammer_smash"],
	]:
		target = _find_or_spawn_combat_target(pl, 350)
		if target == null:
			break
		gs.equip_weapon(w_entry[0] as StringName)
		await _prepare_combat_encounter(pl, target, Vector2(-30.0, 2.0))
		hp_before = target.hp
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.08)
		await _shot(str(w_entry[1]), false)
		await _wait_seconds(0.40)
		if is_instance_valid(target) and target.hp >= hp_before:
			_log_finding("R2_WEAPON_NO_HIT: %s tidak mengenai musuh pada jarak 30px" % String(w_entry[0]))

	# 4. Bow (wind_longbow): Tembak Normal + Charge Panah Badai (Pierce)
	target = _find_or_spawn_combat_target(pl, 350)
	if target != null:
		gs.equip_weapon(&"wind_longbow")
		await _prepare_combat_encounter(pl, target, Vector2(-72.0, 2.0))
		hp_before = target.hp
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.12)
		await _shot("r2_bow_normal_shot", false)
		await _wait_seconds(0.45)
		if is_instance_valid(target) and target.hp >= hp_before:
			_log_finding("R2_BOW_NO_HIT: panah normal wind_longbow tidak mengenai musuh pada jarak 72px")
		await _prepare_combat_encounter(pl, target, Vector2(-80.0, 2.0))
		_press_action(&"attack")
		await _wait_seconds(0.65)
		await _shot("r2_bow_charge_aim", false)
		_release_action(&"attack")
		await _wait_seconds(0.10)
		await _shot("r2_bow_charge_pierce", false)
		await _wait_seconds(0.45)

	# 5. Staff (archmage_staff): Proyektil Dasar + Charge Nova Cahaya
	target = _find_or_spawn_combat_target(pl, 350)
	if target != null:
		gs.equip_weapon(&"archmage_staff")
		await _prepare_combat_encounter(pl, target, Vector2(-68.0, 2.0))
		hp_before = target.hp
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.12)
		await _shot("r2_staff_basic_bolt", false)
		await _wait_seconds(0.45)
		if is_instance_valid(target) and target.hp >= hp_before:
			_log_finding("R2_STAFF_NO_HIT: proyektil archmage_staff tidak mengenai musuh pada jarak 68px")
		await _prepare_combat_encounter(pl, target, Vector2(-58.0, 2.0))
		_press_action(&"attack")
		await _wait_seconds(0.65)
		_release_action(&"attack")
		await _wait_seconds(0.14)
		await _shot("r2_staff_charge_nova", false)
		await _wait_seconds(0.50)

	# 6. Roll / Dodge + 4-Direction Attack Alignment (UP & LEFT)
	gs.equip_weapon(&"crystal_sword")
	target = _find_or_spawn_combat_target(pl, 350)
	if target != null:
		await _prepare_combat_encounter(pl, target, Vector2(-34.0, 0.0))
		_press_action(&"move_right")
		await _wait_frames(2)
		await _tap_action(&"roll", 0.06)
		await _wait_seconds(0.08)
		await _shot("r2_roll_dodge", false)
		_release_action(&"move_right")
		await _wait_seconds(0.35)

		# Serang arah ATAS (North) dan KIRI (West) untuk audit keselarasan senjata/VFX
		await _prepare_combat_encounter(pl, target, Vector2(0.0, 28.0))
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.08)
		await _shot("r2_attack_facing_up", false)
		await _wait_seconds(0.35)

		await _prepare_combat_encounter(pl, target, Vector2(28.0, 0.0))
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.08)
		await _shot("r2_attack_facing_left", false)
		await _wait_seconds(0.35)

	# 7. Semua 5 Jurus Sihir (fire, venom, nova, heal, holy) + Reaksi Elemental
	for skill_id: StringName in [&"fire", &"venom", &"nova", &"heal", &"holy"]:
		target = _find_or_spawn_combat_target(pl, 350)
		if target == null:
			break
		gs.active_skill_id = skill_id
		EventsBus.ref.skill_changed.emit(skill_id)
		var dist: Vector2 = Vector2(-56.0, 0.0) if skill_id == &"fire" else Vector2(-36.0, 0.0)
		await _prepare_combat_encounter(pl, target, dist)
		if skill_id == &"heal":
			gs.hp = int(gs.max_hp * 0.5)
			EventsBus.ref.player_stats_changed.emit()
		var mp_before: int = gs.mp
		await _tap_action(&"skill", 0.07)
		await _wait_seconds(0.14)
		await _shot("r2_skill_%s" % String(skill_id), false)
		await _wait_seconds(0.45)
		if gs.mp >= mp_before:
			_log_finding("R2_SKILL_NO_MP_COST: jurus '%s' tidak mengurangi MP (%d -> %d)" % [String(skill_id), mp_before, gs.mp])

	# 8. Stagger Break + Player Hurt + Heal Flask
	target = _find_or_spawn_combat_target(pl, 400)
	if target != null:
		gs.equip_weapon(&"iron_hammer")
		await _prepare_combat_encounter(pl, target, Vector2(-28.0, 2.0))
		# Serang berulang sampai poise pecah
		for _h: int in range(4):
			if not is_instance_valid(target):
				break
			await _tap_action(&"attack", 0.06)
			await _wait_seconds(0.34)
		await _shot("r2_enemy_stagger_or_heavy_hit", false)

		# Biarkan musuh memukul balik atau uji hurtbox pemain langsung
		var pl_hp_before: int = gs.hp
		pl.hurtbox.emit_signal(&"hurt", 28, Vector2(-140.0, 0.0), target)
		await _wait_seconds(0.10)
		await _shot("r2_player_hurt_hud", true)
		await _wait_seconds(0.45)
		if gs.hp >= pl_hp_before:
			_log_finding("R2_PLAYER_HURT_NO_DAMAGE: hurtbox pemain tidak mengurangi HP saat diserang")
		# Uji botol penyembuh (heal / Q)
		var hp_pre_flask: int = gs.hp
		await _tap_action(&"heal", 0.07)
		await _wait_seconds(0.35)
		await _shot("r2_player_flask_heal", false)
		if gs.hp <= hp_pre_flask:
			_log_finding("R2_FLASK_NO_HEAL: tombol 'heal' tidak memulihkan HP (%d -> %d)" % [hp_pre_flask, gs.hp])

	# 9. Uji Gelanggang / Arena Tempur & Bos HUD
	if await _open_interior("res://maps/interiors/arena.tscn"):
		await _dismiss_any_dialogue(6)
		await _shot("r2_arena_interior", true)
		# Simulasikan Boss HP Bar aktif di arena untuk inspeksi HUD koridor atas
		EventsBus.ref.boss_hp_changed.emit("Penjaga Golem Kuno", 420, 600, true)
		await _wait_seconds(0.25)
		await _shot("r2_boss_bar_hud", true)
		EventsBus.ref.boss_hp_changed.emit("", 0, 1, false)


# ============================================================================
# RUN 3: Eksplorasi Dunia Terbuka Benua Lumina — 8 Bioma, 5 Distrik Kota,
#        4 Desa Baru, Ibu Kota, Jembatan, Interior Sipil, Cuaca/Malam,
#        Forage/Interaksi, & Uji Save/Load Round-Trip!
# ============================================================================
func _run_3_world_biomes_cities_systems() -> void:
	await _wait_map_ready(8.0)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.story_stage = 5
		gs.world_hour = 11.0
		gs.equip_weapon(&"crystal_sword")
		EventsBus.ref.player_stats_changed.emit()

	# 1. Wilayah Alam & Bioma Utama
	var wild_regions: Array[StringName] = [
		&"forest", &"deepwood", &"river", &"lake", &"meadow", &"swamp", &"snow", &"cave"
	]
	for rid: StringName in wild_regions:
		if await _teleport_benua_region(rid):
			await _dismiss_any_dialogue(4)
			await _walk_dir(&"move_right", 0.55)
			await _shot("r3_wild_%s" % String(rid), false)
			# Uji Hutan Dalam pada malam hari (kunang-kunang biru & obor)
			if rid == &"deepwood" and gs != null:
				gs.world_hour = 21.5
				EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
				await _wait_seconds(1.2)
				await _shot("r3_wild_deepwood_night", false)
				gs.world_hour = 11.0
				EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
				await _wait_seconds(0.35)

	# 2. 5 Distrik Kota Lumina
	for cid: StringName in [&"kgate", &"kpasar", &"kakademi", &"kpermukiman", &"kbawah"]:
		if await _teleport_benua_region(cid):
			await _dismiss_any_dialogue(4)
			await _walk_dir(&"move_up", 0.50)
			await _shot("r3_city_%s" % String(cid), false)

	# 3. 4 Desa Baru + Ibu Kota Kerajaan
	for sid: StringName in [&"desa_pertanian", &"desa_rempah", &"desa_ternak", &"desa_pesisir", &"ibu_kota"]:
		if await _teleport_benua_region(sid):
			await _dismiss_any_dialogue(4)
			await _walk_dir(&"move_down", 0.45)
			await _shot("r3_settlement_%s" % String(sid), false)

	# 4. Cuaca Hujan + Senja di Desa Lumina
	if await _teleport_benua_region(&"village"):
		if gs != null:
			gs.world_hour = 18.8
			EventsBus.ref.time_of_day_changed.emit(gs.world_hour)
		var weather: Node = _main.get_node_or_null("WeatherLayer/WeatherOverlay")
		if weather != null and weather.has_method(&"set_weather"):
			weather.call(&"set_weather", &"rain", true, true)
		await _wait_seconds(0.95)
		await _shot("r3_village_rain_dusk", true)
		if weather != null and weather.has_method(&"set_weather"):
			weather.call(&"set_weather", &"clear", true, true)
		if gs != null:
			gs.world_hour = 11.0
			EventsBus.ref.time_of_day_changed.emit(gs.world_hour)

	# 5. Interior Sipil & Kuil
	for inter: Array in [
		["res://maps/interiors/arsip.tscn", "r3_interior_arsip"],
		["res://maps/interiors/balai_dewan.tscn", "r3_interior_balai_dewan"],
		["res://maps/interiors/temple.tscn", "r3_interior_temple"],
		["res://maps/interiors/cathedral_hall.tscn", "r3_interior_cathedral"],
	]:
		if await _open_interior(str(inter[0])):
			await _dismiss_any_dialogue(4)
			await _walk_dir(&"move_up", 0.35)
			await _shot(str(inter[1]), false)

	# 6. Uji Save/Load Round-Trip di direktori QA terisolasi (tidak sentuh user://saves)
	var save_dir: String = _out_dir.path_join("qa_save_roundtrip")
	DirAccess.make_dir_recursive_absolute(save_dir)
	if SaveService.ref != null and gs != null:
		gs.gold = 777
		gs.level = 9
		var saved: bool = SaveService.ref.save_slot(1, save_dir)
		gs.gold = 1
		gs.level = 1
		var loaded: bool = SaveService.ref.load_slot(1, save_dir)
		if not saved or not loaded or gs.gold != 777 or gs.level != 9:
			_log_finding("R3_SAVELOAD_MISMATCH: saved=%s loaded=%s gold=%d level=%d" % [str(saved), str(loaded), gs.gold, gs.level])
		else:
			print_rich("[color=lime][QA_SAVELOAD][/color] Save/Load round-trip OK (gold=777, level=9)")

	# 7. Sweep Bersih Seluruh Menu UI + Interior Awal + Dialog NPC (tanpa gangguan modal sebelumnya)
	if gs != null:
		gs.story_stage = 5
		gs.gold = 850
		gs.add_item(&"potion", 3)
		gs.add_item(&"ether", 2)
		gs.add_item(&"ore", 5)
		gs.add_item(&"herb", 4)
		gs.add_item(&"wild_berry", 4)
		gs.add_item(&"forest_mushroom", 3)
		for w_id: StringName in [&"iron_sword", &"knight_greatsword", &"iron_spear", &"hunter_bow", &"academy_staff"]:
			if not gs.owned_weapons.has(w_id):
				gs.owned_weapons.append(w_id)
		gs.equip_weapon(&"iron_sword")
		for s_id: StringName in SkillDatabase.all_ids():
			gs.learn_skill(s_id, 0)
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()
	if await _open_interior("res://maps/interiors/home.tscn"):
		await _shot("r3_clean_interior_home", true)
	if await _open_interior("res://maps/interiors/inn.tscn"):
		await _shot("r3_clean_interior_inn", true)
	await _teleport_benua_region(&"village")
	await _dismiss_any_dialogue(6)
	# Inventory
	await _tap_action(&"inventory", 0.08)
	await _wait_seconds(0.45)
	var inv_m: CanvasItem = _main.get_node_or_null("UILayer/InventoryMenu") as CanvasItem
	if inv_m != null and inv_m.visible:
		await _shot("r3_clean_ui_inventory", true)
		await _tap_action(&"inventory", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R3_INVENTORY_NOT_OPEN")
	# Journal (Quests, Skills, Forge)
	await _tap_action(&"journal", 0.08)
	await _wait_seconds(0.45)
	var jrn_m: Node = _main.get_node_or_null("UILayer/JournalMenu")
	if jrn_m != null and (jrn_m as CanvasItem).visible:
		await _shot("r3_clean_ui_journal_quests", true)
		if jrn_m.has_method(&"open_skills_menu"):
			jrn_m.call(&"open_skills_menu")
			await _wait_seconds(0.35)
			await _shot("r3_clean_ui_journal_skills", true)
		if jrn_m.has_method(&"open_forge_menu"):
			jrn_m.call(&"open_forge_menu")
			await _wait_seconds(0.35)
			await _shot("r3_clean_ui_journal_forge", true)
		await _tap_action(&"pause", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R3_JOURNAL_NOT_OPEN")
	# World Map
	await _tap_action(&"world_map", 0.08)
	await _wait_seconds(0.55)
	var wm_m: CanvasItem = _main.get_node_or_null("UILayer/WorldMapMenu") as CanvasItem
	if wm_m != null and wm_m.visible:
		await _shot("r3_clean_ui_world_map", true)
		await _tap_action(&"world_map", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R3_WORLDMAP_NOT_OPEN")
	# Pause Menu
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.45)
	var p_m: CanvasItem = _main.get_node_or_null("UILayer/PauseMenu") as CanvasItem
	if p_m != null and p_m.visible:
		await _shot("r3_clean_ui_pause", true)
		await _tap_action(&"pause", 0.08)
		await _wait_seconds(0.30)
	else:
		_log_finding("R3_PAUSE_NOT_OPEN")
	# Shop Buy & Sell
	var s_m: ShopMenu = _main.get_node_or_null("UILayer/ShopMenu") as ShopMenu
	if s_m != null:
		EventsBus.ref.shop_requested.emit(&"village_market", "shop_village_title", [] as Array[StringName])
		await _wait_seconds(0.45)
		if s_m.visible:
			await _shot("r3_clean_ui_shop_buy", true)
			if s_m.tab_sell != null:
				s_m.tab_sell.emit_signal(&"pressed")
				await _wait_seconds(0.30)
				await _shot("r3_clean_ui_shop_sell", true)
			await _tap_action(&"pause", 0.08)
			await _wait_seconds(0.30)
		else:
			_log_finding("R3_SHOP_NOT_OPEN")
	# Cooking
	var c_m: Node = _main.get_node_or_null("UILayer/CookingMenu")
	if c_m != null:
		EventsBus.ref.cooking_requested.emit("cooking_title")
		await _wait_seconds(0.45)
		if (c_m as CanvasItem).visible:
			await _shot("r3_clean_ui_cooking", true)
			if c_m.has_method(&"close_modal"):
				c_m.call(&"close_modal")
			await _wait_seconds(0.30)
	# Caravan Travel & Trade
	var cv_m: Node = _main.get_node_or_null("UILayer/CaravanModal")
	if cv_m != null:
		EventsBus.ref.caravan_requested.emit(&"village", "Supir Kafilah")
		await _wait_seconds(0.45)
		if (cv_m as CanvasItem).visible:
			await _shot("r3_clean_ui_caravan_travel", true)
			if cv_m.has_method(&"_on_tab_trade_pressed"):
				cv_m.call(&"_on_tab_trade_pressed")
				await _wait_seconds(0.30)
				await _shot("r3_clean_ui_caravan_trade", true)
			await _tap_action(&"pause", 0.08)
			await _wait_seconds(0.30)
	# Touch HUD bersih
	EventsBus.ref.touch_controls_toggled.emit(true)
	await _wait_seconds(0.35)
	await _shot("r3_clean_ui_touch_hud", true)
	EventsBus.ref.touch_controls_toggled.emit(false)
	await _wait_seconds(0.20)


# ============================================================================
# RUN 4: Verifikasi Live Pasca-Perbaikan Seluruh Temuan Run 1–3 + Sweep UI Bersih
# ============================================================================
func _run_4_post_fix_verification() -> void:
	await _wait_map_ready(8.0)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		gs.story_stage = 5
		gs.world_hour = 11.0
		gs.level = 7
		gs.max_hp = 160
		gs.hp = 160
		gs.max_mp = 60
		gs.mp = 60
		gs.gold = 950
		gs.add_item(&"potion", 4)
		gs.add_item(&"ether", 3)
		gs.add_item(&"ore", 5)
		gs.add_item(&"herb", 4)
		gs.add_item(&"wild_berry", 4)
		gs.add_item(&"forest_mushroom", 3)
		for w_id: StringName in [
			&"iron_sword", &"crystal_sword", &"knight_greatsword",
			&"iron_spear", &"battle_axe", &"iron_hammer",
			&"hunter_bow", &"wind_longbow", &"academy_staff", &"archmage_staff"
		]:
			if not gs.owned_weapons.has(w_id):
				gs.owned_weapons.append(w_id)
		gs.equip_weapon(&"iron_sword")
		for s_id: StringName in SkillDatabase.all_ids():
			gs.learn_skill(s_id, 0)
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.inventory_changed.emit()

	# 0. Uji TutorialDialog 1/6 secara langsung (W·A·S·D satu baris + tip tidak terpotong)
	await _teleport_benua_region(&"village")
	await _dismiss_any_dialogue(4)
	var sm: Node = _main.get_node_or_null("UILayer/StoryManager")
	if sm != null:
		var ft0: Node = sm.get(&"_feature_tooltip")
		if ft0 != null:
			var td: Node = ft0.get(&"_lesson_dialog")
			if td != null and td.has_method(&"open_lesson"):
				td.call(&"open_lesson", &"move", "kb")
				await _wait_seconds(0.45)
				await _shot("r4_tutorial_dialog_fixed", true)
				td.call(&"close_lesson")
				await _wait_seconds(0.25)

	# 1. Uji FeatureTooltip + RegionBanner anti-overlap di Desa Lumina
	if sm != null:
		var ft: Node = sm.get(&"_feature_tooltip")
		if ft != null and ft.has_method(&"show_action"):
			ft.call(&"show_action", "Temui Mila", "Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun")
			await _wait_seconds(0.30)
			await _shot("r4_feature_tooltip_no_overlap", true)
			ft.call(&"hide_tooltip")
			await _wait_seconds(0.20)

	# 2. Uji Potret Mila (harus pirang pita merah muda) + Auto-Close saat pindah peta
	var mila_dlg: DialogueData = DialogueData.new()
	mila_dlg.id = &"qa_mila_check"
	mila_dlg.speaker_key = "Mila"
	mila_dlg.line_keys = PackedStringArray(["Kata orang dewasa nggak boleh deket-deket... tapi mata Kakak nggak jahat kok."])
	EventsBus.ref.dialogue_requested.emit(mila_dlg)
	await _wait_seconds(0.45)
	await _shot("r4_mila_portrait_fixed", true)
	# Pindah peta langsung tanpa menutup dialog -> harus otomatis menutup DialogueBox!
	await _open_interior("res://maps/interiors/arsip.tscn")
	if DialogueBox.ref != null and DialogueBox.ref.visible:
		_log_finding("R4_DIALOGUE_STILL_OPEN_AFTER_MAP_CHANGE")
	await _shot("r4_arsip_no_red_bar", true)

	# 3. Uji Homestead Paginated Choice Menu di Rumah Arka (0 overflow!)
	if await _open_interior("res://maps/interiors/home.tscn"):
		var hc: Node = SceneService.ref.get_current_map().find_child("HomesteadController", true, false)
		if hc != null and hc.has_method(&"_on_open_home_build"):
			hc.call(&"_on_open_home_build", _player())
			await _wait_seconds(0.45)
			await _shot("r4_homestead_paginated_choices", true)
			# Klik Tutup (tombol terakhir) agar bersih
			if sm != null:
				var btns: Variant = sm.get(&"_choice_buttons")
				if btns is Array and not (btns as Array).is_empty():
					var last_b: Button = (btns as Array).back() as Button
					if last_b != null:
						last_b.pressed.emit()
						await _wait_seconds(0.30)

	# 4. Sweep Bersih SEMUA Menu UI (Inventory, Journal 3 tab, WorldMap, Pause, Shop Buy/Sell, Cooking, Caravan, Touch HUD)
	await _teleport_benua_region(&"village")
	await _wait_seconds(0.30)

	await _tap_action(&"inventory", 0.08)
	await _wait_seconds(0.45)
	await _shot("r4_ui_inventory_clean", true)
	await _tap_action(&"inventory", 0.08)
	await _wait_seconds(0.25)

	await _tap_action(&"journal", 0.08)
	await _wait_seconds(0.45)
	var jrn_m: Node = _main.get_node_or_null("UILayer/JournalMenu")
	await _shot("r4_ui_journal_quests_clean", true)
	if jrn_m != null and jrn_m.has_method(&"open_skills_menu"):
		jrn_m.call(&"open_skills_menu")
		await _wait_seconds(0.30)
		await _shot("r4_ui_journal_skills_clean", true)
	if jrn_m != null and jrn_m.has_method(&"open_forge_menu"):
		jrn_m.call(&"open_forge_menu")
		await _wait_seconds(0.30)
		await _shot("r4_ui_journal_forge_clean", true)
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.25)

	await _tap_action(&"world_map", 0.08)
	await _wait_seconds(0.55)
	await _shot("r4_ui_world_map_clean", true)
	await _tap_action(&"world_map", 0.08)
	await _wait_seconds(0.25)

	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.45)
	await _shot("r4_ui_pause_clean", true)
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.25)

	var s_m: ShopMenu = _main.get_node_or_null("UILayer/ShopMenu") as ShopMenu
	EventsBus.ref.shop_requested.emit(&"village_market", "ui_shop_village", [] as Array[StringName])
	await _wait_seconds(0.45)
	await _shot("r4_ui_shop_buy_clean", true)
	if s_m != null and s_m.tab_sell != null:
		s_m.tab_sell.emit_signal(&"pressed")
		await _wait_seconds(0.30)
		await _shot("r4_ui_shop_sell_clean", true)
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.25)

	EventsBus.ref.cooking_requested.emit("cooking_title")
	await _wait_seconds(0.45)
	await _shot("r4_ui_cooking_clean", true)
	var c_m: Node = _main.get_node_or_null("UILayer/CookingMenu")
	if c_m != null and c_m.has_method(&"close_modal"):
		c_m.call(&"close_modal")
	await _wait_seconds(0.25)

	EventsBus.ref.caravan_requested.emit(&"village", "Supir Kafilah")
	await _wait_seconds(0.45)
	await _shot("r4_ui_caravan_clean", true)
	await _tap_action(&"pause", 0.08)
	await _wait_seconds(0.25)

	EventsBus.ref.touch_controls_toggled.emit(true)
	await _wait_seconds(0.35)
	await _shot("r4_ui_touch_hud_clean", true)
	EventsBus.ref.touch_controls_toggled.emit(false)
	await _wait_seconds(0.20)

	# 5. Uji Tempur Bersih di Forest: Unarmed hit, Sword + Charge + Outline DamageNumber, Bow (ComboBar hidden!), Forest Hunter Camp bebas pohon, & Dialogue Lock!
	await _teleport_benua_region(&"forest")
	var pl: Player = _player()
	# Foto kemah pemburu hutan di posisi baru (360, 424)
	if pl != null:
		var forest_rect: Rect2i = WorldLayout.get_rect(&"forest")
		pl.global_position = Vector2(forest_rect.position) + Vector2(360.0, 444.0)
		await _wait_seconds(0.35)
		await _shot("r4_forest_camp_clear_of_tree", false)

	var target: EnemyBase = _find_or_spawn_combat_target(pl, 350)
	if target != null and pl != null:
		# a. Unarmed combo harus mengurangi HP musuh!
		gs.equipped_weapon_id = &""
		EventsBus.ref.inventory_changed.emit()
		await _prepare_combat_encounter(pl, target, Vector2(-18.0, 2.0))
		pl.invuln_timer = 0.6
		var hp0: int = target.hp
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.14)
		await _shot("r4_unarmed_clean_hit", false)
		await _wait_seconds(0.36)
		if is_instance_valid(target) and target.hp >= hp0:
			_log_finding("R4_UNARMED_STILL_NO_HIT: %d -> %d" % [hp0, target.hp])

		# b. Sword Charge + DamageNumber outline 4-arah kontras tinggi
		gs.equip_weapon(&"iron_sword")
		await _prepare_combat_encounter(pl, target, Vector2(-28.0, 2.0))
		_press_action(&"attack")
		await _wait_seconds(0.58)
		_release_action(&"attack")
		await _wait_seconds(0.10)
		await _shot("r4_sword_charge_clean_vfx", false)
		await _wait_seconds(0.40)

		# c. Bow equipped -> ComboChainBar HARUS sembunyi (tidak ada ikon palu/pedang)
		gs.equip_weapon(&"wind_longbow")
		await _prepare_combat_encounter(pl, target, Vector2(-68.0, 2.0))
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.12)
		await _shot("r4_bow_no_stale_combobar", false)
		await _wait_seconds(0.35)

		# d. Uji Dialogue Freeze: buka dialog di samping musuh -> musuh diam 100%, player tidak bisa serang!
		var hp_pl_before: int = gs.hp
		var hp_en_before: int = target.hp if is_instance_valid(target) else 0
		var test_dlg: DialogueData = DialogueData.new()
		test_dlg.id = &"qa_freeze_check"
		test_dlg.speaker_key = "Pemburu Raka"
		test_dlg.line_keys = PackedStringArray(["Jamur beracun sudah biasa di sini, asal tahu jaraknya. Yang bikin aku waspada justru komplotan bandit penjarah yang makin berani bikin tenda di selatan."])
		EventsBus.ref.dialogue_requested.emit(test_dlg)
		await _wait_seconds(0.15)
		await _tap_action(&"attack", 0.06)
		await _wait_seconds(0.55)
		await _shot("r4_dialogue_3lines_no_orphan_enemies_frozen", true)
		if gs.hp < hp_pl_before:
			_log_finding("R4_ENEMY_STILL_DAMAGED_PLAYER_IN_DIALOGUE")
		if is_instance_valid(target) and target.hp < hp_en_before:
			_log_finding("R4_PLAYER_STILL_ATTACKED_IN_DIALOGUE")
		DialogueBox.close_chain()
		await _wait_seconds(0.20)

	# 6. Uji Desa Rempah Spawn + Ibu Kota Minimap Label
	await _teleport_benua_region(&"desa_rempah")
	await _shot("r4_desa_rempah_clear_spawn", false)
	await _teleport_benua_region(&"ibu_kota")
	await _shot("r4_ibu_kota_minimap_label", false)

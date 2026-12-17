extends SceneTree
## Inspeksi integrasi sempit/offline; tidak menjalankan suite test.
const Profile = preload("res://systems/combat/weapon_combo_profile.gd")
const Vfx = preload("res://systems/combat/weapon_combo_vfx.gd")
const PLAYER: PackedScene = preload("res://systems/player/player.tscn")
var _issues: Array[String] = []

func _init() -> void:
	_run.call_deferred()

func _require(ok: bool, message: String) -> void:
	if not ok:
		_issues.append(message)
		push_error(message)

func _run() -> void:
	var scene: Node2D = Node2D.new()
	root.add_child(scene)
	current_scene = scene
	var player: Player = PLAYER.instantiate() as Player
	scene.add_child(player)
	await process_frame
	await process_frame
	player.set_process(false)
	player.set_physics_process(false)
	player.state_machine.set_process(false)
	player.state_machine.set_physics_process(false)
	var gs: GameStateStore = GameStateStore.ref
	if "--jurus" in OS.get_cmdline_user_args():
		await _inspect_jurus(scene, player, gs)
		scene.queue_free()
		await process_frame
		quit(0 if _issues.is_empty() else 1)
		return
	player.use_weapon_clips = true
	var cases: int = 0
	for kind: String in ["sword", "axe", "spear"]:
		gs.equipped_weapon_id = {"sword": &"iron_sword", "axe": &"battle_axe", "spear": &"iron_spear"}[kind]
		player.call("_sync_rig_weapon")
		for direction: int in range(8):
			player.combo_window = 0.0
			player.update_facing(Vector2.DOWN.rotated(float(direction) * PI / 4.0))
			gs.stamina = 1000.0
			player.state_machine.transition_to(&"Attack")
			var visual: ModularCharacterV2 = player.get_pixel_rig().get_v2_visual()
			for stage: int in range(1, 4):
				_require(player.combo_step == stage, "Tahap kombo salah: %s %d" % [kind, stage])
				var state: PlayerAttackState = player.state_machine.current as PlayerAttackState
				_require(not player.combat_anim.is_playing(), "Track hitbox lama masih berjalan")
				var active_at: float = Profile.time_before(kind, stage, 4) + 0.001
				state.physics_update(active_at)
				_require(int(visual.get("_frame_idx")) == 4, "Hitbox tidak sinkron dengan pose kontak")
				var expected: Vector2 = visual.to_global(visual.weapon_contact_local())
				_require(player.melee_hitbox.global_position.distance_to(expected) < 0.01, "Hitbox terlepas dari ujung senjata")
				_require(player.melee_hitbox.contact_vfx.is_valid(), "Callback benturan kosong")
				_require(player.melee_hitbox.combo_stage == stage, "Metadata reaksi musuh tidak mengikuti tahap kombo")
				_require(player.melee_hitbox.push_direction.is_equal_approx(player.facing.normalized()), "Arah dorongan tidak mengikuti serangan")
				var before: int = scene.get_child_count()
				player.melee_hitbox.contact_vfx.call(scene, Vector2(100, 100))
				_require(scene.get_child_count() == before + 1, "Efek benturan gagal dibuat")
				scene.get_child(scene.get_child_count() - 1).free()
				if stage < 3:
					player.attack_buffered = true
					state.physics_update(Profile.time_before(kind, stage, 6) - active_at + 0.001)
				else:
					state.physics_update(Profile.time_before(kind, stage, 8) - active_at + 0.001)
					_require(player.state_machine.is_in(&"Idle"), "Finisher tidak kembali diam")
					_require(not visual.use_weapon_attack_vfx, "Efek tertinggal setelah kombo")
				cases += 1
			await process_frame
	gs.equipped_weapon_id = &""
	player.call("_sync_rig_weapon")
	player.combo_window = 0.0
	player.state_machine.transition_to(&"Attack")
	_require(not player.get_pixel_rig().get_v2_visual().use_weapon_attack_clips, "Tangan kosong memakai klip senjata")
	player.state_machine.transition_to(&"Idle")
	gs.equipped_weapon_id = &"iron_sword"
	player.call("_sync_rig_weapon")
	for cancel: StringName in [&"Roll", &"Hurt", &"Charge", &"Locked"]:
		player.combo_window = 0.0
		player.state_machine.transition_to(&"Attack")
		(player.state_machine.current as PlayerAttackState).physics_update(Profile.time_before("sword", 1, 3) + 0.001)
		player.state_machine.transition_to(cancel)
		_require(not player.get_pixel_rig().get_v2_visual().use_weapon_attack_vfx, "Jejak tertinggal saat %s" % cancel)
		player.state_machine.transition_to(&"Idle")
	player.combo_window = 0.0
	player.state_machine.transition_to(&"Attack")
	(player.state_machine.current as PlayerAttackState).physics_update(Profile.time_before("sword", 1, 4) + 0.001)
	var enemy_scene: PackedScene = ResourceLoader.load("res://systems/enemies/enemy_base.tscn") as PackedScene
	var enemy: EnemyBase = enemy_scene.instantiate() as EnemyBase
	enemy.data = ResourceLoader.load("res://data/enemies/ember_slime.tres") as EnemyData
	enemy.position = Vector2(500, 500)
	scene.add_child(enemy)
	await process_frame
	enemy.set_physics_process(false)
	enemy.state_machine.set_physics_process(false)
	var old_hp: int = enemy.hp
	var old_effects: int = scene.get_child_count()
	enemy.call("_on_hurtbox_hurt", player.melee_hitbox)
	_require(enemy.hp < old_hp, "Benturan aktual tidak mengurangi HP musuh")
	_require(scene.get_child_count() > old_effects, "Benturan aktual tidak menghasilkan efek")
	player.state_machine.transition_to(&"Idle")
	print_rich("Inspeksi gameplay: %d kombinasi senjata/tahap/arah; %d masalah." % [cases, _issues.size()])
	scene.queue_free()
	await process_frame
	quit(0 if _issues.is_empty() else 1)


## Jalankan dengan --headless --script res://tools/inspect_weapon_combo_gameplay.gd -- --jurus
func _inspect_jurus(scene: Node2D, player: Player, gs: GameStateStore) -> void:
	var bar := ComboChainBar.new()
	scene.add_child(bar)
	var journal: JournalMenu = preload("res://ui/journal_menu.tscn").instantiate() as JournalMenu
	scene.add_child(journal)
	journal._tab = "skills"
	journal._rebuild()
	var visual: ModularCharacterV2 = player.get_pixel_rig().get_v2_visual()
	player.set_physics_process(true)
	player.state_machine.set_physics_process(true)
	var pairs: int = 0
	for basic: StringName in ComboDatabase.BASIC_STYLES:
		(journal.list_box.get_child(0).get_child(ComboDatabase.basic_tab(basic)) as Button).pressed.emit()
		_pick_style(journal, basic)
		_require(gs.basic_style_id == basic, "Pilihan dasar keliru")
		(journal.list_box.get_child(0).get_child(ComboDatabase.StyleTab.FINISHER) as Button).pressed.emit()
		for id: StringName in ComboDatabase.FINISHERS:
			_pick_style(journal, id)
			_require(gs.finisher_id == id and gs.to_dict().get("finisher_id") == String(id), "Pilihan jurnal tidak tersimpan")
			_require(bar.get_child_count() == 0 and bar._chain == player.combo_chain_ids(), "HUD pamungkas keliru")
			gs.equipped_weapon_id = &"iron_sword" if pairs % 2 == 0 else &""
			gs.equipped_armor_id = &"iron_chainmail" if pairs % 3 == 0 else &""
			player.call("_sync_rig_weapon")
			player.update_facing(Vector2.DOWN.rotated(float(pairs % 8) * PI / 4.0))
			if id == ComboDatabase.FINISHERS[0]:
				for taps: int in [1, 2, 3]:
					await _inspect_taps(player, visual, gs, taps)
			await _inspect_taps(player, visual, gs, 4)
			pairs += 1
		print_rich("Gaya %s, %d pasangan selesai" % [basic, pairs])
	gs.select_finisher(&"meteor")
	gs.select_basic_style(&"angin")
	var saved: Dictionary = gs.to_dict()
	gs.select_finisher(&"naga")
	gs.select_basic_style(&"silat")
	gs.from_dict(saved)
	_require(gs.finisher_id == &"meteor" and gs.basic_style_id == &"angin", "Gaya berubah setelah dimuat")
	saved.erase("finisher_id")
	saved.erase("basic_style_id")
	gs.from_dict(saved)
	_require(gs.finisher_id == ComboDatabase.DEFAULT_FINISHER and gs.basic_style_id == ComboDatabase.DEFAULT_BASIC, "Simpanan lama")
	await _inspect_area(scene, player)


func _pick_style(journal: JournalMenu, id: StringName) -> void:
	var card: Node = journal.list_box.find_child("Style_" + String(id), true, false)
	if card is Button:
		(card as Button).pressed.emit()
		return
	var buttons: Array[Node] = card.find_children("*", "Button", true, false)
	if not buttons.is_empty():
		(buttons[0] as Button).pressed.emit()


func _inspect_taps(player: Player, visual: ModularCharacterV2, gs: GameStateStore, taps: int) -> void:
	player.reset_combo_chain()
	gs.stamina = 100.0
	var hits: int = 0
	var active: bool = false
	var sent: int = 0
	var frames: Array[String] = []
	var v31_frames: Array[int] = []
	var v31_ticks: int = 0
	var id: StringName = gs.finisher_id
	var spec: Dictionary = ComboDatabase.RULES.data.pamungkas[String(id)]
	for frame: int in 300:
		await physics_frame
		Input.action_release(&"attack")
		var state: PlayerAttackState = player.state_machine.current as PlayerAttackState
		if frame > 3 and state == null:
			break
		if state != null:
			if state._hitbox_on and not active:
				hits += 1
				var area: float = ComboDatabase.area_radius(id) if hits == 4 else 0.0
				var shape: CircleShape2D = player.melee_shape.shape as CircleShape2D
				_require(player.melee_hitbox.push_direction.is_zero_approx() == (area > 0.0), "Arah benturan keliru")
				if area > 0.0:
					_require(is_equal_approx(shape.radius, area), "Radius tidak sesuai")
			active = state._hitbox_on
			if player.chain_index == 3:
				var key: String = "%s/%d" % [visual.current_anim, visual.current_frame_index()]
				if frames.is_empty() or frames.back() != key:
					frames.append(key)
			else:
				_require(visual.current_anim == ComboDatabase.anim_for(player.chain_move_id), "Pose dasar keliru")
				if gs.basic_style_id in ComboDatabase.V31_STYLES:
					var idx: int = visual.current_frame_index()
					v31_ticks += 1
					if v31_frames.is_empty() or v31_frames.back() != idx:
						v31_frames.append(idx)
						var src: String = ModularCharacterV2.V3_JURUS_DIR + "arka_" + String(player.chain_move_id)
						_require(visual._spr_body.texture.resource_path == src + ".png", "Atlas tubuh V3.1 berbeda")
						_require(visual._spr_vfx_front.texture.resource_path == src + "_depan.png" and visual._spr_vfx_back.texture.resource_path == src + "_belakang.png", "Efek V3.1 berbeda")
						var path: Array = ComboDatabase.V31_TRACKS.data[String(player.chain_move_id)][visual.current_dir]
						var point: Vector3 = ComboDatabase.v31_root(path, idx)
						var anchor: Vector2 = visual.global_position - Vector2(point.x, point.y - point.z)
						_require(visual._spr_vfx_front.global_position.is_equal_approx(anchor), "Efek V3.1 bergeser")
		if frame == 0 or (sent < taps and hits == sent and active):
			Input.action_press(&"attack")
			sent += 1
	Input.action_release(&"attack")
	_require(hits == taps and sent == taps and player.state_machine.is_in(&"Idle"), "Benturan keliru %s %d" % [id, taps])
	if gs.basic_style_id in ComboDatabase.V31_STYLES and taps >= 3:
		_require(v31_frames == range(32), "Urutan asli V3.1 terputus %s" % gs.basic_style_id)
		_require(absf(float(v31_ticks) - 1.92 * Engine.physics_ticks_per_second) <= 1.0, "Durasi V3.1 keliru %d tick" % v31_ticks)
	var expected: Array[String] = []
	if taps == 4:
		if spec.has("bagian"):
			for part: Array in spec.bagian:
				for i: int in range(int(part[1]), int(part[2]) + 1):
					expected.append("combo_%s/%d" % [part[0], i])
		else:
			var total: int = preload("res://assets/rig_3d_v2/v3_jurus/lintasan.json").data[String(id)][0].size()
			for i: int in total:
				expected.append("combo_%s/%d" % [id, i])
	_require(frames == expected, "Urutan bingkai keliru %s" % id)


func _inspect_area(scene: Node2D, player: Player) -> void:
	var counts: Array[int] = [0, 0, 0]
	for i: int in 3:
		var target := Node2D.new()
		target.position = player.global_position + Vector2([25, -25, 50][i], -10)
		var hurt := Hurtbox.new()
		hurt.collision_layer = 4
		hurt.collision_mask = 16
		var shape := CollisionShape2D.new()
		var circle := CircleShape2D.new()
		circle.radius = 2.0
		shape.shape = circle
		hurt.add_child(shape)
		target.add_child(hurt)
		scene.add_child(target)
		hurt.hurt.connect(func(_hit: Hitbox) -> void: counts[i] += 1)
	await physics_frame
	player.activate_melee_hitbox(5, ComboDatabase.area_radius(&"meteor"))
	for frame: int in 6:
		await physics_frame
	player.deactivate_melee_hitbox()
	print_rich("Benturan kiri, kanan, luar %s" % [counts])
	_require(counts == [1, 1, 0], "Cakupan area atau jumlah benturan tidak tepat")

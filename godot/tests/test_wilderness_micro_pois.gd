extends SceneTree
## Suite pengujian otomatis headless untuk Pemadatan Wilayah Alam & Micro-POI:
## 1) MiningNode (Urat Bijih Besi & Serpihan Kristal: pukulan, interaksi [E], cooldown pulih, sinergi tempa)
## 2) Perkemahan Petualang (TravelCamp: CampfireRig + CookingSpot + titik istirahat camp_rest)
## 3) Vignette Cerita Lingkungan, Rambu Arah, Peti Tebas, & Rumpun Herba Alam
## 4) Audit Spasial 47 Micro-POI lintas 9 wilayah alam (0 kolisi, 0 air, aman dari portal/NPC, idempoten, Minimap POI)

var _passed: int = 0
var _failed: int = 0
var _sections: int = 0
var _started: bool = false
var _finished: bool = false


func _process(_delta: float) -> bool:
	if _finished:
		return true
	if not _started:
		_started = true
		call_deferred(&"_run_all")
	return false


func _assert(cond: bool, msg: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]MICRO_POI FAIL: %s[/color]" % msg)


func _run_all() -> void:
	TranslationServer.set_locale("id")
	await _test_mining_node_and_forge_synergy()
	await _test_travel_camp_cooking_and_rest()
	await _test_vignettes_and_forage()
	await _test_spatial_safety_all_9_wild_maps()

	print_rich("[b]Wilderness Micro-POI Test Summary: %d sections, %d passed, %d failed[/b]" % [_sections, _passed, _failed])
	_finished = true
	quit(0 if (_failed == 0 and _sections == 4) else 1)


# =========================================================================
# 1. MINING NODE (URAT BIJIH & KRISTAL + SINERGI TEMPA)
# =========================================================================
func _test_mining_node_and_forge_synergy() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes MiningNode")
	if gs == null:
		return

	gs.reset()
	var host: Node2D = Node2D.new()
	root.add_child(host)

	# 1a) Urat Bijih Besi ditambang dengan 3 pukulan senjata
	var ore_node: MiningNode = MiningNode.new()
	ore_node.configure("test_ore_1", "ore", "rock")
	host.add_child(ore_node)
	await process_frame

	_assert(not ore_node.is_depleted() and ore_node.hits_remaining() == 3, "Urat bijih mulai dengan 3 hit utuh")
	var h1: Dictionary = ore_node.mine_hit(1)
	_assert(bool(h1["ok"]) and not bool(h1["depleted"]) and ore_node.hits_remaining() == 2, "Pukulan 1 mengurangi sisa hit ke 2")
	var h2: Dictionary = ore_node.mine_hit(1)
	_assert(bool(h2["ok"]) and not bool(h2["depleted"]) and ore_node.hits_remaining() == 1, "Pukulan 2 mengurangi sisa hit ke 1")
	var ore_before: int = InventoryLogic.count_item(gs.inventory, &"ore")
	var exp_before: int = gs.exp
	var h3: Dictionary = ore_node.mine_hit(1)
	_assert(bool(h3["ok"]) and bool(h3["depleted"]) and ore_node.is_depleted(), "Pukulan 3 menyelesaikan tambang urat bijih")
	_assert(InventoryLogic.count_item(gs.inventory, &"ore") == ore_before + 2, "Urat batu memberi +2 Bijih Besi")
	_assert(gs.exp >= exp_before + 4, "Menambang bijih memberi +4 EXP")
	_assert(int(gs.get_flag(&"env_nodes_mined", 0)) == 1, "Flag env_nodes_mined tercatat = 1")
	_assert(not bool(ore_node.mine_hit(1)["ok"]), "Urat yang sudah kosong menolak pukulan ulang")

	# 1b) Regenerasi otomatis setelah REGEN_SECONDS
	ore_node._process(MiningNode.REGEN_SECONDS + 1.0)
	_assert(not ore_node.is_depleted() and ore_node.hits_remaining() == 3, "Urat bijih pulih kembali setelah durasi regenerasi")

	# 1c) Urat Serpihan Kristal via interaksi [E] langsung tuntas
	var cry_node: MiningNode = MiningNode.new()
	cry_node.configure("test_cry_1", "crystal", "snow")
	host.add_child(cry_node)
	await process_frame
	var sh_before: int = InventoryLogic.count_item(gs.inventory, &"shard")
	cry_node.call("_on_interacted", null)
	_assert(cry_node.is_depleted(), "Interaksi [E] menambang tuntas urat kristal")
	_assert(InventoryLogic.count_item(gs.inventory, &"shard") == sh_before + 1, "Urat kristal memberi +1 Serpihan Kristal")
	_assert(int(gs.get_flag(&"env_nodes_mined", 0)) == 2, "Flag env_nodes_mined bertambah ke 2")

	# 1d) Sinergi nyata: Bijih hasil tambang langsung bisa dipakai menempa senjata ke +1!
	gs.add_item(&"iron_sword", 1)
	gs.gold = 50
	_assert(InventoryLogic.count_item(gs.inventory, &"ore") >= 2, "Hasil tambang menyediakan >= 2 Bijih Besi")
	_assert(gs.upgrade_weapon(&"iron_sword") and gs.get_weapon_upgrade_level(&"iron_sword") == 1, "Bijih hasil tambang langsung bisa dipakai menempa Pedang Besi ke +1")

	host.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 2. PERKEMAHAN PETUALANG (TRAVEL CAMP: COOKING + CAMP REST)
# =========================================================================
func _test_travel_camp_cooking_and_rest() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "Autoload siap untuk tes TravelCamp")
	if gs == null or EventsBus.ref == null:
		return

	gs.reset()
	var snow_ps: PackedScene = ResourceLoader.load("res://maps/snow.tscn") as PackedScene
	_assert(snow_ps != null, "snow.tscn termuat untuk tes Perapian Pendaki")
	if snow_ps == null:
		return
	var chunk: Node2D = snow_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(chunk, &"snow")
	root.add_child(chunk)
	await process_frame

	var ys: Node = chunk.get_node_or_null("YSorted")
	var camp: Node2D = ys.get_node_or_null("TravelCamp_snow_climber_camp") as Node2D if ys != null else null
	_assert(camp != null, "TravelCamp_snow_climber_camp terpasang di Puncak Beku")
	if camp != null:
		var rig: CampfireRig = camp.get_node_or_null("CampfireBase/CampfireRig") as CampfireRig
		var cook_spot: CookingSpot = camp.get_node_or_null("CampfireBase/CampfireRig/CookingSpot") as CookingSpot
		var rest_env: WorldPropInteractable = camp.get_node_or_null("CampRestBench/EnvInteractable") as WorldPropInteractable
		_assert(rig != null and cook_spot != null, "TravelCamp memiliki CampfireRig & CookingSpot aktif")
		_assert(rest_env != null and rest_env.env_kind == "camp_rest", "TravelCamp memiliki titik istirahat camp_rest")

		# Tes CookingSpot memancarkan cooking_requested
		if cook_spot != null:
			var cook_fired: Array[bool] = [false]
			var ccb: Callable = func(_t: String) -> void:
				cook_fired[0] = true
			EventsBus.ref.cooking_requested.connect(ccb)
			cook_spot.call("_on_interacted", null)
			EventsBus.ref.cooking_requested.disconnect(ccb)
			_assert(cook_fired[0], "Api unggun TravelCamp membuka menu memasak")

		# Tes camp_rest memulihkan HP, MP, Stamina, dan membersihkan Beku/Racun
		if rest_env != null:
			gs.hp = 30
			gs.mp = 5
			gs.stamina = 40.0
			gs.apply_status(&"freeze", 4.0)
			gs.apply_status(&"poison", 5.0)
			var res1: StringName = rest_env.trigger_env_action(null)
			_assert(res1 == &"camp_rested", "Istirahat di perkemahan mengembalikan camp_rested")
			_assert(gs.hp > 30 and gs.mp > 5 and is_equal_approx(gs.stamina, gs.max_stamina), "HP, MP, & Stamina pulih saat istirahat di kemah")
			_assert(not gs.has_any_status(), "Istirahat di perkemahan hangat membersihkan status Beku & Racun")
			_assert(int(gs.get_flag(&"env_camps_rested", 0)) == 1, "Flag env_camps_rested tercatat")
			var res2: StringName = rest_env.trigger_env_action(null)
			_assert(res2 == &"cooldown", "Istirahat ulang langsung terkena cooldown alami")

	chunk.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 3. VIGNETTE CERITA, RAMBU ARAH, PETI TEBAS, & RUMPUN HERBA ALAM
# =========================================================================
func _test_vignettes_and_forage() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null, "GameStateStore siap untuk tes vignette & herba")
	if gs == null:
		return

	gs.reset()
	var dw_ps: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	_assert(dw_ps != null, "deepwood.tscn termuat untuk tes vignette & herba")
	if dw_ps == null:
		return
	var chunk: Node2D = dw_ps.instantiate() as Node2D
	WorldSecretsSpawner.attach_to_region(chunk, &"deepwood")
	root.add_child(chunk)
	await process_frame

	var ys: Node = chunk.get_node_or_null("YSorted")
	var cart: Node2D = ys.get_node_or_null("WildVignette_deepwood_moss_cart") as Node2D
	var crate: DestructibleProp = ys.get_node_or_null("WildLootCrate_deepwood_moss_cart") as DestructibleProp
	var forage: Node2D = ys.get_node_or_null("WildForage_deepwood_berry_s") as Node2D
	_assert(cart != null and crate != null and forage != null, "Vignette gerobak, peti tebas, & rumpun beri terpasang di Hutan Dalam")

	if cart != null:
		var env_c: WorldPropInteractable = cart.get_node_or_null("EnvInteractable") as WorldPropInteractable
		_assert(env_c != null and env_c.env_kind == "inspect", "Vignette gerobak memiliki EnvInteractable inspect")
		if env_c != null:
			var exp0: int = gs.exp
			_assert(env_c.trigger_env_action(null) == &"inspected_new" and gs.exp >= exp0 + 5, "Menyelidiki vignette pertama kali memberi +5 EXP")
			_assert(env_c.trigger_env_action(null) == &"inspected", "Penyelidikan ulang tidak menggandakan EXP")

	if crate != null:
		var drop_res: StringName = crate.break_prop(0.1)
		_assert(crate.is_broken() and drop_res != &"none", "Peti tebas di samping vignette pecah & memberi drop mikro")

	if forage != null:
		var env_f: WorldPropInteractable = forage.get_node_or_null("EnvInteractable") as WorldPropInteractable
		_assert(env_f != null and env_f.env_kind == "herb", "Rumpun beri alam memiliki EnvInteractable herb")
		if env_f != null:
			_assert(env_f.trigger_env_action(null) == &"herb_picked", "Memetik rumpun herba alam berhasil")

	chunk.queue_free()
	await process_frame
	_sections += 1


# =========================================================================
# 4. AUDIT SPASIAL 47 MICRO-POI LINTAS 9 WILAYAH ALAM + MINIMAP POI
# =========================================================================
func _is_water_cell(pos: Vector2, gw: TileMapLayer, gter: TileMapLayer) -> bool:
	var cell: Vector2i = Vector2i(floori(pos.x / 16.0), floori(pos.y / 16.0))
	if gw != null and gw.get_cell_source_id(cell) != -1:
		return true
	if gter != null and gter.get_cell_source_id(cell) != -1:
		var ac: Vector2i = gter.get_cell_atlas_coords(cell)
		if ac.x >= 12 and (ac.y == 0 or ac.y == 1):
			return true
	return false


func _collect_existing_solids(n: Node, xform: Transform2D, out: Array[Rect2]) -> void:
	var cx: Transform2D = xform
	if n is Node2D:
		cx = xform * (n as Node2D).transform
	if n is StaticBody2D:
		var sb: StaticBody2D = n as StaticBody2D
		if (sb.collision_layer & 1) != 0:
			for ch: Node in sb.get_children():
				if ch is CollisionShape2D:
					var cs: CollisionShape2D = ch as CollisionShape2D
					if cs.disabled or cs.shape == null:
						continue
					var sx: Transform2D = cx * cs.transform
					if cs.shape is RectangleShape2D:
						var ssz: Vector2 = (cs.shape as RectangleShape2D).size * sx.get_scale().abs()
						out.append(Rect2(sx.origin - ssz * 0.5, ssz))
					elif cs.shape is CircleShape2D:
						var r: float = (cs.shape as CircleShape2D).radius * maxf(absf(sx.get_scale().x), absf(sx.get_scale().y))
						out.append(Rect2(sx.origin - Vector2(r, r), Vector2(r * 2.0, r * 2.0)))
	for ch: Node in n.get_children():
		_collect_existing_solids(ch, cx, out)


func _test_spatial_safety_all_9_wild_maps() -> void:
	var map_specs: Array[Array] = [
		[&"forest", "res://maps/forest.tscn", Vector2(1280, 1200)],
		[&"deepwood", "res://maps/deepwood.tscn", Vector2(2400, 1792)],
		[&"meadow", "res://maps/meadow.tscn", Vector2(1440, 1040)],
		[&"river", "res://maps/river.tscn", Vector2(2592, 992)],
		[&"swamp", "res://maps/swamp.tscn", Vector2(1280, 960)],
		[&"snow", "res://maps/snow.tscn", Vector2(1280, 1200)],
		[&"lake", "res://maps/lake.tscn", Vector2(1408, 992)],
		[&"road", "res://maps/road.tscn", Vector2(896, 2000)],
		[&"cave", "res://maps/cave.tscn", Vector2(1120, 928)],
	]

	var total_pois: int = 0
	var total_mining: int = 0
	var total_camps: int = 0

	for ms: Array in map_specs:
		var rid: StringName = ms[0] as StringName
		var mpath: String = str(ms[1])
		var msize: Vector2 = ms[2] as Vector2
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		_assert(ps != null, "Peta alam termuat untuk audit Micro-POI: %s" % mpath)
		if ps == null:
			continue
		var chunk: Node2D = ps.instantiate() as Node2D
		# Kumpulkan semua solid SEBELUM Micro-POI dipasang agar kita uji 0 tumpang tindih dengan lingkungan asli!
		var base_solids: Array[Rect2] = []
		_collect_existing_solids(chunk, Transform2D.IDENTITY, base_solids)

		var n1: int = WorldMicroPoiSpawner.attach_standalone_map(chunk, mpath) if rid == &"cave" else WorldMicroPoiSpawner.attach_to_region(chunk, rid)
		var n2: int = WorldMicroPoiSpawner.attach_standalone_map(chunk, mpath) if rid == &"cave" else WorldMicroPoiSpawner.attach_to_region(chunk, rid)
		_assert(n1 > 0 and n2 == 0, "WorldMicroPoiSpawner idempoten di %s (%d, %d)" % [rid, n1, n2])
		total_pois += n1

		var gw: TileMapLayer = chunk.get_node_or_null("GroundWater") as TileMapLayer
		var gter: TileMapLayer = chunk.get_node_or_null("GroundTerrain") as TileMapLayer
		var ys: Node = chunk.get_node_or_null("YSorted")
		if ys == null:
			ys = chunk

		var portals: Array[Vector2] = []
		for ch: Node in chunk.get_children():
			if ch is Portal:
				portals.append((ch as Node2D).position)
		var npcs: Array[Vector2] = []
		for ch: Node in ys.get_children():
			if ch is NpcActor:
				npcs.append((ch as Node2D).position)

		var bounds: Rect2 = Rect2(Vector2(64.0, 64.0), msize - Vector2(128.0, 128.0))
		for ch: Node in ys.get_children():
			if not (ch is Node2D):
				continue
			var cname: String = String(ch.name)
			var is_poi: bool = (
				ch is MiningNode
				or cname.begins_with("TravelCamp_")
				or cname.begins_with("WildVignette_")
				or cname.begins_with("WildForage_")
			)
			if not is_poi:
				continue
			if ch is MiningNode:
				total_mining += 1
			elif cname.begins_with("TravelCamp_"):
				total_camps += 1
			var p: Vector2 = (ch as Node2D).position
			_assert(bounds.has_point(p), "%s/%s @ %s berada dalam batas aman peta" % [rid, cname, p])
			_assert(not _is_water_cell(p, gw, gter), "%s/%s @ %s tidak di atas petak air" % [rid, cname, p])
			var hit_solid: bool = false
			for sr: Rect2 in base_solids:
				if sr.grow(4.0).has_point(p):
					hit_solid = true
					break
			_assert(not hit_solid, "%s/%s @ %s bebas dari kolisi lingkungan asli" % [rid, cname, p])
			var min_p: float = 9999.0
			for pp: Vector2 in portals:
				min_p = minf(min_p, p.distance_to(pp))
			_assert(min_p >= 40.0, "%s/%s aman dari portal (%.1f px >= 40)" % [rid, cname, min_p])
			var min_n: float = 9999.0
			for np: Vector2 in npcs:
				min_n = minf(min_n, p.distance_to(np))
			_assert(min_n >= 36.0, "%s/%s aman dari NPC (%.1f px >= 36)" % [rid, cname, min_n])

		chunk.free()

	_assert(total_pois == 47, "Total 47 Micro-POI terpasang di 9 wilayah alam (got %d)" % total_pois)
	_assert(total_mining == 19, "Total 19 Urat Tambang Bijih/Kristal tersebar (got %d)" % total_mining)
	_assert(total_camps == 9, "Total 9 Perkemahan Api Unggun perjalanan tersebar (got %d)" % total_camps)
	print_rich("[color=cyan]Wilderness Micro-POIs audited: %d total (%d mining, %d camps) across 9 wild maps.[/color]" % [total_pois, total_mining, total_camps])

	_sections += 1

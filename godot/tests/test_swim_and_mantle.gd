extends SceneTree
## Suite tes E2E rigging 8-arah & mekanik berenang (swim_idle, swim_move) serta
## menggapai/menaiki tepi sungai (climb_bank / Mantle) untuk 5 skin Hero PixelKitRig.

const PLAYER_SCENE: PackedScene = preload("res://systems/player/player.tscn")
const PIXEL_KIT_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const RIVER_PATH: String = "res://maps/river.tscn"
const SWAMP_PATH: String = "res://maps/swamp.tscn"
const HERO_SKINS: Array[String] = [
	"hero_arka_v7",
	"hero_knight_v7",
	"hero_academy_v7",
	"hero_ranger_v7",
	"hero_frost_v7",
	"hero_knight_helm_v7",
]

var _passed: int = 0
var _failed: int = 0


func _initialize() -> void:
	create_timer(90.0, true, false, true).timeout.connect(func() -> void:
		print_rich("[color=red]FAIL: watchdog timeout pada test_swim_and_mantle.gd[/color]")
		quit(1)
	)
	_run_suite.call_deferred()


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _run_suite() -> void:
	TranslationServer.set_locale("id")
	var eb: EventsBus = EventsBus.ref
	var base_conns: int = eb.time_of_day_changed.get_connections().size() if eb != null else 0

	await _test_hero_water_atlases_and_rig()
	await _test_river_swim_and_mantle_flow()
	await _test_swamp_biome_colors_and_cleanup()

	if eb != null:
		var end_conns: int = eb.time_of_day_changed.get_connections().size()
		_check(end_conns == base_conns, "0 kebocoran koneksi time_of_day_changed (awal=%d, akhir=%d)" % [base_conns, end_conns])

	print_rich("[b]=== test_swim_and_mantle: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)


func _test_hero_water_atlases_and_rig() -> void:
	var rig: PixelKitRig = PIXEL_KIT_SCENE.instantiate() as PixelKitRig
	root.add_child(rig)
	for sk: String in HERO_SKINS:
		var sheet_path: String = "res://assets/rig/%s/sheet.png" % sk
		var combat_path: String = "res://assets/rig/%s/combat.png" % sk
		var water_path: String = "res://assets/rig/%s/water.png" % sk
		var sh_tex: Texture2D = ResourceLoader.load(sheet_path) as Texture2D
		var cb_tex: Texture2D = ResourceLoader.load(combat_path) as Texture2D
		var wt_tex: Texture2D = ResourceLoader.load(water_path) as Texture2D
		_check(sh_tex != null and sh_tex.get_width() <= 1024 and sh_tex.get_height() <= 1024, "%s sheet.png <= 1024px" % sk)
		_check(cb_tex != null and cb_tex.get_width() <= 1024 and cb_tex.get_height() <= 1024, "%s combat.png <= 1024px" % sk)
		_check(wt_tex != null and wt_tex.get_width() <= 1024 and wt_tex.get_height() <= 1024, "%s water.png tersedia & <= 1024px" % sk)

		rig.set_skin(sk)
		_check(rig._ready_ok, "%s siap dimuat PixelKitRig" % sk)
		var wy: float = rig.get_swim_water_y()
		_check(wy >= 50.0 and wy <= 66.0, "%s swim_water_y valid (%.1f)" % [sk, wy])
		_check(rig.is_action_looping("swim_idle"), "%s swim_idle looping == true" % sk)
		_check(rig.is_action_looping("swim_move"), "%s swim_move looping == true" % sk)
		_check(not rig.is_action_looping("climb_bank"), "%s climb_bank looping == false (one-shot)" % sk)
		for act: String in ["swim_idle", "swim_move", "climb_bank"]:
			rig.restart(act)
			_check(rig.has_action(act) and rig.current_action == act, "%s dapat memutar %s" % [sk, act])
			for d: String in PixelKitRig.DIRS:
				rig.face_dir(d)
				rig._refresh()
				_check(rig._sprite.texture != null, "%s punya frame %s_%s" % [sk, d, act])

	rig.set_skin("hero_arka_v7")
	rig.restart("swim_move")
	rig.set_water_clip(true, 61.0)
	_check(rig._water_clip_enabled and rig._sprite.material is ShaderMaterial, "set_water_clip(true) memasang ShaderMaterial")
	rig.set_water_clip(false)
	_check(not rig._water_clip_enabled and rig._sprite.material == null, "set_water_clip(false) melepas ShaderMaterial")
	root.remove_child(rig)
	rig.free()
	await _test_v2_swim_body()


## Regresi: badan V2 dulu tampil berdiri diam di atas air karena gerakan renang dipetakan ke idle.
func _test_v2_swim_body() -> void:
	var rig: PixelKitRig = PixelKitRig.new()
	rig.use_v2_visual = true
	rig.skin = "hero_arka_v7"
	root.add_child(rig)
	await process_frame
	var v2: ModularCharacterV2 = rig.get_v2_visual()
	rig.set_weapon("iron_sword")
	for act: String in ["swim_idle", "swim_move", "climb_bank"]:
		rig.restart(act)
		_check(v2.current_anim == act, "V2 memutar %s (dapat %s)" % [act, v2.current_anim])
		for node_name: String in ["BaseBody", "Top", "Bottom", "Boots", "HairFront"]:
			var spr: Sprite2D = v2.get_node(node_name) as Sprite2D
			_check(spr.visible and spr.texture != null, "V2 %s punya layer %s" % [act, node_name])
		_check(not (v2.get_node(^"RealWeaponSprite") as Sprite2D).visible, "Senjata disimpan saat %s" % act)
	rig.restart("swim_move")
	rig.set_water_clip(true, rig.get_swim_water_y())
	var surface: Array[float] = []
	for d: String in PixelKitRig.DIRS:
		rig.face_dir(d)
		_check(v2.position.y > PixelKitRig.V2_GROUND_Y + 6.0, "Badan V2 turun ke air arah %s" % d)
		for node_name: String in ["BaseBody", "Top", "HairFront"]:
			var mat: ShaderMaterial = (v2.get_node(node_name) as Sprite2D).material as ShaderMaterial
			_check(mat != null and bool(mat.get_shader_parameter(&"water_on")), "%s terpotong garis air arah %s" % [node_name, d])
			surface.append(v2.position.y + float(mat.get_shader_parameter(&"water_y")))
	_check(surface.min() == surface.max(), "Garis air sama tinggi di semua arah")
	rig.set_water_clip(true, PixelKitRig.WATER_CLIP_DRY_Y)
	_check(v2.position.y == PixelKitRig.V2_GROUND_Y, "Badan kembali setinggi tanah di akhir naik ke tepi")
	rig.set_water_clip(false)
	_check((v2.get_node(^"BaseBody") as Sprite2D).material == null, "Efek air dilepas dari badan di darat")
	_check(not bool(((v2.get_node(^"Top") as Sprite2D).material as ShaderMaterial).get_shader_parameter(&"water_on")), "Efek air dilepas dari baju di darat")
	root.remove_child(rig)
	rig.free()


func _find_riverbank_entry(pl: Player, rmap: Node2D) -> Dictionary:
	var gter: TileMapLayer = rmap.get_node_or_null(^"GroundTerrain") as TileMapLayer
	if gter == null:
		return {}
	for ty: int in range(18, 48):
		for tx: int in range(38, 72):
			var c_dry: Vector2i = Vector2i(tx, ty)
			if gter.get_cell_source_id(c_dry) == -1:
				continue
			var ac_dry: Vector2i = gter.get_cell_atlas_coords(c_dry)
			if ac_dry.x >= 12:
				continue
			for dir_v: Vector2i in [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]:
				var c_wat: Vector2i = c_dry + dir_v
				if gter.get_cell_source_id(c_wat) == -1:
					continue
				var ac_wat: Vector2i = gter.get_cell_atlas_coords(c_wat)
				if not (ac_wat.x >= 12 and (ac_wat.y == 0 or ac_wat.y == 1)):
					continue
				var land_pos: Vector2 = Vector2(float(c_dry.x) * 16.0 + 8.0, float(c_dry.y) * 16.0 + 11.0)
				if PlayerWaterNav.is_point_on_bridge(pl, land_pos):
					continue
				if not PlayerWaterNav.is_footbox_clear_of_water(pl, land_pos):
					continue
				if PlayerWaterNav.is_point_world_blocked(pl, land_pos):
					continue
				pl.global_position = land_pos
				var d_vec: Vector2 = Vector2(float(dir_v.x), float(dir_v.y))
				var res: Dictionary = PlayerWaterNav.find_water_entry_target(pl, d_vec)
				if bool(res.get("ok", false)):
					return {"land": land_pos, "dir": d_vec, "entry": res}
	return {}


func _test_river_swim_and_mantle_flow() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_check(gs != null, "GameStateStore aktif")
	if gs == null:
		return
	gs.reset()
	gs.story_stage = 5
	gs.is_indoor = false
	gs.is_dark_cave = false
	gs.hp = gs.total_max_hp()
	gs.stamina = gs.max_stamina

	var rps: PackedScene = ResourceLoader.load(RIVER_PATH) as PackedScene
	_check(rps != null, "river.tscn dapat dimuat")
	if rps == null:
		return
	var rmap: Node2D = rps.instantiate() as Node2D
	root.add_child(rmap)
	var ys: Node2D = rmap.get_node_or_null(^"YSorted") as Node2D
	_check(ys != null, "river.tscn punya YSorted")
	if ys == null:
		root.remove_child(rmap)
		rmap.free()
		return

	var pl: Player = PLAYER_SCENE.instantiate() as Player
	ys.add_child(pl)
	await physics_frame
	await physics_frame

	# 1. Verifikasi jembatan bukan air
	var bridge_mid: Vector2 = Vector2(1288.0, 632.0)
	_check(PlayerWaterNav.is_point_on_bridge(pl, bridge_mid), "PlayerWaterNav mengenali Bridge_0 river.tscn sebagai jembatan")
	_check(not PlayerWaterNav.is_point_in_water(pl, bridge_mid), "Jembatan Bridge_0 tidak terbaca sebagai air")

	# 2. Guard Prolog awal
	gs.story_stage = 1
	_check(not PlayerWaterNav.can_player_start_swim(pl), "Prolog awal (story_stage == 1) mencegah berenang")
	gs.story_stage = 5
	_check(PlayerWaterNav.can_player_start_swim(pl), "story_stage == 5 di luar ruangan boleh berenang")

	# 3. Cari titik tepi sungai valid dan masuk ke air
	var found: Dictionary = _find_riverbank_entry(pl, rmap)
	_check(not found.is_empty(), "Menemukan titik tepi sungai valid untuk masuk air di river.tscn")
	if found.is_empty():
		root.remove_child(rmap)
		rmap.free()
		return

	var land_pos: Vector2 = found["land"] as Vector2
	var swim_dir: Vector2 = found["dir"] as Vector2
	pl.global_position = land_pos
	pl.update_facing(swim_dir)
	var sh_node: CanvasItem = pl.get_node_or_null(^"Shadow") as CanvasItem
	_check(pl.collision_mask == 137, "Collision mask awal Player == 137 (memuat air & darat)")
	_check(sh_node != null and sh_node.visible, "Shadow terlihat sebelum masuk air")
	_check(pl._water_fx != null and not pl._water_fx.visible, "SwimWaterFx tersembunyi di darat")

	var entered: bool = pl.try_enter_water(swim_dir)
	_check(entered, "Player.try_enter_water() berhasil memicu state Swim")
	_check(pl.is_swimming(), "Player berada di state Swim")
	_check(not pl.get_collision_mask_value(8), "Collision mask bit 8 (water) nonaktif saat Swim")
	_check(sh_node != null and not sh_node.visible, "Shadow disembunyikan saat Swim")
	_check(pl._water_fx != null and pl._water_fx.visible, "SwimWaterFx tampil saat Swim")
	_check(pl._pixel_rig != null and pl._pixel_rig._water_clip_enabled, "Shader waterline clip aktif saat Swim")

	for _fi: int in range(14):
		pl.state_machine._physics_process(0.02)
	_check(PlayerWaterNav.is_point_in_water(pl, pl.global_position + PlayerWaterNav.FOOT_OFFSET), "Setelah glide masuk, kaki Player berada di dalam air")
	_check(pl.is_swimming(), "Player tetap di state Swim setelah glide masuk")
	_check(pl._pixel_rig.current_action == "swim_idle" or pl._pixel_rig.current_action == "swim_move", "PixelKitRig memutar animasi air (%s)" % pl._pixel_rig.current_action)

	# 4. Serangan ringan saat Swim tidak melempar ke Hurt/Idle di atas air
	var hb: Hitbox = Hitbox.new()
	hb.damage = 4
	hb.knockback = 20.0
	pl.invuln_timer = 0.0
	var hp_before: int = gs.hp
	pl._on_hurtbox_hurt(hb)
	hb.free()
	_check(gs.hp < hp_before, "Player tetap menerima damage saat Swim")
	_check(pl.is_swimming(), "Player tetap di state Swim saat terkena hit (tidak terjebak di state Hurt)")
	pl.invuln_timer = 0.0

	# 5. Uji helper tangent air & dorong tepian otomatis memicu Mantle -> climb_bank -> Idle
	var swim_st: PlayerSwimState = pl.state_machine.get_node_or_null(^"Swim") as PlayerSwimState
	_check(swim_st != null, "Node PlayerSwimState tersedia")
	if swim_st != null:
		var tan_h: Vector2 = swim_st._find_water_tangent(pl, Vector2.RIGHT)
		var tan_v: Vector2 = swim_st._find_water_tangent(pl, Vector2.DOWN)
		_check(tan_h is Vector2 and tan_v is Vector2, "PlayerSwimState._find_water_tangent() aman tanpa error typed array")

	var exit_dir: Vector2 = -swim_dir
	var move_act: StringName = &"move_left"
	if exit_dir.x > 0.5:
		move_act = &"move_right"
	elif exit_dir.y < -0.5:
		move_act = &"move_up"
	elif exit_dir.y > 0.5:
		move_act = &"move_down"

	Input.action_press(move_act)
	for _ai: int in range(20):
		pl.state_machine._physics_process(0.02)
		if pl.state_machine.is_in(&"Mantle"):
			break
	Input.action_release(move_act)
	_check(pl.state_machine.is_in(&"Mantle"), "Mendorong ke arah tepian dari air memicu state Mantle otomatis")
	_check(pl._pixel_rig.current_action == "climb_bank", "PixelKitRig memutar animasi climb_bank saat Mantle")
	for _mi: int in range(30):
		pl.state_machine._physics_process(0.02)
	_check(pl.state_machine.is_in(&"Idle"), "Player kembali ke Idle setelah Mantle selesai")
	_check(pl.collision_mask == 137, "Collision mask bit 8 aktif kembali (137) setelah Mantle")
	_check(sh_node != null and sh_node.visible, "Shadow tampil kembali setelah Mantle")
	_check(pl._water_fx != null and not pl._water_fx.visible, "SwimWaterFx nonaktif setelah Mantle")
	_check(pl._pixel_rig != null and not pl._pixel_rig._water_clip_enabled, "Waterline clip nonaktif setelah Mantle")
	_check(PlayerWaterNav.is_footbox_clear_of_water(pl, pl.global_position), "Kotak kaki Player bersih di atas daratan kering usai Mantle")

	# 6. Mati saat berenang memulihkan collision_mask saat Dead & revive_after_respawn
	pl.global_position = land_pos
	_check(pl.try_enter_water(swim_dir), "Player dapat masuk air lagi untuk uji mati & respawn")
	gs.hp = 1
	var fatal_hb: Hitbox = Hitbox.new()
	fatal_hb.damage = 99
	pl.invuln_timer = 0.0
	pl._on_hurtbox_hurt(fatal_hb)
	fatal_hb.free()
	_check(pl.state_machine.is_in(&"Dead"), "Kematian di air mentransisikan ke state Dead")
	_check(pl.collision_mask == 137, "State Dead memulihkan collision_mask == 137")
	gs.hp = gs.total_max_hp()
	pl.revive_after_respawn()
	_check(pl.state_machine.is_in(&"Idle") and pl.collision_mask == 137, "revive_after_respawn memulihkan Idle & collision_mask 137")

	root.remove_child(rmap)
	rmap.free()


func _test_swamp_biome_colors_and_cleanup() -> void:
	var sps: PackedScene = ResourceLoader.load(SWAMP_PATH) as PackedScene
	_check(sps != null, "swamp.tscn dapat dimuat")
	if sps == null:
		return
	var smap: Node2D = sps.instantiate() as Node2D
	root.add_child(smap)
	var pl: Player = PLAYER_SCENE.instantiate() as Player
	smap.add_child(pl)
	var col_swamp: Dictionary = PlayerWaterNav.get_biome_water_colors(pl, pl.global_position)
	var f_col: Color = col_swamp["foam"] as Color
	_check(f_col.g > f_col.b, "Warna buih Rawa Senja bernuansa lumut hangat (g > b)")
	root.remove_child(smap)
	smap.free()

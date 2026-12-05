extends SceneTree
## Regresi Codex untuk R12 (ambang koleksi fasad) dan R14 (redraw statis Akademi).

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	_test_r14_static_layer_not_redrawn_per_frame()
	_test_r12_tenth_collection_refreshes_via_real_flow()
	print_rich("[b]Codex R12/R14: %d lulus, %d gagal[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _assert(condition: bool, message: String) -> void:
	if condition:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]GAGAL: %s[/color]" % message)


func _test_r14_static_layer_not_redrawn_per_frame() -> void:
	var rig: AcademyAtmosphereRig = AcademyAtmosphereRig.new()
	root.add_child(rig)
	var static_before: int = rig.get_static_redraw_request_count()
	for _frame: int in 120:
		rig._process(1.0 / 60.0)
	_assert(static_before == 1, "R14: layer kabel statis hanya dijadwalkan sekali saat konfigurasi dibuat")
	_assert(rig.get_static_redraw_request_count() == static_before, "R14: 120 frame tidak menjadwalkan redraw layer statis")

	var player_a: Node2D = Node2D.new()
	player_a.global_position = Vector2(40.0, 50.0)
	player_a.add_to_group(&"player")
	root.add_child(player_a)
	_assert(rig._find_player_local_pos().is_equal_approx(Vector2(40.0, 50.0)), "R14: referensi pemain pertama ditemukan")
	root.remove_child(player_a)
	player_a.free()
	var player_b: Node2D = Node2D.new()
	player_b.global_position = Vector2(70.0, 80.0)
	player_b.add_to_group(&"player")
	root.add_child(player_b)
	_assert(rig._find_player_local_pos().is_equal_approx(Vector2(70.0, 80.0)), "R14: cache pemain pulih setelah instance lama dibebaskan")
	root.remove_child(player_b)
	player_b.free()
	root.remove_child(rig)
	rig.free()


func _test_r12_tenth_collection_refreshes_via_real_flow() -> void:
	var gs: GameStateStore = GameStateStore.ref
	_assert(gs != null and EventsBus.ref != null, "R12: autoload state dan event tersedia")
	if gs == null or EventsBus.ref == null:
		return
	gs.reset()
	for collection_flag: StringName in [
		&"boss_squeen", &"boss_slaver_captain", &"boss_golemk",
		&"boss_samurai", &"boss_witch", &"boss_kryos",
		&"curio_bottle_1", &"curio_bottle_2", &"curio_bottle_3",
	]:
		gs.set_flag(collection_flag, true)
	gs.gold = 200
	gs.add_item(&"ore", 3)
	gs.add_item(&"pelt", 3)
	_assert(gs.build_homestead_upgrade(&"gallery_wing"), "R12: Sayap Loteng dibangun melalui alur GameStateStore")

	var rig: HomesteadExteriorRig = HomesteadExteriorRig.new()
	root.add_child(rig)
	_assert(rig.get_node_or_null(^"ExtHeroBunting") == null, "R12: sembilan koleksi belum menampilkan umbul-umbul")
	var refresh_before: int = rig.get_refresh_count()
	gs.set_flag(&"flag_tes_tidak_terkait", true)
	_assert(rig.get_refresh_count() == refresh_before, "R12: sinyal progres tanpa perubahan ambang tidak membangun ulang fasad")

	var runestone: ReadableProp = ReadableProp.new()
	runestone.configure(&"test_runestone", "ui_runestone_lake_title", false, PackedStringArray(["rune_lake_1"]), "", "runestone_lake_read", 0)
	root.add_child(runestone)
	runestone._grant_first_discovery()
	_assert(rig.get_node_or_null(^"ExtHeroBunting") != null, "R12: koleksi ke-10 dari alur baca prasasti langsung menampilkan umbul-umbul tanpa homestead_changed manual")
	_assert(rig.get_refresh_count() == refresh_before + 1, "R12: fasad hanya dibangun ulang satu kali saat ambang 10 terlewati")

	root.remove_child(runestone)
	runestone.free()
	root.remove_child(rig)
	rig.free()
	gs.reset()

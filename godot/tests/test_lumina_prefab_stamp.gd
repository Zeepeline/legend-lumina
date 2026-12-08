extends SceneTree
## Pengujian otomatis LuminaPrefabCatalog, LuminaPrefabStampDock, & plugin lumina_prefab_stamp.

const PLUGIN_SCRIPT_PATH: String = "res://addons/lumina_prefab_stamp/plugin.gd"
const HOUSE_ARKA_PATH: String = "res://maps/buildings/layered_house_arka.tscn"
const HOUSE_ARKA_FLIP_PATH: String = "res://maps/buildings/layered_house_arka_flip.tscn"
const WELL_PATH: String = "res://maps/buildings/well.tscn"

var _passed: int = 0
var _failed: int = 0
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
		print_rich("[color=red]PREFAB_STAMP FAIL: %s[/color]" % msg)


func _run_all() -> void:
	await process_frame
	_test_catalog_scan_and_filters()
	_test_preview_layers_and_icons()
	_test_snap_naming_and_stamp()
	_test_dock_and_plugin_load()

	print_rich(
		"[color=cyan]TEST_LUMINA_PREFAB_STAMP: %d lolos, %d gagal[/color]" % [_passed, _failed]
	)
	_finished = true
	quit(1 if _failed > 0 else 0)


func _test_catalog_scan_and_filters() -> void:
	var entries: Array[Dictionary] = LuminaPrefabCatalog.scan_catalog()
	_assert(entries.size() >= 100, "katalog memindai >= 100 prefab (%d)" % entries.size())

	var arka_found: Dictionary = {}
	for e: Dictionary in entries:
		if str(e["path"]) == HOUSE_ARKA_PATH:
			arka_found = e
			break
	_assert(not arka_found.is_empty(), "layered_house_arka.tscn ada di katalog")
	_assert(
		str(arka_found.get("flip_path", "")) == HOUSE_ARKA_FLIP_PATH,
		"pasangan _flip terdeteksi otomatis"
	)

	var cats_expected: Array[String] = ["4-Layer", "Desa", "Kota", "Akademi", "Pasar", "Alam & Camp"]
	for cat: String in cats_expected:
		var filtered: Array[Dictionary] = LuminaPrefabCatalog.filter_entries(entries, cat, "")
		_assert(not filtered.is_empty(), "kategori '%s' memiliki >= 1 prefab (%d)" % [cat, filtered.size()])

	var searched: Array[Dictionary] = LuminaPrefabCatalog.filter_entries(entries, "Semua", "arka")
	_assert(searched.size() == 2, "pencarian 'arka' menemukan tepat 2 varian (normal & flip)")


func _test_preview_layers_and_icons() -> void:
	var layers: Array[Dictionary] = LuminaPrefabCatalog.extract_preview_layers(HOUSE_ARKA_PATH)
	_assert(layers.size() >= 4, "layered_house_arka mengekstrak >= 4 layer visual (%d)" % layers.size())
	if layers.size() >= 4:
		_assert(int(layers[0]["z_index"]) <= 0, "layer bawah (PorchFloor) diurutkan awal")
		_assert(int(layers[layers.size() - 1]["z_index"]) >= 5, "layer atap (Roof) diurutkan akhir")

	var well_layers: Array[Dictionary] = LuminaPrefabCatalog.extract_preview_layers(WELL_PATH)
	_assert(not well_layers.is_empty(), "well.tscn mengekstrak >= 1 layer sprite")

	var icon_arka: Texture2D = LuminaPrefabCatalog.get_thumbnail_icon(HOUSE_ARKA_PATH, 56)
	var icon_well: Texture2D = LuminaPrefabCatalog.get_thumbnail_icon(WELL_PATH, 56)
	_assert(icon_arka != null and icon_arka.get_size() == Vector2(56.0, 56.0), "thumbnail Arka 56x56")
	_assert(icon_well != null and icon_well.get_size() == Vector2(56.0, 56.0), "thumbnail Well 56x56")


func _test_snap_naming_and_stamp() -> void:
	_assert(
		LuminaPrefabCatalog.snap_position(Vector2(101.4, 203.7), 1) == Vector2(101.0, 204.0),
		"snap 1px membulatkan koordinat"
	)
	_assert(
		LuminaPrefabCatalog.snap_position(Vector2(101.4, 203.7), 8) == Vector2(104.0, 200.0),
		"snap 8px akurat"
	)
	_assert(
		LuminaPrefabCatalog.snap_position(Vector2(101.4, 203.7), 16) == Vector2(96.0, 208.0),
		"snap 16px akurat"
	)

	var vps: PackedScene = ResourceLoader.load("res://maps/village.tscn") as PackedScene
	_assert(vps != null, "village.tscn dimuat untuk uji stamp")
	if vps != null:
		var vroot: Node2D = vps.instantiate() as Node2D
		var ysorted: Node = vroot.get_node_or_null(^"YSorted")
		_assert(ysorted != null, "village memiliki YSorted")
		if ysorted != null:
			var inst1: Node2D = LuminaPrefabCatalog.instantiate_prefab(
				WELL_PATH, ysorted, Vector2(411.0, 619.0), 8
			)
			_assert(inst1 != null, "instantiate Well berhasil")
			if inst1 != null:
				ysorted.add_child(inst1)
				inst1.owner = vroot
				_assert(inst1.position == Vector2(408.0, 616.0), "posisi stamp snap 8px akurat")
				_assert(inst1.scene_file_path == WELL_PATH, "tautan PackedScene prefab tetap utuh")
				_assert(inst1.owner == vroot, "owner node stamp mengarah ke scene root")

				var inst2: Node2D = LuminaPrefabCatalog.instantiate_prefab(
					WELL_PATH, ysorted, Vector2(440.0, 616.0), 8
				)
				_assert(inst2 != null and inst2.name != inst1.name, "penamaan unik (_2) berfungsi")
				if inst2 != null:
					ysorted.add_child(inst2)
					inst2.owner = vroot
		vroot.free()


func _test_dock_and_plugin_load() -> void:
	var plugin_scr: Script = ResourceLoader.load(PLUGIN_SCRIPT_PATH) as Script
	_assert(plugin_scr != null and plugin_scr.can_instantiate(), "lumina_prefab_stamp/plugin.gd valid")

	var dock: LuminaPrefabStampDock = LuminaPrefabStampDock.new()
	_assert(dock != null, "LuminaPrefabStampDock dapat diinstansiasi")
	_assert(dock.get_total_count() >= 100, "dock memuat seluruh katalog bangunan")
	_assert(dock.select_by_path(HOUSE_ARKA_PATH), "memilih prefab via path berhasil")
	_assert(dock.swap_to_flip_variant(), "tukar ke varian _flip berhasil")
	_assert(
		str(dock.get_selected_entry().get("path", "")) == HOUSE_ARKA_FLIP_PATH,
		"prefab aktif berubah ke varian flip"
	)
	dock.hydrate_all_icons_now()
	dock.free()

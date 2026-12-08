extends SceneTree
## Memperbarui kpasar.tscn secara presisi:
## - Mengganti 12 Stall* & 2 PasarPavilion* menjadi prefab 4-layer (LayeredBuilding).
## - Memindahkan PedagangSayurPasar ke lorong walkable StallSW2 (506, 770).
## - Membersihkan properti filler lama & menata ulang 53 PasarCityProp + 2 set meja kafe
##   berbangku + 4 spanduk bebas pohon tanpa menyentuh PasarFounderStatue, PasarInnBldg,
##   tembok perimeter, maupun tanah/paving.

const MAP_PATH: String = "res://maps/kpasar.tscn"
const REMOVE_PREFIXES: Array[String] = [
	"Stall",
	"PasarPavilion",
	"PasarCityProp",
	"PasarCafe",
	"Seat_pasar_cafe_",
	"PasarInnTable",
	"PasarCrates",
	"Banner_",
]


func _init() -> void:
	var ps: PackedScene = ResourceLoader.load(MAP_PATH) as PackedScene
	assert(ps != null, "apply_kpasar_market_life: gagal memuat kpasar.tscn")
	var map_root: Node2D = ps.instantiate() as Node2D
	assert(map_root != null, "apply_kpasar_market_life: root KPasar tidak valid")
	var ysorted: Node2D = map_root.get_node_or_null(^"YSorted") as Node2D
	assert(ysorted != null, "apply_kpasar_market_life: YSorted tidak ditemukan")

	var buildings: Dictionary = {}
	for key: String in [
		"layered_stall_food",
		"layered_stall_weapon",
		"layered_stall_butcher",
		"layered_stall_scroll",
		"layered_stall_potion",
		"layered_market_pavilion",
	]:
		var b_ps: PackedScene = ResourceLoader.load("res://maps/buildings/%s.tscn" % key) as PackedScene
		assert(b_ps != null, "Prefab 4-layer tidak ditemukan: %s" % key)
		buildings[key] = b_ps

	var to_remove: Array[Node] = []
	for ch: Node in ysorted.get_children():
		var nm: String = String(ch.name)
		for pref: String in REMOVE_PREFIXES:
			if nm.begins_with(pref):
				to_remove.append(ch)
				break
	for old_node: Node in to_remove:
		ysorted.remove_child(old_node)
		old_node.free()

	var sayur_npc: Node2D = ysorted.get_node_or_null(^"PedagangSayurPasar") as Node2D
	assert(sayur_npc != null, "PedagangSayurPasar tidak ditemukan di kpasar.tscn")
	sayur_npc.position = Vector2(506.0, 770.0)

	for st: Array in CityMapsBuilder.KPASAR_STALL_SPECS:
		var inst: Node2D = (buildings[str(st[0])] as PackedScene).instantiate() as Node2D
		inst.name = str(st[1])
		inst.position = st[2] as Vector2
		ysorted.add_child(inst)
		inst.owner = map_root

	CityMapsBuilder.add_kpasar_pavilions_and_props(ysorted, map_root, buildings)

	for bp: Vector2 in CityMapsBuilder.KPASAR_BANNER_POSITIONS:
		MapBuilderHelper.add_prop(
			ysorted,
			map_root,
			"Banner_%d_%d" % [int(bp.x), int(bp.y)],
			"res://assets/art/props/gpt_city_banner_sm.png",
			bp,
			Vector2(10.0, 6.0)
		)

	var packed: PackedScene = PackedScene.new()
	var pack_err: int = packed.pack(map_root)
	assert(pack_err == OK, "Gagal pack kpasar.tscn: %d" % pack_err)
	var save_err: int = ResourceSaver.save(packed, MAP_PATH)
	assert(save_err == OK, "Gagal simpan kpasar.tscn: %d" % save_err)

	map_root.free()
	print_rich("[color=green]apply_kpasar_market_life: kpasar.tscn berhasil diperbarui.[/color]")
	quit(0)

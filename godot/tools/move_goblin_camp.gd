extends SceneTree
## Pindahkan seluruh Markas Goblin (16 bangunan/properti + BossGoblinChief)
## dari Hutan Lumina (forest.tscn) ke Hutan Dalam (deepwood.tscn).

const FOREST_PATH: String = "res://maps/forest.tscn"
const DEEPWOOD_PATH: String = "res://maps/deepwood.tscn"

const GOBLIN_NAMES: Array[String] = [
	"GoblinFortress", "GoblinCage", "GoblinGate",
	"GoblinTowerW", "GoblinTowerE", "GoblinForge",
	"GoblinHut1", "GoblinHut2", "GoblinShrine",
	"GoblinCauldron", "GoblinWagon", "GoblinTorch",
	"GoblinBanner", "GoblinTotem",
	"ForestPalisadeW", "ForestPalisadeB",
	"BossGoblinChief",
]


func _init() -> void:
	var f_ps: PackedScene = ResourceLoader.load(FOREST_PATH) as PackedScene
	var d_ps: PackedScene = ResourceLoader.load(DEEPWOOD_PATH) as PackedScene
	if f_ps == null or d_ps == null:
		push_error("Gagal memuat forest.tscn atau deepwood.tscn")
		quit(1)
		return

	var f_root: Node2D = f_ps.instantiate() as Node2D
	var d_root: Node2D = d_ps.instantiate() as Node2D
	var f_ys: Node = f_root.get_node_or_null("YSorted")
	var d_ys: Node = d_root.get_node_or_null("YSorted")
	if f_ys == null or d_ys == null:
		push_error("YSorted tidak ditemukan")
		f_root.free()
		d_root.free()
		quit(1)
		return

	# Cari posisi pusat lama (GoblinFortress di forest.tscn)
	var anchor_old: Vector2 = Vector2(900.0, 260.0)
	var fort_node: Node2D = f_ys.get_node_or_null("GoblinFortress") as Node2D
	if fort_node != null:
		anchor_old = fort_node.position

	# Tentukan posisi tujuan di Hutan Dalam (dekat DwGoblinFort atau area barat-tengah yang luas)
	var anchor_new: Vector2 = Vector2(720.0, 920.0)
	var dw_fort: Node2D = d_ys.get_node_or_null("DwGoblinFort") as Node2D
	if dw_fort != null:
		anchor_new = dw_fort.position + Vector2(260.0, 40.0)

	var offset: Vector2 = anchor_new - anchor_old
	var moved: int = 0
	var moved_positions: Array[Vector2] = []

	for nm: String in GOBLIN_NAMES:
		var node: Node = f_ys.get_node_or_null(nm)
		if node == null:
			continue
		# Hapus duplikat lama di deepwood jika sudah pernah dipindahkan
		var existing: Node = d_ys.get_node_or_null(nm)
		if existing != null:
			d_ys.remove_child(existing)
			existing.free()

		f_ys.remove_child(node)
		if node is Node2D:
			var n2: Node2D = node as Node2D
			n2.position += offset
			moved_positions.append(n2.position)
		d_ys.add_child(node)
		_set_owner_recursive(node, d_root)
		moved += 1

	# Bersihkan pohon/semak/batu di deepwood yang menumpuk tepat di bawah bangunan markas baru
	var cleared: int = 0
	var to_free: Array[Node] = []
	for ch: Node in d_ys.get_children():
		if not (ch is Node2D):
			continue
		var nm: String = ch.name
		if not (nm.begins_with("NatTree") or nm.begins_with("NatBush") or nm.begins_with("NatRock")):
			continue
		var p: Vector2 = (ch as Node2D).position
		for mp: Vector2 in moved_positions:
			if p.distance_to(mp) < 48.0:
				to_free.append(ch)
				break
	for n: Node in to_free:
		d_ys.remove_child(n)
		n.free()
		cleared += 1

	var out_f: PackedScene = PackedScene.new()
	out_f.pack(f_root)
	ResourceSaver.save(out_f, FOREST_PATH)
	f_root.free()

	var out_d: PackedScene = PackedScene.new()
	out_d.pack(d_root)
	ResourceSaver.save(out_d, DEEPWOOD_PATH)
	d_root.free()

	print_rich("[color=green]Selesai! %d node Markas Goblin dipindahkan dari forest.tscn -> deepwood.tscn (membersihkan %d pohon/semak tumpang tindih).[/color]" % [moved, cleared])
	quit(0)


func _set_owner_recursive(node: Node, new_owner: Node) -> void:
	node.owner = new_owner
	for ch: Node in node.get_children():
		_set_owner_recursive(ch, new_owner)

extends SceneTree
## Ganti kebun lama (kotak Polygon2D "GardenBed*") di village.tscn dengan petak ladang tile
## (MapBuilderHelper.add_village_farms) TANPA membangun ulang seluruh peta desa.
## Jalankan: Godot --headless --path . --script res://tools/apply_farm_plots.gd

const SCENE: String = "res://maps/village.tscn"


func _init() -> void:
	var packed: PackedScene = ResourceLoader.load(SCENE) as PackedScene
	if packed == null:
		push_error("Gagal memuat %s" % SCENE)
		quit(1)
		return
	var root: Node2D = packed.instantiate(PackedScene.GEN_EDIT_STATE_INSTANCE) as Node2D
	var ysorted: Node2D = root.get_node("YSorted") as Node2D
	var removed: int = 0
	for child: Node in ysorted.get_children():
		var n: String = String(child.name)
		# Kebun lama + tanaman dari jalankan skrip ini sebelumnya (agar bisa diulang dengan aman)
		if n.begins_with("GardenBed") or n.begins_with("FarmLastri_") or n.begins_with("FarmArka_") or n.begins_with("FarmEast_"):
			ysorted.remove_child(child)
			child.free()
			removed += 1
	for ln: String in ["GroundFarm", "GroundFarmEdge"]:
		var l: TileMapLayer = root.get_node_or_null(ln) as TileMapLayer
		if l != null:
			l.clear()
	MapBuilderHelper.add_village_farms(root, ysorted)
	var out: PackedScene = PackedScene.new()
	out.pack(root)
	var err: Error = ResourceSaver.save(out, SCENE)
	root.free()
	if err != OK:
		push_error("Gagal menyimpan %s: %d" % [SCENE, err])
		quit(1)
		return
	print_rich("[color=green]Kebun desa diganti petak ladang tile (%d node lama dihapus).[/color]" % removed)
	quit(0)

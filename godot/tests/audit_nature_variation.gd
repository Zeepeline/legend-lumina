extends SceneTree
## Audit headless rasio pohon muda tanpa membuka viewport game.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var deepwood_scene: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	if deepwood_scene == null:
		push_error("Hutan Dalam gagal dimuat.")
		quit(1)
		return
	var deepwood: Node = deepwood_scene.instantiate()
	var counts: Dictionary = {"trees": 0, "young": 0}
	_collect_counts(deepwood, counts)
	var tree_count: int = int(counts["trees"])
	var young_count: int = int(counts["young"])
	var young_ratio: float = float(young_count) / float(maxi(1, tree_count))
	deepwood.free()
	if young_ratio < 0.14 or young_ratio > 0.22:
		push_error("Rasio pohon muda Hutan Dalam di luar batas: %.1f%%" % (young_ratio * 100.0))
		quit(2)
		return
	print_rich("[color=green]Audit variasi alam lolos: %d/%d pohon muda (%.1f%%).[/color]" % [
		young_count, tree_count, young_ratio * 100.0,
	])
	quit(0)


func _collect_counts(node: Node, counts: Dictionary) -> void:
	if node is SproutTree:
		counts["trees"] = int(counts["trees"]) + 1
		if (node as SproutTree).young:
			counts["young"] = int(counts["young"]) + 1
	for child: Node in node.get_children():
		_collect_counts(child, counts)

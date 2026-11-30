extends SceneTree
## Audit headless pohon muda dan cahaya jamur tanpa membuka viewport game.


func _init() -> void:
	call_deferred("_run")


func _run() -> void:
	var deepwood_scene: PackedScene = ResourceLoader.load("res://maps/deepwood.tscn") as PackedScene
	if deepwood_scene == null:
		push_error("Hutan Dalam gagal dimuat.")
		quit(1)
		return
	var deepwood: Node = deepwood_scene.instantiate()
	var counts: Dictionary = {"trees": 0, "young": 0, "glow_mushrooms": 0}
	_collect_counts(deepwood, counts)
	var tree_count: int = int(counts["trees"])
	var young_count: int = int(counts["young"])
	var glow_count: int = int(counts["glow_mushrooms"])
	var young_ratio: float = float(young_count) / float(maxi(1, tree_count))
	deepwood.free()
	if young_ratio < 0.14 or young_ratio > 0.22:
		push_error("Rasio pohon muda Hutan Dalam di luar batas: %.1f%%" % (young_ratio * 100.0))
		quit(2)
		return
	if glow_count <= 0:
		push_error("Jamur bercahaya Hutan Dalam tidak ditemukan.")
		quit(3)
		return

	var probe: NatureProp = NatureProp.new()
	probe.prop_kind = "mushrooms_glow"
	probe.position = Vector2(31.0, 47.0)
	root.add_child(probe)
	await process_frame
	var glow: Sprite2D = probe.get_node_or_null("NightGlow") as Sprite2D
	if glow == null:
		push_error("Lapisan cahaya jamur tidak terbentuk.")
		quit(4)
		return
	probe._on_time_changed(22.0)
	probe._process(0.016)
	var night_alpha: float = glow.modulate.a
	probe._on_time_changed(12.0)
	probe._process(0.016)
	var day_alpha: float = glow.modulate.a
	probe.queue_free()
	if night_alpha <= 0.1 or day_alpha > 0.001:
		push_error("Transisi cahaya jamur gagal: malam=%.3f siang=%.3f" % [night_alpha, day_alpha])
		quit(5)
		return
	print_rich("[color=green]Audit variasi alam lolos: %d/%d pohon muda (%.1f%%), %d rumpun jamur bercahaya, siang=padam, malam=aktif.[/color]" % [
		young_count, tree_count, young_ratio * 100.0, glow_count,
	])
	quit(0)


func _collect_counts(node: Node, counts: Dictionary) -> void:
	if node is SproutTree:
		counts["trees"] = int(counts["trees"]) + 1
		if (node as SproutTree).young:
			counts["young"] = int(counts["young"]) + 1
	elif node is NatureProp and (node as NatureProp).prop_kind == "mushrooms_glow":
		counts["glow_mushrooms"] = int(counts["glow_mushrooms"]) + 1
	for child: Node in node.get_children():
		_collect_counts(child, counts)

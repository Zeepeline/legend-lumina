extends SceneTree
## Lengkapi tembok keliling Kota Lumina di seluruh tepi luar 5 distrik
## (kgate, kpasar, kbawah, kpermukiman, kakademi) tanpa putus-putus,
## hanya menyisakan bukaan gerbang selatan di kgate untuk jalan raya utama.

const CITY_IDS: Array[StringName] = [&"kgate", &"kpasar", &"kbawah", &"kpermukiman", &"kakademi"]
const TEX_H: String = "res://assets/art/buildings/sp_b_citywall_h.png"
const TEX_V: String = "res://assets/art/buildings/sp_b_citywall_v.png"
const TEX_T: String = "res://assets/art/buildings/sp_b_citywall_tower.png"


func _init() -> void:
	var th: Texture2D = ResourceLoader.load(TEX_H) as Texture2D
	var tv: Texture2D = ResourceLoader.load(TEX_V) as Texture2D
	var tt: Texture2D = ResourceLoader.load(TEX_T) as Texture2D
	if th == null or tv == null or tt == null:
		push_error("Gagal memuat tekstur tembok kota")
		quit(1)
		return

	var city_rects: Dictionary = {}
	for cid: StringName in CITY_IDS:
		var info: Dictionary = WorldLayout.REGIONS[cid] as Dictionary
		city_rects[cid] = info["rect"] as Rect2i

	var step_h: float = maxf(32.0, float(th.get_width()) - 4.0)
	var step_v: float = maxf(32.0, float(tv.get_height()) - 4.0)

	for cid: StringName in CITY_IDS:
		var info: Dictionary = WorldLayout.REGIONS[cid] as Dictionary
		var path: String = str(info["path"])
		var rect: Rect2i = city_rects[cid] as Rect2i
		var ps: PackedScene = ResourceLoader.load(path) as PackedScene
		if ps == null:
			continue
		var root: Node2D = ps.instantiate() as Node2D
		var ys: Node = root.get_node_or_null("YSorted")
		if ys == null:
			root.free()
			continue

		# Hapus OuterWall_* lama agar idempotent
		var old_walls: Array[Node] = []
		for ch: Node in ys.get_children():
			if ch.name.begins_with("OuterWall_"):
				old_walls.append(ch)
		for n: Node in old_walls:
			ys.remove_child(n)
			n.free()

		var w: float = float(rect.size.x)
		var h: float = float(rect.size.y)
		var added: int = 0

		# Tepi Utara (y = 24)
		var x: float = 24.0
		while x <= w - 24.0:
			var g_pt: Vector2 = Vector2(rect.position.x + x, rect.position.y - 16.0)
			if not _inside_any_city(g_pt, city_rects):
				_add_wall(ys, root, "OuterWall_N_%d" % added, th, Vector2(x, 24.0), Vector2(step_h, 16.0))
				added += 1
			x += step_h

		# Tepi Selatan (y = h - 24) — sisakan bukaan gerbang jalan raya di kgate (x = 1220..1380)
		x = 24.0
		while x <= w - 24.0:
			var g_pt: Vector2 = Vector2(rect.position.x + x, rect.position.y + h + 16.0)
			var is_gate_gap: bool = (cid == &"kgate" and x >= 1200.0 and x <= 1400.0)
			if not is_gate_gap and not _inside_any_city(g_pt, city_rects):
				_add_wall(ys, root, "OuterWall_S_%d" % added, th, Vector2(x, h - 24.0), Vector2(step_h, 16.0))
				added += 1
			x += step_h

		# Tepi Barat (x = 16)
		var y: float = 32.0
		while y <= h - 32.0:
			var g_pt: Vector2 = Vector2(rect.position.x - 16.0, rect.position.y + y)
			if not _inside_any_city(g_pt, city_rects):
				_add_wall(ys, root, "OuterWall_W_%d" % added, tv, Vector2(16.0, y), Vector2(16.0, step_v))
				added += 1
			y += step_v

		# Tepi Timur (x = w - 16)
		y = 32.0
		while y <= h - 32.0:
			var g_pt: Vector2 = Vector2(rect.position.x + w + 16.0, rect.position.y + y)
			if not _inside_any_city(g_pt, city_rects):
				_add_wall(ys, root, "OuterWall_E_%d" % added, tv, Vector2(w - 16.0, y), Vector2(16.0, step_v))
				added += 1
			y += step_v

		# Menara sudut di 4 sudut jika sudut itu merupakan tepi luar kota
		var corners: Array[Array] = [
			[Vector2(20.0, 28.0), Vector2(-16.0, -16.0)],
			[Vector2(w - 20.0, 28.0), Vector2(w + 16.0, -16.0)],
			[Vector2(20.0, h - 24.0), Vector2(-16.0, h + 16.0)],
			[Vector2(w - 20.0, h - 24.0), Vector2(w + 16.0, h + 16.0)],
		]
		for ci: int in corners.size():
			var lpos: Vector2 = corners[ci][0] as Vector2
			var probe: Vector2 = Vector2(rect.position) + (corners[ci][1] as Vector2)
			if not _inside_any_city(probe, city_rects):
				_add_wall(ys, root, "OuterWall_Tower_%d" % ci, tt, lpos, Vector2(28.0, 20.0))
				added += 1

		var out_ps: PackedScene = PackedScene.new()
		out_ps.pack(root)
		ResourceSaver.save(out_ps, path)
		root.free()
		print_rich("  [color=cyan]%s.tscn[/color] -> +%d segmen tembok keliling luar" % [String(cid), added])

	print_rich("[color=green]Selesai! Tembok keliling luar Kota Lumina kini menyambung utuh di 5 distrik.[/color]")
	quit(0)


func _inside_any_city(g_pt: Vector2, city_rects: Dictionary) -> bool:
	for cid: StringName in city_rects.keys():
		var r: Rect2i = city_rects[cid] as Rect2i
		if Rect2(Vector2(r.position), Vector2(r.size)).has_point(g_pt):
			return true
	return false


func _add_wall(parent: Node, owner_root: Node, nm: String, tex: Texture2D, pos: Vector2, col_size: Vector2) -> void:
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nm
	body.position = pos.round()
	body.collision_layer = 1
	body.collision_mask = 0

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite2D"
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset = Vector2(0.0, -tex.get_height() * 0.35)
	body.add_child(spr)

	var cs: CollisionShape2D = CollisionShape2D.new()
	cs.name = "CollisionShape2D"
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = col_size
	cs.shape = sh
	body.add_child(cs)

	parent.add_child(body)
	body.owner = owner_root
	spr.owner = owner_root
	cs.owner = owner_root

extends SceneTree
## Audit presisi seluruh pintu masuk interior (Door* / ToTemple / ToCave) dan titik kembalian (From*):
## Memeriksa kecocokan pasangan portal bolak-balik, jangkauan pemain terhadap kolisi gedung,
## jarak aman spawn kembalian agar tidak memicu loop pintu, serta posisi terhadap sprite bangunan.
## Jalankan: /Applications/Godot.app/Contents/MacOS/Godot --headless --path godot --script res://tools/audit_doors.gd

const OUTDOOR_MAPS: Array[String] = [
	"res://maps/village.tscn",
	"res://maps/lake.tscn",
	"res://maps/meadow.tscn",
	"res://maps/kgate.tscn",
	"res://maps/kpasar.tscn",
	"res://maps/kpermukiman.tscn",
	"res://maps/kakademi.tscn",
	"res://maps/kbawah.tscn",
	"res://maps/interiors/home.tscn",
]


func _init() -> void:
	var total_doors: int = 0
	var total_issues: int = 0
	for mpath: String in OUTDOOR_MAPS:
		var ps: PackedScene = ResourceLoader.load(mpath) as PackedScene
		if ps == null:
			continue
		var root_node: Node2D = ps.instantiate() as Node2D
		if root_node == null:
			continue
		var portals: Array[Portal] = []
		var spawns: Dictionary = {}
		var solid_rects: Array[Dictionary] = []
		var sprites: Array[Dictionary] = []
		_collect(root_node, Vector2.ZERO, portals, spawns, solid_rects, sprites)

		for p: Portal in portals:
			var tmap: String = p.target_map
			if not (tmap.contains("/interiors/") or tmap.ends_with("/cave.tscn")):
				continue
			total_doors += 1
			var p_pos: Vector2 = _rel_pos(p, root_node)
			var p_rect: Rect2 = _area_rect(p, p_pos)
			var issues: PackedStringArray = PackedStringArray()

			# 1. Validasi target interior & portal baliknya
			var ret_spawn_id: StringName = &""
			var tps: PackedScene = ResourceLoader.load(tmap) as PackedScene
			if tps == null:
				issues.append("target_map tidak ditemukan: %s" % tmap)
			else:
				var ti: Node2D = tps.instantiate() as Node2D
				var t_portals: Array[Portal] = []
				var t_spawns: Dictionary = {}
				var unused_s: Array[Dictionary] = []
				var unused_sp: Array[Dictionary] = []
				_collect(ti, Vector2.ZERO, t_portals, t_spawns, unused_s, unused_sp)
				if not t_spawns.has(p.target_spawn_id):
					issues.append("target interior tidak punya spawn '%s'" % String(p.target_spawn_id))
				for tp: Portal in t_portals:
					if tp.target_map == mpath:
						ret_spawn_id = tp.target_spawn_id
						break
				if String(ret_spawn_id).is_empty():
					issues.append("interior tidak punya portal kembali ke %s" % mpath.get_file())
				ti.free()

			# 2. Cek titik spawn kembalian From*
			var ret_pos: Vector2 = Vector2(-9999.0, -9999.0)
			if not String(ret_spawn_id).is_empty():
				if not spawns.has(ret_spawn_id):
					issues.append("peta luar tidak punya SpawnPoint '%s'" % String(ret_spawn_id))
				else:
					ret_pos = spawns[ret_spawn_id] as Vector2
					# Cek spawn kembalian tidak menabrak kolisi StaticBody2D (kaki pemain 12x6 di (0,-3))
					var foot_ret: Rect2 = Rect2(ret_pos.x - 6.0, ret_pos.y - 6.0, 12.0, 6.0)
					for sr: Dictionary in solid_rects:
						if (sr["rect"] as Rect2).intersects(foot_ret):
							issues.append("spawn '%s' %s terjebak di kolisi %s" % [String(ret_spawn_id), str(ret_pos), str(sr["name"])])
					# Cek spawn kembalian tidak langsung tumpang-tindih dengan Portal (mencegah loop)
					if p_rect.intersects(foot_ret):
						issues.append("spawn '%s' %s tumpang-tindih portal %s (loop pintu!)" % [String(ret_spawn_id), str(ret_pos), str(p_rect)])
					# Cek keselarasan horizontal & jarak vertikal wajar di depan pintu
					var dx: float = absf(ret_pos.x - p_pos.x)
					var dy: float = ret_pos.y - p_pos.y
					if dx > 12.0:
						issues.append("spawn '%s' meleset horizontal dx=%.1f (pintu=%.1f, spawn=%.1f)" % [String(ret_spawn_id), dx, p_pos.x, ret_pos.x])
					if dy < 8.0 or dy > 52.0:
						issues.append("spawn '%s' jarak vertikal tak wajar dy=%.1f (pintu.y=%.1f, spawn.y=%.1f)" % [String(ret_spawn_id), dy, p_pos.y, ret_pos.y])

			# 3. Cek keterjangkauan pintu: apakah ada sedikitnya 1 posisi kaki valid tepat di bawah/sisi portal yang menyentuh portal tanpa tertabrak kolisi
			var reachable: bool = false
			for ty: int in range(int(p_rect.position.y), int(p_rect.end.y) + 12, 2):
				var foot_try: Rect2 = Rect2(p_pos.x - 6.0, float(ty) - 6.0, 12.0, 6.0)
				if not p_rect.intersects(foot_try):
					continue
				var blocked: bool = false
				for sr: Dictionary in solid_rects:
					if (sr["rect"] as Rect2).intersects(foot_try):
						blocked = true
						break
				if not blocked:
					reachable = true
					break
			if not reachable:
				issues.append("portal %s %s TERHALANG kolisi (tidak terjangkau pemain!)" % [p.name, str(p_rect)])

			# 4. Cari sprite bangunan terdekat untuk catatan audit visual
			var best_b: String = "-"
			var best_d: float = 160.0
			for sp_info: Dictionary in sprites:
				var srect: Rect2 = sp_info["rect"] as Rect2
				if srect.size.x < 40.0 or srect.size.y < 36.0:
					continue
				var bot_mid: Vector2 = Vector2(srect.position.x + srect.size.x * 0.5, srect.end.y)
				var d: float = bot_mid.distance_to(p_pos)
				if d < best_d:
					best_d = d
					best_b = "%s(cx=%.0f,bot=%.0f,dx=%.0f,dy=%.0f)" % [
						str(sp_info["name"]),
						bot_mid.x,
						bot_mid.y,
						p_pos.x - bot_mid.x,
						p_pos.y - bot_mid.y,
					]

			var status: String = "[color=green]OK[/color]" if issues.is_empty() else "[color=red]ISSUE[/color]"
			print_rich("%s %s :: %s pos=%s rect=%s -> %s | ret=%s(%s) | bld=%s" % [
				status,
				mpath.get_file(),
				p.name,
				str(p_pos),
				str(p_rect),
				tmap.get_file(),
				String(ret_spawn_id),
				str(ret_pos),
				best_b,
			])
			for iss: String in issues:
				print_rich("    [color=red]- %s[/color]" % iss)
				total_issues += 1

		root_node.free()

	print_rich("\n[b]AUDIT PINTU SELESAI: %d pintu diperiksa, %d temuan.[/b]" % [total_doors, total_issues])
	quit(0 if total_issues == 0 else 1)


func _rel_pos(n: Node2D, ancestor: Node2D) -> Vector2:
	var acc: Vector2 = Vector2.ZERO
	var cur: Node = n
	while cur != null and cur != ancestor:
		if cur is Node2D:
			acc += (cur as Node2D).position
		cur = cur.get_parent()
	return acc


func _area_rect(a: Area2D, center: Vector2) -> Rect2:
	for ch: Node in a.get_children():
		if ch is CollisionShape2D:
			var cs: CollisionShape2D = ch as CollisionShape2D
			if cs.shape is RectangleShape2D:
				var sz: Vector2 = (cs.shape as RectangleShape2D).size
				return Rect2(center + cs.position - sz * 0.5, sz)
			elif cs.shape is CircleShape2D:
				var r: float = (cs.shape as CircleShape2D).radius
				return Rect2(center + cs.position - Vector2(r, r), Vector2(r * 2.0, r * 2.0))
	return Rect2(center - Vector2(12.0, 6.0), Vector2(24.0, 12.0))


func _collect(n: Node, parent_pos: Vector2, portals: Array[Portal], spawns: Dictionary, solids: Array[Dictionary], sprites: Array[Dictionary]) -> void:
	var pos: Vector2 = parent_pos + ((n as Node2D).position if n is Node2D else Vector2.ZERO)
	if n is Portal:
		portals.append(n as Portal)
	elif n is SpawnPoint:
		var sp: SpawnPoint = n as SpawnPoint
		spawns[sp.spawn_id] = pos
	elif n is StaticBody2D:
		var sb: StaticBody2D = n as StaticBody2D
		if (sb.collision_layer & 1) != 0:
			for ch: Node in sb.get_children():
				if ch is CollisionShape2D:
					var cs: CollisionShape2D = ch as CollisionShape2D
					if cs.disabled or cs.shape == null:
						continue
					var cpos: Vector2 = pos + cs.position
					if cs.shape is RectangleShape2D:
						var sz: Vector2 = (cs.shape as RectangleShape2D).size
						solids.append({"name": sb.name + "/" + cs.name, "rect": Rect2(cpos - sz * 0.5, sz)})
					elif cs.shape is CircleShape2D:
						var r: float = (cs.shape as CircleShape2D).radius
						solids.append({"name": sb.name + "/" + cs.name, "rect": Rect2(cpos - Vector2(r, r), Vector2(r * 2.0, r * 2.0))})
	elif n is Sprite2D:
		var spr: Sprite2D = n as Sprite2D
		if spr.texture != null:
			var sz: Vector2 = spr.texture.get_size() * spr.scale
			var tl: Vector2 = pos + spr.offset - (sz * 0.5 if spr.centered else Vector2.ZERO)
			sprites.append({"name": spr.name, "rect": Rect2(tl, sz)})
	for ch2: Node in n.get_children():
		_collect(ch2, pos, portals, spawns, solids, sprites)

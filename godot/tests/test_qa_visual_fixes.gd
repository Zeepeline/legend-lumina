extends SceneTree
## Regresi temuan QA visual (2026-12-12).

var _pass: int = 0
var _fail: int = 0


func _assert(ok: bool, msg: String) -> void:
	if ok:
		_pass += 1
	else:
		_fail += 1
		printerr("QA_VIS FAIL: ", msg)


func _eff_z(c: CanvasItem) -> int:
	var z: int = 0
	var n: Node = c
	while n is CanvasItem:
		z += (n as CanvasItem).z_index
		if not (n as CanvasItem).z_as_relative:
			break
		n = n.get_parent()
	return z


func _init() -> void:
	await _test_roof_above_npcs()
	_test_boats_on_water()
	await _test_kpasar_wall_corners_clear()
	print("=== test_qa_visual_fixes: %d lulus, %d gagal ===" % [_pass, _fail])
	quit(1 if _fail > 0 else 0)


## Bug: NPC di belakang Student Center akademi tampak berdiri di atas atap kafe.
func _test_roof_above_npcs() -> void:
	var m: Node = (load("res://maps/kakademi.tscn") as PackedScene).instantiate()
	root.add_child(m)
	for i: int in 3:
		await process_frame
	var roof: CanvasItem = m.get_node_or_null(^"YSorted/StudentCenter/Roof") as CanvasItem
	_assert(roof != null, "Roof Student Center ada")
	if roof == null:
		m.queue_free()
		return
	var roof_z: int = _eff_z(roof)
	var max_part: int = -999
	var npcs: int = 0
	for n: Node in m.find_children("*", "NpcActor", true, false):
		npcs += 1
		for c: Node in n.find_children("*", "CanvasItem", true, false):
			if c.name in ["ChatBubble", "Emote"] or str(c.name).contains("Badge"):
				continue
			if (c as CanvasItem).z_index >= 20:
				continue
			max_part = maxi(max_part, _eff_z(c as CanvasItem))
	_assert(npcs > 0, "kakademi punya NPC (%d)" % npcs)
	_assert(roof_z > max_part, "z atap (%d) > z bagian tubuh NPC tertinggi (%d)" % [roof_z, max_part])
	m.queue_free()
	await process_frame


func _is_water(g: TileMapLayer, c: Vector2i) -> bool:
	var td: TileData = g.get_cell_tile_data(c)
	return td != null and td.terrain_set == 0 and td.terrain == 3


## Bug: perahu micro-POI berdiri di rumput (Sungai Senja) & di jalan tanah (Danau Cermin).
func _test_boats_on_water() -> void:
	var boats: int = 0
	for rid: StringName in WorldMicroPoiSpawner.REGION_POIS.keys():
		for item: Dictionary in WorldMicroPoiSpawner.REGION_POIS[rid]:
			if str(item.get("prop", "")) != "boat":
				continue
			boats += 1
			var m: Node = (load("res://maps/%s.tscn" % rid) as PackedScene).instantiate()
			var g: TileMapLayer = m.get_node("GroundTerrain") as TileMapLayer
			var pos: Vector2 = item["pos"] as Vector2
			var hull: Vector2 = pos + Vector2(0.0, -8.0)
			var wet: int = 0
			for dx: float in [-20.0, -8.0, 8.0, 20.0]:
				if _is_water(g, g.local_to_map(hull + Vector2(dx, 0.0))):
					wet += 1
			_assert(wet == 4, "%s: lambung perahu di atas air (%d/4)" % [item["id"], wet])
			var shore: bool = not _is_water(g, g.local_to_map(pos + Vector2(0.0, 6.0)))
			_assert(shore, "%s: perahu bersandar di tepian (darat <=6 px di bawah)" % item["id"])
			m.free()
	_assert(boats >= 2, "ada >=2 perahu micro-POI (%d)" % boats)


static func _sprite_rects(n: Node) -> Array[Rect2]:
	var out: Array[Rect2] = []
	for c: Node in n.find_children("*", "Sprite2D", true, false):
		var sp: Sprite2D = c as Sprite2D
		if sp.texture != null and sp.visible:
			out.append(sp.get_global_transform() * sp.get_rect())
	return out


## Bug: menara & jalan tembok sudut SW/SE kpasar menembus deret ruko.
func _test_kpasar_wall_corners_clear() -> void:
	var m: Node = (load("res://maps/kpasar.tscn") as PackedScene).instantiate()
	root.add_child(m)
	for i: int in 3:
		await process_frame
	var ys: Node = m.get_node("YSorted")
	var walls: Array[Rect2] = []
	var houses: Dictionary = {}
	for ch: Node in ys.get_children():
		var nm: String = str(ch.name)
		if nm.begins_with("PasarCornerS") and nm.contains("V_") or nm in ["PasarTowerSW", "PasarTowerSE"]:
			walls.append_array(_sprite_rects(ch))
		elif nm.begins_with("PasarSW") or nm.begins_with("PasarSE"):
			houses[nm] = _sprite_rects(ch)
	_assert(walls.size() >= 4, "sprite tembok sudut SW/SE ditemukan (%d)" % walls.size())
	for nm: String in houses:
		var hit: bool = false
		for hr: Rect2 in houses[nm]:
			for wr: Rect2 in walls:
				var inter: Rect2 = hr.intersection(wr)
				if inter.size.x > 4.0 and inter.size.y > 4.0:
					hit = true
		_assert(not hit, "%s tidak menimpa tembok/menara sudut" % nm)
	m.queue_free()
	await process_frame

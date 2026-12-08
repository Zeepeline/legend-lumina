@tool
class_name LuminaPrefabCatalog
extends RefCounted
## Katalog, ekstraktor preview multi-layer, & utilitas penempatan prefab bangunan Legenda Lumina.

const BUILDINGS_DIR: String = "res://maps/buildings"
const CATEGORIES: Array[String] = [
	"Semua",
	"4-Layer",
	"Desa",
	"Kota",
	"Akademi",
	"Pasar",
	"Alam & Camp",
]

static var _preview_cache: Dictionary = {}
static var _icon_cache: Dictionary = {}


static func scan_catalog(dir_path: String = BUILDINGS_DIR) -> Array[Dictionary]:
	var entries: Array[Dictionary] = []
	var by_id: Dictionary = {}
	var dir: DirAccess = DirAccess.open(dir_path)
	if dir == null:
		return entries

	var files: PackedStringArray = dir.get_files()
	var tscn_files: Array[String] = []
	for fname: String in files:
		if fname.ends_with(".tscn"):
			tscn_files.append(fname)
	tscn_files.sort()

	for fname: String in tscn_files:
		var id: String = fname.get_basename()
		var full_path: String = dir_path.path_join(fname)
		var entry: Dictionary = {
			"id": id,
			"name": id,
			"display_name": _to_display_name(id),
			"path": full_path,
			"categories": classify_categories(id),
			"is_layered": id.begins_with("layered_"),
			"flip_path": "",
		}
		entries.append(entry)
		by_id[id] = entry

	for entry: Dictionary in entries:
		var eid: String = str(entry["id"])
		if eid.ends_with("_flip"):
			var base_id: String = eid.substr(0, eid.length() - 5)
			if by_id.has(base_id):
				entry["flip_path"] = str((by_id[base_id] as Dictionary)["path"])
		else:
			var flip_id: String = eid + "_flip"
			if by_id.has(flip_id):
				entry["flip_path"] = str((by_id[flip_id] as Dictionary)["path"])

	return entries


static func classify_categories(id: String) -> Array[String]:
	var cats: Array[String] = []
	if id.begins_with("layered_"):
		cats.append("4-Layer")
	if id.contains("acad") or id == "star_pond":
		cats.append("Akademi")
	if id.contains("stall") or id.contains("market") or id == "blades":
		cats.append("Pasar")
	if (
		id.contains("bandit")
		or id.contains("camp_tent")
		or id.contains("swamp")
		or id.contains("lake_temple")
		or id.contains("cave_entrance")
	):
		cats.append("Alam & Camp")
	if (
		id.begins_with("house_")
		or id.begins_with("layered_house_")
		or id.begins_with("layered_village_")
		or id.begins_with("blacksmith")
		or id in ["windmill", "well", "covered_well", "garden_shed", "yard_pergola", "tavern", "modular_house"]
	):
		cats.append("Desa")
	if (
		id.begins_with("city")
		or id.begins_with("layered_city_")
		or id.begins_with("layered_balai_")
		or id.begins_with("layered_cathedral")
		or id.begins_with("layered_noble_")
		or id.begins_with("layered_mausoleum")
		or id.begins_with("layered_kbw_")
		or id.begins_with("layered_caravan_")
		or id.begins_with("gar_")
		or id.begins_with("barak_")
		or id.begins_with("industrial_row")
		or id.begins_with("wide_townhouse")
		or id.begins_with("corner_l_house")
		or id in [
			"balai_dewan", "cathedral", "noble_manor", "mausoleum",
			"arena_hall", "gatehouse", "prison_block", "fountain", "mine_entrance",
		]
	):
		cats.append("Kota")
	if cats.is_empty():
		cats.append("Kota")
	return cats


static func filter_entries(
	entries: Array[Dictionary],
	category: String,
	query: String
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var q: String = query.strip_edges().to_lower()
	for entry: Dictionary in entries:
		if not category.is_empty() and category != "Semua":
			var cats: Array = entry.get("categories", []) as Array
			if not cats.has(category):
				continue
		if not q.is_empty():
			var hay: String = "%s %s" % [
				str(entry.get("id", "")).to_lower(),
				str(entry.get("display_name", "")).to_lower(),
			]
			if not hay.contains(q):
				continue
		out.append(entry)
	return out


static func extract_preview_layers(scene_path: String) -> Array[Dictionary]:
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return []
	var mtime: int = int(FileAccess.get_modified_time(scene_path))
	var key: String = "%s::%d" % [scene_path, mtime]
	if _preview_cache.has(key):
		return _preview_cache[key] as Array[Dictionary]

	var ps: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if ps == null:
		return []
	var inst: Node = ps.instantiate()
	if inst == null:
		return []

	var layers: Array[Dictionary] = []
	_collect_sprite_layers(inst, Transform2D.IDENTITY, true, layers)
	inst.free()

	layers.sort_custom(
		func(a: Dictionary, b: Dictionary) -> bool:
			var za: int = int(a["z_index"])
			var zb: int = int(b["z_index"])
			if za != zb:
				return za < zb
			return float(a["sort_y"]) < float(b["sort_y"])
	)
	_preview_cache[key] = layers
	return layers


static func get_thumbnail_icon(scene_path: String, size_px: int = 56) -> Texture2D:
	if scene_path.is_empty():
		return null
	var mtime: int = int(FileAccess.get_modified_time(scene_path))
	var key: String = "%s::%d::%d" % [scene_path, mtime, size_px]
	if _icon_cache.has(key):
		return _icon_cache[key] as Texture2D

	var layers: Array[Dictionary] = extract_preview_layers(scene_path)
	if layers.is_empty():
		return null

	var bounds: Rect2 = Rect2()
	var has_bounds: bool = false
	for layer: Dictionary in layers:
		var r: Rect2 = layer["local_rect"] as Rect2
		bounds = r if not has_bounds else bounds.merge(r)
		has_bounds = true

	if not has_bounds or bounds.size.x <= 0.0 or bounds.size.y <= 0.0:
		return null

	var canvas_w: int = maxi(1, int(ceilf(bounds.size.x)))
	var canvas_h: int = maxi(1, int(ceilf(bounds.size.y)))
	var comp: Image = Image.create(canvas_w, canvas_h, false, Image.FORMAT_RGBA8)
	comp.fill(Color(0.0, 0.0, 0.0, 0.0))

	for layer: Dictionary in layers:
		var tex: Texture2D = layer["texture"] as Texture2D
		if tex == null:
			continue
		var src_img: Image = tex.get_image()
		if src_img == null or src_img.is_empty():
			continue
		if src_img.get_format() != Image.FORMAT_RGBA8:
			src_img = src_img.duplicate()
			src_img.convert(Image.FORMAT_RGBA8)
		var src_rect: Rect2i = Rect2i(layer["src_rect"] as Rect2)
		var lrect: Rect2 = layer["local_rect"] as Rect2
		var dst: Vector2i = Vector2i(
			int(roundf(lrect.position.x - bounds.position.x)),
			int(roundf(lrect.position.y - bounds.position.y))
		)
		var crop: Image = src_img.get_region(src_rect)
		if bool(layer["flip_h"]):
			crop.flip_x()
		var target_w: int = maxi(1, int(roundf(lrect.size.x)))
		var target_h: int = maxi(1, int(roundf(lrect.size.y)))
		if target_w != crop.get_width() or target_h != crop.get_height():
			crop.resize(target_w, target_h, Image.INTERPOLATE_NEAREST)
		comp.blend_rect(crop, Rect2i(Vector2i.ZERO, crop.get_size()), dst)

	var max_dim: int = maxi(comp.get_width(), comp.get_height())
	var target_inner: float = float(size_px - 6)
	var scale_f: float = minf(1.0, target_inner / float(maxi(1, max_dim)))
	if scale_f < 1.0:
		var nw: int = maxi(1, int(roundf(float(comp.get_width()) * scale_f)))
		var nh: int = maxi(1, int(roundf(float(comp.get_height()) * scale_f)))
		comp.resize(nw, nh, Image.INTERPOLATE_NEAREST)

	var final_img: Image = Image.create(size_px, size_px, false, Image.FORMAT_RGBA8)
	final_img.fill(Color(0.14, 0.16, 0.20, 0.65))
	var off_x: int = (size_px - comp.get_width()) / 2
	var off_y: int = (size_px - comp.get_height()) / 2
	final_img.blend_rect(comp, Rect2i(Vector2i.ZERO, comp.get_size()), Vector2i(off_x, off_y))

	var tex_out: ImageTexture = ImageTexture.create_from_image(final_img)
	_icon_cache[key] = tex_out
	return tex_out


static func snap_position(pos: Vector2, snap_px: int) -> Vector2:
	if snap_px <= 1:
		return pos.round()
	var s: float = float(snap_px)
	return Vector2(roundf(pos.x / s) * s, roundf(pos.y / s) * s)


static func make_unique_name(parent: Node, base_name: String) -> String:
	var clean_base: String = base_name.strip_edges()
	if clean_base.is_empty():
		clean_base = "Prefab"
	if parent == null or parent.get_node_or_null(NodePath(clean_base)) == null:
		return clean_base
	var idx: int = 2
	while idx < 10000:
		var cand: String = "%s_%d" % [clean_base, idx]
		if parent.get_node_or_null(NodePath(cand)) == null:
			return cand
		idx += 1
	return "%s_%d" % [clean_base, Time.get_ticks_usec()]


static func instantiate_prefab(
	scene_path: String,
	parent: Node,
	pos: Vector2,
	snap_px: int
) -> Node2D:
	if scene_path.is_empty() or not ResourceLoader.exists(scene_path):
		return null
	var ps: PackedScene = ResourceLoader.load(scene_path) as PackedScene
	if ps == null:
		return null
	var inst: Node2D = ps.instantiate() as Node2D
	if inst == null:
		return null
	inst.name = make_unique_name(parent, String(inst.name))
	inst.position = snap_position(pos, snap_px)
	return inst


static func _collect_sprite_layers(
	node: Node,
	parent_xform: Transform2D,
	parent_vis: bool,
	layers: Array[Dictionary]
) -> void:
	var cur_xform: Transform2D = parent_xform
	var cur_vis: bool = parent_vis
	if node is CanvasItem:
		cur_vis = parent_vis and (node as CanvasItem).visible
	if not cur_vis:
		return
	if node is Node2D:
		cur_xform = parent_xform * (node as Node2D).transform

	if node is Sprite2D:
		var spr: Sprite2D = node as Sprite2D
		if spr.texture != null:
			var tex: Texture2D = spr.texture
			var src_rect: Rect2 = _sprite_src_rect(spr, tex)
			var sc: Vector2 = cur_xform.get_scale()
			var local_tl: Vector2 = spr.offset
			if spr.centered:
				local_tl -= src_rect.size * 0.5
			var dst_pos: Vector2 = cur_xform.origin + local_tl * sc.abs()
			var dst_size: Vector2 = src_rect.size * sc.abs()
			layers.append({
				"texture": tex,
				"src_rect": src_rect,
				"local_rect": Rect2(dst_pos, dst_size),
				"z_index": spr.z_index,
				"sort_y": cur_xform.origin.y,
				"flip_h": spr.flip_h or sc.x < 0.0,
				"modulate": spr.modulate,
			})

	for ch: Node in node.get_children():
		_collect_sprite_layers(ch, cur_xform, cur_vis, layers)


static func _sprite_src_rect(spr: Sprite2D, tex: Texture2D) -> Rect2:
	if spr.region_enabled and spr.region_rect.size.x > 0.0 and spr.region_rect.size.y > 0.0:
		return spr.region_rect
	var tsz: Vector2 = tex.get_size()
	if spr.hframes > 1 or spr.vframes > 1:
		var hf: int = maxi(1, spr.hframes)
		var vf: int = maxi(1, spr.vframes)
		var fw: float = tsz.x / float(hf)
		var fh: float = tsz.y / float(vf)
		var col: int = spr.frame % hf
		var row: int = spr.frame / hf
		return Rect2(float(col) * fw, float(row) * fh, fw, fh)
	return Rect2(Vector2.ZERO, tsz)


static func _to_display_name(id: String) -> String:
	var parts: PackedStringArray = id.split("_", false)
	var out: PackedStringArray = PackedStringArray()
	for p: String in parts:
		if p.is_empty():
			continue
		out.append(p.left(1).to_upper() + p.substr(1))
	return " ".join(out)

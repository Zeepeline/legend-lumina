extends RefCounted
## Diorama UI dari peta dan rig aktif; tidak menjalankan AI/interaksi dunia.
const MAP_PATH: String = "res://maps/river.tscn"
const RIG: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const PATCH: Rect2 = Rect2(24, 536, 224, 128)
const BACKGROUND: Rect2 = Rect2(0, 488, 480, 270)
const HERO_POINT: Vector2 = Vector2(142, 624)

class TutorialDioramaRoot extends Node2D:
	func _exit_tree() -> void:
		var hero: Node = get_node_or_null(^"CurrentHero")
		if hero != null:
			hero.set_process(false)
			hero.set_physics_process(false)


static func create(area: Rect2 = PATCH) -> Node2D:
	var result: TutorialDioramaRoot = TutorialDioramaRoot.new()
	result.name = "CurrentTutorialScene"
	result.process_mode = Node.PROCESS_MODE_DISABLED
	result.y_sort_enabled = true
	var map_scene: PackedScene = ResourceLoader.load(MAP_PATH) as PackedScene
	if map_scene != null:
		var source: Node2D = map_scene.instantiate() as Node2D
		if source != null:
			var clip_area: Rect2 = area.grow(96.0)
			for child: Node in source.get_children():
				if child is TileMapLayer and (child as TileMapLayer).visible:
					var layer: TileMapLayer = child.duplicate(0) as TileMapLayer
					if layer == null:
						continue
					layer.set_script(null)
					for sub: Node in layer.get_children():
						layer.remove_child(sub)
						sub.free()
					layer.collision_enabled = false
					layer.navigation_enabled = false
					layer.z_index = maxi(0, layer.z_index + 8)
					for cell: Vector2i in layer.get_used_cells():
						if not clip_area.has_point(layer.map_to_local(cell) + layer.position):
							layer.erase_cell(cell)
					if layer.get_used_cells().is_empty():
						layer.free()
					else:
						result.add_child(layer)
			_copy_props(source, result, Transform2D.IDENTITY, clip_area)
			source.free()
	var shadow: Polygon2D = Polygon2D.new()
	shadow.name = "HeroShadow"
	shadow.position = HERO_POINT
	shadow.polygon = PackedVector2Array([Vector2(-8, 0), Vector2(-5, -2), Vector2(5, -2), Vector2(8, 0), Vector2(5, 2), Vector2(-5, 2)])
	shadow.color = Color(0.08, 0.12, 0.10, 0.35)
	shadow.z_index = 3
	result.add_child(shadow)
	var hero: PixelKitRig = RIG.instantiate() as PixelKitRig
	hero.name = "CurrentHero"
	hero.process_mode = Node.PROCESS_MODE_DISABLED
	hero.set_process(false)
	hero.set_physics_process(false)
	hero.skin = GameStateStore.ref.get_player_rig_skin() if GameStateStore.ref != null else "hero_arka_v7"
	hero.use_v2_visual = true
	hero.position = HERO_POINT + Vector2(0, -28)
	hero.z_index = 4
	hero.ready.connect(_hide_extra_shadow_ref.bind(weakref(hero)), CONNECT_ONE_SHOT)
	if GameStateStore.ref != null:
		hero.set_appearance(GameStateStore.ref.visible_appearance())
	result.add_child(hero)
	return result


static func _hide_extra_shadow_ref(hero_ref: WeakRef) -> void:
	if hero_ref == null:
		return
	var hero: PixelKitRig = hero_ref.get_ref() as PixelKitRig
	if hero != null and is_instance_valid(hero):
		_hide_extra_shadow(hero)


static func _hide_extra_shadow(hero: PixelKitRig) -> void:
	if not is_instance_valid(hero):
		return
	var visual: Node2D = hero.get_v2_visual()
	if visual != null:
		var shadow: CanvasItem = visual.get_node_or_null(^"FootShadow") as CanvasItem
		if shadow != null:
			shadow.visible = false

static func _copy_props(node: Node, target: Node2D, parent_transform: Transform2D, area: Rect2) -> void:
	if node is CanvasItem and not (node as CanvasItem).visible:
		return
	if node is CharacterBody2D or node is TileMapLayer:
		return
	var script: Script = node.get_script() as Script
	if script != null and ("/npc/" in script.resource_path or "/enemies/" in script.resource_path):
		return
	var transform: Transform2D = parent_transform
	if node is Node2D:
		transform *= (node as Node2D).transform
	if node is Sprite2D:
		var source: Sprite2D = node as Sprite2D
		if source.texture != null and area.has_point(transform.origin):
			var sprite: Sprite2D = Sprite2D.new()
			sprite.texture = source.texture
			sprite.transform = transform
			sprite.centered = source.centered
			sprite.offset = source.offset
			sprite.region_enabled = source.region_enabled
			sprite.region_rect = source.region_rect
			sprite.hframes = source.hframes
			sprite.vframes = source.vframes
			sprite.frame = source.frame
			sprite.flip_h = source.flip_h
			sprite.flip_v = source.flip_v
			sprite.modulate = source.modulate
			sprite.z_index = 3
			target.add_child(sprite)
	for child: Node in node.get_children():
		_copy_props(child, target, transform, area)

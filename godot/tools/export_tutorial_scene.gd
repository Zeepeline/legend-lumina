extends SceneTree
## Ekspor perintah gambar dari TileMap aktif dan rig V2, bukan PNG tanah/hero lama.
const Source = preload("res://ui/tutorial_scene_source.gd")
var _textures: Array[String] = []
var _draws: Array = []

func _init() -> void:
	_run.call_deferred()

func _texture(texture: Texture2D) -> int:
	var path: String = ProjectSettings.globalize_path(texture.resource_path)
	if not _textures.has(path):
		_textures.append(path)
	return _textures.find(path)

func _rect(rect: Rect2) -> Array:
	return [rect.position.x, rect.position.y, rect.size.x, rect.size.y]

func _collect(node: Node, z: int = 0) -> void:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return
	if node is Node2D:
		z += (node as Node2D).z_index
	if node is TileMapLayer:
		var layer: TileMapLayer = node as TileMapLayer
		for cell: Vector2i in layer.get_used_cells():
			var atlas: TileSetAtlasSource = layer.tile_set.get_source(layer.get_cell_source_id(cell)) as TileSetAtlasSource
			if atlas == null:
				continue
			var data: TileData = layer.get_cell_tile_data(cell)
			var source_rect: Rect2 = Rect2(atlas.get_tile_texture_region(layer.get_cell_atlas_coords(cell)))
			var center: Vector2 = layer.map_to_local(cell)
			var destination: Rect2 = Rect2(center - source_rect.size * 0.5 - Vector2(data.texture_origin), source_rect.size)
			if not Source.BACKGROUND.grow(32).intersects(destination):
				continue
			var alternative: int = layer.get_cell_alternative_tile(cell)
			_draws.append({"tex": _texture(atlas.texture), "source": _rect(source_rect), "rect": _rect(destination), "z": z, "y": center.y,
				"flip_h": (alternative & TileSetAtlasSource.TRANSFORM_FLIP_H) != 0, "flip_v": (alternative & TileSetAtlasSource.TRANSFORM_FLIP_V) != 0,
				"transpose": (alternative & TileSetAtlasSource.TRANSFORM_TRANSPOSE) != 0, "palette": {}})
	elif node is Sprite2D:
		var sprite: Sprite2D = node as Sprite2D
		if sprite.texture != null:
			var texture: Texture2D = sprite.texture
			var source_rect: Rect2 = sprite.region_rect if sprite.region_enabled else Rect2(Vector2.ZERO, sprite.texture.get_size())
			source_rect.size /= Vector2(sprite.hframes, sprite.vframes)
			source_rect.position += Vector2(sprite.frame_coords) * source_rect.size
			while texture is AtlasTexture:
				var atlas: AtlasTexture = texture as AtlasTexture
				source_rect.position += atlas.region.position
				texture = atlas.atlas
			if texture.resource_path.is_empty():
				return
			var transform: Transform2D = sprite.global_transform
			var palette: Dictionary = {}
			var material: ShaderMaterial = sprite.material as ShaderMaterial
			if material != null and material.shader.resource_path.ends_with("modular_recolor_v2.gdshader"):
				for key: StringName in [&"recolor", &"col_hi", &"col_mid", &"col_sh", &"col_trim_hi", &"col_trim_sh", &"col_outline", &"skin_tint", &"eye_color"]:
					var value: Variant = material.get_shader_parameter(key)
					if value is Color:
						var color: Color = value as Color
						palette[key] = [color.r, color.g, color.b, color.a]
					elif value is bool:
						palette[key] = value
			_draws.append({"tex": _texture(texture), "source": _rect(source_rect), "rect": _rect(sprite.get_rect()), "z": z, "y": transform.origin.y,
				"matrix": [transform.x.x, transform.x.y, transform.y.x, transform.y.y, transform.origin.x, transform.origin.y],
				"flip_h": sprite.flip_h, "flip_v": sprite.flip_v, "palette": palette})
	elif node is Polygon2D:
		var polygon: Polygon2D = node as Polygon2D
		var points: Array = []
		for point: Vector2 in polygon.polygon:
			var world: Vector2 = polygon.global_transform * point
			points.append([world.x, world.y])
		_draws.append({"polygon": points, "color": polygon.color.to_html(), "z": z, "y": polygon.global_position.y})
	for child: Node in node.get_children():
		_collect(child, z)

func _run() -> void:
	var scene: Node2D = Source.create(Source.BACKGROUND)
	root.add_child(scene)
	await process_frame
	_collect(scene)
	_draws.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["z"]) < int(b["z"]) if a["z"] != b["z"] else float(a["y"]) < float(b["y"]))
	var file: FileAccess = FileAccess.open("res://../docs/previews/tutorial_scene_current.json", FileAccess.WRITE)
	file.store_string(JSON.stringify({"map": Source.MAP_PATH, "player_model": "ModularCharacterV2", "background": _rect(Source.BACKGROUND), "patch": _rect(Source.PATCH), "textures": _textures, "draws": _draws}))
	file.close()
	print_rich("Sumber tutorial aktif: %d perintah gambar, %d tekstur, TileMap Lumina + karakter V2." % [_draws.size(), _textures.size()])
	scene.queue_free()
	await process_frame
	quit()

extends SceneTree
## Rekam pose, transform, flash, dan partikel scene aktual; tanpa renderer jendela.
const ENEMY: PackedScene = preload("res://systems/enemies/enemy_base.tscn")
var _textures: Array[String] = []

func _init() -> void:
	_run.call_deferred()

func _texture(texture: Texture2D, region: Rect2) -> Array:
	if texture is AtlasTexture:
		var atlas: AtlasTexture = texture as AtlasTexture
		region.position += atlas.region.position
		texture = atlas.atlas
	var path: String = ProjectSettings.globalize_path(texture.resource_path)
	if not _textures.has(path):
		_textures.append(path)
	return [_textures.find(path), region.position.x, region.position.y, region.size.x, region.size.y]

func _sprites(node: Node, result: Array, z: int = 0) -> void:
	if node is CanvasItem and not (node as CanvasItem).is_visible_in_tree():
		return
	if node is Node2D:
		z += (node as Node2D).z_index
	if node is Sprite2D or node is AnimatedSprite2D:
		var texture: Texture2D
		var region: Rect2
		var rect: Rect2
		if node is Sprite2D:
			var sprite: Sprite2D = node as Sprite2D
			texture = sprite.texture
			if texture == null:
				return
			region = sprite.region_rect if sprite.region_enabled else Rect2(Vector2.ZERO, texture.get_size())
			region.size /= Vector2(sprite.hframes, sprite.vframes)
			region.position += Vector2(sprite.frame_coords) * region.size
			rect = sprite.get_rect()
		else:
			var sprite: AnimatedSprite2D = node as AnimatedSprite2D
			texture = sprite.sprite_frames.get_frame_texture(sprite.animation, sprite.frame)
			region = Rect2(Vector2.ZERO, texture.get_size())
			rect = Rect2(sprite.offset - (texture.get_size() * 0.5 if sprite.centered else Vector2.ZERO), texture.get_size())
		var transform: Transform2D = (node as Node2D).global_transform
		result.append({"tex": _texture(texture, region), "rect": [rect.position.x, rect.position.y, rect.size.x, rect.size.y],
			"matrix": [transform.x.x, transform.x.y, transform.y.x, transform.y.y, transform.origin.x, transform.origin.y],
			"flip": [node.get("flip_h"), node.get("flip_v")], "z": z})
	for child: Node in node.get_children():
		_sprites(child, result, z)

func _dust(scene: Node2D) -> Array:
	var result: Array = []
	for child: Node in scene.get_children():
		if child is SlashVfx.PixelVfxCanvas:
			var effect: SlashVfx.PixelVfxCanvas = child as SlashVfx.PixelVfxCanvas
			if effect.mode != &"dust_puffs":
				continue
			for mote: Dictionary in effect.motes:
				var point: Vector2 = effect.global_position + (mote["pos"] as Vector2)
				result.append([point.x, point.y, float(mote.get("rad", 4.0)), effect.elapsed / float(mote.get("life", effect.duration)),
					effect.primary_col.to_html(false), effect.secondary_col.to_html(false), effect.accent_col.to_html(false)])
	return result

func _run() -> void:
	var scene: Node2D = Node2D.new()
	root.add_child(scene)
	current_scene = scene
	var cases: Array = []
	for id: String in ["slaver", "golem", "golemk"]:
		for stage: int in range(1, 4):
			var enemy: EnemyBase = ENEMY.instantiate() as EnemyBase
			enemy.data = ResourceLoader.load("res://data/enemies/%s.tres" % id) as EnemyData
			scene.add_child(enemy)
			await process_frame
			enemy.set_physics_process(false)
			enemy.state_machine.set_physics_process(false)
			enemy.state_machine.set_process(false)
			enemy.set("_golem_asleep", false)
			enemy.face_toward(Vector2.LEFT)
			enemy.play_anim(&"idle")
			var frames: Array = []
			for index: int in range(78):
				await physics_frame
				if index == 15:
					enemy.apply_direct_damage(1, false, Vector2.RIGHT * 140.0, "sword", &"", Callable(), stage)
				elif index > 15 and enemy.state_machine.is_in(&"Hurt"):
					enemy.state_machine.current.physics_update(1.0 / 60.0)
				var sprites: Array = []
				_sprites(enemy, sprites)
				sprites.sort_custom(func(a: Dictionary, b: Dictionary) -> bool: return int(a["z"]) < int(b["z"]))
				var material: ShaderMaterial = enemy.get("_combat_mat") as ShaderMaterial
				var flash: Variant = material.get_shader_parameter(&"flash_amount") if material != null else null
				frames.append({"sprites": sprites, "x": enemy.position.x, "state": enemy.state_machine.current_state_name(),
					"flash": float(flash) if flash != null else 0.0, "dust": _dust(scene)})
			cases.append({"id": id, "stage": stage, "frames": frames})
			for child: Node in scene.get_children():
				child.queue_free()
			await process_frame
	var record_name: String = OS.get_environment("REACTION_RECORD_NAME")
	if record_name.is_empty():
		record_name = "enemy_reactions"
	var file: FileAccess = FileAccess.open("res://../docs/previews/%s.json" % record_name, FileAccess.WRITE)
	file.store_string(JSON.stringify({"fps": 60, "contact": 15, "textures": _textures, "cases": cases}))
	file.close()
	print_rich("Rekaman reaksi: 9 kasus × 78 frame, %d tekstur sumber." % _textures.size())
	scene.queue_free()
	await process_frame
	quit()

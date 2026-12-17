extends RefCounted
## Pratinjau kecil hasil scene aktual; tidak memuat atlas tanah resolusi penuh ke HUD.

const DATA_PATH: String = "res://data/world/map_terrain_previews.json"
const PREVIEW_SIZE: Vector2i = Vector2i(160, 120)

static var _records: Dictionary = {}
static var _loaded: bool = false
static var _textures: Dictionary = {}
static var _sources: Dictionary = {}
static var _dirty: Dictionary = {}
static var _callbacks: Dictionary = {}
static var revision: int = 0


static func _ensure_records() -> void:
	if _loaded:
		return
	_loaded = true
	if FileAccess.file_exists(DATA_PATH):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if parsed is Dictionary:
			var regions_val: Variant = (parsed as Dictionary).get("regions", {})
			if regions_val is Dictionary:
				_records = regions_val as Dictionary


static func spawn_local(rid: StringName, spawn_id: StringName) -> Vector2:
	_ensure_records()
	var rec_val: Variant = _records.get(String(rid), {})
	var record: Dictionary = rec_val as Dictionary if rec_val is Dictionary else {}
	var spawns_val: Variant = record.get("spawns", {})
	var spawns: Dictionary = spawns_val as Dictionary if spawns_val is Dictionary else {}
	var raw_val: Variant = spawns.get(String(spawn_id), [])
	if raw_val is Array and (raw_val as Array).size() == 2:
		var raw: Array = raw_val as Array
		return Vector2(float(raw[0]), float(raw[1]))
	return WorldLayout.get_region(rid).get("spawn_default", Vector2.ZERO) as Vector2


static func get_texture(rid: StringName) -> ImageTexture:
	if _textures.has(rid):
		return _textures[rid] as ImageTexture
	_ensure_records()
	var key: String = String(rid)
	if not _records.has(key):
		return null
	var raw_rec: Variant = _records[key]
	if not (raw_rec is Dictionary):
		_textures[rid] = null
		return null
	var record: Dictionary = raw_rec as Dictionary
	if not record.has("width") or not record.has("height") or not record.has("rgba_deflate"):
		_textures[rid] = null
		return null
	var width: int = int(record["width"])
	var height: int = int(record["height"])
	var raw_b64: String = str(record["rgba_deflate"])
	if width <= 0 or height <= 0 or raw_b64.is_empty():
		_textures[rid] = null
		return null
	var expected_len: int = width * height * 4
	var compressed: PackedByteArray = Marshalls.base64_to_raw(raw_b64)
	if compressed.size() < 8:
		_textures[rid] = null
		return null
	var bytes: PackedByteArray = compressed.decompress(expected_len, FileAccess.COMPRESSION_DEFLATE)
	if bytes.size() != expected_len:
		_textures[rid] = null
		return null
	var image: Image = Image.create_from_data(width, height, false, Image.FORMAT_RGBA8, bytes)
	if image == null or image.is_empty():
		_textures[rid] = null
		return null
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_textures[rid] = texture
	return texture


static func _callback_for(rid: StringName) -> Callable:
	if not _callbacks.has(rid):
		_callbacks[rid] = invalidate_region.bind(rid)
	return _callbacks[rid] as Callable


static func _disconnect_source_layers(rid: StringName, source: Node) -> void:
	if source == null or not is_instance_valid(source):
		return
	var callback: Callable = _callback_for(rid)
	for child: Node in source.get_children():
		if child is TileMapLayer:
			var layer: TileMapLayer = child as TileMapLayer
			if layer.changed.is_connected(callback):
				layer.changed.disconnect(callback)


static func needs_capture(rid: StringName, source: Node) -> bool:
	var previous: WeakRef = _sources.get(rid, null) as WeakRef
	return previous == null or previous.get_ref() != source or bool(_dirty.get(rid, false))


static func store_live(rid: StringName, source: Node, image: Image) -> ImageTexture:
	# Ganti hanya ketika tanah berubah. Salinan CPU juga harus terbaru pada
	# renderer Dummy, karena minimap medan mengambil piksel dari tekstur ini.
	if source == null or image == null or image.is_empty():
		return null
	var prev_ref: WeakRef = _sources.get(rid, null) as WeakRef
	if prev_ref != null:
		var prev_source: Node = prev_ref.get_ref() as Node
		if prev_source != null and prev_source != source:
			_disconnect_source_layers(rid, prev_source)
	var texture: ImageTexture = ImageTexture.create_from_image(image)
	_textures[rid] = texture
	_sources[rid] = weakref(source)
	_dirty.erase(rid)
	var callback: Callable = _callback_for(rid)
	for child: Node in source.get_children():
		if child is TileMapLayer:
			var layer: TileMapLayer = child as TileMapLayer
			if not layer.changed.is_connected(callback):
				layer.changed.connect(callback)
	return texture


static func invalidate_region(rid: StringName) -> void:
	_dirty[rid] = true
	revision += 1


static func clear() -> void:
	for rid_key: Variant in _sources.keys():
		var rid: StringName = StringName(rid_key)
		var wref: WeakRef = _sources[rid_key] as WeakRef
		if wref != null:
			var src_node: Node = wref.get_ref() as Node
			_disconnect_source_layers(rid, src_node)
	_textures.clear()
	_sources.clear()
	_dirty.clear()
	_callbacks.clear()
	revision += 1

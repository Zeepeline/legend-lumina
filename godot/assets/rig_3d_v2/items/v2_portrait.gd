class_name V2Portrait
extends RefCounted
## Potret kepala untuk kotak dialog & HUD, disusun dari base C2 V2 yang sama dengan yang tampil di peta
## untuk seluruh 6 tipe tubuh (normal/athletic/slim/child/heavy/hulking) tanpa offset meleset dan bebas potong puncak topi/helm.

const BASE_DIR: String = "res://assets/rig_3d_v2/"
const CELL: int = 48
const REGION: Rect2i = Rect2i(13, 0, 22, 22)

static var _cache: Dictionary = {}
static var _region_cache: Dictionary = {}
static var _exists_cache: Dictionary = {}


static func clear_cache() -> void:
	_cache.clear()
	_region_cache.clear()
	_exists_cache.clear()


static func _cached_exists(path: String) -> bool:
	if path.is_empty():
		return false
	if _exists_cache.has(path):
		return bool(_exists_cache[path])
	var ok: bool = ResourceLoader.exists(path)
	_exists_cache[path] = ok
	return ok


## Potret NPC yang punya outfit sendiri di outfits.json. null bila tidak terdaftar.
static func for_npc(npc_key: String) -> Texture2D:
	if not V2ItemCatalog.has_npc_outfit(npc_key):
		return null
	if not _cache.has(npc_key):
		var cfg: Dictionary = V2ItemCatalog.outfit_config("", npc_key)
		var bt: String = str(cfg.get("body_type", "normal"))
		var tex: ImageTexture = _build(CharacterAppearance.from_config(cfg), false, bt)
		if tex == null:
			return null
		_cache[npc_key] = tex
	return _cache[npc_key] as Texture2D


## Potret skin generik dari outfits.json["skins"] (atau fallback preset PixelKitRig bila belum terdaftar).
## Bila npc_key diisi, variasi deterministik crowd_pools ikut diterapkan agar potret identik dengan wujud V2 di peta.
static func for_skin(skin_id: String, npc_key: String = "") -> ImageTexture:
	var clean_id: String = skin_id.strip_edges()
	if clean_id.is_empty():
		return null
	var clean_npc: String = npc_key.strip_edges()
	var cache_key: String = "skin:" + clean_id + ("" if clean_npc.is_empty() else "|" + clean_npc)
	if not _cache.has(cache_key):
		var cfg: Dictionary = V2ItemCatalog.outfit_config(clean_id, clean_npc)
		if cfg.is_empty():
			cfg = V2ItemCatalog.preset(_fallback_preset_for_skin(clean_id))
		if cfg.is_empty():
			return null
		var bt: String = str(cfg.get("body_type", "normal"))
		var tex: ImageTexture = _build(CharacterAppearance.from_config(cfg), clean_id == "hero_arka_v7", bt)
		if tex == null:
			return null
		_cache[cache_key] = tex
	return _cache[cache_key] as ImageTexture


static func for_player(look: CharacterAppearance, arka: bool, body_type: String = "normal") -> Texture2D:
	if look == null:
		return null
	var cache_key: String = _player_cache_key(look, arka, body_type)
	if _cache.has(cache_key):
		return _cache[cache_key] as Texture2D
	var tex: ImageTexture = _build(look, arka, body_type)
	if tex == null:
		return null
	_cache[cache_key] = tex
	return tex


static func _player_cache_key(look: CharacterAppearance, arka: bool, body_type: String) -> String:
	return "player:%d|%s|%s|%s|%s:%s|%s:%s|%s:%s|%s:%s" % [
		1 if arka else 0,
		body_type,
		look.skin,
		look.eyes,
		look.item_in("hair"), look.color_in("hair"),
		look.item_in("top"), look.color_in("top"),
		look.item_in("bottom"), look.color_in("bottom"),
		look.item_in("boots"), look.color_in("boots"),
	]


## Fallback preset yang sama dengan PixelKitRig._v2_preset() agar potret skin tak terdaftar cocok dengan sprite peta.
static func _fallback_preset_for_skin(skin_id: String) -> String:
	var low: String = skin_id.to_lower()
	if low.contains("guard") or low.contains("knight"):
		return "knight_armor"
	if low.contains("mage") or low.contains("elder") or low.contains("priest"):
		return "mage_robe"
	if low.contains("lina") or low.contains("villager_f") or low.contains("girl"):
		return "ranger_leather"
	if low.contains("hero") or low.contains("arka") or low.contains("mc"):
		return "arka_tunic"
	if low.contains("farmer") or low.contains("folk_f") or low.contains("matron") or low.contains("healer"):
		return "ranger_leather"
	if low.contains("smith") or low.contains("brute") or low.contains("heavy") or low.contains("brawler"):
		return "knight_armor"
	return "arka_tunic" if absi(skin_id.hash()) % 2 == 0 else "ranger_leather"


static func _hidden_slots(look: CharacterAppearance) -> PackedStringArray:
	var hidden: PackedStringArray = PackedStringArray()
	for slot: String in ["top", "bottom", "hair"]:
		var d: V2ItemDef = V2ItemCatalog.get_def(look.item_in(slot))
		if d != null:
			for h: String in d.hides_slots:
				if not hidden.has(h):
					hidden.append(h)
	return hidden


static func _build(look: CharacterAppearance, arka: bool = false, _body_type: String = "normal") -> ImageTexture:
	if look == null:
		return null
	var body_path: String = BASE_DIR + "human_doll_2d_v2_idle_8dir.png"
	if arka:
		var arka_path: String = BASE_DIR + "bodies/arka_ref_idle_8dir.png"
		if _cached_exists(arka_path):
			body_path = arka_path

	var hair_back_path: String = _layer_path(look, "hair", "back")
	var hair_front_path: String = _layer_path(look, "hair", "front")
	var hidden: PackedStringArray = _hidden_slots(look)

	var out: Image = Image.create(REGION.size.x, REGION.size.y, false, Image.FORMAT_RGBA8)
	if not hidden.has("hair"):
		_blend(out, hair_back_path, V2ItemCatalog.palette(look.color_in("hair")), REGION)
	var body_src: Image = _region(body_path, REGION)
	if body_src != null:
		var skin_t: Color = V2ItemCatalog.skin_tint(look.skin)
		var eye_c: Color = V2ItemCatalog.eye_color(look.eyes)
		if skin_t == Color.WHITE and eye_c.a <= 0.0:
			out.blend_rect(body_src, Rect2i(Vector2i.ZERO, body_src.get_size()), Vector2i.ZERO)
		else:
			var body: Image = body_src.duplicate() as Image
			_tint_body(body, skin_t, eye_c)
			out.blend_rect(body, Rect2i(Vector2i.ZERO, body.get_size()), Vector2i.ZERO)
	for slot: String in ["bottom", "top", "hair"]:
		if hidden.has(slot):
			continue
		var lpath: String = hair_front_path if slot == "hair" else _layer_path(look, slot, "front")
		_blend(out, lpath, V2ItemCatalog.palette(look.color_in(slot)), REGION)
	return ImageTexture.create_from_image(out)


static func _layer_path(look: CharacterAppearance, slot: String, part: String) -> String:
	var d: V2ItemDef = V2ItemCatalog.get_def(look.item_in(slot))
	if d == null or (part == "back" and not d.split_back):
		return ""
	return d.layer_path(BASE_DIR + "layers/", "idle", part if d.split_back else "")


static func _load_image(path: String) -> Image:
	if path.is_empty() or not _cached_exists(path):
		return null
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	if tex == null:
		return null
	var img: Image = tex.get_image()
	if img == null or img.is_empty():
		return null
	if img.is_compressed():
		img.decompress()
	img.convert(Image.FORMAT_RGBA8)
	return img


static func _region(path: String, rect: Rect2i = REGION) -> Image:
	if path.is_empty() or rect.size.x <= 0 or rect.size.y <= 0:
		return null
	var cache_key: String = path + "|" + str(rect.position.y)
	if _region_cache.has(cache_key):
		return _region_cache[cache_key] as Image
	var img: Image = _load_image(path)
	if img == null:
		_region_cache[cache_key] = null
		return null
	var cell_bounds: Rect2i = Rect2i(0, 0, mini(CELL, img.get_width()), mini(CELL, img.get_height()))
	var res: Image = null
	if cell_bounds.encloses(rect):
		res = img.get_region(rect)
	else:
		res = Image.create(rect.size.x, rect.size.y, false, Image.FORMAT_RGBA8)
		var inter: Rect2i = cell_bounds.intersection(rect)
		if inter.has_area():
			res.blit_rect(img, inter, inter.position - rect.position)
	_region_cache[cache_key] = res
	return res


static func _blend(out: Image, path: String, pal: Array, rect: Rect2i = REGION) -> void:
	if out == null or path.is_empty() or pal.size() < 5:
		return
	var img: Image = _region(path, rect)
	if img == null:
		return
	var h: int = mini(out.get_height(), img.get_height())
	var w: int = mini(out.get_width(), img.get_width())
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a >= 0.5:
				out.set_pixel(x, y, _recolor(c, pal))


## Sama dengan pemetaan warna di modular_recolor_v2.gdshader.
static func _recolor(c: Color, pal: Array) -> Color:
	var sh: Color = pal[2] as Color
	if c.r < 0.35 and c.g < 0.25:
		return V2ItemCatalog.outline_color(sh)
	if c.r > c.b + 0.15:
		return (pal[3] if c.r > 0.80 else pal[4]) as Color
	if c.r > 0.84:
		return pal[0] as Color
	if c.r > 0.66:
		return pal[1] as Color
	return (pal[1] as Color).lerp(sh, 0.48) if c.r > 0.49 else sh


static func _tint_body(img: Image, tint: Color, eye: Color) -> void:
	if img == null:
		return
	var h: int = img.get_height()
	var w: int = img.get_width()
	for y: int in range(h):
		for x: int in range(w):
			var c: Color = img.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if c.b > c.r * 1.8:
				if eye.a > 0.0:
					img.set_pixel(x, y, eye)
			elif c.r > c.b + 0.10:
				img.set_pixel(x, y, Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a))

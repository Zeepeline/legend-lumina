extends SceneTree
## Preview offline: model NPC V2 tetap, hanya tampilan modularnya yang divariasikan.

const BASE_DIR: String = "res://assets/rig_3d_v2/"
const BODY_PATH: String = BASE_DIR + "human_doll_2d_v2_idle_8dir.png"
const OUT_PATH: String = "res://../docs/previews/npc_v2_old_style_on_current_model_8dir.png"
const CELL: int = 48
const DIRECTIONS: int = 8
const NPCS: Array[Dictionary] = [
	{"name": "Bu Rina", "key": "BuRina"},
	{"name": "Pak Penebang", "key": "PendudukPenebang"},
	{"name": "Tetua Bram", "key": "TetuaBram"},
]


func _initialize() -> void:
	var canvas: Image = Image.create(CELL * DIRECTIONS, CELL * NPCS.size(), false, Image.FORMAT_RGBA8)
	canvas.fill(Color("#27313a"))
	for row: int in NPCS.size():
		var look: CharacterAppearance = CharacterAppearance.from_config(V2ItemCatalog.outfit_config("", str(NPCS[row]["key"])))
		for direction: int in DIRECTIONS:
			var frame: Image = _build_frame(look, direction)
			canvas.blit_rect(frame, Rect2i(Vector2i.ZERO, Vector2i(CELL, CELL)), Vector2i(direction * CELL, row * CELL))
	canvas.resize(canvas.get_width() * 4, canvas.get_height() * 4, Image.INTERPOLATE_NEAREST)
	var output_abs: String = ProjectSettings.globalize_path(OUT_PATH)
	DirAccess.make_dir_recursive_absolute(output_abs.get_base_dir())
	var err: Error = canvas.save_png(output_abs)
	print_rich("Preview NPC V2 8 arah: %s" % ("berhasil" if err == OK else error_string(err)))
	quit(0 if err == OK else 1)


func _build_frame(look: CharacterAppearance, direction: int) -> Image:
	var out: Image = Image.create(CELL, CELL, false, Image.FORMAT_RGBA8)
	_blend_layer(out, _layer_path(look, "hair", "back", "idle", direction), direction, V2ItemCatalog.palette(look.color_in("hair")))
	var weapon: String = _weapon_for_key(look)
	_blend_layer(out, _weapon_path(weapon, "back"), direction, V2ItemCatalog.palette("mage_crystal"))
	var body: Image = _cell(BODY_PATH, direction, 0)
	_tint_body(body, V2ItemCatalog.skin_tint(look.skin), V2ItemCatalog.eye_color(look.eyes))
	out.blend_rect(body, Rect2i(Vector2i.ZERO, Vector2i(CELL, CELL)), Vector2i.ZERO)
	for slot: String in ["bottom", "top", "boots", "hair"]:
		_blend_layer(out, _layer_path(look, slot, "front", "idle", direction), direction, V2ItemCatalog.palette(look.color_in(slot)))
	_blend_layer(out, _weapon_path(weapon, "front"), direction, V2ItemCatalog.palette("mage_crystal"))
	return out


func _weapon_for_key(look: CharacterAppearance) -> String:
	if look.item_in("top") == "top_mage_robe":
		return "staff"
	if look.item_in("top") == "top_leather_vest":
		return "axe"
	return ""


func _weapon_path(weapon: String, part: String) -> String:
	if weapon.is_empty():
		return ""
	var path: String = BASE_DIR + "layers/weapon_%s_%s_idle_8dir.png" % [weapon, part]
	return path if ResourceLoader.exists(path) else ""


func _layer_path(look: CharacterAppearance, slot: String, part: String, action: String, direction: int) -> String:
	var item_id: String = look.item_in(slot)
	if item_id.is_empty() or item_id == "none":
		return ""
	var def: V2ItemDef = V2ItemCatalog.get_def(item_id)
	if def == null or (part == "back" and not def.split_back):
		return ""
	var suffix: String = ("_" + part) if def.split_back else ""
	var path: String = BASE_DIR + "layers/" + item_id + suffix + "_" + action + "_8dir.png"
	return path if ResourceLoader.exists(path) else ""


func _cell(path: String, direction: int, frame: int) -> Image:
	var texture: Texture2D = ResourceLoader.load(path) as Texture2D
	var image: Image = texture.get_image()
	return image.get_region(Rect2i(frame * CELL, direction * CELL, CELL, CELL))


func _blend_layer(out: Image, path: String, direction: int, palette: Array) -> void:
	if path.is_empty() or palette.size() < 5:
		return
	var layer: Image = _cell(path, direction, 0)
	for y: int in CELL:
		for x: int in CELL:
			var c: Color = layer.get_pixel(x, y)
			if c.a < 0.5:
				continue
			out.set_pixel(x, y, _recolor(c, palette))


func _recolor(c: Color, palette: Array) -> Color:
	var shadow: Color = palette[2] as Color
	if c.r < 0.35 and c.g < 0.25:
		return V2ItemCatalog.outline_color(shadow)
	if c.r > c.b + 0.15:
		return (palette[3] if c.r > 0.80 else palette[4]) as Color
	if c.r > 0.84:
		return palette[0] as Color
	if c.r > 0.66:
		return palette[1] as Color
	return (palette[1] as Color).lerp(shadow, 0.48) if c.r > 0.49 else shadow


func _tint_body(image: Image, tint: Color, eye: Color) -> void:
	for y: int in CELL:
		for x: int in CELL:
			var c: Color = image.get_pixel(x, y)
			if c.a < 0.5:
				continue
			if c.b > c.r * 1.8:
				if eye.a > 0.0:
					image.set_pixel(x, y, eye)
			elif c.r > c.b + 0.10:
				image.set_pixel(x, y, Color(c.r * tint.r, c.g * tint.g, c.b * tint.b, c.a))

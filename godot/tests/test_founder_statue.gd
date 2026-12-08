extends SceneTree
## Unit & integration test untuk Monumen Patung Pendiri Akademi Lumina (`city_founder_statue.tscn`).
## Menguji audit piksel tekstur, registrasi presisi Base/Body/TopFade, fade belakang,
## interaksi plakat `[E] Baca Prasasti Pendiri`, cahaya malam, & nol kebocoran sinyal.

const STATUE_SCENE_PATH: String = "res://maps/buildings/city_founder_statue.tscn"
const KPASAR_SCENE_PATH: String = "res://maps/kpasar.tscn"
const TEX_PATHS: Array[String] = [
	"res://assets/art/buildings/sp_city_founder_statue_base.png",
	"res://assets/art/buildings/sp_city_founder_statue_body.png",
	"res://assets/art/buildings/sp_city_founder_statue_top.png",
]

var _passed: int = 0
var _failed: int = 0
var _ran: bool = false


func _process(_delta: float) -> bool:
	if _ran:
		return true
	_ran = true
	TranslationServer.set_locale("id")
	_test_textures_audit()
	_test_prefab_registration_fade_plaque_and_night()
	_test_kpasar_installation()
	print_rich("[b]=== test_founder_statue: %d lulus, %d gagal ===[/b]" % [_passed, _failed])
	quit(0 if _failed == 0 else 1)
	return true


func _check(cond: bool, label: String) -> void:
	if cond:
		_passed += 1
	else:
		_failed += 1
		print_rich("[color=red]FAIL:[/color] %s" % label)


func _test_textures_audit() -> void:
	var imgs: Array[Image] = []
	for p: String in TEX_PATHS:
		var tex: Texture2D = ResourceLoader.load(p) as Texture2D
		_check(tex != null, "Tekstur patung dapat dimuat: %s" % p)
		if tex == null:
			continue
		var img: Image = tex.get_image()
		_check(img != null and img.get_width() == 192 and img.get_height() == 224, "%s berukuran 192x224" % p)
		if img == null:
			continue
		imgs.append(img)
		var black_px: int = 0
		var semi_px: int = 0
		for y: int in img.get_height():
			for x: int in img.get_width():
				var c: Color = img.get_pixel(x, y)
				if c.a > 0.0 and c.a < 1.0:
					semi_px += 1
				elif c.a >= 1.0 and c.r8 == 0 and c.g8 == 0 and c.b8 == 0:
					black_px += 1
		_check(black_px == 0, "%s bebas piksel #000000 (got %d)" % [p, black_px])
		_check(semi_px == 0, "%s bebas semi-alpha (got %d)" % [p, semi_px])

	if imgs.size() == 3:
		var base_img: Image = imgs[0]
		var body_img: Image = imgs[1]
		var top_img: Image = imgs[2]
		var overlap_px: int = 0
		for y: int in 224:
			for x: int in 192:
				var hits: int = 0
				if base_img.get_pixel(x, y).a >= 1.0:
					hits += 1
				if body_img.get_pixel(x, y).a >= 1.0:
					hits += 1
				if top_img.get_pixel(x, y).a >= 1.0:
					hits += 1
				if hits > 1:
					overlap_px += 1
		_check(overlap_px == 0, "Tidak ada piksel buram bertumpuk antar base/body/top (got %d)" % overlap_px)

		var max_dark_run: int = 0
		for y: int in range(88, 106):
			var run: int = 0
			for x: int in 192:
				var c: Color = body_img.get_pixel(x, y)
				if c.a >= 1.0 and c.r8 < 60 and c.g8 < 45 and c.b8 < 50:
					run += 1
					if run > max_dark_run:
						max_dark_run = run
				else:
					run = 0
		_check(
			max_dark_run < 12,
			"Deret gelap horizontal sp_city_founder_statue_body y=88..105 harus < 12 px (got %d)" % max_dark_run
		)


func _sprite_top_left_in_root(spr: Sprite2D) -> Vector2:
	var half: Vector2 = spr.texture.get_size() * 0.5
	return spr.get_transform().origin + spr.offset - half if spr.get_parent() is FounderStatueRig else (
		(spr.get_parent() as Node2D).position + spr.position + spr.offset - half
	)


func _test_prefab_registration_fade_plaque_and_night() -> void:
	var eb: EventsBus = EventsBus.ref
	var gs: GameStateStore = GameStateStore.ref
	_check(eb != null and gs != null, "Autoload EventsBus & GameStateStore tersedia")
	if eb == null or gs == null:
		return

	var base_tod_conns: int = eb.time_of_day_changed.get_connections().size()
	var base_dlg_conns: int = eb.dialogue_requested.get_connections().size()

	var ps: PackedScene = ResourceLoader.load(STATUE_SCENE_PATH) as PackedScene
	_check(ps != null, "Prefab city_founder_statue.tscn dapat dimuat")
	if ps == null:
		return

	var statue: FounderStatueRig = ps.instantiate() as FounderStatueRig
	_check(statue != null, "Root adalah FounderStatueRig")
	if statue == null:
		return

	gs.world_hour = 12.0
	statue.position = Vector2(800.0, 672.0)
	root.add_child(statue)

	var base_spr: Sprite2D = statue.get_node_or_null(^"BaseSprite") as Sprite2D
	var body_spr: Sprite2D = statue.get_node_or_null(^"Body/BodySprite") as Sprite2D
	var top_spr: Sprite2D = statue.get_node_or_null(^"TopFade") as Sprite2D
	var body_node: StaticBody2D = statue.get_node_or_null(^"Body") as StaticBody2D
	var plaque: FounderStatuePlaque = statue.get_node_or_null(^"Body/PlaqueInteractable") as FounderStatuePlaque
	var top_area: Area2D = statue.get_node_or_null(^"TopFadeArea") as Area2D

	_check(statue.y_sort_enabled, "FounderStatue y_sort_enabled == true")
	_check(base_spr != null and body_spr != null and top_spr != null, "Seluruh 3 Sprite2D layer terpasang")
	_check(body_node != null and absf(body_node.position.y + 62.0) < 0.01, "Body YSort anchor berada di y=-62 (pusat 610)")
	_check(top_area != null, "TopFadeArea tersedia")
	_check(plaque != null and plaque.get_prompt_text() == "[E] Baca Prasasti Pendiri", "Plaque memiliki prompt '[E] Baca Prasasti Pendiri'")

	if base_spr != null and body_spr != null and top_spr != null:
		var tl_base: Vector2 = _sprite_top_left_in_root(base_spr)
		var tl_body: Vector2 = _sprite_top_left_in_root(body_spr)
		var tl_top: Vector2 = _sprite_top_left_in_root(top_spr)
		_check(tl_base == Vector2(-96.0, -216.0), "BaseSprite top-left tepat (-96, -216)")
		_check(tl_body == Vector2(-96.0, -216.0), "BodySprite top-left tepat (-96, -216)")
		_check(tl_top == Vector2(-96.0, -216.0), "TopFade top-left tepat (-96, -216)")

	# Uji TopFade saat pemain melintas di belakang patung
	var dummy_player: CharacterBody2D = CharacterBody2D.new()
	dummy_player.name = "Player"
	dummy_player.add_to_group(&"player")
	statue._on_top_area_entered(dummy_player)
	_check(statue.is_top_faded() and absf(top_spr.modulate.a - 0.35) < 0.02, "TopFade memudar ke 0.35 saat Player masuk belakang patung")
	statue._on_top_area_exited(dummy_player)
	_check((not statue.is_top_faded()) and absf(top_spr.modulate.a - 1.0) < 0.02, "TopFade pulih ke 1.0 saat Player keluar")
	dummy_player.free()

	# Uji interaksi plakat prasasti
	var seen_dlg: Array[bool] = [false]
	var seen_lines: Array[int] = [0]
	var dlg_cb: Callable = func(d: DialogueData) -> void:
		if d != null and d.id == &"founder_statue_plaque":
			seen_dlg[0] = true
			seen_lines[0] = d.line_keys.size()
	eb.dialogue_requested.connect(dlg_cb)
	if plaque != null:
		plaque.interact(null)
	eb.dialogue_requested.disconnect(dlg_cb)
	_check(seen_dlg[0] and seen_lines[0] >= 3, "PlaqueInteractable memancarkan dialog 3 halaman Prasasti Pendiri")

	# Uji pendar cahaya malam lewat sinyal nyata EventsBus.ref.time_of_day_changed (1 argumen float)
	_check(statue.get_night_glow_alpha() == 0.0, "Siang jam 12.0: cahaya malam mati (0.0)")
	eb.time_of_day_changed.emit(20.5)
	_check(statue.get_night_glow_alpha() == 1.0, "Malam jam 20.5 via sinyal: kristal tongkat & 4 lentera menyala (1.0)")
	statue.set_preview_hour(12.0)
	_check(statue.get_night_glow_alpha() == 0.0, "Kembali siang jam 12.0: cahaya malam mati (0.0)")

	root.remove_child(statue)
	statue.free()
	_check(eb.time_of_day_changed.get_connections().size() == base_tod_conns, "0 signal leak time_of_day_changed setelah free")
	_check(eb.dialogue_requested.get_connections().size() == base_dlg_conns, "0 signal leak dialogue_requested")


func _test_kpasar_installation() -> void:
	var eb: EventsBus = EventsBus.ref
	var gs: GameStateStore = GameStateStore.ref
	_check(eb != null and gs != null, "Autoload siap untuk uji integrasi kpasar")
	if eb == null or gs == null:
		return

	var base_tod: int = eb.time_of_day_changed.get_connections().size()
	var k_ps: PackedScene = ResourceLoader.load(KPASAR_SCENE_PATH) as PackedScene
	_check(k_ps != null, "kpasar.tscn dapat dimuat")
	if k_ps == null:
		return

	gs.world_hour = 11.0
	var kpasar: Node2D = k_ps.instantiate() as Node2D
	root.add_child(kpasar)
	WorldEnvBinder.attach_to_region(kpasar, &"kpasar")

	var ysorted: Node2D = kpasar.get_node_or_null(^"YSorted") as Node2D
	_check(ysorted != null, "kpasar memiliki node YSorted")
	if ysorted != null:
		var fs: FounderStatueRig = ysorted.get_node_or_null(^"PasarFounderStatue") as FounderStatueRig
		_check(fs != null, "YSorted/PasarFounderStatue (FounderStatueRig) terpasang di kpasar.tscn")
		if fs != null:
			_check(fs.position == Vector2(800.0, 672.0), "PasarFounderStatue berada tepat di (800, 672) sehingga pusat bundaran = (800, 610)")
			var plq: FounderStatuePlaque = fs.get_node_or_null(^"Body/PlaqueInteractable") as FounderStatuePlaque
			_check(plq != null and plq.get_prompt_text() == "[E] Baca Prasasti Pendiri", "PlaqueInteractable terpasang & ber-prompt '[E] Baca Prasasti Pendiri'")
			var extra_fount_area: Node = fs.get_node_or_null(^"EnvPropArea")
			_check(extra_fount_area == null, "Tidak ada EnvPropArea air mancur menimpa patung")

		_check(ysorted.get_node_or_null(^"PasarFountain") == null, "PasarFountain lama sudah dihapus dari kpasar.tscn")
		_check(ysorted.get_node_or_null(^"PlazaBenchW") == null, "PlazaBenchW sudah dihapus dari kpasar.tscn")
		_check(ysorted.get_node_or_null(^"PlazaBenchE") == null, "PlazaBenchE sudah dihapus dari kpasar.tscn")

		var col_shape: CollisionShape2D = ysorted.get_node_or_null(^"PasarFounderStatue/Body/CollisionShape2D") as CollisionShape2D
		var col_rect: Rect2 = Rect2()
		if col_shape != null and col_shape.shape is RectangleShape2D:
			var sz: Vector2 = (col_shape.shape as RectangleShape2D).size
			var cpos: Vector2 = col_shape.global_position
			col_rect = Rect2(cpos - sz * 0.5, sz)

		var spots: Array = NpcLifeSpotDatabase.get_spots("kpasar")
		var has_old_bench: bool = false
		var checked_slots: int = 0
		for sp_v: Variant in spots:
			if sp_v is Dictionary:
				var sp: Dictionary = sp_v as Dictionary
				var sid: String = str(sp.get("id", ""))
				if sid == "kpasar_bench_w" or sid == "kpasar_bench_e":
					has_old_bench = true
				elif sid == "kpasar_fountain":
					_check(str(sp.get("label", "")).contains("Patung Pendiri"), "Label kpasar_fountain menunjuk Patung Pendiri")
					for sl_v: Variant in (sp.get("slots", []) as Array):
						if sl_v is Vector2:
							checked_slots += 1
							var pt: Vector2 = sl_v as Vector2
							_check(not col_rect.has_point(pt), "Slot patung %s bebas kolisi monumen" % str(pt))
		_check(not has_old_bench, "kpasar_bench_w & kpasar_bench_e terhapus dari NpcLifeSpotDatabase")
		_check(checked_slots == 4, "Tersedia 4 slot berkumpul NPC di depan Patung Pendiri")

	root.remove_child(kpasar)
	kpasar.free()
	_check(eb.time_of_day_changed.get_connections().size() == base_tod, "0 signal leak time_of_day_changed setelah kpasar.free()")

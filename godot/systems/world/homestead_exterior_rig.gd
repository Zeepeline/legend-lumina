class_name HomesteadExteriorRig
extends Node2D
## Fasad Luar Progresif Rumah Arka di Desa Lumina (T-28, Pilar 3 GAME_DESIGN.md: Markas yang Berkembang).
## Dipasang sebagai anak node `HouseArka` (`sp_house_thatch_l.png`, flip_h=true, 172x168, DoorHome di lokal (+42, +1)).
## Secara real-time menampilkan ornamen eksterior tiap kali pemain memugar markas atau mencapai >= 10/18 koleksi Loteng,
## dan menyalakan cahaya jendela loteng & lentera kristal safir saat senja/malam.

const EXT_TEX: Texture2D = preload("res://assets/art/props/home_exterior_upgrades.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

const HERO_COLLECTION_THRESHOLD: int = 10
const COLLECTION_POLL_SECONDS: float = 1.0

const REGION_WORKSHOP: Rect2 = Rect2(0.0, 0.0, 40.0, 28.0)
const REGION_FLOWERBOX: Rect2 = Rect2(40.0, 0.0, 24.0, 14.0)
const REGION_BASKET: Rect2 = Rect2(64.0, 0.0, 18.0, 16.0)
const REGION_ARCANE_LANTERN: Rect2 = Rect2(84.0, 0.0, 18.0, 36.0)
const REGION_DORMER_DAY: Rect2 = Rect2(104.0, 0.0, 26.0, 22.0)
const REGION_DORMER_NIGHT: Rect2 = Rect2(132.0, 0.0, 26.0, 22.0)
const REGION_BANNER: Rect2 = Rect2(160.0, 0.0, 16.0, 22.0)
const REGION_BUNTING: Rect2 = Rect2(0.0, 48.0, 72.0, 16.0)

# Koordinat lokal terukur terhadap `HouseArka` (sp_house_thatch_l.png flip_h=true; DoorHome=(+42, +1))
const POS_WORKSHOP: Vector2 = Vector2(-56.0, -24.0)
const POS_FLOWERBOX_L: Vector2 = Vector2(-60.0, -61.0)
const POS_FLOWERBOX_R: Vector2 = Vector2(-30.0, -61.0)
const POS_BASKET: Vector2 = Vector2(-30.0, -24.0)
const POS_ARCANE_LANTERN: Vector2 = Vector2(-14.0, -14.0)
const POS_DORMER: Vector2 = Vector2(30.0, -72.0)
const POS_BANNER: Vector2 = Vector2(61.0, -42.0)
const POS_BUNTING: Vector2 = Vector2(-46.0, -88.0)

var _time: float = 0.0
var _night_lit: bool = false
var _has_arcane: bool = false
var _has_gallery: bool = false
var _collection_hero_active: bool = false
var _collection_poll_accum: float = 0.0
var _refresh_count: int = 0
var _dormer_sprite: Sprite2D = null
var _dormer_atlas: AtlasTexture = null
var _glow_canvas: Node2D = null


static func active_exterior_stages(gs: GameStateStore) -> Array[StringName]:
	var stages: Array[StringName] = []
	if gs == null:
		return stages
	for uid: StringName in [&"workshop", &"kitchen", &"arcane_study", &"gallery_wing"]:
		if gs.has_homestead_upgrade(uid):
			stages.append(uid)
	if gs.has_homestead_upgrade(&"gallery_wing"):
		var counts: Dictionary = CollectionDatabase.counts_by_category(gs)
		if int(counts.get("total", 0)) >= HERO_COLLECTION_THRESHOLD:
			stages.append(&"collection_hero")
	return stages


static func is_hour_night(world_hour: float) -> bool:
	return world_hour >= 18.0 or world_hour < 6.0


func _ready() -> void:
	name = "HomesteadExteriorRig"
	z_index = 1
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	if EventsBus.ref != null:
		if not EventsBus.ref.homestead_changed.is_connected(refresh_from_state):
			EventsBus.ref.homestead_changed.connect(refresh_from_state)
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_time_changed)
		if not EventsBus.ref.quest_updated.is_connected(_on_collection_maybe_changed):
			EventsBus.ref.quest_updated.connect(_on_collection_maybe_changed)
		if not EventsBus.ref.inventory_changed.is_connected(_on_collection_maybe_changed):
			EventsBus.ref.inventory_changed.connect(_on_collection_maybe_changed)
	refresh_from_state()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.homestead_changed.is_connected(refresh_from_state):
			EventsBus.ref.homestead_changed.disconnect(refresh_from_state)
		if EventsBus.ref.time_of_day_changed.is_connected(_on_time_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_time_changed)
		if EventsBus.ref.quest_updated.is_connected(_on_collection_maybe_changed):
			EventsBus.ref.quest_updated.disconnect(_on_collection_maybe_changed)
		if EventsBus.ref.inventory_changed.is_connected(_on_collection_maybe_changed):
			EventsBus.ref.inventory_changed.disconnect(_on_collection_maybe_changed)


func _on_time_changed(_hour: float) -> void:
	_sync_night_lighting()


func _on_collection_maybe_changed() -> void:
	if not _has_gallery:
		return
	var threshold_now: bool = _is_collection_hero_active(GameStateStore.ref)
	if threshold_now != _collection_hero_active:
		refresh_from_state()


func _is_collection_hero_active(gs: GameStateStore) -> bool:
	if gs == null or not gs.has_homestead_upgrade(&"gallery_wing"):
		return false
	var counts: Dictionary = CollectionDatabase.counts_by_category(gs)
	return int(counts.get("total", 0)) >= HERO_COLLECTION_THRESHOLD


func is_night_lit() -> bool:
	return _night_lit


func _make_part(part_name: String, region: Rect2, pos: Vector2, z_off: int = 0) -> Sprite2D:
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = EXT_TEX
	at.region = region
	var sp: Sprite2D = Sprite2D.new()
	sp.name = part_name
	sp.texture = at
	sp.position = pos
	sp.z_index = z_off
	sp.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	return sp


func refresh_from_state() -> void:
	_refresh_count += 1
	_dormer_sprite = null
	_dormer_atlas = null
	_glow_canvas = null
	_has_arcane = false
	_has_gallery = false
	for ch: Node in get_children():
		remove_child(ch)
		ch.queue_free()

	var gs: GameStateStore = GameStateStore.ref
	var stages: Array[StringName] = active_exterior_stages(gs)
	_collection_hero_active = stages.has(&"collection_hero")
	if stages.is_empty():
		set_process(false)
		return

	if stages.has(&"workshop"):
		add_child(_make_part("ExtWorkshopAnvil", REGION_WORKSHOP, POS_WORKSHOP, 1))

	if stages.has(&"kitchen"):
		add_child(_make_part("ExtKitchenFlowerL", REGION_FLOWERBOX, POS_FLOWERBOX_L, 1))
		add_child(_make_part("ExtKitchenFlowerR", REGION_FLOWERBOX, POS_FLOWERBOX_R, 1))
		add_child(_make_part("ExtKitchenBasket", REGION_BASKET, POS_BASKET, 1))

	if stages.has(&"arcane_study"):
		_has_arcane = true
		var lantern: Sprite2D = _make_part("ExtArcaneLantern", REGION_ARCANE_LANTERN, POS_ARCANE_LANTERN, 2)
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SHIMMER_SHADER
		mat.set_shader_parameter(&"shine_color", Color(0.62, 0.92, 1.0, 1.0))
		mat.set_shader_parameter(&"shine_strength", 0.50)
		mat.set_shader_parameter(&"cycle_seconds", 3.2)
		mat.set_shader_parameter(&"band_width", 0.24)
		mat.set_shader_parameter(&"pulse_strength", 0.16)
		lantern.material = mat
		add_child(lantern)

	if stages.has(&"gallery_wing"):
		_has_gallery = true
		var dormer: Sprite2D = _make_part("ExtGalleryDormer", REGION_DORMER_DAY, POS_DORMER, 1)
		_dormer_sprite = dormer
		_dormer_atlas = dormer.texture as AtlasTexture
		add_child(dormer)
		add_child(_make_part("ExtGalleryBanner", REGION_BANNER, POS_BANNER, 1))

	if stages.has(&"collection_hero"):
		add_child(_make_part("ExtHeroBunting", REGION_BUNTING, POS_BUNTING, 2))

	if _has_arcane or _has_gallery:
		_glow_canvas = Node2D.new()
		_glow_canvas.name = "ExtNightGlow"
		_glow_canvas.z_index = 3
		var add_mat: CanvasItemMaterial = CanvasItemMaterial.new()
		add_mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
		_glow_canvas.material = add_mat
		_glow_canvas.draw.connect(_on_draw_glow)
		add_child(_glow_canvas)

	_sync_night_lighting()
	set_process(_has_arcane or _has_gallery)


func _sync_night_lighting() -> void:
	var gs: GameStateStore = GameStateStore.ref
	var hr: float = gs.world_hour if gs != null else 10.0
	_night_lit = is_hour_night(hr)
	if _dormer_atlas != null:
		_dormer_atlas.region = REGION_DORMER_NIGHT if _night_lit else REGION_DORMER_DAY
	if _glow_canvas != null and is_instance_valid(_glow_canvas):
		_glow_canvas.queue_redraw()


func _process(delta: float) -> void:
	_time += delta
	_collection_poll_accum += delta
	if _collection_poll_accum >= COLLECTION_POLL_SECONDS:
		_collection_poll_accum = 0.0
		_on_collection_maybe_changed()
	if _glow_canvas != null and is_instance_valid(_glow_canvas):
		_glow_canvas.queue_redraw()


func get_refresh_count() -> int:
	return _refresh_count


func _draw_soft_glow(center: Vector2, max_radius: float, col: Color, core_alpha: float) -> void:
	const RINGS: int = 6
	for r_i: int in RINGS:
		var t: float = float(RINGS - r_i) / float(RINGS)
		var rad: float = max_radius * t
		var a: float = core_alpha * (1.0 - t * 0.72) * 0.34
		_glow_canvas.draw_circle(center, rad, Color(col.r, col.g, col.b, a))


func _on_draw_glow() -> void:
	if _glow_canvas == null:
		return
	var gs: GameStateStore = GameStateStore.ref
	var high_q: bool = gs == null or gs.visual_quality_high
	var pulse: float = 0.88 + 0.12 * sin(_time * 3.1)

	# Pendar lentera safir berlapis lembut (tanpa tepi lingkaran keras) + percikan piksel 1-px
	if _has_arcane:
		var lc: Vector2 = POS_ARCANE_LANTERN + Vector2(4.0, -2.0)
		var base_a: float = (0.38 if _night_lit else 0.12) * pulse
		_draw_soft_glow(lc, 20.0 if _night_lit else 10.0, Color(0.45, 0.84, 1.0, 1.0), base_a)
		if high_q:
			for i: int in 2:
				var ph: float = _time * 1.9 + float(i) * 2.7
				var rise: float = fposmod(ph, 1.0)
				var sx: float = roundf(lc.x + sin(ph * 4.2) * 4.0)
				var sy: float = roundf(lc.y - 3.0 - rise * 10.0)
				var sa: float = sin(rise * PI) * (0.85 if _night_lit else 0.45)
				_glow_canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(0.84, 0.98, 1.0, sa))

	# Pendar keemasan hangat jendela loteng saat senja/malam
	if _has_gallery and _night_lit:
		var wc: Vector2 = POS_DORMER + Vector2(0.0, -1.0)
		_draw_soft_glow(wc, 22.0, Color(1.0, 0.78, 0.36, 1.0), 0.34 * pulse)

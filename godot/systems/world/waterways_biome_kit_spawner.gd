class_name WaterwaysBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling 4 bioma perairan & jalur Kerajaan Aurel (Gelombang Kedelapan, dipoles W11):
## - Danau Cermin (`lake`): 2 Lentera Cermin Suci ritual + 3 Lentera Ziarah Tepian (hulu tenang Kuil Penjaga Cahaya)
## - Jalur Sungai Senja (`river`): 2 Bubu Bambu Sungai Senja + 3 Rak Jemuran Ikan & Garam Pesisir
##   (mencerminkan aliran hulu Puncak Beku -> Sungai Senja Pak Teguh -> Rawa Senja -> dermaga Desa Pesisir Nahkoda Pandu,
##   reaktif penuh terhadap kejernihan air pasca Morgath / `boss_witch`)
## - Rawa Senja (`swamp`): 2 Totem Segel Pemurnian Rawa + 1 Pilar Tenggelam Aurel + 2 Tugu Batas Lumpur (reaktif pasca Morgath)
## - Jalan Raya Lama (`road`): 1 Prasasti Piagam Niaga Aurel + 3 Pilar Tonggak Jarak Kerajaan Aurel
## Mematuhi standar performa Android R14 (15 FPS, VisibleOnScreenNotifier2D, 0 draw_circle, 0 alokasi _draw).

const MORGATH_CLEARED_FLAG: String = "boss_witch"
const LAKE_BLESSED_FLAG: String = "lake_lanterns_blessed"

const TEX_MIRROR_LANTERN: Texture2D = preload("res://assets/art/props/lake_mirror_lantern.png")
const TEX_FISH_TRAP: Texture2D = preload("res://assets/art/props/river_fish_trap.png")
const TEX_DRYING_RACK: Texture2D = preload("res://assets/art/props/river_drying_rack.png")
const TEX_SWAMP_WARD: Texture2D = preload("res://assets/art/props/swamp_ward_totem.png")
const TEX_AUREL_PILLAR: Texture2D = preload("res://assets/art/props/road_aurel_pillar.png")


## Menyegarkan teks pemeriksaan saat flag cerita berubah (mis. pasca Morgath dihentikan di Rawa Senja
## atau Lentera Cermin Suci menyala) tanpa perlu memuat ulang peta.
class LoreStateSync extends Node:
	var spec: Dictionary = {}
	var target: WorldPropInteractable = null

	func _enter_tree() -> void:
		if EventsBus.ref != null and not EventsBus.ref.quest_updated.is_connected(_refresh):
			EventsBus.ref.quest_updated.connect(_refresh)
		_refresh()

	func _exit_tree() -> void:
		if EventsBus.ref != null and EventsBus.ref.quest_updated.is_connected(_refresh):
			EventsBus.ref.quest_updated.disconnect(_refresh)

	func _refresh() -> void:
		if target != null and is_instance_valid(target):
			target.inspect_text = WaterwaysBiomeKitSpawner._compose_lore(spec)


## Riak air piksel di sekitar Bubu Bambu Sungai Senja: keruh kecokelatan sebelum Morgath tumbang,
## berubah menjadi riak bening biru-toska dengan kilau ikan kecil setelah air sungai pulih.
class FishTrapClarityAura extends Node2D:
	const REDRAW_STEP: float = 0.066

	var _t: float = 0.0
	var _redraw_accum: float = 0.0
	var _on_screen: bool = true
	var _boot_frames: int = 0
	var _vis_notifier: VisibleOnScreenNotifier2D = null

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_vis_notifier = VisibleOnScreenNotifier2D.new()
		_vis_notifier.name = "VisNotifier"
		_vis_notifier.rect = Rect2(-22.0, -18.0, 44.0, 30.0)
		_vis_notifier.screen_entered.connect(_on_screen_entered)
		_vis_notifier.screen_exited.connect(_on_screen_exited)
		add_child(_vis_notifier)
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
			if not EventsBus.ref.quest_updated.is_connected(_on_state_changed):
				EventsBus.ref.quest_updated.connect(_on_state_changed)
		_refresh_process_state()
		queue_redraw()

	func _exit_tree() -> void:
		if EventsBus.ref != null:
			if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)
			if EventsBus.ref.quest_updated.is_connected(_on_state_changed):
				EventsBus.ref.quest_updated.disconnect(_on_state_changed)

	func _on_screen_entered() -> void:
		_on_screen = true
		_refresh_process_state()
		queue_redraw()

	func _on_screen_exited() -> void:
		if DisplayServer.get_name() == "headless":
			_on_screen = true
			return
		_on_screen = false
		_refresh_process_state()

	func _on_quality_changed(_high: bool) -> void:
		_refresh_process_state()
		queue_redraw()

	func _on_state_changed() -> void:
		queue_redraw()

	func _refresh_process_state() -> void:
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		set_process(high and _on_screen)

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		if DisplayServer.get_name() != "headless" and _boot_frames < 2:
			_boot_frames += 1
			if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
				_on_screen = false
				_refresh_process_state()
				return
		_t = fmod(_t + delta, 3600.0)
		_redraw_accum += delta
		if _redraw_accum < REDRAW_STEP:
			return
		_redraw_accum = 0.0
		queue_redraw()

	func _draw() -> void:
		var is_clear: bool = WaterwaysBiomeKitSpawner._flag_on(MORGATH_CLEARED_FLAG)
		var pulse: float = 0.5 + 0.5 * sin(_t * (3.6 if is_clear else 2.0))
		var center: Vector2 = Vector2(0.0, 1.0)
		var rx: float = roundf((12.0 if is_clear else 10.0) + pulse * 2.0)
		var ry: float = roundf(rx * 0.42)
		if is_clear:
			ExplorationJuiceFx.draw_pixel_ellipse(self, center, rx, ry, Color(0.56, 0.94, 1.0, 0.28 + pulse * 0.14), 16)
			for i: int in 2:
				var p: float = fmod(_t * 0.55 + float(i) * 0.5, 1.0)
				var gx: float = roundf(-7.0 + p * 14.0)
				var gy: float = roundf(-2.0 + sin(p * TAU + float(i)) * 2.0)
				draw_rect(Rect2(gx, gy, 2.0, 1.0), Color(0.84, 0.98, 1.0, (1.0 - p) * 0.78))
		else:
			ExplorationJuiceFx.draw_pixel_ellipse(self, center, rx, ry, Color(0.38, 0.30, 0.36, 0.24 + pulse * 0.08), 16)
			var sx: float = roundf(sin(_t * 1.6) * 4.0)
			draw_rect(Rect2(sx, -1.0, 2.0, 1.0), Color(0.32, 0.25, 0.30, 0.52))


class WaterwayRitualAura extends Node2D:
	const REDRAW_STEP: float = 0.066

	var flag_name: String = ""
	var palette_kind: String = "sapphire"
	var _t: float = 0.0
	var _redraw_accum: float = 0.0
	var _on_screen: bool = true
	var _boot_frames: int = 0
	var _vis_notifier: VisibleOnScreenNotifier2D = null

	func _ready() -> void:
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		material = NightLightFx.unshaded_material()
		_vis_notifier = VisibleOnScreenNotifier2D.new()
		_vis_notifier.name = "VisNotifier"
		_vis_notifier.rect = Rect2(-24.0, -48.0, 48.0, 52.0)
		_vis_notifier.screen_entered.connect(_on_screen_entered)
		_vis_notifier.screen_exited.connect(_on_screen_exited)
		add_child(_vis_notifier)
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		_refresh_process_state()
		queue_redraw()

	func _exit_tree() -> void:
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)

	func _on_screen_entered() -> void:
		_on_screen = true
		_refresh_process_state()
		queue_redraw()

	func _on_screen_exited() -> void:
		if DisplayServer.get_name() == "headless":
			_on_screen = true
			return
		_on_screen = false
		_refresh_process_state()

	func _on_quality_changed(_high: bool) -> void:
		_refresh_process_state()
		queue_redraw()

	func _refresh_process_state() -> void:
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		set_process(high and _on_screen)

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		if DisplayServer.get_name() != "headless" and _boot_frames < 2:
			_boot_frames += 1
			if _boot_frames == 2 and _vis_notifier != null and not _vis_notifier.is_on_screen():
				_on_screen = false
				_refresh_process_state()
				return
		_t = fmod(_t + delta, 3600.0)
		_redraw_accum += delta
		if _redraw_accum < REDRAW_STEP:
			return
		_redraw_accum = 0.0
		queue_redraw()

	func _draw() -> void:
		var gs: GameStateStore = GameStateStore.ref
		var is_active: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (4.6 if is_active else 2.5))
		var r_outer: float = roundf((14.0 if is_active else 8.0) + pulse * 2.0)
		var center: Vector2 = Vector2(0.0, -22.0)
		var is_emerald: bool = (palette_kind == "emerald")
		var outer_col: Color = Color(0.26, 0.92, 0.58, (0.15 if is_active else 0.08) + pulse * 0.04) if is_emerald else Color(0.36, 0.82, 1.0, (0.16 if is_active else 0.09) + pulse * 0.04)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, r_outer, roundf(r_outer * 0.88), outer_col)
		if is_active:
			var core_col: Color = Color(0.72, 1.0, 0.80, 0.34 + pulse * 0.06) if is_emerald else Color(1.0, 0.94, 0.58, 0.34 + pulse * 0.06)
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 5.0 + roundf(pulse), 5.0, core_col)
			for i: int in 3:
				var p: float = fmod(_t * 0.60 + float(i) * 0.33, 1.0)
				var sx: float = roundf(sin(p * TAU + float(i) * 1.9) * 3.0)
				var sy: float = roundf(-24.0 - p * 8.0)
				var mote_c: Color = Color(0.64, 1.0, 0.78, (1.0 - p) * 0.86) if is_emerald else Color(0.82, 0.96, 1.0, (1.0 - p) * 0.86)
				draw_rect(Rect2(sx, sy, 1.0, 1.0), mote_c)


const REGION_ENTRIES: Dictionary = {
	&"lake": [
		{
			"id": "lake_lantern_east",
			"kind": "mirror_lantern",
			"pos": Vector2(1072.0, 520.0),
			"flag": "lake_lantern_east_lit",
			"title_key": "lake_poi_lantern_title",
		},
		{
			"id": "lake_lantern_north",
			"kind": "mirror_lantern",
			"pos": Vector2(690.0, 214.0),
			"flag": "lake_lantern_north_lit",
			"title_key": "lake_poi_lantern_title",
		},
		{
			"id": "lake_pilgrim_1",
			"kind": "lake_inspect",
			"pos": Vector2(360.0, 632.0),
			"lore_key": "lake_poi_pilgrim_1",
			"lore_fb": "Lentera batu penuntun perahu peziarah yang hendak menyeberang menuju pulau Kuil Penjaga Cahaya.",
			"state_flag": LAKE_BLESSED_FLAG,
			"post_key": "lake_poi_pilgrim_1_post",
			"post_fb": "Pantulan lentera safir di tepian kini menyatu tenang dengan pendar pulau Kuil Penjaga Cahaya.",
		},
		{
			"id": "lake_pilgrim_2",
			"kind": "lake_inspect",
			"pos": Vector2(820.0, 780.0),
			"lore_key": "lake_poi_pilgrim_2",
			"lore_fb": "Tugu lampu selatan tempat para penyintas Perang Akar dulu pertama kali menepi dan membasuh luka.",
			"note_key": "lake_poi_pilgrim_2_note",
			"note_fb": "Nenek Ratih kerap menyalakan sumbu di sini setiap mengenang malam enam belas tahun silam saat langit Desa Lumina berpendar biru-emas.",
		},
		{
			"id": "lake_pilgrim_3",
			"kind": "lake_inspect",
			"pos": Vector2(1140.0, 348.0),
			"lore_key": "lake_poi_pilgrim_3",
			"lore_fb": "Penanda dermaga timur laut tempat nelayan dan pendeta berbagi hasil tangkapan ikan gurami cermin.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "lake_poi_pilgrim_3_pre",
			"pre_fb": "Air danau di sisi hulu masih jernih, meski para nelayan khawatir arus keruh Rawa Senja merusak tangkapan di Sungai Senja.",
			"post_key": "lake_poi_pilgrim_3_post",
			"post_fb": "Dari danau jernih ini hingga Sungai Senja dan teluk Desa Pesisir, seluruh alirannya kembali tenang sejak racun Morgath lenyap.",
		},
	],
	&"river": [
		{
			"id": "river_trap_west",
			"kind": "fish_trap",
			"pos": Vector2(514.0, 632.0),
			"title_key": "river_poi_trap_title_v2",
			"title_fb": "Bubu Bambu Sungai Senja",
		},
		{
			"id": "river_trap_east",
			"kind": "fish_trap",
			"pos": Vector2(2041.0, 642.0),
			"title_key": "river_poi_trap_title_v2",
			"title_fb": "Bubu Bambu Sungai Senja",
		},
		{
			"id": "river_rack_west",
			"kind": "drying_rack",
			"pos": Vector2(465.0, 765.0),
			"lore_key": "river_poi_rack_1_v2",
			"lore_fb": "Rak kayu milik pemancing tepi Sungai Senja tempat tangkapan sungai dibersihkan lalu diasinkan dengan garam dari Desa Pesisir.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "river_poi_rack_1_pre",
			"pre_fb": "Papan jemurannya masih kosong; rembesan getah gelap dari Rawa Senja membuat arus keruh dan ikan enggan mendekati lubuk Pak Teguh.",
			"post_key": "river_poi_rack_1_post",
			"post_fb": "Air Sungai Senja kembali bening hingga bebatuan dasarnya terlihat jelas. Deretan ikan sungai segar kembali dijemur di rak kayu ini.",
		},
		{
			"id": "river_rack_mid",
			"kind": "drying_rack",
			"pos": Vector2(1332.0, 320.0),
			"lore_key": "river_poi_rack_2_v2",
			"lore_fb": "Jaring rami dan papan garam di tepi tengah Sungai Senja, penghubung aliran lelehan Puncak Beku menuju ladang Padang Angin hingga muara Desa Pesisir.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "river_poi_rack_2_pre",
			"pre_fb": "Jaringnya digulung kering di atas tiang karena lendir keruh dari arah Rawa Senja menyumbat bubu bambu para nelayan.",
			"post_key": "river_poi_rack_2_post",
			"post_fb": "Jaring rami kembali basah oleh air jernih dan sisik ikan perak. Arus hilir kini mengalir segar tanpa bau besi dingin.",
		},
		{
			"id": "river_rack_east",
			"kind": "drying_rack",
			"pos": Vector2(2102.0, 409.0),
			"lore_key": "river_poi_rack_3_v2",
			"lore_fb": "Tambatan perahu garam kiriman dermaga Nahkoda Pandu di Desa Pesisir sebelum menyusuri belokan Sungai Senja ke arah Rawa Senja.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "river_poi_rack_3_pre",
			"pre_fb": "Garis lumpur gelap menempel di kaki tambatan; perahu dari Desa Pesisir memilih menunggu selama racun Morgath masih mencemari arus.",
			"post_key": "river_poi_rack_3_post",
			"post_fb": "Lumpur hitam sudah tersapu arus bening. Perahu garam dari dermaga Desa Pesisir kembali merapat membawa ikan asap dan kabar Teluk Karang.",
		},
	],
	&"swamp": [
		{
			"id": "swamp_ward_west",
			"kind": "swamp_ward",
			"pos": Vector2(328.0, 419.0),
			"flag": "swamp_ward_west_purified",
			"title_key": "swamp_poi_ward_title",
		},
		{
			"id": "swamp_ward_east",
			"kind": "swamp_ward",
			"pos": Vector2(920.0, 528.0),
			"flag": "swamp_ward_east_purified",
			"title_key": "swamp_poi_ward_title",
		},
		{
			"id": "swamp_sunken_arch",
			"kind": "swamp_clue",
			"pos": Vector2(664.0, 680.0),
			"title_key": "swamp_poi_sunken_title",
		},
		{
			"id": "swamp_border_n",
			"kind": "swamp_inspect",
			"pos": Vector2(566.0, 200.0),
			"lore_key": "swamp_poi_border_1",
			"lore_fb": "Patok batu berlumut di mulut utara rawa yang memperingatkan pengelana akan kabut racun dan pijakan lumpur dalam.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "swamp_poi_border_1_pre",
			"pre_fb": "Dari celah ini kabut gelap Morgath merembes naik ke Sungai Senja, mengeruhkan air sampai ke hilir.",
			"post_key": "swamp_poi_border_1_post",
			"post_fb": "Kabut racun sudah menipis; aliran yang menyatu ke Sungai Senja dan turun menuju Desa Pesisir perlahan kembali jernih.",
		},
		{
			"id": "swamp_border_s",
			"kind": "swamp_inspect",
			"pos": Vector2(776.0, 780.0),
			"lore_key": "swamp_poi_border_2",
			"lore_fb": "Tugu batu tua dekat kediaman Pertapa Sura yang menjaga ketenangan batas selatan Rawa Senja.",
			"state_flag": MORGATH_CLEARED_FLAG,
			"pre_key": "swamp_poi_border_2_pre",
			"pre_fb": "Lumut di sisi selatan batunya menghitam menahan rembesan sihir terlarang yang terbawa menuju jalur Desa Pesisir.",
			"post_key": "swamp_poi_border_2_post",
			"post_fb": "Tunas lumut hijau mulai tumbuh lagi di sela batu; Pertapa Sura berkata air yang mengalir ke teluk Desa Pesisir sudah pulih.",
		},
	],
	&"road": [
		{
			"id": "road_imperial_edict",
			"kind": "road_clue",
			"pos": Vector2(360.0, 1340.0),
			"title_key": "road_poi_edict_title",
		},
		{
			"id": "road_pillar_south",
			"kind": "road_pillar",
			"pos": Vector2(540.0, 1680.0),
			"lore_key": "road_poi_pillar_1",
			"lore_fb": "Tonggak batu selatan Jalan Raya Lama berpita merah-emas yang menandai simpang menuju Danau Cermin dan Desa Lumina.",
			"note_key": "road_poi_pillar_1_note",
			"note_fb": "Di sisi barat dan timurnya tertera arah lama menuju lumbung Desa Pertanian serta kebun berundak Desa Rempah.",
		},
		{
			"id": "road_pillar_mid",
			"kind": "road_pillar",
			"pos": Vector2(339.0, 832.0),
			"lore_key": "road_poi_pillar_2",
			"lore_fb": "Tonggak tengah koridor kafilah tempat kereta dagang biasa memeriksa roda sebelum menanjak ke utara.",
			"note_key": "road_poi_pillar_2_note",
			"note_fb": "Bekas roda karung gandum Desa Pertanian kerap berhenti di sini sebelum menimbang jatah pajak menuju Kota Lumina.",
		},
		{
			"id": "road_pillar_north",
			"kind": "road_pillar",
			"pos": Vector2(540.0, 340.0),
			"lore_key": "road_poi_pillar_3",
			"lore_fb": "Tonggak kehormatan utara yang menandakan pengelana sudah dekat dengan benteng Gerbang Seribu Lentera.",
			"note_key": "road_poi_pillar_3_note",
			"note_fb": "Selepas tonggak ini, surat muatan setiap gerobak diperiksa ketat oleh regu Kapten Bratasena di Gerbang Kota Lumina.",
		},
	],
}


static func attach_to_region(target: Node2D, rid: StringName) -> int:
	if target == null or not REGION_ENTRIES.has(rid):
		return 0
	var spawned: int = 0
	var entries: Array = REGION_ENTRIES[rid] as Array
	for spec_v: Variant in entries:
		var spec: Dictionary = spec_v as Dictionary
		var sid: String = str(spec["id"])
		var nname: String = "WaterKit_%s" % sid
		if target.get_node_or_null(nname) != null:
			continue
		var node: StaticBody2D = _build_prop_node(nname, spec)
		if node != null:
			target.add_child(node)
			spawned += 1
	return spawned


static func _build_prop_node(nname: String, spec: Dictionary) -> StaticBody2D:
	var kind: String = str(spec["kind"])
	var sid: String = str(spec["id"])
	var body: StaticBody2D = StaticBody2D.new()
	body.name = nname
	body.position = spec["pos"] as Vector2
	body.collision_layer = 1
	body.collision_mask = 0

	var spr: Sprite2D = Sprite2D.new()
	spr.name = "Sprite"
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST

	var ia: WorldPropInteractable = WorldPropInteractable.new()
	ia.name = "EnvInteractable"

	match kind:
		"mirror_lantern":
			spr.texture = TEX_MIRROR_LANTERN
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			var aura_l: WaterwayRitualAura = WaterwayRitualAura.new()
			aura_l.name = "WaterwayRitualAura"
			aura_l.flag_name = str(spec.get("flag", ""))
			aura_l.palette_kind = "sapphire"
			body.add_child(aura_l)
			ia.configure(
				"mirror_lantern",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"lake_inspect":
			spr.texture = TEX_MIRROR_LANTERN
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("lake_poi_pilgrim_title"),
				_compose_lore(spec),
				23.0
			)
		"fish_trap":
			spr.texture = TEX_FISH_TRAP
			spr.offset = Vector2(0.0, -9.0)
			_add_rect_col(body, Vector2(20.0, 9.0), Vector2(0.0, -2.0))
			var ripple: FishTrapClarityAura = FishTrapClarityAura.new()
			ripple.name = "FishTrapClarityAura"
			body.add_child(ripple)
			ia.configure(
				"fish_trap",
				sid,
				_txt(str(spec.get("title_key", "")), str(spec.get("title_fb", "Bubu Bambu Sungai Senja"))),
				"",
				25.0
			)
		"drying_rack":
			spr.texture = TEX_DRYING_RACK
			spr.offset = Vector2(0.0, -13.0)
			_add_rect_col(body, Vector2(24.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				_txt("river_poi_rack_title_v2", "Rak Jemuran Ikan & Garam Pesisir"),
				_compose_lore(spec),
				25.0
			)
		"swamp_ward":
			spr.texture = TEX_SWAMP_WARD
			spr.offset = Vector2(0.0, -17.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			var aura_s: WaterwayRitualAura = WaterwayRitualAura.new()
			aura_s.name = "WaterwayRitualAura"
			aura_s.flag_name = str(spec.get("flag", ""))
			aura_s.palette_kind = "emerald"
			body.add_child(aura_s)
			ia.configure(
				"swamp_ward",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"swamp_clue":
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			spr.modulate = Color(0.78, 0.88, 0.82, 1.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		"swamp_inspect":
			spr.texture = TEX_SWAMP_WARD
			spr.offset = Vector2(0.0, -17.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("swamp_poi_border_title"),
				_compose_lore(spec),
				23.0
			)
		"road_clue":
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		_:
			spr.texture = TEX_AUREL_PILLAR
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(16.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("road_poi_pillar_title"),
				_compose_lore(spec),
				24.0
			)

	body.add_child(spr)
	body.add_child(ia)
	_attach_state_sync(body, ia, spec)
	return body


static func _attach_state_sync(body: StaticBody2D, ia: WorldPropInteractable, lore_spec: Dictionary) -> void:
	if ia.env_kind != "inspect" or not lore_spec.has("state_flag"):
		return
	var sync: LoreStateSync = LoreStateSync.new()
	sync.name = "LoreStateSync"
	sync.spec = lore_spec
	sync.target = ia
	body.add_child(sync)


## Teks dari lumina.csv; bila kunci belum terdaftar (translate mengembalikan kunci), pakai teks kanonik.
static func _txt(key: String, fallback: String) -> String:
	if key.is_empty():
		return fallback
	var t: String = str(TranslationServer.translate(key))
	if t.is_empty() or t == key:
		return fallback
	return t


static func _flag_on(flag_name: String) -> bool:
	if flag_name.is_empty():
		return false
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	if flag_name == MORGATH_CLEARED_FLAG:
		return bool(gs.flags.get("boss_witch", false)) or bool(gs.flags.get("boss_morgath", false))
	return bool(gs.flags.get(flag_name, false))


## Susun teks pemeriksaan: teks dasar + kalimat keadaan (sebelum/sesudah `state_flag`) + catatan tetap.
static func _compose_lore(spec: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var base: String = _txt(str(spec.get("lore_key", "")), str(spec.get("lore_fb", "")))
	if not base.is_empty():
		parts.append(base)
	var state_flag: String = str(spec.get("state_flag", ""))
	if not state_flag.is_empty():
		var extra: String = _txt(str(spec.get("post_key", "")), str(spec.get("post_fb", ""))) if _flag_on(state_flag) else _txt(str(spec.get("pre_key", "")), str(spec.get("pre_fb", "")))
		if not extra.is_empty():
			parts.append(extra)
	var note: String = _txt(str(spec.get("note_key", "")), str(spec.get("note_fb", "")))
	if not note.is_empty():
		parts.append(note)
	return _sanitize(" ".join(parts).strip_edges())


static func _sanitize(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func _add_rect_col(body: StaticBody2D, sz: Vector2, off: Vector2) -> void:
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = sz
	cs.shape = sh
	cs.position = off
	body.add_child(cs)

class_name ContinentBiomeWildlife
extends Node2D
## Satwa liar khas bioma (AmbientAnimal + serangga/kupu-kupu/capung/kunang-kunang mikro)
## serta 10 titik eksplorasi alami (Micro-POI interaktif ReadableProp + bangku/prop)
## di alam terbuka Benua Lumina. Di-stream ringan di sekitar pemain.

const ANIMAL_SCENE: PackedScene = preload("res://systems/world/ambient_animal.tscn")
const SEAT_SCRIPT: Script = preload("res://systems/world/seat_interactable.gd")
const FONT: Font = preload("res://assets/art/ui/lumina_pixel.fnt")

const CELL_SIZE: int = 768
const CELL_RADIUS: int = 1
const POI_SPAWN_DIST: float = 880.0
const POI_REMOVE_DIST: float = 1180.0
const MASK: int = 0xffffffff

## Spesies AmbientAnimal (8-arah, bisa dielus [E]) khas tiap bioma alami.
const BIOME_ANIMALS: Dictionary = {
	&"grassland": ["rabbit", "deer"],
	&"flower_meadow": ["rabbit", "deer"],
	&"woodland": ["squirrel", "deer", "owl"],
	&"autumn_woods": ["squirrel", "deer"],
	&"pine_highlands": ["deer", "owl"],
	&"golden_steppe": ["deer", "rabbit"],
	&"river_valley": ["duck", "deer"],
	&"wetland": ["duck", "owl"],
	&"coastal": ["duck", "rabbit"],
}

## 10 Micro-POI eksplorasi alami khas bioma (terpisah dari 22 site utama benua_design.json).
const BIOME_MICRO_POIS: Array[Dictionary] = [
	{
		"id": "autumn_marker",
		"biome": &"autumn_woods",
		"name": "Batu Penanda Musim Gugur",
		"pos": Vector2(24800.0, 11800.0),
		"verb": "Amati",
		"inspect_prop": "props/prop_runestone.png",
		"inspect_col": Vector2(14.0, 8.0),
		"animal": "squirrel",
		"props": [
			{"f": "props/benchWood.png", "at": Vector2(-42.0, 14.0), "col": Vector2(28.0, 10.0), "seat": true},
			{"f": "props/farm/wood_log.png", "at": Vector2(44.0, 22.0), "col": Vector2(20.0, 8.0)},
		],
		"nature": [
			{"k": "bush_autumn", "at": Vector2(-56.0, -18.0)},
			{"k": "bush_autumn", "at": Vector2(54.0, -14.0)},
			{"k": "clutter_autumn_leaves", "at": Vector2(-14.0, 32.0)},
			{"k": "clutter_autumn_leaves", "at": Vector2(26.0, 12.0)},
		],
		"lines": [
			"Batu penunjuk arah tua di koridor utara Hutan Gugur ini selalu tertutup lapisan daun maple amber dan emas setiap angin barat bertiup.",
			"Pada sisinya terukir panah menuju Reruntuhan Kota Kuno Aurel dan jalur lurus ke Ibu Kota Kerajaan agar kusir tidak salah belok di bawah kanopi gugur.",
			"Tupai hutan sering menyembunyikan biji pohon di celah bawah bangku kayu yang disediakan para pengelana.",
		],
	},
	{
		"id": "autumn_camp",
		"biome": &"autumn_woods",
		"name": "Perapian Pemetik Daun",
		"pos": Vector2(22900.0, 34400.0),
		"verb": "Periksa",
		"inspect_prop": "props/prop_signpost.png",
		"inspect_col": Vector2(12.0, 6.0),
		"animal": "deer",
		"props": [
			{"f": "props/prop_woodpile.png", "at": Vector2(-40.0, -8.0), "col": Vector2(22.0, 10.0)},
			{"f": "props/prop_crate_small.png", "at": Vector2(42.0, 10.0), "col": Vector2(16.0, 10.0)},
			{"f": "props/farm/wood_log.png", "at": Vector2(0.0, 34.0), "col": Vector2(22.0, 8.0)},
		],
		"nature": [
			{"k": "bush_autumn", "at": Vector2(56.0, -20.0)},
			{"k": "clutter_autumn_leaves", "at": Vector2(-24.0, 24.0)},
			{"k": "clutter_autumn_leaves", "at": Vector2(28.0, 26.0)},
		],
		"lines": [
			"Bekas perkemahan kecil di bukit gugur selatan ini dipakai warga Desa Lumina dan peramu Desa Rempah saat mengumpulkan daun teh merah dan kulit kayu manis.",
			"Aroma kayu maple kering masih tercium samar di dekat tumpukan kayu bakar yang disusun rapi agar tidak basah oleh embun malam.",
			"Pada papan kayu tertulis pesan sederhana: 'Sisakan ranting kering untuk pejalan berikutnya.'",
		],
	},
	{
		"id": "pine_cairn",
		"biome": &"pine_highlands",
		"name": "Batu Pengintai Pinus",
		"pos": Vector2(18200.0, 9400.0),
		"verb": "Amati",
		"inspect_prop": "props/prop_runestone.png",
		"inspect_col": Vector2(14.0, 8.0),
		"animal": "owl",
		"props": [
			{"f": "props/prop_woodpile.png", "at": Vector2(-44.0, 12.0), "col": Vector2(22.0, 10.0)},
		],
		"nature": [
			{"k": "rock_highland_granite", "at": Vector2(44.0, -10.0)},
			{"k": "bush_pine_shrub", "at": Vector2(-50.0, -18.0)},
			{"k": "bush_pine_shrub", "at": Vector2(52.0, 24.0)},
			{"k": "grass_flower_meadow_blue", "at": Vector2(-18.0, 30.0)},
		],
		"lines": [
			"Susunan batu granit dan tugu penanda ini menandai puncak landai Perbukitan Hulu Pinus tempat udara mulai terasa sejuk dan beraroma getah cemara.",
			"Desau angin yang menembus barisan jarum pinus membantu para pengintai mendengar langkah dari kejauhan.",
			"Di sekitar bongkahan granit tumbuh bunga gunung biru kecil yang hanya mekar di tanah berbatu sejuk.",
		],
	},
	{
		"id": "pine_overlook",
		"biome": &"pine_highlands",
		"name": "Batu Pandang Tebing Timur",
		"pos": Vector2(45400.0, 14200.0),
		"verb": "Amati",
		"inspect_prop": "props/prop_signpost.png",
		"inspect_col": Vector2(12.0, 6.0),
		"animal": "deer",
		"props": [
			{"f": "props/benchWood.png", "at": Vector2(-42.0, 14.0), "col": Vector2(28.0, 10.0), "seat": true},
			{"f": "props/lake_mirror_lantern.png", "at": Vector2(42.0, 8.0), "col": Vector2(12.0, 8.0)},
		],
		"nature": [
			{"k": "rock_highland_granite", "at": Vector2(54.0, -16.0)},
			{"k": "bush_pine_shrub", "at": Vector2(-56.0, -14.0)},
			{"k": "rock_grassy_crag", "at": Vector2(-14.0, -34.0)},
		],
		"lines": [
			"Dari pelataran granit di Dataran Tinggi Pinus timur ini, angin pegunungan beradu dengan semilir asin dari laut timur.",
			"Lentera batu kecil di pinggir bangku dinyalakan pengintai Ibu Kota agar utusan yang turun menuju Sabana Timur tidak kehilangan arah saat berkabut.",
			"Kawanan rusa pegunungan kerap terlihat merumput tenang di antara semak juniper setiap pagi.",
		],
	},
	{
		"id": "steppe_windpost",
		"biome": &"golden_steppe",
		"name": "Pos Angin Gembala Sabana",
		"pos": Vector2(38800.0, 21200.0),
		"verb": "Periksa",
		"inspect_prop": "props/meadow_wind_chime.png",
		"inspect_col": Vector2(12.0, 8.0),
		"animal": "rabbit",
		"props": [
			{"f": "props/meadow_hay_bale.png", "at": Vector2(-42.0, 14.0), "col": Vector2(22.0, 12.0)},
			{"f": "props/prop_house_arka_barrel.png", "at": Vector2(42.0, 16.0), "col": Vector2(14.0, 10.0)},
		],
		"nature": [
			{"k": "grass_tall_steppe_gold", "at": Vector2(-56.0, -12.0)},
			{"k": "grass_tall_steppe_gold", "at": Vector2(54.0, -16.0)},
			{"k": "rock_dry_layered", "at": Vector2(12.0, -34.0)},
		],
		"lines": [
			"Lonceng angin kayu di tengah Sabana Keemasan ini dipasang para gembala Desa Ternak untuk membaca arah dan kekuatan angin muson.",
			"Saat angin timur berhembus kencang, lautan alang-alang emas bergelombang seperti ombak dan bunyi lonceng terdengar hingga pinggir jalan kafilah.",
			"Ikatan jerami kering di dekat tong air menjadi tempat singgah sementara bagi kuda beban yang melintas jauh.",
		],
	},
	{
		"id": "steppe_oak_rest",
		"biome": &"golden_steppe",
		"name": "Teduhan Ek Kafilah",
		"pos": Vector2(48400.0, 22600.0),
		"verb": "Amati",
		"inspect_prop": "props/prop_signpost.png",
		"inspect_col": Vector2(12.0, 6.0),
		"animal": "deer",
		"props": [
			{"f": "props/benchWood.png", "at": Vector2(-40.0, 16.0), "col": Vector2(28.0, 10.0), "seat": true},
			{"f": "props/prop_crate_small.png", "at": Vector2(42.0, 14.0), "col": Vector2(16.0, 10.0)},
		],
		"nature": [
			{"k": "bush_dry_scrub", "at": Vector2(56.0, -12.0)},
			{"k": "grass_tall_steppe_gold", "at": Vector2(-54.0, -18.0)},
			{"k": "rock_dry_layered", "at": Vector2(-20.0, -32.0)},
		],
		"lines": [
			"Tempat istirahat rindang di sabana timur ini menghadap langsung ke arah Tanjung Mercusuar yang jauh di tepi samudra.",
			"Kusir kafilah biasa berhenti sejenak di bawah tajuk pohon ek payung untuk memberi minum ternak sebelum melanjutkan perjalanan.",
			"Pada papan kayu tertulis taksiran waktu tempuh setengah hari berjalan kaki menuju Mercusuar Tua.",
		],
	},
	{
		"id": "meadow_apiary",
		"biome": &"flower_meadow",
		"name": "Lereng Herba & Kupu-Kupu",
		"pos": Vector2(15800.0, 15400.0),
		"verb": "Amati",
		"inspect_prop": "props/prop_signpost.png",
		"inspect_col": Vector2(12.0, 6.0),
		"animal": "rabbit",
		"props": [
			{"f": "props/prop_house_arka_barrel.png", "at": Vector2(-38.0, 10.0), "col": Vector2(14.0, 10.0)},
			{"f": "props/prop_house_arka_flowerpot.png", "at": Vector2(36.0, 12.0), "col": Vector2(12.0, 8.0)},
			{"f": "props/benchWood.png", "at": Vector2(0.0, 36.0), "col": Vector2(28.0, 10.0), "seat": true},
		],
		"nature": [
			{"k": "grass_flower_meadow_blue", "at": Vector2(-52.0, -10.0)},
			{"k": "grass_flower_meadow_pink", "at": Vector2(48.0, -14.0)},
			{"k": "bush_flower_spring", "at": Vector2(16.0, -34.0)},
			{"k": "grass_flower_meadow_pink", "at": Vector2(-26.0, 26.0)},
		],
		"lines": [
			"Hamparan Padang Bunga di tenggara Desa Rempah ini penuh bunga biru langit, kelopak merah muda, dan semanggi manis yang disukai kupu-kupu serta lebah madu.",
			"Tong kayu beraroma madu liar di sisi bangku dirawat warga sebagai penanda lereng panen herba bergilir milik Nimas.",
			"Udara di lereng ini paling harum pada pagi hari saat embun masih menempel di kelopak bunga.",
		],
	},
	{
		"id": "woodland_hollow",
		"biome": &"woodland",
		"name": "Tunggul Lumut Rimba Tua",
		"pos": Vector2(-1200.0, 34800.0),
		"verb": "Periksa",
		"inspect_prop": "props/prop_signpost.png",
		"inspect_col": Vector2(12.0, 6.0),
		"animal": "squirrel",
		"props": [
			{"f": "props/farm/wood_log.png", "at": Vector2(-38.0, 16.0), "col": Vector2(22.0, 8.0)},
			{"f": "props/prop_woodpile.png", "at": Vector2(42.0, 12.0), "col": Vector2(22.0, 10.0)},
		],
		"nature": [
			{"k": "rock_moss_big", "at": Vector2(0.0, -34.0)},
			{"k": "bush_fern_cluster", "at": Vector2(-52.0, -12.0)},
			{"k": "bush_fern_cluster", "at": Vector2(54.0, -16.0)},
			{"k": "clutter_fallen_leaves", "at": Vector2(18.0, 28.0)},
		],
		"lines": [
			"Di relung teduh Rimba Hutan Lebat barat daya ini, batang pohon tua tumbang sudah sepenuhnya diselimuti lumut hijau tebal dan rumpun pakis.",
			"Pemburu berpengalaman menandai batang lumut sebagai patokan arah karena sisi terlembap selalu menghadap ke inti rimba.",
			"Bila berdiri diam sejenak, suara tupai berlarian di dahan tinggi dan kepakan burung hantu terdengar sangat jelas.",
		],
	},
	{
		"id": "river_spring",
		"biome": &"river_valley",
		"name": "Batu Pijakan Mata Air",
		"pos": Vector2(24600.0, 26500.0),
		"verb": "Amati",
		"inspect_prop": "props/river_fish_trap.png",
		"inspect_col": Vector2(18.0, 10.0),
		"animal": "duck",
		"props": [
			{"f": "props/benchWood.png", "at": Vector2(-42.0, 14.0), "col": Vector2(28.0, 10.0), "seat": true},
			{"f": "props/prop_house_arka_barrel.png", "at": Vector2(44.0, 14.0), "col": Vector2(14.0, 10.0)},
		],
		"nature": [
			{"k": "rock_river", "at": Vector2(48.0, -14.0)},
			{"k": "reed_cattail", "at": Vector2(-52.0, -16.0)},
			{"k": "grass_flower_meadow_blue", "at": Vector2(18.0, 28.0)},
		],
		"lines": [
			"Bantaran subur di pertemuan anak sungai utara dan Sungai Senja ini dipenuhi batu sungai licin, semanggi zamrud, dan rumpun gelagah.",
			"Bubu anyaman bambu warga diletakkan di tepian tenang tempat ikan sungai berkumpul setiap air pasang pagi.",
			"Capung biru dan bebek liar kerap bermain di atas rumput lembap yang memagari arus jernih ini.",
		],
	},
	{
		"id": "wetland_boardwalk",
		"biome": &"wetland",
		"name": "Papan Pijak Lumut Rawa",
		"pos": Vector2(41200.0, 29800.0),
		"verb": "Periksa",
		"inspect_prop": "props/swamp_ward_totem.png",
		"inspect_col": Vector2(14.0, 8.0),
		"animal": "duck",
		"props": [
			{"f": "props/farm/wood_log.png", "at": Vector2(-38.0, 16.0), "col": Vector2(22.0, 8.0)},
			{"f": "props/prop_crate_small.png", "at": Vector2(40.0, 14.0), "col": Vector2(16.0, 10.0)},
		],
		"nature": [
			{"k": "bush_swamp_moss", "at": Vector2(-50.0, -14.0)},
			{"k": "reed_cattail_swamp", "at": Vector2(52.0, -16.0)},
			{"k": "rock_swamp_sunken", "at": Vector2(12.0, -34.0)},
		],
		"lines": [
			"Tonggak kayu berukir penanda pijakan ini dipasang pencari ikan rawa agar pelintas tahu jalur tanah keras di antara gambut lembap Delta Timur.",
			"Menjelang senja, kawanan kunang-kunang rawa menyala lembut di atas alang-alang, menjadi pelita alami sebelum kabut malam turun.",
			"Di dalam peti kecil biasanya tersimpan garam kasar dan obor cadangan untuk berjaga-jaga.",
		],
	},
]


## Kawanan satwa mikro terbang ringan per sel bioma (kupu-kupu, capung, kunang-kunang biru rimba, camar jauh).
class BiomeCritterSwarm extends Node2D:
	const CULL_DIST_SQ: float = 176400.0 # 420.0 * 420.0
	const WETLAND_DAY_DRAGONFLY_COLS: Array[Color] = [
		Color(0.36, 0.84, 0.78, 0.96),
		Color(0.46, 0.88, 0.94, 0.96),
	]

	var biome: StringName = &"grassland"
	var _critters: Array[Dictionary] = []
	var _time: float = 0.0
	var _redraw_acc: float = 0.0
	var _entry_fade: float = 0.0
	var _kind: StringName = &"butterfly"
	var _lead_light: PointLight2D = null
	var _blue_dots: Array[Node2D] = []
	var _had_draw: bool = false
	var _last_night_lit: bool = false

	static func _get_shared_blue_mat() -> CanvasItemMaterial:
		return NightLightFx.additive_light_material()

	func setup(p_biome: StringName, seed_val: int) -> void:
		biome = p_biome
		z_index = 0 if biome == &"woodland" else 9
		y_sort_enabled = (biome == &"woodland")
		var rng: RandomNumberGenerator = RandomNumberGenerator.new()
		rng.seed = seed_val
		var count: int = 5
		var palette: Array[Color] = [Color(0.98, 0.94, 0.72), Color(0.96, 0.80, 0.44)]
		var mat_b: CanvasItemMaterial = null
		match biome:
			&"flower_meadow":
				_kind = &"butterfly"
				count = 7
				palette = [Color(0.46, 0.76, 0.98), Color(0.98, 0.62, 0.78), Color(0.99, 0.96, 0.86), Color(0.98, 0.84, 0.36)]
			&"autumn_woods":
				_kind = &"butterfly"
				count = 5
				palette = [Color(0.95, 0.62, 0.24), Color(0.96, 0.82, 0.34), Color(0.86, 0.42, 0.24)]
			&"river_valley":
				_kind = &"dragonfly"
				count = 6
				palette = [Color(0.36, 0.80, 0.94), Color(0.48, 0.90, 0.78), Color(0.66, 0.86, 0.98)]
			&"wetland":
				_kind = &"firefly"
				count = 7
				palette = [Color(0.82, 0.98, 0.48), Color(0.68, 0.94, 0.56)]
			&"woodland":
				# Kunang-kunang biru ikut YSort di sela & belakang pohon rimba (z_index = 0)
				_kind = &"blue_firefly"
				count = 5
				palette = [Color(0.24, 0.68, 1.0), Color(0.38, 0.86, 1.0), Color(0.46, 0.62, 1.0)]
				mat_b = _get_shared_blue_mat()
				var lt: PointLight2D = PointLight2D.new()
				lt.name = "WoodlandBlueLight"
				lt.texture = DeepwoodAtmosphere.get_blue_light_texture()
				lt.blend_mode = Light2D.BLEND_MODE_ADD
				lt.color = Color(0.28, 0.76, 1.0, 1.0)
				lt.texture_scale = 0.36
				lt.energy = 0.0
				lt.enabled = false
				add_child(lt)
				_lead_light = lt
			&"pine_highlands":
				_kind = &"butterfly"
				count = 4
				palette = [Color(0.82, 0.92, 0.96), Color(0.64, 0.84, 0.76)]
			&"coastal":
				_kind = &"gull"
				count = 4
				palette = [Color(0.96, 0.98, 1.0), Color(0.84, 0.90, 0.94)]
			_:
				_kind = &"butterfly"
				count = 4
				palette = [Color(0.98, 0.94, 0.72), Color(0.98, 0.96, 0.90), Color(0.92, 0.82, 0.44)]

		_critters.clear()
		_blue_dots.clear()
		for i: int in count:
			var period: float = rng.randf_range(8.0, 14.0)
			var on_dur: float = rng.randf_range(2.6, 4.2)
			var spread_x: float = 150.0 if _kind == &"blue_firefly" else 92.0
			var spread_y: float = 110.0 if _kind == &"blue_firefly" else 64.0
			var alt_v: float = rng.randf_range(12.0, 24.0)
			var col_v: Color = palette[i % palette.size()]
			var base_v: Vector2 = Vector2(rng.randf_range(-spread_x, spread_x), rng.randf_range(-spread_y, spread_y))
			var ph_v: float = rng.randf_range(0.0, TAU)
			if _kind == &"blue_firefly":
				ph_v = rng.randf_range(0.25 * on_dur, 0.75 * on_dur) if i == 0 else rng.randf_range(0.0, period)
			_critters.append({
				"base": base_v,
				"alt": alt_v,
				"rx": rng.randf_range(16.0, 42.0),
				"ry": rng.randf_range(10.0, 26.0),
				"sp": rng.randf_range(0.35 if _kind == &"blue_firefly" else 0.7, 0.85 if _kind == &"blue_firefly" else 1.7),
				"ph": ph_v,
				"period": period,
				"on_dur": on_dur,
				"flap": rng.randf_range(7.0, 12.0),
				"col": col_v,
				"perch_period": rng.randf_range(6.8, 10.8),
				"perch_dur": rng.randf_range(2.2, 3.8),
				"scare_t": 0.0,
				"scare_dir": Vector2.ZERO,
				"scare_origin": base_v,
			})
			if _kind == &"blue_firefly":
				var dot: DeepwoodAtmosphere._BlueFireflyNode = DeepwoodAtmosphere._BlueFireflyNode.new()
				dot.name = "BlueDot_%d" % i
				dot.z_index = 0
				dot.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
				dot.material = mat_b
				dot.alt_y = alt_v
				dot.halo_col = col_v
				dot.core_col = Color(0.90, 0.98, 1.0, 1.0)
				dot.visible = false
				dot.set_process(false)
				add_child(dot)
				_blue_dots.append(dot)
		_sync_critter_material()
		apply_visual_quality(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)

	func _is_wetland_firefly_mode(diu_a: float, noc_a: float) -> bool:
		if biome == &"wetland" and (_kind == &"firefly" or _kind == &"dragonfly"):
			return noc_a > 0.04 and noc_a >= diu_a
		return _kind == &"firefly" and noc_a > 0.04

	func _sync_critter_material() -> void:
		if _kind == &"blue_firefly":
			return
		if biome != &"wetland" and _kind != &"firefly":
			if material != null:
				material = null
			return
		var hour_m: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
		var rain_m: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
		var diu_m: float = WorldMicroclimate.diurnal_critter_alpha(hour_m, rain_m)
		var noc_m: float = WorldMicroclimate.nocturnal_critter_alpha(hour_m, rain_m)
		var target_mat: CanvasItemMaterial = NightLightFx.unshaded_material() if _is_wetland_firefly_mode(diu_m, noc_m) else null
		if material != target_mat:
			material = target_mat

	func apply_visual_quality(high: bool) -> void:
		if not high:
			visible = false
			set_process(false)
			if _lead_light != null and is_instance_valid(_lead_light):
				_lead_light.enabled = false
			for d: Node2D in _blue_dots:
				if is_instance_valid(d):
					d.visible = false
			for it: Dictionary in _critters:
				it["scare_t"] = 0.0
			if _had_draw:
				_had_draw = false
				queue_redraw()
			return
		set_process(true)
		_redraw_acc = 0.06

	func _is_within_cull_dist() -> bool:
		var vp: Viewport = get_viewport()
		var cam: Camera2D = vp.get_camera_2d() if vp != null else null
		if cam != null:
			return global_position.distance_squared_to(cam.get_screen_center_position()) < CULL_DIST_SQ
		var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
		if pl != null and is_instance_valid(pl):
			return global_position.distance_squared_to(pl.global_position) < CULL_DIST_SQ
		return true

	func _normal_butterfly_pos(it: Dictionary, t: float) -> Vector2:
		var base: Vector2 = it["base"] as Vector2
		var p_per: float = float(it.get("perch_period", 8.5))
		var p_dur: float = float(it.get("perch_dur", 2.8))
		var ph: float = float(it["ph"])
		if fposmod(t + ph, p_per) < p_dur:
			return base
		var ang: float = t * float(it["sp"]) + ph
		return Vector2(
			base.x + cos(ang) * float(it["rx"]),
			base.y + sin(ang * 1.35 + 0.5) * float(it["ry"])
		)

	func _blue_cycle_glow(it: Dictionary, t: float) -> float:
		var period: float = float(it["period"])
		var on_dur: float = float(it["on_dur"])
		var ph: float = float(it["ph"])
		var ct: float = fposmod(t + ph, period)
		if ct >= on_dur:
			return 0.0
		var env: float = sin((ct / on_dur) * PI)
		return env * env

	func _sleep_visuals() -> void:
		if visible:
			visible = false
		if _lead_light != null and is_instance_valid(_lead_light) and _lead_light.enabled:
			_lead_light.enabled = false
		for d: Node2D in _blue_dots:
			if is_instance_valid(d) and d.visible:
				d.visible = false

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		if not high:
			apply_visual_quality(false)
			return
		var dt: float = minf(delta, 0.05)
		_sync_critter_material()
		var raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.get_rain_intensity() > 0.35
		var in_range: bool = _is_within_cull_dist()
		var active: bool = (not raining) and in_range
		if not active:
			_sleep_visuals()
			return
		if not visible:
			visible = true
		_time = fmod(_time + dt, 3600.0)
		if _entry_fade < 1.0:
			_entry_fade = minf(1.0, _entry_fade + dt / 2.6)
		if _kind == &"blue_firefly":
			var h_chk: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
			var want_lit: bool = NightLightFx.night_factor(h_chk) >= 0.15
			if want_lit != _last_night_lit:
				_last_night_lit = want_lit
				_redraw_acc = maxf(_redraw_acc, 0.06)
		_redraw_acc += dt
		if _redraw_acc >= 0.06:
			var step_dt: float = _redraw_acc
			_redraw_acc = 0.0
			if _kind == &"blue_firefly":
				var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
				var nk: float = NightLightFx.night_factor(hour)
				_last_night_lit = nk >= 0.15
				var lum_b: float = lerpf(0.58, 1.0, nk) * _entry_fade
				var best_g: float = 0.0
				var best_fly_pos: Vector2 = Vector2.ZERO
				for i: int in _critters.size():
					var it: Dictionary = _critters[i]
					var dot: DeepwoodAtmosphere._BlueFireflyNode = _blue_dots[i] as DeepwoodAtmosphere._BlueFireflyNode if i < _blue_dots.size() else null
					var g: float = _blue_cycle_glow(it, _time)
					if g < 0.04:
						if dot != null and is_instance_valid(dot) and dot.visible:
							dot.visible = false
						continue
					var base: Vector2 = it["base"] as Vector2
					var ang: float = _time * float(it["sp"]) + float(it["ph"])
					var ground_p: Vector2 = Vector2(
						roundf(base.x + cos(ang) * float(it["rx"])),
						roundf(base.y + sin(ang * 1.35 + 0.5) * float(it["ry"]))
					)
					var alt_cur: float = float(it["alt"]) + sin(_time * 1.3 + float(it["ph"])) * 2.5
					var ab: float = g * lum_b
					if dot != null and is_instance_valid(dot):
						if ab < 0.05:
							if dot.visible:
								dot.visible = false
						else:
							dot.position = ground_p
							dot.alt_y = alt_cur
							dot.glow_alpha = ab
							dot.visible = true
							dot.queue_redraw()
					if g > best_g:
						best_g = g
						best_fly_pos = Vector2(ground_p.x, ground_p.y - alt_cur)
				if _lead_light != null and is_instance_valid(_lead_light):
					if nk < 0.15:
						_lead_light.energy = 0.0
						_lead_light.enabled = false
					elif best_g > 0.06:
						var night_k: float = clampf((nk - 0.15) / 0.85, 0.0, 1.0)
						var fade_k: float = maxf(0.25, _entry_fade)
						_lead_light.position = best_fly_pos
						_lead_light.energy = lerpf(0.14, 0.54, night_k) * best_g * fade_k
						_lead_light.texture_scale = lerpf(0.32, 0.44, night_k)
						_lead_light.enabled = _lead_light.energy > 0.02
					else:
						_lead_light.energy = 0.0
						_lead_light.enabled = false
			else:
				var hour_c: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
				var rain_c: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
				var diu_a: float = WorldMicroclimate.diurnal_critter_alpha(hour_c, rain_c)
				var noc_a: float = WorldMicroclimate.nocturnal_critter_alpha(hour_c, rain_c)
				var firefly_active: bool = _is_wetland_firefly_mode(diu_a, noc_a)
				# Kupu-kupu & camar tidur saat malam/hujan; rawa berganti shift capung (siang) <-> kunang-kunang (malam)!
				if _kind in [&"butterfly", &"gull"] and diu_a <= 0.02:
					if _had_draw:
						_had_draw = false
						queue_redraw()
					return
				if (_kind == &"dragonfly" or _kind == &"firefly") and diu_a <= 0.02 and not firefly_active:
					if _had_draw:
						_had_draw = false
						queue_redraw()
					return
				if _kind == &"butterfly":
					var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
					var has_pl: bool = pl != null and is_instance_valid(pl)
					var pl_local: Vector2 = to_local(pl.global_position) if has_pl else Vector2.INF
					for it: Dictionary in _critters:
						var sc_t: float = float(it.get("scare_t", 0.0))
						if sc_t > 0.0:
							it["scare_t"] = maxf(0.0, sc_t - step_dt)
						elif has_pl:
							var cur_b: Vector2 = _normal_butterfly_pos(it, _time)
							if cur_b.distance_squared_to(pl_local) < 1764.0: # 42 px
								it["scare_t"] = 1.65
								it["scare_origin"] = cur_b
								var away: Vector2 = (cur_b - pl_local).normalized()
								if away.length_squared() < 0.01:
									away = Vector2.UP
								it["scare_dir"] = away
				_had_draw = true
				queue_redraw()

	func _draw() -> void:
		if _kind == &"blue_firefly":
			return
		var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
		var rain: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
		var diu_a: float = WorldMicroclimate.diurnal_critter_alpha(hour, rain)
		var noc_a: float = WorldMicroclimate.nocturnal_critter_alpha(hour, rain)
		var firefly_active: bool = _is_wetland_firefly_mode(diu_a, noc_a)
		if _kind in [&"butterfly", &"gull"] and diu_a <= 0.02:
			return
		if (_kind == &"dragonfly" or _kind == &"firefly") and diu_a <= 0.02 and not firefly_active:
			return
		for idx: int in _critters.size():
			var it: Dictionary = _critters[idx]
			var base: Vector2 = it["base"] as Vector2
			var rx: float = float(it["rx"])
			var ry: float = float(it["ry"])
			var sp: float = float(it["sp"])
			var ph: float = float(it["ph"])
			var flap: float = float(it["flap"])
			var col: Color = it["col"] as Color
			var ang: float = _time * sp + ph
			var pos: Vector2 = Vector2(
				roundf(base.x + cos(ang) * rx),
				roundf(base.y + sin(ang * 1.35 + 0.5) * ry)
			)
			if firefly_active:
				var pulse: float = 0.35 + 0.65 * (0.5 + 0.5 * sin(_time * 2.6 + ph))
				var fc: Color = Color(0.72, 0.96, 0.48, 0.95) if _kind == &"dragonfly" else col
				var a: float = pulse * noc_a
				draw_rect(Rect2(pos - Vector2(1, 1), Vector2(3, 3)), Color(fc.r, fc.g, fc.b, a * 0.28))
				draw_rect(Rect2(pos, Vector2(1, 1)), Color(fc.r, fc.g, fc.b, a))
			elif _kind == &"dragonfly" or (biome == &"wetland" and _kind == &"firefly"):
				var dcol: Color = WETLAND_DAY_DRAGONFLY_COLS[idx % WETLAND_DAY_DRAGONFLY_COLS.size()] if _kind == &"firefly" else col
				var wing_up: bool = sin(_time * 18.0 + ph) > 0.0
				draw_rect(Rect2(pos, Vector2(3, 1)), Color(dcol.r, dcol.g, dcol.b, dcol.a * diu_a))
				var wy: float = -1.0 if wing_up else 1.0
				draw_rect(Rect2(pos + Vector2(1, wy), Vector2(1, 1)), Color(0.92, 0.98, 1.0, 0.78 * diu_a))
			elif _kind == &"gull":
				var gcol: Color = Color(col.r, col.g, col.b, col.a * diu_a)
				var wing_y: float = -1.0 if sin(_time * 5.0 + ph) > 0.0 else 1.0
				draw_rect(Rect2(pos + Vector2(-2, wing_y), Vector2(2, 1)), gcol)
				draw_rect(Rect2(pos, Vector2(2, 1)), gcol)
				draw_rect(Rect2(pos + Vector2(2, wing_y), Vector2(2, 1)), gcol)
			else:
				var bcol: Color = Color(col.r, col.g, col.b, col.a * diu_a)
				var sc_t: float = float(it.get("scare_t", 0.0))
				var p_per: float = float(it.get("perch_period", 8.5))
				var p_dur: float = float(it.get("perch_dur", 2.8))
				var p_cyc: float = fposmod(_time + ph, p_per)
				var perched: bool = (sc_t <= 0.0) and (p_cyc < p_dur)
				var target_pos: Vector2 = base if (p_cyc < p_dur) else Vector2(base.x + cos(ang) * rx, base.y + sin(ang * 1.35 + 0.5) * ry)
				var draw_pos: Vector2 = target_pos.round()
				if sc_t > 0.0:
					var flee_k: float = clampf(1.0 - (sc_t / 1.65), 0.0, 1.0)
					var sdir: Vector2 = it.get("scare_dir", Vector2.UP) as Vector2
					var origin_p: Vector2 = it.get("scare_origin", base) as Vector2
					var glide_p: Vector2 = origin_p.lerp(target_pos, smoothstep(0.0, 1.0, flee_k))
					var arc: float = sin(flee_k * PI)
					draw_pos = (glide_p + sdir * (26.0 * arc) + Vector2(0.0, -14.0 * arc)).round()
				var flap_rate: float = (flap * 0.25) if perched else (flap * 1.9 if sc_t > 0.0 else flap)
				var open_w: bool = sin(_time * flap_rate + ph) > (-0.45 if perched else -0.15)
				if open_w:
					draw_rect(Rect2(draw_pos + Vector2(-2, -1), Vector2(2, 2)), bcol)
					draw_rect(Rect2(draw_pos + Vector2(1, -1), Vector2(2, 2)), bcol)
					draw_rect(Rect2(draw_pos, Vector2(1, 2)), Color(0.18, 0.14, 0.12, 0.85 * diu_a))
				else:
					draw_rect(Rect2(draw_pos, Vector2(2, 2)), bcol)


## Sub-lapisan daun gugur beterbangan (z absolut 1, di atas kaki Arka).
class _LeafFlurryLayer extends Node2D:
	var flurry: Array[Dictionary] = []

	func _draw() -> void:
		for lf: Dictionary in flurry:
			var p: Vector2 = (lf["p"] as Vector2).round()
			var c2: Color = lf["col"] as Color
			var a: float = clampf(float(lf["life"]) / float(lf["max"]), 0.0, 1.0)
			draw_rect(Rect2(p, Vector2(2.0, 1.0)), Color(c2.r, c2.g, c2.b, a))
			draw_rect(Rect2(p + Vector2(1.0, 1.0), Vector2(2.0, 1.0)), Color(c2.r * 0.78, c2.g * 0.74, c2.b * 0.70, a * 0.85))


## Tumpukan daun gugur kering reaktif di Hutan Gugur — berhamburan saat Arka melintasinya.
class AutumnLeafPile extends Node2D:
	var _cooldown: float = 0.0
	var _flurry: Array[Dictionary] = []
	var _pile_dots: Array[Dictionary] = []
	var _poll_acc: float = 0.0
	var _was_dim: bool = false
	var _flurry_layer: _LeafFlurryLayer = null
	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

	func setup(seed_val: int) -> void:
		z_index = -2
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_rng.seed = seed_val
		var pals: Array[Color] = [
			Color(0.86, 0.42, 0.16, 0.92),
			Color(0.94, 0.62, 0.20, 0.92),
			Color(0.74, 0.26, 0.18, 0.90),
			Color(0.96, 0.78, 0.30, 0.88),
		]
		_pile_dots.clear()
		for i: int in 14:
			_pile_dots.append({
				"x": roundf(_rng.randf_range(-9.0, 9.0)),
				"y": roundf(_rng.randf_range(-4.0, 4.0)),
				"w": 2.0 if (i % 3 != 0) else 3.0,
				"col": pals[i % pals.size()],
			})
		if _flurry_layer == null:
			_flurry_layer = _LeafFlurryLayer.new()
			_flurry_layer.name = "FlurryLayer"
			_flurry_layer.z_as_relative = false
			_flurry_layer.z_index = 1
			_flurry_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
			_flurry_layer.flurry = _flurry
			add_child(_flurry_layer)
		apply_visual_quality(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)
		queue_redraw()

	func apply_visual_quality(high: bool) -> void:
		if not high:
			_flurry.clear()
			_cooldown = 0.0
			_was_dim = false
			set_process(false)
			if _flurry_layer != null and is_instance_valid(_flurry_layer):
				_flurry_layer.flurry = _flurry
				_flurry_layer.queue_redraw()
			queue_redraw()
			return
		set_process(true)

	func trigger_scatter(away_dir: Vector2 = Vector2.UP) -> void:
		_cooldown = 3.5
		_was_dim = true
		_flurry.clear()
		for i: int in 9:
			var ang: float = _rng.randf_range(0.0, TAU)
			var spd: float = _rng.randf_range(16.0, 34.0)
			var v: Vector2 = Vector2(cos(ang) * spd, sin(ang) * spd * 0.6 - _rng.randf_range(14.0, 26.0)) + away_dir * 12.0
			_flurry.append({
				"p": Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-3.0, 2.0)),
				"v": v,
				"life": _rng.randf_range(0.55, 0.85),
				"max": 0.85,
				"col": (_pile_dots[i % _pile_dots.size()]["col"] as Color),
			})
		queue_redraw()
		if _flurry_layer != null and is_instance_valid(_flurry_layer):
			_flurry_layer.flurry = _flurry
			_flurry_layer.queue_redraw()

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		if not high:
			apply_visual_quality(false)
			return
		var dt: float = minf(delta, 0.05)
		if _cooldown > 0.0:
			_cooldown = maxf(0.0, _cooldown - dt)
			var is_dim: bool = _cooldown > 2.4
			if is_dim != _was_dim:
				_was_dim = is_dim
				queue_redraw()
		if not _flurry.is_empty():
			var drag_x: float = pow(0.96, dt * 60.0)
			for i: int in range(_flurry.size() - 1, -1, -1):
				var lf: Dictionary = _flurry[i]
				var rem: float = float(lf["life"]) - dt
				if rem <= 0.0:
					_flurry.remove_at(i)
					continue
				var vel: Vector2 = lf["v"] as Vector2
				vel.x *= drag_x
				vel.y += 42.0 * dt
				lf["v"] = vel
				lf["p"] = (lf["p"] as Vector2) + vel * dt
				lf["life"] = rem
			if _flurry_layer != null and is_instance_valid(_flurry_layer):
				_flurry_layer.queue_redraw()
		_poll_acc = fmod(_poll_acc + dt, 60.0)
		if _poll_acc >= 0.10 and _cooldown <= 0.0:
			_poll_acc = 0.0
			var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
			if pl != null and is_instance_valid(pl):
				var diff: Vector2 = global_position - pl.global_position
				if diff.length_squared() < 484.0: # 22 px
					trigger_scatter(diff.normalized() if diff.length_squared() > 1.0 else Vector2.UP)

	func _draw() -> void:
		var dim: float = 0.45 if _cooldown > 2.4 else 1.0
		for d: Dictionary in _pile_dots:
			var c: Color = d["col"] as Color
			draw_rect(Rect2(float(d["x"]), float(d["y"]), float(d["w"]), 2.0), Color(c.r, c.g, c.b, c.a * dim))


## Katak tepi rawa — diam bernapas lalu melompat kaget (*plup!* + riak air bila dekat air) saat Arka mendekat.
class SwampFrog extends Node2D:
	enum State { IDLE, JUMPING, HIDDEN }
	var _state: int = State.IDLE
	var _timer: float = 0.0
	var _jump_dir: Vector2 = Vector2.RIGHT
	var _ripple_t: float = 0.0
	var _ripple_pos: Vector2 = Vector2.ZERO
	var _time: float = 0.0
	var _poll_acc: float = 0.0
	var _terrain: ContinentTerrain = null
	var _rng: RandomNumberGenerator = RandomNumberGenerator.new()

	func setup(seed_val: int, p_terrain: ContinentTerrain = null) -> void:
		z_index = 0
		texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_terrain = p_terrain
		_rng.seed = seed_val
		var ang: float = _rng.randf_range(0.0, TAU)
		_jump_dir = Vector2(cos(ang), sin(ang))
		apply_visual_quality(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)
		queue_redraw()

	func apply_visual_quality(high: bool) -> void:
		if not high:
			_state = State.IDLE
			_timer = 0.0
			_ripple_t = 0.0
			set_process(false)
			queue_redraw()
			return
		set_process(true)

	func _is_near_water(world_pt: Vector2) -> bool:
		if _terrain != null:
			if _terrain.water_at(world_pt):
				return true
			for off: Vector2 in [Vector2(16.0, 0.0), Vector2(-16.0, 0.0), Vector2(0.0, 16.0), Vector2(0.0, -16.0)]:
				if _terrain.water_at(world_pt + off):
					return true
			return false
		if ContinentGeography.water_at(world_pt):
			return true
		for off2: Vector2 in [Vector2(16.0, 0.0), Vector2(-16.0, 0.0), Vector2(0.0, 16.0), Vector2(0.0, -16.0)]:
			if ContinentGeography.water_at(world_pt + off2):
				return true
		return false

	func trigger_jump(away_dir: Vector2) -> void:
		if _state != State.IDLE:
			return
		_state = State.JUMPING
		_timer = 0.42
		_jump_dir = away_dir.normalized() if away_dir.length_squared() > 0.01 else Vector2.RIGHT
		queue_redraw()

	func _process(delta: float) -> void:
		if not is_finite(delta) or delta <= 0.0:
			return
		var high: bool = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
		if not high:
			apply_visual_quality(false)
			return
		var dt: float = minf(delta, 0.05)
		_time = fmod(_time + dt, 3600.0)
		if _ripple_t > 0.0:
			_ripple_t = maxf(0.0, _ripple_t - dt)
			queue_redraw()
		if _state == State.JUMPING:
			_timer -= dt
			if _timer <= 0.0:
				_state = State.HIDDEN
				_timer = 9.5
				_ripple_pos = _jump_dir * 26.0
				var land_world: Vector2 = global_position + _ripple_pos
				_ripple_t = 0.55 if (_is_near_water(land_world) or _is_near_water(global_position)) else 0.0
			queue_redraw()
		elif _state == State.HIDDEN:
			_timer -= dt
			if _timer <= 0.0:
				_state = State.IDLE
				queue_redraw()
		else:
			_poll_acc = fmod(_poll_acc + dt, 60.0)
			if _poll_acc >= 0.14:
				_poll_acc = 0.0
				var pl: Node2D = SceneService.ref.get_current_player() if SceneService.ref != null else null
				if pl != null and is_instance_valid(pl):
					var diff: Vector2 = global_position - pl.global_position
					var d2: float = diff.length_squared()
					if d2 < 2500.0: # 50 px
						trigger_jump(diff)
					elif d2 < 28900.0 and AudioService.ref != null: # <= 170 px: sesekali bersuara saat senja/malam/hujan
						var hour_f: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 10.0
						var rain_f: float = WeatherOverlay.ref.get_rain_intensity() if WeatherOverlay.ref != null else 0.0
						var act: float = WorldMicroclimate.frog_activity_factor(hour_f, rain_f)
						if act >= 0.60 and fposmod(_time + float(get_instance_id() % 13), 11.5) < 0.15:
							AudioService.ref.play_sfx_id(&"bio_frog_croak", &"SFX", -17.0, 0.94 + float(get_instance_id() % 5) * 0.03)
				queue_redraw()

	func _draw() -> void:
		if _ripple_t > 0.0:
			var prog: float = 1.0 - (_ripple_t / 0.55)
			var rad: float = roundf(2.0 + prog * 6.0)
			var ra: float = (1.0 - prog) * 0.72
			var rc: Color = Color(0.84, 0.96, 0.88, ra)
			var rp: Vector2 = _ripple_pos.round()
			draw_rect(Rect2(rp.x - rad, rp.y, 1.0, 1.0), rc)
			draw_rect(Rect2(rp.x + rad, rp.y, 1.0, 1.0), rc)
			draw_rect(Rect2(rp.x - rad + 1.0, rp.y - roundf(rad * 0.5), maxf(1.0, rad * 2.0 - 1.0), 1.0), rc)
			draw_rect(Rect2(rp.x - rad + 1.0, rp.y + roundf(rad * 0.5), maxf(1.0, rad * 2.0 - 1.0), 1.0), rc)
		if _state == State.HIDDEN:
			return
		var ground_pos: Vector2 = Vector2.ZERO
		var jump_h: float = 0.0
		if _state == State.JUMPING:
			var p: float = clampf(1.0 - (_timer / 0.42), 0.0, 1.0)
			ground_pos = (_jump_dir * (26.0 * p)).round()
			jump_h = roundf(14.0 * sin(p * PI))
		var pos: Vector2 = Vector2(ground_pos.x, ground_pos.y - jump_h)
		var breath: float = 1.0 if sin(_time * 4.2) > 0.35 else 0.0
		# Bayangan tetap menempel di tanah (ground_pos.y + 1), badan katak zaitun 5x4 px melompat di atasnya
		var sh_a: float = 0.30 * (1.0 - (jump_h / 24.0))
		draw_rect(Rect2(ground_pos.x - 2.0, ground_pos.y + 1.0, 5.0, 2.0), Color(0.04, 0.08, 0.05, sh_a))
		draw_rect(Rect2(pos.x - 2.0, pos.y - 3.0 - breath, 5.0, 3.0 + breath), Color(0.28, 0.52, 0.24, 1.0))
		draw_rect(Rect2(pos.x - 1.0, pos.y - 1.0, 3.0, 1.0), Color(0.76, 0.84, 0.56, 1.0))
		draw_rect(Rect2(pos.x - 2.0, pos.y - 4.0, 1.0, 1.0), Color(0.96, 0.88, 0.36, 1.0))
		draw_rect(Rect2(pos.x + 1.0, pos.y - 4.0, 1.0, 1.0), Color(0.96, 0.88, 0.36, 1.0))


var _terrain: ContinentTerrain = null
var _cells: Dictionary = {}
var _active_pois: Dictionary = {}
var _resolved_poi_pos: Dictionary = {}
var _site_positions: Array[Vector2] = []
var _sites_cached: bool = false
var _probe_circle: CircleShape2D = null
var _probe_params: PhysicsShapeQueryParameters2D = null
var _wild_birds: WildBirds = null


func configure(world: BenuaWorld) -> void:
	if world != null:
		_terrain = world.get_continent_terrain()


func _ready() -> void:
	name = "ContinentBiomeWildlife"
	y_sort_enabled = true
	_wild_birds = WildBirds.new()
	_wild_birds.name = "ContinentWildBirds"
	add_child(_wild_birds)
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if not EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_visual_quality_changed)


func get_wild_birds() -> WildBirds:
	return _wild_birds


func _exit_tree() -> void:
	if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
		if EventsBus.ref.visual_quality_changed.is_connected(_on_visual_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_visual_quality_changed)


func _on_visual_quality_changed(high: bool) -> void:
	for cell_v: Variant in _cells.values():
		var cell_n: Node2D = cell_v as Node2D
		if cell_n != null and is_instance_valid(cell_n):
			_propagate_visual_quality(cell_n, high)
	for poi_v: Variant in _active_pois.values():
		var poi_n: Node2D = poi_v as Node2D
		if poi_n != null and is_instance_valid(poi_n):
			_propagate_visual_quality(poi_n, high)


func _propagate_visual_quality(container: Node2D, high: bool) -> void:
	for ch: Node in container.get_children():
		if ch is BiomeCritterSwarm:
			(ch as BiomeCritterSwarm).apply_visual_quality(high)
		elif ch is AutumnLeafPile:
			(ch as AutumnLeafPile).apply_visual_quality(high)
		elif ch is SwampFrog:
			(ch as SwampFrog).apply_visual_quality(high)


func _resolve_wild_biome(point: Vector2) -> StringName:
	var land: StringName = ContinentGeography.land_biome_at(point)
	if land == &"wetland":
		return land
	if _terrain != null and _terrain.is_beach_at(point):
		return &"coastal"
	return land


func _is_physics_clear(world_pos: Vector2, radius: float = 12.0) -> bool:
	if not is_inside_tree():
		return true
	var w2d: World2D = get_world_2d()
	if w2d == null:
		return true
	var space: PhysicsDirectSpaceState2D = w2d.direct_space_state
	if space == null:
		return true
	if _probe_circle == null:
		_probe_circle = CircleShape2D.new()
	if _probe_params == null:
		_probe_params = PhysicsShapeQueryParameters2D.new()
		_probe_params.collision_mask = 1
		_probe_params.collide_with_bodies = true
		_probe_params.collide_with_areas = false
	_probe_circle.radius = radius
	_probe_params.shape = _probe_circle
	_probe_params.transform = Transform2D(0.0, world_pos)
	var hits: Array[Dictionary] = space.intersect_shape(_probe_params, 1)
	return hits.is_empty()


func _ensure_site_cache() -> void:
	if _sites_cached:
		return
	_sites_cached = true
	var data: Dictionary = ContinentGeography.data()
	for group: String in ["landmarks", "activities"]:
		for rec: Variant in data.get(group, []):
			if rec is Dictionary:
				var coords: Array = (rec as Dictionary).get("position", []) as Array
				if coords.size() >= 2:
					_site_positions.append(Vector2(float(coords[0]), float(coords[1])))


func update_at(world_pos: Vector2) -> void:
	_ensure_site_cache()
	_update_pois(world_pos)
	_update_wildlife_cells(world_pos)


func get_active_poi_count() -> int:
	return _active_pois.size()


func get_active_cell_count() -> int:
	return _cells.size()


func get_resolved_poi_position(poi_id: String) -> Vector2:
	for spec: Dictionary in BIOME_MICRO_POIS:
		if str(spec["id"]) == poi_id:
			return _resolve_safe_poi_pos(spec)
	return Vector2.INF


func _is_safe_land(point: Vector2, pad: float = 36.0) -> bool:
	if WorldLayout.region_at(point) != &"":
		return false
	if not ContinentGeography.is_land(point):
		return false
	if _terrain != null:
		if _terrain.water_at(point) or _terrain.road_at(point):
			return false
	elif ContinentGeography.water_at(point) or ContinentGeography.road_at(point):
		return false
	for off: Vector2 in [Vector2(pad, 0), Vector2(-pad, 0), Vector2(0, pad), Vector2(0, -pad)]:
		var p2: Vector2 = point + off
		if WorldLayout.region_at(p2) != &"" or not ContinentGeography.is_land(p2):
			return false
		if _terrain != null:
			if _terrain.water_at(p2) or _terrain.road_at(p2):
				return false
		elif ContinentGeography.water_at(p2) or ContinentGeography.road_at(p2):
			return false
	return true


func _near_design_site(point: Vector2, min_dist: float) -> bool:
	var min_sq: float = min_dist * min_dist
	for sp: Vector2 in _site_positions:
		if point.distance_squared_to(sp) < min_sq:
			return true
	return false


func _resolve_safe_poi_pos(spec: Dictionary) -> Vector2:
	var id: String = str(spec["id"])
	if _resolved_poi_pos.has(id):
		return _resolved_poi_pos[id] as Vector2
	var anchor: Vector2 = spec["pos"] as Vector2
	var target_biome: StringName = spec["biome"] as StringName
	if _is_safe_land(anchor, 52.0) and ContinentGeography.land_biome_at(anchor) == target_biome and not _near_design_site(anchor, 260.0):
		_resolved_poi_pos[id] = anchor
		return anchor
	# Cari titik aman terdekat dengan bioma target yang sama
	for ring: int in range(1, 14):
		var rad: float = float(ring) * 84.0
		for step_i: int in 16:
			var ang: float = TAU * float(step_i) / 16.0
			var cand: Vector2 = (anchor + Vector2(cos(ang), sin(ang)) * rad).round()
			if _is_safe_land(cand, 52.0) and ContinentGeography.land_biome_at(cand) == target_biome and not _near_design_site(cand, 260.0):
				_resolved_poi_pos[id] = cand
				return cand
	_resolved_poi_pos[id] = anchor
	return anchor


func _update_pois(world_pos: Vector2) -> void:
	for spec: Dictionary in BIOME_MICRO_POIS:
		var id: String = str(spec["id"])
		var point: Vector2 = _resolve_safe_poi_pos(spec)
		var dist: float = point.distance_to(world_pos)
		if dist <= POI_SPAWN_DIST and not _active_pois.has(id):
			var poi_node: Node2D = _build_poi_node(spec, point)
			add_child(poi_node)
			_active_pois[id] = poi_node
		elif dist > POI_REMOVE_DIST and _active_pois.has(id):
			var old: Node2D = _active_pois[id] as Node2D
			remove_child(old)
			old.queue_free()
			_active_pois.erase(id)
		if _active_pois.has(id):
			var poi: Node2D = _active_pois[id] as Node2D
			var lbl: Label = poi.get_node_or_null("NamaLokasi") as Label
			if lbl != null:
				lbl.visible = dist < 110.0


func _build_poi_node(spec: Dictionary, world_pos: Vector2) -> Node2D:
	var id: String = str(spec["id"])
	var title: String = str(spec["name"])
	var biome: StringName = spec["biome"] as StringName
	var root_n: Node2D = Node2D.new()
	root_n.name = "MicroPoi_%s" % id
	root_n.y_sort_enabled = true
	root_n.position = world_pos

	# Prop dekorasi & bangku duduk
	for p_item: Dictionary in (spec.get("props", []) as Array):
		var p_file: String = str(p_item["f"])
		var p_at: Vector2 = p_item["at"] as Vector2
		var p_col: Vector2 = p_item.get("col", Vector2.ZERO) as Vector2
		_add_static_prop(root_n, p_file, p_at, p_col, bool(p_item.get("seat", false)))

	# Flora/batu khas bioma
	var n_idx: int = 0
	for n_item: Dictionary in (spec.get("nature", []) as Array):
		var np: NatureProp = NatureProp.new()
		np.name = "Nature_%d" % n_idx
		np.prop_kind = str(n_item["k"])
		np.position = n_item["at"] as Vector2
		np.collision_mask = 0
		root_n.add_child(np)
		n_idx += 1

	# Prop interaktif ReadableProp di pusat titik eksplorasi
	var insp_path: String = "res://assets/art/" + str(spec.get("inspect_prop", "props/prop_signpost.png"))
	var insp_tex: Texture2D = ResourceLoader.load(insp_path) as Texture2D if ResourceLoader.exists(insp_path) else null
	if insp_tex != null:
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "PoiInspectProp"
		body.collision_layer = 1
		body.collision_mask = 0
		root_n.add_child(body)

		var spr: Sprite2D = Sprite2D.new()
		spr.texture = insp_tex
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.offset.y = -float(insp_tex.get_height()) * 0.5
		body.add_child(spr)

		var col_sz: Vector2 = spec.get("inspect_col", Vector2(12.0, 6.0)) as Vector2
		var cs: CollisionShape2D = CollisionShape2D.new()
		var rect_sh: RectangleShape2D = RectangleShape2D.new()
		rect_sh.size = col_sz
		cs.shape = rect_sh
		cs.position.y = -col_sz.y * 0.5
		body.add_child(cs)

		var rp: ReadableProp = ReadableProp.new()
		rp.name = "ReadableProp"
		rp.collision_layer = 64
		rp.collision_mask = 0
		var verb: String = str(spec.get("verb", "Amati"))
		var lines: PackedStringArray = PackedStringArray()
		for ln: Variant in (spec.get("lines", []) as Array):
			lines.append(ContinentGeography.sanitize_text(str(ln)))
		var prompt_k: String = "prompt_env_inspect" if verb == "Amati" else "prompt_read_sign"
		rp.configure(
			StringName("micro_poi_%s" % id),
			title,
			false,
			lines,
			prompt_k,
			"micro_poi_" + id,
			10
		)
		rp.dynamic_prompt = "[E] %s · %s" % [verb, title]
		var ics: CollisionShape2D = CollisionShape2D.new()
		var ish: CircleShape2D = CircleShape2D.new()
		ish.radius = 24.0
		ics.shape = ish
		ics.position = Vector2(0.0, -6.0)
		rp.add_child(ics)
		body.add_child(rp)

	# 1 satwa jinak di sekitar Micro-POI
	var species_name: String = str(spec.get("animal", ""))
	if not species_name.is_empty():
		var animal_n: Node2D = ANIMAL_SCENE.instantiate() as Node2D
		animal_n.name = "PoiAnimal"
		animal_n.position = Vector2(28.0, 26.0)
		animal_n.set("species", species_name)
		root_n.add_child(animal_n)

	# Kawanan kupu-kupu / capung / kunang-kunang di sekitar Micro-POI
	var swarm: BiomeCritterSwarm = BiomeCritterSwarm.new()
	swarm.name = "PoiCritters"
	swarm.setup(biome, absi(id.hash()) + 901)
	root_n.add_child(swarm)

	# Label lokasi halus saat pemain dekat
	var label: Label = Label.new()
	label.name = "NamaLokasi"
	label.text = title
	label.visible = false
	label.add_theme_font_override("font", FONT)
	label.add_theme_font_size_override("font_size", 10)
	label.add_theme_color_override("font_shadow_color", Color.BLACK)
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.position = Vector2(-140.0, 52.0)
	label.size = Vector2(280.0, 18.0)
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root_n.add_child(label)

	return root_n


func _add_static_prop(parent: Node2D, file: String, at: Vector2, col: Vector2, is_seat: bool) -> void:
	var path: String = "res://assets/art/" + file
	if not ResourceLoader.exists(path):
		return
	var tex: Texture2D = ResourceLoader.load(path) as Texture2D
	if tex == null:
		return
	var spr: Sprite2D = Sprite2D.new()
	spr.texture = tex
	spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	spr.offset.y = -float(tex.get_height()) * 0.5
	if col == Vector2.ZERO:
		spr.position = at
		parent.add_child(spr)
		return
	var body: StaticBody2D = StaticBody2D.new()
	body.position = at
	body.collision_layer = 1
	body.collision_mask = 0
	parent.add_child(body)
	body.add_child(spr)
	var cs: CollisionShape2D = CollisionShape2D.new()
	var rect_sh: RectangleShape2D = RectangleShape2D.new()
	rect_sh.size = col
	cs.shape = rect_sh
	cs.position.y = -col.y * 0.5
	body.add_child(cs)
	if is_seat:
		var seat: Area2D = Area2D.new()
		seat.name = "SeatInteractable"
		seat.collision_layer = 64
		seat.collision_mask = 0
		seat.set_script(SEAT_SCRIPT)
		body.add_child(seat)
		var acs: CollisionShape2D = CollisionShape2D.new()
		var csh: CircleShape2D = CircleShape2D.new()
		csh.radius = maxf(18.0, col.x * 0.55)
		acs.shape = csh
		seat.add_child(acs)


func _update_wildlife_cells(world_pos: Vector2) -> void:
	var center: Vector2i = Vector2i(floori(world_pos.x / float(CELL_SIZE)), floori(world_pos.y / float(CELL_SIZE)))
	for y: int in range(center.y - CELL_RADIUS, center.y + CELL_RADIUS + 1):
		for x: int in range(center.x - CELL_RADIUS, center.x + CELL_RADIUS + 1):
			var key: Vector2i = Vector2i(x, y)
			if not _cells.has(key):
				_spawn_wildlife_cell(key)
	for key_v: Variant in _cells.keys():
		var k: Vector2i = key_v as Vector2i
		if absi(k.x - center.x) > CELL_RADIUS + 1 or absi(k.y - center.y) > CELL_RADIUS + 1:
			var old: Node2D = _cells[k] as Node2D
			if old != null:
				remove_child(old)
				old.queue_free()
			if _wild_birds != null:
				_wild_birds.remove_bird_group(k)
			_cells.erase(k)


func _spawn_wildlife_cell(key: Vector2i) -> void:
	var cell_root: Node2D = Node2D.new()
	cell_root.name = "WildCell_%d_%d" % [key.x, key.y]
	cell_root.y_sort_enabled = true
	_cells[key] = cell_root
	add_child(cell_root)

	# Cari 1 titik darat aman & bebas tabrakan fisika deterministik di dalam sel
	var origin: Vector2 = Vector2(float(key.x * CELL_SIZE), float(key.y * CELL_SIZE))
	var spot: Vector2 = Vector2.INF
	for attempt: int in 6:
		var rx: float = _rnd(key.x, key.y, 10 + attempt * 2)
		var ry: float = _rnd(key.x, key.y, 11 + attempt * 2)
		var cand: Vector2 = (origin + Vector2(96.0 + rx * float(CELL_SIZE - 192), 96.0 + ry * float(CELL_SIZE - 192))).round()
		if _is_safe_land(cand, 32.0) and not _near_design_site(cand, 200.0) and _is_physics_clear(cand, 12.0):
			spot = cand
			break
	if spot == Vector2.INF:
		return

	var biome: StringName = _resolve_wild_biome(spot)
	var pool: Array = BIOME_ANIMALS.get(biome, BIOME_ANIMALS[&"grassland"]) as Array
	var pick_i: int = int(_rnd(key.x, key.y, 31) * float(pool.size())) % pool.size()
	var species_name: String = str(pool[pick_i])

	var animal_a: Node2D = ANIMAL_SCENE.instantiate() as Node2D
	animal_a.name = "WildAnimal_0"
	animal_a.position = spot
	animal_a.set("species", species_name)
	cell_root.add_child(animal_a)

	# 45% kesempatan muncul pasangan satwa kecil kedua di dekatnya
	if _rnd(key.x, key.y, 37) < 0.45:
		var spot2: Vector2 = spot + Vector2(36.0, -18.0)
		if _is_safe_land(spot2, 24.0) and _is_physics_clear(spot2, 12.0):
			var animal_b: Node2D = ANIMAL_SCENE.instantiate() as Node2D
			animal_b.name = "WildAnimal_1"
			animal_b.position = spot2
			animal_b.set("species", species_name)
			cell_root.add_child(animal_b)

	# 65% sel (92% khusus Rimba Hutan Dalam) memiliki kawanan kunang-kunang biru / kupu-kupu / capung
	var swarm_chance: float = 0.92 if biome == &"woodland" else 0.65
	if _rnd(key.x, key.y, 41) < swarm_chance:
		var swarm: BiomeCritterSwarm = BiomeCritterSwarm.new()
		swarm.name = "CritterSwarm"
		swarm.position = spot
		swarm.setup(biome, absi((key.x * 73856093) ^ (key.y * 19349663)) + 17)
		cell_root.add_child(swarm)

	# Bahan alam yang bisa dipetik khas bioma (1-2 titik aman bebas pohon/batu per sel dunia)
	var forage_slots: int = 2 if _rnd(key.x, key.y, 53) < 0.58 else 1
	var placed_forage: Array[Vector2] = []
	for fi: int in forage_slots:
		var fpos: Vector2 = Vector2.INF
		for att: int in 6:
			var frx: float = _rnd(key.x, key.y, 60 + fi * 13 + att * 2)
			var fry: float = _rnd(key.x, key.y, 61 + fi * 13 + att * 2)
			var fcand: Vector2 = (origin + Vector2(84.0 + frx * float(CELL_SIZE - 168), 84.0 + fry * float(CELL_SIZE - 168))).round()
			if not _is_safe_land(fcand, 26.0) or _near_design_site(fcand, 180.0) or not _is_physics_clear(fcand, 12.0):
				continue
			var too_close: bool = fcand.distance_squared_to(spot) < 4096.0
			for pf: Vector2 in placed_forage:
				if fcand.distance_squared_to(pf) < 14400.0:
					too_close = true
					break
			if not too_close:
				fpos = fcand
				break
		if fpos != Vector2.INF:
			placed_forage.append(fpos)
			var fb: StringName = _resolve_wild_biome(fpos)
			var f_item: StringName = BiomeForageNode.item_for_biome(fb, _rnd(key.x, key.y, 90 + fi))
			var fn: BiomeForageNode = BiomeForageNode.new()
			fn.name = "Forage_%d" % fi
			fn.position = fpos
			fn.configure("forage_%d_%d_%d" % [key.x, key.y, fi], f_item, absi((key.x * 83492791) ^ (key.y * 297121507)) + fi * 31)
			cell_root.add_child(fn)

	# Signature visual interaktif per sel bioma: tumpukan daun kering Hutan Gugur & katak tepi rawa
	if biome == &"autumn_woods":
		for pi: int in 2:
			for p_att: int in 3:
				var ppos: Vector2 = (spot + Vector2(_rnd(key.x, key.y, 110 + pi * 7 + p_att) * 120.0 - 60.0, _rnd(key.x, key.y, 120 + pi * 7 + p_att) * 90.0 - 45.0)).round()
				if _is_safe_land(ppos, 20.0) and _is_physics_clear(ppos, 12.0):
					var pile: AutumnLeafPile = AutumnLeafPile.new()
					pile.name = "AutumnLeafPile_%d" % pi
					pile.position = ppos
					pile.setup(absi((key.x * 19349663) ^ (key.y * 73856093)) + pi * 17)
					cell_root.add_child(pile)
					break
	elif biome == &"wetland":
		for f_att: int in 3:
			var frog_pos: Vector2 = (spot + Vector2(_rnd(key.x, key.y, 131 + f_att * 5) * 90.0 - 45.0, _rnd(key.x, key.y, 132 + f_att * 5) * 70.0 - 35.0)).round()
			if _is_safe_land(frog_pos, 18.0) and _is_physics_clear(frog_pos, 12.0):
				var frog: SwampFrog = SwampFrog.new()
				frog.name = "SwampFrog_0"
				frog.position = frog_pos
				frog.setup(absi((key.x * 31415927) ^ (key.y * 27182818)) + 5, _terrain)
				cell_root.add_child(frog)
				break

	# Burung liar lintas bioma (1-3 ekor per sel di tanah aman; kabur kaget + chain-startle saat Arka mendekat)
	if _wild_birds != null:
		var b_pool: Array[int] = WildBirdDatabase.species_for_biome(biome)
		if not b_pool.is_empty():
			var b_species: int = b_pool[int(_rnd(key.x, key.y, 149) * float(b_pool.size())) % b_pool.size()]
			var b_count: int = 1 + (int(_rnd(key.x, key.y, 151) * 3.0) % 3)
			var b_anchor: Vector2 = Vector2.INF
			for ba: int in 4:
				var brx: float = _rnd(key.x, key.y, 155 + ba * 2)
				var bry: float = _rnd(key.x, key.y, 156 + ba * 2)
				var bcand: Vector2 = (origin + Vector2(104.0 + brx * float(CELL_SIZE - 208), 104.0 + bry * float(CELL_SIZE - 208))).round()
				if _is_safe_land(bcand, 22.0) and not _near_design_site(bcand, 160.0) and _is_physics_clear(bcand, 10.0):
					b_anchor = bcand
					break
			if b_anchor != Vector2.INF:
				for bi: int in b_count:
					var bpos: Vector2 = (b_anchor + Vector2(float(bi - 1) * 20.0, float((bi % 2) * 12 - 6))).round()
					if _is_safe_land(bpos, 14.0):
						_wild_birds.add_bird_in_group(key, b_species, bpos, 0.0)


static func _rnd(x: int, y: int, k: int) -> float:
	var h: int = (x * 374761393 + y * 668265263 + k * 2147483647) & MASK
	h = ((h ^ (h >> 13)) * 1274126177) & MASK
	return float((h ^ (h >> 16)) & 0xffff) / 65535.0

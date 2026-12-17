class_name LivedInPropsRig
extends Node2D
## Properti keseharian reaktif lintas wilayah Benua Lumina (terhubung ke NpcLife, jam dunia, & cuaca):
## - Sepatu / bot hujan depan pintu rumah & asrama (hilang saat penghuni keluar, jadi bot hujan saat hujan)
## - Uap teh hangat, kue/teko, & lilin meja di kafe Pusat Pelajar saat jam buka
## - Gembor penyiram biru & kilau herba lembut di kebun herbal akademi serta pendar lumut lumen Desa Rempah
## - Jemuran warga di desa/permukiman (otomatis diangkat saat hujan turun atau malam)
## - Catatan narasi lingkungan harian untuk 21 wilayah Benua Lumina (selaras 3 benang merah politik/ekologi)

const REDRAW_STEP: float = 0.066
const CULL_MARGIN: float = 112.0
const CUP_OFFSETS: Array[Vector2] = [
	Vector2(-11.0, -25.0),
	Vector2(11.0, -21.0),
]
const CLOTH_COLORS: Array[Color] = [
	Color(0.92, 0.88, 0.78, 1.0),
	Color(0.42, 0.64, 0.86, 1.0),
	Color(0.84, 0.44, 0.36, 1.0),
	Color(0.56, 0.76, 0.52, 1.0),
]

## Deskripsi properti keseharian untuk 21 wilayah aktif (selaras 3 benang merah: pangan/pajak,
## rantai serpihan kristal, serta ekologi segel & lentera kristal).
const REGION_DAILY_NOTES: Dictionary = {
	&"village": "Sepatu kerja berjejer di ambang pintu warga, sementara rak kayu depan kios Bu Sari menunggu kiriman garam dari kota.",
	&"training_glade": "Bekas jejak sepatu dan serpihan jerami sasaran latih menandai tempat warga berlatih bersama Penjaga Desa.",
	&"desa_pertanian": "Karung gandum bertanda timbangan tertata rapi di teras Lumbung Barat milik Bu Prapti.",
	&"desa_rempah": "Rak pengering daun saga dan tabung kaca lumut lumen berpendar redup di serambi pondok Nimas.",
	&"desa_ternak": "Lonceng kuningan kafilah dan jerami kering menggantung di dekat kandang kuda beban Juragan Mahesa.",
	&"desa_pesisir": "Rak ikan asap, jala basah, dan peti garam laut memenuhi tepian dermaga yang dijaga Nahkoda Pandu.",
	&"kgate": "Papan kontrak Balai Pemburu Tapak Senja, lentera gerbang, dan gerobak periksa memenuhi jalur masuk Kota Lumina.",
	&"kpasar": "Tenda lapak warna-warni, timbangan tembaga, dan peti gudang Serikat Dagang berderet sepanjang Pasar Raya.",
	&"kpermukiman": "Keset bersih, jemuran tertata, dan lentera batu rapi menghiasi halaman warga di sekitar Balai Dewan.",
	&"kakademi": "Meja kafe Pusat Pelajar mengepulkan uap teh di samping kebun herba akademi dan alat ukur lentera Kinanti.",
	&"kbawah": "Panci besar Dapur Umum Guru Lestari, bangku pekerja, dan lentera redup menandai denyut lorong Kota Bawah.",
	&"ibu_kota": "Bendera Garda Surya, batu pualam pelataran, dan tungku obor Istana terjaga rapi di sepanjang poros utama.",
	&"forest": "Bekas ranting patah dan tanda jalur pemburu menunjukkan batas aman Hutan Lumina.",
	&"deepwood": "Sisa bara perkemahan dan batu ukir tua tersembunyi di bawah tajuk rapat Hutan Dalam.",
	&"river": "Batu bantaran basah dan bubu bambu warga berjejer di tepi arus Sungai Senja.",
	&"lake": "Lentera batu dan dermaga kayu tenang memantulkan cahaya Kuil Penjaga Cahaya di Danau Cermin.",
	&"meadow": "Bilah kincir Pak Joko berderit pelan di samping patok ladang gandum yang terhembus angin padang.",
	&"cave": "Rel tambang tua dan serpihan kristal dingin berkilau redup di mulut Gua Batu.",
	&"swamp": "Totem penangkal kabut dan ikatan herba penawar tertancap di tepi pondok Rawa Senja.",
	&"snow": "Tungku obor batu dan jejak kereta luncur kafilah Tapal Salju membelah salju Puncak Beku.",
	&"road": "Pilar jarak batu peninggalan Aurel dan air mancur persinggahan menemani roda kafilah di Jalan Raya Lama.",
}

var _region_id: StringName = &""
var _doors: Array[Dictionary] = []
var _cafes: Array[Vector2] = []
var _cafe_baked_art: Array[bool] = []
var _gardens: Array[Vector2] = []
var _lumen_racks: Array[Vector2] = []
var _clotheslines: Array[Dictionary] = []

var _hour: float = 9.0
var _rain_intensity: float = 0.0
var _puddle_wetness: float = 0.0
var _high_quality: bool = true
var _t: float = 0.0
var _poll_acc: float = 0.0
var _redraw_accum: float = 0.0
var _overlay_bounds: Rect2 = Rect2()

var _ground_layer: _DoorstepGroundLayer = null
var _overlay_layer: _PropsOverlayLayer = null
var _glow_overlay_layer: _GlowOverlayLayer = null


class _DoorstepGroundLayer extends Node2D:
	var owner_rig: LivedInPropsRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_ground_props(self)


class _PropsOverlayLayer extends Node2D:
	var owner_rig: LivedInPropsRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_overlay_props(self)


class _GlowOverlayLayer extends Node2D:
	var owner_rig: LivedInPropsRig = null

	func _draw() -> void:
		if owner_rig != null:
			owner_rig._draw_glow_overlay_props(self)


func configure(rid: StringName, ysorted: Node) -> void:
	_region_id = rid
	_doors.clear()
	_cafes.clear()
	_cafe_baked_art.clear()
	_gardens.clear()
	_lumen_racks.clear()
	_clotheslines.clear()

	# 1) Kumpulkan seluruh pintu rumah/asrama dari NpcLifeSpotDatabase
	var dorm_nodes: Dictionary = {}
	if rid == &"kakademi" and ysorted != null:
		var dw: Node2D = ysorted.get_node_or_null(^"AcadDormW") as Node2D
		var de: Node2D = ysorted.get_node_or_null(^"AcadDormE") as Node2D
		if dw != null:
			dorm_nodes["acad_dorm_w"] = dw.position + Vector2(-11.0, 2.0)
		if de != null:
			dorm_nodes["acad_dorm_e"] = de.position + Vector2(-11.0, 2.0)

	var spots: Array = NpcLifeSpotDatabase.get_spots(String(rid))
	for sp_v: Variant in spots:
		var sp: Dictionary = sp_v as Dictionary
		if str(sp.get("kind", "")) != "home" or not sp.has("door"):
			continue
		var sid: String = str(sp.get("id", ""))
		var door_pos: Vector2 = dorm_nodes.get(sid, sp["door"] as Vector2) as Vector2
		_doors.append({
			"spot": sp,
			"id": sid,
			"pos": door_pos,
			"boots": 0,
			"seed": absi(sid.hash()),
		})

	# 2) Deteksi meja kafe & kebun herbal di Akademi serta rak lumut lumen di Desa Rempah
	if rid == &"kakademi" and ysorted != null:
		for ch: Node in ysorted.get_children():
			if not (ch is Node2D):
				continue
			var n: String = String(ch.name)
			if n.begins_with("AcadCafe"):
				_cafes.append((ch as Node2D).position)
				var cspr: Sprite2D = ch.get_node_or_null(^"Sprite2D") as Sprite2D
				var has_baked: bool = cspr != null and cspr.texture != null and cspr.texture.resource_path.contains("student_center/cafe_table_")
				_cafe_baked_art.append(has_baked)
			elif n == "AcadHerbGardenW":
				_gardens.append((ch as Node2D).position)
	elif rid == &"desa_rempah" and ysorted != null:
		var stall_rempah: Node2D = ysorted.get_node_or_null(^"LapakRempah") as Node2D
		if stall_rempah != null:
			_lumen_racks.append(stall_rempah.position)

	# 3) Pasang tali jemuran di halaman rumah warga (area aman, bebas jalan & pintu)
	if rid == &"village":
		_clotheslines.append({"a": Vector2(246.0, 560.0), "b": Vector2(276.0, 560.0), "seed": 27})
	elif rid == &"kpermukiman":
		_clotheslines.append({"a": Vector2(246.0, 650.0), "b": Vector2(284.0, 650.0), "seed": 41})
		_clotheslines.append({"a": Vector2(500.0, 728.0), "b": Vector2(536.0, 728.0), "seed": 59})

	_compute_overlay_bounds()
	_sync_state(true)


func _compute_overlay_bounds() -> void:
	var has_pt: bool = false
	var min_p: Vector2 = Vector2.ZERO
	var max_p: Vector2 = Vector2.ZERO
	for cp: Vector2 in _cafes:
		if not has_pt:
			min_p = cp
			max_p = cp
			has_pt = true
		else:
			min_p = min_p.min(cp)
			max_p = max_p.max(cp)
	for gp: Vector2 in _gardens:
		if not has_pt:
			min_p = gp
			max_p = gp
			has_pt = true
		else:
			min_p = min_p.min(gp)
			max_p = max_p.max(gp)
	for lp: Vector2 in _lumen_racks:
		if not has_pt:
			min_p = lp
			max_p = lp
			has_pt = true
		else:
			min_p = min_p.min(lp)
			max_p = max_p.max(lp)
	for cl: Dictionary in _clotheslines:
		for ep: Vector2 in [cl["a"] as Vector2, cl["b"] as Vector2]:
			if not has_pt:
				min_p = ep
				max_p = ep
				has_pt = true
			else:
				min_p = min_p.min(ep)
				max_p = max_p.max(ep)
	_overlay_bounds = Rect2(min_p - Vector2(64.0, 64.0), (max_p - min_p) + Vector2(128.0, 128.0)) if has_pt else Rect2()


func _ready() -> void:
	name = "LivedInPropsRig"
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer = _DoorstepGroundLayer.new()
	_ground_layer.name = "DoorstepGround"
	_ground_layer.z_index = -2
	_ground_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_ground_layer.owner_rig = self
	add_child(_ground_layer)

	_overlay_layer = _PropsOverlayLayer.new()
	_overlay_layer.name = "PropsOverlay"
	_overlay_layer.z_index = 4
	_overlay_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_overlay_layer.owner_rig = self
	add_child(_overlay_layer)

	_glow_overlay_layer = _GlowOverlayLayer.new()
	_glow_overlay_layer.name = "PropsGlowOverlay"
	_glow_overlay_layer.z_index = 5
	_glow_overlay_layer.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_glow_overlay_layer.material = NightLightFx.unshaded_material()
	_glow_overlay_layer.owner_rig = self
	add_child(_glow_overlay_layer)

	_high_quality = GameStateStore.ref == null or GameStateStore.ref.visual_quality_high
	if EventsBus.ref != null:
		if not EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.connect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and not EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.connect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
	_sync_state(true)
	_update_process_mode()


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.time_of_day_changed.is_connected(_on_env_changed):
			EventsBus.ref.time_of_day_changed.disconnect(_on_env_changed)
		if EventsBus.ref.has_signal(&"weather_changed") and EventsBus.ref.weather_changed.is_connected(_on_weather_changed):
			EventsBus.ref.weather_changed.disconnect(_on_weather_changed)
		if EventsBus.ref.has_signal(&"visual_quality_changed") and EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
			EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)


func _on_env_changed(_h: float) -> void:
	_sync_state(false)


func _on_weather_changed(_mode: StringName) -> void:
	_sync_state(false)


func _on_quality_changed(high: bool) -> void:
	_high_quality = high
	_sync_state(true)
	_update_process_mode()


func _update_process_mode() -> void:
	set_process(_high_quality and has_active_overlay_animation() and DisplayServer.get_name() != "headless")


func has_active_overlay_animation() -> bool:
	if not _high_quality:
		return false
	var h: float = fposmod(_hour, 24.0)
	if not _cafes.is_empty() and (is_cafe_served(h, _rain_intensity) or is_cafe_candle_lit(h, _rain_intensity)):
		return true
	if not _gardens.is_empty() and h >= 6.5 and h < 19.0 and _rain_intensity < 0.45:
		return true
	if not _lumen_racks.is_empty() and (h >= 17.0 or h < 6.0):
		return true
	if not _clotheslines.is_empty() and is_clothesline_hung(h, _rain_intensity, _puddle_wetness):
		return true
	return false


func _is_overlay_near_camera() -> bool:
	if _overlay_bounds.size == Vector2.ZERO:
		return true
	var vp: Viewport = get_viewport()
	var cam: Camera2D = vp.get_camera_2d() if vp != null else null
	if cam == null or cam.zoom.x <= 0.0 or cam.zoom.y <= 0.0:
		return true
	var half: Vector2 = vp.get_visible_rect().size / cam.zoom * 0.5 + Vector2(CULL_MARGIN, CULL_MARGIN)
	var center_local: Vector2 = to_local(cam.get_screen_center_position())
	var cam_rect: Rect2 = Rect2(center_local - half, half * 2.0)
	return cam_rect.intersects(_overlay_bounds)


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	_t = fmod(_t + delta, 3600.0)
	_poll_acc += delta
	if _poll_acc >= 0.45:
		_poll_acc = 0.0
		_sync_state(false)
	if DisplayServer.get_name() == "headless":
		return
	if not has_active_overlay_animation():
		_redraw_accum = 0.0
		return
	_redraw_accum += delta
	if _redraw_accum < REDRAW_STEP:
		return
	_redraw_accum = 0.0
	if _is_overlay_near_camera():
		if _overlay_layer != null:
			_overlay_layer.queue_redraw()
		if _glow_overlay_layer != null:
			_glow_overlay_layer.queue_redraw()


func _sync_state(force_redraw: bool) -> void:
	var prev_hour: float = _hour
	var prev_rain: float = _rain_intensity
	if GameStateStore.ref != null:
		_hour = GameStateStore.ref.world_hour
	if WeatherOverlay.ref != null:
		_rain_intensity = WeatherOverlay.ref.rain_intensity
		_puddle_wetness = WeatherOverlay.ref.puddle_wetness
	else:
		_rain_intensity = 0.0
		_puddle_wetness = 0.0

	var changed: bool = force_redraw or absf(_rain_intensity - prev_rain) > 0.05 or absf(_hour - prev_hour) >= 0.05
	var map_key: String = String(_region_id)
	for i: int in _doors.size():
		var d: Dictionary = _doors[i]
		var sp: Dictionary = d["spot"] as Dictionary
		var cnt: int = compute_door_boots(map_key, sp, _hour, _rain_intensity)
		if cnt != int(d["boots"]):
			d["boots"] = cnt
			_doors[i] = d
			changed = true

	_update_process_mode()
	if changed:
		if _ground_layer != null:
			_ground_layer.queue_redraw()
		if _overlay_layer != null:
			_overlay_layer.queue_redraw()
		if _glow_overlay_layer != null:
			_glow_overlay_layer.queue_redraw()


static func compute_door_boots(map_key: String, spot: Dictionary, hour: float, rain_intensity: float) -> int:
	var occ: int = NpcLife.occupants(map_key, spot)
	if occ > 0:
		return mini(3, occ)
	var h: float = fposmod(hour, 24.0)
	var sid: String = str(spot.get("id", ""))
	if h >= 21.0 or h < 5.5:
		return 2 if sid.begins_with("acad_dorm") else 1
	if rain_intensity >= 0.45:
		return 1
	return 0


static func is_cafe_served(hour: float, rain_intensity: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 7.5 and h < 19.5 and rain_intensity < 0.38


static func is_cafe_candle_lit(hour: float, rain_intensity: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 16.5 and h < 22.0 and rain_intensity < 0.45


static func is_clothesline_hung(hour: float, rain_intensity: float, puddle_wetness: float) -> bool:
	var h: float = fposmod(hour, 24.0)
	return h >= 7.0 and h < 17.5 and rain_intensity < 0.12 and puddle_wetness < 0.18


func get_door_count() -> int:
	return _doors.size()


func get_active_boot_pairs() -> int:
	var total: int = 0
	for d: Dictionary in _doors:
		total += int(d.get("boots", 0))
	return total


func get_cafe_count() -> int:
	return _cafes.size()


func get_garden_count() -> int:
	return _gardens.size()


## Ringkasan suasana prop keseharian wilayah berdasarkan jam, hujan, & cabang dunia BM1-BM3.
static func describe_region_daily_life(
	rid: StringName,
	hour: float,
	rain_intensity: float,
	gs: GameStateStore = null
) -> String:
	var base: String = str(REGION_DAILY_NOTES.get(rid, ""))
	if base.is_empty():
		return ""
	var h: float = fposmod(hour, 24.0)
	var summary: String = base
	if rain_intensity >= 0.25:
		summary = "%s Hujan membuat warga mengangkat jemuran dan menyiapkan bot karet di depan pintu." % base
	elif h >= 19.5 or h < 5.5:
		summary = "%s Menjelang malam, rumah-rumah meredup dan lentera jalan menjaga sudut yang sepi." % base
	var branch_mood: String = branch_daily_mood(rid, gs)
	if not branch_mood.is_empty():
		return "%s %s" % [summary, branch_mood]
	return summary


const BRANCH_DAILY_FLAG_ORDER: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

const BRANCH_DAILY_MOODS: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"desa_pertanian": "Timbangan gandum Lumbung Barat kini bertempel cap pemeriksaan Istana; petani bekerja lebih tenang menakar hasil panen.",
		&"kpasar": "Petugas audit mencatat keluar-masuk karung tepung di depan gudang Pasar Raya.",
		&"ibu_kota": "Salinan laporan lumbung barat tertata di meja perbendaharaan dan ruang peta Istana.",
		&"kbawah": "Warga lorong menunggu kiriman gandum yang sempat melambat akibat pemeriksaan ketat gerbang selatan.",
		&"_default": "Kabar peninjauan pajak Lumbung Barat oleh Istana menjadi bahan obrolan hangat di teras warga.",
	},
	"bm1_kuota_kompromi_aktif": {
		&"kpasar": "Lapak roti dan tepung di Pasar Raya buka penuh tanpa rebutan harga berkat kuota kompromi baru.",
		&"kpermukiman": "Halaman Balai Dewan tampak lebih lengang tanpa antrean protes harga pangan.",
		&"desa_pertanian": "Kereta gandum berangkat teratur dari lumbung Bu Prapti menuju Padang Angin dan kota.",
		&"_default": "Arus pangan antara lima desa dan Kota Lumina terasa lebih tertib sejak kuota kompromi berjalan.",
	},
	"bm1_jalur_pangan_terbuka": {
		&"kbawah": "Asap wangi bubur gandum mengepul lebih lama di depan Dapur Umum Guru Lestari sejak jalur pangan langsung dibuka.",
		&"desa_pertanian": "Petani barat mengemas karung tambahan setiap fajar untuk dikirim ke keluarga pekerja Kota Bawah.",
		&"kgate": "Penjaga gerbang memeriksa daftar muatan lebih rapat di pos selatan.",
		&"_default": "Kabar gotong royong gandum dari Desa Pertanian ke Kota Bawah menghangatkan obrolan warga hari ini.",
	},
	"bm2_kontrak_galih_aktif": {
		&"village": "Rak depan kios Bu Sari kembali penuh karung garam dan perkakas berkat kontrak terbatas Galih.",
		&"desa_ternak": "Kandang kuda beban Juragan Mahesa ramai oleh kusir kafilah resmi menuju selatan.",
		&"forest": "Bekas sepatu pengumpul swasta sesekali terlihat di tepi jalur utara dan diawasi Pemburu Raka.",
		&"_default": "Gerobak barang dari kontrak desa selatan membuat lalu lintas jalan kampung kembali hidup.",
	},
	"bm2_jalur_tikus_disegel": {
		&"desa_ternak": "Palang jaga baru Kapten Bratasena berdiri tegas menutup celah jalan tikus di tepi timur.",
		&"kgate": "Pos pemeriksaan gerbang jauh lebih tenang tanpa selisih peti gelap tengah malam.",
		&"road": "Kafilah resmi di Jalan Raya Lama melintas lebih aman bersama pengintai Balai Pemburu.",
		&"_default": "Suasana perbatasan timur terasa lebih hening sejak jalur penyelundupan kristal ditutup.",
	},
	"bm2_peti_bertanda_dilacak": {
		&"kpasar": "Pedagang kecil menata lapak lebih percaya diri setelah monopoli makelar gudang mulai disorot.",
		&"kakademi": "Meja kerja Kinanti penuh salinan catatan peti bertanda dan grafik pendar lentera timur.",
		&"ibu_kota": "Kasak-kusuk soal kuota bayangan perbendaharaan beredar pelan di serambi pelataran Istana.",
		&"_default": "Terungkapnya jejak peti kristal bertanda membuat warga makin jeli mengawasi muatan kota.",
	},
	"bm3_ekologi_pulih_keras": {
		&"desa_rempah": "Tabung lumut lumen di rak Nimas berpendar biru-teal lebih terang menjelang senja.",
		&"desa_pesisir": "Perahu nelayan Nahkoda Pandu pulang dengan keranjang Kakap Teluk segar dari air teluk yang jernih.",
		&"kakademi": "Peneliti herbologi menghemat botol kaca uji sambil mencatat pulihnya bunga lentera.",
		&"_default": "Tumbuhan cahaya dan air perairan selatan tampak lebih segar sejak kebocoran kristal lokal dihentikan.",
	},
	"bm3_manifes_timur_terbuka": {
		&"desa_pesisir": "Tumpukan kayu perbaikan perahu baru berjejer rapi di dermaga kayu Nahkoda Pandu.",
		&"kakademi": "Rektor Seno dan Kinanti menelaah salinan manifes Benua Timur di dekat rak arsip.",
		&"ibu_kota": "Paviliun Duta Soraya terbuka bagi pertukaran catatan cuaca dan gejala kristal bersama peneliti kota.",
		&"_default": "Kabar terbuka mengenai kondisi pelabuhan Benua Timur memperluas percakapan warga di sepanjang jalan dagang.",
	},
	"bm_nota_widya_diam": {
		&"kpermukiman": "Halaman Balai Dewan tampak lebih tenang usai pencairan gaji gerbang dan subsidi gandum, meski lentera kantor Widya masih menyala hingga larut.",
		&"kgate": "Penjaga pos berjaga rapi setelah gaji bulan ini cair, walau Kapten Bratasena menandai buku gerbang di baris peti bercap kuningan.",
		&"kpasar": "Karung tepung bersubsidi tertata rapi di lapak Pasar Raya sehingga pembeli pagi berbelanja tanpa desak-desakan.",
		&"_default": "Subsidi gandum dan gaji gerbang kota berjalan lancar, namun bisik-bisik soal peti bercap kuningan tetap terdengar di tepi jalan.",
	},
	"bm_nota_bratasena_buka": {
		&"kgate": "Peti bercap kuningan sitaan Kapten Bratasena dipajang di papan catatan gerbang; antrean kafilah kini diperiksa setara tanpa jalur istimewa.",
		&"kpasar": "Sejumlah lapak besar menahan nota kredit sejak Serikat Dagang membekukan pinjaman darurat Balai Dewan.",
		&"kpermukiman": "Juru tulis Balai Dewan lalu-lalang membawa buku kas tipis sementara warga taman memuji ketegasan penjaga gerbang.",
		&"_default": "Kabar pembongkaran peti gelap di gerbang kota menyebar cepat; kas kota mengetat sementara, namun kepercayaan warga pada aturan gerbang pulih.",
	},
	"bm_buku_publikasi_terbuka": {
		&"kakademi": "Meja kafe Pusat Pelajar dipenuhi salinan buku data tandingan Kinanti dan Pangeran Cakra yang dibaca ramai-ramai oleh pelajar.",
		&"kpasar": "Lapak minyak lampu dan garam mulai tenang kembali setelah sempat diserbu pembeli pasca publikasi buku data paku segel.",
		&"kbawah": "Lembaran ringkas catatan pendar lentera tertempel di dekat Dapur Umum Guru Lestari untuk dibaca pekerja lorong.",
		&"ibu_kota": "Papan pengumuman pelataran Istana memuat penjelasan terbuka Ratu Wali Nirmala dan Duta Soraya soal pertukaran data Benua Timur.",
		&"_default": "Salinan buku data terbuka dari Akademi Cahaya membuat warga lintas wilayah membicarakan kondisi paku segel dengan jauh lebih jujur.",
	},
	"bm_buku_protokol_terkendali": {
		&"kakademi": "Pelataran Akademi Cahaya berjalan tenang dan tertib di bawah protokol Rektor Seno, sementara pintu ruang riset gabungan dijaga rapat.",
		&"kpasar": "Lapak Pasar Raya ramai tanpa gejolak harga berkat ketenangan protokol Akademi dan Istana.",
		&"kbawah": "Kinanti terlihat duduk di bangku lorong Kota Bawah bersama Kang Jati mencatat sendiri pendar lentera setiap senja.",
		&"ibu_kota": "Kurir tertutup antara ruang Ratu Wali Nirmala dan paviliun Duta Soraya melintas tenang di pelataran Istana.",
		&"_default": "Pasar dan jalur desa berlangsung tenang di bawah protokol terkendali Akademi serta Istana, walau sebagian warga penasaran isi riset senyap tersebut.",
	},
	"bm_sendaru_reformasi_cakra": {
		&"ibu_kota": "Papan pengumuman pelataran Istana menampilkan dekrit reformasi wajib militer sukarela Pangeran Cakra beserta ringkasan audit barak.",
		&"village": "Pemuda Desa Lumina membantu memperbaiki pagar ladang dan berlatih bersama Penjaga Desa tanpa cemas surat tarik paksa.",
		&"desa_pertanian": "Ladang Lumbung Barat kembali ramai oleh petani muda yang tenang menggarap panen sejak wajib militer sukarela berlaku.",
		&"desa_ternak": "Kusir muda di kandang Juragan Mahesa menata kafilah penuh sambil menyiapkan kawalan berpasangan untuk jalur utara yang lebih lengang.",
		&"_default": "Wajah warga lima desa tampak lebih lega setelah reformasi wajib militer sukarela Pangeran Cakra disahkan di Ibu Kota.",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"ibu_kota": "Derap barisan Garda Surya dan kereta logistik Panglima Gandewa memenuhi poros Istana menuju koridor Benteng Sendaru.",
		&"road": "Patroli prajurit berbendera surya menjaga tikungan Jalan Raya Lama dengan ketat di sela antrean kereta ransum.",
		&"desa_pertanian": "Karung gandum berstempel logistik perbatasan menumpuk di depan lumbung Bu Prapti; petani menghemat perkakas usai setoran ransum berat.",
		&"desa_pesisir": "Rak ikan asap Nahkoda Pandu bekerja sejak subuh mengejar kuota perbekalan cepat untuk barak utara.",
		&"_default": "Patroli perbatasan di bawah Panglima Agung Gandewa terasa kokoh, namun warga desa saling membantu menghadapi beratnya beban ransum dan cukai.",
	},
	"bm_balai_mandiri_koperasi": {
		&"kgate": "Papan kontrak Balai Tapak Senja dipenuhi daftar iuran desa dan kafilah; Ketua Baskara menandai tiap panggilan yang ditanggapi lebih dulu.",
		&"desa_ternak": "Pemburu Dirga mampir di kandang Juragan Mahesa membawa kulit buruan dan jadwal jaga malam yang disepakati bersama peternak.",
		&"village": "Anak-anak desa menonton pemburu Balai berpamitan setelah warga menyumbang bekal lewat koperasi kecil di depan sumur.",
		&"_default": "Kabar koperasi Balai Pemburu membuat warga merasa punya pelindung sendiri, meski bilah pemburu tampak sudah tua.",
	},
	"bm_balai_piagam_garnisun": {
		&"kgate": "Peti baja berstempel Garnisun diturunkan di halaman Balai Tapak Senja sementara Perakit Lingga menghitung isinya.",
		&"ibu_kota": "Juru tulis Garnisun mencatat jadwal pos perbatasan di samping salinan piagam pasokan untuk Balai Pemburu.",
		&"road": "Pemburu berpiagam berjalan dalam regu rapi di Jalan Raya Lama, mendahulukan pos perbatasan sebelum belok ke desa.",
		&"_default": "Kabar piagam Garnisun membuat pemburu muda tenang soal upah, walau warga desa menunggu giliran bantuan lebih lama.",
	},
	"bm_kuil_rawat_warga": {
		&"lake": "Salinan panduan perawatan lentera Pendeta Elian tertata di pelataran Kuil Penjaga Cahaya untuk dibawa pulang perajin desa.",
		&"village": "Pak Besi menata dudukan pelita desa dengan panduan terbuka Pendeta Elian tanpa menunggu kurir kuota dari kota.",
		&"kpermukiman": "Halaman Katedral ramai oleh juru rawat yang membahas cara mencegah kebocoran serpihan ke pemburu liar usai panduan terbuka beredar.",
		&"kbawah": "Perajin lorong Kota Bawah membersihkan sendiri kaca lentera dekat Dapur Umum memakai catatan terbuka Kuil Danau Cermin.",
		&"_default": "Panduan terbuka perawatan lentera membuat warga lima desa lebih mandiri, meski Katedral dan Akademi cemas serpihan bocor ke pemburu liar.",
	},
	"bm_kuil_jaga_katedral": {
		&"lake": "Peti serpihan cadangan Kuil Penjaga Cahaya disegel dengan cap Katedral dan Akademi agar aman dari penjarah liar.",
		&"kpermukiman": "Lentera batu sepanjang Katedral dan Balai Dewan berpendar paling stabil di bawah penjagaan terpusat Uskup Vaelen.",
		&"kakademi": "Peneliti Akademi Cahaya membantu Rektor Seno menyusun jadwal kalibrasi lentera kota dan daftar kuota kiriman ke lima desa.",
		&"village": "Warga Desa Lumina menempel tanda di tiang pelita yang meredup sambil menunggu kurir kuota resmi dari Katedral.",
		&"_default": "Penjagaan terpusat Katedral dan Akademi membuat lentera kota stabil dan penjarah menjauh, walau desa luar kian bergantung pada kuota kiriman.",
	},
}


static func branch_daily_mood(region_id: StringName, gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var active: Array[String] = []
	for flag_key: String in BRANCH_DAILY_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_reg: Dictionary = BRANCH_DAILY_MOODS.get(flag_key, {}) as Dictionary
		var note: String = str(by_reg.get(region_id, by_reg.get(&"_default", "")))
		if not note.is_empty():
			active.append(note)
	if active.is_empty():
		return ""
	return active[posmod(maxi(1, gs.world_day) - 1, active.size())]


func _draw_ground_props(canvas: CanvasItem) -> void:
	var wet_boots: bool = _rain_intensity >= 0.15 or _puddle_wetness >= 0.25
	for d: Dictionary in _doors:
		var pos: Vector2 = d["pos"] as Vector2
		var x: float = roundf(pos.x)
		var y: float = roundf(pos.y)
		# Keset sabut hangat tepat di ambang pintu
		canvas.draw_rect(Rect2(x - 6.0, y, 12.0, 4.0), Color(0.32, 0.22, 0.13, 0.85))
		canvas.draw_rect(Rect2(x - 5.0, y + 1.0, 10.0, 2.0), Color(0.56, 0.42, 0.25, 0.90))
		var boots: int = int(d["boots"])
		if boots <= 0:
			continue
		var sd: int = int(d["seed"])
		for bi: int in boots:
			var bx: float = x + 8.0 + float(bi) * 6.0
			var by: float = y - 1.0 + float(bi % 2)
			_draw_boot_pair(canvas, bx, by, wet_boots, (sd + bi) % 3)

	# Gembor penyiram logam biru di samping kebun herbal akademi
	for gpos: Vector2 in _gardens:
		_draw_watering_can(canvas, roundf(gpos.x + 45.0), roundf(gpos.y - 5.0))


func _draw_boot_pair(canvas: CanvasItem, bx: float, by: float, wellies: bool, variant: int) -> void:
	# Bayangan tipis di bawah sepatu
	canvas.draw_rect(Rect2(bx - 1.0, by + 3.0, 6.0, 1.0), Color(0.08, 0.06, 0.05, 0.35))
	var main_col: Color
	var hi_col: Color
	if wellies:
		# Bot hujan karet hijau lumut ala Witchbrook
		main_col = Color(0.24, 0.50, 0.30, 1.0)
		hi_col = Color(0.46, 0.74, 0.50, 1.0)
	elif variant == 0:
		main_col = Color(0.44, 0.25, 0.14, 1.0)
		hi_col = Color(0.64, 0.40, 0.24, 1.0)
	elif variant == 1:
		main_col = Color(0.24, 0.28, 0.44, 1.0)
		hi_col = Color(0.42, 0.48, 0.68, 1.0)
	else:
		main_col = Color(0.48, 0.20, 0.22, 1.0)
		hi_col = Color(0.68, 0.36, 0.36, 1.0)
	var sole_col: Color = Color(0.16, 0.11, 0.08, 1.0)
	var h: float = 4.0 if wellies else 3.0
	var top_y: float = by + 3.0 - h
	# Sepatu kiri & kanan sejajar rapi dengan outline tipis agar tajam di atas batu paving
	var out_c: Color = Color(0.10, 0.08, 0.06, 0.92)
	for bi: int in 2:
		var sx: float = bx if bi == 0 else bx + 4.0
		canvas.draw_rect(Rect2(sx - 1.0, top_y - 1.0, 4.0, h + 2.0), out_c)
		canvas.draw_rect(Rect2(sx, top_y, 2.0, h), main_col)
		canvas.draw_rect(Rect2(sx, top_y, 1.0, 1.0), hi_col)
		canvas.draw_rect(Rect2(sx, by + 2.0, 2.0, 1.0), sole_col)


func _draw_watering_can(canvas: CanvasItem, wx: float, wy: float) -> void:
	# Bayangan tanah
	canvas.draw_rect(Rect2(wx - 4.0, wy + 5.0, 10.0, 2.0), Color(0.08, 0.07, 0.05, 0.32))
	var outline: Color = Color(0.12, 0.20, 0.30, 1.0)
	var body: Color = Color(0.26, 0.52, 0.74, 1.0)
	var hi: Color = Color(0.56, 0.80, 0.96, 1.0)
	var rim: Color = Color(0.84, 0.78, 0.60, 1.0)
	# Badan gembor (6x5 px)
	canvas.draw_rect(Rect2(wx - 3.0, wy, 7.0, 6.0), outline)
	canvas.draw_rect(Rect2(wx - 2.0, wy + 1.0, 5.0, 4.0), body)
	canvas.draw_rect(Rect2(wx - 2.0, wy + 1.0, 2.0, 2.0), hi)
	# Pegangan lengkung atas & belakang
	canvas.draw_rect(Rect2(wx - 2.0, wy - 2.0, 4.0, 1.0), outline)
	canvas.draw_rect(Rect2(wx - 4.0, wy, 1.0, 4.0), outline)
	# Moncong penyiram diagonal ke kanan atas + kepala rose kuning kuningan
	canvas.draw_rect(Rect2(wx + 4.0, wy + 2.0, 2.0, 1.0), body)
	canvas.draw_rect(Rect2(wx + 5.0, wy + 1.0, 2.0, 1.0), body)
	canvas.draw_rect(Rect2(wx + 6.0, wy, 2.0, 2.0), rim)


func _draw_overlay_props(canvas: CanvasItem) -> void:
	# 1) Meja kafe kampus (shaded alami): piring kue/teko & uap teh hangat
	var served: bool = is_cafe_served(_hour, _rain_intensity)
	if served:
		for ci: int in _cafes.size():
			var cp: Vector2 = _cafes[ci]
			var cx: float = roundf(cp.x)
			var cy: float = roundf(cp.y)
			var has_baked: bool = ci < _cafe_baked_art.size() and _cafe_baked_art[ci]
			if not has_baked:
				canvas.draw_rect(Rect2(cx - 3.0, cy - 19.0, 6.0, 3.0), Color(0.92, 0.90, 0.86, 0.96))
				canvas.draw_rect(Rect2(cx - 2.0, cy - 20.0, 4.0, 2.0), Color(0.76, 0.50, 0.24, 1.0))
				canvas.draw_rect(Rect2(cx - 1.0, cy - 21.0, 2.0, 1.0), Color(0.96, 0.84, 0.64, 1.0))
			# Uap teh halus naik dari 2 cangkir kafe (kiri & kanan)
			for cup_off: Vector2 in CUP_OFFSETS:
				for si: int in 2:
					var ph: float = fposmod(_t * 0.75 + float(ci) * 0.37 + float(si) * 0.5 + cup_off.x * 0.05, 1.0)
					var sx: float = roundf(cx + cup_off.x + sin(_t * 3.0 + float(si) * 2.1) * 1.2)
					var sy: float = roundf(cy + cup_off.y - ph * 6.0)
					var sa: float = (1.0 - ph) * 0.62
					canvas.draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(0.98, 0.96, 0.90, sa))

	# 2) Jemuran warga (shaded alami agar mengikuti cahaya malam; otomatis diangkat saat hujan / malam)
	var hung: bool = is_clothesline_hung(_hour, _rain_intensity, _puddle_wetness)
	for cl: Dictionary in _clotheslines:
		_draw_clothesline(canvas, cl["a"] as Vector2, cl["b"] as Vector2, int(cl["seed"]), hung)


func _draw_glow_overlay_props(canvas: CanvasItem) -> void:
	var h: float = fposmod(_hour, 24.0)
	# 1) Lilin meja kafe senja/malam (16:30-22:00, unshaded tajam di bawah CanvasModulate malam)
	if is_cafe_candle_lit(h, _rain_intensity):
		for ci: int in _cafes.size():
			var cp: Vector2 = _cafes[ci]
			var cx: float = roundf(cp.x)
			var cy: float = roundf(cp.y)
			var has_baked: bool = ci < _cafe_baked_art.size() and _cafe_baked_art[ci]
			var fl: float = 0.78 + 0.22 * sin(_t * 9.5 + float(ci) * 1.9)
			var lx: float = cx - 7.0 if has_baked else cx - 4.0
			var ly: float = cy - 23.0 if has_baked else cy - 28.0
			canvas.draw_rect(Rect2(lx - 2.0, ly - 3.0, 5.0, 5.0), Color(1.0, 0.76, 0.30, 0.22 * fl))
			canvas.draw_rect(Rect2(lx, ly, 1.0, 2.0), Color(0.96, 0.92, 0.82, 1.0))
			canvas.draw_rect(Rect2(lx, ly - 2.0, 1.0, 2.0), Color(1.0, 0.78, 0.24, 0.95 * fl))
			canvas.draw_rect(Rect2(lx, ly - 1.0, 1.0, 1.0), Color(1.0, 0.98, 0.84, 1.0))

	# 2) Kilau embun herba lembut di kebun herbal akademi (06:30-19:00 cerah)
	if not _gardens.is_empty() and h >= 6.5 and h < 19.0 and _rain_intensity < 0.45:
		for gpos: Vector2 in _gardens:
			for ki: int in 5:
				var cycle: float = fposmod(_t * 0.52 + float(ki) * 0.23, 1.0)
				if cycle > 0.42:
					continue
				var pulse: float = sin(cycle / 0.42 * PI)
				var gx: float = roundf(gpos.x - 28.0 + float((ki * 17) % 58))
				var gy: float = roundf(gpos.y - 46.0 + float((ki * 11) % 24) - cycle * 3.0)
				var col: Color = Color(0.84, 1.0, 0.68, pulse * 0.85) if ki % 2 == 0 else Color(1.0, 0.95, 0.62, pulse * 0.80)
				canvas.draw_rect(Rect2(gx, gy, 1.0, 1.0), col)
				if pulse > 0.55:
					canvas.draw_rect(Rect2(gx - 1.0, gy, 3.0, 1.0), Color(col.r, col.g, col.b, pulse * 0.35))
					canvas.draw_rect(Rect2(gx, gy - 1.0, 1.0, 3.0), Color(col.r, col.g, col.b, pulse * 0.35))

	# 3) Pendar bioluminesensi lumut lumen Nimas di Lapak Rempah (17:00-06:00)
	if not _lumen_racks.is_empty() and (h >= 17.0 or h < 6.0):
		for lpos: Vector2 in _lumen_racks:
			for li: int in 3:
				var pulse_l: float = 0.45 + 0.55 * sin(_t * 1.9 + float(li) * 1.7)
				var lx_m: float = roundf(lpos.x - 14.0 + float(li) * 14.0)
				var ly_m: float = roundf(lpos.y - 12.0 + float(li % 2) * 3.0)
				canvas.draw_rect(Rect2(lx_m - 1.0, ly_m - 1.0, 3.0, 3.0), Color(0.32, 0.86, 0.82, 0.24 * pulse_l))
				canvas.draw_rect(Rect2(lx_m, ly_m, 1.0, 1.0), Color(0.68, 0.98, 0.94, 0.80 * pulse_l))


func _draw_clothesline(canvas: CanvasItem, a: Vector2, b: Vector2, sd: int, hung: bool) -> void:
	var ax: float = roundf(a.x)
	var ay: float = roundf(a.y)
	var bx: float = roundf(b.x)
	var by: float = roundf(b.y)
	var post_col: Color = Color(0.38, 0.24, 0.14, 1.0)
	var post_hi: Color = Color(0.54, 0.36, 0.22, 1.0)
	var rope_col: Color = Color(0.76, 0.70, 0.58, 0.90)
	# Tiang kiri & kanan
	for pi: int in 2:
		var px: float = ax if pi == 0 else bx
		canvas.draw_rect(Rect2(px - 1.0, ay + 1.0, 4.0, 1.0), Color(0.08, 0.06, 0.05, 0.28))
		canvas.draw_rect(Rect2(px, ay - 13.0, 2.0, 14.0), post_col)
		canvas.draw_rect(Rect2(px, ay - 13.0, 1.0, 13.0), post_hi)
	# Tali jemuran melendut
	var span: float = bx - ax
	var steps: int = maxi(6, int(span * 0.5))
	for si: int in steps:
		var u: float = float(si) / float(steps)
		var rx: float = roundf(lerpf(ax + 1.0, bx, u))
		var ry: float = roundf(lerpf(ay, by, u) - 12.0 + sin(u * PI) * 2.4)
		canvas.draw_rect(Rect2(rx, ry, 2.0, 1.0), rope_col)
	if not hung:
		return
	for ci: int in 3:
		var u: float = 0.22 + float(ci) * 0.28
		var cx: float = roundf(lerpf(ax + 1.0, bx, u))
		var cy: float = roundf(lerpf(ay, by, u) - 11.0 + sin(u * PI) * 2.4)
		var sway: float = roundf(sin(_t * 2.6 + float(sd) + float(ci) * 1.4) * 0.85)
		var col: Color = CLOTH_COLORS[(sd + ci) % CLOTH_COLORS.size()]
		var shade: Color = col.darkened(0.24)
		var cw: float = 6.0 if ci != 1 else 5.0
		var ch: float = 7.0 if ci == 0 else 6.0
		# Jepitan jemuran + kain berkibar halus
		canvas.draw_rect(Rect2(cx - 2.0, cy - 1.0, 1.0, 1.0), post_col)
		canvas.draw_rect(Rect2(cx + cw - 3.0, cy - 1.0, 1.0, 1.0), post_col)
		canvas.draw_rect(Rect2(cx - 2.0, cy, cw, 3.0), col)
		canvas.draw_rect(Rect2(cx - 2.0 + sway, cy + 3.0, cw, ch - 3.0), col)
		canvas.draw_rect(Rect2(cx - 2.0 + sway, cy + ch - 1.0, cw, 1.0), shade)

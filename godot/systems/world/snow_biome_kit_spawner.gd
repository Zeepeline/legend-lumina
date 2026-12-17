class_name SnowBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling unik bioma salju Puncak Beku (Tugas T5, dipoles W11):
## Menambahkan gapura Fosil Rusuk Tulang Naga, Tungku Obor Kuno Penjaga Cahaya, Kereta Luncur Kafilah
## Tapal Salju, Tumpukan Batu Penunjuk Pendaki (Cairn), & Rumpun Kristal Es secara idempoten tanpa
## menyentuh snow.tscn langsung.
##
## Kanon cerita (MASTER_STORY_CANON_CONTRACT):
## - Relief pada batang Tungku Obor Kuno memahat Selene, Penjaga Cahaya terakhir, memegang kunci
##   Ordo yang polanya sama persis dengan Kepingan Lencana Kuningan Ordo (bandul kusam) di saku Arka.
##   Teks relief ada di `dlg_snow_brazier_2` (lumina.csv). Lencana itu benda fisik biasa peninggalan
##   Ordo, bukan benda sihir atau tanda tubuh ajaib.
## - Naga Es Kryos BUKAN makhluk jahat: ia terbangun oleh getaran bawah tanah lalu ditenangkan Arka
##   bersama Penjaga Nila (flag `boss_kryos`). Setelah itu badai puncak mereda dan jalur dagang gunung
##   (Tapal Salju <-> celah timur Lembah Besi) pulih; teks properti di bawah ikut berubah keadaan.
##
## Format teks per entri (semua opsional):
##   lore_key / lore_fb   = teks dasar (kunci CSV + teks kanonik cadangan bila kunci belum ada)
##   pre_key  / pre_fb    = kalimat tambahan SEBELUM `state_flag` aktif
##   post_key / post_fb   = kalimat tambahan SESUDAH `state_flag` aktif

const STORM_CALMED_FLAG: String = "boss_kryos"


## Menyegarkan teks pemeriksaan saat flag cerita berubah (GameStateStore.set_flag memancarkan
## `quest_updated`), mis. tepat setelah Kryos ditenangkan, tanpa perlu memuat ulang peta.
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
			target.inspect_text = SnowBiomeKitSpawner._compose_lore(spec)

const TEX_BRAZIER: Texture2D = preload("res://assets/art/props/snow_ancient_brazier.png")
const TEX_RIB_ARCH: Texture2D = preload("res://assets/art/props/snow_dragon_rib_arch.png")
const TEX_SLED: Texture2D = preload("res://assets/art/props/snow_tapal_sled.png")
const TEX_CAIRN: Texture2D = preload("res://assets/art/props/snow_wayfinder_cairn.png")
const TEX_ICE: Texture2D = preload("res://assets/art/props/snow_ice_cluster.png")
const SHIMMER_SHADER: Shader = preload("res://systems/world/shimmer_glow.gdshader")

static var _shared_ice_shimmer_mat: ShaderMaterial = null


static func get_shared_ice_shimmer_material() -> ShaderMaterial:
	if _shared_ice_shimmer_mat == null:
		var mat: ShaderMaterial = ShaderMaterial.new()
		mat.shader = SHIMMER_SHADER
		mat.set_shader_parameter(&"shine_color", Color(0.88, 0.99, 1.0, 1.0))
		mat.set_shader_parameter(&"shine_strength", 0.55)
		mat.set_shader_parameter(&"cycle_seconds", 3.6)
		mat.set_shader_parameter(&"band_width", 0.18)
		mat.set_shader_parameter(&"pulse_strength", 0.10)
		_shared_ice_shimmer_mat = mat
	return _shared_ice_shimmer_mat


class IceShimmerSync extends Node:
	var target_sprite: Sprite2D = null

	func _enter_tree() -> void:
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if not EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.connect(_on_quality_changed)
		_apply(GameStateStore.ref == null or GameStateStore.ref.visual_quality_high)

	func _exit_tree() -> void:
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"visual_quality_changed"):
			if EventsBus.ref.visual_quality_changed.is_connected(_on_quality_changed):
				EventsBus.ref.visual_quality_changed.disconnect(_on_quality_changed)

	func _on_quality_changed(high: bool) -> void:
		_apply(high)

	func _apply(high: bool) -> void:
		if target_sprite != null and is_instance_valid(target_sprite):
			target_sprite.material = SnowBiomeKitSpawner.get_shared_ice_shimmer_material() if high else null


class BrazierFlameAura extends Node2D:
	const REDRAW_STEP: float = 0.066

	var flag_name: String = ""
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
		var is_lit: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (6.2 if is_lit else 3.0))
		var r_outer: float = roundf((15.0 if is_lit else 8.0) + pulse * 2.0)
		var a_outer: float = (0.14 if is_lit else 0.09) + pulse * 0.04
		var center: Vector2 = Vector2(0.0, -28.0)
		# Pendar cahaya api piksel bertingkat tajam (0 draw_circle buram)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, r_outer, roundf(r_outer * 0.88), Color(1.0, 0.64, 0.20, a_outer))
		if is_lit:
			var r_mid: float = roundf(10.0 + pulse * 1.5)
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -29.0), r_mid, roundf(r_mid * 0.9), Color(1.0, 0.78, 0.28, 0.20 + pulse * 0.05))
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, Vector2(0.0, -29.0), 5.0 + roundf(pulse), 5.0, Color(1.0, 0.94, 0.58, 0.42))
			# Lidah api piksel di mulut tungku + bara naik 1-px
			var sway: float = roundf(sin(_t * 9.0) * 1.0)
			draw_rect(Rect2(-2.0, -31.0, 5.0, 3.0), Color(1.0, 0.72, 0.22, 0.92))
			draw_rect(Rect2(-1.0 + sway, -33.0, 3.0, 3.0), Color(1.0, 0.94, 0.56, 0.96))
			draw_rect(Rect2(sway, -34.0, 1.0, 1.0), Color(1.0, 0.99, 0.86, 0.96))
			for i: int in 3:
				var p: float = fmod(_t * 0.9 + float(i) * 0.33, 1.0)
				var sx: float = roundf(sin(p * TAU + float(i) * 1.7) * 3.0)
				var sy: float = roundf(-32.0 - p * 10.0)
				draw_rect(Rect2(sx, sy, 1.0, 1.0), Color(1.0, 0.90, 0.48, (1.0 - p) * 0.88))


## Teks bersama Tumpukan Batu Penunjuk (dipakai beberapa cairn sekaligus).
const CAIRN_TEXT_1: Dictionary = {
	"lore_key": "snow_poi_cairn_1",
	"lore_fb": "Batu penunjuk berpita merah buatan pemandu Tapal Salju untuk menandai tepian jembatan es saat badai turun.",
	"state_flag": STORM_CALMED_FLAG,
	"pre_key": "snow_poi_cairn_1_pre",
	"pre_fb": "Pitanya membeku kaku dihantam angin puncak; rombongan dagang gunung belum berani melintas ke utara.",
	"post_key": "snow_poi_cairn_1_post",
	"post_fb": "Pitanya kembali merah segar. Para pemandu merawat jalur ini lagi sejak badai puncak mereda dan kafilah gunung mulai melintas.",
}
const CAIRN_TEXT_2: Dictionary = {
	"lore_key": "snow_poi_cairn_2",
	"lore_fb": "Tumpukan batu penanda jalur timur. Penggembala kambing salju mengikat kain merah agar tetap terlihat di tengah kabut putih.",
	"state_flag": STORM_CALMED_FLAG,
	"pre_key": "snow_poi_cairn_2_pre",
	"pre_fb": "Salju menimbun separuh tumpukannya; jalur tukar wol dan besi menuju celah timur sementara terputus oleh badai.",
	"post_key": "snow_poi_cairn_2_post",
	"post_fb": "Jejak kambing salju dan bekas bilah kereta luncur kembali menapaki jalur dagang timur menuju Lembah Besi.",
}
const CAIRN_TEXT_3: Dictionary = {
	"lore_key": "snow_poi_cairn_3",
	"lore_fb": "Penanda lereng tengah Puncak Beku. Ikuti deretan pita merah agar tidak tersesat mendekati jurang sungai beku.",
	"state_flag": STORM_CALMED_FLAG,
	"pre_key": "snow_poi_cairn_3_pre",
	"pre_fb": "Kabut putih di lereng ini begitu tebal sampai pita merah berikutnya nyaris tak terlihat.",
	"post_key": "snow_poi_cairn_3_post",
	"post_fb": "Kabut di lereng ini sudah jauh menipis; deretan pita merah terlihat sampai ke punggung bukit.",
}
const CAIRN_TEXT_4: Dictionary = {
	"lore_key": "snow_poi_cairn_4",
	"lore_fb": "Batu penunjuk terakhir menjelang pelataran puncak tempat Naga Es Kryos tertidur sejak zaman dahulu.",
	"state_flag": STORM_CALMED_FLAG,
	"pre_key": "snow_poi_cairn_4_pre",
	"pre_fb": "Batu-batunya bergetar halus. Ada sesuatu di balik puncak yang gelisah, terusik getaran dari bawah tanah.",
	"post_key": "snow_poi_cairn_4_post",
	"post_fb": "Kryos kembali tenang. Badai yang dulu menutup puncak kini tinggal hembusan dingin biasa.",
}
## Teks Rumpun Kristal Es Puncak.
const ICE_TEXT: Dictionary = {
	"lore_key": "snow_poi_ice_lore",
	"lore_fb": "Prisma es jernih kebiruan yang membeku abadi oleh sisa resonansi kristal utara.",
	"state_flag": STORM_CALMED_FLAG,
	"pre_key": "snow_poi_ice_pre",
	"pre_fb": "Sesekali permukaannya berdengung pelan, ikut bergetar bersama tanah di bawah salju.",
	"post_key": "snow_poi_ice_post",
	"post_fb": "Sejak badai mereda, kilaunya tenang dan tak lagi berdenyut gelisah.",
}


const ENTRIES: Array[Dictionary] = [
	# 2 Gapura Fosil Rusuk Tulang Naga (pemain dapat berjalan melewati tengah gapura)
	{
		"id": "rib_gate_south",
		"kind": "rib_arch",
		"pos": Vector2(576.0, 920.0),
		"title_key": "snow_poi_rib_title",
		"lore_key": "snow_poi_rib_south_lore",
		"lore_fb": "Sepasang tulang rusuk raksasa membatu di gerbang salju. Dari deretan fosil purba inilah nama Pegunungan Tulang Naga berasal.",
		"state_flag": STORM_CALMED_FLAG,
		"pre_key": "snow_poi_rib_south_pre",
		"pre_fb": "Salju menumpuk tinggi di sela rusuknya. Kafilah Tapal Salju memilih menunggu di bawah sampai badai puncak reda.",
		"post_key": "snow_poi_rib_south_post",
		"post_fb": "Kini salju turun pelan di sela rusuknya. Sejak Kryos kembali tenang, kereta luncur kafilah lewat gerbang ini lagi tanpa menunggu badai.",
	},
	{
		"id": "rib_gate_north",
		"kind": "rib_arch",
		"pos": Vector2(612.0, 304.0),
		"title_key": "snow_poi_rib_title",
		"lore_key": "snow_poi_rib_north_lore",
		"lore_fb": "Fosil rusuk purba di ambang sarang puncak. Konon naga-naga zaman Perang Akar pernah menjaga langit utara bersama para Penjaga Cahaya.",
		"state_flag": STORM_CALMED_FLAG,
		"pre_key": "snow_poi_rib_north_pre",
		"pre_fb": "Tanah di bawah kakimu bergetar pelan, dan angin dari arah sarang menderu tanpa jeda.",
		"post_key": "snow_poi_rib_north_post",
		"post_fb": "Angin di ambang sarang tak lagi menderu. Pemandu Tapal Salju mulai berani mengantar pendaki sampai ke sini.",
	},
	# 2 Tungku Obor Kuno Penjaga Cahaya: ritual obor + relief Selene memegang kunci Ordo yang identik
	# dengan Kepingan Lencana Kuningan Ordo milik Arka (dialog relief: dlg_snow_brazier_1/2).
	{
		"id": "snow_south",
		"kind": "brazier",
		"pos": Vector2(488.0, 1016.0),
		"flag": "snow_brazier_south_lit",
		"title_key": "snow_poi_brazier_title",
	},
	{
		"id": "snow_north",
		"kind": "brazier",
		"pos": Vector2(864.0, 528.0),
		"flag": "snow_brazier_north_lit",
		"title_key": "snow_poi_brazier_title",
	},
	# 2 Kereta Luncur Kafilah Tapal Salju (1 petunjuk lore investigasi, 1 cerita jalur Lembah Besi)
	{
		"id": "tapal_sled",
		"kind": "sled_clue",
		"pos": Vector2(208.0, 576.0),
		"title_key": "snow_poi_sled_title",
	},
	{
		"id": "sled_supply_east",
		"kind": "sled_inspect",
		"pos": Vector2(1064.0, 624.0),
		"title_key": "snow_poi_sled_east_title",
		"lore_key": "snow_poi_sled_east_lore",
		"lore_fb": "Kereta luncur pengangkut kayu cemara dan perkakas besi yang biasa melintasi celah timur antara Tapal Salju dan Lembah Besi.",
		"state_flag": STORM_CALMED_FLAG,
		"pre_key": "snow_poi_sled_east_pre",
		"pre_fb": "Muatannya setengah tertimbun salju. Kusirnya turun lebih dulu sebelum badai berikutnya datang, dan belum kembali.",
		"post_key": "snow_poi_sled_east_post",
		"post_fb": "Tali kekangnya baru diganti dan muatannya penuh lagi. Sejak badai puncak mereda, jalur dagang celah timur menuju Lembah Besi kembali ramai.",
	},
	# 8 Tumpukan Batu Penunjuk Pendaki (Wayfinder Cairn berpita merah)
	{"id": "cairn_s_west", "kind": "cairn", "pos": Vector2(424.0, 1056.0), "text": CAIRN_TEXT_1},
	{"id": "cairn_se", "kind": "cairn", "pos": Vector2(912.0, 984.0), "text": CAIRN_TEXT_2},
	{"id": "cairn_bridge_w", "kind": "cairn", "pos": Vector2(596.0, 828.0), "text": CAIRN_TEXT_1},
	{"id": "cairn_bridge_e", "kind": "cairn", "pos": Vector2(896.0, 816.0), "text": CAIRN_TEXT_2},
	{"id": "cairn_mid_w", "kind": "cairn", "pos": Vector2(448.0, 664.0), "text": CAIRN_TEXT_3},
	{"id": "cairn_mid_e", "kind": "cairn", "pos": Vector2(944.0, 664.0), "text": CAIRN_TEXT_3},
	{"id": "cairn_upper_e", "kind": "cairn", "pos": Vector2(1012.0, 336.0), "text": CAIRN_TEXT_4},
	{"id": "cairn_summit_w", "kind": "cairn", "pos": Vector2(580.0, 196.0), "text": CAIRN_TEXT_4},
	# 6 Rumpun Kristal Es Puncak berkilau
	{"id": "ice_sw", "kind": "ice", "pos": Vector2(264.0, 920.0)},
	{"id": "ice_se", "kind": "ice", "pos": Vector2(984.0, 1056.0)},
	{"id": "ice_mid_w", "kind": "ice", "pos": Vector2(352.0, 744.0)},
	{"id": "ice_nw", "kind": "ice", "pos": Vector2(248.0, 448.0)},
	{"id": "ice_ne", "kind": "ice", "pos": Vector2(1080.0, 264.0)},
	{"id": "ice_summit_e", "kind": "ice", "pos": Vector2(820.0, 196.0)},
]


static func attach_to_snow(target: Node2D) -> int:
	if target == null:
		return 0
	var spawned: int = 0
	for spec: Dictionary in ENTRIES:
		var sid: String = str(spec["id"])
		var nname: String = "SnowKit_%s" % sid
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
	var lore_spec: Dictionary = spec

	match kind:
		"rib_arch":
			spr.texture = TEX_RIB_ARCH
			spr.offset = Vector2(0.0, -19.0)
			# Dua kolisi pangkal kiri & kanan agar celah tengah 20 px bisa dilewati pemain
			for side_x: float in [-15.0, 15.0]:
				var cs_r: CollisionShape2D = CollisionShape2D.new()
				var sh_r: RectangleShape2D = RectangleShape2D.new()
				sh_r.size = Vector2(12.0, 8.0)
				cs_r.shape = sh_r
				cs_r.position = Vector2(side_x, -2.0)
				body.add_child(cs_r)
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				_compose_lore(spec),
				26.0
			)
		"brazier":
			spr.texture = TEX_BRAZIER
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			var aura: BrazierFlameAura = BrazierFlameAura.new()
			aura.name = "BrazierFlameAura"
			aura.flag_name = str(spec.get("flag", ""))
			body.add_child(aura)
			ia.configure(
				"ancient_brazier",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"sled_clue":
			spr.texture = TEX_SLED
			spr.offset = Vector2(0.0, -10.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				26.0
			)
		"sled_inspect":
			spr.texture = TEX_SLED
			spr.offset = Vector2(0.0, -10.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				_compose_lore(spec),
				26.0
			)
		"cairn":
			spr.texture = TEX_CAIRN
			spr.offset = Vector2(0.0, -12.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("snow_poi_cairn_title"),
				_compose_lore(spec),
				22.0
			)
		_:
			spr.texture = TEX_ICE
			lore_spec = ICE_TEXT
			spr.offset = Vector2(0.0, -13.0)
			if GameStateStore.ref == null or GameStateStore.ref.visual_quality_high:
				spr.material = get_shared_ice_shimmer_material()
			var ice_sync: IceShimmerSync = IceShimmerSync.new()
			ice_sync.name = "IceShimmerSync"
			ice_sync.target_sprite = spr
			body.add_child(ice_sync)
			_add_rect_col(body, Vector2(14.0, 8.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("snow_poi_ice_title"),
				_compose_lore(ICE_TEXT),
				22.0
			)

	body.add_child(spr)
	body.add_child(ia)
	_attach_state_sync(body, ia, lore_spec)
	return body


static func _attach_state_sync(body: StaticBody2D, ia: WorldPropInteractable, lore_spec: Dictionary) -> void:
	if ia.env_kind != "inspect":
		return
	var has_state: bool = lore_spec.has("state_flag")
	if not has_state and lore_spec.has("text"):
		has_state = (lore_spec["text"] as Dictionary).has("state_flag")
	if not has_state:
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
	return gs != null and bool(gs.flags.get(flag_name, false))


## Susun teks pemeriksaan: teks dasar + kalimat keadaan (sebelum/sesudah `state_flag`).
## Entri boleh menitipkan teks bersama lewat kunci "text" (mis. CAIRN_TEXT_1).
static func _compose_lore(spec_in: Dictionary) -> String:
	var spec: Dictionary = spec_in
	if spec_in.has("text"):
		spec = spec_in.merged(spec_in["text"] as Dictionary)
	var base: String = _txt(str(spec.get("lore_key", "")), str(spec.get("lore_fb", "")))
	var state_flag: String = str(spec.get("state_flag", ""))
	var extra: String = ""
	if not state_flag.is_empty():
		if _flag_on(state_flag):
			extra = _txt(str(spec.get("post_key", "")), str(spec.get("post_fb", "")))
		else:
			extra = _txt(str(spec.get("pre_key", "")), str(spec.get("pre_fb", "")))
	if extra.is_empty():
		return _sanitize(base)
	return _sanitize(("%s %s" % [base, extra]).strip_edges())


static func _sanitize(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func _add_rect_col(body: StaticBody2D, sz: Vector2, off: Vector2) -> void:
	var cs: CollisionShape2D = CollisionShape2D.new()
	var sh: RectangleShape2D = RectangleShape2D.new()
	sh.size = sz
	cs.shape = sh
	cs.position = off
	body.add_child(cs)

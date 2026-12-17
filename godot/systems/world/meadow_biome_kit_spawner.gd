class_name MeadowBiomeKitSpawner
extends RefCounted
## Kit properti & environmental storytelling Lumbung Padang Angin
## serta Gerbang Terowongan Rel Lembah Besi (Gua Batu), Gelombang Keenam (dipoles W11):
## - 2 Tiang Lonceng Angin Sabana (penanda arah angin gilingan & penenang ternak Padang Angin)
## - 2 Orang-orangan Sawah penjaga ladang Pak Joko & Darma (saksi sengketa batas lahan)
## - 2 Gerobak Karung Gandum berstempel lumbung kincir Padang Angin (benang Rantai Pangan & Pajak)
## - 12 Gulungan Jerami Gandum emas di tepi ladang & sabana
## - 5 Patok Angin penanda jalur kafilah Padang Angin (sebagian jadi titik pantau Pengintai Lintang)
## - 1 Gerbang Terowongan Rel Lembah Besi bersegel rantai di ruang timur Gua Batu
## Dipasang secara idempoten tanpa menyentuh meadow.tscn maupun cave.tscn.
##
## Kanon cerita (MASTER_STORY_CANON_CONTRACT):
## - Sengketa batas ladang Pak Joko & Darma dipicu patok kredit lahan berlak merah dari utusan Serikat
##   Dagang Simpang Rantau, tepat saat pajak panen & ransum istana naik (flag `meadow_boundary_inspected`,
##   `meadow_darma_heard`; patok bukti sendiri dipasang di luar kit ini sebagai `meadow_boundary_marker`).
## - Pengintai Lintang (Balai Pemburu Tapak Senja) memantau pergeseran migrasi monster dari timur laut,
##   menjauhi getaran Gua Batu; catatannya kelak dicocokkan Kinanti di Akademi.
##
## Format teks per entri (semua opsional):
##   lore_key / lore_fb   = teks dasar (kunci CSV + teks kanonik cadangan bila kunci belum ada)
##   pre_key  / pre_fb    = kalimat tambahan SEBELUM `state_flag` aktif
##   post_key / post_fb   = kalimat tambahan SESUDAH `state_flag` aktif
##   note_key / note_fb   = kalimat tambahan yang selalu tampil

const BOUNDARY_RESOLVED_FLAG: String = "meadow_darma_heard"
const CAVE_CALMED_FLAG: String = "boss_golemk"
const CHIMES_TUNED_FLAG: String = "meadow_chimes_harmonized"


## Menyegarkan teks pemeriksaan saat flag cerita berubah (mis. setelah sengketa batas ladang,
## penyelarasan lonceng angin, atau Golem Purba Gua Batu tuntas) tanpa perlu memuat ulang peta.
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
			target.inspect_text = MeadowBiomeKitSpawner._compose_lore(spec)

const TEX_HAY_BALE: Texture2D = preload("res://assets/art/props/meadow_hay_bale.png")
const TEX_SCARECROW: Texture2D = preload("res://assets/art/props/meadow_scarecrow.png")
const TEX_GRAIN_CART: Texture2D = preload("res://assets/art/props/meadow_grain_cart.png")
const TEX_WIND_CHIME: Texture2D = preload("res://assets/art/props/meadow_wind_chime.png")
const TEX_CAVE_GATE: Texture2D = preload("res://assets/art/props/cave_sealed_gate.png")


class WindChimeRibbonAura extends Node2D:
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
		_vis_notifier.rect = Rect2(-24.0, -42.0, 48.0, 48.0)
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
		var is_tuned: bool = gs != null and bool(gs.flags.get(flag_name, false))
		var pulse: float = 0.5 + 0.5 * sin(_t * (4.8 if is_tuned else 2.6))
		var center: Vector2 = Vector2(3.0, -22.0)
		var glow_r: float = roundf((12.0 if is_tuned else 7.0) + pulse * 1.5)
		var glow_col: Color = Color(1.0, 0.86, 0.38, 0.14 + pulse * 0.05) if is_tuned else Color(0.54, 0.90, 0.92, 0.10 + pulse * 0.04)
		# Halo angin piksel berlapis tajam (0 draw_circle buram)
		ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, glow_r, roundf(glow_r * 0.85), glow_col)
		if is_tuned:
			ExplorationJuiceFx.draw_pixel_filled_ellipse(self, center, 6.0, 5.0, Color(1.0, 0.95, 0.62, 0.28 + pulse * 0.08))
			ExplorationJuiceFx.draw_pixel_ellipse(self, center, glow_r + 1.0, roundf(glow_r * 0.85) + 1.0, Color(0.74, 0.98, 0.94, 0.34 + pulse * 0.18), 20)
		# Pita angin & kelopak gandum kecil 1-2 px melayang lembut mengikuti hembusan angin
		var sway: float = roundf(sin(_t * 3.4) * 2.0)
		draw_rect(Rect2(5.0 + sway, -12.0, 2.0, 1.0), Color(0.50, 0.94, 0.92, 0.88))
		draw_rect(Rect2(6.0 + sway, -11.0, 2.0, 1.0), Color(0.74, 0.98, 0.96, 0.65))
		if is_tuned:
			for i: int in 3:
				var p: float = fmod(_t * 0.65 + float(i) * 0.33, 1.0)
				var px_x: float = roundf(3.0 + p * 14.0)
				var px_y: float = roundf(-23.0 + sin(p * TAU + float(i)) * 3.0)
				draw_rect(Rect2(px_x, px_y, 1.0, 1.0), Color(1.0, 0.92, 0.48, (1.0 - p) * 0.88))


## Teks bersama 5 Patok Angin Padang Angin (termasuk jalur pantauan Pengintai Lintang).
const POST_TEXT_1: Dictionary = {
	"lore_key": "meadow_poi_post_1",
	"lore_fb": "Tiang penunjuk arah angin sabana: pita pirusnya menuntun kafilah agar tetap berada di jalur aman menuju Jalan Raya Lama.",
	"state_flag": CHIMES_TUNED_FLAG,
	"pre_key": "meadow_poi_post_1_pre",
	"pre_fb": "Di batangnya tergores tanda kecil milik Pengintai Lintang untuk mencatat arah hembusan angin dan jam aman jalur kafilah.",
	"post_key": "meadow_poi_post_1_post",
	"post_fb": "Sejak dua tiang lonceng angin Padang Angin diselaraskan, pita pirusnya berkibar teratur mengikuti arah angin gilingan.",
}
const POST_TEXT_2: Dictionary = {
	"lore_key": "meadow_poi_post_2",
	"lore_fb": "Patok angin lereng timur laut: hembusan dingin dari utara bertemu angin hangat sabana tepat di mulut jalur Gua Batu.",
	"state_flag": CAVE_CALMED_FLAG,
	"pre_key": "meadow_poi_post_2_pre",
	"pre_fb": "Di sini tergores panah pantauan Pengintai Lintang: kawanan serigala belakangan lari ke selatan menjauhi getaran tambang Gua Batu.",
	"post_key": "meadow_poi_post_2_post",
	"post_fb": "Catatan torehan Pengintai Lintang masih jelas di kayu tiang, namun getaran dari arah Gua Batu kini jauh mereda.",
}
const POST_TEXT_3: Dictionary = {
	"lore_key": "meadow_poi_post_3",
	"lore_fb": "Patok batas selatan Padang Angin yang menandai peralihan rumput gandum menuju Hutan Lumina dan Rawa Senja.",
	"note_key": "meadow_poi_post_3_note",
	"note_fb": "Di sisi bawahnya ada torehan kode lapangan Balai Pemburu Tapak Senja, bekas tukar catatan Pengintai Lintang dan Pemburu Raka.",
}
## Teks Gulungan Jerami Gandum Padang Angin (reaktif terhadap sengketa patok ladang Pak Joko).
const BALE_TEXT: Dictionary = {
	"lore_key": "meadow_poi_bale_lore",
	"lore_fb": "Gulungan jerami emas hasil panen Padang Angin yang diikat rapi dengan tali rami kering beraroma hangat.",
	"state_flag": BOUNDARY_RESOLVED_FLAG,
	"pre_key": "meadow_poi_bale_pre",
	"pre_fb": "Sebagian jerami di tepi timur dibiarkan menumpuk sejak patok baru Serikat Dagang dan naiknya pajak gilingan membebani ladang Pak Joko.",
	"post_key": "meadow_poi_bale_post",
	"post_fb": "Ikatan jerami kembali tertata rapi di tepi ladang sejak sengketa patok antara Pak Joko dan Darma terjernihkan.",
}

# 2 Tiang Lonceng Angin Sabana: penanda arah angin gilingan & penenang ternak (dialog dlg_meadow_chime_1/2)
const MEADOW_ENTRIES: Array[Dictionary] = [
	{
		"id": "meadow_chime_west",
		"kind": "wind_chime_ritual",
		"pos": Vector2(438.0, 470.0),
		"flag": "meadow_chime_west_tuned",
		"title_key": "meadow_poi_chime_title",
	},
	{
		"id": "meadow_chime_east",
		"kind": "wind_chime_ritual",
		"pos": Vector2(1081.0, 360.0),
		"flag": "meadow_chime_east_tuned",
		"title_key": "meadow_poi_chime_title",
	},
	# 2 Orang-orangan Sawah penjaga ladang Padang Angin
	{
		"id": "scarecrow_west",
		"kind": "scarecrow",
		"pos": Vector2(238.0, 439.0),
		"title_key": "meadow_poi_scarecrow_title",
		"lore_key": "meadow_poi_scarecrow_w_lore",
		"lore_fb": "Orang-orangan sawah bertopi jerami buatan Pak Joko untuk menjaga petak gandum barat dari burung pematuk bulir.",
		"state_flag": BOUNDARY_RESOLVED_FLAG,
		"pre_key": "meadow_poi_scarecrow_w_pre",
		"pre_fb": "Topinya miring ke timur, seolah ikut menatap patok kayu baru yang memotong ladang keluarga Pak Joko.",
		"post_key": "meadow_poi_scarecrow_w_post",
		"post_fb": "Topinya sudah dibetulkan lagi. Pak Joko tampak lebih tenang menggarap petak barat sejak urusan patok itu terang.",
	},
	{
		"id": "scarecrow_east",
		"kind": "scarecrow",
		"pos": Vector2(592.0, 280.0),
		"title_key": "meadow_poi_scarecrow_title",
		"lore_key": "meadow_poi_scarecrow_e_lore_v2",
		"lore_fb": "Orang-orangan sawah bersyal merah di batas timur ladang. Pak Joko dan Darma dulu memasangnya bersama sebagai batas yang disepakati bertetangga.",
		"state_flag": BOUNDARY_RESOLVED_FLAG,
		"pre_key": "meadow_poi_scarecrow_e_pre",
		"pre_fb": "Tak jauh darinya kini tertancap patok berlak merah Serikat Dagang yang memotong batas lama itu. Syal merahnya jadi tampak seperti garis sengketa.",
		"post_key": "meadow_poi_scarecrow_e_post",
		"post_fb": "Setelah ulah juru kredit Serikat Dagang Simpang Rantau terbongkar, syal merahnya kembali jadi tanda rukun dua keluarga.",
	},
	# 2 Gerobak Karung Gandum lumbung kincir Padang Angin (jatah pajak panen & jalur pantauan timur)
	{
		"id": "cart_kincir_south",
		"kind": "grain_cart",
		"pos": Vector2(464.0, 560.0),
		"title_key": "meadow_poi_cart_title",
		"lore_key": "meadow_poi_cart_s_lore",
		"lore_fb": "Karung-karung gandum kering berstempel lumbung kincir Padang Angin yang siap diangkut kafilah menuju Desa Lumina dan Dapur Kota Bawah.",
		"note_key": "meadow_poi_cart_s_note",
		"note_fb": "Beberapa karung diberi tanda arang kecil: gandum kiriman Bu Prapti yang disisihkan lebih dulu sebelum petugas pajak dan tengkulak Saudagar Prawira datang menghitung.",
	},
	{
		"id": "cart_east_road",
		"kind": "grain_cart",
		"pos": Vector2(964.0, 380.0),
		"title_key": "meadow_poi_cart_title",
		"lore_key": "meadow_poi_cart_e_lore",
		"lore_fb": "Gerobak cadangan di simpang timur Padang Angin untuk bertukar bekal dengan para penambang bijih dari arah Gua Batu.",
		"note_key": "meadow_poi_cart_e_note",
		"note_fb": "Di papan sampingnya tergores pesan arang Pengintai Lintang: \"Jangan bawa roda lewat timur laut selepas senja. Ada jejak cakar baru dan bekas roda gelap keluar jalur.\"",
	},
	# 5 Patok Angin penanda jalur kafilah Padang Angin (patok timur laut = titik pantau Pengintai Lintang)
	{"id": "post_n1", "kind": "wind_post", "pos": Vector2(627.0, 188.0), "text": POST_TEXT_1},
	{"id": "post_ne1", "kind": "wind_post", "pos": Vector2(1136.0, 224.0), "text": POST_TEXT_2},
	{"id": "post_mid1", "kind": "wind_post", "pos": Vector2(896.0, 624.0), "text": POST_TEXT_1},
	{"id": "post_sw1", "kind": "wind_post", "pos": Vector2(460.0, 836.0), "text": POST_TEXT_3},
	{"id": "post_se1", "kind": "wind_post", "pos": Vector2(1038.0, 825.0), "text": POST_TEXT_3},
	# 12 Gulungan Jerami Gandum emas ladang Padang Angin & sabana
	{"id": "bale_w1", "kind": "hay_bale", "pos": Vector2(152.0, 442.0)},
	{"id": "bale_w2", "kind": "hay_bale", "pos": Vector2(257.0, 553.0)},
	{"id": "bale_w3", "kind": "hay_bale", "pos": Vector2(384.0, 532.0)},
	{"id": "bale_e1", "kind": "hay_bale", "pos": Vector2(560.0, 368.0)},
	{"id": "bale_e2", "kind": "hay_bale", "pos": Vector2(640.0, 248.0)},
	{"id": "bale_e3", "kind": "hay_bale", "pos": Vector2(823.0, 439.0)},
	{"id": "bale_m1", "kind": "hay_bale", "pos": Vector2(544.0, 640.0)},
	{"id": "bale_m2", "kind": "hay_bale", "pos": Vector2(815.0, 609.0)},
	{"id": "bale_s1", "kind": "hay_bale", "pos": Vector2(528.0, 758.0)},
	{"id": "bale_s2", "kind": "hay_bale", "pos": Vector2(874.0, 673.0)},
	{"id": "bale_se1", "kind": "hay_bale", "pos": Vector2(994.0, 779.0)},
	{"id": "bale_fe1", "kind": "hay_bale", "pos": Vector2(1168.0, 640.0)},
]

const CAVE_GATE_SPEC: Dictionary = {
	"id": "cave_iron_valley_gate",
	"kind": "cave_gate",
	"pos": Vector2(828.0, 392.0),
	"title_key": "cave_poi_iron_gate_title",
}


static func attach_to_meadow(target: Node2D) -> int:
	if target == null:
		return 0
	var spawned: int = 0
	for spec: Dictionary in MEADOW_ENTRIES:
		var sid: String = str(spec["id"])
		var nname: String = "MeadowKit_%s" % sid
		if target.get_node_or_null(nname) != null:
			continue
		var node: StaticBody2D = _build_prop_node(nname, spec)
		if node != null:
			target.add_child(node)
			spawned += 1
	return spawned


static func attach_to_cave(target: Node2D) -> int:
	if target == null:
		return 0
	var nname: String = "CaveKit_iron_valley_gate"
	if target.get_node_or_null(nname) != null:
		return 0
	var node: StaticBody2D = _build_prop_node(nname, CAVE_GATE_SPEC)
	if node != null:
		target.add_child(node)
		return 1
	return 0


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
		"wind_chime_ritual":
			spr.texture = TEX_WIND_CHIME
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(10.0, 6.0), Vector2(-1.0, -2.0))
			var aura: WindChimeRibbonAura = WindChimeRibbonAura.new()
			aura.name = "WindChimeRibbonAura"
			aura.flag_name = str(spec.get("flag", ""))
			body.add_child(aura)
			ia.configure(
				"wind_shrine_chime",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				25.0
			)
		"wind_post":
			spr.texture = TEX_WIND_CHIME
			spr.offset = Vector2(0.0, -16.0)
			_add_rect_col(body, Vector2(10.0, 6.0), Vector2(-1.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("meadow_poi_post_title"),
				_compose_lore(spec),
				22.0
			)
		"scarecrow":
			spr.texture = TEX_SCARECROW
			spr.offset = Vector2(0.0, -15.0)
			_add_rect_col(body, Vector2(12.0, 7.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				_compose_lore(spec),
				24.0
			)
		"grain_cart":
			spr.texture = TEX_GRAIN_CART
			spr.offset = Vector2(0.0, -11.0)
			_add_rect_col(body, Vector2(26.0, 10.0), Vector2(0.0, -3.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				_compose_lore(spec),
				26.0
			)
		"cave_gate":
			spr.texture = TEX_CAVE_GATE
			spr.offset = Vector2(0.0, -18.0)
			_add_rect_col(body, Vector2(36.0, 12.0), Vector2(0.0, -4.0))
			ia.configure(
				"clue",
				sid,
				TranslationServer.translate(str(spec["title_key"])),
				"",
				30.0
			)
		_:
			spr.texture = TEX_HAY_BALE
			lore_spec = BALE_TEXT
			spr.offset = Vector2(0.0, -9.0)
			_add_rect_col(body, Vector2(20.0, 9.0), Vector2(0.0, -2.0))
			ia.configure(
				"inspect",
				sid,
				TranslationServer.translate("meadow_poi_bale_title"),
				_compose_lore(BALE_TEXT),
				21.0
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


## Susun teks pemeriksaan: teks dasar + kalimat keadaan (sebelum/sesudah `state_flag`) + catatan tetap.
static func _compose_lore(spec_in: Dictionary) -> String:
	var spec: Dictionary = spec_in
	if spec_in.has("text"):
		spec = spec_in.merged(spec_in["text"] as Dictionary)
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

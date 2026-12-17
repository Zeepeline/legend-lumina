class_name ReadableProp
extends Interactable
## Interaksi baca untuk Papan Pengumuman desa/kota (rumor dunia, warta, & pengingat misi aktif),
## Papan Penunjuk Arah persimpangan utama, serta plakat/tugu 6 landmark & 21 wilayah Benua Lumina.

@export var board_id: StringName = &"board_village"
@export var title_key: String = "ui_board_village"
@export var is_notice_board: bool = true
@export var line_keys: PackedStringArray = PackedStringArray()
@export var custom_prompt_key: String = ""
@export var discovery_flag: String = ""
@export var discovery_exp: int = 0

var _read_index: int = 0

## Buletin tambahan per papan pengumuman wilayah (selaras 21 wilayah & 3 benang merah politik/ekologi).
const BOARD_REGIONAL_NOTICES: Dictionary = {
	&"board_village": [
		"Catatan Desa Lumina: Kiriman garam & bumbu untuk kios Bu Sari dijadwalkan ulang menyusul keterlambatan kafilah utara.",
		"Pengumuman Ronda: Penjaga Desa dan Pemburu Raka mengingatkan warga agar memeriksa pagar selatan sebelum senja.",
		"Kabar Pohon Induk: Lentera sudut utara desa perlu dirapikan berkala agar pendar malamnya tetap stabil.",
	],
	&"board_city": [
		"Balai Pemburu Tapak Senja: Juru Kontrak Tantri membuka daftar buruan baru bagi pemburu yang siap mengawal jalur luar.",
		"Pengumuman Gerbang Seribu Lentera: Kapten Bratasena memperketat pemeriksaan surat muatan setiap gerobak yang melintas malam.",
		"Catatan Bengkel Balai: Perakit Lingga menerima perbaikan dan penyetelan senjata lima gaya sejak pagi hingga sore.",
	],
	&"board_market": [
		"Warta Pasar Lumina: Harga tepung gandum dan rempah desa fluktuatif minggu ini; pembeli diharap mengecek papan timbangan resmi.",
		"Pengumuman Serikat Dagang: Gudang bongkar muat timur di bawah Saudagar Prawira membuka lowongan kuli angkut harian.",
		"Info Lelang: Juru Lelang Bastian menjadwalkan barang tempaan dan perkakas kafilah pada sesi lelang siang.",
	],
	&"board_dewan": [
		"Maklumat Balai Dewan: Wakil Dewan Widya mengimbau seluruh pedagang melaporkan daftar cukai sebelum gerbang malam ditutup.",
		"Catatan Anggaran Kota: Perbaikan lentera distrik dan subsidi pangan Kota Bawah sedang diselaraskan dengan tagihan kas Istana.",
		"Pelayanan Warga: Keluhan batas ladang dan surat jalan desa dapat dicatatkan di meja juru tulis setiap pagi.",
	],
	&"board_academy": [
		"Pengumuman Akademi Cahaya: Ruang baca Arsip utama terbuka bagi peneliti; rak arsip dalam memerlukan izin langsung Rektor Seno.",
		"Catatan Lapangan Kinanti: Relawan pengukur pendar lentera diminta menyerahkan tabel cahaya sektor timur sebelum akhir pekan.",
		"Info Kebun Akademi: Sampel lumut lumen kiriman Desa Rempah diamati setiap sore di petak herba barat.",
	],
	&"board_kbawah": [
		"Dapur Umum Kota Bawah: Guru Lestari dan Kang Jati mengatur pembagian ransum pagi serta salep herba bagi pekerja lorong selatan.",
		"Pengumuman Gelanggang Uji Tempur: Pemburu muda Balai Tapak Senja seperti Yuda berlatih rutin sebelum mengambil kontrak pengawalan bijih.",
		"Catatan Gudang Logistik & Bengkel Berat: Pengiriman bijih besi, pasak kayu, dan gandum cadangan warga dicatat bergilir setiap petang.",
	],
	&"board_pertanian": [
		"Pengumuman Lumbung Barat: Bu Prapti mengingatkan petani memeriksa kadar kering gandum sebelum penimbangan jatah pajak.",
		"Jadwal Kafilah Barat: Gerobak hasil panen menuju Kota Lumina berangkat fajar untuk menghindari panas siang.",
	],
	&"board_rempah": [
		"Pesan Peramu Nimas: Pengambilan daun saga dan lumut lumen lereng utara dibatasi bergilir agar akar tidak rusak.",
		"Catatan Kebun Berundak: Biji bunga lentera yang gagal mekar harap dilaporkan untuk dicatat bersama utusan Akademi.",
	],
	&"board_ternak": [
		"Papan Kandang Timur: Juragan Mahesa membutuhkan tambahan garam pakan dari Desa Pesisir sebelum musim hujan datang.",
		"Peringatan Jalur Timur: Kusir kafilah diimbau memeriksa tali kekang dan membawa obor cadangan bila melintas selepas senja.",
	],
	&"board_pesisir": [
		"Catatan Dermaga Teluk: Nahkoda Pandu memantau warna arus dari hulu Rawa Senja sebelum menurunkan jala besar.",
		"Kabar Pelaut: Perahu niaga dari jalur Teluk Karang membawa kabar bahwa lentera batu di pelabuhan Benua Timur ikut meredup.",
	],
	&"board_ibukota": [
		"Maklumat Istana Kerajaan: Garda Surya di bawah Ksatria Wira menjaga tertib audiensi pelataran sejak fajar hingga senja.",
		"Pengumuman Garnisun: Panglima Gandewa mewajibkan laporan rutin dari pos perbatasan dan pengintai arah Benteng Sendaru.",
		"Catatan Kas Istana: Bendahara Dananjaya menetapkan penyesuaian kuota pengadaan besi, garam awet, dan obat demam benua.",
	],
	&"board_road": [
		"Peringatan Jalan Raya Lama: Pengawal kafilah diminta memeriksa poros gerobak dan berjalan beriringan selepas senja.",
		"Catatan Pos Simpang: Balai Pemburu Tapak Senja dan Garnisun Gerbang membuka laporan pengawalan di papan Gerbang Kota.",
	],
	&"board_river": [
		"Catatan Sungai Senja: Nahkoda tongkang mengingatkan pemancing menjaga jarak dari jalur tambat di dekat jembatan kayu.",
		"Pengumuman Tepian: Nelayan diminta melaporkan perubahan kejernihan air hilir kepada pos perahu terdekat.",
	],
	&"board_meadow": [
		"Pengumuman Kincir Padang Angin: Pak Joko membuka pelataran gilingan untuk singgah kafilah barat dan timur setiap pagi.",
		"Catatan Pengintai Sabana: Lintang mengingatkan pelintas agar waspada saat angin kencang menggoyang semak timur laut.",
	],
}

## Alias ID papan agar komisi Balai Pemburu (`board_guild`, `board_kgate`) & variasi ejaan Ibu Kota tersambung mulus ke papan resmi.
const BOARD_ID_ALIASES: Dictionary = {
	&"board_guild": &"board_city",
	&"board_kgate": &"board_city",
	&"board_ibu_kota": &"board_ibukota",
}

## Plakat resmi untuk 6 Landmark Benua Lumina (continent_sites.gd) dan tugu wilayah utama.
const LANDMARK_PLAQUES: Dictionary = {
	&"ruins": {
		"title": "Plakat Reruntuhan Kota Kuno Aurel",
		"lines": [
			"Sisa pilar batu berukir segi delapan peninggalan Kerajaan Aurel yang runtuh sekitar seribu tahun silam akibat Perang Akar.",
			"Alur ukiran pada dasar pilarnya menunjukkan jejak dudukan kristal tua yang dahulu menyalurkan pendar ke seluruh lembah.",
		],
	},
	&"tower": {
		"title": "Plakat Menara Pengawas Runtuh",
		"lines": [
			"Menara batu tua ini dulu menjadi pos pantau perbatasan menuju Hutan Dalam sebelum sebagian dindingnya retak ditelan akar.",
			"Dari puncak reruntuhannya, pengintai masih dapat membaca arah kabut yang naik dari rimba selatan.",
		],
	},
	&"stones": {
		"title": "Plakat Lingkar Batu Rimba",
		"lines": [
			"Batu-batu tegak yang tersusun melingkar di inti rimba ini dipahat sebelum jalan raya selatan dibangun.",
			"Saat malam tenang, lumut tipis di celah batunya masih memantulkan semburat biru pucat yang kian redup dari tahun ke tahun.",
		],
	},
	&"fort": {
		"title": "Plakat Benteng Sendaru Terbengkalai",
		"lines": [
			"Pos pertahanan tenggara di tepian Rawa Senja yang pernah menahan jalur perbatasan lama.",
			"Tanda tapak sepatu baru di sekitar gerbang batu menunjukkan pengintai Garnisun Istana belakangan kembali memeriksa tempat ini.",
		],
	},
	&"lighthouse": {
		"title": "Plakat Mercusuar Tua Tanjung Timur",
		"lines": [
			"Menara pandu pelayaran pesisir timur yang dahulu memandu kapal dagang memasuki Teluk Karang dengan prisma kristal.",
			"Sejak lensa atasnya meredup, nelayan pesisir mengandalkan obor minyak saat kabut laut turun.",
		],
	},
	&"tree": {
		"title": "Plakat Pohon Raksasa Peralihan",
		"lines": [
			"Pohon tua berakar lebar yang menandai batas alami antara rimba Hutan Lumina dan hamparan angin Padang Angin.",
			"Para pelintas dan pemburu kerap meneduh di bawah tajuknya sambil memeriksa arah angin sebelum melanjutkan perjalanan.",
		],
	},
	&"sign_pertanian": {
		"title": "Penunjuk Arah Desa Pertanian",
		"lines": [
			"Desa Pertanian - Lumbung Barat tujuh ladang gandum. Timur menuju Jalan Raya Lama; utara mengarah ke jalur pasokan Kota Lumina.",
		],
	},
	&"sign_rempah": {
		"title": "Penunjuk Arah Desa Rempah",
		"lines": [
			"Desa Rempah - Kebun herba berundak dan rak pengering peramu Nimas. Barat mengarah kembali ke Jalan Raya Lama.",
		],
	},
	&"sign_ternak": {
		"title": "Penunjuk Arah Desa Ternak",
		"lines": [
			"Desa Ternak - Kandang kuda beban dan jalur kafilah timur. Utara menuju Ibu Kota Kerajaan; selatan menuju tepian Rawa Senja.",
		],
	},
	&"sign_pesisir": {
		"title": "Penunjuk Arah Desa Pesisir",
		"lines": [
			"Desa Pesisir - Dermaga teluk, pengasapan ikan, dan tambatan garam. Utara mengarah ke Rawa Senja.",
		],
	},
	&"sign_ibukota": {
		"title": "Penunjuk Arah Ibu Kota Kerajaan",
		"lines": [
			"Ibu Kota Kerajaan - Poros utama menuju Pelataran Istana, Garnisun Sayap Barat, dan Paviliun Utusan Timur. Barat menuju jalur Kota Lumina; selatan menuju Desa Ternak.",
		],
	},
}


func configure(
	id: StringName,
	title_k: String,
	notice_board: bool,
	keys: PackedStringArray,
	prompt_override: String = "",
	disc_flag: String = "",
	disc_exp: int = 0
) -> void:
	board_id = id
	title_key = title_k
	is_notice_board = notice_board
	line_keys = keys
	custom_prompt_key = prompt_override
	discovery_flag = disc_flag
	discovery_exp = disc_exp
	prompt_key = _resolve_prompt_key()


func _resolve_prompt_key() -> String:
	if not custom_prompt_key.is_empty():
		return custom_prompt_key
	var resolved_board_id: StringName = resolve_board_id(board_id)
	if is_notice_board and (QuestDatabase.has_board_quests(resolved_board_id) or GuildCommissionDatabase.has_board_commissions(resolved_board_id)):
		return "prompt_read_quest_board"
	return "prompt_read_board" if is_notice_board else "prompt_read_sign"


func _ready() -> void:
	super._ready()
	prompt_key = _resolve_prompt_key()
	interacted.connect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if (DialogueBox.ref != null and DialogueBox.ref.is_open()) or (get_tree() != null and get_tree().paused):
		return
	var resolved_board_id: StringName = resolve_board_id(board_id)
	var opens_board_modal: bool = is_notice_board and (
		QuestDatabase.has_board_quests(resolved_board_id)
		or GuildCommissionDatabase.has_board_commissions(resolved_board_id)
	)
	var has_fallback: bool = (
		opens_board_modal
		or LANDMARK_PLAQUES.has(board_id)
		or BOARD_REGIONAL_NOTICES.has(resolved_board_id)
	)
	if EventsBus.ref == null or (line_keys.is_empty() and not has_fallback):
		return
	if opens_board_modal and QuestOfferModal.ref != null:
		var modal_rumors: PackedStringArray = line_keys.duplicate()
		if modal_rumors.is_empty() and BOARD_REGIONAL_NOTICES.has(resolved_board_id):
			for rn_v: Variant in (BOARD_REGIONAL_NOTICES[resolved_board_id] as Array):
				modal_rumors.append(_sanitize_text(str(rn_v)))
		modal_rumors = _with_branch_headlines(modal_rumors, GameStateStore.ref, -1)
		EventsBus.ref.notice_board_requested.emit(resolved_board_id, title_key, modal_rumors)
		_grant_first_discovery()
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = board_id
	var plaque: Dictionary = LANDMARK_PLAQUES.get(board_id, {}) as Dictionary
	var resolved_title: String = title_key
	if resolved_title.is_empty() and not plaque.is_empty():
		resolved_title = str(plaque.get("title", ""))
	dlg.speaker_key = _sanitize_text(resolved_title)

	var chosen: PackedStringArray = PackedStringArray()
	if ArchiveLibraryDatabase.is_archive_id(board_id):
		var w_mode_a: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
		chosen = ArchiveLibraryDatabase.build_pages(board_id, GameStateStore.ref, w_mode_a, _read_index)
		_read_index += 1
	elif is_notice_board:
		# Sertakan tajuk harian Warta Lumina (hari, cuaca, & berita distrik)
		var w_mode: StringName = WeatherOverlay.ref.weather_mode if WeatherOverlay.ref != null else &"clear"
		var warta: Dictionary = WartaLuminaDatabase.headline_for(resolved_board_id, GameStateStore.ref, w_mode)
		if not warta.is_empty():
			chosen.append(_sanitize_text("%s - %s" % [str(warta.get("edition", "")), str(warta.get("headline", ""))]))
		# Selipkan headline cabang Benang Merah BM1-BM3 aktif secara otomatis tanpa duplikasi
		chosen = _with_branch_headlines(chosen, GameStateStore.ref, _read_index)
		# Putar pengumuman/rumor satu demi satu agar tiap kunjungan terasa hidup
		if not line_keys.is_empty():
			var idx: int = _read_index % line_keys.size()
			_read_index += 1
			chosen.append(_sanitize_text(line_keys[idx]))
		else:
			var fallback_notice: String = get_board_bulletin(resolved_board_id, null, w_mode, _read_index)
			_read_index += 1
			if not fallback_notice.is_empty():
				chosen.append(fallback_notice)
		# Tambahkan pengingat misi aktif secara organik jika ada; jika kosong, tampilkan catatan lokal wilayah
		var quest_line: String = _build_active_quest_notice()
		if not quest_line.is_empty():
			chosen.append(_sanitize_text(quest_line))
		elif not line_keys.is_empty() and BOARD_REGIONAL_NOTICES.has(resolved_board_id):
			var local_note: String = get_board_bulletin(resolved_board_id, null, w_mode, _read_index)
			if not local_note.is_empty():
				chosen.append(local_note)
	elif not line_keys.is_empty():
		for lk: String in line_keys:
			chosen.append(_sanitize_text(lk))
	elif not plaque.is_empty():
		for pl: Variant in (plaque.get("lines", []) as Array):
			chosen.append(_sanitize_text(str(pl)))

	var sanitized: PackedStringArray = PackedStringArray()
	for ln: String in chosen:
		sanitized.append(_sanitize_text(ln))
	dlg.line_keys = sanitized
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)
	_grant_first_discovery()


func _grant_first_discovery() -> void:
	if discovery_flag.is_empty():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or bool(gs.flags.get(discovery_flag, false)):
		return
	gs.set_flag(StringName(discovery_flag), true)
	var levels_gained: int = 0
	if discovery_exp > 0:
		levels_gained = gs.grant_rewards(discovery_exp, 0)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
		if levels_gained > 0:
			AudioService.ref.play_sfx_id(&"level_up")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_runestone_discovered") % discovery_exp)
		if levels_gained > 0:
			EventsBus.ref.notification_requested.emit(tr("msg_level_up") % gs.level)
	if get_parent() != null and DisplayServer.get_name() != "headless" and discovery_exp > 0:
		DamageNumber.spawn(get_parent().get_parent() if get_parent().get_parent() != null else get_parent(), global_position + Vector2(0.0, -24.0), "+%d EXP" % discovery_exp, Color(0.62, 0.94, 1.0))


func _build_active_quest_notice() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return ""
	if StoryDatabase.is_story_active(gs.story_stage):
		var st: Dictionary = StoryDatabase.get_stage_for(gs.story_stage, gs.flags)
		return _sanitize_text("%s - %s" % [
			str(st.get("chapter_title", "Cerita")),
			StoryDatabase.format_text(str(st.get("immediate", "")), gs.player_name),
		])
	var snap: Dictionary = gs.quest_snapshot()
	var aq: Dictionary = QuestDatabase.active_quest_for(snap, gs.claimed_quests, gs.story_stage, gs.accepted_quests)
	if aq.is_empty():
		return ""
	var q_name: String = tr(str(aq.get("name_key", "")))
	if QuestDatabase.is_completed(aq, snap):
		return _sanitize_text("Pengumuman Misi: '%s' sudah selesai - klaim hadiahmu di Jurnal!" % q_name)
	var q_desc: String = tr(str(aq.get("desc_key", "")))
	return _sanitize_text("Misi Aktif - %s: %s" % [q_name, q_desc])


## Ambil plakat resmi untuk 6 Landmark Benua atau penunjuk arah desa/wilayah.
static func get_landmark_plaque(landmark_id: StringName) -> Dictionary:
	return (LANDMARK_PLAQUES.get(landmark_id, {}) as Dictionary).duplicate(true)


## Petakan ID papan alias (`board_guild`, `board_kgate`) ke ID papan regional kanonik.
static func resolve_board_id(bid: StringName) -> StringName:
	if BOARD_ID_ALIASES.has(bid):
		return BOARD_ID_ALIASES[bid] as StringName
	return bid


## Ambil 1 buletin lokal papan pengumuman wilayah (bebas en-dash/em-dash, responsif cuaca & cabang BM1-BM3).
static func get_board_bulletin(bid: StringName, gs: GameStateStore = null, weather: StringName = &"clear", idx: int = 0) -> String:
	var canonical_id: StringName = resolve_board_id(bid)
	var list: Array = BOARD_REGIONAL_NOTICES.get(canonical_id, []) as Array
	var pick: String = ""
	if not list.is_empty():
		pick = str(list[posmod(idx, list.size())])
		if weather == &"rain":
			pick = "%s (Catatan cuaca: hujan turun, jaga perbekalan tetap kering.)" % pick
	var branch_lines: Array[String] = []
	if gs != null:
		branch_lines = WartaLuminaDatabase.branch_news_headlines(gs)
	if not branch_lines.is_empty():
		var b_pick: String = _sanitize_text(branch_lines[posmod(idx, branch_lines.size())])
		if not b_pick.is_empty():
			if pick.is_empty():
				return b_pick
			if not pick.contains(b_pick):
				return _sanitize_text("%s\n%s" % [pick, b_pick])
	return _sanitize_text(pick)


## Menyisipkan headline cabang Hexa-Quest (maks. 14 flag) dari WartaLuminaDatabase ke daftar baris papan tanpa duplikasi.
## Jika pick_idx >= 0, hanya 1 headline bergilir yang disisipkan; jika < 0, headline aktif disisipkan (dibatasi MAX_MODAL_BRANCH_HEADLINES
## bergilir per hari agar modal papan 480x270 tidak terpotong saat banyak flag aktif).
const MAX_MODAL_BRANCH_HEADLINES: int = 4


static func _with_branch_headlines(target: PackedStringArray, gs: GameStateStore, pick_idx: int) -> PackedStringArray:
	var out: PackedStringArray = target.duplicate()
	if gs == null:
		return out
	var branch_lines: Array[String] = WartaLuminaDatabase.branch_news_headlines(gs)
	if branch_lines.is_empty():
		return out
	var candidates: Array[String] = []
	if pick_idx >= 0:
		candidates.append(branch_lines[posmod(pick_idx, branch_lines.size())])
	elif branch_lines.size() <= MAX_MODAL_BRANCH_HEADLINES:
		candidates = branch_lines
	else:
		var start_i: int = posmod(maxi(1, gs.world_day) - 1, branch_lines.size())
		for k: int in MAX_MODAL_BRANCH_HEADLINES:
			candidates.append(branch_lines[(start_i + k) % branch_lines.size()])
	for raw_hl: String in candidates:
		var clean_hl: String = _sanitize_text(raw_hl).strip_edges()
		if clean_hl.is_empty():
			continue
		var dup: bool = false
		for existing: String in out:
			if existing.contains(clean_hl):
				dup = true
				break
		if not dup:
			out.append(clean_hl)
	return out


static func _sanitize_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")

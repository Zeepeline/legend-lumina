class_name AnglerGuildDatabase
extends RefCounted
## Sistem Serikat Pemancing & Jaringan Perairan Benua Lumina (Desa Pesisir, Sungai Senja, Danau Cermin, hingga Puncak Beku).
## Menyediakan 4 pangkat pemancing, Pesanan Ikan Harian bereaksi Hari Pasar (+25% Emas),
## catatan ekologi perairan tiap wilayah, serta 3 Tonggak Rekor Spesies (2/6, 4/6, 6/6) yang dapat diklaim di Jurnal.

const ORDER_THEMES: Array[Dictionary] = [
	{
		"id": &"order_muara_salt",
		"name_key": "angler_order_muara_name",
		"desc_key": "angler_order_muara_desc",
		"featured_species": &"barbel_river",
		"region_id": &"desa_pesisir",
		"ecology_note": "Rak jemur garam di Desa Pesisir dan hilir Sungai Senja mengandalkan Tawes Senja dan Kakap Teluk saat arus hulu bersih dari kabut Rawa Senja.",
	},
	{
		"id": &"order_kincir_feast",
		"name_key": "angler_order_kincir_name",
		"desc_key": "angler_order_kincir_desc",
		"featured_species": &"carp_village",
		"region_id": &"meadow",
		"ecology_note": "Petani Desa Pertanian dan kincir Padang Angin menukar sebagian hasil gandum dengan ikan segar desa untuk makan siang pekerja ladang.",
	},
	{
		"id": &"order_temple_pilgrim",
		"name_key": "angler_order_temple_name",
		"desc_key": "angler_order_temple_desc",
		"featured_species": &"gourami_lake",
		"region_id": &"lake",
		"ecology_note": "Air tenang Danau Cermin yang dijaga Kuil Penjaga Cahaya memelihara Gurame Cermin berdaging lembut, bahan kuah bening para peziarah.",
	},
	{
		"id": &"order_city_banquet",
		"name_key": "angler_order_city_name",
		"desc_key": "angler_order_city_desc",
		"featured_species": &"arowana_lumina",
		"region_id": &"kpasar",
		"ecology_note": "Kedai Distrik Pasar, Penginapan Seribu Lentera, dan pengasapan ikan teluk berebut kiriman segar tiap Hari Pasar sebelum gerobak sore menutup lapak.",
	},
]

const WATERSHED_NOTES: Dictionary = {
	&"village": "Kolam dan aliran jernih pinggiran Desa Lumina dihuni Mas Koki Desa yang jinak dan sering muncul di pagi tenang.",
	&"river": "Arus deras Sungai Senja mengalir dari lelehan Pegunungan Tulang Naga menuju hilir, habitat Tawes Senja yang gesit melawan arus.",
	&"lake": "Danau Cermin memantulkan langit bagai kaca; perairan dalamnya rumah bagi Gurame Cermin yang peka terhadap getaran.",
	&"swamp": "Perairan berlumpur Rawa Senja dihuni Lele Kabut Rawa yang tangguh, meski kabut racun Morgath sempat mengancam ikan hilir.",
	&"snow": "Aliran es jernih Puncak Beku menyimpan Salmon Es Puncak berlemak hangat yang hanya menyambar umpan di sela hembusan salju.",
	&"desa_pesisir": "Teluk dermaga kayu Nahkoda Pandu menjadi tempat berkumpulnya Kakap Teluk bersisik merah jambu; nelayan mengasinkan tangkapan untuk dikirim hingga Kota Lumina.",
}

const BRANCH_WATERSHED_FLAG_ORDER: Array[String] = [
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

const BRANCH_WATERSHED_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Catatan Dermaga Nahkoda Pandu: Tongkang gandum dan garam di Sungai Senja kini diperiksa daftar muatannya sesuai audit pajak Istana, namun arus barter ikan dengan Padang Angin tetap berjalan.",
	"bm1_kuota_kompromi_aktif": "Catatan Serikat Pemancing: Setelah kuota gandum kota disepakati, perahu angkut garam dari Desa Pesisir dan hasil gilingan Padang Angin berlayar teratur tanpa rebutan dermaga.",
	"bm1_jalur_pangan_terbuka": "Catatan Serikat Pemancing: Nelayan pesisir ikut menukar Kakap Teluk dan garam awet dengan gandum jalur langsung ke Kota Bawah sehingga dapur pekerja pelabuhan tidak lagi kekurangan lauk.",
	"bm2_kontrak_galih_aktif": "Catatan Dermaga Nahkoda Pandu: Permintaan garam awet dari Desa Lumina dan kandang timur meningkat lewat kontrak Galih; perahu sungai lebih sibuk menyusuri tepian Sungai Senja.",
	"bm2_jalur_tikus_disegel": "Catatan Serikat Pemancing: Sejak jalan tikus timur disegel Kapten Bratasena, tidak ada lagi dentuman peti berat di muara pada tengah malam sehingga kawanan Tawes Senja kembali tenang.",
	"bm2_peti_bertanda_dilacak": "Catatan Dermaga Nahkoda Pandu: Terbongkarnya rute peti kristal bertanda hingga meja perbendaharaan membuat makelar kapal di jalur Teluk Karang menarik diri dari dermaga selatan.",
	"bm3_ekologi_pulih_keras": "Catatan Serikat Pemancing: Penyitaan peti kristal di dermaga Desa Pesisir menghentikan sekoci malam ke Teluk Karang - air teluk jernih kembali dan tangkapan Kakap Teluk meningkat nyata.",
	"bm3_manifes_timur_terbuka": "Catatan Dermaga Nahkoda Pandu: Kayu perbaikan perahu sudah tiba di Desa Pesisir bersama salinan manifes Benua Timur, namun pemancing pantai tetap diminta waspada terhadap arus gelisah di mulut teluk.",
	"bm_nota_widya_diam": "Catatan Serikat Pemancing: Pengiriman garam awet dan ikan asap menuju Pasar Lumina lancar berkat subsidi Dewan, tetapi nelayan hilir Sungai Senja sempat mendengar sekoci malam mengangkut peti bercap kuningan.",
	"bm_nota_bratasena_buka": "Catatan Dermaga Nahkoda Pandu: Penyitaan peti gelap di gerbang kota menyurutkan aktivitas perahu gelap di muara, walau sebagian tengkulak kota menunda panjar pembelian ikan sejak pinjaman Serikat dibekukan.",
	"bm_buku_publikasi_terbuka": "Catatan Serikat Pemancing: Berkat buku data tandingan Kinanti dan Pangeran Cakra, pemancing Danau Cermin hingga Desa Pesisir kini ikut mencatat perubahan suhu air serta perilaku ikan sebagai peringatan dini.",
	"bm_buku_protokol_terkendali": "Catatan Dermaga Nahkoda Pandu: Aktivitas melaut di Teluk Karang berjalan tenang tanpa kepanikan di bawah protokol Akademi dan Istana, sementara utusan Duta Soraya bertukar peta arus laut dengan pelaut pesisir.",
	"bm_sendaru_reformasi_cakra": "Catatan Serikat Pemancing: Pemuda nelayan Desa Pesisir dan Sungai Senja tetap bisa melaut penuh setelah reformasi sukarela Pangeran Cakra menghentikan surat tarik paksa dari Benteng Sendaru.",
	"bm_sendaru_pasokan_gandewa": "Catatan Dermaga Nahkoda Pandu: Permintaan ikan asap dan garam awet untuk ransum Benteng Sendaru melonjak di bawah arahan Panglima Gandewa; tangkapan laris terjual namun beban pungutan cukai pesisir terasa berat.",
	"bm_balai_mandiri_koperasi": "Catatan Serikat Pemancing: Nelayan Sungai Senja dan Desa Pesisir ikut menyisihkan ikan asap untuk koperasi Balai Pemburu Tapak Senja agar panggilan pembersihan slime muara dan satwa tepi air selalu cepat ditangani, meski Perakit Lingga menghemat jatah kail baja.",
	"bm_balai_piagam_garnisun": "Catatan Dermaga Nahkoda Pandu: Patroli gabungan pemburu berpiagam dan regu Garnisun mengamankan jembatan jalur utama di Sungai Senja, tetapi nelayan muara jauh harus berjaga sendiri lebih lama karena fokus Balai bergeser ke pos perbatasan.",
	"bm_kuil_rawat_warga": "Catatan Serikat Pemancing: Pelita tepi Danau Cermin dan jembatan Sungai Senja kini dirawat bergiliran oleh warga sekitar sesuai panduan Pendeta Elian dan Pertapa Sura; pantulan cahaya di air tenang, namun pemancing malam ikut mengawasi pemburu serpihan liar.",
	"bm_kuil_jaga_katedral": "Catatan Dermaga Nahkoda Pandu: Penjagaan terpusat Katedral dan Akademi menstabilkan mercusuar lentera kota serta mencegah pencurian serpihan di Danau Cermin, tetapi dermaga desa luar harus menunggu kuota perbaikan resmi agar pelita malam tidak meredup.",
}

const BASE_ORDER_NEED_FISH: int = 2
const BASE_ORDER_GOLD: int = 52
const BASE_ORDER_EXP: int = 35
const ORDER_DONE_DAY_FLAG: String = "angler_order_done_day"
const LEGACY_ORDER_DONE_PREFIX: String = "angler_order_done_"


static func watershed_note_for(region_id: StringName) -> String:
	return str(WATERSHED_NOTES.get(region_id, ""))


static func all_branch_watershed_notes(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_WATERSHED_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var note: String = str(BRANCH_WATERSHED_NOTES.get(flag_key, ""))
		if not note.is_empty():
			out.append(note)
	return out


static func branch_watershed_note(gs: GameStateStore) -> String:
	var notes: Array[String] = all_branch_watershed_notes(gs)
	if notes.is_empty():
		return ""
	return notes[posmod(maxi(1, gs.world_day) - 1, notes.size())]


static func order_ecology_note(order_id: StringName) -> String:
	for th: Dictionary in ORDER_THEMES:
		if (th["id"] as StringName) == order_id:
			return str(th.get("ecology_note", ""))
	return ""

const MILESTONES: Array[Dictionary] = [
	{
		"need": 2,
		"flag": "angler_ms_2_claimed",
		"name_key": "angler_ms_2_name",
		"gold": 55,
		"exp": 35,
		"item_id": &"honey",
		"item_qty": 1,
	},
	{
		"need": 4,
		"flag": "angler_ms_4_claimed",
		"name_key": "angler_ms_4_name",
		"gold": 110,
		"exp": 75,
		"item_id": &"hi_potion",
		"item_qty": 1,
	},
	{
		"need": 6,
		"flag": "angler_ms_6_claimed",
		"name_key": "angler_ms_6_name",
		"gold": 220,
		"exp": 150,
		"item_id": &"shard",
		"item_qty": 1,
	},
]


static func completed_orders(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return maxi(0, int(gs.flags.get("angler_orders_completed", 0)))


static func total_rod_catches(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var species_sum: int = 0
	for raw_entry: Variant in gs.caught_fish_species.values():
		if raw_entry is Dictionary:
			species_sum += maxi(0, int((raw_entry as Dictionary).get("count", 0)))
	return maxi(maxi(0, gs.fish_count), species_sum)


static func fresh_rod_quota(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	return maxi(0, total_rod_catches(gs) - completed_orders(gs) * BASE_ORDER_NEED_FISH)


static func rank_title_for(gs: GameStateStore) -> String:
	if gs == null:
		return TranslationServer.translate("angler_rank_1")
	var sp_cnt: int = gs.caught_fish_species.size()
	var total_f: int = total_rod_catches(gs)
	if sp_cnt >= 6:
		return TranslationServer.translate("angler_rank_4")
	if sp_cnt >= 4:
		return TranslationServer.translate("angler_rank_3")
	if sp_cnt >= 2 or total_f >= 4:
		return TranslationServer.translate("angler_rank_2")
	return TranslationServer.translate("angler_rank_1")


static func _order_done_flag(world_day: int) -> String:
	return "angler_order_done_%d" % maxi(1, world_day)


static func _is_order_done_on_day(gs: GameStateStore, day_n: int) -> bool:
	if gs == null:
		return false
	if int(gs.flags.get(ORDER_DONE_DAY_FLAG, 0)) == day_n:
		return true
	return bool(gs.flags.get(_order_done_flag(day_n), false))


static func prune_old_flags(gs: GameStateStore) -> void:
	if gs == null or gs.flags.is_empty():
		return
	var cur_day: int = maxi(1, gs.world_day)
	var stale_keys: Array[Variant] = []
	for raw_k: Variant in gs.flags.keys():
		var k_str: String = str(raw_k)
		if k_str == ORDER_DONE_DAY_FLAG:
			if not (raw_k is String):
				if int(gs.flags.get(raw_k, 0)) == cur_day:
					gs.flags[ORDER_DONE_DAY_FLAG] = cur_day
				stale_keys.append(raw_k)
			continue
		if k_str.begins_with(LEGACY_ORDER_DONE_PREFIX):
			if k_str == _order_done_flag(cur_day) and bool(gs.flags.get(raw_k, false)):
				gs.flags[ORDER_DONE_DAY_FLAG] = cur_day
			stale_keys.append(raw_k)
	for sk: Variant in stale_keys:
		gs.flags.erase(sk)
	if gs.flags.has(ORDER_DONE_DAY_FLAG) and int(gs.flags.get(ORDER_DONE_DAY_FLAG, 0)) != cur_day:
		gs.flags.erase(ORDER_DONE_DAY_FLAG)


static func effective_order_gold(is_market_day: bool) -> int:
	if is_market_day:
		return roundi(float(BASE_ORDER_GOLD) * 1.25)
	return BASE_ORDER_GOLD


static func daily_order_for(gs: GameStateStore) -> Dictionary:
	if gs == null:
		return {}
	var day_n: int = maxi(1, gs.world_day)
	var theme: Dictionary = ORDER_THEMES[posmod(day_n - 1, ORDER_THEMES.size())]
	var done: bool = _is_order_done_on_day(gs, day_n)
	var have_fish: int = InventoryLogic.count_item(gs.inventory, &"fish")
	var fresh_quota: int = fresh_rod_quota(gs)
	var is_mkt: bool = gs.is_market_day()
	return {
		"theme": theme,
		"id": theme["id"] as StringName,
		"need_fish": BASE_ORDER_NEED_FISH,
		"have_fish": have_fish,
		"fresh_quota": fresh_quota,
		"done": done,
		"can_deliver": (not done) and have_fish >= BASE_ORDER_NEED_FISH and fresh_quota >= BASE_ORDER_NEED_FISH,
		"gold": effective_order_gold(is_mkt),
		"exp": BASE_ORDER_EXP,
		"market_bonus": is_mkt,
	}


static func deliver_daily_order(gs: GameStateStore) -> Dictionary:
	var order: Dictionary = daily_order_for(gs)
	if order.is_empty() or not bool(order.get("can_deliver", false)):
		return {"ok": false}
	if not InventoryLogic.remove_item(gs.inventory, &"fish", BASE_ORDER_NEED_FISH):
		return {"ok": false}
	var g_rw: int = int(order["gold"])
	var ex_rw: int = int(order["exp"])
	gs.flags[ORDER_DONE_DAY_FLAG] = maxi(1, gs.world_day)
	prune_old_flags(gs)
	var next_cnt: int = completed_orders(gs) + 1
	gs.flags["angler_orders_completed"] = next_cnt
	gs.grant_rewards(ex_rw, g_rw)
	if EventsBus.ref != null:
		EventsBus.ref.inventory_changed.emit()
		EventsBus.ref.player_stats_changed.emit()
		EventsBus.ref.quest_updated.emit()
	return {
		"ok": true,
		"gold": g_rw,
		"exp": ex_rw,
		"total_orders": next_cnt,
	}


static func format_milestone_reward(ms: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append("+%dG · +%d EXP" % [int(ms["gold"]), int(ms["exp"])])
	var iid: StringName = ms["item_id"] as StringName
	var qty: int = int(ms["item_qty"])
	if iid != &"" and qty > 0:
		parts.append("+%d %s" % [qty, ItemDatabase.display_name(iid)])
	return " · ".join(parts)


static func can_claim_milestone(gs: GameStateStore, need_species: int) -> bool:
	if gs == null:
		return false
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_species:
			if bool(gs.flags.get(str(ms["flag"]), false)):
				return false
			return gs.caught_fish_species.size() >= need_species
	return false


static func claim_milestone(gs: GameStateStore, need_species: int) -> Dictionary:
	if not can_claim_milestone(gs, need_species):
		return {"ok": false}
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_species:
			gs.flags[str(ms["flag"])] = true
			var g: int = int(ms["gold"])
			var ex: int = int(ms["exp"])
			gs.grant_rewards(ex, g)
			var iid: StringName = ms["item_id"] as StringName
			var qty: int = int(ms["item_qty"])
			if iid != &"" and qty > 0:
				gs.add_item(iid, qty)
			if EventsBus.ref != null:
				EventsBus.ref.inventory_changed.emit()
				EventsBus.ref.player_stats_changed.emit()
			return {
				"ok": true,
				"reward_text": format_milestone_reward(ms),
			}
	return {"ok": false}

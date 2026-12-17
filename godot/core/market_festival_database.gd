class_name MarketFestivalDatabase
extends RefCounted
## Data & logika murni Festival Hari Pasar (Hari ke-7) & Lentera Langit Malam di Benua Lumina.
## Menyambungkan hasil bumi lima desa (Desa Lumina, Desa Pertanian, Desa Rempah, Desa Ternak,
## Desa Pesisir) dengan keramaian Distrik Pasar Kota Lumina tanpa karakter en-dash (U+2013).

const FLAG_LANTERNS_RELEASED: String = "festival_lanterns_released"
const SNACK_EXP_REWARD: int = 10
const LANTERN_EXP_REWARD: int = 15

const DAILY_CLAIM_FLAGS: Array[String] = [
	"festival_snack_kpasar_day",
	"festival_snack_village_day",
	"festival_lantern_kpasar_day",
	"festival_lantern_village_day",
]

## 7 kudapan lokal khas Hari Pasar yang bergilir tiap pekan (100% memakai item valid di ItemDatabase).
const FESTIVAL_SNACKS: Array[Dictionary] = [
	{
		"name": "Roti Gandum Lumbung Barat",
		"desc": "Dipanggang sejak fajar di oven bata Pasar Lumina memakai tepung gandum segar kiriman Desa Pertanian Bu Prapti.",
		"item_id": &"bread_mila",
	},
	{
		"name": "Madu Bunga Padang Angin",
		"desc": "Madu keemasan panen perbukitan dekat kincir Padang Angin; manis alaminya langsung mengembalikan tenaga setelah berkeliling lapak.",
		"item_id": &"honey",
	},
	{
		"name": "Ikan Asap Garam Teluk",
		"desc": "Kakap asap berbumbu garam pesisir kiriman dermaga Nahkoda Pandu di Desa Pesisir, hangat dengan aroma kayu bakar yang gurih.",
		"item_id": &"grilled_fish",
	},
	{
		"name": "Roti Rempah Kebun Nimas",
		"desc": "Roti hangat bertabur daun harum dan kunyit manis dari kebun berundak Desa Rempah, kudapan favorit para pelajar Akademi.",
		"item_id": &"bread_mila",
	},
	{
		"name": "Susu Madu Hangat Kandang Timur",
		"desc": "Sirup madu kental berpadu susu hangat kiriman kafilah Juragan Mahesa dari Desa Ternak untuk mengusir lelah perjalanan.",
		"item_id": &"honey",
	},
	{
		"name": "Sate Ikan Bakar Sungai Senja",
		"desc": "Daging ikan sungai lembut dioles kecap herba hangat khas dapur Desa Lumina dan para pemancing tepian danau.",
		"item_id": &"grilled_fish",
	},
	{
		"name": "Kue Bulan Hari Pasar",
		"desc": "Kue tradisi tujuh hari sekali saat gandum desa, rempah lereng, susu timur, dan ikan pesisir bertemu di satu alun-alun.",
		"item_id": &"bread_mila",
	},
]

const LANTERN_WISHES: Array[String] = [
	"Semoga jalan batu antara lima desa dan Kota Lumina selalu aman dilalui kafilah maupun warga biasa.",
	"Lentera kertas naik perlahan, membawa doa agar lumbung Desa Pertanian dan ladang Desa Lumina kembali panen penuh.",
	"Cahaya hangatnya menyatu dengan bintang di atas Menara Akademi dan atap-atap Kota Bawah.",
	"Semoga aliran Sungai Senja sampai dermaga Desa Pesisir tetap jernih dan perahu nelayan pulang membawa tangkapan.",
	"Biarlah nyala kecil ini mengingatkan bahwa kehangatan Hari Pasar tumbuh dari gotong royong, bukan ketakutan.",
	"Semoga lereng Desa Rempah dan kandang Desa Ternak tetap subur agar lentera di benua ini tak pernah padam.",
]

const FESTIVAL_ATMOSPHERE_NOTES: Dictionary = {
	&"village": {
		"day": "Alun-alun Desa Lumina meriah sejak pagi; Pak Darto menggelar keranjang sayur, Bu Sari menata stok baru, dan warga menyapa rombongan kafilah yang singgah.",
		"evening": "Di bawah pendar hangat Pohon Induk, warga Desa Lumina berkumpul melepas lentera kertas sambil berbagi sup hangat dari Kedai Daun Emas.",
	},
	&"kpasar": {
		"day": "Panji warna-warni berkibar di sepanjang Distrik Pasar; aroma roti gandum Desa Pertanian, rempah Nimas, susu Desa Ternak, dan ikan asap Desa Pesisir memenuhi udara.",
		"evening": "Lonceng Balai Lelang mereda saat senja turun; ratusan lentera kertas melayang dari alun-alun Pasar Lumina melintasi langit Danau Cermin.",
	},
	&"desa_pertanian": {
		"day": "Halaman Lumbung Barat sibuk sejak subuh; Bu Prapti menakar karung gandum terbaik untuk dikirim ke alun-alun Hari Pasar sambil menyisihkan benih warga.",
		"evening": "Setelah gerobak pasar pulang, petani Desa Pertanian menyalakan pelita beranda dan bertukar kabar harga pangan dari kota.",
	},
	&"desa_rempah": {
		"day": "Rak pengering Desa Rempah harum oleh daun saga dan kunyit baru; Nimas membungkus kantong herba pilihan untuk lapak desa dan pengunjung pasar.",
		"evening": "Pelita kecil dan tabung lumut lumen berpendar teduh di kebun berundak saat warga Desa Rempah melepas lelah usai hari ramai.",
	},
	&"desa_ternak": {
		"day": "Lonceng kuningan kuda kafilah berdenting nyaring di pelataran Juragan Mahesa; gentong susu segar dan gulungan wol diangkut menuju pasar pekanan.",
		"evening": "Kandang Desa Ternak tenang diterangi lentera minyak saat para kusir kafilah pulang membawa kabar dan perkakas baru dari Kota Lumina.",
	},
	&"desa_pesisir": {
		"day": "Asap harum ikan bakar mengepul dari rak jemur Desa Pesisir; Nahkoda Pandu dan nelayan menata keranjang kakap serta karung garam untuk kafilah darat.",
		"evening": "Angin laut berembus lembut di dua dermaga kayu saat warga pesisir menatap nyala lentera yang ikut memantul di permukaan teluk.",
	},
}

const BRANCH_FESTIVAL_FLAG_ORDER: Array[String] = [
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

const BRANCH_FESTIVAL_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Hari Pasar terasa lebih tertib sejak timbangan lumbung Desa Pertanian diperiksa resmi oleh Istana; lapak tepung Bu Prapti berjejer rapi meski penjagaan gerbang agak ketat.",
	"bm1_kuota_kompromi_aktif": "Spanduk Hari Pasar berkibar meriah - kesepakatan kuota pangan Dewan dan Serikat membuat antrean roti di Pasar Raya dan Padang Angin kembali tenang.",
	"bm1_jalur_pangan_terbuka": "Aroma roti hangat dan bubur gandum menyebar sampai lorong Kota Bawah pada Hari Pasar ini berkat aliran pangan langsung dari lumbung Bu Prapti dan Dapur Umum Guru Lestari.",
	"bm2_kontrak_galih_aktif": "Kios desa di alun-alun penuh garam awet dan perkakas baru berkat kontrak terbatas Galih, sementara warga tetap saling mengingatkan agar pengumpul luar tidak merusak pinggir hutan.",
	"bm2_jalur_tikus_disegel": "Kereta kafilah resmi meramaikan alun-alun Hari Pasar tanpa gangguan gerobak gelap sejak Kapten Bratasena menyegel jalan tikus timur dekat Desa Ternak.",
	"bm2_peti_bertanda_dilacak": "Pedagang kecil di Hari Pasar tersenyum lebih lega - terungkapnya bukti peti kristal bertanda membuat makelar besar Serikat tidak lagi berani memotong hasil lapak terlalu dalam.",
	"bm3_ekologi_pulih_keras": "Lentera Langit malam ini ditemani pendar alami bunga lentera dan lumut lumen yang pulih di lereng Desa Rempah, meski pengrajin botol kaca masih menghemat persediaan.",
	"bm3_manifes_timur_terbuka": "Kabar terbuka soal Benua Timur membuat doa Lentera Langit Hari Pasar kali ini ikut mengenang para pelaut seberang lautan, sementara lapak ikan asap Desa Pesisir ramai pembeli.",
	"bm_nota_widya_diam": "Hari Pasar berlangsung meriah berkat subsidi tepung dan gaji gerbang yang cair tepat waktu, walau beberapa penjaga masih menatap waspada setiap gerobak bercap kuningan.",
	"bm_nota_bratasena_buka": "Lapak rakyat di Hari Pasar memuji ketegasan Kapten Bratasena membongkar peti gelap di gerbang, meski para pedagang besar masih menahan transaksi kredit usai Serikat membekukan pinjaman kota.",
	"bm_buku_publikasi_terbuka": "Di sela keramaian Hari Pasar, warga membaca salinan ringkas buku data Kinanti dan Pangeran Cakra; sempat timbul rasa cemas pagi tadi, namun doa Lentera Langit malam ini terasa jauh lebih jujur.",
	"bm_buku_protokol_terkendali": "Suasana Hari Pasar tenang dan ramai tanpa isu kepanikan berkat protokol terkendali Rektor Seno dan Istana, sementara Kinanti ikut membagikan catatan pendar lentera kecil untuk warga Kota Bawah.",
	"bm_sendaru_reformasi_cakra": "Pemuda dari lima desa tampak penuh sukacita meramaikan alun-alun Hari Pasar tanpa bayang-bayang wajib militer paksa sejak reformasi Pangeran Cakra disahkan di Ibu Kota.",
	"bm_sendaru_pasokan_gandewa": "Barisan pengawal Garda Surya membuat jalur menuju alun-alun Hari Pasar aman dari gangguan bandit, meski petani desa masih berhemat akibat beratnya setoran ransum Benteng Sendaru.",
	"bm_balai_mandiri_koperasi": "Kotak iuran sukarela untuk Balai Pemburu Tapak Senja diletakkan di samping lapak lima desa pada Hari Pasar ini; warga bersyukur pemburu tetap mendahulukan keselamatan kampung walau perlengkapan mereka serba hemat.",
	"bm_balai_piagam_garnisun": "Pemburu Balai Tapak Senja tampil rapi berbaja baru bersama regu Kapten Bratasena menjaga alun-alun Hari Pasar, namun beberapa warga desa jauh berbisik bahwa panggilan monster kampung mereka kini harus mengantre jadwal perbatasan.",
	"bm_kuil_rawat_warga": "Perajin dari lima desa memamerkan pelita rawatan mandiri mengikuti panduan Pendeta Elian dan Pertapa Sura di sepanjang lapak Hari Pasar, sementara juru catat Katedral tetap mengingatkan warga mewaspadai pengumpul serpihan liar.",
	"bm_kuil_jaga_katedral": "Deretan lentera utama alun-alun Hari Pasar berpendar amat tenang di bawah penjagaan terpusat Katedral Uskup Vaelen dan Akademi, walau tamu dari desa luar mengeluh jatah serpihan perbaikan kampung mereka kini bergantung pada jadwal kota.",
}


static func all_branch_festival_notes(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_FESTIVAL_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var note: String = str(BRANCH_FESTIVAL_NOTES.get(flag_key, ""))
		if not note.is_empty():
			out.append(note)
	return out


static func branch_festival_note(gs: GameStateStore) -> String:
	var notes: Array[String] = all_branch_festival_notes(gs)
	if notes.is_empty():
		return ""
	return notes[posmod(maxi(1, gs.world_day) - 1, notes.size())]


static func atmosphere_for(region_id: StringName, is_evening: bool = false) -> String:
	var rec: Dictionary = FESTIVAL_ATMOSPHERE_NOTES.get(region_id, FESTIVAL_ATMOSPHERE_NOTES[&"kpasar"]) as Dictionary
	return str(rec.get("evening" if is_evening else "day", ""))


static func snack_for_week(world_day: int) -> Dictionary:
	var week_idx: int = maxi(0, (maxi(1, world_day) - 1) / 7)
	return FESTIVAL_SNACKS[week_idx % FESTIVAL_SNACKS.size()]


static func wish_for_count(count: int) -> String:
	return LANTERN_WISHES[absi(count) % LANTERN_WISHES.size()]


static func prune_old_flags(gs: Object) -> int:
	if gs == null:
		return 0
	var flags_v: Variant = gs.get(&"flags")
	if not (flags_v is Dictionary):
		return 0
	var flags_dict: Dictionary = flags_v as Dictionary
	if flags_dict.is_empty():
		return 0
	var cur_day: int = int(gs.get(&"world_day"))
	var stale_keys: Array[Variant] = []
	for fk: String in DAILY_CLAIM_FLAGS:
		if flags_dict.has(fk) and int(flags_dict[fk]) != cur_day:
			stale_keys.append(fk)
		var fk_sn: StringName = StringName(fk)
		if flags_dict.has(fk_sn) and int(flags_dict[fk_sn]) != cur_day:
			stale_keys.append(fk_sn)
	for raw_k: Variant in flags_dict.keys():
		if stale_keys.has(raw_k):
			continue
		var ks: String = str(raw_k)
		if ks == FLAG_LANTERNS_RELEASED:
			continue
		if (ks.begins_with("festival_snack_") or ks.begins_with("festival_lantern_")) and ks.ends_with("_day"):
			if int(flags_dict[raw_k]) != cur_day:
				stale_keys.append(raw_k)
	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


static func resolve_dual_station_mode(gs: GameStateStore, region_id: StringName, hour: float, rain_intensity: float) -> StringName:
	var h: float = fposmod(hour, 24.0)
	if h >= 20.0 or h < 4.5:
		return &"lantern"
	if h >= 18.0:
		if can_claim_snack(gs, region_id, h, rain_intensity):
			return &"snack"
		return &"lantern"
	return &"snack"


static func _festival_fleet_matches_region(st: Dictionary, canon_reg: StringName) -> bool:
	var fid: StringName = StringName(str(st.get("id", &"")))
	var orig: StringName = StringName(str(st.get("origin", &"")))
	var dst: StringName = StringName(str(st.get("dest", &"")))
	if orig == canon_reg or dst == canon_reg:
		return true
	var stops_v: Variant = st.get("stops", [])
	if stops_v is Array:
		for s_v: Variant in (stops_v as Array):
			if StringName(str(s_v)) == canon_reg:
				return true
	if canon_reg == &"village" and (fid == &"kafilah_lumbung_barat" or fid == &"tongkang_sungai_senja"):
		return true
	if canon_reg == &"kpasar" and (fid == &"perahu_teluk_pesisir" or fid == &"tongkang_sungai_senja" or fid == &"kafilah_timur_mahesa"):
		return true
	return false


static func _cargo_names_short(items_v: Variant, max_count: int = 2) -> String:
	if not (items_v is Array):
		return ""
	var names: PackedStringArray = PackedStringArray()
	for it_v: Variant in (items_v as Array):
		if names.size() >= max_count:
			break
		var iid: StringName = StringName(str(it_v))
		var nm: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(iid)).strip_edges()
		if not nm.is_empty() and not names.has(nm):
			names.append(nm)
	return " dan ".join(names)


## Catatan 1 kalimat Bahasa Indonesia bersih (0 en/em-dash) dari status live 7 armada & 14 komoditas.
static func live_supply_festival_note(region_id: StringName, gs: Object) -> String:
	if gs == null:
		return ""
	var tsim_v: Variant = gs.get(&"transport_sim")
	var esim_v: Variant = gs.get(&"economy_sim")
	if not (tsim_v is WorldTransportSim) and not (esim_v is WorldEconomySim):
		return ""
	var canon_reg: StringName = region_id if region_id != &"" else &"kpasar"
	if WorldEconomySim.REGION_ALIASES.has(canon_reg):
		canon_reg = WorldEconomySim.REGION_ALIASES[canon_reg] as StringName

	var disrupted_fleet: Dictionary = {}
	var lead_fleet: Dictionary = {}
	if tsim_v is WorldTransportSim:
		var tsim: WorldTransportSim = tsim_v as WorldTransportSim
		var all_states: Array[Dictionary] = tsim.get_all_fleet_states()
		for st: Dictionary in all_states:
			var is_match: bool = _festival_fleet_matches_region(st, canon_reg)
			if is_match and lead_fleet.is_empty():
				lead_fleet = st
			if (st.get("status", &"en_route") as StringName) == &"disrupted":
				if is_match or disrupted_fleet.is_empty():
					disrupted_fleet = st
					if is_match:
						break
		if lead_fleet.is_empty() and not all_states.is_empty():
			lead_fleet = all_states[0]

	var surplus_names: PackedStringArray = PackedStringArray()
	var urgent_names: PackedStringArray = PackedStringArray()
	var wanted_names: PackedStringArray = PackedStringArray()
	if esim_v is WorldEconomySim:
		var esim: WorldEconomySim = esim_v as WorldEconomySim
		var flags_v: Variant = gs.get(&"flags")
		var fl_dict: Dictionary = (flags_v as Dictionary) if (flags_v is Dictionary) else {}
		var econ_reg: StringName = canon_reg if WorldEconomySim.REGION_BASELINE_SUPPLY.has(canon_reg) else &"kpasar"
		for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
			var lvl: int = esim.get_supply_level(econ_reg, item_id, fl_dict)
			if lvl == 0:
				continue
			var iname: String = ContinentGeography.sanitize_text(ItemDatabase.display_name(item_id)).strip_edges()
			if iname.is_empty():
				continue
			if lvl >= 1 and surplus_names.size() < 2:
				surplus_names.append(iname)
			elif lvl <= -2 and urgent_names.size() < 2:
				urgent_names.append(iname)
			elif lvl == -1 and wanted_names.size() < 2:
				wanted_names.append(iname)

	var demand_pick: PackedStringArray = PackedStringArray()
	for u_nm: String in urgent_names:
		if demand_pick.size() < 2:
			demand_pick.append(u_nm)
	for w_nm: String in wanted_names:
		if demand_pick.size() < 2 and not demand_pick.has(w_nm):
			demand_pick.append(w_nm)

	if not disrupted_fleet.is_empty():
		var df_name: String = ContinentGeography.sanitize_text(str(disrupted_fleet.get("name", "Armada Niaga")))
		var df_fwd: bool = bool(disrupted_fleet.get("going_forward", true))
		var df_tgt: StringName = (disrupted_fleet.get("dest", &"kpasar") as StringName) if df_fwd else (disrupted_fleet.get("origin", &"village") as StringName)
		var df_tgt_name: String = ContinentGeography.canonical_region_name(String(df_tgt))
		var cargo_txt: String = _cargo_names_short(disrupted_fleet.get("active_cargo_items", disrupted_fleet.get("cargo_items", [])))
		if not demand_pick.is_empty():
			return ContinentGeography.sanitize_text(
				"Kabar niaga alun-alun mencatat %s sedang terhadang di jalur menuju %s sehingga pasokan %s sangat dicari pedagang hari ini."
				% [df_name, df_tgt_name, " dan ".join(demand_pick)]
			)
		if not cargo_txt.is_empty():
			return ContinentGeography.sanitize_text(
				"Kabar niaga alun-alun mencatat %s pengangkut %s sedang terhadang di jalur menuju %s."
				% [df_name, cargo_txt, df_tgt_name]
			)
		return ContinentGeography.sanitize_text(
			"Kabar niaga alun-alun mencatat %s sedang terhadang di jalur menuju %s."
			% [df_name, df_tgt_name]
		)

	var fleet_clause: String = ""
	if not lead_fleet.is_empty():
		var lf_name: String = ContinentGeography.sanitize_text(str(lead_fleet.get("name", "Kafilah Niaga")))
		var lf_status: StringName = lead_fleet.get("status", &"en_route") as StringName
		var lf_fwd: bool = bool(lead_fleet.get("going_forward", true))
		var lf_tgt: StringName = (lead_fleet.get("dest", &"kpasar") as StringName) if lf_fwd else (lead_fleet.get("origin", &"village") as StringName)
		var lf_tgt_name: String = ContinentGeography.canonical_region_name(String(lf_tgt))
		if lf_status == &"delayed_rain":
			fleet_clause = "iringan %s tetap bergerak menembus hujan menuju %s" % [lf_name, lf_tgt_name]
		elif lf_status == &"unloading" or float(lead_fleet.get("wait_hours", 0.0)) > 0.0:
			var lf_at: StringName = (lead_fleet.get("origin", &"village") as StringName) if lf_fwd else (lead_fleet.get("dest", &"kpasar") as StringName)
			var lf_at_name: String = ContinentGeography.canonical_region_name(String(lf_at))
			fleet_clause = "rombongan %s sedang menurunkan muatan segar di %s" % [lf_name, lf_at_name]
		else:
			fleet_clause = "arus %s bergerak lancar menuju %s" % [lf_name, lf_tgt_name]

	if not fleet_clause.is_empty() and not surplus_names.is_empty() and not demand_pick.is_empty():
		return ContinentGeography.sanitize_text(
			"Sepanjang Hari Pasar ini %s, membawa stok %s yang melimpah selagi pedagang mencari %s."
			% [fleet_clause, " dan ".join(surplus_names), " dan ".join(demand_pick)]
		)
	if not fleet_clause.is_empty() and not demand_pick.is_empty():
		return ContinentGeography.sanitize_text(
			"Sepanjang Hari Pasar ini %s sementara warga ramai mencari pasokan %s."
			% [fleet_clause, " dan ".join(demand_pick)]
		)
	if not fleet_clause.is_empty() and not surplus_names.is_empty():
		return ContinentGeography.sanitize_text(
			"Sepanjang Hari Pasar ini %s dengan persediaan %s yang melimpah di lapak."
			% [fleet_clause, " dan ".join(surplus_names)]
		)
	if not surplus_names.is_empty() and not demand_pick.is_empty():
		return ContinentGeography.sanitize_text(
			"Lapak setempat hari ini melimpah dengan %s, sementara pedagang aktif mencari tambahan %s."
			% [" dan ".join(surplus_names), " dan ".join(demand_pick)]
		)
	if not fleet_clause.is_empty():
		return ContinentGeography.sanitize_text("Sepanjang Hari Pasar ini %s." % fleet_clause)
	return ""


static func snack_claim_flag(region_id: StringName) -> String:
	return "festival_snack_%s_day" % String(region_id)


static func lantern_claim_flag(region_id: StringName) -> String:
	return "festival_lantern_%s_day" % String(region_id)


static func is_snack_open(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	if not gs.is_market_day():
		return false
	if rain_intensity >= 0.40:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 8.0 and h < 20.0


static func is_lantern_open(gs: GameStateStore, hour: float, rain_intensity: float) -> bool:
	if gs == null:
		return false
	prune_old_flags(gs)
	if not gs.is_market_day():
		return false
	if rain_intensity >= 0.30:
		return false
	var h: float = fposmod(hour, 24.0)
	return h >= 18.0 or h < 4.5


static func can_claim_snack(gs: GameStateStore, region_id: StringName, hour: float, rain_intensity: float) -> bool:
	if not is_snack_open(gs, hour, rain_intensity):
		return false
	return int(gs.flags.get(snack_claim_flag(region_id), 0)) != gs.world_day


static func can_release_lantern(gs: GameStateStore, region_id: StringName, hour: float, rain_intensity: float) -> bool:
	if not is_lantern_open(gs, hour, rain_intensity):
		return false
	return int(gs.flags.get(lantern_claim_flag(region_id), 0)) != gs.world_day


static func claim_festival_snack(gs: GameStateStore, region_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	prune_old_flags(gs)
	if not gs.is_market_day():
		return {"ok": false}
	var fk: String = snack_claim_flag(region_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	var snack: Dictionary = snack_for_week(gs.world_day)
	var item_id: StringName = snack["item_id"] as StringName
	gs.flags[fk] = gs.world_day
	gs.add_item(item_id, 1)
	gs.heal_player(gs.total_max_hp())
	gs.restore_mp(gs.total_max_mp())
	gs.stamina = gs.max_stamina
	gs.grant_rewards(SNACK_EXP_REWARD, 0)
	return {
		"ok": true,
		"snack_name": str(snack["name"]),
		"snack_desc": str(snack["desc"]),
		"item_id": item_id,
		"exp": SNACK_EXP_REWARD,
	}


static func release_sky_lantern(gs: GameStateStore, region_id: StringName) -> Dictionary:
	if gs == null:
		return {"ok": false}
	prune_old_flags(gs)
	if not gs.is_market_day():
		return {"ok": false}
	var fk: String = lantern_claim_flag(region_id)
	if int(gs.flags.get(fk, 0)) == gs.world_day:
		return {"ok": false}
	gs.flags[fk] = gs.world_day
	var total: int = int(gs.flags.get(FLAG_LANTERNS_RELEASED, 0)) + 1
	gs.flags[FLAG_LANTERNS_RELEASED] = total
	gs.restore_mp(gs.total_max_mp())
	gs.grant_rewards(LANTERN_EXP_REWARD, 0)
	return {
		"ok": true,
		"total_released": total,
		"wish": wish_for_count(total - 1),
		"exp": LANTERN_EXP_REWARD,
	}

class_name RegionCodexDatabase
extends RefCounted
## Ensiklopedia Atlas Wilayah Benua Lumina (5 Desa + 5 Distrik Kota Lumina + Ibu Kota Kerajaan
## + 10 wilayah alam liar & lokasi khusus = 21 lokasi aktif) lengkap dengan lencana kelengkapan
## per wilayah, catatan Tokoh Pilar, & 3 Tonggak Hadiah Kartografer.

const ENTRIES: Array[Dictionary] = [
	{"id": &"village", "path": "res://maps/village.tscn", "name_key": "map_village", "lore_key": "atlas_village_lore", "fish_id": "carp_village"},
	{"id": &"desa_pertanian", "path": "res://maps/desa_pertanian.tscn", "name_key": "map_desa_pertanian", "lore_key": "atlas_desa_pertanian_lore", "fish_id": ""},
	{"id": &"desa_rempah", "path": "res://maps/desa_rempah.tscn", "name_key": "map_desa_rempah", "lore_key": "atlas_desa_rempah_lore", "fish_id": ""},
	{"id": &"desa_ternak", "path": "res://maps/desa_ternak.tscn", "name_key": "map_desa_ternak", "lore_key": "atlas_desa_ternak_lore", "fish_id": ""},
	{"id": &"desa_pesisir", "path": "res://maps/desa_pesisir.tscn", "name_key": "map_desa_pesisir", "lore_key": "atlas_desa_pesisir_lore", "fish_id": "snapper_coast"},
	{"id": &"training_glade", "path": "res://maps/training_glade.tscn", "name_key": "map_training_glade", "lore_key": "atlas_glade_lore", "fish_id": ""},
	{"id": &"forest", "path": "res://maps/forest.tscn", "name_key": "map_forest", "lore_key": "atlas_forest_lore", "fish_id": ""},
	{"id": &"deepwood", "path": "res://maps/deepwood.tscn", "name_key": "map_deepwood", "lore_key": "atlas_deepwood_lore", "fish_id": ""},
	{"id": &"river", "path": "res://maps/river.tscn", "name_key": "map_river", "lore_key": "atlas_river_lore", "fish_id": "barbel_river"},
	{"id": &"lake", "path": "res://maps/lake.tscn", "name_key": "map_lake", "lore_key": "atlas_lake_lore", "fish_id": "gourami_lake"},
	{"id": &"meadow", "path": "res://maps/meadow.tscn", "name_key": "map_meadow", "lore_key": "atlas_meadow_lore", "fish_id": ""},
	{"id": &"cave", "path": "res://maps/cave.tscn", "name_key": "map_cave", "lore_key": "atlas_cave_lore", "fish_id": ""},
	{"id": &"swamp", "path": "res://maps/swamp.tscn", "name_key": "map_swamp", "lore_key": "atlas_swamp_lore", "fish_id": "catfish_swamp"},
	{"id": &"snow", "path": "res://maps/snow.tscn", "name_key": "map_snow", "lore_key": "atlas_snow_lore", "fish_id": "trout_snow"},
	{"id": &"road", "path": "res://maps/road.tscn", "name_key": "map_road", "lore_key": "atlas_road_lore", "fish_id": ""},
	{"id": &"kgate", "path": "res://maps/kgate.tscn", "name_key": "map_kgate", "lore_key": "atlas_kgate_lore", "fish_id": ""},
	{"id": &"kpasar", "path": "res://maps/kpasar.tscn", "name_key": "map_kpasar", "lore_key": "atlas_kpasar_lore", "fish_id": ""},
	{"id": &"kpermukiman", "path": "res://maps/kpermukiman.tscn", "name_key": "map_kpermukiman", "lore_key": "atlas_kpermukiman_lore", "fish_id": ""},
	{"id": &"kakademi", "path": "res://maps/kakademi.tscn", "name_key": "map_kakademi", "lore_key": "atlas_kakademi_lore", "fish_id": "arowana_lumina"},
	{"id": &"kbawah", "path": "res://maps/kbawah.tscn", "name_key": "map_kbawah", "lore_key": "atlas_kbawah_lore", "fish_id": ""},
	{"id": &"ibu_kota", "path": "res://maps/ibu_kota.tscn", "name_key": "map_ibu_kota", "lore_key": "atlas_ibu_kota_lore", "fish_id": ""},
]

const REGION_PILLAR_NOTES: Dictionary = {
	&"village": "Desa di pelukan Pohon Induk pimpinan Tetua Bram; tempat Galih mencatat angkutan desa untuk menjaga stok kios Bu Sari, sementara Pemburu Raka dan warga meronda tepian hutan selatan.",
	&"desa_pertanian": "Lumbung Barat berladang tujuh petak di bawah Bu Prapti; penopang utama pasokan gandum benua yang terhimpit pajak Bendahara Dananjaya, jatah ransum Panglima Gandewa, dan penimbunan pasar.",
	&"desa_rempah": "Kebun herba berundak yang dirawat Nimas; pemasok ramuan desa sekaligus lokasi pertama teramatinya lumut lumen dan bunga lentera yang meredup akibat pengerukan kristal.",
	&"desa_ternak": "Padang kandang dan simpul kafilah timur di bawah Juragan Mahesa; pemasok wol, susu, dan kuda angkut yang diam-diam bersinggungan dengan jalan tikus timur pengangkut peti gelap.",
	&"desa_pesisir": "Dermaga Teluk pimpinan Nahkoda Pandu bersama nelayan pesisir; penghasil garam dan ikan asap yang terdampak air keruh Rawa Senja serta menjadi pintu masuk kabar dari Benua Timur.",
	&"training_glade": "Lapangan latihan berpagar kayu di sisi Desa Lumina tempat penjaga desa, Pemburu Raka, dan warga baru mengasah kuda-kuda serta ketangkasan senjata.",
	&"forest": "Hutan penyangga berlumut cahaya yang menjadi jalur patroli Pemburu Raka; maraknya pemanen liar dari kota dan bekas jejak gerobak bandit membuat rimbanya kian waspada.",
	&"deepwood": "Rimba lebat yang menyembunyikan Reruntuhan Kerajaan Aurel, Menara Pengawas Runtuh, serta bekas markas Bandit Penjarah sebelum komplotan itu dipukul mundur.",
	&"river": "Aliran Sungai Senja yang menghubungkan hulu pegunungan dengan muara; kejernihannya menjadi penanda langsung kesehatan lingkungan dari Rawa Senja hingga Desa Pesisir.",
	&"lake": "Tepian Danau Cermin tempat Pendeta Elian merawat Kuil Penjaga Cahaya dan Nenek Ratih menyimpan kenangan malam 16 tahun silam ketika Selene menyegel ulang akar benua.",
	&"meadow": "Sabana persimpangan kincir angin Pak Joko dan jalur pantauan Pengintai Lintang dalam melacak pergeseran migrasi monster Padang Angin dari arah timur laut.",
	&"cave": "Bekas tambang kristal peninggalan Ordo Penjaga Cahaya dengan gerbang rel menuju Lembah Besi; Golem Purba di dalamnya mengamuk karena urat kristal paku segel terus dicongkel penambang liar.",
	&"swamp": "Lahan basah berkabut di tenggara tempat Pertapa Sura mengawasi sisa polusi racun Morgath yang sempat mencemari aliran Sungai Senja hingga ke teluk.",
	&"snow": "Lereng bersalju Pegunungan Tulang Naga yang dijaga Penjaga Nila; obor kunonya memahat kisah Selene, sementara getaran bawah tanah sempat membangunkan Naga Es Kryos.",
	&"road": "Jalan batu peninggalan Kerajaan Aurel yang dilalui kafilah desa-kota, pengintai Balai Pemburu, serta penyamaran Pangeran Cakra yang mencatat harga pangan sebagai juru ukur jalan.",
	&"kgate": "Gerbang Seribu Lentera di bawah pengawasan Kapten Bratasena sekaligus markas Balai Pemburu Tapak Senja pimpinan Ketua Baskara, Juru Kontrak Tantri, Perakit Lingga, Ksatria Damar, Dirga, dan Yuda.",
	&"kpasar": "Jantung niaga Kota Lumina yang digerakkan Serikat Dagang pimpinan Saudagar Prawira dan Balai Lelang Bastian; tempat stok pangan, perkakas, dan rantai serpihan kristal saling bertaut.",
	&"kpermukiman": "Balai Dewan dan distrik hunian di bawah Wakil Dewan Widya, yang berusaha menyeimbangkan kas kota, gaji penjaga gerbang, dan tekanan tagihan perbendaharaan Istana.",
	&"kakademi": "Akademi Cahaya pimpinan Rektor Seno bersama asisten peneliti Kinanti; pusat Arsip sejarah Aurel, riset stabilitas lentera kristal, dan catatan tandingan anomali benua.",
	&"kbawah": "Distrik pekerja yang ditopang Dapur Umum Guru Lestari dan Paguyuban Rakyat pimpinan Kang Jati, lengkap dengan bengkel tempa berat serta Gelanggang Uji Tempur.",
	&"ibu_kota": "Pelataran Istana yang dikawal Garda Surya di bawah Ksatria Wira; tempat Ratu Wali Nirmala menjaga Sumpah Sunyi di tengah langkah Panglima Gandewa, neraca Bendahara Dananjaya, penyamaran Pangeran Cakra, dan kunjungan Duta Soraya.",
}

const WILD_REGION_RESOURCES: Dictionary = {
	&"forest": "Hasil Alam: Kayu, Madu, Jeli, Taring, & Kulit Buruan",
	&"deepwood": "Hasil Alam: Jamur Rimba, Kayu Tua, Kulit, & Spora Lumut",
	&"river": "Hasil Alam: Tawes Senja, Daun Mint Sungai, & Inti Embun",
	&"lake": "Hasil Alam: Gurame Cermin, Daun Mint, & Beri Tepian",
	&"cave": "Hasil Alam: Bijih Besi, Pecahan Kristal, & Gel Bara",
	&"swamp": "Hasil Alam: Lele Kabut, Daun Mint, Jeli, & Herba Rawa",
	&"training_glade": "Hasil Alam: Kayu ranting latihan & herba tepi pagar",
}

const MILESTONES: Array[Dictionary] = [
	{
		"need": 4,
		"flag": "atlas_reward_4",
		"name_key": "atlas_ms_4_name",
		"gold": 60,
		"exp": 40,
		"item_id": &"",
		"item_qty": 0,
	},
	{
		"need": 10,
		"flag": "atlas_reward_10",
		"name_key": "atlas_ms_10_name",
		"gold": 120,
		"exp": 85,
		"item_id": &"ether",
		"item_qty": 1,
	},
	{
		"need": 16,
		"flag": "atlas_ms_16_claimed",
		"name_key": "atlas_ms_16_name",
		"gold": 220,
		"exp": 150,
		"item_id": &"shard",
		"item_qty": 1,
	},
]


static var _fallback_economy: WorldEconomySim = null


static func _get_fallback_economy() -> WorldEconomySim:
	if _fallback_economy == null:
		_fallback_economy = WorldEconomySim.new()
	return _fallback_economy


static func _stops_contain_region(stops_arr: Array, canon_reg: StringName) -> bool:
	for s_v: Variant in stops_arr:
		if StringName(str(s_v)) == canon_reg:
			return true
	return false


static func _static_corridor_fleet_part(canon_reg: StringName) -> String:
	var preferred_fid: StringName = &""
	if canon_reg == &"road":
		preferred_fid = &"kafilah_poros_barat"
	elif canon_reg == &"meadow":
		preferred_fid = &"kafilah_timur_mahesa"
	else:
		for fid: StringName in WorldTransportSim.FLEET_ORDER:
			var def: Dictionary = WorldTransportSim.FLEET_DEFS.get(fid, {}) as Dictionary
			if def.is_empty():
				continue
			var orig: StringName = def.get("origin", &"") as StringName
			var dst: StringName = def.get("dest", &"") as StringName
			var stops_arr: Array = def.get("stops", []) as Array
			if orig == canon_reg or dst == canon_reg or _stops_contain_region(stops_arr, canon_reg):
				preferred_fid = fid
				break
	if preferred_fid == &"" or not WorldTransportSim.FLEET_DEFS.has(preferred_fid):
		return ""
	var pdef: Dictionary = WorldTransportSim.FLEET_DEFS[preferred_fid] as Dictionary
	var fwd: bool = bool(pdef.get("initial_forward", true))
	var tgt_reg: StringName = (pdef["dest"] as StringName) if fwd else (pdef["origin"] as StringName)
	var tgt_name: String = ContinentGeography.canonical_region_name(String(tgt_reg))
	return "%s -> %s" % [str(pdef.get("name", "")), tgt_name]


static func pillar_note_for(region_id: StringName) -> String:
	return str(REGION_PILLAR_NOTES.get(region_id, ""))


## Menyusun ringkasan 1 baris padat jalur kafilah live & pasokan komoditas/hasil alam untuk seluruh 21 wilayah Atlas.
static func region_trade_and_supply_line(gs: GameStateStore, region_id: StringName) -> String:
	if region_id == &"":
		return ""
	var canon_reg: StringName = region_id
	if canon_reg == &"training":
		canon_reg = &"training_glade"
	elif WorldEconomySim.REGION_ALIASES.has(canon_reg):
		canon_reg = WorldEconomySim.REGION_ALIASES[canon_reg] as StringName

	var fleet_part: String = ""
	if gs != null and gs.transport_sim != null:
		var states: Array[Dictionary] = gs.transport_sim.get_all_fleet_states()
		var relevant: Array[Dictionary] = []
		for st: Dictionary in states:
			var fid: StringName = st.get("id", &"") as StringName
			var orig: StringName = st.get("origin", &"") as StringName
			var dst: StringName = st.get("dest", &"") as StringName
			var stops_arr: Array = st.get("stops", []) as Array
			if (
				orig == canon_reg
				or dst == canon_reg
				or _stops_contain_region(stops_arr, canon_reg)
				or (canon_reg == &"meadow" and fid == &"kafilah_timur_mahesa")
				or (canon_reg == &"road" and (fid == &"kafilah_poros_barat" or fid == &"kafilah_lumbung_barat" or fid == &"kafilah_kebun_rempah"))
			):
				relevant.append(st)
		if not relevant.is_empty():
			for st: Dictionary in relevant:
				if (st.get("status", &"en_route") as StringName) == &"disrupted":
					var disr_dst: StringName = (st["dest"] as StringName) if bool(st.get("going_forward", true)) else (st["origin"] as StringName)
					var disr_name: String = ContinentGeography.canonical_region_name(String(disr_dst))
					fleet_part = "%s: TERHADANG! (-> %s)" % [str(st.get("name", "")), disr_name]
					break
			if fleet_part.is_empty():
				for st: Dictionary in relevant:
					if (st.get("status", &"en_route") as StringName) == &"delayed_rain":
						var rain_dst: StringName = (st["dest"] as StringName) if bool(st.get("going_forward", true)) else (st["origin"] as StringName)
						var rain_name: String = ContinentGeography.canonical_region_name(String(rain_dst))
						fleet_part = "%s: Hujan (-> %s)" % [str(st.get("name", "")), rain_name]
						break
			if fleet_part.is_empty():
				for st: Dictionary in relevant:
					var st_sn: StringName = st.get("status", &"en_route") as StringName
					if st_sn == &"unloading" or float(st.get("wait_hours", 0.0)) > 0.0:
						var at_reg: StringName = (st["origin"] as StringName) if bool(st.get("going_forward", true)) else (st["dest"] as StringName)
						var at_name: String = ContinentGeography.canonical_region_name(String(at_reg))
						fleet_part = "%s: Bongkar Muat (%s)" % [str(st.get("name", "")), at_name]
						break
			if fleet_part.is_empty():
				var lead: Dictionary = relevant[0]
				var fwd: bool = bool(lead.get("going_forward", true))
				var tgt_reg: StringName = (lead["dest"] as StringName) if fwd else (lead["origin"] as StringName)
				var tgt_name: String = ContinentGeography.canonical_region_name(String(tgt_reg))
				fleet_part = "%s -> %s" % [str(lead.get("name", "")), tgt_name]
	if fleet_part.is_empty():
		fleet_part = _static_corridor_fleet_part(canon_reg)

	var supply_part: String = ""
	if WorldEconomySim.REGION_BASELINE_SUPPLY.has(canon_reg):
		var econ: WorldEconomySim = gs.economy_sim if (gs != null and gs.economy_sim != null) else _get_fallback_economy()
		var flags: Dictionary = gs.flags if gs != null else {}
		var surp_hi: Array[String] = []
		var surp_lo: Array[String] = []
		var dem_urg: Array[String] = []
		var dem_def: Array[String] = []
		for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
			var lvl: int = econ.get_supply_level(canon_reg, item_id, flags)
			if lvl == 0:
				continue
			var iname: String = _clean_dashes(ItemDatabase.display_name(item_id))
			if lvl >= 2:
				surp_hi.append(iname)
			elif lvl == 1:
				surp_lo.append(iname)
			elif lvl <= -2:
				dem_urg.append("%s!" % iname)
			elif lvl == -1:
				dem_def.append(iname)
		var surp_pick: PackedStringArray = PackedStringArray()
		for sh: String in surp_hi:
			if surp_pick.size() >= 2:
				break
			surp_pick.append(sh)
		for sl: String in surp_lo:
			if surp_pick.size() >= 2:
				break
			surp_pick.append(sl)
		var dem_pick: PackedStringArray = PackedStringArray()
		for du: String in dem_urg:
			if dem_pick.size() >= 2:
				break
			dem_pick.append(du)
		for dd: String in dem_def:
			if dem_pick.size() >= 2:
				break
			dem_pick.append(dd)
		var m_parts: PackedStringArray = PackedStringArray()
		if not surp_pick.is_empty():
			m_parts.append("Surplus %s" % ", ".join(surp_pick))
		if not dem_pick.is_empty():
			m_parts.append("Dicari %s" % ", ".join(dem_pick))
		if m_parts.is_empty():
			m_parts.append("Pasokan transit stabil")
		supply_part = " · ".join(m_parts)
	elif WILD_REGION_RESOURCES.has(canon_reg):
		supply_part = str(WILD_REGION_RESOURCES[canon_reg])

	var combined: PackedStringArray = PackedStringArray()
	if not fleet_part.is_empty():
		combined.append(fleet_part)
	if not supply_part.is_empty():
		combined.append(supply_part)
	return _clean_dashes(" · ".join(combined))


const BRANCH_REGION_FLAG_ORDER: Array[String] = [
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

const BRANCH_REGION_UPDATES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"desa_pertanian": "Denda Lumbung Barat ditangguhkan lewat audit pajak Istana sehingga benih tujuh ladang Bu Prapti aman dari sitaan.",
		&"meadow": "Kesaksian Pak Joko di kincir Padang Angin masuk berkas audit Istana; antrean gerobak gandum menuju kota diperiksa lebih rinci.",
		&"kpasar": "Gudang Serikat Dagang menjalani pemeriksaan timbangan oleh petugas Istana; pasokan tepung sempat tersendat tiga hari.",
		&"kbawah": "Pemeriksaan ketat di Gerbang Kota menahan sementara jalur kiriman gandum tanpa nomor menuju Dapur Umum Guru Lestari.",
		&"ibu_kota": "Ratu Wali Nirmala dan meja perbendaharaan meninjau ulang daftar cukai gandum dari jalur barat.",
		&"_default": "Audit pajak Istana atas Lumbung Barat meringankan petani Desa Pertanian namun memperketat pemeriksaan gerobak pangan di kota.",
	},
	"bm1_kuota_kompromi_aktif": {
		&"desa_pertanian": "Lumbung Barat memenuhi kuota kompromi Dewan dan Serikat agar terbebas dari sita, walau keuntungan petani tetap tipis.",
		&"meadow": "Kincir Padang Angin menggiling sesuai jadwal kuota kompromi baru sehingga arus tepung ke kota kembali tertib.",
		&"kpasar": "Harga tepung di Pasar Raya stabil dan kuli gudang tidak jadi dirumahkan berkat kuota kompromi Widya dan Prawira.",
		&"kpermukiman": "Balai Dewan mengamankan subsidi tepung dan gaji penjaga gerbang tanpa bentrok terbuka dengan Serikat.",
		&"kbawah": "Harga roti kota mereda, tetapi warga Kota Bawah tetap mewaspadai kendali timbangan di gudang Serikat.",
		&"_default": "Kuota kompromi Balai Dewan dan Serikat Dagang menstabilkan harga pangan kota dengan margin petani yang tetap sempit.",
	},
	"bm1_jalur_pangan_terbuka": {
		&"desa_pertanian": "Bu Prapti menyisihkan karung gandum setiap fajar untuk dikirim langsung ke keluarga pekerja Kota Bawah.",
		&"kbawah": "Tungku Dapur Umum Guru Lestari kembali penuh berkat jalur pangan langsung dari Desa Pertanian bersama Kang Jati.",
		&"kpasar": "Berkurangnya setoran ke gudang pusat memicu pengetatan pungutan Serikat dan ketegangan harga di lapak Pasar Raya.",
		&"kgate": "Patroli cukai di Gerbang Kota memeriksa setiap karung gandum dari jalur barat secara berlapis.",
		&"kpermukiman": "Balai Dewan menampung nota protes Serikat sementara laporan kelaparan dari Kota Bawah turun tajam.",
		&"_default": "Jalur pangan langsung dari Lumbung Barat mengisi dapur warga Kota Bawah di tengah razia cukai gerbang yang makin ketat.",
	},
	"bm2_kontrak_galih_aktif": {
		&"village": "Stok garam dan perkakas di kios Bu Sari kembali penuh lewat kontrak terbatas Galih.",
		&"desa_ternak": "Kandang kuda beban Juragan Mahesa luput dari penyitaan sehingga kafilah timur kembali beroperasi penuh.",
		&"forest": "Ronda Pemburu Raka di pinggiran Hutan Lumina mencatat meningkatnya jejak pengumpul liar dari arah kota.",
		&"road": "Arus kafilah Desa Lumina dan Desa Ternak lancar melintasi Jalan Raya Lama dengan kewaspadaan di tepi rimba.",
		&"_default": "Kontrak terbatas Galih memulihkan pasokan kios desa dan kandang timur, namun pengumpul liar makin sering mendekati tepi hutan.",
	},
	"bm2_jalur_tikus_disegel": {
		&"desa_ternak": "Jalan tikus berbatu disegel permanen oleh Kapten Bratasena; kandang Juragan Mahesa menjalani audit surat jalan ketat.",
		&"kgate": "Seluruh peti dari koridor timur kini wajib melintas jalur resmi berlentera di bawah pengawasan Gerbang Kota.",
		&"village": "Galih menanggung denda pembatalan makelar dengan bantuan warga, sementara pinggir hutan selatan kembali tenang.",
		&"forest": "Terputusnya jalan tikus timur meredakan jejak penyelundup di jalur patroli Hutan Lumina.",
		&"deepwood": "Pasokan gelap menuju sisa komplotan bandit di Hutan Dalam menyusut setelah jalur timur ditutup.",
		&"road": "Jalan Raya Lama jauh lebih aman bagi kafilah resmi sejak koordinasi ronda Balai dan garnisun timur berjalan.",
		&"_default": "Penyegelan jalan tikus timur memotong penyelundupan kristal dan menenangkan rimba, dengan harga audit ketat di Desa Ternak.",
	},
	"bm2_peti_bertanda_dilacak": {
		&"kpasar": "Penggerebekan gudang transit bertanda ganda mengguncang makelar Pasar Raya; preman bayaran sempat mengintimidasi kuli angkut.",
		&"kgate": "Kapten Bratasena memegang bukti kertas jalur peti bertanda dan menambah pencatatan nomor peti di pos gerbang.",
		&"kakademi": "Kinanti mencocokkan rute peti bertanda dengan kurva penurunan pendar lentera sektor timur di Akademi Cahaya.",
		&"ibu_kota": "Jejak kuota bayangan menyentuh meja Bendahara Dananjaya sehingga neraca logistik Istana diawasi ketat.",
		&"cave": "Bukti pengiriman kristal gelap menegaskan larangan pencongkelan urat kristal aktif di sekitar lorong Gua Batu.",
		&"_default": "Pelacakan peti kristal bertanda membongkar kuota bayangan hingga Ibu Kota dan menggoyahkan monopoli makelar pasar.",
	},
	"bm3_ekologi_pulih_keras": {
		&"desa_rempah": "Penertiban panen liar memulihkan pendar lumut lumen di teras Nimas, meski kiriman botol kaca dari kota terputus.",
		&"desa_pesisir": "Penutupan palang dermaga selatan menghentikan sekoci malam; air teluk jernih dan Kakap Teluk pulih, walau kayu perahu menipis.",
		&"river": "Berkurangnya lalu lintas sekoci gelap dan pencemaran membuat arus Sungai Senja serta kawanan ikan kembali tenang.",
		&"swamp": "Upaya perlindungan akar dan segel lokal membantu Pertapa Sura menjaga batas Rawa Senja tetap stabil.",
		&"kakademi": "Grafik kestabilan lentera Akademi Cahaya membaik cepat, namun stok tabung kaca dan obat timur harus dihemat.",
		&"_default": "Penyitaan keras memulihkan lumut lumen Desa Rempah dan perairan Desa Pesisir lebih cepat dengan harga kelangkaan kaca dan obat timur.",
	},
	"bm3_manifes_timur_terbuka": {
		&"desa_pesisir": "Kayu perbaikan perahu dan obat demam dari Duta Soraya tiba di dermaga Nahkoda Pandu di bawah penjagaan pantai ketat.",
		&"desa_rempah": "Nimas menerapkan giliran petik agar buruh tetap memperoleh herba, meski pemulihan lumut lumen berjalan lebih lambat.",
		&"kakademi": "Peneliti Akademi Cahaya menelaah salinan manifes Benua Timur untuk membandingkan pola redupnya kristal lintas laut.",
		&"kpasar": "Bocornya catatan gudang timbunan Serikat lewat informasi buruh melonggarkan pungutan pasar di Pasar Raya.",
		&"ibu_kota": "Paviliun Duta Soraya membuka pertukaran catatan pelayaran dan gejala kristal bersama peneliti Lumina.",
		&"_default": "Terbukanya manifes Benua Timur menghadirkan kayu perahu, obat, serta data lintas laut walau pemulihan lereng rempah melambat.",
	},
	"bm_nota_widya_diam": {
		&"kpermukiman": "Wakil Dewan Widya mengamankan gaji penjaga gerbang dan subsidi gandum tanpa bentrok terbuka dengan Serikat.",
		&"kgate": "Gaji regu gerbang cair tepat waktu, namun Kapten Bratasena mencatat selisih satu peti bercap kuningan yang lolos.",
		&"kpasar": "Subsidi tepung Balai Dewan menjaga harga roti Pasar Raya tetap tenang bagi pedagang dan pembeli harian.",
		&"desa_pesisir": "Nelayan muara melaporkan sekoci malam masih sempat menjemput muatan bercap kuningan dari jalur selatan.",
		&"_default": "Nota tenang Wakil Dewan Widya menyelamatkan gaji gerbang dan subsidi tepung, tetapi meloloskan satu peti kristal bercap kuningan.",
	},
	"bm_nota_bratasena_buka": {
		&"kgate": "Kapten Bratasena menyita peti gelap bercap kuningan secara terbuka; antrean pemeriksaan gerbang kini setara bagi semua kafilah.",
		&"kpasar": "Serikat Dagang pimpinan Saudagar Prawira membekukan pinjaman darurat Balai Dewan sementara sehingga transaksi kredit mengetat.",
		&"kpermukiman": "Balai Dewan mengetatkan belanja kota usai pembekuan pinjaman Serikat, namun wibawa hukum gerbang pulih di mata warga.",
		&"kbawah": "Warga lorong menghargai ketegasan Kapten Bratasena sambil berjaga terhadap gejolak harga akibat penahanan pinjaman.",
		&"_default": "Pembongkaran peti gelap di gerbang memulihkan keadilan aturan, tetapi memicu pembekuan sementara pinjaman darurat Serikat.",
	},
	"bm_buku_publikasi_terbuka": {
		&"kakademi": "Buku data tandingan Kinanti dan Pangeran Cakra beredar terbuka di pelataran Akademi Cahaya bersama catatan Benua Timur.",
		&"kpasar": "Publikasi terbuka data paku segel sempat memicu beli panik minyak lampu dan garam sebelum suasana Pasar Raya kembali tenang.",
		&"kbawah": "Ringkasan pengukuran lentera ditempel dekat Dapur Umum sehingga warga Kota Bawah memahami penyebab redupnya lampu lorong.",
		&"lake": "Pendeta Elian dan warga Danau Cermin menyambut keterbukaan data paku segel untuk menjaga ketenangan perairan kuil.",
		&"ibu_kota": "Ratu Wali Nirmala dan Duta Soraya menggelar penjelasan terbuka di Istana guna meredam keresahan bangsawan.",
		&"_default": "Publikasi terbuka buku data tandingan menyatukan fakta peneliti, warga, dan Benua Timur setelah sempat memicu keresahan singkat pasar.",
	},
	"bm_buku_protokol_terkendali": {
		&"kakademi": "Rektor Seno menjalankan riset gabungan Akademi dan Benua Timur secara senyap agar ketenangan kampus dan pasar terjaga.",
		&"ibu_kota": "Ratu Wali Nirmala dan Duta Soraya mengawal pertukaran catatan teknis tertutup tanpa kegaduhan di ruang sidang.",
		&"kpasar": "Lapak Pasar Raya beroperasi stabil tanpa isu kepanikan berkat protokol informasi terkendali dari Istana dan Akademi.",
		&"kbawah": "Kinanti turun langsung mencatat lentera lorong bersama Kang Jati karena protokol tertutup Akademi belum dibuka bagi rakyat bawah.",
		&"snow": "Penjaga Nila tetap memantau getaran celah es Puncak Beku sambil menanti hasil riset tertutup dari Akademi.",
		&"_default": "Protokol terkendali Rektor Seno dan Ratu Wali Nirmala menjaga stabilitas pasar, sementara warga bawah dibiarkan tanpa penjelasan terbuka.",
	},
	"bm_sendaru_reformasi_cakra": {
		&"ibu_kota": "Pangeran Cakra mengesahkan reformasi wajib militer sukarela dan audit transparan anggaran barak Benteng Sendaru.",
		&"village": "Pemuda Desa Lumina kembali tenang menggarap ladang dan meronda desa tanpa bayang-bayang surat tarik paksa.",
		&"desa_pertanian": "Petani muda tujuh ladang bertahan di Lumbung Barat sehingga panen gandum dan perbaikan lumbung berjalan penuh.",
		&"desa_ternak": "Kusir muda Juragan Mahesa tetap menggerakkan kafilah penuh sambil menyiapkan pengawalan berpasangan untuk ruas utara.",
		&"desa_pesisir": "Nelayan muda Desa Pesisir bebas melaut tanpa ancaman tarik paksa barak utara.",
		&"training_glade": "Latihan warga di Arena Latihan kembali berlangsung sukarela bersama Penjaga Desa.",
		&"_default": "Reformasi wajib militer sukarela Pangeran Cakra membebaskan lima desa dari tarik paksa meski kesiapan barak utara sempat menipis.",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"ibu_kota": "Panglima Agung Gandewa mengerahkan barisan Garda Surya dan logistik cepat untuk memperkokoh Benteng Sendaru.",
		&"road": "Patroli prajurit berbendera surya mengamankan Jalan Raya Lama dari bandit, tetapi antrean kereta ransum memanjang.",
		&"desa_pertanian": "Setoran ransum cepat untuk Benteng Sendaru menekan cadangan kas petani Lumbung Barat.",
		&"desa_pesisir": "Pesanan ikan asap dan garam barak utara memadati tungku Desa Pesisir di tengah naiknya pungutan cukai pesisir.",
		&"snow": "Pasokan logistik menuju jalur utara menopang pos jaga di sekitar lereng Puncak Beku.",
		&"_default": "Pasokan cepat Panglima Gandewa memperkokoh pertahanan Benteng Sendaru, namun beban ransum dan cukai desa tetap berat.",
	},
	"bm_balai_mandiri_koperasi": {
		&"kgate": "Balai Pemburu Tapak Senja menolak penyatuan barak dan bertahan lewat iuran koperasi lima desa; panggilan desa tetap utama, sementara bengkel Lingga menghemat baja.",
		&"village": "Warga Desa Lumina ikut iuran koperasi Balai sehingga laporan gangguan monster di pinggir hutan selatan langsung direspons cepat.",
		&"desa_pertanian": "Lumbung Barat Bu Prapti menyisihkan iuran gandum untuk koperasi Balai agar gerobak panen selalu diprioritaskan pemburu.",
		&"desa_ternak": "Juragan Mahesa menopang kas koperasi kafilah Balai Tapak Senja demi pengawalan cepat di koridor padang timur.",
		&"meadow": "Pak Joko di Padang Angin lega panggilan ladang tetap diutamakan pemburu Balai walau zirah mereka ditambal hemat.",
		&"kbawah": "Bengkel Kang Jati ikut menyisihkan paku dan besi sisa untuk membantu bengkel Perakit Lingga yang menjaga kemandirian Balai.",
		&"_default": "Balai Tapak Senja bertahan mandiri lewat koperasi lima desa dan kafilah; panggilan warga tetap utama namun dana baja dan senjata menipis.",
	},
	"bm_balai_piagam_garnisun": {
		&"kgate": "Balai Tapak Senja meneken Piagam Garnisun bersama Kapten Bratasena; gaji dan peti baja aman, namun tugas pos perbatasan menggeser antrean kontrak desa.",
		&"village": "Warga Desa Lumina mendengar pemburu Balai kini berbaja lengkap, tetapi laporan satwa liar di tepi kampung harus menunggu giliran perbatasan.",
		&"road": "Regu pemburu berpiagam berpatroli terpadu dengan Garnisun sepanjang poros Jalan Raya Lama hingga jalur utara.",
		&"kpasar": "Bengkel logam Pasar Raya kebanjiran pesanan zirah dan baja dari dana Piagam Garnisun, sementara pedagang desa jauh menyewa kawal sendiri.",
		&"ibu_kota": "Panglima Agung Gandewa meresmikan alokasi baja dan barak bagi Balai Tapak Senja untuk memperkuat sabuk perbatasan kerajaan.",
		&"meadow": "Petani Padang Angin melihat regu Balai melintas rapi ke utara, namun bantuan mengusir hama ladang tiba lebih lambat dari biasa.",
		&"_default": "Piagam Garnisun mengamankan baja, gaji, dan barak Balai Tapak Senja, dengan harga tertundanya panggilan monster dari desa terpencil.",
	},
	"bm_kuil_rawat_warga": {
		&"lake": "Pendeta Elian membuka panduan perawatan lentera dan tanda paku segel Kuil Penjaga Cahaya bagi perajin lima desa dengan dukungan Pertapa Sura dan Penjaga Nila.",
		&"village": "Pak Besi dan perajin Desa Lumina merawat pelita kampung secara mandiri memakai panduan Kuil, sambil menjaga ketat serpihan cadangan dari pencuri.",
		&"kpermukiman": "Katedral Cahaya di bawah Uskup Vaelen mengingatkan Balai Dewan bahwa peredaran panduan lentera ke desa berisiko memicu kebocoran serpihan ke pemburu liar.",
		&"kakademi": "Rektor Seno mencatat risiko pengawasan serpihan terbuka, sementara Kinanti memetakan bengkel lima desa yang kini aktif melaporkan pendar pelita.",
		&"kbawah": "Perajin Kota Bawah menyalin panduan perawatan lentera agar lampu lorong dekat Dapur Umum tak lagi menunggu antrean jatah kota atas.",
		&"swamp": "Pertapa Sura menyertakan catatan tanda retakan akar Rawa Senja dalam panduan warga agar perajin desa mengenali paku segel yang tak boleh dipaksa.",
		&"snow": "Penjaga Nila mengirim catatan perawatan pelita tahan beku dari Puncak Beku untuk melengkapi panduan terbuka lima desa.",
		&"_default": "Panduan terbuka perawatan lentera Pendeta Elian memandirikan lima desa, namun menimbulkan kecemasan Katedral atas kebocoran serpihan ke pemburu liar.",
	},
	"bm_kuil_jaga_katedral": {
		&"lake": "Stok serpihan cadangan Kuil Penjaga Cahaya kini dicatat terpusat bersama Katedral dan Akademi; penjarah liar menjauh, namun Pendeta Elian cemas atas kuota desa pinggiran.",
		&"village": "Desa Lumina harus menunggu kedatangan kurir resmi Katedral dan Akademi setiap pekan bila dudukan pelita jalan meredup.",
		&"kpermukiman": "Penjagaan terpusat Uskup Vaelen dan Rektor Seno membuat lentera Katedral dan distrik kota menyala paling stabil, meski surat kuota desa luar menumpuk.",
		&"kakademi": "Akademi Cahaya mengunci penyimpanan serpihan bersama Katedral agar bebas penjarah dan menstabilkan kalibrasi lentera Kota Lumina.",
		&"kbawah": "Lampu utama tangga Kota Bawah menyala lebih stabil di bawah perawatan terpusat Katedral, tetapi gang pinggiran tetap mendapat giliran kuota terakhir.",
		&"desa_rempah": "Peramu Nimas mencatat jalur kurir kuota Katedral membuat desa terpencil makin bergantung pada jadwal kiriman serpihan dari Kota Lumina.",
		&"snow": "Kiriman serpihan resmi Katedral tiba tertib di pos Puncak Beku tanpa gangguan penjarah, walau kampung lembah kian bergantung pada jadwal kota.",
		&"_default": "Pemusatan stok serpihan di Katedral dan Akademi menstabilkan lentera kota serta meredam penjarah, tetapi membuat desa luar makin bergantung pada kuota kota.",
	},
}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


## Mengembalikan daftar catatan perkembangan Atlas wilayah berdasarkan 18 flag Okta-Quest.
## Mengembalikan [] bila gs == null atau 0 flag cabang aktif.
static func branch_region_updates(region_id: StringName, gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_REGION_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_reg: Dictionary = BRANCH_REGION_UPDATES.get(flag_key, {}) as Dictionary
		if by_reg.is_empty():
			continue
		var line: String = ""
		if region_id == &"":
			line = str(by_reg.get(&"_default", ""))
		elif by_reg.has(region_id):
			line = str(by_reg.get(region_id, ""))
		if not line.is_empty():
			out.append(_clean_dashes(line))
	return out


## Mengembalikan ringkasan teks perkembangan wilayah dari 18 flag Okta-Quest.
## Mengembalikan "" bila gs == null atau tidak ada flag yang berdampak pada wilayah tersebut.
static func branch_region_summary(region_id: StringName, gs: GameStateStore) -> String:
	var list: Array[String] = branch_region_updates(region_id, gs)
	if list.is_empty():
		return ""
	return _clean_dashes(" ".join(list))


static func is_visited(gs: GameStateStore, entry: Dictionary) -> bool:
	if gs == null or entry.is_empty():
		return false
	var rid: StringName = entry["id"] as StringName
	if rid == &"village":
		return true
	return gs.visited_maps.has(str(entry["path"]))


static func visited_count(gs: GameStateStore) -> int:
	if gs == null:
		return 0
	var cnt: int = 0
	for e: Dictionary in ENTRIES:
		if is_visited(gs, e):
			cnt += 1
	return cnt


static func region_badges_summary(gs: GameStateStore, entry: Dictionary) -> String:
	if gs == null or entry.is_empty():
		return ""
	var rid: StringName = entry["id"] as StringName
	var badges: PackedStringArray = PackedStringArray()

	if WorldSecretsSpawner.RUNESTONES.has(rid):
		var r_cfg: Dictionary = WorldSecretsSpawner.RUNESTONES[rid] as Dictionary
		var r_read: bool = bool(gs.flags.get(str(r_cfg.get("flag", "")), false))
		badges.append("Prasasti [OK]" if r_read else "Prasasti [?]")

	if WorldSecretsSpawner.LIGHT_SHRINES.has(rid) or rid == &"cave":
		badges.append("Altar Cahaya")

	if rid == &"village":
		badges.append("Pohon Induk (Tetua Bram & Galih)")
	elif rid == &"desa_pertanian":
		badges.append("Lumbung Barat (Bu Prapti)")
	elif rid == &"desa_rempah":
		badges.append("Kebun Herba (Nimas)")
	elif rid == &"desa_ternak":
		badges.append("Kandang & Kafilah (Juragan Mahesa)")
	elif rid == &"desa_pesisir":
		badges.append("Dermaga Teluk (Nahkoda Pandu)")
	elif rid == &"snow":
		var s_ok: bool = bool(gs.flags.get("snow_braziers_blessed", false))
		badges.append("Obor Kuno [OK]" if s_ok else "Obor Kuno [?]")
	elif rid == &"meadow":
		var m_ok: bool = bool(gs.flags.get("meadow_chimes_harmonized", false))
		badges.append("Lonceng Angin [OK]" if m_ok else "Lonceng Angin [?]")
		badges.append("Pos Pengintai Lintang")
	elif rid == &"cave":
		var c_ok: bool = bool(gs.flags.get("clue_iron_valley_gate", false))
		badges.append("Rel Timur [OK]" if c_ok else "Rel Timur [?]")
	elif rid == &"lake":
		var l_ok: bool = bool(gs.flags.get("lake_lanterns_blessed", false))
		badges.append("Lentera Cermin [OK]" if l_ok else "Lentera Cermin [?]")
	elif rid == &"river":
		var rv_ok: int = int(gs.flags.get("env_traps_harvested", 0))
		badges.append("Bubu Muara [OK]" if rv_ok > 0 else "Bubu Muara [?]")
	elif rid == &"swamp":
		var sw_ok: bool = bool(gs.flags.get("swamp_wards_purified", false))
		badges.append("Segel Rawa [OK]" if sw_ok else "Segel Rawa [?]")
	elif rid == &"road":
		var rd_ok: bool = bool(gs.flags.get("clue_road_imperial_edict", false))
		badges.append("Piagam Aurel [OK]" if rd_ok else "Piagam Aurel [?]")
	elif rid == &"kgate":
		badges.append("Balai Pemburu Tapak Senja")
	elif rid == &"kpasar":
		badges.append("Serikat Dagang (Saudagar Prawira)")
	elif rid == &"kpermukiman":
		badges.append("Balai Dewan (Wakil Dewan Widya)")
	elif rid == &"kakademi":
		badges.append("Akademi Cahaya (Rektor Seno & Kinanti)")
	elif rid == &"kbawah":
		badges.append("Paguyuban Kota Bawah (Kang Jati)")
	elif rid == &"ibu_kota":
		badges.append("Garda Surya Istana (Ksatria Wira)")

	if CaravanDatabase.get_stop(rid).size() > 0:
		badges.append("Pos Kafilah")

	var fid: String = str(entry.get("fish_id", ""))
	if not fid.is_empty():
		var f_ok: bool = gs.caught_fish_species.has(fid)
		badges.append("Ikan [OK]" if f_ok else "Ikan [?]")

	return " · ".join(badges)


static func format_milestone_reward(ms: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	parts.append("+%dG · +%d EXP" % [int(ms["gold"]), int(ms["exp"])])
	var iid: StringName = ms["item_id"] as StringName
	var qty: int = int(ms["item_qty"])
	if iid != &"" and qty > 0:
		parts.append("+%d %s" % [qty, ItemDatabase.display_name(iid)])
	return " · ".join(parts)


static func can_claim_milestone(gs: GameStateStore, need_count: int) -> bool:
	if gs == null:
		return false
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_count:
			if bool(gs.flags.get(str(ms["flag"]), false)):
				return false
			return visited_count(gs) >= need_count
	return false


static func claim_milestone(gs: GameStateStore, need_count: int) -> Dictionary:
	if not can_claim_milestone(gs, need_count):
		return {"ok": false}
	for ms: Dictionary in MILESTONES:
		if int(ms["need"]) == need_count:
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

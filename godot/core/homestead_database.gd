class_name HomesteadDatabase
extends RefCounted
## Katalog fasilitas pemugaran & dekorasi Rumah Markas Arka (Pilar 3 GAME_DESIGN.md):
## Rumah sederhana di Desa Lumina yang dibangun pelan-pelan dari jerih payah sendiri
## bersama pengrajin lokal (Pak Besi, Bu Rina, kayu tepi Hutan Lumina, & rempah desa),
## memberi pasif permanen, stasiun interaktif di home.tscn, dan Rested Buff kenyamanan.

const UPGRADES: Array[Dictionary] = [
	{
		"id": &"workshop",
		"name_key": "home_upg_workshop_name",
		"name_fallback": "Bengkel Perkakas Markas",
		"desc_key": "home_upg_workshop_desc",
		"desc_fallback": "Meja tempa pribadi dari paron bekas Pak Besi dan kayu keras tepi Hutan Lumina (+1 ATK permanen, +2 Kenyamanan).",
		"craftsman_note": "Pak Besi menyumbangkan landasan kecil bekas bengkel tenggara dan mengajari cara merawat bilah agar tetap seimbang sepulang berkelana.",
		"cost_gold": 60,
		"ingredients": {"ore": 2},
		"comfort": 2,
		"category": "facility",
	},
	{
		"id": &"kitchen",
		"name_key": "home_upg_kitchen_name",
		"name_fallback": "Dapur Rempah Hangat",
		"desc_key": "home_upg_kitchen_desc",
		"desc_fallback": "Rak toples madu hutan dan bumbu racikan Bu Rina beserta herba Desa Rempah - masakan lebih awet dan memulihkan lebih banyak (+2 Kenyamanan).",
		"craftsman_note": "Bu Rina dari Penginapan Daun Emas menitipkan takaran kaldu hangat dan toples rempah kering agar tungku rumah selalu beraroma sup.",
		"cost_gold": 50,
		"ingredients": {"fish": 2, "honey": 1},
		"comfort": 2,
		"category": "facility",
	},
	{
		"id": &"arcane_study",
		"name_key": "home_upg_study_name",
		"name_fallback": "Sudut Studi Mantra",
		"desc_key": "home_upg_study_desc",
		"desc_fallback": "Meja baca kayu jati tepi Hutan Lumina bertatahkan serpihan kristal tenang untuk menelaah catatan Ordo (+6 MP maks, +1 MAG, +2 Kenyamanan).",
		"craftsman_note": "Dirakit dari papan tua gergajian penebang desa dan tatakan batu halus untuk memusatkan pendar kristal tanpa membebani pikiran.",
		"cost_gold": 80,
		"ingredients": {"shard": 2, "jelly": 2},
		"comfort": 2,
		"category": "facility",
	},
	{
		"id": &"gallery_wing",
		"name_key": "home_upg_gallery_name",
		"name_fallback": "Sayap Loteng & Rak Koleksi",
		"desc_key": "home_upg_gallery_desc",
		"desc_fallback": "Tangga kayu pinus tepi hutan menuju loteng pajangan piala, botol pesan, dan salinan prasasti perjalanan (+2 Kenyamanan).",
		"craftsman_note": "Balok-balok pinus kering dari tepi Hutan Lumina dirangkai sendiri menjadi loteng hangat tempat kenangan seluruh penjuru benua tersimpan rapi.",
		"cost_gold": 100,
		"ingredients": {"ore": 2, "pelt": 2},
		"comfort": 2,
		"category": "facility",
	},
	{
		"id": &"cozy_rug",
		"name_key": "home_decor_rug_name",
		"name_fallback": "Karpet Tenun Hangat",
		"desc_key": "home_decor_rug_desc",
		"desc_fallback": "Karpet tebal hasil tenunan warga Desa Lumina dengan wol hangat dan pewarna akar desa (+1 Kenyamanan Rested Buff).",
		"craftsman_note": "Ditenun dengan pola kotak-kotak hangat khas desa untuk meredam dinginnya lantai papan saat hujan malam turun di alun-alun.",
		"cost_gold": 25,
		"ingredients": {"wool_fleece": 1, "pelt": 1},
		"comfort": 1,
		"category": "decor",
	},
	{
		"id": &"potted_plant",
		"name_key": "home_decor_plant_name",
		"name_fallback": "Tanaman Pot Segar",
		"desc_key": "home_decor_plant_desc",
		"desc_fallback": "Pot tanah liat berisi pucuk herba harum dari Desa Rempah dan benih kebun Pak Darto yang menyegarkan ruangan (+1 Kenyamanan Rested Buff).",
		"craftsman_note": "Tanah gembur dari ladang barat Pak Darto dipadu herba tahan teduh kiriman Nimas membuat sudut rumah terasa hidup sepanjang hari.",
		"cost_gold": 20,
		"ingredients": {"herb": 2},
		"comfort": 1,
		"category": "decor",
	},
	{
		"id": &"hearth_lantern",
		"name_key": "home_decor_lantern_name",
		"name_fallback": "Lentera Perapian",
		"desc_key": "home_decor_lantern_desc",
		"desc_fallback": "Lentera kuningan tempaan bengkel Pak Besi berbingkai kayu tepi hutan yang memancarkan sinar senja hangat (+2 Kenyamanan Rested Buff).",
		"craftsman_note": "Kaca tebalnya meredam angin malam dari celah jendela, menjaga nyala pelita tetap tenang seperti lentera Penginapan Daun Emas.",
		"cost_gold": 35,
		"ingredients": {"wood": 1, "ore": 1},
		"comfort": 2,
		"category": "decor",
	},
	{
		"id": &"trophy_rack",
		"name_key": "home_decor_trophy_name",
		"name_fallback": "Rak Trofi & Senjata",
		"desc_key": "home_decor_trophy_desc",
		"desc_fallback": "Rak kayu olahan tangan sendiri dengan kait besi untuk memajang senjata dan bukti perjalananmu di Benua Lumina (+2 Kenyamanan Rested Buff).",
		"craftsman_note": "Dipasang dari papan kayu pilihan dan pasak besi Pak Besi, menjadi pengingat diam-diam bahwa gubuk kosong dulu kini benar-benar terasa seperti rumah.",
		"cost_gold": 45,
		"ingredients": {"wood": 2, "shard": 1},
		"comfort": 2,
		"category": "decor",
	},
]


static func craftsman_note(u: Dictionary) -> String:
	return str(u.get("craftsman_note", ""))


static func comfort_mood_text(comfort: int) -> String:
	var lv: int = clampi(comfort, 1, 16)
	if lv >= 12:
		return "Rumah terasa hangat, harum rempah, dan dipenuhi jejak jerih payahmu sendiri di Desa Lumina."
	if lv >= 7:
		return "Perapian dan perabotan buatan tangan mulai membuat rumah ini terasa akrab seperti tempat pulang sejati."
	if lv >= 3:
		return "Gubuk kayu pemberian warga kini mulai tertata rapi dan nyaman untuk melepas lelah sepulang berkelana."
	return "Gubuk sederhana yang bersih dan teduh - awal mula tempat tinggalmu di Desa Lumina."


const BRANCH_HOMESTEAD_FLAG_ORDER: Array[String] = [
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

const BRANCH_HOMESTEAD_REFLECTIONS: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Sambil menghangatkan tangan di perapian, teringat aroma gandum Lumbung Barat dan wajah lega Bu Prapti saat timbangan pajak akhirnya dicatat apa adanya.",
	"bm1_kuota_kompromi_aktif": "Malam di Desa Lumina terasa tenang; kesepakatan kuota pangan membuat pasar kota tidak lagi gaduh, meski para petani masih harus terus dijaga nasibnya.",
	"bm1_jalur_pangan_terbuka": "Uap sup hangat di meja dapur mengingatkan pada kepulan tungku Dapur Umum Guru Lestari - setidaknya malam ini warga Kota Bawah tidur dengan perut kenyang.",
	"bm2_kontrak_galih_aktif": "Toples garam di rak dapur kembali penuh berkat kontrak terbatas Galih dan kafilah Juragan Mahesa; besok pagi sebaiknya tetap cek pinggir hutan bersama Raka.",
	"bm2_jalur_tikus_disegel": "Angin malam dari arah timur terdengar lengang tanpa derit gerobak gelap sejak jalan tikus Desa Ternak ditutup; tidur malam ini terasa lebih pulas.",
	"bm2_peti_bertanda_dilacak": "Kepingan lencana kuningan di meja kayu seakan mengingatkan jejak peti bertanda hingga ruang perbendaharaan Ibu Kota - perjalanan ini belum selesai, tapi kamu tidak sendirian.",
	"bm3_ekologi_pulih_keras": "Daun herba kering kiriman Nimas di sudut ruangan tercium lebih harum sejak lereng Desa Rempah dan teluk Desa Pesisir diberi ruang untuk pulih.",
	"bm3_manifes_timur_terbuka": "Menatap nyala kecil lentera rumah, terbayang angin laut Teluk Karang dan cerita Duta Soraya soal pelabuhan di seberang lautan yang menanti terang kembali.",
	"bm_nota_widya_diam": "Menutup jendela malam ini, teringat raut letih Wakil Dewan Widya di Balai Dewan - gaji penjaga gerbang dan tepung pasar memang aman, tapi hati masih mengganjal soal satu peti bercap kuningan yang lolos.",
	"bm_nota_bratasena_buka": "Nyala tungku rumah terasa lebih jujur malam ini; langkah tegas Kapten Bratasena membongkar peti gelap di gerbang membuat kas kota ketat sementara, tetapi setidaknya aturan tak lagi ditekuk diam-diam.",
	"bm_buku_publikasi_terbuka": "Di meja baca terlipat salinan ringkas catatan Kinanti dan Pangeran Cakra; kabar itu sempat bikin pasar cemas, namun jauh lebih lega saat warga bisa saling menjaga dengan fakta yang terbuka.",
	"bm_buku_protokol_terkendali": "Desa Lumina malam ini hening dan pasar kota tetap tenang di bawah protokol Rektor Seno serta Ratu Wali Nirmala, meski kamu teringat Kinanti yang masih mencatat sendiri lentera lorong Kota Bawah.",
	"bm_sendaru_reformasi_cakra": "Terdengar langkah santai pemuda desa melintas di depan rumah; sejak reformasi wajib militer sukarela Pangeran Cakra disahkan, tak ada lagi keluarga yang tidur cemas menunggu surat tarik paksa.",
	"bm_sendaru_pasokan_gandewa": "Pelita kamar menyala stabil di tengah angin utara; barisan Benteng Sendaru kini berdiri kokoh lewat pasokan cepat Panglima Gandewa, tapi kamu tahu petani lima desa sedang berhemat keras.",
	"bm_balai_mandiri_koperasi": "Di sudut rumah, bilah tua yang baru diasah Pak Besi bersandar pada dinding; sejak koperasi Balai Tapak Senja berdiri, pemburu bebas menjawab panggilan desa, meski kas senjata mereka pas-pasan.",
	"bm_balai_piagam_garnisun": "Lentera rumah memantul pada bilah baja baru kiriman Garnisun; sejak piagam Balai Tapak Senja dicap, upah pemburu tepat waktu, tapi panggilan desa kini harus menunggu jadwal pos perbatasan.",
	"bm_kuil_rawat_warga": "Di rak dekat pintu tersimpan salinan panduan perawatan lentera Pendeta Elian dan Pertapa Sura; pelita depan rumah kini bisa dirawat sendiri oleh warga desa, meski semua sepakat menjaga serpihan dari pemburu liar.",
	"bm_kuil_jaga_katedral": "Cahaya pelita di teras rumah menyala hangat menunggu jadwal kurir kuota Katedral; penjagaan terpusat Uskup Vaelen dan Rektor Seno meredam penjarah serpihan, namun desa luar kini sangat bergantung pada kiriman kota.",
}


static func branch_homestead_reflection(gs: GameStateStore) -> String:
	if gs == null:
		return ""
	var active: Array[String] = []
	for flag_key: String in BRANCH_HOMESTEAD_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var line: String = str(BRANCH_HOMESTEAD_REFLECTIONS.get(flag_key, ""))
		if not line.is_empty():
			active.append(line)
	if active.is_empty():
		return ""
	return active[posmod(maxi(1, gs.world_day) - 1, active.size())]


static func display_name(u: Dictionary) -> String:
	var k: String = str(u.get("name_key", ""))
	if not k.is_empty():
		var t: String = TranslationServer.translate(k)
		if t != k and not t.is_empty():
			return t
	return str(u.get("name_fallback", String(u.get("id", &""))))


static func display_desc(u: Dictionary) -> String:
	var k: String = str(u.get("desc_key", ""))
	if not k.is_empty():
		var t: String = TranslationServer.translate(k)
		if t != k and not t.is_empty():
			return t
	return str(u.get("desc_fallback", ""))


## Menghitung Level Kenyamanan Rumah (ala Valheim): dasar 1 + total poin kenyamanan fasilitas & dekorasi.
static func comfort_level(built: Array[StringName], has_ember_lamp: bool = false) -> int:
	var level: int = 1
	for id: StringName in built:
		var u: Dictionary = get_upgrade(id)
		level += int(u.get("comfort", 1))
	if has_ember_lamp:
		level += 1
	return clampi(level, 1, 16)


## Menghitung bonus Rested Buff saat tidur di Rumah Arka berdasarkan Level Kenyamanan.
static func rested_buff_stats(comfort: int) -> Dictionary:
	var lv: int = clampi(comfort, 1, 16)
	var duration_sec: float = 180.0 + float(lv - 1) * 45.0
	var stamina_mult: float = 1.15 + minf(0.35, float(lv - 1) * 0.03)
	var max_hp_bonus: int = lv * 3
	var atk_bonus: int = int(lv / 4)
	return {
		"comfort": lv,
		"duration_sec": duration_sec,
		"stamina_regen_mult": stamina_mult,
		"max_hp_bonus": max_hp_bonus,
		"atk_bonus": atk_bonus,
	}


static func get_upgrade(id: StringName) -> Dictionary:
	for u: Dictionary in UPGRADES:
		if (u["id"] as StringName) == id:
			return u
	return {}


static func has_upgrade(id: StringName) -> bool:
	return not get_upgrade(id).is_empty()


static func can_build(inv: Dictionary, gold: int, built: Array[StringName], id: StringName) -> bool:
	if built.has(id):
		return false
	var u: Dictionary = get_upgrade(id)
	if u.is_empty():
		return false
	if gold < int(u.get("cost_gold", 0)):
		return false
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		if InventoryLogic.count_item(inv, StringName(str(k))) < int(need[k]):
			return false
	return true


static func format_cost(inv: Dictionary, u: Dictionary) -> String:
	var parts: PackedStringArray = PackedStringArray()
	var g: int = int(u.get("cost_gold", 0))
	if g > 0:
		parts.append("%d G" % g)
	var need: Dictionary = u.get("ingredients", {}) as Dictionary
	for k: Variant in need.keys():
		var iid: StringName = StringName(str(k))
		parts.append("%s %d/%d" % [
			ItemDatabase.display_name(iid),
			InventoryLogic.count_item(inv, iid),
			int(need[k]),
		])
	return " · ".join(parts)

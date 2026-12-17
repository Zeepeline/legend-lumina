class_name VillageWeekDatabase
extends RefCounted
## Isi Bab 1A Hari 3-7 ("Seminggu di Desa Lumina") dan hari bebas sesudahnya.
## Semua hari ini berjalan di story_stage 6 supaya jumlah stage dan save lama tetap berlaku.
## flags: ch1a_day (hari cerita), ch1a_task (Task), ch1a_spots (nomor titik yang sudah selesai).

enum Task { BRIEFING, WORKING, EVENING, NIGHT }

const FIRST_DAY: int = 3
const LAST_DAY: int = 7
const FREE_DAY: int = 8
const FEED_SPOTS: int = 3
const RABBIT_HOPS: int = 3
const ORE_SPOTS: int = 3
const WOOD_NEEDED: int = 3
const SOUP_EACH: int = 3
const GUESTS: Array[String] = ["npc_farmer_name", "npc_lina_name", "npc_smith_name", "npc_guard_name"]

## Koordinat lokal peta desa. "look" = titik gambar relatif terhadap titik interaksi (tepat di depan pagar teras).
const REPAIR_SPOTS: Array[Dictionary] = [
	{"pos": Vector2(606.0, 846.0), "fence": "FarmFenceWM_SH_1", "prompt": "Perbaiki Pagar [E]"},
	{"pos": Vector2(702.0, 846.0), "fence": "FarmFenceWM_SH_4", "prompt": "Perbaiki Pagar [E]"},
	{"pos": Vector2(400.0, 874.0), "look": Vector2(0.0, -13.0), "prompt": "Tambal Teras Gubuk [E]"},
]
const TROUGH_SPOTS: Array[Vector2] = [Vector2(322.0, 212.0), Vector2(250.0, 268.0), Vector2(160.0, 272.0)]
const RABBIT_SPOTS: Array[Vector2] = [Vector2(150.0, 772.0), Vector2(62.0, 860.0), Vector2(186.0, 906.0)]
const ORE_POSITIONS: Array[Vector2] = [Vector2(552.0, 872.0), Vector2(640.0, 890.0), Vector2(730.0, 884.0)]
const LOGGER_POS: Vector2 = Vector2(388.0, 912.0)
const PEN_POS: Vector2 = Vector2(326.0, 236.0)
const BASKET_SPOTS: Array[Vector2] = [Vector2(276.0, 876.0), Vector2(296.0, 880.0)]
const SOUP_POS: Vector2 = Vector2(512.0, 632.0)
const TABLE_POS: Vector2 = Vector2(512.0, 712.0)
const BRAM_POS: Vector2 = Vector2(486.0, 145.0)

const DAYS: Dictionary = {
	3: {
		"title": "Menambal yang Rusak",
		"giver": "npc_lumberjack_name", "giver_name": "Penduduk Desa", "giver_pos": LOGGER_POS,
		"morning": "Hari ke-3! Penduduk Desa menunggumu di depan gubuk dengan sisa kayu tebangan.",
		"brief": [
			"Pagi! Ini sisa kayu kering yang kita tebang tempo hari. Sayang kalau cuma jadi kayu bakar.",
			"Pagar ladang Pak Darto patah di dua tempat, anehnya patahan kayunya rapi sekali. Teras gubukmu juga masih bolong. Kita benahi bareng, yuk!",
			"Kamu pegang palu, aku yang ukur papan.",
		],
		"todo": "Perbaiki 2 pagar ladang Pak Darto dan teras gubukmu",
		"midterm": "Kayu tebangan hari pertama sekarang dipakai untuk membenahi desa.",
		"done": [
			"Wah, rapi banget! Pagarnya malah lebih kokoh dari yang lama.",
			"Teras gubukmu juga sudah pantas disebut rumah. Nanti kalau ada papan lebih dari pinggir hutan, kusisakan lagi.",
		],
		"gold": 15, "exp": 20,
		"mila": [
			"Kak! Aku dengar bunyi palu dari tadi pagi. Terasnya udah nggak bolong lagi!",
			"Dulu aku suka ngumpet di kolong situ kalau main petak umpet. Sekarang harus cari tempat baru, deh.",
			"Besok Ibu Lina mau minta tolong soal ternak. Kakak bisa bantu, kan?",
		],
		"night": ["Papan teras tidak lagi berderit waktu diinjak. Malam ini angin lembap dari arah hutan tetap tertahan di luar."],
	},
	4: {
		"title": "Ternak Bu Lina",
		"giver": "npc_lina_name", "giver_name": "Lina", "giver_pos": Vector2(636.0, 516.0),
		"morning": "Hari ke-4! Temui Lina. Ternaknya butuh bantuan.",
		"brief": [
			"Pagi, {player}! Untung kamu lewat. Aku kewalahan dari subuh.",
			"Tiga bak pakan masih kosong, dan si Putih lolos waktu pintu kandang kubuka. Semalam ternak-ternak sempat gelisah gara-gara suara aneh dari selatan.",
			"Tolong isi baknya dulu, ya. Habis itu cari kelincinya. Biasanya dia lari ke rumput di barat daya desa.",
		],
		"todo": "Isi 3 bak pakan di peternakan",
		"midterm": "Kalau ternaknya kenyang, Lina bisa istirahat sebentar.",
		"done": [
			"Ketemu! Aduh, bikin cemas saja kamu, Putih.",
			"Lihat, yang lain langsung mengerubungi dia. Kandangnya tenang lagi.",
			"Makasih banyak, {player}. Kapan pun kamu mau mampir mengelus mereka, pintu kandang selalu terbuka.",
		],
		"gold": 15, "exp": 25,
		"mila": [
			"Kakak berhasil nangkap Putih?! Aku aja dikibulin terus tiap mau ngasih wortel!",
			"Kata Ibu Lina, Putih cuma mau ikut orang yang langkahnya tenang. Berarti Kakak orangnya sabar.",
			"Besok coba mampir ke bengkel Pak Besi di timur desa. Mukanya memang serem, tapi sebenarnya baik kok.",
		],
		"night": ["Di lengan baju masih tertinggal bau jerami kering. Anehnya, kamu tersenyum kecil waktu menyadarinya."],
	},
	5: {
		"title": "Tungku Pak Besi",
		"giver": "npc_smith_name", "giver_name": "Pak Besi", "giver_pos": Vector2(876.0, 846.0),
		"morning": "Hari ke-5! Temui Pak Besi di bengkelnya, timur desa.",
		"brief": [
			"Kamu yang benerin pagar Pak Darto? Pukulan palumu lumayan rapi. Sini, ada kerjaan.",
			"Gerobak bijihku oleng di jalan selatan gara-gara bekas roda asing. Tiga bongkah jatuh. Pungutkan.",
			"Bawakan juga tiga kayu kering buat tungku. Kiriman arang dari Pasar Kota telat datang. Nanti kapakmu kutempa ulang. Gratis.",
		],
		"todo": "Pungut 3 bijih di jalan selatan",
		"midterm": "Kapak yang lebih tajam membuat pohon lebih cepat tumbang.",
		"done": [
			"Pompa apinya. Terus... jangan berhenti... nah, tahan di situ!",
			"Hantam pas besinya merah cerah... cukup! Celup ke bak air.",
			"Nih, pegang. Rasakan bedanya. Pohon yang tadinya empat tebasan sekarang cukup dua.",
			"Kalau butuh perbaikan alat, pintu bengkelku terbuka. Jangan bilang-bilang ke orang lain aku ngomong begini.",
		],
		"gold": 10, "exp": 30,
		"mila": [
			"Kapak Kakak kinclong banget! Kata Bu Sari, Pak Besi nggak pernah mau nempa gratis buat pendatang baru, lho.",
			"Besok wortel di petak Kakak udah bisa dipanen! Aku ngitung tiap pagi. Satu... dua... tiga... empat hari!",
		],
		"night": ["Lenganmu pegal seharian, tapi mata kapak di samping dipan berkilau pelan kena cahaya lentera."],
	},
	6: {
		"title": "Panen Pertama",
		"giver": "npc_farmer_name", "giver_name": "Pak Darto", "giver_pos": Vector2(656.0, 656.0),
		"morning": "Hari ke-6! Sayurmu sudah siap dipanen. Temui Pak Darto di ladang.",
		"brief": [
			"Nah, ini dia! Sudah lihat petakmu pagi ini? Daunnya subur sampai menutup guludan!",
			"Kualitasnya nggak kalah sama kiriman dari Desa Pertanian. Panen semuanya, ya. Pegang pangkal daunnya, goyang sedikit, baru tarik.",
		],
		"todo": "Panen sayur di petakmu",
		"midterm": "Benih yang kamu tanam di hari kedua akhirnya jadi.",
		"done": [
			"Bagus-bagus semua! Padahal kamu baru beberapa hari pegang cangkul di sini.",
			"Sebagian kutaruh di keranjang depan gubukmu. Bibitnya kusisakan juga, jadi kamu bisa tanam lagi kapan saja.",
			"Panen sebanyak ini terlalu sayang dimakan sendirian. Besok pagi coba bicara sama Tetua Bram.",
		],
		"gold": 25, "exp": 30,
		"mila": [
			"Wortelnya gede banget! Boleh aku gigit satu? ...Manis, renyah lagi!",
			"Kalau besok dimasak bareng-bareng di alun-alun, aku mau bantu ngaduk kualinya!",
		],
		"night": ["Wangi tanah basah dan sayur segar memenuhi gubuk. Untuk pertama kalinya sejak hanyut di sungai, tidurmu benar-benar pulas."],
	},
	7: {
		"title": "Makan Bersama",
		"giver": "npc_elder_name", "giver_name": "Tetua Bram", "giver_pos": BRAM_POS,
		"morning": "Hari ke-7! Temui Tetua Bram di utara desa.",
		"brief": [
			"Pagi, {player}. Darto baru saja cerita panenmu melimpah.",
			"Di Desa Lumina ada kebiasaan lama: panen pertama tetangga baru dimasak dan dimakan bersama. Sudah lama sekali kita tidak sempat mengadakannya.",
			"Undang Pak Darto, Lina, Pak Besi, dan Penjaga Desa. Kuali besarnya biar kusiapkan bersama Bu Rina di alun-alun.",
		],
		"todo": "Undang warga makan bersama",
		"midterm": "Baru beberapa hari lalu warga masih menjaga jarak. Hari ini kamu yang menjamu mereka.",
		"done": [],
		"gold": 30, "exp": 50,
		"mila": [],
		"night": ["Suara tawa dan bau sup hangat dari alun-alun masih terngiang. Malam ini gubuk itu benar-benar terasa seperti rumah."],
	},
}

const INVITES: Dictionary = {
	"npc_farmer_name": ["Makan bersama? Punggungku mendadak sembuh! Aku bawa kentang hasil ladang."],
	"npc_lina_name": ["Aku pasti ikut! Mila sudah lari duluan ke alun-alun. Biar kubawakan roti hangat."],
	"npc_smith_name": ["Hmph. Ramai-ramai bukan kesukaanku. ...Jam berapa mulainya?"],
	"npc_guard_name": ["Aku? Diundang juga? ...Ehem. Gerbang selatan biar gantian dijaga sebentar. Aku datang, {player}."],
}

## Sapaan warga di luar cutscene: hari terkecil yang berlaku -> kalimat.
const CHATTER: Dictionary = {
	"npc_guard_name": {
		3: "Pagi, {player}. Kudengar kamu mau benerin pagar Pak Darto. Bagus - asal jangan bikin repot.",
		5: "Oh, {player}. Lewat saja. Kamu sudah nggak perlu kuperiksa tiap keluar gerbang.",
		7: "Belakangan obor asing makin sering kelihatan di batas selatan hutan, tapi syukurlah ada Raka ikut memantau.",
		8: "Sup kemarin masih teringat, {player}. Kalau kamu siap bantu mengusir gerombolan Jamur Air di selatan, bilang saja.",
	},
	"npc_farmer_name": {
		3: "Petakmu kelihatan subur, {player}. Sabar ya, sayur nggak bisa disuruh tumbuh buru-buru.",
		5: "Kafilah gandum dari Desa Pertanian agak melambat pekan ini. Untung ladang desa kita sendiri masih hijau.",
		6: "Tanahmu bisa ditanam lagi, lho. Jangan dibiarkan nganggur terlalu lama!",
		8: "Rasanya tenang lihat kebun depan gubukmu terurus, {player}. Kamu cocok tinggal di sini.",
	},
	"npc_smith_name": {
		3: "Suara palu dari ladang tadi itu kamu? Lumayan rata pukulannya.",
		6: "Kapaknya masih tajam? Kalau tumpul, jangan diasah sembarangan. Bawa ke bengkelku.",
		8: "Pasokan bijih dari jalur Pasar Kota makin seret, {player}. Jaga baik-baik perkakas yang kamu punya.",
	},
	"npc_lina_name": {
		3: "Warga mulai sering menyebut namamu, {player}. Yang baik-baik, kok.",
		5: "Si Putih sekarang jinak banget. Setiap pagi dia nunggu di dekat pagar seolah nyari kamu.",
		7: "Mila semangat sekali dari pagi buat ikut memasak di alun-alun. Terima kasih sudah sering menemaninya, {player}.",
		8: "Desa ini terasa jauh lebih hangat sejak kamu tinggal di sini, {player}.",
	},
	"npc_elder_name": {
		3: "Kerjakan pelan-pelan saja, {player}. Warga desa memperhatikan, meski jarang mereka ucapkan.",
		6: "Hutan selatan beberapa malam ini lebih sunyi dari biasanya. Jangan berjalan terlalu jauh saat hari gelap, Nak.",
		8: "Gubuk itu rumahmu, {player}. Tinggallah selama yang kamu mau.",
	},
	"npc_lumberjack_name": {
		3: "Hutan masih luas, {player}. Tebang secukupnya, nanti bertunas lagi.",
		6: "Kemarin aku sempat melihat bekas sepatu bot berat di dekat jalur gerobak selatan. Sudah kulaporkan ke Penjaga Desa.",
	},
	"npc_inn_name": {
		3: "Kayu kering yang kamu antar bikin api tungku awet semalaman, {player}. Mampir saja kalau lapar.",
		6: "Kiriman rempah dari pasar sempat telat, tapi sayur segar dari ladangmu bikin kuah sup besok pasti sedap!",
		8: "Kalau lelah keliling desa, pintu Kedai Daun Emas selalu terbuka buatmu, {player}.",
	},
	"npc_merchant_name": {
		3: "Ah, tetangga baru yang rajin bantu warga! Maaf ya kalau stok barang kota di kiosku agak tipis pekan ini.",
		6: "Kafilah dari Pasar Kota mengeluh jalur selatan makin sering diganggu bandit. Hati-hati kalau keluar gerbang, {player}.",
		8: "Senang lihat kamu sudah betah di Desa Lumina, {player}. Kalau butuh ramuan bekal, mampir saja ke kiosku.",
	},
	"npc_hunter_name": {
		3: "Jangan terlalu dalam masuk Hutan Lumina dulu, {player}. Satwa di selatan belakangan gampang kaget.",
		6: "Aku menemukan sisa abu perkemahan baru di batas hutan selatan. Penjaga Desa sudah kuberitahu, kita awasi sama-sama.",
		8: "Langkahmu sudah makin mantap, {player}. Kalau Penjaga Desa mengajak membersihkan selatan gerbang, aku bantu jaga dari pinggir hutan.",
	},
}


const BRANCH_WEEK_FLAG_ORDER: Array[String] = [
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

const BRANCH_WEEK_NOTES: Dictionary = {
	"bm1_pajak_ditinjau_istana": "Kabar Alun-Alun Desa: Pak Darto dan warga ikut lega mendengar Lumbung Barat Desa Pertanian diaudit resmi Istana sehingga benih petani selamat dari sitaan.",
	"bm1_kuota_kompromi_aktif": "Kabar Alun-Alun Desa: Harga tepung di kedai Bu Rina dan kios Bu Sari lebih tenang sejak kuota kompromi kota berlaku, walau warga masih berharap nasib petani makin membaik.",
	"bm1_jalur_pangan_terbuka": "Kabar Alun-Alun Desa: Warga Desa Lumina membicarakan kiriman gandum Bu Prapti ke Dapur Umum Kota Bawah; beberapa keluarga ikut menyisihkan sayur kebun di gerobak pagi.",
	"bm2_kontrak_galih_aktif": "Kabar Alun-Alun Desa: Rak kios Bu Sari kembali penuh garam dan paku berkat kontrak terbatas Galih, sementara Pemburu Raka memperketat ronda terhadap pengumpul luar di tepi hutan.",
	"bm2_jalur_tikus_disegel": "Kabar Alun-Alun Desa: Tepi hutan selatan terasa lebih hening tanpa gerobak gelap sejak jalan tikus timur disegel; Tetua Bram dan warga ikut membantu Galih membereskan denda makelar.",
	"bm2_peti_bertanda_dilacak": "Kabar Alun-Alun Desa: Kabar terbongkarnya jejak peti kristal bertanda hingga Ibu Kota membuat warga desa lebih waspada memeriksa setiap muatan asing yang melintas di jalan selatan.",
	"bm3_ekologi_pulih_keras": "Kabar Alun-Alun Desa: Pendar Pohon Induk dan bunga tepi kebun tampak lebih segar sejak lereng Nimas ditertibkan, meski botol kaca obat di kios desa sementara harus dihemat.",
	"bm3_manifes_timur_terbuka": "Kabar Alun-Alun Desa: Obrolan di dekat sumur membahas kabar pelabuhan Benua Timur yang meredup serta datangnya kayu perahu dan obat bagi pesisir selatan.",
	"bm_nota_widya_diam": "Kabar Alun-Alun Desa: Arus gerobak garam dan tepung dari kota masuk lancar berkat subsidi Dewan, walau para kusir masih berbisik soal satu peti bercap kuningan di gerbang.",
	"bm_nota_bratasena_buka": "Kabar Alun-Alun Desa: Warga menghargai ketegasan Kapten Bratasena membongkar peti gelap di gerbang, meski pedagang kota untuk sementara menuntut bayar tunai pada kiriman kios.",
	"bm_buku_publikasi_terbuka": "Kabar Alun-Alun Desa: Selembar ringkasan buku data Kinanti dan Pangeran Cakra ditempel di papan desa; warga kini memahami alasan tanah hutan dan lentera sering meredup.",
	"bm_buku_protokol_terkendali": "Kabar Alun-Alun Desa: Suasana jalur desa dan pasar kota tetap tenang tanpa kepanikan di bawah protokol Akademi, walau Tetua Bram tetap mencatat tanda alam di sekitar Pohon Induk.",
	"bm_sendaru_reformasi_cakra": "Kabar Alun-Alun Desa: Pemuda Desa Lumina kembali bersemangat membantu ladang dan meronda pagar sejak reformasi wajib militer sukarela Pangeran Cakra menghentikan tarik paksa.",
	"bm_sendaru_pasokan_gandewa": "Kabar Alun-Alun Desa: Jalan menuju kota terasa lebih aman oleh patroli Garda Surya, tetapi petani dan bengkel Pak Besi ikut berhemat menanggung beratnya setoran ransum utara.",
	"bm_balai_mandiri_koperasi": "Kabar Alun-Alun Desa: Warga Desa Lumina sepakat menyisihkan hasil kebun untuk iuran koperasi Balai Tapak Senja; panggilan gangguan monster di batas hutan cepat terjawab meski bengkel Balai menghemat baja.",
	"bm_balai_piagam_garnisun": "Kabar Alun-Alun Desa: Kabar Balai Tapak Senja meneken Piagam Garnisun ramai dibahas di dekat sumur; pemburu memang mendapat gaji dan baja baru, namun bantuan ke kampung kecil kini menunggu jadwal perbatasan.",
	"bm_kuil_rawat_warga": "Kabar Alun-Alun Desa: Pak Besi dan warga berkumpul di dekat sumur mencoba panduan perawatan lentera kiriman Pendeta Elian dan Pertapa Sura; desa kian mandiri, meski ronda malam ikut menjaga kotak serpihan dari pemburu liar.",
	"bm_kuil_jaga_katedral": "Kabar Alun-Alun Desa: Warga membicarakan pemusatan stok serpihan oleh Katedral Uskup Vaelen dan Akademi Rektor Seno; penjarah memang berkurang dan kota terang, tetapi Desa Lumina harus bersabar menunggu kurir kuota mingguan.",
}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func all_branch_week_notes(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_WEEK_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var note: String = str(BRANCH_WEEK_NOTES.get(flag_key, ""))
		if not note.is_empty():
			out.append(_clean_dashes(note))
	return out


## Mengembalikan kabar mingguan Desa Lumina yang bereaksi terhadap 18 flag Okta-Quest
## serta kondisi pasokan kios desa bila gs.economy_sim tersedia.
## Mengembalikan "" saat gs == null atau 0 flag cabang aktif.
static func branch_week_note(gs: GameStateStore) -> String:
	var notes: Array[String] = all_branch_week_notes(gs)
	if notes.is_empty():
		return ""
	var base_note: String = notes[posmod(maxi(1, gs.world_day) - 1, notes.size())]
	if gs.economy_sim == null:
		return base_note
	var salt_lvl: int = gs.economy_sim.get_supply_level(&"village", &"sea_salt", gs.flags)
	var nails_lvl: int = gs.economy_sim.get_supply_level(&"village", &"nails", gs.flags)
	var sand_lvl: int = gs.economy_sim.get_supply_level(&"village", &"fine_sand", gs.flags)
	var veg_lvl: int = mini(
		gs.economy_sim.get_supply_level(&"desa_pertanian", &"carrot", gs.flags),
		gs.economy_sim.get_supply_level(&"desa_pertanian", &"cabbage", gs.flags)
	)
	var stall_txt: String = "terjaga"
	if mini(salt_lvl, nails_lvl) <= -2:
		stall_txt = "menipis menunggu gerobak kota"
	elif mini(salt_lvl, nails_lvl) >= 0:
		stall_txt = "terisi lancar di kios Bu Sari"
	var glass_txt: String = "melimpah" if sand_lvl >= 1 else ("cukup" if sand_lvl == 0 else "hemat")
	var veg_txt: String = "subur" if veg_lvl >= 1 else "stabil"
	var econ_tail: String = " (Stok garam & paku desa %s, pasir kuarsa pelita %s, bibit wortel & kubis %s.)" % [
		stall_txt,
		glass_txt,
		veg_txt,
	]
	return _clean_dashes(base_note + econ_tail)


static func day_of(flags: Dictionary) -> int:
	return int(flags.get("ch1a_day", 0))


static func task_of(flags: Dictionary) -> Task:
	return clampi(int(flags.get("ch1a_task", 0)), Task.BRIEFING, Task.NIGHT) as Task


## JSON menyimpan angka sebagai pecahan, jadi selalu dikembalikan ke bilangan bulat.
static func done_spots(flags: Dictionary) -> Array[int]:
	var out: Array[int] = []
	for v: Variant in flags.get("ch1a_spots", []) as Array:
		out.append(int(v))
	return out


static func is_week_day(day: int) -> bool:
	return day >= FIRST_DAY and day <= LAST_DAY


static func format_lines(raw: Array, player_name: String) -> Array[String]:
	var out: Array[String] = []
	for ln: Variant in raw:
		out.append(str(ln).replace("{player}", player_name))
	return out


## Warga yang harus ditemui sekarang (tanda [Misi] di atas kepala).
static func is_objective(npc_key: String, flags: Dictionary) -> bool:
	var day: int = day_of(flags)
	if not is_week_day(day):
		return false
	var task: Task = task_of(flags)
	if task == Task.BRIEFING:
		return npc_key == str((DAYS[day] as Dictionary)["giver"])
	if task != Task.WORKING:
		return false
	if day == 5:
		return npc_key == "npc_smith_name" and done_spots(flags).size() >= ORE_SPOTS
	if day == LAST_DAY:
		return GUESTS.has(npc_key) and not done_spots(flags).has(GUESTS.find(npc_key))
	return false


static func chatter(npc_key: String, flags: Dictionary) -> String:
	var lines: Dictionary = CHATTER.get(npc_key, {}) as Dictionary
	var best: String = ""
	for from_day: int in lines:
		if from_day <= maxi(day_of(flags), FIRST_DAY):
			best = str(lines[from_day])
	return best


## Teks tugas harian untuk HUD dan jurnal.
static func stage_text(flags: Dictionary) -> Dictionary:
	var day: int = day_of(flags)
	if day > LAST_DAY:
		return _free_day_text(flags)
	if not is_week_day(day):
		return {}
	var spec: Dictionary = DAYS[day]
	var out: Dictionary = {
		"stage_title": "Hari %d: %s" % [day, spec["title"]],
		"midterm": str(spec["midterm"]),
		"target_npc_key": "",
	}
	match task_of(flags):
		Task.BRIEFING:
			out["immediate"] = "Temui %s." % spec["giver_name"]
			out["target_npc_key"] = str(spec["giver"])
		Task.WORKING:
			var step: Dictionary = working_step(day, flags)
			out["immediate"] = "%s%s." % [step["text"], step["progress"]]
			out["target_npc_key"] = str(step.get("npc", ""))
		Task.EVENING:
			out["immediate"] = "Temui Mila di alun-alun desa."
		_:
			out["immediate"] = "Kamu bebas keliling desa. Kalau sudah lelah, tidur di gubukmu [E]."
	return out


## Langkah yang sedang dikerjakan: teks, hitungan, dan warga tujuan (bila ada).
static func working_step(day: int, flags: Dictionary) -> Dictionary:
	var n: int = done_spots(flags).size()
	var todo: String = str((DAYS[day] as Dictionary)["todo"])
	match day:
		3:
			return {"text": todo, "progress": " (%d/%d)" % [n, REPAIR_SPOTS.size()]}
		4:
			if n < FEED_SPOTS:
				return {"text": todo, "progress": " (%d/%d)" % [n, FEED_SPOTS]}
			if n < FEED_SPOTS + RABBIT_HOPS:
				return {"text": "Cari kelinci yang lepas di barat daya desa", "progress": ""}
			return {"text": "Antar kelinci ke kandangnya di peternakan", "progress": ""}
		5:
			if n < ORE_SPOTS:
				return {"text": todo, "progress": " (%d/%d)" % [n, ORE_SPOTS]}
			return {"text": "Bawa %d kayu ke Pak Besi. Kayu bisa didapat dengan menebang pohon" % WOOD_NEEDED, "progress": "", "npc": "npc_smith_name"}
		7:
			if n < GUESTS.size():
				return {"text": todo, "progress": " (%d/%d)" % [n, GUESTS.size()]}
			return {"text": "Masak sup panen di kuali alun-alun", "progress": ""}
	return {"text": todo, "progress": ""}


static func _free_day_text(flags: Dictionary) -> Dictionary:
	var hunt: int = int(flags.get("ch1a_hunt_state", 0))
	var left: int = int(flags.get("ch1a_hunt_left", 0))
	if hunt == 1:
		return {
			"stage_title": "Buru Jamur Air (%d tersisa)" % left if left > 0 else "Periksa Jejak Asing",
			"immediate": (
				"Kalahkan gerombolan Jamur Air di pinggir selatan desa (%d tersisa)." % left
				if left > 0 else "Periksa jejak di pinggir selatan gerbang [E]."
			),
			"midterm": "Jamur Air menyeruduk bergantian. Berguling saat mereka merunduk!",
			"target_npc_key": "",
		}
	var hunted: bool = hunt >= 2
	return {
		"stage_title": "Hidup di Desa Lumina",
		"immediate": (
			"Malam ini terasa berbeda. Tidur di gubukmu [E] kalau sudah siap melanjutkan cerita."
			if hunted else
			"Hari bebas! Bertani, menebang pohon, atau tidur sampai pagi. Kalau siap melanjutkan cerita, bicara dengan Penjaga Desa."
		),
		"midterm": "Kamu sudah jadi bagian dari Desa Lumina.",
		"target_npc_key": "",
	}

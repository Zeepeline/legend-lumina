class_name StoryDatabase
extends RefCounted
## Basis data murni untuk alur cerita, 3 lapis tujuan (Immediate/Mid-term/Long-term),
## catatan lore kanonik, dan reaksi NPC Legenda Lumina (Prolog hingga Bab 5).

const MAX_STAGE: int = 18

const STAGES: Array[Dictionary] = [
	{
		"stage": 0,
		"chapter_id": &"sandbox",
		"chapter_title": "Eksplorasi Bebas",
		"stage_title": "Menjelajahi Benua Lumina",
		"immediate": "Jelajahi Benua Lumina secara bebas, atau mulai kisah utama (Prolog) dari Pak Teguh di Sungai Senja / Menu.",
		"midterm": "Warga berbagai wilayah melaporkan monster makin gelisah dan jalur dagang terganggu.",
		"longterm": "Rahasia kristal-kristal Lumina yang tersebar di seluruh benua menunggu untuk disingkap.",
		"target_region": &"",
		"target_npc_key": "",
		"pacing_kind": &"sandbox",
		"has_boss": false,
	},
	{
		"stage": 1,
		"chapter_id": &"prolog",
		"chapter_title": "Prolog — Terdampar di Tepi Sungai",
		"stage_title": "Cuci Muka di Tepi Sungai",
		"immediate": "Dekati tepi Sungai Senja di mana saja buat cuci muka dan nenangin kepala.",
		"midterm": "Kamu bangun sendirian di tepi Sungai Senja dengan luka samar di tangan dan ingatan yang masih kosong.",
		"longterm": "Dari mana kamu hanyut sejauh ini, dan siapa dirimu sebelum terbawa arus?",
		"target_region": &"river",
		"target_npc_key": "",
		"pacing_kind": &"survival",
		"has_boss": false,
	},
	{
		"stage": 2,
		"chapter_id": &"prolog",
		"chapter_title": "Prolog — Terdampar di Tepi Sungai",
		"stage_title": "Bertahan Hidup & Menuju Desa",
		"immediate": "Cari bekal di tepi sungai, hadapi bahaya rimba, lalu ikut jalur ke barat lewat Hutan Lumina menuju Desa Lumina.",
		"midterm": "Keluar dari tepi sungai dalam kondisi lemah dan cari tempat berteduh yang aman.",
		"longterm": "Namamu ({player}) mulai kebayang lagi, tapi apa yang terjadi sebelum hanyut masih gelap.",
		"target_region": &"river",
		"target_npc_key": "",
		"pacing_kind": &"survival",
		"has_boss": false,
	},
	{
		"stage": 3,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A — Tiga Hari di Desa Lumina",
		"stage_title": "Hari 1: Minta Izin Berteduh",
		"immediate": "Temui Tetua Bram di alun-alun utara Desa Lumina buat minta izin berteduh.",
		"midterm": "Warga desa masih agak waspada melihat pengelana asing berbaju sobek muncul dari arah hutan.",
		"longterm": "Bertahan hidup dengan tenang sambil pelan-pelan nyari jawaban soal masa lalumu.",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 4,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A — Tiga Hari di Desa Lumina",
		"stage_title": "Hari 1: Bantu Tebang Pohon",
		"immediate": "Turun lewat gerbang selatan ke tepi utara Hutan Lumina dan bantu Penduduk Desa menebang 3 kayu untuk gerobak.",
		"midterm": "Kayu hasil tebangan dipakai untuk stok tungku Kedai Daun Emas serta menambal atap gubuk kosongmu.",
		"longterm": "Bertahan hidup dengan tenang sambil pelan-pelan mencari jawaban soal masa lalumu.",
		"target_region": &"forest",
		"target_npc_key": "npc_lumberjack_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 5,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A — Tiga Hari di Desa Lumina",
		"stage_title": "Hari 1–2: Adaptasi & Ronda Desa",
		"immediate": "Temui Mila di alun-alun desa, lalu istirahat tenang untuk malam pertamamu.",
		"midterm": "Warga desa masih menjaga jarak, tapi anak kecil di alun-alun tampak penasaran.",
		"longterm": "Pelan-pelan menata hidup baru di Desa Lumina sambil memulihkan ingatan.",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 6,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A — Tiga Hari di Desa Lumina",
		"stage_title": "Hari 3: Mulai Diterima Warga",
		"immediate": "Temui Tetua Bram di alun-alun desa pada pagi hari ketiga, lalu temui Mila sebelum istirahat malam.",
		"midterm": "Setelah tiga hari bekerja dan ikut ronda, warga desa mulai luluh dan menerima kehadiranmu.",
		"longterm": "Tapi jejak asing di pinggir selatan rimba mengisyaratkan ketenangan ini tak akan bertahan lama.",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 7,
		"chapter_id": &"ch1b",
		"chapter_title": "Bab 1B — Serbuan Malam Badai",
		"stage_title": "Lawan Serbuan Bandit Penjarah",
		"immediate": "Kalahkan 2 Bandit Penjarah yang nyerbu Desa Lumina di tengah hujan badai!",
		"midterm": "Lindungi warga desa yang masih bertahan dari serbuan para bandit penjarah.",
		"longterm": "Ancaman yang mengintai dari balik hutan akhirnya tiba — kali ini kamu nggak bakal mundur.",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"combat",
		"has_boss": false,
	},
	{
		"stage": 8,
		"chapter_id": &"ch1c",
		"chapter_title": "Bab 1C — Sumpah di Bawah Pohon",
		"stage_title": "Pemakaman Mila",
		"immediate": "Datangi pohon rindang di timur laut Desa Lumina buat makamin Mila dengan layak.",
		"midterm": "Beberapa warga desa disandera para bandit penjarah dan dibawa masuk ke Hutan Lumina.",
		"longterm": "Berbekal pedang rampasan dan pita merah Mila, kamu siap ngejar para pelakunya.",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"emotional",
		"has_boss": false,
	},
	{
		"stage": 9,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D — Jejak ke Hutan Dalam",
		"stage_title": "Lacak Jejak di Hutan Lumina",
		"immediate": "Meski Tetua Bram sempat ragu melepasmu sendirian, masuk ke Hutan Lumina di selatan, periksa 2 jejak gerobak bandit, dan temui Pemburu Raka.",
		"midterm": "Lacak arah gerobak sandera warga sebelum mereka dibawa makin jauh.",
		"longterm": "Siapa sebenarnya yang nyuruh komplotan bandit penjarah di hutan selatan?",
		"target_region": &"forest",
		"target_npc_key": "npc_hunter_name",
		"pacing_kind": &"tracking",
		"has_boss": false,
	},
	{
		"stage": 10,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D — Jejak ke Hutan Dalam",
		"stage_title": "Serbu Markas Kapten Bandit",
		"immediate": "Masuk ke Hutan Dalam di barat Hutan Lumina, kalahkan Kapten Bandit, lalu cek surat kontrak di dekat tenda utama.",
		"midterm": "Bebasin warga desa yang ditawan dan cari tahu siapa dalang di balik serbuan.",
		"longterm": "Rimba kuno di utara Hutan Dalam nyimpan sisa Kerajaan Aurel dan rahasia kristal.",
		"target_region": &"deepwood",
		"target_npc_key": "npc_sambo_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 11,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D — Jejak ke Hutan Dalam",
		"stage_title": "Bawa Kontrak ke Tetua Bram",
		"immediate": "Balik ke Desa Lumina dan tunjukin Surat Kontrak Upeti ke Tetua Bram.",
		"midterm": "Kontrak itu nyebut pesanan serpihan kristal — dan tanda di tanganmu sempat berkedip pas nyentuhnya.",
		"longterm": "Kenapa serpihan kristal sampai dijarah begitu, dan apa arti cahaya di tanganmu?",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"investigation",
		"has_boss": false,
	},
	{
		"stage": 12,
		"chapter_id": &"ch2",
		"chapter_title": "Bab 2 — Gema Tambang & Kabut Rawa",
		"stage_title": "Urat Kristal Gua Batu",
		"immediate": "Pergi ke timur melalui Padang Angin menuju Gua Batu, tundukkan Golem Purba, dan periksa prasasti tambang tua.",
		"midterm": "Selidiki penyebab makhluk penjaga dan urat kristal di wilayah timur menjadi gelisah.",
		"longterm": "Mengapa kristal-kristal di seluruh benua meredup bersamaan saat serpihannya dijarah?",
		"target_region": &"cave",
		"target_npc_key": "",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 13,
		"chapter_id": &"ch2",
		"chapter_title": "Bab 2 — Gema Tambang & Kabut Rawa",
		"stage_title": "Kabut Rawa Senja & Morgath",
		"immediate": "Menuju Rawa Senja di tenggara, temui Pertapa Sura, dan hentikan Penyihir Morgath.",
		"midterm": "Kabut beracun Morgath mencemari aliran Sungai Senja dan menyebarkan bisikan ganjil.",
		"longterm": "Siapa 'suara' dari bawah akar, dan bagaimana hubungannya dengan paku segel kristal?",
		"target_region": &"swamp",
		"target_npc_key": "npc_hermit_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 14,
		"chapter_id": &"ch3",
		"chapter_title": "Bab 3 — Bisikan di Puncak Beku",
		"stage_title": "Naga Es Kryos & Relief Kuno",
		"immediate": "Daki Puncak Beku di utara Padang Angin, temui Penjaga Nila, tenangkan Naga Es Kryos, lalu periksa relief kuno di puncak.",
		"midterm": "Naga Es yang tidur sejak Perang Akar mendadak terbangun oleh bisikan yang sama.",
		"longterm": "Pertapa Sura menyebut nama 'Selene' — siapa dia dan apa kaitannya dengan tanda di tanganmu?",
		"target_region": &"snow",
		"target_npc_key": "npc_nila_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 15,
		"chapter_id": &"ch4",
		"chapter_title": "Bab 4 — Rahasia di Bawah Akar",
		"stage_title": "Investigasi Danau Cermin & Kuil",
		"immediate": "Selidiki asal tanda di tanganmu tanpa pertarungan: temui Pendeta Elian di Kuil Penjaga Cahaya dan Nenek Ratih di tepi Danau Cermin.",
		"midterm": "Relief di Puncak Beku menampilkan sosok wanita Penjaga Cahaya bertanda sama dengan tanganmu.",
		"longterm": "Apa yang sebenarnya terjadi 16 tahun silam, dan apa yang disembunyikan Tetua Bram?",
		"target_region": &"lake",
		"target_npc_key": "npc_priest_name",
		"pacing_kind": &"investigation",
		"has_boss": false,
	},
	{
		"stage": 16,
		"chapter_id": &"ch4",
		"chapter_title": "Bab 4 — Rahasia di Bawah Akar",
		"stage_title": "Pengakuan Tetua Bram",
		"immediate": "Kembali ke Desa Lumina dan hadapi Tetua Bram membawa kesaksian dari Kuil Penjaga Cahaya dan Danau Cermin.",
		"midterm": "Tentukan caramu meminta penjelasan Tetua Bram mengenai Selene dan peristiwa 16 tahun lalu.",
		"longterm": "Mengapa segel di bawah Desa Lumina melemah dan apa peran tanda cahaya di tanganmu?",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"choice",
		"has_boss": false,
	},
	{
		"stage": 17,
		"chapter_id": &"ch5",
		"chapter_title": "Bab 5 — Kota Seribu Lentera",
		"stage_title": "Menuju Arsip Akademi Cahaya",
		"immediate": "Susuri Jalan Raya Lama ke utara menuju Kota Lumina, lewati Gerbang & Pasar ke Distrik Akademi, lalu temui Arsiparis di dalam Arsip Akademi.",
		"midterm": "Cari catatan resmi Ordo Penjaga Cahaya, pengusiran Morgath, dan jejak terakhir Selene.",
		"longterm": "Menghubungkan rantai perdagangan serpihan kristal dengan melemahnya paku segel benua.",
		"target_region": &"kakademi",
		"target_npc_key": "npc_archivist",
		"pacing_kind": &"journey",
		"has_boss": false,
	},
	{
		"stage": 18,
		"chapter_id": &"ch5_done",
		"chapter_title": "Bab 5 Selesai — Jejak Menuju Timur",
		"stage_title": "Menanti Kelanjutan Bab 6",
		"immediate": "Kisah utama hingga Bab 5 telah tuntas! Jelajahi seluruh Benua Lumina, tuntaskan misi sampingan, kuasai 5 jurus, dan tempa perlengkapan terbaik.",
		"midterm": "Catatan Arsip menunjukkan perdagangan serpihan kristal dari jalur tambang timur mempercepat meredupnya segel.",
		"longterm": "Jejak terakhir Selene dan ancaman 'Yang Tertidur di Bawah Akar' menanti di babak perjalanan berikutnya.",
		"target_region": &"",
		"target_npc_key": "",
		"pacing_kind": &"epilogue_arc",
		"has_boss": false,
	},
]

const LORE_ENTRIES: Array[Dictionary] = [
	{
		"id": &"lore_bekas_belenggu",
		"title": "I. Hanyut di Sungai Senja",
		"min_stage": 2,
		"req_flag": "",
		"body": "{player} terbangun sendirian di bebatuan tepi Sungai Senja dengan luka bakar samar di pergelangan tangan dan ingatan yang kosong. Di Mata Air Refleksi, ingatan akan namanya kembali, menandai awal perjalanan barunya.",
	},
	{
		"id": &"lore_sumpah_mila",
		"title": "II. Sumpah Pita Merah",
		"min_stage": 9,
		"req_flag": "mila_buried",
		"body": "Setelah serbuan malam badai Bandit Penjarah merenggut nyawa Mila, {player} memakamkannya di bawah pohon rindang Desa Lumina dan mengikat pita merah Mila di pergelangan tangan—menutupi bekas luka lama dengan janji pelindung.",
	},
	{
		"id": &"lore_kontrak_upeti",
		"title": "III. Surat Kontrak Upeti",
		"min_stage": 11,
		"req_flag": "ch1d_contract_found",
		"body": "Di tenda Kapten Bandit di Hutan Dalam ditemukan kontrak bersegel: komplotan itu bukan sekadar perampok jalanan, melainkan dibayar jaringan luar untuk menjarah serpihan kristal dari tambang-tambang tua. Saat menyentuh serpihan rampasan itu, tanda samar di tangan {player} sempat berkedip.",
	},
	{
		"id": &"lore_paku_segel",
		"title": "IV. Tambang Tua & Paku Segel",
		"min_stage": 13,
		"req_flag": "ch2_cave_stele_read",
		"body": "Prasasti di Gua Batu mengungkap bahwa gua itu adalah tambang tua yang disegel Ordo Penjaga Cahaya. Golem Purba bukan monster, melainkan penjaga yang mengamuk karena urat kristal—paku segel penahan bahaya bawah tanah—terus dicongkel.",
	},
	{
		"id": &"lore_morgath_bisikan",
		"title": "V. Morgath & Nama Selene",
		"min_stage": 14,
		"req_flag": "boss_witch",
		"body": "Morgath dulunya murid Akademi Cahaya sebelum diusir karena sihir terlarang. Saat kalah di Rawa Senja, ia mengigau tentang 'Dia di bawah akar' yang menjanjikan cahaya abadi. Pertapa Sura yang menyaksikan percikan cahaya dari tangan {player} menyebut satu nama: Selene.",
	},
	{
		"id": &"lore_kryos_relief",
		"title": "VI. Naga Es & Relief Obor",
		"min_stage": 15,
		"req_flag": "ch3_snow_relief_read",
		"body": "Naga Es Kryos tidur di Puncak Beku sejak Perang Akar dan terbangun karena bisikan dari bawah tanah, bukan niat jahat. Relief kuno di puncak memahat sosok wanita Penjaga Cahaya dengan tanda di tangan yang persis seperti milik {player}.",
	},
	{
		"id": &"lore_kuil_penjaga",
		"title": "VII. Resonansi Kuil Penjaga Cahaya",
		"min_stage": 15,
		"req_flag": "ch4_clue_temple",
		"body": "Di pulau Danau Cermin, altar Kuil Penjaga Cahaya menyala terang menyambut tangan {player}. Pendeta Elian mengenali lambang Ordo Penjaga Cahaya yang hanya dimiliki pewaris segel.",
	},
	{
		"id": &"lore_malam_16_tahun",
		"title": "VIII. Malam Enam Belas Tahun Silam",
		"min_stage": 15,
		"req_flag": "ch4_clue_ratih",
		"body": "Nenek Ratih mengenang malam enam belas tahun lalu ketika langit di atas Desa Lumina berpendar biru-emas dan bumi bergetar pelan. Setelah malam itu, Penjaga Cahaya terakhir yang menjaga desa tak pernah terlihat lagi.",
	},
	{
		"id": &"lore_pengakuan_bram",
		"title": "IX. Pengakuan Tetua Bram",
		"min_stage": 17,
		"req_flag": "ch4_bram_confessed",
		"body": "Tetua Bram akhirnya membuka rahasia: 16 tahun silam, Selene menyegel ulang 'Yang Tertidur di Bawah Akar' lalu menghilang. Anak bertanda cahaya sempat hilang dari jalur selatan dalam kekacauan—sehingga Bram tak mengenali {player} sampai tanda itu terlihat di balik luka bakar dan pita merah.",
		"body_confront": "Setelah didesak langsung oleh {player}, Tetua Bram menunduk penuh sesal lalu mengakui: 16 tahun silam, Selene menyegel ulang 'Yang Tertidur di Bawah Akar' lalu menghilang. Anak bertanda cahaya itu terpisah di jalur selatan, sehingga Bram tak langsung mengenalinya di balik luka lama dan pita merah. Ia mengarahkan {player} ke Arsip Akademi Cahaya di Kota Lumina.",
		"body_gentle": "Mendengar pertanyaan tenang {player}, Tetua Bram menghela napas lega dan berterus terang: 16 tahun silam, Selene menyegel ulang 'Yang Tertidur di Bawah Akar' demi menyelamatkan benua. Anak bertanda cahaya itu hilang di jalur selatan, dan Bram baru menyadarinya setelah pita merah Mila menyingkap tanda di tangan {player}. Ia menitipkan petunjuk menuju Arsip Akademi Cahaya di Kota Lumina.",
	},
	{
		"id": &"lore_perang_akar_aurel",
		"title": "X. Perang Akar & Runtuhnya Aurel",
		"min_stage": 18,
		"req_flag": "ch5_archive_read",
		"body": "Catatan Arsip Akademi mengisahkan Perang Akar sekitar seribu tahun silam, saat Kerajaan Aurel runtuh ditelan akar purba. Ordo Penjaga Cahaya menanam kristal-kristal Lumina di penjuru benua sebagai paku segel, lalu para penyintas mendirikan Kota Lumina di tepi Danau Cermin.",
	},
	{
		"id": &"lore_rantai_kristal",
		"title": "XI. Rantai Serpihan Kristal",
		"min_stage": 18,
		"req_flag": "ch5_archive_read",
		"body": "Arsiparis mengungkap keterkaitan ekonomi dan krisis segel: penambangan serpihan kristal di wilayah tambang timur yang diperdagangkan jaringan Serikat Dagang hingga ke luar benua mempercepat meredupnya kristal-kristal paku segel. Catatan terakhir menyebut Selene pernah menelusuri jalur itu sebelum menghilang.",
	},
]


static func get_stage(stage: int) -> Dictionary:
	var clamped: int = clampi(stage, 0, MAX_STAGE)
	for entry: Dictionary in STAGES:
		if int(entry.get("stage", -1)) == clamped:
			return entry
	return STAGES[0]


## Versi kontekstual get_stage() yang membaca flags sub-hari Bab 1A (Hari 1 / 2 / 3)
## agar HUD, Jurnal 3 Lapis, dan Peta Benua selalu menampilkan langkah aktual pemain.
static func get_stage_for(stage: int, flags: Dictionary) -> Dictionary:
	var base: Dictionary = get_stage(stage)
	if stage == 3:
		var out3: Dictionary = base.duplicate()
		if not bool(flags.get("ch1a_ate_food", false)):
			out3["stage_title"] = "Cari Rumah Makan di Desa Lumina"
			out3["immediate"] = "Perut keroncongan! Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun dan pesan makan ke Bu Rina."
			out3["midterm"] = "Setelah selamat dari arus sungai, isi tenaga dulu di kedai desa sebelum bicara dengan warga."
			out3["target_npc_key"] = "npc_inn_name"
		return out3
	if stage == 4:
		var out4: Dictionary = base.duplicate()
		var cart_done: bool = bool(flags.get("ch1a_wood_cart_done", false))
		var delivered: int = int(flags.get("ch1a_wood_delivered", 0))
		var total_w: int = int(flags.get("ch1a_wood_count", 0))
		if cart_done or total_w >= 3:
			out4["stage_title"] = "Hari 1: Gerobak Kayu Penuh!"
			out4["immediate"] = "Kayu lengkap (3/3)! Kembali ke Desa Lumina dan temui Tetua Bram di alun-alun utara."
			out4["target_region"] = &"village"
			out4["target_npc_key"] = "npc_elder_name"
		elif bool(flags.get("ch1a_logger_met", false)):
			out4["stage_title"] = "Hari 1: Tebang & Setor Kayu (%d/3)" % delivered
			out4["immediate"] = "Tebang pohon di tepi utara Hutan Lumina pakai Kapak Tebang, lalu susun kayu ke gerobak (%d/3) [E]." % delivered
			out4["target_region"] = &"forest"
			out4["target_npc_key"] = "npc_lumberjack_name"
		return out4
	if stage != 5 and stage != 6:
		return base
	var out: Dictionary = base.duplicate()
	var day: int = int(flags.get("ch1a_day", 0))
	var mila_n: int = int(flags.get("ch1a_mila_meetings", 0))
	if stage == 5:
		if day <= 1:
			if mila_n < 1:
				out["stage_title"] = "Hari 1: Sapaan di Alun-Alun"
				out["immediate"] = "Temui Mila yang kelihatan ngintip malu-malu di alun-alun desa."
				out["midterm"] = "Tetua Bram baru mengizinkanmu tidur semalam — warga desa masih jaga jarak."
			else:
				out["stage_title"] = "Hari 1: Istirahat Malam Pertama"
				out["immediate"] = "Hampiri lentera di depan gubukmu [E] buat tidur malam pertama di Desa Lumina."
				out["midterm"] = "Sapaan singkat Mila bikin dingin di hati sedikit berkurang; malam ini kamu akhirnya bisa tidur nyenyak."
		else:
			var fstate: int = int(flags.get("ch1a_farm_state", 0))
			if fstate == 0:
				out["stage_title"] = "Hari 2: Bantu Pak Darto Bertani"
				out["immediate"] = "Pagi hari kedua! Temui Pak Darto di ladang desa buat bantu menggarap kebun."
				out["midterm"] = "Sayur dari ladang Pak Darto bakal dipakai untuk jamuan makan malam warga desa."
				out["target_npc_key"] = "npc_farmer_name"
			elif fstate == 1:
				var farm_done: Array = flags.get("ch1a_farm_done", []) as Array
				out["stage_title"] = "Hari 2: Garap Ladang (%d/3)" % farm_done.size()
				out["immediate"] = "Garap & siram 3 petak ladang Pak Darto (%d/3) di sisi barat ladang [E]." % farm_done.size()
				out["midterm"] = "Pak Darto yang kemarin ketus pelan-pelan mulai luluh melihat kerjamu."
				out["longterm"] = "Kenapa ternak Pak Darto gelisah tiap malam?"
			else:
				if mila_n < 2:
					out["stage_title"] = "Hari 2: Sore Bersama Mila"
					out["immediate"] = "Bertani selesai! Temui Mila di alun-alun desa — kayaknya dia lagi nungguin kamu."
					out["midterm"] = "Pagar ladang yang patah bersih terasa janggal, bukan bekas babi hutan."
					out["longterm"] = "Ada sesuatu yang diam-diam mengintai dari balik pepohonan selatan."
				else:
					out["stage_title"] = "Hari 2: Istirahat Malam Kedua"
					out["immediate"] = "Kamu bebas keliling desa dulu, lalu hampiri lentera depan gubukmu [E] buat tidur malam kedua."
					out["midterm"] = "Mila cerita soal pita merah peninggalan ibunya — pelan-pelan desa ini mulai terasa hangat."
					out["longterm"] = "Besok pagi Penjaga Desa & Raka mengajakmu berburu di pinggir selatan."
	elif stage == 6:
		if day >= 3:
			var hstate: int = int(flags.get("ch1a_hunt_state", 0))
			var bram_done: bool = bool(flags.get("ch1a_day3_bram_done", false))
			if hstate == 0:
				out["stage_title"] = "Hari 3: Berburu di Pinggir Hutan"
				out["immediate"] = "Pagi hari ketiga! Temui Penjaga Desa & Pemburu Raka di gerbang selatan buat berburu lauk."
				out["midterm"] = "Sayur dari ladang Pak Darto sudah siap — tinggal lengkapi bahan lauk dari pinggir selatan."
				out["target_npc_key"] = "npc_guard_name"
			elif hstate == 1:
				var h_left: int = int(flags.get("ch1a_hunt_left", 0))
				if h_left > 0:
					out["stage_title"] = "Hari 3: Buru Jamur Air (%d tersisa)" % h_left
					out["immediate"] = "Kalahkan gerombolan Jamur Air di pinggir selatan gerbang desa (%d tersisa)." % h_left
					out["midterm"] = "Gerombolan Jamur Air menyerang bergantian — guling menghindar saat mereka merunduk!"
				else:
					out["stage_title"] = "Hari 3: Periksa Jejak Asing"
					out["immediate"] = "Periksa jejak sepatu bot berat & obor hitam di pinggir selatan gerbang [E]."
					out["midterm"] = "Tebasan pohon Hari 1 dan pagar patah Hari 2 ternyata saling berhubungan."
					out["longterm"] = "Komplotan luar sudah berada di pinggir Desa Lumina!"
			elif not bram_done:
				out["stage_title"] = "Hari 3: Temui Tetua Bram"
				out["immediate"] = "Berburu selesai! Temui Tetua Bram di alun-alun utara Desa Lumina."
				out["midterm"] = "Warga yang kemarin curiga sekarang mulai nyapa duluan pas kamu lewat."
				out["target_npc_key"] = "npc_elder_name"
			elif mila_n < 3:
				out["stage_title"] = "Hari 3: Sore Hangat Bersama Mila"
				out["immediate"] = "Tetua Bram akhirnya menerimamu tinggal di desa! Temui Mila di alun-alun buat berbagi kabar baik."
				out["midterm"] = "Pelan-pelan kamu mulai diterima sebagai bagian keseharian tetangga Desa Lumina."
				out["target_npc_key"] = ""
			else:
				out["stage_title"] = "Hari 3: Istirahat Malam Ketiga"
				out["immediate"] = "Langit sore mulai mendung berat. Hampiri lentera di depan gubukmu [E] saat siap beristirahat malam."
				out["midterm"] = "Mila berjanji bakal ikut ke tepi sungai besok pagi — tapi angin malam ini terasa dingin tak biasa."
				out["target_npc_key"] = ""
		else:
			out["stage_title"] = "Istirahat di Gubuk Desa"
			out["immediate"] = "Hampiri lentera di depan gubukmu di Desa Lumina buat istirahat malam."
			out["target_npc_key"] = ""
	return out


static func format_text(raw: String, player_name: String) -> String:
	var clean_name: String = player_name.strip_edges()
	if clean_name.is_empty():
		clean_name = "Arka"
	return raw.replace("{player}", clean_name)


static func is_story_active(stage: int) -> bool:
	return stage >= 1 and stage < MAX_STAGE


static func target_region_for(stage: int, flags: Dictionary) -> StringName:
	if stage == 2 and int(flags.get("prolog_step", 0)) >= 3:
		return &"village"
	if stage == 15:
		var has_temple: bool = bool(flags.get("ch4_clue_temple", false))
		var has_ratih: bool = bool(flags.get("ch4_clue_ratih", false))
		if not has_temple or not has_ratih:
			return &"lake"
	var st: Dictionary = get_stage(stage)
	return st.get("target_region", &"") as StringName


static func is_stage_npc_objective(npc_name_key: String, stage: int, flags: Dictionary) -> bool:
	if npc_name_key.is_empty():
		return false
	if stage == 0:
		return npc_name_key == "npc_teguh_name"
	match stage:
		3:
			if not bool(flags.get("ch1a_ate_food", false)):
				return npc_name_key == "npc_inn_name"
			return npc_name_key == "npc_elder_name"
		4, 11, 16:
			return npc_name_key == "npc_elder_name"
		5:
			return npc_name_key == "npc_farmer_name" and int(flags.get("ch1a_day", 0)) == 2 and int(flags.get("ch1a_farm_state", 0)) == 0
		6:
			if int(flags.get("ch1a_day", 0)) >= 3 and int(flags.get("ch1a_hunt_state", 0)) == 0:
				return npc_name_key == "npc_guard_name"
			return npc_name_key == "npc_elder_name" and int(flags.get("ch1a_day", 0)) >= 3 and int(flags.get("ch1a_hunt_state", 0)) >= 2 and not bool(flags.get("ch1a_day3_bram_done", false))
		9:
			return npc_name_key == "npc_hunter_name" and not bool(flags.get("ch1d_raka_met", false))
		10:
			return npc_name_key == "npc_sambo_name" and not bool(flags.get("ch1d_sambo_met", false))
		13:
			return npc_name_key == "npc_hermit_name" and not bool(flags.get("ch2_sura_met", false))
		14:
			return npc_name_key == "npc_nila_name" and not bool(flags.get("ch3_nila_met", false))
		15:
			if npc_name_key == "npc_priest_name" and not bool(flags.get("ch4_clue_temple", false)):
				return true
			if npc_name_key == "npc_ratih_name" and not bool(flags.get("ch4_clue_ratih", false)):
				return true
			return false
		17:
			if npc_name_key == "npc_archivist":
				return true
			if npc_name_key == "npc_bratasena" and not bool(flags.get("ch5_gate_met", false)):
				return true
			return false
		_:
			return false


static func unlocked_lore(stage: int, flags: Dictionary, player_name: String = "Arka") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var bram_choice: String = str(flags.get("ch4_bram_choice", ""))
	for entry: Dictionary in LORE_ENTRIES:
		var min_st: int = int(entry.get("min_stage", 0))
		var req_flag: String = str(entry.get("req_flag", ""))
		var unlocked: bool = stage >= min_st
		if not req_flag.is_empty():
			unlocked = unlocked and bool(flags.get(req_flag, false))
		if not unlocked:
			continue
		var body_raw: String = str(entry.get("body", ""))
		if (entry["id"] as StringName) == &"lore_pengakuan_bram":
			if bram_choice == "confront":
				body_raw = str(entry.get("body_confront", body_raw))
			elif bram_choice == "gentle":
				body_raw = str(entry.get("body_gentle", body_raw))
		out.append({
			"id": entry["id"],
			"title": str(entry.get("title", "")),
			"body": format_text(body_raw, player_name),
		})
	return out


## Catatan lore eksplorasi opsional dari prasasti kuno & situs sejarah Benua Lumina (di luar 11 lore utama).
const DISCOVERY_LORE_ENTRIES: Array[Dictionary] = [
	{
		"id": &"disc_aurel_ruins",
		"req_flag": "runestone_aurel_read",
		"title": "Reruntuhan Aurel — Akar Purba",
		"body": "Di sisi utara Hutan Dalam tersisa pualam bekas Kerajaan Aurel yang terlilit akar membatu. Ukiran prasastinya menegaskan tujuh paku cahaya dipancangkan untuk menahan tidur panjang dari bawah akar, dan lambang obor Ordo Penjaga Cahaya pernah digores ulang di atas lumutnya.",
	},
	{
		"id": &"disc_temple_altar",
		"req_flag": "temple_altar_inspected",
		"title": "Altar Kristal Kuil Danau",
		"body": "Altar utama di Kuil Penjaga Cahaya menyimpan bongkahan Kristal Lumina murni yang melayang di atas alas batu tua. Alirannya menjaga ketenangan air Danau Cermin dan hanya beresonansi penuh pada pewaris tanda Ordo.",
	},
	{
		"id": &"disc_rune_lake",
		"req_flag": "runestone_lake_read",
		"title": "Prasasti Tepian Danau Cermin",
		"body": "Prasasti di tepi Danau Cermin mencatat perpindahan para penyintas Perang Akar yang menepi di air suci sebelum membangun fondasi Kota Lumina.",
	},
	{
		"id": &"disc_rune_meadow",
		"req_flag": "runestone_meadow_read",
		"title": "Prasasti Padang Angin",
		"body": "Ukiran di Padang Angin menandai jalur kafilah tua antara desa pertanian selatan, tambang Gua Batu, dan lereng selatan Pegunungan Beku.",
	},
	{
		"id": &"disc_rune_road",
		"req_flag": "runestone_road_read",
		"title": "Prasasti Jalan Raya Lama",
		"body": "Batu tonggak kuno di Jalan Raya Lama memuat piagam persaudaraan desa-desa selatan dengan Gerbang Seribu Lentera Kota Lumina.",
	},
	{
		"id": &"disc_rune_snow",
		"req_flag": "runestone_snow_read",
		"title": "Prasasti Gerbang Puncak Beku",
		"body": "Pahatan tahan es di kaki Puncak Beku memperingatkan pendaki untuk menghormati tidur sang naga es penjaga puncak utara.",
	},
	{
		"id": &"disc_batas_ladang",
		"req_flag": "meadow_darma_heard",
		"title": "Sengketa Batas Ladang Desa Kincir",
		"body": "Perselisihan lahan antara Pak Joko dan petani pendatang Darma di Padang Angin ternyata dipicu utusan Serikat Dagang Simpang Rantau yang mencoba menguasai lumbung gandum benua lewat kredit lahan.",
	},
	{
		"id": &"disc_dapur_bawah",
		"req_flag": "supply_delivered_lestari",
		"title": "Jalur Pangan Desa Kincir — Kota Bawah",
		"body": "Ketika gangguan di Padang Angin dan Jalan Raya Lama menahan kafilah gandum, warga pekerja Distrik Bawah Kota Lumina langsung merasakan dampaknya. Dapur Umum Guru Lestari bertahan berkat kiriman langsung dari Desa Kincir.",
	},
	{
		"id": &"disc_sungai_jernih",
		"req_flag": "river_water_checked",
		"title": "Pemulihan Aliran Sungai Senja",
		"body": "Setelah sihir racun Morgath di Rawa Senja dipatahkan, arus Sungai Senja kembali jernih hingga ke hilir Desa Muara dan ikan-ikan kembali berenang menyusuri sungai.",
	},
	{
		"id": &"disc_rantai_kristal",
		"req_flag": "clue_smuggle_dewan",
		"title": "Berkas Penyelundupan Kristal — Menuju Bab 6",
		"body": "Peti gelap di Pasar Lumina, buku manifest Gerbang Seribu Lentera, dan catatan Balai Dewan membuktikan satu rantai ekonomi terselubung: serpihan kristal ditambang dari Lembah Besi, dikumpulkan Serikat Dagang di Simpang Rantau, lalu dikirim ke pelabuhan Teluk Karang menuju benua lain—sementara segel kristal di Benua Lumina kian melemah.",
	},
	{
		"id": &"disc_snow_braziers",
		"req_flag": "snow_braziers_blessed",
		"title": "Obor Kuno Celah Tulang Naga & Relief Cahaya",
		"body": "Saat tungku-tungku obor kuno di Puncak Beku menyala kembali, pahatan pada batangnya tampak jelas: sesosok wanita Penjaga Cahaya menengadahkan tangan dengan tanda cahaya yang sama persis seperti tanda di telapak tangan {player}.",
	},
	{
		"id": &"disc_tapal_sled",
		"req_flag": "clue_tapal_sled",
		"title": "Kafilah Tapal Salju & Jalur Lembah Besi",
		"body": "Kereta luncur kayu cemara yang tertahan di lereng barat Puncak Beku memuat wol kambing salju dari permukiman Tapal Salju untuk ditukar dengan perkakas besi Lembah Besi—jalur niaga pegunungan yang terputus sejak badai Kryos mengamuk.",
	},
	{
		"id": &"disc_meadow_wind_chimes",
		"req_flag": "meadow_chimes_harmonized",
		"title": "Harmoni Lonceng Angin Desa Kincir",
		"body": "Sepasang tiang lonceng perunggu di Padang Angin didirikan para petani generasi pertama Desa Kincir untuk membaca arah angin gilingan gandum sekaligus menenangkan binatang sabana.",
	},
	{
		"id": &"disc_iron_valley_gate",
		"req_flag": "clue_iron_valley_gate",
		"title": "Gerbang Rel Tua Menuju Lembah Besi",
		"body": "Di ruang terdalam Gua Batu terdapat gerbang terowongan rel bijih yang mengarah ke timur menuju Lembah Besi. Palang segel Ordo Penjaga Cahaya tampak pernah dicongkel paksa, menyisakan hembusan dingin dari jaringan tambang kristal yang dieksploitasi Serikat Dagang Simpang Rantau.",
	},
	{
		"id": &"disc_lake_mirror_lanterns",
		"req_flag": "lake_lanterns_blessed",
		"title": "Lentera Cermin Suci & Jalur Ziarah Danau",
		"body": "Sepasang Lentera Cermin pualam di tepian Danau Cermin memantulkan cahaya safir keemasan menuju pulau Kuil Penjaga Cahaya, menandai pendaratan para leluhur seusai Perang Akar.",
	},
	{
		"id": &"disc_swamp_wards",
		"req_flag": "swamp_wards_purified",
		"title": "Totem Segel Pemurnian Rawa Senja",
		"body": "Obelisk batu berukir zamrud di Rawa Senja adalah penyaring uap rawa kuno peninggalan Ordo Penjaga Cahaya agar racun tenggara tidak mengalir mencemari Sungai Senja.",
	},
	{
		"id": &"disc_swamp_sunken_aurel",
		"req_flag": "clue_swamp_sunken_aurel",
		"title": "Reruntuhan Kota Tenggelam di Rawa Senja",
		"body": "Pilar pualam yang karam di tengah lumpur Rawa Senja membuktikan kawasan itu dulunya adalah pos niaga makmur Kerajaan Aurel sebelum tanahnya ambles saat Perang Akar.",
	},
	{
		"id": &"disc_road_imperial_edict",
		"req_flag": "clue_road_imperial_edict",
		"title": "Piagam Jalan Raya Kerajaan Aurel",
		"body": "Prasasti piagam di Jalan Raya Lama mencatat jaringan jalan batu kekaisaran yang menghubungkan Kota Lumina dengan desa-desa selatan serta cabang timur menuju Simpang Rantau dan pelabuhan Teluk Karang.",
	},
]


static func unlocked_discovery_lore(flags: Dictionary, player_name: String = "Arka") -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for entry: Dictionary in DISCOVERY_LORE_ENTRIES:
		var req_flag: String = str(entry.get("req_flag", ""))
		if req_flag.is_empty() or not bool(flags.get(req_flag, false)):
			continue
		out.append({
			"id": entry["id"],
			"title": str(entry.get("title", "")),
			"body": format_text(str(entry.get("body", "")), player_name),
		})
	return out


## Reaksi dialog NPC non-cutscene yang berubah mengikuti progres cerita dan dampak aksi pemain.
static func get_npc_story_override(npc_name_key: String, stage: int, flags: Dictionary, player_name: String = "Arka") -> Dictionary:
	if stage <= 0:
		return {}
	var lines: Array[String] = []
	var ch1a_day: int = int(flags.get("ch1a_day", 1))
	var ch1a_patrol: int = int(flags.get("ch1a_patrol_state", 0))
	var ch1a_bram3: bool = bool(flags.get("ch1a_day3_bram_done", false))
	match npc_name_key:
		"npc_guard_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Jangan bikin ulah, pendatang. Belakangan banyak bandit di hutan—selama kamu di desa, mataku tetap ngawasin kamu.",
				]
			elif stage == 5 and ch1a_day == 2 and ch1a_patrol == 1:
				lines = [
					"Boneka latihan di timur gerbang, jejak asing di batas selatan. Tunjukin dulu kamu bisa diandalkan!",
				]
			elif stage == 5 and ch1a_day == 2 and ch1a_patrol >= 2:
				lines = [
					"Hmph... ayunanmu tadi lumayan juga, {player}. Soal jejak bot itu biar kujaga ketat malam ini. Makasih.",
				]
			elif stage == 6:
				lines = [
					"Pagi, {player}. Maaf kemarin sempat terlalu curiga. Kapan-kapan mau jaga gerbang bareng? Bilang aja.",
				]
			elif stage in [8, 9, 10]:
				lines = [
					"Sial...! Mereka nyerang pas badai sampai aku gagal nahan gerbang. Kurir ke Kota Lumina pasti telat...",
				]
			elif stage >= 11:
				lines = [
					"Anak yang dulu kucurigai di gerbang malah balikin warga hidup-hidup... Hormatku buat kamu, {player}.",
				]
		"npc_farmer_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Jangan deket-deket lumbung dulu ya, Nak. Kami belum kenal kamu.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Katanya kamu bantu cek batas selatan? Syukurlah... semalam kambingku gelisah terus dengar suara semak.",
				]
			elif stage == 6:
				lines = [
					"Eh, {player}! Muka kamu jauh lebih segar sekarang. Butuh sayur? Mampir aja!",
				]
			elif stage >= 11:
				lines = [
					"Makasih banyak, {player}! Kalau nggak ada kamu yang nekat ke hutan... entah gimana nasib anak-anak kami.",
				]
		"npc_smith_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Orang asing? Kalau cuma mau numpang makan, cari tempat lain. Kerja dulu baru bicara.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Tanganmu nggak takut kapalan. Lumayan. Butuh senjata beneran tajam? Bawa bijih besi ke sini.",
				]
			elif stage == 6:
				lines = [
					"Pagi, {player}. Kata Penjaga ayunanmu mantap kemarin. Bengkelku terbuka buat kamu.",
				]
			elif stage >= 11:
				lines = [
					"Ngalahin Kapten Bandit cuma modal nekat sama pedang rampasan?! Ha! Mulai hari ini kamu orang desa kami, {player}!",
				]
		"npc_lina_name":
			if stage in [3, 4]:
				lines = [
					"Pendatang dari arah sungai, ya? Warga sini emang kaku sama orang baru—tapi asal rajin bantu, mereka gampang luluh kok.",
				]
			elif stage == 5 and ch1a_day <= 1:
				lines = [
					"Syukurlah bajumu udah bersih, {player}. Tadi Mila ngintip terus dari alun-alun—anak itu nggak tega lihat orang sendirian.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Warga udah mulai ngomongin kamu yang bantu ronda, {player}. Oh iya—Mila dari tadi nungguin kamu sambil bawa roti!",
				]
			elif stage == 6:
				lines = [
					"Lihat deh, warga mulai nyapa duluan, {player}! Mila sampai nggak berhenti senyum dengar kamu boleh tinggal di sini.",
				]
			elif stage in [8, 9, 10]:
				lines = [
					"Mila... anak sebaik itu nggak pantas dapat nasib kayak semalam.",
					"Tetua Bram cemas banget melepasmu sendirian ke Hutan Lumina, {player}... tolong hati-hati.",
				]
			elif stage >= 11:
				lines = [
					"Semua warga udah pulang dengan selamat, {player}! Desa ini percaya penuh sama kamu—dan tiap pagi kami taruh bunga di pohon Mila.",
				]
		"npc_elder_name":
			if stage == 5 and ch1a_day <= 1:
				lines = [
					"Istirahat dulu di gubuk pinggir desa, {player}. Jangan keluyuran jauh—warga masih butuh waktu.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Penjaga Desa butuh tenaga buat cek batas selatan, {player}. Bantu dia—biar warga lihat sendiri.",
				]
			elif stage == 6 and ch1a_bram3:
				lines = [
					"Pelan-pelan aja, {player}. Gubuk itu rumahmu sekarang. Langit mendung berat—jangan kemalaman di luar.",
				]
			elif stage == 8:
				lines = [
					"Malam yang berat... Pergilah ke pohon timur laut desa, {player}. Mila pantas dilepas dengan layak.",
				]
			elif stage in [9, 10]:
				lines = [
					"Tunggu, {player}! Luka semalam aja belum kering—biar kurir panggil Garnisun Kota dulu. Jangan nekat masuk hutan sendirian!",
				]
			elif stage in [12, 13, 14]:
				lines = [
					"Kontrak serpihan kristal itu bikin perasaanku nggak enak, {player}. Hati-hati di Gua Batu, Rawa Senja, dan Puncak Beku—desa ini di belakangmu.",
				]
			elif stage == 15:
				lines = [
					"Danau Cermin dan Kuil Penjaga Cahaya ada di barat. Kalau kau cari jawaban atas tanda itu... biar kuil sendiri yang bicara dulu.",
				]
			elif stage == 17:
				if str(flags.get("ch4_bram_choice", "")) == "confront":
					lines = [
						"Kau berhak marah, {player}. Aku terlalu lama diam. Ke utara lewat Jalan Raya Lama—Arsip Akademi tak akan menyembunyikan apa pun lagi.",
					]
				else:
					lines = [
						"Terima kasih mau mendengarkanku dengan tenang, {player}. Susuri Jalan Raya Lama ke utara menuju Arsip Akademi Cahaya.",
					]
			elif stage >= 18:
				lines = [
					"Jadi catatan Arsip membenarkan semuanya... Perang Akar, Morgath, hingga penyelundupan kristal. Desa Lumina selalu jadi rumahmu, {player}.",
				]
		"npc_hunter_name":
			if stage == 10:
				lines = [
					"Alur gerobak masuk ke Hutan Dalam di barat. Cari perkemahan Sambo di dalam sana, {player}—dia hafal jalur markas mereka.",
				]
			elif stage >= 11:
				lines = [
					"Kapten Bandit tumbang! Jalur Hutan Lumina akhirnya bisa napas lega gara-gara kamu, {player}.",
				]
		"npc_sambo_name":
			if stage >= 11:
				lines = [
					"Markas barat daya akhirnya sunyi. Di utara masih ada Reruntuhan Aurel—hawanya aneh, hati-hati kalau lewat sana.",
				]
		"npc_hermit_name":
			if stage == 12:
				lines = [
					"Batu dari arah timur bergetar hari ini... Kalau kau menuju Gua Batu, waspadai golem penjaga di dalamnya.",
				]
			elif stage >= 14:
				lines = [
					"Racun Rawa Senja mulai menipis sejak Morgath tumbang. Ingat nama itu, {player}—Selene. Cari jejaknya di utara dan di Kuil Danau.",
				]
		"npc_nila_name":
			if stage >= 15:
				lines = [
					"Angin Puncak Beku mereda. Kryos tenang lagi... dan relief di puncak itu jelas bukan kebetulan, {player}.",
				]
		"npc_priest_name":
			if stage >= 16:
				lines = [
					"Kristal Kuil tak pernah berdusta. Tanda di tanganmu adalah warisan Ordo—temui Tetua Bram, lalu telusuri catatan Kota Lumina.",
				]
		"npc_ratih_name":
			if stage >= 16:
				lines = [
					"Air Danau Cermin jernih lagi hari ini. Semoga jawaban Tetua Bram menenangkan hatimu, {player}.",
				]
		"npc_bratasena":
			if stage >= 18:
				lines = [
					"Kalau Arsip membuktikan penyelundupan kristal dari timur, Garnisun akan perketat semua karavan!",
				]
		"npc_acad_guru":
			if stage >= 17:
				lines = [
					"Bram dulu pengajar paling disegani di Akademi sebelum mengasingkan diri. Masuklah ke Ruang Arsip di utara kampus, {player}.",
				]
		"npc_archivist":
			if stage >= 18:
				lines = [
					"Gulungan Perang Akar dan laporan kristal sudah kusalin ke jurnalmu, {player}. Saat jalur timur terbuka... itulah jejak terakhir Selene.",
				]
	if lines.is_empty():
		return {}
	var formatted: Array[String] = []
	for ln: String in lines:
		formatted.append(format_text(ln, player_name))
	return {
		"speaker_key": npc_name_key,
		"lines": formatted,
	}


## Validasi integritas data cerita & lore untuk pengujian otomatis headless.
static func validate_integrity() -> Array[String]:
	var errors: Array[String] = []
	if STAGES.size() != MAX_STAGE + 1:
		errors.append("Jumlah stage (%d) tidak sama dengan MAX_STAGE + 1 (%d)" % [STAGES.size(), MAX_STAGE + 1])

	var seen_stages: Dictionary = {}
	var valid_regions: Dictionary = {&"": true, &"cave": true, &"training_glade": true}
	for k: Variant in WorldLayout.REGIONS.keys():
		valid_regions[k as StringName] = true

	var ch4_has_boss: bool = false
	var ch5_has_boss: bool = false
	for i: int in STAGES.size():
		var st: Dictionary = STAGES[i]
		var snum: int = int(st.get("stage", -1))
		if snum != i:
			errors.append("Stage index %d memiliki nilai stage %d" % [i, snum])
		if seen_stages.has(snum):
			errors.append("Stage duplikat: %d" % snum)
		seen_stages[snum] = true
		for field: String in ["chapter_title", "stage_title", "immediate", "midterm", "longterm"]:
			if str(st.get(field, "")).strip_edges().is_empty():
				errors.append("Stage %d kekurangan field '%s'" % [snum, field])
		var reg: StringName = st.get("target_region", &"") as StringName
		if not valid_regions.has(reg):
			errors.append("Stage %d merujuk target_region tidak valid: %s" % [snum, reg])
		var cid: StringName = st.get("chapter_id", &"") as StringName
		if cid == &"ch4" and bool(st.get("has_boss", false)):
			ch4_has_boss = true
		if cid == &"ch5" and bool(st.get("has_boss", false)):
			ch5_has_boss = true

	if ch4_has_boss:
		errors.append("Bab 4 melanggar aturan GAME_DESIGN: Bab 4 wajib investigasi tanpa boss")
	if ch5_has_boss:
		errors.append("Bab 5 melanggar aturan BENUA_LUMINA: Bab 5 adalah perjalanan & arsip tanpa boss")

	var seen_lore: Dictionary = {}
	for entry: Dictionary in LORE_ENTRIES:
		var lid: StringName = entry.get("id", &"") as StringName
		if String(lid).is_empty() or seen_lore.has(lid):
			errors.append("Lore ID kosong atau duplikat: %s" % lid)
		seen_lore[lid] = true
		var min_st: int = int(entry.get("min_stage", -1))
		if min_st < 0 or min_st > MAX_STAGE:
			errors.append("Lore %s memiliki min_stage di luar jangkauan: %d" % [lid, min_st])
		if str(entry.get("title", "")).strip_edges().is_empty() or str(entry.get("body", "")).strip_edges().is_empty():
			errors.append("Lore %s memiliki title atau body kosong" % lid)
	return errors

class_name StoryDatabase
extends RefCounted
## Basis data murni untuk alur cerita, 3 lapis tujuan (Immediate/Mid-term/Long-term),
## catatan lore kanonik, dan reaksi NPC Legenda Lumina (Prolog hingga Bab 5).
##
## Kanon 2026-12-16 (MASTER_STORY_CANON_CONTRACT):
## - Arka penyintas hanyut tanpa ingatan, bukan tokoh terpilih. Satu-satunya petunjuk fisik
##   asal-usulnya adalah kepingan lencana kuningan kusam (bandul Ordo) yang ikut terbawa arus.
## - Pita merah Mila murni simbol janji keberanian. Musuh Bab 1 adalah Bandit Penjarah.
## - Konflik besar selalu diselesaikan bersama tokoh lain (Penjaga Desa, Raka, Sura, Nila,
##   Elian, Ratih, Kinanti, Seno, Balai Pemburu), bukan oleh Arka seorang diri.
## - ID stage, ID lore, req_flag, dan signature publik sengaja tidak diubah demi save lama.

const MAX_STAGE: int = 18

const STAGES: Array[Dictionary] = [
	{
		"stage": 0,
		"chapter_id": &"sandbox",
		"chapter_title": "Eksplorasi Bebas",
		"stage_title": "Menjelajahi Benua Lumina",
		"immediate": "Jelajahi Benua Lumina sesukamu, atau mulai kisah utama (Prolog) lewat Pak Teguh di Sungai Senja maupun Menu.",
		"midterm": "Warga di banyak wilayah mengeluh: harga gandum naik, monster makin gelisah, dan jalur dagang sering terganggu.",
		"longterm": "Kenapa kristal-kristal Lumina di seluruh benua pelan-pelan meredup?",
		"target_region": &"",
		"target_npc_key": "",
		"pacing_kind": &"sandbox",
		"has_boss": false,
	},
	{
		"stage": 1,
		"chapter_id": &"prolog",
		"chapter_title": "Prolog: Terdampar di Tepi Sungai",
		"stage_title": "Cuci Muka di Tepi Sungai",
		"immediate": "Dekati tepi Sungai Senja di mana saja buat cuci muka dan menenangkan kepala.",
		"midterm": "Kamu bangun sendirian di tepi Sungai Senja, basah kuyup, ingatan kosong, dan cuma ada kepingan lencana kuningan kusam yang tersangkut di tali bajumu.",
		"longterm": "Dari mana kamu hanyut sejauh ini, dan kenapa cuma lencana retak itu yang ikut terbawa?",
		"target_region": &"river",
		"target_npc_key": "",
		"pacing_kind": &"survival",
		"has_boss": false,
	},
	{
		"stage": 2,
		"chapter_id": &"prolog",
		"chapter_title": "Prolog: Terdampar di Tepi Sungai",
		"stage_title": "Bertahan Hidup & Menuju Desa",
		"immediate": "Cari beri dan ranting di tepi sungai, lalu ikuti jalur ke barat lewat Hutan Lumina sampai Gerbang Selatan Desa Lumina.",
		"midterm": "Badanmu lemas dan perutmu kosong. Asap dapur di balik pepohonan barat jadi satu-satunya petunjuk ke tempat berteduh.",
		"longterm": "Namamu ({player}) mulai teringat lagi, tapi kejadian sebelum hanyut masih gelap. Lencana kuningan itu kamu simpan baik-baik.",
		"target_region": &"river",
		"target_npc_key": "",
		"pacing_kind": &"survival",
		"has_boss": false,
	},
	{
		"stage": 3,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A: Seminggu di Desa Lumina",
		"stage_title": "Cari Rumah Makan di Desa Lumina",
		"immediate": "Perut keroncongan! Masuk ke Kedai & Penginapan Daun Emas di timur alun-alun dan pesan makan ke Bu Rina.",
		"midterm": "Warga desa masih waspada melihat pengelana asing berbaju lusuh basah muncul dari arah hutan.",
		"longterm": "Bertahan hidup dulu. Jawaban soal masa lalumu bisa dicari pelan-pelan.",
		"target_region": &"village",
		"target_npc_key": "npc_inn_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 4,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A: Seminggu di Desa Lumina",
		"stage_title": "Hari 1: Bantu Tebang Pohon",
		"immediate": "Keluar lewat gerbang selatan dan bantu Penduduk Desa menebang kayu di tepi Hutan Lumina.",
		"midterm": "Kayu tungku Kedai Daun Emas hampir habis, dan recehmu nggak cukup buat bayar sup. Kamu menawarkan diri menebang kayu sebagai gantinya.",
		"longterm": "Bertahan hidup dulu. Jawaban soal masa lalumu bisa dicari pelan-pelan.",
		"target_region": &"forest",
		"target_npc_key": "npc_lumberjack_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 5,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A: Seminggu di Desa Lumina",
		"stage_title": "Hari 1-2: Adaptasi & Bertani",
		"immediate": "Temui Mila di alun-alun desa, lalu istirahat dengan tenang di malam pertamamu.",
		"midterm": "Warga desa masih menjaga jarak, tapi anak kecil di alun-alun kelihatan penasaran.",
		"longterm": "Pelan-pelan menata hidup baru di Desa Lumina sambil memulihkan ingatan.",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 6,
		"chapter_id": &"ch1a",
		"chapter_title": "Bab 1A: Seminggu di Desa Lumina",
		"stage_title": "Hari 3-7: Membantu Warga",
		"immediate": "Bantu warga Desa Lumina, lalu istirahat di gubukmu.",
		"midterm": "Makin sering kamu ikut kerja bareng warga, makin hangat sikap mereka. Tapi pagar ladang yang rusak bikin Penjaga Desa gelisah.",
		"longterm": "Menata hidup baru di Desa Lumina sambil pelan-pelan memulihkan ingatan.",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"slice_of_life",
		"has_boss": false,
	},
	{
		"stage": 7,
		"chapter_id": &"ch1b",
		"chapter_title": "Bab 1B: Serbuan Malam Badai",
		"stage_title": "Lawan Serbuan Bandit Penjarah",
		"immediate": "Bertahan di alun-alun dan kalahkan 2 Bandit Penjarah yang menyusup ke Desa Lumina di tengah hujan badai!",
		"midterm": "Penjaga Desa dan warga menahan sisi timur dan utara. Jaga alun-alun supaya lumbung dan warga yang berlindung nggak dijarah.",
		"longterm": "Bekas sepatu bot dan obor ter di batas selatan ternyata pertanda serbuan ini. Siapa yang menyuruh mereka?",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"combat",
		"has_boss": false,
	},
	{
		"stage": 8,
		"chapter_id": &"ch1c",
		"chapter_title": "Bab 1C: Sumpah di Bawah Pohon",
		"stage_title": "Pemakaman Mila",
		"immediate": "Datangi pohon rindang di timur laut Desa Lumina dan makamkan Mila dengan layak.",
		"midterm": "Para bandit kabur ke arah Hutan Lumina membawa gerobak jarahan lumbung dan beberapa warga sebagai sandera.",
		"longterm": "Pita merah Mila terikat di pergelangan tanganmu sebagai janji berani. Pedang besi rampasan jadi bekalmu satu-satunya.",
		"target_region": &"village",
		"target_npc_key": "",
		"pacing_kind": &"emotional",
		"has_boss": false,
	},
	{
		"stage": 9,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D: Jejak ke Hutan Dalam",
		"stage_title": "Lacak Jejak di Hutan Lumina",
		"immediate": "Tetua Bram sempat menahanmu, tapi Pemburu Raka mau ikut melacak. Masuk ke Hutan Lumina di selatan, periksa 2 jejak gerobak bandit, dan temui Raka.",
		"midterm": "Raka membaca jejak kaki, kamu memeriksa bekas roda dan muatan. Temukan arah gerobak sandera sebelum dibawa makin jauh.",
		"longterm": "Siapa sebenarnya yang membayar komplotan Bandit Penjarah di hutan selatan?",
		"target_region": &"forest",
		"target_npc_key": "npc_hunter_name",
		"pacing_kind": &"tracking",
		"has_boss": false,
	},
	{
		"stage": 10,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D: Jejak ke Hutan Dalam",
		"stage_title": "Serbu Markas Kapten Bandit",
		"immediate": "Masuk ke Hutan Dalam di barat Hutan Lumina. Selagi Raka mengalihkan pengintai luar, temui Sambo, kalahkan Kapten Bandit, lalu periksa surat di dekat tenda utama.",
		"midterm": "Bebaskan warga yang ditawan bersama Sambo, lalu cari tahu siapa yang membiayai serbuan itu.",
		"longterm": "Rimba kuno di utara Hutan Dalam menyimpan sisa Kerajaan Aurel dan rahasia kristal.",
		"target_region": &"deepwood",
		"target_npc_key": "npc_sambo_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 11,
		"chapter_id": &"ch1d",
		"chapter_title": "Bab 1D: Jejak ke Hutan Dalam",
		"stage_title": "Bawa Kontrak ke Tetua Bram",
		"immediate": "Pulang ke Desa Lumina bersama warga yang dibebaskan, lalu tunjukkan Surat Kontrak Upeti ke Tetua Bram.",
		"midterm": "Kontrak itu memesan serpihan kristal dari tambang tua. Pola ukiran di sobekan segelnya mirip sekali dengan kepingan lencana kuninganmu.",
		"longterm": "Siapa makelar kota yang membayar penjarahan kristal, dan kenapa lambangnya cocok dengan lencanamu?",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"investigation",
		"has_boss": false,
	},
	{
		"stage": 12,
		"chapter_id": &"ch2",
		"chapter_title": "Bab 2: Gema Tambang & Kabut Rawa",
		"stage_title": "Urat Kristal Gua Batu",
		"immediate": "Ikuti arahan Tetua Bram ke timur lewat Padang Angin menuju Gua Batu, tundukkan Golem Purba, lalu periksa prasasti tambang tua.",
		"midterm": "Kabar dari Padang Angin: gerobak tanpa bendera sering lewat malam ke arah gua. Cari tahu kenapa penjaga tambang itu mengamuk.",
		"longterm": "Kenapa kristal di berbagai tempat meredup sejak serpihannya ramai dicongkel dan dijual?",
		"target_region": &"cave",
		"target_npc_key": "",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 13,
		"chapter_id": &"ch2",
		"chapter_title": "Bab 2: Gema Tambang & Kabut Rawa",
		"stage_title": "Kabut Rawa Senja & Morgath",
		"immediate": "Menuju Rawa Senja di tenggara, temui Pertapa Sura, lalu hentikan Penyihir Morgath dengan petunjuknya.",
		"midterm": "Kabut racun Morgath menghitamkan Sungai Senja. Ikan di hilir mati, dan nelayan Desa Pesisir mulai menyalahkan desa di hulu.",
		"longterm": "Prasasti Gua Batu bilang kristal adalah paku segel. Lalu 'suara dari bawah akar' yang membisiki Morgath itu apa?",
		"target_region": &"swamp",
		"target_npc_key": "npc_hermit_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 14,
		"chapter_id": &"ch3",
		"chapter_title": "Bab 3: Bisikan di Puncak Beku",
		"stage_title": "Naga Es Kryos & Relief Kuno",
		"immediate": "Daki Puncak Beku di utara Padang Angin, temui Penjaga Nila, dan bersama dia tenangkan Naga Es Kryos. Setelah itu nyalakan obor kuno dan periksa reliefnya.",
		"midterm": "Kryos yang tidur sejak Perang Akar terbangun oleh getaran dari bawah tanah, bukan karena jahat.",
		"longterm": "Pertapa Sura mengenali lencanamu sebagai milik Selene. Siapa Selene, dan kenapa lencananya ada padamu?",
		"target_region": &"snow",
		"target_npc_key": "npc_nila_name",
		"pacing_kind": &"boss",
		"has_boss": true,
	},
	{
		"stage": 15,
		"chapter_id": &"ch4",
		"chapter_title": "Bab 4: Rahasia di Bawah Akar",
		"stage_title": "Investigasi Danau Cermin & Kuil",
		"immediate": "Tanpa pertarungan: bawa lencana kuninganmu ke Pendeta Elian di Kuil Penjaga Cahaya, lalu dengarkan kesaksian Nenek Ratih di tepi Danau Cermin.",
		"midterm": "Relief obor Puncak Beku memahat Selene memegang lencana Ordo yang sama persis dengan kepingan milikmu.",
		"longterm": "Apa yang terjadi 16 tahun silam, dan apa yang selama ini disimpan Tetua Bram?",
		"target_region": &"lake",
		"target_npc_key": "npc_priest_name",
		"pacing_kind": &"investigation",
		"has_boss": false,
	},
	{
		"stage": 16,
		"chapter_id": &"ch4",
		"chapter_title": "Bab 4: Rahasia di Bawah Akar",
		"stage_title": "Pengakuan Tetua Bram",
		"immediate": "Kembali ke Desa Lumina dan temui Tetua Bram dengan membawa kesaksian Pendeta Elian dan Nenek Ratih.",
		"midterm": "Tentukan caramu meminta penjelasan Tetua Bram soal Selene dan malam 16 tahun lalu.",
		"longterm": "Kenapa segel di bawah Desa Lumina pernah retak, dan bagaimana lencana Selene bisa ikut hanyut bersamamu?",
		"target_region": &"village",
		"target_npc_key": "npc_elder_name",
		"pacing_kind": &"choice",
		"has_boss": false,
	},
	{
		"stage": 17,
		"chapter_id": &"ch5",
		"chapter_title": "Bab 5: Kota Seribu Lentera",
		"stage_title": "Menuju Arsip Akademi Cahaya",
		"immediate": "Susuri Jalan Raya Lama ke utara menuju Kota Lumina. Lapor ke Kapten Bratasena di Gerbang, lewati Distrik Pasar ke Distrik Akademi, lalu temui Arsiparis di Arsip Akademi.",
		"midterm": "Cari catatan Ordo Penjaga Cahaya, pengusiran Morgath, dan jejak terakhir Selene. Kinanti dan Rektor Seno tahu rak mana yang tersegel.",
		"longterm": "Hubungkan Surat Kontrak Upeti, harga pangan yang terus naik, dan perdagangan serpihan kristal dengan melemahnya paku segel benua.",
		"target_region": &"kakademi",
		"target_npc_key": "npc_archivist",
		"pacing_kind": &"journey",
		"has_boss": false,
	},
	{
		"stage": 18,
		"chapter_id": &"ch5_done",
		"chapter_title": "Bab 5 Selesai: Jejak Menuju Timur",
		"stage_title": "Menanti Kelanjutan Bab 6",
		"immediate": "Kisah utama sampai Bab 5 sudah tuntas! Jelajahi Benua Lumina, bantu warga lima desa dan Kota Lumina, kuasai 5 jurus, dan tempa perlengkapan terbaik.",
		"midterm": "Arsip mencatat serpihan kristal mengalir dari tambang timur lewat Desa Ternak, Kota Lumina, dan dermaga Desa Pesisir ke kapal Benua Timur.",
		"longterm": "Jejak terakhir Selene mengarah ke jalur tambang dan pelabuhan timur. Ancaman 'Yang Tertidur di Bawah Akar' menunggu di babak berikutnya.",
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
		"body": "{player} terbangun sendirian di bebatuan tepi Sungai Senja, basah kuyup dan tanpa ingatan. Satu-satunya barang yang masih tersangkut di tali bajunya adalah kepingan lencana kuningan kusam yang retak di satu sisi. Saat membasuh muka di tepi sungai, namanya pelan-pelan teringat kembali.",
	},
	{
		"id": &"lore_sumpah_mila",
		"title": "II. Sumpah Pita Merah",
		"min_stage": 9,
		"req_flag": "mila_buried",
		"body": "Serbuan Bandit Penjarah di malam badai merenggut nyawa Mila. Paginya {player} memakamkan Mila di bawah pohon rindang timur laut Desa Lumina, lalu mengikat pita merahnya di pergelangan tangan. Kata Mila, pita peninggalan ibunya itu tanda berani. Kini pita itu jadi janji untuk tidak lari.",
	},
	{
		"id": &"lore_kontrak_upeti",
		"title": "III. Surat Kontrak Upeti",
		"min_stage": 11,
		"req_flag": "ch1d_contract_found",
		"body": "Di tenda Kapten Bandit di Hutan Dalam ditemukan surat kontrak bersegel gelap: komplotan itu dibayar makelar kota untuk menjarah serpihan kristal dari tambang-tambang tua. Di balik sobekan segelnya ada pola ukiran lama yang mirip kepingan lencana kuningan milik {player}. Melihat lambang itu, wajah Tetua Bram mendadak pucat.",
	},
	{
		"id": &"lore_paku_segel",
		"title": "IV. Tambang Tua & Paku Segel",
		"min_stage": 13,
		"req_flag": "ch2_cave_stele_read",
		"body": "Prasasti di Gua Batu mengungkap bahwa gua itu tambang tua milik Ordo Penjaga Cahaya. Golem Purba bukan monster, melainkan penjaga yang mengamuk karena urat kristal, paku segel penahan bahaya di bawah akar, terus dicongkel penambang liar. Ukiran Ordo di prasasti itu sama persis dengan lencana kuningan {player}.",
	},
	{
		"id": &"lore_morgath_bisikan",
		"title": "V. Morgath & Nama Selene",
		"min_stage": 14,
		"req_flag": "boss_witch",
		"body": "Morgath dulunya murid Akademi Cahaya yang diusir Rektor Seno dan Tetua Bram karena sihir terlarang. Saat kalah di Rawa Senja, ia mengigau soal 'suara dari bawah akar' yang menjanjikan cahaya abadi. Pertapa Sura lalu lama memandangi lencana kuningan {player} dan menyebut satu nama: Selene, Penjaga Cahaya terakhir.",
	},
	{
		"id": &"lore_kryos_relief",
		"title": "VI. Naga Es & Relief Obor",
		"min_stage": 15,
		"req_flag": "ch3_snow_relief_read",
		"body": "Naga Es Kryos tidur di Puncak Beku sejak Perang Akar dan terbangun oleh getaran dari bawah tanah, bukan karena niat jahat. Bersama Penjaga Nila, {player} menenangkannya lalu menyalakan obor kuno. Relief di batang obor memahat sosok Selene memegang lencana Ordo yang bentuknya persis kepingan kuningan milik {player}.",
	},
	{
		"id": &"lore_kuil_penjaga",
		"title": "VII. Resonansi Kuil Penjaga Cahaya",
		"min_stage": 15,
		"req_flag": "ch4_clue_temple",
		"body": "Di pulau Danau Cermin, Pendeta Elian memasang kepingan lencana kuningan {player} ke lekukan mekanisme altar batu. Kristal tua di altar berdengung lalu menyala pelan. Bagi Elian itu bukti bahwa lencana itu kunci resmi milik Penjaga Cahaya terakhir, Selene. Yang istimewa lencananya, bukan pembawanya.",
	},
	{
		"id": &"lore_malam_16_tahun",
		"title": "VIII. Malam Enam Belas Tahun Silam",
		"min_stage": 15,
		"req_flag": "ch4_clue_ratih",
		"body": "Nenek Ratih mengenang malam enam belas tahun lalu, ketika langit di atas Desa Lumina berpendar biru-emas dan bumi bergetar pelan. Selene, Penjaga Cahaya yang dikenal warga, berbicara lama dengan Tetua Bram malam itu. Setelahnya ia tak pernah terlihat lagi.",
	},
	{
		"id": &"lore_pengakuan_bram",
		"title": "IX. Pengakuan Tetua Bram",
		"min_stage": 17,
		"req_flag": "ch4_bram_confessed",
		"body": "Tetua Bram akhirnya membuka rahasia: 16 tahun silam segel di bawah Desa Lumina retak. Selene menyegel ulang 'Yang Tertidur di Bawah Akar', lalu menitipkan seorang anak kecil beserta kepingan lencana Ordo agar dibawa jauh ke selatan, menghindari pemburu rahasia. Rombongan pengantar tercerai-berai diterjang badai dan jejak anak itu hilang. Karena {player} hanyut tanpa nama, Bram baru curiga saat lencana itu cocok dengan segel di Surat Kontrak Upeti. Ia mengarahkan {player} ke Arsip Akademi Cahaya di Kota Lumina.",
		"body_confront": "Didesak langsung oleh {player}, Tetua Bram menunduk penuh sesal dan mengaku: 16 tahun silam Selene menyegel ulang 'Yang Tertidur di Bawah Akar', lalu menitipkan seorang anak kecil dan kepingan lencana Ordo untuk dijauhkan ke selatan. Rombongan itu tercerai-berai dalam badai. Bram mengaku terlalu lama diam karena takut, bukan karena tak peduli, lalu mengarahkan {player} ke Arsip Akademi Cahaya di Kota Lumina, tempat rekan lamanya, Rektor Seno.",
		"body_gentle": "Mendengar pertanyaan tenang {player}, Tetua Bram menghela napas panjang dan berterus terang: 16 tahun silam Selene menyegel ulang 'Yang Tertidur di Bawah Akar' demi melindungi benua, lalu menitipkan seorang anak kecil dan kepingan lencana Ordo untuk dibawa ke selatan. Badai memisahkan rombongan itu, dan Bram mengira semuanya sudah hilang. Ia menitipkan pesan untuk Rektor Seno di Arsip Akademi Cahaya, Kota Lumina.",
	},
	{
		"id": &"lore_perang_akar_aurel",
		"title": "X. Perang Akar & Runtuhnya Aurel",
		"min_stage": 18,
		"req_flag": "ch5_archive_read",
		"body": "Catatan Arsip Akademi mengisahkan Perang Akar sekitar seribu tahun silam, saat Kerajaan Aurel runtuh ditelan akar purba. Ordo Penjaga Cahaya menanam kristal-kristal Lumina di penjuru benua sebagai paku segel, lalu para penyintas mendirikan Kota Lumina di tepi Danau Cermin. Konon mereka juga bersumpah merahasiakan letak paku-paku itu.",
	},
	{
		"id": &"lore_rantai_kristal",
		"title": "XI. Rantai Serpihan Kristal",
		"min_stage": 18,
		"req_flag": "ch5_archive_read",
		"body": "Dibantu catatan lapangan Kinanti, Arsiparis merangkai tiga benang yang selama ini tampak terpisah. Pangan: pajak dan ransum Istana menekan lumbung desa, sementara gudang Serikat Dagang menimbun gandum. Kristal: serpihan dari tambang timur mengalir lewat jalan tikus Desa Ternak, izin jalur cepat Kota Lumina, dan sekoci malam Desa Pesisir menuju kapal Benua Timur. Segel: setiap serpihan yang dicongkel membuat lumut lumen dan kristal paku segel ikut meredup. Catatan terakhir menyebut Selene pernah menelusuri jalur tambang dan pelabuhan timur sebelum menghilang.",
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
	if stage == 3 and bool(flags.get("ch1a_ate_food", false)):
		var out3: Dictionary = base.duplicate()
		out3["stage_title"] = "Hari 1: Kabar dari Dapur"
		out3["immediate"] = "Bicara lagi dengan Bu Rina di Kedai Daun Emas."
		return out3
	if stage == 4:
		var out4: Dictionary = base.duplicate()
		if bool(flags.get("ch1a_wood_home", false)):
			out4["stage_title"] = "Hari 1: Tempat Bermalam"
			out4["immediate"] = "Bu Rina menyuruhmu menemui Tetua Bram di utara Desa Lumina."
			out4["midterm"] = "Tungku kedai menyala lagi. Sekarang kamu butuh tempat tidur malam ini."
			out4["target_region"] = &"village"
			out4["target_npc_key"] = "npc_elder_name"
		elif bool(flags.get("ch1a_logger_met", false)):
			var delivered: int = int(flags.get("ch1a_wood_delivered", 0))
			out4["stage_title"] = "Hari 1: Isi Gerobak Kayu (%d/3)" % delivered
			out4["immediate"] = "Tebang pohon di tepi Hutan Lumina pakai Kapak Tebang, lalu taruh kayunya di gerobak (%d/3)." % delivered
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
				out["immediate"] = "Temui Mila yang dari tadi ngintip malu-malu di alun-alun desa."
				out["midterm"] = "Kamu punya tempat tidur dan satu-dua orang yang mengenal namamu. Warga lain masih jaga jarak."
			else:
				out["stage_title"] = "Hari 1: Istirahat Malam Pertama"
				out["immediate"] = "Hampiri lentera di depan gubukmu buat tidur malam pertama di Desa Lumina."
				out["midterm"] = "Sapaan singkat Mila bikin hatimu sedikit hangat. Malam ini kamu akhirnya bisa tidur nyenyak."
		else:
			var fstate: int = int(flags.get("ch1a_farm_state", 0))
			if fstate == 0:
				out["stage_title"] = "Hari 2: Bantu Pak Darto Bertani"
				out["immediate"] = "Pagi hari kedua! Temui Pak Darto di ladang desa. Dia punya lahan kosong buat kamu garap."
				out["midterm"] = "Pak Darto kewalahan mengurus ladangnya sendirian sejak anaknya ikut kafilah ke kota."
				out["target_npc_key"] = "npc_farmer_name"
			elif fstate == 1:
				var farm_done: Array = flags.get("ch1a_farm_done", []) as Array
				out["stage_title"] = "Hari 2: Garap Ladang (%d/%d)" % [farm_done.size(), HomeFarmDatabase.bed_count()]
				out["immediate"] = "Garap petak lahan di barat desa: cabut rumput, cangkul, tanam, siram (%d/%d)." % [farm_done.size(), HomeFarmDatabase.bed_count()]
				out["midterm"] = "Pak Darto yang kemarin ketus pelan-pelan mulai luluh melihat kerjamu."
				out["longterm"] = "Kenapa ternak Pak Darto gelisah tiap malam?"
			else:
				if mila_n < 2:
					out["stage_title"] = "Hari 2: Sore Bersama Mila"
					out["immediate"] = "Bertani selesai! Temui Mila di alun-alun desa. Kayaknya dia lagi nungguin kamu."
					out["midterm"] = "Pagar ladang yang patah bersih terasa janggal, bukan bekas babi hutan."
					out["longterm"] = "Ada sesuatu yang diam-diam mengintai dari balik pepohonan selatan."
				else:
					out["stage_title"] = "Hari 2: Istirahat Malam Kedua"
					out["immediate"] = "Kamu bebas keliling desa dulu, lalu hampiri lentera depan gubukmu buat tidur malam kedua."
					out["midterm"] = "Mila cerita soal pita merah peninggalan ibunya, tanda berani katanya. Pelan-pelan desa ini mulai terasa hangat."
					out["longterm"] = "Besok pagi Penduduk Desa mampir membawa sisa kayu tebangan."
	else:
		out.merge(VillageWeekDatabase.stage_text(flags), true)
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
			return npc_name_key == "npc_inn_name"
		4:
			if bool(flags.get("ch1a_wood_home", false)):
				return npc_name_key == "npc_elder_name"
			return npc_name_key == "npc_lumberjack_name" and not bool(flags.get("ch1a_logger_met", false))
		11, 16:
			return npc_name_key == "npc_elder_name"
		5:
			return npc_name_key == "npc_farmer_name" and int(flags.get("ch1a_day", 0)) == 2 and int(flags.get("ch1a_farm_state", 0)) == 0
		6:
			return VillageWeekDatabase.is_objective(npc_name_key, flags)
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
		"title": "Reruntuhan Aurel: Akar Purba",
		"body": "Di sisi utara Hutan Dalam tersisa pualam bekas Kerajaan Aurel yang terlilit akar membatu. Ukiran prasastinya menyebut tujuh paku cahaya dipancangkan untuk menahan tidur panjang dari bawah akar, dan lambang obor Ordo Penjaga Cahaya pernah digores ulang di atas lumutnya.",
	},
	{
		"id": &"disc_temple_altar",
		"req_flag": "temple_altar_inspected",
		"title": "Altar Kristal Kuil Danau",
		"body": "Altar utama di Kuil Penjaga Cahaya menyimpan bongkahan Kristal Lumina murni yang melayang di atas alas batu tua. Alirannya menjaga ketenangan air Danau Cermin. Di sisi alas ada lekukan kecil berbentuk lencana; kristal hanya beresonansi penuh saat kunci lencana Ordo dipasang di sana.",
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
		"body": "Ukiran di Padang Angin menandai jalur kafilah tua antara desa-desa pertanian, tambang Gua Batu, dan lereng selatan Pegunungan Beku.",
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
		"title": "Sengketa Batas Ladang Desa Pertanian",
		"body": "Perselisihan lahan antara Pak Joko dan petani pendatang Darma di Padang Angin ternyata dipicu utusan Serikat Dagang Simpang Rantau yang mencoba menguasai lumbung gandum benua lewat kredit lahan, tepat saat pajak panen dari Istana ikut naik.",
	},
	{
		"id": &"disc_dapur_bawah",
		"req_flag": "supply_delivered_lestari",
		"title": "Jalur Pangan Desa Pertanian ke Kota Bawah",
		"body": "Ketika gangguan di Padang Angin dan Jalan Raya Lama menahan kafilah gandum, warga pekerja Kota Bawah langsung merasakan dampaknya. Dapur Umum Guru Lestari bertahan berkat kiriman langsung dari Desa Pertanian dan beberapa karung tanpa nomor dari lumbung barat.",
	},
	{
		"id": &"disc_sungai_jernih",
		"req_flag": "river_water_checked",
		"title": "Pemulihan Aliran Sungai Senja",
		"body": "Setelah sihir racun Morgath di Rawa Senja dipatahkan, arus Sungai Senja kembali jernih sampai ke muara Desa Pesisir. Ikan-ikan kembali menyusuri sungai, dan nelayan teluk berhenti menyalahkan desa di hulu.",
	},
	{
		"id": &"disc_rantai_kristal",
		"req_flag": "clue_smuggle_dewan",
		"title": "Berkas Penyelundupan Kristal: Menuju Bab 6",
		"body": "Peti gelap di Pasar Lumina, buku manifes Gerbang Seribu Lentera, dan catatan Balai Dewan membuktikan satu rantai ekonomi terselubung: serpihan kristal ditambang dari Lembah Besi, dikumpulkan Serikat Dagang di Simpang Rantau, diloloskan lewat jalan tikus timur, lalu dikirim lewat Teluk Karang ke benua lain. Sementara itu segel kristal di Benua Lumina kian melemah.",
	},
	{
		"id": &"disc_snow_braziers",
		"req_flag": "snow_braziers_blessed",
		"title": "Obor Kuno Celah Tulang Naga & Relief Cahaya",
		"body": "Saat tungku-tungku obor kuno di Puncak Beku menyala kembali, pahatan pada batangnya tampak jelas: sesosok wanita Penjaga Cahaya mengangkat lencana Ordo yang bentuknya sama persis dengan kepingan kuningan milik {player}.",
	},
	{
		"id": &"disc_tapal_sled",
		"req_flag": "clue_tapal_sled",
		"title": "Kafilah Tapal Salju & Jalur Lembah Besi",
		"body": "Kereta luncur kayu cemara yang tertahan di lereng barat Puncak Beku memuat wol kambing salju dari permukiman Tapal Salju untuk ditukar dengan perkakas besi Lembah Besi. Jalur niaga pegunungan itu terputus sejak badai Kryos mengamuk.",
	},
	{
		"id": &"disc_meadow_wind_chimes",
		"req_flag": "meadow_chimes_harmonized",
		"title": "Harmoni Lonceng Angin Desa Pertanian",
		"body": "Sepasang tiang lonceng perunggu di Padang Angin didirikan para petani generasi pertama Desa Pertanian untuk membaca arah angin gilingan gandum sekaligus menenangkan binatang sabana.",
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
		"body": "Pilar pualam yang karam di tengah lumpur Rawa Senja membuktikan kawasan itu dulunya pos niaga makmur Kerajaan Aurel sebelum tanahnya ambles saat Perang Akar.",
	},
	{
		"id": &"disc_road_imperial_edict",
		"req_flag": "clue_road_imperial_edict",
		"title": "Piagam Jalan Raya Kerajaan Aurel",
		"body": "Prasasti piagam di Jalan Raya Lama mencatat jaringan jalan batu kerajaan yang menghubungkan Kota Lumina dengan desa-desa selatan, serta cabang timur menuju Simpang Rantau dan pelabuhan Teluk Karang.",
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


const CITY_GUARD_REGIONS: Array[StringName] = [
	&"kgate",
	&"kpasar",
	&"kakademi",
	&"kpermukiman",
	&"kbawah",
	&"ibu_kota",
]


## Memeriksa apakah path peta atau ID wilayah termasuk distrik Kota Lumina / Ibu Kota.
static func is_city_guard_map(map_path: String) -> bool:
	if map_path.is_empty():
		return false
	var rid: StringName = WorldLayout.id_from_path(map_path)
	if CITY_GUARD_REGIONS.has(rid):
		return true
	var base: StringName = StringName(map_path.get_file().get_basename())
	return CITY_GUARD_REGIONS.has(base)


## Reaksi dialog NPC non-cutscene yang berubah mengikuti progres cerita dan dampak aksi pemain.
## Nada wajib: membumi dan kolektif. Warga berterima kasih pada kerja bersama, bukan memuja Arka.
static func get_npc_story_override(
	npc_name_key: String,
	stage: int,
	flags: Dictionary,
	player_name: String = "Arka",
	context_map: String = ""
) -> Dictionary:
	if stage <= 0:
		return {}
	# Fix KRITIS #1: Penjaga Kota Lumina (kgate/kpasar/kakademi/kpermukiman/kbawah/ibu_kota)
	# tidak boleh pernah ditimpa dialog Penjaga Desa Lumina agar guard_gate_greet.dialogue selalu aktif.
	if npc_name_key == "npc_guard_name" and is_city_guard_map(context_map):
		return {}
	var lines: Array[String] = []
	var carry_dm: bool = false
	var ch1a_day: int = int(flags.get("ch1a_day", 1))
	var ch1a_patrol: int = int(flags.get("ch1a_patrol_state", 0))
	if stage == 6:
		var chat: String = VillageWeekDatabase.chatter(npc_name_key, flags)
		return {
			"speaker_key": npc_name_key,
			"lines": [format_text(chat, player_name)],
			"carry_dm": false,
		} if not chat.is_empty() else {}
	match npc_name_key:
		"npc_inn_name":
			if stage == 4 and not bool(flags.get("ch1a_wood_home", false)):
				lines = ["Penebang kami ada di tepi hutan, lewat gerbang selatan. Hati-hati sama kapaknya, ya!"]
			elif stage == 4 or (stage == 5 and ch1a_day <= 1):
				lines = ["Dengar itu? Tungkunya menyala lagi. Malam ini semua makan sup hangat."]
			elif stage in [8, 9, 10]:
				lines = ["Kedai kubuka buat yang rumahnya rusak semalam. Makan dulu sebelum berangkat, {player}. Perut kosong bikin tangan gemetar."]
		"npc_guard_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Jangan bikin ulah, pendatang. Belakangan banyak bandit di hutan. Selama kamu di desa, mataku tetap ngawasin kamu.",
				]
			elif stage == 5 and ch1a_day == 2 and ch1a_patrol == 1:
				lines = [
					"Boneka latihan di timur gerbang, jejak asing di batas selatan. Tunjukin dulu kamu bisa diandalkan!",
				]
			elif stage == 5 and ch1a_day == 2 and ch1a_patrol >= 2:
				lines = [
					"Hmm... ayunanmu tadi lumayan juga, {player}. Soal jejak sepatu bot itu biar kujaga ketat malam ini. Makasih.",
				]
			elif stage in [8, 9, 10]:
				lines = [
					"Kami cuma sanggup nahan sisi timur sama utara semalam... Kurir ke Kota Lumina pasti telat. Kalau kamu ikut Raka ke hutan, biar gerbang ini kami yang jaga.",
				]
			elif stage == 11:
				lines = [
					"Kamu, Raka, sama Sambo bawa pulang semua warga. Aku salah menilaimu di gerbang dulu. Hormatku, {player}. Kalau bandit balik lagi, kita jaga desa ini bareng.",
				]
		"npc_farmer_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Jangan dekat-dekat lumbung dulu ya, Nak. Kami belum kenal kamu.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Gimana petakmu, {player}? Pelan-pelan saja, yang penting tanahnya gembur.",
				]
			elif stage in [8, 9, 10]:
				lines = [
					"Separuh lumbung digondol bandit semalam. Benih masih ada, tapi kalau gerobak itu nggak ketemu, musim depan kami makan apa...",
				]
			elif stage == 11:
				lines = [
					"Makasih, {player}. Anak-anak kami pulang selamat, gerobak gandum juga balik separuh. Raka bilang kalian saling jaga di hutan. Mampirlah, panen nanti kita bagi.",
				]
		"npc_smith_name":
			if stage in [3, 4] or (stage == 5 and ch1a_day <= 1):
				lines = [
					"Orang asing? Kalau cuma mau numpang makan, cari tempat lain. Kerja dulu baru bicara.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Tanganmu nggak takut kapalan. Lumayan. Butuh senjata yang beneran tajam? Bawa bijih besi ke sini.",
				]
			elif stage == 11:
				lines = [
					"Pedang rampasan itu sudah gompal di mana-mana. Bawa sini, biar kutempa ulang. Orang yang ikut bawa pulang warga desa ini nggak boleh pegang besi jelek, {player}.",
				]
		"npc_lina_name":
			if stage in [3, 4]:
				lines = [
					"Pendatang dari arah sungai, ya? Warga sini memang kaku sama orang baru. Tapi asal rajin bantu, mereka gampang luluh kok.",
				]
			elif stage == 5 and ch1a_day <= 1:
				lines = [
					"Syukurlah bajumu sudah bersih, {player}. Tadi Mila ngintip terus dari alun-alun. Anak itu nggak tega lihat orang sendirian.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Warga mulai ngomongin kamu yang bantu di ladang, {player}. Oh iya, Mila dari tadi nungguin kamu sambil bawa roti!",
				]
			elif stage in [8, 9, 10]:
				lines = [
					"Mila... anak sebaik itu nggak pantas dapat nasib kayak semalam.",
					"Tetua Bram cemas banget melepasmu ke Hutan Lumina, {player}. Untung Raka ikut. Tolong saling jaga, ya.",
				]
			elif stage == 11:
				lines = [
					"Semua warga sudah pulang dengan selamat, {player}. Desa ini berutang pada Raka, Sambo, Penjaga Desa, dan kamu. Tiap pagi kami taruh bunga di pohon Mila.",
				]
		"npc_elder_name":
			if stage == 5 and ch1a_day <= 1:
				lines = [
					"Istirahat dulu di gubuk pinggir desa, {player}. Jangan keluyuran jauh. Warga masih butuh waktu.",
				]
			elif stage == 5 and ch1a_day == 2:
				lines = [
					"Darto kewalahan mengurus ladangnya, {player}. Bantu dia, biar warga lihat sendiri.",
				]
			elif stage == 8:
				lines = [
					"Malam yang berat... Pergilah ke pohon timur laut desa, {player}. Mila pantas dilepas dengan layak.",
				]
			elif stage in [9, 10]:
				lines = [
					"Tunggu, {player}! Luka semalam saja belum kering. Jangan nekat masuk hutan sendirian. Kalau tetap mau berangkat, pergi bersama Raka dan ikuti aba-abanya.",
				]
			elif stage == 12:
				lines = [
					"Lambang di kontrak itu... dan di lencanamu. Aku belum sanggup menjelaskannya, {player}. Hati-hati di Gua Batu, Rawa Senja, dan Puncak Beku. Desa ini menunggumu pulang.",
				]
			elif stage == 15:
				carry_dm = true
				lines = [
					"Danau Cermin dan Kuil Penjaga Cahaya ada di barat. Kalau kamu mencari jawaban soal lencana itu... biar kuil sendiri yang bicara dulu.",
				]
			elif stage == 17:
				carry_dm = true
				if str(flags.get("ch4_bram_choice", "")) == "confront":
					lines = [
						"Kamu berhak marah, {player}. Aku terlalu lama diam. Pergilah ke utara lewat Jalan Raya Lama. Seno di Arsip Akademi tak akan menyembunyikan apa pun lagi darimu.",
					]
				else:
					lines = [
						"Terima kasih sudah mau mendengarkanku dengan tenang, {player}. Susuri Jalan Raya Lama ke utara menuju Arsip Akademi Cahaya. Sampaikan salamku pada Seno.",
					]
			elif stage == 18:
				carry_dm = true
				lines = [
					"Jadi catatan Arsip membenarkan semuanya... Perang Akar, Morgath, sampai penyelundupan kristal. Apa pun yang kamu temukan di timur nanti, Desa Lumina tetap rumahmu, {player}.",
				]
		"npc_hunter_name":
			if stage == 10:
				lines = [
					"Alur gerobak masuk ke Hutan Dalam di barat. Aku pancing pengintai mereka ke arah sungai. Kamu cari perkemahan Sambo, {player}. Dia hafal jalur ke markas mereka.",
				]
			elif stage == 11:
				lines = [
					"Kapten Bandit tumbang dan warga pulang lengkap. Kerja bagus, kita semua. Tapi kontrak itu bilang mereka cuma suruhan... jaring di belakangnya pasti lebih besar.",
				]
		"npc_sambo_name":
			if stage == 11:
				lines = [
					"Markas barat daya akhirnya sunyi. Di utara masih ada Reruntuhan Aurel. Hawanya aneh, hati-hati kalau lewat sana.",
				]
		"npc_hermit_name":
			if stage == 12:
				lines = [
					"Batu dari arah timur bergetar hari ini... Kalau kamu menuju Gua Batu, waspadai golem penjaga di dalamnya. Ia menjaga, bukan memburu.",
				]
			elif stage == 14:
				lines = [
					"Racun Rawa Senja mulai menipis sejak Morgath tumbang. Simpan lencana itu baik-baik, {player}. Itu milik Selene. Cari jejaknya di utara dan di Kuil Danau.",
				]
		"npc_nila_name":
			if stage == 15:
				carry_dm = true
				lines = [
					"Angin Puncak Beku mereda. Kryos tenang lagi... dan relief di obor itu jelas bukan kebetulan, {player}. Lencanamu dan lencana Selene satu bentuk.",
				]
		"npc_priest_name":
			if stage == 16:
				carry_dm = true
				lines = [
					"Kristal kuil tak pernah berdusta. Lencana yang kamu bawa adalah kunci Ordo milik Selene. Temui Tetua Bram, lalu telusuri catatan di Kota Lumina.",
				]
		"npc_ratih_name":
			if stage == 16:
				carry_dm = true
				lines = [
					"Air Danau Cermin jernih lagi hari ini. Semoga jawaban Tetua Bram menenangkan hatimu, {player}.",
				]
		"npc_kinanti_name":
			if stage == 17:
				carry_dm = true
				lines = [
					"Kamu dari Desa Lumina, ya? Kapten Bratasena sudah kabari. Arsiparis menunggu di ruang arsip utara kampus. Nanti ceritakan urat kristal Gua Batu padaku, angkanya cocok dengan tabel lentera timurku.",
				]
		"npc_seno_name":
			if stage == 17:
				carry_dm = true
				lines = [
					"Bram mengirimmu kemari? Kalau begitu kabut di selatan sudah terlalu dekat untuk pura-pura tak kulihat. Masuklah ke Arsip, {player}. Rak yang kamu cari sudah kubuka.",
				]
		"npc_guild_baskara_name":
			if stage == 17:
				carry_dm = true
				lines = [
					"Raka pernah cerita soal pendatang hanyut yang ikut menyerbu sarang Kapten Bandit bersamanya. Kalau urusanmu di Akademi beres, papan Balai Pemburu selalu butuh tangan yang tidak gemetar, {player}.",
				]
		"npc_acad_guru":
			if stage == 17:
				carry_dm = true
				lines = [
					"Bram dulu pengajar paling disegani di Akademi sebelum mengasingkan diri. Masuklah ke Ruang Arsip di utara kampus, {player}.",
				]
	if lines.is_empty():
		return {}
	var formatted: Array[String] = []
	for ln: String in lines:
		formatted.append(format_text(ln, player_name))
	return {
		"speaker_key": npc_name_key,
		"lines": formatted,
		"carry_dm": carry_dm,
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
	for k2: Variant in WorldLayout.LEGACY_REGIONS.keys():
		valid_regions[k2 as StringName] = true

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

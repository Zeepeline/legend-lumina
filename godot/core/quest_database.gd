class_name QuestDatabase
extends RefCounted

const QUESTS: Array[Dictionary] = [
	{
		"id": &"q_forest_bandits",
		"name_key": "q_forest_bandits",
		"desc_key": "q_forest_bandits_desc",
		"kind": "flag_any",
		"keys": ["boss_slaver_captain"],
		"reward_gold": 80,
		"reward_exp": 60,
		"reward_items": {&"potion": 1},
		"category": &"bounty",
		"giver_npc": "npc_hunter_name",
		"board_ids": [&"board_village"],
		"offer_lines": [
			"Jejak roda gerobak Bandit Penjarah mengarah masuk ke Hutan Dalam. Kalau markas mereka dibiarkan utuh, jalur selatan desa dan kafilah pangan tidak akan pernah tenang.",
			"Aku bisa menahan pengintai luar di pinggir rimba sementara kamu menyergap Kapten Bandit di dalam. Siap berangkat?",
		],
		"progress_lines": [
			"Jejak Kapten Bandit masih mengarah ke relung Hutan Dalam di selatan. Pastikan ramuanmu cukup sebelum masuk terlalu jauh.",
		],
		"turnin_lines": [
			"Jalur hutan selatan akhirnya bisa dilalui lagi tanpa rasa waswas. Kerja sama kita hari ini menyelamatkan banyak warga.",
			"Ambillah upah dan ramuan ini. Simpan juga surat kontrak makelar yang kamu temukan itu, Tetua Bram perlu melihat lambangnya.",
		],
		"lore_note": "Benang Merah Rantai Kristal - Komplotan Bandit Penjarah ini bukan sekadar perampok lumbung, melainkan tangan kotor makelar jalur selatan yang memburu serpihan kristal dari tambang tua.",
	},
	{
		"id": &"q_stone_cave",
		"name_key": "q_stone_cave",
		"desc_key": "q_stone_cave_desc",
		"kind": "flag_any",
		"keys": ["boss_golemk"],
		"reward_gold": 110,
		"reward_exp": 85,
		"reward_items": {&"ore": 2},
		"category": &"bounty",
		"giver_npc": "npc_smith_name",
		"board_ids": [&"board_village", &"board_city"],
		"offer_lines": [
			"Sudah sepekan para penambang bijih di timur laut Padang Angin mundur dari mulut Gua Batu. Katanya penambang liar terus mencongkel urat kristal di dalam sampai Golem Purba penjaga lorong ikut mengamuk.",
			"Kalau kamu bisa masuk ke relung dalam dan menenangkan Golem Purba itu supaya jalur bijih terbuka lagi, aku siapkan upah serta bijih besi pilihanku.",
		],
		"progress_lines": [
			"Golem Purba menjaga ruang terdalam Gua Batu. Perhatikan sela ayunan batunya, jangan paksakan menyerang saat ia menghantam tanah.",
		],
		"turnin_lines": [
			"Getaran dari arah Gua Batu sudah jauh mereda, penambang akhirnya berani mendekat lagi. Senjatamu memang tidak sia-sia aku tempa.",
			"Ini upahmu dan dua bijih besi terbaik dari bengkel. Kalau kamu menemukan ukiran lama di dinding gua itu, coba tanyakan pada Tetua Bram.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Kristal - Golem Purba di Gua Batu adalah penjaga tua peninggalan Ordo yang mengamuk setiap kali urat kristal paku segel dicongkel penambang liar.",
	},
	{
		"id": &"q_swamp_shadow",
		"name_key": "q_swamp_shadow",
		"desc_key": "q_swamp_shadow_desc",
		"kind": "flag_any",
		"keys": ["boss_witch"],
		"reward_gold": 140,
		"reward_exp": 110,
		"reward_items": {&"ether": 1},
		"category": &"bounty",
		"giver_npc": "npc_hermit_name",
		"board_ids": [&"board_city", &"board_dewan"],
		"offer_lines": [
			"Kabut pekat di Rawa Senja bukan uap air biasa. Bekas murid Akademi bernama Morgath menumpahkan sihir terlarang di sini sampai air Sungai Senja menghitam ke hilir.",
			"Aku sudah menandai pijakan tanah yang aman menuju sarangnya. Kalau kamu bersedia menghentikan Morgath di jantung rawa, aku bantu arahkan jalannya.",
		],
		"progress_lines": [
			"Morgath berdiam di bagian terdalam Rawa Senja. Bawa ramuan penawar dan jangan berdiri diam saat kabut ungunya menyebar.",
		],
		"turnin_lines": [
			"Angin rawa mulai bersih lagi, dan lumut di tepi air tidak lagi layu secepat kemarin. Terima kasih sudah mau turun tangan bersama.",
			"Ambillah koin dan Eter ini. Ingat baik-baik igauan Morgath soal suara dari bawah akar, lalu bawa kepingan lencana kuninganmu itu untuk ditelusuri lebih jauh.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Ekologi - Kabut racun Morgath di Rawa Senja merusak aliran Sungai Senja hingga muara Desa Pesisir dan berkaitan langsung dengan pengusirannya dari Akademi Cahaya.",
	},
	{
		"id": &"q_frozen_peak",
		"name_key": "q_frozen_peak",
		"desc_key": "q_frozen_peak_desc",
		"kind": "flag_any",
		"keys": ["boss_kryos"],
		"reward_gold": 200,
		"reward_exp": 160,
		"reward_items": {&"hi_potion": 2},
		"category": &"bounty",
		"giver_npc": "npc_nila_name",
		"board_ids": [&"board_city", &"board_dewan"],
		"offer_lines": [
			"Badai salju di Puncak Beku memburuk sejak getaran bawah tanah mengusik tidur Naga Es Kryos. Makhluk itu bukan buas tanpa sebab, ia cuma gelisah saat urat kristal utara ikut mendingin.",
			"Aku harus menjaga pos bawah agar longsoran tidak menutup jalur kafilah. Maukah kamu naik ke puncak untuk menenangkan Kryos?",
		],
		"progress_lines": [
			"Kryos berdiam di pelataran tertinggi Puncak Beku. Jurus api dan langkah guling yang cepat akan banyak menolong menghadapi embusan esnya.",
		],
		"turnin_lines": [
			"Langit puncak akhirnya tenang lagi, kafilah utara bisa melintas tanpa takut badai dadakan. Kerja kerasmu hari ini benar-benar membantu pos jaga kami.",
			"Ambillah imbalan dan Ramuan Besar ini untuk bekal perjalananmu selanjutnya. Relief obor di atas sana jelas bukan pahatan sembarangan.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Ekologi - Getaran bawah akar dari selatan membangunkan Naga Es Kryos di Puncak Beku, tempat relief obor kuno merekam sosok Selene bersama kunci lencana Ordo.",
	},
	{
		"id": &"q_city_lumina",
		"name_key": "q_city_lumina",
		"desc_key": "q_city_lumina_desc",
		"kind": "visited_any",
		"keys": ["res://maps/kgate.tscn", "res://maps/kpasar.tscn"],
		"reward_gold": 90,
		"reward_exp": 70,
		"reward_items": {&"potion": 1},
		"category": &"explore",
		"giver_npc": "npc_sardi",
		"board_ids": [&"board_village"],
		"offer_lines": [
			"Kalau kamu hendak ke utara, susuri Jalan Raya Lama sampai Gerbang Seribu Lentera di Kota Lumina. Di sana ada pos Kapten Bratasena, Balai Pemburu Tapak Senja, dan Distrik Pasar yang ramai.",
			"Sekali kamu tiba di Gerbang Kota atau Pasar Lumina, sempatkan melapor padaku supaya aku tahu jalur utara masih bisa ditembus pelancong.",
		],
		"progress_lines": [
			"Ikuti Jalan Raya Lama ke utara melewati persimpangan Danau Cermin hingga tiba di Gerbang Kota Lumina.",
		],
		"turnin_lines": [
			"Syukurlah kamu sampai ke Kota Lumina dengan selamat. Belakangan ini banyak gerobak barang mengeluh soal monster gelisah di sepanjang jalan raya.",
			"Ambillah bekal jalan ini untuk keliling lima distrik kota, dari Pasar sampai Akademi dan Kota Bawah.",
		],
		"lore_note": "Benang Merah Pangan & Jalur Dagang - Jalan Raya Lama menyambungkan lima desa selatan dengan Gerbang Kota Lumina, pos Kapten Bratasena, Balai Pemburu Tapak Senja, dan Distrik Pasar.",
	},
	{
		"id": &"sq_bandit_hutan",
		"name_key": "sq_bandit_hutan",
		"desc_key": "sq_bandit_hutan_desc",
		"kind": "flag_all",
		"keys": ["boss_slaver_captain", "boss_squeen"],
		"reward_gold": 150,
		"reward_exp": 120,
		"reward_items": {&"hi_potion": 1},
		"category": &"bounty",
		"giver_npc": "npc_merc",
		"board_ids": [&"board_city"],
		"offer_lines": [
			"Ada kontrak bayaran tinggi dari para pemilik gerobak jalur selatan. Dua ancaman di Hutan Dalam belum juga beres: Kapten Bandit dan Ratu Jamur.",
			"Kami kekurangan orang yang hafal medan selatan. Kalau kamu sanggup membereskan keduanya, bayarannya cair penuh tanpa potongan.",
		],
		"progress_lines": [
			"Kontrak ini baru bisa dicairkan setelah Kapten Bandit dan Ratu Jamur di Hutan Dalam sama-sama tumbang.",
		],
		"turnin_lines": [
			"Dua target berat beres tanpa bikin keributan baru di gerbang. Para kusir jalur selatan bisa bernapas lega minggu ini.",
			"Ini bayaran kontrakmu, lunas sampai keping terakhir beserta satu Ramuan Besar.",
		],
		"lore_note": "Benang Merah Rantai Kristal & Ekologi - Jalur kayu selatan lumpuh oleh dua gangguan sekaligus: markas Bandit Penjarah dan Ratu Jamur yang makin agresif di rimba terdalam.",
	},
	{
		"id": &"sq_master_skills",
		"name_key": "sq_master_skills",
		"desc_key": "sq_master_skills_desc",
		"kind": "count",
		"stat": "skill_count",
		"target": 3,
		"reward_gold": 130,
		"reward_exp": 95,
		"reward_items": {&"ether": 2},
		"category": &"explore",
		"giver_npc": "npc_acad_guru",
		"board_ids": [&"board_dewan"],
		"offer_lines": [
			"Banyak murid mengira ilmu resonansi hanya ada di rak buku Akademi Cahaya. Padahal para praktisi di Rawa Senja, Puncak Beku, dan Kota Bawah menyimpan penerapan lapangan yang sama pentingnya.",
			"Pelajari setidaknya tiga jurus dari para pengajar di penjuru benua, lalu kembali ke sini supaya aku bisa menilai kendalimu.",
		],
		"progress_lines": [
			"Temui para pengajar jurus di Rawa Senja, Puncak Beku, Kota Bawah, dan Akademi hingga kamu menguasai 3 jurus.",
		],
		"turnin_lines": [
			"Aliran tenagamu jauh lebih tenang dan terukur sekarang. Belajar langsung di lapangan memang lain rasanya daripada sekadar membaca gulungan.",
			"Terimalah upah riset kecil dan dua botol Eter ini untuk menunjang latihanmu.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Ilmu - Pengetahuan resonansi Lumina tersebar dari Akademi Cahaya hingga praktisi lapangan di Rawa Senja, Puncak Beku, dan Kota Bawah.",
	},
	# --- 6 Misi Sampingan Interaksi Lingkungan & Kota ---
	{
		"id": &"sq_panen_desa",
		"name_key": "sq_panen_desa",
		"desc_key": "sq_panen_desa_desc",
		"kind": "flag_all",
		"keys": ["env_well_used", "env_harvest_2"],
		"reward_gold": 60,
		"reward_exp": 45,
		"reward_items": {&"honey": 2},
		"category": &"errand",
		"giver_npc": "npc_farmer_name",
		"board_ids": [&"board_village"],
		"offer_lines": [
			"Kebun sedang masuk masa petik, tapi punggungku mulai kaku sejak pagi. Bisa bantu petik 2 hasil kebun atau kotak herbal, sekalian periksa apakah air sumur masih jernih?",
			"Cukup dekati petak kebun dan sumur lalu tekan [E].",
		],
		"progress_lines": [
			"Jangan lupa petik 2 hasil kebun atau herbal dan timba air di sumur dengan [E], ya.",
		],
		"turnin_lines": [
			"Syukurlah panennya segar dan air sumur masih bening. Belakangan aku agak cemas dengar kabar air di hilir sungai mulai keruh.",
			"Ini sedikit upah dan dua toples madu kebun untuk bekalmu di jalan.",
		],
		"lore_note": "Benang Merah Pangan & Ekologi - Warga Desa Lumina bergantung pada kebun samping dan sumur pusat; kejernihan air desa jadi tanda awal apakah polusi rawa merembes ke tanah.",
	},
	{
		"id": &"sq_herbal_klinik",
		"name_key": "sq_herbal_klinik",
		"desc_key": "sq_herbal_klinik_desc",
		"kind": "count",
		"stat": "env_herbs_picked",
		"target": 3,
		"reward_gold": 75,
		"reward_exp": 55,
		"reward_items": {&"potion": 2},
		"category": &"errand",
		"giver_npc": "npc_lestari",
		"board_ids": [&"board_dewan", &"board_city"],
		"offer_lines": [
			"Stok daun herbal di klinik Kota Bawah menipis sejak banyak kuli dan warga datang mengeluh demam, sementara kiriman dari Desa Rempah masih tertahan di pasar.",
			"Bisa bantu petik 3 ikat herbal segar dari kotak herbal di Distrik Permukiman, kebun Akademi, atau ladang Desa Lumina?",
		],
		"progress_lines": [
			"Periksa kotak herbal di Distrik Permukiman, kebun Akademi, atau ladang Desa Lumina sampai terkumpul 3 ikat.",
		],
		"turnin_lines": [
			"Daunnya masih segar sekali. Dengan ini aku dan Kang Jati bisa meracik obat demam cukup untuk warga lorong minggu ini.",
			"Ambillah upah ini beserta dua botol ramuan racikanku untuk berjaga-jaga di jalan.",
		],
		"lore_note": "Benang Merah Pangan & Ekologi - Klinik Kota Bawah pimpinan Guru Lestari kekurangan daun obat karena pasokan rempah dari Desa Rempah makin sering terserap makelar kota dan barak.",
	},
	{
		"id": &"sq_patroli_lentera",
		"name_key": "sq_patroli_lentera",
		"desc_key": "sq_patroli_lentera_desc",
		"kind": "count",
		"stat": "env_lanterns_tended",
		"target": 4,
		"reward_gold": 85,
		"reward_exp": 65,
		"reward_items": {&"hi_potion": 1},
		"category": &"errand",
		"giver_npc": "npc_bratasena",
		"board_ids": [&"board_city"],
		"offer_lines": [
			"Belakangan beberapa tiang lentera di dalam kota lebih cepat redup dari biasanya, sementara anak buahku sudah habis terbagi menjaga gerbang dan jalur kafilah.",
			"Bisa bantu periksa dan rawat 4 tiang lentera di penjuru Kota Lumina? Dekati tiangnya lalu tekan [E].",
		],
		"progress_lines": [
			"Periksa 4 tiang lentera jalan di Gerbang Kota, Distrik Pasar, Permukiman, atau Kota Bawah.",
		],
		"turnin_lines": [
			"Laporan diterima. Kalau lentera sektor selatan tadi redup lagi terlalu cepat, aku akan teruskan catatannya ke Kinanti di Akademi.",
			"Ini upah ronda dan satu Ramuan Besar dari persediaan pos jaga.",
		],
		"lore_note": "Benang Merah Rantai Kristal & Ilmu - Lentera jalan Kota Lumina cepat meredup beberapa bulan terakhir, membuat Garnisun Kapten Bratasena kewalahan membagi petugas ronda malam.",
	},
	{
		"id": &"sq_ikan_pasar",
		"name_key": "sq_ikan_pasar",
		"desc_key": "sq_ikan_pasar_desc",
		"kind": "count",
		"stat": "fish_count",
		"target": 2,
		"reward_gold": 95,
		"reward_exp": 70,
		"reward_items": {&"grilled_fish": 2},
		"category": &"errand",
		"giver_npc": "npc_city_merchant",
		"board_ids": [&"board_market"],
		"offer_lines": [
			"Kiriman ikan laut dari Desa Pesisir makin seret bulan ini, jadi pembeli di Pasar Lumina beralih mencari ikan segar dari Danau Cermin dan Sungai Senja.",
			"Kalau kamu sempat memancing 2 ekor ikan segar, kabari aku. Bayarannya bagus, plus kuberi dua porsi ikan bakar hangat.",
		],
		"progress_lines": [
			"Cari tepian air berpendar di Danau Cermin atau Sungai Senja untuk memancing 2 ekor ikan segar.",
		],
		"turnin_lines": [
			"Segar betul ikannya! Lapak sore ini tidak jadi kosong berkat tangkapanmu.",
			"Ini upahmu bersama dua porsi ikan bakar hangat dari tungku pasar.",
		],
		"lore_note": "Benang Merah Pangan & Ekologi - Tangkapan Desa Pesisir menyusut akibat aliran keruh dari Rawa Senja, membuat lapak Pasar Lumina mencari pasokan ikan air tawar dari Danau Cermin dan Sungai Senja.",
	},
	{
		"id": &"sq_jejak_prasasti",
		"name_key": "sq_jejak_prasasti",
		"desc_key": "sq_jejak_prasasti_desc",
		"kind": "flag_count",
		"keys": ["runestone_lake_read", "runestone_meadow_read", "runestone_road_read", "runestone_snow_read", "runestone_aurel_read"],
		"target": 2,
		"reward_gold": 120,
		"reward_exp": 100,
		"reward_items": {&"ether": 1},
		"category": &"explore",
		"giver_npc": "npc_dewan",
		"board_ids": [&"board_dewan"],
		"offer_lines": [
			"Balai Dewan bersama pihak Arsip Akademi sedang mendata ulang Prasasti Lumina Kuno di Danau Cermin, Padang Angin, Jalan Raya Lama, Puncak Beku, dan pedalaman Hutan Dalam.",
			"Kalau perjalananmu melewati batu prasasti berkilau itu, tolong baca minimal 2 prasasti lalu laporkan isinya ke meja pendataan.",
		],
		"progress_lines": [
			"Batu Prasasti Lumina berpendar biru lembut di Danau Cermin, Padang Angin, Jalan Raya Lama, Puncak Beku, dan Hutan Dalam.",
		],
		"turnin_lines": [
			"Salinan ukiran ini cocok dengan catatan tua di Balai Dewan. Kinanti di Akademi pasti ikut tertarik melihat perbandingan tahunnya.",
			"Ini imbalan pendataan dan sebotol Eter dari anggaran arsip Dewan Kota.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Ilmu - Batu Prasasti Lumina peninggalan zaman Kerajaan Aurel mencatat letak jalur segel kuno, jauh sebelum arsip istana mulai menyegel sejarahnya.",
	},
	{
		"id": &"sq_uji_gelanggang",
		"name_key": "sq_uji_gelanggang",
		"desc_key": "sq_uji_gelanggang_desc",
		"kind": "count_or_visited",
		"stat": "env_training_hits",
		"target": 3,
		"visited_keys": ["res://maps/interiors/arena.tscn"],
		"reward_gold": 100,
		"reward_exp": 85,
		"reward_items": {&"hi_potion": 1},
		"category": &"errand",
		"giver_npc": "npc_arena_master",
		"board_ids": [&"board_city", &"board_market"],
		"offer_lines": [
			"Gelanggang Kota Bawah bukan tempat pamer gaya, di sini orang menguji napas dan kuda-kuda sebelum nekat mengambil kontrak Balai Pemburu Tapak Senja.",
			"Coba latih pukulanmu pada 3 sasaran latih di halaman Garnisun, atau langsung masuk ke pintu Gelanggang di belakangku.",
		],
		"progress_lines": [
			"Latih seranganmu pada 3 sasaran latih di Garnisun Kota, atau masuk langsung ke Gelanggang Pertarungan Kota Bawah.",
		],
		"turnin_lines": [
			"Kuda-kudamu lumayan rapi, tidak asal mengayun. Ketua Baskara di Balai Pemburu pun pasti menghargai disiplin seperti ini.",
			"Ambillah upah uji ketangkasan dan satu Ramuan Besar ini. Pintu Gelanggang terbuka kapan saja kamu ingin mengasah gerak.",
		],
		"lore_note": "Benang Merah Balai Pemburu & Kota Bawah - Cap Pengawas Gelanggang Kota Bawah diakui langsung oleh Ketua Baskara di Balai Pemburu Tapak Senja sebagai bukti kesiapan fisik di lapangan.",
	},
	# --- 4 Side Quest Naratif Konflik Lokal & Penyelidikan Menuju Bab 6 ---
	{
		"id": &"sq_batas_ladang",
		"name_key": "sq_batas_ladang",
		"desc_key": "sq_batas_ladang_desc",
		"kind": "flag_all",
		"keys": ["meadow_bandits_cleared", "meadow_boundary_inspected", "meadow_darma_heard"],
		"reward_gold": 105,
		"reward_exp": 85,
		"reward_items": {&"bread_mila": 2},
		"category": &"story_side",
		"giver_npc": "npc_joko_name",
		"board_ids": [&"board_village", &"board_market"],
		"offer_lines": [
			"Pajak gandum sudah mencekik, eh bandit pengacau malah menginjak-injak ladang di Padang Angin. Tadi pagi tahu-tahu muncul patok batas baru menggeser tepi kebun keluargaku.",
			"Kabarnya Darma di sisi timur sana ditekan makelar Serikat Dagang. Bisa bantu halau 2 bandit pengacau, cek patok batas di antara ladang kami, lalu dengarkan sendiri cerita Darma?",
		],
		"progress_lines": [
			"Halau 2 bandit pengacau di Padang Angin, periksa Patok Batas Ladang di timur kincir, lalu ajak Darma bicara agar masalah ini tuntas secara adil.",
		],
		"turnin_lines": [
			"Jadi Darma juga dipaksa makelar Serikat Dagang, dan ia mau merundingkan ulang batasnya secara baik-baik?",
			"Syukurlah kita tidak jadi ribut antarpetani. Bu Prapti di Desa Pertanian pasti lega mendengarnya. Ambillah upah dan roti gandum hangat dari kincir kami.",
		],
		"lore_note": "Benang Merah Pangan & Pajak - Tekanan harga dari makelar Serikat Dagang dan gangguan bandit membuat para petani Padang Angin dan Lumbung Barat nyaris beradu batas demi bertahan hidup.",
	},
	{
		"id": &"sq_dapur_bawah",
		"name_key": "sq_dapur_bawah",
		"desc_key": "sq_dapur_bawah_desc",
		"kind": "flag_all",
		"keys": ["supply_road_recovered", "supply_delivered_lestari"],
		"reward_gold": 110,
		"reward_exp": 90,
		"reward_items": {&"hi_potion": 1, &"bread_mila": 1},
		"category": &"story_side",
		"giver_npc": "npc_wati_name",
		"board_ids": [&"board_city", &"board_market"],
		"offer_lines": [
			"Kami dengar Dapur Umum Guru Lestari di Kota Bawah mulai kehabisan tepung sejak gerobak pangan dari Padang Angin dan Desa Pertanian sering dicegat di Jalan Raya Lama.",
			"Satu gerobak karung gandum kami tertinggal di pos tengah Jalan Raya Lama. Tolong ambil karung itu dan antarkan langsung ke Guru Lestari di Kota Bawah.",
		],
		"progress_lines": [
			"Ambil karung pasokan Padang Angin di tengah Jalan Raya Lama dekat persinggahan kusir, lalu serahkan pada Guru Lestari di Kota Bawah.",
		],
		"turnin_lines": [
			"Karung gandumnya benar-benar sampai ke tangan Guru Lestari? Syukurlah warga Kota Bawah bisa makan hangat malam ini.",
			"Ini upah jalan dan bekal dari petani Padang Angin. Semoga ronda Kapten Bratasena bisa membuat Jalan Raya Lama tenang kembali.",
		],
		"lore_note": "Benang Merah Pangan & Pajak - Di tengah penimbunan gudang pasar dan tarikan ransum istana, Dapur Umum Guru Lestari di Kota Bawah bertahan dari kiriman petani Padang Angin dan Desa Pertanian.",
	},
	{
		"id": &"sq_air_sungai_senja",
		"name_key": "sq_air_sungai_senja",
		"desc_key": "sq_air_sungai_senja_desc",
		"kind": "flag_all",
		"keys": ["boss_witch", "river_water_checked"],
		"reward_gold": 125,
		"reward_exp": 100,
		"reward_items": {&"grilled_fish": 2, &"ether": 1},
		"category": &"story_side",
		"giver_npc": "npc_teguh_name",
		"board_ids": [&"board_village", &"board_dewan"],
		"offer_lines": [
			"Lihat warna arus Sungai Senja minggu ini. Airnya keruh dan berbau besi busuk dari arah Rawa Senja, sampai nelayan hilir dekat Desa Pesisir ikut mengeluh ikan pada minggir.",
			"Selama Morgath masih meracuni Rawa Senja, sungai ini tidak akan pulih. Kalau kamu berhasil menghentikan Morgath lalu mengecek kejernihan air di tepian sini, kabari aku.",
		],
		"progress_lines": [
			"Hentikan Morgath di Rawa Senja, lalu periksa kembali kejernihan air di tepian Sungai Senja dekat jembatan tengah.",
		],
		"turnin_lines": [
			"Lihat sendiri kilau airnya sekarang, ikan kecil sudah berani berenang kembali ke hilir. Nahkoda Pandu di Desa Pesisir pasti ikut lega menerima kabar ini.",
			"Ambillah imbalan, ikan bakar hangat, dan Eter ini. Terima kasih sudah membantu menyelamatkan air sungai kami.",
		],
		"lore_note": "Benang Merah Ekologi - Aliran Sungai Senja menyambungkan hulu Rawa Senja dengan teluk Desa Pesisir; menghentikan racun Morgath memulihkan air sungai sekaligus tangkapan nelayan.",
	},
	{
		"id": &"sq_jejak_serikat",
		"name_key": "sq_jejak_serikat",
		"desc_key": "sq_jejak_serikat_desc",
		"kind": "flag_all",
		"keys": ["clue_smuggle_crate", "clue_smuggle_gate", "clue_smuggle_dewan"],
		"reward_gold": 160,
		"reward_exp": 130,
		"reward_items": {&"shard": 1, &"hi_potion": 1},
		"category": &"story_side",
		"giver_npc": "npc_bastian",
		"board_ids": [&"board_city", &"board_market", &"board_dewan"],
		"offer_lines": [
			"Pelankan suaramu sebentar. Sebagai Juru Lelang, aku hafal tiap peti yang masuk Pasar Lumina. Pekan ini ada beberapa peti berat bersegel Serikat Dagang yang lolos tanpa catatan cukai resmi.",
			"Aku curiga isinya serpihan kristal dari jalur timur. Tolong cek peti gelap di sudut timur laut pasar, cocokkan buku gerbang dengan Kapten Bratasena, lalu laporkan ke Petugas Dewan di Balai Dewan.",
		],
		"progress_lines": [
			"Kumpulkan 3 bukti penyelundupan: periksa Peti Bersegel di timur laut Pasar, cocokkan catatan dengan Kapten Bratasena di Gerbang Kota, lalu lapor ke Petugas Dewan di Distrik Permukiman.",
		],
		"turnin_lines": [
			"Dari jalur timur masuk pasar, lalu mengarah ke pelabuhan pesisir... setidaknya Balai Dewan tidak bisa lagi pura-pura tidak melihat selisih manifes ini.",
			"Ambillah upah dan satu serpihan kristal bukti ini. Catatan gerbang dan manifes itu akan berguna besar saat kita menelusuri siapa pemesan di ujung jalur timur.",
		],
		"lore_note": "Benang Merah Rantai Serpihan Kristal - Peti gelap tak terdaftar di Pasar Lumina menyingkap jalur cepat tanpa bongkar yang mengikat makelar Serikat Dagang, pos gerbang, hingga pelabuhan timur.",
	},
	{
		"id": &"sq_botol_danau",
		"name_key": "sq_botol_danau",
		"desc_key": "sq_botol_danau_desc",
		"kind": "flag_any",
		"keys": ["curio_bottle_1", "curio_bottle_2", "curio_bottle_3", "curio_bottle_4"],
		"reward_gold": 85,
		"reward_exp": 65,
		"reward_items": {&"grilled_fish": 1},
		"category": &"explore",
		"giver_npc": "npc_gun_name",
		"board_ids": [&"board_village", &"board_market"],
		"offer_lines": [
			"Arus Danau Cermin dan Sungai Senja sering membawa botol kaca bersegel lilin berisi catatan tua para pengelana dan nelayan lama.",
			"Kalau kamu memancing dengan tarikan tenang dan kailmu menyangkut satu Botol Pesan, tunjukkan padaku, ya.",
		],
		"progress_lines": [
			"Lempar kail di Danau Cermin atau tepian Sungai Senja. Tarikan tepat di zona emas memperbesar peluang mengangkat Botol Pesan.",
		],
		"turnin_lines": [
			"Wah, segel lilinnya masih utuh! Catatan tua begini sayang kalau dibiarkan tenggelam, cocok dipajang di rak koleksi rumahmu.",
			"Ini upah kecil dan sepotong ikan bakar hangat hasil tangkapanku pagi tadi.",
		],
		"lore_note": "Benang Merah Rahasia Segel & Sejarah - Arus Danau Cermin dan Sungai Senja kerap menghanyutkan botol bersegel lilin berisi catatan pengelana tentang perubahan cuaca dan reruntuhan tua.",
	},
	{
		"id": &"sq_retakan_gua",
		"name_key": "sq_retakan_gua",
		"desc_key": "sq_retakan_gua_desc",
		"kind": "flag_any",
		"keys": ["cave_cracked_wall_broken"],
		"reward_gold": 95,
		"reward_exp": 75,
		"reward_items": {&"ore": 2},
		"category": &"explore",
		"giver_npc": "npc_smith_name",
		"board_ids": [&"board_village"],
		"offer_lines": [
			"Penambang tua dulu pernah cerita ada bongkah batu retak berpendar di sisi barat ruang tengah Gua Batu yang menutup ceruk simpanan bijih lama.",
			"Kalau kamu sempat menebas batu retak itu sampai terbuka dan memeriksa isinya, aku beri tambahan bijih besi untuk bengkelmu.",
		],
		"progress_lines": [
			"Cari batu retak berpendar biru-emas di sisi barat ruang tengah Gua Batu, lalu tebas dua kali sampai runtuh.",
		],
		"turnin_lines": [
			"Jadi cerita ceruk penambang lama itu bukan omong kosong! Senjatamu memang kuat menembus batu tua.",
			"Ini upah emas dan dua bijih besi pilihan untuk tempaanmu berikutnya.",
		],
		"lore_note": "Benang Merah Tambang Tua - Lorong samping Gua Batu menyimpan ceruk simpanan penambang zaman dulu yang tertutup runtuhan batu retak.",
	},
]

const ACHIEVEMENTS: Array[Dictionary] = [
	{
		"id": &"ach_kills_10",
		"name_key": "ach_kills_10",
		"desc_key": "ach_kills_10_desc",
		"kind": "count",
		"stat": "kill_count",
		"target": 10,
	},
	{
		"id": &"ach_kills_50",
		"name_key": "ach_kills_50",
		"desc_key": "ach_kills_50_desc",
		"kind": "count",
		"stat": "kill_count",
		"target": 50,
	},
	{
		"id": &"ach_explore_8",
		"name_key": "ach_explore_8",
		"desc_key": "ach_explore_8_desc",
		"kind": "count",
		"stat": "visited_count",
		"target": 8,
	},
	{
		"id": &"ach_boss_3",
		"name_key": "ach_boss_3",
		"desc_key": "ach_boss_3_desc",
		"kind": "count",
		"stat": "boss_count",
		"target": 3,
	},
	{
		"id": &"ach_craft_3",
		"name_key": "ach_craft_3",
		"desc_key": "ach_craft_3_desc",
		"kind": "count",
		"stat": "craft_count",
		"target": 3,
	},
	{
		"id": &"ach_city_all",
		"name_key": "ach_city_all",
		"desc_key": "ach_city_all_desc",
		"kind": "visited_all",
		"keys": [
			"res://maps/kgate.tscn",
			"res://maps/kpasar.tscn",
			"res://maps/kpermukiman.tscn",
			"res://maps/kakademi.tscn",
			"res://maps/kbawah.tscn",
		],
	},
]


static func get_quest(id: StringName) -> Dictionary:
	for q: Dictionary in QUESTS:
		if (q["id"] as StringName) == id:
			return q
	return {}


static func lore_note_for(quest_id: StringName) -> String:
	var q: Dictionary = get_quest(quest_id)
	return str(q.get("lore_note", ""))


## Nama penanda sebelum data bos diselaraskan dengan jurnal.
const LEGACY_BOSS_FLAGS: Dictionary = {
	"boss_slaver_captain": ["boss_gchief", "boss_gking", "mb_goblin", "boss_goblin_king"],
}

## Misi buruan Kapten Bandit yang baru masuk akal setelah Malam Badai Bab 1B (story_stage >= 9),
## namun tetap terbuka di mode sandbox (story_stage == 0).
const BANDIT_CAPTAIN_QUEST_IDS: Array[StringName] = [
	&"q_forest_bandits",
	&"sq_bandit_hutan",
]


static func _effective_story_stage(explicit_stage: int = -1) -> int:
	if explicit_stage >= 0:
		return explicit_stage
	if GameStateStore.ref != null:
		return GameStateStore.ref.story_stage
	return 0


static func is_quest_unlocked_for_story(quest_id: StringName, story_stage: int) -> bool:
	if story_stage > 0 and story_stage < 9 and BANDIT_CAPTAIN_QUEST_IDS.has(quest_id):
		return false
	return true


static func _has_flag(flags: Dictionary, key: String) -> bool:
	if bool(flags.get(key, false)):
		return true
	var legacy_keys: Array = LEGACY_BOSS_FLAGS.get(key, []) as Array
	for legacy_key: Variant in legacy_keys:
		if bool(flags.get(str(legacy_key), false)):
			return true
	return false


static func _canonical_boss_flag(flag_key: String) -> String:
	for canon: Variant in LEGACY_BOSS_FLAGS.keys():
		var aliases: Array = LEGACY_BOSS_FLAGS[canon] as Array
		for alias: Variant in aliases:
			if str(alias) == flag_key:
				return str(canon)
	return flag_key


static func _stat_value(stat: String, snapshot: Dictionary) -> int:
	var flags: Dictionary = snapshot.get("flags", {}) as Dictionary
	var visited: Array = snapshot.get("visited_maps", []) as Array
	var skills: Array = snapshot.get("learned_skills", []) as Array
	if stat == "skill_count":
		var uniq_skills: Dictionary = {}
		for sk: Variant in skills:
			var s_str: String = str(sk).strip_edges()
			if not s_str.is_empty():
				uniq_skills[s_str] = true
		return uniq_skills.size()
	if stat == "visited_count":
		var uniq_visited: Dictionary = {}
		for vp: Variant in visited:
			var v_str: String = str(vp).strip_edges()
			if not v_str.is_empty():
				uniq_visited[v_str] = true
		return uniq_visited.size()
	if stat == "boss_count":
		var uniq_bosses: Dictionary = {}
		for k: Variant in flags.keys():
			var ks: String = str(k)
			if (ks.begins_with("boss_") or ks.begins_with("mb_")) and bool(flags[k]):
				uniq_bosses[_canonical_boss_flag(ks)] = true
		return uniq_bosses.size()
	if snapshot.has(stat):
		return int(snapshot.get(stat, 0))
	return int(flags.get(stat, 0))


static func progress_pair(entry: Dictionary, snapshot: Dictionary) -> Vector2i:
	var kind: String = String(entry.get("kind", ""))
	var flags: Dictionary = snapshot.get("flags", {}) as Dictionary
	var visited: Array = snapshot.get("visited_maps", []) as Array
	if kind == "flag_any":
		var done_any: int = 1 if is_completed(entry, snapshot) else 0
		return Vector2i(done_any, 1)
	if kind == "flag_all":
		var keys_all: Array = entry.get("keys", []) as Array
		var done_all: int = 0
		for k: Variant in keys_all:
			if _has_flag(flags, str(k)):
				done_all += 1
		return Vector2i(done_all, maxi(1, keys_all.size()))
	if kind == "flag_count":
		var keys_cnt: Array = entry.get("keys", []) as Array
		var target_fc: int = maxi(1, int(entry.get("target", 1)))
		var done_fc: int = 0
		for k: Variant in keys_cnt:
			if _has_flag(flags, str(k)):
				done_fc += 1
		return Vector2i(mini(done_fc, target_fc), target_fc)
	if kind == "visited_any":
		return Vector2i(1 if is_completed(entry, snapshot) else 0, 1)
	if kind == "visited_all":
		var keys_va: Array = entry.get("keys", []) as Array
		var done_va: int = 0
		for k: Variant in keys_va:
			if visited.has(str(k)):
				done_va += 1
		return Vector2i(done_va, maxi(1, keys_va.size()))
	if kind == "count":
		var target_c: int = maxi(1, int(entry.get("target", 1)))
		var cur_c: int = _stat_value(String(entry.get("stat", "")), snapshot)
		return Vector2i(mini(cur_c, target_c), target_c)
	if kind == "count_or_visited":
		var target_cv: int = maxi(1, int(entry.get("target", 1)))
		var vkeys: Array = entry.get("visited_keys", []) as Array
		for vk: Variant in vkeys:
			if visited.has(str(vk)):
				return Vector2i(target_cv, target_cv)
		var cur_cv: int = _stat_value(String(entry.get("stat", "")), snapshot)
		return Vector2i(mini(cur_cv, target_cv), target_cv)
	return Vector2i(0, 1)


static func progress_text(entry: Dictionary, snapshot: Dictionary) -> String:
	var pair: Vector2i = progress_pair(entry, snapshot)
	if pair.y <= 1:
		return "Selesai" if pair.x >= pair.y else "Belum"
	return "%d/%d" % [pair.x, pair.y]


static func is_completed(entry: Dictionary, snapshot: Dictionary) -> bool:
	var kind: String = String(entry.get("kind", ""))
	var flags: Dictionary = snapshot.get("flags", {}) as Dictionary
	var visited: Array = snapshot.get("visited_maps", []) as Array

	if kind == "flag_any":
		var keys: Array = entry.get("keys", []) as Array
		for k: Variant in keys:
			if _has_flag(flags, str(k)):
				return true
		return false
	if kind == "flag_all":
		var keys: Array = entry.get("keys", []) as Array
		for k: Variant in keys:
			if not _has_flag(flags, str(k)):
				return false
		return true
	if kind == "flag_count":
		var keys_fc: Array = entry.get("keys", []) as Array
		var target_fc: int = maxi(1, int(entry.get("target", 1)))
		var hits: int = 0
		for k: Variant in keys_fc:
			if _has_flag(flags, str(k)):
				hits += 1
		return hits >= target_fc
	if kind == "visited_any":
		var keys: Array = entry.get("keys", []) as Array
		for k: Variant in keys:
			if visited.has(str(k)):
				return true
		return false
	if kind == "visited_all":
		var keys: Array = entry.get("keys", []) as Array
		for k: Variant in keys:
			if not visited.has(str(k)):
				return false
		return true
	if kind == "count":
		var target: int = int(entry.get("target", 1))
		return _stat_value(String(entry.get("stat", "")), snapshot) >= target
	if kind == "count_or_visited":
		var vkeys: Array = entry.get("visited_keys", []) as Array
		for vk: Variant in vkeys:
			if visited.has(str(vk)):
				return true
		var target_cv: int = int(entry.get("target", 1))
		return _stat_value(String(entry.get("stat", "")), snapshot) >= target_cv
	return false


static func quests_for_giver(
	npc_key: String,
	snapshot: Dictionary,
	accepted: Array[StringName],
	claimed: Array[StringName],
	story_stage: int = -1
) -> Dictionary:
	var ready_list: Array[Dictionary] = []
	var available_list: Array[Dictionary] = []
	var active_list: Array[Dictionary] = []
	if npc_key.is_empty():
		return {"ready": ready_list, "available": available_list, "active": active_list}
	var eff_stage: int = _effective_story_stage(story_stage)
	for q: Dictionary in QUESTS:
		if String(q.get("giver_npc", "")) != npc_key:
			continue
		var qid: StringName = q["id"] as StringName
		if claimed.has(qid) or not is_quest_unlocked_for_story(qid, eff_stage):
			continue
		var is_acc: bool = accepted.has(qid)
		var is_done: bool = is_completed(q, snapshot)
		if is_acc and is_done:
			ready_list.append(q)
		elif is_acc:
			active_list.append(q)
		elif not is_done:
			available_list.append(q)
		else:
			# Pemain sudah menyelesaikan target secara organik sebelum melapor - siap diserahkan!
			ready_list.append(q)
	return {"ready": ready_list, "available": available_list, "active": active_list}


static func has_board_quests(board_id: StringName) -> bool:
	for q: Dictionary in QUESTS:
		var boards: Array = q.get("board_ids", []) as Array
		if boards.has(board_id):
			return true
	return false


static func quests_for_board(
	board_id: StringName,
	snapshot: Dictionary,
	accepted: Array[StringName],
	claimed: Array[StringName],
	story_stage: int = -1
) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var eff_stage: int = _effective_story_stage(story_stage)
	for q: Dictionary in QUESTS:
		var boards: Array = q.get("board_ids", []) as Array
		if not boards.has(board_id):
			continue
		var qid: StringName = q["id"] as StringName
		if not is_quest_unlocked_for_story(qid, eff_stage):
			continue
		var status: String = "available"
		if claimed.has(qid):
			status = "claimed"
		elif is_completed(q, snapshot):
			status = "ready"
		elif accepted.has(qid):
			status = "active"
		out.append({
			"quest": q,
			"status": status,
			"progress": progress_text(q, snapshot),
		})
	return out


static func active_quest_for(
	snapshot: Dictionary,
	claimed: Array[StringName],
	story_stage: int = 0,
	accepted: Array[StringName] = []
) -> Dictionary:
	if story_stage in [1, 2, 3]:
		return {}
	# 1) Jika pemain sudah menerima misi secara eksplisit, utamakan misi yang diterima (siap klaim lebih dulu)
	if not accepted.is_empty():
		var acc_claimable: Dictionary = {}
		var acc_active: Dictionary = {}
		for q: Dictionary in QUESTS:
			var qid: StringName = q["id"] as StringName
			if claimed.has(qid) or not accepted.has(qid) or not is_quest_unlocked_for_story(qid, story_stage):
				continue
			if is_completed(q, snapshot):
				if acc_claimable.is_empty():
					acc_claimable = q
			elif acc_active.is_empty():
				acc_active = q
		if not acc_claimable.is_empty():
			return acc_claimable
		if not acc_active.is_empty():
			return acc_active

	# 2) Fallback kompatibel: misi yang selesai atau misi terbuka pertama
	var claimable_entry: Dictionary = {}
	var active_entry: Dictionary = {}
	var early_errand_entry: Dictionary = {}
	for q: Dictionary in QUESTS:
		var qid: StringName = q["id"] as StringName
		if claimed.has(qid) or not is_quest_unlocked_for_story(qid, story_stage):
			continue
		if is_completed(q, snapshot):
			if claimable_entry.is_empty():
				claimable_entry = q
		else:
			if active_entry.is_empty():
				active_entry = q
			if story_stage > 0 and story_stage < 9 and early_errand_entry.is_empty():
				if (q.get("category", &"") as StringName) == &"errand":
					early_errand_entry = q
	if not claimable_entry.is_empty():
		return claimable_entry
	if not early_errand_entry.is_empty():
		return early_errand_entry
	return active_entry


static func target_regions_for_quest(quest_id: StringName, snapshot: Dictionary = {}) -> Array[StringName]:
	match quest_id:
		&"q_forest_bandits":
			return [&"deepwood"]
		&"q_stone_cave":
			return [&"cave"]
		&"q_swamp_shadow":
			return [&"swamp"]
		&"q_frozen_peak":
			return [&"snow"]
		&"q_city_lumina":
			return [&"kgate", &"kpasar"]
		&"sq_bandit_hutan":
			return [&"deepwood"]
		&"sq_master_skills":
			var learned: Array = snapshot.get("learned_skills", []) as Array
			var targets: Array[StringName] = []
			var pairs: Array[Array] = [
				[&"venom", &"swamp"],
				[&"nova", &"snow"],
				[&"heal", &"kbawah"],
				[&"holy", &"kakademi"],
			]
			for pair: Array in pairs:
				var sk: StringName = pair[0] as StringName
				if not learned.has(sk) and not learned.has(String(sk)):
					targets.append(pair[1] as StringName)
			return targets
		&"sq_panen_desa":
			return [&"village"]
		&"sq_herbal_klinik":
			return [&"kpermukiman", &"kakademi", &"village"]
		&"sq_patroli_lentera":
			return [&"kgate", &"kpasar", &"kpermukiman", &"kbawah"]
		&"sq_ikan_pasar":
			return [&"lake", &"river", &"desa_pesisir"]
		&"sq_jejak_prasasti":
			var fl: Dictionary = snapshot.get("flags", {}) as Dictionary
			var r_targets: Array[StringName] = []
			var r_pairs: Array[Array] = [
				["runestone_lake_read", &"lake"],
				["runestone_meadow_read", &"meadow"],
				["runestone_road_read", &"road"],
				["runestone_snow_read", &"snow"],
				["runestone_aurel_read", &"deepwood"],
			]
			for rp: Array in r_pairs:
				if not bool(fl.get(str(rp[0]), false)):
					r_targets.append(rp[1] as StringName)
			return r_targets if not r_targets.is_empty() else [&"lake", &"meadow"]
		&"sq_uji_gelanggang":
			return [&"kgate", &"kbawah"]
		&"sq_batas_ladang":
			return [&"meadow"]
		&"sq_dapur_bawah":
			var fl_d: Dictionary = snapshot.get("flags", {}) as Dictionary
			if not bool(fl_d.get("supply_road_recovered", false)):
				return [&"road"]
			if not bool(fl_d.get("supply_delivered_lestari", false)):
				return [&"kbawah"]
			return [&"meadow"]
		&"sq_air_sungai_senja":
			var fl_r: Dictionary = snapshot.get("flags", {}) as Dictionary
			if not bool(fl_r.get("boss_witch", false)):
				return [&"swamp"]
			return [&"river"]
		&"sq_jejak_serikat":
			var fl_s: Dictionary = snapshot.get("flags", {}) as Dictionary
			if not bool(fl_s.get("clue_smuggle_crate", false)):
				return [&"kpasar"]
			if not bool(fl_s.get("clue_smuggle_gate", false)):
				return [&"kgate"]
			if not bool(fl_s.get("clue_smuggle_dewan", false)):
				return [&"kpermukiman"]
			return [&"kpasar"]
		&"sq_botol_danau":
			return [&"lake", &"river"]
		&"sq_retakan_gua":
			return [&"cave"]
		_:
			return []


## Mengelompokkan misi berdasarkan lapisan Jurnal 3 Lapis (R-06b): "non_boss" vs "bounty" vs "all".
static func quests_for_layer(layer: StringName, story_stage: int = -1) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var eff_stage: int = _effective_story_stage(story_stage)
	for q: Dictionary in QUESTS:
		var qid: StringName = q["id"] as StringName
		if not is_quest_unlocked_for_story(qid, eff_stage):
			continue
		var cat: StringName = q.get("category", &"explore") as StringName
		if layer == &"non_boss":
			if cat != &"bounty":
				out.append(q)
		elif layer == &"bounty":
			if cat == &"bounty":
				out.append(q)
		else:
			out.append(q)
	return out


## Ringkasan progres Misteri Dunia jangka panjang (Prasasti, Botol Pesan, Rahasia Kanopi/Gua, & Koleksi).
static func mystery_tracker(gs: GameStateStore) -> Dictionary:
	var runes: int = 0
	var bottles: int = 0
	var secrets: int = 0
	var gallery_cur: int = 0
	var gallery_max: int = CollectionDatabase.ENTRIES.size()
	if gs != null:
		for rk: StringName in [&"runestone_lake_read", &"runestone_meadow_read", &"runestone_road_read", &"runestone_snow_read", &"runestone_aurel_read"]:
			if bool(gs.get_flag(rk, false)):
				runes += 1
		for bk: StringName in [&"curio_bottle_1", &"curio_bottle_2", &"curio_bottle_3", &"curio_bottle_4"]:
			if bool(gs.get_flag(bk, false)):
				bottles += 1
		if bool(gs.get_flag(&"forest_canopy_secret", false)):
			secrets += 1
		if bool(gs.get_flag(&"deepwood_canopy_secret", false)):
			secrets += 1
		if bool(gs.get_flag(&"cave_cracked_wall_broken", false)) or bool(gs.get_flag(&"cave_cracked_secret", false)):
			secrets += 1
		var c: Dictionary = CollectionDatabase.counts_by_category(gs)
		gallery_cur = int(c["total"])
	return {
		"runes": runes,
		"runes_max": 5,
		"bottles": bottles,
		"bottles_max": 4,
		"secrets": secrets,
		"secrets_max": 3,
		"gallery": gallery_cur,
		"gallery_max": gallery_max,
	}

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
			"Pemburu lain melihat jejak gerombolan bandit di Hutan Dalam. Kalau dibiarkan, jalur selatan desa tak akan aman.",
			"Maukah kau mencari markas mereka dan menumbangkan Kapten Bandit?",
		],
		"progress_lines": [
			"Jejak Kapten Bandit mengarah jauh ke Hutan Dalam di selatan. Siapkan ramuan sebelum masuk terlalu dalam.",
		],
		"turnin_lines": [
			"Kerja luar biasa! Hutan selatan akhirnya bisa bernapas lega berkat keberanianmu.",
			"Terimalah imbalan ini — warga desa dan para pemburu berhutang budi padamu.",
		],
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
			"Gema berat dari Gua Batu timur laut Padang Angin membuat para penambang enggan mendekat.",
			"Jika kau sanggup menundukkan Golem Kristal di dalamnya, aku akan memberimu upah dan bijih besi terbaik.",
		],
		"progress_lines": [
			"Golem Kristal bersembunyi di relung terdalam Gua Batu. Jaga stamina untuk menghindari hempasan batunya!",
		],
		"turnin_lines": [
			"Gema Gua Batu benar-benar reda! Senjatamu memang tak sia-sia ditempa.",
			"Ini upahmu beserta bijih pilihan dari bengkelku.",
		],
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
			"Kabut beracun di Rawa Senja kian pekat sejak Penyihir Morgath menanamkan sihir gelapnya di sana.",
			"Bersediakah kau menembus rawa dan mematahkan cengkeraman Morgath?",
		],
		"progress_lines": [
			"Penyihir Morgath berdiam di jantung Rawa Senja. Bawa ramuan penawar dan waspadai serangannya dari jarak jauh.",
		],
		"turnin_lines": [
			"Udara rawa terasa jauh lebih ringan kini. Kau telah menjaga keseimbangan alam selatan.",
			"Terimalah emas dan Ramuan Mana ini untuk perjalananmu berikutnya.",
		],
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
			"Badai salju di Puncak Beku tak lagi wajar. Naga Es Kryos terus mengamuk di dataran tinggi utara.",
			"Hanya petarung berpengalaman yang sanggup menenangkannya. Maukah kau menerima tugas berat ini?",
		],
		"progress_lines": [
			"Naga Es Kryos bersarang di ketinggian Puncak Beku. Api dan kelincahan berguling akan sangat membantu.",
		],
		"turnin_lines": [
			"Badai di puncak akhirnya mereda! Nama dan keberanianmu akan dikenang para penjaga utara.",
			"Terimalah imbalan kehormatan ini, petualang.",
		],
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
			"Jalan Raya Lama di utara membawa pengelana langsung ke Gerbang Seribu Lentera — Kota Lumina!",
			"Datanglah ke Gerbang Kota atau Pasar Lumina dan lapor padaku jika sudah tiba di sana.",
		],
		"progress_lines": [
			"Susuri Jalan Raya Lama ke utara melewati Danau Cermin untuk mencapai Gerbang Kota Lumina.",
		],
		"turnin_lines": [
			"Selamat datang di Kota Lumina! Tak semua pendatang berhasil melewati jalan raya dengan selamat.",
			"Ambillah bekal penyambutan ini untuk menjelajahi kelima distrik kota.",
		],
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
			"Kontrak bayaran kelas atas! Dua ancaman besar masih menguasai Hutan Dalam: Kapten Bandit dan Ratu Jamur.",
			"Tumbangkan keduanya dan aku jamin bayarannya sepadan dengan risikomu.",
		],
		"progress_lines": [
			"Pastikan baik Kapten Bandit maupun Ratu Jamur di Hutan Dalam sudah tumbang sebelum menagih kontrak ini.",
		],
		"turnin_lines": [
			"Dua target besar sekaligus tumbang bersih! Kalau kau mau bergabung dengan barak bayaran, pintuku selalu terbuka.",
			"Ini bayaran kontrakmu — lunas sampai keping terakhir!",
		],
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
			"Seni sihir Lumina tersebar di tangan para guru di Rawa Senja, Puncak Beku, Distrik Bawah, dan Akademi ini.",
			"Pelajarilah sekurang-kurangnya tiga jurus sihir dan kembalilah padaku sebagai bukti ketekunanmu.",
		],
		"progress_lines": [
			"Temui para guru jurus di penjuru benua hingga kau menguasai 3 jurus sihir.",
		],
		"turnin_lines": [
			"Mengagumkan! Aliran mana di sekelilingmu kini terasa jauh lebih matang dan seimbang.",
			"Terimalah bekal dari Akademi Cahaya ini untuk mengasah jurusmu lebih tinggi lagi.",
		],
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
			"Kebun sedang lebat-lebatnya, tapi punggungku mulai pegal! Bisa bantu petik 2 hasil kebun atau kotak herbal, lalu periksa kesegaran air di sumur?",
			"Cukup dekati petak kebun dan sumur kota lalu tekan [E].",
		],
		"progress_lines": [
			"Jangan lupa petik 2 tanaman/herbal dan coba timba air segar di sumur dengan [E] ya!",
		],
		"turnin_lines": [
			"Wah, hasil panennya segar dan air sumur masih jernih! Terima kasih banyak sudah membantu orang tua ini.",
			"Bawalah emas kecil dan madu hasil kebun ini untuk bekal jalanmu.",
		],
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
			"Stok daun herbal untuk ramuan penyembuh di klinik mulai menipis karena banyak pekerja yang kelelahan.",
			"Tolong petikkan 3 ikat herbal segar dari kotak herbal di Klinik Timur, kebun Akademi, atau ladang Desa Lumina.",
		],
		"progress_lines": [
			"Periksa kotak herbal di Distrik Permukiman, kebun Akademi, atau ladang Desa Lumina hingga terkumpul 3 petikan.",
		],
		"turnin_lines": [
			"Aroma daunnya masih begitu segar! Ramuan ini akan menolong banyak warga distrik bawah.",
			"Terimalah imbalan dan dua botol ramuan racikanku sebagai tanda terima kasih.",
		],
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
			"Pasukan garnisun sedang sibuk menjaga gerbang dan jalur selatan, sementara beberapa lentera jalan kota perlu diperiksa sumbunya.",
			"Maukah kau merawat 4 tiang lentera di penjuru Kota Lumina? Dekati tiang lentera lalu tekan [E].",
		],
		"progress_lines": [
			"Periksa dan rawat 4 lentera jalan di Gerbang Kota, Pasar, Permukiman, atau Distrik Bawah.",
		],
		"turnin_lines": [
			"Laporan diterima! Jalanan Kota Lumina akan tetap terang benderang hingga malam larut berkat bantuanmu.",
			"Hormat garnisun — ini upah patroli dan satu Ramuan Besar untuk perbekalanmu.",
		],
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
			"Pembeli di Pasar Lumina sedang ramai mencari ikan segar dari Danau Cermin dan Sungai Senja!",
			"Kalau kau berhasil memancing 2 ekor ikan, kabari aku — bayarannya tinggi dan kuberi bonus ikan bakar!",
		],
		"progress_lines": [
			"Cari tepian air berpendar di Danau Cermin atau Sungai Senja untuk memancing 2 ikan segar.",
		],
		"turnin_lines": [
			"Tangkapan yang mantap! Langsung laris manis di lapak pasar sore ini.",
			"Ini bayaranmu dan dua porsi ikan bakar hangat hasil olahan pasar!",
		],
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
			"Dewan Kota dan Ruang Arsip sedang mendata ulang Prasasti Lumina Kuno yang tersebar di Danau Cermin, Padang Angin, Jalan Raya Lama, dan Puncak Beku.",
			"Temukan serta baca minimal 2 batu prasasti berkilau itu lalu laporkan temuanmu padaku.",
		],
		"progress_lines": [
			"Batu Prasasti Lumina berpendar biru lembut di Danau Cermin, Padang Angin, Jalan Raya Lama, dan Puncak Beku.",
		],
		"turnin_lines": [
			"Catatan ukiran kuno ini sangat berharga bagi arsip sejarah Kota Lumina!",
			"Atas nama Dewan Kota, terimalah penghargaan emas dan Ramuan Mana ini.",
		],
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
			"Gelanggang Pertarungan Distrik Bawah selalu mencari petarung baru yang tajam gerakannya!",
			"Uji dulu kelincahanmu pada 3 boneka atau sasaran latih di Garnisun/Halaman Latih, atau langsung masuki pintu Gelanggang di belakangku!",
		],
		"progress_lines": [
			"Latih seranganmu pada 3 boneka/sasaran latih di Garnisun Kota, atau masuki Gelanggang Pertarungan Distrik Bawah.",
		],
		"turnin_lines": [
			"Ha! Kuda-kuda yang mantap! Kau memang punya bakat petarung sejati.",
			"Ambillah hadiah ujian ini — pintu Gelanggang selalu terbuka kapan pun kau ingin mengasah diri!",
		],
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
			"Angin kincir memang kencang, tapi hatiku sedang panas! Bandit pengacau merusak gandum di padang, lalu pagi tadi tahu-tahu muncul patok batas baru menggeser ladang keluargaku.",
			"Katanya Darma, petani pendatang di sisi timur sana, dibantu utusan Serikat Dagang. Maukah kau halau 2 bandit pengacau, periksa patok batas di antara ladang kami, dan dengarkan sendiri penjelasan Darma?",
		],
		"progress_lines": [
			"Halau 2 bandit pengacau di Padang Angin, periksa Patok Batas Ladang di timur kincir, lalu ajak Darma bicara agar masalah ini selesai adil.",
		],
		"turnin_lines": [
			"Jadi Darma pun sebenarnya tertekan oleh utusan Serikat Dagang Simpang Rantau, dan ia bersedia membagi batas dengan adil?",
			"Syukurlah... bandit pengacau juga sudah berkurang. Terima kasih sudah menengahi sebelum kami bertengkar! Bawalah upah dan roti gandum hangat dari kincir kami.",
		],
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
			"Kami dengar Dapur Umum Guru Lestari di Kota Bawah mulai kehabisan tepung dan gandum sejak pengiriman dari Padang Angin sering dicegat di Jalan Raya Lama.",
			"Satu gerobak karung gandum kami tertinggal di pos tengah Jalan Raya Lama. Tolong ambil karung pasokan itu dan antarkan langsung kepada Guru Lestari di Kota Bawah!",
		],
		"progress_lines": [
			"Periksa karung pasokan Desa Kincir di tengah Jalan Raya Lama (dekat persinggahan kusir), lalu serahkan kepada Guru Lestari di Kota Bawah.",
		],
		"turnin_lines": [
			"Pasokan gandumnya benar-benar sampai ke tangan Guru Lestari? Syukurlah warga Kota Bawah tidak kelaparan malam ini!",
			"Ini upah perjalanan dan bekal dari Desa Kincir — semoga Jalan Raya Lama segera kembali aman.",
		],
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
			"Coba perhatikan arus Sungai Senja akhir-akhir ini... airnya keruh berbau getah gelap dari arah Rawa Senja, dan ikan-ikan menjauh sampai nelayan hilir kesulitan melaut.",
			"Selama sihir Penyihir Morgath masih meracuni Rawa Senja, sungai ini tak akan pulih. Bila kau sanggup menumpas Morgath lalu memeriksa kejernihan air di tepian sungai sini, kabari aku!",
		],
		"progress_lines": [
			"Tumpas Penyihir Morgath di Rawa Senja, lalu periksa kembali kejernihan air di tepian Sungai Senja dekat jembatan tengah.",
		],
		"turnin_lines": [
			"Lihat kilau airnya sekarang! Ikan-ikan kecil sudah kembali berenang ke hilir—kabar ini pasti melegakan para nelayan sampai ke muara.",
			"Terimalah imbalan, ikan bakar segar, dan Ramuan Mana ini. Sungai Senja berutang besar padamu!",
		],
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
			"Pelankan suaramu... sebagai Juru Lelang, aku hafal setiap peti yang masuk Pasar Lumina. Pekan ini beberapa peti berat bersegel Serikat Dagang Simpang Rantau lolos tanpa daftar pajak resmi.",
			"Aku curiga isinya serpihan kristal dari jalur tambang timur! Periksa peti gelap di sudut timur laut pasar, konfirmasi catatan karavan ke Kapten Bratasena di Gerbang Kota, lalu laporkan ke Petugas Dewan di Balai Dewan!",
		],
		"progress_lines": [
			"Kumpulkan 3 bukti penyelundupan: periksa Peti Bersegel di sudut timur laut Pasar, tanyai Kapten Bratasena di Gerbang Kota, dan lapor ke Petugas Dewan di Distrik Permukiman.",
		],
		"turnin_lines": [
			"Lembah Besi ke Simpang Rantau, lalu menuju pelabuhan Teluk Karang... jadi Dewan Kota pun akhirnya mengeluarkan berkas penyelidikan resmi!",
			"Ambillah imbalan dan serpihan kristal bukti ini. Begitu jalur timur menuju Lembah Besi terbuka, kau sudah memegang kunci untuk membongkar seluruh jaringan mereka!",
		],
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
			"Arus Danau Cermin dan Sungai Senja kerap menghanyutkan botol kaca bersegel lilin berisi catatan tua para pengelana!",
			"Cobalah memancing dengan tarikan tenang sampai kailmu menyangkut satu Botol Pesan Lore, lalu tunjukkan padaku.",
		],
		"progress_lines": [
			"Lempar kail di Danau Cermin atau tepian Sungai Senja. Tarikan tepat di zona emas memperbesar peluang menemukan Botol Pesan!",
		],
		"turnin_lines": [
			"Wah, segel lilinnya masih utuh! Catatan tua semacam ini pantas dipajang di Rak Koleksi Loteng rumahmu.",
			"Terimalah upah kecil dan ikan bakar hangat hasil tangkapanku pagi ini!",
		],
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
			"Para penambang lama bercerita ada bongkah batu retak berpendar di sisi barat ruang tengah Gua Batu yang menutupi simpanan bijih tua.",
			"Kalau kau menebas batu retak itu hingga runtuh dan memeriksa ceruk rahasianya, aku akan memberi imbalan bijih tambahan!",
		],
		"progress_lines": [
			"Cari batu retak berpendar biru-emas di sisi barat ruang tengah Gua Batu, lalu tebas dua kali sampai runtuh.",
		],
		"turnin_lines": [
			"Jadi kisah ceruk rahasia penambang itu benar adanya! Senjatamu benar-benar teruji membelah batu gua.",
			"Ini upah emas dan dua bijih besi pilihan untuk kebutuhan tempamu berikutnya.",
		],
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
			# Pemain sudah menyelesaikan target secara organik sebelum melapor — siap diserahkan!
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
			return [&"lake", &"river"]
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

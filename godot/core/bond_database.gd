class_name BondDatabase
extends RefCounted
## Katalog 8 Sekutu Kunci Benua Lumina (Pilar 4 GAME_DESIGN.md: Sekutu & Ikatan):
## Berbicara harian maupun memberikan bingkisan kesukaan meningkatkan poin ikatan (0..100),
## membuka jenjang Kenalan (15) -> Sahabat (40) -> Sekutu Setia (80) beserta tanda mata,
## restu pasif tempur, dan kunjungan pribadi sekutu ke Markas Rumah Arka.

const RANK_THRESHOLDS: Array[int] = [0, 15, 40, 80]

const ALLIES: Array[Dictionary] = [
	{
		"id": &"Lina",
		"name_key": "npc_lina_name",
		"home_key": "map_village",
		"fav_item": &"bread_mila",
		"alt_item": &"honey",
		"role_key": "bond_role_lina",
		"perk_key": "bond_perk_lina",
		"visit_line_key": "dlg_home_visit_lina",
		"rig_skin": "villager_petite_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_girl.png",
		"daily_gift": &"bread_mila",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"ether",
		"bio": "Warga muda Desa Lumina yang rajin membantu dapur Kedai Daun Emas dan merawat kebun samping. Ia mengenal Arka sejak hari-hari pertama menetap di gubuk desa dan selalu menjaga kehangatan tetangga.",
		"voice_note": "Akrab, hangat, perhatian pada hal sehari-hari seperti perut lapar dan langkah pulang.",
		"rank_lines": {
			0: "Halo, baru pulang dari tepi hutan? Kalau sempat mampir ke sekitar kedai, sup Bu Rina baru saja diangkat dari tungku.",
			1: "Kamu kelihatan lebih betah di desa sekarang. Sepatumu penuh tanah, tapi wajahmu tidak setegang hari pertama kamu sampai di sini.",
			2: "Tiap kali aku memanggang roti gandum sore hari, aku teringat Mila yang suka berbagi setengah potong ke tetangga. Rasanya lega desa ini masih punya orang yang mau saling jaga seperti kamu.",
			3: "Mau sejauh apa pun urusanmu di utara, jangan lupa pintu desa dan meja hangat di sini selalu ada tempat untukmu istirahat. Kamu bukan orang asing lagi bagi kami.",
		},
		"gift_fav_line": "Roti hangat! Pas sekali buat menemani teh sore sambil istirahat sebentar. Makasih banyak, ya.",
		"gift_alt_line": "Madu hutan ini wangi banget. Nanti sebagian aku bagi juga ke dapur Bu Rina, terima kasih!",
		"home_visit_lines": [
			"Gubukmu sekarang jauh lebih rapi dan hangat dibanding pertama kali Tetua Bram menyerahkannya padamu.",
			"Aku bawakan roti hangat buat bekal jalanmu. Jangan cuma makan buah liar kalau lagi pergi jauh, ya.",
		],
	},
	{
		"id": &"TetuaBram",
		"name_key": "npc_elder_name",
		"home_key": "map_village",
		"fav_item": &"honey",
		"alt_item": &"grilled_fish",
		"role_key": "bond_role_bram",
		"perk_key": "bond_perk_bram",
		"visit_line_key": "dlg_home_visit_bram",
		"rig_skin": "elder_bram_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_elder.png",
		"daily_gift": &"honey",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"shard",
		"bio": "Tetua Desa Lumina sekaligus mantan pengajar Akademi Cahaya rekan seperguruan Rektor Seno. Ia memikul rahasia 16 tahun silam tentang Selene sambil menjaga desa tetap tenang di tengah tekanan zaman.",
		"voice_note": "Tenang, hati-hati menimbang kata, kebapakan tanpa menggurui, sesekali menyisipkan humor kering.",
		"rank_lines": {
			0: "Pelan-pelan saja menyesuaikan diri di desa ini, Nak. Orang yang baru bangun dari perjalanan panjang butuh waktu sebelum menentukan arah berikutnya.",
			1: "Galih sering berdebat denganku soal gerobak dagang dan stok kios, tapi aku senang melihat kamu mau mendengarkan warga tanpa buru-buru menghakimi.",
			2: "Dulu aku dan Seno mengira menyimpan rahasia adalah cara terbaik melindungi orang banyak. Melihatmu menghadapi semuanya dengan kepala dingin membuatku sadar diam terlalu lama justru melukai.",
			3: "Aku tidak pernah memintamu memikul beban dunia seorang diri, Arka. Cukup jalani jalan yang kamu yakini, dan ingat selalu ada orang tua di bawah Pohon Induk yang siap mendengarkan ceritamu.",
		},
		"gift_fav_line": "Madu liar ini cocok sekali untuk teh malamku saat angin selatan mulai dingin. Terima kasih, Nak.",
		"gift_alt_line": "Ikan bakar hangat di sore hari... punggung tuaku langsung terasa agak ringan. Terima kasih sudah repot-repot.",
		"home_visit_lines": [
			"Atap rumah ini tidak lagi bocor dan perapiannya menyala tenang. Kamu merawat tempat ini dengan baik, Nak.",
			"Ini sedikit madu dari simpananku. Kalau urusanmu dengan Akademi dan Kota Lumina terasa berat, pulanglah sebentar untuk menarik napas.",
		],
	},
	{
		"id": &"PakBesi",
		"name_key": "npc_smith_name",
		"home_key": "map_village",
		"fav_item": &"ore",
		"alt_item": &"grilled_fish",
		"role_key": "bond_role_besi",
		"perk_key": "bond_perk_besi",
		"visit_line_key": "dlg_home_visit_besi",
		"rig_skin": "smith_heavy_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_smith.png",
		"daily_gift": &"ore",
		"gift_reward_r2": &"ore",
		"gift_reward_r3": &"shard",
		"bio": "Empu tempa Desa Lumina yang sejalur ilmu dengan Perakit Lingga di Balai Pemburu. Tangannya penuh bekas jelaga dan ia lebih percaya kualitas baja yang jujur daripada janji makelar kota.",
		"voice_note": "Lugas, blak-blakan, menunjukkan kepedulian lewat perawatan senjata dan perkakas.",
		"rank_lines": {
			0: "Kalau gagang senjatamu mulai longgar, bawa ke paron. Jangan tunggu patah pas berhadapan sama babi hutan atau bandit.",
			1: "Ayunanmu makin rapi, tidak lagi asal tebas sampai mata bilah gompal. Kalau Lingga di Balai Pemburu lihat, dia pasti ikut manggut-manggut.",
			2: "Bijih bagus makin susah didapat karena jalur Gua Batu dan kuota kota sama-sama ruwet. Untung kamu sering pulang bawa bahan yang layak ditempa.",
			3: "Bilah yang baik tidak mencari pahlawan, ia cuma butuh tangan yang tidak goyah saat melindungi orang di belakangnya. Kapan pun kamu butuh perbaikan, tungkuku selalu menyala untukmu.",
		},
		"gift_fav_line": "Nah, bijih padat begini yang kucari! Tidak berpasir kayak barang sisa pasar. Sini, nanti kubuatkan sesuatu yang berguna.",
		"gift_alt_line": "Pas benar, dari pagi aku belum sempat makan di depan tungku. Ikan bakar ini menyelamatkan perutku, terima kasih!",
		"home_visit_lines": [
			"Lumayan juga sudut perkakas di rumahmu, tidak berantakan kayak bengkel pemula.",
			"Ini kusisihkan bijih pilihan dari karungku. Rawat bilahmu baik-baik sebelum masuk jalur utara lagi.",
		],
	},
	{
		"id": &"PemburuRaka",
		"name_key": "npc_hunter_name",
		"home_key": "map_forest",
		"fav_item": &"grilled_fish",
		"alt_item": &"tusk",
		"role_key": "bond_role_raka",
		"perk_key": "bond_perk_raka",
		"visit_line_key": "dlg_home_visit_raka",
		"rig_skin": "ranger_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_hunter.png",
		"daily_gift": &"grilled_fish",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"shard",
		"bio": "Penjaga rimba Hutan Lumina yang hafal tiap celah akar dan jejak kaki di jalur selatan. Ia bertukar tanda pohon dengan Pengintai Lintang dan memilih tetap menjaga hutan dibanding memakai lencana kota.",
		"voice_note": "Hemat kata, waspada pada suara alam, menghargai kerja sama lapangan yang setara.",
		"rank_lines": {
			0: "Jangan menginjak ranting kering terlalu keras kalau masuk Hutan Lumina. Burung selatan lagi sering mendadak senyap belakangan ini.",
			1: "Kamu cepat belajar membaca arah angin dan bekas roda. Tidak banyak pendatang yang tahan berjalan jauh tanpa mengeluh di jalur berlumpur.",
			2: "Sejak kita melacak markas Bandit Penjarah di Hutan Dalam bareng-bareng, aku tahu kamu bukan tipe yang nekat sendirian tanpa mikir. Rekan seperti itu jarang di hutan ini.",
			3: "Lintang sempat bilang jalur utara makin ramai oleh makhluk gelisah. Kalau kamu butuh mata tambahan di rimba selatan, tinggal tinggalkan torehan di pohon perbatasan.",
		},
		"gift_fav_line": "Ikan bakar ringkas begini paling enak dibawa ronda. Tidak gampang hancur di kantong, terima kasih.",
		"gift_alt_line": "Taringnya utuh dan keras. Pas buat meraut pasak panah dan gagang pisau kupas. Makasih banyak.",
		"home_visit_lines": [
			"Aku baru turun dari ronda batas selatan, sekalian mampir cek keadaan sekeliling rumahmu.",
			"Simpan ikan bakar ini buat bekal. Hutan selatan lagi dingin, jangan berangkat dengan perut kosong.",
		],
	},
	{
		"id": &"PendetaElian",
		"name_key": "npc_priest_name",
		"home_key": "map_temple",
		"fav_item": &"honey",
		"alt_item": &"jelly",
		"role_key": "bond_role_elian",
		"perk_key": "bond_perk_elian",
		"visit_line_key": "dlg_home_visit_elian",
		"rig_skin": "priest_light_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_tp1.png",
		"daily_gift": &"ether",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"hi_potion",
		"bio": "Penjaga Kuil Penjaga Cahaya di tepi Danau Cermin. Ia merawat altar batu dan catatan kuno Ordo dengan tenang meski peziarah makin jarang dan pendar kristal di danau perlahan meredup.",
		"voice_note": "Teduh, reflektif, rendah hati, dan memandang kepingan lencana kuningan sebagai tanggung jawab sejarah bukan takdir ajaib.",
		"rank_lines": {
			0: "Selamat datang di tepian Danau Cermin. Duduklah sejenak kalau langkahmu lelah; air danau di sini masih lebih tenang daripada kabar dari kota.",
			1: "Kamu mendengarkan sejarah kuil tanpa terburu-buru mencari keajaiban. Itu sikap yang jarang kutemui bahkan di kalangan peneliti Akademi.",
			2: "Saat kepingan lencana kuninganmu cocok di lekukan altar batu, aku melihat beban lama Selene kembali membuka pintu. Jangan pernah merasa harus memikul semuanya sendirian.",
			3: "Cahaya di kuil ini bukan tentang gelar atau pujian, melainkan siapa yang sudi tetap menyalakan pelita saat angin kencang. Doa dan pintu kuil selalu terbuka bagimu, Arka.",
		},
		"gift_fav_line": "Madu murni ini hangat sekali untuk seduhan malam di ruang altar yang lembap. Terima kasih atas perhatianmu.",
		"gift_alt_line": "Jeli bening ini bisa kuolah menjadi minyak pelita kuil agar sumbunya tidak cepat padam. Terima kasih banyak.",
		"home_visit_lines": [
			"Kuil sedang lengang pagi ini, jadi aku berjalan turun menyusuri tepian menuju rumahmu.",
			"Bawalah sebotol Eter ini. Ketenangan pikiran sama pentingnya dengan ketajaman pedang di perjalananmu.",
		],
	},
	{
		"id": &"PertapaSura",
		"name_key": "npc_hermit_name",
		"home_key": "map_swamp",
		"fav_item": &"jelly",
		"alt_item": &"honey",
		"role_key": "bond_role_sura",
		"perk_key": "bond_perk_sura",
		"visit_line_key": "dlg_home_visit_sura",
		"rig_skin": "hermit_swamp_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_hermit.png",
		"daily_gift": &"jelly",
		"gift_reward_r2": &"ether",
		"gift_reward_r3": &"shard",
		"bio": "Pertapa penyendiri yang menetap di tepian Rawa Senja. Ia hafal seluk-beluk kabut rawa, sempat mengenal Selene 16 tahun silam, dan tajam mengkritik keserakahan pengerukan kristal.",
		"voice_note": "Agak nyentrik, ceplas-ceplos, menyindir kepura-puraan orang kota namun tulus ketika sudah percaya.",
		"rank_lines": {
			0: "Jangan berdiri terlalu lama di lumpur hitam itu kalau sepatumu masih mau dipakai pulang. Orang kota sering datang cari barang aneh, lalu lari begitu kabut naik.",
			1: "Ternyata kamu bukan utusan makelar yang cuma mengincar serpihan kristal. Boleh juga, setidaknya kamu mau mendengar apa yang terjadi pada air sungai di sini.",
			2: "Dulu Selene juga punya sorot mata keras kepala yang mirip waktu melewati rawa ini enam belas tahun lalu. Bedanya, kamu masih punya teman-teman yang mau ikut menjaga punggungmu.",
			3: "Kalau orang-orang di Akademi atau Istana mulai bicara berputar-putar soal urat bawah akar, datang saja ke pondokku. Air rawa memang pahit, tapi setidaknya ia tidak pernah berbohong.",
		},
		"gift_fav_line": "Ho, jeli segar dari tepi air! Ini bahan paling pas buat campuran penawar kabut. Kamu lumayan peka juga.",
		"gift_alt_line": "Madu manis buat lidah tua yang tiap hari cuma mencium bau lumpur. Boleh juga, terima kasih.",
		"home_visit_lines": [
			"Jarang-jarang aku mau keluar dari Rawa Senja sampai sejauh desa ini, tapi teh di perapianmu memang lebih sedap daripada rebusan akar.",
			"Ambil jeli olahan ini sebelum aku lupa. Berguna buat campuran ramuan kalau kabut di selatan mulai tebal lagi.",
		],
	},
	{
		"id": &"PenjagaNila",
		"name_key": "npc_nila_name",
		"home_key": "map_snow",
		"fav_item": &"grilled_fish",
		"alt_item": &"hi_potion",
		"role_key": "bond_role_nila",
		"perk_key": "bond_perk_nila",
		"visit_line_key": "dlg_home_visit_nila",
		"rig_skin": "frost_warden_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_nila.png",
		"daily_gift": &"potion",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"shard",
		"bio": "Penjaga pos dataran tinggi Puncak Beku yang mengawasi jalur kafilah dingin dan longsoran salju. Ia memahami bahwa Naga Es Kryos hanya gelisah oleh getaran bawah akar dan dinginnya kristal utara.",
		"voice_note": "Tegas, praktis, tahan banting, hangat dengan cara sederhana khas penjaga pos pegunungan.",
		"rank_lines": {
			0: "Angin Puncak Beku tidak peduli seberapa tebal jaketmu kalau kamu berhenti bergerak terlalu lama. Cek perbekalanmu sebelum naik lebih tinggi.",
			1: "Kamu tidak banyak mengeluh soal dingin, itu nilai tambah besar di pos ini. Banyak pengawal kota langsung minta turun sebelum sampai tanjakan kedua.",
			2: "Menenangkan Kryos tanpa memaksa membunuhnya itu keputusan yang tepat. Sejak malam itu jalur kafilah utara jauh lebih tenang, dan penjaga di sini bisa tidur bergantian.",
			3: "Kalau suatu hari getaran dari selatan kembali mengguncang puncak, aku tahu siapa yang bisa kuajak menjaga lereng ini bersama. Jaga tubuhmu tetap hangat di jalan, Arka.",
		},
		"gift_fav_line": "Ikan bakar berlemak begini paling manjur melawan angin beku di pos jaga. Makasih banyak!",
		"gift_alt_line": "Ramuan Besar selalu berguna di ketinggian begini, terutama kalau ada kusir kafilah yang tergelincir es. Terima kasih.",
		"home_visit_lines": [
			"Hangatnya perapian rumahmu benar-benar mengalahkan tungku kecil di pos Puncak Beku.",
			"Ini kubawakan ramuan cadangan dari pos utara. Simpan baik-baik, jangan dipakai terlalu pelit kalau terluka.",
		],
	},
	{
		"id": &"GuruLestari",
		"name_key": "npc_lestari",
		"home_key": "map_kbawah",
		"fav_item": &"bread_mila",
		"alt_item": &"ether",
		"role_key": "bond_role_lestari",
		"perk_key": "bond_perk_lestari",
		"visit_line_key": "dlg_home_visit_lestari",
		"rig_skin": "healer_sage_v7",
		"sprite_path": "res://assets/art/npc/npc_mc_lestari.png",
		"daily_gift": &"hi_potion",
		"gift_reward_r2": &"hi_potion",
		"gift_reward_r3": &"ether",
		"bio": "Tabib sekaligus pengelola Dapur Umum Kota Bawah, pasangan kerja Kang Jati dan ibu angkat bagi Kinanti. Di tengah pajak tinggi dan penimbunan gudang pasar, ia memastikan warga lorong tetap mendapat obat dan makan hangat.",
		"voice_note": "Keibuan, tegas saat menyangkut keselamatan warga kecil, hangat dan realistis.",
		"rank_lines": {
			0: "Kalau kamu terluka atau cuma butuh duduk sebentar jauh dari hiruk pikuk pasar, klinik Kota Bawah selalu terbuka. Jangan sungkan masuk.",
			1: "Kinanti sering bercerita tentang catatan lapangan yang kamu bantu kumpulkan. Aku ikut lega ia punya rekan seumuran yang jujur di luar tembok Akademi.",
			2: "Di Kota Bawah, satu karung gandum dan seikat daun obat jauh lebih nyata daripada pidato panjang di Balai Dewan. Terima kasih karena kamu selalu turun tangan tanpa menunggu pujian.",
			3: "Kang Jati kadang terlalu keras kepala menahan semuanya sendirian, dan kamu juga mulai mirip dengannya. Janji padaku, kamu tetap pulang dalam keadaan utuh supaya aku tidak perlu marah sambil membalut lukamu.",
		},
		"gift_fav_line": "Roti hangat ini bakal langsung habis dibagi ke anak-anak di Dapur Umum sore ini. Terima kasih banyak, Arka.",
		"gift_alt_line": "Eter murni begini sangat membantu saat pasien demam datang beruntun malam hari. Kamu selalu tahu apa yang klinik butuhkan.",
		"home_visit_lines": [
			"Klinik Kota Bawah kebetulan sedang agak lengang dan Kang Jati berjaga, jadi aku sempatkan menengok rumahmu.",
			"Ambillah Ramuan Besar ini. Jangan lupa makan teratur dan tidur cukup, obat terbaik tetap istirahat.",
		],
	},
]


const BRANCH_BOND_FLAG_ORDER: Array[String] = [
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

const BRANCH_BOND_LINES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		&"Lina": "Katanya timbangan gandum di Desa Pertanian akhirnya diperiksa resmi oleh Istana. Semoga Bu Prapti dan para petani tidak lagi merugi tiap musim panen.",
		&"TetuaBram": "Membawa laporan lumbung langsung ke meja Istana itu langkah berani, Nak. Aturan memang keras di awal, tapi setidaknya penimbunan tidak lagi bebas bersembunyi.",
		&"PakBesi": "Kalau urusan pajak lumbung mulai rapi, petani barat bisa beli paku dan cangkul baru tanpa berutang. Itu kabar baik buat bengkel desa.",
		&"PemburuRaka": "Penjagaan gerbang kota makin rapat sejak audit pajak turun. Kafilah resmi memang lancar, tapi aku tetap awasi jalur samping kalau ada warga kesulitan.",
		&"PendetaElian": "Keadilan lewat hukum sering terasa dingin pada hari pertama, namun pembukuan yang jujur adalah langkah awal menuju ketenangan bersama.",
		&"PertapaSura": "Heh, orang Istana akhirnya mau turun melihat timbangan lumbung juga? Baguslah, asal mereka tidak lupa memeriksa perut warga di lorong bawah.",
		&"PenjagaNila": "Kereta gandum ke utara lewat lebih teratur sejak pemeriksaan pajak berjalan. Pos kami di Puncak Beku tidak lagi kehabisan roti kering.",
		&"GuruLestari": "Audit itu penting bagi Bu Prapti, tapi razia gerbang membuat antrean di Dapur Umum sedikit tegang pekan ini. Kita harus tetap saling membantu.",
	},
	"bm1_kuota_kompromi_aktif": {
		&"Lina": "Bu Rina bilang harga tepung dari kota lebih tenang minggu ini. Senang rasanya melihat warga desa dan kota tidak terus-terusan ribut soal beras.",
		&"TetuaBram": "Jalan tengah antara Balai Dewan dan Serikat memang tidak memuaskan semua orang, tetapi kadang menjaga meja makan tetap terisi lebih mendesak daripada menang debat.",
		&"PakBesi": "Selama gerobak gandum dan besi jalan terus tanpa macet, pekerja kecil masih bisa hidup. Kompromi yang nyata lebih berguna daripada janji manis.",
		&"PemburuRaka": "Arus gerobak di Jalan Raya Lama jauh lebih tenang pekan ini. Tidak ada lagi kusir panik yang memotong jalan lewat pinggir hutan.",
		&"PendetaElian": "Kesepakatan yang menurunkan amarah dua pihak patut disyukuri, sembari tetap kita awasi agar petani barat tidak terus memikul beban paling berat.",
		&"PertapaSura": "Kompromi dengan saudagar selalu butuh mata terbuka lebar. Harga roti memang tenang sekarang, jangan sampai mereka diam-diam menaikkan tarikan lain.",
		&"PenjagaNila": "Kafilah pangan naik ke Puncak Beku tepat waktu berkat kuota baru itu. Prajurit di pos dingin ini berterima kasih pada siapa pun yang meredam kisruh pasar.",
		&"GuruLestari": "Harga tepung di pasar atas memang lebih stabil sekarang, walau aku dan Kang Jati tetap memastikan jatah warga Kota Bawah tidak dilupakan.",
	},
	"bm1_jalur_pangan_terbuka": {
		&"Lina": "Aku dengar warga Kota Bawah akhirnya kebagian gandum hangat langsung dari Bu Prapti! Rasanya ikut lega tiap kali melihat tungku dapur tidak padam.",
		&"TetuaBram": "Membuka jalur langsung bagi yang lapar selalu punya risiko berhadapan dengan aturan cukai, Nak. Namun melihat nurani masih hidup di benua ini membuatku tenang.",
		&"PakBesi": "Biar saja makelar kota mengeluh stok atas berkurang. Kuli bengkel di Kota Bawah juga butuh makan supaya tangannya kuat pegang palu.",
		&"PemburuRaka": "Patroli gerbang selatan memang makin sibuk gara-gara selisih karung itu, tapi setidaknya lorong bawah kota tidak sampai rusuh kelaparan.",
		&"PendetaElian": "Ketika lumbung berbagi langsung kepada yang membutuhkan, pelita kemanusiaan menyala lebih terang daripada sekadar tanda tangan piagam.",
		&"PertapaSura": "Nah, itu baru keputusan yang masuk akal! Gandum dibuat untuk dimakan orang lapar, bukan ditumpuk di gudang sampai berdebu.",
		&"PenjagaNila": "Warga bawah kenyang dan tidak lagi nekat kabur ke lereng liar cari bahan bakar. Meski gerbang sedang ketat, itu menjaga ketertiban jangka panjang.",
		&"GuruLestari": "Terima kasih atas bantuanmu bersama Bu Prapti dan Kang Jati. Pagi ini tak ada satu pun anak di Dapur Umum yang pulang dengan mangkuk setengah kosong.",
	},
	"bm2_kontrak_galih_aktif": {
		&"Lina": "Rak kios Bu Sari penuh garam dan kain lagi sejak kontrak Galih jalan! Cuma aku agak cemas karena beberapa orang asing mulai sering lewat pinggir hutan.",
		&"TetuaBram": "Galih tulus ingin desa ini hidup, dan stok kios memang pulih. Tugas kita sekarang memastikan pengumpul luar yang ikut masuk tidak mengusik akar selatan.",
		&"PakBesi": "Pasokan paku dan garam buat desa lancar lagi, kuda Mahesa juga selamat. Asal pengumpul luar itu tahu batas, bengkelku siap mendukung.",
		&"PemburuRaka": "Ada beberapa pengumpul luar berkeliaran di tepi Hutan Lumina sejak kontrak Galih berjalan. Jangan khawatir, aku dan Lintang sudah memantau jejak mereka.",
		&"PendetaElian": "Kesejahteraan desa dan kelestarian hutan memang selalu berjalan di tepi tipis. Tetaplah waspada agar kerja sama dagang tidak merusak tanah kita.",
		&"PertapaSura": "Kios desa ramai, tapi orang-orang asing bermata tamak mulai mengintip tepi hutan. Ingatkan anak muda bernama Galih itu agar jangan sampai lengah.",
		&"PenjagaNila": "Kafilah kuda Juragan Mahesa masih sanggup mengantar wol hangat ke utara. Setidaknya peternak timur tidak sampai gulung tikar.",
		&"GuruLestari": "Syukurlah warga Desa Lumina dan Desa Ternak tidak kehilangan nafkah, meski Kinanti tetap mengingatkan agar kita mewaspadai pengumpul liar.",
	},
	"bm2_jalur_tikus_disegel": {
		&"Lina": "Galih kelihatan murung gara-gara denda makelar, tapi warga desa diam-diam lega gerobak gelap tidak lagi lewat malam-malam dekat hutan.",
		&"TetuaBram": "Menutup jalan tikus bersama Kapten Bratasena mungkin terasa pahit bagi Galih dan Mahesa hari ini, tetapi ia menyelamatkan desa dari jerat yang jauh lebih dalam.",
		&"PakBesi": "Lebih baik kita kerja keras cari bahan lewat jalan terang daripada bergantung pada peti gelap. Kalau Galih butuh bantuan melunasi denda, warga desa pasti ikut urunan.",
		&"PemburuRaka": "Rimba timur dan Jalan Raya Lama jauh lebih tenang sejak palang jaga Bratasena terpasang. Satwa hutan tidak lagi lari ketakutan tengah malam.",
		&"PendetaElian": "Memotong rantai yang keliru selalu meninggalkan bekas perih sementara, namun air danau pun terasa lebih hening tanpa getaran penggalian liar.",
		&"PertapaSura": "Bagus! Akhirnya ada yang berani menutup jalan tikus para penyelundup kristal itu. Biar saja makelar pasar mengomel sampai serak.",
		&"PenjagaNila": "Jalan Raya Lama jauh lebih aman untuk kafilah resmi sejak gerobak gelap menghilang. Regu kami tidak perlu lagi mengejar jejak aneh di perbatasan.",
		&"GuruLestari": "Anak-anak muda seperti Yuda tidak lagi digoda kontrak malam tanpa cap sejak jalur gelap itu ditutup. Itu melegakan hati banyak ibu di Kota Bawah.",
	},
	"bm2_peti_bertanda_dilacak": {
		&"Lina": "Katanya peti yang ditandai itu sampai membongkar catatan pejabat di Ibu Kota? Hati-hati di jalan, ya, orang-orang besar biasanya tidak suka ketahuan.",
		&"TetuaBram": "Membuka jejak kuota bayangan sampai ke perbendaharaan Istana bukan perkara kecil, Nak. Jaga kewaspadaanmu, karena sekarang kamu tidak lagi menghadapi makelar biasa.",
		&"PakBesi": "Nah, biar jelas siapa yang selama ini menahan baja dan bijih kita! Kalau preman Serikat bikin ulah lagi, bawa saja palu perangmu ke paronku buat diasah.",
		&"PemburuRaka": "Melacak peti sampai ke akarnya itu kerja pemburu sejati. Hati-hati dengan rombongan bersenjata yang mungkin mengincar jalur pulangmu.",
		&"PendetaElian": "Kebenaran yang didukung bukti nyata membuat suara kecil tidak lagi mudah dibungkam. Semoga para pemimpin di Ibu Kota mau bercermin dari temuan itu.",
		&"PertapaSura": "Ternyata sampai ke meja Bendahara Istana juga? Tidak mengejutkan. Setidaknya sekarang Akademi dan penjaga gerbang punya bukti yang tak bisa dibakar begitu saja.",
		&"PenjagaNila": "Kapten Bratasena mengirim pesan soal bukti peti bertanda itu. Kalau sampai ketegangan di kota melebar ke utara, pos Puncak Beku siap berdiri bersama penjaga yang jujur.",
		&"GuruLestari": "Kinanti pulang dengan mata berbinar membawa salinan bukti itu. Untuk pertama kalinya, Serikat di Pasar Raya tampak ragu menekan kuli dan pedagang kecil.",
	},
	"bm3_ekologi_pulih_keras": {
		&"Lina": "Bunga lentera di tepi kebun sore ini mekar lebih terang dari minggu lalu! Bu Rina bilang herba kiriman Nimas juga jauh lebih wangi.",
		&"TetuaBram": "Menghentikan kebocoran kristal di lereng rempah dan dermaga selatan memberi napas bagi tanah kita, walau kita harus bersabar menghadapi kurangnya pasokan kaca dan baja timur.",
		&"PakBesi": "Baja dari kapal timur memang agak seret sejak penyitaan di dermaga, tapi tidak apa-apa. Kita masih punya bijih lokal, asal tanah di bawah kaki kita tidak rusak.",
		&"PemburuRaka": "Lumut lumen di Hutan Lumina mulai menyala bersih lagi tiap senja, dan ikan di hilir Desa Pesisir kembali ramai. Alam cepat membalas kalau kita mau menjaganya.",
		&"PendetaElian": "Cahaya di permukaan Danau Cermin tampak lebih tenang malam ini. Menjaga segel lokal adalah keputusan berat yang menghormati keseimbangan seluruh benua.",
		&"PertapaSura": "Akhirnya air dan tanah diberi kesempatan pulih! Biar saja urusan botol kaca menyusut sementara - daun segar jauh lebih penting daripada gelas mengilap.",
		&"PenjagaNila": "Getaran dingin di lereng utara sedikit mereda pekan ini. Memang pasokan baja agak ketat, tetapi langit yang tenang jauh lebih berharga di puncak sini.",
		&"GuruLestari": "Aku dan Perawat Kenanga harus lebih hemat memakai botol obat kaca, namun khasiat daun saga dari Nimas kembali pulih penuh untuk pasien paru di lorong.",
	},
	"bm3_manifes_timur_terbuka": {
		&"Lina": "Aku baru tahu negeri di seberang laut juga sedang dilanda kabut gelap seperti di sini. Syukurlah ibu dari buruh itu bisa diobati dan dermaga Desa Pesisir tetap hidup.",
		&"TetuaBram": "Menukar kesempatan dengan pengetahuan lintas benua adalah pertaruhan besar, Nak. Kini kita tahu krisis kristal tidak berhenti di pantai kita, dan kita harus lebih sigap.",
		&"PakBesi": "Kayu dermaga dan baja timur tetap masuk lewat Desa Pesisir, jadi bengkel tidak kehabisan bahan. Tugas kita selanjutnya membantu Nimas memulihkan lereng rempah pelan-pelan.",
		&"PemburuRaka": "Pantai selatan sempat ramai monster yang gelisah setelah kapal berangkat, jadi aku dan Lintang ikut menandai jalur aman bagi nelayan Nahkoda Pandu.",
		&"PendetaElian": "Membantu keluarga buruh yang sakit sekaligus membuka dialog dengan Benua Timur menunjukkan bahwa welas asih tidak dibatasi garis pantai.",
		&"PertapaSura": "Dua peti kristal terlanjur berlayar itu tetap bikin aku menggerutu, tapi setidaknya gudang penimbunan Serikat terbongkar dan orang-orang tidak lagi buta soal Benua Timur.",
		&"PenjagaNila": "Kabar bahwa Benua Timur mengalami redup yang sama membuat kami di utara makin paham besarnya ancaman ini. Setidaknya pasokan obat dan baja tidak terputus.",
		&"GuruLestari": "Terima kasih sudah membantu mengobati ibu buruh itu tanpa mempermalukannya. Berkat keterangan mereka, gudang timbunan pasar terbuka dan warga lorong bisa bernapas lega.",
	},
	"bm_nota_widya_diam": {
		&"Lina": "Syukurlah gaji penjaga gerbang dan subsidi gandum kota tetap cair tanpa ribut-ribut. Cuma aku agak kepikiran soal satu peti kristal yang katanya lolos malam itu.",
		&"TetuaBram": "Widya memikul hitungan sulit antara perut warga dan celah di gerbang, Nak. Pilihan diam itu membeli ketenangan hari ini, tetapi satu peti yang lolos tetap harus kita awasi jejaknya.",
		&"PakBesi": "Penjaga gerbang dibayar utuh dan tepung pasar tidak loncat harganya, itu nyata buat orang kecil. Soal satu peti kristal yang menyelinap itu, jangan sampai dibiarkan jadi kebiasaan.",
		&"PemburuRaka": "Gerbang memang tenang dan regu jaga tidak sampai telat gaji, tapi aku dan Lintang sudah mencatat arah roda satu peti malam yang lolos dari jalur cepat itu.",
		&"PendetaElian": "Menjaga nafkah tiga puluh penjaga dan subsidi pangan adalah niat yang manusiawi, walau setiap kelonggaran pada peti gelap membawa beban nurani sendiri.",
		&"PertapaSura": "Heh, perut penjaga gerbang memang kenyang bulan ini, tapi satu peti kristal tetap melenggang tanpa dibuka. Awas saja kalau saudagar pasar mengira celah itu boleh dipakai lagi.",
		&"PenjagaNila": "Sebagai sesama penjaga pos, aku paham betul arti gaji dan ransum yang cair tepat waktu. Namun kalau satu kiriman gelap lolos, kami di utara ikut waspada kalau getarannya naik.",
		&"GuruLestari": "Subsidi tepung untuk Dapur Umum Kota Bawah tetap turun tanpa hambatan, dan itu melegakan banyak ibu di lorong. Meski begitu, Kinanti masih terus mencatat peti yang lolos di gerbang.",
	},
	"bm_nota_bratasena_buka": {
		&"Lina": "Katanya peti kristal gelap berhasil dibongkar di Gerbang Kota! Memang kabar pinjaman kota dibekukan bikin orang pasar tegang, semoga kas Balai Dewan cepat pulih.",
		&"TetuaBram": "Menyerahkan klausul jalur cepat ke Kapten Bratasena itu langkah lugas, Nak. Serikat memang langsung membekukan pinjaman darurat, tetapi setidaknya gerbang kota tidak lagi dibeli diam-diam.",
		&"PakBesi": "Bagus! Peti gelap yang tidak berani dibuka di gerbang memang pantas dibongkar. Kalau kas kota seret sementara gara-gara ulah Serikat, bengkel dan warga bisa sama-sama berhemat.",
		&"PemburuRaka": "Kapten Bratasena akhirnya punya pegangan kuat untuk menutup celah jalur cepat di Gerbang Kota. Pembekuan pinjaman Serikat bikin kota ketat sementara, tapi jalur logistik jauh lebih bersih.",
		&"PendetaElian": "Kejujuran di gerbang sering kali dibayar dengan kesulitan kas sementara. Semoga warga dan Balai Dewan bisa saling menopang sampai pinjaman darurat itu menemukan jalan keluar.",
		&"PertapaSura": "Nah, begitu caranya memotong kebiasaan licik di gerbang! Biar saja Serikat membekukan pinjaman sambil merajuk, yang penting peti kristal gelap tidak lagi lewat seenaknya.",
		&"PenjagaNila": "Salut untuk Kapten Bratasena yang berani menyegel peti jalur cepat itu. Kalau kas kota sedang ketat sementara, regu kami di Puncak Beku siap mengencangkan ikat pinggang juga.",
		&"GuruLestari": "Pembekuan pinjaman sementara membuat jatah kas kota sedikit tersendat minggu ini, tapi para kuli di Kota Bawah justru lega melihat peti gelap Serikat akhirnya tak kebal pemeriksaan.",
	},
	"bm_buku_publikasi_terbuka": {
		&"Lina": "Kabar buku data Kinanti dan Pangeran Cakra bikin orang-orang di kedai sempat ramai bertanya soal lentera kota. Awalnya memang bikin cemas, tapi lebih tenang tahu kenyataannya daripada dengar desas-desus.",
		&"TetuaBram": "Dulu aku dan Seno memilih menyimpan rapat catatan paku segel demi menghindari kepanikan. Melihat Kinanti dan Cakra membukanya ke publik memang mengguncang pasar sebentar, tapi mungkin zaman memang sudah meminta keterbukaan.",
		&"PakBesi": "Pasar sempat gelisah dua hari gara-gara catatan redup lentera itu, tapi sekarang tukang dan pedagang malah mulai berunding cari jalan keluar bersama. Rahasia yang terlalu lama dipendam cuma bikin karatan.",
		&"PemburuRaka": "Setelah data paku segel dan catatan Benua Timur dibuka ke umum, banyak pemburu dan pelancong jadi lebih hati-hati melapor tiap kali melihat kristal retak di jalur luar.",
		&"PendetaElian": "Keresahan sesaat di pasar adalah harga wajar ketika kebenaran lama akhirnya dibuka. Setidaknya kini warga Kota Lumina dan utusan Benua Timur bisa saling menjaga tanpa prasangka.",
		&"PertapaSura": "Akhirnya catatan paku segel tidak lagi dikunci di lemari orang-orang berjubah! Biar pasar ribut sebentar, lama-lama orang sadar menjaga tanah itu urusan bersama, bukan cuma urusan Akademi.",
		&"PenjagaNila": "Salinan catatan terbuka dari Kinanti dan Cakra sampai juga ke pos Puncak Beku. Memang sempat bikin kusir kafilah gelisah, tetapi sekarang semua regu paham alasan getaran utara harus diawasi.",
		&"GuruLestari": "Harga barang di pasar atas memang sempat goyah beberapa hari, namun aku bangga pada Kinanti. Untuk pertama kalinya warga Kota Bawah tidak diperlakukan seperti orang luar atas lentera kota mereka sendiri.",
	},
	"bm_buku_protokol_terkendali": {
		&"Lina": "Harga beras dan suasana pasar tetap tenang, jadi warga desa yang berdagang ke kota tidak ikut panik. Aku cuma berharap Kinanti di Kota Bawah tetap baik-baik saja.",
		&"TetuaBram": "Seno dan Ratu Wali Nirmala menjalankan protokol riset gabungan yang rapi bersama Benua Timur tanpa mengguncang pasar. Aku paham alasan mereka, walau aku juga mengerti mengapa Kinanti memilih tetap berjaga dari Kota Bawah.",
		&"PakBesi": "Pasar tenang dan arus bahan baku tidak ikut kacau, itu jelas menolong banyak pekerja. Asal protokol tertutup Akademi dan Istana itu benar-benar bekerja, bukan sekadar menunda masalah.",
		&"PemburuRaka": "Jalan Raya Lama dan pasar tetap tertib tanpa kepanikan warga. Meski begitu, aku tetap menitipkan catatan lapangan rimba ke Kinanti di Kota Bawah supaya ada mata kedua di luar Istana.",
		&"PendetaElian": "Menjaga ketertiban rakyat agar tidak jatuh dalam kepanikan adalah tanggung jawab berat para pemimpin. Semoga pada waktunya, hasil riset Akademi dan Benua Timur itu tetap dibagikan secara adil kepada semua warga.",
		&"PertapaSura": "Riset diam-diam di balik tembok Istana dan Akademi memang bikin pasar tetap kalem, tapi aku tetap senang anak keras kepala seperti Kinanti masih mencatat dari Kota Bawah.",
		&"PenjagaNila": "Kafilah naik ke Puncak Beku tanpa gangguan desas-desus pasar, dan itu sangat membantu pos utara. Aku hanya berharap protokol gabungan itu segera membawa jawaban sebelum musim dingin berikutnya.",
		&"GuruLestari": "Ketertiban kota memang terjaga dan harga obat tidak melonjak, tetapi warga lorong tetap tidak diberi tahu soal redupnya lentera. Kinanti hampir tiap malam meneliti ulang catatannya di meja klinik, dan aku mendukung kewaspadaannya.",
	},
	"bm_sendaru_reformasi_cakra": {
		&"Lina": "Senang sekali dengar pemuda di desa-desa tidak lagi dibayangi surat tarik paksa ke barak utara! Semoga regu sukarelawan di Benteng Sendaru tetap aman sampai jadwal gilirannya rapi.",
		&"TetuaBram": "Pangeran Cakra dan Ksatria Wira mengambil langkah berani dengan membuka pembukuan barak dan menghentikan wajib militer paksa. Masa peralihan memang membuat pos perbatasan sempat tipis, tetapi rakyat desa bisa kembali bernapas.",
		&"PakBesi": "Kalau bengkel dan ladang desa tidak lagi kehilangan tenaga muda gara-gara surat paksa, pekerjaan di seluruh benua tetap jalan. Soal barak Sendaru yang agak tipis sementara, pandai besi dan sukarelawan bisa bantu menambal perlengkapannya.",
		&"PemburuRaka": "Kabar dari utara bilang pos Benteng Sendaru sedang menyusun ulang giliran sukarelawan bersama Ksatria Wira. Aku dan Lintang ikut memperketat tanda jalur luar supaya tidak ada yang memanfaatkan celah transisi itu.",
		&"PendetaElian": "Pertahanan yang dijaga dengan kerelaan hati jauh lebih kokoh daripada barisan yang dibangun di atas paksaan. Marilah kita doakan keselamatan para sukarelawan yang mengisi pos perbatasan saat ini.",
		&"PertapaSura": "Akhirnya ada yang mau memeriksa buku anggaran barak daripada cuma mengirim surat panggilan paksa ke desa. Biar saja Panglima Gandewa cemberut sebentar, yang penting anak-anak petani tidak habis di jalan.",
		&"PenjagaNila": "Jujur saja, kabar menipisnya barak Benteng Sendaru sempat membuat kami di pos Puncak Beku menambah jam jaga malam. Tapi aku paham keputusan Cakra - prajurit yang datang sukarela jauh lebih bisa diandalkan di garis depan.",
		&"GuruLestari": "Banyak ibu di Kota Bawah menangis lega saat tahu anak-anak mereka tidak akan ditarik paksa ke utara. Semoga kerja keras Ksatria Wira mengatur sukarelawan cepat menstabilkan barak perbatasan.",
	},
	"bm_sendaru_pasokan_gandewa": {
		&"Lina": "Katanya Benteng Sendaru sekarang dijaga rapat oleh Garda Surya, jadi kabar ancaman dari perbatasan agak mereda. Cuma aku kasihan lihat petani dan peternak harus menyetor ransum jauh lebih berat lagi.",
		&"TetuaBram": "Panglima Gandewa dan Bendahara Dananjaya memastikan tembok Benteng Sendaru tidak goyah sedikit pun. Namun kita harus terus mengingatkan Istana bahwa tembok yang kuat tak ada artinya bila lima desa di belakangnya kelelahan menanggung cukai.",
		&"PakBesi": "Kiriman baja dan perlengkapan prajurit mengalir deras ke utara, jadi perbatasan aman dari kejutan. Masalahnya, jatah besi buat perkakas desa jadi makin seret dan tukang kecil harus berhemat habis-habisan.",
		&"PemburuRaka": "Patroli Garda Surya di jalur strategis membuat kawanan bandit dan monster besar agak mundur ke dalam. Di sisi lain, para kusir desa mengeluh tarikan ransum dan kuda beban makin memeras tenaga mereka.",
		&"PendetaElian": "Menjaga gerbang benua agar tak jebol memang beban yang tak ringan bagi Panglima Gandewa. Namun beban pangan dan cukai yang ditanggung warga kecil pun tidak boleh dilupakan dalam catatan Istana.",
		&"PertapaSura": "Heh, tentu saja tembok utara jadi keras seperti batu kalau semua ransum dan kuda desa disedot ke sana lewat buku dua tinta Dananjaya. Jangan heran kalau nanti warga bawah makin sering menggerutu.",
		&"PenjagaNila": "Melihat barisan Garda Surya dan logistik penuh di Benteng Sendaru membuat pundak kami di pos utara sedikit lebih tenang. Aku hanya berharap setelah keadaan perbatasan stabil, pungutan terhadap desa segera dilonggarkan.",
		&"GuruLestari": "Perbatasan memang aman dan tak ada kabar pasukan musuh menerobos, tapi kenaikan tarikan ransum langsung terasa di panci Dapur Umum Kota Bawah. Aku dan Kang Jati harus memutar akal agar jatah makan warga tetap cukup.",
	},
	"bm_balai_mandiri_koperasi": {
		&"Lina": "Katanya Balai Pemburu sekarang hidup dari iuran desa dan kafilah, jadi pemburu bisa langsung datang kalau kita memanggil. Semoga uang senjata mereka tidak sampai kering, soalnya kami sering mengandalkan mereka.",
		&"TetuaBram": "Koperasi mandiri membuat Balai berpihak pada desa yang menyumbang, Nak. Itu mulia, tetapi kas yang tipis berarti bilah dan zirah mereka harus dirawat dengan bijak, bukan dipaksa terus berburu.",
		&"PakBesi": "Pemburu Balai kini sering mampir membawa bilah tua yang minta diasah murah. Aku senang membantu, tapi paku dan baja di bengkelku ikut menipis kalau mereka terus mengandalkan iuran saja.",
		&"PemburuRaka": "Dirga dan Lintang membagi giliran jaga desa lebih rapi sejak sumpah koperasi dipaku. Tidak ada lagi panggilan kecil yang ditinggal, walau kami berburu dengan perlengkapan yang makin pas-pasan.",
		&"PendetaElian": "Balai yang memilih berdiri bersama desa dan kafilah menunjukkan bahwa kemandirian dijaga lewat kebersamaan. Mari kita bantu agar iuran itu tidak memberatkan keluarga yang paling sederhana.",
		&"PertapaSura": "Bagus, pemburu tidak perlu tunduk pada perintah perwira mana pun. Tapi jangan sampai bilah tumpul menjadi harga kebebasan, sebab monster di tepi jalan tidak peduli soal itu.",
		&"PenjagaNila": "Balai Tapak Senja memilih mandiri, jadi kiriman bantuan pemburu ke pos utara tidak lagi bergantung pada surat Garnisun. Namun kami paham bila bekal mereka kini lebih terbatas dari dulu.",
		&"GuruLestari": "Pemburu muda dari Kota Bawah tetap bisa mengambil kontrak jaga desa tanpa terikat pos, dan itu melegakan para ibu. Tinggal kita pastikan obat dan perban mereka tidak ikut terpotong dana yang tipis.",
	},
	"bm_balai_piagam_garnisun": {
		&"Lina": "Pemburu Balai sekarang punya piagam dan upah tetap dari Garnisun, jadi mereka tidak lagi kelaparan menunggu kontrak. Hanya saja katanya mereka harus mendahulukan pos perbatasan kalau dua panggilan datang bersamaan.",
		&"TetuaBram": "Piagam Garnisun memberi Balai baja dan upah yang pasti, Nak. Sebagai ganti, pemburu terikat prioritas pos perbatasan, jadi desa-desa kecil sebaiknya tidak menunggu bantuan mereka untuk urusan mendesak.",
		&"PakBesi": "Kiriman baja untuk Balai lewat Garnisun membuat gudang Lingga penuh dan bilah pemburu terawat rapi. Bengkelku ikut kebagian pesanan, meski sebagian jatah bijih desa kini mengalir lebih dulu ke gerbang.",
		&"PemburuRaka": "Upah tetap membuat pemburu muda berani mengambil kontrak jauh dari kota. Di hutan selatan aku tetap berjaga sendiri, sebab panggilan desa kini harus menunggu jadwal pos perbatasan dulu.",
		&"PendetaElian": "Kepastian upah dan perlengkapan melindungi keluarga pemburu dari kemiskinan mendadak. Semoga pasal prioritas pos tidak membuat doa dan teriak minta tolong dari desa kecil terlewat begitu saja.",
		&"PertapaSura": "Heh, Balai makan roti Garnisun sekarang, jadi jangan heran kalau arahnya mengikuti perwira. Setidaknya mereka kenyang, dan itu lebih berguna daripada gengsi kosong.",
		&"PenjagaNila": "Dengan piagam itu, pemburu Balai lebih sering membantu pos perbatasan, termasuk jalur menuju Puncak Beku. Aku berterima kasih, tapi kasihan pada desa yang harus bersabar menunggu giliran.",
		&"GuruLestari": "Upah tetap dan obat dari piagam itu membuat banyak pemburu muda dari Kota Bawah pulang dengan selamat. Hanya saja panggilan dari lorong kami sekarang harus menunggu giliran setelah pos perbatasan.",
	},
	"bm_kuil_rawat_warga": {
		&"Lina": "Pak Besi baru saja memperbaiki lentera dekat sumur pakai buku panduan dari Pendeta Elian! Lega rasanya desa tak lagi harus menunggu kurir kota tiap ada pelita redup.",
		&"TetuaBram": "Membagikan panduan perawatan lentera dan tanda paku segel ke perajin lima desa mengembalikan kemandirian lama kita, Nak. Tugas kita sekarang memastikan tak ada serpihan cadangan yang bocor ke pemburu liar.",
		&"PakBesi": "Panduan terbuka dari Pendeta Elian dan Pertapa Sura jelas sekali gambarnya. Sekarang aku bisa membersihkan dudukan kristal di bengkel sendiri tanpa mengemis jatah ke Katedral.",
		&"PemburuRaka": "Perajin desa memang makin tangkas merawat lentera, tapi aku dan Lintang ikut menajamkan mata di pinggir hutan. Kabar serpihan di bengkel desa bisa memancing penjarah liar bila kita lengah.",
		&"PendetaElian": "Terima kasih sudah berdiri bersama kami di tepi Danau Cermin. Melihat perajin lima desa merawat pelita mereka sendiri menghangatkan hati, sembari kita jaga bersama agar serpihan itu tak disalahgunakan.",
		&"PertapaSura": "Akhirnya ilmu merawat lentera dan membaca retakan akar tidak dikunci di balik jubah Katedral! Biar saja Uskup Vaelen gelisah, warga yang paham tanahnya sendiri jauh lebih aman daripada yang dibiarkan buta.",
		&"PenjagaNila": "Salinan panduan tahan beku yang kukirim dari Puncak Beku kini dipakai sampai desa selatan. Jalur kafilah jauh lebih terang, asal setiap bengkel desa disiplin mencatat sisa serpihannya.",
		&"GuruLestari": "Perajin di Kota Bawah ikut menyalin panduan Pendeta Elian sehingga lentera dekat Dapur Umum tak lagi padam berhari-hari. Kinanti hanya berpesan agar kita selalu menjaga kunci laci serpihan.",
	},
	"bm_kuil_jaga_katedral": {
		&"Lina": "Katanya lentera di Kota Lumina sekarang menyala terang terus karena dirawat langsung Katedral dan Akademi. Cuma di Desa Lumina kami harus sabar menunggu kurir kuota datang tiap pekan.",
		&"TetuaBram": "Pemusatan stok serpihan oleh Uskup Vaelen dan Rektor Seno memang memutus jalan penjarah liar dan menstabilkan lentera kota. Namun ketergantungan lima desa pada kuota kiriman kota akan terasa berat bila jalur terhambat.",
		&"PakBesi": "Penjarah serpihan memang kabarnya minggat sejak ruang simpan Katedral dikunci rapat. Tapi jujur saja, tanganku gatal tiap melihat lentera desa redup dan kami dilarang menyentuhnya sebelum kurir kota tiba.",
		&"PemburuRaka": "Gerombolan pencari serpihan liar di jalur Danau Cermin jauh berkurang sejak Katedral mengunci stoknya. Di sisi lain, kami harus lebih sering mengawal kurir kuota yang membawa serpihan ke desa-desa luar.",
		&"PendetaElian": "Lentera Kota Lumina memang stabil dan penjarah tak lagi berkeliaran di dekat kuil. Hanya saja hatiku berat tiap melihat surat permohonan kuota dari lima desa yang masih menunggu giliran perbaikan.",
		&"PertapaSura": "Heh, tentu saja lentera kota menyala manis kalau semua serpihan dikunci Uskup Vaelen dan Rektor Seno! Penjarah memang berkurang, tapi sekarang desa pinggiran harus menengadah menunggu jatah dari kota.",
		&"PenjagaNila": "Kiriman serpihan resmi dari Katedral dan Akademi ke pos Puncak Beku tiba rapi tanpa gangguan pencuri. Meski begitu, aku kasihan melihat kampung kecil di lembah makin bergantung pada jadwal kurir kota.",
		&"GuruLestari": "Lampu utama di tangga Kota Bawah jarang padam sejak penjagaan terpusat Katedral berlaku, tapi warga lorong pinggiran dan lima desa luar tetap merasa selalu mendapat giliran kuota paling akhir.",
	},
}


static func get_ally(npc_id: StringName) -> Dictionary:
	for a: Dictionary in ALLIES:
		if (a["id"] as StringName) == npc_id:
			return a
	return {}


static func is_bond_ally(npc_node_name: String) -> bool:
	return not get_ally(StringName(npc_node_name)).is_empty()


static func rank_for_points(pts: int) -> int:
	if pts >= RANK_THRESHOLDS[3]:
		return 3
	if pts >= RANK_THRESHOLDS[2]:
		return 2
	if pts >= RANK_THRESHOLDS[1]:
		return 1
	return 0


static func rank_title_key(rank: int) -> String:
	match clampi(rank, 0, 3):
		1:
			return "ui_bond_rank_1"
		2:
			return "ui_bond_rank_2"
		3:
			return "ui_bond_rank_3"
		_:
			return "ui_bond_rank_0"


static func next_threshold(pts: int) -> int:
	for th: int in RANK_THRESHOLDS:
		if pts < th:
			return th
	return 100


static func bio_for(npc_id: StringName) -> String:
	var ally: Dictionary = get_ally(npc_id)
	return str(ally.get("bio", ""))


static func voice_note_for(npc_id: StringName) -> String:
	var ally: Dictionary = get_ally(npc_id)
	return str(ally.get("voice_note", ""))


static func rank_dialogue_for(npc_id: StringName, rank: int) -> String:
	var ally: Dictionary = get_ally(npc_id)
	if ally.is_empty():
		return ""
	var lines: Dictionary = ally.get("rank_lines", {}) as Dictionary
	var clamped: int = clampi(rank, 0, 3)
	return str(lines.get(clamped, ""))


static func gift_reaction_for(npc_id: StringName, item_id: StringName) -> String:
	var ally: Dictionary = get_ally(npc_id)
	if ally.is_empty():
		return ""
	if (ally.get("fav_item", &"") as StringName) == item_id:
		return str(ally.get("gift_fav_line", ""))
	if (ally.get("alt_item", &"") as StringName) == item_id:
		return str(ally.get("gift_alt_line", ""))
	return ""


static func home_visit_lines_for(npc_id: StringName) -> Array[String]:
	var ally: Dictionary = get_ally(npc_id)
	var out: Array[String] = []
	var raw: Array = ally.get("home_visit_lines", []) as Array
	for item: Variant in raw:
		out.append(str(item))
	return out


## Mengembalikan komentar reaktif sekutu terhadap 18 flag cabang Okta-Quest (BM1-BM3, Nota, Buku, Sendaru, Balai, & Kuil).
static func branch_bond_line(ally_id: StringName, gs: GameStateStore) -> String:
	if gs == null or get_ally(ally_id).is_empty():
		return ""
	var active: Array[String] = []
	for flag_key: String in BRANCH_BOND_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_ally: Dictionary = BRANCH_BOND_LINES.get(flag_key, {}) as Dictionary
		var line: String = str(by_ally.get(ally_id, ""))
		if not line.is_empty():
			active.append(line)
	if active.is_empty():
		return ""
	return active[posmod(maxi(1, gs.world_day) - 1, active.size())]


## Menghitung akumulasi Restu Pasif dari seluruh sekutu yang telah mencapai Sahabat (Rank >= 2).
static func compute_bond_bonuses(npc_bonds: Dictionary) -> Dictionary:
	var res: Dictionary = {
		"max_hp": 0,
		"max_mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.0,
		"exp_mult": 1.0,
		"flask_bonus": 0,
	}
	for ally: Dictionary in ALLIES:
		var aid: String = String(ally["id"])
		var pts: int = clampi(int(npc_bonds.get(aid, 0)), 0, 100)
		var rnk: int = rank_for_points(pts)
		if rnk < 2:
			continue
		var is_loyal: bool = rnk >= 3
		matchally_bonus(res, ally["id"] as StringName, is_loyal)
	return res


static func matchally_bonus(res: Dictionary, aid: StringName, is_loyal: bool) -> void:
	match aid:
		&"Lina":
			res["max_hp"] = int(res["max_hp"]) + (16 if is_loyal else 10)
		&"TetuaBram":
			res["exp_mult"] = float(res["exp_mult"]) + (0.15 if is_loyal else 0.10)
		&"PakBesi":
			res["atk"] = int(res["atk"]) + (2 if is_loyal else 1)
		&"PemburuRaka":
			res["crit_bonus"] = float(res["crit_bonus"]) + (0.07 if is_loyal else 0.04)
		&"PendetaElian":
			res["max_mp"] = int(res["max_mp"]) + (12 if is_loyal else 8)
		&"PertapaSura":
			res["mag"] = int(res["mag"]) + (2 if is_loyal else 1)
		&"PenjagaNila":
			res["def"] = int(res["def"]) + (2 if is_loyal else 1)
		&"GuruLestari":
			res["flask_bonus"] = int(res["flask_bonus"]) + (10 if is_loyal else 6)


static func _flag_int(v: Variant, fallback: int = 0) -> int:
	if v is int:
		return v as int
	if v is float:
		var fv: float = v as float
		return int(fv) if is_finite(fv) else fallback
	if v is String or v is StringName:
		var s: String = str(v)
		if s.is_valid_int():
			return s.to_int()
		if s.is_valid_float():
			return int(s.to_float())
	return fallback


static func prune_old_flags(gs: Object) -> int:
	if gs == null:
		return 0
	var flags_v: Variant = gs.get(&"flags")
	if not (flags_v is Dictionary):
		return 0
	var flags_dict: Dictionary = flags_v as Dictionary
	if flags_dict.is_empty():
		return 0
	var cur_day: int = maxi(1, _flag_int(gs.get(&"world_day"), 1))
	var keys: Array = flags_dict.keys()
	var stale_keys: Array[Variant] = []
	for raw_k: Variant in keys:
		var ks: String = str(raw_k)
		if ks.begins_with("bond_talk_"):
			var stamp: int = _flag_int(flags_dict[raw_k], -999)
			if stamp < 0 or int(stamp / 2) != cur_day:
				stale_keys.append(raw_k)
		elif ks == "inn_morning_waved_day":
			if _flag_int(flags_dict[raw_k], -1) != cur_day:
				stale_keys.append(raw_k)
		elif ks == "inn_visited_day" or ks == "inn_helped_day":
			var v_day: int = _flag_int(flags_dict[raw_k], 0)
			if v_day > cur_day:
				flags_dict[raw_k] = cur_day
	var removed: int = 0
	for rk: Variant in stale_keys:
		if flags_dict.erase(rk):
			removed += 1
	return removed


## Memilih satu Sekutu Kunci (minimal Sahabat / Rank >= 2) dengan poin tertinggi untuk berkunjung ke Rumah Arka.
static func best_visiting_ally(npc_bonds: Dictionary) -> Dictionary:
	var best: Dictionary = {}
	var best_pts: int = RANK_THRESHOLDS[2] - 1
	for ally: Dictionary in ALLIES:
		var pts: int = clampi(int(npc_bonds.get(String(ally["id"]), 0)), 0, 100)
		if pts > best_pts:
			best_pts = pts
			best = ally
	return best

class_name BestiaryDatabase
extends RefCounted
## Katalog Bestiarium & Catatan Ekologi Lapangan Benua Lumina (disusun dari pengamatan
## Pengintai Lintang, Pemburu Raka, Nimas, dan arsip Akademi Cahaya).
## Seluruh catatan bebas karakter en-dash (U+2013) dan selaras dengan kontrak kanon Benua Lumina.

const V2PortraitScript: Script = preload("res://assets/rig_3d_v2/items/v2_portrait.gd")

const ENTRIES: Array[Dictionary] = [
	# Monster Liar & Penantang (13)
	{"id": &"shroom", "res": preload("res://data/enemies/shroom.tres"), "map_key": "map_forest", "holy_weak": false},
	{"id": &"plant", "res": preload("res://data/enemies/plant.tres"), "map_key": "map_meadow", "holy_weak": false},
	{"id": &"wisp", "res": preload("res://data/enemies/wisp.tres"), "map_key": "map_lake", "holy_weak": true},
	{"id": &"ember_slime", "res": preload("res://data/enemies/ember_slime.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"skel", "res": preload("res://data/enemies/skel.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"ghost", "res": preload("res://data/enemies/ghost.tres"), "map_key": "map_deepwood", "holy_weak": true},
	{"id": &"slaver", "res": preload("res://data/enemies/slaver.tres"), "map_key": "map_road", "holy_weak": false},
	{"id": &"bandit_archer", "res": preload("res://data/enemies/bandit_archer.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"bandit_brute", "res": preload("res://data/enemies/bandit_brute.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"brute_knight", "res": preload("res://data/enemies/brute_knight.tres"), "map_key": "map_arena", "holy_weak": false},
	{"id": &"mimic", "res": preload("res://data/enemies/mimic.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"golem", "res": preload("res://data/enemies/golem.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"golemi", "res": preload("res://data/enemies/golemi.tres"), "map_key": "map_snow", "holy_weak": false},
	# Penguasa & Bos (6)
	{"id": &"squeen", "res": preload("res://data/enemies/squeen.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"slaver_captain", "res": preload("res://data/enemies/slaver_captain.tres"), "map_key": "map_deepwood", "holy_weak": false},
	{"id": &"golemk", "res": preload("res://data/enemies/golemk.tres"), "map_key": "map_cave", "holy_weak": false},
	{"id": &"samurai", "res": preload("res://data/enemies/samurai.tres"), "map_key": "map_meadow", "holy_weak": false},
	{"id": &"witch", "res": preload("res://data/enemies/witch.tres"), "map_key": "map_swamp", "holy_weak": false},
	{"id": &"kryos", "res": preload("res://data/enemies/kryos.tres"), "map_key": "map_snow", "holy_weak": false},
]

## Catatan ekologi & perilaku lapangan untuk seluruh monster, bos, dan mob penghubung Benua Lumina.
const ECOLOGY_NOTES: Dictionary = {
	&"shroom": {
		"ecology": "Jamur hutan yang semula hanya tumbuh diam di tanah lembap kini membengkak agresif karena rembesan racun dari Rawa Senja serta terganggunya tanah rimba oleh penebangan dan perburuan lumut lumen liar.",
		"behavior": "Menyemburkan spora jarak pendek saat sarang akarnya diinjak; biasanya muncul berkelompok di tepian rimba yang lumut sehatnya mulai layu.",
	},
	&"plant": {
		"ecology": "Flora pemangsa di pinggiran Padang Angin yang mengandalkan embun berurat kristal tanah. Saat pendar tanah melemah dan ladang menyempitkan populasi serangga, sulurnya mulai menyasar ternak serta pelintas.",
		"behavior": "Berakar diam di semak tinggi lalu menyabet mendadak begitu mendengar langkah kaki; paling aman dihadapi setelah sulurnya selesai menghantam.",
	},
	&"wisp": {
		"ecology": "Gumpalan pendar dari sisa resonansi kristal tua di sekitar Danau Cermin. Ketika paku segel bawah tanah stabil, mereka hanyut tenang di atas air, namun meredupnya urat kristal membuat arusnya kacau.",
		"behavior": "Melayang cepat mengitari sumber panas dan cahaya lentera pelancong; rentan terhadap jurus Cahaya yang menyelaraskan ulang gelombangnya.",
	},
	&"ember_slime": {
		"ecology": "Lendir mineral dari rekahan hangat bekas tambang tua Gua Batu. Getaran pengerukan bijih dan pecahnya urat kristal mendorong kawanan lendir ini merayap keluar hingga ke tepi jalur desa untuk menyerap sisa panas.",
		"behavior": "Menghimpun bara kecil di intinya lalu melontarkan gumpalan panas; menjatuhkan gel bara dan inti bara yang diburu para pandai besi serta perakit Balai Pemburu.",
	},
	&"skel": {
		"ecology": "Sisa tulang prajurit dan pekerja zaman Kerajaan Aurel di lorong tambang tua. Mereka tidak bangkit oleh niat jahat sendiri, melainkan terseret kebocoran daya kelam dari retakan segel di bawah gua.",
		"behavior": "Berpatroli kaku menjaga bekas persimpangan rel tambang dengan senjata berkarat; serangannya mudah dibaca bila kamu menjaga jarak sebelum membalas.",
	},
	&"ghost": {
		"ecology": "Gema batin penyintas Perang Akar yang tertahan di sekitar Reruntuhan Aurel di Hutan Dalam. Perusakan lumut lumen dan penggalian liar di sekitar reruntuhan membuat kabut arwah ini kembali gelisah.",
		"behavior": "Melayang menembus rintangan kayu dan menyergap dari sisi lengah; peka terhadap kilau jurus Cahaya yang meredakan gema kelamnya.",
	},
	&"slaver": {
		"ecology": "Anggota gerombolan Bandit Penjarah dan perampok jalanan upahan yang memeras kafilah, menjarah lumbung desa, dan menyandera warga demi tebusan. Belakangan mereka juga menerima bayaran makelar gelap untuk mencongkel serpihan kristal.",
		"behavior": "Maju berpasangan mengapit lawan di jalur sempit Jalan Raya Lama dan tepian hutan; sering mundur mengatur kuda-kuda begitu pemimpinnya terdesak.",
	},
	&"bandit_archer": {
		"ecology": "Pengintai dan pemanah komplotan Bandit Penjarah yang menjaga akses jalur gerobak gelap di Hutan Dalam. Mereka direkrut dari pemburu liar yang hafal jalan tikus rimba selatan.",
		"behavior": "Menjaga jarak aman di balik pepohonan sambil melepas panah beruntun untuk menahan pengejar; segera potong jarak geraknya agar bidikannya buyar.",
	},
	&"bandit_brute": {
		"ecology": "Algojo bertubuh raksasa di barisan depan komplotan Bandit Penjarah yang berpatroli di Hutan Dalam dan tepian Jalan Raya Lama. Zirah besi berat dan palu besinya ditempa dari rampasan tambang; saat tumbang ia sering menjatuhkan Bijih Besi.",
		"behavior": "Bertahan kokoh dengan Poise tinggi (75) sehingga tebasan ringan sulit menghentikan ayunannya. Baca ancang-ancang palu beratnya lalu lakukan Elak Sempurna untuk memicu BALAS! (+40%), atau pecahkan keseimbangannya lewat serangan berat dan reaksi elemental.",
	},
	&"brute_knight": {
		"ecology": "Petarung elit berbaja penuh di Gelanggang Kota Bawah yang disiapkan untuk menguji ketangguhan pemburu senior pada babak lanjut. Ia menggenggam pedang besar baja dan mengenakan ketopong pelat berat tanpa celah terbuka.",
		"behavior": "Memiliki Poise sangat tinggi (85) dan tahan terhadap jab ringan hingga keseimbangannya patah. Baca ayunan pedang besarnya lalu lakukan Elak Sempurna untuk memicu BALAS!, atau pecahkan Poise-nya dengan serangan berat serta jurus Sihir.",
	},
	&"mimic": {
		"ecology": "Parasit batu-kayu pemakan logam dari lorong dalam Gua Batu yang meniru peti logistik penambang serta penyelundup kristal. Banyak pemburu ceroboh tertipu saat mengejar peti jarahan.",
		"behavior": "Berpura-pura diam di tepi rel tambang sampai pengelana mendekat, lalu menerjang cepat dengan rahang besi karatan.",
	},
	&"golem": {
		"ecology": "Penjaga batu buatan Ordo Penjaga Cahaya sejak ratusan tahun lalu untuk menjaga batas Reruntuhan Aurel dan urat kristal hutan. Perburuan lumut liar dan getaran tambang memicu perintah siaga lamanya.",
		"behavior": "Melangkah berat namun melontarkan bongkahan batu dari jarak jauh; tunggu jeda setelah lemparannya untuk masuk menghantam celah tubuhnya.",
	},
	&"golemi": {
		"ecology": "Penjaga batu kuno Pegunungan Tulang Naga yang tubuhnya terbungkus lapisan es abadi. Ketika paku segel utara ikut bergetar dan badai menutup celah gunung, inti kristalnya berdenyut gelisah.",
		"behavior": "Menahan serangan fisik dengan kulit es tebal dan menyapu jalur sempit dengan hantaman dingin; serangan berelemen Api mempercepat retaknya lapisan es.",
	},
	&"squeen": {
		"ecology": "Induk koloni jamur raksasa di jantung Hutan Dalam yang tumbuh tak wajar akibat rembesan kabut Rawa Senja dan matinya hamparan lumut lumen sehat di sekitar akar reruntuhan.",
		"behavior": "Mempertahankan sarang miseliumnya dengan tembakan spora beruntun dari jarak jauh; pindahkan posisi terus-menerus di sela letupan sporanya.",
	},
	&"slaver_captain": {
		"ecology": "Komandan gerombolan Bandit Penjarah yang memimpin serbuan malam ke Desa Lumina demi menjarah lumbung dan menyandera warga. Ia bekerja di bawah Surat Kontrak Upeti bersegel gelap dari makelar kota untuk memasok serpihan kristal.",
		"behavior": "Bertarung agresif dengan ayunan tebasan berat dan sergapan maju; waspadai hentakan pembukanya sebelum membalas saat ia kehabisan napas.",
	},
	&"golemk": {
		"ecology": "Penjaga purba terbesar peninggalan Ordo Penjaga Cahaya yang dipahat untuk melindungi paku segel tambang tua Gua Batu. Ia bukan monster jahat, melainkan mesin penjaga yang mengamuk karena urat kristalnya terus dicongkel penambang liar.",
		"behavior": "Menggetarkan lantai gua lewat hantaman batu besar dan lemparan pecahan mineral; perhatikan tanda hentakannya dan manfaatkan jeda pemulihannya.",
	},
	&"samurai": {
		"ecology": "Pendekar pengembara berzirah gelap dari jalur perbatasan timur yang kerap muncul di persimpangan Padang Angin. Ia memburu petarung tangguh serta jejak pusaka lama sambil mengamati pergerakan kafilah.",
		"behavior": "Mengandalkan kecepatan tebasan presisi dan langkah potong jarak mendadak; hindari menyerbu lurus tanpa membaca ancang-ancang bilahnya.",
	},
	&"witch": {
		"ecology": "Morgath, mantan murid berbakat Akademi Cahaya yang diusir Rektor Seno dan Tetua Bram karena mendalami sihir terlarang. Kabut racunnya mencemari Sungai Senja hingga merusak tangkapan ikan Desa Pesisir saat ia terpikat bisikan dari bawah akar.",
		"behavior": "Menjaga jarak di balik kabut rawa sambil melontarkan proyektil racun dan bayangan; dekati setelah rentetan mantranya reda agar ia tak sempat mengatur ulang posisi.",
	},
	&"kryos": {
		"ecology": "Naga es purba yang tertidur di puncak Pegunungan Tulang Naga sejak berakhirnya Perang Akar. Ia terbangun bukan karena dendam pada manusia, melainkan oleh getaran retaknya paku segel bawah tanah dan padamnya obor kuno utara.",
		"behavior": "Menguasai lereng beku dengan sapuan badai dingin dan serangan jarak jauh; bergerak menyamping mengikuti irama embusannya memberi celah untuk menenangkannya.",
	},
	&"twig_doll": {
		"ecology": "Tumpukan ranting hutan yang terseret sisa pendar lumut lumen di batas rimba. Menjadi gelisah dan galak ketika semak tepi hutan dibabat pemanen liar dari kota.",
		"behavior": "Menyergap cepat dari sisi pinggir dalam kawanan kecil dua ekor; ringan dan mudah dipatahkan kuda-kudanya dengan pukulan beruntun.",
	},
	&"cloud_pudding": {
		"ecology": "Gumpalan embun padang rumput yang menyerap serbuk sari serta sisa kilau kristal udara. Biasanya jinak di pagi hari, namun angin kencang dan perubahan arus kristal membuatnya bergerombol menyengat pelintas.",
		"behavior": "Meloncat menerjang dalam kelompok kecil di padang terbuka; perhatikan ancang-ancang tarikan tubuhnya sebelum melompat.",
	},
	&"living_pebble": {
		"ecology": "Pecahan batu tambang yang menempel pada remah kristal kecil. Aktivitas penambangan liar di Gua Batu dan getaran tanah membuatnya menggelinding keluar ke jalanan berbatu.",
		"behavior": "Memiliki cangkang keras meski bertubuh mungil; senjata tumpul atau jurus elemen menembus pertahanannya jauh lebih cepat.",
	},
	&"water_drop": {
		"ecology": "Gumpalan air hidup di tepian Sungai Senja dan muara. Saat aliran hulu tercemar racun Rawa Senja atau arus danau terganggu, gerombolan kecil ini melompat ke daratan menjauhi air keruh.",
		"behavior": "Bergerak lamban namun datang berkelompok di tanah basah; serangannya singkat dan mudah dihindari dengan langkah menyamping.",
	},
	&"moss_ball": {
		"ecology": "Gumpalan lumut lumen liar yang menggulung diri demi menjaga kelembapan. Karena hamparan lumut sehat makin langka akibat pembabatan pengumpul kota, ia melontarkan spora saat merasa terancam.",
		"behavior": "Menggelinding pelan lalu menyebar spora saat terdesak; menjatuhkan spora lumut yang dibutuhkan peramu seperti Nimas.",
	},
	&"sand_blob": {
		"ecology": "Gumpalan pasir basah di tepi pantai dan cekungan pesisir yang menyimpan sisa mineral laut. Surutnya ikan dan arus teluk yang berubah memicu makhluk kecil ini merayap ke jalur pelancong.",
		"behavior": "Merayap rendah menyatu dengan pasir lalu menerjang jarak dekat; menjatuhkan pasir halus bahan kaca dan tungku.",
	},
}

const FALLBACK_RIG_PORTRAIT: Texture2D = preload("res://assets/art/monsters/esh_golem.png")
static var _rig_preview_cache: Dictionary = {}


const BRANCH_ECOLOGY_FLAG_ORDER: Array[String] = [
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

const BRANCH_ECOLOGY_UPDATES: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"summary": "Catatan Lintang (Audit Pajak): Antrean gerobak gandum yang melambat di koridor barat menarik kawanan perampok jalanan dan flora pemangsa ke pinggiran Padang Angin.",
		"entries": {
			&"slaver": "Pemeriksaan gerbang yang melambat selama audit pajak membuat gerobak gandum lebih lama berhenti di tepi jalan sehingga kerap diincar Bandit Penjarah.",
			&"plant": "Lahan tepi Padang Angin yang lebih sering disinggahi gerobak antre memancing sulur flora pemangsa di batas ladang.",
		},
	},
	"bm1_kuota_kompromi_aktif": {
		"summary": "Catatan Lintang (Kuota Kompromi): Lalu lintas kafilah pangan yang kembali teratur mendorong satwa liar dan pemangsa menjauh dari jalan utama menuju semak pinggiran.",
		"entries": {
			&"cloud_pudding": "Jadwal gerobak gandum yang teratur di Padang Angin membuat gumpalan embun padang lebih sering bergeser ke perbukitan sepi.",
			&"slaver": "Rombongan kafilah yang berangkat serempak mengikuti jadwal kuota membuat gerombolan perampok lebih jarang berani menyergap di siang hari.",
		},
	},
	"bm1_jalur_pangan_terbuka": {
		"summary": "Catatan Lintang (Jalur Pangan): Pengawalan bergilir petani barat dan warga di jalan tikus mengurangi penyergapan bandit kecil, namun razia gerbang mendorong perampok ke tepi rimba.",
		"entries": {
			&"bandit_archer": "Razia gerbang yang ketat memaksa pemanah bandit mundur lebih jauh ke balik pepohonan Hutan Dalam dan jalur samping.",
			&"bandit_brute": "Algojo bandit makin sering muncul di tikungan sepi yang dihindari rombongan pangan rakyat.",
		},
	},
	"bm2_kontrak_galih_aktif": {
		"summary": "Catatan Lintang (Kontrak Desa): Munculnya pengumpul liar di pinggiran Hutan Lumina mengusik sarang jamur, ranting hidup, dan lumut liar di batas rimba selatan.",
		"entries": {
			&"twig_doll": "Maraknya pengumpul liar di pinggir Hutan Lumina sejak kontrak desa berjalan membuat ranting hidup lebih sering menyergap pelintas.",
			&"moss_ball": "Hamparan lumut lumen yang diinjak pengumpul swasta membuat gumpalan lumut liar lebih cepat menyebarkan spora bertahan.",
			&"shroom": "Gangguan tanah di batas hutan selatan memancing jamur hutan bergeser mendekati jalur ronda Pemburu Raka.",
		},
	},
	"bm2_jalur_tikus_disegel": {
		"summary": "Catatan Lintang (Jalan Tikus Disegel): Terputusnya rute penyelundupan kristal timur menenangkan tepi hutan dan memutus pasokan bagi sisa komplotan Bandit Penjarah.",
		"entries": {
			&"slaver": "Penyegelan jalan tikus timur oleh Kapten Bratasena memutus upah gelap makelar sehingga komplotan bandit kian terdesak di jalur luar.",
			&"bandit_archer": "Bekas jalur gerobak gelap yang disegel membuat pemanah bandit kehilangan rute pelarian cepat di tepi timur.",
			&"slaver_captain": "Terputusnya suplai makelar timur melemahkan pengaruh sisa jaringan Komandan Bandit di sekitar Hutan Dalam.",
		},
	},
	"bm2_peti_bertanda_dilacak": {
		"summary": "Catatan Lintang (Peti Bertanda Dilacak): Berkurangnya pengerukan gelap di lorong tambang mulai meredakan getaran Gua Batu, meski parasit peniru peti masih bersembunyi di rel tua.",
		"entries": {
			&"mimic": "Peti logistik tambang yang ditinggalkan tergesa-gesa usai penggerebekan makelar dimanfaatkan parasit batu-kayu sebagai tempat menyamar baru.",
			&"ember_slime": "Menurunnya pencongkelan liar di Gua Batu perlahan mengurangi kawanan lendir bara yang merayap ke luar mulut gua.",
			&"living_pebble": "Getaran rel tambang yang mulai mereda membuat pecahan batu hidup lebih jarang menggelinding ke jalan raya.",
		},
	},
	"bm3_ekologi_pulih_keras": {
		"summary": "Catatan Nimas & Lintang (Ekologi Pulih): Penyitaan peti kristal dan penghentian panen liar menenangkan lumut lumen, perairan Sungai Senja, serta pendar di sekitar Danau Cermin.",
		"entries": {
			&"moss_ball": "Berhentinya pembabatan liar di lereng Desa Rempah membuat koloni lumut lumen pulih dan tidak lagi seagresif sebelumnya.",
			&"water_drop": "Air Sungai Senja dan teluk selatan yang berangsur jernih mengurangi gerombolan tetes air gelisah yang melompat ke daratan.",
			&"sand_blob": "Ketenangan perairan Desa Pesisir tanpa sekoci malam meredakan pergerakan gumpalan pasir pantai.",
			&"shroom": "Pulihnya hamparan lumut sehat di tepi rimba perlahan menekan perluasan spora jamur agresif dari arah rawa.",
		},
	},
	"bm3_manifes_timur_terbuka": {
		"summary": "Catatan Kinanti (Manifes Timur): Pertukaran catatan gejala dua benua memperjelas hubungan antara arus kristal laut, Lentera Liar, dan perilaku makhluk anomali pesisir.",
		"entries": {
			&"wisp": "Perbandingan data Benua Timur menunjukkan gelisahnya gumpalan pendar di Danau Cermin mengikuti irama melemahnya urat kristal lintas laut.",
			&"sand_blob": "Catatan pelaut timur di Desa Pesisir menandai gumpalan pasir gelisah sebagai pertanda dini bergesernya arus mineral teluk.",
			&"witch": "Salinan arsip timur mengonfirmasi bahwa kabut racun Morgath memperparah gejala pelapukan alami yang juga melanda pantai seberang.",
		},
	},
	"bm_nota_widya_diam": {
		"summary": "Catatan Kinanti (Nota Diam): Lolosnya satu peti kristal bercap kuningan memicu denyut getaran singkat di sektor timur yang sempat mengusik makhluk peka resonansi.",
		"entries": {
			&"wisp": "Malam saat satu peti bercap kuningan lolos dari gerbang, kawanan pendar liar di perairan timur sempat berkerumun gelisah.",
			&"ghost": "Getaran tipis dari perpindahan kristal tanpa segel Akademi membuat kabut arwah di Reruntuhan Aurel lebih mudah terpancing.",
		},
	},
	"bm_nota_bratasena_buka": {
		"summary": "Catatan Lintang (Peti Disita Gerbang): Penyitaan terbuka peti gelap di Gerbang Kota memukul jaringan pengawal bayaran liar dan mendorong pengawasan ketat di sekitar jalur tambang.",
		"entries": {
			&"slaver": "Pembongkaran peti bercap kuningan di gerbang membuat makelar menunda kontrak gelap sehingga perampok beralih mengincar pelancong lengah.",
			&"mimic": "Pemeriksaan peti ketat di gerbang mengingatkan pemburu agar selalu mengetuk peti tak bertanda sebelum membukanya di Gua Batu.",
		},
	},
	"bm_buku_publikasi_terbuka": {
		"summary": "Catatan Kinanti & Lintang (Buku Terbuka): Data paku segel yang dipublikasikan secara terbuka memungkinkan Balai Pemburu memetakan sarang golem, wisp, dan makhluk anomali secara akurat.",
		"entries": {
			&"golem": "Berkat publikasi buku data paku segel, pemburu kini tahu bahwa golem penjaga hanya mengamuk bila urat kristal di sekitar reruntuhan diganggu.",
			&"golemk": "Catatan terbuka Akademi menegaskan Golem Purba Gua Batu bereaksi terhadap pengerukan liar, bukan menyerang tanpa sebab.",
			&"skel": "Pemetaan celah daya kelam dalam buku Kinanti membantu regu patroli menghindari lorong aktif rangka kuno.",
		},
	},
	"bm_buku_protokol_terkendali": {
		"summary": "Catatan Rektor Seno (Protokol Terkendali): Riset senyap Akademi dan Benua Timur menjaga jalur umum bebas pemburu amatir yang nekat memprovokasi monster penjaga kuno.",
		"entries": {
			&"golemi": "Pembatasan kabar retakan segel utara mencegah penambang nekat naik ke Puncak Beku dan memancing amukan golem es.",
			&"kryos": "Protokol senyap Akademi menjaga lereng utara tetap lengang agar getaran baru tidak kembali mengusik ketenangan Naga Es Kryos.",
		},
	},
	"bm_sendaru_reformasi_cakra": {
		"summary": "Catatan Balai (Reformasi Sukarela): Regu bantu sukarela Balai Pemburu mengisi pos jalur utara sambil menekan jumlah pemuda putus asa yang terjerumus ke komplotan bandit.",
		"entries": {
			&"bandit_brute": "Berhentinya wajib militer paksa mengurangi jumlah pelarian yang bergabung dengan barisan bandit di Hutan Dalam.",
			&"samurai": "Pendekar pengembara di persimpangan Padang Angin tampak lebih sering mengamati regu sukarela Balai yang menggantikan patroli rutin.",
		},
	},
	"bm_sendaru_pasokan_gandewa": {
		"summary": "Catatan Balai (Pasokan Gandewa): Patroli padat Garda Surya mengamankan poros Jalan Raya Lama, namun derap kereta logistik mendorong satwa agresif ke ladang tepian dan lereng utara.",
		"entries": {
			&"plant": "Derap rombongan ransum di poros utama mendorong hama dan sulur pemangsa menepi ke pinggiran Padang Angin.",
			&"squeen": "Pergerakan patroli besar di luar rimba membuat koloni jamur raksasa bertahan kian rapat di jantung Hutan Dalam.",
			&"golemi": "Lalu lintas pasokan menuju Benteng Sendaru di utara menuntut pengawal ekstra waspada terhadap golem es di celah berbatu.",
		},
	},
	"bm_balai_mandiri_koperasi": {
		"summary": "Catatan Balai (Koperasi Mandiri): Tanggapan cepat regu Balai Tapak Senja menekan hama rimba dan ladang di lima desa, meski Perakit Lingga mengingatkan pemburu menjaga ketajaman bilah di tengah dana bengkel yang tipis.",
		"entries": {
			&"shroom": "Regu koperasi Balai cepat memangkas sarang jamur agresif di pinggir jalur desa sebelum sporanya meluas ke kebun warga.",
			&"twig_doll": "Ronda rutin Balai atas panggilan lima desa membuat ranting hidup di batas Hutan Lumina lebih jarang menyergap pencari kayu.",
			&"plant": "Pembersihan cepat di tepian Padang Angin melindungi pagar ladang gandum, meski pemburu harus menghemat pelumas bilah dan perban.",
		},
	},
	"bm_balai_piagam_garnisun": {
		"summary": "Catatan Balai (Piagam Garnisun): Regu Balai berbaja baru dan Garnisun meredam bandit poros utama serta ancaman perbatasan utara, tetapi hama di tepi desa kecil sempat berkembang lebih leluasa saat menunggu giliran patroli.",
		"entries": {
			&"bandit_archer": "Patroli terpadu pemburu berpiagam dan Garnisun mendorong pemanah bandit menjauh dari Jalan Raya Lama dan pos perbatasan.",
			&"bandit_brute": "Zirah baja baru dari Piagam Garnisun memudahkan regu Balai mematahkan barisan algojo bandit di koridor strategis utara.",
			&"golemi": "Penempatan regu Balai di pos perbatasan utara mempercepat peringatan dini bila golem es bergeser mendekati jalur logistik.",
		},
	},
	"bm_kuil_rawat_warga": {
		"summary": "Catatan Lintang & Pertapa Sura (Rawat Lentera Warga): Panduan terbuka Pendeta Elian membantu warga lima desa merawat pelita dan menjauhkan makhluk peka gelap dari batas kampung, tetapi Balai mewaspadai pemburu liar yang mengincar serpihan di bengkel desa.",
		"entries": {
			&"wisp": "Pelita tepi kampung yang dirawat mandiri oleh perajin lima desa membuat pendar liar di sekitar Danau Cermin dan Sungai Senja lebih jarang tersesat ke permukiman.",
			&"ghost": "Catatan tanda retakan akar dari Pertapa Sura membantu warga dan pemburu menghindari titik kabut arwah di sekitar reruntuhan tanpa memicu gangguan baru.",
			&"slaver": "Beredarnya serpihan cadangan di bengkel desa membuat kawanan bandit penjarah sesekali mengintai jalur luar sehingga ronda malam tetap diperketat.",
		},
	},
	"bm_kuil_jaga_katedral": {
		"summary": "Catatan Kinanti & Lingga (Penjagaan Katedral): Pemusatan stok serpihan di Katedral dan Akademi meredam penjarah liar di sekitar jalur kuil dan menstabilkan lentera kota, namun pelita redup di desa pinggiran memancing makhluk malam mendekati pagar ladang.",
		"entries": {
			&"wisp": "Lentera Kota Lumina yang dikalibrasi stabil oleh Katedral dan Akademi menekan kerumunan pendar liar di gerbang, tetapi tepian desa luar yang menunggu kuota lebih sering disambangi cahaya liar.",
			&"mimic": "Pengetatan gudang serpihan Katedral memukul penyelundup liar di Gua Batu, meski peti tak bertanda yang ditinggal penjarah masih kerap disamarkan monster tiruan.",
			&"golem": "Menurunnya penjarahan serpihan di sekitar jalur kuil dan reruntuhan membuat golem penjaga lebih tenang dan jarang terusik oleh penambang amatir.",
		},
	},
}


static func _clean_dashes(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


## Mengembalikan daftar catatan ekologi lapangan aktif dari 18 flag Okta-Quest.
## Mengembalikan [] bila gs == null atau 0 flag cabang aktif.
static func active_branch_ecology_notes(gs: GameStateStore) -> Array[String]:
	var out: Array[String] = []
	if gs == null:
		return out
	for flag_key: String in BRANCH_ECOLOGY_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var rec: Dictionary = BRANCH_ECOLOGY_UPDATES.get(flag_key, {}) as Dictionary
		var summary: String = str(rec.get("summary", ""))
		if not summary.is_empty():
			out.append(_clean_dashes(summary))
	return out


## Mengembalikan catatan dampak 18 flag Okta-Quest terhadap entri monster/bos tertentu.
## Mengembalikan "" bila gs == null, 0 flag aktif, atau tidak ada dampak langsung pada entry_id.
static func branch_ecology_note(entry_id: StringName, gs: GameStateStore) -> String:
	if gs == null or entry_id == &"":
		return ""
	var notes: PackedStringArray = PackedStringArray()
	for flag_key: String in BRANCH_ECOLOGY_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var rec: Dictionary = BRANCH_ECOLOGY_UPDATES.get(flag_key, {}) as Dictionary
		var entries_dict: Dictionary = rec.get("entries", {}) as Dictionary
		if entries_dict.has(entry_id):
			var line: String = str(entries_dict.get(entry_id, ""))
			if not line.is_empty():
				notes.append(_clean_dashes(line))
	if notes.is_empty():
		return ""
	return _clean_dashes(" ".join(notes))


static func ecology_note_for(enemy_id: StringName) -> String:
	var rec: Dictionary = ECOLOGY_NOTES.get(enemy_id, {}) as Dictionary
	return str(rec.get("ecology", ""))


static func behavior_note_for(enemy_id: StringName) -> String:
	var rec: Dictionary = ECOLOGY_NOTES.get(enemy_id, {}) as Dictionary
	return str(rec.get("behavior", ""))


static func field_summary_for(enemy_id: StringName) -> String:
	var eco: String = ecology_note_for(enemy_id)
	var beh: String = behavior_note_for(enemy_id)
	if eco.is_empty():
		return beh
	if beh.is_empty():
		return eco
	return "%s %s" % [eco, beh]


static func _pixel_kit_preview_texture(rig_skin: String) -> Texture2D:
	var resolved: String = str(EnemyBase.PIXEL_KIT_SKIN_UPGRADES.get(rig_skin, rig_skin))
	if _rig_preview_cache.has(resolved):
		return _rig_preview_cache[resolved] as Texture2D
	if EnemyBase.V2_ENEMY_SKINS.has(resolved):
		var v2_tex: Texture2D = V2PortraitScript.for_skin(resolved)
		if v2_tex != null:
			_rig_preview_cache[resolved] = v2_tex
			return v2_tex
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % resolved
	var sheet_path: String = "res://assets/rig/%s/sheet.png" % resolved
	if not FileAccess.file_exists(meta_path) or not ResourceLoader.exists(sheet_path):
		return null
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(meta_path))
	if not (parsed is Dictionary):
		return null
	var meta: Dictionary = parsed as Dictionary
	var sheet_tex: Texture2D = ResourceLoader.load(sheet_path) as Texture2D
	if sheet_tex == null:
		return null
	var region: Rect2 = Rect2(0.0, 0.0, float(int(meta.get("cell", 88))), float(int(meta.get("cell", 88))))
	if meta.has("packed") and meta.has("rects"):
		var packed: Dictionary = meta["packed"] as Dictionary
		var rects: Array = meta["rects"] as Array
		if packed.has("S_idle"):
			var idx_list: Array = packed["S_idle"] as Array
			if not idx_list.is_empty():
				var r: Array = rects[int(idx_list[0])] as Array
				region = Rect2(float(r[1]), float(r[2]), maxf(1.0, float(r[3])), maxf(1.0, float(r[4])))
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = sheet_tex
	at.region = region
	_rig_preview_cache[resolved] = at
	return at


static func is_discovered(gs: GameStateStore, entry: Dictionary) -> bool:
	if gs == null:
		return false
	var eid: StringName = entry["id"] as StringName
	if gs.get_enemy_kills(eid) > 0:
		return true
	var ed: EnemyData = entry["res"] as EnemyData
	if ed != null and ed.is_boss and not String(ed.boss_flag).is_empty():
		if bool(gs.get_flag(ed.boss_flag, false)):
			return true
	return false


static func effective_kills(gs: GameStateStore, entry: Dictionary) -> int:
	if gs == null:
		return 0
	var eid: StringName = entry["id"] as StringName
	var k: int = gs.get_enemy_kills(eid)
	if k > 0:
		return k
	var ed: EnemyData = entry["res"] as EnemyData
	if ed != null and ed.is_boss and not String(ed.boss_flag).is_empty():
		if bool(gs.get_flag(ed.boss_flag, false)):
			return 1
	return 0


static func discovered_count(gs: GameStateStore) -> int:
	var n: int = 0
	for entry: Dictionary in ENTRIES:
		if is_discovered(gs, entry):
			n += 1
	return n


static func preview_texture(ed: EnemyData) -> Texture2D:
	if ed == null:
		return null
	if not ed.rig_skin.is_empty():
		var rig_preview: Texture2D = _pixel_kit_preview_texture(ed.rig_skin)
		if rig_preview != null:
			return rig_preview
	var tex: Texture2D = ed.sprite_sheet
	var fsize: Vector2i = ed.frame_size
	if tex == null:
		tex = FALLBACK_RIG_PORTRAIT
		fsize = Vector2i(204, 136)
	var at: AtlasTexture = AtlasTexture.new()
	at.atlas = tex
	at.region = Rect2(0.0, 0.0, float(fsize.x), float(fsize.y))
	return at

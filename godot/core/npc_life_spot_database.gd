class_name NpcLifeSpotDatabase
extends RefCounted
## "Benda aktif" & celotehan kehidupan harian per wilayah untuk NPC ala Sims: tiap benda menawarkan aktivitas
## yang memenuhi kebutuhan serta menyediakan pool celotehan lingkungan yang membumi per wilayah & spot.
## Koordinat lokal peta (sama seperti NpcScheduleDatabase). Semua titik "slots"/"approach"/"door"/"points" dijamin
## bebas collision untuk badan NPC; "seats" boleh di dalam bangku karena collision NPC dimatikan saat duduk.
##
## Kolom spot:
##   id, kind (bench|well|stall|inn|watch|shelter|home|stroll), label (teks aktivitas)
##   needs     : {need: pemulihan per jam game} - need in hunger, energy, social, fun
##   slots     : titik berdiri (satu NPC per titik); facing: arah per titik; poses: pose acak saat beraktivitas
##   seats     : (bench) titik duduk; approach: titik berdiri di depan kursi; seat_node: SeatInteractable (path dari root peta)
##   door      : (inn/home) titik pintu, NPC memudar masuk; capacity: jumlah NPC di dalam
##   points    : (stroll) titik jalan-jalan
##   open      : jam buka [mulai, selesai) (boleh melewati tengah malam)
##   shelter   : true = boleh dipakai berteduh saat hujan
##   duration  : rentang lama aktivitas (jam game)
##   min_need  : hanya dipilih di waktu bebas bila kebutuhan ≥ nilai ini (mis. rumah siang hari hanya saat capek)

const SPOTS: Dictionary = {
	"village": [
		{
			"id": "bench_market", "kind": "bench", "label": "Duduk santai di bangku timur sambil bertukar kabar",
			"needs": {"energy": 0.5, "social": 0.7, "fun": 0.2},
			"seats": [Vector2(697, 564), Vector2(711, 564)], "approach": [Vector2(697, 578), Vector2(711, 578)],
			"seat_node": "YSorted/BenchMarket/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.6, 1.3),
		},
		{
			"id": "bench_north", "kind": "bench", "label": "Istirahat di bangku utara dekat rumah Tetua Bram",
			"needs": {"energy": 0.6, "social": 0.6},
			"seats": [Vector2(583, 478), Vector2(597, 478)], "approach": [Vector2(583, 504), Vector2(597, 504)],
			"seat_node": "YSorted/BenchPlazaN/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.6, 1.2),
		},
		{
			"id": "bench_plaza", "kind": "bench", "label": "Duduk menikmati angin di bangku alun-alun",
			"needs": {"energy": 0.6, "social": 0.4},
			"seats": [Vector2(576, 880)], "approach": [Vector2(588, 898)],
			"seat_node": "YSorted/BenchPlazaE/SeatInteractable", "facing": ["down"],
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "plaza_chat", "kind": "well", "label": "Berbincang soal panen & cuaca di alun-alun",
			"needs": {"social": 0.9, "fun": 0.35},
			"slots": [Vector2(492, 608), Vector2(532, 608), Vector2(512, 618)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "nod", "wave"], "icon": "social",
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "stall", "kind": "stall", "label": "Mengecek stok harian di kios Bu Sari",
			"needs": {"hunger": 0.9, "fun": 0.3, "social": 0.3},
			"slots": [Vector2(622, 514), Vector2(636, 516), Vector2(650, 514)], "facing": ["up", "up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(7.0, 20.0),
			"duration": Vector2(0.3, 0.7),
		},
		{
			"id": "inn", "kind": "inn", "label": "Menyantap sup hangat di Kedai Daun Emas",
			"needs": {"hunger": 1.2, "social": 0.3},
			"min_need": {"hunger": 0.5},
			"door": Vector2(701, 444), "capacity": 6, "open": Vector2(6.0, 23.0), "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "inn_porch", "kind": "shelter", "label": "Ngobrol hangat di serambi Kedai Daun Emas",
			"needs": {"energy": 0.45, "social": 0.75},
			"slots": [Vector2(690, 434), Vector2(714, 434)], "facing": ["right", "left"],
			"poses": ["drink", "talk_gesture", "laugh"], "shelter": true, "open": Vector2(6.0, 22.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "smith_watch", "kind": "watch", "label": "Menonton Pak Besi menempa perkakas di bengkel",
			"needs": {"fun": 1.0, "social": 0.2},
			"slots": [Vector2(835, 846), Vector2(856, 846), Vector2(898, 846)], "facing": ["right", "left", "up"],
			"poses": ["idle", "nod", "clap"], "open": Vector2(6.5, 19.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "garden_visit", "kind": "watch", "label": "Menyapa Pak Darto di tepi kebun desa",
			"needs": {"social": 0.65, "fun": 0.55},
			"slots": [Vector2(886, 296), Vector2(886, 326)], "facing": ["right", "right"],
			"poses": ["wave", "talk_gesture", "nod"], "open": Vector2(6.5, 18.5),
			"duration": Vector2(0.35, 0.7),
		},
		{
			"id": "cart_chat", "kind": "watch", "label": "Bertukar kabar angkutan desa di tepi alun-alun",
			"needs": {"social": 0.7, "fun": 0.3},
			"slots": [Vector2(552, 524), Vector2(576, 524)], "facing": ["right", "left"],
			"poses": ["talk_gesture", "laugh", "lean"], "open": Vector2(6.5, 20.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "tree_west", "kind": "shelter", "label": "Rehat di bawah pohon",
			"needs": {"energy": 0.6, "fun": 0.3},
			"slots": [Vector2(114, 938), Vector2(146, 938), Vector2(130, 948)], "facing": ["right", "left", "down"],
			"poses": ["idle", "stretch", "yawn", "lean"], "shelter": true,
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "tree_south", "kind": "shelter", "label": "Berteduh di bawah pohon",
			"needs": {"energy": 0.5, "fun": 0.3},
			"slots": [Vector2(120, 942), Vector2(152, 942), Vector2(168, 938)], "facing": ["right", "left", "down"],
			"poses": ["idle", "stretch", "yawn"], "shelter": true,
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "stroll", "kind": "stroll", "label": "Jalan-jalan keliling desa",
			"needs": {"fun": 0.7, "social": 0.45},
			"points": [
				Vector2(512, 140), Vector2(512, 340), Vector2(512, 510), Vector2(512, 716), Vector2(300, 340),
				Vector2(650, 510), Vector2(800, 510), Vector2(24, 700), Vector2(760, 520), Vector2(760, 898),
				Vector2(620, 898), Vector2(300, 608), Vector2(200, 608), Vector2(474, 656), Vector2(550, 656),
				Vector2(500, 898), Vector2(680, 520), Vector2(343, 340),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{
			"id": "ranch_visit", "kind": "watch", "label": "Melihat ternak di kandang desa",
			"needs": {"social": 0.55, "fun": 0.65},
			"slots": [Vector2(276, 278), Vector2(369, 290)], "facing": ["right", "up"],
			"poses": ["idle", "wave", "nod", "talk_gesture"], "open": Vector2(6.5, 19.0),
			"duration": Vector2(0.35, 0.7),
		},
		{"id": "home_a", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(176, 567), "capacity": 4},
		{"id": "home_b", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(200, 259), "capacity": 4},
		{"id": "home_d", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(343, 567), "capacity": 4},
		{"id": "home_e", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(323, 892), "capacity": 4},
		{"id": "home_f", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(176, 567), "capacity": 4},
		{"id": "home_g", "kind": "home", "label": "Di rumah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(896, 804), "capacity": 4},
		{"id": "home_elder", "kind": "home", "label": "Pulang ke rumah tetua", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(512, 86), "capacity": 2},
		{"id": "home_smith", "kind": "home", "label": "Di bengkel", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(876, 846), "capacity": 2},
	],

	"kgate": [
		{
			"id": "kgate_table1", "kind": "bench", "label": "Duduk santai di meja kedai",
			"needs": {"energy": 0.6, "social": 0.75, "hunger": 0.3},
			"seats": [Vector2(923, 630), Vector2(937, 630)], "approach": [Vector2(923, 644), Vector2(937, 644)],
			"seat_node": "YSorted/TavernTable1/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "kgate_table2", "kind": "bench", "label": "Berbincang di meja kedai gerbang",
			"needs": {"energy": 0.55, "social": 0.8, "fun": 0.25},
			"seats": [Vector2(1008, 630), Vector2(1022, 630)], "approach": [Vector2(1008, 644), Vector2(1022, 644)],
			"seat_node": "YSorted/TavernTable2/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "kgate_fountain", "kind": "well", "label": "Bertukar kabar pemburu dekat air mancur Balai",
			"needs": {"hunger": 0.4, "social": 0.85, "fun": 0.3},
			"slots": [Vector2(1074, 474), Vector2(1122, 474), Vector2(1098, 492)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "drink", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kgate_well", "kind": "well", "label": "Minum segar di sumur gerbang",
			"needs": {"hunger": 0.65, "social": 0.55},
			"slots": [Vector2(1160, 472), Vector2(1192, 472)], "facing": ["right", "left"],
			"poses": ["drink", "talk_gesture", "stretch"], "icon": "drink",
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kgate_board", "kind": "watch", "label": "Membaca warta & papan kontrak Balai Pemburu",
			"needs": {"fun": 0.85, "social": 0.45},
			"slots": [Vector2(1180, 664), Vector2(1220, 638)], "facing": ["up", "up"],
			"poses": ["read", "talk_gesture", "nod"],
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kgate_tavern", "kind": "inn", "label": "Makan & minum di kedai gerbang",
			"needs": {"hunger": 1.2, "social": 0.45, "energy": 0.35},
			"min_need": {"hunger": 0.45},
			"door": Vector2(1065, 356), "capacity": 6, "open": Vector2(6.0, 23.5), "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kgate_east_tables", "kind": "stall", "label": "Mampir minum di pos timur",
			"needs": {"hunger": 0.85, "social": 0.55},
			"slots": [Vector2(1690, 232), Vector2(1760, 232)], "facing": ["up", "up"],
			"poses": ["drink", "eat", "talk_gesture"], "open": Vector2(6.0, 22.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kgate_stable", "kind": "watch", "label": "Menengok kereta & kuda gerbang",
			"needs": {"fun": 0.75, "social": 0.45},
			"slots": [Vector2(1532, 626), Vector2(1588, 626)], "facing": ["right", "left"],
			"poses": ["talk_gesture", "nod", "lean"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.35, 0.7),
		},
		{
			"id": "kgate_tent_shelter", "kind": "shelter", "label": "Berteduh di pos kafilah",
			"needs": {"energy": 0.6, "social": 0.4},
			"slots": [Vector2(1748, 466), Vector2(1804, 466)], "facing": ["right", "left"],
			"poses": ["idle", "stretch", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kgate_caravan_bench", "kind": "bench", "label": "Menunggu kabar kafilah di beranda pos gerbang",
			"needs": {"energy": 0.65, "social": 0.6},
			"seats": [Vector2(1814, 506), Vector2(1834, 506)], "approach": [Vector2(1814, 524), Vector2(1834, 524)],
			"seat_node": "YSorted/CaravanStation/CaravanWaitBench/SeatLeft", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "kgate_gar_hall", "kind": "well", "label": "Berkoordinasi patroli di depan aula garnisun",
			"needs": {"social": 0.85, "energy": 0.55, "fun": 0.4},
			"slots": [Vector2(360, 275), Vector2(405, 275)], "facing": ["right", "left"],
			"poses": ["talk_gesture", "salute", "nod", "drink"], "icon": "social",
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kgate_gar_rest", "kind": "shelter", "label": "Beristirahat di tenda garnisun",
			"needs": {"energy": 0.8, "hunger": 0.65, "social": 0.45},
			"slots": [Vector2(170, 736), Vector2(570, 736)], "facing": ["down", "down"],
			"poses": ["drink", "eat", "stretch", "lean"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kgate_stroll", "kind": "stroll", "label": "Jalan-jalan di distrik gerbang",
			"needs": {"fun": 0.75, "social": 0.4},
			"points": [
				Vector2(1300, 120), Vector2(1300, 280), Vector2(1300, 440), Vector2(1300, 580),
				Vector2(1140, 240), Vector2(960, 240), Vector2(1020, 420), Vector2(1150, 540),
				Vector2(1460, 250), Vector2(1620, 270), Vector2(1420, 440), Vector2(1500, 580),
				Vector2(1080, 650), Vector2(960, 472),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "kgate_home_w1", "kind": "home", "label": "Di rumah barat gerbang", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(860, 192), "capacity": 4},
		{"id": "kgate_home_barak", "kind": "home", "label": "Di barak gerbang", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(870, 356), "capacity": 4},
		{"id": "kgate_home_e1", "kind": "home", "label": "Di penginapan timur gerbang", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1595, 456), "capacity": 4},
		{"id": "kgate_home_e2", "kind": "home", "label": "Di rumah timur gerbang", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1668, 566), "capacity": 4},
	],

	"kpasar": [
		{
			"id": "kpasar_fountain", "kind": "well", "label": "Berkumpul di Patung Pendiri Akademi",
			"needs": {"social": 0.95, "hunger": 0.35, "fun": 0.4},
			"slots": [Vector2(768, 684), Vector2(832, 684), Vector2(788, 696), Vector2(812, 696)],
			"facing": ["right", "left", "up", "up"],
			"poses": ["talk_gesture", "laugh", "idle", "wave"], "icon": "social",
			"duration": Vector2(0.4, 0.9),
		},
		{
			"id": "kpasar_stall_nw", "kind": "stall", "label": "Belanja di lapak barat laut",
			"needs": {"hunger": 0.85, "fun": 0.45, "social": 0.35},
			"slots": [Vector2(500, 514), Vector2(598, 514)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(6.5, 20.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_stall_ne", "kind": "stall", "label": "Belanja di lapak timur laut",
			"needs": {"hunger": 0.85, "fun": 0.45, "social": 0.35},
			"slots": [Vector2(1002, 514), Vector2(1100, 514)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(6.5, 20.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_stall_sw", "kind": "stall", "label": "Belanja sayur di pasar selatan",
			"needs": {"hunger": 0.9, "social": 0.4},
			"slots": [Vector2(495, 814), Vector2(595, 814)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"], "open": Vector2(6.5, 20.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_stall_se", "kind": "stall", "label": "Mengecek harga rempah & herba di lapak tenggara",
			"needs": {"hunger": 0.85, "fun": 0.4, "social": 0.35},
			"slots": [Vector2(1005, 814), Vector2(1105, 814)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(6.5, 20.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_bakery", "kind": "stall", "label": "Membeli roti gandum hangat di toko roti pasar",
			"needs": {"hunger": 1.0, "fun": 0.3},
			"slots": [Vector2(1152, 286), Vector2(1184, 286)], "facing": ["up", "up"],
			"poses": ["eat", "nod", "talk_gesture"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.35, 0.7),
		},
		{
			"id": "kpasar_auction", "kind": "watch", "label": "Menyaksikan lelang harian & kabar stok Pasar",
			"needs": {"fun": 0.95, "social": 0.55},
			"slots": [Vector2(724, 412), Vector2(756, 412), Vector2(786, 412)], "facing": ["up", "up", "up"],
			"poses": ["idle", "nod", "clap", "talk_gesture"], "open": Vector2(8.0, 18.5),
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kpasar_smith_watch", "kind": "watch", "label": "Melihat tempaan pandai besi kota",
			"needs": {"fun": 0.85, "social": 0.35},
			"slots": [Vector2(928, 558), Vector2(962, 558)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"], "open": Vector2(6.5, 19.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_inn", "kind": "inn", "label": "Makan di Penginapan Kota",
			"needs": {"hunger": 1.25, "energy": 0.45, "social": 0.35},
			"min_need": {"hunger": 0.45},
			"door": Vector2(432, 286), "capacity": 8, "open": Vector2(6.0, 23.5), "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kpasar_shelter_apothecary", "kind": "shelter", "label": "Berteduh di serambi apotek",
			"needs": {"energy": 0.55, "social": 0.4},
			"slots": [Vector2(404, 1116), Vector2(436, 1116)], "facing": ["right", "left"],
			"poses": ["idle", "talk_gesture", "stretch"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kpasar_stroll", "kind": "stroll", "label": "Berjalan keliling Pasar Lumina",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(800, 180), Vector2(800, 340), Vector2(800, 480), Vector2(800, 740),
				Vector2(800, 960), Vector2(540, 340), Vector2(1060, 340), Vector2(360, 620),
				Vector2(560, 620), Vector2(1040, 620), Vector2(1240, 620), Vector2(540, 910),
				Vector2(1060, 910), Vector2(680, 720), Vector2(920, 720), Vector2(432, 340),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "kpasar_home_nw", "kind": "home", "label": "Di rumah pasar barat laut", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(600, 284), "capacity": 4},
		{"id": "kpasar_home_ne", "kind": "home", "label": "Di rumah pasar timur laut", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(938, 284), "capacity": 4},
		{"id": "kpasar_home_sw", "kind": "home", "label": "Di rumah pasar barat daya", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(592, 1116), "capacity": 4},
		{"id": "kpasar_home_se", "kind": "home", "label": "Di rumah pasar tenggara", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(944, 1116), "capacity": 4},
	],

	"kakademi": [
		{
			"id": "acad_main_plaza", "kind": "well", "label": "Berdiskusi soal pendar lentera di pelataran utama",
			"needs": {"social": 0.9, "fun": 0.45},
			"slots": [Vector2(664, 540), Vector2(704, 540), Vector2(744, 540), Vector2(704, 568)],
			"facing": ["right", "down", "left", "up"],
			"poses": ["talk_gesture", "read", "nod", "laugh"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "acad_medallion", "kind": "watch", "label": "Berkumpul & berlatih di plaza medali",
			"needs": {"fun": 0.9, "social": 0.75},
			"slots": [Vector2(664, 780), Vector2(704, 760), Vector2(744, 780), Vector2(704, 806)],
			"facing": ["right", "down", "left", "up"],
			"poses": ["talk_gesture", "laugh", "stretch", "clap"],
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "acad_cafe", "kind": "stall", "label": "Minum teh & ngobrol di kafe Pusat Pelajar",
			"needs": {"hunger": 0.9, "social": 0.75, "energy": 0.35},
			"slots": [Vector2(1032, 742), Vector2(1096, 736), Vector2(1160, 742)],
			"facing": ["up", "up", "left"],
			"poses": ["drink", "eat", "talk_gesture", "laugh"], "open": Vector2(6.5, 21.5),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "acad_sc_seat_0", "kind": "bench", "label": "Duduk santai di kafe Pusat Pelajar",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(940, 804)], "approach": [Vector2(922, 816)],
			"seat_node": "YSorted/Seat_sc_seat_0_e", "facing": ["right"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_1", "kind": "bench", "label": "Duduk santai di kafe Pusat Pelajar",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(984, 804)], "approach": [Vector2(1002, 816)],
			"seat_node": "YSorted/Seat_sc_seat_0_w", "facing": ["left"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_2", "kind": "bench", "label": "Menikmati teh hangat di Pusat Pelajar",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(1208, 804)], "approach": [Vector2(1190, 816)],
			"seat_node": "YSorted/Seat_sc_seat_2_e", "facing": ["right"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_3", "kind": "bench", "label": "Menikmati teh hangat di Pusat Pelajar",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(1252, 804)], "approach": [Vector2(1270, 816)],
			"seat_node": "YSorted/Seat_sc_seat_2_w", "facing": ["left"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_library", "kind": "watch", "label": "Membaca gulungan di depan perpustakaan Arsip",
			"needs": {"fun": 0.85, "energy": 0.35, "social": 0.35},
			"slots": [Vector2(168, 272), Vector2(198, 272), Vector2(228, 272)],
			"facing": ["up", "up", "left"],
			"poses": ["read", "write", "talk_gesture"], "open": Vector2(6.0, 21.5),
			"duration": Vector2(0.45, 0.9),
		},
		{
			"id": "acad_canteen", "kind": "inn", "label": "Makan di kantin Akademi",
			"needs": {"hunger": 1.25, "social": 0.45, "energy": 0.35},
			"min_need": {"hunger": 0.45},
			"door": Vector2(1225, 270), "capacity": 8, "open": Vector2(6.0, 21.5), "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "acad_study_w", "kind": "shelter", "label": "Belajar kelompok di paviliun barat",
			"needs": {"energy": 0.55, "social": 0.7, "fun": 0.35},
			"slots": [Vector2(222, 660), Vector2(254, 660)], "facing": ["right", "left"],
			"poses": ["read", "write", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.45, 0.9),
		},
		{
			"id": "acad_study_e", "kind": "shelter", "label": "Belajar kelompok di teras Pusat Pelajar",
			"needs": {"energy": 0.55, "social": 0.7, "fun": 0.35},
			"slots": [Vector2(1072, 806), Vector2(1120, 806)], "facing": ["right", "left"],
			"poses": ["read", "write", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.45, 0.9),
		},
		{
			"id": "acad_dragon_statue", "kind": "watch", "label": "Mengamati patung naga penjaga akademi",
			"needs": {"fun": 0.8, "social": 0.5},
			"slots": [Vector2(430, 634), Vector2(462, 634)], "facing": ["up", "up"],
			"poses": ["idle", "point", "talk_gesture"],
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "acad_herb_garden", "kind": "watch", "label": "Mengamati herba & lumut di kebun akademi",
			"needs": {"fun": 0.75, "energy": 0.35, "social": 0.4},
			"slots": [Vector2(298, 842), Vector2(330, 842)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"],
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "acad_star_pond", "kind": "well", "label": "Bersantai di serambi mozaik Pusat Pelajar",
			"needs": {"energy": 0.5, "social": 0.7, "fun": 0.55},
			"slots": [Vector2(1074, 846), Vector2(1118, 846)], "facing": ["right", "left"],
			"poses": ["idle", "talk_gesture", "laugh"], "icon": "fun",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "acad_stroll", "kind": "stroll", "label": "Berjalan santai mengelilingi kampus",
			"needs": {"fun": 0.75, "social": 0.5},
			"points": [
				Vector2(704, 460), Vector2(704, 540), Vector2(704, 760), Vector2(704, 880),
				Vector2(540, 540), Vector2(896, 578), Vector2(360, 540), Vector2(1096, 560),
				Vector2(260, 320), Vector2(1148, 320), Vector2(480, 300), Vector2(928, 300),
				Vector2(360, 720), Vector2(1096, 736), Vector2(540, 860), Vector2(842, 860),
				Vector2(250, 560), Vector2(1230, 560), Vector2(1096, 944),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "acad_dorm_w", "kind": "home", "label": "Beristirahat di Asrama Barat", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(171, 464), "capacity": 10},
		{"id": "acad_dorm_e", "kind": "home", "label": "Beristirahat di Asrama Timur", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1236, 464), "capacity": 10},
	],

	"kpermukiman": [
		{
			"id": "perm_bench1", "kind": "bench", "label": "Duduk santai di bangku permukiman barat",
			"needs": {"energy": 0.65, "social": 0.7, "fun": 0.25},
			"seats": [Vector2(613, 492), Vector2(627, 492)], "approach": [Vector2(613, 508), Vector2(627, 508)],
			"seat_node": "YSorted/PermBench1/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "perm_bench2", "kind": "bench", "label": "Duduk santai di bangku permukiman timur",
			"needs": {"energy": 0.65, "social": 0.7, "fun": 0.25},
			"seats": [Vector2(773, 492), Vector2(787, 492)], "approach": [Vector2(773, 508), Vector2(787, 508)],
			"seat_node": "YSorted/PermBench2/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "perm_plaza", "kind": "well", "label": "Berbincang soal pangan & pajak di alun-alun",
			"needs": {"social": 0.9, "fun": 0.4},
			"slots": [Vector2(680, 524), Vector2(728, 524), Vector2(704, 548)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "wave", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "perm_garden_fountain", "kind": "well", "label": "Bersantai di Air Mancur Taman Timur",
			"needs": {"energy": 0.5, "social": 0.75, "fun": 0.6},
			"slots": [Vector2(1166, 750), Vector2(1206, 750), Vector2(1186, 768)], "facing": ["right", "left", "up"],
			"poses": ["idle", "talk_gesture", "drink", "laugh"], "icon": "fun",
			"duration": Vector2(0.45, 0.9),
		},
		{
			"id": "perm_cathedral", "kind": "watch", "label": "Menyapa & berdoa di pelataran Katedral",
			"needs": {"energy": 0.45, "social": 0.6, "fun": 0.45},
			"slots": [Vector2(1030, 404), Vector2(1066, 404)], "facing": ["up", "up"],
			"poses": ["pray", "bow", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "perm_balai", "kind": "watch", "label": "Mengurus surat pajak & izin di Balai Dewan",
			"needs": {"social": 0.65, "fun": 0.5},
			"slots": [Vector2(334, 408), Vector2(368, 408)], "facing": ["up", "up"],
			"poses": ["talk_gesture", "read", "nod"], "shelter": true, "open": Vector2(6.5, 20.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "perm_clinic", "kind": "stall", "label": "Mengambil tonik herbal di Klinik Kota",
			"needs": {"hunger": 0.85, "energy": 0.45, "social": 0.4},
			"slots": [Vector2(874, 792), Vector2(908, 792)], "facing": ["up", "up"],
			"poses": ["drink", "talk_gesture", "nod"], "open": Vector2(6.0, 21.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "perm_stroll", "kind": "stroll", "label": "Berjalan-jalan di distrik permukiman",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(704, 370), Vector2(704, 520), Vector2(704, 680), Vector2(500, 520),
				Vector2(900, 520), Vector2(350, 520), Vector2(1050, 520), Vector2(1186, 600),
				Vector2(900, 680), Vector2(540, 680), Vector2(260, 480), Vector2(1040, 450),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "perm_home_manor", "kind": "home", "label": "Di kediaman bangsawan", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(704, 302), "capacity": 4},
		{"id": "perm_home_nw", "kind": "home", "label": "Di rumah barat laut", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(310, 240), "capacity": 4},
		{"id": "perm_home_ne", "kind": "home", "label": "Di rumah timur laut", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1002, 232), "capacity": 4},
		{"id": "perm_home_sw", "kind": "home", "label": "Di rumah permukiman selatan", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(300, 664), "capacity": 4},
		{"id": "perm_home_sw2", "kind": "home", "label": "Di rumah taman selatan", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(465, 738), "capacity": 4},
	],

	"kbawah": [
		{
			"id": "kbw_arena_plaza", "kind": "watch", "label": "Menonton & bersorak depan Gelanggang",
			"needs": {"fun": 0.95, "social": 0.75},
			"slots": [Vector2(430, 714), Vector2(462, 714), Vector2(446, 738)], "facing": ["up", "up", "up"],
			"poses": ["cheer", "clap", "talk_gesture", "laugh"],
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kbw_night_stall", "kind": "stall", "label": "Jajan di lapak pasar malam",
			"needs": {"hunger": 1.0, "social": 0.6, "fun": 0.4},
			"slots": [Vector2(520, 706), Vector2(520, 734)], "facing": ["left", "left"],
			"poses": ["eat", "drink", "talk_gesture", "nod"], "open": Vector2(16.0, 6.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kbw_work_tables", "kind": "stall", "label": "Makan siang di meja pekerja dekat Dapur Umum",
			"needs": {"hunger": 0.95, "energy": 0.55, "social": 0.7},
			"slots": [Vector2(255, 656), Vector2(290, 658), Vector2(319, 656)], "facing": ["up", "up", "up"],
			"poses": ["eat", "drink", "talk_gesture", "laugh"], "open": Vector2(6.0, 22.0),
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kbw_work_tent", "kind": "shelter", "label": "Berteduh di tenda pekerja Kota Bawah",
			"needs": {"energy": 0.65, "social": 0.45},
			"slots": [Vector2(152, 736), Vector2(182, 736)], "facing": ["right", "left"],
			"poses": ["idle", "stretch", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kbw_smith_watch", "kind": "watch", "label": "Mampir ke bengkel berat distrik bawah",
			"needs": {"fun": 0.75, "social": 0.5},
			"slots": [Vector2(450, 392), Vector2(482, 392)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"], "open": Vector2(6.0, 19.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kbw_east_chat", "kind": "well", "label": "Bertukar kabar pangan & kerja di lorong bawah",
			"needs": {"social": 0.9, "fun": 0.45},
			"slots": [Vector2(830, 520), Vector2(870, 520), Vector2(850, 544)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "wave", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kbw_stroll", "kind": "stroll", "label": "Berjalan keliling distrik bawah",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(640, 510), Vector2(480, 510), Vector2(320, 510), Vector2(820, 510),
				Vector2(980, 510), Vector2(640, 350), Vector2(640, 690), Vector2(490, 620),
				Vector2(320, 695), Vector2(860, 352), Vector2(720, 700), Vector2(640, 820),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "kbw_home_ne1", "kind": "home", "label": "Di rumah pekerja utara", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(776, 204), "capacity": 4},
		{"id": "kbw_home_ne3", "kind": "home", "label": "Di rumah pekerja tengah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(725, 452), "capacity": 4},
		{"id": "kbw_home_se1", "kind": "home", "label": "Di rumah pekerja selatan", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(792, 656), "capacity": 4},
		{"id": "kbw_home_se2", "kind": "home", "label": "Di rumah pekerja timur", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(990, 742), "capacity": 4},
	],

	"meadow": [
		{
			"id": "meadow_stall", "kind": "stall", "label": "Belanja & ngobrol di lapak Padang Angin",
			"needs": {"hunger": 0.9, "social": 0.7, "fun": 0.35},
			"slots": [Vector2(220, 376), Vector2(276, 376)], "facing": ["right", "left"],
			"poses": ["idle", "talk_gesture", "nod"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "meadow_windmill", "kind": "watch", "label": "Mengecek putaran kincir gandum Pak Joko",
			"needs": {"fun": 0.85, "energy": 0.45, "social": 0.4},
			"slots": [Vector2(284, 212), Vector2(316, 212)], "facing": ["up", "up"],
			"poses": ["idle", "stretch", "talk_gesture"],
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "meadow_plaza", "kind": "well", "label": "Bertukar kabar panen & pengintai di Padang Angin",
			"needs": {"social": 0.9, "hunger": 0.4, "fun": 0.4},
			"slots": [Vector2(310, 314), Vector2(354, 314), Vector2(332, 338)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "drink", "wave"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "meadow_stroll", "kind": "stroll", "label": "Jalan-jalan di permukiman Padang Angin",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(175, 312), Vector2(275, 252), Vector2(415, 268),
				Vector2(470, 330), Vector2(345, 368), Vector2(210, 355),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "meadow_home_w", "kind": "home", "label": "Di rumah barat Padang Angin", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(133, 296), "capacity": 3, "shelter": true},
		{"id": "meadow_home_e", "kind": "home", "label": "Di rumah timur Padang Angin", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(469, 252), "capacity": 3, "shelter": true},
	],

	"lake": [
		{
			"id": "lake_shore", "kind": "well", "label": "Menikmati semilir Danau Cermin",
			"needs": {"fun": 0.8, "energy": 0.5, "social": 0.55},
			"slots": [Vector2(944, 218), Vector2(976, 218)], "facing": ["left", "left"],
			"poses": ["idle", "stretch", "talk_gesture"], "icon": "fun",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "lake_temple_yard", "kind": "watch", "label": "Menenangkan diri di pelataran Kuil Penjaga Cahaya",
			"needs": {"social": 0.75, "fun": 0.55},
			"slots": [Vector2(968, 524), Vector2(1000, 524)], "facing": ["up", "left"],
			"poses": ["pray", "talk_gesture", "nod"],
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "lake_herbs", "kind": "stall", "label": "Minum teh herbal tepi danau",
			"needs": {"hunger": 0.9, "social": 0.75, "energy": 0.45},
			"slots": [Vector2(1024, 560), Vector2(1066, 560)], "facing": ["right", "left"],
			"poses": ["drink", "talk_gesture", "laugh"], "open": Vector2(6.0, 21.0),
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "lake_stroll", "kind": "stroll", "label": "Berjalan santai menyusuri tepi danau",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(955, 245), Vector2(1060, 325), Vector2(1030, 435),
				Vector2(980, 530), Vector2(1095, 490),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "lake_house", "kind": "home", "label": "Istirahat di pondok tepi danau", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1150, 298), "capacity": 4, "shelter": true},
	],

	"river": [
		{
			"id": "river_watch_bank", "kind": "watch", "label": "Memantau arus Sungai Senja",
			"needs": {"fun": 0.8, "social": 0.4},
			"slots": [Vector2(1240, 760), Vector2(1270, 775)], "facing": ["up", "left"],
			"poses": ["idle", "stretch", "nod"],
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "river_post_shade", "kind": "shelter", "label": "Rehat di bantaran Sungai Senja",
			"needs": {"energy": 0.8, "hunger": 0.5},
			"slots": [Vector2(1180, 785), Vector2(1210, 785)], "facing": ["down", "down"],
			"poses": ["drink", "stretch", "yawn"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "river_stroll", "kind": "stroll", "label": "Berjalan menyusuri pos sungai",
			"needs": {"fun": 0.75, "social": 0.35},
			"points": [
				Vector2(1165, 785), Vector2(1225, 815), Vector2(1278, 790), Vector2(1235, 750),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.85),
		},
	],

	"forest": [
		{
			"id": "forest_camp_watch", "kind": "watch", "label": "Mengamati jejak di tepi hutan",
			"needs": {"fun": 0.8, "social": 0.35},
			"slots": [Vector2(515, 115), Vector2(565, 115)], "facing": ["down", "down"],
			"poses": ["idle", "stretch", "point"],
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "forest_stroll", "kind": "stroll", "label": "Menyusuri pos pemburu utara",
			"needs": {"fun": 0.75, "energy": 0.35},
			"points": [
				Vector2(492, 112), Vector2(540, 130), Vector2(588, 115), Vector2(552, 96),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
	],

	"deepwood": [
		{
			"id": "deepwood_campfire", "kind": "shelter", "label": "Menghangatkan diri di api unggun",
			"needs": {"energy": 0.85, "hunger": 0.6},
			"slots": [Vector2(1306, 804), Vector2(1276, 824)], "facing": ["left", "up"],
			"poses": ["eat", "drink", "stretch"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "deepwood_stroll", "kind": "stroll", "label": "Memeriksa sekeliling perkemahan",
			"needs": {"fun": 0.8, "social": 0.3},
			"points": [
				Vector2(1252, 778), Vector2(1332, 786), Vector2(1324, 834), Vector2(1284, 834),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
	],

	"road": [
		{
			"id": "road_fountain", "kind": "well", "label": "Minum di air mancur Jalan Raya",
			"needs": {"hunger": 0.75, "energy": 0.65, "social": 0.4},
			"slots": [Vector2(420, 1142), Vector2(476, 1142)], "facing": ["right", "left"],
			"poses": ["drink", "stretch", "idle"], "icon": "drink", "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "road_stroll", "kind": "stroll", "label": "Memeriksa jalur kafilah",
			"needs": {"fun": 0.8, "social": 0.35},
			"points": [
				Vector2(395, 1185), Vector2(448, 1158), Vector2(496, 1178), Vector2(428, 1212),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
	],

	"desa_pesisir": [
		{
			"id": "pesisir_well", "kind": "well", "label": "Bertukar kabar pasang surut di dekat sumur pesisir",
			"needs": {"social": 0.9, "hunger": 0.45, "fun": 0.35},
			"slots": [Vector2(960, 860)], "facing": ["down"],
			"poses": ["talk_gesture", "drink", "laugh", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "pesisir_dock_watch", "kind": "watch", "label": "Memantau perahu & arus teluk di dermaga timur",
			"needs": {"fun": 0.8, "social": 0.5},
			"slots": [Vector2(1688, 1416), Vector2(1748, 1412)], "facing": ["left", "left"],
			"poses": ["idle", "talk_gesture", "point", "stretch"],
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "pesisir_salt_stall", "kind": "stall", "label": "Mengecek stok garam & ikan asap di kios dermaga",
			"needs": {"hunger": 0.85, "social": 0.55},
			"slots": [Vector2(1704, 1312)], "facing": ["down"],
			"poses": ["lift_crate", "talk_gesture", "nod"], "open": Vector2(6.0, 20.5), "shelter": true,
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "pesisir_fish_rack", "kind": "watch", "label": "Melihat rak ikan & tambatan perahu teluk",
			"needs": {"fun": 0.75, "social": 0.45},
			"slots": [Vector2(1452, 1058), Vector2(850, 1222)], "facing": ["down", "right"],
			"poses": ["idle", "nod", "talk_gesture", "stretch"], "open": Vector2(6.0, 19.0),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "pesisir_stroll", "kind": "stroll", "label": "Berjalan menyusuri tepian Desa Pesisir",
			"needs": {"fun": 0.75, "social": 0.4},
			"points": [
				Vector2(960, 860), Vector2(850, 1222), Vector2(1452, 1058),
				Vector2(1704, 1312), Vector2(1688, 1416),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "pesisir_warehouse", "kind": "home", "label": "Di kios dermaga timur", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1748, 1368), "capacity": 2},
		{"id": "pesisir_home_east", "kind": "home", "label": "Di rumah tepi teluk", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1610, 612), "capacity": 2},
		{"id": "pesisir_home_south", "kind": "home", "label": "Di rumah nelayan barat", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(408, 1615), "capacity": 2},
	],

	"desa_pertanian": [
		{
			"id": "pertanian_well", "kind": "well", "label": "Menimba air & bertukar kabar panen di sumur tengah",
			"needs": {"hunger": 0.5, "social": 0.9, "fun": 0.35},
			"slots": [Vector2(848, 688)], "facing": ["down"],
			"poses": ["talk_gesture", "drink", "nod", "laugh"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "pertanian_mill", "kind": "watch", "label": "Memeriksa gilingan gandum & timbangan karung",
			"needs": {"fun": 0.8, "social": 0.45},
			"slots": [Vector2(316, 1216)], "facing": ["up"],
			"poses": ["idle", "nod", "write", "talk_gesture"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "pertanian_granary", "kind": "shelter", "label": "Berteduh & mengecek stok Lumbung Barat",
			"needs": {"energy": 0.65, "social": 0.55},
			"slots": [Vector2(1624, 1196)], "facing": ["down"],
			"poses": ["write", "talk_gesture", "lean", "stretch"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "pertanian_stroll", "kind": "stroll", "label": "Menyusuri pematang tujuh ladang Desa Pertanian",
			"needs": {"fun": 0.75, "social": 0.4},
			"points": [
				Vector2(848, 688), Vector2(896, 777), Vector2(316, 1216), Vector2(1624, 1196),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "pertanian_home_granary", "kind": "home", "label": "Di rumah penjaga Lumbung Barat", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1624, 1196), "capacity": 2, "shelter": true},
	],

	"desa_rempah": [
		{
			"id": "rempah_well", "kind": "well", "label": "Mengambil air sumur untuk rendaman herba",
			"needs": {"hunger": 0.55, "social": 0.75},
			"slots": [Vector2(940, 860)], "facing": ["left"],
			"poses": ["water", "drink", "talk_gesture", "nod"], "icon": "drink",
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "rempah_stall", "kind": "stall", "label": "Memilih rempah & ramuan di Lapak Rempah",
			"needs": {"hunger": 0.85, "fun": 0.45, "social": 0.6},
			"slots": [Vector2(1420, 856)], "facing": ["down"],
			"poses": ["idle", "talk_gesture", "give", "nod"], "open": Vector2(6.5, 20.0),
			"duration": Vector2(0.35, 0.8),
		},
		{
			"id": "rempah_garden", "kind": "shelter", "label": "Mengamati pendar lumut lumen di kebun barat",
			"needs": {"energy": 0.6, "fun": 0.75},
			"slots": [Vector2(320, 816)], "facing": ["up"],
			"poses": ["pound_herbs", "nod", "idle", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "rempah_stroll", "kind": "stroll", "label": "Berjalan di antara kebun rempah berundak",
			"needs": {"fun": 0.75, "social": 0.4},
			"points": [
				Vector2(320, 816), Vector2(896, 1000), Vector2(940, 860), Vector2(1420, 856),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "rempah_home_nimas", "kind": "home", "label": "Di pondok peramu Desa Rempah", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(320, 816), "capacity": 2, "shelter": true},
	],

	"desa_ternak": [
		{
			"id": "ternak_well", "kind": "well", "label": "Bertukar kabar kafilah timur dekat sumur",
			"needs": {"hunger": 0.45, "social": 0.9, "fun": 0.35},
			"slots": [Vector2(1040, 1060)], "facing": ["down"],
			"poses": ["talk_gesture", "drink", "laugh", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "ternak_feed_barn", "kind": "shelter", "label": "Memeriksa pakan & garam kandang di Lumbung Pakan",
			"needs": {"energy": 0.65, "social": 0.5},
			"slots": [Vector2(1620, 1140)], "facing": ["up"],
			"poses": ["lift_crate", "idle", "stretch", "talk_gesture"], "shelter": true, "open": Vector2(6.0, 21.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "ternak_stable", "kind": "watch", "label": "Menengok kuda beban & gerobak Juragan Mahesa",
			"needs": {"fun": 0.8, "social": 0.5},
			"slots": [Vector2(1624, 1544)], "facing": ["down"],
			"poses": ["brush_horse", "nod", "lean", "talk_gesture"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "ternak_stroll", "kind": "stroll", "label": "Menyusuri padang kandang & jalur kafilah timur",
			"needs": {"fun": 0.75, "social": 0.4},
			"points": [
				Vector2(1024, 1150), Vector2(1040, 1060), Vector2(1620, 1140), Vector2(1624, 1544),
			],
			"capacity": 99, "duration": Vector2(0.45, 0.9),
		},
		{"id": "ternak_home_stable", "kind": "home", "label": "Di pondok penjaga kandang timur", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(1624, 1544), "capacity": 2, "shelter": true},
	],

	"ibu_kota": [
		{
			"id": "ibukota_plaza_chat", "kind": "well", "label": "Berbincang soal pajak & kabar benua di alun-alun Istana",
			"needs": {"social": 0.9, "fun": 0.45},
			"slots": [Vector2(1910, 1620), Vector2(2180, 1620), Vector2(1840, 1780)],
			"facing": ["down", "left", "right"],
			"poses": ["talk_gesture", "read", "nod", "idle"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "ibukota_terrace", "kind": "watch", "label": "Menanti kabar audiensi di serambi pelataran Istana",
			"needs": {"energy": 0.45, "social": 0.65, "fun": 0.45},
			"slots": [Vector2(1960, 1150), Vector2(2136, 1150)], "facing": ["down", "down"],
			"poses": ["read", "idle", "bow", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "ibukota_garrison_yard", "kind": "watch", "label": "Mengamati latihan garnisun di Sayap Barat Istana",
			"needs": {"fun": 0.8, "social": 0.45},
			"slots": [Vector2(1610, 1340), Vector2(1780, 1360)], "facing": ["right", "left"],
			"poses": ["salute", "idle", "nod", "talk_gesture"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "ibukota_envoy_garden", "kind": "shelter", "label": "Berteduh & bertukar kabar timur dekat Paviliun Utusan",
			"needs": {"energy": 0.6, "social": 0.65, "hunger": 0.35},
			"slots": [Vector2(2540, 1340), Vector2(2640, 1460)], "facing": ["down", "left"],
			"poses": ["read", "talk_gesture", "idle", "drink"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "ibukota_south_gate", "kind": "well", "label": "Menanyakan kabar kafilah di pelataran Gerbang Selatan",
			"needs": {"social": 0.85, "fun": 0.4},
			"slots": [Vector2(2110, 2940), Vector2(2048, 3120)], "facing": ["left", "down"],
			"poses": ["talk_gesture", "read", "nod", "wave"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "ibukota_stroll", "kind": "stroll", "label": "Berjalan menelusuri poros utama Ibu Kota Kerajaan",
			"needs": {"fun": 0.75, "social": 0.45},
			"points": [
				Vector2(2048, 2800), Vector2(2048, 2660), Vector2(1840, 1780),
				Vector2(1910, 1620), Vector2(2180, 1620), Vector2(2460, 1560), Vector2(2048, 1320),
			],
			"capacity": 99, "duration": Vector2(0.5, 1.0),
		},
		{"id": "ibukota_home_palace", "kind": "home", "label": "Di serambi dalam Istana Kerajaan", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(2048, 1068), "capacity": 4, "shelter": true},
		{"id": "ibukota_home_envoy", "kind": "home", "label": "Di Paviliun Utusan Timur", "needs": {"energy": 1.5}, "min_need": {"energy": 0.75}, "door": Vector2(2540, 1340), "capacity": 2, "shelter": true},
	],

	"swamp": [
		{
			"id": "swamp_hut", "kind": "shelter", "label": "Meracik penawar & menenangkan diri di pondok rawa",
			"needs": {"energy": 0.85, "hunger": 0.5},
			"slots": [Vector2(490, 290), Vector2(516, 296)], "facing": ["down", "left"],
			"poses": ["pray", "pound_herbs", "drink"], "shelter": true,
			"duration": Vector2(0.45, 0.85),
		},
		{
			"id": "swamp_stroll", "kind": "stroll", "label": "Memeriksa batas kabut & herba di tepi rawa",
			"needs": {"fun": 0.8, "social": 0.3},
			"points": [
				Vector2(462, 276), Vector2(520, 282), Vector2(512, 320), Vector2(466, 316),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
	],

	"snow": [
		{
			"id": "snow_watch_post", "kind": "shelter", "label": "Menghangatkan diri & memantau lereng di pos jaga Puncak Beku",
			"needs": {"energy": 0.85, "hunger": 0.55},
			"slots": [Vector2(565, 1068), Vector2(598, 1072)], "facing": ["up", "left"],
			"poses": ["stretch", "drink", "idle"], "shelter": true,
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "snow_patrol_stroll", "kind": "stroll", "label": "Menyusuri batas salju & jalur pendakian Puncak Beku",
			"needs": {"fun": 0.75, "social": 0.35},
			"points": [
				Vector2(565, 1040), Vector2(640, 1030), Vector2(705, 1080), Vector2(640, 1080),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
	],
}

## Celotehan harian warga per wilayah (membumi, mencerminkan cuaca, panen, stok kios Bu Sari,
## Balai Pemburu Tapak Senja, tekanan pajak/pangan, dan pendar lentera kristal secara halus).
const REGION_CHATTER: Dictionary = {
	"village": [
		"Rak garam di kios Bu Sari makin cepat kosong minggu ini, katanya gerobak kota telat lagi.",
		"Sup sayur Bu Rina sore ini wangi sekali, pas buat meluruskan punggung habis dari ladang.",
		"Pak Darto bilang hasil panen masih cukup, asal pagar selatan jangan rusak lagi.",
		"Galih sibuk benar mencatat daftar angkutan, entah surat dagang apa yang dia tunggu dari kota.",
		"Lentera sudut utara agak redup semalam, untung anginnya tenang sampai subuh.",
		"Pak Besi lembur lagi menajamkan sabit warga sebelum musim hujan turun.",
	],
	"desa_pertanian": [
		"Bu Prapti kelihatan letih lagi habis berdebat soal timbangan panen sama petugas kota.",
		"Tujuh petak gandum tahun ini padahal subur, tapi jatah pajak dan ransum naik terus.",
		"Dengar-dengar harga gandum di Pasar Lumina naik lagi, padahal beli dari sini ditekan murah.",
		"Kalau gerobak gandum telat semalam saja, antrean bubur di Kota Bawah pasti makin panjang.",
		"Petak sayur timur baru saja panen wortel dan kol segar, lumayan buat tambahan muatan gerobak ke Pasar Lumina.",
		"Kami masih menunggu kiriman paku besi dan garam dari kota buat membetulkan pagar lumbung serta mengawetkan bekal panen.",
	],
	"desa_rempah": [
		"Nimas melarang siapa pun mencabut daun saga sampai akar, bibit lereng utara lagi menipis.",
		"Bunga lentera di ujung kebun belakangan malas mekar pas senja, aneh sekali.",
		"Pengumpul dari kota nawar mahal, tapi Nimas tetap sisakan sari murni buat warga desa dulu.",
		"Aroma daun kering dari rak pengering terasa lebih kuat kalau kabut sore mulai turun.",
		"Guci madu hutan dari lereng tepi kebun minggu ini harum sekali, banyak peramu mencampurnya dengan seduhan herba hangat.",
		"Kalau kafilah kembali dari pasar nanti, semoga bawa karung gandum dan paku kayu untuk menambal rak jemur yang mulai goyah.",
	],
	"desa_ternak": [
		"Kuda beban di kandang timur semalam gelisah melulu, padahal kandangnya sudah dikunci rapat.",
		"Harga garam pakan naik lagi sejak arus dari Rawa Senja bikin nelayan pesisir susah.",
		"Juragan Mahesa tidak banyak tanya soal isi peti sewaan, yang penting rumput kuda cukup buat sebulan.",
		"Lonceng kafilah jalur timur sekarang lebih sering terdengar lewat malam-malam.",
		"Gulungan wol domba serta lembar kulit dan bulu hangat musim ini tebal-tebal, paling dicari penjahit kota maupun penjaga utara.",
		"Bengkel tapal kuda di dekat kandang lagi butuh pasokan bijih besi dari barat supaya roda gerobak kafilah tetap kuat.",
	],
	"desa_pesisir": [
		"Nahkoda Pandu masih memantau warna air dari hulu, kakap teluk baru berani menepi kalau airnya bersih.",
		"Kayu perbaikan perahu mahal sekali bulan ini, sementara kiriman garam ditagih terus dari kota.",
		"Kelasi perahu singgah kemarin cerita, lentera batu di pelabuhan Benua Timur juga mulai redup.",
		"Angin teluk sore ini asin dan sejuk, cocok buat membalik ikan asap di rak jemur.",
		"Pengrajin kota banyak memesan pasir halus kaca lentera dari tepi teluk timur karena butirannya bersih setelah disaring air pasang.",
		"Nelayan sini senang kalau perahu atau kafilah balik membawa karung gandum serta paku besi buat menambal papan lambung perahu.",
	],
	"kgate": [
		"Papan kontrak Balai Pemburu Tapak Senja cepat penuh minggu ini, monster di pinggiran makin gelisah.",
		"Ketua Baskara dan Kapten Bratasena habis bicara lama soal gerobak muatan yang lewat tanpa bongkar.",
		"Juru Kontrak Tantri teliti sekali memilah laporan buruan supaya pemburu baru tidak salah sasaran.",
		"Kalau senjata mulai tumpul, Perakit Lingga biasanya masih buka di sebelah Balai sampai sore.",
		"Lentera Gerbang Seribu Lentera masih menyala terang, tapi petugas harus lebih sering menyetel prismanya.",
	],
	"kpasar": [
		"Harga tepung dan garam di Pasar Raya naik lagi pagi ini, warga sampai antre di toko roti.",
		"Saudagar Prawira memang hafal nama tiap kuli angkut, tapi peti gudang belakangnya dijaga ketat.",
		"Suara palu Juru Lelang Bastian sudah terdengar dari pagi, hari ini banyak barang dari jalur timur.",
		"Kalau mau beli rempah asli, datang lebih pagi sebelum diborong agen kafilah.",
	],
	"kpermukiman": [
		"Wakil Dewan Widya baru pulang larut lagi dari Balai Dewan, katanya kas kota dan tagihan Istana makin ketat.",
		"Pelataran Katedral masih jadi tempat paling tenang buat menarik napas di tengah ribut harga pangan.",
		"Surat izin angkutan sekarang butuh cap berlapis, tapi gerobak tertentu kok bisa lewat cepat ya.",
		"Taman timur tetap sejuk kalau sore, banyak warga duduk santai dekat air mancur.",
	],
	"kakademi": [
		"Kinanti kelihatan sibuk mengukur ulang pendar lentera gerbang selatan sejak pagi tadi.",
		"Rektor Seno memperketat izin masuk ruang arsip dalam, katanya catatan lama sedang ditata ulang.",
		"Teh hangat di kafe Pusat Pelajar selalu menyelamatkan kepala setelah kelas teori panjang.",
		"Sampel lumut dari Desa Rempah di kebun barat minggu ini pendarnya lebih pelan dari bulan lalu.",
	],
	"kbawah": [
		"Syukurlah Dapur Umum Guru Lestari masih mengepul sore ini, karung gandumnya entah dapat dari mana.",
		"Kang Jati sibuk meracik salep luka buat pekerja bengkel sambil menenangkan anak-anak muda lorong.",
		"Kalau malam mulai dingin, lentera di lorong bawah terasa jauh lebih redup daripada di Pasar Raya.",
		"Gelanggang selalu ramai tiap petang, setidaknya warga punya tempat melupakan penat sebentar.",
	],
	"ibu_kota": [
		"Garda Surya di bawah Ksatria Wira berganti jaga tepat waktu, tangga Istana selalu rapi.",
		"Ratu Wali Nirmala jarang tampil di pelataran, tapi tiap laporan dari selatan langsung masuk ruang audiensi.",
		"Garnisun Sayap Barat di bawah Panglima Gandewa berlatih makin keras sejak kabar Benteng Sendaru turun.",
		"Bendahara Dananjaya masih sibuk mencocokkan neraca besi, obat, dan kuota dagang dari pagi.",
		"Utusan Benua Timur di paviliun timur membawa lentera kristal kecil yang cahayanya nyaris padam.",
		"Tadi ada anak muda berbuku peta menanyai harga gandum di Gerbang Selatan, tutur katanya sopan sekali.",
		"Gudang perbekalan di sekitar Balai Pasar terus menyerap kiriman wol dan garam laut untuk kebutuhan barak serta dapur warga Ibu Kota.",
		"Tabib pelataran juga mencari pasokan madu dan herba segar dari selatan karena stok ramuan hangat di kota cepat sekali habis.",
	],
	"meadow": [
		"Kincir Pak Joko berputar kencang hari ini, angin padang sedang bersih dari arah barat.",
		"Pengintai Lintang dari Balai Pemburu kelihatan mencatat bekas cakar baru di pinggir padang.",
		"Kafilah gandum dari sini makin sering dicegat tagihan pajak di tengah jalan.",
	],
	"lake": [
		"Permukaan Danau Cermin bening sekali pagi ini, pantulan Kuil Penjaga Cahaya tampak utuh.",
		"Nenek Ratih bilang langit malam di atas danau dulu pernah berpendar biru-emas enam belas tahun silam.",
		"Teh herbal hangat di tepi danau selalu pas buat meredakan lelah perjalanan jauh.",
	],
	"river": [
		"Arus Sungai Senja membawa hawa dingin dari bukit, hati-hati batu licin dekat jembatan kayu.",
		"Kalau hulu rawa bersih lagi, ikan-ikan sungai pasti cepat kembali mendekati bantaran.",
	],
	"forest": [
		"Burung-burung di sisi selatan Hutan Lumina terasa lebih senyap dari biasanya.",
		"Pemburu Raka selalu berpesan agar tidak mengikuti jejak asing terlalu jauh tanpa bekal obor.",
	],
	"deepwood": [
		"Api unggun kecil ini cukup menghangatkan tangan, jangan biarkan baranya padam sebelum fajar.",
		"Reruntuhan batu tua di pedalaman hutan ini jauh lebih tua daripada tembok Kota Lumina.",
	],
	"road": [
		"Roda gerobak dagang tak pernah berhenti melintas di Jalan Raya Lama sejak subuh.",
		"Air mancur persinggahan ini sudah menolong tak terhitung pelintas antara desa dan kota.",
	],
	"swamp": [
		"Kabut rawa makin tipis kalau angin bertiup dari utara, tapi tetap jaga napas di dekat air gelap.",
		"Herba penawar di tepi pondok harus dipetik sebelum embun sore berubah pekat.",
	],
	"snow": [
		"Angin Puncak Beku menggigit sampai tulang, sebaiknya rapatkan jaket sebelum melewati jembatan es.",
		"Jejak kaki di lereng salju cepat sekali hilang tertiup angin, pastikan patok jalur masih kelihatan.",
		"Syukurlah getaran dari puncak utara mulai mereda, tapi udara setinggi ini tetap menguras napas.",
		"Di pos setinggi ini lembar bulu hangat dan kain wol tebal jadi penyelamat utama supaya badan tidak kaku diterpa badai salju.",
		"Regu jaga selalu menghemat tumpukan kayu bakar serta bekal gandum di gudang pos sambil menunggu kiriman baru naik dari lembah.",
	],
}

## Celotehan pendek tambahan saat hujan atau malam hari (berlaku lintas wilayah).
const WEATHER_CHATTER: Dictionary = {
	"rain": [
		"Hujannya awet sekali hari ini, untung atap serambi cukup teduh.",
		"Jalan tanah pasti becek, sepatu harus segera dikeringkan begitu sampai rumah.",
		"Cuaca begini paling enak berteduh sambil minum teh atau sup hangat.",
	],
	"night": [
		"Angin malam mulai turun, pendar lentera terasa makin penting di tiap tikungan.",
		"Sudah larut, waktunya membereskan pekerjaan sebelum embun malam makin dingin.",
		"Malam di benua ini tenang kalau ronda berjalan tertib.",
	],
}

## Rumah yang tidak bisa ditebak dari posisi malam di jadwal (default: pintu rumah terdekat dari slot malam).
const HOME_OVERRIDES: Dictionary = {
	"TetuaBram": "home_elder",
	"PakBesi": "home_smith",
	"BuSari": "inn",
	"BangsawanKota": "perm_home_manor",
}


static func get_spots(map_id: String) -> Array:
	return SPOTS.get(map_id, []) as Array


static func find_spot(map_id: String, spot_id: String) -> Dictionary:
	for s: Variant in get_spots(map_id):
		if str((s as Dictionary).get("id", "")) == spot_id:
			return s as Dictionary
	return {}


## Titik tempat NPC berdiri/tiba untuk slot tertentu (lokal peta).
static func stand_point(spot: Dictionary, slot: int) -> Vector2:
	if spot.has("approach"):
		var ap: Array = spot["approach"] as Array
		if not ap.is_empty():
			return ap[clampi(slot, 0, ap.size() - 1)] as Vector2
	if spot.has("slots"):
		var sl: Array = spot["slots"] as Array
		if not sl.is_empty():
			return sl[clampi(slot, 0, sl.size() - 1)] as Vector2
	return spot.get("door", Vector2.ZERO) as Vector2


static func slot_count(spot: Dictionary) -> int:
	if spot.has("seats"):
		return (spot["seats"] as Array).size()
	if spot.has("slots"):
		return (spot["slots"] as Array).size()
	return maxi(0, int(spot.get("capacity", 1)))


static func is_open(spot: Dictionary, hour: float) -> bool:
	if not spot.has("open"):
		return true
	var o: Vector2 = spot["open"] as Vector2
	var h: float = fposmod(hour, 24.0) if is_finite(hour) else 9.0
	return (h >= o.x and h < o.y) if o.x <= o.y else (h >= o.x or h < o.y)


## Ambil daftar celotehan harian warga untuk wilayah tertentu (memperhitungkan hujan & malam).
static func get_region_chatter(map_id: String, is_raining: bool = false, is_night: bool = false) -> PackedStringArray:
	var out: PackedStringArray = PackedStringArray()
	var base_list: Array = REGION_CHATTER.get(map_id, []) as Array
	for line_v: Variant in base_list:
		out.append(str(line_v))
	if is_raining:
		for r_v: Variant in (WEATHER_CHATTER.get("rain", []) as Array):
			out.append(str(r_v))
	elif is_night:
		for n_v: Variant in (WEATHER_CHATTER.get("night", []) as Array):
			out.append(str(n_v))
	return out


## Pilih satu celotehan acak (atau deterministik via idx >= 0) untuk wilayah & kondisi cuaca saat ini.
static func pick_region_chatter(map_id: String, is_raining: bool = false, is_night: bool = false, idx: int = -1) -> String:
	var pool: PackedStringArray = get_region_chatter(map_id, is_raining, is_night)
	if pool.is_empty():
		return ""
	if idx >= 0:
		return pool[idx % pool.size()]
	return pool[randi() % pool.size()]

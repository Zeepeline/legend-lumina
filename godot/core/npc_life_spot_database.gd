class_name NpcLifeSpotDatabase
extends RefCounted
## "Benda aktif" per peta untuk kehidupan NPC ala Sims: tiap benda menawarkan aktivitas yang memenuhi kebutuhan.
## Koordinat lokal peta (sama seperti NpcScheduleDatabase). Semua titik "slots"/"approach"/"door"/"points" dijamin
## bebas collision untuk badan NPC (diuji tes); "seats" boleh di dalam bangku karena collision NPC dimatikan saat duduk.
##
## Kolom spot:
##   id, kind (bench|well|stall|inn|watch|shelter|home|stroll), label (teks aktivitas)
##   needs     : {need: pemulihan per jam game} — need ∈ hunger, energy, social, fun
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
			"id": "bench_market", "kind": "bench", "label": "Duduk santai di bangku timur",
			"needs": {"energy": 0.5, "social": 0.7, "fun": 0.2},
			"seats": [Vector2(697, 555), Vector2(711, 555)], "approach": [Vector2(697, 578), Vector2(711, 578)],
			"seat_node": "YSorted/BenchMarket/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.6, 1.3),
		},
		{
			"id": "bench_north", "kind": "bench", "label": "Istirahat di bangku utara",
			"needs": {"energy": 0.6, "social": 0.6},
			"seats": [Vector2(583, 481), Vector2(597, 481)], "approach": [Vector2(583, 504), Vector2(597, 504)],
			"seat_node": "YSorted/BenchPlazaN/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.6, 1.2),
		},
		{
			"id": "bench_plaza", "kind": "bench", "label": "Duduk di bangku alun-alun",
			"needs": {"energy": 0.6, "social": 0.4},
			"seats": [Vector2(576, 871)], "approach": [Vector2(588, 898)],
			"seat_node": "YSorted/BenchPlazaE/SeatInteractable", "facing": ["down"],
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "plaza_chat", "kind": "well", "label": "Berbincang santai di alun-alun",
			"needs": {"social": 0.9, "fun": 0.35},
			"slots": [Vector2(492, 608), Vector2(532, 608), Vector2(512, 618)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "nod", "wave"], "icon": "social",
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "stall", "kind": "stall", "label": "Berbelanja dengan Bu Sari",
			"needs": {"hunger": 0.9, "fun": 0.3, "social": 0.3},
			"slots": [Vector2(622, 514), Vector2(636, 516), Vector2(650, 514)], "facing": ["up", "up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(7.0, 20.0),
			"duration": Vector2(0.3, 0.7),
		},
		{
			"id": "inn", "kind": "inn", "label": "Makan di penginapan",
			"needs": {"hunger": 1.2, "social": 0.3},
			"min_need": {"hunger": 0.5},
			"door": Vector2(701, 444), "capacity": 6, "open": Vector2(6.0, 23.0), "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "inn_porch", "kind": "shelter", "label": "Ngobrol di depan penginapan",
			"needs": {"energy": 0.45, "social": 0.75},
			"slots": [Vector2(690, 434), Vector2(714, 434)], "facing": ["right", "left"],
			"poses": ["drink", "talk_gesture", "laugh"], "shelter": true, "open": Vector2(6.0, 22.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "smith_watch", "kind": "watch", "label": "Menonton Pak Besi menempa",
			"needs": {"fun": 1.0, "social": 0.2},
			"slots": [Vector2(835, 846), Vector2(856, 846), Vector2(898, 846)], "facing": ["right", "left", "up"],
			"poses": ["idle", "nod", "clap"], "open": Vector2(6.5, 19.0),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "garden_visit", "kind": "watch", "label": "Menyapa di tepi kebun desa",
			"needs": {"social": 0.65, "fun": 0.55},
			"slots": [Vector2(886, 296), Vector2(886, 326)], "facing": ["right", "right"],
			"poses": ["wave", "talk_gesture", "nod"], "open": Vector2(6.5, 18.5),
			"duration": Vector2(0.35, 0.7),
		},
		{
			"id": "cart_chat", "kind": "watch", "label": "Bercengkerama di tepi alun-alun",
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
			"seats": [Vector2(923, 621), Vector2(937, 621)], "approach": [Vector2(923, 644), Vector2(937, 644)],
			"seat_node": "YSorted/TavernTable1/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "kgate_table2", "kind": "bench", "label": "Berbincang di meja kedai gerbang",
			"needs": {"energy": 0.55, "social": 0.8, "fun": 0.25},
			"seats": [Vector2(1008, 621), Vector2(1022, 621)], "approach": [Vector2(1008, 644), Vector2(1022, 644)],
			"seat_node": "YSorted/TavernTable2/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "kgate_fountain", "kind": "well", "label": "Ngobrol dekat air mancur gerbang",
			"needs": {"hunger": 0.4, "social": 0.85, "fun": 0.3},
			"slots": [Vector2(1074, 474), Vector2(1122, 474), Vector2(1098, 492)], "facing": ["right", "left", "up"],
			"poses": ["talk_gesture", "laugh", "drink", "nod"], "icon": "social",
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kgate_well", "kind": "well", "label": "Minum segar di sumur gerbang",
			"needs": {"hunger": 0.65, "social": 0.55},
			"slots": [Vector2(1160, 464), Vector2(1192, 464)], "facing": ["right", "left"],
			"poses": ["drink", "talk_gesture", "stretch"], "icon": "drink",
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kgate_board", "kind": "watch", "label": "Membaca papan pengumuman kota",
			"needs": {"fun": 0.85, "social": 0.45},
			"slots": [Vector2(1180, 664), Vector2(1220, 668)], "facing": ["up", "up"],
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
			"id": "kgate_caravan_bench", "kind": "bench", "label": "Duduk santai di beranda pos kafilah",
			"needs": {"energy": 0.65, "social": 0.6},
			"seats": [Vector2(1814, 504), Vector2(1834, 504)], "approach": [Vector2(1814, 524), Vector2(1834, 524)],
			"seat_node": "YSorted/CaravanStation/CaravanWaitBench/SeatLeft", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.0),
		},
		{
			"id": "kgate_gar_hall", "kind": "well", "label": "Berdiskusi di depan aula garnisun",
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
				Vector2(1080, 650), Vector2(960, 480),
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
			"id": "kpasar_stall_se", "kind": "stall", "label": "Belanja rempah di lapak tenggara",
			"needs": {"hunger": 0.85, "fun": 0.4, "social": 0.35},
			"slots": [Vector2(1005, 814), Vector2(1105, 814)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "give", "talk_gesture"], "open": Vector2(6.5, 20.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kpasar_bakery", "kind": "stall", "label": "Membeli roti hangat di toko roti",
			"needs": {"hunger": 1.0, "fun": 0.3},
			"slots": [Vector2(1152, 286), Vector2(1184, 286)], "facing": ["up", "up"],
			"poses": ["eat", "nod", "talk_gesture"], "open": Vector2(6.0, 20.0),
			"duration": Vector2(0.35, 0.7),
		},
		{
			"id": "kpasar_auction", "kind": "watch", "label": "Menyaksikan lelang Pasar Lumina",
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
			"id": "acad_main_plaza", "kind": "well", "label": "Berdiskusi di pelataran gedung utama",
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
			"id": "acad_cafe", "kind": "stall", "label": "Minum teh & ngobrol di kafe Student Center",
			"needs": {"hunger": 0.9, "social": 0.75, "energy": 0.35},
			"slots": [Vector2(1032, 742), Vector2(1096, 736), Vector2(1160, 742)],
			"facing": ["up", "up", "left"],
			"poses": ["drink", "eat", "talk_gesture", "laugh"], "open": Vector2(6.5, 21.5),
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "acad_sc_seat_0", "kind": "bench", "label": "Duduk santai di kafe Student Center",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(940, 804)], "approach": [Vector2(922, 816)],
			"seat_node": "YSorted/Seat_sc_seat_0_e", "facing": ["right"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_1", "kind": "bench", "label": "Duduk santai di kafe Student Center",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(984, 804)], "approach": [Vector2(1002, 816)],
			"seat_node": "YSorted/Seat_sc_seat_0_w", "facing": ["left"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_2", "kind": "bench", "label": "Duduk menikmati teh di Student Center",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(1208, 804)], "approach": [Vector2(1190, 816)],
			"seat_node": "YSorted/Seat_sc_seat_2_e", "facing": ["right"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_sc_seat_3", "kind": "bench", "label": "Duduk menikmati teh di Student Center",
			"needs": {"energy": 0.7, "social": 0.75, "fun": 0.4},
			"seats": [Vector2(1252, 804)], "approach": [Vector2(1270, 816)],
			"seat_node": "YSorted/Seat_sc_seat_2_w", "facing": ["left"],
			"open": Vector2(6.5, 22.0), "duration": Vector2(0.5, 1.1),
		},
		{
			"id": "acad_library", "kind": "watch", "label": "Membaca gulungan di depan perpustakaan",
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
			"id": "acad_study_e", "kind": "shelter", "label": "Belajar kelompok di teras Student Center",
			"needs": {"energy": 0.55, "social": 0.7, "fun": 0.35},
			"slots": [Vector2(1072, 806), Vector2(1120, 806)], "facing": ["right", "left"],
			"poses": ["read", "write", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.45, 0.9),
		},
		{
			"id": "acad_dragon_statue", "kind": "watch", "label": "Mengagumi patung naga akademi",
			"needs": {"fun": 0.8, "social": 0.5},
			"slots": [Vector2(430, 634), Vector2(462, 634)], "facing": ["up", "up"],
			"poses": ["idle", "point", "talk_gesture"],
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "acad_herb_garden", "kind": "watch", "label": "Mengamati kebun herbal akademi",
			"needs": {"fun": 0.75, "energy": 0.35, "social": 0.4},
			"slots": [Vector2(298, 842), Vector2(330, 842)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"],
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "acad_star_pond", "kind": "well", "label": "Bersantai di serambi mozaik Student Center",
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
			"seats": [Vector2(613, 483), Vector2(627, 483)], "approach": [Vector2(613, 508), Vector2(627, 508)],
			"seat_node": "YSorted/PermBench1/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "perm_bench2", "kind": "bench", "label": "Duduk santai di bangku permukiman timur",
			"needs": {"energy": 0.65, "social": 0.7, "fun": 0.25},
			"seats": [Vector2(773, 483), Vector2(787, 483)], "approach": [Vector2(773, 508), Vector2(787, 508)],
			"seat_node": "YSorted/PermBench2/SeatInteractable", "facing": ["down", "down"],
			"duration": Vector2(0.5, 1.1),
		},
		{
			"id": "perm_plaza", "kind": "well", "label": "Berbincang di alun-alun permukiman",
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
			"id": "perm_balai", "kind": "watch", "label": "Mengurus surat di Balai Dewan",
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
			"id": "kbw_work_tables", "kind": "stall", "label": "Makan siang & istirahat di meja pekerja",
			"needs": {"hunger": 0.95, "energy": 0.55, "social": 0.7},
			"slots": [Vector2(255, 656), Vector2(290, 658), Vector2(325, 656)], "facing": ["up", "up", "up"],
			"poses": ["eat", "drink", "talk_gesture", "laugh"], "open": Vector2(6.0, 22.0),
			"duration": Vector2(0.4, 0.85),
		},
		{
			"id": "kbw_work_tent", "kind": "shelter", "label": "Berteduh di tenda pekerja",
			"needs": {"energy": 0.65, "social": 0.45},
			"slots": [Vector2(152, 736), Vector2(182, 736)], "facing": ["right", "left"],
			"poses": ["idle", "stretch", "talk_gesture"], "shelter": true,
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "kbw_smith_watch", "kind": "watch", "label": "Mampir ke bengkel distrik bawah",
			"needs": {"fun": 0.75, "social": 0.5},
			"slots": [Vector2(450, 392), Vector2(482, 392)], "facing": ["up", "up"],
			"poses": ["idle", "nod", "talk_gesture"], "open": Vector2(6.0, 19.5),
			"duration": Vector2(0.35, 0.75),
		},
		{
			"id": "kbw_east_chat", "kind": "well", "label": "Ngobrol bersama tetangga distrik bawah",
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
				Vector2(320, 695), Vector2(860, 360), Vector2(720, 700), Vector2(640, 820),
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
			"id": "meadow_windmill", "kind": "watch", "label": "Menikmati angin di kincir Padang Angin",
			"needs": {"fun": 0.85, "energy": 0.45, "social": 0.4},
			"slots": [Vector2(284, 212), Vector2(316, 212)], "facing": ["up", "up"],
			"poses": ["idle", "stretch", "talk_gesture"],
			"duration": Vector2(0.4, 0.8),
		},
		{
			"id": "meadow_plaza", "kind": "well", "label": "Bercengkerama di pelataran Padang Angin",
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
			"id": "lake_temple_yard", "kind": "watch", "label": "Menyapa di pelataran Kuil Cahaya",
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

	"swamp": [
		{
			"id": "swamp_hut", "kind": "shelter", "label": "Meracik & bersemedi di pondok rawa",
			"needs": {"energy": 0.85, "hunger": 0.5},
			"slots": [Vector2(490, 290), Vector2(516, 296)], "facing": ["down", "left"],
			"poses": ["pray", "pound_herbs", "drink"], "shelter": true,
			"duration": Vector2(0.45, 0.85),
		},
		{
			"id": "swamp_stroll", "kind": "stroll", "label": "Mengumpulkan herbal rawa aman",
			"needs": {"fun": 0.8, "social": 0.3},
			"points": [
				Vector2(462, 276), Vector2(520, 282), Vector2(512, 320), Vector2(466, 316),
			],
			"capacity": 99, "duration": Vector2(0.4, 0.8),
		},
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
	var h: float = fposmod(hour, 24.0)
	return (h >= o.x and h < o.y) if o.x <= o.y else (h >= o.x or h < o.y)

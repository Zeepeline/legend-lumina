class_name NpcScheduleDatabase
extends RefCounted
## Jadwal aktivitas harian NPC ala RDR2 berdasarkan jam dunia (GameStateStore.world_hour 0..24).
## Pose aktivitas: idle, farm, forge, sell, water, sit, patrol, wave, nod, point, carry,
## carry_sack, carry_basket, carry_pack, sweep,
## talk_gesture, read, write, eat, drink, give, receive, handshake, lean, stretch, yawn, clap,
## cheer, kneel, pray, fish, cook, pound_herbs, chop_wood, lift_crate, repair, brush_horse,
## hang_fish, mend_net, bow, salute, laugh, cry, cough, sneeze, sleep, wake, argue, hug, dance.

const SCHEDULES: Dictionary = {
	"PakDarto": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(656, 656), "facing": "left", "pose": "farm",
			"waypoints": [Vector2(592, 632), Vector2(736, 632), Vector2(736, 680), Vector2(592, 680)],
			"wp_facing": ["right", "down", "left", "up"],
			"activity": "Bertani merawat petak kebun",
		},
		{"start": 11.0, "end": 14.0, "pos": Vector2(490, 676), "facing": "right", "pose": "idle", "activity": "Istirahat siang di alun-alun desa"},
		{
			"start": 14.0, "end": 18.0, "pos": Vector2(656, 784), "facing": "right", "pose": "water",
			"waypoints": [Vector2(592, 760), Vector2(736, 760), Vector2(736, 808), Vector2(592, 808)],
			"wp_facing": ["right", "down", "left", "up"],
			"activity": "Menyiram ladang gandum selatan dekat kincir",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(184, 266), "facing": "right", "pose": "idle", "activity": "Pulang di depan rumah"},
	],
	"BuLastri": [
		{
			"start": 6.0, "end": 11.5, "pos": Vector2(656, 656), "facing": "right", "pose": "farm",
			"waypoints": [Vector2(592, 632), Vector2(736, 632), Vector2(736, 680), Vector2(592, 680)],
			"wp_facing": ["right", "down", "left", "up"],
			"activity": "Mencangkul dan merawat ladang gandum utara dekat kincir",
		},
		{"start": 11.5, "end": 13.5, "pos": Vector2(534, 674), "facing": "left", "pose": "idle", "activity": "Beristirahat siang di alun-alun desa"},
		{
			"start": 13.5, "end": 18.0, "pos": Vector2(656, 784), "facing": "right", "pose": "water",
			"waypoints": [Vector2(592, 760), Vector2(736, 760), Vector2(736, 808), Vector2(592, 808)],
			"wp_facing": ["right", "down", "left", "up"],
			"activity": "Menyiram ladang gandum selatan dekat kincir",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(343, 590), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah Lastri"},
	],
	"PakTarma": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(934, 434), "facing": "right", "pose": "chop_wood",
			"waypoints": [Vector2(934, 434), Vector2(934, 456)],
			"wp_facing": ["down", "up"],
			"activity": "Membelah kayu bakar di tepi hutan desa",
		},
		{"start": 12.0, "end": 14.0, "pos": Vector2(492, 674), "facing": "right", "pose": "idle", "activity": "Beristirahat siang di alun-alun desa"},
		{
			"start": 14.0, "end": 18.0, "pos": Vector2(934, 434), "facing": "right", "pose": "chop_wood",
			"waypoints": [Vector2(934, 434), Vector2(934, 456)],
			"wp_facing": ["down", "up"],
			"activity": "Menyiapkan tumpukan kayu bakar sore",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(176, 590), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah tepi selatan"},
	],
	"Lina": [
		{
			"start": 6.0, "end": 8.5, "pos": Vector2(534, 670), "facing": "left", "pose": "idle",
			"waypoints": [Vector2(534, 670), Vector2(488, 670)],
			"activity": "Jalan pagi di alun-alun desa",
		},
		{"start": 8.5, "end": 15.0, "pos": Vector2(636, 516), "facing": "up", "pose": "idle", "activity": "Belanja dan bersosialisasi di desa"},
		{"start": 15.0, "end": 19.0, "pos": Vector2(697, 564), "facing": "down", "pose": "sit", "activity": "Duduk santai di bangku desa"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(216, 266), "facing": "left", "pose": "idle", "activity": "Beristirahat di rumah"},
	],
	"TetuaBram": [
		{
			"start": 6.0, "end": 9.0, "pos": Vector2(486, 145), "facing": "down", "pose": "wave",
			"waypoints": [Vector2(486, 145), Vector2(512, 168), Vector2(538, 145)],
			"activity": "Menyambut warga pagi",
		},
		{"start": 9.0, "end": 12.0, "pos": Vector2(512, 538), "facing": "down", "pose": "idle", "activity": "Berkeliling menyapa warga desa"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(506, 700), "facing": "down", "pose": "idle", "activity": "Memantau alun-alun desa"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(486, 145), "facing": "down", "pose": "idle", "activity": "Kembali ke rumah tetua"},
	],
	"Penjaga": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(468, 938), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(468, 938), Vector2(552, 938), Vector2(512, 848), Vector2(496, 780), Vector2(532, 780), Vector2(512, 884)],
			"activity": "Patroli jalan & gerbang selatan desa",
		},
		{
			"start": 18.0, "end": 6.0, "pos": Vector2(468, 938), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(468, 938), Vector2(552, 938)],
			"activity": "Jaga malam gerbang selatan",
		},
	],
	"PakBesi": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(876, 846), "facing": "left", "pose": "forge", "activity": "Menempa pedang di landasan"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(876, 846), "facing": "down", "pose": "idle", "activity": "Menutup bengkel"},
	],
	"BuSari": [
		{"start": 6.0, "end": 20.0, "pos": Vector2(636, 492), "facing": "down", "pose": "sell", "activity": "Menawarkan dagangan desa"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(636, 492), "facing": "down", "pose": "sweep", "activity": "Membereskan dagangan"},
	],
	"BudiKurir": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(1100, 705), "facing": "right", "pose": "carry_pack",
			"waypoints": [Vector2(1100, 705), Vector2(1300, 580), Vector2(1480, 580), Vector2(1435, 595), Vector2(1300, 360), Vector2(1140, 460)],
			"activity": "Mengantar surat & memeriksa kereta kota",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(1130, 590), "facing": "down", "pose": "idle", "activity": "Beristirahat & mengobrol di distrik gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1100, 705), "facing": "down", "pose": "lean", "activity": "Istirahat dekat barak kurir"},
	],
	"PrajuritAnggara": [
		{
			"start": 6.0, "end": 20.0, "pos": Vector2(330, 500), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(330, 500), Vector2(450, 500), Vector2(450, 380), Vector2(330, 380)],
			"activity": "Patroli halaman garnisun kota",
		},
		{
			"start": 20.0, "end": 6.0, "pos": Vector2(330, 500), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(330, 500), Vector2(430, 500)],
			"activity": "Jaga malam garnisun",
		},
	],
	"PedagangKota": [
		{"start": 6.0, "end": 20.0, "pos": Vector2(700, 590), "facing": "down", "pose": "sell", "activity": "Menawarkan dagangan di Pasar Lumina"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(700, 590), "facing": "down", "pose": "idle", "activity": "Membereskan lapak pasar"},
	],
	"PandaiBesiKota": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(940, 590), "facing": "down", "pose": "forge", "activity": "Menempa perlengkapan tempur kota"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(940, 590), "facing": "down", "pose": "idle", "activity": "Menutup bengkel tempa kota"},
	],
	"JuruLelangBastian": [
		{"start": 8.0, "end": 18.0, "pos": Vector2(740, 390), "facing": "down", "pose": "sell", "activity": "Memimpin lelang barang langka"},
		{"start": 18.0, "end": 8.0, "pos": Vector2(740, 390), "facing": "down", "pose": "idle", "activity": "Mencatat arsip lelang malam"},
	],
	"WargaPasar": [
		{
			"start": 6.0, "end": 10.0, "pos": Vector2(660, 760), "facing": "up", "pose": "patrol",
			"waypoints": [Vector2(660, 760), Vector2(540, 620), Vector2(680, 520), Vector2(800, 720), Vector2(920, 650)],
			"activity": "Berbelanja keliling Pasar Lumina",
		},
		{"start": 10.0, "end": 18.0, "pos": Vector2(740, 720), "facing": "up", "pose": "idle", "activity": "Bersantai & belanja di Pasar Lumina"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(600, 290), "facing": "down", "pose": "idle", "activity": "Pulang dari pasar"},
	],
	"PenjagaPasar": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1325, 645), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(1325, 645), Vector2(1140, 620), Vector2(960, 620), Vector2(1140, 620), Vector2(1325, 590)],
			"activity": "Patroli jalan & gerbang timur pasar",
		},
		{
			"start": 18.0, "end": 6.0, "pos": Vector2(1325, 645), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(1325, 645), Vector2(1260, 620)],
			"activity": "Jaga malam gerbang pasar",
		},
	],
	"GuruTuaAkademi": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(600, 556), "facing": "down", "pose": "point",
			"waypoints": [Vector2(600, 556), Vector2(704, 540), Vector2(796, 576)],
			"activity": "Mengajar ilmu sihir pagi",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(796, 576), "facing": "down", "pose": "idle", "activity": "Membimbing murid berkeliling kampus"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1152, 568), "facing": "down", "pose": "idle", "activity": "Bermeditasi di jalan batu utara Student Center"},
	],
	"MuridAkademi": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(680, 790), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(680, 790), Vector2(744, 780), Vector2(704, 560), Vector2(896, 578), Vector2(820, 760)],
			"activity": "Berlatih mantra mengelilingi halaman akademi",
		},
		{"start": 12.0, "end": 16.0, "pos": Vector2(1096, 828), "facing": "up", "pose": "read", "activity": "Membaca gulungan di teras Student Center"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(704, 760), "facing": "down", "pose": "idle", "activity": "Bersantai di pelataran akademi"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(208, 562), "facing": "down", "pose": "idle", "activity": "Istirahat di pelataran asrama"},
	],
	"PenjagaAkademi": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(660, 902), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(660, 902), Vector2(756, 902), Vector2(842, 860), Vector2(704, 820), Vector2(540, 860)],
			"activity": "Patroli gerbang & plaza Akademi Lumina",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(756, 904), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang akademi"},
	],
	"MuridAkademi2": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(560, 556), "facing": "down", "pose": "talk_gesture",
			"waypoints": [Vector2(560, 556), Vector2(664, 540), Vector2(744, 540)],
			"activity": "Berdiskusi di pelataran gedung utama",
		},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1096, 736), "facing": "down", "pose": "idle", "activity": "Belajar & bersosialisasi di Student Center"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(250, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi3": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(896, 576), "facing": "left", "pose": "idle", "activity": "Menghafal mantra & berkeliling pelataran"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(295, 869), "facing": "down", "pose": "eat", "activity": "Makan siang & santai di kampus"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(285, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi4": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(680, 790), "facing": "down", "pose": "idle", "activity": "Berjalan-jalan & berlatih di halaman bawah"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(420, 712), "facing": "down", "pose": "idle", "activity": "Beristirahat & ngobrol di taman akademi"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(320, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi5": [
		{"start": 6.0, "end": 11.0, "pos": Vector2(1118, 260), "facing": "right", "pose": "idle", "activity": "Menyemangati & berkeliling kampus utara"},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1118, 286), "facing": "down", "pose": "idle", "activity": "Berlatih & bersantai di akademi"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(355, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi6": [
		{"start": 6.0, "end": 11.0, "pos": Vector2(1040, 564), "facing": "left", "pose": "cheer", "waypoints": [Vector2(1040, 564), Vector2(964, 564), Vector2(1140, 564)], "activity": "Bersorak saat latihan pagi"},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1140, 564), "facing": "down", "pose": "idle", "activity": "Berlatih & mengobrol di akademi"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(390, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi7": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(330, 896), "facing": "down", "pose": "eat", "activity": "Sarapan & ngobrol di kampus"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(445, 891), "facing": "down", "pose": "eat", "activity": "Makan siang & jalan-jalan kampus"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(411, 572), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi8": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(370, 720), "facing": "down", "pose": "idle", "activity": "Bercanda & berkeliling taman akademi"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(560, 556), "facing": "down", "pose": "idle", "activity": "Mengulang pelajaran bersama teman"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(250, 648), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi9": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(1096, 730), "facing": "down", "pose": "carry",
			"waypoints": [Vector2(1096, 730), Vector2(896, 578), Vector2(704, 540), Vector2(540, 540), Vector2(260, 320)],
			"activity": "Mengantar & meminjam buku perpustakaan",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(1240, 480), "facing": "down", "pose": "idle", "activity": "Membantu urusan asrama & kebun"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(291, 648), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi10": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1072, 848), "facing": "down", "pose": "idle", "activity": "Membaca pengumuman & bersantai di teras kafe"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(896, 576), "facing": "down", "pose": "idle", "activity": "Bertukar catatan dengan teman"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(320, 648), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi11": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(290, 372), "facing": "right", "pose": "idle", "activity": "Mengamati bunga & berkeliling taman barat"},
		{
			"start": 12.0, "end": 18.0, "pos": Vector2(263, 300), "facing": "down", "pose": "water",
			"waypoints": [Vector2(263, 300), Vector2(360, 540), Vector2(300, 842), Vector2(360, 720)],
			"activity": "Merawat tanaman & taman akademi",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(352, 609), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi12": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(886, 568), "facing": "down", "pose": "stretch", "activity": "Meregangkan badan & bersiap kelas"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(1096, 806), "facing": "down", "pose": "idle", "activity": "Bersantai di teras Student Center"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(390, 612), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"MuridAkademi13": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1150, 412), "facing": "down", "pose": "idle", "activity": "Menikmati taman & pelataran timur"},
		{
			"start": 12.0, "end": 18.0, "pos": Vector2(1124, 760), "facing": "down", "pose": "write",
			"waypoints": [Vector2(1124, 760), Vector2(1044, 752), Vector2(1096, 846)],
			"activity": "Menulis jurnal di teras Student Center",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(425, 612), "facing": "down", "pose": "idle", "activity": "Kembali ke asrama mahasiswa"},
	],
	"PetugasDewan": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(688, 412), "facing": "down", "pose": "write",
			"waypoints": [Vector2(688, 412), Vector2(500, 520), Vector2(350, 408)],
			"activity": "Mencatat urusan warga pagi",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(688, 444), "facing": "down", "pose": "idle", "activity": "Meninjau & menyapa warga permukiman"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(310, 244), "facing": "down", "pose": "idle", "activity": "Beristirahat di balai dewan"},
	],
	"WargaPermukiman": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(420, 540), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(420, 540), Vector2(620, 520), Vector2(780, 520), Vector2(540, 680)],
			"activity": "Berjalan santai di permukiman",
		},
		{"start": 12.0, "end": 17.0, "pos": Vector2(450, 520), "facing": "down", "pose": "sit", "activity": "Beristirahat di teras permukiman"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(300, 668), "facing": "down", "pose": "idle", "activity": "Pulang ke rumah permukiman"},
	],
	"PenjagaPerm": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(260, 540), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(260, 540), Vector2(480, 520), Vector2(704, 520), Vector2(540, 680), Vector2(260, 580)],
			"activity": "Patroli jalan & gerbang permukiman",
		},
		{
			"start": 18.0, "end": 6.0, "pos": Vector2(260, 540), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(260, 540), Vector2(340, 520)],
			"activity": "Jaga malam permukiman",
		},
	],
	"GuruLestari": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(560, 600), "facing": "down", "pose": "idle", "activity": "Mengajar & menyapa warga distrik bawah"},
		{
			"start": 12.0, "end": 18.0, "pos": Vector2(560, 630), "facing": "down", "pose": "pound_herbs",
			"waypoints": [Vector2(560, 630), Vector2(640, 510), Vector2(490, 620)],
			"activity": "Meracik & membagikan ramuan penyembuh",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(725, 456), "facing": "down", "pose": "idle", "activity": "Istirahat di pelataran bawah"},
	],
	"PengawasGelanggang": [
		{
			"start": 8.0, "end": 20.0, "pos": Vector2(655, 700), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(655, 700), Vector2(462, 714), Vector2(490, 620), Vector2(640, 510), Vector2(655, 670)],
			"activity": "Mengawasi arena & alun-alun gelanggang",
		},
		{"start": 20.0, "end": 8.0, "pos": Vector2(655, 700), "facing": "down", "pose": "idle", "activity": "Menjaga gerbang gelanggang malam"},
	],
	"PedagangMalam": [
		{"start": 6.0, "end": 17.0, "pos": Vector2(500, 640), "facing": "down", "pose": "idle", "activity": "Menyiapkan stok & jalan santai"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(500, 640), "facing": "down", "pose": "sell", "activity": "Membuka lapak pasar malam"},
	],
	"WargaBawah": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(320, 560), "facing": "right", "pose": "idle", "activity": "Beraktivitas & ngobrol di distrik bawah"},
		{
			"start": 14.0, "end": 20.0, "pos": Vector2(360, 580), "facing": "up", "pose": "patrol",
			"waypoints": [Vector2(360, 580), Vector2(480, 510), Vector2(640, 510), Vector2(490, 620), Vector2(320, 560)],
			"activity": "Berjalan-jalan sore di distrik bawah",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(792, 660), "facing": "down", "pose": "yawn", "activity": "Mengantuk di depan rumah"},
	],
	"KaptenBratasena": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(410, 265), "facing": "down", "pose": "salute",
			"waypoints": [Vector2(410, 265), Vector2(380, 380), Vector2(450, 440), Vector2(330, 440)],
			"activity": "Memimpin inspeksi barak gerbang",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(410, 265), "facing": "down", "pose": "idle", "activity": "Meninjau pos & kedai gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(410, 265), "facing": "down", "pose": "idle", "activity": "Menyusun laporan patroli malam"},
	],
	"PemanahRaka": [
		{
			"start": 6.0, "end": 14.0, "pos": Vector2(380, 590), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(380, 590), Vector2(450, 590), Vector2(450, 500), Vector2(330, 500)],
			"activity": "Mengawasi sisi selatan gerbang",
		},
		{"start": 14.0, "end": 19.0, "pos": Vector2(380, 590), "facing": "down", "pose": "idle", "activity": "Istirahat sore di distrik gerbang"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(380, 590), "facing": "down", "pose": "idle", "activity": "Berjaga malam di pos panah"},
	],
	"PakSardi": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(1470, 608), "facing": "down", "pose": "bow",
			"waypoints": [Vector2(1470, 608), Vector2(1420, 560), Vector2(1360, 560)],
			"activity": "Menyambut pendatang di pos gerbang",
		},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1470, 608), "facing": "down", "pose": "idle", "activity": "Berbincang bersama warga gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1595, 456), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos kafilah"},
	],
	"PerekrutBayaran": [
		{"start": 8.0, "end": 15.0, "pos": Vector2(1027, 665), "facing": "down", "pose": "sell", "activity": "Menawarkan jasa tentara bayaran"},
		{"start": 15.0, "end": 20.0, "pos": Vector2(1027, 665), "facing": "down", "pose": "drink", "activity": "Mencari kabar & minum di kedai gerbang"},
		{"start": 20.0, "end": 8.0, "pos": Vector2(870, 360), "facing": "down", "pose": "idle", "activity": "Menghitung kontrak bayaran malam"},
	],
	"PenjagaGerbangL": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1256, 492), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(1256, 492), Vector2(1256, 580), Vector2(1200, 540), Vector2(1256, 410)],
			"activity": "Memeriksa pelintas gerbang kiri",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1256, 492), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang kiri"},
	],
	"PenjagaGerbangR": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1344, 492), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(1344, 492), Vector2(1344, 580), Vector2(1400, 540), Vector2(1344, 410)],
			"activity": "Memeriksa pelintas gerbang kanan",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1344, 492), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang kanan"},
	],
	"PrajuritLatihan": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(430, 470), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(430, 470), Vector2(330, 470), Vector2(330, 560), Vector2(430, 560)],
			"activity": "Berlatih formasi di halaman garnisun",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(430, 470), "facing": "down", "pose": "stretch", "activity": "Merapikan perlengkapan latihan"},
	],
	"WargaGerbang": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(1030, 610), "facing": "right", "pose": "carry_basket",
			"waypoints": [Vector2(1030, 610), Vector2(1140, 540), Vector2(1300, 540), Vector2(1140, 460)],
			"activity": "Membawa barang melewati gerbang kota",
		},
		{"start": 12.0, "end": 19.0, "pos": Vector2(1060, 560), "facing": "down", "pose": "idle", "activity": "Bersantai di sekitar kedai gerbang"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(860, 196), "facing": "down", "pose": "idle", "activity": "Menunggu penginapan dibuka"},
	],
	"KusirGerbang": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(1580, 610), "facing": "left", "pose": "brush_horse",
			"waypoints": [Vector2(1580, 610), Vector2(1520, 610), Vector2(1620, 504)],
			"activity": "Merawat kuda dan memeriksa kereta",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(1500, 580), "facing": "down", "pose": "idle", "activity": "Istirahat & minum di distrik gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1640, 472), "facing": "down", "pose": "lean", "activity": "Beristirahat di pos kafilah"},
	],
	"PenjagaTembokBarat": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(850, 625), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(850, 625), Vector2(960, 580), Vector2(1060, 580), Vector2(850, 580)],
			"activity": "Patroli sisi barat tembok gerbang",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(850, 625), "facing": "right", "pose": "salute", "activity": "Menjaga pos tembok malam"},
	],
	"PembeliPasarBarat": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(520, 620), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(520, 620), Vector2(598, 514), Vector2(680, 650), Vector2(537, 673), Vector2(495, 814)],
			"activity": "Membandingkan dagangan pasar barat",
		},
		{"start": 11.0, "end": 18.0, "pos": Vector2(560, 620), "facing": "down", "pose": "idle", "activity": "Jalan-jalan & belanja di Pasar Lumina"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(592, 1118), "facing": "down", "pose": "idle", "activity": "Bersiap pulang dari pasar"},
	],
	"PembeliPasarTimur": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(1080, 620), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(1080, 620), Vector2(1002, 514), Vector2(920, 650), Vector2(1057, 673), Vector2(1005, 814)],
			"activity": "Berbelanja kebutuhan rumah tangga",
		},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1040, 620), "facing": "down", "pose": "idle", "activity": "Mengobrol & jajan di Pasar Lumina"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(944, 1118), "facing": "down", "pose": "yawn", "activity": "Menunggu gerbang pasar ditutup"},
	],
	"PedagangSayurPasar": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(506, 770), "facing": "down", "pose": "sell", "activity": "Menata dan menawarkan sayuran segar"},
		{
			"start": 19.0, "end": 6.0, "pos": Vector2(506, 770), "facing": "down", "pose": "carry_basket",
			"waypoints": [Vector2(506, 770), Vector2(455, 770), Vector2(455, 814), Vector2(540, 814), Vector2(592, 910)],
			"activity": "Mengangkut sisa dagangan",
		},
	],
	"PenyapuPasar": [
		{
			"start": 5.0, "end": 10.0, "pos": Vector2(820, 850), "facing": "down", "pose": "sweep",
			"waypoints": [Vector2(820, 850), Vector2(800, 740), Vector2(740, 720), Vector2(860, 720)],
			"activity": "Membersihkan jalan pasar pagi",
		},
		{
			"start": 10.0, "end": 18.0, "pos": Vector2(820, 850), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(820, 850), Vector2(680, 720), Vector2(800, 480), Vector2(920, 720)],
			"activity": "Mengumpulkan sampah pasar",
		},
		{"start": 18.0, "end": 5.0, "pos": Vector2(938, 290), "facing": "down", "pose": "idle", "activity": "Istirahat setelah pasar tutup"},
	],
	"KurirPasar": [
		{
			"start": 6.0, "end": 15.0, "pos": Vector2(800, 280), "facing": "down", "pose": "carry_pack",
			"waypoints": [Vector2(800, 280), Vector2(540, 340), Vector2(560, 620), Vector2(800, 740), Vector2(1040, 620), Vector2(1060, 340)],
			"activity": "Mengantar pesanan antar-kios",
		},
		{"start": 15.0, "end": 19.0, "pos": Vector2(800, 480), "facing": "down", "pose": "idle", "activity": "Istirahat & minum di plaza pasar"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(800, 280), "facing": "down", "pose": "lean", "activity": "Menunggu kiriman malam"},
	],
	"WargaPermukiman2": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(760, 520), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(760, 520), Vector2(900, 520), Vector2(1050, 520), Vector2(900, 680), Vector2(704, 680)],
			"activity": "Berjalan di alun-alun permukiman",
		},
		{"start": 11.0, "end": 18.0, "pos": Vector2(760, 520), "facing": "down", "pose": "idle", "activity": "Bercengkerama di distrik permukiman"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(465, 742), "facing": "down", "pose": "idle", "activity": "Pulang ke rumah"},
	],
	"BangsawanKota": [
		{
			"start": 7.0, "end": 11.0, "pos": Vector2(704, 360), "facing": "down", "pose": "talk_gesture",
			"waypoints": [Vector2(704, 360), Vector2(704, 460), Vector2(780, 520)],
			"activity": "Menyapa warga di depan manor",
		},
		{"start": 11.0, "end": 17.0, "pos": Vector2(704, 520), "facing": "down", "pose": "idle", "activity": "Berjalan santai di taman permukiman"},
		{"start": 17.0, "end": 7.0, "pos": Vector2(704, 312), "facing": "up", "pose": "idle", "activity": "Kembali ke kediaman bangsawan"},
	],
	"PerawatKota": [
		{"start": 6.0, "end": 11.0, "pos": Vector2(900, 684), "facing": "down", "pose": "pound_herbs", "activity": "Menyiapkan ramuan untuk klinik"},
		{
			"start": 11.0, "end": 15.0, "pos": Vector2(900, 684), "facing": "down", "pose": "carry_basket",
			"waypoints": [Vector2(900, 684), Vector2(900, 520), Vector2(704, 520), Vector2(704, 680)],
			"activity": "Mengantar ramuan ke warga permukiman",
		},
		{"start": 15.0, "end": 19.0, "pos": Vector2(900, 680), "facing": "down", "pose": "idle", "activity": "Istirahat sore di taman permukiman"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(1002, 236), "facing": "down", "pose": "idle", "activity": "Pulang setelah dinas klinik"},
	],
	"PeziarahKatedral": [
		{"start": 6.0, "end": 11.0, "pos": Vector2(1050, 460), "facing": "up", "pose": "pray", "activity": "Berdoa di pelataran katedral"},
		{"start": 11.0, "end": 18.0, "pos": Vector2(1050, 520), "facing": "down", "pose": "idle", "activity": "Berjalan tenang mengelilingi taman & katedral"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1050, 460), "facing": "down", "pose": "kneel", "activity": "Menyalakan lilin malam"},
	],
	"TukangKebunKota": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(1186, 820), "facing": "up", "pose": "water",
			"waypoints": [Vector2(1186, 820), Vector2(1186, 768), Vector2(1186, 600), Vector2(1050, 520)],
			"activity": "Merawat taman air mancur",
		},
		{"start": 13.0, "end": 16.0, "pos": Vector2(1186, 768), "facing": "down", "pose": "idle", "activity": "Beristirahat di taman air mancur"},
		{
			"start": 16.0, "end": 20.0, "pos": Vector2(1186, 820), "facing": "down", "pose": "sweep",
			"waypoints": [Vector2(1186, 820), Vector2(1166, 750), Vector2(1206, 750)],
			"activity": "Membersihkan taman sore",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(1002, 236), "facing": "down", "pose": "idle", "activity": "Pulang dari taman kota"},
	],
	"PenambangKota": [
		{
			"start": 6.0, "end": 14.0, "pos": Vector2(180, 912), "facing": "down", "pose": "lift_crate",
			"waypoints": [Vector2(180, 912), Vector2(280, 860), Vector2(280, 740), Vector2(280, 660)],
			"activity": "Mengangkut bijih dari mulut tambang",
		},
		{"start": 14.0, "end": 19.0, "pos": Vector2(290, 660), "facing": "down", "pose": "drink", "activity": "Rehat & makan bersama pekerja bawah"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(792, 660), "facing": "down", "pose": "cough", "activity": "Beristirahat setelah bekerja"},
	],
	"PekerjaBawah1": [
		{
			"start": 6.0, "end": 14.0, "pos": Vector2(316, 700), "facing": "right", "pose": "carry",
			"waypoints": [Vector2(316, 700), Vector2(348, 695), Vector2(460, 714), Vector2(490, 620), Vector2(320, 660)],
			"activity": "Memindahkan bahan ke gelanggang",
		},
		{"start": 14.0, "end": 18.0, "pos": Vector2(290, 658), "facing": "down", "pose": "idle", "activity": "Istirahat sore di distrik bawah"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(316, 700), "facing": "down", "pose": "eat", "activity": "Makan malam bersama pekerja"},
	],
	"PekerjaBawah2": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(760, 510), "facing": "left", "pose": "repair",
			"waypoints": [Vector2(760, 510), Vector2(640, 510), Vector2(480, 510), Vector2(480, 392)],
			"activity": "Memperbaiki peralatan distrik bawah",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(640, 510), "facing": "down", "pose": "idle", "activity": "Ngobrol santai di distrik bawah"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(776, 208), "facing": "down", "pose": "idle", "activity": "Menjaga bengkel malam"},
	],
	"TukangKayuBawah": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(245, 430), "facing": "down", "pose": "chop_wood",
			"waypoints": [Vector2(245, 430), Vector2(320, 510), Vector2(480, 510)],
			"activity": "Memotong & mengantar kayu pekerja",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(319, 656), "facing": "down", "pose": "idle", "activity": "Istirahat makan di meja pekerja"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(245, 430), "facing": "down", "pose": "stretch", "activity": "Merapikan bengkel kayu"},
	],
	"WargaBawah2": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(970, 520), "facing": "left", "pose": "carry_basket",
			"waypoints": [Vector2(970, 520), Vector2(820, 510), Vector2(640, 510), Vector2(720, 700), Vector2(980, 510)],
			"activity": "Mengantar makanan untuk pekerja",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(850, 520), "facing": "down", "pose": "idle", "activity": "Berbincang dengan warga distrik bawah"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(990, 746), "facing": "down", "pose": "sit", "activity": "Duduk di depan rumah pekerja"},
	],
	"BuRina": [
		{
			"start": 6.0, "end": 20.0, "pos": Vector2(232, 86), "facing": "down", "pose": "sell",
			"waypoints": [Vector2(232, 86), Vector2(204, 86), Vector2(262, 86)],
			"activity": "Melayani tamu di konter bar tavern",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(232, 86), "facing": "down", "pose": "idle", "activity": "Menjaga konter bar tavern malam"},
	],
	"BuLaras": [
		{
			"start": 6.0, "end": 20.0, "pos": Vector2(150, 96), "facing": "down", "pose": "sell",
			"waypoints": [Vector2(150, 96), Vector2(190, 100), Vector2(160, 165), Vector2(115, 96)],
			"activity": "Melayani tamu penginapan kota",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(150, 96), "facing": "down", "pose": "idle", "activity": "Merapikan penginapan malam"},
	],
	"Arsiparis": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(160, 98), "facing": "down", "pose": "read",
			"waypoints": [Vector2(160, 98), Vector2(82, 98), Vector2(238, 98), Vector2(160, 104)],
			"activity": "Merawat arsip sejarah Lumina",
		},
		{
			"start": 18.0, "end": 6.0, "pos": Vector2(160, 98), "facing": "down", "pose": "write",
			"waypoints": [Vector2(160, 98), Vector2(160, 104)],
			"activity": "Menyusun catatan kuno malam",
		},
	],
	"BuWulan": [
		{"start": 6.0, "end": 7.0, "pos": Vector2(236, 104), "facing": "down", "pose": "wake", "activity": "Bangun dan bersiap pagi"},
		{
			"start": 7.0, "end": 14.0, "pos": Vector2(148, 104), "facing": "down", "pose": "sweep",
			"waypoints": [Vector2(148, 104), Vector2(228, 108), Vector2(88, 128)],
			"activity": "Merapikan rumah keluarga Lina",
		},
		{
			"start": 14.0, "end": 21.0, "pos": Vector2(88, 104), "facing": "up", "pose": "cook",
			"waypoints": [Vector2(88, 104), Vector2(148, 104)],
			"wp_facing": ["up", "down"],
			"activity": "Menyiapkan makan malam di rumah",
		},
		{"start": 21.0, "end": 6.0, "pos": Vector2(236, 104), "facing": "right", "pose": "sleep", "activity": "Tidur di rumah"},
	],
	"PendetaElian": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(215, 130), "facing": "down", "pose": "kneel",
			"waypoints": [Vector2(215, 130), Vector2(160, 120), Vector2(125, 165), Vector2(195, 165)],
			"activity": "Menjaga altar Kuil Cahaya",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(215, 130), "facing": "down", "pose": "pray", "activity": "Berdoa malam di kuil"},
	],
	"PendetaKatedral": [
		{
			"start": 6.0, "end": 14.0, "pos": Vector2(160, 112), "facing": "up", "pose": "pray",
			"waypoints": [Vector2(160, 112), Vector2(118, 92), Vector2(202, 92)],
			"activity": "Memimpin doa pagi di Katedral Lumina",
		},
		{
			"start": 14.0, "end": 19.0, "pos": Vector2(160, 156), "facing": "down", "pose": "talk_gesture",
			"waypoints": [Vector2(160, 156), Vector2(160, 182)],
			"activity": "Menyambut peziarah di lorong Katedral",
		},
		{"start": 19.0, "end": 6.0, "pos": Vector2(160, 112), "facing": "up", "pose": "read", "activity": "Membaca kitab bintang malam di altar"},
	],
	"PertapaSura": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(490, 290), "facing": "down", "pose": "pound_herbs",
			"waypoints": [Vector2(490, 290), Vector2(466, 316), Vector2(516, 296)],
			"activity": "Meracik penawar racun di rawa",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(490, 290), "facing": "down", "pose": "idle", "activity": "Mencari herbal segar sekitar pondok"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(490, 290), "facing": "down", "pose": "pray", "activity": "Bersemedi di pondok rawa"},
	],
	"PemburuRaka": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(540, 115), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(540, 115), Vector2(588, 115), Vector2(552, 96), Vector2(492, 112), Vector2(540, 130)],
			"activity": "Mengamati jejak monster hutan",
		},
		{"start": 13.0, "end": 18.0, "pos": Vector2(540, 115), "facing": "down", "pose": "idle", "activity": "Memeriksa perbekalan pos pemburu"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(540, 115), "facing": "down", "pose": "idle", "activity": "Berjaga di perkemahan hutan"},
	],
	"PakTeguh": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(1240, 770), "facing": "down", "pose": "water",
			"waypoints": [Vector2(1240, 770), Vector2(1278, 790), Vector2(1180, 785)],
			"activity": "Memeriksa tepi Sungai Senja",
		},
		{"start": 12.0, "end": 20.0, "pos": Vector2(1240, 770), "facing": "down", "pose": "idle", "activity": "Menyusuri pos tepi sungai"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(1240, 770), "facing": "down", "pose": "idle", "activity": "Beristirahat dekat pos sungai"},
	],
	"PakGun": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(930, 175), "facing": "down", "pose": "fish",
			"waypoints": [Vector2(930, 175), Vector2(955, 245)],
			"activity": "Memancing di tepi Danau Cermin",
		},
		{"start": 12.0, "end": 19.0, "pos": Vector2(1024, 520), "facing": "down", "pose": "idle", "activity": "Mengobrol & berjalan di tepi danau"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(1113, 320), "facing": "down", "pose": "sit", "activity": "Menikmati angin danau"},
	],
	# Desa Pesisir
	# Nelayan berdiri di anjungan bawah FishingDock (origin 944, 1120).
	"NelayanTua": [
		{"start": 5.5, "end": 11.5, "pos": Vector2(1008, 1528), "facing": "left", "pose": "fish", "activity": "Memancing kakap di anjungan dermaga"},
		{"start": 11.5, "end": 13.0, "pos": Vector2(1748, 1412), "facing": "left", "pose": "idle", "activity": "Istirahat siang di dekat tangga dermaga"},
		{"start": 13.0, "end": 18.0, "pos": Vector2(1008, 1528), "facing": "left", "pose": "fish", "activity": "Memancing sore di anjungan dermaga"},
		{"start": 18.0, "end": 5.5, "pos": Vector2(1748, 1368), "facing": "down", "pose": "idle", "activity": "Pulang ke kios dermaga"},
	],
	"PenjemurIkan": [
		{
			"start": 6.0, "end": 11.5, "pos": Vector2(1330, 1048), "facing": "up", "pose": "hang_fish",
			"waypoints": [Vector2(1330, 1048), Vector2(1380, 1052)],
			"wp_facing": ["up", "up"],
			"activity": "Menjemur ikan di rak tepi teluk",
		},
		{"start": 11.5, "end": 13.0, "pos": Vector2(1452, 1058), "facing": "down", "pose": "idle", "activity": "Istirahat siang memandangi teluk"},
		{
			"start": 13.0, "end": 16.0, "pos": Vector2(1330, 1048), "facing": "up", "pose": "hang_fish",
			"waypoints": [Vector2(1330, 1048), Vector2(1380, 1052)],
			"wp_facing": ["up", "up"],
			"activity": "Membalik ikan jemuran",
		},
		{
			"start": 16.0, "end": 18.0, "pos": Vector2(1330, 1048), "facing": "up", "pose": "carry_basket",
			"waypoints": [Vector2(1330, 1048), Vector2(1380, 1052)],
			"wp_facing": ["up", "up"],
			"activity": "Mengemas keranjang ikan kering sore",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1610, 612), "facing": "down", "pose": "idle", "activity": "Pulang ke rumah timur"},
	],
	"PembetulJala": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(832, 1298), "facing": "down", "pose": "mend_net", "activity": "Membetulkan jala di pantai"},
		{"start": 12.0, "end": 13.0, "pos": Vector2(850, 1222), "facing": "right", "pose": "idle", "activity": "Memeriksa perahu"},
		{"start": 13.0, "end": 18.0, "pos": Vector2(832, 1298), "facing": "down", "pose": "mend_net", "activity": "Merapikan jala untuk besok pagi"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(408, 1615), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah nelayan barat"},
	],
	"NenekRatih": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(1045, 560), "facing": "down", "pose": "idle", "activity": "Menjemur herbal & menyapa tepi danau"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1127, 320), "facing": "down", "pose": "sit", "activity": "Beristirahat di beranda danau"},
	],
	"Wati": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(192, 314), "facing": "down", "pose": "farm",
			"waypoints": [Vector2(192, 314), Vector2(175, 330), Vector2(230, 315)],
			"activity": "Merawat tanaman padang angin",
		},
		{"start": 11.0, "end": 20.0, "pos": Vector2(280, 320), "facing": "down", "pose": "idle", "activity": "Menikmati angin & ngobrol di padang"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(120, 308), "facing": "down", "pose": "idle", "activity": "Pulang ke rumah padang angin"},
	],
	"PakJoko": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(340, 290), "facing": "down", "pose": "farm",
			"waypoints": [Vector2(340, 290), Vector2(395, 290), Vector2(350, 338)],
			"activity": "Mengolah ladang Padang Angin",
		},
		{"start": 11.0, "end": 20.0, "pos": Vector2(340, 315), "facing": "down", "pose": "idle", "activity": "Beristirahat & berbincang di Padang Angin"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(454, 266), "facing": "down", "pose": "idle", "activity": "Pulang ke pos padang angin"},
	],
	"Darma": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(520, 284), "facing": "left", "pose": "brush_horse",
			"waypoints": [Vector2(520, 284), Vector2(470, 325), Vector2(420, 275)],
			"activity": "Merawat kuda di Padang Angin",
		},
		{"start": 12.0, "end": 20.0, "pos": Vector2(405, 298), "facing": "down", "pose": "idle", "activity": "Berjalan santai & mampir ke lapak"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(484, 266), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos padang"},
	],
	"PedagangBayu": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(248, 372), "facing": "down", "pose": "sell", "activity": "Menawarkan barang di Padang Angin"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(146, 308), "facing": "down", "pose": "lift_crate", "activity": "Mengemasi gerobak dagang"},
	],
	"PenjagaNila": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(565, 1080), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(565, 1080), Vector2(640, 1080), Vector2(705, 1080), Vector2(640, 1030), Vector2(565, 1040)],
			"activity": "Patroli jalur Puncak Beku",
		},
		{
			"start": 18.0, "end": 6.0, "pos": Vector2(565, 1080), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(565, 1080), Vector2(620, 1080)],
			"activity": "Jaga malam pos salju",
		},
	],
	"Sambo": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(1310, 810), "facing": "down", "pose": "chop_wood",
			"waypoints": [Vector2(1310, 810), Vector2(1332, 786), Vector2(1284, 834)],
			"activity": "Menyiapkan kayu perkemahan",
		},
		{"start": 12.0, "end": 18.0, "pos": Vector2(1306, 804), "facing": "down", "pose": "idle", "activity": "Memeriksa sekeliling api unggun"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1310, 810), "facing": "down", "pose": "idle", "activity": "Berjaga di api unggun hutan"},
	],
	"KusirKafilah": [
		{
			"start": 6.0, "end": 13.0, "pos": Vector2(395, 1185), "facing": "down", "pose": "repair",
			"waypoints": [Vector2(395, 1185), Vector2(448, 1158), Vector2(496, 1178)],
			"activity": "Memperbaiki kafilah Jalan Raya Lama",
		},
		{"start": 13.0, "end": 19.0, "pos": Vector2(448, 1158), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos air mancur Jalan Raya"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(395, 1185), "facing": "down", "pose": "sit", "activity": "Beristirahat di samping kereta"},
	],
	# Warga desa tambahan: banyak waktu bebas → sistem kehidupan (NpcLife) membuat desa ramai.
	"PakKarta": [
		{
			"start": 6.0, "end": 9.0, "pos": Vector2(524, 526), "facing": "left", "pose": "carry_sack",
			"waypoints": [Vector2(524, 526), Vector2(524, 560), Vector2(630, 540), Vector2(524, 526)],
			"activity": "Mengangkut karung hasil panen",
		},
		{"start": 9.0, "end": 13.0, "pos": Vector2(520, 608), "facing": "down", "pose": "idle", "activity": "Bersantai di alun-alun"},
		{"start": 13.0, "end": 15.0, "pos": Vector2(524, 526), "facing": "left", "pose": "lift_crate", "activity": "Menata peti di gerobak"},
		{"start": 15.0, "end": 21.0, "pos": Vector2(520, 608), "facing": "down", "pose": "idle", "activity": "Bersantai sore"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(343, 304), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah"},
	],
	"KakekWiryo": [
		{"start": 6.0, "end": 8.0, "pos": Vector2(528, 718), "facing": "down", "pose": "stretch", "activity": "Senam pagi"},
		{"start": 8.0, "end": 21.0, "pos": Vector2(492, 602), "facing": "down", "pose": "idle", "activity": "Menikmati hari di desa"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(323, 892), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah"},
	],
	"Sekar": [
		{
			"start": 6.0, "end": 9.0, "pos": Vector2(198, 598), "facing": "down", "pose": "sweep",
			"waypoints": [Vector2(198, 598), Vector2(236, 608), Vector2(176, 592)],
			"activity": "Menyapu halaman rumah",
		},
		{"start": 9.0, "end": 21.0, "pos": Vector2(260, 608), "facing": "down", "pose": "idle", "activity": "Bermain di desa"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(176, 588), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah"},
	],
	"MbakAyu": [
		{
			"start": 6.0, "end": 8.0, "pos": Vector2(492, 688), "facing": "right", "pose": "water",
			"waypoints": [Vector2(492, 688), Vector2(512, 690)],
			"activity": "Menimba air pagi",
		},
		{"start": 8.0, "end": 11.0, "pos": Vector2(520, 810), "facing": "down", "pose": "idle", "activity": "Berkeliling desa"},
		{
			"start": 11.0, "end": 12.5, "pos": Vector2(230, 616), "facing": "left", "pose": "water",
			"waypoints": [Vector2(230, 616), Vector2(206, 634)],
			"activity": "Menyiram tanaman",
		},
		{"start": 12.5, "end": 21.0, "pos": Vector2(520, 810), "facing": "down", "pose": "idle", "activity": "Bersantai sore"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(621, 864), "facing": "up", "pose": "idle", "activity": "Pulang ke rumah"},
	],
	# === 15 Tokoh Pilar: Lapisan Desa (5) ===
	"Galih": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(684, 512), "facing": "left", "pose": "write", "activity": "Mencatat stok angkutan di dekat kios Bu Sari"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(560, 512), "facing": "down", "pose": "idle", "activity": "Menunggu kabar kurir Serikat di persimpangan desa"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(420, 612), "facing": "up", "pose": "lean", "activity": "Mampir sore di depan Kedai Daun Emas"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(420, 612), "facing": "up", "pose": "idle", "activity": "Beristirahat malam di beranda Kedai Daun Emas"},
	],
	"BuPrapti": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1624, 1196), "facing": "down", "pose": "write", "activity": "Memeriksa timbangan karung di depan Lumbung Barat"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(848, 688), "facing": "down", "pose": "talk_gesture", "activity": "Berbincang dengan petani di sumur tengah desa"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(316, 1216), "facing": "up", "pose": "idle", "activity": "Mengawasi penggilingan gandum sore"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(1624, 1196), "facing": "down", "pose": "idle", "activity": "Berjaga malam di pelataran Lumbung Barat"},
	],
	"Nimas": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(320, 816), "facing": "up", "pose": "pound_herbs", "activity": "Merawat dan memetik daun di kebun rempah barat"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1420, 856), "facing": "down", "pose": "sell", "activity": "Menata ramuan di depan Lapak Rempah timur"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(940, 860), "facing": "left", "pose": "water", "activity": "Mengambil air sumur untuk rendaman herba"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(320, 816), "facing": "up", "pose": "idle", "activity": "Memeriksa pendar lumut lumen malam"},
	],
	"JuraganMahesa": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1624, 1544), "facing": "down", "pose": "brush_horse", "activity": "Memeriksa kuda beban di depan gerbang Kandang"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1620, 1140), "facing": "up", "pose": "lift_crate", "activity": "Mengatur pakan di pelataran Lumbung Pakan"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(1040, 1060), "facing": "down", "pose": "talk_gesture", "activity": "Bertukar kabar kafilah di selatan sumur desa"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(1624, 1544), "facing": "down", "pose": "idle", "activity": "Mengawasi kandang kafilah malam"},
	],
	"NahkodaPandu": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1688, 1416), "facing": "left", "pose": "write", "activity": "Memantau perahu dan catatan dermaga di depan Gudang Jala"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1704, 1312), "facing": "down", "pose": "lift_crate", "activity": "Memeriksa kiriman garam di samping kios dermaga"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(960, 860), "facing": "down", "pose": "talk_gesture", "activity": "Berbincang dengan warga di dekat sumur pesisir"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(1688, 1416), "facing": "left", "pose": "idle", "activity": "Mengawasi lampu tambat dermaga selatan"},
	],
	# === 15 Tokoh Pilar: Lapisan Kota Lumina (5) ===
	"WakilDewanWidya": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(384, 434), "facing": "down", "pose": "write", "activity": "Meninjau berkas anggaran di pelataran Balai Dewan"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(320, 434), "facing": "down", "pose": "read", "activity": "Memeriksa maklumat di papan Balai Dewan"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(644, 436), "facing": "left", "pose": "talk_gesture", "activity": "Berkoordinasi dengan petugas dewan di bundaran"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(500, 520), "facing": "up", "pose": "idle", "activity": "Berjalan tenang memantau lentera jalan"},
	],
	"SaudagarPrawira": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(848, 392), "facing": "down", "pose": "write", "activity": "Mengawasi serambi gudang di seberang Balai Lelang"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(848, 496), "facing": "left", "pose": "talk_gesture", "activity": "Menyapa pedagang di poros tengah Pasar Raya"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(800, 320), "facing": "down", "pose": "idle", "activity": "Memantau arus gerobak di gerbang utara pasar"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(640, 316), "facing": "right", "pose": "idle", "activity": "Mengecek jalur barat menuju penginapan"},
	],
	"RektorSeno": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(748, 456), "facing": "down", "pose": "read", "activity": "Menelaah catatan cahaya di teras utama Akademi"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(656, 504), "facing": "down", "pose": "idle", "activity": "Memeriksa lentera sisi barat teras Akademi"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(756, 504), "facing": "left", "pose": "talk_gesture", "activity": "Berbincang tenang di teras timur Akademi"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(704, 444), "facing": "down", "pose": "read", "activity": "Menjaga ambang pintu Arsip Akademi saat malam"},
	],
	"Kinanti": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(748, 860), "facing": "left", "pose": "write", "activity": "Mengukur pendar lentera gerbang selatan Akademi"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(652, 744), "facing": "right", "pose": "write", "activity": "Mencatat kurva cahaya dekat tangga tengah barat"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(796, 756), "facing": "left", "pose": "read", "activity": "Mencocokkan tabel arsip di koridor timur"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(752, 824), "facing": "down", "pose": "idle", "activity": "Memantau pendar malam plaza selatan Akademi"},
	],
	"KangJati": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(620, 612), "facing": "down", "pose": "pound_herbs", "activity": "Meracik salep luka di dekat Dapur Umum Kota Bawah"},
		{"start": 12.0, "end": 16.0, "pos": Vector2(620, 516), "facing": "down", "pose": "talk_gesture", "activity": "Memantau kabar warga di persimpangan tengah"},
		{"start": 16.0, "end": 20.0, "pos": Vector2(468, 556), "facing": "right", "pose": "idle", "activity": "Menjenguk pekerja dan keluarga lorong barat"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(604, 696), "facing": "up", "pose": "patrol", "activity": "Berjaga malam di lorong selatan Kota Bawah"},
	],
	# === 15 Tokoh Pilar: Lapisan Ibu Kota Kerajaan (5) ===
	"RatuWaliNirmala": [
		{"start": 6.0, "end": 13.0, "pos": Vector2(2048, 1068), "facing": "down", "pose": "idle", "activity": "Menerima audiensi di pelataran kehormatan Istana"},
		{"start": 13.0, "end": 17.0, "pos": Vector2(1960, 1150), "facing": "down", "pose": "read", "activity": "Membaca laporan wilayah di sisi barat serambi"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(2136, 1150), "facing": "down", "pose": "idle", "activity": "Memandang langit senja dari sisi timur serambi"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(2048, 1068), "facing": "down", "pose": "idle", "activity": "Merenungi Sumpah Sunyi di tangga utama Istana"},
	],
	"PanglimaGandewa": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1610, 1340), "facing": "right", "pose": "salute", "activity": "Memeriksa kesiapan garnisun di Sayap Barat Istana"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1780, 1360), "facing": "left", "pose": "patrol", "activity": "Mengawasi latihan di tengah lapangan baris"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(1540, 1410), "facing": "left", "pose": "idle", "activity": "Memantau jalur perbatasan barat dari lapangan garnisun"},
	],
	"BendaharaDananjaya": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1910, 1620), "facing": "down", "pose": "write", "activity": "Menghitung neraca kas di utara alun-alun Istana"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(2180, 1620), "facing": "left", "pose": "read", "activity": "Memeriksa kuitansi logistik di sisi timur laut"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(1840, 1780), "facing": "right", "pose": "write", "activity": "Mencocokkan pembukuan senja di tepi alun-alun"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(1840, 1780), "facing": "right", "pose": "read", "activity": "Memeriksa arsip perbendaharaan malam di tepi alun-alun"},
	],
	"PangeranCakra": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(2110, 2940), "facing": "left", "pose": "read", "activity": "Mencocokkan peta jalan di gerbang dalam selatan"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(2048, 3120), "facing": "down", "pose": "talk_gesture", "activity": "Bertanya kabar pelintas di pelataran Gerbang Selatan"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(2048, 2660), "facing": "up", "pose": "write", "activity": "Menulis catatan lapangan di pertigaan utama selatan"},
	],
	"DutaSoraya": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(2540, 1340), "facing": "down", "pose": "idle", "activity": "Menyambut kurir di depan Paviliun Utusan Timur"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(2640, 1460), "facing": "left", "pose": "read", "activity": "Membaca surat kapal di taman timur paviliun"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(2460, 1560), "facing": "left", "pose": "idle", "activity": "Memeriksa lentera kristalnya di tepi timur alun-alun"},
	],
	# === Balai Pemburu Tapak Senja (7) & Garda Surya Istana (1) ===
	"KetuaBaskara": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(972, 576), "facing": "down", "pose": "idle", "activity": "Menyambut pemburu di depan Balai Pemburu"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1078, 492), "facing": "left", "pose": "talk_gesture", "activity": "Meninjau halaman timur Balai & air mancur"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(1056, 392), "facing": "down", "pose": "idle", "activity": "Mengawasi koridor Kedai Selatan & Barak"},
	],
	"JuruKontrakTantri": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1220, 616), "facing": "left", "pose": "write", "activity": "Menyaring & menempel kontrak di papan GateBoard"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1148, 476), "facing": "up", "pose": "read", "activity": "Mencocokkan daftar buruan dekat air mancur & sumur Balai"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(1036, 568), "facing": "up", "pose": "write", "activity": "Merapikan arsip & laci kontrak di serambi timur Balai"},
	],
	"PerakitLingga": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(892, 552), "facing": "down", "pose": "forge", "activity": "Merakit pasak senjata 5 gaya di antara bengkel & Balai"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(792, 608), "facing": "right", "pose": "repair", "activity": "Memeriksa kayu gagang & peti bijih selatan bengkel"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(1072, 384), "facing": "left", "pose": "idle", "activity": "Istirahat sore di koridor selatan Kedai"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(1072, 384), "facing": "left", "pose": "lean", "activity": "Beristirahat malam di koridor selatan Kedai"},
	],
	"PemburuDirga": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1080, 544), "facing": "left", "pose": "idle", "activity": "Melatih kuda-kuda Greatsword & mengawasi halaman Balai"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1056, 444), "facing": "right", "pose": "patrol", "activity": "Memantau pelataran air mancur & pintu timur Balai"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(1100, 636), "facing": "right", "pose": "lean", "activity": "Bersiap menuju gerbang menjelang patroli senja"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(1100, 636), "facing": "right", "pose": "idle", "activity": "Berjaga malam memantau koridor gerbang Balai"},
	],
	"PemburuYuda": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1168, 648), "facing": "up", "pose": "read", "activity": "Membaca selebaran Peringkat Besi di depan papan kontrak"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1108, 392), "facing": "down", "pose": "stretch", "activity": "Pemanasan & mencari kabar misi dekat Kedai Selatan"},
		{"start": 17.0, "end": 21.0, "pos": Vector2(968, 648), "facing": "up", "pose": "idle", "activity": "Beristirahat sore di halaman selatan Balai"},
		{"start": 21.0, "end": 6.0, "pos": Vector2(968, 648), "facing": "up", "pose": "lean", "activity": "Siaga jaga malam di halaman selatan Balai"},
	],
	"KsatriaDamar": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(1204, 496), "facing": "right", "pose": "salute", "activity": "Menjaga garda depan gerbang halaman Balai Pemburu"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(1204, 392), "facing": "right", "pose": "patrol", "activity": "Mengawasi ujung utara pelataran Balai & simpang Kedai"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(1188, 560), "facing": "right", "pose": "idle", "activity": "Berjaga malam antara halaman Balai & papan kontrak"},
	],
	"PengintaiLintang": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(408, 392), "facing": "right", "pose": "patrol", "activity": "Mengamati jejak migrasi monster di persimpangan timur Padang Angin"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(316, 432), "facing": "down", "pose": "patrol", "activity": "Melacak bekas cakar di padang barat Padang Angin"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(336, 360), "facing": "up", "pose": "read", "activity": "Mencatat peta Bestiarium di tepi aman kincir Padang Angin"},
	],
	"KsatriaWira": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(2136, 1056), "facing": "down", "pose": "salute", "activity": "Berjaga di sisi kanan tangga kehormatan Istana mengawal Ratu Wali Nirmala"},
		{
			"start": 12.0, "end": 17.0, "pos": Vector2(2260, 1180), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(2260, 1180), Vector2(2048, 1320), Vector2(1860, 1180)],
			"wp_facing": ["down", "down", "left"],
			"activity": "Ronda kehormatan pelataran Istana sambil memantau pergerakan garnisun barat",
		},
		{"start": 17.0, "end": 6.0, "pos": Vector2(2136, 1056), "facing": "down", "pose": "idle", "activity": "Berjaga senja hingga malam di tangga kanan Istana"},
	],
}


## Jadwal khusus Hari Pasar (day_of_week == 6): warga meramaikan lapak, lelang, dan forum alun-alun.
const MARKET_DAY_OVERRIDES: Dictionary = {
	"Lina": [
		{
			"start": 7.0, "end": 14.0, "pos": Vector2(656, 578), "facing": "up", "pose": "talk_gesture",
			"waypoints": [Vector2(656, 578), Vector2(512, 600), Vector2(636, 550), Vector2(534, 680)],
			"activity": "Berbelanja & meramaikan Hari Pasar desa",
		},
	],
	"PakDarto": [
		{
			"start": 9.0, "end": 15.0, "pos": Vector2(604, 550), "facing": "up", "pose": "carry_sack",
			"waypoints": [Vector2(604, 550), Vector2(488, 674), Vector2(512, 632)],
			"activity": "Mengantar hasil panen untuk Hari Pasar",
		},
	],
	"JuruLelangBastian": [
		{
			"start": 7.0, "end": 20.0, "pos": Vector2(740, 390), "facing": "down", "pose": "sell",
			"activity": "Memimpin lelang akbar Hari Pasar",
		},
	],
	"WargaPasar": [
		{
			"start": 6.0, "end": 19.0, "pos": Vector2(680, 520), "facing": "up", "pose": "patrol",
			"waypoints": [Vector2(680, 520), Vector2(540, 620), Vector2(800, 720), Vector2(920, 650), Vector2(740, 412)],
			"activity": "Berbelanja meriah di Hari Pasar Lumina",
		},
	],
	"GuruTuaAkademi": [
		{
			"start": 8.0, "end": 15.0, "pos": Vector2(704, 760), "facing": "down", "pose": "talk_gesture",
			"waypoints": [Vector2(704, 760), Vector2(664, 780), Vector2(744, 780)],
			"activity": "Membuka forum diskusi terbuka Hari Pasar",
		},
	],
	"Galih": [
		{
			"start": 7.0, "end": 13.0, "pos": Vector2(684, 512), "facing": "down", "pose": "sell",
			"activity": "Mendata kiriman komoditas Hari Pasar di samping kios Bu Sari",
		},
		{
			"start": 13.0, "end": 18.0, "pos": Vector2(560, 512), "facing": "down", "pose": "write",
			"activity": "Mencocokkan nota kafilah Hari Pasar di persimpangan desa",
		},
	],
	"BuPrapti": [
		{
			"start": 6.5, "end": 13.0, "pos": Vector2(1624, 1196), "facing": "down", "pose": "write",
			"activity": "Mengawasi muatan karung gandum dan sayur untuk Hari Pasar",
		},
		{
			"start": 13.0, "end": 18.5, "pos": Vector2(848, 688), "facing": "down", "pose": "talk_gesture",
			"activity": "Mengatur bagi hasil panen Hari Pasar bersama petani di sumur tengah",
		},
	],
	"Nimas": [
		{
			"start": 7.0, "end": 15.0, "pos": Vector2(1420, 856), "facing": "down", "pose": "sell",
			"activity": "Membuka penawaran herba segar dan madu lereng di Hari Pasar",
		},
		{
			"start": 15.0, "end": 18.5, "pos": Vector2(940, 860), "facing": "left", "pose": "talk_gesture",
			"activity": "Menyisihkan kuota sari rempah warga seusai kiriman Hari Pasar",
		},
	],
	"JuraganMahesa": [
		{
			"start": 7.0, "end": 13.5, "pos": Vector2(1620, 1140), "facing": "down", "pose": "lift_crate",
			"activity": "Menimbang gulungan wol domba dan kulit ternak untuk Hari Pasar",
		},
		{
			"start": 13.5, "end": 18.5, "pos": Vector2(1040, 1060), "facing": "down", "pose": "talk_gesture",
			"activity": "Menyepakati ongkos kafilah Hari Pasar di alun-alun sumur",
		},
	],
	"NahkodaPandu": [
		{
			"start": 6.5, "end": 13.5, "pos": Vector2(1704, 1312), "facing": "down", "pose": "sell",
			"activity": "Melepas muatan garam laut, ikan asap, dan pasir halus Hari Pasar",
		},
		{
			"start": 13.5, "end": 18.5, "pos": Vector2(960, 860), "facing": "down", "pose": "talk_gesture",
			"activity": "Membagikan kabar niaga teluk Hari Pasar di alun-alun pesisir",
		},
	],
	"SaudagarPrawira": [
		{
			"start": 7.0, "end": 14.0, "pos": Vector2(848, 496), "facing": "down", "pose": "talk_gesture",
			"activity": "Meninjau keramaian lapak dan arus komoditas Hari Pasar Raya",
		},
		{
			"start": 14.0, "end": 19.5, "pos": Vector2(848, 392), "facing": "down", "pose": "write",
			"activity": "Memantau penawaran Balai Lelang dan buku Serikat di Hari Pasar",
		},
	],
}

## Jadwal akhir pekan Akademi (Hari Bintang = 5 & Hari Pasar = 6): murid santai di kafe, taman, & plaza medali.
const WEEKEND_CAMPUS_OVERRIDES: Dictionary = {
	"MuridAkademi": [
		{
			"start": 8.0, "end": 16.0, "pos": Vector2(704, 760), "facing": "down", "pose": "idle",
			"activity": "Bersantai akhir pekan di plaza medali akademi",
		},
	],
	"MuridAkademi2": [
		{
			"start": 8.0, "end": 16.0, "pos": Vector2(930, 638), "facing": "up", "pose": "drink",
			"activity": "Minum teh akhir pekan di kafe akademi",
		},
	],
	"MuridAkademi3": [
		{
			"start": 8.0, "end": 16.0, "pos": Vector2(1078, 846), "facing": "right", "pose": "read",
			"activity": "Membaca santai akhir pekan di tepi Kolam Bintang",
		},
	],
	"MuridAkademi6": [
		{
			"start": 8.0, "end": 16.0, "pos": Vector2(744, 780), "facing": "left", "pose": "cheer",
			"activity": "Latihan persahabatan akhir pekan di plaza akademi",
		},
	],
	"MuridAkademi9": [
		{
			"start": 8.0, "end": 16.0, "pos": Vector2(928, 634), "facing": "up", "pose": "idle",
			"activity": "Berbincang santai akhir pekan di kafe kampus",
		},
	],
}


static func _match_slot_in(slots: Array, h: float) -> Dictionary:
	for raw_slot: Variant in slots:
		var slot: Dictionary = raw_slot as Dictionary
		var s: float = float(slot.get("start", 0.0))
		var e: float = float(slot.get("end", 24.0))
		if s < e:
			if h >= s and h < e:
				return slot
		else:
			if h >= s or h < e:
				return slot
	return {}


static func get_slot_for_hour(npc_id: String, hour: float, day_of_week: int = -1) -> Dictionary:
	var h: float = fposmod(hour, 24.0) if is_finite(hour) else 9.0
	if day_of_week == 6 and MARKET_DAY_OVERRIDES.has(npc_id):
		var m_slot: Dictionary = _match_slot_in(MARKET_DAY_OVERRIDES[npc_id] as Array, h)
		if not m_slot.is_empty():
			return m_slot
	if (day_of_week == 5 or day_of_week == 6) and WEEKEND_CAMPUS_OVERRIDES.has(npc_id):
		var w_slot: Dictionary = _match_slot_in(WEEKEND_CAMPUS_OVERRIDES[npc_id] as Array, h)
		if not w_slot.is_empty():
			return w_slot
	if not SCHEDULES.has(npc_id):
		return {}
	return _match_slot_in(SCHEDULES[npc_id] as Array, h)

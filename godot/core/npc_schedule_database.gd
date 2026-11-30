class_name NpcScheduleDatabase
extends RefCounted
## Jadwal aktivitas harian NPC ala RDR2 berdasarkan jam dunia (GameStateStore.world_hour 0..24).
## Pose aktivitas: "idle" | "farm" | "forge" | "sell" | "water" | "sit" | "patrol".

const SCHEDULES: Dictionary = {
	"PakDarto": [
		{
			"start": 6.0, "end": 11.0, "pos": Vector2(186, 416), "facing": "left", "pose": "farm",
			"waypoints": [Vector2(186, 416), Vector2(186, 438), Vector2(198, 456)],
			"activity": "Bertani merawat petak kebun",
		},
		{"start": 11.0, "end": 14.0, "pos": Vector2(476, 392), "facing": "right", "pose": "idle", "activity": "Istirahat dekat sumur"},
		{
			"start": 14.0, "end": 18.0, "pos": Vector2(198, 456), "facing": "left", "pose": "farm",
			"waypoints": [Vector2(198, 456), Vector2(186, 434), Vector2(186, 416)],
			"activity": "Menyiram kebun sore",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(315, 250), "facing": "right", "pose": "idle", "activity": "Pulang di depan rumah"},
	],
	"Lina": [
		{"start": 6.0, "end": 10.0, "pos": Vector2(534, 392), "facing": "left", "pose": "water", "activity": "Menimba air di sumur"},
		{"start": 10.0, "end": 15.0, "pos": Vector2(702, 266), "facing": "up", "pose": "idle", "activity": "Belanja di warung Bu Sari"},
		{"start": 15.0, "end": 19.0, "pos": Vector2(688, 294), "facing": "down", "pose": "sit", "activity": "Duduk santai di bangku desa"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(398, 250), "facing": "left", "pose": "idle", "activity": "Beristirahat di rumah"},
	],
	"TetuaBram": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(486, 145), "facing": "down", "pose": "idle", "activity": "Menyambut warga pagi"},
		{"start": 12.0, "end": 17.0, "pos": Vector2(506, 412), "facing": "down", "pose": "idle", "activity": "Memantau alun-alun sumur"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(486, 145), "facing": "down", "pose": "idle", "activity": "Kembali ke rumah tetua"},
	],
	"Penjaga": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(468, 650), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(468, 650), Vector2(552, 650), Vector2(512, 595)],
			"activity": "Patroli gerbang selatan desa",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(468, 650), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang selatan"},
	],
	"PakBesi": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(856, 568), "facing": "left", "pose": "forge", "activity": "Menempa pedang di landasan"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(856, 568), "facing": "down", "pose": "idle", "activity": "Menutup bengkel"},
	],
	"BuSari": [
		{"start": 6.0, "end": 20.0, "pos": Vector2(730, 245), "facing": "down", "pose": "sell", "activity": "Menawarkan dagangan warung"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(730, 245), "facing": "down", "pose": "idle", "activity": "Membereskan warung"},
	],
	"BudiKurir": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1100, 705), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(1100, 705), Vector2(1290, 620), Vector2(1435, 595)],
			"activity": "Mengantar surat & memeriksa kereta kota",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1100, 705), "facing": "down", "pose": "idle", "activity": "Istirahat dekat barak kurir"},
	],
	"PrajuritAnggara": [
		{
			"start": 6.0, "end": 20.0, "pos": Vector2(330, 500), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(330, 500), Vector2(430, 500), Vector2(380, 440)],
			"activity": "Patroli halaman garnisun kota",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(330, 500), "facing": "down", "pose": "idle", "activity": "Jaga malam garnisun"},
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
			"start": 6.0, "end": 12.0, "pos": Vector2(660, 760), "facing": "up", "pose": "patrol",
			"waypoints": [Vector2(660, 760), Vector2(690, 680), Vector2(740, 760)],
			"activity": "Berbelanja di Pasar Lumina",
		},
		{"start": 12.0, "end": 17.0, "pos": Vector2(740, 720), "facing": "up", "pose": "idle", "activity": "Bersantai dekat air mancur pasar"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(660, 760), "facing": "down", "pose": "idle", "activity": "Pulang dari pasar"},
	],
	"PenjagaPasar": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1470, 645), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(1470, 645), Vector2(1410, 645), Vector2(1470, 610)],
			"activity": "Patroli gerbang timur pasar",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1470, 645), "facing": "left", "pose": "idle", "activity": "Jaga malam gerbang pasar"},
	],
	"GuruTuaAkademi": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(635, 580), "facing": "down", "pose": "idle", "activity": "Mengajar ilmu sihir pagi"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(635, 610), "facing": "down", "pose": "idle", "activity": "Membimbing murid di halaman akademi"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(635, 580), "facing": "down", "pose": "idle", "activity": "Bermeditasi di serambi akademi"},
	],
	"MuridAkademi": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(980, 680), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(980, 680), Vector2(940, 650), Vector2(980, 640)],
			"activity": "Berlatih mantra di halaman akademi",
		},
		{"start": 12.0, "end": 17.0, "pos": Vector2(960, 660), "facing": "up", "pose": "sit", "activity": "Membaca gulungan sihir"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(980, 680), "facing": "down", "pose": "idle", "activity": "Istirahat di pelataran asrama"},
	],
	"PenjagaAkademi": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(640, 700), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(640, 700), Vector2(768, 700), Vector2(704, 680)],
			"activity": "Patroli gerbang Akademi Lumina",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(640, 700), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang akademi"},
	],
	"PetugasDewan": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(688, 412), "facing": "down", "pose": "idle", "activity": "Mencatat urusan warga pagi"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(688, 444), "facing": "down", "pose": "idle", "activity": "Meninjau balai permukiman"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(688, 412), "facing": "down", "pose": "idle", "activity": "Beristirahat di balai dewan"},
	],
	"WargaPermukiman": [
		{
			"start": 6.0, "end": 12.0, "pos": Vector2(420, 540), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(420, 540), Vector2(480, 540), Vector2(450, 500)],
			"activity": "Berjalan santai di permukiman",
		},
		{"start": 12.0, "end": 17.0, "pos": Vector2(450, 520), "facing": "down", "pose": "sit", "activity": "Beristirahat di teras permukiman"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(420, 540), "facing": "down", "pose": "idle", "activity": "Pulang ke rumah permukiman"},
	],
	"PenjagaPerm": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(160, 540), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(160, 540), Vector2(220, 540), Vector2(160, 580)],
			"activity": "Patroli gerbang permukiman",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(160, 540), "facing": "down", "pose": "idle", "activity": "Jaga malam permukiman"},
	],
	"GuruLestari": [
		{"start": 6.0, "end": 12.0, "pos": Vector2(560, 600), "facing": "down", "pose": "idle", "activity": "Mengajar seni pemulihan"},
		{"start": 12.0, "end": 18.0, "pos": Vector2(560, 630), "facing": "down", "pose": "idle", "activity": "Meracik ramuan penyembuh"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(560, 600), "facing": "down", "pose": "idle", "activity": "Istirahat di pelataran bawah"},
	],
	"PengawasGelanggang": [
		{
			"start": 8.0, "end": 20.0, "pos": Vector2(655, 700), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(655, 700), Vector2(620, 700), Vector2(655, 670)],
			"activity": "Mengawasi arena gelanggang",
		},
		{"start": 20.0, "end": 8.0, "pos": Vector2(655, 700), "facing": "down", "pose": "idle", "activity": "Menjaga gerbang gelanggang malam"},
	],
	"PedagangMalam": [
		{"start": 6.0, "end": 17.0, "pos": Vector2(500, 640), "facing": "down", "pose": "idle", "activity": "Menyiapkan stok pasar malam"},
		{"start": 17.0, "end": 6.0, "pos": Vector2(500, 640), "facing": "down", "pose": "sell", "activity": "Membuka lapak pasar malam"},
	],
	"WargaBawah": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(320, 560), "facing": "right", "pose": "idle", "activity": "Beraktivitas di distrik bawah"},
		{
			"start": 14.0, "end": 20.0, "pos": Vector2(360, 580), "facing": "up", "pose": "patrol",
			"waypoints": [Vector2(360, 580), Vector2(320, 560), Vector2(360, 540)],
			"activity": "Berjalan-jalan sore di distrik bawah",
		},
		{"start": 20.0, "end": 6.0, "pos": Vector2(320, 560), "facing": "down", "pose": "idle", "activity": "Istirahat malam di rumah"},
	],
	"KaptenBratasena": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(410, 265), "facing": "down", "pose": "idle", "activity": "Memimpin komando barak gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(410, 265), "facing": "down", "pose": "idle", "activity": "Menyusun laporan patroli malam"},
	],
	"PemanahRaka": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(380, 590), "facing": "right", "pose": "patrol",
			"waypoints": [Vector2(380, 590), Vector2(430, 590), Vector2(380, 550)],
			"activity": "Mengawasi sisi selatan gerbang",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(380, 590), "facing": "down", "pose": "idle", "activity": "Berjaga malam di pos panah"},
	],
	"PakSardi": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(536, 232), "facing": "down", "pose": "idle", "activity": "Menyambut pendatang di pos gerbang"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(536, 232), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos jaga"},
	],
	"PerekrutBayaran": [
		{"start": 8.0, "end": 20.0, "pos": Vector2(1030, 668), "facing": "down", "pose": "sell", "activity": "Menawarkan jasa tentara bayaran"},
		{"start": 20.0, "end": 8.0, "pos": Vector2(1030, 668), "facing": "down", "pose": "idle", "activity": "Menghitung kontrak bayaran malam"},
	],
	"PenjagaGerbangL": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1256, 492), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(1256, 492), Vector2(1256, 524), Vector2(1232, 492)],
			"activity": "Memeriksa pelintas gerbang kiri",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1256, 492), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang kiri"},
	],
	"PenjagaGerbangR": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(1344, 492), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(1344, 492), Vector2(1344, 524), Vector2(1368, 492)],
			"activity": "Memeriksa pelintas gerbang kanan",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1344, 492), "facing": "down", "pose": "idle", "activity": "Jaga malam gerbang kanan"},
	],
	"BuRina": [
		{"start": 6.0, "end": 20.0, "pos": Vector2(66, 54), "facing": "down", "pose": "sell", "activity": "Melayani tamu penginapan desa"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(66, 54), "facing": "down", "pose": "idle", "activity": "Menjaga meja penginapan malam"},
	],
	"BuLaras": [
		{"start": 6.0, "end": 20.0, "pos": Vector2(150, 96), "facing": "down", "pose": "sell", "activity": "Melayani tamu penginapan kota"},
		{"start": 20.0, "end": 6.0, "pos": Vector2(150, 96), "facing": "down", "pose": "idle", "activity": "Merapikan penginapan malam"},
	],
	"Arsiparis": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(160, 98), "facing": "down", "pose": "idle", "activity": "Merawat arsip sejarah Lumina"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(160, 98), "facing": "down", "pose": "idle", "activity": "Menyusun catatan kuno malam"},
	],
	"BuWulan": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(88, 54), "facing": "down", "pose": "idle", "activity": "Merapikan rumah keluarga Lina"},
		{"start": 14.0, "end": 6.0, "pos": Vector2(88, 54), "facing": "down", "pose": "idle", "activity": "Menyiapkan makan malam di rumah"},
	],
	"PendetaElian": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(215, 130), "facing": "down", "pose": "idle", "activity": "Menjaga altar Kuil Cahaya"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(215, 130), "facing": "down", "pose": "idle", "activity": "Berdoa malam di kuil"},
	],
	"PertapaSura": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(490, 290), "facing": "down", "pose": "idle", "activity": "Meracik penawar racun di rawa"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(490, 290), "facing": "down", "pose": "sit", "activity": "Bersemedi di pondok rawa"},
	],
	"PemburuRaka": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(540, 115), "facing": "down", "pose": "patrol",
			"waypoints": [Vector2(540, 115), Vector2(580, 130), Vector2(510, 135)],
			"activity": "Mengamati jejak monster hutan",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(540, 115), "facing": "down", "pose": "idle", "activity": "Berjaga di perkemahan hutan"},
	],
	"PakTeguh": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(1240, 770), "facing": "down", "pose": "water", "activity": "Memeriksa tepi Sungai Senja"},
		{"start": 14.0, "end": 6.0, "pos": Vector2(1240, 770), "facing": "down", "pose": "idle", "activity": "Beristirahat dekat pos sungai"},
	],
	"PakGun": [
		{"start": 6.0, "end": 16.0, "pos": Vector2(930, 175), "facing": "down", "pose": "water", "activity": "Memancing di tepi Danau Cermin"},
		{"start": 16.0, "end": 6.0, "pos": Vector2(930, 175), "facing": "down", "pose": "sit", "activity": "Menikmati angin danau"},
	],
	"NenekRatih": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(1045, 560), "facing": "down", "pose": "idle", "activity": "Menjemur herbal di tepi danau"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1045, 560), "facing": "down", "pose": "sit", "activity": "Beristirahat di beranda danau"},
	],
	"Wati": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(185, 290), "facing": "down", "pose": "farm", "activity": "Merawat tanaman padang angin"},
		{"start": 14.0, "end": 6.0, "pos": Vector2(185, 290), "facing": "down", "pose": "idle", "activity": "Menikmati angin padang"},
	],
	"PakJoko": [
		{"start": 6.0, "end": 14.0, "pos": Vector2(340, 290), "facing": "down", "pose": "farm", "activity": "Mengolah ladang Padang Angin"},
		{"start": 14.0, "end": 6.0, "pos": Vector2(340, 290), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos padang angin"},
	],
	"Darma": [
		{
			"start": 6.0, "end": 18.0, "pos": Vector2(520, 290), "facing": "left", "pose": "patrol",
			"waypoints": [Vector2(520, 290), Vector2(490, 310), Vector2(540, 310)],
			"activity": "Menggembala di Padang Angin",
		},
		{"start": 18.0, "end": 6.0, "pos": Vector2(520, 290), "facing": "down", "pose": "idle", "activity": "Beristirahat di pos padang"},
	],
	"PedagangBayu": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(248, 372), "facing": "down", "pose": "sell", "activity": "Menawarkan barang di Padang Angin"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(248, 372), "facing": "down", "pose": "idle", "activity": "Mengemasi gerobak dagang"},
	],
	"PenjagaNila": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(565, 1080), "facing": "down", "pose": "patrol", "waypoints": [Vector2(565, 1080), Vector2(595, 1080)], "activity": "Patroli jalur Puncak Beku"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(565, 1080), "facing": "down", "pose": "idle", "activity": "Jaga malam pos salju"},
	],
	"Sambo": [
		{"start": 6.0, "end": 18.0, "pos": Vector2(1310, 810), "facing": "down", "pose": "idle", "activity": "Mengawasi jalur Hutan Dalam"},
		{"start": 18.0, "end": 6.0, "pos": Vector2(1310, 810), "facing": "down", "pose": "idle", "activity": "Berjaga di api unggun hutan"},
	],
	"KusirKafilah": [
		{"start": 6.0, "end": 19.0, "pos": Vector2(395, 1185), "facing": "down", "pose": "idle", "activity": "Menyiapkan kafilah Jalan Raya Lama"},
		{"start": 19.0, "end": 6.0, "pos": Vector2(395, 1185), "facing": "down", "pose": "sit", "activity": "Beristirahat di samping kereta"},
	],
}


static func get_slot_for_hour(npc_id: String, hour: float) -> Dictionary:
	if not SCHEDULES.has(npc_id):
		return {}
	var slots: Array = SCHEDULES[npc_id] as Array
	var h: float = fposmod(hour, 24.0)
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

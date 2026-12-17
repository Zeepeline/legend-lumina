class_name WildBirdDatabase
extends RefCounted
## Jenis burung liar tiap wilayah dan titik hinggapnya (koordinat lokal wilayah).
## Titik: [x, y tanah, tinggi hinggap]. Tinggi 0 = di tanah, lebih dari 0 = di atas pagar, semak, atau jerami.

## Nilai enum langsung memetakan baris spritesheet wild_birds.png (Baris 4 = Merpati pasar, Baris 5 = Bayangan).
enum Species { PIPIT = 0, KEPODANG = 1, CEKAKAK = 2, KUNTUL = 3, CAMAR = 6, BURUNG_RIMBA = 7 }

const SPOTS: Dictionary = {
	&"village": {
		Species.PIPIT: [
			[90, 678, 0], [124, 670, 0], [80, 728, 0], [128, 724, 0], [168, 696, 0], [170, 742, 0],
			[250, 262, 0], [274, 250, 0],
			[612, 718, 0], [650, 722, 0], [686, 716, 0], [626, 601, 16], [682, 601, 16], [640, 839, 16],
			[944, 251, 17],
		],
	},
	&"meadow": {
		Species.PIPIT: [
			[152, 444, 15], [238, 441, 30], [182, 452, 0], [198, 440, 0], [128, 458, 0],
			[257, 554, 15], [290, 560, 0], [306, 540, 0],
			[1167, 641, 15], [1132, 650, 0], [1150, 664, 0], [1192, 658, 0],
			[330, 640, 0], [352, 650, 0],
		],
	},
	&"forest": {
		Species.KEPODANG: [
			[700, 508, 1], [723, 506, 1], [672, 562, 0], [700, 568, 0],
			[737, 60, 1], [386, 95, 1], [409, 93, 1], [420, 150, 0], [455, 160, 0],
			[193, 187, 1], [236, 218, 0], [510, 856, 1], [533, 854, 1], [560, 878, 0],
			[884, 300, 0], [908, 312, 0],
		],
	},
	&"lake": {
		Species.KUNTUL: [
			[455, 450, 0], [481, 438, 0], [545, 446, 0], [700, 238, 0], [222, 592, 0], [470, 674, 0], [872, 544, 0],
		],
		Species.CEKAKAK: [[519, 422, 25], [677, 169, 25], [1059, 444, 1], [1122, 536, 1]],
	},
}

## Catatan pengamat alam per jenis burung. JANGAN tambah kunci baru ke SPOTS untuk teks;
## wild_birds.gd membaca setiap kunci SPOTS sebagai jenis burung.
const SPECIES_INFO: Dictionary = {
	Species.PIPIT: {
		"name": "Pipit Sawah",
		"note_key": "bird_note_pipit",
		"note": "Pipit Sawah mematuki bulir yang jatuh di ladang dan hinggap berderet di pagar jerami. Begitu ada langkah mendekat, mereka terbang serempak lalu hinggap lagi tak jauh. Pak Darto membiarkan mereka selama tidak terlalu banyak, karena pipit juga memakan ulat daun.",
	},
	Species.KEPODANG: {
		"name": "Kepodang Hutan",
		"note_key": "bird_note_kepodang",
		"note": "Burung kuning terang penghuni tajuk Hutan Lumina. Kicaunya bersahutan sepanjang pagi, dan para penebang menjadikannya tanda hutan sedang aman. Kalau kepodang mendadak senyap, Pemburu Raka menyuruh semua orang pulang lebih awal.",
	},
	Species.CEKAKAK: {
		"name": "Cekakak Danau",
		"note_key": "bird_note_cekakak",
		"note": "Raja udang biru menyala yang menunggu lama di dahan tepi Danau Cermin, lalu menukik menyambar ikan kecil. Ia hanya berburu di air jernih, jadi selama cekakak masih ada, danau ini masih sehat.",
	},
	Species.KUNTUL: {
		"name": "Kuntul Cermin",
		"note_key": "bird_note_kuntul",
		"note": "Bangau putih berkaki panjang yang melangkah pelan di air dangkal Danau Cermin. Ia peka sekali pada langkah kaki. Dari jauh pun ia sudah mengepakkan sayap lebarnya dan pindah ke seberang.",
	},
	Species.CAMAR: {
		"name": "Camar Pesisir",
		"note_key": "bird_note_camar",
		"note": "Burung pesisir berbulu putih bersih dengan sayap abu-biru yang kerap bertengger di pasir pantai. Begitu angin laut menguat atau langkah mendekat, ia meluncur pergi menunggangi hembusan ombak.",
	},
	Species.BURUNG_RIMBA: {
		"name": "Anis Rimba",
		"note_key": "bird_note_burung_rimba",
		"note": "Burung rimba berpunggung cokelat kastanye yang lincah mematuki serangga di antara daun gugur dan jarum pinus. Suaranya lembut dan menjadi penanda pagi yang tenang di lereng utara.",
	},
}

## Spesies burung liar khas untuk 8 bioma darat alami + pesisir di alam terbuka Benua Lumina.
const BIOME_SPECIES: Dictionary = {
	&"grassland": [Species.PIPIT],
	&"flower_meadow": [Species.PIPIT],
	&"golden_steppe": [Species.PIPIT],
	&"woodland": [Species.KEPODANG, Species.BURUNG_RIMBA],
	&"autumn_woods": [Species.BURUNG_RIMBA, Species.KEPODANG],
	&"pine_highlands": [Species.BURUNG_RIMBA],
	&"river_valley": [Species.CEKAKAK, Species.KUNTUL],
	&"wetland": [Species.KUNTUL],
	&"coastal": [Species.CAMAR],
}

## Catatan suasana burung per wilayah, termasuk wilayah yang belum punya titik hinggap.
const REGION_NOTES: Dictionary = {
	&"village": "Pipit ramai di ladang barat dan pagar jerami Desa Lumina. Saat panen, mereka seperti ikut menunggu giliran.",
	&"meadow": "Kawanan pipit mengikuti tiupan angin di Padang Angin, hinggap di tumpukan jerami dekat kincir Pak Joko. Pengintai Lintang mencatat arah terbang mereka setiap musim.",
	&"forest": "Kepodang bersahutan dari tajuk Hutan Lumina. Penebang desa bekerja sambil mendengarkan; selama kicaunya terdengar, hutan sedang tenang.",
	&"lake": "Kuntul berjalan di air dangkal dan cekakak berjaga di dahan tepi Danau Cermin. Burung-burung ini hanya bertahan di air yang jernih.",
	&"river": "Di sepanjang Sungai Senja, burung lebih sering terdengar daripada terlihat. Gemuruh arus menenggelamkan kicau mereka.",
	&"deepwood": "Hutan Dalam terlalu sunyi. Hampir tak ada kicau burung di bawah tajuknya yang rapat, dan itu bukan pertanda baik.",
	&"swamp": "Burung rawa makin jarang sejak kabut Rawa Senja menebal. Sesekali terdengar kepakan berat menjauh dari air yang menghitam.",
	&"snow": "Di Puncak Beku hampir tak ada burung kecil yang bertahan. Yang tersisa hanya jejak cakar di salju dan bayangan sayap yang melintas tinggi.",
	&"desa_pesisir": "Camar berebut sisa ikan di dermaga Desa Pesisir. Nelayan bilang camar yang terbang ke darat berarti angin laut akan berubah.",
	&"road": "Burung-burung di sepanjang Jalan Raya Lama sudah terbiasa dengan derit roda kafilah, tetapi tetap kabur kalau ada yang berlari.",
}


static func is_big(species: int) -> bool:
	return species == Species.KUNTUL


## Jarak MC yang membuat burung kabur.
static func flee_radius(species: int) -> float:
	if is_big(species):
		return 60.0
	if species == Species.CAMAR:
		return 52.0
	return 40.0


## Kecepatan terbang: x = menjauh, y = naik.
static func fly_speed(species: int) -> Vector2:
	if is_big(species):
		return Vector2(58.0, 44.0)
	if species == Species.CAMAR:
		return Vector2(86.0, 52.0)
	return Vector2(78.0, 56.0)


static func species_for_biome(biome: StringName) -> Array[int]:
	var out: Array[int] = []
	var raw: Array = BIOME_SPECIES.get(biome, [Species.PIPIT]) as Array
	for v: Variant in raw:
		out.append(int(v))
	return out


static func species_name(species: int) -> String:
	var info: Variant = SPECIES_INFO.get(species, {})
	return str((info as Dictionary).get("name", "")) if info is Dictionary else ""


## Catatan pengamat alam untuk jenis burung; "" bila tidak dikenal.
static func species_note(species: int) -> String:
	var info: Variant = SPECIES_INFO.get(species, {})
	if not info is Dictionary or (info as Dictionary).is_empty():
		return ""
	var d: Dictionary = info as Dictionary
	var fallback: String = str(d.get("note", ""))
	var key: String = str(d.get("note_key", ""))
	if key.is_empty():
		return fallback
	var text: String = String(TranslationServer.translate(key))
	return fallback if text.is_empty() or text == key else text


static func region_note(region_id: StringName) -> String:
	return str(REGION_NOTES.get(region_id, ""))


## Jenis burung yang punya titik hinggap di wilayah ini.
static func species_in_region(region_id: StringName) -> Array[int]:
	var out: Array[int] = []
	var kinds: Variant = SPOTS.get(region_id, {})
	if kinds is Dictionary:
		for key: Variant in (kinds as Dictionary).keys():
			out.append(int(key))
	return out

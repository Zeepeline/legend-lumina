class_name SkillDatabase
extends RefCounted
## Katalog 5 jurus elemen Benua Lumina.
## Setiap jurus berakar pada tradisi guru dan alam benua (fantasi sedang yang membumi):
## kemampuan dipelajari dari orang nyata, butuh latihan, dan punya batas. Kolom "teacher"
## (guru/tradisi) & "lore" berisi teks tampilan langsung (Bahasa Indonesia, tanpa en-dash);
## lihat teacher_text() / lore_text().

const SKILLS: Array[Dictionary] = [
	{
		"id": &"fire",
		"name_key": "skill_fire",
		"desc_key": "skill_fire_desc",
		"where_key": "skill_fire_where",
		"teacher": "Kebiasaan pengelana selatan, dilatih di tungku Desa Lumina",
		"lore": "Percikan bara sederhana yang dikuasai banyak pengelana selatan untuk menyalakan api unggun di malam basah. Kamu tidak ingat siapa yang mengajarkannya, hanya kebiasaan lama yang tersisa saat ingatan lain ikut hanyut. Di Desa Lumina, kamu melatihnya di depan tungku Pak Besi sampai percikan kecil itu cukup kuat untuk dilempar.",
		"mp_cost": 3,
		"base_power": 1.9,
		"radius": 0.0,
		"color": Color(1.0, 0.56, 0.16),
	},
	{
		"id": &"venom",
		"name_key": "skill_venom",
		"desc_key": "skill_venom_desc",
		"where_key": "skill_venom_where",
		"teacher": "Pertapa Sura, Rawa Senja",
		"lore": "Ilmu kabut getah yang dipelajari Pertapa Sura dari tumbuhan rawa yang melindungi diri dengan uap pahit. Bertahun-tahun ia memakainya untuk mengusir binatang buas dari gubuknya. Saat kabut racun Rawa Senja makin pekat, Sura mengajarkannya kepadamu dengan satu syarat: lawan racun dengan pengetahuan, bukan dengan amarah.",
		"mp_cost": 6,
		"base_power": 1.45,
		"radius": 62.0,
		"color": Color(0.54, 0.92, 0.42),
	},
	{
		"id": &"nova",
		"name_key": "skill_nova",
		"desc_key": "skill_nova_desc",
		"where_key": "skill_nova_where",
		"teacher": "Penjaga Nila, Puncak Beku",
		"lore": "Teknik para penjaga jalur Puncak Beku untuk menahan longsoran kecil dan kawanan pemangsa yang mendekat. Penjaga Nila mengajarkan napas pendek yang ditahan sampai udara di sekitar tubuh mengeras menjadi cincin es. Ia selalu mengingatkan bahwa dingin yang sama juga menjaga tidur Naga Es Kryos, jadi pakailah seperlunya.",
		"mp_cost": 8,
		"base_power": 1.75,
		"radius": 72.0,
		"color": Color(0.55, 0.88, 1.0),
	},
	{
		"id": &"heal",
		"name_key": "skill_heal",
		"desc_key": "skill_heal_desc",
		"where_key": "skill_heal_where",
		"teacher": "Guru Lestari, Dapur Umum Kota Bawah",
		"lore": "Cahaya hangat yang diajarkan Guru Lestari kepada siapa saja yang mau membantu di Dapur Umum Kota Bawah. Jurus ini bukan keajaiban, hanya membantu tubuh menutup luka lebih cepat, dan tetap butuh makan serta istirahat sesudahnya. Lestari mengajarkannya cuma-cuma, asalkan muridnya ikut membagikan bubur paling tidak satu sore.",
		"mp_cost": 8,
		"base_power": 2.4,
		"radius": 44.0,
		"color": Color(0.95, 0.94, 0.58),
	},
	{
		"id": &"holy",
		"name_key": "skill_holy",
		"desc_key": "skill_holy_desc",
		"where_key": "skill_holy_where",
		"teacher": "Guru Tua, Distrik Akademi",
		"lore": "Mantra lentera tertua di arsip Akademi Cahaya, disusun dari catatan Ordo Penjaga Cahaya untuk melepaskan roh dan hantu yang tersesat. Guru Tua di Distrik Akademi memungut 150 Emas, katanya bukan untuk dirinya, melainkan untuk minyak lentera ruang baca yang makin mahal. Cahayanya paling terang justru di tempat yang paling lama ditinggalkan orang.",
		"mp_cost": 10,
		"base_power": 2.1,
		"radius": 84.0,
		"color": Color(1.0, 0.96, 0.62),
	},
]


static func all_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for entry: Dictionary in SKILLS:
		out.append(entry["id"] as StringName)
	return out


static func get_skill(id: StringName) -> Dictionary:
	for entry: Dictionary in SKILLS:
		if (entry["id"] as StringName) == id:
			return entry
	return {}


## Guru atau tradisi asal jurus (mis. "Pertapa Sura, Rawa Senja").
static func teacher_text(id: StringName) -> String:
	return str(get_skill(id).get("teacher", ""))


## Kisah singkat asal-usul jurus untuk menu Jurus/Jurnal.
static func lore_text(id: StringName) -> String:
	return str(get_skill(id).get("lore", ""))


static func tier_for_uses(uses: int) -> int:
	if uses >= 25:
		return 3
	if uses >= 10:
		return 2
	return 1


static func tier_multiplier(tier: int) -> float:
	if tier >= 3:
		return 1.35
	if tier == 2:
		return 1.18
	return 1.0

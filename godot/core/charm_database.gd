class_name CharmDatabase
extends RefCounted
## Katalog 9 Jimat / Aksesori Tempur Benua Lumina.
## Memberikan bonus pasif nyata (regen stamina, kecepatan gerak, diskon MP, ketahanan status,
## atau tambahan stat) saat dipasang pada slot Jimat di Menu Tas.
##
## Setiap jimat punya asal-usul dunia nyata ("origin") dan kisah singkat ("lore"): dibuat
## tangan pengrajin, pemburu, peramu, atau penjaga Benua Lumina, BUKAN benda ajaib yang
## memilih Arka. Kedua kolom berupa teks tampilan langsung (Bahasa Indonesia, tanpa en-dash)
## dan dipakai sebagai cadangan bila kunci CSV "desc_key" belum ada (lihat desc_text()).

const CHARMS: Array[Dictionary] = [
	{
		"id": &"mila_ribbon",
		"name_key": "charm_mila_ribbon_name",
		"desc_key": "charm_mila_ribbon_desc",
		"origin": "Peninggalan ibu Mila, Desa Lumina",
		"lore": "Pita merah yang dulu diikatkan ibu Mila di rambut putrinya sebagai tanda berani. Mila pernah bercerita bahwa ia selalu mengencangkan pita ini setiap kali harus melewati jalan gelap. Kini pita itu terikat di pergelangan tanganmu, bukan sebagai jimat sakti, melainkan janji untuk terus melangkah.",
		"price": 45,
		"sell_price": 20,
		"max_hp": 15,
		"max_mp": 0,
		"atk": 0,
		"def": 1,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.25,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "bread_mila",
	},
	{
		"id": &"wind_ring",
		"name_key": "charm_wind_ring_name",
		"desc_key": "charm_wind_ring_desc",
		"origin": "Pengrajin kincir Padang Angin",
		"lore": "Dililit dari kawat tembaga sisa poros kincir Pak Joko, lalu dipukul tipis oleh pengrajin padang. Pengintai Balai suka memakainya karena ringan dan tidak berbunyi saat mengendap di rumput tinggi. Pak Joko menjualnya murah untuk menambal pajak kincir yang terus naik.",
		"price": 95,
		"sell_price": 45,
		"max_hp": 0,
		"max_mp": 0,
		"atk": 1,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.06,
		"speed_mult": 1.12,
		"stamina_regen_mult": 1.10,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "pelt",
	},
	{
		"id": &"garrison_crest",
		"name_key": "charm_garrison_crest_name",
		"desc_key": "charm_garrison_crest_desc",
		"origin": "Garnisun Gerbang Kota Lumina, direbut dari peti Kapten Bandit",
		"lore": "Lencana besi berukir gerbang kota milik pos jaga Jalan Raya Lama yang disergap komplotan bandit musim lalu. Kamu menemukannya di peti rampasan Kapten Bandit, di antara karung lumbung desa yang dijarah. Pak Besi menambal pengaitnya agar bisa dipakai lagi. Kapten Bratasena mungkin masih mengenali nomor ukir di baliknya.",
		"price": 110,
		"sell_price": 50,
		"max_hp": 10,
		"max_mp": 0,
		"atk": 2,
		"def": 3,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.70,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "ore",
	},
	{
		"id": &"lumina_talisman",
		"name_key": "charm_lumina_talisman_name",
		"desc_key": "charm_lumina_talisman_desc",
		"origin": "Gua Batu, ikatan perak perajin Ordo Penjaga Cahaya",
		"lore": "Di kaki Golem Purba yang akhirnya tenang, terselip serpihan kristal kecil yang sudah lama rontok dari tubuhnya, masih terikat kawat perak buatan perajin Ordo Penjaga Cahaya. Kamu tidak mencongkelnya dari urat gua, dan itu penting, karena prasasti gua menyebut kristal sebagai paku segel. Ikatannya sengaja tidak memotong satu sisi pun: perajin Ordo percaya kristal yang dipaksa dibentuk akan cepat meredup.",
		"price": 140,
		"sell_price": 65,
		"max_hp": 0,
		"max_mp": 12,
		"atk": 0,
		"def": 0,
		"mag": 4,
		"crit_bonus": 0.03,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 1,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "shard",
	},
	{
		"id": &"swamp_amulet",
		"name_key": "charm_swamp_amulet_name",
		"desc_key": "charm_swamp_amulet_desc",
		"origin": "Racikan Pertapa Sura, Rawa Senja",
		"lore": "Kalung akar penawar, daun saga kering, dan biji pahit rawa yang direndam madu hutan. Pertapa Sura merangkainya untuk siapa saja yang harus melewati kabut racun Rawa Senja. Ia mengaku resep dasarnya ditukar dengan para peramu Desa Rempah bertahun-tahun lalu, ketika lumut lumen di sana masih terang setiap senja.",
		"price": 85,
		"sell_price": 40,
		"max_hp": 10,
		"max_mp": 0,
		"atk": 0,
		"def": 2,
		"mag": 1,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.85,
		"immune_poison": true,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "honey",
	},
	{
		"id": &"frost_brooch",
		"name_key": "charm_frost_brooch_name",
		"desc_key": "charm_frost_brooch_desc",
		"origin": "Es abadi Puncak Beku, diasah Penjaga Nila",
		"lore": "Pecahan es abadi yang luruh dari sisik Naga Es Kryos setelah ia kembali tidur. Penjaga Nila mengasahnya di dekat obor kuno lalu memasangnya pada bros tembaga, sehingga suhunya tetap sejuk di dekat api dan tidak membekukan di tengah badai. Kata Nila, Kryos tidak pernah jahat, ia hanya terbangun oleh getaran dari bawah tanah.",
		"price": 150,
		"sell_price": 70,
		"max_hp": 20,
		"max_mp": 0,
		"atk": 3,
		"def": 2,
		"mag": 0,
		"crit_bonus": 0.04,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 0.85,
		"immune_poison": false,
		"immune_freeze": true,
		"immune_burn": true,
		"icon_hint": "ether",
	},
	{
		"id": &"vanguard_crest",
		"name_key": "charm_vanguard_crest_name",
		"desc_key": "charm_vanguard_crest_desc",
		"origin": "Pandai besi Kota Lumina untuk barisan Garda Surya",
		"lore": "Lencana baja bersepuh kuningan berbentuk matahari, ditempa pandai besi Kota Lumina untuk barisan Garda Surya di Ibu Kota. Ksatria Wira menolak menyebutnya tanda kehormatan pribadi, melainkan tanda tanggung jawab: pemakainya berjanji berdiri paling depan dan mundur paling akhir. Balai Pemburu Tapak Senja menyimpan beberapa untuk anggota yang ikut mengawal jalur kafilah.",
		"price": 165,
		"sell_price": 80,
		"max_hp": 30,
		"max_mp": 0,
		"atk": 1,
		"def": 5,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.10,
		"mp_discount": 0,
		"status_dur_mult": 0.65,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "ore",
	},
	{
		"id": &"wind_feather",
		"name_key": "charm_wind_feather_name",
		"desc_key": "charm_wind_feather_desc",
		"origin": "Pengintai Lintang, Balai Pemburu Tapak Senja",
		"lore": "Bulu elang dataran tinggi yang gugur sendiri saat musim ganti bulu, dipungut Lintang di sekitar Padang Angin. Pengintai Balai mengikatnya di ujung busur untuk membaca arah angin sebelum melepas panah. Lintang tidak pernah memburu elangnya, katanya pemburu yang baik hanya mengambil yang sudah diberikan alam.",
		"price": 160,
		"sell_price": 75,
		"max_hp": 0,
		"max_mp": 0,
		"atk": 4,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.10,
		"speed_mult": 1.10,
		"stamina_regen_mult": 1.25,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "pelt",
	},
	{
		"id": &"star_signet",
		"name_key": "charm_star_signet_name",
		"desc_key": "charm_star_signet_desc",
		"origin": "Akademi Cahaya, Distrik Akademi Kota Lumina",
		"lore": "Cincin perak bersegel bintang delapan yang diberikan Akademi Cahaya kepada murid yang lulus ujian lentera. Di sisi dalamnya terukir sumpah murid untuk tidak membuka rak terlarang tanpa izin Rektor. Kinanti pernah bilang cincin ini terasa makin berat setiap kali ia menemukan angka yang tidak boleh ia tulis.",
		"price": 170,
		"sell_price": 80,
		"max_hp": 0,
		"max_mp": 24,
		"atk": 0,
		"def": 1,
		"mag": 6,
		"crit_bonus": 0.04,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 2,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
		"icon_hint": "shard",
	},
]

## Hadiah jimat bos. Kunci "boss_slaver_captain" adalah ID lama (kompatibilitas save) untuk
## bos Bab 1D yang kini bernama Kapten Bandit; jangan diganti.
const BOSS_REWARD_CHARMS: Dictionary = {
	"boss_slaver_captain": &"garrison_crest",
	"boss_golemk": &"lumina_talisman",
	"boss_witch": &"swamp_amulet",
	"boss_kryos": &"frost_brooch",
}


static func get_charm(id: StringName) -> Dictionary:
	for c: Dictionary in CHARMS:
		if (c["id"] as StringName) == id:
			return c
	return {}


static func has_charm(id: StringName) -> bool:
	return not get_charm(id).is_empty()


## Asal-usul pembuat/penemu jimat (mis. "Racikan Pertapa Sura, Rawa Senja").
static func origin_text(id: StringName) -> String:
	return str(get_charm(id).get("origin", ""))


## Kisah singkat jimat untuk keterangan Tas/Toko.
static func lore_text(id: StringName) -> String:
	return str(get_charm(id).get("lore", ""))


## Deskripsi dari CSV; bila kunci CSV belum terdaftar, jatuh ke teks lore bawaan.
static func desc_text(id: StringName) -> String:
	var c: Dictionary = get_charm(id)
	if c.is_empty():
		return ""
	var key: String = str(c.get("desc_key", ""))
	var translated: String = String(TranslationServer.translate(key))
	if key.is_empty() or translated == key:
		return str(c.get("lore", key))
	return translated


static func empty_bonuses() -> Dictionary:
	return {
		"max_hp": 0,
		"max_mp": 0,
		"atk": 0,
		"def": 0,
		"mag": 0,
		"crit_bonus": 0.0,
		"speed_mult": 1.0,
		"stamina_regen_mult": 1.0,
		"mp_discount": 0,
		"status_dur_mult": 1.0,
		"immune_poison": false,
		"immune_freeze": false,
		"immune_burn": false,
	}


static func bonuses_for(charm_id: StringName) -> Dictionary:
	var c: Dictionary = get_charm(charm_id)
	if c.is_empty():
		return empty_bonuses()
	return {
		"max_hp": int(c.get("max_hp", 0)),
		"max_mp": int(c.get("max_mp", 0)),
		"atk": int(c.get("atk", 0)),
		"def": int(c.get("def", 0)),
		"mag": int(c.get("mag", 0)),
		"crit_bonus": float(c.get("crit_bonus", 0.0)),
		"speed_mult": float(c.get("speed_mult", 1.0)),
		"stamina_regen_mult": float(c.get("stamina_regen_mult", 1.0)),
		"mp_discount": int(c.get("mp_discount", 0)),
		"status_dur_mult": float(c.get("status_dur_mult", 1.0)),
		"immune_poison": bool(c.get("immune_poison", false)),
		"immune_freeze": bool(c.get("immune_freeze", false)),
		"immune_burn": bool(c.get("immune_burn", false)),
	}


static func summary_text(charm_id: StringName) -> String:
	var b: Dictionary = bonuses_for(charm_id)
	var parts: PackedStringArray = PackedStringArray()
	if int(b["max_hp"]) > 0:
		parts.append("+%d HP" % int(b["max_hp"]))
	if int(b["max_mp"]) > 0:
		parts.append("+%d MP" % int(b["max_mp"]))
	if int(b["atk"]) > 0:
		parts.append("+%d ATK" % int(b["atk"]))
	if int(b["def"]) > 0:
		parts.append("+%d DEF" % int(b["def"]))
	if int(b["mag"]) > 0:
		parts.append("+%d MAG" % int(b["mag"]))
	if float(b["crit_bonus"]) > 0.001:
		parts.append("+%d%% Kritis" % roundi(float(b["crit_bonus"]) * 100.0))
	if float(b["speed_mult"]) > 1.001:
		parts.append("+%d%% Lari" % roundi((float(b["speed_mult"]) - 1.0) * 100.0))
	if float(b["stamina_regen_mult"]) > 1.001:
		parts.append("+%d%% Stamina" % roundi((float(b["stamina_regen_mult"]) - 1.0) * 100.0))
	if int(b["mp_discount"]) > 0:
		parts.append("-%d MP Jurus" % int(b["mp_discount"]))
	if float(b["status_dur_mult"]) < 0.99:
		parts.append("-%d%% Durasi Status" % roundi((1.0 - float(b["status_dur_mult"])) * 100.0))
	if bool(b["immune_poison"]):
		parts.append("Kebal Racun")
	if bool(b["immune_freeze"]):
		parts.append("Kebal Beku")
	if bool(b["immune_burn"]):
		parts.append("Kebal Bakar")
	return " · ".join(parts)

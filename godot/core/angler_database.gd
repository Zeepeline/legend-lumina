class_name AnglerDatabase
extends RefCounted
## Katalog 7 Spesies Ikan Khas Benua Lumina untuk Catatan Pemancing di Bestiarium:
## Memancing tetap memberikan item `fish` untuk resep masakan & misi, ditambah pencatatan
## spesies khas bioma, rekor ukuran (cm), dan bonus emas tangkapan langka.
## "eco" = catatan pengamat alam (cadangan bila "eco_key" belum ada di lumina.csv).

const SPECIES: Array[Dictionary] = [
	{
		"id": &"carp_village",
		"name_key": "fish_sp_carp_name",
		"desc_key": "fish_sp_carp_desc",
		"habitat_key": "map_village",
		"regions": [&"village", &"meadow", &"forest", &"road"],
		"min_cm": 18,
		"max_cm": 36,
		"bonus_gold": 2,
		"tint": Color(1.0, 0.76, 0.42),
		"eco_key": "fish_eco_carp",
		"eco": "Mas Koki betah di kolam desa dan parit irigasi Padang Angin dekat kincir Pak Joko. Anak-anak Desa Lumina sering melempar remah roti dari tepian, jadi ia tak terlalu takut bayangan orang. Paling mudah dipancing pagi hari, saat air masih dingin dan tenang.",
	},
	{
		"id": &"gourami_lake",
		"name_key": "fish_sp_gourami_name",
		"desc_key": "fish_sp_gourami_desc",
		"habitat_key": "map_lake",
		"regions": [&"lake", &"kgate", &"kpasar", &"kpermukiman", &"kakademi", &"kbawah"],
		"min_cm": 24,
		"max_cm": 48,
		"bonus_gold": 4,
		"tint": Color(0.58, 0.88, 1.0),
		"eco_key": "fish_eco_gourami",
		"eco": "Gurame Cermin berenang pelan di tepian dangkal Danau Cermin dan ikut terbawa ke kanal Kota Lumina lewat pintu air. Saat siang terik ia bersembunyi di bayangan batu. Nenek Ratih menyebutnya ikan yang sabar: siapa yang terburu-buru, pulang dengan kail kosong.",
	},
	{
		"id": &"barbel_river",
		"name_key": "fish_sp_barbel_name",
		"desc_key": "fish_sp_barbel_desc",
		"habitat_key": "map_river",
		"regions": [&"river", &"deepwood"],
		"min_cm": 22,
		"max_cm": 45,
		"bonus_gold": 4,
		"tint": Color(0.96, 0.68, 0.54),
		"eco_key": "fish_eco_barbel",
		"eco": "Tawes Senja selalu menghadap hulu, melawan arus deras Sungai Senja di antara batu berlumut. Setelah hujan, saat air keruh, kawanannya turun ke lubuk tenang di tepi Hutan Dalam. Pemburu Raka membaca arah kawanan tawes untuk menebak hujan di hulu.",
	},
	{
		"id": &"catfish_swamp",
		"name_key": "fish_sp_catfish_name",
		"desc_key": "fish_sp_catfish_desc",
		"habitat_key": "map_swamp",
		"regions": [&"swamp"],
		"min_cm": 30,
		"max_cm": 64,
		"bonus_gold": 6,
		"tint": Color(0.68, 0.84, 0.56),
		"eco_key": "fish_eco_catfish",
		"eco": "Lele Kabut bisa menghirup udara dari permukaan, jadi ia bertahan di air rawa yang sudah ditinggalkan ikan lain. Belakangan dagingnya berbau lumpur lebih tajam dari biasanya, dan pencari ikan rawa enggan menjualnya ke pasar. Masak sampai matang betul sebelum dimakan.",
	},
	{
		"id": &"trout_snow",
		"name_key": "fish_sp_trout_name",
		"desc_key": "fish_sp_trout_desc",
		"habitat_key": "map_snow",
		"regions": [&"snow"],
		"min_cm": 28,
		"max_cm": 58,
		"bonus_gold": 7,
		"tint": Color(0.74, 0.96, 1.0),
		"eco_key": "fish_eco_trout",
		"eco": "Salmon Es mudik ke aliran lelehan salju Puncak Beku tiap akhir musim dingin. Lemaknya tebal agar tahan di air sedingin itu. Para penjaga gunung melarang memancing di kolam bawah tebing es saat bumi bergetar, karena bongkahan es bisa runtuh tanpa aba-aba.",
	},
	{
		"id": &"snapper_coast",
		"name_key": "fish_sp_snapper_name",
		"desc_key": "fish_sp_snapper_desc",
		"habitat_key": "map_desa_pesisir",
		"regions": [&"desa_pesisir"],
		"min_cm": 26,
		"max_cm": 60,
		"bonus_gold": 6,
		"tint": Color(1.0, 0.56, 0.48),
		"eco_key": "fish_eco_snapper",
		"eco": "Kakap Teluk berkumpul di bawah tiang dermaga Desa Pesisir, mengincar remah ikan asap yang jatuh dari para-para nelayan. Nahkoda Pandu menganggap kawanan kakap sebagai kabar cuaca. Kalau mereka mendadak menepi, badai dari arah Benua Timur sedang mendekat.",
	},
	{
		"id": &"arowana_lumina",
		"name_key": "fish_sp_arowana_name",
		"desc_key": "fish_sp_arowana_desc",
		"habitat_key": "fish_hab_golden",
		"regions": [],
		"min_cm": 52,
		"max_cm": 88,
		"bonus_gold": 12,
		"tint": Color(1.0, 0.92, 0.42),
		"legendary": true,
		"eco_key": "fish_eco_arowana",
		"eco": "Hampir tak ada yang pernah melihatnya dua kali. Pemancing tua bersumpah sisiknya berkilau seperti kristal di bawah bulan tipis, dan ia hanya muncul di perairan yang masih jernih. Kalau ia makin jarang terlihat, mungkin ada yang sedang berubah di dasar air.",
	},
]

## Catatan perairan per wilayah, ditulis seperti buku saku pengamat alam.
const REGION_WATER_NOTES: Dictionary = {
	&"village": "Kolam Desa Lumina airnya tenang dan dangkal. Pagi-pagi, warga mencuci sayur di tepinya sementara Mas Koki berebut remah.",
	&"meadow": "Parit irigasi Padang Angin mengalir ke ladang gandum Pak Joko. Arusnya pelan, cocok untuk pemancing yang baru belajar.",
	&"forest": "Anak sungai di Hutan Lumina sejuk dan teduh. Bunyi kail jatuh terdengar jelas karena hutan biasanya ramai kicau kepodang.",
	&"road": "Selokan batu di sisi Jalan Raya Lama kadang menyimpan ikan kecil yang terbawa banjir. Pelintas sering berhenti memancing sambil menunggu kafilah.",
	&"river": "Sungai Senja deras dan dingin, bermuara dari hulu berbatu. Sungai yang sama pernah menghanyutkan Arka sampai ke tepi selatan Desa Lumina.",
	&"deepwood": "Lubuk di tepi Hutan Dalam gelap oleh akar yang menjuntai. Ikannya lebih waspada, seakan tahu hutan ini tidak ramah.",
	&"lake": "Danau Cermin begitu jernih sampai dasar batunya terlihat. Warga tepi danau menjaga airnya bersih karena dekat Kuil Penjaga Cahaya.",
	&"swamp": "Air Rawa Senja makin keruh dan berkabut. Hanya ikan tangguh seperti Lele Kabut yang masih mau menyambar umpan.",
	&"snow": "Kolam lelehan salju di Puncak Beku dinginnya menggigit jari. Pemancing harus memecah lapisan es tipis lebih dulu.",
	&"desa_pesisir": "Air asin di bawah dermaga Desa Pesisir selalu ramai. Asap dari para-para ikan menempel di baju siapa pun yang memancing di sini.",
	&"kgate": "Kanal Kota Lumina menerima air dari Danau Cermin lewat pintu air. Gurame yang tersesat ke kota jadi tontonan anak-anak.",
}


static func get_species(id: StringName) -> Dictionary:
	for sp: Dictionary in SPECIES:
		if (sp["id"] as StringName) == id:
			return sp
	return {}


## Catatan ekologi spesies; "" bila tidak dikenal.
static func ecology_note(id: StringName) -> String:
	var sp: Dictionary = get_species(id)
	if sp.is_empty():
		return ""
	var fallback: String = str(sp.get("eco", ""))
	var key: String = str(sp.get("eco_key", ""))
	if key.is_empty():
		return fallback
	var text: String = String(TranslationServer.translate(key))
	return fallback if text.is_empty() or text == key else text


## Catatan perairan wilayah; distrik kota memakai catatan kanal bersama.
static func region_water_note(region_id: StringName) -> String:
	if REGION_WATER_NOTES.has(region_id):
		return str(REGION_WATER_NOTES[region_id])
	var city_regions: Array = get_species(&"gourami_lake").get("regions", []) as Array
	if String(region_id).begins_with("k") and city_regions.has(region_id):
		return str(REGION_WATER_NOTES[&"kgate"])
	return ""


static func _clean_inline_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-").strip_edges()


static func _item_label(item_id: StringName, fallback: String) -> String:
	var label: String = _clean_inline_text(ItemDatabase.display_name(item_id))
	if label.is_empty() or label == String(item_id) or label.begins_with("item_"):
		return _clean_inline_text(fallback)
	return label


static func _meal_label(meal_id: StringName, fallback: String) -> String:
	var meal: Dictionary = CookingDatabase.get_meal(meal_id)
	var key: String = str(meal.get("name_key", ""))
	if not key.is_empty():
		var translated: String = _clean_inline_text(String(TranslationServer.translate(key)))
		if not translated.is_empty() and translated != key and not translated.begins_with("meal_"):
			return translated
	return _clean_inline_text(fallback)


static func _species_label(species_id: StringName, fallback: String) -> String:
	var sp: Dictionary = get_species(species_id)
	var key: String = str(sp.get("name_key", ""))
	if not key.is_empty():
		var translated: String = _clean_inline_text(String(TranslationServer.translate(key)))
		if not translated.is_empty() and translated != key and not translated.begins_with("fish_"):
			return translated
	return _clean_inline_text(fallback)


## Petunjuk sinergi kuliner perairan wilayah: menghubungkan spesies tangkapan lokal dengan
## pasangan bahan ItemDatabase dan hidangan nyata di CookingDatabase (bebas en-dash/em-dash).
static func culinary_bait_hint_for_region(region_id: StringName) -> String:
	var reg: StringName = region_id
	var city_regions: Array = get_species(&"gourami_lake").get("regions", []) as Array
	if String(reg).begins_with("k") and city_regions.has(reg):
		reg = &"lake"

	var honey_name: String = _item_label(&"honey", "Madu Liar")
	var fish_name: String = _item_label(&"fish", "Ikan Segar")
	var potion_name: String = _item_label(&"potion", "Ramuan")

	match reg:
		&"village":
			var carp_name: String = _species_label(&"carp_village", "Mas Koki Desa")
			var honey_fish_meal: String = _meal_label(&"honey_fish", "Ikan Bakar Madu")
			var twilight_meal: String = _meal_label(&"twilight_barbel_roast", "Ikan Senja Bakar Madu")
			return _clean_inline_text(
				"Padukan tangkapan %s dengan %s di perapian untuk memasak %s atau %s."
				% [carp_name, honey_name, honey_fish_meal, twilight_meal]
			)
		&"river":
			var barbel_name: String = _species_label(&"barbel_river", "Tawes Senja")
			var roast_meal: String = _meal_label(&"twilight_barbel_roast", "Ikan Senja Bakar Madu")
			var mint_name: String = _item_label(&"river_mint", "Daun Mint Sungai")
			var berry_name: String = _item_label(&"wild_berry", "Beri Liar Hutan")
			var mint_meal: String = _meal_label(&"mint_dew_infusion", "Seduhan Mint Sungai")
			return _clean_inline_text(
				"Bakar %s bersama %s untuk %s, atau seduh %s dan %s menjadi %s penajam fokus kail."
				% [barbel_name, honey_name, roast_meal, mint_name, berry_name, mint_meal]
			)
		&"forest", &"deepwood":
			var forest_fish: String = (
				_species_label(&"barbel_river", "Tawes Senja")
				if reg == &"deepwood"
				else _species_label(&"carp_village", "Mas Koki Desa")
			)
			var forest_meal: String = _meal_label(&"honey_fish", "Ikan Bakar Madu")
			var f_mint_name: String = _item_label(&"river_mint", "Daun Mint Sungai")
			var f_berry_name: String = _item_label(&"wild_berry", "Beri Liar Hutan")
			var f_infusion: String = _meal_label(&"mint_dew_infusion", "Seduhan Mint Sungai")
			return _clean_inline_text(
				"Olesi tangkapan %s dengan %s untuk %s, atau racik %s dan %s menjadi %s penajam kail."
				% [forest_fish, honey_name, forest_meal, f_mint_name, f_berry_name, f_infusion]
			)
		&"lake":
			var gourami_name: String = _species_label(&"gourami_lake", "Gurame Cermin")
			var ether_name: String = _item_label(&"ether", "Eter")
			var mirror_meal: String = _meal_label(&"mirror_gourami_soup", "Sup Gurami Cermin")
			var broth_meal: String = _meal_label(&"lake_broth", "Kaldu Ikan Danau")
			return _clean_inline_text(
				"Rebus %s bersama %s dan %s untuk %s, atau padukan dengan %s menjadi %s penstabil tarikan kail."
				% [gourami_name, honey_name, ether_name, mirror_meal, potion_name, broth_meal]
			)
		&"swamp":
			var catfish_name: String = _species_label(&"catfish_swamp", "Lele Kabut Rawa")
			var jelly_name: String = _item_label(&"jelly", "Jeli Kenyal")
			var swamp_meal: String = _meal_label(&"swamp_catfish_broth", "Kaldu Lele & Salju")
			return _clean_inline_text(
				"Masak %s sampai matang bersama %s dan %s untuk meracik %s penguat ketahanan di rawa."
				% [catfish_name, jelly_name, potion_name, swamp_meal]
			)
		&"desa_pesisir":
			var snapper_name: String = _species_label(&"snapper_coast", "Kakap Teluk")
			var clam_name: String = _item_label(&"coastal_clam", "Kerang Pesisir")
			var chowder_meal: String = _meal_label(&"coastal_clam_chowder", "Sup Kerang Pesisir")
			var salt_name: String = _item_label(&"sea_salt", "Garam Teluk")
			var harvest_meal: String = _meal_label(&"village_harvest_stew", "Sup Panen Desa")
			return _clean_inline_text(
				"Rebus %s dengan %s untuk %s penajam kail, atau padukan %s dermaga pada sayuran ladang menjadi %s."
				% [snapper_name, clam_name, chowder_meal, salt_name, harvest_meal]
			)
		&"snow":
			var trout_name: String = _species_label(&"trout_snow", "Salmon Es Puncak")
			var alpine_meal: String = _meal_label(&"alpine_trout_soup", "Sup Hangat Salmon Puncak")
			var ember_name: String = _item_label(&"ember_gel", "Gel Bara")
			var ember_meal: String = _meal_label(&"ember_spice_broth", "Kaldu Bara Puncak")
			return _clean_inline_text(
				"Rebus %s bersama %s untuk %s, atau campur %s menjadi %s penangkal beku perairan es."
				% [trout_name, honey_name, alpine_meal, ember_name, ember_meal]
			)
		&"meadow":
			var m_carp_name: String = _species_label(&"carp_village", "Mas Koki Desa")
			var m_honey_meal: String = _meal_label(&"honey_fish", "Ikan Bakar Madu")
			var bread_name: String = _item_label(&"bread_mila", "Roti Hangat")
			var toast_meal: String = _meal_label(&"windmill_honey_toast", "Roti Panggang Madu Kincir")
			return _clean_inline_text(
				"Padukan %s dengan %s untuk %s, atau panggang %s beroles madu menjadi %s khas kincir Padang Angin."
				% [m_carp_name, honey_name, m_honey_meal, bread_name, toast_meal]
			)
		_:
			var def_honey_meal: String = _meal_label(&"honey_fish", "Ikan Bakar Madu")
			var def_broth_meal: String = _meal_label(&"lake_broth", "Kaldu Ikan Danau")
			return _clean_inline_text(
				"Olah %s tangkapan perairan bersama %s menjadi %s, atau rebus dengan %s untuk %s penajam fokus pancing."
				% [fish_name, honey_name, def_honey_meal, potion_name, def_broth_meal]
			)


static func roll_species_for_region(region_id: StringName, is_perfect: bool, rng: RandomNumberGenerator) -> Dictionary:
	if is_perfect and rng.randf() < 0.35:
		var leg: Dictionary = get_species(&"arowana_lumina")
		var l_cm: int = rng.randi_range(int(leg["min_cm"]), int(leg["max_cm"]))
		return {"species": leg, "size_cm": l_cm}
	var chosen: Dictionary = SPECIES[0]
	for sp: Dictionary in SPECIES:
		if bool(sp.get("legendary", false)):
			continue
		var regs: Array = sp.get("regions", []) as Array
		if regs.has(region_id):
			chosen = sp
			break
	var lo: int = int(chosen["min_cm"])
	var hi: int = int(chosen["max_cm"])
	if is_perfect:
		lo = int(lerpf(float(lo), float(hi), 0.55))
	var cm: int = rng.randi_range(lo, hi)
	return {"species": chosen, "size_cm": cm}

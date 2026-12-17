class_name ArchetypeDatabase
extends RefCounted
## Sistem Aliran & Gelar Sinergi Tempur (Pilar 2 GAME_DESIGN.md: Build & Mantra):
## Memberi identitas gaya bertarung berdasarkan jurus yang telah dipelajari Arka.
##
## Setiap aliran adalah tradisi nyata milik orang-orang Benua Lumina (pandai besi desa,
## tabib, pertapa, Balai Pemburu Tapak Senja, Garda Surya, Akademi Cahaya), BUKAN gelar
## kepahlawanan Arka. Arka hanya murid yang meminjam ilmu mereka. Kolom "tradition" & "lore"
## berisi asal-usul aliran (teks tampilan langsung, Bahasa Indonesia, tanpa en-dash) dan
## dipakai sebagai cadangan bila kunci CSV "desc_key" belum ada (lihat desc_text()).
## Trilogi Kelas (iron_vanguard, wind_ranger, lumina_archmage) sengaja ditautkan ke tiga
## benang merah dunia: rantai pangan & pajak, rantai serpihan kristal, serta rahasia segel.

const ARCHETYPES: Array[Dictionary] = [
	{
		"id": &"wanderer",
		"name_key": "arch_wanderer_name",
		"desc_key": "arch_wanderer_desc",
		"tradition": "Jalan para pengelana selatan",
		"lore": "Belum memilih aliran. Kamu bertarung seperti pengelana yang hanyut dari Sungai Senja: menghemat napas, membaca medan, dan belajar dari siapa saja yang mau berbagi ilmu. Penjaga Desa menyebutnya gaya orang yang masih mencari jalan pulang.",
		"req_skills": [],
		"bonuses": {
			"atk": 0,
			"def": 0,
			"max_hp": 0,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.08,
			"mp_discount": 0,
		},
	},
	{
		"id": &"ember_blade",
		"name_key": "arch_ember_name",
		"desc_key": "arch_ember_desc",
		"tradition": "Tungku bengkel Pak Besi, Desa Lumina",
		"lore": "Lahir dari kebiasaan pandai besi desa: pukul selagi bara masih merah. Pak Besi mengajarkan bahwa ayunan ketiga harus paling mantap, seperti palu yang jatuh tepat di landasan. Aliran ini menuntut keberanian, tapi juga tahu kapan bara harus dibiarkan padam.",
		"req_skills": [&"fire"],
		"bonuses": {
			"atk": 0,
			"def": 0,
			"max_hp": 0,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.0,
			"mp_discount": 0,
		},
	},
	{
		"id": &"holy_warden",
		"name_key": "arch_warden_name",
		"desc_key": "arch_warden_desc",
		"tradition": "Kuil Danau Cermin & Dapur Umum Kota Bawah",
		"lore": "Cara bertahan para tabib dan penjaga kuil: berdiri di depan orang yang terluka, bukan mengejar musuh. Pendeta Elian dan Guru Lestari sama-sama percaya cahaya pulih paling berguna di tangan orang yang mau tinggal sampai semua orang selamat.",
		"req_skills": [&"heal", &"holy"], # salah satu cukup
		"bonuses": {
			"atk": 0,
			"def": 2,
			"max_hp": 0,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.0,
			"mp_discount": 0,
		},
	},
	{
		"id": &"mist_stalker",
		"name_key": "arch_stalker_name",
		"desc_key": "arch_stalker_desc",
		"tradition": "Kabut Rawa Senja & salju Puncak Beku",
		"lore": "Diwariskan lewat dua guru yang jarang sepakat: Pertapa Sura dengan kabut rawanya dan Penjaga Nila dengan dingin puncaknya. Keduanya mengajarkan hal yang sama, bahwa medan yang kamu kenal lebih tajam dari pedang mana pun. Hemat tenaga, menghilang, lalu muncul di sisi yang tidak dijaga.",
		"req_skills": [&"venom", &"nova"], # salah satu cukup
		"bonuses": {
			"atk": 0,
			"def": 0,
			"max_hp": 0,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.0,
			"mp_discount": 1,
		},
	},
	# 3 Arketipe Trilogi Kelas Arka (Ksatria · Pemanah · Penyihir)
	{
		"id": &"iron_vanguard",
		"name_key": "arch_iron_vanguard_name",
		"desc_key": "arch_iron_vanguard_desc",
		"tradition": "Garda Surya Istana & Balai Pemburu Tapak Senja",
		"lore": "Ilmu barisan depan yang dipakai Ksatria Wira di tangga Istana dan Ksatria Damar 'Tembok Besi' di gerbang Balai. Garda Besi tidak dihitung dari musuh yang tumbang, melainkan dari warga yang sempat lari di belakang perisaimu. Ketua Baskara selalu mengingatkan: tembok yang berdiri sendirian cepat runtuh, jadi jaga barisan dan percayai rekan di kiri-kananmu. Sejak kristal meredup dan monster makin gelisah, Balai kekurangan orang yang mau berdiri paling depan.",
		"req_skills": [],
		"class_role": &"knight",
		"bonuses": {
			"atk": 3,
			"def": 4,
			"max_hp": 35,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.0,
			"mp_discount": 0,
		},
	},
	{
		"id": &"wind_ranger",
		"name_key": "arch_wind_ranger_name",
		"desc_key": "arch_wind_ranger_desc",
		"tradition": "Pengintai Lintang, Padang Angin",
		"lore": "Diajarkan Lintang, pengintai Balai Pemburu yang lebih sering tidur di bawah kincir Pak Joko daripada di kota. Pemanah aliran ini membaca arah angin, jejak, dan diamnya burung sebelum menarik tali busur. Catatan buruan mereka ikut dikirim ke Kinanti di Akademi, karena perubahan perilaku satwa sering jadi tanda pertama kristal di sekitarnya mulai meredup.",
		"req_skills": [],
		"class_role": &"archer",
		"bonuses": {
			"atk": 1,
			"def": 0,
			"max_hp": 0,
			"mag": 0,
			"max_mp": 0,
			"crit_bonus": 0.08,
			"speed_mult": 1.10,
			"stamina_regen_mult": 1.15,
			"mp_discount": 0,
		},
	},
	{
		"id": &"lumina_archmage",
		"name_key": "arch_lumina_archmage_name",
		"desc_key": "arch_lumina_archmage_desc",
		"tradition": "Kurikulum Akademi Cahaya, Kota Lumina",
		"lore": "Tingkat tertinggi kurikulum Akademi Cahaya di bawah Rektor Seno. Sebutan agung sebenarnya istilah lama untuk murid yang lulus ujian lentera, bukan pujian bagi orang yang merasa paling hebat. Murid aliran ini diajari bahwa setiap mantra meminjam tenaga dari kristal dan alam di sekitarnya, dan bahwa Akademi pernah kehilangan seorang murid berbakat karena lupa batas itu.",
		"req_skills": [&"fire", &"holy", &"nova"], # salah satu cukup
		"class_role": &"mage",
		"bonuses": {
			"atk": 0,
			"def": 0,
			"max_hp": 0,
			"mag": 5,
			"max_mp": 20,
			"crit_bonus": 0.0,
			"speed_mult": 1.0,
			"stamina_regen_mult": 1.0,
			"mp_discount": 1,
		},
	},
]


static func all_ids() -> Array[StringName]:
	var out: Array[StringName] = []
	for a: Dictionary in ARCHETYPES:
		out.append(a["id"] as StringName)
	return out


static func get_archetype(id: StringName) -> Dictionary:
	for a: Dictionary in ARCHETYPES:
		if (a["id"] as StringName) == id:
			return a
	return ARCHETYPES[0]


static func bonuses_for(arch_id: StringName) -> Dictionary:
	var a: Dictionary = get_archetype(arch_id)
	var b: Dictionary = a.get("bonuses", {}) as Dictionary
	return {
		"atk": int(b.get("atk", 0)),
		"def": int(b.get("def", 0)),
		"max_hp": int(b.get("max_hp", 0)),
		"mag": int(b.get("mag", 0)),
		"max_mp": int(b.get("max_mp", 0)),
		"crit_bonus": float(b.get("crit_bonus", 0.0)),
		"speed_mult": float(b.get("speed_mult", 1.0)),
		"stamina_regen_mult": float(b.get("stamina_regen_mult", 1.0)),
		"mp_discount": int(b.get("mp_discount", 0)),
	}


## Asal tradisi aliran (mis. "Tungku bengkel Pak Besi, Desa Lumina"). Kosong bila tidak ada.
static func tradition_text(arch_id: StringName) -> String:
	var a: Dictionary = get_archetype(arch_id)
	if (a["id"] as StringName) != arch_id:
		return ""
	return str(a.get("tradition", ""))


## Kisah singkat asal-usul aliran untuk kartu/tooltip Aliran.
static func lore_text(arch_id: StringName) -> String:
	var a: Dictionary = get_archetype(arch_id)
	if (a["id"] as StringName) != arch_id:
		return ""
	return str(a.get("lore", ""))


## Deskripsi bonus dari CSV; bila kunci CSV belum terdaftar, jatuh ke teks lore bawaan.
static func desc_text(arch_id: StringName) -> String:
	var a: Dictionary = get_archetype(arch_id)
	var key: String = str(a.get("desc_key", ""))
	var translated: String = String(TranslationServer.translate(key))
	if key.is_empty() or translated == key:
		return str(a.get("lore", key))
	return translated


static func is_unlocked(arch_id: StringName, learned_skills: Array[StringName]) -> bool:
	var a: Dictionary = get_archetype(arch_id)
	if (a["id"] as StringName) != arch_id:
		return false
	var reqs: Array = a["req_skills"] as Array
	if reqs.is_empty():
		return true
	for r: Variant in reqs:
		if learned_skills.has(r as StringName):
			return true
	return false

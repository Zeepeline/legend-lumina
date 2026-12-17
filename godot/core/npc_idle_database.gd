class_name NpcIdleDatabase
extends RefCounted
## Basis data profil animasi idle harian unik untuk NPC bernama, profesi generik,
## dan musuh humanoid V2 (non-aggro). Semua klip terverifikasi eksis pada atlas
## 8-arah V2ActionMotion dan seluruh item busana V2.

const V2ActionMotion = preload("res://assets/rig_3d_v2/v2_action_motion.gd")

const LOOP_CLIPS: Array[String] = [
	"look_around",
	"think",
	"pray",
	"tap_foot",
	"talk",
	"clap",
	"sad",
	"hammer",
	"farm_hoe",
	"sweep",
	"sit_idle",
	"dance",
]

const ONESHOT_CLIPS: Array[String] = [
	"stretch",
	"scratch_head",
	"nod",
	"wave",
	"bow",
	"point",
	"shrug",
	"laugh",
	"cheer",
	"angry_stomp",
	"interact",
	"use_item",
]

const VALID_DAILY_CLIPS: Array[String] = [
	"look_around",
	"think",
	"pray",
	"tap_foot",
	"talk",
	"clap",
	"sad",
	"hammer",
	"farm_hoe",
	"sweep",
	"sit_idle",
	"dance",
	"stretch",
	"scratch_head",
	"nod",
	"wave",
	"bow",
	"point",
	"shrug",
	"laugh",
	"cheer",
	"angry_stomp",
	"interact",
	"use_item",
]

const DEFAULT_WORK_TOOLS: Dictionary = {
	"hammer": "hammer",
	"farm_hoe": "hoe",
	"sweep": "broom",
}

const NAME_KEY_PROFILE_ALIASES: Dictionary = {
	# --- 11+ npc_name_key tokoh bernama baru ---
	"npc_acad_guru": "GuruTuaAkademi",
	"npc_arena_master": "PengawasGelanggang",
	"npc_bratasena": "KaptenBratasena",
	"npc_anggara": "PrajuritAnggara",
	"npc_courier": "BudiKurir",
	"npc_city_smith": "PandaiBesiKota",
	"npc_bastian": "JuruLelangBastian",
	"npc_dewan": "PetugasDewan",
	"npc_darma_name": "Darma",
	"npc_bayu_name": "PedagangBayu",
	"npc_priest_name": "PendetaElian",
	"npc_elian_name": "PendetaElian",
	"npc_elian": "PendetaElian",
	# --- Interior & kota bernama ---
	"npc_garrison_qm": "SersanBima",
	"npc_clinic_nurse": "PerawatSari",
	"npc_council_scribe": "JuruTulisDewan",
	"npc_vaelen": "PendetaKatedral",
	"npc_laras": "BuLaras",
	"npc_archivist": "Arsiparis",
	"npc_mom_name": "BuWulan",
	# --- Pemetaan kunci ke 29 tokoh outfits.json ---
	"npc_inn_name": "BuRina",
	"npc_lumberjack_name": "PendudukPenebang",
	"npc_elder_name": "TetuaBram",
	"npc_fisher_old_name": "NelayanTua",
	"npc_fish_dryer_name": "PenjemurIkan",
	"npc_net_mender_name": "PembetulJala",
	"npc_galih_name": "Galih",
	"npc_prapti_name": "BuPrapti",
	"npc_nimas_name": "Nimas",
	"npc_mahesa_name": "JuraganMahesa",
	"npc_pandu_name": "NahkodaPandu",
	"npc_dewan_widya_name": "WakilDewanWidya",
	"npc_prawira_name": "SaudagarPrawira",
	"npc_seno_name": "RektorSeno",
	"npc_jati_name": "KangJati",
	"npc_kinanti_name": "Kinanti",
	"npc_wali_nirmala_name": "RatuWaliNirmala",
	"npc_panglima_gandewa_name": "PanglimaGandewa",
	"npc_bendahara_dananjaya_name": "BendaharaDananjaya",
	"npc_pangeran_cakra_name": "PangeranCakra",
	"npc_duta_soraya_name": "DutaSoraya",
	"npc_guild_baskara_name": "KetuaBaskara",
	"npc_guild_tantri_name": "JuruKontrakTantri",
	"npc_guild_lingga_name": "PerakitLingga",
	"npc_dirga_name": "PemburuDirga",
	"npc_lintang_name": "PengintaiLintang",
	"npc_yuda_name": "PemburuYuda",
	"npc_guild_damar_name": "KsatriaDamar",
	"npc_ksatria_wira_name": "KsatriaWira",
	# --- Warga desa, tamu kedai, & tokoh bernama dinamis ---
	"npc_karta_name": "PakKarta",
	"npc_wiryo_name": "KakekWiryo",
	"npc_sekar_name": "Sekar",
	"npc_ayu_name": "MbakAyu",
	"npc_lastri_name": "BuLastri",
}

const NAME_KEY_PROFESSION_ALIASES: Dictionary = {
	"npc_acad_student": "scholar",
	"npc_guard_name": "guard",
	"npc_guard_gate_name": "guard",
}

const SCHOLAR_VARIANTS: Array[String] = [
	"scholar_studious",
	"scholar_discuss",
	"scholar_drowsy",
]

const GUARD_VARIANTS: Array[String] = [
	"guard_vigilant",
	"guard_relaxed",
]

const PROFESSION_ALIASES: Dictionary = {
	"guard": "guard",
	"soldier": "guard",
	"captain": "guard",
	"archer": "guard",
	"knight": "guard",
	"drill_guard": "drill_guard",
	"scholar": "scholar",
	"student": "scholar",
	"teacher": "scholar",
	"priest": "scholar",
	"astronomer": "scholar",
	"merchant": "merchant",
	"stall": "merchant",
	"shopper": "shopper",
	"courier": "courier_driver",
	"driver": "courier_driver",
	"smith": "smith",
	"blacksmith": "smith",
	"carpenter": "smith",
	"artisan": "smith",
	"lumberjack": "miner_worker",
	"miner": "miner_worker",
	"worker": "miner_worker",
	"farmer": "farmer",
	"gardener": "farmer",
	"miller": "farmer",
	"fisher": "fisher",
	"sailor": "fisher",
	"innkeeper": "innkeeper",
	"patron": "innkeeper",
	"sweeper": "sweeper",
	"stablehand": "innkeeper",
	"pilgrim": "pilgrim",
	"nurse": "nurse",
	"noble": "noble",
	"official": "noble",
	"crier": "noble",
	"hunter": "hunter",
	"ranger": "hunter",
	"merc": "hunter",
	"traveler": "hunter",
	"citizen": "citizen",
	"water": "citizen",
	"musician": "citizen",
	"drummer": "citizen",
	"lamplighter": "citizen",
}

const ENEMY_SKIN_ALIASES: Dictionary = {
	"bandit_melee_v7": "bandit",
	"bandit_archer_v7": "bandit_archer",
	"skel_archer_v7": "bandit_archer",
	"bandit2_v7": "bandit_captain",
	"brawler_hulking_v7": "bandit_brute",
	"brute_knight_v7": "bandit_brute",
	"ronin_boss_v7": "boss_ronin",
	"morgath_boss_v7": "boss_morgath",
}

const NPC_PROFILES: Dictionary = {
	# --- 29 NPC Bernama dari outfits.json ---
	"BuRina": {
		"id": "BuRina",
		"mood_tag": "warm_homemaker",
		"clips": ["sweep", "interact", "wave", "laugh", "stretch", "nod"],
		"weights": [3.0, 2.4, 2.0, 1.5, 1.2, 1.2],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.5),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.8, "wave": 1.3},
			"afternoon": {"interact": 1.5, "laugh": 1.3},
			"evening": {"stretch": 1.5, "nod": 1.3},
			"night": {"sweep": 0.4, "nod": 1.5},
		},
	},
	"PendudukPenebang": {
		"id": "PendudukPenebang",
		"mood_tag": "sturdy_woodsman",
		"clips": ["hammer", "stretch", "look_around", "scratch_head", "nod"],
		"weights": [3.2, 2.2, 1.8, 1.2, 1.0],
		"interval": Vector2(4.5, 9.0),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.6, "stretch": 1.4},
			"afternoon": {"hammer": 1.4, "look_around": 1.2},
			"evening": {"stretch": 1.8, "hammer": 0.6},
			"night": {"hammer": 0.3, "look_around": 1.6},
		},
	},
	"TetuaBram": {
		"id": "TetuaBram",
		"mood_tag": "wise_elder",
		"clips": ["think", "pray", "nod", "look_around", "talk", "bow"],
		"weights": [3.0, 2.2, 1.8, 1.6, 1.4, 1.0],
		"interval": Vector2(5.5, 10.5),
		"loop_dur": Vector2(3.5, 6.2),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.7, "look_around": 1.3},
			"afternoon": {"think": 1.4, "talk": 1.4},
			"evening": {"think": 1.5, "nod": 1.3},
			"night": {"pray": 1.8, "think": 1.6},
		},
	},
	"NelayanTua": {
		"id": "NelayanTua",
		"mood_tag": "patient_angler",
		"clips": ["sit_idle", "look_around", "stretch", "think", "laugh", "nod"],
		"weights": [3.0, 2.4, 1.6, 1.6, 1.1, 1.0],
		"interval": Vector2(5.0, 10.0),
		"loop_dur": Vector2(4.0, 7.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "stretch": 1.4},
			"afternoon": {"sit_idle": 1.6, "think": 1.3},
			"evening": {"sit_idle": 1.5, "laugh": 1.4},
			"night": {"sit_idle": 1.8, "think": 1.5},
		},
	},
	"PenjemurIkan": {
		"id": "PenjemurIkan",
		"mood_tag": "diligent_coastal",
		"clips": ["interact", "sweep", "stretch", "wave", "laugh", "look_around"],
		"weights": [2.8, 2.4, 1.8, 1.6, 1.2, 1.2],
		"interval": Vector2(4.0, 8.5),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"interact": 1.6, "sweep": 1.5},
			"afternoon": {"interact": 1.5, "stretch": 1.4},
			"evening": {"wave": 1.5, "laugh": 1.4},
			"night": {"sweep": 0.4, "look_around": 1.5},
		},
	},
	"PembetulJala": {
		"id": "PembetulJala",
		"mood_tag": "meticulous_mender",
		"clips": ["sit_idle", "interact", "think", "scratch_head", "stretch"],
		"weights": [2.8, 2.6, 2.0, 1.3, 1.3],
		"interval": Vector2(4.5, 9.5),
		"loop_dur": Vector2(3.6, 6.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.5, "think": 1.3},
			"afternoon": {"sit_idle": 1.5, "interact": 1.4},
			"evening": {"stretch": 1.7, "sit_idle": 1.3},
			"night": {"sit_idle": 1.7, "think": 1.4},
		},
	},
	"Galih": {
		"id": "Galih",
		"mood_tag": "dependable_youth",
		"clips": ["look_around", "stretch", "nod", "tap_foot", "wave", "scratch_head"],
		"weights": [2.6, 2.2, 1.8, 1.5, 1.5, 1.1],
		"interval": Vector2(3.8, 7.8),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "wave": 1.4},
			"afternoon": {"look_around": 1.5, "nod": 1.3},
			"evening": {"tap_foot": 1.4, "wave": 1.3},
			"night": {"look_around": 1.8, "tap_foot": 1.3},
		},
	},
	"BuPrapti": {
		"id": "BuPrapti",
		"mood_tag": "industrious_matron",
		"clips": ["sweep", "farm_hoe", "interact", "wave", "stretch"],
		"weights": [2.8, 2.5, 2.0, 1.6, 1.3],
		"interval": Vector2(4.2, 8.2),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom", "farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.7, "sweep": 1.5},
			"afternoon": {"interact": 1.5, "stretch": 1.3},
			"evening": {"wave": 1.5, "stretch": 1.5},
			"night": {"farm_hoe": 0.2, "sweep": 0.4, "wave": 1.3},
		},
	},
	"Nimas": {
		"id": "Nimas",
		"mood_tag": "curious_herbalist",
		"clips": ["interact", "use_item", "think", "wave", "laugh", "look_around"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(3.8, 7.5),
		"loop_dur": Vector2(2.8, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "look_around": 1.4},
			"afternoon": {"use_item": 1.6, "think": 1.4},
			"evening": {"laugh": 1.5, "wave": 1.4},
			"night": {"think": 1.6, "use_item": 1.3},
		},
	},
	"JuraganMahesa": {
		"id": "JuraganMahesa",
		"mood_tag": "shrewd_caravan_boss",
		"clips": ["point", "talk", "look_around", "tap_foot", "nod", "laugh"],
		"weights": [2.5, 2.6, 2.2, 1.8, 1.4, 1.2],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"point": 1.6, "look_around": 1.4},
			"afternoon": {"talk": 1.6, "tap_foot": 1.4},
			"evening": {"laugh": 1.5, "talk": 1.3},
			"night": {"look_around": 1.7, "tap_foot": 1.4},
		},
	},
	"NahkodaPandu": {
		"id": "NahkodaPandu",
		"mood_tag": "boisterous_captain",
		"clips": ["look_around", "point", "laugh", "stretch", "cheer", "wave"],
		"weights": [2.6, 2.2, 2.0, 1.6, 1.4, 1.4],
		"interval": Vector2(3.8, 7.8),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "point": 1.5},
			"afternoon": {"stretch": 1.4, "wave": 1.4},
			"evening": {"laugh": 1.7, "cheer": 1.6},
			"night": {"look_around": 1.6, "laugh": 1.2},
		},
	},
	"WakilDewanWidya": {
		"id": "WakilDewanWidya",
		"mood_tag": "composed_councilor",
		"clips": ["think", "talk", "nod", "bow", "point"],
		"weights": [2.8, 2.4, 2.0, 1.5, 1.4],
		"interval": Vector2(5.0, 9.5),
		"loop_dur": Vector2(3.4, 5.8),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "bow": 1.3},
			"afternoon": {"talk": 1.6, "point": 1.4},
			"evening": {"think": 1.5, "nod": 1.4},
			"night": {"think": 1.8, "talk": 0.7},
		},
	},
	"SaudagarPrawira": {
		"id": "SaudagarPrawira",
		"mood_tag": "persuasive_magnate",
		"clips": ["talk", "clap", "point", "nod", "laugh", "tap_foot"],
		"weights": [3.0, 2.0, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(3.5, 7.2),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"clap": 1.5, "talk": 1.5},
			"afternoon": {"talk": 1.6, "point": 1.5},
			"evening": {"laugh": 1.6, "nod": 1.3},
			"night": {"tap_foot": 1.5, "talk": 0.7},
		},
	},
	"RektorSeno": {
		"id": "RektorSeno",
		"mood_tag": "scholarly_archmage",
		"clips": ["think", "pray", "nod", "talk", "bow", "interact"],
		"weights": [3.2, 2.0, 1.8, 1.8, 1.3, 1.4],
		"interval": Vector2(5.2, 10.0),
		"loop_dur": Vector2(3.6, 6.2),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "talk": 1.4},
			"afternoon": {"interact": 1.5, "think": 1.5},
			"evening": {"pray": 1.5, "nod": 1.3},
			"night": {"pray": 1.8, "think": 1.7},
		},
	},
	"KangJati": {
		"id": "KangJati",
		"mood_tag": "streetwise_informant",
		"clips": ["look_around", "shrug", "scratch_head", "laugh", "tap_foot"],
		"weights": [3.0, 2.2, 1.8, 1.5, 1.8],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "shrug",
		"work_tools": {},
		"time_bias": {
			"morning": {"scratch_head": 1.5, "shrug": 1.4},
			"afternoon": {"look_around": 1.4, "laugh": 1.3},
			"evening": {"look_around": 1.6, "tap_foot": 1.4},
			"night": {"look_around": 1.9, "tap_foot": 1.5},
		},
	},
	"Kinanti": {
		"id": "Kinanti",
		"mood_tag": "spirited_field_scout",
		"clips": ["look_around", "interact", "stretch", "wave", "think", "cheer"],
		"weights": [2.6, 2.2, 2.0, 1.8, 1.5, 1.2],
		"interval": Vector2(3.6, 7.2),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "cheer": 1.4},
			"afternoon": {"interact": 1.6, "look_around": 1.5},
			"evening": {"wave": 1.5, "think": 1.4},
			"night": {"look_around": 1.7, "think": 1.5},
		},
	},
	"RatuWaliNirmala": {
		"id": "RatuWaliNirmala",
		"mood_tag": "regal_serene",
		"clips": ["bow", "nod", "think", "pray", "talk"],
		"weights": [2.2, 2.4, 2.6, 1.8, 1.8],
		"interval": Vector2(5.5, 10.5),
		"loop_dur": Vector2(3.6, 6.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.5, "nod": 1.4},
			"afternoon": {"talk": 1.6, "think": 1.4},
			"evening": {"think": 1.6, "bow": 1.3},
			"night": {"pray": 1.8, "think": 1.6},
		},
	},
	"PanglimaGandewa": {
		"id": "PanglimaGandewa",
		"mood_tag": "stern_commander",
		"clips": ["look_around", "point", "nod", "angry_stomp", "stretch"],
		"weights": [3.0, 2.4, 2.0, 1.3, 1.5],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"point": 1.6, "stretch": 1.4},
			"afternoon": {"look_around": 1.5, "point": 1.5},
			"evening": {"look_around": 1.6, "nod": 1.4},
			"night": {"look_around": 1.9, "angry_stomp": 1.3},
		},
	},
	"BendaharaDananjaya": {
		"id": "BendaharaDananjaya",
		"mood_tag": "fussy_treasurer",
		"clips": ["think", "tap_foot", "interact", "nod", "scratch_head"],
		"weights": [2.8, 2.4, 2.0, 1.5, 1.6],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.5, "think": 1.4},
			"afternoon": {"tap_foot": 1.6, "scratch_head": 1.4},
			"evening": {"think": 1.5, "nod": 1.3},
			"night": {"think": 1.7, "tap_foot": 1.3},
		},
	},
	"PangeranCakra": {
		"id": "PangeranCakra",
		"mood_tag": "restless_prince",
		"clips": ["look_around", "stretch", "tap_foot", "wave", "cheer", "think"],
		"weights": [2.6, 2.2, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(3.4, 6.8),
		"loop_dur": Vector2(2.4, 4.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "cheer": 1.5},
			"afternoon": {"tap_foot": 1.5, "look_around": 1.5},
			"evening": {"wave": 1.5, "think": 1.4},
			"night": {"look_around": 1.6, "think": 1.6},
		},
	},
	"DutaSoraya": {
		"id": "DutaSoraya",
		"mood_tag": "graceful_envoy",
		"clips": ["bow", "talk", "nod", "wave", "think"],
		"weights": [2.4, 2.6, 2.0, 1.8, 1.8],
		"interval": Vector2(4.5, 8.8),
		"loop_dur": Vector2(3.2, 5.4),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"bow": 1.5, "wave": 1.4},
			"afternoon": {"talk": 1.6, "nod": 1.4},
			"evening": {"think": 1.5, "talk": 1.3},
			"night": {"think": 1.7, "bow": 1.2},
		},
	},
	"KetuaBaskara": {
		"id": "KetuaBaskara",
		"mood_tag": "veteran_guildmaster",
		"clips": ["look_around", "nod", "point", "laugh", "stretch", "think"],
		"weights": [2.6, 2.2, 2.0, 1.6, 1.6, 1.6],
		"interval": Vector2(4.4, 8.8),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "point": 1.5},
			"afternoon": {"look_around": 1.5, "nod": 1.4},
			"evening": {"laugh": 1.7, "think": 1.3},
			"night": {"think": 1.7, "look_around": 1.5},
		},
	},
	"JuruKontrakTantri": {
		"id": "JuruKontrakTantri",
		"mood_tag": "brisk_clerk",
		"clips": ["interact", "talk", "point", "tap_foot", "nod"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.6],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 4.8),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "point": 1.4},
			"afternoon": {"talk": 1.6, "tap_foot": 1.5},
			"evening": {"nod": 1.4, "interact": 1.3},
			"night": {"tap_foot": 1.5, "nod": 1.4},
		},
	},
	"PerakitLingga": {
		"id": "PerakitLingga",
		"mood_tag": "passionate_artificer",
		"clips": ["hammer", "interact", "stretch", "scratch_head", "nod"],
		"weights": [3.4, 2.4, 1.8, 1.4, 1.2],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "interact": 1.4},
			"afternoon": {"hammer": 1.6, "scratch_head": 1.3},
			"evening": {"stretch": 1.7, "hammer": 0.8},
			"night": {"hammer": 0.4, "interact": 1.4},
		},
	},
	"PemburuDirga": {
		"id": "PemburuDirga",
		"mood_tag": "stoic_hunter",
		"clips": ["look_around", "think", "stretch", "nod", "shrug"],
		"weights": [3.0, 2.2, 1.8, 1.4, 1.2],
		"interval": Vector2(4.6, 9.2),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "look_around": 1.4},
			"afternoon": {"look_around": 1.5, "think": 1.4},
			"evening": {"think": 1.5, "shrug": 1.3},
			"night": {"look_around": 1.9, "think": 1.4},
		},
	},
	"PengintaiLintang": {
		"id": "PengintaiLintang",
		"mood_tag": "sharp_ranger",
		"clips": ["look_around", "think", "stretch", "point", "nod"],
		"weights": [3.4, 2.2, 1.6, 1.6, 1.2],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "stretch": 1.4},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"look_around": 1.7, "think": 1.4},
			"night": {"look_around": 2.0, "think": 1.5},
		},
	},
	"PemburuYuda": {
		"id": "PemburuYuda",
		"mood_tag": "eager_rookie",
		"clips": ["stretch", "cheer", "scratch_head", "look_around", "wave", "laugh"],
		"weights": [2.4, 2.0, 2.0, 2.0, 1.8, 1.5],
		"interval": Vector2(3.2, 6.6),
		"loop_dur": Vector2(2.4, 4.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "cheer": 1.6},
			"afternoon": {"look_around": 1.5, "scratch_head": 1.4},
			"evening": {"laugh": 1.6, "wave": 1.5},
			"night": {"look_around": 1.6, "scratch_head": 1.5},
		},
	},
	"KsatriaDamar": {
		"id": "KsatriaDamar",
		"mood_tag": "fierce_paladin",
		"clips": ["look_around", "nod", "point", "stretch", "angry_stomp"],
		"weights": [3.0, 2.0, 2.0, 1.6, 1.2],
		"interval": Vector2(4.4, 8.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "point": 1.4},
			"afternoon": {"look_around": 1.6, "nod": 1.4},
			"evening": {"look_around": 1.7, "angry_stomp": 1.3},
			"night": {"look_around": 2.0, "angry_stomp": 1.4},
		},
	},
	"KsatriaWira": {
		"id": "KsatriaWira",
		"mood_tag": "chivalrous_knight",
		"clips": ["look_around", "bow", "nod", "stretch", "point"],
		"weights": [2.8, 2.2, 2.2, 1.6, 1.5],
		"interval": Vector2(4.6, 8.8),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"bow": 1.5, "stretch": 1.4},
			"afternoon": {"look_around": 1.5, "point": 1.4},
			"evening": {"nod": 1.5, "look_around": 1.5},
			"night": {"look_around": 1.9, "nod": 1.4},
		},
	},

	# --- 20 NPC Penting Lain Berbasis npc_name_key ---
	"npc_lina_name": {
		"id": "npc_lina_name",
		"mood_tag": "cheerful_friend",
		"clips": ["wave", "laugh", "clap", "dance", "interact", "nod"],
		"weights": [2.6, 2.4, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(3.4, 6.8),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "interact": 1.5},
			"afternoon": {"laugh": 1.5, "clap": 1.5},
			"evening": {"dance": 1.6, "laugh": 1.5},
			"night": {"dance": 0.4, "nod": 1.5, "wave": 1.3},
		},
	},
	"npc_smith_name": {
		"id": "npc_smith_name",
		"mood_tag": "village_blacksmith",
		"clips": ["hammer", "stretch", "nod", "interact", "laugh"],
		"weights": [3.6, 2.0, 1.6, 1.6, 1.2],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.8, "stretch": 1.3},
			"afternoon": {"hammer": 1.7, "interact": 1.4},
			"evening": {"stretch": 1.8, "laugh": 1.5, "hammer": 0.6},
			"night": {"hammer": 0.2, "stretch": 1.5, "nod": 1.5},
		},
	},
	"npc_joko_name": {
		"id": "npc_joko_name",
		"mood_tag": "jovial_farmer",
		"clips": ["farm_hoe", "stretch", "wave", "laugh", "look_around"],
		"weights": [3.2, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "wave": 1.4},
			"afternoon": {"farm_hoe": 1.5, "stretch": 1.5},
			"evening": {"laugh": 1.6, "wave": 1.5, "farm_hoe": 0.5},
			"night": {"farm_hoe": 0.2, "look_around": 1.6},
		},
	},
	"npc_wati_name": {
		"id": "npc_wati_name",
		"mood_tag": "gentle_gardener",
		"clips": ["farm_hoe", "sweep", "interact", "wave", "stretch"],
		"weights": [3.0, 2.2, 2.0, 1.8, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe", "sweep": "broom"},
		"time_bias": {
			"morning": {"farm_hoe": 1.7, "sweep": 1.5},
			"afternoon": {"interact": 1.6, "farm_hoe": 1.4},
			"evening": {"wave": 1.6, "stretch": 1.5, "farm_hoe": 0.5},
			"night": {"farm_hoe": 0.2, "sweep": 0.4, "wave": 1.4},
		},
	},
	"npc_sambo_name": {
		"id": "npc_sambo_name",
		"mood_tag": "laidback_joker",
		"clips": ["laugh", "stretch", "shrug", "scratch_head", "wave", "dance"],
		"weights": [2.4, 2.0, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(3.6, 7.2),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "scratch_head": 1.4},
			"afternoon": {"shrug": 1.5, "laugh": 1.5},
			"evening": {"dance": 1.8, "laugh": 1.6},
			"night": {"dance": 0.5, "stretch": 1.4},
		},
	},
	"npc_raka_archer": {
		"id": "npc_raka_archer",
		"mood_tag": "focused_marksman",
		"clips": ["look_around", "stretch", "point", "nod", "think"],
		"weights": [3.2, 2.2, 2.0, 1.6, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.4},
			"afternoon": {"point": 1.6, "look_around": 1.5},
			"evening": {"think": 1.5, "look_around": 1.5},
			"night": {"look_around": 1.9, "think": 1.4},
		},
	},
	"npc_merchant_name": {
		"id": "npc_merchant_name",
		"mood_tag": "friendly_apothecary",
		"clips": ["interact", "wave", "talk", "sweep", "nod", "use_item"],
		"weights": [2.6, 2.2, 2.2, 1.6, 1.4, 1.4],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.6, "wave": 1.5},
			"afternoon": {"talk": 1.6, "interact": 1.5},
			"evening": {"use_item": 1.5, "nod": 1.4},
			"night": {"sweep": 0.4, "use_item": 1.4},
		},
	},
	"npc_city_merchant": {
		"id": "npc_city_merchant",
		"mood_tag": "lively_hawker",
		"clips": ["talk", "wave", "clap", "point", "tap_foot", "interact"],
		"weights": [3.0, 2.4, 2.0, 1.8, 1.4, 1.6],
		"interval": Vector2(3.2, 6.8),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "clap": 1.5},
			"afternoon": {"talk": 1.7, "point": 1.5},
			"evening": {"interact": 1.5, "tap_foot": 1.4},
			"night": {"tap_foot": 1.6, "clap": 0.5},
		},
	},
	"npc_night_merchant": {
		"id": "npc_night_merchant",
		"mood_tag": "shady_night_trader",
		"clips": ["look_around", "think", "shrug", "use_item", "nod"],
		"weights": [3.0, 2.4, 2.0, 1.6, 1.4],
		"interval": Vector2(4.4, 8.8),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "shrug": 1.4},
			"afternoon": {"look_around": 1.4, "shrug": 1.4},
			"evening": {"look_around": 1.7, "use_item": 1.5},
			"night": {"look_around": 2.0, "use_item": 1.7},
		},
	},
	"npc_hermit_name": {
		"id": "npc_hermit_name",
		"mood_tag": "solitary_mystic",
		"clips": ["pray", "think", "sit_idle", "nod", "sad"],
		"weights": [3.0, 2.6, 2.2, 1.2, 1.2],
		"interval": Vector2(5.5, 11.0),
		"loop_dur": Vector2(4.0, 7.0),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.7, "think": 1.4},
			"afternoon": {"sit_idle": 1.5, "think": 1.5},
			"evening": {"sad": 1.4, "pray": 1.5},
			"night": {"pray": 1.9, "sit_idle": 1.6},
		},
	},
	"npc_hunter_name": {
		"id": "npc_hunter_name",
		"mood_tag": "woods_tracker",
		"clips": ["look_around", "stretch", "think", "point", "interact"],
		"weights": [3.2, 2.0, 2.0, 1.6, 1.4],
		"interval": Vector2(4.2, 8.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"interact": 1.5, "point": 1.5},
			"evening": {"look_around": 1.6, "think": 1.4},
			"night": {"look_around": 1.9, "think": 1.5},
		},
	},
	"npc_farmer_name": {
		"id": "npc_farmer_name",
		"mood_tag": "hardworking_tiller",
		"clips": ["farm_hoe", "stretch", "scratch_head", "wave", "sit_idle"],
		"weights": [3.4, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(4.2, 8.5),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "stretch": 1.3},
			"afternoon": {"farm_hoe": 1.5, "scratch_head": 1.4},
			"evening": {"sit_idle": 1.8, "stretch": 1.5, "farm_hoe": 0.4},
			"night": {"farm_hoe": 0.2, "sit_idle": 1.9},
		},
	},
	"npc_teguh_name": {
		"id": "npc_teguh_name",
		"mood_tag": "steadfast_builder",
		"clips": ["hammer", "stretch", "nod", "look_around", "tap_foot"],
		"weights": [3.0, 2.2, 1.8, 1.6, 1.2],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.4},
			"afternoon": {"hammer": 1.5, "look_around": 1.3},
			"evening": {"stretch": 1.6, "nod": 1.4, "hammer": 0.6},
			"night": {"hammer": 0.3, "look_around": 1.6},
		},
	},
	"npc_ratih_name": {
		"id": "npc_ratih_name",
		"mood_tag": "kind_grandmother",
		"clips": ["sit_idle", "pray", "nod", "wave", "think", "talk"],
		"weights": [2.8, 2.2, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(5.2, 10.0),
		"loop_dur": Vector2(3.8, 6.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.6, "wave": 1.5},
			"afternoon": {"talk": 1.5, "sit_idle": 1.4},
			"evening": {"sit_idle": 1.6, "nod": 1.4},
			"night": {"pray": 1.8, "sit_idle": 1.7},
		},
	},
	"npc_nila_name": {
		"id": "npc_nila_name",
		"mood_tag": "vigilant_warden",
		"clips": ["look_around", "point", "nod", "stretch", "tap_foot"],
		"weights": [3.2, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "look_around": 1.5},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"tap_foot": 1.5, "look_around": 1.6},
			"night": {"look_around": 2.0, "tap_foot": 1.4},
		},
	},
	"npc_gun_name": {
		"id": "npc_gun_name",
		"mood_tag": "tidy_caretaker",
		"clips": ["sweep", "stretch", "wave", "nod", "look_around"],
		"weights": [3.4, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.8, "wave": 1.4},
			"afternoon": {"sweep": 1.5, "stretch": 1.5},
			"evening": {"stretch": 1.6, "look_around": 1.4},
			"night": {"sweep": 0.4, "look_around": 1.7},
		},
	},
	"npc_kafilah_name": {
		"id": "npc_kafilah_name",
		"mood_tag": "road_ready_driver",
		"clips": ["look_around", "tap_foot", "stretch", "wave", "point"],
		"weights": [2.8, 2.4, 2.0, 1.6, 1.6],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "point": 1.5},
			"afternoon": {"tap_foot": 1.6, "look_around": 1.5},
			"evening": {"wave": 1.4, "look_around": 1.5},
			"night": {"look_around": 1.8, "tap_foot": 1.4},
		},
	},
	"npc_merc": {
		"id": "npc_merc",
		"mood_tag": "rough_mercenary",
		"clips": ["angry_stomp", "stretch", "look_around", "point", "laugh", "shrug"],
		"weights": [2.0, 2.4, 2.6, 1.8, 1.6, 1.6],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "shrug": 1.4},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"laugh": 1.7, "angry_stomp": 1.4},
			"night": {"look_around": 1.8, "angry_stomp": 1.4},
		},
	},
	"npc_sardi": {
		"id": "npc_sardi",
		"mood_tag": "jolly_stablehand",
		"clips": ["sweep", "interact", "stretch", "laugh", "wave"],
		"weights": [3.0, 2.4, 2.0, 1.6, 1.6],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.7, "interact": 1.5},
			"afternoon": {"interact": 1.5, "stretch": 1.4},
			"evening": {"laugh": 1.6, "wave": 1.5},
			"night": {"sweep": 0.4, "stretch": 1.5},
		},
	},
	"npc_lestari": {
		"id": "npc_lestari",
		"mood_tag": "poised_mentor",
		"clips": ["talk", "think", "nod", "point", "bow", "clap"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.4, 1.2],
		"interval": Vector2(4.4, 8.6),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"talk": 1.6, "point": 1.5},
			"afternoon": {"think": 1.5, "clap": 1.5},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"think": 1.8, "bow": 1.3},
		},
	},

	# --- 30 Node NPC Bernama Eksak dari 24 Peta (.tscn) ---
	"Lina": {
		"id": "Lina",
		"mood_tag": "cheerful_village_friend",
		"clips": ["wave", "laugh", "clap", "dance", "interact", "nod"],
		"weights": [2.6, 2.4, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(3.4, 6.8),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "interact": 1.5},
			"afternoon": {"laugh": 1.5, "clap": 1.5},
			"evening": {"dance": 1.6, "laugh": 1.5},
			"night": {"dance": 0.4, "nod": 1.5, "wave": 1.3},
		},
	},
	"PakDarto": {
		"id": "PakDarto",
		"mood_tag": "hardworking_village_farmer",
		"clips": ["farm_hoe", "stretch", "scratch_head", "wave", "sit_idle"],
		"weights": [3.4, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(4.2, 8.5),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "stretch": 1.3},
			"afternoon": {"farm_hoe": 1.5, "scratch_head": 1.4},
			"evening": {"sit_idle": 1.8, "stretch": 1.5, "farm_hoe": 0.4},
			"night": {"farm_hoe": 0.2, "sit_idle": 1.9},
		},
	},
	"BuSari": {
		"id": "BuSari",
		"mood_tag": "friendly_village_apothecary",
		"clips": ["interact", "wave", "talk", "sweep", "nod", "use_item"],
		"weights": [2.6, 2.2, 2.2, 1.6, 1.4, 1.4],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.6, "wave": 1.5},
			"afternoon": {"talk": 1.6, "interact": 1.5},
			"evening": {"use_item": 1.5, "nod": 1.4},
			"night": {"sweep": 0.4, "use_item": 1.4},
		},
	},
	"PakBesi": {
		"id": "PakBesi",
		"mood_tag": "stalwart_village_smith",
		"clips": ["hammer", "stretch", "nod", "interact", "laugh"],
		"weights": [3.6, 2.0, 1.6, 1.6, 1.2],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.8, "stretch": 1.3},
			"afternoon": {"hammer": 1.7, "interact": 1.4},
			"evening": {"stretch": 1.8, "laugh": 1.5, "hammer": 0.6},
			"night": {"hammer": 0.2, "stretch": 1.5, "nod": 1.5},
		},
	},
	"PemburuRaka": {
		"id": "PemburuRaka",
		"mood_tag": "keen_forest_tracker",
		"clips": ["look_around", "stretch", "think", "point", "interact"],
		"weights": [3.2, 2.0, 2.0, 1.6, 1.4],
		"interval": Vector2(4.2, 8.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"interact": 1.5, "point": 1.5},
			"evening": {"look_around": 1.6, "think": 1.4},
			"night": {"look_around": 1.9, "think": 1.5},
		},
	},
	"Sambo": {
		"id": "Sambo",
		"mood_tag": "laidback_camp_joker",
		"clips": ["laugh", "stretch", "shrug", "scratch_head", "wave", "dance"],
		"weights": [2.4, 2.0, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(3.6, 7.2),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "scratch_head": 1.4},
			"afternoon": {"shrug": 1.5, "laugh": 1.5},
			"evening": {"dance": 1.8, "laugh": 1.6},
			"night": {"dance": 0.5, "stretch": 1.4},
		},
	},
	"PertapaSura": {
		"id": "PertapaSura",
		"mood_tag": "solitary_swamp_mystic",
		"clips": ["pray", "think", "sit_idle", "nod", "sad"],
		"weights": [3.0, 2.6, 2.2, 1.2, 1.2],
		"interval": Vector2(5.5, 11.0),
		"loop_dur": Vector2(4.0, 7.0),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.7, "think": 1.4},
			"afternoon": {"sit_idle": 1.5, "think": 1.5},
			"evening": {"sad": 1.4, "pray": 1.5},
			"night": {"pray": 1.9, "sit_idle": 1.6},
		},
	},
	"NenekRatih": {
		"id": "NenekRatih",
		"mood_tag": "kind_lake_grandmother",
		"clips": ["sit_idle", "pray", "nod", "wave", "think", "talk"],
		"weights": [2.8, 2.2, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(5.2, 10.0),
		"loop_dur": Vector2(3.8, 6.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.6, "wave": 1.5},
			"afternoon": {"talk": 1.5, "sit_idle": 1.4},
			"evening": {"sit_idle": 1.6, "nod": 1.4},
			"night": {"pray": 1.8, "sit_idle": 1.7},
		},
	},
	"PenjagaNila": {
		"id": "PenjagaNila",
		"mood_tag": "vigilant_frost_warden",
		"clips": ["look_around", "point", "nod", "stretch", "tap_foot"],
		"weights": [3.2, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "look_around": 1.5},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"tap_foot": 1.5, "look_around": 1.6},
			"night": {"look_around": 2.0, "tap_foot": 1.4},
		},
	},
	"KaptenBratasena": {
		"id": "KaptenBratasena",
		"mood_tag": "disciplined_garrison_captain",
		"clips": ["look_around", "point", "think", "nod", "stretch", "angry_stomp"],
		"weights": [3.2, 2.5, 2.2, 1.8, 1.4, 1.1],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"point": 1.6, "stretch": 1.4},
			"afternoon": {"look_around": 1.5, "think": 1.5},
			"evening": {"think": 1.6, "look_around": 1.5},
			"night": {"look_around": 2.0, "angry_stomp": 1.3},
		},
	},
	"PrajuritAnggara": {
		"id": "PrajuritAnggara",
		"mood_tag": "spirited_young_soldier",
		"clips": ["stretch", "look_around", "nod", "cheer", "tap_foot", "scratch_head"],
		"weights": [2.8, 2.6, 2.0, 1.8, 1.6, 1.3],
		"interval": Vector2(3.4, 7.0),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.8, "cheer": 1.5},
			"afternoon": {"look_around": 1.6, "nod": 1.4},
			"evening": {"tap_foot": 1.5, "scratch_head": 1.4},
			"night": {"look_around": 1.9, "tap_foot": 1.5},
		},
	},
	"PemanahRaka": {
		"id": "PemanahRaka",
		"mood_tag": "focused_garrison_marksman",
		"clips": ["look_around", "stretch", "point", "nod", "think"],
		"weights": [3.2, 2.2, 2.0, 1.6, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.4},
			"afternoon": {"point": 1.6, "look_around": 1.5},
			"evening": {"think": 1.5, "look_around": 1.5},
			"night": {"look_around": 1.9, "think": 1.4},
		},
	},
	"PandaiBesiKota": {
		"id": "PandaiBesiKota",
		"mood_tag": "master_city_blacksmith",
		"clips": ["hammer", "interact", "think", "stretch", "nod", "scratch_head"],
		"weights": [3.6, 2.2, 1.8, 1.8, 1.4, 1.2],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(3.4, 6.2),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.8, "stretch": 1.3},
			"afternoon": {"hammer": 1.7, "interact": 1.5},
			"evening": {"think": 1.6, "stretch": 1.6, "hammer": 0.6},
			"night": {"hammer": 0.25, "think": 1.7, "nod": 1.4},
		},
	},
	"JuruLelangBastian": {
		"id": "JuruLelangBastian",
		"mood_tag": "theatrical_auctioneer",
		"clips": ["talk", "clap", "point", "laugh", "look_around", "tap_foot"],
		"weights": [3.2, 2.6, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(3.0, 6.4),
		"loop_dur": Vector2(2.4, 4.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"clap": 1.6, "point": 1.5},
			"afternoon": {"talk": 1.8, "clap": 1.6, "point": 1.5},
			"evening": {"laugh": 1.6, "talk": 1.4},
			"night": {"look_around": 1.8, "tap_foot": 1.5, "clap": 0.4},
		},
	},
	"GuruTuaAkademi": {
		"id": "GuruTuaAkademi",
		"mood_tag": "venerable_academy_sage",
		"clips": ["think", "pray", "talk", "nod", "bow", "laugh"],
		"weights": [3.4, 2.2, 2.0, 1.8, 1.4, 1.2],
		"interval": Vector2(5.2, 10.2),
		"loop_dur": Vector2(3.8, 6.6),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.6, "talk": 1.5},
			"afternoon": {"talk": 1.6, "nod": 1.4},
			"evening": {"pray": 1.5, "think": 1.6},
			"night": {"pray": 1.9, "think": 1.8},
		},
	},
	"GuruLestari": {
		"id": "GuruLestari",
		"mood_tag": "poised_martial_mentor",
		"clips": ["talk", "think", "nod", "point", "bow", "clap"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.4, 1.2],
		"interval": Vector2(4.4, 8.6),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"talk": 1.6, "point": 1.5},
			"afternoon": {"think": 1.5, "clap": 1.5},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"think": 1.8, "bow": 1.3},
		},
	},
	"PengawasGelanggang": {
		"id": "PengawasGelanggang",
		"mood_tag": "boisterous_arena_master",
		"clips": ["cheer", "point", "laugh", "clap", "stretch", "angry_stomp"],
		"weights": [2.8, 2.4, 2.2, 2.0, 1.8, 1.4],
		"interval": Vector2(3.2, 6.8),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "cheer",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "point": 1.5},
			"afternoon": {"cheer": 1.7, "clap": 1.6},
			"evening": {"laugh": 1.8, "cheer": 1.7},
			"night": {"angry_stomp": 1.5, "stretch": 1.4, "clap": 0.6},
		},
	},
	"PedagangMalam": {
		"id": "PedagangMalam",
		"mood_tag": "shady_alley_trader",
		"clips": ["look_around", "think", "shrug", "use_item", "nod"],
		"weights": [3.0, 2.4, 2.0, 1.6, 1.4],
		"interval": Vector2(4.4, 8.8),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "shrug": 1.4},
			"afternoon": {"look_around": 1.4, "shrug": 1.4},
			"evening": {"look_around": 1.7, "use_item": 1.5},
			"night": {"look_around": 2.0, "use_item": 1.7},
		},
	},
	"PakSardi": {
		"id": "PakSardi",
		"mood_tag": "jolly_garrison_stablehand",
		"clips": ["sweep", "interact", "stretch", "laugh", "wave"],
		"weights": [3.0, 2.4, 2.0, 1.6, 1.6],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.7, "interact": 1.5},
			"afternoon": {"interact": 1.5, "stretch": 1.4},
			"evening": {"laugh": 1.6, "wave": 1.5},
			"night": {"sweep": 0.4, "stretch": 1.5},
		},
	},
	"PerekrutBayaran": {
		"id": "PerekrutBayaran",
		"mood_tag": "rough_mercenary_recruiter",
		"clips": ["angry_stomp", "stretch", "look_around", "point", "laugh", "shrug"],
		"weights": [2.0, 2.4, 2.6, 1.8, 1.6, 1.6],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "shrug": 1.4},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"laugh": 1.7, "angry_stomp": 1.4},
			"night": {"look_around": 1.8, "angry_stomp": 1.4},
		},
	},
	"BudiKurir": {
		"id": "BudiKurir",
		"mood_tag": "energetic_express_courier",
		"clips": ["tap_foot", "stretch", "scratch_head", "look_around", "wave", "interact"],
		"weights": [2.8, 2.4, 2.2, 2.0, 1.8, 1.6],
		"interval": Vector2(2.8, 5.8),
		"loop_dur": Vector2(2.2, 4.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "wave": 1.5},
			"afternoon": {"tap_foot": 1.7, "interact": 1.5},
			"evening": {"scratch_head": 1.6, "stretch": 1.5},
			"night": {"look_around": 1.8, "tap_foot": 1.6},
		},
	},
	"PetugasDewan": {
		"id": "PetugasDewan",
		"mood_tag": "orderly_council_officer",
		"clips": ["interact", "think", "nod", "bow", "look_around", "talk"],
		"weights": [2.8, 2.4, 2.2, 1.8, 1.6, 1.6],
		"interval": Vector2(4.4, 8.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "bow": 1.4},
			"afternoon": {"talk": 1.6, "interact": 1.5},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"look_around": 1.7, "think": 1.6},
		},
	},
	"PakGun": {
		"id": "PakGun",
		"mood_tag": "tidy_lake_caretaker",
		"clips": ["sweep", "stretch", "wave", "nod", "look_around"],
		"weights": [3.4, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.8, "wave": 1.4},
			"afternoon": {"sweep": 1.5, "stretch": 1.5},
			"evening": {"stretch": 1.6, "look_around": 1.4},
			"night": {"sweep": 0.4, "look_around": 1.7},
		},
	},
	"PakJoko": {
		"id": "PakJoko",
		"mood_tag": "jovial_meadow_farmer",
		"clips": ["farm_hoe", "stretch", "wave", "laugh", "look_around"],
		"weights": [3.2, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "wave": 1.4},
			"afternoon": {"farm_hoe": 1.5, "stretch": 1.5},
			"evening": {"laugh": 1.6, "wave": 1.5, "farm_hoe": 0.5},
			"night": {"farm_hoe": 0.2, "look_around": 1.6},
		},
	},
	"Wati": {
		"id": "Wati",
		"mood_tag": "gentle_meadow_gardener",
		"clips": ["farm_hoe", "sweep", "interact", "wave", "stretch"],
		"weights": [3.0, 2.2, 2.0, 1.8, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe", "sweep": "broom"},
		"time_bias": {
			"morning": {"farm_hoe": 1.7, "sweep": 1.5},
			"afternoon": {"interact": 1.6, "farm_hoe": 1.4},
			"evening": {"wave": 1.6, "stretch": 1.5, "farm_hoe": 0.5},
			"night": {"farm_hoe": 0.2, "sweep": 0.4, "wave": 1.4},
		},
	},
	"Darma": {
		"id": "Darma",
		"mood_tag": "handy_meadow_carpenter",
		"clips": ["hammer", "point", "look_around", "stretch", "laugh", "nod"],
		"weights": [3.2, 2.2, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.4},
			"afternoon": {"hammer": 1.5, "point": 1.5},
			"evening": {"laugh": 1.6, "look_around": 1.4, "hammer": 0.5},
			"night": {"hammer": 0.25, "look_around": 1.8, "nod": 1.4},
		},
	},
	"PedagangBayu": {
		"id": "PedagangBayu",
		"mood_tag": "affable_caravan_trader",
		"clips": ["interact", "wave", "talk", "use_item", "stretch", "sweep"],
		"weights": [2.8, 2.4, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.6, "wave": 1.5},
			"afternoon": {"talk": 1.6, "interact": 1.6},
			"evening": {"use_item": 1.6, "stretch": 1.5},
			"night": {"sweep": 0.3, "stretch": 1.5, "use_item": 1.4},
		},
	},
	"PakTeguh": {
		"id": "PakTeguh",
		"mood_tag": "steadfast_river_builder",
		"clips": ["hammer", "stretch", "nod", "look_around", "tap_foot"],
		"weights": [3.0, 2.2, 1.8, 1.6, 1.2],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.4},
			"afternoon": {"hammer": 1.5, "look_around": 1.3},
			"evening": {"stretch": 1.6, "nod": 1.4, "hammer": 0.6},
			"night": {"hammer": 0.3, "look_around": 1.6},
		},
	},
	"KusirKafilah": {
		"id": "KusirKafilah",
		"mood_tag": "road_ready_caravan_driver",
		"clips": ["look_around", "tap_foot", "stretch", "wave", "point"],
		"weights": [2.8, 2.4, 2.0, 1.6, 1.6],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "point": 1.5},
			"afternoon": {"tap_foot": 1.6, "look_around": 1.5},
			"evening": {"wave": 1.4, "look_around": 1.5},
			"night": {"look_around": 1.8, "tap_foot": 1.4},
		},
	},
	"PendetaElian": {
		"id": "PendetaElian",
		"mood_tag": "serene_temple_priest",
		"clips": ["pray", "bow", "think", "nod", "talk", "sad"],
		"weights": [3.6, 2.2, 2.2, 1.6, 1.4, 1.0],
		"interval": Vector2(5.4, 10.6),
		"loop_dur": Vector2(4.0, 7.2),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.8, "bow": 1.4},
			"afternoon": {"talk": 1.5, "think": 1.5},
			"evening": {"pray": 1.7, "sad": 1.4},
			"night": {"pray": 2.0, "think": 1.6},
		},
	},

	# --- 8 Node NPC Bernama Interior & Pasar Kota ---
	"PedagangKota": {
		"id": "PedagangKota",
		"mood_tag": "lively_market_hawker",
		"clips": ["talk", "wave", "clap", "point", "tap_foot", "interact"],
		"weights": [3.0, 2.4, 2.0, 1.8, 1.4, 1.6],
		"interval": Vector2(3.2, 6.8),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "clap": 1.5},
			"afternoon": {"talk": 1.7, "point": 1.5},
			"evening": {"interact": 1.5, "tap_foot": 1.4},
			"night": {"tap_foot": 1.6, "clap": 0.5},
		},
	},
	"SersanBima": {
		"id": "SersanBima",
		"mood_tag": "meticulous_quartermaster",
		"clips": ["interact", "point", "think", "nod", "look_around", "tap_foot"],
		"weights": [2.8, 2.4, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "point": 1.5},
			"afternoon": {"think": 1.5, "interact": 1.5},
			"evening": {"tap_foot": 1.5, "nod": 1.4},
			"night": {"look_around": 1.8, "think": 1.5},
		},
	},
	"PerawatSari": {
		"id": "PerawatSari",
		"mood_tag": "caring_clinic_healer",
		"clips": ["use_item", "interact", "wave", "nod", "think", "bow"],
		"weights": [2.8, 2.6, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"use_item": 1.6, "wave": 1.5},
			"afternoon": {"interact": 1.6, "use_item": 1.5},
			"evening": {"think": 1.5, "nod": 1.5},
			"night": {"think": 1.7, "bow": 1.4},
		},
	},
	"JuruTulisDewan": {
		"id": "JuruTulisDewan",
		"mood_tag": "diligent_council_scribe",
		"clips": ["interact", "think", "scratch_head", "nod", "bow", "sit_idle"],
		"weights": [2.8, 2.6, 2.0, 1.6, 1.4, 1.6],
		"interval": Vector2(4.4, 8.8),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "think": 1.5},
			"afternoon": {"scratch_head": 1.5, "interact": 1.5},
			"evening": {"sit_idle": 1.6, "think": 1.5},
			"night": {"sit_idle": 1.8, "think": 1.6},
		},
	},
	"PendetaKatedral": {
		"id": "PendetaKatedral",
		"mood_tag": "solemn_cathedral_bishop",
		"clips": ["pray", "bow", "think", "talk", "nod"],
		"weights": [3.4, 2.4, 2.2, 1.8, 1.6],
		"interval": Vector2(5.4, 10.6),
		"loop_dur": Vector2(4.0, 7.0),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.8, "bow": 1.5},
			"afternoon": {"talk": 1.6, "think": 1.5},
			"evening": {"pray": 1.7, "nod": 1.4},
			"night": {"pray": 2.0, "think": 1.6},
		},
	},
	"BuLaras": {
		"id": "BuLaras",
		"mood_tag": "warm_city_innkeeper",
		"clips": ["sweep", "wave", "talk", "laugh", "interact"],
		"weights": [2.8, 2.4, 2.2, 1.8, 1.6],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.7, "wave": 1.5},
			"afternoon": {"interact": 1.5, "talk": 1.5},
			"evening": {"laugh": 1.7, "talk": 1.6},
			"night": {"sweep": 0.4, "laugh": 1.4},
		},
	},
	"Arsiparis": {
		"id": "Arsiparis",
		"mood_tag": "absorbed_academy_archivist",
		"clips": ["think", "interact", "scratch_head", "nod", "sit_idle", "bow"],
		"weights": [3.2, 2.6, 1.8, 1.6, 1.8, 1.2],
		"interval": Vector2(5.0, 9.8),
		"loop_dur": Vector2(3.6, 6.4),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "think": 1.5},
			"afternoon": {"think": 1.6, "scratch_head": 1.4},
			"evening": {"sit_idle": 1.6, "think": 1.5},
			"night": {"sit_idle": 1.8, "think": 1.7},
		},
	},
	"BuWulan": {
		"id": "BuWulan",
		"mood_tag": "gentle_village_mother",
		"clips": ["sweep", "interact", "wave", "laugh", "nod"],
		"weights": [2.8, 2.4, 2.2, 1.6, 1.6],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.7, "wave": 1.4},
			"afternoon": {"interact": 1.6, "laugh": 1.4},
			"evening": {"nod": 1.5, "laugh": 1.5},
			"night": {"sweep": 0.3, "nod": 1.6},
		},
	},
	# --- 14 Tokoh Bernama Dinamis, Kedai, & Komuter ---
	"Mila": {
		"id": "Mila",
		"mood_tag": "playful_child",
		"clips": ["wave", "cheer", "dance", "laugh", "look_around", "clap"],
		"weights": [2.6, 2.4, 2.0, 2.0, 1.8, 1.5],
		"interval": Vector2(3.0, 6.2),
		"loop_dur": Vector2(2.4, 4.2),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "cheer": 1.6},
			"afternoon": {"dance": 1.6, "laugh": 1.5},
			"evening": {"clap": 1.5, "wave": 1.4},
			"night": {"dance": 0.3, "look_around": 1.5, "wave": 1.3},
		},
	},
	"PakKarta": {
		"id": "PakKarta",
		"mood_tag": "warm_village_regular",
		"clips": ["talk", "laugh", "nod", "stretch", "sit_idle", "look_around"],
		"weights": [2.8, 2.2, 2.0, 1.6, 1.8, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.4},
			"afternoon": {"talk": 1.6, "nod": 1.4},
			"evening": {"sit_idle": 1.7, "laugh": 1.6},
			"night": {"sit_idle": 1.8, "talk": 1.4},
		},
	},
	"PakTarma": {
		"id": "PakTarma",
		"mood_tag": "hearty_woodsman",
		"clips": ["hammer", "stretch", "laugh", "nod", "look_around", "scratch_head"],
		"weights": [3.0, 2.2, 1.8, 1.6, 1.5, 1.2],
		"interval": Vector2(4.2, 8.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.5},
			"afternoon": {"hammer": 1.5, "look_around": 1.4},
			"evening": {"laugh": 1.8, "stretch": 1.5, "hammer": 0.4},
			"night": {"hammer": 0.2, "laugh": 1.5, "nod": 1.4},
		},
	},
	"MbakAyu": {
		"id": "MbakAyu",
		"mood_tag": "sociable_villager",
		"clips": ["talk", "wave", "laugh", "clap", "interact", "nod"],
		"weights": [2.8, 2.4, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(3.6, 7.2),
		"loop_dur": Vector2(2.8, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "interact": 1.5},
			"afternoon": {"talk": 1.6, "clap": 1.4},
			"evening": {"laugh": 1.7, "talk": 1.5},
			"night": {"laugh": 1.3, "nod": 1.5},
		},
	},
	"Sekar": {
		"id": "Sekar",
		"mood_tag": "gentle_villager",
		"clips": ["interact", "think", "wave", "nod", "sweep", "laugh"],
		"weights": [2.6, 2.2, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.6, "interact": 1.5},
			"afternoon": {"think": 1.5, "wave": 1.4},
			"evening": {"laugh": 1.6, "nod": 1.4, "sweep": 0.4},
			"night": {"sweep": 0.2, "think": 1.6},
		},
	},
	"BuLastri": {
		"id": "BuLastri",
		"mood_tag": "devoted_gardener",
		"clips": ["farm_hoe", "sweep", "interact", "stretch", "wave"],
		"weights": [3.2, 2.2, 2.0, 1.6, 1.6],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe", "sweep": "broom"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "sweep": 1.4},
			"afternoon": {"interact": 1.6, "farm_hoe": 1.4},
			"evening": {"stretch": 1.6, "wave": 1.5, "farm_hoe": 0.4},
			"night": {"farm_hoe": 0.2, "sweep": 0.3, "wave": 1.4},
		},
	},
	"KakekWiryo": {
		"id": "KakekWiryo",
		"mood_tag": "storytelling_grandpa",
		"clips": ["sit_idle", "think", "talk", "nod", "laugh", "look_around"],
		"weights": [3.0, 2.4, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(5.2, 10.2),
		"loop_dur": Vector2(3.8, 6.6),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "nod": 1.4},
			"afternoon": {"sit_idle": 1.6, "talk": 1.5},
			"evening": {"talk": 1.6, "laugh": 1.5},
			"night": {"sit_idle": 1.9, "think": 1.6},
		},
	},
	"MusafirKelana": {
		"id": "MusafirKelana",
		"mood_tag": "roaming_peddler",
		"clips": ["look_around", "talk", "point", "stretch", "wave", "use_item"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"talk": 1.6, "point": 1.5},
			"evening": {"use_item": 1.6, "wave": 1.4},
			"night": {"look_around": 1.8, "use_item": 1.4},
		},
	},
	"Penjaga": {
		"id": "Penjaga",
		"mood_tag": "steadfast_village_guard",
		"clips": ["look_around", "nod", "stretch", "point", "tap_foot"],
		"weights": [3.4, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "look_around": 1.5},
			"afternoon": {"point": 1.5, "nod": 1.4},
			"evening": {"look_around": 1.7, "tap_foot": 1.4},
			"night": {"look_around": 2.0, "tap_foot": 1.4},
		},
	},
	"KomuterPelajarNadia": {
		"id": "KomuterPelajarNadia",
		"mood_tag": "curious_student_commuter",
		"clips": ["think", "look_around", "interact", "wave", "nod", "scratch_head"],
		"weights": [2.8, 2.4, 2.0, 1.8, 1.4, 1.4],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.6, "wave": 1.5},
			"afternoon": {"interact": 1.6, "look_around": 1.5},
			"evening": {"think": 1.6, "scratch_head": 1.4},
			"night": {"think": 1.8, "nod": 1.4},
		},
	},
	"KomuterKurirBima": {
		"id": "KomuterKurirBima",
		"mood_tag": "swift_district_courier",
		"clips": ["tap_foot", "look_around", "stretch", "point", "wave"],
		"weights": [3.0, 2.6, 2.2, 1.8, 1.6],
		"interval": Vector2(3.0, 6.2),
		"loop_dur": Vector2(2.4, 4.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "look_around": 1.5},
			"afternoon": {"tap_foot": 1.7, "point": 1.5},
			"evening": {"tap_foot": 1.5, "wave": 1.4},
			"night": {"look_around": 1.8, "stretch": 1.4},
		},
	},
	"KomuterPedagangSinta": {
		"id": "KomuterPedagangSinta",
		"mood_tag": "resourceful_spice_vendor",
		"clips": ["talk", "interact", "wave", "point", "stretch", "nod"],
		"weights": [2.8, 2.4, 2.2, 1.8, 1.5, 1.4],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "interact": 1.6},
			"afternoon": {"talk": 1.7, "point": 1.5},
			"evening": {"stretch": 1.6, "nod": 1.4},
			"night": {"stretch": 1.5, "nod": 1.5},
		},
	},
	"KomuterSarjanaReno": {
		"id": "KomuterSarjanaReno",
		"mood_tag": "methodical_archive_aide",
		"clips": ["think", "interact", "nod", "bow", "scratch_head"],
		"weights": [3.2, 2.4, 1.8, 1.5, 1.6],
		"interval": Vector2(4.4, 8.8),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "think": 1.5},
			"afternoon": {"think": 1.6, "scratch_head": 1.5},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"think": 1.9, "bow": 1.3},
		},
	},
	"KomuterPengelanaTaro": {
		"id": "KomuterPengelanaTaro",
		"mood_tag": "seasoned_caravan_scout",
		"clips": ["look_around", "stretch", "think", "shrug", "nod", "point"],
		"weights": [3.2, 2.2, 2.0, 1.6, 1.4, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"think": 1.6, "shrug": 1.4},
			"night": {"look_around": 1.9, "think": 1.5},
		},
	},
}

const PROFESSION_PROFILES: Dictionary = {
	"guard": {
		"id": "guard",
		"mood_tag": "vigilant_guard",
		"clips": ["look_around", "stretch", "nod", "point", "tap_foot"],
		"weights": [3.4, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(4.2, 8.5),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "look_around": 1.4},
			"afternoon": {"point": 1.4, "look_around": 1.5},
			"evening": {"look_around": 1.6, "tap_foot": 1.4},
			"night": {"look_around": 2.0, "tap_foot": 1.4},
		},
	},
	"scholar": {
		"id": "scholar",
		"mood_tag": "studious_scholar",
		"clips": ["think", "nod", "scratch_head", "talk", "interact"],
		"weights": [3.2, 2.0, 1.8, 1.6, 1.6],
		"interval": Vector2(4.6, 9.2),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "interact": 1.5},
			"afternoon": {"talk": 1.5, "scratch_head": 1.4},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"think": 1.8, "scratch_head": 1.3},
		},
	},
	"merchant": {
		"id": "merchant",
		"mood_tag": "busy_merchant",
		"clips": ["talk", "wave", "interact", "clap", "tap_foot"],
		"weights": [3.0, 2.4, 2.0, 1.6, 1.4],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"wave": 1.6, "interact": 1.5},
			"afternoon": {"talk": 1.6, "clap": 1.5},
			"evening": {"interact": 1.4, "tap_foot": 1.4},
			"night": {"tap_foot": 1.5, "clap": 0.5},
		},
	},
	"smith": {
		"id": "smith",
		"mood_tag": "focused_smith",
		"clips": ["hammer", "stretch", "interact", "scratch_head", "nod"],
		"weights": [3.4, 2.0, 1.8, 1.4, 1.2],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.4},
			"afternoon": {"hammer": 1.6, "interact": 1.4},
			"evening": {"stretch": 1.7, "hammer": 0.6},
			"night": {"hammer": 0.3, "nod": 1.5},
		},
	},
	"farmer": {
		"id": "farmer",
		"mood_tag": "rustic_farmer",
		"clips": ["farm_hoe", "stretch", "scratch_head", "wave", "sit_idle"],
		"weights": [3.2, 2.0, 1.6, 1.6, 1.4],
		"interval": Vector2(4.2, 8.6),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "wave",
		"work_tools": {"farm_hoe": "hoe"},
		"time_bias": {
			"morning": {"farm_hoe": 1.8, "wave": 1.4},
			"afternoon": {"farm_hoe": 1.5, "stretch": 1.4},
			"evening": {"sit_idle": 1.7, "stretch": 1.5, "farm_hoe": 0.4},
			"night": {"farm_hoe": 0.2, "sit_idle": 1.8},
		},
	},
	"fisher": {
		"id": "fisher",
		"mood_tag": "calm_fisher",
		"clips": ["sit_idle", "look_around", "stretch", "think", "wave"],
		"weights": [3.0, 2.4, 1.8, 1.6, 1.4],
		"interval": Vector2(4.8, 9.6),
		"loop_dur": Vector2(3.8, 6.6),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "stretch": 1.4},
			"afternoon": {"sit_idle": 1.6, "think": 1.3},
			"evening": {"wave": 1.5, "sit_idle": 1.4},
			"night": {"sit_idle": 1.8, "think": 1.5},
		},
	},
	"innkeeper": {
		"id": "innkeeper",
		"mood_tag": "hospitable_host",
		"clips": ["sweep", "wave", "talk", "laugh", "interact"],
		"weights": [2.8, 2.4, 2.2, 1.6, 1.6],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.0, 5.2),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.7, "wave": 1.5},
			"afternoon": {"interact": 1.5, "talk": 1.5},
			"evening": {"laugh": 1.6, "talk": 1.5},
			"night": {"sweep": 0.5, "talk": 1.3},
		},
	},
	"noble": {
		"id": "noble",
		"mood_tag": "dignified_noble",
		"clips": ["bow", "think", "nod", "talk", "tap_foot"],
		"weights": [2.2, 2.6, 2.0, 2.0, 1.4],
		"interval": Vector2(4.8, 9.4),
		"loop_dur": Vector2(3.2, 5.6),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"bow": 1.5, "think": 1.4},
			"afternoon": {"talk": 1.6, "nod": 1.4},
			"evening": {"think": 1.5, "tap_foot": 1.4},
			"night": {"think": 1.7, "tap_foot": 1.3},
		},
	},
	"hunter": {
		"id": "hunter",
		"mood_tag": "alert_hunter",
		"clips": ["look_around", "stretch", "think", "point", "shrug"],
		"weights": [3.2, 2.2, 2.0, 1.6, 1.2],
		"interval": Vector2(4.2, 8.4),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"point": 1.5, "look_around": 1.5},
			"evening": {"think": 1.5, "look_around": 1.6},
			"night": {"look_around": 2.0, "think": 1.5},
		},
	},
	"sweeper": {
		"id": "sweeper",
		"mood_tag": "diligent_sweeper",
		"clips": ["sweep", "stretch", "wave", "look_around", "nod"],
		"weights": [3.6, 2.0, 1.8, 1.4, 1.2],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.2, 5.8),
		"greet_clip": "wave",
		"work_tools": {"sweep": "broom"},
		"time_bias": {
			"morning": {"sweep": 1.8, "wave": 1.4},
			"afternoon": {"sweep": 1.5, "stretch": 1.4},
			"evening": {"stretch": 1.6, "wave": 1.3, "sweep": 0.7},
			"night": {"sweep": 0.3, "look_around": 1.6},
		},
	},
	"pilgrim": {
		"id": "pilgrim",
		"mood_tag": "devout_pilgrim",
		"clips": ["pray", "bow", "think", "nod", "look_around"],
		"weights": [3.6, 2.2, 2.2, 1.4, 1.2],
		"interval": Vector2(4.8, 9.6),
		"loop_dur": Vector2(3.8, 6.8),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"pray": 1.8, "bow": 1.5},
			"afternoon": {"think": 1.5, "pray": 1.4},
			"evening": {"pray": 1.7, "nod": 1.3},
			"night": {"pray": 2.0, "think": 1.6},
		},
	},
	"nurse": {
		"id": "nurse",
		"mood_tag": "attentive_nurse",
		"clips": ["interact", "wave", "think", "nod", "look_around"],
		"weights": [2.8, 2.2, 2.2, 1.8, 1.4],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"interact": 1.6, "wave": 1.5},
			"afternoon": {"interact": 1.6, "think": 1.4},
			"evening": {"think": 1.5, "nod": 1.5},
			"night": {"think": 1.7, "look_around": 1.4},
		},
	},
	"miner_worker": {
		"id": "miner_worker",
		"mood_tag": "hardworking_laborer",
		"clips": ["hammer", "stretch", "scratch_head", "look_around", "nod"],
		"weights": [3.6, 2.2, 1.8, 1.4, 1.2],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(3.0, 5.6),
		"greet_clip": "nod",
		"work_tools": {"hammer": "hammer"},
		"time_bias": {
			"morning": {"hammer": 1.7, "stretch": 1.4},
			"afternoon": {"hammer": 1.6, "scratch_head": 1.4},
			"evening": {"stretch": 1.7, "hammer": 0.6},
			"night": {"hammer": 0.3, "look_around": 1.6},
		},
	},
	"courier_driver": {
		"id": "courier_driver",
		"mood_tag": "brisk_courier",
		"clips": ["tap_foot", "look_around", "stretch", "point", "wave"],
		"weights": [3.0, 2.6, 2.0, 1.8, 1.4],
		"interval": Vector2(3.4, 6.8),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.5},
			"afternoon": {"tap_foot": 1.6, "point": 1.5},
			"evening": {"tap_foot": 1.5, "look_around": 1.5},
			"night": {"look_around": 1.7, "stretch": 1.4},
		},
	},
	"shopper": {
		"id": "shopper",
		"mood_tag": "curious_shopper",
		"clips": ["look_around", "point", "think", "talk", "nod"],
		"weights": [3.0, 2.2, 2.2, 2.0, 1.4],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.6, "point": 1.5},
			"afternoon": {"talk": 1.6, "point": 1.5},
			"evening": {"think": 1.5, "talk": 1.4},
			"night": {"look_around": 1.6, "think": 1.5},
		},
	},
	"drill_guard": {
		"id": "drill_guard",
		"mood_tag": "drilling_soldier",
		"clips": ["angry_stomp", "stretch", "look_around", "point", "nod"],
		"weights": [3.0, 2.6, 2.2, 2.0, 1.2],
		"interval": Vector2(3.2, 6.6),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "angry_stomp": 1.5},
			"afternoon": {"angry_stomp": 1.7, "point": 1.5},
			"evening": {"stretch": 1.6, "look_around": 1.5},
			"night": {"look_around": 1.8, "nod": 1.4},
		},
	},
	"scholar_studious": {
		"id": "scholar_studious",
		"mood_tag": "studious_scholar",
		"clips": ["think", "interact", "nod", "scratch_head", "bow"],
		"weights": [3.4, 2.2, 1.8, 1.6, 1.2],
		"interval": Vector2(4.6, 9.2),
		"loop_dur": Vector2(3.4, 6.0),
		"greet_clip": "bow",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.6, "interact": 1.5},
			"afternoon": {"interact": 1.5, "scratch_head": 1.4},
			"evening": {"think": 1.6, "nod": 1.4},
			"night": {"think": 1.9, "scratch_head": 1.4},
		},
	},
	"scholar_discuss": {
		"id": "scholar_discuss",
		"mood_tag": "lively_scholar",
		"clips": ["talk", "point", "nod", "laugh", "clap"],
		"weights": [3.2, 2.2, 2.0, 1.8, 1.4],
		"interval": Vector2(3.6, 7.4),
		"loop_dur": Vector2(2.8, 5.2),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"talk": 1.5, "point": 1.5},
			"afternoon": {"talk": 1.7, "laugh": 1.5},
			"evening": {"laugh": 1.6, "clap": 1.4},
			"night": {"nod": 1.5, "talk": 1.3},
		},
	},
	"scholar_drowsy": {
		"id": "scholar_drowsy",
		"mood_tag": "drowsy_scholar",
		"clips": ["stretch", "sit_idle", "scratch_head", "shrug", "look_around"],
		"weights": [2.8, 2.6, 2.2, 1.6, 1.6],
		"interval": Vector2(5.0, 9.8),
		"loop_dur": Vector2(3.6, 6.6),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.8, "scratch_head": 1.5},
			"afternoon": {"sit_idle": 1.6, "shrug": 1.4},
			"evening": {"sit_idle": 1.7, "stretch": 1.5},
			"night": {"sit_idle": 2.0, "stretch": 1.6},
		},
	},
	"guard_vigilant": {
		"id": "guard_vigilant",
		"mood_tag": "vigilant_guard",
		"clips": ["look_around", "point", "nod", "tap_foot", "think"],
		"weights": [3.6, 2.2, 1.8, 1.6, 1.4],
		"interval": Vector2(3.8, 7.6),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"look_around": 1.5, "point": 1.4},
			"afternoon": {"point": 1.5, "look_around": 1.6},
			"evening": {"look_around": 1.7, "tap_foot": 1.4},
			"night": {"look_around": 2.1, "think": 1.5},
		},
	},
	"guard_relaxed": {
		"id": "guard_relaxed",
		"mood_tag": "relaxed_guard",
		"clips": ["stretch", "look_around", "shrug", "scratch_head", "nod"],
		"weights": [2.8, 2.6, 1.8, 1.6, 1.6],
		"interval": Vector2(4.6, 9.0),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "look_around": 1.4},
			"afternoon": {"shrug": 1.5, "stretch": 1.4},
			"evening": {"look_around": 1.5, "scratch_head": 1.5},
			"night": {"look_around": 1.8, "stretch": 1.5},
		},
	},
	"citizen": {
		"id": "citizen",
		"mood_tag": "friendly_townsfolk",
		"clips": ["wave", "look_around", "talk", "laugh", "stretch", "scratch_head"],
		"weights": [2.4, 2.4, 2.0, 1.8, 1.6, 1.4],
		"interval": Vector2(4.0, 8.2),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "wave",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.5, "wave": 1.5},
			"afternoon": {"talk": 1.5, "look_around": 1.4},
			"evening": {"laugh": 1.6, "wave": 1.4},
			"night": {"look_around": 1.6, "scratch_head": 1.4},
		},
	},
}

const ENEMY_PROFILES: Dictionary = {
	"bandit": {
		"id": "bandit",
		"mood_tag": "restless_bandit",
		"clips": ["look_around", "shrug", "tap_foot", "scratch_head"],
		"weights": [3.2, 2.0, 2.2, 1.8],
		"interval": Vector2(3.5, 7.2),
		"loop_dur": Vector2(2.6, 4.8),
		"greet_clip": "point",
		"work_tools": {},
		"time_bias": {
			"morning": {"scratch_head": 1.4, "shrug": 1.3},
			"afternoon": {"tap_foot": 1.5, "look_around": 1.4},
			"evening": {"look_around": 1.6, "tap_foot": 1.4},
			"night": {"look_around": 1.9, "tap_foot": 1.3},
		},
	},
	"bandit_archer": {
		"id": "bandit_archer",
		"mood_tag": "watchful_archer",
		"clips": ["look_around", "stretch", "think"],
		"weights": [3.5, 2.2, 1.8],
		"interval": Vector2(4.0, 8.0),
		"loop_dur": Vector2(3.0, 5.4),
		"greet_clip": "point",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.6, "look_around": 1.4},
			"afternoon": {"look_around": 1.6, "think": 1.3},
			"evening": {"look_around": 1.7, "think": 1.4},
			"night": {"look_around": 2.0, "think": 1.5},
		},
	},
	"bandit_captain": {
		"id": "bandit_captain",
		"mood_tag": "impatient_captain",
		"clips": ["look_around", "point", "angry_stomp", "tap_foot"],
		"weights": [2.8, 2.4, 2.0, 2.2],
		"interval": Vector2(3.4, 7.0),
		"loop_dur": Vector2(2.6, 4.6),
		"greet_clip": "angry_stomp",
		"work_tools": {},
		"time_bias": {
			"morning": {"point": 1.5, "look_around": 1.4},
			"afternoon": {"tap_foot": 1.6, "point": 1.4},
			"evening": {"angry_stomp": 1.5, "look_around": 1.5},
			"night": {"look_around": 1.8, "angry_stomp": 1.5},
		},
	},
	"bandit_brute": {
		"id": "bandit_brute",
		"mood_tag": "hulking_brute",
		"clips": ["stretch", "angry_stomp", "look_around", "shrug"],
		"weights": [2.8, 2.4, 2.2, 1.8],
		"interval": Vector2(3.8, 7.8),
		"loop_dur": Vector2(2.8, 5.0),
		"greet_clip": "angry_stomp",
		"work_tools": {},
		"time_bias": {
			"morning": {"stretch": 1.7, "shrug": 1.3},
			"afternoon": {"angry_stomp": 1.5, "stretch": 1.4},
			"evening": {"look_around": 1.5, "angry_stomp": 1.5},
			"night": {"look_around": 1.7, "angry_stomp": 1.5},
		},
	},
	"boss_ronin": {
		"id": "boss_ronin",
		"mood_tag": "stoic_duelist",
		"clips": ["think", "look_around", "nod"],
		"weights": [3.2, 2.6, 1.6],
		"interval": Vector2(5.0, 9.8),
		"loop_dur": Vector2(3.6, 6.2),
		"greet_clip": "nod",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "nod": 1.3},
			"afternoon": {"look_around": 1.5, "think": 1.4},
			"evening": {"think": 1.6, "look_around": 1.5},
			"night": {"think": 1.8, "look_around": 1.6},
		},
	},
	"boss_morgath": {
		"id": "boss_morgath",
		"mood_tag": "ominous_archmage",
		"clips": ["think", "pray", "laugh"],
		"weights": [3.0, 2.6, 1.8],
		"interval": Vector2(4.8, 9.4),
		"loop_dur": Vector2(3.6, 6.4),
		"greet_clip": "laugh",
		"work_tools": {},
		"time_bias": {
			"morning": {"think": 1.5, "pray": 1.4},
			"afternoon": {"think": 1.6, "laugh": 1.3},
			"evening": {"pray": 1.6, "laugh": 1.5},
			"night": {"pray": 1.9, "laugh": 1.7},
		},
	},
}


static func is_valid_daily_clip(clip_name: String) -> bool:
	return VALID_DAILY_CLIPS.has(clip_name)


static func is_loop_clip(clip_name: String) -> bool:
	return LOOP_CLIPS.has(clip_name) or V2ActionMotion.LOOP_NAMES.has(clip_name)


static func clip_duration_sec(clip_name: String) -> float:
	if V2ActionMotion.DURATIONS.has(clip_name):
		var frame_durs: Array = V2ActionMotion.DURATIONS[clip_name]
		var total: float = 0.0
		for d_val: Variant in frame_durs:
			total += float(d_val)
		if total > 0.0:
			return total
	return 0.8


static func work_tool_for_clip(clip_name: String, profile: Dictionary = {}) -> String:
	if not profile.is_empty():
		var profile_tools: Variant = profile.get("work_tools", {})
		if profile_tools is Dictionary:
			var tools_dict: Dictionary = profile_tools
			if tools_dict.has(clip_name):
				return str(tools_dict[clip_name])
	if DEFAULT_WORK_TOOLS.has(clip_name):
		return str(DEFAULT_WORK_TOOLS[clip_name])
	return ""


static func profile_for_npc(
	node_name: String,
	name_key: String,
	profession_id: StringName = &""
) -> Dictionary:
	var clean_node: String = node_name.strip_edges()
	if not clean_node.is_empty():
		if NPC_PROFILES.has(clean_node):
			return NPC_PROFILES[clean_node]
		var stripped_node: String = _strip_trailing_digits(clean_node)
		if not stripped_node.is_empty() and NPC_PROFILES.has(stripped_node):
			return NPC_PROFILES[stripped_node]

	var clean_key: String = name_key.strip_edges()
	if not clean_key.is_empty():
		if NPC_PROFILES.has(clean_key):
			return NPC_PROFILES[clean_key]
		if NAME_KEY_PROFILE_ALIASES.has(clean_key):
			var mapped_npc: String = str(NAME_KEY_PROFILE_ALIASES[clean_key])
			if NPC_PROFILES.has(mapped_npc):
				return NPC_PROFILES[mapped_npc]

	var inferred: String = _infer_profession_from_text(clean_node, clean_key)
	if inferred == "drill_guard":
		return PROFESSION_PROFILES["drill_guard"]

	if not clean_key.is_empty() and NAME_KEY_PROFESSION_ALIASES.has(clean_key):
		var mapped_prof: String = _pick_profession_variant(
			str(NAME_KEY_PROFESSION_ALIASES[clean_key]),
			clean_node
		)
		if PROFESSION_PROFILES.has(mapped_prof):
			return PROFESSION_PROFILES[mapped_prof]

	var prof_str: String = String(profession_id).strip_edges().to_lower()
	if not prof_str.is_empty():
		var resolved_prof: String = ""
		if PROFESSION_PROFILES.has(prof_str):
			resolved_prof = prof_str
		elif PROFESSION_ALIASES.has(prof_str):
			resolved_prof = str(PROFESSION_ALIASES[prof_str])
		if not resolved_prof.is_empty():
			var variant_prof: String = _pick_profession_variant(resolved_prof, clean_node)
			if PROFESSION_PROFILES.has(variant_prof):
				return PROFESSION_PROFILES[variant_prof]

	var variant_inferred: String = _pick_profession_variant(inferred, clean_node)
	if PROFESSION_PROFILES.has(variant_inferred):
		return PROFESSION_PROFILES[variant_inferred]

	return PROFESSION_PROFILES["citizen"]


static func profile_for_enemy(
	enemy_id: StringName,
	skin_name: String = ""
) -> Dictionary:
	var id_lower: String = String(enemy_id).strip_edges().to_lower()
	if not id_lower.is_empty():
		if ENEMY_PROFILES.has(id_lower):
			return ENEMY_PROFILES[id_lower]
		if ENEMY_SKIN_ALIASES.has(id_lower):
			var mapped_from_id: String = str(ENEMY_SKIN_ALIASES[id_lower])
			if ENEMY_PROFILES.has(mapped_from_id):
				return ENEMY_PROFILES[mapped_from_id]

	var skin_lower: String = skin_name.strip_edges().to_lower()
	if not skin_lower.is_empty():
		if ENEMY_PROFILES.has(skin_lower):
			return ENEMY_PROFILES[skin_lower]
		if ENEMY_SKIN_ALIASES.has(skin_lower):
			var mapped_from_skin: String = str(ENEMY_SKIN_ALIASES[skin_lower])
			if ENEMY_PROFILES.has(mapped_from_skin):
				return ENEMY_PROFILES[mapped_from_skin]

	var combined: String = "%s %s" % [id_lower, skin_lower]
	if combined.contains("morgath"):
		return ENEMY_PROFILES["boss_morgath"]
	if combined.contains("ronin"):
		return ENEMY_PROFILES["boss_ronin"]
	if combined.contains("brute") or combined.contains("brawler") or combined.contains("hulking"):
		return ENEMY_PROFILES["bandit_brute"]
	if combined.contains("captain") or combined.contains("bandit2"):
		return ENEMY_PROFILES["bandit_captain"]
	if combined.contains("archer") or combined.contains("bow"):
		return ENEMY_PROFILES["bandit_archer"]

	return ENEMY_PROFILES["bandit"]


static func pick_next_idle_clip(
	profile: Dictionary,
	rng: RandomNumberGenerator,
	hour: float = 12.0,
	last_clip: String = ""
) -> Dictionary:
	var active_rng: RandomNumberGenerator = rng
	if active_rng == null:
		active_rng = RandomNumberGenerator.new()
		active_rng.randomize()

	var raw_clips: Array = profile.get("clips", [])
	var raw_weights: Array = profile.get("weights", [])
	var bucket: String = _time_bucket(hour)
	var time_bias: Dictionary = profile.get("time_bias", {})
	var bucket_bias: Dictionary = {}
	if time_bias.has(bucket) and time_bias[bucket] is Dictionary:
		bucket_bias = time_bias[bucket]

	var candidates: Array[String] = []
	var candidate_weights: Array[float] = []
	for i: int in range(raw_clips.size()):
		var clip_name: String = str(raw_clips[i])
		if not is_valid_daily_clip(clip_name):
			continue
		var base_w: float = 1.0
		if i < raw_weights.size():
			base_w = maxf(0.01, float(raw_weights[i]))
		var mult: float = maxf(0.05, float(bucket_bias.get(clip_name, 1.0)))
		candidates.append(clip_name)
		candidate_weights.append(base_w * mult)

	if candidates.is_empty():
		candidates.append("look_around")
		candidate_weights.append(1.0)

	var pool_clips: Array[String] = []
	var pool_weights: Array[float] = []
	if candidates.size() >= 2 and not last_clip.is_empty():
		for i: int in range(candidates.size()):
			if candidates[i] != last_clip:
				pool_clips.append(candidates[i])
				pool_weights.append(candidate_weights[i])
	if pool_clips.is_empty():
		pool_clips = candidates
		pool_weights = candidate_weights

	var total_weight: float = 0.0
	for w: float in pool_weights:
		total_weight += w

	var chosen_clip: String = pool_clips[0]
	if total_weight > 0.0:
		var roll: float = active_rng.randf() * total_weight
		var acc: float = 0.0
		for i: int in range(pool_clips.size()):
			acc += pool_weights[i]
			if roll <= acc:
				chosen_clip = pool_clips[i]
				break

	var loop_flag: bool = is_loop_clip(chosen_clip)
	var duration_sec: float = clip_duration_sec(chosen_clip)
	if loop_flag:
		var loop_range: Vector2 = profile.get("loop_dur", Vector2(2.6, 4.8))
		var min_dur: float = minf(loop_range.x, loop_range.y)
		var max_dur: float = maxf(loop_range.x, loop_range.y)
		duration_sec = maxf(duration_sec, active_rng.randf_range(min_dur, max_dur))

	return {
		"clip": chosen_clip,
		"duration": duration_sec,
		"is_loop": loop_flag,
		"work_tool": work_tool_for_clip(chosen_clip, profile),
		"mood_tag": str(profile.get("mood_tag", "neutral")),
	}


static func all_npc_profile_ids() -> PackedStringArray:
	var ids: PackedStringArray = PackedStringArray()
	for key_val: Variant in NPC_PROFILES.keys():
		ids.append(str(key_val))
	return ids


static func _time_bucket(hour: float) -> String:
	var h: float = fposmod(hour, 24.0)
	if h >= 5.0 and h < 11.0:
		return "morning"
	if h >= 11.0 and h < 17.0:
		return "afternoon"
	if h >= 17.0 and h < 21.0:
		return "evening"
	return "night"


static func _strip_trailing_digits(text: String) -> String:
	var end_idx: int = text.length()
	while end_idx > 0:
		var ch: String = text.substr(end_idx - 1, 1)
		if ch >= "0" and ch <= "9" or ch == "_":
			end_idx -= 1
		else:
			break
	return text.substr(0, end_idx)


static func _stable_name_hash(text: String) -> int:
	var h: int = 5381
	for i: int in range(text.length()):
		h = ((h * 33) + text.unicode_at(i)) & 0x7fffffff
	return h


static func _pick_profession_variant(base_prof: String, node_name: String) -> String:
	if node_name.is_empty():
		return base_prof
	if base_prof == "scholar":
		var idx: int = _stable_name_hash(node_name) % SCHOLAR_VARIANTS.size()
		return SCHOLAR_VARIANTS[idx]
	if base_prof == "guard":
		var idx: int = _stable_name_hash(node_name) % GUARD_VARIANTS.size()
		return GUARD_VARIANTS[idx]
	return base_prof


static func _infer_profession_from_text(node_name: String, name_key: String) -> String:
	var combined: String = ("%s %s" % [node_name, name_key]).to_lower()
	if combined.contains("latihan") or combined.contains("drill"):
		return "drill_guard"
	if combined.contains("sapu") or combined.contains("nyapu") or combined.contains("sweep"):
		return "sweeper"
	if combined.contains("peziarah") or combined.contains("ziarah"):
		return "pilgrim"
	if combined.contains("perawat"):
		return "nurse"
	if combined.contains("penambang") or combined.contains("tambang") or combined.contains("pekerja") or combined.contains("kayu"):
		return "miner_worker"
	if combined.contains("kusir") or combined.contains("kurir"):
		return "courier_driver"
	if combined.contains("pembeli"):
		return "shopper"
	if combined.contains("guard") or combined.contains("ksatria") or combined.contains("prajurit") or combined.contains("panglima") or combined.contains("kapten") or combined.contains("penjaga"):
		return "guard"
	if combined.contains("acad") or combined.contains("scholar") or combined.contains("guru") or combined.contains("rektor") or combined.contains("murid") or combined.contains("priest") or combined.contains("romo"):
		return "scholar"
	if combined.contains("smith") or combined.contains("besi") or combined.contains("perakit") or combined.contains("tempa"):
		return "smith"
	if combined.contains("merchant") or combined.contains("saudagar") or combined.contains("pedagang") or combined.contains("kios"):
		return "merchant"
	if combined.contains("farmer") or combined.contains("petani") or combined.contains("kebun") or combined.contains("giling"):
		return "farmer"
	if combined.contains("fisher") or combined.contains("nelayan") or combined.contains("ikan") or combined.contains("jala") or combined.contains("nahkoda"):
		return "fisher"
	if combined.contains("inn") or combined.contains("penginapan"):
		return "innkeeper"
	if combined.contains("bangsawan") or combined.contains("noble") or combined.contains("ratu") or combined.contains("pangeran") or combined.contains("dewan") or combined.contains("duta") or combined.contains("bendahara"):
		return "noble"
	if combined.contains("hunter") or combined.contains("pemburu") or combined.contains("pengintai") or combined.contains("archer") or combined.contains("merc"):
		return "hunter"
	return "citizen"

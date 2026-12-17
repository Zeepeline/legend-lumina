extends RefCounted
## Nama klip dibedakan per seri karena "rem" dan "regang" punya dua koreografi.
const DIR: String = "res://assets/rig_3d_v2/gerak/"
const Props = preload("res://assets/rig_3d_v2/gerak/properti.gd")
# Kolom atlas, durasi dalam detik.
const CLIPS: Dictionary = {
	"harian_napas": [20, 2.30], "harian_tengok": [28, 2.18],
	"harian_regang": [30, 2.18], "harian_garuk": [24, 1.70],
	"harian_mulai": [10, .40], "harian_jalan": [16, .80], "harian_pacu": [10, .34],
	"harian_lari": [20, 8.0 / 14.0], "harian_rem": [10, .34], "harian_henti": [12, .4],
	"kerja_tebang": [24, 1.42], "kerja_tambang": [26, 1.54], "kerja_bicara": [40, 3.25],
	"kerja_pancing": [54, 4.38], "kerja_siram": [34, 2.20], "kerja_ambil": [30, 1.78],
	"kerja2_cangkul": [28, 1.63], "kerja2_tanam": [36, 2.44], "kerja2_panen": [32, 1.99],
	"kerja2_masak": [44, 3.02], "kerja2_makan": [36, 2.38], "kerja2_minum": [32, 2.16],
	"kerja2_buka": [36, 2.55], "kerja2_bawa": [60, 3.69],
	"jelajah_rem": [32, 1.32], "jelajah_putar": [40, 1.54], "jelajah_pagar": [40, 1.47],
	"jelajah_tepi": [44, 2.08], "jelajah_senyap": [32, 1.85], "jelajah_darat": [32, 1.41],
	"jelajah_titi": [44, 2.58], "jelajah_dinding": [40, 1.75],
	"santai_bangku": [48, 4.30], "santai_sila": [32, 4.50], "santai_dermaga": [40, 3.80],
	"santai_baca": [44, 3.60], "santai_hangat": [40, 4.20], "santai_suling": [40, 4.20],
	"santai_regang": [40, 3.80], "santai_rebah": [40, 5.40],
}

static func duration(id: String) -> float:
	return float(CLIPS[id][1])

static func count(id: String) -> int:
	return int(CLIPS[id][0])

static func offset_y(id: String) -> float:
	# Titik tanah (28,47), (32,50) atau (32,51). Sama dengan koreksi -1 px V2.
	return -19.0 if id.begins_with("santai_") else -20.0

static func looped(id: String) -> bool:
	return id.begins_with("santai_") or id in ["harian_napas", "harian_lari", "harian_jalan", "jelajah_senyap", "jelajah_titi", "kerja_bicara"]

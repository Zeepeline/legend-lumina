class_name NpcActor
extends CharacterBody2D

const PIXEL_KIT_RIG_SCENE: PackedScene = preload("res://systems/player/pixel_kit_rig.tscn")
const NPC_CLOTH_SHADER: Shader = preload("res://systems/npc/npc_cloth_tint.gdshader")
const ROLE_BADGE_TEX: Texture2D = preload("res://assets/art/ui/world_npc_badges.png")
const NpcIdleDb = preload("res://core/npc_idle_database.gd")
const PIXEL_KIT_FEET_Y: float = -28.0
const PIXEL_KIT_SIT_Y: float = -24.0
const PIXEL_KIT_EMOTE_OFFSET: Vector2 = Vector2(0.0, -56.0)
## 18 Tokoh cerita tunggal & NPC tempat khusus: wajib 1-ke-1 eksklusif tanpa duplikat di seluruh dunia!
const EXCLUSIVE_STORY_SKINS: Dictionary = {
	# Desa Lumina (tokoh kunci tunggal)
	"TetuaBram": "elder_bram_v7",
	"Lina": "villager_petite_v7",
	"PakBesi": "smith_heavy_v7",
	"PakDarto": "farmer_v7",
	"Penjaga": "village_guard_v7",
	# Tempat Khusus (Kuil, Katedral, Arsip, Rawa, Puncak Beku, Hutan)
	"PendetaElian": "priest_light_v7",
	"PendetaKatedral": "archbishop_v7",
	"Arsiparis": "archivist_v7",
	"PertapaSura": "hermit_swamp_v7",
	"PenjagaNila": "frost_warden_v7",
	"PemburuRaka": "ranger_v7",
	# Kota Lumina (tokoh kunci tunggal)
	"KaptenBratasena": "brute_knight_v7",
	"PerekrutBayaran": "mercenary_capt_v7",
	"PandaiBesiKota": "city_smith_v7",
	"JuruLelangBastian": "auctioneer_v7",
	"GuruTuaAkademi": "mage_v7",
	"GuruLestari": "healer_sage_v7",
	"PengawasGelanggang": "brawler_hulking_v7",
	"MasterArena": "brawler_hulking_v7",
}

## Tokoh kanonik pemegang palet warna murni tiap skin v7 (lainnya diberi pergeseran warna kain unik otomatis).
const CANONICAL_SKIN_OWNERS: Dictionary = {
	# Seluruh 18 tokoh eksklusif
	"TetuaBram": true,
	"Lina": true,
	"PakBesi": true,
	"PakDarto": true,
	"Penjaga": true,
	"PendetaElian": true,
	"PendetaKatedral": true,
	"Arsiparis": true,
	"PertapaSura": true,
	"PenjagaNila": true,
	"PemburuRaka": true,
	"KaptenBratasena": true,
	"PerekrutBayaran": true,
	"PandaiBesiKota": true,
	"JuruLelangBastian": true,
	"GuruTuaAkademi": true,
	"GuruLestari": true,
	"PengawasGelanggang": true,
	"MasterArena": true,
	# Pemilik warna dasar untuk tiap kelompok warga wilayah
	"BuSari": true,
	"PakKarta": true,
	"MbakAyu": true,
	"PrajuritAnggara": true,
	"BangsawanKota": true,
	"PedagangKota": true,
	"PakSardi": true,
	"BuLaras": true,
	"PenambangKota": true,
	"PakGun": true,
	"NenekRatih": true,
	"Sambo": true,
}

## Pemetaan ketat 82 NPC ke 4 zona terpisah tanpa tumpang tindih:
## 1) Eksklusif Desa Lumina (`village`, `inn`, `linahome`)
## 2) Eksklusif Kota Lumina (`kgate`, `kpasar`, `kpermukiman`, `kakademi`, `kbawah`, `kinn`)
## 3) Eksklusif Tempat Khusus (`temple`, `cathedral_hall`, `arsip`, `swamp`, `snow`, `forest`)
## 4) Wilayah Tepian & Jalur Benua (`lake`, `meadow`, `river`, `deepwood`, `road`)
const PIXEL_KIT_SKIN_OVERRIDES: Dictionary = {
	# === 1. DESA LUMINA (HANYA MUNCUL DI DESA!) ===
	"TetuaBram": "elder_bram_v7",
	"Lina": "villager_petite_v7",
	"PakBesi": "smith_heavy_v7",
	"PakDarto": "farmer_v7",
	"Penjaga": "village_guard_v7",
	"BuSari": "village_matron_v7",
	"BuRina": "village_matron_v7",
	"BuWulan": "village_matron_v7",
	"PakKarta": "village_folk_m_v7",
	"KakekWiryo": "village_folk_m_v7",
	"PakTarma": "village_folk_m_v7",
	"MbakAyu": "village_folk_f_v7",
	"Sekar": "village_folk_f_v7",
	"BuLastri": "village_folk_f_v7",

	# === 2. KOTA LUMINA (HANYA MUNCUL DI KOTA!) ===
	# Tokoh tunggal Kota
	"KaptenBratasena": "brute_knight_v7",
	"PerekrutBayaran": "mercenary_capt_v7",
	"PandaiBesiKota": "city_smith_v7",
	"JuruLelangBastian": "auctioneer_v7",
	"GuruTuaAkademi": "mage_v7",
	"GuruLestari": "healer_sage_v7",
	"PengawasGelanggang": "brawler_hulking_v7",
	"MasterArena": "brawler_hulking_v7",
	# Garnisun & Penjaga Kota
	"PrajuritAnggara": "knight_v7_2",
	"PemanahRaka": "knight_v7_2",
	"PenjagaGerbangL": "knight_v7_2",
	"PenjagaGerbangR": "knight_v7_2",
	"PrajuritLatihan": "knight_v7_2",
	"PenjagaTembokBarat": "knight_v7_2",
	"PenjagaPasar": "knight_v7_2",
	"PenjagaPerm": "knight_v7_2",
	"PenjagaAkademi": "knight_v7_2",
	# Murid Akademi Cahaya (seragam resmi kampus pria & wanita)
	"MuridAkademi": "acad_student_m_v7",
	"MuridAkademi2": "acad_student_m_v7",
	"MuridAkademi3": "acad_student_m_v7",
	"MuridAkademi4": "acad_student_f_v7",
	"MuridAkademi5": "acad_student_m_v7",
	"MuridAkademi6": "acad_student_m_v7",
	"MuridAkademi7": "acad_student_m_v7",
	"MuridAkademi8": "acad_student_f_v7",
	"MuridAkademi9": "acad_student_m_v7",
	"MuridAkademi10": "acad_student_f_v7",
	"MuridAkademi11": "acad_student_f_v7",
	"MuridAkademi12": "acad_student_m_v7",
	"MuridAkademi13": "acad_student_f_v7",
	# Bangsawan & Dewan Kota
	"BangsawanKota": "noble_tall_v7",
	"PetugasDewan": "noble_tall_v7",
	# Pedagang Pasar Kota
	"PedagangKota": "merchant_stout_v7",
	"PedagangSayurPasar": "merchant_stout_v7",
	"PedagangMalam": "merchant_stout_v7",
	# Warga Pria Kota
	"PakSardi": "city_citizen_m_v7",
	"BudiKurir": "city_citizen_m_v7",
	"WargaGerbang": "city_citizen_m_v7",
	"KusirGerbang": "city_citizen_m_v7",
	"WargaPasar": "city_citizen_m_v7",
	"PenyapuPasar": "city_citizen_m_v7",
	"KurirPasar": "city_citizen_m_v7",
	"WargaPermukiman": "city_citizen_m_v7",
	"WargaPermukiman2": "city_citizen_m_v7",
	"TukangKebunKota": "city_citizen_m_v7",
	# Warga Wanita Kota
	"BuLaras": "city_citizen_f_v7",
	"PembeliPasarBarat": "city_citizen_f_v7",
	"PembeliPasarTimur": "city_citizen_f_v7",
	"PerawatKota": "city_citizen_f_v7",
	"PeziarahKatedral": "city_citizen_f_v7",
	"WargaBawah2": "city_citizen_f_v7",
	# Pekerja & Penambang Kota Bawah
	"PenambangKota": "city_worker_v7",
	"WargaBawah": "city_worker_v7",
	"PekerjaBawah1": "city_worker_v7",
	"PekerjaBawah2": "city_worker_v7",
	"TukangKayuBawah": "city_worker_v7",

	# === 3. TEMPAT KHUSUS (1-KE-1 EKSKLUSIF!) ===
	"PendetaElian": "priest_light_v7",
	"PendetaKatedral": "archbishop_v7",
	"Arsiparis": "archivist_v7",
	"PertapaSura": "hermit_swamp_v7",
	"PenjagaNila": "frost_warden_v7",
	"PemburuRaka": "ranger_v7",

	# === 4. WILAYAH TEPIAN & JALUR BENUA ===
	"PakGun": "pengelana_v7",
	"PakJoko": "pengelana_v7",
	"Darma": "pengelana_v7",
	"NenekRatih": "outlander_f_v7",
	"Wati": "outlander_f_v7",
	"Sambo": "pengelana_v7",
	"PakTeguh": "pengelana_v7",
	"KusirKafilah": "pengelana_v7",
	"PedagangBayu": "pengelana_v7",
}

@export var npc_name_key: String = ""
@export var rig_skin: String = ""
@export var v2_outfit_key_override: String = ""
@export var sprite_sheet: Texture2D
@export var dialogue: DialogueData
@export var facing_dir: String = "down"
@export var wander_radius: float = 0.0
@export var shop_id: StringName = &""
@export var shop_title_key: String = ""
@export var shop_item_ids: Array[StringName] = []
@export var teach_skill_id: StringName = &""
@export var teach_cost: int = 0
@export var is_tavern_guest: bool = false
@export var tavern_pose: String = "idle"
@export var carry_prop_override: StringName = &""
var tavern_director_managed: bool = false
## Perilaku khusus yang boleh mengambil alih gerak (mis. DartoFenceDriver, NpcErrand).
## Objek wajib punya tick_override(npc, delta) -> bool; false = jadwal/kebutuhan biasa berjalan.
var behavior_override: RefCounted = null
var _tavern_walk_active: bool = false
var _tavern_walk_target: Vector2 = Vector2.ZERO
var _tavern_walk_arrive_facing: String = "down"
var _tavern_pose_override: String = ""
var _tavern_pose_timer: float = 0.0

@onready var sprite: AnimatedSprite2D = $Sprite
@onready var interactable: Interactable = $Interactable
@onready var name_label: Label = $NameLabel

var _home_pos: Vector2 = Vector2.ZERO
var _wander_target: Vector2 = Vector2.ZERO
var _move_timer: float = 0.0
var _is_talking: bool = false
var _is_portrait: bool = false
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _rig: Node2D = null
var _pixel_rig: PixelKitRig = null
var _has_schedule: bool = false
var _map_origin: Vector2 = Vector2.ZERO
var _home_local: Vector2 = Vector2.ZERO
var _cur_slot: Dictionary = {}
var _patrol_idx: int = 0
var _patrol_wait: float = 0.0
var _work_timer: float = 0.0
var _work_active: bool = false
var _stuck_timer: float = 0.0
var _last_pos: Vector2 = Vector2.ZERO
var _steer_sign: float = 1.0
var _hour_offset: float = 0.0
var _walk_speed: float = 26.0
var _target_jitter: Vector2 = Vector2.ZERO
var _break_timer: float = 5.0
var _break_pause: float = 0.0
var _social_pause: float = 0.0
var _social_pose: String = "talk_gesture"
var _social_cooldown: float = 8.0
var _social_check_timer: float = 2.0
var _murmur_cooldown: float = 12.0
var _player_greet_cooldown: float = 0.0
var _ambient_label: Label = null
var _chat_bubble: NpcChatBubble = null
var _umbrella: NpcUmbrella = null
var _umbrella_check_t: float = 0.0
var _work_fx: NpcWorkActionFx = null
var _pending_social_reply: String = ""
var _pending_social_emote: StringName = &""
var _pending_social_shift: float = 0.0
var _role_badge: Sprite2D = null
var _ambient_timer: float = 0.0
var _pending_offer_quest_id: StringName = &""
var _pending_service_action: StringName = &""
var _perception_timer: float = 0.25
var _guard_stance_timer: float = 0.0
var _fear_reaction_timer: float = 0.0
var _danger_pos: Vector2 = Vector2.ZERO
var _has_danger: bool = false
var _is_raining: bool = false
var _was_raining: bool = false
var _was_visible: bool = true
var _commuter_active: bool = false
var _commuter_waypoints: Array[Vector2] = []
var _commuter_wp_idx: int = 0
var _commuter_activity: String = ""
var _study_cue_timer: float = 5.5
var _commuter_wait: float = 0.0
var _astar_path: PackedVector2Array = PackedVector2Array()
var _astar_idx: int = 0
var _astar_target: Vector2 = Vector2(INF, INF)
## Tujuan berada di dalam properti → jalur berakhir di sel kosong terdekat; sampai di sana = sampai.
var _astar_end_blocked: bool = false

const ASTAR_CELL: float = 24.0
const DANGER_RADIUS: float = 96.0
const NPC_PERSONAL_SPACE: float = 28.0
const PLAYER_PERSONAL_SPACE: float = 24.0
const CROWD_STEER_WEIGHT: float = 1.35
## Sel grid kerumunan: ≥ jangkauan menghindar terbesar, sehingga cukup memeriksa 3×3 sel tetangga.
const CROWD_CELL: float = 32.0
## Batas hitung ulang A* untuk SEMUA NPC per frame physics (tiap hitungan bisa ~1 ms).
const ASTAR_BUDGET_PER_FRAME: int = 2
## Jeda sebelum mencoba lagi bila A* tidak menemukan jalur (sementara jalan lurus ke tujuan).
const ASTAR_FAIL_RETRY: float = 1.0
## Umur cache sel padat A* (tembok statis); dikosongkan berkala agar ikut perubahan chunk/pintu.
const ASTAR_SOLID_CACHE_MS: int = 10000
const SCHEDULE_REFRESH_INTERVAL: float = 0.25
## Uji sel A* berbentuk plus = area yang disapu badan NPC (12×6, +1 px) saat melangkah ke sel tetangga:
## batang mendatar (lebar sel × tinggi badan) + batang tegak (lebar badan × tinggi sel). Benda tipis (bangku,
## pagar) tidak bisa lagi "sembunyi" di sela titik uji.
const ASTAR_PROBE_H: Vector2 = Vector2(24.0, 8.0)
const ASTAR_PROBE_V: Vector2 = Vector2(14.0, 24.0)
## Titik jalur dianggap terlewati dalam radius ini (kecil = tidak memotong tikungan ke tepi properti).
const ASTAR_WAYPOINT_REACH: float = 6.0
const ASTAR_BODY_OFFSET: Vector2 = Vector2(0.0, -3.0)
## Perjalanan sejauh ini (px) atau lebih → NPC memilih menyusuri jalan (ubin GroundTerrain jalan/paving):
## sel bukan-jalan diberi bobot ASTAR_OFFROAD_WEIGHT sehingga A* lebih suka memutar lewat jalan.
const ASTAR_ROAD_TRIP_MIN: float = 192.0
const ASTAR_OFFROAD_WEIGHT: float = 2.5
## Terrain set 0 GroundTerrain: 1 Jalan Tanah, 4 Paving Kota, 8 Alt Jalan, 9 Batu Pijakan, 12/13 Paving.
const ROAD_TERRAINS: Array[int] = [1, 4, 8, 9, 12, 13]
## Tanpa kemajuan ke titik jalur selama ini (dtk) → hitung ulang jalur; setelah NO_PROGRESS_MAX_FAILS kali → berhenti di situ.
const NO_PROGRESS_TIME: float = 1.2
const NO_PROGRESS_MAX_FAILS: int = 3
## Bila macet sedekat ini ke tujuan (atau tujuan sudah ditempati NPC lain), anggap sudah sampai.
const ARRIVE_NEAR: float = 24.0
const TARGET_OCCUPIED_RADIUS: float = 10.0
## Dua NPC berdiri diam lebih dekat dari ini → salah satu bergeser MAKE_ROOM_STEP ke samping (maks MAKE_ROOM_MAX kali/aktivitas).
const MAKE_ROOM_RADIUS: float = 12.0
const MAKE_ROOM_STEP: float = 16.0
const MAKE_ROOM_MAX: int = 3
## Animasi rig dijeda bila NPC di luar layar kamera + margin ini (px dunia), dicek tiap RIG_CULL_INTERVAL.
const RIG_CULL_MARGIN: float = 160.0
const RIG_CULL_INTERVAL: float = 0.25
## Animasi NPC dimajukan & digambar 30× per detik (pemain tetap 60): separuh kerja AnimationPlayer + SubViewport.
const RIG_ANIM_STEP: float = 1.0 / 30.0
## Zona penghindaran lembut HorseCart (badan/kanvas atap ±36×±22 px, jarak dekat <= 38 px).
const CART_SCAN_RADIUS_SQ: float = 180.0 * 180.0
const CART_BODY_HALF_LEN: float = 36.0
const CART_BODY_HALF_WID: float = 22.0
const CART_PUSH_HALF_WID: float = 20.5
const CART_BODY_NEAR_DIST: float = 38.0
const CART_HULL_SAFE_DIST: float = 22.0
const CART_OUTER_MARGIN: float = 8.0

# Snapshot posisi karakter bersama (dibangun sekali per frame physics oleh NPC pertama yang butuh).
static var _crowd_frame: int = -1
static var _crowd_pos: PackedVector2Array = PackedVector2Array()
static var _crowd_ids: PackedInt64Array = PackedInt64Array()
static var _crowd_radius: PackedFloat32Array = PackedFloat32Array()
static var _crowd_moving: PackedByteArray = PackedByteArray()
static var _crowd_grid: Dictionary = {}
static var _crowd_carts: Array[HorseCart] = []
# Cache sel padat A* bersama: Vector2i sel dunia → bool.
static var _astar_solid: Dictionary = {}
static var _astar_solid_stamp: int = 0
# Cache sel jalan A* bersama (Vector2i sel dunia → bool), dikosongkan bersama _astar_solid.
static var _astar_road: Dictionary = {}
static var _astar_budget_frame: int = -1
static var _astar_budget_used: int = 0

var _astar_retry: float = 0.0
## Mati = A* mengabaikan jalan (dipakai tes pembanding).
var prefer_roads: bool = true
var _ground_terrain: TileMapLayer = null
var _ground_searched: bool = false
var _schedule_timer: float = 0.0
var _rig_cull_timer: float = 0.0
var _progress_goal: Vector2 = Vector2(INF, INF)
var _progress_best: float = INF
var _progress_timer: float = 0.0
var _progress_fails: int = 0
var _progress_final: Vector2 = Vector2(INF, INF)
var _gave_up_target: Vector2 = Vector2(INF, INF)
var _crowd_slow: float = 1.0
var _avoiding_cart: bool = false
var _room_nudges: int = 0
var _rig_anim: AnimationPlayer = null
var _rig_viewport: SubViewport = null
var _rig_anim_accum: float = 0.0

# ---- Kehidupan NPC ala Sims (NpcLife + NpcLifeSpotDatabase) ----
## 1 jam game = 25 detik nyata (GameState: world_hour += delta / 25).
const GAME_HOUR_SECONDS: float = 25.0
## Pose slot jadwal yang dianggap "waktu bebas" → NPC memilih aktivitas sendiri. Pose lain = jam kerja (tetap jadwal).
const LIFE_FREE_POSES: Array[String] = ["idle", "sit", "lean", "drink", "eat", "stretch", "yawn"]
## Jam tidur: semua NPC non-penjaga pulang & masuk rumah.
const LIFE_NIGHT_START: float = 21.5
const LIFE_NIGHT_END: float = 5.5
## Saat hujan, pulang bila pintu rumah sedekat ini (px); selain itu cari tempat teduh terdekat.
const LIFE_HOME_NEAR_RAIN: float = 320.0
const LIFE_FADE_TIME: float = 0.45
## Bila tidak ada aktivitas yang layak, kembali ke perilaku jadwal & coba lagi setelah jeda ini (dtk).
const LIFE_RETRY: float = 2.0
const EMOTE_TEX: Texture2D = preload("res://assets/art/ui/npc_emotes.png")
const EMOTE_ORDER: Array[String] = ["hunger", "social", "fun", "energy", "drink", "rain", "home"]
const EMOTE_TIME: float = 2.4
const EMOTE_OFFSET: Vector2 = Vector2(0.0, -46.0)

enum LifeState { NONE, GOING, DOING, INSIDE }

## Animasi jalan rig dirancang untuk langkah pemain; NPC berjalan lebih pelan → animasi kaki diperlambat sebanding
## (langkah sedikit lebih pendek dari pemain) agar kaki tidak "mengayuh" sementara badan bergeser pelan.
const WALK_ANIM_REF_SPEED: float = 57.5
const WALK_ANIM_MIN_SCALE: float = 0.45
## Mulai jalan dengan percepatan singkat (dtk sampai kecepatan penuh), bukan langsung melesat.
const WALK_RAMP_TIME: float = 0.3
## Gestur kerja (menawarkan, melambai, ...) jarang muncul; kerja berirama (tempa, tani, sapu) lebih sering;
## pose "tahan" (baca, tulis, bersandar, ...) dipertahankan terus.
const WORK_GESTURE_POSES: Array[String] = ["work_sell", "sell", "wave", "point", "talk_gesture", "clap", "cheer", "bow",
	"salute", "laugh", "nod", "give", "receive", "handshake", "argue", "hug", "dance", "stretch", "yawn", "cough", "sneeze",
	"cry", "eat", "drink", "wake"]
const WORK_HOLD_POSES: Array[String] = ["read", "write", "lean", "pray", "kneel", "sleep", "fish", "sit", "mend_net"]
## Pose kerja yang boleh "mondar-mandir" kecil di sekitar pos kerjanya.
## Catatan: "forge" dikecualikan agar pandai besi selalu tetap berada tepat di samping landasan tempa.
const WORK_SHUFFLE_POSES: Array[String] = ["sell", "wave", "sweep", "talk_gesture", "point", "carry", "carry_sack", "carry_basket", "carry_pack", "lift_crate", "cook", "repair"]
const WORK_SHUFFLE_OFFSETS: Array[Vector2] = [Vector2(-20, 0), Vector2(20, 0), Vector2(-14, 10), Vector2(14, 10), Vector2(0, 14)]
## Istirahat di sela jam kerja (jam game): tiap 0,85–1,65 jam kerja, istirahat 0,55–1,0 jam → sistem kehidupan memilih aktivitas.
const WORK_BREAK_EVERY: Vector2 = Vector2(0.85, 1.65)
const WORK_BREAK_LENGTH: Vector2 = Vector2(0.55, 1.0)

var _life: NpcLife = null
var _life_map_id: String = ""
var _life_map_key: String = ""
var _life_map_root: Node2D = null
var _life_spots: Array = []
var _life_home: Dictionary = {}
var _life_state: LifeState = LifeState.NONE
var _life_mode: String = ""
var _life_spot: Dictionary = {}
var _life_slot: int = -1
var _life_timer: float = 0.0
var _life_retry: float = 0.0
var _life_linger: float = 0.0
var _life_last_id: String = ""
var _life_pose: String = "idle"
var _life_pose_timer: float = 0.0
var _life_chat_timer: float = 0.0
var _life_seated: bool = false
var _life_stroll: Array[Vector2] = []
var _life_saved_layer: int = 8
var _life_saved_mask: int = 1
var _life_fade: Tween = null
var _emote: Sprite2D = null
var _emote_timer: float = 0.0
var _emote_tween: Tween = null
var _walk_ramp: float = 0.0
var _work_played: bool = false
var _glance_dir: String = ""
var _glance_base_dir: String = ""
var _glance_timer: float = 3.0
var _shuffle_timer: float = 8.0
var _on_break: bool = false
var _break_left: float = 0.0
var _work_break_in: float = 30.0

# ---- Mesin Siklus Idle Kepribadian Unik Otonom (NpcIdleDb) ----
const IDLE_GREET_RADIUS: float = 46.0
const IDLE_GREET_COOLDOWN: float = 28.0

var _idle_profile: Dictionary = {}
var _idle_profile_loaded: bool = false
var _idle_active_clip: String = ""
var _idle_active_is_loop: bool = false
var _idle_active_timer: float = 0.0
var _idle_next_timer: float = 0.0
var _idle_last_clip: String = ""
var _idle_greet_cooldown: float = 0.0
var _idle_active_tool: String = ""
var _idle_applied_clip: String = ""
var _idle_applied_facing: String = ""

## Urutan 18 flag cabang Okta-Quest (BM1-BM3 + Nota + Buku + Sendaru + Balai + Kuil) untuk balon ucapan ambient warga.
const HEXA_BARK_FLAG_ORDER: Array[String] = [
	"bm1_pajak_ditinjau_istana",
	"bm1_kuota_kompromi_aktif",
	"bm1_jalur_pangan_terbuka",
	"bm2_kontrak_galih_aktif",
	"bm2_jalur_tikus_disegel",
	"bm2_peti_bertanda_dilacak",
	"bm3_ekologi_pulih_keras",
	"bm3_manifes_timur_terbuka",
	"bm_nota_widya_diam",
	"bm_nota_bratasena_buka",
	"bm_buku_publikasi_terbuka",
	"bm_buku_protokol_terkendali",
	"bm_sendaru_reformasi_cakra",
	"bm_sendaru_pasokan_gandewa",
	"bm_balai_mandiri_koperasi",
	"bm_balai_piagam_garnisun",
	"bm_kuil_rawat_warga",
	"bm_kuil_jaga_katedral",
]

## Balon ucapan singkat per flag & profesi (kunci "_default" untuk profesi lain). Membumi, tanpa pemujaan pahlawan.
const HEXA_BRANCH_BARKS: Dictionary = {
	"bm1_pajak_ditinjau_istana": {
		"_default": "Timbangan gandum diperiksa Istana, antrean agak lama tapi adil.",
		"guard": "Karung gandum kini dicatat satu per satu di gerbang.",
		"merchant": "Pajak lumbung diaudit, takaran harus jujur sekarang.",
		"scholar": "Catatan timbangan Istana lumayan rapi untuk dipelajari.",
	},
	"bm1_kuota_kompromi_aktif": {
		"_default": "Kuota gandum disepakati, orang tidak berebut tepung di pasar.",
		"guard": "Antrean roti lebih tenang sejak kuota disepakati.",
		"merchant": "Kuota bergilir bikin stok tepung lebih bisa ditebak.",
		"scholar": "Kompromi kuota Dewan dan Serikat patut dicatat sebagai contoh.",
	},
	"bm1_jalur_pangan_terbuka": {
		"_default": "Gandum langsung ke Kota Bawah, dapur umum kini lebih penuh.",
		"guard": "Gerobak gandum ke lorong bawah lewat tanpa gaduh.",
		"merchant": "Stok tepung pasar atas menipis, jalur bawah lebih ramai.",
		"scholar": "Jalur pangan terbuka itu menolong dapur umum Guru Lestari.",
	},
	"bm2_kontrak_galih_aktif": {
		"_default": "Garam awet dan perkakas kembali ada berkat kontrak Galih.",
		"guard": "Pengumpul luar harus lapor dulu sebelum masuk tepi hutan.",
		"merchant": "Kontrak terbatas Galih bikin garam dan paku lancar lagi.",
		"scholar": "Kontrak Galih menarik, asal hutan tepi tetap dijaga.",
	},
	"bm2_jalur_tikus_disegel": {
		"_default": "Jalan tikus timur ditutup, malam jadi lebih sunyi.",
		"guard": "Gerobak tak berbendera hampir tak terlihat sejak jalan tikus disegel.",
		"merchant": "Kafilah resmi kini lewat jalan besar, ongkos agak naik.",
		"scholar": "Penyegelan jalur timur mengubah peta dagang, patut dicatat.",
	},
	"bm2_peti_bertanda_dilacak": {
		"_default": "Katanya peti bertanda dilacak sampai ruang perbendaharaan.",
		"guard": "Cap lilin di peti kini diperiksa dua kali.",
		"merchant": "Makelar besar mulai hati-hati sejak peti bertanda terbongkar.",
		"scholar": "Jejak peti bertanda cocok dengan catatan neraca kita.",
	},
	"bm3_ekologi_pulih_keras": {
		"_default": "Lumut lumen dan teluk mulai pulih, semoga bertahan lama.",
		"guard": "Dermaga selatan ditutup, teluk jernih lagi pagi ini.",
		"merchant": "Botol kaca makin langka sejak pengapalan kristal dihentikan.",
		"scholar": "Pendar lumut lumen lebih stabil sejak panen liar dihentikan.",
	},
	"bm3_manifes_timur_terbuka": {
		"_default": "Kayu perahu dan obat dari timur akhirnya sampai di dermaga.",
		"guard": "Manifes kapal timur kini diperiksa terbuka di pelabuhan.",
		"merchant": "Dagang garam dan kayu dengan timur ramai lagi.",
		"scholar": "Catatan Benua Timur bantu kita membaca redup kristal.",
	},
	"bm_nota_widya_diam": {
		"_default": "Gaji jaga dan subsidi gandum cair tenang bulan ini.",
		"guard": "Gaji pos gerbang tepat waktu, tapi satu peti lolos katanya.",
		"merchant": "Harga tepung aman, meski orang bisik soal cap kuningan.",
		"scholar": "Kas kota selamat lewat jalan senyap, harganya masih dipertanyakan.",
	},
	"bm_nota_bratasena_buka": {
		"_default": "Peti gelap dibongkar di gerbang, harga gandum agak naik.",
		"guard": "Peti Serikat kini dibongkar di depan kita semua.",
		"merchant": "Pinjaman Serikat dibekukan, harga pangan naik sementara.",
		"scholar": "Pembongkaran klausul jalur cepat itu langkah berani Bratasena.",
	},
	"bm_buku_publikasi_terbuka": {
		"_default": "Data lentera dibuka untuk umum, semua orang jadi bicara.",
		"guard": "Warga ramai di alun-alun sejak data lentera diumumkan.",
		"merchant": "Pasar sempat resah, kini mulai terbiasa dengan kabar terbuka.",
		"scholar": "Akhirnya catatan kurva lentera boleh dibaca siapa saja.",
	},
	"bm_buku_protokol_terkendali": {
		"_default": "Pasar tenang, tapi orang bawah masih menebak soal lentera.",
		"guard": "Kota tertib berkat protokol riset yang dijaga rapat.",
		"merchant": "Stok obat stabil, tak ada yang menimbun panik.",
		"scholar": "Riset gabungan berjalan senyap di ruang baca atas.",
	},
	"bm_sendaru_reformasi_cakra": {
		"_default": "Surat tarik paksa dicabut, keluarga desa tidur lebih tenang.",
		"guard": "Pos kita kekurangan orang, tapi sukarelawan mulai datang.",
		"merchant": "Anggaran barak dibuka, bocor makelar mulai terlihat.",
		"scholar": "Reformasi wajib militer itu butuh waktu untuk terasa hasilnya.",
	},
	"bm_sendaru_pasokan_gandewa": {
		"_default": "Ransum dan baja berangkat ke Sendaru, jatah desa menipis.",
		"guard": "Benteng Sendaru kokoh, tapi cukai desa makin berat.",
		"merchant": "Besi dan paku langka, semua diborong untuk barak utara.",
		"scholar": "Pasokan cepat ke Sendaru menekan lumbung lima desa.",
	},
	"bm_balai_mandiri_koperasi": {
		"_default": "Balai Pemburu pilih koperasi desa, panggilan kampung tetap utama.",
		"guard": "Balai tetap mandiri; kita jaga kabar lapangan tanpa satu komando.",
		"merchant": "Iuran koperasi kafilah lancar, tapi bengkel Balai irit baja.",
		"scholar": "Kemandirian Balai Tapak Senja menjaga survei desa tetap cepat.",
	},
	"bm_balai_piagam_garnisun": {
		"_default": "Balai teken Piagam Garnisun; baja aman, tapi desa kecil mengantre.",
		"guard": "Regu Balai kini sebaris dengan kita jaga pos perbatasan.",
		"merchant": "Pesanan baja Balai ramai lagi, ongkos kawal desa kecil naik.",
		"scholar": "Piagam Garnisun rapikan jalur utara, tapi laporan desa selatan telat.",
	},
	"bm_kuil_rawat_warga": {
		"_default": "Panduan lentera Pendeta Elian bikin desa mandiri merawat pelita sendiri.",
		"guard": "Kita perketat jaga agar serpihan desa tak bocor ke pemburu liar.",
		"merchant": "Perajin desa kini bisa servis lentera sendiri, tak lagi tunggu kuota kota.",
		"scholar": "Catatan lentera lima desa kian rinci, meski Katedral cemas soal pengawasan.",
	},
	"bm_kuil_jaga_katedral": {
		"_default": "Katedral dan Akademi pusatkan stok serpihan; kota terang, desa menunggu kuota.",
		"guard": "Penjarah serpihan menjauh sejak ruang simpan Katedral dikunci rapat.",
		"merchant": "Lentera pasar stabil terus, tapi kusir desa mengeluh kuota serpihan lambat.",
		"scholar": "Kalibrasi terpusat Katedral rapi, walau ketergantungan desa luar makin terasa.",
	},
}

const PROFESSION_GREETINGS: Dictionary = {
	&"farmer": [
		"Tanah hari ini subur.",
		"Bibitnya mulai tumbuh. Semoga tak ditagih sebelum panen.",
		"Panen sebentar lagi. Lumbung harus dijaga baik-baik.",
		"Cangkul tumpul bikin pinggang cepat pegal.",
	],
	&"fisher": [
		"Airnya tenang. Pertanda bagus.",
		"Kakap teluk paling suka tempat teduh.",
		"Angin laut begini bikin cepat lapar.",
		"Jala yang rapi, hasilnya ikut rapi.",
		"Tangkapan pagi ini cuma setengah keranjang.",
	],
	&"lumberjack": [
		"Kayu bakar desa harus selalu cukup.",
		"Kapak tajam bikin belahan kayu makin rapi.",
		"Aroma getah pinus pagi ini segar sekali.",
		"Hati-hati serpihan kayu waktu aku membelah, ya.",
	],
	&"blacksmith": [
		"Bara api harus tetap menyala.",
		"Besi bagus butuh tempaan kuat.",
		"Pedangmu butuh diasah?",
		"Dentingan palu tak pernah bohong.",
		"Arang makin mahal. Bara kecil pun harus dihemat.",
	],
	&"merchant": [
		"Mari mampir, barang baru datang!",
		"Ramuan segar tersedia di warung.",
		"Cari bekal untuk perjalanan?",
		"Kiriman telat lagi. Rak belakang kosong.",
		"Harga dari pemasok naik, maaf kalau aku ikut naik sedikit.",
	],
	&"guard": [
		"Tetap waspada di sekitar gerbang.",
		"Situasi terpantau aman, untuk sekarang.",
		"Jangan lengah saat patroli.",
		"Lapor kalau ada monster mendekat.",
		"Pos jaga kurang orang. Kami bergantian tidur.",
	],
	&"elder": [
		"Angin membawa kabar dari hutan.",
		"Anak muda harus tetap tekun.",
		"Jangan buru-buru. Jalan jauh ditempuh selangkah-selangkah.",
		"Pulanglah sebelum gelap. Hutan selatan tak ramah di malam hari.",
	],
	&"scholar": [
		"Gulungan kuno menyimpan banyak petunjuk.",
		"Jangan berhenti berlatih dan belajar.",
		"Catat dulu, simpulkan belakangan.",
		"Angka di catatan ini janggal. Harus kuhitung ulang.",
	],
	&"innkeeper": [
		"Silakan beristirahat, kamarnya selalu hangat.",
		"Tidur nyenyak akan memulihkan tenagamu.",
		"Perjalanan jauh? Minumlah teh hangat dulu.",
		"Sup hari ini lebih encer. Gandum lagi mahal, maaf ya.",
	],
	&"courier": [
		"Surat dan paket harus sampai tepat waktu!",
		"Jalur antarkota hari ini cukup lancar.",
		"Kaki tak boleh lelah sebelum kiriman tiba.",
		"Ada kabar baru dari gerbang kota?",
	],
	&"villager": [
		"Halo!",
		"Cuaca cerah, ya.",
		"Apa kabar?",
		"Hati-hati di jalan.",
		"Lumayan ramai hari ini.",
		"Sudah makan? Jangan jalan dengan perut kosong.",
	],
}

const TIME_GREETINGS: Dictionary = {
	&"morning": [
		"Selamat pagi! Udara masih segar.",
		"Embunnya belum kering. Hati-hati licin.",
	],
	&"noon": [
		"Matahari tepat di atas kepala.",
		"Sudah siang, jangan lupa istirahat sebentar.",
	],
	&"afternoon": [
		"Senja mulai turun di Lumina.",
		"Sore begini enaknya membereskan pekerjaan.",
	],
	&"night": [
		"Malam semakin larut, berhati-hatilah.",
		"Gelap sudah turun, jangan jauh dari lentera.",
	],
}

const TRADE_COMMODITY_SPOKEN: Dictionary = {
	&"wheat_sack": "gandum",
	&"herb": "rempah herba",
	&"wool_fleece": "wol domba",
	&"sea_salt": "garam pesisir",
	&"wood": "kayu gelondong",
	&"fish": "ikan segar",
	&"honey": "madu hutan",
	&"ore": "bijih besi",
	&"nails": "paku tempa",
	&"pelt": "kulit buruan",
	&"grilled_fish": "ikan asap",
	&"carrot": "wortel segar",
	&"cabbage": "kubis ladang",
	&"fine_sand": "pasir kuarsa",
}

const TRADE_REGION_ALIASES: Dictionary = {
	&"new-west": &"desa_pertanian",
	&"new_west": &"desa_pertanian",
	&"new-central": &"desa_rempah",
	&"new_central": &"desa_rempah",
	&"new-east": &"desa_ternak",
	&"new_east": &"desa_ternak",
	&"new-south": &"desa_pesisir",
	&"new_south": &"desa_pesisir",
	&"capital": &"ibu_kota",
}


func _ready() -> void:
	_rng.randomize()
	add_to_group(&"npcs")
	_hour_offset = _rng.randf_range(-0.4, 0.4)
	if not _commuter_active:
		_walk_speed = _rng.randf_range(30.0, 38.0)
	_break_timer = _rng.randf_range(4.0, 8.0)
	_social_cooldown = _rng.randf_range(4.0, 14.0)
	_murmur_cooldown = _rng.randf_range(8.0, 20.0)
	_idle_next_timer = _rng.randf_range(1.2, 5.5)
	_home_pos = global_position
	_home_local = position
	_map_origin = global_position - position
	_wander_target = _home_pos
	if _should_hide_for_story():
		visible = false
		interactable.monitoring = false
		interactable.monitorable = false
		set_physics_process(false)
		return
	if not npc_name_key.is_empty():
		var is_met: bool = _commuter_active or (GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("met_" + npc_name_key, false)))
		name_label.text = tr(npc_name_key) if is_met else "???"
	name_label.visible = false
	if shop_id != &"":
		interactable.prompt_key = "prompt_shop"
	if rig_skin.is_empty():
		rig_skin = _resolve_pixel_kit_skin()
	if not rig_skin.is_empty():
		_setup_rig(rig_skin)
	elif sprite_sheet != null:
		sprite.sprite_frames = _build_frames(sprite_sheet)
	_play_idle(facing_dir)
	interactable.interacted.connect(_on_interacted)
	interactable.body_entered.connect(_on_near_body_entered)
	interactable.body_exited.connect(_on_near_body_exited)
	if EventsBus.ref != null:
		EventsBus.ref.dialogue_finished.connect(_on_dialogue_finished)
		EventsBus.ref.player_stats_changed.connect(_update_role_badge)
		EventsBus.ref.quest_updated.connect(_update_role_badge)
	_update_role_badge()
	_has_schedule = (not is_tavern_guest) and (not _commuter_active) and NpcScheduleDatabase.SCHEDULES.has(String(name))
	_last_pos = global_position
	if _commuter_active:
		set_physics_process(true)
	elif _has_schedule:
		_refresh_schedule()
		_setup_life()
		if _life != null and _life_place_at_start():
			pass
		elif not _cur_slot.is_empty():
			var init_raining: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
			if not (init_raining and not _is_guard()):
				# Tanpa acakan: titik jadwal dijamin bebas collision (diuji tes), acakan ±6 px bisa menjepit NPC ke properti.
				_target_jitter = Vector2.ZERO
				var init_target: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2)
				global_position = init_target
				_last_pos = global_position
	elif wander_radius <= 0.0 and not is_tavern_guest:
		if _pixel_rig == null or not _pixel_rig.use_v2_visual:
			set_physics_process(false)
	if String(name) == "PakDarto" and _has_schedule:
		var fence_root: Node2D = _find_map_root()
		if fence_root != null and fence_root.scene_file_path.get_file().get_basename() == "village":
			behavior_override = DartoFenceDriver.new(self, fence_root)
	_was_visible = visible
	_sync_umbrella(true)
	_sync_work_fx()


## Berhenti sebentar untuk serah-terima / ditanya warga lain (menghadap lawan bicara, pose singkat).
func hold_for_exchange(other: Node2D, seconds: float, pose: String = "nod") -> void:
	if _life_state != LifeState.NONE and _life_state != LifeState.INSIDE:
		_life_stop()
	if other != null:
		_face_vector(other.global_position - global_position, false)
	velocity = Vector2.ZERO
	_social_pose = pose
	_social_pause = maxf(_social_pause, seconds)


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED and is_node_ready():
		if visible != _was_visible:
			_on_visibility_changed()


func _on_visibility_changed() -> void:
	_was_visible = visible
	if not visible:
		velocity = Vector2.ZERO
		_walk_ramp = 0.0
		_work_active = false
		_social_pause = 0.0
		_tavern_pose_timer = 0.0
		_tavern_pose_override = ""
		_has_danger = false
		_fear_reaction_timer = 0.0
		_avoiding_cart = false
		_ambient_timer = 0.0
		_pending_social_reply = ""
		_pending_social_emote = &""
		_pending_social_shift = 0.0
		if _chat_bubble != null and is_instance_valid(_chat_bubble):
			_chat_bubble.hide_bubble()
		_emote_timer = 0.0
		if _emote != null and is_instance_valid(_emote):
			_emote.visible = false
		if name_label != null:
			name_label.visible = false
		if _role_badge != null:
			_role_badge.visible = false
		_reset_personality_idle()
		_play_idle(facing_dir)
		_sync_work_fx()
		_sync_umbrella(false)
		_update_rig_culling()
		return
	if _commuter_active:
		modulate.a = 1.0
	_reset_personality_idle()
	_reset_goal_tracking()
	_update_rig_culling()
	_play_idle(facing_dir)
	_sync_work_fx()
	_sync_umbrella(false)
	_update_role_badge()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if visible != _was_visible:
		_on_visibility_changed()
	if not visible:
		if _chat_bubble != null and is_instance_valid(_chat_bubble) and (_chat_bubble.visible or _chat_bubble.is_showing()):
			_chat_bubble.hide_bubble()
		if _emote != null and is_instance_valid(_emote) and _emote.visible:
			_emote.visible = false
		return
	if _is_dialogue_or_cutscene_active():
		if _chat_bubble != null and is_instance_valid(_chat_bubble):
			_chat_bubble.hide_bubble()
		if _emote != null and is_instance_valid(_emote):
			_emote.visible = false
	_rig_cull_timer -= delta
	if _rig_cull_timer <= 0.0:
		_rig_cull_timer = RIG_CULL_INTERVAL
		_update_rig_culling()
	_tick_rig_animation(delta)
	_sync_work_fx()
	_umbrella_check_t -= delta
	if _umbrella_check_t <= 0.0:
		_umbrella_check_t = 0.35
		_sync_umbrella(false)


## Majukan animasi rig & gambar ulang SubViewport-nya hanya tiap RIG_ANIM_STEP (30 fps); dijeda saat di luar layar.
func _tick_rig_animation(delta: float) -> void:
	if _rig_anim == null or _rig.process_mode == PROCESS_MODE_DISABLED:
		return
	_rig_anim_accum = fmod(_rig_anim_accum + delta, 3600.0)
	if _rig_anim_accum < RIG_ANIM_STEP:
		return
	var step: float = _rig_anim_accum
	if velocity.length_squared() > 1.0 and String(_rig_anim.current_animation).begins_with("walk"):
		step *= NpcActor.walk_anim_scale(velocity.length())
	_rig_anim.advance(step)
	_rig_anim_accum = 0.0
	if _rig_viewport != null:
		_rig_viewport.render_target_update_mode = SubViewport.UPDATE_ONCE


## Jeda AnimationPlayer + skrip rig saat NPC jauh di luar layar (tidak terlihat, tapi tetap memakan CPU).
func _update_rig_culling() -> void:
	if _rig == null:
		return
	var on_screen: bool = true
	var cam: Camera2D = get_viewport().get_camera_2d() if get_viewport() != null else null
	if cam != null and cam.zoom.x > 0.0 and cam.zoom.y > 0.0:
		var half: Vector2 = get_viewport().get_visible_rect().size / cam.zoom * 0.5 + Vector2(RIG_CULL_MARGIN, RIG_CULL_MARGIN)
		var d: Vector2 = (cam.get_screen_center_position() - global_position).abs()
		on_screen = d.x <= half.x and d.y <= half.y
	var mode: ProcessMode = PROCESS_MODE_INHERIT if on_screen and visible else PROCESS_MODE_DISABLED
	if _rig.process_mode != mode:
		_rig.process_mode = mode
	if _work_fx != null and _work_fx.process_mode != mode:
		_work_fx.process_mode = mode


func _on_near_body_entered(body: Node) -> void:
	if not visible:
		return
	if body.is_in_group(&"player"):
		if not npc_name_key.is_empty():
			name_label.visible = true
		if _chat_bubble != null and _chat_bubble.visible:
			_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y())
		if not _is_talking and velocity.length_squared() < 4.0 and body is Node2D:
			_face_vector((body as Node2D).global_position - global_position, false)
			if _try_greet_nearby_player():
				var greet_from_prof: String = str(_ensure_idle_profile().get("greet_clip", "")) if (_pixel_rig != null and _pixel_rig.use_v2_visual) else ""
				if not greet_from_prof.is_empty() and NpcIdleDb.is_valid_daily_clip(greet_from_prof):
					_social_pose = greet_from_prof
					_idle_greet_cooldown = maxf(_idle_greet_cooldown, IDLE_GREET_COOLDOWN)
				else:
					var profession: StringName = _get_profession_id()
					# Sapaan tenang: kebanyakan cukup mengangguk; melambai sesekali saja.
					_social_pose = "salute" if profession == &"guard" else ("bow" if profession == &"elder" else ("wave" if _rng.randf() < 0.25 else "nod"))
				_social_pause = 1.25
		elif _commuter_active and not _is_talking:
			_try_greet_nearby_player()


func _try_greet_nearby_player() -> bool:
	if not visible or _is_talking or _has_danger or _player_greet_cooldown > 0.0:
		return false
	var low_hp_msg: String = _get_low_hp_greeting()
	if not low_hp_msg.is_empty():
		_player_greet_cooldown = _rng.randf_range(24.0, 38.0)
		_show_ambient_text(low_hp_msg)
		return true
	if not _is_raining and _is_trade_chatter_speaker():
		var prof_g: StringName = _get_profession_id()
		var greet_trade_chance: float = 0.65 if (_commuter_active or prof_g in [&"merchant", &"courier"]) else 0.30
		if _rng.randf() < greet_trade_chance:
			var live_trade: String = get_live_trade_chatter_line(_ambient_region())
			if not live_trade.is_empty():
				_player_greet_cooldown = _rng.randf_range(24.0, 38.0)
				var greet_emote: StringName = &""
				if live_trade.contains("tertahan") or live_trade.contains("terhadang") or live_trade.contains("tersendat") or live_trade.contains("kritis"):
					greet_emote = &"alert"
				elif live_trade.contains("Hari Pasar") or live_trade.contains("baru tiba") or live_trade.contains("baru merapat"):
					greet_emote = &"star"
				_show_ambient_text(live_trade, greet_emote)
				return true
	var pool: Array[String] = _get_ambient_pool()
	if pool.is_empty():
		return false
	_player_greet_cooldown = _rng.randf_range(24.0, 38.0)
	_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])
	return true


func _on_near_body_exited(body: Node) -> void:
	if body.is_in_group(&"player"):
		if name_label != null:
			name_label.visible = false
		if _chat_bubble != null and _chat_bubble.visible:
			_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y())
		if not _is_talking and _has_schedule and not _cur_slot.is_empty() and velocity.length_squared() < 4.0:
			facing_dir = str(_cur_slot.get("facing", facing_dir))
			_play_idle(facing_dir)


func _physics_process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if visible != _was_visible:
		_on_visibility_changed()
	if not visible:
		_ambient_timer = 0.0
		_emote_timer = 0.0
		if _chat_bubble != null and is_instance_valid(_chat_bubble) and (_chat_bubble.visible or _chat_bubble.is_showing()):
			_chat_bubble.hide_bubble()
		if _emote != null and is_instance_valid(_emote) and _emote.visible:
			_emote.visible = false
		if _social_cooldown > 0.0:
			_social_cooldown = maxf(0.0, _social_cooldown - delta)
		if _player_greet_cooldown > 0.0:
			_player_greet_cooldown = maxf(0.0, _player_greet_cooldown - delta)
		if _idle_greet_cooldown > 0.0:
			_idle_greet_cooldown = maxf(0.0, _idle_greet_cooldown - delta)
		velocity = Vector2.ZERO
		if _has_schedule and _life != null and _life_state == LifeState.INSIDE:
			_was_raining = _is_raining
			_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
			_process_schedule(delta)
		return
	if _ambient_timer > 0.0:
		_ambient_timer -= delta
		if _ambient_timer <= 0.0 and _chat_bubble != null:
			_chat_bubble.hide_bubble()
	if _social_cooldown > 0.0:
		_social_cooldown = maxf(0.0, _social_cooldown - delta)
	if _player_greet_cooldown > 0.0:
		_player_greet_cooldown = maxf(0.0, _player_greet_cooldown - delta)
	if _idle_greet_cooldown > 0.0:
		_idle_greet_cooldown = maxf(0.0, _idle_greet_cooldown - delta)
	if _emote_timer > 0.0:
		_emote_timer -= delta
		if _emote_timer <= 0.0 and _emote != null:
			_emote.visible = false
	_perception_timer -= delta
	if _perception_timer <= 0.0:
		_perception_timer = 0.5
		_update_perception()
		_update_earned_familiarity()
	if _is_talking:
		velocity = Vector2.ZERO
		_reset_personality_idle()
		if _pixel_rig != null and _pixel_rig.use_v2_visual:
			_pixel_rig.face_vec(_dir_to_vec(facing_dir))
			_pixel_rig_apply_pose("sit" if _is_sitting_now() else "talk")
		return
	if _has_danger:
		_reset_personality_idle()
		if _life_state == LifeState.INSIDE:
			# Aman di dalam rumah: tetap bersembunyi.
			velocity = Vector2.ZERO
			return
		if _life_state != LifeState.NONE:
			_life_stop()
		_react_to_danger(delta)
		return
	if _tavern_walk_active:
		_reset_personality_idle()
		var tw_diff: Vector2 = _tavern_walk_target - position
		if tw_diff.length() > 2.5:
			var tw_dir: Vector2 = tw_diff.normalized()
			position += tw_dir * minf(28.0 * delta, tw_diff.length())
			velocity = tw_dir * 28.0
			_face_vector(tw_dir, true)
			return
		position = _tavern_walk_target
		velocity = Vector2.ZERO
		_tavern_walk_active = false
		facing_dir = _tavern_walk_arrive_facing
		_play_idle(facing_dir)
		return
	if _tavern_pose_timer > 0.0:
		_reset_personality_idle()
		_tavern_pose_timer -= delta
		velocity = Vector2.ZERO
		# Tamu yang duduk tetap duduk; gestur adegan (makan/minum/melambai) tak punya versi duduk.
		var t_pose: String = tavern_pose if tavern_pose in ["sit", "sit_idle"] or _tavern_pose_override.is_empty() else _tavern_pose_override
		_play_pose_or_idle(t_pose, facing_dir)
		if _tavern_pose_timer <= 0.0:
			_tavern_pose_override = ""
			if not is_tavern_guest:
				_play_idle(facing_dir)
		return
	if _try_sidestep_horse_cart():
		return
	if _social_pause > 0.0:
		_reset_personality_idle()
		_social_pause -= delta
		velocity = Vector2.ZERO
		_play_pose_or_idle("sit" if _is_sitting_now() else _social_pose, facing_dir)
		return
	if behavior_override != null and bool(behavior_override.call(&"tick_override", self, delta)):
		_reset_personality_idle()
		return
	if is_tavern_guest:
		velocity = Vector2.ZERO
		if tavern_pose == "idle":
			if not _tick_personality_idle(delta):
				_play_pose_or_idle(tavern_pose, facing_dir)
		else:
			_reset_personality_idle()
			_play_pose_or_idle(tavern_pose, facing_dir)
		if not tavern_director_managed:
			_try_social_chatter(delta)
			_try_ambient_murmur(delta)
		return
	if _commuter_active:
		_process_commuter(delta)
		return
	if _has_schedule:
		_process_schedule(delta)
		return
	if _is_raining and not _is_guard():
		var home_diff: Vector2 = _home_pos - global_position
		if home_diff.length() > 4.0:
			var home_dir: Vector2 = _steer_around_characters(home_diff.normalized())
			velocity = home_dir * _walk_speed
			move_and_slide()
			_face_vector(home_dir, true)
		else:
			velocity = Vector2.ZERO
			if not _tick_personality_idle(delta):
				_play_idle(facing_dir)
		return
	if wander_radius <= 0.0:
		velocity = Vector2.ZERO
		if not _tick_personality_idle(delta):
			_play_idle(facing_dir)
		return
	_move_timer -= delta
	if _move_timer <= 0.0:
		if global_position.distance_to(_wander_target) <= 4.0:
			var ang: float = _rng.randf_range(0.0, TAU)
			var dist: float = _rng.randf_range(8.0, wander_radius)
			_wander_target = _home_pos + Vector2.from_angle(ang) * dist
			_move_timer = _rng.randf_range(2.0, 4.2)
		else:
			_wander_target = global_position
			_move_timer = _rng.randf_range(1.2, 2.6)
	var delta_pos: Vector2 = _wander_target - global_position
	if delta_pos.length() > 3.0:
		var dir: Vector2 = _steer_around_characters(delta_pos.normalized())
		velocity = dir * 24.0
		move_and_slide()
		_face_vector(dir, true)
	else:
		velocity = Vector2.ZERO
		if not _tick_personality_idle(delta):
			_play_idle(facing_dir)


func get_current_activity() -> String:
	if behavior_override != null and bool(behavior_override.call(&"is_active")):
		return str(behavior_override.call(&"activity_text"))
	if _commuter_active:
		return _commuter_activity
	if _life_state != LifeState.NONE:
		if _life_mode == "night":
			return "Tidur di rumah"
		if _life_mode == "rain":
			var kind: String = str(_life_spot.get("kind", ""))
			if not bool(_life_spot.get("shelter", false)) and kind != "home" and kind != "inn":
				var lbl: String = str(_life_spot.get("label", ""))
				return ("%s (berpayung)" % lbl) if not lbl.is_empty() else "Berjalan berpayung di tengah hujan"
			return "Berteduh dari hujan"
		return str(_life_spot.get("label", ""))
	return str(_cur_slot.get("activity", ""))


func _is_sitting_now() -> bool:
	if _life_state != LifeState.NONE:
		return _life_seated
	if is_tavern_guest and not _tavern_walk_active and tavern_pose in ["sit", "sit_idle"]:
		return true
	if not _has_schedule or _is_raining or _has_danger:
		return false
	if not str(_cur_slot.get("pose", "")) in ["sit", "mend_net"]:
		return false
	var target: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2) + _target_jitter
	return global_position.distance_to(target) <= 8.0


func _refresh_schedule() -> void:
	var hour: float = (GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0) + _hour_offset
	var dow: int = GameStateStore.ref.day_of_week() if GameStateStore.ref != null else 0
	var next_slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(String(name), hour, dow)
	if next_slot.is_empty():
		return
	var slot_changed: bool = (
		str(next_slot.get("activity", "")) != str(_cur_slot.get("activity", ""))
		or (next_slot.get("pos", _home_local) as Vector2) != (_cur_slot.get("pos", _home_local) as Vector2)
	)
	if slot_changed:
		_cur_slot = next_slot
		_on_break = false
		_break_left = 0.0
		_patrol_idx = 0
		var next_pose: String = str(next_slot.get("pose", "idle"))
		var is_field_work: bool = next_pose in ["farm", "water", "chop_wood"]
		_patrol_wait = _rng.randf_range(5.8, 8.8) if is_field_work else 0.0
		_stuck_timer = 0.0
		_break_pause = 0.0
		_gave_up_target = Vector2(INF, INF)
		_progress_final = Vector2(INF, INF)
		_room_nudges = 0
		_work_timer = _rng.randf_range(0.15, 0.45) if is_field_work else _rng.randf_range(0.4, 1.8)
		_work_active = false
		_target_jitter = Vector2(_rng.randf_range(-6.0, 6.0), _rng.randf_range(-6.0, 6.0)) if (not next_pose in ["sit", "mend_net", "fish"] and not is_field_work) else Vector2.ZERO
	if _life != null and _life_state != LifeState.NONE:
		var expected_mode: String = _life_mode_for(hour)
		if expected_mode != _life_mode and not (_on_break and expected_mode == "" and _life_mode == "free"):
			_life_stop()
			_life_mode = expected_mode


func _process_schedule(delta: float) -> void:
	_schedule_timer -= delta
	if _schedule_timer <= 0.0 or _cur_slot.is_empty():
		_schedule_timer = SCHEDULE_REFRESH_INTERVAL
		_refresh_schedule()
	if _cur_slot.is_empty():
		return
	if _life != null and _process_life(delta):
		return
	_try_social_chatter(delta)
	_try_ambient_murmur(delta)
	var pose: String = str(_cur_slot.get("pose", "idle"))
	var target: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2) + _target_jitter
	var rain_keep_route: bool = _is_raining and not _is_guard() and _rain_behavior(_life_hour()) == &"umbrella_commuter" and pose != "sit"
	if _is_raining and not _is_guard() and not rain_keep_route:
		target = _home_pos
		pose = "idle"
	var wps: Array = _cur_slot.get("waypoints", []) as Array
	if (not _is_raining or rain_keep_route) and not wps.is_empty():
		var wp_idx: int = _patrol_idx % wps.size()
		target = _map_origin + (wps[wp_idx] as Vector2)
		if global_position.distance_to(target) <= 6.0 or _arrival_override(target):
			velocity = Vector2.ZERO
			var wp_facing: String = str(_cur_slot.get("facing", facing_dir))
			var wp_facings: Array = _cur_slot.get("wp_facing", []) as Array
			if not wp_facings.is_empty():
				wp_facing = str(wp_facings[wp_idx % wp_facings.size()])
			if pose == "patrol":
				if not _tick_personality_idle(delta):
					_play_idle(facing_dir)
			else:
				if _idle_active_clip.is_empty():
					facing_dir = wp_facing
				_play_schedule_pose(pose, facing_dir, delta)
			_patrol_wait -= delta
			if _patrol_wait <= 0.0:
				_patrol_idx = (_patrol_idx + 1) % wps.size()
				_gave_up_target = Vector2(INF, INF)
				_stuck_timer = 0.0
				_progress_fails = 0
				var is_night_guard: bool = _is_guard() and GameStateStore.ref != null and _get_time_period(GameStateStore.ref.world_hour) == &"night"
				if pose == "patrol":
					if is_night_guard:
						_patrol_wait = _rng.randf_range(2.6, 4.6)
						facing_dir = "left" if _rng.randf() < 0.5 else "right"
					else:
						_patrol_wait = _rng.randf_range(1.5, 3.0)
				elif pose in ["farm", "water", "chop_wood", "hang_fish"]:
					# Bertahan cukup lama di tiap petak / balok kayu agar beberapa ayunan kerja terlihat jelas
					_patrol_wait = _rng.randf_range(5.8, 8.8)
					_work_active = false
					_work_timer = 0.22
				else:
					_patrol_wait = _rng.randf_range(2.5, 4.5)
			return

	if not _walk_to(target, delta):
		return

	velocity = Vector2.ZERO
	if not pose in ["sit", "mend_net"] and _try_make_room():
		return
	if _try_work_shuffle(pose, delta):
		return
	var slot_facing: String = str(_cur_slot.get("facing", facing_dir))
	if _idle_active_clip.is_empty():
		facing_dir = slot_facing
	_play_schedule_pose(pose, facing_dir, delta)


func _play_schedule_pose(pose: String, slot_facing: String, delta: float) -> void:
	match pose:
		"sit":
			_reset_personality_idle()
			_play_pose_or_idle("sit", slot_facing)
		"farm":
			_run_timed_work("work_farm", slot_facing, delta, Color8(135, 185, 95), Vector2(-6, -4))
		"water":
			_run_timed_work("work_water", slot_facing, delta, Color8(120, 200, 245), Vector2(-6, -4))
		"forge":
			_run_timed_work("work_forge", slot_facing, delta, Color8(255, 185, 65), Vector2(-10, -10))
		"sell":
			_run_timed_work("work_sell", slot_facing, delta, Color.TRANSPARENT, Vector2.ZERO)
		"chop_wood":
			_run_timed_work("chop_wood", slot_facing, delta, Color8(212, 155, 99), Vector2(0, -8))
		"wave", "nod", "point", "carry", "carry_sack", "carry_basket", "carry_pack", "sweep", "talk_gesture", "read", "write", "eat", "drink", "give", "receive", "handshake", "lean", "stretch", "yawn", "clap", "cheer", "kneel", "pray", "fish", "cook", "pound_herbs", "lift_crate", "repair", "brush_horse", "hang_fish", "mend_net", "bow", "salute", "laugh", "cry", "cough", "sneeze", "sleep", "wake", "argue", "hug", "dance":
			_run_timed_work(pose, slot_facing, delta, Color.TRANSPARENT, Vector2.ZERO)
		_:
			if not _tick_personality_idle(delta):
				_play_idle(slot_facing)
	_tick_academy_study_feedback(delta, pose)


## Jalan menuju target (A* + hindari kerumunan + jeda menoleh). true = sudah sampai (velocity dinolkan).
func _walk_to(target: Vector2, delta: float) -> bool:
	var diff: Vector2 = target - global_position
	if not (diff.length() > 5.0 and _stuck_timer < 3.0 and not _arrival_override(target)):
		velocity = Vector2.ZERO
		_walk_ramp = 0.0
		return true
	_reset_personality_idle()
	# Tidak ada lagi berhenti-menoleh acak di tengah jalan (terlihat seperti robot macet); mulai jalan dengan percepatan singkat.
	_walk_ramp = minf(1.0, _walk_ramp + delta / WALK_RAMP_TIME)
	var move_goal: Vector2 = _next_astar_waypoint(target)
	var dir: Vector2 = (move_goal - global_position).normalized()
	if _stuck_timer > 0.5:
		dir = dir.rotated(0.65 * _steer_sign)
	dir = _steer_around_characters(dir)
	velocity = dir * _walk_speed * _crowd_slow * lerpf(0.35, 1.0, _walk_ramp)
	move_and_slide()
	if not _avoiding_cart:
		_track_progress(target, move_goal, delta)
		if global_position.distance_to(_last_pos) < 8.0 * delta:
			_stuck_timer += delta
			if _stuck_timer > 1.4:
				_steer_sign = -_steer_sign
				_astar_target = Vector2(INF, INF)
		else:
			_stuck_timer = 0.0
	else:
		_stuck_timer = 0.0
	_last_pos = global_position
	_face_vector(dir, true)
	return false


## Reset pelacak macet/kemajuan saat NPC berganti tujuan.
func _reset_goal_tracking() -> void:
	_stuck_timer = 0.0
	_break_pause = 0.0
	_gave_up_target = Vector2(INF, INF)
	_progress_final = Vector2(INF, INF)
	_room_nudges = 0
	_astar_target = Vector2(INF, INF)
	_last_pos = global_position


## Sudah dianggap sampai walau belum tepat di titik: tujuan ini sudah "dilepas" karena macet,
## atau titiknya sudah ditempati NPC lain dan kita berdiri di dekatnya (antre di sebelah, bukan menumpuk).
func _arrival_override(target: Vector2) -> bool:
	if _gave_up_target.distance_to(target) <= 2.0:
		return true
	if global_position.distance_to(target) > ARRIVE_NEAR:
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	_ensure_crowd_snapshot(tree)
	var my_id: int = get_instance_id()
	var cell: Vector2i = _crowd_cell_of(target)
	for cy: int in range(cell.y - 1, cell.y + 2):
		for cx: int in range(cell.x - 1, cell.x + 2):
			var bucket: Variant = _crowd_grid.get(Vector2i(cx, cy))
			if bucket == null:
				continue
			for idx: int in bucket as PackedInt32Array:
				if _crowd_ids[idx] != my_id and _crowd_pos[idx].distance_to(target) <= TARGET_OCCUPIED_RADIUS:
					return true
	return false


## Sudah tiba tapi ada NPC lain yang juga berdiri diam terlalu dekat (menumpuk) → yang ber-ID lebih besar
## menggeser titik tujuannya sedikit menjauh. Kembalikan true bila bergeser (mulai berjalan lagi).
func _try_make_room() -> bool:
	if _room_nudges >= MAKE_ROOM_MAX:
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	_ensure_crowd_snapshot(tree)
	var my_id: int = get_instance_id()
	var my_pos: Vector2 = global_position
	var center: Vector2i = _crowd_cell_of(my_pos)
	for cy: int in range(center.y - 1, center.y + 2):
		for cx: int in range(center.x - 1, center.x + 2):
			var bucket: Variant = _crowd_grid.get(Vector2i(cx, cy))
			if bucket == null:
				continue
			for idx: int in bucket as PackedInt32Array:
				var other_id: int = _crowd_ids[idx]
				if other_id == my_id or _crowd_moving[idx] != 0 or other_id > my_id:
					continue
				var away: Vector2 = my_pos - _crowd_pos[idx]
				if away.length() >= MAKE_ROOM_RADIUS:
					continue
				if away.length_squared() < 0.01:
					away = Vector2.from_angle(_rng.randf_range(0.0, TAU))
				_target_jitter += away.normalized() * MAKE_ROOM_STEP
				_room_nudges += 1
				_gave_up_target = Vector2(INF, INF)
				_stuck_timer = 0.0
				return true
	return false


## Macet = tidak makin dekat ke titik jalur (bukan sekadar tidak bergerak — menggesek tembok tetap "bergerak").
func _track_progress(final_target: Vector2, goal: Vector2, delta: float) -> void:
	if _progress_final.distance_to(final_target) > 2.0:
		_progress_final = final_target
		_progress_fails = 0
		_progress_goal = Vector2(INF, INF)
	var d: float = global_position.distance_to(goal)
	if _progress_goal.distance_to(goal) > 2.0:
		_progress_goal = goal
		_progress_best = d
		_progress_timer = 0.0
		return
	if d < _progress_best - 2.0:
		_progress_best = d
		_progress_timer = 0.0
		return
	_progress_timer = fmod(_progress_timer + delta, 3600.0)
	if _progress_timer < NO_PROGRESS_TIME:
		return
	_progress_timer = 0.0
	_progress_best = d
	_progress_fails += 1
	if global_position.distance_to(final_target) <= ARRIVE_NEAR or _progress_fails >= NO_PROGRESS_MAX_FAILS:
		_gave_up_target = final_target
		return
	_steer_sign = -_steer_sign
	_astar_target = Vector2(INF, INF)


func _steer_around_characters(desired_dir: Vector2) -> Vector2:
	if desired_dir.length_squared() < 0.001:
		return Vector2.ZERO
	var tree: SceneTree = get_tree()
	if tree == null:
		return desired_dir.normalized()
	var forward: Vector2 = desired_dir.normalized()
	var steering: Vector2 = Vector2.ZERO
	_crowd_slow = 1.0
	# Hanya tetangga di 3×3 sel grid kerumunan (snapshot sekali per frame) — bukan semua NPC di dunia.
	_ensure_crowd_snapshot(tree)
	var cart_avoid_dir: Vector2 = _compute_cart_avoidance(forward)
	var base_forward: Vector2 = cart_avoid_dir if cart_avoid_dir != Vector2.ZERO else forward
	var my_id: int = get_instance_id()
	var my_pos: Vector2 = global_position
	var center: Vector2i = _crowd_cell_of(my_pos)
	for cy: int in range(center.y - 1, center.y + 2):
		for cx: int in range(center.x - 1, center.x + 2):
			var bucket: Variant = _crowd_grid.get(Vector2i(cx, cy))
			if bucket == null:
				continue
			for idx: int in bucket as PackedInt32Array:
				var other_id: int = _crowd_ids[idx]
				if other_id == my_id:
					continue
				var other_pos: Vector2 = _crowd_pos[idx]
				steering += _character_avoidance(base_forward, other_pos, other_id, _crowd_radius[idx])
				# Ada orang tepat di depan & dekat → perlambat (antre), jangan menembus.
				var to_o: Vector2 = other_pos - my_pos
				var od: float = to_o.length()
				if od > 0.01 and od < 18.0 and base_forward.dot(to_o / od) > 0.7:
					_crowd_slow = minf(_crowd_slow, clampf((od - 8.0) / 10.0, 0.3, 1.0))
	if cart_avoid_dir != Vector2.ZERO:
		var cart_res: Vector2 = cart_avoid_dir + steering * 0.45
		if cart_res.dot(cart_avoid_dir) < 0.55:
			cart_res += cart_avoid_dir * (0.55 - cart_res.dot(cart_avoid_dir))
		return cart_res.normalized()
	if steering.length_squared() < 0.0001:
		return forward
	var result: Vector2 = forward + steering * CROWD_STEER_WEIGHT
	# NPC tetap maju menuju tujuan; hindari osilasi atau berbalik saat kerumunan rapat.
	if result.dot(forward) < 0.35:
		result += forward * (0.35 - result.dot(forward))
	return result.normalized()


func _pick_cart_sidestep_dir(my_pos: Vector2, cart_right: Vector2, lat_offset: float) -> Vector2:
	var side_sign: float = 1.0 if lat_offset >= 0.0 else -1.0
	if absf(lat_offset) < 2.5:
		side_sign = 1.0 if (get_instance_id() & 1) == 0 else -1.0
	var primary: Vector2 = cart_right * side_sign
	if not _point_free(my_pos + primary * 14.0) and _point_free(my_pos - primary * 14.0):
		return -primary
	return primary


func _compute_cart_avoidance(forward: Vector2) -> Vector2:
	_avoiding_cart = false
	if _crowd_carts.is_empty():
		return Vector2.ZERO
	var my_pos: Vector2 = global_position
	for hc: HorseCart in _crowd_carts:
		if not is_instance_valid(hc) or not hc.visible:
			continue
		if my_pos.distance_squared_to(hc.global_position) > CART_SCAN_RADIUS_SQ:
			continue
		var cart_fwd: Vector2 = hc.get_facing_vector()
		var cart_right: Vector2 = Vector2(-cart_fwd.y, cart_fwd.x)
		var body_c: Vector2 = hc.get_cart_body_center_global()
		var rel_body: Vector2 = my_pos - body_c
		var body_along: float = rel_body.dot(cart_fwd)
		var body_lat: float = rel_body.dot(cart_right)
		var body_dist: float = rel_body.length()
		var hull_dist: float = my_pos.distance_to(hc.closest_hull_point_global(my_pos))
		var in_core: bool = (absf(body_along) <= CART_BODY_HALF_LEN and absf(body_lat) < CART_BODY_HALF_WID) or hull_dist < CART_HULL_SAFE_DIST
		var in_outer: bool = (
			(absf(body_along) <= CART_BODY_HALF_LEN + CART_OUTER_MARGIN and absf(body_lat) < CART_BODY_HALF_WID + CART_OUTER_MARGIN)
			or body_dist <= CART_BODY_NEAR_DIST
			or hull_dist < CART_HULL_SAFE_DIST + CART_OUTER_MARGIN
		)
		if not in_core and not in_outer:
			continue
		var side_dir: Vector2 = _pick_cart_sidestep_dir(my_pos, cart_right, body_lat)
		if in_core:
			_avoiding_cart = true
			var tangent: Vector2 = forward - side_dir * minf(0.0, forward.dot(side_dir))
			return (side_dir * 1.45 + tangent * 0.35).normalized()
		var inward_dot: float = forward.dot(side_dir)
		if inward_dot < -0.10:
			_avoiding_cart = true
			var slide: Vector2 = forward - side_dir * inward_dot
			if slide.length_squared() < 0.05:
				if hc.is_active_traffic():
					_crowd_slow = minf(_crowd_slow, 0.35)
					return (-cart_fwd * 0.60 + side_dir * 0.80).normalized()
				var around_fwd: Vector2 = -cart_fwd if body_along < 0.0 else cart_fwd
				return (around_fwd * 0.85 + side_dir * 0.55).normalized()
			return (slide.normalized() * 0.85 + side_dir * 0.40).normalized()
	return Vector2.ZERO


func _try_sidestep_horse_cart() -> bool:
	if not visible or _is_talking or is_tavern_guest or _life_state == LifeState.INSIDE or _is_sitting_now():
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	_ensure_crowd_snapshot(tree)
	if _crowd_carts.is_empty():
		return false
	var my_pos: Vector2 = global_position
	for hc: HorseCart in _crowd_carts:
		if not is_instance_valid(hc) or not hc.visible:
			continue
		if my_pos.distance_squared_to(hc.global_position) > CART_SCAN_RADIUS_SQ:
			continue
		var cart_fwd: Vector2 = hc.get_facing_vector()
		var cart_right: Vector2 = Vector2(-cart_fwd.y, cart_fwd.x)
		var body_c: Vector2 = hc.get_cart_body_center_global()
		var rel_body: Vector2 = my_pos - body_c
		var body_along: float = rel_body.dot(cart_fwd)
		var body_lat: float = rel_body.dot(cart_right)
		var hull_dist: float = my_pos.distance_to(hc.closest_hull_point_global(my_pos))
		var in_push_box: bool = (absf(body_along) <= CART_BODY_HALF_LEN and absf(body_lat) < CART_PUSH_HALF_WID) or hull_dist < CART_PUSH_HALF_WID
		var rel_horse: Vector2 = my_pos - hc.global_position
		var horse_fwd: float = rel_horse.dot(cart_fwd)
		var horse_lat: float = rel_horse.dot(cart_right)
		var blocking_front_idle: bool = (
			hc.is_active_traffic()
			and (velocity.length_squared() < 4.0 or _social_pause > 0.0)
			and horse_fwd >= -8.0
			and horse_fwd <= 54.0
			and absf(horse_lat) < 25.0
		)
		if in_push_box or blocking_front_idle:
			_reset_personality_idle()
			_social_pause = 0.0
			_avoiding_cart = true
			var ref_lat: float = horse_lat if (blocking_front_idle and not in_push_box) else body_lat
			var side_dir: Vector2 = _pick_cart_sidestep_dir(my_pos, cart_right, ref_lat)
			velocity = side_dir * maxf(_walk_speed, 30.0)
			move_and_slide()
			_last_pos = global_position
			_face_vector(side_dir, true)
			return true
	return false


static func _crowd_cell_of(p: Vector2) -> Vector2i:
	return Vector2i(floori(p.x / CROWD_CELL), floori(p.y / CROWD_CELL))


static func _ensure_crowd_snapshot(tree: SceneTree) -> void:
	var frame: int = Engine.get_physics_frames()
	if frame == _crowd_frame:
		return
	_crowd_frame = frame
	_crowd_pos.clear()
	_crowd_ids.clear()
	_crowd_radius.clear()
	_crowd_moving.clear()
	_crowd_grid.clear()
	for other_node: Node in tree.get_nodes_in_group(&"npcs"):
		var other_npc: NpcActor = other_node as NpcActor
		if other_npc == null or not other_npc.visible or not other_npc.is_inside_tree():
			continue
		_crowd_add(other_npc.global_position, other_npc.get_instance_id(), NPC_PERSONAL_SPACE, other_npc.velocity.length_squared() > 1.0)
	for player_node: Node in tree.get_nodes_in_group(&"player"):
		var player_2d: Node2D = player_node as Node2D
		if player_2d == null or not player_2d.is_inside_tree():
			continue
		var player_body: CharacterBody2D = player_2d as CharacterBody2D
		_crowd_add(player_2d.global_position, player_2d.get_instance_id(), PLAYER_PERSONAL_SPACE, player_body != null and player_body.velocity.length_squared() > 1.0)
	_crowd_carts.clear()
	for cart_node: Node in tree.get_nodes_in_group(&"horse_carts"):
		var hc: HorseCart = cart_node as HorseCart
		if hc == null or not hc.visible or not hc.is_inside_tree():
			continue
		_crowd_carts.append(hc)


static func _crowd_add(p: Vector2, id: int, radius: float, moving: bool = false) -> void:
	var idx: int = _crowd_pos.size()
	_crowd_pos.append(p)
	_crowd_ids.append(id)
	_crowd_radius.append(radius)
	_crowd_moving.append(1 if moving else 0)
	var cell: Vector2i = _crowd_cell_of(p)
	var bucket: PackedInt32Array = _crowd_grid.get(cell, PackedInt32Array()) as PackedInt32Array
	bucket.append(idx)
	_crowd_grid[cell] = bucket


func _character_avoidance(forward: Vector2, other_pos: Vector2, other_id: int, radius: float) -> Vector2:
	var to_other: Vector2 = other_pos - global_position
	var distance: float = to_other.length()
	if distance <= 0.01 or distance >= radius:
		return Vector2.ZERO
	var toward: float = forward.dot(to_other / distance)
	if toward < -0.35:
		return Vector2.ZERO
	var strength: float = (1.0 - distance / radius) * clampf(toward + 0.45, 0.2, 1.0)
	var side_sign: float = -1.0 if get_instance_id() < other_id else 1.0
	var lateral: Vector2 = forward.orthogonal() * side_sign
	var away: Vector2 = -to_other / distance
	return (lateral * 0.8 + away * 0.35) * strength


func _try_social_chatter(delta: float) -> void:
	if _social_cooldown > 0.0 or _is_talking or not visible:
		return
	_social_check_timer -= delta
	if _social_check_timer > 0.0:
		return
	_social_check_timer = _rng.randf_range(1.6, 3.0)
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	for other: Node in tree.get_nodes_in_group(&"npcs"):
		if other == self or not (other is NpcActor):
			continue
		var peer: NpcActor = other as NpcActor
		if not peer.visible or peer._is_talking or peer._social_cooldown > 0.0 or peer._social_pause > 0.0:
			continue
		var peer_distance: float = global_position.distance_to(peer.global_position)
		if peer_distance <= 62.0:
			trigger_social_pair(peer)
			break


func trigger_social_pair(peer: NpcActor) -> void:
	if peer == null or not is_instance_valid(peer) or peer == self:
		return
	if not visible or _is_talking or not peer.visible or peer._is_talking:
		return
	var peer_distance: float = global_position.distance_to(peer.global_position)
	_social_pause = 2.6
	var response_pose: String = "nod"
	if peer_distance <= 36.0:
		var roll: float = _rng.randf()
		if roll < 0.45:
			_social_pose = "talk_gesture"
		elif roll < 0.8:
			_social_pose = "laugh"
		elif roll < 0.9:
			_social_pose = "handshake"
			response_pose = "handshake"
		else:
			_social_pose = "nod"
			response_pose = "talk_gesture"
	else:
		_social_pose = "wave" if _rng.randf() < 0.35 else "talk_gesture"
		response_pose = "wave" if _social_pose == "wave" else "nod"
	_social_cooldown = _rng.randf_range(12.0, 22.0)
	_face_vector(peer.global_position - global_position, false)
	var pair: Dictionary = _pick_social_banter_pair(peer)
	var away_sign: float = -1.0 if peer.global_position.x >= global_position.x else 1.0
	var shift_mag: float = 8.0 if (is_tavern_guest or peer.is_tavern_guest) else 26.0
	var shift_y: float = -6.0 if (is_tavern_guest or peer.is_tavern_guest) else -10.0
	_show_ambient_text(str(pair.get("ask", "Halo!")), pair.get("ask_emote", &"wave") as StringName, away_sign * shift_mag, shift_y)
	peer.receive_social_greeting(
		global_position,
		response_pose,
		str(pair.get("reply", "Halo juga!")),
		pair.get("reply_emote", &"laugh") as StringName,
		-away_sign * shift_mag
	)


func _pick_social_banter_pair(peer: NpcActor) -> Dictionary:
	var gs: GameStateStore = GameStateStore.ref
	var is_inn_night: bool = is_tavern_guest or peer.is_tavern_guest or (gs != null and gs.is_indoor and (gs.current_map.contains("inn") or gs.current_map.contains("kinn")))
	var pairs: Array[Dictionary] = []
	if is_inn_night:
		pairs = [
			{"ask": "Lelah seharian kerja, akhirnya santai!", "ask_emote": &"tea", "reply": "Aroma teh hangatnya pas sekali!", "reply_emote": &"laugh"},
			{"ask": "Kudengar harga gandum di kota naik lagi.", "ask_emote": &"wave", "reply": "Pantas porsi supnya makin kecil.", "reply_emote": &"tea"},
			{"ask": "Lentera di jalan kok cepat redup, ya?", "ask_emote": &"star", "reply": "Minyaknya sama, nyalanya beda. Entahlah.", "reply_emote": &"idea"},
			{"ask": "Hujan atau cerah, tempat ini selalu hangat.", "ask_emote": &"music", "reply": "Setuju. Satu teh lagi, ah.", "reply_emote": &"tea"},
			{"ask": "Kafilah selatan katanya tertahan lagi.", "ask_emote": &"alert", "reply": "Jalan Raya Lama makin rawan monster.", "reply_emote": &"alert"},
		]
	elif _is_raining:
		pairs = [
			{"ask": "Hujannya awet sekali hari ini!", "ask_emote": &"rain", "reply": "Untung payungku sudah siap.", "reply_emote": &"rain"},
			{"ask": "Hati-hati, jalanan jadi licin!", "ask_emote": &"rain", "reply": "Enaknya nanti minum teh hangat.", "reply_emote": &"tea"},
			{"ask": "Berteduh sebentar dulu di sini, yuk!", "ask_emote": &"rain", "reply": "Iya, aroma tanah basahnya enak.", "reply_emote": &"laugh"},
			{"ask": "Atap gudang bocor lagi, nih.", "ask_emote": &"rain", "reply": "Nanti kubantu tambal kalau reda.", "reply_emote": &"heart"},
			{"ask": "Untung hujan, sumur jadi penuh.", "ask_emote": &"rain", "reply": "Asal jangan banjir lagi saja.", "reply_emote": &"laugh"},
		]
	else:
		var prof_a: StringName = _get_profession_id()
		var prof_b: StringName = peer._get_profession_id()
		if prof_a == &"guard" or prof_b == &"guard":
			pairs = [
				{"ask": "Gerbang hari ini aman terkendali.", "ask_emote": &"star", "reply": "Terima kasih sudah berjaga!", "reply_emote": &"wave"},
				{"ask": "Ada laporan mencurigakan di luar?", "ask_emote": &"wave", "reply": "Sejauh ini tenang. Semoga tetap begitu.", "reply_emote": &"laugh"},
				{"ask": "Giliran ronda malam ini siapa?", "ask_emote": &"alert", "reply": "Aku. Bawakan teh, ya.", "reply_emote": &"tea"},
			]
		elif prof_a == &"scholar" and prof_b == &"scholar":
			pairs = [
				{"ask": "Mantramu tadi sudah jauh lebih stabil!", "ask_emote": &"magic", "reply": "Masih perlu banyak latihan lagi.", "reply_emote": &"smile"},
				{"ask": "Sudah baca catatan baru di Arsip?", "ask_emote": &"book", "reply": "Belum, nanti sore kita ke sana!", "reply_emote": &"idea"},
				{"ask": "Jam pasir ujian tadi bikin deg-degan!", "ask_emote": &"alert", "reply": "Untung semua bab sempat kuringkas.", "reply_emote": &"smile"},
				{"ask": "Nanti malam lihat rasi di Kolam Bintang yuk!", "ask_emote": &"constellation", "reply": "Ayo, sekalian bawa buku peta langit!", "reply_emote": &"book"},
				{"ask": "Tunas herba di kebun barat makin subur ya.", "ask_emote": &"herb", "reply": "Gembor birunya dipakai terus pagi tadi!", "reply_emote": &"laugh"},
			]
		else:
			pairs = [
				{"ask": "Kabar baik hari ini?", "ask_emote": &"wave", "reply": "Lumayan! Cuaca mendukung sekali.", "reply_emote": &"laugh"},
				{"ask": "Mau ke alun-alun nanti sore?", "ask_emote": &"wave", "reply": "Boleh, sekalian duduk santai.", "reply_emote": &"tea"},
				{"ask": "Hasil panen dan pancing minggu ini lumayan.", "ask_emote": &"star", "reply": "Syukurlah. Asal tak ditagih separuh.", "reply_emote": &"heart"},
			]
			pairs.append_array(NpcWorldSim.thread_banter_pairs(_ambient_region(), gs.story_stage if gs != null else 0))
			if _is_trade_chatter_speaker() or peer._is_trade_chatter_speaker():
				var live_trade: String = get_live_trade_chatter_line(_ambient_region())
				if not live_trade.is_empty():
					var is_alert_trade: bool = live_trade.contains("tertahan") or live_trade.contains("terhadang") or live_trade.contains("tersendat") or live_trade.contains("kritis")
					var reply_txt: String = "Semoga pengawal jalur segera membukanya." if is_alert_trade else "Pantas lapak dan gerbang ramai membicarakannya."
					pairs.append({
						"ask": live_trade,
						"ask_emote": &"alert" if is_alert_trade else &"star",
						"reply": reply_txt,
						"reply_emote": &"wave" if is_alert_trade else &"smile",
					})
		if _count_defeated_bosses() >= 1:
			var hero: String = gs.player_name if gs != null and not gs.player_name.is_empty() else "Arka"
			pairs.append({"ask": "Tadi %s bantu angkat karung di gerbang." % hero, "ask_emote": &"star", "reply": "Anak itu tak banyak omong, tapi rajin.", "reply_emote": &"smile"})
		if gs != null and gs.is_market_day():
			pairs.append({"ask": "Hari Pasar selalu paling ramai, ya!", "ask_emote": &"star", "reply": "Ramai, tapi harga gandum tetap mencekik.", "reply_emote": &"laugh"})
		elif gs != null and not gs.is_academy_study_day() and (prof_a == &"scholar" or prof_b == &"scholar"):
			pairs.append({"ask": "Akhir pekan kampus akhirnya tiba!", "ask_emote": &"tea", "reply": "Waktunya santai di kafe dan Kolam Bintang.", "reply_emote": &"laugh"})
	return pairs[_rng.randi_range(0, pairs.size() - 1)]


func _try_ambient_murmur(delta: float) -> void:
	if _is_talking or not visible or _ambient_timer > 0.0:
		return
	_murmur_cooldown -= delta
	if _murmur_cooldown > 0.0:
		return
	_murmur_cooldown = _rng.randf_range(16.0, 28.0)
	if not _is_raining and _is_trade_chatter_speaker():
		var prof_m: StringName = _get_profession_id()
		var trade_chance: float = 0.45 if prof_m in [&"merchant", &"courier"] else 0.30
		if _rng.randf() < trade_chance:
			var trade_murmur: String = get_live_trade_chatter_line(_ambient_region())
			if not trade_murmur.is_empty():
				var trade_emote: StringName = &""
				if trade_murmur.contains("tertahan") or trade_murmur.contains("terhadang") or trade_murmur.contains("tersendat") or trade_murmur.contains("kritis"):
					trade_emote = &"alert"
				elif trade_murmur.contains("Hari Pasar") or trade_murmur.contains("baru tiba") or trade_murmur.contains("baru merapat"):
					trade_emote = &"star"
				_show_ambient_text(trade_murmur, trade_emote)
				return
	var pool: Array[String] = _get_ambient_pool()
	if not pool.is_empty():
		if _is_raining and _rng.randf() < 0.15:
			_social_pose = "cough"
			_social_pause = 1.2
		elif _rng.randf() < 0.08:
			_social_pose = "sneeze"
			_social_pause = 1.0
		_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)])


func _get_profession_id() -> StringName:
	var n: String = String(name)
	if n.contains("Penjaga") or n.contains("Prajurit"):
		return &"guard"
	if n.contains("GuruTuaAkademi") or n.contains("GuruLestari") or n.contains("MuridAkademi") or n.contains("Arsiparis") or n.contains("MasterArena") or n.contains("Pelajar") or n.contains("Sarjana"):
		return &"scholar"
	if n.contains("BuRina") or n.contains("BuLaras") or npc_name_key == "npc_inn_name" or npc_name_key == "npc_laras":
		return &"innkeeper"
	if n.contains("BudiKurir") or n.contains("Kurir") or n.contains("Pengelana") or n.contains("Musafir") or npc_name_key == "npc_courier":
		return &"courier"
	if n.contains("PakDarto") or n.contains("BuLastri") or npc_name_key == "npc_farmer_name" or npc_name_key == "npc_lastri_name":
		return &"farmer"
	if n in ["NelayanTua", "PenjemurIkan", "PembetulJala"]:
		return &"fisher"
	if n.contains("PakTarma") or n.contains("TukangKayu") or n == "Sambo" or npc_name_key == "npc_lumberjack_name":
		return &"lumberjack"
	if n.contains("PakBesi") or n.contains("PandaiBesi") or npc_name_key == "npc_smith_name" or npc_name_key == "npc_blacksmith_name" or npc_name_key == "npc_city_smith" or shop_id == &"blacksmith" or shop_id == &"city_smith":
		return &"blacksmith"
	if n.contains("BuSari") or n.contains("Pedagang") or npc_name_key == "npc_merchant_name" or shop_id != &"":
		return &"merchant"
	if n.contains("TetuaBram") or npc_name_key == "npc_elder_name":
		return &"elder"
	return &"villager"


func _is_guard() -> bool:
	return _get_profession_id() == &"guard"


func _get_time_period(hour: float) -> StringName:
	var h: float = fposmod(hour, 24.0)
	if h >= 5.0 and h < 11.0:
		return &"morning"
	if h >= 11.0 and h < 15.0:
		return &"noon"
	if h >= 15.0 and h < 19.0:
		return &"afternoon"
	return &"night"


func _count_defeated_bosses() -> int:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return 0
	var count: int = 0
	if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_gking", false)) or bool(gs.flags.get("boss_goblin_king", false)):
		count += 1
	for flag_name: String in ["boss_golemk", "boss_witch", "boss_kryos"]:
		if bool(gs.flags.get(flag_name, false)):
			count += 1
	return count


func _get_low_hp_greeting() -> String:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.max_hp <= 0 or gs.hp > int(float(gs.max_hp) * 0.35):
		return ""
	var prof: StringName = _get_profession_id()
	if prof == &"innkeeper":
		return "Mampir ke penginapan kalau butuh istirahat!"
	if prof == &"merchant":
		return "Butuh ramuan penyembuh? Mampir ke warung!"
	if prof == &"guard":
		return "Duduk dulu di pos. Ada air dan perban."
	if prof == &"elder":
		return "Lukamu harus diobati dulu, Nak. Jangan memaksakan diri."
	return "Lukamu tampak parah, istirahatlah!"


## Wilayah tempat NPC ini berada (interior dipetakan ke wilayah induk) untuk memilih rumor yang pas.
func _ambient_region() -> StringName:
	if not _life_map_id.is_empty():
		return NpcWorldSim.resolve_region(StringName(_life_map_id))
	var root: Node2D = _find_map_root() if is_inside_tree() else null
	if root != null:
		var map_base: String = root.scene_file_path.get_file().get_basename()
		if not map_base.is_empty() and map_base != "benua_full":
			return NpcWorldSim.resolve_region(StringName(map_base))
	var pos_reg: StringName = WorldLayout.region_at(global_position)
	if pos_reg != &"":
		return NpcWorldSim.resolve_region(pos_reg)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null:
		var cur_id: StringName = WorldLayout.id_from_path(gs.current_map)
		if cur_id != &"" and cur_id != &"benua_full":
			return NpcWorldSim.resolve_region(cur_id)
	return &""


## Pengakuan warga yang membumi seiring makin banyak bahaya besar yang dilalui bersama (tanpa pemujaan pahlawan).
func _get_reputation_lines(prof: StringName, boss_count: int) -> Array[String]:
	var out: Array[String] = []
	if boss_count >= 2:
		match prof:
			&"blacksmith":
				out.append("Bilahmu penuh gores, tapi tak retak. Kamu merawatnya dengan baik.")
			&"guard":
				out.append("Terima kasih sudah membantu di jalur berbahaya. Pos kami jadi lebih ringan.")
			&"elder", &"scholar":
				out.append("Kamu tekun mencari jawaban. Jarang ada yang mau bertanya sejauh itu.")
			&"innkeeper":
				out.append("Kamar ujung sudah kusiapkan. Kamu kelihatan butuh tidur panjang.")
			&"merchant":
				out.append("Ramuan buat perjalananmu sudah kusisihkan di rak depan.")
			&"farmer":
				out.append("Kalau lewat ladang, mampir. Ada ubi rebus buatmu.")
			&"fisher":
				out.append("Kamu yang bantu warga di hulu itu, kan? Duduk, ikan bakarnya cukup.")
			&"lumberjack":
				out.append("Tanganmu sudah kapalan, ya. Kerja keras memang begitu.")
			&"courier":
				out.append("Kabar soal bantuanmu sampai juga ke kota. Pelan-pelan, tapi sampai.")
			_:
				out.append("Kamu yang sering bantu warga itu, kan? Mampir kalau lewat.")
	if boss_count >= 4:
		match prof:
			&"elder", &"scholar":
				out.append("Jangan pikul semuanya sendirian. Banyak orang ikut menanggung.")
			&"guard":
				out.append("Kalau jalurmu berbahaya lagi, bilang saja. Kami bisa kirim orang.")
			&"blacksmith":
				out.append("Bawa bilahmu ke sini kapan pun. Bilah yang dipakai kerja keras pantas dirawat.")
			_:
				out.append("Kata orang, kamu tak pernah bergerak sendirian. Itu yang bikin warga percaya.")
	return out


## Menyusun maksimal 2 balon ucapan ambient singkat dari 14 flag cabang Hexa-Quest yang aktif, sesuai profesi.
## Kosong saat 0 flag aktif sehingga kolam ucapan baseline 100% identik.
func _get_hexa_branch_barks(gs: GameStateStore, prof: StringName) -> Array[String]:
	var out: Array[String] = []
	if gs == null or gs.flags.is_empty():
		return out
	var lines: Array[String] = []
	for flag_key: String in HEXA_BARK_FLAG_ORDER:
		if not bool(gs.flags.get(flag_key, false)):
			continue
		var by_prof: Dictionary = HEXA_BRANCH_BARKS.get(flag_key, {}) as Dictionary
		var line: String = str(by_prof.get(String(prof), by_prof.get("_default", "")))
		if not line.is_empty():
			lines.append(line)
	if lines.is_empty():
		return out
	var start: int = posmod(maxi(1, gs.world_day) - 1 + absi(String(name).hash() % 7), lines.size())
	out.append(lines[start])
	if lines.size() > 1:
		out.append(lines[(start + 1) % lines.size()])
	return out


static func _spoken_commodity_name(item_id: StringName) -> String:
	if TRADE_COMMODITY_SPOKEN.has(item_id):
		return str(TRADE_COMMODITY_SPOKEN[item_id])
	return ItemDatabase.display_name(item_id).to_lower()


static func _canonical_trade_region(region_id: StringName) -> StringName:
	if region_id == &"":
		return &""
	if TRADE_REGION_ALIASES.has(region_id):
		return TRADE_REGION_ALIASES[region_id] as StringName
	var resolved: StringName = NpcWorldSim.resolve_region(region_id)
	if TRADE_REGION_ALIASES.has(resolved):
		return TRADE_REGION_ALIASES[resolved] as StringName
	return resolved


static func _trade_corridor_regions(reg: StringName) -> Array[StringName]:
	var out: Array[StringName] = []
	if reg == &"":
		return out
	out.append(reg)
	match reg:
		&"kpermukiman":
			out.append(&"kpasar")
			out.append(&"kgate")
		&"kakademi":
			out.append(&"kpasar")
		&"kbawah":
			out.append(&"kpasar")
		&"meadow":
			out.append(&"road")
			out.append(&"village")
		&"forest":
			out.append(&"village")
			out.append(&"river")
	return out


static func _spoken_fleet_corridor(fleet_id: StringName) -> String:
	match fleet_id:
		&"kafilah_poros_barat":
			return "jalur barat"
		&"kafilah_lumbung_barat":
			return "jalur lumbung barat"
		&"kafilah_kebun_rempah":
			return "jalur tengah"
		&"kafilah_timur_mahesa":
			return "jalur timur"
		&"kafilah_kerajaan":
			return "jalan raya timur"
		&"tongkang_sungai_senja":
			return "alur Sungai Senja"
		&"perahu_teluk_pesisir":
			return "perairan pesisir"
		_:
			return "jalur niaga"


func _is_trade_chatter_speaker() -> bool:
	if _commuter_active:
		return true
	var prof: StringName = _get_profession_id()
	if prof in [&"elder", &"scholar"]:
		return false
	var key_name: String = String(name)
	if key_name in [
		"PendetaElian",
		"PendetaKatedral",
		"Arsiparis",
		"PertapaSura",
		"PenjagaNila",
		"Lina",
		"PengawasGelanggang",
		"MasterArena",
	]:
		return false
	return true


func _collect_live_trade_chatter_lines(region_id: StringName, urgent_only: bool = false) -> Array[String]:
	var crisis_lines: Array[String] = []
	var event_lines: Array[String] = []
	var ambient_lines: Array[String] = []
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return crisis_lines
	var raw_reg: StringName = region_id if region_id != &"" else _ambient_region()
	var reg: StringName = _canonical_trade_region(raw_reg)
	if reg == &"" or (gs.story_stage == 7 and reg == &"village"):
		return crisis_lines
	if gs.transport_sim == null or gs.economy_sim == null:
		gs._ensure_world_sims()
	var tsim: WorldTransportSim = gs.transport_sim
	var esim: WorldEconomySim = gs.economy_sim
	var corridor: Array[StringName] = _trade_corridor_regions(reg)
	var prof: StringName = _get_profession_id()
	var market_day: bool = gs.is_market_day()

	if tsim != null:
		var fleet_states: Array[Dictionary] = tsim.get_all_fleet_states()
		for st: Dictionary in fleet_states:
			var orig: StringName = _canonical_trade_region(st.get("origin", &"") as StringName)
			var dst: StringName = _canonical_trade_region(st.get("dest", &"") as StringName)
			var stops_arr: Array = st.get("stops", []) as Array
			var touches_corridor: bool = corridor.has(orig) or corridor.has(dst)
			if not touches_corridor:
				for sp_v: Variant in stops_arr:
					var sp_reg: StringName = _canonical_trade_region(StringName(str(sp_v)))
					if corridor.has(sp_reg):
						touches_corridor = true
						break
			if not touches_corridor:
				continue

			var fid: StringName = st.get("id", &"") as StringName
			var mode: StringName = st.get("mode", &"cart") as StringName
			var status: StringName = st.get("status", &"en_route") as StringName
			var going_fwd: bool = bool(st.get("going_forward", true))
			var wait_h: float = float(st.get("wait_hours", 0.0))
			var progress: float = float(st.get("progress", 0.5))
			var cargo_arr: Array = st.get("cargo_items", []) as Array
			var lead_item: StringName = StringName(str(cargo_arr[0])) if not cargo_arr.is_empty() else &"wheat_sack"
			var cargo_name: String = _spoken_commodity_name(lead_item)
			var corridor_lbl: String = _spoken_fleet_corridor(fid)
			var veh_lead: String = "Perahu" if mode == &"boat" else "Kafilah"
			var veh_alt: String = "Tongkang" if fid == &"tongkang_sungai_senja" else ("Perahu" if mode == &"boat" else "Gerobak")

			if status == &"disrupted":
				crisis_lines.append("%s %s tertahan di %s!" % [veh_lead, cargo_name, corridor_lbl])
				if prof == &"merchant":
					crisis_lines.append("Kiriman %s belum masuk, %s terhadang di %s!" % [cargo_name, veh_alt.to_lower(), corridor_lbl])
				elif prof == &"guard":
					crisis_lines.append("Ada hambatan di %s, %s %s belum lolos." % [corridor_lbl, veh_alt.to_lower(), cargo_name])
				else:
					crisis_lines.append("Kabarnya kiriman %s tersendat di %s!" % [cargo_name, corridor_lbl])
			elif wait_h > 0.0 or status == &"unloading":
				var at_reg: StringName = orig if going_fwd else dst
				if at_reg == reg:
					if mode == &"boat":
						event_lines.append("%s %s baru merapat di dermaga!" % [veh_alt, cargo_name])
					else:
						event_lines.append("Gerobak %s baru tiba di gerbang!" % cargo_name)
						event_lines.append("Kuli sedang membongkar muatan %s yang baru tiba!" % cargo_name)
				else:
					var at_lbl: String = ContinentGeography.canonical_region_name(String(at_reg))
					ambient_lines.append("%s %s sedang bongkar muat di %s." % [veh_alt, cargo_name, at_lbl])
			elif status == &"delayed_rain":
				if mode == &"boat":
					ambient_lines.append("Hujan menahan laju %s %s di %s." % [veh_alt.to_lower(), cargo_name, corridor_lbl])
				else:
					ambient_lines.append("Jalan basah bikin gerobak %s dari %s melambat." % [cargo_name, corridor_lbl])
			elif status == &"en_route":
				var target_reg: StringName = dst if going_fwd else orig
				var leg_prog: float = progress if going_fwd else (1.0 - progress)
				if target_reg == reg and leg_prog >= 0.78:
					if mode == &"boat":
						event_lines.append("%s %s sudah tampak mendekati dermaga!" % [veh_alt, cargo_name])
					else:
						event_lines.append("Gerobak %s sudah dekat dari gerbang!" % cargo_name)
				elif target_reg == reg:
					ambient_lines.append("%s %s sedang bergerak menuju kemari." % [veh_alt, cargo_name])
				else:
					var dst_lbl: String = ContinentGeography.canonical_region_name(String(target_reg))
					ambient_lines.append("%s %s sedang melintas di %s menuju %s." % [veh_alt, cargo_name, corridor_lbl, dst_lbl])

	if esim != null:
		for item_id: StringName in WorldEconomySim.TRADE_COMMODITIES:
			var lvl: int = esim.get_supply_level(reg, item_id, gs.flags)
			var item_lbl: String = _spoken_commodity_name(item_id)
			if lvl <= -2:
				crisis_lines.append("Pasar sedang mencari %s hari ini!" % item_lbl)
				if prof == &"merchant":
					crisis_lines.append("Stok %s kritis, pasokan baru pasti langsung diborong!" % item_lbl)
				elif prof == &"innkeeper":
					crisis_lines.append("Persediaan %s di dapur menipis sekali hari ini." % item_lbl)
				else:
					crisis_lines.append("Banyak warga mencari %s, stoknya sedang mendesak!" % item_lbl)
			elif lvl == -1:
				if market_day:
					event_lines.append("Hari Pasar ramai, %s paling dicari pembeli hari ini!" % item_lbl)
				else:
					ambient_lines.append("Pasokan %s di lapak agak kurang hari ini." % item_lbl)
			elif lvl >= 1:
				if market_day:
					event_lines.append("Hari Pasar! Stok %s melimpah dengan harga bersahabat!" % item_lbl)
				elif lvl >= 2:
					ambient_lines.append("Hasil %s setempat sedang melimpah pekan ini." % item_lbl)

	if market_day:
		event_lines.append("Hari Pasar tiba, keluar-masuk gerobak niaga makin ramai!")

	if urgent_only:
		if not crisis_lines.is_empty():
			return crisis_lines
		return event_lines
	if not crisis_lines.is_empty():
		return crisis_lines
	if not event_lines.is_empty():
		return event_lines
	if ambient_lines.is_empty() and tsim != null:
		var summary_ln: String = tsim.get_summary_line_for_region(reg)
		if not summary_ln.is_empty():
			ambient_lines.append(summary_ln)
	return ambient_lines


## Menghasilkan 1 kalimat gumaman pendek Bahasa Indonesia yang reaktif terhadap status live
## armada kafilah/perahu (`transport_sim`) dan pasokan komoditas wilayah (`economy_sim`),
## murni untuk ambient speech bubble tanpa menimpa dialog cerita/misi `DialogueData`.
func get_live_trade_chatter_line(region_id: StringName = &"") -> String:
	var candidates: Array[String] = _collect_live_trade_chatter_lines(region_id, false)
	if candidates.is_empty():
		return ""
	var pick_idx: int = _rng.randi_range(0, candidates.size() - 1)
	return candidates[pick_idx]


func _get_ambient_pool() -> Array[String]:
	var prof: StringName = _get_profession_id()
	var raw: Array = PROFESSION_GREETINGS.get(prof, PROFESSION_GREETINGS[&"villager"]) as Array
	var pool: Array[String] = []
	for item: Variant in raw:
		pool.append(str(item))
	var gs: GameStateStore = GameStateStore.ref
	var region: StringName = _ambient_region()
	var layer: StringName = NpcWorldSim.region_layer(region)
	# Malam serbuan (Bab 1B): warga Desa Lumina hanya sempat berseru panik, bukan basa-basi.
	if gs != null and gs.story_stage == 7 and region == &"village":
		var raid: Array[String] = ["Masuk rumah! Palang pintunya!", "Jangan dekati lumbung, ada orang asing di sana!"]
		if prof == &"guard":
			raid.append("Tahan sisi timur! Jangan biarkan mereka ke lumbung!")
		else:
			raid.append("Anak-anak, ke rumah Tetua! Cepat!")
		return raid
	if gs != null:
		var period: StringName = _get_time_period(gs.world_hour)
		var time_raw: Array = TIME_GREETINGS.get(period, []) as Array
		for t_item: Variant in time_raw:
			pool.append(str(t_item))
		if prof == &"guard" and period == &"night":
			pool.append("Malam tenang di pos jaga.")
			pool.append("Tetap siaga hingga fajar.")
		if gs.story_stage == 0:
			pool.append("Kabarnya bandit mendirikan markas di dalam hutan.")
		elif gs.story_stage in [1, 2]:
			pool.append("Semoga Teguh dan pemburu baik-baik saja di hutan.")
		elif gs.story_stage >= 15:
			pool.append("Perjalanan ke Kota Lumina penuh tantangan.")
		if bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("boss_goblin_king", false)) or bool(gs.flags.get("boss_gking", false)):
			pool.append("Hutan jauh lebih aman setelah Kapten Bandit tumbang!")
		if bool(gs.flags.get("boss_golemk", false)):
			pool.append("Gema dari Gua Batu akhirnya tenang.")
		if bool(gs.flags.get("boss_witch", false)):
			pool.append("Kabut Rawa Senja terasa jauh lebih ringan.")
		if bool(gs.flags.get("boss_kryos", false)):
			pool.append("Badai Puncak Beku kini mereda.")
		if npc_name_key == "npc_hunter_name":
			var q_bandits: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
			if not q_bandits.is_empty() and not QuestDatabase.is_completed(q_bandits, {"flags": gs.flags}):
				pool.append("Kelompok bandit masih berkeliaran di dalam hutan.")
			else:
				pool.append("Hutan jauh lebih tenang sejak pimpinan mereka tumbang.")
		elif npc_name_key == "npc_teguh_name" and gs.story_stage == 0:
			pool.append("Arus Sungai Senja mulai tenang, tapi tetap waspada.")
		# Rumor wilayah & riak 3 Benang Merah (harga gandum, gerobak Serikat, lumut & kristal meredup).
		pool.append_array(NpcWorldSim.region_rumors(region, gs.story_stage, gs.flags))
		pool.append_array(_get_hexa_branch_barks(gs, prof))
		if _is_trade_chatter_speaker():
			var trade_lines: Array[String] = _collect_live_trade_chatter_lines(region, false)
			if not trade_lines.is_empty():
				var t_start: int = posmod(maxi(1, gs.world_day) + absi(String(name).hash() % 11), trade_lines.size())
				pool.append(trade_lines[t_start])
				if trade_lines.size() > 1:
					pool.append(trade_lines[(t_start + 1) % trade_lines.size()])
		if is_commuter():
			pool.append_array(NpcWorldSim.commuter_barks(StringName(name), gs.story_stage, gs.flags, gs.is_market_day(), _is_raining))
		var low_hp_msg: String = _get_low_hp_greeting()
		if not low_hp_msg.is_empty():
			pool.append(low_hp_msg)
		pool.append_array(_get_reputation_lines(prof, _count_defeated_bosses()))
	if _is_raining:
		pool.append("Hujan deras, ayo berteduh!")
		if _is_under_open_shelter():
			pool.append("Enak berteduh di sini sambil menunggu hujan reda.")
		elif _umbrella != null and _umbrella.visible:
			pool.append("Untung bawa payung, jalanan mulai tergenang.")
		match layer:
			&"desa":
				pool.append("Semoga hujan ini tak merusak bibit yang baru ditanam.")
			&"kota":
				pool.append("Selokan Kota Bawah pasti meluap lagi.")
			&"liar":
				pool.append("Jalan setapak jadi lumpur. Monster suka keluar kalau begini.")
		if prof == &"guard":
			pool.append("Hujan begini, penyusup gampang lolos. Mata harus awas.")
	if gs != null and gs.is_market_day():
		pool.append("Selamat Hari Pasar! Ramai sekali suasana hari ini.")
		match layer:
			&"kota":
				pool.append("Hari Pasar ramai, tapi lapak tepung paling cepat habis.")
			&"desa":
				pool.append("Hari Pasar, gerobak ke kota berangkat subuh tadi.")
		if prof == &"merchant":
			pool.append("Hari Pasar! Harga pas, takaran jujur.")
	return pool


func _update_perception() -> void:
	var previously_had_danger: bool = _has_danger
	_was_raining = _is_raining
	_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	if _is_raining != _was_raining:
		_stuck_timer = 0.0
		_astar_target = Vector2(INF, INF)
		_work_active = false
	_has_danger = false
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var best_d: float = DANGER_RADIUS * DANGER_RADIUS
	for en_node: Node in tree.get_nodes_in_group(&"enemies"):
		if not (en_node is Node2D):
			continue
		var en: Node2D = en_node as Node2D
		if not en.visible or int(en.get("hp")) <= 0:
			continue
		var d2: float = global_position.distance_squared_to(en.global_position)
		if d2 < best_d:
			best_d = d2
			_danger_pos = en.global_position
			_has_danger = true
	if _has_danger and not previously_had_danger:
		_fear_reaction_timer = 0.65
	elif not _has_danger:
		_fear_reaction_timer = 0.0


func _react_to_danger(delta: float) -> void:
	if _is_guard():
		velocity = Vector2.ZERO
		_face_vector(_danger_pos - global_position, false)
		_guard_stance_timer -= delta
		if _guard_stance_timer <= 0.0:
			_guard_stance_timer = _rng.randf_range(1.1, 1.8)
			if _pixel_rig != null:
				_pixel_rig.playback_speed = 1.0
				_pixel_rig.play("chop")
			elif _rig != null:
				_rig.call("play_attack_step", 0, 1.1)
		if _ambient_timer <= 0.0:
			_show_ambient_text("Siaga!")
		return
	if _fear_reaction_timer > 0.0:
		_fear_reaction_timer = maxf(0.0, _fear_reaction_timer - delta)
		velocity = Vector2.ZERO
		_face_vector(_danger_pos - global_position, false)
		_play_pose_or_idle("fear", facing_dir)
		if _ambient_timer <= 0.0:
			_show_ambient_text("Awas monster!")
		return
	var away: Vector2 = global_position - _danger_pos
	var home_diff: Vector2 = _home_pos - global_position
	var home_is_safer: bool = _home_pos.distance_to(_danger_pos) >= global_position.distance_to(_danger_pos) - 4.0
	if home_is_safer and home_diff.length() <= 7.0:
		velocity = Vector2.ZERO
		_face_vector(_danger_pos - global_position, false)
		_play_pose_or_idle("shelter", facing_dir)
		return
	var dir: Vector2 = home_diff.normalized() if home_is_safer and home_diff.length_squared() > 1.0 else (away.normalized() if away.length_squared() > 1.0 else Vector2.DOWN)
	velocity = dir * 42.0
	move_and_slide()
	_face_vector(dir, true)
	if _ambient_timer <= 0.0:
		_show_ambient_text("Awas monster!")


func _next_astar_waypoint(target: Vector2) -> Vector2:
	if _astar_retry > 0.0:
		_astar_retry = maxf(0.0, _astar_retry - get_physics_process_delta_time())
	var target_changed: bool = _astar_target.distance_to(target) > 16.0
	if target_changed or (_astar_path.is_empty() and _astar_retry <= 0.0):
		if _take_astar_budget():
			_recompute_astar(target)
			if _astar_path.is_empty():
				# Tidak ada jalur: jangan hitung ulang tiap frame — jalan lurus dulu, coba lagi nanti.
				_astar_retry = ASTAR_FAIL_RETRY
		elif target_changed:
			# Jatah frame ini habis: buang jalur lama (menuju tujuan lama), jalan lurus, coba frame berikutnya.
			_astar_path = PackedVector2Array()
			_astar_idx = 0
	while _astar_idx < _astar_path.size() and global_position.distance_to(_astar_path[_astar_idx]) <= ASTAR_WAYPOINT_REACH:
		_astar_idx += 1
	if _astar_idx < _astar_path.size():
		return _astar_path[_astar_idx]
	if _astar_end_blocked and not _astar_path.is_empty():
		# Titik tujuan ada di dalam properti: berhenti di sel kosong terdekat, jangan mendorong ke dalamnya.
		_gave_up_target = target
		return global_position
	return target


static func _take_astar_budget() -> bool:
	var frame: int = Engine.get_physics_frames()
	if frame != _astar_budget_frame:
		_astar_budget_frame = frame
		_astar_budget_used = 0
	if _astar_budget_used >= ASTAR_BUDGET_PER_FRAME:
		return false
	_astar_budget_used += 1
	return true


func _recompute_astar(target: Vector2) -> void:
	_astar_target = target
	_astar_idx = 0
	var pad: Vector2 = Vector2(96.0, 96.0)
	var min_p: Vector2 = Vector2(minf(global_position.x, target.x), minf(global_position.y, target.y)) - pad
	var max_p: Vector2 = Vector2(maxf(global_position.x, target.x), maxf(global_position.y, target.y)) + pad
	# Selaraskan ke grid dunia agar hasil query tembok bisa dipakai ulang semua NPC.
	min_p = (min_p / ASTAR_CELL).floor() * ASTAR_CELL
	var base_cell: Vector2i = Vector2i(roundi(min_p.x / ASTAR_CELL), roundi(min_p.y / ASTAR_CELL))
	var cols: int = clampi(int(ceil((max_p.x - min_p.x) / ASTAR_CELL)) + 1, 2, 48)
	var rows: int = clampi(int(ceil((max_p.y - min_p.y) / ASTAR_CELL)) + 1, 2, 48)
	var grid: AStarGrid2D = AStarGrid2D.new()
	grid.region = Rect2i(0, 0, cols, rows)
	grid.cell_size = Vector2(ASTAR_CELL, ASTAR_CELL)
	# Titik jalur AStarGrid2D = offset + sel × ukuran (pojok sel); geser setengah sel agar jatuh di TENGAH sel —
	# tempat tembok diuji. Tanpa ini jalur menyusuri batas sel dan NPC menggesek properti terus.
	grid.offset = min_p + Vector2(ASTAR_CELL, ASTAR_CELL) * 0.5
	grid.diagonal_mode = AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()

	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state if get_world_2d() != null else null
	if space != null:
		var now_ms: int = Time.get_ticks_msec()
		if now_ms - _astar_solid_stamp > ASTAR_SOLID_CACHE_MS:
			_astar_solid.clear()
			_astar_road.clear()
			_astar_solid_stamp = now_ms
		var ground: TileMapLayer = null
		if prefer_roads and global_position.distance_to(target) >= ASTAR_ROAD_TRIP_MIN:
			ground = _find_ground_terrain()
		var probe_h: RectangleShape2D = RectangleShape2D.new()
		probe_h.size = ASTAR_PROBE_H
		var probe_v: RectangleShape2D = RectangleShape2D.new()
		probe_v.size = ASTAR_PROBE_V
		var q: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
		q.collision_mask = 129
		for y: int in range(rows):
			for x: int in range(cols):
				var world_cell: Vector2i = base_cell + Vector2i(x, y)
				var cached: Variant = _astar_solid.get(world_cell)
				var solid: bool
				if cached == null:
					q.transform = Transform2D(0.0, min_p + Vector2((float(x) + 0.5) * ASTAR_CELL, (float(y) + 0.5) * ASTAR_CELL) + ASTAR_BODY_OFFSET)
					q.shape = probe_h
					solid = not space.intersect_shape(q, 1).is_empty()
					if not solid:
						q.shape = probe_v
						solid = not space.intersect_shape(q, 1).is_empty()
					_astar_solid[world_cell] = solid
				else:
					solid = bool(cached)
				if solid:
					grid.set_point_solid(Vector2i(x, y), true)
				elif ground != null and not _is_road_cell(ground, world_cell):
					grid.set_point_weight_scale(Vector2i(x, y), ASTAR_OFFROAD_WEIGHT)

	var s_cell: Vector2i = Vector2i(
		clampi(int((global_position.x - min_p.x) / ASTAR_CELL), 0, cols - 1),
		clampi(int((global_position.y - min_p.y) / ASTAR_CELL), 0, rows - 1)
	)
	var e_cell: Vector2i = Vector2i(
		clampi(int((target.x - min_p.x) / ASTAR_CELL), 0, cols - 1),
		clampi(int((target.y - min_p.y) / ASTAR_CELL), 0, rows - 1)
	)
	_astar_end_blocked = false
	if grid.is_point_solid(e_cell):
		var free_cell: Vector2i = _nearest_free_cell(grid, e_cell, target, min_p)
		if free_cell != e_cell:
			e_cell = free_cell
			_astar_end_blocked = true
	grid.set_point_solid(s_cell, false)
	grid.set_point_solid(e_cell, false)
	_astar_path = grid.get_point_path(s_cell, e_cell)
	if _astar_path.is_empty():
		# NPC terjepit di celah sempit (semua sel sekeliling "padat") → buka 3×3 sel di sekitarnya agar bisa keluar.
		for dy: int in range(-1, 2):
			for dx: int in range(-1, 2):
				var around: Vector2i = s_cell + Vector2i(dx, dy)
				if grid.is_in_boundsv(around):
					grid.set_point_solid(around, false)
		_astar_path = grid.get_point_path(s_cell, e_cell)
	if _astar_path.is_empty():
		# Tujuan tak terjangkau: jalan ke titik terjangkau terdekat lalu berhenti — jangan jalan lurus menabrak.
		_astar_path = grid.get_point_path(s_cell, e_cell, true)
		if _astar_path.size() > 1:
			_astar_end_blocked = true
		else:
			_astar_path = PackedVector2Array()
	if _astar_path.size() > 1:
		_astar_idx = 1


## GroundTerrain peta tempat NPC berada (dicari sekali, naik dari induk ke induk).
func _find_ground_terrain() -> TileMapLayer:
	if _ground_terrain != null and is_instance_valid(_ground_terrain):
		return _ground_terrain
	if _ground_searched:
		return null
	_ground_searched = true
	var n: Node = get_parent()
	while n != null:
		var layer: TileMapLayer = n.get_node_or_null(^"GroundTerrain") as TileMapLayer
		if layer != null:
			_ground_terrain = layer
			return layer
		n = n.get_parent()
	return null


static func _is_road_cell(ground: TileMapLayer, world_cell: Vector2i) -> bool:
	var cached: Variant = _astar_road.get(world_cell)
	if cached != null:
		return bool(cached)
	var center: Vector2 = (Vector2(world_cell) + Vector2(0.5, 0.5)) * ASTAR_CELL
	var td: TileData = ground.get_cell_tile_data(ground.local_to_map(ground.to_local(center)))
	var road: bool = td != null and td.terrain_set == 0 and ROAD_TERRAINS.has(td.terrain)
	_astar_road[world_cell] = road
	return road


## Sel kosong terdekat ke [param target] dalam 2 cincin di sekitar [param cell] (tetap [param cell] bila tak ada).
static func _nearest_free_cell(grid: AStarGrid2D, cell: Vector2i, target: Vector2, min_p: Vector2) -> Vector2i:
	var best: Vector2i = cell
	var best_d: float = INF
	for dy: int in range(-2, 3):
		for dx: int in range(-2, 3):
			var c: Vector2i = cell + Vector2i(dx, dy)
			if not grid.is_in_boundsv(c) or grid.is_point_solid(c):
				continue
			var center: Vector2 = min_p + (Vector2(c) + Vector2(0.5, 0.5)) * ASTAR_CELL
			var d: float = center.distance_squared_to(target)
			if d < best_d:
				best_d = d
				best = c
	return best


func receive_social_greeting(from_pos: Vector2, response_pose: String = "nod", reply_text: String = "", reply_emote: StringName = &"laugh", bubble_shift_x: float = 0.0) -> void:
	if not visible or _is_talking:
		return
	_social_pause = 2.2
	_social_pose = response_pose
	_social_cooldown = _rng.randf_range(18.0, 30.0)
	_pending_social_reply = reply_text
	_pending_social_emote = reply_emote
	_pending_social_shift = bubble_shift_x
	_face_vector(from_pos - global_position, false)
	if not is_inside_tree():
		return
	var tree: SceneTree = get_tree()
	if tree == null:
		return
	var timer: SceneTreeTimer = tree.create_timer(0.65)
	timer.timeout.connect(_on_social_reply_timeout)


func _on_social_reply_timeout() -> void:
	if not is_instance_valid(self) or not is_inside_tree() or _is_talking or not visible:
		return
	if not _pending_social_reply.is_empty():
		var msg: String = _pending_social_reply
		var em: StringName = _pending_social_emote
		var sh: float = _pending_social_shift
		_pending_social_reply = ""
		_pending_social_emote = &""
		_pending_social_shift = 0.0
		_show_ambient_text(msg, em, sh)
		return
	var pool: Array[String] = _get_ambient_pool()
	if not pool.is_empty():
		_show_ambient_text(pool[_rng.randi_range(0, pool.size() - 1)], &"wave")


func _compute_ambient_label_y() -> float:
	var has_badge: bool = (_role_badge != null and _role_badge.visible) or not _get_role_badge_text().is_empty()
	var head_top_y: float = -(_pixel_rig.get_visual_height() + 12.0) if _pixel_rig != null else -54.0
	if _umbrella != null and _umbrella.visible:
		head_top_y -= 10.0
	if has_badge:
		return minf(-80.0, head_top_y - 24.0)
	if name_label != null and name_label.visible:
		return minf(-68.0, head_top_y - 12.0)
	return head_top_y


func _is_dialogue_or_cutscene_active() -> bool:
	var dlg_open: bool = DialogueBox.ref != null and DialogueBox.ref.is_open()
	var cs_open: bool = StoryManager.ref != null and StoryManager.ref.is_in_cutscene()
	return dlg_open or cs_open


func _should_block_sleep_or_energy() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return false
	if gs.story_stage == 7:
		return true
	return not is_tavern_guest and not gs.is_indoor and gs.world_hour >= 6.0 and gs.world_hour < 21.0


var _fisher_made_room: bool = false


## Perubahan perilaku kecil dari hubungan sehari-hari (tanpa bar reputasi):
## - Bu Rina: keesokan paginya melambai memanggil Arka tanpa diminta bila Arka sudah dibantu/membantu.
## - Nelayan Tua (Desa Pesisir): kunjungan pertama nyaris tak memperhatikan; kunjungan berikutnya diam-diam bergeser memberi ruang di dermaga.
func _update_earned_familiarity() -> void:
	var gs: GameStateStore = GameStateStore.ref
	if not visible or gs == null or _is_talking or _is_dialogue_or_cutscene_active():
		return
	var pl: Node2D = get_tree().get_first_node_in_group(&"player") as Node2D if get_tree() != null else null
	if pl == null or not is_instance_valid(pl):
		return
	var dist: float = global_position.distance_to(pl.global_position)

	# 1. Bu Rina: keesokan paginya melambai hangat memanggil Arka tanpa diminta
	if npc_name_key == "npc_inn_name" and dist < 125.0:
		var visited_day: int = int(gs.flags.get("inn_helped_day", gs.flags.get("inn_visited_day", -1)))
		var helped_crate: bool = bool(gs.flags.get("inn_helped_crate", false))
		var already_waved_day: int = int(gs.flags.get("inn_morning_waved_day", -1))
		if visited_day >= 0 and gs.world_day > visited_day and already_waved_day != gs.world_day and gs.world_hour >= 5.5 and gs.world_hour <= 13.0:
			gs.flags["inn_morning_waved_day"] = gs.world_day
			_face_vector(pl.global_position - global_position, false)
			var wave_msg: String = "Pagi, Arka! Duduk sini, teh hangat baru matang." if helped_crate else "Pagi, Nak! Mampir dulu kalau mau teh hangat."
			_show_ambient_text(wave_msg, &"tea")
			return

	# 2. Nelayan Tua di dermaga Desa Pesisir: acuh di kunjungan pertama, lalu diam-diam bergeser memberi ruang di kunjungan berikutnya
	if npc_name_key == "npc_fisher_old_name" and dist < 96.0:
		var met_fisher: bool = bool(gs.flags.get("pesisir_fisher_met", false))
		if not met_fisher:
			gs.flags["pesisir_fisher_met"] = true
			gs.flags["pesisir_fisher_day"] = gs.world_day
			_show_ambient_text("Pasang baru naik... jangan terlalu dekat ujung tali.", &"")
			return
		var met_day: int = int(gs.flags.get("pesisir_fisher_day", 0))
		var earned_nod: bool = gs.world_day > met_day or int(gs.flags.get("fish_caught_total", 0)) > 0
		if earned_nod and not _fisher_made_room:
			_fisher_made_room = true
			var room_tw: Tween = create_tween()
			room_tw.tween_property(self, "position", position + Vector2(0.0, -18.0), 0.75)
			_show_ambient_text("Sini, sebelah kiri airnya lagi tenang. Boleh ikut lempar kail.", &"")


func _show_ambient_text(txt: String, emote: StringName = &"", shift_x: float = 0.0, shift_y: float = 0.0) -> void:
	if not visible or DisplayServer.get_name() == "headless" or _is_dialogue_or_cutscene_active():
		return
	if _chat_bubble == null:
		_chat_bubble = NpcChatBubble.new()
		add_child(_chat_bubble)
	var chosen_emote: StringName = emote
	if chosen_emote == &"":
		if _is_raining:
			chosen_emote = &"rain"
		elif is_tavern_guest:
			chosen_emote = &"tea"
	_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y() + 14.0)
	_chat_bubble.show_message(txt, chosen_emote, 2.8, shift_x, shift_y)
	_ambient_timer = 2.8


func show_compact_emote(emote: StringName, duration: float = 2.1, shift_x: float = 0.0, shift_y: float = 0.0) -> void:
	if not visible or emote == &"" or _is_dialogue_or_cutscene_active():
		return
	if _chat_bubble == null:
		_chat_bubble = NpcChatBubble.new()
		add_child(_chat_bubble)
	var has_badge: bool = _role_badge != null and _role_badge.visible
	var y_off: float = -2.0 if has_badge else 14.0
	_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y() + y_off)
	_chat_bubble.show_emote_only(emote, duration, shift_x, shift_y)
	_ambient_timer = duration


func say_tavern_line(
	txt: String,
	emote: StringName = &"",
	duration: float = 3.2,
	pose: String = "",
	face_target: Vector2 = Vector2(INF, INF),
	shift_x: float = 0.0,
	shift_y: float = -6.0,
) -> void:
	## Memicu baris percakapan ambient/skenario tavern (pesanan, layanan kasir, atau rumor)
	## lengkap dengan arah hadap dan gestur sementara tanpa mengganggu dialog pemain.
	if not visible or _is_talking or _is_dialogue_or_cutscene_active():
		return
	if face_target.x < INF * 0.5:
		_face_vector(face_target - global_position, false)
	if not pose.is_empty():
		_tavern_pose_override = pose
		_tavern_pose_timer = maxf(1.4, duration)
		set_physics_process(true)
	if DisplayServer.get_name() == "headless":
		return
	if _chat_bubble == null:
		_chat_bubble = NpcChatBubble.new()
		add_child(_chat_bubble)
	_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y() + 14.0)
	_chat_bubble.show_message(txt, emote, duration, shift_x, shift_y)
	_ambient_timer = duration


func walk_tavern_to(target_local_pos: Vector2, arrive_facing: String = "down") -> void:
	## Menggerakkan kasir/pemilik tavern secara halus di jalur bebas belakang konter.
	if not visible or _is_talking or _is_dialogue_or_cutscene_active():
		return
	_tavern_walk_target = target_local_pos
	_tavern_walk_arrive_facing = arrive_facing
	_tavern_walk_active = true
	set_physics_process(true)


static func pick_academy_study_cue(spot_id: String, pose: String, seed_val: int) -> Dictionary:
	var idx: int = absi(seed_val)
	if spot_id == "acad_star_pond":
		var lines: Array[String] = ["Mengamati rasi Lyra...", "Mencatat pantulan bintang...", "Orbit cahayanya jernih sekali."]
		return {"emote": &"constellation", "text": lines[idx % lines.size()]}
	if spot_id == "acad_herb_garden" or pose == "water":
		var lines: Array[String] = ["Menyiram herba embun...", "Tunas daunnya mulai mekar!", "Aroma daunnya segar sekali."]
		return {"emote": &"herb", "text": lines[idx % lines.size()]}
	if spot_id == "acad_cafe" or pose in ["drink", "eat"]:
		var lines: Array[String] = ["Teh hangatnya pas sekali.", "Istirahat sebelum kelas sore."]
		return {"emote": &"tea", "text": lines[idx % lines.size()]}
	if spot_id in ["acad_library", "acad_study_w", "acad_study_e"] or pose in ["read", "write"]:
		var lines: Array[String] = ["Membaca gulungan rune...", "Meringkas catatan Arsip...", "Oh, begini pola mantranya!"]
		var ems: Array[StringName] = [&"book", &"book", &"idea"]
		return {"emote": ems[idx % ems.size()], "text": lines[idx % lines.size()]}
	if spot_id in ["acad_main_plaza", "acad_medallion"]:
		var lines: Array[String] = ["Menstabilkan lingkaran rune...", "Aliran mananya makin halus!", "Fokus pada titik tengah..."]
		return {"emote": &"magic", "text": lines[idx % lines.size()]}
	return {"emote": &"smile", "text": ""}


func _tick_academy_study_feedback(delta: float, pose: String) -> void:
	if _is_talking or not visible or _ambient_timer > 0.0:
		return
	var spot_id: String = str(_life_spot.get("id", "")) if _life_state == LifeState.DOING else ""
	var is_acad_context: bool = (_get_profession_id() == &"scholar") or spot_id.begins_with("acad_")
	if not is_acad_context:
		return
	var is_studying: bool = (pose in ["read", "write", "water", "point"]) or (spot_id in [
		"acad_library", "acad_study_w", "acad_study_e", "acad_star_pond",
		"acad_herb_garden", "acad_main_plaza", "acad_medallion", "acad_cafe",
	])
	if not is_studying:
		return
	_study_cue_timer -= delta
	if _study_cue_timer > 0.0:
		return
	_study_cue_timer = _rng.randf_range(6.0, 11.5)
	var cue: Dictionary = pick_academy_study_cue(spot_id, pose, _rng.randi())
	var em: StringName = cue.get("emote", &"book") as StringName
	var txt: String = str(cue.get("text", ""))
	if txt.is_empty() or _rng.randf() < 0.58:
		show_compact_emote(em, 2.2)
	else:
		_show_ambient_text(txt, em)


func _umbrella_open_threshold() -> float:
	var h: int = absi(String(name).hash())
	return 0.10 + float(h % 19) * 0.01


func _is_under_open_shelter() -> bool:
	return _life_state == LifeState.DOING and bool(_life_spot.get("shelter", false)) and not _life_spot.has("door")


func configure_commuter(
	display_name: String,
	skin: String,
	speed: float,
	lines: PackedStringArray,
	carry_prop: StringName = &""
) -> void:
	_commuter_active = true
	rig_skin = skin
	_walk_speed = maxf(24.0, speed)
	npc_name_key = display_name
	var wanted_carry: StringName = carry_prop if carry_prop != &"" else carry_prop_override
	NpcWorldSim.apply_commuter_actor_props(self, {"carry_prop": wanted_carry})
	if not lines.is_empty() or dialogue == null:
		var dlg: DialogueData = DialogueData.new()
		dlg.id = StringName("commuter_" + String(name).to_lower())
		dlg.speaker_key = display_name
		dlg.line_keys = lines
		dialogue = dlg
	if is_node_ready():
		if name_label != null and not npc_name_key.is_empty():
			name_label.text = tr(npc_name_key)
		if not rig_skin.is_empty() and _pixel_rig == null:
			_setup_rig(rig_skin)
		_refresh_npc_prompt()
		_sync_work_fx()
	set_physics_process(true)


func is_commuter() -> bool:
	return _commuter_active


func set_commuter_route(waypoints: Array[Vector2], activity: String) -> void:
	_commuter_waypoints = waypoints.duplicate()
	_commuter_wp_idx = 0
	_commuter_activity = activity
	_commuter_wait = 0.0
	_reset_goal_tracking()


func _process_commuter(delta: float) -> void:
	if not visible:
		velocity = Vector2.ZERO
		return
	_try_social_chatter(delta)
	_try_ambient_murmur(delta)
	if _commuter_waypoints.is_empty() or _commuter_wp_idx >= _commuter_waypoints.size():
		velocity = Vector2.ZERO
		if not _tick_personality_idle(delta):
			_play_idle(facing_dir)
		return
	var target: Vector2 = _commuter_waypoints[_commuter_wp_idx]
	if global_position.distance_to(target) <= 8.0 or _arrival_override(target):
		_commuter_wp_idx += 1
		_reset_goal_tracking()
		if _commuter_wp_idx >= _commuter_waypoints.size():
			velocity = Vector2.ZERO
			_play_idle(facing_dir)
		return
	_walk_to(target, delta)


## Pulihkan state persisten dari NpcWorldSim saat chunk dimuat kembali (nol teleportasi).
func apply_sim_restore(world_pos: Vector2, facing: String, saved_needs: Dictionary) -> void:
	if _life_state == LifeState.INSIDE:
		return
	if _life_seated:
		_life_stop()
	global_position = world_pos
	_last_pos = world_pos
	facing_dir = facing
	_play_idle(facing)
	_reset_goal_tracking()
	if _life != null and not saved_needs.is_empty():
		for n_key: String in NpcLife.NEEDS:
			if saved_needs.has(n_key):
				_life.needs[n_key] = clampf(float(saved_needs[n_key]), 0.0, 1.0)


func export_sim_needs() -> Dictionary:
	return _life.needs.duplicate(true) if _life != null else {}


func _rain_behavior(hour: float) -> StringName:
	if _is_guard() or _commuter_active:
		return &"umbrella_commuter"
	var h: float = fposmod(hour, 24.0)
	var energy: float = float(_life.needs.get("energy", 0.3)) if _life != null else 0.3
	if h >= 19.0 or h < 6.0 or energy >= 0.78:
		return &"go_home"
	var n: String = String(name)
	if n.contains("Kurir") or n.contains("WargaPasar") or n.contains("PembeliPasar") or n.contains("WargaGerbang") or n.contains("WargaPermukiman"):
		return &"umbrella_commuter"
	var hv: int = absi(n.hash())
	if n.begins_with("MuridAkademi"):
		return &"umbrella_commuter" if (hv % 2) == 0 else &"porch_shelter"
	var bucket: int = hv % 10
	if bucket < 3:
		return &"umbrella_commuter"
	if bucket < 8:
		return &"porch_shelter"
	return &"go_home"


func _sync_umbrella(force_init: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	var rain_ready: bool = (
		WeatherOverlay.ref != null
		and WeatherOverlay.ref.weather_mode == &"rain"
		and WeatherOverlay.ref.get_rain_intensity() >= _umbrella_open_threshold()
	)
	var outdoor_rain: bool = (
		visible
		and not is_tavern_guest
		and (gs == null or (not gs.is_indoor and not gs.is_dark_cave and gs.story_stage != 7))
		and rain_ready
		and not _is_guard()
		and not _has_danger
		and _life_state != LifeState.INSIDE
		and not _is_under_open_shelter()
	)
	if outdoor_rain:
		if _umbrella == null:
			_umbrella = NpcUmbrella.new()
			var head_y: float = -_pixel_rig.get_visual_height() if _pixel_rig != null else -38.0
			_umbrella.configure(String(name), head_y)
			add_child(_umbrella)
		_umbrella.set_facing_and_motion(facing_dir, velocity.length_squared() > 4.0)
		_umbrella.set_open(true)
		# Sembunyikan ikon awan hujan lama & geser ikon emosi lain ke atas kubah payung (T-24)
		if _emote != null and _emote.visible:
			if _emote.frame == EMOTE_ORDER.find("rain"):
				_emote.visible = false
			else:
				var base_ey: float = -(_pixel_rig.get_visual_height() + 8.0) if _pixel_rig != null else EMOTE_OFFSET.y
				_emote.position.y = base_ey - 14.0
	elif _umbrella != null:
		_umbrella.set_open(false)
		if _emote != null:
			var base_ey2: float = -(_pixel_rig.get_visual_height() + 8.0) if _pixel_rig != null else EMOTE_OFFSET.y
			_emote.position.y = base_ey2
	elif force_init:
		pass


func _should_hide_for_story() -> bool:
	return GameStateStore.ref != null and GameStateStore.ref.story_stage in [1, 2] and (npc_name_key == "npc_teguh_name" or npc_name_key == "npc_hunter_name")


func _has_active_story_mission() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or not visible:
		return false
	if StoryDatabase.is_stage_npc_objective(npc_name_key, gs.story_stage, gs.flags):
		return true
	if npc_name_key == "npc_hunter_name":
		var q: Dictionary = QuestDatabase.get_quest(&"q_forest_bandits")
		if not q.is_empty() and not QuestDatabase.is_completed(q, {"flags": gs.flags}):
			return true
	return false


func _get_role_badge_text() -> String:
	if not visible:
		return ""
	if _has_active_story_mission():
		return "!" # Cerita Utama (Emas)
	var gs: GameStateStore = GameStateStore.ref
	if gs != null and not npc_name_key.is_empty():
		var q_info: Dictionary = QuestDatabase.quests_for_giver(npc_name_key, gs.quest_snapshot(), gs.accepted_quests, gs.claimed_quests)
		var ready_q: Array = q_info.get("ready", []) as Array
		for rq: Variant in ready_q:
			var rqid: StringName = (rq as Dictionary)["id"] as StringName
			if gs.accepted_quests.has(rqid):
				return "?" # Siap Serahkan Misi (Hijau)
		if shop_id == &"" and teach_skill_id == &"" and npc_name_key != "npc_hunter_name" and npc_name_key != "npc_elder_name":
			var avail_q: Array = q_info.get("available", []) as Array
			if not avail_q.is_empty():
				return "i" # Misi Sampingan (Biru langit, tampil sebagai "!" biru)
	if shop_id != &"":
		return "$" # Toko (Amber)
	if teach_skill_id != &"":
		var learned: bool = GameStateStore.ref != null and GameStateStore.ref.learned_skills.has(teach_skill_id)
		if not learned:
			return "*" # Guru Jurus (Sian)
	return ""


func _get_role_badge_color(badge_text: String) -> Color:
	match badge_text:
		"!":
			return Color(1.0, 0.90, 0.28, 1.0) # Cerita Utama (Emas terang)
		"?":
			return Color(0.42, 0.98, 0.60, 1.0) # Siap Klaim (Hijau)
		"i":
			return Color(0.45, 0.82, 1.0, 1.0) # Misi Sampingan (Biru langit)
		"*":
			return Color(0.62, 0.94, 1.0, 1.0) # Guru Jurus (Sian)
		"$":
			return Color(1.0, 0.78, 0.36, 1.0) # Toko (Amber)
		_:
			return Color(0.95, 0.95, 0.90, 0.95)


func _refresh_npc_prompt() -> void:
	if interactable == null:
		return
	var who: String = ""
	if not npc_name_key.is_empty():
		var is_met: bool = GameStateStore.ref != null and bool(GameStateStore.ref.flags.get("met_" + npc_name_key, false))
		who = tr(npc_name_key) if is_met else "Warga"
	var badge_txt: String = _get_role_badge_text()
	var prefix: String = "[E] Bicara"
	if badge_txt == "?":
		prefix = "[E] Serahkan Misi"
	elif badge_txt == "!" or badge_txt == "i":
		prefix = "[E] Misi"
	elif shop_id != &"":
		prefix = "[E] Toko"
	elif teach_skill_id != &"" and (GameStateStore.ref == null or not GameStateStore.ref.learned_skills.has(teach_skill_id)):
		prefix = "[E] Belajar Jurus"
	interactable.dynamic_prompt = ("%s · %s" % [prefix, who]) if not who.is_empty() else prefix


func _role_badge_frame_for(badge_txt: String) -> int:
	match badge_txt:
		"!":
			return 0 # Cerita Utama (! Emas)
		"?":
			return 1 # Siap Serahkan Misi (? Zamrud)
		"i":
			return 2 # Misi Sampingan (! Biru Langit)
		"$":
			return 3 # Toko (Koin Emas)
		"*":
			return 4 # Guru Jurus (Bintang Sian)
		_:
			return 5 # Tempa / Jasa


func _update_role_badge() -> void:
	_refresh_npc_prompt()
	if DisplayServer.get_name() == "headless":
		return
	var badge_txt: String = _get_role_badge_text()
	if badge_txt.is_empty():
		if _role_badge != null:
			_role_badge.visible = false
		return
	if _role_badge == null:
		_role_badge = Sprite2D.new()
		_role_badge.name = "RoleBadgeSprite"
		_role_badge.texture = ROLE_BADGE_TEX
		_role_badge.hframes = 6
		_role_badge.centered = true
		_role_badge.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		_role_badge.z_index = 40 # selalu di atas gerobak dagang & pagar kayu!
		var badge_y: float = -(_pixel_rig.get_visual_height() + 14.0) if _pixel_rig != null else -58.0
		_role_badge.position = Vector2(0.0, minf(-56.0, badge_y)).round()
		add_child(_role_badge)
	_role_badge.frame = _role_badge_frame_for(badge_txt)
	_role_badge.visible = true
	if _chat_bubble != null and _chat_bubble.visible:
		_chat_bubble.position = Vector2(0.0, _compute_ambient_label_y() + 14.0)


func _resolved_carry_prop_override() -> StringName:
	if carry_prop_override != &"":
		return carry_prop_override
	if has_meta("carry_prop_kind"):
		return StringName(str(get_meta("carry_prop_kind", "")))
	return &""


func _resolve_carry_prop_for_npc() -> StringName:
	var ov: StringName = _resolved_carry_prop_override()
	if ov != &"":
		return ov
	var n: String = String(name)
	match n:
		"PakDarto", "PakKarta", "PakJoko", "BuLastri":
			return &"grain_sack"
		"PedagangSayurPasar", "WargaGerbang", "PenjemurIkan", "PerawatKota", "WargaBawah2":
			return &"goods_basket"
		"BudiKurir", "KurirPasar", "KusirKafilah":
			return &"peddler_pack"
	if n.contains("Kurir") or n.contains("Pengelana") or n.contains("Musafir"):
		return &"peddler_pack"
	if n.contains("PedagangSayur") or n.contains("Penjemur"):
		return &"goods_basket"
	return &"crate"


func _is_commuter_night_resting() -> bool:
	if not _commuter_active:
		return false
	if velocity.length_squared() > 4.0:
		return false
	if not _commuter_waypoints.is_empty() and _commuter_wp_idx < _commuter_waypoints.size():
		var final_wp: Vector2 = _commuter_waypoints[_commuter_waypoints.size() - 1]
		if global_position.distance_to(final_wp) > 10.0:
			return false
	var hour: float = GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0
	return NpcWorldSim.is_commuter_night_rest_hour(hour)


func _active_work_tool_kind() -> StringName:
	if not visible or _has_danger or _life_state == LifeState.INSIDE:
		return &""
	if _is_commuter_night_resting():
		return &""
	if is_tavern_guest and not _tavern_walk_active and tavern_pose == "sleep":
		return &""
	var is_outdoor_rain: bool = _is_raining and (GameStateStore.ref == null or not GameStateStore.ref.is_indoor)
	if is_outdoor_rain:
		return &""
	var carry_ov: StringName = _resolved_carry_prop_override()
	# Integrasi Witchbrook life-system: murid/cendekiawan yang sedang membaca atau menulis di bangku/meja
	if _life_state == LifeState.DOING:
		match _life_pose:
			"read":
				return &"book"
			"write":
				return &"quill_scroll"
			_:
				return carry_ov if (not _is_sitting_now() and _life_pose != "sleep") else &""
	if _life_state == LifeState.GOING:
		return carry_ov if not _is_sitting_now() else &""
	if _life_state != LifeState.NONE:
		return &""
	if not _has_schedule or _cur_slot.is_empty():
		return carry_ov if not _is_sitting_now() else &""
	var pose: String = str(_cur_slot.get("pose", ""))
	if pose == "sleep":
		return &""
	# Membaca & menulis tetap valid baik saat berdiri maupun saat duduk di kursi/bangku
	if pose == "read":
		return &"book"
	if pose == "write":
		return &"quill_scroll"
	if pose == "mend_net":
		return &"fish_net" if _is_sitting_now() else &""
	if _is_sitting_now():
		return &""
	match pose:
		"farm":
			return &"hoe"
		"water":
			return &"watering_can"
		"chop_wood":
			return &"axe"
		"forge":
			return &"forge_hammer"
		"repair":
			return &"mallet"
		"sweep":
			return &"broom"
		"fish":
			return &"fishing_rod"
		"pound_herbs":
			return &"mortar_pestle"
		"cook":
			return &"ladle"
		"carry_sack":
			return &"grain_sack"
		"carry_basket":
			return &"goods_basket"
		"carry_pack":
			return &"peddler_pack"
		"carry":
			return _resolve_carry_prop_for_npc()
		"lift_crate":
			return &"crate"
		"brush_horse":
			return &"brush"
		_:
			return carry_ov


func _sync_work_fx() -> void:
	var kind: StringName = _active_work_tool_kind()
	if kind == &"" and _work_fx == null:
		return
	if kind != &"" and _work_fx == null:
		_work_fx = NpcWorkActionFx.new()
		add_child(_work_fx)
	if _work_fx == null:
		return
	var is_moving: bool = velocity.length_squared() > 4.0
	var is_hold_work: bool = kind == &"fishing_rod" or kind == &"fish_net" or kind == &"book" or kind == &"quill_scroll"
	var is_carry_tool: bool = kind in [&"crate", &"grain_sack", &"goods_basket", &"peddler_pack"]
	var working_now: bool = false
	if kind != &"" and not _is_talking and _social_pause <= 0.0:
		if is_carry_tool:
			# Pengangkut peti/ransel/keranjang/karung tetap membawa prop saat berjalan maupun berdiri di pos aktif
			working_now = true
		elif is_hold_work:
			# Pose tahan (memancing/membaca/menulis) aktif penuh saat berhenti di pos
			working_now = not is_moving
		else:
			working_now = _work_active and not is_moving
	var rig_f: int = _pixel_rig.get_v2_current_frame() if _pixel_rig != null else -1
	var is_v2: bool = _pixel_rig != null and _pixel_rig.use_v2_visual
	var in_cutscene: bool = StoryManager.ref != null and StoryManager.ref.is_in_cutscene()
	var body_h: float = _pixel_rig.get_visual_height() if _pixel_rig != null else 39.0
	if _pixel_rig != null and not in_cutscene:
		if working_now:
			if kind == &"hoe":
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = "hoe"
			elif kind == &"axe" and is_v2 and _pixel_rig.has_action("farm_hoe"):
				_pixel_rig.v2_tool_weapon = "wood_axe"
				_pixel_rig.v2_work_tool = "hoe"
			elif kind == &"broom":
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = "broom"
			elif kind == &"forge_hammer" or kind == &"mallet":
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = "hammer"
			elif kind in [&"ladle", &"mortar_pestle", &"watering_can", &"fishing_rod"]:
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = "none"
			else:
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = ""
		elif _idle_active_clip.is_empty() and _pixel_rig.current_action not in ["hammer", "farm_hoe", "sweep", "use_item"]:
			_pixel_rig.v2_tool_weapon = ""
			_pixel_rig.v2_work_tool = ""
	var v2_vis: ModularCharacterV2 = _pixel_rig.get_v2_visual() if is_v2 else null
	var v2_anim: String = v2_vis.current_anim if v2_vis != null else ""
	var rig_chop: bool = _pixel_rig != null and (_pixel_rig.current_action in ["chop", "hammer", "farm_hoe"] or v2_anim in ["hammer", "farm_hoe", "attack"])
	var suppress_hand_tool: bool = false
	if is_v2 and v2_vis != null:
		if working_now:
			if kind in [&"forge_hammer", &"mallet", &"hoe", &"broom"]:
				suppress_hand_tool = true
			elif kind == &"axe" and (_pixel_rig.v2_tool_weapon == "wood_axe" or v2_vis.weapon_style == "wood_axe"):
				suppress_hand_tool = true
		else:
			if kind in [&"forge_hammer", &"mallet"] and v2_vis.weapon_style == "iron_hammer":
				suppress_hand_tool = true
			elif kind == &"axe" and v2_vis.weapon_style == "wood_axe":
				suppress_hand_tool = true
	var norm_facing: String = NpcWorkActionFx.normalize_facing_dir(facing_dir)
	var fx_facing: String = norm_facing
	if not is_moving and not _is_talking and _social_pause <= 0.0 and not _glance_dir.is_empty() and _glance_base_dir == norm_facing:
		fx_facing = NpcWorkActionFx.normalize_facing_dir(_glance_dir)
	_work_fx.set_v2_rig_mode(is_v2, v2_anim)
	_work_fx.set_suppress_hand_tool_draw(suppress_hand_tool)
	_work_fx.set_work_state(kind, fx_facing, working_now, is_moving, rig_f, rig_chop, body_h)


func _run_timed_work(anim_pose: String, dir_str: String, delta: float, fx_color: Color, fx_offset: Vector2) -> void:
	if anim_pose in WORK_HOLD_POSES:
		_reset_personality_idle()
		_play_pose_or_idle(anim_pose, dir_str)
		return
	var is_heavy_tool: bool = anim_pose == "work_farm" or anim_pose == "chop_wood"
	var is_forge: bool = anim_pose == "work_forge"
	var is_repair: bool = anim_pose == "repair"
	var is_swing_tool: bool = is_heavy_tool or is_forge or is_repair
	var is_watering: bool = anim_pose == "work_water"
	var is_steady_craft: bool = anim_pose == "sweep" or anim_pose == "pound_herbs" or anim_pose == "cook" or anim_pose == "brush_horse"
	var has_custom_fx: bool = (is_swing_tool or is_watering or is_steady_craft) and _work_fx != null
	_work_timer -= delta
	if _work_timer <= 0.0:
		_work_active = not _work_active
		if _work_active:
			if is_watering:
				_work_timer = _rng.randf_range(1.8, 2.6)
			elif is_swing_tool:
				_work_timer = _rng.randf_range(0.95, 1.15)
			elif is_steady_craft:
				_work_timer = _rng.randf_range(2.1, 3.3)
			else:
				_work_timer = _rng.randf_range(0.9, 1.5)
			_glance_dir = ""
			_work_played = false
		else:
			# Gestur (menawarkan/melambai) jarang; cangkul/kapak/siram/kerajinan berirama nyata; tempa jeda sedang (2.2–3.0 dtk).
			if anim_pose in WORK_GESTURE_POSES:
				_work_timer = _rng.randf_range(6.0, 14.0)
			elif is_heavy_tool or is_watering:
				_work_timer = _rng.randf_range(0.65, 1.15)
			elif is_repair or is_steady_craft:
				_work_timer = _rng.randf_range(0.80, 1.40)
			elif is_forge:
				_work_timer = _rng.randf_range(2.2, 3.0)
			else:
				_work_timer = _rng.randf_range(2.2, 4.5)
		if _work_active and fx_color.a > 0.0 and not has_custom_fx:
			_spawn_activity_fx(fx_color, fx_offset)
	if _work_active:
		_reset_personality_idle()
		if _rig != null:
			# Satu gerakan per jendela kerja: animasi pendek tidak diulang terlalu cepat.
			if not _work_played:
				if _pixel_rig != null and is_swing_tool:
					_pixel_rig.face_vec(_dir_to_vec(dir_str))
					_pixel_rig.position.y = PIXEL_KIT_FEET_Y
					if anim_pose == "work_forge" or anim_pose == "repair":
						_pixel_rig_apply_pose(anim_pose)
						_pixel_rig.restart("hammer" if _pixel_rig.has_action("hammer") else "chop")
					elif anim_pose == "work_farm":
						_pixel_rig_apply_pose(anim_pose)
						_pixel_rig.restart("farm_hoe" if _pixel_rig.has_action("farm_hoe") else "chop")
					elif anim_pose == "chop_wood" and _pixel_rig.use_v2_visual and _pixel_rig.has_action("farm_hoe"):
						_pixel_rig_apply_pose(anim_pose)
						_pixel_rig.restart("farm_hoe")
					else:
						_pixel_rig.v2_tool_weapon = ""
						_pixel_rig.v2_work_tool = ""
						_pixel_rig.playback_speed = 0.78 if is_heavy_tool else 0.88
						_pixel_rig.restart("chop")
				else:
					_play_pose_or_idle(anim_pose, dir_str)
				_work_played = true
		else:
			_play_idle(dir_str)
			if sprite != null:
				sprite.speed_scale = 2.2
	else:
		if sprite != null:
			sprite.speed_scale = 1.0
		if is_swing_tool or is_watering or is_steady_craft:
			# Saat jeda singkat antar-ayunan/siraman/kerajinan, tetap menghadap sasaran kerja agar tidak gelisah menoleh
			_play_idle(dir_str)
		else:
			if not _tick_personality_idle(delta):
				_play_idle(_idle_glance(dir_str, delta))


## Diam yang hidup: sesekali menoleh ke samping 1–2 dtk lalu kembali ke arah semula.
func _idle_glance(base_dir: String, delta: float) -> String:
	var norm_base: String = NpcWorkActionFx.normalize_facing_dir(base_dir)
	if _glance_base_dir != norm_base:
		_glance_base_dir = norm_base
		_glance_dir = ""
	_glance_timer -= delta
	if _glance_timer <= 0.0:
		if _glance_dir.is_empty():
			var options: Array[String] = []
			for d: String in ["left", "right", "down"]:
				if d != norm_base:
					options.append(d)
			_glance_dir = options[_rng.randi_range(0, options.size() - 1)]
			_glance_timer = _rng.randf_range(1.0, 2.0)
		else:
			_glance_dir = ""
			_glance_timer = _rng.randf_range(4.0, 9.0)
	return norm_base if _glance_dir.is_empty() else _glance_dir


## Kecepatan putar animasi jalan untuk kecepatan gerak tertentu (1 = kecepatan rancangan rig).
static func walk_anim_scale(speed: float) -> float:
	return clampf(speed / WALK_ANIM_REF_SPEED, WALK_ANIM_MIN_SCALE, 1.0)


## Titik dunia muat untuk badan NPC (+2 px) tanpa menimpa collision statis.
func _point_free(p: Vector2) -> bool:
	var space: PhysicsDirectSpaceState2D = get_world_2d().direct_space_state if get_world_2d() != null else null
	if space == null:
		return false
	var shape: RectangleShape2D = RectangleShape2D.new()
	shape.size = Vector2(16.0, 10.0)
	var q: PhysicsShapeQueryParameters2D = PhysicsShapeQueryParameters2D.new()
	q.shape = shape
	q.transform = Transform2D(0.0, p + ASTAR_BODY_OFFSET)
	q.collision_mask = 129
	return space.intersect_shape(q, 1).is_empty()


## Mondar-mandir kecil di pos kerja: tiap 9–18 dtk pindah ke titik kosong di sekitar pos, lalu kembali.
## true = sedang memulai perpindahan (NPC akan berjalan frame berikutnya).
func _try_work_shuffle(pose: String, delta: float) -> bool:
	if not pose in WORK_SHUFFLE_POSES:
		return false
	_shuffle_timer -= delta
	if _shuffle_timer > 0.0:
		return false
	_shuffle_timer = _rng.randf_range(9.0, 18.0)
	var post: Vector2 = _map_origin + (_cur_slot.get("pos", _home_local) as Vector2)
	if _target_jitter != Vector2.ZERO:
		_target_jitter = Vector2.ZERO
	else:
		var offsets: Array[Vector2] = WORK_SHUFFLE_OFFSETS.duplicate()
		offsets.shuffle()
		var found: bool = false
		for off: Vector2 in offsets:
			if _point_free(post + off) and _point_free(post + off * 0.5):
				_target_jitter = off
				found = true
				break
		if not found:
			return false
	_gave_up_target = Vector2(INF, INF)
	_progress_final = Vector2(INF, INF)
	_stuck_timer = 0.0
	return true

func _spawn_activity_fx(col: Color, offset: Vector2) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p: CPUParticles2D = CPUParticles2D.new()
	p.position = offset
	p.emitting = true
	p.one_shot = true
	p.explosiveness = 0.85
	p.amount = 6
	p.lifetime = 0.45
	p.direction = Vector2(0.0, -1.0)
	p.spread = 55.0
	p.initial_velocity_min = 16.0
	p.initial_velocity_max = 34.0
	p.gravity = Vector2(0.0, 75.0)
	p.color = col
	add_child(p)
	p.finished.connect(p.queue_free)


func _play_pose_or_idle(pose_name: String, dir_str: String) -> void:
	if _pixel_rig != null:
		_pixel_rig.face_vec(_dir_to_vec(dir_str))
		_pixel_rig_apply_pose(pose_name)
		return
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", pose_name)
		return
	_play_idle(dir_str)


func _build_frames(tex: Texture2D) -> SpriteFrames:
	var sf: SpriteFrames = SpriteFrames.new()
	if sf.has_animation(&"default"):
		sf.remove_animation(&"default")
	var w: int = tex.get_width()
	var h: int = tex.get_height()
	if w == 512 and h == 224:
		# Lembar NPC bergaya tokoh utama (tools/npc_from_mc.py): sel 64×56, 8 kolom × 4 baris
		_is_portrait = false
		sprite.offset = Vector2(0.0, -28.0)
		_slice_row(sf, tex, &"walk_down", 0, 8.0, 4, 64, 56)
		_slice_row(sf, tex, &"walk_up", 1, 8.0, 4, 64, 56)
		_slice_row(sf, tex, &"walk_side", 2, 8.0, 4, 64, 56)
		_slice_row_cols(sf, tex, &"idle_down", 3, 0, 2.5, 2, 64, 56)
		_slice_row_cols(sf, tex, &"idle_side", 3, 2, 2.5, 2, 64, 56)
		_slice_row_cols(sf, tex, &"idle_up", 3, 4, 2.5, 2, 64, 56)
	elif w == 384 and h >= 240:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -24.0)
		_slice_row(sf, tex, &"walk_down", 0, 7.0, 4, 48, 48)
		_slice_row(sf, tex, &"walk_up", 1, 7.0, 4, 48, 48)
		_slice_row(sf, tex, &"walk_side", 2, 7.0, 4, 48, 48)
		_slice_row_cols(sf, tex, &"idle_down", 3, 0, 2.5, 2, 48, 48)
		_slice_row_cols(sf, tex, &"idle_side", 3, 2, 2.5, 2, 48, 48)
		_slice_row_cols(sf, tex, &"idle_up", 3, 4, 2.5, 2, 48, 48)
	elif w >= 192 and h >= 240:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -20.0)
		var specs: Array[Array] = [
			[&"idle_down", 0, 2.5, 2],
			[&"walk_down", 1, 6.0, 4],
			[&"idle_up", 2, 2.5, 2],
			[&"walk_up", 3, 6.0, 4],
			[&"idle_side", 4, 2.5, 2],
			[&"walk_side", 5, 6.0, 4],
		]
		for spec: Array in specs:
			_slice_row(sf, tex, spec[0], spec[1], spec[2], spec[3], 48, 40)
	elif w >= 128 and h >= 224:
		_is_portrait = false
		sprite.offset = Vector2(0.0, -16.0)
		var mila_specs: Array[Array] = [
			[&"idle_down", 1, 2.5, 2],
			[&"walk_down", 1, 6.0, 4],
			[&"idle_up", 2, 2.5, 2],
			[&"walk_up", 3, 6.0, 4],
			[&"idle_side", 4, 2.5, 2],
			[&"walk_side", 5, 6.0, 4],
		]
		for spec: Array in mila_specs:
			_slice_row(sf, tex, spec[0], spec[1], spec[2], spec[3], 32, 32)
	else:
		_is_portrait = true
		sprite.offset = Vector2(0.0, -float(h) * 0.5)
		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2(0, 0, mini(32, w), mini(32, h))
		for anim_name: StringName in [&"idle_down", &"idle_up", &"idle_side", &"walk_down", &"walk_up", &"walk_side"]:
			sf.add_animation(anim_name)
			sf.set_animation_speed(anim_name, 2.0)
			sf.set_animation_loop(anim_name, true)
			sf.add_frame(anim_name, at)
	return sf


func _slice_row(
	sf: SpriteFrames,
	tex: Texture2D,
	anim_name: StringName,
	row: int,
	fps: float,
	count: int,
	cw: int,
	ch: int
) -> void:
	_slice_row_cols(sf, tex, anim_name, row, 0, fps, count, cw, ch)


func _slice_row_cols(
	sf: SpriteFrames,
	tex: Texture2D,
	anim_name: StringName,
	row: int,
	start_col: int,
	fps: float,
	count: int,
	cw: int,
	ch: int
) -> void:
	sf.add_animation(anim_name)
	sf.set_animation_speed(anim_name, fps)
	sf.set_animation_loop(anim_name, true)
	for i: int in count:
		var at: AtlasTexture = AtlasTexture.new()
		at.atlas = tex
		at.region = Rect2((start_col + i) * cw, row * ch, cw, ch)
		sf.add_frame(anim_name, at)


func _face_vector(vec: Vector2, walking: bool) -> void:
	if walking:
		_reset_personality_idle()
	# Jala terhampar di pangkuan, jadi badannya tidak ikut berputar.
	if not walking and str(_cur_slot.get("pose", "")) == "mend_net" and _is_sitting_now():
		vec = Vector2.DOWN
	if absf(vec.x) >= absf(vec.y):
		facing_dir = "left" if vec.x < 0.0 else "right"
	else:
		facing_dir = "up" if vec.y < 0.0 else "down"
	if _pixel_rig != null:
		_pixel_rig.face_vec(vec if vec.length_squared() >= 0.01 else _dir_to_vec(facing_dir))
		if not walking and _is_sitting_now():
			_pixel_rig_apply_pose("sit")
		elif walking:
			_pixel_rig_apply_pose("run" if velocity.length() >= 40.0 else "walk")
		else:
			_pixel_rig_apply_pose("idle")
		return
	if not walking and _is_sitting_now():
		if _rig != null:
			_rig.call("face", _dir_to_vec(facing_dir))
			_rig.call("play_pose", "sit")
		elif sprite != null:
			sprite.flip_h = facing_dir == "left"
		return
	if walking:
		_play_walk(facing_dir)
	else:
		_play_idle(facing_dir)


func _resolve_pixel_kit_skin() -> String:
	var nm: String = _resolved_v2_outfit_key()
	if EXCLUSIVE_STORY_SKINS.has(nm):
		return str(EXCLUSIVE_STORY_SKINS[nm])
	if PIXEL_KIT_SKIN_OVERRIDES.has(nm):
		return str(PIXEL_KIT_SKIN_OVERRIDES[nm])
	# Fallback berbasis zona peta agar skin Desa & Kota tidak pernah tercampur
	var map_hint: String = ""
	var p_node: Node = get_parent()
	while p_node != null:
		if not p_node.scene_file_path.is_empty():
			map_hint = p_node.scene_file_path.get_file().get_basename().to_lower()
			break
		p_node = p_node.get_parent()
	var is_village_zone: bool = map_hint in ["village", "inn", "linahome", "elderhome", "home"]
	var is_city_zone: bool = map_hint in ["kgate", "kpasar", "kpermukiman", "kakademi", "kbawah", "kinn", "garnisun_hall", "balai_dewan", "clinic_kitchen"]
	var prof: StringName = _get_profession_id()
	if is_village_zone:
		if prof == &"guard":
			return "village_guard_v7"
		if prof in [&"merchant", &"innkeeper"]:
			return "village_matron_v7"
		return "village_folk_m_v7"
	if is_city_zone:
		match prof:
			&"guard":
				return "knight_v7_2"
			&"merchant", &"innkeeper":
				return "merchant_stout_v7"
			&"scholar":
				return "acad_student_m_v7"
			&"elder":
				return "noble_tall_v7"
			_:
				return "city_citizen_m_v7"
	return "pengelana_v7"


func _pixel_rig_play_safe(clip: String) -> void:
	if _pixel_rig == null:
		return
	_pixel_rig.play(clip if _pixel_rig.has_action(clip) else "idle")


func _pixel_kit_sit_build_offset() -> float:
	if _pixel_rig == null:
		return 0.0
	match _pixel_rig.get_build_id():
		"heavy":
			return -2.0
		"hulking":
			return -3.0
		_:
			return 0.0


func _pixel_rig_apply_pose(pose_name: String) -> void:
	if _pixel_rig == null:
		return
	var seated: bool = pose_name == "sit" or pose_name == "sit_idle" or _is_sitting_now()
	if seated:
		var rig_y: float = PIXEL_KIT_SIT_Y
		if _life_seated and _pixel_rig.has_action("sit"):
			var seat: SeatInteractable = _life_seat_node(_life_spot)
			if seat != null and not is_zero_approx(seat.seat_cushion_y):
				rig_y = seat.seat_cushion_y - (_pixel_rig.get_sit_seat_y() - float(_pixel_rig.get_cell_size()) * 0.5)
		rig_y += _pixel_kit_sit_build_offset()
		_pixel_rig.position.y = rig_y
		_pixel_rig.v2_tool_weapon = ""
		_pixel_rig.v2_work_tool = "none" if pose_name == "fish" else ""
		_pixel_rig.playback_speed = 1.0
		if _pixel_rig.use_v2_visual and _pixel_rig.has_action("sit_idle"):
			_pixel_rig.play("sit_idle")
		else:
			_pixel_rig.play("sit" if _pixel_rig.has_action("sit") else "idle")
		return
	_pixel_rig.position.y = PIXEL_KIT_FEET_Y
	if pose_name != "chop_wood":
		_pixel_rig.v2_tool_weapon = ""
	match pose_name:
		"walk":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = walk_anim_scale(maxf(velocity.length(), _walk_speed))
			_pixel_rig.play("walk")
		"run":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("run")
		"idle":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("idle")
		"talk", "talk_gesture", "work_sell", "sell":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("talk")
		"look_around", "lean":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("look_around")
		"think", "read", "write":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("think")
		"fish":
			_pixel_rig.v2_work_tool = "none"
			_pixel_rig.playback_speed = 1.0
			if _pixel_rig.use_v2_visual:
				_pixel_rig_play_safe("sit_idle" if _is_sitting_now() else "idle")
			else:
				_pixel_rig_play_safe("think")
		"pray", "kneel":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("pray")
		"stretch", "yawn", "wake":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("stretch")
		"scratch_head", "cough", "sneeze":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("scratch_head")
		"tap_foot":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("tap_foot")
		"nod":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("nod")
		"wave", "salute":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("wave")
		"bow":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("bow")
		"point":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("point")
		"shrug":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("shrug")
		"laugh":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("laugh")
		"cheer":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("cheer")
		"clap":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("clap")
		"sad", "fear", "shelter":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("sad")
		"cry":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("cry" if _pixel_rig.has_action("cry") else "sad")
		"angry_stomp", "argue":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("angry_stomp")
		"dance":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("dance")
		"hammer", "work_forge", "forge", "repair":
			var has_hammer: bool = _pixel_rig.has_action("hammer")
			_pixel_rig.v2_work_tool = "hammer" if has_hammer else ""
			_pixel_rig.playback_speed = 0.88
			_pixel_rig.play("hammer" if has_hammer else "chop")
		"farm_hoe", "work_farm", "farm":
			var has_hoe: bool = _pixel_rig.has_action("farm_hoe")
			_pixel_rig.v2_work_tool = "hoe" if has_hoe else ""
			_pixel_rig.playback_speed = 0.78
			_pixel_rig.play("farm_hoe" if has_hoe else "chop")
		"sweep":
			var has_sweep: bool = _pixel_rig.has_action("sweep")
			_pixel_rig.v2_work_tool = "broom" if has_sweep else ""
			_pixel_rig.playback_speed = 0.9
			_pixel_rig_play_safe("sweep")
		"use_item", "eat", "drink":
			var has_use: bool = _pixel_rig.has_action("use_item")
			_pixel_rig.v2_work_tool = "potion" if has_use else ""
			_pixel_rig.playback_speed = 0.9
			_pixel_rig_play_safe("use_item")
		"cook", "pound_herbs":
			_pixel_rig.v2_work_tool = "none"
			_pixel_rig.playback_speed = 0.75
			_pixel_rig_play_safe("interact")
		"chop_wood":
			if _pixel_rig.use_v2_visual and _pixel_rig.has_action("farm_hoe"):
				_pixel_rig.v2_tool_weapon = "wood_axe"
				_pixel_rig.v2_work_tool = "hoe"
				_pixel_rig.playback_speed = 0.78
				_pixel_rig.play("farm_hoe")
			else:
				_pixel_rig.v2_tool_weapon = ""
				_pixel_rig.v2_work_tool = ""
				_pixel_rig.playback_speed = 0.78
				_pixel_rig.play("chop")
		"chop":
			_pixel_rig.v2_tool_weapon = ""
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play("chop")
		"work_water", "water":
			if _pixel_rig.use_v2_visual:
				_pixel_rig.v2_work_tool = "none"
				_pixel_rig.playback_speed = 0.55
				_pixel_rig_play_safe("interact")
			else:
				_pixel_rig.v2_work_tool = ""
				_pixel_rig.hold_frame("chop", 9)
		"hang_fish":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 0.6
			_pixel_rig.restart("interact")
		"interact", "pickup", "give", "receive", "handshake", "hug", "carry", "carry_sack", "carry_basket", "carry_pack", "lift_crate", "brush_horse":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("interact")
		"push":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("push")
		"sleep":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig_play_safe("sleep")
		"jab", "cross", "uppercut", "kick":
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			_pixel_rig.play(pose_name)
		_:
			_pixel_rig.v2_work_tool = ""
			_pixel_rig.playback_speed = 1.0
			if not pose_name.is_empty() and NpcIdleDb.is_valid_daily_clip(pose_name) and _pixel_rig.has_action(pose_name):
				_pixel_rig.play(pose_name)
			else:
				_pixel_rig.play("idle")


func _resolved_v2_outfit_key() -> String:
	return v2_outfit_key_override if not v2_outfit_key_override.is_empty() else String(name)


func _ensure_idle_profile() -> Dictionary:
	if not _idle_profile_loaded:
		_idle_profile_loaded = true
		_idle_profile = NpcIdleDb.profile_for_npc(_resolved_v2_outfit_key(), npc_name_key, _get_profession_id())
	return _idle_profile


func _reset_personality_idle() -> void:
	var had_clip: bool = not _idle_active_clip.is_empty()
	_idle_active_clip = ""
	_idle_active_is_loop = false
	_idle_active_timer = 0.0
	_idle_active_tool = ""
	_idle_applied_clip = ""
	_idle_applied_facing = ""
	if _idle_next_timer < 1.2:
		_idle_next_timer = _rng.randf_range(1.6, 4.5)
	if had_clip and _pixel_rig != null:
		_pixel_rig.v2_work_tool = ""


func _is_v2_personality_eligible() -> bool:
	if _pixel_rig == null or not _pixel_rig.use_v2_visual:
		return false
	if not visible or _is_talking or _has_danger or _life_state == LifeState.INSIDE or _is_sitting_now():
		return false
	if _pixel_rig.process_mode == PROCESS_MODE_DISABLED:
		return false
	if StoryManager.ref != null and StoryManager.ref.is_in_cutscene():
		return false
	return true


func _try_trigger_personality_greet(profile: Dictionary) -> bool:
	var greet_clip: String = str(profile.get("greet_clip", ""))
	if greet_clip.is_empty() or not NpcIdleDb.is_valid_daily_clip(greet_clip):
		return false
	if not _pixel_rig.has_action(greet_clip):
		return false
	var tree: SceneTree = get_tree()
	if tree == null:
		return false
	var player_node: Node2D = tree.get_first_node_in_group(&"player") as Node2D
	if player_node == null or not is_instance_valid(player_node):
		return false
	if global_position.distance_squared_to(player_node.global_position) >= IDLE_GREET_RADIUS * IDLE_GREET_RADIUS:
		return false
	var to_player: Vector2 = player_node.global_position - global_position
	if absf(to_player.x) >= absf(to_player.y):
		facing_dir = "left" if to_player.x < 0.0 else "right"
	else:
		facing_dir = "up" if to_player.y < 0.0 else "down"
	_pixel_rig.face_vec(to_player if to_player.length_squared() >= 0.01 else _dir_to_vec(facing_dir))
	_idle_greet_cooldown = IDLE_GREET_COOLDOWN
	_idle_active_clip = greet_clip
	_idle_active_is_loop = greet_clip in ["clap", "talk", "look_around", "think", "tap_foot", "sad", "cry", "dance", "hammer", "farm_hoe", "sweep", "push", "pray", "sit_idle"]
	_idle_active_timer = 1.8 if _idle_active_is_loop else 2.4
	_idle_active_tool = ""
	_idle_last_clip = greet_clip
	_pixel_rig_apply_pose(greet_clip)
	if not _idle_active_is_loop:
		_pixel_rig.restart(greet_clip)
	_idle_applied_clip = greet_clip
	_idle_applied_facing = facing_dir
	return true


func _tick_personality_idle(delta: float) -> bool:
	if not _is_v2_personality_eligible():
		if not _idle_active_clip.is_empty():
			_reset_personality_idle()
		return false
	if velocity.length_squared() > 1.0:
		_reset_personality_idle()
		return false
	var profile: Dictionary = _ensure_idle_profile()
	if profile.is_empty():
		return false
	if _idle_greet_cooldown <= 0.0 and _try_trigger_personality_greet(profile):
		return true
	if not _idle_active_clip.is_empty():
		_idle_active_timer -= delta
		var oneshot_done: bool = (not _idle_active_is_loop) and _pixel_rig.has_method(&"is_v2_action_finished") and bool(_pixel_rig.call(&"is_v2_action_finished"))
		if oneshot_done or _idle_active_timer <= 0.0:
			_idle_active_clip = ""
			_idle_active_is_loop = false
			_idle_active_timer = 0.0
			_idle_active_tool = ""
			_idle_applied_clip = ""
			_idle_applied_facing = ""
			var raw_interval: Variant = profile.get("interval", Vector2(3.5, 7.5))
			var interval_v: Vector2 = raw_interval as Vector2 if raw_interval is Vector2 else Vector2(3.5, 7.5)
			var min_gap: float = maxf(1.2, minf(interval_v.x, interval_v.y))
			var max_gap: float = maxf(min_gap + 0.5, maxf(interval_v.x, interval_v.y))
			_idle_next_timer = _rng.randf_range(min_gap, max_gap)
			_pixel_rig.v2_work_tool = ""
			_play_idle(facing_dir)
			return true
		if _idle_applied_facing != facing_dir:
			_pixel_rig.face_vec(_dir_to_vec(facing_dir))
			_idle_applied_facing = facing_dir
		if _idle_applied_clip != _idle_active_clip or _pixel_rig.current_action != _idle_active_clip:
			_pixel_rig_apply_pose(_idle_active_clip)
			if not _idle_active_tool.is_empty():
				_pixel_rig.v2_work_tool = _idle_active_tool
			_idle_applied_clip = _idle_active_clip
		elif not _idle_active_tool.is_empty() and _pixel_rig.v2_work_tool != _idle_active_tool:
			_pixel_rig.v2_work_tool = _idle_active_tool
		return true
	_idle_next_timer -= delta
	if _idle_next_timer > 0.0:
		return false
	var pick: Dictionary = NpcIdleDb.pick_next_idle_clip(profile, _rng, _life_hour(), _idle_last_clip)
	var clip: String = str(pick.get("clip", ""))
	var dur: float = clampf(float(pick.get("duration", 2.4)), 0.8, 12.0)
	var is_loop: bool = bool(pick.get("is_loop", false))
	var work_tool: String = str(pick.get("work_tool", ""))
	if clip.is_empty() or clip == "idle" or not NpcIdleDb.is_valid_daily_clip(clip) or not _pixel_rig.has_action(clip):
		_idle_next_timer = maxf(1.8, dur)
		return false
	_idle_active_clip = clip
	_idle_active_is_loop = is_loop
	_idle_active_timer = dur if is_loop else maxf(dur, 2.4)
	_idle_active_tool = work_tool
	_idle_last_clip = clip
	_pixel_rig.face_vec(_dir_to_vec(facing_dir))
	_pixel_rig_apply_pose(clip)
	if not work_tool.is_empty():
		_pixel_rig.v2_work_tool = work_tool
	if not is_loop:
		_pixel_rig.restart(clip)
	_idle_applied_clip = clip
	_idle_applied_facing = facing_dir
	return true


func _setup_rig(skin_name: String) -> void:
	var meta_path: String = "res://assets/rig/%s/anim_meta.json" % skin_name
	var resolved_skin: String = skin_name if FileAccess.file_exists(meta_path) else "pengelana_v7"
	var pkr: PixelKitRig = PIXEL_KIT_RIG_SCENE.instantiate() as PixelKitRig
	if pkr == null:
		return
	pkr.skin = resolved_skin
	pkr.use_v2_visual = true
	pkr.v2_outfit_key = _resolved_v2_outfit_key()
	pkr.position = Vector2(0.0, PIXEL_KIT_FEET_Y)
	add_child(pkr)
	_pixel_rig = pkr
	_rig = pkr
	sprite.visible = false
	_apply_unique_cloth_tint(pkr)
	var vh: float = pkr.get_visual_height()
	if name_label != null:
		name_label.offset_top = -(vh + 12.0)
		name_label.offset_bottom = -vh
	var shadow: Node2D = get_node_or_null(^"Shadow") as Node2D
	if shadow != null:
		match pkr.get_build_id():
			"hulking": shadow.scale = Vector2(1.52, 1.24)
			"heavy": shadow.scale = Vector2(1.44, 1.20)
			"stout": shadow.scale = Vector2(1.24, 1.15)
			"athletic": shadow.scale = Vector2(1.04, 1.0)
			"slim": shadow.scale = Vector2(0.90, 0.94)
			"child": shadow.scale = Vector2(0.80, 0.85)
			"petite": shadow.scale = Vector2(0.84, 0.90)
			"tall_slim": shadow.scale = Vector2(0.95, 0.98)
			_: shadow.scale = Vector2.ONE


func _dir_to_vec(dir_str: String) -> Vector2:
	match NpcWorkActionFx.normalize_facing_dir(dir_str):
		"up":
			return Vector2.UP
		"left":
			return Vector2.LEFT
		"right":
			return Vector2.RIGHT
		_:
			return Vector2.DOWN


func _play_idle(dir_str: String) -> void:
	if _pixel_rig != null:
		_pixel_rig.face_vec(_dir_to_vec(dir_str))
		_pixel_rig_apply_pose("sit" if _is_sitting_now() else "idle")
		return
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "sit" if _is_sitting_now() else "idle")
		return
	if sprite == null:
		return
	var suffix: String = "side" if (dir_str == "left" or dir_str == "right") else dir_str
	sprite.speed_scale = 1.0
	sprite.flip_h = dir_str == "left"
	var anim_name: StringName = StringName("idle_%s" % suffix)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		sprite.play(anim_name)


func _play_talk(dir_str: String) -> void:
	_reset_personality_idle()
	if _pixel_rig != null:
		_pixel_rig.face_vec(_dir_to_vec(dir_str))
		if _is_sitting_now():
			_pixel_rig_apply_pose("sit")
		elif _pixel_rig.use_v2_visual and _pixel_rig.has_action("talk"):
			_pixel_rig_apply_pose("talk")
		else:
			_pixel_rig_apply_pose("idle")
		return
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "sit" if _is_sitting_now() else "talk_gesture")
		return
	_play_idle(dir_str)
	if sprite != null and not _is_sitting_now():
		sprite.speed_scale = 2.2


func _play_walk(dir_str: String) -> void:
	_reset_personality_idle()
	if _pixel_rig != null:
		_pixel_rig.face_vec(_dir_to_vec(dir_str))
		_pixel_rig_apply_pose("walk")
		return
	if _rig != null:
		_rig.call("face", _dir_to_vec(dir_str))
		_rig.call("play_pose", "walk")
		return
	var suffix: String = "side" if (dir_str == "left" or dir_str == "right") else dir_str
	sprite.speed_scale = 1.0
	sprite.flip_h = dir_str == "left"
	var anim_name: StringName = StringName("walk_%s" % suffix)
	if sprite.sprite_frames != null and sprite.sprite_frames.has_animation(anim_name):
		if sprite.animation != anim_name:
			sprite.play(anim_name)


func _on_interacted(by: Node) -> void:
	if not visible:
		return
	if GameStateStore.ref != null and not npc_name_key.is_empty():
		GameStateStore.ref.flags["met_" + npc_name_key] = true
		if name_label != null:
			name_label.text = tr(npc_name_key)
	if GameStateStore.ref != null and BondDatabase.is_bond_ally(String(name)):
		var bres: Dictionary = GameStateStore.ref.record_daily_bond_talk(String(name))
		if not bres.is_empty() and int(bres.get("new_rank", 0)) > int(bres.get("old_rank", 0)):
			AudioService.ref.play_sfx_id(&"level_up")
			var r_lbl: String = tr(BondDatabase.rank_title_key(int(bres["new_rank"])))
			EventsBus.ref.notification_requested.emit(tr("msg_bond_rank_up") % [tr(npc_name_key), r_lbl])
	if by is Node2D:
		var player_node: Node2D = by as Node2D
		_face_vector(player_node.global_position - global_position, false)
	if behavior_override is DartoFenceDriver and (behavior_override as DartoFenceDriver).try_accept_player_nails():
		return
	if StoryManager.ref != null:
		DialogueBox.pending_activity = get_current_activity()
		DialogueBox.pending_sheet = _get_portrait_sheet()
		DialogueBox.pending_portrait_rect = _get_portrait_rect()
		if StoryManager.ref.try_handle_npc_interaction(npc_name_key, self):
			_is_talking = true
			_play_talk(facing_dir)
			return
		DialogueBox.pending_activity = ""
		DialogueBox.pending_sheet = null
		DialogueBox.pending_portrait_rect = Rect2()
	if _try_handle_side_quest_beat():
		return
	if npc_name_key == "npc_kafilah_name" and CaravanModal.ref != null and EventsBus.ref != null:
		if not _try_defer_service_for_dialogue(&"caravan"):
			_dispatch_service_action(&"caravan")
			return
	if _pending_service_action == &"" and _try_handle_quest_giver_interaction():
		return
	if _pending_service_action == &"" and shop_id == &"arena_master" and QuestOfferModal.ref != null and EventsBus.ref != null:
		if not _try_defer_service_for_dialogue(&"arena"):
			_dispatch_service_action(&"arena")
			return
	if _pending_service_action == &"" and shop_id != &"":
		if not _try_defer_service_for_dialogue(&"shop"):
			_dispatch_service_action(&"shop")
			return
	if _pending_service_action == &"" and teach_skill_id != &"" and not GameStateStore.ref.learned_skills.has(teach_skill_id):
		if teach_cost > 0 and GameStateStore.ref.gold < teach_cost:
			EventsBus.ref.notification_requested.emit(tr("msg_not_enough_gold") % teach_cost)
		elif GameStateStore.ref.learn_skill(teach_skill_id, teach_cost):
			_update_role_badge()
			var sk: Dictionary = SkillDatabase.get_skill(teach_skill_id)
			AudioService.ref.play_sfx_id(&"level_up")
			if not sk.is_empty():
				EventsBus.ref.notification_requested.emit(tr("msg_skill_learned") % tr(String(sk["name_key"])))
	if dialogue != null:
		_is_talking = true
		_play_talk(facing_dir)
		var act_label: String = get_current_activity()
		var dlg_to_emit: DialogueData = dialogue
		var gs: GameStateStore = GameStateStore.ref
		if gs != null and not _is_city_guard_npc(gs):
			var story_ov: Dictionary = StoryDatabase.get_npc_story_override(
				npc_name_key, gs.story_stage, gs.flags, gs.player_name, gs.current_map
			)
			if not story_ov.is_empty():
				var ov_dlg: DialogueData = DialogueData.new()
				ov_dlg.id = StringName("story_%s_%d" % [npc_name_key, gs.story_stage])
				ov_dlg.speaker_key = str(story_ov.get("speaker_key", dialogue.speaker_key))
				var ov_lines: PackedStringArray = PackedStringArray()
				for sl: Variant in story_ov.get("lines", []) as Array:
					ov_lines.append(str(sl))
				ov_dlg.line_keys = ov_lines
				# Fix KRITIS #2: Pada beat Bab 3-5 (carry_dm=true / stage >= 15), pertahankan
				# skrip Dialogue Manager (.dialogue) agar pilihan bercabang NPC tidak pernah
				# dibungkam, sementara reaksi StoryDatabase tampil sebagai tail setelah DM selesai.
				if dialogue.uses_dialogue_manager() and (
					bool(story_ov.get("carry_dm", false)) or gs.story_stage >= 15
				):
					_carry_dialogue_manager_lines(ov_dlg, ov_lines)
				dlg_to_emit = ov_dlg
		if gs != null and dlg_to_emit == dialogue:
			var sq_react: PackedStringArray = _get_side_quest_reaction_lines(gs)
			if not sq_react.is_empty():
				var react_dlg: DialogueData = DialogueData.new()
				react_dlg.id = StringName("sq_react_%s" % npc_name_key)
				react_dlg.speaker_key = dialogue.speaker_key
				react_dlg.line_keys = sq_react
				_carry_dialogue_manager_lines(react_dlg, sq_react)
				dlg_to_emit = react_dlg
		if gs != null and dlg_to_emit == dialogue:
			var prog_note: String = _get_active_quest_progress_line(gs)
			if not prog_note.is_empty():
				var prog_dlg: DialogueData = DialogueData.new()
				prog_dlg.id = dialogue.id
				prog_dlg.speaker_key = dialogue.speaker_key
				var p_lines: PackedStringArray = dialogue.line_keys.duplicate()
				p_lines.append(prog_note)
				prog_dlg.line_keys = p_lines
				_carry_dialogue_manager(prog_dlg, prog_note)
				dlg_to_emit = prog_dlg
		if gs != null and dlg_to_emit == dialogue:
			var cleared_key: String = ""
			if String(name) == "PemburuRaka" and bool(gs.flags.get("boss_slaver_captain", false)):
				cleared_key = "dlg_world_cleared_raka"
			elif String(name) == "PertapaSura" and bool(gs.flags.get("boss_witch", false)):
				cleared_key = "dlg_world_cleared_sura"
			elif String(name) == "PenjagaNila" and bool(gs.flags.get("boss_kryos", false)):
				cleared_key = "dlg_world_cleared_nila"
			if not cleared_key.is_empty():
				var clr_dlg: DialogueData = DialogueData.new()
				clr_dlg.id = dialogue.id
				clr_dlg.speaker_key = dialogue.speaker_key
				var c_lines: PackedStringArray = dialogue.line_keys.duplicate()
				c_lines.append(cleared_key)
				clr_dlg.line_keys = c_lines
				_carry_dialogue_manager(clr_dlg, cleared_key)
				dlg_to_emit = clr_dlg
		if gs != null and not gs.is_indoor and dlg_to_emit == dialogue:
			var is_rain_now: bool = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
			var is_night_now: bool = NightLightFx.night_factor(gs.world_hour) >= 0.55
			if is_rain_now or is_night_now:
				var pick: int = (abs(name.hash()) % 3) + 1
				var extra_key: String = ("dlg_weather_rain_%d" % pick) if is_rain_now else ("dlg_weather_night_%d" % pick)
				if act_label.is_empty():
					act_label = "Berteduh dari hujan" if is_rain_now else "Menikmati malam yang tenang"
				var tmp_dlg: DialogueData = DialogueData.new()
				tmp_dlg.id = dialogue.id
				tmp_dlg.speaker_key = dialogue.speaker_key
				var lines: PackedStringArray = dialogue.line_keys.duplicate()
				lines.append(extra_key)
				tmp_dlg.line_keys = lines
				_carry_dialogue_manager(tmp_dlg, extra_key)
				dlg_to_emit = tmp_dlg
		DialogueBox.pending_activity = act_label
		DialogueBox.pending_sheet = _get_portrait_sheet()
		DialogueBox.pending_portrait_rect = _get_portrait_rect()
		EventsBus.ref.dialogue_requested.emit(dlg_to_emit)
	elif GameStateStore.ref != null:
		var prog_only: String = _get_active_quest_progress_line(GameStateStore.ref)
		if not prog_only.is_empty():
			_emit_quest_dialogue(StringName("q_progress_%s" % npc_name_key), PackedStringArray([prog_only]))


func _apply_unique_cloth_tint(pkr: PixelKitRig) -> void:
	if pkr.use_v2_visual:
		return
	var key_id: String = String(name)
	if CANONICAL_SKIN_OWNERS.has(key_id) or EXCLUSIVE_STORY_SKINS.has(key_id):
		return
	# Seragam resmi institusi (Murid Akademi Cahaya & Prajurit Garnisun Kota) dijaga tetap seragam
	if pkr.skin in ["acad_student_m_v7", "acad_student_f_v7", "knight_v7_2"]:
		return
	var seed_str: String = key_id + "|" + npc_name_key
	var h: int = absi(seed_str.hash())
	var palette_shifts: Array[float] = [-0.38, -0.27, -0.16, 0.14, 0.24, 0.35, 0.44]
	var shift: float = palette_shifts[h % palette_shifts.size()]
	var sat_sc: float = 0.90 + float((h / 7) % 5) * 0.05
	var val_sc: float = 0.92 + float((h / 35) % 4) * 0.05
	var mat: ShaderMaterial = ShaderMaterial.new()
	mat.shader = NPC_CLOTH_SHADER
	mat.set_shader_parameter(&"hue_shift", shift)
	mat.set_shader_parameter(&"sat_scale", sat_sc)
	mat.set_shader_parameter(&"val_scale", val_sc)
	pkr.set_sprite_material(mat)


func _has_unique_mc_portrait() -> bool:
	# Tokoh unik pemegang skin 1-ke-1 memakai potret asli dari skin eksklusifnya agar 100% serasi dengan wujud di peta
	if EXCLUSIVE_STORY_SKINS.has(_resolved_v2_outfit_key()):
		return false
	if sprite_sheet == null:
		return false
	var rp: String = sprite_sheet.resource_path
	return rp.contains("npc_mc_") and int(sprite_sheet.get_size().x) == 512 and int(sprite_sheet.get_size().y) == 224


func _get_v2_portrait_tex() -> Texture2D:
	var key: String = _resolved_v2_outfit_key()
	var v2_tex: Texture2D = V2Portrait.for_npc(key)
	if v2_tex != null:
		return v2_tex
	if _pixel_rig != null and _pixel_rig.use_v2_visual and not _pixel_rig.skin.is_empty():
		var skin_tex: Texture2D = V2Portrait.for_skin(_pixel_rig.skin, key)
		if skin_tex != null:
			return skin_tex
	return null


func _get_portrait_rect() -> Rect2:
	var v2_tex: Texture2D = _get_v2_portrait_tex()
	if v2_tex != null:
		return Rect2(Vector2.ZERO, v2_tex.get_size())
	if _has_unique_mc_portrait():
		return Rect2()
	return _pixel_rig.get_portrait_rect() if _pixel_rig != null else Rect2()


func _get_portrait_sheet() -> Texture2D:
	var v2_tex: Texture2D = _get_v2_portrait_tex()
	if v2_tex != null:
		return v2_tex
	if _has_unique_mc_portrait():
		return sprite_sheet
	if _pixel_rig != null:
		var sheet_path: String = "res://assets/rig/%s/sheet.png" % rig_skin
		if ResourceLoader.exists(sheet_path):
			return ResourceLoader.load(sheet_path) as Texture2D
	if not rig_skin.is_empty():
		var parts_path: String = "res://assets/rig/%s/parts.png" % rig_skin
		if ResourceLoader.exists(parts_path):
			return ResourceLoader.load(parts_path) as Texture2D
	return sprite_sheet


func _try_handle_side_quest_beat() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or npc_name_key.is_empty():
		return false

	# 1) Desa Kincir (sq_batas_ladang): kesaksian jujur Darma soal patok & utusan Serikat Dagang
	if npc_name_key == "npc_darma_name" and not bool(gs.flags.get("meadow_darma_heard", false)):
		if gs.is_quest_accepted(&"sq_batas_ladang") or bool(gs.flags.get("meadow_boundary_inspected", false)):
			gs.grant_rewards(10, 0)
			gs.set_flag(&"meadow_darma_heard", true)
			_emit_quest_dialogue(&"sq_beat_darma", PackedStringArray([
				"Tunggu dulu, jangan salah paham! Aku memang petani pendatang yang baru menyewa lahan di sisi timur kincir ini.",
				"Utusan Serikat Dagang Simpang Rantau yang memberiku modal benih dan menyuruh memasang patok itu kemarin. Tapi aku tidak pernah ingin merampas ladang keluarga Pak Joko!",
				"Sampaikan pada Pak Joko bahwa aku bersedia menggeser patoknya kembali sesuai batas lama dan ikut menjaga gandum dari bandit pengacau.",
			]))
			return true

	# 2) Dapur Umum Kota Bawah (sq_dapur_bawah): serahkan pasokan gandum Desa Kincir ke Guru Lestari
	if npc_name_key == "npc_lestari" and not bool(gs.flags.get("supply_delivered_lestari", false)):
		if gs.is_quest_accepted(&"sq_dapur_bawah") and bool(gs.flags.get("supply_road_recovered", false)):
			gs.grant_rewards(15, 0)
			gs.set_flag(&"supply_delivered_lestari", true)
			_emit_quest_dialogue(&"sq_beat_lestari_supply", PackedStringArray([
				"Ya ampun, karung gandum dari Desa Kincir! Persediaan Dapur Umum Kota Bawah nyaris habis sejak kafilah Padang Angin tertahan di Jalan Raya Lama.",
				"Terima kasih banyak sudah menyelamatkan dan mengantarkannya sendiri! Warga pekerja di sini akhirnya bisa makan hangat malam ini.",
				"Sampaikan salam terima kasihku kepada Wati dan warga Desa Kincir ya!",
			]))
			return true

	# 3) Penyelidikan Penyelundupan Serpihan Kristal (sq_jejak_serikat -> Bab 6): Kapten Bratasena
	if npc_name_key == "npc_bratasena" and not bool(gs.flags.get("clue_smuggle_gate", false)):
		if gs.is_quest_accepted(&"sq_jejak_serikat") or bool(gs.flags.get("clue_smuggle_crate", false)):
			gs.grant_rewards(10, 0)
			gs.set_flag(&"clue_smuggle_gate", true)
			_emit_quest_dialogue(&"sq_beat_bratasena_smuggle", PackedStringArray([
				"Peti berat berdebu kristal biru di Pasar? Tunggu... biar kuperiksa buku manifest Gerbang Seribu Lentera pekan ini.",
				"Benar dugaanmu! Tiga gerobak dari jalur timur melintas dengan izin 'bijih besi murni' bertanda tangan pejabat Serikat Dagang Simpang Rantau sehingga lolos dari pemeriksaan peti.",
				"Bawa catatan gerbang ini ke Petugas Dewan di Balai Dewan! Garnisun tidak akan menutup mata jika serpihan kristal diselundupkan lewat gerbang kami.",
			]))
			return true

	# 4) Penyelidikan Penyelundupan Serpihan Kristal (sq_jejak_serikat -> Bab 6): Petugas Dewan
	if npc_name_key == "npc_dewan" and not bool(gs.flags.get("clue_smuggle_dewan", false)):
		if gs.is_quest_accepted(&"sq_jejak_serikat") or bool(gs.flags.get("clue_smuggle_crate", false)):
			gs.grant_rewards(15, 0)
			gs.set_flag(&"clue_smuggle_dewan", true)
			_emit_quest_dialogue(&"sq_beat_dewan_smuggle", PackedStringArray([
				"Faktur Lembah Besi menuju Simpang Rantau hingga Teluk Karang, tanpa segel pajak Dewan... ini pelanggaran berat oleh jaringan Serikat Dagang!",
				"Dewan Kota resmi mencatat berkas ini. Sejak lama kami curiga mengapa pasokan pangan dan pajak karavan timur kian timpang. Ternyata ada yang menyelundupkan serpihan kristal.",
				"Kabarlah kembali ke Juru Lelang Bastian. Begitu jalur menuju Lembah Besi & Simpang Rantau dibuka, surat mandat Dewan akan menyertai penyelidikanmu!",
			]))
			return true

	return false


func _get_side_quest_reaction_lines(gs: GameStateStore) -> PackedStringArray:
	match npc_name_key:
		"npc_joko_name":
			if gs.claimed_quests.has(&"sq_batas_ladang"):
				return PackedStringArray([
					"Sejak batas ladang beres dan bandit pengacau dihalau, aku dan Darma kini saling bantu menggiling gandum di kincir!",
				])
		"npc_darma_name":
			if gs.claimed_quests.has(&"sq_batas_ladang"):
				return PackedStringArray([
					"Terima kasih sudah menengahi kami dengan Pak Joko. Kami sepakat tak lagi mau diadu domba oleh utusan Serikat Dagang.",
				])
		"npc_wati_name":
			if gs.claimed_quests.has(&"sq_dapur_bawah"):
				return PackedStringArray([
					"Kabar dari Kota Bawah bilang Dapur Umum Guru Lestari kembali mengepul hangat berkat kiriman gandum yang kamu antar!",
				])
			if gs.claimed_quests.has(&"sq_batas_ladang"):
				return PackedStringArray([
					"Desa Kincir jauh lebih tenang sekarang! Bandit pengacau berkurang dan Pak Joko sudah berdamai dengan Darma.",
				])
		"npc_teguh_name":
			if gs.claimed_quests.has(&"sq_air_sungai_senja"):
				return PackedStringArray([
					"Air Sungai Senja sekarang bening lagi seperti dulu. Para nelayan sampai ke hilir mulai melapor tangkapan ikan kembali melimpah!",
				])
		"npc_bastian":
			if gs.claimed_quests.has(&"sq_jejak_serikat"):
				return PackedStringArray([
					"Berkas penyelundupan serpihan kristal sudah di tangan Dewan. Mata para agen Serikat Dagang di pasar sekarang jauh lebih gelisah!",
				])
		"npc_bratasena":
			if gs.claimed_quests.has(&"sq_jejak_serikat"):
				return PackedStringArray([
					"Semua karavan dari arah timur sekarang wajib membuka peti di gerbang. Begitu jalur Lembah Besi terbuka, kita bongkar akarnya!",
				])
		"npc_dewan":
			if gs.claimed_quests.has(&"sq_jejak_serikat"):
				return PackedStringArray([
					"Mandat penyelidikan Dewan terhadap perdagangan serpihan kristal Lembah Besi dan Simpang Rantau telah resmi disahkan.",
				])
	return PackedStringArray()


func _try_handle_quest_giver_interaction() -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or npc_name_key.is_empty():
		return false
	var snap: Dictionary = gs.quest_snapshot()
	var q_info: Dictionary = QuestDatabase.quests_for_giver(npc_name_key, snap, gs.accepted_quests, gs.claimed_quests)

	# 1) Serahkan misi yang sudah selesai (berlaku termasuk untuk pedagang/guru jika misinya sudah diterima & tuntas)
	var ready_list: Array = q_info.get("ready", []) as Array
	for raw_rq: Variant in ready_list:
		var rq: Dictionary = raw_rq as Dictionary
		var rqid: StringName = rq["id"] as StringName
		if shop_id != &"" and not gs.accepted_quests.has(rqid):
			continue
		if gs.turn_in_quest(rqid):
			if AudioService.ref != null:
				AudioService.ref.play_sfx_id(&"level_up")
			var rew_parts: PackedStringArray = PackedStringArray([
				tr("ui_quest_reward_fmt") % [int(rq.get("reward_gold", 0)), int(rq.get("reward_exp", 0))]
			])
			var r_items: Dictionary = rq.get("reward_items", {}) as Dictionary
			for ik: Variant in r_items.keys():
				var qty: int = int(r_items[ik])
				if qty > 0:
					rew_parts.append("+%d %s" % [qty, ItemDatabase.display_name(StringName(str(ik)))])
			var rew_str: String = " · ".join(rew_parts)
			if EventsBus.ref != null:
				EventsBus.ref.notification_requested.emit(
					tr("msg_quest_turned_in") % [tr(String(rq.get("name_key", ""))), rew_str]
				)
			if get_parent() != null and DisplayServer.get_name() != "headless":
				DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -34.0), "+%dG +%d EXP" % [int(rq.get("reward_gold", 0)), int(rq.get("reward_exp", 0))], Color(1.0, 0.90, 0.36))
			var t_lines: PackedStringArray = PackedStringArray()
			for ln: Variant in (rq.get("turnin_lines", []) as Array):
				t_lines.append(str(ln))
			if t_lines.is_empty():
				t_lines.append("Terima kasih! Misi '%s' telah tuntas." % tr(String(rq.get("name_key", ""))))
			_emit_quest_dialogue(StringName("q_turnin_%s" % String(rqid)), t_lines)
			_update_role_badge()
			return true

	# 2) Tawarkan misi baru (jangan menghalangi toko aktif atau guru yang jurusnya belum dipelajari)
	if shop_id != &"":
		return false
	if teach_skill_id != &"" and not gs.learned_skills.has(teach_skill_id):
		return false
	var avail_list: Array = q_info.get("available", []) as Array
	if avail_list.is_empty():
		return false
	var aq: Dictionary = avail_list[0] as Dictionary
	var aqid: StringName = aq["id"] as StringName
	var o_lines: PackedStringArray = PackedStringArray()
	for ln2: Variant in (aq.get("offer_lines", []) as Array):
		o_lines.append(str(ln2))
	if o_lines.is_empty():
		o_lines.append(tr(String(aq.get("desc_key", ""))))
	_pending_offer_quest_id = aqid
	_emit_quest_dialogue(StringName("q_offer_%s" % String(aqid)), o_lines)
	return true


## Keeps the base greeting's Dialogue Manager script on an appended variant; the appended
## line is shown after the DM conversation ends (line_keys stays the plain fallback).
func _carry_dialogue_manager(variant: DialogueData, appended_key: String) -> void:
	_carry_dialogue_manager_lines(variant, PackedStringArray([appended_key]))


## Mempertahankan skrip Dialogue Manager pada varian dialog dengan daftar baris ekor (tail_keys).
func _carry_dialogue_manager_lines(variant: DialogueData, extra_lines: PackedStringArray) -> void:
	if dialogue == null or not dialogue.uses_dialogue_manager():
		return
	variant.dm_resource = dialogue.dm_resource
	variant.dm_title = dialogue.dm_title
	variant.tail_keys = extra_lines


## Fix KRITIS #1: Deteksi 7 Penjaga Kota Lumina (kgate/kpasar/kakademi/kpermukiman/kbawah/ibu_kota)
## yang masih berbagi npc_name_key = "npc_guard_name" agar tidak tertimpa dialog Penjaga Desa.
func _is_city_guard_npc(gs: GameStateStore) -> bool:
	if npc_name_key != "npc_guard_name":
		return false
	if dialogue != null:
		if dialogue.id == &"guard_gate_greet":
			return true
		if dialogue.resource_path.contains("guard_gate_greet"):
			return true
		if dialogue.dm_resource != null and dialogue.dm_resource.resource_path.contains("guard_gate_greet"):
			return true
	if gs != null and StoryDatabase.is_city_guard_map(gs.current_map):
		return true
	return false


## Fix TINGGI #3: Pita milestone cerita untuk dialog sapaan NPC layanan (Toko/Tempa/Kafilah/Lelang/Arena/Katedral).
## Pertama kali menyapa di tiap pita babak baru, .dialogue diputar dulu lalu otomatis membuka layanan;
## interaksi ulang pada pita yang sama langsung membuka layanan tanpa memperlambat belanja.
static func service_dialogue_band(stage: int) -> int:
	if stage <= 7:
		return 0
	if stage <= 10:
		return 1
	if stage <= 13:
		return 2
	if stage <= 15:
		return 3
	if stage == 16:
		return 4
	if stage == 17:
		return 5
	return 6


func _try_defer_service_for_dialogue(action: StringName) -> bool:
	var gs: GameStateStore = GameStateStore.ref
	if dialogue == null or gs == null or EventsBus.ref == null:
		return false
	var dlg_key: String = String(dialogue.id) if dialogue.id != &"" else npc_name_key
	if dlg_key.is_empty():
		return false
	var flag_key: String = "svc_dlg_%s" % dlg_key
	var cur_band: int = service_dialogue_band(gs.story_stage)
	if int(gs.flags.get(flag_key, -1)) == cur_band:
		return false
	gs.flags[flag_key] = cur_band
	_pending_service_action = action
	return true


func _dispatch_service_action(action: StringName) -> void:
	if EventsBus.ref == null:
		return
	match action:
		&"caravan":
			if CaravanModal.ref != null:
				var origin_rid: StringName = WorldLayout.id_from_path(GameStateStore.ref.current_map) if GameStateStore.ref != null else &"road"
				EventsBus.ref.caravan_requested.emit(origin_rid, tr(npc_name_key))
		&"arena":
			if QuestOfferModal.ref != null:
				EventsBus.ref.arena_board_requested.emit()
		&"shop":
			if shop_id != &"":
				var title: String = shop_title_key if not shop_title_key.is_empty() else npc_name_key
				EventsBus.ref.shop_requested.emit(shop_id, title, shop_item_ids)


func _emit_quest_dialogue(dlg_id: StringName, lines: PackedStringArray) -> void:
	if EventsBus.ref == null or lines.is_empty():
		return
	_is_talking = true
	_play_talk(facing_dir)
	var dlg: DialogueData = DialogueData.new()
	dlg.id = dlg_id
	dlg.speaker_key = npc_name_key
	dlg.line_keys = lines
	DialogueBox.pending_activity = get_current_activity()
	DialogueBox.pending_sheet = _get_portrait_sheet()
	DialogueBox.pending_portrait_rect = _get_portrait_rect()
	EventsBus.ref.dialogue_requested.emit(dlg)


func _get_active_quest_progress_line(gs: GameStateStore) -> String:
	if npc_name_key.is_empty():
		return ""
	var snap: Dictionary = gs.quest_snapshot()
	var q_info: Dictionary = QuestDatabase.quests_for_giver(npc_name_key, snap, gs.accepted_quests, gs.claimed_quests)
	var active_list: Array = q_info.get("active", []) as Array
	if active_list.is_empty():
		return ""
	var q: Dictionary = active_list[0] as Dictionary
	var p_lines: Array = q.get("progress_lines", []) as Array
	var prog: String = QuestDatabase.progress_text(q, snap)
	var base_txt: String = str(p_lines[0]) if not p_lines.is_empty() else tr(String(q.get("desc_key", "")))
	return "%s (%s: %s)" % [base_txt, tr(String(q.get("name_key", ""))), prog]


func _on_dialogue_finished(_id: StringName) -> void:
	if _is_talking:
		_is_talking = false
		_reset_personality_idle()
		if _life_seated:
			var seat_facings: Array = _life_spot.get("facing", []) as Array
			if not seat_facings.is_empty():
				facing_dir = str(seat_facings[clampi(_life_slot, 0, seat_facings.size() - 1)])
		elif _has_schedule and not _cur_slot.is_empty():
			facing_dir = str(_cur_slot.get("facing", facing_dir))
		if sprite != null:
			sprite.speed_scale = 1.0
		_play_idle(facing_dir)
		if _pending_offer_quest_id != &"":
			var offer_id: StringName = _pending_offer_quest_id
			_pending_offer_quest_id = &""
			if EventsBus.ref != null:
				EventsBus.ref.quest_offer_requested.emit(offer_id, tr(npc_name_key))
		elif _pending_service_action != &"":
			var svc_act: StringName = _pending_service_action
			_pending_service_action = &""
			_dispatch_service_action(svc_act)
	_update_role_badge()


# =====================================================================
# Kehidupan NPC ala Sims: waktu bebas → pilih benda aktif sesuai kebutuhan;
# malam → pulang & masuk rumah; hujan → pulang / berteduh.
# =====================================================================

func _setup_life() -> void:
	if not _has_schedule or _is_guard():
		return
	var map_root: Node2D = _find_map_root()
	if map_root == null:
		return
	var map_id: String = map_root.scene_file_path.get_file().get_basename()
	var spots: Array = NpcLifeSpotDatabase.get_spots(map_id)
	if spots.is_empty():
		return
	_life_map_root = map_root
	_life_map_id = map_id
	_life_map_key = "%s#%d" % [map_id, map_root.get_instance_id()]
	_life_spots = spots
	_life = NpcLife.new(_rng)
	var night_slot: Dictionary = NpcScheduleDatabase.get_slot_for_hour(String(name), 2.0)
	_life_home = NpcLife.resolve_home(map_id, String(name), night_slot.get("pos", _home_local) as Vector2)
	_life_saved_layer = collision_layer
	_life_saved_mask = collision_mask
	_life_retry = _rng.randf_range(0.0, 1.5)
	# Istirahat pertama acak supaya pekerja tidak istirahat serempak, sebagian langsung aktif sejak awal.
	_work_break_in = _rng.randf_range(0.15, WORK_BREAK_EVERY.y) * GAME_HOUR_SECONDS


func _find_map_root() -> Node2D:
	var n: Node = get_parent()
	while n != null:
		if n is Node2D and n.scene_file_path.begins_with("res://maps/"):
			return n as Node2D
		n = n.get_parent()
	return null


func _exit_tree() -> void:
	if EventsBus.ref != null:
		if EventsBus.ref.dialogue_finished.is_connected(_on_dialogue_finished):
			EventsBus.ref.dialogue_finished.disconnect(_on_dialogue_finished)
		if EventsBus.ref.player_stats_changed.is_connected(_update_role_badge):
			EventsBus.ref.player_stats_changed.disconnect(_update_role_badge)
		if EventsBus.ref.quest_updated.is_connected(_update_role_badge):
			EventsBus.ref.quest_updated.disconnect(_update_role_badge)
	if _emote_tween != null and _emote_tween.is_valid():
		_emote_tween.kill()
	_emote_tween = null
	if _life != null and not _life_spot.is_empty():
		_life_set_seat_flag(false)
		NpcLife.release(_life_map_key, _life_spot, get_instance_id())


func _life_origin() -> Vector2:
	return _life_map_root.global_position if is_instance_valid(_life_map_root) else _map_origin


func _life_hour() -> float:
	return (GameStateStore.ref.world_hour if GameStateStore.ref != null else 9.0) + _hour_offset


## "" = jam kerja (jadwal biasa), "free" = waktu bebas, "night" = jam tidur, "rain" = hujan.
func _life_mode_for(hour: float) -> String:
	if _is_guard():
		return ""
	if _is_raining:
		return "rain"
	var h: float = fposmod(hour, 24.0)
	if h >= LIFE_NIGHT_START or h < LIFE_NIGHT_END:
		return "night"
	if str(_cur_slot.get("pose", "idle")) in LIFE_FREE_POSES:
		return "free"
	return ""


## Jam kerja diselingi istirahat: selama istirahat NPC diperlakukan seperti waktu bebas.
func _life_apply_work_break(mode: String, delta: float) -> String:
	if mode != "":
		_on_break = false
		return mode
	if _on_break:
		_break_left -= delta
		if _break_left > 0.0:
			return "free"
		_on_break = false
		_work_break_in = _rng.randf_range(WORK_BREAK_EVERY.x, WORK_BREAK_EVERY.y) * GAME_HOUR_SECONDS
		return ""
	_work_break_in -= delta
	if _work_break_in > 0.0:
		return ""
	_on_break = true
	_break_left = _rng.randf_range(WORK_BREAK_LENGTH.x, WORK_BREAK_LENGTH.y) * GAME_HOUR_SECONDS
	_life_retry = 0.0
	return "free"


func _life_spot_fits_mode(spot: Dictionary, mode: String) -> bool:
	if spot.is_empty():
		return false
	match mode:
		"night":
			return str(spot.get("id", "")) == str(_life_home.get("id", ""))
		"rain":
			if bool(spot.get("shelter", false)) or str(spot.get("id", "")) == str(_life_home.get("id", "")):
				return true
			if _rain_behavior(_life_hour()) == &"umbrella_commuter":
				var kind: String = str(spot.get("kind", ""))
				return kind != "bench" and kind != "home" and kind != "inn" and not spot.has("door")
			return false
	return true


## Saat NPC baru dimuat di malam/hujan: langsung berada di rumah/tempat teduh (tanpa berjalan dari titik jadwal).
func _life_place_at_start() -> bool:
	_is_raining = WeatherOverlay.ref != null and WeatherOverlay.ref.weather_mode == &"rain"
	var mode: String = _life_mode_for(_life_hour())
	if mode != "night" and mode != "rain":
		return false
	_life_mode = mode
	_life_pick(mode, _life_hour())
	if _life_state != LifeState.GOING:
		return false
	global_position = _life_target()
	_last_pos = global_position
	_life_arrive(true)
	return true


## Satu frame kehidupan. false = serahkan ke perilaku jadwal biasa (jam kerja / tidak ada aktivitas layak).
func _process_life(delta: float) -> bool:
	var hour: float = _life_hour()
	_life.rise(delta / GAME_HOUR_SECONDS)
	var mode: String = _life_apply_work_break(_life_mode_for(hour), delta)
	if mode == "":
		if _life_state != LifeState.NONE:
			_life_stop()
		_life_mode = ""
		return false
	if mode != _life_mode:
		_life_mode = mode
		_life_retry = 0.0
		if _life_state != LifeState.NONE and not _life_spot_fits_mode(_life_spot, mode):
			_life_stop()
	match _life_state:
		LifeState.NONE:
			if _life_linger > 0.0:
				_life_linger -= delta
				velocity = Vector2.ZERO
				if not _tick_personality_idle(delta):
					_play_idle(facing_dir)
				_try_social_chatter(delta)
				return true
			if _life_retry > 0.0:
				_life_retry -= delta
				return false
			_life_pick(mode, hour)
			if _life_state == LifeState.NONE:
				_life_retry = LIFE_RETRY
				return false
			return true
		LifeState.GOING:
			_life_process_going(delta)
			return true
		LifeState.DOING:
			_life_process_doing(delta)
			return true
		LifeState.INSIDE:
			velocity = Vector2.ZERO
			_life.satisfy(_life_spot.get("needs", {}) as Dictionary, delta / GAME_HOUR_SECONDS, false)
			if _life_timer > 0.0:
				_life_timer = maxf(0.0, _life_timer - delta)
			if _life_mode == "free" and _life_timer <= 0.0:
				_life_finish()
			return true
	return false


func _life_blocked_spots() -> Array[String]:
	var blocked: Array[String] = []
	for sv: Variant in _life_spots:
		var spot: Dictionary = sv as Dictionary
		var seat: SeatInteractable = _life_seat_node(spot)
		if seat != null and seat.is_player_seated():
			blocked.append(str(spot.get("id", "")))
	return blocked


func _life_pick(mode: String, hour: float) -> void:
	var from_local: Vector2 = global_position - _life_origin()
	var pick: Dictionary = {}
	match mode:
		"night":
			if not _life_home.is_empty() and NpcLife.free_slot(_life_map_key, _life_home) >= 0:
				pick = {"spot": _life_home, "slot": NpcLife.free_slot(_life_map_key, _life_home)}
		"rain":
			var rain_beh: StringName = _rain_behavior(hour)
			var energy_n: float = float(_life.needs.get("energy", 0.3)) if _life != null else 0.3
			pick = NpcLife.choose_rain_spot(_life_map_key, _life_spots, from_local, hour, _life_home, LIFE_HOME_NEAR_RAIN, rain_beh, energy_n, _rng)
		_:
			var mkt_day: bool = GameStateStore.ref != null and GameStateStore.ref.is_market_day()
			pick = _life.choose(_life_map_key, _life_spots, from_local, hour, str(_life_home.get("id", "")),
				_life_last_id, _rng, _life_blocked_spots(), mkt_day)
			if pick.is_empty() and _on_break:
				# Istirahat tapi tak ada kebutuhan mendesak: jalan-jalan sebentar.
				for sv: Variant in _life_spots:
					var st: Dictionary = sv as Dictionary
					if str(st.get("kind", "")) == "stroll" and NpcLife.free_slot(_life_map_key, st) >= 0:
						pick = {"spot": st, "slot": NpcLife.free_slot(_life_map_key, st)}
						break
	if pick.is_empty():
		return
	var spot: Dictionary = pick["spot"] as Dictionary
	var slot: int = int(pick["slot"])
	if not NpcLife.reserve(_life_map_key, spot, slot, get_instance_id()):
		return
	_life_spot = spot
	_life_slot = slot
	_life_state = LifeState.GOING
	_reset_goal_tracking()
	var dur: Vector2 = spot.get("duration", Vector2(0.6, 1.2)) as Vector2
	_life_timer = _rng.randf_range(dur.x, dur.y) * GAME_HOUR_SECONDS
	_life_stroll.clear()
	if str(spot.get("kind", "")) == "stroll":
		_life_build_stroll(spot, from_local)
	var icon: String = "home" if mode == "night" else ("rain" if mode == "rain" else str(spot.get("icon", _life.top_need(spot.get("needs", {}) as Dictionary))))
	_show_emote(icon)


## 3–4 titik jalan-jalan acak, tidak terlalu dekat satu sama lain (rute keliling, bukan mondar-mandir).
func _life_build_stroll(spot: Dictionary, from_local: Vector2) -> void:
	var pts: Array = (spot.get("points", []) as Array).duplicate()
	var last: Vector2 = from_local
	var min_step: float = 55.0 if pts.size() <= 6 else 85.0
	var max_step: float = 560.0
	var want: int = mini(_rng.randi_range(3, 4), pts.size())
	while _life_stroll.size() < want and not pts.is_empty():
		var idx: int = _rng.randi_range(0, pts.size() - 1)
		var p: Vector2 = pts[idx] as Vector2
		pts.remove_at(idx)
		var d: float = p.distance_to(last)
		if d < min_step or d > max_step:
			continue
		_life_stroll.append(p)
		last = p
	if _life_stroll.is_empty():
		var fallback: Array = spot.get("points", []) as Array
		if not fallback.is_empty():
			_life_stroll.append(fallback[_rng.randi_range(0, fallback.size() - 1)] as Vector2)


func _life_target() -> Vector2:
	if not _life_stroll.is_empty():
		return _life_origin() + _life_stroll[0]
	return _life_origin() + NpcLifeSpotDatabase.stand_point(_life_spot, _life_slot)


func _life_process_going(delta: float) -> void:
	var is_stroll: bool = str(_life_spot.get("kind", "")) == "stroll"
	_try_social_chatter(delta)
	if is_stroll:
		_life.satisfy(_life_spot.get("needs", {}) as Dictionary, delta / GAME_HOUR_SECONDS, true)
	if not _walk_to(_life_target(), delta):
		return
	if is_stroll:
		if not _life_stroll.is_empty():
			_life_stroll.remove_at(0)
		if _life_stroll.is_empty():
			_life_finish()
		else:
			_reset_goal_tracking()
		return
	_life_arrive(false)


func _life_arrive(instant: bool) -> void:
	velocity = Vector2.ZERO
	var kind: String = str(_life_spot.get("kind", ""))
	if _life_spot.has("door"):
		_life_enter(instant)
		return
	var facings: Array = _life_spot.get("facing", []) as Array
	if not facings.is_empty():
		facing_dir = str(facings[clampi(_life_slot, 0, facings.size() - 1)])
	if kind == "bench":
		_reset_personality_idle()
		var seats: Array = _life_spot["seats"] as Array
		collision_layer = 0
		collision_mask = 0
		global_position = _life_origin() + (seats[clampi(_life_slot, 0, seats.size() - 1)] as Vector2)
		_life_seated = true
		_life_set_seat_flag(true)
		_play_pose_or_idle("sit", facing_dir)
	else:
		_life_pose_timer = 0.0
	_life_chat_timer = _rng.randf_range(3.0, 6.0)
	_life_state = LifeState.DOING


func _life_process_doing(delta: float) -> void:
	velocity = Vector2.ZERO
	var company: bool = NpcLife.occupants(_life_map_key, _life_spot, get_instance_id()) > 0
	_life.satisfy(_life_spot.get("needs", {}) as Dictionary, delta / GAME_HOUR_SECONDS, company)
	if _life_seated:
		_reset_personality_idle()
		_play_pose_or_idle("sit", facing_dir)
	else:
		_try_social_chatter(delta)
		var companion: NpcActor = _nearest_spot_companion(72.0) if company else null
		if companion != null and _idle_active_clip.is_empty():
			var to_comp: Vector2 = companion.global_position - global_position
			if absf(to_comp.x) >= absf(to_comp.y):
				facing_dir = "left" if to_comp.x < 0.0 else "right"
			else:
				facing_dir = "up" if to_comp.y < 0.0 else "down"
		_life_pose_timer -= delta
		if _life_pose_timer <= 0.0:
			# Bila ada teman di spot yang sama, lebih sering bercakap-cakap/tertawa; sendiri = tenang & menoleh sesekali.
			var poses: Array = _life_spot.get("poses", ["idle"]) as Array
			var idle_chance: float = 0.25 if company else 0.5
			if _rng.randf() < idle_chance:
				_life_pose = "idle"
			elif company and _rng.randf() < 0.5:
				var chat_poses: Array[String] = ["talk_gesture", "laugh", "nod"]
				_life_pose = chat_poses[_rng.randi_range(0, chat_poses.size() - 1)]
			else:
				_life_pose = str(poses[_rng.randi_range(0, poses.size() - 1)])
			if _life_pose == "sleep" and _should_block_sleep_or_energy():
				_life_pose = "idle"
			_life_pose_timer = _rng.randf_range(4.0, 8.0)
		if _life_pose == "sleep" and _should_block_sleep_or_energy():
			_life_pose = "idle"
		if _life_pose == "idle":
			var facings: Array = _life_spot.get("facing", []) as Array
			var base_dir: String = facing_dir if companion != null else (str(facings[clampi(_life_slot, 0, facings.size() - 1)]) if not facings.is_empty() else facing_dir)
			if not _tick_personality_idle(delta):
				_play_idle(_idle_glance(base_dir, delta))
		else:
			_reset_personality_idle()
			_play_pose_or_idle(_life_pose, facing_dir)
	if company:
		_life_chat_timer -= delta
		if _life_chat_timer <= 0.0:
			_life_chat_timer = _rng.randf_range(4.5, 8.0)
			if _get_profession_id() == &"scholar" and _ambient_timer <= 0.0 and _rng.randf() < 0.55:
				var acad_ems: Array[StringName] = [&"smile", &"idea", &"book", &"constellation"]
				show_compact_emote(acad_ems[_rng.randi_range(0, acad_ems.size() - 1)], 2.0)
			else:
				_show_emote("social")
	_tick_academy_study_feedback(delta, _life_pose)
	var rain_commuting: bool = _life_mode == "rain" and _rain_behavior(_life_hour()) == &"umbrella_commuter"
	if _life_mode == "free" or rain_commuting:
		_life_timer = maxf(0.0, _life_timer - delta)
		if _life_timer <= 0.0:
			_life_finish()


func _nearest_spot_companion(max_dist: float) -> NpcActor:
	var tree: SceneTree = get_tree()
	if tree == null:
		return null
	var cur_id: String = str(_life_spot.get("id", ""))
	var best: NpcActor = null
	var best_d: float = max_dist
	for other: Node in tree.get_nodes_in_group(&"npcs"):
		if other == self or not (other is NpcActor):
			continue
		var peer: NpcActor = other as NpcActor
		if not peer.visible or peer._life_state != LifeState.DOING:
			continue
		if str(peer._life_spot.get("id", "")) != cur_id:
			continue
		var d: float = global_position.distance_to(peer.global_position)
		if d < best_d:
			best_d = d
			best = peer
	return best


## Masuk pintu: memudar lalu disembunyikan (tidak bisa disentuh/diajak bicara sampai keluar lagi).
func _life_enter(instant: bool) -> void:
	if _umbrella != null:
		_umbrella.set_open(false)
	_reset_personality_idle()
	_life_state = LifeState.INSIDE
	facing_dir = "up"
	_play_idle(facing_dir)
	collision_layer = 0
	collision_mask = 0
	interactable.set_deferred(&"monitoring", false)
	interactable.set_deferred(&"monitorable", false)
	if _life_fade != null and _life_fade.is_valid():
		_life_fade.kill()
	if instant or not is_inside_tree():
		modulate.a = 0.0
		visible = false
		return
	_life_fade = create_tween()
	_life_fade.tween_property(self, ^"modulate:a", 0.0, LIFE_FADE_TIME)
	_life_fade.tween_callback(_life_hide_inside)


func _life_hide_inside() -> void:
	if _life_state == LifeState.INSIDE:
		visible = false


func _life_exit_house() -> void:
	if _life_fade != null and _life_fade.is_valid():
		_life_fade.kill()
	visible = true
	collision_layer = _life_saved_layer
	collision_mask = _life_saved_mask
	interactable.set_deferred(&"monitoring", true)
	interactable.set_deferred(&"monitorable", true)
	facing_dir = "down"
	_play_idle(facing_dir)
	if is_inside_tree() and modulate.a < 1.0:
		_life_fade = create_tween()
		_life_fade.tween_property(self, ^"modulate:a", 1.0, LIFE_FADE_TIME)
	else:
		modulate.a = 1.0


func _life_finish() -> void:
	_life_last_id = str(_life_spot.get("id", ""))
	_life_stop()
	_life_linger = _rng.randf_range(1.0, 3.0)


## Akhiri aktivitas sekarang: berdiri dari bangku / keluar rumah, lepas pesanan tempat.
func _life_stop() -> void:
	if _life_seated:
		_life_seated = false
		_life_set_seat_flag(false)
		global_position = _life_origin() + NpcLifeSpotDatabase.stand_point(_life_spot, _life_slot)
		collision_layer = _life_saved_layer
		collision_mask = _life_saved_mask
	if _life_state == LifeState.INSIDE or not visible:
		_life_exit_house()
	if not _life_spot.is_empty():
		NpcLife.release(_life_map_key, _life_spot, get_instance_id())
	_life_state = LifeState.NONE
	_life_spot = {}
	_life_slot = -1
	_life_stroll.clear()
	_reset_goal_tracking()


func _life_seat_node(spot: Dictionary) -> SeatInteractable:
	if not spot.has("seat_node") or not is_instance_valid(_life_map_root):
		return null
	return _life_map_root.get_node_or_null(NodePath(str(spot["seat_node"]))) as SeatInteractable


func _life_set_seat_flag(on: bool) -> void:
	var seat: SeatInteractable = _life_seat_node(_life_spot)
	if seat != null:
		seat.set_npc_seated(on)


func _show_emote(kind: String) -> void:
	if not visible or _is_dialogue_or_cutscene_active():
		return
	if kind == "energy" and _should_block_sleep_or_energy():
		return
	if kind == "rain" and _umbrella != null and _umbrella.visible:
		return
	var idx: int = EMOTE_ORDER.find(kind)
	if idx < 0:
		return
	if _emote == null:
		_emote = Sprite2D.new()
		_emote.texture = EMOTE_TEX
		_emote.hframes = EMOTE_ORDER.size()
		_emote.position = Vector2(0.0, -(_pixel_rig.get_visual_height() + 8.0)) if _pixel_rig != null else EMOTE_OFFSET
		_emote.z_index = 5
		add_child(_emote)
	_emote.frame = idx
	var ey: float = -(_pixel_rig.get_visual_height() + 8.0) if _pixel_rig != null else EMOTE_OFFSET.y
	if _umbrella != null and _umbrella.visible:
		ey -= 14.0
	_emote.position = Vector2(0.0, ey)
	_emote.visible = true
	_emote_timer = EMOTE_TIME
	if _emote_tween != null and _emote_tween.is_valid():
		_emote_tween.kill()
	_emote_tween = null
	if is_inside_tree() and DisplayServer.get_name() != "headless":
		_emote.scale = Vector2(0.4, 0.4)
		_emote_tween = create_tween()
		_emote_tween.tween_property(_emote, ^"scale", Vector2.ONE, 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	else:
		_emote.scale = Vector2.ONE

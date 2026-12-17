class_name BedInteractable
extends Interactable
## Tempat tidur: memajukan waktu ke pagi, memberi Rested Buff sesuai Kenyamanan Rumah, lalu menyimpan.
## Di rumah sendiri (Desa Lumina) ditambah renungan pagi yang tenang, suasana rumah
## dari HomesteadDatabase.comfort_mood_text(), dan refleksi cabang dunia BM1-BM3.

const HOME_SCENE_SUFFIX: String = "interiors/home.tscn"
const REST_SPEAKER: String = "Pagi di Rumah"

## Renungan bangun pagi per tingkat kenyamanan (sederhana, membumi, tanpa pujian berlebihan).
const MORNING_LINES_LOW: Array[String] = [
	"Kamu terbangun oleh kokok ayam dari kandang tetangga. Kasur jerami ini masih tipis, tapi selimut bersih pemberian Tetua Bram cukup menahan dingin pagi.",
	"Embun menempel di kisi jendela. Badan masih sedikit pegal, tapi tidur semalam cukup untuk memulai hari lagi.",
]
const MORNING_LINES_MID: Array[String] = [
	"Cahaya pagi menyelinap lewat celah papan. Bau kayu dari perabot rakitanmu sendiri membuatmu bangun tanpa terburu-buru.",
	"Kamu meregangkan bahu pelan-pelan. Dari luar terdengar Bu Rina membuka jendela kedai dan anak-anak berlarian ke sumur.",
]
const MORNING_LINES_HIGH: Array[String] = [
	"Bara di tungku masih menyisakan hangat. Kamu duduk sebentar di tepi kasur, mendengarkan desa yang perlahan bangun.",
	"Kamu berbaring sebentar setelah bangun, memandangi perabot kayu yang dulu tidak ada di ruangan ini. Gubuk kosong itu pelan-pelan berubah jadi tempat pulang yang hangat.",
]


func _enter_tree() -> void:
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_bed"
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)


func _on_interacted(_by: Node) -> void:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return
	if get_tree() != null and get_tree().paused:
		return
	if GameStateStore.ref == null:
		return
	HitStop.cancel()
	var gs: GameStateStore = GameStateStore.ref
	gs.advance_to_morning()
	var rested: Dictionary = gs.apply_rested_buff()
	var slot_id: int = SaveService.ref.active_slot if SaveService.ref != null else 1
	if SaveService.ref != null and not SaveService.ref.auto_save_suppressed:
		SaveService.ref.save_slot(slot_id)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"heal")
	if EventsBus.ref == null:
		return
	var lv: int = int(rested.get("comfort", 1))
	EventsBus.ref.notification_requested.emit(rested_summary_text(rested))
	if is_home_bed():
		_show_home_reflection(gs, lv)


## Ringkasan Rested Buff untuk toast (tanpa en-dash agar tajam di huruf piksel).
static func rested_summary_text(rested: Dictionary) -> String:
	var lv: int = int(rested.get("comfort", 1))
	var mins: int = maxi(1, int(roundf(float(rested.get("duration_sec", 180.0)) / 60.0)))
	var sta_pct: int = int(roundf((float(rested.get("stamina_regen_mult", 1.15)) - 1.0) * 100.0))
	var hp_b: int = int(rested.get("max_hp_bonus", 3))
	var atk_b: int = int(rested.get("atk_bonus", 0))
	var atk_txt: String = (", ATK +%d" % atk_b) if atk_b > 0 else ""
	return "Tidur nyenyak! Rested Lv.%d (%d mnt): Stamina +%d%%, HP +%d%s" % [lv, mins, sta_pct, hp_b, atk_txt]


## Renungan pagi: suasana bangun tidur, suasana rumah, serta refleksi batin BM1-BM3 bila ada.
static func morning_reflection_lines(
	comfort: int,
	world_day: int,
	gs: GameStateStore = null
) -> PackedStringArray:
	var pool: Array[String] = MORNING_LINES_LOW
	if comfort >= 7:
		pool = MORNING_LINES_HIGH
	elif comfort >= 3:
		pool = MORNING_LINES_MID
	var lines: PackedStringArray = PackedStringArray()
	if not pool.is_empty():
		lines.append(pool[posmod(world_day, pool.size())])
	var mood: String = HomesteadDatabase.comfort_mood_text(comfort)
	if not mood.is_empty():
		lines.append("%s (Kenyamanan Lv.%d)" % [mood, comfort])
	var branch_ref: String = HomesteadDatabase.branch_homestead_reflection(gs)
	if not branch_ref.is_empty():
		lines.append(branch_ref)
	return lines


## True bila ranjang ini berada di rumah Arka sendiri (interiors/home.tscn).
func is_home_bed() -> bool:
	var n: Node = self
	while n != null:
		if n.scene_file_path.ends_with(HOME_SCENE_SUFFIX):
			return true
		n = n.get_parent()
	return false


func _show_home_reflection(gs: GameStateStore, comfort: int) -> void:
	if DialogueBox.ref == null or DialogueBox.ref.is_open():
		return
	var sm: StoryManager = StoryManager.ref
	if sm != null and (sm._busy or sm.headless_fast_mode):
		return
	var dlg: DialogueData = DialogueData.new()
	dlg.id = &"home_bed_rested"
	dlg.speaker_key = REST_SPEAKER
	dlg.line_keys = morning_reflection_lines(comfort, gs.world_day, gs)
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = "Nyaman Lv.%d" % comfort
	EventsBus.ref.dialogue_requested.emit(dlg)

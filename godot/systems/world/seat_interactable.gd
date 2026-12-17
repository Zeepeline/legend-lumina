class_name SeatInteractable
extends Interactable
## Interaksi duduk cozy di bangku kota/desa:
## Selain pose duduk, duduk beristirahat perlahan memulihkan HP, MP, dan Stamina
## disertai kepulan partikel istirahat hangat yang lembut.
## Setelah duduk sebentar, muncul satu kalimat refleksi lingkungan yang tenang
## (kontekstual terhadap wilayah aktif, cuaca, & malam) dengan jeda cooldown global.

## Jeda minimum antar-refleksi (berlaku untuk semua bangku agar tidak spam).
const REFLECT_COOLDOWN_MS: int = 75000
## Tunda refleksi setelah duduk (lebih lama bila pesan istirahat sedang tampil).
const REFLECT_DELAY_SEC: float = 1.1
const REFLECT_DELAY_AFTER_REST_SEC: float = 2.7

## Refleksi siang/umum per wilayah & interior (kunci = id peta / id wilayah).
const REFLECT_LINES: Dictionary = {
	"inn": [
		"Bau sup dari tungku Bu Rina pelan-pelan mengusir pegal di bahu.",
		"Denting sendok dan obrolan warga, kedai ini terasa seperti rumah.",
	],
	"kinn": [
		"Kedai kota ini riuh, tapi teh hangatnya tetap menenangkan.",
		"Para kafilah bertukar kabar jalan di meja sebelah.",
	],
	"home": [
		"Gubuk kecil ini sederhana, tapi atapnya tidak bocor. Cukup.",
	],
	"home_gallery": [
		"Catatan dan barang dari berbagai wilayah tertata tenang di sini.",
	],
	"elderhome": [
		"Rak Tetua Bram penuh catatan panen bertahun-tahun.",
	],
	"linahome": [
		"Wangi kayu bakar dan roti tipis memenuhi rumah ini.",
	],
	"temple": [
		"Hening kuil membuat napas terasa lebih panjang.",
	],
	"cathedral_hall": [
		"Langkah orang di aula batu ini bergema pelan.",
	],
	"arsip": [
		"Bau kertas tua dan tinta, waktu seperti berjalan lebih lambat di sini.",
	],
	"balai_dewan": [
		"Kursi-kursi dewan kosong, tapi perdebatannya seakan masih tertinggal.",
	],
	"clinic_kitchen": [
		"Uap rebusan obat bercampur bau jahe di dapur ini.",
	],
	"garnisun_hall": [
		"Prajurit mengasah tombak sambil bercanda soal jatah ransum.",
	],
	"arena": [
		"Pasir gelanggang masih menyimpan jejak latihan pagi tadi.",
	],
	"village": [
		"Ayam berkokok, sumur berderit, Desa Lumina bangun seperti biasa.",
		"Asap tungku warga naik lurus. Hari yang tenang.",
	],
	"desa_pertanian": [
		"Angin menyisir ladang gandum, bergelombang sampai lumbung putih.",
		"Karung-karung gandum menumpuk. Semoga cukup untuk semua.",
	],
	"desa_rempah": [
		"Wangi kunyit dan serai turun dari kebun berundak.",
		"Lumut di batu-batu tepi kebun tampak lebih pucat dari biasanya.",
	],
	"desa_ternak": [
		"Lenguh sapi dan derit gerobak kafilah dari jalur timur.",
		"Bau jerami kering dan debu jalan menempel di baju.",
	],
	"desa_pesisir": [
		"Bau garam teluk dan ikan asap terbawa angin dermaga.",
		"Ombak kecil memukul tiang dermaga, berulang dan sabar.",
	],
	"kgate": [
		"Penjaga gerbang mencatat setiap gerobak yang lewat, satu per satu.",
		"Dari Balai Pemburu terdengar orang menawar upah buruan.",
	],
	"kpasar": [
		"Hiruk pikuk pasar, pedagang bersahut-sahutan menawar harga.",
		"Harga gandum di papan pedagang naik lagi, orang-orang menggerutu.",
	],
	"kpermukiman": [
		"Jemuran berkibar di antara rumah-rumah rapat distrik ini.",
	],
	"kakademi": [
		"Lonceng akademi berdentang, murid-murid bergegas membawa buku.",
	],
	"kbawah": [
		"Lorong Kota Bawah sempit, tapi tawa anak-anak tetap terdengar.",
	],
	"ibu_kota": [
		"Pelataran istana begitu hening, hanya derap Garda Surya berganti jaga.",
		"Batu-batu pelataran tersusun rapi, dingin, dan sunyi.",
	],
	"training_glade": [
		"Tiang latihan penuh goresan. Banyak orang pernah berlatih di sini.",
	],
	"forest": [
		"Daun berdesir, kicau burung bersahutan di Hutan Lumina.",
	],
	"deepwood": [
		"Hutan Dalam terlalu sunyi. Lebih baik tetap waspada.",
	],
	"river": [
		"Arus Sungai Senja mengalir tenang, tidak seperti hari itu.",
	],
	"lake": [
		"Riak Danau Cermin memantulkan langit, nyaris tanpa suara.",
		"Permukaan danau begitu jernih sampai awan terlihat dua kali.",
	],
	"meadow": [
		"Angin Padang Angin memutar kincir Pak Joko tanpa henti.",
		"Rumput tinggi bergoyang seperti ombak hijau.",
	],
	"cave": [
		"Tetes air jatuh dari langit-langit gua, berirama pelan.",
	],
	"swamp": [
		"Bau lumpur dan kodok bersahutan di Rawa Senja.",
	],
	"snow": [
		"Napas mengepul putih. Puncak Beku tidak memberi ampun pada yang lengah.",
	],
	"road": [
		"Jalan Raya Lama penuh bekas roda. Banyak yang pernah lewat sini.",
	],
}

## Refleksi saat hujan (dipilih lebih dulu bila hujan aktif).
const REFLECT_RAIN: Dictionary = {
	"inn": ["Hujan mengetuk atap kedai, sup di tungku terasa makin hangat."],
	"kinn": ["Hujan di luar, kedai jadi penuh orang yang berteduh."],
	"home": ["Rintik hujan mengetuk atap kayu gubuk, membuat ruangan terasa hangat."],
	"village": ["Hujan membasahi atap jerami, tanah desa wangi basah."],
	"desa_pertanian": ["Hujan turun di ladang. Bu Prapti pasti sedikit lega."],
	"desa_rempah": ["Hujan mengangkat bau kunyit dan daun basah dari kebun berundak."],
	"desa_ternak": ["Ternak berteduh di bawah atap kandang, jalanan timur mulai becek."],
	"desa_pesisir": ["Hujan dan angin laut, perahu-perahu ditambat rapat."],
	"kgate": ["Penjaga gerbang merapatkan mantel, lentera tetap menyala di pos."],
	"kpasar": ["Pedagang buru-buru menutup lapak dengan terpal."],
	"kbawah": ["Air hujan mengalir deras di selokan sempit Kota Bawah."],
	"forest": ["Daun-daun rimbun Hutan Lumina menahan sebagian rintik hujan."],
	"river": ["Hujan membuat permukaan Sungai Senja penuh lingkaran riak."],
	"lake": ["Butir hujan memecah bayangan di Danau Cermin."],
	"meadow": ["Hujan menyapu padang, kincir berputar makin kencang."],
	"ibu_kota": ["Hujan membuat pelataran istana mengilap dan makin sunyi."],
	"swamp": ["Hujan membuat rawa makin pekat. Hati-hati melangkah."],
	"road": ["Bekas roda di Jalan Raya Lama berubah menjadi genangan kecil."],
}

## Refleksi saat salju.
const REFLECT_SNOW: Dictionary = {
	"snow": ["Salju turun tanpa suara, menutup jejak dalam sekejap."],
	"village": ["Salju tipis menempel di pagar desa."],
}

## Refleksi malam (pukul 19.00 sampai 05.00).
const REFLECT_NIGHT: Dictionary = {
	"inn": ["Malam di kedai, api tungku tinggal bara yang hangat."],
	"kinn": ["Lentera kedai kota temaram, suara gelas dan obrolan melambat."],
	"home": ["Malam tenang di gubuk. Lentera kecil cukup untuk mengusir gelap."],
	"village": ["Jangkrik bernyanyi. Lampu rumah warga padam satu per satu."],
	"desa_pertanian": ["Ladang gandum gelap dan luas di bawah langit malam."],
	"desa_rempah": ["Kebun rempah sunyi, hanya bau daun basah terbawa angin malam."],
	"desa_ternak": ["Lentera kandang menyala redup, para penggembala sudah beristirahat."],
	"desa_pesisir": ["Lentera perahu berkelip di teluk yang gelap."],
	"kpasar": ["Pasar malam masih ramai oleh bau sate dan lampion."],
	"kpermukiman": ["Cahaya jendela satu per satu padam di distrik permukiman."],
	"kakademi": ["Beberapa jendela akademi masih menyala, murid begadang membaca."],
	"kbawah": ["Lorong Kota Bawah redup, tapi tungku warga masih mengepul pelan."],
	"forest": ["Angin malam menyapu puncak pohon Hutan Lumina."],
	"river": ["Air Sungai Senja memantulkan cahaya langit malam dengan tenang."],
	"lake": ["Bulan terpantul utuh di Danau Cermin."],
	"meadow": ["Bintang memenuhi langit Padang Angin."],
	"ibu_kota": ["Obor Garda Surya menyala di sudut-sudut pelataran."],
	"kgate": ["Gerbang kota ditutup, obor penjaga berderak pelan."],
}

## Cadangan umum bila wilayah tidak punya baris khusus.
const REFLECT_GENERIC: Array[String] = [
	"Duduk sebentar. Bahu yang pegal pelan-pelan mengendur.",
	"Angin lewat pelan. Ada baiknya berhenti sejenak.",
]
const REFLECT_GENERIC_RAIN: Array[String] = [
	"Rintik hujan jatuh pelan. Tidak perlu terburu-buru.",
]
const REFLECT_GENERIC_SNOW: Array[String] = [
	"Butiran salju turun perlahan. Tarik napas dulu sebelum melangkah lagi.",
]
const REFLECT_GENERIC_NIGHT: Array[String] = [
	"Malam tenang. Besok masih ada pekerjaan menunggu.",
]

static var _last_reflect_msec: int = -REFLECT_COOLDOWN_MS
static var _last_reflect_line: String = ""

@export var seat_offset: Vector2 = Vector2(0.0, -7.0)
@export var exit_offset: Vector2 = Vector2(0.0, 12.0)
@export var seat_facing: Vector2 = Vector2.DOWN
@export var seat_cushion_y: float = 0.0
@export var stand_on_move: bool = true

var _occupant: Player = null
var _standing: bool = false
var _stand_delay: float = 0.0
var _rest_accum: float = 0.0
var _rest_motes: CPUParticles2D = null
var _notified_rest: bool = false
## Hitung mundur sebelum refleksi lingkungan muncul (< 0 = tidak ada refleksi tertunda).
var _reflect_timer: float = -1.0
var _reflect_rng: RandomNumberGenerator = RandomNumberGenerator.new()
## Jumlah NPC yang sedang duduk di bangku ini (NpcActor kehidupan); selama > 0 pemain tidak bisa duduk.
var _npc_seated: int = 0


func _enter_tree() -> void:
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)


func _ready() -> void:
	super._ready()
	prompt_key = "prompt_sit"
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	_reflect_rng.randomize()
	set_process(false)


func _is_interaction_blocked() -> bool:
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return true
	if get_tree() != null and get_tree().paused:
		return true
	return false


func _release_occupant_silently() -> void:
	_occupant = null
	_reflect_timer = -1.0
	_stop_rest_motes()
	prompt_key = "prompt_sit"
	set_process(false)


func _exit_tree() -> void:
	if interacted.is_connected(_on_interacted):
		interacted.disconnect(_on_interacted)
	if _occupant != null and is_instance_valid(_occupant):
		if _occupant.is_inside_tree() and _occupant.state_machine != null and _occupant.state_machine.is_in(&"Locked"):
			_occupant.end_sitting(_occupant.global_position)
	_release_occupant_silently()


func _process(delta: float) -> void:
	if not is_finite(delta) or delta <= 0.0:
		return
	if _occupant == null or not is_instance_valid(_occupant):
		_release_occupant_silently()
		return
	var seat_pos: Vector2 = global_position + seat_offset
	var moved_far: bool = _occupant.global_position.distance_to(seat_pos) > 28.0
	var left_locked: bool = _occupant.state_machine != null and not _occupant.state_machine.is_in(&"Locked")
	if moved_far or left_locked:
		var former: Player = _occupant
		_release_occupant_silently()
		if moved_far and not left_locked and former._is_sitting:
			former.end_sitting(former.global_position)
		former._refresh_interact_prompt()
		return
	if _standing:
		return
	_stand_delay = maxf(0.0, _stand_delay - delta)
	_tick_cozy_recovery(delta)
	_tick_reflection(delta)
	if _stand_delay <= 0.0 and not _is_interaction_blocked():
		var want_stand: bool = Input.is_action_just_pressed(&"interact")
		if not want_stand and stand_on_move:
			want_stand = Input.get_vector(&"move_left", &"move_right", &"move_up", &"move_down").length() > 0.35
		if want_stand:
			_standing = _occupant.request_seat_exit(global_position + exit_offset)
			if _standing:
				_stop_rest_motes()
			else:
				_stand_up()


func _tick_cozy_recovery(delta: float) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	_rest_accum += delta
	if _rest_accum < 1.25:
		return
	_rest_accum = fmod(_rest_accum, 1.25)
	var need_hp: bool = gs.hp < gs.total_max_hp()
	var need_mp: bool = gs.mp < gs.total_max_mp()
	var need_st: bool = gs.stamina < gs.max_stamina
	if need_hp:
		gs.heal_player(4)
	if need_mp:
		gs.restore_mp(2)
	if need_st:
		gs.stamina = minf(gs.max_stamina, gs.stamina + 28.0)
		if EventsBus.ref != null:
			EventsBus.ref.player_stats_changed.emit()
	if (need_hp or need_mp) and _occupant != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(
			_occupant.get_parent(),
			_occupant.global_position + Vector2(0.0, -24.0),
			"+4 HP" if need_hp else "+2 MP",
			Color(0.62, 0.96, 0.72) if need_hp else Color(0.62, 0.84, 1.0)
		)


func _tick_reflection(delta: float) -> void:
	if _reflect_timer < 0.0:
		return
	if _is_interaction_blocked():
		return
	_reflect_timer -= delta
	if _reflect_timer > 0.0:
		return
	_reflect_timer = -1.0
	if not _reflection_ready():
		return
	var line: String = _pick_reflection()
	if line.is_empty() or EventsBus.ref == null:
		return
	_last_reflect_msec = Time.get_ticks_msec()
	_last_reflect_line = line
	EventsBus.ref.notification_requested.emit(line)


static func _reflection_ready() -> bool:
	return Time.get_ticks_msec() - _last_reflect_msec >= REFLECT_COOLDOWN_MS


## Id wilayah aktif: interior memakai nama berkas peta; benua memakai posisi pemain.
func _active_region_id() -> String:
	var gs: GameStateStore = GameStateStore.ref
	var map_path: String = gs.current_map if gs != null else ""
	if map_path.contains("/interiors/"):
		return String(WorldLayout.id_from_path(map_path))
	if SceneService.ref != null and SceneService.ref.get_benua_world() != null:
		var pos: Vector2 = global_position
		if _occupant != null and is_instance_valid(_occupant):
			pos = _occupant.global_position
		var rid: StringName = WorldLayout.region_at(pos)
		if rid != &"":
			return String(rid)
	return String(WorldLayout.id_from_path(map_path)) if not map_path.is_empty() else "village"


static func _is_night_hour(hour: float) -> bool:
	return hour >= 19.0 or hour < 5.0


func _pick_reflection() -> String:
	var rid: String = _active_region_id()
	var raining: bool = false
	var snowing: bool = false
	if WeatherOverlay.ref != null:
		raining = WeatherOverlay.ref.is_raining_active()
		snowing = not raining and WeatherOverlay.ref.weather_mode == &"snow"
	var night: bool = GameStateStore.ref != null and _is_night_hour(GameStateStore.ref.world_hour)
	var pool: Array[String] = []
	if raining:
		pool = _lines_from(REFLECT_RAIN, rid)
	elif snowing:
		pool = _lines_from(REFLECT_SNOW, rid)
	if pool.is_empty() and night:
		pool = _lines_from(REFLECT_NIGHT, rid)
	if pool.is_empty():
		pool = _lines_from(REFLECT_LINES, rid)
	if pool.is_empty():
		if raining:
			pool.assign(REFLECT_GENERIC_RAIN)
		elif snowing:
			pool.assign(REFLECT_GENERIC_SNOW)
		elif night:
			pool.assign(REFLECT_GENERIC_NIGHT)
		else:
			pool.assign(REFLECT_GENERIC)
	if pool.size() > 1 and pool.has(_last_reflect_line):
		pool.erase(_last_reflect_line)
	if pool.is_empty():
		return ""
	return pool[_reflect_rng.randi_range(0, pool.size() - 1)]


static func _lines_from(table: Dictionary, rid: String) -> Array[String]:
	var out: Array[String] = []
	var raw: Variant = table.get(rid, [])
	if raw is Array:
		for v: Variant in (raw as Array):
			out.append(str(v))
	return out


func _start_rest_motes() -> void:
	if _rest_motes == null:
		_rest_motes = CPUParticles2D.new()
		_rest_motes.name = "RestMotes"
		_rest_motes.material = NightLightFx.unshaded_material()
		_rest_motes.position = seat_offset + Vector2(0.0, -14.0)
		_rest_motes.z_index = 4
		_rest_motes.amount = 4
		_rest_motes.lifetime = 1.4
		_rest_motes.direction = Vector2(0.0, -1.0)
		_rest_motes.spread = 35.0
		_rest_motes.gravity = Vector2(0.0, -8.0)
		_rest_motes.initial_velocity_min = 6.0
		_rest_motes.initial_velocity_max = 12.0
		_rest_motes.scale_amount_min = 1.4
		_rest_motes.scale_amount_max = 2.2
		_rest_motes.color = Color(0.82, 0.98, 0.76, 0.78)
		_rest_motes.emitting = false
		add_child(_rest_motes)
	if DisplayServer.get_name() == "headless":
		return
	_rest_motes.emitting = true


func _stop_rest_motes() -> void:
	if _rest_motes != null and is_instance_valid(_rest_motes):
		_rest_motes.emitting = false


func _on_interacted(by: Node) -> void:
	if _is_interaction_blocked():
		return
	var player: Player = by as Player
	if player == null or _occupant != null or _npc_seated > 0:
		return
	HitStop.cancel()
	_occupant = player
	_standing = false
	_stand_delay = 0.28
	_rest_accum = 0.35
	_notified_rest = false
	prompt_key = "prompt_stand"
	player.begin_sitting(global_position + seat_offset, seat_facing, seat_cushion_y, global_position + exit_offset)
	_start_rest_motes()
	if EventsBus.ref != null:
		if not _notified_rest:
			_notified_rest = true
			var gs: GameStateStore = GameStateStore.ref
			if gs != null and (gs.hp < gs.total_max_hp() or gs.mp < gs.total_max_mp()):
				EventsBus.ref.notification_requested.emit("Beristirahat sejenak... tenaga perlahan pulih.")
				_reflect_timer = REFLECT_DELAY_AFTER_REST_SEC
			else:
				_reflect_timer = REFLECT_DELAY_SEC
		if not _reflection_ready():
			_reflect_timer = -1.0
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	set_process(true)


func stand_up() -> void:
	_stand_up()


func _stand_up() -> void:
	if _occupant == null:
		return
	var player: Player = _occupant
	_occupant = null
	_reflect_timer = -1.0
	_stop_rest_motes()
	prompt_key = "prompt_sit"
	if is_instance_valid(player):
		player.end_sitting(global_position + exit_offset)
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	set_process(false)


func is_player_seated() -> bool:
	return _occupant != null and is_instance_valid(_occupant)


func set_npc_seated(on: bool) -> void:
	_npc_seated = maxi(0, _npc_seated + (1 if on else -1))
	set_deferred(&"monitorable", _npc_seated == 0)


func npc_seated_count() -> int:
	return _npc_seated

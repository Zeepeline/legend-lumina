class_name WorldPropInteractable
extends Interactable
## Interaksi langsung pemain dengan objek lingkungan sekitar (sumur, air mancur, kebun herbal,
## lentera jalan, boneka latih, tungku pandai besi, tunggul kayu, dan monumen/landmark).
## Mendukung umpan balik visual/audio cozy, jeda pemulihan alami, serta progres misi sampingan.

const TEX_STANDALONE_SIGNPOST: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const TEX_STANDALONE_CRATE_APPLES: Texture2D = preload("res://assets/art/props/city/city_crate_apples.png")
const TEX_STANDALONE_SACK_GRAIN: Texture2D = preload("res://assets/art/props/city/city_sack_grain.png")

@export_enum("well", "fountain", "herb", "lantern", "training_dummy", "forge", "wood_chop", "inspect", "clue", "caravan", "shop", "arena_board", "camp_rest", "ancient_brazier", "wind_shrine_chime", "mirror_lantern", "fish_trap", "swamp_ward") var env_kind: String = "inspect"
@export var prop_id: String = ""
@export var title_text: String = ""
@export var inspect_text: String = ""
@export var interact_radius: float = 24.0
@export var shop_id: StringName = &""
@export var shop_title_key: String = ""

var _cooldown: float = 0.0
var _tended_once: bool = false
var _dummy_hurtbox: Hurtbox = null
var _wobble_tween: Tween = null
var _rng: RandomNumberGenerator = RandomNumberGenerator.new()


func configure(
	kind: String,
	id: String,
	title: String = "",
	lore_text: String = "",
	radius: float = 24.0
) -> void:
	env_kind = kind
	prop_id = id
	title_text = title
	inspect_text = lore_text
	interact_radius = radius
	prompt_key = _default_prompt_key()
	_sync_dynamic_prompt()
	if is_node_ready():
		_ensure_standalone_visual()
		_restore_cooldown_from_state()


func configure_shop(
	sid: StringName,
	stitle_key: String,
	uid: String,
	display_title: String,
	radius: float = 28.0
) -> void:
	shop_id = sid
	shop_title_key = stitle_key
	configure("shop", uid, display_title, "", radius)


func get_cooldown_remaining() -> float:
	return maxf(0.0, _cooldown)


func _uses_persistent_cooldown() -> bool:
	return (not prop_id.is_empty()) and (env_kind in ["camp_rest", "herb", "well", "fountain", "wood_chop", "fish_trap"])


func _apply_cooldown_state(remaining_sec: float) -> void:
	_cooldown = maxf(0.01, remaining_sec)
	set_process(true)
	if env_kind == "herb":
		_dim_parent_tint(Color(0.76, 0.80, 0.74, 1.0))
	elif env_kind == "camp_rest" or env_kind == "fish_trap":
		_dim_parent_tint(Color(0.84, 0.80, 0.76, 1.0))
	_sync_dynamic_prompt()


func _restore_cooldown_from_state() -> void:
	if not _uses_persistent_cooldown():
		return
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var rem: float = gs.get_world_cooldown_remaining(prop_id)
	if rem > 0.0:
		_apply_cooldown_state(rem)


func _default_prompt_key() -> String:
	match env_kind:
		"well":
			return "prompt_env_well"
		"fountain":
			return "prompt_env_fountain"
		"herb":
			return "prompt_env_herb"
		"lantern":
			return "prompt_env_lantern"
		"training_dummy":
			return "prompt_env_dummy"
		"forge":
			return "prompt_env_forge"
		"wood_chop":
			return "prompt_env_wood"
		"camp_rest":
			return "prompt_env_camp_rest"
		"clue":
			return "prompt_env_clue"
		"caravan":
			return "prompt_env_caravan"
		"shop":
			return "prompt_shop"
		"arena_board":
			return "prompt_env_arena_board"
		"ancient_brazier":
			return "prompt_env_brazier"
		"wind_shrine_chime":
			return "prompt_env_wind_chime"
		"mirror_lantern":
			return "prompt_env_mirror_lantern"
		"fish_trap":
			return "prompt_env_fish_trap"
		"swamp_ward":
			return "prompt_env_swamp_ward"
		_:
			return "prompt_env_inspect"


func _sync_dynamic_prompt() -> void:
	var base: String = tr(prompt_key)
	if not title_text.is_empty() and env_kind == "inspect":
		dynamic_prompt = "[E] Amati · %s" % title_text
	elif not title_text.is_empty() and env_kind == "clue":
		dynamic_prompt = "[E] Periksa · %s" % title_text
	elif env_kind == "shop":
		var clean_shop_title: String = title_text.strip_edges()
		if clean_shop_title.is_empty() or clean_shop_title.contains("_"):
			clean_shop_title = ShopMenu.resolve_shop_title(shop_id, shop_title_key, clean_shop_title)
		if not clean_shop_title.is_empty():
			dynamic_prompt = "[E] Belanja · %s" % clean_shop_title
		else:
			dynamic_prompt = base
	elif env_kind == "herb" and _cooldown > 0.0:
		dynamic_prompt = "[E] Herbal Sedang Tumbuh..."
	elif env_kind == "camp_rest" and _cooldown > 0.0:
		dynamic_prompt = "[E] Bara Masih Hangat..."
	elif env_kind == "fish_trap" and _cooldown > 0.0:
		dynamic_prompt = "[E] Bubu Sedang Terisi Arus..."
	elif env_kind == "lantern" and _tended_once:
		dynamic_prompt = "[E] Lentera Menyala Terang"
	else:
		dynamic_prompt = base


func _ready() -> void:
	super._ready()
	_rng.randomize()
	collision_layer = 64
	collision_mask = 0
	prompt_key = _default_prompt_key()
	_sync_dynamic_prompt()
	var cs: CollisionShape2D = get_node_or_null("CollisionShape2D") as CollisionShape2D
	if cs == null:
		cs = CollisionShape2D.new()
		cs.name = "CollisionShape2D"
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = interact_radius
		cs.shape = sh
		add_child(cs)
	if not interacted.is_connected(_on_interacted):
		interacted.connect(_on_interacted)
	if env_kind == "training_dummy":
		_attach_dummy_hurtbox()
	_ensure_standalone_visual()
	set_process(false)
	_restore_cooldown_from_state()


func _exit_tree() -> void:
	if _wobble_tween != null and _wobble_tween.is_valid():
		_wobble_tween.kill()
	_wobble_tween = null


func _ensure_standalone_visual() -> void:
	if not (env_kind in ["shop", "caravan"]):
		return
	if _find_parent_sprite() != null:
		return
	var spr: Sprite2D = get_node_or_null("StandaloneVisual") as Sprite2D
	if spr == null:
		spr = Sprite2D.new()
		spr.name = "StandaloneVisual"
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		add_child(spr)
	if env_kind == "caravan":
		spr.texture = TEX_STANDALONE_SIGNPOST
		spr.offset = Vector2(0.0, -11.0)
	else:
		var sid_str: String = String(shop_id).to_lower()
		spr.texture = TEX_STANDALONE_SACK_GRAIN if sid_str.contains("pertanian") else TEX_STANDALONE_CRATE_APPLES
		spr.offset = Vector2(0.0, -8.0)


func _attach_dummy_hurtbox() -> void:
	if _dummy_hurtbox != null:
		return
	_dummy_hurtbox = Hurtbox.new()
	_dummy_hurtbox.name = "TrainingHurtbox"
	_dummy_hurtbox.collision_layer = 4
	_dummy_hurtbox.collision_mask = 16
	var hcs: CollisionShape2D = CollisionShape2D.new()
	var hsh: CircleShape2D = CircleShape2D.new()
	hsh.radius = 15.0
	hcs.shape = hsh
	hcs.position = Vector2(0.0, -10.0)
	_dummy_hurtbox.add_child(hcs)
	_dummy_hurtbox.hurt.connect(_on_dummy_hit)
	add_child(_dummy_hurtbox)


func _process(delta: float) -> void:
	if _cooldown > 0.0:
		_cooldown = maxf(0.0, _cooldown - delta)
		if _uses_persistent_cooldown():
			var gs: GameStateStore = GameStateStore.ref
			if gs != null and gs.world_cooldowns.has(prop_id):
				var state_rem: float = gs.get_world_cooldown_remaining(prop_id)
				if state_rem <= 0.0:
					_cooldown = 0.0
				else:
					_cooldown = minf(_cooldown, state_rem)
		if _cooldown <= 0.0:
			if _uses_persistent_cooldown() and GameStateStore.ref != null:
				GameStateStore.ref.clear_world_cooldown(prop_id)
			_restore_parent_tint()
			_sync_dynamic_prompt()
			set_process(false)


func _on_dummy_hit(_hb: Hitbox) -> void:
	trigger_env_action(null)


func _on_interacted(by: Node) -> void:
	var result: StringName = trigger_env_action(by)
	var player: Player = by as Player
	if player == null:
		return
	if result in [&"camp_rested", &"herb_picked", &"wood_chopped"]:
		player.update_facing(global_position - player.global_position)
		match result:
			&"camp_rested": player.activities.start(player, "santai_hangat", true, 1.0, true)
			&"herb_picked": player.activities.start(player, "kerja_ambil", false, 1.6, true)
			&"wood_chopped": player.activities.start(player, "kerja_tebang", false, 1.5)


## Menjalankan interaksi lingkungan dan mengembalikan kode hasil (untuk feedback & pengujian otomatis).
func trigger_env_action(_by: Node) -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"none"
	match env_kind:
		"well":
			return _do_well(gs)
		"fountain":
			return _do_fountain(gs)
		"herb":
			return _do_herb(gs)
		"lantern":
			return _do_lantern(gs)
		"training_dummy":
			return _do_training_dummy(gs)
		"forge":
			return _do_forge(gs)
		"wood_chop":
			return _do_wood_chop(gs)
		"clue":
			return _do_clue(gs)
		"caravan":
			return _do_caravan(gs)
		"shop":
			return _do_shop()
		"arena_board":
			return _do_arena_board()
		"camp_rest":
			return _do_camp_rest(gs)
		"ancient_brazier":
			return _do_ancient_brazier(gs)
		"wind_shrine_chime":
			return _do_wind_shrine_chime(gs)
		"mirror_lantern":
			return _do_mirror_lantern(gs)
		"fish_trap":
			return _do_fish_trap(gs)
		"swamp_ward":
			return _do_swamp_ward(gs)
		_:
			return _do_inspect(gs)


func _do_well(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify("Air sumur kembali tenang. Kamu sudah merasa segar (%d dtk)." % maxi(1, ceili(_cooldown)))
		return &"cooldown"
	_apply_cooldown_state(18.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	gs.heal_player(18)
	gs.restore_mp(10)
	gs.stamina = gs.max_stamina
	gs.record_env_action("env_wells_used", 1)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	_play_sfx(&"heal")
	_spawn_burst(Color(0.42, 0.84, 1.0, 0.92), 10)
	_spawn_popup("+18 HP · +10 MP", Color(0.48, 0.92, 1.0))
	_notify(compose_village_prop_message(
		"Air sumur yang dingin membasuh debu perjalanan. Tenaga dan mana kembali pulih.",
		env_kind,
		prop_id,
		gs
	))
	return &"well_refreshed"


func _do_fountain(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify("Riak air mancur berkilau tenang di bawah cahaya (%d dtk)." % maxi(1, ceili(_cooldown)))
		return &"cooldown"
	_apply_cooldown_state(20.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	var spent_coin: bool = false
	if gs.gold >= 1:
		gs.gold -= 1
		spent_coin = true
	gs.heal_player(12)
	gs.restore_mp(8)
	gs.stamina = minf(gs.max_stamina, gs.stamina + 35.0)
	var first_key: String = "env_fountain_wish_" + prop_id
	var bonus_exp: int = 0
	if not bool(gs.flags.get(first_key, false)):
		gs.flags[first_key] = true
		bonus_exp = 6
		gs.grant_rewards(bonus_exp, 0)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	_play_sfx(&"heal")
	_spawn_burst(Color(0.65, 0.94, 1.0, 0.95), 12)
	if spent_coin:
		var pop: String = ("Harapan Terucap! +%d EXP" % bonus_exp) if bonus_exp > 0 else "+12 HP · +8 MP"
		_spawn_popup(pop, Color(1.0, 0.92, 0.48))
		_notify("Sekeping koin tenggelam pelan di dasar air mancur. Riak beningnya menenangkan hati.")
		return &"fountain_wish"
	_spawn_popup("+12 HP · +8 MP", Color(0.55, 0.90, 1.0))
	_notify("Membasuh wajah dengan air mancur yang sejuk membuat langkah terasa lebih ringan.")
	return &"fountain_splash"


func _do_herb(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify("Tunas herbal masih pulih dan belum cukup rimbun dipetik (%d dtk)." % maxi(1, ceili(_cooldown)))
		return &"cooldown"
	_apply_cooldown_state(45.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	var item_id: StringName = &"honey" if (_rng.randf() < 0.70) else &"potion"
	gs.add_item(item_id, 1)
	gs.record_env_action("env_herbs_picked", 1)
	_play_sfx(&"bush_cut")
	_wobble_parent()
	_spawn_burst(Color(0.45, 0.88, 0.42, 0.95), 10)
	var iname: String = ItemDatabase.display_name(item_id)
	_spawn_popup("+1 %s" % iname, Color(0.64, 0.96, 0.56))
	_notify("Memetik daun segar dari rumpun herbal dengan hati-hati. Mendapat +1 %s." % iname)
	return &"herb_picked"


func _do_lantern(gs: GameStateStore) -> StringName:
	var flag_key: String = "env_lantern_" + prop_id
	var already: bool = bool(gs.flags.get(flag_key, false))
	_tended_once = true
	_sync_dynamic_prompt()
	_play_sfx(&"ui_click")
	_spawn_burst(Color(1.0, 0.84, 0.36, 0.96), 10)
	if not already:
		gs.flags[flag_key] = true
		gs.grant_rewards(5, 0)
		var total_l: int = gs.record_env_action("env_lanterns_tended", 1)
		_spawn_popup("Lentera Terang! +5 EXP", Color(1.0, 0.88, 0.42))
		_notify(compose_village_prop_message(
			"Sumbu dan kaca lentera dirapikan hingga pendar hangatnya kembali stabil (%d lentera dirawat)." % total_l,
			env_kind,
			prop_id,
			gs
		))
		return &"lantern_tended"
	_notify(compose_village_prop_message(
		"Lentera ini sudah menyala tenang, menjaga jalan tetap terang menjelang senja.",
		env_kind,
		prop_id,
		gs
	))
	return &"lantern_already"


func _do_training_dummy(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		return &"cooldown"
	_cooldown = 0.65
	set_process(true)
	_play_sfx(&"hit")
	_wobble_parent()
	_spawn_burst(Color(0.88, 0.72, 0.46, 0.92), 8)
	var hits: int = gs.record_env_action("env_training_hits", 1)
	var exp_cap_key: String = "env_dummy_exp_count"
	var exp_cnt: int = int(gs.flags.get(exp_cap_key, 0))
	if exp_cnt < 10:
		gs.flags[exp_cap_key] = exp_cnt + 1
		gs.grant_rewards(3, 0)
		_spawn_popup("Latihan! +3 EXP", Color(1.0, 0.86, 0.40))
	else:
		_spawn_popup("Tepat Sasaran!", Color(1.0, 0.92, 0.68))
	if hits == 3:
		_notify("Kuda-kuda dan ayunanmu terasa makin mantap! (3 latihan sasaran tercapai)")
	return &"dummy_struck"


func _do_forge(gs: GameStateStore) -> StringName:
	gs.stamina = gs.max_stamina
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	_play_sfx(&"hit")
	_spawn_burst(Color(1.0, 0.62, 0.22, 0.95), 12)
	_spawn_popup("Tungku Tempa", Color(1.0, 0.74, 0.34))
	if EventsBus.ref != null:
		EventsBus.ref.forge_craft_requested.emit()
	return &"forge_opened"


func _do_wood_chop(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify("Tumpukan kayu bakar sudah tertata rapi untuk sementara ini (%d dtk)." % maxi(1, ceili(_cooldown)))
		return &"cooldown"
	_apply_cooldown_state(30.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	_play_sfx(&"pot_break")
	_wobble_parent()
	_spawn_burst(Color(0.78, 0.54, 0.28, 0.95), 10)
	gs.grant_rewards(4, 3)
	gs.record_env_action("env_wood_chopped", 1)
	_spawn_popup("+3 G · +4 EXP", Color(1.0, 0.88, 0.36))
	_notify("Kayu bakar terbelah rapi di samping tunggul. Warga menyelipkan upah +3 Emas.")
	return &"wood_chopped"


func _do_inspect(gs: GameStateStore) -> StringName:
	var flag_key: String = "env_inspect_" + prop_id
	var first_time: bool = not bool(gs.flags.get(flag_key, false))
	if first_time:
		gs.flags[flag_key] = true
		gs.grant_rewards(5, 0)
		gs.record_env_action("env_landmarks_inspected", 1)
		_play_sfx(&"heal")
		_spawn_popup("+5 EXP", Color(0.68, 0.94, 1.0))
	else:
		_play_sfx(&"ui_click")
	var msg: String = inspect_text if not inspect_text.is_empty() else title_text
	if not msg.is_empty():
		_notify(compose_village_prop_message(msg, env_kind, prop_id, gs))
	return &"inspected_new" if first_time else &"inspected"


func _do_clue(gs: GameStateStore) -> StringName:
	var lines: PackedStringArray = PackedStringArray()
	var flag_to_set: StringName = &""
	var reward_exp: int = 10
	var speaker: String = title_text if not title_text.is_empty() else "Penyelidikan"

	match prop_id:
		"meadow_boundary_marker":
			flag_to_set = &"meadow_boundary_inspected"
			reward_exp = 10
			lines = PackedStringArray([
				"Patok kayu baru ini ditancapkan memotong sisi timur ladang gandum keluarga Pak Joko.",
				"Di sisi batangnya tertempel cap lilin merah bertuliskan: 'Kredit Lahan - Perwakilan Serikat Dagang Simpang Rantau'.",
				"Sebaiknya kamu tanyakan langsung kepada Darma di sebelah timur patok ini.",
			])
		"road_supply_cart":
			flag_to_set = &"supply_road_recovered"
			reward_exp = 10
			lines = PackedStringArray([
				"Di samping roda gerobak yang tergelincir tersimpan beberapa karung gandum berlabel 'Padang Angin -> Dapur Umum Kota Bawah'.",
				"Isinya masih utuh dan kering. Kamu mengemasi bungkusan pasokan itu untuk segera diantarkan kepada Guru Lestari di Kota Bawah.",
			])
		"river_clarity_spot":
			if not bool(gs.flags.get("boss_witch", false)):
				lines = PackedStringArray([
					"Air Sungai Senja di tepian ini masih tampak keruh kecokelatan dan berbau getah pekat yang terbawa arus dari Rawa Senja.",
					"Tak ada ikan yang mendekati tepian; sumber racun sihir Morgath di Rawa Senja harus disingkirkan lebih dulu.",
				])
				_emit_clue_dialogue(&"clue_river_murky", speaker, lines)
				_play_sfx(&"ui_click")
				return &"clue_blocked"
			flag_to_set = &"river_water_checked"
			reward_exp = 15
			lines = PackedStringArray([
				"Riak Sungai Senja kembali jernih hingga bebatuan di dasarnya tampak jelas.",
				"Kawanan ikan kecil berenang lincah menyusuri arus ke hilir. Kabar baik ini layak segera disampaikan kepada Pak Teguh.",
			])
		"kpasar_smuggle_crate":
			flag_to_set = &"clue_smuggle_crate"
			reward_exp = 15
			lines = PackedStringArray([
				"Peti kayu berat ini disegel ganda tanpa stempel bea cukai Dewan Kota. Dari sela papannya menempel debu biru pucat khas serpihan kristal Lumina.",
				"Di balik papan terselip faktur pengiriman setengah robek: 'Tambang Lembah Besi -> Gudang Serikat Simpang Rantau -> Kapal Teluk Karang'.",
				"Konfirmasikan daftar angkutan ini kepada Kapten Bratasena di Gerbang Kota dan laporkan temuannya ke Balai Dewan.",
			])
		"council_ledger":
			flag_to_set = &"council_ledger_read"
			reward_exp = 10
			if bool(gs.flags.get("clue_smuggle_dewan", false)):
				lines = PackedStringArray([
					"Buku Arsip Pajak Balai Dewan kini memuat stempel merah: 'MANDAT PENYELIDIKAN RESMI - JALUR TIMUR'.",
					"Catatan terakhir menyebut: 'Pengiriman bijih dari Lembah Besi melalui Simpang Rantau wajib diperiksa penuh atas dugaan penyelundupan serpihan kristal.'",
				])
			else:
				lines = PackedStringArray([
					"Buku Arsip Pajak Balai Dewan mencatat iuran dagang lima distrik Kota Lumina, tagihan kas Istana, serta daftar kafilah luar.",
					"Pada tiga lembar terakhir terdapat catatan pinggir bertinta merah: 'Selisih berat muatan kafilah Serikat Dagang Simpang Rantau belum terjelaskan.'",
				])
		"garrison_tactics":
			flag_to_set = &"garrison_map_read"
			reward_exp = 10
			var s_forest: String = "AMAN" if bool(gs.flags.get("boss_slaver_captain", false)) else "WASPADA (Bandit Penjarah)"
			var s_cave: String = "AMAN" if bool(gs.flags.get("boss_golemk", false)) else "WASPADA (Golem Purba)"
			var s_swamp: String = "AMAN" if bool(gs.flags.get("boss_witch", false)) else "BAHAYA (Morgath)"
			var s_snow: String = "TENANG" if bool(gs.flags.get("boss_kryos", false)) else "BADAI (Naga Es Kryos)"
			lines = PackedStringArray([
				"Peta Patroli Garnisun Gerbang Seribu Lentera - Laporan Keamanan Benua:",
				"• Hutan Dalam: %s · Gua Batu: %s" % [s_forest, s_cave],
				"• Rawa Senja: %s · Puncak Beku: %s" % [s_swamp, s_snow],
			])
		"tapal_sled":
			flag_to_set = &"clue_tapal_sled"
			reward_exp = 12
			lines = PackedStringArray([
				"Kereta luncur kayu cemara milik kafilah Tapal Salju ini ditinggalkan sementara saat badai puncak mendadak turun.",
				"Di dalam peti terikat gulungan wol kambing salju dan surat jalan: 'Tapal Salju -> Pos Tukar Lembah Besi - tertahan selama celah utara masih diamuk badai es.'",
			])
		"cave_iron_valley_gate":
			flag_to_set = &"clue_iron_valley_gate"
			reward_exp = 15
			lines = PackedStringArray([
				tr("dlg_cave_iron_gate_1"),
				tr("dlg_cave_iron_gate_2"),
			])
		"swamp_sunken_arch":
			flag_to_set = &"clue_swamp_sunken_aurel"
			reward_exp = 15
			lines = PackedStringArray([
				tr("dlg_swamp_sunken_1"),
				tr("dlg_swamp_sunken_2"),
			])
		"road_imperial_edict":
			flag_to_set = &"clue_road_imperial_edict"
			reward_exp = 15
			lines = PackedStringArray([
				tr("dlg_road_edict_1"),
				tr("dlg_road_edict_2"),
			])
		_:
			lines = PackedStringArray([inspect_text if not inspect_text.is_empty() else title_text])

	var first_time: bool = flag_to_set != &"" and not bool(gs.flags.get(String(flag_to_set), false))
	if first_time:
		gs.grant_rewards(reward_exp, 0)
		gs.set_flag(flag_to_set, true)
		_play_sfx(&"heal")
		_spawn_burst(Color(0.62, 0.92, 1.0, 0.95), 12)
		_spawn_popup("+%d EXP" % reward_exp, Color(0.68, 0.96, 1.0))
	else:
		_play_sfx(&"ui_click")
	_emit_clue_dialogue(StringName("clue_%s" % prop_id), speaker, lines)
	return &"clue_found" if first_time else &"clue_repeat"


func _emit_clue_dialogue(dlg_id: StringName, speaker: String, lines: PackedStringArray) -> void:
	if EventsBus.ref == null or lines.is_empty():
		return
	var clean_lines: PackedStringArray = PackedStringArray()
	for ln: String in lines:
		clean_lines.append(ln.replace("\u2013", "-"))
	var dlg: DialogueData = DialogueData.new()
	dlg.id = dlg_id
	dlg.speaker_key = speaker.replace("\u2013", "-")
	dlg.line_keys = clean_lines
	DialogueBox.pending_sheet = null
	DialogueBox.pending_portrait_rect = Rect2()
	DialogueBox.pending_activity = ""
	EventsBus.ref.dialogue_requested.emit(dlg)


func _do_ancient_brazier(gs: GameStateStore) -> StringName:
	var flag_sn: StringName = &"snow_brazier_north_lit" if prop_id == "snow_north" else &"snow_brazier_south_lit"
	var first_lit: bool = not bool(gs.flags.get(String(flag_sn), false))
	gs.heal_player(20)
	gs.restore_mp(12)
	gs.stamina = minf(gs.max_stamina, gs.stamina + 45.0)
	var st_var: Variant = gs.get("active_statuses")
	if st_var is Dictionary and (st_var as Dictionary).has(&"freeze"):
		(st_var as Dictionary).erase(&"freeze")
		if EventsBus.ref != null and EventsBus.ref.has_signal(&"status_effects_changed"):
			EventsBus.ref.emit_signal(&"status_effects_changed")
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()

	_play_sfx(&"heal")
	_spawn_burst(Color(1.0, 0.78, 0.32, 0.96), 14)

	if first_lit:
		gs.set_flag(flag_sn, true)
		gs.grant_rewards(15, 0)
		var both_lit: bool = bool(gs.flags.get("snow_brazier_south_lit", false)) and bool(gs.flags.get("snow_brazier_north_lit", false))
		if both_lit and not bool(gs.flags.get("snow_braziers_blessed", false)):
			gs.set_flag(&"snow_braziers_blessed", true)
			gs.add_item(&"shard", 1)
			gs.grant_rewards(35, 45)
			_spawn_popup(tr("msg_brazier_blessed_pop"), Color(1.0, 0.92, 0.42))
			_notify(tr("msg_brazier_all_blessed"))
		else:
			_spawn_popup("+20 HP · +15 EXP", Color(1.0, 0.86, 0.42))
			_notify(tr("msg_brazier_lit"))
		var speaker: String = title_text if not title_text.is_empty() else tr("snow_poi_brazier_title")
		_emit_clue_dialogue(
			StringName("brazier_%s" % prop_id),
			speaker,
			PackedStringArray([tr("dlg_snow_brazier_1"), tr("dlg_snow_brazier_2")])
		)
		return &"brazier_lit_new"

	_spawn_popup("+20 HP · +12 MP", Color(1.0, 0.88, 0.46))
	_notify(tr("msg_brazier_warmed"))
	return &"brazier_warmed"


func _do_wind_shrine_chime(gs: GameStateStore) -> StringName:
	var flag_sn: StringName = &"meadow_chime_east_tuned" if prop_id == "meadow_chime_east" else &"meadow_chime_west_tuned"
	var first_tuned: bool = not bool(gs.flags.get(String(flag_sn), false))
	gs.heal_player(18)
	gs.restore_mp(12)
	gs.stamina = minf(gs.max_stamina, gs.stamina + 50.0)
	gs.clear_all_statuses()
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()

	_play_sfx(&"heal")
	_spawn_burst(Color(0.64, 0.96, 0.92, 0.95), 14)

	if first_tuned:
		gs.set_flag(flag_sn, true)
		gs.grant_rewards(15, 0)
		var both_tuned: bool = bool(gs.flags.get("meadow_chime_west_tuned", false)) and bool(gs.flags.get("meadow_chime_east_tuned", false))
		if both_tuned and not bool(gs.flags.get("meadow_chimes_harmonized", false)):
			gs.set_flag(&"meadow_chimes_harmonized", true)
			gs.add_item(&"honey", 1)
			gs.grant_rewards(35, 45)
			_spawn_popup(tr("msg_chime_blessed_pop"), Color(1.0, 0.92, 0.46))
			_notify(tr("msg_chime_all_harmonized"))
		else:
			_spawn_popup("+18 HP · +15 EXP", Color(0.68, 0.96, 0.92))
			_notify(tr("msg_chime_tuned"))
		var speaker: String = title_text if not title_text.is_empty() else tr("meadow_poi_chime_title")
		_emit_clue_dialogue(
			StringName("chime_%s" % prop_id),
			speaker,
			PackedStringArray([tr("dlg_meadow_chime_1"), tr("dlg_meadow_chime_2")])
		)
		return &"chime_tuned_new"

	_spawn_popup("+18 HP · +12 MP", Color(0.68, 0.96, 0.92))
	_notify(tr("msg_chime_refreshed"))
	return &"chime_refreshed"


func _do_mirror_lantern(gs: GameStateStore) -> StringName:
	var flag_sn: StringName = &"lake_lantern_north_lit" if prop_id == "lake_lantern_north" else &"lake_lantern_east_lit"
	var first_lit: bool = not bool(gs.flags.get(String(flag_sn), false))
	gs.heal_player(20)
	gs.restore_mp(15)
	gs.stamina = minf(gs.max_stamina, gs.stamina + 45.0)
	gs.clear_all_statuses()
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()

	_play_sfx(&"heal")
	_spawn_burst(Color(0.56, 0.88, 1.0, 0.95), 14)

	if first_lit:
		gs.set_flag(flag_sn, true)
		gs.grant_rewards(15, 0)
		var both_lit: bool = bool(gs.flags.get("lake_lantern_east_lit", false)) and bool(gs.flags.get("lake_lantern_north_lit", false))
		if both_lit and not bool(gs.flags.get("lake_lanterns_blessed", false)):
			gs.set_flag(&"lake_lanterns_blessed", true)
			gs.add_item(&"ether", 1)
			gs.grant_rewards(35, 45)
			_spawn_popup(tr("msg_lake_lantern_blessed_pop"), Color(0.72, 0.96, 1.0))
			_notify(tr("msg_lake_lantern_all_blessed"))
		else:
			_spawn_popup("+20 HP · +15 EXP", Color(0.70, 0.94, 1.0))
			_notify(tr("msg_lake_lantern_lit"))
		var speaker: String = title_text if not title_text.is_empty() else tr("lake_poi_lantern_title")
		_emit_clue_dialogue(
			StringName("lantern_lake_%s" % prop_id),
			speaker,
			PackedStringArray([tr("dlg_lake_lantern_1"), tr("dlg_lake_lantern_2")])
		)
		return &"mirror_lantern_lit_new"

	_spawn_popup("+20 HP · +15 MP", Color(0.70, 0.94, 1.0))
	_notify(tr("msg_lake_lantern_refreshed"))
	return &"mirror_lantern_refreshed"


func _do_fish_trap(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify(tr("msg_river_trap_cooldown") % maxi(1, ceili(_cooldown)))
		return &"cooldown"
	var river_clear: bool = bool(gs.flags.get("boss_witch", false))
	if not river_clear:
		_play_sfx(&"ui_click")
		_notify(tr("msg_river_trap_murky"))
		var speaker_m: String = title_text if not title_text.is_empty() else tr("river_poi_trap_title")
		_emit_clue_dialogue(
			StringName("trap_murky_%s" % prop_id),
			speaker_m,
			PackedStringArray([tr("dlg_river_trap_murky_1"), tr("dlg_river_trap_murky_2")])
		)
		return &"trap_murky"

	_apply_cooldown_state(60.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	gs.add_item(&"fish", 1)
	gs.grant_rewards(6, 8)
	gs.record_env_action("env_traps_harvested", 1)
	_play_sfx(&"heal")
	_wobble_parent()
	_spawn_burst(Color(0.52, 0.90, 1.0, 0.94), 12)
	_spawn_popup("+1 %s · +8G" % ItemDatabase.display_name(&"fish"), Color(0.66, 0.96, 1.0))
	_notify(tr("msg_river_trap_harvested"))
	return &"trap_harvested"


func _do_swamp_ward(gs: GameStateStore) -> StringName:
	var flag_sn: StringName = &"swamp_ward_east_purified" if prop_id == "swamp_ward_east" else &"swamp_ward_west_purified"
	var first_pure: bool = not bool(gs.flags.get(String(flag_sn), false))
	gs.heal_player(22)
	gs.restore_mp(12)
	gs.stamina = minf(gs.max_stamina, gs.stamina + 45.0)
	gs.clear_all_statuses()
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()

	_play_sfx(&"heal")
	_spawn_burst(Color(0.42, 0.98, 0.68, 0.95), 14)

	if first_pure:
		gs.set_flag(flag_sn, true)
		gs.grant_rewards(15, 0)
		var both_pure: bool = bool(gs.flags.get("swamp_ward_west_purified", false)) and bool(gs.flags.get("swamp_ward_east_purified", false))
		if both_pure and not bool(gs.flags.get("swamp_wards_purified", false)):
			gs.set_flag(&"swamp_wards_purified", true)
			gs.add_item(&"shard", 1)
			gs.grant_rewards(40, 50)
			_spawn_popup(tr("msg_swamp_ward_blessed_pop"), Color(0.58, 1.0, 0.78))
			_notify(tr("msg_swamp_ward_all_purified"))
		else:
			_spawn_popup("+22 HP · +15 EXP", Color(0.58, 1.0, 0.78))
			_notify(tr("msg_swamp_ward_purified"))
		var speaker: String = title_text if not title_text.is_empty() else tr("swamp_poi_ward_title")
		_emit_clue_dialogue(
			StringName("ward_%s" % prop_id),
			speaker,
			PackedStringArray([tr("dlg_swamp_ward_1"), tr("dlg_swamp_ward_2")])
		)
		return &"swamp_ward_purified_new"

	_spawn_popup("+22 HP · +12 MP", Color(0.58, 1.0, 0.78))
	_notify(tr("msg_swamp_ward_refreshed"))
	return &"swamp_ward_refreshed"


func _do_caravan(gs: GameStateStore) -> StringName:
	var origin: StringName = &""
	if prop_id.begins_with("caravan_"):
		var trimmed: String = prop_id.trim_prefix("caravan_")
		var trimmed_id: StringName = StringName(trimmed)
		if not CaravanDatabase.get_stop(trimmed_id).is_empty():
			origin = trimmed_id
	if origin == &"":
		origin = WorldLayout.id_from_path(gs.current_map)
	if origin == &"" and is_inside_tree():
		origin = WorldLayout.region_at(global_position)
	if origin == &"" and prop_id.begins_with("caravan_"):
		origin = StringName(prop_id.trim_prefix("caravan_"))
	if EventsBus.ref != null:
		EventsBus.ref.caravan_requested.emit(origin, title_text if not title_text.is_empty() else tr("npc_kafilah_name"))
	return &"caravan_opened"


func _do_shop() -> StringName:
	if shop_id == &"":
		return &"none"
	_play_sfx(&"ui_open")
	var tkey: String = shop_title_key.strip_edges()
	if tkey.is_empty():
		tkey = title_text.strip_edges()
	elif tr(tkey) == tkey and tkey.contains("_"):
		tkey = ShopMenu.resolve_shop_title(shop_id, tkey, title_text)
	if EventsBus.ref != null:
		EventsBus.ref.shop_requested.emit(shop_id, tkey, [] as Array[StringName])
	return &"shop_opened"


func _do_arena_board() -> StringName:
	if EventsBus.ref != null:
		EventsBus.ref.arena_board_requested.emit()
	return &"arena_board_opened"


func _do_camp_rest(gs: GameStateStore) -> StringName:
	if _cooldown > 0.0:
		_notify("%s (%d dtk)" % [tr("msg_camp_rest_cooldown"), maxi(1, ceili(_cooldown))])
		return &"cooldown"
	_apply_cooldown_state(45.0)
	if _uses_persistent_cooldown():
		gs.set_world_cooldown(prop_id, _cooldown)
	var heal_amt: int = maxi(20, roundi(float(gs.total_max_hp()) * 0.30))
	var mp_amt: int = maxi(8, roundi(float(gs.total_max_mp()) * 0.25))
	gs.heal_player(heal_amt)
	gs.restore_mp(mp_amt)
	gs.stamina = gs.max_stamina
	gs.clear_all_statuses()
	gs.record_env_action("env_camps_rested", 1)
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	_play_sfx(&"heal")
	_spawn_burst(Color(1.0, 0.78, 0.34, 0.94), 12)
	_spawn_popup("+%d HP · +%d MP" % [heal_amt, mp_amt], Color(1.0, 0.88, 0.48))
	var camp_label: String = title_text if not title_text.is_empty() else "Perkemahan"
	_notify(tr("msg_camp_rested") % camp_label)
	return &"camp_rested"


func _play_sfx(sfx_id: StringName) -> void:
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(sfx_id, &"SFX", -4.0)


static func _is_village_prop(prop_uid: String, gs: GameStateStore) -> bool:
	if prop_uid.to_lower().begins_with("village"):
		return true
	if gs != null and WorldLayout.id_from_path(gs.current_map) == &"village":
		return true
	return false


## Menggabungkan kabar mingguan Desa Lumina (14 flag Hexa-Quest) pada prop alun-alun desa.
## Mengembalikan base_msg 100% utuh bila bukan di Desa Lumina, gs == null, atau 0 flag aktif.
static func compose_village_prop_message(base_msg: String, env_k: String, prop_uid: String, gs: GameStateStore) -> String:
	if base_msg.is_empty() or gs == null:
		return base_msg
	if not (env_k in ["well", "lantern", "inspect"]):
		return base_msg
	if not _is_village_prop(prop_uid, gs):
		return base_msg
	var wk_note: String = VillageWeekDatabase.branch_week_note(gs)
	if wk_note.is_empty():
		return base_msg
	return "%s %s" % [base_msg, wk_note]


func _notify(msg: String) -> void:
	if EventsBus.ref != null and not msg.is_empty():
		EventsBus.ref.notification_requested.emit(msg.replace("\u2013", "-").replace("\u2014", "-"))


func _spawn_popup(txt: String, col: Color) -> void:
	if DisplayServer.get_name() == "headless":
		return
	var p_node: Node = get_parent()
	if p_node == null:
		return
	var host: Node = p_node.get_parent() if p_node.get_parent() != null else p_node
	DamageNumber.spawn(host, global_position + Vector2(0.0, -24.0), txt, col)


func _find_parent_sprite() -> Sprite2D:
	var p_node: Node = get_parent()
	if p_node == null:
		return null
	if p_node is Sprite2D:
		return p_node as Sprite2D
	var spr: Sprite2D = p_node.get_node_or_null("Sprite2D") as Sprite2D
	if spr == null:
		spr = p_node.get_node_or_null("Sprite") as Sprite2D
	if spr == null:
		for ch: Node in p_node.get_children():
			if ch is Sprite2D:
				return ch as Sprite2D
	return spr


func _wobble_parent() -> void:
	var spr: Sprite2D = _find_parent_sprite()
	if spr == null:
		return
	var base_scale: Vector2 = spr.scale
	if spr.has_meta("_base_wobble_scale"):
		base_scale = spr.get_meta("_base_wobble_scale") as Vector2
	else:
		spr.set_meta("_base_wobble_scale", base_scale)
	if _wobble_tween != null and _wobble_tween.is_valid():
		_wobble_tween.kill()
	_wobble_tween = null
	spr.scale = base_scale
	if DisplayServer.get_name() == "headless" or not is_inside_tree():
		return
	_wobble_tween = create_tween()
	_wobble_tween.tween_property(spr, "scale", Vector2(base_scale.x * 1.12, base_scale.y * 0.90), 0.06)
	_wobble_tween.tween_property(spr, "scale", Vector2(base_scale.x * 0.94, base_scale.y * 1.06), 0.06)
	_wobble_tween.tween_property(spr, "scale", base_scale, 0.08)


func _dim_parent_tint(col: Color) -> void:
	var spr: Sprite2D = _find_parent_sprite()
	if spr != null:
		spr.modulate = col


func _restore_parent_tint() -> void:
	var spr: Sprite2D = _find_parent_sprite()
	if spr != null:
		spr.modulate = Color.WHITE


func _is_unshaded_burst_kind() -> bool:
	return env_kind in [
		"lantern",
		"mirror_lantern",
		"ancient_brazier",
		"camp_rest",
		"forge",
		"wind_shrine_chime",
		"swamp_ward",
		"clue",
	]


func _spawn_burst(col: Color, amount: int, force_in_headless: bool = false) -> CPUParticles2D:
	if (not force_in_headless and DisplayServer.get_name() == "headless") or not is_inside_tree():
		return null
	var p: CPUParticles2D = CPUParticles2D.new()
	if _is_unshaded_burst_kind():
		p.material = NightLightFx.unshaded_material()
	p.position = Vector2(0.0, -14.0)
	p.z_index = 6
	p.one_shot = true
	p.explosiveness = 0.88
	p.amount = amount
	p.lifetime = 0.45
	p.direction = Vector2(0.0, -1.0)
	p.spread = 65.0
	p.gravity = Vector2(0.0, 72.0)
	p.initial_velocity_min = 20.0
	p.initial_velocity_max = 46.0
	p.scale_amount_min = 1.4
	p.scale_amount_max = 2.4
	p.color = col
	add_child(p)
	p.emitting = true
	var tw: Tween = create_tween()
	tw.tween_interval(0.55)
	tw.tween_callback(p.queue_free)
	return p

class_name FishingSpot
extends Area2D
## Titik memancing pixel-art cozy:
## riak air konsentris 1-px, bayangan ikan berenang lembut, dan cipratan air saat menangkap ikan.

const IDLE_REDRAW_STEP: float = 1.0 / 15.0
const CURIO_BOTTLE_KEYS: Array[String] = [
	"curio_bottle_1",
	"curio_bottle_2",
	"curio_bottle_3",
	"curio_bottle_4",
]

@export var prompt_key: String = "prompt_fish"

@onready var ripple: Polygon2D = get_node_or_null("Ripple") as Polygon2D
@onready var legacy_bob: Polygon2D = get_node_or_null("Bob") as Polygon2D

var _rng: RandomNumberGenerator = RandomNumberGenerator.new()
var _time: float = 0.0
var _phase: float = 0.0
var _catch_pulse: float = 0.0
var _is_fishing: bool = false
var _fisher: Node2D = null
var _bar_t: float = 0.0
var _bar_speed: float = 1.65
var _sweet_center: float = 0.52
var _sweet_half: float = 0.17
var _gold_half: float = 0.06
var _session_timer: float = 0.0
var _last_catch_info: Dictionary = {}
var _on_screen: bool = true
var _idle_accum: float = 0.0
var _vis_notifier: VisibleOnScreenNotifier2D = null


func get_last_catch_info() -> Dictionary:
	return _last_catch_info


func _ready() -> void:
	_rng.randomize()
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_phase = fmod(absf(global_position.x * 0.07 + global_position.y * 0.11), TAU)
	if ripple != null:
		ripple.visible = false
	if legacy_bob != null:
		legacy_bob.visible = false
	_vis_notifier = VisibleOnScreenNotifier2D.new()
	_vis_notifier.name = "VisNotifier"
	_vis_notifier.rect = Rect2(-32.0, -32.0, 64.0, 64.0)
	_vis_notifier.screen_entered.connect(_on_screen_entered)
	_vis_notifier.screen_exited.connect(_on_screen_exited)
	add_child(_vis_notifier)
	_sync_process_state()


func _on_screen_entered() -> void:
	_on_screen = true
	_sync_process_state()


func _on_screen_exited() -> void:
	_on_screen = false
	_sync_process_state()


func _sync_process_state() -> void:
	set_process(_is_fishing or _catch_pulse > 0.0 or _on_screen)


func is_fishing_active() -> bool:
	return _is_fishing


func get_cursor_ratio() -> float:
	return pingpong(_bar_t, 1.0)


func _process(delta: float) -> void:
	_time += delta
	if _catch_pulse > 0.0:
		_catch_pulse = maxf(0.0, _catch_pulse - delta)
		if _catch_pulse <= 0.0:
			_sync_process_state()
	if _is_fishing:
		_bar_t += delta * _bar_speed
		_session_timer += delta
		if _fisher == null or not is_instance_valid(_fisher) or _fisher.global_position.distance_to(global_position) > 46.0 or _session_timer > 6.5:
			_cancel_fishing()
	if _is_fishing or _catch_pulse > 0.0:
		queue_redraw()
		return
	_idle_accum += delta
	if _idle_accum >= IDLE_REDRAW_STEP:
		_idle_accum = 0.0
		queue_redraw()


func _draw() -> void:
	var t: float = _time + _phase
	# Bayangan ikan kecil berenang melingkar di bawah air
	var fish_ang: float = t * 1.15
	var fx: float = roundf(cos(fish_ang) * 5.0)
	var fy: float = roundf(sin(fish_ang) * 2.5)
	var fish_col: Color = Color(0.08, 0.24, 0.36, 0.42)
	draw_rect(Rect2(fx - 2.0, fy, 4.0, 2.0), fish_col)
	var tail_dx: float = -3.0 if sin(fish_ang) < 0.0 else 3.0
	draw_rect(Rect2(fx + tail_dx, fy, 1.0, 2.0), fish_col)

	var cursor_val: float = get_cursor_ratio()
	var in_gold: bool = _is_fishing and absf(cursor_val - _sweet_center) <= _gold_half

	# 2 cincin riak elips piksel 1-px mengembang pelan (menguat saat ikan menyambar zona emas)
	for r_i: int in 2:
		var speed: float = 1.35 if in_gold else (0.95 if _catch_pulse > 0.0 else 0.52)
		var p: float = fmod(t * speed + float(r_i) * 0.5, 1.0)
		var rx: float = 3.0 + p * (11.5 if in_gold else 9.5)
		var ry: float = 1.5 + p * (5.2 if in_gold else 4.5)
		var a: float = (1.0 - p) * (0.90 if (in_gold or _catch_pulse > 0.0) else 0.58)
		var rcol: Color = Color(1.0, 0.94, 0.62, a) if in_gold else Color(0.88, 0.98, 1.0, a)
		ExplorationJuiceFx.draw_pixel_ellipse(self, Vector2.ZERO, rx, ry, rcol, 24)

	# Pelampung pancing pixel-art merah-putih berbingkai tipis yang mengapung naik-turun di permukaan air
	var bob_freq: float = 16.0 if in_gold else (8.5 if _is_fishing else 3.4)
	var bob_amp: float = 2.0 if in_gold else (1.5 if _is_fishing else 1.0)
	var bob_y: float = roundf(sin(t * bob_freq) * bob_amp) + (2.0 if (_catch_pulse > 0.45 or in_gold) else 0.0)
	draw_rect(Rect2(-2.0, -5.0 + bob_y, 4.0, 5.0), Color(0.18, 0.14, 0.16, 0.92))
	draw_rect(Rect2(-1.0, -4.0 + bob_y, 2.0, 2.0), Color(0.92, 0.28, 0.22, 1.0))
	draw_rect(Rect2(-1.0, -2.0 + bob_y, 2.0, 1.0), Color(0.98, 0.96, 0.92, 1.0))
	draw_rect(Rect2(0.0, -6.0 + bob_y, 1.0, 1.0), Color(0.28, 0.22, 0.18, 0.9))

	# Joran bambu melengkung + senar piksel 1-px dari tangan Arka ke pelampung saat memancing
	if _is_fishing and _fisher != null and is_instance_valid(_fisher):
		_draw_player_rod_and_line(bob_y, t, in_gold)

	# Timing bar bingkai kayu & perkamen (40x7 px) + telegraf '!' emas saat memancing
	if _is_fishing:
		_draw_timing_bar(cursor_val, t, in_gold)


func _draw_player_rod_and_line(bob_y: float, t: float, in_gold: bool) -> void:
	var fl: Vector2 = to_local(_fisher.global_position)
	var to_bob: Vector2 = -fl
	var flex: float = (sin(t * 28.0) * 1.4 + 3.5) if in_gold else sin(t * 2.4) * 0.8
	var hand: Vector2 = Vector2.ZERO
	var tip: Vector2 = Vector2.ZERO
	var ctrl: Vector2 = Vector2.ZERO
	if fl.y > 10.0 and absf(to_bob.x) < 18.0:
		# Memancing menghadap utara: joran melengkung elegan dari sisi bahu kanan (tidak menutupi kepala/punggung)
		hand = fl + Vector2(8.0, -18.0)
		tip = Vector2(hand.x + 6.0, minf(-14.0, hand.y - 22.0) + flex)
		ctrl = hand.lerp(tip, 0.55) + Vector2(5.0, -4.0)
	else:
		var side_x: float = 6.0 if absf(to_bob.x) < 6.0 else (6.0 if to_bob.x >= 0.0 else -6.0)
		hand = fl + Vector2(side_x, -14.0)
		var dist: float = to_bob.length()
		var rod_dir: Vector2 = to_bob.normalized() if dist > 2.0 else Vector2(1.0, 0.0)
		tip = hand + rod_dir * clampf(dist * 0.56, 12.0, 23.0) + Vector2(0.0, -14.0 + flex)
		ctrl = hand.lerp(tip, 0.55) + Vector2(0.0, -6.0)

	# Joran bambu melengkung solid (segmen dinamis agar tidak putus-putus di jarak mana pun)
	var rod_len: float = hand.distance_to(tip)
	var segs: int = maxi(14, int(roundf(rod_len * 0.85)))
	for i: int in range(segs + 1):
		var u: float = float(i) / float(segs)
		var q0: Vector2 = hand.lerp(ctrl, u)
		var q1: Vector2 = ctrl.lerp(tip, u)
		var pt: Vector2 = q0.lerp(q1, u)
		var thick: float = 2.0 if i < 4 else 1.5
		var px: float = roundf(pt.x)
		var py: float = roundf(pt.y)
		draw_rect(Rect2(px - 0.5, py - 0.5, thick + 1.0, thick + 1.0), Color(0.11, 0.08, 0.07, 0.96))
		var bcol: Color = Color(0.38, 0.22, 0.11, 1.0) if i <= 1 else (Color(0.80, 0.60, 0.32, 1.0) if i % 2 == 0 else Color(0.58, 0.39, 0.19, 1.0))
		draw_rect(Rect2(px, py, thick, thick), bcol)
	draw_rect(Rect2(roundf(tip.x), roundf(tip.y), 2.0, 2.0), Color(0.94, 0.78, 0.38, 1.0))

	# Senar piksel 1-px tajam dari ujung joran ke mata pelampung
	var line_col: Color = Color(1.0, 0.96, 0.72, 0.92) if in_gold else Color(0.88, 0.96, 1.0, 0.84)
	ExplorationJuiceFx.draw_pixel_line(self, tip, Vector2(0.0, -6.0 + bob_y), line_col)


func _draw_timing_bar(cursor_val: float, t: float, in_gold: bool) -> void:
	var bw: float = 40.0
	var bh: float = 7.0
	var bx: float = -bw * 0.5
	var by: float = -33.0
	# Bingkai kayu hangat + paku sudut kuningan (konsisten tema kayu-perkamen UI)
	draw_rect(Rect2(bx - 2.0, by - 2.0, bw + 4.0, bh + 4.0), Color(0.12, 0.08, 0.06, 0.96))
	draw_rect(Rect2(bx - 1.0, by - 1.0, bw + 2.0, bh + 2.0), Color(0.48, 0.30, 0.15, 1.0))
	draw_rect(Rect2(bx - 1.0, by - 1.0, bw + 2.0, 1.0), Color(0.68, 0.46, 0.24, 1.0))
	# 4 paku sudut kuningan
	var brass: Color = Color(0.92, 0.76, 0.36, 1.0)
	draw_rect(Rect2(bx - 1.0, by - 1.0, 1.0, 1.0), brass)
	draw_rect(Rect2(bx + bw, by - 1.0, 1.0, 1.0), brass)
	draw_rect(Rect2(bx - 1.0, by + bh, 1.0, 1.0), brass)
	draw_rect(Rect2(bx + bw, by + bh, 1.0, 1.0), brass)
	# Rel dalam gelap berkontras tinggi
	draw_rect(Rect2(bx, by, bw, bh), Color(0.11, 0.19, 0.29, 0.98))
	draw_rect(Rect2(bx, by, bw, 1.0), Color(0.07, 0.12, 0.20, 0.95))
	# Zona tangkap hijau
	var g0: float = clampf(_sweet_center - _sweet_half, 0.0, 1.0)
	var g1: float = clampf(_sweet_center + _sweet_half, 0.0, 1.0)
	var gx: float = bx + roundf(g0 * bw)
	var gw: float = maxf(2.0, roundf((g1 - g0) * bw))
	draw_rect(Rect2(gx, by, gw, bh), Color(0.30, 0.78, 0.40, 0.96))
	draw_rect(Rect2(gx, by, gw, 1.0), Color(0.56, 0.94, 0.60, 0.96))
	# Zona sempurna emas berdenyut
	var p0: float = clampf(_sweet_center - _gold_half, 0.0, 1.0)
	var p1: float = clampf(_sweet_center + _gold_half, 0.0, 1.0)
	var px: float = bx + roundf(p0 * bw)
	var pw: float = maxf(2.0, roundf((p1 - p0) * bw))
	var pulse: float = 0.5 + 0.5 * sin(t * 10.0)
	var gold_c: Color = Color(1.0, lerpf(0.84, 0.96, pulse), lerpf(0.24, 0.56, pulse), 1.0) if in_gold else Color(0.98, 0.82, 0.26, 1.0)
	draw_rect(Rect2(px, by, pw, bh), gold_c)
	draw_rect(Rect2(px, by, pw, 1.0), Color(1.0, 0.98, 0.76, 1.0))
	# Jarum penunjuk putih tajam berbingkai hitam
	var cx: float = bx + roundf(cursor_val * (bw - 2.0))
	draw_rect(Rect2(cx - 1.0, by - 2.0, 3.0, bh + 4.0), Color(0.08, 0.06, 0.05, 0.98))
	draw_rect(Rect2(cx, by - 1.0, 1.0, bh + 2.0), Color(1.0, 1.0, 1.0, 1.0))
	# Telegraf sambaran '!' emas memantul di atas meteran saat jarum masuk zona emas
	if in_gold:
		var ex_y: float = by - 12.0 + roundf(sin(t * 18.0) * 1.5)
		draw_rect(Rect2(-2.0, ex_y - 1.0, 4.0, 9.0), Color(0.12, 0.08, 0.06, 0.96))
		draw_rect(Rect2(-1.0, ex_y, 2.0, 4.0), Color(1.0, 0.92, 0.34, 1.0))
		draw_rect(Rect2(-1.0, ex_y, 2.0, 1.0), Color(1.0, 1.0, 0.86, 1.0))
		draw_rect(Rect2(-1.0, ex_y + 5.0, 2.0, 2.0), Color(1.0, 0.84, 0.24, 1.0))
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(-6.0, ex_y + 2.0), 1, Color(1.0, 0.96, 0.64, 0.95))
		ExplorationJuiceFx.draw_pixel_star(self, Vector2(6.0, ex_y + 2.0), 1, Color(1.0, 0.96, 0.64, 0.95))


func _spawn_splash(big: bool = false) -> void:
	if get_parent() != null:
		ExplorationJuiceFx.spawn_water_splash(get_parent(), global_position, big)


func _cancel_fishing() -> void:
	_is_fishing = false
	_catch_pulse = 0.0
	_fisher = null
	z_index = 0
	prompt_key = "prompt_fish"
	_sync_process_state()
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, false)


func start_cast(by: Node) -> void:
	_is_fishing = true
	_fisher = by as Node2D
	z_index = 12
	_bar_t = _rng.randf_range(0.05, 0.30)
	_bar_speed = _rng.randf_range(1.45, 1.85)
	_sweet_center = _rng.randf_range(0.36, 0.68)
	var focus_mult: float = GameStateStore.ref.meal_fish_focus_mult() if GameStateStore.ref != null else 1.0
	_sweet_half = minf(0.30, 0.17 * focus_mult)
	_gold_half = minf(0.12, 0.06 * focus_mult)
	_session_timer = 0.0
	prompt_key = "prompt_reel"
	_catch_pulse = 0.35
	_sync_process_state()
	_spawn_splash(false)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_footstep(&"water")
	if _fisher != null:
		var dir_to_water: Vector2 = global_position - _fisher.global_position
		if _fisher.has_method("update_facing"):
			_fisher.call("update_facing", dir_to_water)
		var rig_node: Node = _fisher.get("_rig") as Node
		if rig_node != null and rig_node.has_method("face") and rig_node.has_method("play_pose"):
			rig_node.call("face", dir_to_water)
			rig_node.call("play_pose", "fish")
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)


## Evaluasi tarikan pancing pada posisi jarum `cursor_val` (0..1). Mengembalikan jumlah ikan yang didapat (0, 1, atau 2).
func resolve_reel_at(cursor_val: float) -> int:
	var gs: GameStateStore = GameStateStore.ref
	var fisher_world: Vector2 = _fisher.global_position if (_fisher != null and is_instance_valid(_fisher)) else (global_position + Vector2(-20.0, 0.0))
	_is_fishing = false
	_fisher = null
	z_index = 0
	prompt_key = "prompt_fish"
	if EventsBus.ref != null:
		EventsBus.ref.interact_prompt_changed.emit(prompt_key, true)
	var diff: float = absf(cursor_val - _sweet_center)
	var is_perfect: bool = diff <= _gold_half
	var is_hit: bool = diff <= _sweet_half or (gs != null and gs.relaxed_mode)
	if not is_hit:
		_catch_pulse = 0.3
		_sync_process_state()
		_spawn_splash(false)
		if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
			AudioService.ref.play_footstep(&"water")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_fish_miss"))
		return 0
	var qty: int = 2 if is_perfect else 1
	var sp_info: Dictionary = {}
	var sp_name: String = tr("item_fish_name")
	var sp_cm: int = 0
	var sp_tint: Color = Color(1.0, 0.92, 0.42, 1.0) if is_perfect else Color(0.58, 0.88, 1.0, 1.0)
	var sp_legendary: bool = false
	var is_record: bool = false
	if gs != null:
		gs.add_item(&"fish", qty)
		gs.record_fish()
		if is_perfect:
			gs.grant_rewards(0, 5)
		var rid: StringName = WorldLayout.region_at(global_position)
		if rid == &"":
			rid = WorldLayout.id_from_path(gs.current_map)
		var rolled: Dictionary = AnglerDatabase.roll_species_for_region(rid, is_perfect, _rng)
		var sp_dict: Dictionary = rolled.get("species", {}) as Dictionary
		if not sp_dict.is_empty():
			var sp_id: StringName = sp_dict["id"] as StringName
			sp_cm = int(rolled.get("size_cm", 20))
			var sp_gold: int = int(sp_dict.get("bonus_gold", 0))
			sp_tint = sp_dict.get("tint", sp_tint) as Color
			sp_legendary = bool(sp_dict.get("legendary", false))
			var is_first_sp: bool = not gs.caught_fish_species.has(String(sp_id))
			is_record = gs.record_species_catch(sp_id, sp_cm, sp_gold)
			sp_name = tr(String(sp_dict["name_key"]))
			if is_first_sp:
				gs.grant_rewards(10, 0)
			sp_info = {
				"id": sp_id,
				"name": sp_name,
				"size_cm": sp_cm,
				"is_new": is_first_sp,
				"is_record": is_record,
				"tint": sp_tint,
				"legendary": sp_legendary,
			}
	_last_catch_info = sp_info
	_catch_pulse = 0.95
	_sync_process_state()
	var curio_kind: StringName = roll_curio_bonus(is_perfect)
	if get_parent() != null:
		ExplorationJuiceFx.spawn_fishing_catch_arc(get_parent(), global_position, fisher_world, sp_tint, sp_legendary, curio_kind)
	if AudioService.ref != null and AudioServer.get_driver_name() != "Dummy":
		AudioService.ref.play_sfx_id(&"chest")
	if EventsBus.ref != null:
		if not sp_info.is_empty() and bool(sp_info.get("is_new", false)):
			EventsBus.ref.notification_requested.emit(tr("msg_fish_new_species") % [sp_name, sp_cm])
		elif not sp_info.is_empty() and is_record:
			EventsBus.ref.notification_requested.emit(tr("msg_fish_new_record") % [sp_name, sp_cm])
		else:
			EventsBus.ref.notification_requested.emit(tr("msg_fish_perfect") if is_perfect else tr("msg_fish_caught"))
	var pop_txt: String = ("+%d %s (%dcm)!" % [qty, sp_name, sp_cm]) if sp_cm > 0 else (("+" + str(qty) + " " + tr("item_fish_name") + "!") if is_perfect else ("+1 " + tr("item_fish_name")))
	var pop_col: Color = Color(1.0, 0.88, 0.36) if (is_perfect or sp_legendary) else Color(0.55, 0.88, 1.0)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), position + Vector2(0.0, -14.0), pop_txt, pop_col)
	return qty


## Peluang curio langka saat memancing (Botol Pesan Lore, Koin Kuno, atau Pecahan Kristal Air).
## Mengembalikan jenis curio yang didapat ("bottle", "ancient_coin", "water_shard", atau "none").
func roll_curio_bonus(is_perfect: bool, forced_roll: float = -1.0) -> StringName:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return &"none"
	var chance: float = 0.24 if is_perfect else 0.08
	var r: float = forced_roll if forced_roll >= 0.0 else _rng.randf()
	if r >= chance:
		return &"none"
	var norm: float = r / maxf(0.001, chance)
	if norm < 0.42:
		var chosen_key: String = CURIO_BOTTLE_KEYS[0]
		for k: String in CURIO_BOTTLE_KEYS:
			if not bool(gs.flags.get(k, false)):
				chosen_key = k
				break
		var first_find: bool = not bool(gs.flags.get(chosen_key, false))
		gs.flags[chosen_key] = true
		if first_find:
			gs.grant_rewards(15, 0)
		if get_parent() != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), tr("msg_curio_bottle_pop"), Color(0.62, 0.94, 1.0))
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_curio_bottle_found"))
			if DisplayServer.get_name() != "headless":
				var dlg: DialogueData = DialogueData.new()
				dlg.id = StringName(chosen_key)
				dlg.speaker_key = "ui_curio_bottle_title"
				dlg.line_keys = PackedStringArray([chosen_key])
				DialogueBox.pending_sheet = null
				DialogueBox.pending_portrait_rect = Rect2()
				DialogueBox.pending_activity = ""
				EventsBus.ref.dialogue_requested.emit(dlg)
		return &"bottle"
	if norm < 0.74:
		gs.grant_rewards(0, 18)
		if get_parent() != null and DisplayServer.get_name() != "headless":
			DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), "+18 G!", Color(1.0, 0.88, 0.34))
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_curio_coin_found"))
		return &"ancient_coin"
	gs.add_item(&"shard", 1)
	if get_parent() != null and DisplayServer.get_name() != "headless":
		DamageNumber.spawn(get_parent(), global_position + Vector2(0.0, -20.0), "+1 %s" % ItemDatabase.display_name(&"shard"), Color(0.76, 0.86, 1.0))
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_curio_shard_found"))
	return &"water_shard"


func interact(by: Node) -> void:
	if DisplayServer.get_name() == "headless" and not _is_fishing and by == null:
		resolve_reel_at(_sweet_center)
		return
	if not _is_fishing:
		start_cast(by)
	else:
		resolve_reel_at(get_cursor_ratio())

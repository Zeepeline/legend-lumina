class_name ShopMenu
extends Control
## Menu Toko, Balai Lelang, Kontrak Bayaran, Gelanggang, & Karavan bergaya lapak 2-kolom kayu-perkamen Moonlighter.

const CARAVAN_FARE: int = 15

const COL_INK: Color = Color(0.137, 0.110, 0.102, 1.0)
const COL_MUTED: Color = Color(0.353, 0.302, 0.361, 1.0)
const COL_GAIN: Color = Color(0.122, 0.302, 0.361, 1.0)
const COL_LOSS: Color = Color(0.686, 0.212, 0.184, 1.0)

const BOUNTY_SPECS: Array[Dictionary] = [
	{
		"id": "patrol",
		"title_key": "bounty_patrol_title",
		"icon_id": &"ore",
		"need": 5,
		"targets": [],
		"gold": 95,
		"exp": 60,
		"item": &"ore",
	},
	{
		"id": "beast",
		"title_key": "bounty_beast_title",
		"icon_id": &"hi_potion",
		"need": 4,
		"targets": [&"shroom", &"plant", &"slaver"],
		"gold": 135,
		"exp": 90,
		"item": &"hi_potion",
	},
	{
		"id": "cave",
		"title_key": "bounty_cave_title",
		"icon_id": &"ether",
		"need": 4,
		"targets": [&"skel", &"slaver", &"bandit_archer", &"mimic", &"shroom"],
		"gold": 175,
		"exp": 120,
		"item": &"ether",
	},
	{
		"id": "elite",
		"title_key": "bounty_elite_title",
		"icon_id": &"shard",
		"need": 3,
		"targets": [&"golem", &"golemi", &"ghost", &"wisp"],
		"gold": 240,
		"exp": 170,
		"item": &"shard",
	},
]

@onready var root_panel: Control = %Root
@onready var panel: PanelContainer = %Panel
@onready var title_label: Label = %TitleLabel
@onready var close_btn: BaseButton = %CloseBtn
@onready var gold_label: Label = %GoldLabel
@onready var hint_label: Label = %HintLabel
@onready var tab_buy: Button = %BuyTab
@onready var tab_sell: Button = %SellTab
@onready var scroll_box: ScrollContainer = %Scroll
@onready var list_box: VBoxContainer = %ListBox
@onready var inspect_icon: TextureRect = %InspectIcon
@onready var inspect_name: Label = %InspectName
@onready var inspect_kind: Label = %InspectKind
@onready var inspect_price: Label = %InspectPrice
@onready var inspect_delta: Label = %InspectDelta
@onready var inspect_desc: Label = %InspectDesc
@onready var inspect_action_btn: Button = %InspectActionBtn

var _shop_id: StringName = &""
var _shop_items: Array[StringName] = []
var _mode: String = "buy"
var _row_entries: Array[Dictionary] = []
var _selected_idx: int = 0
var _open_tween: Tween = null
var _row_btn_styles: Dictionary = {}
var _card_style_normal: StyleBox = null
var _card_style_sel: StyleBox = null


static func _charm_weight(b: Dictionary) -> int:
	return (
		int(b.get("atk", 0)) * 4
		+ int(b.get("def", 0)) * 4
		+ int(b.get("mag", 0)) * 4
		+ int(b.get("max_hp", 0))
		+ int(b.get("max_mp", 0))
		+ roundi(float(b.get("crit_bonus", 0.0)) * 100.0) * 2
		+ int(b.get("mp_discount", 0)) * 8
		+ (6 if float(b.get("speed_mult", 1.0)) > 1.001 else 0)
		+ (5 if float(b.get("stamina_regen_mult", 1.0)) > 1.001 else 0)
		+ (5 if float(b.get("status_dur_mult", 1.0)) < 0.99 else 0)
		+ (5 if bool(b.get("immune_poison", false)) else 0)
		+ (5 if bool(b.get("immune_freeze", false)) else 0)
		+ (5 if bool(b.get("immune_burn", false)) else 0)
	)


## Menghasilkan metadata inspeksi, perbandingan stat perlengkapan terpasang, & jumlah kepemilikan.
static func inspect_info_for_entry(id: StringName, gs: GameStateStore) -> Dictionary:
	var out: Dictionary = {
		"kind_label": "",
		"desc": "",
		"delta_text": "",
		"delta_sign": 0,
		"owned_count": 0,
		"owned_gear": false,
		"equipped_gear": false,
	}
	var kind: String = ItemDatabase.entry_kind(id)
	match kind:
		"weapon":
			var w: WeaponData = ItemDatabase.get_weapon(id)
			var lv: int = gs.get_weapon_upgrade_level(id) if gs != null else 0
			var cand_atk: int = w.damage_bonus + CraftLogic.weapon_upgrade_atk(lv)
			var cand_mag: int = w.magic_bonus + CraftLogic.weapon_upgrade_mag(w, lv)
			var cand_crit: float = w.crit_chance + CraftLogic.weapon_upgrade_crit(lv)
			var owned_w: bool = gs != null and gs.owned_weapons.has(id)
			var is_eq_w: bool = gs != null and gs.equipped_weapon_id == id
			out["kind_label"] = "Senjata · Terpasang" if is_eq_w else ("Senjata · Dimiliki" if owned_w else "Senjata")
			out["owned_gear"] = owned_w
			out["equipped_gear"] = is_eq_w
			out["desc"] = TranslationServer.translate(w.description_key)
			if is_eq_w:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · ATK +%d%s" % [cand_atk, (" · MAG +%d" % cand_mag) if cand_mag > 0 else ""]
			else:
				var eq_id: StringName = gs.equipped_weapon_id if gs != null else &""
				var eq_w: WeaponData = ItemDatabase.get_weapon(eq_id)
				var eq_lv: int = gs.get_weapon_upgrade_level(eq_id) if gs != null else 0
				var d_atk: int = cand_atk - (eq_w.damage_bonus + CraftLogic.weapon_upgrade_atk(eq_lv))
				var d_mag: int = cand_mag - (eq_w.magic_bonus + CraftLogic.weapon_upgrade_mag(eq_w, eq_lv))
				var d_crit: int = roundi((cand_crit - (eq_w.crit_chance + CraftLogic.weapon_upgrade_crit(eq_lv))) * 100.0)
				var toks: PackedStringArray = PackedStringArray()
				if d_atk != 0:
					toks.append("ATK %+d" % d_atk)
				if d_mag != 0:
					toks.append("MAG %+d" % d_mag)
				if d_crit != 0:
					toks.append("Kritis %+d%%" % d_crit)
				out["delta_text"] = " · ".join(toks) if not toks.is_empty() else ("Stat setara (ATK +%d)" % cand_atk)
				var score: int = d_atk * 3 + d_mag * 2 + d_crit
				out["delta_sign"] = 1 if score > 0 else (-1 if score < 0 else 0)
		"armor":
			var a: ArmorData = ItemDatabase.get_armor(id)
			var alv: int = gs.get_armor_upgrade_level(id) if gs != null else 0
			var cand_def: int = a.defense_bonus + CraftLogic.armor_upgrade_def(alv)
			var cand_hp: int = a.max_hp_bonus + CraftLogic.armor_upgrade_hp(alv)
			var owned_a: bool = gs != null and gs.owned_armors.has(id)
			var is_eq_a: bool = gs != null and gs.equipped_armor_id == id
			out["kind_label"] = "Zirah · Terpasang" if is_eq_a else ("Zirah · Dimiliki" if owned_a else "Zirah")
			out["owned_gear"] = owned_a
			out["equipped_gear"] = is_eq_a
			out["desc"] = TranslationServer.translate(a.description_key)
			if is_eq_a:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · DEF +%d%s" % [cand_def, (" · +%d HP" % cand_hp) if cand_hp > 0 else ""]
			else:
				var eq_arm_id: StringName = gs.equipped_armor_id if gs != null else &"cloth_tunic"
				var eq_a: ArmorData = ItemDatabase.get_armor(eq_arm_id)
				var eq_alv: int = gs.get_armor_upgrade_level(eq_arm_id) if gs != null else 0
				var d_def: int = cand_def - (eq_a.defense_bonus + CraftLogic.armor_upgrade_def(eq_alv))
				var d_hp: int = cand_hp - (eq_a.max_hp_bonus + CraftLogic.armor_upgrade_hp(eq_alv))
				var a_toks: PackedStringArray = PackedStringArray()
				if d_def != 0:
					a_toks.append("DEF %+d" % d_def)
				if d_hp != 0:
					a_toks.append("HP %+d" % d_hp)
				out["delta_text"] = " · ".join(a_toks) if not a_toks.is_empty() else ("Stat setara (DEF +%d)" % cand_def)
				var a_score: int = d_def * 4 + d_hp
				out["delta_sign"] = 1 if a_score > 0 else (-1 if a_score < 0 else 0)
		"charm":
			var ch: Dictionary = CharmDatabase.get_charm(id)
			var owned_c: bool = gs != null and gs.owned_charms.has(id)
			var is_eq_c: bool = gs != null and gs.equipped_charm_id == id
			var summ: String = CharmDatabase.summary_text(id)
			out["kind_label"] = "Jimat · Terpasang" if is_eq_c else ("Jimat · Dimiliki" if owned_c else "Jimat")
			out["owned_gear"] = owned_c
			out["equipped_gear"] = is_eq_c
			out["desc"] = TranslationServer.translate(String(ch.get("desc_key", "")))
			if is_eq_c:
				out["delta_sign"] = 0
				out["delta_text"] = "Terpasang · %s" % summ
			elif gs == null or gs.equipped_charm_id == &"":
				out["delta_sign"] = 1
				out["delta_text"] = summ
			else:
				var w_cand: int = _charm_weight(CharmDatabase.bonuses_for(id))
				var w_eq: int = _charm_weight(CharmDatabase.bonuses_for(gs.equipped_charm_id))
				out["delta_sign"] = 1 if w_cand > w_eq else (-1 if w_cand < w_eq else 0)
				out["delta_text"] = summ
		"item":
			var it: ItemData = ItemDatabase.get_item(id)
			var cnt: int = InventoryLogic.count_item(gs.inventory, id) if gs != null else 0
			var cat_lbl: String = "Habis Pakai" if it.category == "consumable" else "Bahan"
			out["kind_label"] = "%s · Tas: %d" % [cat_lbl, cnt]
			out["owned_count"] = cnt
			out["desc"] = TranslationServer.translate(it.description_key)
			var effs: PackedStringArray = PackedStringArray()
			if it.heal_amount > 0:
				effs.append("+%d HP" % it.heal_amount)
			if it.mp_amount > 0:
				effs.append("+%d MP" % it.mp_amount)
			if it.cures_status:
				effs.append("Sembuhkan Racun/Beku/Bakar")
			out["delta_text"] = " · ".join(effs) if not effs.is_empty() else "Bahan kerajinan / tempa"
			out["delta_sign"] = 1 if not effs.is_empty() else 0
	return out


## Memformat ringkasan harga beli, diskon Hari Pasar/Lelang, hadiah kontrak, atau nilai jual.
static func format_price_summary(mode: String, eff_price: int, base_price: int, can_afford: bool, is_discount: bool) -> String:
	if mode == "sell":
		return "Jual: +%d G" % maxi(0, eff_price)
	if mode == "bounty":
		return "Hadiah: +%d G" % maxi(0, eff_price)
	if mode == "free":
		return "Gratis"
	if mode == "unavailable" or eff_price <= 0:
		return "Tidak Dijual"
	if is_discount and base_price > eff_price:
		var pct: int = clampi(roundi((1.0 - float(eff_price) / float(base_price)) * 100.0), 1, 99)
		return "%d G (Asli %d G -%d%%)%s" % [eff_price, base_price, pct, "" if can_afford else " · Kurang"]
	return "Harga: %d G%s" % [eff_price, "" if can_afford else " · Emas kurang"]


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	visible = false
	if scroll_box != null:
		scroll_box.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	close_btn.tooltip_text = tr("ui_close")
	tab_buy.text = tr("ui_shop_buy")
	tab_sell.text = tr("ui_shop_sell")
	_build_compact_styles()
	GrimoireOrnaments.attach_panel_vines(root_panel, panel, true)

	close_btn.pressed.connect(_close)
	tab_buy.pressed.connect(_on_buy_tab_pressed)
	tab_sell.pressed.connect(_on_sell_tab_pressed)
	inspect_action_btn.pressed.connect(_activate_selected_row)
	if EventsBus.ref != null:
		EventsBus.ref.shop_requested.connect(_on_shop_requested)


func _exit_tree() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	_disconnect_if_connected(close_btn.pressed, _close)
	_disconnect_if_connected(tab_buy.pressed, _on_buy_tab_pressed)
	_disconnect_if_connected(tab_sell.pressed, _on_sell_tab_pressed)
	_disconnect_if_connected(inspect_action_btn.pressed, _activate_selected_row)
	if EventsBus.ref != null:
		_disconnect_if_connected(EventsBus.ref.shop_requested, _on_shop_requested)


func _disconnect_if_connected(sig: Signal, cb: Callable) -> void:
	if sig.is_connected(cb):
		sig.disconnect(cb)


func _build_compact_styles() -> void:
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var base_sb: StyleBox = get_theme_stylebox(st, "Button")
		if base_sb != null:
			var dup_sb: StyleBox = base_sb.duplicate()
			dup_sb.content_margin_left = 3.0
			dup_sb.content_margin_right = 3.0
			dup_sb.content_margin_top = 3.0 if st == "pressed" else 2.0
			dup_sb.content_margin_bottom = 1.0 if st == "pressed" else 2.0
			_row_btn_styles[st] = dup_sb
	_card_style_normal = _make_card_style("ParchmentPanel")
	_card_style_sel = _make_card_style("SlotPanel")
	for st: String in ["normal", "hover", "pressed", "disabled"]:
		var pri_sb: StyleBox = get_theme_stylebox(st, "PrimaryButton")
		if pri_sb != null:
			var dup_pri: StyleBox = pri_sb.duplicate()
			dup_pri.content_margin_left = 6.0
			dup_pri.content_margin_right = 6.0
			dup_pri.content_margin_top = 3.5 if st == "pressed" else 3.0
			dup_pri.content_margin_bottom = 2.0 if st == "pressed" else 3.0
			inspect_action_btn.add_theme_stylebox_override(st, dup_pri)


func _make_card_style(variation: String) -> StyleBox:
	var base_sb: StyleBox = get_theme_stylebox("panel", variation)
	if base_sb == null:
		return null
	var dup_sb: StyleBox = base_sb.duplicate()
	dup_sb.content_margin_left = 4.0
	dup_sb.content_margin_right = 4.0
	dup_sb.content_margin_top = 3.0
	dup_sb.content_margin_bottom = 3.0
	return dup_sb


func _unhandled_input(event: InputEvent) -> void:
	if not visible:
		return
	if event.is_action_pressed(&"pause") or event.is_action_pressed(&"ui_cancel"):
		get_viewport().set_input_as_handled()
		_close()
		return
	if event.is_action_pressed(&"ui_up"):
		get_viewport().set_input_as_handled()
		_move_selection(-1)
		return
	if event.is_action_pressed(&"ui_down"):
		get_viewport().set_input_as_handled()
		_move_selection(1)
		return
	if event.is_action_pressed(&"ui_accept"):
		get_viewport().set_input_as_handled()
		_activate_selected_row()
		return
	if event is InputEventKey:
		var kev: InputEventKey = event as InputEventKey
		if kev.pressed and not kev.echo:
			match kev.keycode:
				KEY_W:
					get_viewport().set_input_as_handled()
					_move_selection(-1)
				KEY_S:
					get_viewport().set_input_as_handled()
					_move_selection(1)
				KEY_Q:
					get_viewport().set_input_as_handled()
					if _mode != "buy":
						_switch_mode("buy")
				KEY_E:
					get_viewport().set_input_as_handled()
					if _mode != "sell":
						_switch_mode("sell")
	elif event is InputEventJoypadButton:
		var jb: InputEventJoypadButton = event as InputEventJoypadButton
		if jb.pressed:
			if jb.button_index == JOY_BUTTON_LEFT_SHOULDER and _mode != "buy":
				get_viewport().set_input_as_handled()
				_switch_mode("buy")
			elif jb.button_index == JOY_BUTTON_RIGHT_SHOULDER and _mode != "sell":
				get_viewport().set_input_as_handled()
				_switch_mode("sell")


func _can_open_modal() -> bool:
	if not visible and get_tree() != null and get_tree().paused:
		return false
	if DialogueBox.ref != null and DialogueBox.ref.is_open():
		return false
	if StoryManager.ref != null and (StoryManager.ref.is_modal_open() or StoryManager.ref.is_in_cutscene()):
		return false
	if SceneService.ref != null and SceneService.ref.is_busy():
		return false
	var ui_layer: Node = get_parent()
	if ui_layer != null:
		var ts: CanvasItem = ui_layer.get_node_or_null(^"TitleScreen") as CanvasItem
		if ts != null and ts.visible:
			return false
	return true


func _on_shop_requested(shop_id: StringName, title_key: String, item_ids: Array[StringName]) -> void:
	if not _can_open_modal():
		return
	_shop_id = shop_id
	title_label.text = tr(title_key)
	_shop_items = item_ids.duplicate()
	var gs: GameStateStore = GameStateStore.ref
	if _shop_items.has(&"potion") and not _shop_items.has(&"antidote"):
		_shop_items.append(&"antidote")
	if shop_id == &"village_shop" or title_key == "ui_shop_village":
		if not _shop_items.has(&"mila_ribbon"):
			_shop_items.append(&"mila_ribbon")
		if gs != null and (bool(gs.flags.get("boss_slaver_captain", false)) or bool(gs.flags.get("supply_road_recovered", false))):
			for vid: StringName in [&"hi_potion", &"ether"]:
				if not _shop_items.has(vid):
					_shop_items.append(vid)
	elif (shop_id == &"city_shop" or shop_id == &"city_market" or title_key == "ui_shop_city"):
		for cid: StringName in [&"wind_ring", &"swamp_amulet"]:
			if not _shop_items.has(cid):
				_shop_items.append(cid)
		if gs != null and (bool(gs.flags.get("boss_kryos", false)) or bool(gs.flags.get("snow_braziers_blessed", false))):
			for nid: StringName in [&"ore", &"shard"]:
				if not _shop_items.has(nid):
					_shop_items.append(nid)
	elif shop_id == &"village_smith":
		if not _shop_items.has(&"wood_axe"):
			_shop_items.insert(0, &"wood_axe")
	elif shop_id == &"mercenary_bounty":
		for mid: StringName in [&"antidote", &"garrison_crest"]:
			if not _shop_items.has(mid):
				_shop_items.append(mid)
	elif shop_id == &"meadow_shop" or title_key == "ui_shop_meadow":
		if gs != null and (bool(gs.flags.get("meadow_chimes_harmonized", false)) or bool(gs.flags.get("meadow_darma_heard", false))):
			for mwid: StringName in [&"wind_ring", &"grilled_fish"]:
				if not _shop_items.has(mwid):
					_shop_items.append(mwid)
	_mode = "buy"
	_selected_idx = 0
	visible = true
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = true
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_rebuild()
	if DisplayServer.get_name() != "headless" and is_inside_tree():
		_play_open_tween()


func _play_open_tween() -> void:
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
	if root_panel == null:
		return
	var sz: Vector2 = root_panel.size if root_panel.size.x > 0.0 else root_panel.custom_minimum_size
	root_panel.pivot_offset = sz * 0.5
	root_panel.scale = Vector2(0.95, 0.95)
	root_panel.modulate.a = 0.0
	_open_tween = create_tween()
	_open_tween.set_pause_mode(Tween.TWEEN_PAUSE_PROCESS)
	_open_tween.set_parallel(true)
	_open_tween.tween_property(root_panel, "scale", Vector2.ONE, 0.12).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_open_tween.tween_property(root_panel, "modulate:a", 1.0, 0.12)


func _close() -> void:
	if not visible:
		return
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if _open_tween != null and _open_tween.is_valid():
		_open_tween.kill()
		_open_tween = null
	if root_panel != null:
		root_panel.scale = Vector2.ONE
		root_panel.modulate = Color.WHITE
	visible = false
	var tree: SceneTree = get_tree()
	if tree != null:
		tree.paused = false


func _on_buy_tab_pressed() -> void:
	_switch_mode("buy")


func _on_sell_tab_pressed() -> void:
	_switch_mode("sell")


func _switch_mode(m: String) -> void:
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_mode = m
	_selected_idx = 0
	_rebuild()


func _style_tabs() -> void:
	if _shop_id == &"city_auction":
		tab_buy.text = tr("ui_auction_lots")
	elif _shop_id == &"mercenary_bounty":
		tab_buy.text = tr("ui_bounty_tab")
	elif _shop_id == &"arena_master":
		tab_buy.text = tr("ui_arena_tab")
	else:
		tab_buy.text = tr("ui_shop_buy")
	tab_sell.text = tr("ui_shop_sell")
	tab_buy.theme_type_variation = &"TabOn" if _mode == "buy" else &"TabOff"
	tab_sell.theme_type_variation = &"TabOn" if _mode == "sell" else &"TabOff"


func _rebuild() -> void:
	_style_tabs()
	var gs: GameStateStore = GameStateStore.ref
	if hint_label != null:
		hint_label.visible = gs == null or not gs.is_touch_enabled()
	var gold_val: int = gs.gold if gs != null else 0
	if _shop_id == &"arena_master" and gs != null:
		var wins: int = int(gs.get_flag(&"arena_wins", 0))
		gold_label.text = "%s: %d G · %s: %d" % [tr("ui_gold"), gold_val, tr("ui_arena_wins"), wins]
	elif _shop_id == &"mercenary_bounty" and gs != null:
		var done_cnt: int = int(gs.get_flag(&"bounties_completed", 0))
		gold_label.text = "%s: %d G · %s: %d" % [tr("ui_gold"), gold_val, tr("ui_bounty_done"), done_cnt]
	elif is_market_discount_active(gs):
		gold_label.text = "%s: %d G · %s" % [tr("ui_gold"), gold_val, tr("ui_shop_market_day_tag")]
	else:
		gold_label.text = "%s: %d G" % [tr("ui_gold"), gold_val]

	for ch: Node in list_box.get_children():
		list_box.remove_child(ch)
		ch.queue_free()
	_row_entries.clear()

	if _mode == "buy" and gs != null:
		if _shop_id == &"city_auction":
			_build_auction_rows(gs)
		else:
			if _shop_id == &"mercenary_bounty":
				_build_bounty_rows(gs)
			elif _shop_id == &"arena_master":
				_build_arena_rows(gs)
			elif _shop_id == &"caravan":
				var to_city: bool = true
				if SceneService.ref != null and SceneService.ref.get_current_player() != null:
					to_city = SceneService.ref.get_current_player().global_position.y > 2200.0
				var ride_lbl: String = tr("ui_caravan_to_city") if to_city else tr("ui_caravan_to_village")
				var ride_btn: String = "%s (%d G)" % [tr("ui_caravan_ride_btn"), CARAVAN_FARE]
				var can_ride: bool = gs.gold >= CARAVAN_FARE
				var ride_meta: Dictionary = {
					"kind_label": "Karavan",
					"price_mode": "buy",
					"eff_price": CARAVAN_FARE,
					"base_price": CARAVAN_FARE,
					"is_discount": false,
					"can_afford": can_ride,
					"delta_text": "Pulihkan Stamina & Perjalanan Cepat",
					"delta_sign": 1,
					"desc": ride_lbl,
					"sub": "Tarif cepat antar wilayah",
					"sub_col": COL_MUTED,
				}
				_add_row(&"bread_mila", ride_lbl, ride_btn, not can_ride, func() -> void: _on_caravan_ride(to_city), ride_meta)
			for id: StringName in _shop_items:
				var base_p: int = ItemDatabase.buy_price(id)
				var price: int = effective_buy_price(gs, id)
				var info: Dictionary = inspect_info_for_entry(id, gs)
				var owned_gear: bool = bool(info["owned_gear"])
				var equipped_gear: bool = bool(info.get("equipped_gear", false))
				var owned_cnt: int = int(info["owned_count"])
				var sellable: bool = base_p > 0 and price > 0
				var is_disc: bool = sellable and is_market_discount_active(gs) and price < base_p
				var can_buy: bool = sellable and (not owned_gear) and gs.gold >= price
				var btn_txt: String = ""
				if equipped_gear:
					btn_txt = tr("ui_equipped")
				elif owned_gear:
					btn_txt = tr("ui_owned")
				elif not sellable:
					btn_txt = "Tidak Dijual"
				else:
					btn_txt = "%s (%d G)" % [tr("ui_shop_buy"), price]
				var sub_txt: String = ""
				var sub_col: Color = COL_MUTED
				if equipped_gear:
					sub_txt = tr("ui_equipped")
				elif owned_gear:
					sub_txt = tr("ui_owned")
				elif not sellable:
					sub_txt = "Tidak dijual di toko"
				elif is_disc:
					sub_txt = ("-15%% Hari Pasar · Tas: %d" % owned_cnt) if ItemDatabase.get_item(id) != null else "-15% Hari Pasar"
					sub_col = COL_GAIN
				elif ItemDatabase.get_item(id) != null:
					sub_txt = "Di tas: %d" % owned_cnt
				else:
					sub_txt = str(info["delta_text"])
				var buy_meta: Dictionary = info.duplicate()
				buy_meta["price_mode"] = "buy" if sellable else "unavailable"
				buy_meta["eff_price"] = price
				buy_meta["base_price"] = base_p
				buy_meta["is_discount"] = is_disc
				buy_meta["can_afford"] = sellable and gs.gold >= price
				buy_meta["sub"] = sub_txt
				buy_meta["sub_col"] = sub_col
				_add_row(id, ItemDatabase.display_name(id), btn_txt, not can_buy, func() -> void: _on_buy(id), buy_meta)
	elif gs != null:
		for k: Variant in gs.inventory.keys():
			var qty: int = int(gs.inventory[k])
			if qty <= 0:
				continue
			var id: StringName = StringName(str(k))
			var sp: int = ItemDatabase.sell_price(id)
			if sp <= 0:
				continue
			var s_info: Dictionary = inspect_info_for_entry(id, gs)
			var sell_meta: Dictionary = s_info.duplicate()
			sell_meta["price_mode"] = "sell"
			sell_meta["eff_price"] = sp
			sell_meta["base_price"] = sp
			sell_meta["is_discount"] = false
			sell_meta["can_afford"] = true
			sell_meta["sub"] = "Stok: x%d" % qty
			sell_meta["sub_col"] = COL_MUTED
			_add_row(id, "%s x%d" % [ItemDatabase.display_name(id), qty], "%s (+%d G)" % [tr("ui_shop_sell"), sp], false, func() -> void: _on_sell(id), sell_meta)

	if _row_entries.is_empty():
		_add_empty_card()
		_clear_inspector()
	else:
		_selected_idx = clampi(_selected_idx, 0, _row_entries.size() - 1)
		_select_row(_selected_idx, false)


func _auction_cycle(gs: GameStateStore) -> int:
	return int(floor(gs.play_time_sec / 150.0)) + int(floor(gs.world_hour / 6.0))


func _build_auction_rows(gs: GameStateStore) -> void:
	var cyc: int = _auction_cycle(gs)
	var mat_pool: Array[Array] = [[&"shard", 2], [&"ore", 3], [&"honey", 3]]
	var sup_pool: Array[Array] = [[&"hi_potion", 2], [&"ether", 2], [&"grilled_fish", 3]]
	var wpn_pool: Array[StringName] = [&"crystal_sword", &"battle_axe", &"iron_spear", &"steel_sword"]
	var arm_pool: Array[StringName] = [&"stone_armor", &"iron_chainmail", &"leather_vest"]

	var m_lot: Array = mat_pool[posmod(cyc, mat_pool.size())]
	var s_lot: Array = sup_pool[posmod(cyc + 1, sup_pool.size())]
	var w_id: StringName = wpn_pool[posmod(cyc, wpn_pool.size())]
	var a_id: StringName = arm_pool[posmod(cyc, arm_pool.size())]

	var lots: Array[Dictionary] = [
		{"slot": 0, "id": m_lot[0] as StringName, "qty": int(m_lot[1]), "disc": 0.72},
		{"slot": 1, "id": s_lot[0] as StringName, "qty": int(s_lot[1]), "disc": 0.72},
		{"slot": 2, "id": w_id, "qty": 1, "disc": 0.75},
		{"slot": 3, "id": a_id, "qty": 1, "disc": 0.75},
	]
	for lot: Dictionary in lots:
		var slot_idx: int = int(lot["slot"])
		var item_id: StringName = lot["id"] as StringName
		var qty: int = int(lot["qty"])
		var unit_price: int = ItemDatabase.buy_price(item_id)
		if unit_price <= 0:
			continue
		var base_total: int = unit_price * qty
		var auc_price: int = maxi(5, roundi(float(base_total) * float(lot["disc"])))
		var flag_key: StringName = StringName("auc_%d_%d" % [cyc, slot_idx])
		var already_sold: bool = bool(gs.get_flag(flag_key, false))
		var owned_gear: bool = (
			(ItemDatabase.has_weapon(item_id) and gs.owned_weapons.has(item_id))
			or (ItemDatabase.has_armor(item_id) and gs.owned_armors.has(item_id))
		)
		var equipped_gear: bool = (
			(ItemDatabase.has_weapon(item_id) and gs.equipped_weapon_id == item_id)
			or (ItemDatabase.has_armor(item_id) and gs.equipped_armor_id == item_id)
		)
		var disp_title: String = ItemDatabase.display_name(item_id)
		var disc_pct: int = clampi(roundi((1.0 - float(auc_price) / float(base_total)) * 100.0), 1, 99)
		if qty > 1:
			disp_title = "%s x%d (-%d%%)" % [disp_title, qty, disc_pct]
		else:
			disp_title = "%s (-%d%%)" % [disp_title, disc_pct]
		var btn_txt: String = "%s (%d G)" % [tr("ui_auction_bid"), auc_price]
		if equipped_gear:
			btn_txt = tr("ui_equipped")
		elif owned_gear:
			btn_txt = tr("ui_owned")
		elif already_sold:
			btn_txt = tr("ui_auction_sold")
		var dis: bool = already_sold or owned_gear or gs.gold < auc_price
		var info: Dictionary = inspect_info_for_entry(item_id, gs)
		info["kind_label"] = "Lot Lelang x%d" % qty if qty > 1 else "Lot Lelang"
		info["price_mode"] = "buy"
		info["eff_price"] = auc_price
		info["base_price"] = base_total
		info["is_discount"] = true
		info["can_afford"] = gs.gold >= auc_price
		info["sub"] = "Terjual" if already_sold else (tr("ui_equipped") if equipped_gear else (tr("ui_owned") if owned_gear else ("Lot x%d · Hemat -%d%%" % [qty, disc_pct])))
		info["sub_col"] = COL_MUTED if (already_sold or owned_gear) else COL_GAIN
		_add_row(item_id, disp_title, btn_txt, dis, func() -> void: _on_buy_auction_lot(flag_key, item_id, qty, auc_price), info)


func _on_buy_auction_lot(flag_key: StringName, id: StringName, qty: int, price: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	if gs.buy_entry_discounted(id, price, qty):
		gs.set_flag(flag_key, true)
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin")
		var label_str: String = ItemDatabase.display_name(id) if qty <= 1 else ("%s x%d" % [ItemDatabase.display_name(id), qty])
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_bought") % [label_str, price])
	else:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
	_rebuild()


func _bounty_current_count(gs: GameStateStore, spec: Dictionary) -> int:
	var targets: Array = spec["targets"] as Array
	if targets.is_empty():
		return gs.kill_count
	var sn_list: Array[StringName] = []
	for t: Variant in targets:
		sn_list.append(t as StringName)
	return gs.get_group_kills(sn_list)


func _build_bounty_rows(gs: GameStateStore) -> void:
	for spec: Dictionary in BOUNTY_SPECS:
		var cid: String = str(spec["id"])
		var start_key: StringName = StringName("bounty_start_%s" % cid)
		var need: int = int(spec["need"])
		var gold_rw: int = int(spec["gold"])
		var exp_rw: int = int(spec["exp"])
		var icon_id: StringName = spec["icon_id"] as StringName
		var bonus_name: String = ItemDatabase.display_name(icon_id)
		var start_val: int = int(gs.get_flag(start_key, -1))
		var cur_kills: int = _bounty_current_count(gs, spec)
		var row_title: String = "%s (+%dG)" % [tr(str(spec["title_key"])), gold_rw]
		var meta: Dictionary = {
			"kind_label": "Kontrak Serikat",
			"price_mode": "bounty",
			"eff_price": gold_rw,
			"base_price": gold_rw,
			"is_discount": false,
			"can_afford": true,
			"delta_text": "+%d EXP · Bonus %s" % [exp_rw, bonus_name],
			"delta_sign": 1,
		}
		if start_val < 0:
			meta["sub"] = "Siap diambil · Target %d" % need
			meta["sub_col"] = COL_MUTED
			meta["desc"] = "Ambil kontrak ini dan tumbangkan %d musuh sasaran." % need
			_add_row(icon_id, row_title, tr("ui_bounty_accept"), false, func() -> void: _on_bounty_accept(spec), meta)
		else:
			var prog: int = clampi(cur_kills - start_val, 0, need)
			if prog >= need:
				meta["sub"] = "Selesai (%d/%d) — Siap Klaim!" % [prog, need]
				meta["sub_col"] = COL_GAIN
				meta["desc"] = "Target kontrak %d/%d terpenuhi. Klaim hadiahmu sekarang." % [prog, need]
				_add_row(icon_id, row_title, "%s (%d/%d)" % [tr("ui_bounty_claim"), prog, need], false, func() -> void: _on_bounty_claim(spec), meta)
			else:
				meta["sub"] = "Berjalan (%d/%d)" % [prog, need]
				meta["sub_col"] = COL_MUTED
				meta["desc"] = "Sedang memburu: %d dari %d target telah dikalahkan." % [prog, need]
				_add_row(icon_id, row_title, "%d / %d" % [prog, need], true, Callable(), meta)


func _on_bounty_accept(spec: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var cid: String = str(spec["id"])
	var start_key: StringName = StringName("bounty_start_%s" % cid)
	gs.set_flag(start_key, _bounty_current_count(gs, spec))
	if AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_bounty_accepted") % tr(str(spec["title_key"])))
	_rebuild()


func _on_bounty_claim(spec: Dictionary) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var cid: String = str(spec["id"])
	var start_key: StringName = StringName("bounty_start_%s" % cid)
	var gold_rw: int = int(spec["gold"])
	var exp_rw: int = int(spec["exp"])
	var bonus_id: StringName = spec["item"] as StringName
	gs.set_flag(start_key, -1)
	gs.set_flag(&"bounties_completed", int(gs.get_flag(&"bounties_completed", 0)) + 1)
	gs.grant_rewards(exp_rw, gold_rw)
	if bonus_id != &"":
		gs.add_item(bonus_id, 1)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"coin")
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(tr("msg_bounty_claimed") % [tr(str(spec["title_key"])), gold_rw, exp_rw])
	_rebuild()


func _build_arena_rows(gs: GameStateStore) -> void:
	var t4_open: bool = ArenaTrialController.is_tier4_unlocked(gs)
	var tiers: Array[Dictionary] = [
		{"tier": 1, "icon": &"steel_sword", "title": tr("ui_arena_row_1"), "unlocked": true, "desc": "2 Pemburu Budak & 1 Pemanah Bandit — Hadiah: 110G · 90 EXP"},
		{"tier": 2, "icon": &"battle_axe", "title": tr("ui_arena_row_2"), "unlocked": true, "desc": "Pemanah, Golem, & Pemburu — Hadiah: 220G · 180 EXP · +1 Ramuan Besar"},
		{"tier": 3, "icon": &"crystal_sword", "title": tr("ui_arena_row_3"), "unlocked": true, "desc": "Golem Es, Tengkorak, & Kapten — Hadiah: 380G · 300 EXP · +1 Pecahan Kristal"},
		{"tier": 4, "icon": &"shard", "title": tr("ui_arena_row_4"), "unlocked": t4_open, "desc": tr("ui_arena_tier_4_desc") if t4_open else tr("ui_arena_tier_4_locked")},
	]
	for t_info: Dictionary in tiers:
		var tier_num: int = int(t_info["tier"])
		var is_unlocked: bool = bool(t_info["unlocked"])
		var title_s: String = str(t_info["title"])
		var btn_lbl: String = tr("ui_arena_enter_free") if is_unlocked else "Terkunci"
		var arena_meta: Dictionary = {
			"kind_label": "Gelanggang",
			"price_mode": "free" if is_unlocked else "unavailable",
			"eff_price": 0,
			"base_price": 0,
			"is_discount": false,
			"can_afford": is_unlocked,
			"delta_text": "Hadiah Menang Emas & EXP",
			"delta_sign": 1 if is_unlocked else 0,
			"desc": str(t_info["desc"]),
			"sub": "Biaya masuk: Gratis" if is_unlocked else "Selesaikan Kelas Juara / 2 bos",
			"sub_col": COL_GAIN if is_unlocked else COL_LOSS,
		}
		_add_row(
			t_info["icon"] as StringName,
			title_s,
			btn_lbl,
			not is_unlocked,
			func() -> void: _on_start_arena_trial(tier_num, 0),
			arena_meta
		)


func _on_start_arena_trial(tier: int, fee: int) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.gold < fee:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
		return
	if fee > 0:
		gs.gold -= fee
	gs.stamina = gs.max_stamina
	if EventsBus.ref != null:
		gs.set_flag(&"arena_trial_pending", tier)
		EventsBus.ref.player_stats_changed.emit()
	else:
		gs.set_flag(&"arena_trial_pending", tier)
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"coin")
	_close()
	if SceneService.ref != null:
		SceneService.ref.change_map("res://maps/interiors/arena.tscn", &"default", true)


func _add_row(id: StringName, title: String, btn_text: String, disabled: bool, on_press: Callable, meta: Dictionary = {}) -> void:
	var row_idx: int = _row_entries.size()
	var card: GrimoireCard = GrimoireCard.new()
	card.ink_seed = row_idx * 17 + absi(title.hash()) % 97
	card.set_card_padding(8.0, 5.5)
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL

	var row: HBoxContainer = HBoxContainer.new()
	row.add_theme_constant_override("separation", 6)
	row.add_child(GrimoireCard.make_floating_icon(InventoryMenu.icon_for(id), Vector2(24, 24)))

	var txt_col: VBoxContainer = VBoxContainer.new()
	txt_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	txt_col.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	txt_col.add_theme_constant_override("separation", 0)

	var lbl: Label = Label.new()
	lbl.theme_type_variation = &"HeadLabel"
	lbl.text = title
	lbl.clip_text = true
	lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	txt_col.add_child(lbl)

	var sub_txt: String = str(meta.get("sub", ""))
	if not sub_txt.is_empty():
		var sub_lbl: Label = Label.new()
		sub_lbl.text = sub_txt
		sub_lbl.clip_text = true
		sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		var sub_col: Color = meta.get("sub_col", COL_MUTED) as Color
		sub_lbl.add_theme_color_override("font_color", sub_col)
		txt_col.add_child(sub_lbl)
	row.add_child(txt_col)

	var btn: Button = Button.new()
	btn.text = btn_text
	btn.disabled = disabled
	btn.focus_mode = Control.FOCUS_NONE
	btn.clip_text = true
	btn.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	btn.custom_minimum_size = Vector2(78, 20)
	btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	if not _row_btn_styles.is_empty():
		for st: String in _row_btn_styles.keys():
			btn.add_theme_stylebox_override(st, _row_btn_styles[st] as StyleBox)
	btn.mouse_entered.connect(func() -> void: _select_row(row_idx, false))
	if on_press.is_valid():
		btn.pressed.connect(func() -> void:
			_select_row(row_idx, false)
			on_press.call()
		)
	row.add_child(btn)
	card.add_child(row)
	card.gui_input.connect(func(ev: InputEvent) -> void: _on_row_card_input(ev, row_idx))
	list_box.add_child(card)

	var rec: Dictionary = meta.duplicate()
	rec["id"] = id
	rec["title"] = title
	rec["btn_text"] = btn_text
	rec["disabled"] = disabled
	rec["on_press"] = on_press
	rec["card"] = card
	_row_entries.append(rec)


func _on_row_card_input(event: InputEvent, idx: int) -> void:
	if event is InputEventMouseButton:
		var mb: InputEventMouseButton = event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT and mb.pressed:
			_select_row(idx, true)
			accept_event()
	elif event is InputEventScreenTouch:
		var st: InputEventScreenTouch = event as InputEventScreenTouch
		if st.pressed:
			_select_row(idx, true)
			accept_event()


func _add_empty_card() -> void:
	var card: PanelContainer = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	card.theme_type_variation = &"ParchmentPanel"
	var lbl: Label = Label.new()
	lbl.text = "Belum ada barang yang dapat dijual." if _mode == "sell" else "Tidak ada barang tersedia."
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl.add_theme_color_override("font_color", COL_MUTED)
	card.add_child(lbl)
	list_box.add_child(card)


func _clear_inspector() -> void:
	inspect_icon.texture = null
	inspect_name.text = tr("ui_shop_sell") if _mode == "sell" else tr("ui_shop_buy")
	inspect_kind.text = "Tas" if _mode == "sell" else "Lapak"
	inspect_price.text = "Tidak ada barang terjual" if _mode == "sell" else "Lapak kosong"
	inspect_price.add_theme_color_override("font_color", COL_MUTED)
	inspect_delta.text = ""
	inspect_desc.text = "Barang rampasan, hasil tambang, atau perlengkapan lebih dapat dijual di sini." if _mode == "sell" else "Pilih barang lain untuk melihat keterangan."
	inspect_action_btn.text = tr("ui_shop_sell") if _mode == "sell" else tr("ui_shop_buy")
	inspect_action_btn.disabled = true
	inspect_action_btn.visible = false


func _select_row(idx: int, play_sfx: bool = false) -> void:
	if _row_entries.is_empty():
		_clear_inspector()
		return
	var clamped: int = clampi(idx, 0, _row_entries.size() - 1)
	if play_sfx and clamped != _selected_idx and AudioService.ref != null:
		AudioService.ref.play_ui_id(&"ui_click")
	_selected_idx = clamped
	for i: int in _row_entries.size():
		var rec: Dictionary = _row_entries[i]
		var card: PanelContainer = rec.get("card", null) as PanelContainer
		if card == null or not is_instance_valid(card):
			continue
		var is_sel: bool = i == _selected_idx
		if card is GrimoireCard:
			(card as GrimoireCard).set_highlighted(is_sel)
		else:
			card.theme_type_variation = &"SlotPanel" if is_sel else &"ParchmentPanel"
			var sb: StyleBox = _card_style_sel if is_sel else _card_style_normal
			if sb != null:
				card.add_theme_stylebox_override("panel", sb)

	var sel: Dictionary = _row_entries[_selected_idx]
	var sel_id: StringName = sel.get("id", &"") as StringName
	inspect_icon.texture = InventoryMenu.icon_for(sel_id)
	inspect_name.text = str(sel.get("title", ""))
	inspect_kind.text = str(sel.get("kind_label", ""))

	var p_mode: String = str(sel.get("price_mode", "buy"))
	var eff_p: int = int(sel.get("eff_price", 0))
	var base_p: int = int(sel.get("base_price", eff_p))
	var can_af: bool = bool(sel.get("can_afford", true))
	var is_disc: bool = bool(sel.get("is_discount", false))
	inspect_price.text = format_price_summary(p_mode, eff_p, base_p, can_af, is_disc)
	var price_col: Color = COL_GAIN if (p_mode == "sell" or p_mode == "bounty" or (can_af and (is_disc or p_mode == "free"))) else (COL_INK if can_af else COL_LOSS)
	inspect_price.add_theme_color_override("font_color", price_col)

	var d_sign: int = int(sel.get("delta_sign", 0))
	inspect_delta.text = str(sel.get("delta_text", ""))
	inspect_delta.visible = not inspect_delta.text.is_empty()
	var d_col: Color = COL_GAIN if d_sign > 0 else (COL_LOSS if d_sign < 0 else COL_MUTED)
	inspect_delta.add_theme_color_override("font_color", d_col)

	inspect_desc.text = str(sel.get("desc", ""))
	inspect_action_btn.text = str(sel.get("btn_text", ""))
	inspect_action_btn.disabled = bool(sel.get("disabled", false))
	inspect_action_btn.visible = true

	var sel_card: PanelContainer = sel.get("card", null) as PanelContainer
	if scroll_box != null and sel_card != null and is_instance_valid(sel_card) and sel_card.is_inside_tree():
		scroll_box.ensure_control_visible(sel_card)


func _move_selection(delta: int) -> void:
	if _row_entries.is_empty():
		return
	var next_idx: int = clampi(_selected_idx + delta, 0, _row_entries.size() - 1)
	if next_idx != _selected_idx:
		_select_row(next_idx, true)


func _activate_selected_row() -> void:
	if _row_entries.is_empty() or _selected_idx < 0 or _selected_idx >= _row_entries.size():
		return
	var rec: Dictionary = _row_entries[_selected_idx]
	if bool(rec.get("disabled", false)):
		return
	var cb: Callable = rec.get("on_press", Callable()) as Callable
	if cb.is_valid():
		cb.call()


func is_regular_market_shop() -> bool:
	return not (_shop_id in [&"city_auction", &"mercenary_bounty", &"arena_master", &"caravan"])


func is_market_discount_active(gs: GameStateStore) -> bool:
	return gs != null and is_regular_market_shop() and gs.is_market_day()


func effective_buy_price(gs: GameStateStore, id: StringName) -> int:
	var base: int = ItemDatabase.buy_price(id)
	if base <= 0:
		return 0
	if is_market_discount_active(gs):
		return maxi(1, roundi(float(base) * 0.85))
	return base


func _on_buy(id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var price: int = effective_buy_price(gs, id)
	var bought: bool = gs.buy_entry_discounted(id, price, 1) if is_market_discount_active(gs) else gs.buy_entry(id)
	if bought:
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_bought") % [ItemDatabase.display_name(id), price])
	else:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
	_rebuild()


func _on_caravan_ride(to_city: bool) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null or gs.gold < CARAVAN_FARE:
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_no_gold"))
		return
	gs.gold -= CARAVAN_FARE
	gs.stamina = gs.max_stamina
	if EventsBus.ref != null:
		EventsBus.ref.player_stats_changed.emit()
	if AudioService.ref != null:
		AudioService.ref.play_sfx_id(&"coin")
	var dest_map: String = "res://maps/kgate.tscn" if to_city else "res://maps/village.tscn"
	var msg_txt: String = tr("msg_caravan_arrived_city") if to_city else tr("msg_caravan_arrived_village")
	_close()
	if SceneService.ref != null:
		SceneService.ref.change_map(dest_map, &"default", true)
	if EventsBus.ref != null:
		EventsBus.ref.notification_requested.emit(msg_txt)


func _on_sell(id: StringName) -> void:
	var gs: GameStateStore = GameStateStore.ref
	if gs == null:
		return
	var sp: int = ItemDatabase.sell_price(id)
	if gs.sell_entry(id):
		if AudioService.ref != null:
			AudioService.ref.play_sfx_id(&"coin")
		if EventsBus.ref != null:
			EventsBus.ref.notification_requested.emit(tr("msg_sold") % [ItemDatabase.display_name(id), sp])
	_rebuild()

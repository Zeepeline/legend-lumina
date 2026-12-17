class_name ComboDatabase
extends RefCounted
## Susunan lama tetap disimpan agar pilihan pemain tidak hilang.
const FINISHER_SLOT: int = 3
const DEFAULT_FINISHER: StringName = &"bangkit"
const RULES = preload("res://core/kombo.json")
const V31_TRACKS = preload("res://assets/rig_3d_v2/v3_jurus/gerak_v31.json")
## Sel efek elemen mengikuti tubuh. Atlas lama mengikuti titik awal jurus.
const ELEMENT_ORIGIN := Vector2(52.0, 64.0)
const ELEMENT_DIR: String = "res://assets/rig_3d_v2/v3_jurus/elemen/"
const DEFAULT_BASIC: StringName = &"lumina"
enum StyleTab { BASIC, CLASSIC, V31, FINISHER }
const REGULAR_STYLES: Array[StringName] = [&"ragam_tombak", &"ragam_pedang", &"ragam_kapak", &"ragam_palu", &"ragam_petinju", &"lumina", &"tinju", &"silat", &"angin", &"pendekar", &"kilas"]
const CLASSIC_STYLES: Array[StringName] = [
	&"klasik_gesit", &"klasik_akrobat", &"klasik_pendekar",
	&"klasik_kilat", &"klasik_langit", &"klasik_naga",
	&"klasik_gema", &"klasik_meteor", &"klasik_bangkit",
]
const V31_STYLES: Array[StringName] = [&"v31_gesit", &"v31_akrobat", &"v31_lumina"]
const BASIC_STYLES: Array[StringName] = REGULAR_STYLES + CLASSIC_STYLES + V31_STYLES
const FINISHERS: Array[StringName] = [&"ragam_tombak_4", &"ragam_pedang_4", &"ragam_kapak_4", &"ragam_palu_4", &"ragam_petinju_4", &"kilat", &"langit", &"naga", &"gema", &"meteor", &"bangkit", &"sabit", &"topan", &"gerhana", &"komet", &"sanca", &"pasang"]
const STEP_COSTS: Array[int] = [8, 10, 12, 20]
const SLOT_COUNT: int = 4
const BUDGET: int = 54
const BASE_COST: float = 8.0

const KIND_OPENER: StringName = &"opener"
const KIND_LINK: StringName = &"link"
const KIND_CLOSER: StringName = &"closer"

const MOVES: Array[Dictionary] = [
	{
		"id": &"gesit",
		"name_key": "combo_gesit",
		"desc_key": "combo_gesit_desc",
		"kind": KIND_OPENER,
		"cost": 8,
		"step": 1,
		"lunge_mult": 1.0,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_gesit.png"),
	},
	{
		"id": &"kilat",
		"name_key": "combo_kilat",
		"desc_key": "combo_kilat_desc",
		"kind": KIND_LINK,
		"cost": 10,
		"step": 2,
		"lunge_mult": 1.9,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_kilat.png"),
	},
	{
		"id": &"naga",
		"name_key": "combo_naga",
		"desc_key": "combo_naga_desc",
		"kind": KIND_LINK,
		"cost": 16,
		"step": 3,
		"lunge_mult": 1.15,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_naga.png"),
	},
	{
		"id": &"akrobat",
		"name_key": "combo_akrobat",
		"desc_key": "combo_akrobat_desc",
		"kind": KIND_LINK,
		"cost": 12,
		"step": 4,
		"lunge_mult": 0.8,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_akrobat.png"),
	},
	{
		"id": &"langit",
		"name_key": "combo_langit",
		"desc_key": "combo_langit_desc",
		"kind": KIND_LINK,
		"cost": 14,
		"step": 4,
		"lunge_mult": 1.45,
		"unlock_level": 2,
		"icon": preload("res://assets/art/ui/combo/combo_langit.png"),
	},
	{
		"id": &"pendekar",
		"name_key": "combo_pendekar",
		"desc_key": "combo_pendekar_desc",
		"kind": KIND_LINK,
		"cost": 14,
		"step": 3,
		"lunge_mult": 0.95,
		"unlock_level": 3,
		"icon": preload("res://assets/art/ui/combo/combo_pendekar.png"),
	},
	{
		"id": &"gema",
		"name_key": "combo_gema",
		"desc_key": "combo_gema_desc",
		"kind": KIND_CLOSER,
		"cost": 18,
		"step": 5,
		"lunge_mult": 1.3,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_gema.png"),
	},
	{
		"id": &"meteor",
		"name_key": "combo_meteor",
		"desc_key": "combo_meteor_desc",
		"kind": KIND_CLOSER,
		"cost": 20,
		"step": 5,
		"lunge_mult": 0.6,
		"unlock_level": 5,
		"icon": preload("res://assets/art/ui/combo/combo_meteor.png"),
	},
	{
		"id": &"bangkit",
		"name_key": "combo_bangkit",
		"desc_key": "combo_bangkit_desc",
		"kind": KIND_CLOSER,
		"cost": 20,
		"step": 5,
		"lunge_mult": 1.0,
		"unlock_level": 1,
		"icon": preload("res://assets/art/ui/combo/combo_bangkit.png"),
	},
]


const STYLE_ICONS: Dictionary = {
	&"ragam_tombak_4": preload("res://assets/art/ui/combo/ragam_tombak_4.png"),
	&"ragam_pedang_4": preload("res://assets/art/ui/combo/ragam_pedang_4.png"),
	&"ragam_kapak_4": preload("res://assets/art/ui/combo/ragam_kapak_4.png"),
	&"ragam_palu_4": preload("res://assets/art/ui/combo/ragam_palu_4.png"),
	&"ragam_petinju_4": preload("res://assets/art/ui/combo/ragam_petinju_4.png"),
	&"pasang": preload("res://assets/art/ui/combo/combo_pasang.png"),
	&"sabit": preload("res://assets/art/ui/combo/combo_sabit.png"),
	&"topan": preload("res://assets/art/ui/combo/combo_topan.png"),
	&"gerhana": preload("res://assets/art/ui/combo/combo_gerhana.png"),
	&"komet": preload("res://assets/art/ui/combo/combo_komet.png"),
	&"sanca": preload("res://assets/art/ui/combo/combo_sanca.png"),
}


static func styles_for(tab: StyleTab) -> Array[StringName]:
	if tab == StyleTab.V31:
		return V31_STYLES
	if tab == StyleTab.FINISHER:
		return FINISHERS
	return CLASSIC_STYLES if tab == StyleTab.CLASSIC else REGULAR_STYLES


static func basic_tab(id: StringName) -> StyleTab:
	if id in V31_STYLES:
		return StyleTab.V31
	return StyleTab.CLASSIC if id in CLASSIC_STYLES else StyleTab.BASIC


const BASIC_ICONS: Dictionary = {
	&"ragam_tombak": preload("res://assets/art/ui/combo/ragam_tombak.png"),
	&"ragam_pedang": preload("res://assets/art/ui/combo/ragam_pedang.png"),
	&"ragam_kapak": preload("res://assets/art/ui/combo/ragam_kapak.png"),
	&"ragam_palu": preload("res://assets/art/ui/combo/ragam_palu.png"),
	&"ragam_petinju": preload("res://assets/art/ui/combo/ragam_petinju.png"),
	&"lumina": preload("res://assets/art/ui/combo/combo_gesit.png"),
	&"tinju": preload("res://assets/art/ui/combo/base_tinju.png"),
	&"silat": preload("res://assets/art/ui/combo/base_silat.png"),
	&"angin": preload("res://assets/art/ui/combo/base_angin.png"),
	&"pendekar": preload("res://assets/art/ui/combo/base_pendekar.png"),
	&"kilas": preload("res://assets/art/ui/combo/base_kilas.png"),
	&"klasik_gesit": preload("res://assets/art/ui/combo/combo_gesit.png"),
	&"klasik_akrobat": preload("res://assets/art/ui/combo/combo_akrobat.png"),
	&"klasik_pendekar": preload("res://assets/art/ui/combo/combo_pendekar.png"),
	&"klasik_kilat": preload("res://assets/art/ui/combo/combo_kilat.png"),
	&"klasik_langit": preload("res://assets/art/ui/combo/combo_langit.png"),
	&"klasik_naga": preload("res://assets/art/ui/combo/combo_naga.png"),
	&"klasik_gema": preload("res://assets/art/ui/combo/combo_gema.png"),
	&"klasik_meteor": preload("res://assets/art/ui/combo/combo_meteor.png"),
	&"klasik_bangkit": preload("res://assets/art/ui/combo/combo_bangkit.png"),
	&"v31_gesit": preload("res://assets/art/ui/combo/combo_gesit.png"),
	&"v31_akrobat": preload("res://assets/art/ui/combo/combo_akrobat.png"),
	&"v31_lumina": preload("res://assets/art/ui/combo/base_v31_lumina.png"),
}


static func style_icon(id: StringName, tab: StyleTab) -> Texture2D:
	if tab != StyleTab.FINISHER and BASIC_ICONS.has(id):
		return BASIC_ICONS[id] as Texture2D
	var clip: StringName = id
	if tab == StyleTab.CLASSIC:
		clip = StringName(String(id).trim_prefix("klasik_"))
	elif tab != StyleTab.FINISHER:
		clip = attack_chain(DEFAULT_FINISHER, id)[0]
	return get_move(clip).get("icon") as Texture2D


static func attack_chain(finisher: StringName, basic: StringName = DEFAULT_BASIC) -> Array[StringName]:
	var result: Array[StringName] = []
	var key: String = String(basic if basic in BASIC_STYLES else DEFAULT_BASIC)
	for move: Dictionary in RULES.data.dasar[key]:
		result.append(StringName(move.klip))
	result.append(finisher if finisher in FINISHERS else DEFAULT_FINISHER)
	return result


static func area_radius(id: StringName) -> float:
	return float(RULES.data.pamungkas[String(id)].get("radius", 0.0))


static func anim_for(id: StringName) -> String:
	return "combo_%s" % id


static func default_chain() -> Array[StringName]:
	return [&"gesit", &"kilat", &"naga", &"gema"]


static func get_move(id: StringName) -> Dictionary:
	if String(id).begins_with("ragam_"):
		var style := StringName(String(id).rsplit("_", true, 1)[0])
		var slot := int(String(id).right(1)) - 1
		if slot < 0 or slot >= SLOT_COUNT or not BASIC_ICONS.has(style):
			return {}
		var last := slot == FINISHER_SLOT
		var icon_tex: Texture2D = (STYLE_ICONS[id] as Texture2D) if STYLE_ICONS.has(id) else (BASIC_ICONS[style] as Texture2D)
		return {"id": id, "name_key": "combo_" + String(id), "icon": icon_tex,
			"kind": KIND_CLOSER if last else (KIND_OPENER if slot == 0 else KIND_LINK),
			"step": 5 if last else slot + 1, "cost": STEP_COSTS[slot], "unlock_level": 1}
	if id == &"lumina":
		return {"id": id, "name_key": "base_v31_lumina", "icon": _lumina_icon(),
			"kind": KIND_OPENER, "step": 1, "cost": STEP_COSTS[0], "unlock_level": 1}
	if STYLE_ICONS.has(id):
		return {"id": id, "name_key": "combo_" + String(id), "icon": STYLE_ICONS[id],
			"kind": KIND_CLOSER, "step": 5, "cost": STEP_COSTS[FINISHER_SLOT], "unlock_level": 1}
	for m: Dictionary in MOVES:
		if m["id"] == id:
			return m
	# Ikon gaya di Jurnal dan HUD tetap mengikuti jenis serangannya.
	const ICON_MOVES := {"tinju": &"gesit", "silat": &"naga", "angin": &"akrobat",
		"pendekar": &"pendekar", "kilas": &"kilat"}
	for style: String in ICON_MOVES:
		var moves: Array = RULES.data.dasar[style]
		for index: int in moves.size():
			if moves[index].klip == String(id):
				var icon_move: Dictionary = get_move(ICON_MOVES[style])
				return {"id": id, "name_key": "base_" + style, "icon": icon_move.icon,
					"kind": KIND_OPENER if index == 0 else KIND_LINK, "step": index + 1,
					"cost": STEP_COSTS[index], "unlock_level": 1}
	return {}


static var _v31_icon: AtlasTexture


static func _lumina_icon() -> AtlasTexture:
	if _v31_icon == null:
		_v31_icon = AtlasTexture.new()
		_v31_icon.atlas = preload("res://assets/rig_3d_v2/v3_jurus/arka_lumina.png")
		_v31_icon.region = Rect2(10 * 80 + 16, 6 * 80 + 14, 48, 48)
	return _v31_icon


## Pembulatan sama dengan Math.round pada panggung asli, termasuk nilai negatif.
static func v31_root(track: Array, frame: int) -> Vector3:
	var v: Array = track[frame]
	var floor_y: float = floorf(float(v[1]) + 0.5)
	return Vector3(floorf(float(v[0]) + 0.5), floor_y, floor_y - floorf(float(v[1]) - float(v[2]) + 0.5))


static func is_unlocked(id: StringName, level: int) -> bool:
	var m: Dictionary = get_move(id)
	return not m.is_empty() and level >= int(m["unlock_level"])


## Jurus yang terisi, berurutan, tanpa slot kosong.
static func active_chain(slots: Array[StringName]) -> Array[StringName]:
	var out: Array[StringName] = []
	for id: StringName in slots:
		if id != &"" and not get_move(id).is_empty():
			out.append(id)
	return out


static func total_cost(slots: Array[StringName]) -> int:
	var total: int = 0
	for id: StringName in active_chain(slots):
		total += int(get_move(id)["cost"])
	return total


## Pengali biaya stamina senjata untuk jurus ini (Gesit = 1×).
static func stamina_scale(id: StringName) -> float:
	var m: Dictionary = get_move(id)
	if m.is_empty():
		return 1.0
	return float(m["cost"]) / BASE_COST


## Kunci lokalisasi alasan penolakan bila `id` dipasang di slot `idx`; "" bila boleh.
## `id == &""` berarti mengosongkan slot.
static func slot_error(slots: Array[StringName], idx: int, id: StringName, level: int) -> String:
	if idx < 0 or idx >= SLOT_COUNT:
		return "combo_err_slot"
	if id == &"":
		return "combo_err_first_empty" if idx == 0 else ""
	var m: Dictionary = get_move(id)
	if m.is_empty():
		return "combo_err_slot"
	if not is_unlocked(id, level):
		return "combo_err_locked"
	var kind: StringName = m["kind"] as StringName
	if idx == 0 and kind != KIND_OPENER:
		return "combo_err_opener_first"
	if idx > 0 and kind == KIND_OPENER:
		return "combo_err_opener_only_first"
	if kind == KIND_CLOSER and idx != SLOT_COUNT - 1:
		return "combo_err_closer_last"
	for j: int in slots.size():
		if j != idx and slots[j] == id:
			return "combo_err_duplicate"
	var trial: Array[StringName] = slots.duplicate()
	trial[idx] = id
	if total_cost(trial) > BUDGET:
		return "combo_err_budget"
	return ""


## Rapikan data simpanan: buang jurus tak dikenal/terkunci/melanggar aturan; kembali ke bawaan bila rusak.
static func sanitize(raw: Variant, level: int) -> Array[StringName]:
	var out: Array[StringName] = []
	for _i: int in SLOT_COUNT:
		out.append(&"")
	if not (raw is Array):
		return default_chain()
	var arr: Array = raw as Array
	for i: int in mini(arr.size(), SLOT_COUNT):
		var id: StringName = StringName(str(arr[i]))
		if id != &"" and slot_error(out, i, id, level).is_empty():
			out[i] = id
	if out[0] == &"":
		return default_chain()
	return out


static func element_atlas(clip: String, is_basic: bool = false) -> String:
	if is_basic:
		var basic_base: String = ELEMENT_DIR + "arka_dasar_" + clip
		if ResourceLoader.exists(basic_base + "_belakang.png") and ResourceLoader.exists(basic_base + "_depan.png"):
			return basic_base
	var base: String = ELEMENT_DIR + "arka_" + clip
	if ResourceLoader.exists(base + "_belakang.png") and ResourceLoader.exists(base + "_depan.png"):
		return base
	return ""

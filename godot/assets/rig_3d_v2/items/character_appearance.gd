class_name CharacterAppearance
extends Resource
## Busana satu karakter V2: item + warna per slot. Murni data, bisa disimpan di save game.
## Senjata tidak termasuk; senjata mengikuti equipped_weapon_id / PixelKitRig.weapon_id.

const SLOTS: PackedStringArray = ["hair", "top", "bottom", "boots"]

## slot -> id item V2 (mis. "top_tunic"); slot kosong tidak punya kunci.
@export var items: Dictionary = {}
## slot -> kunci palet di palettes.json.
@export var colors: Dictionary = {}
## Kunci di body_tones.json; kosong = kulit/mata dasar. Tidak ikut disimpan di save.
@export var skin: String = ""
@export var eyes: String = ""


## cfg berformat preset: {"top": "tunic", "top_color": "forest", ...}.
static func from_config(cfg: Dictionary) -> CharacterAppearance:
	var out: CharacterAppearance = CharacterAppearance.new()
	for slot: String in SLOTS:
		var d: V2ItemDef = V2ItemCatalog.find(slot, str(cfg.get(slot, "")))
		if d != null:
			out.wear(str(d.id), str(cfg.get(slot + "_color", "")))
	out.skin = str(cfg.get("skin", ""))
	out.eyes = str(cfg.get("eyes", ""))
	return out


## Baca dari save. Slot yang hilang atau itemnya tidak dikenal memakai isi `fallback`.
static func from_dict(data: Dictionary, fallback: CharacterAppearance) -> CharacterAppearance:
	var out: CharacterAppearance = fallback.copy()
	for slot: String in SLOTS:
		var entry: Variant = data.get(slot, null)
		if not entry is Dictionary:
			continue
		var item_id: String = str((entry as Dictionary).get("item", ""))
		if item_id == "":
			out.remove(slot)
			continue
		var d: V2ItemDef = V2ItemCatalog.get_def(item_id)
		if d != null and d.slot == slot:
			out.wear(item_id, str((entry as Dictionary).get("color", "")))
	return out


func to_dict() -> Dictionary:
	var out: Dictionary = {}
	for slot: String in SLOTS:
		out[slot] = {"item": item_in(slot), "color": color_in(slot)}
	return out


## Pasang item ke slotnya sendiri. Warna kosong/tidak dikenal = warna default item.
func wear(item_id: String, color_id: String = "") -> bool:
	var d: V2ItemDef = V2ItemCatalog.get_def(item_id)
	if d == null or not SLOTS.has(d.slot):
		return false
	items[d.slot] = item_id
	colors[d.slot] = color_id if V2ItemCatalog.has_palette(color_id) else d.default_color
	return true


func remove(slot: String) -> bool:
	colors.erase(slot)
	return items.erase(slot)


func item_in(slot: String) -> String:
	return str(items.get(slot, ""))


func color_in(slot: String) -> String:
	return str(colors.get(slot, ""))


func copy() -> CharacterAppearance:
	var out: CharacterAppearance = CharacterAppearance.new()
	out.items = items.duplicate()
	out.colors = colors.duplicate()
	out.skin = skin
	out.eyes = eyes
	return out


func same_as(other: CharacterAppearance) -> bool:
	return (other != null and items == other.items and colors == other.colors
			and skin == other.skin and eyes == other.eyes)

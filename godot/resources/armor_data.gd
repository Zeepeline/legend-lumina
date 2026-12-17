class_name ArmorData
extends Resource

@export var id: StringName = &"cloth_tunic"
@export var name_key: String = ""
@export var description_key: String = ""
@export var defense_bonus: int = 0
@export var max_hp_bonus: int = 0
@export var magic_bonus: int = 0
@export var price: int = 0
@export var sell_price: int = 0
## Item busana V2 yang tampil saat zirah ini dipakai (mis. &"top_iron_armor"). Kosong = pakaian karakter sendiri.
@export var visual_item: StringName = &""
## Kunci palet di palettes.json; kosong = warna default item.
@export var visual_color: String = ""
## Slot tambahan untuk set full armor, mis. {"hair": ["hair_greathelm", "damar_crimson_helm"], "boots": ["boots_greaves", "steel"], "bottom": ["bottom_pants", "iron_charcoal"]}.
@export var visual_extras: Dictionary = {}

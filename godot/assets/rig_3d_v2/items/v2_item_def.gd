@tool
class_name V2ItemDef
extends Resource
## Definisi satu item busana V2 (rambut/atasan/bawahan/sepatu/senjata layer): data murni.
## Menambah item = buat file .tres di items/defs/ + skrip bentuk di tools/v2_items/shapes/, lalu bake item itu.

const SLOTS: PackedStringArray = ["hair", "top", "bottom", "boots", "weapon"]

## ID unik = nama file sheet: "<slot>_<style>", mis. "top_tunic" -> layers/top_tunic_walk_8dir.png.
@export var id: StringName = &""
@export_enum("hair", "top", "bottom", "boots", "weapon") var slot: String = "top"
## Nama gaya yang dipakai runtime (hair_style/top_style/...), mis. "tunic".
@export var style: String = ""
@export var display_name: String = ""
## Palet default (kunci di palettes.json) saat item dipakai tanpa warna khusus.
@export var default_color: String = ""
## Urutan tampil & bake di dalam slot.
@export var order: int = 0

@export_group("Render")
## Sheet dipecah depan/belakang tubuh (rambut panjang, kuncir, senjata).
@export var split_back: bool = false
## Loco (idle/walk/run) boleh dicerminkan dari 5 arah; item asimetris harus false.
@export var mirror_loco: bool = false
## Ikut dibake untuk animasi aksi (pukulan, harian, dsb).
@export var bake_in_actions: bool = true
## Slot lain yang disembunyikan saat item ini dipakai (mis. jubah panjang menutup bawahan).
@export var hides_slots: PackedStringArray = []

@export_group("Bake")
## Skrip bentuk 3D (hanya dipakai tool bake, tidak dimuat runtime).
@export_file("*.gd") var shape_path: String = ""


func layer_path(dir: String, anim: String, part: String = "") -> String:
	# part: "" untuk sheet tunggal, "front"/"back" untuk item split_back.
	var mid: String = ("_" + part) if part != "" else ""
	return "%s%s%s_%s_8dir.png" % [dir, id, mid, anim]

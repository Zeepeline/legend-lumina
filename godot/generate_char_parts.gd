@tool
extends SceneTree # Jalankan: godot --headless --path godot --script res://generate_char_parts.gd

# Palet 16 Warna (Hue-Shifted, mengikuti referensi 32x48 3/4 top-down)
const P: Dictionary = {
	".": Color(0, 0, 0, 0),          # Transparan
	"O": Color("#141013"),           # Outline luar gelap
	"o": Color("#2b242c"),           # Outline dalam / mata / alis
	"w": Color("#f5f0e6"),           # Putih mata / kilau
	"s": Color("#f7cfa4"),           # Kulit highlight
	"S": Color("#e0a97c"),           # Kulit base
	"d": Color("#b87b56"),           # Kulit shadow 1
	"D": Color("#874e3d"),           # Kulit shadow 2
	"h": Color("#7c828c"),           # Rambut highlight
	"H": Color("#565b66"),           # Rambut base
	"k": Color("#383c47"),           # Rambut shadow
	"t": Color("#e3ddd0"),           # Baju highlight
	"T": Color("#c2baa6"),           # Baju base
	"u": Color("#948b7a"),           # Baju shadow 1
	"U": Color("#696055"),           # Baju shadow 2
	"p": Color("#635954"),           # Celana highlight
	"P": Color("#473f3c"),           # Celana base
	"b": Color("#6e4b3a"),           # Sepatu / sabuk highlight
	"B": Color("#4a3126"),           # Sepatu / sabuk base
	"z": Color("#2b1c18"),           # Sepatu / celana shadow gelap
}


func _init() -> void:
	var img: Image = Image.create_empty(160, 192, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# =========================================================================
	# BARIS 0: HEAD (5 Arah: 0=S, 1=SW, 2=W, 3=NW, 4=N) — 14x14 px
	# =========================================================================
	# 0: South (Depan)
	_stamp(img, 0, 0, [
		"....OOOOOO....",
		"..OOhHHHHhOO..",
		".OhHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHHkkkkkkHkO.",
		".OHksssssskHO.",
		"OOSsSSSSSSsSOO",
		"OOSooSssSooSOO",
		".OSwOSssSOwSO.",
		".OOSsSSSSsSOO.",
		"..OSdSSSSdSO..",
		"..OODddddDOO..",
		"....OODDOO....",
		".....OOOO.....",
	])
	# 1: South-West (3/4 Depan-Kiri)
	_stamp(img, 1, 0, [
		"....OOOOOO....",
		"..OOhHHHHhOO..",
		".OhHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHkkkkHHHkkO.",
		".OkssssskHHkO.",
		".OSsSSSSSkHkOO",
		".OSoSssSoSHSOO",
		".OwOSssOwSHSO.",
		".OSsSSSSsSkOO.",
		"..OdSSSSdSkO..",
		"..OODdddDkO...",
		"....OODDOO....",
		".....OOOO.....",
	])
	# 2: West (Samping Kiri)
	_stamp(img, 2, 0, [
		"....OOOOOO....",
		"..OOhHHHHhOO..",
		".OhHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OkskHHHHHHkO.",
		".OSskHHHHHHkO.",
		".OSsSkHHHkHkO.",
		"OOSoSSkHSkHkO.",
		".OSwSSkHdkHkO.",
		".OSSSSkHHkkO..",
		"..OdSSSkkkO...",
		"...OODddkO....",
		"....OODDO.....",
		".....OOO......",
	])
	# 3: North-West (3/4 Belakang-Kiri)
	_stamp(img, 3, 0, [
		"....OOOOOO....",
		"..OOhHHHHhOO..",
		".OhHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OSkHHHHHHHkOO",
		".OSkHHHHHHHkSO",
		".ODkHHHHHHHkSO",
		"..OkHHHHHHkkO.",
		"..OdkkkkkkkO..",
		"...OODkkkkO...",
		"....OODDOO....",
		".....OOOO.....",
	])
	# 4: North (Belakang)
	_stamp(img, 4, 0, [
		"....OOOOOO....",
		"..OOhHHHHhOO..",
		".OhHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		".OHHHHHHHHHkO.",
		"OOkHHHHHHHHkOO",
		"OOSkHHHHHHkSOO",
		".ODkHHHHHHkDO.",
		"..OkkkkkkkkO..",
		"..OOkkkkkkOO..",
		"...OODddDOO...",
		"....OODDOO....",
		".....OOOO.....",
	])

	# =========================================================================
	# BARIS 1: TORSO (5 Arah) — 12x11 px (Tank top + leher + sabuk)
	# =========================================================================
	var torso_s: Array[String] = [
		"..OOdSSdOO..",
		".OTtdSSdtTO.",
		".OTtOddOtTO.",
		".OTttttttTO.",
		".OTTTTTTTuO.",
		".OTTTTTuuUO.",
		"..OTTTuuuO..",
		"..OuuuuUUO..",
		"..OBbbbbBO..",
		"..OPpPPpPO..",
		"...OOOOOO...",
	]
	var torso_sw: Array[String] = [
		"..OOdSdOOO..",
		".OTtdSddtTO.",
		".OTtOddOtTO.",
		".OTttttttTO.",
		".OTTTTTTTuO.",
		".OTTTTTuuUO.",
		"..OTTTuuuO..",
		"..OuuuuUUO..",
		"..OBbbbbBO..",
		"..OPpPPpPO..",
		"...OOOOOO...",
	]
	var torso_w: Array[String] = [
		"...OOdSOO...",
		"..OTtOtTO...",
		"..OTttTTuO..",
		"..OTTTTTuO..",
		"..OTTTTuUO..",
		"..OTTTuuUO..",
		"..OuuuUUUO..",
		"..OuuuuUUO..",
		"..OBbbbBBO..",
		"..OPpPPzPO..",
		"...OOOOOO...",
	]
	var torso_nw: Array[String] = [
		"...OOOOOO...",
		"..OTttttTO..",
		".OTttttttTO.",
		".OTTTTTTTuO.",
		".OTTTTTuuUO.",
		".OTTTTuuuUO.",
		"..OuuuUUUO..",
		"..OuuuuUUO..",
		"..OBbbbbBO..",
		"..OPpPPpPO..",
		"...OOOOOO...",
	]
	var torso_n: Array[String] = [
		"...OOOOOO...",
		"..OTttttTO..",
		".OTttttttTO.",
		".OTTTTTTTuO.",
		".OTTTTTuuUO.",
		".OTTTTuuuUO.",
		"..OuuuUUUO..",
		"..OuuuuUUO..",
		"..OBbbbbBO..",
		"..OPpPPpPO..",
		"...OOOOOO...",
	]
	_stamp(img, 0, 1, torso_s)
	_stamp(img, 1, 1, torso_sw)
	_stamp(img, 2, 1, torso_w)
	_stamp(img, 3, 1, torso_nw)
	_stamp(img, 4, 1, torso_n)

	# =========================================================================
	# BARIS 2 & 3: ARM FRONT & ARM BACK — 6x11 px (Bahu, lengan, kepalan tangan)
	# =========================================================================
	var arm_f_front: Array[String] = [
		".OOO..",
		"OSsSO.",
		"OSSdO.",
		".OSdO.",
		".OSdO.",
		".OSdO.",
		".OdDO.",
		".OSsO.",
		".OSdO.",
		".ODDO.",
		"..OO..",
	]
	var arm_b_front: Array[String] = [
		"..OOO.",
		".OSsSO",
		".OdSSO",
		".OdSO.",
		".OdSO.",
		".OdSO.",
		".ODdO.",
		".OsSO.",
		".OdSO.",
		".ODDO.",
		"..OO..",
	]
	var arm_f_side: Array[String] = [
		".OOO..",
		"OSsSO.",
		"OSSdO.",
		"OSSdO.",
		".OSdO.",
		".OSdO.",
		".OdDO.",
		".OSsO.",
		".OSdO.",
		".ODDO.",
		"..OO..",
	]
	var arm_b_side: Array[String] = [
		"..OOO.",
		".OdDDO",
		".OdDDO",
		".OdDO.",
		".OdDO.",
		".OdDO.",
		".ODDO.",
		".OdDO.",
		".ODDO.",
		".ODDO.",
		"..OO..",
	]
	_stamp(img, 0, 2, arm_f_front)
	_stamp(img, 0, 3, arm_b_front)
	_stamp(img, 1, 2, arm_f_side)
	_stamp(img, 1, 3, arm_b_side)
	_stamp(img, 2, 2, arm_f_side)
	_stamp(img, 2, 3, arm_b_side)
	_stamp(img, 3, 2, arm_f_side)
	_stamp(img, 3, 3, arm_b_side)
	_stamp(img, 4, 2, arm_f_front)
	_stamp(img, 4, 3, arm_b_front)

	# =========================================================================
	# BARIS 4 & 5: LEG FRONT & LEG BACK — 6x11 px (Celana + sepatu bot)
	# =========================================================================
	var leg_f_front: Array[String] = [
		".OOOO.",
		"OPpPPO",
		"OPPPzO",
		"OPpPzO",
		"OPPPzO",
		"OPPPzO",
		"OPzzPO",
		"OBbbBO",
		"OBBBzO",
		"OzzzzO",
		".OOOO.",
	]
	var leg_b_front: Array[String] = [
		".OOOO.",
		"OPPPzO",
		"OPPPzO",
		"OPPPzO",
		"OPzzPO",
		"OPzzPO",
		"OzzzzO",
		"OBBBzO",
		"OzzzzO",
		"OzzzzO",
		".OOOO.",
	]
	var leg_f_side: Array[String] = [
		".OOOO.",
		".OPpPO",
		".OPPzO",
		".OPPzO",
		".OPPzO",
		".OPzzO",
		".OBbBO",
		"OBbbBO",
		"OBBBzO",
		"OzzzzO",
		".OOOO.",
	]
	var leg_b_side: Array[String] = [
		".OOOO.",
		".OPPzO",
		".OPPzO",
		".OPzzO",
		".OPzzO",
		".OzzzO",
		".OBBzO",
		"OBBBzO",
		"OzzzzO",
		"OzzzzO",
		".OOOO.",
	]
	_stamp(img, 0, 4, leg_f_front)
	_stamp(img, 0, 5, leg_b_front)
	_stamp(img, 1, 4, leg_f_side)
	_stamp(img, 1, 5, leg_b_side)
	_stamp(img, 2, 4, leg_f_side)
	_stamp(img, 2, 5, leg_b_side)
	_stamp(img, 3, 4, leg_f_side)
	_stamp(img, 3, 5, leg_b_side)
	_stamp(img, 4, 4, leg_f_front)
	_stamp(img, 4, 5, leg_b_front)

	DirAccess.make_dir_recursive_absolute("res://assets")
	img.save_png("res://assets/char_parts.png")
	print_rich("[color=green]Sukses generate: res://assets/char_parts.png[/color]")
	quit()


func _stamp(img: Image, col: int, row: int, art: Array) -> void:
	var h: int = art.size()
	var w: int = (art[0] as String).length()
	var ox: int = col * 32 + (32 - w) / 2
	var oy: int = row * 32 + (32 - h) / 2
	for y: int in range(h):
		var line: String = art[y]
		for x: int in range(w):
			var ch: String = line[x]
			if ch != "." and P.has(ch):
				img.set_pixel(ox + x, oy + y, P[ch] as Color)

extends RefCounted
## Materi terpisah dari progres cerita; menutup panduan bukan menyelesaikan latihan.
const LESSONS: Dictionary = {
	&"move": {"number": 1, "actions": ["move", "sprint"]},
	&"interact": {"number": 2, "actions": ["move", "interact"]},
	&"inventory": {"number": 3, "actions": ["inventory"]},
	&"roll": {"number": 4, "actions": ["move", "roll"]},
	&"attack": {"number": 5, "actions": ["attack", "roll"]},
	&"map": {"number": 6, "actions": ["world_map", "journal"]},
}

## Cadangan teks panduan berbahasa Indonesia alami ("kamu"), ringkas, bebas en-dash & kanon lama.
const FALLBACK_TEXT: Dictionary = {
	"tutorial_step": "PANDUAN %d / 6",
	"tutorial_close": "Tutup panduan",
	"tutorial_reopen": "Buka kembali panduan",
	"tutorial_capture": "Cuplikan situasi permainan",
	"tutorial_illustration": "Ilustrasi latihan",
	"tutorial_unbound": "Belum diatur",
	"tutorial_key_space": "Spasi",
	"tutorial_left_stick": "Stik kiri",
	"tutorial_footer_kb": "Permainan dijeda. Klik x atau tekan Esc untuk langsung mencoba.",
	"tutorial_footer_pad": "Permainan dijeda. Tekan %s atau %s, atau pilih x untuk menutup.",
	"tutorial_footer_touch": "Permainan dijeda. Ketuk x di pojok kanan atas untuk mencoba.",
	"tutorial_action_move": "Bergerak",
	"tutorial_action_sprint": "Tahan untuk berlari",
	"tutorial_action_interact": "Berinteraksi",
	"tutorial_action_inventory": "Buka tas",
	"tutorial_action_roll": "Menghindar",
	"tutorial_action_attack": "Menyerang",
	"tutorial_action_world_map": "Buka peta",
	"tutorial_action_journal": "Buka jurnal",
	"tutorial_touch_move": "Joystick kiri",
	"tutorial_touch_sprint": "Tombol Lari",
	"tutorial_touch_interact": "Tombol Aksi",
	"tutorial_touch_inventory": "Menu -> Tas",
	"tutorial_touch_roll": "Tombol Guling",
	"tutorial_touch_attack": "Tombol Serang",
	"tutorial_touch_world_map": "Menu -> Peta",
	"tutorial_touch_journal": "Menu -> Jurnal",
	"tutorial_move_title": "Mulai melangkah",
	"tutorial_move_body": "Gerakkan Arka menyusuri tepi Sungai Senja. Arah langkah mengikuti tombol atau joystick yang kamu gunakan.",
	"tutorial_move_tip": "Tahan tombol lari saat bergerak untuk melangkah lebih cepat, dan perhatikan bar stamina hijau.",
	"tutorial_move_tip_touch": "Geser joystick kiri ke arah tujuan. Tutup panduan ini sebelum mulai melangkah.",
	"tutorial_interact_title": "Cari bekal di sekitarmu",
	"tutorial_interact_body": "Dekati semak buah dan dahan yang ditandai. Saat petunjuk aksi muncul di dekatmu, gunakan tombol interaksi.",
	"tutorial_interact_tip": "Buah membantu memulihkan tenaga, sedangkan dahan menjadi senjata darurat. Ambil keduanya.",
	"tutorial_inventory_title": "Tas dan perlengkapan",
	"tutorial_inventory_body": "Dahan sudah dipasang sebagai Pedang Kayu. Buka tas untuk melihat bekal, senjata, dan perlengkapan yang kamu miliki.",
	"tutorial_inventory_tip": "Kamu tidak perlu membuka tas sekarang. Tutup panduan untuk melanjutkan.",
	"tutorial_roll_title": "Hindari hantaman",
	"tutorial_roll_body": "Saat Slime bersiap menyerang, arahkan gerak ke tempat aman lalu gunakan tombol menghindar.",
	"tutorial_roll_tip": "Menghindar memakai stamina. Beri jeda sejenak agar bar hijau terisi kembali.",
	"tutorial_attack_title": "Saatnya menyerang balik",
	"tutorial_attack_body": "Hadapi Slime lalu tekan tombol serang. Tekan lagi saat ayunan berjalan untuk menyambung kombo.",
	"tutorial_attack_tip": "Jangan terus menyerang tanpa jeda. Hindari serangan balasan dan jaga staminamu.",
	"tutorial_map_title": "Temukan arah perjalanan",
	"tutorial_map_body": "Buka peta untuk melihat wilayah Benua Lumina dan arah menuju Desa Lumina. Jurnal menyimpan catatan perjalananmu.",
	"tutorial_map_tip": "Periksa tujuanmu sebelum melanjutkan perjalanan dari tepi sungai.",
}


static func sanitize_text(raw: String) -> String:
	return raw.replace("\u2013", "-").replace("\u2014", "-")


static func text(key: String) -> String:
	var localized: String = TranslationServer.translate(key)
	if localized.is_empty() or localized == key:
		localized = str(FALLBACK_TEXT.get(key, key))
	return sanitize_text(localized)


static func lesson(id: StringName) -> Dictionary:
	return LESSONS.get(id, {}) as Dictionary


static func binding(action: String, device: String) -> String:
	if device == "touch":
		return text("tutorial_touch_" + action)
	var is_pad: bool = device == "pad" or device == "xbox" or device == "ps"
	var pad_family: String = device if (device == "xbox" or device == "ps") else ""
	if action == "move":
		if is_pad:
			return text("tutorial_left_stick")
		var keys: PackedStringArray = []
		for direction: StringName in [&"move_up", &"move_left", &"move_down", &"move_right"]:
			for event: InputEvent in InputMap.action_get_events(direction):
				if event is InputEventKey:
					keys.append(_key(event as InputEventKey))
					break
		return " · ".join(keys)
	var names: PackedStringArray = []
	for event: InputEvent in InputMap.action_get_events(StringName(action)):
		var name: String = ""
		if device == "kb" and event is InputEventKey:
			name = _key(event as InputEventKey)
		elif is_pad and event is InputEventJoypadButton:
			name = _pad_button_label((event as InputEventJoypadButton).button_index, pad_family)
		elif is_pad and event is InputEventJoypadMotion:
			var axis: int = (event as InputEventJoypadMotion).axis
			name = "LT" if axis == JOY_AXIS_TRIGGER_LEFT else ("RT" if axis == JOY_AXIS_TRIGGER_RIGHT else text("tutorial_left_stick"))
		if not name.is_empty() and not names.has(name):
			names.append(name)
	return " / ".join(names) if not names.is_empty() else text("tutorial_unbound")


static func _key(event: InputEventKey) -> String:
	var code: Key = event.physical_keycode if event.physical_keycode != KEY_NONE else event.keycode
	return text("tutorial_key_space") if code == KEY_SPACE else OS.get_keycode_string(code)


static func _pad_button_label(button: int, family: String = "") -> String:
	var resolved_family: String = family
	if resolved_family.is_empty():
		var pads: PackedInt32Array = Input.get_connected_joypads()
		var pad_name: String = Input.get_joy_name(pads[0]).to_lower() if not pads.is_empty() else ""
		if "sony" in pad_name or "playstation" in pad_name or "dualsense" in pad_name or "dualshock" in pad_name:
			resolved_family = "ps"
		else:
			resolved_family = "xbox"
	if resolved_family == "ps":
		if button >= 0 and button < 4:
			var ps_face: Array[String] = ["Silang", "Bulat", "Kotak", "Segitiga"]
			return ps_face[button]
		var ps_names: Dictionary = {
			JOY_BUTTON_BACK: "Share",
			JOY_BUTTON_START: "Options",
			JOY_BUTTON_LEFT_STICK: "LS",
			JOY_BUTTON_RIGHT_STICK: "RS",
			JOY_BUTTON_LEFT_SHOULDER: "L1",
			JOY_BUTTON_RIGHT_SHOULDER: "R1",
		}
		return str(ps_names.get(button, str(button + 1)))
	var xbox_names: Dictionary = {
		JOY_BUTTON_A: "A",
		JOY_BUTTON_B: "B",
		JOY_BUTTON_X: "X",
		JOY_BUTTON_Y: "Y",
		JOY_BUTTON_BACK: "View",
		JOY_BUTTON_START: "Menu",
		JOY_BUTTON_LEFT_STICK: "LS",
		JOY_BUTTON_RIGHT_STICK: "RS",
		JOY_BUTTON_LEFT_SHOULDER: "LB",
		JOY_BUTTON_RIGHT_SHOULDER: "RB",
	}
	return str(xbox_names.get(button, str(button + 1)))


static func pad_button(index: int, family: String = "") -> String:
	return _pad_button_label(index, family)

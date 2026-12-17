extends SceneTree
## QA Live Test dari Prolog (main.tscn -> rumah/prolog -> keluar ke Desa Lumina -> Medan Liar).

const MAIN_SCENE: PackedScene = preload("res://main.tscn")

var _main: Node = null
var _elapsed: float = 0.0
var _shot1: bool = false
var _shot2: bool = false
var _shot3: bool = false
var _step_timer: float = 0.0
var _done: bool = false


func _init() -> void:
	call_deferred(&"_boot")


func _boot() -> void:
	_main = MAIN_SCENE.instantiate()
	root.add_child(_main)
	print_rich("[color=cyan][QA PROLOG][/color] Memulai pengujian live dari main.tscn (Prolog / New Game)...")


func _process(delta: float) -> bool:
	if _done or _main == null:
		return false
	_elapsed += delta
	_step_timer += delta

	# Tekan tombol interaksi/lanjut setiap 1.2 detik untuk memajukan dialog prolog bila muncul.
	if _step_timer >= 1.2:
		_step_timer = 0.0
		Input.action_press(&"interact")
		call_deferred(&"_release_interact")

	# Ambil screenshot 1: Prolog awal (detik ke-3)
	if not _shot1 and _elapsed >= 3.0:
		_shot1 = true
		_save_shot("/tmp/qa_prolog_1.png", "Prolog Awal")

	# Gerakkan Arka ke bawah untuk keluar pintu rumah (detik 4..9)
	if _elapsed >= 4.0 and _elapsed < 9.0:
		Input.action_press(&"move_down")
	else:
		Input.action_release(&"move_down")

	# Ambil screenshot 2: Setelah keluar ke Desa Lumina (detik ke-10)
	if not _shot2 and _elapsed >= 10.0:
		_shot2 = true
		_save_shot("/tmp/qa_prolog_2.png", "Desa Lumina")

	# Jalan ke kanan menuju medan antarwilayah (detik 11..18)
	if _elapsed >= 11.0 and _elapsed < 18.0:
		Input.action_press(&"move_right")
	else:
		Input.action_release(&"move_right")

	# Ambil screenshot 3: Sekitar Desa / Medan Luar (detik ke-19)
	if not _shot3 and _elapsed >= 19.0:
		_shot3 = true
		_save_shot("/tmp/qa_prolog_3.png", "Eksplorasi Awal")

	if _elapsed >= 21.0:
		_done = true
		Input.action_release(&"move_down")
		Input.action_release(&"move_right")
		var cur_map: String = GameStateStore.ref.current_map if GameStateStore.ref != null else ""
		print_rich("[color=green][QA PROLOG SELESAI][/color] Peta terakhir: %s" % cur_map)
		_main.queue_free()
		call_deferred(&"quit", 0)
	return false


func _release_interact() -> void:
	Input.action_release(&"interact")


func _save_shot(path: String, label: String) -> void:
	var img: Image = root.get_texture().get_image()
	if img != null:
		img.save_png(path)
		print_rich("[color=magenta][QA VISUAL][/color] %s -> %s" % [label, path])

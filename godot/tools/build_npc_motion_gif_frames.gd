extends SceneTree
## Susun 16 gerakan NPC menjadi delapan frame grid 4×4 untuk diekspor sebagai GIF oleh Aseprite.

const MOTIONS: Array[String] = [
	"wave", "talk_gesture", "handshake", "hug",
	"laugh", "cry", "fear", "cheer",
	"read", "eat", "sleep", "dance",
	"sweep", "water", "fish", "cook",
]
const FRAME_COUNT: int = 8
const CELL: Vector2i = Vector2i(64, 64)
const COLS: int = 4


func _initialize() -> void:
	var input_dir: String = OS.get_environment("PREVIEW_IN")
	var output_dir: String = OS.get_environment("PREVIEW_OUT_DIR")
	var sheet_path: String = OS.get_environment("PREVIEW_SHEET")
	if input_dir.is_empty() or output_dir.is_empty() or sheet_path.is_empty():
		printerr("PREVIEW_IN, PREVIEW_OUT_DIR, dan PREVIEW_SHEET wajib diisi")
		quit(1)
		return
	DirAccess.make_dir_recursive_absolute(output_dir)
	var sheet: Image = Image.create(CELL.x * COLS * 2 * FRAME_COUNT, CELL.y * COLS * 2, false, Image.FORMAT_RGBA8)
	sheet.fill(Color8(28, 31, 38, 255))
	for frame_idx: int in FRAME_COUNT:
		var canvas: Image = Image.create(CELL.x * COLS, CELL.y * COLS, false, Image.FORMAT_RGBA8)
		canvas.fill(Color8(28, 31, 38, 255))
		for motion_idx: int in MOTIONS.size():
			var frame_path: String = "%s/S_%s_%d.png" % [input_dir, MOTIONS[motion_idx], frame_idx]
			var source: Image = Image.load_from_file(frame_path)
			if source == null or source.is_empty():
				printerr("Frame GIF tidak ditemukan: %s" % frame_path)
				quit(1)
				return
			var target: Vector2i = Vector2i((motion_idx % COLS) * CELL.x, floori(float(motion_idx) / float(COLS)) * CELL.y)
			canvas.blit_rect(source, Rect2i(Vector2i.ZERO, source.get_size()), target)
		canvas.resize(canvas.get_width() * 2, canvas.get_height() * 2, Image.INTERPOLATE_NEAREST)
		sheet.blit_rect(canvas, Rect2i(Vector2i.ZERO, canvas.get_size()), Vector2i(frame_idx * canvas.get_width(), 0))
		var err: Error = canvas.save_png("%s/frame_%02d.png" % [output_dir, frame_idx])
		if err != OK:
			printerr("Gagal menyimpan frame GIF: %s" % error_string(err))
			quit(1)
			return
	var sheet_err: Error = sheet.save_png(sheet_path)
	print_rich("frame GIF NPC: %s (%d frame)" % ["ok" if sheet_err == OK else error_string(sheet_err), FRAME_COUNT])
	quit(0 if sheet_err == OK else 1)

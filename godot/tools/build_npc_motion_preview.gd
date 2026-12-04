extends SceneTree
## Susun frame hasil _probe_rig_anim.gd menjadi lembar preview tanpa renderer.
## PREVIEW_IN=/tmp/... PREVIEW_OUT=res://../docs/previews/npc_motion_batch4.png Godot --headless ...

const MOTIONS: Array[String] = ["bow", "salute", "laugh", "sleep", "argue", "hug", "dance"]
const FRAME_COUNT: int = 5
const CELL: Vector2i = Vector2i(64, 64)


func _initialize() -> void:
	var input_dir: String = OS.get_environment("PREVIEW_IN")
	var output_path: String = OS.get_environment("PREVIEW_OUT")
	if input_dir.is_empty() or output_path.is_empty():
		printerr("PREVIEW_IN dan PREVIEW_OUT wajib diisi")
		quit(1)
		return
	var canvas: Image = Image.create(CELL.x * FRAME_COUNT, CELL.y * MOTIONS.size(), false, Image.FORMAT_RGBA8)
	canvas.fill(Color8(28, 31, 38, 255))
	for row: int in MOTIONS.size():
		for frame_idx: int in FRAME_COUNT:
			var frame_path: String = "%s/S_%s_%d.png" % [input_dir, MOTIONS[row], frame_idx]
			var frame: Image = Image.load_from_file(frame_path)
			if frame == null or frame.is_empty():
				printerr("Frame preview tidak ditemukan: %s" % frame_path)
				quit(1)
				return
			canvas.blit_rect(frame, Rect2i(Vector2i.ZERO, frame.get_size()), Vector2i(frame_idx * CELL.x, row * CELL.y))
	canvas.resize(canvas.get_width() * 2, canvas.get_height() * 2, Image.INTERPOLATE_NEAREST)
	var output_abs: String = ProjectSettings.globalize_path(output_path)
	DirAccess.make_dir_recursive_absolute(output_abs.get_base_dir())
	var err: Error = canvas.save_png(output_abs)
	print_rich("preview NPC: %s" % ["ok" if err == OK else error_string(err)])
	quit(0 if err == OK else 1)

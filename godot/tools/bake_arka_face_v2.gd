@tool
extends SceneTree
## Salin atlas tubuh V2 untuk Arka dan beri ekspresi wajah kecil yang konsisten
## pada seluruh animasi. Atlas dasar tetap dipakai karakter lain.

const SOURCE_DIR: String = "res://assets/rig_3d_v2/"
const OUTPUT_DIR: String = "res://assets/rig_3d_v2/bodies/"
const SOURCE_PREFIX: String = "human_doll_2d_v2_"
const SOURCE_SUFFIX: String = "_8dir.png"
const IRIS: Color = Color("1e80bc")
const SKIN: Color = Color("f6c498")
const LIP: Color = Color("925035")
const CHEEK: Color = Color("e7ad85")


func _init() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(OUTPUT_DIR))
	var count: int = 0
	var only: PackedStringArray = OS.get_environment("ONLY_ANIMS").strip_edges().split(",", false)
	for file_name: String in DirAccess.get_files_at(SOURCE_DIR):
		if not file_name.begins_with(SOURCE_PREFIX) or not file_name.ends_with(SOURCE_SUFFIX):
			continue
		var anim: String = file_name.trim_prefix(SOURCE_PREFIX).trim_suffix(SOURCE_SUFFIX)
		if not only.is_empty() and not only.has(anim):
			continue
		var source_path: String = ProjectSettings.globalize_path(SOURCE_DIR + file_name)
		var sheet: Image = Image.load_from_file(source_path)
		if sheet == null or sheet.is_empty():
			push_error("Gagal membaca atlas tubuh: %s" % source_path)
			quit(1)
			return
		var cell: int = 48 if sheet.get_height() == 384 else 80
		if sheet.get_height() != cell * 8 or sheet.get_width() % cell != 0:
			push_error("Ukuran atlas tubuh tidak dikenal: %s" % file_name)
			quit(1)
			return
		var changed: int = 0
		for dir_idx: int in 8:
			for frame_idx: int in range(sheet.get_width() / cell):
				if _touch_face(sheet, frame_idx * cell, dir_idx * cell, cell, dir_idx):
					changed += 1
		if changed == 0:
			continue
		var output_path: String = ProjectSettings.globalize_path(OUTPUT_DIR + "arka_ref_%s_8dir.png" % anim)
		var err: Error = sheet.save_png(output_path)
		if err != OK:
			push_error("Gagal menyimpan wajah Arka: %s" % output_path)
			quit(1)
			return
		count += 1
		print_rich("Wajah Arka: %s (%d pose)" % [anim, changed])
	print_rich("Selesai: %d atlas wajah Arka." % count)
	quit(0)


func _touch_face(sheet: Image, ox: int, oy: int, cell: int, dir_idx: int) -> bool:
	# Mata biru hanya ada pada arah yang menampakkan wajah. Posisi kepala
	# mengikuti rig sehingga koordinat mulut didapat dari iris setiap pose.
	var min_x: int = cell
	var max_x: int = -1
	var max_y: int = -1
	for y: int in range(0, cell / 2):
		for x: int in cell:
			if sheet.get_pixel(ox + x, oy + y) == IRIS:
				min_x = mini(min_x, x)
				max_x = maxi(max_x, x)
				max_y = maxi(max_y, y)
	if max_x < 0:
		return false
	var mouth_x: int = (min_x + max_x) / 2
	var mouth_y: int = max_y + 1
	if mouth_y >= cell / 2:
		return false
	if sheet.get_pixel(ox + mouth_x, oy + mouth_y) != SKIN:
		return false
	sheet.set_pixel(ox + mouth_x, oy + mouth_y, LIP)
	if dir_idx == 0:
		for cheek_x: int in [min_x - 1, max_x + 1]:
			if cheek_x >= 0 and cheek_x < cell and sheet.get_pixel(ox + cheek_x, oy + max_y) == SKIN:
				sheet.set_pixel(ox + cheek_x, oy + max_y, CHEEK)
	return true

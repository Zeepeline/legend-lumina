@tool
class_name GrimoireOrnaments
extends RefCounted
## Helper ornamen sulur botani gambar tangan 4 sudut untuk halaman utama jurnal buku cerita.

const VINE_TL: Texture2D = preload("res://assets/art/ui/grimoire_vine_tl.png")
const VINE_TR: Texture2D = preload("res://assets/art/ui/grimoire_vine_tr.png")
const VINE_BL: Texture2D = preload("res://assets/art/ui/grimoire_vine_bl.png")
const VINE_BR: Texture2D = preload("res://assets/art/ui/grimoire_vine_br.png")


## Memasang overlay sulur sudut sebagai saudara `panel` di dalam `host` agar layout Container tetap bersih.
static func attach_panel_vines(host: Control, panel: Control, has_close_btn: bool = true) -> void:
	if host == null or panel == null:
		return
	if host.get_node_or_null("GrimoireVineOverlay") != null:
		return

	var overlay: Control = Control.new()
	overlay.name = "GrimoireVineOverlay"
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	overlay.z_index = 0
	if panel.get_parent() == host:
		overlay.anchor_left = panel.anchor_left
		overlay.anchor_top = panel.anchor_top
		overlay.anchor_right = panel.anchor_right
		overlay.anchor_bottom = panel.anchor_bottom
		overlay.offset_left = panel.offset_left
		overlay.offset_top = panel.offset_top
		overlay.offset_right = panel.offset_right
		overlay.offset_bottom = panel.offset_bottom
		overlay.grow_horizontal = panel.grow_horizontal
		overlay.grow_vertical = panel.grow_vertical
		host.add_child(overlay)
		host.move_child(overlay, panel.get_index() + 1)
	else:
		overlay.set_anchors_preset(Control.PRESET_TOP_LEFT)
		host.add_child(overlay)
		if panel.get_parent() != null and panel.get_parent().get_parent() == host:
			host.move_child(overlay, panel.get_parent().get_index() + 1)
		var sync_cb: Callable = func() -> void:
			if is_instance_valid(overlay) and is_instance_valid(panel):
				overlay.position = panel.position
				overlay.size = panel.size
		sync_cb.call()
		if not panel.item_rect_changed.is_connected(sync_cb):
			panel.item_rect_changed.connect(sync_cb)

	# 4 sulur botani tangan di keempat sudut halaman utama, bebas tabrakan teks & tombol tutup
	overlay.add_child(_make_vine("VineTL", VINE_TL, 0.0, 0.0, 0.0, 0.0, -9.0, -9.0, 19.0, 19.0))
	overlay.add_child(_make_vine("VineBL", VINE_BL, 0.0, 1.0, 0.0, 1.0, -8.0, -19.0, 18.0, 7.0))
	overlay.add_child(_make_vine("VineBR", VINE_BR, 1.0, 1.0, 1.0, 1.0, -32.0, -32.0, 7.0, 7.0))
	if has_close_btn:
		overlay.add_child(_make_vine("VineTR", VINE_TR, 1.0, 0.0, 1.0, 0.0, -11.0, 15.0, 9.0, 35.0))
	else:
		overlay.add_child(_make_vine("VineTR", VINE_TR, 1.0, 0.0, 1.0, 0.0, -18.0, -8.0, 8.0, 18.0))


static func _make_vine(
	node_name: String,
	tex: Texture2D,
	al: float,
	at: float,
	ar: float,
	ab: float,
	ol: float,
	ot: float,
	oright: float,
	ob: float,
	flip_h: bool = false
) -> TextureRect:
	var tr: TextureRect = TextureRect.new()
	tr.name = node_name
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.texture = tex
	tr.flip_h = flip_h
	tr.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	tr.anchor_left = al
	tr.anchor_top = at
	tr.anchor_right = ar
	tr.anchor_bottom = ab
	tr.offset_left = ol
	tr.offset_top = ot
	tr.offset_right = oright
	tr.offset_bottom = ob
	return tr

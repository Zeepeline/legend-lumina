@tool
class_name GrimoireOrnaments
extends RefCounted
## Helper ornamen sulur botani gambar tangan 4 sudut untuk halaman utama jurnal buku cerita.

const VINE_TL: Texture2D = preload("res://assets/art/ui/grimoire_vine_tl.png")
const VINE_TR: Texture2D = preload("res://assets/art/ui/grimoire_vine_tr.png")
const VINE_BL: Texture2D = preload("res://assets/art/ui/grimoire_vine_bl.png")
const VINE_BR: Texture2D = preload("res://assets/art/ui/grimoire_vine_br.png")


## Memasang overlay sulur sudut — dinonaktifkan pada tema Ivory HUD agar sudut batu gading ukir tetap bersih.
static func attach_panel_vines(host: Control, panel: Control, _has_close_btn: bool = true) -> void:
	if host == null or panel == null:
		return
	var existing: Node = host.get_node_or_null("GrimoireVineOverlay")
	if existing != null:
		existing.queue_free()
	return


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
	var vine_rect: TextureRect = TextureRect.new()
	vine_rect.name = node_name
	vine_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vine_rect.texture = tex
	vine_rect.flip_h = flip_h
	vine_rect.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	vine_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	vine_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	vine_rect.anchor_left = al
	vine_rect.anchor_top = at
	vine_rect.anchor_right = ar
	vine_rect.anchor_bottom = ab
	vine_rect.offset_left = ol
	vine_rect.offset_top = ot
	vine_rect.offset_right = oright
	vine_rect.offset_bottom = ob
	return vine_rect

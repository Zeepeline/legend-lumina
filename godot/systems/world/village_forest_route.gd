class_name VillageForestRoute
extends Node2D
## Penceritaan lingkungan sepanjang rute Desa Lumina -> Hutan Lumina (`village-forest`):
## 1. Awal rute (keluar Desa Lumina): padang terbuka + pagar-pagar ladang terakhir.
## 2. Titik tengah (The Crossing, world 16346, 26180): jembatan batu tua di atas dasar sungai kering;
##    jalan utama lurus menyeberang, jalur samping tanah usang turun ke dasar sungai kering melewati
##    gerobak kayu patah lalu naik kembali ke jalan utama tanpa perlu balik arah.
## 3. Mendekati Hutan Lumina: koridor pepohonan rapat yang makin teduh + cabang tanah usang menuju
##    pondok penebang kayu terbengkalai di dekat pintu masuk hutan (opsional untuk dieksplorasi).

const TEX_FENCE_V: Texture2D = preload("res://assets/art/props/prop_wood_fence_v.png")
const TEX_HANDCART: Texture2D = preload("res://assets/art/props/city/city_handcart.png")
const TEX_BARREL: Texture2D = preload("res://assets/art/props/city/city_barrel.png")
const TEX_WOODPILE: Texture2D = preload("res://assets/art/props/prop_woodpile.png")
const TEX_SIGNPOST: Texture2D = preload("res://assets/art/props/prop_signpost.png")
const TEX_ROCK_SMALL: Texture2D = preload("res://assets/art/nature/rock_small.png")
const TEX_ROCK_BIG: Texture2D = preload("res://assets/art/nature/rock_big.png")
const TEX_ROCK_MOSS: Texture2D = preload("res://assets/art/nature/rock_moss_big.png")
const TEX_TREE_DARK_1: Texture2D = preload("res://assets/art/nature/tree_tall_dark_sheet.png")
const TEX_TREE_DARK_2: Texture2D = preload("res://assets/art/nature/tree_tall_dark_v2_sheet.png")
const TEX_STUMP: Texture2D = preload("res://assets/art/nature/tree_stump_sheet.png")

## Zona 1: Pagar-pagar ladang terakhir selepas gerbang timur Desa Lumina (t = 0.08..0.22).
const FARM_FENCES: Array[Array] = [
	[13590.0, 22952.0, 0.0], [13654.0, 22966.0, 0.03], [13718.0, 22984.0, -0.02],
	[13784.0, 23008.0, 0.04], [13854.0, 23040.0, -0.04],
	[13628.0, 23052.0, -0.02], [13698.0, 23074.0, 0.03], [13772.0, 23104.0, -0.05],
	[13996.0, 23106.0, 0.06], [14084.0, 23154.0, -0.07],
	[14266.0, 23318.0, 0.08], [14368.0, 23392.0, -0.09],
]

## Zona 2: Titik tengah rute — Jembatan batu tua di atas dasar sungai kering (t ≈ 0.59).
const CROSSING_CENTER: Vector2 = Vector2(16346.0, 26180.0)
const BROKEN_CART_POS: Vector2 = Vector2(16420.0, 26186.0)

## Zona 3: Koridor pepohonan gelap makin rapat mendekati Hutan Lumina (t = 0.88..0.98).
const APPROACH_TREES: Array[Array] = [
	[14140.0, 26905.0, 0], [14225.0, 27045.0, 1],
	[13965.0, 27010.0, 1], [14030.0, 27180.0, 0],
	[13785.0, 27185.0, 0], [13878.0, 27310.0, 1],
	[13620.0, 27335.0, 1], [13735.0, 27495.0, 0],
	[13510.0, 27505.0, 0], [13670.0, 27625.0, 1],
	[13468.0, 27655.0, 1], [13638.0, 27735.0, 0],
]

## Pondok penebang kayu terbengkalai di cabang samping dekat pintu masuk hutan (t ≈ 0.93).
const SHELTER_POS: Vector2 = Vector2(13845.0, 27420.0)
const CREEK_ROCK_OFFSETS: PackedVector2Array = [
	Vector2(-148.0, -10.0), Vector2(-82.0, 16.0), Vector2(-56.0, -14.0),
	Vector2(142.0, -16.0), Vector2(168.0, 12.0), Vector2(46.0, 22.0),
]


class _DryCreekGround extends Node2D:
	const BANK_OUTER: Color = Color(0.45, 0.39, 0.30, 0.52)
	const CREEK_BED: Color = Color(0.56, 0.50, 0.40, 0.84)
	const CREEK_GRAVEL: Color = Color(0.65, 0.60, 0.50, 0.72)
	const CREEK_SHADOW: Color = Color(0.32, 0.27, 0.21, 0.45)
	const PATH_OUTER: Color = Color(0.55, 0.46, 0.32, 0.46)
	const PATH_INNER: Color = Color(0.66, 0.56, 0.39, 0.78)
	const CREEK_PTS: PackedVector2Array = [
		Vector2(-210.0, -14.0), Vector2(-120.0, -6.0), Vector2(0.0, 0.0),
		Vector2(115.0, 6.0), Vector2(215.0, -4.0),
	]
	const DETOUR_PTS: PackedVector2Array = [
		Vector2(10.0, -96.0), Vector2(56.0, -76.0), Vector2(92.0, -42.0),
		Vector2(98.0, 6.0), Vector2(90.0, 52.0), Vector2(54.0, 82.0), Vector2(8.0, 98.0),
	]

	func _draw() -> void:
		# Dasar sungai kering melintang Barat-Timur di bawah jembatan batu tua
		for i: int in range(CREEK_PTS.size() - 1):
			draw_line(CREEK_PTS[i], CREEK_PTS[i + 1], BANK_OUTER, 74.0, false)
			draw_line(CREEK_PTS[i], CREEK_PTS[i + 1], CREEK_BED, 54.0, false)
			draw_line(CREEK_PTS[i], CREEK_PTS[i + 1], CREEK_GRAVEL, 28.0, false)
		# Bayangan bawah lengkungan jembatan batu di dasar sungai kering
		draw_rect(Rect2(-24.0, -28.0, 48.0, 56.0), CREEK_SHADOW)

		# Jalur samping tanah usang: bercabang di utara jembatan, turun ke dasar sungai kering
		# melewati gerobak patah (74, 6), lalu naik kembali ke jalan utama di selatan jembatan
		for i: int in range(DETOUR_PTS.size() - 1):
			draw_line(DETOUR_PTS[i], DETOUR_PTS[i + 1], PATH_OUTER, 18.0, false)
			draw_line(DETOUR_PTS[i], DETOUR_PTS[i + 1], PATH_INNER, 10.0, false)
		for p: Vector2 in DETOUR_PTS:
			draw_circle(p, 5.0, PATH_INNER)


class _OldStoneBridgeDeck extends Node2D:
	const DECK_BASE: Color = Color(0.54, 0.52, 0.48, 1.0)
	const DECK_EDGE: Color = Color(0.32, 0.30, 0.28, 1.0)
	const STONE_LINE: Color = Color(0.41, 0.39, 0.36, 0.85)
	const MOSS: Color = Color(0.36, 0.48, 0.28, 0.65)
	const MOSS_PATCHES: PackedVector2Array = [
		Vector2(-20.0, -24.0), Vector2(6.0, 8.0),
		Vector2(13.0, 10.0), Vector2(7.0, 10.0),
	]

	func _draw() -> void:
		# Lantai batu tua jembatan (Utara-Selatan, lebar 44 px, panjang 76 px)
		draw_rect(Rect2(-22.0, -38.0, 44.0, 76.0), DECK_BASE)
		draw_rect(Rect2(-22.0, -38.0, 44.0, 76.0), DECK_EDGE, false, 2.0)
		for y: int in range(-30, 34, 12):
			draw_line(Vector2(-20.0, float(y)), Vector2(20.0, float(y)), STONE_LINE, 1.0)
			var mid_x: float = -4.0 if (y % 24 == 0) else 6.0
			draw_line(Vector2(mid_x, float(y)), Vector2(mid_x, float(y + 12)), STONE_LINE, 1.0)
		# Lumut tua di pinggir batu
		draw_rect(Rect2(MOSS_PATCHES[0], MOSS_PATCHES[1]), MOSS)
		draw_rect(Rect2(MOSS_PATCHES[2], MOSS_PATCHES[3]), MOSS)


class _BridgeParapet extends Node2D:
	const WALL_TOP: Color = Color(0.64, 0.62, 0.57, 1.0)
	const WALL_SIDE: Color = Color(0.43, 0.41, 0.38, 1.0)
	const WALL_OUT: Color = Color(0.24, 0.22, 0.20, 1.0)
	const SIDE_ANCHORS: PackedVector2Array = [
		Vector2(-26.0, 0.0), Vector2(20.0, 0.0),
	]

	func _draw() -> void:
		# Dinding rendah batu kiri & kanan jembatan
		for anc: Vector2 in SIDE_ANCHORS:
			var sx: float = anc.x
			draw_rect(Rect2(sx, -38.0, 6.0, 76.0), WALL_SIDE)
			draw_rect(Rect2(sx, -41.0, 6.0, 72.0), WALL_TOP)
			draw_rect(Rect2(sx, -41.0, 6.0, 79.0), WALL_OUT, false, 1.5)
			# Tiang ujung batu
			draw_rect(Rect2(sx - 1.0, -43.0, 8.0, 9.0), WALL_TOP)
			draw_rect(Rect2(sx - 1.0, -43.0, 8.0, 9.0), WALL_OUT, false, 1.5)
			draw_rect(Rect2(sx - 1.0, 30.0, 8.0, 9.0), WALL_TOP)
			draw_rect(Rect2(sx - 1.0, 30.0, 8.0, 9.0), WALL_OUT, false, 1.5)


class _ShelterBranchPath extends Node2D:
	const OUTER_COL: Color = Color(0.50, 0.42, 0.29, 0.44)
	const INNER_COL: Color = Color(0.60, 0.51, 0.36, 0.72)
	const BRANCH_PTS: PackedVector2Array = [
		Vector2(-160.0, 22.0), Vector2(-110.0, 16.0), Vector2(-58.0, 10.0), Vector2(-8.0, 16.0),
	]

	func _draw() -> void:
		# Cabang tanah usang pendek dari jalan utama (13685, 27440) ke pondok penebang (13845, 27420)
		for i: int in range(BRANCH_PTS.size() - 1):
			draw_line(BRANCH_PTS[i], BRANCH_PTS[i + 1], OUTER_COL, 18.0, false)
			draw_line(BRANCH_PTS[i], BRANCH_PTS[i + 1], INNER_COL, 10.0, false)
		draw_circle(Vector2(0.0, 14.0), 28.0, OUTER_COL)
		draw_circle(Vector2(0.0, 14.0), 18.0, INNER_COL)


class _WoodcutterShelterVisual extends Node2D:
	const GROUND_SHADOW: Color = Color(0.12, 0.14, 0.10, 0.38)
	const POST_COL: Color = Color(0.38, 0.26, 0.16, 1.0)
	const POST_OUT: Color = Color(0.18, 0.12, 0.08, 1.0)
	const POST_ORIGINS: PackedVector2Array = [
		Vector2(-36.0, -44.0), Vector2(32.0, -44.0),
	]

	func _draw() -> void:
		# Bayangan tanah di bawah pondok terbuka
		draw_rect(Rect2(-42.0, -14.0, 84.0, 34.0), GROUND_SHADOW)
		# 4 tiang kayu lapuk
		for origin: Vector2 in POST_ORIGINS:
			draw_rect(Rect2(origin.x, origin.y, 5.0, 58.0), POST_COL)
			draw_rect(Rect2(origin.x, origin.y, 5.0, 58.0), POST_OUT, false, 1.0)


class _WoodcutterShelterRoof extends Node2D:
	const ROOF_MAIN: Color = Color(0.46, 0.32, 0.20, 1.0)
	const ROOF_DARK: Color = Color(0.34, 0.23, 0.14, 1.0)
	const ROOF_HI: Color = Color(0.58, 0.43, 0.28, 1.0)
	const MOSS: Color = Color(0.32, 0.47, 0.24, 0.78)
	const OUT_COL: Color = Color(0.18, 0.12, 0.08, 1.0)
	const MOSS_PATCHES: PackedVector2Array = [
		Vector2(-34.0, -56.0), Vector2(14.0, 8.0),
		Vector2(14.0, -42.0), Vector2(16.0, 7.0),
	]

	func _draw() -> void:
		# Atap miring papan kayu tua berlumut (z_index di atas pemain agar bisa berteduh di bawahnya)
		draw_rect(Rect2(-44.0, -64.0, 88.0, 36.0), ROOF_MAIN)
		for ry: int in range(-58, -28, 7):
			draw_line(Vector2(-43.0, float(ry)), Vector2(43.0, float(ry)), ROOF_DARK, 1.5)
		draw_line(Vector2(-43.0, -63.0), Vector2(43.0, -63.0), ROOF_HI, 2.0)
		draw_rect(Rect2(MOSS_PATCHES[0], MOSS_PATCHES[1]), MOSS)
		draw_rect(Rect2(MOSS_PATCHES[2], MOSS_PATCHES[3]), MOSS)
		draw_rect(Rect2(-44.0, -64.0, 88.0, 36.0), OUT_COL, false, 1.5)


func _ready() -> void:
	name = "VillageForestRoute"
	y_sort_enabled = true
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	_build_farm_fences()
	_build_stone_bridge_crossing()
	_build_forest_approach()
	_build_woodcutter_shelter()


func _build_farm_fences() -> void:
	for i: int in FARM_FENCES.size():
		var spec: Array = FARM_FENCES[i]
		var body: StaticBody2D = StaticBody2D.new()
		body.name = "LastFarmFence%d" % i
		body.position = Vector2(float(spec[0]), float(spec[1]))
		body.collision_mask = 0
		var spr: Sprite2D = Sprite2D.new()
		spr.texture = TEX_FENCE_V
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.rotation = float(spec[2])
		spr.offset = Vector2(0.0, -float(TEX_FENCE_V.get_height()) * 0.45)
		body.add_child(spr)
		var col: CollisionShape2D = CollisionShape2D.new()
		var shape: RectangleShape2D = RectangleShape2D.new()
		shape.size = Vector2(18.0, 8.0)
		col.shape = shape
		col.position = Vector2(0.0, -3.0)
		body.add_child(col)
		add_child(body)


func _build_stone_bridge_crossing() -> void:
	var root_cross: Node2D = Node2D.new()
	root_cross.name = "DryCreekCrossing"
	root_cross.position = CROSSING_CENTER
	root_cross.y_sort_enabled = true
	add_child(root_cross)

	var creek: _DryCreekGround = _DryCreekGround.new()
	creek.name = "DryCreekBed"
	creek.z_index = -6
	root_cross.add_child(creek)

	var deck: _OldStoneBridgeDeck = _OldStoneBridgeDeck.new()
	deck.name = "OldStoneBridgeDeck"
	deck.z_index = -5
	root_cross.add_child(deck)

	var parapet: _BridgeParapet = _BridgeParapet.new()
	parapet.name = "OldStoneBridgeParapet"
	parapet.z_index = 1
	root_cross.add_child(parapet)

	# Kolisi hanya pada parapet kiri & kanan jembatan (jalan utama di tengah lurus bebas dilewati!)
	var bridge_walls: StaticBody2D = StaticBody2D.new()
	bridge_walls.name = "BridgeParapetCol"
	bridge_walls.collision_mask = 0
	for sx: float in [-23.0, 23.0]:
		var col: CollisionShape2D = CollisionShape2D.new()
		var sh: RectangleShape2D = RectangleShape2D.new()
		sh.size = Vector2(7.0, 74.0)
		col.shape = sh
		col.position = Vector2(sx, 0.0)
		bridge_walls.add_child(col)
	root_cross.add_child(bridge_walls)

	# Batu-batu sungai kering di sepanjang dasar sungai
	for rpos: Vector2 in CREEK_ROCK_OFFSETS:
		var rspr: Sprite2D = Sprite2D.new()
		rspr.texture = TEX_ROCK_SMALL
		rspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		rspr.position = rpos
		root_cross.add_child(rspr)

	var big_rock: StaticBody2D = StaticBody2D.new()
	big_rock.name = "CreekBoulder"
	big_rock.position = Vector2(-108.0, 4.0)
	big_rock.collision_mask = 0
	var bspr: Sprite2D = Sprite2D.new()
	bspr.texture = TEX_ROCK_BIG
	bspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	bspr.offset = Vector2(0.0, -float(TEX_ROCK_BIG.get_height()) * 0.4)
	big_rock.add_child(bspr)
	var bcol: CollisionShape2D = CollisionShape2D.new()
	var bsh: RectangleShape2D = RectangleShape2D.new()
	bsh.size = Vector2(22.0, 10.0)
	bcol.shape = bsh
	big_rock.add_child(bcol)
	root_cross.add_child(big_rock)

	# Gerobak kayu patah di dasar sungai kering di samping/bawah jembatan (di jalur detour!)
	var cart_body: StaticBody2D = StaticBody2D.new()
	cart_body.name = "BrokenCreekCart"
	cart_body.position = BROKEN_CART_POS - CROSSING_CENTER
	cart_body.collision_mask = 0
	var cspr: Sprite2D = Sprite2D.new()
	cspr.texture = TEX_HANDCART
	cspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	cspr.rotation = -0.22
	cspr.offset = Vector2(0.0, -float(TEX_HANDCART.get_height()) * 0.42)
	cart_body.add_child(cspr)
	var ccol: CollisionShape2D = CollisionShape2D.new()
	var csh: RectangleShape2D = RectangleShape2D.new()
	csh.size = Vector2(22.0, 12.0)
	ccol.shape = csh
	ccol.position = Vector2(0.0, -2.0)
	cart_body.add_child(ccol)
	var cart_area: ReadableProp = ReadableProp.new()
	cart_area.name = "ReadableProp"
	cart_area.board_id = &"sign_broken_creek_cart"
	cart_area.title_key = "Gerobak Kayu Patah"
	cart_area.is_notice_board = false
	cart_area.line_keys = PackedStringArray([
		"Poros roda gerobak ini patah tersangkut batu dasar sungai kering. Di sela papannya masih tersisa serbuk kayu bakar dan tali ikat lusuh milik warga desa.",
		"Di tanah kering sebelah tong yang terguling, tampak beberapa bekas sepatu bot berat mengarah ke timur menuju rimba.",
	])
	var cart_acol: CollisionShape2D = CollisionShape2D.new()
	var cart_ash: CircleShape2D = CircleShape2D.new()
	cart_ash.radius = 24.0
	cart_acol.shape = cart_ash
	cart_area.add_child(cart_acol)
	cart_body.add_child(cart_area)
	root_cross.add_child(cart_body)

	var barrel_spr: Sprite2D = Sprite2D.new()
	barrel_spr.texture = TEX_BARREL
	barrel_spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	barrel_spr.position = (BROKEN_CART_POS - CROSSING_CENTER) + Vector2(-24.0, 12.0)
	barrel_spr.rotation = 0.55
	root_cross.add_child(barrel_spr)


func _build_forest_approach() -> void:
	for i: int in APPROACH_TREES.size():
		var spec: Array = APPROACH_TREES[i]
		var pos: Vector2 = Vector2(float(spec[0]), float(spec[1]))
		var tex: Texture2D = TEX_TREE_DARK_1 if int(spec[2]) == 0 else TEX_TREE_DARK_2
		var spr: Sprite2D = Sprite2D.new()
		spr.name = "ApproachTree%d" % i
		spr.texture = tex
		spr.hframes = 4
		spr.frame = i % 4
		spr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		spr.scale = Vector2(1.45, 1.45)
		spr.offset = Vector2(0.0, -float(tex.get_height()) * 0.44)
		spr.position = pos
		spr.add_to_group(&"rain_canopy_tree")
		spr.set_meta(&"canopy_radius", 46.0)
		spr.set_meta(&"canopy_offset", Vector2(0.0, -16.0))
		add_child(spr)

		var trunk: StaticBody2D = StaticBody2D.new()
		trunk.name = "ApproachTreeCol%d" % i
		trunk.position = pos + Vector2(0.0, -4.0)
		trunk.collision_mask = 0
		var col: CollisionShape2D = CollisionShape2D.new()
		var sh: CircleShape2D = CircleShape2D.new()
		sh.radius = 6.0
		col.shape = sh
		trunk.add_child(col)
		add_child(trunk)


func _build_woodcutter_shelter() -> void:
	var shelter: Node2D = Node2D.new()
	shelter.name = "AbandonedWoodcutterShelter"
	shelter.position = SHELTER_POS
	shelter.y_sort_enabled = true
	shelter.add_to_group(&"rain_shelter_zone")
	shelter.set_meta(&"rain_shelter_level", 0)
	shelter.set_meta(&"rain_shelter_open_all_sides", true)
	shelter.set_meta(&"rain_shelter_rects", [Rect2(-42.0, -20.0, 84.0, 42.0)])
	add_child(shelter)

	var branch: _ShelterBranchPath = _ShelterBranchPath.new()
	branch.name = "ShelterSidePath"
	branch.z_index = -6
	shelter.add_child(branch)

	var base_vis: _WoodcutterShelterVisual = _WoodcutterShelterVisual.new()
	base_vis.name = "ShelterPosts"
	base_vis.z_index = -1
	shelter.add_child(base_vis)

	var roof_vis: _WoodcutterShelterRoof = _WoodcutterShelterRoof.new()
	roof_vis.name = "ShelterRoof"
	roof_vis.z_index = 7
	shelter.add_child(roof_vis)

	# Kolisi pada dua tiang belakang agar pemain bisa berjalan bebas masuk berteduh di bawah atap
	var posts_col: StaticBody2D = StaticBody2D.new()
	posts_col.name = "ShelterPostCol"
	posts_col.collision_mask = 0
	for px: float in [-34.0, 34.0]:
		var col: CollisionShape2D = CollisionShape2D.new()
		var sh: RectangleShape2D = RectangleShape2D.new()
		sh.size = Vector2(8.0, 10.0)
		col.shape = sh
		col.position = Vector2(px, -10.0)
		posts_col.add_child(col)
	shelter.add_child(posts_col)

	# Tumpukan kayu & tunggul di samping pondok
	var pile_body: StaticBody2D = StaticBody2D.new()
	pile_body.name = "WoodcutterPile"
	pile_body.position = Vector2(26.0, 8.0)
	pile_body.collision_mask = 0
	var pspr: Sprite2D = Sprite2D.new()
	pspr.texture = TEX_WOODPILE
	pspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	pspr.offset = Vector2(0.0, -float(TEX_WOODPILE.get_height()) * 0.4)
	pile_body.add_child(pspr)
	var pcol: CollisionShape2D = CollisionShape2D.new()
	var psh: RectangleShape2D = RectangleShape2D.new()
	psh.size = Vector2(22.0, 10.0)
	pcol.shape = psh
	pile_body.add_child(pcol)
	shelter.add_child(pile_body)

	var stump: Sprite2D = Sprite2D.new()
	stump.name = "WoodcutterStump"
	stump.texture = TEX_STUMP
	stump.hframes = 6
	stump.frame = 0
	stump.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	stump.position = Vector2(-28.0, 18.0)
	shelter.add_child(stump)

	var moss_rock: Sprite2D = Sprite2D.new()
	moss_rock.texture = TEX_ROCK_MOSS
	moss_rock.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	moss_rock.position = Vector2(54.0, -4.0)
	shelter.add_child(moss_rock)

	# Papan catatan tua di depan pondok penebang terbengkalai
	var sign_body: StaticBody2D = StaticBody2D.new()
	sign_body.name = "WoodcutterNoteSign"
	sign_body.position = Vector2(-50.0, 8.0)
	sign_body.collision_mask = 0
	var sspr: Sprite2D = Sprite2D.new()
	sspr.texture = TEX_SIGNPOST
	sspr.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	sspr.offset = Vector2(0.0, -float(TEX_SIGNPOST.get_height()) * 0.45)
	sign_body.add_child(sspr)
	var scol: CollisionShape2D = CollisionShape2D.new()
	var ssh: RectangleShape2D = RectangleShape2D.new()
	ssh.size = Vector2(12.0, 8.0)
	scol.shape = ssh
	sign_body.add_child(scol)
	var area: ReadableProp = ReadableProp.new()
	area.name = "ReadableProp"
	area.board_id = &"sign_woodcutter_shelter"
	area.title_key = "Pondok Penebang Tua"
	area.is_notice_board = false
	area.line_keys = PackedStringArray([
		"Tumpukan kayu berlumut dan kapak tua tersisa di bawah atap miring pondok penebang. Pada tiang depannya tergores catatan arang lama tentang kayu bakar untuk tungku Kedai Daun Emas.",
		"Di batas Hutan Lumina ini angin terasa lebih senyap dan suara burung jarang terdengar. Ranting-ranting patah di tepi jalan menandakan bukan hanya penebang desa yang melintas belakangan ini.",
	])
	var acol: CollisionShape2D = CollisionShape2D.new()
	var ash: CircleShape2D = CircleShape2D.new()
	ash.radius = 24.0
	acol.shape = ash
	area.add_child(acol)
	sign_body.add_child(area)
	shelter.add_child(sign_body)

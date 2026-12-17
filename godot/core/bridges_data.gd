class_name BridgesData
extends RefCounted
## Daftar jembatan kayu horizontal resmi per wilayah (koordinat lokal, piksel).
## BenuaWorld menghapus petak air (tabrakan) di bawah jembatan horizontal ini agar pemain bisa menyeberang mulus.

const LIST: Dictionary = {
	# Area dek walkable Fisher barat (origin 240, 1280) + FishingDock timur (origin 944, 1120) untuk membebaskan collider air.
	&"desa_pesisir": [
		Rect2i(544, 1488, 256, 96),
		Rect2i(784, 1392, 112, 288),
		Rect2i(1264, 1312, 480, 160),
		Rect2i(1168, 1216, 112, 368),
		Rect2i(976, 1216, 208, 96),
		Rect2i(976, 1472, 208, 112),
	],
	&"river": [Rect2i(1208, 608, 160, 48), Rect2i(944, 240, 160, 48)],
	&"snow": [Rect2i(664, 832, 192, 48)],
	&"meadow": [Rect2i(584, 464, 192, 48)],
	&"forest": [Rect2i(520, 592, 160, 48)],
	&"swamp": [Rect2i(736, 320, 160, 48)],
}

const TEXTURES: Dictionary = {
	&"river": ["river_2.png", "river_2.png"],
	&"snow": ["snow_0.png"],
	&"meadow": ["meadow_0.png"],
	&"forest": ["river_2.png"],
	&"swamp": ["swamp_0.png"],
}

## Peta lapisan pagar depan (FrontRail) transparan berukuran sama persis dengan base jembatan untuk Y-Sort 50°.
const FRONT_RAILS: Dictionary = {
	"river_2.png": "river_2_rail.png",
	"meadow_0.png": "meadow_0_rail.png",
	"swamp_0.png": "swamp_0_rail.png",
	"snow_0.png": "snow_0_rail.png",
}

## Posisi Y kaki pagar depan dari tepi atas sprite jembatan 48 px untuk penumpukan Y-Sort.
const RAIL_SORT_OFFSET_Y: float = 38.0

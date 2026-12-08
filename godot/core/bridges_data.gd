class_name BridgesData
extends RefCounted
## Daftar jembatan kayu horizontal resmi per wilayah (koordinat lokal, piksel).
## BenuaWorld menghapus petak air (tabrakan) di bawah jembatan horizontal ini agar pemain bisa menyeberang mulus.

const LIST: Dictionary = {
	&"river": [Rect2i(1208, 608, 160, 48), Rect2i(944, 240, 160, 48)],
	&"snow": [Rect2i(664, 832, 192, 48)],
	&"meadow": [Rect2i(584, 464, 192, 48)],
	&"forest": [Rect2i(520, 592, 160, 48)],
	&"swamp": [Rect2i(736, 320, 160, 48)],
}

const TEXTURES: Dictionary = {
	&"river": ["river_2.png", "river_2.png"],
	&"snow": ["snow_0.png"],
	&"meadow": ["snow_0.png"],
	&"forest": ["river_2.png"],
	&"swamp": ["river_2.png"],
}

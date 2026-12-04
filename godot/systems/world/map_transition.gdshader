shader_type canvas_item;
// Transisi peta bergaya pixel-art retro pada FadeRect (0% biaya saat tidak transisi).
// mode 0 = Pixelated Iris Circle (berpusat pada posisi layar pemain, cocok untuk keluar-masuk rumah)
// mode 1 = Pixel Diamond Wipe (cocok untuk gua, arena, dan perpindahan wilayah)

uniform float progress : hint_range(0.0, 1.0) = 0.0;
uniform vec2 center_uv = vec2(0.50, 0.50);
uniform int mode = 0;
uniform vec4 fill_color : source_color = vec4(0.055, 0.063, 0.133, 1.0);
uniform vec4 rim_color : source_color = vec4(0.88, 0.74, 0.46, 1.0);

void fragment() {
	if (progress <= 0.001) {
		COLOR = vec4(0.0);
	} else if (progress >= 0.999) {
		COLOR = fill_color;
	} else {
		// Koreksi rasio aspek layar aktual agar lingkaran iris selalu bulat 1:1 di PC maupun Android.
		float aspect = SCREEN_PIXEL_SIZE.y / max(0.00001, SCREEN_PIXEL_SIZE.x);
		vec2 vres = vec2(270.0 * aspect, 270.0);
		vec2 px = floor(UV * vres);
		if (mode == 0) {
			vec2 cpx = floor(center_uv * vres);
			float max_r = length(vres * 0.62);
			float r = (1.0 - progress) * max_r;
			float d = length(px - cpx);
			if (d > r + 2.0) {
				COLOR = fill_color;
			} else if (d > r) {
				COLOR = rim_color;
			} else {
				COLOR = vec4(0.0);
			}
		} else {
			float cell = 16.0;
			vec2 cell_id = floor(px / cell);
			vec2 local = fract(px / cell) - 0.5;
			float manhattan = abs(local.x) + abs(local.y);
			float cols = max(1.0, vres.x / cell);
			float rows = max(1.0, vres.y / cell);
			float wave = (cell_id.x / cols + cell_id.y / rows) * 0.36;
			float thr = clamp(progress * 1.48 - wave, 0.0, 1.0);
			if (manhattan < thr) {
				COLOR = fill_color;
			} else {
				COLOR = vec4(0.0);
			}
		}
	}
}

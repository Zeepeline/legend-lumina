shader_type canvas_item;
// Goyangan angin berporos untuk properti kain/panji/jemuran/papan toko (pixel-snapped).
// Tiang kayu/batu di kiri-kanan (atau bagian atas/bawah di luar area kain) tetap 100% diam;
// hanya kain yang tergantung/berkibar yang bergoyang lembut oleh angin.

uniform int mode = 0; // 0 = panji vertikal (tiang/alas di luar UV y=[top,bot]), 1 = jemuran horizontal (tiang di sisi kiri/kanan)
uniform highp float sway_speed : hint_range(0.4, 6.0) = 2.1;
uniform float sway_pixels : hint_range(0.0, 4.0) = 1.4;
uniform highp float phase_offset = 0.0;
uniform float cloth_top : hint_range(0.0, 1.0) = 0.24;
uniform float cloth_bottom : hint_range(0.0, 1.0) = 0.80;
uniform float post_margin : hint_range(0.0, 0.4) = 0.16;

void fragment() {
	highp vec2 uv = UV;
	highp float sway_t = (sway_speed > 0.0001) ? mod(TIME, TAU / sway_speed) * sway_speed : 0.0;
	highp float ph = mod(phase_offset, TAU);
	float mask = 0.0;
	if (mode == 0) {
		// Panji gantung: bagian atas menempel ke palang (mask=0), ujung bawah kain berkibar paling kuat,
		// lalu kembali 0 pada alas batu di bawah cloth_bottom.
		if (uv.y > cloth_top && uv.y < cloth_bottom) {
			float t = (uv.y - cloth_top) / max(0.01, cloth_bottom - cloth_top);
			mask = sin(t * 3.14159) * smoothstep(0.0, 0.25, t);
		}
		float wave = sin(sway_t + ph + uv.y * 9.0) * sway_pixels * mask;
		uv.x += round(wave) * TEXTURE_PIXEL_SIZE.x;
	} else {
		// Jemuran: tiang kiri & kanan tetap kokoh (uv.x di luar [post_margin, 1-post_margin] diam),
		// kain yang menggantung di bawah tali (uv.y > cloth_top) berayun lembut!
		if (uv.x > post_margin && uv.x < (1.0 - post_margin) && uv.y > cloth_top) {
			float drop = clamp((uv.y - cloth_top) / max(0.01, 1.0 - cloth_top), 0.0, 1.0);
			float edge_x = smoothstep(post_margin, post_margin + 0.06, uv.x)
				* (1.0 - smoothstep(1.0 - post_margin - 0.06, 1.0 - post_margin, uv.x));
			mask = drop * edge_x;
		}
		float wave = sin(sway_t + ph + uv.x * 11.0 + uv.y * 4.0) * sway_pixels * mask;
		uv.x += round(wave) * TEXTURE_PIXEL_SIZE.x;
	}
	vec4 c = texture(TEXTURE, clamp(uv, vec2(0.0), vec2(1.0)));
	COLOR = c;
}

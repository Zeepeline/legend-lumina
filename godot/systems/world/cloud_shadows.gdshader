shader_type canvas_item;
// Bayangan awan berjalan (gaya organik pixel-snapped) — dioptimasi untuk Android / GL Compatibility:
// memakai 2 pembacaan tekstur noise seamless (bukan 36 evaluasi fBm prosedural per piksel).

uniform sampler2D noise_tex : repeat_enable, filter_linear;
uniform vec4 shadow_color : source_color = vec4(0.08, 0.14, 0.06, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.30;
uniform float scale_main = 0.0019;      // ukuran gumpalan awan utama
uniform float scale_detail = 0.0046;    // koyakan tepi organik
uniform float threshold = 0.61;         // ambang bentuk awan (makin besar -> awan makin jarang/kecil)
uniform float edge_soft = 0.035;        // kelembutan tepi
uniform float pixel_snap = 1.0;         // ukuran piksel dunia
uniform vec2 wind = vec2(7.0, 2.5);     // px dunia per detik
uniform float time_s = 0.0;             // diisi dari skrip

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	vec2 wp = floor(world_pos / pixel_snap) * pixel_snap;
	vec2 drift = wp - wind * time_s;
	float n1 = texture(noise_tex, drift * scale_main).r;
	float n2 = texture(noise_tex, (drift - wind * (time_s * 0.22)) * scale_detail + vec2(0.37, 0.71)).r;
	float v = n1 * 0.70 + n2 * 0.30;
	float a = smoothstep(threshold - edge_soft, threshold + edge_soft, v) * intensity;
	COLOR = vec4(shadow_color.rgb, a);
}

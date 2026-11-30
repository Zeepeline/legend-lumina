shader_type canvas_item;
// Bayangan awan berjalan — gaya "noise organik" (pilihan A dari preview):
// tiap awan = selubung oval yang tepinya diganggu fBm noise, lalu diambil ambangnya.
// Hasilnya siluet tidak beraturan, kadang dengan pecahan kecil di pinggir, gelap rata di dalam.
// Awan tersebar acak per sel grid dunia dan ikut bergeser oleh angin.

uniform vec4 shadow_color : source_color = vec4(0.08, 0.14, 0.06, 1.0);
uniform float intensity : hint_range(0.0, 1.0) = 0.40;
uniform float cell_size = 280.0;        // jarak rata-rata antar awan (px dunia)
uniform float cloud_chance : hint_range(0.0, 1.0) = 0.6; // peluang sebuah sel berisi awan
uniform vec2 cloud_radius = vec2(115.0, 50.0); // setengah lebar / setengah tinggi selubung awan
uniform float noise_size = 30.0;        // ukuran lekukan noise (px dunia)
uniform float noise_strength = 1.5;     // seberapa kuat noise mengoyak tepi
uniform float threshold = 0.28;         // ambang bentuk (makin besar -> awan makin kecil)
uniform float edge_soft = 0.03;         // kelembutan tepi
uniform float pixel_snap = 1.0;         // ukuran piksel dunia
uniform vec2 wind = vec2(7.0, 2.5);     // px dunia per detik
uniform float time_s = 0.0;             // diisi dari skrip

varying vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

vec2 hash22(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * vec3(0.1031, 0.1030, 0.0973));
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.xx + p3.yz) * p3.zy);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash12(i);
	float b = hash12(i + vec2(1.0, 0.0));
	float c = hash12(i + vec2(0.0, 1.0));
	float d = hash12(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

// fBm 4 oktaf, dinormalisasi ke 0..1
float fbm(vec2 p) {
	float s = 0.0;
	float amp = 0.5;
	for (int o = 0; o < 4; o++) {
		s += amp * vnoise(p);
		p = p * 2.0 + vec2(13.7, 7.3);
		amp *= 0.5;
	}
	return s / 0.9375;
}

// Nilai bentuk awan terbesar di titik p (px dunia, sudah digeser angin).
float cloud_value(vec2 p) {
	vec2 cell = floor(p / cell_size);
	float best = -1.0;
	for (int cy = -1; cy <= 1; cy++) {
		for (int cx = -1; cx <= 1; cx++) {
			vec2 id = cell + vec2(float(cx), float(cy));
			if (hash12(id + 7.13) > cloud_chance) {
				continue;
			}
			vec2 center = (id + 0.5 + (hash22(id) - 0.5) * 0.4) * cell_size;
			vec2 rad = cloud_radius * mix(0.8, 1.2, hash12(id + 3.7));
			vec2 d = (p - center) / rad;
			float e = 1.0 - dot(d, d);
			// Noise maksimal ±0.5*strength, jadi di luar jangkauan ini tidak mungkin lolos ambang
			if (e < threshold - 0.5 * noise_strength) {
				continue;
			}
			vec2 seed = hash22(id + 21.3) * 1000.0;
			float v = e + (fbm(p / noise_size + seed) - 0.5) * noise_strength;
			best = max(best, v);
		}
	}
	return best;
}

void fragment() {
	vec2 wp = floor(world_pos / pixel_snap) * pixel_snap;
	float v = cloud_value(wp - wind * time_s);
	float a = smoothstep(threshold - edge_soft, threshold + edge_soft, v) * intensity;
	COLOR = vec4(shadow_color.rgb, a);
}

shader_type canvas_item;
// Goyangan kanopi pohon + dukungan opsional jendela intip Bayer 4x4 saat pemain berjalan di balik pohon raksasa.

global uniform vec2 player_world_pos;

uniform float sway_speed : hint_range(0.2, 5.0) = 1.6;
uniform float sway_pixels : hint_range(0.0, 6.0) = 2.0;
uniform float phase_offset : hint_range(0.0, 6.28) = 0.0;
uniform float cutout_amount : hint_range(0.0, 1.0) = 0.0;
uniform float radius_px : hint_range(12.0, 48.0) = 26.0;

varying highp vec2 v_world_pos;

float bayer4(highp ivec2 p) {
	int idx = (p.y & 3) * 4 + (p.x & 3);
	const float m[16] = float[16](
		0.0/16.0,  8.0/16.0,  2.0/16.0, 10.0/16.0,
		12.0/16.0, 4.0/16.0, 14.0/16.0,  6.0/16.0,
		3.0/16.0, 11.0/16.0,  1.0/16.0,  9.0/16.0,
		15.0/16.0, 7.0/16.0, 13.0/16.0,  5.0/16.0
	);
	return m[idx];
}

void vertex() {
	float crown = clamp((-VERTEX.y - 12.0) / 65.0, 0.0, 1.0);
	highp float sway_t = mod(TIME, TAU / max(sway_speed, 0.001)) * sway_speed;
	float wave = sin(sway_t + phase_offset) * sway_pixels * crown;
	VERTEX.x += wave;
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Di Godot 4 canvas_item fragment(), COLOR sudah berisi texture(TEXTURE, UV) * vertex_modulate.
	vec4 col = COLOR;
	if (col.a < 0.05) {
		discard;
	}
	if (cutout_amount > 0.01) {
		highp vec2 p_pos = player_world_pos;
		highp float dist = distance(v_world_pos, p_pos);
		float safe_r = max(radius_px, 1.0);
		float edge = smoothstep(safe_r * 0.42, safe_r, dist);
		float keep_prob = mix(1.0, edge, cutout_amount);
		highp ivec2 bayer_px = ivec2(floor(v_world_pos));
		if (keep_prob < bayer4(bayer_px) + 0.01) {
			discard;
		}
	}
	COLOR = col;
}

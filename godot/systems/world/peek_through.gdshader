shader_type canvas_item;
// Jendela intip bundar berpola Bayer 4x4 (retro pixel-art dither) di sekitar pemain saat berada
// di belakang atap bangunan: seluruh bangunan tetap solid & hangat sementara Arka terbaca jelas!

global uniform vec2 player_world_pos;

uniform float cutout_amount : hint_range(0.0, 1.0) = 0.0;
uniform float radius_px : hint_range(12.0, 48.0) = 25.0;

varying vec2 v_world_pos;

float bayer4(ivec2 p) {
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
	v_world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

void fragment() {
	// Di Godot 4 canvas_item fragment(), COLOR sudah berisi texture(TEXTURE, UV) * vertex_modulate.
	vec4 col = COLOR;
	if (col.a < 0.05) {
		discard;
	}
	if (cutout_amount > 0.01) {
		float dist = length(v_world_pos - player_world_pos);
		float edge = smoothstep(radius_px * 0.42, radius_px, dist);
		float keep_prob = mix(1.0, edge, cutout_amount);
		if (keep_prob < bayer4(ivec2(floor(v_world_pos))) + 0.01) {
			discard;
		}
	}
	COLOR = col;
}

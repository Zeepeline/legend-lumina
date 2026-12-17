shader_type canvas_item;
// Gelombang angin dunia + efek semak/rumput menyibak saat pemain lewat (pixel-snapped, nol CPU _process).

global uniform vec2 player_world_pos;

uniform float sway_speed : hint_range(0.4, 5.0) = 1.9;
uniform float sway_pixels : hint_range(0.0, 4.0) = 1.3;
uniform float part_radius : hint_range(8.0, 40.0) = 22.0;
uniform float part_pixels : hint_range(0.0, 8.0) = 3.2;

void vertex() {
	// Akar di bawah (UV.y = 1.0) diam 100%, puncak daun (UV.y = 0.0) bergoyang paling lentur
	float crown = pow(clamp(1.0 - UV.y, 0.0, 1.0), 1.35);
	// Posisi akar node di dunia dari kolom translasi MODEL_MATRIX (highp bebas jitter kuantisasi FP16 >16.384 px di GLES3)
	highp vec2 root_world = MODEL_MATRIX[3].xy;
	highp float t_ang = mod(TIME * sway_speed, TAU);
	highp float rx = mod(root_world.x * 0.032 + root_world.y * 0.021, TAU);
	float gust = sin(t_ang + rx) * sway_pixels;
	// Reaksi menyibak saat Arka berjalan melewati/mendekati semak atau rumput tinggi
	highp vec2 diff = root_world - player_world_pos;
	highp float dist = length(diff);
	float prox = clamp(1.0 - dist / max(1.0, part_radius), 0.0, 1.0);
	float dir_x = (abs(diff.x) > 0.5) ? sign(diff.x) : 1.0;
	float push_x = dir_x * prox * prox * part_pixels;
	highp float rustle_ang = mod(TIME * 18.0, TAU) + mod(root_world.x, TAU);
	float rustle = sin(rustle_ang) * prox * 0.8;
	VERTEX.x += round((gust + push_x + rustle) * crown);
}

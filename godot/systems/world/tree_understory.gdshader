shader_type canvas_item;
render_mode unshaded;

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
// Warna padat yang sedikit lebih gelap dibaca sebagai rumput lebih tebal,
// bukan bayangan kanopi. Tidak ada gradasi pusat-ke-tepi.
uniform vec3 thick_grass_tint : source_color = vec3(0.84, 0.90, 0.80);

void fragment() {
	vec4 mask = texture(TEXTURE, UV);
	if (mask.a < 0.5) {
		discard;
	}
	vec4 ground = textureLod(screen_texture, SCREEN_UV, 0.0);
	float green_dominance = ground.g - max(ground.r, ground.b);
	float is_grass = smoothstep(0.025, 0.10, green_dominance);
	if (is_grass < 0.01) {
		discard;
	}
	vec3 shaded_ground = ground.rgb * thick_grass_tint;
	COLOR = vec4(shaded_ground, mask.a * is_grass);
}

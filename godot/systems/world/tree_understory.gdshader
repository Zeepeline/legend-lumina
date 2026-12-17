shader_type canvas_item;
render_mode blend_mix;

// Warna padat yang sedikit lebih gelap dibaca sebagai bayangan teduh di bawah kanopi,
// ringan untuk tiled GPU Android (GL Compatibility) tanpa pembacaan SCREEN_TEXTURE.
uniform vec3 thick_grass_tint : source_color = vec3(0.84, 0.90, 0.80);
uniform float strength : hint_range(0.0, 2.0) = 1.0;

void fragment() {
	float mask_alpha = step(0.5, texture(TEXTURE, UV).a);
	vec3 absorb = clamp(vec3(1.0) - thick_grass_tint, vec3(0.0), vec3(1.0));
	float shade_alpha = clamp(dot(absorb, vec3(0.35, 0.45, 0.20)) * strength, 0.0, 0.65);
	vec3 shade_rgb = clamp((thick_grass_tint - vec3(0.76)) * 1.15, vec3(0.0), vec3(1.0));
	COLOR = vec4(shade_rgb * COLOR.rgb, mask_alpha * shade_alpha * COLOR.a);
}

shader_type canvas_item;
// Rig hewan (QuadRig) & benda: piksel PALING LUAR siluet yang sudah dirakit diwarnai hitam garis tepi (sama dengan
// warna garis tepi tokoh, rig_outline.gdshader) — siluet tidak bertambah besar, gambar asli tetap di dalamnya.
// Dipasang pada DisplaySprite yang menampilkan PixelViewport, jadi kaki/kepala yang bergerak tetap rapi.

uniform vec4 outline_color : source_color = vec4(0.078, 0.063, 0.075, 1.0);

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		COLOR = vec4(0.0);
	} else {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float e = step(texture(TEXTURE, UV + vec2(px.x, 0.0)).a, 0.5) + step(texture(TEXTURE, UV - vec2(px.x, 0.0)).a, 0.5)
			+ step(texture(TEXTURE, UV + vec2(0.0, px.y)).a, 0.5) + step(texture(TEXTURE, UV - vec2(0.0, px.y)).a, 0.5);
		COLOR = e > 0.5 ? outline_color : vec4(c.rgb, 1.0);
	}
}

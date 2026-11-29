shader_type canvas_item;
// Garis tepi 1 px untuk tiap potongan lengan/kaki (RigLimb) di dalam rig, supaya lengan yang menempel di depan
// badan (tampak samping/serong) tetap terpisah jelas oleh garis gelap. Gambar potongan sudah diputar RotSprite,
// jadi garisnya ikut rapi. Garis TIDAK digambar di sekitar sendi (tengah sel = bahu/pinggul/siku) supaya tidak
// muncul garis melintang di bahu atau siku.

uniform vec4 outline_color : source_color = vec4(0.078, 0.063, 0.075, 1.0);
uniform float cell = 48.0;
uniform float joint_radius = 3.5;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		vec2 px = TEXTURE_PIXEL_SIZE;
		float a = texture(TEXTURE, UV + vec2(px.x, 0.0)).a + texture(TEXTURE, UV - vec2(px.x, 0.0)).a
			+ texture(TEXTURE, UV + vec2(0.0, px.y)).a + texture(TEXTURE, UV - vec2(0.0, px.y)).a;
		vec2 in_cell = mod(UV / px, cell);
		float d = length(in_cell - vec2(cell * 0.5));
		COLOR = (a > 0.5 && d > joint_radius) ? outline_color : vec4(0.0);
	} else {
		COLOR = vec4(c.rgb, 1.0);
	}
}

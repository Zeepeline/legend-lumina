shader_type canvas_item;
// Garis tepi 1 px untuk potongan lengan/kaki (RigLimb) yang menempel di DEPAN bagian lain (badan, kaki, lengan),
// supaya tetap terpisah jelas saat tampak samping/serong. Gambar potongan sudah diputar RotSprite, jadi garisnya
// ikut rapi. Garis hanya digambar di atas piksel yang sudah terisi (dibaca dari layar): di luar badan, garis siluet
// DisplaySprite (rig_outline) yang bertugas, jadi tepi luar tetap 1 px. Di sekitar sendi (tengah sel = bahu/pinggul/
// siku) garis tidak digambar supaya tidak muncul garis melintang.

uniform vec4 outline_color : source_color = vec4(0.078, 0.063, 0.075, 1.0);
uniform float cell = 48.0;
uniform float joint_radius = 2.5;
uniform bool enabled = true;
// Kaki & lengan atas: garis di sekitar pangkal (pinggul/bahu, setengah atas sel) tidak digambar supaya menyambung
// dengan celana/bahu di badan tanpa garis takik.
uniform bool skip_top = false;
uniform sampler2D screen_tex : hint_screen_texture, filter_nearest;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		COLOR = vec4(0.0);
		if (enabled) {
			vec2 px = TEXTURE_PIXEL_SIZE;
			float a = texture(TEXTURE, UV + vec2(px.x, 0.0)).a + texture(TEXTURE, UV - vec2(px.x, 0.0)).a
				+ texture(TEXTURE, UV + vec2(0.0, px.y)).a + texture(TEXTURE, UV - vec2(0.0, px.y)).a;
			vec2 in_cell = mod(UV / px, cell);
			float d = length(in_cell - vec2(cell * 0.5));
			if (skip_top && in_cell.y < cell * 0.5 + 2.0) {
				d = 0.0;
			}
			float under = texture(screen_tex, SCREEN_UV).a;
			if (a > 0.5 && d > joint_radius && under > 0.5) {
				COLOR = outline_color;
			}
		}
	} else {
		COLOR = vec4(c.rgb, 1.0);
	}
}

shader_type canvas_item;

// Runtime 6-Tone Palette Recolor Shader untuk ModularCharacterV2
// Memetakan 7 warna kanonik layer PNG (HI, MID, MID_SH, SH, TRIM_HI, TRIM_SH, OUTLINE) ke warna kustom apa pun!
uniform vec4 col_hi : source_color = vec4(0.416, 0.659, 0.353, 1.0);
uniform vec4 col_mid : source_color = vec4(0.282, 0.510, 0.235, 1.0);
uniform vec4 col_sh : source_color = vec4(0.173, 0.345, 0.149, 1.0);
uniform vec4 col_trim_hi : source_color = vec4(0.910, 0.753, 0.376, 1.0);
uniform vec4 col_trim_sh : source_color = vec4(0.604, 0.424, 0.157, 1.0);
uniform vec4 col_outline : source_color = vec4(0.243, 0.133, 0.102, 1.0);
// false = warna asli tekstur (dipakai badan, yang tidak punya palet).
uniform bool recolor = true;
// Khusus badan: pengali warna kulit dan warna mata (alpha 0 = mata dasar).
uniform vec4 skin_tint = vec4(1.0);
uniform vec4 eye_color = vec4(0.0);
// Garis air: semua di bawah water_y (piksel lokal karakter, 0 = telapak) disembunyikan.
uniform bool water_on = false;
uniform float water_y = 0.0;
uniform vec4 foam_color : source_color = vec4(0.86, 0.96, 1.0, 1.0);
uniform vec4 tint_color : source_color = vec4(0.24, 0.56, 0.78, 1.0);

varying highp vec2 local_px;

void vertex() {
	local_px = VERTEX;
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.5) {
		discard;
	}
	vec4 out_c;
	if (c.r < 0.35 && c.g < 0.25) {
		out_c = col_outline;
	} else if (c.r > c.b + 0.15) {
		out_c = (c.r > 0.80) ? col_trim_hi : col_trim_sh;
	} else {
		if (c.r > 0.84) {
			out_c = col_hi;
		} else if (c.r > 0.66) {
			out_c = col_mid;
		} else if (c.r > 0.49) {
			out_c = mix(col_mid, col_sh, 0.48);
		} else {
			out_c = col_sh;
		}
	}
	if (!recolor) {
		out_c = c;
		if (c.b > c.r * 1.8) {
			out_c.rgb = mix(c.rgb, eye_color.rgb, step(0.5, eye_color.a));
		} else if (c.r > c.b + 0.10) {
			out_c.rgb = c.rgb * skin_tint.rgb;
		}
	}
	if (water_on) {
		highp float px = floor(local_px.x);
		highp float wt = mod(TIME, TAU / 5.2) * 5.2;
		highp float below = floor(local_px.y) - water_y - round(sin(mod(px * 0.48, TAU) + wt) * 0.65);
		if (below > 0.5) {
			discard;
		} else if (below > -0.5) {
			out_c.rgb = mix(out_c.rgb, foam_color.rgb, 0.78);
		} else if (below > -1.5) {
			out_c.rgb = mix(out_c.rgb, tint_color.rgb, 0.22);
		}
	}
	COLOR = vec4(out_c.rgb, c.a);
}

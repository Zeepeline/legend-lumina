shader_type canvas_item;
// Memotong bagian tubuh bawah karakter di garis permukaan air saat berenang / awal mantle,
// lengkap dengan 1 px garis buih adaptif dan pantulan air di tepi atas air.

uniform float cell_ox = 0.0;
uniform float cell_oy = 0.0;
uniform float clip_cell_y = 88.0;
uniform float wave_amp = 0.65;
uniform vec4 foam_color : source_color = vec4(0.86, 0.96, 1.0, 1.0);
uniform vec4 tint_color : source_color = vec4(0.24, 0.56, 0.78, 1.0);

varying highp vec2 v_cell_pos;

void vertex() {
	v_cell_pos = vec2(cell_ox, cell_oy) + VERTEX;
}

void fragment() {
	vec4 c = COLOR;
	if (clip_cell_y < 87.5 && c.a > 0.01) {
		highp float px = floor(v_cell_pos.x);
		highp float py = floor(v_cell_pos.y);
		highp float wt = mod(TIME, TAU / 5.2) * 5.2;
		highp float cut_y = floor(clip_cell_y) + round(sin(mod(px * 0.48, TAU) + wt) * wave_amp);
		if (py > cut_y) {
			c.a = 0.0;
		} else if (abs(py - cut_y) < 0.5) {
			c.rgb = mix(c.rgb, foam_color.rgb, 0.78 * foam_color.a);
		} else if (abs(py - (cut_y - 1.0)) < 0.5) {
			c.rgb = mix(c.rgb, tint_color.rgb, 0.22 * tint_color.a);
		}
	}
	COLOR = c;
}

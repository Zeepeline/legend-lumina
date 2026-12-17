shader_type canvas_item;
// Shader tempur pixel-art untuk musuh:
// 1) Hit-flash putih krem solid yang bekerja pada GL Compatibility (termasuk piksel gelap)
// 2) Telegraph rim glow oranye-hangat saat musuh ancang-ancang menyerang (inner 1-px silhouette, aman dari batas atlas)
// 3) Pixel dissolve berpinggir bara emas saat musuh dikalahkan

uniform float flash_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 flash_color : source_color = vec4(1.0, 0.97, 0.90, 1.0);
uniform float rim_amount : hint_range(0.0, 1.0) = 0.0;
uniform vec4 rim_color : source_color = vec4(1.0, 0.44, 0.20, 1.0);
uniform float dissolve_t : hint_range(0.0, 1.0) = 0.0;
uniform vec4 dissolve_edge_color : source_color = vec4(1.0, 0.86, 0.36, 1.0);

void fragment() {
	// Di Godot 4 canvas_item fragment(), COLOR sudah berisi texture(TEXTURE, UV) * vertex_modulate.
	vec4 col = COLOR;
	if (col.a < 0.05) {
		discard;
	}

	// 3) Pixel dissolve saat mati
	if (dissolve_t > 0.001) {
		highp vec2 px = floor(UV / TEXTURE_PIXEL_SIZE);
		highp vec3 p3 = fract(vec3(px.xyx) * 0.1031);
		p3 += dot(p3, p3.yzx + 33.33);
		highp float h = fract((p3.x + p3.y) * p3.z);
		float thresh = h * 0.72 + fract(UV.y * 1.0) * 0.28;
		float cut = dissolve_t * 1.16;
		if (thresh < cut - 0.14) {
			discard;
		}
		if (thresh < cut) {
			col.rgb = dissolve_edge_color.rgb;
		}
	}

	// 2) Telegraph warning rim pada piksel tepi luar sprite
	if (rim_amount > 0.01) {
		highp vec2 d = TEXTURE_PIXEL_SIZE;
		float a_n = texture(TEXTURE, UV + vec2(0.0, -d.y)).a;
		float a_s = texture(TEXTURE, UV + vec2(0.0, d.y)).a;
		float a_w = texture(TEXTURE, UV + vec2(-d.x, 0.0)).a;
		float a_e = texture(TEXTURE, UV + vec2(d.x, 0.0)).a;
		float is_edge = step(min(min(a_n, a_s), min(a_w, a_e)), 0.15);
		highp float t_rim = mod(TIME, TAU / 22.0) * 22.0;
		highp float pulse = 0.72 + 0.28 * sin(t_rim);
		col.rgb = mix(col.rgb, rim_color.rgb, is_edge * rim_amount * pulse);
	}

	// 1) Solid hit-flash (krem-putih hangat)
	col.rgb = mix(col.rgb, flash_color.rgb, flash_amount);
	COLOR = col;
}

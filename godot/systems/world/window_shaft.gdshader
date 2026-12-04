shader_type canvas_item;
render_mode blend_add, unshaded;
// Berkas sinar lembut berbentuk trapesium miring dari jendela interior (tanpa tepi kotak kaku).

uniform vec4 shaft_color : source_color = vec4(1.0, 0.94, 0.74, 0.24);
uniform float slant = 0.34;
uniform float top_width = 0.32;
uniform float bottom_width = 0.62;
uniform float motes_strength : hint_range(0.0, 1.0) = 0.24;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	float center_x = 0.26 + UV.y * slant;
	float half_w = mix(top_width, bottom_width, UV.y) * 0.5;
	float edge = 1.0 - smoothstep(half_w * 0.42, half_w, abs(UV.x - center_x));
	float vfade = smoothstep(0.0, 0.12, UV.y) * (1.0 - smoothstep(0.28, 1.0, UV.y));
	float breathe = 0.92 + 0.08 * sin(TIME * 0.7 + UV.x * 4.0);
	float stripes = 0.80 + 0.20 * sin((UV.x - center_x) * 26.0);
	float a = edge * vfade * stripes * breathe * shaft_color.a;
	vec2 px = floor(UV * vec2(36.0, 48.0) + vec2(0.0, -TIME * 1.1));
	float m = hash12(px + vec2(9.0, 4.0));
	float mote = step(0.991, m) * edge * vfade * motes_strength;
	COLOR = vec4(shaft_color.rgb, clamp(a + mote, 0.0, 0.40));
}

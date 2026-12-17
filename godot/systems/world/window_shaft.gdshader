shader_type canvas_item;
render_mode blend_add, unshaded;
// Berkas sinar lembut berbentuk trapesium miring dari jendela interior (tanpa tepi kotak kaku).

uniform vec4 shaft_color : source_color = vec4(1.0, 0.94, 0.74, 0.24);
uniform float slant = 0.34;
uniform float top_width = 0.32;
uniform float bottom_width = 0.62;
uniform float motes_strength : hint_range(0.0, 1.0) = 0.24;

highp float hash12(highp vec2 p) {
	highp vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	highp vec2 uv = UV;
	float center_x = 0.26 + uv.y * slant;
	float half_w = mix(top_width, bottom_width, uv.y) * 0.5;
	float edge = 1.0 - smoothstep(half_w * 0.42, half_w, abs(uv.x - center_x));
	float vfade = smoothstep(0.0, 0.12, uv.y) * (1.0 - smoothstep(0.28, 1.0, uv.y));
	highp float t_breathe = mod(TIME, TAU / 0.7) * 0.7;
	float breathe = 0.92 + 0.08 * sin(t_breathe + uv.x * 4.0);
	float stripes = 0.80 + 0.20 * sin(mod((uv.x - center_x) * 26.0, TAU));
	float a = edge * vfade * stripes * breathe * shaft_color.a;
	highp float t_mote = mod(TIME, 10000.0 / 1.1) * 1.1;
	highp vec2 px = floor(uv * vec2(36.0, 48.0) + vec2(0.0, -t_mote));
	highp float m = hash12(px + vec2(9.0, 4.0));
	float mote = step(0.991, m) * edge * vfade * motes_strength;
	COLOR = vec4(shaft_color.rgb, clamp(a + mote, 0.0, 0.40));
}

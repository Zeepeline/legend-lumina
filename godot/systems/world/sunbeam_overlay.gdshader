shader_type canvas_item;
render_mode blend_add, unshaded;
// Berkas cahaya matahari miring dari kiri-atas (pagi & golden hour) dengan debu cahaya pixel-snapped.
// Nol pembacaan screen_texture — sangat ringan di GL Compatibility / Android.

uniform vec4 ray_color : source_color = vec4(1.0, 0.96, 0.80, 0.10);
uniform float intensity : hint_range(0.0, 1.0) = 1.0;
uniform float slant = 0.48;
uniform float ray_freq = 11.0;
uniform float motes_strength : hint_range(0.0, 1.0) = 0.28;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	if (intensity <= 0.001) {
		COLOR = vec4(0.0);
	} else {
		vec2 uv = UV;
		float coord = uv.x - uv.y * slant;
		float b1 = sin(coord * ray_freq + 0.4 + TIME * 0.08) * 0.5 + 0.5;
		float b2 = sin(coord * (ray_freq * 1.65) - 1.1 + TIME * 0.14) * 0.5 + 0.5;
		float rays = pow(b1 * 0.65 + b2 * 0.35, 1.9);
		float vfade = smoothstep(0.0, 0.14, uv.y) * (1.0 - smoothstep(0.32, 0.96, uv.y));
		float hfade = smoothstep(0.0, 0.20, uv.x) * (1.0 - smoothstep(0.80, 1.0, uv.x));
		float alpha = rays * vfade * hfade * ray_color.a * intensity;
		vec2 drift = vec2(floor(TIME * 1.2), -floor(TIME * 0.8));
		vec2 px = floor(uv * vec2(140.0, 80.0)) + drift;
		float m = hash12(px + vec2(3.0, 7.0));
		float tw = sin(TIME * 2.2 + m * 62.8) * 0.5 + 0.5;
		float mote = step(0.9955, m) * tw * vfade * hfade * (0.4 + 0.6 * rays) * motes_strength * intensity;
		COLOR = vec4(ray_color.rgb, clamp(alpha + mote * 0.32, 0.0, 0.40));
	}
}

shader_type canvas_item;
// Cozy 1-pass Split-Toning + Soft Black Lift + Contextual Vignette (Layer 4, di bawah UI).
// Mengikuti aturan ART_BIBLE.md: bayangan bergeser ke biru-teal/nila, sorotan ke kuning/krem, tanpa hitam pekat.

uniform sampler2D screen_texture : hint_screen_texture, repeat_disable, filter_nearest;
uniform vec3 shadow_tint : source_color = vec3(0.82, 0.94, 1.0);
uniform vec3 shadow_lift : source_color = vec3(0.014, 0.032, 0.044);
uniform vec3 highlight_tint : source_color = vec3(1.04, 1.01, 0.92);
uniform vec3 highlight_lift : source_color = vec3(0.014, 0.010, 0.0);
uniform float split_strength : hint_range(0.0, 1.0) = 0.50;
uniform float saturation : hint_range(0.5, 1.5) = 1.07;
uniform float contrast : hint_range(0.8, 1.3) = 1.02;
uniform float vignette_strength : hint_range(0.0, 0.8) = 0.09;
uniform vec3 vignette_color : source_color = vec3(0.08, 0.14, 0.16);
uniform highp vec2 viewport_size = vec2(480.0, 270.0);

void fragment() {
	vec4 base = textureLod(screen_texture, SCREEN_UV, 0.0);
	vec3 c = base.rgb;
	float lum = dot(c, vec3(0.299, 0.587, 0.114));
	float sh_w = (1.0 - smoothstep(0.06, 0.54, lum)) * split_strength;
	float hi_w = smoothstep(0.46, 0.94, lum) * split_strength;
	c = mix(c, c * shadow_tint + shadow_lift, sh_w);
	c = mix(c, c * highlight_tint + highlight_lift, hi_w);
	float lum2 = dot(c, vec3(0.299, 0.587, 0.114));
	c = mix(vec3(lum2), c, saturation);
	c = (c - 0.5) * contrast + 0.5;
	highp float aspect_ratio = (viewport_size.x / max(viewport_size.y, 1.0)) / (480.0 / 270.0);
	highp float vig_x_scale = 1.22 * clamp(aspect_ratio, 0.75, 1.45);
	vec2 d = (SCREEN_UV - 0.5) * vec2(vig_x_scale, 1.0);
	float vig = smoothstep(0.32, 0.94, length(d)) * vignette_strength;
	c = mix(c, vignette_color, vig);
	COLOR = vec4(clamp(c, 0.0, 1.0), 1.0);
}

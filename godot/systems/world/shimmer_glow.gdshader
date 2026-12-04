shader_type canvas_item;
// Kilau diagonal berkala (shine sweep) + denyut lembut untuk peti harta belum dibuka & kristal/objek penting.
// Nol screen_texture — sangat ringan di GL Compatibility / Android.

uniform vec4 shine_color : source_color = vec4(1.0, 0.96, 0.76, 1.0);
uniform float shine_strength : hint_range(0.0, 1.0) = 0.52;
uniform float cycle_seconds : hint_range(1.5, 8.0) = 3.8;
uniform float band_width : hint_range(0.04, 0.35) = 0.16;
uniform float phase_offset = 0.0;
uniform float pulse_strength : hint_range(0.0, 0.3) = 0.08;

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.08) {
		discard;
	}
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	// Lewati outline sangat gelap agar garis tepi pixel art tetap tajam
	float not_outline = smoothstep(0.14, 0.28, lum);
	float cyc = fract((TIME + phase_offset) / cycle_seconds);
	float sweep_pos = cyc * 3.6 - 0.5;
	float diag = UV.x * 0.75 + UV.y * 0.55;
	float band = 1.0 - smoothstep(0.0, band_width, abs(diag - sweep_pos));
	float pulse = (sin(TIME * 2.4 + phase_offset * 6.28) * 0.5 + 0.5) * pulse_strength;
	float k = clamp((band * shine_strength + pulse) * not_outline, 0.0, 0.85);
	vec3 col = mix(c.rgb, shine_color.rgb, k);
	COLOR = vec4(col, c.a);
}

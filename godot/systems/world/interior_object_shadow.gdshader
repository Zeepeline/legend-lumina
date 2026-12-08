shader_type canvas_item;

uniform vec4 shadow_color : source_color = vec4(0.08, 0.04, 0.03, 0.56);
uniform vec2 shadow_offset = vec2(2.5, 4.0);
uniform float contact_strength : hint_range(0.0, 1.0) = 0.68;
uniform float cast_strength : hint_range(0.0, 1.0) = 0.54;

void fragment() {
	float self_a = texture(TEXTURE, UV).a;
	if (self_a > 0.5) {
		COLOR = vec4(0.0);
	} else {
		vec2 px = TEXTURE_PIXEL_SIZE;

		// Contact shadow (AO) tepat di bawah dan sisi dasar objek
		vec2 u1 = UV - vec2(0.0, 1.0) * px;
		vec2 u2 = UV - vec2(0.0, 2.0) * px;
		vec2 u3 = UV - vec2(1.0, 1.0) * px;
		vec2 u4 = UV - vec2(-1.0, 1.0) * px;
		float c1 = (u1.x >= 0.0 && u1.x <= 1.0 && u1.y >= 0.0 && u1.y <= 1.0) ? texture(TEXTURE, u1).a : 0.0;
		float c2 = (u2.x >= 0.0 && u2.x <= 1.0 && u2.y >= 0.0 && u2.y <= 1.0) ? texture(TEXTURE, u2).a : 0.0;
		float c3 = (u3.x >= 0.0 && u3.x <= 1.0 && u3.y >= 0.0 && u3.y <= 1.0) ? texture(TEXTURE, u3).a : 0.0;
		float c4 = (u4.x >= 0.0 && u4.x <= 1.0 && u4.y >= 0.0 && u4.y <= 1.0) ? texture(TEXTURE, u4).a : 0.0;
		float contact = max(c1 * 0.92, max(c2 * 0.66, max(c3, c4) * 0.62)) * contact_strength;

		// Directional cast shadow lembut jatuh ke lantai sesuai arah cahaya ruangan
		vec2 s1 = UV - shadow_offset * 0.35 * px;
		vec2 s2 = UV - shadow_offset * 0.65 * px;
		vec2 s3 = UV - shadow_offset * 0.95 * px;
		vec2 s4 = UV - shadow_offset * 1.25 * px;
		float a1 = (s1.x >= 0.0 && s1.x <= 1.0 && s1.y >= 0.0 && s1.y <= 1.0) ? texture(TEXTURE, s1).a * 0.86 : 0.0;
		float a2 = (s2.x >= 0.0 && s2.x <= 1.0 && s2.y >= 0.0 && s2.y <= 1.0) ? texture(TEXTURE, s2).a * 0.68 : 0.0;
		float a3 = (s3.x >= 0.0 && s3.x <= 1.0 && s3.y >= 0.0 && s3.y <= 1.0) ? texture(TEXTURE, s3).a * 0.48 : 0.0;
		float a4 = (s4.x >= 0.0 && s4.x <= 1.0 && s4.y >= 0.0 && s4.y <= 1.0) ? texture(TEXTURE, s4).a * 0.28 : 0.0;
		float cast_a = max(max(a1, a2), max(a3, a4)) * cast_strength;

		float a = clamp(max(contact, cast_a), 0.0, 1.0) * shadow_color.a;
		COLOR = vec4(shadow_color.rgb, a);
	}
}

shader_type canvas_item;

uniform bool recolor_enabled = false;
uniform float roof_cutoff_y : hint_range(0.0, 1.0) = 0.56;
uniform vec4 col_dark : source_color = vec4(0.20, 0.30, 0.52, 1.0);
uniform vec4 col_mid : source_color = vec4(0.32, 0.48, 0.76, 1.0);
uniform vec4 col_hi : source_color = vec4(0.50, 0.68, 0.92, 1.0);

void fragment() {
	vec4 tex = texture(TEXTURE, UV);
	if (tex.a < 0.1) {
		discard;
	}
	if (!recolor_enabled || UV.y > roof_cutoff_y) {
		COLOR = tex;
	} else {
		float maxc = max(tex.r, max(tex.g, tex.b));
		float minc = min(tex.r, min(tex.g, tex.b));
		float sat = maxc - minc;
		float lum = dot(tex.rgb, vec3(0.299, 0.587, 0.114));
		// Hanya warnai ulang genteng atap (hindari outline gelap & dinding plester krem terang/kayu cerah)
		bool is_roof_hue = (tex.r > tex.b + 0.06 && sat > 0.12) || (tex.b > tex.r + 0.05 && sat > 0.08);
		bool is_plaster = (lum > 0.76 && tex.r > 0.78 && tex.g > 0.70 && tex.b > 0.50);
		if (lum < 0.14 || !is_roof_hue || is_plaster) {
			COLOR = tex;
		} else {
			float t = clamp((lum - 0.18) / 0.56, 0.0, 1.0);
			vec3 mapped = t < 0.5
				? mix(col_dark.rgb, col_mid.rgb, t * 2.0)
				: mix(col_mid.rgb, col_hi.rgb, (t - 0.5) * 2.0);
			COLOR = vec4(mapped, tex.a);
		}
	}
}

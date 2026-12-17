shader_type canvas_item;
// Shader permukaan air pixel-snapped di koordinat dunia (bebas cacat sambungan atlas TileMapLayer).
// Mendukung riak horizontal, caustics matahari dangkal, pantulan langit/awan (Danau Cermin), & bintang malam.

uniform vec3 sky_color : source_color = vec3(0.58, 0.84, 0.96);
uniform vec3 cloud_color : source_color = vec3(0.96, 0.98, 0.94);
uniform vec3 caustic_color : source_color = vec3(0.84, 0.97, 0.95);
uniform float reflection_strength : hint_range(0.0, 0.8) = 0.25;
uniform float caustic_strength : hint_range(0.0, 0.6) = 0.13;
uniform float star_strength : hint_range(0.0, 1.0) = 0.0;
uniform float ripple_speed : hint_range(0.2, 3.0) = 1.0;

varying highp vec2 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
}

highp float hash12(highp vec2 p) {
	highp vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

highp float vnoise(highp vec2 p) {
	highp vec2 i = floor(p);
	highp vec2 f = fract(p);
	highp vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash12(i), hash12(i + vec2(1.0, 0.0)), u.x),
		mix(hash12(i + vec2(0.0, 1.0)), hash12(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	if (c.a < 0.1) {
		discard;
	}
	highp float t_base = mod(TIME, 3600.0);
	highp float t = t_base * ripple_speed;
	highp vec2 wp = floor(world_pos);
	highp float rip = sin(mod(wp.y * 0.30 + t * 1.55 + sin(mod(wp.x * 0.07, 6.2831853)) * 1.2, 6.2831853));
	highp vec2 rwp = wp + vec2(floor(rip * 2.0), 0.0);

	vec3 col = c.rgb;

	// Pantulan langit & awan berjalan
	if (reflection_strength > 0.005) {
		float cn1 = vnoise((rwp - vec2(t * 3.2, t * 0.9)) * 0.015);
		float cn2 = vnoise((rwp - vec2(t * 4.8, t * 1.4)) * 0.036 + vec2(11.3, 4.7));
		float cloud = smoothstep(0.56, 0.74, cn1 * 0.72 + cn2 * 0.28);
		float band = sin(mod(wp.y * 0.15 + wp.x * 0.03 + t * 1.05, 6.2831853)) * 0.5 + 0.5;
		col = mix(col, sky_color, reflection_strength * (0.28 + 0.16 * band));
		col = mix(col, cloud_color, cloud * reflection_strength * 0.90);
	}

	// Caustics jaring cahaya matahari dangkal
	if (caustic_strength > 0.005) {
		float n1 = vnoise(rwp * 0.055 + vec2(t * 0.20, t * 0.10));
		float n2 = vnoise(rwp * 0.075 - vec2(t * 0.14, -t * 0.16));
		float caust = smoothstep(0.64, 0.86, 1.0 - abs(n1 - n2) * 2.5);
		col = mix(col, caustic_color, caust * caustic_strength);
	}

	// Kilatan garis air 1px
	float glint = step(0.93, sin(mod(wp.x * 0.20 + sin(mod(wp.y * 0.42, 6.2831853)) * 2.8 + t * 1.35, 6.2831853)) * 0.5 + 0.5) * step(0.5, fract(wp.y * 0.25));
	col = mix(col, vec3(0.96, 1.0, 0.98), glint * (0.12 + caustic_strength * 0.75));

	// Pantulan bintang malam berkelip di Danau Cermin & perairan tenang
	if (star_strength > 0.01) {
		highp vec2 star_cell = floor((wp + vec2(floor(rip * 1.0), 0.0)) * 0.5);
		highp float sh = hash12(star_cell + vec2(37.1, 19.7));
		if (sh > 0.9965) {
			float tw = sin(mod(t_base * (1.8 + fract(sh * 91.3) * 2.6) + sh * 62.8, 6.2831853)) * 0.5 + 0.5;
			col = mix(col, vec3(0.95, 0.97, 1.0), tw * star_strength * 0.75);
		}
	}

	COLOR = vec4(col, c.a);
}

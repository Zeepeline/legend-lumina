shader_type canvas_item;

uniform highp float phase = 0.0;
uniform vec4 curtain_color : source_color = vec4(0.48, 0.12, 0.16, 0.48);

void vertex() {
	highp float t_sway = mod(TIME, TAU / 1.15) * 1.15;
	highp float ph = mod(phase, TAU);
	highp float vy = mod(VERTEX.y * 0.08, TAU);
	VERTEX.x += sin(t_sway + ph + vy) * 0.35;
}

void fragment() {
	vec4 mask = texture(TEXTURE, UV);
	highp float pixel_x = UV.x / TEXTURE_PIXEL_SIZE.x;
	highp float fold_x = mod(pixel_x * 1.48, TAU);
	highp float t_fold = mod(TIME, TAU / 0.72) * 0.72;
	highp float ph = mod(phase, TAU);
	float folds = smoothstep(0.12, 0.92, sin(fold_x + t_fold + ph) * 0.5 + 0.5);
	COLOR = vec4(curtain_color.rgb, mask.a * curtain_color.a * folds);
}

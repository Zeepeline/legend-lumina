shader_type canvas_item;

uniform float phase = 0.0;
uniform vec4 curtain_color : source_color = vec4(0.48, 0.12, 0.16, 0.48);

void vertex() {
	VERTEX.x += sin(TIME * 1.15 + phase + VERTEX.y * 0.08) * 0.35;
}

void fragment() {
	vec4 mask = texture(TEXTURE, UV);
	float pixel_x = UV.x / TEXTURE_PIXEL_SIZE.x;
	float folds = smoothstep(0.12, 0.92, sin(pixel_x * 1.48 + TIME * 0.72 + phase) * 0.5 + 0.5);
	COLOR = vec4(curtain_color.rgb, mask.a * curtain_color.a * folds);
}

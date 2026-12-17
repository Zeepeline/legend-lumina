shader_type canvas_item;
// Pohon lahan benua: goyangan 8 frame dan lubang pandang di sekitar pemain, tanpa _process CPU.

global uniform vec2 player_world_pos;

uniform float frames = 8.0;
uniform float fps = 4.5;
uniform float hole_radius = 34.0;
uniform float hole_alpha = 0.22;
uniform bool shadow_pass = false;
uniform float shadow_alpha = 0.28;
uniform float sun_skew = 0.0;
uniform float sun_scale_y = 0.40;
uniform float sun_shadow_alpha = 0.28;
uniform vec3 shadow_tint : source_color = vec3(0.04, 0.09, 0.14);

varying highp vec2 world;
varying flat float hidden;

void vertex() {
	highp vec2 root = MODEL_MATRIX[3].xy;
	if (shadow_pass) {
		// Origin lokal sprite bayangan berada di pangkal batang (VERTEX.y == 0),
		// sehingga akar bayangan terkunci tepat di batang seperti SproutTree.
		highp float orig_y = VERTEX.y;
		VERTEX.x += (-sin(sun_skew) * sun_scale_y) * orig_y;
		VERTEX.y = (cos(sun_skew) * sun_scale_y) * orig_y;
	}
	world = (MODEL_MATRIX * vec4(VERTEX, 0.0, 1.0)).xy;
	highp float safe_frames = max(frames, 1.0);
	highp float anim_t = (fps > 0.0001) ? mod(TIME, safe_frames * 64.0 / fps) * fps : 0.0;
	highp float root_phase = mod(root.x * 0.13 + root.y * 0.07, safe_frames);
	UV.x += floor(mod(anim_t + root_phase, safe_frames)) / safe_frames;
	// player_world_pos berada 10 px di atas kaki. Hanya pohon yang berdiri di depan pemain yang menutupinya.
	highp float dy = root.y - player_world_pos.y;
	hidden = smoothstep(10.0, 18.0, dy);
}

void fragment() {
	if (COLOR.a < 0.05) {
		discard;
	}
	if (shadow_pass) {
		COLOR = vec4(shadow_tint, COLOR.a * sun_shadow_alpha);
	} else {
		highp vec2 p_foot = player_world_pos - vec2(0.0, 6.0);
		highp float gap = distance(world, p_foot);
		float safe_r = max(hole_radius, 1.0);
		float hole = (1.0 - smoothstep(safe_r * 0.6, safe_r, gap)) * hidden;
		COLOR.a *= mix(1.0, hole_alpha, hole);
	}
}

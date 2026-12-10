shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform vec3 steam_color : source_color = vec3(0.85, 0.90, 0.95);
uniform float softness = 2.2;

void vertex() {
	MODELVIEW_MATRIX = VIEW_MATRIX * mat4(
		INV_VIEW_MATRIX[0],
		INV_VIEW_MATRIX[1],
		INV_VIEW_MATRIX[2],
		MODEL_MATRIX[3]
	);
}

void fragment() {
	float dist = length(UV - vec2(0.5)) * 2.0;
	float radial = clamp(1.0 - pow(dist, softness), 0.0, 1.0);
	ALBEDO = steam_color * COLOR.rgb;
	ALPHA = radial * COLOR.a;
}

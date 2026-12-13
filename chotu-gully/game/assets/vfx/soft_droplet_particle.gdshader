shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Soft circular radial water droplet / micro-mist / spark shader.
// Eliminates hard-edged square billboard quads across all splashes, sprays, sparks, and moths.
uniform vec3 tint_color : source_color = vec3(0.76, 0.86, 0.96);
uniform float opacity : hint_range(0.0, 1.0) = 0.65;
uniform float softness : hint_range(0.5, 6.0) = 2.4;
uniform float hot_core : hint_range(0.0, 1.0) = 0.35;

void vertex() {
	mat4 mat_world = mat4(
		normalize(INV_VIEW_MATRIX[0]) * length(MODEL_MATRIX[0]),
		normalize(INV_VIEW_MATRIX[1]) * length(MODEL_MATRIX[1]),
		normalize(INV_VIEW_MATRIX[2]) * length(MODEL_MATRIX[2]),
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat_world;
}

void fragment() {
	vec2 p = (UV - 0.5) * 2.0;
	float r2 = dot(p, p);
	float mask = pow(clamp(1.0 - r2, 0.0, 1.0), softness);
	float core = exp(-r2 * 5.5) * hot_core;
	ALBEDO = mix(tint_color, vec3(1.0), core) * COLOR.rgb;
	ALPHA = clamp(mask * opacity * COLOR.a, 0.0, 0.92);
}

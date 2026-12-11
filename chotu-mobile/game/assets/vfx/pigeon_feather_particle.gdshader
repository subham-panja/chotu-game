shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;

// Photorealistic curved pigeon feather particle shader — replaces boxy white quads with
// an organic tapered feather vane, central quill, soft barbed edges, and natural slate-grey shading.
uniform vec3 feather_tip_color : source_color = vec3(0.24, 0.27, 0.33);
uniform vec3 feather_base_color : source_color = vec3(0.64, 0.68, 0.74);
uniform float opacity : hint_range(0.0, 1.0) = 0.86;

void vertex() {
	// Gentle flutter billboarding with slight organic sway
	mat4 bb = mat4(
		vec4(INV_VIEW_MATRIX[0].xyz * length(MODEL_MATRIX[0].xyz), 0.0),
		vec4(INV_VIEW_MATRIX[1].xyz * length(MODEL_MATRIX[1].xyz), 0.0),
		vec4(INV_VIEW_MATRIX[2].xyz * length(MODEL_MATRIX[2].xyz), 0.0),
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * bb;
}

void fragment() {
	// Center UV in [-1, 1] and apply a gentle natural feather curve
	vec2 p = UV * 2.0 - 1.0;
	p.y += sin(p.x * 2.4) * 0.14;

	// Tapered organic feather silhouette: narrow quill at left, rounded broad vane at right
	float taper = mix(0.12, 0.42, smoothstep(-0.95, 0.35, p.x)) * smoothstep(1.0, 0.45, p.x);
	float barb_notch = 1.0 - 0.16 * pow(abs(sin(p.x * 16.0)), 6.0);
	float vane_width = max(0.001, taper * barb_notch);

	float vane_mask = smoothstep(vane_width + 0.06, vane_width * 0.45, abs(p.y))
		* smoothstep(-0.96, -0.72, p.x)
		* smoothstep(0.98, 0.76, p.x);

	// Fine central quill spine running down the feather
	float quill = smoothstep(0.045, 0.0, abs(p.y)) * smoothstep(-0.98, -0.78, p.x) * smoothstep(0.88, 0.40, p.x);
	// Diagonal feather barb striations
	float barb = 0.90 + 0.10 * sin((p.x * 18.0 - abs(p.y) * 28.0));

	vec3 col = mix(feather_base_color, feather_tip_color, smoothstep(-0.35, 0.72, p.x)) * barb;
	col = mix(col, vec3(0.82, 0.84, 0.86), quill * 0.55);

	float alpha = clamp((vane_mask + quill * 0.5) * opacity * COLOR.a, 0.0, 1.0);
	if (alpha < 0.03) {
		discard;
	}
	ALBEDO = col;
	ROUGHNESS = 0.76;
	ALPHA = alpha;
}

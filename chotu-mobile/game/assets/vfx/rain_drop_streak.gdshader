shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Physically inspired ultra-thin monsoon raindrop motion-blur streak.
// Renders a razor-fine tapered water needle with bright lower droplet head and gossamer tail, zero hard edges.
uniform vec3 rain_tint : source_color = vec3(0.68, 0.78, 0.90);
uniform float alpha_scale : hint_range(0.0, 1.0) = 0.34;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	vec3 cam_z = normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z) + vec3(0.0, 0.0, 0.0001));
	vec3 cam_y = normalize(vec3(0.08, 1.0, 0.0));
	vec3 cam_x = normalize(cross(cam_y, cam_z));
	cam_z = normalize(cross(cam_x, cam_y));
	mat4 mat_world = mat4(
		vec4(cam_x * length(MODEL_MATRIX[0].xyz), 0.0),
		vec4(cam_y * length(MODEL_MATRIX[1].xyz), 0.0),
		vec4(cam_z * length(MODEL_MATRIX[2].xyz), 0.0),
		MODEL_MATRIX[3]
	);
	MODELVIEW_MATRIX = VIEW_MATRIX * mat_world;
}

void fragment() {
	// Horizontal soft Gaussian profile (ultra-fine core)
	float dx = (UV.x - 0.5) * 2.0;
	float core_x = exp(-dx * dx * 18.0);

	// Vertical taper: faint motion tail at top (UV.y = 0), brighter refracting droplet tip near bottom (UV.y ~ 0.86)
	float tail_fade = smoothstep(0.0, 0.68, UV.y);
	float tip_fade = smoothstep(1.0, 0.88, UV.y);
	float tip_glint = exp(-pow((UV.y - 0.86) * 9.0, 2.0)) * 0.65;

	float shape = core_x * (tail_fade * tip_fade * 0.72 + tip_glint);
	vec3 col = mix(rain_tint, vec3(0.95, 0.98, 1.0), clamp(tip_glint * 0.6 + lightning_flash * 0.75, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(shape * (alpha_scale + lightning_flash * 0.26), 0.0, 0.78);
}

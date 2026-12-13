shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Photorealistic ultra-fine slanted monsoon raindrop motion-blur needle.
// Catches moonlight, warm alley lamps, and blinds briefly during lightning flashes.
uniform vec3 rain_tint : source_color = vec3(0.62, 0.74, 0.88);
uniform float alpha_scale : hint_range(0.0, 1.0) = 0.42;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;

void vertex() {
	vec3 cam_z = normalize(vec3(INV_VIEW_MATRIX[2].x, 0.0, INV_VIEW_MATRIX[2].z) + vec3(0.0, 0.0, 0.0001));
	// Wind-slanted monsoon angle matching particle trajectory (-0.18, -1.0)
	vec3 cam_y = normalize(vec3(0.16, 1.0, 0.0));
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
	// Razor-fine Gaussian cross-section (zero chunky edges)
	float dx = (UV.x - 0.5) * 2.0;
	float core_x = exp(-dx * dx * 26.0);

	// Tapered motion streak: wispy trail at top, crisp specular water bead near bottom
	float tail_fade = smoothstep(0.0, 0.72, UV.y);
	float tip_fade = smoothstep(1.0, 0.89, UV.y);
	float tip_glint = exp(-pow((UV.y - 0.87) * 10.5, 2.0)) * 0.78;

	float shape = core_x * (tail_fade * tip_fade * 0.68 + tip_glint);
	vec3 col = mix(rain_tint, vec3(0.96, 0.99, 1.0), clamp(tip_glint * 0.55 + lightning_flash * 0.85, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(shape * (alpha_scale + lightning_flash * 0.34), 0.0, 0.86);
}

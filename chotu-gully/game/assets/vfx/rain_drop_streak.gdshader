shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Photorealistic wind-driven monsoon raindrop streak:
// Ultra-slim translucent water needle with soft motion-blurred top tail and subtle lower refraction bead.
uniform vec3 rain_tint : source_color = vec3(0.66, 0.75, 0.86);
uniform float opacity : hint_range(0.0, 1.0) = 0.28;
uniform float lightning_boost : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	// Horizontal taper: razor-thin needle that narrows gracefully toward the trailing top edge
	float width_taper = mix(0.24, 0.44, UV.y);
	float dx = abs(UV.x - 0.5) / max(width_taper, 0.001);
	float core_x = smoothstep(1.0, 0.08, dx);
	core_x = pow(core_x, 1.85);

	// Vertical profile: faint aerodynamic top tail building to a crisp falling droplet tip at UV.y ~ 0.80
	float tail_y = smoothstep(0.0, 0.72, UV.y) * smoothstep(1.0, 0.84, UV.y);
	float bead = exp(-pow((UV.y - 0.82) * 10.5, 2.0)) * 0.55;
	float shape = core_x * clamp(tail_y * 0.72 + bead, 0.0, 1.0);

	// Subtle cool sky reflection brightening during lightning strikes
	vec3 col = mix(rain_tint, vec3(0.92, 0.96, 1.0), clamp(bead * 0.55 + lightning_boost * 0.78, 0.0, 1.0));
	ALBEDO = col;
	ALPHA = clamp(shape * (opacity + lightning_boost * 0.34), 0.0, 0.68);
}

shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Photorealistic multi-depth monsoon downpour curtain with fine hair-thin wind-driven streaks & subtle storm gusts.
uniform float speed = 6.2;
uniform float slant = -0.17;
uniform float density = 124.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.22;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rain_color : source_color = vec3(0.58, 0.70, 0.86);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float fine_rain_layer(vec2 uv, float dens, float spd, float seed_offset) {
	vec2 grid = vec2(uv.x * dens, uv.y * 7.2 - TIME * spd);
	vec2 id = floor(grid) + vec2(seed_offset, seed_offset * 1.7);
	vec2 f = fract(grid);
	float r = hash(id);
	float jitter_x = (hash(id + vec2(19.3, 7.1)) - 0.5) * 0.56;
	// Ultra-thin rain needle profile (0.015) with crisp bottom bead
	float streak_x = smoothstep(0.016, 0.0, abs(f.x - 0.5 + jitter_x));
	float streak_y = smoothstep(0.0, 0.42, f.y) * smoothstep(1.0, 0.76, f.y);
	float bead = exp(-pow((f.y - 0.78) * 9.0, 2.0)) * 0.55;
	return streak_x * (streak_y + bead) * step(0.46, r) * (0.42 + 0.58 * r);
}

void fragment() {
	// Subtle organic monsoon wind gust shifting slant gently over time
	float gust = sin(TIME * 0.75 + UV.x * 2.4) * 0.025;
	vec2 uv = UV;
	uv.x += uv.y * (slant + gust);

	float l1 = fine_rain_layer(uv, density, speed, 0.0);
	float l2 = fine_rain_layer(uv + vec2(0.31, 0.17), density * 1.62, speed * 1.28, 41.3) * 0.65;
	float l3 = fine_rain_layer(uv + vec2(0.67, 0.43), density * 2.25, speed * 0.94, 83.1) * 0.42;
	float drop = clamp(l1 + l2 + l3, 0.0, 1.0);

	float edge_fade = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.86, UV.y)
		* smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	float final_alpha = drop * edge_fade * (opacity + lightning_flash * 0.36);
	ALBEDO = mix(rain_color, vec3(0.95, 0.98, 1.0), lightning_flash * 0.85);
	ALPHA = clamp(final_alpha, 0.0, 0.66);
}

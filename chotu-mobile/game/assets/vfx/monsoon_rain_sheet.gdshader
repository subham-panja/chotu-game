shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// High-frequency realistic monsoon rain curtain with fine hair-thin diagonal streaks & subtle mist depth.
uniform float speed = 5.4;
uniform float slant = -0.14;
uniform float density = 96.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.16;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rain_color : source_color = vec3(0.62, 0.74, 0.88);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float fine_rain_layer(vec2 uv, float dens, float spd, float seed_offset) {
	vec2 grid = vec2(uv.x * dens, uv.y * 8.5 - TIME * spd);
	vec2 id = floor(grid) + vec2(seed_offset, seed_offset * 1.7);
	vec2 f = fract(grid);
	float r = hash(id);
	float jitter_x = (hash(id + vec2(19.3, 7.1)) - 0.5) * 0.52;
	// Hair-thin streak width (0.018) instead of chunky bars
	float streak_x = smoothstep(0.022, 0.0, abs(f.x - 0.5 + jitter_x));
	float streak_y = smoothstep(0.0, 0.35, f.y) * smoothstep(1.0, 0.72, f.y);
	return streak_x * streak_y * step(0.54, r) * (0.45 + 0.55 * r);
}

void fragment() {
	vec2 uv = UV;
	uv.x += uv.y * slant;

	float l1 = fine_rain_layer(uv, density, speed, 0.0);
	float l2 = fine_rain_layer(uv + vec2(0.31, 0.17), density * 1.55, speed * 1.24, 41.3) * 0.60;
	float l3 = fine_rain_layer(uv + vec2(0.67, 0.43), density * 2.15, speed * 0.92, 83.1) * 0.38;
	float drop = clamp(l1 + l2 + l3, 0.0, 1.0);

	float edge_fade = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.86, UV.y)
		* smoothstep(0.0, 0.08, UV.x) * smoothstep(1.0, 0.92, UV.x);
	float final_alpha = drop * edge_fade * (opacity + lightning_flash * 0.28);
	ALBEDO = mix(rain_color, vec3(0.92, 0.96, 1.0), lightning_flash * 0.8);
	ALPHA = clamp(final_alpha, 0.0, 0.55);
}

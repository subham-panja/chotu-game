shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Photorealistic multi-depth monsoon downpour curtain with fine hair-thin wind-driven needles & organic storm gusts.
uniform float speed = 7.4;
uniform float slant = -0.15;
uniform float density = 148.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.14;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rain_color : source_color = vec3(0.62, 0.72, 0.84);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float fine_rain_layer(vec2 uv, float dens, float spd, float seed_offset) {
	vec2 grid = vec2(uv.x * dens, uv.y * 8.5 - TIME * spd);
	vec2 id = floor(grid) + vec2(seed_offset, seed_offset * 1.7);
	vec2 f = fract(grid);
	float r = hash(id);
	float jitter_x = (hash(id + vec2(19.3, 7.1)) - 0.5) * 0.64;
	// Hair-thin rain needle profile with soft bottom droplet catchlight
	float streak_x = smoothstep(0.011, 0.0, abs(f.x - 0.5 + jitter_x));
	float streak_y = smoothstep(0.0, 0.55, f.y) * smoothstep(1.0, 0.82, f.y);
	float bead = exp(-pow((f.y - 0.82) * 11.0, 2.0)) * 0.42;
	return streak_x * (streak_y * 0.78 + bead) * step(0.52, r) * (0.35 + 0.65 * r);
}

void fragment() {
	// Natural monsoon wind gusts gently bending the falling rain curtain
	float gust = sin(TIME * 0.62 + UV.x * 2.1) * 0.022 + sin(TIME * 1.45 - UV.y * 1.6) * 0.010;
	vec2 uv = UV;
	uv.x += uv.y * (slant + gust);

	float l1 = fine_rain_layer(uv, density, speed, 0.0);
	float l2 = fine_rain_layer(uv + vec2(0.37, 0.19), density * 1.75, speed * 1.24, 41.3) * 0.58;
	float drop = clamp(l1 + l2, 0.0, 1.0);

	float edge_fade = smoothstep(0.0, 0.14, UV.y) * smoothstep(1.0, 0.84, UV.y)
		* smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x);
	float final_alpha = drop * edge_fade * (opacity + lightning_flash * 0.30);
	ALBEDO = mix(rain_color, vec3(0.94, 0.97, 1.0), lightning_flash * 0.82);
	ALPHA = clamp(final_alpha, 0.0, 0.52);
}

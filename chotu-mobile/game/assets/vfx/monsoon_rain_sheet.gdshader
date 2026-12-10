shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float speed = 4.6;
uniform float slant = -0.16;
uniform float density = 44.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.30;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rain_color : source_color = vec3(0.56, 0.74, 0.96);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

float rain_layer(vec2 uv, float dens, float spd, float seed_offset) {
	vec2 grid = vec2(uv.x * dens, uv.y * 5.8 - TIME * spd);
	vec2 id = floor(grid) + vec2(seed_offset, seed_offset * 1.7);
	vec2 f = fract(grid);
	float r = hash(id);
	float jitter_x = (hash(id + vec2(19.3, 7.1)) - 0.5) * 0.45;
	float streak_x = smoothstep(0.055, 0.0, abs(f.x - 0.5 + jitter_x));
	float streak_y = smoothstep(0.0, 0.22, f.y) * smoothstep(1.0, 0.38, f.y);
	return streak_x * streak_y * step(0.42, r) * (0.65 + 0.35 * r);
}

void fragment() {
	vec2 uv = UV;
	uv.x += uv.y * slant;

	float l1 = rain_layer(uv, density, speed, 0.0);
	float l2 = rain_layer(uv + vec2(0.37, 0.13), density * 1.48, speed * 1.28, 31.7) * 0.65;
	float drop = clamp(l1 + l2, 0.0, 1.0);

	float edge_fade = smoothstep(0.0, 0.12, UV.y) * smoothstep(1.0, 0.88, UV.y);
	float final_alpha = drop * edge_fade * (opacity + lightning_flash * 0.62);
	ALBEDO = mix(rain_color, vec3(0.94, 0.97, 1.0), lightning_flash);
	ALPHA = clamp(final_alpha, 0.0, 0.92);
}

shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform float speed = 4.2;
uniform float slant = -0.14;
uniform float density = 38.0;
uniform float opacity : hint_range(0.0, 1.0) = 0.28;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform vec3 rain_color : source_color = vec3(0.55, 0.72, 0.92);

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec2 uv = UV;
	uv.x += uv.y * slant;
	vec2 grid = vec2(uv.x * density, uv.y * 6.0 - TIME * speed);
	vec2 id = floor(grid);
	vec2 f = fract(grid);

	float rand = hash(id);
	float streak_x = smoothstep(0.06, 0.0, abs(f.x - 0.5));
	float streak_y = smoothstep(0.0, 0.25, f.y) * smoothstep(1.0, 0.4, f.y);
	float drop = streak_x * streak_y * step(0.45, rand);

	float final_alpha = drop * (opacity + lightning_flash * 0.55);
	ALBEDO = mix(rain_color, vec3(0.92, 0.96, 1.0), lightning_flash);
	ALPHA = clamp(final_alpha, 0.0, 0.9);
}

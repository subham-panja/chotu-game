shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

uniform vec3 mist_color : source_color = vec3(0.28, 0.39, 0.54);
uniform float opacity : hint_range(0.0, 1.0) = 0.22;
uniform float drift_speed = 0.12;
uniform float noise_scale = 2.6;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(234.34, 435.345));
	p += dot(p, p + 34.23);
	return fract(p.x * p.y);
}

float value_noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

void fragment() {
	vec2 uv1 = UV * vec2(noise_scale * 2.2, noise_scale) + vec2(TIME * drift_speed, sin(TIME * 0.2) * 0.08);
	vec2 uv2 = UV * vec2(noise_scale * 4.0, noise_scale * 1.8) - vec2(TIME * drift_speed * 0.65, TIME * 0.04);
	float n = value_noise(uv1) * 0.62 + value_noise(uv2) * 0.38;

	float edge_x = smoothstep(0.0, 0.18, UV.x) * smoothstep(1.0, 0.82, UV.x);
	float edge_y = smoothstep(0.0, 0.28, UV.y) * smoothstep(1.0, 0.15, UV.y);
	float wisps = smoothstep(0.28, 0.82, n) * edge_x * edge_y;

	vec3 col = mix(mist_color, vec3(0.75, 0.86, 0.98), lightning_flash * 0.65);
	ALBEDO = col;
	ALPHA = clamp(wisps * (opacity + lightning_flash * 0.16), 0.0, 0.65);
}

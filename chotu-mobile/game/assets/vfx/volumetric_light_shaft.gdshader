shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

uniform vec3 shaft_color : source_color = vec3(1.0, 0.72, 0.34);
uniform float intensity : hint_range(0.0, 3.0) = 0.28;
uniform float fresnel_power : hint_range(0.5, 6.0) = 2.0;
uniform float vertical_fade : hint_range(0.5, 4.0) = 1.6;
uniform float dust_speed = 0.22;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float noise2d(vec2 p) {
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
	float edge_soft = pow(abs(dot(normalize(NORMAL), normalize(VIEW))), fresnel_power);
	float top_fade = smoothstep(0.0, 0.14, UV.y);
	float bot_fade = pow(clamp(1.0 - UV.y, 0.0, 1.0), vertical_fade);
	float motes = 0.72 + 0.28 * noise2d(UV * vec2(7.0, 4.0) + vec2(TIME * dust_speed * 0.4, -TIME * dust_speed));
	float rain_shimmer = 0.85 + 0.15 * noise2d(UV * vec2(24.0, 6.0) + vec2(-UV.y * 2.0, TIME * 3.8));
	float alpha = edge_soft * top_fade * bot_fade * motes * rain_shimmer * intensity;
	ALBEDO = shaft_color;
	ALPHA = clamp(alpha, 0.0, 0.85);
}

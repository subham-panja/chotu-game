shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

// Subtle, photorealistic humid monsoon volumetric light scatter shaft (no harsh plastic cone edges).
uniform vec3 shaft_color : source_color = vec3(1.0, 0.72, 0.34);
uniform float intensity : hint_range(0.0, 3.0) = 0.14;
uniform float fresnel_power : hint_range(0.5, 6.0) = 3.2;
uniform float vertical_fade : hint_range(0.5, 4.0) = 2.1;
uniform float dust_speed = 0.18;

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
	float ndv = abs(dot(normalize(NORMAL), normalize(VIEW)));
	float edge_soft = pow(clamp(ndv, 0.0, 1.0), fresnel_power);
	float top_fade = smoothstep(0.0, 0.18, UV.y);
	float bot_fade = pow(clamp(1.0 - UV.y, 0.0, 1.0), vertical_fade);
	float haze = 0.78 + 0.22 * noise2d(UV * vec2(5.5, 3.5) + vec2(TIME * dust_speed * 0.3, -TIME * dust_speed));
	float rain_glint = 0.88 + 0.12 * noise2d(UV * vec2(32.0, 8.0) + vec2(-UV.y * 2.4, TIME * 4.5));
	float alpha = edge_soft * top_fade * bot_fade * haze * rain_glint * intensity;
	ALBEDO = shaft_color;
	ALPHA = clamp(alpha, 0.0, 0.42);
}

shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float tension : hint_range(0.0, 1.0) = 0.0;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform float rain_lens_strength : hint_range(0.0, 1.0) = 0.38;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

vec2 lens_rain_offset(vec2 uv, float t) {
	vec2 grid = uv * vec2(14.0, 8.0);
	vec2 id = floor(grid);
	vec2 f = fract(grid) - 0.5;
	float seed = hash21(id);
	float active = step(0.72, seed);
	float cycle = fract(t * (0.18 + seed * 0.16) + seed * 6.28);
	float drop_y = mix(-0.38, 0.42, cycle);
	vec2 d = f - vec2((seed - 0.5) * 0.32, drop_y);
	float r = length(d * vec2(1.0, 1.45));
	float mask = smoothstep(0.11, 0.02, r) * (1.0 - cycle) * active;
	return d * mask * 0.022;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float dist = length(centered);

	// Edge-only monsoon raindrops refracting slightly on the camera lens
	float edge_mask = smoothstep(0.28, 0.68, dist) * rain_lens_strength;
	vec2 drop_uv = uv + lens_rain_offset(uv, TIME) * edge_mask;

	// Heartbeat pulse + chromatic aberration when tension rises
	float pulse = 0.5 + 0.5 * sin(TIME * (5.2 + tension * 5.8));
	float ca_offset = (tension * 0.0052 + tension * pulse * 0.0014) * dist;
	float r = texture(screen_tex, drop_uv + vec2(ca_offset, 0.0)).r;
	float g = texture(screen_tex, drop_uv).g;
	float b = texture(screen_tex, drop_uv - vec2(ca_offset, 0.0)).b;
	vec3 col = vec3(r, g, b);

	// Subtle cool-blue rain-lens specular highlight on droplets
	vec2 refr = lens_rain_offset(uv, TIME) * edge_mask;
	col += vec3(0.45, 0.65, 0.88) * length(refr) * 8.0;

	// Atmospheric vignette + subtle crimson tension heartbeat when hunted
	float vig = smoothstep(0.34, 0.88, dist) * (0.24 + tension * (0.48 + 0.14 * pulse));
	vec3 vig_col = mix(vec3(0.02, 0.04, 0.08), vec3(0.16, 0.03, 0.04), clamp((tension - 0.55) * 2.0, 0.0, 1.0));
	col = mix(col, vig_col, vig);

	// Brief cold-blue lightning glare bloom
	col += vec3(0.22, 0.30, 0.42) * lightning_flash * 0.45;
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}

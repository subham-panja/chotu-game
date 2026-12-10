shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled, unshaded;

// Subtle rising Little Nightmares heat-haze & ember glow over charcoal braziers, boiling samovars, and kadhai oil pits.
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float distortion_strength : hint_range(0.0, 0.04) = 0.011;
uniform float rise_speed = 1.65;
uniform vec3 ember_tint : source_color = vec3(1.0, 0.52, 0.16);
uniform float tint_opacity : hint_range(0.0, 0.5) = 0.12;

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
	float edge_x = smoothstep(0.0, 0.28, UV.x) * smoothstep(1.0, 0.72, UV.x);
	float edge_y = smoothstep(0.0, 0.22, UV.y) * smoothstep(1.0, 0.12, UV.y);
	float mask = edge_x * edge_y;

	vec2 flow_uv = UV * vec2(3.6, 5.2) + vec2(0.0, TIME * rise_speed);
	float n1 = noise2d(flow_uv) - 0.5;
	float n2 = noise2d(flow_uv * 1.9 + vec2(4.7, -TIME * rise_speed * 0.4)) - 0.5;
	vec2 offset = vec2(n1, n2 * 0.75) * distortion_strength * mask;

	vec3 bg = texture(screen_tex, clamp(SCREEN_UV + offset, vec2(0.002), vec2(0.998))).rgb;
	float warm_glow = mask * (0.45 + 0.55 * clamp(n1 + 0.5, 0.0, 1.0)) * tint_opacity;
	ALBEDO = mix(bg, bg + ember_tint * 0.65, warm_glow);
	ALPHA = clamp(mask * 0.92, 0.0, 1.0);
}

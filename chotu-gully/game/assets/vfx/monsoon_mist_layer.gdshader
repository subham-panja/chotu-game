shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

uniform vec4 mist_color : source_color = vec4(0.14, 0.21, 0.32, 0.22);
uniform float drift_speed = 0.025;
uniform float noise_scale = 3.2;
uniform float vertical_fade_top = 0.12;
uniform float vertical_fade_bottom = 0.14;
uniform float horizontal_fade = 0.08;
uniform float cloud_mode = 0.0; // 0.0 = layered ground-to-air mist curtain, 1.0 = wispy drifting storm cloud

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, u.x), mix(c, d, u.x), u.y);
}

float fbm(vec2 p) {
	float v = 0.0;
	float amp = 0.52;
	for (int i = 0; i < 4; i++) {
		v += amp * vnoise(p);
		p = p * 2.04 + vec2(17.3, 9.1);
		amp *= 0.48;
	}
	return v;
}

void fragment() {
	vec2 uv = UV;
	float t = TIME * drift_speed;

	if (cloud_mode > 0.5) {
		// Soft feathered storm cloud bank drifting across the monsoon moon (zero rectangular quad edges!)
		vec2 centered = (uv - vec2(0.5)) * vec2(2.0, 2.2);
		float radial = clamp(1.0 - dot(centered, centered), 0.0, 1.0);
		float n = fbm(vec2(uv.x * noise_scale + t, uv.y * noise_scale * 1.4 - t * 0.25));
		float n_rim = fbm(vec2(uv.x * noise_scale + t, (uv.y - 0.06) * noise_scale * 1.4 - t * 0.25));
		float wisp = smoothstep(0.24, 0.76, n * 0.72 + radial * 0.58);
		float rim_mask = smoothstep(0.02, 0.35, (n - n_rim) + (1.0 - uv.y) * 0.38) * radial;
		vec3 dark_belly = mix(vec3(0.04, 0.06, 0.11), mist_color.rgb, 0.42);
		vec3 moonlit_rim = vec3(0.28, 0.38, 0.56);
		float alpha = radial * radial * wisp * mist_color.a;
		ALBEDO = mix(dark_belly, moonlit_rim, clamp(rim_mask * 1.15, 0.0, 0.88));
		ALPHA = clamp(alpha, 0.0, 0.88);
	} else {
		// Atmospheric depth-separation haze curtain: denser near wet cobbles, softly clearing toward the upper sky
		float n1 = fbm(vec2(uv.x * noise_scale * 2.6 + t, uv.y * noise_scale * 1.2));
		float n2 = fbm(vec2(uv.x * noise_scale * 5.0 - t * 1.4, uv.y * noise_scale * 2.2));
		float wisp = 0.62 + 0.38 * (n1 * 0.65 + n2 * 0.35);

		// UV.y = 0 at top of QuadMesh, 1 at bottom in Godot
		float top_fade = smoothstep(0.0, max(vertical_fade_top, 0.01), uv.y);
		float bot_fade = smoothstep(1.0, 1.0 - max(vertical_fade_bottom, 0.01), uv.y);
		float height_density = mix(0.32, 1.0, smoothstep(0.05, 0.88, uv.y));
		float side_fade = smoothstep(0.0, max(horizontal_fade, 0.01), uv.x) * smoothstep(1.0, 1.0 - max(horizontal_fade, 0.01), uv.x);

		ALBEDO = mist_color.rgb;
		ALPHA = clamp(mist_color.a * wisp * height_density * top_fade * bot_fade * side_fade, 0.0, 0.75);
	}
}

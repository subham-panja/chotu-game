shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// AAA Photorealistic Murky Monsoon Street Floodwater & Rushing Gutter Torrent Shader:
// - Dark oily-slate murky rainwater depth (no bright cartoon cyan!)
// - Multi-octave flowing surface normal perturbation + raindrop impacts
// - Sharp Fresnel night-sky & lightning mirror sheen
// - Subtle dirty-white turbulent current foam streaks along flow crests
uniform vec3 water_deep : source_color = vec3(0.012, 0.022, 0.034);
uniform vec3 water_mid : source_color = vec3(0.032, 0.056, 0.072);
uniform vec3 foam_color : source_color = vec3(0.52, 0.58, 0.64);
uniform vec2 flow_dir = vec2(0.0, 2.2);
uniform float foam_threshold : hint_range(0.0, 1.0) = 0.66;
uniform float wave_amp : hint_range(0.0, 0.15) = 0.026;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	f = f * f * (3.0 - 2.0 * f);
	float a = hash21(i);
	float b = hash21(i + vec2(1.0, 0.0));
	float c = hash21(i + vec2(0.0, 1.0));
	float d = hash21(i + vec2(1.0, 1.0));
	return mix(mix(a, b, f.x), mix(c, d, f.x), f.y);
}

float fbm_flow(vec2 p) {
	float v = 0.0;
	v += noise(p) * 0.55;
	v += noise(p * 2.13 + vec2(4.2, -3.1)) * 0.30;
	v += noise(p * 4.41 - vec2(1.7, 6.4)) * 0.15;
	return v;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float w = sin(world_pos.x * 3.8 + TIME * 4.6) * cos(world_pos.z * 3.2 - TIME * 5.8);
	VERTEX.y += w * wave_amp;
}

void fragment() {
	vec2 flow_uv1 = world_pos.xz * vec2(1.25, 0.65) - TIME * flow_dir * 0.55;
	vec2 flow_uv2 = world_pos.xz * vec2(2.60, 1.30) - TIME * flow_dir * 0.85 + vec2(sin(TIME * 1.4) * 0.15, 0.0);

	float h0 = fbm_flow(flow_uv1) * 0.60 + fbm_flow(flow_uv2) * 0.40;
	float hx = fbm_flow(flow_uv1 + vec2(0.08, 0.0)) * 0.60 + fbm_flow(flow_uv2 + vec2(0.08, 0.0)) * 0.40;
	float hz = fbm_flow(flow_uv1 + vec2(0.0, 0.08)) * 0.60 + fbm_flow(flow_uv2 + vec2(0.0, 0.08)) * 0.40;

	// Surface normal gradient for realistic moving water glints
	vec2 grad = vec2(h0 - hx, h0 - hz) * 3.4;
	vec3 n_tan = normalize(vec3(grad.x, 1.0, grad.y));
	NORMAL_MAP = n_tan * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = 0.88;

	// Subtle dirty monsoon eddy foam streaks along faster crests
	float streak = fbm_flow(world_pos.xz * vec2(3.8, 0.9) - TIME * flow_dir * 1.15);
	float foam = smoothstep(foam_threshold, foam_threshold + 0.18, h0 * 0.62 + streak * 0.48) * 0.72;
	float edge_foam = smoothstep(0.0, 0.10, UV.x) * smoothstep(1.0, 0.90, UV.x);
	foam = clamp(foam + (1.0 - edge_foam) * 0.24 * streak, 0.0, 0.85);

	float ndotv = clamp(dot(normalize(NORMAL + vec3(grad.x * 0.25, 0.0, grad.y * 0.25)), normalize(VIEW)), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 4.0);

	vec3 storm_refl = mix(vec3(0.09, 0.15, 0.24), vec3(0.75, 0.86, 1.0), lightning_flash);
	vec3 water_body = mix(water_deep, water_mid, h0);
	vec3 col = mix(water_body, foam_color, foam);
	col += storm_refl * fresnel * (0.45 + lightning_flash * 0.55) * (1.0 - foam * 0.7);

	ALBEDO = col;
	METALLIC = mix(0.16, 0.0, foam);
	ROUGHNESS = mix(0.035, 0.65, foam);
	SPECULAR = mix(0.98, 0.30, foam);
	EMISSION = storm_refl * (fresnel * (0.04 + lightning_flash * 0.24) + foam * lightning_flash * 0.12);
	ALPHA = mix(0.92, 0.99, foam);
}

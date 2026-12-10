shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.14, 0.17, 0.22);
uniform float wetness : hint_range(0.0, 1.0) = 0.88;
uniform float puddle_level : hint_range(0.0, 1.0) = 0.55;
uniform float rain_ripple_speed = 3.8;
uniform float rain_ripple_scale = 6.2;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;

uniform vec3 foot_ripple_pos = vec3(0.0, -99.0, 0.0);
uniform float foot_ripple_time = 10.0;
uniform float foot_ripple_strength : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(123.34, 456.21));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

float rain_ripples(vec2 uv, float t) {
	vec2 g = floor(uv);
	vec2 f = fract(uv) - 0.5;
	float h = hash21(g);
	float cycle = fract(t * 0.68 + h);
	float dist = length(f);
	float ring = smoothstep(0.028, 0.0, abs(dist - cycle * 0.44)) * (1.0 - cycle);
	return ring;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 wet_col = base_color * mix(1.0, 0.38, wetness);

	// 3-octave raindrop micro-rings for dense monsoon water texture
	float r1 = rain_ripples(world_pos.xz * rain_ripple_scale, TIME * rain_ripple_speed);
	float r2 = rain_ripples(world_pos.xz * (rain_ripple_scale * 1.45) + 17.3, TIME * rain_ripple_speed * 1.18);
	float r3 = rain_ripples(world_pos.xz * (rain_ripple_scale * 0.72) - 9.1, TIME * rain_ripple_speed * 0.85);
	float rain_ring = clamp(r1 + r2 * 0.8 + r3 * 0.6, 0.0, 1.0) * puddle_level;

	// Dynamic double-crest footstep splash ring driven by ChotuController25D
	float foot_dist = length(world_pos.xz - foot_ripple_pos.xz);
	float wave1 = foot_ripple_time * 1.55;
	float wave2 = max(0.0, (foot_ripple_time - 0.14) * 1.25);
	float ring1 = smoothstep(0.09, 0.0, abs(foot_dist - wave1)) * exp(-foot_ripple_time * 2.8);
	float ring2 = smoothstep(0.07, 0.0, abs(foot_dist - wave2)) * exp(-max(0.0, foot_ripple_time - 0.14) * 3.4) * 0.65;
	float foot_ring = clamp(ring1 + ring2, 0.0, 1.0) * foot_ripple_strength;

	float total_ripple = clamp(rain_ring * 0.52 + foot_ring, 0.0, 1.0);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 3.0);

	vec3 sky_tint = mix(vec3(0.18, 0.28, 0.44), vec3(0.75, 0.88, 1.0), lightning_flash);
	ALBEDO = wet_col + sky_tint * (total_ripple * 0.48 + fresnel * (0.14 + lightning_flash * 0.25));
	ROUGHNESS = mix(0.58, 0.05, clamp(wetness * puddle_level + total_ripple * 0.8 + fresnel * 0.2, 0.0, 0.96));
	SPECULAR = mix(0.55, 0.98, wetness);
	EMISSION = sky_tint * (foot_ring * 0.32 + rain_ring * (0.08 + lightning_flash * 0.22));
}

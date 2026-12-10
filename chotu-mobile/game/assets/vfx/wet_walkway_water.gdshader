shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// Photorealistic rain-slick Old Delhi wet stone & pooled rainwater shader:
// - Organic dry/damp/puddle stone variation
// - Fine realistic micro-raindrop impact rings
// - Dynamic double-crest footstep splash waves
// - Physically grounded Fresnel skylight glint & subtle lightning sheen
uniform vec3 base_color : source_color = vec3(0.11, 0.14, 0.18);
uniform float wetness : hint_range(0.0, 1.0) = 0.90;
uniform float puddle_level : hint_range(0.0, 1.0) = 0.58;
uniform float rain_ripple_speed = 4.2;
uniform float rain_ripple_scale = 11.0;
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

float rain_ripples(vec2 uv, float t) {
	vec2 g = floor(uv);
	vec2 f = fract(uv) - 0.5;
	float h = hash21(g);
	float cycle = fract(t * 0.72 + h);
	float dist = length(f);
	float ring = smoothstep(0.018, 0.0, abs(dist - cycle * 0.42)) * pow(1.0 - cycle, 1.4);
	return ring;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Organic puddle pooling mask across cobble stone joints
	float pool_n = value_noise(world_pos.xz * 0.55) * 0.65 + value_noise(world_pos.xz * 1.65) * 0.35;
	float local_puddle = smoothstep(0.32, 0.74, pool_n + (puddle_level - 0.5) * 0.5);
	float stone_grain = value_noise(world_pos.xz * 9.5) * 0.06;

	// Physically darkened wet stone albedo
	vec3 wet_col = (base_color + stone_grain) * mix(0.82, 0.28, wetness * (0.55 + local_puddle * 0.45));

	// Fine realistic 3-octave raindrop micro-rings restricted mostly to pooled water
	float r1 = rain_ripples(world_pos.xz * rain_ripple_scale, TIME * rain_ripple_speed);
	float r2 = rain_ripples(world_pos.xz * (rain_ripple_scale * 1.52) + 17.3, TIME * rain_ripple_speed * 1.22);
	float r3 = rain_ripples(world_pos.xz * (rain_ripple_scale * 0.78) - 9.1, TIME * rain_ripple_speed * 0.88);
	float rain_ring = clamp(r1 + r2 * 0.7 + r3 * 0.5, 0.0, 1.0) * (0.25 + local_puddle * 0.75);

	// Dynamic double-crest footstep splash ring
	float foot_dist = length(world_pos.xz - foot_ripple_pos.xz);
	float wave1 = foot_ripple_time * 1.45;
	float wave2 = max(0.0, (foot_ripple_time - 0.13) * 1.15);
	float ring1 = smoothstep(0.055, 0.0, abs(foot_dist - wave1)) * exp(-foot_ripple_time * 3.1);
	float ring2 = smoothstep(0.042, 0.0, abs(foot_dist - wave2)) * exp(-max(0.0, foot_ripple_time - 0.13) * 3.8) * 0.55;
	float foot_ring = clamp(ring1 + ring2, 0.0, 1.0) * foot_ripple_strength;

	float total_ripple = clamp(rain_ring * 0.42 + foot_ring * 0.85, 0.0, 1.0);
	float fresnel = pow(1.0 - clamp(dot(normalize(NORMAL), normalize(VIEW)), 0.0, 1.0), 4.0);

	vec3 sky_reflect = mix(vec3(0.14, 0.22, 0.34), vec3(0.76, 0.86, 0.98), lightning_flash);
	ALBEDO = wet_col + sky_reflect * (total_ripple * 0.30 + fresnel * (0.16 + local_puddle * 0.18 + lightning_flash * 0.24));
	ROUGHNESS = mix(0.68, 0.04, clamp(wetness * (0.35 + local_puddle * 0.65) + total_ripple * 0.5, 0.0, 0.96));
	SPECULAR = mix(0.45, 0.95, wetness * (0.5 + local_puddle * 0.5));
	EMISSION = sky_reflect * (foot_ring * 0.14 + rain_ring * (0.03 + lightning_flash * 0.12));
}

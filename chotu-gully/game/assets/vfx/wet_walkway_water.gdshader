shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

// AAA Photorealistic Monsoon Wet Stone & Dark Mirror Puddle Water Shader:
// - Real normal-perturbed multi-octave raindrop impact ripples + surface breeze drift
// - Dark reflective rainwater puddles with crisp Fresnel sky & warm lantern reflections
// - Cobblestone micro-grout variation so dry/damp stone contrasts against glossy standing water
// - Dynamic double-crest footstep splash waves & blinding thunderstorm mirror glint
uniform vec3 base_color : source_color = vec3(0.048, 0.056, 0.072);
uniform float wetness : hint_range(0.0, 1.0) = 0.84;
uniform float puddle_level : hint_range(0.0, 1.0) = 0.56;
uniform float rain_ripple_speed = 3.4;
uniform float rain_ripple_scale = 5.2;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform bool edge_feather = false;

uniform vec3 foot_ripple_pos = vec3(0.0, -99.0, 0.0);
uniform float foot_ripple_time = 10.0;
uniform float foot_ripple_strength : hint_range(0.0, 1.0) = 0.0;

varying vec3 world_pos;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 45.32);
	return fract(p.x * p.y);
}

vec2 hash22(vec2 p) {
	float n = hash21(p);
	return vec2(n, hash21(p + n * 31.7 + 13.4));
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

// Returns vec3(dx, dz, ring_height) for concentric raindrop waves in jittered cells
vec3 rain_ripple_layer(vec2 uv, float t) {
	vec2 g = floor(uv);
	vec2 f = fract(uv);
	vec2 rnd = hash22(g);
	vec2 center = 0.22 + rnd * 0.56;
	vec2 d = f - center;
	float dist = length(d) + 0.0001;
	float cycle = fract(t * 0.54 + rnd.x);
	float radius = cycle * 0.42;
	float env = pow(1.0 - cycle, 1.8) * smoothstep(0.0, 0.08, cycle);
	float delta = dist - radius;
	float wave = sin(delta * 44.0) * exp(-abs(delta) * 24.0) * env;
	vec2 dir = d / dist;
	return vec3(dir * wave, max(0.0, wave));
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	// Organic cobblestone depression mask where subtle monsoon rainwater pools
	float pool_macro = value_noise(world_pos.xz * 0.45) * 0.62 + value_noise(world_pos.xz * 1.45) * 0.38;
	float cobble_grid = value_noise(world_pos.xz * 7.2) * 0.55 + value_noise(world_pos.xz * 16.0) * 0.45;
	float local_puddle = smoothstep(0.30, 0.70, pool_macro + (puddle_level - 0.5) * 0.52);

	vec3 stone_col = (base_color + vec3(cobble_grid * 0.035)) * mix(0.76, 0.24, wetness);
	vec3 water_col = vec3(0.015, 0.022, 0.032);
	vec3 wet_albedo = mix(stone_col, water_col, local_puddle * 0.78);

	// 3-layer jittered raindrop ripples
	vec3 r1 = rain_ripple_layer(world_pos.xz * rain_ripple_scale, TIME * rain_ripple_speed);
	vec3 r2 = rain_ripple_layer(world_pos.xz * (rain_ripple_scale * 1.48) + vec2(11.3, 4.7), TIME * rain_ripple_speed * 1.19);
	vec3 r3 = rain_ripple_layer(world_pos.xz * (rain_ripple_scale * 0.82) - vec2(7.1, 13.9), TIME * rain_ripple_speed * 0.87);

	vec2 ripple_grad = (r1.xy + r2.xy * 0.68 + r3.xy * 0.48) * (0.24 + local_puddle * 0.78);

	// Dynamic double-crest footstep splash waves
	vec2 foot_vec = world_pos.xz - foot_ripple_pos.xz;
	float foot_dist = length(foot_vec) + 0.0001;
	vec2 foot_dir = foot_vec / foot_dist;
	float wave1 = foot_ripple_time * 1.55;
	float wave2 = max(0.0, (foot_ripple_time - 0.14) * 1.20);
	float f1 = sin((foot_dist - wave1) * 32.0) * exp(-abs(foot_dist - wave1) * 12.0) * exp(-foot_ripple_time * 2.6);
	float f2 = sin((foot_dist - wave2) * 28.0) * exp(-abs(foot_dist - wave2) * 14.0) * exp(-max(0.0, foot_ripple_time - 0.14) * 3.2) * 0.6;
	float foot_amp = (f1 + f2) * foot_ripple_strength;
	ripple_grad += foot_dir * foot_amp * 0.60;

	vec3 n_perturbed = normalize(vec3(-ripple_grad.x * 0.38, 1.0, -ripple_grad.y * 0.38));
	NORMAL_MAP = n_perturbed * 0.5 + 0.5;
	NORMAL_MAP_DEPTH = mix(0.28, 0.86, local_puddle);

	vec3 view_dir = normalize(VIEW);
	float ndotv = clamp(dot(normalize(NORMAL + vec3(ripple_grad.x * 0.22, 0.0, ripple_grad.y * 0.22)), view_dir), 0.0, 1.0);
	float fresnel = pow(1.0 - ndotv, 4.4);

	vec3 storm_sky = mix(vec3(0.06, 0.10, 0.17), vec3(0.68, 0.82, 0.98), lightning_flash);
	float amber_shimmer = smoothstep(0.55, 0.95, value_noise(world_pos.xz * 0.65 + ripple_grad * 0.4)) * local_puddle;
	vec3 refl_col = mix(storm_sky, vec3(0.38, 0.24, 0.10), amber_shimmer * 0.24 * (1.0 - lightning_flash));

	float ring_hl = clamp((r1.z + r2.z * 0.65 + r3.z * 0.45) * local_puddle * 0.46 + abs(foot_amp) * 0.58, 0.0, 1.0);
	ALBEDO = wet_albedo + refl_col * (fresnel * (0.22 + local_puddle * 0.44 + lightning_flash * 0.32) + ring_hl * 0.14);
	METALLIC = mix(0.02, 0.10, local_puddle * wetness);
	ROUGHNESS = mix(0.52, 0.04, clamp(wetness * (0.26 + local_puddle * 0.74), 0.0, 0.96));
	SPECULAR = mix(0.48, 0.92, local_puddle * wetness);
	EMISSION = refl_col * (ring_hl * (0.03 + lightning_flash * 0.14) + fresnel * lightning_flash * 0.18);

	if (edge_feather) {
		vec2 centered = (UV - 0.5) * 2.0;
		float radial = length(centered);
		float edge_noise = (pool_macro - 0.5) * 0.36;
		float mask = 1.0 - smoothstep(0.46, 0.98, radial + edge_noise);
		ALPHA = clamp(mask * (0.48 + local_puddle * 0.38), 0.0, 0.84);
	}
}

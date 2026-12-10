shader_type spatial;
render_mode blend_mix, depth_draw_opaque, cull_back, diffuse_burley, specular_schlick_ggx;

uniform vec3 base_color : source_color = vec3(0.14, 0.17, 0.22);
uniform float wetness : hint_range(0.0, 1.0) = 0.85;
uniform float puddle_level : hint_range(0.0, 1.0) = 0.45;
uniform float rain_ripple_speed = 3.5;
uniform float rain_ripple_scale = 6.0;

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
	float cycle = fract(t * 0.65 + h);
	float dist = length(f);
	float ring = smoothstep(0.02, 0.0, abs(dist - cycle * 0.45)) * (1.0 - cycle);
	return ring;
}

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec3 wet_col = base_color * mix(1.0, 0.42, wetness);
	float r1 = rain_ripples(world_pos.xz * rain_ripple_scale, TIME * rain_ripple_speed);
	float r2 = rain_ripples(world_pos.xz * (rain_ripple_scale * 1.4) + 17.3, TIME * rain_ripple_speed * 1.15);
	float rain_ring = clamp(r1 + r2, 0.0, 1.0) * puddle_level;

	float foot_dist = length(world_pos.xz - foot_ripple_pos.xz);
	float wave_radius = foot_ripple_time * 1.4;
	float foot_ring = smoothstep(0.08, 0.0, abs(foot_dist - wave_radius))
		* exp(-foot_ripple_time * 3.2)
		* foot_ripple_strength;

	float total_ripple = clamp(rain_ring * 0.45 + foot_ring, 0.0, 1.0);
	ALBEDO = wet_col + vec3(0.18, 0.25, 0.35) * total_ripple * 0.35;
	ROUGHNESS = mix(0.62, 0.08, clamp(wetness * puddle_level + total_ripple, 0.0, 0.95));
	SPECULAR = mix(0.5, 0.9, wetness);
}

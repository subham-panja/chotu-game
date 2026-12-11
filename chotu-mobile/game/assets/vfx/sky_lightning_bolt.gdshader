shader_type spatial;
render_mode blend_add, depth_draw_never, cull_disabled, unshaded;

// Dramatic jagged forked monsoon thunderstorm lightning bolt + electric cloud halo in the night sky.
uniform float bolt_intensity : hint_range(0.0, 1.0) = 0.0;
uniform float bolt_seed = 1.0;
uniform vec3 bolt_core_color : source_color = vec3(0.92, 0.97, 1.0);
uniform vec3 bolt_glow_color : source_color = vec3(0.32, 0.54, 0.95);

float hash11(float p) {
	p = fract(p * 0.1031);
	p *= p + 33.33;
	p *= p + p;
	return fract(p);
}

float bolt_zigzag(float y, float seed) {
	float o = 0.0;
	o += sin(y * 9.0 + seed * 11.3) * 0.055;
	o += sin(y * 23.0 - seed * 19.7) * 0.024;
	o += sin(y * 51.0 + seed * 7.1) * 0.009;
	return o;
}

void fragment() {
	if (bolt_intensity <= 0.005) {
		discard;
	}
	vec2 uv = UV;
	float bolt_x = 0.5 + (hash11(bolt_seed) - 0.5) * 0.52;
	float zig = bolt_zigzag(uv.y, bolt_seed);
	float dist_main = abs(uv.x - (bolt_x + zig));

	// Main jagged bolt core + luminous halo
	float core = smoothstep(0.0055, 0.0008, dist_main);
	float glow = exp(-dist_main * 26.0) * 0.75;

	// Secondary fork branching off halfway down
	float fork_start = 0.28 + hash11(bolt_seed + 3.1) * 0.22;
	float fork_dir = hash11(bolt_seed + 7.4) > 0.5 ? 1.0 : -1.0;
	float fork_t = max(0.0, uv.y - fork_start);
	float fork_x = bolt_x + zig + fork_dir * fork_t * 0.34 + bolt_zigzag(uv.y * 1.4, bolt_seed + 5.7) * 0.55;
	float dist_fork = abs(uv.x - fork_x);
	float fork_mask = step(fork_start, uv.y) * smoothstep(0.92, fork_start + 0.08, uv.y);
	float fork_core = smoothstep(0.0038, 0.0006, dist_fork) * fork_mask * 0.80;
	float fork_glow = exp(-dist_fork * 34.0) * fork_mask * 0.45;

	// Cloud discharge glow near top of sky
	float cloud_bloom = exp(-length((uv - vec2(bolt_x, 0.12)) * vec2(2.2, 4.2))) * 0.62;
	float v_fade = smoothstep(0.0, 0.08, uv.y) * smoothstep(1.0, 0.80, uv.y);

	float total_core = clamp((core + fork_core) * v_fade, 0.0, 1.0);
	float total_glow = clamp((glow + fork_glow) * v_fade + cloud_bloom, 0.0, 1.0);

	vec3 col = bolt_glow_color * total_glow * 1.35 + bolt_core_color * total_core * 2.4;
	float alpha = clamp((total_core + total_glow * 0.85) * bolt_intensity, 0.0, 1.0);
	ALBEDO = col * bolt_intensity;
	ALPHA = alpha;
}

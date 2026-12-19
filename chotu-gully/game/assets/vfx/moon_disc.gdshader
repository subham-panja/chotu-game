shader_type spatial;
render_mode unshaded, blend_mix, depth_draw_never, cull_disabled, fog_disabled;

// Realistic procedural monsoon moon disc with lunar maria, craters, and soft exponential
// atmospheric scatter glow — completely replaces the concentric two-sphere bull's-eye.
uniform vec3 moon_core_color : source_color = vec3(0.86, 0.91, 0.98);
uniform vec3 maria_color : source_color = vec3(0.46, 0.54, 0.66);
uniform vec3 glow_color : source_color = vec3(0.32, 0.44, 0.64);
uniform float disc_radius = 0.24;
uniform float halo_strength = 0.58;
uniform float haze_veiling = 0.16;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

float vnoise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = fract(p);
	vec2 u = f * f * (3.0 - 2.0 * f);
	return mix(
		mix(hash21(i), hash21(i + vec2(1.0, 0.0)), u.x),
		mix(hash21(i + vec2(0.0, 1.0)), hash21(i + vec2(1.0, 1.0)), u.x),
		u.y
	);
}

float fbm(vec2 p) {
	float v = 0.0;
	float a = 0.5;
	for (int i = 0; i < 4; i++) {
		v += a * vnoise(p);
		p = p * 2.08 + vec2(7.1, 13.7);
		a *= 0.5;
	}
	return v;
}

void fragment() {
	vec2 p = UV - vec2(0.5);
	float dist = length(p);

	// Soft spherical limb mask for the lunar disc
	float disc = 1.0 - smoothstep(disc_radius * 0.93, disc_radius * 1.03, dist);

	// Pseudo-spherical UV projection for maria & crater relief
	vec2 sp = p / max(disc_radius, 0.001);
	float r2 = clamp(dot(sp, sp), 0.0, 1.0);
	float nz = sqrt(max(0.0, 1.0 - r2));

	float maria_n = fbm(sp * 2.3 + vec2(1.4, -0.8));
	float crater_n = fbm(sp * 6.8 + vec2(-3.2, 2.5));
	float maria = smoothstep(0.42, 0.72, maria_n) * 0.65 + smoothstep(0.58, 0.85, crater_n) * 0.25;

	// Subtle limb darkening and faint top-left sunlight bias
	float limb = mix(0.68, 1.04, pow(nz, 0.55));
	float sun_bias = clamp(0.92 + 0.14 * dot(normalize(vec3(sp, nz)), normalize(vec3(-0.35, 0.25, 0.90))), 0.75, 1.12);
	vec3 disc_rgb = mix(moon_core_color, maria_color, maria * 0.72) * limb * sun_bias;

	// Drifting thin monsoon haze gently veiling the lunar face
	float haze = fbm(vec2(p.x * 5.0 + TIME * 0.015, p.y * 6.5 - TIME * 0.006));
	disc_rgb = mix(disc_rgb, glow_color * 1.18, haze * haze_veiling);

	// Single continuous exponential atmospheric scatter halo (zero hard ring boundary!)
	float d_out = max(dist - disc_radius * 0.88, 0.0);
	float halo_tight = exp(-d_out * 11.5) * 0.62;
	float halo_wide = exp(-d_out * 4.2) * 0.24;
	float edge_fade = 1.0 - smoothstep(0.42, 0.50, dist);
	float halo_alpha = (halo_tight + halo_wide) * halo_strength * edge_fade * (0.88 + 0.12 * haze);

	float total_alpha = clamp(max(disc * 0.96, halo_alpha), 0.0, 1.0);
	vec3 final_rgb = mix(glow_color * (1.05 + halo_tight * 0.45), disc_rgb, disc);

	ALBEDO = final_rgb;
	ALPHA = total_alpha;
}

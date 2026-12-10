shader_type canvas_item;

// AAA Little Nightmares Fullscreen Cinematic Lens & Atmosphere Shader:
// - Subtle split-tone teal shadow / warm amber highlight cinema grading
// - Diegetic shadow-cover periphery veil when Chotu hides inside a crawlspace
// - Organic subtle 35mm film grain & edge monsoon raindrop refraction
// - Tension-driven heartbeat vignette, chromatic aberration & directional danger pulse
// - Cold-blue thunderstorm lightning glare bloom
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float tension : hint_range(0.0, 1.0) = 0.0;
uniform float hidden_veil : hint_range(0.0, 1.0) = 0.0;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform float rain_lens_strength : hint_range(0.0, 1.0) = 0.34;
uniform float film_grain_strength : hint_range(0.0, 0.25) = 0.026;
uniform float threat_side : hint_range(-1.0, 1.0) = 0.0;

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
	float active = step(0.74, seed);
	float cycle = fract(t * (0.16 + seed * 0.14) + seed * 6.28);
	float drop_y = mix(-0.38, 0.42, cycle);
	vec2 d = f - vec2((seed - 0.5) * 0.32, drop_y);
	float r = length(d * vec2(1.0, 1.48));
	float mask = smoothstep(0.105, 0.018, r) * (1.0 - cycle) * active;
	return d * mask * 0.020;
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float dist = length(centered * vec2(1.08, 1.0));

	// Edge-only monsoon raindrops refracting gently on the cinema lens
	float edge_mask = smoothstep(0.30, 0.70, dist) * rain_lens_strength;
	vec2 refr = lens_rain_offset(uv, TIME) * edge_mask;
	vec2 drop_uv = clamp(uv + refr, vec2(0.001), vec2(0.999));

	// Subtle lens chromatic aberration (gentle cinema edge fringe + strong tension spike)
	float pulse = 0.5 + 0.5 * sin(TIME * (4.8 + tension * 6.2));
	float ca_offset = (0.00055 + tension * 0.0048 + tension * pulse * 0.0014) * smoothstep(0.20, 0.78, dist);
	float r = texture(screen_tex, clamp(drop_uv + vec2(ca_offset, 0.0), vec2(0.001), vec2(0.999))).r;
	float g = texture(screen_tex, drop_uv).g;
	float b = texture(screen_tex, clamp(drop_uv - vec2(ca_offset, 0.0), vec2(0.001), vec2(0.999))).b;
	vec3 col = vec3(r, g, b);

	// Little Nightmares split-tone cinema grade (deep monsoon slate-teal shadows, warm brass-amber highlights)
	float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
	vec3 shadow_tint = vec3(0.91, 0.97, 1.07);
	vec3 high_tint = vec3(1.05, 0.99, 0.90);
	col *= mix(shadow_tint, high_tint, smoothstep(0.18, 0.72, luma));
	// Gentle S-curve cinema contrast lift
	col = mix(col, smoothstep(vec3(0.0), vec3(1.0), col), 0.14);

	// Cool specular rim glint on lens rain droplets
	col += vec3(0.45, 0.66, 0.90) * length(refr) * 7.2;

	// Atmospheric vignette + diegetic crawlspace shadow-cover frame + tension heartbeat
	float base_vig = smoothstep(0.32, 0.90, dist) * (0.28 + hidden_veil * 0.34 + tension * (0.44 + 0.15 * pulse));
	vec3 cover_col = vec3(0.012, 0.022, 0.036);
	vec3 hunted_col = vec3(0.18, 0.025, 0.035);
	vec3 vig_col = mix(cover_col, hunted_col, clamp((tension - 0.50) * 1.9, 0.0, 1.0));
	col = mix(col, vig_col, clamp(base_vig, 0.0, 0.88));

	// Directional screen-edge threat aura when a predator locks on from left or right
	if (abs(threat_side) > 0.05 && tension > 0.25) {
		float side_mask = threat_side > 0.0 ? smoothstep(0.58, 0.99, uv.x) : smoothstep(0.42, 0.01, uv.x);
		float side_aura = side_mask * abs(threat_side) * tension * (0.14 + 0.10 * pulse);
		col = mix(col, vec3(0.42, 0.11, 0.06), clamp(side_aura, 0.0, 0.32));
	}

	// Subtle organic 35mm cinema film grain (stronger in shadows/tension)
	float grain = (hash21(uv * vec2(1280.0, 720.0) + fract(TIME * 23.7) * 97.0) - 0.5);
	float grain_w = film_grain_strength * (1.0 + tension * 1.15) * mix(1.25, 0.45, luma);
	col += grain * grain_w;

	// Brief cold-blue lightning glare bloom
	col += vec3(0.20, 0.29, 0.44) * lightning_flash * 0.42;
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}

shader_type canvas_item;

// AAA Haunted Atmospheric Horror Fullscreen Lens & Grading Shader:
// - Deep haunted Old Delhi teal-shadow / warm sodium-highlight grading
// - Diegetic shadow-cover veil when Chotu hides inside a HidingSpot or crawlspace
// - Giant Dread Horror Mode (oppressive crimson-indigo desaturation & suffocating tunnel vignette)
// - Organic subtle 35mm film grain & edge monsoon raindrop refraction
// - Cold-blue thunderstorm lightning glare bloom
uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float tension : hint_range(0.0, 1.0) = 0.0;
uniform float hidden_veil : hint_range(0.0, 1.0) = 0.0;
uniform float lightning_flash : hint_range(0.0, 1.0) = 0.0;
uniform float giant_dread : hint_range(0.0, 1.0) = 0.0;
uniform float rain_lens_strength : hint_range(0.0, 1.0) = 0.36;
uniform float film_grain_strength : hint_range(0.0, 0.25) = 0.030;
uniform float threat_side : hint_range(-1.0, 1.0) = 0.0;
uniform float ambush_alert : hint_range(0.0, 1.0) = 0.0;

float hash21(vec2 p) {
	p = fract(p * vec2(127.1, 311.7));
	p += dot(p, p + 34.5);
	return fract(p.x * p.y);
}

vec2 lens_rain_offset(vec2 uv, float t) {
	vec2 grid = uv * vec2(15.0, 8.5);
	vec2 id = floor(grid);
	vec2 f = fract(grid) - 0.5;
	float seed = hash21(id);
	float active = step(0.72, seed);
	float cycle = fract(t * (0.17 + seed * 0.15) + seed * 6.28);
	float drop_y = mix(-0.38, 0.42, cycle);
	vec2 d = f - vec2((seed - 0.5) * 0.32, drop_y);
	float r = length(d * vec2(1.0, 1.52));
	float mask = smoothstep(0.10, 0.016, r) * (1.0 - cycle) * active;
	return d * mask * 0.018;
}

float heartbeat_pulse(float t, float rate_hz) {
	float ph = fract(t * rate_hz);
	float lub = exp(-pow((ph - 0.16) / 0.065, 2.0));
	float dub = 0.72 * exp(-pow((ph - 0.34) / 0.055, 2.0));
	return clamp(lub + dub, 0.0, 1.0);
}

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float dist = length(centered * vec2(1.08, 1.0));

	// Edge-only monsoon raindrops refracting gently on the cinema lens
	float edge_mask = smoothstep(0.32, 0.72, dist) * rain_lens_strength;
	vec2 refr = lens_rain_offset(uv, TIME) * edge_mask;
	vec2 drop_uv = clamp(uv + refr, vec2(0.001), vec2(0.999));

	// Subtle lens chromatic aberration (amplified during pursuit, ambush countdown, or Giant alleyway emergence)
	float stress = max(max(tension, giant_dread * 0.94), ambush_alert * 0.90);
	float pulse = 0.5 + 0.5 * sin(TIME * (4.2 + stress * 5.8));
	float hb = heartbeat_pulse(TIME, mix(1.25, 2.25, max(ambush_alert, stress)));
	float ca_offset = (0.00055 + stress * 0.0052 + stress * hb * 0.0022) * smoothstep(0.18, 0.76, dist);
	float r = texture(screen_tex, clamp(drop_uv + vec2(ca_offset, 0.0), vec2(0.001), vec2(0.999))).r;
	float g = texture(screen_tex, drop_uv).g;
	float b = texture(screen_tex, clamp(drop_uv - vec2(ca_offset, 0.0), vec2(0.001), vec2(0.999))).b;
	vec3 col = vec3(r, g, b);

	// Haunted monsoon split-tone grading (deeper cold shadows, muted haunted highlights)
	float luma = dot(col, vec3(0.2126, 0.7152, 0.0722));
	vec3 shadow_tint = vec3(0.86, 0.94, 1.06);
	vec3 high_tint = vec3(1.04, 0.97, 0.86);
	col *= mix(shadow_tint, high_tint, smoothstep(0.16, 0.74, luma));
	col = mix(col, smoothstep(vec3(0.0), vec3(1.0), col), 0.16);

	// Giant Colossus Dread Horror Grade: drain warmth into cold dead slate + sinister blood-crimson edge
	if (giant_dread > 0.01) {
		vec3 dread_desat = mix(col, vec3(luma) * vec3(0.76, 0.80, 0.90), giant_dread * 0.54);
		float dread_edge = smoothstep(0.24, 0.88, dist) * giant_dread * (0.48 + 0.18 * hb);
		col = mix(dread_desat, vec3(0.16, 0.015, 0.025), clamp(dread_edge, 0.0, 0.80));
	}

	// Cool specular rim glint on lens rain droplets
	col += vec3(0.42, 0.62, 0.88) * length(refr) * 6.5;

	// Haunted atmospheric vignette + hiding shadow-cover frame + tension heartbeat
	float base_vig = smoothstep(0.28, 0.88, dist) * (0.34 + hidden_veil * 0.44 + stress * (0.42 + 0.16 * hb));
	vec3 cover_col = vec3(0.008, 0.014, 0.024);
	vec3 hunted_col = vec3(0.18, 0.018, 0.026);
	vec3 vig_col = mix(cover_col, hunted_col, clamp((stress - 0.42) * 1.85, 0.0, 1.0));
	col = mix(col, vig_col, clamp(base_vig, 0.0, 0.92));

	// Directional crimson screen-edge threat aura pointing from the exact side danger approaches (e.g. Right side Rat Swarm rush)
	if (abs(threat_side) > 0.05 && (stress > 0.22 || ambush_alert > 0.05)) {
		float side_grad = threat_side > 0.0 ? smoothstep(0.46, 0.99, uv.x) : smoothstep(0.54, 0.01, uv.x);
		float side_core = threat_side > 0.0 ? smoothstep(0.76, 1.0, uv.x) : smoothstep(0.24, 0.0, uv.x);
		float vert_focus = 1.0 - 0.28 * pow(abs(uv.y - 0.5) * 2.0, 2.0);
		float intensity = max(stress * 0.72, ambush_alert);
		float side_aura = side_grad * vert_focus * abs(threat_side) * intensity * (0.36 + 0.34 * hb);
		vec3 crimson_glow = mix(vec3(0.58, 0.04, 0.03), vec3(0.92, 0.10, 0.06), side_core * (0.45 + 0.55 * hb));
		col = mix(col, crimson_glow, clamp(side_aura, 0.0, 0.68));
		col += vec3(0.32, 0.02, 0.015) * side_core * ambush_alert * hb * vert_focus;
	}

	// Organic 35mm cinema horror film grain
	float grain = (hash21(uv * vec2(1280.0, 720.0) + fract(TIME * 23.7) * 97.0) - 0.5);
	float grain_w = film_grain_strength * (1.0 + stress * 1.35) * mix(1.30, 0.45, luma);
	col += grain * grain_w;

	// Cold-blue thunderstorm lightning glare bloom
	col += vec3(0.22, 0.32, 0.50) * lightning_flash * 0.52;
	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}

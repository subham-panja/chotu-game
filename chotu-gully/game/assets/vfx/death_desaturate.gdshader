shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float desat_amount : hint_range(0.0, 1.0) = 0.0;
uniform float vignette_amount : hint_range(0.0, 1.0) = 0.0;
uniform float grain_amount : hint_range(0.0, 1.0) = 0.0;
uniform float fade_to_black : hint_range(0.0, 1.0) = 0.0;

float hash12(vec2 p) {
	vec3 p3 = fract(vec3(p.xyx) * 0.1031);
	p3 += dot(p3, p3.yzx + 33.33);
	return fract((p3.x + p3.y) * p3.z);
}

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;

	if (desat_amount > 0.001 || vignette_amount > 0.001 || fade_to_black > 0.001) {
		// Silver-gelatin monochrome conversion with subtle noir contrast curve
		float luma = dot(col, vec3(0.2627, 0.6780, 0.0593));
		float contrast_luma = clamp((luma - 0.48) * 1.24 + 0.46, 0.0, 1.0);
		vec3 bw = vec3(contrast_luma * 0.94, contrast_luma * 0.96, contrast_luma * 1.02);
		col = mix(col, bw, desat_amount);

		// Subtle animated film grain during monochrome sequence
		if (grain_amount > 0.001) {
			float n = hash12(SCREEN_UV * vec2(1280.0, 720.0) + vec2(fract(TIME * 17.3) * 100.0, fract(TIME * 9.7) * 100.0));
			col += (n - 0.5) * 0.075 * grain_amount;
		}

		// Dramatic radial vignette closing around Chotu
		if (vignette_amount > 0.001) {
			vec2 centered = (SCREEN_UV - vec2(0.5)) * vec2(1.18, 1.0);
			float dist = length(centered);
			float vig = smoothstep(0.28, 0.92, dist);
			col *= mix(1.0, 1.0 - vig * 0.88, vignette_amount);
		}

		// Final curtain fade to black before checkpoint respawn
		col *= (1.0 - fade_to_black);
	}

	COLOR = vec4(clamp(col, 0.0, 1.0), 1.0);
}

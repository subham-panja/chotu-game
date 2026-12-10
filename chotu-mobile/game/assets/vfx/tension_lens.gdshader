shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float tension : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec2 uv = SCREEN_UV;
	vec2 centered = uv - 0.5;
	float dist = length(centered);

	float ca_offset = tension * 0.0045 * dist;
	float r = texture(screen_tex, uv + vec2(ca_offset, 0.0)).r;
	float g = texture(screen_tex, uv).g;
	float b = texture(screen_tex, uv - vec2(ca_offset, 0.0)).b;
	vec3 col = vec3(r, g, b);

	float vig = smoothstep(0.35, 0.85, dist) * (0.25 + tension * 0.55);
	col = mix(col, vec3(0.02, 0.04, 0.08), vig);
	COLOR = vec4(col, 1.0);
}

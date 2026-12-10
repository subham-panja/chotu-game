shader_type canvas_item;

uniform sampler2D screen_tex : hint_screen_texture, filter_linear_mipmap;
uniform float desat_amount : hint_range(0.0, 1.0) = 0.0;
uniform float fade_to_black : hint_range(0.0, 1.0) = 0.0;

void fragment() {
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	float luma = dot(col, vec3(0.299, 0.587, 0.114));
	vec3 final_col = mix(col, vec3(luma * 0.85, luma * 0.9, luma), desat_amount);
	final_col *= (1.0 - fade_to_black);
	COLOR = vec4(final_col, 1.0);
}

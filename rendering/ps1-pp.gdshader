// https://godotshaders.com/shader/ps1-post-processing/

shader_type spatial;
render_mode unshaded, shadows_disabled, depth_test_disabled, depth_draw_never;

uniform int color_depth : hint_range(1, 8) = 5;
uniform bool dithering = true;
uniform int resolution_scale = 4;

uniform sampler2D screen_texture: hint_screen_texture, filter_linear_mipmap;

uniform float insanity = 0.0;
uniform float insanity_wobble_scale = 2.0;
uniform float insanity_wobble_speed = 1.0;
uniform vec4 insanity_color_tint: source_color;
uniform sampler3D noise_texture;

int dithering_pattern(ivec2 fragcoord) {
	const int pattern[] = {
		-4, +0, -3, +1, 
		+2, -2, +3, -1, 
		-3, +1, -4, +0, 
		+3, -1, +2, -2
	};
	
	int x = fragcoord.x % 4;
	int y = fragcoord.y % 4;
	
	return pattern[y * 4 + x];
}

//void vertex() {
	//POSITION = vec4(VERTEX, 1.0);
//}
float mirror_modf(float x, float p) {
	return p - abs(mod(x, 2.0 * p) - p);
}

vec2 mirror_mod(vec2 x, vec2 p) {
	return vec2(mirror_modf(x.x, p.x), mirror_modf(x.y, p.y));
}

float sigmoid(float x) {
	float c = 8.0;
	return 1.0 / (1.0 + pow(E, -2.0*c*x + c));
}

void fragment() {
	vec2 fragcoord = FRAGCOORD.xy;
	ivec2 uv = ivec2(FRAGCOORD.xy / float(resolution_scale));
	vec2 fragcoord2 = vec2(uv) / (64.0 * insanity_wobble_scale);
	float ispeed = TIME * insanity_wobble_speed;	
	float n_x = texture(noise_texture, vec3(fragcoord2.x, fragcoord2.y, ispeed)).r;
	float n_y = texture(noise_texture, vec3(fragcoord2.y, fragcoord2.x, ispeed)).r;
	n_x = n_x*2.0 - 1.0;
	n_y = n_y*2.0 - 1.0;
	uv.x = int(mirror_modf(float(uv.x) + n_x * insanity * 128.0, VIEWPORT_SIZE.x / float(resolution_scale)));
	uv.y = int(mirror_modf(float(uv.y) + n_y * insanity * 128.0, VIEWPORT_SIZE.y / float(resolution_scale)));

	vec3 color = texelFetch(screen_texture, uv * resolution_scale, 0).rgb;
	
	// Convert from [0.0, 1.0] range to [0, 255] range
	ivec3 c = ivec3(round(color * 255.0));
	
	// Apply the dithering pattern
	if (dithering) {
		c += ivec3(dithering_pattern(uv));
	}
	
	// Truncate from 8 bits to color_depth bits
	c >>= (8 - color_depth);

	// Convert back to [0.0, 1.0] range
	ALBEDO = vec3(c) / float(1 << color_depth);
	float insanity_tint_noise = texture(noise_texture, vec3(fragcoord2.x*4.0, fragcoord2.y*4.0, ispeed*8.0)).r;
	vec3 invert_albedo = vec3(1.0) - ALBEDO*4.0;
	ALBEDO = mix(ALBEDO, insanity_color_tint.rgb, insanity);
	ALBEDO = mix(ALBEDO, invert_albedo, sigmoid(insanity*insanity_tint_noise));
	 




}
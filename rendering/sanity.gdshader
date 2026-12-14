shader_type spatial;
render_mode unshaded, shadows_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D screen_texture: hint_screen_texture, filter_linear_mipmap;

uniform float sanity: hint_range(0.0,1.0) = 1.0;
uniform sampler3D noise_texture;
const float nt_size = 64.0;

float mirror_mod(float input, float __mod) {
	float _mod = mod(input, __mod);
	float _mod2 = mod(input, __mod*2.0);
	if (_mod != _mod2) {
		_mod = (__mod - _mod);
	}
	return _mod;
}

vec2 mirror_mod(vec2 input, float __mod) {
	vec2 _mod = mod(input, __mod);
	vec2 _mod2 = mod(input, __mod*2.0);
	if (_mod.x != _mod2.x) {
		_mod.x = (__mod - _mod.x);
	}
	if (_mod.y != _mod2.y) {
		_mod.y = (__mod - _mod.y);
	}
	return _mod;
}

void vertex() {
	// Called for every vertex the material is visible on.
}

void fragment() {
	vec2 uv = SCREEN_UV;
	float noise_sample_x = texture(noise_texture, vec3(uv.x, uv.y, TIME)).r;
	float noise_sample_y = texture(noise_texture, vec3(uv.x+0.5, uv.y+0.25, TIME)).r;
	vec2 noise_sample = vec2(noise_sample_x, noise_sample_y);
	uv += mirror_mod((1.0-sanity) * (noise_sample-0.5), 1.0);
	ALBEDO = texture(screen_texture, uv).rgb;
}

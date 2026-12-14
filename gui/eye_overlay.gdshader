shader_type canvas_item;

uniform float eye_state: hint_range(0, 1);
uniform vec3 color: source_color = vec3(0.0,0.0,0.0);

float circle(float x, float y) {
	return 1.0 - (x*x + y*y*4.0 / max(0.9-eye_state, 0.0));
}

void fragment() {
	vec2 pc = (UV-vec2(0.5,0.5))*vec2(1.0,eye_state*2.0+0.5);
	float v = step(circle(pc.x, pc.y), 0.4);
	COLOR = vec4(color.rgb,v);
}

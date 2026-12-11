shader_type canvas_item;
render_mode blend_add;
// Raios de luz descendo do alto da janela.

uniform vec3 ray_color : source_color = vec3(1.0, 0.9, 0.6);
uniform float strength = 0.3;

void fragment() {
	vec2 d = UV - vec2(0.72, -0.15);
	float a = atan(d.x, d.y);
	float beams = pow(0.5 + 0.5 * sin(a * 17.0 + TIME * 0.45), 3.0) * 0.7
			+ pow(0.5 + 0.5 * sin(a * 29.0 - TIME * 0.7), 5.0) * 0.5;
	float fade = smoothstep(1.15, 0.1, length(d));
	COLOR = vec4(ray_color, clamp(beams * fade * strength, 0.0, 1.0));
}

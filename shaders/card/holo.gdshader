shader_type canvas_item;
render_mode blend_add;
// Brilho holográfico por cima da moldura (usa o alfa da própria moldura).

uniform float strength = 0.3;
uniform float colorful = 1.0;
uniform vec2 tilt = vec2(0.0);

vec3 rainbow(float t) {
	return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67)));
}

void fragment() {
	float a = texture(TEXTURE, UV).a;
	float diag = UV.x * 0.9 + UV.y * 0.6 + tilt.x * 0.35 + tilt.y * 0.2;
	float band = pow(0.5 + 0.5 * sin((diag - TIME * 0.16) * 11.0), 6.0);
	vec3 hue = mix(vec3(1.0, 0.96, 0.85), rainbow(diag * 1.4 + TIME * 0.05), colorful);
	COLOR = vec4(hue, a * band * strength);
}

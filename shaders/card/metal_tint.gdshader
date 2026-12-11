shader_type canvas_item;
// Dessatura a peça neutra (amarronzada) e tinge com o metal da categoria.

uniform vec3 metal : source_color = vec3(0.8);
uniform float gain = 1.35;
uniform float iridescence = 0.0;
uniform float shine = 0.0;

vec3 rainbow(float t) {
	return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67)));
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 base = mix(metal, mix(vec3(1.0), rainbow(UV.x * 0.8 + UV.y * 1.3 - TIME * 0.12), 0.75), iridescence);
	vec3 rgb = base * lum * gain;
	rgb += vec3(smoothstep(0.68, 0.95, lum)) * 0.25;
	float band = fract((UV.x + UV.y * 0.7) * 0.7 - TIME * 0.22);
	rgb += shine * smoothstep(0.10, 0.0, abs(band - 0.5));
	COLOR = vec4(rgb, c.a) * COLOR.a;
}

shader_type canvas_item;
render_mode blend_add;
// Aura girando atrás da carta Ultimate.

vec3 rainbow(float t) {
	return 0.5 + 0.5 * cos(6.28318 * (t + vec3(0.0, 0.33, 0.67)));
}

void fragment() {
	vec2 p = (UV - 0.5) * vec2(2.0);
	float r = length(p);
	float a = atan(p.y, p.x);
	float spokes = pow(0.5 + 0.5 * sin(a * 12.0 + TIME * 0.9 + r * 3.0), 3.0);
	float swirl = pow(0.5 + 0.5 * sin(a * 5.0 - TIME * 0.6 - r * 8.0), 2.0);
	vec3 col = mix(vec3(1.0, 0.82, 0.4), rainbow(a / 6.28318 + TIME * 0.08), 0.65);
	float glow = smoothstep(1.0, 0.35, r);
	COLOR = vec4(col, clamp(glow * (0.2 + spokes * 0.65 + swirl * 0.3), 0.0, 1.0));
}

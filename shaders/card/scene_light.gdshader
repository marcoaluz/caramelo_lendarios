shader_type canvas_item;
// Luz do cenário por categoria (CARTAS_GUARDIOES §1): um só cenário, cinco luzes.

uniform float saturation = 1.0;
uniform float brightness = 1.0;
uniform vec3 tint_top : source_color = vec3(1.0);
uniform vec3 tint_bottom : source_color = vec3(1.0);
uniform vec3 fog_color : source_color = vec3(1.0);
uniform float fog = 0.0;
uniform float night_stars = 0.0;

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(127.1, 311.7))) * 43758.5453);
}

void fragment() {
	vec4 c = texture(TEXTURE, UV);
	float lum = dot(c.rgb, vec3(0.299, 0.587, 0.114));
	vec3 rgb = mix(vec3(lum), c.rgb, saturation);
	rgb *= mix(tint_top, tint_bottom, smoothstep(0.2, 0.85, UV.y)) * brightness;
	float wave = 0.5 + 0.5 * sin(UV.x * 9.0 + TIME * 0.5 + sin(UV.y * 13.0 - TIME * 0.35) * 2.0);
	float mist = fog * (0.35 + 0.65 * wave) * smoothstep(0.35, 0.75, UV.y);
	vec3 hue = mix(fog_color, fog_color.brg, 0.5 + 0.5 * sin(UV.x * 4.0 + TIME * 0.3));
	rgb = mix(rgb, hue, clamp(mist, 0.0, 0.85));
	vec2 grid = UV * vec2(46.0, 80.0);
	vec2 id = floor(grid);
	float dist = length(fract(grid) - 0.5);
	float twinkle = 0.5 + 0.5 * sin(TIME * 2.0 + hash(id + 7.0) * 20.0);
	rgb += night_stars * step(0.93, hash(id)) * smoothstep(0.28, 0.0, dist) * twinkle * (1.0 - smoothstep(0.45, 0.65, UV.y));
	COLOR = vec4(rgb, c.a);
}

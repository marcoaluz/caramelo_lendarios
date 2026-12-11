// Degradê dourado do título (ESTILO_ARTE §15.3). O Label vem com font_color branco: só o
// preenchimento branco vira degradê; contorno e sombra (sépia) passam como estão.
shader_type canvas_item;

uniform vec4 top : source_color = vec4(1.0, 0.953, 0.769, 1.0);      // #FFF3C4
uniform vec4 mid : source_color = vec4(0.910, 0.714, 0.290, 1.0);    // #E8B64A
uniform vec4 bottom : source_color = vec4(0.788, 0.541, 0.294, 1.0); // #C98A4B
uniform float line_px = 52.0;  // altura de uma linha (fonte + line_spacing)
uniform float top_px = 0.0;    // y local do topo da 1ª linha

varying vec4 v_color;
varying float v_y;

void vertex() {
	v_color = COLOR;
	v_y = VERTEX.y;
}

void fragment() {
	float fill = step(0.95, v_color.r) * step(0.95, v_color.g) * step(0.95, v_color.b);
	float t = clamp(fract((v_y - top_px) / line_px), 0.0, 1.0);
	vec3 g = t < 0.5 ? mix(top.rgb, mid.rgb, t * 2.0) : mix(mid.rgb, bottom.rgb, (t - 0.5) * 2.0);
	COLOR.rgb = mix(COLOR.rgb, g, fill);
}

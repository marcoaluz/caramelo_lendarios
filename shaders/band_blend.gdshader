shader_type canvas_item;
// Faixa de fundo da trilha: some aos poucos nos últimos `blend` px, sobre a faixa de baixo.
uniform float height = 1000.0;
uniform float blend = 300.0;
varying float y;

void vertex() {
	y = VERTEX.y;
}

void fragment() {
	COLOR.a *= smoothstep(0.0, 1.0, clamp((height - y) / blend, 0.0, 1.0));
}

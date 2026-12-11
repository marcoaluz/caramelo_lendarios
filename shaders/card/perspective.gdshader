shader_type canvas_item;
render_mode blend_premul_alpha;
// Inclinação 2.5D da carta inteira (P47). A textura é o SubViewport da carta (alfa
// pré-multiplicado). Com tilt = 0 a imagem sai igual à original.

uniform vec2 tilt = vec2(0.0);
uniform vec2 rect_size = vec2(900.0, 1040.0);
uniform float max_angle = 0.16;  // radianos
uniform float distance_ratio = 2.2;  // distância da câmera / altura

varying float fade;

void vertex() {
	fade = COLOR.a;
}

void fragment() {
	float ax = tilt.x * max_angle;
	float ay = -tilt.y * max_angle;
	// Eixos do plano da carta depois de girar em X e em Y.
	vec3 right = vec3(cos(ax), 0.0, sin(ax));
	vec3 down = vec3(-sin(ay) * sin(ax), cos(ay), sin(ay) * cos(ax));
	float d = rect_size.y * distance_ratio;
	vec2 s = (UV - 0.5) * rect_size;
	// Ponto (u, v) do plano que aparece no pixel s: s * (d + z) = d * (x, y).
	vec2 col_u = d * right.xy - s * right.z;
	vec2 col_v = d * down.xy - s * down.z;
	float det = col_u.x * col_v.y - col_v.x * col_u.y;
	vec2 target = s * d;
	vec2 point = vec2(target.x * col_v.y - col_v.x * target.y,
			col_u.x * target.y - target.x * col_u.y) / det;
	vec2 uv = point / rect_size + 0.5;
	float inside = step(0.0, uv.x) * step(uv.x, 1.0) * step(0.0, uv.y) * step(uv.y, 1.0);
	COLOR = texture(TEXTURE, uv) * inside * fade;
}

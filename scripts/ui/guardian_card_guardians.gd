extends RefCounted
## Montagem da carta de cada guardião: geometria e posições dos recortes.
## Os arquivos de cada camada ficam em data/cartas.json (guardian_card_data.gd).
## Coordenadas da moldura (640x864). Só aparência, nenhuma regra.
## Camadas "silver" e "platinum": recortes {region} desenhados em region.position + offset;
## sem "region", a peça inteira. "round" recorta a região em círculo, "at" fixa o destino
## e "size" redimensiona o recorte.
## "epic_rect" (opcional): onde o ornamento épico da Ultimate é desenhado.

const TABLE := {
	"caramelo": {
		"name": "Caramelo",
		"window": Rect2(191, 165, 259, 303),
		"scenery_zoom": 1.18,
		"scenery_anchor": Vector2(0.5, 0.52),
		"pose_box": Vector2(0.90, 0.76),
		"pose_margin": 0.06,  # distância da base da pose ao fundo da janela
		"pose_alpha": 0,  # alfa mínimo (0-255) para o recorte da pose
		"front_region": Rect2(0, 466, 640, 398),
		"front_width": 1.14,
		"front_inside": 0.70,  # fração da altura do primeiro plano dentro da janela
		"silver": [
			{"region": Rect2(46, 96, 168, 164)},
			{"region": Rect2(428, 96, 166, 164)},
		],
		"platinum": [{}],
		"backing": Rect2(121, 72, 398, 724),
		"border": Rect2(100, 46, 439, 770),
		"wings": true,
		"halo": true,
		"side_gems": true,
		"corner_medals": true,
	},
	"saci": {
		"name": "Saci",
		"window": Rect2(191, 165, 259, 301),
		"scenery_zoom": 1.08,  # sobra para o parallax não mostrar a beirada
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.92, 0.86),
		"pose_margin": 0.04,
		"pose_alpha": 40,
		"front_region": Rect2(0, 114, 640, 702),
		"front_width": 1.0,
		"front_inside": 0.75,
		"silver": [
			{"region": Rect2(0, 0, 320, 260), "offset": Vector2(15, 38)},
			{"region": Rect2(320, 0, 320, 260), "offset": Vector2(-29, 33)},
		],
		# Sem o escudo pintado e os cristais de cima: só os de baixo e o rubi.
		"platinum": [
			{"region": Rect2(0, 580, 320, 250), "offset": Vector2(-14, 0)},
			{"region": Rect2(320, 580, 320, 250), "offset": Vector2(14, 0)},
			{"region": Rect2(292, 98, 60, 60), "at": Vector2(290, 80), "round": true},
		],
		# Os bambus saem para os lados: só um fundo atrás do miolo, sem borda de metal.
		"backing": Rect2(140, 130, 360, 640),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"iara": {
		"name": "Iara",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.92, 0.84),
		"pose_margin": 0.05,
		"pose_alpha": 40,
		"front_region": Rect2(0, 348, 640, 280),
		"front_width": 1.0,
		"front_inside": 0.50,
		"silver": [
			{"region": Rect2(123, 50, 105, 106), "at": Vector2(126, 146), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(409, 51, 106, 106), "at": Vector2(440, 141), "size": Vector2(74, 74),
					"round": true},
		],
		# Só o escudo e os cristais de baixo; os do meio ficam de fora.
		"platinum": [
			{"region": Rect2(264, 42, 112, 140)},
			{"region": Rect2(30, 655, 160, 170), "offset": Vector2(-6, 4)},
			{"region": Rect2(435, 655, 165, 170), "offset": Vector2(6, 4)},
		],
		"epic_rect": Rect2(-70, 30, 780, 780),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
}


## Quem ainda não tem arte própria (e usa o sprite base com a moldura desenhada em código).
const DEFAULT := {
	"window": Rect2(191, 165, 259, 303),
	"scenery_zoom": 1.18,
	"scenery_anchor": Vector2(0.5, 0.52),
	"pose_box": Vector2(0.90, 0.76),
	"pose_margin": 0.06,
	"pose_alpha": 40,
	"front_region": Rect2(0, 466, 640, 398),
	"front_width": 1.14,
	"front_inside": 0.70,
	"silver": [{}],
	"platinum": [{}],
	"backing": Rect2(121, 72, 398, 724),
	"border": Rect2(100, 46, 439, 770),
	"wings": true,
	"halo": true,
	"side_gems": true,
	"corner_medals": true,
}


static func geometry(id: String) -> Dictionary:
	return TABLE.get(id, DEFAULT)

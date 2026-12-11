extends RefCounted
## Montagem da carta de cada guardião: arte, cenário e posições dos recortes.
## Coordenadas da moldura (640x864). Só aparência, nenhuma regra.
## Camadas "silver" e "platinum": recortes {region} desenhados em region.position + offset;
## sem "region", a peça inteira. "round" recorta a região em círculo e "at" fixa o destino.

const ROOT := "res://assets/ui/cartas/"

const TABLE := {
	"caramelo": {
		"name": "Caramelo",
		"dir": ROOT + "caramelo/",
		"window": Rect2(191, 165, 259, 303),
		"scenery": "res://assets/backgrounds/mata/mata_manha_v3.png",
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
		"dir": ROOT + "saci/",
		"window": Rect2(191, 165, 259, 301),
		"scenery": ROOT + "saci/cenario.png",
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
}

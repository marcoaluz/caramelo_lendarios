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
	"curupira": {
		"name": "Curupira",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.88, 0.84),
		"pose_margin": 0.05,
		"pose_alpha": 40,
		"front_region": Rect2(0, 414, 640, 448),
		"front_width": 1.0,
		"front_inside": 0.45,
		# Os medalhões da prata são maiores que os círculos da moldura: encolhidos para encaixar.
		"silver": [
			{"region": Rect2(108, 144, 112, 112), "at": Vector2(120, 141), "size": Vector2(82, 82),
					"round": true},
			{"region": Rect2(416, 144, 112, 112), "at": Vector2(437, 141), "size": Vector2(82, 82),
					"round": true},
		],
		# O escudo traz a gema embutida; só os cristais de baixo (os do meio flutuam).
		"platinum": [
			{"region": Rect2(258, 70, 128, 132), "at": Vector2(264, 44), "size": Vector2(112, 116)},
			{"region": Rect2(40, 612, 230, 205)},
			{"region": Rect2(372, 612, 230, 205)},
		],
		"epic_rect": Rect2(-110, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"batatao": {
		"name": "Batatão",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.88, 0.80),
		"pose_margin": 0.10,
		"pose_alpha": 40,
		"front_region": Rect2(0, 274, 640, 345),
		"front_width": 1.0,
		"front_inside": 0.60,
		"silver": [
			{"region": Rect2(115, 132, 86, 86), "at": Vector2(118, 139), "size": Vector2(86, 86),
					"round": true},
			{"region": Rect2(435, 132, 86, 86), "at": Vector2(435, 139), "size": Vector2(86, 86),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 42, 116, 152)},
			{"region": Rect2(36, 655, 155, 170)},
			{"region": Rect2(452, 655, 150, 170)},
		],
		# O anel de fogo é redondo (864x864): maior que a carta, sem distorcer.
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"boitata": {
		"name": "Boitatá",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.92, 0.84),
		"pose_margin": 0.05,
		"pose_alpha": 40,
		"front_region": Rect2(0, 478, 640, 386),
		"front_width": 1.0,
		"front_inside": 0.50,
		# Os medalhões saíram grandes e no meio da tela: recortados e levados para os círculos da moldura.
		"silver": [
			{"region": Rect2(84, 340, 182, 182), "at": Vector2(122, 148), "size": Vector2(76, 76),
					"round": true},
			{"region": Rect2(374, 340, 182, 182), "at": Vector2(442, 148), "size": Vector2(76, 76),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(264, 42, 112, 140)},
			{"region": Rect2(36, 655, 160, 170)},
			{"region": Rect2(440, 655, 165, 170)},
		],
		# A guirlanda de ouro cruzava o painel de Poder/Alcance/Fragmentos: apagada ali (borda suave).
		"flora_clear": Rect2(160, 625, 320, 240),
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

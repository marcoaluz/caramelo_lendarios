extends RefCounted
## Montagem da carta de cada guardião: geometria e posições dos recortes.
## Os arquivos de cada camada ficam em data/cartas.json (guardian_card_data.gd).
## Coordenadas da moldura (640x864). Só aparência, nenhuma regra.
## Camadas "silver" e "platinum": recortes {region} desenhados em region.position + offset;
## sem "region", a peça inteira. "round" recorta a região em círculo, "at" fixa o destino
## e "size" redimensiona o recorte.
## "pose_box_ultimate" e "pose_margin_ultimate" (opcionais): substituem pose_box/pose_margin na
## Ultimate, para o corpo ter o mesmo tamanho da carta comum. Margem negativa = a base do
## desenho (fitas) passa do fundo da janela, e os pés continuam na linha da comum.
## "epic_rect" (opcional): onde o ornamento épico da Ultimate é desenhado.
## Borda de metal comum (comum/borda_metal.png, a da carta do Caramelo): com COMMON_BORDER ligado,
## todo guardião cujo "border" está vazio recebe a mesma borda (COMMON_BORDER_RECT) e o mesmo fundo
## escuro (COMMON_BACKING) que o Caramelo. Para reverter: COMMON_BORDER := false (volta a só o
## Caramelo); para tirar de um guardião: NO_COMMON_BORDER.

const COMMON_BORDER := true
const COMMON_BORDER_RECT := Rect2(100, 46, 439, 770)
const COMMON_BACKING := Rect2(121, 72, 398, 724)
## Guardiões que ficam sem a borda comum mesmo com a flag ligada (peças que saem da moldura).
const NO_COMMON_BORDER := []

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
		"pose_box_ultimate": Vector2(0.81, 0.927),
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
			{"region": Rect2(258, 70, 128, 132), "at": Vector2(250, 42), "size": Vector2(147, 152)},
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
		"pose_box_ultimate": Vector2(0.92, 0.728),
		"pose_margin_ultimate": 0.078,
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
	"cobra": {
		"name": "Cobra Grande",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.94, 0.66),
		"pose_margin": 0.12,
		"pose_alpha": 40,
		"front_region": Rect2(0, 572, 640, 292),
		"front_width": 1.0,
		"front_inside": 0.45,
		# Os medalhões da prata são maiores que os círculos da moldura: encolhidos para encaixar.
		"silver": [
			{"region": Rect2(110, 139, 101, 101), "at": Vector2(123, 144), "size": Vector2(82, 82),
					"round": true},
			{"region": Rect2(431, 140, 101, 101), "at": Vector2(437, 143), "size": Vector2(82, 82),
					"round": true},
		],
		# O escudo traz a gema embutida; só os cristais de baixo (os do meio flutuam).
		"platinum": [
			{"region": Rect2(262, 40, 116, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"boto": {
		"name": "Boto",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.88, 0.80),
		"pose_margin": 0.10,
		"pose_alpha": 40,
		"front_region": Rect2(0, 578, 640, 286),
		"front_width": 1.0,
		"front_inside": 0.45,
		"silver": [
			{"region": Rect2(100, 130, 120, 120), "at": Vector2(125, 147), "size": Vector2(80, 80),
					"round": true},
			{"region": Rect2(420, 129, 120, 120), "at": Vector2(436, 146), "size": Vector2(80, 80),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(260, 30, 124, 158)},
			{"region": Rect2(32, 656, 162, 172)},
			{"region": Rect2(435, 656, 172, 172)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"galafuz": {
		"name": "Galafuz",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.80, 0.78),
		"pose_margin": 0.10,
		"pose_alpha": 40,
		"front_region": Rect2(0, 459, 640, 405),
		"front_width": 1.0,
		"front_inside": 0.40,
		"silver": [
			{"region": Rect2(115, 135, 96, 96), "at": Vector2(126, 147), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(437, 135, 96, 96), "at": Vector2(441, 147), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"mula": {
		"name": "Mula sem Cabeça",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.90, 0.78),
		"pose_margin": 0.10,
		"pose_box_ultimate": Vector2(1.022, 0.814),
		"pose_margin_ultimate": 0.041,
		"pose_alpha": 40,
		"front_region": Rect2(0, 590, 640, 274),
		"front_width": 1.0,
		"front_inside": 0.45,
		"silver": [
			{"region": Rect2(110, 140, 102, 102), "at": Vector2(123, 144), "size": Vector2(82, 82),
					"round": true},
			{"region": Rect2(433, 140, 102, 102), "at": Vector2(437, 143), "size": Vector2(82, 82),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"lobisomem": {
		"name": "Lobisomem",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.80, 0.80),
		"pose_margin": 0.10,
		"pose_box_ultimate": Vector2(0.918, 0.805),
		"pose_alpha": 40,
		"front_region": Rect2(0, 437, 640, 427),
		"front_width": 1.0,
		"front_inside": 0.40,
		"silver": [
			{"region": Rect2(114, 146, 92, 92), "at": Vector2(127, 148), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(436, 146, 92, 92), "at": Vector2(441, 148), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"mae_de_ouro": {
		"name": "Mãe-de-Ouro",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.80, 0.80),
		"pose_margin": 0.10,
		"pose_alpha": 40,
		"front_region": Rect2(0, 545, 640, 266),
		"front_width": 1.0,
		"front_inside": 0.45,
		"silver": [
			{"region": Rect2(118, 152, 84, 84), "at": Vector2(129, 150), "size": Vector2(70, 70),
					"round": true},
			{"region": Rect2(438, 154, 84, 84), "at": Vector2(443, 150), "size": Vector2(70, 70),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"et_varginha": {
		"name": "ET de Varginha",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.80, 0.80),
		"pose_margin": 0.10,
		"pose_alpha": 40,
		"front_region": Rect2(0, 393, 640, 471),
		"front_width": 1.0,
		"front_inside": 0.62,
		# Medalhões normalizados em (160,187) e (480,187) com ~85 px (tools/normalizar_carta_et.py).
		"silver": [
			{"region": Rect2(114, 141, 92, 92), "at": Vector2(127, 148), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(434, 141, 92, 92), "at": Vector2(441, 148), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"cuca": {
		"name": "Cuca",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.92, 0.86),
		"pose_margin": 0.04,
		"pose_box_ultimate": Vector2(1.261, 0.876),
		"pose_margin_ultimate": 0.037,
		"pose_alpha": 40,
		"front_region": Rect2(0, 563, 640, 293),
		"front_width": 1.0,
		"front_inside": 0.60,
		# Medalhões normalizados em (160,187) e (480,187) com ~85 px (tools/normalizar_carta_cuca.py).
		"silver": [
			{"region": Rect2(114, 141, 92, 92), "at": Vector2(127, 148), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(434, 141, 92, 92), "at": Vector2(441, 148), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"caipora": {
		"name": "Caipora",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.92, 0.786),  # corpo na mediana das cartas aprovadas
		"pose_margin": 0.05,
		"pose_alpha": 40,
		"front_region": Rect2(0, 380, 640, 476),
		"front_width": 1.0,
		"front_inside": 0.50,
		# Medalhões normalizados em (160,187) e (480,187) com ~85 px (tools/normalizar_carta_caipora.py).
		"silver": [
			{"region": Rect2(114, 141, 92, 92), "at": Vector2(127, 148), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(434, 141, 92, 92), "at": Vector2(441, 148), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
		"backing": Rect2(140, 160, 362, 634),
		"border": Rect2(),
		"wings": false,
		"halo": false,
		"side_gems": false,
		"corner_medals": false,
	},
	"boi_bumba": {
		"name": "Boi-bumbá",
		"window": Rect2(191, 165, 258, 302),
		"scenery_zoom": 1.08,
		"scenery_anchor": Vector2(0.5, 0.5),
		"pose_box": Vector2(0.96, 0.86),
		"pose_margin": 0.04,
		# Box exceeds the frame on purpose: the Boi body in boi_bumba/pose_ultimate.png is small inside
		# the ribbon ring, so matching its body height to the common card scales the image ~1.66x and
		# crops the ring/ribbons and a bit of the tail. Hand-calibrated for the current art; revisit if
		# the art changes. Approved by Marco on 2026-12-21 (V1).
		"pose_box_ultimate": Vector2(1.656, 1.136),
		"pose_margin_ultimate": -0.227,
		"pose_alpha": 40,
		"front_region": Rect2(0, 565, 640, 291),
		"front_width": 1.0,
		"front_inside": 0.60,
		# Flores da Ultimate apagadas no painel de Poder/Alcance/Fragmentos.
		"flora_clear": Rect2(165, 610, 310, 230),
		# Medalhões normalizados em (160,187) e (480,187) com ~85 px (tools/normalizar_carta_boi_bumba.py).
		"silver": [
			{"region": Rect2(114, 141, 92, 92), "at": Vector2(127, 148), "size": Vector2(74, 74),
					"round": true},
			{"region": Rect2(434, 141, 92, 92), "at": Vector2(441, 148), "size": Vector2(74, 74),
					"round": true},
		],
		"platinum": [
			{"region": Rect2(262, 40, 114, 146)},
			{"region": Rect2(34, 658, 160, 168)},
			{"region": Rect2(434, 658, 162, 168)},
		],
		"epic_rect": Rect2(-112, 6, 864, 864),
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


## Caixa e margem da pose: {"box": Vector2, "margin": float}.
static func pose_fit(geo: Dictionary, ultimate: bool) -> Dictionary:
	var box: Vector2 = geo["pose_box"]
	var margin: float = geo["pose_margin"]
	if ultimate:
		box = geo.get("pose_box_ultimate", box)
		margin = geo.get("pose_margin_ultimate", margin)
	return {"box": box, "margin": margin}


static func geometry(id: String) -> Dictionary:
	var geo: Dictionary = TABLE.get(id, DEFAULT)
	var frame: Rect2 = geo["border"]
	if COMMON_BORDER and not frame.has_area() and not NO_COMMON_BORDER.has(id):
		geo = geo.duplicate()
		geo["border"] = COMMON_BORDER_RECT
		geo["backing"] = COMMON_BACKING
	return geo

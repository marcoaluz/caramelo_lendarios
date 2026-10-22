extends RefCounted
## Fases do protótipo. Mapa: "." mata, "~" rio, "#" pedra. x = coluna, y = linha.
## Toda fase aqui passa pelo solucionador (tools/validate_levels.gd).

const LEVELS := [
	{
		"name": "Primeiro latido",
		"hint": "Toque no Caramelo, depois numa casa. Toque nele de novo para girar.",
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [{"type": "lenhador", "x": 3, "y": 1}, {"type": "lenhador", "x": 3, "y": 3}],
		"hand": ["caramelo"],
		"par": 1,
	},
	{
		"name": "Bateu!",
		"hint": "O latido empurra. Quem bate na pedra leva mais 1 de dano.",
		"map": ["......", "......", ".....#", "......", "......", "......"],
		"enemies": [{"type": "lenhador", "x": 1, "y": 2}, {"type": "grileiro", "x": 4, "y": 2}],
		"hand": ["caramelo"],
		"par": 1,
	},
	{
		"name": "Escorrega, turista",
		"hint": "O turista empurrado desliza até bater em alguma coisa.",
		"map": ["......", "......", "......", "......", "......", "..#..."],
		"enemies": [{"type": "turista", "x": 2, "y": 1}, {"type": "grileiro", "x": 2, "y": 4}],
		"hand": ["caramelo"],
		"par": 1,
	},
	{
		"name": "Redemoinho do Saci",
		"hint": "O Saci acerta as quatro diagonais, até 2 casas.",
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [
			{"type": "lenhador", "x": 1, "y": 1}, {"type": "lenhador", "x": 4, "y": 4},
			{"type": "lenhador", "x": 3, "y": 1}, {"type": "lenhador", "x": 0, "y": 4},
		],
		"hand": ["saci"],
		"par": 1,
	},
	{
		"name": "Late e gira",
		"hint": "O Caramelo age primeiro. Empurre o grileiro para dentro do redemoinho do Saci.",
		"map": ["..#...", "......", "....#.", "......", "......", "......"],
		"enemies": [
			{"type": "grileiro", "x": 2, "y": 3}, {"type": "lenhador", "x": 2, "y": 1},
			{"type": "lenhador", "x": 5, "y": 3},
		],
		"hand": ["caramelo", "saci"],
		"par": 2,
	},
	{
		"name": "A voz da Iara",
		"hint": "A Iara afoga quem está no rio e acerta quem estiver colado nela.",
		"map": ["......", "..~...", "..~...", "..~...", "..~...", "......"],
		"enemies": [
			{"type": "grileiro", "x": 2, "y": 1}, {"type": "lenhador", "x": 2, "y": 4},
			{"type": "lenhador", "x": 3, "y": 2},
		],
		"hand": ["iara"],
		"par": 1,
	},
	{
		"name": "Para o rio!",
		"hint": "Empurre os invasores para a água antes de a Iara cantar.",
		"map": ["......", "......", "..~~~.", "~.....", "......", "......"],
		"enemies": [
			{"type": "grileiro", "x": 3, "y": 5}, {"type": "grileiro", "x": 3, "y": 1},
			{"type": "lenhador", "x": 5, "y": 2},
		],
		"hand": ["caramelo", "iara"],
		"par": 2,
	},
	{
		"name": "Tratorzão do Desmate",
		"hint": "O trator não sai do lugar e tem 3 de vida. Precisa de um golpe de cada guardião.",
		"map": ["......", "......", "#.....", "..~...", "......", "......"],
		"enemies": [
			{"type": "trator", "x": 2, "y": 2}, {"type": "lenhador", "x": 5, "y": 2},
			{"type": "lenhador", "x": 5, "y": 5},
		],
		"hand": ["caramelo", "saci", "iara"],
		"par": 3,
	},
	{
		"name": "Turista no rio",
		"hint": "Use a água: quem escorrega ou é empurrado para o rio, a Iara afoga.",
		"map": ["....~.", "~....~", "~.....", "....#.", "......", "......"],
		"enemies": [
			{"type": "turista", "x": 4, "y": 1}, {"type": "grileiro", "x": 1, "y": 2},
			{"type": "lenhador", "x": 5, "y": 2},
		],
		"hand": ["caramelo", "saci", "iara"],
		"par": 3,
	},
	{
		"name": "A mata em festa",
		"hint": "Todo mundo junto. Lembre a ordem: 1, 2, 3.",
		"map": ["......", "......", ".~....", "......", "......", "......"],
		"enemies": [
			{"type": "trator", "x": 2, "y": 2}, {"type": "turista", "x": 2, "y": 4},
			{"type": "grileiro", "x": 1, "y": 3}, {"type": "lenhador", "x": 5, "y": 3},
		],
		"hand": ["caramelo", "saci", "iara"],
		"par": 3,
	},
]

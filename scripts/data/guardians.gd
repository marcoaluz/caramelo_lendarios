extends RefCounted
## Tabela dos guardiões (RULES 3.2 e 4). Só dados, nenhuma lógica.
## order = coluna "Ordem" da RULES 3.2. Passivos têm ordem < 1, na sequência das etapas da fase 0
## (pegadas, marca, dança), e nunca -1 (Rules.order_index usa -1 para "não existe"); mostram "P".
## enabled = tem regra implementada em scripts/rules/actions.gd.
## targeted = o posicionamento leva um alvo (`target`, RULES 2.7; só o ET de Varginha). Ausente = false.

const GUARDIANS := {
	"curupira": {
		"name": "Curupira", "article": "o", "order": -4, "aquatic": false, "directional": true,
		"passive": true, "letter": "CU", "color": Color(0.80, 0.30, 0.10), "shout": "Pegadas!", "enabled": true,
	},
	"caipora": {
		"name": "Caipora", "article": "a", "order": -3, "aquatic": false, "directional": false,
		"passive": true, "letter": "CP", "color": Color(0.451, 0.702, 0.149), "shout": "Marcado!", "enabled": true,
	},
	"boi_bumba": {
		"name": "Boi-bumbá", "article": "o", "order": -2, "aquatic": false, "directional": false,
		"passive": true, "letter": "BB", "color": Color(0.878, 0.251, 0.627), "shout": "Ê, boi!", "enabled": true,
	},
	"cuca": {
		"name": "Cuca", "article": "a", "order": 1, "aquatic": false, "directional": false,
		"passive": false, "letter": "CC", "color": Color(0.353, 0.302, 0.749), "shout": "Vira sapo!", "enabled": true,
	},
	"mula": {
		"name": "Mula sem Cabeça", "article": "a", "order": 2, "aquatic": false, "directional": true,
		"passive": false, "letter": "MU", "color": Color(0.90, 0.40, 0.10), "shout": "Piiih!", "enabled": true,
	},
	"caramelo": {
		"name": "Caramelo", "article": "o", "order": 3, "aquatic": false, "directional": true,
		"passive": false, "letter": "C", "color": Color(0.85, 0.55, 0.20), "shout": "AU!", "enabled": true,
	},
	"cobra": {
		"name": "Cobra Grande", "article": "a", "order": 4, "aquatic": true, "directional": false,
		"passive": false, "letter": "CO", "color": Color(0.10, 0.55, 0.35), "shout": "Ssss!", "enabled": true,
	},
	"et_varginha": {
		"name": "ET de Varginha", "article": "o", "order": 5, "aquatic": false, "directional": false,
		"passive": false, "letter": "ET", "color": Color(0.80, 0.18, 0.36), "shout": "Bip bip!", "enabled": true,
		"targeted": true,
	},
	"boto": {
		"name": "Boto", "article": "o", "order": 6, "aquatic": false, "directional": false,
		"passive": false, "letter": "BO", "color": Color(1.00, 0.78, 0.88), "shout": "Hmmm!", "enabled": true,
	},
	"saci": {
		"name": "Saci", "article": "o", "order": 7, "aquatic": false, "directional": false,
		"passive": false, "letter": "S", "color": Color(0.85, 0.18, 0.18), "shout": "Fuuu!", "enabled": true,
	},
	"batatao": {
		"name": "Batatão", "article": "o", "order": 8, "aquatic": false, "directional": true,
		"passive": false, "letter": "BA", "color": Color(1.00, 0.45, 0.10), "shout": "Bum!", "enabled": true,
	},
	"boitata": {
		"name": "Boitatá", "article": "o", "order": 9, "aquatic": false, "directional": false,
		"passive": false, "letter": "BT", "color": Color(1.00, 0.65, 0.10), "shout": "Fogo!", "enabled": true,
	},
	"galafuz": {
		"name": "Galafuz", "article": "o", "order": 10, "aquatic": true, "directional": false,
		"passive": false, "letter": "GZ", "color": Color(0.45, 0.80, 0.95), "shout": "Fiiu!", "enabled": true,
	},
	"iara": {
		"name": "Iara", "article": "a", "order": 11, "aquatic": true, "directional": false,
		"passive": false, "letter": "I", "color": Color(0.15, 0.75, 0.75), "shout": "Lá-lá-lá!", "enabled": true,
	},
	"lobisomem": {
		"name": "Lobisomem", "article": "o", "order": 12, "aquatic": false, "directional": false,
		"passive": false, "letter": "LO", "color": Color(0.45, 0.35, 0.55), "shout": "Auuu!", "enabled": true,
	},
	"mae_de_ouro": {
		"name": "Mãe-de-Ouro", "article": "a", "order": 13, "aquatic": false, "directional": false,
		"passive": false, "letter": "MO", "color": Color(0.95, 0.80, 0.20), "shout": "Brilha!", "enabled": true,
	},
}

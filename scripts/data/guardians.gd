extends RefCounted
## Tabela dos guardiões (RULES 3.2 e 4). Só dados, nenhuma lógica.
## order = coluna "Ordem" da RULES 3.2 (Curupira = 0, a interface mostra "P").
## enabled = tem regra implementada em scripts/rules/actions.gd.
## Cores, letras e gritos dos ainda não implementados são provisórios.

const GUARDIANS := {
	"curupira": {
		"name": "Curupira", "article": "o", "order": 0, "aquatic": false, "directional": true,
		"passive": true, "letter": "CU", "color": Color(0.80, 0.30, 0.10), "shout": "Pegadas!", "enabled": false,
	},
	"mula": {
		"name": "Mula sem Cabeça", "article": "a", "order": 1, "aquatic": false, "directional": true,
		"passive": false, "letter": "MU", "color": Color(0.90, 0.40, 0.10), "shout": "Piiih!", "enabled": false,
	},
	"caramelo": {
		"name": "Caramelo", "article": "o", "order": 2, "aquatic": false, "directional": true,
		"passive": false, "letter": "C", "color": Color(0.85, 0.55, 0.20), "shout": "AU!", "enabled": true,
	},
	"cobra": {
		"name": "Cobra Grande", "article": "a", "order": 3, "aquatic": true, "directional": false,
		"passive": false, "letter": "CO", "color": Color(0.10, 0.55, 0.35), "shout": "Ssss!", "enabled": false,
	},
	"boto": {
		"name": "Boto", "article": "o", "order": 4, "aquatic": false, "directional": false,
		"passive": false, "letter": "BO", "color": Color(0.90, 0.55, 0.70), "shout": "Hmmm!", "enabled": false,
	},
	"saci": {
		"name": "Saci", "article": "o", "order": 5, "aquatic": false, "directional": false,
		"passive": false, "letter": "S", "color": Color(0.85, 0.18, 0.18), "shout": "Fuuu!", "enabled": true,
	},
	"batatao": {
		"name": "Batatão", "article": "o", "order": 6, "aquatic": false, "directional": true,
		"passive": false, "letter": "BA", "color": Color(1.00, 0.45, 0.10), "shout": "Bum!", "enabled": false,
	},
	"boitata": {
		"name": "Boitatá", "article": "o", "order": 7, "aquatic": false, "directional": false,
		"passive": false, "letter": "BT", "color": Color(1.00, 0.65, 0.10), "shout": "Fogo!", "enabled": false,
	},
	"galafuz": {
		"name": "Galafuz", "article": "o", "order": 8, "aquatic": true, "directional": false,
		"passive": false, "letter": "GA", "color": Color(0.45, 0.80, 0.30), "shout": "Fiiu!", "enabled": false,
	},
	"iara": {
		"name": "Iara", "article": "a", "order": 9, "aquatic": true, "directional": false,
		"passive": false, "letter": "I", "color": Color(0.15, 0.75, 0.75), "shout": "Lá-lá-lá!", "enabled": true,
	},
	"lobisomem": {
		"name": "Lobisomem", "article": "o", "order": 10, "aquatic": false, "directional": false,
		"passive": false, "letter": "LO", "color": Color(0.45, 0.35, 0.55), "shout": "Auuu!", "enabled": false,
	},
	"mae_de_ouro": {
		"name": "Mãe-de-Ouro", "article": "a", "order": 11, "aquatic": false, "directional": false,
		"passive": false, "letter": "MO", "color": Color(0.95, 0.80, 0.20), "shout": "Brilha!", "enabled": false,
	},
}

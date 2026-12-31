extends RefCounted
## Tabela dos invasores (RULES 5). Só dados; `row_of` escolhe a linha que vale (sapo ou tipo).
## Cores e letras dos ainda não implementados são provisórias.

const ENEMIES := {
	"lenhador": {
		"name": "Lenhador", "hp": 1, "slides": false, "immovable": false, "flying": false, "dirties_river": false,
		"letter": "L", "color": Color(0.55, 0.33, 0.17), "enabled": true,
	},
	"grileiro": {
		"name": "Grileiro", "hp": 2, "slides": false, "immovable": false, "flying": false, "dirties_river": false,
		"letter": "G", "color": Color(0.22, 0.24, 0.30), "enabled": true,
	},
	"turista": {
		"name": "Turista", "hp": 2, "slides": true, "immovable": false, "flying": false, "dirties_river": false,
		"letter": "T", "color": Color(0.93, 0.45, 0.65), "enabled": true,
	},
	"trator": {
		"name": "Tratorzão", "hp": 3, "slides": false, "immovable": true, "flying": false, "dirties_river": false,
		"letter": "TR", "color": Color(0.95, 0.78, 0.12), "enabled": true,
	},
	"garimpeiro": {
		"name": "Garimpeiro", "hp": 2, "slides": false, "immovable": false, "flying": false, "dirties_river": true,
		"letter": "GM", "color": Color(0.60, 0.50, 0.25), "enabled": true,
	},
	"drone": {
		"name": "Caçador de Drone", "hp": 1, "slides": false, "immovable": false, "flying": true, "dirties_river": false,
		"letter": "DR", "color": Color(0.40, 0.45, 0.55), "enabled": true,
	},
	"influencer": {
		"name": "Influencer", "hp": 1, "slides": false, "immovable": false, "flying": false, "dirties_river": false,
		"letter": "IN", "color": Color(0.85, 0.30, 0.80), "enabled": true,
	},
}

## RULES 4.14.4: invasor enfeitiçado pela Cuca. Mesma vida, casa e escudo; para todas as regras é um
## terrestre comum (não é firme, não voa, não desliza e não suja rio).
const FROG_ROW := {"slides": false, "immovable": false, "flying": false, "dirties_river": false}


## Linha que vale AGORA para o invasor `e` ({"type", "frog"?, ...}): a do sapo ou a do tipo.
static func row_of(e: Dictionary) -> Dictionary:
	if e.has("frog"):
		return FROG_ROW
	return ENEMIES[e["type"]]

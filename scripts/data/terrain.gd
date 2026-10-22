extends RefCounted
## Tabela de terrenos (RULES 1). Só dados, nenhuma lógica.
## land_guardian / water_guardian / enemy = quem pode ocupar a casa.
## deny = motivo mostrado quando um guardião que não pode ocupar tenta ficar aí.

const TERRAIN := {
	".": {
		"name": "Mata", "land_guardian": true, "water_guardian": false, "enemy": true,
		"color": Color(0.30, 0.55, 0.25), "deny": "",
	},
	"~": {
		"name": "Rio", "land_guardian": false, "water_guardian": true, "enemy": true,
		"color": Color(0.17, 0.47, 0.76), "deny": "Só a Iara fica no rio.",
	},
	"#": {
		"name": "Pedra", "land_guardian": false, "water_guardian": false, "enemy": false,
		"color": Color(0.52, 0.52, 0.55), "deny": "Pedra não dá para ocupar.",
	},
	"=": {
		"name": "Trilha", "land_guardian": false, "water_guardian": false, "enemy": true,
		"color": Color(0.60, 0.45, 0.28), "deny": "Trilha não dá para ocupar.",
	},
}

extends RefCounted
## Dirige a tela Jogo como um jogador (P19): usado pelo playtest e pelos testes de interface.
## Só toques: seleciona o guardião, toca a casa e, nos direcionais, toca de novo até a direção;
## no ET (`target`), toca a casa-alvo logo depois.

const Guardians = preload("res://scripts/data/guardians.gd")


## Posiciona cada {type, cell, dir} da lista pela interface.
static func place(game: Control, sol: Array) -> void:
	for p in sol:
		var gtype: String = p["type"]
		game.select(gtype)
		game.tap_cell(p["cell"])
		if p.has("target"):  # ET (RULES 4.13.12): o 2º toque, numa casa da zona, define o alvo
			game.tap_cell(p["target"])
			continue
		var row: Dictionary = Guardians.GUARDIANS[gtype]
		if not row["directional"]:
			continue
		var guard := 0
		while guard < 4 and int(_placed(game, gtype).get("dir", -1)) != int(p["dir"]):
			game.select(gtype)
			game.tap_cell(p["cell"])
			guard += 1


static func _placed(game: Control, gtype: String) -> Dictionary:
	var i: int = game.placement_index(gtype)
	if i < 0:
		return {}
	var p: Dictionary = game.board.placements[i]
	return p

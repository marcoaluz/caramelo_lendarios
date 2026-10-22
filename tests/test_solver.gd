extends "res://tests/base_test.gd"
## Solucionador (Rules.solve).

var _lv: Array = LevelLoader.load_chapter("res://data/levels/cap0_prototipo")

## Linha de base (saída de `godot.sh validate` no estado atual).
# Fase 9 passou de 6 para 3 e depois para 4 soluções nos redesenhos do P03 (ver docs/DECISOES.md).
const BASE_COUNTS := [3, 1, 1, 1, 1, 1, 1, 1, 4, 2]


func test_solve_encontra_o_par_de_cada_fase() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		eq(Rules.solve(lv, 1)["par"], lv["par"], "par da fase %d" % (i + 1))


func test_solve_contagens_iguais_a_linha_de_base() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		eq(Rules.solve(lv, 1)["count"], BASE_COUNTS[i], "soluções da fase %d" % (i + 1))


func test_solve_max_size_limita_o_tamanho() -> void:
	var lv: Dictionary = _lv[4]
	var r := Rules.solve(lv, 1, 1)
	eq(r["par"], -1, "fase 5 não tem solução com 1 guardião")
	eq(r["count"], 0, "nenhuma contada")
	var r2 := Rules.solve(lv, 1, 2)
	eq(r2["par"], 2, "com max_size 2 acha")


func test_solve_max_size_menor_que_o_par_em_fase_de_3() -> void:
	var lv: Dictionary = _lv[7]
	eq(Rules.solve(lv, 1, 2)["par"], -1, "fase 8 precisa de 3")


func test_solve_poder_2_nunca_tem_menos_vitorias() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		var t1 := 0
		for v in Rules.solve(lv, 1)["by_size"].values():
			t1 += v
		var t2 := 0
		for v in Rules.solve(lv, 2)["by_size"].values():
			t2 += v
		ok(t2 >= t1, "fase %d: Poder 2 tem %d vitórias, Poder 1 tem %d" % [i + 1, t2, t1])


func test_solve_exemplo_realmente_vence() -> void:
	for i in _lv.size():
		var lv: Dictionary = _lv[i]
		var ex: Array = Rules.solve(lv, 1)["example"]
		eq(ex.size(), lv["par"], "tamanho do exemplo da fase %d" % (i + 1))
		eq(resolver(lv, ex)["win"], true, "exemplo da fase %d vence" % (i + 1))


func test_solve_e_deterministico() -> void:
	var lv: Dictionary = _lv[4]
	eq(str(Rules.solve(lv, 1)), str(Rules.solve(lv, 1)), "mesma saída duas vezes")

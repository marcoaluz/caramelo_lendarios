extends "res://tests/base_test.gd"
## Regressão (P34): evoluir o Caramelo não pode deixar uma fase do Cap. 2 impossível
## (a c2-10 chegou a ficar sem nenhuma vitória com o Caramelo evoluído).

const LevelLoader = preload("res://scripts/level_loader.gd")


func test_cap2_de_c2_09_em_diante_tem_vitoria_com_caramelo_poder_2_e_3() -> void:
	var testadas := []
	for n in range(9, 21):
		var id := "c2-%02d" % n
		var lv := LevelLoader.load_file(id)
		ok(not lv.has("error"), "%s carrega" % id)
		if lv.has("error"):
			continue
		var mao: Array = lv["hand"]
		if not mao.has("caramelo"):
			continue
		testadas.append(id)
		for poder in [2, 3]:
			# Guardião fora do dicionário vale Poder 1; limit 1 para na primeira vitória.
			var r: Dictionary = Rules.solve(lv, {"caramelo": poder}, 99, 1)
			ok(int(r["count"]) > 0, "%s sem vitória com Caramelo em Poder %d" % [id, poder])
	ok(testadas.has("c2-10"), "c2-10 tem Caramelo na mão e entra na regressão")


## P33b (PROPOSTA_CARAMELO_NA_MAO §5): c2-15 e c2-17 ganham o Caramelo a mais e entram na
## regressão acima. Falha até o level-designer mudar as duas fases.
func test_c2_15_e_c2_17_entram_na_regressao_do_caramelo_evoluido() -> void:
	for id in ["c2-15", "c2-17"]:
		var lv := LevelLoader.load_file(id)
		ok(not lv.has("error"), "%s carrega" % id)
		if lv.has("error"):
			continue
		var mao: Array = lv["hand"]
		ok(mao.has("caramelo"), "%s tem Caramelo na mão" % id)
		for poder in [2, 3]:
			var r: Dictionary = Rules.solve(lv, {"caramelo": poder}, 99, 1)
			ok(int(r["count"]) > 0, "%s sem vitória com Caramelo em Poder %d" % [id, poder])

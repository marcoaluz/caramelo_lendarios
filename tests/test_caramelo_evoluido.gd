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

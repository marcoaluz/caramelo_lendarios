extends "res://tests/base_test.gd"
## Resolução geral (RULES 3.1, 3.2, 7).

var _lv: Array = LevelLoader.load_chapter("res://data/levels/cap0_prototipo")


func _fase_tres() -> Dictionary:
	return fase(["......", "..~...", "......", "......", "......", ".....L"], ["caramelo", "saci", "iara"])


func test_ordem_global_independe_da_lista() -> void:
	var lv := _fase_tres()
	var base := [g("caramelo", 0, 2, BAIXO), g("saci", 4, 3), g("iara", 2, 1)]
	var perms := [[0, 1, 2], [0, 2, 1], [1, 0, 2], [1, 2, 0], [2, 0, 1], [2, 1, 0]]
	for perm in perms:
		var lista := []
		for i in perm:
			lista.append(base[i])
		var r := resolver(lv, lista)
		var ordem := []
		for ev in r["events"]:
			if ev["kind"] == "act":
				ordem.append(ev["guardian"])
		eq(ordem, ["caramelo", "saci", "iara"], "ordem com permutação %s" % str(perm))


func test_vitoria_so_com_todos_derrotados() -> void:
	var lv := fase(["......", "......", "......", "......", "......", "......"], ["caramelo"],
		{"enemies": [{"type": "lenhador", "x": 3, "y": 1}, {"type": "lenhador", "x": 3, "y": 3}]})
	eq(resolver(lv, [g("caramelo", 3, 0, BAIXO)])["win"], true, "linha pega os dois")
	eq(resolver(lv, [g("caramelo", 0, 1, DIREITA)])["win"], false, "um sobrou")


func test_sem_guardioes_nao_vence() -> void:
	var lv := fase(["......", "......", "......", "......", "......", "L....."], ["caramelo"])
	eq(resolver(lv, [])["win"], false, "invasores vivos")


func test_eventos_comecam_com_act_do_primeiro_guardiao() -> void:
	var lv := _fase_tres()
	var r := resolver(lv, [g("saci", 4, 3), g("caramelo", 0, 2, BAIXO)])
	var ev0: Dictionary = r["events"][0]
	eq(ev0["kind"], "act", "primeiro evento")
	eq(ev0["guardian"], "caramelo", "primeiro a agir")


func test_combo_conta_golpes() -> void:
	var um := fase(["......", "......", "......", "..G...", "......", "......"], ["caramelo"])
	eq(resolver(um, [g("caramelo", 2, 5, CIMA)])["combo"], 1, "só o latido")
	var dois := fase(["..G...", "......", "......", "......", "......", "......"], ["caramelo"])
	eq(resolver(dois, [g("caramelo", 2, 5, CIMA)])["combo"], 2, "latido + Bateu")
	var saci := fase(["......", "......", "......", "...L..", "....L.", "......"], ["saci"])
	eq(resolver(saci, [g("saci", 2, 2)])["combo"], 2, "dois golpes do Saci")


func test_determinismo_em_tres_fases() -> void:
	for idx in [4, 8, 9]:
		var lv: Dictionary = _lv[idx]
		var ex: Array = Rules.solve(lv, 1)["example"]
		var a := str(resolver(lv, ex)["events"])
		var b := str(resolver(lv, ex)["events"])
		eq(a, b, "fase %d" % (idx + 1))
		ok(a != "[]", "fase %d gerou eventos" % (idx + 1))


func test_estrelas_derrota_sempre_zero() -> void:
	eq(Rules.stars(false, 1, 1, 2), 0, "Poder 1, dentro do par")
	eq(Rules.stars(false, 2, 1, 2), 0, "Poder 2")
	eq(Rules.stars(false, 1, 5, 2), 0, "acima do par")


func test_estrelas_poder_1_dentro_do_par_da_3() -> void:
	eq(Rules.stars(true, 1, 1, 2), 3, "abaixo do par")
	eq(Rules.stars(true, 1, 2, 2), 3, "igual ao par")


func test_estrelas_poder_1_acima_do_par_da_2() -> void:
	eq(Rules.stars(true, 1, 3, 2), 2, "um acima do par")


func test_estrelas_poder_maior_que_1_da_so_1() -> void:
	eq(Rules.stars(true, 2, 1, 2), 1, "Poder 2 dentro do par")
	eq(Rules.stars(true, 2, 5, 2), 1, "Poder 2 acima do par")
	eq(Rules.stars(true, 3, 1, 2), 1, "Poder 3")

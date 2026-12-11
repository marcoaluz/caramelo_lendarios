extends "res://tests/base_test.gd"
## P33b — Caramelo na mão (RULES v1.12: 2.4, 2.8, 7.5-7.6, 9 `lesson`, 10.7, 10.8).
## Casos C1-C12 de docs/PROPOSTA_CARAMELO_NA_MAO.md §9.
##
## Contratos que estes testes esperam (o código ainda não existe no P33b, tarefa 2):
## - tools/validate_levels.gd (solver-engineer):
##     static func level_tags(lv: Dictionary) -> Array
##         tags das regras 10.1-10.4 (mesmo texto de hoje) + caramelo_tags(lv), na ordem.
##     static func caramelo_tags(lv: Dictionary) -> Array
##         só as tags de 10.7 e 10.8. A 10.7 vale quando a pasta de lv["path"] é uma das
##         de LevelLoader.GAME_CHAPTERS (cap0..cap3); sandbox, Desafio e Infinito: só 10.8.
## - scripts/level_loader.gd (dev-gdscript): validate() recusa `lesson` fora da mão, "caramelo"
##     ou não-texto com "'lesson' precisa ser um guardião da mão, sem ser o Caramelo."
## - scripts/ui/game_screen.gd (dev-gdscript):
##     static func result_why_text(stars: int, par: int) -> String  (★★★ e ★★; ★ devolve "")

const LevelLoader = preload("res://scripts/level_loader.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const VALIDATOR := "res://tools/validate_levels.gd"
const GAME_SCRIPT := "res://scripts/ui/game_screen.gd"
const TMP := "user://test_caramelo_na_mao_tmp"
const CAMPANHA := "res://data/levels/cap2_rio/teste_p33b.json"  # só decide o escopo da 10.7
const LESSON_ERRO := "'lesson' precisa ser um guardião da mão, sem ser o Caramelo."
const TAGS_10_7 := ["SEM CARAMELO", "ADIADA COM CARAMELO", "FOLGA", "SEM VITORIA SEM CARAMELO", "FALTA LESSON"]
const ADIADAS := ["c2-08", "c3-03", "c3-04", "c3-11", "c3-12", "c3-13", "c3-14", "c3-16", "c3-17", "c3-19", "c3-20"]
const TUTORIAIS_SOLO := {
	"p04": "saci", "p06": "iara", "c1-04": "saci", "c1-10": "batatao", "c1-13": "boitata",
	"c2-01": "iara", "c2-04": "galafuz", "c2-14": "cobra", "c3-01": "lobisomem",
	"c3-05": "mula", "c3-09": "batatao",
}


# ------------------------------------------------------------------ helpers

## Fase sintética de campanha (cap2_rio), com os campos que o carregador preencheria.
func _campanha(linhas: Array, mao: Array, extras: Dictionary = {}) -> Dictionary:
	var lv := fase(linhas, mao, extras)
	lv["id"] = str(extras.get("id", "t-01"))
	lv["chapter"] = 2
	lv["margin_cap"] = float(extras.get("margin_cap", 25.0))
	lv["tutorial"] = bool(extras.get("tutorial", false))
	lv["meta"] = {}
	lv["path"] = str(extras.get("path", CAMPANHA))
	if extras.has("lesson"):
		lv["lesson"] = extras["lesson"]
	return lv


## C1 / F1: Saci sozinho vence de (2,2); o Caramelo sozinho não vence.
func _f1(extras: Dictionary = {"par": 1, "lesson": "saci"}, mao: Array = ["saci", "caramelo"]) -> Dictionary:
	return _campanha([
		"......",
		".L....",
		"......",
		"...L..",
		"......",
		"......",
	], mao, extras)


## C2 / F2: rio (4,0),(5,0),(5,1); pedras (0,0) e (5,2); G no rio em (5,0).
func _f2(extras: Dictionary = {"par": 2, "lesson": "saci"}, terceiro := "L") -> Dictionary:
	var e: Dictionary = extras.duplicate()
	e["enemies"] = [{"type": "grileiro", "x": 5, "y": 0}]
	return _campanha([
		"#...~~",
		".L...~",
		".....#",
		"..." + terceiro + "..",
		"......",
		"......",
	], ["saci", "iara", "caramelo"], e)


func _validador() -> GDScript:
	return load(VALIDATOR)


func _tem_metodo(script: GDScript, nome: String) -> bool:
	return script != null and script.get_script_method_list().any(func(m): return m["name"] == nome)


## Tags de 10.1-10.4 + 10.7 + 10.8. Sem a função: devolve uma tag-sentinela (o teste falha).
func _tags(lv: Dictionary) -> Array:
	var v := _validador()
	if not _tem_metodo(v, "level_tags"):
		ok(false, "validate_levels.gd sem static func level_tags(lv: Dictionary) -> Array")
		return ["<sem level_tags>"]
	return Array(v.call("level_tags", lv))


## Só as tags de 10.7 e 10.8.
func _ctags(lv: Dictionary) -> Array:
	var v := _validador()
	if not _tem_metodo(v, "caramelo_tags"):
		ok(false, "validate_levels.gd sem static func caramelo_tags(lv: Dictionary) -> Array")
		return ["<sem caramelo_tags>"]
	return Array(v.call("caramelo_tags", lv))


func _tem_tag(tags: Array, tag: String, msg: String) -> void:
	ok(tags.has(tag), "%s: esperava a tag '%s', veio %s" % [msg, tag, str(tags)])


func _sem_tags_10_7(tags: Array, msg: String) -> void:
	for t in tags:
		for pre in TAGS_10_7:
			ok(not str(t).begins_with(pre), "%s: não esperava tag da 10.7, veio '%s'" % [msg, t])
	ok(not tags.any(func(t): return str(t).begins_with("<sem")), msg + ": função do validador existe")


func _carrega(id: String) -> Dictionary:
	var lv := LevelLoader.load_file(id)
	ok(not lv.has("error"), "%s carrega: %s" % [id, str(lv.get("error", ""))])
	return lv


func _sem_caramelo(mao: Array) -> Array:
	return mao.filter(func(t): return t != "caramelo")


func _eventos(r: Dictionary, kind: String) -> Array:
	return Array(r["events"]).filter(func(ev): return ev["kind"] == kind)


func _why(stars: int, par: int) -> String:
	var v: GDScript = load(GAME_SCRIPT)
	if not _tem_metodo(v, "result_why_text"):
		return "<game_screen.gd sem static func result_why_text(stars: int, par: int) -> String>"
	return str(v.call("result_why_text", stars, par))


func _escreve(nome: String, d: Dictionary) -> String:
	DirAccess.make_dir_recursive_absolute(TMP)
	var p := TMP.path_join(nome + ".json")
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(JSON.stringify(d))
	f.close()
	return p


func _limpa() -> void:
	for f in DirAccess.get_files_at(TMP):
		DirAccess.remove_absolute(TMP.path_join(f))
	DirAccess.remove_absolute(TMP)


func _json_f1(mao: Array, par: int, lesson: Variant) -> Dictionary:
	return {
		"id": "t01", "chapter": 2, "name": "Teste", "hint": "dica", "period": "dia",
		"map": ["......", "......", "......", "......", "......", "......"],
		"enemies": [{"type": "lenhador", "x": 1, "y": 1}, {"type": "lenhador", "x": 3, "y": 3}],
		"hand": mao, "par": par, "lesson": lesson,
	}


# ------------------------------------------------------------------ C1

func test_c1_caramelo_a_mais_valida_sem_tags() -> void:
	eq(_tags(_f1()), [], "F1: mão [saci, caramelo], par 1, lesson saci")


func test_c1_saci_sozinho_da_tres_estrelas() -> void:
	var lv := _f1()
	var r := resolver(lv, [g("saci", 2, 2)])
	eq(r["win"], true, "saci(2,2) vence")
	eq(Rules.stars(r["win"], 1, 1, int(lv["par"])), 3, "1 guardião = par → ★★★")
	var hits := _eventos(r, "hit")
	eq(hits.size(), 2, "dois hit do Saci")
	for h in hits:
		eq(str(h["source"]), "saci", "hit vem do Saci")
		eq(int(h["hp"]), 0, "lenhador cai")
	tem_evento(r, "defeat", 2)


func test_c1_caramelo_sem_precisar_da_duas_estrelas_e_late_no_vazio() -> void:
	var lv := _f1()
	var r := resolver(lv, [g("saci", 2, 2), g("caramelo", 5, 5, CIMA)])
	eq(r["win"], true, "saci + caramelo vence")
	eq(Rules.stars(r["win"], 1, 2, int(lv["par"])), 2, "used 2 > par 1 → ★★ (RULES 7.5)")
	var acts := _eventos(r, "act")
	var car: Array = acts.filter(func(ev): return ev["guardian"] == "caramelo")
	eq(car.size(), 1, "um act do Caramelo")
	if car.size() == 1:
		var cel: Array = car[0]["cells"]
		eq(cel, [Vector2i(5, 4), Vector2i(5, 3), Vector2i(5, 2), Vector2i(5, 1), Vector2i(5, 0)],
			"latido varre a coluna 5")
	var hits_car: Array = _eventos(r, "hit").filter(func(ev): return ev["source"] == "caramelo")
	eq(hits_car.size(), 0, "o latido não acerta ninguém")
	ok(str(acts[0]["guardian"]) == "caramelo", "o Caramelo age antes do Saci")


# ------------------------------------------------------------------ C2

func test_c2_caramelo_no_lugar_da_iara_tem_quatro_solucoes_e_sem_tags() -> void:
	var lv := _f2()
	var r1 := Rules.solve(lv, 1)
	eq(int(r1["par"]), 2, "par real 2")
	eq(int(r1["count"]), 4, "4 soluções de tamanho 2 (10.3)")
	var sem := lv.duplicate(true)
	sem["hand"] = ["saci", "iara"]
	eq(int(Rules.solve(sem, 1, 2)["par"]), 2, "10.7.3: vence sem o Caramelo")
	eq(_tags(lv), [], "F2 com lesson saci: sem tags")


func test_c2_caramelo_empurra_grileiro_para_fora_e_da_tres_estrelas() -> void:
	var lv := _f2()
	var r := resolver(lv, [g("caramelo", 3, 0, DIREITA), g("saci", 2, 2)])
	eq(r["win"], true, "caramelo(3,0)> saci(2,2) vence")
	eq(Rules.stars(r["win"], 1, 2, int(lv["par"])), 3, "used 2 = par → ★★★")
	var k := kinds(r)
	var i_hit := k.find("hit")
	ok(i_hit >= 0, "tem hit")
	if i_hit >= 0:
		var h: Dictionary = r["events"][i_hit]
		eq(int(h["dmg"]), 1, "latido dano 1")
		eq(int(h["hp"]), 1, "G fica com 1")
		eq(k.slice(i_hit, i_hit + 3), ["hit", "bump", "defeat"], "hit → bump (borda) → defeat")
	var bumps := _eventos(r, "bump")
	ok(bumps.size() == 1 and int(bumps[0]["hp"]) == 0, "Bateu leva o G a 0")
	sem_evento(r, "move")


func test_c2_os_tres_guardioes_dao_duas_estrelas() -> void:
	var lv := _f2()
	var r := resolver(lv, [g("caramelo", 3, 0, DIREITA), g("saci", 2, 2), g("iara", 5, 1)])
	eq(r["win"], true, "os 3 vencem")
	eq(Rules.stars(r["win"], 1, 3, int(lv["par"])), 2, "used 3 > par 2 → ★★")


# ------------------------------------------------------------------ C3

func test_c3_ancora_reprova_c2_08_com_caramelo() -> void:
	var lv := _carrega("c2-08")
	if lv.has("error"):
		return
	lv["hand"] = ["boto", "saci", "caramelo"]
	lv["lesson"] = "boto"
	var r := resolver(lv, [g("caramelo", 0, 2, DIREITA), g("saci", 4, 4)])
	eq(r["win"], true, "Caramelo + Saci vence sem o Boto")
	_tem_tag(_ctags(lv), "ANCORA SOBRA (boto)", "C3")


# ------------------------------------------------------------------ C4, C5, C6

func test_c4_caramelo_necessario_disfarcado_reprova() -> void:
	var lv := _campanha([
		"#....G",
		".L...~",
		".....#",
		"...L..",
		"......",
		"......",
	], ["saci", "iara", "caramelo"], {"par": 2, "lesson": "saci"})
	var tags := _tags(lv)
	_tem_tag(tags, "SEM VITORIA SEM CARAMELO", "C4")
	ok(not tags.has("ANCORA SOBRA (saci)"), "C4: âncora saci passa")


func test_c5_caramelo_que_baixa_o_par_reprova() -> void:
	var lv := _campanha([
		"....~.",
		".L..L.",
		"......",
		"......",
		"......",
		"......",
	], ["saci", "iara", "caramelo"], {"par": 2, "lesson": "saci"})
	eq(resolver(lv, [g("caramelo", 0, 1, DIREITA)])["win"], true, "caramelo(0,1)> vence sozinho")
	_tem_tag(_tags(lv), "PAR ERRADO (declarado 2, real 1)", "C5")


func test_c6_caramelo_a_mais_nao_afrouxa_o_limite_de_seis() -> void:
	var lv := _campanha([
		"....~~",
		".L...~",
		"......",
		"...L..",
		"......",
		"......",
	], ["saci", "iara", "caramelo"], {"par": 2, "lesson": "saci",
		"enemies": [{"type": "grileiro", "x": 5, "y": 0}]})
	_tem_tag(_tags(lv), "MUITAS SOLUCOES (8)", "C6")


# ------------------------------------------------------------------ C7

func test_c7_caramelo_poder_2_derruba_em_vez_de_empurrar() -> void:
	var lv := _f2()
	var pos := [g("caramelo", 3, 0, DIREITA), g("saci", 2, 2)]
	var poder := {"caramelo": 2}
	var r := Rules.resolve(lv, pos, poder)
	eq(r["win"], true, "vence com Caramelo Poder 2")
	var hits: Array = _eventos(r, "hit").filter(func(ev): return ev["source"] == "caramelo")
	ok(hits.size() == 1 and int(hits[0]["dmg"]) == 2 and int(hits[0]["hp"]) == 0, "latido dano 2 derruba o G")
	sem_evento(r, "move")
	sem_evento(r, "bump")
	eq(Rules.stars(r["win"], Econ.power_in_use(poder, pos), 2, 2), 1, "Caramelo evoluído posicionado → ★")


func test_c7_caramelo_evoluido_na_mao_nao_tira_estrela() -> void:
	var lv := _f2()
	var pos := [g("saci", 2, 2), g("iara", 4, 0)]
	var poder := {"caramelo": 2}
	var r := Rules.resolve(lv, pos, poder)
	eq(r["win"], true, "saci + iara vence")
	eq(Rules.stars(r["win"], Econ.power_in_use(poder, pos), 2, 2), 3, "Caramelo na mão não conta → ★★★")


func test_c7_fase_com_caramelo_a_mais_vence_com_caramelo_evoluido() -> void:
	var lv := _f2()
	for p in [2, 3]:
		ok(int(Rules.solve(lv, {"caramelo": p}, 99, 1)["count"]) > 0, "F2 vence com Caramelo Poder %d" % p)


# ------------------------------------------------------------------ C8

func test_c8_drone_ancora_iara_sobra() -> void:
	var lv := _f2({"par": 2, "lesson": "iara"}, "V")
	eq(resolver(lv, [g("caramelo", 3, 0, DIREITA), g("saci", 2, 2)])["win"], true,
		"Caramelo + Saci vence sem a Iara")
	_tem_tag(_tags(lv), "ANCORA SOBRA (iara)", "C8 lesson iara")


func test_c8_drone_ancora_saci_sem_tags() -> void:
	eq(_tags(_f2({"par": 2, "lesson": "saci"}, "V")), [], "C8 lesson saci")


# ------------------------------------------------------------------ C9

func test_c9_tutorial_solo_e_adiada_sem_tag() -> void:
	for id in ["c2-04", "c3-04"]:
		var lv := _carrega(id)
		if not lv.has("error"):
			eq(_ctags(lv), [], id + " sem tag da 10.7/10.8")


func test_c9_fase_fora_da_lista_sem_caramelo_reprova() -> void:
	var c215 := _carrega("c2-15")
	if not c215.has("error"):
		var lv := c215.duplicate(true)
		lv["id"] = "c2-99"
		lv["hand"] = _sem_caramelo(lv["hand"])
		lv.erase("lesson")
		_tem_tag(_ctags(lv), "SEM CARAMELO", "cópia da c2-15 como c2-99")
	var c208 := _carrega("c2-08")
	if not c208.has("error"):
		var lv2 := c208.duplicate(true)
		lv2["id"] = "x-01"
		_tem_tag(_ctags(lv2), "SEM CARAMELO", "tutorial em dupla fora da lista (x-01)")


func test_c9_adiada_com_caramelo_reprova() -> void:
	var lv := _carrega("c3-04")
	if lv.has("error"):
		return
	var mao: Array = lv["hand"]
	mao.append("caramelo")
	_tem_tag(_ctags(lv), "ADIADA COM CARAMELO", "c3-04 + caramelo")


func test_c9_sandbox_desafio_e_infinito_fora_da_10_7() -> void:
	var sb := _carrega("res://data/levels/sandbox/cobra_2.json")
	if not sb.has("error"):
		_sem_tags_10_7(_ctags(sb), "sandbox cobra_2 [cobra, galafuz]")
	var antes := LevelLoader.launch_override
	LevelLoader.launch_override = 0
	var dia := LevelLoader.load_daily("2027-01-01")
	LevelLoader.launch_override = antes
	ok(not dia.has("error"), "Desafio 2027-01-01 carrega")
	if not dia.has("error"):
		_sem_tags_10_7(_ctags(dia), "Desafio 2027-01-01 [mula, cobra, boitata]")
	var inf := LevelLoader.load_infinite(52)
	ok(not inf.has("error"), "Infinito 52 carrega")
	if not inf.has("error"):
		_sem_tags_10_7(_ctags(inf), "Infinito 52 [saci, boitata], par 1")


## Depende do level-designer: falha até c2-15 e c2-17 ganharem o Caramelo (hoje: SEM CARAMELO).
func test_c9_as_70_fases_sem_tag_da_10_7_e_10_8() -> void:
	var antes := LevelLoader.launch_override
	LevelLoader.launch_override = 0
	var fases := LevelLoader.load_game()
	LevelLoader.launch_override = antes
	eq(fases.size(), 70, "70 fases do jogo")
	var com_tag := []
	for lv in fases:
		var t := _ctags(lv)
		if not t.is_empty():
			com_tag.append("%s %s" % [lv["id"], str(t)])
		if t.has("<sem caramelo_tags>"):
			break
	eq(com_tag, [], "fases com tag da 10.7/10.8")


## Depende do level-designer: c2-15 e c2-17 com o Caramelo a mais (PROPOSTA §8, GA).
func test_c2_15_e_c2_17_tem_caramelo_a_mais_no_fim_com_lesson_cobra() -> void:
	for id in ["c2-15", "c2-17"]:
		var lv := _carrega(id)
		if lv.has("error"):
			continue
		var mao: Array = lv["hand"]
		eq(mao.size(), 4, id + ": mão 3 → 4")
		ok(not mao.is_empty() and mao[-1] == "caramelo", id + ": Caramelo no fim da mão (10.7.4), veio " + str(mao))
		eq(int(lv["par"]), 3, id + ": par continua 3")
		eq(str(lv.get("lesson", "")), "cobra", id + ": lesson cobra")


## Guarda (passa hoje): as adiadas seguem sem o Caramelo e os tutoriais solo com mão de 1.
func test_adiadas_sem_caramelo_e_tutoriais_solo_com_mao_de_um() -> void:
	for id in ADIADAS:
		var lv := _carrega(id)
		if not lv.has("error"):
			ok(not Array(lv["hand"]).has("caramelo"), id + " (adiada) sem Caramelo")
	for id in TUTORIAIS_SOLO:
		var lv := _carrega(id)
		if lv.has("error"):
			continue
		eq(bool(lv["tutorial"]), true, id + " é tutorial")
		eq(Array(lv["hand"]), [TUTORIAIS_SOLO[id]], id + " mão de 1, sem o Caramelo")


# ------------------------------------------------------------------ C10

func test_c10_folga_com_caramelo_reprova() -> void:
	var lv := _f1({"par": 1, "lesson": "saci"}, ["saci", "iara", "caramelo"])
	_tem_tag(_ctags(lv), "FOLGA (mão 3, par 1)", "mão [saci, iara, caramelo], par 1")


func test_c10_folga_sem_caramelo_reprova_duas_vezes() -> void:
	var lv := _f1({"par": 2}, ["saci", "iara", "batatao"])
	var t := _ctags(lv)
	_tem_tag(t, "SEM CARAMELO", "mão [saci, iara, batatao], par 2")
	_tem_tag(t, "FOLGA (mão 3, par 2)", "mão [saci, iara, batatao], par 2")


func test_c10_caramelo_a_mais_sem_lesson_reprova() -> void:
	_tem_tag(_ctags(_f1({"par": 1})), "FALTA LESSON", "F1 sem lesson")


func test_c10_carregador_recusa_lesson_invalido() -> void:
	var casos := [
		[["saci", "caramelo"], "cobra", "lesson fora da mão"],
		[["saci", "caramelo"], "caramelo", "lesson caramelo"],
		[["saci", "caramelo"], 3, "lesson número"],
	]
	for c in casos:
		var lv := LevelLoader.load_file(_escreve("x", _json_f1(c[0], 1, c[1])))
		_limpa()
		ok(lv.has("error"), "%s: deveria recusar" % c[2])
		if lv.has("error"):
			ok(str(lv["error"]).contains(LESSON_ERRO), "%s: mensagem '%s'" % [c[2], lv["error"]])


func test_c10_carregador_aceita_lesson_da_mao() -> void:
	for mao in [["saci"], ["saci", "caramelo"]]:
		var lv := LevelLoader.load_file(_escreve("x", _json_f1(mao, 1, "saci")))
		_limpa()
		ok(not lv.has("error"), "mão %s com lesson saci carrega: %s" % [str(mao), str(lv.get("error", ""))])
		if not lv.has("error"):
			eq(str(lv["lesson"]), "saci", "lesson preservado")
	var solo := _f1({"par": 1, "lesson": "saci"}, ["saci"])
	solo["path"] = "res://data/levels/sandbox/teste.json"  # fora da 10.7: só a 10.8
	eq(_ctags(solo), [], "mão = par: âncora sempre verdadeira")


# ------------------------------------------------------------------ C11

func test_c11_caramelo_no_fim_nao_muda_o_exemplo_da_c2_15() -> void:
	var c215 := _carrega("c2-15")
	if c215.has("error"):
		return
	var base := c215.duplicate(true)
	base["hand"] = _sem_caramelo(base["hand"])
	var com := base.duplicate(true)
	var mao: Array = com["hand"]
	mao.append("caramelo")
	var ex_base: Array = Rules.solve(base, 1, 99, 1)["example"]
	var ex_com: Array = Rules.solve(com, 1, 99, 1)["example"]
	ok(not ex_base.is_empty(), "c2-15 tem exemplo")
	eq(str(ex_com), str(ex_base), "mesmo exemplo com o Caramelo no fim")


# ------------------------------------------------------------------ C12

func test_c12_texto_da_tela_de_resultado() -> void:
	eq(_why(3, 2), "Solução pura e enxuta!", "★★★")
	eq(_why(2, 2), "Solução pura. Dá para vencer com 2 guardiões.", "★★ par 2")
	eq(_why(2, 1), "Solução pura. Dá para vencer com 1 guardião.", "★★ par 1 no singular")
	eq(_why(2, 3), "Solução pura. Dá para vencer com 3 guardiões.", "★★ par 3")

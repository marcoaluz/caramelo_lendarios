extends "res://tests/base_test.gd"
## Desafio do Dia (P18, docs/DESAFIO.md; perfil v2 em docs/PROGRESSAO.md §9).
## daily.gd é carregado em tempo de execução: enquanto não existir, cada teste falha sozinho.
## Nenhum teste lê ou grava arquivo de perfil (os perfis aqui ficam só na memória).

const DAILY_PATH := "res://scripts/daily/daily.gd"
const Calendar = preload("res://scripts/daily/calendar.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const ProfileScript = preload("res://scripts/progress/profile.gd")

const DATA_REF := "2027-01-04"
## Grade final de d2027-01-04 quando ninguém sobra.
const G := [
	"🟩🟦🟦⬛🟩🟩",
	"🟩🟩🟩🟩🟩🟩",
	"🟩⬛🟩⬛🟩🟩",
	"🟩🟩⬛🟩🟩🟩",
	"🟩🟩⬛🟩🟩🟩",
	"🟩🟩🟩🟩🟩🟩",
]
const RODAPE_X2 := "Combo x2 · jogue em caramelo.app"


## Script do desafio, ou null (e um erro registrado) se ainda não existe.
func daily():
	if not ResourceLoader.exists(DAILY_PATH):
		ok(false, "script %s não existe" % DAILY_PATH)
		return null
	return load(DAILY_PATH)


## Perfil novo com os campos v2 (daily, streak, best_streak, daily_last), ou null.
func perfil_v2():
	var p = ProfileScript.fresh("p01")
	for campo in ["daily", "streak", "best_streak", "daily_last"]:
		if not (campo in p):
			ok(false, "Profile sem o campo v2 '%s'" % campo)
			return null
	return p


## Solução de referência: Iara (1,0) + Lobisomem (0,4).
func sol_s() -> Array:
	return [g("iara", 1, 0, CIMA), g("lobisomem", 0, 4, CIMA)]


func ref(D) -> Dictionary:
	return D.level_for(DATA_REF)


func texto_s() -> String:
	var linhas := ["Caramelo #4  ★★★  2 guardiões", "🧜🐺"]
	linhas.append_array(G)
	linhas.append(RODAPE_X2)
	return "\n".join(linhas)


func datas(de: String, ate: String) -> Array:
	var out := []
	var d := de
	while d <= ate:
		out.append(d)
		d = Calendar.add_days(d, 1)
	return out


# --- Caso 1: mesma data, mesma fase -----------------------------------------------

func test_mesma_data_da_a_mesma_fase() -> void:
	var D = daily()
	if D == null:
		return
	var a: Dictionary = D.level_for(DATA_REF)
	var b: Dictionary = D.level_for(DATA_REF)
	ok(not a.has("error"), "sem erro: %s" % str(a.get("error", "")))
	eq(str(a), str(b), "duas chamadas, mesma fase")
	eq(a.get("id"), "d2027-01-04", "id")
	eq(a.get("n"), 4, "n")
	eq(a.get("weekday"), 1, "segunda-feira")
	eq(a.get("par"), 2, "par")
	eq(a.get("period"), "noite", "período")
	eq(a.get("hand"), ["curupira", "iara", "lobisomem"], "mão na ordem de ação")
	eq(a.get("daily"), true, "marcada como desafio")


func test_solucao_de_referencia_vence_com_os_eventos_esperados() -> void:
	var D = daily()
	if D == null:
		return
	var lv := ref(D)
	var r: Dictionary = Rules.resolve(lv, sol_s(), 1)
	eq(r["win"], true, "S vence")
	eq(r["combo"], 2, "combo 2")
	eq(kinds(r), ["act", "drown", "defeat", "act", "hit", "defeat"], "ordem dos eventos")
	var s: Dictionary = Rules.solve(lv, 1)
	eq(s["par"], 2, "par pelo solucionador")
	eq(s["count"], 3, "3 soluções com 2 guardiões (Lobisomem em (0,4), (0,5) ou (2,5))")


## Determinismo do GERADOR (tools/generate_daily.gd): refaz um dia barato (segunda
## 2027-02-15, meta.generator.try = 1) duas vezes, com o histórico dos 30 dias anteriores
## lido do arquivo (_load_year, como o próprio gerador faz), e compara com a entrada gravada.
const GEN_PATH := "res://tools/generate_daily.gd"
const DATA_GEN := "2027-02-15"


func test_gerador_refaz_o_dia_igual_ao_arquivo_e_igual_duas_vezes() -> void:
	ok(ResourceLoader.exists(GEN_PATH), "gerador existe")
	if not ResourceLoader.exists(GEN_PATH):
		return
	var gen = load(GEN_PATH).new()  # SceneTree sem _initialize: só os métodos
	var known := {}
	var loaded := {}
	gen._load_year(2027, known, loaded)
	ok(known.has(DATA_GEN), "%s está no arquivo" % DATA_GEN)
	if not known.has(DATA_GEN):
		gen.free()
		return
	var esperado: Dictionary = known[DATA_GEN]
	known.erase(DATA_GEN)  # o dia em si não entra no próprio histórico
	var st1 := {"tries": 0, "solver_max": 0, "reasons": {}, "stages": {}}
	var st2 := {"tries": 0, "solver_max": 0, "reasons": {}, "stages": {}}
	var a: Dictionary = gen._make_day(DATA_GEN, known, st1)
	var b: Dictionary = gen._make_day(DATA_GEN, known, st2)
	gen.free()
	ok(not a.is_empty(), "gerou a fase")
	if a.is_empty():
		return
	eq(JSON.stringify(a), JSON.stringify(b), "gerar duas vezes dá o mesmo resultado")
	eq(st1["tries"], st2["tries"], "mesma tentativa nas duas rodadas")
	var meta_a: Dictionary = a["meta"]
	var meta_e: Dictionary = esperado["meta"]
	eq(a["map"], esperado["map"], "mapa igual ao arquivo")
	eq(JSON.stringify(a["enemies"]), JSON.stringify(esperado["enemies"]), "invasores iguais ao arquivo")
	eq(a["hand"], esperado["hand"], "mão igual ao arquivo")
	eq(a["par"], esperado["par"], "par igual ao arquivo")
	eq(a["period"], esperado["period"], "período igual ao arquivo")
	eq(meta_a["hash"], meta_e["hash"], "hash igual ao arquivo")
	eq(meta_a["generator"], meta_e["generator"], "seed e tentativa iguais ao arquivo")
	eq(JSON.stringify(a), JSON.stringify(esperado), "registro inteiro igual à linha do arquivo")


# --- Caso 2: datas diferentes, fases diferentes -----------------------------------

func test_dias_seguidos_tem_fases_diferentes() -> void:
	var D = daily()
	if D == null:
		return
	var ids := {}
	var anterior: Dictionary = {}
	for d in datas("2027-01-01", "2027-03-31"):
		var lv: Dictionary = D.level_for(d)
		if lv.has("error"):
			ok(false, "%s: %s" % [d, lv["error"]])
			continue
		ids[lv["id"]] = true
		if not anterior.is_empty():
			var mao_a: Array = anterior["hand"].duplicate()
			var mao_b: Array = lv["hand"].duplicate()
			mao_a.sort()
			mao_b.sort()
			ok(anterior["map"] != lv["map"] or mao_a != mao_b, "%s igual ao dia anterior" % d)
		anterior = lv
	eq(ids.size(), 90, "90 ids distintos")
	var m4: Dictionary = D.level_for("2027-01-04").get("meta", {})
	var m5: Dictionary = D.level_for("2027-01-05").get("meta", {})
	eq(m4.get("hash"), "5e457717", "hash de 01-04")
	eq(m5.get("hash"), "16f6f41f", "hash de 01-05")


# --- Caso 3: todas passam no validador --------------------------------------------

func test_todos_os_dias_tem_par_exato_e_poucas_solucoes() -> void:
	var D = daily()
	if D == null:
		return
	for d in datas("2027-01-01", "2027-03-31"):
		var lv: Dictionary = D.level_for(d)
		if lv.has("error"):
			ok(false, "%s: %s" % [d, lv["error"]])
			continue
		var mao: Array = lv["hand"]
		var distintos := {}
		for t in mao:
			distintos[t] = true
		ok(mao.size() == 3 and distintos.size() == 3, "%s: mão de 3 distintos" % d)
		var s: Dictionary = Rules.solve(lv, 1)
		eq(s["par"], lv["par"], "%s: par do solucionador" % d)
		ok(int(s["count"]) >= 1 and int(s["count"]) <= 3, "%s: 1 a 3 soluções (veio %d)" % [d, s["count"]])
		var menos: Dictionary = Rules.solve(lv, 1, int(lv["par"]) - 1, 1)
		eq(menos["par"], -1, "%s: nada vence com par - 1" % d)


# --- Caso 4: fora do intervalo ----------------------------------------------------

func test_antes_do_primeiro_dia() -> void:
	var D = daily()
	if D == null:
		return
	eq(D.level_for("2026-12-31").get("error"), "O Desafio do Dia começa em 01/01/2027.", "antes da época")


func test_dia_ainda_nao_gerado() -> void:
	var D = daily()
	if D == null:
		return
	var a: Dictionary = D.level_for("2027-04-01")
	eq(a.get("error"), "Ainda não há desafio para 01/04/2027. Atualize o jogo.", "depois do último dia gerado")
	ok(str(a.get("detail", "")) != "", "detail com o erro do carregador")
	var b: Dictionary = D.level_for("2028-01-01")
	eq(b.get("error"), "Ainda não há desafio para 01/01/2028. Atualize o jogo.", "ano sem arquivo")
	ok(str(b.get("detail", "")) != "", "detail no ano sem arquivo")


func test_data_invalida() -> void:
	var D = daily()
	if D == null:
		return
	eq(D.level_for("2027-02-30").get("error"), "Data inválida.", "30 de fevereiro")
	eq(D.level_for("27-1-4").get("error"), "Data inválida.", "formato errado")


# --- Caso 5: Poder igualado ---------------------------------------------------------

func test_poder_igualado_ignora_o_perfil() -> void:
	var D = daily()
	if D == null:
		return
	eq(D.POWER, 1, "POWER = 1")
	# Perfil com tudo no máximo: o desafio não o lê (make_result não recebe perfil).
	var p = ProfileScript.fresh("p01")
	p.evolution = true
	for gid in p.guardians:
		p.guardians[gid]["unlocked"] = true
		p.guardians[gid]["level"] = 30
	var lv := ref(D)
	var res: Dictionary = D.make_result(lv, sol_s())
	eq(res.get("win"), true, "vence")
	eq(res.get("stars"), 3, "3 estrelas em Poder 1 com par guardiões")
	eq(res.get("events"), Rules.resolve(lv, sol_s(), 1)["events"], "mesmos eventos do Poder 1")
	eq(Rules.stars(true, 3, 2, 2), 1, "contraprova: Poder 3 daria 1 estrela")


func test_make_result_nao_altera_entradas_e_preenche_campos() -> void:
	var D = daily()
	if D == null:
		return
	var lv := ref(D)
	var antes_lv := str(lv)
	var pos := sol_s()
	var antes_pos := str(pos)
	var res: Dictionary = D.make_result(lv, pos)
	eq(str(lv), antes_lv, "level intacto")
	eq(str(pos), antes_pos, "placements intactos")
	eq(res.get("map"), lv["map"], "cópia do mapa")
	eq(res.get("placements"), pos, "cópia dos placements")
	eq(res.get("combo"), 2, "combo")
	eq(res.get("alive"), [], "ninguém sobra")


# --- Caso 6: texto exato de vitória 3 estrelas --------------------------------------

func test_texto_de_vitoria_tres_estrelas() -> void:
	var D = daily()
	if D == null:
		return
	var txt: String = D.share_text(D.make_result(ref(D), sol_s()), DATA_REF)
	eq(txt, texto_s(), "texto exato")
	eq(txt.split("\n").size(), 9, "9 linhas")
	ok(not txt.ends_with("\n"), "sem \\n no fim")


# --- Caso 7: texto de 2 estrelas ----------------------------------------------------

func test_texto_de_vitoria_duas_estrelas_com_curupira_primeiro() -> void:
	var D = daily()
	if D == null:
		return
	var pos := sol_s()
	pos.append(g("curupira", 4, 2, CIMA))
	var res: Dictionary = D.make_result(ref(D), pos)
	eq(res.get("stars"), 2, "3 guardiões com par 2 = 2 estrelas")
	var linhas: PackedStringArray = str(D.share_text(res, DATA_REF)).split("\n")
	eq(linhas.size(), 9, "9 linhas")
	if linhas.size() != 9:
		return
	eq(linhas[0], "Caramelo #4  ★★☆  3 guardiões", "linha 1")
	eq(linhas[1], "👣🧜🐺", "ordem de ação: Curupira (passivo) primeiro")
	for y in 6:
		eq(linhas[2 + y], G[y], "grade y=%d (pegadas não aparecem)" % y)
	eq(linhas[8], RODAPE_X2, "rodapé")


# --- Caso 8: texto de derrota -------------------------------------------------------

func test_texto_de_derrota_marca_invasor_vivo() -> void:
	var D = daily()
	if D == null:
		return
	var res: Dictionary = D.make_result(ref(D), [g("lobisomem", 0, 4, CIMA)])
	eq(res.get("win"), false, "derrota")
	eq(res.get("alive"), [Vector2i(2, 0)], "turista vivo no rio")
	var linhas := ["Caramelo #4  ☆☆☆  1 guardião", "🐺", "🟩🟦🟥⬛🟩🟩"]
	linhas.append_array(G.slice(1))
	linhas.append("Combo x1 · jogue em caramelo.app")
	eq(D.share_text(res, DATA_REF), "\n".join(linhas), "texto exato (singular, invasor vence o rio)")


# --- Caso 9: grade sintética --------------------------------------------------------

func test_grade_sintetica_prioridade_e_ordem_de_acao() -> void:
	var D = daily()
	if D == null:
		return
	var mapa := ["~~#.=="]
	for i in 5:
		mapa.append("......")
	var res := {
		"map": mapa,
		"placements": [g("saci", 0, 5, CIMA), g("caramelo", 3, 1, CIMA)],
		"win": false, "stars": 0, "combo": 0,
		"alive": [Vector2i(1, 0), Vector2i(4, 0)],
	}
	var txt: String = D.share_text(res, "2027-01-01")
	ok(not txt.ends_with("\n"), "sem \\n no fim")
	var linhas: PackedStringArray = txt.split("\n")
	eq(linhas.size(), 9, "9 linhas")
	if linhas.size() != 9:
		return
	eq(linhas[0], "Caramelo #1  ☆☆☆  2 guardiões", "linha 1")
	eq(linhas[1], "🐕🌀", "ordem de ação, não de posicionamento")
	eq(linhas[2], "🟦🟥⬛🟩🟥🟩", "y0: rio, vivo, pedra, mata, vivo na trilha, trilha")
	for y in range(1, 6):
		eq(linhas[2 + y], "🟩🟩🟩🟩🟩🟩", "y%d: guardiões não aparecem" % y)
	eq(linhas[8], "Combo x0 · jogue em caramelo.app", "rodapé")


func test_share_text_data_invalida_devolve_vazio() -> void:
	var D = daily()
	if D == null:
		return
	eq(D.share_text(D.make_result(ref(D), sol_s()), "2027-02-30"), "", "data inválida")


# --- Caso 10: número do desafio -----------------------------------------------------

func test_numero_do_desafio() -> void:
	var D = daily()
	if D == null:
		return
	eq(Calendar.challenge_number("2027-01-01"), 1, "01/01/2027")
	eq(Calendar.challenge_number("2027-01-04"), 4, "04/01/2027")
	eq(Calendar.challenge_number("2027-03-31"), 90, "31/03/2027")
	eq(Calendar.challenge_number("2027-12-31"), 365, "31/12/2027")
	eq(Calendar.challenge_number("2028-01-01"), 366, "01/01/2028")
	eq(Calendar.challenge_number("2028-12-31"), 731, "31/12/2028 (bissexto)")
	var txt: String = D.share_text(D.make_result(ref(D), sol_s()), "2027-03-31")
	ok(txt.begins_with("Caramelo #90  ★★★"), "número vem da data: " + txt.get_slice("\n", 0))


# --- Caso 11: sequência de dias seguidos --------------------------------------------

func test_sequencia_soma_dias_seguidos() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	eq(D.update_streak(p, "2027-01-04", true), {"counted": true, "streak": 1, "best": 1}, "dia 1")
	eq(D.update_streak(p, "2027-01-05", true), {"counted": true, "streak": 2, "best": 2}, "dia 2")
	eq(D.update_streak(p, "2027-01-06", true), {"counted": true, "streak": 3, "best": 3}, "dia 3")
	eq(p.daily_last, "2027-01-06", "daily_last")
	eq(p.best_streak, 3, "best_streak")
	eq(p.streak, 3, "streak")


# --- Caso 12: pulo zera -------------------------------------------------------------

func test_pulo_zera_a_sequencia() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	for d in ["2027-01-04", "2027-01-05", "2027-01-06"]:
		D.update_streak(p, d, true)
	eq(D.current_streak(p, "2027-01-06"), 3, "mesmo dia")
	eq(D.current_streak(p, "2027-01-07"), 3, "dia seguinte ainda mostra")
	eq(D.current_streak(p, "2027-01-08"), 0, "pulou um dia: mostra 0")
	eq(D.update_streak(p, "2027-01-08", true), {"counted": true, "streak": 1, "best": 3}, "vitória depois do pulo recomeça em 1")


# --- Caso 13: mesmo dia não conta duas vezes ---------------------------------------

func test_mesmo_dia_nao_conta_duas_vezes() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	eq(D.update_streak(p, "2027-01-04", true), {"counted": true, "streak": 1, "best": 1}, "primeira")
	eq(D.update_streak(p, "2027-01-04", true), {"counted": false, "streak": 1, "best": 1}, "mesmo dia de novo")
	eq(D.update_streak(p, "2027-01-04", false), {"counted": false, "streak": 1, "best": 1}, "derrota no mesmo dia não zera")
	eq(D.update_streak(p, "2027-01-03", true), {"counted": false, "streak": 1, "best": 1}, "dia anterior não conta")
	eq(p.daily_last, "2027-01-04", "daily_last não muda")


func test_update_streak_data_invalida_nao_conta() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	eq(D.update_streak(p, "2027-02-30", true).get("counted"), false, "data inválida")
	eq(p.streak, 0, "streak intacto")
	eq(p.daily_last, "", "daily_last intacto")


func test_uma_tentativa_por_dia_grava_entrada_e_moedas_uma_vez() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	var res: Dictionary = D.make_result(ref(D), sol_s())
	eq(D.record_attempt(p, DATA_REF, res),
		{"recorded": true, "coins": 30, "counted": true, "streak": 1, "best": 1,
			"fragments": {"iara": 3, "lobisomem": 3}, "unlocked": []}, "primeira tentativa")
	eq(p.guardians["iara"]["fragments"], 3, "PROGRESSAO §22.5: 3 fragmentos para a Iara")
	eq(p.guardians["lobisomem"]["fragments"], 3, "3 fragmentos para o Lobisomem")
	var entrada := {"won": true, "stars": 3, "combo": 2, "text": texto_s()}
	eq(p.daily.get(DATA_REF), entrada, "entrada do dia")
	eq(p.coins, 30, "30 moedas")
	eq(D.record_attempt(p, DATA_REF, res),
		{"recorded": false, "coins": 0, "counted": false, "streak": 1, "best": 1,
			"fragments": {}, "unlocked": []}, "segunda tentativa recusada")
	eq(p.guardians["iara"]["fragments"], 3, "fragmentos não mudam")
	eq(p.guardians["lobisomem"]["fragments"], 3, "fragmentos não mudam")
	eq(p.daily.get(DATA_REF), entrada, "entrada não muda")
	eq(p.coins, 30, "moedas não mudam")
	eq(p.daily.size(), 1, "uma entrada")


# --- Caso 14: derrota zera ----------------------------------------------------------

func test_derrota_zera_a_sequencia() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	eq(D.update_streak(p, "2027-01-04", true), {"counted": true, "streak": 1, "best": 1}, "01-04")
	eq(D.update_streak(p, "2027-01-05", true), {"counted": true, "streak": 2, "best": 2}, "01-05")
	eq(D.update_streak(p, "2027-01-06", false), {"counted": true, "streak": 0, "best": 2}, "01-06 derrota")
	eq(D.update_streak(p, "2027-01-07", true), {"counted": true, "streak": 1, "best": 2}, "01-07 recomeça")


# --- Caso 15: virada de ano e bissexto ----------------------------------------------

func test_virada_de_ano_conta_como_seguido() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	p.daily_last = "2027-12-31"
	p.streak = 10
	p.best_streak = 10
	eq(D.update_streak(p, "2028-01-01", true).get("streak"), 11, "31/12 -> 01/01")


func test_29_de_fevereiro_conta_como_seguido() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	p.daily_last = "2028-02-28"
	p.streak = 1
	p.best_streak = 1
	eq(D.update_streak(p, "2028-02-29", true).get("streak"), 2, "28/02 -> 29/02 (bissexto)")
	eq(D.update_streak(p, "2028-03-01", true).get("streak"), 3, "29/02 -> 01/03")


func test_ano_nao_bissexto_28_para_1_de_marco() -> void:
	var D = daily()
	if D == null:
		return
	var p = perfil_v2()
	if p == null:
		return
	p.daily_last = "2027-02-28"
	p.streak = 1
	p.best_streak = 1
	eq(D.update_streak(p, "2027-03-01", true).get("streak"), 2, "28/02 -> 01/03 (2027 não é bissexto)")


# --- Caso 16: segunda mais fácil que domingo ----------------------------------------

func _medias(D, dias: Array) -> Array:
	var par := 0.0
	var inv := 0.0
	for d in dias:
		var lv: Dictionary = D.level_for(d)
		if lv.has("error"):
			ok(false, "%s: %s" % [d, lv["error"]])
			continue
		par += float(lv["par"])
		var ens: Array = lv["enemies"]
		inv += float(ens.size())
	return [par / dias.size(), inv / dias.size()]


func test_segunda_mais_facil_que_domingo() -> void:
	var D = daily()
	if D == null:
		return
	var seg := ["2027-01-04", "2027-01-11", "2027-01-18", "2027-01-25",
		"2027-02-01", "2027-02-08", "2027-02-15", "2027-02-22"]
	var dom := ["2027-01-03", "2027-01-10", "2027-01-17", "2027-01-24",
		"2027-01-31", "2027-02-07", "2027-02-14", "2027-02-21"]
	for d in seg:
		eq(Calendar.weekday(d), 1, d + " é segunda")
	for d in dom:
		eq(Calendar.weekday(d), 7, d + " é domingo")
	var ms := _medias(D, seg)
	var md := _medias(D, dom)
	eq(ms, [2.0, 2.0], "segundas: par médio 2, 2 invasores")
	eq(md, [3.0, 5.0], "domingos: par médio 3, 5 invasores")
	ok(float(ms[0]) < float(md[0]), "par: segunda < domingo")
	ok(float(ms[1]) < float(md[1]), "invasores: segunda < domingo")


# --- Caso 18: emojis ----------------------------------------------------------------

func test_um_emoji_distinto_por_guardiao() -> void:
	var D = daily()
	if D == null:
		return
	var tab: Dictionary = D.GUARDIAN_EMOJI
	var chaves: Array = tab.keys()
	chaves.sort()
	var esperadas: Array = Econ.GUARDIAN_ORDER.duplicate()
	esperadas.sort()
	eq(chaves, esperadas, "12 chaves = GUARDIAN_ORDER")
	var vistos := {}
	for gid in tab:
		var e: String = tab[gid]
		eq(e.length(), 1, "%s: um code point" % gid)
		vistos[e] = true
	eq(vistos.size(), 12, "12 emojis distintos")
	var esperado := {
		"caramelo": "🐕", "saci": "🌀", "iara": "🧜", "curupira": "👣",
		"batatao": "🔥", "boitata": "🐉", "cobra": "🐍", "boto": "🐬",
		"galafuz": "✨", "mula": "🐴", "lobisomem": "🐺", "mae_de_ouro": "💰",
	}
	for gid in esperado:
		eq(tab.get(gid), esperado[gid], "emoji de " + gid)


func test_constantes_do_desafio() -> void:
	var D = daily()
	if D == null:
		return
	eq(D.COINS_PER_STAR, Econ.COINS_PER_STAR, "moedas por estrela")
	eq(D.SITE, "caramelo.app", "site")

extends "res://tests/base_test.gd"
## Economia do meta-jogo (P17, docs/PROGRESSAO.md §1-5, §8, §10 e RULES 3.3/7).
## O script é carregado em tempo de execução: enquanto não existir, cada teste falha
## sozinho (em vez de derrubar o arquivo inteiro).

const ECONOMY_PATH := "res://scripts/progress/economy.gd"
const Guardians = preload("res://scripts/data/guardians.gd")
const Loader = preload("res://scripts/level_loader.gd")


## Script da economia, ou null (e um erro registrado) se ainda não existe.
func econ():
	if not ResourceLoader.exists(ECONOMY_PATH):
		ok(false, "script %s não existe" % ECONOMY_PATH)
		return null
	return load(ECONOMY_PATH)


func resultado(extra: Dictionary) -> Dictionary:
	var r := {
		"id": "p01", "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": ["caramelo"], "gold": 0, "best_gold": 0,
	}
	r.merge(extra, true)
	return r


# --- Caso 1: nível -> Poder -------------------------------------------------

func test_poder_por_nivel_faixas() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.power_for_level(1), 1, "Nv1 = Poder 1")
	eq(E.power_for_level(9), 1, "Nv9 = Poder 1")
	eq(E.power_for_level(10), 2, "Nv10 = Poder 2")
	eq(E.power_for_level(19), 2, "Nv19 = Poder 2")
	eq(E.power_for_level(20), 3, "Nv20 = Poder 3")
	eq(E.power_for_level(30), 3, "Nv30 = Poder 3")


func test_poder_por_nivel_satura_fora_da_faixa() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.power_for_level(0), 1, "Nv0 satura em Poder 1")
	eq(E.power_for_level(-5), 1, "nível negativo satura em Poder 1")
	eq(E.power_for_level(31), 3, "Nv31 satura em Poder 3")


# --- Caso 2: custo ------------------------------------------------------------

func test_custo_de_nivel_e_25_vezes_n() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.level_cost(1), 25, "Nv1 -> 2")
	eq(E.level_cost(2), 50, "Nv2 -> 3")
	eq(E.level_cost(9), 225, "Nv9 -> 10")
	eq(E.level_cost(29), 725, "Nv29 -> 30")


func test_custo_de_nivel_fora_da_faixa_e_menos_um() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.level_cost(30), -1, "Nv30 não evolui")
	eq(E.level_cost(0), -1, "Nv0 não evolui")
	eq(E.level_cost(31), -1, "Nv31 não evolui")


func test_custo_de_nivel_estritamente_crescente() -> void:
	var E = econ()
	if E == null:
		return
	for n in range(1, 29):
		ok(int(E.level_cost(n + 1)) > int(E.level_cost(n)), "custo cresce de Nv%d para Nv%d" % [n, n + 1])


func test_custo_total_ate_poder_2_3_e_maximo() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.total_cost(1, 10), 1125, "Nv1 -> Nv10 (Poder 2)")
	eq(E.total_cost(1, 20), 4750, "Nv1 -> Nv20 (Poder 3)")
	eq(E.total_cost(1, 30), 10875, "Nv1 -> Nv30")
	eq(E.total_cost(1, 31), -1, "passar do Nv30 tem termo -1")


# --- Casos 3-8: recompensas ---------------------------------------------------

func test_primeira_vitoria_3_estrelas_paga_30_e_3_fragmentos_por_tipo() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"used": ["caramelo", "saci", "caramelo"]}))
	eq(r, {"coins": 30, "fragments": {"caramelo": 3, "saci": 3}, "best_stars": 3, "best_gold": 0},
		"30 moedas e 3 fragmentos para cada tipo distinto")
	var frag: Dictionary = r.get("fragments", {})
	eq(frag.keys(), ["caramelo", "saci"], "chaves de fragmentos em ordem alfabética")


func test_fragmentos_em_ordem_alfabetica() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"used": ["saci", "iara", "caramelo"]}))
	var frag: Dictionary = r.get("fragments", {})
	eq(frag.keys(), ["caramelo", "iara", "saci"], "ordem alfabética, não a do posicionamento")


func test_melhorar_de_1_para_3_estrelas_paga_so_as_novas() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"stars": 3, "best_stars": 1, "used": ["caramelo", "saci"]}))
	eq(r.get("coins"), 20, "2 estrelas novas = 20 moedas")
	eq(r.get("fragments"), {"caramelo": 2, "saci": 2}, "2 fragmentos por tipo")
	eq(r.get("best_stars"), 3, "recorde sobe para 3")


func test_resultado_pior_que_o_recorde_nao_paga() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"stars": 2, "best_stars": 3}))
	eq(r.get("coins"), 0, "sem estrela nova, sem moeda")
	eq(r.get("fragments"), {}, "sem chave com 0 fragmentos")
	eq(r.get("best_stars"), 3, "recorde mantido")


func test_derrota_nao_paga_nada() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"win": false, "stars": 0, "best_stars": 2, "gold": 1, "best_gold": 1}))
	eq(r, {"coins": 0, "fragments": {}, "best_stars": 2, "best_gold": 1}, "derrota: tudo zero, recordes da entrada")


func test_modo_teste_nao_paga_nada_e_mantem_recordes() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"mode": "teste", "stars": 3, "best_stars": 1, "gold": 2, "best_gold": 0}))
	eq(r, {"coins": 0, "fragments": {}, "best_stars": 1, "best_gold": 0}, "modo teste: tudo zero, recordes intactos")


func test_ouro_novo_paga_5_por_gold_sem_fragmento() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"stars": 3, "best_stars": 3, "gold": 2, "best_gold": 1, "used": ["mae_de_ouro"]}))
	eq(r, {"coins": 5, "fragments": {}, "best_stars": 3, "best_gold": 2}, "1 gold novo = 5 moedas, sem fragmento")


func test_primeira_vitoria_1_estrela_com_2_gold() -> void:
	var E = econ()
	if E == null:
		return
	var r: Dictionary = E.rewards_for(resultado({"stars": 1, "best_stars": 0, "gold": 2, "best_gold": 0, "used": ["mae_de_ouro"]}))
	eq(r.get("coins"), 20, "10 da estrela + 2 x 5 do ouro")
	eq(r.get("best_gold"), 2, "recorde de ouro = 2")
	eq(r.get("fragments"), {"mae_de_ouro": 1}, "1 fragmento pela estrela nova")


func test_recompensa_nao_altera_a_entrada_e_e_deterministica() -> void:
	var E = econ()
	if E == null:
		return
	var entrada := resultado({"used": ["saci", "caramelo"], "gold": 1})
	var copia := entrada.duplicate(true)
	var a: Dictionary = E.rewards_for(entrada)
	var b: Dictionary = E.rewards_for(entrada)
	eq(entrada, copia, "entrada intacta")
	eq(a, b, "duas chamadas, mesmo resultado")


# --- Caso 9: desbloqueio por capítulo ----------------------------------------

func test_desbloqueios_por_capitulo() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.unlocks_after(0), ["saci", "iara"], "Treino")
	eq(E.unlocks_after(1), ["saci", "batatao", "boitata"], "A Mata (o Curupira é pago, PROGRESSAO §15)")
	eq(E.unlocks_after(2), ["iara", "cobra", "boto", "galafuz"], "O Rio")
	eq(E.unlocks_after(3), ["mula", "lobisomem", "mae_de_ouro"], "O Interior")
	eq(E.unlocks_after(4), [], "capítulo inexistente")
	eq(E.unlocks_after(-1), [], "índice negativo")


func test_caramelo_mais_desbloqueios_e_convidados_sao_os_16_guardioes() -> void:
	var E = econ()
	if E == null:
		return
	var todos := ["caramelo"]
	for c in [1, 2, 3]:  # o caminho principal, sem repetir entre capítulos (PROGRESSAO §5.2)
		var lista: Array = E.unlocks_after(c)
		todos.append_array(lista)
	for gid in E.unlocks_after(0):  # o Treino só adianta
		ok(todos.has(gid), "%s do Treino também vem pelo caminho principal" % gid)
	var pagos: Variant = E.get("PAID_GUARDIANS")
	if pagos is Array:
		todos.append_array(pagos)
	else:
		ok(false, "falta Economy.PAID_GUARDIANS")
	todos.append_array(["et_varginha", "caipora", "boi_bumba"])  # convidados: fragmentos das fases deles ou passe (PROGRESSAO §27)
	todos.sort()
	var esperado: Array = Guardians.GUARDIANS.keys()
	esperado.sort()
	eq(todos, esperado, "Caramelo + capítulos 1..3 + pagos + convidados = as 16 chaves de GUARDIANS")


func test_desbloqueios_devolve_copia() -> void:
	var E = econ()
	if E == null:
		return
	var a: Array = E.unlocks_after(0)
	a.append("caramelo")
	eq(E.unlocks_after(0), ["saci", "iara"], "mexer no retorno não muda a tabela")


# --- Caso 16: Poder por guardião em Rules.resolve (RULES 3.3) -----------------

func _fase_poder_por_guardiao() -> Dictionary:
	return fase([
		"......",
		"......",
		"..R...",
		"......",
		"....G.",
		"......",
	], ["caramelo", "saci"])


func _hits_de(r: Dictionary, fonte: String) -> Array:
	var out := []
	for ev in r["events"]:
		if ev["kind"] == "hit" and ev.get("source", "") == fonte:
			out.append(ev)
	return out


func test_poder_do_caramelo_nao_muda_o_dano_do_saci() -> void:
	var lv := _fase_poder_por_guardiao()
	var pos := [g("caramelo", 0, 2, DIREITA), g("saci", 3, 3)]
	var r := Rules.resolve(lv, pos, {"caramelo": 2, "saci": 1})
	var hc := _hits_de(r, "caramelo")
	eq(hc.size(), 1, "Caramelo acerta só o Trator")
	if hc.size() == 1:
		eq(int(hc[0]["dmg"]), 2, "Caramelo em Poder 2 dá 2")
		eq(int(hc[0]["hp"]), 1, "Trator fica com 1 de vida depois do latido")
	tem_evento(r, "firm")
	var hs := _hits_de(r, "saci")
	ok(hs.size() >= 1, "Saci acerta alguém")
	for ev in hs:
		eq(int(ev["dmg"]), 1, "Saci em Poder 1 dá 1")
	eq(vida(r, 2, 2), -1, "Trator derrotado pelo Saci")
	eq(vida(r, 4, 4), 1, "Grileiro fica com 1")
	eq(r["win"], false, "Grileiro sobrevive: derrota")


func test_guardiao_ausente_no_dicionario_tem_poder_1() -> void:
	var lv := _fase_poder_por_guardiao()
	var pos := [g("caramelo", 0, 2, DIREITA), g("saci", 3, 3)]
	var r := Rules.resolve(lv, pos, {"saci": 2})
	var hc := _hits_de(r, "caramelo")
	eq(hc.size(), 1, "Caramelo acerta só o Trator")
	if hc.size() == 1:
		eq(int(hc[0]["dmg"]), 1, "Caramelo ausente do dicionário = Poder 1")
	var hs := _hits_de(r, "saci")
	ok(hs.size() >= 1, "Saci acerta alguém")
	for ev in hs:
		eq(int(ev["dmg"]), 2, "Saci em Poder 2 dá 2")
	eq(vida(r, 2, 2), -1, "Trator derrotado")
	eq(vida(r, 4, 4), -1, "Grileiro derrotado")
	eq(r["win"], true, "vitória")


func test_poder_numero_1_vale_para_todos() -> void:
	var lv := _fase_poder_por_guardiao()
	var r := Rules.resolve(lv, [g("caramelo", 0, 2, DIREITA), g("saci", 3, 3)], 1)
	eq(vida(r, 2, 2), 1, "Trator 3 - 1 - 1 = 1")
	eq(vida(r, 4, 4), 1, "Grileiro 2 - 1 = 1")
	eq(r["win"], false, "derrota em Poder 1")


# --- Caso 17: estrelas contam só os posicionados (RULES 7) --------------------

func test_poder_em_uso_so_dos_posicionados() -> void:
	var E = econ()
	if E == null:
		return
	var pw := {"caramelo": 2, "saci": 1, "iara": 3}
	eq(E.power_in_use(pw, [g("saci", 1, 1)]), {"saci": 1}, "só a chave do Saci, que foi posicionado")


func test_poder_em_uso_com_numero_devolve_o_numero() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.power_in_use(2, [g("saci", 1, 1)]), 2, "número passa direto")
	eq(E.power_in_use(1, []), 1, "número passa direto, mesmo sem posicionamento")


func test_evoluido_nao_usado_nao_tira_estrela() -> void:
	var E = econ()
	if E == null:
		return
	var pw: Variant = E.power_in_use({"caramelo": 2, "saci": 1}, [g("saci", 1, 1)])
	eq(Rules.stars(true, pw, 1, 2), 3, "Caramelo evoluído na mão, fora do tabuleiro: 3 estrelas")


func test_evoluido_posicionado_vale_1_estrela() -> void:
	eq(Rules.stars(true, {"caramelo": 2, "saci": 1}, 2, 2), 1, "guardião posicionado em Poder 2: no máximo 1 estrela")


# --- Caso 20: jogador sem gastar, simulação sintética -------------------------

func _entradas_falsas(n: int) -> Array:
	var out := []
	for i in n:
		out.append({
			"id": "f%02d" % (i + 1), "book": 0, "last_of_book": false,
			"hand": ["caramelo"], "par": 1, "example": [g("caramelo", 0, 0)], "gold": 0,
		})
	return out


func _nivel_caramelo(linha: Dictionary) -> int:
	var lv: Dictionary = linha.get("levels", {})
	return int(lv.get("caramelo", -1))


func test_sem_gastar_sintetico_caramelo_sobe_na_ordem_certa() -> void:
	var E = econ()
	if E == null:
		return
	var linhas: Array = E.simulate_free_player(_entradas_falsas(40))
	eq(linhas.size(), 40, "uma linha por fase")
	if linhas.size() != 40:
		return
	eq(_nivel_caramelo(linhas[0]), 1, "fase 1 começa no Nv1")
	eq(int(linhas[0]["coins"]), 0, "fase 1 começa sem moedas")
	eq(_nivel_caramelo(linhas[1]), 2, "fase 2: Nv2")
	eq(int(linhas[1]["coins"]), 5, "30 - 25 = 5 moedas na fase 2")
	eq(_nivel_caramelo(linhas[2]), 2, "fase 3: ainda Nv2")
	eq(_nivel_caramelo(linhas[3]), 3, "fase 4: Nv3")
	eq(_nivel_caramelo(linhas[37]), 9, "fase 38: Nv9")
	eq(int(linhas[37]["min_power"]), 1, "fase 38: Poder 1")
	eq(_nivel_caramelo(linhas[38]), 10, "fase 39: Nv10")
	eq(int(linhas[38]["min_power"]), 2, "fase 39: Poder 2")
	var pw: Dictionary = linhas[38]["power"]
	eq(pw, {"caramelo": 2}, "power só com os tipos da mão")


func test_sem_gastar_sintetico_tres_estrelas_em_todas() -> void:
	var E = econ()
	if E == null:
		return
	var linhas: Array = E.simulate_free_player(_entradas_falsas(40))
	for l in linhas:
		eq(int(l["stars"]), 3, "exemplo do tamanho do par = 3 estrelas em " + str(l["id"]))
		eq(l["three_stars"], true, "three_stars em " + str(l["id"]))


func test_sem_gastar_exemplo_vazio_sem_estrela_e_sem_recompensa() -> void:
	var E = econ()
	if E == null:
		return
	var ents := _entradas_falsas(3)
	ents[0]["example"] = []
	var linhas: Array = E.simulate_free_player(ents)
	eq(int(linhas[0]["stars"]), 0, "exemplo vazio: 0 estrelas")
	eq(linhas[0]["three_stars"], false, "exemplo vazio: sem 3 estrelas")
	eq(int(linhas[1]["coins"]), 0, "nada ganho na fase sem exemplo")
	eq(_nivel_caramelo(linhas[1]), 1, "Caramelo continua Nv1")


func test_sem_gastar_e_deterministico_e_nao_altera_entrada() -> void:
	var E = econ()
	if E == null:
		return
	var ents := _entradas_falsas(40)
	var copia := ents.duplicate(true)
	var a: Array = E.simulate_free_player(ents)
	var b: Array = E.simulate_free_player(ents)
	eq(a, b, "duas execuções = saída idêntica")
	eq(ents, copia, "entrada intacta")


func test_sem_gastar_guardiao_bloqueado_fica_em_poder_1() -> void:
	# Base da reprovação RULES 10.6: fase com recommended_power 2 e mão ["saci"]
	# tem min_power 1 para quem não gasta, logo reprova.
	var E = econ()
	if E == null:
		return
	var ents := [{
		"id": "falsa", "book": 0, "last_of_book": false,
		"hand": ["saci"], "par": 1, "example": [g("saci", 0, 0)], "gold": 0,
	}]
	var linhas: Array = E.simulate_free_player(ents)
	eq(linhas[0]["power"], {"saci": 1}, "Saci bloqueado = emprestado em Poder 1")
	eq(int(linhas[0]["min_power"]), 1, "min_power 1 < recomendado 2")
	ok(2 > int(linhas[0]["min_power"]), "recomendado 2 ficaria acima de quem não gasta")


func test_sem_gastar_desbloqueio_ao_fechar_capitulo() -> void:
	var E = econ()
	if E == null:
		return
	var ents := _entradas_falsas(3)
	ents[1]["last_of_book"] = true
	var linhas: Array = E.simulate_free_player(ents)
	var antes: Array = linhas[1]["unlocked"]
	var depois: Array = linhas[2]["unlocked"]
	ok(not antes.has("saci"), "Saci bloqueado antes de fechar o Treino")
	ok(depois.has("saci") and depois.has("iara"), "Saci e Iara desbloqueados depois")


# --- gold_count (PROGRESSAO §10) ------------------------------------------------

func test_gold_count_conta_so_eventos_gold() -> void:
	var E = econ()
	if E == null:
		return
	var evs := [
		{"kind": "hit"}, {"kind": "gold"}, {"kind": "defeat"}, {"kind": "gold"}, {"kind": "golden"},
	]
	eq(E.gold_count(evs), 2, "dois eventos gold")
	eq(E.gold_count([]), 0, "lista vazia = 0")


func test_gold_count_numa_resolucao_real_sem_mae_de_ouro() -> void:
	var E = econ()
	if E == null:
		return
	var lv := _fase_poder_por_guardiao()
	var r := Rules.resolve(lv, [g("caramelo", 0, 2, DIREITA), g("saci", 3, 3)], 1)
	eq(E.gold_count(r["events"]), 0, "sem Mãe-de-Ouro não há gold")


# --- Ordem fixa dos guardiões (PROGRESSAO §5.4) ----------------------------------

func test_ordem_fixa_dos_guardioes() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.GUARDIAN_ORDER, [
		"caramelo", "saci", "iara", "curupira", "batatao", "boitata",
		"cobra", "boto", "galafuz", "mula", "lobisomem", "mae_de_ouro",
	], "Caramelo e depois as linhas da tabela de desbloqueio")


# --- Tipos das linhas da simulação (PROGRESSAO §10) -------------------------------

func test_sem_gastar_tipos_das_linhas() -> void:
	var E = econ()
	if E == null:
		return
	var linhas: Array = E.simulate_free_player(_entradas_falsas(2))
	var l: Dictionary = linhas[1]
	eq(typeof(l.get("id")), TYPE_STRING, "id String")
	eq(typeof(l.get("coins")), TYPE_INT, "coins int")
	eq(typeof(l.get("levels")), TYPE_DICTIONARY, "levels Dictionary")
	eq(typeof(l.get("power")), TYPE_DICTIONARY, "power Dictionary")
	eq(typeof(l.get("min_power")), TYPE_INT, "min_power int")
	eq(typeof(l.get("unlocked")), TYPE_ARRAY, "unlocked Array")
	eq(typeof(l.get("stars")), TYPE_INT, "stars int")
	eq(typeof(l.get("three_stars")), TYPE_BOOL, "three_stars bool")
	var lv: Dictionary = l.get("levels", {})
	eq(lv.size(), 12, "levels com os 12 guardiões")
	eq(l.get("unlocked"), ["caramelo"], "só o Caramelo desbloqueado")


func test_sem_gastar_mao_vazia_tem_min_power_1() -> void:
	var E = econ()
	if E == null:
		return
	var ents := [{
		"id": "vazia", "book": 0, "last_of_book": false,
		"hand": [], "par": 1, "example": [], "gold": 0,
	}]
	var linhas: Array = E.simulate_free_player(ents)
	eq(linhas[0]["power"], {}, "power vazio")
	eq(linhas[0]["min_power"], 1, "mão vazia = min_power 1")


# --- Reprovação do jogador sem gastar (PROGRESSAO §11.4, RULES 10.6) ---------------

func _linha(id: String, three: bool, min_power: int) -> Dictionary:
	return {
		"id": id, "coins": 0, "levels": {}, "power": {}, "min_power": min_power,
		"unlocked": ["caramelo"], "stars": 3 if three else 0, "three_stars": three,
	}


func test_falhas_sem_gastar_nada_a_reprovar() -> void:
	var E = econ()
	if E == null:
		return
	var rows := [_linha("a", true, 1), _linha("b", true, 2)]
	eq(E.free_player_failures(rows, {"a": 1, "b": 2}), [], "nada a reprovar")
	eq(E.free_player_failures([], {}), [], "sem linhas")


func test_falhas_sem_gastar_id_ausente_vale_1() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.free_player_failures([_linha("a", true, 1)], {}), [], "recomendado ausente = 1, não reprova")


func test_falhas_sem_gastar_sem_3_estrelas() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.free_player_failures([_linha("a", false, 1)], {"a": 1}),
		[{"id": "a", "tag": "SEM 3 ESTRELAS NO PODER 1"}], "three_stars false reprova")


func test_falhas_sem_gastar_poder_acima() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.free_player_failures([_linha("a", true, 2)], {"a": 3}),
		[{"id": "a", "tag": "PODER ACIMA DE QUEM NAO GASTA (recomendado 3, sem gastar 2)"}],
		"recomendado 3 > min_power 2")


func test_falhas_sem_gastar_duas_na_mesma_fase_e_ordem_das_linhas() -> void:
	var E = econ()
	if E == null:
		return
	var rows := [_linha("b", false, 1), _linha("ok", true, 1), _linha("a", true, 1)]
	var esperado := [
		{"id": "b", "tag": "SEM 3 ESTRELAS NO PODER 1"},
		{"id": "b", "tag": "PODER ACIMA DE QUEM NAO GASTA (recomendado 2, sem gastar 1)"},
		{"id": "a", "tag": "PODER ACIMA DE QUEM NAO GASTA (recomendado 2, sem gastar 1)"},
	]
	eq(E.free_player_failures(rows, {"b": 2, "a": 2}), esperado, "até 2 por fase, na ordem de rows")


func test_falhas_sem_gastar_fase_falsa_com_saci_reprova() -> void:
	var E = econ()
	if E == null:
		return
	var ents := [{
		"id": "falsa", "book": 0, "last_of_book": false,
		"hand": ["saci"], "par": 1, "example": [g("saci", 0, 0)], "gold": 0,
	}]
	var rows: Array = E.simulate_free_player(ents)
	eq(E.free_player_failures(rows, {"falsa": 2}),
		[{"id": "falsa", "tag": "PODER ACIMA DE QUEM NAO GASTA (recomendado 2, sem gastar 1)"}],
		"Saci emprestado em Poder 1 não alcança o recomendado 2")


# --- Caso 21: jogador sem gastar com as 70 fases do jogo (~2 s) --------------------

func test_sem_gastar_70_fases_reais() -> void:
	var E = econ()
	if E == null:
		return
	var levels := Loader.load_game()
	var ents := []
	var recomendado := {}
	for i in levels.size():
		var lv: Dictionary = levels[i]
		var sol := Rules.solve(lv, 1)
		var ex: Array = sol["example"]
		recomendado[lv["id"]] = 1 if int(sol["par"]) != -1 else 0
		var gold := 0
		if not ex.is_empty():
			gold = int(E.gold_count(Rules.resolve(lv, ex, 1)["events"]))
		var last := i == levels.size() - 1 or int(levels[i + 1]["book"]) != int(lv["book"])
		ents.append({
			"id": lv["id"], "book": int(lv["book"]), "last_of_book": last,
			"hand": lv["hand"], "par": int(lv["par"]), "example": ex, "gold": gold,
		})
	var linhas: Array = E.simulate_free_player(ents)
	eq(linhas.size(), levels.size(), "uma linha por fase")
	var por_id := {}
	var tres := 0
	for l in linhas:
		por_id[l["id"]] = l
		if l["three_stars"]:
			tres += 1
		eq(recomendado.get(l["id"], 0), 1, "recommended_power (nova definição) = 1 em " + str(l["id"]))
	eq(tres, levels.size(), "3 estrelas em todas as fases")
	eq(E.free_player_failures(linhas, recomendado), [], "0 reprovas nas 70 fases")
	var esperado := {
		"p01": 1, "p02": 2, "p04": 3, "p06": 4, "p10": 5, "c1-15": 8,
		"c2-08": 9, "c2-09": 10, "c3-20": 13,
	}
	for id in esperado:
		if por_id.has(id):
			eq(_nivel_caramelo(por_id[id]), int(esperado[id]), "nível do Caramelo em " + id)
		else:
			ok(false, "linha da fase %s ausente" % id)
	if por_id.has("c2-08") and por_id.has("c2-09"):
		eq(E.power_for_level(_nivel_caramelo(por_id["c2-08"])), 1, "Caramelo Poder 1 em c2-08")
		eq(E.power_for_level(_nivel_caramelo(por_id["c2-09"])), 2, "Caramelo Poder 2 a partir de c2-09")


# --- Poder que facilita acima de quem não gasta (PROGRESSAO §11.6, só informa) -------

func test_boost_acima_de_quem_nao_gasta_ids_na_ordem_das_linhas() -> void:
	var E = econ()
	if E == null:
		return
	var rows := [_linha("b", true, 1), _linha("a", true, 1), _linha("c", true, 2), _linha("d", true, 2)]
	eq(E.boost_above_free(rows, {"a": 2, "b": 3, "c": 2, "d": 3}), ["b", "a", "d"],
		"boost > min_power, na ordem de rows (igual não entra)")


func test_boost_acima_id_ausente_vale_1_e_vazio() -> void:
	var E = econ()
	if E == null:
		return
	eq(E.boost_above_free([_linha("a", true, 1)], {}), [], "boost ausente = 1, não entra")
	eq(E.boost_above_free([], {"a": 3}), [], "sem linhas")


func test_boost_acima_nao_altera_entrada() -> void:
	var E = econ()
	if E == null:
		return
	var rows := [_linha("a", true, 1)]
	var boost := {"a": 2}
	var c1 := rows.duplicate(true)
	var c2 := boost.duplicate(true)
	eq(E.boost_above_free(rows, boost), ["a"], "Poder 2 facilita acima do Poder 1")
	eq(rows, c1, "rows intacto")
	eq(boost, c2, "boost intacto")

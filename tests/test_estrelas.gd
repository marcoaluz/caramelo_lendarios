extends "res://tests/base_test.gd"
## Estrelas do guardião (P46b): docs/PROGRESSAO.md §22 e docs/CARTOES.md §6.
## Escrito antes do código (TDD): a API nova é acessada por get/call/has_method, nunca direto,
## para o arquivo carregar mesmo sem a implementação.
##
## Interface esperada
##   Economy: const STAR_COSTS · static card_tier(stars) -> String · static tier_name(stars) -> String
##            static star_cost(stars) -> int · static fragments_for(used: Array, amount: int) -> Dictionary
##   Profile: raise_star(gid: String) -> String
##   Daily:   const DAILY_FRAGMENTS_PER_STAR = 1 · record_attempt devolve também "fragments" e "unlocked"
##   Infinite: const FRAGMENTS_PER_WIN = 1 · record_win(profile, n, stars, used: Array = [])
##            devolve também "fragments" e "unlocked"
##   Tela Guardiões: label "<S>★ <Categoria>"; dono tem um SEGUNDO botão (depois do Evoluir).

const PROFILE_PATH := "res://scripts/progress/profile.gd"
const ECON_PATH := "res://scripts/progress/economy.gd"
const DAILY_PATH := "res://scripts/daily/daily.gd"
const INF_PATH := "res://scripts/infinite/infinite.gd"
const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")

const ARQ := "user://teste_estrelas_%s.cfg"
const NAV_PROFILE := "user://teste_estrelas_perfil.cfg"
const NAV_SETTINGS := "user://teste_estrelas_ajustes.cfg"
const NAV_LEGACY := "user://teste_estrelas_sem_legado.cfg"
const DAY := "2027-01-04"
const NEXT_DAY := "2027-01-05"

## PROGRESSAO §22.1. Todos os saldos e textos abaixo saem desta tabela: se o Marco trocar os
## custos (§22.12 D2), só esta linha muda.
const COSTS := [10, 30, 80, 200]

const MSG_UNKNOWN := "Guardião desconhecido."
const MSG_MAX := "Já é Ultimate."
const MSG_ONE := "Falta 1 fragmento."
const MSG_MANY := "Faltam %d fragmentos."


# ---------------------------------------------------------------- helpers

func econ():
	return load(ECON_PATH)


func novo():
	return load(PROFILE_PATH).fresh("p01")


func apagar(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func estado(p, gid: String, dono: bool, estrelas: int, fragmentos: int) -> void:
	p.guardians[gid] = {"unlocked": dono, "level": 1, "fragments": fragmentos, "stars": estrelas}


## [dono?, estrelas, fragmentos]
func ver(p, gid: String) -> Array:
	var gd: Dictionary = p.guardians[gid]
	return [gd["unlocked"], gd["stars"], gd["fragments"]]


## Chama raise_star; sem o método, registra a falha e devolve null.
func subir(p, gid: String):
	if not p.has_method("raise_star"):
		ok(false, "falta Profile.raise_star")
		return null
	return p.call("raise_star", gid)


func tem_func(script, nome: String, args: int = -1) -> bool:
	for m in script.get_script_method_list():
		if m["name"] == nome and (args < 0 or (m["args"] as Array).size() >= args):
			ok(true, nome)
			return true
	ok(false, "falta %s.%s%s" % [script.resource_path.get_file(), nome,
		"" if args < 0 else " com %d parâmetros" % args])
	return false


## Resultado de uma tentativa do Desafio com os tipos, estrelas e vitória pedidos.
func tentativa(tipos: Array, estrelas: int, venceu: bool) -> Dictionary:
	var D = load(DAILY_PATH)
	var res: Dictionary = D.make_result(D.level_for(DAY), [g("iara", 1, 0, CIMA), g("lobisomem", 0, 4, CIMA)])
	var postos: Array = []
	for i in tipos.size():
		postos.append(g(str(tipos[i]), i, 0, CIMA))
	res["placements"] = postos
	res["stars"] = estrelas
	res["win"] = venceu
	return res


func vitoria_infinito(p, n: int, estrelas: int, tipos: Array) -> Dictionary:
	return load(INF_PATH).call("record_win", p, n, estrelas, tipos)


# ---------------------------------------------------------------- Economy

func test_categoria_vem_das_estrelas_e_satura_fora_da_faixa() -> void:
	var E = econ()
	if not tem_func(E, "card_tier") or not tem_func(E, "tier_name"):
		return
	var ids := ["bronze", "prata", "ouro", "platina", "ultimate"]
	var nomes := ["Bronze", "Prata", "Ouro", "Platina", "Ultimate"]
	for i in 5:
		eq(E.call("card_tier", i + 1), ids[i], "card_tier(%d)" % (i + 1))
		eq(E.call("tier_name", i + 1), nomes[i], "tier_name(%d)" % (i + 1))
	for s in [0, -3]:
		eq(E.call("card_tier", s), "bronze", "card_tier(%d) satura embaixo" % s)
		eq(E.call("tier_name", s), "Bronze", "tier_name(%d) satura embaixo" % s)
	for s in [6, 99]:
		eq(E.call("card_tier", s), "ultimate", "card_tier(%d) satura em cima" % s)
		eq(E.call("tier_name", s), "Ultimate", "tier_name(%d) satura em cima" % s)


func test_custo_da_proxima_estrela_e_menos_um_no_maximo_e_fora_da_faixa() -> void:
	var E = econ()
	eq(E.get("STAR_COSTS"), COSTS, "Economy.STAR_COSTS")
	if not tem_func(E, "star_cost"):
		return
	for s in range(1, 5):
		eq(E.call("star_cost", s), COSTS[s - 1], "star_cost(%d)" % s)
	for s in [5, 0, -1, 9]:
		eq(E.call("star_cost", s), -1, "star_cost(%d)" % s)


func test_fragments_for_da_a_cada_tipo_distinto_em_ordem_alfabetica_e_ignora_o_et() -> void:
	var E = econ()
	if not tem_func(E, "fragments_for"):
		return
	var r: Dictionary = E.call("fragments_for", ["saci", "iara", "saci", "et_varginha", "xyz"], 3)
	eq(r, {"iara": 3, "saci": 3}, "distintos, só guardiões da ordem fixa")
	eq(r.keys(), ["iara", "saci"], "chaves em ordem alfabética")
	eq(E.call("fragments_for", ["saci"], 0), {}, "quantia 0 não cria chave")
	eq(E.call("fragments_for", ["saci"], -2), {}, "quantia negativa")
	eq(E.call("fragments_for", ["et_varginha"], 1), {}, "só o ET")
	eq(E.call("fragments_for", [], 1), {}, "ninguém")


# ---------------------------------------------------------------- raise_star

func test_subir_estrela_gasta_exatamente_o_custo_e_nao_mexe_em_mais_nada() -> void:
	var p = novo()
	p.coins = 500
	estado(p, "saci", true, 1, COSTS[0] + 4)
	var esperado: Dictionary = p.to_dict()
	esperado["guardians"]["saci"]["stars"] = 2
	esperado["guardians"]["saci"]["fragments"] = 4
	eq(subir(p, "saci"), "", "subiu = texto vazio")
	eq(p.to_dict(), esperado, "só estrelas e fragmentos do Saci mudam (moedas e nível iguais)")


func test_nao_sobe_com_fragmento_a_menos() -> void:
	var p = novo()
	estado(p, "saci", true, 2, COSTS[1] - 1)
	var antes: Dictionary = p.to_dict()
	eq(subir(p, "saci"), MSG_ONE, "falta 1, no singular")
	eq(p.to_dict(), antes, "nada mudou")
	estado(p, "saci", true, 2, 3)
	antes = p.to_dict()
	eq(subir(p, "saci"), MSG_MANY % (COSTS[1] - 3), "faltam vários")
	eq(p.to_dict(), antes, "nada mudou")


func test_com_o_custo_exato_sobe_e_zera_os_fragmentos() -> void:
	var p = novo()
	estado(p, "saci", true, 2, COSTS[1])
	eq(subir(p, "saci"), "", "subiu")
	eq(ver(p, "saci"), [true, 3, 0], "3 estrelas, 0 fragmento")


func test_ultimate_nao_sobe_mais() -> void:
	var p = novo()
	estado(p, "saci", true, 5, 999)
	var antes: Dictionary = p.to_dict()
	eq(subir(p, "saci"), MSG_MAX, "máximo")
	eq(p.to_dict(), antes, "nada mudou")


func test_bloqueado_nao_sobe_mesmo_com_fragmentos_sobrando() -> void:
	var p = novo()
	estado(p, "iara", false, 1, 40)
	estado(p, "saci", false, 1, 0)
	var antes: Dictionary = p.to_dict()
	eq(subir(p, "iara"), "A Iara ainda está bloqueada.", "feminino")
	eq(subir(p, "saci"), "O Saci ainda está bloqueado.", "masculino; bloqueio vem antes da falta")
	eq(p.to_dict(), antes, "nada mudou")


func test_pago_so_sobe_depois_de_comprado_e_gasta_o_que_juntou_emprestado() -> void:
	var p = novo()
	var juntou := COSTS[0] + COSTS[1] + 25
	estado(p, "curupira", false, 1, juntou)
	var antes: Dictionary = p.to_dict()
	eq(subir(p, "curupira"), "O Curupira está emprestado: só sobe de estrela quando for seu.", "emprestado")
	eq(p.to_dict(), antes, "nada mudou")
	eq(p.buy_guardian("curupira"), "", "compra")
	eq(ver(p, "curupira"), [true, 1, juntou], "comprar não mexe em estrela nem em fragmento")
	eq(subir(p, "curupira"), "", "1º toque")
	eq(ver(p, "curupira"), [true, 2, juntou - COSTS[0]], "uma estrela por toque")
	eq(subir(p, "curupira"), "", "2º toque")
	eq(ver(p, "curupira"), [true, 3, 25], "3 estrelas")
	eq(subir(p, "curupira"), MSG_MANY % (COSTS[2] - 25), "3º toque: falta")


func test_id_desconhecido_e_escondido_no_lancamento_nao_sobem() -> void:
	var p = novo()
	estado(p, "mula", true, 1, 999)
	var antes: Dictionary = p.to_dict()
	eq(subir(p, "chupacabra"), MSG_UNKNOWN, "id que não existe")
	eq(subir(p, "cuca"), "A Cuca está emprestada: só sobe de estrela quando for sua.", "Cuca é paga: emprestada")
	eq(subir(p, "et_varginha"), "O ET de Varginha ainda está bloqueado.", "convidado bloqueado")
	var velho: int = LevelLoader.launch_override
	LevelLoader.launch_override = 1
	for gid in ["mula", "cuca", "et_varginha", "caipora", "boi_bumba"]:
		eq(subir(p, gid), MSG_UNKNOWN, gid + " escondido no lançamento")
	LevelLoader.launch_override = velho
	eq(p.to_dict(), antes, "nada mudou")


# ---------------------------------------------------------------- Desafio do Dia

func test_desafio_da_1_fragmento_por_estrela_uma_vez_por_data() -> void:
	var D = load(DAILY_PATH)
	eq(D.get_script_constant_map().get("DAILY_FRAGMENTS_PER_STAR"), 1, "Daily.DAILY_FRAGMENTS_PER_STAR")
	var p = novo()
	var res := tentativa(["saci", "iara"], 3, true)
	var r: Dictionary = D.record_attempt(p, DAY, res)
	eq(r.get("coins"), 30, "moedas como antes")
	eq(r.get("fragments"), {"iara": 3, "saci": 3}, "3 estrelas = 3 fragmentos a cada um")
	eq(r.get("unlocked"), [], "3 < 10")
	eq(p.guardians["saci"]["fragments"], 3, "Saci recebeu")
	eq(p.guardians["iara"]["fragments"], 3, "Iara recebeu")
	eq(p.guardians["caramelo"]["fragments"], 0, "quem não foi posicionado não recebe")
	var antes: Dictionary = p.to_dict()
	var de_novo: Dictionary = D.record_attempt(p, DAY, res)
	eq(de_novo.get("recorded"), false, "mesma data recusada")
	eq(de_novo.get("fragments"), {}, "sem fragmentos na recusa")
	eq(de_novo.get("unlocked"), [], "sem desbloqueio na recusa")
	eq(p.to_dict(), antes, "perfil igual")
	var perdeu: Dictionary = D.record_attempt(p, NEXT_DAY, tentativa(["saci", "iara"], 0, false))
	eq(perdeu.get("fragments"), {}, "derrota não dá fragmento")
	eq(p.guardians["saci"]["fragments"], 3, "saldo igual depois da derrota")


func test_desafio_desbloqueia_com_10_fragmentos_menos_o_escondido_no_lancamento() -> void:
	var D = load(DAILY_PATH)
	var res := tentativa(["mula"], 2, true)
	var p = novo()
	estado(p, "mula", false, 1, 8)
	var r: Dictionary = D.record_attempt(p, DAY, res)
	eq(ver(p, "mula"), [true, 1, 10], "juntou 10, é seu; desbloquear não gasta")
	eq(r.get("unlocked"), ["mula"], "anunciado")
	var q = novo()
	estado(q, "mula", false, 1, 8)
	var velho: int = LevelLoader.launch_override
	LevelLoader.launch_override = 1
	var r2: Dictionary = D.record_attempt(q, DAY, res)
	LevelLoader.launch_override = velho
	eq(q.guardians["mula"]["unlocked"], false, "escondido não desbloqueia")
	eq(r2.get("unlocked"), [], "nada anunciado")


# ---------------------------------------------------------------- Modo Infinito

func test_infinito_da_1_fragmento_so_na_primeira_vitoria_da_fase() -> void:
	var I = load(INF_PATH)
	eq(I.get_script_constant_map().get("FRAGMENTS_PER_WIN"), 1, "Infinite.FRAGMENTS_PER_WIN")
	if not tem_func(I, "record_win", 4):
		return
	var p = novo()
	var r := vitoria_infinito(p, 1, 2, ["caramelo", "saci", "saci"])
	eq(r.get("coins"), 5, "moedas")
	eq(r.get("first"), true, "primeira")
	eq(r.get("fragments"), {"caramelo": 1, "saci": 1}, "1 por tipo, não importam as estrelas")
	eq(r.get("unlocked"), [], "nada desbloqueado")
	eq(p.guardians["caramelo"]["fragments"], 1, "Caramelo")
	eq(p.guardians["saci"]["fragments"], 1, "Saci")
	var de_novo := vitoria_infinito(p, 1, 3, ["caramelo", "saci"])
	eq(de_novo.get("fragments"), {}, "rejogar não dá fragmento")
	eq(p.guardians["saci"]["fragments"], 1, "saldo igual")
	var sem_used: Dictionary = I.call("record_win", p, 2, 3)
	eq(sem_used.get("fragments"), {}, "sem `used`: como antes")
	eq(sem_used.get("unlocked"), [], "sem desbloqueio")
	var antes: Dictionary = p.to_dict()
	var pulo := vitoria_infinito(p, 5, 3, ["saci"])
	eq(pulo.get("fragments"), {}, "pular fase não dá nada")
	eq(p.to_dict(), antes, "perfil intacto")


func test_infinito_desbloqueia_o_gratuito_e_o_pago_so_acumula() -> void:
	if not tem_func(load(INF_PATH), "record_win", 4):
		return
	var p = novo()
	estado(p, "curupira", false, 1, 9)
	estado(p, "saci", false, 1, 9)
	var r := vitoria_infinito(p, 1, 3, ["curupira", "saci"])
	eq(ver(p, "curupira"), [false, 1, 10], "pago acumula e nunca desbloqueia por fragmentos")
	eq(ver(p, "saci"), [true, 1, 10], "gratuito desbloqueia com 10")
	eq(r.get("unlocked"), ["saci"], "só o Saci anunciado")


# ---------------------------------------------------------------- perfil

func test_perfil_antigo_carrega_sem_migracao_e_pode_gastar_os_fragmentos() -> void:
	eq(econ().get("FORMAT_VERSION"), 6, "a estrela não pediu formato novo (v6 veio com a loja e o passe)")
	var path := ARQ % "antigo"
	apagar(path)
	var p = novo()
	var juntou := COSTS[0] + COSTS[1] + 2
	estado(p, "saci", true, 1, juntou)
	eq(p.save_to(path), OK, "salvou")
	var res: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	var q = res.get("profile")
	eq(res.get("error"), "", "sem aviso")
	eq(q.to_dict(), p.to_dict(), "idêntico: sem estrela retroativa")
	eq(subir(q, "saci"), "", "1º toque")
	eq(subir(q, "saci"), "", "2º toque")
	eq(ver(q, "saci"), [true, 3, 2], "gastou o que tinha juntado")
	eq(q.save_to(path), OK, "salvou de novo")
	var r2: Dictionary = load(PROFILE_PATH).load_from(path, ["p01"])
	eq(ver(r2.get("profile"), "saci"), [true, 3, 2], "estrela e saldo persistem")
	apagar(path)


func test_perfil_somente_leitura_sobe_so_na_memoria() -> void:
	var path := ARQ % "leitura"
	apagar(path)
	var p = novo()
	estado(p, "saci", true, 1, COSTS[0])
	p.read_only = true
	eq(subir(p, "saci"), "", "vale na memória")
	eq(ver(p, "saci"), [true, 2, 0], "subiu")
	ok(p.save_to(path) != OK and not FileAccess.file_exists(path), "nada gravado")


# ---------------------------------------------------------------- o que a estrela nunca faz

## Regressão (§22.8 caso 14): já vale hoje e tem de continuar valendo.
func test_estrela_nao_muda_poder_nem_resolucao() -> void:
	var lv := fase([
		"......",
		"......",
		"...G.#",
		"......",
		"......",
		"......",
	], ["caramelo"])
	for nivel in [1, 10]:
		for estrelas in [1, 5]:
			var p = novo()
			estado(p, "caramelo", true, estrelas, 0)
			p.guardians["caramelo"]["level"] = nivel
			eq(p.power_dict(["caramelo"]), {"caramelo": 1 if nivel == 1 else 2},
				"Nv %d com %d estrela(s): só o Nível conta" % [nivel, estrelas])
	var q = novo()
	estado(q, "caramelo", true, 5, 0)
	var r := Rules.resolve(lv, [g("caramelo", 0, 2, DIREITA)], q.power_dict(["caramelo"]))
	eq(r["win"], false, "grileiro com 2 de vida aguenta o Poder 1")
	eq(vida(r, 4, 2), 1, "levou 1 e foi empurrado")
	eq(load(DAILY_PATH).get_script_constant_map()["POWER"], 1, "Desafio em Poder 1")


## Regressão (§22.8 caso 18): sem relógio nem sorteio, e nada pago dá fragmento ou estrela.
func test_fronteira_sem_relogio_e_nada_pago_mexe_em_estrela() -> void:
	var proibido := RegEx.create_from_string("\\bTime\\.|\\brand[a-z_]*\\(|RandomNumberGenerator")
	for path in [ECON_PATH, PROFILE_PATH, DAILY_PATH, INF_PATH]:
		for linha in FileAccess.get_file_as_string(path).split("\n"):
			var codigo: String = linha.get_slice("#", 0)
			ok(proibido.search(codigo) == null, "%s usa relógio ou sorteio: %s" % [path.get_file(), linha])
	for dir in ["res://scripts/purchases", "res://scripts/ads"]:
		for f in DirAccess.get_files_at(dir):
			if not f.ends_with(".gd"):
				continue
			var txt := FileAccess.get_file_as_string(dir + "/" + f)
			for t in ["raise_star", "add_fragments", "fragments", "\"stars\""]:
				ok(not txt.contains(t), "%s não pode tocar em %s" % [f, t])


## PROGRESSAO §22.9: o P46b troca as cópias locais da simulação pelas funções do jogo.
func test_simulacao_de_estrelas_usa_as_funcoes_do_jogo() -> void:
	var txt := FileAccess.get_file_as_string("res://tools/simulate_stars.gd")
	ok(txt != "", "ferramenta existe")
	for resto in ["P46b: trocar por", "func _fragments_for(", "const DAILY_FRAGMENTS_PER_STAR",
			"const FRAGMENTS_PER_WIN"]:
		ok(not txt.contains(resto), "cópia local ainda na ferramenta: " + resto)


# ---------------------------------------------------------------- interface

func _clean() -> void:
	apagar(NAV_PROFILE)
	apagar(NAV_SETTINGS)


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = NAV_PROFILE
	app.legacy_path = NAV_LEGACY
	app.settings_path = NAV_SETTINGS
	app.today_override = DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.settings.debug = false
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


## Nós da subárvore, ignorando os que o `refresh` já mandou apagar.
func _walk(n: Node, out: Array) -> void:
	if n.is_queued_for_deletion():
		return
	out.append(n)
	for c in n.get_children():
		_walk(c, out)


func _labels(root: Node) -> Array:
	var all: Array = []
	_walk(root, all)
	var out: Array = []
	for n in all:
		if n is Label and (n as Label).visible:
			out.append((n as Label).text)
	return out


## P48 (CARTOES §8.8): a linha virou a página da carta grande. `_row` abre a carta do guardião e
## devolve o `card_info` (dados e categoria); `_buttons` lê os botões de `card_actions`.
func _open_card(app: Control, nome: String) -> bool:
	var scr: Control = app.guardians_screen
	if not scr.has_method("open_card") or not ("card_info" in scr):
		ok(false, "falta a página da carta (open_card/card_info) na tela Guardiões")
		return false
	var gid := ""
	for g_id in Guardians.GUARDIANS:
		if Guardians.GUARDIANS[g_id]["name"] == nome:
			gid = g_id
	if scr.get("card_gid") != gid:
		scr.call("open_card", gid)
	if scr.get("card_gid") != gid:
		ok(false, "carta de %s não abriu" % nome)
		return false
	return true


func _row(app: Control, nome: String) -> Node:
	if not _open_card(app, nome):
		return null
	return app.guardians_screen.card_info


## Botões da carta do guardião, na ordem da árvore (`card_actions`).
func _buttons(app: Control, nome: String) -> Array:
	if not _open_card(app, nome):
		return []
	var all: Array = []
	_walk(app.guardians_screen.card_actions, all)
	return all.filter(func(n): return n is Button and (n as Button).visible)


func _textos_dos_botoes(app: Control, nome: String) -> Array:
	return _buttons(app, nome).map(func(b): return b.text)


func _botao(app: Control, nome: String, texto: String) -> Button:
	for b in _buttons(app, nome):
		if b.text == texto:
			ok(true, texto)
			return b
	ok(false, "%s sem o botão '%s' (há %s)" % [nome, texto, str(_textos_dos_botoes(app, nome))])
	return null


func test_tela_guardioes_mostra_a_categoria_e_o_botao_so_para_o_dono() -> void:
	var app := _app()
	estado(app.profile, "caramelo", true, 1, 0)
	estado(app.profile, "saci", true, 2, 0)
	estado(app.profile, "boitata", true, 5, 0)
	estado(app.profile, "iara", false, 1, 4)
	estado(app.profile, "curupira", false, 1, 60)
	app.open_guardians()
	for c in [["Caramelo", "1★ Bronze"], ["Saci", "2★ Prata"], ["Boitatá", "5★ Ultimate"],
			["Iara", "1★ Bronze"], ["Curupira", "1★ Bronze"]]:
		var row := _row(app, c[0])
		if row != null:
			ok(_labels(row).has(c[1]), "%s sem a linha '%s': %s" % [c[0], c[1], str(_labels(row))])
	var saci := _row(app, "Saci")
	if saci != null:
		var t := _labels(saci)
		var dados := t.find("Nv 1 · Poder 1 · Fragmentos 0")
		ok(dados >= 0 and t.find("2★ Prata") > dados, "categoria abaixo da linha de dados: %s" % str(t))
	eq(_textos_dos_botoes(app, "Saci"), ["Evoluir (25)", "Subir estrela (%d)" % COSTS[1]], "dono: segundo botão")
	eq(_textos_dos_botoes(app, "Boitatá"), ["Evoluir (25)", "Ultimate"], "em 5 estrelas")
	var maximo := _botao(app, "Boitatá", "Ultimate")
	if maximo != null:
		eq(maximo.disabled, true, "Ultimate desativado")
	var sem_saldo := _botao(app, "Saci", "Subir estrela (%d)" % COSTS[1])
	if sem_saldo != null:
		eq(sem_saldo.disabled, false, "ativo mesmo sem fragmentos")
		ok(sem_saldo.custom_minimum_size.y >= 72, "alvo de toque >= 72 px")
		sem_saldo.pressed.emit()
		eq(app.guardians_screen.msg_label.text, MSG_MANY % COSTS[1], "tocar sem saldo explica")
	# P48 (CARTOES §8.8): o botão desativado "Bloqueado" virou o texto `card_status`.
	eq(_textos_dos_botoes(app, "Iara"), [], "bloqueado não tem botão nenhum")
	var status: Variant = app.guardians_screen.get("card_status")
	ok(status != null and (status as Label).visible and (status as Label).text == "Bloqueado",
		"bloqueado mostra o texto 'Bloqueado' em card_status")
	eq(_textos_dos_botoes(app, "Curupira"), ["Emprestado"], "pago não comprado não tem segundo botão")
	_close(app)


func test_tela_guardioes_subir_estrela_gasta_salva_e_mostra_a_mensagem() -> void:
	var app := _app()
	estado(app.profile, "saci", true, 1, COSTS[0] + 4)
	app.open_guardians()
	var b := _botao(app, "Saci", "Subir estrela (%d)" % COSTS[0])
	if b == null:
		_close(app)
		return
	b.pressed.emit()
	eq(ver(app.profile, "saci"), [true, 2, 4], "subiu e gastou")
	eq(app.guardians_screen.msg_label.text, "Saci agora é Prata (2★)!", "mensagem")
	var row := _row(app, "Saci")
	if row != null:
		ok(_labels(row).has("2★ Prata"), "tela redesenhada")
	_botao(app, "Saci", "Subir estrela (%d)" % COSTS[1])
	var cf := ConfigFile.new()
	eq(cf.load(NAV_PROFILE), OK, "perfil salvo")
	var gd: Dictionary = cf.get_value("guardioes", "saci", {})
	eq(gd.get("estrelas"), 2, "estrelas salvas")
	eq(gd.get("fragmentos"), 4, "fragmentos salvos")
	_close(app)


func test_tela_guardioes_no_modo_teste_nao_sobe_estrela_nem_grava() -> void:
	var app := _app()
	estado(app.profile, "saci", true, 1, 40)
	app.set_mode("teste")
	app.save()
	var arquivo := FileAccess.get_file_as_string(NAV_PROFILE)
	app.open_guardians()
	var b := _botao(app, "Saci", "Subir estrela (%d)" % COSTS[0])
	if b != null:
		eq(b.disabled, true, "desativado no Teste")
		var antes: Dictionary = app.profile.to_dict()
		b.pressed.emit()
		eq(app.profile.to_dict(), antes, "perfil intacto")
		eq(FileAccess.get_file_as_string(NAV_PROFILE), arquivo, "arquivo intacto")
	_close(app)


## Primeiras `quantas` fases do jogo cujo exemplo de 3 estrelas usa `gid`.
func _fases_com(app: Control, gid: String, quantas: int) -> Array:
	var out: Array = []
	for i in app.game_count:
		var lv: Dictionary = app.levels[i]
		if not (lv["hand"] as Array).has(gid):
			continue
		var sol: Array = Rules.solve(lv, 1, 99, 1)["example"]
		if sol.size() != int(lv["par"]):
			continue
		if sol.any(func(p): return p["type"] == gid):
			out.append({"i": i, "sol": sol})
		if out.size() == quantas:
			break
	return out


func _jogar(app: Control, f: Dictionary) -> String:
	var id: String = app.levels[f["i"]]["id"]
	if not app.profile.liberadas.has(id):
		app.profile.liberadas.append(id)
	app.play_level(f["i"])
	UiDriver.place(app.game, f["sol"])
	app.game.resolve()
	return app.game.overlay_text.text


func test_resultado_da_campanha_avisa_pode_subir_so_quando_cruza_o_custo() -> void:
	var app := _app()
	var fases := _fases_com(app, "saci", 2)
	eq(fases.size(), 2, "duas fases com o Saci")
	if fases.size() < 2:
		_close(app)
		return
	var aviso := "Saci pode subir para Prata!"
	estado(app.profile, "saci", false, 1, COSTS[0] - 2)
	var t := _jogar(app, fases[0])
	eq(app.profile.guardians["saci"]["fragments"], COSTS[0] + 1, "+3 fragmentos")
	var linhas := Array(t.split("\n"))
	ok(linhas.has("Saci desbloqueado!"), "desbloqueio: " + t)
	ok(linhas.has(aviso), "cruzou o custo: " + t)
	ok(linhas.find(aviso) > linhas.find("Saci desbloqueado!"), "depois do desbloqueio: " + t)
	t = _jogar(app, fases[1])
	eq(app.profile.guardians["saci"]["fragments"], COSTS[0] + 4, "+3 de novo")
	ok(not t.contains("Saci pode subir"), "não repete enquanto não gastar: " + t)
	var pago := _fases_com(app, "curupira", 1)  # §22.8 caso 13: o pago emprestado não é avisado
	eq(pago.size(), 1, "uma fase com o Curupira")
	if pago.size() == 1:
		estado(app.profile, "curupira", false, 1, COSTS[0] - 1)
		t = _jogar(app, pago[0])
		ok(app.profile.guardians["curupira"]["fragments"] >= COSTS[0], "acumulou emprestado")
		ok(not t.contains("Curupira pode subir"), "emprestado não sobe: " + t)
	_close(app)


func test_resultado_do_desafio_mostra_fragmentos_desbloqueio_e_pode_subir() -> void:
	for modo in ["progressao", "teste"]:  # §22.5: o Desafio dá fragmentos em qualquer modo
		var app := _app()
		app.set_mode(modo)
		estado(app.profile, "iara", true, 1, COSTS[0] - 2)
		estado(app.profile, "lobisomem", false, 1, COSTS[0] - 2)
		app.open_daily()
		UiDriver.place(app.game, [g("iara", 1, 0, CIMA), g("lobisomem", 0, 4, CIMA)])
		app.game.resolve()
		var t: String = app.game.overlay_text.text
		var linhas := Array(t.split("\n"))
		for l in ["+30 moedas · +3 fragmentos (Iara, Lobisomem)", "Lobisomem desbloqueado!",
				"Iara pode subir para Prata!", "Lobisomem pode subir para Prata!"]:
			ok(linhas.has(l), "%s: falta a linha '%s' em %s" % [modo, l, str(linhas)])
		ok(linhas.find("Iara pode subir para Prata!") < linhas.find("Lobisomem pode subir para Prata!"),
			"%s: ordem fixa dos guardiões" % modo)
		var cf := ConfigFile.new()
		eq(cf.load(NAV_PROFILE), OK, "perfil salvo")
		eq(cf.get_value("guardioes", "iara", {}).get("fragmentos"), COSTS[0] + 1, "%s: salvo" % modo)
		_close(app)


func test_resultado_do_infinito_passa_os_posicionados_e_mostra_os_fragmentos() -> void:
	var app := _app()
	var ultimo_mata := ""
	for lv in LevelLoader.load_game():
		if int(lv["book"]) == 1:
			ultimo_mata = str(lv["id"])
	app.profile.stars[ultimo_mata] = 3
	app.open_infinite()
	eq(app.current, "game", "abriu o Infinito")
	var sol: Array = []
	for p in LevelLoader.load_infinite(1)["meta"]["example"]:
		var posto := g(str(p["type"]), int(p["x"]), int(p["y"]), int(p["dir"]))
		sol.append(posto)
	var tipos: Array = []
	for p in sol:
		if not tipos.has(p["type"]):
			tipos.append(p["type"])
	tipos.sort()
	var nomes: Array = []
	for t in tipos:
		nomes.append(Guardians.GUARDIANS[t]["name"])
		estado(app.profile, t, true, 1, COSTS[0] - 1)
	UiDriver.place(app.game, sol)
	app.game.resolve()
	var texto: String = app.game.overlay_text.text
	var linhas := Array(texto.split("\n"))
	ok(linhas.has("+5 moedas · +1 fragmento (%s)" % ", ".join(nomes)), "linha de recompensa: " + texto)
	for t in tipos:
		var nome: String = Guardians.GUARDIANS[t]["name"]
		eq(app.profile.guardians[t]["fragments"], COSTS[0], "%s ganhou 1" % nome)
		ok(linhas.has("%s pode subir para Prata!" % nome), "%s: aviso em %s" % [nome, texto])
	_close(app)

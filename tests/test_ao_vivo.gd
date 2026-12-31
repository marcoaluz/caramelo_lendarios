extends "res://tests/base_test.gd"
## Loja, passe, missões, presente do dia, enfeites e Convidados (PROGRESSAO §24 a §27, MONETIZACAO):
## dados válidos, contas, arquivo do perfil, a porta dos responsáveis e as telas no jogo inteiro.

const Econ = preload("res://scripts/progress/economy.gd")
const Cosmetics = preload("res://scripts/live/cosmetics.gd")
const DailyGift = preload("res://scripts/live/daily_gift.gd")
const Missions = preload("res://scripts/live/missions.gd")
const Rewards = preload("res://scripts/live/rewards.gd")
const Season = preload("res://scripts/live/season.gd")
const Shop = preload("res://scripts/live/shop.gd")
const Gate = preload("res://scripts/live/parent_gate.gd")
const HomeData = preload("res://scripts/ui/home_data.gd")
const Looks = preload("res://scripts/live/looks.gd")
const UiDriver = preload("res://tools/ui_driver.gd")
const Validate = preload("res://tools/validate_levels.gd")

const PROFILE := "user://teste_ao_vivo_perfil.cfg"
const SETTINGS := "user://teste_ao_vivo_ajustes.cfg"
const LEGACY := "user://teste_ao_vivo_legado.cfg"
const DAY := "2027-01-04"


func _clean() -> void:
	for path in [PROFILE, SETTINGS, LEGACY]:
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(path))


func _p() -> Profile:
	return Profile.fresh("p01")


func _app(clean := true, tags: Array = ["compra_teste"]) -> Control:
	if clean:
		_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.settings_path = SETTINGS
	app.legacy_path = LEGACY
	app.today_override = DAY
	app.feature_check = func(t: String) -> bool: return tags.has(t)
	(Engine.get_main_loop() as SceneTree).root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.free()
	LevelLoader.launch_override = -1
	HomeData.shop_override = -1
	Looks.reset()
	_clean()


func _saved() -> Profile:
	var q: Profile = Profile.load_from(PROFILE, [])["profile"]
	return q


func _answer(app: Control) -> void:
	var gate: Control = app.purchase_gate
	for digit in str(gate.a * gate.b):
		gate.press(digit)
	gate.confirm()


func _read(path: String) -> Dictionary:
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Dictionary else {}


# ------------------------------------------------------------------ dados

func test_arquivos_da_loja_e_das_temporadas_sao_validos() -> void:
	var raw := _read(Shop.PATH)
	ok((raw["itens"] as Array).size() >= 6, "catálogo com produtos")
	for p: Dictionary in raw["itens"]:
		eq(Shop.error_of(p), "", "produto %s" % p.get("id"))
		ok(str(p["name"]).length() <= 24 and str(p["text"]).length() <= 160, "%s: textos curtos" % p["id"])
	eq(Shop.products().size(), (raw["itens"] as Array).size(), "nenhum produto jogado fora")
	var ids := Shop.all_ids()
	for id in ids:
		eq(ids.count(id), 1, "id de produto único: %s" % id)
		ok(not Shop.product(id).is_empty(), "%s tem produto" % id)
	var last_end := ""
	for s: Dictionary in _read(Season.PATH)["temporadas"]:
		eq(Season.error_of(s), "", "temporada %s" % s.get("id"))
		ok(str(s["start"]) > last_end, "%s começa depois da anterior" % s["id"])
		ok(Econ.GUEST_GUARDIANS.has(s["guest"]) and not Econ.is_paid(s["guest"]), "%s: convidado de temporada" % s["id"])
		eq(str(s["product"]), "passe_%s" % s["id"], "%s: produto do passe" % s["id"])
		last_end = str(s["end"])


func test_dinheiro_nunca_compra_moeda_nem_poder() -> void:
	for p: Dictionary in Shop.products():
		for key in p["gives"]:
			ok(key in ["guardian", "hints", "cosmetics"], "%s não dá '%s'" % [p["id"], key])
	for s: Dictionary in Season.seasons():
		for r: Dictionary in s["premium"]:
			for key in r:
				ok(key in ["hints", "wild", "cosmetics"], "premium de %s não dá '%s'" % [s["id"], key])
	var item := {"id": "x", "kind": "pacote", "once": false, "name": "x", "text": "x", "price": "", "gives": {"coins": 100}}
	ok(Shop.error_of(item) != "", "o catálogo recusa moedas por dinheiro")
	item["gives"] = {"fragments": {"saci": 5}}
	ok(Shop.error_of(item) != "", "o catálogo recusa fragmentos por dinheiro")
	var bad: Dictionary = (Season.seasons()[0] as Dictionary).duplicate(true)
	bad["premium"][3] = {"coins": 10}
	ok(Season.error_of(bad) != "", "a trilha paga recusa moedas")
	item["gives"] = {"wild": 5}
	ok(Shop.error_of(item) != "", "curinga não é vendido avulso")
	# curinga e fragmento em dobro só sobem estrela: o Poder vem do nível, e o nível só de moedas
	var p2 := _p()
	p2.live.wild = 500
	var before: Array = [Econ.power_for_level(int(p2.guardians["caramelo"]["level"])), p2.coins]
	while LiveOps.use_wild(p2, "caramelo") == "" and p2.raise_star("caramelo") == "":
		pass
	eq(int(p2.guardians["caramelo"]["stars"]), 5, "chegou a Ultimate só com curingas")
	eq([Econ.power_for_level(int(p2.guardians["caramelo"]["level"])), p2.coins], before, "e o Poder não mudou")


func test_convidado_da_temporada_vem_na_trilha_gratis() -> void:
	for s: Dictionary in Season.seasons():
		var found := false
		for r: Dictionary in s["free"]:
			found = found or str(r.get("guardian", "")) == str(s["guest"])
		ok(found, "%s entrega %s de graça" % [s["id"], s["guest"]])


func test_enfeites_tem_arquivo_origem_e_lugar() -> void:
	var from_pass: Array = []
	for s: Dictionary in Season.seasons():
		for r: Dictionary in s["premium"] + s["free"]:
			from_pass.append_array(r.get("cosmetics", []))
	var from_shop: Array = []
	for p: Dictionary in Shop.products():
		from_shop.append_array((p["gives"] as Dictionary).get("cosmetics", []))
	for item: Dictionary in Cosmetics.items():
		var id := str(item["id"])
		ok(Cosmetics.of_slot(item["slot"]).has(item), id + " no lugar dele")
		if item.has("image"):
			ok(ResourceLoader.exists(item["image"]), id + ": imagem existe")
		if Cosmetics.price(id) > 0:
			ok(not from_pass.has(id) and not from_shop.has(id), id + ": só por moedas")
		else:
			ok((from_pass if item["source"] == "Passe" else from_shop).has(id), "%s vem mesmo de '%s'" % [id, item["source"]])


## Cada temporada tem dois visuais do Caramelo, uma borda e os curingas; tudo o que se pinta existe.
func test_visuais_e_bordas() -> void:
	for s: Dictionary in Season.seasons():
		var slots: Array = Season.highlights(s).map(func(id): return Cosmetics.item(id)["slot"])
		eq(slots, ["pelo", "borda", "pelo"], "%s: vitrine" % s["id"])
		ok(Cosmetics.glow(Season.highlights(s)[2]).a > 0.0, "%s: o último visual brilha" % s["id"])
		eq(Season.total(s, "premium", "wild"), 110, "%s: curingas da premium" % s["id"])
		eq(Season.total(s, "free", "wild"), 6, "%s: curingas do grátis" % s["id"])
	var cat: RefCounted = load("res://scripts/ui/ui_kit.gd").catalog()
	var sheets: Array = [str(cat.call("texture_path", "caramelo"))]
	for name in ["idle", "acao", "comemora", "assustado"]:
		sheets.append("res://assets/sprites/caramelo/caramelo_%s_v3.png" % name)
	for name in ["pose_carta", "pose_ultimate"]:
		sheets.append("res://assets/ui/cartas/caramelo/%s.png" % name)
	for item: Dictionary in Cosmetics.of_slot("pelo"):
		eq(Cosmetics.coat_colors(item["id"]).size(), 3, "%s: pelo, manchas e partes claras" % item["id"])
		for path: String in sheets:
			eq(Looks.overlays(path, item["id"], "lenco_azul").size(), 4, "%s em %s" % [item["id"], path.get_file()])
	for item: Dictionary in Cosmetics.of_slot("borda"):
		ok(str(item["style"]) in ["luzes", "bandeirinhas", "folhas", "corda"], "%s: estilo conhecido" % item["id"])


# ------------------------------------------------------------------ presente do dia

func test_presente_do_dia_um_por_data_sem_zerar() -> void:
	var p := _p()
	eq(LiveOps.claim_gift(p, "2027-01-01"), {"coins": 10}, "dia 1")
	eq(LiveOps.claim_gift(p, "2027-01-01"), {}, "de novo no mesmo dia: nada")
	eq(LiveOps.claim_gift(p, "2026-12-30"), {}, "relógio voltado: nada")
	eq(LiveOps.claim_gift(p, "2027-01-20"), {"coins": 15}, "pulou 18 dias: continua no 2º")
	eq(p.coins, 25, "moedas somadas")
	for i in 5:
		LiveOps.claim_gift(p, "2027-02-0%d" % (i + 1))
	eq(DailyGift.next_index(p.live.gift), 0, "depois do 7º volta ao 1º")
	eq(LiveOps.claim_gift(p, "data ruim"), {}, "data inválida")


# ------------------------------------------------------------------ missões

func test_missoes_do_dia_sao_tres_fixas_e_so_do_que_esta_aberto() -> void:
	var seen := {}
	for i in 60:
		var date := Missions.Calendar.from_days(Missions.Calendar.to_days("2027-01-01") + i)
		var ids := Missions.ids_for(date, [])
		eq(ids.size(), 3, date + ": 3 missões")
		eq(ids, Missions.ids_for(date, []), date + ": sempre as mesmas")
		ok(not ids.has("desafio") and not ids.has("infinito"), date + ": só modos abertos")
		for id in Missions.ids_for(date, ["desafio", "infinito"]):
			seen[id] = true
	eq(seen.size(), Missions.LIST.size(), "em 60 dias toda missão aparece")


func test_missoes_andam_param_na_meta_e_pagam_uma_vez() -> void:
	var p := _p()
	p.live.season_id = "s1"
	p.live.missions = {"date": DAY, "ids": ["vencer", "derrotar", "sem_dica"], "done": {}, "claimed": []}
	LiveOps.on_result(p, {"kind": "fase", "win": false, "defeated": 4, "used": []})
	LiveOps.on_result(p, {"kind": "fase", "win": true, "stars": 3, "defeated": 30, "used": [], "hint": true, "first_win": true})
	eq(Missions.progress(p.live.missions, "vencer"), 1, "derrota não conta vitória")
	eq(Missions.progress(p.live.missions, "derrotar"), 10, "para na meta")
	eq(Missions.progress(p.live.missions, "sem_dica"), 0, "com dica não vale")
	eq(p.live.season_xp, Season.XP_NEW_STAGE, "XP da fase nova")
	eq(LiveOps.claim_mission(p, "vencer"), {}, "não está pronta")
	eq(LiveOps.claim_mission(p, "derrotar"), Missions.REWARD, "recebe")
	eq(LiveOps.claim_mission(p, "derrotar"), {}, "uma vez só")
	eq(p.coins, 10, "10 moedas")
	eq(p.live.season_xp, Season.XP_NEW_STAGE + Missions.XP, "XP da missão")


func test_virada_do_dia_entrega_o_que_ficou_pronto() -> void:
	var p := _p()
	LiveOps.sync(p, DAY, [])
	eq(p.live.missions["date"], DAY, "missões do dia")
	eq(p.live.season_id, "s1", "temporada aberta")
	p.live.missions["ids"] = ["vencer"]
	p.live.missions["done"] = {"vencer": 3}
	eq(LiveOps.sync(p, "2027-01-03", []), [], "relógio voltado não mexe")
	eq(LiveOps.sync(p, "2027-01-05", []), [Missions.REWARD], "missão pronta entregue sozinha")
	eq(p.coins, 10, "moedas somadas")
	eq(p.live.missions["done"], {}, "dia novo zerado")


# ------------------------------------------------------------------ passe

func test_passe_niveis_e_premium_retroativo() -> void:
	var p := _p()
	LiveOps.sync(p, DAY, [])
	eq(Season.level_of(0), 0, "começa no 0")
	eq(Season.level_of(Season.xp_per_level() * 99), Season.LEVELS, "para no 30")
	p.live.season_xp = Season.xp_per_level() * 3
	eq(LiveOps.pass_ready(p, "free"), [1, 2, 3], "grátis prontos")
	eq(LiveOps.pass_ready(p, "premium"), [], "premium fechado")
	eq(LiveOps.claim_pass(p, "free", 4), {}, "nível não alcançado")
	eq(LiveOps.claim_all_pass(p).size(), 3, "recebe os três")
	eq(LiveOps.claim_all_pass(p), [], "e só uma vez")
	eq(LiveOps.deliver(p, "passe_s1"), "", "compra o passe")
	ok(p.live.has_premium(), "premium aberto")
	eq(LiveOps.pass_ready(p, "premium"), [1, 2, 3], "níveis já passados valem")
	ok(LiveOps.deliver(p, "passe_s1") != "", "não compra duas vezes")


func test_extras_depois_do_nivel_30() -> void:
	var p := _p()
	LiveOps.sync(p, DAY, [])
	var full: int = Season.xp_per_level() * Season.LEVELS
	p.live.season_xp = full + Season.BONUS_XP - 1
	eq(LiveOps.bonus_ready(p, "free"), 0, "ainda não")
	p.live.season_xp = full + Season.BONUS_XP * 2
	eq([LiveOps.bonus_ready(p, "free"), LiveOps.bonus_ready(p, "premium")], [2, 0], "dois no grátis; premium fechada")
	eq(LiveOps.claim_all_pass(p).size(), Season.LEVELS + 2, "a trilha e os dois extras")
	LiveOps.deliver(p, "passe_s1")
	LiveOps.claim_all_pass(p)
	eq(p.live.wild, 6 + 110 + 10, "curingas: grátis, premium e extras")
	eq(LiveOps.claim_all_pass(p), [], "nada em dobro")


func test_premium_dobra_os_fragmentos_da_vitoria() -> void:
	var p := _p()
	LiveOps.sync(p, DAY, [])
	var win := {"kind": "fase", "win": true, "stars": 3, "defeated": 2, "used": ["caramelo"], "fragments": {"caramelo": 2}}
	eq(LiveOps.on_result(p, win)["fragments"], {}, "sem premium, nada a mais")
	LiveOps.deliver(p, "passe_s1")
	var had := int(p.guardians["caramelo"]["fragments"])
	eq(LiveOps.on_result(p, win)["fragments"], {"caramelo": 2}, "o mesmo tanto a mais")
	eq(int(p.guardians["caramelo"]["fragments"]), had + 2, "somou")
	LiveOps.sync(p, str(Season.seasons()[1]["start"]), [])
	eq(LiveOps.on_result(p, win)["fragments"], {}, "acabou com a temporada")


func test_curingas_completam_a_proxima_estrela() -> void:
	var p := _p()
	p.live.wild = 4
	ok(LiveOps.use_wild(p, "cuca") != "", "carta que não é do jogador")
	p.guardians["caramelo"]["fragments"] = 3
	eq(LiveOps.wild_needed(p, "caramelo"), 4, "usa só o que tem")
	eq(LiveOps.use_wild(p, "caramelo"), "", "usou")
	eq([p.live.wild, int(p.guardians["caramelo"]["fragments"])], [0, 7], "4 viraram fragmento")
	ok(LiveOps.use_wild(p, "caramelo") != "", "sem curingas")
	p.live.wild = 50
	eq(LiveOps.use_wild(p, "caramelo"), "", "completa")
	eq([p.live.wild, int(p.guardians["caramelo"]["fragments"])], [47, 10], "para no que a estrela pede")
	ok(LiveOps.use_wild(p, "caramelo") != "", "não gasta curinga à toa")
	p.guardians["caramelo"]["stars"] = 5
	eq(LiveOps.use_wild(p, "caramelo"), "Já é Ultimate.", "no máximo não usa")


func test_temporada_nova_entrega_o_resto_e_zera_o_xp() -> void:
	var p := _p()
	LiveOps.sync(p, DAY, [])
	LiveOps.deliver(p, "passe_s1")
	p.live.season_xp = Season.xp_per_level() * Season.LEVELS
	var next: Dictionary = Season.seasons()[1]
	eq(LiveOps.sync(p, str(next["start"]), []).size(), Season.LEVELS * 2, "as duas trilhas inteiras")
	eq([p.live.season_id, p.live.season_xp], [str(next["id"]), 0], "temporada nova do zero")
	ok(not p.live.has_premium(), "o passe era da temporada anterior")
	ok(bool(p.guardians["et_varginha"]["unlocked"]), "o convidado ficou do jogador")
	eq(LiveOps.sync(p, DAY, []), [], "relógio voltado não reabre a antiga")
	eq(p.live.season_id, str(next["id"]), "continua na nova")


func test_temporadas_por_data() -> void:
	eq(Season.current("2020-01-01"), {}, "antes da primeira")
	var last: Dictionary = Season.seasons().back()
	eq(Season.current("2030-01-01"), last, "a última fica aberta até existir outra")
	eq(Season.days_left(last, "2030-01-01"), -1, "sem contagem depois do fim")
	eq(Season.days_left(last, str(last["end"])), 1, "último dia conta 1")


# ------------------------------------------------------------------ enfeites e compras

func test_enfeite_por_moedas_e_em_uso() -> void:
	var p := _p()
	p.coins = 119
	eq(LiveOps.buy_cosmetic(p, "lenco_azul"), "Falta 1 moeda.", "falta 1")
	p.coins = 130
	ok(not LiveOps.equip(p, "lenco", "lenco_azul"), "não usa o que não tem")
	eq(LiveOps.buy_cosmetic(p, "lenco_azul"), "", "comprou")
	eq(p.coins, 10, "gastou 120")
	ok(LiveOps.buy_cosmetic(p, "lenco_azul") != "", "não compra de novo")
	ok(LiveOps.buy_cosmetic(p, "lenco_festa") != "", "item de pacote não sai por moedas")
	ok(not LiveOps.equip(p, "moldura", "lenco_azul"), "lugar errado")
	ok(LiveOps.equip(p, "lenco", "lenco_azul"), "usa")
	eq(p.live.using("lenco"), "lenco_azul", "em uso")
	ok(LiveOps.equip(p, "lenco", ""), "volta ao padrão")
	eq(p.live.using("lenco"), "", "padrão")


func test_entrega_de_cada_produto() -> void:
	var p := _p()
	eq(LiveOps.deliver(p, "cuca"), "", "Cuca")
	ok(bool(p.guardians["cuca"]["unlocked"]), "Cuca é do jogador")
	var hints := p.hints
	eq(LiveOps.deliver(p, "pacote_inicial"), "", "pacote inicial")
	eq(p.hints, hints + 10, "10 dicas")
	ok(p.live.owns("lenco_festa") and p.live.owns("moldura_festa"), "enfeites do pacote")
	ok(LiveOps.deliver(p, "pacote_inicial") != "", "produto único não repete")
	eq(p.hints, hints + 10, "nem soma de novo")
	eq(LiveOps.deliver(p, "dicas_10"), "", "dicas")
	eq(LiveOps.deliver(p, "dicas_10"), "", "dicas de novo pode")
	eq(p.hints, hints + 30, "as duas somaram")
	ok(LiveOps.deliver(p, "nada") != "", "produto desconhecido")
	eq(p.coins, 0, "nenhuma compra deu moedas")


func test_nao_vende_dica_que_passaria_do_teto() -> void:
	var p := _p()
	p.hints = 80
	eq(LiveOps.purchase_error(p, "dicas_10"), "", "cabem 10")
	ok(LiveOps.purchase_error(p, "dicas_30").begins_with("Limite de 99 dicas"), "30 não cabem: não vende")
	eq(LiveOps.purchase_error(p, "cuca"), "", "guardião não depende das dicas")


# ------------------------------------------------------------------ perfil

func test_perfil_v6_guarda_tudo() -> void:
	_clean()
	var p := _p()
	LiveOps.sync(p, DAY, ["desafio"])
	LiveOps.claim_gift(p, DAY)
	LiveOps.deliver(p, "passe_s1")
	LiveOps.deliver(p, "apoiador")
	LiveOps.equip(p, "lenco", "lenco_apoiador")
	ok(LiveOps.equip(p, "pelo", "pelo_dourado"), "visual do Apoiador")
	p.live.wild = 12
	p.live.bonus = {"free": 2, "premium": 1}
	p.live.season_xp = 250
	LiveOps.claim_pass(p, "premium", 1)
	LiveOps.on_result(p, {"kind": "fase", "win": true, "stars": 3, "defeated": 5, "used": ["caramelo"]})
	eq(p.save_to(PROFILE), OK, "salvou")
	eq(_saved().live.to_dict(), p.live.to_dict(), "leu igual")
	_clean()


func test_perfil_v5_ganha_as_secoes_novas_sem_perder_nada() -> void:
	_clean()
	var p := _p()
	p.coins = 321
	p.guardians["curupira"]["unlocked"] = true
	p.save_to(PROFILE)
	var cf := ConfigFile.new()
	cf.load(PROFILE)
	cf.set_value("perfil", "versao", 5)
	for section in ["loja", "presente", "missoes", "passe"]:
		cf.erase_section(section)
	for gid in Econ.GUEST_GUARDIANS:
		cf.erase_section_key("guardioes", gid)
	cf.save(PROFILE)
	var res: Dictionary = Profile.load_from(PROFILE, [])
	ok(bool(res["ok"]), "leu a v5")
	var q: Profile = res["profile"]
	eq(q.coins, 321, "moedas")
	ok(bool(q.guardians["curupira"]["unlocked"]), "Curupira continua do jogador")
	eq(q.guardians.size(), Econ.ROSTER.size(), "convidados entram bloqueados")
	eq(q.live.to_dict(), LiveState.new().to_dict(), "loja, presente, missões e passe do zero")
	_clean()


func test_perfil_com_valores_ruins_nao_quebra() -> void:
	var cf := ConfigFile.new()
	cf.set_value("loja", "compras", "não é lista")
	cf.set_value("loja", "enfeites", ["lenco_azul", 7, "lenco_azul"])
	cf.set_value("loja", "em_uso", {"moldura": "lenco_azul", "lenco": "lenco_verde"})
	cf.set_value("presente", "ultimo", "amanhã")
	cf.set_value("presente", "recebidos", -4)
	cf.set_value("missoes", "data", DAY)
	cf.set_value("missoes", "ids", ["vencer", "inventada"])
	cf.set_value("missoes", "feito", {"vencer": 900, "inventada": 1})
	cf.set_value("passe", "xp", "muito")
	cf.set_value("passe", "gratis", [1, 1, 31, "2", 5])
	var s := LiveState.read(cf)
	eq(s.products, [], "compras")
	eq(s.cosmetics, ["lenco_azul"], "enfeites sem repetir")
	eq(s.equipped, {}, "nada em uso no lugar errado nem sem ter")
	eq(s.gift, {"last": "", "count": 0}, "presente")
	eq([s.missions["ids"], s.missions["done"]], [["vencer"], {"vencer": 3}], "missões")
	eq([s.season_xp, s.claimed["free"]], [0, [1, 5]], "passe")


# ------------------------------------------------------------------ porta dos responsáveis

func test_porta_dos_responsaveis() -> void:
	eq(Gate.question(7, 8), "Quanto é sete vezes oito?", "por extenso")
	ok(Gate.is_right(7, 8, "56") and not Gate.is_right(7, 8, "65") and not Gate.is_right(7, 8, ""), "conta")
	var app := _app()
	app.open_shop()
	ok(app.shop_screen.banner.text.contains("nenhuma compra é cobrada"), "aviso de loja de teste")
	(app.shop_screen.buttons["apoiador"] as Button).pressed.emit()
	var gate: Control = app.purchase_gate
	ok(gate.visible, "a porta abre")
	eq(gate.price_label.text, "R$ 14,90", "mostra o preço")
	ok(gate.note_label.visible and gate.note_label.text.contains("nada é cobrado"), "diz que é teste")
	eq(gate.ok_btn.text, "Comprar (teste)", "o botão também")
	ok(gate.ok_btn.disabled, "sem resposta não confirma")
	gate.new_question(3, 3)
	gate.press("8")
	gate.confirm()
	ok(gate.visible and gate.error_label.visible, "errou: continua fechada, com conta nova")
	ok(not app.profile.live.owns("lenco_apoiador"), "nada entregue")
	gate.close()
	(app.shop_screen.buttons["apoiador"] as Button).pressed.emit()
	_answer(app)
	ok(app.profile.live.owns("lenco_apoiador"), "acertou: entregue")
	ok(_saved().live.products.has("apoiador"), "e salvo")
	_close(app)


func test_sem_provedor_a_loja_nao_vende() -> void:
	var app := _app(true, [])
	app.open_shop()
	var got := []
	app.buy_product("apoiador", func(done: bool, msg: String): got.append_array([done, msg]))
	eq(got, [false, "A loja não está disponível agora."], "recusa")
	ok(not app.purchase_gate.visible, "nem abre a porta")
	_close(app)


func test_restaurar_so_devolve_produto_unico_e_uma_vez() -> void:
	var app := _app()
	var hints: int = app.profile.hints
	app._on_purchases_restored(["cuca", "apoiador", "dicas_30", "passe_s1", "nada"])
	eq(app.restored_count, 3, "Cuca, Apoiador e passe")
	eq(app.profile.hints, hints, "dica gasta não volta")
	app._on_purchases_restored(["cuca", "apoiador", "passe_s1"])
	eq(app.restored_count, 0, "de novo: nada a somar")
	_close(app)


# ------------------------------------------------------------------ telas

func test_demo_nao_tem_loja_passe_missoes_nem_convidados() -> void:
	LevelLoader.launch_override = 1
	var app := _app(true, ["lancamento", "android"])
	ok(not app.live_on(), "desligado")
	for node: Control in [app.home.shop_btn, app.home.pass_btn, app.home.live_row]:
		ok(not node.is_visible_in_tree(), "%s escondido" % node.name)
	ok(range(app.levels.size()).all(func(i): return not app.is_guest(i)), "nenhuma fase de convidado")
	eq(app.profile.live.to_dict(), LiveState.new().to_dict(), "nada anda por trás")
	app.play_level(0)
	UiDriver.place(app.game, Rules.solve(app.levels[0], 1)["example"])
	app.game.resolve()
	eq(app.profile.live.to_dict(), LiveState.new().to_dict(), "nem depois de vencer")
	_close(app)


func test_inicio_do_dia_grava_missoes_e_temporada_uma_vez() -> void:
	var app := _app()
	eq(_saved().live.missions["date"], DAY, "missões gravadas")
	eq(_saved().live.season_id, "s1", "temporada gravada")
	var before := FileAccess.get_file_as_string(PROFILE)
	app.open_home()
	eq(FileAccess.get_file_as_string(PROFILE), before, "abrir de novo não muda o arquivo")
	eq(app.home.missions_btn.text, "Missões (1)", "o presente espera")
	app.open_missions()
	app.missions_screen.claim_gift()
	eq(app.profile.coins, 10, "presente do 1º dia")
	app.open_home()
	eq(app.home.missions_btn.text, "Missões", "nada esperando")
	_close(app)


func test_vencer_uma_fase_anda_o_passe_so_na_primeira_vez() -> void:
	var app := _app()
	for i in 2:
		app.play_level(0)
		UiDriver.place(app.game, Rules.solve(app.levels[0], 1)["example"])
		app.game.resolve()
	eq(app.profile.live.season_xp, Season.XP_NEW_STAGE, "a segunda vitória não rende")
	eq(_saved().live.season_xp, Season.XP_NEW_STAGE, "gravado")
	_close(app)


func test_passe_na_tela_recebe_e_compra() -> void:
	var app := _app()
	app.profile.live.season_xp = Season.xp_per_level() * 2
	app.open_pass()
	eq(app.pass_screen.cells.size(), Season.LEVELS * 2, "60 recompensas")
	ok(app.pass_screen.premium_btn.text.contains(Shop.PRICE_UNSET), "preço do passe em aberto: %s" % app.pass_screen.premium_btn.text)
	app.pass_screen.claim_all()
	eq(app.profile.live.claimed["free"], [1, 2], "recebeu os grátis")
	app.pass_screen.buy_premium()
	ok(app.purchase_gate.visible, "passe também passa pela porta")
	_answer(app)
	ok(app.profile.live.has_premium(), "premium aberto")
	app.pass_screen.claim_all()
	eq(app.profile.live.claimed["premium"], [1, 2], "e os níveis já passados")
	_close(app)


func test_fragmento_em_dobro_e_curinga_nas_telas() -> void:
	var app := _app()
	LiveOps.deliver(app.profile, "passe_s1")
	app.play_level(0)
	UiDriver.place(app.game, Rules.solve(app.levels[0], 1)["example"])
	app.game.resolve()
	ok(app.game.overlay_text.text.contains("em dobro"), "o painel avisa: %s" % app.game.overlay_text.text)
	var got := int(app.profile.guardians["caramelo"]["fragments"])
	ok(got > 0 and got % 2 == 0, "fragmentos em dobro: %d" % got)
	eq(int(_saved().guardians["caramelo"]["fragments"]), got, "gravado")
	app.profile.live.wild = 100
	app.open_guardians()
	app.guardians_screen.open_card("caramelo")
	ok(app.guardians_screen.wild_btn.visible, "botão na carta")
	app.guardians_screen.wild_btn.pressed.emit()
	eq(app.profile.live.wild, 100 - (10 - got), "gastou só o que faltava")
	ok(not app.guardians_screen.wild_btn.visible, "some quando a estrela está pronta")
	app.guardians_screen.open_card("cuca")
	ok(not app.guardians_screen.wild_btn.visible, "não aparece em carta que não é do jogador")
	_close(app)
	LevelLoader.launch_override = 1
	app = _app(true, ["lancamento"])
	app.profile.live.wild = 5
	app.open_guardians()
	app.guardians_screen.open_card("caramelo")
	ok(not app.guardians_screen.wild_btn.visible, "a demo não tem curinga")
	_close(app)


func test_visual_e_borda_aparecem_so_no_jogo_completo() -> void:
	var app := _app()
	app.profile.live.cosmetics = ["pelo_varginha", "borda_luzes"]
	app.open_shop()
	app.shop_screen.show_tab("enfeites")
	app.shop_screen.buttons["pelo:pelo_varginha"].pressed.emit()
	app.shop_screen.buttons["borda:borda_luzes"].pressed.emit()
	eq([Looks.coat, Looks.border], ["pelo_varginha", "borda_luzes"], "em uso")
	app.open_guardians()
	app.guardians_screen.open_card("caramelo")
	ok(app.guardians_screen.big_card._nodes.has("BordaEnfeite"), "borda na carta")
	Looks.apply(app.profile.live, false)
	eq([Looks.coat, Looks.border], ["", ""], "sem loja, tudo no padrão")
	_close(app)


func test_enfeite_aparece_no_tabuleiro_sem_mudar_a_fase() -> void:
	var app := _app()
	var ex: Array = Rules.solve(app.levels[0], 1)["example"]
	app.play_level(0)
	UiDriver.place(app.game, ex)
	app.game.resolve()
	var plain: Array = [app.game.overlay_title.text, app.profile.guardians["caramelo"]["fragments"]]
	app.profile.stars.erase(app.levels[0]["id"])
	app.profile.guardians["caramelo"]["fragments"] = 0
	app.profile.live.cosmetics = ["pelo_boi", "lenco_azul", "borda_corda", "moldura_jade", "vitoria_confete", "fundo_rio"]
	for id in app.profile.live.cosmetics:
		ok(LiveOps.equip(app.profile, Cosmetics.item(id)["slot"], id), "usa " + id)
	app.open_home()
	app.play_level(0)
	UiDriver.place(app.game, ex)
	app.game.resolve()
	eq([app.game.overlay_title.text, app.profile.guardians["caramelo"]["fragments"]], plain, "mesmo resultado e mesma recompensa")
	_close(app)


# ------------------------------------------------------------------ Convidados

func test_vinte_fases_de_convidados_validas() -> void:
	var by_guest := {}
	for lv in LevelLoader.load_chapter("res://data/levels/convidados"):
		ok(not lv.has("error"), "%s carrega" % lv.get("id"))
		by_guest[lv["guest"]] = int(by_guest.get(lv["guest"], 0)) + 1
		ok((lv["hand"] as Array).has(lv["guest"]), "%s tem o convidado na mão" % lv["id"])
		if lv["guest"] == "cuca":
			eq(Validate.cuca_tags(lv), [], "%s: a Cuca é outra rota, nunca a única (RULES 10.9)" % lv["id"])
	eq(by_guest, {"et_varginha": 5, "caipora": 5, "boi_bumba": 5, "cuca": 5}, "5 de cada")


func test_convidados_abrem_depois_da_mata_e_em_ordem() -> void:
	var app := _app()
	var first: int = app.guest_start
	ok(not app.is_open(first), "fechado no começo")
	app.profile.stars[app.chapter_last_ids()[1]] = 1
	app.open_due_chapters()
	ok(app.guests_unlocked() and app.is_open(first), "A Mata abre a 1ª")
	ok(not app.is_open(first + 1), "a 2ª espera a 1ª")
	var hand_before: Array = app.profile.liberadas.duplicate()
	app.play_level(first)
	UiDriver.place(app.game, Rules.solve(app.levels[first], 1)["example"])
	app.game.resolve()
	ok(app.is_open(first + 1), "venceu: a 2ª abre")
	eq(app.profile.liberadas, hand_before, "a campanha não muda")
	eq(app.profile.live.season_xp, Season.XP_NEW_STAGE, "vale XP")
	var gid: String = app.guest_of(first)
	eq(app.profile.guardians[gid]["fragments"], 3, "3 estrelas: 3 fragmentos do convidado")
	_close(app)


func test_convidado_fica_do_jogador_com_dez_fragmentos_e_a_cuca_nao() -> void:
	var p := _p()
	LiveOps.grant(p, {"fragments": {"caipora": 9, "cuca": 50}})
	ok(not bool(p.guardians["caipora"]["unlocked"]), "com 9 ainda não")
	eq(LiveOps.grant(p, {"fragments": {"caipora": 1}}), ["caipora"], "com 10, sim")
	ok(not bool(p.guardians["cuca"]["unlocked"]), "a Cuca só pela loja")
	eq(LiveOps.grant(p, {"guardian": "boi_bumba"}), ["boi_bumba"], "pelo passe")
	LiveOps.grant(p, {"guardian": "boi_bumba"})
	eq(p.guardians["boi_bumba"]["fragments"], Rewards.OWNED_GUARDIAN_FRAGMENTS, "repetido vira fragmentos")


func test_textos_das_recompensas() -> void:
	eq(Rewards.text({"coins": 1, "hints": 2}), "1 moeda + 2 dicas", "singular e plural")
	eq(Rewards.text({"fragments": {"iara": 1, "saci": 3}}), "1 fragmento da Iara + 3 fragmentos do Saci", "de quem")
	eq(Rewards.text({"cosmetics": ["lenco_azul"]}), "Lenço azul", "nome do enfeite")
	eq([Rewards.text({"wild": 1}), Rewards.text({"wild": 5})], ["1 curinga", "5 curingas"], "curingas")
	ok(Rewards.error_of({"vidas": 3}) != "" and Rewards.error_of({}) != "", "recompensa ruim é recusada")


func test_previa_conta_com_o_boi_e_avisa() -> void:
	var app := _app()
	app.settings.debug = true
	app.play_level(app.levels.find_custom(func(lv): return lv["id"] == "bb-1"))
	var ex: Array = Rules.solve(app.game.level, 1)["example"]
	var saci: Array = ex.filter(func(p): return p["type"] == "saci")
	app.game.board.placements = ex.duplicate(true)
	var with_boi: Dictionary = app.game.board.preview_alone(saci[0], 1)
	app.game.board.placements = saci.duplicate(true)
	var alone: Dictionary = app.game.board.preview_alone(saci[0], 1)
	var dmg := func(r: Dictionary) -> int:
		return r["events"].filter(func(ev): return ev["kind"] == "hit").map(func(ev): return int(ev["dmg"])).max()
	eq([dmg.call(alone), dmg.call(with_boi)], [1, 2], "o +1 da roda aparece na prévia")
	app.game.board.preview = with_boi
	ok(app.game.board.preview_helped(), "legenda com ajuda")
	app.game.board.preview = alone
	ok(not app.game.board.preview_helped(), "legenda de sempre")
	_close(app)

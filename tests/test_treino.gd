extends "res://tests/base_test.gd"
## P32b — Treino (docs/PROGRESSAO.md §21). Os 14 casos de §21.12, na ordem.
## A API nova é acessada por nome (call/has_method) para o arquivo carregar antes do código.
##
## API esperada além do que o §21.11 lista:
##   tools/validate_levels.gd
##     static func min_stars_error(path := LevelLoader.MIN_STARS_PATH) -> String
##   (a checagem de hoje, `_min_stars_error`, tornada estática e com caminho trocável)

const UiDriver = preload("res://tools/ui_driver.gd")
const Kit = preload("res://scripts/ui/ui_kit.gd")
const Econ = preload("res://scripts/progress/economy.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const HomeData = preload("res://scripts/ui/home_data.gd")

const PROFILE := "user://teste_treino_perfil.cfg"
const SETTINGS := "user://teste_treino_ajustes.cfg"
const LEGACY := "user://teste_treino_legado.cfg"
const KEYS := "user://teste_treino_capitulos.json"
const VALIDATOR := "res://tools/validate_levels.gd"
const DAY := "2027-01-04"
const UNFINISHED := "o teste não chegou ao fim (erro de execução)"
const LOCK_MATA := "Vença A Mata na campanha para abrir o Modo Infinito."

## SHA-256 do texto (com LF) de cada fase do cap0 antes do P32b.
const CAP0_HASHES := {
	"p01": "56c47dd888cb295c68a64d54cb3a51506b194c2bf3fae47176d6232577f441f6",
	"p02": "e1e2202e0b2fc4d9ac40217c902d3d1ed28e048fd070af7ee4576d437f8080b3",
	"p03": "5f299f84ba78cc54bc6b656c39f9f21473800a67e876d3d57da1931045b83fbe",
	"p04": "08d34f140c1ba4c90c672e0613b4d10a01a8d7fd11e0ad899cb1f630c589f290",
	"p05": "7def26b576cd079af7eb9a555c67fe630d87c0c86e90fa88821c96f28bb0958a",
	"p06": "833beba977f6dd973f4273a50bc8d6a4a9fc9895c30369c126f6447dad294c6c",
	"p07": "29edebf6d59110917e38043d5fcf11100434112c01d8ae49ea47a05e15e5ab78",
	"p08": "658a3a39f31a1a7333a3edbb911e63b26d3eb9a1d3127657bae733d740b0caa7",
	"p09": "81a2efea8364b9abdb31af1c53e51ff4ad6c65580d74268e56af489421311695",
	"p10": "91fcf0f8795af192e1c2a18517014cf76f65b62166ca780264e90eab1d690bf7",
}


# ------------------------------------------------------------------ apoio

func _begin() -> void:
	erros.append(UNFINISHED)


func _end() -> void:
	erros.erase(UNFINISHED)


func _erase(path: String) -> void:
	if FileAccess.file_exists(path):
		DirAccess.remove_absolute(path)


func _clean() -> void:
	for f in [PROFILE, SETTINGS, LEGACY, KEYS]:
		_erase(f)


func _write(path: String, text: String) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(text)
	f.close()


## Abre o jogo com caminhos isolados. `clean = false` mantém os arquivos já gravados.
func _app(clean := true) -> Control:
	if clean:
		_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	app.today_override = DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


func _ids_do_jogo() -> Array:
	return LevelLoader.load_game().map(func(lv): return str(lv["id"]))


## Perfil gravado no arquivo (lido sem passar pela interface).
func _saved() -> Profile:
	var p: Profile = Profile.load_from(PROFILE, _ids_do_jogo(), LEGACY)["profile"]
	return p


func _unlocked(p: Profile) -> Array:
	return Econ.GUARDIAN_ORDER.filter(func(gid): return bool(p.guardians[gid]["unlocked"]))


func _index_of(app: Control, id: String) -> int:
	for i in app.levels.size():
		if app.levels[i]["id"] == id:
			return i
	ok(false, "fase %s não achada" % id)
	return -1


## Libera a fase, joga a solução pré-calculada pela interface e resolve.
func _win(app: Control, id: String) -> void:
	var i := _index_of(app, id)
	if not app.profile.liberadas.has(id):
		app.profile.liberadas.append(id)
	app.play_level(i)
	var sol: Array = HintExamples.load_all()[id]
	UiDriver.place(app.game, sol)
	app.game.resolve()
	ok(app.game.overlay_title.text.contains("★"), "%s vencida" % id)


func _unlock_lines(text: String) -> Array:
	return Array(text.split("\n")).filter(
		func(l): return l.ends_with("desbloqueado!") or l.ends_with("desbloqueada!"))


func _result(id: String, used: Array) -> Dictionary:
	return {
		"id": id, "mode": "progressao", "win": true, "stars": 3, "best_stars": 0,
		"used": used, "gold": 0, "best_gold": 0,
	}


## P52 (PROGRESSAO §23): faixas dos capítulos e botão do Treino da trilha, de baixo para cima
## (a trilha cresce para cima: o Treino fica no pé, abaixo do Cap. 1).
func _on_screen(app: Control) -> Array:
	var shown: Array = app.trail.banner_labels.values()
	shown.append(app.trail.treino_btn)
	shown.sort_custom(func(a, b): return a.position.y > b.position.y)
	return shown


func _by_books(app: Control, books: Array) -> Array:
	return books.map(func(b): return app.trail.treino_btn if b == 0 else app.trail.banner_labels.get(b))


## Capítulos cuja faixa está em destaque (GoldLabel: o do token do Caramelo).
func _highlighted(app: Control) -> Array:
	var out: Array = []
	for b in app.trail.banner_labels:
		if (app.trail.banner_labels[b] as Label).theme_type_variation == StringName(Kit.GOLD):
			out.append(b)
	return out


## Todo texto visível (Label, RichTextLabel e Button) sob `root`.
func _texts(root: Node, out: PackedStringArray = PackedStringArray()) -> String:
	_collect(root, out)
	return "\n".join(out)


func _collect(n: Node, out: PackedStringArray) -> void:
	if n.is_queued_for_deletion() or (n is CanvasItem and not (n as CanvasItem).visible):
		return
	if n is Label:
		out.append((n as Label).text)
	elif n is RichTextLabel:
		out.append((n as RichTextLabel).get_parsed_text())
	elif n is Button:
		out.append((n as Button).text)
	for c in n.get_children():
		_collect(c, out)


# ------------------------------------------------------------------ caso 1

func test_perfil_novo_oferece_c1_01_primeiro() -> void:
	_begin()
	var app := _app()
	eq(app.profile.liberadas, ["p01", "c1-01"], "p01 e c1-01 liberadas")
	ok(FileAccess.file_exists(PROFILE), "perfil salvo ao abrir")
	if FileAccess.file_exists(PROFILE):
		eq(_saved().liberadas, ["p01", "c1-01"], "salvo com a Mata aberta")
	eq(_unlocked(app.profile), ["caramelo"], "só o Caramelo")
	app.open_chapters()
	var shown := _on_screen(app)
	eq(shown, _by_books(app, [0, 1, 2, 3]), "ordem na trilha (de baixo para cima): Treino, Cap. 1, 2, 3")
	var mata: Label = app.trail.banner_labels[1]
	eq(mata.text, "Cap. 1 · A Mata\n0/20 fases · 0/60 ★", "texto do Cap. 1")
	ok(not app.trail.chapter_locked(1), "Cap. 1 ativo")
	eq(_highlighted(app), [1], "só o Cap. 1 é destacado")
	var rio: Label = app.trail.banner_labels[2]
	eq(rio.text, "Cap. 2 · O Rio\nbloqueado", "texto do Cap. 2")
	ok(app.trail.chapter_locked(2), "Cap. 2 desativado")
	var treino: Button = app.trail.treino_btn
	eq(treino.text, "Treino\n0/10 fases · 0/30 ★", "texto do Treino")
	ok(not treino.disabled, "Treino ativo")
	app.open_levels(1)
	eq(app.current, "trail", "o Cap. 1 abre a trilha")
	eq(app.trail.node_state("c1-01"), "atual", "c1-01 aberta")
	eq(app.trail.node_state("c1-02"), "bloqueada", "c1-02 fechada")
	_close(app)
	_end()


func test_treino_nunca_e_o_botao_destacado() -> void:
	_begin()
	var app := _app()
	app.set_mode("teste")
	app.open_chapters()
	# P52: o destaque segue o token, que lê o perfil salvo (o Teste não muda o perfil, PROGRESSAO §12 e §23.2)
	eq(_highlighted(app), [1], "tudo aberto: o capítulo do token, nunca o Treino")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 2

func test_treino_abre_e_joga_p01_a_p10() -> void:
	_begin()
	var app := _app()
	app.open_chapters()
	app.trail.treino_btn.pressed.emit()
	eq(app.current, "levels", "Treino abre")
	eq(app.level_list.title_label.text, "Treino", "título da lista")
	ok(not (app.level_list.buttons[0] as Button).disabled, "p01 aberta")
	ok((app.level_list.buttons[1] as Button).disabled, "p02 fechada")
	var energy: int = app.profile.energy
	var anchor: int = app.profile.energy_anchor
	eq(app.profile.hints, 3, "3 dicas no começo")
	var announced: Array = []
	for i in 10:
		var id := "p%02d" % (i + 1)
		app.play_level(i)
		eq(app.current, "game", id + " abriu sem forçar a liberação")
		eq(app.game.level["id"], id, "índice %d é a %s" % [i, id])
		if i == 0:
			ok(app.game.title_label.text.begins_with("Treino · Fase 1\n"),
				"título da tela de jogo: " + app.game.title_label.text)
		var sol: Array = Rules.solve(app.game.level, 1)["example"]
		UiDriver.place(app.game, sol)
		app.game.resolve()
		ok(app.game.overlay_title.text.contains("★"), id + " vencida")
		announced.append_array(_unlock_lines(app.game.overlay_text.text))
		if i < 9:
			var next := "p%02d" % (i + 2)
			ok(app.profile.liberadas.has(next), "%s libera %s" % [id, next])
	ok(app.game.overlay_text.text.contains("+1 dica"), "dica de última fase: " + app.game.overlay_text.text)
	eq(app.profile.hints, 4, "saldo 3 -> 4")
	# Pelos fragmentos (§5.3), Saci e Iara chegam a 10 antes da p10; cada linha sai uma vez.
	announced.sort()
	eq(announced, ["Iara desbloqueada!", "Saci desbloqueado!"], "cada um anunciado uma vez")
	eq(_unlocked(app.profile), ["caramelo", "saci", "iara"], "donos ao fim do Treino")
	eq(app.profile.energy, energy, "energia não muda")
	eq(app.profile.energy_anchor, anchor, "âncora não muda")
	app.game.next_level()
	eq(app.game.level["id"], "c1-01", "Próxima fase depois da p10 abre c1-01")
	_close(app)
	_end()


func test_vencer_p10_da_saci_e_iara() -> void:
	var p := Profile.fresh("p01")
	var ret: Dictionary = p.record_result(_result("p10", ["caramelo"]), "c1-01", 0)
	eq(ret.get("unlocked"), ["saci", "iara"], "linha 0 da tabela")
	eq(ret.get("hints"), 1, "+1 dica")


func test_voltar_da_fase_do_treino_passa_pela_lista_e_pelos_capitulos() -> void:
	_begin()
	var app := _app()
	app.open_chapters()
	app.open_levels(0)
	app.play_level(0)
	app.go_back()
	eq(app.current, "levels", "fase -> lista")
	eq(app.level_list.title_label.text, "Treino", "lista do Treino")
	app.go_back()
	eq(app.current, "trail", "lista -> Trilha")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 3
# Regressão: passa hoje.

func test_perfil_antigo_com_o_prototipo_vencido_fica_identico() -> void:
	_begin()
	_clean()
	var p := Profile.fresh("p01")
	p.liberadas = ["p01", "p02", "p03", "p04", "p05", "p06", "p07", "p08", "p09", "p10", "c1-01", "c1-02"]
	for i in 10:
		p.stars["p%02d" % (i + 1)] = 3
	p.coins = 412
	p.hints = 4
	p.guardians["saci"]["unlocked"] = true
	p.guardians["iara"]["unlocked"] = true
	p.save_to(PROFILE)
	# comentário que um novo save apagaria
	_write(PROFILE, FileAccess.get_file_as_string(PROFILE) + "\n; marca-do-teste\n")
	var expected: Dictionary = p.to_dict()
	HomeData.shop_override = 0  # missões e temporada novas gravam o perfil: test_ao_vivo.gd
	var app := _app(false)
	HomeData.shop_override = -1
	eq(app.profile.to_dict(), expected, "perfil idêntico ao gravado")
	ok(FileAccess.get_file_as_string(PROFILE).contains("marca-do-teste"), "nada salvo de novo")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 4

func test_perfil_antigo_no_meio_do_prototipo_ganha_so_c1_01() -> void:
	_begin()
	_clean()
	var p := Profile.fresh("p01")
	p.liberadas = ["p01", "p02", "p03", "p04", "p05"]
	p.stars = {"p01": 3, "p02": 2, "p03": 1, "p04": 3}
	p.coins = 90
	p.guardians["saci"]["fragments"] = 9
	p.save_to(PROFILE)
	var expected: Dictionary = p.to_dict()
	expected["liberadas"] = ["p01", "p02", "p03", "p04", "p05", "c1-01"]
	HomeData.shop_override = 0
	var app := _app(false)
	HomeData.shop_override = -1
	eq(app.profile.to_dict(), expected, "só liberadas muda, com c1-01 no fim")
	eq(_saved().to_dict(), expected, "gravado")
	eq(app.home.msg_label.text, "", "sem mensagem")
	_win(app, "p05")
	ok(app.profile.liberadas.has("p06"), "o Treino continua de onde parou")
	_close(app)
	_end()


func test_legado_v0_no_meio_do_prototipo_tambem_ganha_c1_01() -> void:
	_begin()
	_clean()
	var cf := ConfigFile.new()
	cf.set_value("progresso", "liberada", 4)
	cf.set_value("estrelas", "0", 3)
	cf.save(LEGACY)
	var app := _app(false)
	eq(app.profile.liberadas, ["p01", "p02", "p03", "p04", "p05", "c1-01"], "cadeia de hoje + c1-01")
	eq(app.profile.stars, {"p01": 3}, "estrelas mantidas")
	eq(_saved().liberadas, app.profile.liberadas, "gravado")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 5

func test_saci_vem_com_c1_20_sem_treino() -> void:
	_begin()
	var app := _app()
	_win(app, "c1-20")
	eq(_unlock_lines(app.game.overlay_text.text),
		["Saci desbloqueado!", "Batatão desbloqueado!", "Boitatá desbloqueado!"], "três linhas, nesta ordem")
	eq(_unlocked(app.profile), ["caramelo", "saci", "batatao", "boitata"], "Iara bloqueada, Curupira emprestado")
	_close(app)
	_end()


func test_iara_vem_com_c2_20_sem_treino() -> void:
	var p := Profile.fresh("p01")
	var first: Dictionary = p.record_result(_result("c1-20", ["caramelo"]), "c2-01", 1)
	eq(first.get("unlocked"), ["saci", "batatao", "boitata"], "c1-20")
	eq(p.guardians["iara"]["unlocked"], false, "Iara ainda bloqueada")
	eq(p.guardians["curupira"]["unlocked"], false, "Curupira emprestado")
	var second: Dictionary = p.record_result(_result("c2-20", ["caramelo"]), "c3-01", 2)
	eq(second.get("unlocked"), ["iara", "cobra", "boto", "galafuz"], "c2-20")


# ------------------------------------------------------------------ caso 6

func test_quem_fez_o_treino_nao_recebe_saci_e_iara_duas_vezes() -> void:
	var p := Profile.fresh("p01")
	p.record_result(_result("p10", ["caramelo"]), "c1-01", 0)
	var first: Dictionary = p.record_result(_result("c1-20", ["caramelo"]), "c2-01", 1)
	eq(first.get("unlocked"), ["batatao", "boitata"], "Saci já era seu")
	var second: Dictionary = p.record_result(_result("c2-20", ["caramelo"]), "c3-01", 2)
	eq(second.get("unlocked"), ["cobra", "boto", "galafuz"], "Iara já era sua")


func test_saci_ganho_por_fragmentos_nao_e_anunciado_na_c1_20() -> void:
	var p := Profile.fresh("p01")
	p.guardians["saci"]["fragments"] = 9
	var before: Dictionary = p.record_result(_result("c1-04", ["saci"]), "c1-05", -1)
	eq(before.get("unlocked"), ["saci"], "10+ fragmentos")
	var ret: Dictionary = p.record_result(_result("c1-20", ["caramelo"]), "c2-01", 1)
	eq(ret.get("unlocked"), ["batatao", "boitata"], "sem repetir o Saci")


# ------------------------------------------------------------------ caso 7

func test_tabela_de_desbloqueio_inteira() -> void:
	eq(Econ.unlocks_after(0), ["saci", "iara"], "Treino")
	eq(Econ.unlocks_after(1), ["saci", "batatao", "boitata"], "A Mata")
	eq(Econ.unlocks_after(2), ["iara", "cobra", "boto", "galafuz"], "O Rio")
	eq(Econ.unlocks_after(3), ["mula", "lobisomem", "mae_de_ouro"], "O Interior")
	var all: Array = ["caramelo"]
	for c in [1, 2, 3]:
		for gid in Econ.unlocks_after(c):
			if not all.has(gid):
				all.append(gid)
	all.append_array(Econ.PAID_GUARDIANS)
	all.sort()
	var expected: Array = Econ.GUARDIAN_ORDER.duplicate() + ["cuca"]
	expected.sort()
	eq(all, expected, "o caminho principal + pagos = os 12 e a Cuca")
	for gid in ["et_varginha", "caipora", "boi_bumba"]:
		ok(not all.has(gid), gid + " vem das fases dos Convidados, não da campanha")


# ------------------------------------------------------------------ caso 8
# Regressão: passa hoje.

func test_desafio_e_infinito_abrem_como_antes() -> void:
	_begin()
	var app := _app()
	app.open_daily()
	eq(app.current, "game", "Desafio abre")
	ok(app.game.daily_mode, "modo desafio")
	eq(app.game.daily_date, DAY, "o da data")
	app.go_back()
	var energy: int = app.profile.energy
	app.open_infinite()
	eq(app.current, "home", "Infinito trancado no perfil novo")
	eq(app.home.msg_label.text, LOCK_MATA, "mensagem")
	eq(app.profile.energy, energy, "não gasta")
	app.profile.stars["p10"] = 3
	app.home.set_msg("")
	app.open_infinite()
	eq(app.current, "home", "o Treino não abre o Infinito")
	eq(app.home.msg_label.text, LOCK_MATA, "mesma mensagem")
	eq(app.profile.energy, energy, "não gasta")
	app.profile.stars.erase("p10")
	app.profile.stars["c1-20"] = 3
	app.open_infinite()
	eq(app.current, "game", "c1-20 sem Treino abre")
	eq(app.game.title_label.text, "Infinito · Fase 1", "fase 1")
	eq(app.profile.energy, energy - 1, "gasta 1")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 9

func test_lancamento_desligado_mostra_treino_depois_dos_tres_capitulos() -> void:
	_begin()
	LevelLoader.launch_override = 0
	var chapters: Array = LevelLoader.game_chapters()
	eq(chapters.map(func(c): return c["name"]), ["Treino", "A Mata", "O Rio", "O Interior"], "nomes")
	eq(LevelLoader.load_game().size(), 70, "70 fases")
	var app := _app()
	app.open_chapters()
	eq(app.trail.banner_labels.size(), 3, "3 faixas")
	ok(app.trail.treino_btn != null and app.trail.treino_btn.visible, "botão do Treino visível")
	ok(not app.trail.sandbox_btn.visible, "sem Debug: sem Sandbox")
	eq(_on_screen(app), _by_books(app, [0, 1, 2, 3]), "Treino, Cap. 1, 2, 3")
	var heads: Array = _on_screen(app).map(func(b): return b.text.get_slice("\n", 0))
	eq(heads, ["Treino", "Cap. 1 · A Mata", "Cap. 2 · O Rio", "Cap. 3 · O Interior"], "cabeçalhos")
	app.settings.debug = true
	app.open_chapters()
	eq(app.trail.banner_labels.size(), 3, "3 faixas")
	ok(app.trail.treino_btn != null and app.trail.treino_btn.visible, "botão do Treino visível")
	ok(app.trail.sandbox_btn.visible, "Sandbox no Debug")
	eq(_on_screen(app), _by_books(app, [0, 1, 2, 3]), "a ordem da trilha não muda")
	_close(app)
	LevelLoader.launch_override = -1
	_end()


func test_lancamento_ligado_mantem_o_treino() -> void:
	_begin()
	LevelLoader.launch_override = 1
	var chapters: Array = LevelLoader.game_chapters()
	eq(chapters.map(func(c): return c["name"]), ["Treino", "A Mata", "O Rio"], "nomes")
	eq(LevelLoader.load_game().size(), 50, "50 fases")
	var app := _app()
	eq(app.profile.liberadas, ["p01", "c1-01"], "perfil novo")
	eq(app.chapter_last_ids(), ["p10", "c1-20", "c2-20"], "últimas fases")
	app.open_chapters()
	eq(_on_screen(app), _by_books(app, [0, 1, 2]), "Treino, Cap. 1, Cap. 2")
	var heads: Array = _on_screen(app).map(func(b): return b.text.get_slice("\n", 0))
	eq(heads, ["Treino", "Cap. 1 · A Mata", "Cap. 2 · O Rio"], "cabeçalhos")
	_close(app)
	LevelLoader.launch_override = -1
	_end()


# ------------------------------------------------------------------ caso 10
# Regressão: passa hoje (test_golden e test_prototipo cobrem o resto).

func test_fases_do_cap0_nao_mudam() -> void:
	for id in CAP0_HASHES:
		var path := "res://data/levels/cap0_prototipo/%s.json" % id
		var text := FileAccess.get_file_as_string(path).replace("\r\n", "\n")
		eq(text.sha256_text(), str(CAP0_HASHES[id]), id + " com os mesmos bytes")
	var files: Array = Array(DirAccess.get_files_at("res://data/levels/cap0_prototipo")).filter(
		func(f): return f.ends_with(".json"))
	eq(files.size(), 10, "10 fases")
	var levels := LevelLoader.load_game()
	for i in 10:
		eq(str(levels[i]["id"]), "p%02d" % (i + 1), "posição %d" % i)
		eq(int(levels[i]["book"]), 0, "book 0")


# ------------------------------------------------------------------ caso 11

func test_chave_de_estrelas_nao_fecha_a_mata_e_continua_valendo_no_rio() -> void:
	_begin()
	var app := _app()
	app.min_stars = [0, 10, 50, 0]
	app.profile.liberadas = ["p01"]
	app.open_due_chapters()
	eq(app.profile.liberadas, ["p01", "c1-01"], "o 10 de cap1_mata não vale")
	app.open_chapters()
	ok(not app.trail.chapter_locked(1), "Cap. 1 aberto")
	# 18 x 2★ + 1 x 1★ = 37; a c1-20 com 3★ leva a 40
	for i in range(1, 20):
		app.profile.stars["c1-%02d" % i] = 2
	app.profile.stars["c1-19"] = 1
	_win(app, "c1-20")
	var text: String = app.game.overlay_text.text
	ok(text.contains("Faltam 10 ★ em A Mata para abrir O Rio."), "aviso do que falta: " + text)
	ok(not text.contains("Capítulo aberto: A Mata!"), "nunca anuncia A Mata: " + text)
	ok(not app.profile.liberadas.has("c2-01"), "Cap. 2 fechado")
	app.open_chapters()
	var rio: Label = app.trail.banner_labels[2]
	eq(rio.text, "Cap. 2 · O Rio\n★ 40/50 para abrir", "texto da chave")
	ok(app.trail.chapter_locked(2), "desativado")
	_close(app)
	_end()


func test_vitoria_nunca_anuncia_a_mata_como_capitulo_aberto() -> void:
	_begin()
	var app := _app()
	app.min_stars = [0, 1, 0, 0]
	_win(app, "p10")
	ok(not app.game.overlay_text.text.contains("Capítulo aberto"),
		"A Mata já estava aberta: " + app.game.overlay_text.text)
	ok(not app.game.overlay_text.text.contains("para abrir"), "sem aviso de estrelas")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 12

func test_validador_so_aceita_cap1_mata_com_zero() -> void:
	var script: GDScript = load(VALIDATOR)
	var names: Array = script.get_script_method_list().map(func(m): return m["name"])
	if not names.has("min_stars_error"):
		ok(false, "validate_levels.gd sem a static func min_stars_error(path)")
		return
	_write(KEYS, "{\"format\": 1, \"min_stars\": {\"cap1_mata\": 3, \"cap2_rio\": 0, \"cap3_interior\": 0}}")
	eq(script.call("min_stars_error", KEYS), "cap1_mata não tem efeito (A Mata abre sempre); use 0",
		"cap1_mata 3 reprova")
	_write(KEYS, "{\"format\": 1, \"min_stars\": {\"cap1_mata\": 0, \"cap2_rio\": 3, \"cap3_interior\": 0}}")
	eq(script.call("min_stars_error", KEYS), "", "os outros capítulos continuam aceitando mínimo")
	eq(script.call("min_stars_error", "res://data/capitulos.json"), "", "arquivo de hoje passa")
	_erase(KEYS)


# ------------------------------------------------------------------ caso 13

func test_ensure_open_so_acrescenta_o_que_falta() -> void:
	var p := Profile.fresh("a1")
	if not p.has_method("ensure_open"):
		ok(false, "Profile sem ensure_open")
		return
	var expected: Dictionary = p.to_dict()
	expected["liberadas"] = ["a1", "b1", "c1"]
	eq(Array(p.call("ensure_open", ["b1", "a1", "c1"])), ["b1", "c1"], "devolve os acrescentados")
	eq(p.liberadas, ["a1", "b1", "c1"], "no fim, na ordem pedida")
	eq(p.to_dict(), expected, "só liberadas muda")
	eq(Array(p.call("ensure_open", ["b1", "a1", "c1"])), [], "de novo: nada")
	eq(p.to_dict(), expected, "igual")


func test_open_due_chapters_devolve_a_mata_so_quando_abre() -> void:
	_begin()
	var app := _app()
	app.profile.liberadas = ["p01"]
	eq(Array(app.open_due_chapters()), [1], "abriu a Mata")
	eq(Array(app.open_due_chapters()), [], "já aberta")
	app.profile.liberadas = ["p01", "c1-20"]
	app.profile.stars["c1-20"] = 1
	eq(Array(app.open_due_chapters()), [1, 2], "a Mata primeiro, depois os da chave")
	eq(app.profile.liberadas, ["p01", "c1-20", "c1-01", "c2-01"], "ordem de liberadas")
	_close(app)
	_end()


func test_perfil_somente_leitura_abre_a_mata_so_em_memoria() -> void:
	_begin()
	_clean()
	var text := "[perfil]\n\nversao=999\n"
	_write(PROFILE, text)
	var app := _app(false)
	ok(app.profile.read_only, "perfil de versão mais nova")
	eq(app.profile.liberadas, ["p01", "c1-01"], "acrescentado em memória")
	eq(FileAccess.get_file_as_string(PROFILE), text, "arquivo intacto")
	_close(app)
	_end()


# ------------------------------------------------------------------ caso 14

func test_nenhuma_tela_diz_prototipo_nem_treino_de_equipe() -> void:
	_begin()
	var app := _app()
	var seen := {}
	app.open_chapters()
	seen["Trilha"] = _texts(app.trail)
	app.open_levels(0)
	seen["Lista de fases"] = _texts(app.level_list)
	app.play_level(0)
	seen["Jogo"] = _texts(app.game)
	_win(app, "p10")
	seen["Resultado"] = _texts(app.game)
	for where in seen:
		var t: String = seen[where]
		ok(not t.contains("Protótipo"), "%s diz Protótipo: %s" % [where, t])
		ok(not t.contains("Treino de equipe"), "%s diz Treino de equipe" % where)
	for where in ["Trilha", "Lista de fases", "Jogo"]:
		ok(str(seen[where]).contains("Treino"), where + " mostra o nome Treino")
	_close(app)
	_end()

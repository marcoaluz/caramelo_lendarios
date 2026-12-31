extends "res://tests/base_test.gd"
## P38 Áudio: música por capítulo, ambiente contínuo, voz por guardião, volumes Música/Efeitos.
## Contrato (o dev-gdscript segue estes nomes; hoje nada disto existe):
##   Sfx (scripts/ui/audio.gd, autoload existente), ACRESCENTAR:
##     const MUSIC_BY_BOOK  = {0: "cap1_mata", 1: "cap1_mata", 2: "cap2_rio", 3: "cap3_interior"}  (book 0 = Treino)
##     const MUSIC_MENU = "menu";  const MUSIC_CHALLENGE = "cap1_mata"
##     const AMBIENT_BY_BOOK = {0: "mata", 1: "mata", 2: "rio", 3: "interior"};  const AMBIENT_SOFT = "vento_leve"
##     const VOICE_BY_GUARDIAN: id do guardião (Guardians.GUARDIANS) -> arquivo em assets/audio/voz/<id>.mp3;
##         os 12 da campanha (inclui "cobra" -> "cobra_grande"); "et_varginha" ausente ou ""
##     const DUCK_FACTOR: float  (0 < f < 1; multiplicador de música e ambiente durante a resolução)
##     static func scene_ids(mode: String, book: int = -1) -> Dictionary   {"music": id, "ambient": id}
##         mode "menu" -> {menu, vento_leve}; "campanha" -> por book; "desafio" e "infinito" -> {cap1_mata (provisório até o Marco decidir; desafio_infinito NÃO existe), vento_leve}
##         ids de arquivo sem pasta e sem .mp3 (assets/audio/musica/<id>.mp3 e assets/audio/ambiente/<id>.mp3)
##     var music_volume: int = 70      0..100 (Efeitos continua sendo `volume`)
##     var current_music: String, current_ambient: String   o que está selecionado ("" = nada)
##     var ducked: bool;  var duck_log: Array   (duck(true)/duck(false) acrescentam true/false)
##     func set_scene(mode: String, book: int = -1)   troca música e ambiente (um de cada por vez)
##     func stop_scene()                               zera current_music/current_ambient e para os players
##     func play_music(id) / play_ambient(id)          id sem arquivo = silêncio, current_* = "", sem erro
##     func duck(on: bool)
##     func music_gain() -> float / ambient_gain() -> float   ganho linear efetivo: 0 se muted ou music_volume 0;
##         senão music_volume/100 (x DUCK_FACTOR se ducked). Independente de `volume` (Efeitos)
##     func play_voice(guardian_id: String)   mesmo filtro de mudo/volume 0 dos Efeitos; no modo espião
##         acrescenta "voz_<arquivo>" (ex.: "voz_cobra_grande") em spy_log; guardião sem voz = nada
##   EventFx.voices_for(events: Array) -> Array   arquivos de voz (ex. "caramelo") de cada evento `act`, na ordem
##   Settings: var musica: int = 70, chave "musica" em [ajustes]; `volume` (chave antiga) = Efeitos
##   SettingsScreen.change_music_volume(delta)   soma, limita 0..100, aplica em Sfx.music_volume
##   Main.apply_audio() também copia settings.musica para Sfx.music_volume
##   GameScreen: _show_level chama Sfx.set_scene("campanha", book) (daily_mode "desafio", infinite_mode
##     "infinito"); open_home chama set_scene("menu"); resolve() faz duck(true) no início e duck(false) no fim;
##     pulando a animação nenhuma voz toca (só vitoria/estrela, como no P24).

const SettingsRes = preload("res://scripts/ui/settings.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const PROFILE := "user://teste_p38_perfil.cfg"
const SETTINGS := "user://teste_p38_ajustes.cfg"
const LEGACY := "user://teste_p38_sem_legado.cfg"
const TMP_CFG := "user://teste_p38_cfg.cfg"
const MANIFESTO := "res://art/manifesto.json"
const MUSICAS := ["menu", "cap1_mata", "cap2_rio", "cap3_interior"]
const AMBIENTES := ["mata", "rio", "interior", "vento_leve"]
const VOZES := ["caramelo", "saci", "iara", "curupira", "batatao", "boitata", "cobra_grande", "boto",
	"galafuz", "mula", "lobisomem", "mae_de_ouro"]
const MAPA := [
	"...L..",
	"......",
	"......",
	"..~...",
	"......",
	"......",
]


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TMP_CFG]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(f)


func _sfx() -> Node:
	var tree: SceneTree = Engine.get_main_loop()
	return tree.root.get_node_or_null("Sfx")


func _spy() -> Node:
	var s := _sfx()
	if s == null:
		return null
	s.set("spy", true)
	s.set("spy_log", [])
	s.set("volume", 80)
	s.set("muted", false)
	s.set("music_volume", 70)
	s.set("duck_log", [])
	return s


func _spy_off() -> void:
	var s := _sfx()
	if s != null:
		if s.has_method("stop_scene"):
			s.call("stop_scene")
		s.set("spy", false)
		s.set("spy_log", [])
		s.set("volume", 80)
		s.set("muted", false)
		s.set("music_volume", 70)
		s.set("ducked", false)
		s.set("duck_log", [])


func _app() -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_spy_off()
	_clean()


func _open(app: Control, book: int) -> Control:
	var lv := fase(MAPA, ["caramelo"])
	lv["id"] = "t-p38"
	lv["hint"] = "teste"
	lv["book"] = book
	lv["number"] = 1
	var game: Control = app.game
	game.level_index = 0
	game._show_level(lv)
	app.current = "game"
	return game


func _const_map(name: String) -> Dictionary:
	var v: Variant = _sx().get_script_constant_map().get(name, {})
	return v if v is Dictionary else {}


func _manifesto_audio() -> Dictionary:
	var out := {}
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFESTO))
	if j is Dictionary:
		var arr: Array = (j as Dictionary).get("assets", [])
		for it in arr:
			if it is Dictionary and str(it.get("categoria", "")) == "audio":
				out[str(it["id"])] = it
	return out


# ------------------------------------------------------------------ tabelas e manifesto

func test_arquivos_e_manifesto_aprovado_de_musica_ambiente_e_voz() -> void:
	var man := _manifesto_audio()
	var grupos := {"musica": MUSICAS, "ambiente": AMBIENTES, "voz": VOZES}
	for pasta in grupos:
		for id in grupos[pasta]:
			var path := "res://assets/audio/%s/%s.mp3" % [pasta, id]
			ok(FileAccess.file_exists(path), "existe %s" % path)
			var achou := false
			for mid in man:  # ids reais variam (audio_musica_cap1...); o destino é o vínculo
				if str(man[mid].get("destino", "")) == path.trim_prefix("res://"):
					achou = true
					eq(str(man[mid]["status"]), "aprovado", "%s aprovado" % mid)
			ok(achou, "manifesto tem item de áudio com destino %s" % path)


func test_tabela_de_voz_cobre_os_12_guardioes_da_campanha_so_com_ids_aprovados() -> void:
	var t := _const_map("VOICE_BY_GUARDIAN")
	ok(not t.is_empty(), "Sfx.VOICE_BY_GUARDIAN existe")
	var man := _manifesto_audio()
	var arquivos: Array = []
	for gid in Guardians.GUARDIANS:
		if Economy.GUEST_GUARDIANS.has(gid):
			ok(str(t.get(gid, "")) == "", gid + " (fora da campanha) sem voz")
			continue
		ok(t.has(gid), "voz para '%s'" % gid)
		var arq := str(t.get(gid, ""))
		arquivos.append(arq)
		ok(VOZES.has(arq), "'%s' usa voz conhecida: '%s'" % [gid, arq])
		ok(man.has("audio_voz_" + arq) and str(man["audio_voz_" + arq]["status"]) == "aprovado",
			"voz '%s' aprovada no manifesto" % arq)
	eq(arquivos.size(), 12, "12 guardiões da campanha")
	var vistos := {}
	for a in arquivos:
		ok(not vistos.has(a), "voz '%s' não repete entre guardiões" % a)
		vistos[a] = true
	eq(str(t.get("cobra", "")), "cobra_grande", "o guardião 'cobra' usa o arquivo cobra_grande")


func test_musica_e_ambiente_por_capitulo_treino_usa_a_mata() -> void:
	var f := func(mode: String, book: int) -> Dictionary:
		return _sx().call("scene_ids", mode, book)
	ok(_sx().has_method("scene_ids"), "Sfx.scene_ids existe")
	if not _sx().has_method("scene_ids"):
		return
	eq(f.call("campanha", 0), {"music": "cap1_mata", "ambient": "mata"}, "Treino = Mata")
	eq(f.call("campanha", 1), {"music": "cap1_mata", "ambient": "mata"}, "Cap. 1")
	eq(f.call("campanha", 2), {"music": "cap2_rio", "ambient": "rio"}, "Cap. 2")
	eq(f.call("campanha", 3), {"music": "cap3_interior", "ambient": "interior"}, "Cap. 3")
	eq(f.call("menu", -1), {"music": "menu", "ambient": "vento_leve"}, "menu")
	eq(f.call("desafio", -1), {"music": "cap1_mata", "ambient": "vento_leve"}, "Desafio do Dia")
	eq(f.call("infinito", -1), {"music": "cap1_mata", "ambient": "vento_leve"}, "Modo Infinito")


func test_todo_id_das_tabelas_de_cena_tem_arquivo() -> void:
	for k in ["MUSIC_BY_BOOK"]:
		var t := _const_map(k)
		ok(not t.is_empty(), "Sfx.%s existe" % k)
		for b in t:
			ok(FileAccess.file_exists("res://assets/audio/musica/%s.mp3" % t[b]), "música '%s'" % t[b])
	var a := _const_map("AMBIENT_BY_BOOK")
	ok(not a.is_empty(), "Sfx.AMBIENT_BY_BOOK existe")
	for b in a:
		ok(FileAccess.file_exists("res://assets/audio/ambiente/%s.mp3" % a[b]), "ambiente '%s'" % a[b])


# ------------------------------------------------------------------ voz e sequência

func test_voices_for_devolve_a_voz_de_cada_act_na_ordem() -> void:
	ok(_ex().has_method("voices_for"), "EventFx.voices_for existe")
	if not _ex().has_method("voices_for"):
		return
	var evs := [
		{"kind": "act", "guardian": "caramelo", "cell": Vector2i(0, 0), "cells": []},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1},
		{"kind": "act", "guardian": "cobra", "cell": Vector2i(1, 0), "cells": []},
		{"kind": "defeat", "id": 0},
		{"kind": "act", "guardian": "mae_de_ouro", "cell": Vector2i(2, 0), "cells": []},
	]
	eq(var_to_str(_ex().call("voices_for", evs)),
		var_to_str(["caramelo", "cobra_grande", "mae_de_ouro"]), "voz por act, na ordem")
	eq(var_to_str(_ex().call("voices_for", evs.slice(1, 2))), var_to_str([]), "sem act, sem voz")


func test_play_voice_filtra_por_mudo_e_volume_de_efeitos_e_ignora_sem_voz() -> void:
	var s := _spy()
	ok(s != null and s.has_method("play_voice"), "Sfx.play_voice existe")
	if s == null or not s.has_method("play_voice"):
		_spy_off()
		return
	s.call("play_voice", "cobra")
	eq(s.get("spy_log"), ["voz_cobra_grande"], "voz do guardião 'cobra' = cobra_grande")
	s.set("spy_log", [])
	s.call("play_voice", "et_varginha")
	s.call("play_voice", "id_que_nao_existe")
	eq((s.get("spy_log") as Array).size(), 0, "sem voz = nada")
	s.set("muted", true)
	s.call("play_voice", "caramelo")
	eq((s.get("spy_log") as Array).size(), 0, "mudo cala a voz")
	s.set("muted", false)
	s.set("volume", 0)
	s.call("play_voice", "caramelo")
	eq((s.get("spy_log") as Array).size(), 0, "Efeitos 0 cala a voz")
	_spy_off()


# ------------------------------------------------------------------ cena: música e ambiente

func test_set_scene_escolhe_um_ambiente_por_vez_e_trocar_substitui() -> void:
	var s := _spy()
	ok(s != null and s.has_method("set_scene"), "Sfx.set_scene existe")
	if s == null or not s.has_method("set_scene"):
		_spy_off()
		return
	s.call("set_scene", "campanha", 1)
	eq(s.get("current_ambient"), "mata", "Cap. 1 = mata")
	eq(s.get("current_music"), "cap1_mata", "música do Cap. 1")
	s.call("set_scene", "campanha", 2)
	eq(s.get("current_ambient"), "rio", "trocar de capítulo troca o ambiente (um só)")
	eq(s.get("current_music"), "cap2_rio", "e a música")
	s.call("set_scene", "menu")
	eq(s.get("current_ambient"), "vento_leve", "menu = vento leve")
	eq(s.get("current_music"), "menu", "música do menu")
	s.call("stop_scene")
	eq(s.get("current_ambient"), "", "stop_scene zera o ambiente")
	eq(s.get("current_music"), "", "e a música")
	_spy_off()


func test_players_reais_nunca_tem_dois_ambientes_tocando() -> void:
	var s := _sfx()
	ok(s != null and s.has_method("set_scene"), "Sfx.set_scene existe")
	if s == null or not s.has_method("set_scene"):
		return
	s.set("spy", false)
	s.call("set_scene", "campanha", 1)
	s.call("set_scene", "campanha", 2)
	s.call("set_scene", "campanha", 3)
	var tocando := 0
	for c in s.get_children():
		if c is AudioStreamPlayer and c.name.begins_with("Ambient") and (c as AudioStreamPlayer).playing:
			tocando += 1
	ok(tocando <= 1, "no máximo um player de ambiente tocando (nós 'Ambient*'): %d" % tocando)
	_spy_off()


func test_tela_do_jogo_e_o_menu_escolhem_a_cena_certa() -> void:
	var app := _app()
	var s := _spy()
	ok(s != null and s.has_method("set_scene"), "Sfx.set_scene existe")
	if s == null or not s.has_method("set_scene"):
		_close(app)
		return
	_open(app, 2)
	eq(s.get("current_music"), "cap2_rio", "fase do Cap. 2 abre a música do rio")
	eq(s.get("current_ambient"), "rio", "e o ambiente do rio")
	_open(app, 0)
	eq(s.get("current_music"), "cap1_mata", "Treino toca a música da Mata")
	eq(s.get("current_ambient"), "mata", "e o ambiente da Mata")
	app.open_home()
	eq(s.get("current_music"), "menu", "home volta à música do menu")
	_close(app)


func test_arquivo_ausente_de_musica_ou_ambiente_nao_da_erro() -> void:
	var s := _spy()
	ok(s != null and s.has_method("play_music") and s.has_method("play_ambient"), "play_music/play_ambient existem")
	if s == null or not s.has_method("play_music"):
		_spy_off()
		return
	s.call("play_music", "musica_que_nao_existe")
	s.call("play_ambient", "ambiente_que_nao_existe")
	s.call("play_music", "")
	eq(s.get("current_music"), "", "música ausente = silêncio")
	eq(s.get("current_ambient"), "", "ambiente ausente = silêncio")
	_spy_off()


# ------------------------------------------------------------------ ganhos, abaixar e mudo

func test_abaixa_na_resolucao_e_volta() -> void:
	var s := _spy()
	ok(s != null and s.has_method("duck") and s.has_method("music_gain"), "Sfx.duck e music_gain existem")
	if s == null or not s.has_method("duck"):
		_spy_off()
		return
	var f: float = _sx().get_script_constant_map().get("DUCK_FACTOR", 1.0)
	ok(f > 0.0 and f < 1.0, "DUCK_FACTOR entre 0 e 1")
	var normal: float = s.call("music_gain")
	var amb: float = s.call("ambient_gain")
	ok(normal > 0.0, "ganho normal > 0")
	s.call("duck", true)
	ok(float(s.call("music_gain")) < normal, "música abaixa")
	ok(float(s.call("ambient_gain")) < amb, "ambiente abaixa")
	s.call("duck", false)
	ok(is_equal_approx(float(s.call("music_gain")), normal), "música volta")
	ok(is_equal_approx(float(s.call("ambient_gain")), amb), "ambiente volta")
	_spy_off()


func test_resolver_abaixa_no_inicio_e_volta_no_fim() -> void:
	var app := _app()
	var s := _spy()
	var game := _open(app, 1)
	ok(s != null and s.has_method("duck"), "Sfx.duck existe")
	if s == null or not s.has_method("duck"):
		_close(app)
		return
	game.select("caramelo")
	game.tap_cell(Vector2i(0, 5))
	s.set("duck_log", [])
	game.resolve()
	eq(s.get("duck_log"), [true, false], "resolve abaixa e depois volta")
	eq(s.get("ducked"), false, "termina sem abaixar")
	_close(app)


func test_musica_zero_nao_cala_efeitos_e_efeitos_zero_nao_cala_musica() -> void:
	var s := _spy()
	ok(s != null and s.has_method("music_gain"), "Sfx.music_gain existe")
	if s == null or not s.has_method("music_gain"):
		_spy_off()
		return
	s.set("music_volume", 0)
	eq(float(s.call("music_gain")), 0.0, "Música 0: sem música")
	eq(float(s.call("ambient_gain")), 0.0, "Música 0: sem ambiente")
	s.play("latido")
	eq(s.get("spy_log"), ["latido"], "Música 0: efeitos tocam")
	s.set("spy_log", [])
	s.set("music_volume", 70)
	s.set("volume", 0)
	s.play("latido")
	eq((s.get("spy_log") as Array).size(), 0, "Efeitos 0: sem efeitos")
	ok(float(s.call("music_gain")) > 0.0, "Efeitos 0: música continua")
	_spy_off()


func test_mudo_cala_musica_ambiente_voz_e_efeitos() -> void:
	var s := _spy()
	ok(s != null and s.has_method("music_gain"), "Sfx.music_gain existe")
	if s == null or not s.has_method("music_gain"):
		_spy_off()
		return
	s.set("muted", true)
	eq(float(s.call("music_gain")), 0.0, "mudo: música 0")
	eq(float(s.call("ambient_gain")), 0.0, "mudo: ambiente 0")
	s.play("latido")
	s.call("play_voice", "caramelo")
	eq((s.get("spy_log") as Array).size(), 0, "mudo: nem efeito nem voz")
	_spy_off()


# ------------------------------------------------------------------ ajustes e migração

func test_musica_salva_e_carrega_e_volume_antigo_vira_efeitos() -> void:
	_clean()
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", 2)
	cf.set_value("ajustes", "volume", 40)
	cf.save(TMP_CFG)
	var antigo: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(antigo.get("volume"), 40, "chave antiga 'volume' continua sendo Efeitos")
	eq(antigo.get("musica"), 70, "arquivo antigo: Música usa o padrão 70")
	antigo.set("musica", 30)
	antigo.save_to(TMP_CFG)
	var t: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(t.get("musica"), 30, "Música salva e carregada")
	eq(t.get("volume"), 40, "Efeitos intacto")
	var cf2 := ConfigFile.new()
	cf2.load(TMP_CFG)
	ok(cf2.has_section_key("ajustes", "musica"), "chave 'musica' em [ajustes]")
	_clean()


func test_mudar_volume_da_musica_limita_aplica_e_nao_mexe_nos_efeitos() -> void:
	var app := _app()
	var s := _spy()
	var tela: Control = app.settings_screen
	ok(s != null and tela.has_method("change_music_volume"), "SettingsScreen.change_music_volume existe")
	if s == null or not tela.has_method("change_music_volume"):
		_close(app)
		return
	eq(app.settings.get("musica"), 70, "padrão 70")
	tela.call("change_music_volume", 10)
	eq(app.settings.get("musica"), 80, "sobe 10")
	eq(s.get("music_volume"), 80, "aplicado no Sfx")
	for i in 12:
		tela.call("change_music_volume", -10)
	eq(app.settings.get("musica"), 0, "limite 0")
	eq(app.settings.get("volume"), 80, "Efeitos não mudou")
	for i in 12:
		tela.call("change_music_volume", 10)
	eq(app.settings.get("musica"), 100, "limite 100")
	_close(app)


# ------------------------------------------------------------------ pular animação e regras

func test_pular_animacao_nao_toca_nenhuma_voz() -> void:
	var app := _app()
	var s := _spy()
	var game := _open(app, 1)
	ok(s != null and s.has_method("play_voice"), "Sfx.play_voice existe")
	if s == null or not s.has_method("play_voice"):
		_close(app)
		return
	var venc := {}
	for y in 6:
		for x in 6:
			for d in 4:
				if venc.is_empty() and Rules.placement_error(game.level, [], "caramelo", Vector2i(x, y)) == "" \
						and Rules.resolve(game.level, [g("caramelo", x, y, d)], 1)["win"]:
					venc = g("caramelo", x, y, d)
	ok(not venc.is_empty(), "pré-condição: Caramelo vence sozinho")
	if venc.is_empty():
		_close(app)
		return
	game.select("caramelo")
	game.tap_cell(venc["cell"])
	game.board.placements[0]["dir"] = venc["dir"]
	s.set("spy_log", [])
	game.resolve()
	for id in s.get("spy_log"):
		ok(not str(id).begins_with("voz_"), "pulando a animação não toca voz: %s" % str(id))
	_close(app)


func test_arquivos_de_regra_nao_citam_musica_ambiente_nem_voz() -> void:
	var arquivos: Array = ["res://scripts/rules.gd", "res://scripts/progress/economy.gd",
		"res://scripts/daily/daily.gd"]
	for pasta in ["res://scripts/rules/", "res://scripts/data/"]:
		for f in DirAccess.get_files_at(pasta):
			if f.ends_with(".gd"):
				arquivos.append(pasta + f)
	ok(arquivos.size() >= 8, "varredura achou os arquivos de regra")
	for path in arquivos:
		var txt := FileAccess.get_file_as_string(path)
		for proibido in ["AudioStream", "Sfx", "AudioServer", "play_voice", "set_scene", "assets/audio"]:
			ok(not txt.contains(proibido), "%s não pode citar '%s'" % [path, proibido])


func _sx() -> Script:
	return load("res://scripts/ui/audio.gd")


func _ex() -> Script:
	return load("res://scripts/ui/event_fx.gd")


# ------------------------------------------------------------------ revisão do P38 (reprovado): voz exclusiva
## Contrato extra (mudou):
##   - Guardião com voz NÃO toca o efeito genérico de act: SOUND_BY_ACT de todo guardião de
##     VOICE_BY_GUARDIAN = "" (só et_varginha segue "abducao"). Isso substitui as linhas "latido/
##     redemoinho/fogo" de act em test_espetaculo_som.gd (ver relatório: o dev atualiza esse teste
##     e registra em DECISOES).
##   - EventFx.voices_for: evento "pegadas" conta como a voz do curupira (mesma posição da lista).
##   - tools/run_tests.gd passou a fazer `await caso.call(n)` (testes podem usar await).
##   - Sfx.stop_scene() e set_scene() zeram `ducked` e reaplicam os ganhos.
##   - GameScreen.start_daily/show_daily_saved/start_infinite => cap1_mata + vento_leve.
##   - .import de musica/*.mp3 e ambiente/*.mp3 com loop=true.
##   - SettingsScreen: o rótulo de Música não tem "♪"; há um botão/nó com Kit.icon(..., "icone_musica")
##     (meta "art_icon" == "icone_musica") em algum descendente de settings_screen.

const TIPO_POR_KIND := {"hit": "impacto", "bump": "impacto", "tonto": "impacto", "burn": "fogo",
	"fire_trail": "fogo", "blaze": "fogo", "splash": "splash", "drown": "splash", "pull": "splash",
	"abduct": "abducao", "defeat": "derrota_invasor"}
const VOZ_DE := {"caramelo": "caramelo", "curupira": "curupira", "mula": "mula", "batatao": "batatao",
	"boitata": "boitata"}


## Esperado independente: voz no act e nas pegadas, efeito por kind, combo depois do 2º golpe.
func _esperado(events: Array) -> Array:
	var out: Array = []
	var combo := 0
	for ev in events:
		var k: String = ev["kind"]
		if k == "act":
			out.append("voz_" + VOZ_DE[ev["guardian"]])
		elif k == "pegadas":
			out.append("voz_curupira")
		elif TIPO_POR_KIND.has(k):
			out.append(TIPO_POR_KIND[k])
		if k in ["hit", "drown", "bump", "tonto", "burn"]:
			combo += 1
			if combo >= 2:
				out.append("combo")
	return out


func _tira_resultado(l: Array) -> Array:
	var out: Array = []
	for id in l:
		if not id in ["vitoria", "derrota", "estrela"]:
			out.append(id)
	return out


func _joga_tres(instant: bool) -> Dictionary:
	var app := _app()
	var s := _spy()
	var game := _open(app, 1)
	game.instant = instant
	var lv := fase(MAPA, ["caramelo", "curupira", "mula"])
	lv["id"] = "t-p38b"
	lv["hint"] = "teste"
	lv["book"] = 1
	lv["number"] = 1
	game.level_index = 0
	game._show_level(lv)
	var plan := [["caramelo", Vector2i(3, 5), CIMA], ["curupira", Vector2i(1, 4), CIMA],
		["mula", Vector2i(5, 3), ESQUERDA]]
	var pos: Array = []
	for p in plan:
		game.select(p[0])
		game.tap_cell(p[1])
		game.board.placements[pos.size()]["dir"] = p[2]
		pos.append(g(p[0], p[1].x, p[1].y, p[2]))
	var r := Rules.resolve(lv, pos, 1)
	s.set("spy_log", [])
	await game.resolve()
	return {"app": app, "spy": s, "r": r, "n": game.board.placements.size()}


func test_animacao_real_cada_guardiao_toca_so_a_voz_dele() -> void:
	var d := await _joga_tres(false)
	var s: Node = d["spy"]
	var l: Array = s.get("spy_log")
	eq(d["n"], 3, "pré-condição: 3 guardiões posicionados")
	var esperado := _esperado(d["r"]["events"])
	for v in ["voz_caramelo", "voz_curupira", "voz_mula"]:
		ok(l.has(v), "toca %s: %s" % [v, str(l)])
	for velho in ["latido", "redemoinho"]:
		ok(not l.has(velho), "efeito genérico '%s' não toca no act" % velho)
	eq(var_to_str(_tira_resultado(l)), var_to_str(esperado), "spy_log inteiro, na ordem dos eventos")
	_close(d["app"])


func test_pulando_a_animacao_nada_alem_do_resultado_toca() -> void:
	var d := await _joga_tres(true)
	var l: Array = (d["spy"] as Node).get("spy_log")
	eq(var_to_str(_tira_resultado(l)), var_to_str([]), "pulando: só vitoria/derrota/estrela: %s" % str(l))
	_close(d["app"])


func test_voices_for_inclui_pegadas_como_curupira_na_ordem() -> void:
	var evs := [
		{"kind": "pegadas", "cell": Vector2i(1, 4), "cells": []},
		{"kind": "act", "guardian": "caramelo", "cell": Vector2i(3, 5), "cells": []},
		{"kind": "act", "guardian": "mula", "cell": Vector2i(5, 3), "cells": []},
	]
	ok(_ex().has_method("voices_for"), "voices_for existe")
	eq(var_to_str(_ex().call("voices_for", evs)), var_to_str(["curupira", "caramelo", "mula"]),
		"pegadas = voz do curupira, na ordem")


func test_guardiao_com_voz_nao_tem_efeito_generico_no_act() -> void:
	var t: Dictionary = _ex().get_script_constant_map().get("SOUND_BY_ACT", {})
	var v := _const_map("VOICE_BY_GUARDIAN")
	ok(not v.is_empty(), "VOICE_BY_GUARDIAN existe")
	for gid in v:
		if str(v[gid]) != "":
			eq(str(t.get(gid, "?")), "", "SOUND_BY_ACT['%s'] vazio (a voz é o som)" % gid)
	eq(str(t.get("et_varginha", "")), "abducao", "et_varginha segue em abducao")


# ------------------------------------------------------------------ abaixar não fica preso

func test_stop_scene_e_set_scene_menu_soltam_o_abaixar() -> void:
	var s := _spy()
	ok(s != null and s.has_method("duck"), "Sfx.duck existe")
	if s == null or not s.has_method("duck"):
		_spy_off()
		return
	var normal := 0.70
	s.call("set_scene", "campanha", 1)
	s.call("duck", true)
	ok(float(s.call("music_gain")) < normal, "pré-condição: abaixado")
	s.call("stop_scene")
	eq(s.get("ducked"), false, "stop_scene solta")
	ok(is_equal_approx(float(s.call("music_gain")), normal), "ganho da música reaplicado")
	ok(is_equal_approx(float(s.call("ambient_gain")), normal), "ganho do ambiente reaplicado")
	s.call("set_scene", "campanha", 2)
	s.call("duck", true)
	s.call("set_scene", "menu")
	eq(s.get("ducked"), false, "set_scene('menu') solta")
	ok(is_equal_approx(float(s.call("music_gain")), normal), "ganho reaplicado no menu")
	_spy_off()


# ------------------------------------------------------------------ Desafio, Infinito e salvo

func test_desafio_infinito_e_desafio_salvo_usam_mata_e_vento_leve() -> void:
	var app := _app()
	var s := _spy()
	ok(s != null and s.has_method("set_scene"), "Sfx.set_scene existe")
	if s == null or not s.has_method("set_scene"):
		_close(app)
		return
	var lv := fase(MAPA, ["caramelo"])
	lv["id"] = "t-p38c"
	lv["hint"] = "teste"
	lv["book"] = 2  # nem o book do nível manda aqui
	lv["number"] = 1
	lv["n"] = 1
	lv["weekday"] = 0
	var game: Control = app.game
	s.call("set_scene", "campanha", 3)
	game.start_daily("2026-12-11", lv)
	eq(s.get("current_music"), "cap1_mata", "start_daily: música")
	eq(s.get("current_ambient"), "vento_leve", "start_daily: ambiente")
	s.call("set_scene", "campanha", 3)
	app.profile.daily["2026-12-11"] = {"won": true, "stars": 3, "combo": 2}
	game.show_daily_saved("2026-12-11", lv)
	eq(s.get("current_music"), "cap1_mata", "show_daily_saved: música")
	eq(s.get("current_ambient"), "vento_leve", "show_daily_saved: ambiente")
	s.call("set_scene", "campanha", 3)
	game.start_infinite(lv)
	eq(s.get("current_music"), "cap1_mata", "start_infinite: música")
	eq(s.get("current_ambient"), "vento_leve", "start_infinite: ambiente")
	_close(app)


# ------------------------------------------------------------------ loop e ícone

func test_musica_e_ambiente_importados_com_loop() -> void:
	var lista: Array = []
	for id in MUSICAS:
		lista.append("res://assets/audio/musica/%s.mp3.import" % id)
	for id in AMBIENTES:
		lista.append("res://assets/audio/ambiente/%s.mp3.import" % id)
	eq(lista.size(), 8, "8 arquivos")
	for p in lista:
		var cf := ConfigFile.new()
		ok(cf.load(p) == OK, "lê %s" % p)
		eq(cf.get_value("params", "loop", false), true, "loop=true em %s" % p)


func test_ajustes_usam_icone_musica_em_vez_do_texto() -> void:
	var app := _app()
	app.open_settings()
	var tela: Control = app.settings_screen
	eq(tela.music_label.text.contains("♪"), false, "sem '♪' no rótulo: '%s'" % tela.music_label.text)
	var achou := false
	var fila: Array = [tela]
	while not fila.is_empty():
		var n: Node = fila.pop_back()
		if n.has_meta("art_icon") and str(n.get_meta("art_icon")) == "icone_musica":
			achou = true
		fila.append_array(n.get_children())
	ok(achou, "algum nó da tela de ajustes usa Kit.icon(..., 'icone_musica')")
	_close(app)


# ------------------------------------------------------------------ efeitos aprovados (revisão 2)
## data/audio_aprovados.json: {"sfx": [aprovados], "pendentes": [ainda sem aprovação]}. Só os
## aprovados tocam; os pendentes continuam registrados no spy_log (sequência de intenção).

const APROVADOS_JSON := "res://data/audio_aprovados.json"


func _lista(chave: String) -> Array:
	var j: Variant = JSON.parse_string(FileAccess.get_file_as_string(APROVADOS_JSON))
	if j is Dictionary:
		var a: Variant = (j as Dictionary).get(chave, [])
		if a is Array:
			return a
	return []


func test_sons_usados_estao_aprovados_ou_pendentes_e_aprovados_batem_com_o_manifesto() -> void:
	var aprov := _lista("sfx")
	var pend := _lista("pendentes")
	ok(not aprov.is_empty(), "lista de aprovados existe e não está vazia")
	for id in aprov:
		ok(not pend.has(id), "'%s' não está em aprovados e pendentes ao mesmo tempo" % id)
	var usados := {}
	for t in ["SOUND_BY_KIND", "SOUND_BY_ACT"]:
		var m: Dictionary = _ex().get_script_constant_map().get(t, {})
		for k in m:
			if str(m[k]) != "":
				usados[str(m[k])] = true
	for id in ["vitoria", "derrota", "estrela", "combo"]:
		usados[id] = true
	for id in usados:
		ok(aprov.has(id) or pend.has(id), "som '%s' está em aprovados ou em pendentes" % id)
	# aprovados == sfx_* aprovados no manifesto
	var man := _manifesto_audio()
	var do_manifesto: Array = []
	for mid in man:
		if str(mid).begins_with("sfx_") and str(man[mid]["status"]) == "aprovado":
			do_manifesto.append(str(mid).trim_prefix("sfx_"))
	do_manifesto.sort()
	var a2: Array = aprov.duplicate()
	a2.sort()
	eq(var_to_str(a2), var_to_str(do_manifesto), "aprovados = sfx_* aprovados do manifesto")
	for id in pend:
		ok(man.has("sfx_" + str(id)) and str(man["sfx_" + str(id)]["status"]) != "aprovado",
			"pendente '%s' não está aprovado no manifesto" % id)


func test_efeito_pendente_nao_cria_reproducao_real_e_aprovado_cria() -> void:
	var s := _sfx()
	ok(s != null, "autoload Sfx existe")
	if s == null:
		return
	s.set("spy", false)
	s.set("muted", false)
	s.set("volume", 80)
	s.set("_last_frame", {})
	var antes: Dictionary = (s.get("play_count") as Dictionary).duplicate()
	for id in _lista("pendentes"):
		s.call("play", str(id))
		eq(int((s.get("play_count") as Dictionary).get(id, 0)), int(antes.get(id, 0)),
			"pendente '%s' não toca de verdade" % id)
	for id in _lista("sfx"):
		s.call("play", str(id))
		eq(int((s.get("play_count") as Dictionary).get(id, 0)), int(antes.get(id, 0)) + 1,
			"aprovado '%s' toca" % id)
	s.call("stop_all")
	# no espião o pendente continua na sequência de intenção
	s.set("spy", true)
	s.set("spy_log", [])
	s.call("play", "vitoria")
	s.call("play", "latido")
	eq(s.get("spy_log"), ["vitoria", "latido"], "spy_log registra pendente e aprovado")
	_spy_off()


# ------------------------------------------------------------------ pular no meio e sair

func test_pular_no_meio_da_animacao_real_nao_deixa_voz_nem_efeito_entrar_e_musica_segue() -> void:
	var d := await _joga_tres_sem_esperar()
	var app: Control = d["app"]
	var game: Control = d["game"]
	var s: Node = d["spy"]
	var tree: SceneTree = Engine.get_main_loop()
	var n := 0
	while n < 600 and (s.get("spy_log") as Array).is_empty():
		await tree.process_frame
		n += 1
	ok(game.busy, "ainda animando quando pula")
	game.skip_animation()
	var tam: int = (s.get("spy_log") as Array).size()
	n = 0
	while n < 1200 and game.busy:
		await tree.process_frame
		n += 1
	var depois: Array = (s.get("spy_log") as Array).slice(tam)
	for id in depois:
		ok(id in ["vitoria", "derrota", "estrela"], "depois de pular só o resultado toca: %s" % str(id))
	eq(s.get("current_music"), "cap1_mata", "a música continua selecionada")
	_close(app)


func _joga_tres_sem_esperar() -> Dictionary:
	var app := _app()
	var s := _spy()
	var game := _open(app, 1)
	game.instant = false
	var lv := fase(MAPA, ["caramelo", "curupira", "mula"])
	lv["id"] = "t-p38d"
	lv["hint"] = "teste"
	lv["book"] = 1
	lv["number"] = 1
	game.level_index = 0
	game._show_level(lv)
	var plan := [["caramelo", Vector2i(3, 5), CIMA], ["curupira", Vector2i(1, 4), CIMA],
		["mula", Vector2i(5, 3), ESQUERDA]]
	for p in plan:
		game.select(p[0])
		game.tap_cell(p[1])
		game.board.placements[game.board.placements.size() - 1]["dir"] = p[2]
	s.set("spy_log", [])
	game.resolve()  # sem await: a animação corre nos próximos quadros
	return {"app": app, "spy": s, "game": game}


func test_stop_all_nao_corta_o_player_da_musica() -> void:
	var s := _sfx()
	if s == null:
		return
	s.set("spy", false)
	s.call("set_scene", "campanha", 1)
	var m: AudioStreamPlayer = s.get_node_or_null("Music")
	ok(m != null and m.stream != null, "player Music tem stream")
	s.call("stop_all")
	ok(m != null and m.stream != null, "stop_all não tira o stream da música")
	var antes: AudioStream = m.stream
	s.set("muted", true)
	s.set("muted", false)
	s.call("play_music", "cap1_mata")
	ok(m.stream == antes, "voltar do mudo não troca o stream da música")
	_spy_off()


func test_sair_da_fase_solta_o_abaixar() -> void:
	var app := _app()
	var s := _spy()
	var game := _open(app, 1)
	s.call("duck", true)
	ok(s.get("ducked") == true, "pré-condição: abaixado")
	game.leave()
	eq(s.get("ducked"), false, "leave() solta o abaixar")
	_close(app)

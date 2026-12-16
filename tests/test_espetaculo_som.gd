extends "res://tests/base_test.gd"
## P24 Espetáculo e som: voo do derrotado, gerenciador de áudio, ganchos por evento e ajustes.
## Interface esperada (o dev-gdscript segue estes nomes; hoje nada disto existe):
##   Autoload `Sfx` (scripts/ui/audio.gd, registrado em project.godot [autoload] como Sfx)
##     const IDS := [latido, redemoinho, fogo, splash, impacto, derrota_invasor, vitoria, derrota,
##                   botao, estrela, combo, abducao]   arquivos em assets/audio/sfx/<id>.mp3
##     var volume: int = 80       0..100 (vale 0 = nada toca)
##     var muted: bool = false
##     var spy: bool = false      modo espião: não cria nem usa AudioStreamPlayer; só registra
##     var spy_log: Array         ids aceitos por play() (depois do filtro de mudo/volume 0 e de id
##                                inexistente; ANTES do "mesmo id no mesmo quadro toca uma vez")
##     func play(id: String) -> void   id desconhecido ou arquivo ausente = silêncio, sem erro
##     func has_sound(id: String) -> bool   true se o arquivo do id existe
##   EventFx (scripts/ui/event_fx.gd)
##     const SOUND_BY_KIND: Dictionary   kind -> id ("" = sem som explícito)
##     const SOUND_BY_ACT: Dictionary    id do guardião -> id de som ("" = nenhum, explícito); 13 chaves
##     static func sounds_for(events: Array) -> Array
##         ids na ordem em que o _animate os toca para a lista de eventos (act via SOUND_BY_ACT, os
##         demais via SOUND_BY_KIND; depois de cada hit/drown/bump/tonto/burn com combo >= 2 vem
##         "combo", uma vez por valor novo). Não inclui vitória, derrota nem estrelas.
##   Settings (scripts/ui/settings.gd)
##     const VOLUME_STEP := 10
##     var volume: int = 80       chave "volume" em [ajustes]
##     var mudo: bool = false     chave "mudo"   em [ajustes]; padrão false = som ligado
##   SettingsScreen (scripts/ui/settings_screen.gd)
##     func change_volume(delta: int) -> void   soma delta (múltiplo de 10) a app.settings.volume,
##         limita a 0..100, aplica no Sfx e toca "botao" como amostra (nada se mudo)
##   GameScreen (scripts/ui/game_screen.gd)
##     func defeat_fly_target(cell: Vector2) -> Vector2   ponto fora do grid 0..5 pela borda mais
##         próxima (empate: cima, direita, baixo, esquerda)
##     func defeat_fly(e: Dictionary) -> void   substitui o _fade do defeat; com skipping/instant,
##         e["alpha"] = 0.0 na hora, sem tween; senão tween (~0,5 s) até defeat_fly_target
##     _animate toca Sfx.play(...) pelos ganchos; pulando a animação só toca o resultado
##         (vitoria/derrota e uma "estrela" por estrela) em _show_result
##   Ui kit (scripts/ui/ui_kit.gd): todo Kit.button toca "botao" ao ser pressionado.

const EventFx = preload("res://scripts/ui/event_fx.gd")
const SettingsRes = preload("res://scripts/ui/settings.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const KitRes = preload("res://scripts/ui/ui_kit.gd")
const PROFILE := "user://teste_som_perfil.cfg"
const SETTINGS := "user://teste_som_ajustes.cfg"
const LEGACY := "user://teste_som_sem_legado.cfg"
const TMP_CFG := "user://teste_som_cfg.cfg"
const SFX_DIR := "res://assets/audio/sfx/"
const IDS := ["latido", "redemoinho", "fogo", "splash", "impacto", "derrota_invasor",
	"vitoria", "derrota", "botao", "estrela", "combo", "abducao"]

const MAPA := [
	"...L..",
	"......",
	"......",
	"..~...",
	"......",
	"......",
]
const MAPA_TURISTA := [
	"......",
	"......",
	"..T...",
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


## Liga o espião e zera o log. Devolve o autoload (ou null se ainda não existe).
func _spy() -> Node:
	var s := _sfx()
	if s == null:
		return null
	s.set("spy", true)
	s.set("spy_log", [])
	s.set("volume", 80)
	s.set("muted", false)
	return s


func _spy_off() -> void:
	var s := _sfx()
	if s != null:
		s.set("spy", false)
		s.set("spy_log", [])
		s.set("volume", 80)
		s.set("muted", false)


func _log(s: Node) -> Array:
	var l: Variant = s.get("spy_log")
	return l if l is Array else []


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


func _open(app: Control, linhas: Array = MAPA, mao: Array = ["caramelo"]) -> Control:
	var lv := fase(linhas, mao)
	lv["id"] = "t-som"
	lv["hint"] = "teste"
	lv["book"] = 0
	lv["number"] = 1
	var game: Control = app.game
	game.level_index = 0
	game._show_level(lv)
	app.current = "game"
	return game


## Primeiro Caramelo que, sozinho, derruba o turista no rio.
func _caramelo_que_afoga(lv: Dictionary) -> Dictionary:
	for y in 6:
		for x in 6:
			for d in 4:
				if Rules.placement_error(lv, [], "caramelo", Vector2i(x, y)) != "":
					continue
				var p := g("caramelo", x, y, d)
				if kinds(Rules.resolve(lv, [p], 1)).has("splash"):
					return p
	return {}


## Primeiro Caramelo que vence a fase sozinho.
func _caramelo_vencedor(lv: Dictionary) -> Dictionary:
	for y in 6:
		for x in 6:
			for d in 4:
				if Rules.placement_error(lv, [], "caramelo", Vector2i(x, y)) != "":
					continue
				var p := g("caramelo", x, y, d)
				if Rules.resolve(lv, [p], 1)["win"]:
					return p
	return {}


func _map_const(scr: Script, name: String) -> Dictionary:
	var v: Variant = scr.get_script_constant_map().get(name, {})
	return v if v is Dictionary else {}


# ------------------------------------------------------------------ tabelas

func test_tabela_kind_para_som_cobre_os_kinds_que_fazem_barulho() -> void:
	var t := _map_const(EventFx, "SOUND_BY_KIND")
	ok(not t.is_empty(), "EventFx.SOUND_BY_KIND existe")
	var esperado := {
		"hit": "impacto", "bump": "impacto", "tonto": "impacto",
		"burn": "fogo", "fire_trail": "fogo", "blaze": "fogo",
		"splash": "splash", "drown": "splash", "pull": "splash",
		"abduct": "abducao", "defeat": "derrota_invasor",
	}
	for k in esperado:
		ok(t.has(k), "tabela tem '%s'" % k)
		if t.has(k):
			eq(t[k], esperado[k], "som de '%s'" % k)
	for k in t:
		var id: String = t[k]
		ok(id == "" or FileAccess.file_exists(SFX_DIR + id + ".mp3"),
			"'%s' cita id inexistente em assets/audio/sfx: '%s'" % [k, id])


func test_tabela_de_act_cobre_os_13_guardioes() -> void:
	var t := _map_const(EventFx, "SOUND_BY_ACT")
	ok(not t.is_empty(), "EventFx.SOUND_BY_ACT existe")
	eq(Guardians.GUARDIANS.size(), 13, "pré-condição: 13 guardiões")
	for gid in Guardians.GUARDIANS:
		ok(t.has(gid), "SOUND_BY_ACT tem '%s' (som ou \"\" explícito)" % gid)
	# P38: a voz é o som do act; só o E.T. (sem voz) mantém "abducao" (DECISOES 2026-12-11).
	var esperado := {
		"caramelo": "", "saci": "", "iara": "", "galafuz": "", "cobra": "", "boto": "",
		"batatao": "", "boitata": "", "mula": "", "et_varginha": "abducao",
	}
	for gid in esperado:
		eq(t.get(gid, "?"), esperado[gid], "som de act do '%s'" % gid)
	for gid in ["curupira", "lobisomem", "mae_de_ouro"]:
		ok(t.get(gid, "?") in ["impacto", ""], "'%s' = impacto ou nenhum, explícito" % gid)
	for gid in t:
		var id: String = t[gid]
		ok(id == "" or FileAccess.file_exists(SFX_DIR + id + ".mp3"), "act '%s' cita id inexistente" % gid)


func test_os_12_arquivos_de_som_existem() -> void:
	for id in IDS:
		ok(FileAccess.file_exists(SFX_DIR + id + ".mp3"), "falta assets/audio/sfx/%s.mp3" % id)


# ------------------------------------------------------------------ sequência de sons

func test_resolucao_conhecida_gera_a_sequencia_esperada_de_ids() -> void:
	var scr: Script = EventFx
	ok(scr.has_method("sounds_for"), "EventFx.sounds_for(events) existe")
	if not scr.has_method("sounds_for"):
		return
	var lv := fase(MAPA_TURISTA, ["caramelo"])
	var alvo := _caramelo_que_afoga(lv)
	ok(not alvo.is_empty(), "pré-condição: Caramelo que afoga o turista")
	var r := Rules.resolve(lv, [alvo], 1)
	# Tabela independente da do jogo: só o que o P24 manda.
	var por_kind := {"hit": "impacto", "bump": "impacto", "tonto": "impacto", "splash": "splash",
		"drown": "splash", "defeat": "derrota_invasor"}
	var esperado: Array = []
	var combo := 0
	for ev in r["events"]:
		var k: String = ev["kind"]
		if k == "act":
			ok(ev["guardian"] == "caramelo", "só o Caramelo age")
			pass  # P38: a voz é o som do act; sem id de efeito
		elif por_kind.has(k):
			esperado.append(por_kind[k])
		if k in ["hit", "drown", "bump", "tonto", "burn"]:
			combo += 1
			if combo >= 2:
				esperado.append("combo")
	ok(esperado.has("splash"), "pré-condição: sequência tem splash")
	var veio: Variant = scr.call("sounds_for", r["events"])
	eq(var_to_str(veio), var_to_str(esperado), "ids na ordem dos eventos")


func test_combo_x2_e_x3_tocam_combo_uma_vez_por_valor_novo() -> void:
	var scr: Script = EventFx
	ok(scr.has_method("sounds_for"), "EventFx.sounds_for(events) existe")
	if not scr.has_method("sounds_for"):
		return
	var evs := [
		{"kind": "act", "guardian": "mula", "cell": Vector2i(0, 0), "cells": []},
		{"kind": "hit", "id": 0, "dmg": 1, "hp": 1},
		{"kind": "bump", "id": 1, "dmg": 1, "hp": 1},
		{"kind": "burn", "id": 2, "dmg": 1, "hp": 1},
		{"kind": "fire_trail", "cells": []},
		{"kind": "defeat", "id": 0},
	]
	var veio: Variant = scr.call("sounds_for", evs)
	eq(var_to_str(veio), var_to_str(["impacto", "impacto", "combo", "fogo", "combo", "fogo",
		"derrota_invasor"]), "combo x2 e x3 uma vez cada, depois do som do golpe")
	var so_um: Variant = scr.call("sounds_for", evs.slice(0, 2))
	ok(so_um is Array and not (so_um as Array).has("combo"), "combo x1 não toca combo")


func test_kinds_sem_som_nao_geram_id() -> void:
	var scr: Script = EventFx
	if not scr.has_method("sounds_for"):
		ok(false, "EventFx.sounds_for(events) existe")
		return
	var evs := [{"kind": "move", "id": 0, "from": Vector2i(0, 0), "to": Vector2i(1, 0)},
		{"kind": "firm", "pos": Vector2i(1, 1)}, {"kind": "dirty", "cells": []}]
	eq(var_to_str(scr.call("sounds_for", evs)), var_to_str([]), "move, firm e dirty são mudos")


# ------------------------------------------------------------------ gerenciador

func test_autoload_sfx_registrado_e_com_interface() -> void:
	var cf := ConfigFile.new()
	cf.load("res://project.godot")
	var v: String = str(cf.get_value("autoload", "Sfx", ""))
	ok(v.contains("scripts/ui/audio.gd"), "project.godot [autoload] Sfx aponta para scripts/ui/audio.gd")
	var s := _sfx()
	ok(s != null, "nó Sfx existe na árvore")
	if s != null:
		ok(s.has_method("play"), "Sfx.play(id)")
		ok(s.get("volume") != null and s.get("muted") != null, "Sfx.volume e Sfx.muted")
		ok(s.get("spy") != null, "Sfx.spy (modo espião)")


func test_mudo_ou_volume_zero_nada_chega_ao_player() -> void:
	var s := _spy()
	ok(s != null, "Sfx existe")
	if s == null:
		return
	s.play("latido")
	eq(_log(s), ["latido"], "pré-condição: ligado toca")
	s.set("spy_log", [])
	s.set("muted", true)
	s.play("latido")
	s.play("vitoria")
	eq(_log(s).size(), 0, "mudo: nenhuma chamada")
	s.set("muted", false)
	s.set("volume", 0)
	s.play("latido")
	eq(_log(s).size(), 0, "volume 0: nenhuma chamada")
	_spy_off()


func test_arquivo_ausente_ou_id_desconhecido_nao_da_erro() -> void:
	var s := _sfx()
	ok(s != null, "Sfx existe")
	if s == null:
		return
	s.set("spy", false)
	s.play("id_que_nao_existe_xyz")
	s.play("")
	ok(not s.has_sound("id_que_nao_existe_xyz"), "has_sound falso para id ausente")
	ok(s.has_sound("latido"), "has_sound verdadeiro para latido")
	ok(true, "play de id ausente não derrubou nada")
	_spy_off()


func test_todo_kit_button_toca_botao() -> void:
	var s := _spy()
	ok(s != null, "Sfx existe")
	if s == null:
		return
	var b: Button = KitRes.button("x", func(): pass)
	b.pressed.emit()
	eq(_log(s), ["botao"], "Kit.button toca botao")
	b.free()
	_spy_off()


# ------------------------------------------------------------------ pular animação e voo

func test_pular_animacao_so_toca_o_som_do_resultado() -> void:
	var app := _app()
	var s := _spy()
	ok(s != null, "Sfx existe")
	var game := _open(app)
	var venc := _caramelo_vencedor(game.level)
	ok(not venc.is_empty(), "pré-condição: Caramelo vence a fase sozinho")
	if s == null or venc.is_empty():
		_close(app)
		return
	game.select("caramelo")
	game.tap_cell(venc["cell"])
	game.board.placements[0]["dir"] = venc["dir"]
	s.set("spy_log", [])
	game.resolve()  # instant = pulando a animação
	var l := _log(s)
	ok(l.size() >= 2 and l[0] == "vitoria", "primeiro (e único antes das estrelas) é vitoria: %s" % str(l))
	for id in l.slice(1):
		eq(id, "estrela", "depois da vitoria só estrela")
	var n_est: int = l.count("estrela")
	ok(n_est >= 1 and n_est <= 3, "uma estrela por estrela ganha (1 a 3), veio %d" % n_est)
	for id in ["latido", "impacto", "derrota_invasor", "combo", "splash", "fogo", "abducao"]:
		ok(not l.has(id), "pulando a animação não toca '%s'" % id)
	_close(app)


func test_derrota_toca_so_o_som_de_derrota() -> void:
	var app := _app()
	var s := _spy()
	ok(s != null, "Sfx existe")
	var game := _open(app)
	if s == null:
		_close(app)
		return
	game.select("caramelo")
	game.tap_cell(Vector2i(0, 5))  # longe do lenhador: não vence
	game.board.placements[0]["dir"] = BAIXO
	s.set("spy_log", [])
	game.resolve()
	var l := _log(s)
	ok(not game.board.placements.is_empty(), "pré-condição: posicionou")
	eq(l.count("derrota"), 1, "toca 'derrota' uma vez: %s" % str(l))
	ok(not l.has("vitoria") and not l.has("estrela"), "sem vitoria nem estrela")
	_close(app)


func test_derrotado_pulando_a_animacao_some_sem_tween() -> void:
	var app := _app()
	var game := _open(app)
	ok(game.has_method("defeat_fly"), "GameScreen.defeat_fly(e) existe")
	if not game.has_method("defeat_fly"):
		_close(app)
		return
	var e: Dictionary = game.board.enemies[0]
	game.skipping = true
	game.call("defeat_fly", e)
	eq(e["alpha"], 0.0, "pulando: some na hora (alpha 0, sem esperar tween)")
	_close(app)


func test_voo_do_derrotado_termina_fora_do_tabuleiro_pela_borda_mais_proxima() -> void:
	var app := _app()
	var game := _open(app)
	ok(game.has_method("defeat_fly_target"), "GameScreen.defeat_fly_target(cell) existe")
	if not game.has_method("defeat_fly_target"):
		_close(app)
		return
	# [célula, lado esperado]: u cima, r direita, d baixo, l esquerda
	var casos := [
		[Vector2(2, 1), "u"], [Vector2(4, 2), "r"], [Vector2(2, 4), "d"], [Vector2(1, 3), "l"],
		[Vector2(0, 0), "u"], [Vector2(5, 0), "u"], [Vector2(5, 5), "r"], [Vector2(0, 5), "d"],
		[Vector2(2, 2), "u"], [Vector2(3, 3), "r"],
	]
	for c in casos:
		var cell: Vector2 = c[0]
		var t: Vector2 = game.call("defeat_fly_target", cell)
		var fora := t.x < 0.0 or t.x > 5.0 or t.y < 0.0 or t.y > 5.0
		ok(fora, "alvo de %s fica fora do grid: %s" % [str(cell), str(t)])
		var lado := "u" if t.y < 0.0 else "d" if t.y > 5.0 else "l" if t.x < 0.0 else "r"
		eq(lado, c[1], "borda de saída de %s" % str(cell))
	_close(app)


# ------------------------------------------------------------------ ajustes

func test_volume_e_mudo_salvam_e_carregam() -> void:
	_clean()
	var s: RefCounted = SettingsRes.load_from(TMP_CFG)
	s.set("volume", 40)
	s.set("mudo", true)
	s.save_to(TMP_CFG)
	var t: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(t.get("volume"), 40, "volume carregado")
	eq(t.get("mudo"), true, "mudo carregado")
	var cf := ConfigFile.new()
	cf.load(TMP_CFG)
	ok(cf.has_section_key("ajustes", "volume"), "chave 'volume' em [ajustes]")
	ok(cf.has_section_key("ajustes", "mudo"), "chave 'mudo' em [ajustes]")
	_clean()


func test_arquivo_antigo_sem_volume_e_mudo_usa_os_padroes() -> void:
	_clean()
	var cf := ConfigFile.new()
	cf.set_value("ajustes", "velocidade", 2)
	cf.set_value("ajustes", "tremor", false)
	cf.save(TMP_CFG)
	var t: RefCounted = SettingsRes.load_from(TMP_CFG)
	eq(t.speed, 2, "chave antiga lida")
	eq(t.get("volume"), 80, "volume padrão 80")
	eq(t.get("mudo"), false, "mudo padrão false (som ligado)")
	var scr: Script = SettingsRes
	eq(scr.get_script_constant_map().get("VOLUME_STEP", 0), 10, "passo do volume = 10")
	_clean()


func test_mudar_volume_em_passos_de_10_limita_e_toca_botao_de_amostra() -> void:
	var app := _app()
	var s := _spy()
	ok(s != null, "Sfx existe")
	var tela: Control = app.settings_screen
	ok(tela.has_method("change_volume"), "SettingsScreen.change_volume(delta) existe")
	if s == null or not tela.has_method("change_volume"):
		_close(app)
		return
	eq(app.settings.get("volume"), 80, "padrão 80")
	s.set("spy_log", [])
	tela.call("change_volume", 10)
	eq(app.settings.get("volume"), 90, "sobe 10")
	ok(_log(s).has("botao"), "amostra: toca botao")
	tela.call("change_volume", 10)
	tela.call("change_volume", 10)
	eq(app.settings.get("volume"), 100, "limite 100")
	for i in 12:
		tela.call("change_volume", -10)
	eq(app.settings.get("volume"), 0, "limite 0")
	app.settings.set("mudo", true)
	s.set("muted", true)
	s.set("spy_log", [])
	tela.call("change_volume", 10)
	eq(_log(s).size(), 0, "mudo: sem amostra")
	_close(app)


func test_mesmo_id_no_mesmo_quadro_toca_uma_vez_e_assume_o_volume_novo() -> void:
	var s := _sfx()
	ok(s != null, "Sfx existe")
	if s == null:
		return
	s.set("spy", false)
	s.set("muted", false)
	s.set("volume", 50)
	s.set("play_count", {})
	s.set("_last_frame", {})
	s.play("latido")
	s.set("volume", 90)
	s.play("latido")
	var pc: Dictionary = s.get("play_count")
	eq(pc.get("latido", 0), 1, "mesmo id no mesmo quadro toca uma vez")
	var vo: Dictionary = s.get("_voice_of")
	var p: AudioStreamPlayer = vo.get("latido")
	ok(p != null, "player do latido registrado")
	if p != null:
		ok(absf(p.volume_db - linear_to_db(0.9)) < 0.01, "o som que já tocou assume o volume novo")
	s.call("stop_all")
	_spy_off()


# ------------------------------------------------------------------ varredura e regras intactas

func test_arquivos_de_regra_nao_citam_audio_nem_sfx() -> void:
	var arquivos: Array = ["res://scripts/rules.gd", "res://scripts/progress/economy.gd",
		"res://scripts/daily/daily.gd"]
	for pasta in ["res://scripts/rules/", "res://scripts/data/"]:
		for f in DirAccess.get_files_at(pasta):
			if f.ends_with(".gd"):
				arquivos.append(pasta + f)
	ok(arquivos.size() >= 8, "varredura achou os arquivos de regra")
	for path in arquivos:
		ok(FileAccess.file_exists(path), "existe %s" % path)
		var txt := FileAccess.get_file_as_string(path)
		for proibido in ["AudioStream", "Sfx", "AudioServer"]:
			ok(not txt.contains(proibido), "%s não pode citar '%s'" % [path, proibido])


func test_resolucao_da_regra_continua_identica_com_o_espiao_ligado() -> void:
	var s := _spy()
	ok(s != null, "Sfx existe")
	var lv := fase(MAPA_TURISTA, ["caramelo"])
	var alvo := _caramelo_que_afoga(lv)
	var a := var_to_str(Rules.resolve(lv, [alvo], 1)["events"])
	var b := var_to_str(Rules.resolve(lv, [alvo], 1)["events"])
	eq(a, b, "Rules.resolve determinístico")
	if s != null:
		eq(_log(s).size(), 0, "Rules.resolve não toca som")
	_spy_off()

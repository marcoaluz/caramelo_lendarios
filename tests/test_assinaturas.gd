extends "res://tests/base_test.gd"
## P37 — Assinaturas por código (docs/ESTILO_ARTE.md §14.1-14.6; PROMPTS "## P37", Testes
## exigidos) e duas pendências do P36 (pular no pisca-pisca; mensagem vazia na fase 0).
## Só interface: nenhuma regra muda.
##
## API nova acessada por nome (load/call) para o arquivo carregar antes do código existir:
##   scripts/ui/signatures.gd: SIGNATURE_MAX, VICTORY_MAX, DEFEAT_MAX, PHASE4_MAX, IMPACT_PAUSE,
##   IMPACT_KINDS, SIGNATURES, REACTIONS, duration(gid, speed), reaction_duration(kind, speed),
##   impact_pause(kind, speed), should_animate(skipping, instant)
##
## Como os tempos são medidos (tetos da §14.4): com `tests/fixtures/sim_game.gd`, a tela Jogo de
## verdade com relógio simulado. Cada `_step`, `_slide` (0,14 s), `defeat_fly` (0,5 s) e
## `_roll_ball` (0,07 s/casa) vira uma espera no relógio; o teste acorda as esperas em ordem de
## tempo, então duas corrotinas em paralelo (susto + piscar) contam uma vez só. O relógio é em
## segundos de 1×; o 2× real = relógio / `Engine.time_scale` (o código cria tudo com a duração
## de 1×, §14.6). Contrato: entre RESOLVER e `_show_result` toda espera passa por esses quatro
## métodos, e a pausa de impacto é um `_step(Signatures.impact_pause(kind, 1))` antes da reação.
##   vitória = `_show_result` − fim de `_animate`, e o pulo `BoardArt.CHEER_TIME`, ≤ VICTORY_MAX
##   derrota = `_show_result` − fim de `_animate` (com arte, susto + piscar), ≤ DEFEAT_MAX
##   fase de 4 = RESOLVER até `_show_result`, em 1×, nas fases do jogo cujo exemplo da Dica
##     (data/hint_examples.json) usa 4 guardiões, ≤ PHASE4_MAX

const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const BoardArt = preload("res://scripts/ui/board_art.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const SimGame = preload("res://tests/fixtures/sim_game.gd")

const SIG := "res://scripts/ui/signatures.gd"
const PROFILE := "user://teste_assin_perfil.cfg"
const SETTINGS := "user://teste_assin_ajustes.cfg"
const LEGACY := "user://teste_assin_sem_legado.cfg"
const TELEMETRY := "user://teste_assin_ajustes_telemetria.cfg"
const EPS := 0.0001

## Coluna "1×" da tabela 14.2.
const SIG_TIMES := {
	"caramelo": 0.50, "saci": 0.55, "iara": 0.55, "galafuz": 0.50, "cobra": 0.45, "boto": 0.60,
	"batatao": 0.45, "boitata": 0.55, "mula": 0.45, "lobisomem": 0.45, "mae_de_ouro": 0.50,
	"curupira": 0.50,
}
## Coluna "1×" da tabela 14.3 (o `bump` inclui a pausa de impacto: 0,07 + 0,30).
const REACTION_TIMES := {
	"hit": 0.30, "firm": 0.30, "shield": 0.25, "shield_block": 0.20, "shield_lost": 0.25,
	"drown": 0.40, "tonto": 0.50, "burn": 0.50, "bump": 0.37,
}

## Mesmos hashes do P36 (tests/test_derrota_clara.gd, P36-15): o P37 não muda regra nenhuma.
const DETERMINISM_SHA := "d84f1e26971ae7a5fb8405076281832064e5ab63af8e466d483c3d5593b7e41d"  # P67: só a c1-03 trocada (DECISOES 2026-12-21); antes: 82e0d953c21e8b8afcb6bcdb9336d8f1e271943585dade0b4421c1dbf5618c39
const GOLDEN := "res://tests/golden/prototipo.json"
const GOLDEN_SHA := "04ca1692848e5f4c2f369987da0f2911dba050cb4ae0a0606f43469579763a46"  # sem \r


# ---------------------------------------------------------------- helpers

func _sig() -> GDScript:
	if not ResourceLoader.exists(SIG):
		ok(false, "scripts/ui/signatures.gd não existe")
		return null
	var s: GDScript = load(SIG)
	if s == null:
		ok(false, "scripts/ui/signatures.gd não carregou")
	return s


func _const(s: GDScript, name: String) -> Variant:
	var m: Dictionary = s.get_script_constant_map()
	if not m.has(name):
		ok(false, "signatures.gd sem a constante " + name)
		return null
	return m[name]


func _near(a: float, b: float, msg: String) -> void:
	checks += 1
	if absf(a - b) > EPS:
		erros.append("%s (esperado %.4f, veio %.4f)" % [msg, b, a])


## Fase 6x6 de Mata; `inimigos` = [[tipo, x, y], ...]; `casas` = {Vector2i: "~"|"#"}.
func _lv(inimigos: Array, mao: Array, casas: Dictionary = {}) -> Dictionary:
	var mapa: Array = []
	for y in 6:
		var linha := ""
		for x in 6:
			linha += str(casas.get(Vector2i(x, y), "."))
		mapa.append(linha)
	var es: Array = []
	for e in inimigos:
		es.append({"type": e[0], "x": e[1], "y": e[2]})
	return {
		"id": "t-assinatura", "name": "teste", "hint": "teste", "book": 0, "number": 1, "n": 1,
		"map": mapa, "enemies": es, "hand": mao, "par": mao.size(), "period": "dia",
	}


## Derrota: o grileiro (2 de vida) leva o latido e sobra.
func _derrota() -> Dictionary:
	return {"lv": _lv([["grileiro", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Vitória: o lenhador (1 de vida) cai no latido.
func _vitoria() -> Dictionary:
	return {"lv": _lv([["lenhador", 3, 2]], ["caramelo"]), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Bateu: o grileiro é empurrado contra a pedra.
func _bateu() -> Dictionary:
	return {"lv": _lv([["grileiro", 4, 2]], ["caramelo"], {Vector2i(5, 2): "#"}), "pl": [g("caramelo", 0, 2, DIREITA)]}


## Fase 0 com escudo: o Influencer dá escudo ao grileiro antes de qualquer guardião.
func _escudo() -> Dictionary:
	return {"lv": _lv([["grileiro", 1, 1], ["influencer", 1, 0]], ["saci"]), "pl": [g("saci", 2, 2)]}


func _clean() -> void:
	for f in [PROFILE, SETTINGS, TELEMETRY]:
		if FileAccess.file_exists(f):
			DirAccess.remove_absolute(ProjectSettings.globalize_path(f))


func _app(mode: String = "teste") -> Control:
	_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = PROFILE
	app.legacy_path = LEGACY
	app.settings_path = SETTINGS
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	app.settings.arte = true
	app.set_mode(mode)
	return app


func _close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_clean()


## Tela Jogo com relógio simulado, filha do `main` de teste (não é animação instantânea).
func _sim(app: Control) -> Control:
	var sim: Control = SimGame.new()
	app.add_child(sim)
	sim.setup(app)
	sim.instant = false
	return sim


## Abre a fase no simulador e posiciona (pelo mesmo caminho do toque).
func _open(sim: Control, lv: Dictionary, pl: Array) -> void:
	sim.level_index = 0
	sim._show_level(lv)
	UiDriver.place(sim, pl)
	eq(sim.board.placements.size(), pl.size(), "%s: todos posicionados" % lv["id"])


## Resolve no simulador até o Resultado; false se a cadeia não chegou ao `_show_result`.
func _run(sim: Control) -> bool:
	sim.resolve()
	sim.run_all()
	var done: bool = sim.marks.has("result") and sim.marks.has("animate_end")
	ok(done, "%s: a resolução chegou ao Resultado (toda espera passa por _step/_slide/defeat_fly/_roll_ball?)" % sim.level["id"])
	return done


func _new_tweens(base: Array) -> Array:
	var tree: SceneTree = Engine.get_main_loop()
	var out: Array = []
	for tw in tree.get_processed_tweens():
		if not base.has(tw):
			out.append(tw)
	return out


func _game_levels() -> Array:
	var old: int = LevelLoader.launch_override
	LevelLoader.launch_override = 0
	var lvs := LevelLoader.load_game()
	LevelLoader.launch_override = old
	return lvs


## Estado final do tabuleiro igual ao de Rules.resolve (vivo, vida, casa; derrotado sumiu).
func _same_final(sim: Control, r: Dictionary, tag: String) -> void:
	var final: Array = r["enemies"]
	eq(sim.board.enemies.size(), final.size(), tag + ": nº de invasores")
	for want: Dictionary in final:
		var piece: Dictionary = sim.board.enemy(int(want["id"]))
		ok(not piece.is_empty(), "%s: invasor %d no tabuleiro" % [tag, int(want["id"])])
		if piece.is_empty():
			continue
		eq(bool(piece["alive"]), bool(want["alive"]), "%s: invasor %d vivo?" % [tag, int(want["id"])])
		eq(int(piece["hp"]), int(want["hp"]), "%s: invasor %d vida" % [tag, int(want["id"])])
		if bool(want["alive"]):
			eq(Vector2(piece["vis"]), Vector2(want["pos"]), "%s: invasor %d casa" % [tag, int(want["id"])])
		else:
			eq(float(piece["alpha"]), 0.0, "%s: invasor %d derrotado sumiu" % [tag, int(want["id"])])


# ================================================================ tabela (§14.2, §14.3, §14.5)

func test_tabela_de_assinaturas_cobre_os_12_guardioes_da_campanha() -> void:
	var campanha := {}
	for lv in _game_levels():
		for gid in lv["hand"]:
			campanha[str(gid)] = true
	var esperado: Array = campanha.keys()
	esperado.sort()
	var da_tabela: Array = []
	for gid in Guardians.GUARDIANS:
		if not Economy.GUEST_GUARDIANS.has(gid):
			da_tabela.append(gid)
	da_tabela.sort()
	eq(esperado, da_tabela, "guardiões das mãos da campanha = guardians.gd sem os convidados e a Cuca")
	eq(esperado.size(), 12, "12 guardiões na campanha")
	var s := _sig()
	if s == null:
		return
	var sigs: Variant = _const(s, "SIGNATURES")
	if sigs == null:
		return
	var keys: Array = (sigs as Dictionary).keys()
	keys.sort()
	eq(keys, esperado, "SIGNATURES tem exatamente os 12 da campanha (a Cobra é `cobra`)")
	for gid in Economy.GUEST_GUARDIANS:
		ok(not (sigs as Dictionary).has(gid), gid + " fica de fora (tabela GUESTS)")
	ok(not (sigs as Dictionary).has("cobra_grande"), "id da Cobra é `cobra`")


func test_cada_assinatura_cabe_em_0_6_s_e_bate_com_a_tabela() -> void:
	var s := _sig()
	if s == null:
		return
	var max_t: Variant = _const(s, "SIGNATURE_MAX")
	if max_t == null:
		return
	_near(float(max_t), 0.6, "SIGNATURE_MAX")
	var sigs: Dictionary = _const(s, "SIGNATURES")
	for gid in SIG_TIMES:
		ok(sigs.has(gid), gid + " na tabela")
		if not sigs.has(gid):
			continue
		var row: Dictionary = sigs[gid]
		var d := float(s.call("duration", gid, 1))
		ok(d <= 0.6 + EPS, "%s: %.2f s em 1× (teto 0,6)" % [gid, d])
		_near(d, float(SIG_TIMES[gid]), gid + ": duração da tabela 14.2")
		_near(float(row.get("time", -1.0)), float(SIG_TIMES[gid]), gid + ": SIGNATURES.time")
		var trans := int(row.get("trans", -1))
		ok(trans in [Tween.TRANS_SINE, Tween.TRANS_QUAD, Tween.TRANS_CUBIC, Tween.TRANS_BACK],
			"%s: easing só SINE/QUAD/CUBIC/BACK (veio %d)" % [gid, trans])


func test_reacoes_do_invasor_batem_com_a_tabela() -> void:
	var s := _sig()
	if s == null:
		return
	var reactions: Variant = _const(s, "REACTIONS")
	if reactions == null:
		return
	for kind in REACTION_TIMES:
		ok((reactions as Dictionary).has(kind), kind + " em REACTIONS")
		_near(float(s.call("reaction_duration", kind, 1)), float(REACTION_TIMES[kind]), kind + ": reação em 1×")


func test_pausa_de_impacto_so_no_bateu() -> void:
	var s := _sig()
	if s == null:
		return
	_near(float(_const(s, "IMPACT_PAUSE")), 0.07, "IMPACT_PAUSE (60-80 ms)")
	eq(_const(s, "IMPACT_KINDS"), ["bump"], "IMPACT_KINDS")
	_near(float(s.call("impact_pause", "bump", 1)), 0.07, "bump: pausa em 1×")
	for kind in ["hit", "firm", "shield", "shield_block", "shield_lost", "drown", "tonto", "burn", "defeat", "move", "splash"]:
		_near(float(s.call("impact_pause", kind, 1)), 0.0, kind + ": sem pausa")
	# Pela tela: um `_step` de IMPACT_PAUSE por Bateu, nenhum sem Bateu.
	var app := _app()
	var sim := _sim(app)
	for c in [_bateu(), _derrota()]:
		var r := Rules.resolve(c["lv"], c["pl"], 1)
		var bumps := kinds(r).count("bump")
		_open(sim, c["lv"], c["pl"])
		sim.steps = []
		if _run(sim):
			var pausas := 0
			for st: Dictionary in sim.steps:
				if absf(float(st["t"]) - 0.07) < EPS:
					pausas += 1
			eq(pausas, bumps, "pausas de impacto = nº de Bateu (%d)" % bumps)
	ok(kinds(Rules.resolve(_bateu()["lv"], _bateu()["pl"], 1)).has("bump"), "a fase do Bateu tem `bump`")
	_close(app)


func test_2x_divide_todos_os_tempos() -> void:
	var s := _sig()
	if s == null:
		return
	for gid in SIG_TIMES:
		_near(float(s.call("duration", gid, 2)), float(s.call("duration", gid, 1)) / 2.0, gid + ": 2× = metade")
	for kind in REACTION_TIMES:
		_near(float(s.call("reaction_duration", kind, 2)), float(s.call("reaction_duration", kind, 1)) / 2.0, kind + ": 2× = metade")
	_near(float(s.call("impact_pause", "bump", 2)), 0.035, "bump: pausa em 2×")


func test_2x_usa_a_escala_do_motor_e_nao_divide_o_tween() -> void:  # §14.6: dividir também daria 4×
	var app := _app()
	var sim := _sim(app)
	var c := _bateu()
	var por_vel := {}
	for v in [1, 2]:
		_open(sim, c["lv"], c["pl"])
		sim.speed = v  # depois de abrir: `_show_level` lê a velocidade dos ajustes
		sim.steps = []
		sim.now = 0.0
		sim.marks = {}
		if not _run(sim):
			continue
		var ts: Array = []
		for st: Dictionary in sim.steps:
			ts.append(snappedf(float(st["t"]), 0.0001))
			_near(float(st["scale"]), float(v), "%d×: Engine.time_scale durante a resolução" % v)
		por_vel[v] = {"ts": ts, "total": float(sim.marks["result"])}
	if por_vel.size() == 2:
		eq(por_vel[2]["ts"], por_vel[1]["ts"], "mesmas esperas pedidas em 1× e 2× (a escala do motor faz o 2×)")
		_near(float(por_vel[2]["total"]) / 2.0, float(por_vel[1]["total"]) / 2.0, "tempo real em 2× = metade do 1×")
	# A pausa de impacto existe nas duas velocidades (com a duração de 1×).
	if por_vel.has(2):
		ok((por_vel[2]["ts"] as Array).has(0.07), "2×: pausa de impacto pedida com 0,07 (o motor divide)")
	_close(app)


func test_pular_e_instant_nao_animam() -> void:
	var s := _sig()
	if s == null:
		return
	eq(s.call("should_animate", false, false), true, "jogando normal: anima")
	eq(s.call("should_animate", true, false), false, "Pular animação: não anima")
	eq(s.call("should_animate", false, true), false, "instant: não anima")
	eq(s.call("should_animate", true, true), false, "os dois: não anima")


# ================================================================ tetos (§14.4)

func test_teto_da_vitoria_1_2_s() -> void:
	var s := _sig()
	var teto := 1.2
	if s != null:
		_near(float(_const(s, "VICTORY_MAX")), 1.2, "VICTORY_MAX")
	ok(BoardArt.CHEER_TIME <= teto + EPS, "pulo da vitória CHEER_TIME %.2f s ≤ 1,2 s" % BoardArt.CHEER_TIME)
	var app := _app()
	var sim := _sim(app)
	var c := _vitoria()
	ok(Rules.resolve(c["lv"], c["pl"], 1)["win"], "a fase de vitória vence")
	_open(sim, c["lv"], c["pl"])
	ok(sim.board.uses_art(), "com arte (o pulo só existe com arte)")
	if _run(sim):
		var t: float = float(sim.marks["result"]) - float(sim.marks["animate_end"])
		ok(t <= teto + EPS, "vitória: %.2f s do fim de _animate ao Resultado (teto 1,2)" % t)
	_close(app)


func test_teto_da_derrota_1_0_s_com_susto_e_piscar_juntos() -> void:
	var s := _sig()
	if s != null:
		_near(float(_const(s, "DEFEAT_MAX")), 1.0, "DEFEAT_MAX")
	var app := _app()
	var sim := _sim(app)
	var c := _derrota()
	ok(not Rules.resolve(c["lv"], c["pl"], 1)["win"], "a fase de derrota perde")
	_open(sim, c["lv"], c["pl"])
	ok(sim.board.uses_art(), "com arte (o susto só existe com arte)")
	if _run(sim):
		var t: float = float(sim.marks["result"]) - float(sim.marks["animate_end"])
		ok(t <= 1.0 + EPS, "derrota: %.2f s do fim de _animate ao Resultado (teto 1,0)" % t)
		ok(t >= 0.8 - EPS, "derrota: o piscar (BLINK_TIME 0,8 s) continua inteiro (%.2f s)" % t)
	_close(app)


func test_teto_da_fase_de_4_guardioes_5_s_em_1x() -> void:
	var s := _sig()
	if s != null:
		_near(float(_const(s, "PHASE4_MAX")), 5.0, "PHASE4_MAX")
	var hints := HintExamples.load_all()
	var app := _app()
	var sim := _sim(app)
	app.settings.speed = 1
	var medidas := 0
	var pior := 0.0
	var pior_id := ""
	for lv in _game_levels():
		if not hints.has(lv["id"]):
			continue
		var sol: Array = hints[lv["id"]]
		if sol.size() < 4:
			continue
		_open(sim, lv, sol)
		sim.now = 0.0
		sim.marks = {}
		if not _run(sim):
			continue
		medidas += 1
		var t: float = float(sim.marks["result"])
		if t > pior:
			pior = t
			pior_id = str(lv["id"])
		ok(t <= 5.0 + EPS, "%s: %.2f s do RESOLVER ao Resultado em 1× (teto 5,0)" % [lv["id"], t])
	ok(medidas > 0, "há fase do jogo com 4 guardiões no exemplo da Dica")
	print("  [P37] fase de 4 mais lenta: %s %.2f s (%d medidas)" % [pior_id, pior, medidas])
	_close(app)


# ================================================================ Pular, instant e estado final

func test_instant_nao_cria_tween_nem_efeito() -> void:
	var app := _app()
	var game: Control = app.game
	var c := _bateu()
	game.level_index = 0
	game._show_level(c["lv"])
	UiDriver.place(game, c["pl"])
	ok(game.board.uses_art(), "com arte")
	var tree: SceneTree = Engine.get_main_loop()
	var base: Array = tree.get_processed_tweens()
	game.resolve()
	ok(not game.busy, "resolução instantânea terminou")
	eq(_new_tweens(base).size(), 0, "instant: nenhum tween criado")
	eq(game.board.painter.punches, {}, "instant: nenhum golpe")
	eq(game.board.painter.effects, [], "instant: nenhum efeito")
	_close(app)


func test_pular_no_meio_mata_os_tweens_e_nao_cria_outros() -> void:
	var app := _app()
	var sim := _sim(app)
	var c := _bateu()
	_open(sim, c["lv"], c["pl"])
	var tree: SceneTree = Engine.get_main_loop()
	var base: Array = tree.get_processed_tweens()
	sim.resolve()
	sim.advance()  # passa do 1º evento (o `act` do Caramelo)
	ok(sim.busy, "ainda resolvendo")
	sim.skip_animation()
	sim.run_all()
	ok(sim.marks.has("result"), "pulou e chegou ao Resultado")
	for tw: Tween in _new_tweens(base):
		ok(not tw.is_valid() or not tw.is_running(), "pular: nenhum tween da cadeia segue rodando")
	eq(sim.board.painter.punches, {}, "pular: nenhum golpe")
	eq(sim.board.painter.effects, [], "pular: nenhum efeito")
	_close(app)


func test_estado_final_igual_ao_rules_resolve() -> void:
	var app := _app()
	var sim := _sim(app)
	var casos: Array = [_derrota(), _vitoria(), _bateu(), _escudo()]
	var hints := HintExamples.load_all()
	for lv in _game_levels():  # uma fase de 4 guardiões do jogo
		if hints.has(lv["id"]) and (hints[lv["id"]] as Array).size() >= 4:
			casos.append({"lv": lv, "pl": hints[lv["id"]]})
			break
	for pular in [false, true]:
		for c in casos:
			var r := Rules.resolve(c["lv"], c["pl"], 1)
			_open(sim, c["lv"], c["pl"])
			sim.marks = {}
			sim.resolve()
			if pular:
				sim.advance()
				sim.skip_animation()
			sim.run_all()
			ok(sim.marks.has("result"), "%s: chegou ao Resultado" % c["lv"]["id"])
			_same_final(sim, r, "%s%s" % [c["lv"]["id"], " (pulando)" if pular else ""])
	_close(app)


# ================================================================ pendências do P36

func _pulou(id: String) -> int:
	var cf := ConfigFile.new()
	if cf.load(TELEMETRY) != OK:
		return -1
	var fs: Array = cf.get_value("telemetria", "fases", [])
	for f in fs:
		if str(f["id"]) == id:
			return int(f["pulou"])
	return -1


func test_pular_durante_o_pisca_pisca_nao_conta_como_pulou() -> void:
	var app := _app("progressao")
	var sim := _sim(app)
	var c := _derrota()
	var id: String = c["lv"]["id"]
	# controle: pular durante os eventos conta
	_open(sim, c["lv"], c["pl"])
	app.telemetry.open_level(id)
	sim.marks = {}
	sim.resolve()
	sim.advance()
	sim.skip_animation()
	sim.run_all()
	eq(_pulou(id), 1, "pular durante os eventos conta 1")
	# pular com os sobreviventes piscando não conta
	_open(sim, c["lv"], c["pl"])
	sim.marks = {}
	sim.resolve()
	var piscando: bool = sim.advance_until(func(): return not (sim.board.blink_ids as Array).is_empty())
	ok(piscando, "chegou ao pisca-pisca")
	ok(sim.busy and not sim.marks.has("result"), "ainda antes do Resultado")
	sim.skip_animation()
	sim.run_all()
	ok(sim.marks.has("result"), "chegou ao Resultado")
	eq(_pulou(id), 1, "pular no pisca-pisca não soma ao `pulou`")
	_close(app)


func test_mensagem_fica_vazia_quando_a_cadeia_comeca_sem_guardiao() -> void:
	var app := _app()
	var sim := _sim(app)
	var c := _escudo()
	var r := Rules.resolve(c["lv"], c["pl"], 1)
	eq(kinds(r)[0], "shield", "1º evento é o escudo da fase 0")
	_open(sim, c["lv"], c["pl"])
	sim._set_msg("Mensagem de antes")
	sim.resolve()  # para na espera do 1º evento
	ok(sim.busy, "resolvendo")
	eq(sim.msg_label.text, "", "fase 0 (escudo/sujeira): nenhuma mensagem velha nem guardião da vez")
	sim.run_all()
	_close(app)


# ================================================================ regras intactas

func test_golden_do_prototipo_nao_mudou_no_p37() -> void:
	ok(FileAccess.file_exists(GOLDEN), "golden existe")
	var txt := FileAccess.get_file_as_string(GOLDEN).replace("\r", "")
	eq(txt.sha256_text(), GOLDEN_SHA, "arquivo do golden igual ao de antes do P37")


func _fmt(ex: Array) -> String:
	var parts: Array = []
	for p in ex:
		var c: Vector2i = p["cell"]
		var part := "%s(%d,%d)d%d" % [p["type"], c.x, c.y, int(p.get("dir", 0))]
		if p.has("target"):
			part += "t(%d,%d)" % [p["target"].x, p["target"].y]
		parts.append(part)
	return " ".join(parts)


func test_hash_do_determinismo_nao_mudou_no_p37() -> void:  # mesma conta da passada A de tools/determinism_check.gd
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var n := 0
	for lv in LevelLoader.load_all():
		if lv.has("error") or lv.has("guest"):  # as fases dos Convidados vieram depois deste golden
			continue
		n += 1
		var sol: Dictionary = Rules.solve(lv, 1)
		var ex: Array = sol["example"]
		var out := {
			"par": int(sol["par"]), "count": int(sol["count"]), "complete": bool(sol["complete"]),
			"by_size": var_to_str(sol["by_size"]), "example": _fmt(ex),
		}
		for p in [1, 2, 3]:
			var r: Dictionary = Rules.resolve(lv, ex.duplicate(true), p)
			out["resolve_p%d" % p] = var_to_str(r)
			if p == 1:
				out["win_p1"] = bool(r["win"])
				var evs: Array = r["events"]
				out["n_events"] = evs.size()
		var block := "## %s\n" % lv["id"]
		for key in out:
			block += "%s = %s\n" % [key, str(out[key])]
		hasher.update(block.to_utf8_buffer())
	ok(n > 0, "fases carregadas")
	eq(hasher.finish().hex_encode(), DETERMINISM_SHA, "hash do determinism igual ao de antes do P37")

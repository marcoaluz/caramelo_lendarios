extends "res://tests/base_test.gd"
## P27 — Telemetria local (docs/TESTE_HUMANO.md, "Telemetria local: formato exato", T1-T9).
## API alvo de scripts/ui/telemetry.gd (instância, `Telemetry.new()`):
##   var enabled: bool (padrão true; pode ser atribuída antes do setup)
##   setup(path: String, now_s: Callable, today: Callable)  # lê o arquivo e inicia a sessão
##   set_enabled(on: bool)      # ligar começa sessão nova; desligar descarta a visita aberta
##   open_level(id: String)     # abrir fase (fecha a visita anterior)
##   on_resolve()               # gancho RESOLVER
##   on_skip()                  # "Pular animação" apertado (só o botão)
##   on_result(win: bool, stars: int, enemies: Array)   # derrota: stars = 0
##   on_hint()                  # dica nova mostrada
##   on_retry()                 # "Tentar de novo"
##   leave()                    # sair da fase
##   pause() / resume()         # app pausado / retomado
##   export_text() -> String    # texto da T7
##   clear()                    # Apagar dados do teste
## Os testes conferem o arquivo gravado (ConfigFile) e o texto exportado, não o estado interno.

const TELEMETRY := "res://scripts/ui/telemetry.gd"
const SEC := "telemetria"
const DIR := "user://"


# ---------------------------------------------------------------- helpers

func _path(name: String) -> String:
	var p := "%steste_telemetria_%s.cfg" % [DIR, name]
	_rm(p)
	return p


func _rm(p: String) -> void:
	if FileAccess.file_exists(p):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(p))


func _clock(d: String = "2027-01-05") -> Dictionary:
	return {"t": 0.0, "d": d}


## Cria e prepara a telemetria; null (e falha registrada) se o script não existe.
func _make(path: String, clk: Dictionary, enabled: bool = true) -> Object:
	if not ResourceLoader.exists(TELEMETRY):
		ok(false, "scripts/ui/telemetry.gd não existe")
		return null
	var s: GDScript = load(TELEMETRY)
	var t = s.new()
	t.enabled = enabled
	t.setup(path, func(): return clk["t"], func(): return clk["d"])
	return t


func _drop(t: Object) -> void:
	if t is Node:
		(t as Node).free()


func _at(clk: Dictionary, secs: float) -> void:
	clk["t"] = secs


func _en(id: int, type: String, hp: int, x: int, y: int, alive: bool = true) -> Dictionary:
	return {"id": id, "type": type, "hp": hp, "pos": Vector2i(x, y), "alive": alive}


func _load_cfg(path: String) -> Dictionary:
	var c := ConfigFile.new()
	if c.load(path) != OK:
		return {}
	var out := {}
	for k in c.get_section_keys(SEC):
		out[k] = c.get_value(SEC, k)
	return out


func _sessoes(path: String) -> Array:
	var d := _load_cfg(path)
	return d.get("sessoes", [])


func _fase_de(path: String, id: String) -> Dictionary:
	var d := _load_cfg(path)
	var fs: Array = d.get("fases", [])
	for f in fs:
		if f["id"] == id:
			return f
	return {}


func _fases_n(path: String) -> int:
	var d := _load_cfg(path)
	var fs: Array = d.get("fases", [])
	return fs.size()


## RESOLVER seguido de resultado.
func _jogada(t: Object, win: bool, s: int, enemies: Array = []) -> void:
	t.on_resolve()
	t.on_result(win, s, enemies)


func _linhas(t: Object) -> Array:
	var txt: String = t.export_text()
	return Array(txt.split("\n"))


func _valid_fase(id: String) -> Dictionary:
	return {"id": id, "tentativas": 1, "derrotas": 0, "vitorias": 1, "estrelas": 1,
		"segundos": 5, "dicas": 0, "tentar_de_novo": 0, "apos_vencer": 0, "subiu": 0,
		"pulou": 0, "sobras": []}


# ---------------------------------------------------------------- T9 casos

## Caso 1
func test_primeiro_resolver_gravado_uma_vez_por_sessao() -> void:
	var p := _path("c1")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	_at(clk, 10)
	t.open_level("c1-01")
	_at(clk, 47)
	t.on_resolve()
	_at(clk, 200)
	t.on_resolve()
	_drop(t)
	var ss := _sessoes(p)
	eq(ss.size(), 1, "uma sessão gravada")
	eq(ss[0]["primeiro_resolver"], 47, "1º RESOLVER da sessão 1 é 47, não 200")

	var clk2 := _clock("2027-01-05")
	var t2 := _make(p, clk2)
	_at(clk2, 30)
	t2.open_level("c1-01")
	t2.on_resolve()
	_drop(t2)
	var ss2 := _sessoes(p)
	eq(ss2.size(), 2, "duas sessões")
	eq(ss2[0]["primeiro_resolver"], 47, "sessão 1 intacta")
	eq(ss2[1]["primeiro_resolver"], 30, "sessão 2 = 30")
	eq(ss2[1]["data"], "2027-01-05", "data da sessão 2")
	eq(_load_cfg(p)["sessoes_total"], 2, "sessoes_total 2")
	_rm(p)


## Caso 2
func test_derrotas_somam_por_fase_e_onde_travou() -> void:
	var p := _path("c2")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	var sobra := [_en(0, "lenhador", 1, 1, 1)]
	t.open_level("c1-02")
	_jogada(t, false, 0, sobra)
	_jogada(t, false, 0, sobra)
	t.open_level("c1-03")
	_jogada(t, false, 0, sobra)
	var f2 := _fase_de(p, "c1-02")
	eq(f2["derrotas"], 2, "c1-02 derrotas 2")
	eq(f2["tentativas"], 2, "c1-02 tentativas 2")
	eq(_fase_de(p, "c1-03")["derrotas"], 1, "c1-03 derrotas 1")
	ok(_linhas(t).has("onde travou: c1-02, derrotas 2"), "linha 'onde travou'")
	_drop(t)
	_rm(p)


## Caso 3
func test_vitoria_e_estrelas_sem_subir_quando_menor() -> void:
	var p := _path("c3")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	_jogada(t, true, 2)
	_jogada(t, true, 1)
	var f := _fase_de(p, "c1-01")
	eq(f["vitorias"], 2, "vitórias 2")
	eq(f["estrelas"], 2, "melhor estrela fica 2")
	eq(f["subiu"], 0, "não subiu")
	eq(f["apos_vencer"], 1, "só o 2º RESOLVER foi depois de vencer")
	_drop(t)
	_rm(p)


## Caso 4
func test_repeticao_por_estrelas_detectada() -> void:
	var p := _path("c4")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	_jogada(t, true, 1)
	t.leave()
	t.open_level("c1-01")
	_jogada(t, true, 3)
	var f := _fase_de(p, "c1-01")
	eq(f["subiu"], 1, "subiu 1")
	eq(f["apos_vencer"], 1, "após vencer 1")
	eq(f["estrelas"], 3, "estrelas 3")
	ok(_linhas(t).has("repetiu por estrelas: sim, c1-01"), "linha 'repetiu por estrelas: sim'")
	_drop(t)
	_rm(p)


## Caso 5
func test_mesma_estrela_nao_conta_como_subir() -> void:
	var p := _path("c5")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	_jogada(t, true, 2)
	_jogada(t, true, 2)
	eq(_fase_de(p, "c1-01")["subiu"], 0, "estrela igual não sobe")
	ok(_linhas(t).has("repetiu por estrelas: não"), "linha 'repetiu por estrelas: não'")
	_drop(t)
	_rm(p)


## Caso 6 (as recusas ficam em main.use_hint e não chamam on_hint)
func test_dicas_somam_por_fase_e_no_total() -> void:
	var p := _path("c6")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	t.on_hint()
	t.on_hint()
	t.open_level("c1-02")
	t.on_hint()
	eq(_fase_de(p, "c1-01")["dicas"], 2, "c1-01 dicas 2")
	eq(_fase_de(p, "c1-02")["dicas"], 1, "c1-02 dicas 1")
	ok(_linhas(t).has("dicas usadas: 3"), "linha 'dicas usadas: 3'")
	ok(not _load_cfg(p).has("dicas"), "total de dicas não é gravado")
	_drop(t)
	_rm(p)


## Caso 7
func test_desligado_nao_grava_e_ligar_comeca_sessao_nova() -> void:
	var p := _path("c7")
	var clk := _clock()
	var t := _make(p, clk, false)
	if t == null:
		return
	_at(clk, 5)
	t.open_level("c1-01")
	_at(clk, 20)
	_jogada(t, false, 0, [_en(0, "lenhador", 1, 1, 1)])
	t.on_hint()
	t.on_retry()
	_at(clk, 40)
	t.leave()
	ok(not FileAccess.file_exists(p), "desligado: arquivo não existe")
	_at(clk, 100)
	t.set_enabled(true)
	var d := _load_cfg(p)
	eq(d.get("sessoes_total", -1), 1, "ligar: sessoes_total 1")
	_at(clk, 130)
	t.open_level("c1-01")
	t.on_resolve()
	var ss := _sessoes(p)
	eq(ss.size(), 1, "uma sessão")
	eq(ss[0]["primeiro_resolver"], 30, "início da sessão = instante do ligar (130 - 100)")
	_drop(t)
	_rm(p)


## Caso 8
func test_apagar_remove_telemetria_e_nao_mexe_no_perfil() -> void:
	var p := _path("c8")
	var perfil := "user://teste_telemetria_c8_perfil.cfg"
	var pc := ConfigFile.new()
	pc.set_value("perfil", "estrelas", 7)
	pc.save(perfil)
	var antes := FileAccess.get_file_as_bytes(perfil)
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	_jogada(t, true, 2)
	t.on_hint()
	ok(FileAccess.file_exists(p), "arquivo existe antes de apagar")
	t.clear()
	ok(not FileAccess.file_exists(p), "apagar remove telemetria.cfg")
	ok(FileAccess.get_file_as_bytes(perfil) == antes, "perfil com bytes idênticos")
	var linhas := _linhas(t)
	ok(linhas.has("sessões: 1"), "export: sessões 1")
	ok(linhas.has("fases jogadas: 0"), "export: fases jogadas 0")
	for l in linhas:
		ok(not String(l).begins_with("fase "), "sem linhas 'fase'")
	_drop(t)
	_rm(p)
	_rm(perfil)


## Caso 9
func test_texto_exportado_snapshot_completo() -> void:
	var p := _path("c9")
	var clk := _clock("2027-01-04")
	var t := _make(p, clk)
	if t == null:
		return
	_at(clk, 10)
	t.open_level("c1-01")
	_at(clk, 47)
	t.on_resolve()
	t.on_result(false, 0, [_en(0, "lenhador", 1, 1, 3)])
	_at(clk, 60)
	t.on_retry()
	_at(clk, 75)
	t.on_resolve()
	t.on_skip()
	t.on_result(true, 1, [])
	_at(clk, 80)
	t.leave()
	_at(clk, 90)
	t.open_level("c1-02")
	_at(clk, 100)
	t.on_hint()
	_at(clk, 130)
	t.on_resolve()
	t.on_result(false, 0, [_en(0, "grileiro", 1, 2, 4), _en(1, "turista", 2, 0, 4)])
	_at(clk, 135)
	t.on_retry()
	_at(clk, 140)
	t.on_resolve()
	t.on_result(false, 0, [_en(0, "grileiro", 1, 2, 4)])
	_at(clk, 150)
	t.leave()
	_at(clk, 160)
	t.open_level("c1-01")
	_at(clk, 170)
	t.on_resolve()
	t.on_result(true, 3, [])
	_at(clk, 185)
	t.open_level("inf-0007")
	_at(clk, 200)
	t.on_resolve()
	t.on_result(true, 2, [])
	_at(clk, 212)
	t.leave()
	_drop(t)

	var clk2 := _clock("2027-01-05")
	var t2 := _make(p, clk2)
	_at(clk2, 5)
	t2.open_level("2027-01-05")
	_at(clk2, 45)
	t2.on_resolve()
	t2.on_skip()
	t2.on_result(false, 0, [_en(0, "drone", 1, 3, 1)])
	_at(clk2, 70)
	t2.leave()

	var esperado := "\n".join([
		"Caramelo e os Lendários · dados do teste",
		"formato: 1",
		"sessões: 2",
		"sessão 1: 2027-01-04, 1º RESOLVER: 47 s",
		"sessão 2: 2027-01-05, 1º RESOLVER: 45 s",
		"tempo até o 1º RESOLVER: 47 s",
		"onde travou: c1-02, derrotas 2",
		"travou (mais de 5 derrotas): -",
		"repetiu por estrelas: sim, c1-01",
		"dicas usadas: 1",
		"pular animação: 2",
		"fases jogadas: 4",
		"fase c1-01: tentativas 3, derrotas 1, vitórias 2, estrelas 3, segundos 95, dicas 0, tentar de novo 1, após vencer 1, subiu estrelas 1, pular animação 1",
		"  derrota na tentativa 1: lenhador 1 (1,3)",
		"fase c1-02: tentativas 2, derrotas 2, vitórias 0, estrelas 0, segundos 60, dicas 1, tentar de novo 1, após vencer 0, subiu estrelas 0, pular animação 0",
		"  derrota na tentativa 1: turista 2 (0,4); grileiro 1 (2,4)",
		"  derrota na tentativa 2: grileiro 1 (2,4)",
		"fase inf-0007: tentativas 1, derrotas 0, vitórias 1, estrelas 2, segundos 27, dicas 0, tentar de novo 0, após vencer 0, subiu estrelas 0, pular animação 0",
		"fase 2027-01-05: tentativas 1, derrotas 1, vitórias 0, estrelas 0, segundos 65, dicas 0, tentar de novo 0, após vencer 0, subiu estrelas 0, pular animação 1",
		"  derrota na tentativa 1: drone 1 (3,1)",
		"fim",
	])
	eq(t2.export_text(), esperado, "texto exportado idêntico ao snapshot")
	_drop(t2)
	_rm(p)


## Caso 10
func test_arquivo_corrompido_recomeca_sem_travar() -> void:
	var p := _path("c10")
	# 1) lixo
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string("[[[lixo")
	f.close()
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	var d := _load_cfg(p)
	eq(d.get("sessoes_total", -1), 1, "lixo: sessoes_total 1 (só a nova)")
	eq(_fases_n(p), 0, "lixo: sem fases")
	eq(_sessoes(p).size(), 1, "lixo: só a sessão nova, arquivo regravado válido")
	_drop(t)

	# 2) versao 2
	var c := ConfigFile.new()
	c.set_value(SEC, "versao", 2)
	c.set_value(SEC, "sessoes_total", 5)
	c.set_value(SEC, "sessoes", [{"data": "2027-01-01", "primeiro_resolver": 3}])
	c.set_value(SEC, "fases", [_valid_fase("c1-01")])
	c.save(p)
	var t2 := _make(p, _clock())
	d = _load_cfg(p)
	eq(d.get("sessoes_total", -1), 1, "versao 2: sessoes_total 1")
	eq(_fases_n(p), 0, "versao 2: fases vazias")
	eq(_sessoes(p).size(), 1, "versao 2: só a sessão nova")
	_drop(t2)

	# 3) uma entrada válida e uma com float
	var ruim := _valid_fase("c1-02")
	ruim["tentativas"] = 1.5
	var c3 := ConfigFile.new()
	c3.set_value(SEC, "versao", 1)
	c3.set_value(SEC, "sessoes_total", 0)
	c3.set_value(SEC, "sessoes", [])
	c3.set_value(SEC, "fases", [_valid_fase("c1-01"), ruim])
	c3.save(p)
	var t3 := _make(p, _clock())
	eq(_fases_n(p), 1, "entrada inválida descartada, a válida fica")
	eq(_fase_de(p, "c1-01").get("id", ""), "c1-01", "ficou a entrada válida")
	eq(_load_cfg(p)["sessoes_total"], 1, "sessoes_total corrigido para as guardadas + a nova")
	_drop(t3)
	_rm(p)


## Caso 11
func test_desafio_e_infinito_tem_ids_proprios() -> void:
	var p := _path("c11")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("2027-01-05")
	_jogada(t, true, 2)
	t.open_level("inf-0007")
	_jogada(t, false, 0, [_en(0, "lenhador", 1, 1, 1)])
	var ls := _linhas(t)
	var tem_d := false
	var tem_i := false
	for l in ls:
		var s := String(l)
		if s.begins_with("fase 2027-01-05: "):
			tem_d = true
		if s.begins_with("fase inf-0007: "):
			tem_i = true
		ok(not s.begins_with("fase c1-"), "nada em c1-…")
	ok(tem_d, "linha da fase do Desafio")
	ok(tem_i, "linha da fase do Infinito")
	eq(_fase_de(p, "2027-01-05")["vitorias"], 1, "Desafio: vitória própria")
	eq(_fase_de(p, "inf-0007")["derrotas"], 1, "Infinito: derrota própria")
	_drop(t)
	_rm(p)


## Caso 12
func test_varredura_sem_id_de_aparelho_e_sem_rede() -> void:
	var proibidos_geral := ["OS.get_unique_id", "HTTPRequest", "HTTPClient", "StreamPeerTCP",
		"TCPServer", "PacketPeerUDP", "WebSocketPeer", "WebRTC", "JavaScriptBridge"]
	var proibidos_tele := ["get_model_name", "get_processor_name", "get_environment",
		"get_time", "get_datetime"]
	ok(ResourceLoader.exists(TELEMETRY), "scripts/ui/telemetry.gd existe")
	var pilha: Array = ["res://scripts"]
	while not pilha.is_empty():
		var dir: String = pilha.pop_back()
		for sub in DirAccess.get_directories_at(dir):
			pilha.append(dir + "/" + sub)
		for fn in DirAccess.get_files_at(dir):
			if not fn.ends_with(".gd"):
				continue
			var path: String = dir + "/" + fn
			var txt := FileAccess.get_file_as_string(path)
			for w in proibidos_geral:
				ok(not txt.contains(w), "%s usa '%s'" % [path, w])
			if path == TELEMETRY:
				for w in proibidos_tele:
					ok(not txt.contains(w), "telemetry.gd usa '%s'" % w)


## Caso 13
func test_sobras_de_derrota_real_em_ordem_y_x() -> void:
	var p := _path("c13")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	var lv := fase(["......", "......", "......", "......", "......", "......"], [], {
		"par": 1,
		"enemies": [
			{"type": "lenhador", "x": 4, "y": 3},
			{"type": "grileiro", "x": 1, "y": 0},
			{"type": "trator", "x": 0, "y": 3},
		],
	})
	var r := resolver(lv, [], 1)
	eq(r["win"], false, "sem guardiões é derrota")
	t.open_level("c1-01")
	t.on_resolve()
	t.on_result(false, 0, r["enemies"])
	var f := _fase_de(p, "c1-01")
	var sobras: Array = f.get("sobras", [])
	eq(sobras.size(), 1, "uma sobra")
	if sobras.size() == 1:
		eq(sobras[0], "derrota na tentativa 1: grileiro 2 (1,0); trator 3 (0,3); lenhador 1 (4,3)",
			"sobreviventes em ordem y,x")
	_drop(t)
	_rm(p)


## Caso 14
func test_sobras_ignoram_mortos_e_desempatam_por_id() -> void:
	var p := _path("c14")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	t.on_resolve()
	t.on_result(false, 0, [
		_en(0, "grileiro", 1, 2, 4),
		_en(1, "lenhador", 0, 5, 1, false),
		_en(2, "turista", 2, 0, 4),
		_en(3, "drone", 1, 3, 1),
		_en(4, "lenhador", 1, 3, 1),
	])
	var sobras: Array = _fase_de(p, "c1-01").get("sobras", [])
	eq(sobras.size(), 1, "uma sobra")
	if sobras.size() == 1:
		eq(sobras[0], "derrota na tentativa 1: drone 1 (3,1); lenhador 1 (3,1); turista 2 (0,4); grileiro 1 (2,4)",
			"morto fora; empate de casa por id")
	_drop(t)
	_rm(p)


## Caso 15
func test_pular_animacao_conta_uma_por_resolucao() -> void:
	var p := _path("c15")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	t.on_resolve()
	t.on_skip()
	t.on_result(false, 0, [_en(0, "lenhador", 1, 1, 1)])
	t.on_resolve()
	t.on_result(false, 0, [_en(0, "lenhador", 1, 1, 1)])
	t.on_resolve()
	t.on_skip()
	t.on_skip()
	t.on_result(true, 1, [])
	eq(_fase_de(p, "c1-01")["pulou"], 2, "pulou 2 (a 3ª conta uma só vez)")
	ok(_linhas(t).has("pular animação: 2"), "linha 'pular animação: 2'")
	# modo instant: main não chama on_skip; resolução sem botão não muda a conta
	t.on_resolve()
	t.on_result(true, 1, [])
	eq(_fase_de(p, "c1-01")["pulou"], 2, "resolução sem o botão não muda")
	_drop(t)
	_rm(p)


## Caso 16
func test_teto_de_1800_s_por_trecho_e_abrir_fecha_a_anterior() -> void:
	var p := _path("c16")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	_at(clk, 0)
	t.open_level("c1-01")
	_at(clk, 2500)
	t.leave()
	_at(clk, 3000)
	t.open_level("c1-01")
	_at(clk, 3040)
	t.open_level("c1-02")
	eq(_fase_de(p, "c1-01")["segundos"], 1840, "1800 (teto) + 40")
	_drop(t)
	_rm(p)


## Caso 17
func test_pausar_soma_o_trecho_e_retomar_reabre() -> void:
	var p := _path("c17")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	_at(clk, 0)
	t.open_level("c1-01")
	_at(clk, 100)
	t.pause()
	_at(clk, 5000)
	t.resume()
	_at(clk, 5030)
	t.leave()
	eq(_fase_de(p, "c1-01")["segundos"], 130, "100 + 30, o tempo pausado não conta")
	_drop(t)
	_rm(p)


## Caso 18
func test_vinte_e_uma_derrotas_guardam_as_20_ultimas_sobras() -> void:
	var p := _path("c18")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.open_level("c1-01")
	for i in 21:
		_jogada(t, false, 0, [_en(0, "lenhador", 1, 1, 1)])
	var f := _fase_de(p, "c1-01")
	eq(f["derrotas"], 21, "derrotas 21")
	var sobras: Array = f["sobras"]
	eq(sobras.size(), 20, "20 sobras")
	if sobras.size() == 20:
		eq(sobras[0], "derrota na tentativa 2: lenhador 1 (1,1)", "a mais antiga é a tentativa 2")
		eq(sobras[19], "derrota na tentativa 21: lenhador 1 (1,1)", "a mais nova é a 21")
	ok(_linhas(t).has("travou (mais de 5 derrotas): c1-01"), "linha 'travou (mais de 5 derrotas)'")
	_drop(t)
	_rm(p)


## Caso 19 (Modo Teste/sandbox: main não chama open_level; sem visita nada grava)
func test_sem_visita_aberta_resolver_e_resultado_nao_criam_fase() -> void:
	var p := _path("c19")
	var clk := _clock()
	var t := _make(p, clk)
	if t == null:
		return
	t.on_resolve()
	t.on_result(false, 0, [_en(0, "lenhador", 1, 1, 1)])
	t.on_hint()
	t.on_retry()
	t.leave()
	eq(_fases_n(p), 0, "nenhuma entrada de fase criada")
	for l in _linhas(t):
		ok(not String(l).begins_with("fase "), "export sem linhas 'fase'")
	_drop(t)
	_rm(p)


# ---------------------------------------------------------------- extras

func test_sessoes_guardadas_param_em_100_mas_o_total_continua() -> void:
	var p := _path("extra100")
	var ss: Array = []
	for i in 100:
		ss.append({"data": "2027-01-01", "primeiro_resolver": -1})
	var c := ConfigFile.new()
	c.set_value(SEC, "versao", 1)
	c.set_value(SEC, "sessoes_total", 100)
	c.set_value(SEC, "sessoes", ss)
	c.set_value(SEC, "fases", [])
	c.save(p)
	var t := _make(p, _clock())
	if t == null:
		return
	eq(_load_cfg(p)["sessoes_total"], 101, "total continua contando")
	eq(_sessoes(p).size(), 100, "só as 100 primeiras ficam")
	_drop(t)
	_rm(p)


# ---------------------------------------------------------------- tela de jogo (main de verdade)
## Montam o `main` real com ajustes isolados; a telemetria vai para `<ajustes>_telemetria.cfg`.

const UiDriver = preload("res://tools/ui_driver.gd")
const Guardians = preload("res://scripts/data/guardians.gd")
const T_PROFILE := "user://teste_tela_tel_perfil.cfg"
const T_SETTINGS := "user://teste_tela_tel_ajustes.cfg"
const T_LEGACY := "user://teste_tela_tel_sem_legado.cfg"
const T_TEL := "user://teste_tela_tel_ajustes_telemetria.cfg"
const T_DAY := "2027-01-04"


func _t_clean() -> void:
	for f in [T_PROFILE, T_SETTINGS, T_TEL]:
		_rm(f)


func _t_app() -> Control:
	_t_clean()
	var app: Control = load("res://scenes/main.tscn").instantiate()
	app.profile_path = T_PROFILE
	app.legacy_path = T_LEGACY
	app.settings_path = T_SETTINGS
	app.today_override = T_DAY
	var tree: SceneTree = Engine.get_main_loop()
	tree.root.add_child(app)
	app.game.instant = true
	return app


func _t_close(app: Control) -> void:
	app.get_parent().remove_child(app)
	app.free()
	Engine.time_scale = 1.0
	_t_clean()


func _t_example(lv: Dictionary) -> Array:
	var sol: Array = Rules.solve(lv, 1, 99, 1)["example"]
	return sol


func test_tela_modo_teste_na_campanha_nao_cria_fase() -> void:
	var app := _t_app()
	app.set_mode("teste")
	app.play_level(0)
	UiDriver.place(app.game, _t_example(app.game.level))
	app.game.resolve()
	eq(_fases_n(T_TEL), 0, "Modo Teste: resolver não cria fase no arquivo")
	# controle: o mesmo na Progressão registra a fase
	app.set_mode("progressao")
	app.play_level(0)
	UiDriver.place(app.game, _t_example(app.game.level))
	app.game.resolve()
	var id: String = app.levels[0]["id"]
	eq(_fase_de(T_TEL, id).get("tentativas", -1), 1, "Progressão: a fase %s registra 1 tentativa" % id)
	_t_close(app)


func test_tela_sandbox_nao_cria_fase() -> void:
	var app := _t_app()
	if app.levels.size() <= app.game_count:
		ok(false, "sem fases de sandbox")
		_t_close(app)
		return
	var i: int = app.game_count
	ok(app.is_sandbox(i), "fase %d é do sandbox" % i)
	app.game.start_level(i)
	UiDriver.place(app.game, _t_example(app.game.level))
	app.game.resolve()
	eq(_fases_n(T_TEL), 0, "sandbox na Progressão: nenhuma fase no arquivo")
	_t_close(app)


func test_tela_dica_repetida_conta_uma_vez() -> void:
	var app := _t_app()
	app.play_level(0)
	var id: String = app.levels[0]["id"]
	app.game.use_hint()
	ok(not app.game.board.hint.is_empty(), "1ª dica marcou uma casa")
	app.game.use_hint()
	eq(_fase_de(T_TEL, id).get("dicas", -1), 1, "mesma marca duas vezes: dicas = 1")
	_t_close(app)


func test_tela_dica_recusada_por_guardiao_atrapalhando_nao_conta() -> void:
	var app := _t_app()
	var game: Control = app.game
	app.settings.debug = true  # abre fases bloqueadas sem virar Modo Teste
	var achou := false
	for i in app.game_count:
		app.play_level(i)
		var sol: Array = _t_example(game.level)
		if sol.size() < 2:
			continue
		var q0: Dictionary = sol[0]
		var q1: Dictionary = sol[1]
		if Rules.placement_error(game.level, [], q1["type"], q0["cell"]) != "":
			continue
		# o guardião 2 ocupa a casa do 1: a dica recusa ("tire ... do tabuleiro")
		UiDriver.place(game, [{"type": q1["type"], "cell": q0["cell"], "dir": 0}])
		game.use_hint()
		ok(game.msg_label.text.begins_with("Dica: tire"), "recusa pede para tirar (%s)" % game.msg_label.text)
		ok(game.board.hint.is_empty(), "recusa não marca casa")
		var f := _fase_de(T_TEL, str(game.level["id"]))
		ok(not f.is_empty(), "a visita da fase existe")
		eq(f.get("dicas", -1), 0, "dica recusada: dicas = 0")
		achou = true
		break
	ok(achou, "achou fase com guardião ocupando a casa de outro")
	_t_close(app)


func test_tela_resolver_sem_guardiao_nao_conta_tentativa() -> void:
	var app := _t_app()
	app.play_level(0)
	var id: String = app.levels[0]["id"]
	app.game.resolve()
	var f := _fase_de(T_TEL, id)
	ok(not f.is_empty(), "a visita da fase existe")
	eq(f.get("tentativas", -1), 0, "RESOLVER sem guardião: tentativas = 0")
	_t_close(app)


func test_tela_desafio_do_dia_usa_a_data_como_id() -> void:
	var app := _t_app()
	app.open_daily()
	eq(app.current, "game", "abriu o Desafio")
	var f := _fase_de(T_TEL, T_DAY)
	ok(not f.is_empty(), "entrada com a data do dia como id")
	eq(_fases_n(T_TEL), 1, "só a entrada do Desafio")
	_t_close(app)


func test_tela_infinito_usa_inf_com_quatro_digitos() -> void:
	var app := _t_app()
	app.play_infinite(7)
	eq(app.current, "game", "abriu o Infinito")
	ok(not _fase_de(T_TEL, "inf-0007").is_empty(), "entrada inf-0007")
	eq(_fases_n(T_TEL), 1, "só a entrada do Infinito")
	_t_close(app)

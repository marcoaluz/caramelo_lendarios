extends "res://tests/base_test.gd"
## P32: comando `audit` (docs/AUDITORIA.md; casos numerados conforme o §11).
## tools/audit_levels.gd é carregado em tempo de execução: sem ele, cada teste falha sozinho
## e o runner segue.
## Fases que o lote A vai refazer vêm de cópias congeladas em tests/fixtures/audit/.

const TOOL := "res://tools/audit_levels.gd"
const FIXTURES := "res://tests/fixtures/audit/"
const OUT := "user://teste_audit"
const GOLDEN := "res://tests/golden/prototipo.json"
const Golden = preload("res://tools/make_golden.gd")

const API := ["select_levels", "parse_tipos", "count_placements", "is_soma", "push_change",
	"needs_push", "greedy", "fmt_solution", "audit_row", "csv_text", "summary_text", "run"]

const HEADER := "id,capitulo,numero,nome,tutorial,tipo,periodo,mao,tam_mao,par,invasores,n_invasores,vida_total,posicionamentos,solucoes,conjuntos_de_casas,chute_pct,um_em,soma_sols,soma,soma_exemplo,gulosa_a,gulosa_b,gulosa_a_pct,gulosa_b_pct,caramelo_na_mao,empurrao_muda_sols,empurrao_muda,empurrao_exemplo,empurrao_necessario_sols,ev_bump,ev_tonto,ev_burn,ev_splash,ev_move,ev_pull,ev_charm,ev_drown,ev_firm,ev_shield_block,ev_shield_lost,ev_ricochet,ev_blaze,ev_fire_trail,ev_dirty,ev_gold,repete,avisos"

const RESUMO_C112 := """Caramelo e os Lendários · audit
formato: 1
filtro: c1-12
fases: 1 (tutoriais: 0)
aviso soma: 1 (c1-12)
aviso chute: 0 (-)
soma: sim 1, parcial 0, não 0 (mão >= 2, não tutorial)
empurrão muda outro guardião: sim 0, parcial 0, não 1 (0% sim; meta 75%)
empurrão parcial: -
empurrão não: c1-12
gulosa vence: A 0, B 1 (de 1 não tutoriais)
capítulo 1: fases 1, soluções (mediana) 5.0, chute (mediana) 0.0050%, aviso soma 1, aviso chute 0, empurrão sim 0 de 1
fim
"""

const PENDENTE := "o teste não chegou ao fim (erro de execução)"

## A execução de cap1 serve aos casos 6, 10 e 21: roda uma vez só.
static var _cap1: Dictionary = {}


# ---------------------------------------------------------------- auxiliares

## O script da ferramenta, ou null (com o erro registrado). Um erro de execução no meio de um
## teste não pode contar como "ok": o PENDENTE só sai em _fim().
func _tool() -> Variant:
	if not FileAccess.file_exists(TOOL):
		ok(false, "tools/audit_levels.gd ainda não existe")
		return null
	var s: GDScript = load(TOOL)
	if s == null:
		ok(false, "tools/audit_levels.gd não carregou")
		return null
	var nomes := []
	for m in s.get_script_method_list():
		nomes.append(m["name"])
	for f in API:
		if not nomes.has(f):
			ok(false, "tools/audit_levels.gd sem a função %s (AUDITORIA §9)" % f)
			return null
	erros.append(PENDENTE)
	return s


func _fim() -> void:
	erros.erase(PENDENTE)


func _fixture(id: String) -> Dictionary:
	var lv := LevelLoader.load_file(FIXTURES + id + ".json")
	ok(not lv.has("error"), "fixture %s carrega: %s" % [id, str(lv.get("error", ""))])
	return lv


func _entry(id: String, index: int, capitulo: int, numero: int) -> Dictionary:
	return {"level": _fixture(id), "index": index, "capitulo": capitulo, "numero": numero}


func _c112() -> Dictionary:
	return _entry("c1-12", 21, 1, 12)


func _row(a: Variant, entry: Dictionary, tipo: String) -> Dictionary:
	var id: String = entry["level"]["id"]
	return a.audit_row(entry, [entry], {id: tipo})


func _campo(r: Dictionary, coluna: String, esperado: String) -> void:
	eq(r.get(coluna), esperado, "%s: coluna %s" % [str(r.get("id", "?")), coluna])


## Pasta vazia em user://.
func _dir(nome: String) -> String:
	var d := OUT.path_join(nome)
	DirAccess.make_dir_recursive_absolute(d)
	for f in DirAccess.get_files_at(d):
		DirAccess.remove_absolute(d.path_join(f))
	return d


## Linhas do CSV como Dictionary coluna -> valor, na ordem do arquivo.
func _ler_csv(path: String) -> Array:
	var out := []
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		ok(false, "não gravou %s" % path)
		return out
	var cab := f.get_csv_line()
	while f.get_position() < f.get_length():
		var campos := f.get_csv_line()
		if campos.size() != cab.size():
			continue
		var linha := {}
		for i in cab.size():
			linha[cab[i]] = campos[i]
		out.append(linha)
	return out


func _linha(path: String, id: String) -> String:
	for l in FileAccess.get_file_as_string(path).split("\n"):
		if l.begins_with(id + ","):
			return l
	return ""


func _hashes(dir: String, out: Dictionary) -> Dictionary:
	for f in DirAccess.get_files_at(dir):
		var p := dir.path_join(f)
		out[p] = FileAccess.get_md5(p)
	for d in DirAccess.get_directories_at(dir):
		_hashes(dir.path_join(d), out)
	return out


func _rodar_cap1(a: Variant) -> Dictionary:
	if _cap1.is_empty():
		var dir := _dir("cap1")
		var antes := _hashes("res://data/levels", {})
		var golden_antes := FileAccess.get_md5(GOLDEN)
		var code: int = a.run(PackedStringArray(["cap1"]), dir)
		_cap1 = {"dir": dir, "code": code, "antes": antes, "depois": _hashes("res://data/levels", {}),
			"golden_antes": golden_antes, "golden_depois": FileAccess.get_md5(GOLDEN)}
	return _cap1


func _sol_c112() -> Array:
	return [g("caramelo", 2, 3, CIMA), g("saci", 0, 0), g("batatao", 1, 2, DIREITA)]


## F3 a F6 do §11.
func _sintetica(linhas: Array, mao: Array) -> Dictionary:
	var lv := fase(linhas, mao)
	lv["id"] = "sintetica"
	lv["tutorial"] = false
	return lv


func _f6() -> Dictionary:
	return _sintetica([
		"..G...",
		"......",
		"......",
		"......",
		"......",
		"......",
	], ["caramelo", "saci"])


func _confere_empurrao(a: Variant, nome: String, lv: Dictionary, sol: Array, muda: String, soma: bool, precisa: bool) -> void:
	ok(resolver(lv, sol)["win"], "%s: a solução vence" % nome)
	var original: Callable = Rules._act["caramelo"]
	eq(a.push_change(lv, sol), muda, "%s: push_change" % nome)
	eq(Rules._act["caramelo"], original, "%s: push_change devolve o latido original" % nome)
	eq(a.is_soma(lv, sol), soma, "%s: is_soma" % nome)
	eq(a.needs_push(lv, sol), precisa, "%s: needs_push" % nome)
	eq(Rules._act["caramelo"], original, "%s: needs_push devolve o latido original" % nome)


# ---------------------------------------------------------------- casos do §11

# 1
func test_audit_rodado_duas_vezes_grava_os_mesmos_bytes() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var da := _dir("det_a")
	var db := _dir("det_b")
	eq(a.run(PackedStringArray(["cap0"]), da), 0, "código de saída da 1a execução")
	eq(a.run(PackedStringArray(["cap0"]), db), 0, "código de saída da 2a execução")
	for nome in ["audit_cap0.csv", "audit_cap0_resumo.txt"]:
		var pa := da.path_join(nome)
		var pb := db.path_join(nome)
		ok(FileAccess.file_exists(pa) and FileAccess.file_exists(pb), "%s gravado nas duas" % nome)
		var bytes := FileAccess.get_file_as_bytes(pa)
		ok(not bytes.is_empty() and bytes == FileAccess.get_file_as_bytes(pb), "%s idêntico byte a byte" % nome)
		var texto := FileAccess.get_file_as_string(pa)
		ok(texto.ends_with("\n") and not texto.contains("\r"), "%s com fim de linha \\n" % nome)
		ok(bytes.size() >= 3 and not (bytes[0] == 0xEF and bytes[1] == 0xBB), "%s sem BOM" % nome)
	eq(FileAccess.get_file_as_string(da.path_join("audit_cap0.csv")).get_slice("\n", 0), HEADER, "cabeçalho do CSV")
	var linhas := _ler_csv(da.path_join("audit_cap0.csv"))
	eq(linhas.size(), 10, "cap0 tem 10 linhas")
	var fases := LevelLoader.load_chapter("res://data/levels/cap0_prototipo")
	for i in mini(linhas.size(), fases.size()):
		eq(linhas[i]["id"], fases[i]["id"], "ordem das linhas")
		eq(linhas[i]["solucoes"], str(int(fases[i]["meta"]["solutions_nv1"])), "%s: soluções no CSV = meta" % fases[i]["id"])
	_fim()


# 2
func test_c1_12_sai_como_soma_com_aviso() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var r := _row(a, _c112(), "-")
	_campo(r, "soma", "sim")
	_campo(r, "soma_sols", "5")
	_campo(r, "soma_exemplo", "caramelo(2,3)^ saci(0,0) batatao(1,2)>")
	_campo(r, "avisos", "soma")
	_fim()


# 3
func test_p09_e_c1_14_nao_sao_soma() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	for r in [_row(a, _entry("p09", 8, 0, 9), "E"), _row(a, _entry("c1-14", 23, 1, 14), "E")]:
		_campo(r, "soma", "não")
		_campo(r, "soma_sols", "0")
	_fim()


# 4
func test_p07_o_empurrao_muda_o_resultado_da_iara() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var r := _row(a, _entry("p07", 6, 0, 7), "D")
	_campo(r, "empurrao_muda", "sim")
	_campo(r, "empurrao_muda_sols", "1")
	_campo(r, "empurrao_exemplo", "caramelo(3,0)v iara(4,2) | iara: grileiro (3,1)")
	_campo(r, "empurrao_necessario_sols", "1")
	_campo(r, "soma", "não")
	_campo(r, "avisos", "")
	_fim()


# 5
func test_c1_12_o_empurrao_nao_muda_nada() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var r := _row(a, _c112(), "-")
	_campo(r, "empurrao_muda", "não")
	_campo(r, "empurrao_muda_sols", "0")
	_campo(r, "empurrao_exemplo", "")
	_campo(r, "empurrao_necessario_sols", "0")
	_fim()


# 6: as 70 pela seleção do audit + Rules.solutions (cerca de 2 s; auditar as 70 inteiras seria
# lento à toa). A coluna `solucoes` do CSV é conferida nos casos 1 (cap0) e 10/21 (cap1).
func test_contagem_de_solucoes_bate_com_o_meta_nas_70_fases() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var sel: Dictionary = a.select_levels("all")
	eq(sel["ok"], true, "select_levels(all)")
	var entries: Array = sel["entries"]
	eq(entries.size(), 70, "70 fases")
	for i in entries.size():
		var lv: Dictionary = entries[i]["level"]
		eq(entries[i]["index"], i, "%s: índice global" % lv["id"])
		# RULES 10 (v1.12): par pode ser menor que a mão (Caramelo a mais); meta.solutions_nv1
		# conta só as soluções de tamanho par. Rules.solutions usa a mão inteira, então soma as
		# soluções de cada subconjunto de `par` guardiões da mão (como Rules.solve conta). Com
		# mão = par o único subconjunto é a mão inteira: a mesma conta de antes.
		eq(_solucoes_de_tamanho_par(lv), int(lv["meta"]["solutions_nv1"]), "%s: soluções de tamanho par = meta.solutions_nv1" % lv["id"])
	_fim()


func _solucoes_de_tamanho_par(lv: Dictionary) -> int:
	var hand: Array = lv["hand"]
	var par: int = int(lv["par"])
	var n := hand.size()
	var total := 0
	for mask in range(1, 1 << n):
		var subset: Array = []
		for i in n:
			if mask & (1 << i):
				subset.append(hand[i])
		if subset.size() != par:
			continue
		var sub := lv.duplicate()
		sub["hand"] = subset
		total += Rules.solutions(sub, 1).size()
	return total


# 7
func test_audit_tem_comando_proprio_e_fica_fora_do_gate() -> void:
	var wrapper := FileAccess.get_file_as_string("res://tools/godot.sh")
	ok(wrapper.contains("audit_levels.gd"), "tools/godot.sh tem o comando audit")
	var gate := FileAccess.get_file_as_string("res://tools/check_all.sh")
	ok(gate != "", "tools/check_all.sh lido")
	ok(not gate.contains("audit"), "tools/check_all.sh não chama o audit")


# 8
func test_pasta_reports_e_ignorada_pelo_godot() -> void:
	ok(FileAccess.file_exists("res://reports/.gdignore"), "reports/.gdignore existe")


# 9
func test_filtro_por_capitulo_e_por_id_so_lista_as_fases_dele() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var cap: Dictionary = a.select_levels("cap1")
	eq(cap["ok"], true, "select_levels(cap1)")
	var entries: Array = cap["entries"]
	eq(entries.size(), 20, "cap1 tem 20 fases")
	for i in entries.size():
		eq(entries[i]["level"]["id"], "c1-%02d" % (i + 1), "ordem do cap1")
		eq(entries[i]["capitulo"], 1, "capítulo")
		eq(entries[i]["numero"], i + 1, "número na pasta")
		eq(entries[i]["index"], 10 + i, "índice global")
	var uma: Dictionary = a.select_levels("c1-12")
	eq(uma["ok"], true, "select_levels(c1-12)")
	eq(uma["entries"].size(), 1, "filtro por id devolve 1 fase")
	if uma["entries"].size() == 1:
		eq(uma["entries"][0]["index"], 21, "índice global de c1-12")
	var todas: Dictionary = a.select_levels("")
	eq(todas["entries"].size(), 70, "sem filtro = 70")
	eq(a.select_levels("cap9")["ok"], false, "filtro desconhecido")
	_fim()


# 9 (códigos de saída) e §1 (argumentos)
func test_filtro_ou_argumento_desconhecido_sai_com_2_sem_gravar() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var dir := _dir("uso")
	for args in [["cap9"], ["x"], ["--nada"], ["c1-12", "cap1"]]:
		eq(a.run(PackedStringArray(args), dir), 2, "código de saída de %s" % str(args))
		eq(DirAccess.get_files_at(dir).size(), 0, "%s não grava nada" % str(args))
	_fim()


# 10
func test_o_filtro_nao_muda_os_valores_da_linha() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var cap := _rodar_cap1(a)
	eq(cap["code"], 0, "run(cap1)")
	var do_cap := _linha(str(cap["dir"]).path_join("audit_cap1.csv"), "c1-05")
	ok(do_cap != "", "linha de c1-05 em audit_cap1.csv")
	var dir := _dir("c105")
	eq(a.run(PackedStringArray(["c1-05"]), dir), 0, "run(c1-05)")
	eq(_linha(dir.path_join("audit_c1-05.csv"), "c1-05"), do_cap, "filtro por id x filtro por capítulo")
	var todas: Array = a.select_levels("all")["entries"]
	var tipos: Dictionary = a.parse_tipos(FileAccess.get_file_as_string("res://docs/AUDITORIA.md"))["tipos"]
	var texto: String = a.csv_text([a.audit_row(todas[14], todas, tipos)])
	eq(texto.get_slice("\n", 1), do_cap, "lista completa x filtro por capítulo")
	var ids := []
	for l in _ler_csv(str(cap["dir"]).path_join("audit_cap1.csv")):
		ids.append(l["id"])
	var esperados := []
	for i in 20:
		esperados.append("c1-%02d" % (i + 1))
	eq(ids, esperados, "o CSV do cap1 só tem as fases dele, em ordem")
	for l in _ler_csv(str(cap["dir"]).path_join("audit_cap1.csv")):
		var lv2 := LevelLoader.load_file(str(l["id"]))
		eq(l["solucoes"], str(int(lv2["meta"]["solutions_nv1"])), "%s: soluções no CSV = meta" % l["id"])
	_fim()


# 11 (F3)
func test_tonto_do_empurrao_conta_para_o_curupira() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var lv := _sintetica([
		"......",
		"......",
		".G....",
		"......",
		"......",
		"......",
	], ["curupira", "caramelo"])
	var sol := [g("curupira", 0, 4, CIMA), g("caramelo", 3, 2, ESQUERDA)]
	_confere_empurrao(a, "F3", lv, sol, "curupira: grileiro (1,2)", false, true)
	_fim()


# 11 (F4)
func test_queimou_do_empurrao_conta_para_a_mula() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var lv := _sintetica([
		"......",
		"......",
		".G....",
		"......",
		"......",
		"......",
	], ["mula", "caramelo"])
	var sol := [g("mula", 0, 5, CIMA), g("caramelo", 3, 2, ESQUERDA)]
	_confere_empurrao(a, "F4", lv, sol, "mula: grileiro (1,2)", false, true)
	_fim()


# 11 (F5)
func test_empurrar_para_a_trilha_conta_para_o_boitata() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var lv := _sintetica([
		"......",
		"......",
		"==G...",
		"......",
		"......",
		"......",
	], ["caramelo", "boitata"])
	var sol := [g("caramelo", 4, 2, ESQUERDA), g("boitata", 1, 3)]
	_confere_empurrao(a, "F5", lv, sol, "boitata: grileiro (2,2)", false, true)
	_fim()


# 11 (F6)
func test_empurrao_que_so_rouba_o_alvo_de_outro_nao_conta() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var sol := [g("caramelo", 2, 4, CIMA), g("saci", 0, 2)]
	_confere_empurrao(a, "F6", _f6(), sol, "", true, false)
	_fim()


# 12
func test_posicionamentos_contam_a_mao_inteira_sem_repetir_linha_nem_coluna() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	eq(a.count_placements(_fixture("c1-01")), 136, "c1-01: 34 casas x 4 direções")
	eq(a.count_placements(_f6()), 3400, "F6")
	_fim()


# 13. `resolve_without_push(lv, solution)` é o R' da 4.6: não está na tabela do §9, mas sem ela
# o caso 13 não tem como comparar R'.events.
func test_latido_sem_empurrao_tem_o_mesmo_dano_e_devolve_o_original() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var nomes := []
	for m in (a as GDScript).get_script_method_list():
		nomes.append(m["name"])
	if not nomes.has("resolve_without_push"):
		ok(false, "falta static func resolve_without_push(lv, solution) -> Dictionary (R' da AUDITORIA 4.6)")
		_fim()
		return
	var lv := _fixture("c1-12")
	var original: Callable = Rules._act["caramelo"]
	var golden: Array = JSON.parse_string(FileAccess.get_file_as_string(GOLDEN))
	var antes := str(Golden.replay([golden[0]]))
	var com := resolver(lv, _sol_c112())
	var sem: Dictionary = a.resolve_without_push(lv, _sol_c112())
	tem_evento(com, "firm")
	var esperado: Array = com["events"].filter(func(ev): return ev["kind"] != "firm")
	eq(str(sem["events"]), str(esperado), "R' = R sem os eventos firm")
	eq(sem["win"], true, "R' vence")
	eq(Rules._act["caramelo"], original, "o latido original volta depois da chamada")
	eq(str(Golden.replay([golden[0]])), antes, "golden resolve igual depois")
	eq(str(resolver(lv, _sol_c112())["events"]), str(com["events"]), "c1-12 resolve igual depois")
	_fim()


# 14
func test_aviso_de_chute_vale_para_rapida_e_nunca_para_tutorial() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var rapida := _row(a, _entry("c3-04", 53, 3, 4), "R")
	_campo(rapida, "avisos", "chute")
	_campo(rapida, "soma", "não")
	var tutorial := _row(a, _entry("c1-04", 13, 1, 4), "D")
	_campo(tutorial, "avisos", "")
	_campo(tutorial, "soma", "-")
	_campo(tutorial, "empurrao_muda", "-")
	_fim()


# 15
func test_rapida_declarada_nao_avisa_soma() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var r := _row(a, _c112(), "R")
	_campo(r, "tipo", "R")
	_campo(r, "soma", "sim")
	_campo(r, "avisos", "")
	_fim()


# 16
func test_empurrao_ate_pegada_ou_fogo_muda_o_resultado_em_c1_08_e_c3_07() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var casos := [[_entry("c1-08", 17, 1, 8), "E", "curupira:"], [_entry("c3-07", 56, 3, 7), "E", "mula:"]]
	for c in casos:
		var r := _row(a, c[0], c[1])
		_campo(r, "empurrao_muda", "sim")
		var ex: String = r.get("empurrao_exemplo", "")
		ok(ex.get_slice(" | ", 1).begins_with(c[2]), "%s: exemplo aponta %s (veio '%s')" % [str(r.get("id")), c[2], ex])
	_fim()


# 17
func test_tipos_declarados_vem_do_bloco_do_documento() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var doc: Dictionary = a.parse_tipos(FileAccess.get_file_as_string("res://docs/AUDITORIA.md"))
	eq(doc["ok"], true, "o bloco do AUDITORIA.md é válido")
	eq(doc["tipos"].size(), 70, "70 fases declaradas")
	eq(a.parse_tipos("texto\n```tipos\nc1-12 Z\n```\n")["ok"], false, "tipo fora de D R E X -")
	eq(a.parse_tipos("texto\n```tipos\np01 D\np01 D\n```\n")["ok"], false, "id repetido")
	eq(a.parse_tipos("texto sem bloco\n")["ok"], false, "sem bloco")
	_fim()


# 18
func test_chute_e_gulosa_de_c1_12() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var r := _row(a, _c112(), "-")
	_campo(r, "posicionamentos", "100704")
	_campo(r, "solucoes", "5")
	_campo(r, "chute_pct", "0.0050")
	_campo(r, "um_em", "20141")
	_campo(r, "gulosa_a", "não")
	_campo(r, "gulosa_b", "sim")
	_campo(r, "gulosa_a_pct", "0.0")
	_campo(r, "gulosa_b_pct", "56.5")
	_fim()


# 19
func test_csv_tem_cabecalho_exato_e_aspas_no_campo_com_virgula() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	eq(a.csv_text([]), HEADER + "\n", "CSV sem linhas = só o cabeçalho")
	var r := _row(a, _c112(), "-")
	eq(r.size(), HEADER.split(",").size(), "uma chave por coluna")
	for k in r:
		ok(r[k] is String, "coluna %s já vem como String" % k)
	r["nome"] = "Escorrega, turista"
	var texto: String = a.csv_text([r])
	ok(texto.begins_with(HEADER + "\nc1-12,1,12,\"Escorrega, turista\","), "nome entre aspas (veio %s)" % texto.get_slice("\n", 1))
	_fim()


# 20
func test_resumo_de_uma_fase_segue_o_modelo_byte_a_byte() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	# Com core.autocrlf o checkout traz CRLF para dentro da constante; a saída tem de ser LF.
	eq(a.summary_text([_row(a, _c112(), "-")], "c1-12"), RESUMO_C112.replace("\r\n", "\n"), "resumo de c1-12")
	_fim()


# 21
func test_audit_nao_altera_fases_nem_goldens() -> void:
	var a: Variant = _tool()
	if a == null:
		return
	var cap := _rodar_cap1(a)
	eq(cap["code"], 0, "run(cap1)")
	ok(not cap["antes"].is_empty(), "há arquivos em data/levels")
	ok(cap["antes"] == cap["depois"], "data/levels com os mesmos bytes")
	eq(cap["golden_depois"], cap["golden_antes"], "golden intacto")
	_fim()

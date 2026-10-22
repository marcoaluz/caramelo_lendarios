extends "res://tests/base_test.gd"
## Snapshot (golden) do protótipo. Só atualize com `bash tools/godot.sh golden`
## quando a regra mudou de propósito (registrar em docs/DECISOES.md).

const Golden = preload("res://tools/make_golden.gd")
const FILE := "res://tests/golden/prototipo.json"


## Devolve "" se iguais, ou o caminho e os valores da primeira diferença.
func _diff(a, b, path: String) -> String:
	if typeof(a) != typeof(b):
		return "%s: tipo %s != %s (%s vs %s)" % [path, typeof(a), typeof(b), str(a), str(b)]
	if a is Array:
		var n := mini(a.size(), b.size())
		for i in n:
			var d := _diff(a[i], b[i], "%s[%d]" % [path, i])
			if d != "":
				return d
		if a.size() != b.size():
			return "%s: tamanho %d (atual) != %d (golden)" % [path, a.size(), b.size()]
		return ""
	if a is Dictionary:
		for k in a.keys():
			if not b.has(k):
				return "%s: chave '%s' não existe no golden" % [path, str(k)]
			var d := _diff(a[k], b[k], "%s.%s" % [path, str(k)])
			if d != "":
				return d
		for k in b.keys():
			if not a.has(k):
				return "%s: chave '%s' sumiu do resultado atual" % [path, str(k)]
		return ""
	if a != b:
		return "%s: atual %s != golden %s" % [path, str(a), str(b)]
	return ""


func test_golden_do_prototipo_nao_mudou() -> void:
	ok(FileAccess.file_exists(FILE), "arquivo golden existe (rode: bash tools/godot.sh golden)")
	if not FileAccess.file_exists(FILE):
		return
	var esperado = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	ok(esperado is Array, "golden é uma lista")
	if not esperado is Array:
		return
	var atual = JSON.parse_string(JSON.stringify(Golden.replay(esperado)))
	var d := _diff(atual, esperado, "golden")
	eq(d, "", "primeira diferença do golden")


func test_golden_cobre_10_fases_em_2_poderes() -> void:
	var esperado = JSON.parse_string(FileAccess.get_file_as_string(FILE))
	ok(esperado is Array, "golden é uma lista")
	if esperado is Array:
		eq(esperado.size(), 20, "10 fases x 2 poderes")

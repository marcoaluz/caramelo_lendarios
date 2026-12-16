extends SceneTree
## Runner de testes: roda todo método test_* de res://tests/test_*.gd.
## Uso: godot --headless --path . --script res://tools/run_tests.gd -- [filtro]

const TEST_DIR := "res://tests"


func _initialize() -> void:
	_run()


## Espera um quadro: com a árvore já rodando, os testes de interface (test_navegacao)
## podem pôr a cena na raiz e o _ready roda na hora.
func _run() -> void:
	await process_frame
	var args := OS.get_cmdline_user_args()
	var filtro: String = args[0] if args.size() > 0 else ""
	var files := []
	for f in DirAccess.get_files_at(TEST_DIR):
		if f.begins_with("test_") and f.ends_with(".gd") and (filtro == "" or f.contains(filtro)):
			files.append(f)
	files.sort()
	var ok := 0
	var falhas := 0
	for f in files:
		var script: GDScript = load(TEST_DIR + "/" + f)
		if script == null:
			print("FALHOU %s — não carregou (erro de script)" % f)
			falhas += 1
			continue
		var nomes := []
		for m in script.get_script_method_list():
			var n: String = m["name"]
			if n.begins_with("test_") and not nomes.has(n):
				nomes.append(n)
		nomes.sort()
		for n in nomes:
			var caso = script.new()
			await caso.call(n)  # aceita teste com await (P38: animação real)
			var erros: Array = caso.erros
			if erros.is_empty() and caso.checks > 0:
				ok += 1
			else:
				falhas += 1
				if erros.is_empty():
					erros = ["nenhuma verificação executada (erro de execução?)"]
				for e in erros:
					print("FALHOU %s::%s — %s" % [f, n, e])
	print("TESTES: %d ok, %d falhas (%d arquivos)" % [ok, falhas, files.size()])
	quit(0 if falhas == 0 and ok > 0 else 1)

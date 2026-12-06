extends SceneTree
## P20 tarefa 2 — Determinismo (invariante 1 da skill caramelo-regras: mesma entrada, mesmos eventos).
## Para cada fase de data/levels/* (as 89: cap0-cap3 + sandbox), duas passadas no mesmo processo:
##   passada A em ordem, passada B em ordem INVERSA (pega estado estático vazando entre fases).
## Em cada passada: Rules.solve(lv, 1) -> solução-exemplo; Rules.resolve(lv, exemplo, P) para
## P = 1, 2 e 3; o resultado inteiro ({win, events, combo, enemies}) vira texto com var_to_str
## (ordem das chaves incluída) e as duas passadas são comparadas campo a campo.
## Também confere: o exemplo vence em Poder 1 e bate com data/hint_examples.json (fases do jogo).
## Imprime um SHA-256 de tudo (passada A): rodar a ferramenta duas vezes e comparar o hash
## mostra o determinismo entre processos.
## Uso: bash tools/godot.sh determinism [--dump <arquivo>]
##   --dump grava o texto da passada A (um bloco por fase) para comparar com `diff` entre execuções.
## Sai com 0 se não houver diferença, 1 se houver.

const Rules = preload("res://scripts/rules.gd")
const HintExamples = preload("res://scripts/ui/hint_examples.gd")
const POWERS := [1, 2, 3]


func _initialize() -> void:
	var args := OS.get_cmdline_user_args()
	var dump_path := ""
	var k := args.find("--dump")
	if k >= 0 and k + 1 < args.size():
		dump_path = args[k + 1]
	var levels: Array = []
	var schema_errors := 0
	for lv in LevelLoader.load_all():
		if lv.has("error"):
			schema_errors += 1
			print("ERRO DE ESQUEMA: ", lv["error"])
			continue
		levels.append(lv)
	var hints: Dictionary = HintExamples.load_all()

	var t0 := Time.get_ticks_msec()
	var pass_a := {}
	for lv in levels:
		pass_a[lv["path"]] = _run(lv)
	var pass_b := {}
	for i in range(levels.size() - 1, -1, -1):
		var lv: Dictionary = levels[i]
		pass_b[lv["path"]] = _run(lv)
	var elapsed := Time.get_ticks_msec() - t0

	var diffs := 0          # campos diferentes entre A e B
	var diff_levels := 0    # fases com alguma diferença
	var not_winning := 0    # exemplo que não vence em Poder 1
	var hint_diffs := 0     # exemplo diferente do hint_examples.json
	var hint_checked := 0
	var resolves := 0
	var events_total := 0
	var hasher := HashingContext.new()
	hasher.start(HashingContext.HASH_SHA256)
	var dump: Array = []
	for lv in levels:
		var id: String = lv["id"]
		var a: Dictionary = pass_a[lv["path"]]
		var b: Dictionary = pass_b[lv["path"]]
		var bad: Array = []
		for key in a:
			if str(a[key]) != str(b.get(key, "<ausente>")):
				bad.append(key)
		if not bad.is_empty():
			diffs += bad.size()
			diff_levels += 1
			print("DIFERENCA %s: %s" % [id, ", ".join(bad)])
		if not bool(a["win_p1"]):
			not_winning += 1
			print("EXEMPLO NAO VENCE %s (Poder 1)" % id)
		if hints.has(id):
			hint_checked += 1
			if _fmt(hints[id]) != str(a["example"]):
				hint_diffs += 1
				print("DICA DIFERENTE %s: arquivo=%s solve=%s" % [id, _fmt(hints[id]), a["example"]])
		resolves += 2 * POWERS.size()
		events_total += int(a["n_events"])
		var block := "## %s\n" % id
		for key in a:
			block += "%s = %s\n" % [key, str(a[key])]
		hasher.update(block.to_utf8_buffer())
		dump.append(block)
	var digest := hasher.finish().hex_encode()

	if dump_path != "":
		var f := FileAccess.open(dump_path, FileAccess.WRITE)
		if f == null:
			print("ERRO: não consegui gravar ", dump_path)
		else:
			f.store_string("\n".join(dump))
			f.close()
			print("dump: ", dump_path)

	print("")
	print("| Item | Valor |")
	print("| --- | --- |")
	print("| Fases | %d (erros de esquema: %d) |" % [levels.size(), schema_errors])
	print("| Passadas | 2 no mesmo processo (A em ordem, B em ordem inversa) |")
	print("| solve por passada | %d (Poder 1) |" % levels.size())
	print("| resolve comparados | %d (exemplo x Poder 1/2/3 x 2 passadas) |" % resolves)
	print("| Eventos em Poder 1 por passada | %d |" % events_total)
	print("| Diferenças A x B | %d campos em %d fases |" % [diffs, diff_levels])
	print("| Exemplo que não vence em Poder 1 | %d |" % not_winning)
	print("| Exemplo diferente de hint_examples.json | %d de %d |" % [hint_diffs, hint_checked])
	print("| SHA-256 (passada A) | %s |" % digest)
	print("| Tempo | %d ms |" % elapsed)
	print("")
	var ok := diffs == 0 and not_winning == 0 and hint_diffs == 0 and schema_errors == 0
	print("DETERMINISMO: %s" % ("OK (0 diferenças)" if ok else "HA DIFERENCAS"))
	quit(0 if ok else 1)


## Uma passada de uma fase: exemplo do solve e resolve dele em cada Poder, tudo em texto.
func _run(lv: Dictionary) -> Dictionary:
	var sol: Dictionary = Rules.solve(lv, 1)
	var ex: Array = sol["example"]
	var out := {
		"par": int(sol["par"]), "count": int(sol["count"]), "complete": bool(sol["complete"]),
		"by_size": var_to_str(sol["by_size"]), "example": _fmt(ex),
	}
	for p in POWERS:
		var r: Dictionary = Rules.resolve(lv, ex.duplicate(true), p)
		out["resolve_p%d" % p] = var_to_str(r)
		if p == 1:
			out["win_p1"] = bool(r["win"])
			var evs: Array = r["events"]
			out["n_events"] = evs.size()
	return out


func _fmt(ex: Array) -> String:
	var parts: Array = []
	for p in ex:
		var c: Vector2i = p["cell"]
		var part := "%s(%d,%d)d%d" % [p["type"], c.x, c.y, int(p.get("dir", 0))]
		if p.has("target"):  # alvo do ET: só entra no texto quando existe (o hash das fases atuais não muda)
			part += "t(%d,%d)" % [p["target"].x, p["target"].y]
		parts.append(part)
	return " ".join(parts)

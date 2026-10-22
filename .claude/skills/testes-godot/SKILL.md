---
name: testes-godot
description: Como escrever e rodar testes automáticos de regras neste projeto (runner próprio em tools/run_tests.gd, base tests/base_test.gd, mapas ASCII, snapshots de eventos). Use ao criar ou corrigir testes.
user-invocable: false
---

# Testes do Caramelo

Runner próprio, sem plugin: `bash tools/godot.sh test [filtro]`.
Ele carrega cada `tests/test_*.gd`, roda todo método que começa com `test_` e imprime
`TESTES: N ok, M falhas`. Sai com código 1 se houver falha.

## Estrutura de um arquivo

```gdscript
extends "res://tests/base_test.gd"

func test_caramelo_empurra_para_o_rio() -> void:
	var lv := fase([
		"......",
		"..L...",
		"..~...",
		"......",
		"......",
		"..C...",
	], ["caramelo"])          # letras de invasor no mapa viram invasores
	var r := resolver(lv, [g("caramelo", 2, 5, CIMA)])
	eq(r["win"], false, "lenhador com 1 de vida morre no latido, mas grileiro não")
	tem_evento(r, "splash")
```

## Helpers da base (`tests/base_test.gd`)
- `fase(linhas, mao, extras := {})`: monta uma fase. No mapa, além de `. ~ # =`, as letras
  `L` lenhador, `G` grileiro, `T` turista, `R` trator, `D` garimpeiro (draga), `V` drone (voa),
  `I` influencer viram invasores em casa de **mata**. Letras de guardião (`C S U B O A`...)
  são ignoradas no mapa — o posicionamento é passado separado.
  `extras` aceita `period`, `par`, `enemies` adicionais (para invasor em trilha ou rio).
- `g(tipo, x, y, dir := CIMA)`: posicionamento. Constantes `CIMA DIREITA BAIXO ESQUERDA`.
- `resolver(lv, posicoes, poder := 1)`: chama `Rules.resolve`.
- `vida(r, x, y)`: vida do invasor que terminou em (x, y), ou -1 se não há.
- `eq(a, b, msg)`, `ok(cond, msg)`, `tem_evento(r, kind, n := 1)`, `sem_evento(r, kind)`.
- `kinds(r)`: lista dos `kind` em ordem, para snapshot.

## Regras dos testes
1. Um comportamento por teste; nome diz a regra.
2. Para cada mecânica: básico, bloqueio por pedra, por guardião, borda, rio, cada invasor
   especial, combo com outro guardião, Poder 2.
3. Snapshot: `tests/golden/*.json` guarda `kinds` de soluções conhecidas; o teste
   `test_golden.gd` compara. Só atualize um golden quando a regra mudou de propósito
   (registre em `docs/DECISOES.md`).
4. Testes não dependem da interface nem de arquivos de usuário.

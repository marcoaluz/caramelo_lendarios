---
description: Analisa o pedido, separa em atividades e chama cada agente com o modelo e o esforço certos (o gerente Opus planeja; a sessão executa)
argument-hint: <pedido livre, vários pedidos juntos, ou código de prompt, ex. P52>
---

Pedido do Marco: $ARGUMENTS

Você (a sessão principal) é o **executor do plano**. Quem decide quem faz o quê é o
agente `gerente` (Opus). Não classifique por conta própria.

## 1. Planejar
Chame o agente `gerente` (sem parâmetro `model`; o padrão dele já é Opus) passando o
pedido acima, literalmente. Se `$ARGUMENTS` for um código de prompt (`P00`…), avise que ele
deve ler a seção do `docs/PROMPTS.md`. Espere o `PLANO`.

Se ele responder só com uma pergunta ou `PRECISA DO MARCO`, mostre ao Marco e pare.

## 2. Mostrar o plano em uma tabela curta
`Atividade | Agente | Modelo | Esforço | Depende de`. Uma linha de motivo por atividade.
Não peça confirmação, a não ser que o plano marque algo em `PRECISA DO MARCO`
(decisão de design, aprovação de arte, créditos acima do teto, ação difícil de desfazer).

## 3. Executar
Para cada atividade, na ordem de dependência (as marcadas "paralelo" saem juntas, na mesma
mensagem, em segundo plano):
- Chame o agente indicado com `subagent_type`.
- `model`: só se o plano disser `haiku`, `sonnet` ou `opus`; "padrão" = não passe.
- `effort`: o Marco pediu esse controle, então passe conforme o plano:
  baixo → `low`, médio → `medium`, alto → `high`.
- Prompt do agente = as **orientações** e o **pronto quando** do plano, mais os arquivos
  a ler, copiados sem resumir. Não rode a atividade você mesmo (exceto passos de
  coordenação: ler relatório, git simples, mostrar capturas).
- Fable não é usado. Só haiku, sonnet, opus.

## 4. Tratar o resultado de cada agente
- Falhou 2 vezes no mesmo ponto → suba um nível (roteador-modelo, seção 4): Haiku→Sonnet,
  Sonnet→Opus, mais o erro exato. Mais de 3 chamadas Opus no pedido → pare e explique.
- Revisor `REPROVADO` → devolva a lista ao dono do código; na 2ª volta sobre o mesmo
  ponto, suba para Opus.
- O agente pediu decisão do Marco ou trouxe algo fora do plano → pare e pergunte, em vez
  de decidir.
- Gate (`bash tools/check_all.sh`) precisa terminar em `GATE: OK` antes de qualquer commit.

## 5. Fechar
Commit só quando o plano incluir e `GATE: OK` + revisor `APROVADO` (regra 5 do CLAUDE.md),
com a atribuição pedida pelo sistema. Nunca push, `reset --hard`, `git clean` nem apagar
arquivos. Termine com uma tabela: atividade, resultado, agente, modelo e esforço usados,
motivo (`padrão`, `desceu`, `subiu`), e o que ficou pendente para o Marco.

Registre o uso de modelos para o `doc-keeper` copiar em `docs/STATUS.md` ("Uso de modelos").

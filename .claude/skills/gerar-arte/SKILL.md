---
name: gerar-arte
description: Gera uma onda de arte do Caramelo com a Ludo.ai - prepara o lote (diretor-arte, Sonnet), executa e importa no Godot (arte-runner, Haiku), revisa (diretor-arte) e mostra para aprovação do Marco. Use quando o Marco pedir arte, sprites, animações, telas, ícones, cenários ou sons.
argument-hint: <onda 1-7> | aprovar <id1,id2...>
disable-model-invocation: true
---

# Gerar arte: $ARGUMENTS

Fonte da verdade: `docs/ESTILO_ARTE.md` (estilo) e `art/manifesto.json` (o que gerar).
Ondas: 1 vídeo · 2 Capítulo 1 · 3 Capítulo 2 · 4 interface · 5 Capítulo 3 · 6 temporada · 7 áudio.

## Escolha de modelo (não passe o parâmetro model: ele está no arquivo de cada agente)
| Etapa | Agente | Modelo | Por quê |
| --- | --- | --- | --- |
| Preparar lote e revisar imagens | `diretor-arte` | Sonnet | Regras claras + checagem visual |
| Rodar a Ludo, baixar, importar, contar créditos | `arte-runner` | Haiku | Mecânico |
| Item `bloqueado` 3 vezes ou mudança no guia de estilo | `designer-regras` ou o Marco | Opus | Decisão criativa; raro |

## Modo aprovar
Se `$ARGUMENTS` começar com `aprovar`: para cada id listado, mude `status` para
`aprovado` no manifesto e chame o `arte-runner` só para copiar os arquivos para o
`destino` (e o `.tres` ao lado). Depois rode `/gate-validacao` (o import do Godot não pode
quebrar) e faça commit `Arte: aprova <ids>`. Fim.

## Modo gerar (padrão)
1. **Pré-checagem**: `ludo account --json` (saldo). Sem o CLI, pare e mostre as instruções
   de instalação de `docs/ARTE_PIPELINE.md`.
2. **Preparar**: chame o `diretor-arte` em modo PREPARAR com a onda. Ele devolve o lote e
   o total de créditos.
3. **Orçamento**: se o total passar de 80 créditos ou de 30% do saldo, mostre o lote ao
   Marco e espere "pode gerar". Abaixo disso, siga.
4. **Executar**: chame o `arte-runner` com o caminho do lote.
5. **Revisar**: chame o `diretor-arte` em modo REVISAR com os itens gerados.
6. **Mostrar**: liste para o Marco os itens `gerado` com o caminho de cada PNG em
   `art/raw/` e os `refazer` com o motivo. Termine com:
   "Para aprovar: `/gerar-arte aprovar <ids>`. Para refazer: `/gerar-arte <onda>` de novo."
7. **Bases primeiro**: numa onda com personagens novos, gere só os `*_base`, peça ao
   Marco para escolher a variação de cada um (aprovar) e só então gere as animações.

## Regras
- Nunca aprove arte sozinho; só o Marco aprova.
- Nunca faça commit de `art/raw/` nem da chave da Ludo.
- Arquivos da Ludo expiram em 7 dias: o `arte-runner` sempre baixa na hora.
- Gasto real vai em `art/creditos.csv`; o resumo de cada onda vai no fim de `art/STATUS_ARTE.md`.

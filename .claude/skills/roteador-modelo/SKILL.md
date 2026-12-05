---
name: roteador-modelo
description: Tabela de decisão de qual modelo (Haiku, Sonnet ou Opus) usar em cada atividade do Caramelo, com regras de subir (escalar) e descer (rebaixar) o modelo de um agente conforme o esforço e as falhas. Use sempre que for chamar um agente pelo /executar-fila ou pelo /gerar-arte.
user-invocable: false
---

# Roteador de modelo

Objetivo: **o modelo mais barato que resolve a atividade com segurança.** Preços de
referência (por milhão de tokens, entrada/saída): Haiku 0,10/0,50 · Sonnet 2/10 · Opus 4/20.
O Opus custa o dobro do Sonnet e consome o limite do plano mais rápido.
**Fable não é usado neste projeto.**

## 1. Padrão: o modelo do arquivo do agente
Chame o agente **sem** o parâmetro `model`. O padrão já está certo para a maioria dos casos:

| Agente | Padrão | Faz |
| --- | --- | --- |
| `qa-runner`, `doc-keeper`, `arte-runner` | Haiku | Rodar comandos, relatar, documentar, baixar |
| `test-writer`, `dev-gdscript`, `level-designer`, `diretor-arte` | Sonnet | Código, testes, fases, prompts de arte |
| `designer-regras`, `solver-engineer`, `revisor` | Opus | Regras, algoritmos, revisão final |

## 2. Classifique a atividade antes de chamar
| Nível | Sinais | Modelo |
| --- | --- | --- |
| **Mecânico** | Rodar gate ou playtest; atualizar STATUS/CHANGELOG/README; renomear; mover arquivos; formatar JSON; trocar um texto da interface; contar ou listar | Haiku |
| **Padrão** | Implementar o que a RULES já especifica; escrever testes de uma regra clara; criar ou ajustar fases; corrigir teste com erro de mensagem clara; interface sem arte; montar prompts de arte | Sonnet |
| **Difícil** | Regra nova ou ambígua; empate de regras; desempenho ou determinismo do solucionador; bug sem causa clara; mudança em mais de 5 arquivos de `scripts/rules*`; revisão final antes do commit | Opus |

## 3. Quando DESCER o modelo (passe `model`)
- Atividade **mecânica** pedida a um agente Sonnet ou Opus → `model: "haiku"`.
  Ex.: pedir ao `solver-engineer` só para rodar o benchmark e colar a tabela.
- Atividade **padrão** pedida ao `solver-engineer` → `model: "sonnet"`.
  Ex.: acrescentar um tipo novo à lista de um teste já existente.
- **Nunca** desça o `revisor` nem o `designer-regras`: revisão e regra são onde um erro
  custa mais caro depois.

## 4. Quando SUBIR o modelo (passe `model`)
- O gate falhou **2 vezes pelo mesmo motivo** com um agente Sonnet → a 3ª tentativa vai ao
  **mesmo agente com `model: "opus"`**, junto com as duas mensagens de erro.
- O revisor reprovou 2 vezes o mesmo ponto → a correção vai ao dono do código com `model: "opus"`.
- Haiku falhou por não entender a saída de um comando → repita com `model: "sonnet"`.
- Um item de arte reprovado 3 vezes (`bloqueado`) → `diretor-arte` com `model: "opus"`
  para reescrever o prompt.

## 5. Esforço
Quando o agente aceitar o parâmetro de esforço: Haiku `low`; Sonnet `medium`;
Opus `high` para regra e algoritmo, `medium` para revisão.

## 6. Registre a escolha
Em cada chamada, anote no relatório do prompt: agente, modelo usado, motivo
(`padrão`, `desceu: mecânico`, `subiu: 2 falhas no gate`...). O `doc-keeper` copia essa
tabela para o fim de `docs/STATUS.md` (seção "Uso de modelos").

## 7. Limite de segurança
Mais de 3 chamadas Opus no mesmo prompt → pare, marque o prompt como bloqueado e explique
ao Marco. Normalmente isso indica um problema de especificação, não de modelo.

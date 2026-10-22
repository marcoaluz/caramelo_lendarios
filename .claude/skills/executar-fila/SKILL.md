---
name: executar-fila
description: Executa sozinho a fila de prompts de desenvolvimento (docs/STATUS.md + docs/PROMPTS.md) - pega o próximo prompt pendente, delega aos agentes certos, roda o gate, revisa, faz commit e segue. Use quando o usuário pedir para rodar a fila ou /executar-fila.
argument-hint: [quantos prompts, padrão 1]
disable-model-invocation: true
---

# Executar a fila de prompts

Você é o **orquestrador**. Você planeja, delega e verifica; quem escreve código são os
agentes. Mantenha seu próprio contexto enxuto: não leia arquivos grandes que um agente
pode ler por você.

Quantidade a executar nesta sessão: `$ARGUMENTS` (vazio = 1).

## Para cada prompt
1. **Escolher**: em `docs/STATUS.md`, o primeiro `- [ ] Pxx` cujas dependências
   (`depende: ...` na mesma linha) estejam todas `[x]`. Se não houver, pare e responda
   `FILA CONCLUÍDA` ou `FILA TRAVADA: <ids bloqueados>`.
   Se existir o arquivo `STOP` na raiz, pare imediatamente.
2. **Ler** só a seção `## Pxx` de `docs/PROMPTS.md`.
3. **Branch**: `git checkout -b pxx-<slug>` a partir da branch principal atualizada.
4. **Executar** a seção, usando exatamente os agentes indicados nela. Passe para cada
   agente o trecho do prompt que ele precisa, os caminhos de arquivo e o critério de pronto.
5. **Gate**: rode `/gate-validacao`. Se falhar, devolva a falha ao agente dono do código.
   Máximo 3 tentativas.
6. **Revisão**: agente `revisor`. Se `REPROVADO`, devolva a lista ao dono do código.
   Máximo 2 voltas.
7. **Fechar**:
   - sucesso → `doc-keeper` com "concluído Pxx: <resumo>"; `git add -A`;
     `git commit -m "Pxx: <título>"`; merge na branch principal (`git checkout main && git merge --no-ff pxx-<slug>`).
   - falha após as tentativas → `doc-keeper` com "bloqueado Pxx: <motivo em 1 linha>";
     escreva os detalhes em `docs/BLOQUEIOS.md` (o que tentou, erro exato, pergunta para o Marco);
     commit na branch `pxx-<slug>` sem merge; volte para `main`; siga para o próximo prompt
     que não dependa deste.
8. Repita até cumprir a quantidade.

## Regras de economia
- Use o agente do modelo mais barato que resolve: tarefas mecânicas → `qa-runner`/`doc-keeper`
  (Haiku); código → `dev-gdscript`/`test-writer`/`level-designer` (Sonnet); decisões de
  regra, algoritmos difíceis e revisão → `designer-regras`/`solver-engineer`/`revisor` (Opus).
- **Fable não é usado neste projeto.** Nunca passe `model` ao chamar um agente: o modelo
  vem do arquivo do agente. Opus nunca roda comandos nem atualiza documentação.
- Não repita um agente com o mesmo pedido sem mudar algo; se travou duas vezes, bloqueie.

## Nunca
- Apagar ou afrouxar testes para passar o gate.
- Mudar `docs/RULES.md` sem o `designer-regras`.
- `git push --force`, apagar branches ou arquivos fora do projeto.
- Mexer em arte, som, loja ou monetização (fora do escopo desta fase).

## Saída final
Uma tabela: prompt, resultado (concluído/bloqueado), commits, tempo do gate.

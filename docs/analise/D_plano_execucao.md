# Plano de execução (síntese das análises A, B e C)

Data: 2026-12-16. Autorização do Marco: executar o plano, a fila e a geração de arte sem parar; validar tudo no fim. Sem push. Commits locais por prompt, como a fila já faz.

Fontes: `A_diagnostico_tecnico.md`, `B_diversao_gameplay.md`, `C_proposta_trilha.md`.

## Princípios
- Não mudar regra, dificuldade ou estrelas sem evidência de jogador real. Isso fica registrado e vai para a R1/R2 (ver "Fica para o Marco").
- Mapa novo entra ao lado, atrás de chave; telas antigas ficam como reserva; nenhum teste é apagado ou afrouxado.
- Perfil continua v5. Estado só visual em `user://mapa.cfg`.
- Arte só pelo `/gerar-arte`; nada vira "aprovado" sem o Marco; prompts do estilo antigo são reescritos antes de gerar.
- Lançamento = Treino + Mata + Rio (`LAUNCH_CHAPTERS`). O Interior é prioridade 2.

## Ordem de execução
1. **P38** (áudio): corrigir o teste que trava o gate, gate, revisor, doc, commit, merge.
2. **P48** Galeria de Guardiões (liberado: P47 concluído).
3. **P51** Tela inicial nova (inclui "Continuar", usando o mesmo `trail_state` do mapa).
4. **P52** Mapa em trilha (revisado conforme C: estado puro, dados em `data/mapa.json`, cenário por faixas, intro de capítulo, câmera na fase atual). Fatiar: (a) `trail_state` + dados + testes; (b) tela com fallback de arte; (c) cenário e intro quando a arte chegar.
5. **Novo — PX1 "Primeiros minutos"** (itens P1 da análise B, só interface/texto, sem regra): dizer a regra de vitória, esconder "Evolução: desligada" e "Modo: Progressão" fora do modo teste, explicar toque no invasor, estabilizar "tocar no guardião posicionado", trocar a linha "Combo: N golpes", conferir o texto de Desafio antes de 01/01/2027.
6. **Arte** (`/gerar-arte`, nada aprovado sozinho): A3 (cartas do elenco, lote 2 gerado; seguir com os próximos lotes de 3 após o Marco escolher), A4/mapa (faixas da Mata e do Rio, nós, placas, ícones; Interior depois), reescrita dos prompts `fundo_cap3_*`.
7. **Desempenho**: reimportar texturas em VRAM comprimida em cópia e medir; `vignette` sem carregar folhas inteiras; estrela/moeda em tamanho real. Só aplicar o que não alterar a aparência sem o Marco ver (comparação por capturas).

## Fica para o Marco / jogadores (não executar sozinho)
- R1/R2 (teste humano). Trocar a métrica "Repete por vontade" da R1 (estrelas de fase não medem nada em 68 de 70 fases).
- Regra de estrelas e aplicação da regra 10.7 em mais fases (designer + decisão do Marco).
- Rebalanceio do Cap. 1 (P35 depende da R1).
- Narrativa dos capítulos (texto de intro/fecho): rascunho com base no que existe, Marco aprova.
- Chefes (P40 bloqueado até OK-E6).
- Medição em aparelho Android (memória, FPS, toque).
- Aprovação de toda arte e de todo áudio.

## Critérios de aceite gerais
- `GATE: OK` em cada prompt; revisor `APROVADO`; STATUS/CHANGELOG atualizados.
- Mapa abre na fase atual em 9:16 a 9:21 e tablet (capturas no playtest).
- Nenhuma imagem provisória apresentada como final (rótulo "PROVISÓRIO").

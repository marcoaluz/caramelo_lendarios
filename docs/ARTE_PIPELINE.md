# Pipeline de arte com a Ludo.ai

Como o Claude Code gera, revisa e importa a arte do jogo. Estilo em `docs/ESTILO_ARTE.md`;
lista do que gerar (190 itens, com prompts) em `art/manifesto.json`.

## Instalação (uma vez, no seu computador)
1. Assine o plano **Pro** da Ludo (US$ 50/mês, 1.000 créditos, inclui CLI e API).
2. No terminal: `npm install -g @ludoai/cli` e depois `ludo login` (abre o navegador).
3. Confira: `ludo account` mostra o plano e os créditos.
4. Opcional: `ludo skill install --project` ensina ao Claude Code todos os comandos da Ludo.
5. Em `.claude/settings.json`, dentro de `permissions.allow`, acrescente
   `"Bash(ludo *)"` para não precisar aprovar cada comando.
6. Nunca coloque a chave no repositório. O `ludo login` guarda a chave fora do projeto.

## Time
| Agente | Modelo | Papel |
| --- | --- | --- |
| `diretor-arte` | Sonnet | Prepara lotes a partir do manifesto e revisa as imagens contra o guia |
| `arte-runner` | Haiku | Roda o `ludo`, baixa, gera `SpriteFrames` do Godot, conta créditos |
| `designer-regras` ou você | Opus / humano | Só para mudar o guia de estilo ou destravar item reprovado 3 vezes |

Acrescentar estas duas linhas à tabela "Time de agentes" do `CLAUDE.md`:

```
| Preparar e revisar arte (Ludo) | `diretor-arte` | Sonnet |
| Gerar, baixar e importar arte | `arte-runner` | Haiku |
```

## Uso
```
/gerar-arte 1                         # gera a onda 1 (bases primeiro)
/gerar-arte aprovar caramelo_base     # você aprova a variação escolhida
/gerar-arte 1                         # agora gera as animações da onda 1
```

## Ondas e custo estimado (créditos por tentativa)
| Onda | Conteúdo | Itens | Créditos |
| --- | --- | --- | --- |
| 1 | Vídeo de 15 s: Caramelo, Iara, turista, terrenos básicos, moldura, fundo Cap. 1, latido, splash | 27 | ~48 |
| 2 | Capítulo 1: Saci, Curupira, Batatão, Boitatá, lenhador, grileiro, trator, efeitos | 47 | ~86 |
| 3 | Capítulo 2: Boto, Galafuz, Cobra Grande, garimpeiro, drone, rio sujo, efeitos | 32 | ~59 |
| 4 | Interface: botões, painéis, 15 ícones, estrelas, logo-mascote, menu, mapa, telas de referência | 40 | ~57 |
| 5 | Capítulo 3: Mula, Lobisomem, Mãe-de-Ouro, Influencer, fundos dia e noite, efeitos | 27 | ~50 |
| 6 | Temporada: ET de Varginha | 6 | ~12 |
| 7 | Áudio (opcional): 11 efeitos sonoros | 11 | ~22 |
| | **Total** | **190** | **~332** |

Com 3 a 5 tentativas nas animações, o total real fica entre **700 e 1.000 créditos**:
cerca de um mês do plano Pro para toda a arte do lançamento (ondas 1 a 4).

## Quando assinar
Depois do teste com pessoas (semana 1 do plano de melhorias). A onda 1 serve para o vídeo
de 15 segundos da semana 2.

## Pontos dos Termos da Ludo (versão de 4/11/2026)
- Os resultados são seus, com uso comercial, e continuam seus depois de cancelar (§6.3).
- Automação só pelas ferramentas oficiais: CLI, MCP, API ou plugin (§7h).
- A Ludo pode usar o conteúdo para treinar modelos (§6.7): ver na Política de Privacidade como recusar.
- Você responde por semelhança com obras de terceiros (§16, §18): nunca pedir "no estilo de".
- Proteção por direito autoral não é garantida (§6.4c): desenhar ou retocar à mão o Caramelo base.
- Dados apagados 3 meses depois do fim do plano pago; créditos somem 30 dias depois: baixar tudo.

## Prompt para a fila (P12.8 — Pipeline de arte)
Acrescentar ao `docs/PROMPTS.md` e ao `docs/STATUS.md` depois do P12:

> **P12.8 — Pipeline de arte e onda 1** · depende: P12.1 · agentes: `diretor-arte` → `arte-runner` →
> `dev-gdscript` → `qa-runner` → `revisor` → `doc-keeper`.
> 1. `/gerar-arte 1` até o Marco aprovar Caramelo, Iara, turista, terrenos, moldura e efeitos.
> 2. `dev-gdscript`: `board.gd` passa a desenhar tiles e `AnimatedSprite2D` com os `SpriteFrames`
>    aprovados quando existirem; sem arte, continua com formas e letras (fallback obrigatório).
> 3. Eventos `act`, `hit`, `defeat`, `move`, `splash`, `drown` tocam as animações correspondentes.
> 4. Pronto quando: `GATE: OK`, playtest com capturas mostrando a arte, revisor `APROVADO`.

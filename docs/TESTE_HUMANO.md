# Roteiro de teste humano (5 pessoas)

Objetivo: ver se alguém sem explicação entende o jogo, quer mais fases e volta por 3★.

## Preparação (quem conduz)

- Jogo em celular ou em tela 720x1280. Antes de cada pessoa, apagar `user://perfil.cfg`, `user://progresso.cfg` e `user://ajustes.cfg` (o `progresso.cfg` é migrado pelo jogo; o `ajustes.cfg` pode ter `debug=true`, que libera todas as fases). No PC, o `user://` fica em `%APPDATA%\Godot\app_userdata\Caramelo e os Lendários\` (nome em `config/name` do `project.godot`).
- Não explique regras, não mostre a tela de ajuda, não aponte soluções.
- Se a pessoa pedir ajuda, responda só: "Joga aí como você achar melhor."
- Deixe a pessoa jogar sozinha até ela dizer que parou.
- Anote tudo na tabela do fim, sem interpretar na hora.

## Roteiro

1. Entregue o aparelho e diga só: "Esse é um jogo de puzzle. Joga aí."
2. Cronometre desde o início até o **primeiro Resolver** apertado.
3. Anote em que fase e em que momento a pessoa travou (ficou parada mais de 1 minuto sem tocar, ou desistiu).
4. Anote cada fase que a pessoa repetiu (jogou de novo depois de vencer ou de perder).
5. Quando a pessoa parar, pergunte uma vez: "Quer mais fases?" e anote a resposta literal.
6. Dia seguinte (ou uma hora depois, se não for possível): pergunte "Quer jogar de novo?" e anote se ela voltou para tentar 3★.

Não pergunte mais nada além disso.

## Critério de aceite

- **4 de 5** pessoas pedem mais fases.
- **3 de 5** pessoas voltam para tentar 3★.

Se não atingir, não ajuste as fases sem registrar em `docs/DECISOES.md` o que foi observado.

## Tabela de anotação

| Pessoa (código) | Data | Tempo até o 1º Resolver (min:s) | Onde travou (fase e momento) | Fases repetidas | Pediu mais fases? (sim/não) | Voltou para 3★? (sim/não) | Observações |
| --- | --- | --- | --- | --- | --- | --- | --- |
| 1 | | | | | | | |
| 2 | | | | | | | |
| 3 | | | | | | | |
| 4 | | | | | | | |
| 5 | | | | | | | |

Resultado: pedem mais fases ____ de 5 · voltam por 3★ ____ de 5 · critério atingido? (sim/não)

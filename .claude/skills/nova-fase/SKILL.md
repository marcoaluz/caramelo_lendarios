---
name: nova-fase
description: Pipeline para criar fases e capítulos do Caramelo e os Lendários - planejar a curva, gerar candidatas, escolher, validar solução e margem de erro, escrever dica. Use ao criar ou ajustar fases.
argument-hint: [capitulo ou fase]
---

# Criar fases: $ARGUMENTS

## 1. Planejar (antes de gerar qualquer coisa)
Monte a tabela do capítulo em `docs/capitulos/cap<N>.md`:

| # | Nome | Ensina | Mão | Invasores | Dificuldade 1–5 |

- Elemento novo a cada 3–4 fases; primeiro sozinho, depois combinado.
- Fases 1–5: dificuldade 1–2. Fases 6–14: 2–3. Fases 15–20: 3–5, exigem combo.
- Fase 20 = "prova final" do capítulo, com todos os elementos.

## 2. Gerar
`bash tools/godot.sh generate <spec>` (ver `tools/generate_levels.gd`; adicione specs novas lá).
Prefira candidatas com 1–3 soluções em Poder 1 e que usem a ideia do campo "Ensina".

## 3. Escolher e polir à mão
- Leia a solução com `bash tools/godot.sh check <arquivo>` e pergunte: a solução é
  "bonita"? Tem um momento de combo visível? Um iniciante entende por que perdeu?
- Remova invasores e pedras que não importam.
- Mapa com espaço vazio para respirar; evite fases lotadas.

## 4. Validar (obrigatório)
`bash tools/godot.sh validate` precisa dar OK para a fase, cumprindo a seção 10 do RULES.md:
solução com `par` guardiões, nenhuma com menos, 1–6 soluções em Poder 1 (fora tutorial),
teto de margem em Poder 2.

## 5. Escrever
- `name`: curto e engraçado, no tom da bíblia de personagens.
- `hint`: ≤ 90 caracteres, ensina a ideia, não entrega posição.
- `meta.teaches`: uma frase.

## 6. Conferir pela interface
`bash tools/godot.sh playtest <id> reports/shots` e olhe a captura do meio da resolução.

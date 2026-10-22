# Benchmark do solucionador

- Godot: 4.7.2-stable (official)
- Tempo: melhor de 2 execuções, em ms (Poder 1 e Poder 2, `max_size` livre).
- `vitórias` = soma de `by_size` (todas as soluções de todos os tamanhos).

| Fase | Nome | Guardiões | Invasores | par | soluções (Nv1) | vitórias Nv1 | vitórias Nv2 | ms Nv1 | ms Nv2 | exemplo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| p01 | Primeiro latido | 1 | 2 | 1 | 3 | 3 | 3 | 2.1 | 2.1 | caramelo(3,0)v |
| p02 | Bateu! | 1 | 2 | 1 | 1 | 1 | 1 | 2.2 | 1.9 | caramelo(0,2)> |
| p03 | Escorrega, turista | 1 | 2 | 1 | 1 | 1 | 1 | 2.2 | 2.0 | caramelo(2,0)v |
| p04 | Redemoinho do Saci | 1 | 4 | 1 | 1 | 1 | 1 | 1.2 | 1.2 | saci(2,2) |
| p05 | Late e gira | 2 | 3 | 2 | 1 | 1 | 19 | 38.1 | 36.1 | caramelo(2,5)^ saci(4,4) |
| p06 | A voz da Iara | 1 | 3 | 1 | 1 | 1 | 1 | 0.5 | 0.5 | iara(2,2) |
| p07 | Para o rio! | 2 | 3 | 2 | 1 | 1 | 1 | 8.9 | 8.6 | caramelo(3,0)v iara(4,2) |
| p08 | Tratorzão do Desmate | 3 | 3 | 3 | 1 | 1 | 12 | 97.7 | 95.6 | caramelo(1,2)> saci(4,4) iara(2,3) |
| p09 | Turista no rio | 3 | 3 | 3 | 4 | 4 | 71 | 64.6 | 63.3 | caramelo(1,2)> saci(5,3) iara(4,5) |
| p10 | A mata em festa | 3 | 4 | 3 | 2 | 2 | 19 | 128.6 | 131.6 | caramelo(2,0)v saci(3,1) iara(1,2) |
| sint_a | Aberto, rio 1 casa | 3 | 6 | -1 | 0 | 0 | 0 | 177.0 | 180.9 | - |
| sint_b | Aberto, rio 3 casas | 3 | 6 | -1 | 0 | 0 | 0 | 215.4 | 210.6 | - |
| sint_c | Aberto, rio 6 casas | 3 | 6 | -1 | 0 | 0 | 0 | 311.4 | 305.3 | - |
| sint_d | Aberto, rio 6, mão de 4 | 4 | 6 | -1 | 0 | 0 | 0 | 11957.6 | 11245.3 | - |

Total: 25292.5 ms

Gerado com `bash tools/godot.sh bench reports/bench_depois.md --quatro`. `sint_d` é informativa
(4 guardiões, 2 direcionais; fora da meta do P04); o "antes" dela está no adendo de `bench_antes.md`.
Contagens, `par` e exemplo idênticos aos de `bench_antes.md` em todas as linhas.

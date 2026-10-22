# Benchmark do solucionador

- Godot: 4.7.2-stable (official)
- Tempo: melhor de 2 execuções, em ms (Poder 1 e Poder 2, `max_size` livre).
- `vitórias` = soma de `by_size` (todas as soluções de todos os tamanhos).

| Fase | Nome | Guardiões | Invasores | par | soluções (Nv1) | vitórias Nv1 | vitórias Nv2 | ms Nv1 | ms Nv2 | exemplo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| p01 | Primeiro latido | 1 | 2 | 1 | 3 | 3 | 3 | 4.8 | 7.7 | caramelo(3,0)v |
| p02 | Bateu! | 1 | 2 | 1 | 1 | 1 | 1 | 4.5 | 4.2 | caramelo(0,2)> |
| p03 | Escorrega, turista | 1 | 2 | 1 | 1 | 1 | 1 | 4.5 | 4.3 | caramelo(2,0)v |
| p04 | Redemoinho do Saci | 1 | 4 | 1 | 1 | 1 | 1 | 1.7 | 1.7 | saci(2,2) |
| p05 | Late e gira | 2 | 3 | 2 | 1 | 1 | 19 | 189.9 | 199.0 | caramelo(2,5)^ saci(4,4) |
| p06 | A voz da Iara | 1 | 3 | 1 | 1 | 1 | 1 | 0.4 | 0.4 | iara(2,2) |
| p07 | Para o rio! | 2 | 3 | 2 | 1 | 1 | 1 | 61.0 | 59.8 | caramelo(3,0)v iara(4,2) |
| p08 | Tratorzão do Desmate | 3 | 3 | 3 | 1 | 1 | 12 | 1005.6 | 981.0 | caramelo(1,2)> saci(4,4) iara(2,3) |
| p09 | Turista no rio | 3 | 3 | 3 | 4 | 4 | 71 | 671.7 | 675.5 | caramelo(1,2)> saci(5,3) iara(4,5) |
| p10 | A mata em festa | 3 | 4 | 3 | 2 | 2 | 19 | 1069.7 | 1091.6 | caramelo(2,0)v saci(3,1) iara(1,2) |
| sint_a | Aberto, rio 1 casa | 3 | 6 | -1 | 0 | 0 | 0 | 1054.7 | 1029.2 | - |
| sint_b | Aberto, rio 3 casas | 3 | 6 | -1 | 0 | 0 | 0 | 1207.1 | 1201.8 | - |
| sint_c | Aberto, rio 6 casas | 3 | 6 | -1 | 0 | 0 | 0 | 1492.9 | 1462.4 | - |

Total: 13486.9 ms

## Adendo (medido depois, com o código do commit f2addbb numa cópia limpa)

`sint_d` (4 guardiões: caramelo, caramelo, saci, iara; mapa de sint_c), informativa, fora da meta do P04,
melhor de 1 execução:

| Fase | Nome | Guardiões | Invasores | par | soluções (Nv1) | vitórias Nv1 | vitórias Nv2 | ms Nv1 | ms Nv2 | exemplo |
| --- | --- | --- | --- | --- | --- | --- | --- | --- | --- | --- |
| sint_d | Aberto, rio 6, mão de 4 | 4 | 6 | -1 | 0 | 0 | 0 | 67915.1 | 67529.1 | - |

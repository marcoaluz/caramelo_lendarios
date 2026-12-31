# Monetização do jogo completo

Vale para o jogo **completo**. A demo (feature `lancamento`: presets `Android` e `Play Store`) não
tem loja, passe, missões, convidados, anúncio nem compra, e o pacote dela não leva os arquivos
deles. Pedido do Marco em 2026-12-31; as escolhas estão em `DECISOES.md` nessa data. As contas de
XP, presente e missões estão na `PROGRESSAO.md` §24 a §27.

## 1. Regras que não se quebram

1. **Nada é sorteado.** Todo produto e todo nível do passe mostra antes o que entrega (ECA Digital,
   Lei 15.211/2025: sem caixa surpresa paga).
2. **Dinheiro não muda como uma fase se resolve.** Compra dá só guardião (que já joga emprestado de
   graça), dicas e enfeites. Moeda e fragmento, que viram Poder e estrela de carta, nunca saem por
   dinheiro: `Shop.error_of` e `Season.error_of` recusam o produto, e `test_ao_vivo` confere.
3. Toda fase continua com 3 estrelas em Poder 1 sem gastar (RULES 7 e 10).
4. Nada se perde por não abrir o jogo: a roda do presente espera, e o que ficou pronto no passe e
   nas missões é entregue na virada.
5. O convidado da temporada sai na trilha **grátis**. Depois dela, as fases dele continuam abertas.
6. Enquanto a cobrança for de teste, a Loja e a porta dos responsáveis dizem isso na tela.
7. Nenhuma chave, senha ou credencial entra no repositório.

Liga e desliga: `caramelo/loja_ligada` no `project.godot`, lido só por `HomeData.shop_enabled()`,
que devolve `false` na versão de lançamento seja qual for o ajuste.

## 2. Recompensa

Uma língua só para presente, missões, passe e loja (`scripts/live/rewards.gd`):
`{"coins", "hints", "fragments": {gid: n}, "cosmetics": [id], "guardian": gid}`, tudo opcional.
Quem aplica é `LiveOps.grant`. Guardião repetido vira 20 fragmentos dele.

## 3. Enfeites (`data/enfeites.json`)

Quatro lugares: lenço do Caramelo, moldura do tabuleiro, festa da vitória e fundo da tela inicial.
São feitos com a arte que já existe (cor por cima e efeitos por código); nenhum crédito foi gasto.
Cada um vem de **um** lugar: moedas do jogo (120 a 250), pacote da loja ou passe. As regras nunca
leem um enfeite.

## 4. Loja (`data/loja.json`)

| Produto | Preço | Entrega | Uma vez |
| --- | --- | --- | --- |
| `curupira` | R$ 4,90 (confirmado pelo Marco) | o Curupira | sim |
| `cuca` | R$ 14,90 (MD4) | a Cuca | sim |
| `apoiador` | R$ 14,90 (provisório) | lenço e moldura de apoiador | sim |
| `pacote_inicial` | R$ 4,90 (provisório) | 10 dicas, lenço e moldura de festa | sim |
| `dicas_10` | R$ 4,90 (provisório) | 10 dicas | não |
| `dicas_30` | R$ 9,90 (provisório) | 30 dicas | não |
| `passe_s1`, `passe_s2`, `passe_s3` | **em aberto, decisão do Marco** | trilha premium da temporada | sim |

- O preço muda numa linha do JSON. O do passe está em `passe.price`; vazio aparece
  `Preço a definir`. Há duas propostas na mesa: R$ 39,90 por temporada de 8 semanas (MD9) e
  R$ 9,90 por 30 dias. O jogo aceita as duas: a duração está em `data/temporadas.json`.
- Com a Google ligada, o texto do preço vem da Google, não do arquivo.
- Produto que passaria do teto de 99 dicas não é vendido (nada pago se perde).
- **A trilha premium de hoje é modesta**: por temporada, 3 ou 4 enfeites por cor e 26 ou 27 dicas.
  Antes de cobrar o preço alto, vale ter arte nova (§7).

## 5. Porta dos responsáveis

Toda compra com dinheiro passa por `purchase_gate.gd`: produto, preço, o que entrega, o aviso de
teste (se for) e uma conta escrita por extenso (`Quanto é sete vezes oito?`, de 3 a 9). Errou, a
conta muda. Não verifica idade: só evita o toque sem querer de uma criança pequena. O Modo Teste e
o provedor indisponível recusam antes de abrir a porta.

## 6. Cobrança de verdade (desligada)

Provedor injetado em `main.purchase_provider`:

| Provedor | Quando | Cobra? |
| --- | --- | --- |
| `FakePurchaseProvider` | sempre, hoje | não. "Vende" só com a feature `compra_teste` ou com Debug num build de debug |
| `GooglePlayProvider` | feature `loja_google` no preset **e** plugin `addons/GodotGooglePlayBilling` instalado | sim |

`GooglePlayProvider` foi escrito pela documentação pública do plugin e testado com um cliente falso
(`tests/test_google_play.gd`). **Nunca falou com a Google.** A ordem é: a Google confirma, o jogo
entrega e salva, e só então a compra é reconhecida (item único) ou consumida (dica). Se o jogo
fechar no meio, a compra volta na próxima abertura. Pix ou boleto pendente entrega quando cair.
`Restaurar compras` fica na Loja e roda sozinho ao abrir. Sem servidor, a assinatura da compra não é
conferida fora do aparelho: aceitável para enfeites e dicas, e fica registrado.

Para ligar (passos do Marco ou com ele):

1. Play Console com perfil de pagamentos e o aplicativo do jogo completo criado.
2. Criar os produtos com os ids do §4 e os preços finais, inclusive o do passe.
3. Parecer de advogado sobre a loja e o passe para público com menores (ECA Digital, LGPD).
4. Instalar o plugin em `addons/`, ligar o gradle e a permissão de internet no preset, trocar
   `compra_teste` por `loja_google` e assinar com a chave dele.
5. Testar com um testador de licença da Google num celular: comprar, cancelar, Pix pendente,
   reinstalar e restaurar.
6. Atualizar a política de privacidade e a ficha da loja (o jogo passa a ter compras).

## 7. Fora desta versão

| O quê | Por quê |
| --- | --- |
| Gemas, conta e servidor | não aprovados; tudo roda sem rede |
| Caixa surpresa ou sorteio pago | proibido (§1) |
| Anúncio de verdade | precisa de conta AdMob e de cuidado com menores; por isso o jogo completo de teste roda **sem energia** (não haveria como recarregar vendo anúncio) |
| Tela de idade e termos | os termos são do Marco; entra com a cobrança |
| Voz e cena próprias dos convidados, lenços e molduras desenhados | gastam créditos (Ludo e ElevenLabs): só com o sim do Marco |

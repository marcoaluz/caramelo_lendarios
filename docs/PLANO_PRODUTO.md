# Caramelo e os Lendários: plano de produto (apresentação, monetização e conta)

Data: 2026-12-10 · Base: repositório em `main` (commit 405554c), análise anterior do Claude,
`docs/PLANO_EVOLUCAO.md` (Fase H) e `docs/CARTAS_GUARDIOES.md` (Fase J).
Os prompts de código estão em `docs/PROMPTS.md` (Fases J a M). **Numeração ajustada em 2026-12-10**: o rascunho usava Fase I = cartas, J/K/L e P42–P59; na fila viraram Fase J (cartas, P46–P49), K (apresentação, P50–P54), L (monetização, P55–P61), M (conta, P62–P63), paradas OK-P55, L-A, L-B, M0, e PROGRESSAO §22–§25, para não colidir com a Fase I existente (Energia, nível do herói). Este texto já usa os números novos.

## 0. Ordem geral

1. **Fase H (jogabilidade)** continua em primeiro: telemetria, teste R1, Caramelo na mão,
   derrota que ensina, animações e som.
2. **Fase J (cartas)** e **Fase K (apresentação: textos, menu, mapa, tabuleiro)** andam enquanto
   a Fase H espera os testes com pessoas.
3. **R2** (segundo teste com pessoas) confirma que o jogo diverte.
4. **Fase L (monetização e retenção)**: primeiro a especificação, que você aprova; depois o
   código, ainda com anúncio e compra falsos; por último a ligação real com AdMob e Google Play.
5. **Teste fechado na Google Play**, obrigatório para a sua conta pessoal.
6. **Fase M (conta e nuvem)**: Play Games, conquistas e progresso salvo na nuvem. É o último
   passo, como você pediu.

## 1. O que aproveitei da análise anterior (além das categorias)

| Ponto da análise | Situação | Onde entra |
| --- | --- | --- |
| Menu: mais destaque à Progressão | o "Jogar" já é grande, mas não diz onde você parou | P51: "Continuar: Mata · Fase 7" |
| Área de eventos e novidades | não existe | P51: faixa de novidades, lida de arquivo local |
| Perfil e guardiões no menu | não aparecem | P51: miniaturas das cartas no menu |
| Tela de Guardiões como coleção | parece planilha | Fase J (P48) |
| Animação satisfatória das ações | só tween básico | P37 (já na fila) |
| Personalidade ao atacar e apanhar | parcial | P37 e P38 (já na fila) |
| Resultado com impacto visual e sonoro | fraco | P53: tela de resultado animada |
| "Sentir que escolheu uma equipe" | não há escolha | P39 (Treino de equipe, já na fila) |
| Teste com pessoas | nunca feito | R1 e R2 (já na fila) |
| Não mexer em regras e economia na 1ª etapa | ok | mantido: nada da Fase K muda regra |

## 2. Textos do jogo com design próprio (P50)

Hoje o jogo usa a **fonte padrão do Godot** (`ThemeDB.fallback_font`). É por isso que os
textinhos ficam com cara de sistema. O `ESTILO_ARTE.md` já indica Baloo 2 ou Nunito, e títulos
com contorno sépia.

Proposta:

| Tipo de texto | Estilo |
| --- | --- |
| Títulos e nomes (fase, guardião, "Vitória!") | Baloo 2 ExtraBold, degradê dourado, contorno sépia grosso e sombra, como o logo |
| Placas (nome da fase, nome na mão) | texto sobre plaquinha de madeira |
| Textos flutuantes do tabuleiro (−1, Afogou!, Tonto!, Bateu!, Cadeia!) | contorno grosso; cor do guardião que causou; entram crescendo e saltando; números maiores para dano maior |
| Botões | Baloo 2 Bold, contorno escuro |
| Corpo (regras, ajustes) | Nunito ou Baloo 2 Medium, sem contorno, sépia sobre pergaminho |

As duas fontes são livres (licença OFL) e entram nos créditos.

## 3. Minhas sugestões além do que já foi falado

Em ordem de impacto na vontade de voltar:

1. **Mapa de capítulos em trilha (P52).** No lugar da lista de fases, uma trilha pela Mata,
   pelo Rio e pelo Interior, com o Caramelo andando até a próxima fase. Mostra quanto falta e
   dá vontade de seguir.
2. **Tela de resultado que liga a fase à coleção (P53).** As estrelas caem em 3D, as moedas
   voam para o contador e os fragmentos voam para a carta do guardião usado. O jogador vê que
   vencer melhora a carta.
3. **Tabuleiro com menos texto (P53).** Hoje há quatro blocos de texto acima e abaixo do
   tabuleiro. O objetivo da fase vira ícones, a regra do guardião aparece só ao tocar nele, e
   o tabuleiro ganha espaço.
4. **Missões diárias e calendário de 7 dias (P56).** Três missões simples por dia ("Vença 3
   fases", "Use a Iara", "Faça 3★"). Recompensas fixas, sem sorteio.
5. **Compartilhar o Desafio do Dia como imagem.** O texto em emojis já existe; uma imagem com a
   carta do Caramelo e as estrelas vai melhor no WhatsApp. É divulgação de graça.
6. **Vibração leve nos golpes (P54)**, desligável nos ajustes.
7. **Lembrete do Desafio do Dia** por notificação local, só se o jogador aceitar.
8. **Conquistas do Play Games (Fase M).** Saem baratas depois que o login estiver feito.
9. **Cuidado com marcas nos cosméticos.** A ideia antiga de "camisa do time" esbarra em marca
   registrada. Melhor: bandana verde e amarela, festa junina, carnaval, Natal.

### Uma dúvida: energia

O seu menu mostra "Energia 4/5 · +1 em 29 min", mas isso não está no GitHub. Deve estar só na
sua máquina. Minha opinião: num puzzle em que errar faz parte, energia que gasta a cada
tentativa pune justamente a tentativa e erro que o plano quer estimular. Recomendo:
**sem energia no lançamento**. Se quiser manter, que gaste só ao **perder**, recarregue rápido,
e nunca valha para o Desafio do Dia nem para fases já vencidas. A decisão entra no OK-P55.

## 4. Monetização: proposta para você aprovar (OK-P55)

### Regras que não se quebram

- **Sem loot box.** O ECA Digital (Lei 15.211/2025) está em vigor desde 17/03/2026, proíbe
  caixas de recompensa em jogos para crianças e adolescentes ou de acesso provável por eles, e
  também mira mecanismos de uso compulsivo. Um jogo com cachorro e folclore será jogado por
  crianças. Então: tudo com recompensa fixa, nada sorteado, nada que puna quem fica um dia sem
  jogar.
- **Nunca vender estrela nem vitória.** Nenhuma fase exige pagamento.
- **Não vender moedas**, porque moeda compra Poder.
- **Idade na primeira abertura** (pergunta neutra), para configurar os anúncios. Menor de idade
  recebe anúncio não personalizado.
- **Consulta a um advogado** antes de ligar anúncios e compras de verdade. Este plano não é
  orientação jurídica.

### Fontes de receita

| Fonte | Como funciona | Preço sugerido (ponto de partida) |
| --- | --- | --- |
| Anúncio com recompensa | o jogador escolhe ver: 1 dica; dobrar as moedas da vitória; +3 fragmentos do guardião usado. Teto diário somado (hoje `ADS_PER_DAY = 3`; proposta: 5) | grátis |
| Intersticial (tela cheia entre fases) | só depois da fase 12 e do 1º dia; no máximo 1 a cada 3 vitórias **e** 1 a cada 4 min; nunca após derrota, nunca no Desafio, nunca durante a resolução | grátis |
| Banner | **não usar**: rouba espaço do tabuleiro em 720×1280 | — |
| Remover anúncios | compra única: tira os intersticiais e dá 1 dica grátis por dia; anúncios com recompensa continuam opcionais | R$ 14,90 |
| Passe da Mata (temporada de 30 dias) | trilha grátis e trilha premium, 30 níveis, XP de fases, Desafio e missões. Grátis: moedas, dicas, fragmentos e o **guardião da temporada** no fim. Premium: cosméticos (bandanas, molduras de carta temáticas, fundo de menu), mais dicas | R$ 9,90 por temporada |
| Pacote de dicas | 10 dicas / 30 dicas | R$ 4,90 / R$ 9,90 |
| Pacote inicial (uma vez, depois da fase 10) | 10 dicas, bandana exclusiva, moldura de carta exclusiva | R$ 4,90 |
| Guardião pago (Curupira) | já existe ("emprestado" nas fases) | R$ 4,90 |

**Temporadas:** a 1ª pode ser a do ET de Varginha, que já tem regra e arte; a Cuca entra
depois, quando tiver regra e fases.

**Moldura de temporada** é o melhor produto cosmético do jogo: o sistema de cartas da Fase J já
separa moldura e personagem, então uma "moldura Junina" do Caramelo é só mais uma peça.

### Recompensas diárias

| Item | Proposta |
| --- | --- |
| Calendário de 7 dias | recompensas fixas (moedas, dica, fragmentos, cosmético no 7º dia). Ficar um dia sem jogar **pausa** o calendário, não zera |
| Missões diárias | 3 por dia, simples, trocam à meia-noite local; dão moedas, fragmentos e XP do passe |
| Desafio do Dia | como hoje (10 moedas por estrela) + XP do passe |
| Remover anúncios | +1 dica por dia |

### Parte técnica (pesquisada em 2026-12-10)

- **Compras:** o plugin oficial `godot-google-play-billing` serve para Godot 4.2+. Desde
  31/08/2026 a Google só aceita app novo ou atualização com Billing Library 8 ou mais nova
  (prorrogação até 01/11/2026). Conferir a versão que o plugin embute antes de escolher.
- **Anúncios:** há plugins de AdMob para Godot 4 (Poing Studios v5, para 4.2+, e o da
  godot-sdk-integrations, para 4.4+). Há relato de erro de exportação do Gradle no Godot 4.7, e
  um fork só para corrigir isso. **Fazer um teste rápido num APK antes de escolher.**
- O jogo já tem `AdProvider` e `PurchaseProvider` falsos. As versões reais só trocam a
  implementação, e o resto do código não muda.

## 5. Login e conta (Fase M, último passo)

**Talvez você não precise de uma tela de login.** No Play Games Services v2, a autenticação
acontece sozinha, em segundo plano, quando o jogo abre, e a Google diz que não é preciso botão
de entrar. O que o jogo precisa:

1. **Primeira abertura:** idade e aceite de termos e política de privacidade. A política pode
   ficar no seu site `gamedevm.com`, e a Google Play exige uma.
2. **Play Games:** login automático, conquistas e placar do Desafio do Dia.
3. **Progresso na nuvem:** o perfil salvo no Play Games ("Saved Games"), para trocar de celular
   sem perder nada.
4. **Tela de Perfil** com o nome do Play Games, o botão "Salvar agora" e um botão de entrar só
   para quem recusou o login automático.
5. **Compras não dependem do login:** a Google Play devolve as compras pela própria conta.

O plugin `godot-play-game-services` (Godot 4) cobre login, conquistas, placares e salvamento na
nuvem. Esta fase substitui o P30 ("Conta de verdade, só design").

### O que é com você no Google (paradas fora da fila)

- Criar o app no Play Console, a ficha da loja e a política de privacidade.
- **Teste fechado:** a sua conta é pessoal e vinculada ao CPF. Contas pessoais criadas depois
  de 13/11/2023 precisam de pelo menos 12 testadores inscritos por 14 dias seguidos antes de
  pedir produção, e eles precisam usar o app de verdade. Esse teste pode ser o seu teste
  fechado de monetização.
- Perfil de pagamentos e produtos criados no Play Console. Testadores de licença para comprar
  sem pagar.
- Conta AdMob com os IDs dos blocos de anúncio. Até lá, só IDs de teste.
- Projeto do Play Games Services. Cadastrar a impressão digital SHA-1 da chave de upload
  **e** da chave de assinatura da Google Play, que é o erro mais comum quando o login falha só
  na versão da loja.

## 6. Decisões que ficam com você

1. Energia: tirar, ou manter só nas derrotas?
2. Preços da tabela da seção 4.
3. Passe: começar com o ET de Varginha?
4. Medir D1 e D7 no teste fechado: usar uma ferramenta de analytics (por exemplo, o Firebase,
   com cuidado com a LGPD e com menores) ou só a telemetria local do P27 e conversas com os
   testadores?

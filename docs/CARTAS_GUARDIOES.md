# Cartas dos Guardiões: direção de arte (versão 2 aprovada)

Base: protótipo "Carta do Caramelo, versão 2", aprovado pelo Marco em 2026-12-10.
Segue o `docs/ESTILO_ARTE.md` v3.0: pintura à mão, aquarela e guache, luz suave. Nos prompts
nunca entram o nome do estúdio de referência nem texto escrito na imagem.

## 1. Regra geral

Cada guardião tem **moldura própria** e **cenário próprio**. O que é igual em todas as cartas:

- Janela em arco com o personagem, placa de madeira com o nome, medalhão de nível, 5 estrelas
  lapidadas e painel de pergaminho (Poder, Alcance, Fragmentos).
- A carta é montada em camadas: cenário, personagem, primeiro plano, moldura e efeitos.
  Ao inclinar, cada camada anda num ritmo diferente, e isso dá a profundidade.
- Nome, nível, estrelas e números são desenhados pelo Godot, nunca pintados na imagem.

### O que cada categoria acrescenta (vale para todos)

| Categoria | Moldura | Luz do cenário (shader no Godot) | Efeitos |
| --- | --- | --- | --- |
| Bronze | material do guardião + borda de cobre; motivo pequeno; gemas apagadas | amanhecer, menos saturado | nenhum |
| Prata | borda de prata; medalhões nos cantos; motivo maior; gemas acesas | manhã clara | primeiros raios de luz, brilho fraco |
| Ouro | borda dourada; flora do habitat nas laterais; asas no brasão | tarde dourada | raios fortes, partículas do guardião |
| Platina | cristais ou gemas temáticas; brasão com gema | névoa colorida do guardião | holográfico mais forte |
| Ultimate | **ornamento épico** do guardião envolvendo a moldura; auréola | noite mágica | aura girando, asas de luz, partículas coloridas, pose especial |

**Economia de geração:** a luz por categoria é feita por shader sobre **um** cenário por
guardião. Não gerar 5 cenários.

## 2. Ficha de cada guardião

| Guardião | Cenário (fundo) | Material da moldura | Assinatura (cresce por categoria) | Primeiro plano | Ornamento épico (Ultimate) |
| --- | --- | --- | --- | --- | --- |
| Caramelo | clareira da Mata com raios de sol (já existe: `mata_manha_v3`) | madeira entalhada com cipós | bandana vermelha amarrada, patinhas, ipê-amarelo | samambaias | asas de luz e bandana dourada esvoaçando |
| Saci | bambuzal ao entardecer, redemoinho de folhas | bambu amarrado com cipó | gorro vermelho no brasão, redemoinhos nos cantos | folhas secas girando | tornado de folhas envolvendo a carta |
| Iara | remanso de rio com pedras, vitórias-régias e cachoeira ao fundo | madeira clara lavada pelo rio | conchas, escamas verdes, gotas | lírios d'água e reflexo | cachoeira escorrendo pela moldura |
| Curupira | mata fechada de árvores gigantes e raízes | raiz retorcida e musgo | pegadas viradas ao contrário, cabelo de fogo no brasão | raízes e cogumelos | chamas laranja subindo pelas raízes |
| Batatão | brejo à noite com fogo-fátuo sobre a água | madeira escura de brejo | bolinhas de fogo nos cantos | taboas | bolas de fogo orbitando a carta |
| Boitatá | mata à noite protegida do fogo, céu estrelado | madeira com veios de brasa | serpente de fogo contornando a borda | brasas subindo | a serpente fecha o círculo em volta da carta |
| Cobra Grande | igarapé largo sob lua cheia | madeira de canoa | corpo da cobra enrolado, escamas | água escura e raízes de mangue | a cobra enrola a carta inteira, olhos brilhando |
| Boto | beira-rio ao entardecer com bandeirinhas e lanternas de festa | madeira de cais pintada | chapéu branco no brasão, ondas | vitórias-régias, flor | onda rosa saltando sobre o topo |
| Galafuz | rio escuro à noite com chamas azuis sobre a água | madeira de barco antigo | chamas azuis nos cantos, lanterna | névoa sobre a água | chamas azuis dançando em volta da moldura |
| Mula sem Cabeça | estrada de terra do interior à noite, igrejinha ao longe | ferro e madeira de porteira | ferraduras nos cantos, trilha de fogo na base | capim e poeira | trilha de fogo correndo pela borda |
| Lobisomem | roça com milharal e cerca sob lua cheia | madeira de cerca rústica | lua cheia no brasão, marcas de garra | milho e capim alto | lua gigante atrás da carta, uivo de luz |
| Mãe-de-Ouro | gruta de serra com veios dourados | pedra com veios de ouro | pepitas e fios de ouro | cristais e pedras | raios dourados cruzando a moldura |
| ET de Varginha (temporada) | campo de Varginha à noite com luzes no céu | metal fosco com rebites | luzes piscando, pequenas antenas | mato do pasto | feixe de luz descendo do céu |

O Curupira continua pago. A carta dele vale como prévia na loja.

## 3. Peças para o Ludo

**Por guardião (12, mais o ET):**

1. Cenário em pé, 1024 px, sem personagem.
2. Primeiro plano com fundo transparente (só a parte de baixo).
3. Pose de carta: corpo inteiro, de frente ou 3/4, expressão marcante, fundo transparente.
4. Pose Ultimate: pose heroica, fundo transparente.
5. Moldura base com a janela em arco vazada e fundo transparente.
6. Ornamento épico (Ultimate) separado, com fundo transparente.

**Peças comuns (uma vez):** bordas de metal nas 5 cores, medalhões de canto, par de gemas,
asas do brasão, placa de madeira do nome, medalhão de nível, pergaminho e estrelas.
As estrelas podem continuar desenhadas no Godot, como no protótipo.

Total aproximado: 6 peças × 13 personagens + cerca de 10 comuns ≈ 88 imagens, em vez de
mais de 200 se cada categoria fosse pintada inteira.

## 4. Modelo de prompt (moldura base)

> Ornate card frame for a hand-painted 2D fantasy game, traditional hand-drawn animation
> look, gouache and watercolor texture, warm soft light. Tall portrait frame with an
> arched window cut out in the upper two thirds (fully transparent), a flat wooden name
> plank below the window and a parchment panel at the bottom. Frame material:
> **{material}**. Carved details: **{assinatura}**. Small empty diamond gem sockets on the
> middle of each side, a shield crest on top. Dark sepia outlines, organic brush strokes.
> Transparent background, centered, no text, no letters, no numbers, no characters inside
> the window.

Exemplo do Saci: `{material}` = "bamboo poles tied with jungle vine";
`{assinatura}` = "small swirling wind spirals in the corners, a red pointed cap carved on
the crest".

**Modelo para o cenário:**

> Hand-painted background, traditional 2D animation look, gouache and watercolor, soft warm
> light, Brazilian landscape: **{cenário}**. Empty center foreground clearing where a
> character will stand, depth with three planes, no characters, no text.

Usar as imagens de estilo do guia (`estilo_v3_cenario.png` para cenários,
`estilo_v3_personagem.png` para poses).

## 5. Ordem sugerida

1. Caramelo completo (as 6 peças), integrado no Godot e testado no celular.
2. Saci e Iara, para conferir que molduras diferentes funcionam no mesmo sistema.
3. O resto do elenco em lotes de 3, junto com a fila normal.
4. Peças comuns logo no passo 1, porque todas as cartas usam.

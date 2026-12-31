# Publicar na Google Play: o que só o Marco faz

O pacote, as imagens e os textos estão prontos. Faltam os passos com a conta, a chave e as declarações.
Regras do Google conferidas em 2026-12-31; os nomes dos menus podem mudar um pouco.

## 1. Jogar no celular antes de tudo

1. Instale o APK de teste (`caramelo_teste.apk`). Ele tem outro identificador e não atrapalha a versão da loja.
2. Jogue pelo menos as 10 primeiras fases, o Desafio do Dia e o Modo Infinito.
3. Confira: o jogo não engasga, o som sai, nada fica atrás da câmera, o Voltar funciona, o botão
   Compartilhar abre o WhatsApp, e o progresso continua lá depois de fechar o jogo à força.

Só envie à loja depois disso. O jogo nunca rodou num celular nesta versão.

## 2. Pôr a política de privacidade no ar

Suba `politica_privacidade.html` no site, por exemplo em `gamedevm.com/caramelo/privacidade`, e abra o
endereço numa janela anônima para ver se carrega sem login. A Play Console pede esse endereço. O mesmo
texto já está dentro do jogo, em Sobre o jogo.

O rodapé do resultado compartilhado mostra `gamedevm.com`: vale o site estar no ar antes do lançamento.

## 3. Criar a sua chave e assinar o pacote

A chave prova que as atualizações são suas. Ela **nunca** vai para o Git, para o chat nem para outra
pessoa. Guarde o arquivo e a senha em dois lugares seguros.

No computador, com o Java (JDK 17 ou mais novo) instalado, dentro da pasta do pacote:

```
keytool -genkeypair -v -keystore caramelo-envio.jks -alias envio -keyalg RSA -keysize 4096 -validity 10000
```

```
jarsigner -keystore caramelo-envio.jks -sigalg SHA256withRSA -digestalg SHA-256 caramelo_loja.aab envio
```

```
jarsigner -verify caramelo_loja.aab
```

O último comando precisa responder `jar verified` (ou `jar verificado`). Avisos sobre certificado
autoassinado ou sem carimbo de data são normais.

## 4. Criar o app na Play Console

1. Em play.google.com/console: **Criar app**, português (Brasil), Jogo, Grátis. As declarações dessa tela são suas.
2. Aceite a **Assinatura de apps do Google Play** quando ela aparecer: o Google guarda a chave final, e
   a sua fica só para envio. Se você perder a de envio, dá para trocar.
3. Preencha **Conteúdo do app** e a **página da loja** com o `FICHA.md`.

O identificador `com.gamedevm.caramelo` fica para sempre depois do primeiro envio. Se quiser outro, mude
antes em `export_presets.cfg` e gere o pacote de novo.

## 5. Teste fechado

1. Mande `caramelo_loja.aab` primeiro para o **Teste interno** e instale pela Play no seu celular.
2. Se a sua conta é pessoal e foi criada depois de 13/11/2023, o Google exige um **teste fechado com pelo
   menos 12 pessoas inscritas por 14 dias seguidos** antes de liberar a produção
   (regra: support.google.com/googleplay/android-developer/answer/14151465).
   A data de criação aparece na Play Console, nos detalhes da conta.
3. Convide umas 20 pessoas, porque quem sai no meio desconta da conta. As da rodada 1 de teste contam.
4. Depois dos 14 dias, peça **acesso à produção** no Painel. O Google costuma responder em até 7 dias.

Se a conta for mais antiga ou de empresa, dá para ir do teste interno direto para a produção.

## 6. Atualizações

Cada envio novo precisa de `version/code` maior em `export_presets.cfg` (hoje 1). Para gerar o pacote:

```
BUNDLETOOL=/caminho/bundletool-all.jar bash tools/aab.sh
```

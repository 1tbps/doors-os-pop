# pop-installer do Doors

O instalador do Pop!_OS (github.com/pop-os/installer) com duas mudanças do Doors:

- `doors.patch`: o português vem primeiro na lista de idiomas (e já selecionado), com o Brasil
  como país; o teclado brasileiro vem escolhido em seguida.
- `pt_BR.po`: tradução completa para o português do Brasil, no lugar da do Pop (que deixava
  metade das telas em inglês, como "Clean Install" e "Next"). Onde o Pop escreve "Pop!_OS", a
  tradução diz "Doors OS".

As cores e os desenhos não estão aqui: vêm do pacote `doors-instalador-visual`.

Publicar: aba Actions > Publicar instalador > Run workflow. Ele lê a versão do pop-installer no
repositório do Pop, compila o mesmo commit com as mudanças e publica `<versão do Pop>+doors<N>`
no APT do Doors. A cada mudança aqui, suba o `DOORS_REV` do `fonte.env`.

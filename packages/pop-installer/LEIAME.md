# pop-installer do Doors

O instalador do Pop!_OS (github.com/pop-os/installer) com duas mudanças do Doors:

- `doors.patch`: o português vem primeiro na lista de idiomas (e já selecionado), com o Brasil
  como país; o teclado brasileiro vem escolhido em seguida.
  Depois da tela de idioma, o instalador usa a tradução do idioma com o país (`LANGUAGE=pt_BR:pt`);
  o do Pop usava só o idioma (`LANGUAGE=pt`), que carrega a tradução de Portugal, incompleta, e
  deixava telas como a de tipo de instalação em inglês mesmo com o `pt_BR.po` completo.
  Senhas: as mesmas regras do Calamares do Doors Ubuntu e Debian, só como aviso (mínimo de 8,
  `maxrepeat=3`, `maxsequence=3`, `badwords=doors`) e sem a conferência no dicionário (`dictcheck=0`):
  o dicionário não vem no sistema, e toda senha mostrava "erro ao ler o dicionário".
  Telas de idioma e país: nome comprido termina em "…" (com o nome inteiro na dica), em vez de
  alargar a lista e empurrar a lista e o botão "Selecionar" para fora da janela.
  Passo "Instalando": a classe `DoorsCeu` desenha o céu girando de verdade atrás da ilha (imagens
  do `doors-instalador-visual`); sem as imagens, fica o desenho do CSS.
- `doors.patch` também muda a senha temporária da sessão ao vivo (módulo do dracut
  `debian/90pop-installer/pop-installer.sh`, do pacote pop-installer-dracut): "doorsos" e o nome "Doors OS" no lugar de
  "pop-os". O nome do usuário vem do boot (`username=doorsos`, em scripts/build.sh).
- `pt_BR.po`: tradução completa para o português do Brasil, no lugar da do Pop (que deixava
  metade das telas em inglês, como "Clean Install" e "Next"). Onde o Pop escreve "Pop!_OS", a
  tradução diz "Doors OS".

As cores e os desenhos não estão aqui: vêm do pacote `doors-instalador-visual`.

Publicar: aba Actions > Publicar instalador > Run workflow. Ele lê a versão do pop-installer no
repositório do Pop, compila o mesmo commit com as mudanças e publica `<versão do Pop>+doors<N>`
no APT do Doors. A cada mudança aqui, suba o `DOORS_REV` do `fonte.env`.

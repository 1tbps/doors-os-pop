# distinst do Alpendre

O instalador do Pop!_OS (`pop-installer`) faz a instalação pela biblioteca `libdistinst`. Ela
decide o carregador de boot pelo `NAME` do `/etc/os-release`: `Pop!_OS` ganha systemd-boot (sem
Secure Boot), `Ubuntu` ganha GRUB e shim, e um nome que ela não conhece, como `Alpendre OS`, faz a
instalação parar com erro. Por isso o Alpendre publica o `distinst` com uma mudança pequena
(`alpendre.patch`), **só no motor**: as telas e o visual do instalador são os do Pop, sem mudança.

O que o `alpendre.patch` muda, só quando o sistema é o Alpendre OS:

- **Boot**: o mesmo do Pop: systemd-boot (`bootctl install`) e kernelstub, que copia o kernel
  para a partição EFI e grava as opções ("quiet splash", para a tela de boot do Alpendre). A entrada
  na placa-mãe se chama **"Alpendre OS (Pop)"**. Como no Pop, só dá boot com o **Secure Boot
  desligado** (o systemd-boot não é assinado). Trocado do GRUB em 17/12/2026 (alpendre4).
- **Repositório do pendrive**: o Pop usa a ISO como repositório de pacotes (`apt-cdrom`); a do
  Alpendre não tem um (os pacotes de boot já vêm instalados), então ele só é ligado e
  desligado se existir `/cdrom/dists` (sem isso o instalador parava ao procurar um
  `/etc/apt/sources.list` que o Ubuntu 26.04 não tem). Na ISO do Pop o comportamento não muda.
- **Partição de recuperação**: a do Pop não é criada (ela copia o repositório de pacotes da ISO,
  que a do Alpendre não tem).
- **Nome do computador**: o instalador do Pop manda sempre `pop-os`; no Alpendre vira `alpendre`.
- **Teclados**: o instalador do Pop manda um teclado só, e o distinst gravava só ele (no
  `/etc/default/keyboard` e no `xkb_config` do COSMIC, do sistema e do usuário), apagando os dois
  de fábrica do Alpendre. Com ABNT2 ou EUA escolhido, ficam os dois (ABNT2 e EUA internacional), o
  escolhido em primeiro, e Alt+Shift alterna (`grp:alt_shift_toggle`). A tela de login abre no
  primeiro. Outros teclados ficam como escolhidos. Desde 18/12/2026 (alpendre5).
- **Programas opcionais**: no fim, com o sistema já pronto para ligar, instala dentro dele o que foi
  escolhido no instalador (`/run/alpendre-opcionais`), pelo `/usr/lib/alpendre/opcionais`. Um erro ali não
  para a instalação: o programa fica pendente e é lembrado no primeiro login. Desde 23/12/2026 (alpendre6).

Versão: a do Pop + `+alpendre<N>` (ex.: `0.3.2~1795462566~26.04~19fa0d4+alpendre1`), maior que a do Pop,
então o apt sempre escolhe a do Alpendre. Fonte e commit: `fonte.env`.

Gerar o .deb (num Ubuntu 26.04, ou no container do `builder/`):
`scripts/empacotar-distinst.sh <pasta-de-saída>`. Publicar: **Actions > Publicar distinst**.

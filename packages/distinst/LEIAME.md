# distinst do Doors

O instalador do Pop!_OS (`pop-installer`) faz a instalação pela biblioteca `libdistinst`. Ela
decide o carregador de boot pelo `NAME` do `/etc/os-release`: `Pop!_OS` ganha systemd-boot (sem
Secure Boot), `Ubuntu` ganha GRUB e shim, e um nome que ela não conhece, como `Doors OS`, faz a
instalação parar com erro. Por isso o Doors publica o `distinst` com uma mudança pequena
(`doors.patch`), **só no motor**: as telas e o visual do instalador são os do Pop, sem mudança.

O que o `doors.patch` muda, só quando o sistema é o Doors OS:

- **Pacotes de boot**: os do Ubuntu (GRUB e shim assinados, mokutil, efibootmgr).
- **Boot**: o mesmo das outras versões do Doors: `grub-install --bootloader-id=doors
  --uefi-secure-boot`, `/boot/grub/grub.cfg`, cópia de reserva em `EFI/BOOT` pelo
  `/usr/lib/doors/efi-reserva` e a entrada **"Doors OS (Pop)"** na placa-mãe. Funciona com o
  Secure Boot ligado ou desligado.
- **Repositório do pendrive**: o Pop usa a ISO como repositório de pacotes (`apt-cdrom`); a do
  Doors não tem um (os pacotes de boot já vêm instalados), então ele só é ligado e
  desligado se existir `/cdrom/dists` (sem isso o instalador parava ao procurar um
  `/etc/apt/sources.list` que o Ubuntu 26.04 não tem). Na ISO do Pop o comportamento não muda.
- **Partição de recuperação**: a do Pop não é criada (ela copia o repositório de pacotes da ISO,
  que a do Doors não tem, e só daria boot pelo systemd-boot do Pop).
- **Nome do computador**: o instalador do Pop manda sempre `pop-os`; no Doors vira `doors`.

Versão: a do Pop + `+doors<N>` (ex.: `0.3.2~1795462566~26.04~19fa0d4+doors1`), maior que a do Pop,
então o apt sempre escolhe a do Doors. Fonte e commit: `fonte.env`.

Gerar o .deb (num Ubuntu 26.04, ou no container do `builder/`):
`scripts/empacotar-distinst.sh <pasta-de-saída>`. Publicar: **Actions > Publicar distinst**.

Doors OS - Base Pop!_OS: a versão COSMIC do Doors (decidida em 13/12/2026), ao lado do Doors base Ubuntu e do Doors base Debian (ambos KDE).

Regras de trabalho
- Responder sempre em português, uma resposta por vez.
- Testes em VM só depois de juntar um lote razoável de alterações.
- Toda correção feita aqui vale também para o doors-os-ubuntu e o doors-os-debian (e vice-versa), no mesmo trabalho: o que for comum vai para o doors-componentes; o que for da distribuição, nas três, respeitando as diferenças de base (veja CLAUDE.md).

Base
- Pop!_OS 26.04 = Ubuntu 26.04 LTS (resolute) + o repositório da System76 (apt.pop-os.org/release). O COSMIC só existe nesse repositório (nem o Ubuntu nem o Debian o têm, conferido em 13/12/2026), e ele só é publicado para o 26.04: por isso a base é o 26.04 e não o 26.10 do Doors Ubuntu.
- Não é uma ISO do Pop remontada: é montada do zero como o Doors Ubuntu (debootstrap + pacotes), com o repositório do Pop. Nada da marca do Pop (pop-de-cosmic, pop-default-settings, papéis de parede, tema do Plymouth). O pop-default-settings fica bloqueado (/etc/apt/preferences.d/doors-sem-pop-default-settings.pref): ele desvia o os-release e o /etc/issue como o doors-release, e os dois brigariam pelo nome.
- Kernel do Ubuntu (linux-generic, assinado pela Canonical), não o do Pop (que publica até um linux-generic próprio, bloqueado em /etc/apt/preferences.d/doors-kernel-ubuntu.pref): com o Secure Boot ligado o kernel do Pop não dá boot. Mantido o Secure Boot (13/12/2026) para instalar em qualquer computador sem mexer na BIOS; se um dia valer mais o kernel mais novo do Pop, é tirar esse bloqueio e fazer o distinst do Doors seguir o caminho do Pop (systemd-boot).
- O repositório do Pop é assinado por uma chave com ligação SHA1: o apt do Ubuntu 26.04 confere com o gpgv e aceita; o do Debian (sqv) recusa desde 01/02/2026. Se o Ubuntu trocar para o sqv, o repositório do Pop para de atualizar até a System76 renovar a chave. A chave nas máquinas é a do pacote pop-keyring (do Pop, dependência do doors-release); a cópia em config/chaves só serve para o primeiro apt update da montagem.
- Versão: número do Ubuntu + codinome de tipos de porta (26.04 Arco). Em desenvolvimento: "26.04 Arco dev N" (pacotes 26.04~devN).
- os-release: NAME="Doors OS" (o instalador reconhece o Doors por ele), ID=pop e ID_LIKE="ubuntu debian" para as ferramentas do Pop.
- Repositórios: doors-os-pop (este), doors-os-ubuntu, doors-os-debian, doors-componentes e doors-os-apt (suíte pop-resolute: comum + o deste).

Sistema
- COSMIC do Pop, pacote por pacote (sem o pop-de-cosmic). O tiling, o espaçamento entre as janelas e os cantos arredondados já vêm no COSMIC: nada dos doors-kwin-* nem do script de espaço entre janelas do KDE.
- Tela de login: cosmic-greeter. Energia: system76-power.
- Papel de parede padrão: "Ilha flutuante no espaço sideral" (DoorsIlhaflutuante, do doors-papeis-de-parede), nos padrões do cosmic-bg desviados por dpkg-divert. Sem os papéis de parede do COSMIC e do Pop (cosmic-wallpapers, pop-wallpapers).
- O resto como no Doors Ubuntu: sem Snap, Flatpak + Flathub, Chrome e Firefox em .deb, Sublime, VLC, codecs, BTRFS + Timeshift, zram, firewall, ABNT2 + EUA internacional, impressoras, Corporativo, Digitação.

Instalador (o do Pop)
- O instalador do Pop (pop-installer), sem mudar telas nem visual; só o nome no menu ("Instalar o Doors OS"). A sessão ao vivo é a do Pop 26.04: dracut (dmsquash-live) e o pop-installer-dracut, que cria o usuário ao vivo e abre o instalador.
- Motor (distinst) do Doors, publicado no APT do Doors com versão "+doorsN" (packages/distinst): o do Pop instala systemd-boot (sem Secure Boot) para o Pop e para em erro com um nome que não conhece. O do Doors instala, para o Doors OS, o mesmo boot das outras versões: GRUB e shim assinados em EFI/doors (funciona com e sem Secure Boot), cópia de reserva em EFI/BOOT e a entrada "Doors OS (Pop)" na placa-mãe. Não usa a ISO como repositório de pacotes (a do Doors não tem um) e troca o nome de fábrica do computador de "pop-os" para "doors".
- Sem a tela de opcionais do Calamares: Digitação e Corporativo vêm instalados; o resto pelo "Programas opcionais" depois de instalar.
- Menu do GRUB com o tema do Doors (doors-grub-tema), como nas outras versões.

A fazer
- Tema do Doors para o COSMIC (cores e destaque), se quiser algo além do visual do Pop.
- Janelas do "Programas opcionais" e do Corporativo ainda são as do KDE (kdialog): trocar por janelas do COSMIC/GTK.
- Nome do hotspot = nome do computador (no KDE é pelo plasma-nm) e ícones na área de trabalho no primeiro login.
- Acesso remoto: o xrdp do Doors abre o Plasma X11; no COSMIC (só Wayland) ainda não há equivalente.
- Logo do instalador: o do Pop é escolhido pelo NAME; para o Doors ele mostra a arte genérica do instalador (robô), não a do Doors (visto na 26.04 dev 2).
- Instalador: a lista de idiomas começa em English e mostra quadrados nos nomes em chinês/japonês/coreano (faltam as fontes CJK, fonts-noto-cjk, ~60 MB).
- Tema GTK3 é o Yaru (do Ubuntu) nos apps GTK3, como o instalador; o Pop usa o Pop (pop-gtk-theme).

Doors OS - Base Pop!_OS: a versão COSMIC do Doors (decidida em 13/12/2026), ao lado do Doors base Ubuntu e do Doors base Debian (ambos KDE).

Regras de trabalho
- Responder sempre em português, uma resposta por vez.
- Testes em VM só depois de juntar um lote razoável de alterações.
- Toda correção feita aqui vale também para o doors-os-ubuntu e o doors-os-debian (e vice-versa), no mesmo trabalho: o que for comum vai para o doors-componentes; o que for da distribuição, nas três, respeitando as diferenças de base (veja CLAUDE.md).

Base
- Pop!_OS 26.04 = Ubuntu 26.04 LTS (resolute) + o repositório da System76 (apt.pop-os.org/release). O COSMIC só existe nesse repositório (nem o Ubuntu nem o Debian o têm, conferido em 13/12/2026), e ele só é publicado para o 26.04: por isso a base é o 26.04 e não o 26.10 do Doors Ubuntu.
- Não é uma ISO do Pop remontada: é montada do zero como o Doors Ubuntu (debootstrap + pacotes), com o repositório do Pop. Nada da marca do Pop (pop-de-cosmic, pop-default-settings, papéis de parede, tema do Plymouth). O pop-default-settings fica bloqueado (/etc/apt/preferences.d/doors-sem-pop-default-settings.pref): ele desvia o os-release e o /etc/issue como o doors-release, e os dois brigariam pelo nome.
- Kernel do Ubuntu (linux-generic, assinado pela Canonical), não o do Pop (que publica até um linux-generic próprio, bloqueado em /etc/apt/preferences.d/doors-kernel-ubuntu.pref): com o Secure Boot ligado o kernel do Pop não dá boot. Em 13/12/2026 ficou o Secure Boot (GRUB e shim); em 17/12/2026 o Fernando trocou para o systemd-boot do Pop, que não é assinado: o sistema instalado só dá boot com o Secure Boot desligado, não aparece o Windows de outro disco no menu e não há BIOS antiga. O kernel continua o do Ubuntu; agora daria para usar o do Pop, tirando esse bloqueio.
- O repositório do Pop é assinado por uma chave com ligação SHA1: o apt do Ubuntu 26.04 confere com o gpgv e aceita; o do Debian (sqv) recusa desde 01/02/2026. Se o Ubuntu trocar para o sqv, o repositório do Pop para de atualizar até a System76 renovar a chave. A chave nas máquinas é a do pacote pop-keyring (do Pop, dependência do doors-release); a cópia em config/chaves só serve para o primeiro apt update da montagem.
- Versão: número do Ubuntu + codinome de tipos de porta (26.04 Arco). Em desenvolvimento: "26.04 Arco dev N" (pacotes 26.04~devN).
- os-release: NAME="Doors OS" (o instalador reconhece o Doors por ele), ID=pop e ID_LIKE="ubuntu debian" para as ferramentas do Pop.
- Repositórios: doors-os-pop (este), doors-os-ubuntu, doors-os-debian, doors-componentes e doors-os-apt (suíte pop-resolute: comum + o deste).

Sistema
- COSMIC do Pop, pacote por pacote (sem o pop-de-cosmic). O tiling, o espaçamento entre as janelas e os cantos arredondados já vêm no COSMIC: nada dos doors-kwin-* nem do script de espaço entre janelas do KDE.
- Tela de login: cosmic-greeter. Energia: system76-power.
- Papel de parede padrão: "Ilha flutuante no espaço sideral" (DoorsIlhaflutuante, do doors-papeis-de-parede), nos padrões do cosmic-bg desviados por dpkg-divert. Sem os papéis de parede do COSMIC e do Pop (cosmic-wallpapers, pop-wallpapers).
- Aparência (17/12/2026, pedido do Fernando): só dois temas em Área de trabalho > Aparência, "Doors Escuro" (fundo #0f1b2d) e "Doors Claro" (fundo #f0f4f8), os dois com o destaque azul do Doors (#2f86cf); o escuro é o padrão. Ficam em /usr/local/share/cosmic (gerados por branding/tema-cosmic), que as Configurações leem antes dos temas do Pop (cosmic-theme-bundles, que o cosmic-settings exige e por isso continua instalado). O menu das Configurações é o do Pop.
- Programas GTK3 e GTK4 (17/12/2026): com as cores do tema do COSMIC (Doors Claro e Doors Escuro), pelo "Aplicar este tema aos aplicativos GNOME" da Aparência, que já vem ligado (com.system76.CosmicTk/v1/apply_theme_global em /usr/local/share/cosmic). O COSMIC usa o adw-gtk3 e acompanha o modo claro/escuro. Não é o pop-gtk-theme: o "Pop-dark" que o cosmic-session pede vem com o pop-default-settings, bloqueado, e não tem as cores do Doors.
- Plano de fundo: só os papéis de parede do Doors (atalhos em /usr/share/backgrounds/doors); os do Pop saem (path-exclude no dpkg).
- Dock: Chrome no lugar do Firefox e sem o botão Áreas de trabalho (padrões do COSMIC desviados por dpkg-divert, hook 0730).
- O resto como no Doors Ubuntu: sem Snap, Flatpak + Flathub, Chrome e Firefox em .deb, Sublime, VLC, codecs, BTRFS + Timeshift, zram, firewall, ABNT2 + EUA internacional, impressoras, Corporativo, Digitação.

Instalador (o do Pop)
- O instalador do Pop (pop-installer), com as mesmas telas e textos; o nome no menu é "Instalar o Doors OS". Desde 17/12/2026 tem as cores e os desenhos do Doors (pacote doors-instalador-visual, montado na ISO e só no pendrive): azul-noite com o azul da porta no lugar das cores do Pop, desenhos com a porta em cada passo no lugar dos robôs e foguetes, e o rosto do Doors como foto padrão da conta. Vem de um gtk.css do root (o instalador roda como root), sem recompilar o instalador. A sessão ao vivo é a do Pop 26.04: dracut (dmsquash-live) e o pop-installer-dracut, que cria o usuário ao vivo e abre o instalador.
- Motor (distinst) do Doors, publicado no APT do Doors com versão "+doorsN" (packages/distinst): o do Pop instala systemd-boot (sem Secure Boot) para o Pop e para em erro com um nome que não conhece. O do Doors instala, para o Doors OS, o mesmo boot do Pop (systemd-boot e kernelstub, com "quiet splash" para a tela de boot do Doors; desde 17/12/2026, antes era GRUB e shim) e a entrada "Doors OS (Pop)" na placa-mãe. O pendrive continua abrindo pelo shim e GRUB assinados (com ou sem Secure Boot); eles saem na instalação. Não usa a ISO como repositório de pacotes (a do Doors não tem um) e troca o nome de fábrica do computador de "pop-os" para "doors".
- Instalador recompilado pelo Doors (packages/pop-installer, "+doorsN" no APT do Doors, Actions > Publicar instalador): português do Brasil primeiro na lista de idiomas, já com o Brasil escolhido (e o teclado brasileiro em seguida), e tradução completa para o português do Brasil (a do Pop deixava metade das telas em inglês). Desde 17/12/2026 o instalador usa a tradução do idioma com o país (LANGUAGE=pt_BR:pt): o do Pop usava só o idioma (pt, a tradução de Portugal, incompleta), e a dev5 mostrava a tela de tipo de instalação em inglês.
- Sem a tela de opcionais do Calamares: Digitação e Corporativo vêm instalados; o resto pelo "Programas opcionais" depois de instalar.
- Janelas do "Programas opcionais", do Corporativo (Entrar no domínio, Pasta do scanner) e do "Patrimônio do computador": as do zenity (GTK, com o tema do COSMIC) desde 17/12/2026, no lugar das do KDE (kdialog). Os mesmos scripts usam o kdialog quando a sessão é o KDE Plasma (Ubuntu e Debian).
- Etiqueta no papel de parede (doors-etiqueta): no COSMIC quem mostra é o conky (Wayland), que não vem no sistema; entra pelo "Programas opcionais" > "Etiqueta no papel de parede" (17/12/2026). O doors-etiqueta continua instalado (Patrimônio do computador e número de série).
- Conexão a outros computadores (17/12/2026): Remmina (RDP, VNC e SSH, do repositório do Ubuntu) e Thincast (o RDP mais completo, Flatpak do Flathub) nos "Programas opcionais". No Doors Ubuntu e Debian também na tela "Opcionais" do Calamares.
- Menu de boot: o do systemd-boot, escondido como no Pop (aparece segurando a barra de espaço no boot). Sem o doors-grub-tema.

A fazer
- Nome do hotspot = nome do computador (no KDE é pelo plasma-nm) e ícones na área de trabalho no primeiro login.
- Acesso remoto: o xrdp do Doors abre o Plasma X11; no COSMIC (só Wayland) ainda não há equivalente.

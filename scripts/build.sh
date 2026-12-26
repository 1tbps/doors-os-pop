#!/usr/bin/env bash
# Gera a ISO do Alpendre OS base Pop!_OS (Ubuntu 26.04 + repositório do Pop). Roda DENTRO do container de build
# (scripts/builder.sh no Mac, ou o GitHub Actions). Só UEFI. O sistema instalado usa systemd-boot (como o
# Pop), então dá boot só com o Secure Boot desligado; o pendrive (GRUB e shim) abre com ele ligado ou não.
#
#   scripts/build.sh [edição]   edição = uma pasta de config/edicoes (padrão: cosmic)
#
# O que é comum a todas as edições fica em config/pacotes, config/includes e config/hooks;
# o de cada área de trabalho, em config/edicoes/<edição> (pacotes.list, alpendre.list,
# alpendre-se-houver.list, includes/ e hooks/, todos opcionais, e edicao.env).
#
#   /alpendre/repo   este repositório
#   /alpendre/build  pasta de trabalho (apagada a cada build)
#   /alpendre/isos   onde a ISO fica pronta
set -euo pipefail
R=${ALPENDRE_REPO:-/alpendre/repo}; . "$R/config/alpendre.env"
EDICAO=${1:-${ALPENDRE_EDICAO:-cosmic}}; E=$R/config/edicoes/$EDICAO
[ -f "$E/edicao.env" ] || { echo "edição desconhecida: $EDICAO (veja config/edicoes)" >&2; exit 1; }
. "$E/edicao.env"
W=${ALPENDRE_WORK:-/alpendre/build}; CH=$W/chroot; IMG=$W/iso; OUT=${ALPENDRE_OUT:-/alpendre/isos}
NOME="alpendre-os-${ALPENDRE_VERSION//\~/-}-$EDICAO-amd64"
BASE=${ALPENDRE_VERSION%%~*}; DEV=""
case "$ALPENDRE_VERSION" in *~dev*) DEV=" dev ${ALPENDRE_VERSION##*~dev}" ;; esac
NOME_BONITO="Alpendre OS $BASE $ALPENDRE_CODENAME$DEV"        # ex.: Alpendre OS 26.04 Arco dev 1
ROTULO="Alpendre OS $BASE $ALPENDRE_CODENAME"
# rótulo do volume da ISO: o dracut acha o pendrive por ele (root=live:CDLABEL=...), então sem
# espaços nem pontos
CDLABEL="ALPENDRE_OS_${BASE//./}"

etapa() { echo; echo "=== $(date +%H:%M:%S) $* ==="; }
no_chroot() { chroot "$CH" /usr/bin/env DEBIAN_FRONTEND=noninteractive LANG=C.UTF-8 "$@"; }
lista() { for f in "$@"; do [ -f "$f" ] && { grep -hv '^\s*\(#\|$\)' "$f" || true; }; done; true; }   # arquivos que não existem são pulados
desmontar() { for m in dev/pts dev proc sys run; do umount -l "$CH/$m" 2>/dev/null || true; done; }

etapa "1. Sistema base (Ubuntu $UBUNTU_VERSION, $UBUNTU_SUITE)"
desmontar
mkdir -p "$W"; find "$W" -mindepth 1 -maxdepth 1 -exec rm -rf {} +   # $W pode ser um volume montado
mkdir -p "$CH" "$IMG" "$OUT"
# Dentro do Docker o debootstrap troca o /proc do sistema novo por um atalho para o /proc de
# fora, que vira um laço dentro do chroot e derruba o rust-coreutils do Ubuntu.
# O container roda privilegiado e consegue montar /proc de verdade, então desligamos a detecção.
rm -f /.dockerenv
script=/usr/share/debootstrap/scripts/$UBUNTU_SUITE
[ -e "$script" ] || script=/usr/share/debootstrap/scripts/gutsy   # codinome novo que o debootstrap ainda não conhece
debootstrap --arch=amd64 --variant=minbase --components=main,restricted,universe,multiverse \
  "$UBUNTU_SUITE" "$CH" "$UBUNTU_MIRROR" "$script" \
  || { echo "--- debootstrap.log ---"; tail -60 "$CH/debootstrap/debootstrap.log"; exit 1; }
cat > "$CH/etc/apt/sources.list.d/ubuntu.sources" <<S
Types: deb
URIs: $UBUNTU_MIRROR
Suites: $UBUNTU_SUITE $UBUNTU_SUITE-updates $UBUNTU_SUITE-backports
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg

Types: deb
URIs: http://security.ubuntu.com/ubuntu
Suites: $UBUNTU_SUITE-security
Components: main restricted universe multiverse
Signed-By: /usr/share/keyrings/ubuntu-archive-keyring.gpg
S
# sources.list só com um aviso (os repositórios ficam no sources.list.d): o instalador do Pop
# (distinst) abre esse arquivo no fim da instalação e para com erro se ele não existir
echo "# Os repositórios do Alpendre OS ficam em /etc/apt/sources.list.d/" > "$CH/etc/apt/sources.list"
mount --bind /dev "$CH/dev"; mount --bind /dev/pts "$CH/dev/pts"
mount -t proc proc "$CH/proc"; mount -t sysfs sys "$CH/sys"; mount -t tmpfs tmpfs "$CH/run"
trap desmontar EXIT
cp /etc/resolv.conf "$CH/etc/resolv.conf" 2>/dev/null || echo "nameserver 1.1.1.1" > "$CH/etc/resolv.conf"
# nenhum serviço sobe dentro do chroot durante o build
printf '#!/bin/sh\nexit 101\n' > "$CH/usr/sbin/policy-rc.d"; chmod +x "$CH/usr/sbin/policy-rc.d"
echo "alpendre" > "$CH/etc/hostname"

etapa "2. Repositórios do Pop!_OS e extras (Sublime, Chrome, Firefox) e bloqueio do Snap"
cp -r --preserve=mode,timestamps,links "$R/config/includes/etc/apt/." "$CH/etc/apt/"
mkdir -p "$CH/etc/apt/keyrings" "$CH/usr/share/keyrings"
# Cada chave só entra se for a esperada (impressões digitais conferidas em 2026-12-13); se o
# fornecedor trocar a chave, a montagem para aqui e a impressão nova é conferida à mão.
chave() {  # chave URL DESTINO IMPRESSAO-DIGITAL...
  local t; t=$(mktemp); wget -qO "$t" "$1"
  local tem; tem=$(gpg --show-keys --with-colons "$t" | awk -F: '/^pub/ { p = 1 } /^fpr/ && p { print $10; p = 0 }' | sort | tr '\n' ' ')
  local quer; quer=$(printf '%s\n' "${@:3}" | sort | tr '\n' ' ')
  [ "$tem" = "$quer" ] || { echo "ERRO: chave de $1 não confere: veio [$tem], esperado [$quer]" >&2; exit 1; }
  case "$2" in *.gpg) gpg --dearmor < "$t" > "$t.gpg"; mv "$t.gpg" "$t" ;; esac
  install -m 644 "$t" "$2"; rm -f "$t"
}
chave https://download.sublimetext.com/sublimehq-pub.gpg "$CH/etc/apt/keyrings/sublimehq-pub.asc" \
  1EDDE2CDFC025D17F6DA9EC0ADAE6AD28A8F901A 1B64279675A4299DCFC70858CA464A9A222D23D0 EBC733B78AAB352DC773BF857FE2FA12CF6E38F2
chave https://dl.google.com/linux/linux_signing_key.pub "$CH/usr/share/keyrings/google-chrome.gpg" \
  EB4C1BFD4F042F6DDDCCEC917721F63BD38B4796
chave https://packages.mozilla.org/apt/repo-signing-key.gpg "$CH/usr/share/keyrings/packages.mozilla.org.asc" \
  35BAA0B33E9EB396F59CA838C0BA5CE6DC6315A3
# Repositório do Pop!_OS (COSMIC, instalador, drivers): a chave só para o primeiro apt update
# (conferida em 13/12/2026). Depois o pacote pop-keyring, do próprio Pop, assume o mesmo arquivo
# e o mantém atualizado; por isso o alpendre-release não leva a chave, só depende do pop-keyring
install -m 644 "$R/config/chaves/pop-archive-keyring.gpg" "$CH/usr/share/keyrings/"
# configuração do kernelstub antes dos pacotes, com o modo ao vivo ligado (como na ISO do Pop): sem
# ela, o kernelstub roda na instalação do kernel dentro do chroot e para a montagem. O instalador
# desliga o modo ao vivo no sistema instalado.
mkdir -p "$CH/etc/kernelstub"; cp "$R/config/includes/etc/kernelstub/configuration" "$CH/etc/kernelstub/"
tem=$(gpg --show-keys --with-colons "$CH/usr/share/keyrings/pop-archive-keyring.gpg" | awk -F: '/^fpr/ { print $10; exit }')
[ "$tem" = 63C46DF0140D738961429F4E204DD8AEC33A7AFF ] || { echo "ERRO: chave do Pop não confere: $tem" >&2; exit 1; }
sed -e "s|@POP_APT_URL@|$POP_APT_URL|" -e "s|@UBUNTU_SUITE@|$UBUNTU_SUITE|" \
  "$R/packages/alpendre-release/raiz/etc/apt/sources.list.d/pop-os-release.sources" > "$CH/etc/apt/sources.list.d/pop-os-release.sources"

etapa "3. Pacotes"
no_chroot apt-get update
no_chroot apt-get install -y ca-certificates
no_chroot apt-get update   # de novo: os repositórios HTTPS (Sublime, Chrome, Firefox) só leem com os certificados instalados
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold $(lista "$R"/config/pacotes/base.list "$E"/pacotes.list "$R"/config/pacotes/apps.list "$R"/config/pacotes/corporativo.list)
for p in $(lista "$R/config/pacotes/remover.list"); do
  no_chroot dpkg -s "$p" >/dev/null 2>&1 && no_chroot apt-get purge -y "$p" || true
done
no_chroot apt-get autoremove -y --purge
# o Chrome cria o próprio arquivo de repositório; fica só o nosso
rm -f "$CH/etc/apt/sources.list.d/google-chrome.list"
# Identificação do Alpendre OS (os-release, issue) e repositório de atualizações (chave + alpendre.sources).
# Com ele instalado, os componentes do Alpendre vêm do APT do Alpendre, como nas máquinas instaladas.
deb=$("$R/scripts/empacotar-release.sh" "$CH/tmp/alpendre-debs")
no_chroot dpkg -i "/tmp/alpendre-debs/$(basename "$deb")"
# pacote vazio no lugar do pop-default-settings, que é bloqueado mas o apt trata como essencial: sem
# ele o "apt full-upgrade" para com erro (packages/pop-default-settings)
deb=$("$R/scripts/empacotar-raiz.sh" pop-default-settings "$CH/tmp/alpendre-debs" 9999+alpendre1)
no_chroot dpkg -i "/tmp/alpendre-debs/$(basename "$deb")"
no_chroot apt-get update
# Componentes do Alpendre (repositório alpendre-componentes: Digitação, etiqueta, tema, papéis de parede...).
# Digitação e Corporativo vêm instalados; o instalador remove se a pessoa desmarcar nos Opcionais.
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold $(lista "$R/config/pacotes/alpendre.list" "$E/alpendre.list")
# Componentes da edição que podem ainda não estar publicados para esta versão (na KDE, os
# alpendre-kwin-*, que dependem da versão exata do KWin): sem eles a ISO sai, com aviso no log.
# Para tê-los: Actions > Publicar componentes no alpendre-componentes, e monte de novo.
for p in $(lista "$E/alpendre-se-houver.list"); do
  no_chroot apt-get install -y --no-install-recommends "$p" \
    || echo "AVISO: $p não está publicado para esta versão (ISO sai sem ele)" >&2
done
# Para testar componentes ainda não publicados: ALPENDRE_DEBS_EXTRA=<pasta com .deb gerados pelo
# scripts/empacotar.sh do alpendre-componentes>. Entram por cima dos do APT.
if [ -n "${ALPENDRE_DEBS_EXTRA:-}" ]; then
  mkdir -p "$CH/tmp/alpendre-extra"; cp "$ALPENDRE_DEBS_EXTRA"/*.deb "$CH/tmp/alpendre-extra/"
  no_chroot sh -c 'apt-get install -y --allow-downgrades /tmp/alpendre-extra/*.deb'
fi
# Cópia do Alpendre Digitação e do Corporativo: quem desmarcar na instalação consegue
# instalar depois pelo "Programas opcionais", mesmo sem internet.
mkdir -p "$CH/var/lib/alpendre/pacotes"
no_chroot sh -c 'cd /var/lib/alpendre/pacotes && apt-get download alpendre-digitacao alpendre-corporativo'
for p in alpendre-digitacao alpendre-corporativo; do   # a versão de teste, se houver, no lugar da do APT
  if ls "$CH"/tmp/alpendre-extra/"$p"_*.deb >/dev/null 2>&1; then
    rm -f "$CH"/var/lib/alpendre/pacotes/"$p"_*.deb; cp "$CH"/tmp/alpendre-extra/"$p"_*.deb "$CH/var/lib/alpendre/pacotes/"
  fi
done
rm -rf "$CH/tmp/alpendre-debs" "$CH/tmp/alpendre-extra"

# Sessão ao vivo com o instalador do Pop. O que entra só aqui sai do sistema instalado: o
# instalador remove o que estiver no filesystem.manifest-remove. O distinst é o do Alpendre
# (APT do Alpendre, versão +alpendre: systemd-boot como no Pop; ver packages/distinst).
no_chroot dpkg-query -W --showformat='${Package}\n' | sort > "$W/sistema.lista"
# x11-xserver-utils: o io.elementary.installer.wrapper chama o xhost para o instalador (root, pelo
# pkexec) abrir a janela; sem ele, "cannot open display" e o atalho não abre nada
no_chroot apt-get install -y --no-install-recommends -o Dpkg::Options::=--force-confdef -o Dpkg::Options::=--force-confold \
  distinst pop-installer pop-installer-dracut gparted expect dmsetup x11-xserver-utils
# shim-signed, grub-efi-amd64-signed, grub2-common e alpendre-grub-tema: só os arquivos .efi, a fonte e o
# tema do GRUB do boot do pendrive (etapa 8); o sistema instalado usa o systemd-boot. Baixados e desempacotados fora do
# sistema, sem instalar: instalados, entravam no manifest-remove, e o shim-signed é pacote protegido
# no Ubuntu; o apt-get purge do instalador recusa removê-lo ("pacotes essenciais ... sem
# --allow-remove-essential") e a instalação parava no fim com "error removing packages" (dev5).
rm -rf "$CH/tmp/alpendre-efi" "$W/efi-assinados"; mkdir -p "$CH/tmp/alpendre-efi" "$W/efi-assinados"
no_chroot sh -c 'cd /tmp/alpendre-efi && apt-get download shim-signed grub-efi-amd64-signed grub2-common alpendre-grub-tema'
for deb in "$CH"/tmp/alpendre-efi/*.deb; do dpkg-deb -x "$deb" "$W/efi-assinados"; done
rm -rf "$CH/tmp/alpendre-efi"
# Cores e desenhos do Alpendre no instalador (packages/alpendre-instalador-visual): montado aqui, como o
# alpendre-release, e só no pendrive (entra no manifest-remove junto com o instalador)
deb=$("$R/scripts/empacotar-raiz.sh" alpendre-instalador-visual "$CH/tmp/alpendre-debs" "$ALPENDRE_VERSION")
no_chroot dpkg -i "/tmp/alpendre-debs/$(basename "$deb")"
rm -rf "$CH/tmp/alpendre-debs"
# (sem "| grep -q": com o pipefail, o grep sai cedo, o dpkg-query morre de SIGPIPE e o teste falha)
VER_DISTINST=$(no_chroot dpkg-query -W --showformat='${Version}' libdistinst)
case "$VER_DISTINST" in
  *+alpendre*) echo "distinst do Alpendre: $VER_DISTINST" ;;
  *) echo "ERRO: o distinst instalado ($VER_DISTINST) não é o do Alpendre (publique: Actions > Publicar distinst)" >&2; exit 1 ;;
esac
# o distinst tem de ser o da revisão de packages/distinst/fonte.env (ou mais nova): uma antiga
# instalaria outro carregador de boot (até o alpendre3, GRUB, que não está mais na ISO)
. "$R/packages/distinst/fonte.env"
no_chroot dpkg --compare-versions "$VER_DISTINST" ge "$VERSAO_POP+alpendre$ALPENDRE_REV" \
  || { echo "ERRO: o distinst publicado ($VER_DISTINST) é anterior ao +alpendre$ALPENDRE_REV (publique: Actions > Publicar distinst)" >&2; exit 1; }
# instalador do Alpendre (packages/pop-installer: português do Brasil primeiro e tradução completa);
# sem ele a ISO sai com o do Pop (lista de idiomas em inglês), com aviso
VER_INSTALADOR=$(no_chroot dpkg-query -W --showformat='${Version}' pop-installer)
case "$VER_INSTALADOR" in
  *+alpendre*) echo "instalador do Alpendre: $VER_INSTALADOR" ;;
  *) echo "AVISO: o instalador ($VER_INSTALADOR) é o do Pop, não o do Alpendre (publique: Actions > Publicar instalador)" >&2 ;;
esac
# tela de login do Alpendre (packages/cosmic-greeter: fundo de reserva do Alpendre e "Senha:"); sem ela a
# ISO sai com a do Pop (fundo do Pop no primeiro boot, "Password:"), com aviso
VER_GREETER=$(no_chroot dpkg-query -W --showformat='${Version}' cosmic-greeter 2>/dev/null || true)
case "$VER_GREETER" in
  *+alpendre*) echo "cosmic-greeter do Alpendre: $VER_GREETER" ;;
  "") ;;   # edição sem o COSMIC
  *) echo "AVISO: o cosmic-greeter ($VER_GREETER) é o do Pop, não o do Alpendre (publique: Actions > Publicar cosmic-greeter)" >&2 ;;
esac
no_chroot dpkg-query -W --showformat='${Package}\n' | sort > "$W/ao-vivo.lista"
comm -13 "$W/sistema.lista" "$W/ao-vivo.lista" > "$W/manifest-remove"

etapa "4. Arquivos do Alpendre (depois dos pacotes, para valerem os nossos)"
cp -r --preserve=mode,timestamps,links "$R/config/includes/." "$CH/"   # sem copiar o dono: tudo fica do root
[ -d "$E/includes" ] && cp -r --preserve=mode,timestamps,links "$E/includes/." "$CH/"   # os da edição por cima

# garantia: nada do sistema pode ficar com outro dono (o sudo se recusa a funcionar)
chown root:root "$CH" "$CH/etc" "$CH/usr" "$CH/usr/bin" "$CH/usr/lib" "$CH/usr/share" "$CH/etc/xdg"

etapa "5. Hooks"
for h in "$R"/config/hooks/*.chroot "$E"/hooks/*.chroot; do   # comuns, depois os da edição
  [ -f "$h" ] || continue
  echo "-- $(basename "$h")"; cp "$h" "$CH/tmp/hook"; no_chroot sh -e /tmp/hook; rm -f "$CH/tmp/hook"
done

etapa "6. Identificação do sistema"
# Fica no pacote alpendre-release (etapa 3): ele desvia o os-release e o issue do base-files,
# então as atualizações do Ubuntu não devolvem o nome "Ubuntu". O instalador do Pop (distinst
# do Alpendre) reconhece o sistema pelo NAME="Alpendre OS".
grep PRETTY_NAME "$CH/usr/lib/os-release"

etapa "7. Limpeza, initramfs e squashfs"
# initramfs genérico (não só para esta máquina) com a sessão ao vivo: dmsquash-live acha e monta
# o squashfs do pendrive; pop-installer cria o usuário ao vivo e abre o instalador (como no Pop)
no_chroot dracut --no-hostonly --regenerate-all --force --add "bash dmsquash-live pop-installer" \
  --filesystem "ext4 isofs squashfs vfat"
no_chroot apt-get clean
rm -f "$CH/usr/sbin/policy-rc.d"
rm -rf "$CH"/tmp/* "$CH"/var/lib/apt/lists/* "$CH"/var/cache/apt/*.bin "$CH"/var/log/*.log
: > "$CH/etc/machine-id"; rm -f "$CH/var/lib/dbus/machine-id"
rm -f "$CH"/etc/ssh/ssh_host_*   # cada computador gera as suas chaves do SSH
ln -sf ../run/systemd/resolve/stub-resolv.conf "$CH/etc/resolv.conf"
desmontar; trap - EXIT
mkdir -p "$IMG/casper" "$IMG/boot/grub" "$IMG/EFI/boot" "$IMG/.disk"
# a pasta continua "casper": é onde o instalador do Pop procura o squashfs e o manifest-remove
cp "$(ls -1 "$CH"/boot/vmlinuz-* | sort -V | tail -1)" "$IMG/casper/vmlinuz"
cp "$(ls -1 "$CH"/boot/initrd.img-* | sort -V | tail -1)" "$IMG/casper/initrd"
chroot "$CH" dpkg-query -W --showformat='${Package} ${Version}\n' > "$IMG/casper/filesystem.manifest"
cp "$W/manifest-remove" "$IMG/casper/filesystem.manifest-remove"
du -sx --block-size=1 "$CH" | cut -f1 > "$IMG/casper/filesystem.size"
mksquashfs "$CH" "$IMG/casper/filesystem.squashfs" -comp zstd -Xcompression-level 19 -noappend -wildcards -e 'proc/*' 'sys/*' 'dev/*' 'run/*' 'tmp/*'

etapa "8. Boot UEFI do pendrive (shim e GRUB assinados pela Microsoft/Canonical; abre com ou sem Secure Boot)"
EA=$W/efi-assinados   # desempacotados na etapa 3, sem instalar
shim=$EA/usr/lib/shim/shimx64.efi.dualsigned; [ -e "$shim" ] || shim=$EA/usr/lib/shim/shimx64.efi.signed.latest
cp "$shim" "$IMG/EFI/boot/bootx64.efi"
cp "$EA/usr/lib/shim/mmx64.efi" "$IMG/EFI/boot/mmx64.efi"
# gcdx64 = GRUB assinado do Ubuntu para CD/pendrive: acha o disco pelo /.disk/info e lê /boot/grub/grub.cfg
cp "$EA/usr/lib/grub/x86_64-efi-signed/gcdx64.efi.signed" "$IMG/EFI/boot/grubx64.efi"
echo "$ROTULO \"${ALPENDRE_CODENAME}\" - amd64 ($(date +%Y%m%d))" > "$IMG/.disk/info"
cp "$EA/usr/share/grub/unicode.pf2" "$IMG/boot/grub/"
# sessão ao vivo pelo dracut, como no Pop 26.04 (o pop-installer-dracut cria o usuário "alpendreos", senha "alpendreos", nome "Alpendre OS", com
# login automático e abre o instalador)
AO_VIVO="root=live:CDLABEL=$CDLABEL rd.live.image rd.live.dir=casper rd.live.squashimg=filesystem.squashfs rd.live.overlay username=alpendreos"
# menu do pendrive com o tema do Alpendre (alpendre-grub-tema), o mesmo do menu do sistema instalado; o
# GRUB assinado já traz o gfxterm, o gfxmenu e os leitores de PNG e JPEG embutidos
mkdir -p "$IMG/boot/grub/themes"
cp -r "$EA/usr/share/grub/themes/alpendre" "$IMG/boot/grub/themes/"
# fundo próprio da edição, se houver, no lugar do Túnel do tema (cosmic: a ilha no espaço, o papel de parede padrão;
# feito como em arte/gerar-grub.py do alpendre-componentes, com o AlpendreIlhaflutuante no FUNDO)
if [ -f "$E/grub-fundo.jpg" ]; then cp "$E/grub-fundo.jpg" "$IMG/boot/grub/themes/alpendre/background.jpg"; fi
cat > "$IMG/boot/grub/grub.cfg" <<G
set timeout=5
set default=0
# vem de dentro do GRUB assinado, por isso vale também com o Secure Boot (sem ela, os acentos viram quadradinhos)
loadfont unicode
set menu_color_normal=white/black
set menu_color_highlight=black/light-gray
if [ -e /boot/grub/themes/alpendre/theme.txt ]; then
  # com o Secure Boot o GRUB recusa as fontes ("prohibited by secure boot policy") e usa a "unicode"
  if [ "\$lockdown" != y ]; then for f in /boot/grub/themes/alpendre/*.pf2; do loadfont \$f; done; fi
  insmod gfxterm
  insmod jpeg
  insmod png
  set gfxmode=1920x1080,auto
  terminal_output gfxterm
  set theme=/boot/grub/themes/alpendre/theme.txt
fi

menuentry "Experimentar ou instalar o $NOME_BONITO" --class alpendre {
  set gfxpayload=keep
  linux  /casper/vmlinuz $AO_VIVO quiet splash ---
  initrd /casper/initrd
}
menuentry "Alpendre OS (modo de segurança gráfico)" --class alpendre {
  linux  /casper/vmlinuz $AO_VIVO nomodeset ---
  initrd /casper/initrd
}
menuentry "Configurações do firmware (UEFI)" --class efi {
  fwsetup
}
G
# imagem FAT da partição EFI do pendrive
truncate -s 10M "$W/efiboot.img"
mkfs.vfat -n ALPENDRE "$W/efiboot.img" >/dev/null
mmd -i "$W/efiboot.img" ::/EFI ::/EFI/boot
mcopy -i "$W/efiboot.img" "$IMG/EFI/boot/bootx64.efi" "$IMG/EFI/boot/mmx64.efi" "$IMG/EFI/boot/grubx64.efi" ::/EFI/boot/

etapa "9. ISO"
xorriso -as mkisofs -r -V "$CDLABEL" -J -joliet-long -l -iso-level 3 \
  -partition_offset 16 \
  -append_partition 2 0xef "$W/efiboot.img" -appended_part_as_gpt \
  -c /boot.catalog \
  -e --interval:appended_partition_2:all:: -no-emul-boot \
  -o "$OUT/$NOME.iso" "$IMG"
(cd "$OUT" && sha256sum "$NOME.iso" > "$NOME.iso.sha256")
ls -lh "$OUT/$NOME.iso"
echo "ISO=$OUT/$NOME.iso"

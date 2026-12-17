#!/usr/bin/env bash
# Gera o .deb do instalador do Pop com as mudanças do Doors (packages/pop-installer).
# Roda num container ubuntu:26.04 como root (o workflow publicar-instalador): usa o repositório do
# Pop (para saber a versão publicada e o commit dela) e o APT do Doors (libdistinst-dev do Doors).
#   scripts/empacotar-pop-installer.sh <pasta-de-saída>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/config/doors.env"; . "$R/packages/pop-installer/fonte.env"
OUT=$(mkdir -p "${1:?pasta de saída}" && cd "$1" && pwd)
export DEBIAN_FRONTEND=noninteractive
# repositórios do Pop e do Doors, com as mesmas chaves da ISO
install -m 644 "$R/config/chaves/pop-archive-keyring.gpg" /usr/share/keyrings/
install -m 644 "$R/packages/doors-release/raiz/usr/share/keyrings/doors-archive-keyring.pgp" /usr/share/keyrings/
printf 'Types: deb\nURIs: %s\nSuites: %s\nComponents: main\nSigned-By: /usr/share/keyrings/pop-archive-keyring.gpg\n' \
  "$POP_APT_URL" "$UBUNTU_SUITE" > /etc/apt/sources.list.d/pop.sources
printf 'Types: deb\nURIs: %s\nSuites: %s\nComponents: main\nSigned-By: /usr/share/keyrings/doors-archive-keyring.pgp\n' \
  "$DOORS_APT_URL" "$DOORS_APT_SUITE" > /etc/apt/sources.list.d/doors.sources
apt-get update -qq
# versão publicada pelo Pop (ex.: 1.0.0~1795000000~26.04~b53ebed): o fim é o commit
VERSAO_POP=$(apt-cache show pop-installer | awk '/^Version:/ { print $2 }' | grep -v '+doors' | sort -V | tail -1)
[ -n "$VERSAO_POP" ] || { echo "ERRO: pop-installer não encontrado no repositório do Pop" >&2; exit 1; }
COMMIT=${VERSAO_POP##*~}
echo "pop-installer do Pop: $VERSAO_POP (commit $COMMIT)"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
git clone -q "$INSTALLER_GIT" "$T/installer"
cd "$T/installer"
git -c advice.detachedHead=false checkout -q "$COMMIT"
git apply --check "$R/packages/pop-installer/doors.patch" \
  || { echo "ERRO: o doors.patch não aplica no commit $COMMIT; ajuste a mudança" >&2; exit 1; }
git apply "$R/packages/pop-installer/doors.patch"
cp "$R/packages/pop-installer/pt_BR.po" po/pt_BR.po
msgfmt -c -o /dev/null po/pt_BR.po
apt-get build-dep -y -qq --no-install-recommends ./
VER="$VERSAO_POP+doors$DOORS_REV"
DEBEMAIL="noreply@doors-os.invalid" DEBFULLNAME="Doors OS Project" \
  dch -b --newversion "$VER" --distribution "$UBUNTU_SUITE" --force-distribution \
  "Doors OS: português do Brasil primeiro e tradução completa (packages/pop-installer)."
dpkg-buildpackage -b -us -uc
cp ../*.deb "$OUT/"
ls -1 "$OUT"/*.deb

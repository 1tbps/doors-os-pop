#!/usr/bin/env bash
# Gera os .deb do distinst do Alpendre (distinst, libdistinst) a partir do código do Pop + alpendre.patch.
# Roda num Ubuntu 26.04 com as dependências de compilação (o workflow publicar-distinst usa um
# container ubuntu:26.04).
#   scripts/empacotar-distinst.sh <pasta-de-saída>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/packages/distinst/fonte.env"
OUT=$(mkdir -p "${1:?pasta de saída}" && cd "$1" && pwd)
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
git clone -q "$DISTINST_GIT" "$T/distinst"
cd "$T/distinst"
git checkout -q "$DISTINST_COMMIT"
git apply --check "$R/packages/distinst/alpendre.patch" \
  || { echo "ERRO: o alpendre.patch não aplica no commit $DISTINST_COMMIT; ajuste a mudança" >&2; exit 1; }
git apply "$R/packages/distinst/alpendre.patch"
# dependências de compilação declaradas pelo próprio distinst (no container, que roda como root)
if [ "$(id -u)" = 0 ]; then
  DEBIAN_FRONTEND=noninteractive apt-get build-dep -y -qq --no-install-recommends ./
fi
VER="$VERSAO_POP+alpendre$ALPENDRE_REV"
# -b: o changelog do distinst no git diz "0.3.2" (o Pop numera na publicação), e o dch acha
# 0.3.2~... menor; a versão certa é a do Pop + "+alpendre", maior que a publicada por eles
DEBEMAIL="noreply@alpendre-os.invalid" DEBFULLNAME="Alpendre OS Project" \
  dch -b --newversion "$VER" --distribution resolute --force-distribution \
  "Alpendre OS: systemd-boot e kernelstub (como no Pop) e nome do computador para o Alpendre OS (packages/distinst/alpendre.patch)."
dpkg-buildpackage -b -us -uc
cp ../*.deb "$OUT/"
ls -1 "$OUT"/*.deb

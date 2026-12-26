#!/usr/bin/env bash
# Gera o .deb da tela de login do COSMIC (cosmic-greeter) com as mudanças do Alpendre
# (packages/cosmic-greeter: fundo de reserva do Alpendre e "Senha:" no campo de senha).
# Roda num container ubuntu:26.04 como root (o workflow publicar-cosmic-greeter): usa o repositório do
# Pop para saber a versão publicada e o commit dela, e baixa as dependências do Rust (cargo vendor).
#   scripts/empacotar-cosmic-greeter.sh <pasta-de-saída>
set -euo pipefail
R=$(cd "$(dirname "$0")/.." && pwd); . "$R/config/alpendre.env"; . "$R/packages/cosmic-greeter/fonte.env"
OUT=$(mkdir -p "${1:?pasta de saída}" && cd "$1" && pwd)
export DEBIAN_FRONTEND=noninteractive
# repositório do Pop, com a mesma chave da ISO
install -m 644 "$R/config/chaves/pop-archive-keyring.gpg" /usr/share/keyrings/
printf 'Types: deb deb-src\nURIs: %s\nSuites: %s\nComponents: main\nSigned-By: /usr/share/keyrings/pop-archive-keyring.gpg\n' \
  "$POP_APT_URL" "$UBUNTU_SUITE" > /etc/apt/sources.list.d/pop.sources
apt-get update -qq
# versão publicada pelo Pop (ex.: 1.12.0~1797273423~26.04~4a3a434): o fim é o commit
VERSAO_POP=$(apt-cache show cosmic-greeter | awk '/^Version:/ { print $2 }' | grep -v '+alpendre' | sort -V | tail -1)
[ -n "$VERSAO_POP" ] || { echo "ERRO: cosmic-greeter não encontrado no repositório do Pop" >&2; exit 1; }
COMMIT=${VERSAO_POP##*~}
echo "cosmic-greeter do Pop: $VERSAO_POP (commit $COMMIT)"
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
# sem o git-lfs: a única imagem guardada no LFS (res/background.png) é trocada pela do Alpendre logo abaixo
GIT_LFS_SKIP_SMUDGE=1 git clone -q "$GREETER_GIT" "$T/greeter"
cd "$T/greeter"
git -c advice.detachedHead=false checkout -q "$COMMIT"
git apply --check "$R/packages/cosmic-greeter/alpendre.patch" \
  || { echo "ERRO: o alpendre.patch não aplica no commit $COMMIT; ajuste a mudança" >&2; exit 1; }
git apply "$R/packages/cosmic-greeter/alpendre.patch"
cp "$R/packages/cosmic-greeter/fundo.png" res/background.png
apt-get build-dep -y -qq --no-install-recommends ./
# dependências do Rust baixadas aqui (vendor.tar); o build do pacote roda sem rede (VENDOR=0)
just vendor
VER="$VERSAO_POP+alpendre$ALPENDRE_REV"
DEBEMAIL="noreply@alpendre-os.invalid" DEBFULLNAME="Alpendre OS Project" \
  dch -b --newversion "$VER" --distribution "$UBUNTU_SUITE" --force-distribution \
  "Alpendre OS: fundo de reserva do Alpendre e pedido de senha traduzido (packages/cosmic-greeter)."
VENDOR=0 dpkg-buildpackage -b -us -uc
cp ../*.deb "$OUT/"
ls -1 "$OUT"/*.deb

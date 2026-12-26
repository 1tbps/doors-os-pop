#!/bin/sh
# Gera os temas Alpendre Escuro e Alpendre Claro do COSMIC em config/edicoes/cosmic/includes/usr/local/share/cosmic.
# Precisa do Rust (cargo). Parte dos temas COSMIC Dark/Light do pacote cosmic-theme-bundles do Pop.
# Rodar de novo só quando mudar as cores (src/main.rs) ou a versão do COSMIC.
set -e
cd "$(dirname "$0")"
REPO=$(cd ../.. && pwd)
TMP=$(mktemp -d); trap 'rm -rf "$TMP"' EXIT
git clone -q --depth 1 https://github.com/pop-os/cosmic-theme-bundles "$TMP/b"
B=$TMP/b/resources/default_schema
cargo build --release -q
DEST=$REPO/config/edicoes/cosmic/includes/usr/local/share
rm -rf "$DEST/cosmic"/com.system76.CosmicTheme* 
"${CARGO_TARGET_DIR:-target}/release/tema-alpendre" "$B/com.system76.CosmicThemeBundle.cosmic-dark.Builder/v2/base" \
  "$B/com.system76.CosmicThemeBundle.cosmic-light.Builder/v2/base" "$DEST" \
  /usr/share/wallpapers/AlpendreIlhaflutuante/contents/images/5120x2880.jpg
find "$DEST" -type d -empty -delete
echo "pronto: $DEST/cosmic"

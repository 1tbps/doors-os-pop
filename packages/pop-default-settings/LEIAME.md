# pop-default-settings (vazio)

O `pop-default-settings` do Pop troca o os-release e o /etc/issue, como o alpendre-release, e o Alpendre o
bloqueia em `/etc/apt/preferences.d/alpendre-sem-pop-default-settings.pref`. Só que ele é `Essential: yes`:
no apt 3 (Ubuntu 26.04) o `apt full-upgrade` tenta instalar todo pacote essencial que falta, não pode, e
para com "Unable to satisfy dependencies" (visto na VM em 23/12/2026; `pkgCacheGen::Essential` não resolve).

Este pacote tem o mesmo nome e nenhum conteúdo. O bloqueio do Pop continua. Ele é montado na ISO
(`scripts/build.sh`), com a versão 9999+alpendre1, e não precisa de atualização: não vai para o APT do Alpendre.

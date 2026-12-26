# Alpendre OS: regras para quem mexe neste repositório

- Responder sempre em português.
- **Toda correção feita aqui deve ser feita também no `alpendre-os-ubuntu` e no `alpendre-os-debian`, e
  vice-versa, no mesmo trabalho.**
  - Se a correção é de um componente comum (Digitação, etiqueta, papéis de parede, Corporativo...),
    ela vai para o `alpendre-componentes`, que serve às três distribuições de uma vez.
  - Se é da distribuição (config/, scripts/, packages/alpendre-release), aplique nas três, respeitando as
    diferenças de base:

    | Pop (`alpendre-os-pop`) | Ubuntu (`alpendre-os-ubuntu`) | Debian (`alpendre-os-debian`) |
    |---|---|---|
    | dracut: `/casper`, `rd.live.image`, `/cdrom` | casper: `/casper`, `boot=casper`, `/cdrom` | live-boot: `/live`, `boot=live`, `/run/live/medium` |
    | `UBUNTU_SUITE` resolute (26.04 LTS) + repositório do Pop | `UBUNTU_SUITE` stonking (26.10) | `DEBIAN_SUITE` forky |
    | COSMIC (edição `cosmic`), sem os alpendre-kwin-* e o alpendre-kde-tema | KDE (edição `kde`) | KDE (edição `kde`) |
    | instalador do Pop + `distinst` do Alpendre (`packages/distinst`) | Calamares | Calamares |
    | `ID=pop`, entrada "Alpendre OS (Pop)" | `ID=ubuntu` | `ID=debian` |
    | netplan, bloqueio do Snap | netplan, bloqueio do Snap | não existem |

  - No fim, diga o que foi aplicado em cada uma e o que não se aplicava (e por quê).
- O visual do Alpendre Pop é o do Pop!_OS no COSMIC: só o nome, o logo e os papéis de parede são do
  Alpendre. O instalador tem as cores e os desenhos do Alpendre (packages/alpendre-instalador-visual).
- O que é de uma área de trabalho fica em `config/edicoes/<edição>` (hoje só `cosmic`).
- A ISO só é montada quando o Fernando manda (Actions > Montar ISO > Run workflow); mesclar no main
  não monta nada. Os workflows de publicar também são só manuais.
- Decisões completas: `docs/decisoes.md`.

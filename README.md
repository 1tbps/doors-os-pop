# Alpendre OS — base Pop!_OS

A versão COSMIC do Alpendre OS: o Pop!_OS 26.04 (Ubuntu 26.04 LTS + repositório da System76) com o
nome, os papéis de parede e os componentes do Alpendre. Ao lado do Alpendre base Ubuntu e do Alpendre base
Debian, que são KDE.

- Base: Ubuntu 26.04 LTS "resolute" + repositório do Pop!_OS, só amd64, kernel do Ubuntu. Boot do sistema instalado pelo systemd-boot, como no Pop: precisa do Secure Boot desligado.
- Versão: número do Ubuntu + codinome de portal famoso (26.04 **Arco**). Em desenvolvimento: `26.04~devN`.
- COSMIC do Pop (tiling, espaçamento e cantos arredondados de fábrica), com o visual do Pop.
  Papel de parede padrão: a ilha flutuante no espaço, do Alpendre.
- Instalador do Pop, com o motor (`distinst`) do Alpendre, que instala o systemd-boot como no Pop (`packages/distinst`).
- Sem Snap, Flatpak de fábrica; pacotes próprios no repositório APT único do Alpendre, `alpendre-os-apt`
  (suíte `pop-resolute`).
- Os componentes comuns às versões do Alpendre (Digitação, etiqueta, papéis de parede, Corporativo...)
  ficam no repositório [alpendre-componentes](https://github.com/1tbps/alpendre-componentes)
  e chegam à ISO e às máquinas pelo APT. Aqui fica só o que é desta distribuição.

As decisões completas estão em [`docs/decisoes.md`](docs/decisoes.md).

## Telas

Alpendre OS 26.04 Arco dev 2, a primeira ISO, na sessão ao vivo do pendrive (máquina virtual, 1920×1080).

| | |
|---|---|
| ![Área de trabalho](docs/telas/02-area-de-trabalho.png) | ![Aplicativos](docs/telas/03-menu.png) |
| Área de trabalho (COSMIC) | Aplicativos |
| ![Arquivos](docs/telas/04-arquivos.png) | ![Terminal com o fastfetch](docs/telas/05-terminal.png) |
| Arquivos | Terminal com o fastfetch |
| ![Instalador](docs/telas/06-instalador.png) | ![Tela de inicialização](docs/telas/01-inicializacao.png) |
| Instalador (o do Pop) | Tela de inicialização |

## Estrutura

| Caminho | Conteúdo |
|---|---|
| `config/alpendre.env` | versão, codinome, base do Ubuntu e repositório do Pop (o único lugar a mudar a cada lançamento) |
| `config/pacotes/` | listas de pacotes comuns a todas as edições: o que instalar e o que remover |
| `config/includes/etc/apt/` | repositórios do Sublime, Chrome e Firefox, e bloqueio do Snap |
| `config/hooks/` | scripts comuns rodados dentro do sistema durante o build, em ordem numérica |
| `config/edicoes/<edição>/` | o que é de cada área de trabalho (hoje só `cosmic`): `edicao.env`, `pacotes.list`, `alpendre.list`, `includes/` e `hooks/` (rodados depois dos comuns) |
| `config/includes/` | arquivos copiados como estão para dentro do sistema |
| `builder/` | ambiente de build em container (Docker) |
| `.github/workflows/montar-iso.yml` | monta a ISO no GitHub e publica na Release |
| `config/pacotes/alpendre.list` | componentes do Alpendre comuns a todas as edições (vêm do APT do Alpendre) |
| `packages/alpendre-release` | identificação do sistema e repositórios (Alpendre, Pop, GitHub CLI) |
| `packages/distinst` | mudança do Alpendre no motor do instalador do Pop ([LEIAME](packages/distinst/LEIAME.md)) |
| `.github/workflows/publicar-distinst.yml` | compila e publica o distinst do Alpendre no repositório APT |
| `.github/workflows/publicar-pacotes.yml` | publica o alpendre-release no repositório APT ([como funciona](docs/repositorio-apt.md)) |
| `scripts/build.sh [edição]` | gera a ISO (padrão: `cosmic`) |

### Nova edição (GNOME, XFCE, Cinnamon...)

Crie `config/edicoes/<nome>/` com `edicao.env` (`EDICAO_NOME="..."`) e o que for daquela área de
trabalho: `pacotes.list` (ambiente, tela de login), `alpendre.list` (componentes dela), `includes/` e `hooks/`
(tela de login e sessão, como em `edicoes/cosmic/hooks/0700-sessao-cosmic.chroot`). Acrescente o nome às
opções do `.github/workflows/montar-iso.yml`. A ISO sai como `alpendre-os-<versão>-<edição>-amd64.iso`.

## Montar a ISO

**Pelo GitHub (de qualquer lugar, até pelo celular):** aba **Actions** > **Montar ISO** >
**Run workflow**. Uns 40 minutos depois a ISO aparece em **Releases**, dividida em partes de
até 1,9 GB (as instruções para juntar estão na própria Release). Mesclar mudanças no ramo
`main` não monta ISO: ela só é montada quando você manda.

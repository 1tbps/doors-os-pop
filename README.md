# Doors OS — base Pop!_OS

A versão COSMIC do Doors OS: o Pop!_OS 26.04 (Ubuntu 26.04 LTS + repositório da System76) com o
nome, os papéis de parede e os componentes do Doors. Ao lado do Doors base Ubuntu e do Doors base
Debian, que são KDE.

- Base: Ubuntu 26.04 LTS "resolute" + repositório do Pop!_OS, só amd64, kernel do Ubuntu. Boot do sistema instalado pelo systemd-boot, como no Pop: precisa do Secure Boot desligado.
- Versão: número do Ubuntu + codinome de tipo de porta (26.04 **Arco**). Em desenvolvimento: `26.04~devN`.
- COSMIC do Pop (tiling, espaçamento e cantos arredondados de fábrica), com o visual do Pop.
  Papel de parede padrão: a ilha flutuante no espaço, do Doors.
- Instalador do Pop, com o motor (`distinst`) do Doors, que instala o systemd-boot como no Pop (`packages/distinst`).
- Sem Snap, Flatpak de fábrica; pacotes próprios no repositório APT único do Doors, `doors-os-apt`
  (suíte `pop-resolute`).
- Os componentes comuns às versões do Doors (Digitação, etiqueta, papéis de parede, Corporativo...)
  ficam no repositório [doors-componentes](https://github.com/1tbps/doors-componentes)
  e chegam à ISO e às máquinas pelo APT. Aqui fica só o que é desta distribuição.

As decisões completas estão em [`docs/decisoes.md`](docs/decisoes.md).

## Telas

Doors OS 26.04 Arco dev 2, a primeira ISO, na sessão ao vivo do pendrive (máquina virtual, 1920×1080).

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
| `config/doors.env` | versão, codinome, base do Ubuntu e repositório do Pop (o único lugar a mudar a cada lançamento) |
| `config/pacotes/` | listas de pacotes comuns a todas as edições: o que instalar e o que remover |
| `config/includes/etc/apt/` | repositórios do Sublime, Chrome e Firefox, e bloqueio do Snap |
| `config/hooks/` | scripts comuns rodados dentro do sistema durante o build, em ordem numérica |
| `config/edicoes/<edição>/` | o que é de cada área de trabalho (hoje só `cosmic`): `edicao.env`, `pacotes.list`, `doors.list`, `includes/` e `hooks/` (rodados depois dos comuns) |
| `config/includes/` | arquivos copiados como estão para dentro do sistema |
| `builder/` | ambiente de build em container (Docker) |
| `.github/workflows/montar-iso.yml` | monta a ISO no GitHub e publica na Release |
| `config/pacotes/doors.list` | componentes do Doors comuns a todas as edições (vêm do APT do Doors) |
| `packages/doors-release` | identificação do sistema e repositórios (Doors, Pop, GitHub CLI) |
| `packages/distinst` | mudança do Doors no motor do instalador do Pop ([LEIAME](packages/distinst/LEIAME.md)) |
| `.github/workflows/publicar-distinst.yml` | compila e publica o distinst do Doors no repositório APT |
| `.github/workflows/publicar-pacotes.yml` | publica o doors-release no repositório APT ([como funciona](docs/repositorio-apt.md)) |
| `scripts/build.sh [edição]` | gera a ISO (padrão: `cosmic`) |

### Nova edição (GNOME, XFCE, Cinnamon...)

Crie `config/edicoes/<nome>/` com `edicao.env` (`EDICAO_NOME="..."`) e o que for daquela área de
trabalho: `pacotes.list` (ambiente, tela de login), `doors.list` (componentes dela), `includes/` e `hooks/`
(tela de login e sessão, como em `edicoes/cosmic/hooks/0700-sessao-cosmic.chroot`). Acrescente o nome às
opções do `.github/workflows/montar-iso.yml`. A ISO sai como `doors-os-<versão>-<edição>-amd64.iso`.

## Montar a ISO

**Pelo GitHub (de qualquer lugar, até pelo celular):** aba **Actions** > **Montar ISO** >
**Run workflow**. Uns 40 minutos depois a ISO aparece em **Releases**, dividida em partes de
até 1,9 GB (as instruções para juntar estão na própria Release). Cada envio de mudança no
ramo `main` também monta uma ISO nova (para não montar, escreva [skip ci] na mensagem).

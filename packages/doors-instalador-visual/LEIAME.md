# doors-instalador-visual

Cores e desenhos do Doors no instalador do Pop (io.elementary.installer). Montado pelo
`scripts/build.sh` (como o doors-release) e instalado só no pendrive: sai do sistema instalado
junto com o instalador.

- `raiz/root/.config/gtk-3.0/gtk.css`: o instalador roda como root (pkexec), então este é o CSS
  "de usuário" dele e vale por cima do tema Pop-dark e do CSS do instalador. Tudo fica dentro de
  `.os-installer` (a janela do instalador).
- `raiz/usr/share/doors/instalador/*.png`: um desenho por passo, com o nome da classe CSS que o
  instalador usa (language, keyboard, disks, encrypt, progress, success, try-install, issue,
  error, create-account; o de "progress" é animado, veja abaixo).
- `raiz/usr/share/doors/instalador/instalando/`: o passo "Instalando", a ilha flutuante (papel de
  parede padrão) parada e o céu girando atrás, uma volta por minuto. Quem gira é o instalador do
  Doors (classe `DoorsCeu` no `packages/pop-installer/doors.patch`), a cada quadro da tela:
  `ceu.jpg` é o céu (recortado num círculo e girado) e `frente.png` a ilha e o anel, por cima.
  `progress.jpg` é um quadro parado, que o gtk.css só mostra se o instalador não achar os dois.
  Até 18/12/2026 eram 24 quadros prontos trocados pelo CSS (`@keyframes`): o GTK 3 funde um no outro,
  e o céu aparecia duplicado, andando aos saltos de 15°.
  Feitos pelo `arte/ceu-girando.py` a partir do `arte/fontes/papeis/ilhaflutuante.jpg` do
  doors-componentes e do recorte da ilha (`arte/ilha-mascara.png`, feito com o rembg, modelo
  birefnet-general-lite: `arte/recortar-ilha.py`):
  `python3 arte/ceu-girando.py ilhaflutuante.jpg arte/ilha-mascara.png <saída> 600 0.62`.
- `raiz/usr/share/pixmaps/faces/pop-robot.png`: a foto padrão da conta (caminho fixo no código
  do instalador), trocada pelo rosto do Doors por desvio do dpkg (preinst/postrm).

Para refazer os desenhos (precisa do Playwright e do Pillow):

```
python3 packages/doors-instalador-visual/arte/gerar-artes.py /tmp/artes-svg
node packages/doors-instalador-visual/arte/renderizar.js /tmp/artes-svg /tmp/artes-png
```

Depois reduza para 600x600 e copie para `raiz/usr/share/doors/instalador/`. `arte/hd.svg` (o desenho do passo de disco) é o ícone `drive-harddisk` de 128 px do tema
elementary-xfce (GPL-3.0, github.com/shimmerproject/elementary-xfce), o mesmo do "Disco local", com uma etiqueta do Doors no canto,
na perspectiva do tampo (`arte/etiqueta-hd.py` gera a `arte/etiqueta-hd.png`; rode antes do
`gerar-artes.py` se mudar a etiqueta).
`porta.svg` e
`face.svg` são cópias de `arte/logos/logo.svg` e `arte/fontes/face.svg` do doors-componentes.

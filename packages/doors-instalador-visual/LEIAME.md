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
- `raiz/usr/share/doors/instalador/instalando/progress-NN.jpg`: os quadros do passo "Instalando",
  a ilha flutuante (papel de parede padrão) parada e o céu girando atrás (uma volta por minuto,
  `@keyframes doors-ceu` no gtk.css). Feitos pelo `arte/ceu-girando.py` a partir do
  `arte/fontes/papeis/ilhaflutuante.jpg` do doors-componentes e do recorte da ilha
  (`arte/ilha-mascara.png`, feito com o rembg, modelo birefnet-general-lite: `arte/recortar-ilha.py`):
  `python3 arte/ceu-girando.py ilhaflutuante.jpg arte/ilha-mascara.png <saída> 24 600 0.62`.
- `raiz/usr/share/pixmaps/faces/pop-robot.png`: a foto padrão da conta (caminho fixo no código
  do instalador), trocada pelo rosto do Doors por desvio do dpkg (preinst/postrm).

Para refazer os desenhos (precisa do Playwright e do Pillow):

```
python3 packages/doors-instalador-visual/arte/gerar-artes.py /tmp/artes-svg
node packages/doors-instalador-visual/arte/renderizar.js /tmp/artes-svg /tmp/artes-png
```

Depois reduza para 600x600 e copie para `raiz/usr/share/doors/instalador/`. `porta.svg` e
`face.svg` são cópias de `arte/logos/logo.svg` e `arte/fontes/face.svg` do doors-componentes.

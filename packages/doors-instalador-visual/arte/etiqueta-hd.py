#!/usr/bin/env python3
"""Etiqueta do Doors colada no tampo do HD (passo "Escolha um disco"), na perspectiva do tampo.
Desenha a etiqueta reta, como se o tampo fosse visto de frente, e deforma para o trapézio que o
tampo do hd.svg ocupa na arte de 1000x1000 (gerar-artes.py usa o resultado, etiqueta-hd.png).
Precisa do Pillow e do Google Chrome (ou Chromium) para desenhar o SVG.
    python3 arte/etiqueta-hd.py"""
import base64, os, shutil, subprocess, tempfile
from PIL import Image

AQUI = os.path.dirname(os.path.abspath(__file__))
# o tampo reto (L x A) e os cantos dele na arte, medidos no hd.svg desenhado em x=190 y=200 620x620:
# fundo-esquerda, fundo-direita, frente-direita, frente-esquerda
L, A = 600, 560
CANTOS = [(285, 305), (706, 305), (803, 672), (197, 672)]
X, Y, W, H = 66, 56, 210, 80          # a etiqueta no tampo reto (canto de cima à esquerda)
ESCALA = 3                            # desenha maior e reduz, para as bordas saírem lisas

def homografia(de, para):
    """coeficientes (a..h) que levam cada ponto de 'de' para o de 'para' (sistema 8x8 por Gauss)"""
    m = []
    for (x, y), (u, v) in zip(de, para):
        m.append([x, y, 1, 0, 0, 0, -u * x, -u * y, u])
        m.append([0, 0, 0, x, y, 1, -v * x, -v * y, v])
    for c in range(8):
        p = max(range(c, 8), key=lambda r: abs(m[r][c])); m[c], m[p] = m[p], m[c]
        for r in range(8):
            if r != c:
                f = m[r][c] / m[c][c]
                m[r] = [a - f * b for a, b in zip(m[r], m[c])]
    return [m[i][8] / m[i][i] for i in range(8)]

porta = base64.b64encode(open(os.path.join(AQUI, "porta.svg"), "rb").read()).decode()
svg = f'''<svg xmlns="http://www.w3.org/2000/svg" width="{L*ESCALA}" height="{A*ESCALA}" viewBox="0 0 {L} {A}">
 <rect x="{X+4}" y="{Y+6}" width="{W}" height="{H}" rx="16" fill="#06101c" opacity="0.25"/>
 <rect x="{X}" y="{Y}" width="{W}" height="{H}" rx="16" fill="#10223d" stroke="#06101c" stroke-width="4"/>
 <image href="data:image/svg+xml;base64,{porta}" x="{X+6}" y="{Y+6}" width="{H-12}" height="{H-12}"/>
 <text x="{X+H-2}" y="{Y+H/2+13}" font-family="Inter, DejaVu Sans, sans-serif" font-size="37" font-weight="700" fill="#f0f4f8">Doors</text>
</svg>'''
t = tempfile.mkdtemp()
try:
    open(f"{t}/reta.svg", "w").write(svg)
    chrome = shutil.which("google-chrome") or shutil.which("chromium") or shutil.which("chromium-browser")
    subprocess.run([chrome, "--headless", "--disable-gpu", "--no-sandbox", "--hide-scrollbars",
                    "--default-background-color=00000000", f"--window-size={L*ESCALA},{A*ESCALA}",
                    f"--screenshot={t}/reta.png", f"file://{t}/reta.svg"], check=True, capture_output=True)
    reta = Image.open(f"{t}/reta.png").convert("RGBA")
finally:
    shutil.rmtree(t)
# o PIL quer a transformação inversa: de cada ponto da arte (em ESCALA) para o tampo reto (em ESCALA)
arte = [(x * ESCALA, y * ESCALA) for x, y in CANTOS]
reto = [(0, 0), (L * ESCALA, 0), (L * ESCALA, A * ESCALA), (0, A * ESCALA)]
torta = reta.transform((1000 * ESCALA, 1000 * ESCALA), Image.PERSPECTIVE, homografia(arte, reto), Image.BICUBIC)
torta.resize((1000, 1000), Image.LANCZOS).save(os.path.join(AQUI, "etiqueta-hd.png"), optimize=True)
print("ok", os.path.join(AQUI, "etiqueta-hd.png"))

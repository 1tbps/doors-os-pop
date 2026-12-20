#!/usr/bin/env python3
"""Artes redondas do instalador do Doors (1000x1000), em SVG.
Cada arte: fundo azul-noite em círculo, anel azul do Doors e a porta do logo com um elemento do passo."""
import base64, os, sys

AQUI = os.path.dirname(os.path.abspath(__file__))
SAIDA = sys.argv[1] if len(sys.argv) > 1 else os.path.join(AQUI, "svg")
os.makedirs(SAIDA, exist_ok=True)

def b64(nome):
    return "data:image/svg+xml;base64," + base64.b64encode(open(os.path.join(AQUI, nome), "rb").read()).decode()

PORTA = b64("porta.svg")
FACE = b64("face.svg")

def moldura(miolo, anel="#47a1e6"):
    return f'''<svg xmlns="http://www.w3.org/2000/svg" xmlns:xlink="http://www.w3.org/1999/xlink" width="1000" height="1000" viewBox="0 0 1000 1000">
<defs>
 <radialGradient id="ceu" cx="0.5" cy="0.38" r="0.7"><stop offset="0" stop-color="#1d3c66"/><stop offset="0.7" stop-color="#10223d"/><stop offset="1" stop-color="#0a1421"/></radialGradient>
 <radialGradient id="luz" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#fff6d8" stop-opacity="0.95"/><stop offset="1" stop-color="#ffd76a" stop-opacity="0"/></radialGradient>
 <clipPath id="dentro"><circle cx="500" cy="500" r="440"/></clipPath>
</defs>
<circle cx="500" cy="500" r="490" fill="#06101c"/>
<circle cx="500" cy="500" r="466" fill="none" stroke="{anel}" stroke-width="22"/>
<circle cx="500" cy="500" r="446" fill="url(#ceu)"/>
<g clip-path="url(#dentro)">
 <g fill="#cfe6ff" opacity="0.7">
  <circle cx="210" cy="260" r="5"/><circle cx="790" cy="230" r="4"/><circle cx="300" cy="150" r="3"/>
  <circle cx="720" cy="140" r="3"/><circle cx="850" cy="420" r="4"/><circle cx="150" cy="450" r="3"/>
 </g>
 <ellipse cx="500" cy="905" rx="520" ry="170" fill="#0d1b30"/>
 {miolo}
</g>
</svg>'''

def porta(x=500, y=520, tam=470):
    return f'<image href="{PORTA}" x="{x-tam/2}" y="{y-tam/2}" width="{tam}" height="{tam}"/>'

def porta_aberta(x=500, y=520, tam=470, giro=1.0):
    """Porta com a folha aberta (luz saindo do vão)."""
    s = tam / 512
    ox, oy = x - tam / 2, y - tam / 2
    abre = 0.55 * giro
    return f'''<g transform="translate({ox},{oy}) scale({s})">
 <circle cx="256" cy="300" r="300" fill="url(#luz)"/>
 <path d="M92 462 V236 C92 112 166 34 256 34 C346 34 420 112 420 236 V462 Z" fill="#9a6a3e" stroke="#2a1b10" stroke-width="12" stroke-linejoin="round"/>
 <path d="M132 462 V244 C132 144 188 78 256 78 C324 78 380 144 380 244 V462 Z" fill="#fff1c4" stroke="#2a1b10" stroke-width="8"/>
 <path d="M132 462 V244 C132 144 188 78 256 78 C324 78 380 144 380 244 V462 Z" fill="#ffe08a" opacity="0.6"/>
 <path d="M132 462 L{132-110*abre} 500 V{230} C{132-110*abre} 160 {132-60*abre} 100 132 90 Z" fill="#2f86cf" stroke="#16324d" stroke-width="10" stroke-linejoin="round"/>
 <circle cx="{132-90*abre}" cy="300" r="13" fill="#f6cf6a" stroke="#2a1b10" stroke-width="5"/>
 <path d="M150 470 L60 560 L452 560 L362 470 Z" fill="#ffe7a0" opacity="0.35"/>
 <rect x="62" y="458" width="388" height="30" rx="10" fill="#b98352" stroke="#2a1b10" stroke-width="10"/>
</g>'''

def balao(x, y, texto, cor="#f0f4f8", txt="#0a1421", w=None):
    w = w or 40 + 26 * len(texto)
    return f'''<g transform="translate({x},{y})">
 <path d="M0 0 h{w} a22 22 0 0 1 22 22 v44 a22 22 0 0 1 -22 22 h-{w-40} l-26 26 v-26 h-14 a22 22 0 0 1 -22 -22 v-44 a22 22 0 0 1 22 -22 Z" fill="{cor}" stroke="#06101c" stroke-width="6"/>
 <text x="{w/2}" y="58" font-family="Inter, DejaVu Sans, sans-serif" font-size="40" font-weight="700" text-anchor="middle" fill="{txt}">{texto}</text>
</g>'''

def teclado(y=700):
    teclas = []
    for l in range(3):
        for c in range(10 - (l == 2) * 2):
            cx = 255 + c * 50 + l * 18 + (l == 2) * 50
            cor = "#47a1e6" if (l, c) in ((1, 3), (0, 7)) else "#e6eef7"
            teclas.append(f'<rect x="{cx}" y="{y+22+l*48}" width="40" height="38" rx="7" fill="{cor}"/>')
    teclas.append(f'<rect x="355" y="{y+166}" width="290" height="36" rx="7" fill="#e6eef7"/>')
    return f'<rect x="225" y="{y}" width="550" height="230" rx="26" fill="#22364f" stroke="#06101c" stroke-width="8"/>' + "".join(teclas)

def cadeado(x=500, y=640, s=1.0):
    return f'''<g transform="translate({x},{y}) scale({s})">
 <path d="M-80 -40 V-110 a80 80 0 0 1 160 0 V-40" fill="none" stroke="#c9d3df" stroke-width="34" stroke-linecap="round"/>
 <rect x="-130" y="-50" width="260" height="210" rx="30" fill="url(#ouro)" stroke="#2a1b10" stroke-width="10"/>
 <circle cx="0" cy="40" r="26" fill="#2a1b10"/><rect x="-11" y="50" width="22" height="60" rx="8" fill="#2a1b10"/>
</g>'''

OURO = '<defs><linearGradient id="ouro" x1="0" y1="0" x2="1" y2="1"><stop offset="0" stop-color="#f6cf6a"/><stop offset="1" stop-color="#c98f22"/></linearGradient></defs>'

def disco():
    """HD no estilo dos ícones de disco do macOS: bloco de alumínio visto de cima, em perspectiva,
    com a frente escura e o LED verde; a porta do Doors fica gravada no tampo."""
    tampo = "M-238 -168 H238 Q256 -168 262 -150 L318 2 Q324 22 302 22 H-302 Q-324 22 -318 2 L-262 -150 Q-256 -168 -238 -168 Z"
    escovado = "".join(f'<path d="M{-250 - k * 0.37:.0f} {-150 + k} H{250 + k * 0.37:.0f}" stroke="#fff" stroke-opacity="{0.18 if k % 2 else 0.1}" stroke-width="2"/>'
                       for k in range(8, 170, 9))
    parafusos = "".join(f'<g transform="translate({x},{y}) scale(1,0.6)"><circle r="12" fill="#b9c4d0" stroke="#5b6b7f" stroke-width="3"/>'
                        f'<path d="M-6 0 H6" stroke="#5b6b7f" stroke-width="3" stroke-linecap="round"/></g>'
                        for x, y in ((-228, -146), (228, -146), (-284, 0), (284, 0)))
    return f'''<defs>
 <linearGradient id="aluminio" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#f4f7fa"/><stop offset="0.6" stop-color="#d6dee7"/><stop offset="1" stop-color="#b9c4d0"/></linearGradient>
 <linearGradient id="frente" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7d8a99"/><stop offset="1" stop-color="#4b5664"/></linearGradient>
 <radialGradient id="led" cx="0.5" cy="0.5" r="0.5"><stop offset="0" stop-color="#b8ffd0"/><stop offset="0.45" stop-color="#3fdc7f"/><stop offset="1" stop-color="#3fdc7f" stop-opacity="0"/></radialGradient>
 <clipPath id="tampo"><path d="{tampo}"/></clipPath>
</defs>
<g transform="translate(500,560)">
 <ellipse cx="0" cy="150" rx="350" ry="38" fill="#06101c" opacity="0.45"/>
 <path d="M-318 2 Q-324 22 -302 22 H302 Q324 22 318 2 V104 Q318 128 294 128 H-294 Q-318 128 -318 104 Z" fill="url(#frente)" stroke="#06101c" stroke-width="10" stroke-linejoin="round"/>
 <path d="M-296 40 H296" stroke="#fff" stroke-opacity="0.18" stroke-width="3"/>
 <rect x="-150" y="70" width="300" height="10" rx="5" fill="#06101c" opacity="0.35"/>
 <circle cx="262" cy="76" r="26" fill="url(#led)"/><circle cx="262" cy="76" r="8" fill="#e8fff0"/>
 <path d="{tampo}" fill="url(#aluminio)" stroke="#06101c" stroke-width="10" stroke-linejoin="round"/>
 <g clip-path="url(#tampo)">{escovado}
  <path d="M-330 -60 L-120 -180 H-20 L-260 30 Z" fill="#fff" opacity="0.22"/>
 </g>
 {parafusos}
 <g transform="translate(0,-74) scale(1,0.62)" opacity="0.92">
  <image href="{PORTA}" x="-95" y="-95" width="190" height="190"/>
 </g>
</g>'''

def anel_progresso(p=0.68):
    import math
    r = 330; a = 2 * math.pi * r
    return f'''<circle cx="500" cy="500" r="{r}" fill="none" stroke="#1d3c66" stroke-width="30"/>
<circle cx="500" cy="500" r="{r}" fill="none" stroke="#47a1e6" stroke-width="30" stroke-linecap="round"
 stroke-dasharray="{a*p} {a}" transform="rotate(-90 500 500)"/>'''

def check(x=700, y=700):
    return f'''<g transform="translate({x},{y})"><circle r="95" fill="#3fbf7f" stroke="#06101c" stroke-width="10"/>
<path d="M-45 2 L-12 36 L50 -34" fill="none" stroke="#fff" stroke-width="26" stroke-linecap="round" stroke-linejoin="round"/></g>'''

def alerta(x=710, y=690, cor="#f6cf6a"):
    return f'''<g transform="translate({x},{y})"><path d="M0 -110 L120 95 H-120 Z" fill="{cor}" stroke="#06101c" stroke-width="12" stroke-linejoin="round"/>
<rect x="-11" y="-50" width="22" height="80" rx="10" fill="#06101c"/><circle cy="62" r="14" fill="#06101c"/></g>'''

def pendrive(x=730, y=650):
    return f'''<g transform="translate({x},{y}) rotate(-25)"><rect x="-60" y="-120" width="120" height="200" rx="22" fill="#2f86cf" stroke="#06101c" stroke-width="10"/>
<rect x="-38" y="-190" width="76" height="76" rx="6" fill="#c9d3df" stroke="#06101c" stroke-width="10"/>
<rect x="-20" y="-172" width="14" height="18" fill="#06101c"/><rect x="6" y="-172" width="14" height="18" fill="#06101c"/>
<image href="{PORTA}" x="-45" y="-80" width="90" height="90"/></g>'''

def porta_aberta2(x=500, y=520, tam=500, interior="dia"):
    s = tam / 512; ox, oy = x - tam/2, y - tam/2
    vao = "M132 462 V244 C132 144 188 78 256 78 C324 78 380 144 380 244 V462 Z"
    if interior == "dia":
        dentro = '''<rect x="100" y="60" width="320" height="420" fill="url(#ceuDia)"/>
 <circle cx="300" cy="230" r="46" fill="#fff4c2"/><circle cx="300" cy="230" r="70" fill="#fff4c2" opacity="0.35"/>
 <path d="M100 400 C170 340 240 350 300 380 C340 360 390 350 420 365 V480 H100 Z" fill="#5fbf7a"/>
 <path d="M100 430 C180 395 280 405 420 420 V480 H100 Z" fill="#3f9e5e"/>'''
    else:
        dentro = f'''<rect x="100" y="60" width="320" height="420" fill="url(#ceuNoite)"/>
 <g fill="#fff"><circle cx="200" cy="140" r="4"/><circle cx="320" cy="120" r="3"/><circle cx="270" cy="200" r="3"/><circle cx="350" cy="260" r="4"/><circle cx="170" cy="260" r="3"/></g>
 <path d="M190 330 h140 l-30 40 l-25 60 l-15 -45 l-30 -20 Z" fill="#8a5a32"/><path d="M185 330 C210 300 300 300 335 330 Z" fill="#5fbf7a"/>
 <circle cx="230" cy="315" r="16" fill="#3f9e5e"/><circle cx="290" cy="312" r="20" fill="#3f9e5e"/>'''
    return f'''<defs>
 <linearGradient id="ceuDia" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#7cc4f5"/><stop offset="0.75" stop-color="#ffe3a3"/></linearGradient>
 <linearGradient id="ceuNoite" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#2a1f5c"/><stop offset="1" stop-color="#3c6fb0"/></linearGradient>
 <linearGradient id="folha" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#47a1e6"/><stop offset="1" stop-color="#2a76b8"/></linearGradient>
 <linearGradient id="chao" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="#ffe7a0" stop-opacity="0.55"/><stop offset="1" stop-color="#ffe7a0" stop-opacity="0"/></linearGradient>
 <clipPath id="vao"><path d="{vao}"/></clipPath>
</defs>
<g transform="translate({ox},{oy}) scale({s})">
 <path d="M130 490 L390 490 L480 580 L40 580 Z" fill="url(#chao)"/>
 <path d="M92 462 V236 C92 112 166 34 256 34 C346 34 420 112 420 236 V462 Z" fill="url(#madeira)" stroke="#2a1b10" stroke-width="12" stroke-linejoin="round"/>
 <g clip-path="url(#vao)">{dentro}</g>
 <path d="{vao}" fill="none" stroke="#2a1b10" stroke-width="8"/>
 <rect x="62" y="458" width="388" height="30" rx="10" fill="#b98352" stroke="#2a1b10" stroke-width="10"/>
</g>'''

MAD = '<defs><linearGradient id="madeira" x1="0" y1="0" x2="1" y2="0"><stop offset="0" stop-color="#8a5a32"/><stop offset="0.5" stop-color="#b07a48"/><stop offset="1" stop-color="#7d4f2b"/></linearGradient></defs>'

ARTES = {
    "language": porta(400, 560, 470) + balao(560, 210, "Olá") + balao(640, 380, "Hello", "#47a1e6", "#fff") + balao(560, 550, "Hola", "#f6cf6a"),
    "keyboard": porta(500, 410, 430) + teclado(610),
    "try-install": porta(440, 510, 500) + pendrive(735, 650),
    "disks": disco(),
    "encrypt": OURO + porta(500, 430, 430) + cadeado(500, 700, 0.95),
    "progress": anel_progresso() + porta(500, 500, 430),
    "success": MAD + porta_aberta2(500, 495, 540, "noite") + check(690, 690),
    "issue": porta(440, 520, 470) + alerta(),
    "error": porta(440, 520, 470) + alerta(cor="#e5534b"),
    "create-account": f'<clipPath id="rosto"><circle cx="500" cy="500" r="300"/></clipPath><circle cx="500" cy="500" r="312" fill="#47a1e6"/><image href="{FACE}" x="200" y="200" width="600" height="600" clip-path="url(#rosto)"/>',
}

for nome, miolo in ARTES.items():
    open(os.path.join(SAIDA, nome + ".svg"), "w").write(moldura(miolo))
print("ok", SAIDA)

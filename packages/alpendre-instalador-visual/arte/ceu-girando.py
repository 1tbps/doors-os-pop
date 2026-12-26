# Gera o desenho "Instalando": o céu (que o instalador gira) e a ilha parada na frente (papel de parede AlpendreIlhaflutuante).
# O céu é montado com pedaços das beiradas da foto (onde não há ilha), que giram; a ilha fica parada.
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter
foto, masc, saida, S = sys.argv[1], sys.argv[2], sys.argv[3], int(sys.argv[4])
ESC_ILHA = float(sys.argv[5]) if len(sys.argv) > 5 else 0.62
im = Image.open(foto).convert("RGB"); m = Image.open(masc).convert("L")
W, H = im.size
arr = np.asarray(im).astype(np.float32)
P, PASSO = 600, 480                       # pedaço e passo (sobra 120 px para emendar suave)
rng = np.random.default_rng(3)
fontes = [(0, 560), (W - 600, W)]          # faixas sem ilha (esquerda e direita)
G = 5; T = PASSO * (G - 1) + P             # textura T x T
acc = np.zeros((T, T, 3), np.float32); peso = np.zeros((T, T, 1), np.float32)
rampa = np.minimum(1, np.minimum(np.arange(P) + 1, P - np.arange(P)) / 120.0)
janela = (rampa[:, None] * rampa[None, :])[..., None]
for gy in range(G):
    for gx in range(G):
        x0, x1 = fontes[rng.integers(2)]
        x = int(rng.integers(x0, max(x0 + 1, x1 - P))); y = int(rng.integers(0, H - P))
        p = arr[y:y + P, x:x + P]
        p = np.rot90(p, int(rng.integers(4)))
        if rng.integers(2): p = p[:, ::-1]
        acc[gy*PASSO:gy*PASSO+P, gx*PASSO:gx*PASSO+P] += p * janela
        peso[gy*PASSO:gy*PASSO+P, gx*PASSO:gx*PASSO+P] += janela
ceu = Image.fromarray(np.clip(acc / np.maximum(peso, 1e-3), 0, 255).astype(np.uint8))
ceu = Image.eval(ceu, lambda v: int(v * 0.82))      # céu um pouco mais escuro: a ilha aparece mais
ceu.save(saida + "/ceu-montado.jpg", quality=88)
# ilha recortada, do tamanho certo no círculo
ilha = im.copy(); ilha.putalpha(m); ilha = ilha.crop(ilha.getbbox())
fat = ESC_ILHA * S / max(ilha.size)
ilha_p = ilha.resize((int(ilha.width * fat), int(ilha.height * fat)), Image.LANCZOS)
# o céu na mesma escala da ilha (fat): o círculo de raio 0.456*S mostra 0.456*S/fat px da textura
rc = int(0.456 * S / fat) + 4
c0 = T // 2
assert rc < c0, ("textura pequena", rc, c0)
def circ(r): return (S/2 - r*S/1000, S/2 - r*S/1000, S/2 + r*S/1000, S/2 + r*S/1000)
anel = Image.new("RGBA", (S, S), (0, 0, 0, 0)); da = ImageDraw.Draw(anel)
da.ellipse(circ(490), fill=(6, 16, 28, 255)); da.ellipse(circ(477), fill=(71, 161, 230, 255)); da.ellipse(circ(455), fill=(0, 0, 0, 0))
mc = Image.new("L", (S, S), 0); ImageDraw.Draw(mc).ellipse(circ(456), fill=255)
camada = Image.new("RGBA", (S, S), (0, 0, 0, 0))
camada.paste(ilha_p, ((S - ilha_p.width) // 2, (S - ilha_p.height) // 2 + int(S * 0.02)))
camada.putalpha(Image.fromarray(np.minimum(np.asarray(camada.getchannel("A")), np.asarray(mc))))
# O instalador do Alpendre (packages/pop-installer, classe AlpendreCeu) gira o céu e desenha a frente por
# cima, os dois do mesmo tamanho (S x S), centrados; o céu é recortado num círculo de raio 0.456*S.
ceu.crop((c0 - rc, c0 - rc, c0 + rc, c0 + rc)).resize((S, S), Image.LANCZOS) \
    .save(f"{saida}/ceu.jpg", quality=88, optimize=True)
Image.alpha_composite(camada, anel).save(f"{saida}/frente.png", optimize=True)
# quadro parado, para o CSS (só aparece se o instalador não achar as duas imagens acima)
giro = ceu.crop((c0 - rc, c0 - rc, c0 + rc, c0 + rc)).resize((S, S), Image.LANCZOS)
quadro = Image.new("RGBA", (S, S), (15, 27, 45, 255)); quadro.paste(giro, (0, 0), mc)
quadro = Image.alpha_composite(Image.alpha_composite(quadro, camada), anel)
quadro.convert("RGB").save(f"{saida}/progress.jpg", quality=86, optimize=True)
print("ok", T, rc)

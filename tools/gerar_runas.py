"""Gera as texturas dos círculos rúnicos do chão (aviso dos golpes grandes e zonas de magia).

    python tools/gerar_runas.py

Saída: assets/texturas/vfx/circulo_runico.png e circulo_simples.png (traço branco, preto e transparente no resto, 1024 px;
o Decal pinta com a cor do golpe). Tudo feito por código, sem arte de terceiros.
"""
import math
import os
import random

from PIL import Image, ImageDraw

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
SAIDA = os.path.join(RAIZ, "assets", "texturas", "vfx")
T = 2048                       # desenha grande e reduz (borda lisa)
C = T // 2


def p(r, ang):
    return (C + math.cos(ang) * r * C, C + math.sin(ang) * r * C)


def anel(d, r_fora, r_dentro):
    d.ellipse([C - r_fora * C, C - r_fora * C, C + r_fora * C, C + r_fora * C], outline=255, width=max(2, int((r_fora - r_dentro) * C)))


def glifo(d, ang, r, tam, rnd):
    """Uma runa: haste no sentido do raio, com 2 ou 3 riscos inclinados e, às vezes, um ponto."""
    rad = (1, 0)
    # eixo local: u = tangente, v = radial pra fora
    def L(u, v):
        x, y = p(r + v * tam, ang)
        tx, ty = -math.sin(ang), math.cos(ang)
        return (x + tx * u * tam * C, y + ty * u * tam * C)
    largura = max(4, int(0.0075 * C))
    d.line([L(0, -0.5), L(0, 0.5)], fill=255, width=largura)
    for _ in range(rnd.choice([2, 2, 3])):
        v0 = rnd.choice([-0.5, -0.25, 0.0, 0.25])
        lado = rnd.choice([-1, 1])
        comprimento = rnd.choice([0.35, 0.5, 0.65])
        d.line([L(0, v0), L(lado * 0.4, v0 + comprimento * rnd.choice([1, 1, -1]))], fill=255, width=largura)
    if rnd.random() < 0.4:
        x, y = L(rnd.choice([-0.45, 0.45]), rnd.choice([-0.4, 0.4]))
        d.ellipse([x - largura, y - largura, x + largura, y + largura], fill=255)


def estrela(d, r, pontas, pulo, largura):
    pts = [p(r, -math.pi / 2 + math.tau * i / pontas) for i in range(pontas)]
    i = 0
    seq = []
    for _ in range(pontas):
        seq.append(pts[i])
        i = (i + pulo) % pontas
    seq.append(seq[0])
    d.line(seq, fill=255, width=largura, joint="curve")


def circulo_runico():
    img = Image.new("L", (T, T), 0)
    d = ImageDraw.Draw(img)
    rnd = random.Random(7)
    anel(d, 0.985, 0.955)                       # aro grosso de fora
    anel(d, 0.935, 0.925)                        # fio logo dentro
    for k in range(120):                         # marcas de régua no aro
        a = math.tau * k / 120
        comp = 0.026 if k % 5 == 0 else 0.012
        d.line([p(0.985 - comp, a), p(0.985, a)], fill=255, width=max(2, int(0.003 * C)))
    anel(d, 0.80, 0.792)                         # faixa das runas
    for k in range(28):                          # 28 runas em volta
        glifo(d, math.tau * (k + 0.5) / 28, 0.865, 0.052, rnd)
    for k in range(28):                          # divisórias entre as runas
        a = math.tau * k / 28
        d.line([p(0.80, a), p(0.925, a)], fill=255, width=max(2, int(0.004 * C)))
    estrela(d, 0.74, 7, 3, max(3, int(0.0055 * C)))      # heptagrama
    anel(d, 0.74, 0.732)
    anel(d, 0.43, 0.418)
    for k in range(7):                           # pontos de ancoragem do heptagrama
        x, y = p(0.74, -math.pi / 2 + math.tau * k / 7)
        rr = 0.018 * C
        d.ellipse([x - rr, y - rr, x + rr, y + rr], fill=255)
    estrela(d, 0.43, 7, 2, max(3, int(0.005 * C)))
    for k in range(14):                          # meia-lua dentro do círculo menor
        a = math.tau * k / 14
        glifo(d, a, 0.30, 0.04, rnd) if k % 2 == 0 else None
    anel(d, 0.16, 0.148)
    rr = 0.045 * C
    d.ellipse([C - rr, C - rr, C + rr, C + rr], fill=255)
    return img.resize((1024, 1024), Image.LANCZOS)


def circulo_simples():
    """Só aros e marcas, sem runas: pra golpes pequenos e pra o aro de alcance."""
    img = Image.new("L", (T, T), 0)
    d = ImageDraw.Draw(img)
    anel(d, 0.985, 0.95)
    anel(d, 0.90, 0.89)
    for k in range(48):
        a = math.tau * k / 48
        d.line([p(0.90, a), p(0.95, a)], fill=255, width=max(2, int(0.004 * C)))
    return img.resize((1024, 1024), Image.LANCZOS)


def salvar(img, nome):
    # cor "pré-multiplicada": RGB = o traço, preto onde não tem nada. O Decal da Godot ignora o alfa da textura de
    # emissão; com RGB branco no fundo o quadrado inteiro brilhava.
    rgba = Image.merge("RGBA", [img, img, img, img])
    os.makedirs(SAIDA, exist_ok=True)
    rgba.save(os.path.join(SAIDA, nome), optimize=True)
    print("ok", nome)


if __name__ == "__main__":
    salvar(circulo_runico(), "circulo_runico.png")
    salvar(circulo_simples(), "circulo_simples.png")

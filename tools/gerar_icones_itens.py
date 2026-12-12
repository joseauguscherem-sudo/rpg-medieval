"""Gera os ícones dos 10 espaços de equipamento (assets/interface/itens/<espaco>.png).
Desenhados em tons de aço claro pra serem pintados pela cor da raridade dentro do jogo (modulate).
Uso: python tools/gerar_icones_itens.py   (depois: Godot --headless --import --path .)"""
import math
import os
from PIL import Image, ImageChops, ImageDraw, ImageFilter

S = 4                    # desenha 4x maior e reduz (bordas suaves)
LADO = 128
N = LADO * S
SAIDA = os.path.join(os.path.dirname(__file__), "..", "assets", "interface", "itens")

CLARO = ((240, 242, 248), (150, 156, 174))       # aço: topo, base
ESCURO = ((120, 126, 146), (62, 66, 84))
BRILHO = ((255, 255, 255), (214, 222, 240))      # pedra / parte que brilha
CONTORNO = (28, 30, 38, 255)


def arco(cx, cy, rx, ry, a0, a1, passos=40):
    return [(cx + rx * math.cos(math.radians(a0 + (a1 - a0) * i / passos)),
             cy + ry * math.sin(math.radians(a0 + (a1 - a0) * i / passos))) for i in range(passos + 1)]


def circulo(cx, cy, r):
    return arco(cx, cy, r, r, 0, 360, 48)


def retangulo(x0, y0, x1, y1):
    return [(x0, y0), (x1, y0), (x1, y1), (x0, y1)]


def grosso(p0, p1, e):
    """Linha grossa como polígono."""
    dx, dy = p1[0] - p0[0], p1[1] - p0[1]
    n = math.hypot(dx, dy) or 1.0
    nx, ny = -dy / n * e / 2, dx / n * e / 2
    return [(p0[0] + nx, p0[1] + ny), (p1[0] + nx, p1[1] + ny), (p1[0] - nx, p1[1] - ny), (p0[0] - nx, p0[1] - ny)]


class Icone:
    def __init__(self):
        self.img = Image.new("RGBA", (N, N), (0, 0, 0, 0))

    def _mascara(self, formas, furos=()):
        m = Image.new("L", (N, N), 0)
        d = ImageDraw.Draw(m)
        for f in formas:
            d.polygon([(x * S, y * S) for x, y in f], fill=255)
        for f in furos:
            d.polygon([(x * S, y * S) for x, y in f], fill=0)
        return m

    def forma(self, formas, cores=CLARO, furos=(), contorno=True, relevo=True):
        m = self._mascara(formas, furos)
        caixa = m.getbbox()
        if caixa is None:
            return self
        y0, y1 = caixa[1], caixa[3]
        grad = Image.new("RGBA", (N, N))
        gd = ImageDraw.Draw(grad)
        for y in range(y0, y1 + 1):
            t = (y - y0) / max(1, y1 - y0)
            gd.line([(0, y), (N, y)], fill=tuple(int(cores[0][k] + (cores[1][k] - cores[0][k]) * t) for k in range(3)) + (255,))
        if contorno:
            borda = ImageChops.subtract(m.filter(ImageFilter.MaxFilter(2 * 3 * S + 1)), m)
            self.img.paste(Image.new("RGBA", (N, N), CONTORNO), mask=borda)
        self.img.paste(grad, mask=m)
        if relevo:       # luz em cima e à esquerda, sombra embaixo e à direita
            desloc = 3 * S
            luz = ImageChops.subtract(m, ImageChops.offset(m, desloc, desloc))
            sombra = ImageChops.subtract(m, ImageChops.offset(m, -desloc, -desloc))
            self.img.paste(Image.new("RGBA", (N, N), (255, 255, 255, 120)), mask=luz.point(lambda v: v * 120 // 255))
            self.img.paste(Image.new("RGBA", (N, N), (0, 0, 0, 90)), mask=sombra.point(lambda v: v * 90 // 255))
        return self

    def salvar(self, nome):
        os.makedirs(SAIDA, exist_ok=True)
        self.img.resize((LADO, LADO), Image.LANCZOS).save(os.path.join(SAIDA, nome + ".png"))


def capacete():
    i = Icone()
    cupula = arco(64, 66, 40, 44, 180, 360) + [(104, 98), (24, 98)]
    i.forma([cupula])
    i.forma([retangulo(22, 90, 106, 104)], ESCURO)                      # aro
    i.forma([[(40, 70), (88, 70), (92, 82), (36, 82)]], ESCURO)         # viseira
    i.forma([retangulo(60, 18, 68, 50)], ESCURO, relevo=False)          # crista
    i.forma([[(24, 98), (40, 98), (44, 116), (30, 112)], [(104, 98), (88, 98), (84, 116), (98, 112)]], ESCURO)
    return i


def colete():
    i = Icone()
    corpo = [(42, 22), (56, 28), (72, 28), (86, 22), (114, 40), (104, 66), (92, 60), (92, 112), (36, 112), (36, 60), (24, 66), (14, 40)]
    i.forma([corpo])
    i.forma([[(52, 24), (76, 24), (64, 46)]], ESCURO)                   # gola
    i.forma([retangulo(36, 84, 92, 94)], ESCURO)                        # cinto
    i.forma([circulo(64, 89, 6)], BRILHO, relevo=False)                 # fivela
    i.forma([grosso((64, 46), (64, 84), 4)], ESCURO, relevo=False, contorno=False)
    i.forma([circulo(46, 40, 3), circulo(82, 40, 3)], ESCURO, relevo=False, contorno=False)
    return i


def luvas():
    i = Icone()
    dedos = [retangulo(40, 34, 52, 66), retangulo(52, 24, 64, 66), retangulo(64, 30, 76, 66), retangulo(76, 42, 88, 66)]
    i.forma(dedos + [retangulo(40, 60, 88, 100)])
    i.forma([[(86, 72), (106, 58), (114, 70), (90, 92)]])               # polegar
    i.forma([retangulo(34, 98, 94, 116)], ESCURO)                       # punho
    for x in (52, 64, 76):
        i.forma([grosso((x, 66), (x, 52), 2.5)], ESCURO, relevo=False, contorno=False)
    return i


def capa():
    i = Icone()
    corpo = [(40, 18), (88, 18), (116, 112), (100, 102), (82, 114), (64, 102), (46, 114), (28, 102), (12, 112)]
    i.forma([corpo])
    for a, b in (((52, 30), (40, 100)), ((64, 30), (64, 98)), ((76, 30), (88, 100))):
        i.forma([grosso(a, b, 3.5)], ESCURO, relevo=False, contorno=False)
    i.forma([retangulo(36, 14, 92, 30)], ESCURO)                        # gola
    i.forma([circulo(64, 28, 9)], BRILHO)                               # fecho
    return i


def botas():
    i = Icone()
    bota = [(44, 14), (80, 14), (80, 66), (112, 80), (114, 108), (38, 108), (38, 66)]
    i.forma([bota])
    i.forma([retangulo(40, 12, 84, 30)], ESCURO)                        # cano
    i.forma([[(34, 102), (116, 102), (116, 116), (34, 116)]], ESCURO)   # sola
    for y in (42, 54, 66):
        i.forma([grosso((50, y), (74, y), 3)], ESCURO, relevo=False, contorno=False)
    return i


def anel():
    i = Icone()
    i.forma([circulo(64, 78, 36)], CLARO, furos=[circulo(64, 78, 21)])
    i.forma([[(64, 14), (84, 34), (64, 54), (44, 34)]], BRILHO)         # pedra
    i.forma([[(64, 22), (74, 34), (64, 46), (54, 34)]], CLARO, relevo=False, contorno=False)
    return i


def brinco():
    i = Icone()
    i.forma([circulo(64, 28, 17)], CLARO, furos=[circulo(64, 28, 9)])      # argola
    i.forma([grosso((64, 44), (64, 66), 6)], CLARO)
    i.forma([[(64, 62), (86, 86), (64, 118), (42, 86)]], BRILHO)
    i.forma([[(64, 72), (76, 88), (64, 106), (52, 88)]], CLARO, relevo=False, contorno=False)
    return i


def escudo():
    i = Icone()
    i.forma([[(20, 18), (108, 18), (108, 66), (64, 116), (20, 66)]], ESCURO)
    i.forma([[(28, 26), (100, 26), (100, 63), (64, 106), (28, 63)]], CLARO, contorno=False)
    i.forma([grosso((64, 26), (64, 104), 6)], ESCURO, relevo=False, contorno=False)
    i.forma([grosso((28, 52), (100, 52), 6)], ESCURO, relevo=False, contorno=False)
    i.forma([circulo(64, 52, 13)], BRILHO)
    return i


def mochila():
    i = Icone()
    i.forma([[(44, 14), (84, 14), (92, 26), (36, 26)]], ESCURO)                      # alça de cima
    i.forma([[(30, 28), (98, 28), (106, 112), (22, 112)]])                           # corpo
    i.forma([[(36, 62), (92, 62), (96, 100), (32, 100)]], ESCURO)                    # bolso da frente
    i.forma([grosso((36, 72), (92, 72), 4)], CLARO, relevo=False, contorno=False)
    i.forma([retangulo(56, 58, 72, 72)], BRILHO)                                     # fivela
    i.forma([grosso((26, 40), (18, 96), 7)], ESCURO)                                 # alça do lado
    i.forma([grosso((102, 40), (110, 96), 7)], ESCURO)
    return i


def pergaminho():
    i = Icone()
    i.forma([retangulo(30, 24, 98, 104)])                                              # a folha
    i.forma([circulo(30, 28, 10), retangulo(20, 28, 40, 100), circulo(30, 100, 10)], ESCURO)   # rolo de cima/baixo (esquerda)
    i.forma([circulo(98, 28, 10), retangulo(88, 28, 108, 100), circulo(98, 100, 10)], ESCURO)  # rolo do outro lado
    for y in (44, 56, 68):
        i.forma([grosso((46, y), (82, y), 3.5)], ESCURO, relevo=False, contorno=False)  # linhas de texto
    i.forma([circulo(64, 88, 9)], BRILHO)                                               # selo
    return i


def acessorio():
    i = Icone()
    i.forma([grosso((22, 14), (64, 60), 5), grosso((106, 14), (64, 60), 5)], ESCURO)
    i.forma([circulo(64, 84, 28)], ESCURO)
    i.forma([circulo(64, 84, 21)], CLARO, contorno=False)
    i.forma([[(64, 68), (78, 84), (64, 100), (50, 84)]], BRILHO)
    i.forma([circulo(64, 58, 6)], CLARO)
    return i


if __name__ == "__main__":
    for nome, f in {"capacete": capacete, "colete": colete, "luvas": luvas, "capa": capa, "botas": botas,
                    "anel": anel, "brinco": brinco, "escudo": escudo, "acessorio": acessorio, "mochila": mochila, "pergaminho": pergaminho}.items():
        f().salvar(nome)
    print("ícones em", os.path.abspath(SAIDA))

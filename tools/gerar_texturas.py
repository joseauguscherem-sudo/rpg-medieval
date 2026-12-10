"""Gera as texturas pixel art da cidade (de graça, feitas por código).

Rodar:  python tools/gerar_texturas.py     (grava em assets/cidade/)
"""
import os
import random
from PIL import Image, ImageDraw

SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "cidade")
os.makedirs(SAIDA, exist_ok=True)
rng = random.Random(11)
N = 64


def varia(cor, d):
    j = rng.randint(-d, d)
    return tuple(max(0, min(255, c + j)) for c in cor)


def pedras():
    """Calçamento: células irregulares com rejunte escuro, repetível nas bordas."""
    pts = []
    for gy in range(6):
        for gx in range(6):
            pts.append(((gx + 0.5) * N / 6 + rng.uniform(-3.5, 3.5),
                        (gy + 0.5) * N / 6 + rng.uniform(-3.5, 3.5),
                        rng.choice([(158, 148, 128), (170, 160, 138), (140, 132, 118), (181, 171, 146)])))
    img = Image.new("RGB", (N, N))
    for y in range(N):
        for x in range(N):
            ds = []
            for px, py, cor in pts:
                dx = min(abs(x - px), N - abs(x - px))
                dy = min(abs(y - py), N - abs(y - py))
                ds.append(((dx * dx + dy * dy) ** 0.5, cor, px, py))
            ds.sort(key=lambda t: t[0])
            d1, cor, px, py = ds[0]
            if ds[1][0] - d1 < 1.5:
                img.putpixel((x, y), (92, 86, 76))
            else:
                luz = 12 if (y - py) < -2 else (-10 if (y - py) > 2 else 0)
                img.putpixel((x, y), varia(tuple(c + luz for c in cor), 4))
    return img


def grama():
    img = Image.new("RGB", (N, N))
    for y in range(N):
        for x in range(N):
            img.putpixel((x, y), varia(rng.choice([(111, 128, 62), (118, 136, 66), (104, 120, 60)]), 3))
    for _ in range(90):
        x, y = rng.randrange(N), rng.randrange(N)
        claro = rng.choice([(146, 160, 80), (162, 168, 92), (84, 100, 52)])
        for dy in range(rng.randint(2, 3)):
            img.putpixel((x, (y - dy) % N), claro)
        img.putpixel(((x + 1) % N, y), claro)
    return img


def parede():
    """Reboco claro com uma janela por bloco."""
    img = Image.new("RGB", (N, N))
    for y in range(N):
        for x in range(N):
            img.putpixel((x, y), varia((214, 205, 184), 5))
    d = ImageDraw.Draw(img)
    for _ in range(14):
        x, y = rng.randrange(N - 6), rng.randrange(N - 3)
        d.rectangle([x, y, x + rng.randint(3, 6), y + 2], fill=varia((190, 180, 160), 5))
    d.rectangle([22, 18, 41, 45], fill=(120, 108, 92))
    d.rectangle([25, 21, 38, 42], fill=(48, 62, 76))
    d.line([31, 21, 31, 42], fill=(120, 108, 92))
    d.line([25, 31, 38, 31], fill=(120, 108, 92))
    d.rectangle([20, 46, 43, 48], fill=(166, 154, 134))
    return img


def telhado():
    img = Image.new("RGB", (N, N), (110, 52, 36))
    d = ImageDraw.Draw(img)
    h, w = 8, 8
    for linha in range(N // h):
        off = (linha % 2) * (w // 2)
        for col in range(-1, N // w + 1):
            x, y = col * w + off, linha * h
            cor = rng.choice([(182, 99, 60), (166, 84, 52), (197, 118, 72), (152, 74, 48)])
            d.rectangle([x, y, x + w - 2, y + h - 3], fill=cor)
            d.rectangle([x + 1, y + h - 3, x + w - 3, y + h - 2], fill=tuple(int(c * 0.8) for c in cor))
            d.line([x, y, x + w - 2, y], fill=tuple(min(255, c + 28) for c in cor))
    return img


def ruido(cores, d=4, manchas=0, tons=()):
    img = Image.new("RGB", (N, N))
    for y in range(N):
        for x in range(N):
            img.putpixel((x, y), varia(rng.choice(cores), d))
    for _ in range(manchas):
        x, y = rng.randrange(N), rng.randrange(N)
        cor = rng.choice(tons)
        for dx in range(rng.randint(1, 4)):
            img.putpixel(((x + dx) % N, y), cor)
            if rng.random() < 0.5:
                img.putpixel(((x + dx) % N, (y + 1) % N), cor)
    return img


def terra():
    return ruido([(138, 110, 76), (146, 118, 82), (128, 102, 70)], 4, 70,
                 [(168, 142, 104), (104, 82, 56), (178, 160, 128)])


def folhas():
    return ruido([(62, 92, 44), (70, 102, 48), (54, 82, 40)], 5, 220,
                 [(106, 138, 58), (132, 158, 70), (36, 58, 30), (88, 118, 50)])


def rocha():
    return ruido([(108, 108, 112), (118, 116, 118), (98, 98, 104)], 5, 90,
                 [(140, 140, 142), (74, 74, 82), (128, 124, 116)])


def madeira():
    img = Image.new("RGB", (N, N))
    base = [(128, 88, 52), (140, 98, 58), (116, 78, 46), (134, 92, 54)]
    for tabua in range(4):
        cor = base[tabua]
        for y in range(tabua * 16, tabua * 16 + 16):
            for x in range(N):
                c = varia(cor, 3)
                if y % 16 == 0:
                    c = (70, 46, 28)
                img.putpixel((x, y), c)
        for _ in range(9):
            x, y = rng.randrange(N), tabua * 16 + rng.randint(3, 13)
            for dx in range(rng.randint(6, 18)):
                img.putpixel(((x + dx) % N, y), tuple(int(v * 0.8) for v in cor))
        prego = rng.randrange(N)
        img.putpixel((prego, tabua * 16 + 4), (60, 55, 50))
    return img


for nome, f in (("pedras", pedras), ("grama", grama), ("parede", parede), ("telhado", telhado),
                ("terra", terra), ("folhas", folhas), ("rocha", rocha), ("madeira", madeira)):
    f().save(os.path.join(SAIDA, nome + ".png"))
    print("ok", nome)

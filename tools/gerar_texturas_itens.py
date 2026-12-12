"""Gera as texturas dos itens e das armas (de graça, por código): aço, ferro, ouro, couro, tecido,
madeira, osso e gema. Cada material sai com três mapas que se repetem sem emenda (512x512):
  <nome>_cor.png    cor (cinza com detalhe: a cor do modelo é aplicada por cima)
  <nome>_normal.png relevo
  <nome>_rug.png    rugosidade (quanto mais claro, mais fosco)

Rodar:  python tools/gerar_texturas_itens.py     (grava em assets/texturas/itens/)
Veja docs/itens/texturas-itens.md.
"""
import os
import numpy as np
from PIL import Image

SAIDA = os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "texturas", "itens")
os.makedirs(SAIDA, exist_ok=True)
N = 512
rng = np.random.default_rng(2026)


def ruido(escala, oitavas=4, persistencia=0.5):
    """Ruído suave que se repete: soma de camadas de ruído interpolado."""
    total = np.zeros((N, N))
    amp = 1.0
    soma = 0.0
    for o in range(oitavas):
        p = max(2, int(N / escala) * (2 ** o))
        grade = rng.random((p, p))
        # interpolação bilinear com borda circular (repete)
        ys = np.linspace(0, p, N, endpoint=False)
        xs = np.linspace(0, p, N, endpoint=False)
        y0 = ys.astype(int) % p
        x0 = xs.astype(int) % p
        y1 = (y0 + 1) % p
        x1 = (x0 + 1) % p
        fy = (ys - np.floor(ys))[:, None]
        fx = (xs - np.floor(xs))[None, :]
        fy = fy * fy * (3 - 2 * fy)
        fx = fx * fx * (3 - 2 * fx)
        a = grade[y0][:, x0]
        b = grade[y0][:, x1]
        c = grade[y1][:, x0]
        d = grade[y1][:, x1]
        total += amp * (a * (1 - fx) * (1 - fy) + b * fx * (1 - fy) + c * (1 - fx) * fy + d * fx * fy)
        soma += amp
        amp *= persistencia
    return total / soma


def norm(a):
    a = a - a.min()
    return a / max(1e-6, a.max())


def listras(comprimento, largura, intensidade):
    """Riscos finos numa direção (aço escovado)."""
    base = rng.random((N, 1))
    base = np.repeat(base, N, axis=1)
    suave = ruido(largura, 2)
    return (base * 0.5 + suave * 0.5) * intensidade


def normal_de(altura, forca=2.0):
    gy, gx = np.gradient(altura)
    nx = -gx * forca * N * 0.05
    ny = -gy * forca * N * 0.05
    nz = np.ones_like(altura)
    n = np.sqrt(nx * nx + ny * ny + nz * nz)
    img = np.stack([(nx / n * 0.5 + 0.5), (ny / n * 0.5 + 0.5), (nz / n * 0.5 + 0.5)], axis=-1)
    return (img * 255).astype(np.uint8)


def gravar(nome, cor, altura, rug, forca_normal=2.0):
    cor = np.clip(cor, 0, 1)
    Image.fromarray((np.stack([cor] * 3, axis=-1) * 255).astype(np.uint8)).save(os.path.join(SAIDA, nome + "_cor.png"))
    Image.fromarray(normal_de(altura, forca_normal)).save(os.path.join(SAIDA, nome + "_normal.png"))
    Image.fromarray((np.clip(rug, 0, 1) * 255).astype(np.uint8)).save(os.path.join(SAIDA, nome + "_rug.png"))


def aco():
    """Aço escovado, com riscos e manchinhas de uso."""
    riscos = listras(1, 3, 1.0)
    fino = ruido(6, 3)
    manchas = ruido(40, 3)
    altura = riscos * 0.12 + fino * 0.05
    cor = 0.74 + (riscos - 0.5) * 0.12 + (fino - 0.5) * 0.08 - norm(manchas) * 0.14
    rug = 0.24 + riscos * 0.12 + norm(manchas) * 0.2
    gravar("aco", cor, altura, rug, 0.8)


def ferro():
    """Ferro batido: marcas de martelo e pontos de ferrugem."""
    martelo = ruido(20, 3)
    pit = ruido(4, 2) ** 3
    ferrugem = norm(ruido(60, 4)) ** 2.2
    altura = martelo * 0.3 + pit * 0.12
    cor = 0.54 + (martelo - 0.5) * 0.22 - pit * 0.12 - ferrugem * 0.08
    rug = 0.5 + martelo * 0.2 + ferrugem * 0.15
    gravar("ferro", cor, altura, rug, 1.2)


def ouro():
    """Ouro/bronze polido, com desgaste nas quinas e arranhões."""
    suave = ruido(60, 3)
    arranhao = np.maximum(0, ruido(3, 2) - 0.62) * 2.2
    cor = 0.86 + (suave - 0.5) * 0.22 - arranhao * 0.2
    rug = 0.16 + suave * 0.14 + arranhao * 0.4
    gravar("ouro", cor, suave * 0.25 + arranhao * 0.2, rug, 0.8)


def couro():
    """Couro com poros e dobras."""
    # células (poros): distância ao ponto mais próximo
    pts = rng.random((900, 2)) * N
    gy, gx = np.mgrid[0:N, 0:N]
    d = np.full((N, N), 1e9)
    for px, py in pts:
        dx = np.minimum(np.abs(gx - px), N - np.abs(gx - px))
        dy = np.minimum(np.abs(gy - py), N - np.abs(gy - py))
        d = np.minimum(d, dx * dx + dy * dy)
    celula = norm(np.sqrt(d))
    dobras = ruido(70, 3)
    altura = (1 - celula) * 0.5 + dobras * 0.5
    cor = 0.62 + (dobras - 0.5) * 0.35 - (celula) * 0.16
    rug = 0.62 + celula * 0.2 + (1 - dobras) * 0.1
    gravar("couro", cor, altura, rug, 2.0)


def tecido():
    """Trama de pano: fios na horizontal e na vertical, com pelinho."""
    gy, gx = np.mgrid[0:N, 0:N]
    fio = 16
    h = 0.5 + 0.5 * np.sin(gx / fio * 2 * np.pi)
    v = 0.5 + 0.5 * np.sin(gy / fio * 2 * np.pi)
    xadrez = ((gx // fio + gy // fio) % 2)
    trama = np.where(xadrez == 0, h, v)
    irregular = ruido(8, 3)
    altura = trama * 0.55 + irregular * 0.3
    cor = 0.7 + (trama - 0.5) * 0.3 + (irregular - 0.5) * 0.2
    rug = 0.82 + irregular * 0.12
    gravar("tecido", cor, altura, rug, 2.0)


def madeira():
    """Madeira com veios compridos."""
    gy, gx = np.mgrid[0:N, 0:N]
    deform = ruido(90, 3) * 12 + ruido(25, 3) * 3
    veio = 0.5 + 0.5 * np.sin((gx + deform * 4) / 9.0)
    nos = ruido(120, 2)
    poros = ruido(2.5, 2)
    altura = veio * 0.5 + poros * 0.25
    cor = 0.58 + (veio - 0.5) * 0.28 - (nos - 0.5) * 0.1 + (poros - 0.5) * 0.08
    rug = 0.68 + veio * 0.1 + poros * 0.1
    gravar("madeira", cor, altura, rug, 1.6)


def osso():
    """Osso/marfim: manchas e rachadurinhas."""
    mancha = ruido(50, 4)
    racha = np.maximum(0, 0.5 - np.abs(ruido(18, 4) - 0.5)) * 2.0
    racha = (racha > 0.88).astype(float) * 0.6
    cor = 0.9 + (mancha - 0.5) * 0.18 - racha * 0.45
    rug = 0.5 + mancha * 0.25
    gravar("osso", cor, mancha * 0.2 - racha * 0.4, rug, 1.0)


def gema():
    """Gema/cristal: facetas por células grandes, bem lisas."""
    pts = rng.random((26, 2)) * N
    gy, gx = np.mgrid[0:N, 0:N]
    melhor = np.full((N, N), 1e9)
    idx = np.zeros((N, N), dtype=int)
    for i, (px, py) in enumerate(pts):
        dx = np.minimum(np.abs(gx - px), N - np.abs(gx - px))
        dy = np.minimum(np.abs(gy - py), N - np.abs(gy - py))
        d = dx * dx + dy * dy
        menor = d < melhor
        melhor = np.where(menor, d, melhor)
        idx = np.where(menor, i, idx)
    tom = rng.random(26)[idx]
    cor = 0.55 + tom * 0.45
    borda = norm(np.sqrt(melhor))
    rug = 0.08 + (1 - borda) * 0.1
    gravar("gema", cor, tom * 0.6 + borda * 0.2, rug, 2.5)


if __name__ == "__main__":
    for f in (aco, ferro, ouro, couro, tecido, madeira, osso, gema):
        f()
        print("ok", f.__name__)

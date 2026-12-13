"""Recorta o personagem principal (o grande da frente) de cada prancha do bestiário, com fundo liso, pra mandar pro Meshy.

    python tools/meshy/recortar.py <pasta com as 24 pranchas PNG> <pasta de saída>

Acha o bicho pela diferença pro fundo liso, separa as figuras por vãos de colunas vazias e fica com a maior. Escreve <id>.jpg (até 1024 px).
"""
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "texturas"))
from candidatas import mascara_bicho  # noqa: E402

IDS = {"01": "sapo", "02": "lobo", "03": "lobisomem", "04": "dragao_fogo", "05": "dragao_gelo", "06": "dragao_raio", "07": "dragao_veneno",
       "08": "ignarok", "09": "lobo_alfa", "10": "lobo_geada", "11": "lobo_peconha", "12": "lobo_trovao", "13": "espirito_agua",
       "14": "arvore_ancia", "15": "salamandra", "16": "bandido_espada", "17": "bandido_arco", "18": "capitao", "19": "elfo_assassino",
       "20": "elfo_arcanista", "21": "ogro_esmagador", "22": "ogro_arremessador", "23": "cultista", "24": "brasa_bruto"}


# pranchas em que a figura menor encosta na grande: retângulos (x0, y0, x1, y1) em pixels da prancha original (1536x1024) pintados de fundo
APAGAR = {"02": [(830, 0, 1536, 1024)], "04": [(790, 20, 1536, 290)], "05": [(840, 440, 1536, 840)], "07": [(0, 712, 1536, 1024)],
          "08": [(1340, 520, 1536, 760)]}


def componentes(m, reducao=4, dilata=5):
    """Rotula as figuras (componentes conectados) numa versão reduzida da máscara. Devolve o mapa de rótulos no tamanho original."""
    pequeno = Image.fromarray((m * 255).astype(np.uint8)).resize((m.shape[1] // reducao, m.shape[0] // reducao), Image.BOX)
    pequeno = pequeno.point(lambda v: 255 if v > 40 else 0).filter(ImageFilter.MaxFilter(dilata))
    g = np.asarray(pequeno) > 0
    rot = np.zeros(g.shape, dtype=np.int32)
    n = 0
    H, W = g.shape
    for y0 in range(H):
        for x0 in range(W):
            if g[y0, x0] and rot[y0, x0] == 0:
                n += 1
                pilha = [(y0, x0)]
                rot[y0, x0] = n
                while pilha:
                    y, x = pilha.pop()
                    for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
                        yy, xx = y + dy, x + dx
                        if 0 <= yy < H and 0 <= xx < W and g[yy, xx] and rot[yy, xx] == 0:
                            rot[yy, xx] = n
                            pilha.append((yy, xx))
    grande = np.asarray(Image.fromarray(rot.astype(np.int32), mode="I").resize((m.shape[1], m.shape[0]), Image.NEAREST))
    return grande, n


def recortar(im):
    m = mascara_bicho(im)
    rot, n = componentes(m)
    areas = [(rot == k).sum() for k in range(1, n + 1)]
    k = 1 + int(np.argmax(areas))                      # a figura maior é o personagem principal
    fig = rot == k
    ys, xs = np.where(fig)
    mg = 28
    x0, y0, x1, y1 = max(0, xs.min() - mg), max(0, ys.min() - mg), min(im.width, xs.max() + mg), min(im.height, ys.max() + mg)
    fundo = tuple(int(v) for v in np.median(np.asarray(im)[:12].reshape(-1, 3), axis=0))
    a = np.asarray(im).copy()
    outras = (rot != k) & (rot != 0)                   # apaga as outras figuras que cairam dentro da caixa
    a[outras] = fundo
    rec = Image.fromarray(a).crop((x0, y0, x1, y1))
    lado = max(rec.size)
    tela = Image.new("RGB", (lado, lado), fundo)
    tela.paste(rec, ((lado - rec.width) // 2, (lado - rec.height) // 2))
    return tela.resize((1024, 1024), Image.LANCZOS) if lado > 1024 else tela


if __name__ == "__main__":
    pasta, saida = sys.argv[1], sys.argv[2]
    os.makedirs(saida, exist_ok=True)
    for n in sorted(os.listdir(pasta)):
        if n.lower().endswith(".png") and n[:2] in IDS:
            im = Image.open(os.path.join(pasta, n)).convert("RGB")
            if n[:2] in APAGAR:
                fundo = tuple(int(v) for v in np.median(np.asarray(im)[:12].reshape(-1, 3), axis=0))
                for x0, y0, x1, y1 in APAGAR[n[:2]]:
                    im.paste(fundo, (x0, y0, x1, y1))
            recortar(im).save(os.path.join(saida, IDS[n[:2]] + ".jpg"), quality=92)
            print("ok", IDS[n[:2]])

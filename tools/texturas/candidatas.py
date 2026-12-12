"""Acha, em cada prancha do bestiário, recortes só de "bicho" (sem fundo) cheios de detalhe: são os candidatos a textura.

    python tools/texturas/candidatas.py <pasta com as 24 pranchas> <pasta de saída>

Escreve uma folha de conferência por 8 pranchas (cada linha = uma prancha, colunas = recortes numerados) e candidatas.json com as caixas.
Depois `bestiario.py` escolhe os recortes pelo número (ver ZONAS lá).
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

TAM = 160
PASSO = 20


def mascara_bicho(im):
    """True onde NÃO é o fundo liso das pranchas (cinza-marrom). Erode pra ficar longe da borda."""
    a = np.asarray(im.convert("RGB"), dtype=float)
    borda = np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3), a[:, :12].reshape(-1, 3), a[:, -12:].reshape(-1, 3)])
    fundo = np.median(borda, axis=0)
    suave = np.asarray(im.convert("RGB").filter(ImageFilter.GaussianBlur(6)), dtype=float)
    dif = np.linalg.norm(suave - fundo, axis=2)
    local = np.asarray(im.convert("L").filter(ImageFilter.FIND_EDGES), dtype=float)
    m = (dif > 24) | (np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(3)), dtype=float) < 70)
    return m


def candidatas(im, n=4):
    m = mascara_bicho(im)
    g = np.asarray(im.convert("L"), dtype=float)
    alto = g - np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(5)), dtype=float)
    H, W = g.shape
    # soma acumulada pra cobertura rápida
    integ = np.pad(m.astype(np.int64).cumsum(0).cumsum(1), ((1, 0), (1, 0)))
    achados = []
    for y in range(0, H - TAM, PASSO):
        for x in range(0, W - TAM, PASSO):
            cob = (integ[y + TAM, x + TAM] - integ[y, x + TAM] - integ[y + TAM, x] + integ[y, x]) / TAM ** 2
            if cob < 0.92:
                continue
            det = alto[y:y + TAM, x:x + TAM].std()
            cor = np.asarray(im.convert("RGB"), dtype=float)[y:y + TAM, x:x + TAM].reshape(-1, 3).mean(axis=0)
            achados.append((det, x, y, cor))
    achados.sort(key=lambda t: -t[0])
    escolhidos = []
    for det, x, y, cor in achados:
        if all(abs(x - e[1]) > TAM * 0.9 or abs(y - e[2]) > TAM * 0.9 for e in escolhidos) and \
                all(np.linalg.norm(cor - e[3]) > 14 for e in escolhidos):
            escolhidos.append((det, x, y, cor))
        if len(escolhidos) == n:
            break
    return escolhidos


if __name__ == "__main__":
    pasta, saida = sys.argv[1], sys.argv[2]
    os.makedirs(saida, exist_ok=True)
    nomes = sorted(n for n in os.listdir(pasta) if n.lower().endswith(".png") and n[:2].isdigit())
    tudo = {}
    for lote in range(0, len(nomes), 8):
        sub = nomes[lote:lote + 8]
        folha = Image.new("RGB", (TAM * 5 + 60, (TAM + 4) * len(sub)), (30, 30, 30))
        d = ImageDraw.Draw(folha)
        for r, n in enumerate(sub):
            im = Image.open(os.path.join(pasta, n)).convert("RGB")
            ach = candidatas(im, 5)
            tudo[n[:2]] = [{"x": int(x), "y": int(y), "detalhe": round(float(det), 1)} for det, x, y, _ in ach]
            d.text((4, r * (TAM + 4) + 4), n[:2], fill=(255, 255, 0))
            for c, (det, x, y, _) in enumerate(ach):
                folha.paste(im.crop((x, y, x + TAM, y + TAM)), (60 + c * TAM, r * (TAM + 4)))
                d.text((64 + c * TAM, r * (TAM + 4) + 4), str(c), fill=(255, 255, 0))
        folha.save(os.path.join(saida, "folha_%d.png" % (lote // 8)))
    json.dump(tudo, open(os.path.join(saida, "candidatas.json"), "w"), indent=1)
    print("ok", {k: len(v) for k, v in tudo.items()})

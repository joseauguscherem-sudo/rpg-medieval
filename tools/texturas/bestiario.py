"""Texturas do bestiário: recortes das pranchas (arte do José) viram texturas repetíveis de 256 px com mapa de relevo.

    python tools/texturas/bestiario.py <pasta das 24 pranchas> <pasta de saída, ex.: assets/3d/texturas/bestiario>

Cada zona (pele de sapo, pelo, escama de fogo, pano rasgado, ferrugem, pedra...) vem de um recorte de uma prancha:
(prancha, número do candidato de candidatas.py) ou uma caixa manual (x, y, lado). O recorte é redimensionado, perde a luz que a
prancha pintou (divide pelo borrão grande), vira repetível (mistura com a cópia deslocada) e ganha tinta. O relevo (normal) sai
da luminância. Escreve <zona>.png, <zona>_n.png e texturas.json (tamanho do ladrilho em metros, rugosidade, metal).
"""
import json
import os
import sys

import numpy as np
from PIL import Image, ImageFilter

LADO = 256
CAND = None

# nome: prancha, recorte (índice de candidata ou (x, y, lado)), tinta RGB, ladrilho (m), rugosidade, metal, relevo
ZONAS = {
    "pele_sapo": ("01", 1, (1.0, 1.0, 1.0), 0.8, 0.55, 0.0, 2.2),
    "musgo_folhas": ("01", 0, (1.0, 1.0, 1.0), 0.6, 0.85, 0.0, 3.0),
    "pelo_lobo": ("09", 0, (0.74, 0.74, 0.78), 0.55, 0.95, 0.0, 2.4),
    "pelo_lobo_liso": ("09", 2, (1.0, 1.0, 1.0), 0.6, 0.9, 0.0, 1.6),
    "pelo_alfa": ("09", 3, (1.0, 1.0, 1.0), 0.6, 0.95, 0.0, 2.2),
    "pelo_peconha": ("11", 1, (1.0, 1.0, 1.0), 0.55, 0.95, 0.0, 2.4),
    "pelo_trovao": ("12", 1, (1.0, 1.0, 1.0), 0.6, 0.8, 0.0, 1.4),
    "pelo_geada": ("10", (200, 250, 170), (1.0, 1.0, 1.0), 0.55, 0.95, 0.0, 2.4),
    "pele_lobisomem": ("03", 1, (1.0, 1.0, 1.0), 0.7, 0.7, 0.0, 2.0),
    "escama_fogo": ("04", 2, (1.0, 1.0, 1.0), 0.6, 0.7, 0.1, 3.2),
    "cristal_brasa": ("04", 0, (1.0, 1.0, 1.0), 0.45, 0.45, 0.0, 3.0),
    "escama_salamandra": ("15", 3, (1.0, 1.0, 1.0), 0.6, 0.6, 0.1, 3.0),
    "brasa_viva": ("15", 1, (1.0, 1.0, 1.0), 0.5, 0.5, 0.0, 2.5),
    "pena_raio": ("06", 0, (1.0, 1.0, 1.0), 0.5, 0.55, 0.0, 3.0),
    "membrana_raio": ("06", 1, (1.0, 1.0, 1.0), 0.8, 0.5, 0.0, 1.5),
    "escama_veneno": ("07", 1, (1.0, 1.0, 1.0), 0.6, 0.55, 0.0, 3.0),
    "barriga_veneno": ("07", 2, (1.0, 1.0, 1.0), 0.6, 0.5, 0.0, 2.6),
    "escama_ignarok": ("08", 0, (1.0, 1.0, 1.0), 0.7, 0.75, 0.0, 3.4),
    "espirito_agua": ("13", 0, (1.0, 1.0, 1.0), 0.7, 0.35, 0.0, 1.5),
    "veu_agua": ("13", 1, (1.0, 1.0, 1.0), 0.8, 0.3, 0.0, 1.2),
    "casca_anciao": ("14", 0, (1.0, 1.0, 1.0), 0.7, 0.9, 0.0, 3.4),
    "casca_oca": ("14", 2, (1.0, 1.0, 1.0), 0.7, 0.9, 0.0, 3.0),
    "metal_ferrugem": ("16", 0, (1.0, 1.0, 1.0), 0.5, 0.6, 0.45, 2.8),
    "couro_cintos": ("16", 1, (1.0, 1.0, 1.0), 0.5, 0.75, 0.0, 2.6),
    "pano_surrado": ("16", 2, (1.0, 1.0, 1.0), 0.6, 0.95, 0.0, 2.4),
    "pano_negro": ("17", 0, (1.0, 1.0, 1.0), 0.6, 0.95, 0.0, 2.2),
    "pano_oliva": ("18", 2, (1.0, 1.0, 1.0), 0.6, 0.9, 0.0, 2.2),
    "pano_rasgado": ("18", 3, (1.0, 1.0, 1.0), 0.6, 0.95, 0.0, 2.6),
    "tiras_elfo": ("19", 1, (1.0, 1.0, 1.0), 0.55, 0.9, 0.0, 2.6),
    "espinhos_elfo": ("19", 0, (1.0, 1.0, 1.0), 0.55, 0.85, 0.0, 3.0),
    "folhas_arcanista": ("20", 0, (1.0, 1.0, 1.0), 0.5, 0.7, 0.2, 3.0),
    "manto_arcanista": ("20", 1, (1.0, 1.0, 1.0), 0.6, 0.9, 0.0, 2.0),
    "pedra_ogro": ("21", 0, (1.0, 1.0, 1.0), 0.8, 0.9, 0.0, 3.4),
    "pele_ogro": ("21", 3, (1.0, 1.0, 1.0), 0.8, 0.85, 0.0, 2.4),
    "trapo_ogro": ("21", 2, (1.0, 1.0, 1.0), 0.55, 0.95, 0.0, 2.4),
    "pele_magra": ("22", 1, (1.0, 1.0, 1.0), 0.7, 0.8, 0.0, 1.8),
    "habito_cultista": ("23", 2, (1.0, 1.0, 1.0), 0.6, 0.9, 0.0, 2.4),
    "pedra_brasa": ("24", 2, (1.0, 1.0, 1.0), 0.8, 0.85, 0.0, 3.4),
    "casca_brasa": ("24", 1, (1.0, 1.0, 1.0), 0.7, 0.8, 0.0, 3.0),
    "corrente_ferro": ("24", 3, (1.0, 1.0, 1.0), 0.5, 0.55, 0.5, 2.8),
}


def blur_periodico(a, sigma):
    """Borrão gaussiano que repete nas bordas (vale pra textura de ladrilho), por FFT."""
    h, w = a.shape[:2]
    fy = np.fft.fftfreq(h)[:, None]
    fx = np.fft.fftfreq(w)[None, :]
    kern = np.exp(-2 * (np.pi ** 2) * (sigma ** 2) * (fx ** 2 + fy ** 2))
    out = np.empty_like(a)
    for c in range(a.shape[2]):
        out[..., c] = np.real(np.fft.ifft2(np.fft.fft2(a[..., c]) * kern))
    return out


def repetivel(a):
    """Mistura a imagem com ela mesma deslocada meio ladrilho: as bordas passam a casar."""
    h, w = a.shape[:2]
    desl = np.roll(np.roll(a, h // 2, 0), w // 2, 1)
    wy = np.sin(np.pi * (np.arange(h) + 0.5) / h) ** 2
    wx = np.sin(np.pi * (np.arange(w) + 0.5) / w) ** 2
    m = (wy[:, None] * wx[None, :])[..., None]
    return a * m + desl * (1 - m)


def mascara_fundo(im):
    """True onde é o fundo liso da prancha (cinza-marrom), pra não entrar na textura."""
    a = np.asarray(im.convert("RGB"), dtype=float)
    borda = np.concatenate([a[:12].reshape(-1, 3), a[-12:].reshape(-1, 3), a[:, :12].reshape(-1, 3), a[:, -12:].reshape(-1, 3)])
    fundo = np.median(borda, axis=0)
    suave = np.asarray(im.convert("RGB").filter(ImageFilter.GaussianBlur(2)), dtype=float)
    local = np.asarray(im.convert("L").filter(ImageFilter.GaussianBlur(3)), dtype=float)
    parecido = np.linalg.norm(suave - fundo, axis=2) < 30
    alto = np.abs(np.asarray(im.convert("L"), dtype=float) - local) < 5          # liso (sem detalhe)
    m = parecido & alto & (local > 70)
    return np.asarray(Image.fromarray((m * 255).astype(np.uint8)).filter(ImageFilter.MaxFilter(5))) > 0


def preencher(a, fundo, semente=1):
    """Troca os pontos de fundo pela textura vizinha (espalhada ponto a ponto) e devolve o detalhe fino por cima: sem blocos."""
    if not fundo.any() or (~fundo).sum() < 200:
        return a
    out = a.copy()
    ok = ~fundo
    for _ in range(80):
        if ok.all():
            break
        acc = np.zeros_like(out)
        cnt = np.zeros(ok.shape)
        for dy, dx in ((1, 0), (-1, 0), (0, 1), (0, -1)):
            acc += np.roll(np.roll(out * ok[..., None], dy, 0), dx, 1)
            cnt += np.roll(np.roll(ok.astype(float), dy, 0), dx, 1)
        novo = (cnt > 0) & ~ok
        out[novo] = (acc / np.maximum(cnt, 1)[..., None])[novo]
        ok = ok | novo
    alto = a - blur_periodico(a, 3.0)
    rng = np.random.default_rng(semente)
    deslocado = np.roll(np.roll(alto, int(rng.integers(20, 200)), 0), int(rng.integers(20, 200)), 1)
    out[fundo] = np.clip(out[fundo] + deslocado[fundo] * 0.9, 0, 1)
    return out


def fazer(prancha_im, caixa, tinta, relevo, mascara=None):
    x, y, lado = caixa
    rec = prancha_im.crop((x, y, x + lado, y + lado)).resize((LADO, LADO), Image.LANCZOS)
    a = np.asarray(rec, dtype=float) / 255.0
    if mascara is not None:
        mc = Image.fromarray((mascara[y:y + lado, x:x + lado] * 255).astype(np.uint8)).resize((LADO, LADO), Image.NEAREST)
        a = preencher(a, np.asarray(mc) > 0, semente=x + y)
    a = repetivel(a)
    # tira a luz pintada na prancha: divide pelo borrão largo e devolve a cor média
    baixa = blur_periodico(a, LADO / 5.0)
    media = a.mean(axis=(0, 1))
    a = a / (baixa + 0.04) * (baixa.mean(axis=(0, 1)) * 0.0 + media)
    a = np.clip(a * 0.92, 0, 1)
    luz = float(a @ np.array([0.3, 0.55, 0.15]) @ np.ones(LADO) @ np.ones(LADO)) / LADO ** 2 if False else float((a @ np.array([0.3, 0.55, 0.15])).mean())
    if luz < 0.2:
        a = np.clip(a * min(2.2, 0.2 / max(luz, 0.02)), 0, 1)
    # clima de terror: tira cor viva, aumenta o contraste e escurece as frestas (sujeira onde o relevo afunda)
    cinza = (a @ np.array([0.3, 0.55, 0.15]))[..., None]
    a = cinza + (a - cinza) * 0.8
    m = a.mean(axis=(0, 1))
    a = np.clip(m + (a - m) * 1.3, 0, 1) * 0.86
    cav = (cinza[..., 0] - cinza[..., 0].min()) / max(1e-6, np.ptp(cinza[..., 0]))
    a = a * (0.55 + 0.75 * cav)[..., None]
    a = np.clip(a, 0, 1) * np.array(tinta)
    # relevo: altura = luminância (com um pouco do detalhe fino realçado)
    lum = a @ np.array([0.3, 0.55, 0.15])
    h = lum + 0.5 * (lum - blur_periodico(lum[..., None], 2.0)[..., 0])
    gx = (np.roll(h, -1, 1) - np.roll(h, 1, 1)) * 0.5
    gy = (np.roll(h, -1, 0) - np.roll(h, 1, 0)) * 0.5
    nx, ny = -gx * relevo * 5.5, gy * relevo * 5.5
    nz = np.ones_like(nx)
    n = np.stack([nx, ny, nz], axis=-1)
    n /= np.linalg.norm(n, axis=-1, keepdims=True)
    return Image.fromarray((np.clip(a, 0, 1) * 255).astype(np.uint8)), Image.fromarray(((n * 0.5 + 0.5) * 255).astype(np.uint8))


if __name__ == "__main__":
    pasta, saida = sys.argv[1], sys.argv[2]
    cand = json.load(open(os.path.join(os.path.dirname(os.path.abspath(__file__)), "candidatas_pranchas.json")))
    os.makedirs(saida, exist_ok=True)
    pranchas = {n[:2]: os.path.join(pasta, n) for n in os.listdir(pasta) if n.lower().endswith(".png") and n[:2].isdigit()}
    meta = {}
    mascaras = {}
    for nome, (pr, rec, tinta, ladrilho, rug, metal, relevo) in ZONAS.items():
        im = Image.open(pranchas[pr]).convert("RGB")
        if isinstance(rec, int):
            c = cand[pr][rec]
            caixa = (c["x"], c["y"], 160)
        else:
            caixa = rec
        if pr not in mascaras:
            mascaras[pr] = mascara_fundo(im)
        alb, nor = fazer(im, caixa, tinta, relevo, mascaras[pr])
        alb.save(os.path.join(saida, nome + ".png"), optimize=True)
        nor.save(os.path.join(saida, nome + "_n.png"), optimize=True)
        meta[nome] = {"ladrilho": ladrilho, "rugosidade": rug, "metal": metal, "prancha": pr}
    json.dump(meta, open(os.path.join(saida, "texturas.json"), "w"), indent=1)
    print("texturas:", len(meta))

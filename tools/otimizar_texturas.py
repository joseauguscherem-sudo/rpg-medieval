"""Ajusta como a Godot importa as texturas 3D: compressão de vídeo (VRAM) e mipmaps.

Por padrão a Godot importa PNG sem compressão e sem mipmaps (o ajuste só muda sozinho quando alguém abre
a textura no editor). Sem compressão, cada textura de 1K ocupa 4 a 5 MB na placa de vídeo; comprimida
(BC7) ocupa 1 a 1,3 MB e carrega mais rápido. Sem mipmaps, a textura cintila de longe e a placa lê mais memória.

Mexe só nos arquivos `.import` de assets/3d/ e assets/texturas/. Não toca em assets/cidade/ (lidas por código
como imagem) nem em assets/interface/ (ícones 2D). Depois de rodar: `Godot --headless --import --path .`

Rodar:  python tools/otimizar_texturas.py            (aplica)
        python tools/otimizar_texturas.py --ver      (só conta o que mudaria)
"""
import os
import re
import sys

RAIZ = os.path.normpath(os.path.join(os.path.dirname(os.path.abspath(__file__)), ".."))
PASTAS = ("assets/3d", "assets/texturas")
SO_VER = "--ver" in sys.argv

mudou = 0
total = 0
for pasta, dirs, nomes in os.walk(RAIZ):
    rel = os.path.relpath(pasta, RAIZ).replace("\\", "/")
    if not rel.startswith(PASTAS):
        continue
    for nome in nomes:
        if not nome.endswith((".png.import", ".jpg.import")):
            continue
        total += 1
        caminho = os.path.join(pasta, nome)
        with open(caminho, encoding="utf-8", newline="") as f:
            texto = f.read()
        novo = texto
        for chave, valor in (("compress/mode", "2"), ("compress/high_quality", "true"), ("mipmaps/generate", "true")):
            novo = re.sub(r"^%s=.*$" % re.escape(chave), "%s=%s" % (chave, valor), novo, flags=re.M)
        if novo != texto:
            mudou += 1
            if not SO_VER:
                with open(caminho, "w", encoding="utf-8", newline="") as f:
                    f.write(novo)
print("%d texturas, %d %s" % (total, mudou, "mudariam" if SO_VER else "ajustadas"))

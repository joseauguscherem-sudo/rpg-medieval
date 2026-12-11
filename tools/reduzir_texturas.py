"""Reduz as texturas (soltas ou dentro de .glb) pra no máximo 1024 px.
Uso: python tools/reduzir_texturas.py arquivo ..."""
import io, json, struct, sys
from PIL import Image

LADO = 1024

def menor(dados: bytes) -> bytes:
    img = Image.open(io.BytesIO(dados))
    if max(img.size) <= LADO:
        return dados
    formato = img.format
    img = img.resize((max(1, img.width * LADO // max(img.size)), max(1, img.height * LADO // max(img.size))), Image.LANCZOS)
    saida = io.BytesIO()
    img.save(saida, formato, optimize=True, **({"quality": 90} if formato == "JPEG" else {}))
    return saida.getvalue()

def glb(caminho: str) -> None:
    b = open(caminho, "rb").read()
    tam_json = struct.unpack("<I", b[12:16])[0]
    j = json.loads(b[20:20 + tam_json])
    ini = 20 + tam_json
    tam_bin = struct.unpack("<I", b[ini:ini + 4])[0]
    binario = b[ini + 8:ini + 8 + tam_bin]
    vistas = [binario[v.get("byteOffset", 0):v.get("byteOffset", 0) + v["byteLength"]] for v in j["bufferViews"]]
    for imagem in j.get("images", []):
        if "bufferView" in imagem:
            vistas[imagem["bufferView"]] = menor(vistas[imagem["bufferView"]])
    novo = bytearray()
    for v, dados in zip(j["bufferViews"], vistas):
        while len(novo) % 4:
            novo.append(0)
        v["byteOffset"] = len(novo)
        v["byteLength"] = len(dados)
        novo += dados
    while len(novo) % 4:
        novo.append(0)
    j["buffers"][0]["byteLength"] = len(novo)
    texto = json.dumps(j, separators=(",", ":")).encode()
    texto += b" " * (-len(texto) % 4)
    total = 12 + 8 + len(texto) + 8 + len(novo)
    with open(caminho, "wb") as f:
        f.write(struct.pack("<4sII", b"glTF", 2, total))
        f.write(struct.pack("<I4s", len(texto), b"JSON") + texto)
        f.write(struct.pack("<I4s", len(novo), b"BIN\0") + bytes(novo))

for c in sys.argv[1:]:
    if c.lower().endswith(".glb"):
        glb(c)
    else:
        dados = open(c, "rb").read()
        open(c, "wb").write(menor(dados))

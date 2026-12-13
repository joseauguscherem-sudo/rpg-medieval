"""Gera um monstro no Meshy pelo caminho que o José usou no dragão do gelo: texto -> IMAGEM (conceito) -> 3D.

    set MESHY_API_KEY=msy_...      (nunca em arquivo)
    python tools/meshy/gerar_via_imagem.py dragao_fogo "descrição em inglês do monstro de corpo inteiro"

Passos: text-to-image (nano-banana, ~3 créditos) -> image-to-3d com essa imagem (PBR 2K, 30 mil faces, ~30 créditos) -> baixa em
entregas/inimigos/<id>.glb e guarda o conceito em entregas/inimigos/recortes/<id>_conceito.jpg. Depois: tools/meshy/integrar_tudo.py <id>.
"""
import os
import sys
import time
import urllib.request

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
from gerar import PASTA, TAREFAS, baixar, chamar, registro, salvar_registro  # noqa: E402

API = "https://api.meshy.ai/openapi/v2/"


def esperar(chave, tarefa, rotulo):
    while True:
        t = chamar("GET", TAREFAS + "/" + tarefa, chave)
        st = t.get("status")
        print(rotulo, ":", st, t.get("progress", ""), flush=True)
        if st == "SUCCEEDED":
            return t
        if st in ("FAILED", "CANCELED"):
            raise SystemExit("falhou: %s" % (t.get("task_error") or ""))
        time.sleep(10)


if __name__ == "__main__":
    id_, prompt = sys.argv[1], sys.argv[2]
    chave = os.environ.get("MESHY_API_KEY", "")
    if not chave:
        raise SystemExit("faltou a variável de ambiente MESHY_API_KEY")
    reg = registro()
    e = reg.get(id_, {})
    if not e.get("imagem"):
        d = chamar("POST", API + "text-to-image", chave, {"ai_model": "nano-banana", "prompt": prompt, "aspect_ratio": "1:1", "background": "transparent"})
        e = reg[id_] = {"imagem": d.get("id") or d.get("result"), "status": "imagem"}
        salvar_registro(reg)
    img = esperar(chave, e["imagem"], id_ + " imagem")
    url = img["output"]["image_urls"][0]
    os.makedirs(os.path.join(PASTA, "recortes"), exist_ok=True)
    urllib.request.urlretrieve(url, os.path.join(PASTA, "recortes", id_ + "_conceito.png"))
    if not e.get("id"):
        d = chamar("POST", API + "image-to-3d", chave, {"input_task_id": e["imagem"], "ai_model": "meshy-7.5", "texture_model": "meshy-7", "enable_pbr": True,
                                                         "texture_resolution": "2k", "should_remesh": True, "target_polycount": 30000, "target_formats": ["glb"]})
        e["id"] = d.get("id") or d.get("result")
        e["status"] = "3d"
        salvar_registro(reg)
    t = esperar(chave, e["id"], id_ + " 3d")
    baixar(id_, t)

"""Gera os modelos 3D dos monstros no Meshy (API v2, imagem-para-3D com textura PBR) a partir dos recortes das pranchas.

    set MESHY_API_KEY=msy_...                       (PowerShell: $env:MESHY_API_KEY="msy_...")   <- a chave NUNCA vai em arquivo
    python tools/meshy/gerar.py --ver sapo           só mostra o que seria enviado (não chama a API, não gasta nada)
    python tools/meshy/gerar.py sapo                 gera um (~30 créditos) e baixa em entregas/inimigos/sapo.glb
    python tools/meshy/gerar.py --tudo --max-creditos 700

Cada modelo usa o recorte entregas/inimigos/recortes/<id>.jpg e sai em entregas/inimigos/<id>.glb (depois: integrar_modelo.py).
Um de cada vez, com teto de créditos (--max-creditos). O registro das tarefas (sem a chave) fica em entregas/inimigos/meshy_tarefas.json,
e quem já foi baixado é pulado (apague o .glb pra refazer). Preço de referência (docs.meshy.ai/api/pricing): ~30 créditos por modelo
texturizado em 2K com o meshy-7.5/7.1.
"""
import base64
import json
import os
import sys
import time
import urllib.error
import urllib.request

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
PASTA = os.path.join(RAIZ, "entregas", "inimigos")
API = "https://api.meshy.ai/openapi/v2/image-to-3d"
TAREFAS = "https://api.meshy.ai/openapi/v2/tasks"      # na v2 a leitura é por aqui, não pela rota de criação
CUSTO = 30
IDS = ["sapo", "lobo", "lobisomem", "dragao_fogo", "dragao_gelo", "dragao_raio", "dragao_veneno", "ignarok", "lobo_alfa", "lobo_geada",
       "lobo_peconha", "lobo_trovao", "espirito_agua", "arvore_ancia", "salamandra", "bandido_espada", "bandido_arco", "capitao",
       "elfo_assassino", "elfo_arcanista", "ogro_esmagador", "ogro_arremessador", "cultista", "brasa_bruto"]


def corpo(id_):
    with open(os.path.join(PASTA, "recortes", id_ + ".jpg"), "rb") as f:
        b64 = base64.b64encode(f.read()).decode()
    return {"image_url": "data:image/jpeg;base64," + b64, "ai_model": "meshy-7.5", "texture_model": "meshy-7", "enable_pbr": True,
            "texture_resolution": "2k", "should_remesh": True, "target_polycount": 30000, "target_formats": ["glb"]}


def chamar(metodo, url, chave, dados=None):
    req = urllib.request.Request(url, method=metodo, data=json.dumps(dados).encode() if dados is not None else None,
                                 headers={"Authorization": "Bearer " + chave, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        corpo_erro = e.read().decode(errors="ignore")[:400]
        raise SystemExit("Meshy respondeu %d: %s" % (e.code, corpo_erro))


def registro():
    p = os.path.join(PASTA, "meshy_tarefas.json")
    return json.load(open(p, encoding="utf8")) if os.path.exists(p) else {}


def salvar_registro(r):
    with open(os.path.join(PASTA, "meshy_tarefas.json"), "w", encoding="utf8", newline="\n") as f:
        json.dump(r, f, indent=1)


def gerar(id_, chave, reg):
    saida = os.path.join(PASTA, id_ + ".glb")
    if os.path.exists(saida):
        print(id_, ": já baixado, pulando")
        return 0
    tarefa = reg.get(id_, {}).get("id")
    gasto = 0
    if not tarefa:
        d = chamar("POST", API, chave, corpo(id_))
        tarefa = d.get("id") or d.get("result")
        reg[id_] = {"id": tarefa, "status": "enviado"}
        salvar_registro(reg)
        gasto = CUSTO
        print(id_, ": tarefa criada", tarefa)
    while True:
        t = chamar("GET", TAREFAS + "/" + tarefa, chave)
        st = t.get("status")
        print(id_, ":", st, t.get("progress", ""), flush=True)
        reg[id_]["status"] = st
        salvar_registro(reg)
        if st == "SUCCEEDED":
            url = t["output"]["model_urls"]["glb"]
            with urllib.request.urlopen(url, timeout=300) as r, open(saida, "wb") as f:
                f.write(r.read())
            print(id_, ": baixado em", saida)
            return gasto
        if st in ("FAILED", "CANCELED"):
            print(id_, ": falhou:", (t.get("task_error") or t.get("error") or ""))
            return gasto
        time.sleep(10)


if __name__ == "__main__":
    args = sys.argv[1:]
    ver = "--ver" in args
    teto = int(args[args.index("--max-creditos") + 1]) if "--max-creditos" in args else CUSTO
    ids = IDS if "--tudo" in args else [a for a in args if a in IDS]
    if not ids:
        raise SystemExit("diga o id do monstro (ex.: sapo) ou --tudo. Ids: " + ", ".join(IDS))
    if ver:
        for i in ids:
            c = corpo(i)
            print(i, "-> enviaria", {k: (v if k != "image_url" else "<%d bytes de imagem>" % len(v)) for k, v in c.items()})
        print("custo estimado: ~%d créditos" % (CUSTO * len(ids)))
        raise SystemExit(0)
    chave = os.environ.get("MESHY_API_KEY", "")
    if not chave:
        raise SystemExit("faltou a variável de ambiente MESHY_API_KEY (a chave não pode ir em arquivo)")
    reg = registro()
    total = 0
    for i in ids:
        if total + CUSTO > teto:
            print("teto de créditos atingido (%d); parando antes de %s" % (teto, i))
            break
        total += gerar(i, chave, reg)
    print("créditos usados nesta rodada (estimativa): ~%d" % total)

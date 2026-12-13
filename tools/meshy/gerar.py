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


# humanoides saem em T-pose: o esqueleto do herói (que dá as animações) está em T-pose, e braço colado no corpo pegaria o peso errado
HUMANOIDES = {"lobisomem", "espirito_agua", "bandido_espada", "bandido_arco", "capitao", "elfo_assassino", "elfo_arcanista", "ogro_esmagador",
              "ogro_arremessador", "cultista", "brasa_bruto"}


def corpo(id_):
    with open(os.path.join(PASTA, "recortes", id_ + ".jpg"), "rb") as f:
        b64 = base64.b64encode(f.read()).decode()
    c = {"image_url": "data:image/jpeg;base64," + b64, "ai_model": "meshy-7.5", "texture_model": "meshy-7", "enable_pbr": True,
         "texture_resolution": "2k", "should_remesh": True, "target_polycount": 30000, "target_formats": ["glb"]}
    if id_ in HUMANOIDES:
        c["pose_mode"] = "t-pose"
    return c


class ErroMeshy(Exception):
    def __init__(self, codigo, texto):
        super().__init__("Meshy respondeu %d: %s" % (codigo, texto))
        self.codigo = codigo
        self.texto = texto


def chamar(metodo, url, chave, dados=None):
    req = urllib.request.Request(url, method=metodo, data=json.dumps(dados).encode() if dados is not None else None,
                                 headers={"Authorization": "Bearer " + chave, "Content-Type": "application/json"})
    try:
        with urllib.request.urlopen(req, timeout=120) as r:
            return json.loads(r.read().decode())
    except urllib.error.HTTPError as e:
        corpo_erro = e.read().decode(errors="ignore")[:400]
        raise ErroMeshy(e.code, corpo_erro)


def registro():
    p = os.path.join(PASTA, "meshy_tarefas.json")
    return json.load(open(p, encoding="utf8")) if os.path.exists(p) else {}


def salvar_registro(r):
    with open(os.path.join(PASTA, "meshy_tarefas.json"), "w", encoding="utf8", newline="\n") as f:
        json.dump(r, f, indent=1)


def baixar(id_, t):
    saida = os.path.join(PASTA, id_ + ".glb")
    url = t["output"]["model_urls"]["glb"]
    with urllib.request.urlopen(url, timeout=300) as r, open(saida, "wb") as f:
        f.write(r.read())
    print(id_, ": baixado", flush=True)


def lote(ids, chave, teto):
    """Manda as tarefas (as que cabem no limite de simultâneas da conta), espera e baixa cada GLB assim que fica pronto."""
    reg = registro()
    fila = [i for i in ids if not os.path.exists(os.path.join(PASTA, i + ".glb")) and not reg.get(i, {}).get("id")]
    ativas = {i: reg[i]["id"] for i in ids if reg.get(i, {}).get("id") and not os.path.exists(os.path.join(PASTA, i + ".glb"))
              and reg[i].get("status") not in ("FAILED", "CANCELED")}
    gasto = 0
    while fila or ativas:
        while fila and gasto + CUSTO <= teto:
            i = fila[0]
            try:
                d = chamar("POST", API, chave, corpo(i))
            except ErroMeshy as e:
                if e.codigo == 429:
                    break                                   # limite de simultâneas: espera alguma acabar
                raise
            tarefa = d.get("id") or d.get("result")
            reg[i] = {"id": tarefa, "status": "enviado"}
            salvar_registro(reg)
            ativas[i] = tarefa
            gasto += CUSTO
            fila.pop(0)
            print(i, ": enviado", tarefa, flush=True)
        if fila and gasto + CUSTO > teto and not ativas:
            print("teto de créditos atingido (%d); sobraram: %s" % (teto, ", ".join(fila)))
            break
        for i, tarefa in list(ativas.items()):
            t = chamar("GET", TAREFAS + "/" + tarefa, chave)
            st = t.get("status")
            reg[i]["status"] = st
            if st == "SUCCEEDED":
                baixar(i, t)
                del ativas[i]
            elif st in ("FAILED", "CANCELED"):
                print(i, ": FALHOU:", t.get("task_error") or t.get("error") or "", flush=True)
                del ativas[i]
            else:
                print(i, ":", st, t.get("progress", ""), flush=True)
        salvar_registro(reg)
        if fila or ativas:
            time.sleep(15)
    print("créditos mandados nesta rodada (estimativa): ~%d" % gasto, flush=True)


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
    lote(ids, chave, teto)

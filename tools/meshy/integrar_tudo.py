"""Integra no jogo os GLB baixados do Meshy (entregas/inimigos/<id>.glb): doador certo pra cada monstro, GLB leve em assets/.

    python tools/meshy/integrar_tudo.py [id ...] [--refazer]

Sem ids, faz todos os que já foram baixados. Pula quem já está integrado (a menos que --refazer). Roda o Blender uma vez por monstro.
"""
import os
import subprocess
import sys

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
BLENDER = "C:/Program Files/Blender Foundation/Blender 5.3/blender.exe"
SAPO_ANTIGO = os.path.join(RAIZ, "assets", "3d", "inimigos", "sapo", "sapo.glb")
LOBO, DRAGOES, INIM = "assets/3d/lobo/", "assets/3d/inimigos/dragoes/", "assets/3d/inimigos/"

# id: (doador, saída, opções)
HUM = {"ajuste": "altura", "sem_anim": "1", "humano": "1"}
HUM_ANTIGO = {"ajuste": "altura", "sem_anim": "1", "humano": "1", "calor": "1"}      # gigantes de braços caídos: pesos pelo "calor" do Blender (separa braço de tronco)
MAPA = {
    "sapo": (SAPO_ANTIGO, INIM + "sapo/sapo_bestiario.glb", {}),
    "salamandra": ("roedor", INIM + "salamandra/salamandra.glb", {}),
    "arvore_ancia": (os.path.join(RAIZ, "assets", "3d", "inimigos", "arvore", "arvore.fbx"), INIM + "arvore/arvore_meshy.glb", {"ajuste": "altura"}),      # doador = a árvore antiga (FBX)
    "javali": ("javali", INIM + "javali/javali_meshy.glb", {}),      # texto -> imagem -> 3D (o José pediu outro no lugar do primeiro)
    "lobo": ("lobo", LOBO + "lobo_meshy.glb", {}),
    "lobo_alfa": ("lobo", LOBO + "lobo_alfa.glb", {}),
    "lobo_geada": ("lobo", LOBO + "lobo_geada.glb", {}),
    "lobo_peconha": ("lobo", LOBO + "lobo_peconha.glb", {}),
    "lobo_trovao": ("lobo", LOBO + "lobo_trovao.glb", {}),
    # dragões: o CHEFÃO é o modelo gerado no estilo do dragão do gelo do José (texto -> imagem -> 3D); o FILHOTE é o das pranchas
    "dragao_fogo": ("dragao_fogo", DRAGOES + "chefe_dragao_fogo.glb", {}),
    "dragao_gelo": ("dragao_gelo", DRAGOES + "chefe_dragao_gelo.glb", {"faces": "40000"}),
    "dragao_raio": ("dragao_raio", DRAGOES + "chefe_dragao_raio.glb", {}),
    "dragao_veneno": ("dragao_veneno", DRAGOES + "chefe_dragao_veneno.glb", {}),
    "ignarok": ("dragao_ignarok", DRAGOES + "chefe_ignarok.glb", {}),
    "filhote_dragao_fogo": ("dragao_fogo", DRAGOES + "filhote_dragao_fogo.glb", {}),
    "filhote_dragao_gelo": ("dragao_gelo", DRAGOES + "filhote_dragao_gelo.glb", {}),
    "filhote_dragao_raio": ("dragao_raio", DRAGOES + "filhote_dragao_raio.glb", {}),
    "filhote_dragao_veneno": ("dragao_veneno", DRAGOES + "filhote_dragao_veneno.glb", {}),
    "filhote_ignarok": ("dragao_ignarok", DRAGOES + "filhote_ignarok.glb", {}),
    "lobisomem": ("ogro_arremessador", INIM + "lobisomem/lobisomem.glb", HUM_ANTIGO),
    "espirito_agua": ("ogro_arremessador", INIM + "espirito_agua/espirito_agua.glb", HUM),
    "bandido_espada": ("ogro_arremessador", INIM + "bandidos/meshy_bandido_espada.glb", HUM),
    "bandido_arco": ("ogro_arremessador", INIM + "bandidos/meshy_bandido_arco.glb", HUM),
    "capitao": ("ogro_arremessador", INIM + "bandidos/meshy_capitao.glb", HUM),
    "elfo_assassino": ("ogro_arremessador", INIM + "elfos/elfo_assassino.glb", HUM),
    "elfo_arcanista": ("ogro_arremessador", INIM + "elfos/elfo_arcanista.glb", HUM),
    "cultista": ("ogro_arremessador", INIM + "cultista/cultista.glb", HUM),
    "ogro_esmagador": ("ogro_esmagador", INIM + "ogros/meshy_ogro_esmagador.glb", HUM_ANTIGO),
    "ogro_arremessador": ("ogro_arremessador", INIM + "ogros/meshy_ogro_arremessador.glb", HUM_ANTIGO),
    "brasa_bruto": ("brutamontes", INIM + "ogros/meshy_brutamontes.glb", HUM_ANTIGO),
}

if __name__ == "__main__":
    args = [a for a in sys.argv[1:] if not a.startswith("--")]
    refazer = "--refazer" in sys.argv
    ids = args or [i for i in MAPA if os.path.exists(os.path.join(RAIZ, "entregas", "inimigos", i + ".glb"))]
    for i in ids:
        doador, saida, opt = MAPA[i]
        cru = os.path.join(RAIZ, "entregas", "inimigos", i + ".glb")
        if not os.path.exists(cru):
            print(i, ": ainda não baixado")
            continue
        if os.path.exists(os.path.join(RAIZ, saida)) and not refazer:
            print(i, ": já integrado")
            continue
        cmd = [BLENDER, "--background", "--python", os.path.join(RAIZ, "tools", "blender", "integrar_modelo.py"), "--", cru, doador, os.path.join(RAIZ, saida)]
        cmd += ["%s=%s" % kv for kv in opt.items()]
        r = subprocess.run(cmd, capture_output=True, text=True)
        linha = [l for l in r.stdout.splitlines() if l.startswith("INTEGRADO") or "Error" in l or "Traceback" in l]
        print(i, ":", (linha or ["sem retorno"])[0][:200], flush=True)

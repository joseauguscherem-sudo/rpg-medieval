"""Lobo Grandão (nível 5): malha editável e os clipes do plano V2, a partir do lobo robusto que já está no jogo
(o plano pede pra preservar esse lobo). Não cria animação nova: dá nome de ficha a clipes que já existem.

    blender --background --python tools/blender/lobo_grandao.py

Saída: tools/blender/fontes/lobo_grandao.blend (editável). O jogo continua usando assets/3d/lobo/lobo.glb com os nomes originais.
Clipes do plano -> clipe do lobo:  idle=Idle  walk=Walk  run=Gallop  aviso=Idle_2_HeadLow  bote=Gallop_Jump
recuperacao=Jump_ToIdle  reacao_esq=Idle_HitReact_Left  reacao_dir=Idle_HitReact_Right  garra=Attack  morte=Death.
A "Rasteira de Garra" (ergue uma pata e raspa um arco baixo) ainda não tem clipe próprio: fica pra ser animada no Blender (ver docs/v2/LEIA-ME.md).
"""
import os
import sys

import bpy

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rpg_blender as rb  # noqa: E402

CLIPES = {"idle": "Idle", "walk": "Walk", "run": "Gallop", "aviso": "Idle_2_HeadLow", "bote": "Gallop_Jump",
          "recuperacao": "Jump_ToIdle", "reacao_esq": "Idle_HitReact_Left", "reacao_dir": "Idle_HitReact_Right",
          "garra": "Attack", "morte": "Death"}

if __name__ == "__main__":
    rb.limpar()
    bpy.ops.import_scene.gltf(filepath=os.path.join(rb.RAIZ, "assets", "3d", "lobo", "lobo.glb"))
    feitos = []
    for nome_ficha, original in CLIPES.items():
        acao = bpy.data.actions.get(original)
        if acao is None:
            continue
        copia = acao.copy()
        copia.name = "LG_" + nome_ficha
        copia.use_fake_user = True                      # não some ao salvar
        feitos.append(copia.name)
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    arm.name = "Lobo_Grandao_Rig"
    os.makedirs(os.path.join(rb.RAIZ, "tools", "blender", "fontes"), exist_ok=True)
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(rb.RAIZ, "tools", "blender", "fontes", "lobo_grandao.blend"))
    print("LOBO_OK", feitos)

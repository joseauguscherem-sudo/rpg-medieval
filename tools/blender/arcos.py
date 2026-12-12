"""Os dois arcos aprovados pelo José: ARC-002 Arco de Carvalho (arco longo simples) e ARC-003 Arco do Caçador (recurvo curto).
Reaproveita o gerador das propostas (arco_conceito.py), em tamanho de jogo.

    blender --background --python tools/blender/arcos.py

Saídas: assets/3d/armas/arco_carvalho.glb e arco_cacador.glb (SEM corda: o jogo desenha a corda esticando até a mão),
.blend editáveis em tools/blender/fontes/, ícones assets/interface/itens/arma_arco*.png e vistas em screenshots/v2/.
Eixos do jogo: limbos ao longo de +Y, a flecha sai pra -Z, as pontas viram pra +Z (pro arqueiro). Origem na empunhadura.
Marcadores: Marcador_Empunhadura, Marcador_Ponta_Cima e Marcador_Ponta_Baixo (onde a corda prende).
"""
import math
import os
import sys

import bpy
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rpg_blender as rb  # noqa: E402
import espada_aprendiz as esp  # noqa: E402
import cajado_aprendiz as caj  # noqa: E402
import arco_conceito as ac  # noqa: E402

ARCOS = {
    "carvalho": {"proposta": "B", "nome": "ARC-002_Arco_de_Carvalho", "meio_comprimento": 0.72, "flecha_de_pontas": -0.17,
                 "recurvo": 0.0, "largura": 0.026, "espessura": 0.019, "ressalto": False, "ponta": "osso"},
    "cacador": {"proposta": "A", "nome": "ARC-003_Arco_do_Cacador", "meio_comprimento": 0.56, "flecha_de_pontas": -0.115,
                "recurvo": 0.065, "largura": 0.030, "espessura": 0.017, "ressalto": True, "ponta": "chifre"},
}


def montar(chave):
    p = ARCOS[chave]
    rb.limpar()
    cor, orm, nor = esp.pintar_atlas()
    caj.pintar_madeira(cor, orm, nor)
    material = rb.material_pbr("Arco_" + chave, rb.salvar_imagem("arco_cor", cor), rb.salvar_imagem("arco_orm", orm, True),
                               rb.salvar_imagem("arco_normal", nor, True), 1.0)
    corpo, centros = ac.braco(p, material, "Corpo")
    partes = [corpo, ac.empunhadura(p, material)] + ac.pontas(p, centros, material)
    if p["ressalto"]:
        partes.append(ac.ressalto(material))
    raiz = bpy.data.objects.new(p["nome"], None)
    bpy.context.scene.collection.objects.link(raiz)
    for o in partes:
        o.parent = raiz
    marcadores = []
    for nome, pos in (("Marcador_Empunhadura", Vector((0, 0, 0))),
                      ("Marcador_Ponta_Cima", Vector((0, centros[-1].y, centros[-1].z + 0.048))),
                      ("Marcador_Ponta_Baixo", Vector((0, centros[0].y, centros[0].z - 0.048)))):
        m = bpy.data.objects.new(nome, None)
        m.empty_display_size = 0.03
        bpy.context.scene.collection.objects.link(m)
        m.parent = raiz
        m.location = pos
        marcadores.append(m)
    return raiz, partes, marcadores, centros


def renderizar(chave, raiz, centros):
    corda = ac.corda(ARCOS[chave], centros)           # só nas fotos: no jogo a corda é dinâmica
    corda.parent = raiz
    saida = os.path.join(rb.RAIZ, "screenshots", "v2")
    rb.preparar_render(560, 560, 40)
    rb.luz_de_estudio((0, 0, 0.0), 1.1)
    cena = bpy.context.scene
    cena.render.resolution_x, cena.render.resolution_y = 600, 900
    rb.render_vista(os.path.join(saida, "arco_%s_lado.png" % chave), (2.6, 0, 0.0), (0, 0, 0.0), 50)
    cena.render.resolution_x, cena.render.resolution_y = 512, 512
    raiz.rotation_euler = (math.radians(0), math.radians(40), math.radians(90))
    raiz.rotation_euler = (0, math.radians(35), 0)
    rb.render_vista(os.path.join(rb.RAIZ, "assets", "interface", "itens", "arma_arco_%s.png" % chave), (3.4, 0, 0.0), (0, 0, 0.0), 50, True, 1.7)
    raiz.rotation_euler = (0, 0, 0)
    bpy.data.objects.remove(corda)


if __name__ == "__main__":
    for chave in ARCOS:
        raiz, partes, marcadores, centros = montar(chave)
        renderizar(chave, raiz, centros)
        rb.exportar_glb([raiz] + partes + marcadores, os.path.join(rb.RAIZ, "assets", "3d", "armas", "arco_%s.glb" % chave))
        bpy.ops.wm.save_as_mainfile(filepath=os.path.join(rb.RAIZ, "tools", "blender", "fontes", "arco_%s.blend" % chave))
    print("ARCOS_OK")

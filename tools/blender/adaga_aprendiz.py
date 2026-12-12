"""ADG-001 · Adaga do Aprendiz (o jogo usa duas, uma em cada mão). Lâmina curta em folha, guarda pequena,
cabo de couro enrolado e pomo redondo. Reaproveita o atlas de textura e as funções da espada.

    blender --background --python tools/blender/adaga_aprendiz.py

Saídas: assets/3d/armas/adaga_aprendiz.glb, tools/blender/fontes/adaga_aprendiz.blend,
assets/interface/itens/arma_adaga.png e vistas em screenshots/v2/. Origem na mão, ponta em 0,46 m.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rpg_blender as rb  # noqa: E402
import espada_aprendiz as esp  # noqa: E402

Z_PONTA = 0.46
Z_BASE = 0.09


def montar_lamina(material):
    est = [  # z, meia-largura, meia-espessura, calha
        (0.090, 0.028, 0.0075, 0.0), (0.125, 0.031, 0.0078, 0.5), (0.200, 0.0335, 0.0078, 1.0),
        (0.290, 0.031, 0.0072, 1.0), (0.360, 0.024, 0.0062, 0.4), (0.420, 0.0125, 0.0040, 0.0),
    ]
    secoes = [[Vector((x * w, y * t, z)) for x, y in esp.perfil_lamina(d)] for z, w, t, d in est]
    reg = rb.regiao(*esp.R_LAMINA)

    def uv(k, i, co):
        return reg(min(max(co.x / (2 * esp.LARG_MAX) + 0.5, 0), 1), min(max((co.z - Z_BASE) / (Z_PONTA - Z_BASE), 0), 1))
    bm = rb.secoes_em_malha(secoes, True, Vector((0, 0, Z_PONTA)), uv, lambda co: uv(0, 0, co))
    return rb.objeto_de_malha("Lamina", bm, material, suave=False)


def montar_guarda(material):
    reg = rb.regiao(*esp.R_FERRO)
    z0 = 0.083
    n = 8
    secoes = []
    for x in np.linspace(-0.07, 0.07, 13):
        t = abs(x) / 0.07
        caida = -0.012 * t * t
        secoes.append([Vector((x, py_, z0 + caida + pz)) for pz, py_ in rb.anel_oitavado(0.0105 * (1 - 0.25 * t), 0.0150 * (1 - 0.3 * t), n, math.pi / n)])
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(k / (len(secoes) - 1), (i % n) / n), lambda co: reg(0.5 + co.y * 8, 0.5 + (co.z - z0) * 8))
    return rb.objeto_de_malha("Guarda", bm, material, suave=True)


def montar_cabo(material):
    ring, passos = 12, 10
    z_alto, z_baixo = 0.072, -0.090
    secoes = []
    for k in range(passos + 1):
        t = k / passos
        z = z_baixo + (z_alto - z_baixo) * t
        barriga = 1.0 + 0.10 * math.sin(math.pi * t)
        secoes.append([Vector((math.cos(math.tau * i / ring) * 0.0150 * barriga, math.sin(math.tau * i / ring) * 0.0135 * barriga, z)) for i in range(ring)])
    reg = rb.regiao(*esp.R_COURO)
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / ring, k / passos), lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha("Cabo", bm, material, suave=True)


def montar_pomo(material):
    pecas = []
    for nome, perfil, lados in (
        ("Virola_alta", [(0.066, 0.0175), (0.071, 0.0190), (0.078, 0.0185), (0.078, 0.0)], 12),
        ("Pomo", [(-0.150, 0.0), (-0.146, 0.008), (-0.134, 0.0175), (-0.118, 0.0235), (-0.104, 0.0225), (-0.094, 0.016), (-0.092, 0.0)], 10),
    ):
        pecas.append(rb.objeto_de_malha(nome, esp.torneado(perfil, lados, esp.R_FERRO, 0.1, 0.9), material, suave=(nome != "Pomo")))
    return pecas


def montar():
    rb.limpar()
    cor, orm, nor = esp.pintar_atlas()
    cor[:, :, :3] *= 0.9                                  # aço um pouco mais escuro que o da espada
    i_cor = rb.salvar_imagem("adaga_aprendiz_cor", cor)
    i_orm = rb.salvar_imagem("adaga_aprendiz_orm", orm, True)
    i_nor = rb.salvar_imagem("adaga_aprendiz_normal", nor, True)
    material = rb.material_pbr("Adaga_Aprendiz", i_cor, i_orm, i_nor, 1.0)
    partes = [montar_lamina(material), montar_guarda(material), montar_cabo(material)] + montar_pomo(material)
    raiz = bpy.data.objects.new("ADG-001_Adaga_do_Aprendiz", None)
    bpy.context.scene.collection.objects.link(raiz)
    for p in partes:
        p.parent = raiz
    mao = bpy.data.objects.new("Marcador_Empunhadura", None)
    ponta = bpy.data.objects.new("Marcador_Ponta", None)
    for m in (mao, ponta):
        m.empty_display_size = 0.03
        bpy.context.scene.collection.objects.link(m)
        m.parent = raiz
    ponta.location = (0, 0, Z_PONTA)
    return raiz, partes + [mao, ponta]


def renderizar(raiz, saida):
    rb.preparar_render(560, 560, 48)
    rb.luz_de_estudio((0, 0, 0.18), 0.5)
    cena = bpy.context.scene
    os.makedirs(saida, exist_ok=True)
    cena.render.resolution_x, cena.render.resolution_y = 600, 600
    rb.render_vista(os.path.join(saida, "adaga_3quartos.png"), (-0.6, -0.8, 0.45), (0, 0, 0.18), 60)
    rb.render_vista(os.path.join(saida, "adaga_lado.png"), (1.1, 0, 0.2), (0, 0, 0.18), 50)
    cena.render.resolution_x, cena.render.resolution_y = 512, 512
    raiz.rotation_euler = (0, math.radians(40), 0)
    rb.render_vista(os.path.join(rb.RAIZ, "assets", "interface", "itens", "arma_adaga.png"), (0, -3.0, 0.14), (0.0, 0, 0.14), 50, True, 0.62)
    raiz.rotation_euler = (0, 0, 0)


if __name__ == "__main__":
    raiz, objetos = montar()
    rb.exportar_glb([raiz] + objetos, os.path.join(rb.RAIZ, "assets", "3d", "armas", "adaga_aprendiz.glb"))
    os.makedirs(os.path.join(rb.RAIZ, "tools", "blender", "fontes"), exist_ok=True)
    renderizar(raiz, os.path.join(rb.RAIZ, "screenshots", "v2"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(rb.RAIZ, "tools", "blender", "fontes", "adaga_aprendiz.blend"))
    print("ADAGA_OK faces=%d" % sum(len(o.data.polygons) for o in objetos if o.type == "MESH"))

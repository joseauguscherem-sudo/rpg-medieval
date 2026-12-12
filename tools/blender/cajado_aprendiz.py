"""CAJ-001 · Cajado do Aprendiz. Haste de madeira nodosa, empunhadura de couro, ponteira de ferro e três garras
de ferro segurando um cristal azul que brilha (material com emissão).

    blender --background --python tools/blender/cajado_aprendiz.py

Saídas: assets/3d/armas/cajado_aprendiz.glb, tools/blender/fontes/cajado_aprendiz.blend,
assets/interface/itens/arma_cajado.png e vistas em screenshots/v2/. Origem na mão, cristal em ~0,55 m.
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

R_MADEIRA = (0.75, 0.0, 1.0, 1.0)
Z_TOPO = 0.40
Z_BASE = -0.60


def pintar_madeira(cor, orm, nor):
    """Veios no sentido do comprimento (v), nós escuros e um brilho leve de uso."""
    x0, y0, x1, y1 = esp.px(R_MADEIRA)
    h, w = y1 - y0, x1 - x0
    veios = rb.fbm((h, w), (3, 40), 91, 4)
    nos = rb.fbm((h, w), (10, 3), 93, 3)
    gasto = rb.fbm((h, w), (5, 3), 95, 3)
    escuro = np.clip((nos - 0.62) * 4.0, 0, 1)
    base = 0.36 + (veios - 0.5) * 0.20 - escuro * 0.16 + (gasto - 0.5) * 0.06
    cor[y0:y1, x0:x1, 0] = np.clip(base * 1.00, 0, 1)
    cor[y0:y1, x0:x1, 1] = np.clip(base * 0.62, 0, 1)
    cor[y0:y1, x0:x1, 2] = np.clip(base * 0.36, 0, 1)
    orm[y0:y1, x0:x1, 1] = np.clip(0.70 + (veios - 0.5) * 0.25 - (gasto - 0.5) * 0.15, 0.3, 0.95)
    orm[y0:y1, x0:x1, 2] = 0.0
    altura = 0.5 + (veios - 0.5) * 0.35 - escuro * 0.15
    # o relevo dessa região, no mesmo formato do resto do atlas
    n = rb.normal_do_relevo(altura, 5.0)
    nor[y0:y1, x0:x1, :3] = n


def haste(material):
    reg = rb.regiao(*R_MADEIRA)
    passos = 26
    secoes = []
    lados = 9
    for k in range(passos + 1):
        t = k / passos
        z = Z_BASE + (Z_TOPO - Z_BASE) * t
        r = 0.0215 + 0.0035 * math.sin(z * 17.0) + 0.0030 * (1 - t) * 0.0 + 0.003 * math.sin(z * 41.0 + 1.0)
        ox, oy = 0.006 * math.sin(z * 8.0), 0.005 * math.cos(z * 6.0)          # um tortinho, de madeira de verdade
        secoes.append([Vector((ox + math.cos(math.tau * i / lados) * r, oy + math.sin(math.tau * i / lados) * r, z)) for i in range(lados)])
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / lados, k / passos), lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha("Haste", bm, material, suave=True)


def empunhadura(material):
    reg = rb.regiao(*esp.R_COURO)
    lados, passos = 12, 8
    z0, z1 = -0.15, 0.10
    secoes = []
    for k in range(passos + 1):
        t = k / passos
        z = z0 + (z1 - z0) * t
        r = 0.0265 + 0.0025 * math.sin(math.pi * t)
        ox, oy = 0.006 * math.sin(z * 8.0), 0.005 * math.cos(z * 6.0)
        secoes.append([Vector((ox + math.cos(math.tau * i / lados) * r, oy + math.sin(math.tau * i / lados) * r, z)) for i in range(lados)])
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / lados, k / passos), lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha("Empunhadura", bm, material, suave=True)


def ferro(material):
    """Ponteira embaixo, dois anéis e a coroa onde as garras nascem."""
    pecas = []
    for nome, perfil in (
        ("Ponteira", [(-0.665, 0.0), (-0.640, 0.014), (-0.600, 0.026), (-0.560, 0.0285), (-0.555, 0.0)]),
        ("Anel_baixo", [(-0.170, 0.0), (-0.168, 0.0300), (-0.158, 0.0315), (-0.150, 0.0300), (-0.148, 0.0)]),
        ("Anel_alto", [(0.108, 0.0), (0.110, 0.0300), (0.120, 0.0315), (0.128, 0.0300), (0.130, 0.0)]),
        ("Coroa", [(0.335, 0.0), (0.340, 0.032), (0.360, 0.036), (0.385, 0.030), (0.410, 0.024), (0.412, 0.0)]),
    ):
        pecas.append(rb.objeto_de_malha(nome, esp.torneado(perfil, 10, esp.R_FERRO, 0.1, 0.9), material, suave=True))
    return pecas


def garras(material):
    """Três garras curvas que sobem da coroa, abrem em volta do cristal e fecham as pontas por cima."""
    reg = rb.regiao(*esp.R_FERRO)
    pecas = []
    for g in range(3):
        giro = math.tau * g / 3.0 + math.pi / 6
        secoes = []
        passos = 12
        for k in range(passos + 1):
            t = k / passos
            z = 0.40 + 0.28 * t
            r = 0.030 + 0.060 * math.sin(math.pi * t) ** 0.8 - 0.012 * t     # abre e volta a fechar
            raio_corte = 0.0135 * (1 - 0.55 * t)
            cx, cy = math.cos(giro) * r, math.sin(giro) * r
            # seção (pequeno anel) no plano perpendicular à garra, aproximado com eixos x/y locais
            ax = Vector((-math.sin(giro), math.cos(giro), 0))                   # tangente ao círculo
            bx = Vector((0, 0, 1))
            secoes.append([Vector((cx, cy, z)) + ax * math.cos(math.tau * i / 6) * raio_corte + bx * math.sin(math.tau * i / 6) * raio_corte * 0.8 for i in range(6)])
        bm = rb.secoes_em_malha(secoes, True, Vector((math.cos(giro) * 0.028, math.sin(giro) * 0.028, 0.695)),
                                lambda k, i, co: reg(0.5, 0.5), lambda co: reg(0.5, 0.5))
        pecas.append(rb.objeto_de_malha("Garra_%d" % (g + 1), bm, material, suave=True))
    return pecas


def cristal():
    mat = bpy.data.materials.new("Cristal")
    mat.use_nodes = True
    nos = mat.node_tree.nodes
    bsdf = nos["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.05, 0.35, 0.9, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.12
    bsdf.inputs["Metallic"].default_value = 0.0
    bsdf.inputs["Emission Color"].default_value = (0.08, 0.5, 1.0, 1.0)
    bsdf.inputs["Emission Strength"].default_value = 2.2
    perfil = [(0.440, 0.0), (0.490, 0.036), (0.545, 0.052), (0.600, 0.040), (0.655, 0.0)]
    bm = esp.torneado(perfil, 6, esp.R_FERRO, 0.1, 0.9)
    return rb.objeto_de_malha("Cristal", bm, mat, suave=False)


def montar():
    rb.limpar()
    cor, orm, nor = esp.pintar_atlas()
    pintar_madeira(cor, orm, nor)
    material = rb.material_pbr("Cajado_Aprendiz", rb.salvar_imagem("cajado_aprendiz_cor", cor), rb.salvar_imagem("cajado_aprendiz_orm", orm, True),
                               rb.salvar_imagem("cajado_aprendiz_normal", nor, True), 1.0)
    partes = [haste(material), empunhadura(material)] + ferro(material) + garras(material) + [cristal()]
    raiz = bpy.data.objects.new("CAJ-001_Cajado_do_Aprendiz", None)
    bpy.context.scene.collection.objects.link(raiz)
    for p in partes:
        p.parent = raiz
    mao = bpy.data.objects.new("Marcador_Empunhadura", None)
    ponta = bpy.data.objects.new("Marcador_Cristal", None)
    for m in (mao, ponta):
        m.empty_display_size = 0.04
        bpy.context.scene.collection.objects.link(m)
        m.parent = raiz
    ponta.location = (0, 0, 0.55)
    return raiz, partes + [mao, ponta]


def renderizar(raiz, saida):
    rb.preparar_render(560, 560, 56)
    rb.luz_de_estudio((0, 0, 0.0), 1.0)
    cena = bpy.context.scene
    os.makedirs(saida, exist_ok=True)
    cena.render.resolution_x, cena.render.resolution_y = 480, 900
    rb.render_vista(os.path.join(saida, "cajado_3quartos.png"), (-1.3, -2.0, 0.15), (0, 0, 0.0), 58)
    cena.render.resolution_x, cena.render.resolution_y = 600, 600
    rb.render_vista(os.path.join(saida, "cajado_topo.png"), (-0.5, -0.7, 0.62), (0, 0, 0.5), 60)
    cena.render.resolution_x, cena.render.resolution_y = 512, 512
    raiz.rotation_euler = (0, math.radians(35), 0)
    rb.render_vista(os.path.join(rb.RAIZ, "assets", "interface", "itens", "arma_cajado.png"), (0, -4.0, 0.0), (0.05, 0, 0.0), 50, True, 1.55)
    raiz.rotation_euler = (0, 0, 0)


if __name__ == "__main__":
    raiz, objetos = montar()
    rb.exportar_glb([raiz] + objetos, os.path.join(rb.RAIZ, "assets", "3d", "armas", "cajado_aprendiz.glb"))
    os.makedirs(os.path.join(rb.RAIZ, "tools", "blender", "fontes"), exist_ok=True)
    renderizar(raiz, os.path.join(rb.RAIZ, "screenshots", "v2"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(rb.RAIZ, "tools", "blender", "fontes", "cajado_aprendiz.blend"))
    print("CAJADO_OK faces=%d" % sum(len(o.data.polygons) for o in objetos if o.type == "MESH"))

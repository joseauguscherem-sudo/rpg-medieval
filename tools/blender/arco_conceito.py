"""ARC-001 · Arco do Aprendiz: PROPOSTAS de conceito (o plano pede aprovação do José antes de produzir variantes).

    blender --background --python tools/blender/arco_conceito.py

Duas propostas, as duas de madeira natural e com leitura clara de lado:
  A "Caçador"   arco recurvo curto, pontas viradas pra frente, empunhadura de couro com ressalto, pontas de chifre.
  B "Carvalho"  arco longo simples de uma peça, curva suave e comprida, empunhadura enrolada, pontas de osso.
Saídas: screenshots/v2/arco_A_*.png e arco_B_*.png (lado, 3/4 e na mão) e tools/blender/fontes/arco_conceito.blend.
Origem na empunhadura; a flecha sai pra +Y do Blender (= -Z do Godot); a corda fica do lado do arqueiro (-Y).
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
import cajado_aprendiz as caj  # noqa: E402

PROPOSTAS = {
    "A": {"nome": "Caçador", "meio_comprimento": 0.62, "flecha_de_pontas": -0.13, "recurvo": 0.075, "largura": 0.030, "espessura": 0.017,
          "ressalto": True, "ponta": "chifre"},
    "B": {"nome": "Carvalho", "meio_comprimento": 0.86, "flecha_de_pontas": -0.20, "recurvo": 0.0, "largura": 0.026, "espessura": 0.019,
          "ressalto": False, "ponta": "osso"},
}


def curva(p, s):
    """Centro do braço em s de -1 (ponta de baixo) a 1 (ponta de cima): (y, z). Curva pra o lado do arqueiro (-Y) e,
    no recurvo, as pontas viram de volta pra frente (+Y)."""
    z = s * p["meio_comprimento"]
    a = abs(s)
    dobra = p["flecha_de_pontas"] * (max(0.0, a - 0.12) / 0.88) ** 1.8      # quanto as pontas se afastam pra trás
    volta = p["recurvo"] * max(0.0, (a - 0.78) / 0.22) ** 2 * 1.0           # a dobra reflexa nas pontas
    return dobra + volta, z


def braco(p, material, nome):
    reg = rb.regiao(*caj.R_MADEIRA)
    passos = 40
    lados = 8
    secoes = []
    centros = []
    for k in range(passos + 1):
        s = -1.0 + 2.0 * k / passos
        y, z = curva(p, s)
        centros.append(Vector((0, y, z)))
    for k, c in enumerate(centros):
        s = -1.0 + 2.0 * k / passos
        a = abs(s)
        prox = centros[min(k + 1, passos)]
        ant = centros[max(k - 1, 0)]
        t = (prox - ant).normalized()
        lado = Vector((1, 0, 0))
        bi = t.cross(lado).normalized()
        afina = 1.0 - 0.55 * max(0.0, (a - 0.12) / 0.88) ** 1.2          # mais fino nas pontas
        w = p["largura"] * afina
        e = p["espessura"] * afina * (1.0 - 0.15 * max(0.0, (a - 0.5)))
        secoes.append([c + lado * math.cos(math.tau * i / lados) * w + bi * math.sin(math.tau * i / lados) * e for i in range(lados)])
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / lados, k / passos), lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha(nome, bm, material, suave=True), centros


def empunhadura(p, material):
    reg = rb.regiao(*esp.R_COURO)
    lados, passos = 12, 8
    secoes = []
    for k in range(passos + 1):
        t = k / passos
        z = -0.085 + 0.17 * t
        bojo = 1.0 + 0.18 * math.sin(math.pi * t)
        y = 0.0
        secoes.append([Vector((math.cos(math.tau * i / lados) * 0.019 * bojo, y + math.sin(math.tau * i / lados) * 0.0215 * bojo, z)) for i in range(lados)])
    bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / lados, k / passos), lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha("Empunhadura", bm, material, suave=True)


def ressalto(material):
    """O apoio da flecha: um bloco pequeno de couro pra frente da empunhadura (só na proposta A)."""
    bm = rb.secoes_em_malha([[Vector((x, y, z)) for x, y in [(-0.012, 0.010), (0.012, 0.010), (0.012, -0.010), (-0.012, -0.010)]] for z in (0.075, 0.12)], True, None,
                            lambda k, i, co: (0.5, 0.5), lambda co: (0.5, 0.5))
    # o bloco fica na frente (+Y) da empunhadura
    for v in bm.verts:
        v.co.y += 0.028
    return rb.objeto_de_malha("Apoio", bm, material, suave=False)


def pontas(p, centros, material_pedra):
    """Pontas de chifre ou osso nas duas pontas, com o entalhe da corda."""
    pecas = []
    reg = rb.regiao(*esp.R_FERRO)
    for nome, c, sinal in (("Ponta_cima", centros[-1], 1), ("Ponta_baixo", centros[0], -1)):
        perfil = [(0.0, 0.0), (0.012, 0.012), (0.035, 0.0155), (0.05, 0.010), (0.062, 0.0)]
        secoes = [[Vector((math.cos(math.tau * i / 8) * r, math.sin(math.tau * i / 8) * r * 0.8, 0.0)) + Vector((0, 0, z * sinal)) for i in range(8)] for z, r in perfil]
        bm = rb.secoes_em_malha(secoes, True, None, lambda k, i, co: reg(i / 8, 0.2 + 0.1 * k), lambda co: reg(0.5, 0.5))
        obj = rb.objeto_de_malha(nome, bm, material_pedra, suave=True)
        obj.location = c + Vector((0, 0, 0.0))
        obj.location.z -= 0.012 * sinal
        pecas.append(obj)
    return pecas


def corda(p, centros):
    mat = bpy.data.materials.new("Corda")
    mat.use_nodes = True
    bsdf = mat.node_tree.nodes["Principled BSDF"]
    bsdf.inputs["Base Color"].default_value = (0.78, 0.72, 0.58, 1.0)
    bsdf.inputs["Roughness"].default_value = 0.9
    a = centros[-1] + Vector((0, 0.004, 0.06))
    b = centros[0] + Vector((0, 0.004, -0.06))
    a = Vector((0, centros[-1].y, centros[-1].z + 0.048))
    b = Vector((0, centros[0].y, centros[0].z - 0.048))
    lado = 7
    secoes = []
    passos = 2
    for k in range(passos + 1):
        t = k / passos
        c = b.lerp(a, t)
        secoes.append([Vector((c.x + math.cos(math.tau * i / lado) * 0.0035, c.y + math.sin(math.tau * i / lado) * 0.0035, c.z)) for i in range(lado)])
    bm = rb.secoes_em_malha(secoes, True, None, None, None)
    return rb.objeto_de_malha("Corda", bm, mat, suave=True)


def montar(chave):
    p = PROPOSTAS[chave]
    rb.limpar()
    cor, orm, nor = esp.pintar_atlas()
    caj.pintar_madeira(cor, orm, nor)
    material = rb.material_pbr("Arco_" + chave, rb.salvar_imagem("arco_cor", cor), rb.salvar_imagem("arco_orm", orm, True), rb.salvar_imagem("arco_normal", nor, True), 1.0)
    corpo, centros = braco(p, material, "Corpo")
    partes = [corpo, empunhadura(p, material)] + pontas(p, centros, material) + [corda(p, centros)]
    if p["ressalto"]:
        partes.append(ressalto(material))
    raiz = bpy.data.objects.new("ARC-001_Arco_do_Aprendiz_" + chave, None)
    bpy.context.scene.collection.objects.link(raiz)
    for o in partes:
        o.parent = raiz
    return raiz


def renderizar(chave, saida):
    rb.preparar_render(560, 560, 40)
    rb.luz_de_estudio((0, 0, 0.0), 1.1)
    cena = bpy.context.scene
    cena.render.resolution_x, cena.render.resolution_y = 600, 900
    rb.render_vista(os.path.join(saida, "arco_%s_lado.png" % chave), (2.6, 0, 0.0), (0, 0, 0.0), 50)         # de lado: a curva e a corda
    rb.render_vista(os.path.join(saida, "arco_%s_3quartos.png" % chave), (1.6, -2.0, 0.35), (0, 0, 0.0), 50)


if __name__ == "__main__":
    saida = os.path.join(rb.RAIZ, "screenshots", "v2")
    os.makedirs(saida, exist_ok=True)
    for chave in PROPOSTAS:
        raiz = montar(chave)
        renderizar(chave, saida)
        if chave == "A":
            os.makedirs(os.path.join(rb.RAIZ, "tools", "blender", "fontes"), exist_ok=True)
            bpy.ops.wm.save_as_mainfile(filepath=os.path.join(rb.RAIZ, "tools", "blender", "fontes", "arco_conceito_A.blend"))
    print("ARCO_OK")

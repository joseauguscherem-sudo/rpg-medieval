"""Peças de humanoide feitas no Blender, ligadas ao MESMO esqueleto do herói (os humanoides do jogo usam as animações dele).

Cada script de humanoide (bandidos.py, lenhador.py...) abre a roupa base (Male_Ranger) só pra conferir no render, cria as peças
novas (máscara, capuz, ombreira, escudo...) e exporta um GLB só com elas. No jogo a espécie lista esse GLB em "pecas",
junto com a roupa base tingida: ver scripts/inimigos/especies.gd.

Eixos: o boneco olha pra -Y do Blender, +X é o lado esquerdo dele (ossos terminados em _l). Metros.
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import lib  # noqa: E402
from lib import V, tubo, elipsoide, cone, caixa, amassar, hexa  # noqa: E402

ROUPA = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "roupas", "Male_Ranger.gltf")
CABECA = os.path.join(lib.RAIZ, "assets", "3d", "heroi", "cabeca.gltf")


def abrir_base(tinta=(0.5, 0.42, 0.34)):
    """Limpa a cena e abre a roupa base com o esqueleto (e a cabeça) só pra render. Devolve o esqueleto."""
    lib.rb.limpar()
    bpy.ops.import_scene.gltf(filepath=ROUPA)
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    for o in list(bpy.data.objects):
        if o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=CABECA)
    for o in list(bpy.data.objects):
        if o.type == "ARMATURE" and o is not arm:
            for filho in list(o.children):
                filho.parent = arm
                for m in filho.modifiers:
                    if m.type == "ARMATURE":
                        m.object = arm
            bpy.data.objects.remove(o)
        elif o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    for o in bpy.data.objects:
        if o.type == "MESH":
            for mat in o.data.materials:
                if mat and mat.use_nodes:
                    bsdf = mat.node_tree.nodes.get("Principled BSDF")
                    if bsdf:
                        bsdf.inputs["Base Color"].default_value = tuple(list(tinta) + [1.0]) if "Skin" not in mat.name and "SuperHero" not in o.name else (0.75, 0.55, 0.45, 1.0)
    return arm


def osso(arm, nome, t=0.0):
    b = arm.data.bones[nome]
    return arm.matrix_world @ (b.head_local + (b.tail_local - b.head_local) * t)


def esconder_base(nomes_com):
    """Some com a roupa base que o jogo não vai mostrar (ex.: o capuz que a espécie corta com "sem")."""
    for o in bpy.data.objects:
        if o.type == "MESH" and any(t in o.name for t in nomes_com):
            o.hide_render = True
            o.hide_viewport = True


def fotografar_humano(prefixo, vistas=("frente", "lado", "tres_quartos")):
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    lib.fotografar(fotos, prefixo, Vector((0, 0, 1.0)), 1.15, vistas=vistas)


# ---------------------------------------------------------------- corpo inteiro (gigantes, magros, esqueléticos)
def corpo_inteiro(c, arm, barriga=1.0, largura=1.0, braco=1.0, perna=1.0, cabeca=1.0, magro=False, zona_pele="pele_ogro"):
    """Constrói o corpo todo em volta dos ossos do herói (torso, pescoço, cabeça, braços, mãos, pernas, pés).
    barriga/largura/braço/perna/cabeça = fatores de grossura (1 = humano normal). Todas as peças levam a zona de pele."""
    P = lambda n, t=0.0: osso(arm, n, t)
    g = 0.72 if magro else 1.0
    # tronco: bacia, barriga, peito, ombros
    c.parte("corpo_bacia", amassar(elipsoide(P("pelvis", 0.2), (0.2 * largura * g, 0.15 * largura, 0.16), seg=(14, 10)), 0.012, 6), "#5a4a40", ["pelvis", "spine_01"], zona=zona_pele)
    c.parte("corpo_barriga", amassar(elipsoide(P("spine_01", 0.4) + Vector((0, -0.02 * barriga, 0)), (0.2 * largura * barriga * g, 0.18 * barriga, 0.22), seg=(16, 12)), 0.02, 5), "#5a4a40", ["spine_01", "spine_02"], zona=zona_pele)
    c.parte("corpo_peito", amassar(elipsoide(P("spine_03", 0.2), (0.24 * largura * g, 0.17 * (1 if magro else 1.2), 0.2), seg=(16, 12)), 0.018, 5, 2), "#5a4a40", ["spine_02", "spine_03"], zona=zona_pele)
    c.parte("corpo_pescoco", tubo([P("neck_01", 0.0), P("Head", 0.0)], [(0.07 * g, 0.07 * g), (0.065 * g, 0.065 * g)], lados=9), "#5a4a40", ["neck_01", "spine_03"], zona=zona_pele)
    cab = P("Head", 0.55)
    c.parte("corpo_cabeca", amassar(elipsoide(cab + Vector((0, -0.01, 0)), (0.1 * cabeca * g, 0.115 * cabeca, 0.125 * cabeca), seg=(14, 10)), 0.01, 8), "#5a4a40", ["Head"], zona=zona_pele)
    c.parte("corpo_queixo", amassar(elipsoide(cab + Vector((0, -0.065 * cabeca, -0.075 * cabeca)), (0.085 * cabeca * g, 0.07 * cabeca, 0.05 * cabeca), seg=(10, 8)), 0.008, 9), "#5a4a40", ["Head"], zona=zona_pele)
    for lado in (1, -1):
        c.parte("corpo_olho", elipsoide(cab + Vector((lado * 0.045 * cabeca, -0.1 * cabeca, 0.02 * cabeca)), (0.015, 0.012, 0.012), seg=(6, 4)), "#e8c25a", ["Head"], ruido=0.0)
    # braços e mãos
    for lado, sufixo in ((1, "l"), (-1, "r")):
        cl, ub, lb, hd = "clavicle_" + sufixo, "upperarm_" + sufixo, "lowerarm_" + sufixo, "hand_" + sufixo
        c.parte("corpo_ombro", amassar(elipsoide(P(ub, 0.05), (0.13 * braco * g, 0.12 * braco, 0.12 * braco), seg=(12, 8)), 0.012, 6), "#5a4a40", [cl, ub], zona=zona_pele)
        c.parte("corpo_braco", amassar(tubo([P(ub, 0.0), P(ub, 1.0)], [(0.105 * braco * g, 0.105 * braco * g), (0.085 * braco * g, 0.085 * braco * g)], lados=9), 0.012, 6), "#5a4a40", [ub], zona=zona_pele)
        c.parte("corpo_cotovelo", elipsoide(P(lb, 0.0), (0.09 * braco * g,) * 3, seg=(8, 6)), "#5a4a40", [ub, lb], zona=zona_pele)
        c.parte("corpo_antebraco", amassar(tubo([P(lb, 0.0), P(lb, 1.0)], [(0.085 * braco * g, 0.085 * braco * g), (0.07 * braco * g, 0.07 * braco * g)], lados=9), 0.012, 6), "#5a4a40", [lb], zona=zona_pele)
        mao = P(hd, 0.7)
        c.parte("corpo_mao", amassar(elipsoide(mao + Vector((lado * 0.03, 0, 0)), (0.075 * braco * g, 0.055 * braco, 0.07 * braco), seg=(10, 8)), 0.01, 8), "#5a4a40", [hd, lb], zona=zona_pele)
        for k, dy in enumerate((-0.04, -0.012, 0.016, 0.044)):
            c.parte("corpo_dedo", tubo([mao + Vector((lado * 0.07 * braco, dy * braco, 0.0)), mao + Vector((lado * 0.15 * braco, dy * braco * 1.1, -0.01))], [0.02 * braco, 0.013 * braco], lados=6), "#5a4a40", [hd], zona=zona_pele)
    # pernas e pés
    for lado, sufixo in ((1, "l"), (-1, "r")):
        th, cf, ft = "thigh_" + sufixo, "calf_" + sufixo, "foot_" + sufixo
        c.parte("corpo_coxa", amassar(tubo([P(th, 0.0), P(th, 1.0)], [(0.15 * perna * g, 0.15 * perna * g), (0.105 * perna * g, 0.105 * perna * g)], lados=10), 0.014, 6), "#5a4a40", [th, "pelvis"], zona=zona_pele)
        c.parte("corpo_joelho", elipsoide(P(cf, 0.0), (0.1 * perna * g,) * 3, seg=(8, 6)), "#5a4a40", [th, cf], zona=zona_pele)
        c.parte("corpo_perna", amassar(tubo([P(cf, 0.0), P(cf, 1.0)], [(0.1 * perna * g, 0.1 * perna * g), (0.07 * perna * g, 0.07 * perna * g)], lados=9), 0.012, 6), "#5a4a40", [cf], zona=zona_pele)
        pe = P(ft, 0.0)
        c.parte("corpo_pe", amassar(elipsoide(pe + Vector((0, -0.08, -0.035)), (0.075 * perna * g, 0.14 * perna, 0.05 * perna), seg=(10, 8)), 0.01, 8), "#5a4a40", [ft, cf, "ball_" + sufixo], zona=zona_pele)

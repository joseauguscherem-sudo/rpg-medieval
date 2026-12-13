"""Os três gigantes das pranchas 21, 22 e 24 do bestiário: Ogro Esmagador (barrigudo, placa de pedra nos ombros, tanga de trapos),
Ogro Arremessador (esquelético, braços longos, bolsa de pedras) e Brutamontes de Brasa (enorme, couraça de pedra, corrente).

    blender --background --python tools/blender/criaturas/ogros.py

Corpo inteiro em volta do esqueleto do herói (humanoide.corpo_inteiro); no jogo a espécie usa só este GLB em "pecas".
Saída: assets/3d/inimigos/ogros/<nome>.glb, .blend em tools/blender/fontes/criaturas/, fotos em screenshots/v2/blender/.
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import lib  # noqa: E402
import humanoide as hu  # noqa: E402
from lib import V, tubo, elipsoide, cone, caixa, amassar, hexa  # noqa: E402


def esmagador(c, arm):
    P = lambda n, t=0.0: hu.osso(arm, n, t)
    hu.corpo_inteiro(c, arm, barriga=1.55, largura=1.35, braco=1.45, perna=1.25, cabeca=0.9, zona_pele="pele_ogro")
    # placa de pedra enorme sobre os ombros e a cabeça (como na prancha)
    topo = P("spine_03", 0.9) + Vector((0, 0.02, 0.06))
    c.parte("pedra_placa", amassar(elipsoide(topo + Vector((0, 0.02, 0.1)), (0.42, 0.3, 0.12), giro=(-8, 0, 0), seg=(14, 10)), 0.05, 5), "#6a6660", ["spine_03", "neck_01", "Head"], suave=False, zona="pedra_ogro")
    for k, (dx, dy, dz, r) in enumerate(((0.2, 0.0, 0.15, 0.11), (-0.18, 0.04, 0.17, 0.1), (0.0, 0.1, 0.2, 0.12), (0.08, -0.1, 0.18, 0.09))):
        c.parte("pedra_lasca", amassar(elipsoide(topo + Vector((dx, dy, dz)), (r * 1.4, r, r * 0.8), giro=(k * 20, k * 15, 0), seg=(8, 6)), 0.04, 6, k), "#6a6660", ["spine_03", "Head"], suave=False, zona="pedra_ogro")
    # tanga de trapos: tiras penduradas na cintura
    for k in range(9):
        a = math.radians(-100 + k * 25)
        base = P("pelvis", 0.0) + Vector((math.sin(a) * 0.26, -math.cos(a) * 0.2, 0.0))
        comp = 0.3 + 0.12 * math.sin(k * 2.3)
        c.parte("trapo", caixa(base + Vector((0, 0, -comp / 2 - 0.02)), (0.12, 0.025, comp), giro=(0, 0, math.degrees(a) * 0.6 + 8 * math.sin(k))), "#5a4a3a", ["pelvis", "thigh_l", "thigh_r"], suave=False, zona="trapo_ogro")
    laco = [P("pelvis", 0.0) + Vector((math.cos(2 * math.pi * k / 16) * 0.27, math.sin(2 * math.pi * k / 16) * 0.2, 0.04)) for k in range(16)]
    c.parte("cinto_corda", tubo(laco, [0.028] * 16, lados=7, fechar=True), "#6b5a40", ["pelvis", "spine_01"], zona="trapo_ogro")


def arremessador(c, arm):
    P = lambda n, t=0.0: hu.osso(arm, n, t)
    hu.corpo_inteiro(c, arm, barriga=0.55, largura=0.85, braco=0.8, perna=0.8, cabeca=1.05, magro=True, zona_pele="pele_magra")
    # costelas à mostra: arcos finos no peito
    for k in range(5):
        z = P("spine_03", 0.2).z - 0.05 * k + 0.05
        c.parte("costela", tubo([Vector((-0.13, -0.15, z)), Vector((0.0, -0.18, z - 0.01)), Vector((0.13, -0.15, z))], [0.012, 0.012, 0.012], lados=5), "#a89888", ["spine_02", "spine_03"], zona="pele_magra")
    # corcunda: o pescoço vai adiante e a cabeça pende
    c.parte("corcunda", amassar(elipsoide(P("spine_03", 0.5) + Vector((0, 0.1, 0.08)), (0.17, 0.12, 0.13), seg=(10, 8)), 0.015, 7), "#8a7a6a", ["spine_03", "neck_01"], zona="pele_magra")
    # bolsa de couro cheia de pedras na cintura
    bolsa = P("pelvis", 0.0) + Vector((0.27, -0.06, -0.05))
    c.parte("bolsa", amassar(elipsoide(bolsa, (0.12, 0.1, 0.13), seg=(10, 8)), 0.02, 7), "#6b5a40", ["pelvis", "thigh_l"], zona="trapo_ogro")
    for k in range(4):
        c.parte("pedra_bolsa", elipsoide(bolsa + Vector((0.03 * math.cos(k * 1.7), -0.04, 0.12 + 0.01 * k)), (0.045, 0.045, 0.04), seg=(8, 6)), "#8a8780", ["pelvis", "thigh_l"], zona="pedra_ogro")
    c.parte("alca_bolsa", tubo([P("spine_03", 0.3) + Vector((-0.1, -0.1, 0.0)), P("spine_01", 0.5) + Vector((0.12, -0.12, 0.0)), bolsa + Vector((0, 0, 0.1))], [0.02, 0.02, 0.02], lados=6), "#4a3b2a", ["spine_03", "spine_01", "pelvis"], zona="trapo_ogro")
    for k in range(7):
        base = P("pelvis", 0.0) + Vector((math.cos(k * 0.9) * 0.18, -0.12 + 0.05 * math.sin(k), 0.0))
        c.parte("trapo", caixa(base + Vector((0, 0, -0.14)), (0.09, 0.02, 0.28), giro=(0, 0, 8 * k - 25)), "#6a5a4a", ["pelvis", "thigh_l", "thigh_r"], suave=False, zona="trapo_ogro")


def brutamontes(c, arm):
    P = lambda n, t=0.0: hu.osso(arm, n, t)
    hu.corpo_inteiro(c, arm, barriga=1.5, largura=1.5, braco=1.7, perna=1.3, cabeca=0.85, zona_pele="pele_ogro")
    # couraça de casca de pedra: ombros enormes e placa nas costas
    for lado, sufixo in ((1, "l"), (-1, "r")):
        c.parte("pedra_ombro", amassar(elipsoide(P("upperarm_" + sufixo, 0.0) + Vector((lado * 0.02, 0.02, 0.1)), (0.24, 0.2, 0.14), giro=(0, -lado * 14, 0), seg=(12, 8)), 0.05, 5, lado), "#5d5852", ["clavicle_" + sufixo, "upperarm_" + sufixo], suave=False, zona="pedra_brasa")
        c.parte("pedra_braco", amassar(tubo([P("lowerarm_" + sufixo, 0.0), P("lowerarm_" + sufixo, 0.7)], [(0.12, 0.12), (0.115, 0.115)], lados=8), 0.05, 6, lado), "#5d5852", ["lowerarm_" + sufixo], suave=False, zona="pedra_brasa")
    c.parte("pedra_costas", amassar(elipsoide(P("spine_03", 0.4) + Vector((0, 0.12, 0.08)), (0.4, 0.14, 0.3), giro=(-10, 0, 0), seg=(14, 10)), 0.06, 4), "#5d5852", ["spine_02", "spine_03"], suave=False, zona="casca_brasa")
    for k, (dx, dz, tam) in enumerate(((0.22, 0.28, 0.12), (-0.2, 0.3, 0.13), (0.0, 0.36, 0.14), (0.3, 0.12, 0.1), (-0.3, 0.14, 0.1))):
        base = P("spine_03", 0.4) + Vector((dx, 0.2, dz))
        c.parte("espinho_costas", cone(base, base + Vector((dx * 0.3, 0.12, 0.18)), tam * 0.6, lados=5, achata=0.6), "#d8c9a8", ["spine_03"], suave=False, ruido=0.1)
    # corrente de ferro em volta da cintura
    n = 14
    for k in range(n):
        a = 2 * math.pi * k / n
        centro = P("pelvis", 0.2) + Vector((math.cos(a) * 0.3, math.sin(a) * 0.23, 0.06))
        c.parte("elo", elipsoide(centro, (0.045, 0.02, 0.03), giro=(0, 0, math.degrees(a) + 90), seg=(8, 6)), "#6a645e", ["pelvis", "spine_01"], zona="corrente_ferro")
    for k in range(8):
        a = math.radians(-100 + k * 28)
        base = P("pelvis", 0.0) + Vector((math.sin(a) * 0.3, -math.cos(a) * 0.24, 0.0))
        comp = 0.34 + 0.1 * math.sin(k * 2.1)
        c.parte("trapo", caixa(base + Vector((0, 0, -comp / 2)), (0.13, 0.025, comp), giro=(0, 0, math.degrees(a) * 0.5)), "#4d4338", ["pelvis", "thigh_l", "thigh_r"], suave=False, zona="trapo_ogro")


VARIANTES = {"ogro_esmagador": esmagador, "ogro_arremessador": arremessador, "brutamontes": brutamontes}


def principal(quais=None):
    saida = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "ogros")
    for nome, fn in VARIANTES.items():
        if quais and nome not in quais:
            continue
        arm = hu.abrir_base()
        hu.esconder_base(["Male_Ranger", "SuperHero", "Eyes", "Eyebrows"])
        c = lib.Criatura(nome)
        c.usar_esqueleto(arm)
        fn(c, arm)
        c.mapear({"corpo_olho": "luz:#ffd23a"}, padrao=None)
        c.construir()
        c.exportar_pecas(os.path.join(saida, nome + ".glb"), os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", nome + ".blend"))
        lib._estudio = False
        lib.fotografar(os.path.join(lib.RAIZ, "screenshots", "v2", "blender"), nome, Vector((0, 0, 1.0)), 1.15, vistas=("frente", "tres_quartos"))
        print("OGRO_OK", nome)


if __name__ == "__main__":
    principal(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else None)

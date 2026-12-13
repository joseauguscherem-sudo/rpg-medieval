"""Javali de Ardósia (nível 9): corpo baixo de barril, cabeça triangular com presas curtas, crista de placas cinza.
Rig quadrúpede, queixo e placas em ossos/peças separadas. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/javali.py

Saída: assets/3d/inimigos/javali/javali.glb (animado), tools/blender/fontes/criaturas/javali.blend,
vistas em screenshots/v2/blender/javali_*.png.
Clipes: Idle, Walk, Gallop, Death, Idle_HitReact_Left/Right + Aviso_Arado (raspa o casco) e Ataque_Tranco (meia-lua de presa).
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import lib  # noqa: E402
import quadrupede as quad  # noqa: E402
from lib import V, tubo, elipsoide, cone, caixa, amassar, hexa  # noqa: E402

PELO = "#4a4037"
PELO_CLARO = "#76654f"
ARDOSIA = "#6d7479"
ARDOSIA_ESCURA = "#454b50"
MARFIM = "#e6dcc2"
CASCO = "#211c19"


def pelo_com_barriga(p):
    t = max(0.0, min(1.0, (0.55 - p.z) / 0.28))
    a, b = hexa(PELO), hexa(PELO_CLARO)
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def construir():
    lib.rb.limpar()
    sc = bpy.context.scene
    sc.render.fps = 30
    c = lib.Criatura("Javali_Ardosia")
    pts = quad.esqueleto(c, comp=1.0, hq=0.78, ho=0.92, larg=0.21, pesc=0.42, cab=0.78, cauda=0.28,
                         perna_f=(0.3, 0.3, 0.2), perna_t=(0.3, 0.32, 0.14), angulo_pesc=4, angulo_cab=-26, caudas=2)
    corpo = ["quadril", "lombo", "peito"]

    # ---- barril do corpo (quadril, meio, ombros)
    c.parte("garupa", amassar(elipsoide(V(0, -0.48, 0.78), (0.33, 0.42, 0.34), seg=(16, 12)), 0.014, 7.0), PELO, corpo, cor_fn=pelo_com_barriga)
    c.parte("barril", amassar(elipsoide(V(0, 0.0, 0.82), (0.37, 0.55, 0.38), seg=(16, 12)), 0.014, 7.0, 3.0), PELO, corpo, cor_fn=pelo_com_barriga)
    c.parte("ombros", amassar(elipsoide(V(0, 0.44, 0.92), (0.40, 0.42, 0.42), seg=(16, 12)), 0.014, 7.0, 6.0), PELO, corpo, cor_fn=pelo_com_barriga)
    # pescoço grosso e cabeça triangular
    c.parte("pescoco", amassar(tubo([V(0, 0.55, 0.98), V(0, 0.9, 0.97), V(0, 1.12, 0.9)], [(0.27, 0.28), (0.25, 0.25), (0.22, 0.21)], lados=12), 0.012, 7.0), PELO,
            ["peito", "pescoco", "cabeca"], cor_fn=pelo_com_barriga)
    c.parte("cabeca", amassar(elipsoide(V(0, 1.24, 0.86), (0.23, 0.30, 0.22), giro=(-14, 0, 0), seg=(14, 10)), 0.01, 8.0), PELO, ["cabeca"])
    c.parte("focinho", tubo([V(0, 1.38, 0.82), V(0, 1.6, 0.74), V(0, 1.76, 0.68)], [(0.16, 0.14), (0.13, 0.11), (0.11, 0.09)], lados=10), PELO, ["cabeca"], ruido=0.08)
    c.parte("nariz", elipsoide(V(0, 1.80, 0.67), (0.115, 0.06, 0.09), giro=(-14, 0, 0), seg=(10, 8)), "#2a2022", ["cabeca"], ruido=0.05)
    c.parte("queixo", tubo([V(0, 1.36, 0.72), V(0, 1.56, 0.65), V(0, 1.7, 0.61)], [(0.10, 0.07), (0.09, 0.06), (0.08, 0.05)], lados=8), PELO_CLARO, ["mandibula"], ruido=0.06)
    # presas (curvas pra cima) e dentes de baixo
    for lado in (1, -1):
        c.parte("presa", tubo([V(lado * 0.10, 1.60, 0.65), V(lado * 0.15, 1.68, 0.66), V(lado * 0.17, 1.73, 0.73), V(lado * 0.16, 1.74, 0.80)],
                              [0.035, 0.03, 0.022, 0.008], lados=7), MARFIM, ["cabeca"], ruido=0.04)
        c.parte("olho", elipsoide(V(lado * 0.175, 1.40, 0.91), (0.03, 0.035, 0.03), seg=(8, 6)), "#e0922e", ["cabeca"], ruido=0.0)
        c.parte("orelha", elipsoide(V(lado * 0.15, 1.12, 1.07), (0.04, 0.07, 0.13), giro=(10, 0, lado * 28), seg=(8, 6)), PELO, ["cabeca"], ruido=0.1)
        c.parte("sobrancelha", elipsoide(V(lado * 0.15, 1.37, 0.97), (0.07, 0.09, 0.035), giro=(0, 0, lado * -20), seg=(8, 6)), PELO, ["cabeca"], ruido=0.1)
    # ---- pernas curtas e fortes
    for nome, d in pts["pernas"].items():
        l = d["lado"]
        frente = nome[0] == "f"
        rc = (0.15, 0.17) if frente else (0.16, 0.19)
        c.parte(nome + "_coxa", tubo([d["topo"], d["joelho"]], [rc, (0.10, 0.10)], lados=9), PELO, [nome + "_cima"], ruido=0.1)
        c.parte(nome + "_junta", elipsoide(d["joelho"], (0.1, 0.1, 0.1), seg=(8, 6)), PELO, [nome + "_cima"], ruido=0.08)
        c.parte(nome + "_canela", tubo([d["joelho"], d["tornozelo"]], [(0.085, 0.09), (0.06, 0.06)], lados=8), PELO, [nome + "_baixo"], ruido=0.1)
        c.parte(nome + "_pe", tubo([d["tornozelo"], d["chao"] + V(0, 0, 0.05)], [0.06, 0.07], lados=8), PELO, [nome + "_pe"], ruido=0.06)
        c.parte(nome + "_casco", elipsoide(d["chao"] + V(0, 0.03, 0.035), (0.085, 0.11, 0.045), seg=(10, 6)), CASCO, [nome + "_pe"], ruido=0.04)
    # ---- cauda curta com tufo
    c.parte("cauda", tubo([V(0, -0.88, 0.80), V(0, -1.03, 0.76), V(0, -1.17, 0.68)], [0.045, 0.035, 0.025], lados=7), PELO, ["cauda_1", "cauda_2"], ruido=0.06)
    c.parte("tufo", elipsoide(V(0, -1.2, 0.64), (0.045, 0.07, 0.07), seg=(8, 6)), "#2f2822", ["cauda_2"], ruido=0.1)
    # ---- ardósia: crista de placas e ombreiras
    base = [(-0.72, 1.06), (-0.45, 1.12), (-0.18, 1.18), (0.1, 1.2), (0.36, 1.33), (0.6, 1.31), (0.8, 1.15)]
    for i, (fr, z) in enumerate(base):
        h = 0.26 + 0.05 * math.sin(i * 1.7)
        larg = 0.15 + 0.02 * math.cos(i * 1.3)
        # placa de ardósia inclinada pra trás: laje fina e larga, não espinho
        c.parte("placa_%d" % i, amassar(caixa(V(0, fr - 0.03, z - 0.02 + h / 2 - 0.1), (0.07, larg * 1.5, h), giro=(-18, 0, 0)), 0.01, 9.0, i), ARDOSIA, corpo + ["pescoco"], suave=False, ruido=0.1)
        c.parte("placa_lasca_%d" % i, caixa(V(0.0, fr - 0.1, z - 0.02 + h * 0.15), (0.12, larg * 1.9, h * 0.35), giro=(-8, 0, 0)), ARDOSIA_ESCURA, corpo + ["pescoco"], suave=False, ruido=0.1)
    for lado in (1, -1):
        c.parte("ombreira", amassar(elipsoide(V(lado * 0.285, 0.44, 1.2), (0.13, 0.24, 0.05), giro=(0, lado * 45, 0), seg=(10, 6)), 0.012, 8.0), ARDOSIA_ESCURA, ["peito"], suave=False, ruido=0.1)
        c.parte("placa_flanco", amassar(elipsoide(V(lado * 0.27, -0.42, 1.06), (0.12, 0.22, 0.045), giro=(0, lado * 50, 0), seg=(10, 6)), 0.012, 8.0), ARDOSIA_ESCURA, ["lombo", "quadril"], suave=False, ruido=0.1)
    # texturas do bestiário: pelo escuro de lobo no corpo e pedra de ogro nas placas de ardósia
    c.mapear({"placa": "pedra_ogro", "ombreira": "pedra_ogro", "presa": None, "olho": "luz:#ff7a1a", "nariz": None, "casco": None, "tufo": None},
             padrao="pelo_alfa")
    c.tingir("pelo_alfa", (0.62, 0.58, 0.55))
    c.construir()
    return c, pts


def animar(c):
    quad.respirar(c)
    quad.andar(c, fim=24, amp=22, flex=30, arco=5, cabeca=4)
    quad.galope(c, fim=16, amp=40, flex=44, arco=10)
    quad.reacao(c, "Idle_HitReact_Left", "esq")
    quad.reacao(c, "Idle_HitReact_Right", "dir")
    quad.morte(c)
    # Arado de Raiz: baixa a cabeça e raspa o casco duas vezes antes de investir
    raspa = lambda a, b: {"fe_cima": (a, 0, 0), "fe_baixo": (b, 0, 0), "fe_pe": (-b * 0.5, 0, 0)}
    base = {"pescoco": (26, 0, 0), "cabeca": (18, 0, 0), "peito": (7, 0, 0), "@raiz": (0, 0, -0.04)}
    quadros = {0: {}}
    for n, (a, b) in {4: (-38, 46), 7: (14, 0), 10: (-38, 46), 13: (14, 0), 16: (-34, 40)}.items():
        q = dict(base)
        q.update(raspa(a, b))
        quadros[n] = q
    quadros[20] = {"pescoco": (30, 0, 0), "cabeca": (20, 0, 0), "peito": (9, 0, 0), "@raiz": (0, 0, -0.05)}
    quadros[24] = {}
    c.clipe("Aviso_Arado", quadros, 24, repete=False)
    # Tranco de Presa: vira o focinho pra um lado e varre em meia-lua pro outro
    quadros = {
        0: {},
        6: {"pescoco": (10, 0, -38), "cabeca": (8, 0, -22), "peito": (0, 0, -8), "@raiz": (0, 0.05, 0)},
        10: {"pescoco": (-6, 0, 46), "cabeca": (-22, 0, 28), "peito": (0, 0, 14), "lombo": (0, 0, 6), "@raiz": (0, -0.28, 0.02),
             "fe_cima": (-20, 0, 0), "fd_cima": (-20, 0, 0)},
        16: {"pescoco": (-4, 0, 20), "cabeca": (-10, 0, 10), "peito": (0, 0, 6), "@raiz": (0, -0.12, 0)},
        22: {},
    }
    c.clipe("Ataque_Tranco", quadros, 22, repete=False)


def principal():
    c, pts = construir()
    animar(c)
    out = lib.os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "javali", "javali.glb")
    blend = lib.os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "javali.blend")
    fotos = lib.os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    # vistas de conferência: parado e no meio de dois golpes
    c.mostrar_quadro("Idle", 0)
    lib.fotografar(fotos, "javali", Vector((0, -0.25, 0.72)), 1.75, vistas=("frente", "lado", "tres_quartos", "costas"))
    c.mostrar_quadro("Aviso_Arado", 10)
    lib.fotografar(fotos, "javali_arado", Vector((0, -0.25, 0.72)), 1.75, vistas=("lado",))
    c.mostrar_quadro("Ataque_Tranco", 10)
    lib.fotografar(fotos, "javali_tranco", Vector((0, -0.25, 0.72)), 1.75, vistas=("tres_quartos",))
    c.mostrar_quadro("Walk", 6)
    lib.fotografar(fotos, "javali_andar", Vector((0, -0.25, 0.72)), 1.75, vistas=("lado",))
    c.mostrar_quadro("Death", 30)
    lib.fotografar(fotos, "javali_morte", Vector((0, -0.25, 0.5)), 1.75, vistas=("tres_quartos",))
    print("JAVALI_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

"""Lobo da Floresta (bestiário V5, prancha 02): magro, pernas longas, pelo desgrenhado cinza-carvão, juba eriçada no pescoço e
ombros, orelhas pontudas, cauda cheia. Substitui o lobo antigo (assets/3d/lobo/lobo.glb) e traz os clipes que o jogo usa:
Idle, Idle_2, Idle_2_HeadLow, Walk, Gallop, Gallop_Jump, Jump_ToIdle, Attack, Death, Idle_HitReact_Left/Right.

    blender --background --python tools/blender/criaturas/lobo.py

Saída: assets/3d/lobo/lobo_bestiario.glb. Em metros (um lobo comum tem ~0,8 m na cernelha).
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
from lib import V, tubo, elipsoide, cone, amassar, hexa  # noqa: E402

OLHO = "#d9b44a"
FOCINHO = "#2a2424"
DENTE = "#e8e0cc"


def ao_longo_v(a, b, t):
    return a + (b - a) * t


def construir():
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Lobo")
    pts = quad.esqueleto(c, comp=0.86, hq=0.7, ho=0.78, larg=0.11, pesc=0.3, cab=0.4, cauda=0.62,
                         perna_f=(0.36, 0.4, 0.22), perna_t=(0.34, 0.4, 0.24), angulo_pesc=14, angulo_cab=-22, caudas=3)
    corpo = ["quadril", "lombo", "peito"]
    fp, fc = pts["fim_pesc"], pts["fim_cab"]
    # tronco estreito (lobo é fundo no peito e fino na cintura)
    c.parte("garupa", amassar(elipsoide(V(0, -0.4, 0.7), (0.2, 0.34, 0.24), seg=(14, 10)), 0.02, 6), "#4a4540", corpo)
    c.parte("flanco", amassar(elipsoide(V(0, -0.02, 0.69), (0.19, 0.42, 0.22), seg=(14, 10)), 0.02, 6, 2), "#4a4540", corpo)
    c.parte("peito", amassar(elipsoide(V(0, 0.36, 0.74), (0.23, 0.34, 0.3), seg=(14, 10)), 0.02, 6, 4), "#4a4540", corpo)
    c.parte("pescoco", amassar(tubo([V(0, 0.45, 0.82), ao_longo_v(V(0, 0.45, 0.82), fp, 0.55), fp], [(0.17, 0.2), (0.14, 0.16), (0.11, 0.12)], lados=10), 0.02, 6), "#4a4540",
            ["peito", "pescoco", "cabeca"])
    c.parte("cranio", amassar(elipsoide(ao_longo_v(fp, fc, 0.25), (0.11, 0.17, 0.11), giro=(-22, 0, 0), seg=(12, 8)), 0.012, 8), "#4a4540", ["cabeca"])
    c.parte("focinho", tubo([ao_longo_v(fp, fc, 0.45), ao_longo_v(fp, fc, 0.78), fc], [(0.085, 0.075), (0.065, 0.055), (0.05, 0.042)], lados=9), "#4a4540", ["cabeca"])
    c.parte("nariz", elipsoide(fc + V(0, 0.012, 0.0), (0.04, 0.03, 0.03), seg=(8, 6)), FOCINHO, ["cabeca"], ruido=0.0)
    c.parte("queixo", tubo([ao_longo_v(fp, fc, 0.5) + V(0, 0, -0.04), ao_longo_v(fp, fc, 0.97) + V(0, 0, -0.035)], [0.04, 0.03], lados=7), "#4a4540", ["mandibula"])
    for lado in (1, -1):
        olho = ao_longo_v(fp, fc, 0.42) + V(lado * 0.085, 0.0, 0.045)
        c.parte("olho", elipsoide(olho, (0.014, 0.02, 0.016), seg=(8, 6)), OLHO, ["cabeca"], ruido=0.0)
        orelha = ao_longo_v(fp, fc, 0.1) + V(lado * 0.07, -0.03, 0.1)
        c.parte("orelha", cone(orelha, orelha + V(lado * 0.02, -0.03, 0.17), 0.06, lados=5, achata=0.45), "#4a4540", ["cabeca"], suave=False)
        # dentes à mostra
        c.parte("presa", cone(ao_longo_v(fp, fc, 0.93) + V(lado * 0.025, 0.0, -0.03), ao_longo_v(fp, fc, 0.93) + V(lado * 0.025, 0.0, -0.08), 0.009, lados=4), DENTE, ["cabeca"], ruido=0.0)
    # juba eriçada: tufos pontudos do pescoço aos ombros e ao longo do lombo
    for k, (fr, z, h) in enumerate([(0.62, 0.9, 0.13), (0.5, 1.0, 0.16), (0.36, 1.03, 0.17), (0.2, 1.0, 0.15), (0.05, 0.96, 0.12), (-0.12, 0.93, 0.1), (-0.3, 0.9, 0.09)]):
        c.parte("tufo_%d" % k, cone(V(0, fr, z - 0.12), V(0, fr - 0.13, z - 0.12 + h * 0.55 + 0.05), 0.085, lados=5, achata=0.4), "#4a4540", corpo + ["pescoco"], suave=False)
    quad.pernas(c, pts, "#4a4540", r_cima=(0.09, 0.055), r_baixo=(0.045, 0.035), cor_pe="#1a1614", pe="pata", garras="#2e2823", grossura_tras=1.12)
    # cauda cheia: três bolas de pelo em fila
    c.parte("cauda", amassar(tubo([V(0, -0.82, 0.72), V(0, -1.0, 0.66), V(0, -1.2, 0.56), V(0, -1.38, 0.46)], [(0.05, 0.05), (0.08, 0.08), (0.09, 0.09), (0.04, 0.04)], lados=8), 0.02, 7), "#4a4540",
            ["cauda_1", "cauda_2", "cauda_3"])
    c.mapear({"olho": "luz:#ffd23a", "nariz": None, "presa": None, "*_pata": None, "*_garra": None}, padrao="pelo_lobo")
    c.construir()
    return c


def animar(c):
    quad.respirar(c, forca=1.0)
    c.clipes["Idle"][0].name = "Idle"
    # Idle_2: fareja o ar e olha pros lados
    quadros = {}
    for i in range(7):
        f = i / 6
        s = math.sin(2 * math.pi * f)
        quadros[round(f * 60)] = {"pescoco": (-8 * abs(s), 0, 28 * s), "cabeca": (-6 * abs(s), 0, 14 * s), "peito": (-1 * s, 0, 4 * s), "cauda_1": (0, 0, 8 * s), "cauda_2": (0, 0, 14 * s)}
    c.clipe("Idle_2", quadros, 60)
    # Idle_2_HeadLow: aviso, cabeça baixa e rosnando
    quadros = {}
    for i in range(7):
        f = i / 6
        s = math.sin(2 * math.pi * f)
        quadros[round(f * 36)] = {"pescoco": (34 + 2 * s, 0, 0), "cabeca": (14, 0, 0), "peito": (9, 0, 0), "mandibula": (10 + 4 * s, 0, 0),
                                  "fe_cima": (-12, 0, 0), "fd_cima": (-12, 0, 0), "fe_baixo": (14, 0, 0), "fd_baixo": (14, 0, 0), "@raiz": (0, 0, -0.05), "cauda_1": (-12, 0, 0)}
    c.clipe("Idle_2_HeadLow", quadros, 36)
    quad.andar(c, fim=22, amp=26, flex=30, arco=3, cabeca=3)
    quad.galope(c, fim=14, amp=44, flex=48, arco=14)
    # salto: estica o corpo no ar, e a aterrissagem
    esticado = {"peito": (-12, 0, 0), "pescoco": (-16, 0, 0), "cabeca": (-8, 0, 0), "quadril": (10, 0, 0), "mandibula": (24, 0, 0),
                "fe_cima": (-60, 0, 0), "fd_cima": (-60, 0, 0), "fe_baixo": (-14, 0, 0), "fd_baixo": (-14, 0, 0),
                "te_cima": (58, 0, 0), "td_cima": (58, 0, 0), "te_baixo": (-12, 0, 0), "td_baixo": (-12, 0, 0), "cauda_1": (14, 0, 0), "cauda_2": (10, 0, 0)}
    encolhido = {"peito": (8, 0, 0), "pescoco": (6, 0, 0), "quadril": (-8, 0, 0), "@raiz": (0, 0, -0.12),
                 "fe_cima": (-30, 0, 0), "fd_cima": (-30, 0, 0), "fe_baixo": (34, 0, 0), "fd_baixo": (34, 0, 0),
                 "te_cima": (-22, 0, 0), "td_cima": (-22, 0, 0), "te_baixo": (30, 0, 0), "td_baixo": (30, 0, 0)}
    c.clipe("Gallop_Jump", {0: encolhido, 5: esticado, 14: esticado, 20: encolhido}, 20, repete=False)
    c.clipe("Jump_ToIdle", {0: encolhido, 8: {"@raiz": (0, 0, -0.04)}, 16: {}}, 16, repete=False)
    # mordida: avança a cabeça e fecha a boca
    c.clipe("Attack", {0: {}, 3: {"pescoco": (10, 0, 0), "cabeca": (-6, 0, 0), "mandibula": (34, 0, 0), "@raiz": (0, 0.05, 0), "peito": (6, 0, 0)},
                       6: {"pescoco": (-6, 0, 0), "cabeca": (-4, 0, 0), "mandibula": (0, 0, 0), "@raiz": (0, -0.34, 0), "peito": (-4, 0, 0), "fe_cima": (-30, 0, 0), "fd_cima": (-30, 0, 0)},
                       10: {"@raiz": (0, -0.12, 0)}, 14: {}}, 14, repete=False)
    quad.reacao(c, "Idle_HitReact_Left", "esq")
    quad.reacao(c, "Idle_HitReact_Right", "dir")
    quad.morte(c, queda=0.5)


def principal():
    c = construir()
    animar(c)
    out = os.path.join(lib.RAIZ, "assets", "3d", "lobo", "lobo_bestiario.glb")
    blend = os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "lobo.blend")
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    centro = Vector((0, -0.2, 0.65))
    c.mostrar_quadro("Idle", 0)
    lib.fotografar(fotos, "lobo", centro, 1.45, vistas=("tres_quartos", "lado"))
    c.mostrar_quadro("Gallop_Jump", 9)
    lib.fotografar(fotos, "lobo_salto", centro, 1.45, vistas=("lado",))
    print("LOBO_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

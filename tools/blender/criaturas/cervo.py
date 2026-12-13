"""Cervo de Chifres Partidos (nível 23): quadrúpede alto, galhada assimétrica com um lado quebrado, pelagem cinza com barro.
Galhadas rígidas presas ao crânio. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/cervo.py

Clipes: Idle, Walk, Gallop, Death, Idle_HitReact_Left/Right + Aviso_Foice (raspa o chifre no chão), Ataque_Foice (varre a frente),
Aviso_Coice (firma os quadris) e Ataque_Coice (chuta pra trás).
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

PELO = "#7a7366"
BARRO = "#5a4a38"
CLARO = "#b9b1a2"
OSSO = "#bdac8c"
OSSO_QUEBRA = "#e3d6bb"


def pelagem(p):
    a, b, c = hexa(PELO), hexa(BARRO), hexa(CLARO)
    lama = max(0.0, min(1.0, (0.62 - p.z) / 0.3)) * 0.85
    mancha = max(0.0, min(1.0, lib.noise.noise(p * 3.1) * 2.2 + 0.1)) * 0.5
    t = max(lama, mancha * (1.0 if p.z < 1.0 else 0.0))
    rgb = [a[i] * (1 - t) + b[i] * t for i in range(3)]
    if p.y > 0.28 and p.z > 0.75:                                     # mancha clara na garupa (y>0 é o rabo)
        rgb = [rgb[i] * 0.55 + c[i] * 0.45 for i in range(3)]
    return tuple(rgb)


def galhada(c, lado, quebrada, base):
    cor_t = OSSO
    if not quebrada:
        feixe = [base, base + V(lado * 0.07, -0.04, 0.16), base + V(lado * 0.15, -0.1, 0.32), base + V(lado * 0.2, -0.02, 0.5), base + V(lado * 0.19, 0.1, 0.62)]
        rs = [0.034, 0.03, 0.024, 0.018, 0.008]
        pontas = [(1, (0.03, 0.12, 0.13)), (2, (0.04, 0.12, 0.17)), (3, (0.03, 0.1, 0.14)), (2, (0.07, -0.1, 0.12))]
    else:
        feixe = [base, base + V(lado * 0.06, -0.04, 0.15), base + V(lado * 0.1, -0.08, 0.27)]
        rs = [0.036, 0.032, 0.028]
        pontas = [(1, (0.03, 0.1, 0.11))]
    c.parte("galhada", tubo(feixe, rs, lados=7), cor_t, ["cabeca"], ruido=0.1)
    for i, (k, d) in enumerate(pontas):
        a = feixe[k]
        c.parte("ponta", tubo([a, a + V(lado * d[0], d[1], d[2])], [0.02, 0.006], lados=5), cor_t, ["cabeca"], ruido=0.08)
    if quebrada:                                                     # toco rachado e lasca solta
        topo = feixe[-1]
        c.parte("quebra", cone(topo - V(0, 0, 0.02), topo + V(lado * 0.02, 0.0, 0.07), 0.026, lados=5), OSSO_QUEBRA, ["cabeca"], suave=False, ruido=0.05)


def construir():
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Cervo_Chifres_Partidos")
    pts = quad.esqueleto(c, comp=1.0, hq=1.02, ho=1.12, larg=0.16, pesc=0.55, cab=0.42, cauda=0.18,
                         perna_f=(0.36, 0.4, 0.24), perna_t=(0.36, 0.4, 0.2), angulo_pesc=52, angulo_cab=-38, caudas=2)
    corpo = ["quadril", "lombo", "peito"]
    fp, fc = pts["fim_pesc"], pts["fim_cab"]
    c.parte("garupa", amassar(elipsoide(V(0, -0.42, 1.0), (0.25, 0.4, 0.28), seg=(14, 10)), 0.01, 6), PELO, corpo, cor_fn=pelagem)
    c.parte("barril", amassar(elipsoide(V(0, 0.0, 1.03), (0.27, 0.56, 0.3), seg=(14, 10)), 0.01, 6, 2), PELO, corpo, cor_fn=pelagem)
    c.parte("peito", amassar(elipsoide(V(0, 0.4, 1.1), (0.27, 0.4, 0.33), seg=(14, 10)), 0.01, 6, 4), PELO, corpo, cor_fn=pelagem)
    base_pesc = V(0, 0.5, 1.16)
    c.parte("pescoco", amassar(tubo([base_pesc, ao_longo_v(base_pesc, fp, 0.5), fp], [(0.17, 0.2), (0.12, 0.14), (0.085, 0.09)], lados=10), 0.008, 6), PELO,
            ["peito", "pescoco", "cabeca"], cor_fn=pelagem)
    c.parte("cranio", elipsoide(ao_longo_v(fp, fc, 0.25), (0.115, 0.18, 0.115), giro=(-38, 0, 0), seg=(12, 8)), PELO, ["cabeca"], cor_fn=pelagem)
    c.parte("focinho", tubo([ao_longo_v(fp, fc, 0.3), ao_longo_v(fp, fc, 0.7), fc], [(0.092, 0.088), (0.074, 0.07), (0.06, 0.056)], lados=9), PELO, ["cabeca"], ruido=0.06)
    c.parte("nariz", elipsoide(fc + V(0, 0.015, 0.0), (0.05, 0.035, 0.04), seg=(8, 6)), "#1f1a1a", ["cabeca"], ruido=0.03)
    c.parte("queixo", tubo([ao_longo_v(fp, fc, 0.4) + V(0, 0, -0.045), ao_longo_v(fp, fc, 0.95) + V(0, 0, -0.04)], [0.042, 0.032], lados=7), CLARO, ["mandibula"], ruido=0.05)
    for lado in (1, -1):
        olho = ao_longo_v(fp, fc, 0.3) + V(lado * 0.085, 0.0, 0.035)
        c.parte("olho", elipsoide(olho, (0.018, 0.022, 0.02), seg=(8, 6)), "#1b1410", ["cabeca"], ruido=0.0)
        orelha = ao_longo_v(fp, fc, 0.05) + V(lado * 0.1, 0.02, 0.06)
        c.parte("orelha", elipsoide(orelha, (0.028, 0.12, 0.065), giro=(18, 0, lado * 40), seg=(8, 6)), PELO, ["cabeca"], ruido=0.1)
    base_g = ao_longo_v(fp, fc, 0.08) + V(0, -0.02, 0.07)
    galhada(c, 1, False, base_g + V(0.05, 0, 0))
    galhada(c, -1, True, base_g + V(-0.05, 0, 0))
    quad.pernas(c, pts, PELO, r_cima=(0.125, 0.065), r_baixo=(0.05, 0.036), cor_pe="#2a231d", cor_fn=pelagem, ruido=0.08)
    for lado in (1, -1):                                                     # coxas e ombros: tapam a emenda das pernas finas
        c.parte("coxa_grande", amassar(elipsoide(V(lado * 0.15, -0.38, 0.93), (0.12, 0.22, 0.24), seg=(10, 8)), 0.008, 6), PELO, ["quadril", "lombo"], cor_fn=pelagem)
        c.parte("ombro_grande", amassar(elipsoide(V(lado * 0.15, 0.4, 1.0), (0.1, 0.17, 0.22), seg=(10, 8)), 0.008, 6), PELO, ["peito"], cor_fn=pelagem)
    c.parte("cauda", elipsoide(V(0, -0.9, 1.02), (0.06, 0.1, 0.09), giro=(-30, 0, 0), seg=(8, 6)), CLARO, ["cauda_1", "cauda_2"], ruido=0.08)
    c.mapear({"galhada": "casca_oca", "ponta": "casca_oca", "quebra": None, "olho": "luz:#b8ff9a", "nariz": None, "*casco": None}, padrao="pelo_geada")
    c.tingir("pelo_geada", (0.62, 0.56, 0.48))
    c.tingir("casca_oca", (1.25, 1.15, 0.95))
    c.construir()
    return c, pts


def ao_longo_v(a, b, t):
    return a + (b - a) * t


def animar(c):
    quad.respirar(c, forca=0.8)
    quad.andar(c, fim=26, amp=20, flex=26, arco=3, cabeca=6)
    quad.galope(c, fim=18, amp=36, flex=40, arco=9)
    quad.reacao(c, "Idle_HitReact_Left", "esq")
    quad.reacao(c, "Idle_HitReact_Right", "dir")
    quad.morte(c, queda=0.9)
    # Foice de Galhada: baixa a cabeça, raspa o chifre no chão e varre pra frente
    c.clipe("Aviso_Foice", {
        0: {}, 6: {"pescoco": (35, 0, 0), "cabeca": (35, 0, 12), "peito": (6, 0, 0), "fe_cima": (-18, 0, 0), "fe_baixo": (30, 0, 0)},
        12: {"pescoco": (48, 0, -6), "cabeca": (32, 0, 18), "peito": (8, 0, 0), "fe_cima": (-30, 0, 0), "fe_baixo": (40, 0, 0), "fe_pe": (-14, 0, 0)},
        18: {"pescoco": (42, 0, 4), "cabeca": (30, 0, 22), "peito": (8, 0, 0), "fe_cima": (-8, 0, 0)},
        22: {"pescoco": (38, 0, 4), "cabeca": (30, 0, 24), "peito": (7, 0, 0)}}, 22, repete=False)
    c.clipe("Ataque_Foice", {
        0: {"pescoco": (38, 0, 4), "cabeca": (30, 0, 24), "peito": (7, 0, 0)},
        5: {"pescoco": (-22, 0, 34), "cabeca": (-24, 0, 14), "peito": (-3, 0, 12), "lombo": (0, 0, 5), "@raiz": (0, -0.22, 0)},
        9: {"pescoco": (-30, 0, -34), "cabeca": (-22, 0, -22), "peito": (-3, 0, -14), "@raiz": (0, -0.3, 0)},
        16: {"pescoco": (-6, 0, -8), "cabeca": (-6, 0, -6), "@raiz": (0, -0.1, 0)},
        22: {}}, 22, repete=False)
    # Coice de Tronco: firma os quadris (baixa a garupa) e chuta as duas traseiras pra trás
    c.clipe("Aviso_Coice", {
        0: {}, 8: {"quadril": (6, 0, 0), "lombo": (4, 0, 0), "peito": (-8, 0, 0), "pescoco": (-6, 0, 0), "te_cima": (-14, 0, 0), "td_cima": (-14, 0, 0), "te_baixo": (12, 0, 0), "td_baixo": (12, 0, 0)},
        16: {"quadril": (4, 0, 0), "peito": (-10, 0, 0), "pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "te_cima": (-20, 0, 0), "td_cima": (-20, 0, 0), "te_baixo": (16, 0, 0), "td_baixo": (16, 0, 0)}}, 16, repete=False)
    c.clipe("Ataque_Coice", {
        0: {"quadril": (4, 0, 0), "peito": (-10, 0, 0), "pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "te_cima": (-20, 0, 0), "td_cima": (-20, 0, 0), "te_baixo": (16, 0, 0), "td_baixo": (16, 0, 0)},
        4: {"peito": (10, 0, 0), "pescoco": (12, 0, 0), "cabeca": (6, 0, 0), "te_cima": (66, 0, 0), "td_cima": (66, 0, 0), "te_baixo": (-6, 0, 0), "td_baixo": (-6, 0, 0),
            "te_pe": (14, 0, 0), "td_pe": (14, 0, 0), "@raiz": (0, -0.04, 0.0)},
        10: {"peito": (4, 0, 0), "te_cima": (30, 0, 0), "td_cima": (30, 0, 0)},
        16: {}}, 16, repete=False)


def principal():
    c, pts = construir()
    animar(c)
    out = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "cervo", "cervo.glb")
    blend = os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "cervo.blend")
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    centro = Vector((0, -0.2, 1.0))
    c.mostrar_quadro("Idle", 0)
    lib.fotografar(fotos, "cervo", centro, 1.9, vistas=("frente", "lado", "tres_quartos"))
    c.mostrar_quadro("Aviso_Foice", 12)
    lib.fotografar(fotos, "cervo_foice", centro, 1.9, vistas=("tres_quartos",))
    c.mostrar_quadro("Ataque_Coice", 4)
    lib.fotografar(fotos, "cervo_coice", centro, 1.9, vistas=("lado",))
    print("CERVO_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

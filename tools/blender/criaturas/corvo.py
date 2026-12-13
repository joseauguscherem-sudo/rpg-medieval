"""Corvo de Campanário (nível 12): ave de nuca longa, bico curvo e asas com pontas falhadas, penas pretas foscas.
Rig de duas asas e pescoço. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/corvo.py

Clipes: Voo (bate as asas, parado no ar), Voo_Rapido, Pousado (no chão, asas dobradas), Death + Aviso_Rasante (guincho, asas pra cima),
Rasante (mergulho), Aviso_Cortina (abre as asas no chão) e Ataque_Cortina (bate as asas abertas).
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

PENA = "#202127"
PENA_CLARA = "#34353f"
BICO = "#3b3a3f"
OLHO = "#d4bf5e"


def penas(p):
    a, b = hexa(PENA), hexa(PENA_CLARA)
    t = max(0.0, min(1.0, lib.noise.noise(p * 6.0) * 1.2 + 0.4)) * 0.6
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def construir():
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Corvo_de_Campanario")
    c.osso("raiz", V(0, 0, 0), V(0, 0, 0.2))
    c.osso("corpo", V(0, -0.3, 0.62), V(0, 0.28, 0.72), "raiz")
    c.osso("pescoco_1", V(0, 0.28, 0.72), V(0, 0.44, 0.94), "corpo")
    c.osso("pescoco_2", V(0, 0.44, 0.94), V(0, 0.5, 1.14), "pescoco_1")
    c.osso("cabeca", V(0, 0.5, 1.14), V(0, 0.64, 1.16), "pescoco_2")
    c.osso("bico_baixo", V(0, 0.6, 1.13), V(0, 0.82, 1.08), "cabeca")
    c.osso("cauda", V(0, -0.3, 0.66), V(0, -0.8, 0.56), "corpo")
    for lado, n in ((1, "e"), (-1, "d")):
        c.osso("asa_%s_1" % n, V(lado * 0.14, 0.08, 0.76), V(lado * 0.52, 0.0, 0.8), "corpo")
        c.osso("asa_%s_2" % n, V(lado * 0.52, 0.0, 0.8), V(lado * 0.98, -0.1, 0.8), "asa_%s_1" % n)
        c.osso("asa_%s_3" % n, V(lado * 0.98, -0.1, 0.8), V(lado * 1.5, -0.22, 0.76), "asa_%s_2" % n)
        c.osso("pe_%s_1" % n, V(lado * 0.1, -0.04, 0.56), V(lado * 0.1, 0.02, 0.3), "corpo")
        c.osso("pe_%s_2" % n, V(lado * 0.1, 0.02, 0.3), V(lado * 0.1, 0.1, 0.0), "pe_%s_1" % n)
    corpo = ["corpo"]
    c.parte("peito", amassar(elipsoide(V(0, 0.1, 0.68), (0.21, 0.3, 0.23), giro=(-12, 0, 0), seg=(14, 10)), 0.012, 9), PENA, corpo + ["pescoco_1"], cor_fn=penas, ruido=0.1)
    c.parte("lombo", amassar(elipsoide(V(0, -0.2, 0.66), (0.17, 0.3, 0.17), giro=(8, 0, 0), seg=(12, 8)), 0.01, 9, 3), PENA, corpo, cor_fn=penas, ruido=0.1)
    # pescoço longo (a nuca é a marca da ave) e cabeça
    c.parte("pescoco", amassar(tubo([V(0, 0.26, 0.76), V(0, 0.4, 0.92), V(0, 0.48, 1.1)], [(0.11, 0.12), (0.075, 0.08), (0.07, 0.07)], lados=10), 0.01, 9), PENA,
            ["corpo", "pescoco_1", "pescoco_2"], cor_fn=penas, ruido=0.1)
    c.parte("cabeca", elipsoide(V(0, 0.56, 1.15), (0.075, 0.12, 0.08), seg=(12, 8)), PENA, ["cabeca"], cor_fn=penas, ruido=0.08)
    c.parte("bico", tubo([V(0, 0.64, 1.15), V(0, 0.76, 1.145), V(0, 0.86, 1.1), V(0, 0.9, 1.04)], [(0.045, 0.04), (0.04, 0.034), (0.03, 0.024), (0.008, 0.008)], lados=7), BICO, ["cabeca"], ruido=0.05)
    c.parte("bico_baixo", tubo([V(0, 0.6, 1.12), V(0, 0.72, 1.1), V(0, 0.8, 1.075)], [(0.03, 0.02), (0.026, 0.018), (0.012, 0.01)], lados=6), BICO, ["bico_baixo"], ruido=0.05)
    for lado in (1, -1):
        c.parte("olho", elipsoide(V(lado * 0.068, 0.6, 1.17), (0.016, 0.02, 0.02), seg=(8, 6)), OLHO, ["cabeca"], ruido=0.0)
        c.parte("sombra_olho", elipsoide(V(lado * 0.062, 0.6, 1.175), (0.026, 0.034, 0.03), seg=(8, 6)), "#0f0f12", ["cabeca"], ruido=0.0)
    # cauda de leque, penas de pontas irregulares
    for k in range(-3, 4):
        comp = 0.42 - abs(k) * 0.03 + (0.04 if k % 2 else 0)
        c.parte("pena_cauda", elipsoide(V(k * 0.05, -0.56 - abs(k) * 0.01, 0.6 - abs(k) * 0.008), (0.03, comp * 0.5, 0.008), giro=(8, 0, k * 6), seg=(8, 5)), PENA, ["cauda"], cor_fn=penas, ruido=0.06)
    for lado, n in ((1, "e"), (-1, "d")):
        osso = lambda i: "asa_%s_%d" % (n, i)
        # braço e antebraço (cobertas) e dedo
        c.parte("asa_braco", amassar(tubo([V(lado * 0.14, 0.08, 0.76), V(lado * 0.52, 0.0, 0.8)], [(0.09, 0.075), (0.07, 0.055)], lados=8), 0.008, 9), PENA, [osso(1)], cor_fn=penas, ruido=0.1)
        c.parte("asa_antebraco", amassar(tubo([V(lado * 0.52, 0.0, 0.8), V(lado * 0.98, -0.1, 0.8)], [(0.07, 0.05), (0.05, 0.035)], lados=8), 0.008, 9), PENA, [osso(2)], cor_fn=penas, ruido=0.1)
        # secundárias (no antebraço) e primárias (na mão), com pontas falhadas
        for k in range(7):
            x = 0.5 + k * 0.068
            comp = 0.42 + 0.04 * math.sin(k * 1.3) - (0.1 if k in (2, 5) else 0)
            c.parte("secundaria", amassar(elipsoide(V(lado * (x + 0.02), -0.04 - comp * 0.5, 0.79 - k * 0.002), (0.036, comp * 0.5, 0.008), giro=(0, 0, lado * -4), seg=(8, 5)), 0.006, 12, k), PENA, [osso(2), osso(1)], cor_fn=penas, ruido=0.08, suave=True)
        for k in range(7):
            x = 0.98 + k * 0.062
            comp = 0.6 - k * 0.045 - (0.13 if k in (1, 4) else 0)      # as falhas: duas primárias quebradas
            c.parte("primaria", amassar(elipsoide(V(lado * (x + 0.02), -0.18 - comp * 0.5 + k * 0.01, 0.775 - k * 0.003), (0.03, comp * 0.5, 0.007), giro=(0, 0, lado * -10 - lado * k * 1.2), seg=(8, 5)), 0.006, 12, k + 9), PENA, [osso(3), osso(2)], cor_fn=penas, ruido=0.08)
        c.parte("mao", amassar(tubo([V(lado * 0.98, -0.1, 0.8), V(lado * 1.5, -0.22, 0.76)], [(0.045, 0.035), (0.012, 0.01)], lados=6), 0.006, 9), PENA, [osso(3)], cor_fn=penas, ruido=0.08)
        pe1, pe2 = "pe_%s_1" % n, "pe_%s_2" % n
        c.parte("perna", tubo([V(lado * 0.1, -0.04, 0.56), V(lado * 0.1, 0.02, 0.3)], [0.045, 0.026], lados=7), "#4a3f3a", [pe1], ruido=0.08)
        c.parte("canela", tubo([V(lado * 0.1, 0.02, 0.3), V(lado * 0.1, 0.1, 0.03)], [0.022, 0.02], lados=6), "#4a3f3a", [pe2], ruido=0.08)
        for g in (-1, 0, 1):
            c.parte("garra", tubo([V(lado * 0.1, 0.1, 0.03), V(lado * 0.1 + g * 0.035, 0.2, 0.012)], [0.014, 0.006], lados=5), "#2a2325", [pe2], ruido=0.03)
        c.parte("garra_tras", tubo([V(lado * 0.1, 0.1, 0.03), V(lado * 0.1, 0.02, 0.012)], [0.014, 0.006], lados=5), "#2a2325", [pe2], ruido=0.03)
    c.mapear({"bico": None, "olho": "luz:#ffe680", "sombra_olho": None, "perna": None, "canela": None, "garra": None}, padrao="pena_raio")
    c.tingir("pena_raio", (0.7, 0.7, 0.78))
    c.construir()
    return c


def batida(c, nome, fim, amp, lado_atraso=0.0, base_cima=18.0):
    """Ciclo de voo: as duas asas sobem e descem em onda (ombro, cotovelo, mão com atraso)."""
    quadros = {}
    n = 8
    for i in range(n + 1):
        f = (i % n) / n
        q = {}
        for lado, nm in ((-1, "e"), (1, "d")):                 # ry<0 levanta a asa esquerda; ry>0 levanta a direita
            sinal = -lado * -1
            s1 = math.sin(2 * math.pi * f)
            s2 = math.sin(2 * math.pi * f - 0.7)
            s3 = math.sin(2 * math.pi * f - 1.4)
            q["asa_%s_1" % nm] = (0, lado * (-(base_cima + amp * s1)), 0)
            q["asa_%s_2" % nm] = (0, lado * (-(amp * 0.7 * s2)), lado * 6 * s2)
            q["asa_%s_3" % nm] = (0, lado * (-(amp * 0.8 * s3)), lado * 10 * s3)
        s = math.sin(2 * math.pi * f)
        q["@raiz"] = (0, 0, -0.05 * s)
        q["corpo"] = (-3 * s, 0, 0)
        q["pescoco_1"] = (3 * s, 0, 0)
        q["cauda"] = (6 * s, 0, 0)
        for nm in ("e", "d"):
            q["pe_%s_1" % nm] = (-30, 0, 0)
            q["pe_%s_2" % nm] = (40, 0, 0)
        quadros[round(i * fim / n)] = q
    c.clipe(nome, quadros, fim)


def dobrada():
    q = {}
    for lado, nm in ((1, "e"), (-1, "d")):
        q["asa_%s_1" % nm] = (0, 0, lado * 78)
        q["asa_%s_2" % nm] = (0, 0, lado * -160)
        q["asa_%s_3" % nm] = (0, 0, lado * 158)
    return q


def aberta(cima=10.0):
    q = {}
    for lado, nm in ((1, "e"), (-1, "d")):
        q["asa_%s_1" % nm] = (0, lado * -cima, 0)
        q["asa_%s_2" % nm] = (0, lado * -cima * 0.6, 0)
        q["asa_%s_3" % nm] = (0, lado * -cima * 0.4, 0)
    return q


def animar(c):
    batida(c, "Voo", 20, 22, base_cima=16)
    batida(c, "Voo_Rapido", 12, 30, base_cima=12)
    # Pousado: no chão, asas dobradas, respirando
    quadros = {}
    for i, s in enumerate((0, 1, 0, -1, 0)):
        q = dobrada()
        q["@raiz"] = (0, 0, 0)
        q["corpo"] = (-14 + 0.8 * s, 0, 0)
        q["pescoco_1"] = (-6 + s, 0, 0)
        q["pescoco_2"] = (14 - 1.5 * s, 0, 0)
        q["cabeca"] = (-4, 0, 6 * s)
        for nm in ("e", "d"):
            q["pe_%s_1" % nm] = (-10, 0, 0)
            q["pe_%s_2" % nm] = (14, 0, 0)
        quadros[i * 12] = q
    c.clipe("Pousado", quadros, 48)
    morta = dobrada()
    morta.update({"raiz": (0, -90, 0), "@raiz": (0.6, 0, -0.02), "pescoco_1": (14, 0, 16), "pescoco_2": (20, 0, 20), "cabeca": (0, 0, 26), "bico_baixo": (24, 0, 0),
                  "pe_e_1": (-60, 0, 0), "pe_d_1": (-40, 0, 0), "pe_e_2": (60, 0, 0), "pe_d_2": (50, 0, 0)})
    caindo = aberta(-30.0)
    caindo["@raiz"] = (0, 0, -0.3)
    caindo["raiz"] = (0, -30, 0)
    c.clipe("Death", {0: aberta(10.0), 8: caindo, 20: morta, 34: morta}, 34, repete=False)
    # Aviso_Rasante: pousa/levanta, abre o bico (guincho) e ergue as asas
    alto = aberta(52.0)
    alto.update({"pescoco_1": (-14, 0, 0), "pescoco_2": (-20, 0, 0), "cabeca": (-22, 0, 0), "bico_baixo": (30, 0, 0), "corpo": (14, 0, 0), "@raiz": (0, 0, 0.1)})
    c.clipe("Aviso_Rasante", {0: aberta(14.0), 8: alto, 16: alto, 22: alto}, 22, repete=False)
    mergulho = aberta(-8.0)
    for nm, lado in (("e", 1), ("d", -1)):
        mergulho["asa_%s_1" % nm] = (0, 0, lado * 55)
        mergulho["asa_%s_2" % nm] = (0, 0, lado * -70)
        mergulho["asa_%s_3" % nm] = (0, 0, lado * 30)
    mergulho.update({"corpo": (60, 0, 0), "pescoco_1": (-25, 0, 0), "pescoco_2": (-30, 0, 0), "cabeca": (-8, 0, 0), "@raiz": (0, -0.7, -0.15),
                     "pe_e_1": (-50, 0, 0), "pe_d_1": (-50, 0, 0), "pe_e_2": (30, 0, 0), "pe_d_2": (30, 0, 0)})
    pouso = dobrada()
    pouso.update({"corpo": (-20, 0, 0), "@raiz": (0, -1.1, -0.35), "pe_e_1": (-40, 0, 0), "pe_d_1": (-40, 0, 0), "pe_e_2": (50, 0, 0), "pe_d_2": (50, 0, 0)})
    c.clipe("Rasante", {0: alto, 6: mergulho, 12: mergulho, 20: pouso, 30: pouso}, 30, repete=False)
    # Cortina de Penas: abre as asas no chão, dá duas batidas largas
    base = dobrada()
    base.update({"corpo": (-14, 0, 0)})
    larga = aberta(24.0)
    larga.update({"corpo": (-14, 0, 0), "pescoco_1": (-8, 0, 0), "cabeca": (-10, 0, 0), "bico_baixo": (20, 0, 0)})
    c.clipe("Aviso_Cortina", {0: base, 8: larga, 14: larga}, 14, repete=False)
    cima = aberta(58.0)
    cima.update({"corpo": (-14, 0, 0), "cabeca": (-10, 0, 0), "bico_baixo": (20, 0, 0)})
    baixo = aberta(-35.0)
    baixo.update({"corpo": (-8, 0, 0), "@raiz": (0, 0, 0.12), "cabeca": (-4, 0, 0)})
    c.clipe("Ataque_Cortina", {0: larga, 4: cima, 8: baixo, 12: cima, 16: baixo, 24: base}, 24, repete=False)


def principal():
    c = construir()
    animar(c)
    out = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "corvo", "corvo.glb")
    blend = os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "corvo.blend")
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    centro = Vector((0, 0, 0.7))
    c.mostrar_quadro("Pousado", 0)
    lib.fotografar(fotos, "corvo", centro, 1.35, vistas=("frente", "lado", "tres_quartos"))
    c.mostrar_quadro("Voo", 5)
    lib.fotografar(fotos, "corvo_voo", centro, 1.35, vistas=("frente", "tres_quartos"))
    c.mostrar_quadro("Rasante", 8)
    lib.fotografar(fotos, "corvo_rasante", centro, 1.35, vistas=("lado",))
    c.mostrar_quadro("Ataque_Cortina", 4)
    lib.fotografar(fotos, "corvo_cortina", centro, 1.35, vistas=("tres_quartos",))
    print("CORVO_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

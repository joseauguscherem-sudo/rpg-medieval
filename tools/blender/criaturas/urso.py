"""Urso da Casca (nível 38): peito pesado, patas da frente largas, placas de casca de árvore nas omoplatas.
Rig de quatro apoios com transição pra bípede. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/urso.py

Clipes: Idle, Walk, Gallop, Death, Idle_HitReact_Left/Right + Aviso_Patas (levanta e mostra o peito), Ataque_Patas (duas batidas),
Aviso_Abraco (levanta e abre as patas) e Ataque_Abraco (fecha as patas).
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

PELO = "#3f3027"
PELO_CLARO = "#6e5a46"
CASCA = "#5b4630"
MUSGO = "#4e6b36"
GARRA = "#d9d0b8"


def pelagem(p):
    a, b = hexa(PELO), hexa(PELO_CLARO)
    t = max(0.0, min(1.0, (0.55 - p.z) / 0.3)) * 0.5
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def casca_e_musgo(p):
    a, b = hexa(CASCA), hexa(MUSGO)
    t = max(0.0, min(1.0, lib.noise.noise(p * 5.0 + Vector((3, 1, 2))) * 1.6 + 0.1)) * 0.7
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def construir():
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Urso_da_Casca")
    pts = quad.esqueleto(c, comp=1.1, hq=0.86, ho=1.02, larg=0.3, pesc=0.4, cab=0.52, cauda=0.12,
                         perna_f=(0.34, 0.34, 0.3), perna_t=(0.34, 0.34, 0.3), angulo_pesc=-4, angulo_cab=-22, caudas=1)
    corpo = ["quadril", "lombo", "peito"]
    fp, fc = pts["fim_pesc"], pts["fim_cab"]
    c.parte("garupa", amassar(elipsoide(V(0, -0.5, 0.88), (0.44, 0.46, 0.42), seg=(16, 12)), 0.02, 5), PELO, corpo, cor_fn=pelagem, ruido=0.16)
    c.parte("barril", amassar(elipsoide(V(0, -0.05, 0.94), (0.5, 0.62, 0.48), seg=(16, 12)), 0.02, 5, 2), PELO, corpo, cor_fn=pelagem, ruido=0.16)
    c.parte("peito", amassar(elipsoide(V(0, 0.3, 1.02), (0.55, 0.5, 0.54), seg=(16, 12)), 0.02, 5, 4), PELO, corpo, cor_fn=pelagem, ruido=0.16)
    c.parte("pescoco", amassar(tubo([V(0, 0.55, 1.08), ao_longo_v(V(0, 0.55, 1.08), fp, 0.55), fp], [(0.32, 0.34), (0.28, 0.28), (0.25, 0.25)], lados=12), 0.015, 5), PELO,
            ["peito", "pescoco", "cabeca"], cor_fn=pelagem, ruido=0.16)
    c.parte("cranio", amassar(elipsoide(ao_longo_v(fp, fc, 0.2), (0.23, 0.26, 0.21), giro=(-22, 0, 0), seg=(14, 10)), 0.012, 6), PELO, ["cabeca"], ruido=0.14)
    c.parte("focinho", tubo([ao_longo_v(fp, fc, 0.4), ao_longo_v(fp, fc, 0.75), fc], [(0.15, 0.13), (0.125, 0.105), (0.1, 0.085)], lados=10), PELO_CLARO, ["cabeca"], ruido=0.1)
    c.parte("nariz", elipsoide(fc + V(0, 0.01, 0.01), (0.075, 0.05, 0.055), seg=(8, 6)), "#171212", ["cabeca"], ruido=0.0)
    c.parte("queixo", tubo([ao_longo_v(fp, fc, 0.5) + V(0, 0, -0.07), ao_longo_v(fp, fc, 0.95) + V(0, 0, -0.06)], [0.08, 0.06], lados=8), PELO_CLARO, ["mandibula"], ruido=0.08)
    c.parte("dentes", caixa(ao_longo_v(fp, fc, 0.9) + V(0, 0, -0.045), (0.14, 0.04, 0.012)), "#e8e0cc", ["cabeca"], ruido=0.0)
    for lado in (1, -1):
        c.parte("orelha", elipsoide(ao_longo_v(fp, fc, 0.05) + V(lado * 0.19, -0.02, 0.17), (0.07, 0.04, 0.075), giro=(0, 0, lado * 20), seg=(8, 6)), PELO, ["cabeca"], ruido=0.1)
        c.parte("olho", elipsoide(ao_longo_v(fp, fc, 0.38) + V(lado * 0.13, 0.0, 0.07), (0.022, 0.026, 0.022), seg=(8, 6)), "#d6a02e", ["cabeca"], ruido=0.0)
        # ombros enormes e placas de casca nas omoplatas
        c.parte("ombro", amassar(elipsoide(V(lado * 0.33, 0.36, 0.9), (0.2, 0.3, 0.36), seg=(10, 8)), 0.015, 5), PELO, ["peito"], cor_fn=pelagem, ruido=0.14)
        c.parte("coxa", amassar(elipsoide(V(lado * 0.3, -0.5, 0.82), (0.16, 0.3, 0.34), seg=(10, 8)), 0.015, 5), PELO, ["quadril", "lombo"], cor_fn=pelagem, ruido=0.14)
        for k, (dx, fr, z, tam, gx) in enumerate([(0.4, 0.36, 1.3, (0.12, 0.46, 0.4), 38), (0.36, 0.1, 1.32, (0.1, 0.4, 0.34), 32), (0.44, 0.3, 1.1, (0.12, 0.44, 0.3), 58)]):
            c.parte("casca_%d" % k, amassar(caixa(V(lado * dx, fr, z), tam, giro=(8 * k - 6, lado * gx, lado * 4)), 0.02, 7, k + lado), CASCA, ["peito"], suave=False, ruido=0.16, cor_fn=casca_e_musgo)
    for k, (fr, z) in enumerate([(-0.3, 1.42), (-0.05, 1.46), (-0.45, 1.3)]):
        c.parte("casca_dorso_%d" % k, amassar(caixa(V((-1) ** k * 0.12, fr, z - 0.08), (0.24, 0.3, 0.08), giro=(0, (-1) ** k * 14, 0)), 0.02, 7, k), CASCA, ["lombo", "peito"], suave=False, ruido=0.14, cor_fn=casca_e_musgo)
    quad.pernas(c, pts, PELO, r_cima=(0.23, 0.16), r_baixo=(0.14, 0.11), cor_pe="#241b16", pe="pata", garras=GARRA, cor_fn=pelagem, ruido=0.15, grossura_tras=1.0)
    c.parte("cauda", elipsoide(V(0, -0.98, 0.86), (0.09, 0.1, 0.09), seg=(8, 6)), PELO, ["cauda_1"], ruido=0.1)
    c.mapear({"casca": "casca_anciao", "nariz": None, "olho": "luz:#ffb82e", "dentes": None, "*garra": None, "*_pata": None}, padrao="pelo_alfa")
    c.tingir("pelo_alfa", (0.7, 0.62, 0.55))
    c.construir()
    return c, pts


def ao_longo_v(a, b, t):
    return a + (b - a) * t


def levantar(grau=52, altura=0.42, frente=0.0):
    """Pose do corpo em pé: gira tudo pra cima, desce as patas de trás ao chão e abre as da frente."""
    q = {"raiz": (-grau, 0, 0), "@raiz": (0, frente, altura)}
    for p in ("te", "td"):
        q[p + "_cima"] = (grau + 6, 0, 0)
        q[p + "_baixo"] = (-6, 0, 0)
        q[p + "_pe"] = (-4, 0, 0)
    q["pescoco"] = (-12, 0, 0)
    q["cabeca"] = (-8, 0, 0)
    q["mandibula"] = (12, 0, 0)
    return q


def animar(c):
    quad.respirar(c, forca=1.2, cabeca=1.0)
    quad.andar(c, fim=28, amp=18, flex=22, balanco=4, arco=3, cabeca=5)
    quad.galope(c, fim=20, amp=30, flex=34, arco=8)
    quad.reacao(c, "Idle_HitReact_Left", "esq")
    quad.reacao(c, "Idle_HitReact_Right", "dir")
    quad.morte(c, queda=0.85)
    em_pe = levantar()
    abre = dict(em_pe)
    abre.update({"fe_cima": (-70, 0, -35), "fd_cima": (-70, 0, 35), "fe_baixo": (-25, 0, 0), "fd_baixo": (-25, 0, 0), "peito": (6, 0, 0)})
    alto = dict(em_pe)
    alto.update({"fe_cima": (-125, 0, -12), "fd_cima": (-125, 0, 12), "fe_baixo": (-20, 0, 0), "fd_baixo": (-20, 0, 0)})
    baixo = dict(em_pe)
    baixo.update({"fe_cima": (-20, 0, -6), "fd_cima": (-20, 0, 6), "fe_baixo": (-34, 0, 0), "fd_baixo": (-34, 0, 0), "peito": (10, 0, 0), "pescoco": (8, 0, 0), "@raiz": (0, -0.1, 0.4)})
    c.clipe("Aviso_Patas", {0: {}, 8: em_pe, 14: abre, 20: abre}, 20, repete=False)
    c.clipe("Ataque_Patas", {0: abre, 3: alto, 7: baixo, 11: alto, 15: baixo, 22: em_pe, 28: {}}, 28, repete=False)
    larga = dict(em_pe)
    larga.update({"fe_cima": (-80, 0, -55), "fd_cima": (-80, 0, 55), "fe_baixo": (-10, 0, 0), "fd_baixo": (-10, 0, 0), "peito": (8, 0, 0), "mandibula": (20, 0, 0)})
    junta = dict(em_pe)
    junta.update({"fe_cima": (-70, 0, 18), "fd_cima": (-70, 0, -18), "fe_baixo": (-40, 0, 0), "fd_baixo": (-40, 0, 0), "peito": (12, 0, 0), "pescoco": (10, 0, 0), "@raiz": (0, -0.08, 0.4)})
    c.clipe("Aviso_Abraco", {0: {}, 8: em_pe, 16: larga, 22: larga}, 22, repete=False)
    c.clipe("Ataque_Abraco", {0: larga, 5: junta, 10: junta, 18: em_pe, 24: {}}, 24, repete=False)


def principal():
    c, pts = construir()
    animar(c)
    out = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "urso", "urso.glb")
    blend = os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "urso.blend")
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    centro = Vector((0, -0.2, 1.0))
    c.mostrar_quadro("Idle", 0)
    lib.fotografar(fotos, "urso", centro, 1.9, vistas=("frente", "lado", "tres_quartos"))
    c.mostrar_quadro("Aviso_Patas", 18)
    lib.fotografar(fotos, "urso_patas", centro, 1.9, vistas=("lado", "tres_quartos"))
    c.mostrar_quadro("Ataque_Abraco", 5)
    lib.fotografar(fotos, "urso_abraco", centro, 1.9, vistas=("tres_quartos",))
    print("URSO_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

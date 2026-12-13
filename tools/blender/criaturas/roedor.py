"""Roedor de Raiz (nível 14): baixo e comprido, quatro patas curtas, focinho rombo, unha de escavador, dorso terroso.
Rig curto e animação específica de cavar. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/roedor.py

Clipes: Idle, Walk, Gallop, Death, Idle_HitReact_Left/Right + Cavar (afunda no chão), Saida_Tunel (pula pra fora mordendo),
Dentes (bate os incisivos duas vezes) e Arranque (avança e freia).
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

TERRA = "#6e5a41"
BARRIGA = "#a08a68"
RAIZ = "#3a2c1d"
MUSGO = "#58763a"
DENTE = "#e8c25a"


def terroso(p):
    a, b, c = hexa(TERRA), hexa(BARRIGA), hexa("#4f4030")
    t = max(0.0, min(1.0, (0.36 - p.z) / 0.18))
    barro = max(0.0, lib.noise.noise(p * 4.0) * 1.4) * 0.5
    rgb = [a[i] * (1 - t) + b[i] * t for i in range(3)]
    return tuple(rgb[i] * (1 - barro) + c[i] * barro for i in range(3))


def construir():
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Roedor_de_Raiz")
    pts = quad.esqueleto(c, comp=0.62, hq=0.4, ho=0.44, larg=0.2, pesc=0.14, cab=0.34, cauda=0.42,
                         perna_f=(0.2, 0.2, 0.14), perna_t=(0.22, 0.2, 0.12), angulo_pesc=0, angulo_cab=-14, caudas=3)
    corpo = ["quadril", "lombo", "peito"]
    fp, fc = pts["fim_pesc"], pts["fim_cab"]
    c.parte("garupa", amassar(elipsoide(V(0, -0.3, 0.4), (0.27, 0.34, 0.25), seg=(14, 10)), 0.015, 6), TERRA, corpo, cor_fn=terroso, ruido=0.15)
    c.parte("barril", amassar(elipsoide(V(0, 0.0, 0.42), (0.3, 0.42, 0.28), seg=(14, 10)), 0.015, 6, 2), TERRA, corpo, cor_fn=terroso, ruido=0.15)
    c.parte("ombros", amassar(elipsoide(V(0, 0.3, 0.43), (0.29, 0.3, 0.27), seg=(14, 10)), 0.015, 6, 4), TERRA, corpo, cor_fn=terroso, ruido=0.15)
    c.parte("cranio", amassar(elipsoide(ao_longo_v(fp, fc, 0.3), (0.19, 0.24, 0.18), giro=(-14, 0, 0), seg=(14, 10)), 0.01, 7), TERRA, ["cabeca"], cor_fn=terroso, ruido=0.12)
    c.parte("focinho", elipsoide(ao_longo_v(fp, fc, 0.85), (0.13, 0.17, 0.115), giro=(-14, 0, 0), seg=(12, 8)), "#8a7357", ["cabeca"], ruido=0.1)
    c.parte("nariz", elipsoide(fc + V(0, 0.07, 0.0), (0.05, 0.035, 0.04), seg=(8, 6)), "#b56a6a", ["cabeca"], ruido=0.02)
    c.parte("queixo", elipsoide(ao_longo_v(fp, fc, 0.85) + V(0, 0.0, -0.085), (0.09, 0.15, 0.04), seg=(10, 6)), BARRIGA, ["mandibula"], ruido=0.08)
    for lado in (1, -1):
        c.parte("incisivo", caixa(fc + V(lado * 0.028, -0.01, -0.075), (0.036, 0.03, 0.12), giro=(-6, 0, 0)), DENTE, ["cabeca"], suave=False, ruido=0.04)
        c.parte("incisivo_baixo", caixa(fc + V(lado * 0.022, -0.04, -0.17), (0.028, 0.026, 0.09)), DENTE, ["mandibula"], suave=False, ruido=0.04)
        c.parte("olho", elipsoide(ao_longo_v(fp, fc, 0.42) + V(lado * 0.15, 0.0, 0.05), (0.022, 0.026, 0.024), seg=(8, 6)), "#15100c", ["cabeca"], ruido=0.0)
        c.parte("orelha", elipsoide(ao_longo_v(fp, fc, 0.1) + V(lado * 0.13, -0.04, 0.12), (0.045, 0.02, 0.06), giro=(0, 0, lado * 20), seg=(8, 6)), "#8a6a5a", ["cabeca"], ruido=0.08)
    quad.pernas(c, pts, TERRA, r_cima=(0.1, 0.075), r_baixo=(0.06, 0.05), cor_pe="#5a4630", pe="pata", garras="#cfc4a8", cor_fn=terroso, ruido=0.12, grossura_tras=1.0)
    # unhas de escavador: garras grandes e curvas nas patas da frente
    for nome in ("fe", "fd"):
        d = pts["pernas"][nome]
        for k in (-1, 0, 1):
            base = d["chao"] + V(k * 0.035, 0.1, 0.03)
            c.parte(nome + "_unha", tubo([base, base + V(k * 0.015, 0.1, -0.015), base + V(k * 0.025, 0.17, 0.0)], [0.018, 0.014, 0.004], lados=5), "#d8cdb0", [nome + "_pe"], ruido=0.02)
    # dorso terroso: raízes e tufos de musgo nas costas
    for k, (fr, z, giro) in enumerate([(-0.3, 0.62, 10), (-0.05, 0.69, -8), (0.2, 0.7, 12), (0.38, 0.66, -14)]):
        base = V((-1) ** k * 0.06, fr, z - 0.06)
        c.parte("raiz_dorso", tubo([base, base + V(0.04, -0.06, 0.12), base + V(-0.03 * (-1) ** k, -0.12, 0.2)], [0.03, 0.02, 0.008], lados=6), RAIZ, ["lombo", "peito"], ruido=0.12)
        c.parte("musgo", amassar(elipsoide(base + V(0, 0.0, 0.0), (0.1, 0.12, 0.05), seg=(8, 6)), 0.02, 9, k), MUSGO, ["lombo", "peito"], ruido=0.2)
    c.parte("cauda", tubo([V(0, -0.62, 0.4), V(0, -0.82, 0.34), V(0, -1.0, 0.3), V(0, -1.12, 0.3)], [0.045, 0.035, 0.025, 0.012], lados=6), "#7d6a56", ["cauda_1", "cauda_2", "cauda_3"], ruido=0.08)
    c.mapear({"incisivo": None, "olho": "luz:#ff3a2a", "nariz": None, "*unha": None, "*garra": None, "orelha": None, "raiz_dorso": "casca_oca", "musgo": "musgo_folhas",
              "*_pata": None}, padrao="pelo_peconha")
    c.construir()
    return c, pts


def ao_longo_v(a, b, t):
    return a + (b - a) * t


def animar(c):
    quad.respirar(c, forca=1.3, cabeca=1.2)
    quad.andar(c, fim=14, amp=30, flex=26, arco=4, cabeca=6, salto=0.0)
    quad.galope(c, fim=10, amp=44, flex=40, arco=14)
    quad.reacao(c, "Idle_HitReact_Left", "esq")
    quad.reacao(c, "Idle_HitReact_Right", "dir")
    quad.morte(c, queda=0.4)
    cava = lambda a, b: {"fe_cima": (a, 0, 0), "fe_baixo": (b, 0, 0), "fd_cima": (b * 0.4 - 20, 0, 0), "fd_baixo": (a * -0.3, 0, 0)}
    base = {"pescoco": (28, 0, 0), "cabeca": (22, 0, 0), "peito": (10, 0, 0)}
    q = {0: {}}
    for n, (a, b, fundo) in {3: (-50, 40, 0.0), 6: (24, -10, -0.06), 9: (-50, 40, -0.12), 12: (24, -10, -0.2), 15: (-50, 40, -0.3), 18: (24, -10, -0.4)}.items():
        d = dict(base)
        d.update(cava(a, b))
        d["@raiz"] = (0, 0, fundo)
        q[n] = d
    q[22] = {"@raiz": (0, 0, -0.42), "pescoco": (30, 0, 0), "cabeca": (22, 0, 0)}
    c.clipe("Cavar", q, 22, repete=False)
    c.clipe("Saida_Tunel", {
        0: {"@raiz": (0, 0, -0.42), "pescoco": (30, 0, 0)},
        5: {"@raiz": (0, -0.2, 0.28), "pescoco": (-16, 0, 0), "cabeca": (-12, 0, 0), "mandibula": (34, 0, 0), "fe_cima": (-50, 0, 0), "fd_cima": (-50, 0, 0), "peito": (-8, 0, 0)},
        9: {"@raiz": (0, -0.34, 0.06), "mandibula": (2, 0, 0), "pescoco": (4, 0, 0), "fe_cima": (-20, 0, 0), "fd_cima": (-20, 0, 0)},
        16: {"@raiz": (0, -0.1, 0)}, 20: {}}, 20, repete=False)
    c.clipe("Dentes", {
        0: {}, 3: {"pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "mandibula": (30, 0, 0), "peito": (4, 0, 0)},
        5: {"pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "mandibula": (0, 0, 0), "peito": (4, 0, 0)},
        8: {"pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "mandibula": (30, 0, 0), "peito": (6, 0, 0), "quadril": (4, 0, 0)},
        10: {"pescoco": (-10, 0, 0), "cabeca": (-8, 0, 0), "mandibula": (0, 0, 0), "peito": (6, 0, 0), "quadril": (4, 0, 0)},
        14: {"peito": (8, 0, 0), "quadril": (6, 0, 0)}}, 14, repete=False)
    c.clipe("Arranque", {
        0: {"peito": (8, 0, 0), "quadril": (6, 0, 0)},
        3: {"@raiz": (0, -0.3, 0.05), "pescoco": (-12, 0, 0), "mandibula": (26, 0, 0), "fe_cima": (-44, 0, 0), "fd_cima": (-44, 0, 0), "te_cima": (40, 0, 0), "td_cima": (40, 0, 0)},
        7: {"@raiz": (0, -0.5, 0.0), "pescoco": (-6, 0, 0), "mandibula": (4, 0, 0), "fe_cima": (-10, 0, 0), "fd_cima": (-10, 0, 0), "te_cima": (14, 0, 0), "td_cima": (14, 0, 0)},
        12: {"@raiz": (0, -0.5, 0.0)}, 18: {}}, 18, repete=False)


def principal():
    c, pts = construir()
    animar(c)
    out = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "roedor", "roedor.glb")
    blend = os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "roedor.blend")
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    c.exportar(out, blend)
    centro = Vector((0, -0.25, 0.4))
    c.mostrar_quadro("Idle", 0)
    lib.fotografar(fotos, "roedor", centro, 1.0, vistas=("frente", "lado", "tres_quartos"))
    c.mostrar_quadro("Cavar", 12)
    lib.fotografar(fotos, "roedor_cavar", centro, 1.0, vistas=("tres_quartos",))
    c.mostrar_quadro("Saida_Tunel", 5)
    lib.fotografar(fotos, "roedor_saida", centro, 1.0, vistas=("tres_quartos",))
    print("ROEDOR_OK", list(c.clipes))


if __name__ == "__main__":
    principal()

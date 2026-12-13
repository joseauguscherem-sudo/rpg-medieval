"""Lenhador Oco (nível 60): porte humano, tronco em casca oca, antebraços espessos, raízes nos calcanhares.
Rig humanoide (esqueleto do herói) e machado como prop separado. Bestiário V5 (docs/v2/bestiario.json).

    blender --background --python tools/blender/criaturas/lenhador.py

Saída: assets/3d/inimigos/lenhador/lenhador.glb (peças no esqueleto do herói), assets/3d/armas/machado_oco.glb (prop na mão,
origem no cabo, lâmina pra +Z), .blend em tools/blender/fontes/criaturas/ e fotos em screenshots/v2/blender/.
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

CASCA = "#4a3727"
CASCA_CLARA = "#6b5238"
MUSGO = "#4f6b34"
OCO = "#0d0907"
BRASA = "#e59a35"
FERRO = "#5b5852"
FERRUGEM = "#7a4a2a"
CABO = "#5a4129"


def casca(p):
    a, b = hexa(CASCA), hexa(CASCA_CLARA)
    t = max(0.0, min(1.0, lib.noise.noise(p * 11.0) * 1.5 + 0.3)) * 0.8
    return tuple(a[i] * (1 - t) + b[i] * t for i in range(3))


def pecas(c):
    # tronco oco: lascas de casca em volta do peito, com um vão na frente que mostra o escuro de dentro
    n = 10
    for k in range(n):
        ang = math.radians(-90 + 36 + k * (360 - 72) / (n - 1))
        h = 0.5 + 0.1 * math.sin(k * 2.1)
        z = 1.22 + 0.04 * math.cos(k * 1.7)
        centro = Vector((math.cos(ang) * 0.205, math.sin(ang) * 0.17 + 0.012, z))
        c.parte("lasca", amassar(caixa(centro, (0.17, 0.055, h), giro=(0, 0, math.degrees(ang) + 90 + 6 * math.sin(k))), 0.018, 8, k), CASCA, ["spine_01", "spine_02", "spine_03"], suave=False, ruido=0.14, cor_fn=casca)
    c.parte("oco", elipsoide(Vector((0, -0.075, 1.22)), (0.11, 0.05, 0.3), seg=(10, 8)), OCO, ["spine_02", "spine_03"], ruido=0.0)
    for k, (x, z) in enumerate(((0.04, 1.1), (-0.05, 1.22), (0.03, 1.34), (-0.03, 1.05))):
        c.parte("fungo", elipsoide(Vector((x, -0.115, z)), (0.016, 0.01, 0.016), seg=(6, 4)), BRASA, ["spine_02"], ruido=0.0)
    for lado, ossos_ in ((1, ["clavicle_l", "upperarm_l"]), (-1, ["clavicle_r", "upperarm_r"])):
        c.parte("ombro_casca", amassar(elipsoide(Vector((lado * 0.21, 0.055, 1.47)), (0.13, 0.12, 0.075), giro=(0, -lado * 16, 0), seg=(12, 8)), 0.014, 8, lado), CASCA, ossos_, suave=False, ruido=0.14, cor_fn=casca)
        c.parte("musgo", amassar(elipsoide(Vector((lado * 0.23, 0.05, 1.52)), (0.075, 0.07, 0.03), seg=(8, 6)), 0.012, 9, lado), MUSGO, ossos_, ruido=0.2)
    # antebraços grossos de casca (e punhos)
    for lado, osso_ in ((1, "lowerarm_l"), (-1, "lowerarm_r")):
        c.parte("antebraco_casca", amassar(tubo([Vector((lado * 0.5, 0.065, 1.425)), Vector((lado * 0.74, 0.065, 1.425))], [(0.1, 0.1), (0.082, 0.082)], lados=10), 0.014, 9), CASCA, [osso_], ruido=0.14, cor_fn=casca)
        for k in range(3):
            x = 0.56 + k * 0.07
            c.parte("anel_casca", tubo([Vector((lado * x, 0.065, 1.425)), Vector((lado * (x + 0.025), 0.065, 1.425))], [(0.112, 0.112), (0.112, 0.112)], lados=9), CASCA_CLARA, [osso_], ruido=0.12)
    # raízes que saem dos calcanhares e entram no chão
    for lado, ossos_ in ((1, ["calf_l", "foot_l"]), (-1, ["calf_r", "foot_r"])):
        for k, (dx, dy) in enumerate(((0.0, 0.22), (0.05, 0.16), (-0.05, 0.13))):
            base = Vector((lado * 0.089 + lado * dx * 0.2, 0.055, 0.14))
            c.parte("raiz", tubo([base, base + Vector((lado * dx * 0.7, dy * 0.4, -0.03)), base + Vector((lado * dx * 1.2, dy, -0.115)), base + Vector((lado * dx * 1.5, dy * 1.6, -0.125))], [0.03, 0.026, 0.018, 0.008], lados=6), CASCA_CLARA, ossos_, ruido=0.12)
    # cabeça: máscara de nó de madeira, galhos na cabeça
    c.parte("mascara_no", amassar(elipsoide(Vector((0, -0.04, 1.665)), (0.112, 0.085, 0.118), seg=(14, 10)), 0.01, 10), CASCA, ["Head"], suave=False, ruido=0.12, cor_fn=casca)
    for lado in (1, -1):
        c.parte("olho_oco", elipsoide(Vector((lado * 0.045, -0.118, 1.69)), (0.026, 0.02, 0.034), seg=(8, 6)), OCO, ["Head"], ruido=0.0)
        c.parte("olho_brasa", elipsoide(Vector((lado * 0.045, -0.126, 1.69)), (0.009, 0.008, 0.013), seg=(6, 4)), BRASA, ["Head"], ruido=0.0)
    c.parte("boca_oca", elipsoide(Vector((0, -0.122, 1.6)), (0.04, 0.015, 0.03), seg=(8, 6)), OCO, ["Head"], ruido=0.0)
    for lado, (dx, topo, ang) in ((1, (0.06, 2.02, 12)), (-1, (0.05, 1.96, -16))):
        base = Vector((lado * 0.055, 0.02, 1.78))
        c.parte("galho", tubo([base, base + Vector((lado * 0.05, 0.0, 0.12)), base + Vector((lado * dx * 1.4, 0.02, topo - 1.78))], [0.022, 0.017, 0.008], lados=6), CASCA, ["Head"], ruido=0.1, cor_fn=casca)
        folha = base + Vector((lado * 0.06, 0.0, 0.16))
        c.parte("broto", elipsoide(folha, (0.03, 0.012, 0.045), giro=(0, 0, lado * 30), seg=(6, 4)), MUSGO, ["Head"], ruido=0.1)
    c.parte("musgo_cabeca", amassar(elipsoide(Vector((0, 0.02, 1.78)), (0.1, 0.09, 0.04), seg=(10, 6)), 0.012, 9), MUSGO, ["Head"], ruido=0.2)


def machado():
    """Prop do machado: origem no meio do cabo (a mão), lâmina pra +Z (como as outras armas)."""
    lib.rb.limpar()
    m = lib.Criatura("Machado_Oco")
    m.parte("cabo", amassar(tubo([Vector((0, 0, -0.38)), Vector((0.004, 0, 0.1)), Vector((0, 0, 0.62))], [0.024, 0.022, 0.026], lados=8), 0.006, 12), CABO, ["x"], ruido=0.16)
    m.parte("pomo", elipsoide(Vector((0, 0, -0.4)), (0.034, 0.034, 0.03), seg=(8, 6)), CASCA, ["x"], ruido=0.1)
    # lâmina larga e gasta pra frente (-Y), com chanfro, presa por duas braçadeiras de ferro
    m.parte("lamina", amassar(caixa(Vector((0, -0.16, 0.5)), (0.03, 0.26, 0.2), giro=(0, 0, 0)), 0.006, 12), FERRO, ["x"], suave=False, ruido=0.16)
    m.parte("fio", caixa(Vector((0, -0.295, 0.5)), (0.012, 0.03, 0.26), giro=(0, 0, 0)), "#a5a49e", ["x"], suave=False, ruido=0.1)
    m.parte("cabeca_ferro", caixa(Vector((0, -0.01, 0.5)), (0.065, 0.075, 0.12)), FERRUGEM, ["x"], suave=False, ruido=0.18)
    m.parte("costas", caixa(Vector((0, 0.07, 0.5)), (0.05, 0.1, 0.09)), FERRO, ["x"], suave=False, ruido=0.14)
    for z in (0.43, 0.57):
        m.parte("braçadeira", tubo([Vector((0, 0, z)), Vector((0, 0, z + 0.02))], [(0.045, 0.045), (0.045, 0.045)], lados=8), "#3a3732", ["x"], ruido=0.08)
    # raiz enroscada: serpenteia no cabo e prende a lâmina (o machado "preso numa raiz")
    pts = [Vector((0.02 * math.cos(k * 1.1), 0.02 * math.sin(k * 1.1), -0.3 + k * 0.095)) for k in range(10)]
    m.parte("raiz", tubo(pts, [0.012] * 10, lados=5), CASCA_CLARA, ["x"], ruido=0.12)
    m.parte("musgo", amassar(elipsoide(Vector((0.0, -0.12, 0.62)), (0.03, 0.06, 0.02), seg=(8, 6)), 0.008, 9), MUSGO, ["x"], ruido=0.2)
    m.construir(estatico=True)
    return m


def principal():
    saida = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "lenhador", "lenhador.glb")
    arm = hu.abrir_base((0.3, 0.22, 0.16))
    c = lib.Criatura("Lenhador_Oco")
    c.usar_esqueleto(arm)
    pecas(c)
    c.mapear({"oco": None, "fungo": "luz:#ff9a2a", "olho_brasa": "luz:#ff9a2a", "olho": None, "boca_oca": None, "musgo": "musgo_folhas", "broto": None, "ombro_casca": "casca_oca",
              "antebraco_casca": "casca_anciao", "anel_casca": "casca_anciao"}, padrao="casca_oca")
    c.construir()
    c.exportar_pecas(saida, os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "lenhador.blend"))
    lib._estudio = False
    lib.fotografar(os.path.join(lib.RAIZ, "screenshots", "v2", "blender"), "lenhador", Vector((0, 0, 1.0)), 1.15, vistas=("frente", "tres_quartos", "costas"))
    m = machado()
    m.exportar_estatico(os.path.join(lib.RAIZ, "assets", "3d", "armas", "machado_oco.glb"), os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "machado_oco.blend"))
    lib._estudio = False
    lib.fotografar(os.path.join(lib.RAIZ, "screenshots", "v2", "blender"), "machado_oco", Vector((0, 0, 0.1)), 0.55, vistas=("tres_quartos",))
    print("LENHADOR_OK")


if __name__ == "__main__":
    principal()

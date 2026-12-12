"""Os bandidos do bestiário V5: Espadachim (máscara costurada e ombreira de metal), Atirador (capuz pontudo, tecido carvão),
Bandido do Escudo (guarda quadrada) e Capitão (máscara lisa de ferro, manto assimétrico, chaves grandes).

    blender --background --python tools/blender/criaturas/bandidos.py

Saída: assets/3d/inimigos/bandidos/<nome>.glb (só as peças novas, ligadas ao esqueleto do herói), .blend em
tools/blender/fontes/criaturas/ e fotos em screenshots/v2/blender/. No jogo, vão em "pecas" da espécie junto com a roupa base.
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

COURO = "#4d3b2b"
COURO_ESCURO = "#2c2119"
PANO = "#8b7b5e"
CARVAO = "#2b2d31"
ACO = "#8e949b"
ACO_ESCURO = "#5a5f66"
FERRO = "#3e4247"
LATAO = "#b08a3c"
FIO = "#1b1612"

CABECA_C = Vector((0, 0.0, 1.67))            # centro da cabeça (a cara olha pra -Y)


def laco(c, nome, centro, rx, ry, esp, cor, ossos, n=18, ruido=0.1, cor_fn=None):
    """Faixa em volta (cinto, bandana, lenço)."""
    pts = [centro + Vector((math.cos(2 * math.pi * k / n) * rx, math.sin(2 * math.pi * k / n) * ry, 0)) for k in range(n)]
    c.parte(nome, tubo(pts, [esp] * n, lados=8, fechar=True), cor, ossos, ruido=ruido, cor_fn=cor_fn)


def pontos_costura(c, centro, cor=FIO):
    for k in range(-2, 3):
        c.parte("costura", caixa(centro + Vector((k * 0.021, -0.004, 0.0)), (0.005, 0.006, 0.042), giro=(0, 0, 8 * k)), cor, ["Head"], suave=False, ruido=0.0)
    c.parte("fio", caixa(centro + Vector((0, -0.004, 0.0)), (0.11, 0.004, 0.005)), cor, ["Head"], suave=False, ruido=0.0)


def correias(c, ossos_peito=("spine_03", "spine_02")):
    """Bandoleira cruzando o peito e cinto grosso com fivela."""
    a, b = Vector((-0.17, -0.07, 1.5)), Vector((0.19, -0.08, 1.02))
    c.parte("bandoleira", tubo([a, a + (b - a) * 0.5 + Vector((0, -0.045, 0)), b], [(0.03, 0.012), (0.03, 0.012), (0.03, 0.012)], lados=6), COURO_ESCURO, list(ossos_peito) + ["pelvis"], ruido=0.1)
    laco(c, "cinto", Vector((0, 0.01, 1.04)), 0.2, 0.15, 0.028, COURO_ESCURO, ["pelvis", "spine_01"])
    c.parte("fivela", caixa(Vector((0, -0.158, 1.04)), (0.06, 0.016, 0.05)), LATAO, ["pelvis"], suave=False, ruido=0.04)
    for k, x in enumerate((0.13, -0.13)):
        c.parte("bolsa", amassar(elipsoide(Vector((x, -0.13 + 0.04 * k, 1.01)), (0.05, 0.035, 0.05), seg=(8, 6)), 0.008, 8), COURO, ["pelvis"], ruido=0.1)


def espadachim(c):
    c.parte("mascara", amassar(elipsoide(Vector((0, -0.045, 1.625)), (0.104, 0.085, 0.058), seg=(14, 8)), 0.004, 9), PANO, ["Head"], ruido=0.12)
    pontos_costura(c, Vector((0, -0.128, 1.625)))
    laco(c, "tira_mascara", Vector((0, 0.0, 1.64)), 0.112, 0.112, 0.012, COURO_ESCURO, ["Head"])
    laco(c, "bandana", Vector((0, 0.0, 1.76)), 0.108, 0.115, 0.017, "#6a2f27", ["Head"], ruido=0.14)
    c.parte("no_bandana", elipsoide(Vector((0.04, 0.115, 1.755)), (0.03, 0.025, 0.035), seg=(8, 6)), "#6a2f27", ["Head"], ruido=0.1)
    c.parte("ponta_bandana", tubo([Vector((0.04, 0.125, 1.745)), Vector((0.06, 0.17, 1.68)), Vector((0.07, 0.2, 1.6))], [0.014, 0.012, 0.006], lados=5), "#6a2f27", ["Head", "neck_01"], ruido=0.1)
    # ombreira de metal só no ombro esquerdo: duas placas empilhadas com rebites
    base = Vector((0.2, 0.055, 1.465))
    c.parte("ombreira", amassar(elipsoide(base + Vector((0.045, 0, 0.0)), (0.14, 0.115, 0.07), giro=(0, -16, 0), seg=(12, 8)), 0.006, 7), ACO, ["clavicle_l", "upperarm_l"], ruido=0.1)
    c.parte("ombreira_2", amassar(elipsoide(base + Vector((0.06, 0, 0.045)), (0.105, 0.09, 0.05), giro=(0, -18, 0), seg=(12, 8)), 0.006, 7, 3), ACO_ESCURO, ["clavicle_l", "upperarm_l"], ruido=0.1)
    for k in range(5):
        a = math.radians(-70 + k * 35)
        c.parte("rebite", elipsoide(base + Vector((0.045 + math.sin(a) * 0.12, math.cos(a) * 0.09, 0.052)), (0.011, 0.011, 0.009), seg=(6, 4)), LATAO, ["clavicle_l", "upperarm_l"], ruido=0.0)
    correias(c)
    # bainha na cintura esquerda
    c.parte("bainha", tubo([Vector((0.2, -0.02, 1.0)), Vector((0.24, -0.05, 0.78)), Vector((0.27, -0.1, 0.5))], [(0.03, 0.018), (0.028, 0.016), (0.02, 0.012)], lados=6), COURO_ESCURO, ["pelvis", "thigh_l"], ruido=0.08)


def atirador(c):
    c.parte("capuz", amassar(elipsoide(Vector((0, 0.05, 1.685)), (0.128, 0.122, 0.13), seg=(14, 10)), 0.006, 9), CARVAO, ["Head"], ruido=0.1)
    c.parte("capuz_ponta", amassar(tubo([Vector((0, 0.09, 1.76)), Vector((0, 0.15, 1.88)), Vector((0, 0.24, 1.98))], [(0.1, 0.1), (0.055, 0.055), (0.012, 0.012)], lados=9), 0.004, 8), CARVAO, ["Head", "neck_01"], ruido=0.1)
    laco(c, "gola", Vector((0, 0.01, 1.52)), 0.115, 0.105, 0.034, "#3a3c42", ["neck_01", "spine_03"], ruido=0.14)
    c.parte("lenco", amassar(elipsoide(Vector((0, -0.07, 1.585)), (0.1, 0.05, 0.05), seg=(10, 6)), 0.004, 9), "#25272b", ["Head", "neck_01"], ruido=0.1)
    # aljava nas costas com penas
    c.parte("aljava", tubo([Vector((0.11, 0.17, 1.0)), Vector((0.05, 0.19, 1.3)), Vector((-0.02, 0.2, 1.58))], [(0.065, 0.065), (0.062, 0.062), (0.058, 0.058)], lados=9), COURO, ["spine_03", "spine_02"], ruido=0.1)
    for k, (x, h) in enumerate(((0.0, 0.14), (-0.035, 0.1), (0.03, 0.12), (-0.01, 0.16))):
        base = Vector((-0.02 + x, 0.2, 1.57))
        c.parte("flecha", tubo([base, base + Vector((0.0, 0.0, h))], [0.008, 0.005], lados=5), "#b8a272", ["spine_03"], ruido=0.04)
        c.parte("pena", caixa(base + Vector((0.0, 0.0, h + 0.03)), (0.045, 0.004, 0.06)), "#c7c2b2", ["spine_03"], suave=False, ruido=0.0)
    c.parte("alca", tubo([Vector((-0.12, -0.08, 1.52)), Vector((0.0, 0.12, 1.36)), Vector((0.12, 0.17, 1.1))], [0.022, 0.022, 0.022], lados=6), COURO_ESCURO, ["spine_03", "spine_02"], ruido=0.08)
    laco(c, "cinto", Vector((0, 0.01, 1.04)), 0.2, 0.15, 0.024, COURO_ESCURO, ["pelvis", "spine_01"])
    # manoplas de couro e braçadeira no braço do arco
    for lado, osso_ in ((1, "lowerarm_l"), (-1, "lowerarm_r")):
        c.parte("braçadeira", tubo([Vector((lado * 0.55, 0.062, 1.43)), Vector((lado * 0.72, 0.062, 1.43))], [(0.052, 0.052), (0.046, 0.046)], lados=8), COURO_ESCURO, [osso_], ruido=0.08)


def escudeiro(c):
    c.parte("elmo", amassar(elipsoide(Vector((0, 0.01, 1.72)), (0.115, 0.12, 0.09), seg=(12, 8)), 0.004, 9), FERRO, ["Head"], ruido=0.1)
    c.parte("nasal", caixa(Vector((0, -0.12, 1.68)), (0.02, 0.012, 0.11)), FERRO, ["Head"], suave=False, ruido=0.0)
    laco(c, "gola", Vector((0, 0.01, 1.52)), 0.12, 0.11, 0.04, "#5d5444", ["neck_01", "spine_03"], ruido=0.16)
    # escudo quadrado no antebraço esquerdo: placa grossa com borda e botão no centro
    centro = Vector((0.57, -0.12, 1.42))
    c.parte("escudo", amassar(caixa(centro, (0.45, 0.05, 0.5), giro=(0, 0, 0)), 0.006, 8), "#6b5a42", ["lowerarm_l"], suave=False, ruido=0.14)
    for dz, dx in ((0.25, 0), (-0.25, 0)):
        c.parte("borda_h", caixa(centro + Vector((dx, -0.012, dz)), (0.47, 0.06, 0.035)), ACO_ESCURO, ["lowerarm_l"], suave=False, ruido=0.06)
    for dx in (0.225, -0.225):
        c.parte("borda_v", caixa(centro + Vector((dx, -0.012, 0.0)), (0.035, 0.06, 0.5)), ACO_ESCURO, ["lowerarm_l"], suave=False, ruido=0.06)
    c.parte("botao", elipsoide(centro + Vector((0, -0.04, 0.0)), (0.07, 0.04, 0.07), seg=(10, 8)), ACO, ["lowerarm_l"], ruido=0.06)
    c.parte("tabardo", caixa(Vector((0, -0.125, 1.2)), (0.24, 0.022, 0.5)), "#7a6a4e", ["spine_03", "spine_02", "spine_01"], suave=False, ruido=0.16)
    c.parte("tabardo_trapo", caixa(Vector((0, -0.12, 0.9)), (0.18, 0.02, 0.22), giro=(0, 0, 3)), "#7a6a4e", ["pelvis", "spine_01"], suave=False, ruido=0.18)
    laco(c, "cinto", Vector((0, 0.01, 1.04)), 0.2, 0.15, 0.026, COURO_ESCURO, ["pelvis", "spine_01"])
    c.parte("fivela", caixa(Vector((0, -0.158, 1.04)), (0.06, 0.016, 0.05)), ACO, ["pelvis"], suave=False, ruido=0.04)


def capitao(c):
    # máscara lisa de ferro (só os olhos em fenda) e um chifre-crista de ferro dobrado
    c.parte("mascara_ferro", amassar(elipsoide(Vector((0, -0.04, 1.665)), (0.108, 0.09, 0.115), seg=(16, 12)), 0.002, 9), FERRO, ["Head"], ruido=0.06)
    for lado in (1, -1):
        c.parte("fenda_olho", caixa(Vector((lado * 0.045, -0.128, 1.69)), (0.05, 0.01, 0.012), giro=(0, lado * -10, 0)), "#0a0a0c", ["Head"], suave=False, ruido=0.0)
    c.parte("nariz_ferro", caixa(Vector((0, -0.13, 1.63)), (0.03, 0.02, 0.06)), FERRO, ["Head"], suave=False, ruido=0.04)
    c.parte("fresta_boca", caixa(Vector((0, -0.128, 1.585)), (0.05, 0.01, 0.01)), "#0a0a0c", ["Head"], suave=False, ruido=0.0)
    c.parte("capuz", amassar(elipsoide(Vector((0, 0.07, 1.7)), (0.13, 0.125, 0.12), seg=(12, 8)), 0.005, 9), "#4a1f1a", ["Head"], ruido=0.1)
    # manto assimétrico: comprido do lado esquerdo, curto no direito
    c.parte("manto_ombro", amassar(elipsoide(Vector((0.17, 0.07, 1.46)), (0.17, 0.13, 0.09), giro=(0, -20, 0), seg=(12, 8)), 0.01, 7), "#7a2a22", ["clavicle_l", "spine_03"], ruido=0.12)
    c.parte("manto_longo", amassar(caixa(Vector((0.1, 0.17, 0.98), ), (0.34, 0.03, 0.95), giro=(4, 0, 8)), 0.01, 6), "#7a2a22", ["spine_03", "spine_02", "pelvis"], suave=False, ruido=0.14)
    c.parte("manto_barra", amassar(caixa(Vector((0.14, 0.18, 0.55), ), (0.3, 0.03, 0.22), giro=(6, 0, 12)), 0.014, 6, 2), "#5c1f19", ["pelvis", "thigh_l"], suave=False, ruido=0.16)
    c.parte("manto_curto", amassar(caixa(Vector((-0.11, 0.15, 1.2)), (0.26, 0.03, 0.4), giro=(2, 0, -6)), 0.01, 6, 5), "#7a2a22", ["spine_03", "spine_02"], suave=False, ruido=0.14)
    c.parte("ombreira_ferro", amassar(elipsoide(Vector((-0.2, 0.055, 1.47)), (0.13, 0.11, 0.065), giro=(0, 16, 0), seg=(12, 8)), 0.006, 7), FERRO, ["clavicle_r", "upperarm_r"], ruido=0.08)
    # argola com chaves enormes na cintura
    laco(c, "cinto", Vector((0, 0.01, 1.04)), 0.2, 0.15, 0.03, COURO_ESCURO, ["pelvis", "spine_01"])
    c.parte("argola", tubo([Vector((0.22 + 0.06 * math.cos(a), -0.04, 0.9 + 0.06 * math.sin(a))) for a in [2 * math.pi * k / 12 for k in range(12)]], [0.011] * 12, lados=6, fechar=True), LATAO, ["pelvis", "thigh_l"], ruido=0.04)
    for k, (dx, comp) in enumerate(((0.0, 0.3), (0.05, 0.24), (-0.04, 0.2))):
        topo = Vector((0.22 + dx, -0.05, 0.86))
        c.parte("chave_haste", tubo([topo, topo + Vector((0.0, 0.0, -comp))], [0.012, 0.012], lados=6), "#a78a4a", ["pelvis", "thigh_l"], ruido=0.06)
        c.parte("chave_dente", caixa(topo + Vector((0.025, 0.0, -comp + 0.03)), (0.05, 0.015, 0.03)), "#a78a4a", ["pelvis", "thigh_l"], suave=False, ruido=0.04)
        c.parte("chave_argola", elipsoide(topo + Vector((0, 0, 0.012)), (0.03, 0.012, 0.03), seg=(8, 6)), "#a78a4a", ["pelvis", "thigh_l"], ruido=0.04)
    correias(c)


COURO_Z = {"bandoleira": "couro_cintos", "cinto": "couro_cintos", "bolsa": "couro_cintos", "bainha": "couro_cintos", "tira_mascara": "couro_cintos",
           "aljava": "couro_cintos", "alca": "couro_cintos", "braçadeira": "couro_cintos"}
MAPAS = {
    "espadachim": dict(COURO_Z, mascara="pano_surrado", bandana="pano_rasgado", no_bandana="pano_rasgado", ponta_bandana="pano_rasgado",
                       ombreira="metal_ferrugem", ombreira_2="metal_ferrugem"),
    "atirador": dict(COURO_Z, capuz="pano_negro", capuz_ponta="pano_negro", gola="pano_negro", lenco="pano_negro"),
    "escudeiro": dict(COURO_Z, elmo="metal_ferrugem", nasal="metal_ferrugem", gola="pano_surrado", escudo="couro_cintos", borda_h="metal_ferrugem",
                      borda_v="metal_ferrugem", botao="metal_ferrugem", tabardo="pano_surrado", tabardo_trapo="pano_surrado"),
    "capitao": dict(COURO_Z, mascara_ferro="metal_ferrugem", nariz_ferro="metal_ferrugem", capuz="pano_oliva", manto_ombro="pano_oliva", manto_longo="pano_oliva",
                    manto_barra="pano_rasgado", manto_curto="pano_oliva", ombreira_ferro="metal_ferrugem"),
}
VARIANTES = {"espadachim": (espadachim, (0.5, 0.4, 0.3)), "atirador": (atirador, (0.28, 0.29, 0.31)),
             "escudeiro": (escudeiro, (0.45, 0.4, 0.33)), "capitao": (capitao, (0.42, 0.18, 0.15))}


def principal(quais=None):
    saida = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "bandidos")
    for nome, (fn, tom) in VARIANTES.items():
        if quais and nome not in quais:
            continue
        arm = hu.abrir_base(tom)
        c = lib.Criatura("Bandido_" + nome)
        c.usar_esqueleto(arm)
        fn(c)
        c.mapear(MAPAS[nome], padrao=None)
        c.construir()
        c.exportar_pecas(os.path.join(saida, "bandido_%s.glb" % nome), os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "bandido_%s.blend" % nome))
        lib._estudio = False
        lib.fotografar(os.path.join(lib.RAIZ, "screenshots", "v2", "blender"), "bandido_" + nome, Vector((0, 0, 1.0)), 1.15, vistas=("frente", "tres_quartos", "costas"))
        print("BANDIDO_OK", nome)


if __name__ == "__main__":
    principal(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else None)

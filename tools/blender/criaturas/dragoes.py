"""Os dragões do bestiário (pranchas 04 a 08): Fogo (robusto, couraça escura com veios de brasa), Gelo (esquelético, pálido, asas
rasgadas), Raio (magro, asas enormes de morcego, penas escuras), Veneno (serpentino, escamas de oliva e barriga amarela) e Ignarok
(gótico, torres de osso nas costas, brasa no peito).

    blender --background --python tools/blender/criaturas/dragoes.py            (todos)
    blender --background --python tools/blender/criaturas/dragoes.py -- fogo    (um)

Saída: assets/3d/inimigos/dragoes/dragao_<nome>.glb com os clipes que o jogo usa (Dragon_Flying, Dragon_Hit, Dragon_Death,
Dragon_Attack, Dragon_Attack2), .blend em tools/blender/fontes/criaturas/, fotos em screenshots/v2/blender/.
Esqueleto: quadril, peito, pescoço (3), cabeça, mandíbula, cauda (5), duas asas (braço, antebraço, 3 dedos) e 4 pernas.
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import bmesh  # noqa: E402
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import lib  # noqa: E402
from lib import V, tubo, elipsoide, cone, caixa, amassar, hexa  # noqa: E402

# nome: dict de parâmetros (grossura do corpo, pescoço, cauda, asas, chifres, espinhos, zonas e tintas)
VARIANTES = {
    "fogo": dict(gordo=1.25, pesc=0.85, cauda=0.85, asas=0.9, magro=False, chifres=2, chifre_alt=1.0, espinhos=9, esp_alt=1.0, serpente=False,
                 zona_pele="escama_fogo", zona_barriga="brasa_viva", zona_asa="escama_salamandra", zona_esp="cristal_brasa", zona_chifre="escama_ignarok",
                 olho="luz:#ff7a1a", brasa="luz:#ff5a14", tintas={"escama_fogo": (1.0, 0.85, 0.8), "escama_salamandra": (1.1, 0.9, 0.8)}, clava=True),
    "gelo": dict(gordo=0.62, pesc=1.15, cauda=1.15, asas=1.15, magro=True, chifres=3, chifre_alt=1.3, espinhos=11, esp_alt=1.2, serpente=False,
                 zona_pele="pelo_geada", zona_barriga="pelo_geada", zona_asa="veu_agua", zona_esp="pelo_geada", zona_chifre="pelo_geada",
                 olho="luz:#9fe8ff", brasa=None, tintas={"pelo_geada": (1.25, 1.4, 1.6), "veu_agua": (1.5, 1.9, 2.2)}, clava=False),
    "raio": dict(gordo=0.7, pesc=1.0, cauda=1.3, asas=1.55, magro=True, chifres=2, chifre_alt=1.5, espinhos=7, esp_alt=1.1, serpente=False,
                 zona_pele="pena_raio", zona_barriga="pena_raio", zona_asa="membrana_raio", zona_esp="pena_raio", zona_chifre="pena_raio",
                 olho="luz:#ffe35a", brasa=None, tintas={"pena_raio": (0.95, 0.85, 1.25), "membrana_raio": (1.0, 0.9, 1.3)}, clava=False),
    "veneno": dict(gordo=1.0, pesc=1.4, cauda=1.7, asas=0.8, magro=False, chifres=2, chifre_alt=0.7, espinhos=12, esp_alt=0.8, serpente=True,
                   zona_pele="escama_veneno", zona_barriga="barriga_veneno", zona_asa="escama_veneno", zona_esp="escama_veneno", zona_chifre="escama_ignarok",
                   olho="luz:#c8ff3a", brasa=None, tintas={"escama_veneno": (1.0, 1.2, 0.8), "barriga_veneno": (1.25, 1.2, 0.8)}, clava=False),
    "ignarok": dict(gordo=1.15, pesc=1.0, cauda=1.0, asas=1.35, magro=False, chifres=4, chifre_alt=1.8, espinhos=13, esp_alt=2.0, serpente=False,
                    zona_pele="escama_ignarok", zona_barriga="brasa_viva", zona_asa="escama_ignarok", zona_esp="escama_ignarok", zona_chifre="escama_ignarok",
                    olho="luz:#ff5a1a", brasa="luz:#ff4a10", tintas={"escama_ignarok": (0.95, 0.85, 0.85)}, clava=False),
}


def L(a, b, t):
    return a + (b - a) * t


def esqueleto(c, p):
    pe = p["pesc"]
    c.osso("raiz", V(0, 0, 0), V(0, 0, 0.2))
    c.osso("quadril", V(0, -0.55, 1.0), V(0, -0.1, 1.05), "raiz")
    c.osso("peito", V(0, -0.1, 1.05), V(0, 0.45, 1.1), "quadril")
    pts = [V(0, 0.45, 1.1), V(0, 0.45 + 0.3 * pe, 1.1 + 0.2 * pe), V(0, 0.45 + 0.53 * pe, 1.1 + 0.4 * pe), V(0, 0.45 + 0.7 * pe, 1.1 + 0.5 * pe)]
    pai = "peito"
    for k in range(3):
        c.osso("pescoco_%d" % (k + 1), pts[k], pts[k + 1], pai)
        pai = "pescoco_%d" % (k + 1)
    topo = pts[3]
    ponta = topo + V(0, 0.4, -0.05)
    c.osso("cabeca", topo, ponta, "pescoco_3")
    c.osso("mandibula", L(topo, ponta, 0.4), ponta + V(0, 0.08, -0.07), "cabeca")
    ant, pai = V(0, -0.55, 1.0), "quadril"
    n = 5
    seg = 0.5 * p["cauda"]
    for k in range(n):
        fim = ant + V(0, -seg, -0.07 * (k + 1) * (0.4 if p["serpente"] else 1.0))
        c.osso("cauda_%d" % (k + 1), ant, fim, pai)
        ant, pai = fim, "cauda_%d" % (k + 1)
    a = p["asas"]
    for lado, n_ in ((1, "e"), (-1, "d")):
        c.osso("asa_%s_1" % n_, V(lado * 0.22, 0.2, 1.28), V(lado * 0.95 * a, 0.05, 1.5), "peito")
        c.osso("asa_%s_2" % n_, V(lado * 0.95 * a, 0.05, 1.5), V(lado * 1.7 * a, -0.25, 1.55), "asa_%s_1" % n_)
        punho = V(lado * 1.7 * a, -0.25, 1.55)
        pontas = [V(lado * 2.45 * a, -0.45, 1.5), V(lado * 2.5 * a, -0.95, 1.32), V(lado * 2.0 * a, -1.35, 1.2)]
        for k, pt in enumerate(pontas):
            c.osso("dedo_%s_%d" % (n_, k + 1), punho, pt, "asa_%s_2" % n_)
        for nome, ymul, alt_ in (("f", 1, 1.0), ("t", -1, 0.95)):
            topo_p = V(lado * 0.3, 0.3 if nome == "f" else -0.4, alt_ - 0.02)
            joelho = V(lado * 0.34, 0.45 if nome == "f" else -0.25, 0.55)
            chao = V(lado * 0.3, 0.38 if nome == "f" else -0.45, 0.18)
            c.osso("pata_%s%s_1" % (nome, n_), topo_p, joelho, "peito" if nome == "f" else "quadril")
            c.osso("pata_%s%s_2" % (nome, n_), joelho, chao, "pata_%s%s_1" % (nome, n_))
    return pts


def membrana(c, lado, n_, p):
    """Membrana da asa: triângulos entre ombro, cotovelo, punho, pontas dos dedos e o flanco; dobrada pro lado certo."""
    a = p["asas"]
    S, E, Wr = V(lado * 0.22, 0.2, 1.28), V(lado * 0.95 * a, 0.05, 1.5), V(lado * 1.7 * a, -0.25, 1.55)
    T1, T2, T3 = V(lado * 2.45 * a, -0.45, 1.5), V(lado * 2.5 * a, -0.95, 1.32), V(lado * 2.0 * a, -1.35, 1.2)
    B2, B1 = V(lado * 0.2, -0.05, 1.12), V(lado * 0.2, -0.75, 1.0)
    M1 = L(T1, T2, 0.5) + V(lado * -0.18, 0.12, -0.05)           # recortes entre os dedos (borda de morcego)
    M2 = L(T2, T3, 0.5) + V(lado * -0.2, 0.15, -0.05)
    M3 = L(T3, B1, 0.5) + V(lado * -0.05, 0.12, -0.02)
    bm = bmesh.new()
    vs = {k: bm.verts.new(v) for k, v in dict(S=S, E=E, Wr=Wr, T1=T1, T2=T2, T3=T3, B2=B2, B1=B1, M1=M1, M2=M2, M3=M3).items()}
    tri = [("S", "E", "B2"), ("E", "Wr", "B2"), ("Wr", "T1", "M1"), ("Wr", "M1", "T2"), ("Wr", "T2", "M2"), ("Wr", "M2", "T3"),
           ("Wr", "T3", "B2"), ("T3", "M3", "B2"), ("M3", "B1", "B2")]
    for t in tri:
        try:
            bm.faces.new([vs[k] for k in t])
        except ValueError:
            pass
    # espessura mínima (o material já é de dupla face): empurra os vértices um pouco pra criar dobras
    for v in bm.verts:
        v.co.z += 0.03 * math.sin(v.co.x * 5.0 + v.co.y * 3.0)
    return bm


def construir(nome, p):
    lib.rb.limpar()
    bpy.context.scene.render.fps = 30
    c = lib.Criatura("Dragao_" + nome)
    pts = esqueleto(c, p)
    g = p["gordo"]
    corpo = ["quadril", "peito"]
    pele, barriga, asa, esp, chifre = p["zona_pele"], p["zona_barriga"], p["zona_asa"], p["zona_esp"], p["zona_chifre"]
    # tronco
    c.parte("peito", amassar(elipsoide(V(0, 0.25, 1.08), (0.3 * g, 0.4, 0.32 * g), seg=(16, 12)), 0.02, 5), "#444444", corpo, zona=pele)
    c.parte("barriga", amassar(elipsoide(V(0, 0.2, 0.98), (0.24 * g, 0.36, 0.22 * g), seg=(14, 10)), 0.015, 6), "#444444", corpo, zona=barriga)
    c.parte("garupa", amassar(elipsoide(V(0, -0.4, 1.0), (0.27 * g, 0.34, 0.28 * g), seg=(14, 10)), 0.02, 5, 2), "#444444", corpo, zona=pele)
    # pescoço em três voltas
    base = V(0, 0.45, 1.1)
    c.parte("pescoco", amassar(tubo([base] + pts[1:], [(0.2 * g, 0.2 * g), (0.15 * g, 0.15 * g), (0.12 * g, 0.12 * g), (0.1 * g, 0.1 * g)], lados=10), 0.015, 6), "#444444",
            ["peito", "pescoco_1", "pescoco_2", "pescoco_3"], zona=pele)
    topo = pts[3]
    focinho = topo + V(0, 0.4, -0.05)
    c.parte("cranio", amassar(elipsoide(L(topo, focinho, 0.25), (0.13 * g ** 0.5, 0.22, 0.12 * g ** 0.5), seg=(12, 8)), 0.012, 8), "#444444", ["cabeca"], zona=pele)
    c.parte("focinho", tubo([L(topo, focinho, 0.4), L(topo, focinho, 0.75), focinho], [(0.1, 0.085), (0.08, 0.065), (0.055, 0.045)], lados=9), "#444444", ["cabeca"], zona=pele)
    c.parte("queixo", tubo([L(topo, focinho, 0.45) + V(0, 0, -0.07), focinho + V(0, 0.03, -0.075)], [0.055, 0.035], lados=7), "#444444", ["mandibula"], zona=barriga)
    for lado in (1, -1):
        c.parte("olho", elipsoide(L(topo, focinho, 0.3) + V(lado * 0.1, 0.02, 0.05), (0.025, 0.03, 0.025), seg=(8, 6)), "#ffffff", ["cabeca"], zona=p["olho"], ruido=0.0)
        for k in range(5):
            dente = L(topo, focinho, 0.5 + 0.1 * k) + V(lado * 0.055, 0.0, -0.05)
            c.parte("dente", cone(dente, dente + V(0, 0.0, -0.06 - 0.02 * (k % 2)), 0.012, lados=4), "#e0d6bc", ["cabeca"], suave=False, ruido=0.0)
        # chifres: pares curvando pra trás
        for k in range(p["chifres"]):
            h = p["chifre_alt"] * (1.0 - 0.18 * k)
            b0 = L(topo, focinho, 0.12 + 0.07 * k) + V(lado * (0.07 + 0.015 * k), 0.0, 0.08)
            c.parte("chifre", tubo([b0, b0 + V(lado * 0.05, -0.1 * h, 0.12 * h), b0 + V(lado * 0.09, -0.26 * h, 0.2 * h), b0 + V(lado * 0.1, -0.4 * h, 0.17 * h)],
                                   [0.045 * (1 if k == 0 else 0.7), 0.035, 0.022, 0.006], lados=6), "#444444", ["cabeca"], zona=chifre, ruido=0.1)
    # espinhos do pescoço até a ponta da cauda
    caminho = [V(0, 0.45 + 0.1 * k, 1.28 + 0.03 * k) for k in range(1)] + list(pts[1:3])
    n = p["espinhos"]
    for k in range(n):
        t = k / max(1, n - 1)
        if t < 0.35:
            pos = L(pts[3], base, t / 0.35) + V(0, 0, 0.08)
        elif t < 0.65:
            pos = L(base, V(0, -0.5, 1.22), (t - 0.35) / 0.3) + V(0, 0, 0.18 * g)
        else:
            pos = L(V(0, -0.5, 1.22), V(0, -2.2 * p["cauda"] * 0.6, 0.85), (t - 0.65) / 0.35)
        alt = (0.28 - 0.12 * abs(t - 0.4)) * p["esp_alt"] * (0.7 if p["magro"] else 1.0)
        ossos = ["pescoco_3", "pescoco_2", "peito"] if t < 0.35 else (["peito", "quadril"] if t < 0.65 else ["cauda_1", "cauda_2", "cauda_3"])
        c.parte("espinho", cone(pos, pos + V(0, -0.1, max(0.08, alt)), 0.07 if not p["magro"] else 0.045, lados=5, achata=0.55), "#444444", ossos, suave=False, zona=esp)
    # cauda: afinando até a ponta (ou com clava de espinhos no Dragão do Fogo)
    cp = [V(0, -0.5, 1.0)]
    seg = 0.5 * p["cauda"]
    for k in range(5):
        cp.append(cp[-1] + V(0, -seg, -0.07 * (k + 1) * (0.4 if p["serpente"] else 1.0)))
    raios_c = [0.2 * g, 0.17 * g, 0.13 * g, 0.1 * g, 0.075 * g, 0.03] if not p["clava"] else [0.2 * g, 0.17 * g, 0.13 * g, 0.1 * g, 0.12 * g, 0.2]
    c.parte("cauda", amassar(tubo(cp, [(r, r) for r in raios_c], lados=9), 0.012, 6), "#444444", ["quadril", "cauda_1", "cauda_2", "cauda_3", "cauda_4", "cauda_5"], zona=pele)
    if p["clava"]:
        c.parte("clava", amassar(elipsoide(cp[-1] + V(0, -0.1, 0.0), (0.24, 0.3, 0.22), seg=(12, 8)), 0.05, 5), "#444444", ["cauda_5"], suave=False, zona=esp)
    # pernas (recolhidas no voo, mas fortes) com garras
    for lado, n_ in ((1, "e"), (-1, "d")):
        for nome in ("f", "t"):
            topo_p = V(lado * 0.3, 0.3 if nome == "f" else -0.4, 0.98)
            joelho = V(lado * 0.34, 0.45 if nome == "f" else -0.25, 0.55)
            chao = V(lado * 0.3, 0.38 if nome == "f" else -0.45, 0.18)
            r1 = 0.12 * (1.0 if not p["magro"] else 0.6)
            c.parte("perna_cima", amassar(tubo([topo_p, joelho], [(r1, r1), (r1 * 0.65, r1 * 0.65)], lados=8), 0.01, 7), "#444444", ["pata_%s%s_1" % (nome, n_)], zona=pele)
            c.parte("perna_baixo", amassar(tubo([joelho, chao], [(r1 * 0.6, r1 * 0.6), (r1 * 0.45, r1 * 0.45)], lados=8), 0.01, 7), "#444444", ["pata_%s%s_2" % (nome, n_)], zona=pele)
            for k in (-1, 0, 1):
                gar = chao + V(k * 0.04, 0.0, 0.0)
                c.parte("garra", cone(gar, gar + V(0, 0.14, -0.09), 0.025, lados=4), "#d8c9a8", ["pata_%s%s_2" % (nome, n_)], suave=False, ruido=0.0)
    # asas: braço e antebraço grossos, dedos finos, membrana (zona de dupla face) e garra no punho
    a = p["asas"]
    for lado, n_ in ((1, "e"), (-1, "d")):
        S, E, Wr = V(lado * 0.22, 0.2, 1.28), V(lado * 0.95 * a, 0.05, 1.5), V(lado * 1.7 * a, -0.25, 1.55)
        c.parte("asa_braco", amassar(tubo([S, E], [(0.1 * g ** 0.5, 0.1 * g ** 0.5), (0.065, 0.065)], lados=8), 0.01, 7), "#444444", ["asa_%s_1" % n_], zona=pele)
        c.parte("asa_antebraco", amassar(tubo([E, Wr], [(0.065, 0.065), (0.05, 0.05)], lados=8), 0.01, 7), "#444444", ["asa_%s_2" % n_], zona=pele)
        pontas = [V(lado * 2.45 * a, -0.45, 1.5), V(lado * 2.5 * a, -0.95, 1.32), V(lado * 2.0 * a, -1.35, 1.2)]
        for k, pt in enumerate(pontas):
            c.parte("asa_dedo", tubo([Wr, L(Wr, pt, 0.5) + V(0, 0, 0.02), pt], [0.032, 0.024, 0.008], lados=6), "#444444", ["dedo_%s_%d" % (n_, k + 1)], zona=pele)
        c.parte("asa_garra", cone(Wr, Wr + V(0, 0.18, 0.06), 0.03, lados=4), "#d8c9a8", ["asa_%s_2" % n_], suave=False, ruido=0.0)
        c.parte("asa_membrana", membrana(c, lado, n_, p), "#444444", ["asa_%s_1" % n_, "asa_%s_2" % n_, "dedo_%s_1" % n_, "dedo_%s_2" % n_, "dedo_%s_3" % n_, "peito"], suave=False, zona=asa, ruido=0.0)
    # brasa no peito (Fogo e Ignarok): fendas que brilham
    if p["brasa"]:
        for k, (x, y, z, r) in enumerate(((0.0, 0.5, 1.02, 0.07), (0.1, 0.4, 0.96, 0.05), (-0.1, 0.35, 1.0, 0.05), (0.0, 0.2, 0.92, 0.06))):
            c.parte("fenda_brasa", elipsoide(V(x, y, z), (r * 1.6, r * 0.5, r), giro=(0, 0, k * 40), seg=(8, 6)), "#ffffff", ["peito"], zona=p["brasa"], ruido=0.0)
    for z, t in p["tintas"].items():
        c.tingir(z, t)
    c.construir()
    return c


def batida(c, nome, fim, amp, base, desc=0.0):
    quadros = {}
    n = 8
    for i in range(n + 1):
        f = (i % n) / n
        q = {}
        s1 = math.sin(2 * math.pi * f)
        s2 = math.sin(2 * math.pi * f - 0.8)
        s3 = math.sin(2 * math.pi * f - 1.6)
        for lado, nm in ((1, "e"), (-1, "d")):
            up = lambda graus: (0, -lado * graus, 0)                    # asa esquerda (+x) sobe com ry negativo
            q["asa_%s_1" % nm] = up(base + amp * s1)
            q["asa_%s_2" % nm] = up(amp * 0.65 * s2)
            for k in (1, 2, 3):
                q["dedo_%s_%d" % (nm, k)] = up(amp * 0.5 * s3 + 8 * k * s3)
        q["@raiz"] = (0, 0, -0.1 * s1 + desc)
        q["peito"] = (3 * s1, 0, 0)
        q["pescoco_1"] = (-3 * s2, 0, 6 * math.sin(2 * math.pi * f - 0.4))
        q["pescoco_2"] = (-3 * s2, 0, 8 * math.sin(2 * math.pi * f - 0.9))
        q["cabeca"] = (3 * s2, 0, 0)
        for k in range(1, 6):
            q["cauda_%d" % k] = (4 * s2 * 0.5, 0, 9 * math.sin(2 * math.pi * f - 0.5 * k))
        for pat in ("fe", "fd", "te", "td"):
            q["pata_%s_1" % pat] = (-30, 0, 0)
            q["pata_%s_2" % pat] = (40, 0, 0)
        quadros[round(i * fim / n)] = q
    c.clipe(nome, quadros, fim)


def animar(c):
    batida(c, "Dragon_Flying", 30, 24, 14)
    # recuo ao apanhar
    c.clipe("Dragon_Hit", {0: {}, 4: {"peito": (-10, 0, 0), "pescoco_1": (14, 0, 0), "pescoco_2": (16, 0, 0), "cabeca": (10, 0, 0), "@raiz": (0, 0.18, 0.1),
                                    "asa_e_1": (0, -30, 0), "asa_d_1": (0, 30, 0), "cauda_1": (-8, 0, 0)}, 10: {"@raiz": (0, 0.06, 0)}, 14: {}}, 14, repete=False)
    # morte: fecha as asas, cai de lado
    dobrada = {}
    for lado, nm in ((1, "e"), (-1, "d")):
        dobrada["asa_%s_1" % nm] = (0, 0, lado * 50)
        dobrada["asa_%s_2" % nm] = (0, 0, lado * -110)
        for k in (1, 2, 3):
            dobrada["dedo_%s_%d" % (nm, k)] = (0, 0, lado * 80)
    queda = dict(dobrada)
    queda.update({"raiz": (0, -80, 0), "@raiz": (0.9, 0, -0.55), "pescoco_1": (20, 0, 25), "pescoco_2": (24, 0, 30), "cabeca": (10, 0, 20), "mandibula": (30, 0, 0)})
    meio = dict(dobrada)
    meio.update({"@raiz": (0, 0, -0.4), "pescoco_1": (10, 0, 0), "peito": (12, 0, 0)})
    c.clipe("Dragon_Death", {0: {}, 10: meio, 26: queda, 44: queda}, 44, repete=False)
    # Dragon_Attack: ergue o corpo, joga a cabeça pra trás, abre a boca e solta pra frente (sopro, chuva, relâmpago)
    sobe = {"peito": (-14, 0, 0), "pescoco_1": (-18, 0, 0), "pescoco_2": (-26, 0, 0), "cabeca": (-24, 0, 0), "mandibula": (36, 0, 0), "@raiz": (0, 0.1, 0.2)}
    for lado, nm in ((1, "e"), (-1, "d")):
        sobe["asa_%s_1" % nm] = (0, -lado * 40, 0)
        sobe["asa_%s_2" % nm] = (0, -lado * 20, 0)
    solta = dict(sobe)
    solta.update({"peito": (8, 0, 0), "pescoco_1": (14, 0, 0), "pescoco_2": (20, 0, 0), "cabeca": (14, 0, 0), "mandibula": (30, 0, 0), "@raiz": (0, -0.2, 0.05)})
    c.clipe("Dragon_Attack", {0: {}, 14: sobe, 22: sobe, 28: solta, 44: solta, 54: {}}, 54, repete=False)
    # Dragon_Attack2: mordida com avanço da cabeça e chicotada de cauda
    mord = {"pescoco_1": (16, 0, 0), "pescoco_2": (20, 0, 0), "cabeca": (10, 0, 0), "mandibula": (34, 0, 0), "peito": (8, 0, 0), "@raiz": (0, -0.35, 0)}
    arma = {"pescoco_1": (-12, 0, 0), "pescoco_2": (-16, 0, 0), "cabeca": (-8, 0, 0), "mandibula": (14, 0, 0), "peito": (-6, 0, 0), "@raiz": (0, 0.1, 0),
            "cauda_1": (0, 0, -30), "cauda_2": (0, 0, -34), "cauda_3": (0, 0, -30)}
    chicote = {"pescoco_1": (14, 0, 0), "cabeca": (8, 0, 0), "mandibula": (0, 0, 0), "@raiz": (0, -0.25, 0), "cauda_1": (0, 0, 40), "cauda_2": (0, 0, 46), "cauda_3": (0, 0, 40), "cauda_4": (0, 0, 30)}
    c.clipe("Dragon_Attack2", {0: {}, 8: arma, 12: mord, 18: chicote, 26: {}}, 26, repete=False)


def principal(quais=None):
    saida = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "dragoes")
    for nome, p in VARIANTES.items():
        if quais and nome not in quais:
            continue
        c = construir(nome, p)
        animar(c)
        c.exportar(os.path.join(saida, "dragao_%s.glb" % nome), os.path.join(lib.RAIZ, "tools", "blender", "fontes", "criaturas", "dragao_%s.blend" % nome))
        c.mostrar_quadro("Dragon_Flying", 7)
        lib._estudio = False
        lib.fotografar(os.path.join(lib.RAIZ, "screenshots", "v2", "blender"), "dragao_" + nome, Vector((0, -0.3, 1.2)), 2.6, vistas=("tres_quartos", "frente"))
        print("DRAGAO_OK", nome)


if __name__ == "__main__":
    principal(sys.argv[sys.argv.index("--") + 1:] if "--" in sys.argv else None)

"""Esqueleto e clipes-base de quadrúpedes (javali, cervo, urso, roedor, lobo...). Roda dentro do Blender.

Ossos: raiz > quadril > lombo > peito > pescoco > cabeca > mandibula; cauda_1..3 (no quadril);
pernas fe/fd (frente esquerda/direita, no peito) e te/td (trás, no quadril) com _cima, _baixo, _pe.
Clipes com nomes genéricos que o jogo conhece: Idle, Walk, Gallop, Death, Idle_HitReact_Left, Idle_HitReact_Right.
"""
import math

from lib import V


def esqueleto(c, comp=1.4, hq=0.72, ho=0.78, larg=0.2, pesc=0.35, cab=0.4, cauda=0.45, perna_f=(0.3, 0.28, 0.2),
              perna_t=(0.3, 0.3, 0.12), angulo_pesc=15.0, angulo_cab=-10.0, caudas=3):
    """Cria os ossos e devolve os pontos-chave (pra modelar em cima deles)."""
    meio = (hq + ho) / 2
    y0, y1 = -comp / 2, comp / 2
    c.osso("raiz", V(0, 0, 0), V(0, 0, 0.2))
    c.osso("quadril", V(0, y0, hq), V(0, y0 + comp / 3, meio), "raiz")
    c.osso("lombo", V(0, y0 + comp / 3, meio), V(0, y0 + 2 * comp / 3, meio), "quadril")
    c.osso("peito", V(0, y0 + 2 * comp / 3, meio), V(0, y1, ho), "lombo")
    a = math.radians(angulo_pesc)
    fim_pesc = V(0, y1 + pesc * math.cos(a), ho + pesc * math.sin(a))
    c.osso("pescoco", V(0, y1, ho), fim_pesc, "peito")
    b = math.radians(angulo_cab)
    fim_cab = V(0, fim_pesc.y * -1 + cab * math.cos(b), fim_pesc.z + cab * math.sin(b))
    c.osso("cabeca", fim_pesc, fim_cab, "pescoco")
    queixo0 = fim_pesc + (fim_cab - fim_pesc) * 0.35
    c.osso("mandibula", queixo0, queixo0 + (fim_cab - fim_pesc) * 0.6 + V(0, 0, -0.04), "cabeca")
    # cauda
    tam = cauda / caudas
    anterior, pai = V(0, y0, hq), "quadril"
    for i in range(caudas):
        fim = anterior + V(0, -tam, -0.03 * (i + 1) + 0.04)
        c.osso("cauda_%d" % (i + 1), anterior, fim, pai)
        anterior, pai = fim, "cauda_%d" % (i + 1)
    pts = {"y0": y0, "y1": y1, "hq": hq, "ho": ho, "meio": meio, "larg": larg, "fim_pesc": fim_pesc, "fim_cab": fim_cab,
           "comp": comp, "pernas": {}}
    for nome, lado, de, alt, seg, pai in (("fe", 1, "f", ho, perna_f, "peito"), ("fd", -1, "f", ho, perna_f, "peito"),
                                          ("te", 1, "t", hq, perna_t, "quadril"), ("td", -1, "t", hq, perna_t, "quadril")):
        yb = y1 - 0.08 if de == "f" else y0 + 0.08
        topo = V(lado * larg, yb, alt - 0.06)
        total = alt - 0.06
        u, l, p = seg
        k = total / (u + l + p)
        u, l, p = u * k, l * k, p * k
        # joelho/jarrete levemente dobrado: frente pra trás (cotovelo), traseira com o jarrete atrás
        joelho = V(lado * larg, yb + (-0.05 if de == "f" else 0.09), alt - 0.06 - u)
        tornozelo = V(lado * larg, yb + (0.02 if de == "f" else -0.06), alt - 0.06 - u - l)
        chao = V(lado * larg, yb + (0.07 if de == "f" else -0.02), 0.0)
        c.osso(nome + "_cima", topo, joelho, pai)
        c.osso(nome + "_baixo", joelho, tornozelo, nome + "_cima")
        c.osso(nome + "_pe", tornozelo, chao, nome + "_baixo")
        pts["pernas"][nome] = {"topo": topo, "joelho": joelho, "tornozelo": tornozelo, "chao": chao, "lado": lado}
    return pts


def _perna(osso, fase, amp, flex, planta=0.45):
    """Uma perna no ciclo (fase 0..1): balança pra frente e pra trás e levanta o pé na volta."""
    s = math.sin(2 * math.pi * fase)
    levanta = max(0.0, math.cos(2 * math.pi * fase))          # só quando está voltando pra frente
    return {
        osso + "_cima": (-amp * s, 0, 0),
        osso + "_baixo": (flex * levanta + amp * 0.15, 0, 0),
        osso + "_pe": (-flex * 0.55 * levanta - amp * 0.2 * s * planta, 0, 0),
    }


def andar(c, nome="Walk", fim=24, amp=24.0, flex=34.0, balanco=2.0, passo_ritmo=1.0, salto=0.0, arco=6.0, cabeca=5.0):
    """Trote: pernas em diagonal. 'salto' > 0 faz o corpo quicar e arquear (galope curto)."""
    quadros = {}
    n = 8
    for i in range(n + 1):
        f = (i % n) / n
        q = {}
        q.update(_perna("fe", f, amp, flex))
        q.update(_perna("td", f, amp, flex))
        q.update(_perna("fd", f + 0.5, amp, flex))
        q.update(_perna("te", f + 0.5, amp, flex))
        s = math.sin(2 * math.pi * f)
        q["@raiz"] = (0, 0, abs(math.sin(2 * math.pi * f * 2)) * (0.03 + salto))
        q["lombo"] = (0, balanco * s * 0.0, balanco * s)
        q["peito"] = (-arco * 0.35 * math.cos(2 * math.pi * f * 2), 0, -balanco * s)
        q["pescoco"] = (cabeca * 0.6 * math.cos(2 * math.pi * f * 2), 0, 0)
        q["cabeca"] = (-cabeca * 0.4 * math.cos(2 * math.pi * f * 2), 0, 0)
        q["cauda_1"] = (0, 0, 10 * s)
        q["cauda_2"] = (0, 0, 14 * math.sin(2 * math.pi * f - 0.9))
        q["cauda_3"] = (0, 0, 18 * math.sin(2 * math.pi * f - 1.8))
        quadros[round(i * fim / n)] = q
    c.clipe(nome, quadros, fim)


def galope(c, nome="Gallop", fim=16, amp=42.0, flex=48.0, arco=14.0):
    """Galope: as duas patas da frente juntas, depois as de trás; o corpo arqueia e pula."""
    quadros = {}
    n = 8
    for i in range(n + 1):
        f = (i % n) / n
        q = {}
        q.update(_perna("fe", f, amp, flex, 0.2))
        q.update(_perna("fd", f + 0.04, amp, flex, 0.2))
        q.update(_perna("te", f + 0.4, amp, flex, 0.2))
        q.update(_perna("td", f + 0.44, amp, flex, 0.2))
        s = math.sin(2 * math.pi * f)
        q["@raiz"] = (0, 0, max(0.0, math.sin(2 * math.pi * f + 0.4)) * 0.16)
        q["lombo"] = (-arco * s, 0, 0)
        q["peito"] = (-arco * 0.8 * s, 0, 0)
        q["quadril"] = (arco * 0.6 * s, 0, 0)
        q["pescoco"] = (arco * 0.5 * s - 8, 0, 0)
        q["cabeca"] = (-arco * 0.4 * s - 6, 0, 0)
        q["cauda_1"] = (-12 * s, 0, 0)
        q["cauda_2"] = (-18 * math.sin(2 * math.pi * f - 0.6), 0, 0)
        q["cauda_3"] = (-22 * math.sin(2 * math.pi * f - 1.2), 0, 0)
        quadros[round(i * fim / n)] = q
    c.clipe(nome, quadros, fim)


def respirar(c, nome="Idle", fim=48, forca=1.0, cabeca=1.0):
    """Parado: peito sobe e desce, cabeça acompanha, orelha/cauda mexem de leve."""
    quadros = {}
    n = 6
    for i in range(n + 1):
        f = (i % n) / n
        s = math.sin(2 * math.pi * f)
        quadros[round(i * fim / n)] = {
            "peito": (-1.6 * s * forca, 0, 0), "lombo": (-0.8 * s * forca, 0, 0),
            "pescoco": (2.0 * s * cabeca, 0, 1.5 * math.sin(2 * math.pi * f + 1) * cabeca),
            "cabeca": (-2.5 * s * cabeca, 0, 0),
            "mandibula": (1.5 * max(0, s) * cabeca, 0, 0),
            "cauda_1": (0, 0, 6 * math.sin(2 * math.pi * f + 0.5)), "cauda_2": (0, 0, 9 * math.sin(2 * math.pi * f - 0.5)),
            "cauda_3": (0, 0, 12 * math.sin(2 * math.pi * f - 1.4)),
        }
    c.clipe(nome, quadros, fim)


def reacao(c, nome, lado, fim=12):
    """Leva o golpe: o corpo gira pro lado oposto e volta."""
    sinal = 1 if lado == "esq" else -1
    quadros = {
        0: {},
        3: {"lombo": (0, 0, 10 * sinal), "peito": (-6, 0, 16 * sinal), "pescoco": (10, 0, 20 * sinal), "cabeca": (-6, 0, 12 * sinal),
            "@raiz": (0.06 * sinal, -0.06, 0), "cauda_1": (0, 0, -25 * sinal), "cauda_2": (0, 0, -30 * sinal)},
        7: {"lombo": (0, 0, 4 * sinal), "peito": (-2, 0, 6 * sinal), "pescoco": (3, 0, 8 * sinal)},
        fim: {},
    }
    c.clipe(nome, quadros, fim, repete=False)


def morte(c, nome="Death", fim=40, queda=0.62):
    """Cai de lado e fica deitado."""
    pernas = {}
    for p in ("fe", "fd", "te", "td"):
        pernas[p + "_cima"] = (-26, 0, 0)
        pernas[p + "_baixo"] = (38, 0, 0)
        pernas[p + "_pe"] = (-14, 0, 0)
    inicio = {}
    meio = {"@raiz": (0, 0, -0.04), "pescoco": (12, 0, 0), "cabeca": (-6, 0, 0)}
    meio.update({k: (v[0] * 0.5, v[1], v[2]) for k, v in pernas.items()})
    fimq = {"raiz": (0, -88, 0), "@raiz": (queda, 0, -0.04), "pescoco": (18, 0, 14), "cabeca": (-10, 0, 10), "mandibula": (14, 0, 0),
            "lombo": (0, 0, -8), "cauda_1": (0, 0, 20), "cauda_2": (0, 0, 24)}
    fimq.update(pernas)
    quadros = {0: inicio, 10: meio, 22: fimq, fim: fimq}
    c.clipe(nome, quadros, fim, repete=False)


# ---------------------------------------------------------------- peças comuns
def pernas(c, pts, cor, r_cima=(0.12, 0.07), r_baixo=(0.06, 0.04), cor_pe="#201b18", pe="casco", cor_fn=None, ruido=0.1,
           grossura_tras=1.12, garras="#d8d0bc"):
    """As quatro pernas: coxa, junta, canela, pé e casco/pata. r_cima: (raio no topo, raio no joelho)."""
    from lib import tubo, elipsoide, cone
    for nome, d in pts["pernas"].items():
        g = grossura_tras if nome[0] == "t" else 1.0
        c.parte(nome + "_coxa", tubo([d["topo"], d["joelho"]], [(r_cima[0] * g * 0.95, r_cima[0] * g), r_cima[1]], lados=9), cor, [nome + "_cima"], cor_fn=cor_fn, ruido=ruido)
        c.parte(nome + "_junta", elipsoide(d["joelho"], (r_cima[1] * 1.1,) * 3, seg=(8, 6)), cor, [nome + "_cima"], cor_fn=cor_fn, ruido=ruido)
        c.parte(nome + "_canela", tubo([d["joelho"], d["tornozelo"]], [r_baixo[0], r_baixo[1]], lados=8), cor, [nome + "_baixo"], cor_fn=cor_fn, ruido=ruido)
        chao = d["chao"]
        c.parte(nome + "_pe", tubo([d["tornozelo"], chao + V(0, 0, 0.045)], [r_baixo[1], r_baixo[1] * 1.15], lados=8), cor, [nome + "_pe"], cor_fn=cor_fn, ruido=ruido)
        if pe == "casco":
            c.parte(nome + "_casco", elipsoide(chao + V(0, 0.03, 0.035), (r_baixo[1] * 1.5, r_baixo[1] * 2.0, 0.045), seg=(10, 6)), cor_pe, [nome + "_pe"], ruido=0.04)
        else:                                                                      # pata com garras
            c.parte(nome + "_pata", elipsoide(chao + V(0, 0.07, 0.04), (r_baixo[1] * 1.9, r_baixo[1] * 2.6, 0.05), seg=(10, 6)), cor_pe, [nome + "_pe"], ruido=0.05)
            for k in (-1, 0, 1):
                base = chao + V(k * r_baixo[1] * 0.95, 0.15, 0.04)
                c.parte(nome + "_garra", cone(base, base + V(k * 0.012, 0.08, -0.025), 0.016, lados=5), garras, [nome + "_pe"], ruido=0.02)


def ao_longo(a, b, t):
    return a + (b - a) * t

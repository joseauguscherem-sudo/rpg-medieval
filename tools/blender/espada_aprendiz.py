"""ESP-001 · Espada do Aprendiz. Espada simples e artesanal, de aço fosco com marcas de uso,
guarda e pomo de ferro escuro e cabo de couro enrolado.

    blender --background --python tools/blender/espada_aprendiz.py

Saídas: assets/3d/armas/espada_aprendiz.glb (o jogo), tools/blender/fontes/espada_aprendiz.blend (editável),
assets/interface/itens/arma_espada.png (ícone) e vistas em screenshots/v2/ (conferência).
Origem na mão (meio do cabo), lâmina pra +Z do Blender (= +Y do Godot), ponta em 1,14 m.
"""
import math
import os
import sys

import bpy
import numpy as np
from mathutils import Vector

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import rpg_blender as rb  # noqa: E402

# ---------------------------------------------------------------- medidas (metros)
Z_PONTA = 1.14
Z_BASE_LAMINA = 0.10
LARG_MAX = 0.045
ATLAS = 1024
# retângulos do atlas (u0, v0, u1, v1), v=0 é a base da imagem
R_LAMINA = (0.0, 0.0, 0.375, 1.0)
R_FERRO = (0.375, 0.5, 0.75, 1.0)
R_COURO = (0.375, 0.0, 0.75, 0.5)


def px(r):
    """Retângulo do atlas em pixels: (x0, y0, x1, y1)."""
    return (int(r[0] * ATLAS), int(r[1] * ATLAS), int(r[2] * ATLAS), int(r[3] * ATLAS))


# ---------------------------------------------------------------- textura
def pintar_atlas():
    cor = np.zeros((ATLAS, ATLAS, 3))
    rug = np.full((ATLAS, ATLAS), 0.6)
    metal = np.zeros((ATLAS, ATLAS))
    alt = np.full((ATLAS, ATLAS), 0.5)
    cor[:] = (0.25, 0.25, 0.26)

    # --- lâmina: aço escovado, bordas polidas, calha lisa, manchas de uso
    x0, y0, x1, y1 = px(R_LAMINA)
    h, w = y1 - y0, x1 - x0
    u = np.linspace(0, 1, w)[None, :] * np.ones((h, 1))
    v = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    risco = rb.fbm((h, w), (2, 90), 11, 3)                  # estrias no sentido do comprimento
    mancha = rb.fbm((h, w), (6, 3), 23, 4)
    pontos = rb.fbm((h, w), (40, 18), 37, 3)
    borda = np.clip(np.abs(u - 0.5) * 2, 0, 1)               # 0 no meio, 1 no fio
    polido = np.clip((borda - 0.82) / 0.18, 0, 1)            # o fio e o chanfro brilham
    gasto = np.clip((mancha - 0.52) * 3.2, 0, 1) * 0.8 + np.clip((pontos - 0.7) * 3.5, 0, 1) * 0.5
    base = 0.64 + (risco - 0.5) * 0.14 + polido * 0.12 - gasto * 0.28
    for c, mult in enumerate((1.0, 0.99, 0.95)):              # aço neutro, um fio quente (o céu do jogo já é azul)
        cor[y0:y1, x0:x1, c] = np.clip(base * mult, 0, 1)
    rug[y0:y1, x0:x1] = np.clip(0.50 + (risco - 0.5) * 0.30 + gasto * 0.25 - polido * 0.16, 0.22, 0.95)
    metal[y0:y1, x0:x1] = np.clip(0.82 - gasto * 0.25, 0, 1)
    alt[y0:y1, x0:x1] = 0.5 + (risco - 0.5) * 0.10 + (pontos - 0.5) * 0.06

    # --- ferro escuro da guarda e do pomo: martelado, escurecido
    x0, y0, x1, y1 = px(R_FERRO)
    h, w = y1 - y0, x1 - x0
    marteladas = rb.fbm((h, w), (14, 14), 51, 3)
    gasto = rb.fbm((h, w), (5, 5), 61, 4)
    base = 0.27 + (marteladas - 0.5) * 0.12 + np.clip((gasto - 0.55) * 2.2, 0, 1) * 0.2
    for c, mult in enumerate((1.0, 0.99, 1.0)):
        cor[y0:y1, x0:x1, c] = np.clip(base * mult, 0, 1)
    rug[y0:y1, x0:x1] = np.clip(0.52 + (marteladas - 0.5) * 0.35, 0.2, 0.95)
    metal[y0:y1, x0:x1] = 0.75
    alt[y0:y1, x0:x1] = 0.5 + (marteladas - 0.5) * 0.7

    # --- couro: faixas em espiral (cada faixa passa por baixo da seguinte) e poros
    x0, y0, x1, y1 = px(R_COURO)
    h, w = y1 - y0, x1 - x0
    u = np.linspace(0, 1, w)[None, :] * np.ones((h, 1))
    v = np.linspace(0, 1, h)[:, None] * np.ones((1, w))
    fase = (v * 14.0 + u * 3.0) % 1.0                         # 14 voltas ao longo do cabo; 3 inteiro: fecha na costura
    perfil = np.abs(fase - 0.5) * 2                             # 0 no meio da faixa, 1 na dobra
    vinco = np.clip((perfil - 0.78) / 0.22, 0, 1)
    abaulado = 1.0 - perfil ** 2
    poros = rb.fbm((h, w), (60, 40), 71, 3)
    desgaste = rb.fbm((h, w), (4, 4), 81, 3)
    base = 0.34 + (poros - 0.5) * 0.10 + np.clip((desgaste - 0.5) * 0.5, -0.1, 0.12) - vinco * 0.20
    cor[y0:y1, x0:x1, 0] = np.clip(base * 1.0, 0, 1)
    cor[y0:y1, x0:x1, 1] = np.clip(base * 0.60, 0, 1)
    cor[y0:y1, x0:x1, 2] = np.clip(base * 0.34, 0, 1)
    rug[y0:y1, x0:x1] = np.clip(0.72 + (poros - 0.5) * 0.25 - abaulado * 0.08, 0.3, 0.95)
    metal[y0:y1, x0:x1] = 0.0
    alt[y0:y1, x0:x1] = 0.3 + abaulado * 0.5 + (poros - 0.5) * 0.12

    # monta as imagens: a cor está em sRGB (o que eu pintei), então só empacota; o ORM e o relevo são dados
    h_total = ATLAS
    rgba_cor = np.concatenate([cor, np.ones((h_total, ATLAS, 1))], axis=-1)
    orm = np.stack([np.ones_like(rug), rug, metal, np.ones_like(rug)], axis=-1)
    normal = rb.normal_do_relevo(alt, 7.0)
    rgba_nor = np.concatenate([normal, np.ones((h_total, ATLAS, 1))], axis=-1)
    return rgba_cor, orm, rgba_nor


# ---------------------------------------------------------------- modelo
def perfil_lamina(d):
    """Seção da lâmina em unidades de meia-largura (x) e meia-espessura (y). d=1: calha funda no meio."""
    ft = 0.7 - 0.45 * d
    cima = [(-1, 0), (-0.6, 0.7), (-0.24, 0.7), (-0.16, ft), (0.16, ft), (0.24, 0.7), (0.6, 0.7), (1, 0)]
    baixo = [(0.6, -0.7), (0.24, -0.7), (0.16, -ft), (-0.16, -ft), (-0.24, -0.7), (-0.6, -0.7)]
    return cima + baixo


def montar_lamina(material):
    est = [
        (0.100, 0.044, 0.0085, 0.0), (0.130, 0.044, 0.0085, 0.0), (0.185, 0.043, 0.0085, 1.0),
        (0.450, 0.040, 0.0080, 1.0), (0.760, 0.035, 0.0072, 1.0), (0.835, 0.033, 0.0068, 0.0),
        (0.960, 0.026, 0.0056, 0.0), (1.060, 0.016, 0.0040, 0.0),
    ]
    secoes = []
    for z, w, t, d in est:
        secoes.append([Vector((px_ * w, py_ * t, z)) for px_, py_ in perfil_lamina(d)])
    reg = rb.regiao(*R_LAMINA)

    def uv(k, i, co):
        return reg(min(max(co.x / (2 * LARG_MAX) + 0.5, 0), 1), min(max((co.z - Z_BASE_LAMINA) / (Z_PONTA - Z_BASE_LAMINA), 0), 1))
    bm = rb.secoes_em_malha(secoes, True, Vector((0, 0, Z_PONTA)), uv, lambda co: uv(0, 0, co))
    return rb.objeto_de_malha("Lamina", bm, material, suave=False)


def montar_guarda(material):
    """Barra reta com as pontas caídas e um colar onde a lâmina entra."""
    reg = rb.regiao(*R_FERRO)
    z0 = 0.093
    n = 8
    secoes = []
    xs = np.linspace(-0.155, 0.155, 21)
    for x in xs:
        t = abs(x) / 0.155
        caida = -0.020 * t * t                              # as pontas descem em direção ao cabo
        rz = 0.0125 * (1.0 - 0.28 * t)                       # e afinam
        ry = 0.0165 * (1.0 - 0.38 * t)
        secoes.append([Vector((x, py_, z0 + caida + pz)) for pz, py_ in rb.anel_oitavado(rz, ry, n, math.pi / n)])

    def uv(k, i, co):
        return reg(k / (len(secoes) - 1), (i % n) / n)
    # fecha as pontas com tampas (inicio e fim) e usa a rotina de seções ao longo de X
    # (a rotina espera o eixo de avanço em z, então gira os pontos: avanço em x vira o "anel")
    bm = rb.secoes_em_malha(secoes, True, None, uv, lambda co: reg(0.5 + co.y * 8, 0.5 + (co.z - z0) * 8))
    guarda = rb.objeto_de_malha("Guarda", bm, material, suave=True)
    # colar da lâmina (bloco de seção oval, um pouco mais alto que a barra)
    cols = [[Vector((px_, py_, z)) for px_, py_ in rb.anel_oitavado(0.040, 0.0150, 10, math.pi / 10)] for z in (0.088, 0.106, 0.118)]
    cols[2] = [Vector((p.x * 0.8, p.y * 0.8, p.z)) for p in cols[2]]

    def uv2(k, i, co):
        return reg(0.5 + 0.5 * k / 2, (i % 10) / 10)
    bm2 = rb.secoes_em_malha(cols, True, None, uv2, lambda co: reg(0.5 + co.x * 6, 0.5 + co.y * 6))
    colar = rb.objeto_de_malha("Colar", bm2, material, suave=True)
    return [guarda, colar]


def torneado(perfil, lados, uv_regiao, v0, v1):
    """Peça de revolução: perfil = [(z, raio)], de baixo pra cima. Retorna o bmesh."""
    secoes = [[Vector((math.cos(math.tau * i / lados) * r, math.sin(math.tau * i / lados) * r, z)) for i in range(lados)] for z, r in perfil]
    reg = rb.regiao(*uv_regiao)

    def uv(k, i, co):
        return reg(i / lados, v0 + (v1 - v0) * k / (len(perfil) - 1))
    return rb.secoes_em_malha(secoes, True, None, uv, lambda co: reg(0.5 + co.x * 6, 0.5 + co.y * 6))


def montar_cabo(material):
    # cabo de seção oval levemente barriguda; 12 lados
    z_alto, z_baixo = 0.080, -0.125
    ring = 12
    secoes = []
    passos = 12
    for k in range(passos + 1):
        t = k / passos
        z = z_baixo + (z_alto - z_baixo) * t
        barriga = 1.0 + 0.12 * math.sin(math.pi * t)
        secoes.append([Vector((math.cos(math.tau * i / ring) * 0.0165 * barriga, math.sin(math.tau * i / ring) * 0.0150 * barriga, z)) for i in range(ring)])
    reg = rb.regiao(*R_COURO)

    def uv(k, i, co):
        return reg(i / ring, k / passos)
    bm = rb.secoes_em_malha(secoes, True, None, uv, lambda co: reg(0.5, 0.5))
    return rb.objeto_de_malha("Cabo", bm, material, suave=True)


def montar_pomo(material):
    """Virolas nas duas pontas do cabo e o pomo: disco facetado com um botão embaixo."""
    pecas = []
    for nome, perfil in (
        ("Virola_alta", [(0.074, 0.0195), (0.080, 0.0210), (0.088, 0.0205), (0.088, 0.0)]),
        ("Virola_baixa", [(-0.140, 0.0), (-0.140, 0.0200), (-0.126, 0.0215), (-0.120, 0.0190)]),
        ("Pomo", [(-0.205, 0.0), (-0.200, 0.010), (-0.186, 0.020), (-0.170, 0.031), (-0.158, 0.034),
                  (-0.146, 0.030), (-0.138, 0.022), (-0.136, 0.0)]),
    ):
        lados = 10 if nome == "Pomo" else 12
        pecas.append(rb.objeto_de_malha(nome, torneado(perfil, lados, R_FERRO, 0.1, 0.9), material, suave=(nome != "Pomo")))
    return pecas


def montar():
    rb.limpar()
    cor, orm, nor = pintar_atlas()
    i_cor = rb.salvar_imagem("espada_aprendiz_cor", cor)
    i_orm = rb.salvar_imagem("espada_aprendiz_orm", orm, True)
    i_nor = rb.salvar_imagem("espada_aprendiz_normal", nor, True)
    material = rb.material_pbr("Espada_Aprendiz", i_cor, i_orm, i_nor, 1.0)

    partes = [montar_lamina(material)] + montar_guarda(material) + [montar_cabo(material)] + montar_pomo(material)
    raiz = bpy.data.objects.new("ESP-001_Espada_do_Aprendiz", None)
    bpy.context.scene.collection.objects.link(raiz)
    for p in partes:
        p.parent = raiz
    mao = bpy.data.objects.new("Marcador_Empunhadura", None)
    mao.empty_display_size = 0.04
    bpy.context.scene.collection.objects.link(mao)
    mao.parent = raiz
    ponta = bpy.data.objects.new("Marcador_Ponta", None)
    ponta.empty_display_size = 0.04
    bpy.context.scene.collection.objects.link(ponta)
    ponta.parent = raiz
    ponta.location = (0, 0, Z_PONTA)
    return raiz, partes + [mao, ponta]


def renderizar(raiz, saida):
    rb.preparar_render(560, 560, 48)
    rb.luz_de_estudio((0, 0, 0.55), 1.0)
    cena = bpy.context.scene
    os.makedirs(saida, exist_ok=True)
    # vistas pra conferir (retrato) e o ícone (diagonal, quadrado)
    cena.render.resolution_x, cena.render.resolution_y = 480, 900
    rb.render_vista(os.path.join(saida, "espada_frente.png"), (0, -2.6, 0.55), (0, 0, 0.55), 55)
    rb.render_vista(os.path.join(saida, "espada_lado.png"), (2.6, 0, 0.55), (0, 0, 0.55), 55)
    rb.render_vista(os.path.join(saida, "espada_3quartos.png"), (-1.1, -1.7, 0.85), (0, 0, 0.5), 60)
    cena.render.resolution_x, cena.render.resolution_y = 512, 512
    raiz.rotation_euler = (0, math.radians(40), 0)
    rb.render_vista(os.path.join(RAIZ, "assets", "interface", "itens", "arma_espada.png"), (0, -3.6, 0.5), (0, 0, 0.5), 50, True, 1.5)
    raiz.rotation_euler = (0, 0, 0)


if __name__ == "__main__":
    RAIZ = rb.RAIZ
    raiz, objetos = montar()
    rb.exportar_glb([raiz] + objetos, os.path.join(RAIZ, "assets", "3d", "armas", "espada_aprendiz.glb"))
    os.makedirs(os.path.join(RAIZ, "tools", "blender", "fontes"), exist_ok=True)
    renderizar(raiz, os.path.join(RAIZ, "screenshots", "v2"))
    bpy.ops.wm.save_as_mainfile(filepath=os.path.join(RAIZ, "tools", "blender", "fontes", "espada_aprendiz.blend"))
    n = sum(len(o.data.polygons) for o in objetos if o.type == "MESH")
    print("ESPADA_OK faces=%d" % n)

"""Integra um modelo 3D bonito (gerado fora, por exemplo numa ferramenta de imagem-para-3D) num monstro do jogo.

O modelo novo vem parado, sem esqueleto. Este script pega o esqueleto e as animações de um "doador" (um monstro rigado que já funciona no
jogo), encaixa o modelo novo nele (mesma escala e posição), COPIA os pesos de pele do doador pro modelo novo (vértice a vértice, pelos
vizinhos mais próximos) e exporta o GLB animado pro jogo. O doador pode ser um .blend de tools/blender/fontes/criaturas/ ou um GLB/GLTF.

    blender --background --python tools/blender/integrar_modelo.py -- <modelo.glb> <doador> <saida.glb> [giro=0] [malha=nome] [sem_anim=0]

  <doador>   nome do .blend em tools/blender/fontes/criaturas/ (ex.: javali, lobo, dragao_fogo, ogro_esmagador) ou caminho de um GLB
  giro       graus em volta do eixo vertical, se o modelo novo olha pro lado errado (o certo: de frente pro +Z do glTF)
  malha      nome da malha do doador (se não der pra achar sozinha)
  sem_anim   1 = não exporta animações (humanoides: o jogo usa as do herói)
  ajuste     altura = escala pela altura (humanoides em T-pose); padrão = pela maior medida
  textura    lado máximo das texturas em pixels (padrão 1024; as do Meshy vêm em 2K ou mais)

Os humanoides usam o esqueleto do herói (doadores ogro_esmagador, ogro_arremessador ou brutamontes têm o corpo inteiro nele).
Passo a passo e tabela de doadores: entregas/inimigos/LEIA-ME.md.
"""
import math
import os
import sys

import bpy
from mathutils import Vector, kdtree

RAIZ = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", ".."))
FONTES = os.path.join(RAIZ, "tools", "blender", "fontes", "criaturas")
IGNORAR = ("Male_Ranger", "SuperHero", "Eyes", "Eyebrows", "Icosphere")


def argumentos():
    a = sys.argv[sys.argv.index("--") + 1:]
    pos = [x for x in a if "=" not in x]
    opt = dict(x.split("=", 1) for x in a if "=" in x)
    return pos[0], pos[1], pos[2], opt


def abrir_doador(doador):
    caminho = doador if os.path.exists(doador) else os.path.join(FONTES, doador + ".blend")
    if caminho.lower().endswith(".blend"):
        bpy.ops.wm.open_mainfile(filepath=caminho)
    else:
        bpy.ops.wm.read_factory_settings(use_empty=True)
        if caminho.lower().endswith(".fbx"):
            bpy.ops.import_scene.fbx(filepath=caminho)
        else:
            bpy.ops.import_scene.gltf(filepath=caminho)
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    return arm


def malha_do_doador(arm, nome):
    candidatas = [o for o in bpy.data.objects if o.type == "MESH" and not any(t in o.name for t in IGNORAR)
                  and any(m.type == "ARMATURE" for m in o.modifiers)]
    if nome:
        achadas = [o for o in candidatas if o.name == nome]
        if achadas:
            return achadas[0]
    return max(candidatas, key=lambda o: len(o.data.vertices))


def caixa(obj):
    pts = [obj.matrix_world @ Vector(c) for c in obj.bound_box]
    return Vector((min(p.x for p in pts), min(p.y for p in pts), min(p.z for p in pts))), Vector((max(p.x for p in pts), max(p.y for p in pts), max(p.z for p in pts)))


def importar_novo(caminho, antes):
    bpy.ops.import_scene.gltf(filepath=caminho)
    novos = [o for o in bpy.data.objects if o.name not in antes]
    for o in [o for o in novos if o.name.startswith("Icosphere")]:       # formas de osso que o importador cria
        bpy.data.objects.remove(o)
    novos = [o for o in novos if o.name in bpy.data.objects]
    malhas = [o for o in novos if o.type == "MESH"]
    for o in malhas:                                 # solta de pais (cada nó do glTF) mantendo a posição
        m = o.matrix_world.copy()
        o.parent = None
        o.matrix_world = m
        o.data.transform(o.matrix_world)
        o.matrix_world = o.matrix_world.Identity(4)
    for o in novos:
        if o.type != "MESH":
            bpy.data.objects.remove(o)
    bpy.ops.object.select_all(action="DESELECT")
    for o in malhas:
        o.select_set(True)
    bpy.context.view_layer.objects.active = malhas[0]
    if len(malhas) > 1:
        bpy.ops.object.join()
    return bpy.context.view_layer.objects.active


def encaixar(novo, doador, giro, por_altura=False):
    if giro:
        r = math.radians(giro)
        from mathutils import Matrix
        novo.data.transform(Matrix.Rotation(r, 4, "Z"))
    mn, mx = caixa(novo)
    dmn, dmx = caixa(doador)
    nd, dd = mx - mn, dmx - dmn
    # humanoides em T-pose: pela altura (o vão dos braços varia); bichos: pela maior medida (comprimento ou envergadura)
    s = (dd.z / max(nd.z, 1e-6)) if por_altura else (max(dd) / max(max(nd), 1e-6))
    novo.data.transform(__import__("mathutils").Matrix.Scale(s, 4))
    mn, mx = caixa(novo)
    desloca = Vector(((dmn.x + dmx.x) / 2 - (mn.x + mx.x) / 2, (dmn.y + dmx.y) / 2 - (mn.y + mx.y) / 2, dmn.z - mn.z))
    novo.data.transform(__import__("mathutils").Matrix.Translation(desloca))
    return s


def copiar_pesos(doador, novo, vizinhos=3):
    """Pra cada vértice do modelo novo, mistura os pesos dos vizinhos mais próximos do doador (inverso da distância)."""
    d = doador.data
    nomes = {g.index: g.name for g in doador.vertex_groups}
    arvore = kdtree.KDTree(len(d.vertices))
    mundo = doador.matrix_world
    for v in d.vertices:
        arvore.insert(mundo @ v.co, v.index)
    arvore.balance()
    grupos = {n: novo.vertex_groups.new(name=n) for n in nomes.values()}
    pesos_vertice = []
    for v in novo.data.vertices:
        achados = arvore.find_n(novo.matrix_world @ v.co, vizinhos)
        acc = {}
        for co, idx, dist in achados:
            w = 1.0 / (dist + 0.01) ** 2
            for g in d.vertices[idx].groups:
                acc[nomes[g.group]] = acc.get(nomes[g.group], 0.0) + g.weight * w
        # no máximo 4 ossos por vértice (o Godot lê 4), somando 1
        top = sorted(acc.items(), key=lambda t: -t[1])[:4]
        soma = sum(w for _, w in top) or 1.0
        for nome, w in top:
            grupos[nome].add([v.index], w / soma, "REPLACE")


def refazer_faixas():
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    anim = arm.animation_data_create()
    anim.action = None
    for t in list(anim.nla_tracks):
        anim.nla_tracks.remove(t)
    feitas = []
    for acao in bpy.data.actions:
        faixa = anim.nla_tracks.new()
        faixa.name = acao.name
        faixa.strips.new(acao.name, 0, acao)
        feitas.append(acao.name)
    return feitas


def principal():
    modelo, doador_nome, saida, opt = argumentos()
    arm = abrir_doador(doador_nome)
    doador = malha_do_doador(arm, opt.get("malha"))
    para_apagar = [o for o in bpy.data.objects if o.type == "MESH" and o is not doador]
    for o in para_apagar:
        bpy.data.objects.remove(o)
    antes = {o.name for o in bpy.data.objects}
    novo = importar_novo(os.path.abspath(modelo), antes)
    novo.name = os.path.splitext(os.path.basename(saida))[0]
    s = encaixar(novo, doador, float(opt.get("giro", 0)), opt.get("ajuste") == "altura")
    copiar_pesos(doador, novo)
    mod = novo.modifiers.new("Esqueleto", "ARMATURE")
    mod.object = arm
    novo.parent = arm
    novo.matrix_parent_inverse = arm.matrix_world.inverted()          # esqueleto com escala própria (ex.: em cm) não pode mexer no tamanho
    bpy.data.objects.remove(doador)
    # texturas do Meshy vêm em 2K/4K: pro jogo, 1024 é suficiente e o arquivo fica ~10x menor
    lado = int(opt.get("textura", 1024))
    for img in bpy.data.images:
        if img.size[0] > lado or img.size[1] > lado:
            img.scale(lado, lado)
    clipes = [] if opt.get("sem_anim") == "1" else refazer_faixas()
    bpy.ops.object.select_all(action="DESELECT")
    arm.select_set(True)
    novo.select_set(True)
    bpy.context.view_layer.objects.active = arm
    os.makedirs(os.path.dirname(os.path.abspath(saida)), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=os.path.abspath(saida), export_format="GLB", use_selection=True, export_yup=True, export_cameras=False,
                              export_lights=False, export_animations=bool(clipes), export_animation_mode="NLA_TRACKS", export_skins=True, export_apply=False,
                              export_image_format="JPEG", export_jpeg_quality=88)
    print("INTEGRADO", saida, "escala", round(s, 3), "clipes", clipes)


if __name__ == "__main__":
    principal()

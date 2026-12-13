"""Integra um modelo 3D bonito (gerado fora, por exemplo numa ferramenta de imagem-para-3D) num monstro do jogo.

O modelo novo vem parado, sem esqueleto. Este script pega o esqueleto e as animações de um "doador" (um monstro rigado que já funciona no
jogo), encaixa o modelo novo nele (mesma escala e posição), COPIA os pesos de pele do doador pro modelo novo (vértice a vértice, pelos
vizinhos mais próximos) e exporta o GLB animado pro jogo. O doador pode ser um .blend de tools/blender/fontes/criaturas/ ou um GLB/GLTF.

    blender --background --python tools/blender/integrar_modelo.py -- <modelo.glb> <doador> <saida.glb> [giro=0] [malha=nome] [sem_anim=0]

  <doador>   nome do .blend em tools/blender/fontes/criaturas/ (ex.: javali, lobo, dragao_fogo, ogro_esmagador) ou caminho de um GLB
  giro       graus em volta do eixo vertical, se o modelo novo olha pro lado errado (o certo: de frente pro +Z do glTF)
  malha      nome da malha do doador (se não der pra achar sozinha)
  sem_anim   1 = não exporta animações (humanoides: o jogo usa as do herói)
  humano     1 = humanoide em A-pose/braços caídos: abre os braços pra T e calcula os pesos por proximidade aos ossos do herói
  calor      1 = (com humano=1) pesos pelo "calor" do Blender numa cópia remalhada: melhor pra gigantes com braço colado no corpo
  ajuste     altura = escala pela altura (humanoides em T-pose); padrão = pela maior medida
  faces      meta de faces quando o modelo vem pesado demais (padrão 40000)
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
    # NÃO usar obj.bound_box: o Blender não atualiza a caixa depois de data.transform() e o modelo novo ia parar no lugar errado (afundado no chão,
    # fora do centro do esqueleto, pesos errados). Aqui a caixa sai dos vértices de verdade (o doador, no repouso).
    m = obj.matrix_world
    pts = [m @ v.co for v in obj.data.vertices]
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


def reduzir(novo, alvo=40000):
    """Modelo sem remalha (milhões de faces, ex.: gerado direto no site do Meshy): reduz pra ~alvo faces, mantendo UV e material."""
    n = len(novo.data.polygons)
    print("FACES", n)
    if n <= alvo * 1.5:
        return
    mod = novo.modifiers.new("reduz", "DECIMATE")
    mod.ratio = alvo / n
    dg = bpy.context.evaluated_depsgraph_get()
    me = bpy.data.meshes.new_from_object(novo.evaluated_get(dg))
    novo.modifiers.remove(mod)
    novo.data = me
    print("FACES depois", len(me.polygons))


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


def osso_mundo(arm, nome, ponta=False):
    b = arm.data.bones[nome]
    return arm.matrix_world @ (b.tail_local if ponta else b.head_local)


def ligar_humanoide(novo, arm, calor=False):
    """Humanoide do Meshy (braços caídos) no esqueleto do herói (T-pose): 1) estima o ângulo dos braços do modelo; 2) cria uma cópia do
    esqueleto com os braços nessa pose e calcula os pesos por proximidade aos ossos; 3) volta os braços pra T deformando o modelo;
    4) liga o modelo (já em T) no esqueleto original. Assim as animações do herói não esticam nem rasgam o braço."""
    import numpy as np
    from mathutils import Matrix
    ossos_ignorar = ("root",)
    co = np.array([novo.matrix_world @ v.co for v in novo.data.vertices])
    giros = {}
    for lado, sinal in (("l", 1.0), ("r", -1.0)):
        ombro = osso_mundo(arm, "upperarm_" + lado)
        d0 = (osso_mundo(arm, "hand_" + lado, True) - ombro).normalized()
        lado_mesh = co[(co[:, 0] - ombro.x) * sinal > 0.12]
        dist = np.linalg.norm(lado_mesh - np.array(ombro), axis=1)
        topo = lado_mesh[np.argsort(-dist)[:max(8, len(dist) // 150)]].mean(axis=0)
        alvo = (Vector(topo) - ombro).normalized()
        ang = math.degrees(d0.angle(alvo))
        print("BRACO", lado, "angulo", round(ang, 1))
        giros[lado] = d0.rotation_difference(alvo) if ang > 6.0 else None
    # cópia do esqueleto com os braços na pose do modelo (descendentes do braço giram juntos em volta do ombro)
    tmp = arm.copy()
    tmp.data = arm.data.copy()
    tmp.name = "esqueleto_a"
    bpy.context.scene.collection.objects.link(tmp)
    bpy.context.view_layer.objects.active = tmp
    bpy.ops.object.select_all(action="DESELECT")
    tmp.select_set(True)
    bpy.ops.object.mode_set(mode="EDIT")
    eds = tmp.data.edit_bones
    for lado, rot in giros.items():
        if rot is None:
            continue
        ombro = tmp.matrix_world @ eds["upperarm_" + lado].head
        R = rot.to_matrix()
        pilha = [eds["upperarm_" + lado]]
        while pilha:
            eb = pilha.pop()
            eb.head = ombro + R @ (eb.head - ombro)
            eb.tail = ombro + R @ (eb.tail - ombro)
            pilha.extend(eb.children)
    bpy.ops.object.mode_set(mode="OBJECT")
    # pesos por proximidade aos segmentos dos ossos da cópia
    nomes = [b.name for b in tmp.data.bones if b.name not in ossos_ignorar and "leaf" not in b.name]
    cab = np.array([tmp.matrix_world @ tmp.data.bones[n].head_local for n in nomes])
    pon = np.array([tmp.matrix_world @ tmp.data.bones[n].tail_local for n in nomes])
    eixo = pon - cab
    comp2 = np.maximum((eixo ** 2).sum(axis=1), 1e-9)
    D = np.zeros((len(co), len(nomes)))
    for i in range(len(nomes)):
        t = np.clip(((co - cab[i]) * eixo[i]).sum(axis=1) / comp2[i], 0.0, 1.0)
        D[:, i] = np.linalg.norm(co - (cab[i] + t[:, None] * eixo[i]), axis=1)
    W = 1.0 / (D + 0.02) ** 3
    corte = np.sort(W, axis=1)[:, -3][:, None]                # só os 3 ossos mais próximos
    W = np.where(W >= corte, W, 0.0)
    W /= W.sum(axis=1, keepdims=True)
    for g in list(novo.vertex_groups):
        novo.vertex_groups.remove(g)
    grupos = {n: novo.vertex_groups.new(name=n) for n in nomes}
    pesos_calor = None
    if calor:
        # "calor" do Blender numa cópia fechada (remalha em voxels): separa braço de tronco melhor que a distância; depois copia pro modelo
        proxy = novo.copy()
        proxy.data = novo.data.copy()
        proxy.name = "proxy_calor"
        bpy.context.scene.collection.objects.link(proxy)
        mr = proxy.modifiers.new("remalha", "REMESH")
        mr.mode = "VOXEL"
        mr.voxel_size = 0.028
        dg0 = bpy.context.evaluated_depsgraph_get()
        proxy.data = bpy.data.meshes.new_from_object(proxy.evaluated_get(dg0))
        proxy.modifiers.remove(mr)
        for g in list(proxy.vertex_groups):
            proxy.vertex_groups.remove(g)
        print("PROXY", len(proxy.data.vertices), "vertices")
        bpy.ops.object.select_all(action="DESELECT")
        proxy.select_set(True)
        tmp.select_set(True)
        bpy.context.view_layer.objects.active = tmp
        bpy.ops.object.parent_set(type="ARMATURE_AUTO")
        arv = kdtree.KDTree(len(proxy.data.vertices))
        for v in proxy.data.vertices:
            arv.insert(proxy.matrix_world @ v.co, v.index)
        arv.balance()
        nomes_p = {g.index: g.name for g in proxy.vertex_groups}
        pesos_calor = []
        for v in novo.data.vertices:
            _, idx, _ = arv.find(novo.matrix_world @ v.co)
            pesos_calor.append({nomes_p[g.group]: g.weight for g in proxy.data.vertices[idx].groups if g.weight > 0.01})
        bpy.data.objects.remove(proxy)
    for vi in range(len(co)):
        if pesos_calor is not None and pesos_calor[vi]:
            for n, w in pesos_calor[vi].items():
                if n in grupos:
                    grupos[n].add([vi], float(w), "REPLACE")
        else:
            for k in np.where(W[vi] > 0.01)[0]:
                grupos[nomes[k]].add([vi], float(W[vi, k]), "REPLACE")
    # nenhum vértice pode ficar sem peso (o exportador criaria um osso "neutral_bone" que o Godot não conhece): completa com o osso mais próximo
    for v in novo.data.vertices:
        if sum(g.weight for g in v.groups) < 0.01:
            k = int(np.argmax(W[v.index]))
            grupos[nomes[k]].add([v.index], 1.0, "REPLACE")
    # volta os braços pra T: com a cópia posada ao contrário, o modificador deforma o modelo e a gente guarda o resultado
    mod = novo.modifiers.new("A_pra_T", "ARMATURE")
    mod.object = tmp
    bpy.context.view_layer.objects.active = tmp
    bpy.ops.object.mode_set(mode="POSE")
    for lado, rot in giros.items():
        if rot is None:
            continue
        pb = tmp.pose.bones["upperarm_" + lado]
        M = pb.bone.matrix_local.to_3x3()
        pb.rotation_mode = "QUATERNION"
        pb.rotation_quaternion = (M.inverted() @ rot.inverted().to_matrix() @ M).to_quaternion()
    bpy.ops.object.mode_set(mode="OBJECT")
    bpy.context.view_layer.update()
    dg = bpy.context.evaluated_depsgraph_get()
    ev = novo.evaluated_get(dg)
    me = ev.to_mesh()
    novas = [Vector(v.co) for v in me.vertices]
    ev.to_mesh_clear()
    novo.modifiers.remove(mod)
    for v, c in zip(novo.data.vertices, novas):
        v.co = novo.matrix_world.inverted() @ c
    novo.data.update()
    bpy.data.objects.remove(tmp)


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
    reduzir(novo, int(opt.get("faces", 40000)))
    s = encaixar(novo, doador, float(opt.get("giro", 0)), opt.get("ajuste") == "altura")
    if opt.get("humano") == "1":
        ligar_humanoide(novo, arm, opt.get("calor") == "1")
    else:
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

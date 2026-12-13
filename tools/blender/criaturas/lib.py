"""Fábrica de criaturas do Blender (roda DENTRO do Blender, em linha de comando).

    blender --background --python tools/blender/criaturas/javali.py

O que faz: monta a criatura por código (elipsoides, tubos e cones), liga um esqueleto, calcula os pesos por
proximidade, pinta as cores nos vértices, grava os clipes de animação e exporta o GLB pro jogo.
Metros. O corpo olha pra -Y do Blender (= +Z do glTF, que é como o jogo espera os modelos), +Z é pra cima.
Use V(x, frente, z): "frente" positivo vai na direção da cara.

Animação: as poses são escritas em graus, nos eixos do esqueleto em repouso (eixo X = o lado do bicho):
rx negativo leva a ponta de um osso que aponta pra baixo (perna) pra frente, e o focinho pra cima.
"""
import json
import math
import os
import sys

import bmesh
import bpy
import numpy as np
from mathutils import Euler, Matrix, Quaternion, Vector, noise

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, os.path.join(AQUI, ".."))
import rpg_blender as rb  # noqa: E402

RAIZ = rb.RAIZ
TEXTURAS = os.path.join(RAIZ, "assets", "3d", "texturas", "bestiario")      # feitas por tools/texturas/bestiario.py
ZONAS_DUPLAS = {"membrana_raio", "veu_agua", "escama_salamandra", "pelo_geada", "escama_veneno", "escama_ignarok", "cristal_brasa"}      # asa fina: aparece dos dois lados
try:
    META_TEXTURAS = json.load(open(os.path.join(TEXTURAS, "texturas.json")))
except OSError:
    META_TEXTURAS = {}


def V(x, frente, z):
    return Vector((x, -frente, z))


def hexa(h):
    h = h.lstrip("#")
    return tuple(int(h[i:i + 2], 16) / 255.0 for i in (0, 2, 4))


# ---------------------------------------------------------------- geometria (cada uma devolve um bmesh)
def _perp(eixo, anterior=None):
    eixo = eixo.normalized()
    if anterior is None:
        ref = Vector((0, 0, 1)) if abs(eixo.z) < 0.9 else Vector((1, 0, 0))
        u = eixo.cross(ref).normalized()
    else:
        u = (anterior - eixo * anterior.dot(eixo))
        u = u.normalized() if u.length > 1e-6 else eixo.cross(Vector((0, 0, 1))).normalized()
    w = eixo.cross(u).normalized()
    return u, w


def tubo(pontos, raios, lados=10, tampa_ini=True, tampa_fim=True, fechar=False):
    """Tubo que passa pelos pontos. raios: um número ou (largura, espessura) por ponto. Pontas arredondadas."""
    bm = bmesh.new()
    n = len(pontos)
    aneis = []
    u = None
    eixos = []
    for i, p in enumerate(pontos):
        if i == 0:
            eixo = pontos[1] - pontos[0]
        elif i == n - 1:
            eixo = pontos[-1] - pontos[-2]
        else:
            eixo = pontos[i + 1] - pontos[i - 1]
        eixos.append(eixo.normalized())
        u, w = _perp(eixo, u)
        r = raios[i]
        rx, rw = (r, r) if not isinstance(r, (tuple, list)) else r
        aneis.append([bm.verts.new(p + u * (math.cos(2 * math.pi * k / lados) * rx) + w * (math.sin(2 * math.pi * k / lados) * rw))
                      for k in range(lados)])
    for i in range(n - 1):
        for k in range(lados):
            k2 = (k + 1) % lados
            bm.faces.new((aneis[i][k], aneis[i][k2], aneis[i + 1][k2], aneis[i + 1][k]))

    def tampa(anel, ponto, para_fora, r):
        rx, rw = (r, r) if not isinstance(r, (tuple, list)) else r
        m = (rx + rw) * 0.5
        # um anel intermediário e a ponta, pra ficar redondo
        u1, w1 = _perp(para_fora)
        meio = [bm.verts.new(ponto + para_fora * (m * 0.38) + (v.co - ponto) * 0.8 - para_fora * (v.co - ponto).dot(para_fora) * 0.8)
                for v in anel]
        polo = bm.verts.new(ponto + para_fora * (m * 0.72))
        for k in range(lados):
            k2 = (k + 1) % lados
            bm.faces.new((anel[k], anel[k2], meio[k2], meio[k]))
            bm.faces.new((meio[k], meio[k2], polo))

    if fechar:                                    # tubo em laço (cinto, faixa, aro): liga o último anel ao primeiro
        for k in range(lados):
            k2 = (k + 1) % lados
            bm.faces.new((aneis[-1][k], aneis[-1][k2], aneis[0][k2], aneis[0][k]))
    else:
        if tampa_ini:
            tampa(aneis[0], pontos[0], -eixos[0], raios[0])
        if tampa_fim:
            tampa(aneis[-1], pontos[-1], eixos[-1], raios[-1])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def elipsoide(centro, raios, giro=(0, 0, 0), seg=(14, 10)):
    """giro em graus (XYZ), aplicado depois de esticar nos raios (x, y, z do Blender)."""
    bm = bmesh.new()
    bmesh.ops.create_uvsphere(bm, u_segments=seg[0], v_segments=seg[1], radius=1.0)
    rot = Euler(tuple(math.radians(g) for g in giro), "XYZ").to_matrix()
    for v in bm.verts:
        c = Vector((v.co.x * raios[0], v.co.y * raios[1], v.co.z * raios[2]))
        v.co = rot @ c + centro
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def cone(base, ponta, raio, lados=6, achata=1.0):
    """Espinho/dente/chifre reto. 'achata' < 1 amassa a base numa placa."""
    bm = bmesh.new()
    eixo = ponta - base
    u, w = _perp(eixo)
    anel = [bm.verts.new(base + u * (math.cos(2 * math.pi * k / lados) * raio) + w * (math.sin(2 * math.pi * k / lados) * raio * achata))
            for k in range(lados)]
    topo = bm.verts.new(ponta)
    centro = bm.verts.new(base - eixo.normalized() * raio * 0.25)
    for k in range(lados):
        k2 = (k + 1) % lados
        bm.faces.new((anel[k], anel[k2], topo))
        bm.faces.new((anel[k2], anel[k], centro))
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def caixa(centro, tamanho, giro=(0, 0, 0)):
    bm = bmesh.new()
    bmesh.ops.create_cube(bm, size=1.0)
    rot = Euler(tuple(math.radians(g) for g in giro), "XYZ").to_matrix()
    for v in bm.verts:
        v.co = rot @ Vector((v.co.x * tamanho[0], v.co.y * tamanho[1], v.co.z * tamanho[2])) + centro
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces)
    return bm


def amassar(bm, forca=0.03, escala=6.0, semente=0.0):
    """Deixa a superfície irregular (pelo, pedra, casca)."""
    for v in bm.verts:
        p = v.co
        d = noise.noise(Vector((p.x * escala + semente, p.y * escala, p.z * escala)))
        n = v.normal if v.normal.length > 0 else Vector((0, 0, 1))
        v.co = p + n * (d * forca)
    return bm


# ---------------------------------------------------------------- a criatura
class Criatura:
    def __init__(self, nome):
        self.nome = nome
        self.partes = []
        self.ossos = {}
        self.clipes = {}
        self.arm = None
        self.tintas = {}

    # -- partes
    def parte(self, nome, bm, cor, ossos, suave=True, ruido=0.12, cor_fn=None, zona=None):
        """ossos: lista dos ossos que movem a peça (1 = rígida; vários = mistura pela distância).
        zona: nome de uma textura do bestiário (ver mapear/zonas); sem zona a peça usa só a cor dos vértices."""
        self.partes.append({"nome": nome, "bm": bm, "cor": hexa(cor) if isinstance(cor, str) else cor, "ossos": ossos,
                            "suave": suave, "ruido": ruido, "cor_fn": cor_fn, "zona": zona})

    def mapear(self, prefixos, padrao=None):
        """Dá zona de textura às peças pelo começo do nome: {"placa": "pedra_ogro", "presa": None}. 'padrao' vale pro resto
        (None = continua só com a cor dos vértices). Peças que já têm zona não mudam."""
        for pt in self.partes:
            if pt["zona"] is not None:
                continue
            achou = False
            for pref, z in prefixos.items():
                if (pref[1:] in pt["nome"]) if pref.startswith("*") else pt["nome"].startswith(pref):
                    pt["zona"] = z
                    achou = True
                    break
            if not achou and padrao is not None:
                pt["zona"] = padrao

    def tingir(self, zona, tinta):
        """Tinta (multiplica RGB) uma zona: cria uma cópia da textura. Chame antes de construir()."""
        self.tintas[zona] = tinta

    def osso(self, nome, cabeca, ponta, pai=None):
        self.ossos[nome] = (cabeca, ponta, pai)

    def usar_esqueleto(self, arm):
        """Em vez de criar ossos, usa o esqueleto que já está na cena (o do herói, pros humanoides)."""
        self.arm = arm
        self.ossos = {}
        for b in arm.data.bones:
            self.ossos[b.name] = (arm.matrix_world @ b.head_local, arm.matrix_world @ b.tail_local, b.parent.name if b.parent else None)

    # -- construção
    def construir(self, estatico=False):
        """estatico=True: peça sem esqueleto (armas, escudos, props) — só malha e cor nos vértices."""
        bm = bmesh.new()
        camada = bm.verts.layers.int.new("parte")
        for i, pt in enumerate(self.partes):
            mapa = {}
            for v in pt["bm"].verts:
                nv = bm.verts.new(v.co)
                nv[camada] = i
                mapa[v] = nv
            for f in pt["bm"].faces:
                nf = bm.faces.new([mapa[v] for v in f.verts])
                nf.smooth = pt["suave"]
            pt["bm"].free()
        malha = bpy.data.meshes.new(self.nome)
        bm.to_mesh(malha)
        pidx = np.array([v[camada] for v in bm.verts], dtype=int)
        bm.free()
        obj = bpy.data.objects.new(self.nome, malha)
        bpy.context.scene.collection.objects.link(obj)
        self.obj = obj
        self.pidx = pidx
        self.co = np.array([v.co[:] for v in malha.vertices], dtype=float)
        self._materiais()
        self._cores()
        self._uv_e_materiais()
        if estatico:
            return obj
        if self.arm is None:
            self._esqueleto()
        self._pesos()
        return obj

    def _material_plano(self):
        mat = bpy.data.materials.new(self.nome + "_pele")
        mat.use_nodes = True
        nos, lig = mat.node_tree.nodes, mat.node_tree.links
        nos.clear()
        saida = nos.new("ShaderNodeOutputMaterial")
        bsdf = nos.new("ShaderNodeBsdfPrincipled")
        cor = nos.new("ShaderNodeVertexColor")
        cor.layer_name = "Cor"
        lig.new(cor.outputs["Color"], bsdf.inputs["Base Color"])
        bsdf.inputs["Roughness"].default_value = 0.82
        lig.new(bsdf.outputs["BSDF"], saida.inputs["Surface"])
        return mat

    def _imagem(self, arquivo, tinta=None, nao_cor=False):
        caminho = os.path.join(TEXTURAS, arquivo)
        img = bpy.data.images.load(caminho, check_existing=False)
        if tinta is not None:                         # cópia tingida: multiplica os pixels e empacota
            px = np.empty(len(img.pixels), dtype=np.float32)
            img.pixels.foreach_get(px)
            px = px.reshape(-1, 4)
            lin = rb.srgb_para_linear(np.array(tinta))
            px[:, :3] = np.clip(px[:, :3] * lin, 0, 1)
            img.pixels.foreach_set(px.ravel())
            img.pack()
        img.colorspace_settings.name = "Non-Color" if nao_cor else "sRGB"
        return img

    def _material_luz(self, zona):
        """Zona "luz:#rrggbb": superfície que brilha (olho de monstro, brasa). O Godot importa como emissão."""
        cor = list(hexa(zona[4:])) + [1.0]
        mat = bpy.data.materials.new("%s_luz_%s" % (self.nome, zona[5:]))
        mat.use_nodes = True
        nos, lig = mat.node_tree.nodes, mat.node_tree.links
        nos.clear()
        saida = nos.new("ShaderNodeOutputMaterial")
        bsdf = nos.new("ShaderNodeBsdfPrincipled")
        lig.new(bsdf.outputs["BSDF"], saida.inputs["Surface"])
        bsdf.inputs["Base Color"].default_value = [c * 0.3 for c in cor[:3]] + [1.0]
        bsdf.inputs["Emission Color"].default_value = cor
        bsdf.inputs["Emission Strength"].default_value = 3.5
        bsdf.inputs["Roughness"].default_value = 0.3
        return mat

    def _material_textura(self, zona):
        if zona.startswith("luz:"):
            return self._material_luz(zona)
        meta = META_TEXTURAS[zona]
        mat = bpy.data.materials.new("%s_%s" % (self.nome, zona))
        mat.use_nodes = True
        nos, lig = mat.node_tree.nodes, mat.node_tree.links
        nos.clear()
        saida = nos.new("ShaderNodeOutputMaterial")
        bsdf = nos.new("ShaderNodeBsdfPrincipled")
        lig.new(bsdf.outputs["BSDF"], saida.inputs["Surface"])
        alb = nos.new("ShaderNodeTexImage")
        alb.image = self._imagem(zona + ".png", self.tintas.get(zona))
        lig.new(alb.outputs["Color"], bsdf.inputs["Base Color"])
        nor = nos.new("ShaderNodeTexImage")
        nor.image = self._imagem(zona + "_n.png", nao_cor=True)
        mapa = nos.new("ShaderNodeNormalMap")
        mapa.inputs["Strength"].default_value = 1.0
        lig.new(nor.outputs["Color"], mapa.inputs["Color"])
        lig.new(mapa.outputs["Normal"], bsdf.inputs["Normal"])
        bsdf.inputs["Roughness"].default_value = meta["rugosidade"]
        bsdf.inputs["Metallic"].default_value = meta["metal"]
        if zona in ZONAS_DUPLAS:
            mat.use_backface_culling = False
        return mat

    def _materiais(self):
        """Um material pra peças sem zona (cor nos vértices) e um por zona de textura usada."""
        self.zonas_usadas = []
        for pt in self.partes:
            z = pt["zona"]
            if z not in self.zonas_usadas:
                self.zonas_usadas.append(z)
        for z in self.zonas_usadas:
            self.obj.data.materials.append(self._material_plano() if z is None else self._material_textura(z))

    def _uv_e_materiais(self):
        """UV por projeção de caixa (cada face usa o plano mais de frente pra ela), em metros do ladrilho da zona,
        e o índice de material de cada face."""
        malha = self.obj.data
        npoly = len(malha.polygons)
        if npoly == 0:
            return
        normais = np.empty(npoly * 3, dtype=np.float64)
        malha.polygons.foreach_get("normal", normais)
        normais = normais.reshape(-1, 3)
        inicio = np.empty(npoly, dtype=np.int64)
        total = np.empty(npoly, dtype=np.int64)
        malha.polygons.foreach_get("loop_start", inicio)
        malha.polygons.foreach_get("loop_total", total)
        vloop = np.empty(len(malha.loops), dtype=np.int64)
        malha.loops.foreach_get("vertex_index", vloop)
        poly_do_loop = np.repeat(np.arange(npoly), total)
        parte_do_poly = self.pidx[vloop[inicio]]
        eixo = np.abs(normais).argmax(axis=1)[poly_do_loop]
        co = self.co[vloop]
        c1 = np.where(eixo == 0, co[:, 1], co[:, 0])
        c2 = np.where(eixo == 2, co[:, 1], co[:, 2])
        escala = np.array([(META_TEXTURAS[pt["zona"]]["ladrilho"] if pt["zona"] and not pt["zona"].startswith("luz:") else 1.0) for pt in self.partes])[parte_do_poly][poly_do_loop]
        desloca = ((parte_do_poly * 0.6180339) % 1.0)[poly_do_loop]
        uv = np.stack([c1 / escala + desloca, c2 / escala + desloca * 0.7], axis=1)
        camada = malha.uv_layers.new(name="UVMap")
        camada.data.foreach_set("uv", uv.astype(np.float32).ravel())
        idx_mat = np.array([self.zonas_usadas.index(pt["zona"]) for pt in self.partes])[parte_do_poly]
        malha.polygons.foreach_set("material_index", idx_mat.astype(np.int32))
        for p in malha.polygons:
            pass

    def _cores(self):
        malha = self.obj.data
        n = len(self.co)
        rgb = np.zeros((n, 3))
        for i, pt in enumerate(self.partes):
            idx = np.where(self.pidx == i)[0]
            base = np.array(pt["cor"], dtype=float)
            for j in idx:
                p = Vector(self.co[j])
                c = np.array(pt["cor_fn"](p), dtype=float) if pt["cor_fn"] else base
                if pt["ruido"] > 0:
                    r = noise.fractal(p * 7.0, 0.5, 2.0, 3) * pt["ruido"] * 2.2
                    c = c * (1.0 + r)
                rgb[j] = np.clip(c, 0, 1)
        lin = rb.srgb_para_linear(rgb)
        attr = malha.color_attributes.new("Cor", "FLOAT_COLOR", "POINT")
        dados = np.concatenate([lin, np.ones((n, 1))], axis=1).astype(np.float32)
        attr.data.foreach_set("color", dados.ravel())

    def _esqueleto(self):
        dados = bpy.data.armatures.new(self.nome + "_esqueleto")
        arm = bpy.data.objects.new(self.nome + "_Rig", dados)
        bpy.context.scene.collection.objects.link(arm)
        bpy.context.view_layer.objects.active = arm
        arm.select_set(True)
        bpy.ops.object.mode_set(mode="EDIT")
        for nome, (c, p, pai) in self.ossos.items():
            eb = dados.edit_bones.new(nome)
            eb.head, eb.tail = c, p
            if pai:
                eb.parent = dados.edit_bones[pai]
        bpy.ops.object.mode_set(mode="OBJECT")
        self.arm = arm

    def _pesos(self):
        nomes = list(self.ossos)
        cab = np.array([self.ossos[n][0][:] for n in nomes], dtype=float)
        pon = np.array([self.ossos[n][1][:] for n in nomes], dtype=float)
        eixo = pon - cab
        comp2 = np.maximum((eixo ** 2).sum(axis=1), 1e-9)
        grupos = {n: self.obj.vertex_groups.new(name=n) for n in nomes}
        for i, pt in enumerate(self.partes):
            idx = np.where(self.pidx == i)[0]
            if len(idx) == 0:
                continue
            usar = [nomes.index(o) for o in pt["ossos"]]
            if len(usar) == 1:
                grupos[nomes[usar[0]]].add([int(j) for j in idx], 1.0, "REPLACE")
                continue
            p = self.co[idx]                                          # (m,3)
            d = np.zeros((len(idx), len(usar)))
            for c, b in enumerate(usar):
                t = np.clip(((p - cab[b]) * eixo[b]).sum(axis=1) / comp2[b], 0.0, 1.0)
                perto = cab[b] + t[:, None] * eixo[b]
                d[:, c] = np.linalg.norm(p - perto, axis=1)
            w = 1.0 / (d + 0.03) ** 4
            w /= w.sum(axis=1, keepdims=True)
            for k, j in enumerate(idx):
                for c, b in enumerate(usar):
                    if w[k, c] > 0.02:
                        grupos[nomes[b]].add([int(j)], float(w[k, c]), "REPLACE")
        mod = self.obj.modifiers.new("Esqueleto", "ARMATURE")
        mod.object = self.arm
        self.obj.parent = self.arm

    # -- animação
    def _rest(self, osso):
        return self.arm.data.bones[osso].matrix_local.to_3x3()

    def clipe(self, nome, quadros, fim, repete=True):
        """quadros: {n: {"osso": (rx, ry, rz) graus, "@osso": (dx, dy, dz) metros}}. O último quadro repete o primeiro
        quando 'repete'. Os ossos que aparecem em qualquer quadro voltam ao repouso nos quadros em que faltam."""
        anim = self.arm.animation_data_create()
        acao = bpy.data.actions.new(nome)
        anim.action = acao
        usados = set()
        for q in quadros.values():
            usados.update(k for k in q.keys() if k.lstrip("@") in self.arm.pose.bones)   # ossos que o bicho não tem são ignorados
        for n in sorted(quadros):
            q = quadros[n]
            for chave in usados:
                osso = chave.lstrip("@")
                pb = self.arm.pose.bones[osso]
                m = self._rest(osso)
                if chave.startswith("@"):
                    d = Vector(q.get(chave, (0, 0, 0)))
                    pb.location = m.inverted() @ d
                    pb.keyframe_insert("location", frame=n)
                else:
                    rx, ry, rz = q.get(chave, (0, 0, 0))
                    r = Euler((math.radians(rx), math.radians(ry), math.radians(rz)), "XYZ").to_matrix()
                    pb.rotation_mode = "QUATERNION"
                    pb.rotation_quaternion = (m.inverted() @ r @ m).to_quaternion()
                    pb.keyframe_insert("rotation_quaternion", frame=n)
        acao.use_fake_user = True
        self.clipes[nome] = (acao, fim, repete)
        anim.action = None
        for pb in self.arm.pose.bones:
            pb.location = (0, 0, 0)
            pb.rotation_quaternion = (1, 0, 0, 0)

    def mostrar_quadro(self, nome, quadro):
        anim = self.arm.animation_data
        anim.use_nla = False                      # as faixas da exportação não podem somar no preview
        for pb in self.arm.pose.bones:            # a exportação deixa o esqueleto na última pose amostrada: volta ao repouso
            pb.location = (0, 0, 0)
            pb.rotation_quaternion = (1, 0, 0, 0)
        anim.action = self.clipes[nome][0]
        bpy.context.scene.frame_set(quadro)
        bpy.context.view_layer.update()

    # -- saída
    def exportar_estatico(self, caminho, blend=None):
        """Props sem esqueleto (o machado do Lenhador, escudos...): origem na empunhadura, +Z do Blender pra cima."""
        bpy.ops.object.select_all(action="DESELECT")
        self.obj.select_set(True)
        bpy.context.view_layer.objects.active = self.obj
        os.makedirs(os.path.dirname(caminho), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=caminho, export_format="GLB", use_selection=True, export_yup=True,
                                  export_cameras=False, export_lights=False, export_animations=False, export_skins=False,
                                  export_apply=True, export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
        if blend:
            os.makedirs(os.path.dirname(blend), exist_ok=True)
            bpy.ops.wm.save_as_mainfile(filepath=blend)

    def exportar_pecas(self, caminho, blend=None):
        """Humanoides: exporta só as peças novas (malhas ligadas ao esqueleto do herói), sem animação nenhuma."""
        bpy.ops.object.select_all(action="DESELECT")
        self.arm.select_set(True)
        self.obj.select_set(True)
        bpy.context.view_layer.objects.active = self.arm
        os.makedirs(os.path.dirname(caminho), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=caminho, export_format="GLB", use_selection=True, export_yup=True,
                                  export_cameras=False, export_lights=False, export_animations=False, export_skins=True,
                                  export_apply=False, export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
        if blend:
            os.makedirs(os.path.dirname(blend), exist_ok=True)
            bpy.ops.wm.save_as_mainfile(filepath=blend)

    def exportar(self, caminho, blend=None):
        anim = self.arm.animation_data_create()
        anim.action = None
        for t in list(anim.nla_tracks):
            anim.nla_tracks.remove(t)
        for nome, (acao, fim, repete) in self.clipes.items():
            faixa = anim.nla_tracks.new()
            faixa.name = nome
            faixa.strips.new(nome, 0, acao)
        bpy.ops.object.select_all(action="DESELECT")
        self.arm.select_set(True)
        self.obj.select_set(True)
        bpy.context.view_layer.objects.active = self.arm
        os.makedirs(os.path.dirname(caminho), exist_ok=True)
        bpy.ops.export_scene.gltf(filepath=caminho, export_format="GLB", use_selection=True, export_yup=True,
                                  export_cameras=False, export_lights=False, export_animations=True,
                                  export_animation_mode="NLA_TRACKS", export_skins=True, export_apply=False,
                                  export_vertex_color="ACTIVE", export_active_vertex_color_when_no_material=True)
        if blend:
            os.makedirs(os.path.dirname(blend), exist_ok=True)
            bpy.ops.wm.save_as_mainfile(filepath=blend)


# ---------------------------------------------------------------- conferência
_estudio = False


def fotografar(pasta, prefixo, centro, tamanho, vistas=("frente", "lado", "tres_quartos"), amostras=24, largura=640, altura=480):
    """Renderiza vistas de conferência (frente, lado, 3/4, costas) do que estiver na cena."""
    os.makedirs(pasta, exist_ok=True)
    centro = Vector(centro)
    global _estudio
    if not _estudio:
        rb.preparar_render(largura, altura, amostras)
        rb.luz_de_estudio(centro, tamanho)
        _estudio = True
    d = tamanho * 2.4
    posicoes = {
        "frente": Vector((0.0, -d, centro[2] + tamanho * 0.1)),
        "lado": Vector((d, 0.0, centro[2] + tamanho * 0.1)),
        "tres_quartos": Vector((d * 0.72, -d * 0.72, centro[2] + tamanho * 0.35)),
        "costas": Vector((-d * 0.5, d * 0.85, centro[2] + tamanho * 0.3)),
    }
    for nome in vistas:
        rb.render_vista(os.path.join(pasta, "%s_%s.png" % (prefixo, nome)), posicoes[nome], centro, lente=48.0)


def montar_fotos(pasta, prefixo, vistas, saida):
    """Junta as vistas num PNG só (Pillow, fora do Blender, se existir)."""
    try:
        from PIL import Image
    except ImportError:
        return
    ims = [Image.open(os.path.join(pasta, "%s_%s.png" % (prefixo, v))).convert("RGBA") for v in vistas]
    w, h = ims[0].size
    folha = Image.new("RGBA", (w * len(ims), h), (60, 64, 72, 255))
    for i, im in enumerate(ims):
        folha.alpha_composite(im, (i * w, 0))
    folha.convert("RGB").save(saida)

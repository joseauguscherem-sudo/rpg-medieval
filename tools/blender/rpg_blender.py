"""Ferramentas comuns dos geradores do Blender (rodam DENTRO do Blender, em linha de comando):

    blender --background --python tools/blender/espada_aprendiz.py

Cada gerador monta o modelo por código, faz as texturas (mapas de cor, metal+rugosidade e relevo),
exporta o GLB pro jogo, salva o .blend editável e rende as vistas pra conferir (frente, lado, 3/4 e ícone).
Metros, +Z do Blender = pra cima da arma, origem na empunhadura (o Godot recebe +Y como "pra cima").
"""
import math
import os
import bpy
import bmesh
import numpy as np
from mathutils import Vector

RAIZ = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))


# ---------------------------------------------------------------- cena
def limpar():
    bpy.ops.wm.read_factory_settings(use_empty=True)


def objeto_de_malha(nome, bm, material=None, suave=False):
    malha = bpy.data.meshes.new(nome)
    bm.to_mesh(malha)
    bm.free()
    obj = bpy.data.objects.new(nome, malha)
    bpy.context.scene.collection.objects.link(obj)
    for p in malha.polygons:
        p.use_smooth = suave
    if material is not None:
        malha.materials.append(material)
    return obj


# ---------------------------------------------------------------- geometria
def secoes_em_malha(secoes, fechar_inicio=True, ponta=None, uv_lado=None, uv_tampa=None):
    """Liga anéis de pontos (todos com o mesmo número) em faces. 'ponta' fecha o fim num único vértice.
    uv_lado(k, i, co) -> (u, v), com i indo de 0 até n (o último repete o primeiro, pra costura).
    uv_tampa(co) -> (u, v) para as tampas."""
    bm = bmesh.new()
    camada = bm.loops.layers.uv.new("UVMap")
    n = len(secoes[0])
    aneis = [[bm.verts.new(p) for p in s] for s in secoes]
    for k in range(len(aneis) - 1):
        for i in range(n):
            j = (i + 1) % n
            f = bm.faces.new([aneis[k][i], aneis[k][j], aneis[k + 1][j], aneis[k + 1][i]])
            if uv_lado:
                for l, (kk, ii) in zip(f.loops, [(k, i), (k, i + 1), (k + 1, i + 1), (k + 1, i)]):
                    l[camada].uv = uv_lado(kk, ii, secoes[kk][ii % n])
    if ponta is not None:
        apice = bm.verts.new(ponta)
        for i in range(n):
            j = (i + 1) % n
            f = bm.faces.new([aneis[-1][i], aneis[-1][j], apice])
            if uv_lado:
                kk = len(aneis) - 1
                for l, c in zip(f.loops, [(kk, i), (kk, i + 1)]):
                    l[camada].uv = uv_lado(kk, c[1], secoes[kk][c[1] % n])
                f.loops[2][camada].uv = uv_lado(kk, i, ponta)
    if fechar_inicio:
        f = bm.faces.new(list(reversed(aneis[0])))
        if uv_tampa:
            for l in f.loops:
                l[camada].uv = uv_tampa(l.vert.co)
    if ponta is None:
        f = bm.faces.new(aneis[-1])
        if uv_tampa:
            for l in f.loops:
                l[camada].uv = uv_tampa(l.vert.co)
    bmesh.ops.remove_doubles(bm, verts=bm.verts[:], dist=1e-6)      # anéis de raio zero viram pontos
    bmesh.ops.dissolve_degenerate(bm, dist=1e-7, edges=bm.edges[:])
    bmesh.ops.recalc_face_normals(bm, faces=bm.faces[:])
    return bm


def anel_oitavado(raio_x, raio_y, lados=8, giro=0.0):
    return [(math.cos(giro + math.tau * i / lados) * raio_x, math.sin(giro + math.tau * i / lados) * raio_y)
            for i in range(lados)]


def regiao(u0, v0, u1, v1):
    """Devolve uma função que leva (u, v) de 0..1 pra dentro do retângulo do atlas."""
    return lambda u, v: (u0 + u * (u1 - u0), v0 + v * (v1 - v0))


# ---------------------------------------------------------------- textura (numpy)
def ruido(tam, celulas, semente):
    """Ruído suave (valor, interpolação cúbica) em uma grade tam[0] (linhas) x tam[1] (colunas) com 'celulas' células."""
    rng = np.random.default_rng(semente)
    cy, cx = celulas
    grade = rng.random((cy + 2, cx + 2))
    ys = np.linspace(0, cy, tam[0], endpoint=False)
    xs = np.linspace(0, cx, tam[1], endpoint=False)
    y0 = ys.astype(int)
    x0 = xs.astype(int)
    fy = ys - y0
    fx = xs - x0
    fy = fy * fy * (3 - 2 * fy)
    fx = fx * fx * (3 - 2 * fx)
    a = grade[np.ix_(y0, x0)]
    b = grade[np.ix_(y0, x0 + 1)]
    c = grade[np.ix_(y0 + 1, x0)]
    d = grade[np.ix_(y0 + 1, x0 + 1)]
    topo = a * (1 - fx)[None, :] + b * fx[None, :]
    base = c * (1 - fx)[None, :] + d * fx[None, :]
    return topo * (1 - fy)[:, None] + base * fy[:, None]


def fbm(tam, celulas, semente, oitavas=4):
    total = np.zeros(tam)
    amp, soma = 1.0, 0.0
    for o in range(oitavas):
        total += amp * ruido(tam, (celulas[0] * 2 ** o, celulas[1] * 2 ** o), semente + o * 17)
        soma += amp
        amp *= 0.5
    return total / soma


def normal_do_relevo(altura, forca):
    """Mapa normal (convenção OpenGL, o que o glTF usa) a partir de um mapa de altura 0..1."""
    dy, dx = np.gradient(altura)
    nx = -dx * forca
    ny = -dy * forca
    nz = np.ones_like(nx)
    comp = np.sqrt(nx * nx + ny * ny + nz * nz)
    return np.stack([nx / comp * 0.5 + 0.5, ny / comp * 0.5 + 0.5, nz / comp * 0.5 + 0.5], axis=-1)


def srgb_para_linear(c):
    c = np.asarray(c, dtype=float)
    return np.where(c <= 0.04045, c / 12.92, ((c + 0.055) / 1.055) ** 2.4)


def salvar_imagem(nome, rgba, cor_nao_cor=False):
    """rgba: (altura, largura, 4) em 0..1, linha 0 = base da imagem (v=0). Devolve a imagem do Blender, empacotada."""
    h, w, _ = rgba.shape
    img = bpy.data.images.new(nome, w, h, alpha=True)
    img.colorspace_settings.name = "Non-Color" if cor_nao_cor else "sRGB"
    img.pixels.foreach_set(rgba.astype(np.float32).ravel())
    img.pack()
    return img


def material_pbr(nome, cor_img, orm_img, normal_img, forca_normal=1.0):
    """Principled com cor, (rugosidade no G e metal no B de uma imagem só, como o glTF) e relevo."""
    mat = bpy.data.materials.new(nome)
    mat.use_nodes = True
    nos, lig = mat.node_tree.nodes, mat.node_tree.links
    nos.clear()
    saida = nos.new("ShaderNodeOutputMaterial")
    bsdf = nos.new("ShaderNodeBsdfPrincipled")
    lig.new(bsdf.outputs["BSDF"], saida.inputs["Surface"])
    cor = nos.new("ShaderNodeTexImage")
    cor.image = cor_img
    lig.new(cor.outputs["Color"], bsdf.inputs["Base Color"])
    orm = nos.new("ShaderNodeTexImage")
    orm.image = orm_img
    sep = nos.new("ShaderNodeSeparateColor")
    lig.new(orm.outputs["Color"], sep.inputs["Color"])
    lig.new(sep.outputs["Green"], bsdf.inputs["Roughness"])
    lig.new(sep.outputs["Blue"], bsdf.inputs["Metallic"])
    nor = nos.new("ShaderNodeTexImage")
    nor.image = normal_img
    mapa = nos.new("ShaderNodeNormalMap")
    mapa.inputs["Strength"].default_value = forca_normal
    lig.new(nor.outputs["Color"], mapa.inputs["Color"])
    lig.new(mapa.outputs["Normal"], bsdf.inputs["Normal"])
    return mat


# ---------------------------------------------------------------- exportar e render
def exportar_glb(objetos, caminho):
    bpy.ops.object.select_all(action="DESELECT")
    for o in objetos:
        o.select_set(True)
    bpy.context.view_layer.objects.active = objetos[0]
    os.makedirs(os.path.dirname(caminho), exist_ok=True)
    bpy.ops.export_scene.gltf(filepath=caminho, export_format="GLB", use_selection=True, export_apply=True,
                              export_yup=True, export_cameras=False, export_lights=False,
                              export_image_format="AUTO", export_animations=False)


def preparar_render(largura=512, altura=512, amostras=40):
    cena = bpy.context.scene
    cena.render.engine = "CYCLES"
    cena.cycles.device = "CPU"
    cena.cycles.samples = amostras
    cena.cycles.use_denoising = True
    cena.render.resolution_x = largura
    cena.render.resolution_y = altura
    cena.render.film_transparent = True
    cena.render.image_settings.file_format = "PNG"
    cena.render.image_settings.color_mode = "RGBA"
    try:
        cena.view_settings.view_transform = "AgX"
    except TypeError:
        cena.view_settings.view_transform = "Standard"
    cena.view_settings.exposure = -0.7
    # ambiente neutro: cinza suave com um pouco de céu azulado, pra o metal ter o que refletir
    mundo = bpy.data.worlds.new("Estudio")
    mundo.use_nodes = True
    fundo = mundo.node_tree.nodes["Background"]
    fundo.inputs["Color"].default_value = (0.34, 0.37, 0.42, 1.0)
    fundo.inputs["Strength"].default_value = 1.0
    cena.world = mundo


def luz_de_estudio(centro, tamanho=1.2):
    cena = bpy.context.scene
    def area(nome, pos, energia, lado, cor=(1, 1, 1)):
        d = bpy.data.lights.new(nome, "AREA")
        d.energy = energia
        d.size = lado
        d.color = cor
        o = bpy.data.objects.new(nome, d)
        cena.collection.objects.link(o)
        o.location = Vector(pos)
        direcao = Vector(centro) - o.location
        o.rotation_euler = direcao.to_track_quat("-Z", "Y").to_euler()
        return o
    area("principal", (centro[0] - 1.4 * tamanho, centro[1] - 1.6 * tamanho, centro[2] + 1.0 * tamanho), 260 * tamanho, 1.4 * tamanho, (1.0, 0.95, 0.88))
    area("recorte", (centro[0] + 1.6 * tamanho, centro[1] + 1.3 * tamanho, centro[2] + 0.8 * tamanho), 160 * tamanho, 1.2 * tamanho, (0.8, 0.88, 1.0))
    area("enchimento", (centro[0] + 0.4 * tamanho, centro[1] - 2.0 * tamanho, centro[2] - 0.4 * tamanho), 70 * tamanho, 2.0 * tamanho)


def render_vista(nome_arquivo, camera_pos, alvo, lente=60.0, ortografica=False, escala_orto=1.4):
    cena = bpy.context.scene
    cam_dados = bpy.data.cameras.new("cam")
    cam_dados.lens = lente
    if ortografica:
        cam_dados.type = "ORTHO"
        cam_dados.ortho_scale = escala_orto
    cam = bpy.data.objects.new("cam", cam_dados)
    cena.collection.objects.link(cam)
    cam.location = Vector(camera_pos)
    cam.rotation_euler = (Vector(alvo) - cam.location).to_track_quat("-Z", "Y").to_euler()
    cena.camera = cam
    cena.render.filepath = nome_arquivo
    bpy.ops.render.render(write_still=True)
    bpy.data.objects.remove(cam)
    bpy.data.cameras.remove(cam_dados)

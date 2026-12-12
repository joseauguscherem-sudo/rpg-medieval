"""Peças de humanoide feitas no Blender, ligadas ao MESMO esqueleto do herói (os humanoides do jogo usam as animações dele).

Cada script de humanoide (bandidos.py, lenhador.py...) abre a roupa base (Male_Ranger) só pra conferir no render, cria as peças
novas (máscara, capuz, ombreira, escudo...) e exporta um GLB só com elas. No jogo a espécie lista esse GLB em "pecas",
junto com a roupa base tingida: ver scripts/inimigos/especies.gd.

Eixos: o boneco olha pra -Y do Blender, +X é o lado esquerdo dele (ossos terminados em _l). Metros.
"""
import math
import os
import sys

AQUI = os.path.dirname(os.path.abspath(__file__))
sys.path.insert(0, AQUI)
import bpy  # noqa: E402
from mathutils import Vector  # noqa: E402

import lib  # noqa: E402
from lib import V, tubo, elipsoide, cone, caixa, amassar, hexa  # noqa: E402

ROUPA = os.path.join(lib.RAIZ, "assets", "3d", "inimigos", "roupas", "Male_Ranger.gltf")
CABECA = os.path.join(lib.RAIZ, "assets", "3d", "heroi", "cabeca.gltf")


def abrir_base(tinta=(0.5, 0.42, 0.34)):
    """Limpa a cena e abre a roupa base com o esqueleto (e a cabeça) só pra render. Devolve o esqueleto."""
    lib.rb.limpar()
    bpy.ops.import_scene.gltf(filepath=ROUPA)
    arm = [o for o in bpy.data.objects if o.type == "ARMATURE"][0]
    for o in list(bpy.data.objects):
        if o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    bpy.ops.import_scene.gltf(filepath=CABECA)
    for o in list(bpy.data.objects):
        if o.type == "ARMATURE" and o is not arm:
            for filho in list(o.children):
                filho.parent = arm
                for m in filho.modifiers:
                    if m.type == "ARMATURE":
                        m.object = arm
            bpy.data.objects.remove(o)
        elif o.name.startswith("Icosphere"):
            bpy.data.objects.remove(o)
    for o in bpy.data.objects:
        if o.type == "MESH":
            for mat in o.data.materials:
                if mat and mat.use_nodes:
                    bsdf = mat.node_tree.nodes.get("Principled BSDF")
                    if bsdf:
                        bsdf.inputs["Base Color"].default_value = tuple(list(tinta) + [1.0]) if "Skin" not in mat.name and "SuperHero" not in o.name else (0.75, 0.55, 0.45, 1.0)
    return arm


def osso(arm, nome, t=0.0):
    b = arm.data.bones[nome]
    return arm.matrix_world @ (b.head_local + (b.tail_local - b.head_local) * t)


def esconder_base(nomes_com):
    """Some com a roupa base que o jogo não vai mostrar (ex.: o capuz que a espécie corta com "sem")."""
    for o in bpy.data.objects:
        if o.type == "MESH" and any(t in o.name for t in nomes_com):
            o.hide_render = True
            o.hide_viewport = True


def fotografar_humano(prefixo, vistas=("frente", "lado", "tres_quartos")):
    fotos = os.path.join(lib.RAIZ, "screenshots", "v2", "blender")
    lib.fotografar(fotos, prefixo, Vector((0, 0, 1.0)), 1.15, vistas=vistas)

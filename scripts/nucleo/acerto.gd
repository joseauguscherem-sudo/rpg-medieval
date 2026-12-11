class_name Acerto
extends Area3D
## Área que as flechas acertam (maior que o corpo usado pra andar).

const CAMADA := 16

var dono: Node


func receber_flecha(dano: float, ponto: Vector3) -> void:
	dono.receber_flecha(dano, ponto)


func prender_flecha(flecha: Node3D) -> void:
	dono.prender_flecha(flecha)

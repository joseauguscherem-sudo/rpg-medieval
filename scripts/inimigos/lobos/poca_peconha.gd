class_name PocaPeconha
extends Node3D
## Poça que o salto do Lobo da Peçonha deixa: machuca quem fica em cima.

const RAIO := 1.3
const DURA := 5.0

var jogador: Jogador
var dano := 3.0
var dono := "Lobo da Peçonha"

var _t := 0.0
var _relogio := 0.0
var _disco: MeshInstance3D


func _ready() -> void:
	_disco = MeshInstance3D.new()
	_disco.mesh = MundoBase.cilindro_mesh(RAIO, RAIO, 0.04, 24)
	_disco.material_override = Efeitos.material_luz(Color("#5fae35"), 0.5)
	_disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_disco.position.y = 0.02
	add_child(_disco)
	var borda := Efeitos.anel(RAIO, 0.06, Color("#8be25f"), 0.8)
	borda.position.y = 0.06
	add_child(borda)


func _physics_process(delta: float) -> void:
	_t += delta
	_relogio += delta
	_disco.transparency = clampf(_t - (DURA - 1.0), 0.0, 1.0)
	if _relogio >= 0.5:
		_relogio = 0.0
		Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.15, Color("#8be25f"), 6, 0.9, false)
		if is_instance_valid(jogador) and not jogador.morto and jogador.global_position.y < global_position.y + 1.0 \
				and Vector2(jogador.global_position.x - global_position.x, jogador.global_position.z - global_position.z).length() < RAIO:
			jogador.marcar_agressor(self, dono, "poça de veneno")
			jogador.receber_dano(dano, false)
	if _t >= DURA:
		queue_free()

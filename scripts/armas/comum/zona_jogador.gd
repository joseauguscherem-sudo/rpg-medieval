class_name ZonaJogador
extends Node3D
## Algo que o jogador deixa no chão: poça de magma ou de veneno, rastro de fogo, círculo de
## guarda e armadilha. Pulsa de tempos em tempos; a armadilha espera alguém pisar.

var combate: CombateArmas
var raio := 3.0
var duracao := 5.0
var intervalo := 0.5
var cor := Color.WHITE
var aspecto := "poca"              # "poca", "magma", "guarda" ou "armadilha"
var ao_pulsar := Callable()        # (zona, inimigos dentro)
var ao_disparar := Callable()      # (zona) só na armadilha

var _t := 0.0
var _passo := 0.0
var _armada := false


func _ready() -> void:
	if aspecto == "armadilha":
		_montar_armadilha()
		return
	var disco := MeshInstance3D.new()
	disco.mesh = MundoBase.cilindro_mesh(raio, raio, 0.03, 32)
	disco.material_override = Efeitos.material_luz(cor, 0.34 if aspecto != "guarda" else 0.16)
	disco.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	disco.position.y = 0.06
	add_child(disco)
	var borda := Efeitos.anel(raio, 0.08, cor, 0.85)
	borda.position.y = 0.1
	add_child(borda)
	if aspecto == "guarda":
		for i in 8:                              # marcos do juramento em volta do círculo
			var marco := MeshInstance3D.new()
			marco.mesh = MundoBase.cilindro_mesh(0.0, 0.09, 0.9, 4)
			marco.material_override = Efeitos.material_luz(cor, 0.8)
			var a := TAU * i / 8.0
			marco.position = Vector3(cos(a), 0, sin(a)) * raio + Vector3.UP * 0.45
			add_child(marco)
		return
	var bolhas := Efeitos.particulas(cor, int(14 + raio * 8), raio * 0.7, 0.9, 0.11)
	bolhas.gravity = Vector3(0, 1.6, 0)
	bolhas.scale = Vector3(1, 0.25, 1)
	bolhas.position.y = 0.2
	bolhas.lifetime = 0.7
	add_child(bolhas)


func _montar_armadilha() -> void:
	var ferro := ArmasIniciais._material(Color("#565d66"), 0.8, 0.4)
	for i in 8:
		var dente := MeshInstance3D.new()
		dente.mesh = MundoBase.cilindro_mesh(0.0, 0.07, 0.28, 4)
		dente.material_override = ferro
		var a := TAU * i / 8.0
		dente.position = Vector3(cos(a) * 0.42, 0.14, sin(a) * 0.42)
		dente.rotation = Vector3(-sin(a) * 0.5, 0, cos(a) * 0.5)
		add_child(dente)
	var prato := MeshInstance3D.new()
	prato.mesh = MundoBase.cilindro_mesh(0.3, 0.34, 0.08, 12)
	prato.material_override = ferro
	prato.position.y = 0.05
	add_child(prato)
	var aviso := Efeitos.anel(raio, 0.05, cor, 0.35)
	aviso.position.y = 0.08
	add_child(aviso)


func _physics_process(delta: float) -> void:
	if not is_instance_valid(combate.jogador):
		queue_free()
		return
	_t += delta
	if _t >= duracao:
		queue_free()
		return
	var dentro := Alvos.perto(get_parent(), global_position, raio)
	if aspecto == "armadilha":
		_armada = _armada or _t >= 0.6
		if _armada and not dentro.is_empty():
			ao_disparar.call(self)
			queue_free()
		return
	_passo += delta
	if _passo >= intervalo or _t <= delta * 1.5:
		_passo = 0.0
		if ao_pulsar.is_valid():
			ao_pulsar.call(self, dentro)

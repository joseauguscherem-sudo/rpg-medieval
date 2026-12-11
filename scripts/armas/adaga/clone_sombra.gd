class_name CloneSombra
extends CharacterBody3D
## Cópia de sombra da ult do assassino: corre até o inimigo e ataca com as duas adagas.
## Cada clone pega um alvo diferente quando há mais de um.

const DURACAO := 16.0
const VELOCIDADE := 8.5
const ALCANCE_DA_CACA := 20.0
const DISTANCIA_DE_GOLPE := 1.5
const DANO := 5.0
const COR := Color("#7a3fc0")
const VEU := Color("#2a1148")
const GOLPES := ["estocada", "fisgada", "talho", "tesoura"]

var jogador: Jogador
var indice := 0
var total := 3

var _boneco: Boneco3D
var _vida := DURACAO
var _espera := 0.0
var _ate_o_impacto := -1.0
var _golpe := 0
var _alvo: Node3D


func _ready() -> void:
	add_to_group("clones_da_sombra")
	collision_layer = 0
	collision_mask = Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO
	var forma := CollisionShape3D.new()
	var capsula := CapsuleShape3D.new()
	capsula.height = 1.7
	capsula.radius = 0.32
	forma.shape = capsula
	forma.position.y = 0.85
	add_child(forma)
	_boneco = Boneco3D.new()
	add_child(_boneco)
	_boneco.equipar("adaga")
	_boneco.vestir(jogador.equipamento)
	_boneco.rotation.y = jogador._yaw
	# véu roxo e um pouco transparente: dá pra ver na hora quem é o de verdade
	var veu := Efeitos.material_luz(VEU, 0.62)
	for m: MeshInstance3D in _boneco.find_children("*", "MeshInstance3D", true, false):
		m.material_overlay = veu
		m.transparency = 0.18
		m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_golpe = indice
	_espera = 0.12 * indice
	_fumaca()


func sumir() -> void:
	if is_queued_for_deletion():
		return
	_fumaca()
	queue_free()


func _fumaca() -> void:
	Efeitos.explosao(get_parent(), global_position + Vector3.UP * 0.8, COR, 18, 1.8, false)


## O lugar dele em volta do dono, quando não há quem atacar.
func _meu_lugar() -> Vector3:
	var a := TAU * indice / total + jogador._yaw + PI / total
	return jogador.global_position + Vector3(cos(a), 0, sin(a)) * 1.9


## Sem tipo de propósito: o inimigo pode já ter sumido do mundo.
func _vale(alvo: Variant) -> bool:
	if not is_instance_valid(alvo) or alvo.global_position.distance_to(jogador.global_position) > ALCANCE_DA_CACA:
		return false
	return not alvo is Lobo or (alvo as Lobo)._vivo()


func _escolher_alvo() -> Node3D:
	if _vale(_alvo) and _alvo is Lobo:
		return _alvo
	var lobos := Alvos.perto(jogador.get_parent(), jogador.global_position, ALCANCE_DA_CACA)
	if not lobos.is_empty():
		return lobos[indice % lobos.size()]
	# sem inimigo por perto, treina nos alvos da vila
	var melhor: Node3D
	var menor := 12.0
	for alvo: Alvo in get_tree().get_nodes_in_group("treino"):
		var d := alvo.global_position.distance_to(jogador.global_position)
		if d < menor:
			menor = d
			melhor = alvo
	return melhor


func _physics_process(delta: float) -> void:
	_vida -= delta
	if _vida <= 0.0 or not is_instance_valid(jogador) or jogador.morto:
		sumir()
		return
	if global_position.distance_to(jogador.global_position) > ALCANCE_DA_CACA + 6.0:
		global_position = _meu_lugar()
		_fumaca()
	_alvo = _escolher_alvo()
	var perto := 0.4
	var destino := _meu_lugar()
	var ate_o_alvo := Vector3.ZERO
	if _alvo:
		perto = DISTANCIA_DE_GOLPE + ((_alvo as Lobo)._escala * 0.35 if _alvo is Lobo else 0.2)
		# cada um cerca por um lado, pra não virarem um bolo no mesmo lugar
		var lado := TAU * indice / total + jogador._yaw
		destino = _alvo.global_position + Vector3(cos(lado), 0, sin(lado)) * perto * 0.9
		ate_o_alvo = _alvo.global_position - global_position
		ate_o_alvo.y = 0.0
	var plano := destino - global_position
	plano.y = 0.0
	var andando := plano.length() > 0.4 and _ate_o_impacto < 0.0
	var rumo := plano.normalized()
	velocity.x = rumo.x * VELOCIDADE if andando else 0.0
	velocity.z = rumo.z * VELOCIDADE if andando else 0.0
	velocity.y = 0.0 if is_on_floor() else velocity.y - Jogador.GRAVIDADE * delta
	move_and_slide()
	# correndo olha pra onde vai; parado, pro inimigo
	var olhar := rumo if andando or not _alvo else ate_o_alvo.normalized()
	if olhar.length() > 0.5:
		_boneco.rotation.y = lerp_angle(_boneco.rotation.y, atan2(-olhar.x, -olhar.z), minf(1.0, 16.0 * delta))

	_espera -= delta
	if _ate_o_impacto >= 0.0:
		_ate_o_impacto -= delta
		if _ate_o_impacto < 0.0:
			_acertar(perto)
	elif _alvo and not andando and _espera <= 0.0 and ate_o_alvo.length() <= perto + 0.35:
		_golpe = (_golpe + 1) % GOLPES.size()
		_boneco.golpear(GOLPES[_golpe], Color("#c28cf0"))
		_ate_o_impacto = Golpes.DADOS[GOLPES[_golpe]]["impacto"]
		_espera = 0.85
	_boneco.em_combate = _alvo != null
	_boneco.atualizar(delta, "correr" if andando else "parado", Vector2(0, VELOCIDADE if andando else 0.0), false, false)


func _acertar(perto: float) -> void:
	if not _vale(_alvo) or global_position.distance_to(_alvo.global_position) > perto + 1.0:
		return
	var tesoura: bool = GOLPES[_golpe] == "tesoura"
	var dano := DANO * (1.7 if tesoura else 1.0) * jogador.multiplicador_dano()
	if _alvo is Lobo:
		# só o golpe em X dá tranco, senão o bicho nunca reage
		(_alvo as Lobo).dano_area(dano, Color("#d9b0ff"), tesoura)
	elif _alvo is Alvo:
		var de_frente := global_position - _alvo.global_position
		de_frente.y = 0.0
		(_alvo as Alvo).receber_flecha(dano, _alvo.global_position + Vector3.UP * 1.3 + de_frente.normalized() * 0.2)
	_boneco.parar(0.05)

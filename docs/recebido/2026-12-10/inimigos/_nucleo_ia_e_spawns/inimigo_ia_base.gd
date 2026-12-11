extends CharacterBody3D
class_name InimigoIABase

# Nucleo unico de IA para todos os inimigos do RPG Medieval (Godot 4.7.2).
# Corrige movimentacao em linha reta: usa flanqueio, distancia por papel, giro suave
# e escolha tatica de habilidade com telegrafia (aviso antes do impacto).
# Camadas conforme AGENTS.md: 1 = mundo, 4 = inimigos, 8 = jogador.

enum PapelCombate { CORPO_AGIL, TANQUE_PESADO, DISTANCIA_MAGICO, CHEFE_ELITE }
enum EstadoIA { PATRULHA, PERSEGUIR, POSICIONAR, PREPARAR_GOLPE, EXECUTAR_GOLPE, RECUAR }

@export var nome_inimigo: String = "Inimigo"
@export var regiao_origem: String = "floresta_central"
@export var papel: PapelCombate = PapelCombate.CORPO_AGIL
@export var usa_magia: bool = false

@export_group("Atributos Base")
@export var nivel: int = 3
@export var vida_maxima: float = 50.0
@export var dano_base: float = 8.0
@export var velocidade_movimento: float = 5.0
@export var multiplicador_cooldown: float = 1.0
@export var chance_critico: float = 0.05
@export var multiplicador_critico: float = 1.5
@export var nivel_inteligencia_tatica: int = 1 # 1 = padrao, 2 = tatico, 3 = mestre estrategista (divindade)

@export_group("Distancias")
@export var raio_deteccao: float = 22.0
@export var distancia_ideal_min: float = 1.8
@export var distancia_ideal_max: float = 3.2

var vida_atual: float
var estado_atual: EstadoIA = EstadoIA.PATRULHA
var alvo_atual: Node3D = null
var lado_flanqueio: float = 1.0
var timer_estado: float = 0.0
var cooldowns: Dictionary = {}
var habilidades_config: Array[Dictionary] = []

# Dados da bencao ou maldicao divina (preenchidos pelo SistemaBencaoDivina)
var estado_divino: String = "normal" # "normal", "abencoado", "amaldicoado"
var divindade_id: String = ""

func _ready() -> void:
	collision_layer = 4
	collision_mask = 1 | 4 | 8
	vida_atual = vida_maxima
	lado_flanqueio = -1.0 if randf() < 0.5 else 1.0
	_configurar_habilidades()

func _configurar_habilidades() -> void:
	# Sobrescrito em cada pasta de inimigo/variacao
	pass

func _physics_process(delta: float) -> void:
	_atualizar_cooldowns(delta)
	if not is_on_floor():
		velocity.y -= 18.0 * delta

	if alvo_atual == null or not is_instance_valid(alvo_atual):
		alvo_atual = _buscar_jogador_mais_proximo()
		if alvo_atual == null:
			velocity.x = move_toward(velocity.x, 0.0, 10.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 10.0 * delta)
			move_and_slide()
			return

	var dist := global_position.distance_to(alvo_atual.global_position)
	if dist > raio_deteccao * 1.4:
		alvo_atual = null
		estado_atual = EstadoIA.PATRULHA
		return

	_girar_suavemente_para(alvo_atual.global_position, delta)

	match estado_atual:
		EstadoIA.PATRULHA, EstadoIA.PERSEGUIR:
			_processar_aproximacao_tatica(dist, delta)
			var hab := _escolher_melhor_habilidade(dist)
			if not hab.is_empty():
				_iniciar_preparacao_habilidade(hab)
		EstadoIA.POSICIONAR:
			_processar_flanqueio_ou_recuo(dist, delta)
			timer_estado -= delta
			if timer_estado <= 0.0:
				estado_atual = EstadoIA.PERSEGUIR
		EstadoIA.PREPARAR_GOLPE:
			velocity.x = move_toward(velocity.x, 0.0, 14.0 * delta)
			velocity.z = move_toward(velocity.z, 0.0, 14.0 * delta)
			timer_estado -= delta
			if timer_estado <= 0.0:
				estado_atual = EstadoIA.EXECUTAR_GOLPE
		EstadoIA.EXECUTAR_GOLPE:
			_executar_habilidade_ativa()
			estado_atual = EstadoIA.POSICIONAR
			timer_estado = 0.75 if nivel_inteligencia_tatica >= 2 else 0.45
		EstadoIA.RECUAR:
			var dir_fuga := (global_position - alvo_atual.global_position).normalized()
			velocity.x = dir_fuga.x * velocidade_movimento * 1.1
			velocity.z = dir_fuga.z * velocidade_movimento * 1.1
			timer_estado -= delta
			if timer_estado <= 0.0:
				estado_atual = EstadoIA.PERSEGUIR

	move_and_slide()

func _processar_aproximacao_tatica(dist: float, delta: float) -> void:
	var dir_alvo := (alvo_atual.global_position - global_position)
	dir_alvo.y = 0.0
	dir_alvo = dir_alvo.normalized()
	var tangente := Vector3(-dir_alvo.z, 0.0, dir_alvo.x) * lado_flanqueio

	var direcao_final := Vector3.ZERO
	if dist > distancia_ideal_max:
		# Aproxima com angulo diagonal em vez de linha reta previsivel
		var peso_flanco := 0.35 if papel == PapelCombate.CORPO_AGIL else 0.15
		if nivel_inteligencia_tatica >= 2:
			peso_flanco += 0.20
		direcao_final = (dir_alvo + tangente * peso_flanco).normalized()
	elif dist < distancia_ideal_min and papel == PapelCombate.DISTANCIA_MAGICO:
		direcao_final = (-dir_alvo + tangente * 0.4).normalized()
	else:
		direcao_final = tangente * 0.7

	velocity.x = move_toward(velocity.x, direcao_final.x * velocidade_movimento, 12.0 * delta)
	velocity.z = move_toward(velocity.z, direcao_final.z * velocidade_movimento, 12.0 * delta)

func _processar_flanqueio_ou_recuo(dist: float, delta: float) -> void:
	var dir_alvo := (alvo_atual.global_position - global_position)
	dir_alvo.y = 0.0
	dir_alvo = dir_alvo.normalized()
	var tangente := Vector3(-dir_alvo.z, 0.0, dir_alvo.x) * lado_flanqueio
	var recuo := -dir_alvo if (dist < 2.2 and papel != PapelCombate.TANQUE_PESADO) else Vector3.ZERO
	var mov := (tangente + recuo).normalized()
	velocity.x = move_toward(velocity.x, mov.x * velocidade_movimento * 0.85, 10.0 * delta)
	velocity.z = move_toward(velocity.z, mov.z * velocidade_movimento * 0.85, 10.0 * delta)

func _escolher_melhor_habilidade(dist: float) -> Dictionary:
	var candidatas: Array[Dictionary] = []
	for h in habilidades_config:
		var id: String = h.get("id", "")
		if cooldowns.get(id, 0.0) > 0.0:
			continue
		if nivel < h.get("nivel_minimo", 1):
			continue
		var min_d: float = h.get("alcance_min", 0.0)
		var max_d: float = h.get("alcance_max", 4.0)
		if dist < min_d or dist > max_d:
			continue
		if h.get("requer_vida_baixa", false) and (vida_atual / vida_maxima) > 0.55:
			continue
		candidatas.append(h)

	if candidatas.is_empty():
		return {}

	# IA inteligente prioriza habilidades de maior peso tatico em vez de sortear cegamente
	candidatas.sort_custom(func(a, b): return a.get("prioridade", 1) > b.get("prioridade", 1))
	if nivel_inteligencia_tatica >= 2:
		return candidatas[0]
	return candidatas[randi() % candidatas.size()]

var _habilidade_em_uso: Dictionary = {}

func _iniciar_preparacao_habilidade(hab: Dictionary) -> void:
	_habilidade_em_uso = hab
	estado_atual = EstadoIA.PREPARAR_GOLPE
	var tempo_prep: float = hab.get("telegrafia_seg", 0.55)
	if nivel_inteligencia_tatica >= 3:
		tempo_prep *= 0.82 # Bencao de estrategia reduz levemente o tempo de preparo
	timer_estado = tempo_prep

func _executar_habilidade_ativa() -> void:
	if _habilidade_em_uso.is_empty():
		return
	var id: String = _habilidade_em_uso.get("id", "")
	var cd_base: float = _habilidade_em_uso.get("cooldown", 3.0)
	cooldowns[id] = cd_base * multiplicador_cooldown
	if randf() < 0.45:
		lado_flanqueio *= -1.0
	_ao_disparar_habilidade(_habilidade_em_uso)
	_habilidade_em_uso = {}

func _ao_disparar_habilidade(_hab: Dictionary) -> void:
	# Implementado em cada inimigo especifico
	pass

func _atualizar_cooldowns(delta: float) -> void:
	for k in cooldowns.keys():
		if cooldowns[k] > 0.0:
			cooldowns[k] = max(0.0, cooldowns[k] - delta)

func _girar_suavemente_para(ponto: Vector3, delta: float) -> void:
	var dir := ponto - global_position
	dir.y = 0.0
	if dir.length_squared() < 0.001:
		return
	var angulo_alvo := atan2(dir.x, dir.z)
	var vel_giro := 3.2 if papel == PapelCombate.TANQUE_PESADO else 7.5
	rotation.y = lerp_angle(rotation.y, angulo_alvo, vel_giro * delta)

func _buscar_jogador_mais_proximo() -> Node3D:
	var jogadores := get_tree().get_nodes_in_group("jogadores")
	var melhor: Node3D = null
	var menor_dist := raio_deteccao
	for j in jogadores:
		if j is Node3D:
			var d := global_position.distance_to(j.global_position)
			if d < menor_dist:
				menor_dist = d
				melhor = j
	return melhor

class_name CombateArmas
extends RefCounted

const RECARGAS := {"espada": [5.0, 4.0, 8.0], "adaga": [5.0, 4.0, 6.0], "cajado": [7.0, 4.0, 8.0]}
const TECLAS := ["prender", "especial", "veneno", "chuva"]
const CORES := {"espada": Color("#f0af68"), "adaga": Color("#c98de4"), "cajado": Color("#80dbff")}

var jogador: Jogador
var recargas: Array[float] = [0.0, 0.0, 0.0]
var guarda := 0.0
var _ataque := 0.0
var _combo := 0
var _tempo_combo := 0.0


func atualizar(i: Dictionary, delta: float) -> void:
	for n in recargas.size():
		recargas[n] = maxf(0.0, recargas[n] - delta)
	guarda = maxf(0.0, guarda - delta)
	_ataque = maxf(0.0, _ataque - delta)
	_tempo_combo = maxf(0.0, _tempo_combo - delta)
	var id := jogador.arma
	for n in TECLAS.size():
		if not i[TECLAS[n]]:
			continue
		if n == 3:
			if jogador.foco < 1.0:
				continue
			jogador.foco = 0.0
		else:
			if recargas[n] > 0.0:
				continue
			recargas[n] = RECARGAS[id][n]
		_especial(id, n)
		return
	if not i["atirar"] or _ataque > 0.0:
		return
	match id:
		"espada":
			_combo = (_combo + 1) % 3 if _tempo_combo > 0.0 else 0
			_tempo_combo = 1.25
			_ataque = 0.54
			_golpe(2.75, 11.0 + _combo * 3.0, 0.1)
		"adaga":
			_ataque = 0.24
			_golpe(1.95, 7.0, 0.35)
		"cajado":
			_ataque = 0.65
			_magia("raio", 10.0)


func _especial(id: String, n: int) -> void:
	match id:
		"espada":
			match n:
				0: _golpe(3.25, 17.0, -1.0)
				1: _golpe(3.7, 27.0, 0.5, 0.6)
				2:
					guarda = 2.0
					_onda(jogador.global_position, 1.5)
				3: _golpe(5.0, 41.0, -1.0, 1.2)
		"adaga":
			match n:
				0:
					if jogador.enraizado <= 0.0 and jogador.vigor >= jogador.classe.dash_custo:
						jogador._iniciar_dash(Vector3.ZERO)
					_golpe(3.2, 15.0, 0.4)
				1: _golpe(2.5, 10.0, 0.2, 0.65, 2.4)
				2: _golpe(5.75, 13.0, 0.55)
				3: _golpe(4.1, 31.0, -1.0, 0.8, 3.0)
		"cajado":
			match n:
				0: _magia("gelo", 8.0)
				1: _magia("fogo", 22.0)
				2: _golpe(4.2, 12.0, -1.0, 1.2)
				3: _magia("tempestade", 38.0)


func bloquear(dano: float) -> float:
	if guarda <= 0.0:
		return dano
	guarda = 0.0
	_golpe(2.8, 12.0, -1.0)
	return dano * 0.25


func _golpe(alcance: float, dano: float, cone: float, preso := 0.0, veneno := 0.0) -> void:
	var origem := jogador.global_position
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	_onda(origem if cone <= -1.0 else origem + frente * alcance * 0.55, alcance if cone <= -1.0 else alcance * 0.52)
	jogador.visual.rotation.y = jogador._yaw
	jogador.boneco.golpear()
	for alvo: Lobo in AreaAtiva.lobos_perto(jogador.get_parent(), origem, alcance):
		var plano := alvo.global_position - origem
		if absf(plano.y) > 1.7:
			continue
		plano.y = 0.0
		if frente.dot(plano.normalized()) < cone:
			continue
		var consulta := PhysicsRayQueryParameters3D.create(origem + Vector3.UP * 0.65,
			alvo.global_position + Vector3.UP * 0.65, Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
		if not jogador.get_world_3d().direct_space_state.intersect_ray(consulta).is_empty():
			continue
		alvo.dano_area(dano * jogador.multiplicador_dano(), CORES[jogador.arma])
		if preso > 0.0:
			alvo.enredar(preso, false, veneno)
		jogador.foco = minf(1.0, jogador.foco + 0.065)


func _magia(tipo: String, dano: float) -> void:
	jogador.visual.rotation.y = jogador._yaw
	jogador.boneco.golpear()
	var origem := jogador.global_position + Vector3.UP * 1.25
	var vetor := (jogador.ponto_mirado() - origem).limit_length(29.0)
	if vetor.length() < 0.5:
		return
	var raio := 0.75 if tipo == "raio" else 2.7 if tipo != "tempestade" else 5.0
	var q := PhysicsRayQueryParameters3D.create(origem, origem + vetor + vetor.normalized() * 0.38, Acerto.CAMADA | Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	q.collide_with_areas = true
	var batida := jogador.get_world_3d().direct_space_state.intersect_ray(q)
	var alvo_direto: Lobo
	var fim := origem + vetor
	if not batida.is_empty():
		fim = batida.position
		if batida.collider is Acerto and batida.collider.dono is Lobo:
			alvo_direto = batida.collider.dono
	var feixe := MeshInstance3D.new()
	feixe.mesh = MundoBase.cilindro_mesh(0.025, 0.045, origem.distance_to(fim), 6)
	feixe.material_override = MundoBase.cor(CORES["cajado"], true)
	feixe.position = (origem + fim) * 0.5
	feixe.quaternion = Quaternion(Vector3.UP, (fim - origem).normalized())
	jogador.get_parent().add_child(feixe)
	var t := feixe.create_tween()
	t.tween_property(feixe, "transparency", 1.0, 0.19)
	t.tween_callback(feixe.queue_free)
	_onda(Vector3(fim.x, 0.12, fim.z), raio)
	Efeitos.onda(jogador.get_parent(), fim, -vetor.normalized(), CORES["cajado"], raio * 0.8, 0.3)
	var alvos := AreaAtiva.lobos_perto(jogador.get_parent(), fim, raio) if tipo != "raio" else []
	if alvo_direto and not alvos.has(alvo_direto):
		alvos.append(alvo_direto)
	for alvo: Lobo in alvos:
		alvo.dano_area(dano * jogador.multiplicador_dano(), CORES["cajado"])
		if tipo == "gelo":
			alvo.enredar(2.4, true, 0.0)
		jogador.foco = minf(1.0, jogador.foco + 0.06)


func _onda(onde: Vector3, raio: float) -> void:
	Efeitos.onda(jogador.get_parent(), onde + Vector3.UP * 0.12, Vector3.UP, CORES[jogador.arma], raio, 0.32)

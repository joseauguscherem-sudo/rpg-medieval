class_name CombateArmas
extends RefCounted
## Temporização, input e consultas físicas compartilhados. Cada arma define seus golpes.

const RECARGAS := {"espada": [5.0, 4.0, 8.0], "adaga": [6.0, 4.0, 6.0], "cajado": [7.0, 4.0, 8.0]}
const TECLAS := ["prender", "especial", "veneno", "chuva"]
const CORES := {"espada": Color("#f0af68"), "adaga": Color("#c98de4"), "cajado": Color("#80dbff")}

var jogador: Jogador
var recargas: Array[float] = [0.0, 0.0, 0.0]
var guarda := 0.0
var ultima_habilidade := -1
var _tempo_impacto := 0.0
var _impacto: Callable
var _recuperacao := 0.0
var _buffer := -1
var _tempo_buffer := 0.0


func atualizar(i: Dictionary, delta: float) -> void:
	for n in recargas.size():
		recargas[n] = maxf(0.0, recargas[n] - delta)
	_recuperacao = maxf(0.0, _recuperacao - delta)
	guarda = maxf(0.0, guarda - delta)
	jogador.boneco.mostrar_guarda(guarda)
	_tempo_buffer -= delta
	if _tempo_buffer <= 0.0 or jogador.em_menu:
		_buffer = -1
	for n in TECLAS.size():
		if i[TECLAS[n]]:
			_buffer = n
			_tempo_buffer = 0.19
			break
	if _impacto.is_valid():
		_tempo_impacto -= delta
		if _tempo_impacto > 0.0:
			return
		var acao := _impacto
		_impacto = Callable()
		acao.call()
	if jogador.em_menu or (_recuperacao > 0.0 and not cancelar_recuperacao(_buffer)):
		return
	if _buffer >= 0:
		var n := _buffer
		_buffer = -1
		var disponivel := jogador.foco >= 1.0 if n == 3 else recargas[n] <= 0.0
		if disponivel and especial(n):
			if n == 3:
				jogador.foco = 0.0
			else:
				recargas[n] = RECARGAS[jogador.arma][n]
			ultima_habilidade = n
			return
	if i["atirar"]:
		basico()


func cancelar_recuperacao(_habilidade: int) -> bool:
	return false


func basico() -> void:
	pass


func especial(_n: int) -> bool:
	return false


func preparar(estilo: String, atraso: float, duracao: float, efeito: Callable) -> void:
	jogador.visual.rotation.y = jogador._yaw
	jogador.boneco.golpear(estilo)
	_tempo_impacto = atraso
	_impacto = efeito
	_recuperacao = duracao


func cancelar() -> void:
	_impacto = Callable()
	_buffer = -1
	guarda = 0.0
	jogador.boneco.mostrar_guarda(0.0)


func executando() -> bool:
	return _impacto.is_valid() or _recuperacao > 0.0


func concluir_investida() -> void:
	pass


func bloquear(dano: float) -> float:
	return dano


func alvos_perto(alcance: float, cone: float) -> Array[Lobo]:
	var origem := jogador.global_position
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var alvos: Array[Lobo] = []
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), origem, alcance):
		var plano := alvo.global_position - origem
		if absf(plano.y) > 1.6:
			continue
		plano.y = 0.0
		if frente.dot(plano.normalized()) >= cone and linha_livre(origem, alvo.global_position):
			alvos.append(alvo)
	return alvos


func linha_livre(de: Vector3, ate: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(de + Vector3.UP * 0.75, ate + Vector3.UP * 0.75,
		Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	return jogador.get_world_3d().direct_space_state.intersect_ray(q).is_empty()

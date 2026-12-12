class_name CombateArmas
extends RefCounted
## Temporização, input e consultas físicas compartilhados. Cada arma define seus golpes.
## Os tempos de cada golpe vêm de golpes.gd, os mesmos que o boneco usa pra animar.

const RECARGAS := {"espada": [5.0, 4.0, 8.0], "adaga": [6.0, 4.0, 6.0], "cajado": [7.0, 4.0, 8.0]}
const TECLAS := ["prender", "especial", "veneno", "chuva"]
const CORES := {"espada": Color("#f0af68"), "adaga": Color("#c98de4"), "cajado": Color("#80dbff"), "arco": Color("#b8f08a")}

var jogador: Jogador
var recargas: Array[float] = [0.0, 0.0, 0.0]
var guarda := 0.0
var ultima_habilidade := -1
var _tempo_impacto := 0.0
var _impacto: Callable
var _recuperacao := 0.0
var _buffer := -1
var _tempo_buffer := 0.0
var _agenda: Array = []              # [segundos que faltam, Callable]


## As recargas andam sempre, mesmo no meio de um dash.
func passar_tempo(delta: float) -> void:
	for n in recargas.size():
		recargas[n] = maxf(0.0, recargas[n] - delta)
	var vencidos: Array = []
	for item: Array in _agenda:
		item[0] -= delta
		if item[0] <= 0.0:
			vencidos.append(item)
	for item: Array in vencidos:
		if _agenda.has(item):
			_agenda.erase(item)
			item[1].call()


## Faz uma ação daqui a pouco (golpes em sequência, disparos em série).
func agendar(segundos: float, acao: Callable) -> void:
	_agenda.append([segundos, acao])


# ------------------------------------------------ o que cada subclasse pode mudar

func cor() -> Color:
	return CORES[jogador.arma]


## Shift próprio. Devolve false quando a arma usa a mobilidade comum.
func mobilidade(_dir: Vector3) -> bool:
	return false


## Recarga do Shift próprio (-1 = a da classe).
func recarga_do_shift() -> float:
	return -1.0


func velocidade_mult() -> float:
	return 1.0


func pode_correr() -> bool:
	return true


## Zoom no botão direito (0 = nenhum).
func zoom() -> float:
	return 0.0


## Retículo próprio; false usa o da arma.
func desenhar_mira(_mira: Control, _centro: Vector2) -> bool:
	return false


## Defesas: recebe o dano e quem bateu, devolve o que passa.
func proteger(dano: float, _quem: Node3D) -> float:
	return dano


## Quem trocou de arma ou caiu: desliga o que ficou ligado.
func encerrar() -> void:
	_agenda.clear()


# ------------------------------------------------ ajudas

## O inimigo travado, ou o que está no meio da tela.
func alvo_mirado(alcance: float) -> Lobo:
	var alvo := jogador.alvo_em_foco()
	if alvo == null or jogador.global_position.distance_to(alvo.global_position) > alcance:
		alvo = jogador.buscar_alvo(alcance)
	return alvo


## Ponto do chão na mira, até o alcance.
func ponto_no_chao(alcance: float) -> Vector3:
	var plano := jogador.ponto_mirado() - jogador.global_position
	plano.y = 0.0
	var onde := jogador.global_position + plano.limit_length(alcance)
	onde.y = Relevo.altura(onde.x, onde.z)
	return onde


func frente() -> Vector3:
	return Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)


## Dano que veio de golpe do jogador e enche um pouco a ult.
func golpear_alvo(alvo: Lobo, base: float, tinta: Color, pausa := 0.0, carga_da_ult := 0.04) -> void:
	acertar(alvo, base, tinta, pausa)
	jogador.foco = minf(1.0, jogador.foco + carga_da_ult)


func atualizar(i: Dictionary, delta: float) -> void:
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
				recargas[n] = recarga_total(n)
			ultima_habilidade = n
			return
	if i["atirar"]:
		basico()


func recarga_total(n: int) -> float:
	return recargas_base()[n] * (1.0 - jogador.bonus("recarga"))


func recargas_base() -> Array:
	return RECARGAS[jogador.arma]


func cancelar_recuperacao(_habilidade: int) -> bool:
	return false


func basico() -> void:
	pass


func especial(_n: int) -> bool:
	return false


func preparar(estilo: String, efeito: Callable, cor := Color.TRANSPARENT) -> void:
	jogador.visual.rotation.y = jogador._yaw
	jogador.boneco.golpear(estilo, cor)
	var dados: Dictionary = Golpes.DADOS[estilo]
	_tempo_impacto = dados["impacto"]
	_impacto = efeito
	_recuperacao = dados["trava"]


func cancelar() -> void:
	_agenda.clear()
	_impacto = Callable()
	_buffer = -1
	_recuperacao = 0.0
	guarda = 0.0
	jogador.boneco.mostrar_guarda(0.0)
	jogador.boneco.cancelar_golpe()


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
	alcance *= jogador.alcance_mult()          # peça de classe divina ou amaldiçoada: o golpe alcança mais longe
	for alvo: Lobo in Alvos.perto(jogador.get_parent(), origem, alcance):
		var plano := alvo.global_position - origem
		if absf(plano.y) > (8.0 if jogador.nuvem != null else 1.6):      # da nuvem alcança o chão
			continue
		plano.y = 0.0
		# bicho grande conta mesmo com o centro um pouco fora do cone
		var folga := 0.35 if plano.length() < 1.6 else 0.0
		if frente.dot(plano.normalized()) >= cone - folga and linha_livre(origem, alvo.global_position):
			alvos.append(alvo)
	return alvos


## Dano num inimigo: força, nível da arma, itens, crítico, tranco e a pausa que dá peso.
func acertar(alvo: Lobo, base: float, cor: Color, pausa := 0.05) -> void:
	var dano := base * jogador.multiplicador_dano()
	if jogador.foi_critico():
		dano *= 1.6
		Efeitos.numero(jogador.get_parent(), alvo.global_position + Vector3.UP * 1.9, "CRÍTICO", Color("#f7d491"))
	alvo.dano_area(dano, cor, true)
	if pausa > 0.0:
		jogador.boneco.parar(pausa)


## Os alvos de treino da vila também apanham.
func ferir_treino(centro: Vector3, alcance: float, cone: float, base: float) -> int:
	var frente := Vector3.FORWARD.rotated(Vector3.UP, jogador._yaw)
	var quantos := 0
	alcance *= jogador.alcance_mult()
	for alvo: Alvo in jogador.get_tree().get_nodes_in_group("treino"):
		var plano := alvo.global_position - centro
		plano.y = 0.0
		if plano.length() > alcance or (cone > -1.0 and frente.dot(plano.normalized()) < cone - 0.35):
			continue
		var de_frente := (jogador.global_position - alvo.global_position)
		de_frente.y = 0.0
		alvo.receber_flecha(base * jogador.multiplicador_dano(), alvo.global_position + Vector3.UP * 1.3 + de_frente.normalized() * 0.2)
		quantos += 1
	if quantos > 0:
		Som.no_mundo(jogador.get_parent(), "acerto", centro + Vector3.UP, 0.0)
		jogador.boneco.parar(0.05)
	return quantos


func linha_livre(de: Vector3, ate: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(de + Vector3.UP * 0.75, ate + Vector3.UP * 0.75,
		Jogador.CAMADA_MUNDO | Jogador.CAMADA_VEGETACAO)
	return jogador.get_world_3d().direct_space_state.intersect_ray(q).is_empty()

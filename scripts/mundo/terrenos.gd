class_name Terrenos
extends CanvasLayer
## Os três terrenos perto da vila (Relevo.TERRENOS) podem ser comprados com a Guilda de Oakhaven (Iara).
## Terreno comprado ganha casa, fogueira de descanso e arca; segurando E na fogueira o personagem descansa
## (cura tudo) e passa a voltar ali quando cai. Cada terreno também aumenta a mochila.

const ALCANCE := 3.2
const TEMPO_DE_DESCANSO := 1.4              # segundos segurando E
const MOCHILA_POR_TERRENO := 12

## Na ordem de Relevo.TERRENOS.
const LOTES := [
	{"id": "campos", "nome": "Sítio dos Campos", "preco": 400, "nivel": 4,
		"texto": "Terreno plano ao sul, entre as plantações. Casa pequena e fogueira."},
	{"id": "vale", "nome": "Quinta do Vale", "preco": 800, "nivel": 9,
		"texto": "Terreno a oeste, no vale entre a vila e Ironford. Casa de dois andares."},
	{"id": "brejo", "nome": "Chácara do Brejo", "preco": 1400, "nivel": 14,
		"texto": "Terreno ao lado do brejo. A maior casa, de pedra."},
]

var jogador: Jogador
var _perto := -1
var _segurou := 0.0
var _ate_soltar := false
var _chamada: VBoxContainer
var _convite: Label
var _barra: ProgressBar


static func indice_de(id: String) -> int:
	for i in LOTES.size():
		if LOTES[i]["id"] == id:
			return i
	return -1


static func centro_de(i: int) -> Vector3:
	return Relevo.no_chao(Relevo.TERRENOS[i].x, Relevo.TERRENOS[i].y, 0.0)


## Onde fica a fogueira (e onde o personagem volta depois de cair).
static func descanso_de(i: int) -> Vector3:
	var m := centro_de(i)
	return Vector3(m.x + 5.0, Relevo.altura(m.x + 5.0, m.z + 6.0), m.z + 6.0)


static func impedimento(j: Jogador, id: String) -> String:
	var l: Dictionary = LOTES[indice_de(id)]
	if j.terrenos.get(id, false):
		return "Esse terreno já é teu."
	if j.nivel < l["nivel"]:
		return "A Guilda só vende esse terreno a partir do nível %d." % l["nivel"]
	if j.moedas < l["preco"]:
		return "Faltam %d moedas." % (l["preco"] - j.moedas)
	return ""


static func comprar(j: Jogador, id: String) -> String:
	var motivo := impedimento(j, id)
	if not motivo.is_empty():
		return motivo
	j.moedas -= LOTES[indice_de(id)]["preco"]
	j.terrenos[id] = true
	if j.casa_ativa.is_empty():
		j.casa_ativa = id
	j.avisar.emit("%s é teu! Procura a fogueira pra descansar." % LOTES[indice_de(id)]["nome"], Color("#8fe08f"))
	Progresso.salvar(j)
	j.get_tree().call_group("lotes", "reconstruir")
	return ""


## A mochila cresce com os terrenos.
static func mochila_extra(j: Jogador) -> int:
	return j.terrenos.size() * MOCHILA_POR_TERRENO


func _ready() -> void:
	layer = 5
	add_to_group("npcs")
	var centro := CenterContainer.new()
	add_child(centro)
	centro.set_anchors_and_offsets_preset(Control.PRESET_CENTER_BOTTOM)
	centro.position.y -= 160
	centro.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_chamada = VBoxContainer.new()
	_chamada.mouse_filter = Control.MOUSE_FILTER_IGNORE
	centro.add_child(_chamada)
	_convite = Estilo.rotulo(18)
	_convite.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_chamada.add_child(_convite)
	_barra = ProgressBar.new()
	_barra.show_percentage = false
	_barra.max_value = TEMPO_DE_DESCANSO
	_barra.custom_minimum_size = Vector2(260, 5)
	_chamada.add_child(_barra)
	_chamada.hide()


func bloqueia_habilidade_e() -> bool:
	return _perto >= 0 and not jogador.em_menu and not jogador.morto


func _process(delta: float) -> void:
	if jogador == null or not jogador.is_inside_tree():
		return
	_perto = -1
	for i in LOTES.size():
		if jogador.terrenos.get(LOTES[i]["id"], false) and jogador.global_position.distance_to(descanso_de(i)) < ALCANCE:
			_perto = i
	var e := Input.is_action_pressed("hab_e")
	if not e:
		_ate_soltar = false
	var pode := _perto >= 0 and not jogador.em_menu and not jogador.morto
	_chamada.visible = pode
	if pode:
		_convite.text = "Segura  E  ·  Descansar na fogueira" + ("" if jogador.casa_ativa == LOTES[_perto]["id"] else "  (e voltar aqui quando cair)")
	if not pode or not e or _ate_soltar:
		_segurou = 0.0
	else:
		_segurou += delta
		if _segurou >= TEMPO_DE_DESCANSO:
			_ate_soltar = true
			_segurou = 0.0
			descansar(_perto)
	_barra.value = _segurou
	_barra.visible = _segurou > 0.0


func descansar(i: int) -> void:
	jogador.vida = jogador.vida_max
	jogador.vigor = jogador.vigor_max
	jogador.casa_ativa = LOTES[i]["id"]
	Efeitos.onda(jogador.get_parent(), descanso_de(i) + Vector3.UP * 0.2, Vector3.UP, Color("#ffcf7a"), 3.0, 0.7)
	Efeitos.explosao(jogador.get_parent(), jogador.global_position + Vector3.UP, Color("#ffcf7a"), 24, 2.4, false)
	jogador.avisar.emit("Descansou. Vida e fôlego cheios; tu volta aqui quando cair.", Color("#ffe0a0"))
	Progresso.salvar(jogador)

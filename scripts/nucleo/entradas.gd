class_name Entradas
## Registra as teclas do jogo (assim ficam num lugar só).

static func configurar() -> void:
	_tecla("frente", [KEY_W, KEY_UP])
	_tecla("tras", [KEY_S, KEY_DOWN])
	_tecla("esquerda", [KEY_A, KEY_LEFT])
	_tecla("direita", [KEY_D, KEY_RIGHT])
	_tecla("pular", [KEY_SPACE])
	_tecla("dash", [KEY_SHIFT])        # mobilidade da arma
	_tecla("esquivar", [KEY_ALT])
	_tecla("hab_q", [KEY_Q])
	_tecla("hab_e", [KEY_E])
	_tecla("hab_r", [KEY_R])
	_tecla("hab_f", [KEY_F])
	_tecla("mapa", [KEY_M])
	_tecla("poder_1", [KEY_Z])         # habilidade do anel
	_tecla("poder_2", [KEY_X])         # habilidade do acessório
	_tecla("poder_3", [KEY_V])         # habilidade da capa
	_tecla("pocao_1", [KEY_1])
	_tecla("pocao_2", [KEY_2])
	_tecla("pocao_3", [KEY_3])
	_tecla("pocao_4", [KEY_4])
	_tecla("ficha", [KEY_TAB])
	_tecla("agachar", [KEY_C])
	_tecla("correr", [KEY_CTRL])
	_mouse("atacar", MOUSE_BUTTON_LEFT)
	_mouse("mirar", MOUSE_BUTTON_RIGHT)


static func _tecla(nome: String, teclas: Array) -> void:
	if not InputMap.has_action(nome):
		InputMap.add_action(nome)
	for t in teclas:
		var ev := InputEventKey.new()
		ev.physical_keycode = t
		InputMap.action_add_event(nome, ev)


static func _mouse(nome: String, botao: MouseButton) -> void:
	if not InputMap.has_action(nome):
		InputMap.add_action(nome)
	var ev := InputEventMouseButton.new()
	ev.button_index = botao
	InputMap.action_add_event(nome, ev)


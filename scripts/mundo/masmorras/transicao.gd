class_name Transicao
## Tela escura entre dois lugares: escurece, troca o personagem de lugar, clareia.
## O personagem fica parado e sem tomar dano enquanto a tela está escura.

const IDA := 0.35
const VOLTA := 0.5

static var em_andamento := false


## Leva o jogador pra "destino" (mundo) virado pra "giro" (yaw em radianos). "ao_chegar" roda logo depois da troca.
static func ir(jogador: Jogador, destino: Vector3, giro: float, ao_chegar := Callable()) -> void:
	if em_andamento or not is_instance_valid(jogador) or not jogador.is_inside_tree():
		return
	em_andamento = true
	var camada := CanvasLayer.new()
	camada.layer = 100
	var preto := ColorRect.new()
	preto.color = Color(0, 0, 0, 0)
	preto.set_anchors_preset(Control.PRESET_FULL_RECT)
	preto.mouse_filter = Control.MOUSE_FILTER_IGNORE
	camada.add_child(preto)
	jogador.get_tree().root.add_child(camada)
	var t := camada.create_tween()
	t.tween_property(preto, "color:a", 1.0, IDA)
	t.tween_callback(func() -> void:
		if is_instance_valid(jogador):
			jogador.velocity = Vector3.ZERO
			jogador.global_position = destino
			jogador.definir_angulo(rad_to_deg(giro), 0.0)
		if ao_chegar.is_valid():
			ao_chegar.call())
	t.tween_property(preto, "color:a", 0.0, VOLTA)
	t.tween_callback(func() -> void:
		em_andamento = false
		camada.queue_free())


## Troca de lugar sem tela escura (testes e fotos).
static func ir_ja(jogador: Jogador, destino: Vector3, giro: float) -> void:
	jogador.velocity = Vector3.ZERO
	jogador.global_position = destino
	jogador.definir_angulo(rad_to_deg(giro), 0.0)

class_name Mira
extends Control
## Retículo no centro. Mirando fica maior; carregando o E, um alvo cresce em volta,
## como se a visão do arqueiro fosse abrindo.

var jogador: Jogador


func _process(_delta: float) -> void:
	queue_redraw()


func _draw() -> void:
	if jogador.sem_arma or jogador.em_menu:
		return
	var c := jogador.centro_da_mira(size) if jogador.arma == "arco" else size / 2.0     # no arco, de lado, a mira vai onde a flecha cai
	if jogador.combate_arma.desenhar_mira(self, c):
		return
	if jogador.arma != "arco":
		_mira_da_arma(c)
		return
	var ativa := jogador.mirando or jogador.atirando or jogador.carregando
	var cor := Color(1, 1, 1, 0.95 if ativa else 0.55)
	var raio := 19.0 if jogador.mirando else 11.0
	draw_arc(c, raio, 0, TAU, 40, cor, 2.0, true)
	draw_circle(c, 2.0, cor)           # é exatamente aí que a flecha acerta
	if jogador.mirando:
		for d in [Vector2.UP, Vector2.DOWN, Vector2.LEFT, Vector2.RIGHT]:
			draw_line(c + d * (raio - 3.0), c + d * (raio + 8.0), cor, 2.0, true)
	if not jogador.carregando:
		return

	var f: float = jogador.carga
	var tinta := Efeitos.cor_da_carga(f)
	var pulso := 1.0 + (sin(Time.get_ticks_msec() * 0.012) * 0.05 if f >= 1.0 else 0.0)
	var grande := (26.0 + 62.0 * f) * pulso
	var giro := Time.get_ticks_msec() * 0.0012
	draw_arc(c, grande, 0, TAU, 64, Color(tinta, 0.85), 2.5, true)
	draw_arc(c, grande * 0.62, 0, TAU, 48, Color(tinta, 0.45), 1.5, true)
	for i in 4:
		var a := giro + TAU * i / 4.0
		var d := Vector2(cos(a), sin(a))
		draw_line(c + d * (grande - 7.0), c + d * (grande + 11.0), tinta, 3.0, true)
		draw_arc(c, grande + 15.0, a + 0.35, a + 1.2, 12, Color(tinta, 0.55), 2.0, true)
	if f >= 1.0:
		draw_arc(c, grande * 0.82, 0, TAU, 64, Color(tinta, 0.9), 3.0, true)


func _mira_da_arma(c: Vector2) -> void:
	var alvo := jogador.alvo_em_foco()
	var cam := jogador.camera
	if alvo != null:
		var ponto := alvo.global_position + Vector3.UP * (alvo._escala * 0.76)
		if not cam.is_position_behind(ponto):
			var p := c + cam.unproject_position(ponto) - get_viewport_rect().size * 0.5
			draw_circle(p, 2.6, Color("#fff0bd"))
			for lado in [-1, 1]:
				var a := p + Vector2(lado * 13.0, -6.0)
				var b := p + Vector2(lado * 19.0, 0.0)
				var d := p + Vector2(lado * 13.0, 6.0)
				draw_polyline(PackedVector2Array([a, b, d]), Color("#f6cc77"), 2.0, true)
			return
	match jogador.arma:
		"espada":
			# Indicador estreito de direção. O indicador dourado acima identifica o alvo travado.
			draw_polyline(PackedVector2Array([c + Vector2(-7, 5), c + Vector2(0, -4), c + Vector2(7, 5)]),
				Color(0.98, 0.86, 0.68, 0.66), 1.7, true)
		"adaga":
			var roxo := Color("#ddb4ff")
			if is_instance_valid(jogador.mira_sombra):
				roxo = Color("#efb9fa") if jogador.mira_sombra.destino != null else Color("#ed888a")
				draw_arc(c, 13, PI * 0.15, PI * 0.85, 18, roxo, 1.8, true)
				draw_arc(c, 13, PI * 1.15, PI * 1.85, 18, roxo, 1.8, true)
			draw_polyline(PackedVector2Array([c + Vector2(0, -5), c + Vector2(5, 0), c + Vector2(0, 5), c + Vector2(-5, 0), c + Vector2(0, -5)]), roxo, 1.5, true)
		"cajado":
			var azul := Color(0.67, 0.94, 1.0, 0.82)
			draw_circle(c, 1.8, azul)
			for n in 3:
				var d := Vector2.UP.rotated(n * TAU / 3.0)
				draw_line(c + d * 7.0, c + d * 12.0, azul, 1.7, true)

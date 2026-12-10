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
	var c := size / 2.0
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


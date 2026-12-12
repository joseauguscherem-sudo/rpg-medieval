class_name MontanhaDeFogo
extends RegiaoBase
## A cratera do dragão de fogo: a garganta de entrada com portal e braseiros, colunas de
## basalto, o templo caído, ossadas, brasas no ar e a coluna de fumaça que se vê da vila.


func montar() -> void:
	var m := centro()
	var basalto := pedra_tingida(Color(0.2, 0.15, 0.14))
	var templo := pedra_tingida(Color(0.42, 0.3, 0.26))
	_portal(Relevo.no_chao(44.0, -458.0, 0.0), basalto)
	# colunas de basalto em volta da arena
	for i in 150:
		var a := _rng.randf() * TAU
		var r := _rng.randf_range(47.0, 56.0)
		var p := em(m, cos(a) * r, sin(a) * r)
		if p.z > m.z + 36.0 and absf(p.x - m.x) < 15.0:
			continue
		var alto := _rng.randf_range(1.6, 9.0)
		var raio := _rng.randf_range(0.7, 1.5)
		peca(cilindro_mesh(raio, raio * 1.1, alto, 6), p + Vector3(0, alto / 2.0 - 0.4, 0), basalto, 260.0)
		if r < 52.0:
			solido(forma_cilindro(raio, alto), p + Vector3(0, alto / 2.0, 0))
	# templo antigo ao norte, afundado na lava
	for i in 6:
		for s in [-1.0, 1.0]:
			coluna(em(m, s * 13.0, -14.0 - i * 4.4, -0.2), 8.0, templo, _rng.randf() < 0.5)
	for i in 5:
		caixa(Vector3(_rng.randf_range(3, 8), 0.8, 1.2), em(m, _rng.randf_range(-12, 12), _rng.randf_range(-36, -20), 0.4), templo,
			Vector3(_rng.randf_range(-0.1, 0.1), _rng.randf() * TAU, _rng.randf_range(-0.25, 0.25)))
	for p in [Vector2(-26, 14), Vector2(28, 8), Vector2(-30, -18), Vector2(24, -34)]:
		_ossada(em(m, p.x, p.y), _rng.randf() * TAU)
	# brasas no ar, brilho e a coluna de fumaça
	var brasas := Efeitos.particulas(Color("#ff7a20"), 160, 48.0, 0.6, 0.09)
	brasas.gravity = Vector3(0.4, 1.1, 0.2)
	brasas.lifetime = 5.0
	brasas.preprocess = 5.0
	brasas.position = m + Vector3(0, 3.0, 0)
	brasas.visibility_range_end = 200.0
	add_child(brasas)
	fumaca(m + Vector3(6, 46.0, -24), Color(0.17, 0.12, 0.12, 0.6), 11.0, 4.2, 15.0, 1600.0, 60)
	fumaca(m + Vector3(-30, 52.0, 20), Color(0.22, 0.16, 0.15, 0.45), 8.0, 3.2, 12.0, 1600.0, 36)
	luz(m + Vector3(0, 14.0, -16), Color(1.0, 0.45, 0.15), 2.5, 60.0)
	placa(Relevo.no_chao(24.0, -318.0, 0.0), "Montanha do Dragão de Fogo")


## Dois obeliscos e braseiros na boca da garganta.
func _portal(p: Vector3, pedra: Material) -> void:
	for s in [-1.0, 1.0]:
		var pe := Relevo.no_chao(p.x + s * 6.0, p.z, 0.0)
		pe.y = p.y
		cilindro(0.9, 1.7, 13.0, pe + Vector3(0, 6.5, 0), pedra, true, 6, 500.0)
		peca(cilindro_mesh(0.0, 0.9, 2.2, 6), pe + Vector3(0, 14.1, 0), pedra, 500.0)
		peca(caixa_mesh(Vector3(0.25, 5.0, 0.25)), pe + Vector3(-s * 1.25, 5.5, 0), brilhante(Color("#ff6a14"), 2.4), 400.0, false)
		fogueira(pe + Vector3(-s * 2.2, 0, 2.5), 1.6, Color("#ff5a10"))
	caixa(Vector3(14.5, 1.0, 1.4), p + Vector3(0, 12.0, 0), pedra, Vector3.ZERO, false, 500.0)


func _ossada(p: Vector3, giro: float) -> void:
	var osso := cor(Color("#b9a890"))
	var base := Basis(Vector3.UP, giro)
	for i in 5:
		for s in [-1.0, 1.0]:
			var costela := peca(cilindro_mesh(0.04, 0.2, 3.0 - absf(i - 2) * 0.35, 5), p + base * Vector3(s * 0.9, 1.1, i * 1.0), osso, 160.0)
			costela.basis = base * Basis(Vector3.BACK, s * 0.65)
	var cranio := SphereMesh.new()
	cranio.radius = 0.7
	cranio.height = 1.1
	peca(cranio, p + base * Vector3(0, 0.5, -1.6), osso, 160.0)

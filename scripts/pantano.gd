class_name Pantano
extends MundoBase

const RESERVA := Rect2(18, -168, 39, 36)
const TRILHA := [Vector2(-2, -124), Vector2(9, -129), Vector2(20, -141), Vector2(34, -144)]
const CENTRO := Vector3(40, 0, -152)

func _ready() -> void:
	var lama := textura("terra", 4.0, Color("#72836c"))
	var raiz := cor(Color("#4a4032"))
	var junco := cor(Color("#819151"))
	var agua := cor(Color(0.19, 0.40, 0.35, 0.8)).duplicate() as StandardMaterial3D
	agua.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	agua.roughness = 0.31
	agua.specular_mode = BaseMaterial3D.SPECULAR_SCHLICK_GGX
	for segmento in TRILHA.size() - 1:
		var a: Vector2 = TRILHA[segmento]
		var b: Vector2 = TRILHA[segmento + 1]
		var meio := (a + b) * 0.5
		var peca := malha(self, caixa_mesh(Vector3(3.3, 0.025, a.distance_to(b) + 1.1)), Vector3(meio.x, 0.034, meio.y), lama, 0, false)
		peca.rotation.y = atan2(b.x - a.x, b.y - a.y)
	malha(self, cilindro_mesh(1.0, 1.0, 0.035, 27), CENTRO + Vector3(0, 0.022, 0), lama, 0, false).scale = Vector3(17, 1, 13)
	for lago: Vector4 in [Vector4(35, -150, 9, 5), Vector4(46, -153, 7.5, 6.5), Vector4(43, -160, 7.5, 4.0)]:
		malha(self, cilindro_mesh(1, 1, 0.04, 20), Vector3(lago.x, 0.065, lago.y), agua, 0, false).scale = Vector3(lago.z, 1, lago.w)
	var rng := RandomNumberGenerator.new()
	rng.seed = 1764
	var juncos: Array[Transform3D] = []
	for i in 125:
		var angulo := rng.randf() * TAU
		var tamanho := rng.randf_range(0.65, 1.8)
		var raio := rng.randf_range(0.73, 1.04)
		var ponto := CENTRO + Vector3(cos(angulo) * 16 * raio, tamanho * 0.34, sin(angulo) * 11 * raio)
		juncos.append(Transform3D(Basis(Vector3.UP, angulo).scaled(Vector3(tamanho, tamanho, tamanho)), ponto))
	copias(cilindro_mesh(0.015, 0.075, 0.72, 4), junco, juncos, 55.0, false)
	for pos: Vector3 in [Vector3(31, 0, -156), Vector3(48, 0, -143), Vector3(54, 0, -157), Vector3(34, 0, -162), Vector3(47, 0, -165)]:
		var tronco := malha(self, cilindro_mesh(0.12, 0.53, 4.3, 6), pos + Vector3.UP * 2.05, raiz)
		tronco.rotation.z = rng.randf_range(-0.18, 0.18)
		solido(forma_cilindro(0.45, 3.8), pos + Vector3.UP * 1.9, 0, Jogador.CAMADA_VEGETACAO)
		for lado in [-1, 1]:
			var galho := malha(self, cilindro_mesh(0.032, 0.14, 1.65, 5), pos + Vector3(lado * 0.65, 3.05, 0), raiz)
			galho.rotation.z = lado * -0.83
	_placa(Vector3(-0.5, 0, -119.0), "Pântano  →")
	_placa(Vector3(17.4, 0, -138.5), "Pântano")
	_placa(Vector3(-5.2, 0, -55.1), "Floresta dos Lobos")


func _placa(onde: Vector3, texto: String) -> void:
	var madeira := cor(Color("#62462e"))
	malha(self, caixa_mesh(Vector3(0.17, 1.8, 0.17)), onde + Vector3.UP * 0.9, madeira)
	var letreiro := Label3D.new()
	var costas := caixa_mesh(Vector3(2.4, 0.55, 0.085))
	var base := malha(self, costas, onde + Vector3.UP * 1.62, madeira)
	letreiro.position = Vector3(0, 0, 0.054)
	letreiro.text = texto
	letreiro.font_size = 48
	letreiro.pixel_size = 0.004
	letreiro.outline_size = 7
	letreiro.modulate = Color("#eee1b6")
	base.add_child(letreiro)


static func povoar(pai: Node, jogador: Jogador) -> void:
	var posicoes := [Vector3(31, 0.05, -146), Vector3(43, 0.05, -149), Vector3(51, 0.05, -160), Vector3(41, 0.05, -160)]
	for id in posicoes.size():
		var criatura := CriaturaPantano.new()
		criatura.especie = id
		criatura.nivel = 5 + id
		criatura.position = posicoes[id]
		criatura.jogador = jogador
		pai.add_child(criatura)

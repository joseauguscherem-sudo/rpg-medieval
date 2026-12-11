class_name Som
## Toca os efeitos de assets/sons/ (gerados por tools/gerar_sons.py).

const PASTA := "res://assets/sons/"

static var volume_geral := 0.0      # em decibéis
static var _cache := {}


static func _stream(nome: String) -> AudioStream:
	if not _cache.has(nome):
		var caminho := PASTA + nome + ".wav"
		_cache[nome] = load(caminho) if ResourceLoader.exists(caminho) else null
	return _cache[nome]


## Som do próprio jogador ou da tela (não depende de distância).
static func tocar(pai: Node, nome: String, volume := 0.0, tom := 0.06) -> void:
	var s := _stream(nome)
	if s == null or not pai.is_inside_tree():
		return
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.volume_db = volume + volume_geral
	p.pitch_scale = 1.0 + randf_range(-tom, tom)
	pai.add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


## Som que vem de um lugar do mundo (fica mais baixo longe).
static func no_mundo(pai: Node, nome: String, onde: Vector3, volume := 0.0, tom := 0.08, alcance := 45.0) -> void:
	var s := _stream(nome)
	if s == null or not pai.is_inside_tree():
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.volume_db = volume + volume_geral
	p.pitch_scale = 1.0 + randf_range(-tom, tom)
	p.unit_size = 7.0
	p.max_distance = alcance
	pai.add_child(p)
	p.global_position = onde
	p.finished.connect(p.queue_free)
	p.play()

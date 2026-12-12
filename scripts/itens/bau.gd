class_name Bau
extends Node3D
## Um baú (ou um lugar pra inspecionar) no mundo. Guarda o que tem dentro e em que pé está a busca
## de cada coisa; quem mostra a busca na tela é o `Baus`.
##
## tipo "bau": tier 0 comum, 1 trancado (Licença de Arrombador), 2 selado (Licença de Mestre).
## tipo "ruina": lugar de inspeção (Licença de Explorador): carroça abandonada, restos de aventureiro.

const MODELOS := {"bau": "res://assets/3d/aderecos/Chest_Wood.gltf", "ruina": "res://assets/3d/aderecos/Crate_Wooden.gltf"}
const TEMPO_DO_ITEM := [0.9, 1.3, 2.0, 3.0, 4.5, 6.5]      # segundos de busca por raridade
const COR_DO_TIER := [Color(1.7, 1.2, 0.72), Color(0.62, 0.68, 0.85), Color(0.9, 0.62, 1.0)]
const RENOVA := 1800.0                                  # em 30 min de relógio o baú enche de novo

var id := ""
var tipo := "bau"
var tier := 0
var nivel := 1
var conteudo: Array = []            # cada: {"item": Dictionary} ou {"moedas": int}
var progresso: Array = []           # segundos já gastos em cada
var revelado: Array = []            # bool por coisa
var aberto := false
var _modelo: Node3D
var _esqueleto: Skeleton3D
var _osso := -1
var _tampa := 0.0                    # 0 fechado, 1 aberto
var _brilho: OmniLight3D


## Licença que falta pra mexer, ou "".
func licenca_exigida() -> String:
	if tipo == "ruina":
		return "explorador"
	return ["", "arrombador", "mestre"][tier]


func rotulo() -> String:
	if tipo == "ruina":
		return "Inspecionar " + ["as caixas abandonadas", "os suprimentos de um aventureiro"][hash(id) % 2]
	return ["Vasculhar o baú", "Vasculhar o baú trancado", "Vasculhar o baú selado"][tier]


func titulo() -> String:
	if tipo == "ruina":
		return "Lugar de inspeção"
	return ["Baú", "Baú trancado", "Baú selado"][tier]


func _ready() -> void:
	add_to_group("baus")
	var cena := load(MODELOS[tipo]) as PackedScene
	_modelo = cena.instantiate()
	add_child(_modelo)
	var tinta: Color = COR_DO_TIER[tier] if tipo == "bau" else Color(0.75, 0.7, 0.62)
	for m: MeshInstance3D in _modelo.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 90.0
		for s in m.mesh.get_surface_count():
			var mat := m.get_active_material(s)
			if mat is StandardMaterial3D:
				var copia := mat.duplicate() as StandardMaterial3D
				copia.albedo_color = copia.albedo_color * tinta
				m.set_surface_override_material(s, copia)
	_esqueleto = _modelo.find_child("Skeleton3D", true, false) as Skeleton3D
	if _esqueleto:
		_osso = _esqueleto.find_bone("Chest_Top")
	if tipo == "bau":
		_enfeitar()
	var corpo := StaticBody3D.new()
	corpo.collision_layer = Jogador.CAMADA_MUNDO
	var col := CollisionShape3D.new()
	var forma := BoxShape3D.new()
	forma.size = Vector3(1.0, 0.8, 0.7) if tipo == "bau" else Vector3(0.9, 0.9, 0.9)
	col.shape = forma
	col.position.y = 0.4
	corpo.add_child(col)
	add_child(corpo)


## Cadeado dourado no trancado; brilho roxo no selado, pra dar pra ver de longe qual é qual.
func _enfeitar() -> void:
	if tier == 0:
		return
	var ouro := StandardMaterial3D.new()
	ouro.albedo_color = Color(0.95, 0.75, 0.2) if tier == 1 else Color(0.8, 0.45, 1.0)
	ouro.metallic = 0.7
	ouro.roughness = 0.35
	ouro.emission_enabled = true
	ouro.emission = ouro.albedo_color
	ouro.emission_energy_multiplier = 0.5 if tier == 1 else 1.4
	var cadeado := MeshInstance3D.new()
	var caixa := BoxMesh.new()
	caixa.size = Vector3(0.14, 0.17, 0.06)
	cadeado.mesh = caixa
	cadeado.material_override = ouro
	cadeado.position = Vector3(0, 0.42, 0.33)
	add_child(cadeado)
	if tier == 2:
		_brilho = OmniLight3D.new()
		_brilho.light_color = Color(0.75, 0.45, 1.0)
		_brilho.light_energy = 1.4
		_brilho.omni_range = 5.0
		_brilho.position.y = 1.0
		add_child(_brilho)
		var fagulhas := Efeitos.particulas(Color(0.85, 0.6, 1.0, 0.9), 12, 0.5, 0.4, 0.05)
		fagulhas.position.y = 0.7
		add_child(fagulhas)
		fagulhas.emitting = true


## Sorteia o que tem dentro. Chamado na primeira busca (e quando o baú enche de novo).
func encher(sorte: int) -> void:
	conteudo.clear()
	progresso.clear()
	revelado.clear()
	var quantos := 0
	var minimo := 0
	if tipo == "ruina":
		quantos = randi_range(1, 2)
		minimo = 1
	else:
		match tier:
			0:
				quantos = randi_range(1, 2)
			1:
				quantos = randi_range(2, 3)
				minimo = 1
			_:
				quantos = randi_range(3, 4)
				minimo = 2
	for i in quantos:
		var peca := Itens.sortear(nivel, sorte, minimo)
		if i == 0 and id.begins_with("oak_"):            # os baús da vila dão logo um acessório (comum, ainda sem dom: isso só vem de Épico pra cima)
			peca = Itens.criar(Dons.ESPACOS.pick_random(), 0, nivel)
		conteudo.append({"item": peca})
	conteudo.append({"moedas": roundi(nivel * randf_range(4.0, 8.0) * (1 + tier + (1 if tipo == "ruina" else 0)))})
	conteudo.shuffle()
	for c in conteudo:
		progresso.append(0.0)
		revelado.append(false)
	aberto = false


func tempo_de(i: int) -> float:
	var c: Dictionary = conteudo[i]
	return 0.7 if c.has("moedas") else TEMPO_DO_ITEM[c["item"]["raridade"]]


func vazio() -> bool:
	return not conteudo.is_empty() and not revelado.has(false)


func abrir_tampa(sim: bool) -> void:
	aberto = sim


func _process(delta: float) -> void:
	_tampa = move_toward(_tampa, 1.0 if aberto else 0.0, delta * 2.2)
	if _esqueleto and _osso >= 0:
		var repouso := _esqueleto.get_bone_rest(_osso).basis.get_rotation_quaternion()
		_esqueleto.set_bone_pose_rotation(_osso, repouso * Quaternion(Vector3.RIGHT, -deg_to_rad(105.0) * _tampa))

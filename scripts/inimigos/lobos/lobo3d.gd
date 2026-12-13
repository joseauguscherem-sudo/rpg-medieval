class_name Lobo3D
extends Node3D
## O corpo do lobo: modelo 3D animado (Quaternius, CC0). Quem decide o que ele faz é o Lobo.

const MODELO := "res://assets/3d/lobo/lobo_bestiario.glb"      # feito no Blender (tools/blender/criaturas/lobo.py), em metros
const ESCALA := 1.0
const REPETEM := ["Idle", "Idle_2", "Idle_2_HeadLow", "Walk", "Gallop"]

var tamanho := 1.0
var cor := Color.WHITE
var pelo := ""                      # textura do bestiário pro pelo (pelo_geada, pelo_alfa...); vazio = pelo comum

var _tocador: AnimationPlayer
var _malhas: Array[MeshInstance3D] = []
var _atual := ""
var _brilho: ShaderMaterial


## Arquivo de cada variante de lobo (o das pranchas do bestiário, gerado no Meshy e integrado). Sem o arquivo, vale o lobo feito por código.
const VARIANTES := {"": "lobo_meshy", "alfa": "lobo_alfa", "da Geada": "lobo_geada", "da Peçonha": "lobo_peconha", "do Trovão": "lobo_trovao"}

var variante := ""                  # "", "alfa", "da Geada", "da Peçonha" ou "do Trovão"
var _raiz_modelo: Node3D
var _modelo_novo := false


static func arquivo_da_variante(v: String) -> String:
	var novo := "res://assets/3d/lobo/%s.glb" % VARIANTES.get(v, "lobo_meshy")
	return novo if ResourceLoader.exists(novo) else ""


func _ready() -> void:
	_montar()
	_brilho = Efeitos.material_brilho_do_corpo()
	tocar("Idle")
	_tocador.seek(randf() * 2.0)          # a matilha não respira toda junta


func _montar() -> void:
	var novo := arquivo_da_variante(variante)
	_modelo_novo = not novo.is_empty()
	var modelo: Node3D = (load(novo if _modelo_novo else MODELO) as PackedScene).instantiate()
	_raiz_modelo = modelo
	modelo.scale = Vector3.ONE * ESCALA * tamanho
	modelo.rotation.y = PI                # o modelo olha pra +Z; o jogo, pra -Z
	add_child(modelo)
	for m: MeshInstance3D in modelo.find_children("*", "MeshInstance3D", true, false):
		m.visibility_range_end = 90.0
		_malhas.append(m)
		for s in m.mesh.get_surface_count():
			var tinta := m.mesh.surface_get_material(s).duplicate() as BaseMaterial3D
			if not _modelo_novo:
				tinta.albedo_color *= cor
			if m.mesh.surface_get_format(s) & Mesh.ARRAY_FORMAT_COLOR != 0:
				tinta.vertex_color_use_as_albedo = tinta.albedo_texture == null      # peças só de cor (olho, nariz, dentes)
			m.set_surface_override_material(s, tinta)
	if not pelo.is_empty():
		texturizar(pelo)
	_tocador = modelo.find_children("*", "AnimationPlayer", true, false)[0]
	for nome in REPETEM:
		_tocador.get_animation(nome).loop_mode = Animation.LOOP_LINEAR
	_atual = ""


## Troca pro corpo de outra variante (o lobo que vira raro depois de criado).
func trocar_variante(v: String) -> void:
	variante = v
	if _raiz_modelo != null:
		for m in _malhas:
			for s in m.mesh.get_surface_count():
				m.set_surface_override_material(s, null)      # solta as tintas antes de liberar (senão o motor reclama de material nulo)
		remove_child(_raiz_modelo)
		_raiz_modelo.free()
	_malhas.clear()
	_montar()
	tocar("Idle")


## "Pé que desliza": cada clipe de andar/correr tem a velocidade própria em que o pé fica parado no chão. Se o bicho se move mais rápido
## ou mais devagar que isso, o pé escorrega (parece que ele leva o chão junto). Aqui a velocidade do clipe é MEDIDA no próprio clipe (pelos
## ossos dos pés) e o ritmo sai da velocidade real do monstro e do tamanho do corpo. Sem como medir (voa, salta), vale o ritmo "padrao".
static var _passo_medido := {}
var _esq_do_corpo: Skeleton3D
var _comp_chao := 0.0


func clipe_real(nome: String) -> String:
	return nome


func ritmo_de_passo(nome: String, rapidez: float, padrao: float) -> float:
	var v := _velocidade_do_pe(clipe_real(nome))
	return clampf(rapidez / v, 0.35, 3.0) if v > 0.0 else padrao


func _chave_do_clipe(clipe: String) -> String:
	var no: Node = _esq_do_corpo
	while no != null and no.scene_file_path.is_empty():
		no = no.get_parent()
	return "%s|%s" % [no.scene_file_path if no != null else str(_esq_do_corpo.get_bone_count()), clipe]


## Quanto levantar o corpo, agora, pro ponto mais baixo do clipe que toca não afundar no chão (o pé do modelo novo não é igual ao do doador).
## Só vale pra quem anda: parado, andando ou correndo. Suaviza a troca entre clipes.
func compensacao_do_chao(delta: float) -> float:
	var alvo := 0.0
	if _tocador != null and not _atual.is_empty():
		for n in ["Idle", "Walk", "Gallop"]:
			var real := clipe_real(n)
			if _atual == n or _atual == real:
				alvo = _afundo_do_clipe(real) * absf(scale.y)
				break
	_comp_chao = lerpf(_comp_chao, alvo, clampf(delta * 8.0, 0.0, 1.0))
	return _comp_chao


func _afundo_do_clipe(clipe: String) -> float:
	if _tocador == null or clipe.is_empty() or not _tocador.has_animation(clipe):
		return 0.0
	if _esq_do_corpo == null:
		var achados := find_children("*", "Skeleton3D", true, false)
		if achados.is_empty():
			return 0.0
		_esq_do_corpo = achados[0]
	var chave := "chao|" + _chave_do_clipe(clipe)
	if not _passo_medido.has(chave):
		_passo_medido[chave] = _medir_afundo(clipe)
	return _passo_medido[chave]


## Quanto o ponto mais baixo da malha (já deformada pela pele) passa do chão em algum momento do clipe, no tamanho do corpo (0 = nada).
func _medir_afundo(clipe: String) -> float:
	var fontes: Array = []
	for mi: MeshInstance3D in find_children("*", "MeshInstance3D", true, false):
		var esq := mi.get_node_or_null(mi.skeleton) as Skeleton3D
		if esq == null or mi.skin == null or mi.mesh == null:
			continue
		for sup in mi.mesh.get_surface_count():
			var arr := mi.mesh.surface_get_arrays(sup)
			if arr.size() <= Mesh.ARRAY_WEIGHTS:
				continue
			var vs = arr[Mesh.ARRAY_VERTEX]
			var bs = arr[Mesh.ARRAY_BONES]
			var ws = arr[Mesh.ARRAY_WEIGHTS]
			if vs == null or bs == null or ws == null or vs.is_empty():
				continue
			fontes.append([esq, mi.skin, vs, bs, ws, maxi(1, vs.size() / 1200)])
	if fontes.is_empty():
		return 0.0
	var dur := _tocador.get_animation(clipe).length
	if dur <= 0.05:
		return 0.0
	var para_corpo: Transform3D = global_transform.affine_inverse() * (fontes[0][0] as Skeleton3D).global_transform
	var antes := _tocador.current_animation
	var onde := _tocador.current_animation_position
	var minimo := INF
	const N := 12
	for k in N:
		_tocador.play(clipe, 0.0)
		_tocador.seek(dur * k / N, true)
		for f in fontes:
			var esq: Skeleton3D = f[0]
			var skin: Skin = f[1]
			esq.force_update_all_bone_transforms()
			var vs: PackedVector3Array = f[2]
			var bs: PackedInt32Array = f[3]
			var ws: PackedFloat32Array = f[4]
			var matrizes := {}
			for i in range(0, vs.size(), f[5]):
				var acc := Vector3.ZERO
				var tot := 0.0
				for q in 4:
					var w: float = ws[i * 4 + q]
					if w <= 0.0:
						continue
					var j: int = bs[i * 4 + q]
					if not matrizes.has(j):
						var osso := skin.get_bind_bone(j)
						if osso < 0:
							osso = esq.find_bone(skin.get_bind_name(j))
						matrizes[j] = esq.get_bone_global_pose(osso) * skin.get_bind_pose(j) if osso >= 0 else Transform3D.IDENTITY
					acc += w * (matrizes[j] * vs[i])
					tot += w
				if tot > 0.0:
					minimo = minf(minimo, (para_corpo * (acc / tot)).y)
	if antes.is_empty():
		_tocador.stop()
	else:
		_tocador.play(antes, 0.0)
		_tocador.seek(onde, true)
	return clampf(-minimo - 0.03, 0.0, 0.35) if minimo < INF else 0.0


## Entre andar e correr, o clipe cujo pé casa melhor com a velocidade real (sem acelerar o ciclo demais nem arrastar o pé).
func clipe_de_passo(nome: String, rapidez: float) -> String:
	var outro := "Gallop" if nome == "Walk" else "Walk"
	var v := _velocidade_do_pe(clipe_real(nome))
	var w := _velocidade_do_pe(clipe_real(outro))
	if v <= 0.0 or w <= 0.0 or absf(v - w) < 0.05 or rapidez <= 0.0:
		return nome
	var r := rapidez / v
	var s := rapidez / w
	if s >= 0.5 and s <= 2.2 and absf(log(s)) + 0.15 < absf(log(r)):
		return outro
	return nome


func _velocidade_do_pe(clipe: String) -> float:
	if _tocador == null or clipe.is_empty() or not _tocador.has_animation(clipe):
		return 0.0
	if _esq_do_corpo == null:
		var achados := find_children("*", "Skeleton3D", true, false)
		if achados.is_empty():
			return 0.0
		_esq_do_corpo = achados[0]
	var chave := _chave_do_clipe(clipe)
	if not _passo_medido.has(chave):
		_passo_medido[chave] = _medir_pe(_esq_do_corpo, clipe)
	var unidade: float = _passo_medido[chave]
	return unidade * _esq_do_corpo.global_transform.basis.get_scale().x if unidade > 0.0 else 0.0


## Velocidade (unidades do esqueleto por segundo, no ritmo 1) do pé enquanto está no chão. 0 = não deu pra medir.
func _medir_pe(esq: Skeleton3D, clipe: String) -> float:
	var pes: Array[int] = []
	for i in esq.get_bone_count():
		var n := esq.get_bone_name(i).to_lower()
		if n.contains("foot") or n.ends_with("_pe") or n.begins_with("pe_"):
			pes.append(i)
	var dur := _tocador.get_animation(clipe).length
	if pes.size() < 2 or dur <= 0.05:
		return 0.0
	var antes := _tocador.current_animation
	var onde := _tocador.current_animation_position
	const N := 24
	var quadros: Array = []
	for k in N:
		_tocador.play(clipe, 0.0)
		_tocador.seek(dur * k / N, true)
		esq.force_update_all_bone_transforms()
		var posicoes: Array = []
		for i in pes:
			posicoes.append(esq.get_bone_global_pose(i).origin)
		quadros.append(posicoes)
	if antes.is_empty():
		_tocador.stop()
	else:
		_tocador.play(antes, 0.0)
		_tocador.seek(onde, true)
	var dt := dur / N
	var velocidades: Array = []
	for f in pes.size():
		var ymin := INF
		var ymax := -INF
		for k in N:
			ymin = minf(ymin, quadros[k][f].y)
			ymax = maxf(ymax, quadros[k][f].y)
		if ymax - ymin < 0.002:
			continue
		var limite := ymin + 0.3 * (ymax - ymin)
		var soma := 0.0
		var contas := 0
		for k in N:
			var a: Vector3 = quadros[k][f]
			var b: Vector3 = quadros[(k + 1) % N][f]
			if a.y <= limite and b.y <= limite:
				soma += Vector2(b.x - a.x, b.z - a.z).length() / dt
				contas += 1
		if contas >= 2:
			velocidades.append(soma / contas)
	if velocidades.is_empty():
		return 0.0
	velocidades.sort()
	return velocidades[velocidades.size() / 2]


func tocar(nome: String, ritmo := 1.0) -> void:
	if nome != _atual:
		_atual = nome
		_tocador.play(nome, 0.15)
	_tocador.speed_scale = ritmo


## Toca um golpe do começo (os corpos de monstro refazem isto).
func golpe(nome: String, ritmo := 1.0, _de := 0.0) -> void:
	tocar(nome, ritmo)


## Troca a textura do pelo (zonas de assets/3d/texturas/bestiario/): cada lobo raro tem o pelo da sua prancha.
func texturizar(zona: String) -> void:
	if _modelo_novo:
		return          # o modelo do bestiário já vem com o pelo da prancha
	var alb := load("res://assets/3d/texturas/bestiario/%s.png" % zona) as Texture2D
	var nor := load("res://assets/3d/texturas/bestiario/%s_n.png" % zona) as Texture2D
	for m in _malhas:
		for sup in m.mesh.get_surface_count():
			var atual := m.get_surface_override_material(sup) if m.get_surface_override_material(sup) != null else m.mesh.surface_get_material(sup)
			var mat := atual.duplicate() as BaseMaterial3D
			if mat.albedo_texture == null:
				continue
			mat.albedo_texture = alb
			mat.normal_texture = nor
			mat.albedo_color = Color.WHITE
			m.set_surface_override_material(sup, mat)
	cor = Color.WHITE


## Troca o tom do pelo depois de já montado.
func pintar(tom: Color) -> void:
	for m in _malhas:
		for sup in m.mesh.get_surface_count():
			var tinta := (m.get_surface_override_material(sup) if m.get_surface_override_material(sup) != null else m.mesh.surface_get_material(sup)).duplicate() as BaseMaterial3D
			tinta.albedo_color *= tom
			m.set_surface_override_material(sup, tinta)
	cor = tom


## Luz por cima do corpo (aviso de golpe, dano, fúria). Alfa 0 apaga.
func brilhar(luz: Color) -> void:
	_brilho.set_shader_parameter("cor", luz)
	var usar: Material = _brilho if luz.a > 0.01 else null
	for m in _malhas:
		m.material_overlay = usar


## 1 = inteiro, 0 = sumiu.
func sumir(quanto: float) -> void:
	for m in _malhas:
		m.transparency = 1.0 - quanto


## Longe demais não vale o processamento de animar.
func ligar(sim: bool) -> void:
	_tocador.active = sim

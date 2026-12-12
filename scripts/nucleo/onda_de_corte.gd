class_name OndaDeCorte
extends Node3D
## Corte de energia: um arco em meia-lua que nasce varrendo na lâmina, sai voando pra frente (freando) e vai se
## desfazendo de dentro pra fora. Só visual: o dano do golpe sai na hora, em quem está no alcance.
##   OndaDeCorte.lancar(pai, onde, frente, cor, raio, distancia, duracao, rolagem)   corte que vai pra frente
##   OndaDeCorte.girar(pai, centro, raio, cor, duracao)                            dois cortes em volta (giro)

const MAXIMO := 12
const ARCO := 1.22                       # meia abertura da meia-lua (rad)
const SEGMENTOS := 30
const INCLINACAO := 0.9                  # o quanto a meia-lua levanta (rad)

static var _vivas := 0
static var _malha: ArrayMesh
static var _shader: Shader

var _material: ShaderMaterial
var _t := 0.0
var _atraso := 0.0
var _duracao := 0.3
var _de := Vector3.ZERO
var _rumo := Vector3.FORWARD
var _distancia := 3.0
var _giro := 0.0                         # voltas por duração (só no modo giro)
var _raio := 1.0
var _no_giro := false
var _inverter := false
var _largura := 1.0


## Corte que parte de "onde" pra "frente", com a meia-lua de "raio" m, voando "distancia" m em "duracao" s.
## "rolagem" inclina o arco na diagonal; "atraso" faz uma cópia de rastro nascer depois.
static func lancar(pai: Node, onde: Vector3, frente: Vector3, cor: Color, raio: float, distancia: float, duracao := 0.32,
		rolagem := 0.0, atraso := 0.0, forca := 1.0) -> OndaDeCorte:
	if _vivas >= MAXIMO or not is_instance_valid(pai) or not pai.is_inside_tree():
		return null
	var o := OndaDeCorte.new()
	o._de = onde
	o._rumo = frente.normalized() if frente.length() > 0.01 else Vector3.FORWARD
	o._distancia = distancia
	o._duracao = duracao
	o._atraso = atraso
	o._raio = raio
	o._inverter = rolagem > 0.0
	o._montar(cor, forca)
	pai.add_child(o)
	o.global_position = onde
	# a meia-lua levanta ~50° (fica de frente pra câmera de trás, em vez de um fio visto de cima) e depois inclina na diagonal
	var olhando := Basis.looking_at(o._rumo, Vector3.UP)
	o.basis = olhando * Basis(Vector3(0, 0, -1), rolagem) * Basis(Vector3.RIGHT, INCLINACAO)
	o.scale = Vector3(raio, raio, raio)
	_vivas += 1
	return o


## Dois cortes de meia-lua girando em volta de "centro" (volta inteira), abrindo do corpo até "raio".
static func girar(pai: Node, centro: Vector3, raio: float, cor: Color, duracao := 0.34) -> void:
	for lado in 2:
		if _vivas >= MAXIMO or not is_instance_valid(pai) or not pai.is_inside_tree():
			return
		var o := OndaDeCorte.new()
		o._no_giro = true
		o._de = centro
		o._raio = raio
		o._duracao = duracao
		o._giro = TAU
		o._montar(cor, 1.0)
		pai.add_child(o)
		o.global_position = centro
		o.rotation.y = PI * lado
		_vivas += 1


func _montar(cor: Color, forca: float) -> void:
	if _malha == null:
		_malha = _fazer_malha()
	if _shader == null:
		_shader = Shader.new()
		_shader.code = _CODIGO
	_material = ShaderMaterial.new()
	_material.shader = _shader
	_material.set_shader_parameter("cor", cor)
	_material.set_shader_parameter("miolo", cor.lerp(Color.WHITE, 0.82))
	_material.set_shader_parameter("brilho", 2.1 * forca)
	_material.set_shader_parameter("varredura", 0.0)             # nasce invisível: a varredura é que mostra o corte
	_material.set_shader_parameter("vida", 0.0)
	var lamina := MeshInstance3D.new()
	lamina.mesh = _malha
	lamina.material_override = _material
	lamina.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(lamina)
	if _no_giro:
		lamina.position = Vector3(0, 0, 0)
	visible = _atraso <= 0.0


func _process(delta: float) -> void:
	_t += delta
	if _t < _atraso:
		return
	visible = true
	var f := clampf((_t - _atraso) / _duracao, 0.0, 1.0)
	_material.set_shader_parameter("vida", f)
	_material.set_shader_parameter("varredura", clampf(f / 0.16, 0.0, 1.25))
	_material.set_shader_parameter("inverter", 1.0 if _inverter else 0.0)
	var freando := 1.0 - pow(1.0 - f, 2.6)                       # sai rápido e vai freando
	if _no_giro:
		var r := _raio * lerpf(0.55, 1.0, freando)
		scale = Vector3(r, r, r)
		rotation.y += delta * _giro / _duracao
	else:
		global_position = _de + _rumo * _distancia * freando
		var s := _raio * lerpf(0.85, 1.3, freando)                 # abre um pouco enquanto vai
		scale = Vector3(s, s * lerpf(1.0, 0.55, f), s)             # e afina na espessura
	if f >= 1.0:
		_vivas = maxi(0, _vivas - 1)
		queue_free()


func _exit_tree() -> void:
	if not is_queued_for_deletion() and _t < _atraso + _duracao:
		_vivas = maxi(0, _vivas - 1)


## A meia-lua de raio 1 no plano XZ, convexa pra frente (-Z). UV: x ao longo do arco, y da borda de dentro (0) pra de fora (1).
static func _fazer_malha() -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var largura := 0.46
	for i in SEGMENTOS:
		var pontos := []
		for k in 2:
			var u := float(i + k) / SEGMENTOS
			var ang := lerpf(-ARCO, ARCO, u)
			var dir := Vector3(sin(ang), 0.0, -cos(ang))
			var afinar := cos(lerpf(-1.0, 1.0, u) * PI / 2.0)       # a largura some nas pontas
			var dentro := dir * (1.0 - largura * afinar)
			var fora := dir
			pontos.append([dentro, Vector2(u, 0.0), fora, Vector2(u, 1.0)])
		var a: Array = pontos[0]
		var b: Array = pontos[1]
		for tri in [[a[0], a[1], a[2], a[3], b[2], b[3]], [a[0], a[1], b[2], b[3], b[0], b[1]]]:
			for v in 3:
				st.set_uv(tri[v * 2 + 1])
				st.add_vertex(tri[v * 2])
	return st.commit()


const _CODIGO := """
shader_type spatial;
render_mode unshaded, blend_add, cull_disabled, depth_draw_never;
uniform vec4 cor : source_color = vec4(0.6, 0.85, 1.0, 1.0);
uniform vec4 miolo : source_color = vec4(1.0);
uniform float vida = 0.0;
uniform float varredura = 0.0;
uniform float inverter = 0.0;
uniform float brilho = 2.1;
void fragment() {
	float u = mix(UV.x, 1.0 - UV.x, inverter);
	float v = UV.y;
	// a lâmina varrendo: a cabeça da varredura corre de uma ponta à outra
	float aparece = smoothstep(varredura, varredura - 0.22, u);
	// borda de fora quente e fina; o resto macio
	float fio = smoothstep(0.62, 0.97, v) * (1.0 - smoothstep(0.985, 1.0, v));
	float corpo = smoothstep(0.0, 0.6, v) * (1.0 - smoothstep(0.9, 1.0, v));
	// se desfaz de dentro pra fora e esmaece no fim
	float come = smoothstep(vida * 0.95, vida * 0.95 + 0.22, v);
	float some = 1.0 - smoothstep(0.55, 1.0, vida);
	float a = aparece * (corpo * 0.38 + fio) * come * some;
	ALBEDO = mix(cor.rgb, miolo.rgb, fio) * brilho;
	ALPHA = clamp(a, 0.0, 1.0);
}
"""

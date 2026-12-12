class_name Atmosfera
extends Node
## Cada lugar tem o próprio céu, névoa e cor do sol (a troca é suave quando o jogador atravessa) e, por cima,
## a hora do dia (Ciclo): amanhecer, dia, entardecer e noite mudam a cor do céu, a luz, a névoa, e o sol e a lua passeiam.

## lugar → [céu em cima, horizonte, cor da névoa, névoa começa, névoa fecha, força da névoa,
##          cor do sol, força do sol, luz ambiente]
const CLIMAS := {
	"": [Color(0.1, 0.36, 0.66), Color(0.72, 0.84, 0.9), Color(0.64, 0.76, 0.84), 55.0, 800.0, 0.92, Color(1.0, 0.93, 0.8), 1.25, 0.8],
	"floresta": [Color(0.08, 0.28, 0.42), Color(0.55, 0.72, 0.62), Color(0.42, 0.58, 0.47), 22.0, 360.0, 0.92, Color(0.95, 0.94, 0.78), 1.15, 0.7],
	"mata_funda": [Color(0.04, 0.18, 0.28), Color(0.36, 0.52, 0.48), Color(0.25, 0.38, 0.34), 12.0, 190.0, 0.93, Color(0.85, 0.9, 0.76), 1.0, 0.55],
	"campos": [Color(0.16, 0.42, 0.72), Color(0.95, 0.85, 0.65), Color(0.86, 0.79, 0.62), 70.0, 850.0, 0.9, Color(1.0, 0.86, 0.58), 1.45, 0.75],
	"ironford": [Color(0.1, 0.36, 0.68), Color(0.76, 0.84, 0.9), Color(0.7, 0.78, 0.86), 70.0, 900.0, 0.9, Color(1.0, 0.94, 0.84), 1.4, 0.75],
	"mistwatch": [Color(0.16, 0.32, 0.5), Color(0.62, 0.76, 0.86), Color(0.55, 0.7, 0.82), 20.0, 300.0, 0.9, Color(0.82, 0.9, 1.0), 1.1, 0.85],
	"lago": [Color(0.14, 0.34, 0.56), Color(0.66, 0.8, 0.88), Color(0.58, 0.72, 0.84), 30.0, 420.0, 0.9, Color(0.9, 0.93, 1.0), 1.15, 0.8],
	"pantano": [Color(0.12, 0.24, 0.3), Color(0.55, 0.62, 0.42), Color(0.4, 0.48, 0.3), 10.0, 200.0, 0.9, Color(0.88, 0.9, 0.7), 0.95, 0.75],
	"anoes": [Color(0.12, 0.34, 0.66), Color(0.9, 0.82, 0.68), Color(0.78, 0.72, 0.62), 80.0, 900.0, 0.9, Color(1.0, 0.84, 0.58), 1.45, 0.7],
	"bandidos": [Color(0.2, 0.3, 0.52), Color(0.92, 0.7, 0.48), Color(0.72, 0.56, 0.42), 40.0, 520.0, 0.9, Color(1.0, 0.76, 0.5), 1.3, 0.7],
	"sombrio": [Color(0.05, 0.02, 0.16), Color(0.36, 0.2, 0.58), Color(0.2, 0.11, 0.36), 10.0, 170.0, 0.93, Color(0.72, 0.6, 1.0), 0.95, 1.5],
	"ogros": [Color(0.24, 0.3, 0.5), Color(0.9, 0.62, 0.38), Color(0.72, 0.52, 0.32), 45.0, 600.0, 0.9, Color(1.0, 0.74, 0.44), 1.45, 0.65],
	"fogo": [Color(0.08, 0.02, 0.03), Color(0.62, 0.2, 0.07), Color(0.32, 0.1, 0.06), 30.0, 420.0, 0.9, Color(1.0, 0.5, 0.28), 0.9, 0.9],
	"gelo": [Color(0.12, 0.3, 0.55), Color(0.82, 0.9, 1.0), Color(0.74, 0.84, 0.97), 25.0, 380.0, 0.92, Color(0.82, 0.9, 1.0), 1.2, 0.85],
	"tempestade": [Color(0.07, 0.08, 0.14), Color(0.32, 0.36, 0.48), Color(0.25, 0.28, 0.38), 25.0, 330.0, 0.93, Color(0.72, 0.76, 0.95), 0.8, 0.9],
	# dentro de uma masmorra: sem sol, sem hora do dia, névoa curta e escura
	"caverna": [Color(0.01, 0.01, 0.02), Color(0.04, 0.04, 0.06), Color(0.03, 0.035, 0.05), 6.0, 46.0, 0.94, Color(0.5, 0.55, 0.8), 0.0, 1.5],
	"veneno": [Color(0.07, 0.12, 0.08), Color(0.42, 0.55, 0.2), Color(0.26, 0.37, 0.12), 12.0, 210.0, 0.93, Color(0.8, 0.95, 0.55), 0.9, 1.0],
}

const NOITE_CEU := Color(0.012, 0.018, 0.07)
const NOITE_HORIZONTE := Color(0.05, 0.07, 0.17)
const NOITE_NEVOA := Color(0.035, 0.045, 0.11)
const COR_DA_LUA := Color(0.62, 0.72, 1.0)
const ENERGIA_DA_LUA := 0.3
const QUENTE_HORIZONTE := Color(1.0, 0.52, 0.3)
const QUENTE_SOL := Color(1.0, 0.6, 0.34)
const DISTANCIA_DO_ASTRO := 1300.0

var jogador: Jogador
var ambiente: Environment
var sol: DirectionalLight3D

var _clima := ""
var _falta := 0.0
var _relogio := 0.0
var _base: Array = CLIMAS[""].duplicate()      # o clima do lugar, já misturado com o anterior (sem a hora do dia)
var _estrelas: MeshInstance3D
var _astro: MeshInstance3D


func _ready() -> void:
	_criar_ceu()
	_escrever()


func _qual() -> String:
	var p := jogador.global_position
	if Masmorras.dentro(p):
		return "caverna"
	if Vector2(p.x, p.z).distance_to(Relevo.TOCA) < 85.0:
		return "mata_funda"
	var id := Relevo.bioma(p.x, p.z)
	return id if CLIMAS.has(id) else ""


## Só pras fotos do mundo inteiro de cima (--semnevoa): desliga a névoa.
static var sem_neblina := false


func _process(delta: float) -> void:
	if jogador == null or ambiente == null:
		return
	Ciclo.avancar(delta)
	ambiente.fog_enabled = not sem_neblina
	_relogio += delta
	if _relogio > 0.4:
		_relogio = 0.0
		var novo := _qual()
		if novo != _clima:
			var de_masmorra := novo == "caverna" or _clima == "caverna"
			_clima = novo
			_falta = 3.5
			if de_masmorra:                    # entrar e sair da masmorra troca o clima na hora
				_base = CLIMAS[novo].duplicate()
				_falta = 0.0
	if _falta > 0.0:
		_falta -= delta
		_misturar(CLIMAS[_clima], minf(1.0, delta * 1.6) if _falta > 0.0 else 1.0)
	_escrever()


func _misturar(c: Array, peso: float) -> void:
	for i in _base.size():
		_base[i] = (_base[i] as Color).lerp(c[i], peso) if c[i] is Color else lerpf(_base[i], c[i], peso)


## Põe no céu e na luz o clima do lugar com a hora do dia por cima.
func _escrever() -> void:
	if ambiente == null or sol == null:
		return
	var dentro := _clima == "caverna"              # lá dentro não existe hora do dia
	var claridade := 1.0 if dentro else Ciclo.claridade()
	var noite := 1.0 - claridade
	var calor := 0.0 if dentro else Ciclo.calor()
	var ceu := ambiente.sky.sky_material as ProceduralSkyMaterial
	var horizonte: Color = (_base[1] as Color).lerp(NOITE_HORIZONTE, noite).lerp(QUENTE_HORIZONTE, calor * 0.62)
	ceu.sky_top_color = (_base[0] as Color).lerp(NOITE_CEU, noite)
	ceu.sky_horizon_color = horizonte
	ceu.ground_horizon_color = horizonte
	ambiente.fog_light_color = (_base[2] as Color).lerp(NOITE_NEVOA, noite).lerp(QUENTE_HORIZONTE.lerp(Color.WHITE, 0.3), calor * 0.4)
	ambiente.fog_depth_begin = _base[3]
	ambiente.fog_depth_end = _base[4]
	ambiente.fog_density = _base[5]
	sol.rotation_degrees = Ciclo.rotacao_da_luz()
	var cor_do_sol: Color = (_base[6] as Color).lerp(QUENTE_SOL, calor * 0.7)
	sol.light_color = COR_DA_LUA.lerp(cor_do_sol, claridade)
	sol.light_energy = lerpf(ENERGIA_DA_LUA, _base[7], claridade)
	ambiente.ambient_light_energy = _base[8] * lerpf(0.34, 1.0, claridade)
	_atualizar_ceu(noite, cor_do_sol)


# ---------------------------------------------------------------- estrelas, sol e lua

func _criar_ceu() -> void:
	var pontos := PackedVector3Array()
	var cores := PackedColorArray()
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	while pontos.size() < 700:
		var d := Vector3(rng.randf_range(-1, 1), rng.randf_range(0.04, 1), rng.randf_range(-1, 1))
		if d.length() < 0.2 or d.length() > 1.0:
			continue
		pontos.append(d.normalized() * 1450.0)
		var brilho := rng.randf_range(0.45, 1.0)
		cores.append(Color(brilho, brilho, minf(1.0, brilho + 0.15), 1.0))
	var dados := []
	dados.resize(Mesh.ARRAY_MAX)
	dados[Mesh.ARRAY_VERTEX] = pontos
	dados[Mesh.ARRAY_COLOR] = cores
	var malha := ArrayMesh.new()
	malha.add_surface_from_arrays(Mesh.PRIMITIVE_POINTS, dados)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.use_point_size = true
	mat.point_size = 2.6
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.disable_fog = true
	mat.albedo_color = Color(1, 1, 1, 0)
	_estrelas = MeshInstance3D.new()
	_estrelas.mesh = malha
	_estrelas.material_override = mat
	_estrelas.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_estrelas.extra_cull_margin = 4000.0
	add_child(_estrelas)
	# o disco do sol (de dia) e da lua (de noite)
	var esfera := SphereMesh.new()
	esfera.radius = 1.0
	esfera.height = 2.0
	esfera.radial_segments = 24
	esfera.rings = 12
	var disco := StandardMaterial3D.new()
	disco.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	disco.disable_fog = true
	_astro = MeshInstance3D.new()
	_astro.mesh = esfera
	_astro.material_override = disco
	_astro.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_astro.extra_cull_margin = 4000.0
	add_child(_astro)


func _atualizar_ceu(noite: float, cor_do_sol: Color) -> void:
	if _estrelas == null or jogador == null or not is_instance_valid(jogador.camera):
		return
	var centro := jogador.camera.global_position
	_estrelas.global_position = centro
	(_estrelas.material_override as StandardMaterial3D).albedo_color = Color(1, 1, 1, clampf((noite - 0.55) * 2.2, 0.0, 1.0))
	var rumo := sol.global_basis.z.normalized()            # da terra pro sol ou pra lua
	_astro.visible = rumo.y > -0.02
	_astro.global_position = centro + rumo * DISTANCIA_DO_ASTRO
	var de_dia := Ciclo.claridade() > 0.5
	_astro.scale = Vector3.ONE * (62.0 if de_dia else 40.0)
	var mat := _astro.material_override as StandardMaterial3D
	mat.albedo_color = Color(1.0, 0.97, 0.88).lerp(cor_do_sol, 0.3) * 3.0 if de_dia else Color(0.92, 0.95, 1.0) * 1.8

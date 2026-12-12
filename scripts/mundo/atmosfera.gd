class_name Atmosfera
extends Node
## Cada lugar tem o próprio céu, névoa e cor do sol. A troca é suave quando o jogador atravessa.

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
	"veneno": [Color(0.07, 0.12, 0.08), Color(0.42, 0.55, 0.2), Color(0.26, 0.37, 0.12), 12.0, 210.0, 0.93, Color(0.8, 0.95, 0.55), 0.9, 1.0],
}

var jogador: Jogador
var ambiente: Environment
var sol: DirectionalLight3D

var _clima := ""
var _falta := 0.0
var _relogio := 0.0


func _ready() -> void:
	_aplicar(CLIMAS[""], 1.0)


func _qual() -> String:
	var p := jogador.global_position
	if Vector2(p.x, p.z).distance_to(Relevo.TOCA) < 85.0:
		return "mata_funda"
	var id := Relevo.bioma(p.x, p.z)
	return id if CLIMAS.has(id) else ""


## Só pras fotos do mundo inteiro de cima (--semnevoa): desliga a névoa.
static var sem_neblina := false


func _process(delta: float) -> void:
	if jogador == null or ambiente == null:
		return
	ambiente.fog_enabled = not sem_neblina
	_relogio += delta
	if _relogio > 0.4:
		_relogio = 0.0
		var novo := _qual()
		if novo != _clima:
			_clima = novo
			_falta = 3.5
	if _falta > 0.0:
		_falta -= delta
		_aplicar(CLIMAS[_clima], minf(1.0, delta * 1.6) if _falta > 0.0 else 1.0)


func _aplicar(c: Array, peso: float) -> void:
	if ambiente == null:
		return
	var ceu := ambiente.sky.sky_material as ProceduralSkyMaterial
	ceu.sky_top_color = ceu.sky_top_color.lerp(c[0], peso)
	ceu.sky_horizon_color = ceu.sky_horizon_color.lerp(c[1], peso)
	ceu.ground_horizon_color = ceu.sky_horizon_color
	ambiente.fog_light_color = ambiente.fog_light_color.lerp(c[2], peso)
	ambiente.fog_depth_begin = lerpf(ambiente.fog_depth_begin, c[3], peso)
	ambiente.fog_depth_end = lerpf(ambiente.fog_depth_end, c[4], peso)
	ambiente.fog_density = lerpf(ambiente.fog_density, c[5], peso)
	sol.light_color = sol.light_color.lerp(c[6], peso)
	sol.light_energy = lerpf(sol.light_energy, c[7], peso)
	ambiente.ambient_light_energy = lerpf(ambiente.ambient_light_energy, c[8], peso)

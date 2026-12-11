class_name Atmosfera
extends Node
## Cada região tem o próprio céu, névoa e cor do sol. A troca é suave quando o jogador atravessa.

## região → [céu em cima, horizonte, cor da névoa, densidade, cor do sol, força do sol, luz ambiente]
const CLIMAS := {
	"": [Color(0.07, 0.36, 0.56), Color(0.74, 0.86, 0.8), Color(0.64, 0.78, 0.74), 0.0062, Color(1.0, 0.93, 0.8), 1.3, 0.72],
	"mata_funda": [Color(0.05, 0.22, 0.32), Color(0.44, 0.6, 0.54), Color(0.36, 0.5, 0.45), 0.0115, Color(0.88, 0.92, 0.78), 1.1, 0.55],
	"ironford": [Color(0.1, 0.36, 0.68), Color(0.76, 0.84, 0.9), Color(0.7, 0.78, 0.86), 0.0036, Color(1.0, 0.94, 0.84), 1.4, 0.7],
	"mistwatch": [Color(0.16, 0.32, 0.5), Color(0.62, 0.76, 0.86), Color(0.55, 0.7, 0.82), 0.0105, Color(0.82, 0.9, 1.0), 1.05, 0.75],
	"anoes": [Color(0.12, 0.34, 0.66), Color(0.86, 0.82, 0.7), Color(0.78, 0.74, 0.64), 0.0036, Color(1.0, 0.86, 0.62), 1.45, 0.66],
	"elfos": [Color(0.08, 0.04, 0.22), Color(0.42, 0.26, 0.64), Color(0.3, 0.18, 0.5), 0.0105, Color(0.78, 0.66, 1.0), 1.05, 1.7],
	"ogros": [Color(0.24, 0.3, 0.5), Color(0.9, 0.62, 0.38), Color(0.72, 0.52, 0.32), 0.0058, Color(1.0, 0.76, 0.46), 1.45, 0.6],
	"dragoes": [Color(0.07, 0.02, 0.03), Color(0.52, 0.16, 0.08), Color(0.28, 0.1, 0.07), 0.0105, Color(1.0, 0.5, 0.3), 0.85, 0.85],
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
	var id := Regioes.achar(p)
	if CLIMAS.has(id):
		return id
	return "mata_funda" if p.z < -235.0 and absf(p.x) < Floresta.LADO else ""


func _process(delta: float) -> void:
	if jogador == null or ambiente == null:
		return
	_relogio += delta
	if _relogio > 0.4:
		_relogio = 0.0
		var novo := _qual()
		if novo != _clima:
			_clima = novo
			_falta = 3.0
	if _falta > 0.0:
		_falta -= delta
		_aplicar(CLIMAS[_clima], minf(1.0, delta * 1.8) if _falta > 0.0 else 1.0)


func _aplicar(c: Array, peso: float) -> void:
	if ambiente == null:
		return
	var ceu := ambiente.sky.sky_material as ProceduralSkyMaterial
	ceu.sky_top_color = ceu.sky_top_color.lerp(c[0], peso)
	ceu.sky_horizon_color = ceu.sky_horizon_color.lerp(c[1], peso)
	ceu.ground_horizon_color = ceu.sky_horizon_color
	ambiente.fog_light_color = ambiente.fog_light_color.lerp(c[2], peso)
	ambiente.fog_density = lerpf(ambiente.fog_density, c[3], peso)
	ambiente.ambient_light_energy = lerpf(ambiente.ambient_light_energy, c[6], peso)
	sol.light_color = sol.light_color.lerp(c[4], peso)
	sol.light_energy = lerpf(sol.light_energy, c[5], peso)

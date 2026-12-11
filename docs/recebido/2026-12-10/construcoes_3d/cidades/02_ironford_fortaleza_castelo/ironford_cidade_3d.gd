extends Node3D
class_name CidadeIronfordCastelo3D

func _ready() -> void:
	if get_child_count() == 0:
		construir_cidade()

func construir_cidade() -> void:
	var mat_granito := ConstrutorBase3D.obter_material("ironford_granito", Color(0.42, 0.44, 0.47), 0.90)
	var mat_pedra_escura := ConstrutorBase3D.obter_material("ironford_pedra_escura", Color(0.26, 0.28, 0.31), 0.92)
	var mat_ardosia := ConstrutorBase3D.obter_material("ironford_ardosia", Color(0.18, 0.22, 0.29), 0.78)
	var mat_estandarte := ConstrutorBase3D.obter_material("ironford_estandarte", Color(0.16, 0.34, 0.62), 0.80)
	var mat_ferro := ConstrutorBase3D.obter_material("ironford_ferro", Color(0.22, 0.23, 0.25), 0.4, 0.85)

	ConstrutorBase3D.criar_bloco(self, "MuralhaNorte", Vector3(56.0, 7.5, 2.6), Vector3(0, 3.75, -28.0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(self, "MuralhaOeste", Vector3(2.6, 7.5, 56.0), Vector3(-28.0, 3.75, 0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(self, "MuralhaLeste", Vector3(2.6, 7.5, 56.0), Vector3(28.0, 3.75, 0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(self, "MuralhaSulEsq", Vector3(22.0, 7.5, 2.6), Vector3(-17.0, 3.75, 28.0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(self, "MuralhaSulDir", Vector3(22.0, 7.5, 2.6), Vector3(17.0, 3.75, 28.0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(self, "ArcoPortaoPrincipal", Vector3(12.0, 3.2, 3.2), Vector3(0, 7.4, 28.0), Vector3.ZERO, mat_pedra_escura)
	ConstrutorBase3D.criar_bloco(self, "PonteEntrada", Vector3(9.5, 0.5, 10.0), Vector3(0, 0.25, 33.0), Vector3.ZERO, mat_pedra_escura)

	for x_am in range(-24, 26, 4):
		ConstrutorBase3D.criar_bloco(self, "AmeiaN_%d" % x_am, Vector3(1.8, 1.3, 2.8), Vector3(x_am, 8.15, -28.0), Vector3.ZERO, mat_pedra_escura, false)

	var cantos := [Vector3(-28, 0, -28), Vector3(28, 0, -28), Vector3(-28, 0, 28), Vector3(28, 0, 28)]
	for i in range(cantos.size()):
		var p: Vector3 = cantos[i]
		ConstrutorBase3D.criar_cilindro(self, "TorreCanto_%d" % i, 3.8, 4.2, 11.5, p + Vector3(0, 5.75, 0), Vector3.ZERO, mat_granito, 16)
		ConstrutorBase3D.criar_cilindro(self, "TelhadoTorre_%d" % i, 0.2, 4.6, 4.2, p + Vector3(0, 13.6, 0), Vector3.ZERO, mat_ardosia, 16, false)

	var keep := Node3D.new()
	keep.name = "TorreDeMenagem"
	keep.position = Vector3(0, 0, -10)
	add_child(keep)
	ConstrutorBase3D.criar_bloco(keep, "BaseKeep", Vector3(18.0, 10.0, 16.0), Vector3(0, 5.0, 0), Vector3.ZERO, mat_granito)
	ConstrutorBase3D.criar_bloco(keep, "SegundoNivelKeep", Vector3(12.0, 6.5, 11.0), Vector3(0, 13.25, 0), Vector3.ZERO, mat_pedra_escura)
	ConstrutorBase3D.criar_telhado_duas_aguas(keep, "TelhadoKeep", 13.2, 4.2, 12.0, Vector3(0, 18.6, 0), Vector3.ZERO, mat_ardosia)
	ConstrutorBase3D.criar_bloco(keep, "EstandarteReal", Vector3(2.2, 4.8, 0.15), Vector3(0, 7.2, 8.2), Vector3.ZERO, mat_estandarte, false)

	ConstrutorBase3D.criar_bloco(self, "QuartelOeste", Vector3(8.5, 4.6, 18.0), Vector3(-17.5, 2.3, 4.0), Vector3.ZERO, mat_pedra_escura)
	ConstrutorBase3D.criar_telhado_duas_aguas(self, "TelhadoQuartel", 9.6, 2.6, 19.0, Vector3(-17.5, 5.9, 4.0), Vector3.ZERO, mat_ardosia)
	ConstrutorBase3D.criar_bloco(self, "ArmariaLeste", Vector3(8.5, 4.6, 16.0), Vector3(17.5, 2.3, 4.0), Vector3.ZERO, mat_pedra_escura)
	ConstrutorBase3D.criar_telhado_duas_aguas(self, "TelhadoArmaria", 9.6, 2.6, 17.0, Vector3(17.5, 5.9, 4.0), Vector3.ZERO, mat_ardosia)
	ConstrutorBase3D.criar_bloco(self, "BigornaReal", Vector3(1.3, 0.9, 0.6), Vector3(12.0, 0.45, 12.0), Vector3.ZERO, mat_ferro)

class_name Acabamento
## Dá textura aos modelos de itens e armas, que vieram só com cor lisa. Cada material do modelo é
## classificado (aço, ferro, ouro, couro, tecido, madeira, osso ou gema) e troca por um material
## com os mapas de cor, relevo e rugosidade de assets/texturas/itens/ (feitos por
## tools/gerar_texturas_itens.py). A textura é "triplanar": gruda no objeto sem precisar de UV,
## então vale pra qualquer modelo. A cor original do modelo continua mandando na tinta.

const PASTA := "res://assets/texturas/itens/"
## Quanto cada textura repete por unidade do modelo (os modelos têm de 0,3 a 1,5 m).
const ESCALA := {"aco": 2.4, "ferro": 2.2, "ouro": 2.0, "couro": 3.0, "tecido": 3.6, "madeira": 1.8, "osso": 1.6, "gema": 1.4}
## Cinza médio de cada textura de cor, pra compensar e a peça não escurecer.
const MEDIA := {"aco": 0.72, "ferro": 0.52, "ouro": 0.86, "couro": 0.62, "tecido": 0.7, "madeira": 0.58, "osso": 0.9, "gema": 0.77}
const FORCA_DO_RELEVO := {"aco": 0.35, "ferro": 0.55, "ouro": 0.3, "couro": 0.9, "tecido": 0.8, "madeira": 0.8, "osso": 0.4, "gema": 0.5}

static var _texturas := {}
static var _materiais := {}


static func _tex(papel: String, mapa: String) -> Texture2D:
	var chave := papel + mapa
	if not _texturas.has(chave):
		var arquivo := "%s%s_%s.png" % [PASTA, papel, mapa]
		_texturas[chave] = load(arquivo) if ResourceLoader.exists(arquivo) else null
	return _texturas[chave]


## Qual textura combina com esse material. "familia" é a pasta do modelo (armas, cajados, capas...).
static func papel_de(mat: BaseMaterial3D, familia: String) -> String:
	var c := mat.albedo_color
	var brilho := (c.r + c.g + c.b) / 3.0
	var quente := c.r - c.b
	var saturacao := maxf(c.r, maxf(c.g, c.b)) - minf(c.r, minf(c.g, c.b))
	if mat.emission_enabled:
		return "gema"
	if mat.metallic >= 0.5:
		return "ouro" if quente > 0.12 and saturacao > 0.25 else "aco"
	if mat.metallic >= 0.18:
		return "ferro" if brilho < 0.5 or saturacao < 0.25 else "aco"
	# sem metal: couro, pano, madeira, osso ou gema, conforme a peça
	if saturacao > 0.55 and brilho > 0.55 and familia in ["cajados", "armas", "aneis", "brincos", "cabeca"]:
		return "gema"
	match familia:
		"cajados":
			return "madeira"
		"armas":
			return "madeira" if mat.roughness >= 0.75 and brilho < 0.35 and false else "couro"
		"capas", "coletes":
			return "couro" if brilho < 0.3 else "tecido"
		"botas", "luvas":
			return "couro"
		"cabeca":
			return "tecido" if brilho > 0.28 else "couro"
		"aneis", "brincos":
			return "osso" if brilho > 0.6 else "couro"
	return "couro"


## Troca os materiais do modelo. Devolve o próprio nó, pra encadear.
static func aplicar(no: Node, familia := "") -> Node:
	for malha: MeshInstance3D in no.find_children("*", "MeshInstance3D", true, false):
		if malha.mesh == null:
			continue
		if malha.material_override is BaseMaterial3D:            # peças feitas por código usam o material direto
			malha.material_override = _material(malha.material_override as BaseMaterial3D, familia)
			continue
		for s in malha.mesh.get_surface_count():
			var original := malha.mesh.surface_get_material(s)
			if not original is BaseMaterial3D:
				continue
			malha.set_surface_override_material(s, _material(original as BaseMaterial3D, familia))
	return no


static func _material(original: BaseMaterial3D, familia: String) -> Material:
	var papel := papel_de(original, familia)
	var chave := "%s|%s|%.2f|%.2f" % [papel, original.albedo_color.to_html(), original.metallic, original.roughness]
	if _materiais.has(chave):
		return _materiais[chave]
	var cor_tex := _tex(papel, "cor")
	if cor_tex == null:
		return original                         # sem textura gerada: fica como veio
	var m := StandardMaterial3D.new()
	var tinta := original.albedo_color
	var compensa: float = minf(1.0 / MEDIA[papel], 1.0 / maxf(0.05, maxf(tinta.r, maxf(tinta.g, tinta.b))))     # sem estourar a cor
	m.albedo_color = Color(tinta.r * compensa, tinta.g * compensa, tinta.b * compensa, tinta.a)
	m.albedo_texture = cor_tex
	m.normal_enabled = true
	m.normal_texture = _tex(papel, "normal")
	m.normal_scale = FORCA_DO_RELEVO[papel]
	m.roughness_texture = _tex(papel, "rug")
	m.roughness = 1.0
	m.metallic = original.metallic
	m.metallic_specular = original.metallic_specular
	if original.emission_enabled:
		m.emission_enabled = true
		m.emission = original.emission
		m.emission_energy_multiplier = original.emission_energy_multiplier
	m.uv1_triplanar = true
	m.uv1_scale = Vector3.ONE * ESCALA[papel]
	m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS_ANISOTROPIC
	if original.transparency != BaseMaterial3D.TRANSPARENCY_DISABLED:
		m.transparency = original.transparency
	_materiais[chave] = m
	return m

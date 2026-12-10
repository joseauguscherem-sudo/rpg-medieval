class_name Sombra
## Sombra redonda e macia nos pés (o desenho 2D faria uma sombra de "cartolina").

static var _textura: GradientTexture2D


static func nova(raio: float) -> MeshInstance3D:
	if _textura == null:
		var g := Gradient.new()
		g.set_color(0, Color(0, 0, 0, 0.55))
		g.set_color(1, Color(0, 0, 0, 0.0))
		g.add_point(0.55, Color(0, 0, 0, 0.42))
		_textura = GradientTexture2D.new()
		_textura.gradient = g
		_textura.width = 64
		_textura.height = 64
		_textura.fill = GradientTexture2D.FILL_RADIAL
		_textura.fill_from = Vector2(0.5, 0.5)
		_textura.fill_to = Vector2(1.0, 0.5)
	var m := MeshInstance3D.new()
	var plano := PlaneMesh.new()
	plano.size = Vector2(raio * 2.0, raio * 2.0)
	m.mesh = plano
	var mat := StandardMaterial3D.new()
	mat.albedo_texture = _textura
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.render_priority = -1
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return m

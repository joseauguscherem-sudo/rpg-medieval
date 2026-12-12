shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap, specular_disabled;
// Folhas e capim do Stylized Nature MegaKit com balanço de vento.

uniform sampler2D desenho : source_color, filter_linear_mipmap_anisotropic;
uniform vec3 tom : source_color = vec3(1.0);
uniform float forca = 0.07;
uniform float altura_toda = 8.0;
uniform float brilho = 0.0;

void vertex() {
	vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float peso = clamp(VERTEX.y / altura_toda, 0.0, 1.0);
	VERTEX.x += sin(TIME * 1.35 + mundo.x * 0.31 + mundo.z * 0.17) * forca * peso;
	VERTEX.z += cos(TIME * 1.07 + mundo.z * 0.27 + mundo.x * 0.11) * forca * 0.65 * peso;
}

void fragment() {
	vec4 cor = texture(desenho, UV);
	if (cor.a < 0.45) discard;
	ALBEDO = cor.rgb * tom;
	ROUGHNESS = 1.0;
	BACKLIGHT = ALBEDO * 0.35;
	EMISSION = ALBEDO * brilho;
}

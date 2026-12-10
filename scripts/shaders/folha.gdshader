shader_type spatial;
render_mode cull_disabled, depth_draw_opaque, diffuse_lambert_wrap, specular_disabled;
// folhas, agulhas, capim e samambaia: recorte por transparência e balanço do vento

uniform sampler2D desenho : source_color, filter_linear_mipmap_anisotropic, repeat_disable;
uniform vec3 tom : source_color = vec3(1.0);
uniform float vento = 0.12;
uniform float some_de_perto = 0.0;       // some quando a câmera chega perto (copas)

varying float variacao;
varying float longe_da_camera;

void vertex() {
	vec3 mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	float peso = UV2.x;                   // 0 = preso no galho, 1 = ponta solta
	VERTEX.x += sin(TIME * 1.4 + mundo.x * 0.35 + mundo.z * 0.21) * vento * peso;
	VERTEX.z += cos(TIME * 1.1 + mundo.z * 0.31) * vento * 0.6 * peso;
	vec3 raiz = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	variacao = fract(sin(dot(floor(raiz.xz * 3.0), vec2(12.9898, 78.233))) * 43758.5453);
	longe_da_camera = length((MODELVIEW_MATRIX * vec4(VERTEX, 1.0)).xyz);
}

void fragment() {
	vec4 cor = texture(desenho, UV);
	if (cor.a < 0.45) discard;
	if (some_de_perto > 0.0) {
		float perto = smoothstep(some_de_perto * 0.7, some_de_perto, longe_da_camera);
		if (perto < fract(52.98 * fract(dot(FRAGCOORD.xy, vec2(0.0671, 0.0058))))) discard;
	}
	vec3 quente = mix(vec3(0.92, 1.0, 0.86), vec3(1.16, 1.06, 0.82), variacao);
	ALBEDO = cor.rgb * tom * quente * mix(0.86, 1.1, fract(variacao * 7.0));
	ROUGHNESS = 1.0;
	BACKLIGHT = ALBEDO * 0.45;
}

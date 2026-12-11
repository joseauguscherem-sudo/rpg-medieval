shader_type spatial;
render_mode specular_disabled;
// chão da floresta: mistura grama, musgo, folhas secas e terra; a trilha vem de uma máscara

uniform sampler2D grama : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D folhas : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D terra : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ruido : filter_linear_mipmap;
uniform sampler2D mascara : filter_linear, repeat_disable;   // r = trilha, g = beira d'água
uniform vec2 mascara_origem;
uniform vec2 mascara_tamanho;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	vec2 p = mundo.xz;
	float n1 = texture(ruido, p * 0.011).r;
	float n2 = texture(ruido, p * 0.047 + vec2(0.37, 0.19)).r;
	float n3 = texture(ruido, p * 0.23).r;
	vec3 verde = texture(grama, p * 0.22).rgb;
	verde *= mix(vec3(0.72, 0.86, 0.72), vec3(1.12, 1.1, 0.82), smoothstep(0.35, 0.65, n1));
	vec3 seca = texture(folhas, p * 0.27).rgb;
	vec3 cor = mix(verde, seca, smoothstep(0.52, 0.66, n2 + (n3 - 0.5) * 0.35));

	vec4 m = texture(mascara, (p - mascara_origem) / mascara_tamanho);
	float borda = m.r + (n3 - 0.5) * 0.55 + (n2 - 0.5) * 0.25;
	vec3 chao_terra = texture(terra, p * 0.3).rgb * mix(0.88, 1.08, n2);
	cor = mix(cor, chao_terra, smoothstep(0.38, 0.62, borda));
	float molhado = smoothstep(0.2, 0.75, m.g + (n3 - 0.5) * 0.3);
	cor = mix(cor, chao_terra * vec3(0.55, 0.56, 0.5), molhado);
	ALBEDO = cor;
	ROUGHNESS = mix(1.0, 0.55, molhado);
}

shader_type spatial;
render_mode specular_disabled;
// Chão do mundo inteiro. A cor de cada bioma vem nos vértices (COLOR.rgb), a estrada em
// COLOR.a; UV2.x acende as fendas de lava e UV2.y é neve. Pedra aparece sozinha nas encostas.

uniform sampler2D grama : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D terra : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D pedra : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ruido : filter_linear_mipmap;

varying vec3 mundo;
varying vec3 normal_mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

void fragment() {
	vec2 p = mundo.xz;
	float n1 = texture(ruido, p * 0.0053).r;
	float n2 = texture(ruido, p * 0.029 + vec2(0.37, 0.19)).r;
	float n3 = texture(ruido, p * 0.17).r;

	vec3 media_g = max(textureLod(grama, vec2(0.5), 12.0).rgb, vec3(0.01));
	vec3 grao = texture(grama, p * 0.21).rgb / media_g;
	vec3 base = COLOR.rgb * mix(vec3(1.0), grao, 0.7);
	base *= mix(vec3(0.84, 0.9, 0.82), vec3(1.16, 1.1, 0.9), smoothstep(0.38, 0.62, n1));
	base *= mix(0.9, 1.1, smoothstep(0.3, 0.7, n2));

	vec3 chao_terra = texture(terra, p * 0.27).rgb;
	chao_terra = mix(chao_terra, chao_terra * vec3(1.7, 1.85, 2.2), UV2.y);
	chao_terra = mix(chao_terra, chao_terra * vec3(0.42, 0.34, 0.34), step(0.05, UV2.x));
	float estrada = smoothstep(0.34, 0.66, COLOR.a + (n3 - 0.5) * 0.55 + (n2 - 0.5) * 0.2);
	base = mix(base, chao_terra, estrada * 0.94);

	float inclinado = 1.0 - normal_mundo.y;
	float rochoso = smoothstep(0.17, 0.34, inclinado + (n2 - 0.5) * 0.16) * (1.0 - estrada * 0.8);
	vec2 face = abs(normal_mundo.x) > abs(normal_mundo.z) ? vec2(mundo.z, mundo.y) : vec2(mundo.x, mundo.y);
	vec3 media_p = max(textureLod(pedra, vec2(0.5), 12.0).rgb, vec3(0.01));
	vec3 veio = texture(pedra, face * vec2(0.075, 0.14)).rgb / media_p;
	veio *= mix(0.78, 1.15, texture(ruido, vec2(mundo.y * 0.045, 0.3) + p * 0.004).r);   // camadas
	vec3 cor_rocha = mix(vec3(0.16, 0.145, 0.125), COLOR.rgb, 0.28) * veio;
	cor_rocha = mix(cor_rocha, vec3(0.34, 0.4, 0.52) * veio, UV2.y * 0.75);
	cor_rocha = mix(cor_rocha, vec3(0.055, 0.04, 0.04) * veio, step(0.05, UV2.x) * 0.8);
	base = mix(base, cor_rocha, rochoso);

	// Veios de lava: no chão usam o plano horizontal; na parede, o plano da própria parede
	// (senão a textura estica em listras verticais).
	float veia_chao = abs(texture(ruido, p * 0.021 + vec2(0.13, 0.71)).r - 0.5 + (n3 - 0.5) * 0.05);
	float veia_parede = abs(texture(ruido, face * 0.021 + vec2(0.61, 0.23)).r - 0.5 + (n3 - 0.5) * 0.05);
	float veia = mix(veia_chao, veia_parede, smoothstep(0.25, 0.5, inclinado));
	float fenda = smoothstep(0.011, 0.002, veia) * UV2.x;
	ALBEDO = mix(base, vec3(0.03, 0.012, 0.008), fenda);
	EMISSION = vec3(2.6, 0.62, 0.06) * fenda * (0.72 + 0.28 * sin(TIME * 1.5 + p.x * 0.13 + p.y * 0.09));
	ROUGHNESS = 1.0;
}

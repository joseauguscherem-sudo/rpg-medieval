shader_type spatial;
render_mode blend_mix, cull_back, specular_schlick_ggx;
// lago: ondas que andam, reflexo do céu nas bordas do olhar, fundo mais escuro e espuma na margem

uniform sampler2D ondas : hint_normal, filter_linear_mipmap;
uniform sampler2D ruido : filter_linear_mipmap;
uniform vec3 raso : source_color = vec3(0.13, 0.42, 0.4);
uniform vec3 fundo : source_color = vec3(0.02, 0.11, 0.17);
uniform vec3 ceu : source_color = vec3(0.3, 0.52, 0.66);
uniform float brilho = 0.0;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 1.3 + mundo.x * 0.6 + mundo.z * 0.4) * 0.012;
}

void fragment() {
	// UV2.x: 0 no meio do lago, 1 na margem
	float margem = UV2.x;
	vec2 p = mundo.xz;
	vec3 n1 = texture(ondas, p * 0.09 + vec2(TIME * 0.018, TIME * 0.011)).rgb;
	vec3 n2 = texture(ondas, p * 0.17 - vec2(TIME * 0.014, TIME * 0.021)).rgb;
	NORMAL_MAP = normalize(n1 + n2 - vec3(0.0, 0.0, 0.0)) ;
	NORMAL_MAP_DEPTH = 0.55;
	float fresnel = pow(1.0 - clamp(dot(NORMAL, VIEW), 0.0, 1.0), 3.0);
	vec3 cor = mix(fundo, raso, smoothstep(0.25, 0.95, margem));
	float n = texture(ruido, p * 0.19 + vec2(TIME * 0.02, 0.0)).r;
	float faixa = margem + (n - 0.5) * 0.22 + sin(TIME * 1.1 + margem * 38.0) * 0.012;
	float espuma = smoothstep(0.935, 0.962, faixa) * (1.0 - smoothstep(0.975, 0.995, faixa)) * 0.55;
	ALBEDO = mix(mix(cor, ceu, fresnel * 0.55), vec3(0.9, 0.97, 0.95), espuma * 0.8);
	ALPHA = mix(0.93, 0.5, smoothstep(0.78, 0.98, margem)) + espuma * 0.3;
	ROUGHNESS = 0.08;
	EMISSION = ALBEDO * brilho;
	METALLIC = 0.1;
}

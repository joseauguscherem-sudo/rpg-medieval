shader_type spatial;
render_mode specular_disabled;
// pedra com textura em três faces e musgo por cima

uniform sampler2D pedra : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D musgo : source_color, filter_linear_mipmap_anisotropic;
uniform sampler2D ruido : filter_linear_mipmap;
uniform float quanto_musgo = 0.55;

varying vec3 mundo;
varying vec3 normal_mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	normal_mundo = normalize((MODEL_MATRIX * vec4(NORMAL, 0.0)).xyz);
}

vec3 tres_faces(sampler2D t, vec3 p, vec3 n) {
	vec3 w = pow(abs(n), vec3(4.0));
	w /= w.x + w.y + w.z;
	return texture(t, p.zy).rgb * w.x + texture(t, p.xz).rgb * w.y + texture(t, p.xy).rgb * w.z;
}

void fragment() {
	vec3 base = tres_faces(pedra, mundo * 0.35, normal_mundo);
	vec3 verde = tres_faces(musgo, mundo * 0.55, normal_mundo) * vec3(0.8, 0.92, 0.66);
	float n = texture(ruido, mundo.xz * 0.21 + mundo.y * 0.13).r;
	float cobre = smoothstep(0.52, 0.72, normal_mundo.y * quanto_musgo + n * 0.55);
	ALBEDO = mix(base, verde, cobre) * mix(0.72, 1.05, clamp(mundo.y * 0.6 + 0.25, 0.0, 1.0));
	ROUGHNESS = 1.0;
}

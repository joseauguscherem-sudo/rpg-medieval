shader_type spatial;
render_mode unshaded, cull_disabled;
// Lava: crosta escura que anda devagar sobre o brilho.

uniform sampler2D ruido : filter_linear_mipmap;

varying vec3 mundo;

void vertex() {
	mundo = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
	VERTEX.y += sin(TIME * 0.9 + mundo.x * 0.5 + mundo.z * 0.37) * 0.05;
}

void fragment() {
	vec2 p = mundo.xz;
	float a = texture(ruido, p * 0.045 + vec2(TIME * 0.006, TIME * 0.004)).r;
	float b = texture(ruido, p * 0.11 - vec2(TIME * 0.011, TIME * 0.003)).r;
	float calor = smoothstep(0.36, 0.64, a * 0.6 + b * 0.4);
	vec3 crosta = vec3(0.13, 0.04, 0.02);
	vec3 fogo = mix(vec3(1.5, 0.28, 0.02), vec3(2.6, 1.4, 0.25), smoothstep(0.55, 1.0, calor));
	float fenda = smoothstep(0.045, 0.0, abs(a - b));
	ALBEDO = mix(crosta, fogo, max(calor, fenda));
}

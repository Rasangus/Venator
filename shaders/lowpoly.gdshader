shader_type spatial;
// Cor chapada por face: a normal vem do triângulo, não dos vértices.
render_mode specular_disabled;

uniform vec3 albedo : source_color = vec3(0.5);
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_strength = 0.0;

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	// O sentido de dFdy muda entre renderizadores; a face visível sempre aponta para a câmera.
	NORMAL = dot(n, VERTEX) > 0.0 ? -n : n;
	ALBEDO = albedo * COLOR.rgb;
	ROUGHNESS = 1.0;
	EMISSION = emission * emission_strength;
}

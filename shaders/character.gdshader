shader_type spatial;
// Personagens: cor vinda de art/characters/cores.png, chapada por face e com luz em faixas.
// A função light() deve ficar igual à de lowpoly.gdshader.
render_mode specular_disabled;

uniform sampler2D colors : source_color, filter_nearest, repeat_disable;
// Para dano e avisos de ataque: 0 = cor normal, 1 = flash_color pura.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
instance uniform vec3 flash_color : source_color = vec3(1.0);

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = n.z < 0.0 ? -n : n;
	ALBEDO = mix(texture(colors, UV).rgb, vec3(0.0), flash);
	EMISSION = flash_color * flash;
	ROUGHNESS = 1.0;
}

void light() {
	float shade = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = LIGHT_IS_DIRECTIONAL ? 4.0 : 7.0;
	DIFFUSE_LIGHT += ceil(shade * bands - 0.15) / bands * LIGHT_COLOR / PI;
}

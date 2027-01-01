shader_type spatial;
// Personagens: cor vinda de art/characters/cores.png, chapada por face e com luz em faixas.
// A função light() deve ficar igual à de lowpoly.gdshader.
render_mode specular_disabled;

// Luz própria dos personagens, para não sumirem no cenário escuro (Project Settings > Shader Globals).
global uniform float character_fill;
// Parte da luz própria que este material usa: os corpos caídos brilham menos que os vivos.
uniform float own_light : hint_range(0.0, 1.0) = 1.0;
uniform sampler2D colors : source_color, filter_nearest, repeat_disable;
// Para dano e avisos de ataque: 0 = cor normal, 1 = flash_color pura.
instance uniform float flash : hint_range(0.0, 1.0) = 0.0;
instance uniform vec3 flash_color : source_color = vec3(1.0);

// Encaixe na grade de pixels, em metros no mundo (ver Fighter.snap_to_pixels).
instance uniform vec3 pixel_shift = vec3(0.0);

void vertex() {
	VERTEX += inverse(mat3(MODEL_MATRIX)) * pixel_shift;
}

void fragment() {
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = n.z < 0.0 ? -n : n;
	ALBEDO = mix(texture(colors, UV).rgb, vec3(0.0), flash);
	// Cores escuras recebem mais luz do que as claras; o tom quente separa do azul da noite.
	float lum = dot(ALBEDO, vec3(0.3, 0.59, 0.11));
	float fill = character_fill * own_light * 0.25 / (lum + 0.08);
	EMISSION = flash_color * flash + ALBEDO * fill * vec3(1.0, 0.84, 0.72);
	ROUGHNESS = 1.0;
}

void light() {
	float shade = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = LIGHT_IS_DIRECTIONAL ? 4.0 : 7.0;
	DIFFUSE_LIGHT += ceil(shade * bands - 0.15) / bands * LIGHT_COLOR / PI;
}

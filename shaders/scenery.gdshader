shader_type spatial;
// Figuras e panos do cenário (art/props): cor vinda da paleta deles, chapada por face e com luz em faixas.
// Some em volta do jogador como os outros objetos; light() e o recorte devem ficar iguais aos de lowpoly.gdshader.
render_mode specular_disabled, cull_disabled;

global uniform vec3 player_position;
global uniform float character_fill;

uniform sampler2D colors : source_color, filter_nearest, repeat_disable;
// Parte da luz própria dos personagens: pouca, só para a figura se destacar do piso.
uniform float own_light : hint_range(0.0, 1.0) = 0.3;
uniform float reveal_radius = 1.5;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	if (!IN_SHADOW_PASS) {
		vec3 to_camera = normalize(INV_VIEW_MATRIX[2].xyz);
		vec3 from_player = world_pos - player_position;
			vec3 chest = from_player - vec3(0.0, 0.9, 0.0);
		float depth = dot(chest, to_camera);
		float side = length(chest - to_camera * depth);
		bool checker = (int(FRAGCOORD.x) + int(FRAGCOORD.y)) % 2 == 0;
		if (depth > 1.3 && world_pos.y > 0.4 && side < reveal_radius
				&& (checker || side < reveal_radius * 0.75)) {
			discard;
		}
	}
	// A face visível sempre aponta para a câmera.
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = n.z < 0.0 ? -n : n;
	ALBEDO = texture(colors, UV).rgb;
	float lum = dot(ALBEDO, vec3(0.3, 0.59, 0.11));
	EMISSION = ALBEDO * character_fill * own_light * 0.25 / (lum + 0.08) * vec3(0.9, 0.93, 1.0);
	ROUGHNESS = 1.0;
}

void light() {
	float shade = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = LIGHT_IS_DIRECTIONAL ? 4.0 : 7.0;
	DIFFUSE_LIGHT += ceil(shade * bands - 0.15) / bands * LIGHT_COLOR / PI;
}

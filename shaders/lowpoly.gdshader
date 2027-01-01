shader_type spatial;
// Cor chapada por face, luz em faixas e recorte do que tampa o jogador.
render_mode specular_disabled, cull_disabled;

global uniform vec3 player_position;

uniform vec3 albedo : source_color = vec3(0.5);
uniform vec3 emission : source_color = vec3(0.0);
uniform float emission_strength = 0.0;
// Prédios: tudo acima de visible_height some, como uma maquete aberta (ver building.gd).
uniform bool building = false;
instance uniform float visible_height = 1000.0;
// Demais objetos: ficam vazados só em volta do jogador.
uniform float reveal_radius = 1.5;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

void fragment() {
	bool inside = false;
	if (!IN_SHADOW_PASS) {
		vec3 to_camera = normalize(INV_VIEW_MATRIX[2].xyz);
		vec3 from_player = world_pos - player_position;
		if (building) {
			if (world_pos.y > visible_height) {
				discard;
			}
			inside = !FRONT_FACING;
		} else {
			vec3 chest = from_player - vec3(0.0, 0.9, 0.0);
			float depth = dot(chest, to_camera);
			float side = length(chest - to_camera * depth);
			bool checker = (int(FRAGCOORD.x) + int(FRAGCOORD.y)) % 2 == 0;
			if (depth > 1.3 && world_pos.y > 0.4 && side < reveal_radius
					&& (checker || side < reveal_radius * 0.75)) {
				discard;
			}
		}
	}
	// A face visível sempre aponta para a câmera.
	vec3 n = normalize(cross(dFdx(VERTEX), dFdy(VERTEX)));
	NORMAL = n.z < 0.0 ? -n : n;
	ALBEDO = inside ? vec3(0.0) : albedo;
	EMISSION = inside ? vec3(0.004, 0.005, 0.012) : emission * emission_strength;
	ROUGHNESS = 1.0;
}

void light() {
	float shade = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = LIGHT_IS_DIRECTIONAL ? 4.0 : 7.0;
	DIFFUSE_LIGHT += ceil(shade * bands - 0.15) / bands * LIGHT_COLOR / PI;
}

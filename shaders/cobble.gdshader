shader_type spatial;
// Paralelepípedos desenhados pela posição no mundo: não precisa de textura nem de UV.
render_mode specular_disabled;

uniform vec3 stone : source_color = vec3(0.3);
uniform vec3 gap : source_color = vec3(0.1);
uniform vec2 stone_size = vec2(0.9, 0.5);
uniform float joint_width = 0.05;
// Quanto uma fileira se desloca da outra: 0 alinha os ladrilhos.
uniform float stagger = 0.5;
// Ladrilhos alternados no tom escuro, como um tabuleiro.
uniform vec3 second : source_color = vec3(0.1);
uniform bool checker = false;

varying vec3 world_pos;
varying vec3 world_normal;

void vertex() {
	world_normal = MODEL_NORMAL_MATRIX * NORMAL;
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 flat_pos = abs(world_normal.y) > 0.5 ? world_pos.xz : vec2(world_pos.x + world_pos.z, world_pos.y);
	vec2 p = flat_pos / stone_size;
	p.x += mod(floor(p.y), 2.0) * stagger;
	vec2 cell = floor(p);
	vec2 edge = min(fract(p), 1.0 - fract(p)) * stone_size;
	float joint = 1.0 - step(joint_width * 0.5, min(edge.x, edge.y));
	// Maioria no mesmo tom; algumas pedras mais escuras ou mais claras.
	float h = hash(cell);
	float shade = h < 0.15 ? 0.78 : (h > 0.85 ? 1.25 : 1.0);
	vec3 base = checker && mod(cell.x + cell.y, 2.0) > 0.5 ? second : stone;
	ALBEDO = mix(base * shade, gap, joint);
	ROUGHNESS = 1.0;
}

void light() {
	float shade = clamp(dot(NORMAL, LIGHT), 0.0, 1.0) * ATTENUATION;
	float bands = LIGHT_IS_DIRECTIONAL ? 4.0 : 7.0;
	DIFFUSE_LIGHT += ceil(shade * bands - 0.15) / bands * LIGHT_COLOR / PI;
}

shader_type spatial;
// Paralelepípedos desenhados pela posição no mundo: não precisa de textura nem de UV.
render_mode specular_disabled;

uniform vec3 stone : source_color = vec3(0.3);
uniform vec3 gap : source_color = vec3(0.1);
uniform vec2 stone_size = vec2(0.55, 0.38);
uniform float fade_distance = 22.0;

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

void fragment() {
	vec2 p = world_pos.xz / stone_size;
	p.x += mod(floor(p.y), 2.0) * 0.5;
	vec2 cell = floor(p);
	vec2 edge = min(fract(p), 1.0 - fract(p)) * stone_size;
	float joint = 1.0 - step(0.03, min(edge.x, edge.y));
	float shade = 0.75 + hash(cell) * 0.5;
	// Longe, o padrão some para não cintilar.
	float fade = 1.0 - smoothstep(fade_distance * 0.35, fade_distance, length(VERTEX));
	ALBEDO = mix(stone, mix(stone * shade, gap, joint), fade);
	ROUGHNESS = 1.0;
}

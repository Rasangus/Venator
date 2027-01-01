shader_type spatial;
// Parede de névoa que fecha a saída na luta com um chefe. Sobe devagar, em faixas chapadas.
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;

uniform vec3 color : source_color = vec3(0.42, 0.5, 0.6);

varying vec3 world_pos;

void vertex() {
	world_pos = (MODEL_MATRIX * vec4(VERTEX, 1.0)).xyz;
}

float hash(vec2 p) {
	return fract(sin(dot(p, vec2(12.9898, 78.233))) * 43758.5453);
}

float noise(vec2 p) {
	vec2 i = floor(p);
	vec2 f = smoothstep(0.0, 1.0, fract(p));
	return mix(mix(hash(i), hash(i + vec2(1, 0)), f.x), mix(hash(i + vec2(0, 1)), hash(i + vec2(1, 1)), f.x), f.y);
}

void fragment() {
	vec2 p = vec2(world_pos.x + world_pos.z * 3.0, world_pos.y - TIME * 0.5);
	float n = noise(p * vec2(1.1, 0.7)) * 0.6 + noise(p * vec2(2.6, 1.7)) * 0.4;
	// Mais densa embaixo.
	float edge = mix(0.25, 0.75, UV.y < 0.5 ? 1.0 - UV.y * 2.0 : 0.0);
	ALBEDO = color;
	ALPHA = (step(edge, n) * 0.5 + step(edge + 0.15, n) * 0.5) * 0.55;
}

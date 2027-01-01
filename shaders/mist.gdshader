shader_type spatial;
// Neblina em manchas chapadas que andam devagar. Usar com render_priority 1, para vir depois do contorno.
render_mode unshaded, depth_draw_never, shadows_disabled, cull_disabled;

uniform vec3 color : source_color = vec3(0.16, 0.2, 0.3);
// Parte da área coberta.
uniform float amount : hint_range(0.0, 1.0) = 0.5;
uniform float strength : hint_range(0.0, 1.0) = 0.5;
uniform vec2 drift = vec2(0.5, 0.2);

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
	vec2 p = world_pos.xz + drift * TIME;
	float n = noise(p * vec2(0.13, 0.22)) * 0.6 + noise(p * vec2(0.34, 0.6) - drift * TIME * 0.6) * 0.4;
	float edge = 1.0 - amount;
	ALBEDO = color;
	// Duas faixas, sem degradê.
	ALPHA = (step(edge, n) * 0.5 + step(edge + 0.12, n) * 0.5) * strength;
}

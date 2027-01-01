shader_type spatial;
// Contorno de 1 pixel. Usa só a profundidade, então funciona em qualquer renderizador.
render_mode unshaded, fog_disabled, shadows_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float outline_strength : hint_range(0.0, 1.0) = 0.7;
uniform float crease_strength : hint_range(0.0, 1.0) = 0.25;
uniform float depth_threshold = 0.06;
uniform float max_distance = 45.0;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

vec3 view_pos(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	vec3 ndc = vec3(uv, d) * 2.0 - 1.0;
#else
	vec3 ndc = vec3(uv * 2.0 - 1.0, d);
#endif
	vec4 p = inv_proj * vec4(ndc, 1.0);
	return p.xyz / p.w;
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	vec3 c = view_pos(SCREEN_UV, INV_PROJECTION_MATRIX);
	vec3 l = view_pos(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 r = view_pos(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	vec3 u = view_pos(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	vec3 d = view_pos(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float dist = -c.z;

	// Silhueta: o vizinho está bem mais longe do que a inclinação da face explica.
	// 1/z varia linearmente na tela, por isso um plano sempre dá zero aqui.
	float ic = 1.0 / dist;
	float curve_x = 2.0 * ic - 1.0 / -l.z - 1.0 / -r.z;
	float curve_y = 2.0 * ic - 1.0 / -u.z - 1.0 / -d.z;
	float curve = max(curve_x, curve_y) * dist;
	float outline = step(depth_threshold, curve);
	// Quina: dobra mais suave entre duas faces.
	float crease = step(depth_threshold * 0.12, curve) * (1.0 - outline);

	float fade = 1.0 - smoothstep(max_distance * 0.5, max_distance, dist);
	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	col *= 1.0 - outline * outline_strength * fade;
	col *= 1.0 + crease * crease_strength * fade;
	ALBEDO = col;
}

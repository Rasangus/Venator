shader_type spatial;
// Contorno escuro na silhueta e filete claro nas quinas, ambos de 1 pixel.
// Supõe câmera ortográfica: nela a profundidade de um plano varia em linha reta.
render_mode unshaded, fog_disabled, shadows_disabled, depth_test_disabled, depth_draw_never;

uniform sampler2D screen_tex : hint_screen_texture, filter_nearest, repeat_disable;
uniform sampler2D depth_tex : hint_depth_texture, filter_nearest, repeat_disable;
uniform float outline_strength : hint_range(0.0, 1.0) = 0.75;
uniform float edge_light : hint_range(0.0, 1.0) = 0.35;
// Em metros.
uniform float outline_depth = 0.3;
uniform float edge_depth = 0.07;

void vertex() {
	POSITION = vec4(VERTEX.xy, 1.0, 1.0);
}

float dist(vec2 uv, mat4 inv_proj) {
	float d = texture(depth_tex, uv).r;
#if CURRENT_RENDERER == RENDERER_COMPATIBILITY
	d = d * 2.0 - 1.0;
#endif
	vec4 p = inv_proj * vec4(uv * 2.0 - 1.0, d, 1.0);
	return -p.z / p.w;
}

void fragment() {
	vec2 px = 1.0 / VIEWPORT_SIZE;
	float c = dist(SCREEN_UV, INV_PROJECTION_MATRIX);
	float l = dist(SCREEN_UV - vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float r = dist(SCREEN_UV + vec2(px.x, 0.0), INV_PROJECTION_MATRIX);
	float u = dist(SCREEN_UV - vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	float d = dist(SCREEN_UV + vec2(0.0, px.y), INV_PROJECTION_MATRIX);
	// Positivo quando os vizinhos estão mais longe do que um plano explicaria.
	float curve = max(l + r, u + d) - 2.0 * c;

	vec3 col = texture(screen_tex, SCREEN_UV).rgb;
	if (curve > outline_depth) {
		col *= 1.0 - outline_strength;
	} else if (curve > edge_depth) {
		col *= 1.0 + edge_light;
	}
	ALBEDO = col;
}

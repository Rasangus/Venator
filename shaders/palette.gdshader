shader_type canvas_item;
// Reduz a imagem às cores de art/palette.png, com dithering 4x4.

uniform sampler2D palette : filter_nearest, repeat_disable;
uniform float dither_strength : hint_range(0.0, 0.3) = 0.045;
uniform bool enabled = true;

const float BAYER[16] = {
	0.0, 8.0, 2.0, 10.0,
	12.0, 4.0, 14.0, 6.0,
	3.0, 11.0, 1.0, 9.0,
	15.0, 7.0, 13.0, 5.0
};

void fragment() {
	vec3 col = texture(TEXTURE, UV).rgb;
	if (enabled) {
		ivec2 p = ivec2(floor(UV / TEXTURE_PIXEL_SIZE)) % 4;
		col += (BAYER[p.y * 4 + p.x] / 15.0 - 0.5) * dither_strength;
		float best = 1e9;
		vec3 result = col;
		int count = textureSize(palette, 0).x;
		for (int i = 0; i < count; i++) {
			vec3 c = texelFetch(palette, ivec2(i, 0), 0).rgb;
			vec3 diff = (col - c) * vec3(0.55, 0.77, 0.45);
			float d = dot(diff, diff);
			if (d < best) {
				best = d;
				result = c;
			}
		}
		col = result;
	}
	COLOR = vec4(col, 1.0);
}
